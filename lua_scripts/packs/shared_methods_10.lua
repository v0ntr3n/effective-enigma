local S=require("packs.init").S
S[6751]=function(a)
local b=a:getEndTime()-g.timeManager:getServerTime()
a.lb_time:setText(string.format("%s",g.timeUtil:getDayTimeStringBySecond(b)))
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.lb_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(b)
a._listViewAdapter:resetData(a.proxy:getGoodsData())
end
S[6752]=function(a)
local b=a:getGod(true)
local c={}
for d,e in ipairs(b)do
if e.tempItemType==g.itemConsts.ITEM_TYPE_GODARM_GEM then
local f=clone(e)
if e.dbItem.quality<=g.itemQualityConst.ITEN_QUALITY_PURPLE then
table.insert(c,f)
end
else
if e.dbItem.quality<=g.itemQualityConst.ITEN_QUALITY_PURPLE then
table.insert(c,e)
end
end
end
return c
end
S[6753]=function(a)
local b=g.mainData.superMapMapData:getUserData()
local c=b:getSelfBaseUserWarInfo()
local d=c.State
if d==g.superMapConst.EGuildWarUserState.GWUS_WATCH or d==g.superMapConst.EGuildWarUserState.GWUS_DEAD or d==g.superMapConst.EGuildWarUserState.GWUS_GAME_OVER then
a.Panel_guanzhan:setVisible(true)
else
a.Panel_guanzhan:setVisible(false)
end
a.Image_dieBg:setVisible(d==g.superMapConst.EGuildWarUserState.GWUS_GAME_OVER)
end
S[6754]=function(a)
local b=function()
a._selected_index=a.proxy.rankTabIndex
a:refreshrankTabIndex()
a:refreshContent();
a:refreshSelfData();
a._lb_des:setVisible(a.proxy.rankTabIndex==3)
end
if a.proxy.rankTabIndex==1 then
a.proxy:getTeamRankListData(b)
elseif a.proxy.rankTabIndex==2 then
a.proxy:getPersonRankListData(b)
else
a.proxy:getSmashRankList(b)
end
end
S[6755]=function(a)local b={}b.Button_levelUpFive=function()a:onButtonLvUp(5)end b.Button_levelUp=function()a:onButtonLvUp(1)end b.Image_exp1=function()a:onTouchSlot(1)end b.Image_exp2=function()a:onTouchSlot(2)end b.Image_exp3=function()a:onTouchSlot(3)end b.Image_exp4=function()a:onTouchSlot(4)end return b end
S[6756]=function(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_type_1"]=function()a:onBtn(1)end
b["Button_type_2"]=function()a:onBtn(2)end
b["Button_type_3"]=function()a:onBtn(3)end
for c=1,9 do
b["Image_attack1_frame_"..c]=function()a:onIcon(c)end
end
return b
end
S[6757]=function(a)
local b={}
b["Button_exit"]=function()a:close()end
b["Button_genghuan"]=function()a:onButtonChange()end
b["Button_xiexia"]=function()a:onButtonTakeOff()end
b["Button_jinjie"]=function()a:onButtonProgress()end
b["Button_awake"]=function()a:onButtonCompose()end
b["Button_get"]=function()a:onButtonGet()end
return b
end
S[6758]=function(a,b)
super.ctor(a)
a:_intData(b)
a:setSize(CCSize(a.totalSize,15))
a:setRotation(a.angle)
a:setAnchorPoint(ccp(1,0.5))
a:setPosition(a.ep)
a:_creatLine()
a._schedulerId=CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(function(b)
a:_linAction(b)
end,0,false)
end
S[6759]=function(a,b)
if a._rewardDatas[b]then
return a._rewardDatas[b]
end
a._rewardDatas[b]={}
local c=g.databaseManager.superMapRewardReader:getIdsByConditionStr(string.format('reward_type = "%d"',b))
for d,e in pairs(c)do
local f=g.databaseManager.superMapRewardReader:getRowById(e)
table.insert(a._rewardDatas[b],f)
end
return a._rewardDatas[b]
end
S[6760]=function(a,b)
if a._taskDatas[b]then
return a._taskDatas[b]
end
a._taskDatas[b]={}
local c=g.databaseManager.superMapTaskReader:getIdsByConditionStr(string.format('target_type = "%d"',b))
for d,e in pairs(c)do
local f=g.databaseManager.superMapTaskReader:getRowById(e)
table.insert(a._taskDatas[b],f)
end
return a._taskDatas[b]
end
S[6761]=function(a,b)
if a.itemIcon==nil then
a.itemIcon=g.priceIconFactory:createIconById(g.priceTypeConst.HERO,b,1,g.priceTypeConst.TYPE_5,false)
a.itemIcon:setPosition(ccp(a.img_icon:getPositionX(),a.img_icon:getPositionY()))
a:addChild(a.itemIcon)
else
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
a:addHeroIcon(b)
end
end
S[6762]=function(a,b)
if b then
a.strongh_info={}
for c,d in pairs(b)do
local e={}
c=tonumber(c)
e["is_pass"]=false
if d["passed"]and d["passed"]==1 then
e["is_pass"]=true
end
local f=BitArray:new()
f:setDecimal2BitArray(d["star_status"])
e["get_reward"]=f
a.strongh_info[c]=e
end
end
end
S[6763]=function(a,b)
if(b==nil)then
b={}
for c=1,6 do
b[c]={{},{},{},{},{},{}}
end
end
b=toarray(b)
for d=1,6 do
local e=SoulSkillInfo:new()
e:init(b[d]or{},d)
a["soulSkill"][d]=e
end
end
S[6764]=function(a,b)
local c=g.databaseManager.superMapBuilderReader:getRowById(b:getPlaceItemId())
local d={
tileObjectDto=b,
isSmall=false,
imgName=c.build_res
}
local e=SuperMapItemFactory:createItem(d)
for f,h in pairs(e)do
if(h:isItemValid())then
a:createAndAddNewItemToMap(h,b)
a:setItemLocalZOrder(h,b.mapCoorDto)
else
h:dispose()
end
end
end
S[6765]=function(a,b)
local c=g.databaseManager.superMapRobBuilderReader:getRowById(b:getPlaceItemId())
local d={
tileObjectDto=b,
isSmall=false,
imgName=c.build_res
}
local e=SuperMapItemFactory:createItem(d)
for f,h in pairs(e)do
if(h:isItemValid())then
a:createAndAddNewItemToMap(h,b)
a:setItemLocalZOrder(h,b.mapCoorDto)
else
h:dispose()
end
end
end
S[6766]=function(a,b,c)
super.ctor(a)
a._proxy=CleanBattleBossProxy:ins()
a._dataClass=g.mainData.cleanBattleBossData
a._tempWidgetTable={}
a._curPage=a._dataClass.PERSONAL
a._timeAdapterTab={}
a._listView=nil
a._tabButtonList=nil
a._rewardPosPanelTab={}
a._bossResPath=""
a._bossArmature=nil
a._proxy:checkDataAvialable(function()
a:dataReady()
end)
end
S[6767]=function(a,b,c)
local d=a._listViewAdapter:getCurrentScrollPercent()
a.img_bg:setPosition(ccp(-(a.bgw*d/100)+a.bg_x_dis,320))
if d>=100 then
a.img_bg:setPosition(ccp(-(a.bgw)+a.bg_x_dis,320))
end
if d<=0 then
a.img_bg:setPosition(ccp(0+a.bg_x_dis,320))
end
end
S[6768]=function(a,b,c)
local d=g.mainData.userdata.currentConfig.gildGold_reset
g.spendManager:spendByInfo(g.priceTypeConst.GOLD,d)
b.gildGoldRoute=0
b.gildGoldGifts={}
b._gildGoldGiftPointUsed=0
b.heroAttrInfo:updateGildGoldGiftMap()
b.heroAttrInfo:setCalculateFlag()
b.heroAttrInfo:_calculateAttr()
g.mainData.heroFormationData:calculateAttrGiftAddAll()
sendNotification(g.noteConst.GILD_GOLD_GIFT_CHANGE)
if c then
c()
end
end
S[6769]=function(a,b,c)
local d=g.mainData.userdata.currentConfig.trayGold_reset
g.spendManager:spendByInfo(g.priceTypeConst.GOLD,d)
b.trayGoldRoute=0
b.trayGoldGifts={}
b._trayGoldGiftPointUsed=0
b.heroAttrInfo:updateTrayGoldGiftMap()
b.heroAttrInfo:setCalculateFlag()
b.heroAttrInfo:_calculateAttr()
g.mainData.heroFormationData:calculateAttrGiftAddAll()
sendNotification(g.noteConst.TRAY_GOLD_GIFT_CHANGE)
if c then
c()
end
end
S[6770]=function(a,b,c,d)
local e=a.dbItem["attrBaseMap"][b]or 0
local f=a.dbItem["attrGrowMap"][b]or 0
local g,h=a:getProgressMax()
local i=a.progress_level+a.progress_rank*h
local j=a.dbItem["attrProgressAddMap"][i][b]or 0
local k=(e+(c-1)*f+j)
return k
end
S[6771]=function(a)a._proxy=nil a._arm=nil a._cost_item_nums=nil a._forhead_item_nums=nil a._cost_icons=nil a._cost_icon_labels=nil a._is_play_effect=nil a._bag_is_update=nil a._lst_send_success=nil if a._list_adapter then a._list_adapter:dispose()end a._list_adapter=nil a._cur_level=nil a._limit_level=nil a:removeNoter()a.panel:removeFromParentAndCleanup(true)super.dispose(a)end
S[6772]=function(a)
a.lGetListLab:setVisible(false)
a.confirmBtn:setVisible(false)
a.envelopeUpPnl:setSize(CCSizeMake(POSCONST_ENVELOPE_UP.w,POSCONST_ENVELOPE_UP.h))
a.envelopeUpPnl:setPosition(ccp(POSCONST_ENVELOPE_UP.x,POSCONST_ENVELOPE_UP.y))
a.envelopeUpImg:setPosition(ccp(POSCONST_ENVELOPE_UP.w/2,POSCONST_ENVELOPE_UP.h/2-POSCONST_ENVELOPE_UP.yDiff))
a.envelopeDownImg:setPosition(ccp(POSCONST_ENVELOPE_DOWN.x,POSCONST_ENVELOPE_DOWN.y))
end
S[6773]=function(a)
a.panel=g.baseJsonUI:new("UI_Bag_herogrow")
a.bt_grow=a.panel:getUIByName("Button_grow")
a.img_lock=a.panel:getUIByName("Image_clock")
a.bt_grow:enableTitleStroke(ccc3(0x00,0x1d,0x32),1,true)
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a:openSwitchStatus()
a.panel:addEvent(a:createTabEvent())
end
S[6774]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_ListView_opponent_cell")
a:addChild(a.panel)
a.lable_fighting=a.panel:getUIByName("Label_num")
a.lable_name=a.panel:getUIByName("Label_name")
a.image_Icon=a.panel:getUIByName("Image_iconBg")
a.image_choose=a.panel:getUIByName("Image_choose")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[6775]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_paihang_juntuan_xiangqing_cell")
a:addChild(a.panel)
a.lable_fight=a.panel:getUIByName("Label_zhanli_num")
a.lable_name=a.panel:getUIByName("Label_name")
a.image_Icon=a.panel:getUIByName("Image_iconBg")
g.util.addLabelStrokeHex(a.lable_name,"000000")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[6776]=function(a)
a.panel=g.baseJsonUI:new("UI_hunshi_technology_upgrade")
a:initWidgetVariables(a.panel)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setOutSideClose(true,false,true)
a.item_list={}
a:initPanel()
a._effect_util=ArmSucessEffectUtil:new()
a._effect_util:regPanel(a.panel)
end
S[6777]=function(a)
a.panel=g.baseJsonUI:new("UI_jewel_purpleGold_data")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_tupodesc")
a._btnAttr=a.panel:getUIByName("Button_shuxing")
a._btnCost=a.panel:getUIByName("Button_xiaohao")
local b=a.panel:getUIByName("Label_title")
local c=a.args.arm
a.title=lang("ui_226")
b:setText(lang("translate_2159"))
end
S[6778]=function(a)
a.panel=g.baseJsonUI:new("UI_jewel_purpleGold_selecttips")
a:addWidget(a.panel)
a.labelDes=a.panel:getUIByName("Label_des")
a.labelGold=a.panel:getUIByName("Label_goldNum")
a.panelCost=a.panel:getUIByName("Panel_show")
a.imgGold=a.panel:getUIByName("Image_gold")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[6779]=function(a)
a.panel=g.baseJsonUI:new("UI_mythicalAnimal_info_skill")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.titlePanel=a.panel:getUIByName("Panel_4")
a._container=a.panel:getUIByName("Panel_container")
a.previewBtn=a.panel:getUIByName("Button_preview")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[6780]=function(a)super.ctor(a)a.is4Rpshow={}a.second=g.timeUtil:getSecondByString(g.openServerTime)a.activeTime={}a.achievementList={}a.isModuleRequestRepeat=false a.datas={}a:initListData()regNotification(g.netConst.SC_ACTIVITY_GETNEWACHIEVEMENT_OPEN_ONE,a.refreshDatas,a)regNotification(g.noteConst.FIXED_TIME_REACH,a._fixedTimeRefreshData,a)a.isRegNot=false a:creatRpNode()end
S[6781]=function(a)
local b=a.userData:getSelfBaseUserWarInfo()
local c=b.State
if c==g.superMapConst.EGuildWarUserState.GWUS_WATCH then
return a:_gwusWatch()
elseif c==g.superMapConst.EGuildWarUserState.GWUS_MARCH then
return a:_gwusMarch()
elseif c==g.superMapConst.EGuildWarUserState.GWUS_DEAD then
return a:_gwusDead()
elseif c==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK then
return a:_gwusDefAtk()
else
return a:_gwusGameOver()
end
end
S[6782]=function(a)local b=a:_creatArmture()a.armature=b b:setPosition(ccp(170,80))b:setScale(1.15)a.panel_hero:addChild(b)local c=function()b:setVisible(false)end local d=CCArray:create()d:addObject(CCDelayTime:create(.01))d:addObject(CCCallFunc:create(c))b:runAction(CCSequence:create(d))end
S[6783]=function(a)
local b=g.databaseManager.fashionReader:getRowById(a.data.fashion_id)
local c=g.databaseManager.currentConfigReader:getHeroTypeByUtid(g.mainData.userdata.utid)
a.armature=LihuiSprite:new()
a.armature:setId(b.lihui_id[c])
a._panel_lh:addChild(a.armature)
a.label_title:setText(b.name)
a.label_content:setText(a.data.des or"")
end
S[6784]=function(a)
local b=g.mainData.equipmentStoreData:getDbDataById(g.mainData.equipmentStoreData.curDbId)
local c=ImageView:create()
c:loadTexture(string.format("res/gameImage/arms_lh/%s.png",b.arms_lh))
c:setAnchorPoint(ccp(0.5,0.5))
c:setPosition(ccp(a.panel_hero:getContentSize().width/2,a.panel_hero:getContentSize().height/2))
a.panel_hero:addChild(c)
end
S[6785]=function(a)
local b=false
for c,d in ipairs(a.heroRoles)do
local e=d.sprite
local f=e:getParent()
local g=e:getParent():convertToWorldSpace(ccp(e:getPosition()))
local h=e:getRoleSize()
local i=a:isRectOutRect(g.x,g.y,h.width,h.height)
if i then
b=true
break
end
end
return b
end
S[6786]=function(a)
local b={}
for c,d in ipairs(a:getSpirit())do
if d.dbItem.if_exp==0 then
local e,f=d:getReinforceExp()
if(e>1 or f>0 or d.progress_level>0 or d.reinforce_exp>0)and d.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_BLUE then
table.insert(b,d)
end
end
end
a:sortSpiritItemHeighten(b)
return b
end
S[6787]=function(a)local b={}for c,d in pairs(a.iconsTb)do local e=d:getItemIcon()table.insert(b,e)local f=d:getIconQuality()local g=f:getParent():convertToWorldSpace(ccp(f:getPosition()))local h=a.panel:convertToNodeSpace(g)e:setPosition(h)a:addNode(e)end a:clearIcon()return b end
S[6788]=function(a,b)
if a._icon==nil then
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
a._icon:setAnchorPoint(CCPoint(0.5,0.5));
a._imgIcon:addChild(a._icon)
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b)
end
end
S[6789]=function(a,b)
if a.openSwitchTb[b]then
if not g.mainData.openSwitchData:isAlreadyOpen(a.openSwitchTb[b],true)then return false end
end
local c=a:findDbBagConfigById(b)
if c==nil then
b=BagConsts.DB_BAG_ITEM
c=a:findDbBagConfigById(b)
end
g.moduleManager.open(a.bagPanels[b][1],{index=a.bagPanels[b][2]})
end
S[6790]=function(a,b)
local c=b.item_price[1][1]
local d=b.item_price[1][2]
if a._moneyIcon==nil then
a._moneyIcon=g.priceIconFactory:createIconById(c,0,d,g.priceTypeConst.TYPE_4,true,nil,true)
a.img_icon:addChild(a._moneyIcon)
else
a._moneyIcon:removeFromParentAndCleanup(true)
a._moneyIcon=nil
a:addMoneyIcon(b)
end
end
S[6791]=function(a,b,c)
super.ctor(a,b,c)
a._resourcesUI=nil
a.adapterInsMap={}
a.page=1
a.item=c["item"]
a.type=c["type"]or TYPE_DEFAULT
a.is_other_view=c["is_other_view"]or false
a:initQueue(c["itemList"])
a.proxy=PloyProxy:ins()
a.proxy:checkDataAvialable(function()a:dataReady()end)
end
S[6792]=function(a,b,c)
super.setData(a,b,c)
local d=b.limitisnum-a.proxy.buy_info[tostring(b.id)]
a.Label_giftName:setText(b.name_des)
a.Label_limit:setText(d)
a.Button_recharge:setTitleText(string.format(lang("translate_3118"),b.displayprice))
a._listViewAdapter:resetData(b.reward)
a.Button_recharge:setVisible(d>0)
end
S[6793]=function(a,b,c)
if not b or string.len(b)<=0 then
if c then
g.alertSuspend:showAlert(lang("legion_set_qq_empty"))
end
return
end
if string.len(b)>LegionCrossServerConst.LEGION_CROSS_SERVER_QQ_LENGTH then
if c then
g.alertSuspend:showAlert(lang("legion_qq_pass_length"))
end
return
end
if tonumber(b)and tonumber(b)>0 then
return true
else
g.alertSuspend:showAlert(lang("legion_input_number"))
return
end
end
S[6794]=function(a,b,c)
if not b then
return
end
c=c or 0
local d=g.databaseManager.starSoulInfoReader:getRowById(b)
local e=d["level_max"]
if c>=e then
return
end
local f=c+1
local h={}
local i={"cost1","cost2"}
for j,k in pairs(i)do
local l=d[k][f]
table.insert(h,l)
end
return h
end
S[6795]=function(a)
a._template=g.baseJsonUI:new("UI_cuplicateBox")
a:addChild(a._template)
a._template:setScale(0.8)
a._boxBtn=a._template:getUIByName("Button_box")
a._boxArmaturePanel=a._template:getUIByName("Panel_position")
a._shadowImg=a._template:getUIByName("Image_shadow")
a._template:addEvent(a:_createEvents())
a._template:addTouchBeginSoundMap(a:_createTabSound())
a:_initBoxArmature()
end
S[6796]=function(a)
a._template=g.baseJsonUI:new("UI_cuplicateBox")
a:addChild(a._template)
a._template:setScale(0.8)
a._boxBtn=a._template:getUIByName("Button_box")
a._boxArmaturePanel=a._template:getUIByName("Panel_position")
a._shadowImg=a._template:getUIByName("Image_shadow")
a._template:addEvent(a:createEvents())
a._template:addTouchBeginSoundMap(a:createTabSound())
a:initBoxArmature()
end
S[6797]=function(a)
a.panel=g.baseJsonUI:new("UI_bingfu_show_gift_cell")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a._titleLbl=a.panel:getUIByName("Label_title")
a._titleLbl:setText(lang("hero_attr_title_gift"))
a._container=a.panel:getUIByName("Panel_container")
a.image_title=a.panel:getUIByName("Image_title")
a.image_title:loadTexture(g.resPathConst.PublicWordSource.."public_word_tianfu.png")
end
S[6798]=function(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_skill")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a._titleLbl=a.panel:getUIByName("Label_title")
a._titleLbl:setText(lang("hero_attr_title_gift"))
a._container=a.panel:getUIByName("Panel_container")
a.image_title=a.panel:getUIByName("Image_title")
a.image_title:loadTexture(g.resPathConst.PublicWordSource.."public_word_tianfu.png")
end
S[6799]=function(a)a.tabButtons:resetBtnVisible()local b={}if not a:isArmCanRealWash(a.item)then b[PAGE_REAL_WASH]=true end if not a:isArmCanGold(a.item)then b[PAGE_GOLD]=true end if a.is_other_view then b[PAGE_WASH]=true b[PAGE_ADVANCE]=true b[PAGE_REAL_WASH]=true b[PAGE_GOLD]=true end if next(b)then a.tabButtons:setBtnVisible(b)end end
S[6800]=function(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then
local b=a.itemInfo.dbItem.big_effect_add
if b then
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=b
c.path="Brochure/"
a.effectBrochure=g.actionDisplayManager:getActionSprite(c)
a.icon:addNode(a.effectBrochure)
a.effectBrochure:play()
end
end
end
S[6801]=function(a)
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_99,false)then
return false
end
if a.dirty then
a:refreshUnionData()
end
local b=false
local c=g.mainData.userdata.union_open_num
if#a.unionDatas~=c then
b=false
elseif a.unlockLevel>=g.databaseManager.heroUnionEncourageReader.maxId then
b=false
elseif a.heroUnlockLevel>a.unlockLevel then
b=true
else
b=false
end
return b
end
S[6802]=function(a)
local b=a._configDb.treasureGrain_item[1]
a.curNum=g.mainData.bagData:getNumByTempId(b[2])
a.Label_treasureMy:setText(a.curNum)
a.Label_treasureCost:setText("/"..b[3])
if b[3]>a.curNum then
a.Label_treasureMy:setColor(ccc3(255,0,0))
else
a.Label_treasureMy:setColor(ccc3(0,255,0))
end
end
S[6803]=function(a)
local b=g.databaseManager.fashionReader:getRowById(a.current_id)
local c=b["lihui_id"][g.mainData.userdata.sex]
a.armature=LihuiSprite:new()
a.armature:addFazhen()
a.armature.fazhen:setPosition(ccp(0,29))
a.armature:setId(c)
a.panel_location:addChild(a.armature)
a.armature:setPosition(ccp(0,0))
end
S[6804]=function(a)
local b={a.Button_chat,a.Button_mail,a.Button_collection,a.Button_pk,
a.Button_delete,a.Button_add,a.Button_blacklist}
for c,d in ipairs(b)do
d:setVisible(false)
d:setTouchEnabled(false)
end
local e={a.Button_arrangement,a.Button_collection,a.Button_pk}
for f,g in ipairs(e)do
g:setPosition(a.originalPosArr[f])
end
end
S[6805]=function(a)
local b={}
b["Button_revenge"]=function()
a._proxy:revengeRequest(a.data.cross_guild_uid,a.data.record_id)
end
b["Button_playback"]=function()
local b=a._dataClass:getCartConfigDataById(a.data.cart_tid)
local c=false
if b.cartType~=1 and b.cartType~=4 then
c=true
end
a._proxy:replayRobFightRequest(c,a.data.record_id)
end
return b
end
S[6806]=function(a,b)
a.UserExList=b["UserExList"]or{}
a.UserBattleLogList=b["UserBattleLogList"]or{}
a._proxy:setPersonFightInfoData(a.UserBattleLogList)
local c={}
for d,e in ipairs(a._proxy.GuildUserList)do
a:getUserKillNum(e)
table.insert(c,e)
end
a:userExListSort(c)
a._listViewAdapter:resetData(c)
a.Image_tishi_bg:setVisible(#c==0)
end
S[6807]=function(a,b)
a._attrPanel=Layout:create()
a._attrPanel:setSize(a.panel_attrs:getSize())
local c=a:createLabel()
c:setPosition(ccp(8,-25))
a._attrPanel:addChild(c)
a.panel_attrs:addChild(a._attrPanel)
a._attrPanel:setPositionY((a.panel_attrs:getSize().height-a._attrPanel:getSize().height)/2)
end
S[6808]=function(a,b)
if a.itemIcon==nil then
a.itemIcon=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,b.templateId,1,g.priceTypeConst.TYPE_5,false)
a.itemIcon:setPosition(ccp(a.img_icon:getPositionX(),a.img_icon:getPositionY()))
a:addChild(a.itemIcon)
else
a:removeChild(a.itemIcon)
a.itemIcon=nil
a:addItemIcon(b)
end
end
S[6809]=function(a,b)
local c=b[1]
local d={}
local e=c["record"]["darkGold_beforeId"]
if c:isUpDarkGold()then
local f=a:getRebornUpDarkGoldItem({c})
d=a:combineMap(f,d)
end
local h=a:itemComposeTable(d,{},0)
table.insert(h,{g.priceTypeConst.HERO,e,1,["is_awake_hero"]=false})
return h
end
S[6810]=function(a,b)
local c=b[1]
local d={}
local e=c["record"]["hero_purpleGold_beforeId"]
if c:isUpPurpleGold()then
local f=a:getRebornUpPurpleGoldItem({c})
d=a:combineMap(f,d)
end
local h=a:itemComposeTable(d,{},0)
table.insert(h,{g.priceTypeConst.HERO,e,1,["is_awake_hero"]=false})
return h
end
S[6811]=function(a,b,c)
super.ctor(a,b)
a._selectedChooseOne=true
a._selectedChooseTwo=false
a._attrLock=-1
a._qualityLock=-1
a._aimAttrLock=-1
a._curQualityHasNum=0
a._qualityHasNum=0
a.costIsEnough=false
a.proxy=SoulStoneProxy:ins()
a.proxy:setFirstState(false)
a:addNoter()
a:initData(c)
a:_initLayout()
a:initChooseState()
end
S[6812]=function(a,b,c)local d=g.mainData.heroFormationData:getHeroInfo(a.currentPosition)local e=slot2Arm[b]local f=a:getSlot(b)local h=FormationUtil:isHaveBetterArm(e,c,d)or FormationUtil:isArmCanProgress(c)or FormationUtil:isArmCanToRed(c)or FormationUtil:isArmCanEvolve(c)f:showUiPoint(h)a.armStateMap=a.armStateMap or{}a.armStateMap[e]=h end
S[6813]=function(a,b,c,d)
local e={}
e.type=g.modelConst.MT_NORMALEFFECT
e.motion_id=c
e.path="godArm/"
local f=g.actionDisplayManager:getActionSprite(e)
f:setScale(0.6)
d:addNode(f)
local h=d:getSize()
f:setPosition(ccp(h.width/2,h.height/2))
f:play()
a.effectSprites[b]=f
end
S[6814]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fight_main_cell2")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.sx,a.sy=a:getPosition()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Button_jia3:setVisible(false)
a.Image_ziyuan3:loadTexture(string.format("%s%s.png",g.resPathConst.GameImage,"itemSmall/fuhuodan1"))
end
S[6815]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fight_main_cell3")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.sx,a.sy=a:getPosition()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_fuhuo_time:setText("00,00,00")
a.Image_fuhuo:loadTexture(string.format("%s%s.png",g.resPathConst.GameImage,"itemSmall/fuhuodan1"))
end
S[6816]=function(a)
a:_initRewardType5()
if true then return end
local b=Layout:create()
a:addChild(b)
b:setScale(a._width/100)
local c=ImageView:create()
b:addChild(c)
local d=g.resPathConst.Frame.."frame_4.png"
c:loadTexture(d)
local e=ImageView:create()
b:addChild(e)
local f=g.resPathConst.Icon.."achieve/jingjichang.png"
e:loadTexture(f)
end
S[6817]=function(a)
super.ctor(a)
a._text=Label:create()
a._text:setFontSize(20)
a._text:setColor(ccc3(0xff,0xc8,0x5c))
a._text:setAnchorPoint(CCPoint(0,0))
a._text:setText(lang("actSevenDay_8"))
a._text:setPosition(ccp(105,35))
a:addChild(a._text)
a:setSize(CCSize(140,100))
end
S[6818]=function(a)
if a._isAotoWash then
a:stopAutoWash()
return
end
if a.haveHighQuality then
local b={
cancelCb=nil,
sureCb=function()
a:startAutoWash()
end,
tip1=lang("translate_3908"),
tip2="",
spendNum=0,title=lang("friend_20"),
cancelBtnText=lang("friend_19"),
sureBtnText=lang("friend_18")}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,b)
else
a:startAutoWash()
end
end
S[6819]=function(a)if a.proxy.currentSelectedCell and a.proxy.currentSelectedCellId~=a._data.hid then a.proxy.currentSelectedCell:resetCell()a.proxy.currentSelectedCellId=nil a.proxy.currentSelectedCell=nil end if a.selected==false then a:resetSelectedCell()a.proxy.currentSelectedCellId=a._data.hid a.proxy.currentSelectedCell=a else a:resetCell()a.proxy.currentSelectedCellId=nil a.proxy.currentSelectedCell=nil end end
S[6820]=function(a)if a.type==TYPE_FORMATION then local b,c=FormationUtil:getToFitArms(a.item.type)local d=a.item.formationPos local e={d,b,c,a.item,type=a.item.type}if#b>0 or#c>1 then g.moduleManager.open(g.panelNameConst.armSelect,e)a:closeHandler()else g.alertSuspend:showAlert(lang"translate_894")end end end
S[6821]=function(a)
if not a._build_items then
return
end
local b=LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_COPY_ID
local c=a._build_items[b]
if c then
local d=g.mainData.superMapCopyData:getCanReceive()and g.mainData.superMapCopyData:isOpen()
c:setAnotherRedState(d)
if d then
c:setRedState(false)
else
local e=g.mainData.superMapCopyData:getCanChallenge()and g.mainData.superMapCopyData:isOpen()
c:setRedState(e)
end
end
end
S[6822]=function(a)
if(a._hero_armature)then
a._hero_armature:dispose()
a._hero_armature:removeFromParentAndCleanup(true)
a._hero_armature=nil
end
if#a._heroarmature>0 then
for b=1,2 do
if a._heroarmature[b]then
a._heroarmature[b]:dispose()
a._heroarmature[b]:removeFromParentAndCleanup(true)
a._heroarmature[b]=nil
end
end
a._heroarmature={}
end
a._hero_motion_id=nil
end
S[6823]=function(a)
local b
for c,d in ipairs(a._statisticalInfo["team1"]["info"])do
if b then
if b<d["numOfDamage"]then
b=d["numOfDamage"]
end
else
b=d["numOfDamage"]
end
end
for e,f in ipairs(a._statisticalInfo["team2"]["info"])do
if b then
if b<f["numOfDamage"]then
b=f["numOfDamage"]
end
else
b=f["numOfDamage"]
end
end
return b
end
S[6824]=function(a)local b=a._proxy:getFightEndData()if b then local c=function()g.moduleManager.close(g.panelNameConst.legionBattleEndPanel)a:closeHandler()AudioEngine.resumeMusic()end if a._bgSound then AudioEngine.stopEffect(a._bgSound)a._bgSound=nil end AudioEngine.pauseMusic()local d=b d.backCb=c g.moduleManager.open(g.panelNameConst.legionBattleEndPanel,{dto=d})end end
S[6825]=function(a)
local b=a.dress_data_list[a.select_index]
if(not b["is_have"])then
g.moduleManager.open(g.panelNameConst.activityPanel,g.activityConst.ACTIVITY_22)
elseif(a.heroInfo["dress_id"]==b["id"])then
return
else
local c=function()
AudioEngine.playEffectByID(428)
a:update(a.select_index)
end
a.proxy:sendSetDress(a.heroInfo,b["id"],c)
end
end
S[6826]=function(a)
local b=a:_creatArmture()
a.armature=b
b:setPosition(ccp(170,50))
b:setScale(1.15)
a.panel_hero:addChild(b)
local c=function()
b:setVisible(false)
end
local d=CCArray:create()
d:addObject(CCDelayTime:create(62/60))
d:addObject(CCCallFunc:create(c))
b:runAction(CCSequence:create(d))
end
S[6827]=function(a)
local b=a:_creatArmture()
a.armature=b
b:setPosition(ccp(170,80))
b:setScale(1.15)
a.panel_hero:addChild(b)
local c=function()
b:setVisible(false)
end
local d=CCArray:create()
d:addObject(CCDelayTime:create(62/60))
d:addObject(CCCallFunc:create(c))
b:runAction(CCSequence:create(d))
end
S[6828]=function(a)
local b=a:_creatImage()
a.armature=b
b:setPosition(ccp(170,80))
b:setScale(1.15)
a.panel_hero:addChild(b)
local c=function()
b:setVisible(false)
end
local d=CCArray:create()
d:addObject(CCDelayTime:create(62/60))
d:addObject(CCCallFunc:create(c))
b:runAction(CCSequence:create(d))
end
S[6829]=function(a)
local b=g.databaseManager.fashionReader:getAllIds()
a.sex=g.databaseManager.heroReader:getRowById(g.mainData.userdata.utid)["sex"]
a.fashion_reborn_use=g.databaseManager.currentConfigReader:getConfig()["fashion_reborn_use"]
a.ids={}
for c,d in ipairs(b)do
if(not g.mainData.userdata.default_fashion_ids[d])then
table.insert(a.ids,d)
end
end
end
S[6830]=function(a)
local b=g.databaseManager.ployReader:getRowById(a.data.ploy_id)
a.bigIcon=PloyIconEffect:new()
a._panel_lh:addChild(a.bigIcon)
local c=PloyItem:new()
c:setDbItem(b)
a.bigIcon:setItem(c,true)
a:addPloySpine(a.bigIcon,c)
a.label_title:setText(b.name)
a.label_content:setText(a.data.des or"")
end
S[6831]=function(a)
local b=function()
a._selected_index=a.proxy.rankTabIndex
a:refreshrankTabIndex()
a:refreshContent();
a:refreshSelfData();
end
if a.proxy.rankTabIndex==1 then
a.proxy:getTeamRankListData(b)
elseif a.proxy.rankTabIndex==2 then
a.proxy:getPersonRankListData(b)
elseif a.proxy.rankTabIndex==3 then
a.proxy:getSourceRankListData(b)
else
a.proxy:getTeamRankListData(b)
end
end
S[6832]=function(a)
local b=nil
for c,d in ipairs(a.arm["dbItem"]["star_gift"])do
local e,f,h=d[1],d[2],d[3]
if(a.arm["star_level"]==e and a.arm["progress_level"]>=f)then
b=h
break
end
end
g.moduleManager.open(g.panelNameConst.armRedUpgradeStarUnlockGiftPanel,{arm=a.arm,gift_id=b})
end
S[6833]=function(a)local b=#a.item.dbItem.base_ids if a.cell_attrs and not tolua.isnull(a.cell_attrs)and a._cell_attrs_count==b then return end a:clearCellAttrs()a._cell_attrs_count=b a.cell_attrs=GreatSealStrengthAttrs:new(b)a.panel_attrs:addChild(a.cell_attrs)a.cell_attrs:setPositionY((a.panel_attrs:getSize().height-a.cell_attrs:getSize().height)/2)end
S[6834]=function(a)
local b={}
b["Button_back"]=function(...)
if a.nextGuide then a:nextGuide()end
sendNotification(g.shopConst.NOTE_SHOP_RED_POINT)
a._close()
end
b["Button_refresh"]=function(...)a:_refreshList()end
b["Button_shortcutBuy"]=function()a:_quickBuy()end
b["Button_explain"]=function(...)
g.moduleManager.open(g.panelNameConst.introductionPanel,45)
end
return b
end
S[6835]=function(a)
local b={}
b["Button_exit"]=function()a:close()end
b["Button_refinery"]=function()a:refinery()end
b["Button_addLimit"]=function()a:openGrid()end
b["Button_sell"]=function()a:refinery()end
b["Button_joss"]=function()g.linkTargetManager:linkById(138)end
b["Button_compose"]=function()a:onButtonCompose()end
return b
end
S[6836]=function(a)
local b={}
b["Button_reduce500"]=function()a:reduce500()end
b["Button_add500"]=function()a:add500()end
b["Image_selectBg1"]=function()a:selected(1)end
b["Image_selectBg2"]=function()a:selected(2)end
b["Image_selectBg3"]=function()a:selected(3)end
b["Button_buy"]=function()a:quickBuy()end
return b
end
S[6837]=function(a)
local b={}
b["Button_sure"]=function()
local b=0
a._proxy:funcTip("当前次数礼包兑换选择",a._dataClass._giftExchangeChoiceInfo)
local c={}
for d,e in ipairs(a._dataClass._giftExchangeChoiceInfo)do
if e>0 then
c[d]=e
b=b+e
end
end
if b>0 then
a._proxy:useGiftRequest(a._id,c)
end
a:close()
end
return b
end
S[6838]=function(a)
local b={}
b["Button_toRed"]=function()a:evolveHandler()end
b["Panel_touch"]=function()a:newArmHandler()end
b["Button_exit"]=function()a:closeHandler()end
b["Panel_icon1"]=function()a:checkHandler(1)end
b["Panel_icon2"]=function()a:checkHandler(2)end
b["Panel_icon3"]=function()a:checkHandler(3)end
return b
end
S[6839]=function(a,b)
a._attrPanel=Layout:create()
a._attrPanel:setSize(a.panel_attr:getSize())
for c,d in ipairs(b)do
local e=a:createLabel(d[1],d[2])
a._attrPanel:addChild(e)
e:setPosition(ccp(10,a.panel_attr:getSize().height-30*c))
end
a.panel_attr:addChild(a._attrPanel)
end
S[6840]=function(a,b)
a._attrPanel=Layout:create()
a._attrPanel:setSize(a.panel_attr:getSize())
for c,d in ipairs(b)do
local e=a:createLabel(d[1],d[2])
e:setPosition(ccp(10,a.panel_attr:getSize().height-30*c))
a._attrPanel:addChild(e)
end
a.panel_attr:addChild(a._attrPanel)
end
S[6841]=function(a,b)
table.sort(b,function(a,b)
if a.dbItem.hero_quality~=b.dbItem.hero_quality then
return a.dbItem.hero_quality<b.dbItem.hero_quality
end
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality<b.dbItem.quality
end
if a.num~=b.num then
return a.num<b.num
end
return a.templateId<b.templateId
end
)
end
S[6842]=function(a,b)
table.sort(b,function(a,b)
if a.dbItem.hero_quality~=b.dbItem.hero_quality then
return a.dbItem.hero_quality>b.dbItem.hero_quality
end
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality>b.dbItem.quality
end
if a.num~=b.num then
return a.num>b.num
end
return a.templateId>b.templateId
end
)
end
S[6843]=function(a,b)
table.sort(b,function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality<b.dbItem.quality
end
if a:getItemClass()~=b:getItemClass()then
return a:getItemClass()<b:getItemClass()
end
if a.dbItem.id~=b.dbItem.id then
return a.dbItem.id<b.dbItem.id
end
end)
end
S[6844]=function(a,b)
table.sort(b,function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality<b.dbItem.quality
end
local c=a:getItemClass()
local d=b:getItemClass()
if c~=d then
return c<d
end
if a.dbItem.id~=b.dbItem.id then
return a.dbItem.id<b.dbItem.id
end
end)
end
S[6845]=function(a,b)
if a.icon==nil then
a.icon=BaseItemIcon:new()
a.icon:setItemInfo(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
a.icon:showNewTip()
a.icon:setPosition(ccp(a.img_slot:getPositionX(),a.img_slot:getPositionY()))
a:addChild(a.icon)
else
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
a:addItemIcon(b)
return
end
end
S[6846]=function(a,b)if a.itemIcon==nil then a.itemIcon=BaseHeroIcon:new()a.itemIcon:setHeroInfo(b)a.itemIcon:showNewTip()a.img_icon:addChild(a.itemIcon)a.itemIcon:setTouchEnabled(true)a.itemIcon:addTouchEventListener(function(b,c)a:iconSelected(b,c)end)else a.itemIcon:removeFromParentAndCleanup(true)a.itemIcon=nil a:addItemIcon(b)end end
S[6847]=function(a,b)
local c=a.arm.dbItem
if c then
local d=c["darkGold_cost_item"..b]
if b==2 then
if next(d)then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=d[a.arm.darkGold_rank+1]})
end
else
if d then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=d})
end
end
end
end
S[6848]=function(a,b)
local c=a["dbItem"]["quality"]
local d=b["dbItem"]["quality"]
if c==d then
local e=a["dbItem"]["enhance_provide_exp"]
local f=b["dbItem"]["enhance_provide_exp"]
local g=e+0
local h=f+0
if g==h then
local i=a["id"]
local j=b["id"]
return i<j
else
return g<h
end
else
return c<d
end
end
S[6849]=function(a,b)
local c={}
for d,e in pairs(b)do
local f=g.itemFactory:getRecord(d)
for h,i in ipairs(f["refinery_reward"])do
if c[i[2]]==nil then
c[i[2]]=i[3]*e
else
c[i[2]]=c[i[2]]+i[3]*e
end
end
end
return c
end
S[6850]=function(a,b,c)
if"not_In_Guild"==b then
g.mainData.legionCrossServerData:quitLegion()
return
end
if"try again"==b then
g.alertSuspend:showAlert(lang("translate_3583"))
return
else
a:showReturnMessage(b)
end
local d=c.server_id
local e=c.pid
local f=g.mainData.legionCrossServerMemberData:removeApplyList(d,e)
a._all_apply_num=a._all_apply_num-1
a._removeIndex=f
sendNotification(g.netConst.CS_LEGION_CROSS_SERVER_REFUSEAPPLY)
end
S[6851]=function(a)a._btn_left:setVisible(false)local b=CCArray:create()b:addObject(CCMoveTo:create(.05,ccp(a._image_info_bg:getPositionX()-a._image_info_bg:getSize().width,a._image_info_bg:getPositionY())))local c=CCCallFunc:create(function()a._btn_right:setVisible(true)end)b:addObject(c)a._image_info_bg:runAction(CCSequence:create(b))end
S[6852]=function(a)a._btn_right:setVisible(false)local b=CCArray:create()b:addObject(CCMoveTo:create(.05,ccp(a._image_info_bg:getPositionX()+a._image_info_bg:getSize().width,a._image_info_bg:getPositionY())))local c=CCCallFunc:create(function()a._btn_left:setVisible(true)end)b:addObject(c)a._image_info_bg:runAction(CCSequence:create(b))end
S[6853]=function(a)
a._curNum=a._dataClass._myGift[a.id]
a.lb_num:setText(a._curNum)
a.panel_numChoose:setVisible(a.id~=1)
a.tfd_useNum:setText(a._useNum)
if a._curNum==0 then
g.util:shader(a.btn_use,1)
a.btn_use:setTouchEnabled(false)
else
g.util:shader(a.btn_use,0)
a.btn_use:setTouchEnabled(true)
end
end
S[6854]=function(a)
a._pageNavigator=PageNavigator:new()
a._pageNavigator:regUI(nil,nil,nil,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)
local b=g.databaseManager.currentConfigReader:getShopDefaultNum()
local c=g.databaseManager.currentConfigReader:getShopLowerLimit()
local d=g.mainData.userdata.gold
a._pageNavigator:regPageInfo(d,1)
a._pageNavigator:setCurrentPage(c)
a.lb_cost:setText(a._pageNavigator:getCurrentPage())
end
S[6855]=function(a)
a.cellPanel=g.baseJsonUI:new("UI_rankList_leftMeau")
a:addChild(a.cellPanel)
a.cellBtn=a.cellPanel:getUIByName("Button_meau")
a.cellBtn:enableTitleStroke(ccc3(0,0,0),1,true)
a.cellBtn:setBright(true)
a:setSize(a.cellPanel:getSize())
a.cellPanel:addEvent(a:createEventTable())
a.cellPanel:addTouchBeginSoundMap(a:createTabSound())
end
S[6856]=function(a)
a.panel=g.baseJsonUI:new("UI_emptyBag_Cell")
a.img_icon=a.panel:getUIByName("Image_icon")
a.img_bg=a.panel:getUIByName("Image_goBg")
a.lb_info=a.panel:getUIByName("Label_label")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addTouchEventListener(function(b,c)a:selected(b,c)end)
a:setData()
end
S[6857]=function(a)a:removeNoter()a:removeRes()if a._resourcesUI then a._resourcesUI:dispose()a._resourcesUI=nil end a.currentAdapterClass=nil a.uiAdapter=nil for b,c in pairs(a.adapterInsMap)do c:dispose()end if a.sound_id_arm~=nil then AudioEngine.stopEffect(a.sound_id_arm)end a.adapterInsMap=nil if a._effect_util then a._effect_util:dispose()a._effect_util=nil end end
S[6858]=function(a)
if a.preview then return end
if not a.heroInfo:isAddColorGoldGift()then
g.alertSuspend:showAlert(lang("translate_3163"))
return
end
g.moduleManager.open(g.panelNameConst.heroColorGoldChangeRoutePanel,{a.heroInfo,function()
a.proxy:resetColorGoldGift(a.heroInfo,function()
AudioEngine.playEffectByID(428)
g.alertSuspend:showAlert(lang("dota_reset_ok"))
FormationTipUtil:showFcTip()
a:close()
end)
end})
end
S[6859]=function(a)local b=a.tabButtons.currentBtn:getTag()if b==BagConsts.BUTTONSOUL then local c=a.proxy:getCurrentHeroNum()local d=a.proxy:getHeroMaxNum()a.lb_limit_has:setText(c)a.lb_limit_max:setText("/"..d)if c<d then a.lb_limit_has:setColor(ccc3(0x42,0xcd,0x46))else a.lb_limit_has:setColor(ccc3(0xdc,0x37,0x37))end end end
S[6860]=function(a)
local b=g.mainData.bagData:checkAwakeFragmentPoint()
if a.redIcon==nil and b then
a.redIcon=a:createRedIcon()
a.btnAwakeFragment:addChild(a.redIcon)
a.redIcon:setPositionX(a.redIcon:getPositionX()+47)
a.redIcon:setPositionY(a.redIcon:getPositionY()-25)
elseif a.redIcon and b==false then
a.redIcon:removeFromParentAndCleanup(true)
a.redIcon=nil
end
end
S[6861]=function(a)
local b=g.mainData.bagData:checkFragmentPoint()
if a.redIcon==nil and b then
a.redIcon=a:createRedIcon()
a.btnFragment:addChild(a.redIcon)
a.redIcon:setPositionX(a.redIcon:getPositionX()+47)
a.redIcon:setPositionY(a.redIcon:getPositionY()-25)
elseif a.redIcon and b==false then
a.redIcon:removeFromParentAndCleanup(true)
a.redIcon=nil
end
end
S[6862]=function(a)
local b=g.mainData.bagData:checkGodFragmentPoint()
if a.redIcon==nil and b then
a.redIcon=a:createRedIcon()
a.btnGodFragment:addChild(a.redIcon)
a.redIcon:setPositionX(a.redIcon:getPositionX()+47)
a.redIcon:setPositionY(a.redIcon:getPositionY()-25)
elseif a.redIcon and b==false then
a.redIcon:removeFromParentAndCleanup(true)
a.redIcon=nil
end
end
S[6863]=function(a)
local b=g.mainData.bagData:checkPetFragmentPoint()
if a.redIcon==nil and b then
a.redIcon=a:createRedIcon()
a.btnPetFragment:addChild(a.redIcon)
a.redIcon:setPositionX(a.redIcon:getPositionX()+47)
a.redIcon:setPositionY(a.redIcon:getPositionY()-25)
elseif a.redIcon and b==false then
a.redIcon:removeFromParentAndCleanup(true)
a.redIcon=nil
end
end
S[6864]=function(a)
local b=g.mainData.bagData:checkTreasureFragmentPoint()
if a.redIcon==nil and b then
a.redIcon=a:createRedIcon()
a.btnTreasureFragment:addChild(a.redIcon)
a.redIcon:setPositionX(a.redIcon:getPositionX()+47)
a.redIcon:setPositionY(a.redIcon:getPositionY()-25)
elseif a.redIcon and b==false then
a.redIcon:removeFromParentAndCleanup(true)
a.redIcon=nil
end
end
S[6865]=function(a)local b={}b.Button_back=function()a:close()end b.Button_bag=function()g.bagManager:openBagById(g.bagConsts.DB_BAG_HERO_LEGEND)end b.Button_master=function()g.moduleManager.open(g.panelNameConst.heroLegendBookMasterPanel)end b.Button_explain=function()g.moduleManager.open(g.panelNameConst.introductionPanel,36)end b.Image_attr=function()a:expandInfoHandler()end return b end
S[6866]=function(a)
local b={}
b["Button_confirm"]=function()a:shopBuy()end
b["Button_cancel"]=function()a:close()end
b["Button_add10"]=function(...)a:addTen()end
b["Button_reduce10"]=function(...)a:reduceTen()end
b["Button_min"]=function(...)a:min()end
b["Button_max"]=function(...)a:max()end
return b
end
S[6867]=function(a,b)
a.numLab:setText(b)
a.allNum=b
local c=0
if b>a.restNum then
c=b-a.restNum
end
a.tmpData.cost=DotaProxy:getCurrentBuyPrice(c)
a.costLab:setText(a.tmpData.cost)
if c>0 then
a.numLab:setColor(ccc3(0xfe,0x1a,0x0e))
else
a.numLab:setColor(ccc3(0xff,0xff,0xff))
end
end
S[6868]=function(a,b)
a.numLab:setText(b)
a.allNum=b
local c=0
if b>a.restNum then
c=b-a.restNum
end
a.tmpData.cost=DotaProxy:getPurgatoryCurrentBuyPrice(c)
a.costLab:setText(a.tmpData.cost)
if c>0 then
a.numLab:setColor(ccc3(0xfe,0x1a,0x0e))
else
a.numLab:setColor(ccc3(0xff,0xff,0xff))
end
end
S[6869]=function(a,b)
a:_removeHeadImage()
local c=b.UtID
local d=b.Quality
local e=b.DressID
local f=b.AvatarID or 0
local g=b.TitleID
a.headImage=HeadIcon:new()
local h={
utid=c,
size=90,
quality=d,
fashionId=e,
frameId=f,
title_id=g,
}
a.headImage:setData(h)
a.Image_iconBg:addChild(a.headImage)
end
S[6870]=function(a,b)
a:_removeHeadImage()
local c=b.utid
local d=b.quality
local e=b.dress_id
local f=b.avatar_id or 0
local g=b.title_id
a.headImage=HeadIcon:new()
local h={
utid=c,
size=90,
quality=d,
fashionId=e,
frameId=f,
title_id=g,
}
a.headImage:setData(h)
a.Panel_head:addChild(a.headImage)
end
S[6871]=function(a,b)
if b:isUpgradeMaxLv()then
return
end
local c=b.curLevel
local d=tonumber(b.curLevel)+1
local e=b.dbData["skill_prerequisites"..d]
if e[1]==0 then return true end
local f=true
for g,h in ipairs(e)do
local i=a:getTechInfoById(h[1])
if i.curLevel<h[2]then
f=false
return f
end
end
return f
end
S[6872]=function(a,b)
if b==nil then return end
if b.message.type==g.chatConst.CS_FREIGHT_MSG then
return
end
a.Label_tips:setVisible(false)
local c=b.user_info
local d=b.message
a.Label_wanjia:setText(string.format("%s.s%s",c.uname,c.server_id%10000))
a.Label_wanjia:setColor(ccc3(g.qualityColourConst.getColourByQualityId(c.quality)))
a:setMessage(d.message)
end
S[6873]=function(a,b)
local c={}
for d,e in pairs(b)do
local f=g.databaseManager.heroFragmentInfoReader:getIdsByCompositId(d)[1]
local h=g.databaseManager.heroFragmentInfoReader:getRowById(f)
local i=g.databaseManager.heroReader:getRowById(d)
local j=i.frag_count*e
if c[f]then
c[f]=c[f]+j
else
c[f]=j
end
end
return c
end
S[6874]=function(a,b,c)
b:removeAllChildren()
local d={["type"]=2,["fontSize"]=22,["isStroke"]=false,["StrokeSize"]=1,["StrokeColor"]=ccc3(0,0,0)}
local e,f=g.richTextUtil:hypertextToTable(c)
local h=g.richTextUtil:createRichTextFromTable(e,nil,d)
h:setAnchorPoint(CCPoint(0,0))
b:addChild(h)
end
S[6875]=function(a,b,c)super.ctor(a,b,c)a._resourcesUI=nil a.adapterInsMap={}a.item=c.item or c[1]a.page=c.page or PAGE_INFO a.type=c.type or TYPE_DEFAULT a.is_other_view=c.is_other_view or false a:initQueue(c.itemList)a.formationProxy=FormationProxy:ins()a.godArmProxy=GodArmProxy:ins()a:dataReady()end
S[6876]=function(a,b,c)
super.setData(a,b,c)
a._type=b[1]
for d=1,3 do
a["img_kuang"..d]:setVisible(d==a._type)
a["img_icon"..d]:setVisible(d==a._type)
end
local e=a._dataClass._challengeDbReader:getRowById(a._type)
a.lb_desc:setText(e.type_name..lang("translate_4143"))
a:refreshExchangeNum()
end
S[6877]=function(a,b,c)local d=a.tempNums[b.templateId]if d~=nil then if c=="add"then a.tempNums[b.templateId][b.gid]=b elseif c=="remove"then a.tempNums[b.templateId][b.gid]=nil end else if c=="add"then a.tempNums[b.templateId]={}a.tempNums[b.templateId][b.gid]=b end end end
S[6878]=function(a)
a.baseAttrMapLv1={}
a.starAttrMapLv1={}
for b,c in pairs(a.soulSkillDetail)do
if(c)then
for d,e in ipairs(c.dbItem.base_ids)do
a:_addAttr(e[1],e[2],a.baseAttrMapLv1)
end
for f,g in ipairs(c.dbItem.attrStarBaseMap[c.progress_level])do
a:_addAttr(f,g,a.starAttrMapLv1)
end
end
end
end
S[6879]=function(a)local b=a._proxy:getSelctId()if not b then return end local c=g.databaseManager.heroReader:getInfoById(b)local d=c.lh_id if d then a._select_hero=g.spineSpriteManager:getLihuiSprite(d)local e=a._panel_select_icon:getSize()a._select_hero:setPosition(ccp(e.width*.5,0))a._select_hero:setScale(.55)a._panel_select_icon:addChild(a._select_hero)end end
S[6880]=function(a)local b=#a.item.dbItem.base_ids if a.cell_attrs and not tolua.isnull(a.cell_attrs)and a._cell_attrs_count==b then return end a:clearCellAttrs()a._cell_attrs_count=b a.cell_attrs=GreatSealAdvanceAttrs:new(b)a.panel_attrs:addChild(a.cell_attrs)a.cell_attrs:setPositionY((a.panel_attrs:getSize().height-a.cell_attrs:getSize().height)/2+10)end
S[6881]=function(a,b)
a.Uid=b.Uid
a.RoleName=b.RoleName
a.ServerId=b.ServerId
a.Power=tonumber(b.Power)
a.GuildId=b.GuildId
a.UtID=b.UtID
a.DressID=b.DressID
a.TitleID=b.TitleID
a.AvatarID=b.AvatarID
a.Quality=b.Quality
a.Level=b.Level
a.Vip=b.Vip
a.Pid=b.Pid
end
S[6882]=function(a,b)
a._attrPanel=Layout:create()
a._attrPanel:setSize(a.image_bg:getSize())
for c,d in ipairs(b)do
local e=a:createLabel(d[1],d[2])
e:setPosition(ccp(130,a.image_bg:getSize().height-40-30*c))
a._attrPanel:addChild(e)
end
a.image_bg:addChild(a._attrPanel)
end
S[6883]=function(a,b)
table.sort(b,function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality<b.dbItem.quality
end
if a.progress_level~=b.progress_level then
return a.progress_level<b.progress_level
end
if a.reinforce_level~=b.reinforce_level then
return a.reinforce_level<b.reinforce_level
end
if a.templateId~=b.templateId then
return a.templateId<b.templateId
end
end
)
end
S[6884]=function(a,b)
table.sort(b,function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality>b.dbItem.quality
end
if a.progress_level~=b.progress_level then
return a.progress_level>b.progress_level
end
if a.reinforce_level~=b.reinforce_level then
return a.reinforce_level>b.reinforce_level
end
if a.templateId~=b.templateId then
return a.templateId>b.templateId
end
end
)
end
S[6885]=function(a,b)
if a.status==b.status then
local c=a:getCompleteNum()
local d=a["target_num"]
local e=0
if c>=d then
e=1
end
local f=b:getCompleteNum()
local g=b["target_num"]
local h=0
if f>=g then
h=1
end
if e==h then
return a.id<b.id
else
return e>h
end
else
return a.status<b.status
end
end
S[6886]=function(a,b)
if not a.data then
return
end
if a.data.type==3 and a._status==1 then
local c=function()
g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_RECHARGE)
end
g.alertManager:showAlert(lang("translate_2853"),c,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)
end
if a._status~=2 then
return
end
a._proxy:receiveReward(a.data)
end
S[6887]=function(a,b)
local c=a._curIndex+b
if c>#PAGE_INDEX then
c=#PAGE_INDEX
end
if c<1 then
c=1
end
if c~=a._curIndex then
a._curIndex=c
a:updatePageBtn()
a:updateCurIndex()
a:initAllCollection()
a:initNewBox()
a:addNodeEffect()
if a._curState==2 then
local d=a._curSizeHeight/a._totalSizeHeight*100
a._listView_morecontent:jumpToPercentVertical(d)
end
end
end
S[6888]=function(a,b)local c=a._panel:getUIByName"Image_light"local d=ccp(c:getPosition())d=c:getParent():convertToWorldSpace(d)d=a._panel:convertToNodeSpace(d)local e=UIEffectUtil:playArmatureOnce("baowuzhihuanTX_B",nil,d,1,a._panel,3,b)e:setScale(1.3)if a.SwapMainPanel then a.SwapMainPanel:playShakeAction()end AudioEngine.playEffectByID(g.soundConst.SOUND_LEVELUP_EFFECT)end
S[6889]=function(a,b)local c=a.adapterInsMap[b]if c==nil then local d=adapterMap[b]c=d:new()a.adapterInsMap[b]=c a.panel:addChild(c.panel)c.panel:setZOrder(10)c.is_other_view=a.is_other_view c.godArmMainPanel=a c:setItem(a.item)else c:update(a.item)end c.panel:setVisible(true)return c end
S[6890]=function(a,b)
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
local d=g.databaseManager.monsterTmplReader:getRowById(b)
c.motion_id=d.motion_id
c.path="hero/"
local e=g.actionDisplayManager:getActionSprite(c)
e:playArmature(g.fightConst.STAND_)
e:dispose()
a.Panel_player:addNode(e)
e:setScale(0.8)
a.heroSprite=e
a.Label_name:setText(d.name)
end
S[6891]=function(a,b)
local c={}
for d,e in pairs(b)do
local f=g.databaseManager.awakeInfoReader:getRowById(d)
for h,i in ipairs(f["refinery_reward"])do
if c[i[1]]==nil then
c[i[1]]=i[3]*e
else
c[i[1]]=c[i[1]]+i[3]*e
end
end
end
return c
end
S[6892]=function(a,b)
local c={}
for d,e in pairs(b)do
local f=g.databaseManager.brochureInfoReader:getRowById(d)
for h,i in ipairs(f["refinery_reward"])do
if c[i[1]]==nil then
c[i[1]]=i[3]*e
else
c[i[1]]=c[i[1]]+i[3]*e
end
end
end
return c
end
S[6893]=function(a,b)
local c={}
for d,e in pairs(b)do
local f=g.databaseManager.godAnimalFragmentInfoReader:getRowById(d)
for h,i in ipairs(f["refinery_reward"])do
if c[i[1]]==nil then
c[i[1]]=i[3]*e
else
c[i[1]]=c[i[1]]+i[3]*e
end
end
end
return c
end
S[6894]=function(a,b)
local c={}
for d,e in pairs(b)do
local f=g.databaseManager.godAnimalInfoReader:getRowById(d)
for h,i in ipairs(f["refinery_reward"])do
if c[i[1]]==nil then
c[i[1]]=i[3]*e
else
c[i[1]]=c[i[1]]+i[3]*e
end
end
end
return c
end
S[6895]=function(a,b)
local c={}
for d,e in pairs(b)do
local f=g.databaseManager.godInfoReader:getRowById(d)
for h,i in ipairs(f["refinery_reward"])do
if c[i[1]]==nil then
c[i[1]]=i[3]*e
else
c[i[1]]=c[i[1]]+i[3]*e
end
end
end
return c
end
S[6896]=function(a,b)
local c={}
for d,e in pairs(b)do
local f=g.databaseManager.petInfoReader:getRowById(d)
for h,i in ipairs(f["refinery_reward"])do
if c[i[1]]==nil then
c[i[1]]=i[3]*e
else
c[i[1]]=c[i[1]]+i[3]*e
end
end
end
return c
end
S[6897]=function(a,b)
local c={}
local d=a.dbData
local e=d.skill_gift
if not e or not next(e)then
e=d.skill_gift2
end
for f,g in ipairs(e)do
if g~=0 then
if b then
if f>a.curLevel then
break
end
end
local h={}
h.giftId=g
h.isActivate=(f<=a.curLevel)
table.insert(c,h)
end
end
return c
end
S[6898]=function(a,b,c)
super.ctor(a,b,c)
a.cell_tb={}
a._statisticalInfo=c and c.statisticalInfo
a._userInfo=c and toarray(c.userInfo)
a._panel=g.baseJsonUI:new("UI_battleOutput_main")
a._listview_left=a._panel:getUIByName("ListView_left")
a._listview_right=a._panel:getUIByName("ListView_right")
a:addWidget(a._panel)
a:setOutSideClose(true)
a:initData()
end
S[6899]=function(a,b,c)
if true then return end
local d="\t========================== 跨服军团押镖：replace ==========================\n"
local e="\n\t"..string.trim(string.split(debug.traceback("",2),"\n")[3]).."\n"
d=e..d:gsub("replace",tostring(b))
Logger.showTrace(d)
if c and type(c)=="table"then
Logger.showTrace(g.util:tableToString(c,true))
Logger.showTrace("\t====================================================\n\n")
end
end
S[6900]=function(a,b,c,d)
b.colorGoldGifts[c]=(b.colorGoldGifts[c]or 0)+1
local e=g.databaseManager.armColorGoldGiftReader:getRowById(c)
b._colorGoldGiftPointUsed=b._colorGoldGiftPointUsed+e.cost[b.colorGoldGifts[c]]
b:updateColorGoldGiftMap()
b:_calculateAttr()
b:_setCalculateFlag()
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
sendNotification(g.noteConst.COLOR_GOLD_GIFT_CHANGE)
if d then
d()
end
end
S[6901]=function(a,b,c,d)
b.colorGoldGifts[c]=(b.colorGoldGifts[c]or 0)+1
local e=g.databaseManager.awakeColorGoldGiftReader:getRowById(c)
b._colorGoldGiftPointUsed=b._colorGoldGiftPointUsed+e.cost[b.colorGoldGifts[c]]
b:updateColorGoldGiftMap()
b:_calculateAttr()
b:_setCalculateFlag()
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
sendNotification(g.noteConst.COLOR_GOLD_GIFT_CHANGE)
if d then
d()
end
end
S[6902]=function(a,b,c,d)
b.colorGoldGifts[c]=(b.colorGoldGifts[c]or 0)+1
local e=g.databaseManager.petColorGoldGiftReader:getRowById(c)
b._colorGoldGiftPointUsed=b._colorGoldGiftPointUsed+e.cost[b.colorGoldGifts[c]]
b:updateColorGoldGiftMap()
b:_calculateAttr()
b:_setCalculateFlag()
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
sendNotification(g.noteConst.COLOR_GOLD_GIFT_CHANGE)
if d then
d()
end
end
S[6903]=function(a,b,c,d)
b.colorGoldGifts[c]=(b.colorGoldGifts[c]or 0)+1
local e=g.databaseManager.treasureColorGoldGiftReader:getRowById(c)
b._colorGoldGiftPointUsed=b._colorGoldGiftPointUsed+e.cost[b.colorGoldGifts[c]]
b:updateColorGoldGiftMap()
b:_calculateAttr()
b:_setCalculateFlag()
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
sendNotification(g.noteConst.COLOR_GOLD_GIFT_CHANGE)
if d then
d()
end
end
S[6904]=function(a)
a.data=g.mainData.greatSealData:getGreatSealByPos(a.index)
a.isActivate=a.data~=nil
a.Image_add:setVisible(not a.isActivate)
a.image_frame:setVisible(not a.isActivate)
a.image_frame1:setVisible(a.isActivate)
if a.isActivate then
a:addItem(a.data)
a.star:setStarNum(a.data.progress_level)
else
a:removeItem()
a.star:setStarNum(0)
end
end
S[6905]=function(a)a.lb_countrydiv:setText(string.format(lang"translate_2786",a.countryNameTab[a._data]))a:setPanel()AudioEngine.playEffectByID(565)UIEffectUtil:playScaleToAndFadeIn(a.pl_country,1,4,.1,1.1)a:setOutSideClose(true,true)a._select_armature:setVisible(true)UIEffectUtil:delayDoCallback(a.pl_country,1,function()a:setOutSideClose(true,true)a._select_armature:setVisible(true)end)end
S[6906]=function(a)a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local b={}b[a.btnGemCompose]=function()a:onBtnCallback()end a.tabButtons:setButtons(b)a.tabButtons:setDefaultSelect(a.btnGemCompose)end
S[6907]=function(a)
if a.data.fashion_id then
a:onClickFashionUI()
elseif a.data.godanimal_id then
a:onClickGodAnimalUI()
elseif a.data.godarm_id then
a:onClickGodArmUI()
elseif a.data.dress_id then
a:onClickDressUI()
elseif a.data.halidom_id then
a:onClickHalidomUI()
elseif a.data.dressHero_id then
a:onClickPierreUI()
elseif a.data.ploy_id then
a:onClickPloyUI()
elseif a.data.topanimal_id then
a:onClickTopAnimalUI()
end
end
S[6908]=function(a)
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_67,true)==false)then
return
end
local b=a.proxy.dress_info[a.current_id]
if(b)then
local c=g.databaseManager.fashionReader:getRowById(a.current_id)
if(c["is_strength"]==1)then
g.moduleManager.open(g.panelNameConst.fashionStrengthPanel,a.current_id)
else
g.alertSuspend:showAlert(lang("hero_fashion_5"))
end
end
end
S[6909]=function(a)
local b=a.proxy:getConfigReader()
local c=g.timeManager:getServerTime()
local d=c-g.mainData.halidomIdleData.last_recv_time
if d<=b.limit_time then
a:resetRewardList()
a.Image_get_red:setVisible(false)
else
a:resetRewardList(true)
d=b.limit_time
a.Image_get_red:setVisible(true)
end
a.Label_total_num:setText(g.timeUtil:getTimeString(d))
g.mainData.halidomIdleData.last_calcu_time=c
end
S[6910]=function(a)local b=a.select_oneKeyIndex_map[a.select_attr_index]for c=1,2 do a["image_autowash_on"..c]:setVisible(false)a["label_autowash_des"..c]:setText(oneKeyIndex_des_map[a.select_attr_index][c])local d=ccc3(g.qualityColourConst.getColourByQualityId(oneKeyIndex_quality_map[a.select_attr_index][c]))a["label_autowash_des"..c]:setColor(d)end if b then a["image_autowash_on"..b]:setVisible(true)end end
S[6911]=function(a)
local b=g.databaseManager.godAnimalInfoReader:getRowById(a.data.godanimal_id)
local c=b["lh_id"]
local d=b["motion_id"]
a.godArmArmatrueView=GodAnimalArmatureView:new()
a._panel_lh:addChild(a.godArmArmatrueView)
if(c)then
a.godArmArmatrueView:addLihui(c)
else
a.godArmArmatrueView:addArmature(d)
end
a.label_title:setText(b.name)
a.label_content:setText(a.data.des or"")
end
S[6912]=function(a)
local b=g.databaseManager.heroDressReader:getRowById(a.data.dressHero_id)
local c=b["lh_id"]
local d=b["motion_id"]
a.godArmArmatrueView=GodAnimalArmatureView:new()
a._panel_lh:addChild(a.godArmArmatrueView)
if(c)then
a.godArmArmatrueView:addLihui(c)
else
a.godArmArmatrueView:addArmature(d)
end
a.label_title:setText(b.name)
a.label_content:setText(a.data.des or"")
end
S[6913]=function(a)
local b=g.databaseManager.heroDressReader:getRowById(a.data.dress_id)
local c=b["lh_id"]
local d=b["motion_id"]
a.godArmArmatrueView=GodAnimalArmatureView:new()
a._panel_lh:addChild(a.godArmArmatrueView)
if(c)then
a.godArmArmatrueView:addLihui(c)
else
a.godArmArmatrueView:addArmature(d)
end
a.label_title:setText(b.name)
a.label_content:setText(a.data.des or"")
end
S[6914]=function(a)local b=g.mainData.bagData:checkArmRefineryPoint()if a.armRedIcon==nil and b then a.armRedIcon=a:createRedIcon()a.buttonsCell.bt_refinery_arm:addChild(a.armRedIcon)a.armRedIcon:setPositionX(a.armRedIcon:getPositionX()+RED_ICON_X)a.armRedIcon:setPositionY(a.armRedIcon:getPositionY()-RED_ICON_Y)elseif a.armRedIcon and b==false then a.armRedIcon:removeFromParentAndCleanup(true)a.armRedIcon=nil end end
S[6915]=function(a)local b=g.mainData.bagData:checkAwakeRefineryPoint()if a.awakeRedIcon==nil and b then a.awakeRedIcon=a:createRedIcon()a.buttonsCell.bt_refinery_awake:addChild(a.awakeRedIcon)a.awakeRedIcon:setPositionX(a.awakeRedIcon:getPositionX()+RED_ICON_X)a.awakeRedIcon:setPositionY(a.awakeRedIcon:getPositionY()-RED_ICON_Y)elseif a.awakeRedIcon and b==false then a.awakeRedIcon:removeFromParentAndCleanup(true)a.awakeRedIcon=nil end end
S[6916]=function(a)local b=g.mainData.bagData:checkBrochureRefineryPoint()if a.brochureRedIcon==nil and b then a.brochureRedIcon=a:createRedIcon()a.buttonsCell.bt_refinery_brochure:addChild(a.brochureRedIcon)a.brochureRedIcon:setPositionX(a.brochureRedIcon:getPositionX()+RED_ICON_X)a.brochureRedIcon:setPositionY(a.brochureRedIcon:getPositionY()-RED_ICON_Y)elseif a.brochureRedIcon and b==false then a.brochureRedIcon:removeFromParentAndCleanup(true)a.brochureRedIcon=nil end end
S[6917]=function(a)local b=g.mainData.bagData:checkGodAnimalRefineryPoint()if a.godAnimalRedIcon==nil and b then a.godAnimalRedIcon=a:createRedIcon()a.buttonsCell.bt_refinery_godAnimal:addChild(a.godAnimalRedIcon)a.godAnimalRedIcon:setPositionX(a.godAnimalRedIcon:getPositionX()+RED_ICON_X)a.godAnimalRedIcon:setPositionY(a.godAnimalRedIcon:getPositionY()-RED_ICON_Y)elseif a.godAnimalRedIcon and b==false then a.godAnimalRedIcon:removeFromParentAndCleanup(true)a.godAnimalRedIcon=nil end end
S[6918]=function(a)local b=g.mainData.bagData:checkGodRefineryPoint()if a.godRedIcon==nil and b then a.godRedIcon=a:createRedIcon()a.buttonsCell.bt_refinery_god:addChild(a.godRedIcon)a.godRedIcon:setPositionX(a.godRedIcon:getPositionX()+RED_ICON_X)a.godRedIcon:setPositionY(a.godRedIcon:getPositionY()-RED_ICON_Y)elseif a.godRedIcon and b==false then a.godRedIcon:removeFromParentAndCleanup(true)a.godRedIcon=nil end end
S[6919]=function(a)local b=g.mainData.bagData:checkPetRefineryPoint()if a.petRedIcon==nil and b then a.petRedIcon=a:createRedIcon()a.buttonsCell.bt_refinery_pet:addChild(a.petRedIcon)a.petRedIcon:setPositionX(a.petRedIcon:getPositionX()+RED_ICON_X)a.petRedIcon:setPositionY(a.petRedIcon:getPositionY()-RED_ICON_Y)elseif a.petRedIcon and b==false then a.petRedIcon:removeFromParentAndCleanup(true)a.petRedIcon=nil end end
S[6920]=function(a)local b=g.mainData.bagData:checkTreasureComposePoint()if a.composeRedIcon==nil and b then a.composeRedIcon=a:createRedIcon()a.buttonsCell.bt_compose_treasure:addChild(a.composeRedIcon)a.composeRedIcon:setPositionX(a.composeRedIcon:getPositionX()+RED_ICON_X)a.composeRedIcon:setPositionY(a.composeRedIcon:getPositionY()-RED_ICON_Y)elseif a.composeRedIcon and b==false then a.composeRedIcon:removeFromParentAndCleanup(true)a.composeRedIcon=nil end end
S[6921]=function(a)local b=g.mainData.herosData:checkHeroRefinery()if a.heroRedIcon==nil and b then a.heroRedIcon=a:createRedIcon()a.buttonsCell.bt_refinery_hero:addChild(a.heroRedIcon)a.heroRedIcon:setPositionX(a.heroRedIcon:getPositionX()+RED_ICON_X)a.heroRedIcon:setPositionY(a.heroRedIcon:getPositionY()-RED_ICON_Y)elseif a.heroRedIcon and b==false then a.heroRedIcon:removeFromParentAndCleanup(true)a.heroRedIcon=nil end end
S[6922]=function(a)
local b=nil
local c=nil
if a.data["rank"][1]==a.data["rank"][2]then
a.rankStr=string.format(lang("armRecuit_5"),a.data["rank"][1])
else
a.rankStr=string.format(lang("world_team_4"),a.data["rank"][1],a.data["rank"][2])
end
a.Label_place_num:setText(a.rankStr)
end
S[6923]=function(a)local b=0 local c=lang"shen_66"a._sweepingLbl:setText(c)local d=CCDelayTime:create(.05)local e=CCCallFunc:create(function()b=b+1 if b>=4 then b=0 end local d=c for e=1,b do d=d.."."end a._sweepingLbl:setText(d)end)a._sweepingLbl:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(d,e)))end
S[6924]=function(a)local b=0 local c=lang"shen_66"a._sweepingLbl:setText(c)local d=CCDelayTime:create(.6)local e=CCCallFunc:create(function()b=b+1 if b>=4 then b=0 end local d=c for e=1,b do d=d.."."end a._sweepingLbl:setText(d)end)a._sweepingLbl:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(d,e)))end
S[6925]=function(a)
local b={}
b["Button_confirm"]=function()a:onButtonConfirm()end
b["Button_cancel"]=function()a:onButtonCancel()end
b["Button_reduce"]=function()a:onButtonChangeNum(-1)end
b["Button_add"]=function()a:onButtonChangeNum(1)end
b["Button_reduce10"]=function()a:onButtonChangeNum(-10)end
b["Button_add10"]=function()a:onButtonChangeNum(10)end
return b
end
S[6926]=function(a)
local b={}
b["Button_confirm"]=function()a:onButtonConfirm()end
b["Button_cancel"]=function()a:onButtonCancel()end
b["Button_reduce"]=function()a:onButtonChangeNum(-1)end
b["Button_reduce10"]=function()a:onButtonChangeNum(-10)end
b["Button_add"]=function()a:onButtonChangeNum(1)end
b["Button_add10"]=function()a:onButtonChangeNum(10)end
return b
end
S[6927]=function(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_introduction"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_bag"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_Reward"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_soreRank"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_dailyGift"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_T"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_+"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_L"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[6928]=function(a)
local b={}
b["Image_slot1"]=function()a:onTouchPos(1)end
b["Image_slot2"]=function()a:onTouchPos(2)end
b["Image_slot3"]=function()a:onTouchPos(3)end
b["Image_slot4"]=function()a:onTouchPos(4)end
b["Image_slot5"]=function()a:onTouchPos(5)end
b["Image_slot6"]=function()a:onTouchPos(6)end
return b
end
S[6929]=function(a,b)
a._data=b
if b then
local c=a._data["uname"]or""
local d=a._data.server_id
local e=string.format(".s%s",d%10000)
a._lb_name:setText(c..e)
local f=a._data["level"]or 0
a._lb_level:setText(tostring(f))
local g=a._data["fight_force"]or 0
a._lb_ability:setText(tostring(g))
end
end
S[6930]=function(a,b)
if a._icon==nil then
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_3,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a._icon)
a._icon:setPosition(ccp(10,0))
if a._icon.setNumFontSize then
a._icon:setNumFontSize(14)
end
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b)
end
end
S[6931]=function(a,b)
local c=b.data
if a.smView then
a.smView:setVisible(c)
end
a.btnsItem:setVisible(c)
a.priceItem:setVisible(c)
a.chatItem:setVisible(c)
a.Panel_top:setVisible(c)
a.Panel_left_adapter:setVisible(c)
a.Panel_right_adapter:setVisible(c)
a.Button_shouhui:setVisible(c)
if not c then
if a.smView then
a.smView:refreshEffect(true)
end
end
end
S[6932]=function(a,b)
local c=nil
if(b)then
c=ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))
else
c=ccc3(g.colorConst.getRGB(g.colorConst.color_8d8d8d))
end
a.label_name:setColor(c)
a.label_des:setColor(c)
a.image_bg:setVisible(not b)
a.image_bg_light:setVisible(b)
a.image_flag:setVisible(not b)
a.image_flag_light:setVisible(b)
end
S[6933]=function(a,b,c)
super.setData(a,b,c)
a.lb_desc:setText(b.desc)
a.lb_progress:setText(string.format("%d/%d",b.curNum,b.taskGoal[#b.taskGoal]))
local d=b.reward
a._listView:resetData(d)
local e=a.data.state
for f=1,#a._rewardStateTab do
a._rewardStateTab[f]:setVisible(f==e)
end
end
S[6934]=function(a,b,c,d)
local e
if c==1 then
for f,h in pairs(g.mainData.heroFormationData:getGodAnimalData())do
g.mainData.heroFormationData:setGodAnimalData(nil,f)
end
FormationTipUtil:showFcTip()
else
e=g.mainData.heroFormationData:setGodAnimalData(nil,c)
end
sendNotification(g.noteConst.FORMATION_GODANIMAL_CHG_OK,b)
if d then
d()
end
if e then
g.alertSuspend:showAlert(lang("translate_1249"))
end
end
S[6935]=function(a)a._stopNoter=nil a._dataIsChange=nil if not tolua.isnull(a.redIcon)then a.redIcon:removeFromParentAndCleanup(true)a.redIcon=nil end if a._listViewAdapter then a._listViewAdapter:dispose()a._listViewAdapter=nil end a.proxy=nil a:unloadEffect()a:removeNote()if not tolua.isnull(a._resourcesUI)then a._resourcesUI:dispose()a._resourcesUI=nil end super.dispose(a)end
S[6936]=function(a)
a:removeEffect()
local b=a:getState()
a.Image_zhezhao:setVisible(false)
if b==1 then
a.Image_gou:setVisible(true)
a._icon:setTouchEnabled(true)
a.Image_zhezhao:setVisible(true)
elseif b==2 then
a.Image_gou:setVisible(false)
a._icon:setTouchEnabled(false)
a:addEffect()
elseif b==3 then
a.Image_gou:setVisible(false)
a._icon:setTouchEnabled(true)
end
end
S[6937]=function(a)regNotification(g.noteConst.HERO_ADD_HUNSHI_OK,a.onAddItem,a)regNotification(g.noteConst.HERO_REMOVE_HUNSHI_OK,a.onRemoveItem,a)regNotification(g.noteConst.HERO_TRANSFER_HUNSHI_OK,a.onTransferItem,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)regNotification(g.noteConst.HUNSHI_REINFORCE_OK,a.update,a)regNotification(g.noteConst.BROCHURE_PROGRESS_OK,a.update,a)regNotification(g.noteConst.FORMATION_HERO_ON_OK,a.onHeroOnOK,a)end
S[6938]=function(a)regNotification(g.noteConst.HERO_ADD_HUNYU_OK,a.onAddItem,a)regNotification(g.noteConst.HERO_REMOVE_HUNYU_OK,a.onRemoveItem,a)regNotification(g.noteConst.HERO_TRANSFER_HUNYU_OK,a.onTransferItem,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)regNotification(g.noteConst.HUNYU_REINFORCE_OK,a.update,a)regNotification(g.noteConst.BROCHURE_PROGRESS_OK,a.update,a)regNotification(g.noteConst.FORMATION_HERO_ON_OK,a.onHeroOnOK,a)end
S[6939]=function(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_armAtt_cell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._lb_att_name=a._panel:getUIByName("Label_att_name")
g.util.addLabelStroke(a._lb_att_name,ccc3(0x42,0x1f,0x1b))
a._lb_att_num=a._panel:getUIByName("Label_att_num")
a._lb_add_att=a._panel:getUIByName("Label_add_att")
a:addNoter()
end
S[6940]=function(a)
if a.item_tip~=nil then
a.item_tip:dispose()
a.item_tip:removeFromParentAndCleanup(true)
a.item_tip=nil
end
if a.arm_juanzhou~=nil then
a.arm_juanzhou:removeFromParentAndCleanup(true)
a.arm_juanzhou=nil
end
if a.arm_juanzhou_baiping~=nil then
a.arm_juanzhou_baiping:removeFromParentAndCleanup(true)
a.arm_juanzhou_baiping=nil
end
g.numberUtil:killAllMotions()
a:removeRes()
a:removeNoter()
a.currentItem=nil
super.dispose(a)
end
S[6941]=function(a)if not a.proxy.currentTower.isCurrent then if a.proxy:getCanAttackTimes()<=0 then g.alertSuspend:showAlert(lang"dota_strongh_cell_no_attack_times")return end end local b=a.proxy.currentTower.dbItem.pre_id if b then local c=a.proxy:getTowerDataById(b)if c.isPass then a.proxy:normalAttack()else g.alertSuspend:showAlert(string.format(lang"translate_821",b))end else a.proxy:normalAttack()end end
S[6942]=function(a)
if not g.mainData.legionCrossServerData:getGuildID()then
g.assetManager:removeSpriteFrameByName("UI_clan")
g.assetManager:removeSpriteFrameByName("clanBuilding")
end
sendNotification(g.noteConst.MAIN_UI_VISIBLE,true)
a._proxy=nil
a._list_adapter=nil
a._list_send_server=nil
a._search_send_server=nil
a._type=nil
a._list_type=nil
a._search_type=nil
a._inputBox:removeFromParentAndCleanup(true)
a._inputBox=nil
a:removeNoter()
super.dispose(a)
end
S[6943]=function(a)local b local c for d=1,2 do b=a.heroInfo:getLastWashId(a:weighProWash(d))if b then c=a:weighProWash(d)break end end c=c or a.select_attr_index a:selectAttrItem(c)a.attr_item1:setData(a.heroInfo,a:weighProWash(1))a.attr_item2:setData(a.heroInfo,a:weighProWash(2))a:updateLastWashAttr(b)a:updateBox()end
S[6944]=function(a)
local b=a._dataClass._remainNum
a._proxy:funcTip("剩余次数信息",b)
a.lb_aloneFreightnNum:setText(b.personalFreight)
a.lb_legionFreightNum:setText(b.legionFreight)
a.Label_treasureGrainNum:setText(b.treasure_passenger_num)
a.Label_treasureGrainNum_limit:setText(b.treasure_group_trans_num)
a.lb_passengerNum:setText(b.passenger)
a.lb_robNum:setText(b.rob)
a.lb_helpRobNum:setText(b.helpRob)
a.lb_helpDefNum:setText(b.helpDef)
end
S[6945]=function(a)
local b=a.sMap:getMap()
local c=CCSize(b:getMapWidth(),b:getMapHeight())
local d=ccp(0,0)
a.smView=SuperMapSmallMapView:new({mapInstance=a.sMap,mapSize=c})
a.Panel_left_adapter:addChild(a.smView)
local e=a._proxy:getSmallMapScaFactor()
a.sMap:addToTouchCamera(a.smView.Panel_small_screen,true,1/e,a.map_start_pos)
end
S[6946]=function(a)local b={}b.Button_wash=function()a:onButtonWash()end b.Button_cancel=function()a:onButtonCancel()end b.Button_replace=function()a:onButtonReplace()end b.Button_lock=function()a:onButtonLock()end b.Button_attrshow=function()a:onButtonAttrShow()end b.Button_attrchange=function()a:onButtonAttrchange()end b.Image_autorewash_bg=function()a:onAutoWashBg()end return b end
S[6947]=function(a,b)
a.UserExList=b["UserExList"]or{}
a.UserBattleLogList=b["UserBattleLogList"]or{}
a._proxy:setPersonFightInfoData(a.UserBattleLogList)
local c={}
for d,e in ipairs(a._proxy.GuildUserList)do
a:getUserKillNum(e)
table.insert(c,e)
end
a:userExListSort(c)
a._listViewAdapter:resetData(c)
a.Image_tishi_bg:setVisible(false)
a.Label_tishi:setVisible(false)
end
S[6948]=function(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_game_assistant_filtrateCell")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:addChild(a.panel)
a._chapterLbl=a.panel:getUIByName("Label_name")
a.Image_select=a.panel:getUIByName("Image_select")
a.Image_bgSelect=a.panel:getUIByName("Image_bgSelect")
a.Image_bgSelect:setTouchEnabled(true)
end
S[6949]=function(a,b)
table.sort(b,function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality<b.dbItem.quality
end
local c=a.heroDbItem.country or 5
local d=b.heroDbItem.country or 5
if c~=d then
return c<d
end
if a.dbItem.id~=b.dbItem.id then
return a.dbItem.id<b.dbItem.id
end
end)
end
S[6950]=function(a,b)local c=b.data.dto if c.DefUid==0 then return end a.userData=g.mainData.superMapMapData.userData a.userSelfInfo=a.userData:getSelfInfo()if a.userSelfInfo.BaseUserInfo.Uid==c.DefUid or a.userSelfInfo.BaseUserInfo.Uid==c.AtkUid then table.insert(a.palyTab,c)if not a.isPaly and a.palyTab[1]~=nil then a:palyNext()end end end
S[6951]=function(a,b)
local c={}
c["arm"]=a.arm
c["attr_before"]=a.attrMap_before_temp
c["attr_after"]=ArmColorGoldUtil:getAttr(a.arm,a.arm.colorGold_rank,a.arm.colorGold_level)
c["rank_before"]=b
c["id_before"]=a.arm["dbItem"]["before_colorGold"]or a.arm["dbItem"]["id"]
g.moduleManager.open(g.panelNameConst.armColorGoldOkPanel,c)
a:setCanOperate(true)
end
S[6952]=function(a,b)
local c={}
c["arm"]=a.arm
c["attr_before"]=a.attrMap_before_temp
c["attr_after"]=ArmPurpleGoldUtil:getAttr(a.arm,a.arm.purpleGold_rank,a.arm.purpleGold_level)
c["rank_before"]=b
c["id_before"]=a.arm["dbItem"]["before_purpleGold"]or a.arm["dbItem"]["id"]
g.moduleManager.open(g.panelNameConst.armPurpleGoldOkPanel,c)
a:setCanOperate(true)
end
S[6953]=function(a,b,c)
a._icon:removeAllChildrenWithCleanup(true)
local d=g.priceIconFactory:createIconById_revert(g.priceTypeConst.ITEM,b,c,g.priceTypeConst.TYPE_4)
a._icon:addChild(d)
d:setAnchorPoint(ccp(.5,.5))
local e=40
local f=40
if g.itemFactory:getItemTypeByTid(b)==g.itemConsts.ITEM_TYPE_YANWU then
e=45
f=30
end
d:setPosition(ccp(e,f))
end
S[6954]=function(a,b,c)
a._itemId=b
if a._itemId==nil then
a._oneKeySweepBtn:setVisible(false)
a._oneKeyResetBtn:setVisible(false)
else
local d=g.mainData.userdata.level
local e=d>=g.databaseManager.currentConfigReader:getOneKeySweepLevelLimit()
if(not c)or(not c.strongh_link)or#c.strongh_link==0 then
e=false
end
a._oneKeySweepBtn:setVisible(e)
a._oneKeyResetBtn:setVisible(e)
end
end
S[6955]=function(a,b,c)
super.setData(a,b,c)
local d=string.format(".s%s",b.ServerId%10000)
a.Label_name:setText(string.format("%s%s",b.RoleName,d))
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.Quality)))
a.Label_jisha_num:setText(b.PvPKillNum or 0)
a.Label_gongcheng_num:setText(b.PvEKillNum or 0)
a:setHeadImage(b)
end
S[6956]=function(a,b,c)
local d=Label:create()
d:setFontSize(22)
d:setColor(ccc3(0xce,0xba,0xad))
d:setAnchorPoint(ccp(0,0))
d:setPositionX(0)
d:setText(b)
if c then
d:setColor(ccc3(0x52,0xf9,0x1e))
end
local e=Layout:create()
e:setSize(CCSizeMake(200,30))
e:addChild(d)
return e
end
S[6957]=function(a,b,c)
local d=a._dataClass._curTempNewCartType
local e=a._dataClass._tempNewCartInfo[d]
local f={}
if b==0 then
f={e.leader}
else
f=e.passenger[b]
end
super.setData(a,f,c)
a._index=c
a._carriageIndex=b
if#a.data>0 then
a._proxy:funcTip("车厢 "..a._carriageIndex,f)
end
a:refreshUI()
end
S[6958]=function(a,b,c)local d=1 local function e()if d>#b then if c then c()end return end local a=b[d]d=d+1 g.network:sendMsg(g.netConst.CS_FRIEND_PRESENT_ENERGY,function(b)if type(b)=="table"and b.ret=="ok"then g.mainData.friendData:addTodayPresentUids{a}end e()end,{{a}},true)end e()end
S[6959]=function(a)
a._btnListViewAdapter=ListViewWithBaseCellAdapter:new()
a._btnListViewAdapter:regUI(a.ListView_yeqian,ActivityRechargeGiftBtnCell,135,5,1,46,0)
local b=a.dbData:getAllIds()
local c={}
for d,e in ipairs(b)do
local f=a.dbData:getRowById(e)
f.fun=function(b)a:updateLayer(b)end
table.insert(c,f)
end
a._btnListViewAdapter:resetData(c)
end
S[6960]=function(a)
a.effect=g.spineSpriteManager:getEffectSprite("zijinping","zijinping")
a.smoke=g.spineSpriteManager:getEffectSprite("zijinpingTX_yanwu","zijinpingTX_yanwu")
a.panel_bottle:addChild(a.smoke)
a.panel_bottle:addChild(a.effect)
a.effect:setPosition(ccp(-12,-75))
a.smoke:setPosition(ccp(-12,-75))
a.effect:setScale(0.7)
a.smoke:setScale(0.7)
a.bottleState=1
end
S[6961]=function(a)
a.panel=g.baseJsonUI:new("UI_arm_gildGold_attr2")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
for b=1,8 do
a["_lblLevel"..b]=a.panel:getUIByName("Label_attr_name"..b)
end
for c=1,10 do
a["_lblItemName"..c]=a.panel:getUIByName("Label_attr_before"..c)
a["_lblNum"..c]=a.panel:getUIByName("Label_attr_after"..c)
end
end
S[6962]=function(a)
a.panel=g.baseJsonUI:new("UI_pet_colorGold_attr2")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
for b=1,8 do
a["_lblLevel"..b]=a.panel:getUIByName("Label_attr_name"..b)
end
for c=1,10 do
a["_lblItemName"..c]=a.panel:getUIByName("Label_attr_before"..c)
a["_lblNum"..c]=a.panel:getUIByName("Label_attr_after"..c)
end
end
S[6963]=function(a)
a.panel=g.baseJsonUI:new("UI_pet_trayGold_attr2")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
for b=1,8 do
a["_lblLevel"..b]=a.panel:getUIByName("Label_attr_name"..b)
end
for c=1,10 do
a["_lblItemName"..c]=a.panel:getUIByName("Label_attr_before"..c)
a["_lblNum"..c]=a.panel:getUIByName("Label_attr_after"..c)
end
end
S[6964]=function(a)
a:removeNote()
a:removeRes()
if a._effect_util then
a._effect_util:dispose()
a._effect_util=nil
end
if a._spine_bg then
a._spine_bg:dispose()
end
a._spine_bg=nil
a.select_level=nil
a.is_level_up=nil
a:removeLihuiSprite()
if(a.arm["formationPos"]~=nil)then
sendNotification(g.noteConst.HERO_ARM_PANEL_CLOSE)
end
if a.callback then
a.callback()
end
super.dispose(a)
end
S[6965]=function(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_battleOutput_cell1")
a.lb_attack=a._panel:getUIByName("Label_attack")
a.lb_pre=a._panel:getUIByName("Label_percent")
a.progress_bar=ProgressBarWithUI:new(a._panel:getUIByName("ProgressBar"))
a.panel_right=a._panel:getUIByName("Panel_right")
a.progress_bar:setDirection(1)
a:addChild(a._panel)
a:setSize(a._panel:getSize())
end
S[6966]=function(a)
if a.isBind then return end
if not g.festivalManager:isOpen(g.festivalConst.RECHARGE)then
return
end
a.rechargeData=g.mainData.activityData:getRechargeData()
if not a.rechargeData or not a.rechargeData["recharge_gold"]then
return
end
a.gold_all=g.mainData.userdata.gold_recharge_accum_all
g.mainData.userdata:bindSetter("gold_recharge_accum_all",a._goldAllChange,a)
regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)
a.isBind=true
end
S[6967]=function(a)
local b=a.data.quality
local c=a.data.dress_id
a:_removeHeadImage()
local d=a.data.avatar_id or 0
local e=a.data.title_id
a.headImage=HeadIcon:new()
local f={
utid=a.data.utid,
size=80,
quality=b,
fashionId=c,
frameId=d,
title_id=e,
}
a.headImage:setData(f)
a.headIcon:addChild(a.headImage)
end
S[6968]=function(a)
local b=g.databaseManager.currentConfigReader:getConfig()["hero_intro_effcts"]
if(HeroProxy:ins().heroAttrUI_effect_count>=b[4])then
return
else
HeroProxy:ins().heroAttrUI_effect_count=HeroProxy:ins().heroAttrUI_effect_count+1
end
if(g.mainData.userdata.level>=b[1]and g.mainData.userdata.level<=b[2])then
a.num=0
a.num_max=b[3]
a:playEffect()
end
end
S[6969]=function(a)
local b=g.mainData.collectionData:getCollectionConfigStaticData()[a._curIndex or 1]
local c=b.collection_score
local d=g.mainData.collectionData:getAllScore(a._curIndex or 1)
local e=g.mainData.collectionData:getInfo().scoreRewardStatus["page_"..a._curIndex]
local f=1
for h,i in ipairs(c)do
if d>=i and e[tostring(h)]then
f=h
else
break
end
end
return f
end
S[6970]=function(a)
local b=function()a._proxy:doRemove(a._data.server_id,a._data.pid)end
local c={
cancelCb=nil,
sureCb=b,
tip1=string.format(lang("legion_remove_member_tip"),a._data["uname"]),
tip2="",
spendNum=0,title=lang("prompt"),
cancelBtnText=lang("cancel"),
sureBtnText=lang("ok")}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,c)
end
S[6971]=function(a)
local b={}
for c,d in ipairs(a:getTreasure())do
if d.dbItem.if_exp==0 then
local e,f=d:getReinforceExp()
if(d.dbItem.quality==6)then
table.insert(b,d)
elseif(e>1 or f>0 or d.progress_level>0 or d.reinforce_exp>0)then
table.insert(b,d)
end
end
end
a:sortArmItemHeighten(b)
return b
end
S[6972]=function(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_godarm_handbook_starPreview_item")
a:addChild(a.panel)
a.starNumLab=a.panel:getUIByName("Label_starNum")
a.attrLab={}
for c=1,4 do
local d={}
d.attrName=a.panel:getUIByName("Label_attrName"..c)
d.attr=a.panel:getUIByName("Label_attr"..c)
table.insert(a.attrLab,d)
end
end
S[6973]=function(a,b,c)super.ctor(a,b)g.assetManager:loadRes(TX_URL1)g.assetManager:loadRes(wupinhuode_huodejiangli_down1)a._panel=nil a._needAddNum=c.needAddNum a._isSweepAll=c.isSweepAll a._data=c.data a._chapter_id=c.chapter_id a._copyId=c.copyId a:initLayout()g.mainData.userdata:bindSetter("level",a.levelChange,a)a:setBlackBg()a:addNoter()end
S[6974]=function(a,b,c)
super.setData(a,b,c)
local d=a.proxy:getTaskDataByTaskId(a.data["id"])
a._listViewAdapter:resetData(b["task_reward_item"])
a.Label_geren_name:setText(b["name"])
local e=d[1]
if e>b["num"]then
e=b["num"]
end
a.Label_zhanli:setText(string.format("%s/%s",e,b["num"]))
a:setBtnState()
end
S[6975]=function(a,b,c)
local d=b.path
local e=b.isBigItem
if not d then
return nil
end
local f={}
local g=#d
if not e then g=#d-1 end
if#d==1 then g=1 end
for h=1,g do
local i=d[h]
local j=MapCoorDto:new(i)
local k=a:createColor(j,c)
table.insert(f,k)
end
return f
end
S[6976]=function(a,b,c)
local d={}
local e={}
for f,h in pairs(g.mainData.bagData.bagBrochureMap)do
if(h["dbItem"]["if_exp"]~=1)then
table.insert(d,h)
end
end
local i=g.mainData.heroFormationData:getAllBrochures()
for j,k in pairs(i)do
if(k["formationPos"]~=b)then
table.insert(e,k)
end
end
return d,e
end
S[6977]=function(a)
a:_removeHeadImage()
local b=a.leftUserData.BaseUserInfo
local c=b.UtID
local d=b.Quality
local e=b.DressID
local f=b.AvatarID or 0
local g=b.TitleID
a.headImage=HeadIcon:new()
local h={
utid=c,
size=80,
quality=d,
fashionId=e,
frameId=f,
title_id=0
}
a.headImage:setData(h)
a.Image_icon_left:addChild(a.headImage)
end
S[6978]=function(a)
a:_removeHeadImageRight()
local b=a.rightUserData.BaseUserInfo
local c=b.UtID
local d=b.Quality
local e=b.DressID
local f=b.AvatarID or 0
local g=b.TitleID
a.headImage2=HeadIcon:new()
local h={
utid=c,
size=80,
quality=d,
fashionId=e,
frameId=f,
title_id=0
}
a.headImage2:setData(h)
a.Image_icon_right:addChild(a.headImage2)
end
S[6979]=function(a)
for b,c in ipairs(a.npcData)do
local d=a.proxy:getMonsterHpById(a.record["id"],c["heroIconInfo"]["position"])
if d==0 then
c["heroIcon"]["icon"]:setColor(ccc3(125,125,125))
c["image_zhenwang"]:setVisible(true)
else
c["heroIcon"]["icon"]:setColor(ccc3(255,255,255))
c["image_zhenwang"]:setVisible(false)
end
end
end
S[6980]=function(a)
for b,c in ipairs(a.npcData)do
local d=a.proxy:getMonsterHpById(a.record["id"],c["monster"][2])
if d==0 then
c["icon"]["icon"]:setColor(ccc3(125,125,125))
c["image_zhenwang"]:setVisible(true)
else
c["icon"]["icon"]:setColor(ccc3(255,255,255))
c["image_zhenwang"]:setVisible(false)
end
end
end
S[6981]=function(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_LANTERNRIDDLES_CONFIG)then
g.alertSuspend:showAlert(lang("translate_1839"))
return
end
local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_LANTERNRIDDLES_CONFIG)
if g.mainData.userdata.level<b:getRowById(1).level then
g.alertSuspend:showAlert(string.format(lang("translate_927"),b:getRowById(1).level))
return
end
g.moduleManager.open(g.panelNameConst.actLanternRiddlesPanel)
end
S[6982]=function(a)
local b=a.redPoints
for c=1,4 do
b[c]=AdRpNode:new()
b[c]:setLeafCheckCallback(
function()
local b=false
for d,e in ipairs(a.typeMap[c])do
local f=a.titleData[e]
if(f.data>=f.target_num)and f.time==0 then
b=true
break
end
end
return b
end
)
b.playerTitle:addChild(b[c])
end
end
S[6983]=function(a)
local b=string.format("%s%s.png",g.resPathConst.Icon,a.linkDb.icon)
if a.functionIcon==nil then
a.functionIcon=ImageView:create()
a.functionIcon:loadTexture(b)
a.functionIcon:ignoreContentAdaptWithSize(false)
a.functionIcon:setSize(CCSize(80,80))
a.functionIcon:setPosition(ccp(a.img_icon:getPositionX(),a.img_icon:getPositionY()))
a:addChild(a.functionIcon)
end
end
S[6984]=function(a)
local b=string.format("%s%s.png",g.resPathConst.Icon,a.linkDb.icon)
if a.shopIcon==nil then
a.shopIcon=ImageView:create()
a.shopIcon:loadTexture(b)
a.shopIcon:ignoreContentAdaptWithSize(false)
a.shopIcon:setSize(CCSize(80,80))
a.shopIcon:setPosition(ccp(a.img_icon:getPositionX(),a.img_icon:getPositionY()))
a:addChild(a.shopIcon)
end
end
S[6985]=function(a,b)
if a.itemIcon==nil then
a.itemIcon=BaseItemIcon:new()
a.itemIcon:setItemInfo(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
a.itemIcon:showNewTip()
a.img_icon:addChild(a.itemIcon)
a.itemIcon:setTouchEnabled(true)
a.itemIcon:addTouchEventListener(function(b,c)a:iconSelected(b,c)end)
else
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
a:addItemIcon(b)
end
end
S[6986]=function(a,b)
if b then
a.strongh_info={}
for c,d in pairs(b)do
local e={}
c=tonumber(c)
e["is_pass"]=false
if d["va_is_pass"]and d["va_is_pass"]==1 then
e["is_pass"]=true
end
local f=BitArray:new()
f:setDecimal2BitArray(d["va_star_status"])
e["get_reward"]=f
e["box_reward_tag"]=b["va_strongh_box_reward"]
a.strongh_info[c]=e
end
end
end
S[6987]=function(a,b)
local c=function(b,c)
local d=a:getSortWeight(b)
local e=a:getSortWeight(c)
if d==e then
local f=a.titleData[b].titleCData.quality
local g=a.titleData[c].titleCData.quality
if f==g then
return b<c
else
return f>g
end
else
return a:getSortWeight(b)>a:getSortWeight(c)
end
end
table.sort(b,c)
end
S[6988]=function(a,b)
local c=0
if b and string.len(b)>0 then
local d=string.sub(b,5,-1)
if string.find(d,"_")then
local e=g.util:split(d,"_")
c=(tonumber(e[1])or 0)+(tonumber(e[2])or 0)
else
c=tonumber(d)
end
end
return string.format(".s%s",c%10000)
end
S[6989]=function(a,b)
local function c()
if b then b()end
end
if not a._is_first_fight then c()return end
a._is_first_fight=false
local d=g.databaseManager.copyReader:getCopyInfoById(a._strongh_id)
if a._fight_is_success and d.dialogSuccess then
enDialogProxy:showDialog(d.dialogSuccess,function()c()end)
elseif(not a._fight_is_success)and d.dialogFail then
enDialogProxy:showDialog(d.dialogFail,function()c()end)
end
end
S[6990]=function(a,b,c)
super.ctor(a)
a:initAdapter()
a._proxy=LegionCrossServerProxy:ins()
if not c then
c={}
end
a._cur_build_id=c[1]or LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_HALL_ID
a._cur_page=c[2]or pageMap[a._cur_build_id][1]
if LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_HALL_ID==a._cur_build_id then
a._proxy:checkDataAvialable(function()a:initLayout()end)
else
a:initLayout()
end
a:setBlackBg()
end
S[6991]=function(a,b,c)
super.setData(a,b)
a.data=b
a.lable_fight:setText(g.util.dealNumToWanStr(tonumber(a.data.fight_force)))
a.lable_name:setText(string.format("%s[s%d]",a.data.uname,a.data.server_id%10000))
a.lable_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.data.quality)))
a:setHeadImage(a.image_Icon,a.data)
end
S[6992]=function(a,b,c)
if not b then
return
end
c=c or 22
local d={}
for e,f in pairs(b)do
local h=f["txt"]
local i=f["color"]
local j=f["isStroke"]
local k={["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=h,["color"]=i,
["fontSize"]=c,["isStroke"]=j}
table.insert(d,k)
end
return d
end
S[6993]=function(a,b,c,d,e,f,h)g.mainData.heroWashData:setHeroWashBoxStatus(e,f)if g.mainData.heroWashData:checkHeroWashBoxStatus(e)then g.mainData.heroWashData:resetHeroWashBoxesStatus(e)local i=#a.heroWashConfig["lucky_reward_limit"..e]local j=a.heroWashConfig["lucky_reward_limit"..e][i]g.mainData.heroWashData:decHeroWashLuckyNum(e,j)end d:setLastWashId(e,b)if h then h()end end
S[6994]=function(a)a.lay_bg_black=CCLayerColor:create(ccc4(0,0,0,255),g.config.designSize.width+500,g.config.designSize.height+1500)a.lay_bg_black:setColor(ccc3(0,0,0))a.lay_bg_black:setPosition(ccp(-100,-500))a.lay_bg_black:setAnchorPoint(ccp(0,0))a._panel:addNode(a.lay_bg_black)a.lay_bg_black:setZOrder(-10)end
S[6995]=function(a)
a:_removeHeadImage()
local b=a.leftUserData.BaseUserInfo
local c=b.UtID
local d=b.Quality
local e=b.DressID
local f=b.AvatarID or 0
local g=b.TitleID
a.headImage=HeadIcon:new()
local h={
utid=c,
size=66,
quality=d,
fashionId=e,
frameId=f,
title_id=0,
}
a.headImage:setData(h)
a.Image_left:addChild(a.headImage)
end
S[6996]=function(a)
a:_removeHeadImage2()
local b=a.rightUserData.BaseUserInfo
local c=b.UtID
local d=b.Quality
local e=b.DressID
local f=b.AvatarID or 0
local g=b.TitleID
a.headImage2=HeadIcon:new()
local h={
utid=c,
size=66,
quality=d,
fashionId=e,
frameId=f,
title_id=0,
}
a.headImage2:setData(h)
a.Image_right:addChild(a.headImage2)
end
S[6997]=function(a)
super.run(a)
local b=g.util:getPlatformNameByID_2(a.friendData.server_id)
a.Label_name:setText(string.format("%s%s",a.friendData.uname,b))
a.panel:getUIByName("Label_gongHui1"):setText(lang("translate_3591"))
a.panel:getUIByName("Label_gongHui1"):setPositionX(589-22)
a.Label_fcV:setText(g.util.dealNumToWanStr(tonumber(a.friendData["fight_force"]))or lang("friend_16"))
end
S[6998]=function(a)local b,c=proxy:getAllCanShowPageIds()local d={}for e,f in ipairs(b)do d[e]=g.databaseManager.astrolabePageReader:getAstrolabeDto(f)end if a._isTheLastStar then c=a._listViewAdapter:getSelectedIndex()end a._listViewAdapter:resetData(d)local h=c if not d[h]then h=1 end a._listViewAdapter:selectedIndex(h)a:_pageSelected(d[h])a._isNewLastStar=false end
S[6999]=function(a)
local b,c=0,0
for d,e in ipairs(mapPicUrl)do
local f=ImageView:create()
f:setAnchorPoint(ccp(0,0))
f:loadTexture(e)
a._bgLayer:addChild(f)
f:setPositionX((d-1)*f:getSize().width)
b=f:getSize().width+b
c=f:getSize().height
end
a:setContentSize(CCSize(b,c))
end
S[7000]=function(a)
local b=HeroProgressItemSlot:new()
local c=a.panel:getUIByName("Image_frame1")
b:regUi(c)
a["slot_1"]=b
local d=HeroProgressHeroSlot:new()
local e=a.panel:getUIByName("Image_frame2")
d:regUi(e)
a["slot_2"]=d
local f=HeroProgressItemSlot:new()
local g=a.panel:getUIByName("Image_frame3")
f:regUi(g)
f._ui:setVisible(false)
a["slot_3"]=f
end
S[7001]=function(a)
local b=a._dataClass._configDbReader:getRowById(1).refresh_cd
local c=g.timeManager:getServerTime()
local d=a._dataClass._lastRefreshTime
local e=b-(c-a._dataClass._lastRefreshTime)
if e<=0 then
a.refreshCDLab:setVisible(false)
a.refreshTimerLab:setLessTime(0)
a._isRefreshCd=false
else
a.refreshCDLab:setVisible(true)
a.refreshTimerLab:setLessTime(e)
a._isRefreshCd=true
end
a:initOtherCarts()
end
S[7002]=function(a)
local b=a._dataClass:getTaskIds()
a._listView:resetData(b)
a.lb_progress:setText(a._dataClass:getFinishedTaskNum().."/"..#b)
local c=g.timeManager:getServerTime()
local d=g.timeUtil:getDateByTime(c+86400)
local e=os.time({year=d.year,month=d.month,day=d.day,hour="00"})
a._timeAdapter:setLessTime(e-c)
end
S[7003]=function(a)
local b=g.baseJsonUI:new("UI_armAndTreasure_chooseItem")
a._panel=b
b:addEvent(a:createEventTable())
b:addTouchBeginSoundMap(a:createTabSound())
a:addChild(b)
a._lb_name=b:getUIByName("Label_name")
g.util.addLabelStroke(a._lb_name,ccc3(0,0,0))
a._lb_exp=b:getUIByName("Label_exp")
a._lb_level=b:getUIByName("Label_level")
a._check_box=b:getUIByName("CheckBox_9")
end
S[7004]=function(a)
local b=g.moduleManager.moduleManagerController
local c=b.panelManager
if c:checkHasOpenPanel(g.panelNameConst.activityHunshiRafflePanel)then
local d=b:getCurSceneName()
local e=c:getAllPanelByCurScene(d,false)
for f=1,2 do
if e[f]and e[f]:getName()==g.panelNameConst.activityHunshiRafflePanel then
g.moduleManager.open(g.panelNameConst.activityHunshiRaffleAchievePanel)
return
end
end
end
g.moduleManager.open(g.panelNameConst.activityHunshiRafflePanel)
end
S[7005]=function(a)
local b=g.timeManager:getServerTime()
local c=math.max(0,a.data.end_time-b)
local d=math.min(c/a.dbData.time,1)
local e,f=a:getPosition()
a._proxy:funcTip(lang("translate_3944"),{
b,
a.data.end_time,
c,
a.dbData.time,
d,
"x = "..e,
"y = "..f,
"zOrder = "..a:getZOrder()
})
end
S[7006]=function(a)
local b=false
local c=false
if a._index<=3 then
b=true
elseif a._index<=10 then
c=true
end
a._lb_rank:setText(a._index)
a._img_rank_top:setVisible(b)
if b then
local d=string.format("%s%s.png",g.resPathConst.PublicSourceIcon,a._proxy._rankIconArray[a._index])
a._img_rank_top:loadTexture(d)
a._lb_rank:setText("")
end
a._img_rank_normal:setVisible(c)
end
S[7007]=function(a)local b={}b.Button_levelUpFive=function()a:onButtonLvUp(5)end b.Button_levelUp=function()g.guideManager:nextStep(a._guideDto)a:onButtonLvUp(1)end b.Image_exp1=function()a:onTouchSlot(1)end b.Image_exp2=function()a:onTouchSlot(2)end b.Image_exp3=function()a:onTouchSlot(3)end b.Image_exp4=function()a:onTouchSlot(4)end return b end
S[7008]=function(a)
local b={}
b["Button_confirm"]=function(...)a:onConfirm()end
b["Button_cancel"]=function(...)a:close()end
b["Button_reduce"]=function(...)a:reduceNum(1)end
b["Button_reduce10"]=function(...)a:reduceNum(10)end
b["Button_add"]=function(...)a:addNum(1)end
b["Button_add10"]=function(...)a:addNum(10)end
return b
end
S[7009]=function(a,b)
a.AtkFightInfo={}
a.DefFightInfo={}
for c,d in ipairs(b)do
if not a.AtkFightInfo[d.AtkUid]then
a.AtkFightInfo[d.AtkUid]={}
end
if not a.DefFightInfo[d.DefUid]then
a.DefFightInfo[d.DefUid]={}
end
table.insert(a.AtkFightInfo[d.AtkUid],d)
table.insert(a.DefFightInfo[d.DefUid],d)
end
end
S[7010]=function(a,b)
a.panel_lock:setVisible(false)
g.util:shader(a.panel,1,true)
if a.sprite then
g.util:shader(a.sprite.animation,1,true)
a.sprite:pause()
end
if a.effectBtn then
g.util:shader(a.effectBtn.motionArmature,1,true)
a.effectBtn:stop()
end
a:setRedPoint(false)
a.isOpen=false
a.Label_intro:setText(b)
end
S[7011]=function(a,b)
b:removeAllChildren()
local c=a.data.quality
local d=a.data.dress_id
local e=a.data.avatar_id or 0
local f=a.data.title_id or 0
a.headImage=HeadIcon:new()
local g={
utid=a.data.utid,
size=100,
quality=c,
fashionId=d,
frameId=e,
title_id=f,
}
a.headImage:setData(g)
b:addChild(a.headImage)
end
S[7012]=function(a,b)
b:removeAllChildren()
local c=a.data.quality
local d=a.data.dress_id
local e=a.data.avatar_id or 0
local f=a.data.title_id or 0
a.headImage=HeadIcon:new()
local g={
utid=a.data.utid,
size=60,
quality=c,
fashionId=d,
frameId=e,
title_id=f,
}
a.headImage:setData(g)
b:addChild(a.headImage)
end
S[7013]=function(a,b)
b:removeAllChildren()
local c={["type"]=2,["fontSize"]=22,["isStroke"]=false,["StrokeSize"]=1,["StrokeColor"]=ccc3(0,0,0)}
local d=a:getTitleStr()
local e,f=g.richTextUtil:hypertextToTable(d)
local h=g.richTextUtil:createRichTextFromTable(e,nil,c)
h:setAnchorPoint(CCPoint(0,0))
b:addChild(h)
end
S[7014]=function(a,b)
table.sort(b,function(a,b)
if a.linkType~=b.linkType then
return a.linkType<b.linkType
end
if a.isOpen==true and b.isOpen==false then
return true
elseif a.isOpen==false and b.isOpen==true then
return false
end
if a.hasCopyNum~=b.hasCopyNum then
return a.hasCopyNum>b.hasCopyNum
end
if a.id~=b.id then
return a.id<b.id
end
end
)
end
S[7015]=function(a,b)
if a._icon and not tolua.isnull(a._icon)then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
if type(b)=="table"then
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,false,g.priceTypeConst.TIPS_TYPE_CLICK,
false,true,false,g.soundConst.SOUND_CHAT_SEND_BTN)
end
a._icon:setAnchorPoint(CCPoint(0,0))
a.iconPnl:addChild(a._icon)
end
S[7016]=function(a,b,c)local d=a._proxy.baoWuMatrialMap[b]if d>1 then a._proxy.baoWuMatrialMap[b]=d-1 table.remove(a._proxy.baoWuMatrialIndex[b])else a._proxy.baoWuMatrialMap[b]=nil a._proxy.baoWuMatrialIndex[b]=nil end a:calculateMaterilCost()local e=c if e then a._matrial_temp[e]=nil a:setMaterialCloseVisible(e,false)end a:setAttr()end
S[7017]=function(a,b,c)
local d=b
if type(d)~="table"then return end
a.BattleField=d.BattleField
local e,f,h=d.SelfUserInfo,d.UserList,d.BuildList
local i=d.JoinGuildInfo
local j=(c and c.uid)or(g.mainData and g.mainData.userdata and g.mainData.userdata.uid)
a:_parseUserData(e,f,j)
a:_parseBuilderData(h)
a:_parseGuildInfo(i)
end
S[7018]=function(a,b,c,d,e)
a.dress_info[e]=1
g.mainData.userdata:addCopper(b["copper"])
g.spendManager:spendByInfo(a.fashion_reborn_use[1][1],a.fashion_reborn_use[1][2])
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)
if(e==g.mainData.userdata.attr_dress_id)then
g.mainData.userdata:setAttrDressId(e)
sendNotification(g.noteConst.NOTE_FASHION_STRENGTH_OK)
end
end
S[7019]=function(a,b,c,d,e,f)
f:removeAllChildrenWithCleanup(true)
local h=string.format("%s/%s/%s.json",RES_CONST.ARM_PATH,b,b)
local i=string.format("%s/%s/%s.atlas",RES_CONST.ARM_PATH,b,b)
local j=g.spineSpriteManager:_getSpineSprite(h,i,1)
f:addChild(j)
j:playAnimation(c,d)
j:addEventListener(g.spineEventConst.COMPLETE_EVENT,function()
if e then
e()
end
end)
end
S[7020]=function(a)
a._img_iconBg=a.contentPanel:getUIByName("Image_iconBg")
a._lb_name=a.contentPanel:getUIByName("Label_name")
a._lb_score=a.contentPanel:getUIByName("Label_reward1")
a._img_legion_head=a.contentPanel:getUIByName("Image_group")
a._lb_fighting=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a.contentPanel:getUIByName("Panel_fightnum"):addChild(a._lb_fighting)
g.util.addLabelStroke(a._lb_name)
g.util.addLabelStroke(a._lb_score)
end
S[7021]=function(a)
a.dress_data_list={}
table.insert(a.dress_data_list,a:createDressData(0))
for b,c in ipairs(a.heroInfo["record"]["heroStory_dress_id"])do
table.insert(a.dress_data_list,a:createDressData(c))
g.mainData.heroDressData.dress_new[c]=nil
end
for d=1,4 do
if(a.dress_data_list[d]==nil)then
a.dress_data_list[d]={}
end
end
a:setAllAttr()
end
S[7022]=function(a)
a.getIcon:setVisible(false)
a.Button_recieve:setVisible(true)
if a.reciveInfo==1 then
a.Button_recieve:setVisible(false)
a.Button_recharge:setVisible(false)
a.getIcon:setVisible(true)
elseif a.reciveInfo==0 then
a.Button_recieve:setTouchEnabled(true)
g.util:shader(a.Button_recieve,0,true)
a.Button_recharge:setVisible(false)
else
a.Button_recieve:setVisible(false)
a.Button_recharge:setVisible(true)
end
end
S[7023]=function(a)
a.image_xuanzhong:setVisible(false)
local b=a.data.curQuality
a.label_att_name:setText(SoulStoneConst.QUALITY_COLOR[b])
a.label_att_num:setText(string.format(lang("translate_3876"),a.data.hasNum))
local c=ccc3(SoulStoneConst.COLOR_TAB[b][1],SoulStoneConst.COLOR_TAB[b][2],SoulStoneConst.COLOR_TAB[b][3])
a.label_att_name:setColor(c)
a.label_att_num:setColor(c)
end
S[7024]=function(a)a.lay_bg=CCLayerColor:create(ccc4(0,0,0,255*.7),g.config.designSize.width+500,g.config.designSize.height+1500)a.lay_bg:setColor(ccc3(0,0,0))a.lay_bg:setPosition(ccp(-250,-500))a.lay_bg:setAnchorPoint(ccp(0,0))a._ui:addNode(a.lay_bg)a.lay_bg:setZOrder(3)end
S[7025]=function(a)
a.lay_bg=CCLayerColor:create(ccc4(0,0,0,255*0.6),g.config.designSize.width+500,g.config.designSize.height+1500)
a.lay_bg:setColor(ccc3(0,0,0))
a.lay_bg:setPosition(ccp(-100,-500))
a.lay_bg:setAnchorPoint(ccp(0,0))
a.img_bg:addNode(a.lay_bg)
a.lay_bg:setZOrder(3)
end
S[7026]=function(a)
a.lay_bg=CCLayerColor:create(ccc4(0,0,0,255*0.7),g.config.designSize.width+500,g.config.designSize.height+1500)
a.lay_bg:setColor(ccc3(0,0,0))
a.lay_bg:setPosition(ccp(-250,-500))
a.lay_bg:setAnchorPoint(ccp(0,0))
a._ui:addNode(a.lay_bg)
a.lay_bg:setZOrder(3)
end
S[7027]=function(a)
a.lay_bg=CCLayerColor:create(ccc4(0,0,0,60),g.config.designSize.width+500,g.config.designSize.height+1500)
a.lay_bg:setColor(ccc3(0,0,0))
a.lay_bg:setOpacity(0.6*255)
a.lay_bg:setPosition(ccp(-100,-500))
a.lay_bg:setAnchorPoint(ccp(0,0))
a._panel:addNode(a.lay_bg)
end
S[7028]=function(a)
a:removeNoter()
if a._leaderHeadIcon~=nil then
a._leaderHeadIcon:dispose()
a._leaderHeadIcon=nil
end
a._listViewLeaderHeadIcon:dispose()
a._listViewLeaderHeadIcon=nil
a._listViewLeaderReward:dispose()
a._listViewLeaderReward=nil
a._proxy:clearWidgetTable(a._listViewPassengerHeadIconTab)
a._listViewPassengerHeadIconTab=nil
a._proxy:clearWidgetTable(a._listViewPassengerRewardTab)
a._listViewPassengerRewardTab=nil
if a._rewardIcon then
a._rewardIcon:dispose()
a._rewardIcon=nil
end
super:dispose()
end
S[7029]=function(a)
g.assetManager:loadRes(wupinhuode_baoguang_1)
g.assetManager:loadRes(wupinhuode_wupindonghua_1)
g.assetManager:loadRes(xingyunbx_dakai_1)
g.assetManager:loadRes(xingyunbx_dakai_2)
g.assetManager:loadRes(redianchoujiangTX)
g.assetManager:loadRes(redianchoujiangTX_baiping)
g.assetManager:loadRes(hongjiangchouquTX_bomb)
g.assetManager:loadRes(hongjiangchouquTX_up_1)
g.assetManager:loadRes(hongjiangchouquTX_up_2)
g.assetManager:loadRes(hongjiangchouquTX_down)
g.assetManager:loadRes(hongjiangchouquTX_fire_up)
g.assetManager:loadRes(hongjiangchouquTX_fire_down)
super.loadRes(a)
end
S[7030]=function(a)
g.assetManager:removeRes(wupinhuode_baoguang_1)
g.assetManager:removeRes(wupinhuode_wupindonghua_1)
g.assetManager:removeRes(xingyunbx_dakai_1)
g.assetManager:removeRes(xingyunbx_dakai_2)
g.assetManager:removeRes(redianchoujiangTX)
g.assetManager:removeRes(redianchoujiangTX_baiping)
g.assetManager:removeRes(hongjiangchouquTX_bomb)
g.assetManager:removeRes(hongjiangchouquTX_up_1)
g.assetManager:removeRes(hongjiangchouquTX_up_2)
g.assetManager:removeRes(hongjiangchouquTX_down)
g.assetManager:removeRes(hongjiangchouquTX_fire_up)
g.assetManager:removeRes(hongjiangchouquTX_fire_down)
super.removeRes(a)
end
S[7031]=function(a)
local b=PAGE_INDEX[a._curIndex or 1]
for c,d in ipairs(PAGE_INDEX)do
local e=a._curIndex==c
for f,g in pairs(d)do
a[PANEL_NODE[g]]:setVisible(e)
a[IMAGE_NODE[g]]:setVisible(e)
end
end
if a._curIndex==1 then
a._label_others_0:setText(lang("ui_3639"))
elseif a._curIndex==2 then
a._label_others_0:setText(lang("translate_4261"))
end
end
S[7032]=function(a)
local b=a._dataMap[a.tabType][a.tabIndex]["self_data"]
if g.ranklistConst.REBEL_REWARD==a.tabIndex then
return b
end
if g.ranklistConst.BROCHURE_COPY_REWARD==a.tabIndex then
return b
end
if g.ranklistConst.FIEND_REWARD==a.tabIndex or g.ranklistConst.FIEND_SUM_REWARD==a.tabIndex then
return b
end
local c=a:_compoundRecordData(b)
c.level=b.level
if c.rank_num==nil then c.rank_num=0 end
return c
end
S[7033]=function(a)local b={}b.Button_use=function()a:useItem()end b.Button_add10=function(...)a:addTen()end b.Button_reduce10=function(...)a:reduceTen()end if a.panel and a.panel:getWidgetByName"Button_add50"then b.Button_add50=function(...)a:max()end end if a.panel and a.panel:getWidgetByName"Button_reduce50"then b.Button_reduce50=function(...)a:min()end end return b end
S[7034]=function(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_list_item")
a:addChild(a.panel)
a.headPnl=a.panel:getUIByName("Panel_icon")
a.lvLab=a.panel:getUIByName("Label_level")
a.nameLab=a.panel:getUIByName("Label_name")
a.fcLab=a.panel:getUIByName("Label_ZhanDouLiNum")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[7035]=function(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_heroFormation_godAnimalChooseItem")
a:addChild(a.panel)
a.iconBg=a.panel:getUIByName("Image_frame")
a.nameLab=a.panel:getUIByName("Label_name")
a.levelLab=a.panel:getUIByName("Label_level")
a.add=a.panel:getUIByName("Button_add")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[7036]=function(a,b)
table.sort(b,function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality<b.dbItem.quality
end
if a.progress_level~=b.progress_level then
return(a.progress_level or 0)<(b.progress_level or 0)
end
if a.reinforce_level~=b.reinforce_level then
return(a.reinforce_level or 0)<(b.reinforce_level or 0)
end
return a.templateId<b.templateId
end
)
end
S[7037]=function(a,b)if a.currentPosition==b then return end a:slotClear()a.currentPosition=b local c=g.mainData.heroFormationData.position[b]if c then a.heroInfo=g.mainData.herosData:getHeroInfo(c)local d=g.mainData.heroFormationData:getSpiritInfo(a.currentPosition)for e=1,SLOT_NUM do local f=d:getItem(e)if f then a:slotAddItem(e,f)end a:checkSlot(e)end end end
S[7038]=function(a,b)
if(b)then
a.ban_touch_all=b["ban_touch_all"]
if a.ban_touch_all then
a.ban_touch_hero=true
a.ban_touch_arm=true
a.ban_touch_spirit=true
a.ban_touch_brochure=true
else
a.ban_touch_hero=b["ban_touch_hero"]
a.ban_touch_arm=b["ban_touch_arm"]
a.ban_touch_spirit=b["ban_touch_spirit"]
a.ban_touch_brochure=b["ban_touch_brochure"]
end
else
a.ban_touch_hero=nil
a.ban_touch_arm=nil
a.ban_touch_spirit=nil
a.ban_touch_brochure=nil
end
a:dataReady(1)
end
S[7039]=function(a,b)
local c={}
local d=a._statisticalInfo["team"..b]
local e=d["allDamage"]
for f,g in ipairs(d["info"])do
table.insert(c,{damage=g["numOfDamage"],allDamage=e,htid=g["htid"],
head_pic=a:getDressPic(g["htid"],g["dress_id"],g["awake_rank"],g["awake_level"],b)})
end
a:sortData(c)
return c
end
S[7040]=function(a,b,c)
super.setData(a,b,c)
a:setAtkIsSelfData(b)
local d=g.databaseManager.superMapCityReader:getRowById(b.BuildId)
a.Label_didian1:setText(d.city_name)
a.Label_didian2:setText(d.city_name)
local e=b.BattleTime-g.timeUtil:getToday0AmTimeStamp(b.BattleTime)
a.Label_time1:setText(g.timeUtil:getTimeString(e))
a.Label_time2:setText(g.timeUtil:getTimeString(e))
end
S[7041]=function(a,b,c,d)
b.colorGoldGifts[c]=(b.colorGoldGifts[c]or 0)+1
local e=g.databaseManager.heroColorGoldGiftReader:getRowById(c)
b._colorGoldGiftPointUsed=b._colorGoldGiftPointUsed+e.cost[b.colorGoldGifts[c]]
b.heroAttrInfo:updateColorGoldGiftMap()
b.heroAttrInfo:setCalculateFlag()
b.heroAttrInfo:_calculateAttr()
g.mainData.heroFormationData:calculateAttrGiftAddAll()
sendNotification(g.noteConst.COLOR_GOLD_GIFT_CHANGE)
if d then
d()
end
end
S[7042]=function(a,b,c,d)
b.gildGoldGifts[c]=(b.gildGoldGifts[c]or 0)+1
local e=g.databaseManager.heroGildGoldGiftReader:getRowById(c)
b._gildGoldGiftPointUsed=b._gildGoldGiftPointUsed+e.cost[b.gildGoldGifts[c]]
b.heroAttrInfo:updateGildGoldGiftMap()
b.heroAttrInfo:setCalculateFlag()
b.heroAttrInfo:_calculateAttr()
g.mainData.heroFormationData:calculateAttrGiftAddAll()
sendNotification(g.noteConst.GILD_GOLD_GIFT_CHANGE)
if d then
d()
end
end
S[7043]=function(a,b,c,d)
b.trayGoldGifts[c]=(b.trayGoldGifts[c]or 0)+1
local e=g.databaseManager.heroTrayGoldGiftReader:getRowById(c)
b._trayGoldGiftPointUsed=b._trayGoldGiftPointUsed+e.cost[b.trayGoldGifts[c]]
b.heroAttrInfo:updateTrayGoldGiftMap()
b.heroAttrInfo:setCalculateFlag()
b.heroAttrInfo:_calculateAttr()
g.mainData.heroFormationData:calculateAttrGiftAddAll()
sendNotification(g.noteConst.TRAY_GOLD_GIFT_CHANGE)
if d then
d()
end
end
S[7044]=function(a)
a:_removeCityHead()
local b=g.databaseManager.superMapCityReader:getRowById(a.buildInfo.BuildId)
a.head=ImageView:create()
a.head:ignoreContentAdaptWithSize(false)
a.head:setAnchorPoint(CCPoint(0.5,0.5))
a.head:setSize(CCSizeMake(65,65))
local c=string.format("%sclanContend/%s.png",g.resPathConst.UiSource,b["cityHead"])
a.head:loadTexture(c)
a.Image_right:addChild(a.head)
end
S[7045]=function(a)
a:_removeHeadImage()
local b=a.data.utid
local c=a.data.quality
local d=a.data.dress_id
local e=a.data.avatar_id or 0
local f=a.data.title_id
a.headImage=HeadIcon:new()
local g={
utid=b,
size=90,
quality=c,
fashionId=d,
frameId=e,
title_id=f,
}
a.headImage:setData(g)
a.Panel_head:addChild(a.headImage)
end
S[7046]=function(a)
local b=a.tabButtons.currentBtn:getTag()
local c={}
if b==g.shopConst.BT_SHOP then
a._listViewAdapter:resetData(a.proxy:getShopItemsByType(g.shopConst.BT_SHOP))
elseif a.rewardFlag==true and b==g.shopConst.BT_REWARD then
a._listViewAdapterReward:resetData(a.proxy:getRewardData())
elseif b==g.shopConst.BT_WEEK then
a._listViewAdapter:resetData(a.proxy:getShopItemsByType(g.shopConst.BT_WEEK))
end
end
S[7047]=function(a)
local b=string.format("%shunshiSkill/%s.png",g.resPathConst.Icon,a.techDto.dbData["skill_icon"])
a.Image_skill_icon:loadTexture(b)
a.Label_skill_lv:setText(string.format("%s/%s",a.techDto.curLevel,a.techDto.dbData["skill_lvSkill"]))
a.Label_skill_name:setText(a.techDto.dbData.skill_name)
a.Label_des:setText(a.techDto.dbData.skill_des)
a:updateInfo()
a:updatePanel()
a:updateListView()
end
S[7048]=function(a)
local b={
g.mainData.herosData:checkHeroRefinery(),
g.mainData.bagData:checkArmRefineryPoint(),
g.mainData.bagData:checkAwakeRefineryPoint(),
g.mainData.bagData:checkPetRefineryPoint(),
g.mainData.bagData:checkGodRefineryPoint(),
g.mainData.bagData:checkGodAnimalRefineryPoint(),
g.mainData.bagData:checkBrochureRefineryPoint(),
g.mainData.bagData:checkTreasureComposePoint()
}
for c,d in ipairs(b)do
if d then
return true
end
end
return false
end
S[7049]=function(a)
local b={}
local c={}
for d=1,2 do
local e=a.proxy:getTaskListByTargetType(d)
for f,h in pairs(e)do
local i=a.proxy:getTaskDataByTaskId(h["id"])
if h["num"]<=i[1]and i[2]==0 then
table.insert(b,h["id"])
c=g.util:mergeTable(c,h["task_reward_item"])
end
end
end
return b,c
end
S[7050]=function(a,b)
super.ctor(a,b)
a:loadRes()
a.proxy=SuperMapMapProxy:ins()
a.mapSize=b.mapSize
a.mapInstance=b.mapInstance
a.curFreeReviveNum=nil
a.boundSize=a.proxy:getMapBoundSize()
a.scaFactor=a.proxy:getSmallMapScaFactor()
a.sx,a.sy=a:getPosition()
a:initLayout()
a:initView()
a:initData()
a:refreshItem()
a:addNoter()
end
S[7051]=function(a,b)
if a._chosenId then
local c=a._listViewAdapter._datas[a._chosenId]
c.id=b.index
if a._listViewAdapter:getCellByIndex(a._chosenId)then
a._listViewAdapter:getCellByIndex(a._chosenId):setChosen(false)
end
end
a._chosenId=b.index
local d=a._listViewAdapter._datas[b.index]
d.id=b.index
a._listViewAdapter:getCellByIndex(b.index):setChosen(true)
a:updateListViewBelow()
end
S[7052]=function(a,b)
if a.activityPanels[b]then
a.curItem=a.activityPanels[b]
a.curItem:setVisible(true)
if a.curItem.resetItem then
a.curItem:resetItem()
end
else
local c=a.proxy:getCurItemByKey(b)
if not c then
g.alertSuspend:showAlert(lang("openfunc_1"))
return
end
a.curItem=c:new(b)
a.pl_show:addChild(a.curItem)
a.activityPanels[b]=a.curItem
end
end
S[7053]=function(a,b)
local c,d,e=b:getReinforceExp()
if(c>=b:getReinforceMax())then
return false,"level_limit"
end
local f=e-d
local h=0
for i=1,4 do
local j=a.expItemList[i]
local k=g.mainData.bagData:getNumByTempId(j)
local l=ItemFactory:getRecord(j)
h=h+l["enhance_provide_exp"]*k
end
if(f>h)then
return false,"item_limit"
end
return true
end
S[7054]=function(a,b)
local c=a
local d=b
local e=tonumber(c["init_quality"])
local f=tonumber(d["init_quality"])
local g=tonumber(c["init_star"])
local h=tonumber(d["init_star"])
if e>f then
return true
elseif e<f then
return false
else
if g>h then
return true
elseif g<h then
return false
else
if tonumber(a.id)<tonumber(b.id)then
return true
else
return false
end
end
end
end
S[7055]=function(a,b)
local c=((b)and{1}or{0})[1]
a.Panel_small_map:setScaleY(c)
if b then
local d=a.Panel_small_map:getContentSize()
a.Image_zhankuang:setPositionY(a.zky1-d.height-10)
a.Panel_info:setPositionY(a.zky1-d.height-10)
else
a.Image_zhankuang:setPosition(ccp(a.zkx1,a.zky1))
a.Panel_info:setPositionY(a.zky1)
end
end
S[7056]=function(a,b,c)
a.index=c
a.data=b
local d={}
for e,f in pairs(a.data.itemData)do
f.layerNum=a.data.layerNum
f.itemIndex=e
f.chooseHandle=function(b)
a._listViewAdapter:resetData(a.data.itemData)
end
end
a._label_floor:setText(lang("ui_71")..a.data.layerNum..lang("ranklist_tower_cell"))
a._listViewAdapter:resetData(a.data.itemData)
end
S[7057]=function(a,b,c)
super.setData(a,b,c)
if a._icon==nil then
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a._icon:setPosition(ccp(-40,-40))
a.itemPnl:addChild(a._icon)
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:setData(b)
end
a:setState(1)
end
S[7058]=function(a,b,c)
if"applyCountLimit"==b then
g.tipsManager:showTextTips(lang("legion_the_apply_limit"))
return
elseif"joincd"==b then
local d=g.mainData.legionCrossServerData:getGuildJoinCD()
local e=g.timeManager:getServerTime()
local f=d-e
local h=math.ceil(f/3600)
g.tipsManager:showTextTips(string.format(lang("legion_quit_cdtime_tips"),h))
return
elseif"ok"==b then
a._data["isApplied"]=true
a:setSelected()
end
end
S[7059]=function(a,b,c)
local d=Label:create()
d:setFontSize(20)
d:setAnchorPoint(CCPoint(0.5,0))
d:setPosition(ccp(40,-18))
g.util.addLabelStrokeHex(d,"000000")
b:addChild(d)
local e,f,h=g.qualityColourConst.getColourByQualityId(c["dbItem"]["quality"])
d:setColor(ccc3(e,f,h))
d:setText(c["dbItem"]["name"])
end
S[7060]=function(a,b,c,d,e,f)
if next(b)then
local h=e.dbItem.greatSeal_renascence_cost[1][1]
local i=e.dbItem.greatSeal_renascence_cost[1][3]
g.spendManager:spendByInfo(h,i)
g.rewardManager:addRewardsByFixTb(f,false)
e:reborn()
if e.formationPos and e.formationPos>0 then
g.mainData.greatSealData:setCalculateFlag()
end
FormationTipUtil:showFcTip()
if d then d()end
end
end
S[7061]=function(a)
a.image_xuanzhong:setVisible(false)
local b=g.databaseManager.affixReader:getAffixNameById(a.data.dbData.affix_id)
a.label_att_name:setText(b)
local c=a.data.dbData["value_"..a.data.quality]
a.label_att_num:setText(c[1].."-"..c[2])
if a.data.dbData.per then
a.label_att_num:setText(c[1]/100 .."% - "..c[2]/100 .."%")
end
end
S[7062]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_city")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.Label_cityName=a.panel:getUIByName("Label_cityName")
a.Label_info=a.panel:getUIByName("Label_info")
a.ProgressBar_xue=a.panel:getUIByName("ProgressBar_xue")
a.Label_xue=a.panel:getUIByName("Label_xue")
a.Image_xuebg=a.panel:getUIByName("Image_xuebg")
a.Label_cityInfo=a.panel:getUIByName("Label_cityInfo")
end
S[7063]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_task_cell")
a:addChild(a.panel)
a.Button_battle=a.panel:getUIByName("Button_battle")
a.Label_geren_name=a.panel:getUIByName("Label_geren_name")
a.Label_zhanli=a.panel:getUIByName("Label_zhanli")
a.ListView_reward=a.panel:getUIByName("ListView_reward")
a.Image_received=a.panel:getUIByName("Image_received")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[7064]=function(a)
a.panel=g.baseJsonUI:new("UI_ploy_book")
a:addWidget(a.panel)
a.listview=a.panel:getUIByName("ListView_pet")
a.buttonAll=a.panel:getUIByName("Button_all")
a.buttonZi=a.panel:getUIByName("Button_zi")
a.buttonCheng=a.panel:getUIByName("Button_cheng")
a.buttonHong=a.panel:getUIByName("Button_hong")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[7065]=function(a)
a.panel_lock:setVisible(false)
g.util:shader(a.panel,0,true)
if a.sprite then
g.util:shader(a.sprite.animation,0,true)
a.sprite:resume()
end
if a.effectBtn then
g.util:shader(a.effectBtn.motionArmature,0,true)
a.effectBtn:play()
end
a.isOpen=true
local b=a.proxy:getRedPointTips(a.function_id)
a:setRedPoint(b)
end
S[7066]=function(a)removeNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_FILTER,a)removeNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_STARTFREIGHT_REFRESH,a)removeNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_ROB_SUCCESS,a)removeNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM,a)removeNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_NO_ROB_TIME,a)removeNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_SUCCESS,a)removeNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_REFRESH_MYCART,a)removeNotification(g.noteConst.NOTE_GAME_SPEED_CHANGE,a)g.mainData.legionCrossFreightData:unbindSetter("_cardDailyReward",a)g.mainData.legionCrossFreightData:unbindSetter("_cardEndTime",a)end
S[7067]=function(a)
if a.proxy.rankTabIndex==1 then
a.enterProxy:openMapLegionInfo(a.data)
elseif a.proxy.rankTabIndex==2 then
a.userData=g.mainData.superMapMapData.userData
a.userSelfInfo=a.userData:getSelfInfo()
local b=a.proxy:getFriendMoreData(a.contentIndex)
if a.userSelfInfo.BaseUserInfo.Uid==b.cg_uid then
return
end
g.moduleManager.open(g.panelNameConst.superMapRanklistInfoPanel,b)
else
a.enterProxy:openMapLegionInfo(a.data)
end
end
S[7068]=function(a)
local b=a._headImg:getSize()
local c=GuideFrameHandUI:new()
c:setPosition(ccp(-70,b.height/2))
c:setRadius(b.width,b.height)
local d=g.databaseManager.pictureOffsetReader:getPictureInfoById(a._dto.icon)
local e=d.scaleX
local f=d.scaleY
c:setScaleX(1/e)
c:setScaleY(1/f)
a._headImg:addChild(c)
a._linkGuideHand=c
end
S[7069]=function(a)
local b=proxy:getChapterStarNum(a._data.chapterDto.id)
local c=a._data.chapterDto:getScoreByBoxIndex(a._data.boxIndex)
if c>b then
g.alertSuspend:showAlert(string.format(lang("shen_55"),c))
return
end
local d=function()
if a._data.cb then a._data.cb()end
a:close()
end
proxy:getChapterStarReward(a._data.chapterDto.id,a._data.boxIndex,d)
end
S[7070]=function(a)
local b=1
if(#a.record["attribute_init_fightNum_times"]>0)then
b=0
local c=math.floor(a.fight_force/10000)
for d=#a.record["attribute_init_fightNum_times"],1,-1 do
local e=a.record["attribute_init_fightNum_times"][d]
if c>e[1]then
local f=c-e[1]
b=b+e[2]/10000*f
c=e[1]
end
end
end
a.attr_init_times=b
end
S[7071]=function(a)
local b={}
for c,d in ipairs(a:getAwake())do
if d.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_RED then
if d.progress_level>g.databaseManager.currentConfigReader:getConfig()["redJewel_progress_lv_init"]
or d.star_level>0 then
table.insert(b,d)
end
else
if d.progress_level>0 and d.dbItem.quality>g.itemQualityConst.ITEN_QUALITY_BLUE then
table.insert(b,d)
end
end
end
a:sortAwakeItemHeighten(b)
return b
end
S[7072]=function(a)
local b={}
for c,d in pairs(a)do
local e=d[2]
local f=d[3]
local h=true
for i,j in pairs(b)do
local k=j[2]
local l=j[3]
if e==k then
h=false
b[i][3]=l+f
end
end
if h then
b[#b+1]={g.priceTypeConst.ITEM,e,f}
end
end
return b
end
S[7073]=function(a,b)local c=adapterMap[b]if a.uiAdapter then a.uiAdapter.panel:setVisible(false)end if b==PAGE_INFO and(a.queue~=nil)then a.panel:getUIByName"Button_change1":setVisible(true)a.panel:getUIByName"Button_change2":setVisible(true)else a.panel:getUIByName"Button_change1":setVisible(false)a.panel:getUIByName"Button_change2":setVisible(false)end a.currentAdapterClass=c a.currentAdapterPage=b a.uiAdapter=a:getUIAdapter(b)end
S[7074]=function(a,b)
local c=b.data
local d=a.userData.userSelfInfo
if c.GuildId==d.BaseUserInfo.GuildId then
local e=a.builderData:getCityHomeInfoByGuildId(d.BaseUserInfo.GuildId)
if e.BuildId==c.BuildId then
local f=e:getDb()
local g=f.build_blood
local h=c.BuildHP
if(g-h)==1 or(g-h)%2==0 then
if a.isWarnEnd then
a:testSpine()
end
end
end
end
end
S[7075]=function(a)
a.panel=g.baseJsonUI:new("UI_mythicalAnimal_skillPreviewItem")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.defaultHeight=a.panel:getSize().height
a.nameLab=a.panel:getUIByName("Label_name")
a.desLab=a.panel:getUIByName("Label_des")
a.unlockLab=a.panel:getUIByName("Label_unlock")
a.skillImg=a.panel:getUIByName("Image_skill")
a.skillBgImg=a.panel:getUIByName("Image_skillBg")
end
S[7076]=function(a)
a:removeTime()
a.Label_other_left:setText(lang("translate_3630"))
a.BaseMarch=a.userSelfInfo.BaseUserWarInfo.BaseMarch
local b=g.databaseManager.superMapCityReader:getRowById(a.BaseMarch.CurrentBuildId)
a.Label_other_right:setText(b.city_name)
a.clickFun=function()
local b=a.proxy:getMapStartPos()
sendNotification(g.superMapConst.CC_SET_LOCALIZATION,{coor=b})
end
local c=ccc3(0xff,0xf8,0xd0)
a.Label_other_left:setColor(c)
end
S[7077]=function(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_Bag_GodarmCell")
a.panel_attr=a.panel:getUIByName("Panel_attribute")
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_owner=a.panel:getUIByName("Label_tips")
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
S[7078]=function(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_privateTreasure_cell")
a.panel_attr=a.panel:getUIByName("Panel_attribute")
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_owner=a.panel:getUIByName("Label_tips")
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
S[7079]=function(a)if a.item:isCanProgressUp(true)==false then return end local b={}for c,d in ipairs(a.item.attrMapShow)do b[d[1]]=d[2]end local e=function()a:updateValue()a.greatSealPanel:updateGreatSealAdvanceView()g.moduleManager.open(g.panelNameConst.greatSealAdvanceOkPanel,{item=a.item,attr_before=b})end a.proxy:progressGreatSeal(a.item,e,a.cost_copper)end
S[7080]=function(a)
if not a._cur_fight_num then
return
end
local b=a._proxy:getAttackInfoByFightNum(a._cur_fight_num)
if b then
a._attack_info=b
local c,d=a:getCurAttackUid()
a._my_user_info=a._proxy:getUserInfoByUid(c)
a._enemy_user_info=a._proxy:getUserInfoByUid(d,true)
a:updateNewFightInfo()
else
local e=a._proxy:getMaxFightNum()
if e then
if a._cur_fight_num>=e then
a:showFightEndPanel()
end
else
a:showFightEndPanel()
end
end
end
S[7081]=function(a)
if(a.proxy:isHeroCanProgress(a.heroInfo,true)==false)then
return
end
local b=a.progress_record["progress_copper_cost"]
local c,d=a.progress_record["progress_item_cost"][1][1],a.progress_record["progress_item_cost"][1][2]
a.proxy:sendEvolveRequest(a.heroInfo,a.progress_record["progress_new_hero_id"],b,
function()a:updateValue()a.heroDetailPanel:onProgressOk()end,function()a:showProgressOk()end)
end
S[7082]=function(a)
local b=a._dataMap[a.tabType][a.tabIndex]
if g.ranklistConst.REBEL_REWARD==a.tabIndex then
return b
end
if g.ranklistConst.BROCHURE_COPY_REWARD==a.tabIndex then
return b
end
if g.ranklistConst.FIEND_REWARD==a.tabIndex or g.ranklistConst.FIEND_SUM_REWARD==a.tabIndex then
return b
end
local c={}
for d,e in ipairs(b)do
local f=a:_compoundRecordData(e)
table.insert(c,d,f)
end
return c
end
S[7083]=function(a)
local b=a.heroInfo:getMotionId()
g.assetManager:loadRoleRes(b)
local c={type=g.modelConst.MT_NPC,motion_id=b,npcData={},is_scale=a.heroInfo["record"]["is_scale"]}
a.armature=g.actionDisplayManager:creatActionSprite(c)
a.armature:setPosition(ccp(0,0))
a.armature:setPosition(ccp(50,20))
a.armature:setScale(1.15)
a:addNode(a.armature)
end
S[7084]=function(a)
local b=g.databaseManager.armColorGoldGiftReader:getRowById(a.gift)
local c=b.max_time
if not c then
a.labelLimit:setVisible(false)
a.labelLimitNum:setVisible(false)
return
end
local d=a.proxy:getFormationColorGoldGiftNum(a.gift)
a.labelLimitNum:setText(d.."/"..c)
if d>c then
a.labelLimitNum:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimitNum:setColor(ccc3(0x2f,0xf1,0x35))
end
end
S[7085]=function(a)
local b=g.databaseManager.awakeColorGoldGiftReader:getRowById(a.gift)
local c=b.max_time
if not c then
a.labelLimit:setVisible(false)
a.labelLimitNum:setVisible(false)
return
end
local d=a.proxy:getFormationAwakeColorGoldGiftNum(a.gift)
a.labelLimitNum:setText(d.."/"..c)
if d>c then
a.labelLimitNum:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimitNum:setColor(ccc3(0x2f,0xf1,0x35))
end
end
S[7086]=function(a)
local b=g.databaseManager.heroColorGoldGiftReader:getRowById(a.gift)
local c=b.max_time
if not c then
a.labelLimit:setVisible(false)
a.labelLimitNum:setVisible(false)
return
end
local d=a.proxy:getFormationColorGoldGiftNum(a.gift)
a.labelLimitNum:setText(d.."/"..c)
if d>c then
a.labelLimitNum:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimitNum:setColor(ccc3(0x2f,0xf1,0x35))
end
end
S[7087]=function(a)
local b=g.databaseManager.treasureColorGoldGiftReader:getRowById(a.gift)
local c=b.max_time
if not c then
a.labelLimit:setVisible(false)
a.labelLimitNum:setVisible(false)
return
end
local d=a.proxy:getFormationTreasureColorGoldGiftNum(a.gift)
a.labelLimitNum:setText(d.."/"..c)
if d>c then
a.labelLimitNum:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimitNum:setColor(ccc3(0x2f,0xf1,0x35))
end
end
S[7088]=function(a,b)a.jsonUI=b local c=a.jsonUI:getUIByName"ListView_left"local d=a.jsonUI:getUIByName"ListView_right"for e=1,SLOT_NUM do local f=string.format("spiritSlot%s",e)local g=a.HeroSpiritSlot:new()g:setIndex(e)a[f]=g if e%2==0 then d:pushBackCustomItem(g.view)else c:pushBackCustomItem(g.view)end g.onTouchSlotCallback=function()a:onTouchSlot(e)end end end
S[7089]=function(a,b)if b then AudioEngine.playEffectByID(g.soundConst.SOUND_HERO_LV_UP)for c,d in pairs(b)do if d and not tolua.isnull(d)then local e=CCArmature:create"baowujinglian_ui_1"e:setPosition(ccp(35,40))d:addNode(e,3)local f=e:getAnimation()f:playWithIndex(0)f:setMovementEventCallFunc(function(a,b,c)if 1==b then e:removeFromParentAndCleanup(true)end end)end end end end
S[7090]=function(a,b)
local c,d=b.BuildId,b.GuildId
local e,f=a.userData:getAttackerAndDefanceQuene(c,d)
local g,h={},{}
for i,j in pairs(e)do
local k={buildInfo=b,user=j}
table.insert(g,k)
end
for l,m in pairs(f)do
local n={buildInfo=b,user=m}
table.insert(h,n)
end
return g,h
end
S[7091]=function(a,b)
local c={}
if b.link then
for d,e in ipairs(b.link)do
local f=LinkDto:new({linkType=g.linkGuideConst.LINK_TYPE1,id=e})
table.insert(c,f)
end
end
if b.hero_pill_link then
for h,i in ipairs(b.hero_pill_link)do
local j=LinkDto:new({linkType=g.linkGuideConst.LINK_TYPE4,id=i})
table.insert(c,j)
end
end
return c
end
S[7092]=function(a,b,c)
local d=a:getNetData()
local e=a:getDbData()
local f=a._curDay%#e:getAllIds()
local g=e:getRowById(f+1)
local h=d["level"]
local i=d[tostring(b)]
if i then
if i["max_num"]>i["now_num"]and i["max_num"]<=c then
return false
elseif i["max_num"]>=c and i["now_num"]==c then
return true
end
end
return nil
end
S[7093]=function(a,b,c)
local d={}
local e=g.mainData.heroFormationData:getBrochureInfo(b)
local f=e:getItem(c)
for h,i in pairs(g.mainData.bagData.bagBrochureMap)do
if(i["dbItem"]["if_exp"]~=1)then
table.insert(d,i)
end
end
if(f==nil)then
return#d>0
else
if(#d>0)then
return a:_compareOldBrochureWithNewBrochures(f,d)
else
return false
end
end
end
S[7094]=function(a,b,c)
local d={}
local e=g.mainData.heroFormationData:getSoulJadeInfo(b)
local f=e:getItem(c)
for h,i in pairs(g.mainData.bagData.bagSoulJadeMap)do
if(i["dbItem"]["if_exp"]~=1)then
table.insert(d,i)
end
end
if(f==nil)then
return#d>0
else
if(#d>0)then
return a:_compareOldSoulJadeWithNewBrochures(f,d)
else
return false
end
end
end
S[7095]=function(a,b,c)
local d={}
local e=g.mainData.heroFormationData:getSoulStoneInfo(b)
local f=e:getItem(c)
for h,i in pairs(g.mainData.bagData.bagSoulStoneMap)do
if(i["dbItem"]["if_exp"]~=1)then
table.insert(d,i)
end
end
if(f==nil)then
return#d>0
else
if(#d>0)then
return a:_compareOldSoulStoneWithNewBrochures(f,d)
else
return false
end
end
end
S[7096]=function(a,b,c,d)local e=360+180+(c-a.currentIndex+10)%10*36 local f=CCArray:create()f:addObject(CCEaseIn:create(CCRotateBy:create(d,360),2))f:addObject(CCRotateBy:create(d/2,e))f:addObject(CCEaseBackOut:create(CCRotateBy:create(d,180)))f:addObject(CCCallFunc:create(b))return CCSequence:create(f)end
S[7097]=function(a,b,c,d,e)a.pvpData={myInfo={name=g.mainData.userdata.uname,quality=g.mainData.herosData:getMajorHeroInfo():getQuality(),fc=g.mainData.heroFormationData:getFc(),htid=g.mainData.userdata.utid},oppoInfo={name=b.va_team.name,quality=b.va_team.quality,fc=b.va_team.fight_force}}if e then e(b,c,d)end end
S[7098]=function(a,b,c,d,e,f)
d.route=e
local h=d.dbItem.equip_transfer_cost[1]
g.spendManager:spendByInfo(h[1],h[2])
d:_init()
d:_calculateAttr()
if(d.formationPos)then
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
end
g.alertSuspend:showAlert(lang("translate_2835"))
sendNotification(g.noteConst.ARM_TO_GOLD_OK,d)
sendNotification(g.noteConst.ARM_ATTR_CHANGE)
if f then
f()
end
end
S[7099]=function(a,b,c,d,e,f)
d.route=e
local h=d.dbItem.item_transfer_cost[1]
g.spendManager:spendByInfo(h[1],h[2])
d:_init()
d:_calculateAttr()
if(d.formationPos)then
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
end
g.alertSuspend:showAlert(lang("translate_2835"))
sendNotification(g.noteConst.ARM_TO_GOLD_OK,d)
sendNotification(g.noteConst.ARM_ATTR_CHANGE)
if f then
f()
end
end
S[7100]=function(a,b,c,d,e,f)
d.route=e
local h=d.dbItem.item_transfer_cost[1]
g.spendManager:spendByInfo(h[1],h[2])
d:_init()
d:_calculateAttr()
if(d.formationPos)then
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
end
g.alertSuspend:showAlert(lang("translate_2835"))
sendNotification(g.noteConst.PET_TO_GOLD_OK,d)
sendNotification(g.noteConst.ARM_ATTR_CHANGE)
if f then
f()
end
end
S[7101]=function(a)a.image_level_redpoint:setVisible(false)a.image_jinjie_redpoint:setVisible(false)a.image_list_redpoint:setVisible(false)for b,c in ipairs(g.mainData.greatSealData:getGreatSeals())do if c:checkRedPoint()then a.image_list_redpoint:setVisible(true)break end end if not a.item.isActivate then return end local d=a.item:isGreatSealCanLevelUpStatus()a.image_level_redpoint:setVisible(d)local e=a.item:isCanProgressUp()a.image_jinjie_redpoint:setVisible(e)end
S[7102]=function(a)
if a:checkShowRefreshTime()then
if a:autoRefreshShow()then
a:_initRefreshTime()
a.lb_time:setVisible(true)
a.lb_note:setVisible(true)
else
a.lb_time:setVisible(false)
a.lb_note:setVisible(false)
end
else
a.lb_time:setVisible(false)
a.lb_note:setVisible(false)
end
if a:refreshByDataBase()then
a:_initRefreshMoney()
a.panel_refresh:setVisible(true)
else
a.panel_refresh:setVisible(false)
end
a:_initRefreshButton()
end
S[7103]=function(a)
local b={}
b["Button_upgrade"]=function()
if a.ispreview then
g.alertSuspend:showAlert(lang("translate_3125"))
return
end
local b,c=a.proxy:isArmCanAddGift(a.arm,a.gift)
if b then
a.proxy:armAddGift(a.arm,a.gift,function()
FormationTipUtil:showFcTip()
a:updateUI()
if a.cb then
a.cb()
end
end)
else
g.alertSuspend:showAlert(c)
end
end
return b
end
S[7104]=function(a)
local b={}
b["Button_upgrade"]=function()
if a.ispreview then
g.alertSuspend:showAlert(lang("translate_3125"))
return
end
local b,c=a.proxy:isAwakeCanAddGift(a.arm,a.gift)
if b then
a.proxy:awakeAddGift(a.arm,a.gift,function()
FormationTipUtil:showFcTip()
a:updateUI()
if a.cb then
a.cb()
end
end)
else
g.alertSuspend:showAlert(c)
end
end
return b
end
S[7105]=function(a)
local b={}
b["Button_upgrade"]=function()
if a.ispreview then
g.alertSuspend:showAlert(lang("translate_3125"))
return
end
local b,c=a.proxy:isCanAddColorGoldGift(a.heroInfo,a.gift)
if b then
a.proxy:addColorGoldGift(a.heroInfo,a.gift,function()
FormationTipUtil:showFcTip()
a:updateUI()
if a.cb then
a.cb()
end
end)
else
g.alertSuspend:showAlert(c)
end
end
return b
end
S[7106]=function(a)
local b={}
b["Button_upgrade"]=function()
if a.ispreview then
g.alertSuspend:showAlert(lang("translate_3125"))
return
end
local b,c=a.proxy:isPetCanAddGift(a.arm,a.gift)
if b then
a.proxy:petAddGift(a.arm,a.gift,function()
FormationTipUtil:showFcTip()
a:updateUI()
if a.cb then
a.cb()
end
end)
else
g.alertSuspend:showAlert(c)
end
end
return b
end
S[7107]=function(a)
local b={}
b["Button_upgrade"]=function()
if a.ispreview then
g.alertSuspend:showAlert(lang("translate_3125"))
return
end
local b,c=a.proxy:isTreasureCanAddGift(a.arm,a.gift)
if b then
a.proxy:treasureAddGift(a.arm,a.gift,function()
FormationTipUtil:showFcTip()
a:updateUI()
if a.cb then
a.cb()
end
end)
else
g.alertSuspend:showAlert(c)
end
end
return b
end
S[7108]=function(a,b)
if a.current and a.current==b then return end
a.current=b
for c,d in pairs(a.spriteMap)do
if c~=b then
d:setVisible(false)
end
end
if not a.spriteMap[b]then
local e=a.spriteClasses[b]:new(a.item)
a.spriteMap[b]=e
a.panel:addChild(e)
e:setPosition(a.pos)
end
a.spriteMap[b]:setVisible(true)
end
S[7109]=function(a,b)
if not a.godAnimalData or not next(a.godAnimalData)then
return
end
local c=a:getProtectionUnionMap()
if c[b]then
return true
end
local d=a:getProtection()
local e=false
for f,g in pairs(d)do
e=true
break
end
if not e then
return
end
for h,i in pairs(a.godAnimalData)do
if i.unionInfo then
local j=i.unionInfo.union_map
if j[b]then
return true
end
end
end
return false
end
S[7110]=function(a,b,c)
if b==1 then
if c<=4 then
teamBattleCSProxy:getPromotionReport(1,4*(a.tabIndex-1)+c)
elseif c<=6 then
teamBattleCSProxy:getPromotionReport(2,2*(a.tabIndex-1)+c-4)
else
teamBattleCSProxy:getPromotionReport(3,1*(a.tabIndex-1)+c-6)
end
else
if c<=2 then
teamBattleCSProxy:getPromotionReport(4,c)
else
teamBattleCSProxy:getPromotionReport(5,c-2)
end
end
end
S[7111]=function(a,b,c)
local d=b
if not d or string.len(d)<=0 then
if c then
g.alertSuspend:showAlert(lang("legion_passwrod_input_empty"))
end
return
end
if string.len(d)~=LegionCrossServerConst.LEGION_CROSS_SERVER_PASSWORD_LENGTH then
if c then
g.alertSuspend:showAlert(lang("legion_password_length_tip"))
end
return
end
if d=="000000"or(tonumber(d)and tonumber(d)>0)then
return true
else
if c then
g.alertSuspend:showAlert(lang("legion_password_length_tip"))
end
return
end
end
S[7112]=function(a,b,c,d)if a.relationTipsTab[b.rs]then a.relationTipsTab[b.rs]()end local e if b.fUserInfo then e=b.fUserInfo[1]else return end if g.mainData.friendData:checkFriendByUid(e.uid)then g.mainData.friendData:removeFriend(e)end if not g.mainData.friendData:checkBlackListByUid(e.uid)then g.mainData.friendData:addBlackPlayer(e)sendNotification(g.noteConst.FRIEND_ADD_FRIEND_TO_BLACK,d)end end
S[7113]=function(a,b,c,d)
local e
local f
if b then
f=SIZE[CELL_SIZE_HEAD_LEADER]
e=a._listViewLeaderHeadIcon:getCellByCellTypeFromPool("LeaderHeadIcon")
if e~=nil then
return e
end
e=HeadIconCell:new(CELL_SIZE_HEAD_LEADER)
e:setCellType("LeaderHeadIcon")
else
f=SIZE[CELL_SIZE_HEAD_PASSENGER]
e=a._listViewPassengerHeadIconTab[c]:getCellByCellTypeFromPool("PassengerHeadIcon")
if e~=nil then
return e
end
e=HeadIconCell:new(CELL_SIZE_HEAD_PASSENGER,f/2+5,f/2)
e:setCellType("PassengerHeadIcon")
end
return e
end
S[7114]=function(a)
a.dataTb=a.data[tostring(a._curGrade)]
if not a._heroItem then
local b=WorldChampionEndHeroItem:new()
a.Panel_champion:addChild(b)
a._heroItem=b
end
if a.dataTb~=nil then
a.Label_praise_number:setText(a.dataTb["praised_num"])
a.dto=WorldChampionHeroDto:new()
a.dto:setDataForRank(a.dataTb)
else
a.Label_praise_number:setText("")
a.dto=nil
end
a._heroItem:setData(a.dto)
end
S[7115]=function(a)super.ctor(a)a._item=g.baseJsonUI:new"UI_cuplicate_saoDangItem"a:addChild(a._item)a._timesLbl=a._item:getUIByName"Label_saoDangItemCiShu"a._expNumLbl=a._item:getUIByName"Label_saoDangItemExpValue"a._copperNumLbl=a._item:getUIByName"Label_saoDangItemGold"a._noDropLbl=a._item:getUIByName"Label_noItem"a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._item:getUIByName"ListView_saoDangItemItem",DropItemCell_sweep,80,20)a._copperNumLbl:setText"0"a._noDropLbl:setText(lang"shen_62")end
S[7116]=function(a)if a.currentData.isActivate then a.bigIcon:isActivate()a.panel_progress:setVisible(false)a.panel_upgrade:setVisible(true)else a.bigIcon:isNotActivate()a.panel_progress:setVisible(true)a.panel_upgrade:setVisible(false)local b=a:setBarStatus(a.currentData.dbItem)if b>=1 then a.bt_get:setVisible(false)a.bt_awake:setVisible(true)else a.bt_get:setVisible(true)a.bt_awake:setVisible(false)end end end
S[7117]=function(a)
if not a.armBg then
return
end
a.armBg:setPosition(ccp(0,0))
a.armBg:stopAllActions()
local b=1
local c=10
local d=CCMoveBy:create(b,ccp(0,c))
local e=CCMoveBy:create(b,ccp(0,-c))
local f=CCArray:create()
f:addObject(d)
f:addObject(e)
a.armBg:runAction(CCRepeatForever:create(CCSequence:create(f)))
end
S[7118]=function(a)
if not a:checkIsCanReborn()then
return
end
local b=a.userData.userSelfInfo
local c=g.databaseManager.clanContendReader:getRowById(1)
local d=c["free_life"]-b.FreeReviveNum
local e=lang("translate_3603")
if d<=0 then
e=lang("translate_3604")
end
g.alertManager:showAlert(
e,
function(...)
if a:checkIsCanReborn()then
a:sendReborn()
end
end,
lang("friend_18"),
nil,
lang("ui_2568"),
lang("friend_20"),
true
)
end
S[7119]=function(a)
local b=a.dbItem.fight_tips_type
if b==1 then
return a.dbItem.reward_word
elseif b==2 then
local c=math.floor(a.dbItem.data_1/10000*100)
return string.format(a.dbItem.reward_word,string.format("%d%%",c))
elseif b==3 or b==4 then
local d=a.dbItem.data_2
return string.format(a.dbItem.reward_word,tostring(d))
end
return string.format(lang("translate_1821"),b)
end
S[7120]=function(a)
local b=a.tabButtons.currentBtn:getTag()
if b==BagConsts.BUTTONAWAKE then
local c=a.proxy:getCurrentGridNumByBagType(BagConsts.BAG[b])
local d=a.proxy:getGridMaxNum(BagConsts.BAG[b])
a.lb_limit_has:setText(c)
a.lb_limit_max:setText("/"..d)
if c<d then
a.lb_limit_has:setColor(ccc3(0x42,0xcd,0x46))
else
a.lb_limit_has:setColor(ccc3(0xdc,0x37,0x37))
end
end
end
S[7121]=function(a)
local b=a.tabButtons.currentBtn:getTag()
if b==BagConsts.BUTTONEQUIP then
local c=a.proxy:getCurrentGridNumByBagType(BagConsts.BAG[b])
local d=a.proxy:getGridMaxNum(BagConsts.BAG[b])
a.lb_limit_has:setText(c)
a.lb_limit_max:setText("/"..d)
if c<d then
a.lb_limit_has:setColor(ccc3(0x42,0xcd,0x46))
else
a.lb_limit_has:setColor(ccc3(0xdc,0x37,0x37))
end
end
end
S[7122]=function(a)
local b=a.tabButtons.currentBtn:getTag()
if b==BagConsts.BUTTONGOD then
local c=a.proxy:getCurrentGridNumByBagType(BagConsts.BAG[b])
local d=a.proxy:getGridMaxNum(BagConsts.BAG[b])
a.lb_limit_has:setText(c)
a.lb_limit_max:setText("/"..d)
if c<d then
a.lb_limit_has:setColor(ccc3(0x42,0xcd,0x46))
else
a.lb_limit_has:setColor(ccc3(0xdc,0x37,0x37))
end
end
end
S[7123]=function(a)
local b=a.tabButtons.currentBtn:getTag()
if b==BagConsts.BUTTONPET then
local c=a.proxy:getCurrentGridNumByBagType(BagConsts.BAG[b])
local d=a.proxy:getGridMaxNum(BagConsts.BAG[b])
a.lb_limit_has:setText(c)
a.lb_limit_max:setText("/"..d)
if c<d then
a.lb_limit_has:setColor(ccc3(0x42,0xcd,0x46))
else
a.lb_limit_has:setColor(ccc3(0xdc,0x37,0x37))
end
end
end
S[7124]=function(a)
local b=a.tabButtons.currentBtn:getTag()
if b==BagConsts.BUTTONTREASURE then
local c=a.proxy:getCurrentGridNumByBagType(BagConsts.BAG[b])
local d=a.proxy:getGridMaxNum(BagConsts.BAG[b])
a.lb_limit_has:setText(c)
a.lb_limit_max:setText("/"..d)
if c<d then
a.lb_limit_has:setColor(ccc3(0x42,0xcd,0x46))
else
a.lb_limit_has:setColor(ccc3(0xdc,0x37,0x37))
end
end
end
S[7125]=function(a)
local b=a:getPlayMasterFun(6)
local c=nil
for d,e in ipairs(a.arm["dbItem"]["star_gift"])do
local f,h,i=e[1],e[2],e[3]
if(a.arm["star_level"]==f and a.arm["progress_level"]>=h)then
c=i
break
end
end
g.moduleManager.open(g.panelNameConst.armRedUpgradeStarUnlockGiftPanel,{arm=a.arm,gift_id=c,play_master_fun=b})
end
S[7126]=function(a)
local b=g.localDataManager:getNumber(g.pid..g.noteConst.NOTE_TIME_SCALE)or 0
local c=CCUserDefault:sharedUserDefault():getBoolForKey(g.pid..g.noteConst.NOTE_QUICK_OPEN)
if c then
CCDirector:sharedDirector():getScheduler():setTimeScale(b<=0 and 1 or b)
else
CCDirector:sharedDirector():getScheduler():setTimeScale(1)
end
if g.layerManager.touchEffectLayer.quicken then
g.layerManager.touchEffectLayer.quicken:setVisible(QuickWindow:isShow())
end
end
S[7127]=function(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_achievement_finish"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_gift"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_item1"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_item2"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_item3"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_effect1"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_effect2"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_effect3"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Button_yulan"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[7128]=function(a)
local b={}
b["Button_get"]=function()
if g.util:checkBagsFullByRewards(a.reward)then
return
end
local b=function()
a:setBtnState()
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
end
a.proxy:receiveRechargeReward(a.day,a.rechargeNum,b)
end
b["Button_go"]=function()g.moduleManager.open(g.panelNameConst.vipPanel)end
return b
end
S[7129]=function(a,b)
if a.itemIcon==nil then
a.itemIcon=GodAnimalItemIcon:new()
a.itemIcon:setItemInfo(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
a.itemIcon:showNewTip()
a.itemIcon:showStar()
a.iconBg:addChild(a.itemIcon)
a.itemIcon:setTouchEnabled(true)
a.itemIcon:addTouchEventListener(function(b,c)a:iconSelected(b,c)end)
else
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
a:addItemIcon(b)
end
end
S[7130]=function(a,b)if a.itemIcon==nil then if a._type then a.itemIcon=g.priceIconFactory:createIconById(g.priceTypeConst.HERO,a._composeData.id,1,g.priceTypeConst.TYPE_5)else a.itemIcon=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,a._composeData.id,1,g.priceTypeConst.TYPE_5)end a.img_icon:addChild(a.itemIcon)else a.itemIcon:removeFromParentAndCleanup(true)a.itemIcon=nil a:addItemIcon(b)end end
S[7131]=function(a,b)
if(a["dbItem"]["quality"]>b["dbItem"]["quality"])then
return true
elseif(a["dbItem"]["quality"]<b["dbItem"]["quality"])then
return false
elseif(a["progress_level"]>b["progress_level"])then
return true
elseif(a["progress_level"]<b["progress_level"])then
return false
elseif(a["reinforce_level"]>b["reinforce_level"])then
return true
elseif(a["reinforce_level"]<b["reinforce_level"])then
return false
end
return false
end
S[7132]=function(a,b)
if(b==1)then
return a.armInfo:getMasterLevelArmReinforce()
elseif(b==2)then
return a.armInfo:getMasterLevelArmProgress()
elseif(b==3)then
return a.armInfo:getMasterLevelTreasureReinforce()
elseif(b==4)then
return a.armInfo:getMasterLevelTreasureProgress()
elseif(b==5)then
return a.armInfo:getMasterLevelArmStar()
elseif(b==6)then
return a.armInfo:getMasterLevelTreasureStar()
else
return g.mainData.heroFormationData.masterInfo:getMasterLevel(b)
end
end
S[7133]=function(a,b)local c=a._mainData.selfInfo[b]local d,e,f if c.templateId then d=g.databaseManager.minePropReader:getRowById(c.templateId)e,f=a:handleLessTime(c.begin_time,d.default_time,d.final_protect_time,c.extend_num)else e=MINESTATE_NONE end if c.uid==g.mainData.userdata.uid and e~=MINESTATE_NONE then local h=g.databaseManager.minePageReader:getRowById(c.page)return h.page_order else return 0 end end
S[7134]=function(a,b)
local c={}
if a:hasIncreaseGold()then
local d=0
for e=a.buyNum,a.buyNum+b-1 do
d=d+a:getCurrentIncreaseGold(a.dbShopItem.increase_array,e)+a.basePrice
end
c[a.priceType1]=d
else
for f,g in ipairs(a.dbShopItem.item_price)do
c[g[1]]=(c[g[1]]or 0)+b*g[2]
end
end
return c
end
S[7135]=function(a)
a._layout=g.baseJsonUI:new("UI_cuplicate_pop_starReward")
a:addWidget(a._layout)
a._starRewardPanel=a._layout:getUIByName("Panel_starReward")
a._bgImg=a._layout:getUIByName("Image_bg")
a._titleMask=a._layout:getUIByName("Panel_star")
local b=a._layout:getUIByName("Button_sure")
b:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a._layout:addEvent(a:createTabEvent())
a._layout:addTouchBeginSoundMap(a:createTabSound())
end
S[7136]=function(a)a.infoImg:stopAllActions()a.arrowBtn:stopAllActions()if a.extendInfo then a.infoImg:setScaleX(0)a.arrowBtn:setPosition(ccp(19,-154))a.arrowBtn:setScaleY(-1)a.arrowBtn:setTouchEnabled(true)a.extendInfo=false else a.infoImg:setScaleX(1)a.arrowBtn:setPosition(ccp(285,-154))a.arrowBtn:setScaleY(1)a.arrowBtn:setTouchEnabled(true)a.extendInfo=true end end
S[7137]=function(a)
super.ctor(a)
a:setPosition(ccp(0,-10))
a.isShowItem=true
a.chatTime=0
a:initLayout()
local b=ChatProxy._guildCrossServerData or{}
local c=nil
for d=#b,1,-1 do
if b[d]and b[d].message.type~=g.chatConst.CS_FREIGHT_MSG then
c=b[d]
break
else
end
end
a:setChatInfo(c)
regNotification(g.noteConst.CHAT_GUILD_CROSS_SERVER_MSG,a.onReceiveMainMSG,a)
end
S[7138]=function(a)
if(g.mainData.userdata:isOpenHeroAwake()and a.heroInfo["record"]["hero_awake_open"]==1)then
a.button_awake:setVisible(true)
a:updateButtonPos(a.button_awake)
a.image_awakeRed:setVisible(false)
if(g.mainData.userdata:isOpenHeroAwake()and a.heroInfo["record"]["hero_awake_open"]==1)then
local b=HeroProxy:ins():isCanAwake(a.heroInfo)
a.image_awakeRed:setVisible(b)
end
else
a.button_awake:setVisible(false)
end
end
S[7139]=function(a)
local b="FZY4JW--GB1-0.ttf"
local c=CCSize(250,50)
local d=g.resPathConst.PublicSource.."bg/public_bg_number2.png"
local e=CCEditBox:create(c,CCScale9Sprite:create(d))
e:setFont(b,22)
e:setPlaceholderFontColor(ccc3(0xa1,0x93,0x8a))
e:setFontColor(ccc3(0xa1,0x93,0x8a))
e:setInputMode(kEditBoxInputModePhoneNumber)
e:setReturnType(kKeyboardReturnTypeDefault)
e:setInputFlag(kEditBoxInputFlagPassword)
e:setMaxLength(LegionCrossServerConst.LEGION_CROSS_SERVER_PASSWORD_LENGTH)
e:setTouchPriority(-128)
return e
end
S[7140]=function(a,b)if b==nil then a._lastHeroRpClock=os.clock()a:_doCheckHeroRedPointNow()return end local c=os.clock()if not a._lastHeroRpClock or(c-a._lastHeroRpClock)>=.25 then a._lastHeroRpClock=c a:_doCheckHeroRedPointNow()elseif not a._heroRpTimer and g.timerManager then a._heroRpTimer=g.timerManager:addTimer(.25,nil,function()a._heroRpTimer=nil a._lastHeroRpClock=os.clock()a:_doCheckHeroRedPointNow()end,1)end end
S[7141]=function(a,b)
if not b then
return
end
if a._guild_leader_data and a._guild_leader_data[b]then
local c=a._guild_leader_data[b]
sendNotification(g.noteConst.RANKLIST_SELECTED_USER,c)
return
end
if not a._guild_leader_data then
a._guild_leader_data={}
end
if a._guild_leader_data[b]then return a._guild_leader_data[b]end
g.network:sendMsg("top.getCrossGuildPresidentInfo",
function(c,d)
a._guild_leader_data[b]=c
sendNotification(g.noteConst.RANKLIST_SELECTED_USER,c)
end,
{b})
end
S[7142]=function(a,b)
local c=0
local d={}
local e=g.databaseManager:ins().currentConfigReader:getLvUpCost()
local f=e[1][1]
local h=e[1][2]
local i=0
for j,k in pairs(b)do
if k.exp>0 and k.level>1 then
c=c+(k.level-1)*h
i=i+k.exp
end
end
d=a:getHeroExpReward(i)
return c,d
end
S[7143]=function(a,b,c)
local d=Label:create()
d:setFontSize(20)
d:setAnchorPoint(CCPoint(0.5,0))
d:setPosition(ccp(40,-18))
g.util.addLabelStrokeHex(d,"000000")
b:addChild(d)
local e,f,h=g.qualityColourConst.getColourByQualityId(c["dbItem"]["quality"])
d:setColor(ccc3(e,f,h))
d:setText(c["dbItem"]["name"])
a.labelName=d
end
S[7144]=function(a,b,c)
local d=a:getLeftAttackTimes()
if d<=0 then
g.alertSuspend:showAlert(lang("arena_15"))
return
end
local e=g.databaseManager.copyReader:getCopyInfoById(b)
local f=e.dropItems
for h,i in ipairs(f)do
if g.mainData.bagData:checkBagIsFullByTid(i)then
return
end
end
c=c or 1
local j=e.executionSpendSuccess*c
if g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.ACTION,j,true)then
return true
end
end
S[7145]=function(a,b,c,d)
local e={enemyDto=c,record=b.battleRecord}
e.backCb=function()
g.moduleManager.backScene()
if d then d()end
end
local f=function(b)a:_fightOver(b,e)end
local h={}
h.record=b.battleRecord
h.battleBgs={28}
h.battleOperates={1}
h.isJump=true
h.endCallBack=f
g.battleManager:creatFight(g.fightConst.CHICKENCITY_COPY,h)
end
S[7146]=function(a)
a._panel=g.baseJsonUI:new("UI_clanBattle_head")
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:setSize(a._panel:getSize())
a:setTouchEnabled(false)
a:addChild(a._panel)
a._img_icon_bg=a._panel:getUIByName("Image_frame")
a._lb_name=a._panel:getUIByName("Label_name")
a._img_ziji=a._panel:getUIByName("Image_ziji")
a._img_ziji:setVisible(false)
g.util.addLabelStroke(a._lb_name)
a._head_width=80
end
S[7147]=function(a)
a._panel=g.baseJsonUI:new("UI_legend_of_empire_mobai_reward_main")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTab())
a._panel:addTouchBeginSoundMap(a:createTabSound())
local b=a._panel:getUIByName("ListView_rewards")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(b,WorldSoloMobaiRewardCell,160,10)
a._lb_title=a._panel:getUIByName("Label_title")
g.util.addLabelStroke(a._lb_title,ccc3(0x4f,0x20,0x20))
end
S[7148]=function(a)if not a._panel then return end a._star1=a._panel:getUIByName"Image_star1"a._star2=a._panel:getUIByName"Image_star2"a._star3=a._panel:getUIByName"Image_star3"a._star1:setVisible(false)a._star2:setVisible(false)a._star3:setVisible(false)local b=a._proxy:getStarNumByStronghId(a._chapter_id,a._copyId)local c=1 while c<=b do local d=a["_star"..c]d:setVisible(true)c=c+1 end end
S[7149]=function(a)
local b=g.databaseManager.armColorGoldGiftReader:getRowById(a.gift)
local c=b.general_max_limit
if not c then
a.labelLimit1:setVisible(false)
a.labelLimit1Num:setVisible(false)
return
end
local d=a.proxy:getPositionColorGoldGiftNum(a.arm,a.gift)
a.labelLimit1Num:setText(d.."/"..c)
if d>c then
a.labelLimit1Num:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimit1Num:setColor(ccc3(0x2f,0xf1,0x35))
end
end
S[7150]=function(a)
local b=g.databaseManager.awakeColorGoldGiftReader:getRowById(a.gift)
local c=b.general_max_limit
if not c then
a.labelLimit1:setVisible(false)
a.labelLimit1Num:setVisible(false)
return
end
local d=a.proxy:getPositionColorGoldGiftNum(a.arm,a.gift)
a.labelLimit1Num:setText(d.."/"..c)
if d>c then
a.labelLimit1Num:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimit1Num:setColor(ccc3(0x2f,0xf1,0x35))
end
end
S[7151]=function(a)
local b=g.databaseManager.treasureColorGoldGiftReader:getRowById(a.gift)
local c=b.general_max_limit
if not c then
a.labelLimit1:setVisible(false)
a.labelLimit1Num:setVisible(false)
return
end
local d=a.proxy:getPositionColorGoldGiftNum(a.arm,a.gift)
a.labelLimit1Num:setText(d.."/"..c)
if d>c then
a.labelLimit1Num:setColor(ccc3(0xdc,0x37,0x37))
else
a.labelLimit1Num:setColor(ccc3(0x2f,0xf1,0x35))
end
end
S[7152]=function(a)
local b=g.mainData.bagData:checkTreasureComposePoint()
if a.redIcon==nil and b then
a.redIcon=a:createRedIcon()
a.bt_autoAdd:addChild(a.redIcon)
a.redIcon:setPositionX(a.redIcon:getPositionX()+47)
a.redIcon:setPositionY(a.redIcon:getPositionY()-30)
elseif a.redIcon and b==false then
a.redIcon:removeFromParentAndCleanup(true)
a.redIcon=nil
end
a.redImage:setVisible(a.proxy:getCollectRed())
end
S[7153]=function(a,b)a._guideDto=b if b.subFlag==2 then local c=a.bt_jiaofei a:_guideLogic(c)elseif b.subFlag==3 then local d=a.proxy:getComposeTreasureAutoMode()local e=#d if e<=0 then g.guideManager:jump(a._guideDto)return end local f=a.bt_autoAdd a:_guideLogic(f)elseif b.subFlag==4 then local h=a.bt_compose a:_guideLogic(h)elseif b.subFlag==5 then a:nextGuide()end end
S[7154]=function(a,b)
a.buildInfo=b.buildInfo
a._itemsData={}
a.mapObjectsDto=MapObjectsDto:new()
for c,d in pairs(a.buildInfo)do
local e=d.TiledPos
local f=g.tiledUtil:simplreKeyToCoor(e)
local h=MapCoorDto:new(f,e)
local i=TileObjectDto:new(h,{d.BuildTId},d.BuildId)
a.mapObjectsDto:insertTileObject(i)
local j=BuildInfoDto:new(d)
a._itemsData[e]=j
end
end
S[7155]=function(a,b)
if(a.currentPosition==b)then
return
end
a:slotClear()
a.currentPosition=b
local c=g.mainData.heroFormationData["position"][b]
if(c)then
a.heroInfo=g.mainData.herosData:getHeroInfo(c)
local d=g.mainData.heroFormationData:getYanWuInfo(a.currentPosition)
for e=1,SLOT_NUM do
local f=d:getItem(e)
if(f)then
a:slotAddItem(e,f)
end
a:checkSlot(e)
end
end
end
S[7156]=function(a,b,c)
local d=g.mainData.ployData.ployItemMap[b]
if d.isActivate then
if c then
g.alertSuspend:showAlert(lang("translate_4403"))
end
return false
end
local e=d.dbItem.fragment_id[1]
local f=g.mainData.bagData:getNumByTempId(e[1])
if f<e[2]then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=e[1]})
end
return false
end
return true
end
S[7157]=function(a,b,c)
local d=(c and{c}or{tonumber(b.curLevel)})[1]
local e=b.attrDto:getUpgradeAttrData(d)
local f={}
for g,h in ipairs(e)do
local i={}
i.id=h.id
i.curValue=h.value
i.nextValue=nil
table.insert(f,i)
end
table.sort(f,function(a,b)
return a.id<b.id
end)
return f
end
S[7158]=function(a,b,c)
local function d(a,b)
end
local function e(b,c)
if c==TOUCH_EVENT_ENDED then
a._proxy:lockXiLianField(a.data.item,a.index)
end
end
local function f(b,c)
if c==TOUCH_EVENT_ENDED then
a._proxy:unlockXiLianField(a.data.item,a.index)
end
end
if b then
a.panel_touch:addTouchEventListener(d)
else
if c then
a.panel_touch:addTouchEventListener(f)
else
a.panel_touch:addTouchEventListener(e)
end
end
end
S[7159]=function(a,b,c,d,e)
local f=g.mainData.heroFormationData:getArmInfo(d)
local h=g.mainData.heroFormationData:getHeroInfo(d)
local i=AttrCalculateUtil:getShowAttrMap(h)
f:removeArm(e)
local j=g.mainData.heroFormationData:updateArmUnionState(d)
local k=FormationTipUtil:getHeroAttrChange(i,h)
g.tipsManager:showAttributeChangeTips({["attr"]=k,["gap"]=-50})
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.HERO_REMOVE_ARMING_OK,e)
end
S[7160]=function(a)
a._image_display:loadTexture(string.format("%s%s.png",g.resPathConst.GameImage,a.data.collection_image))
if a.data.fashion_id then
a:refreshFashionUI()
elseif a.data.godanimal_id then
a:refreshGodAnimalUI()
elseif a.data.godarm_id then
a:refreshGodArmUI()
elseif a.data.dress_id then
a:refreshDressUI()
elseif a.data.halidom_id then
a:refreshHalidomUI()
elseif a.data.dressHero_id then
a:refreshPierreUI()
elseif a.data.ploy_id then
a:refreshPloyUI()
end
end
S[7161]=function(a)a.lay_bg=CCLayerColor:create(ccc4(0,0,0,30),g.config.designSize.width+500,g.config.designSize.height+1500)a.lay_bg:setColor(ccc3(0,0,0))a.lay_bg:setOpacity(.4*255)a.lay_bg:setPosition(ccp(-250,-500))a.lay_bg:setAnchorPoint(ccp(0,0))a._bg:addNode(a.lay_bg)a.lay_bg:setZOrder(3)end
S[7162]=function(a)a.lay_bg=CCLayerColor:create(ccc4(255,255,255,255),g.config.designSize.width+500,g.config.designSize.height+1500)a.lay_bg:setColor(ccc3(255,255,255))a.lay_bg:setOpacity(0*255)a.lay_bg:setPosition(ccp(-100,-500))a.lay_bg:setAnchorPoint(ccp(0,0))a._panel:addNode(a.lay_bg)a.lay_bg:setZOrder(300)end
S[7163]=function(a)
a.lay_bg_white=CCLayerColor:create(ccc4(255,255,255,255),g.config.designSize.width+500,g.config.designSize.height+1500)
a.lay_bg_white:setColor(ccc3(255,255,255))
a.lay_bg_white:setOpacity(0*255)
a.lay_bg_white:setPosition(ccp(-100,-500))
a.lay_bg_white:setAnchorPoint(ccp(0,0))
a._ui:addNode(a.lay_bg_white)
a.lay_bg_white:setZOrder(300)
end
S[7164]=function(a)
a:initRewardListView()
a:refreshRewardListView()
local b=g.timeManager:getServerTime()
a.limitReciveTime=a.beginAccTime+a.minAccTime
if b<a.limitReciveTime then
a.stageChange=1
a.Label_tip:setVisible(true)
a.ListView_reward:setVisible(false)
g.util:shader(a.Button_receive,1,true)
else
a.stageChange=2
a.Label_tip:setVisible(false)
a.ListView_reward:setVisible(true)
g.util:shader(a.Button_receive,0,true)
end
end
S[7165]=function(a)removeNotification(g.noteConst.HERO_ADD_ARMING_OK,a)removeNotification(g.noteConst.HERO_REMOVE_ARMING_OK,a)removeNotification(g.noteConst.HERO_TRANSFER_ARMING_OK,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.FORMATION_HERO_ON_OK,a)removeNotification(g.noteConst.OPEN_PARTNER_OK,a)removeNotification(g.noteConst.FORMATION_BUDDY_OPEN_OK,a)removeNotification(g.noteConst.FORMATION_BUDDY_ON_OK,a)removeNotification(g.noteConst.NOTE_HEROSKIN_SET_SKIN,a)removeNotification(g.noteConst.NOTE_HEROSKIN_UP_SECCESS,a)removeNotification(g.noteConst.NOTE_HEROSKIN_REBORN_SECCESS,a)end
S[7166]=function(a)
if a.effectSpriteDown then
a.effectSpriteDown:setVisible(true)
end
if a.effectSpriteUp then
a.effectSpriteUp:setVisible(true)
end
if a.spine_other then
a.spine_other:setVisible(true)
end
if a.info["spine_id"]then
a.icon:setGray(0)
local b=a.icon:getSprite()
b:resume()
else
g.util:shader(a.icon,0)
end
if a.info["float"]and a.info["float"]==1 then
a:playFloat()
end
end
S[7167]=function(a)
local b,c,d=a:getReinforceExp()
if(b>=a:getReinforceMax())then
return false
end
local e=true
local f=d-c
local h=0
for i=1,#a.dbItem.goup_item do
local j=a.dbItem.goup_item[i]
local k=g.mainData.bagData:getNumByTempId(j)
local l=g.itemFactory:getRecord(j)
h=h+l["enhance_provide_exp"]*k
end
if(f<=h)then
return true
end
return false
end
S[7168]=function(a)
local b=a._dataClass._buffInfo
a._proxy:funcTip("当前buff信息",b)
if b["10001"]and b["10001"]>0 then
a.panel_personalBuff:setVisible(true)
a.lb_personalBuff:setText(b["10001"]/100 .."%")
else
a.panel_personalBuff:setVisible(false)
end
if b["10000"]and b["10000"]>0 then
a.panel_legionBuff:setVisible(true)
a.lb_legionBuff:setText(b["10000"]/100 .."%")
else
a.panel_legionBuff:setVisible(false)
end
end
S[7169]=function(a,b)
super.ctor(a,false)
a.dto=CopyAccountDto:new()
a.dto.type=CopyAccountDto.TYPE_FRIEND
a.data=b
a.dto.myInfo={name=b["myInfo"]["name"],fc=b["myInfo"]["fc"]}
a.dto.friendInfo={name=b["oppoInfo"]["name"],fc=b["oppoInfo"]["fc"]}
a.dto.battle_bg=b.battle_bg
regNotification(g.fightNote.FN_JUMPFIGHT,a._onJumpfight,a)
end
S[7170]=function(a,b)
local c=Layout:create()
local d=0
for e=1,b do
local f=string.format("%s%s%s.png",g.resPathConst.PublicSource,"icon/public_icon_petStar",2)
local h=ImageView:create()
h:setAnchorPoint(CCPoint(0,0.5))
h:loadTexture(f)
h:setPositionX(d)
c:addChild(h)
local i=h:getSize()
d=d+i.width-10
end
c:setSize(CCSize(d+10,0))
return c
end
S[7171]=function(a,b)
local c=a.reinforce_level
a.progress_level=b or 0
if a.progress_level>a:getProgressLevelMax()then
if(a.formationPos==nil)then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["next_quality"][1][2],a)
end
a.progress_level=1
a.reinforce_level=c
a:resetDataByTid(a.dbItem["next_quality"][1][2])
a:_init("isProgressed")
end
a:_calculateAttr()
a:_setCalculateFlag()
end
S[7172]=function(a,b)local c=b and b.data and b.data.send_data if c then local d=g.itemConsts.ITEM_TYPE_SPIRIT local e=(c.add and c.add[d])or(c.modfiy and c.modfiy[d])or(c.remove and c.remove[d])if not e then return end end local f=os.clock()if not a._lastBagSlotClock or(f-a._lastBagSlotClock)>=.2 then a._lastBagSlotClock=f a:checkSlots()end end
S[7173]=function(a,b)
local c=b
local d={}
for e,f in pairs(c)do
if f[1]==g.priceTypeConst.ITEM then
table.insert(d,{g.priceTypeConst.ITEM,tonumber(f[2]),tonumber(f[3])})
end
if f[1]==g.priceTypeConst.HERO then
table.insert(d,{g.priceTypeConst.HERO,tonumber(f[2]),tonumber(f[3])})
end
end
return d
end
S[7174]=function(a,b)
local c=g.mainData.userdata.currentConfig["treasure_darkGold_number"]
local d=nil
if c[1]==b then
if a.arm:isDarkGoldMax()then
d=a.arm["dbItem"]["darkGold_union"]
else
local e=g.itemFactory:getRecord(a.arm["dbItem"]["darkGold_id"])
d=e["darkGold_union"]
end
end
local f={b,a.arm.giftMap_darkGold[b]}
return{rank=b,arm=a.arm,darkGold_gift=f,darkGold_union=d}
end
S[7175]=function(a,b)
local c=g.timeManager:getServerTime()
local d=g.timeUtil:getDateByTime(c)
local e=tonumber(string.sub(b,1,2))
local f=tonumber(string.sub(b,3,4))
local h=tonumber(string.sub(b,5,6))
return g.timeUtil:getTimeByDate({year=d.year,month=d.month,day=d.day,hour=e,min=f,sec=h})
end
S[7176]=function(a,b,c)
if c==TOUCH_EVENT_ENDED then
if a.can_choose==false then
return
end
if a._isSelect==false then
if a.proxy.itemChoose.currentSelected then
a.proxy.itemChoose.currentSelected:cancleSelect()
end
a.proxy.itemChoose.currentSelected=a
a.proxy.itemChoose.index=a._index
a.proxy.itemChoose.id=a._data.id
a._isSelect=true
a.img_sign:setVisible(true)
else
a:cancleSelect()
end
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
end
end
S[7177]=function(a,b,c)
local d=g.mainData.collectionData:getCollectionConfigStaticData()[c or 1]
local e=d.collection_score
local f=0
if e then
if b then
if e[b+1]then
f=e[b+1]-e[b]
else
if e[b-1]then
f=e[b]-e[b-1]
else
f=e[2]-e[1]
end
end
else
f=e[2]-e[1]
end
end
return f
end
S[7178]=function(a,b,c,d)if type(b)~="table"then return end local e={}for f,g in pairs(b)do table.insert(e,{page=tonumber(f),num=g})end table.sort(e,function(a,b)if a.num>b.num then return true elseif a.num<b.num then return false else return a.page<b.page end end)a._tmpData.guildMine[c]=e d()end
S[7179]=function(a,b,c,d)
local e,f=AttrCalculateUtil:getTotalFc()
a:setAttrTitle(c)
a:refreshEquipTimer()
if d then
d()
end
g.alertSuspend:showAlert(lang("translate_1215"))
local h,i=AttrCalculateUtil:getTotalFc()
sendNotification(g.noteConst.PLAYER_TITLE_EQUIP_CHG)
local j=AttrCalculateUtil:getAttrMapDis(f,i,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=j,["gap"]=-50})
FormationTipUtil:showFcTip()
end
S[7180]=function(a,b,c,d)
local e=g.databaseManager.heroReader:getRowById(b)
if d then
local f=g.databaseManager.fashionReader:getRowById(d)
return f["head_pic"][e.sex]
elseif c then
local h=g.databaseManager.heroDressReader:getRowById(c)
return h["head_pic"]
else
local i=math.floor(b/1000)
if i==0 then
return e["head_pic"]
elseif i==1 then
return e["awake_head_pic"]
elseif i==2 then
return e["head_pic"]
end
end
end
S[7181]=function(a)
a.Label_des:setText(a.dto.dbData.desc)
a.Image_not_done:setVisible(false)
if a.dto.isRec then
a.Image_get:setVisible(true)
a.Button_get:setVisible(false)
a.Button_goto:setVisible(false)
else
a.Image_get:setVisible(false)
if a.dto:canRec()then
a.Button_get:setVisible(true)
a.Button_goto:setVisible(false)
else
a.Button_get:setVisible(false)
a.Button_goto:setVisible(true)
end
end
a:refreshList()
end
S[7182]=function(a)
a._layout=g.baseJsonUI:new("UI_Tips_Item")
a._img_icon=a._layout:getUIByName("Image_icon")
a._lb_name=a._layout:getUIByName("Label_name")
a._lb_own=a._layout:getUIByName("Label_own")
a._lb_num=a._layout:getUIByName("Label_ownNum")
a._lb_info=a._layout:getUIByName("Label_describe")
a._lb_title=a._layout:getUIByName("Label_title")
a._lb_title:setText(lang("translate_635"))
a:addChild(a._layout)
a._layout:setTouchEnabled(false)
end
S[7183]=function(a)
if(a.type==TYPE_FORMATION)then
if a.item.formationPos then
local b,c=FormationUtil:getToFitPloy(a.item["formationPos"])
if(#b>0 or#c)then
local d={}
d["formationPos"]=a.item["formationPos"]
d["pos"]=1
d["bagItems"]=b
d["heroItems"]=c
g.moduleManager.open(g.panelNameConst.ploySelectPanel,d)
a:closeHandler()
else
g.alertSuspend:showAlert(lang("translate_4396"))
end
end
end
end
S[7184]=function(a)
local b=g.databaseManager.advanceNoticeReader:getAllIds()
local c={}
for d,e in ipairs(b)do
local f=g.databaseManager.advanceNoticeReader:getRowById(e)
if g.mainData.openSwitchData:isAlreadyOpen(f["function_node_id"])then
table.insert(c,f)
end
end
table.sort(c,function(a,b)
if tonumber(a.arrange_priority)~=tonumber(b.arrange_priority)then
return tonumber(a.arrange_priority)<tonumber(b.arrange_priority)
end
end)
return c
end
S[7185]=function(a)
local b=g.databaseManager.heroUnionEncourageReader:getRowById(a.trueUnlockLevel+1).consume
if g.mainData.userdata.gold<b[1][3]then
g.alertSuspend:showAlert(lang("world_team_23"))
elseif g.mainData.bagData:getNumByTempId(10010)<b[2][3]then
g.alertSuspend:showAlert(lang("translate_1047"))
else
g.network:sendMsg(g.netConst.CS_FORMATION_HEROENCOURAGE_UNLOCK,function(c,d)a:onUnlockNextGrade(c,b)end,{})
end
end
S[7186]=function(a)
local b=g.databaseManager_TM.heroUnionEncourageReader:getRowById(a.trueUnlockLevel+1).consume
if g.mainData_TM.userdata.gold<b[1][3]then
g.alertSuspend:showAlert(lang("world_team_23"))
elseif g.mainData_TM.bagData:getNumByTempId(10010)<b[2][3]then
g.alertSuspend:showAlert(lang("translate_1047"))
else
g.network:sendMsg(g.netConst_TM.CS_FORMATION_HEROENCOURAGE_UNLOCK,function(c,d)a:onUnlockNextGrade(c,b)end,{})
end
end
S[7187]=function(a)
local b={}
b["Image_iconBg"]=function(...)
a.userData=g.mainData.superMapMapFodderData.userData
a.userSelfInfo=a.userData:getSelfInfo()
if a.userSelfInfo.BaseUserInfo.Uid==a.moreDto.cg_uid then
return
end
end
b["Button_battle"]=function(...)
local b=function()
g.util:shader(a.Button_battle,1,true)
sendNotification(g.superMapFodderConst.CC_NOTE_GOTO_BATTLE_LIST)
end
a._proxy:sendChallenge(a.userOtherDto.BaseUserInfo.Uid,b)
end
return b
end
S[7188]=function(a,b)
a._attrPanel=Layout:create()
a._attrPanel:setSize(CCSize(230,100))
for c,d in ipairs(b)do
local e=a:createLabel(d[1],d[2])
e:setPosition(ccp(0,20-30*c))
a._attrPanel:addChild(e)
end
a.panel_attr:addChild(a._attrPanel)
if(#b)>=4 then
a.panel_attr:setScale(0.7)
else
a.panel_attr:setScale(1)
end
end
S[7189]=function(a,b)
a.jsonUI=b
local c=a.jsonUI:getUIByName("ListView_leftyanwu")
local d=a.jsonUI:getUIByName("ListView_rightyanwu")
for e=1,SLOT_NUM do
local f=string.format("yanWuSlot%s",e)
local g=a.HeroYanWuSlot:new()
g:setIndex(e)
a[f]=g
if(e%2==0)then
d:pushBackCustomItem(g.view)
else
c:pushBackCustomItem(g.view)
end
g.onTouchSlotCallback=function()a:onTouchSlot(e)end
end
end
S[7190]=function(a,b)
super.initMapTiles(a,b)
local c=CCDirector:getCurrentTime()
a:initTileColorCpt()
local d=Logger.showInfo("创建大地图-初始化地块时间消耗initMapTiles2:  "..(CCDirector:getCurrentTime()-c))
local e=CCDirector:getCurrentTime()
a:initBuilderEffectCpt()
local f=Logger.showInfo("创建大地图-初始化地块时间消耗initMapTiles4:  "..(CCDirector:getCurrentTime()-e))
local g=CCDirector:getCurrentTime()
a:initBuilderInfoCpt()
local h=Logger.showInfo("创建大地图-初始化地块时间消耗initMapTiles3:  "..(CCDirector:getCurrentTime()-g))
a:initUserMarch()
end
S[7191]=function(a,b)
if a.itemIcon==nil then
a.itemIcon=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,b.templateId,1,g.priceTypeConst.TYPE_5,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,false,g.soundConst.SOUND_CHAT_SEND_BTN)
a.itemIcon:setPosition(ccp(a.img_icon:getPositionX(),a.img_icon:getPositionY()))
a:addChild(a.itemIcon)
else
a:removeChild(a.itemIcon)
a.itemIcon=nil
a:addItemIcon(b)
end
end
S[7192]=function(a,b)
if not a.data then
return
end
local c=true
if a.data.cg_uid then
sendNotification(g.noteConst.RANKLIST_SELECTED_USER,a.data)
else
if a.proxy.rankTabIndex==1 or a.proxy.rankTabIndex==3 then
if a.data.cross_guild_id then
a.proxy:onSendGetGuildLeaderInfo(a.data.cross_guild_id)
end
end
end
if not b then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
end
local d={}
d["rank"]=a.contentIndex
sendNotification(g.noteConst.NOTE_RANKLIST_SELECTED,d)
end
S[7193]=function(a,b)
local c=a
local d=b
local e=tonumber(c["quality"])or 0
local f=tonumber(d["quality"])or 0
local g=tonumber(c["item_class"])or 0
local h=tonumber(d["item_class"])or 0
if e>f then
return true
elseif e<f then
return false
else
if g>h then
return true
elseif g<h then
return false
else
if tonumber(a.id)<tonumber(b.id)then
return true
else
return false
end
end
end
end
S[7194]=function(a,b)
local c=a.result[a._chosenId]
if c then
local d=a._listViewAdapterFrom._datas[c]
d.id=b.data
if a._listViewAdapterFrom:getCellByIndex(c)then
a._listViewAdapterFrom:getCellByIndex(c):setChosen(false)
end
end
local e=a._listViewAdapterFrom._datas[b.data]
e.id=b.data
a._listViewAdapterFrom:getCellByIndex(b.data):setChosen(true)
a.result[a._chosenId]=b.data
a:initListView()
end
S[7195]=function(a,b)
local c=a:mapToTable(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_GOD))
local d
if b then
local e={}
for f,h in pairs(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_GODARM_GEM))do
if h.tempItemType==g.itemConsts.ITEM_TYPE_GODARM_GEM and h.dbItem.if_refinery==1 then
table.insert(e,h)
end
end
d=g.util:mergeTable(c,e)
else
d=c
end
a:sortGodItemLower(d)
return d
end
S[7196]=function(a,b)local c=b.data.level_up local d=b.data.itemCost local e={}for f,g in ipairs(a.heroInfo.record.show_base_attr)do local h=a.heroInfo.record.grow_attrs_map[g]or 0 if h>0 then table.insert(e,{g,h*c})end end a.isBtnAvailable=true a:updateValue(true)local i=function()a.heroDetailPanel:onLevelUp(c,e)end a:playEffect(i,d)end
S[7197]=function(a,b)
local c=g.databaseManager.heroTitleReader
local d=c:getRowById(b)
a.record=d
a._lb_name:setText(a.record["name"])
a._lb_info:setText(a.record["des"])
local e=g.mainData.heroTitleData.titleData[b]
local f=0
if e and e.data~=0 then
f=1
end
a._lb_num:setText(f)
a._lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.record["quality"])))
end
S[7198]=function(a,b)
local c={}
if b.link then
for d,e in ipairs(b.link)do
local f=LinkDto:new({linkType=g.linkGuideConst.LINK_TYPE1,id=e})
table.insert(c,f)
end
end
if b.strongh_link then
for h,i in ipairs(b.strongh_link)do
local j=LinkDto:new({linkType=g.linkGuideConst.LINK_TYPE2,id=i})
table.insert(c,j)
end
end
a:sortCopy(c)
return c
end
S[7199]=function(a,b)
local c={}
local d,e,f=a:rebornHero(b)
for h,i in pairs(e)do
table.insert(c,{g.priceTypeConst.ITEM,h,i})
end
if d>0 then
table.insert(c,{g.priceTypeConst.COPPER,0,d})
end
local j=a:refineryHeroGetReward(a:refineryHeroGetRewardByTb(f))
table.insert(c,{j[1],0,j[2]})
return d,c
end
S[7200]=function(a)
UIEffectUtil:playArmatureOnce("qianghuadashidacheng_xingxing",nil,ccp(568,543+15),17,a.panel)
UIEffectUtil:playArmature("qianghuadashidacheng_caidaiguang",nil,ccp(568,543+15),17,a.panel,-20)
UIEffectUtil:playArmatureOnce("qianghuadashidacheng_jiantou",nil,ccp(568,360),46,a.panel)
UIEffectUtil:playArmatureOnce("qianghuadashidacheng_bao",nil,ccp(706,365),55,a.panel)
UIEffectUtil:playArmature("qianghuadashidacheng_guang1",nil,ccp(250,0),17,a.panel_light)
end
S[7201]=function(a)
a.Image_myzhuwei:setVisible(true)
a.Image_zhuwei:setVisible(false)
a._cellType=2
local b=g.mainData.worldChampionData:getMySupportDataByState(a._state,a._proxy.curGrade)
print(g.util:tableToString(b),"_btnMyZhuwei",a._state,a._proxy.curGrade)
a._myDataLis={}
for c,d in pairs(b)do
table.insert(a._myDataLis,{state=a._state,heroDto=d})
end
a._listViewAdapter:resetData(a._myDataLis)
end
S[7202]=function(a)a.icon_before1=BaseItemWithNameIcon:new()a.icon_before2=BaseItemWithNameIcon:new()a.icon_before3=BaseItemWithNameIcon:new()a.icon_after=BaseItemWithNameIcon:new()a.icon_before1:setPositionY(-20)a.icon_before2:setPositionY(-20)a.icon_before3:setPositionY(-20)a.icon_after:setPositionY(-20)a.panel_befor1:addChild(a.icon_before1)a.panel_befor2:addChild(a.icon_before2)a.panel_befor3:addChild(a.icon_before3)a.panel_after:addChild(a.icon_after)end
S[7203]=function(a)
a.panel=g.baseJsonUI:new("UI_ploy_icon")
a:addChild(a.panel)
a.icon=a.panel:getUIByName("Image_bg")
a.label_name=a.panel:getUIByName("Label_name")
a.label_des=a.panel:getUIByName("Label_skill_des")
a.label_des:setText("")
a.listView=a.panel:getUIByName("ListView_skill_show")
a.imgFrame=a.panel:getUIByName("Image_frame")
a.imgFrameBg=a.panel:getUIByName("Image_frame_bg")
a:setSize(a.panel:getSize())
end
S[7204]=function(a)
g.mainData.legionCrossServerData:bindSetter("_guild_level_change",a.updateGuildLevel,a)
g.mainData.legionCrossServerData:bindSetter("_guild_post_change",a.updateGuildPost,a)
g.mainData.legionCrossServerData:bindSetter("_guild_qq_change",a.updateGuildQQ,a)
g.mainData.legionCrossServerData:bindSetter("_guild_name",a.updateGuildName,a)
g.mainData.legionCrossServerData:bindSetter("_guild_build_change",a.updateGuildLevel,a)
g.mainData.legionCrossServerData:bindSetter("_guild_icon_change",a.updateGuildIcon,a)
g.mainData.legionCrossServerData:bindSetter("_guild_sign_change",a.onRecvSign,a)
end
S[7205]=function(a)regNotification(g.noteConst.HERO_ADD_SPIRIT_OK,a.onAddSpirit,a)regNotification(g.noteConst.HERO_REMOVE_SPIRIT_OK,a.onRemoveSpirit,a)regNotification(g.noteConst.HERO_TRANSFER_SPIRIT_OK,a.onTransferSpirit,a)regNotification(g.noteConst.FORMATION_HERO_ON_OK,a.onHeroOnOK,a)regNotification(g.noteConst.SPIRIT_REINFORCE_OK,a.update,a)regNotification(g.noteConst.SPIRIT_ADVANCED_OK,a.onAdvanceOk,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)regNotification(g.noteConst.SPIRIT_TO_RED_OK,a.onToRedOk,a)end
S[7206]=function(a)
regNotification(g.superMapConst.CC_PUSH_BUILD_GUILD_CHANGE,a.refreshAllQuene,a)
regNotification(g.superMapConst.CC_PUSH_USER_STATE_CHANGE,a.refreshAllQuene,a)
regNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_BEGIN,a.battleBegin,a)
regNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_END,a.refreshAllQuene,a)
regNotification(g.superMapConst.CC_PUSH_ENTER_MAP,a.refreshAllQuene,a)
regNotification(g.superMapConst.CC_PUSH_USER_POS_CHANGE,a.setButtonState,a)
regNotification(g.superMapConst.CC_PUSH_BUILD_HP_CHANGE,a.updateBlood,a)
regNotification(g.superMapConst.CC_NOTE_GOTO_BATTLE_LIST,a.gotoBattleList,a)
end
S[7207]=function(a)
for b=1,a._today do
if b==a._today then
if a._signRewardRecord[b].sign==false then
Logger.showTrace(">>>>>>>>>>>>红点判断 签到奖励未领取："..b)
return true
elseif a._signRewardRecord[b].sign and a:isVip(1)and a._signRewardRecord[b].rare==false then
Logger.showTrace(">>>>>>>>>>>>红点判断 签到奖励-高级 未领取："..b)
return true
end
else
if a:isVip(1)and a._signRewardRecord[b].rare==false then
Logger.showTrace(">>>>>>>>>>>>红点判断 签到奖励-高级 未领取："..b)
return true
end
end
end
return false
end
S[7208]=function(a)if a.effectSprite==nil then local b=a._cellData.data.effect_id if b then local c=g.databaseManager.effectReader:getRowById(b)local d=c.effect local e={}e.type=g.modelConst.MT_NORMALEFFECT e.path="MagicEffect/"e.motion_id=d a.effectSprite=g.actionDisplayManager:getActionSprite(e)a.effectSprite:play()a:addNode(a.effectSprite)if#c.sound>0 then AudioEngine.playEffectByID(c.sound[1])end end end end
S[7209]=function(a)local b=a.item and a.item.templateId or nil if a.yanWuBg and not tolua.isnull(a.yanWuBg)then if a._lastBgTemplateId==b then a.yanWuBg:setItemInfo(a.item)return end a.yanWuBg:dispose()a.yanWuBg:removeFromParentAndCleanup(true)a.yanWuBg=nil end a._lastBgTemplateId=b a.yanWuBg=SoulStoneItemBigIcon:new()a.yanWuBg:setItemInfo(a.item)a.panel_icon:addChild(a.yanWuBg,1)a.yanWuBg:playFloat()end
S[7210]=function(a)
local b=a.proxy:getRankListContentData()
a.contentList:resetData(b)
local c=1
if#b>0 then
a._img_bg_icon:setVisible(true)
a.contentList:selectedIndex(c)
else
a._img_bg_icon:setVisible(false)
a:removeHeroArmature()
end
local d=a._motion_tags[a._selected_index]
if not d then
a._motion_tags[a._selected_index]=true
end
local e=a.contentList:getCellByIndex(c)
if e then
e:bgHandler(true)
else
a._have_played_sound=true
end
end
S[7211]=function(a)
local b=a.smokeScale*100
if b<20 then
a.smoke:setVisible(false)
a.doudongName="doudong"
else
a.smoke:setVisible(true)
if b<40 then
a.smokeId=1
elseif b<60 then
a.smokeId=2
elseif b<80 then
a.smokeId=3
elseif b<100 then
a.smokeId=4
else
a.smokeId=5
end
a.doudongName="doudong_di"
if a.bottleState==1 then
a.smoke:playAnimation("zijinpingTX_yanwu"..a.smokeId.."_changtai",true)
end
end
end
S[7212]=function(a)
local b=g.databaseManager.godInfoReader:getRowById(a.data.godarm_id)
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=b.effect_name
c.path="godArm/"
a.effectSprite=g.actionDisplayManager:getActionSprite(c)
a._panel_lh:addNode(a.effectSprite)
a.effectSprite:play()
a.effectSprite:setScale(1.2)
a.effectSprite:setPositionY(150)
a.label_title:setText(b.name)
a.label_content:setText(a.data.des or"")
end
S[7213]=function(a)
local b={}
for c,d in pairs(a.map_strongh_ids)do
if a.strongh_info and a.strongh_info[d]then
local e=a.strongh_info[d]
if c==1 or e["is_pass"]then
table.insert(b,d)
else
local f=c-1
local g=a.map_strongh_ids[f]
if g and a.strongh_info[g]then
local h=a.strongh_info[g]["is_pass"]
if h then
table.insert(b,d)
end
end
end
end
end
return b
end
S[7214]=function(a,b)
a:clearOpenMotion()
local c=a._roadImg:getSize()
local d=CCP_MAP[a._lineType]
local e=ccp(d.x+c.width/2,d.y+c.height/2)
local f=string.format("fbdituzoulu_%d",a._lineType)
g.util:shader(a._roadImg,1,true)
a._armature=g.uiEffectUtil:playArmature(f,f,e,1,a,nil,function()
if b then b()end
end)
end
S[7215]=function(a,b)if a.currentPosition==b then a:checkShowSlot()return end a:slotClear()a.currentPosition=b a:checkShowSlot()local c=g.mainData.heroFormationData.position[b]if c then a.heroInfo=g.mainData.herosData:getHeroInfo(c)local d=g.mainData.heroFormationData:getSoulJadeInfo(a.currentPosition)for e=1,SLOT_NUM do local f=d:getItem(e)if f then a:slotAddItem(e,f)end a:checkSlot(e)end end end
S[7216]=function(a,b)if a.currentPosition==b then a:checkShowSlot()return end a:slotClear()a.currentPosition=b a:checkShowSlot()local c=g.mainData.heroFormationData.position[b]if c then a.heroInfo=g.mainData.herosData:getHeroInfo(c)local d=g.mainData.heroFormationData:getSoulStoneInfo(a.currentPosition)for e=1,SLOT_NUM do local f=d:getItem(e)if f then a:slotAddItem(e,f)end a:checkSlot(e)end end end
S[7217]=function(a,b)
if a.itemIcon==nil then
if a.proxy.currentSelectedType==DecomposeConst.ITEM then
a.itemIcon=BaseItemIcon:new()
a.itemIcon:setItemInfo(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
elseif a.proxy.currentSelectedType==DecomposeConst.HERO then
a.itemIcon=BaseHeroIcon:new()
a.itemIcon:setHeroInfo(b)
end
a.itemIcon:showNewTip()
a.img_icon:addChild(a.itemIcon)
else
a.img_icon:removeChild(a.itemIcon)
a.itemIcon=nil
a:addItemIcon(b)
end
end
S[7218]=function(a,b)if b and a._marterial_items then local c=a._marterial_items[b]local d=a._marterial_nums[b]if c and d then c:setLabel(tostring(d))local e=c.lblIconNum if d<=0 then c:setTouchEnabled(true)g.util:shader(c,1,true)e:setColor(ccc3(0xfe,0x1a,0x0e))else g.util:shader(c,0,true)e:setColor(ccc3(255,255,255))end end end end
S[7219]=function(a,b)
local c=a:getBuyNums(b)
local d=g.databaseManager.currentConfigReader:getShopBuyLimit()
local e=b:getCanBuyNum()
if b.priceType1==g.priceTypeConst.GOLD or b.priceType2==g.priceTypeConst.GOLD then
d=g.databaseManager.currentConfigReader:getGoldShopBuyLimit()
end
if e==-1 then
if c>d then return d else return c end
else
if e<d then
if c<e then
return c
else
return e
end
else
if c<d then
return c
else
return d
end
end
end
end
S[7220]=function(a,b)
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
local d=g.databaseManager.monsterTmplReader:getRowById(b)
c.motion_id=d.motion_id
c.path="hero/"
local e=g.actionDisplayManager:getActionSprite(c)
e:playArmature(g.fightConst.STAND_)
e:dispose()
a.Panel_player:addNode(e)
a.heroSprite=e
a.Panel_player:setScaleX(a.record["main_scale"][1])
a.Panel_player:setScaleY(a.record["main_scale"][2])
end
S[7221]=function(a,b)
local c={}
local d=g.itemFactory:getRecord(b)
local e=d["suit_id"]
local f=g.databaseManager.suitReader:getRowById(e)
if(f)then
for h,i in ipairs(f["lock_num"])do
local j="astAttr"..h
table.insert(c,{num=i,attr=f[j]})
end
end
local k={}
for l,m in ipairs(f["suit_items"])do
k[m]=true
end
return c,k
end
S[7222]=function(a,b)
local c={}
local d=g.itemFactory_TM:getRecord(b)
local e=d["suit_id"]
local f=g.databaseManager.suitReader:getRowById(e)
if(f)then
for h,i in ipairs(f["lock_num"])do
local j="astAttr"..h
table.insert(c,{num=i,attr=f[j]})
end
end
local k={}
for l,m in ipairs(f["suit_items"])do
k[m]=true
end
return c,k
end
S[7223]=function(a,b,c)
super.setData(a,b,c)
a._data=b
a._index=c
local d=b.reward
a._rewardPanel:removeAllChildrenWithCleanup(true)
a._rewardCell=g.priceIconFactory:createIconByTable(b.reward,g.priceTypeConst.TYPE_4,true,
g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
a._rewardPanel:addChild(a._rewardCell)
a._desLbl:setText(g.databaseManager.copyStarConditionReader:getConditionDesById(b.starId))
a:refreshUI()
end
S[7224]=function(a,b,c)
local d=false
if b["dbItem"]["if_upgrade"]~=1 then
if c then
g.alertSuspend:showAlert(lang("translate_1602"))
return d
end
end
local e=g.mainData.heroFormationData.masterInfo
local f=e:getMasterLevel(9)
if f>=a._arm_master_star_level and g.mainData.userdata.level>=a._arm_need_user_level then
d=true
end
if c and not d then
g.alertSuspend:showAlert(string.format(lang("translate_1603"),a._arm_need_user_level,a._arm_master_star_level))
end
return d
end
S[7225]=function(a,b,c,d,e,f)
local g=CCArmature:create(c)
local h=g:getAnimation()
local i=false
h:setMovementEventCallFunc(function(a,b)
if tonumber(b)==1 and(not i)then
h:play(e,-1,-1,1)
i=true
if f then
f()
end
end
end)
h:play(d,-1,-1,0)
g:setPosition(ccp(0,0))
b:addNode(g)
end
S[7226]=function(a,...)
super.ctor(a,...)
if IS_SERVER and not IS_CLIENTTEST then return end
a._eliteDbReader=CommonDbReader:new("copy_small","copy_elite",true)
a._normalChapterIds=a:getAllIds()
a._eliteChapterIds=a._eliteDbReader:getAllIds()
a._normalChapterTb={}
for b,c in ipairs(a._normalChapterIds)do
a._normalChapterTb[c]=true
end
a._eliteChapterTb={}
for d,e in ipairs(a._eliteChapterIds)do
a._eliteChapterTb[e]=true
end
a._dtoTb={}
end
S[7227]=function(a)
a._tabButtonList=TabButtonList:new()
a._tabButtonList:setAllDefaultSound()
local b={}
b[a.btn_rob]=function()
a._proxy:getPVPListRequest(a._dataClass.ROB,10,false,function()
a:changePageCallback(a._dataClass.ROB)
end)
end
b[a.btn_revenge]=function()
a._proxy:getPVPListRequest(a._dataClass.REVENGE,10,false,function()
a:changePageCallback(a._dataClass.REVENGE)
end)
end
a._tabButtonList:setButtons(b)
end
S[7228]=function(a)
if not a.isFriendOpen then
local b=g.databaseManager.openSwitchReader:preOpenDes(g.openSwitchConst.NODE_16)
g.alertSuspend:showAlert(b)
return
end
local c=function()a.proxy:addBlack(a.friendData)a:close()end
local d=string.format(lang("friend_17"),g.qualityColourConst.getColorStrByQid(a.friendData.quality),a.friendData.uname)
g.alertManager:showRichTextAlert(d,c,lang("friend_18"),nil,lang("friend_19"),lang("friend_20"))
end
S[7229]=function(a)
local b,c,d=SuperMapTimeUtil:getcountDown(true)
if d-g.timeManager:getServerTime()<0 then
if a.timeId then
g.timerManager:removeTimer(a.timeId)
a.timeId=nil
end
end
if a.curPhase~=b then
a.curPhase=b
a:refreshUI()
end
local e=g.timeUtil:getDayTimeStringBySecond(d-g.timeManager:getServerTime(),true)
a.countdown:setText(string.format("%s%s",SuperMapConst.COMPETITION_PHASE_DES[a.curPhase].dec,e))
end
S[7230]=function(a)local b=os.clock()if not a._lastBagUpdClock or(b-a._lastBagUpdClock)>=.2 then a._lastBagUpdClock=b a:updateRedPoint()elseif not a._bagUpdTimer and g.timerManager then a._bagUpdTimer=g.timerManager:addTimer(.2,nil,function()a._bagUpdTimer=nil a._lastBagUpdClock=os.clock()if a.panel and not(tolua and tolua.isnull and tolua.isnull(a.panel))and a.item then a:updateRedPoint()end end,1)end end
S[7231]=function(a)
local b={}
b["Button_confirm"]=function()a:shopBuy()end
b["Button_cancel"]=function()a:close()end
b["Image_choose"]=function()a:choose(not a._choose)end
b["Button_add10"]=function(...)a:addTen()end
b["Button_reduce10"]=function(...)a:reduceTen()end
b["Button_min"]=function(...)a:min()end
b["Button_max"]=function(...)a:max()end
return b
end
S[7232]=function(a)
local b={}
b["Button_refresh"]=function()a:refreshReward()end
b["Button_start"]=function()a:departTreasureCart()end
b["Button_chooseBg"]=function()a:setCostType(1)end
b["Button_chooseBg2"]=function()a:setCostType(2)end
b["Button_close"]=function()a:setChooseBgState(false)end
b["Button_open"]=function()a:setChooseBgState(true)end
b["Image_chooseBg"]=function()a:setChooseBgState(not a.isShowChoose)end
return b
end
S[7233]=function(a)
local b={}
b["Image_icon_left"]=function(...)
if a.userSelfInfo.BaseUserInfo.Uid==a.moreDto["left"].cg_uid then
return
end
g.moduleManager.open(g.panelNameConst.superMapRanklistInfoPanel,a.moreDto["left"])
end
b["Image_icon_right"]=function(...)
if not a.moreDto["right"]or a.userSelfInfo.BaseUserInfo.Uid==a.moreDto["right"].cg_uid then
return
end
g.moduleManager.open(g.panelNameConst.superMapRanklistInfoPanel,a.moreDto["right"])
end
return b
end
S[7234]=function(a,b)
a._attrPanel=Layout:create()
a._attrPanel:setSize(a.panel_attr:getSize())
for c,d in ipairs(b)do
local e=a:createLabel(d[1],d[2])
e:setPosition(ccp(10+((c+1)%2)*160,a.panel_attr:getSize().height-30*math.ceil(c/2)))
a._attrPanel:addChild(e)
end
a.panel_attr:addChild(a._attrPanel)
end
S[7235]=function(a,b)
table.sort(b,function(a,b)
local c=a:getHeroInfo()
local d=b:getHeroInfo()
if c and d==nil then
return true
elseif c==nil and d then
return false
end
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality>b.dbItem.quality
end
if a.reinforce_level~=b.reinforce_level then
return a.reinforce_level>b.reinforce_level
end
if a.templateId~=b.templateId then
return a.templateId<b.templateId
end
end
)
end
S[7236]=function(a,b)
if not b then
return
end
if not g.mainData.legionCrossServerData:getGuildID()then
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return
end
local c=g.databaseManager.clanCrossServerReader:getAllSchedule()
local d=g.mainData.legionCrossServerData:getGuildProgress()
local e=c[b]
local f=g.mainData.legionCrossServerData:checkBuildBoxIsGeted(b)
if f then
g.alertSuspend:showAlert(lang("legion_get_progress_boxreward"))
return
elseif d>=e then
return true
else
g.alertSuspend:showAlert(lang("legion_less_progress"))
return
end
end
S[7237]=function(a,b)
local c,d,e=a._majorHero:getExpInfo()
d=d+b
local f=g.databaseManager.currentConfigReader:currentVersionlvLimit()
while true do
if c>=f then
c=f
break
end
if d>=e then
d=d-e
c=c+1
e=a._majorHero:getLevelTotalExp(c)
else
break
end
end
a._expProCell:playExpProgressMotion({
level=c,
percent=math.floor(d/e*100),
endCb=function()a:_allMotionEnd()end,
})
end
S[7238]=function(a,b,c)
g.assetManager:loadRes(ASTROLABE_EFFECT_URL_1)
g.assetManager:loadRes(ASTROLABE_EFFECT_URL_2)
g.assetManager:loadRes(ASTROLABE_EFFECT_URL_3)
g.assetManager:loadRes(ASTROLABE_EFFECT_URL_4)
g.assetManager:loadRes(ASTROLABE_EFFECT_URL_5)
g.assetManager:loadRes(ASTROLABE_EFFECT_URL_7)
g.assetManager:loadRes(ASTROLABE_EFFECT_URL_8)
g.assetManager:loadRes(ASTROLABE_EFFECT_URL_9)
g.assetManager:loadRes(ASTROLABE_EFFECT_URL_10)
g.assetManager:loadRes(ASTROLABE_EFFECT_URL_11)
g.assetManager:loadRes(ASTROLABE_EFFECT_URL_12)
g.assetManager:loadRes(tianmingjiesuoTX)
a._isTheLastStar=nil
super.ctor(a,b)
end
S[7239]=function(a,b,c)
super.ctor(a)
a._data=c
a._proxy=AventureProxy:ins()
a._buy_position=a._data["buy_position"]or{}
local d=a._data["buy_times"]or 0
local e=a._data["aventure_id"]
a._aventure_reader=g.databaseManager.discoverAventureReader:getDiscoverAventureById(e)
local f=g.databaseManager.discoverAventureReader:getAventureBoxNumber(e)
a._left_buy_num=f-d
a._have_buy=d
a:initLayout()
a:updateBuyNum(1)
a:setOutSideClose(true)
end
S[7240]=function(a,b,c)
super.ctor(a)
a.itemId=c.id
a.proxy=GoldShopProxy:ins()
a.proxy:checkDataAvialable(function(...)
local b=false
for c,d in pairs(g.mainData.shopGoldData.shopItemsMap)do
if d.itemData and d.itemData.templateId==a.itemId then
a.currentItem=d
b=true
break
end
end
if not b then Logger.showFatal("钻石商店没有该物品id"..a.itemId)end
a.proxy.currentItem=a.currentItem
a:init()
end)
end
S[7241]=function(a,b,c)
local d=nil
local e=nil
if a._cellType==1 then
d=a._listViewAdapter:getCellByCellTypeFromPool("WorldChampionZhuweiCell")
elseif a._cellType==2 then
d=a._listViewAdapter:getCellByCellTypeFromPool("WorldChampionMySupportCell")
end
if d~=nil then
return d
end
if a._cellType==1 then
d=WorldChampionZhuweiCell:new()
d:setCellType("WorldChampionZhuweiCell")
d.supportCb=function(b)a:_supportByIndex(b)end
elseif a._cellType==2 then
d=WorldChampionMySupportCell:new()
d:setCellType("WorldChampionMySupportCell")
end
return d
end
S[7242]=function(a)
a._centerPath,a._worldPath=a._targetBuilder:build(a.path)
if a._centerPath then
for b,c in ipairs(a._centerPath)do
print(string.format("self._centerPath[%d]: x=%s, y=%s",b,tostring(c.x),tostring(c.y)))
end
end
if a._worldPath then
for d,e in ipairs(a._worldPath)do
print(string.format("self._worldPath[%d]: x=%s, y=%s",d,tostring(e.x),tostring(e.y)))
end
end
a._pathSize=#a._worldPath
end
S[7243]=function(a)
a.proxy:readMapToTmp()
if a._type==DecomposeConst.BUTTON_REFINERY_ARM or a._type==DecomposeConst.BUTTON_REFINERY_HERO
or a._type==DecomposeConst.BUTTON_COMPOSE_TREASURE or a._type==DecomposeConst.BUTTON_REFINERY_AWAKE
or a._type==DecomposeConst.BUTTON_REFINERY_PET or a._type==DecomposeConst.BUTTON_REFINERY_GOD
or a._type==DecomposeConst.BUTTON_REFINERY_GOD_ANIMAL or a._type==DecomposeConst.BUTTON_REFINERY_BROCHURE or a._type==DecomposeConst.BUTTON_REFINERY_YANWU then
g.moduleManager.open(g.panelNameConst.refinerySelectPanel,a._type)
else
g.moduleManager.open(g.panelNameConst.rebornSelectPanel,a._type)
end
end
S[7244]=function(a)
a.redPoints={}
local b=a.redPoints
local c=g.mainData.playerTitleData.redPoints.playerTitle
for d=1,3 do
b[d]=AdRpNode:new()
b[d]:setLeafCheckCallback(
function()
local b=false
for c,e in ipairs(a.typeMap[d])do
local f=a.titleData[e]
if(f.data>=1)and f.time==0 then
b=true
break
end
end
return b
end
)
c:addChild(b[d])
end
end
S[7245]=function(a)
if a._isAotoWash then
g.alertSuspend:showAlert(lang("translate_3907"))
return
end
if a.haveHighQuality then
local b={
cancelCb=nil,
sureCb=function()
a._proxy:soulStoneXiLian(a._item,nil)
end,
tip1=lang("translate_3685"),
tip2="",
spendNum=0,title=lang("friend_20"),
cancelBtnText=lang("friend_19"),
sureBtnText=lang("friend_18")}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,b)
else
a._proxy:soulStoneXiLian(a._item,nil)
end
end
S[7246]=function(a)
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_67,true)==false)then
return
end
if(a.current_id==g.mainData.userdata.dress_id)then
g.alertSuspend:showAlert(lang("hero_fashion_3"))
return
end
local b=function()
for b,c in ipairs(a.item_list)do
c:setEquip()
end
a.button_equip_looks:setVisible(false)
g.alertSuspend:showAlert(lang("hero_fashion_4"))
AudioEngine.playEffectByID(428)
end
a.proxy:sendSet(a.current_id,b)
end
S[7247]=function(a)
local b=BaseAttrItem:new()
local c={}
if a.techDto:isUpgradeMaxLv()then
c=a._proxy:getMaxStarChangeListData(a.techDto)
else
c=a._proxy:getStarChangeListData(a.techDto)
end
if next(c)~=nil then
b:setData(c,a.techDto:isUpgradeMaxLv())
a:pushBackItem(b)
end
local d=a.techDto:getGiftData()
if next(d)then
local e=GiftAttrItem:new()
e:setData(d)
a:pushBackItem(e)
end
end
S[7248]=function(a)
local b=a._curQualityHasNum+1
if a._attrLock~=-1 then
local c=a._washData[a._attrLock]
if c.att_quality and c.att_quality>=a._qualityLock then
b=b-1
end
else
local d=false
local e=false
for f,g in pairs(a._washData)do
if g.isOpen then
if g.att_quality then
if g.att_quality<a._qualityLock then
d=true
break
end
else
e=true
end
end
end
if not d and not e then
b=b-1
end
end
return b
end
S[7249]=function(a)
local b=a:_getDb()
a:setAnchorPoint(ccp(0.5,0.5))
local c,d=a:getPosition()
if(b.offset and b.offset[1]and not g.util:isEmpty(b.offset[1]))then
a:setPositionX(c+b.offset[1][1])
a:setPositionY(d+b.offset[1][2])
end
if(b.flip_horizontal==1)then
a:setFlipX(true)
else
a:setFlipX(false)
end
end
S[7250]=function(a,b)if a.currentPosition==b then return end a:slotClear()a.currentPosition=b local c=g.mainData.heroFormationData.position[b]if c then a.heroInfo=g.mainData.herosData:getHeroInfo(c)local d=g.mainData.heroFormationData:getArmInfo(a.currentPosition).armingDetail for e=1,SLOT_NUM do local f=slot2Arm[e]local h=d[tostring(f)]if h then a:slotAddArm(e,h)end a:checkSlot(e,h)end end end
S[7251]=function(a,b)local c=a.select_attr_index local d=a.proxy.heroWashConfig["lucky_reward_limit"..c]local e=a.proxy.heroWashConfig["lucky_reward_threshold_value"..c]local f=a.proxy:isLuckyEnough(a.select_attr_index,b)g.moduleManager.open(g.panelNameConst.heroWashLuckyRewardTipsPanel,{available=f,lucky=d[b],star=e[b],cb=function()a.proxy:heroWashGetBox(a.heroInfo,a.select_attr_index,b,function()a:onGetBox()end)end})end
S[7252]=function(a,b)
local c={}
if b:isUpgradeMaxLv()then
return c
end
local d=b.dbData["skill_prerequisites".. 1]
if d[1]==0 then return c end
table.sort(d,function(a,b)
return a[1]<b[1]
end)
for e,f in ipairs(d)do
local g=1
local h=a:getTechInfoById(f[1])
if h.curLevel<f[2]then
g=0
end
table.insert(c,g)
end
return c
end
S[7253]=function(a,b,c)
local d=g.mainData.bagData:getItemByTempId(b)
if not d then
return 0
end
local e=0
for f,h in pairs(d)do
local i=h["progress_level"]
local j=h["reinforce_level"]
local k=true
if c and c["id"]==h["id"]then
k=false
end
if k then
local l=h:isReinforced()
local m=h:isProgressed()
if l or m then
k=false
end
end
if k then
e=e+1
end
end
return e
end
S[7254]=function(a,b,c,d)
local e=g.databaseManager.heroReader:getRowById(b)
if d then
local f=g.databaseManager.fashionReader:getRowById(d)
return f["head_pic"][e.sex]
elseif c and c>0 then
local h=g.databaseManager.heroDressReader:getRowById(c)
return h["head_pic"]
else
local i=math.floor(b/1000)
if i==0 then
return e["head_pic"]
elseif i==1 then
return e["awake_head_pic"]
elseif i==2 then
return e["head_pic"]
end
end
end
S[7255]=function(a,b,c,d)local e={}e.fightReport=b local f=g.mainData.herosData:getMajorHeroInfo()e.myInfo={name=g.mainData.userdata.uname,fc=g.mainData.userdata.fc,htid=g.mainData.userdata.utid,quality=f:getQuality()}e.oppoInfo={name=d.uname,fc=d.fight_force,htid=d.utid,quality=d.quality}g.battleManager:creatFight(g.fightConst.COPY_FRIEND,e)end
S[7256]=function(a,b,c,d,e)local f=b:getContentSize().width local h=(e-1)*(f/12)local i={"public_icon_star1","public_icon_star2","public_icon_star3","public_icon_star4"}local j=ImageView:create()j:setAnchorPoint(ccp(.5,0))j:setPosition(ccp(f/2+(c-1)*30-h,0))j:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,i[d]))b:addChild(j)end
S[7257]=function(a)a.isPaly=true a.Image_bg:stopAllActions()AudioEngine.playEffectByID(1000017)g.uiEffectUtil:playArmatureOnce("clanContend_jibai",nil,ccp(-10,0),1,a.Image_bg,0)g.uiEffectUtil:playScaleToAndFadeInThenScaleTo(a.Image_bg,1,8,.1,1.1,15,1)g.uiEffectUtil:playScaleToAndFadeOutThenScaleTo(a.Image_bg,70,75,1,1.1,84,0)g.util:performWithDelay(a.Image_bg,function()a.isPaly=false a:palyNext()end,1.2)end
S[7258]=function(a)
a.panel=g.baseJsonUI:new("UI_arm_colorGold_attr2")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
for b=1,8 do
a["_lblLevel"..b]=a.panel:getUIByName("Label_attr_name"..b)
a["_lblItemName"..b]=a.panel:getUIByName("Label_attr_before"..b)
a["_lblNum"..b]=a.panel:getUIByName("Label_attr_after"..b)
end
a._lblItemName9=a.panel:getUIByName("Label_attr_before9")
a._lblNum9=a.panel:getUIByName("Label_attr_afte9")
end
S[7259]=function(a)
a.panel=g.baseJsonUI:new("UI_jewel_darkGold_attr2")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
for b=1,8 do
a["_lblLevel"..b]=a.panel:getUIByName("Label_attr_name"..b)
a["_lblItemName"..b]=a.panel:getUIByName("Label_attr_before"..b)
a["_lblNum"..b]=a.panel:getUIByName("Label_attr_after"..b)
end
a._lblItemName9=a.panel:getUIByName("Label_attr_before9")
a._lblNum9=a.panel:getUIByName("Label_attr_afte9")
end
S[7260]=function(a)
a.panel=g.baseJsonUI:new("UI_jewel_purpleGold_attr2")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
for b=1,8 do
a["_lblLevel"..b]=a.panel:getUIByName("Label_attr_name"..b)
a["_lblItemName"..b]=a.panel:getUIByName("Label_attr_before"..b)
a["_lblNum"..b]=a.panel:getUIByName("Label_attr_after"..b)
end
a._lblItemName9=a.panel:getUIByName("Label_attr_before9")
a._lblNum9=a.panel:getUIByName("Label_attr_afte9")
end
S[7261]=function(a)
a:clearCells()
a._listview_left:removeAllItems()
a._listview_right:removeAllItems()
for b,c in ipairs(a:getDataByType(1))do
local d=StatisticsCell1:new()
d:setData(c)
table.insert(a.cell_tb,d)
a._listview_left:pushBackCustomItem(d)
end
for e,f in ipairs(a:getDataByType(2))do
local g=StatisticsCell2:new()
g:setData(f)
table.insert(a.cell_tb,g)
a._listview_right:pushBackCustomItem(g)
end
end
S[7262]=function(a)
if a.arm.colorGoldRoute>0 then
local b=lang("translate_3124")
local c=NAME[a.arm.colorGoldRoute]
a.labelDes:setText(string.format(b,c))
local d=g.mainData.userdata.currentConfig.colorgold_reset
a.labelGold:setText(d)
a.panelCost:setVisible(true)
elseif a.colorGoldRoute then
local e=lang("translate_2822")
local f=NAME[a.colorGoldRoute]
a.labelDes:setText(string.format(e,f))
a.panelCost:setVisible(false)
end
end
S[7263]=function(a)
local b=function()
local b=function()g.moduleManager.open(g.panelNameConst.armToRedOkPanel,{arm=a.arm,id_before=a.id_before})end
a.proxy:sendToRedAwake(a.arm,function()b()a:close()end)
end
if(a.arm.progress_level>a.proxy.redJewel_progress_lv_init)then
g.moduleManager.open(g.panelNameConst.awakeToRedRecoveryPanel,{arm=a.arm,redJewel_progress_lv_init=a.proxy.redJewel_progress_lv_init,callback=b})
else
b()
end
end
S[7264]=function(a)
local b=""
local c=a:getCurPhases()
local d,e=a:getRoundAndBeiginTime()
if c[4]==1 and d>1 then
local f=e+(config.week_battle_day[1]-7)*SECONEDS_DAY
f=g.timeUtil:getDateByTime(f)
b=string.format("%s.%s",f.month,f.day)
end
if c[4]>1 and c[4]<=a:getTotalSession()then
b=a:getPageData()[c[4]-1]
end
return b
end
S[7265]=function(a,b)if a._is_play_effect then return end if not a._lst_send_success or not a._bag_is_update then return end if a._arm:isReinforceLimit()then g.alertSuspend:showAlert(lang"arm_strength_limit_level_tip")return end local c=a:getMaterialSlot(b)if c._data then a:removeMateril(c._data,b)c:removeContent()a:refreshStrengthButton()else a:clearMaterial()local d=function()a:addMateril()end g.moduleManager.open(g.panelNameConst.baoWuMaterial,{a._arm,d})end end
S[7266]=function(a,b)
local c,d=b.BuildId,b.GuildId
local e,f=a.userData:getAttackerAndDefanceQuene(c,d)
local g,h={},{}
for i=1,2 do
if e and e[i]then
local j={buildInfo=b,user=e[i]}
table.insert(g,j)
end
if f and f[i]then
local k={buildInfo=b,user=f[i]}
table.insert(h,k)
end
end
return g,h
end
S[7267]=function(a,b)local c=true if FormationUtil:isFormationHaveArmToFit()then a._formationTipLbl:setText(lang"shen_56")elseif g.mainData.heroFormationData:isHavePartnerToOn()or g.mainData.heroFormationData:isHavePositionToOn()then a._formationTipLbl:setText(lang"shen_57")else c=false end a._formationTipImg:setVisible(c)if not c then if b==nil then local d=g.mainRedPointManager:checkRedPointTypeById(g.menuConst.MAIN_MENU_ZHENRONG)b=d.isShow or false end a._redPointFormation:setVisible(b)else a._redPointFormation:setVisible(false)end end
S[7268]=function(a,b,c)
if b==nil or#b==0 then
return
end
for d=#b,1,-1 do
if type(b[d])=="table"then
a:clearWidgetTable(b[d],c)
else
if c then
c(b[d])
else
if b[d]and b[d].dispose then
b[d]:dispose()
end
if b[d]and b[d].removeFromParentAndCleanup then
b[d]:removeFromParentAndCleanup(true)
end
end
b[d]=nil
end
end
end
S[7269]=function(a,b,c)
local d=b.dbItem
a.imgFrame:loadTexture(ColorMap[b.dbItem.quality])
a.imgFrameBg:loadTexture(ColorMap2[b.dbItem.quality])
if d["effect_down"]then
end
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,d["big_pic"]))
a.label_name:setText(d.name)
a:addSkill()
a.lbSkill:setText(b:getSkillDes())
if d["effect_up"]then
end
a.item=b
a.info=d
end
S[7270]=function(a,b,c)
local d=function()
if b then
b(c)
end
end
if ArmConst.isTreasure(a.arm_type)then
a:createArmature("wujiangshengji_shengji_up",a._layer_icon,ccp(0,-140),2,d)
a:createArmature("wujiangshengji_shengji_down",a._layer_icon,ccp(0,-110),0)
else
a:createArmature("wujiangshengji_shengji_up",a._layer_icon,ccp(0,-140),2,d)
a:createArmature("wujiangshengji_shengji_down",a._layer_icon,ccp(0,-110),0)
end
end
S[7271]=function(a)a._arm=nil a._proxy=nil a._max_matrial_num=nil a._matrial_temp=nil a._is_animation=nil a._is_animation=nil a._is_play_effect=nil a._lst_send_success=nil a._bag_is_update=nil a._quick_levelup=nil a:removeNoter()a:stopAnimation()a:playPlusAction(false)if a._list_adapter then a._list_adapter:dispose()end a._list_adapter=nil if a._progress_adapter then a._progress_adapter:dispose()end a._progress_adapter=nil a.panel:removeFromParentAndCleanup(true)super.dispose(a)end
S[7272]=function(a)
a.panel=g.baseJsonUI:new("UI_TKCeremony_buyExp_cell")
a:setSize(a.panel:getSize())
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.nameLab=a.panel:getUIByName("Label_name")
a.expDesLab=a.panel:getUIByName("Label_expDes")
a.expandBtn=a.panel:getUIByName("Button_expend")
a.panel:getUIByName("Button_expend"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
end
S[7273]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_ListView_rank_cell")
a:addChild(a.panel)
a.lable_rank=a.panel:getUIByName("Label_place_num")
a.image_place=a.panel:getUIByName("Image_place_1")
a.lable_name=a.panel:getUIByName("Label_name")
a.lable_num=a.panel:getUIByName("Label_num")
a.image_Icon=a.panel:getUIByName("Image_iconBg")
a.image_choose=a.panel:getUIByName("Image_choose")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[7274]=function(a)
if a.record["type"]==g.heroUnionConst.UNION_TYPE_HERO_CONDITION then
a:setState(HeroUtil:getHeroUnionState(a.record))
else
local b=true
for c,d in pairs(a.icon_list)do
local e=g.mainData.heroFormationData.unionMap[c]
if(e==nil)then
d:setOpacity(150)
b=false
local f=g.mainData.herosData:getHtidNum(c)
if(f>0)then
d:setOpacity(255)
end
else
d:setOpacity(255)
end
end
a:setState(b)
end
end
S[7275]=function(a)local b={}b.Image_cost1=function()a:mSlotHandler(1)end b.Image_cost2=function()a:mSlotHandler(2)end b.Image_cost3=function()a:mSlotHandler(3)end b.Image_cost4=function()a:mSlotHandler(4)end b.Image_cost5=function()a:mSlotHandler(5)end b.Button_strength=function()a:onButtonStrengthHandler()end b.Button_autoAdd=function()a:autoAddMaterial()end b.Button_quickLevelup=function()a:quickLevelup()end return b end
S[7276]=function(a,b)
local c=b
local d,e
if c.x==0 then d=0 else d=c.x/math.abs(c.x)end
if c.y==0 then e=0 else e=c.y/math.abs(c.y)end
c=ccp(math.abs(c.x)*(-d),math.abs(c.y)*(-e))
c=ccp(c.x/a.scaFactor,c.y/a.scaFactor)
return c
end
S[7277]=function(a,b,c)super.setData(a,b,c)a._info=b a._data=b.shop_item if a._data and a._data.gid==nil then a._data.gid=a._data.dbShopItemId end a:setCellInfo()a:initSelected()a:updatePage()local d=a._data:getCanBuyNum()if d==-1 then a.label_buyNum:setVisible(false)else a.label_buyNum:setVisible(true)a.label_buyNum:setText(string.format(lang"translate_2082",d))end end
S[7278]=function(a,b,c,d,e,f)local g=CCArmature:create(c)local h=g:getAnimation()local i=false h:setMovementEventCallFunc(function(a,b)if tonumber(b)==1 and(not i)then h:play(e,-1,-1,1)i=true if f then f()end end end)h:play(d,-1,-1,0)g:setPosition(ccp(a._starImg:getPosition()))b:addNode(g)end
S[7279]=function(a,b,c,d,e,f,g)
if b and c then
d=d or ccp(0,0)
e=e or 0
g=g or 1
local h=CCArmature:create(b)
h:setPosition(d)
c:addNode(h,e)
local i=h:getAnimation()
i:setSpeedScale(g)
i:playWithIndex(0)
i:setMovementEventCallFunc(function(a,b,c)
if 1==b then
h:removeFromParentAndCleanup(true)
if f then
f()
end
end
end)
return h
end
end
S[7280]=function(a)
a._layout=g.baseJsonUI:new("UI_Tips_Item")
a:addChild(a._layout)
a:setOutSideClose(true)
a._img_icon=a._layout:getUIByName("Image_icon")
a._lb_name=a._layout:getUIByName("Label_name")
a._lb_own=a._layout:getUIByName("Label_own")
a._lb_num=a._layout:getUIByName("Label_ownNum")
a._lb_info=a._layout:getUIByName("Label_describe")
a._lb_title=a._layout:getUIByName("Label_title")
a._lb_title:setText(lang("translate_4137"))
a._layout:setTouchEnabled(false)
end
S[7281]=function(a)
a:_clearTimer()
for b,c in pairs(a.qualityEffectList)do
g.assetManager:removeRes("common/"..c)
end
g.assetManager:removeRes("common/shuaiyinTX_zbbg")
g.assetManager:removeRes("common/halidom_idle_slot_effect")
g.assetManager:removeRes("common/frame_9")
g.assetManager:removeRes("common/frame_10")
g.assetManager:removeRes("common/frame_11")
g.assetManager:removeRes("common/frame_12")
g.assetManager:removeRes("common/frame_13")
a.proxy=nil
a:removeSlot()
a:removeNoter()
a:removeBindable()
a.bag_listViewAdapter:dispose()
super.dispose(a)
end
S[7282]=function(a)super.ctor(a)a._item=g.baseJsonUI:new"UI_cuplicate_saoDangTotal"a:addChild(a._item)a._expNumLbl=a._item:getUIByName"Label_exp"a._copperNumLbl=a._item:getUIByName"Label_copper"a._noDropLbl=a._item:getUIByName"Label_noItem"a._titleMotionContainer=a._item:getUIByName"Image_title"a._bgImg=a._item:getUIByName"Image_bg"a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._item:getUIByName"ListView_21",DropItemCell_sweep,80,20)a._copperNumLbl:setText"0"a._noDropLbl:setText(lang"shen_62")end
S[7283]=function(a)
if a.activityPanels[a.curActivityId]then
a.curActivity=a.activityPanels[a.curActivityId]
a.curActivity:setVisible(true)
if a.curActivity.refreshUI then
a.curActivity:refreshUI()
end
else
local b=a.proxy:getCurActivityByKey(a.curActivityId)
if not b then
g.alertSuspend:showAlert(lang("translate_4204"))
return
end
a.curActivity=b:new(a.curActivityId,{parent=a})
a.panel_show:addChild(a.curActivity)
a.activityPanels[a.curActivityId]=a.curActivity
end
end
S[7284]=function(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT then
if a.itemInfo.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_ORANGE and a.itemInfo.dbItem.type==6 then
local b={}
b.type=g.modelConst.MT_NORMALEFFECT
b.motion_id="peishiTX_lh_fazhen_down"
b.path="treasure/"
a.effectTreasureSpriteDown=g.actionDisplayManager:getActionSprite(b)
a:addNode(a.effectTreasureSpriteDown)
a.effectTreasureSpriteDown:setPosition(ccp(0,-110))
a.effectTreasureSpriteDown:play()
end
end
end
S[7285]=function(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT then
if a.itemInfo.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_ORANGE and a.itemInfo.dbItem.type==6 then
local b={}
b.type=g.modelConst.MT_NORMALEFFECT
b.motion_id="peishiTX_lh_fazhen_up"
b.path="treasure/"
a.effectTreasureSpriteUp=g.actionDisplayManager:getActionSprite(b)
a:addNode(a.effectTreasureSpriteUp)
a.effectTreasureSpriteUp:setPosition(ccp(0,-150))
a.effectTreasureSpriteUp:play()
end
end
end
S[7286]=function(a)local b={}b.Button_add=function()a:onButtonChg(1)end b.Button_add10=function()a:onButtonChg(10)end b.Button_max=function()a:onButtonChgMax()end b.Button_reduce=function()a:onButtonChg(-1)end b.Button_reduce10=function()a:onButtonChg(-10)end b.Button_min=function()a:onButtonChgMin()end b.Button_cancel=function()a:onButtonCancel()end b.Button_confirm=function()a:onButtonConfirm()end return b end
S[7287]=function(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_achievement_finish"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_auto"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_gift"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_item1"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_item2"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_item3"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_effect1"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_effect2"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_effect3"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Button_yulan"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[7288]=function(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_achievement_finish"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_auto"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_yulan"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_item1"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_item2"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_item3"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_effect1"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_effect2"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_effect3"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Button_type"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[7289]=function(a)
local b={}
for c=1,6 do
local d=a:getHeroInfo(c)
if(d)then
local e=d["record"]["union_hero_id"]
if(#e>0)then
local f=ListViewTitleDto:new()
f:setData(d["record"]["name"])
table.insert(b,f)
for g=1,#e do
table.insert(b,{["id"]=e[g],["heroInfo"]=d,["isAttrMode"]=a.isAttrMode})
end
end
end
end
return b
end
S[7290]=function(a,b)
table.sort(b,function(a,b)
local c=a:isComposeArm()
local d=b:isComposeArm()
if c==true and d==false then
return true
elseif c==false and d==true then
return false
end
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality>b.dbItem.quality
end
if a.num~=b.num then
return a.num>b.num
end
if a.templateId~=b.templateId then
return a.templateId<b.templateId
end
end
)
end
S[7291]=function(a,b)
local c=b.data.refreshType
local d=b.data.type
if c=="auto"then
if a.buyPanel then
g.moduleManager.close(a.buyPanel)
end
elseif c=="ok"then
if d==g.shopConst.SHOP_REFRESH_TYPE_MONEY then
g.spendManager:spendByInfo(a.coin_type,a.currentGold)
elseif d==g.shopConst.SHOP_REFRESH_TYPE_ITEM then
a._isCheckItem=true
elseif d==g.shopConst.SHOP_REFRESH_TYPE_ADD_FREE then
a:_initFree()
end
end
AudioEngine.playEffectByID(g.soundConst.SOUND_CHANGE_PAGE_BTN)
a:listview_update()
a:_updateHasNum()
end
S[7292]=function(a,b,c,d)for e,f in ipairs(b)do f:removeFromParentAndCleanup(true)end local h="baowuhecheng_baoguang_down"local i=CCArmature:create(h)i.name=h i:setPosition(c)a:addNode(i)local j="baowuhecheng_baoguang_up"local k=CCArmature:create(j)k.name=j k:setPosition(c)a:addNode(k)local l=function()d()end g.util:armaturesPlayBackCall({i,k},l)AudioEngine.playEffectByID(g.soundConst.SOUND_TX_BAOWUJINGLIAN)end
S[7293]=function(a)
a._allSkillItem={}
local b=g.mainData.hunshiTechData:getAllTechDto()
local c=a["Image_skill1"]:getSize().width
local d,e=-a["Image_skill1"]:getSize().width/2,-a["Image_skill1"]:getSize().height/2
for f,h in pairs(b)do
local i=HunshiTechCell:new(h)
i:setPosition(ccp(d,e))
a._allSkillItem[#a._allSkillItem+1]=i
a["Image_skill"..f]:addChild(i)
end
end
S[7294]=function(a)
a.btnItem:setTitleText(lang("bag_button_item"))
a.btnItem:setTag(BagConsts.BUTTONITEM)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.btnItem]=function()a:onBtnCallback()end
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.btnItem)
end
S[7295]=function(a)
if a.effectSpriteDown then
UIEffectUtil:playFloat(a.effectSpriteDown,ccp(0,-10),ccp(0,10),1)
end
if a.effectSpriteUp then
UIEffectUtil:playFloat(a.effectSpriteUp,ccp(0,-10),ccp(0,10),1)
end
if a.spine_other then
UIEffectUtil:playFloat(a.spine_other,ccp(0,-10),ccp(0,10),1)
end
UIEffectUtil:playFloat(a.icon,ccp(0,-10),ccp(0,10),1)
end
S[7296]=function(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_ARM or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_FRAGMENT then
local b
local c
if a.itemInfo.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then
b="anjinzhuangbeiTX_tongyong3"
c=ccp(0,0)
else
return
end
local d={}
d.type=g.modelConst.MT_NORMALEFFECT
d.motion_id=b
d.path="common/"
a.effectTreasureSpriteDownDown=g.actionDisplayManager:getActionSprite(d)
a:addNode(a.effectTreasureSpriteDownDown)
a.effectTreasureSpriteDownDown:setPosition(c)
a.effectTreasureSpriteDownDown:play()
end
end
S[7297]=function(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then
local b
if a.itemInfo.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_RED then
b="jinnangTX_tongyong_down"
elseif a.itemInfo.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_ORANGE then
b="jinnangTX_tongyong_cheng_down"
else
return
end
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=b
c.path="Brochure/"
a.effectTreasureSpriteDown=g.actionDisplayManager:getActionSprite(c)
a:addNode(a.effectTreasureSpriteDown)
a.effectTreasureSpriteDown:play()
end
end
S[7298]=function(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then
local b
if a.itemInfo.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_RED then
b="jinnangTX_tongyong_up"
elseif a.itemInfo.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_ORANGE then
b="jinnangTX_tongyong_cheng_up"
else
return
end
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=b
c.path="Brochure/"
a.effectTreasureSpriteUp=g.actionDisplayManager:getActionSprite(c)
a:addNode(a.effectTreasureSpriteUp)
a.effectTreasureSpriteUp:play()
end
end
S[7299]=function(a)local b=NormalCopyInfoSprite a._copyChapterDto=g.databaseManager.copyChapterReader:getCopyChapterInfoById(a._copyDto.chapterId)if a._copyChapterDto.copyType==CopyConsts.COPY_TYPE_2 then b=EliteCopyInfoSprite end a._infoSp=b:new()a._infoSpPanel:addChild(a._infoSp)local c=function()a:_formationBtnHandler()end local d=function()a:_sweep10()end local e=function()a:_fightHandler()end local f=function()a:_resetAtkNum()end a._infoSp:regBtnCb(c,d,e,f)end
S[7300]=function(a)
local b=a._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId
local c=a.itemData.BuildId
if a.isConnect~=0 and b~=a.itemData.BuildId then
local d,e=a._proxy:getSelfIsFight()
if a.baseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK and not d then
local f=function(b)
if b.MarchNeedSec and b.MarchNeedSec~=0 then
a.Label_time:setText(g.timeUtil:getTimeString(b.MarchNeedSec))
end
end
a._proxy:sendGetMarchTime(c,f)
end
end
end
S[7301]=function(a)
local b=a:getComposeTreasure()
local c={}
for d,e in ipairs(b)do
local f=e.dbItem.quality
if a:checkComposeQuality(f)then
if c[f]==nil then
c[f]={}
end
table.insert(c[f],e)
end
end
for g,h in ipairsByKey(toarray(c))do
if#h>=5 then
local i={}
for j=1,5 do
table.insert(i,h[j])
end
return i
end
end
return{}
end
S[7302]=function(a)
local b=lang("ui_4195")
a.Label_info:setColor(ccc3(244,0,0))
if a.itemData:isOccupied()then
local c=a.guildsData:getGuildInfoById(a.itemData.GuildId)
local d=c.GuildName or""
local e=c.ServerId%10000 or""
b=string.format("%s[s%s]",d,e)
if a.itemData.GuildId==a.userData.userSelfInfo.BaseUserInfo.GuildId then
a.Label_info:setColor(ccc3(60,205,70))
end
end
a.Label_info:setText(b)
end
S[7303]=function(a,b)a.attr_index=b a:updateAttrItem()a:updateUseRes()local c=string.format(lang"ui_2074",a.proxy.godArm_realwash_config.wash_max_star[a.attr_index],a.proxy.godArm_realwash_config.godarm_attr_name[a.attr_index])a.label_desc1:setText(c)local d=a.item:isOpenRealWashAttr(b)a.button_wash:setTouchEnabled(d)if d then g.util:shader(a.button_wash,0,true)else g.util:shader(a.button_wash,1,true)end a:updateOneKeyIndex()end
S[7304]=function(a,b)
if not b then
a:clearBuildingArmature()
a._lastArmatureName=b
return
end
if a._lastArmatureName==b then
return
end
a._lastArmatureName=b
a:clearBuildingArmature()
local c=a._buildingImg:getSize()
local d=ccp(c.width*.5,c.height*.5)
b=string.format("fubenjianzhu_%s",b)
a._buildingArmature=CCArmature:create(b)
a._buildingImg:addNode(a._buildingArmature)
local e=a._buildingArmature:getAnimation()
e:play(b)
a._buildingArmature:setPosition(d)
end
S[7305]=function(a,b,c)
super.setData(a,b)
a.data=b
a.image_choose:setVisible(c%2==0)
a.lable_fighting:setText(g.util.dealNumToWanStr(tonumber(a.data.fight_force)))
local d=string.format("<tp=2,c=dc3737,>%s@|<tp=2,c=9c7d43,>[@|<tp=2,c=9c7d43,>s%d@|<tp=2,c=9c7d43,>]@|",a.data.guild_name,a.data.guild_sid%10000)
a:_createTitle(a.lable_name,d)
local e=tonumber(a.data.guild_icon or 0)
local f=g.databaseManager.clanIconReader:getIconPathById(e)
a.image_Icon:loadTexture(f)
end
S[7306]=function(a,b,c,d,e,f)
local h=#b
for i,j in ipairs(b)do
j:setOpacity(0)
end
local k=1
local l=f or 19/60
local m=c or ccp(561,367)
local n=nil
n=function()
if h<k then
if e then e()end
else
a:_moveRewardMotion(k,b[k],m,d,l,n)
k=k+1
end
end
g.util:performWithDelay(b[k],n,0.1)
end
S[7307]=function(a)
a:removeHeadImage()
local b=g.mainData.herosData:getMajorHeroInfo():getQuality()
local c=g.mainData.userdata.dress_id
local d=g.mainData.userdata.avatar_id or 0
local e=g.mainData.playerTitleData:getMyTitle()or 0
a._img_head=HeadIcon:new()
local f={
utid=g.mainData.userdata.utid,
size=80,
quality=b,
fashionId=c,
frameId=d,
title_id=e,
}
a._img_head:setData(f)
a._img_icon:addChild(a._img_head)
end
S[7308]=function(a)
if a._data then
local b=a._data["att_name"]
local c=a._data["att_num"]
local d=a._data["add_value"]
if b then
local e=g.databaseManager.affixReader:getAffixNameById(b)
a._lb_att_name:setText(e.."：")
else
a._lb_att_name:setText(" ")
end
if c then
a._lb_att_num:setText(tostring(c))
else
a._lb_att_num:setText(" ")
end
if d then
a._lb_add_att:setText("+"..tostring(d))
else
a._lb_add_att:setText(" ")
end
end
end
S[7309]=function(a)
local b=a._heroDto:getMotionId()
if a._showMontionId and a._showMontionId==b then return end
a:_removeHeroView()
a:_loadHeroRes(b)
local c={type=g.modelConst.MT_NPC,
motion_id=b,
npcData={}
}
a.armature=g.actionDisplayManager:creatActionSprite(c)
if a._heroDto.isNpc then
a.armature:setScale(1)
else
local d=g.databaseManager.chickenConfigReader:getDbByKey("scale")or 1000
a.armature:setScale(d/1000)
end
a.Panel_hero:addNode(a.armature)
end
S[7310]=function(a,b)
a._container:removeAllChildrenWithCleanup(true)
local c=#b
local d=0
local e=50
for f=c,1,-1 do
local g=string.format("<tp=1,c=ecd7b7,fs=22,>%s@|",b[f])
local h=a:_creatLabelDes(g)
a._container:addChild(h)
d=d+h:getTextHeight()+7
h:setPosition(ccp(e-15,d))
end
d=d+3
local i=0
a:setSize(CCSize(a.panel:getSize().width,d+i))
end
S[7311]=function(a,b)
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
a._panel_icon:addChild(a._icon)
end
S[7312]=function(a,b)
local c,d=0,0
local e=a:getRedIdAndGoldIdByCompositId(b)
for f,h in ipairs(e)do
for i,j in pairs(a.bagGodAnimalMap)do
if j.dbItem.id==h then
if not(j:isReinforced()or j:isProgressed())then
c=c+1
else
d=d+1
end
end
end
for k,l in ipairs(g.mainData.heroFormationData:getAllGodAnimals())do
if l.dbItem.id==h then
d=d+1
end
end
end
return c,d
end
S[7313]=function(a,b)
local c=true
if FormationUtil:isFormationHaveArmToFit()then
a._formationTipLbl:setText(lang("shen_56"))
elseif g.mainData.heroFormationData:isHavePartnerToOn()or g.mainData.heroFormationData:isHavePositionToOn()then
a._formationTipLbl:setText(lang("shen_57"))
else
c=false
end
a._formationTipImg:setVisible(c)
if not c then
if b==nil then
local d=g.mainRedPointManager:checkRedPointTypeById(g.menuConst.MAIN_MENU_ZHENRONG)
b=d.isShow or false
end
a._redPointFormation:setVisible(b)
else
a._redPointFormation:setVisible(false)
end
end
S[7314]=function(a,b,c,d,e)
if(b=="ok")then
local f=g.mainData.heroFormationData:getBuddyLevel(d)
local h,i=AttrCalculateUtil:getTotalFc()
g.mainData.heroFormationData:setBuddyLevel(d,f+1)
local j,k=AttrCalculateUtil:getTotalFc()
local l=AttrCalculateUtil:getAttrMapDis(i,k,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=l,["gap"]=-50})
FormationTipUtil:showFcTip()
if(e)then
e()
end
end
end
S[7315]=function(a,...)
a._morale=0
a._purpleGoldMorale=0
a._dirty=true
a.allGiftTb={}
for b,c in ipairs(g.databaseManager.moraleGiftReader:getAllIds())do
a.allGiftTb[c]=g.databaseManager.moraleGiftReader:getRowById(c)
end
a.allPurpleGoldGiftTb={}
for d,e in ipairs(g.databaseManager.purpleGoldMoraleGiftReader:getAllIds())do
a.allPurpleGoldGiftTb[e]=g.databaseManager.purpleGoldMoraleGiftReader:getRowById(e)
end
a.giftTb={}
a.purpleGoldGiftTb={}
a.giftAttrMap={}
end
S[7316]=function(a)
super.update(a)
local b=a:getItemData()
if(b)then
local c=b.attrMap
local d=b.progressAttrMap
local e=b.attrRate
local f=g.databaseManager.affixReader
for h=1,4 do
local i=c[h][1]
local j=b.server_attr_map[i]or 0
a.baseAttr[h]:setText(math.floor(j))
a.rateAdd[h]:setText(string.format("%d(%d%%)",math.floor(j*e),e*100))
end
end
end
S[7317]=function(a)local b=g.mainData.userdata.currentConfig.pet_gold_number local c={}c.arm=a.arm c.attr_before=a.attrMap_before_temp c.attr_after=a.attrMap_after_temp c.id_before=a.arm.dbItem.before_gold or a.arm.dbItem.id c.callback=function()if not a.arm:isGoldMax()then a:setCanOperate(true)end end if a.arm.gold_rank==b[1]then c.skill_id=a.arm.dbItem.gold_skill end g.moduleManager.open(g.panelNameConst.armGoldOkPanel,c)end
S[7318]=function(a)local b=function()AudioEngine.playEffectByID(428)g.alertSuspend:showAlert(lang"translate_1205")a.lb_challengeNum:setText(string.format("%s",a.proxy:getCanAttackTimes()))end if a.proxy:getLeftBuyTimes()==0 then g.alertSuspend:showAlert(lang"translate_1206")else if a.proxy:getLeftBuyTimes()>0 then g.moduleManager.open(g.panelNameConst.babelTowerAttackBuyPanelNew,{sureCb=b})else g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang"translate_1207",tip2=lang"shen_4"})end end end
S[7319]=function(a,b)
if a.currentClass==BagConsts.BUTTONFRAGMENT or a.currentClass==BagConsts.BUTTONAWAKEFRAGMENT or a.currentClass==BagConsts.BUTTONTREASUREFRAGMENT
or a.currentClass==BagConsts.BUTTONPETFRAGMENT or a.currentClass==BagConsts.BUTTONITEM or a.currentClass==BagConsts.BUTTONGODFRAGMENT
or a.currentClass==BagConsts.BUTTONGODANIMALFRAGMENT or a.currentClass==BagConsts.BUTTONBROCHUREFRAGMENT or a.currentClass==BagConsts.BUTTONBINGFURAGMENT then
a:refineryArmFragmentInterFace(b)
elseif a.currentClass==BagConsts.BUTTONSOULFRAGMENT then
a:refineryHeroFragmentInterFace(b)
elseif a.currentClass==BagConsts.BUTTONHEROLEGEND or a.currentClass==BagConsts.BUTTONHEROLEGENDFRAGMENT then
a:refineryHeroLegend(b)
end
end
S[7320]=function(a,b)
local c=nil
local d=g.mainData.heroFormationData
local e=g.mainData.bagData:getEquipsTemp()
local f=d.position[b]
local h=(f and tonumber(f)~=0)and d:getHeroInfo(b)or nil
if(h)then
c=a:getPositionArmRpState(d:getArmInfo(b),h)or a:isHeroCanLevelUp(h)or a:isHeroCanProgress(h)
c=c or a:getFashionState(b)or a:getHeroSkinState(h)
else
c=a:_getPositionHaveHeroToFit(b)
end
return c
end
S[7321]=function(a,b)
local c={}
local d=g.mainData.petBookData:getOutput(4)/10000
if d>0 then
for e,f in ipairs(b)do
if f[1]==g.priceTypeConst.TOWER_COIN then
table.insert(c,{f[1],f[2],math.floor(f[3]*(1+d))})
else
table.insert(c,f)
end
end
else
c=b
end
if g.mainData.activityBackData:isBackOpen()then
return a:getAddBackReward(c)
end
return c
end
S[7322]=function(a,b,c)
local d=1
local e=CCLabelTTF:create("","",22)
e:setColor(ccc3(0xce,0xba,0xad))
e:ignoreAnchorPointForPosition(false)
e:setAnchorPoint(ccp(0,0))
e:setPositionX(0)
e:setHorizontalAlignment(kCCTextAlignmentLeft)
e:setVerticalAlignment(kCCTextAlignmentCenter)
e:setString(SoulStoneConst.QUALITY_COLOR[b.quality]..":"..b.per)
local f=Layout:create()
f:setSize(CCSizeMake(200,30))
f.num=d
f:addNode(e)
return f
end
S[7323]=function(a,b,c,d)local e=g.richTextConst local f={}local h={}h.text=b h.color=ccc3(g.qualityColourConst.getColourByQualityId(c))table.insert(f,h)local i={type=2,fontSize=22,color=ccc3(0xff,0xc8,0x5c),isStroke=true,StrokeSize=1,StrokeColor=ccc3(0,0,0)}local j=g.richTextUtil:createRichTextFromTable(f,nil,i)j:setAnchorPoint(ccp(0,.5))return j end
S[7324]=function(a)a._is_play_effect=nil if not tolua.isnull(a.greatSealBg)then a.greatSealBg:dispose()a.greatSealBg:removeFromParentAndCleanup(true)a.greatSealBg=nil end a:removeNoter()a:removeRes()if a._resourcesUI then a._resourcesUI:dispose()a._resourcesUI=nil end a.currentAdapterClass=nil a.uiAdapter=nil for b,c in pairs(a.adapterInsMap)do c:dispose()end a.adapterInsMap=nil if a._effect_util then a._effect_util:dispose()a._effect_util=nil end a.proxy=nil end
S[7325]=function(a)a.panel_compose:setVisible(not a.item.isActivate)a.panel_strength:setVisible(a.item.isActivate)local b=g.mainData.bagData:getNumByTempId(a.item.dbItem.fragment_id[1][1])if a.item.isActivate then a.lb_fragment:setText(b)return end local c=a.item.dbItem.fragment_id[1][2]local d=b>=c a.image_red:setVisible(d)a.lb_bar:setText(b.."/"..c)a.bar:setPercent(b/c*100)end
S[7326]=function(a)
if a._template_id then
a:clearArmature()
local b=g.databaseManager.heroReader:getInfoById(a._template_id)
local c=tonumber(b["country"])
a._hero_motion_id="diaochan"
local d=b["name"]
a._lb_name:setText(d)
g.assetManager:loadRoleRes(a._hero_motion_id)
a._hero_armature=CCArmature:create(a._hero_motion_id)
local e=ccp(125,100)
a._hero_armature:setPosition(e)
a._hero_armature:getAnimation():play(g.fightConst.STAND_)
a._panel:addNode(a._hero_armature)
end
end
S[7327]=function(a)
local b,c,d=a:getReinforceExp()
if(b>=a:getReinforceMax())then
return false,"level_limit"
end
local e=true
local f=d-c
local h=0
for i=1,#a.dbItem.goup_item do
local j=a.dbItem.goup_item[i]
local k=g.mainData.bagData:getNumByTempId(j)
local l=g.itemFactory:getRecord(j)
h=h+l["enhance_provide_exp"]*k
end
if(1>h)then
if e then
return false,"no_item"
else
return true
end
end
return true
end
S[7328]=function(a)local b=a._arm:getProgressMax()local c=a._cur_level+1 local d=a._cur_level.."/"..b a._lb_level:setText(d)if a._cur_level>=b then a._lb_next_level:setColor(ccc3(255,0,0))a._lb_next_level:setText(lang"arm_limit_level")else local e=c.."/"..b a._lb_next_level:setText(e)end local f=a._cur_exp.."/"..a._max_exp a._progress_bar:setPercent(a._cur_exp/a._max_exp*100)a._lb_exp:setText(f)end
S[7329]=function(a)
local b=a.proxy:getMaked()
for c,d in pairs(b)do
if d==a.login_num then
a.Button_get:setVisible(false)
a.icon:setVisible(true)
return
end
end
a.icon:setVisible(false)
a.Button_get:setVisible(true)
local e=a.proxy:getMonthSignNum()
if a.login_num<=e then
g.util:shader(a.Button_get,0)
a.Button_get:setTouchEnabled(true)
else
g.util:shader(a.Button_get,1)
a.Button_get:setTouchEnabled(false)
end
end
S[7330]=function(a,b)
a._group=b
a._heroList=a._proxy:getHerosOf32ByGroup(b)
a._heroHeadItemMap=a._heroHeadItemMap or{}
a._heroDtoMap={}
for c=1,11 do
local d=a._heroHeadItemMap[c]
if not d then
d=WorldChampionHeroHeadItem:new()
a._heroNodes[c]:addChild(d)
a._heroHeadItemMap[c]=d
end
d:setVisible(true)
local e=a:_getHeroDataByPos(c)
a._heroDtoMap[c]=e
d:setData(e,c,"fightItemTag32")
end
a:_freshLine()
end
S[7331]=function(a,b)
table.sort(b,function(a,b)
local c=a.isProtagonist
local d=b.isProtagonist
if c==true and d==false then
return true
elseif c==false and d==true then
return false
end
if a.record.init_quality~=b.record.init_quality then
return a.record.init_quality>b.record.init_quality
end
if a.evolve_level~=b.evolve_level then
return a.evolve_level>b.evolve_level
end
if a.level~=b.level then
return a.level>b.level
end
return a.htid>b.htid
end
)
end
S[7332]=function(a,b)
table.sort(b,function(b,c)
local d=a:getGreatSealDataById(b)
local e=a:getGreatSealDataById(c)
local f=d:getHeroInfo()
local g=e:getHeroInfo()
if f and g==nil then
return true
elseif f==nil and g then
return false
end
if d.dbItem.quality~=e.dbItem.quality then
return d.dbItem.quality>e.dbItem.quality
end
if d.dbItem.id~=e.dbItem.id then
return d.dbItem.id<e.dbItem.id
end
end
)
end
S[7333]=function(a,b,c)if c then a._matrial_temp=b or{}else a._matrial_temp={}for d,e in pairs(a._proxy.baoWuMatrialMap)do for f=1,e do table.insert(a._matrial_temp,d)end end table.sort(a._matrial_temp,a._proxy.sortTreasures)end for g,h in pairs(a._matrial_temp)do local i=a:getMaterialSlot(g)i:addContent(h)a:setMaterialCloseVisible(g,true)end a:calculateMaterilCost()a:setAttr()a:refreshStrengthButton()end
S[7334]=function(a,b,c,d)
local e={}
e["fightReport"]=b
local f=g.mainData.herosData:getMajorHeroInfo()
e["myInfo"]={name=g.mainData.userdata.uname,
fc=g.mainData.userdata.fc,
htid=g.mainData.userdata.utid,
quality=f:getQuality()
}
e["oppoInfo"]={name=d["uname"],
fc=d["fight_force"],
htid=d["utid"],
quality=d["quality"]
}
g.battleManager:creatFight(g.fightConst.COPY_FRIEND,e)
end
S[7335]=function(a)
a._image_display:loadTexture(string.format("%s%s.png",g.resPathConst.GameImage,a.data.collection_image))
if a.data.fashion_id then
a:refreshFashionUI()
elseif a.data.godanimal_id then
a:refreshGodAnimalUI()
elseif a.data.godarm_id then
a:refreshGodArmUI()
elseif a.data.dress_id then
a:refreshDressUI()
elseif a.data.halidom_id then
a:refreshHalidomUI()
elseif a.data.dressHero_id then
a:refreshPierreUI()
elseif a.data.ploy_id then
a:refreshPloyUI()
elseif a.data.topanimal_id then
a:refreshTopAnimalUI()
end
end
S[7336]=function(a)
a.panel_rank=a.layout:getUIByName("Panel_rank")
a.ListView_rank=a.layout:getUIByName("ListView_rank")
a._listViewRankAdapter=ListViewWithBaseCellAdapter:new()
a._listViewRankAdapter:regUI(a.ListView_rank,SuperMapRankcell,71,0,1,726,0)
a.panel_opponent=a.layout:getUIByName("Panel_opponent")
a.ListView_opponent=a.layout:getUIByName("ListView_opponent")
a._listViewOpponentAdapter=ListViewWithBaseCellAdapter:new()
a._listViewOpponentAdapter:regUI(a.ListView_opponent,SuperMapOpponentcell,71,0,1,726,0)
a.label_epponent=a.layout:getUIByName("Label_epponent")
end
S[7337]=function(a)
local b=a.proxy:getTaskDataByTaskId(a.data["id"])
a.Image_received:setVisible(false)
a.Button_battle:setVisible(true)
if b[2]~=0 then
a.Button_battle:setVisible(false)
a.Image_received:setVisible(true)
elseif b[1]>=a.data["num"]and b[2]==0 then
a.Button_battle:setTouchEnabled(true)
g.util:shader(a.Button_battle,0,true)
else
a.Button_battle:setTouchEnabled(false)
g.util:shader(a.Button_battle,1,true)
end
end
S[7338]=function(a)
local b={}
b["Button_baoming"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_fight"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_shuoming"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_liucheng"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_rewardPreview"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_iconBg"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhanbao"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_onHook"]=g.soundConst.SOUND_UI_NORMAL_CLICK
for c=1,5 do
b[string.format("Button_week_%d",c)]=g.soundConst.SOUND_UI_NORMAL_CLICK
end
return b
end
S[7339]=function(a,b)
table.sort(b,function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality<b.dbItem.quality
end
if a.item_class~=b.item_class then
return a.item_class<b.item_class
end
if a.progress_level~=b.progress_level then
return a.progress_level<b.progress_level
end
if a.star_level~=b.star_level then
return a.star_level<b.star_level
end
if a.reinforce_level~=b.reinforce_level then
return a.reinforce_level<b.reinforce_level
end
return a.templateId<b.templateId
end
)
end
S[7340]=function(a,b)
table.sort(b,function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality>b.dbItem.quality
end
if a.item_class~=b.item_class then
return a.item_class>b.item_class
end
if a.progress_level~=b.progress_level then
return a.progress_level>b.progress_level
end
if a.star_level~=b.star_level then
return a.star_level>b.star_level
end
if a.reinforce_level~=b.reinforce_level then
return a.reinforce_level>b.reinforce_level
end
return a.templateId>b.templateId
end
)
end
S[7341]=function(a,b)
local c=g.mainData.userdata.currentConfig["jewel_gold_number"]
local d=nil
if c[1]==b then
if a.arm:isGoldMax()then
d=a.arm["dbItem"]["union_hero"]
else
local e=g.itemFactory:getRecord(a.arm["dbItem"]["gold_id"])
d=e["union_hero"]
end
end
local f={b,a.arm.giftMap_gold[b]}
g.moduleManager.open(g.panelNameConst.armGoldAttrPanel,{rank=b,arm=a.arm,gold_gift=f,gold_union=d})
end
S[7342]=function(a,b)
local c=g.mainData.userdata.currentConfig["pet_darkGold_number"]
local d=nil
if c[1]==b then
if a.arm:isDarkGoldMax()then
d=a.arm["dbItem"]["darkGold_union"]
else
local e=g.itemFactory:getRecord(a.arm["dbItem"]["darkGold_id"])
d=e["darkGold_union"]
end
end
local f={b,a.arm.giftMap_darkGold[b]}
g.moduleManager.open(g.panelNameConst.armDarkGoldAttrPanel,{rank=b,arm=a.arm,darkGold_gift=f,darkGold_union=d})
end
S[7343]=function(a,b)
local c=g.mainData.userdata.currentConfig["treasure_darkGold_number"]
local d=nil
if c[1]==b then
if a.arm:isDarkGoldMax()then
d=a.arm["dbItem"]["darkGold_union"]
else
local e=g.itemFactory:getRecord(a.arm["dbItem"]["darkGold_id"])
d=e["darkGold_union"]
end
end
local f={b,a.arm.giftMap_darkGold[b]}
g.moduleManager.open(g.panelNameConst.armDarkGoldAttrPanel,{rank=b,arm=a.arm,darkGold_gift=f,darkGold_union=d})
end
S[7344]=function(a,b,c)if g.mainData.friendData:checkFriendLimit()then g.alertSuspend:showAlert(lang"friend_32",0,2)return end if g.mainData.friendData:checkFriendByUid(b)then g.alertSuspend:showAlert(lang"friend_37",0,2)return end if g.mainData.friendData:checkBlackListByUid(b)then g.alertSuspend:showAlert(lang"friend_38",0,2)return end local d=function(b,d)a:onRequestFriend(b,d,c)end g.network:sendMsg(g.netConst.CS_FRIEND_REQUESTFRIEND,d,{b})end
S[7345]=function(a)
a._is_play_effect=nil
if not tolua.isnull(a.ployBg)then
a.ployBg:dispose()
a.ployBg:removeFromParentAndCleanup(true)
a.ployBg=nil
end
a:removeNoter()
a:removeRes()
if(a._resourcesUI)then
a._resourcesUI:dispose()
a._resourcesUI=nil
end
a.currentAdapterClass=nil
a.uiAdapter=nil
for b,c in pairs(a.adapterInsMap)do
c:dispose()
end
a.adapterInsMap=nil
if a._effect_util then
a._effect_util:dispose()
a._effect_util=nil
end
a.proxy=nil
end
S[7346]=function(a)
a.attrs={}
for b=1,30 do
a.attrs[b]=0
end
local c=1
for d,e in ipairs(a.record["attribute_init"])do
local f,g=e[1],e[2]
a.attrs[f]=g*c
end
for h,i in ipairs(a.record["attribute_grow"])do
local j,k=i[1],i[2]
local l=a.attrs[j]
a.attrs[j]=l+k*(a.level-1)
end
end
S[7347]=function(a,b)
a.record=b
a:addMonster(b.monster)
local c=a.proxy:getCurHpById(a.record.id)
local d=a.proxy:getMaxHpById(a.record.id)
a.hp=math.ceil(c/d*100)
a._bar:setPercent(a.hp)
a.Label_hpNum:setText(a.hp.."%")
if c<=0 then
a.Image_progressBg:setVisible(false)
a.Panel_seal:setVisible(true)
a.heroSprite:setGray(false)
a.heroSprite:stop()
a:creatLessTime()
end
end
S[7348]=function(a,b)
a.tabIndex=b
a._listViewAdapter:regCellCreater(a._cellBenefitCreater,a)
if b==1 then
a.attQuene,a.defQuene=a._proxy:getAttackerAndDefanceQuene(a.itemData)
a._listViewAdapter:resetData(a.attQuene)
elseif b==2 then
a.attQuene,a.defQuene=a._proxy:getAttackerAndDefanceQuene(a.itemData)
a._listViewAdapter:resetData(a.defQuene)
else
a.fightQuene=a._proxy:getBuildFightQuene(a.itemData)
a._listViewAdapter:regCellCreater(a._battleCellBenefitCreater,a)
a._listViewAdapter:resetData(a.fightQuene)
end
end
S[7349]=function(a,b)
if a.itemIcon==nil then
a.itemIcon=BaseItemIcon:new()
a.itemIcon:setItemInfo(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
a.itemIcon:setPosition(ccp(a.img_icon:getPositionX(),a.img_icon:getPositionY()))
a.itemIcon:showNewTip()
a:addChild(a.itemIcon)
a.itemIcon:setTouchEnabled(true)
a.itemIcon:addTouchEventListener(function(b,c)a:iconSelected(b,c)end)
else
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
a:addItemIcon(b)
end
end
S[7350]=function(a,b)
if a.itemIcon==nil then
a.itemIcon=SoulStoneItemIcon:new()
a.itemIcon:setItemInfo(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
a.itemIcon:setPosition(ccp(a.img_icon:getPositionX(),a.img_icon:getPositionY()))
a.itemIcon:showNewTip()
a:addChild(a.itemIcon)
a.itemIcon:setTouchEnabled(true)
a.itemIcon:addTouchEventListener(function(b,c)a:iconSelected(b,c)end)
else
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
a:addItemIcon(b)
end
end
S[7351]=function(a,b)
local c,d,e=b:getReinforceExp()
if(c>=b:getReinforceMax())then
return false,"level_limit"
end
local f=true
local h=e-d
local i=0
for j=1,4 do
local k=a.expItemList[j]
local l=g.mainData.bagData:getNumByTempId(k)
if l~=0 then
f=false
end
local m=ItemFactory:getRecord(k)
i=i+m["enhance_provide_exp"]*l
end
if(h>i)then
if f then
return false,"no_item"
else
return true
end
end
return true
end
S[7352]=function(a,b,c)
super.ctor(a)
a.itemId=c.id
a.callback=c.callback
a.isFlag=c.isFlag
a.proxy=GoldShopProxy:ins()
a.proxy:checkDataAvialable(function(...)
local b=false
for c,d in pairs(g.mainData.shopGoldData.shopItemsMap)do
if d.itemData.templateId==a.itemId then
a.currentItem=d
b=true
break
end
end
if not b then Logger.showFatal("钻石商店没有该物品id"..a.itemId)end
a.proxy.currentItem=a.currentItem
a:init()
end)
end
S[7353]=function(a,b,c)
super.setData(a,b,c)
a._heroDto=b
a._index=c
if a._heroDto.serverId~=0 then
local d=g.util:getPlatformNameByID_2(a._heroDto.serverId)
a.Label_rival_name:setText(a._heroDto.name..d)
else
a.Label_rival_name:setText(a._heroDto.name)
end
if a._heroDto.isWin then
a.Image_state:loadTexture(string.format("%spublic_word_sheng.png",g.resPathConst.PublicWordSource))
else
a.Image_state:loadTexture(string.format("%spublic_word_bai.png",g.resPathConst.PublicWordSource))
end
end
S[7354]=function(a,b,c)
local d=a.monsterSp:getParent():convertToWorldSpace(ccp(a.monsterSp:getPosition()))
local e=a.monsterSp:getMonsterSize()
local f={}
f.x1=d.x-e.width/2
f.x2=d.x+e.width/2
f.y1=d.y-e.height/2
f.y2=d.y+e.height/2
local g=f.x1<b and f.x2>b and f.y1<c and f.y2>c
return g
end
S[7355]=function(a,b,c)
local d=b:getSoulStoneInfo()
local e=c:getSoulStoneInfo()
local f=d:getItem(1)
local g=e:getItem(1)
if(not f and not g)or(f and g)then
return
end
if d then
local h=require("game.modules.heroSoulStone.SoulStoneProxy"):ins():checkCanAddSoulStone(c.htid)or false
if not h then
d:removeAllItem()
end
end
if e then
local i=require("game.modules.heroSoulStone.SoulStoneProxy"):ins():checkCanAddSoulStone(b.htid)or false
if not i then
e:removeAllItem()
end
end
end
S[7356]=function(a)a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))local b={[a.btnWashNormal]=5,[a.btnWashPro]=5}a.tabButtons:setTouchBeginSoundMap(b)local c={}c[a.btnWashNormal]=function()a:onBtnNormal()end c[a.btnWashPro]=function()a:onBtnPro()end a.tabButtons:setButtons(c)end
S[7357]=function(a)
a:setItemSlotTipShow(false)
a:setPanelClick(true)
if a.data.isOpen then
if a.data.attr_id then
a:setTipShow(false)
a:setQualityColor()
a:setDesc()
a:setPanelClick(false,a.data.attr_lock)
else
a:setTipShow(true,lang("ui_4468"))
end
elseif a.data.unlockNum then
a:setTipShow(true,string.format(lang("translate_3689"),a.data.unlockNum-a.data.curWashNum))
elseif a.data.itemSlotInfo then
a:setTipShow(true,"")
a:setItemSlotTipShow(true)
end
end
S[7358]=function(a)
super.ctor(a)
a.proxy=BabelTowerScoreProxy:ins()
a.panel=g.baseJsonUI:new("UI_babelTower_reward_cell")
a.lb_name=a.panel:getUIByName("Label_name")
a.listview=a.panel:getUIByName("ListView_reward")
a.bt_buy=a.panel:getUIByName("Button_buy")
a.img_pass=a.panel:getUIByName("Image_pass")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:_initListView()
end
S[7359]=function(a)
if a._panelType and a._panelType=="all_platform"then
local b,c,d=a.friendData["server_id"],a.friendData["pid"],a.friendData["uid"]
g.network:sendMsg("top.getWorldFormation",function(a,b)
local c=HeroFormationInfo:new()
c:init(a)
FormationProxy:ins().heroFormationInfo=c
g.moduleManager.open(g.sceneNameConst.formationSceneOther,{["ban_touch_all"]=true},true)
end,{b,c,d})
else
FormationProxy:ins():sendGetOtherPositionInfo(a.friendData["uid"])
end
end
S[7360]=function(a)
if(a.calculateFlag==true)then
local b=a.ployItemMap
local c={}
for d,e in ipairs(b)do
if e.isActivate then
g.attrUtil:combineAttrs(c,e.attrMap)
end
end
a.attrs=c
a.calculateFlag=false
a.attrMapShow=g.attrUtil:getAttrList(a.attrs)
local f=a.sortTable
table.sort(a.attrMapShow,function(a,b)
return(f[a[1]]or 100)<(f[b[1]]or 100)
end)
end
return a.attrs
end
S[7361]=function(a)
local b="baoxiangTX"
a._boxArmature=CCArmature:create(b)
a._boxArmaturePanel:addNode(a._boxArmature)
local c=a._boxArmature:getAnimation()
c:play(b)
a._boxArmature:setPosition(ccp(50,50))
local d=Layout:create()
d:setSize(CCSize(100,100))
d:setTouchEnabled(true)
d:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_DIANJIBAOXIANG)
elseif c==TOUCH_EVENT_ENDED then
a:_boxHandler()
end
end)
a._boxArmaturePanel:addChild(d)
end
S[7362]=function(a)
local b="baoxiangTX"
a._boxArmature=CCArmature:create(b)
a._boxArmaturePanel:addNode(a._boxArmature)
local c=a._boxArmature:getAnimation()
c:play(b)
a._boxArmature:setPosition(ccp(50,50))
local d=Layout:create()
d:setSize(CCSize(100,100))
d:setTouchEnabled(true)
d:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_DIANJIBAOXIANG)
elseif c==TOUCH_EVENT_ENDED then
a:boxHandler()
end
end)
a._boxArmaturePanel:addChild(d)
end
S[7363]=function(a,b)
if((b:getCanBuyNum()==-1 or b:getCanBuyNum()>0)and a.canBuy==true)or a._goVip then
a.bt_buy:setTouchEnabled(true)
a.bt_exchange:setTouchEnabled(true)
g.util:shader(a.bt_buy,0,true)
g.util:shader(a.bt_exchange,0,true)
else
a.bt_buy:setTouchEnabled(false)
a.bt_exchange:setTouchEnabled(false)
g.util:shader(a.bt_buy,1,true)
g.util:shader(a.bt_exchange,1,true)
end
end
S[7364]=function(a,b)
local c=function()
a:setBtnState()
if b==nil then
g.rewardManager:addRewardsByFixTb(a.rewards,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.rewards)
else
g.rewardManager:addRewardsByFixTb({a.rewards[b]},false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{a.rewards[b]})
end
end
if b==nil then
a.proxy:getReward(a.day,nil,c)
else
a.proxy:getReward(a.day,b-1,c)
end
end
S[7365]=function(a,b,c,d,e)
local f=MenuButtonDto:new()
f:setData(b)
local h=a:getBtnByName(f["btnName"],b)
a.menuTab[f["btnName"]]=h
h:setPosition(c)
local i=g.mainRedPointManager:checkRedPointTypeById(f["btnName"])
h:showRedPoint(i["isShow"])
h:showNewTips(i["isNew"])
h:playEffectBtnByState(i["isOpen"])
h:setSecondaryListCb(function(b)a:openSecondaryList(b)end)
table.insert(d,h)
e:addChild(h)
end
S[7366]=function(a)
if(a.progress_record and a.progress_record["progress_item_cost"][2])then
local b=a.progress_record["progress_item_cost"][2][1]
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=b})
elseif a.progress_record["progress_new_item_id"]and#a.progress_record["progress_new_item_id"]>0 then
local c,d=a.progress_record["progress_new_item_id"][1][1],a.progress_record["progress_new_item_id"][1][2]
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=c})
end
end
S[7367]=function(a)
local b=g.mainData.userdata.destiny
local c=0
if not b or b==-1 then
b=1001
c=1
local d=g.databaseManager.astrolabeReader:getAstrolabeDto(b)
if d.changeHeroQuality>0 then
return c,d.changeHeroQuality
end
b=d.backId
else
local e=g.databaseManager.astrolabeReader:getAstrolabeDto(b)
b=e.backId
end
while b do
local f=g.databaseManager.astrolabeReader:getAstrolabeDto(b)
c=c+1
if f.changeHeroQuality>0 then
return c,f.changeHeroQuality
else
b=f.backId
end
end
return 0
end
S[7368]=function(a)
local b={}
for c,d in ipairs(a:getPet())do
if(d:isReinforced()or d:isProgressed()or d.break_level>0)and d.dbItem.quality>g.itemQualityConst.ITEN_QUALITY_GREEN then
if d.dbItem.befor_id then
local e=g.databaseManager.currentConfigReader:getConfig()
local f=e["pet_upgrade_limit1"][3][1]
local h=e["pet_upgrade_limit1"][3][2]
table.insert(b,d)
else
table.insert(b,d)
end
end
end
a:sortPetItemHeighten(b)
return b
end
S[7369]=function(a,b)
local c=a:createLayer()
local d=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_6,false)
c:addChild(d)
d:setBgVisible(false)
local e=Label:create()
e:setAnchorPoint(CCPoint(0,0));
e:setFontSize(22)
e:setColor(ccc3(0xbf,0xa2,0x75));
local f=a.coef[b[1]]or 0
e:setText(b[3]+f)
e:setPosition(ccp(42,5))
c:addChild(e)
return c
end
S[7370]=function(a,b)
local c=b.data.refreshType
local d=b.data.type
if c=="auto"then
if a.buyPanel then
g.moduleManager.close(a.buyPanel)
end
elseif c=="ok"then
if d==g.shopConst.SHOP_REFRESH_TYPE_MONEY then
g.spendManager:spendByInfo(a.coin_type,a.currentGold)
elseif d==g.shopConst.SHOP_REFRESH_TYPE_ITEM then
a._isCheckItem=true
end
end
AudioEngine.playEffectByID(g.soundConst.SOUND_CHANGE_PAGE_BTN)
a._listViewAdapter:resetData(a.proxy:getGoodItemsByType(g.shopConst.COUNTRY_1))
a:_startMotion(a._listViewAdapter)
a:_updateHasNum()
end
S[7371]=function(a,b)
local c=g.databaseManager.copyReader:getCopyInfoById(b)
local d=c.chapterId
local e=a:getChapterInfoById(d)
if e then
if e:checkStronghIsPass(b)then
return true
else
local f=c.require_strongh_id
if f and#f>0 then
for h,i in pairs(f)do
local j=g.databaseManager.copyReader:getRowById(i)
local k=j["at_copy_id"]
local l=a:getChapterInfoById(k)
if l then
if not l:checkStronghIsPass(i)then
return false
end
else
return false
end
end
return true
else
return true
end
end
end
end
S[7372]=function(a,b,c)
if b and c then
local d=a:getRowById(b)
local e=d["progress_item_cost"]
local f=d["progress_item_cost_number"]
if e and f then
local g={}
for h=1,c do
local i=e[h]or{}
local j=f[h]or{}
for k,l in ipairs(i)do
local m=j[k]
if m and m>0 then
if not g[l]then
g[l]=0
end
g[l]=g[l]+m
end
end
end
return g
end
end
end
S[7373]=function(a)
a.attr_show_map={}
local b={}
for c,d in ipairs(a.attrMap)do
local e,f=d[1],d[2]
a.attr_show_map[c]={e,f}
b[e]=c
end
for g,h in pairs(a.gift_attrMap)do
local i=b[g]
if(i)then
local j=a.attr_show_map[i]
j[2]=j[2]+h
else
table.insert(a.attr_show_map,{g,h})
b[g]=#a.attr_show_map
end
end
end
S[7374]=function(a)
a.getIcon:setVisible(false)
a.Button_recieve:setVisible(true)
local b=a.proxy:getGotRewards()
local c=a.proxy:getRechargeNumGold()
if b[tostring(a.recharge)]then
a.Button_recieve:setVisible(false)
a.Button_recharge:setVisible(false)
a.getIcon:setVisible(true)
elseif c<a.recharge then
a.Button_recieve:setVisible(false)
a.Button_recharge:setVisible(true)
else
a.Button_recieve:setTouchEnabled(true)
g.util:shader(a.Button_recieve,0,true)
a.Button_recharge:setVisible(false)
end
end
S[7375]=function(a)
a.panel=g.baseJsonUI:new("UI_TKCeremony_main_cell_item")
a:addChild(a.panel)
a.image_bg=a.panel:getUIByName("Image_bg")
a.image_zhezhao=a.panel:getUIByName("Image_common_zhezhao")
a.image_gou=a.panel:getUIByName("Image_gou")
a.image_lock=a.panel:getUIByName("Image_lock")
local b=g.priceTypeConst.getIconWidthByType(g.priceTypeConst.TYPE_4)
a.rewardEffect=UIEffectUtil:playArmature("suimosongliTX_fangkuang",nil,ccp(b/2,b/2),0,a.image_bg:getParent(),1,nil,nil,b/80)
end
S[7376]=function(a)
a.panel_des:setVisible(true)
a:clearIcon()
g.moduleManager.close(g.panelNameConst.rebornSelectPanel)
local b=a.proxy:getSelectedItemsTb()[1]
a:addIcon(b)
if a.proxy.currentSelectedType==DecomposeConst.HERO then
a:checkMoney(b.record.hero_renascence_cost)
elseif g.itemFactory:getItemTypeByTid(b.dbItem.id)==g.itemConsts.ITEM_TYPE_AWAKE and b:isUpPurpleGold()then
local c=g.itemFactory:getRecord(b.dbItem.after_purpleGold)
a:checkMoney(c.equip_renascence_cost)
else
a:checkMoney(b.dbItem.equip_renascence_cost)
end
end
S[7377]=function(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_greatSeal_list_cell")
a.img_choose=a.panel:getUIByName("Image_select")
a.img_red=a.panel:getUIByName("Image_red")
a.img_slot=a.panel:getUIByName("Image_slot")
a.img_equip=a.panel:getUIByName("Image_2")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.img_choose:setVisible(false)
a.img_red:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[7378]=function(a)
super.ctor(a)
a.proxy=SuperMapMapProxy:ins()
a.iconPath={}
a.iconPath[g.superMapConst.MAP_ACT_INFO.ENEMYATTACK_TYPE]={"clanContend_zhandou","clanContend_qianwang"}
a.iconPath[g.superMapConst.MAP_ACT_INFO.REVIVING_TYPE]={"clanContend_qita","clanContend_zhushou"}
a.iconPath[g.superMapConst.MAP_ACT_INFO.BATTLE_TYPE]={"clanContend_zhandou","clanContend_qianjin"}
a.iconPath[g.superMapConst.MAP_ACT_INFO.MARCH_TYPE]={"clanContend_xingjunzhong","clanContend_qianjin"}
a.iconPath[g.superMapConst.MAP_ACT_INFO.STATIONED_TYPE]={"clanContend_qita","clanContend_zhushou"}
a:initLayout()
a:initData()
a:addNoter()
end
S[7379]=function(a)
super.dispose(a)
a.proxy=nil
a.shengpin=nil
a.equip=nil
a.peishi=nil
a.baowu=nil
a.shenbing=nil
if a._listViewAdapterShengpin then
a._listViewAdapterShengpin:dispose()
a._listViewAdapterShengpin=nil
end
if a._listViewAdapterEquip then
a._listViewAdapterEquip:dispose()
a._listViewAdapterEquip=nil
end
if a._listViewAdapterPeishi then
a._listViewAdapterPeishi:dispose()
a._listViewAdapterPeishi=nil
end
if a._listViewAdapterBaowu then
a._listViewAdapterBaowu:dispose()
a._listViewAdapterBaowu=nil
end
if a._listViewAdapterShenbin then
a._listViewAdapterShenbin:dispose()
a._listViewAdapterShenbin=nil
end
end
S[7380]=function(a)
local b=a._data.pid
local c=a._data.server_id
local d=a._data.utid
if a and b and d then
local e=a._data["quality"]or 3
local f=a._data["dress_id"]
local g=a._data.avatar_id or 0
local h=a._data.title_id
a._img_icon=HeadIcon:new()
local i={
utid=d,
size=100,
quality=e,
fashionId=f,
frameId=g,
title_id=h,
}
a._img_icon:setData(i)
a._img_icon_bg:addChild(a._img_icon)
end
end
S[7381]=function(a)
local b=a._proxy:getDbReader()
local c=b:getRowById(a._cur_type)
local d={}
for e=1,c["time"]do
d[e]={
id=e,
canRecive=a._proxy:getIsCanReceiveByTypeAndDay(a._cur_type,e),
items=c["reward"..e],
isRecive=a._proxy:getIsReceiveByTypeAndDay(a._cur_type,e),
recivetype=c["type"][e],
recharge_type=a._cur_type
}
d[e].fn=function()a:rewardSuccess()end
end
a:sortRewardDataList(d)
return d
end
S[7382]=function(a,b)local c,d=b:getPosition()local e=b:getSize()local f=b:getParent():convertToWorldSpace(ccp(c,d))f=g.util:adapterPosition(f,false)if a._guideDto.isLock then g.guideUIManager:lockScreen(f,e.width/2,e.height/2)if a._guideDto.isBlackBg then g.guideUIManager:setBlack(f,e.width/2,e.height/2)end end g.guideUIManager:showGuideFrame(f,e.width/2,e.height/2)end
S[7383]=function(a,b)local c=a.item:getLastRealWashId(a.attr_index)if c then local d=g.databaseManager.godArmRealwashReader:getRowById(c)local e=a.proxy.godArm_realwash_config.wash_mind_level[a.attr_index]if d.star>=e then local f={cancelCb=nil,sureCb=b,tip1=string.format(lang"zyl_11",d.star),tip2=nil,spendNum=0,title=lang"zyl_12",cancelBtnText=lang"zyl_13",sureBtnText=lang"zyl_14"}g.moduleManager.open(g.panelNameConst.spendGoldPanel,f)else b()end else b()end end
S[7384]=function(a,b)
local c=b:getShowBaseAttr()
for d=1,4 do
local e=c[d]
local f=g.databaseManager.affixReader:getName(e)
local h=AttrCalculateUtil:getAttr(b,e)
a:setLabel(d,f,h)
end
local i=g.databaseManager.heroInterfaceReader:getRowById(1)["tri_attr_base"]
for j=1,3 do
local k=i[j]
local l=g.databaseManager.affixReader:getName(k)
local m=AttrCalculateUtil:getAttr(b,k)
a:setLabel(j+4,l,m)
end
end
S[7385]=function(a,b)
local c=function()
if b then
g.rewardManager:addRewardsByFixTb({a.reward[b]},false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{a.reward[b]})
else
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
end
if a.cbFn then a.cbFn()end
end
if b then
a.proxy:getReward(a.charge_require,b-1,c)
else
a.proxy:getReward(a.charge_require,nil,c)
end
end
S[7386]=function(a,b,c)
if b and c then
local d=a:getRowById(b)
local e=d["progress_item_cost"]
local f=d["progress_item_cost_number"]
c=c+1
if e and f and e[c]and f[c]then
local g=e[c]
local h=f[c]
local i={}
for j,k in ipairs(g)do
local l=h[j]
if l and l>0 then
local m={}
m["id"]=k
m["num"]=l
table.insert(i,m)
end
end
return i
end
end
end
S[7387]=function(a,b,c)
if b:isGoldMax()then
return false
end
local d,e,f
local h=0
if c==1 then
d=g.mainData.userdata.currentConfig["brochure_red_limit"]
f=lang("ui_4943")
h=d[b.red_rank+1]
else
d=g.mainData.userdata.currentConfig["brochure_gold_limit"]
f=lang("translate_28")
h=d[b.gold_rank+1]
end
e=string.format(lang("translate_2219"),d[1],star_limit,d[3],f)
if b.progress_level<h then
return false,e
end
return true
end
S[7388]=function(a,b,c)
local d=a:getCollectionConfigStaticData()[c or 1]
local e=d.main_prograss_attrall1
local f=d.main_prograss_attrall2
local h=d.main_prograss_gift
local i={}
local j={}
table.insert(i,e[b])
table.insert(i,f[b])
table.insert(j,h[b])
a.collection_single_attr_map={}
a:addSingleCollectionAttr(i)
for k,l in ipairs(j)do
local m=g.databaseManager.herogiftReader:getRowById(l).attri_ids
a:addSingleCollectionAttr(m)
end
return a.collection_single_attr_map
end
S[7389]=function(a,b,c,d)
c=c or""
local e=nil
if(d)then
d=string.format("<tp=1,c=ffd820,fs=22>%s@|",d)
c=string.gsub(c,"%[name%]",d)
e=string.format("<tp=1,c=%s,fs=22,><>@|%s",b,c)
else
e=string.format("<tp=1,c=%s,fs=22,>%s@|",b,c)
end
local f,h=g.richTextUtil:hypertextToTable(e)
local i=g.richTextUtil:createRichTextFromTable(f,CCSize(a._container:getSize().width-135-15,0),h)
i:setAnchorPoint(ccp(0,0))
return i
end
S[7390]=function(a,b,c,d)
local e={}
local f={}
for h,i in pairs(b)do
f[h]=i
end
for j,k in pairs(c)do
if f[j]==nil then
f[j]=k
else
f[j]=b[j]+k
end
end
for l,m in pairs(f)do
table.insert(e,{g.priceTypeConst.ITEM,l,m})
end
if d>0 then
table.insert(e,{g.priceTypeConst.COPPER,0,d})
end
return e
end
S[7391]=function(a,b,c,d,e)
if not b or not c then
return
end
g.network:sendMsg(g.netConst.CS_RAFFLE_BUY_TOKEN,function(f,h)
a._cost_items[b]=(a._cost_items[b]or 0)+c
g.spendManager:spendByFixSingleData({g.priceTypeConst.GOLD,d})
local i={}
i[1]=g.priceTypeConst.ITEM
i[2]=b
i[3]=c
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{i})
if e then
e()
end
end,
{c})
end
S[7392]=function(a,b,c,d,e,f,g)
f:stopAllActions()
local h=CCArray:create()
local i=CCDelayTime:create(b)
h:addObject(i)
local j=CCCallFunc:create(function()
a:getSpineSprite(c,d,e,nil,f)
end)
h:addObject(j)
if g then
local k=CCDelayTime:create(g)
h:addObject(k)
local l=CCCallFunc:create(function()
f:removeAllChildrenWithCleanup(true)
end)
h:addObject(l)
end
f:runAction(CCSequence:create(h))
end
S[7393]=function(a)
a.panel=g.baseJsonUI:new("UI_devilCopy_buyNum")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.lb_num=a.panel:getUIByName("Label_num")
a.lb_cost=a.panel:getUIByName("Label_cost")
a.lb_content2=a.panel:getUIByName("Label_content2")
a.lb_num:setText(a.num)
a.lb_cost:setText(a:getPriceByNum(1))
a.lb_content2:setText(string.format(lang("arena_22"),a.proxy:getCanBuyTimes()))
end
S[7394]=function(a)a:blackBgDown()local b=1 local c=2.1 local d=2/60 local e=CCArray:create()e:addObject(CCEaseBounceOut:create(CCMoveBy:create(d,ccp(-10*c,-10*c))))e:addObject(CCEaseBounceOut:create(CCMoveBy:create(d*2,ccp(20*c,20*c))))e:addObject(CCEaseBounceOut:create(CCMoveBy:create(d,ccp(-10*c,-10*c))))a._panel:runAction(CCSequence:create(e))end
S[7395]=function(a)
local b=#a.dress_data_list
a.rotateList=BaseRotateList:new(a:getTouchPriority()-1,{200,120,500,500})
a.panel_hero:addChild(a.rotateList)
a.rotateList:setScrollingScale(0.25,1)
a.rotateList:setScrollingReSpeed(10)
a.rotateList:setScrollingMoveMultipleAngle(true)
a.rotateList:setIsCirculation(true)
a.rotateList:regCb(a._moveCb,a,a._moveEndCb,a)
a.rotateList:regUI(HeroDressRotateItem,360/b,380,60)
a.rotateList:resetData(a.dress_data_list)
a:update(1)
end
S[7396]=function(a)
local b={}
b["Image_iconBg"]=function(...)
a.userData=g.mainData.superMapBrawlMapData.userData
a.userSelfInfo=a.userData:getSelfInfo()
if a.userSelfInfo.BaseUserInfo.Uid==a.moreDto.cg_uid then
return
end
g.moduleManager.open(g.panelNameConst.superMapBrawlRanklistInfoPanel,a.moreDto)
end
b["Button_battle"]=function(...)
local b=function()
g.util:shader(a.Button_battle,1,true)
sendNotification(g.superMapBrawlConst.CC_NOTE_GOTO_BATTLE_LIST)
end
a._proxy:sendChallenge(a.userOtherDto.BaseUserInfo.Uid,b)
end
return b
end
S[7397]=function(a)
local b={}
b["Image_iconBg"]=function(...)
a.userData=g.mainData.superMapMapData.userData
a.userSelfInfo=a.userData:getSelfInfo()
if a.userSelfInfo.BaseUserInfo.Uid==a.moreDto.cg_uid then
return
end
g.moduleManager.open(g.panelNameConst.superMapRanklistInfoPanel,a.moreDto)
end
b["Button_battle"]=function(...)
local b=function()
g.util:shader(a.Button_battle,1,true)
sendNotification(g.superMapConst.CC_NOTE_GOTO_BATTLE_LIST)
end
a._proxy:sendChallenge(a.userOtherDto.BaseUserInfo.Uid,b)
end
return b
end
S[7398]=function(a)
local b={}
b["Panel_godAnimalTouch"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_empty"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_skillRate"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_change"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_takeOff"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_protection"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_head1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_head2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_head3"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_head4"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_left"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_right"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[7399]=function(a,b)a.jsonUI=b a.jsonUI:addEvent(a:createEventTable())a.jsonUI:addTouchBeginSoundMap(a:createTabSound())for c=1,SLOT_NUM do local d=string.format("slot%s",c)a[d]=a:createSlot(string.format("Image_hunshi_slot%s",c),string.format("Image_hunshi_slot%s_red",c),string.format("Image_hunshi_slot%s_bg",c))end local e=a.jsonUI:getUIByName"Panel_hunshi"if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_213)==false then e:setVisible(false)else e:setVisible(true)end end
S[7400]=function(a,b)a.jsonUI=b a.jsonUI:addEvent(a:createEventTable())a.jsonUI:addTouchBeginSoundMap(a:createTabSound())for c=1,SLOT_NUM do local d=string.format("slot%s",c)a[d]=a:createSlot(string.format("Image_hunyu_slot%s",c),string.format("Image_hunyu_slot%s_red",c),string.format("Image_hunyu_slot%s_bg",c))end local e=a.jsonUI:getUIByName"Panel_hunyu"if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_213)==false then e:setVisible(false)else e:setVisible(true)end end
S[7401]=function(a,b)
local c,d=a:getDarkGoldRankMax()
local e=a.arm.darkGold_rank*d+a.select_level
local f=a:getDarkGoldUpReader():getRowById(e)
if f then
local h
if a.arm.type==5 then
h="_ma"
else
h="_yin"
end
local i
if b==1 then
i=f["cost1"..h][1]
else
i=f["cost"..b][1]
end
if i and i[2]then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=i[2]})
end
end
end
S[7402]=function(a,b)local c=g.mainData.userdata.currentConfig.pet_gold_number local d=a.arm.dbItem local e,f,h if c[1]==b then if a.arm:isGoldMax()then h=d.union_hero else local i=g.itemFactory:getRecord(d.gold_id)h=i.union_hero end f=d.gold_skill else e={b,a.arm.giftMap_gold[b]}end g.moduleManager.open(g.panelNameConst.petGoldAttrPanel,{rank=b,arm=a.arm,gold_skill=f,gold_gift=e,gold_union=h})end
S[7403]=function(a,b,c,d,e)
if(b=="ok")then
if(ArmConst.isArm(d.type))then
local f=d["dbItem"]["star_cost_coin"][d["star_level_index"]+1]
g.mainData.userdata:delCopper(f)
d:setStarLevel(d["star_level_index"]+1)
else
local h=d["dbItem"]["star_cost_coin"][d["star_level"]+1]
g.mainData.userdata:delCopper(h)
d:setStarLevel(d["star_level"]+1)
end
sendNotification(g.noteConst.ARM_UPGRADE_STAR_OK,d)
if(e)then
e()
end
end
end
S[7404]=function(a)
local b=CCCallFunc:create(function()
a.panel_pop:runAction(CCSequence:create(a:actonMoveArray()))
a.panel_pop:runAction(CCSequence:create(a:actionFadeArray()))
a.panel_pop:runAction(CCSequence:create(a:actonScaleArray2()))
end)
local c=CCScaleTo:create(.1,2)
local d=CCScaleTo:create(.1,1.5)
local e=CCDelayTime:create(0.5)
local f=CCArray:create()
f:addObject(c)
f:addObject(d)
f:addObject(e)
f:addObject(b)
return f
end
S[7405]=function(a)
local b={}
for c,d in ipairs(a:mapToTable(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_COUNSELLOR_ARM)))do
table.insert(b,d)
end
table.sort(b,function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality>b.dbItem.quality
end
if a.advance_level~=b.advance_level then
return a.advance_level>b.advance_level
end
if a.reinforce_level~=b.reinforce_level then
return a.reinforce_level>b.reinforce_level
end
return a.templateId<b.templateId
end
)
return b
end
S[7406]=function(a)
local b={}
local c=a:getSoulJadePowGift()
local d=a:getAllSoulJadeSoulPow()
for e,f in ipairs(c)do
local h=g.databaseManager.hunyuSoulGiftReader:getRowById(f)
local i=h.gift
local j=g.databaseManager.herogiftReader:getRowById(i)
if(d>=h["hunli_num"]and j["attri_ids"]and#j["attri_ids"]>0)then
for k,l in ipairs(j["attri_ids"])do
b[l[1]]=(b[l[1]]or 0)+l[2]
end
end
end
return b
end
S[7407]=function(a)
local b={}
local c=a:getSoulPowGift()
local d=a:getAllSoulStoneSoulPow()
for e,f in ipairs(c)do
local h=g.databaseManager.hunshiSoulGiftReader:getRowById(f)
local i=h.gift
local j=g.databaseManager.herogiftReader:getRowById(i)
if(d>=h["hunli_num"]and j["attri_ids"]and#j["attri_ids"]>0)then
for k,l in ipairs(j["attri_ids"])do
b[l[1]]=(b[l[1]]or 0)+l[2]
end
end
end
return b
end
S[7408]=function(a,b)
if a.isListItemMove then return end
a.isListItemMove=true
a.Button_rank_listup:setVisible(b)
local c=function()
a.isListItemMove=false
a.panel_seat:setVisible(b)end
if b then
a:setMenuOutSideClose(true,function()a:moveRankListItem(false)end)
g.uiEffectUtil:playMoveTo(a.panel_seat,1,10,ccp(a.panel_seat:getPositionX(),a.panel_seat_init_pos_y-240),c)
else
g.uiEffectUtil:playMoveTo(a.panel_seat,1,10,ccp(a.panel_seat:getPositionX(),a.panel_seat_init_pos_y),c)
end
end
S[7409]=function(a,b)
local c={}
c.uname=b.RoleName
c.utid=b.UtID
c.guild_name=a.guildsData:getGuildInfoById(b.GuildId).GuildName
c.fight_force=b.Power
c.level=b.Level or 0
c.htid=b.UtID
c.vip=b.Vip or 0
c.dress_id=b.DressID
c.quality=b.Quality
c.avatar_id=b.AvatarID or 0
c.title_id=b.TitleID or 0
c.server_id=b.ServerId or 0
c.cg_uid=b.Uid
c.pid=b.Pid or 0
return c
end
S[7410]=function(a,b,c)
a.ployItemMap={}
local d=g.databaseManager.ployReader:getAllIds()
for e,f in ipairs(d)do
local h=PloyItem:new()
local i=g.databaseManager.ployReader:getRowById(f)
h:setDbItem(i)
if b[f]then
h.isActivate=true
h:setLevel(b[f])
else
h.isActivate=false
h:setLevel(0)
end
a.ployItemMap[f]=h
end
for j,k in pairs(c)do
if k>0 then
a.ployItemMap[k].formationPos=j
end
end
end
S[7411]=function(a,b,c)
if c==TOUCH_EVENT_BEGAN then
a.img_bg:setScale(1.1)
g.util:shader(a.img_bg,1,false,true)
else
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
if a.linkDb.link_type==g.linkGuideConst.LINK_SHOP then
g.shopManager:openShopById(a.linkDb.link_id[1])
elseif a.linkDb.link_type==g.linkGuideConst.LINK_FUNCTION then
g.linkTargetManager:linkById(a.linkDb.link_id[1])
end
end
a.img_bg:setScale(1)
g.util:shader(a.img_bg,0)
end
end
S[7412]=function(a,b,c)local d=a._layout:convertToNodeSpace(b)local e=a._starItem local f=CCArray:create()f:addObject(CCDelayTime:create(12/60))local g=function()if c then c()end end f:addObject(CCCallFunc:create(g))f:addObject(CCMoveTo:create(8/60,ccp(d.x,d.y-50)))local h=function()e:setVisible(false)end f:addObject(CCCallFunc:create(h))e:runAction(CCSequence:create(f))end
S[7413]=function(a,b,c,d)
if b and next(b)then
if a["protection_godanimal"]then
local e=false
local f={}
for h,i in pairs(a["protection_godanimal"])do
local j=g.databaseManager.godAnimalProtectionReader:getRowById(h)
local k=j["open_level"]
local l=0
if c then
l=c["progress_level"]
end
for m,n in ipairs(b)do
if m~=d and n.progress_level>l then
l=n.progress_level
end
end
if k>l then
e=true
table.insert(f,h)
end
end
return e,f
end
end
end
S[7414]=function(a,b,c,d)
local e,f=AttrCalculateUtil:getTotalFc()
a:setAttrTitle(c)
if d then
d()
end
local h=heroTitleData.titleData[c].titleSData
g.mainData.heroFormationData:onHeroTitleChange(h.prototype)
g.alertSuspend:showAlert(lang("translate_1215"))
local i,j=AttrCalculateUtil:getTotalFc()
sendNotification(g.noteConst.PLAYER_TITLE_EQUIP_CHG)
local k=AttrCalculateUtil:getAttrMapDis(f,j,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=k,["gap"]=-50})
FormationTipUtil:showFcTip()
end
S[7415]=function(a)a.lay_bg=CCLayerColor:create(ccc4(0,0,0,60),g.config.designSize.width+500,g.config.designSize.height+1500)a.lay_bg:setColor(ccc3(0,0,0))if a._type==true then a.lay_bg:setOpacity(0*255)else a.lay_bg:setOpacity(0*255)end a.lay_bg:setPosition(ccp(-100,-500))a.lay_bg:setAnchorPoint(ccp(0,0))a._bg:addNode(a.lay_bg)a.lay_bg:setZOrder(3)end
S[7416]=function(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_Bag_TreasureCell")
a.panel_attr=a.panel:getUIByName("Panel_attribute")
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_level=a.panel:getUIByName("Label_level")
a.lb_owner=a.panel:getUIByName("Label_tips")
a.lb_breakLevel=a.panel:getUIByName("Label_breakLevel")
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
S[7417]=function(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_Bag_petCell")
a.panel_attr=a.panel:getUIByName("Panel_attribute")
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_owner=a.panel:getUIByName("Label_tips")
a.lb_level=a.panel:getUIByName("Label_level")
a.lb_breakLevel=a.panel:getUIByName("Label_breakLevel")
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
S[7418]=function(a)
local b=g.mainData.userdata.slot2Spirit
local c=b[a.index]
local d=0
local e=nil
for f,h in pairs(c)do
d=d+1
e=f
end
local i=ImageView:create()
i:setAnchorPoint(ccp(0,0))
i:setPosition(ccp(10,10))
if(d>1)then
i:loadTexture("jsonUI/publicSource/icon/public_icon_spirit_renyi.png")
elseif(e==1)then
i:loadTexture("jsonUI/publicSource/icon/public_icon_spirit_gongji.png")
elseif(e==2)then
i:loadTexture("jsonUI/publicSource/icon/public_icon_spirit_fangyu.png")
end
a._ui:addChild(i)
a._image_des=i
end
S[7419]=function(a,b)
a._attrPanel=Layout:create()
a._attrPanel:setSize(CCSize(130,#b*22))
for c=#b,1,-1 do
local d=b[c]
local e=a:createLabel(d[1],d[2])
e:setPosition(ccp(8,22*(#b-c)))
a._attrPanel:addChild(e)
end
a.panel_attrs:addChild(a._attrPanel)
a._attrPanel:setPositionY((a.panel_attrs:getSize().height-a._attrPanel:getSize().height)/2)
end
S[7420]=function(a,b)
a.dialogLab:setText(b)
a.dialogImg:setVisible(true)
a.dialogImg:setScale(0.7)
local c=CCArray:create()
local d,e
e=CCScaleTo:create(12/FRAME_RATE,1.1)
c:addObject(e)
e=CCScaleTo:create(8/FRAME_RATE,1)
c:addObject(e)
e=CCDelayTime:create(2)
c:addObject(e)
d=function()
a.dialogImg:setVisible(false)
end
e=CCCallFunc:create(d)
c:addObject(e)
a.dialogImg:runAction(CCSequence:create(c))
end
S[7421]=function(a,b)
a:refreshRemainNum()
a._proxy:funcTip("劫镖成功，检查目标镖车剩余劫镖次数",b.data)
if b.data and b.data.isWin then
local c=a._dataClass._configDbReader:getRowById(1)
a._proxy:funcTip("劫镖成功处理判断",{b.data.curRobTime,c.grainCar_loot_num})
local d=b.data.cartId or-1
if d>0 then
local e=a.othersCarts[d]
if e then
if b.data.curRobTime<c.grainCar_loot_num then
e.data.rob_num=b.data.curRobTime
e:showRobArmature()
return
else
e:hide()
end
end
end
end
end
S[7422]=function(a,b)local c=g.mainData.heroFormationData:getArmInfo(a.currentPosition):getArm(b)local d,e=FormationUtil:getToFitArms(b)local f={a.currentPosition,d,e,c,type=b}if c==nil then if#d>0 or#e>0 then g.moduleManager.open(g.panelNameConst.armSelect,f)else a:showArmGuide(b)end else local h=g.mainData.heroFormationData:getAllGodArms()g.moduleManager.open(g.panelNameConst.godArmMainPanel,{item=c,type=1,itemList=h})end end
S[7423]=function(a,b,c)
local d=a._listview:getScrollToPercentVertical()or 0
if a._member_type==a._cur_type then
local e=a._proxy:getMemberOffSet()
local f=a._member_send_server[e]
if d and d>=LegionCrossServerConst.NEXT_PAGE_SERVER_PERCENT and not f then
a._member_send_server[e]=true
a._proxy:newPageMember()
end
elseif a._apply_type==a._cur_type then
local g=a._proxy:getApplyOffSet()
local h=a._apply_send_server[g]
if d and d>=LegionCrossServerConst.NEXT_PAGE_SERVER_PERCENT and not h then
a._apply_send_server[g]=true
a._proxy:doApplyList()
end
end
end
S[7424]=function(a,b,c)
local d=g.mainData.superMapData:getMatchConfigDB()
local e,f=SuperMapTimeUtil:getRoundAndBeiginTime()
local h=g.mainData.superMapData:getCurPage()or SuperMapTimeUtil:getCurPhases()[4]
local i=a:getIsMonthly(h)
if c and i then
local j=SuperMapTimeUtil:getCurSessionPhases(h)
local k=SuperMapConst.COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE
if g.timeManager:getServerTime()<j[k][1]+f+d.reserveCount_time then
return g.alertSuspend:showAlert(lang("translate_3617"))
end
end
g.moduleManager.open(g.panelNameConst.superMapLegionInfoPanel,b)
end
S[7425]=function(a)
a.panel=g.baseJsonUI:new("UI_bingfu_choose")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a.panel)
a.checkBox=a.panel:getUIByName("CheckBox_12")
a.checkBox:setSelectedState(false)
a.listView=ListViewWithTitleLineAdapter:new()
a.listView:regUI(a.panel:getUIByName("ListView_10"),a.cellClass,a.cellHeight,ArmSelectTitleItem,titleCellHeight,0,2,468)
a.listView:regCellCreater(a.cellCreater,a)
a.listView:resetData(a:getItems())
end
S[7426]=function(a)
if a.btnState==1 then
a.Button_confirm:setTitleText(string.format(lang("translate_3118"),a._dbReader["displayprice"]))
a.Panel_noOpen:setVisible(true)
a.Panel_open:setVisible(false)
a.Image_yilingqu:setVisible(false)
elseif a.btnState==2 then
a.Button_confirm:setTitleText(lang("friend_5"))
a.Panel_noOpen:setVisible(false)
a.Panel_open:setVisible(true)
a.Image_yilingqu:setVisible(false)
else
a.Panel_noOpen:setVisible(false)
a.Panel_open:setVisible(true)
a.Image_yilingqu:setVisible(true)
a.Button_confirm:setVisible(false)
end
end
S[7427]=function(a)
if a.icon==nil then
a.icon=g.priceIconFactory:createIconByTable(a.currentItem.dbShopItem.item_id_num[1],g.priceTypeConst.TYPE_5,true)
a.image_icon:addChild(a.icon)
else
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
a:initPanelData()
return
end
a:_updateHasNum()
local b=a:getBuyTimes(a.currentItem)
a._pageNavigator:regPageInfo(b,1)
a._pageNavigator:setCurrentPage(1)
a:setPriceStatus(a.currentItem,1)
a:setTodayBuyLabel()
a.label_num:setText(a._pageNavigator:getCurrentPage())
end
S[7428]=function(a,b)
super.initMapTiles(a,b)
local c=a:getAllItems()
a.homeItems={}
a.bigItems={}
for d,e in pairs(c)do
local f=e:getTileObjectDto()
if f:isHomeBuild()then
a.homeItems[d]=e
elseif f:isBigItemConfig()then
a.homeItems[d]=e
a.bigItems[d]=e
end
end
local g=CCDirector:getCurrentTime()
a:initBuilderEffectCpt()
local h=Logger.showInfo("创建大地图-初始化地块时间消耗initMapTiles4:  "..(CCDirector:getCurrentTime()-g))
a:initBuilderInfoCpt()
a:initUserMarch()
end
S[7429]=function(a,b)
if a.itemIcon==nil then
a.itemIcon=PetItemIcon:new()
a.itemIcon:setItemInfo(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
a.itemIcon:setPosition(ccp(a.img_icon:getPositionX(),a.img_icon:getPositionY()))
a.itemIcon:showNewTip()
a.itemIcon:showStar()
a:addChild(a.itemIcon)
a.itemIcon:setTouchEnabled(true)
a.itemIcon:addTouchEventListener(function(b,c)a:iconSelected(b,c)end)
else
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
a:addItemIcon(b)
end
end
S[7430]=function(a,b)
local c=function()
if b==nil then
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
else
g.rewardManager:addRewardsByFixTb({a.reward[b]},false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{a.reward[b]})
end
if a.cbFn then a.cbFn()end
end
if b==nil then
a.proxy:getReward(a.id,nil,c)
else
a.proxy:getReward(a.id,b-1,c)
end
end
S[7431]=function(a,b)
local c=function()
if b==nil then
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
else
g.rewardManager:addRewardsByFixTb({a.reward[b]},false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{a.reward[b]})
end
if a.fn then a.fn()end
end
if b==nil then
a.proxy:getReward(a.recharge,nil,c)
else
a.proxy:getReward(a.recharge,b-1,c)
end
end
S[7432]=function(a)
a:addResourceUI()
a:initEffectUtil()
a.label_formation_name=a.panel:getUIByName("Label_formation_name")
a.label_formation_level=a.panel:getUIByName("Label_formationLevel")
a.image_formation_slot=a.panel:getUIByName("Image_formation_icon")
a.panel:getUIByName("Button_levelUp"):enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.panel:getUIByName("Button_equip"):enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.image_formation_icon=ImageView:create()
a.image_formation_icon:setScale(0.8)
a.image_formation_slot:addChild(a.image_formation_icon)
a:initFormationBookAttrCell()
a:initListView()
end
S[7433]=function(a)
a:removeCdTimer()
local b,c=a:getLessTime()
a._left_cd_time=b
if a._left_cd_time>0 then
local d=function()
a._left_cd_time=a._left_cd_time-1
local b=g.timeUtil:getDayTimeStringBySecond(a._left_cd_time,true)
a._lb_time:setText(c..b)
end
local e=function()
a:removeCdTimer()
a:initCdTimer()
end
a._cd_timer=g.timerManager:addTimer(1,d,e,a._left_cd_time)
local f=g.timeUtil:getDayTimeStringBySecond(a._left_cd_time,true)
a._lb_time:setText(c..f)
end
end
S[7434]=function(a)
if a._data.item_type==g.priceTypeConst.HERO then
if a._data.itemData.init_quality<g.itemQualityConst.ITEN_QUALITY_ORANGE then
if a.armature then
a.armature:setVisible(false)
end
return
end
else
if a.armature then
a.armature:setVisible(false)
end
return
end
if a.armature==nil then
a.armature=a:createArmature("touxiangkuang_up")
a.icon:addNode(a.armature)
a.armature:setPosition(ccp(a.icon:getSize().width/2,a.icon:getSize().height/2))
else
a.armature:setVisible(true)
end
end
S[7435]=function(a)
if a.heroIcon then
a.heroIcon:removeFromParentAndCleanup(true)
a.heroIcon=nil
end
if g.heroConst.isHero(a._data["htid"])then
a.heroIcon=BaseHeroIcon:new()
a.heroIcon:setHtid(a._data["htid"],56)
if a._data["head_pic"]then
a.heroIcon.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a._data["head_pic"]))
end
else
a.heroIcon=BaseMonsterIcon:new()
a.heroIcon:setTid(a._data["htid"],56)
end
a.panel_right:addChild(a.heroIcon)
end
S[7436]=function(a)
local b=a._item["reinforce_level"]
local c=a._proxy:getMaxLevel(a._item)
local d=a.panel:getUIByName("Image_point")
d:setVisible(true)
a._lvLbl:setText(string.format("%d/%d",b,c))
local e=false
if b>=c then
d:setVisible(false)
a._nextLvLbl:setText("")
a._strengthLvLimitLbl:setText("")
e=true
else
a._strengthLvLimitLbl:setText("")
a._nextLvLbl:setText(string.format("%d/%d",b+1,c))
end
a:setAttr(e)
a:setCost(e)
end
S[7437]=function(a)local b=a._totalData local c={}local d=0 for e,f in ipairs(b)do d=d+(f.copper or 0)f.item=f.item or{}for g,h in pairs(f.item)do local i=true for j,k in pairs(c)do if tonumber(g)==tonumber(j)then i=false c[g]=k+h end end if i then c[g]=h end end end local l={}l.copper=d l.totalNum=#b l.item=c return l end
S[7438]=function(a)
local b=g.mainData.userdata.level
a.actBattleData=a.actBattleData or g.databaseManager.actBattleConfigReader:getRowById(1)
local c=a.actBattleData["open_level"]
LuaAssert(b,"*****开服战力比拼按钮**level*为空******"..b)
LuaAssert(c,"*****开服战力比拼按钮**openLevel*为空*****"..c)
if c>b then return false end
local d=g.timeUtil:getToday0AmTimeStamp(a.second)+a.actBattleData["time_open"]*24*60*60
local e=g.timeUtil:getToday0AmTimeStamp(a.second)+a.actBattleData["button_close"]*24*60*60
local f=g.timeManager:getServerTime()
return d<=f and e>f
end
S[7439]=function(a)
local b={}
for c,d in ipairs(a._arm["attrMap"])do
if d and"table"==type(d)then
local e={}
e["att_name"]=d[1]
e["att_num"]=g.databaseManager.affixReader:getShowValue(d[1],d[2])
local f=d[3]
if f then
local h=f-d[2]
e["add_value"]=g.databaseManager.affixReader:getShowValue(d[1],h)
end
table.insert(b,e)
end
end
if a._list_adapter then
a._list_adapter:resetData(b)
end
end
S[7440]=function(a,b)
table.sort(b,function(a,b)
local c=a:getHeroInfo()
local d=b:getHeroInfo()
if c and d==nil then
return true
elseif c==nil and d then
return false
end
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality>b.dbItem.quality
end
if a.progress_level~=b.progress_level then
return a.progress_level>b.progress_level
end
if a.reinforce_level~=b.reinforce_level then
return a.reinforce_level>b.reinforce_level
end
if a.templateId~=b.templateId then
return a.templateId<b.templateId
end
end
)
end
S[7441]=function(a,b)
local c=b.data
local d={}
for e,f in ipairs(c)do
if f.rm and next(f.rm)then
local g=f.rm.buildId
local h=f.rm.guildId
a:removeVexGraphsNode(h,g)
a:removeVexByCityBuildId(h,{g})
end
if f.add and next(f.add)then
local i=f.add.buildId
local j=f.add.guildId
a:addVexByCityBuildId(j,{i})
table.insert(d,j)
a:addVexGraphsNode(a.color_graphs[j],j)
end
end
end
S[7442]=function(a)
a._starRewardPanel:removeAllChildrenWithCleanup(true)
local b=a._proxy:getChapterInfoById(a._chapter_id)
if b then
local c=g.databaseManager.copyReader:getCopyInfoById(a._copyId)
local d=b:getStronghStarChangeIndex(a._copyId)
local e=0
local f=30
local h=180
for i,j in ipairs(d)do
local k=CopyStarRewardCell:new()
a._starRewardPanel:addChild(k)
k:setPositionX(e)
k:setData(c.starConditionArr[j],i)
e=e+h+f
end
e=e-f
a._starRewardPanel:setPositionX(-e*.5)
end
end
S[7443]=function(a)
a.tabButtons=TabButtonList:new()
local b={}
b[a.bt_tag1]=function()a:onBtnCallback(1)end
b[a.bt_tag2]=function()a:onBtnCallback(2)end
b[a.bt_tag3]=function()a:onBtnCallback(3)end
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.bt_tag1)
end
S[7444]=function(a)
if not a.isFriendOpen then
local b=g.databaseManager.openSwitchReader:preOpenDes(g.openSwitchConst.NODE_16)
g.alertSuspend:showAlert(b)
return
end
if a.isFriend then
local c=function()a.proxy:delFriend(a.friendData)a:close()end
local d=string.format(lang("friend_50"),g.qualityColourConst.getColorStrByQid(a.friendData.quality),a.friendData.uname)
g.alertManager:showRichTextAlert(d,c,lang("friend_18"),nil,lang("friend_19"),lang("friend_20"))
else
a.proxy:requestFriend(a.friendData.uid)
end
end
S[7445]=function(a)
local b=a._data.utid
if a and b then
local c=a._data["quality"]
local d=a._data["dress_id"]
local e=g.userHeadManager:getUserHead(nil,nil,80,80,b,nil,c,d)
a:addUserHead(e)
local f=a._data.avatar_id or 0
a._head_frame=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,f,
nil,g.priceTypeConst.TYPE_2)
a._head_frame:setHeadFrameId(f,80)
a._head_frame:setAnchorPoint(ccp(0.5,0.5))
a._img_icon_bg:addChild(a._head_frame)
end
end
S[7446]=function(a,b)
a._proxy:funcTip(lang("translate_3975"),{
b,
{a._my_user_info.uname,a._my_user_info.uid},
{a._enemy_user_info.uname,a._enemy_user_info.uid}
})
a._lb_my_num:setText(string.format("%s",a._leftNum))
a._lb_enemy_num:setText(string.format("%s",a._rightNum))
local c=a._my_user_info.uid
local d=a._enemy_user_info.uid
if a._winRecord[c]and a._winRecord[c]>0 then
a._leftNum=a._leftNum+1
else
a._rightNum=a._rightNum+1
end
end
S[7447]=function(a,b)a.is_ban_button=nil a.heroInfo=b if not a.heroInfo:isWashAttrOpen(3)then a.tabButtons:setDefaultSelect(a.btnWashNormal)a:onBtnNormal()a.tabButtons:setDefaultBan{[a.btnWashPro]=function()g.alertSuspend:showAlert(lang"translate_2815")end}else if a.isProWash then a.tabButtons:setDefaultSelect(a.btnWashPro)a:onBtnPro()else a.tabButtons:setDefaultSelect(a.btnWashNormal)a:onBtnNormal()end a.tabButtons:setDefaultBan{}end if not a._select_cost_type then a._select_cost_type=COST_ITEM end a:updateAttrItem()a:updateLockButton()end
S[7448]=function(a,b)
a.items={}
local c=0
local d=GodArmBookData.attrMap
for e,f in pairs(d)do
c=c+1
local g=a:createItem(e,f)
a.panel:addChild(g)
a.items[c]=g
end
local h=c
a:setSize(CCSize(a.panel:getSize().width,50*(h+1)))
for i,j in ipairs(a.items)do
j:setPosition(ccp(0,-50*i))
end
a.panel:setPosition(ccp(0,50*h))
end
S[7449]=function(a,b)local c=a._panel:getUIByName"Button_select"local d=ccp(c:getPosition())d=c:getParent():convertToWorldSpace(d)d=a._panel:convertToNodeSpace(d)local e=UIEffectUtil:playArmatureOnce("baowuzhihuanTX_A",nil,d,1,a._panel,0,b)e:setScale(1.5)local f=CCDelayTime:create(.5)local h=CCCallFunc:create(function()if a.SwapMainPanel then a.SwapMainPanel:playShakeAction()end end)a._panel:runAction(CCSequence:createWithTwoActions(f,h))AudioEngine.playEffectByID(g.soundConst.SOUND_SWAP_EFFECT_2)end
S[7450]=function(a,b)local c=a:getDataByDay(b)if not c then return end local d=c.active_three for e,f in ipairs(d)do if f.type and f.type=="recharge"then f.number=f.number+a.recharge_num+a.curRecharge a.datas[tostring(b)].recharge.recharge_num=f.number f.isReceive=a:checkRechargeIsReceive(a.datas[tostring(b)].recharge.reward,f[1])f.isGet=a:checkRechargeIsGet(a.datas[tostring(b)].recharge.recharge_num,f[1])end end end
S[7451]=function(a,b)
local c={
["1"]=g.mainData.herosData:checkHeroRefinery(),
["2"]=g.mainData.bagData:checkArmRefineryPoint(),
["7"]=g.mainData.bagData:checkAwakeRefineryPoint(),
["10"]=g.mainData.bagData:checkPetRefineryPoint(),
["13"]=g.mainData.bagData:checkGodRefineryPoint(),
["15"]=g.mainData.bagData:checkGodAnimalRefineryPoint(),
["18"]=g.mainData.bagData:checkBrochureRefineryPoint(),
["6"]=g.mainData.bagData:checkTreasureComposePoint()
}
if c[tostring(b)]then
return true
end
return false
end
S[7452]=function(a,b,c)
local d=#b
local e={}
for f=1,d do
local g={}
for h=1,d do
local i=nil
if e[h]and e[h][f]then
i=e[h][f].info.path
end
local j=a:createArc(b[f],b[h],c,i)
table.insert(g,j)
end
table.insert(e,g)
end
local k={
vexs=b,
vexnum=#b,
arcs=e
}
local l=MGraphDto:new(k)
return l
end
S[7453]=function(a,b,c,d)
super.setData(a,b,c,d)
a.index=c
a.nameLab:setText(b.uname)
a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))
a.lvLab:setText(b.level)
a.fcLab:setText(b.fight_force)
local e=HeadIcon:new()
local f={
utid=b.utid,
size=80,
quality=b.quality,
fashionId=b.dress_id,
frameId=b.avatar_id,
title_id=b.title_id,
}
e:setData(f)
a:addUserHead(e)
end
S[7454]=function(a,b,c,d,e,f)
if(b=="ok")then
local h=g.mainData.heroFormationData:getBuddyLevel(d)
local i,j=AttrCalculateUtil:getTotalFc()
g.mainData.heroFormationData:setBuddyLevel(d,0)
local k,l=AttrCalculateUtil:getTotalFc()
local m=AttrCalculateUtil:getAttrMapDis(j,l,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=m,["gap"]=-50})
FormationTipUtil:showFcTip()
g.costManager:spend(f.reset_cost[1])
if(e)then
e()
end
end
end
S[7455]=function(a)local b=ImageView:create()b:setAnchorPoint(ccp(.5,0))b:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_kongbai"))b:setPosition(ccp(g.config.designSize.width*.5,5))b:setZOrder(100)a:addChild(b)g.util:adapterNodePosition(b,false)local c=CCFadeOut:create(1.5)local d=CCFadeIn:create(1.5)local e=CCArray:create()e:addObject(c)e:addObject(d)b:runAction(CCRepeatForever:create(CCSequence:create(e)))end
S[7456]=function(a)
local b={}
b["arm"]=a.arm
b["attr_before"]=a.attrMap_before_temp
b["attr_after"]=a.attrMap_after_temp
b["id_before"]=a.arm["dbItem"]["before_darkGold"]or a.arm["dbItem"]["id"]
b["callback"]=function()
if not a.arm:isDarkGoldMax()then
a:setCanOperate(true)
end
end
local c=g.mainData.userdata.currentConfig["pet_darkGold_number"]
if a.arm.darkGold_rank==c[1]then
b["skill_id"]=a.arm["dbItem"]["darkGold_skill"]
end
g.moduleManager.open(g.panelNameConst.armDarkGoldOkPanel,b)
end
S[7457]=function(a,b)
a.currentSelect=b
a.proxy.currentItem=a.currentSelect
if a.currentSelect.dbShopItem.ware_type==0 then
a.proxy:shopBuy(a.currentSelect.dbShopItemId,a.currentSelect.dbShopItemId,1,0)
else
if a.currentSelect:getCanBuyNum()==1 then
local c=function()
a.proxy:shopBuy(a.currentSelect.gid,a.currentSelect.dbShopItemId,1)
end
a:checkGoldMoney(a.currentSelect,1,c)
else
a.buyPanel=g.shopManager.shopBuyPanel[a.proxy.shopType]
g.moduleManager.open(a.buyPanel,a.currentSelect)
end
end
end
S[7458]=function(a,b)
if b then
if a._rootLayout then Logger.showTrace("这里重复添加了。。。。。。。");return end
a._rootLayout=Layout:create()
a._rootLayout:setSize(g.config.designSize);
a._rootLayout:setBackGroundColorType(LAYOUT_COLOR_SOLID)
a._rootLayout:setBackGroundColor(ccc3(0,0,0))
a._rootLayout:setTouchEnabled(true)
a._rootLayout:setBackGroundColorOpacity(0)
a._rootLayout:addTouchEventListener(function(b,c)
if c==2 then
a:clickOutSideHandler()
end
end)
a:addChild(a._rootLayout);
g.util:adapterNodePosition(a._rootLayout,false)
else
a:clearMenuRootLayout()
end
end
S[7459]=function(a,b)
local c,d=a:getRoundAndBeiginTime()
local e=a:getCurPhases()
local f=e[3]
local g=f
local h=a:getCurSessionPhases(e[4])
if b then
if f==SuperMapConst.COMPETITION_PHASE.PROTECT_PHASE or f==SuperMapConst.COMPETITION_PHASE.CONFUSED_PHASE then
g=SuperMapConst.COMPETITION_PHASE.CONFUSED_PHASE
end
if f==SuperMapConst.COMPETITION_PHASE.REGISTRATION_DISPLAY_PHASE then
g=SuperMapConst.COMPETITION_PHASE.COMPETITION_PREPARE
end
return e[3],h[g][1]+d,h[g][2]+d
end
return e[3],e[1]+d,e[2]+d
end
S[7460]=function(a,b,c)local d,e=MAP_SCALE_MIN,MAP_SCALE_MAX local f=a._main_layer:getContainer()if not(f:getScale()==b)then local g,h,i i=c g=f:convertToNodeSpace(i)if b>=d and b<=e then f:setScale(b)end h=f:convertToWorldSpace(g)local j=ccpSub(i,h)local k=ccpAdd(ccp(f:getPositionX(),f:getPositionY()),j)a._main_layer:setContentOffset(ccpAdd(ccp(f:getPositionX(),f:getPositionY()),j))end end
S[7461]=function(a)
local b=g.baseJsonUI:new("UI_bingfu_chooseItem")
b:addEvent(a:createEventTable())
b:addTouchBeginSoundMap(a:createTabSound())
a:addChild(b)
a.label_name=b:getUIByName("Label_name")
a.label_level=b:getUIByName("Label_level")
a.label_hero=b:getUIByName("Label_hero")
a.label_skill_des=b:getUIByName("Label_skill_name")
a.image_bg=b:getUIByName("Image_bg")
a.image_frame=b:getUIByName("Image_frame")
a.button_equip=b:getUIByName("Button_equip")
a.button_equip:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.image_frame:setTouchEnabled(true)
end
S[7462]=function(a,b)
if a["_isSelect"..b]then
a["_isSelect"..b]=false
a["img_select"..b]:setVisible(false)
if b==3 then
a.img_bg:setVisible(false)
end
else
if b==3 then
local c=g.mainData.userdata.gold
local d=g.databaseManager.currentConfigReader:getShopLowerLimit()
if c>=d then
a.img_bg:setVisible(true)
else
a.img_bg:setVisible(false)
g.alertSuspend:showAlert(string.format(lang("translate_1623"),d))
return
end
end
a["_isSelect"..b]=true
a["img_select"..b]:setVisible(true)
end
end
S[7463]=function(a,b)
local c=a.heroInfo:getMotionId()
a:loadArmatureRes(c)
local d=a.heroInfo:getIsDress()
local e=a.heroInfo["record"]["spine_effect"]
local f=a.heroInfo:getMotionEffect()
if a.heroInfo.isProtagonist then
local _hm=g.databaseManager.heroModelReader:getRowById(c); f=_hm and _hm["motion_effect"] or f
end
if d then
e=nil
end
local h={type=g.modelConst.MT_NPC,motion_id=c,npcData={},is_scale=a.heroInfo["record"]["is_scale"],body_effect=e,motion_effect=f}
local i=g.actionDisplayManager:creatActionSprite(h)
return i
end
S[7464]=function(a,b)
local c=a.panel:getSize().height
for d,e in ipairs(b)do
local f=0
local g=BaseAttrItemCell:new()
g:setData(e)
g:setPosition(ccp(0,-(d*g.panel:getSize().height+f)))
a.Panel_attr1:addChild(g)
c=c+g.panel:getSize().height+f
end
a.panel:setPosition(ccp(0,c-a.panel:getSize().height))
a:setSize(CCSize(a.panel:getSize().width,c))
end
S[7465]=function(a,b)local c=g.mainData.heroFormationData:getHeroInfo(a.currentPosition)local d=g.databaseManager.heroEquipLinkReader:getRecordByLevel(g.mainData.userdata.level)local e=d.arm_ids if b==7 then local f=a.heroInfo.record.awake_arm[1]if f then return f end end if b==5 or b==6 then local h=c.unionInfo.union_arm_list_type[b]if h and#h>0 then return h[1].record.use_ids[1]end end for i,j in ipairs(e)do if j[1]==b then return j[2]end end end
S[7466]=function(a,b,c,d)
super.ctor(a)
a._icon=nil
a._sizeType=tonumber(b)or g.priceTypeConst.TYPE_2
a._cellSize=SIZE[a._sizeType]
a:setSize(CCSize(a._cellSize,a._cellSize))
if c and d then
a._iconPos=ccp(c,d)
else
a._iconPos=ccp(a._cellSize/2,a._cellSize/2)
end
a.panel_empty=g.baseJsonUI:new("UI_crossServer_robGrain_detail2_cell1_2")
a.panel_empty:setAnchorPoint(ccp(0.5,0.5))
a:addChild(a.panel_empty)
a.panel_empty:setPosition(a._iconPos)
end
S[7467]=function(a)
a.panel=g.baseJsonUI:new("UI_campaign_main")
a:addWidget(a.panel)
a.listView_list=a.panel:getUIByName("ListView_3")
a.Button_exit=a.panel:getUIByName("Button_exit")
a.img_bg=a.panel:getUIByName("Image_bg")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
if(g.layerManager.is_need_selfAdaptation_bg)then
local b=g.config.designSize
local c=b.width*g.layerManager.selfAdaptation_scaleX
local d=(b.width-c)/2
a.img_bg:setPositionX(d)
a.bg_x_dis=d
end
end
S[7468]=function(a)
a.panel=g.baseJsonUI:new("UI_crossServer_robGrain_cart")
a:addChild(a.panel)
a.cartPnl=a.panel:getUIByName("Panel_cart")
a.touchPnl=a.panel:getUIByName("Panel_touch")
a.nameLab=a.panel:getUIByName("Label_name")
a.lb_legion=a.panel:getUIByName("Label_name2")
a.nameBg=a.panel:getUIByName("Image_nameBg")
a.img_legionBg=a.panel:getUIByName("Image_nameBg2")
a:regBtnTouchEvent("Panel_touch",function()
a:touchCartCallback()
end,nil,g.soundConst.SOUND_UI_NORMAL_CLICK)
a:regBtnTouchEvent("Label_name",function()
end,nil,g.soundConst.SOUND_UI_NORMAL_CLICK)
end
S[7469]=function(a)super.playEffect(a)if a.haveGift then if a.isSkill then UIEffectUtil:playArmature("jinengjiesuoTX","jinengjiesuoTX_dongtai",ccp(167,90),241,a.panel_gift)local b=function()a:playSkillAction()AudioEngine.playEffectByID(23)end b()else local c=function()UIEffectUtil:playArmature("tianfujiesuoTX","tianfujiesuoTX_changtai",ccp(167,90),0,a.panel_gift)end local d=function()if a.haveGift then AudioEngine.playEffectByID(411)end end UIEffectUtil:playArmatureOnce("tianfujiesuoTX","tianfujiesuoTX_dongtai",ccp(167,90),241,a.panel_gift,nil,c,d)end end end
S[7470]=function(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT then
if a.itemInfo.dbItem.type==5 then return end
end
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_PET or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then
return
end
if a.itemInfo.dbItem.effect_name or a.itemInfo.dbItem.big_effect_name then
UIEffectUtil:playFloat(a.effectSprite,ccp(0,-10),ccp(0,10),1)
else
UIEffectUtil:playFloat(a.icon,ccp(0,-10),ccp(0,10),1)
end
end
S[7471]=function(a)
local b={}
b["Button_lueduo"]=function()
local b
if a._cellType=="Rob"then
b=a._dataClass._robNumInfo
if b.used>=b.all then
g.alertSuspend:showAlert(lang("translate_4141"))
return
end
Logger.showTrace("掠夺")
a._proxy:attackRequest(2,a._index,a.data)
elseif a._cellType=="Revenge"then
b=a._dataClass._revengeNumInfo
if b.used>=b.all then
g.alertSuspend:showAlert(lang("translate_4142"))
return
end
Logger.showTrace("复仇")
a._proxy:attackRequest(3,a._index,a.data)
end
end
return b
end
S[7472]=function(a,b)local c=CCArray:create()c:addObject(CCEaseBounceOut:create(CCMoveBy:create(.025,ccp(0,-10))))c:addObject(CCEaseBounceOut:create(CCMoveBy:create(.05,ccp(0,20))))c:addObject(CCEaseBounceOut:create(CCMoveBy:create(.025,ccp(0,-10))))local d=CCArray:create()d:addObject(CCRepeat:create(CCSequence:create(c),2))d:addObject(CCCallFunc:create(function()if b then b()end end))return CCSequence:create(d)end
S[7473]=function(a)
a.attrMap={}
a.attrMapShow={}
g.attrUtil:addAttrs(a.attrMap,a.dbItem.base_ids)
for b=1,a.progress_level do
local c=g.databaseManager.ployStarReader:getRowById(b)
g.attrUtil:addAttrs(a.attrMap,c["star_"..a.dbItem.star_grow_type])
end
a.attrMapShow=g.attrUtil:getAttrList(a.attrMap)
local d=g.mainData.ployData.sortTable
table.sort(a.attrMapShow,function(a,b)
return(d[a[1]]or 100)<(d[b[1]]or 100)
end)
end
S[7474]=function(a)
a.costLab=a.panel:getUIByName("Label_cost")
a.checkBtn=a.panel:getUIByName("Button_check")
a.checkImg=a.panel:getUIByName("Image_check")
a._labe_cost=a.panel:getUIByName("Label_des3")
a._img_gold=a.panel:getUIByName("Image_gold_icon")
a._label_cost=a.panel:getUIByName("Label_cost")
a._label_check=a.panel:getUIByName("Label_check")
a._btn_check=a.panel:getUIByName("Button_check")
a._labe_cost:setVisible(false)
a._img_gold:setVisible(false)
a._label_cost:setVisible(false)
a._label_check:setVisible(false)
a._btn_check:setVisible(false)
end
S[7475]=function(a)
a.guildsData=g.mainData.superMapMapData.guildsData
a.userData=g.mainData.superMapMapData.userData
a.userSelfInfo=a.userData:getSelfInfo()
a.guildInfo=a.guildsData:getGuildInfoById(a.userSelfInfo.BaseUserInfo.GuildId)
a.Label_name:setText(a.guildInfo.GuildName)
a.Label_juntuan_rank:setText(a.data.GuildRank)
a.Label_city_num:setText(a.data.GuildPoints)
a.Label_geren_num:setText(a.data.PvPKillNum)
if a.userData.userSelfInfo.BaseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_GAME_OVER then
a.Label_des:setVisible(true)
else
a.Label_des:setVisible(false)
end
end
S[7476]=function(a)if not a.proxy then return end if a._lblAutoClimb and not tolua.isnull(a._lblAutoClimb)then local b=a.proxy.getAutoClimb and a.proxy:getAutoClimb()or false a._lblAutoClimb:setText(b and"[Auto Leo Tháp: BẬT]"or"[Auto Leo Tháp: TẮT]")a._lblAutoClimb:setColor(b and ccc3(0x55,0xff,0x55)or ccc3(0xff,0xd7,0x00))end if a._lblSkipBattle and not tolua.isnull(a._lblSkipBattle)then local c=a.proxy.getSkipBattleScene and a.proxy:getSkipBattleScene()or false a._lblSkipBattle:setText(c and"[Skip Cảnh Đánh: BẬT]"or"[Skip Cảnh Đánh: TẮT]")a._lblSkipBattle:setColor(c and ccc3(0x55,0xff,0x55)or ccc3(0xff,0x99,0x55))end end
S[7477]=function(a)
local b,c=a:getNextGildGoldRankAndLevel()
print("======",b,c)
a:setGildGoldRankAndLevel(b,c)
if a.is_gildGoldMax then
a.to_gildGold_tid=a.dbItem["id"]
if(a.formationPos==nil)then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["after_gildGold"],a)
end
a:resetDataByTid(a.dbItem["after_gildGold"])
a:_init()
end
a:_calculateAttr()
a:_setCalculateFlag()
if(a.formationPos)then
g.mainData.heroFormationData:getMoraleCalculateData():setDirty()
g.mainData.heroFormationData:getMoraleCalculateData():setRedDirty()
end
end
S[7478]=function(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_thumbsupreceive"]=function()a:reciveLikeReward()end
b["Button_shuoming"]=function()a:shuoming()end
b["Button_moreup"]=function()a:btnUp()end
b["Button_moredown"]=function()a:btnDown()end
b["Button_receive2"]=function()a:getAllReward()end
b["Panel_list"]=function()a:jiantouClick()end
b["Button_pageRight"]=function()a:pageChange(1)end
b["Button_pageLeft"]=function()a:pageChange(-1)end
return b
end
S[7479]=function(a,b)
Logger.showInfo("addicon--%s--%s",a.my_iconid,b)
a.img_icon:loadTexture(string.format("%s%s",g.resPathConst.GameImage,b.pic))
if a.my_iconid==b.id then
a.proxy.itemChoose.currentSelected=a
a.proxy.itemChoose.index=a._index
a._isSelect=true
a.img_sign:setVisible(true)
end
if a.can_choose==false then
a.tfd_needlv:setVisible(true)
a.lb_shadow:setVisible(true)
a.tfd_needlv:setText(string.format(lang("legion_icon_open"),b.open_level))
g.util.addLabelStrokeHex(a.tfd_needlv,"4f2000")
end
end
S[7480]=function(a,b)
local c=g.config.designSize
local d=CCSize(g.config.fixSize.width,g.config.fixSize.height)
local e=(c.height-d.height)
local f=b:convertToWorldSpace(ccp(0,0))
local h=b:getSize()
f.y=f.y-e/2
local i=f.x+g.layerManager.stage_layer_posX*g.layerManager.selfAdaptation_scaleX
local j=f.y
a.rect={i,j,i+h.width,j+h.height}
a.ui=b
DragManager:ins():regSlot(a)
end
S[7481]=function(a,b,c)
local d=c.server_id
local e=c.pid
local f=false
if"ok"==b then
f=true
elseif"other_not_In_Guild"==b then
a:handleRemoveMember(d,e)
elseif"guildWarTime"==b then
g.alertSuspend:showAlert(lang("legion_cannot_appoint_while_battle"))
end
if f then
local h=string.format("%s%s",lang("legion_reset_leader"),lang("success"))
g.alertSuspend:showAlert(h)
local i=g.mainData.legionCrossServerMemberData:resetLeader(d,e)
g.moduleManager.close(g.panelNameConst.legionCrossServerAppointPanel)
g.moduleManager.close(g.panelNameConst.legionCrossServerCheckMemberPanel)
sendNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_LEADER_UPDATE)
end
end
S[7482]=function(a)a:clearAttr()for b,c in ipairs(a.arm.dbItem.progress_add)do local d=g.databaseManager.affixReader:getName(c[1])a["label_attr_name"..b]:setText(d)a["label_attr_value"..b]:setText(g.databaseManager.affixReader:getShowValue(c[1],c[2]*a.arm.progress_level*a.arm.value_per))if a.arm:isProgressLimit()==false then a["label_attr_add"..b]:setText("+"..g.databaseManager.affixReader:getShowValue(c[1],c[2]*a.arm.value_per))end end end
S[7483]=function(a)if a.is_other_view then return end if a._reinforceRedPoint then a._reinforceRedPoint:setVisible(a.proxy:checkCanProgressSoulStone(a.item,false)and not a.item:isReinforceLimit())end if a._refineRedPoint then local b=a.proxy:checkWashSoulStone(a.item,false)if not b then b=a.proxy:checkDirectWashSoulStone(a.item)end a._refineRedPoint:setVisible(b)end if a._nurseRedPoint then a._nurseRedPoint:setVisible(a.proxy:checkCanRefineSoulStone(a.item,false))end if a._soulPowRedPoint then a._soulPowRedPoint:setVisible(a.proxy:checkSoulPowUpSoulStone(a.item,false))end end
S[7484]=function(a)
local b=a:getAttrList(a.heroInfo)
for c,d in ipairs(b)do
local e,f=d[1],d[2]
local h=AttrConst.per_add_map[e]
local i=0
if(a.attributes[e])then
i=a.attributes[e]
elseif(a.attributes[h])then
i=math.floor(f*a.attributes[h]/10000)
end
if(i>0)then
i=string.format("+%s",i)
end
a["label_attr"..c]:setText(g.databaseManager.affixReader:getName(e).."  "..i)
end
end
S[7485]=function(a)
local b=a:getCountryMap()
local c={}
for d,e in pairs(b)do
if c[e]==nil then
c[e]=d
else
if c[e]>d then
c[e]=d
end
end
end
local f={}
for g,h in pairs(c)do
table.insert(f,{id=h,num=g})
end
table.sort(f,function(a,b)
if a.num~=b.num then
return a.num>b.num
end
end)
if f[1]then
return f[1].id
else
return-1
end
end
S[7486]=function(a)
local b=g.baseJsonUI:new("UI_heroFormation_awakeChooseItem")
b:addEvent(a:createEventTable())
b:addTouchBeginSoundMap(a:createTabSound())
a:addChild(b)
a.itemName=b:getUIByName("Label_name")
a.label_level=b:getUIByName("Label_level")
a.label_hero=b:getUIByName("Label_hero")
a.image_frame=b:getUIByName("Image_frame")
a.image_bg=b:getUIByName("Image_bg")
a.label_des=b:getUIByName("Label_union")
a.button_equip=b:getUIByName("Button_equip")
a.button_equip:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
b:getUIByName("Image_frame"):setTouchEnabled(true)
end
S[7487]=function(a)
local b=g.databaseManager.clanCrossServerReader:getAllBuildCost()
local c=g.databaseManager.clanCrossServerReader:getGainAllBuild()
local d=g.databaseManager.clanCrossServerReader:getAllGainContribute()
local e=g.databaseManager.clanCrossServerReader:getAllGainSchedule()
local f={}
local h=0
h=#b
for i,j in ipairs(b)do
f[i]={}
f[i]["build_type"]=i
f[i]["build_cost"]=j
f[i]["build_num"]=c[i]
f[i]["build_contribute"]=d[i]
f[i]["build_schedule"]=e[i]
end
return f,h
end
S[7488]=function(a)
local b=g.mainData.legionCrossServerData:getGuildLevel()
a._lb_level:setText(tostring(b))
local c=g.databaseManager.clanCrossServerBuildReader:getMaxLevel(LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_HALL_ID)
local d=0
local e=""
if b>=c then
d=100
e="LV.MAX"
else
local f=a._proxy:getInfoData()
local h=f["curr_exp"]or""
local i=g.databaseManager.clanCrossServerBuildReader:getUpScore(LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_HALL_ID,b)or 0
d=h*100/i
e=string.format("%d/%d",h,i)
end
a._progress_level:setPercent(d)
a._lb_progress_level:setText(e)
a:updateLegionBattleTip()
end
S[7489]=function(a)
local b=g.timeManager:getServerTime()
local c=g.timeUtil:getDateByTime(b)
local d=tonumber(string.format("%04d%02d%02d%02d%02d%02d",c.year,c.month,c.day,c.hour,c.min,c.sec))
local e=g.databaseManager.currentConfigReader:getFirstRechargeTime()
if not e or#e==0 then
return 0
end
if#e==1 then
if d<e[1]then
return 0
else
return e[1]
end
end
local f=e[1]
for h,i in pairs(e)do
if d>=i then
f=i
else
return f
end
end
return f
end
S[7490]=function(a)
local b={}
b["Button_return"]=function()a:close()end
b["Button_enter"]=function()a:_directWash()end
b["Button_pull1"]=function()a:updateListById(1,true)end
b["Button_pull1_1"]=function()a:updateListById(1,false)end
b["Button_pull2"]=function()a:updateListById(2,true)end
b["Button_pull2_1"]=function()a:updateListById(2,false)end
b["Button_pull3"]=function()a:updateListById(3,true)end
b["Button_pull3_1"]=function()a:updateListById(3,false)end
return b
end
S[7491]=function(a,b)
local c={}
if a:hasIncreaseGold()then
local d=0
for e=a.buyNum,a.buyNum+b-1 do
d=d+a:getCurrentIncreaseGold(a.dbShopItem.increase_array,e)+a.basePrice
end
g.spendManager:spendByInfo(a.priceType1,d)
c[a.priceType1]=d
else
for f,h in ipairs(a.dbShopItem.item_price)do
g.spendManager:spendByInfo(h[1],b*h[2])
c[h[1]]=(c[h[1]]or 0)+b*h[2]
end
end
return c
end
S[7492]=function(a,b,c)
local d=c-b
local e={}
e[1]=0
e[4]=0
e[5]=0
e[9]=0
for f=1,d do
local g=a.dbItem["star_lv_add"][f]
local h=g[1]
local i=g[2]
e[h]=(e[h]or 0)+i
end
for j,k in ipairs(a.dbItem["star_rank_add"])do
local l=k[1]
local m=k[2]*b
e[l]=(e[l]or 0)+m
end
return e
end
S[7493]=function(a)a._panel=g.baseJsonUI:new"UI_cuplicate_saoDang"a:addWidget(a._panel)a._panel:addEvent(a:createTabEvent())a._panel:addTouchBeginSoundMap(a:createTabSound())a._completeBtn=a._panel:getUIByName"Button_done"a._completeBtn:enableTitleStroke(ccc3(0,0,0),1,true)a._completeBtn:setTitleText(lang"shen_64")a._isComplete=false a._titleLbl=a._panel:getUIByName"Label_title"a._titleLbl:setText(lang"shen_65")g.util.addLabelStroke(a._titleLbl,ccc3(0x2d,0x1a,0x08))a:initDropItems()a:initListView()a:updateDropItems()end
S[7494]=function(a)
a.itemIcon={}
a.itemSlot={}
a.itemPlus={}
for b=1,4 do
local c=a.panel:getUIByName("Image_exp"..b)
local d=a.panel:getUIByName("Image_plus"..b)
local e=BaseItemIcon:new()
local f=a.itemList[b]
e:setTemplateId(f,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_77)
local h=g.mainData.bagData:getNumByTempId(f)
e:updateNums(h)
c:addChild(e)
d:setVisible(h<=0)
a.itemIcon[f]=e
a.itemSlot[f]=c
a.itemPlus[f]=d
end
end
S[7495]=function(a)
a:resumeActionByNode(a._panel)
if a._bg_heros then
for b,c in pairs(a._bg_heros)do
c:resumeSchedulerAndAction()
end
end
local d=a._effect_util:getAllCacheEffect()
for e,f in pairs(d)do
f:resumeSchedulerAndActions()
end
if a._my_team_sprite then
for g,h in pairs(a._my_team_sprite)do
h:resumeSchedulerAndAction()
end
end
if a._enemy_team_sprite then
for i,j in pairs(a._enemy_team_sprite)do
j:resumeSchedulerAndAction()
end
end
a:resumeActionByNode(a._lb_my_attack)
a:resumeActionByNode(a._lb_my_zhilian)
a:resumeActionByNode(a._lb_enemy_attack)
a:resumeActionByNode(a._lb_enemy_zhilian)
end
S[7496]=function(a)
super.ctor(a)
a.proxy=BagArmProxy:ins()
a.panel=g.baseJsonUI:new("UI_Bag_ArmCell")
a.panel_attr=a.panel:getUIByName("Panel_attribute")
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_level=a.panel:getUIByName("Label_level")
a.lb_owner=a.panel:getUIByName("Label_tips")
a.lb_breakLevel=a.panel:getUIByName("Label_breakLevel")
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
S[7497]=function(a)
for b,c in pairs(a.builderItems)do
if c:canInterface()then
local d={
item=c,
}
local e=SuperMapBuildEffectCell:new()
e:setData(d)
local f=c:getTileObjectDto()
local g=a.smTiledMapIns:getMap():convertCoorGToP(f.mapCoorDto.coor,ccp(0,0),true)
if not g then
g=ccp(c:getPosition())
end
local h=e:getSize()
e:setPosition(ccp(g.x-h.width/2,g.y))
a:addChild(e)
a.effectNodes[b]=e
end
end
end
S[7498]=function(a)
for b,c in pairs(a.builderItems)do
if c:canInterface()then
local d={
item=c,
}
local e=SuperMapItemInfoCell:new()
e:setData(d)
local f=c:getTileObjectDto()
local g=a.smTiledMapIns:getMap():convertCoorGToP(f.mapCoorDto.coor,ccp(0,0),true)
if not g then
g=ccp(c:getPosition())
end
local h=e:getSize()
e:setPosition(ccp(g.x-h.width/2,g.y))
a:addChild(e)
a.itemInfoNodes[b]=e
end
end
end
S[7499]=function(a)
if a._data then
local b=a._data["att_name"]
local c=a._data["att_num"]
local d=a._data["add_value"]
if b then
local e=g.databaseManager.affixReader:getAffixNameById(b)
if(a._data["is_spirit_add"])then
e=lang("hero_spirit_19")..e
end
a.label_att_name:setText(e.."：")
else
a.label_att_name:setText(" ")
end
if c then
a.label_at_num:setText(tostring(c))
else
a.label_at_num:setText(" ")
end
if d then
a.label_add_att:setText("+"..tostring(d))
else
a.label_add_att:setText(" ")
end
end
end
S[7500]=function(a)
if a.guide_has_zan~=true then
g.guideManager:nextStep(a._guideDto)
end
a._motion_tags=nil
a._selected_index=nil
a._lst_tab_index=nil
a._self_hero_data=nil
a._have_played_sound=nil
if a._soundId then
AudioEngine.stopEffect(a._soundId)
end
if a.tabList then a.tabList:dispose()end
if a.contentList then a.contentList:dispose()end
if a._panel_myrank_item then
a._panel_myrank_item:dispose()
end
if a._list_send_server then
a._list_send_server=nil
end
a._can_send=nil
a._panel_myrank_item=nil
a:removeNoter()
a:clearData()
a:removeHeroArmature()
super.dispose(a)
end
