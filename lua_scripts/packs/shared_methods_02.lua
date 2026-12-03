local S=require("packs.init").S
S[751]=function(a,b)return a._allTypeData[b]end
S[752]=function(a,b)return a._allUserDict[b]end
S[753]=function(a,b)return a._itemsData[b]end
S[754]=function(a,b)return a.allActivity[b]end
S[755]=function(a,b)return a.allItems[b]end
S[756]=function(a,b)return a.bingShu[b]end
S[757]=function(a,b)return a.bingfu[b]end
S[758]=function(a,b)return a.entities[b]end
S[759]=function(a,b)return a.guildInfoDtos[b]end
S[760]=function(a,b)return a.htidMap_pos[b]end
S[761]=function(a,b)return a.jobSkill[b]end
S[762]=function(a,b)return a.rewards[b]end
S[763]=function(a,b)return a.scores[b]end
S[764]=function(a,b)return a:getRowById(b)end
S[765]=function(a,b)return darkGoldCopyData:getInfoByChapterId(b)end
S[766]=function(a,b)return darkGoldCopyData:getStronghInfoByChapter(b)end
S[767]=function(a,b)return darkGoldCopyStronghProxy:groupDrops(b)end
S[768]=function(a,b)return jointSkillCopyData:getInfoByChapterId(b)end
S[769]=function(a,b)return jointSkillCopyData:getStronghInfoByChapter(b)end
S[770]=function(a,b)return jointSkillCopyStronghProxy:groupDrops(b)end
S[771]=function(a,b)return pillCopyData:getInfoByChapterId(b)end
S[772]=function(a,b)return pillCopyData:getStronghInfoByChapter(b)end
S[773]=function(a,b)return pillCopyStronghProxy:groupDrops(b)end
S[774]=function(a,b,c)FormationTipUtil:showFcTip()end
S[775]=function(a,b,...)a:initLayout()end
S[776]=function(a)AudioEngine.playEffectByID(g.soundConst.SOUND_HERO_LV_UP)end
S[777]=function(a)a._autoBusy=false a._autoBusySince=0 end
S[778]=function(a)a._data=nil a._isSelect=false end
S[779]=function(a)a._data=nil a:_removeNoter()end
S[780]=function(a)a._is_first_fight=false a._fight_is_success=false end
S[781]=function(a)a._listViewAdapter:resetData(a._data)end
S[782]=function(a)a._listViewAdapter:resetData(a._reportList)end
S[783]=function(a)a._listViewAdapter:resetData(a.reward)end
S[784]=function(a)a._money=0 a:setCostNum()end
S[785]=function(a)a._pageNavigator:setCurrentPage(a._max_num)end
S[786]=function(a)a._pauseSweep=false a:_recircleTimer()end
S[787]=function(a)a._pauseSweep=false a:recircleTimer()end
S[788]=function(a)a._proxy:appointPanel(a._data)end
S[789]=function(a)a._proxy:doCheck(a._data)end
S[790]=function(a)a._proxy:doCheckFormation(a._data)end
S[791]=function(a)a._proxy:doFight(a._data)end
S[792]=function(a)a._proxy:sendMultiRaffleServer(a._raffle_id)end
S[793]=function(a)a._proxy=nil a:clearOpenMotion()end
S[794]=function(a)a._shouldShowRed=true a._shouldShowRedPurpleGold=true end
S[795]=function(a)a._timeLblAdapterPeriod:setLessTime(a.count_down_time)end
S[796]=function(a)a._touchLayer:unRegSpTouchHandler(a._roleCpt)end
S[797]=function(a)a.attrList_buddyAddAll=nil a.buddy_attr_map=nil end
S[798]=function(a)a.bt_refinery:setPositionX(a._bt_refinery_posX)end
S[799]=function(a)a.calculateFlag=true a.attrMap=nil end
S[800]=function(a)a.calculateFlag_suit=true a.attrMap_suit=nil end
S[801]=function(a)a.callback()a:close()end
S[802]=function(a)a.isCurrent=false a.isPass=true end
S[803]=function(a)a.panel=nil a.proxy=nil end
S[804]=function(a)a.updateCallback()a:updateSlot()end
S[805]=function(a)a:_initLayout()a:_setLayout()end
S[806]=function(a)a:_initPanel()a:panelReady()end
S[807]=function(a)a:_rewardTitleCellMotion()a:_rewardMotion()end
S[808]=function(a)a:_update()a:updateRedStatus()end
S[809]=function(a)a:addNoter()a:initLayout()end
S[810]=function(a)a:clearAttr()a:clearGuide()end
S[811]=function(a)a:close()FormationTipUtil:showFcTip()end
S[812]=function(a)a:initData()a:refreshUI()end
S[813]=function(a)a:initLayout()a:addNoter()end
S[814]=function(a)a:initUI()a:addNoter()end
S[815]=function(a)a:onBtnCallback(g.shopConst.BT_SHOP)end
S[816]=function(a)a:playArmature(g.fightConst.STAND_)end
S[817]=function(a)a:playBgMusicById(a:getBgMusicId())end
S[818]=function(a)a:refreshFormation()a:updateAttackSep()end
S[819]=function(a)a:regNote()a:initComp()end
S[820]=function(a)a:regNote()a:initLayout()end
S[821]=function(a)a:removeAllItems()a:updateLayer()end
S[822]=function(a)a:removeNoter()super:dispose()end
S[823]=function(a)a:setListData()a:setButtonState()end
S[824]=function(a)a:update()a:checkSlots()end
S[825]=function(a)a:updateAttrItem()a.is_ban_button=nil end
S[826]=function(a)a:updateCallback()a:checkSlots()end
S[827]=function(a)a:updateMaterials()a:updateValue()end
S[828]=function(a)a:updateRedPoint()a:updateCompose()end
S[829]=function(a)a:update_Items()a:updateRedPoint()end
S[830]=function(a)g.assetManager:addSpriteFrame(a.tileColorPath)end
S[831]=function(a)g.assetManager:removeRes(RES_CONST.ARMATURE_URL)end
S[832]=function(a)g.assetManager:removeSpriteFrame(a.tileColorPath)end
S[833]=function(a)g.guideManager:nextStep(a._guideDto)end
S[834]=function(a)g.mainData.collectionData:setOtherInfo(nil)end
S[835]=function(a)regNotification("tm_worldChampion.refreshGetMainPanel",a._refreshPanel,a)end
S[836]=function(a)removeNotification(g.menuConst.NOTE_MAIN_MENU_OPEN,a)end
S[837]=function(a)removeNotification(g.menuConst.NOTE_TOWN_MAIN_MENU_SHOW_RED_POINT,a)end
S[838]=function(a)removeNotification(g.noteConst.ARENACS_FETCH_REWARD,a)end
S[839]=function(a)removeNotification(g.noteConst.ARM_ADD_ATT_PLAY_ACTION,a)end
S[840]=function(a)removeNotification(g.noteConst.BABEL_TOWER_BAG_DATA_CHANGE,a)end
S[841]=function(a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end
S[842]=function(a)removeNotification(g.noteConst.BAG_GUIDE_CLOSE,a)end
S[843]=function(a)removeNotification(g.noteConst.DOTA_ELITE_SWEEP_STATE,a)end
S[844]=function(a)removeNotification(g.noteConst.FORMATION_SET_ATTACK_SEQ,a)end
S[845]=function(a)removeNotification(g.noteConst.HERO_ADD_BINGSHU_OK,a)end
S[846]=function(a)removeNotification(g.noteConst.LEVELREWARD_CLOSE_PANEL,a)end
S[847]=function(a)removeNotification(g.noteConst.NOTE_AVENTURE_FINISH,a)end
S[848]=function(a)removeNotification(g.noteConst.NOTE_CHESS_CANCLE_DRAGITEM,a)end
S[849]=function(a)removeNotification(g.noteConst.NOTE_CHESS_EQUIP_SUCCESS,a)end
S[850]=function(a)removeNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_BAG,a)end
S[851]=function(a)removeNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_PVP_LIST,a)end
S[852]=function(a)removeNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_RANK,a)end
S[853]=function(a)removeNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_SHOP,a)end
S[854]=function(a)removeNotification(g.noteConst.NOTE_CLEANBATTLE_PHASE_CHANGE,a)end
S[855]=function(a)removeNotification(g.noteConst.NOTE_DISCOVER_FIRST_REWARD,a)end
S[856]=function(a)removeNotification(g.noteConst.NOTE_DOTA_PURGATORY_SWEEP_STATE,a)end
S[857]=function(a)removeNotification(g.noteConst.NOTE_FRESH_RANKLISE_PRAISE,a)end
S[858]=function(a)removeNotification(g.noteConst.NOTE_LEGION_BATTLE_REPORT,a)end
S[859]=function(a)removeNotification(g.noteConst.NOTE_LEGION_COPY_FRESH,a)end
S[860]=function(a)removeNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_PLAYERINFO_SHOW,a)end
S[861]=function(a)removeNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_CREATE,a)end
S[862]=function(a)removeNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_LEADER_UPDATE,a)end
S[863]=function(a)removeNotification(g.noteConst.NOTE_NINE_YERAS_ITEM_REFRESH,a)end
S[864]=function(a)removeNotification(g.noteConst.NOTE_SWAP_SELECT,a)end
S[865]=function(a)removeNotification(g.noteConst.NOTE_TKCEREMONY_BUY_EXP_REFRESH,a)end
S[866]=function(a)removeNotification(g.noteConst.NOTE_TKCEREMONY_DISCOUNT_PACK_CHG,a)end
S[867]=function(a)removeNotification(g.noteConst.NOTE_TKCEREMONY_TASK_CHG,a)end
S[868]=function(a)removeNotification(g.noteConst.OPENFUNC_REFRESH_ITEM,a)end
S[869]=function(a)removeNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_END,a)end
S[870]=function(a)sendNotification(LegionCrossServerConst.LEGION_CROSS_SERVER_APPOINT_NOTE,a._data)end
S[871]=function(a)if a.level_error then return false end return true end
S[872]=function(a)local b=HeroSlot:new()return b end
S[873]=function(a)local b=a:getAllIds()return b end
S[874]=function(a)return a.component:getContentSize().height end
S[875]=function(a)return a.component:getContentSize().width end
S[876]=function(a)return a.curLevel>=a.dbData.skill_lvSkill end
S[877]=function(a)return a.num>=a.dbItem.frag_count end
S[878]=function(a)return a.progress_level>=a:getProgressMax()end
S[879]=function(a)return a.reinforce_level>=a:getLevelMax()end
S[880]=function(a)return a.reinforce_level>=a:getReinforceMax()end
S[881]=function(a)return a.scores[#a.scores]end
S[882]=function(a)return a["dbItem"]["progress_limit"]or 0 end
S[883]=function(a)return g.databaseManager.clanCrossServerBuildReader:getAllIds()end
S[884]=function(a)return g.databaseManager.currentConfigReader:getFriendEnergyLimit()end
S[885]=function(a)return g.databaseManager.spiritInfoReader:getSpiritExpGoodsTb()end
S[886]=function(a)return g.databaseManager.treasureInfoReader:getTreasureExpGoodsTb()end
S[887]=function(a)return g.mainData.actPowerWheelData:getIntegral()end
S[888]=function(a)return g.mainData.actSixYearData:getConfigData()end
S[889]=function(a)return g.mainData.awakeCopyData:getLeftAttackTimes()end
S[890]=function(a)return g.mainData.babelTowerData:getScore()end
S[891]=function(a)return g.mainData.collectionData:getInfo()end
S[892]=function(a)return g.mainData.firstRideData:firstRideIsOpen()end
S[893]=function(a)return g.mainData.friendData:friendLimit()end
S[894]=function(a)return g.mainData.heroLegendCopyData:getLeftAttackTimes()end
S[895]=function(a)return g.mainData.herosData:getMajorHeroInfo()end
S[896]=function(a)return g.mainData.herosData:getMaxNum()end
S[897]=function(a)return g.mainData.herosData:getNum()end
S[898]=function(a)return g.mainData.huntDeerData:checkIsInOpenTime()end
S[899]=function(a)return g.mainData.huntDeerData:getConvergeCityId()end
S[900]=function(a)return g.mainData.huntDeerData:getMyCityId()end
S[901]=function(a)return g.mainData.huntDeerData:getMyLegionScore()end
S[902]=function(a)return g.mainData.huntDeerData:getThisWeekEndTime()end
S[903]=function(a)return g.mainData.huntDeerData:getTraceCityId()end
S[904]=function(a)return g.mainData.huntDeerData:getTraceCityPosition()end
S[905]=function(a)return g.mainData.huntDeerData:getTraceEnemy()end
S[906]=function(a)return g.mainData.huntDeerData:getTraceTimesRed()end
S[907]=function(a)return g.mainData.huntDeerTaskData:checkHasTaskReward()end
S[908]=function(a)return g.mainData.legionCrossData:getRound()end
S[909]=function(a)return g.mainData.legionCrossData:getStatus()end
S[910]=function(a)return g.mainData.legionCrossData:getSubRound()end
S[911]=function(a)return g.mainData.legionCrossServerData:getInfoData()end
S[912]=function(a)return g.mainData.legionCrossServerMemberData:getApplyList()end
S[913]=function(a)return g.mainData.legionCrossServerMemberData:getMemberList()end
S[914]=function(a)return g.mainData.statueCopyData:getLeftAttackTimes()end
S[915]=function(a)return g.mainData.superMapData:canJoin()end
S[916]=function(a)return g.mainData.superMapData:getCondidateList()end
S[917]=function(a)return g.mainData.superMapData:getCondition()end
S[918]=function(a)return g.mainData.superMapData:getIsSign()end
S[919]=function(a)return g.mainData.superMapData:getromotedList()end
S[920]=function(a)return g.mainData.topKingData:checkCurIsOpen()end
S[921]=function(a)return g.mainData.topKingData:getCrossRank()end
S[922]=function(a)return g.mainData.topKingData:getScore()end
S[923]=function(a)return g.mainData.topKingData:getServerList()end
S[924]=function(a)return g.mainData.unifyWorldBaseData.open_time or 0 end
S[925]=function(a)return g.mainData.userdata:getDestinyStar()end
S[926]=function(a)return{path="discover/",name="shoulingchuxianTX_zi"}end
S[927]=function(a,b)a.Image_red:setVisible(b)end
S[928]=function(a,b)a.Panel_info:setVisible(b)end
S[929]=function(a,b)a._imageChoose:setVisible(b)end
S[930]=function(a,b)a._listView:setTouchMovedEnabled(b)end
S[931]=function(a,b)a._listViewAdapter:resetData(b)end
S[932]=function(a,b)a._listViewAdapter:selectedIndex(b)end
S[933]=function(a,b)a._panel_2:setVisible(b)end
S[934]=function(a,b)a._ui_point:setVisible(b)end
S[935]=function(a,b)a.image_bg:setVisible(b)end
S[936]=function(a,b)a.item=b["item"]end
S[937]=function(a,b)a.panel:setPosition(b)end
S[938]=function(a,b)a.panel:setVisible(b)end
S[939]=function(a,b)a.selectArmature:setVisible(b)end
S[940]=function(a,b)a:addHead(b.data)end
S[941]=function(a,b)a:addUserHead(b.data)end
S[942]=function(a,b)g.decomposeManager:openLinkById(b)end
S[943]=function(a,b)sendNotification(g.noteConst.NOTE_REFRESH_CLAN_COIN_RED_POINT)end
S[944]=function(a,b)super.ctor(a,b)end
S[945]=function(a,b)super.setAllChildPanelVisible(a,b)end
S[946]=function(a,b)return b==a:getTotalSession()end
S[947]=function(a,b,c)a:_updateRolePosY(c)end
S[948]=function(a,b,c)c:showMotion(false)end
S[949]=function(a,b,c)if b=="ok"then end end
S[950]=function(a,...)super.ctor(a,...)end
S[951]=function(a)_ins=_ins or a:new()return _ins end
S[952]=function(a)a._addMaterialCallback()super.close(a)end
S[953]=function(a)a._can_sweep_times=a._proxy:getLeftAttackTimes()end
S[954]=function(a)a._data=nil super.dispose(a)end
S[955]=function(a)a._guideDto=nil sendNotification(CopyNote.COPY_UNLOCK_ROAD_MOVE)end
S[956]=function(a)a._isSelect=nil super.dispose(a)end
S[957]=function(a)a._isShowMotion=nil super.dispose(a)end
S[958]=function(a)a._panel=nil super.dispose(a)end
S[959]=function(a)a._proxy=nil super.dispose(a)end
S[960]=function(a)a._red_states={}a:addNoter()end
S[961]=function(a)a.callback_close()super.close(a)end
S[962]=function(a)a.data=nil super.dispose(a)end
S[963]=function(a)a.heroUnionEncourageInfo=g.mainData.heroFormationData.heroUnionEncourageInfo end
S[964]=function(a)a.panel=nil super.dispose(a)end
S[965]=function(a)a.proxy=nil super.dispose(a)end
S[966]=function(a)a.selectedItemsTmpMap={}a.currentSelectedNum=0 end
S[967]=function(a)a:_clearItem()super.dispose(a)end
S[968]=function(a)a:_disposeLightenArmature()super.dispose(a)end
S[969]=function(a)a:_refreshUI()super.fixedTimeRefreshView(a)end
S[970]=function(a)a:_removeHeadImage()super.dispose(a)end
S[971]=function(a)a:_removeHeroSpine()super.dispose(a)end
S[972]=function(a)a:_removeNote()super.dispose(a)end
S[973]=function(a)a:_removeNoter()super.dispose(a)end
S[974]=function(a)a:clearArmature()super.dispose(a)end
S[975]=function(a)a:clearArmatureRes()super.dispose(a)end
S[976]=function(a)a:clearData()super.dispose(a)end
S[977]=function(a)a:clearEffectNodes()super.dispose(a)end
S[978]=function(a)a:closeItems()super.dispose(a)end
S[979]=function(a)a:initLayout()a:setOutSideClose(true)end
S[980]=function(a)a:initLayout()super.ctor(a)end
S[981]=function(a)a:initLayout()super.dispose(a)end
S[982]=function(a)a:initlayout()super.ctor(a)end
S[983]=function(a)a:regNote()g.assetManager:loadRes"common/jinnangjiemiantongyongTX"end
S[984]=function(a)a:removeArmature()super.dispose(a)end
S[985]=function(a)a:removeGodArmArmatrueView()super.dispose(a)end
S[986]=function(a)a:removeHeadImage()super.dispose(a)end
S[987]=function(a)a:removeItem()super.dispose(a)end
S[988]=function(a)a:removeLihuiSprite()super.dispose(a)end
S[989]=function(a)a:removeListView()super.dispose(a)end
S[990]=function(a)a:removeNote()g.assetManager:removeRes"common/jinnangjiemiantongyongTX"end
S[991]=function(a)a:removeNote()g.assetManager:removeRes"common/zhanhunxiangqianTX"end
S[992]=function(a)a:removeNote()super.clear(a)end
S[993]=function(a)a:removeNote()super.dispose(a)end
S[994]=function(a)a:removeNoter()super.dispose(a)end
S[995]=function(a)a:removeRes()super.clear(a)end
S[996]=function(a)a:removeRes()super.dispose(a)end
S[997]=function(a)a:removeResCache()super.dispose(a)end
S[998]=function(a)a:removeTime()super.dispose(a)end
S[999]=function(a)a:removeTimePeriod()super.dispose(a)end
S[1000]=function(a)a:removeUserHead()super.clearData(a)end
S[1001]=function(a)a:removeUserHead()super.dispose(a)end
S[1002]=function(a)a:resetUI()super.clearData(a)end
S[1003]=function(a)a:unRegPush()super.dispose(a)end
S[1004]=function(a)a:unbindSetter()super.dispose(a)end
S[1005]=function(a)g.alertSuspend:showAlert(lang("translate_3805"))end
S[1006]=function(a)super.backPanel(a)a:_update()end
S[1007]=function(a)super.backPanel(a)a:updateLayout()end
S[1008]=function(a)super.closeHandler(a)a:endCallback()end
S[1009]=function(a)super.ctor(a)a.currentSelectItem=nil end
S[1010]=function(a)super.ctor(a)a.isDataInit=false end
S[1011]=function(a)super.ctor(a)a.rechargeNum=nil end
S[1012]=function(a)super.ctor(a)a:_initLayout()end
S[1013]=function(a)super.ctor(a)a:init()end
S[1014]=function(a)super.ctor(a)a:initData()end
S[1015]=function(a)super.ctor(a)a:initLayout()end
S[1016]=function(a)super.ctor(a)a:initLimitShopOpenFuns()end
S[1017]=function(a)super.ctor(a)a:initPanel()end
S[1018]=function(a)super.ctor(a)a:initUI()end
S[1019]=function(a)super.ctor(a)a:initlayout()end
S[1020]=function(a)super.ctor(a)a:regPush()end
S[1021]=function(a)super.ctor(a)a:regScUpdateUser()end
S[1022]=function(a)super.ctor(a)a:sceneReady()end
S[1023]=function(a)super.dispose(a)a.panel=nil end
S[1024]=function(a)super.dispose(a)a.proxy=nil end
S[1025]=function(a)super.dispose(a)a:removeNoter()end
S[1026]=function(a)super.downToSecondLayer(a)a._stopHeroNoter=true end
S[1027]=function(a)super.downToSecondLayer(a)a._stopNoter=true end
S[1028]=function(a)super.initData(a)a._max_enter_number=3 end
S[1029]=function(a)super.showFinished(a)a:_recircleTimer()end
S[1030]=function(a)super.showFinished(a)a:addArmBg()end
S[1031]=function(a)super.showFinished(a)a:initRotateList()end
S[1032]=function(a)super.showFinished(a)a:recircleTimer()end
S[1033]=function(a)if a._endCb then a._endCb()end end
S[1034]=function(a)if a._refreshLayout then a:_refreshLayout()end end
S[1035]=function(a)if a.timerComplete then a:timerComplete()end end
S[1036]=function(a)return g.mainData.configData:getConfig("opened_copy_chapters")end
S[1037]=function(a)return g.util:cloneSpriteToTexture(a.itemIcon)end
S[1038]=function(a,b)a.buy_num=a.buy_num+b end
S[1039]=function(a,b)a.elite_buy_attack_num=a.elite_buy_attack_num+b end
S[1040]=function(a,b)a.reinforce_cost=a.reinforce_cost+b end
S[1041]=function(a,b)if b then a:_enterBarrageRoom()end end
S[1042]=function(a,b)return a._marchMoveManager:changeEntityRate(b)end
S[1043]=function(a,b)return a._marchMoveManager:isEntityMoving(b)end
S[1044]=function(a,b)return a._marchMoveManager:stopEntityMove(b)end
S[1045]=function(a,b)return a.attrMap[b]or 0 end
S[1046]=function(a,b)return a.guildsData:getTileColorByGuildId(b)end
S[1047]=function(a,b)return a.heroUnionEncourageInfo:getAttr(b)end
S[1048]=function(a,b)return a.outputMap[b]or 0 end
S[1049]=function(a,b)return g.timeUtil:getDayTimeStringBySecond(b)end
S[1050]=function(a,b)return g.timeUtil:getDayTimeStringBySecond2(b)end
S[1051]=function(a,b)return g.timeUtil:getTimeString(b)end
S[1052]=function(a,b)return g.timeUtil:getTimeStringLongTime(b)end
S[1053]=function(a,b,c)return ActivityMenuBtn:new(c)end
S[1054]=function()g.moduleManager.open(g.panelNameConst.friendRecommendItem)end
S[1055]=function(a)AudioEngine.playEffectByID(762)AudioEngine.playMusicByID(100003)end
S[1056]=function(a)
CounsellorView=require("game.modules.counsellor.CounsellorViewOther")
return CounsellorView:new()
end
S[1057]=function(a)_ins=_ins or a:new()return _ins;end
S[1058]=function(a)a.Button_server:setBright(true)print("--------取消选中")end
S[1059]=function(a)a._autoAtk=not a._autoAtk return a._autoAtk end
S[1060]=function(a)a._dataClass._cardEndTime=0 a:close()end
S[1061]=function(a)a._listViewAchievementAdapter:dispose()a._listViewAchievementAdapter=nil end
S[1062]=function(a)a._listViewAdapter:resetData(a:getRealData())end
S[1063]=function(a)a._listViewAdapter:resetData(a:updateData())end
S[1064]=function(a)a._listViewRewardAdapter:dispose()a._listViewRewardAdapter=nil end
S[1065]=function(a)a._listViewTaskAdapter:dispose()a._listViewTaskAdapter=nil end
S[1066]=function(a)a._proxy:clearData()a:close()end
S[1067]=function(a)a._proxy:csCheckRecordByBrid(a._heroDto.battleRecordId)end
S[1068]=function(a)a._star:setStarNum(a.item.progress_level)end
S[1069]=function(a)a._star:setStarNum(a.item.star_level)end
S[1070]=function(a)a._timeLblAdapter:dispose()a._timeLblAdapter=nil end
S[1071]=function(a)a._timeLblAdapter:setLessTime(a:getLessTime())end
S[1072]=function(a)a._timeLblAdapter1:dispose()a:setlableState()end
S[1073]=function(a)a.data=nil a.rewardLV:removeAllItems()end
S[1074]=function(a)a.img_redpoint_talk:setVisible(a.proxy.chatRp)end
S[1075]=function(a)a.proxy:clearMap()a:clearIcon()end
S[1076]=function(a)a:_addTitleCell("_rewardTitleCell",6,400,222)end
S[1077]=function(a)a:_resetVisibleStatus(false)super.startMove_RotateList(a)end
S[1078]=function(a)a:addIcon(a.proxy:getSelectedItemsTb())end
S[1079]=function(a)a:clearTimer()a._proxy:resetHotData()end
S[1080]=function(a)darkGoldCopyData:bindSetter("left_num",a.updateNum,a)end
S[1081]=function(a)g.assetManager:loadRes"common/wujiangshengji_bao"g.assetManager:loadRes"common/wjlihuisjTX_renwu"end
S[1082]=function(a)g.assetManager:loadRes"common/zhuangbeixilianTX"g.assetManager:loadRes"common/zhuangbeixilianTX_tihuan"end
S[1083]=function(a)g.assetManager:loadRes"copy/zhandoushengliTX_hengfu_guang"g.assetManager:loadRes"legion/juntuanjianhseTX_lizixing"end
S[1084]=function(a)g.assetManager:removeRes"common/wujiangshengji_bao"g.assetManager:removeRes"common/wjlihuisjTX_renwu"end
S[1085]=function(a)g.assetManager:removeRes"common/zhuangbeixilianTX"g.assetManager:removeRes"common/zhuangbeixilianTX_tihuan"end
S[1086]=function(a)g.assetManager:removeRes"copy/zhandoushengliTX_hengfu_guang"g.assetManager:removeRes"legion/juntuanjianhseTX_lizixing"end
S[1087]=function(a)g.mainData.activityData:unbindSetter("singleRechargeChange",a)end
S[1088]=function(a)g.mainData.bagData:unbindSetter("bagChange",a)end
S[1089]=function(a)g.mainData.collectionData:setOtherInfo(a.data)end
S[1090]=function(a)g.mainData.contestData:unbindSetter("power",a)end
S[1091]=function(a)g.mainData.legionCopyData:unbindSetter("_reward_state_change",a)end
S[1092]=function(a)g.mainData.legionCrossFreightData:unbindSetter("_cardEndTime",a)end
S[1093]=function(a)g.mainData.legionCrossServerData:unbindSetter("_guild_post_change",a)end
S[1094]=function(a)g.mainData.starRainData:unbindSetter("isRain",a)end
S[1095]=function(a)g.mainData.statueCopyData:unbindSetter("left_num",a)end
S[1096]=function(a)g.mainData.userdata:unbindSetter("arena_coin",a)end
S[1097]=function(a)g.mainData.worldChampionData:unbindSetter("power",a)end
S[1098]=function(a)g.moduleManager.close(a:getName())end
S[1099]=function(a)g.moduleManager.open(g.panelNameConst.act4YearMainPanel)end
S[1100]=function(a)g.moduleManager.open(g.panelNameConst.actBingoPanel)end
S[1101]=function(a)g.moduleManager.open(g.panelNameConst.actDoubleGiftPanel)end
S[1102]=function(a)g.moduleManager.open(g.panelNameConst.actEightYearsPanel)end
S[1103]=function(a)g.moduleManager.open(g.panelNameConst.actHolidayCardPanel)end
S[1104]=function(a)g.moduleManager.open(g.panelNameConst.actNewYearPanel)end
S[1105]=function(a)g.moduleManager.open(g.panelNameConst.actSevenDayPanel)end
S[1106]=function(a)g.moduleManager.open(g.panelNameConst.activityBackPanel)end
S[1107]=function(a)g.moduleManager.open(g.panelNameConst.activityYuanxiaoPanel)end
S[1108]=function(a)g.moduleManager.open(g.panelNameConst.astrolabeHelpPanel)end
S[1109]=function(a)g.moduleManager.open(g.panelNameConst.awakeCopyMyInvitePanel)end
S[1110]=function(a)g.moduleManager.open(g.panelNameConst.babelTowerMainPanel)end
S[1111]=function(a)g.moduleManager.open(g.panelNameConst.bagArmPanel)end
S[1112]=function(a)g.moduleManager.open(g.panelNameConst.bagBrochurePanel)end
S[1113]=function(a)g.moduleManager.open(g.panelNameConst.bagCounsellorArmPanel)end
S[1114]=function(a)g.moduleManager.open(g.panelNameConst.bagCounsellorPanel)end
S[1115]=function(a)g.moduleManager.open(g.panelNameConst.bagGemPanel)end
S[1116]=function(a)g.moduleManager.open(g.panelNameConst.bagItemPanel)end
S[1117]=function(a)g.moduleManager.open(g.panelNameConst.bagSoulFragmentSweepPanel)end
S[1118]=function(a)g.moduleManager.open(g.panelNameConst.bagSoulJadePanel)end
S[1119]=function(a)g.moduleManager.open(g.panelNameConst.bagSoulPanel)end
S[1120]=function(a)g.moduleManager.open(g.panelNameConst.bagSpiritPanel)end
S[1121]=function(a)g.moduleManager.open(g.panelNameConst.bagWareHousePanel)end
S[1122]=function(a)g.moduleManager.open(g.panelNameConst.bagYanWuPanel)end
S[1123]=function(a)g.moduleManager.open(g.panelNameConst.barragePanel)end
S[1124]=function(a)g.moduleManager.open(g.panelNameConst.caishenPanel)end
S[1125]=function(a)g.moduleManager.open(g.panelNameConst.campaignPanel)end
S[1126]=function(a)g.moduleManager.open(g.panelNameConst.chatPanel)end
S[1127]=function(a)g.moduleManager.open(g.panelNameConst.classicsWarInvitePanel)end
S[1128]=function(a)g.moduleManager.open(g.panelNameConst.classicsWarMatchTeamInfoPanel)end
S[1129]=function(a)g.moduleManager.open(g.panelNameConst.collectionFashionExPanel)end
S[1130]=function(a)g.moduleManager.open(g.panelNameConst.collectionFashionPanel)end
S[1131]=function(a)g.moduleManager.open(g.panelNameConst.collectionGodAnimalPanel)end
S[1132]=function(a)g.moduleManager.open(g.panelNameConst.collectionGodArmPanel)end
S[1133]=function(a)g.moduleManager.open(g.panelNameConst.collectionHalidomPanel)end
S[1134]=function(a)g.moduleManager.open(g.panelNameConst.collectionPierrePanel)end
S[1135]=function(a)g.moduleManager.open(g.panelNameConst.collectionPloyPanel)end
S[1136]=function(a)g.moduleManager.open(g.panelNameConst.copyPanel)end
S[1137]=function(a)g.moduleManager.open(g.panelNameConst.drinkPanel)end
S[1138]=function(a)g.moduleManager.open(g.panelNameConst.fashionBookAttrPanel)end
S[1139]=function(a)g.moduleManager.open(g.panelNameConst.fashionBrightBookPanel)end
S[1140]=function(a)g.moduleManager.open(g.panelNameConst.festivalRedBagPanel)end
S[1141]=function(a)g.moduleManager.open(g.panelNameConst.findBackPanel)end
S[1142]=function(a)g.moduleManager.open(g.panelNameConst.firstRideInviteListPanel)end
S[1143]=function(a)g.moduleManager.open(g.panelNameConst.formationBookMasterPanel)end
S[1144]=function(a)g.moduleManager.open(g.panelNameConst.formationPanel)end
S[1145]=function(a)g.moduleManager.open(g.panelNameConst.friendPanel)end
S[1146]=function(a)g.moduleManager.open(g.panelNameConst.gameMasterPanel)end
S[1147]=function(a)g.moduleManager.open(g.panelNameConst.generalBookMainPanel)end
S[1148]=function(a)g.moduleManager.open(g.panelNameConst.godArmCopyPanel)end
S[1149]=function(a)g.moduleManager.open(g.panelNameConst.godArmRafflePanel)end
S[1150]=function(a)g.moduleManager.open(g.panelNameConst.godArmWashNotePanel)end
S[1151]=function(a)g.moduleManager.open(g.panelNameConst.handBookPanel)end
S[1152]=function(a)g.moduleManager.open(g.panelNameConst.heroPanel)end
S[1153]=function(a)g.moduleManager.open(g.panelNameConst.heroWashNotePanel)end
S[1154]=function(a)g.moduleManager.open(g.panelNameConst.legionCrossFreightBuyPanel)end
S[1155]=function(a)g.moduleManager.open(g.panelNameConst.legionCrossRecordPanel)end
S[1156]=function(a)g.moduleManager.open(g.panelNameConst.legionCrossRewardScanPanel)end
S[1157]=function(a)g.moduleManager.open(g.panelNameConst.legionCrossServerCreatePanel)end
S[1158]=function(a)g.moduleManager.open(g.panelNameConst.legionCrossServerJoinPanel)end
S[1159]=function(a)g.moduleManager.open(g.panelNameConst.legionCrossServerMemberPanel)end
S[1160]=function(a)g.moduleManager.open(g.panelNameConst.legionJoinPanel)end
S[1161]=function(a)g.moduleManager.open(g.panelNameConst.littleAssistantPanel)end
S[1162]=function(a)g.moduleManager.open(g.panelNameConst.monsterPanel)end
S[1163]=function(a)g.moduleManager.open(g.panelNameConst.onlineFestivalPanel)end
S[1164]=function(a)g.moduleManager.open(g.panelNameConst.onlineFestivalResetPanel)end
S[1165]=function(a)g.moduleManager.open(g.panelNameConst.onlineOpenPanel)end
S[1166]=function(a)g.moduleManager.open(g.panelNameConst.openBoxPanel)end
S[1167]=function(a)g.moduleManager.open(g.panelNameConst.ployMainPanel)end
S[1168]=function(a)g.moduleManager.open(g.panelNameConst.positionPanel)end
S[1169]=function(a)g.moduleManager.open(g.panelNameConst.preySpiritPanel)end
S[1170]=function(a)g.moduleManager.open(g.panelNameConst.raffleMainPanel)end
S[1171]=function(a)g.moduleManager.open(g.panelNameConst.raffleVipPanelRed)end
S[1172]=function(a)g.moduleManager.open(g.panelNameConst.ranklistPanel)end
S[1173]=function(a)g.moduleManager.open(g.panelNameConst.refineryCollectPanel)end
S[1174]=function(a)g.moduleManager.open(g.panelNameConst.rewardPanel)end
S[1175]=function(a)g.moduleManager.open(g.panelNameConst.spiritBookAttrPanel)end
S[1176]=function(a)g.moduleManager.open(g.panelNameConst.starSoulFormationPanel)end
S[1177]=function(a)g.moduleManager.open(g.panelNameConst.swapCountryPanel)end
S[1178]=function(a)g.moduleManager.open(g.panelNameConst.swapRedPanel)end
S[1179]=function(a)g.moduleManager.open(g.panelNameConst.topKingMatchPanel)end
S[1180]=function(a)g.moduleManager.open(g.panelNameConst.topKingTaskPanel)end
S[1181]=function(a)g.moduleManager.open(g.panelNameConst.townAffairPanel)end
S[1182]=function(a)g.moduleManager.open(g.panelNameConst.townBuildingListPanel)end
S[1183]=function(a)g.moduleManager.open(g.panelNameConst.treasureShopPanel)end
S[1184]=function(a)g.moduleManager.open(g.panelNameConst.trialRoadFunctionCompnent)end
S[1185]=function(a)g.moduleManager.open(g.panelNameConst.twinsBattleInvitedPanel)end
S[1186]=function(a)g.moduleManager.open(g.panelNameConst.unifyWorldChatPanel)end
S[1187]=function(a)g.moduleManager.open(g.panelNameConst.unifyWorldRankPanel)end
S[1188]=function(a)g.moduleManager.open(g.panelNameConst.unifyWorldRewardPanel)end
S[1189]=function(a)g.moduleManager.open(g.panelNameConst.vipPanel)end
S[1190]=function(a)g.moduleManager.open(g.panelNameConst.worldTeamRankPanel)end
S[1191]=function(a)g.moduleManager.open(g.sceneNameConst.mainScene)end
S[1192]=function(a)g.shopManager:openShopById(g.shopConst.SHOP_TYPE_HERO_LEGEND)end
S[1193]=function(a)g.shopManager:openShopById(g.shopConst.SHOP_TYPE_HONOUR)end
S[1194]=function(a)g.util.addLabelStrokeHex(a.lb_name,"000000")end
S[1195]=function(a)jointSkillCopyData:bindSetter("left_num",a.updateNum,a)end
S[1196]=function(a)pillCopyData:bindSetter("left_num",a.updateNum,a)end
S[1197]=function(a)proxy:fightForceClose()g.moduleManager.backScene()end
S[1198]=function(a)regNotification(CopyConsts.COPY_GET_FRESHER_REWARD,a.onFetchFresherReward,a)end
S[1199]=function(a)
regNotification(LegionCrossServerConst.LEGION_CROSS_SERVER_APPOINT_NOTE,a.getAppointNote,a)
end
S[1200]=function(a)require("game.modules.heroGoldTask.HeroGoldTaskProxy"):ins():enterPanel()end
S[1201]=function(a)require("game.modules.robGrain.RobGrainProxy"):ins():enterRobGrain()end
S[1202]=function(a)super.backScene(a)AudioEngine.playEffectByID(115)end
S[1203]=function(a)super.backScene(a)BarrageProxy:showBarrageLayer(true)end
S[1204]=function(a)super.closeHandler(a)a:endCallback(0)end
S[1205]=function(a)super.ctor(a)a.itemChoose={}end
S[1206]=function(a)super.ctor(a)a.rechargeLV={}end
S[1207]=function(a)super.ctor(a)a.taskDB={}end
S[1208]=function(a)super.ctor(a)a.type_panel={}end
S[1209]=function(a)super.hideScene(a)AudioEngine.stopEffectByID(115)end
S[1210]=function(a)if a._is_play_effect then return end a:close()end
S[1211]=function(a)local b=a.item.dbItem.des return b end
S[1212]=function(a)local b=a:getCityDb()return b.flag end
S[1213]=function(a)local b=g.mainData.userdata.guildwar_close return false end
S[1214]=function(a)local b=false a.image_red:setVisible(b)end
S[1215]=function(a)local b={}b.Button_challenge=50 return b end
S[1216]=function(a)local b={}b.Button_jinjie=2 return b end
S[1217]=function(a)return a._curMapData:getItemsData():getMapObjectsDto()end
S[1218]=function(a)return a._motionContainer:getInnerContainer():getPositionX()end
S[1219]=function(a)return a.member_type==1 or a.member_type==2 end
S[1220]=function(a)return a.reinforce_exp>0 or a.reinforce_level>1 end
S[1221]=function(a)return a.v1,a.v2,a.v3 end
S[1222]=function(a)return g.mainData.userdata.level>=a.openLevel end
S[1223]=function(a)return g.mainData.worldChampionData:getCruStateDto().state end
S[1224]=function(a)return not g.util:tableIsNil(a.DoBattleQueue)end
S[1225]=function(a,b)FormationTipUtil:showFcTip()if true then return end end
S[1226]=function(a,b)a._all_member_num=tonumber(b or 0)end
S[1227]=function(a,b)a._arm=b a:addArm()end
S[1228]=function(a,b)a._build_id=b a:updateLayout()end
S[1229]=function(a,b)a._curPage=b a:refreshUI()end
S[1230]=function(a,b)a._cur_type_index=b a:updateRechargeList()end
S[1231]=function(a,b)a._data=b a:udpateLayout()end
S[1232]=function(a,b)a._data=b a:updateLayout()end
S[1233]=function(a,b)a._guild_icon=b a._guild_icon_change=true end
S[1234]=function(a,b)a._item=b a:_refreshLayout()end
S[1235]=function(a,b)a._item=b a:addItem()end
S[1236]=function(a,b)a._type=b a:updateList()end
S[1237]=function(a,b)a.currentSelectedButton=b a:setComposeBtStatus()end
S[1238]=function(a,b)a.data=b a:initCell()end
S[1239]=function(a,b)a.dayIndex=b a:setListData()end
S[1240]=function(a,b)a.heroInfo=b a:addArmature()end
S[1241]=function(a,b)a.isActivate=b a:_setCalculateFlag()end
S[1242]=function(a,b)a.item=b a:addItem()end
S[1243]=function(a,b)a.item=b a:updateValue()end
S[1244]=function(a,b)a.lb_desc:setText(b.des)end
S[1245]=function(a,b)a.listData=b a:refreshListView()end
S[1246]=function(a,b)a.loginCbFun=b a:getHostInfo()end
S[1247]=function(a,b)a.progress_level=b a:_calculateAttr()end
S[1248]=function(a,b)a.reinforce_level=b a:_calculateAttr()end
S[1249]=function(a,b)a.tabIndex=b a:refreshPlayerData()end
S[1250]=function(a,b)a:updateBuyNum(a._buy_num+b)end
S[1251]=function(a,b)g.linkTargetManager:linkById(a,b)end
S[1252]=function(a,b)g.mainData.collectionData:parseData(b)end
S[1253]=function(a,b)g.mainData.collectionData:setInfo(b)end
S[1254]=function(a,b)g.mainData.legionCrossServerData:updateLeader(b)end
S[1255]=function(a,b)g.mainData.topKingData:parseData(b)end
S[1256]=function(a,b)g.mainData.userdata:delExecution(b)end
S[1257]=function(a,b)table.insert(a.DoBattleQueue,b)end
S[1258]=function(a,b)table.insert(a._slotList,b)end
S[1259]=function(a,b)return LinkTargetTypeConst.TARGET_TYPE_IDS[tonumber(b)]end
S[1260]=function(a,b)return a.datas[tostring(b)]end
S[1261]=function(a,b)return a["fight_force"]>b["fight_force"]end
S[1262]=function(a,b)return a["protection_unionMap"][b]or false end
S[1263]=function(a,b)return g.mainData.userdata.gold>=b end
S[1264]=function(a,b,c)a:addItemToMap(b,c)end
S[1265]=function(a,b,c)a:addSkillItem(b,c)end
S[1266]=function(a,b,c)if b then b(c)end end
S[1267]=function(a)a._bg:setTouchEnabled(true)a:showPointOutside()end
S[1268]=function(a)a._cb(a._isSelect)a:close()end
S[1269]=function(a)a._heroIcon:dispose()super.dispose(a)end
S[1270]=function(a)a._listView:dispose()super.dispose(a)end
S[1271]=function(a)a._listViewAdapter:dispose()super.dispose(a)end
S[1272]=function(a)a._resourcesUI:backShow()super.backPanel(a)end
S[1273]=function(a)a.chatComponent:removeNote()super.hideScene(a)end
S[1274]=function(a)a.formationScene=nil a.ui:removeFromParentAndCleanup(true)end
S[1275]=function(a)a.heroInfo=nil a.lable_des:setText(" ")end
S[1276]=function(a)a.heroUnionEncourageInfo=FormationProxy:ins().heroFormationInfo.heroUnionEncourageInfo end
S[1277]=function(a)a.isSelect=false a.btn_tab:setBright(true)end
S[1278]=function(a)a.isSelect=false a.image_hero:setVisible(false)end
S[1279]=function(a)a.isSelect=false a.img_choose:setVisible(false)end
S[1280]=function(a)a.itemLayer:removeFromParentAndCleanup(true)a.itemLayer=nil end
S[1281]=function(a)a.lb_refreshCd:setVisible(false)a._isInCd=false end
S[1282]=function(a)a.panel:getUIByName("Image_zhuweiRedP"):setVisible(false)end
S[1283]=function(a)a.proxy.itemChoose={}a.proxy=nil end
S[1284]=function(a)a.rewardLV:removeAllItems()super.clearData(a)end
S[1285]=function(a)a.tip:removeFromParentAndCleanup(true)a.tip=nil end
S[1286]=function(a)a.ui:getUIByName("Button_fashionChange"):setVisible(false)end
S[1287]=function(a)a:initlayout()a:setOutSideClose(true,false)end
S[1288]=function(a)a:removeNote()g.assetManager:removeRes("common/zhanhunxiangqianTX")end
S[1289]=function(a)a:updateMaterials()a:setCanOperate(a.isCanOperate)end
S[1290]=function(a)g.guideManager:unregister(a)a:removeNote()end
S[1291]=function(a)g.moduleManager.backScene()super.closeHandler(a)end
S[1292]=function(a)sendNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_CLOSE_SETTING)a:close()end
S[1293]=function(a)super.backPanel(a)a._resourcesUI:backShow()end
S[1294]=function(a)super.closeHandler(a)g.moduleManager.backScene()end
S[1295]=function(a)if a.ListView_item then a.ListView_item:removeAllItems()end end
S[1296]=function(a)if a.ListView_show then a.ListView_show:removeAllItems()end end
S[1297]=function(a)if a.ListView_showreward then a.ListView_showreward:removeAllItems()end end
S[1298]=function(a)if a._icon then a._icon:showStar()end end
S[1299]=function(a)if a._info_data then return a._info_data["member_limit"]end end
S[1300]=function(a)if a._listView then a._listView:removeAllItems()end end
S[1301]=function(a)if a._list_view then a._list_view:removeAllItems()end end
S[1302]=function(a)if a._timeLblAdapter then a._timeLblAdapter:dispose()end end
S[1303]=function(a)if a.build_spine then a.build_spine:dispose()end end
S[1304]=function(a)if a.itemInfo.isNew then a:addNewTip()end end
S[1305]=function(a)if a.listView then a.listView:removeAllItems()end end
S[1306]=function(a)if a.listViewGift then a.listViewGift:removeAllItems()end end
S[1307]=function(a)if a.rpNode_root then a.rpNode_root:getState()end end
S[1308]=function(a)if a.rpNode_root then a.rpNode_root:updateState()end end
S[1309]=function(a)if a.tmpData then a.tmpData.canEliteSweep=false end end
S[1310]=function(a)if not a._data then return end a:updateLayout()end
S[1311]=function(a)local b=a._rankDataMap[a.rankTabIndex]return b end
S[1312]=function(a)local b=a:getConfig()return b["mission_daily_limit"]end
S[1313]=function(a)local b={}b["Button_all"]=2 return b end
S[1314]=function(a)local b={}b["Button_attr"]=2 return b end
S[1315]=function(a)local b={}b["Button_back"]=4 return b end
S[1316]=function(a)local b={}b["Button_battle"]=2 return b end
S[1317]=function(a)local b={}b["Button_buy"]=2 return b end
S[1318]=function(a)local b={}b["Button_check"]=2 return b end
S[1319]=function(a)local b={}b["Button_equip"]=2 return b end
S[1320]=function(a)local b={}b["Button_evaluate"]=2 return b end
S[1321]=function(a)local b={}b["Button_fuhuo"]=530 return b end
S[1322]=function(a)local b={}b["Button_get"]=2 return b end
S[1323]=function(a)local b={}b["Button_send"]=2 return b end
S[1324]=function(a)local b={}b["Button_sure"]=2 return b end
S[1325]=function(a)local b={}b["CheckBox_12"]=65 return b end
S[1326]=function(a)local b={}b["Image_frame"]=58 return b end
S[1327]=function(a)local b={}b["Image_iconBg2"]=2 return b end
S[1328]=function(a)return a.activityId or a.actTab[1].id end
S[1329]=function(a)return a:selectedDataByType(a:getArm(),"item")end
S[1330]=function(a)return a:selectedDataByType(a:getComposeTreasure(),"item")end
S[1331]=function(a)return a:selectedDataByType(a:getHero(),"hero")end
S[1332]=function(a)return a:selectedDataByType(a:getRefineryAwake(),"awake")end
S[1333]=function(a)return a:selectedDataByType(a:getRefineryBrochure(),"item")end
S[1334]=function(a)return a:selectedDataByType(a:getRefineryGodAnimal(),"item")end
S[1335]=function(a)return a:selectedDataByType(a:getRefineryPet(),"item")end
S[1336]=function(a)return a:selectedDataByType(a:getRefinerySpirit(),"item")end
S[1337]=function(a)return a:selectedDataByType(a:getRefineryYanWu(),"item")end
S[1338]=function(a)return g.festivalManager:getDb(a:getActivityName())end
S[1339]=function(a)return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_4YEAR_MISSION)end
S[1340]=function(a)return math.floor(a._fightScene:getLessBleedPercent_daily())end
S[1341]=function(a,b)a._id=b a:setItemInfo(b)end
S[1342]=function(a,b)a._priority=b a:setTouchPriority(b)end
S[1343]=function(a,b)a.isShowItem=b a:setVisible(b)end
S[1344]=function(a,b)a:_creatHeroInfoMap(b)a:regPushCallback()end
S[1345]=function(a,b)a:onAddArming(b)a:updateCallback()end
S[1346]=function(a,b)a:removeItem()a:setItem(b)end
S[1347]=function(a,b)a:stopAutoWash()a:setItem(b)end
S[1348]=function(a,b)super.ctor(a)a.data=b end
S[1349]=function(a,b)if a._failCb then a._failCb()end end
S[1350]=function(a,b)if b then return a:getRowById(b)end end
S[1351]=function(a,b)local c=a:getRowById(b)return c end
S[1352]=function(a,b)return HeroProxy:ins():checkOpenWash(b)end
S[1353]=function(a,b)return a:getAttrs()[b]or 0 end
S[1354]=function(a,b)return g.databaseManager.activityChickenReader:getRowById(b)end
S[1355]=function(a,b)return g.databaseManager.activityStarRainReader:getRowById(b)end
S[1356]=function(a,b)return g.databaseManager.armWashReader:getRowById(b)end
S[1357]=function(a,b)return g.databaseManager.bagDBReader:getBagById(b)end
S[1358]=function(a,b)return g.databaseManager.payReader:getRowById(b)end
S[1359]=function(a,b)return g.databaseManager.vipReader:getChargeRequire(b)end
S[1360]=function(a,b)return g.mainData.astrolabeData:checkCanLightById(b)end
S[1361]=function(a,b)return g.mainData.astrolabeData:isNodeLight(b)end
S[1362]=function(a,b)return g.mainData.bagData:getGridMaxNum(b)end
S[1363]=function(a,b)return g.mainData.bagData:getItemNumByBagType(b)end
S[1364]=function(a,b)return g.mainData.bingFuData.bingFuMap[b]end
S[1365]=function(a,b)return g.mainData.godArmRaffleData:getCurLuckNumById(b)end
S[1366]=function(a,b)return g.mainData.greatSealData.greatSealMap[b]end
S[1367]=function(a,b)return g.mainData.halidomData.halidomMap[b]end
S[1368]=function(a,b)return g.mainData.heroFormationData:getHeroInfo(b)end
S[1369]=function(a,b)return g.mainData.heroFormationData:getPartnerHeroInfo(b)end
S[1370]=function(a,b)return g.mainData.heroLegendCopyData:getInfoByChapterId(b)end
S[1371]=function(a,b)return g.mainData.heroLegendCopyData:getStronghInfoByChapter(b)end
S[1372]=function(a,b)return g.mainData.herosData:getHeroInfo(b)end
S[1373]=function(a,b)return g.mainData.huntDeerData:checkNeedStopTime(b)end
S[1374]=function(a,b)return g.mainData.huntDeerData:getOccupyItemByCityId(b)end
S[1375]=function(a,b)return g.mainData.statueCopyData:getInfoByChapterId(b)end
S[1376]=function(a,b)return g.mainData.statueCopyData:getStronghInfoByChapter(b)end
S[1377]=function(a,b)return g.mainData.superMapData:getRankList(b)end
S[1378]=function(a,b)return g.mainData.superMapData:getSelfRankInfo(b)end
S[1379]=function(a,b)return g.timeUtil:getDayTimeStringBySecond(b,true)end
S[1380]=function(a,b)return"ecd7b7",ccc3(0xec,0xd7,0xb7)end
S[1381]=function(a,b,c)return HeroUtil:getArmUnionState(b,c)end
S[1382]=function(a,b,c)return darkGoldCopyData:checkCanGetBoxByIndex(b,c)end
S[1383]=function(a,b,c)return jointSkillCopyData:checkCanGetBoxByIndex(b,c)end
S[1384]=function(a,b,c)return pillCopyData:checkCanGetBoxByIndex(b,c)end
S[1385]=function(a,b,c,d)if d then d()end end
S[1386]=function(a)a._autoBusy=true a._autoBusySince=a:_getNowSec()end
S[1387]=function(a)a._listViewAdapter:resetData(a.proxy:getGemData())end
S[1388]=function(a)a._listViewAdapter:resetData(a.proxy:getGoodsData())end
S[1389]=function(a)a._listViewAdapter:resetData(a.proxy:getOpenFuncList())end
S[1390]=function(a)a._listViewAdapter:resetData(a.proxy:listData())end
S[1391]=function(a)a._listViewUserAdapter:resetData(a.dto.dbData.reward)end
S[1392]=function(a)a._pageNavigator:setCurrentPage(a._pageNavigator._totalNum or 1)end
S[1393]=function(a)a._proxy:sendMultiRaffleServer(a._raffle_id,a.costTypeTen)end
S[1394]=function(a)a._proxy=ArmProxy:ins()a:initLayout()end
S[1395]=function(a)a._proxy=beautyTokenProxy:ins()a:initLayout()end
S[1396]=function(a)a._selectDataList=a._selectDataList or{}return a._selectDataList end
S[1397]=function(a)a.enemyRP:setVisible(g.mainData.mineData.bNewEnemy)end
S[1398]=function(a)a.label_token_value:setText(g.mainData.userdata.arena_coin)end
S[1399]=function(a)a.lb_challengeNum:setText(a.proxy:defeatTimes())end
S[1400]=function(a)a.lb_challengeNum:setText(a.proxy:getCanAttackTimes())end
S[1401]=function(a)a.lb_times:setText(a.proxy:getEliteAttackTimes())end
S[1402]=function(a)a.panel:removeFromParentAndCleanup(true)super.dispose(a)end
S[1403]=function(a)a.proxy:clearIsNew(3)super.dispose(a)end
S[1404]=function(a)a.proxy:clearMap()a.slot:clearIcon()end
S[1405]=function(a)a.proxy:delLives()g.moduleManager.backScene()end
S[1406]=function(a)a.proxy=ActBingoProxy:ins()a:initLayout()end
S[1407]=function(a)a.proxy=ActHeroesTreasureProxy:ins()a:initLayout()end
S[1408]=function(a)a.proxy=FormationProxy:ins()a:initLayout()end
S[1409]=function(a)a.redImage:setVisible(a.proxy:getCollectRed())end
S[1410]=function(a)a.rewardLVA:dispose(a)super.dispose(a)end
S[1411]=function(a)g.guideManager:register(a)super.showFinished(a)end
S[1412]=function(a)g.guideManager:unregister(a)super.dispose(a)end
S[1413]=function(a)g.moduleManager.forceCloseAllPanel()g.firstRideManager:openMainPanel()end
S[1414]=function(a)g.moduleManager.open(g.panelNameConst.imageIntroductionPanel,6)end
S[1415]=function(a)g.moduleManager.open(g.panelNameConst.introductionPanel,29)end
S[1416]=function(a)g.moduleManager.open(g.panelNameConst.introductionPanel,39)end
S[1417]=function(a)g.moduleManager.open(g.panelNameConst.introductionPanel,4)end
S[1418]=function(a)g.moduleManager.open(g.panelNameConst.introductionPanel,83)end
S[1419]=function(a)g.moduleManager.open(g.panelNameConst.introductionPanel,84)end
S[1420]=function(a)g.uiEffectUtil:playFadeIn(a._blackBg,0,20)end
S[1421]=function(a)g.util.addLabelStrokeHex(a.lb_rank,"000000",2)end
S[1422]=function(a)regNotification(g.menuConst.NOTE_MAIN_MENU_OPEN,a.checkNewBtnIsOpen,a)end
S[1423]=function(a)regNotification(g.menuConst.NOTE_TOWN_MAIN_MENU_SHOW_RED_POINT,a._setMenuRedPoint,a)end
S[1424]=function(a)regNotification(g.noteConst.ARENACS_FETCH_REWARD,a.onFetchReward,a)end
S[1425]=function(a)regNotification(g.noteConst.ARM_ADD_ATT_PLAY_ACTION,a.onPlay,a)end
S[1426]=function(a)regNotification(g.noteConst.BABEL_TOWER_BAG_DATA_CHANGE,a._update,a)end
S[1427]=function(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a._noteBagChangeHandler,a)end
S[1428]=function(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.addMaterial,a)end
S[1429]=function(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)end
S[1430]=function(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)end
S[1431]=function(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagDataChange,a)end
S[1432]=function(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onUpdate,a)end
S[1433]=function(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.regBagDataChange,a)end
S[1434]=function(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.updateItem,a)end
S[1435]=function(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.updateRedPoint,a)end
S[1436]=function(a)regNotification(g.noteConst.BAG_GUIDE_CLOSE,a.closePanel,a)end
S[1437]=function(a)regNotification(g.noteConst.DOTA_ELITE_SWEEP_STATE,a.onSweepStateChg,a)end
S[1438]=function(a)regNotification(g.noteConst.FORMATION_SET_ATTACK_SEQ,a.updateAttackSep,a)end
S[1439]=function(a)regNotification(g.noteConst.HERO_ADD_BINGSHU_OK,a.close,a)end
S[1440]=function(a)regNotification(g.noteConst.HUNSHI_TECH_REFRESH,a.refreshLines,a)end
S[1441]=function(a)regNotification(g.noteConst.LEVELREWARD_CLOSE_PANEL,a._lvupPanelClose,a)end
S[1442]=function(a)regNotification(g.noteConst.LEVELREWARD_CLOSE_PANEL,a.lvupPanelClose,a)end
S[1443]=function(a)regNotification(g.noteConst.NOTE_AVENTURE_FINISH,a.updateFinishLayer,a)end
S[1444]=function(a)regNotification(g.noteConst.NOTE_CHESS_CANCLE_DRAGITEM,a._boteCancleDragHandler,a)end
S[1445]=function(a)regNotification(g.noteConst.NOTE_CHESS_EQUIP_SUCCESS,a._noteEquipSuccessHandler,a)end
S[1446]=function(a)regNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_BAG,a.refreshUI,a)end
S[1447]=function(a)regNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_PVP_LIST,a.refreshUI,a)end
S[1448]=function(a)regNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_RANK,a.refreshUI,a)end
S[1449]=function(a)regNotification(g.noteConst.NOTE_CLEANBATTLE_BOSS_REFRESH_SHOP,a.refreshUI,a)end
S[1450]=function(a)regNotification(g.noteConst.NOTE_CLEANBATTLE_PHASE_CHANGE,a.refresh,a)end
S[1451]=function(a)regNotification(g.noteConst.NOTE_DOTA_PURGATORY_SWEEP_STATE,a.onSweepStateChg,a)end
S[1452]=function(a)regNotification(g.noteConst.NOTE_FRESH_RANKLISE_PRAISE,a.clearPraise,a)end
S[1453]=function(a)regNotification(g.noteConst.NOTE_LEGION_BATTLE_REPORT,a.recieveReportDataNoter,a)end
S[1454]=function(a)regNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_PLAYERINFO_SHOW,a.closeMenu,a)end
S[1455]=function(a)regNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_CREATE,a.createResponse,a)end
S[1456]=function(a)regNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_LEADER_UPDATE,a.updateCell,a)end
S[1457]=function(a)regNotification(g.noteConst.NOTE_NINE_YERAS_ITEM_REFRESH,a.refreshPanel,a)end
S[1458]=function(a)regNotification(g.noteConst.NOTE_REFRESH_CLAN_COIN_RED_POINT,a.setReNodeState,a)end
S[1459]=function(a)regNotification(g.noteConst.NOTE_SWAP_SELECT,a.updateSelect,a)end
S[1460]=function(a)regNotification(g.noteConst.NOTE_TKCEREMONY_BUY_EXP_REFRESH,a.onRefreshPanel,a)end
S[1461]=function(a)regNotification(g.noteConst.NOTE_TKCEREMONY_DISCOUNT_PACK_CHG,a.onRefreshPanel,a)end
S[1462]=function(a)regNotification(g.noteConst.NOTE_TKCEREMONY_TASK_CHG,a.onGetReward,a)end
S[1463]=function(a)regNotification(g.noteConst.OPENFUNC_REFRESH_ITEM,a.refreshItem,a)end
S[1464]=function(a)regNotification(g.noteConst.REFINERY_CELL_SELECTED,a.selectedStatus,a)end
S[1465]=function(a)regNotification(g.superMapConst.CC_NOTE_MAP_TASK_RP,a.setBtnRpState,a)end
S[1466]=function(a)regNotification(g.superMapConst.CC_NOTE_MAP_TASK_RP,a.setTaskRpState,a)end
S[1467]=function(a)regNotification(g.superMapConst.CC_NOTE_REFRESH_ONHOOK_REWARD,a.updateCell,a)end
S[1468]=function(a)regNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_END,a.battleEndPaly,a)end
S[1469]=function(a)regNotification(g.superMapConst.CC_PUSH_USER_MARCH_SPEED_UP,a.marchSpeedUpHandler,a)end
S[1470]=function(a)regNotification(g.superMapCopyConst.CC_PUSH_BUILD_RECERVE_REWARD,a.refreshUI,a)end
S[1471]=function(a)sendNotification(g.noteConst.ARM_EXT_MAIN_PANEL_CLOSE)super.close(a)end
S[1472]=function(a)super._addDefaultArmature(a)a.armature:setVisible(false)end
S[1473]=function(a)for b=1,SLOT_NUM do a:checkSlot(b)end end
S[1474]=function(a)for b=1,1 do a:clearArmatureByIndex(b)end end
S[1475]=function(a)if a._data.isPass then super.setSelected(a)end end
S[1476]=function(a)if a._drawSoundId then AudioEngine.stopEffect(a._drawSoundId)end end
S[1477]=function(a)if a._effectSoundId then AudioEngine.stopEffect(a._effectSoundId)end end
S[1478]=function(a)if a._item==nil then return end a:updateView()end
S[1479]=function(a)if g.mainData.userdata.classic_war_close then return false end return true end
S[1480]=function(a)
if g.mainData.userdata.soul_stone_recruit_close then
return false
end
return true
end
S[1481]=function(a)if not phaseArry then phaseArry=a:reBuildPhase()end return phaseArry end
S[1482]=function(a)if#a.invitedTb>0 then return true else return false end end
S[1483]=function(a)if(a.onButtonCallback)then a.onButtonCallback(a)end end
S[1484]=function(a)local b=HeroLegendStronghProxy:ins()return b:getStronghId()end
S[1485]=function(a)local b=a._reward a._listView:resetData(b)end
S[1486]=function(a)local b=a:_getDb()return b.auto_pass==0 end
S[1487]=function(a)return a._timeConfig.endTime-g.timeManager:getServerTime()end
S[1488]=function(a)return a:getActEndTime()-g.timeManager:getServerTime()end
S[1489]=function(a)return{g.mainData.awakeCopyData,g.mainData.awakeCopyTeamData}end
S[1490]=function(a)return{g.mainData.heroFormationData,g.mainData.bagData}end
S[1491]=function(a)return{g.mainData.herosData,g.mainData.bagData}end
S[1492]=function(a)return{g.mainData.herosData,g.mainData.heroFormationData}end
S[1493]=function(a)return{g.mainData.legionData,g.mainData.legionBattleFightData}end
S[1494]=function(a)return{g.mainData.userdata,g.mainData.bagData}end
S[1495]=function(a,b)a._img_head=b.data a:addHeadImage()end
S[1496]=function(a,b)a._info_data.post=b a._guild_post_change=true end
S[1497]=function(a,b)a._info_data.qq=b a._guild_qq_change=true end
S[1498]=function(a,b)a.advance_level=b or 0 a:_calculateAttr()end
S[1499]=function(a,b)a.lb_desc:setText(b.dbItem.des)end
S[1500]=function(a,b)a.motionArmature:getAnimation():setSpeedScale(b)end
