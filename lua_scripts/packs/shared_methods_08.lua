local S=require("packs.init").S
S[5251]=function(a,b,...)
super.ctor(a)
local c={...}
a._data=c[1]
a._proxy=LegionCrossServerMemberProxy:ins()
a:addNoter()
a:initLayout()
a:setOutSideClose(true)
end
S[5252]=function(a)
a._data={}
local b=g.databaseManager.superMapFodderRewardReader:getAllIds()
for c,d in pairs(b)do
local e=g.databaseManager.superMapFodderRewardReader:getRowById(d)
a._data[c]=e
end
end
S[5253]=function(a)
a.attrMap={}
if not a.dbData["skill_attributes"..a.curLevel]then
return
end
for b=1,a.curLevel do
g.attrUtil:addAttrs(a.attrMap,a.dbData["skill_attributes"..b])
end
end
S[5254]=function(a)
a.current_id=nil
a:removeHeroSound()
a:removeHeroView()
a:removeNoter()
a:removeRes()
a:clearArmatureRes()
if(a._resourcesUI)then
a._resourcesUI:dispose()
a._resourcesUI=nil
end
end
S[5255]=function(a)
a.panel=g.baseJsonUI:new("UI_armAndTreasure_explain")
a.lb_title=a.panel:getUIByName("Label_tGmdj")
a.listview=a.panel:getUIByName("ListView_show")
a:addWidget(a.panel)
a:setOutSideClose(true)
end
S[5256]=function(a)a:clearItem()if a.composeItem==nil then a.composeItem=ComposeItemPanel:new()a.layer:addChild(a.composeItem)end a.composeItem:setVisible(true)a.composeItem:init_index(a.currentSelectedButton)end
S[5257]=function(a)removeNotification(g.noteConst.COMPOSE_ADD_ICON,a)removeNotification(g.noteConst.REFINERY_SHOW,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.HERO_NEW,a)removeNotification(g.noteConst.HERO_DEL,a)end
S[5258]=function(a)
removeNotification(g.noteConst.FORMATION_PARTNER_ON,a)
removeNotification(g.noteConst.FORMATION_PARTNER_ON_OK,a)
removeNotification(g.noteConst.HERO_LV_UP_OK,a)
removeNotification(g.noteConst.FORMATION_HERO_HEROENCOURAGE_QUICK_LVUP,a)
removeNotification(g.noteConst.FORMATION_PARTNERS_DOWN,a)
end
S[5259]=function(a)
removeNotification(g.noteConst.FORMATION_PARTNER_ON_OK,a)
removeNotification(g.noteConst.HERO_LV_UP_OK,a)
removeNotification(g.noteConst.FORMATION_HERO_HEROENCOURAGE_QUICK_LVUP,a)
removeNotification(g.noteConst.FORMATION_HERO_HEROENCOURAGE_UNLOCK,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
S[5260]=function(a)removeNotification(g.noteConst.FRIEND_RECOMMEND_FRIEND_LIST,a)removeNotification(g.noteConst.FRIEND_ADD_FRIEND_TO_BLACK,a)removeNotification(g.noteConst.FRIEND_DEL_FRIEND,a)removeNotification(g.noteConst.FRIEND_CONSENT_FRIEND,a)removeNotification(g.noteConst.FRIEND_REFUSE_FRIEND,a)end
S[5261]=function(a)removeNotification(g.noteConst.HERO_REMOVE_ARMING_OK,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.NOTE_WASH_OK,a)removeNotification(g.noteConst.GODARM_ATTR_UPDATE,a)removeNotification(g.noteConst.NOTE_WASH_SAVE_OK,a)end
S[5262]=function(a)
removeNotification(g.noteConst.REBORN_CELL_SELECTED,a)
removeNotification(g.noteConst.REBORN_SHOW,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
removeNotification(g.noteConst.HERO_NEW,a)
removeNotification(g.noteConst.HERO_DEL,a)
end
S[5263]=function(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_fashion_handbook_point_gift_cell")
a:addChild(a._panel)
a.labelName=a._panel:getUIByName("Label_name")
a.labelState=a._panel:getUIByName("Label_state")
end
S[5264]=function(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_heroDress_handbook_gift_cell")
a:addChild(a._panel)
a.labelName=a._panel:getUIByName("Label_name")
a.labelState=a._panel:getUIByName("Label_state")
end
S[5265]=function(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_rankListCell_reward")
a:addChild(a.panel)
a.rankLab=a.panel:getUIByName("Label_rank")
a.rewardLV=a.panel:getUIByName("ListView_rewards")
end
S[5266]=function(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_armAndTreasure_explainItem")
a.lb_word=a.panel:getUIByName("Label_word")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
S[5267]=function(a)
super.dispose(a)
a:clearPic()
if a.icon then
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
end
a._data=nil
a._cb=nil
a.panel=nil
a._isSelect=nil
end
S[5268]=function(a)
super.initLayout(a)
a.panel_icon2:setVisible(false)
a.panel_icon1:setPositionX(55)
a.label_des_1:setText(lang("armRed_10"))
a.image_title:loadTexture("jsonUI/publicSource/word/public_word_title_baowu.png")
a.last_master_level=a:getMasterLevel()
end
S[5269]=function(a)
for b,c in ipairs(a.arm["dbItem"]["star_gift"])do
local d,e=c[1],c[2]
if(a.arm["star_rank"]<d)then
return e,d
end
end
end
S[5270]=function(a)
if a:checkCanRename()then
return true
end
if a:checkCanChangeIcon()then
return true
end
if a:checkCanSetPassword()then
return true
end
if a:checkCanSetQQ()then
return
end
g.alertSuspend:showAlert(lang("legion_setting_tip"))
end
S[5271]=function(a)
if not tolua.isnull(a._left_icon)then
a._left_icon:removeFromParentAndCleanup(true)
a._left_icon=nil
end
if not tolua.isnull(a._right_icon)then
a._right_icon:removeFromParentAndCleanup(true)
a._right_icon=nil
end
end
S[5272]=function(a)
local b=a:getMatchConfigDB()
local c={b.total_number,b.total_combat_power,b.sign_in_num}
for d,e in ipairs(a.Condition)do
if e<c[d]then
return false
end
end
return true
end
S[5273]=function(a)local b=a["_rewardLbl"..MAX_STAR_NUM]b:regTyperEndCb(a._motionEndCb)local c=g.databaseManager.astrolabeReader:getAstrolabeDto(a._pageDto.astrolabeIds[#a._pageDto.astrolabeIds])b:setText(c.description)end
S[5274]=function(a)local b=g.mainData.heroFormationData:getArmInfo(a.currentPosition).armingDetail for c=1,SLOT_NUM do local d=slot2Arm[c]local e=b[tostring(d)]a:checkSlot(c,e)end end
S[5275]=function(a)
local b=g.resPathConst.PublicSource.."icon/public_icon_redPoint.png"
local c=ImageView:create()
c:setAnchorPoint(CCPoint(0,0));
c:loadTexture(b)
c:setPosition(ccp(10,-5))
return c
end
S[5276]=function(a)
local b=function()
a:onSelectBook(a.select_book_id,a.select_book_index)
a.formationBookItemGroup:refreshOpenState()
end
g.moduleManager.open(g.panelNameConst.formationBookLevelUpPanel,{index=a.select_book_index,callback=b})
end
S[5277]=function(a)
local b={}
for c,d in ipairs(QUALITY_CONST)do
local e={}
e.bSelect=false
e.quality=d
b[c]=e
end
a.chapterLVA:resetData(b)
a.typeData=b
end
S[5278]=function(a)
local b={}
for c,d in ipairs(a:getGod())do
if d.upgrade_level>0 or d:isHasWashed()then
table.insert(b,d)
end
end
a:sortGodItemHeighten(b)
return b
end
S[5279]=function(a,b)
a._all_list={}
a._search_list={}
a:addDataToList(a._all_list,b.data)
a._all_list_num=tonumber(b.count)
a._list_Offset=tonumber(b.offset)+LegionCrossServerConst.PGGE_REQUEST_NUM
end
S[5280]=function(a,b)
a.args=b
a.type=b[1]
a.heroInfo=g.mainData.herosData:getMajorHeroInfo()
a._heroMotionId_astrolabe=a.heroInfo.record["motion_id"]
g.assetManager:loadRoleRes(a._heroMotionId_astrolabe)
end
S[5281]=function(a,b)
a.arm=b["arm"]
a.id_before=b["id_before"]
a.callback=b["callback"]
a.attr_before=b["attr_before"]
a.attr_after=b["attr_after"]
a.skill_id=b["skill_id"]
end
S[5282]=function(a,b)
a:initGreatSeal()
local c=toarray(b)
for d,e in pairs(c)do
a.greatSealMap[e["tid"]]:setData(e)
end
a.calculateFlag=true
a:checkRedPoint(true)
end
S[5283]=function(a,b)
for c,d in ipairs(a.UserExList)do
if b.Uid==d.Uid then
b.PvPKillNum=d.PvPKillNum
b.PvEKillNum=d.PvEKillNum
return
end
end
b.PvPKillNum=0
b.PvEKillNum=0
end
S[5284]=function(a,b)
local c=a.proxy.switchArray
if#c<1 then return end
a.menu:setOpenSwitchData(c)
a.funcMenu:setOpenSwitchData(c)
a.activityMenu:setOpenSwitchData(c)
a.proxy.switchArray={}
end
S[5285]=function(a,b)
local c=function(...)
a:removeFightBeginUI()
b()
end
local d=a.data["myFightData"]
d.cb=c
a.ui=PVPFightStartUI:new(d)
a:addWidget(a.ui)
end
S[5286]=function(a,b)
local c=nil
local d=a:getIdsByConditionStr(string.format('composit_hero_id = "%d"',b));
if not next(d)then return c end
if 0<#d then
c=d[1]
return c
end
return c
end
S[5287]=function(a,b,c)a.proxy=ArmProxy:ins()a:regNote()a:initLayout()a:loadRes()a.isBtnClickValid=true if a.proxy.hide_awakeAdvanceTip==nil then a.proxy.hide_awakeAdvanceTip=true end end
S[5288]=function(a,b,c)
super.ctor(a)
a._shopType=c.type
a._proxy=c.proxy
a._callback=c.callback
a:_init()
regNotification(g.noteConst.NOYR_CLEAR_CHECK_DATA,a.resetCommonQuickPanel,a)
end
S[5289]=function(a,b,c)super.ctor(a,b,c)a._proxy=ArmProxy:ins()a._proxy:resetBaowoAdvanceCostItems()a:addNoter()a:initLayout()a._lst_send_success=true a._bag_is_update=true end
S[5290]=function(a,b,c)
super.ctor(a,b,c)
a.npc_data=c.npc_data
a.proxy=BabelTowerProxy:ins()
a:_addNoter()
a:_initLayout()
a:_initListView()
a:_initData()
end
S[5291]=function(a,b,c)
if b then
local d=require("game.modules.heroSoulStone.SoulStoneProxy"):ins():checkCanAddSoulStone(c.htid)or false
if not d then
local e=b:getSoulStoneInfo()
if e then
e:removeAllItem()
end
end
end
end
S[5292]=function(a,b,c)local d d=CCProgressTimer:create(b)d:setType(kCCProgressTimerTypeBar)d:setMidpoint(ccp(0,0))d:setBarChangeRate(ccp(0,1))d:setPercentage(c)return d end
S[5293]=function(a,b,c)local d={}local e=g.databaseManager.levelUpExpReader local f=a.item.dbItem.en_id for h=b,c do d[h]=e:getNextLevelNeedExpById(f,h)end return d end
S[5294]=function(a,b,c,d)
g.network:sendMsg(g.netConst.CS_FORGE_CHOOSEROUTEARM,function(e,f)
a:onArmChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
S[5295]=function(a,b,c,d)
g.network:sendMsg(g.netConst.CS_FORGE_CHOOSEROUTEPET,function(e,f)
a:onPetChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
S[5296]=function(a,b,c,d)
g.network:sendMsg(g.netConst.CS_FORGE_CHOOSEROUTETREASURE,function(e,f)
a:onTreasureChooseRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
S[5297]=function(a,b,c,d)local e=g.userHeadManager:getUserHead(nil,nil,60,60,b,nil,d,c)e:ignoreAnchorPointForPosition(false)e:setAnchorPoint(ccp(0,0))return e end
S[5298]=function(a,b,c,d,e,f)
d.route=e
d:_init()
d:_calculateAttr()
sendNotification(g.noteConst.ARM_TO_GOLD_OK,d)
sendNotification(g.noteConst.ARM_ATTR_CHANGE)
if f then
f()
end
end
S[5299]=function(a,b,c,d,e,f)
d.route=e
d:_init()
d:_calculateAttr()
sendNotification(g.noteConst.PET_TO_GOLD_OK,d)
sendNotification(g.noteConst.ARM_ATTR_CHANGE)
if f then
f()
end
end
S[5300]=function(a)
a.armBg=BaseItemBigIcon:new()
a.armBg:setItemInfo(a.arm)
a.panel_arm:addChild(a.armBg,1)
a.armBg:setPosition(ccp(0,150))
a.armBg:playFloat()
end
S[5301]=function(a)
a.armBg=BaseItemBigIcon:new()
a.armBg:setItemInfo(a.brochure)
a.panelEffect:addChild(a.armBg,1)
a.armBg:setPosition(ccp(0,0))
a.armBg:playFloat()
end
S[5302]=function(a)
a.bgLayer=a:createLayer()
a.mainLayer=a:createLayer()
a.topLayer=a:createLayer()
a:addChild(a.bgLayer)
a:addChild(a.mainLayer)
a:addChild(a.topLayer)
end
S[5303]=function(a)
g.assetManager:loadRes(string.format("%s%s",ARM_PATH,TURNCARD_UP_ARM))
g.assetManager:loadRes(string.format("%s%s",ARM_PATH,TURNCARD_DOWN_ARM))
g.assetManager:loadRes(string.format("%s%s",ARM_PATH,TURNCARD_DOWN_CIRCLE_ARM))
end
S[5304]=function(a)g.assetManager:loadRes(string.format("%s%s",ARM_PATH1,ENVELOPE_FLASH_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH1,ENVELOPE_STAR_ARM))g.assetManager:loadRes(string.format("%s%s",ARM_PATH2,ENVELOPE_LOOP_ARM))end
S[5305]=function(a)
g.assetManager:removeRes(string.format("%s%s",ARM_PATH,TURNCARD_UP_ARM))
g.assetManager:removeRes(string.format("%s%s",ARM_PATH,TURNCARD_DOWN_ARM))
g.assetManager:removeRes(string.format("%s%s",ARM_PATH,TURNCARD_DOWN_CIRCLE_ARM))
end
S[5306]=function(a)g.assetManager:removeRes(string.format("%s%s",ARM_PATH1,ENVELOPE_FLASH_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH1,ENVELOPE_STAR_ARM))g.assetManager:removeRes(string.format("%s%s",ARM_PATH2,ENVELOPE_LOOP_ARM))end
S[5307]=function(a)
super.ctor(a)
a._type=a._list_type
a._list_send_server={}
a._search_send_server={}
a._proxy=LegionCrossServerJoinProxy:ins()
a._proxy:checkDataAvialable(function(...)a:dataReady()end)
end
S[5308]=function(a)
for b=1,3 do
a._panelList[b]:setVisible(false)
end
for c=1,3 do
a["_btnPull"..c]:setVisible(true)
a["_btnPull"..c.."_1"]:setVisible(false)
end
end
S[5309]=function(a)if SwapConst.OP_HERO==a._type then a:updateNewAddInfo()if not a._is_play_effect and a._lst_send_success and a._is_update_data then a:playSwapSuccessEffect()else a:checkAddInfo()a._proxy:resetCanSwapDataByType(a._type)end end end
S[5310]=function(a)if SwapConst.OP_HERO~=a._type then a:updateNewAddInfo()if not a._is_play_effect and a._lst_send_success and a._is_update_data then a:playSwapSuccessEffect()else a:checkAddInfo()a._proxy:resetCanSwapDataByType(a._type)end end end
S[5311]=function(a)
if a._icon then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
if a.effectSprite then
a.effectSprite:dispose()
a.effectSprite:removeFromParentAndCleanup(true)
a.effectSprite=nil
end
super.dispose(a)
end
S[5312]=function(a)
if a._schedulerId then
CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(a._schedulerId)
a._schedulerId=nil
end
g.assetManager:removeRes(MAP_NPC)
g.assetManager:removeRes(MAP_XJD1)
g.assetManager:removeRes(MAP_XJD2)
end
S[5313]=function(a)
if a.godArmArmatrueView then
a.godArmArmatrueView:removePetView()
a.godArmArmatrueView:dispose()
a.godArmArmatrueView=nil
end
if a.halidom_eff then
a.halidom_eff:dispose()
a.halidom_eff:removeFromParentAndCleanup(true)
a.halidom_eff=nil
end
end
S[5314]=function(a)
if a.userOtherDto.BaseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_MARCH then
a.Image_zhuangtai:setVisible(true)
a.Image_zhuangtai2:setVisible(false)
else
a.Image_zhuangtai:setVisible(false)
a.Image_zhuangtai2:setVisible(true)
end
end
S[5315]=function(a)
if a.userOtherDto.BaseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_MARCH then
a.Image_zhuangtai:setVisible(true)
a.Image_zhuangtai2:setVisible(false)
else
a.Image_zhuangtai:setVisible(false)
a.Image_zhuangtai2:setVisible(true)
end
end
S[5316]=function(a)
if a.userOtherDto.BaseUserWarInfo.State==g.superMapFodderConst.EGuildWarUserState.GWUS_MARCH then
a.Image_zhuangtai:setVisible(true)
a.Image_zhuangtai2:setVisible(false)
else
a.Image_zhuangtai:setVisible(false)
a.Image_zhuangtai2:setVisible(true)
end
end
S[5317]=function(a)
if(a.callback)then
a.callback(a.id)
end
if(a.armature)then
a.armature:removeFromParentAndCleanup(true)
a.armature=nil
g.mainData.userdata.dress_new[a.id]=nil
end
end
S[5318]=function(a)
if(g.mainData.userdata.pet_close==true)then
a.jsonUI:getUIByName("Panel_image_slot8"):setVisible(false)
return
end
if g.mainData.userdata.godArm_close then
a.jsonUI:getUIByName("Image_slot9"):setVisible(false)
end
end
S[5319]=function(a)local b for c=1,4 do local d=a.item:getLastRealWashId(c)if d then g.alertSuspend:showAlert(lang"translate_1086")return end end g.moduleManager.open(g.panelNameConst.godArmAttrTranslatePanel,a.item)end
S[5320]=function(a)
local b=CCSize(a.mapSize.width,a.mapSize.height)
local c=CCSize(b.width/a.scaFactor,b.height/a.scaFactor)
a.Panel_small_map:setContentSize(c)
a:changePosNode()
end
S[5321]=function(a)
local b=PlayerTitleIcon:new()
a.panel_playerTitle:addChild(b)
a.playerTitle=b
a.playerTitle.imageTitle:setAnchorPoint(CCPoint(0.5,0))
a.playerTitle.labelTitle:setAnchorPoint(CCPoint(0.5,0))
end
S[5322]=function(a)
local b=a._fazhenImg
local c=CCArray:create()
c:addObject(CCDelayTime:create(20/60))
c:addObject(CCFadeOut:create(12/60))
b:runAction(CCSequence:create(c))
end
S[5323]=function(a)local b=a._layout local c=CCArray:create()c:addObject(CCDelayTime:create(20/60))c:addObject(CCFadeOut:create(12/60))b:runAction(CCSequence:create(c))end
S[5324]=function(a)
local b=a._proxy:getRemoveIndex()
a._member_list=a._proxy:getMemberList()
a._apply_list=a._proxy:getApplyList()
if a._list_adapter then
a._list_adapter:removeDataAt(b)
end
a:updateTypeLayer()
end
S[5325]=function(a,b)
a.RaffleMessageItem:setState()
if b==1 then
if a.left_num<=0 then
local c=lang("gold_num_useup")
g.alertSuspend:showAlert(c)
return
end
end
a._proxy:sendTicketRaffleServer(a.show_pos,b)
end
S[5326]=function(a,b)a.arm=b.arm a.id_before=b.id_before a.callback=b.callback a.attr_before=b.attr_before a.attr_after=b.attr_after a.rank_before=b.rank_before a.skill_id=b.skill_id end
S[5327]=function(a,b)
g.network:sendMsg(a:_moduleRequestMethodName(),function(c,d)
a._dataClass:parseData(c)
if a._dataClass:checkErrorStr(c)then
if b then b()end
end
end,{})
end
S[5328]=function(a,b)
super.ctor(a)
a.map_id=b.map_id
a.data=b.data
a.proxy=GodAnimalExploreProxy:ins()
a:loadRes()
a:initlayout()
a:addNoter()
a:refreshUI()
end
S[5329]=function(a,b)
super.ctor(a,b)
a.proxy=FormationProxy:ins()
a.effect_name_map={}
a:initLayout()
a:regNote()
a.proxy:sendGetRequset(function()a:dataReady()end)
end
S[5330]=function(a,b)
if a._dtoTb[b]then return a._dtoTb[b]end
local c=a:getRowById(b)
local d=CopyDto:new()
d:parseDB2Dto(c)
a._dtoTb[b]=d
return d
end
S[5331]=function(a,b)
if b and a._img_icon_bg then
a:removeUserHead()
a._img_icon=b
a._img_icon:ignoreAnchorPointForPosition(false)
a._img_icon:setAnchorPoint(ccp(0.5,0.5))
a._img_icon_bg:addNode(a._img_icon)
end
end
S[5332]=function(a,b)
if#b<=4 then
a.listView_hero:setPositionX(a.listView_hero:getPositionX()+(a.listView_hero:getSize().width-105*#b-10*(#b-1))/2)
end
end
S[5333]=function(a,b)
local c=CCArray:create()
c:addObject(CCScaleTo:create(10/60,1.3))
c:addObject(CCScaleTo:create(5/60,1))
b:runAction(CCSequence:create(c))
end
S[5334]=function(a,b)local c=a.item_cost[b]if c then local d,e=c[1],c[2]g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=d})end end
S[5335]=function(a,b)
local c=a.show_pos+b
if c<1 then
a.show_pos=1
elseif c>a.max_page then
a.show_pos=a.max_page
else
a.show_pos=c
end
a:updateLayer()
a:playAudio()
end
S[5336]=function(a,b)
local c=b["armInfo"]["armingDetail"]
for d=1,SLOT_NUM do
local e=slot2Arm[d]
local f=c[tostring(e)]
if(f)then
a:slotAddItem(d,f)
end
end
end
S[5337]=function(a,b)
local c=g.timeUtil:getDateByTime(b)
local d=string.format(lang("translate_3757"),
c.year,c.month,c.day,
c.hour,c.min,c.sec
)
return d
end
S[5338]=function(a,b)
local c=heroTitleData.titleData[b]
if c.equipTitleId then
return 10000
end
if c.equipAttrTitleId then
return 1000
end
if a:checkTitleAct(c)then
return 10
end
if c.data>=1 then
return 100
else
return 0
end
end
S[5339]=function(a,b,c)
super.ctor(a)
a._proxy=SuperMapMapProxy:ins()
a:initData(c)
a:initLayout()
a:addNoter()
a:setOutSideClose(true)
sendNotification(g.superMapConst.CC_HIDE_MAP_ITEMS,false)
end
S[5340]=function(a,b,c)
super.ctor(a,b)
a:_initLayout()
a._dto=g.databaseManager.copyReader:getCopyInfoById(c.copyId)
a._gotRewardCb=c.cb
a:_refreshLayout()
a:setOutSideClose(true)
end
S[5341]=function(a,b,c)
super.ctor(a,b,c)
a.arm=c[1]
a.cb=c[3]or c[2]
a:initLayout()
a:setOutSideClose(true)
a:initDes()
end
S[5342]=function(a,b,c)
for d,e in pairs(b)do
if e:canInterface()then
local f=((c)and{1}or{0})[1]
e:onInterface(nil,f)
return
end
end
end
S[5343]=function(a,b,c)if b.changeHeroId and#b.changeHeroId>0 then local d=proxy:getHeroAttr()g.mainData.herosData:getMajorHeroInfo():astrolabeChangeHtid(b.changeHeroId)proxy:showAstrolabeOkPanel(b,d,c)end end
S[5344]=function(a,b,c)
local d=clone(b)
for e,f in pairs(c or{})do
d[f[1]]=(d[f[1]]or 0)+f[2]
end
return d
end
S[5345]=function(a,b,c)
local d=math.abs(c.x-b.x)
local e=math.abs(c.y-b.y)
if(d<5 and e<5)then
a:onTouchPanel()
end
end
S[5346]=function(a,b,c,d)
d=d or 0
local e="local data;%s;return data"
e=string.format(e,b)
local f=loadstring(e)()
if d and d>0 then
f=f+d/100
end
return f
end
S[5347]=function(a,b,c,d,e)if b.ret=="notFriend"then g.alertSuspend:showAlert(lang"friend_42")return end if b.ret=="ok"then g.mainData.friendData:addTodayPresentUids(e)if d then d()end end end
S[5348]=function(a,...)
super.ctor(a,...)
for b,c in ipairs(sortList)do
a.sortTable[c]=b
end
a.ployItemMap={}
a.ployItemSlot={}
a:setCalculateFlag()
a:regNote()
end
S[5349]=function(a)
DragManager:ins():clearSlotList()
for b,c in ipairs(pos_list)do
local d="solt"..c
local e="Panel_frame"..c
a[d]=a:_creatFormationSlot(a._layout:getUIByName(e),c)
end
end
S[5350]=function(a)
DragManager:ins():clearSlotList()
for b,c in ipairs(pos_list)do
local d="solt"..c
local e="Panel_frame"..c
a[d]=a:creatFormationSlot(a.panel:getUIByName(e),c)
end
end
S[5351]=function(a)
a._layout=g.baseJsonUI:new("UI_cuplicate_copyDialog")
a:addChild(a._layout)
a._dialogLbl=a._layout:getUIByName("Label_string")
a._bgImg=a._layout:getUIByName("Image_4")
a._layout:setVisible(false)
end
S[5352]=function(a)
a.hid_index_map={}
local b={}
for c,d in ipairs(attack_sep_list)do
b[d]=c
end
for e,f in pairs(a.list)do
a.hid_index_map[f]=b[e]
end
end
S[5353]=function(a)
a.panel=g.baseJsonUI:new("UI_challenge_rewardReview")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[5354]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_geren_zhanbao")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[5355]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_geren_zhanbao_cell")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[5356]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_geren_zhanbao_cell_fb")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[5357]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_geren_zhanbao_fb")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[5358]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_juntuan_zhanbao")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[5359]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_juntuan_zhanbao_cell")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[5360]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_juntuan_zhanbao_cell_fb")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[5361]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_juntuan_zhanbao_fb")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[5362]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_onHook_cell")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[5363]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_qiangdi_cell")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[5364]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_samll_map_cell1")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[5365]=function(a)
a.startSpeakBtn:setColor(ccc3(0xff,0xff,0xff))
a.voiceShader.panel:removeFromParentAndCleanup(true)
a.voiceShader={}
if a.volumeTimer then
g.timerManager:removeTimer(a.volumeTimer)
a.volumeTimer=nil
end
end
S[5366]=function(a)
a:clearAllEntities()
for b,c in ipairs(a.entityPool)do
if c.dispose then
c:dispose()
end
end
a.entityPool={}
if a.batchNode then
end
a:removeResCache()
super.dispose(a)
end
S[5367]=function(a)
a:clearPanel()
if a.panel_brochure==nil then
a.panel_brochure=BrochureInfoUIAdapter:new()
a.panel_brochure:setDbItem(a._brochureDbItem)
a:addWidget(a.panel_brochure.panel)
end
a.panel_brochure.panel:setVisible(true)
end
S[5368]=function(a)
a:removeNote()
a.proxy=nil
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
if a._timeLblAdapter then
a._timeLblAdapter:dispose()
a._timeLblAdapter=nil
end
super.dispose(a)
end
S[5369]=function(a)
a:removeNoter()
a.attack_listViewAdapter:dispose()
a.defense_listViewAdapter:dispose()
a.fight_listViewAdapter:dispose()
sendNotification(g.superMapConst.CC_HIDE_MAP_ITEMS,true)
a._proxy=nil
a:removeTime()
super.dispose(a)
end
S[5370]=function(a)
a:removeNoter()
a:removeRes()
if a._effect_util then
a._effect_util:dispose()
a._effect_util=nil
end
if a._listViewAdapter_open then
a._listViewAdapter_open:dispose()
a._listViewAdapter_open=nil
end
super.dispose(a)
end
S[5371]=function(a)
for b,c in ipairs(a.partner)do
if(c==0)then
local d=g.mainData.userdata.hero_partner_map[b]
if(g.mainData.userdata.level>=d)then
return false
end
end
end
return true
end
S[5372]=function(a)
if a._heroItemMap then
for b,c in pairs(a._heroItemMap)do
c:dispose()
end
a._heroItemMap=nil
for d=1,8 do
a.panel:getUIByName("Panel_order"..d):removeAllChildrenWithCleanup(true)
end
end
end
S[5373]=function(a)
if a._icon then
if(a.item)then
local b,c,d=g.qualityColourConst.getColourByQualityId(a.item["dbItem"]["quality"])
a.labelName:setColor(ccc3(b,c,d))
end
end
end
S[5374]=function(a)
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
if a._resourcesUI then
a._resourcesUI:dispose()
end
a._resourcesUI=nil
a:removeNoter()
a:removeBindable()
super.dispose(a)
end
S[5375]=function(a)if a.icon==nil then a.icon=ShopItemIcon:new()a.icon:setIconInfoByTb(a._data.rewardFormat)a.img_slot:addChild(a.icon)else a.icon:setIconInfoByTb(a._data.rewardFormat)end end
S[5376]=function(a)if not a.panel or(tolua and tolua.isnull and tolua.isnull(a.panel))then return end local b=FormationUtil:getPositionRpState()for c,d in ipairs(b)do a:showUiPointByIndex(c,d)end end
S[5377]=function(a)
if(a:isBuddyFull()==false)then
for b,c in pairs(g.mainData.herosData.heroInfoMap)do
if(a.unionMap[c["record"]["prototype"]]==nil)then
return true
end
end
end
return false
end
S[5378]=function(a)
local b=Layout:create()
b:setSize(g.config.designSize);
b:setBackGroundColorType(LAYOUT_COLOR_SOLID)
b:setBackGroundColor(ccc3(0,0,0))
b:setTouchEnabled(true)
b:setBackGroundColorOpacity(0)
return b
end
S[5379]=function(a)local b=a.proxy:checkGetRewardById(a.id)local c=a.proxy:getRewardMaxNum()+1 if b then return 1 elseif a.proxy.dayNum>=a.id and c==a.id then return 2 end return 3 end
S[5380]=function(a)
local b=a.proxy:isForever()
if b then
a.lb_time:setVisible(false)
a.lb_note:setVisible(false)
else
a.lb_time:setVisible(true)
a.lb_note:setVisible(true)
a:_initCloseTime()
end
end
S[5381]=function(a)
local b=a.skillMap[0]
for c,d in ipairsByKey(a.skillMap)do
if a.progress_level>=c then
b=d
else
break
end
end
local e=g.databaseManager.skillReader:getRowById(b)
return e.desc
end
S[5382]=function(a)
local b=a:getDb()
a.GuildId=a.InitGuildId
a.BuildHP=b.build_blood or 0
for c,d in pairs(a.DoBattleQueue)do
if d then
d:dispose()
end
end
a.DoBattleQueue={}
end
S[5383]=function(a)
local b=g.mainData.heroFormationData
for c=1,HeroConst.FORMATION_HERO_MAX do
local d=b.position[c]
if(d)then
local e=a:_getPositionHaveSpiritToFit(c)
if(e)then return true end
end
end
return false
end
S[5384]=function(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_bag=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_master=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_explain=g.soundConst.SOUND_UI_NORMAL_BACK b.Image_attr=g.soundConst.SOUND_UI_NORMAL_BACK return b end
S[5385]=function(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_formation=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_next=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_last=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_add=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[5386]=function(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_left=g.soundConst.SOUND_CHANGE_PAGE_BTN b.Button_right=g.soundConst.SOUND_CHANGE_PAGE_BTN b.Button_change=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_takeOff=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[5387]=function(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_refinery=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_addLimit=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_sell=g.soundConst.SOUND_REFINERY_BTN b.Button_sweep=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[5388]=function(a)local b={}b.Button_use=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_add10=g.soundConst.SOUND_BAG_OPEN_GRID_BTN b.Button_reduce10=g.soundConst.SOUND_BAG_OPEN_GRID_BTN b.Button_min=g.soundConst.SOUND_BAG_OPEN_GRID_BTN b.Button_max=g.soundConst.SOUND_BAG_OPEN_GRID_BTN return b end
S[5389]=function(a,b)
a._taskRecord[tostring(b)].status=3
local c=a._taskDbReader:getRowById(b).reward
g.rewardManager:addRewardsByFixTb(c,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)
end
S[5390]=function(a,b)
b=b or 1
local c={}
for d,e in ipairs(a.dbItem["progress_add"])do
local f=e[1]
local g=e[2]*b
c[f]=g
end
return c
end
S[5391]=function(a,b)
for c,d in pairs(b or{})do
local e=a.entities[c]
if e and d.x and d.y then
e:setPosition(ccp(d.x,d.y))
end
end
end
S[5392]=function(a,b)
if a.effectSpriteDown then
a.effectSpriteDown:setScale(b)
end
if a.effectSpriteUp then
a.effectSpriteUp:setScale(b)
end
if a.spine_other then
a.spine_other:setScale(b)
end
a.icon:setScale(b)
end
S[5393]=function(a,b)
if b==0 then b=1 end
if a:checkHasId(b)then
local c=a:getRowById(b)
local d=a:getIdsByConditionStr(string.format('chapter = "%d"',c.chapter))
return d
else
return 0
end
end
S[5394]=function(a,b)
if(a._itemIcon)then
a._itemIcon:removeFromParentAndCleanup(true)
a._itemIcon=nil
end
a._itemIcon=BaseItemIcon:new()
a._itemIcon:setTemplateId(b,100)
a.img_icon:addChild(a._itemIcon)
end
S[5395]=function(a,b)
if(a._itemIcon)then
a._itemIcon:removeFromParentAndCleanup(true)
a._itemIcon=nil
end
local c=BaseItemIcon:new()
c:setTemplateId(b,100)
a._itemIcon=c
a.img_icon:addChild(c)
end
S[5396]=function(a,b)
local c=a.arm["dbItem"]["red_cost"]
local d=c[b]
if(d)then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=d[1]})
end
end
S[5397]=function(a,b)
local c=a.arm["dbItem"]["upgrade_cost_item"]
local d=c[1][b]
if(d)then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=d})
end
end
S[5398]=function(a,b)local c=a.datas[tostring(b)]if not c then return false end for d,e in pairs(c.active_one)do if e.isGet==1 and e.isReceive==0 then return true end end return false end
S[5399]=function(a,b)
local c=b[3]
if b[7]and b[7]>g.mainData.userdata.level then
return false
end
if a.limitBtnCheckFuns[c]then
return a.limitBtnCheckFuns[c](b)
end
return true
end
S[5400]=function(a,b)local c={}for d,e in ipairs(b)do local f=a:getBallEffect()table.insert(c,f)f:setPosition(e:getPosition())a:addNode(f)end return c end
S[5401]=function(a,b,c)a._listViewAdapter:selectedIndex(b)a._copyId=c.copyId g.mainData.gameAssistantData:setConfigById(a.__data.id,{copyId=a.chapterId,strongh=a._copyId})a:setRewardList()end
S[5402]=function(a,b,c)
super.ctor(a)
a._proxy=CleanBattleBossProxy:ins()
a._dataClass=g.mainData.cleanBattleBossData
a._tempWidgetTable={}
a._type=c or-1
a._listView=nil
a:dataReady()
end
S[5403]=function(a,b,c)
super.ctor(a)
a.enter_soundId=c
a.proxy=FashionProxy:ins()
a.proxy:init()
a.motion_id_map={}
a:addNoter()
a:loadRes()
a:initLayout()
end
S[5404]=function(a,b,c)
super.setData(a,b,c)
a.orderLab:setText(string.format(lang("arena_5"),c))
a.itemLVA:resetData(b.reward)
AudioEngine.playEffectByID(g.soundConst.SOUND_DOTA_CELL_SHOW)
end
S[5405]=function(a,b,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
g.moduleManager.open(g.panelNameConst.formationHeroDetail,{a._data.hid,nil,nil,a.proxy:getAllHeroIds()})
end
end
S[5406]=function(a,b,c)if not a._numLbl then return end local d=g.mainData.userdata:getEnergy()local e=g.mainData.userdata:energyLimit()a:_showNumberAction(a._numLbl,d,"/"..e,c)end
S[5407]=function(a,b,c)if not a._numLbl then return end local d=g.mainData.userdata:getExecution()local e=g.mainData.userdata:excuLimit()a:_showNumberAction(a._numLbl,d,"/"..e,c)end
S[5408]=function(a,b,c)
local d=GreatSealDragSlot:new()
local e=a.panel:convertToWorldSpace(ccp(0,0))
d:setOffset(e.x>0)
d:regUI(b)
d:setIndex(c)
return d
end
S[5409]=function(a,b,c)local d=a.item.dbItem.skill_level_up for e,f in ipairs(d)do if b==f[1]and c<f[2]then return true,f[2]end end return false,nil end
S[5410]=function(a,b,c)
local d=nil
d=CCProgressTimer:create(b)
d:setType(kCCProgressTimerTypeBar)
d:setMidpoint(ccp(0,0))
d:setBarChangeRate(ccp(0,1))
d:setPercentage(c)
return d
end
S[5411]=function(a,b,c,d,e)
a._runInfo.remainTime=b
a._runInfo.startPos={["x"]=d,["y"]=e}
a._runInfo.remainLen=c
a._runInfo.end_time=a.data.end_time
end
S[5412]=function(a,b,c,d,e)
local f=HeroIcon:new()
f:setIconHeadPic("hero/"..b)
f:setIconQuality(c)
f:addIconTag(d)
f:setType(80)
a:addIconEvnet(f,e)
return f
end
S[5413]=function(a)a._isOk=nil a:removeNote()g.assetManager:removeRes"formation/zhuangbeiTX_cheng_taozhuang"g.assetManager:removeRes"common/baoshihechengTX_hebing"a.proxy.currentSelectItemTid=nil if a._listViewAdapter then a._listViewAdapter:dispose()a._listViewAdapter=nil end super.dispose(a)end
S[5414]=function(a)a:createCellAttrs()a.record=a.item.dbItem a.isProgressMax=a.item.progress_level>=a.item:getProgressMax()if a.isProgressMax then a:updateValue_max()else a:updateValue_normal()end a:updateGift()end
S[5415]=function(a)
if a._end_info then
g.mainData.legionBattleFightData:clearTeamListByCity(a._city_id,a._round)
g.mainData.legionBattleFightData:clearAttackInfo(a._city_id,a._round)
g.moduleManager.backScene()
else
a._proxy:sendLeaveFight()
end
end
S[5416]=function(a)
if a.proxy.selectedItemsTmpMap[a._data.id]~=nil then
a._isSelect=true
else
a._isSelect=false
end
if a._isSelect==false then
a.img_right:setVisible(false)
else
a.img_right:setVisible(true)
end
end
S[5417]=function(a)
if(g.mainData.userdata.dress_new[a.id])then
a.armature=UIEffectUtil:playArmature("newziUI",nil,ccp(105,90),0,a)
a.armature:setAnchorPoint(ccp(1,0.5))
end
end
S[5418]=function(a)
local b=GodAnimalArmatureView:new()
if(a.arm["dbItem"]["lh_id"])then
b:addLihui(a.arm["dbItem"]["lh_id"])
else
b:addArmature(a.arm["dbItem"]["motion_id"])
end
return b
end
S[5419]=function(a)
local b=#PAGE_INDEX
a._button_left:setVisible(a._curIndex>1)
a._button_right:setVisible(a._curIndex<b)
a._image_bg1:setVisible(a._curIndex==1)
a._image_bg2:setVisible(a._curIndex==2)
end
S[5420]=function(a)
local b={}
b["Button_activate"]=function()
g.bindableDataChecker:checkDataAvialable(
function()g.moduleManager.open(g.panelNameConst.playerTitlePanel,{page=3})end,
{g.mainData.playerTitleData}
)
end
return b
end
S[5421]=function(a)
local b={}
b["Button_starUp"]=
function()
GodArmBookData:starUp(a.initData,a.giftData)
end
for c=1,4 do
b["Image_frame"..c]=function()a:onTouchCostSlot(c)end
end
return b
end
S[5422]=function(a,b)
if a._selectDataList==nil then return false end
if a._selectDataList[b.dbItem.quality]==nil then return false end
if a._selectDataList[b.dbItem.quality][b.id]==nil then return false end
return true
end
S[5423]=function(a,b)
if b<=0 then
a.Image_progressBg:setVisible(false)
UIEffectUtil:playScaleTo2(a.Image_defeat,2,0.8,1,10,12,13)
else
a.Image_defeat:setVisible(false)
a.Image_progressBg:setVisible(true)
end
end
S[5424]=function(a,b)
if not b or type(b.isCanProgress)~="function"then
return false
end
if(b:isCanProgress()==false)then
return false
end
if(HeroProxy:ins():isHeroCanProgress(b)==false)then
return false
end
return true
end
S[5425]=function(a,b)
if#b["attr"]>0 then
return b["attr"][1][2]
end
if#b["per_attr"]>0 then
return string.format("%s%%",b["per_attr"][1][2]/100)
end
end
S[5426]=function(a,b)
local c=a.arm["dbItem"]["star_cost"][1]
if(c and c[b])then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=c[b]})
end
end
S[5427]=function(a,b)local c=a.proxy.boxData[b].key_id local d=a.proxy.boxData[b].count_string local e=a.proxy.boxOpenData[c].open_times or 0 return d-(e%d)-1 end
S[5428]=function(a,b)
local c=g.databaseManager.heroReader:getRowById(b)
local d=c["default_sound"]
local e=#d
if(e>0)then
local f=math.random(1,e)
return d[f]
end
return nil
end
S[5429]=function(a,b)
local c=g.mainData.herosData:getMajorHeroInfo()
local d=g.userHeadManager:getUserHead(g.pid,nil,100,100,b,"info_getUserHead",c:getQuality(),g.mainData.userdata.dress_id)
return d
end
S[5430]=function(a,b)local c=0 for d,e in pairs(a.bagGodAnimalMap)do if not(e:isReinforced()or e:isProgressed())then if e.dbItem.id==b then c=c+1 end end end return c end
S[5431]=function(a,b)local c=0 if not a:checkGodAnimalByTempId(b)then local d=false if a:checkGodAnimalFormationByTempId(b)then d=true end if not d then c=c+1 end end if c>0 then return false else return true end end
S[5432]=function(a,b)
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=b
c.path="common/"
a.effectSpriteDown=g.actionDisplayManager:getActionSprite(c)
a:addNode(a.effectSpriteDown)
a.effectSpriteDown:play()
end
S[5433]=function(a,b)
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=b
c.path="common/"
a.effectSpriteUp=g.actionDisplayManager:getActionSprite(c)
a:addNode(a.effectSpriteUp)
a.effectSpriteUp:play()
end
S[5434]=function(a,b,c)
a.network:sendMsg(
g.netConst.CS_CC_GET_MARCH_TIME,
function(b,d)
if b.err==0 and c then
c(b.ret)
else
a:dealRespErrCode(b.err)
end
end,
{b}
)
end
S[5435]=function(a,b,c)
super.ctor(a,b,c)
a.attrAdd=c.attrAdd
a.skillAdd=c.skillAdd
a.cb=c.cb
a:initLayout()
a:initData()
a:play(a.cb)
end
S[5436]=function(a,b,c)
super.setData(a,b,c)
a._type=b.type
a._data=b.data
a._is_have=b.is_have
a:setCellInfo(a._data)
a:initSelected()
a:initTip()
end
S[5437]=function(a,b,c)
if b and c then
local d=g.mainData.legionCrossServerMemberData:removeMemberList(b,c)
if d>0 then
a._all_member_num=a._all_member_num-1
end
a._removeIndex=d
sendNotification(g.netConst.CS_LEGION_CROSS_SERVER_KICKMEMBER)
end
end
S[5438]=function(a,b,c)
if not b or not c then
return
end
for d,e in pairs(c)do
local f=CCArmature:create(e)
f:setVisible(false)
b:addNode(f)
a._effect_cache[e]=f
end
end
S[5439]=function(a,b,c)
local d=a.listView:getCellByCellTypeFromPool("ArmSelectItem")
if d~=nil then
return d
end
d=a.cellClass:new()
d:setCellType("ArmSelectItem")
d.callback_close=function()a:close()end
return d
end
S[5440]=function(a,b,c)
local d=b.gold_get_attr_Map
local e=b.gold_get_attr_allMap
local f=b.goldGiftAttrMap
local g=(d[c]or 0)
+(e[c]or 0)+(f[c]or 0)
return g
end
S[5441]=function(a,b,c,d)
if b==nil then
Logger.showFatal("LinkTargetManager.linkById中的linkId为nil")
return
end
local e=LinkTargetTypeConst.TARGET_TYPE_IDS[b]
if e==nil then
Logger.showFatal("LinkTargetManager.linkById没有实现的链接ID:"..b)
return
end
a:link(e,c,d)
end
S[5442]=function(a,b,c,d)if b=="ok"then local e={}e.type=g.priceTypeConst.ITEM e.id=d e.number=c[2]g.moduleManager.open(g.panelNameConst.gainSignalItemShowPanel,e)end end
S[5443]=function(a,b,c,d,e)
if b and b>1 then
a._effect_util:setSpeedScale(0.5)
else
a._effect_util:setSpeedScale(1)
end
a._effect_util:playSucessEffect("dianliang",b,c,d,nil,nil,e)
end
S[5444]=function(a)a.db_config=g.mainData.unifyWorldData:getDbConfigData()a.power_info=a.proxy:getMyPowerInfo()a.label_progress_num:setText(string.format("%s/%s",a.power_info.power,a.db_config.primary_arm))a:setPowerProgressColor()end
S[5445]=function(a)
a.zhandouliNumber=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
a.zhandouliNumber:setPosition(ccp(1,0))
a.Panel_ZDL:addChild(a.zhandouliNumber)
a.zhandouliNumber:setScale(1.2)
a:_fcChange()
end
S[5446]=function(a)g.mainData.userdata:unbindSetter("execution",a)if a._list_adapter then a._list_adapter:dispose()end a._list_adapter=nil if a._drop_adapter then a._drop_adapter:dispose()end a._drop_adapter=nil super.dispose(a)end
S[5447]=function(a)
removeNotification(g.fightNote.FN_HEALTHCHANGE,a)
removeNotification(g.fightNote.FN_HERODEATH,a)
removeNotification(g.fightNote.FN_HEROREVIVE,a)
if a._tips_daily then
a._tips_daily:dispose()
a._tips_daily=nil
end
super.dispose(a)
end
S[5448]=function(a)
if a._proxy:checkCanOpenSetPanel()then
a._input_post:setVisible(false)
a._input_post:setEnabled(false)
a._input_slogan:setEnabled(false)
a._input_slogan:setVisible(false)
g.moduleManager.open(g.panelNameConst.legionCrossServerSettingPanel)
end
end
S[5449]=function(a)
if a.currentItem:getCanBuyNum()==-1 then
a.label_today:setVisible(false)
else
a.label_today:setVisible(true)
a.label_today:setText(string.format(lang("shop_can_buy_tims"),a.currentItem:getCanBuyNum()))
end
end
S[5450]=function(a)if a.rebornItem then a.rebornItem:dispose()a.rebornItem=nil end if a.refineryItem then a.refineryItem:dispose()a.refineryItem=nil end if a.composeItem then a.composeItem:dispose()a.composeItem=nil end end
S[5451]=function(a)
if not g.mainData.firstRideData:firstRideIsOpen()then
g.alertSuspend:showAlert(lang("translate_3393"))
return
end
local b=require("game.modules.firstRide.FirstRideProxy"):ins()
b:checkDataAvialable(function(...)
g.firstRideManager:openMainPanel("init")
end)
end
S[5452]=function(a)
local b,c=a:getWashNoteData()
local d=SoulStoneWashDes:new()
d:setData(b)
a.listview:pushBackCustomItem(d)
local e=SoulStoneWashDesCellPer:new()
e:setData(c)
a.listview:pushBackCustomItem(e)
end
S[5453]=function(a)
local b=a.skillMap[0]
for c,d in ipairsByKey(a.skillMap)do
if a.progress_level-1>=c then
b=d
else
break
end
end
local e=g.databaseManager.skillReader:getRowById(b)
return e.desc
end
S[5454]=function(a)
local b=a:getNextLevel()
if not b then
return nil
end
local c=a.dbItem.star_grow_type
local d=g.databaseManager.ployStarReader:getRowById(b)
local e=d["star_"..c]
return g.attrUtil:getAttrMap(e)
end
S[5455]=function(a)
local b=a:mapToTable(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_AWAKE))
a:sortArmItemLower(b)
local c={}
for d,e in ipairs(b)do
table.insert(c,e)
end
return c
end
S[5456]=function(a)
local b=g.databaseManager.currentConfigReader:getConfig()
a.formationOpenMap={}
for c,d in ipairs(b["arrangement"])do
a.formationOpenMap[d[2]]=d[1]
end
a.max=b["max_hero"]
end
S[5457]=function(a)local b=1 local c=CCFadeIn:create(b)local d=CCFadeOut:create(b)local e=CCArray:create()e:addObject(c)e:addObject(d)return CCRepeatForever:create(CCSequence:create(e))end
S[5458]=function(a)
local b={}
b["Button_back"]=function(...)
sendNotification(g.shopConst.NOTE_SHOP_RED_POINT)
a._close()
end
b["Button_explain"]=function(...)g.moduleManager.open(g.panelNameConst.introductionPanel,45)end
return b
end
S[5459]=function(a)
local b={}
b["Button_use"]=function()a.callback()a:close()end
b["Button_back"]=function()a:close()end
b["Image_tishi"]=function()a:onImage()end
return b
end
S[5460]=function(a)
local b={}
for c,d in ipairs(heroTitleData:getFilterData())do
local e={}
e.bSelect=false
e.name=d
b[c]=e
end
a.chapterLVA:resetData(b)
a.typeData=b
end
S[5461]=function(a,b)
a.BaseUserWarInfo=a.BaseUserWarInfo or BaseUserWarInfoDto:new(b.UserWarInfo)
a.BaseUserInfo=a.BaseUserInfo or BaseUserInfoDto:new(b.UserInfo)
a.BaseUserWarInfo:updateData(b.UserWarInfo)
a.BaseUserInfo:updateData(b.UserInfo)
end
S[5462]=function(a,b)a.is_ban_button=nil a.item=b local c=a:getFirstAttrIndex()a.tabButtons:setDefaultSelect(a.btnList[c])a:_tabBtnsHandler(c)a:setTabBtnListVisible()a:updateLockButton()a:addArmBg()end
S[5463]=function(a,b)a.lb_cost:setText(b)a.cost_copper=b if b==0 then a.lb_cost:setVisible(false)a.img_silver:setVisible(false)else a.lb_cost:setVisible(true)a.img_silver:setVisible(true)end end
S[5464]=function(a,b)
a.network:sendMsg(
g.netConst.CS_CC_USER_LEAVE,
function(c,d)
if c.err==0 then
b()
if a.isAutoBattle then
a:setAutoCombat(false)
end
else
a:dealRespErrCode(c.err)
end
end
)
end
S[5465]=function(a,b)
if b and b~=a._cur_type_index then
a._cur_type_index=b
end
a:setNodeVisibleByCurType()
for c,d in pairs(a._btnList)do
d:setBtnSelectOrNor(a._cur_type_index==d:getItemType())
end
a:updateRewardList()
end
S[5466]=function(a,b)
if not a._sinkEnd then return end
a._sinkEnd=false
local c=function()
a._sinkEnd=true
end
g.uiEffectUtil:playMoveToThenBackWithCb(a,10,0,0,10,0,10,c)
a:_playAudio()
end
S[5467]=function(a,b)
if(a._itemIcon)then
a._itemIcon:removeFromParentAndCleanup(true)
a._itemIcon=nil
end
local c=PloyItemIcon:new()
c:setItemInfo(a.item,100)
a._itemIcon=c
a.image_frame:addChild(c)
end
S[5468]=function(a,b)
local c=a.jsonUI:getUIByName("Image_hunshi_slot1")
if a.heroInfo then
local d=require("game.game_TM.modules_TM.heroSoulStone.SoulStoneProxy"):ins():checkCanAddSoulStone(a.heroInfo.htid)or false
c:setVisible(d)
else
c:setVisible(false)
end
end
S[5469]=function(a,b)
local c=a.jsonUI:getUIByName("Image_hunshi_slot1")
if a.heroInfo then
local d=require("game.modules.heroSoulStone.SoulStoneProxy"):ins():checkCanAddSoulStone(a.heroInfo.htid)or false
c:setVisible(d)
else
c:setVisible(false)
end
end
S[5470]=function(a,b)
local c=a:getSlot(b)
local d=FormationUtil:isHaveBetterYanWu(a.currentPosition,b)
local e=g.mainData.heroFormationData:getYanWuInfo(a.currentPosition)
local f=e:getItem(b)
c:showUiPoint(d)
end
S[5471]=function(a,b)
local c=b.data.uid
local d=b.data.oldSt
local e=b.data.newSt
if d==g.superMapConst.EGuildWarUserState.GWUS_MARCH and e~=g.superMapConst.EGuildWarUserState.GWUS_MARCH then
a:removeRouteFinder(c)
end
end
S[5472]=function(a,b)
local c={}
for d,e in pairs(b)do
local f=g.databaseManager.heroReader:getRowById(d)
f.record=f
for h=1,e do
table.insert(c,f)
end
end
return c
end
S[5473]=function(a,b)
local c={}
local d=b.tileObjectDto:getAllIds()
for e,f in pairs(d)do
local g=a:getObjIns(a:getTmxObjectType(f),b)
table.insert(c,g)
end
return c
end
S[5474]=function(a,b,c)a.tabList:setTouchMovedEnabled(false)local d=function()a.tabList:setTouchMovedEnabled(true)g.util:performWithDelay(a,function()end,.2)end a:showItemsByStep2(b,d,.2,c)end
S[5475]=function(a,b,c)
a.tabList:setTouchMovedEnabled(false)
local d=function()
a.tabList:setTouchMovedEnabled(true)
g.util:performWithDelay(a,function()
end,0.2)
end
a:showItemsByStep2(b,d,0.2,c)
end
S[5476]=function(a,b,c)
super.ctor(a)
a._proxy=CleanBattleBossProxy:ins()
a._dataClass=g.mainData.cleanBattleBossData
a._tempWidgetTable={}
a._listView=nil
a._id=1
a._totalNum=0
a:dataReady()
end
S[5477]=function(a,b,c)
super.ctor(a,b)
a.data=c
a.proxy=a:getProxy()
a.proxy:setRequestArgs(a.data.cross_guild_id)
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
S[5478]=function(a,b,c)
super.ctor(a,b,c)
a.args=c
a._list_adapter=nil
a.proxy=FirstRideProxy:ins()
a:_addNote()
a:initLayout()
a:refreshUI()
a:setOutSideClose(true)
end
S[5479]=function(a,b,c)
super.ctor(a,b,c)
a.arm=c[1]
a.colorGoldRoute=c[2]
a.cb=c[3]
a:initLayout()
a:setOutSideClose(true)
a:initDes()
end
S[5480]=function(a,b,c)
super.ctor(a,b,c)
a.arm=c[1]
a.route=c[2]
a.cb=c[3]
a:initLayout()
a:setOutSideClose(true)
a:initDes()
end
S[5481]=function(a,b,c)
super.ctor(a,b,c)
a.arm=c[1]
a.trayGoldRoute=c[2]
a.cb=c[3]
a:initLayout()
a:setOutSideClose(true)
a:initDes()
end
S[5482]=function(a,b,c)
for d,e in pairs(b)do
local f=e[1]
local g=e[2]
if c[f]then
c[f]=c[f]+g
else
c[f]=g
end
end
end
S[5483]=function(a,b,c)
if b=="ok"then
a:getAllLoginReward()
if c then c()end
elseif b=="cfg error"then
g.alertSuspend:showAlert(lang("translate_4209"))
elseif b=="not open"then
g.alertSuspend:showAlert(lang("newYear_5"))
end
end
S[5484]=function(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
S[5485]=function(a,b,c)
local d=a._listViewAdapterArm1:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
S[5486]=function(a,b,c)
local d=a._listViewAdapterArm2:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
S[5487]=function(a,b,c)
local d=a._listViewAdapterReward:getCellByCellTypeFromPool("ShopItemUI")
if d~=nil then
return d
end
d=ShopItemUI:new()
d:setCellType("ShopItemUI")
d:setCallBack(function(b)a:_shopSelect(b)end)
return d
end
S[5488]=function(a,b,c,d)
if b then
local e={}
e["type"]=g.priceTypeConst.HERO
e["id"]=d
e["number"]=c[2]
g.moduleManager.open(g.panelNameConst.gainSignalItemShowPanel,e)
end
end
S[5489]=function(a,b,c,d)local e=HeroFormationInfo:new()e:init(b)FormationProxy:ins().heroFormationInfo=e g.moduleManager.open(g.sceneNameConst.formationSceneOther,nil,true)if(d)then d()end end
S[5490]=function(a,b,c,d)
local e=a.panel:getUIByName(string.format("Label_attr%s",b))
e:setText(d)
local f=a.panel:getUIByName(string.format("Label_name%s",b))
f:setText(c)
end
S[5491]=function(a,b,c,d,e)for f=1,#b do local g=b[f]g:setOpacity(0)end local h=19/60 local i=1 a:_moveRewardMotion(e,h,i,b,c)end
S[5492]=function(a,b,c,d,e,f,h)
g.network:sendMsg(a:useGoodsmethodName(),function(b,c)a:onUseGoods(b,c,e,f,h)end,{b,c,d})
end
S[5493]=function(a,b,c,d,e,f,h)
local i=g.timeManager:getServerTime()
if not c or not c.MarchRateStartTime then
local j=1
return
end
local k=i-c.MarchRateStartTime
a._accTime=a._accTime+k
end
S[5494]=function(a)a._bgSprite:dispose()a._bgSprite:removeFromParentAndCleanup(true)a._boxes:dispose()a._boxes:removeFromParentAndCleanup(true)a._road:dispose()a._road:removeFromParentAndCleanup(true)a:addSubComp()a:normalBtnHandler()end
S[5495]=function(a)
a._dialogLbl:setText(a._dialogStr)
a._layout:setVisible(true)
local b=function()a:clearTimer_lblHide();a._layout:setVisible(false)end
if HAS_MOTION then
g.util:performWithDelay(a,b,3)
end
end
S[5496]=function(a)a._lb_level:setText" "a._lb_next_level:setText" "a._lb_cost:setText" "if not a._forhead_item_nums then a._forhead_item_nums={}end a._cost_item_nums={}a:cleanCostItems()if a._progress_adapter then a._progress_adapter:removeTimer()end end
S[5497]=function(a)
a.panel=g.baseJsonUI:new("UI_TKCeremony_task")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initComp()
a:setOutSideClose(true)
end
S[5498]=function(a)a.tabButtons:resetBtnVisible()local b={}local c=a.item.realwash_attr_num for d=1,4 do if d>c then b[d]=true end end if next(b)then a.tabButtons:setBtnVisible(b)end end
S[5499]=function(a)a:clearTimer()if a._isComplete then return end a._isComplete=true a._completeBtn:setTitleText(lang"shen_67")a:addData{isTotal=true,data=a:overlapTotalRewards()}a:updateDropItems()a:setOutSideClose(true,true)end
S[5500]=function(a)
a:initData()
a:initLayout()
a:initBackGroundHero()
a:updateBaseLayer()
a:addNoter()
a:sceneReady()
a._effect_util=LegionBatttleFightUtil:new()
a:initEffectCache()
BarrageProxy:enterRoom(1,function()end)
end
S[5501]=function(a)
a:removeNoter()
if a._listView then
a._listView:dispose()
a._listView=nil
end
if a._itemListView then
a._itemListView:dispose()
a._itemListView=nil
end
a.panel:removeFromParentAndCleanup(true)
super.dispose(a)
end
S[5502]=function(a)
if a._buy_num>0 then
a._proxy:sendBuyAttackTimes(a._buy_num,a._all_cost,function()
if a._sure_back then
a._sure_back()
end
if a and not tolua.isnull(a)then
a:close()
end
end)
end
end
S[5503]=function(a)
if a._cur_adapter then
a._cur_adapter:dispose()
a._cur_adapter=nil
end
local b=adapterMap[a._cur_build_id][a._cur_page]
if b then
a._cur_adapter=b:new()
a:addWidget(a._cur_adapter._panel)
end
end
S[5504]=function(a)if a.sprite then a.sprite:dispose()a.sprite:removeFromParentAndCleanup(true)a.sprite=nil end if a.iconItem and not tolua.isnull(a.iconItem)then a.iconItem:setVisible(false)end a._data=nil end
S[5505]=function(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_TIME_MACHINE)then
g.alertSuspend:showAlert(lang("newYear_5"))
return
end
local b=function()a:resetData()end
a.proxy:recvFundReward(a.data["id"],b)
end
S[5506]=function(a)
local b=ArenaCsProxy._mainData.playerData[1]
local c=g.databaseManager.heroReader:getRowById(b.utid)
if c.sex==1 then
AudioEngine.playEffectByID(g.soundConst.SOUND_ARENA_MAN_FIRST)
else
AudioEngine.playEffectByID(g.soundConst.SOUND_ARENA_WOMAN_FIRST)
end
end
S[5507]=function(a)
local b=a._raffle_info.boxList
for c,d in pairs(b)do
a._panel:getUIByName("Label_box"..c):setText(d.score)
g.util.addLabelStrokeHex(a._panel:getUIByName("Label_box"..c),"421f1b")
end
end
S[5508]=function(a)
local b=a.proxy:getCurHpById(a.record.id)>0
a:setGray(b)
a.Panel_fire:setVisible(b)
if b then
a.heroSprite:playArmature(g.fightConst.STAND_)
else
a.heroSprite:stop()
end
end
S[5509]=function(a)
local b=function()
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_SIGN_IN_FESTIVAL)then
g.alertSuspend:showAlert(lang("activity_2"))
return
end
g.moduleManager.open(g.panelNameConst.actSignInFestivalPanel)
end
g.festivalManager:updateRemoteCsv(b)
end
S[5510]=function(a)local b=(g.databaseManager and g.databaseManager.currentConfigReader and g.databaseManager.currentConfigReader:getShopBuyLimit())or 99 local c=a._data:getCanBuyNum()if c==-1 then return b else return math.min(c,b)end end
S[5511]=function(a)
local b={}
for c,d in ipairs(a._data.dbItem.reward)do
b[c]={reward=d,type=a._data.dbItem.reward_type,max=#a._data.dbItem.reward}
end
return b
end
S[5512]=function(a)
local b={}
for c,d in ipairs(a.proxy:getEnemyBuffData())do
table.insert(b,d)
end
for e,f in ipairs(a.npc_data.other_buff)do
table.insert(b,f)
end
return b
end
S[5513]=function(a)
local b={}
for c,d in ipairs(a:getDbData().allbuy_reward1)do
local e={}
e.id=c
e.kind=3
e.reward={d}
b[#b+1]=e
end
return b
end
S[5514]=function(a,b)
a.network:sendMsg(
g.netConst.CS_CC_MARCH_SPEEDUP,
function(c,d)
if c.err==0 then
if b then
b(c)
sendNotification(g.superMapConst.CC_PUSH_USER_MARCH_SPEED_UP)
end
else
a:dealRespErrCode(c.err)
end
end
)
end
S[5515]=function(a,b)
super.ctor(a)
a._proxy=LegionCrossFreightProxy:ins()
a._dataClass=g.mainData.legionCrossFreightData
a._headIcon=nil
a.cart_id=b.cart_id
a._carriageIndex=b.carriageIndex
a._isInvited=false
a:initCellUI()
end
S[5516]=function(a,b)
for c=a.count_down_time,1,-1 do
if c==b then
a:playAction(a["Image_daojishi"..c])
a["Image_daojishi"..c]:setVisible(true)
else
a["Image_daojishi"..c]:setVisible(false)
end
end
end
S[5517]=function(a,b)
if not a.tabRewardBtns[b]then
return
end
local c=a.tabRewardBtns[b]
local d=function(b)
a._listViewRewardAdapter:resetData(b)
end
a.curRewardType=b
a.proxy:getRewardListData(a.curRewardType,d)
end
S[5518]=function(a,b)
local c=a:getRedIdAndGoldIdByCompositId(b)
for d,e in ipairs(c)do
for f,h in ipairs(g.mainData.heroFormationData:getAllGodAnimals())do
if h.dbItem.id==e then
return true
end
end
end
return false
end
S[5519]=function(a,b)
local c=g.mainData.contestData:getPromotionHeroData()
local d=nil
for e,f in pairs(c)do
if f:isMe()then d=f break end
end
if not d then return false end
return d:isEnterState(b)
end
S[5520]=function(a,b)
local c=g.mainData.heroFormationData:getSpiritInfo(b)
for d=1,6 do
local e=c:getItem(d)
local f=a:isHaveBetterSpirit(b,d)
if(f==true)then
return true
end
end
return false
end
S[5521]=function(a,b)local c=slot2Arm[b]local d=g.mainData.heroFormationData:getArmInfo(a.currentPosition):getArm(c)local e=FormationUtil:getToFitArms(c)if d==nil then if#e>0 then return true end end return false end
S[5522]=function(a,b)
local c={}
for d,e in ipairs(b or{})do
c[e]=true
end
for f,g in pairs(a.entities)do
local h=c[f]or false
g:setVisible(h)
end
end
S[5523]=function(a,b,c)
a._dialogStr=b
local d=function()
a:_onTimer()
a:startTimer()
if c then
a:_playMotion()
end
end
if HAS_MOTION then
g.util:performWithDelay(a,d,1)
else
d()
end
end
S[5524]=function(a,b,c)g.assetManager:addSpriteFrameByName"UI_cuplicate"a._tb=b a._panel=nil a._road=nil a._priceInfoItem=nil a._bg=nil a._motionContainer=nil a._pageNavigator=nil a._chapters=nil a:loadRes()end
S[5525]=function(a,b,c)
super.ctor(a)
a.data=c
a.proxy=CollectionProxy:ins()
a:loadRes()
a:initlayout()
a:addNoter()
a:refreshUI()
a:refreshAttr()
a:setBlackBg(false)
end
S[5526]=function(a,b,c)
super.ctor(a,b,c)
a.heroInfo=c[1]
a.preview=c[2]
a.proxy=HeroProxy:ins()
a.indexTab=a.heroInfo.record.colorGold_gift
a:initLayout()
end
S[5527]=function(a,b,c)
super.ctor(a,b,c)
a.yanwu_info=c["yanwu_info"]
a.pos=c["pos"]
a.proxy=YanWuProxy:ins()
a.proxy:checkDataAvialable(function()a:dataReady()end)
end
S[5528]=function(a,b,c)
if b.error_code==ChatConst.CHAT_ERRCODE_SUCC then
a:restartTimer()
sendNotification(g.noteConst.CHAT_SEND_SUCCESS)
elseif b.error_code==ChatConst.CHAT_ERRCODE_BAN then
g.alertSuspend:showAlert(lang("chat_28"))
a:startBan(b.ban_end_time)
end
end
S[5529]=function(a,b,c,d)
b:setToAddUnionNum(d)
for e,f in ipairs(c)do
f:setToAddUnionNum(d)
end
table.sort(c,ArmUtil.sortArmAndUnion2)
local g=c[1]
return ArmUtil.sortArmAndUnion2(g,b)
end
S[5530]=function(a,b,c,d)local e=g.mainData.heroFormationData:getAllYanWu()for f,h in pairs(e)do if h.dbItem.base_yanwuid==b and h.formationPos==c and h.hunShiPos~=d then return true end end return false end
S[5531]=function(a)
a._layout=g.baseJsonUI:new("UI_cuplicate_JieSuanCell")
a:addChild(a._layout)
a._iconPanel=a._layout:getUIByName("Panel_icon")
a._numLbl=a._layout:getUIByName("Label_num")
a._expImg=a._layout:getUIByName("Image_exp")
end
S[5532]=function(a)
a._panel=g.baseJsonUI:new("UI_cuplicate_starReward")
a:addChild(a._panel)
a._rewardPanel=a._panel:getUIByName("Panel_icon_reward1")
a._markImg=a._panel:getUIByName("Image_biaoqian")
a._desLbl=a._panel:getUIByName("Label_condition")
end
S[5533]=function(a)
a.infoItem1=SuperMapSamllMapItem:new()
a.Panel_info:addChild(a.infoItem1)
a.infoItem2=SuperMapSamllMapItem:new()
a.Panel_info:addChild(a.infoItem2)
a.infoItem1:setPositionY(-55)
a.infoItem2:setPositionY(-110)
end
S[5534]=function(a)
a.panel=g.baseJsonUI:new("UI_Bag_TreasureTalent")
a.panel_title=a.panel:getUIByName("Panel_title")
a.img_title=a.panel:getUIByName("Image_title")
a._container=a.panel:getUIByName("Panel_3")
a:addChild(a.panel)
end
S[5535]=function(a)
a.panel=g.baseJsonUI:new("UI_heroDetailAttr_item")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_title")
a._titlelabel=a.panel:getUIByName("Label_title")
a._container=a.panel:getUIByName("Panel_container")
end
S[5536]=function(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_skill")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a._titlelabel=a.panel:getUIByName("Label_title")
a._container=a.panel:getUIByName("Panel_container")
end
S[5537]=function(a)
a.panel=g.baseJsonUI:new("UI_sevendayActivity_previewCell")
a:addChild(a.panel)
a.label_condition=a.panel:getUIByName("Label_condition")
a.listView_reward=a.panel:getUIByName("ListView_reward")
g.util.addLabelStrokeHex(a.label_condition,"343434")
end
S[5538]=function(a)
a.proxy.currentSelectedCellId=nil
a.proxy.currentSelectedCell=nil
a.proxy:clearIsNew(6)
a.petFlag=nil
a.petFragmentFlag=nil
if a._listViewAdapter2 then
a._listViewAdapter2:dispose()
a._listViewAdapter2=nil
end
super.dispose(a)
end
S[5539]=function(a)
a.proxy.currentSelectedCellId=nil
a.proxy.currentSelectedCell=nil
a.proxy:clearIsNew(7)
a.godFlag=nil
a.godFragmentFlag=nil
if a._listViewAdapter2 then
a._listViewAdapter2:dispose()
a._listViewAdapter2=nil
end
super.dispose(a)
end
S[5540]=function(a)a:_clearHeroArmature()for b=1,MAX_STAR_NUM do local c=a[string.format("_rewardLbl%d",b)]c:dispose()end if a._titleLbl then a._titleLbl:dispose()a._titleLbl=nil end super.dispose(a)end
S[5541]=function(a)g.assetManager:loadRes(MOHUA_EFFECT)g.assetManager:loadRes(ARROW_EFFECT1)g.assetManager:loadRes(ARROW_EFFECT2)g.assetManager:loadRes(ARROW_EFFECT3)g.assetManager:loadRes(BG_EFFECT1)g.assetManager:loadRes(BOSSBG_EFFECT1)g.assetManager:loadRes(BOSSBG_EFFECT2)end
S[5542]=function(a)
g.assetManager:loadRes("common/hero_colorgold_effect")
g.assetManager:loadRes("common/zijin_xuanwoTX")
g.assetManager:loadRes("common/zijinpingTX_yan")
g.assetManager:loadRes("common/zijin_mowangTX1")
g.assetManager:loadRes("common/anjinTX_dianliang2")
g.assetManager:loadRes("common/anjinTX_dianliang1")
g.assetManager:loadRes("common/fushi_xin")
end
S[5543]=function(a)g.assetManager:removeRes(MOHUA_EFFECT)g.assetManager:removeRes(ARROW_EFFECT1)g.assetManager:removeRes(ARROW_EFFECT2)g.assetManager:removeRes(ARROW_EFFECT3)g.assetManager:removeRes(BG_EFFECT1)g.assetManager:removeRes(BOSSBG_EFFECT1)g.assetManager:removeRes(BOSSBG_EFFECT2)end
S[5544]=function(a)
g.assetManager:removeRes("common/hero_colorgold_effect")
g.assetManager:removeRes("common/zijin_xuanwoTX")
g.assetManager:removeRes("common/zijinpingTX_yan")
g.assetManager:removeRes("common/zijin_mowangTX1")
g.assetManager:removeRes("common/anjinTX_dianliang2")
g.assetManager:removeRes("common/anjinTX_dianliang1")
g.assetManager:removeRes("common/fushi_xin")
end
S[5545]=function(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)regNotification(g.noteConst.NOTE_GREATSEAL_ICON_SELECTED,a.selectItem,a)regNotification(g.noteConst.NOTE_ADD_GREATSEAL_OK,a.updateQuick,a)regNotification(g.noteConst.NOTE_REMOVE_GREATSEAL_OK,a.updateQuick,a)end
S[5546]=function(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.updateRedPoint,a)regNotification(g.noteConst.HERO_NEW,a.updateRedPoint,a)regNotification(g.noteConst.HERO_DEL,a.updateRedPoint,a)regNotification(g.noteConst.NOTE_REFINERY_COLLECT,a.updateStatus,a)end
S[5547]=function(a)
regNotification(g.noteConst.NOTE_CROSSGUILDWAR_RNTER_REFRESH,a.refreshUI,a)
regNotification(g.superMapConst.CC_NOTI_GAME_OVER,a.close,a)
regNotification(g.superMapConst.CC_NOTE_MAP_TASK_RP,a.setTaskRpState,a)
regNotification(g.superMapConst.CC_NOTE_REFRESH_ONHOOK_RED,a.refreshOnHookRed,a)
end
S[5548]=function(a)
regNotification(g.noteConst.PLAYER_TITLE_EQUIP_CHG,a.onEquipTitleChg,a)
regNotification(g.noteConst.PLAYER_TITLE_TITLE_DATA_CHG,a.onTitleDataChg,a)
regNotification(g.noteConst.PLAYER_TITLE_ACTIVATE_ATTR_CHG,a.refreshActivateAttr,a)
regNotification(g.noteConst.PLAYER_TITLE_REDP_CHG,a.refreshRedP,a)
end
S[5549]=function(a)
regNotification(g.superMapConst.CC_PUSH_USER_STATE_CHANGE,a.onStateRmRouteFinder,a)
regNotification(g.superMapConst.CC_PUSH_MARCH_CHANGE,a.addRouteFinder,a)
regNotification(g.superMapConst.CC_NOTE_NETWORKCLOSED,a.clearRouteFinders,a)
regNotification(g.noteConst.NETWORK_CLOSE,a.clearRouteFinders,a)
end
S[5550]=function(a)
if a._fightItem then
a._fightItem:setVisible(false)
end
a._fightItem=a:_getFightItem(a:getState())
a._fightItem:freshItem(a._selectIdex)
a._fightItem:setVisible(true)
a:freshRedPoint()
a:_freshTabBtnVisible()
end
S[5551]=function(a)
if a._growUpBtn then
a._growUpBtn:dispose()
a._growUpBtn=nil
end
removeNotification(g.noteConst.REBEL_MY_REBEL_CHG,a)
removeNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,a)
g.mainData.userdata:unbindSetter("energy",a)
super.dispose(a)
end
S[5552]=function(a)
if a._member_info then
a._member_info["contri_type"]=0
a._member_info["va_reward_type"]={}
a._guild_remove_number=0
end
if a._info_data then
a._info_data["contri_num"]=0
end
if a._member_info then
a._member_info["contri_num"]=0
end
end
S[5553]=function(a)
if not hasNotification(g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CHANGE,a)then
regNotification(g.nationalWarConst.NATIONAL_WAR_CITY_STATE_CHANGE,a.refreshUI,a)
end
if not hasNotification(g.nationalWarConst.NATIONAL_WAR_PERIOD_CHANGE,a)then
regNotification(g.nationalWarConst.NATIONAL_WAR_PERIOD_CHANGE,a.refreshUI,a)
end
end
S[5554]=function(a)local b=BingFuAdvanceSlot:new()local c=a.panel:getUIByName"Image_frame1"b:regUi(c)a.slot_1=b local d=BingFuAdvanceSlot:new()local e=a.panel:getUIByName"Image_frame2"d:regUi(e)a.slot_2=d end
S[5555]=function(a)local b=GreatSealAdvanceSlot:new()local c=a.panel:getUIByName"Image_frame1"b:regUi(c)a.slot_1=b local d=GreatSealAdvanceSlot:new()local e=a.panel:getUIByName"Image_frame2"d:regUi(e)a.slot_2=d end
S[5556]=function(a)
local b=a.listview:getScrollToPercentVertical()
if b==100 then
a.img_down:setVisible(false)
else
a.img_down:setVisible(true)
end
if b==0 then
a.img_up:setVisible(false)
else
a.img_up:setVisible(true)
end
end
S[5557]=function(a)local b=a.listview_left:getScrollToPercentVertical()if b==100 then a.img_down:setVisible(false)else a.img_down:setVisible(true)end if b==0 then a.img_up:setVisible(false)else a.img_up:setVisible(true)end end
S[5558]=function(a)
local b=a:getRefineryGodAnimal()
local c={}
for d,e in ipairs(b)do
if e.dbItem.quality<=g.itemQualityConst.ITEN_QUALITY_PURPLE and e:isReinforced()==false then
table.insert(c,e)
end
end
return c
end
S[5559]=function(a)
local b=g.databaseManager.fashionReader:getRowById(g.mainData.userdata.dress_id)
local c=string.format("%sbarrage/%s.png",g.resPathConst.Icon,b["barrage_head"][g.mainData.userdata.sex])
a.headImg:loadTexture(c)
end
S[5560]=function(a)
local b=false
if ArmConst.isArm(a.arm_type)then
local c=g.databaseManager.armWashConfigReader:getLevelRequire()
local d=a.arm.progress_level
if a.arm.dbItem.quality>g.itemQualityConst.ITEN_QUALITY_PURPLE then
b=true
end
end
return b
end
S[5561]=function(a)
local b=0
for c,d in ipairs(a["spirit"])do
for e,f in pairs(d["spiritDetail"])do
if(f["dbItem"]["quality"]>=5)then
b=b+f["progress_level"]
end
end
end
return b
end
S[5562]=function(a)
local b={}
b["Button_return"]=
function()
a:close()
end
b["Button_zhuwei"]=
function()
teamBattleCSProxy:getZhuWeiList()
end
b["Button_huigu"]=
function()
g.moduleManager.open(g.panelNameConst.teamBattleCSPromotionShowPanel)
end
return b
end
S[5563]=function(a)
local b={}
b["Button_union"]=function()a:onTouchButtonUnion()end
b["Button_encourage"]=function()g.moduleManager.open(g.panelNameConst.heroUnionEncouragePanel)end
b["Button_down"]=function()a:onTouchAutoDown()end
return b
end
S[5564]=function(a,b)a._pageNavigator:setCurrentPage(a._pageNavigator:getCurrentPage()+b)a._info.selecte_num=a._pageNavigator:getCurrentPage()a.lb_cost:setText(a._pageNavigator:getCurrentPage())if a.onCellNumChangeCallback then a.onCellNumChangeCallback()end end
S[5565]=function(a,b)a._pageNavigator:setCurrentPage(a._pageNavigator:getCurrentPage()-b)a._info.selecte_num=a._pageNavigator:getCurrentPage()a.lb_cost:setText(a._pageNavigator:getCurrentPage())if a.onCellNumChangeCallback then a.onCellNumChangeCallback()end end
S[5566]=function(a,b)
a.item=b
g.fullScreenTipsManager:regNode(a.btn_yulan,g.fullScreenTipsManager.ITEM_TYPE,{item=a.item,isShowInfoTips=true},g.soundConst.SOUND_UI_NORMAL_CLICK)
a:updateCost()
a:updateAttr()
a:_addArmBg()
end
S[5567]=function(a,b)
a.label_cost:setText(b)
a.cost_copper=b
if(b==0)then
a.label_cost:setVisible(false)
a.image_silver:setVisible(false)
else
a.label_cost:setVisible(true)
a.image_silver:setVisible(true)
end
end
S[5568]=function(a,b)
a:removeTime()
if a.acc_time<a.maxAccTime then
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(b)
end
end
S[5569]=function(a,b)
g.mainData.legionCrossServerMemberData:updateMemberList(b.data)
g.mainData.legionCrossServerMemberData:setAllMemberNum(b.count)
a._all_member_num=tonumber(b.count)
a._member_offSet=tonumber(b.offset)+PGGE_REQUEST_NUM
sendNotification(g.netConst.CS_LEGION_CROSS_SERVER_GETMEMBERLIST)
end
S[5570]=function(a,b)
super.ctor(a)
a._proxy=SuperMapMapProxy:ins()
a:setPosition(ccp(450,120))
a:initLayout()
a.sx,a.sy=a:getPosition()
a.maskFun=b
a:setData()
end
S[5571]=function(a,b)if a._listViewAdapter then a._dataLen=(a._dataLen or 0)+1 if a._dataLen>2 then a._listViewAdapter:addData(b,false)a._listViewAdapter:jumpToPercent(100)else a._listViewAdapter:addData(b)end end end
S[5572]=function(a,b)
if(b==nil)then
b={}
end
b=toarray(b)
for c=1,6 do
local d=BingShuInfo:new()
d:init(b[c],c)
a["bingShu"][c]=d
end
end
S[5573]=function(a,b)
if(b==nil)then
b={}
end
b=toarray(b)
for c=1,6 do
local d=JobSkillInfo:new()
d:init(b[c],c)
a["jobSkill"][c]=d
end
end
S[5574]=function(a,b)
local c=a.arm["star_level"]+1
local d=a.arm["dbItem"]["star_cost"][c]
if(d)then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=d})
end
end
S[5575]=function(a,b)local c=a.datas[tostring(b)]if not c then return false end if a:getDailyRewardState(b)then return true end if a:getActiveOneState(b)then return true end if a:getActive4State(b)then return true end return false end
S[5576]=function(a,b)
local c={}
for d,e in ipairs(a.dbItem.grow_attr)do
local f=e[1]
local g=e[2]
local h={f,g*b}
table.insert(c,h)
end
return c
end
S[5577]=function(a,b,c)
table.remove(a._config,1)
a._isConfig=false
if a._config and a._config[1]then
a:_setVaConfig(a._config[1][1],a._config[1][2])
end
end
S[5578]=function(a,b,c)
if(a:isArmCanToGold(b,true)==false)then
return
end
g.network:sendMsg("forge.toGoldArm",function(d,e)
a:onToGold(d,e,b,c)
end,{b.id})
return true
end
S[5579]=function(a,b,c)
if(a:isArmCanToGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.toGoldArm",function(d,e)
a:onToGold(d,e,b,c)
end,{b.id})
return true
end
S[5580]=function(a,b,c)
if(a:isPetCanToGold(b,true)==false)then
return
end
g.network:sendMsg("forge.toGoldPet",function(d,e)
a:onToGold(d,e,b,c)
end,{b.id})
return true
end
S[5581]=function(a,b,c)
if(a:isPetCanToGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.toGoldPet",function(d,e)
a:onToGold(d,e,b,c)
end,{b.id})
return true
end
S[5582]=function(a,b,c)
if(a:isTreasureCanToGold(b,true)==false)then
return
end
g.network:sendMsg("forge.toGoldTreasure",function(d,e)
a:onToGold(d,e,b,c)
end,{b.id})
return true
end
S[5583]=function(a,b,c)
if(a:isTreasureCanToGold(b,true)==false)then
return
end
g.network:sendMsg("tmForge.toGoldTreasure",function(d,e)
a:onToGold(d,e,b,c)
end,{b.id})
return true
end
S[5584]=function(a,b,c)
local d=FormationSlot:new()
d:regUI(b)
d:regUpdateDataInterface(a._updateDataFunc)
d:setIndex(c)
d.image_frame=a._layout:getUIByName("Image_frame"..c)
d.image_frame:setVisible(false)
return d
end
S[5585]=function(a,b,c)
local d=g.databaseManager.copyReader:getCopyInfoById(c)
local e=b:getStronghStarChangeIndex(c)
for f,h in ipairs(e)do
local i=d.starConditionRewardArr[h]
g.rewardManager:addRewardsByFixTb(i,false)
end
end
S[5586]=function(a,b,c,d)
if b=="ok"then
local e={}
e["type"]=g.priceTypeConst.ITEM
e["id"]=d
e["number"]=c[2]
g.moduleManager.open(g.panelNameConst.gainSignalItemShowPanel,e)
end
end
S[5587]=function(a,b,c,d)
local e=c["armingDetail"]
for f=1,7 do
local g=e[tostring(f)]
local h=a:isHaveBetterArm(f,g,d)
if(h==true)then
return true
end
end
return false
end
S[5588]=function(a,b,c,d,e)
if(b=="ok")then
g.mainData.userdata:delCopper(d["dbItem"]["upgrade_cost_coin"])
d:armEvolve()
sendNotification(g.noteConst.ARM_EVOLVE_OK,d)
if(e)then
e()
end
end
end
S[5589]=function(a,b,...)
super.ctor(a,b)
local c={...}
a._data=c[1][1]
a._callBack=c[1][2]
a._other=c[1][3]
a:init()
end
S[5590]=function(a)
a.Image_myzhuwei:setVisible(false)
a.Image_zhuwei:setVisible(true)
a._cellType=1
a._heroDataList=a._heroDataList or g.mainData.worldChampionData:getSupportHerosBySatate(a._state,a._proxy.curGrade)
a._listViewAdapter:resetData(a._heroDataList)
end
S[5591]=function(a)
a._listViewAdapter:selectedIndex(1)
local b=a.db.endTime-g.timeManager:getServerTime()
a.Label_time:setText(string.format(lang("activity_3"),g.timeUtil:getDayTimeStringBySecond(b)))
a._timeLblAdapter:setLessTime(b)
end
S[5592]=function(a)
a.giftMap_darkGold={}
if(a["dbItem"]["darkGold_gift"])then
for b,c in ipairs(a["dbItem"]["darkGold_gift"])do
local d,e=c[1],c[2]
a.giftMap_darkGold[d]=e
end
end
end
S[5593]=function(a)
a.giftMap_gold={}
if(a["dbItem"]["gold_gift"])then
for b,c in ipairs(a["dbItem"]["gold_gift"])do
local d,e=c[1],c[2]
a.giftMap_gold[d]=e
end
end
end
S[5594]=function(a)
a.giftMap_red={}
if(a["dbItem"]["red_gift"])then
for b,c in ipairs(a["dbItem"]["red_gift"])do
local d,e=c[1],c[2]
a.giftMap_red[d]=e
end
end
end
S[5595]=function(a)
a:removeNoter()
a._proxy:clearWidgetTable(a._listViewRewardTab)
a._listViewRewardTab=nil
a._listViewPassenger:dispose()
a._listViewPassenger=nil
if a._leaderHeadIcon~=nil then
a._leaderHeadIcon:dispose()
a._leaderHeadIcon=nil
end
super:dispose()
end
S[5596]=function(a)
a:removeNoter()
a:removeRes()
a:removeTime()
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
if a._listViewRewardAdapter then
a._listViewRewardAdapter:dispose()
a._listViewRewardAdapter=nil
end
super.dispose(a)
end
S[5597]=function(a)
super.ctor(a)
a:setPosition(ccp(600,590))
a.isShowItem=true
a:initLayout()
a:addBindSetter()
a:_energyChange()
a:_goldChange()
a:_itemChange()
a:setReNodeState()
a:addNoter()
end
S[5598]=function(a)
for b,c in ipairs(g.mainData.heroFormationData["arming"])do
for d=1,4 do
local e=c:getArm(d)
if(e==nil or e["dbItem"]["quality"]<6)then
return false
end
end
end
return true
end
S[5599]=function(a)
for b,c in ipairs(g.mainData.heroFormationData["arming"])do
for d=5,6 do
local e=c:getArm(d)
if(e==nil or e["dbItem"]["quality"]<6)then
return false
end
end
end
return true
end
S[5600]=function(a)
if(a.heroInfo["awake_rank"]>0)then
a._star=PetAdvanceStarView:new()
a._star:regUI(a.item,a.item:getSize().width,2)
a._star:setStarNum(a.heroInfo["awake_rank"])
end
end
S[5601]=function(a)
if(a.item["progress_level"]>0)then
a._star=PetAdvanceStarView:new()
a._star:regUI(a._itemIcon,a._itemIcon:getSize().width,2)
a._star:setStarNum(a.item["progress_level"])
end
end
S[5602]=function(a)
if(a.item["progress_rank"]>0)then
a._star=PetAdvanceStarView:new()
a._star:regUI(a._itemIcon,a._itemIcon:getSize().width,2)
a._star:setStarNum(a.item["progress_rank"])
end
end
S[5603]=function(a)
local b
if a.heroInfo then
b={id=a.title,size=1}
else
b={}
end
a.playerTitle:setData(b)
if a.playerTitle.armature then
a.playerTitle.armature:setAnchorPoint(CCPoint(0.5,0.2))
end
end
S[5604]=function(a)
local b=ImageView:create()
b:setAnchorPoint(ccp(0,0))
b:setPosition(ccp(50,50))
b:loadTexture("jsonUI/publicSource/icon/public_icon_pointUp2.png")
b:setScale(0.8)
a._icon:addChild(b,10)
a.arrow=b
end
S[5605]=function(a)
local b=g.mainData.contestData:getCruStateDto().state
if g.mainData.contestData:cruIsCanSupportState()then
if g.mainData.contestData:isCanSupport(b)then
if not g.mainData.contestData:isHasSupportByState(b)then
return true
end
end
end
return false
end
S[5606]=function(a)
local b=g.mainData.worldChampionData:getCruStateDto()
if b.state==WorldChampionConst.CONTEST_TIME_STATE_END then
a:close()
g.moduleManager.close(g.panelNameConst.worldChampionHuiGuPanel)
g.moduleManager.open(g.panelNameConst.worldChampionEndPanel)
else
a:_freshPanel()
end
end
S[5607]=function(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_change"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_discharge"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_left"]=g.soundConst.SOUND_CHANGE_PAGE_BTN
b["Image_right"]=g.soundConst.SOUND_CHANGE_PAGE_BTN
return b
end
S[5608]=function(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_unlock"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_quickUpgrade"]=g.soundConst.SOUND_UI_NORMAL_CLICK
for c=1,4 do
b["Image_exp"..c]=g.soundConst.SOUND_CHAT_SEND_BTN
end
return b
end
S[5609]=function(a)
local b={}
b["Button_buzhen"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_paihang"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhanbao"]=g.soundConst.SOUND_TASK
b["Button_jiangli"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_guize"]=g.soundConst.SOUND_TASK
return b
end
S[5610]=function(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_refinery"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_addLimit"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_sell"]=g.soundConst.SOUND_REFINERY_BTN
b["Button_compose"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[5611]=function(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_refinery"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_addLimit"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_sell"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_compose"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[5612]=function(a)
local b={}
b["Button_friend"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_talk"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_appoint"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_check"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_pk"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[5613]=function(a)
local b={}
b["Button_go"]=function()
g.linkTargetManager:linkById(a.goto_open)
g.moduleManager.close(g.panelNameConst.openFuncPanel)
end
b["Panel_hint"]=function()
g.tipsManager:showAlertSuspend(a.funcTips)
end
return b
end
S[5614]=function(a,b)
a.item_icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.image_bg:addChild(a.item_icon)
a.item_icon:setPosition(ccp(-40,-40))
end
S[5615]=function(a,b)
if b then
local c=string.format("%s%s.png",g.resPathConst.Icon,b)
a.Image_bg2:loadTexture(c)
else
local d=string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_toumingtu")
a.Image_bg2:loadTexture(d)
end
end
S[5616]=function(a,b)
if b==a.equipShow then
return 10000
end
if b==a.equipAttr then
return 1000
end
local c=a.titleData[b]
if a:checkTitleAct(c)then
return 10
end
if c.data>=c.target_num then
return 100
else
return 0
end
end
S[5617]=function(a,b)
if(a._itemIcon)then
a._itemIcon:removeFromParentAndCleanup(true)
a._itemIcon=nil
end
local c=BaseItemIcon:new()
c:setTemplateId(b,100)
c:showNewTip()
a._itemIcon=c
a.image_frame:addChild(c)
end
S[5618]=function(a,b)
local c=a.proxy:getRechargeRewardData()
a.charge_require=c["charge_require"]
a.recharge_num=c["recharge_num"]
a.reward=c["reward"]
a.discount=c["discount"]
a.ware_buy_type=c["ware_buy_type"]
a:resetList()
end
S[5619]=function(a,b)
local c=b.UserInfo.Uid
local d=a:getUserData(c)
if not d then
d=UserOtherInfoDto:new(b)
table.insert(a._allUserList,d)
a._allUserDict[c]=d
else
d:updateData(b)
end
end
S[5620]=function(a,b)
local c=b:getBuildFightQuene()
local d={}
for e=1,2 do
if c and c[e]then
local f={buildInfo=b,doBattleBeginArmyDto=c[e]}
table.insert(d,f)
end
end
return d
end
S[5621]=function(a,b)
local c={}
for d,e in ipairs(a.dbItem["grow_ids"])do
local f=e[1]
local g=e[2]
local h={f,g*b}
table.insert(c,h)
end
return c
end
S[5622]=function(a,b)
local c={}
for d,e in ipairs(a.dbItem["progress_add"])do
local f=e[1]
local g=e[2]
local h={f,g*b}
table.insert(c,h)
end
return c
end
S[5623]=function(a,b)
local c={}
if b.link then
for d,e in ipairs(b.link)do
local f=LinkDto:new({linkType=g.linkGuideConst.LINK_TYPE1,id=e})
table.insert(c,f)
end
end
return c
end
S[5624]=function(a,b,c)
a.configData[b]=c
table.insert(a._config,{b,c})
if not a._isConfig then
a:_setVaConfig(a._config[1][1],a._config[1][2])
end
end
S[5625]=function(a,b,c)
super.ctor(a)
a._proxy=CleanBattleBossProxy:ins()
a._dataClass=g.mainData.cleanBattleBossData
a._tempWidgetTable={}
a._curPage=c or-1
a._listView=nil
a._tabButtonList=nil
a:dataReady()
end
S[5626]=function(a,b,c)
super.ctor(a,b,c)
a.originalPosArr={ccp(a.Button_arrangement:getPosition()),
ccp(a.Button_chat:getPosition()),
ccp(a.Button_mail:getPosition())}
a:dealButton()
end
S[5627]=function(a,b,c)
if not b or not c then
return
end
local d=g.mainData.praiseData:getPraiseNumber()
local e=g.mainData.praiseData:getPraiseMaxNumber()
if d>=e then
g.alertSuspend:showAlert(lang("ranklist_praise_max_limit"))
return
end
return true
end
S[5628]=function(a)a._add_hero=a:clearHeroArmature(a._add_hero)a._select_hero=a:clearHeroArmature(a._select_hero)a._add_arm_icon=a:clearArmIcon(a._add_arm_icon)a._select_arm_icon=a:clearArmIcon(a._select_arm_icon)a._new_item_id=nil a._new_id_table=nil end
S[5629]=function(a)
a.profile:dispose()
a.profileData=nil
heroTitleData.showId=nil
a:removeRes()
a:removeNote()
if a.mainLVA then
a.mainLVA:dispose()
end
g.util:reload_scripts_dir(g.scriptPath,"/game/modules/playerTitle")
super.clear(a)
end
S[5630]=function(a)
a.second=g.timeUtil:getSecondByString(g.openServerTime)
local b=g.timeManager:getServerTime()
local c=g.timeUtil:getToday0AmTimeStamp(a.second)
local d=b-c
return math.ceil(d/(24*60*60))
end
S[5631]=function(a)
super.ctor(a)
a._member_send_server={}
a._member_send_server[0]=true
a._apply_send_server={}
a._cur_type=a._member_type
a._proxy=LegionCrossServerMemberProxy:ins()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
S[5632]=function(a)
for b,c in pairs(a.selectedItemsMap)do
if a.currentSelectedType==DecomposeConst.HERO then
if c.record.init_quality>=g.itemQualityConst.ITEN_QUALITY_PURPLE then
return true
end
else
if c.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_PURPLE then
return true
end
end
end
return false
end
S[5633]=function(a)
for b=1,5 do
a["img_material"..b]:setVisible(false)
a["img_material_on"..b]:setVisible(false)
if a["itemIcon"..b]then
a["itemIcon"..b]:removeFromParentAndCleanup(true)
a["itemIcon"..b]=nil
end
end
end
S[5634]=function(a)if a._is_play_effect then return end if not a._lst_send_success or not a._bag_is_update then return end a._in_advance_req=true local b=a._proxy:sendTreasureAdvanceRequest(a._arm)if b then a._lst_send_success=nil a._bag_is_update=nil else a._in_advance_req=nil end end
S[5635]=function(a)if a.chargeData==nil then a.chargeData={}local b=g.databaseManager.timeMachineShopChargeReader:getAllIds()for c,d in ipairs(b)do a.chargeData[c]=g.databaseManager.timeMachineShopChargeReader:getRowById(d)end end return a.chargeData end
S[5636]=function(a)if a.dbData==nil then a.dbData={}local b=g.databaseManager.treasureBoxReader:getAllIds()for c,d in ipairs(b)do a.dbData[c]=g.databaseManager.treasureBoxReader:getRowById(d)end end return a.dbData end
S[5637]=function(a)if a.dbLevelData==nil then a.dbLevelData={}local b=g.databaseManager.treasureBoxLevelReader:getAllIds()for c,d in ipairs(b)do a.dbLevelData[c]=g.databaseManager.treasureBoxLevelReader:getRowById(d)end end return a.dbLevelData end
S[5638]=function(a)if a.fundData==nil then a.fundData={}local b=g.databaseManager.timeMachinehopFundReader:getAllIds()for c,d in ipairs(b)do a.fundData[c]=g.databaseManager.timeMachinehopFundReader:getRowById(d)end end return a.fundData end
S[5639]=function(a)
if a.userData.userSelfInfo.BaseUserWarInfo:isGameOver()then
local b=g.databaseManager.clanContendReader:getRowById(1)
local c=b.center
return ccp(c[1],c[2])
end
local d=a:getSelfBuildInfo()
return d.coor
end
S[5640]=function(a)
if a:checkBagIsFull()then return end
if next(a._proxy.selectedCommonItemsMap)then
local b=a._pageNavigator:getCurrentPage()
a._proxy:quickCommonBuy(function()a:onQuickBuy()end)
else
g.alertSuspend:showAlert(lang("ui_2664"))
end
end
S[5641]=function(a)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_204,false)then a.counsellorSlot:setVisible(false)a.panel:getUIByName"Image_junshi":setVisible(true)else a.counsellorSlot:setVisible(true)a.panel:getUIByName"Image_junshi":setVisible(false)end end
S[5642]=function(a)
if not a:getGuildID()then return end
local b=g.databaseManager.hunshiAltarConfigReader:getRowById(1)
for c,d in ipairs(b["box_active"])do
if d<=a.box_progress and not a.box_status[tostring(c)]then
return true
end
end
end
S[5643]=function(a)
if(a.arm:isStarMax())then
return
end
a.value_add_temp=a.value_add
local b=function()
local b=a:getMasterFun()
a:update()
a:showGiftPanel(b)
end
a.proxy:sendUpgradeStar(a.arm,b)
end
S[5644]=function(a)
if(a.state==false)then return end
if(a.cur_num>=channel_num)then
return
end
local b=channel_num-a.cur_num
for c=1,b do
local d=a:getMsg()
if(d)then
a:playLabel(d)
end
end
end
S[5645]=function(a)local b=CopyAccountDto:new()b.type=CopyAccountDto.TYPE_COPY b.backCb=function()g.moduleManager.close(g.panelNameConst.copyFailPanel)a:closeHandler()end g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=b})end
S[5646]=function(a)local b=CopyAccountDto:new()b.type=CopyAccountDto.TYPE_COPY b.backCb=function()g.moduleManager.close(g.panelNameConst_TM.copyFailPanel)a:closeHandler()end g.moduleManager.open(g.panelNameConst_TM.copyFailPanel,{dto=b})end
S[5647]=function(a)
local b=a.reinforce_level
local c=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(a["dbItem"]["en_id"],b)
local d=a.reinforce_exp-g.databaseManager.levelUpExpReader:getTotalExpByIdAndLevel(a["dbItem"]["en_id"],b)
return b,d,c
end
S[5648]=function(a)
local b=a.reinforce_level
local c=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(a["dbItem"]["exp_id"],b)
local d=a.reinforce_exp-g.databaseManager.levelUpExpReader:getTotalExpByIdAndLevel(a["dbItem"]["exp_id"],b)
return b,d,c
end
S[5649]=function(a)
local b=a.reinforce_level
local c=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(a["dbItem"]["greatSeal_levelUp_id"],b)
local d=a.reinforce_exp-g.databaseManager.levelUpExpReader:getTotalExpByIdAndLevel(a["dbItem"]["greatSeal_levelUp_id"],b)
return b,d,c
end
S[5650]=function(a)
local b=nil
local c=a:getMasterLevel()
if(c>a.master_level)then
b=function()g.moduleManager.open(g.panelNameConst.armMasterOk,{["level"]=c-1,["id"]=5})end
end
return b
end
S[5651]=function(a)
local b={
Label_shop_timenum=a.panel:getUIByName("Label_shoptime"),
Label_shop_timenum_0=a.panel:getUIByName("Label_shopaff"),
Image_shop_timebg=a.panel:getUIByName("Image_shopdi"),
}
a.shopBtnComponent=FirstRideShopBtnComponent:new(b)
a.panel:addChild(a.shopBtnComponent)
end
S[5652]=function(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_reset"]=function()a:resetGift()end
b["Button_more"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,113)end
return b
end
S[5653]=function(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_reset"]=function()a:resetGift()end
b["Button_more"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,124)end
return b
end
S[5654]=function(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_reset"]=function()a:resetGift()end
b["Button_more"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,142)end
return b
end
S[5655]=function(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_reset"]=function()a:resetGift()end
b["Button_more"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,96)end
return b
end
S[5656]=function(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_reset"]=function()a:resetGift()end
b["Button_more"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,98)end
return b
end
S[5657]=function(a)
local b={}
b["Button_chakan"]=function(...)
local b=a.builderData:getItemTableByBuildId(a.BuildId)
sendNotification(g.superMapConst.CC_SET_LOCALIZATION,{coor=b.coor})
g.moduleManager.close(g.panelNameConst.superMapEnemyAttackPanel)
end
return b
end
S[5658]=function(a,b)
if b==13 and a.heroInfo.record.hero_colorGold_open2==1 then
return
end
g.moduleManager.open(g.panelNameConst.heroColorGoldGiftDetailPanel,{a.heroInfo,a.indexTab[b],a.preview,function()
a:updateUI()
end})
end
S[5659]=function(a,b)if not a._list_adapter then return end a._dataLen=(a._dataLen or 0)+1 if a._dataLen>2 then a._list_adapter:addData(b,false)a._list_adapter:jumpToPercent(100)else a._list_adapter:addData(b)end end
S[5660]=function(a,b)
if not b.mem_num or not b.fight_force or not b.sign_num then
return
end
local c={b.mem_num,b.fight_force,b.sign_num}
for d=1,3 do
a.Condition[d]=tonumber(c[d])
end
end
S[5661]=function(a,b)
if#b<4 then
a.ListView_reward:setPositionX(a.listX+(a.ListView_reward:getSize().width-105*#b-30*(#b-1))/2)
else
a.ListView_reward:setPositionX(a.listX)
end
end
S[5662]=function(a,b)
if#b<4 then
a.listview:setPositionX(a.listviewPosX+(a.listview:getSize().width-105*#b-30*(#b-1))/2)
else
a.listview:setPositionX(a.listviewPosX)
end
end
S[5663]=function(a,b)local c=HeadIcon:new()local d={utid=b.UtID,size=66,quality=b.Quality,fashionId=b.DressID,frameId=b.AvatarID or 0,title_id=b.TitleID}c:setData(d)return c end
S[5664]=function(a,b)
local c=b or g.timeManager:getServerTime()
local d=g.timeUtil:getSecondByString3(config.function_begin)
local e=config.last_days*SECONEDS_DAY
local f=math.floor((c-d)/e)
return f,d+f*e
end
S[5665]=function(a,b)
local c=g.mainData.heroFormationData:getAllArms()
local d=0
for e,f in ipairs(c)do
if f.colorGoldGifts and f.colorGoldGifts[b]and f.colorGoldGifts[b]>0 then
d=d+1
end
end
return d
end
S[5666]=function(a,b)
local c=g.mainData.heroFormationData:getAllArms()
local d=0
for e,f in ipairs(c)do
if f.trayGoldGifts and f.trayGoldGifts[b]and f.trayGoldGifts[b]>0 then
d=d+1
end
end
return d
end
S[5667]=function(a,b)
local c=g.mainData.heroFormationData:getAllHeroInfo()
local d=0
for e,f in ipairs(c)do
if f.colorGoldGifts and f.colorGoldGifts[b]and f.colorGoldGifts[b]>0 then
d=d+1
end
end
return d
end
S[5668]=function(a,b)
local c=g.mainData.heroFormationData:getAllHeroInfo()
local d=0
for e,f in ipairs(c)do
if f.gildGoldGifts and f.gildGoldGifts[b]and f.gildGoldGifts[b]>0 then
d=d+1
end
end
return d
end
S[5669]=function(a,b)
local c=g.mainData.heroFormationData:getAllHeroInfo()
local d=0
for e,f in ipairs(c)do
if f.trayGoldGifts and f.trayGoldGifts[b]and f.trayGoldGifts[b]>0 then
d=d+1
end
end
return d
end
S[5670]=function(a,b)
local c=g.mainData.heroFormationData:getArmInfo(b)
local d={}
for e=1,4 do
local f=c:getArm(e)
if f then
d[e]={dbItem=f.dbItem}
end
end
a.currentArms=d
end
S[5671]=function(a,b)
local c=nil
if a.actEndTimes[b]then
c=a.actEndTimes[b]()
else
c=g.timeManager:getServerTime()+a.tenYears
end
g.localDataManager:setValue(string.format("%s%s","activity",b),c)
end
S[5672]=function(a,b)
local c=0
local d=g.mainData.heroFormationData:getAllAwakes()
for e,f in ipairs(d)do
if f.colorGoldGifts and f.colorGoldGifts[b]and f.colorGoldGifts[b]>0 then
c=c+1
end
end
return c
end
S[5673]=function(a,b)
local c=0
local d=g.mainData.heroFormationData:getAllAwakes()
for e,f in ipairs(d)do
if f.trayGoldGifts and f.trayGoldGifts[b]and f.trayGoldGifts[b]>0 then
c=c+1
end
end
return c
end
S[5674]=function(a,b)
local c=0
local d=g.mainData.heroFormationData:getAllPets()
for e,f in ipairs(d)do
if f.colorGoldGifts and f.colorGoldGifts[b]and f.colorGoldGifts[b]>0 then
c=c+1
end
end
return c
end
S[5675]=function(a,b)
local c=0
local d=g.mainData.heroFormationData:getAllPets()
for e,f in ipairs(d)do
if f.trayGoldGifts and f.trayGoldGifts[b]and f.trayGoldGifts[b]>0 then
c=c+1
end
end
return c
end
S[5676]=function(a,b)
local c=0
local d=g.mainData.heroFormationData:getAllTreasures()
for e,f in ipairs(d)do
if f.colorGoldGifts and f.colorGoldGifts[b]and f.colorGoldGifts[b]>0 then
c=c+1
end
end
return c
end
S[5677]=function(a,b)
local c=0
local d=g.mainData.heroFormationData:getAllTreasures()
for e,f in ipairs(d)do
if f.trayGoldGifts and f.trayGoldGifts[b]and f.trayGoldGifts[b]>0 then
c=c+1
end
end
return c
end
S[5678]=function(a,b)
local c=(b-1)*8+1
local d=b*8
local e=g.mainData.contestData:getPromotionHeroData()
local f={}
for h=c,d do
table.insert(f,e[h])
end
return f
end
S[5679]=function(a,b,c)
super.ctor(a)
a._proxy=SuperMapMapProxy:ins()
a:initLayout()
a:initlist()
a:setOutSideClose(true)
local d,e=a._proxy:getPersonFightInfoByUid(c.Uid)
a:initListData(d,e)
end
S[5680]=function(a,b,c)
super.ctor(a,b)
a:initLayout()
a._chapter_id=c.chapter_id
a._dto=g.databaseManager.copyReader:getCopyInfoById(c.copyId)
a._gotRewardCb=c.cb
a:refreshLayout()
a:setOutSideClose(true)
end
S[5681]=function(a,b,c)
super.ctor(a,b,c)
a.pos=c[1]
a.gift=c[2]
a.type=c[3]
a:initLayout()
a:setOutSideClose(true,true,true)
a:initGift()
end
S[5682]=function(a,b,c)
local d=ArmItem:new()
d.getMasterIdCallback=function()return a:_getMasterId()end
d.onTouchCallback=function(b)a:_onTouch(b)end
if(c==a.arm_alert)then
d.show_arrow=true
end
return d
end
S[5683]=function(a,b,c)
local d=0
if b and next(b)then
for e,f in ipairs(b)do
if f.id==f[1]then
d=a:getAttrValue(f[1],f[2])
break
end
end
end
return d
end
S[5684]=function(a,b,c,d,e)
if(b=="ok")then
d:setDressId(c[2])
if(e)then
e()
end
g.alertSuspend:showAlert(lang("translate_1194"))
sendNotification(g.noteConst.NOTE_FASHION_CHANGE,d["formationPos"])
end
end
S[5685]=function(a)
a._proxy=nil
a._type=nil
a._use_type=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._lst_select_index=nil
a._cur_select_index=nil
a._lst_add_info=nil
a:removeNoter()
super.dispose(a)
end
S[5686]=function(a)
a.attr_brochureGiftAddAll={}
for b,c in pairs(a.brochure)do
if c then
for d,e in pairs(c:getAttrAllMap())do
local f=a.attr_brochureGiftAddAll[d]or 0
a.attr_brochureGiftAddAll[d]=f+e
end
end
end
end
S[5687]=function(a)
a.is_show_panel_spirit=not a.is_show_panel_spirit
a.panel_arm:setVisible(not a.is_show_panel_spirit)
a.panel_spirit:setVisible(a.is_show_panel_spirit)
if(a.is_show_panel_spirit)then
a.button_spirit:loadTextureNormal("jsonUI/publicSource/button/public_button_zhuangbei_new.png")
else
a.button_spirit:loadTextureNormal("jsonUI/publicSource/button/public_button_zhanhun_new.png")
end
a:updateLabelJob()
end
S[5688]=function(a)
a:initTimer()
local b=function()
if a.delay_timer then
g.timerManager:removeTimer(a.delay_timer)
end
a.delay_timer=nil
sendNotification(g.firstRideConst.FIRST_RIDE_PERIOD_CHANGE)
end
a.delay_timer=g.timerManager:addTimer(1,nil,b,1)
end
S[5689]=function(a)g.mainData.userdata:unbindSetter("execution",a)if a._info_sprite then a._info_sprite:dispose()end a._info_sprite=nil if a._resourcesUI then a._resourcesUI:dispose()end a._resourcesUI=nil a:removeNoter()super.dispose(a)end
S[5690]=function(a)
super.ctor(a)
a._rewardDatas={}
a._taskDatas={}
a._taskTypeDatas={}
a._rankDataMap={}
a.rankTabIndex=1
a.rankBgArray={"public_bg_l2_di","public_bg_l2_di","public_bg_l2_di","public_bg_l2_di"}
a.rankIconArray={"public_icon_rank1","public_icon_rank2","public_icon_rank3"}
end
S[5691]=function(a)super.ctor(a)a.relationTipsTab=a:initRelationTipsTab()a.resetTime=10 a.lastResetTimeStamp=0 a.recommendFriendList=nil a.energyGiftNum=g.databaseManager.currentConfigReader:getEnergyGiftNum()a.chatMailTips=lang"friend_25"a.chatMailVIP=1 a.chatMailLV=40 end
S[5692]=function(a)
for b,c in ipairs(a.arm["dbItem"]["star_gift"])do
local d,e,f=c[1],c[2],c[3]
if(a.arm["star_level"]<d)then
return f,d,e
end
end
end
S[5693]=function(a)for b=1,2 do a["image_autowash_bg"..b]=a.panel:getUIByName("Image_autowash_bg"..b)a["image_autowash_on"..b]=a.panel:getUIByName("Image_autowash_on"..b)a["label_autowash_des"..b]=a.panel:getUIByName("Label_autowash_des"..b)end end
S[5694]=function(a)
if a._playeEffect~=nil then
a._playeEffect:removeFromParentAndCleanup(true)
a._playeEffect=nil
end
local b="zhuangbeixilianTX"
a._playeEffect=g.uiEffectUtil:playArmature(b,b,ccp(0,0),1,a.image_bg,nil,function()
end)
end
S[5695]=function(a)if a.select_num==0 then g.alertSuspend:showAlert(lang"translate_1052")return end a.proxy.baoWuMatrialMap=a.baoWuMatrialMap if a.proxy:sendTreasureReinforceRequest(a._arm)then a.cb()else a.proxy.baoWuMatrialMap={}end a:close()end
S[5696]=function(a)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_102,false)then a.godAnimalSlot:setLock(false)local b=g.mainData.heroFormationData:getGodAnimalData()[1]a.godAnimalSlot:setData(b)else a.godAnimalSlot:setLock(true)end end
S[5697]=function(a)if not a._all_cost_material_ids then return true end local b=false local c=true for d,e in pairs(a._all_cost_material_ids)do b=true if e and e>1 then c=false end end if c and b then g.alertSuspend:showAlert(lang"arm_multi_click_tip")end end
S[5698]=function(a)
local b=a._proxy:getDbReader()
local c=b:getAllIds()
for d,e in ipairs(c)do
local f=a._proxy:getCanGetRewardByType(e)
local g=a._panel:getUIByName("Image_redPoint"..d)
g:setVisible(f)
end
end
S[5699]=function(a)
local b=a.proxy:getTimeLessSec()
if b and b<=0 then
g.util:shader(a.button_receive,0)
a.button_receive:setTouchEnabled(true)
else
g.util:shader(a.button_receive,1)
a.button_receive:setTouchEnabled(false)
end
end
S[5700]=function(a)
local b=g.timeManager:getServerTime()
a.acc_time=math.min(a.maxAccTime,b-a.beginAccTime)
local c=math.floor(a.acc_time/a.clanConfig.onHook_lowerLimit)
a.item_num=c*a.item[3]or 0
end
S[5701]=function(a)
local b={
smTiledMapIns=a,
}
local c=a._map:getTileMaxZOrder()+g.superMapConst.ITEM_ZORDR_LV.mark
a.tileColorCpt=SuperMapTileColorCpt:new(b)
a._map:addChild(a.tileColorCpt)
a._map:reorderChild(a.tileColorCpt,c)
end
S[5702]=function(a)
local b={}
b.Button_jinjie=function()
a.proxy:ployProgressUp(a.item.dbItem.id,function()
a:update()
g.moduleManager.open(g.panelNameConst.ployProgressOkPanel,{item=a.item})
end)
end
return b
end
S[5703]=function(a)
local b={}
b["Button_reduce500"]=64
b["Button_add500"]=64
b["Button_buy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_selectBg1"]=g.soundConst.SOUND_SELECTED
b["Image_selectBg2"]=g.soundConst.SOUND_SELECTED
b["Image_selectBg3"]=g.soundConst.SOUND_SELECTED
return b
end
S[5704]=function(a)
local b={}
for c,d in ipairs(a:getYanWu())do
if(not d.dbItem.last_yanwuid)and d.reinforce_level==0 and d.progress_level==1 then
table.insert(b,d)
end
end
a:sortYanWuItemLower(b)
return b
end
S[5705]=function(a,b)
a.isActivate=true
a.reinforce_exp=b["exp"]
a.reinforce_level=b["level"]
a.progress_level=b["star"]
if b["pos"]and b["pos"]>0 then
a:bindFormationPos(b["pos"])
end
a:_calculateAttr()
end
S[5706]=function(a,b)
if not a._all_list then
a._all_list={}
end
a:addDataToList(a._all_list,b.data)
a._all_list_num=tonumber(b.count)
a._list_Offset=tonumber(b.offset)+LegionCrossServerConst.PGGE_REQUEST_NUM
sendNotification(g.netConst.CS_LEGION_CROSS_SERVER_GETGUILDLIST)
end
S[5707]=function(a,b)
if(a._itemIcon)then
a._itemIcon:removeFromParentAndCleanup(true)
a._itemIcon=nil
end
local c=BaseItemIcon:new()
c:setItemInfo(a.item,100)
a._itemIcon=c
a.image_frame:addChild(c)
a:addProgressLevelStar()
end
S[5708]=function(a,b)
if(b==nil)then
return false
end
if(ArmConst.isArm(b["type"]))then
if(b["dbItem"]["if_upgrade"]==1)then
if(ArmEvolveProxy:ins():isArmCanEvolve(b))then
return true
end
end
end
return false
end
S[5709]=function(a,b)
local c=CCArray:create()
a.lay_bg_white:setOpacity(1*255)
c:addObject(CCDelayTime:create(5/60))
c:addObject(CCFadeOut:create(30/60))
a.lay_bg_white:runAction(CCSequence:create(c))
end
S[5710]=function(a,b)local c=a:getSlot(b)c:update()local d=FormationUtil:isHaveBetterSoulJade(a.currentPosition,b)local e=g.mainData.heroFormationData:getSoulJadeInfo(a.currentPosition)local f=e:getItem(b)c:showUiPoint(d)end
S[5711]=function(a,b)local c=a:getSlot(b)c:update()local d=FormationUtil:isHaveBetterSoulStone(a.currentPosition,b)local e=g.mainData.heroFormationData:getBrochureInfo(a.currentPosition)local f=e:getItem(b)c:showUiPoint(d)end
S[5712]=function(a,b)
local c=b.data.data
local d=c.message.channel
if d==g.chatConst.CHAT_TAB_GUILD_CROSS_SERVER then
local e=g.timeManager:getServerTime()
if e-a.chatTime>1 then
a.chatTime=e
a:setChatInfo(c)
end
end
end
S[5713]=function(a,b)local c=0 for d,e in pairs(a.bagArmMap)do if not(e:isReinforced()or e:isProgressed()or e:isWashed())then if e.dbItem.id==b then c=c+1 end end end return c end
S[5714]=function(a,b)
local c={}
c[HeroConst.country_wei]="public_bg_weiguo2.png"
c[HeroConst.country_shu]="public_bg_shuguo2.png"
c[HeroConst.country_wu]="public_bg_wuguo2.png"
c[HeroConst.country_qun]="public_bg_qunxiong2.png"
return string.format("%s%s%s",g.resPathConst.PublicSource,"bg/",c[b])
end
S[5715]=function(a,b,c)
super.ctor(a,b,c)
a._proxy=SuperMapMapProxy:ins()
a:initData(c)
a:initLayout()
a:addNoter()
a:setOutSideClose(true,true,true)
sendNotification(g.superMapConst.CC_HIDE_MAP_ITEMS,false)
end
S[5716]=function(a,b,c)
super.ctor(a,b,c)
a._proxy=SuperMapMapProxy:ins()
a:initData(c)
a:initLayout()
a:addNoter()
a:setOutSideClose(true,true,true)
sendNotification(g.superMapCopyConst.CC_HIDE_MAP_ITEMS,false)
end
S[5717]=function(a,b,c)
super.setData(a,b,c)
a.nameLab:setText(COLOR_CONST[b.quality])
a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.quality)))
a.selectImg:setVisible(a.data.bSelect)
end
S[5718]=function(a,b,c)
if b==nil or c==nil then return 0 end
local d=math.pow(c.x-b.x,2)
local e=math.pow(c.y-b.y,2)
return math.sqrt(d+e)
end
S[5719]=function(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("ShopCommonQuickChooseCell")
if d~=nil then
return d
end
d=ShopCommonQuickChooseCell:new()
d:setCellType("ShopCommonQuickChooseCell")
d:setProxy(a._proxy)
d.onCellNumChangeCallback=function()a:onCellNumChange()end
return d
end
S[5720]=function(a,b,c)local d={}for e,f in pairs(b)do local h={g.priceTypeConst.ITEM,tonumber(e),f}table.insert(d,h)end g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)end
S[5721]=function(a,b,c,d)
for e,f in ipairs(d)do
g.mainData.herosData:delHeroInfo({f})
end
sendNotification(g.noteConst.REFINERY_SHOW,{type=DecomposeConst.BUTTON_REFINERY_HERO})
g.mainData.heroFormationData:updateState()
FormationTipUtil:showFcTip()
end
S[5722]=function(a,b,c,d)local e=a.jsonUI:getUIByName(b)local f=a.jsonUI:getUIByName(c)local g=a.jsonUI:getUIByName(d)local h=HunShiSlot:new()h:regUi(e,f,g)return h end
S[5723]=function(a,b,c,d)local e=a.jsonUI:getUIByName(b)local f=a.jsonUI:getUIByName(c)local g=a.jsonUI:getUIByName(d)local h=HunYuSlot:new()h:regUi(e,f,g)return h end
S[5724]=function(a,b,c,d,e)
local f={}
f.type=g.modelConst.MT_NORMALEFFECT
f.motion_id=b
f.path="MagicEffect/"
local h=g.actionDisplayManager:getActionSprite(f)
c:addNode(h,d)
h:playArmatureWithIndex(e)
return h
end
S[5725]=function(a,b,c,d,e,f)
local g=HeadIcon:new()
local h={
utid=c,
size=b,
quality=d,
fashionId=e,
frameId=f,
}
g:setData(h)
g.playerTitle:setVisible(false)
return g
end
S[5726]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_list,ActCheckNewYearItemCell,100,5,1,100,0)
a._listViewAdapter:resetData(a.reward)
a.listX=a.ListView_list:getPositionX()
a:setListViewPos(a.reward)
end
S[5727]=function(a)
a._panel_buttons:setVisible(a._cur_type_index==2)
a._listreward:setVisible(a._cur_type_index~=2)
a._img_missionbg:setVisible(a._cur_type_index~=2)
a._btn_buy:setVisible(a._cur_type_index==2)
a._lab_leftNum:setVisible(a._cur_type_index==2)
end
S[5728]=function(a)
a._proxy=nil
a:removeNoter()
if a._listViewAdapter then a._listViewAdapter:dispose()a._listViewAdapter=nil end
if a._listViewItem then a._listViewItem:dispose()a._listViewItem=nil end
a.panel:removeFromParentAndCleanup(true)
super.dispose(a)
end
S[5729]=function(a)
a:removeNoter()
if a._itemListView then
a._itemListView:dispose()
a._itemListView=nil
end
if a._attListView then
a._attListView:dispose()
a._attListView=nil
end
a:stopAutoWash()
a.panel:removeFromParentAndCleanup(true)
super.dispose(a)
end
S[5730]=function(a)
pageMap={}
pageMap[LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_HALL_ID]={}
pageMap[LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_HALL_ID]={page_info,page_treads}
adapterMap={}
adapterMap[LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_HALL_ID]={}
adapterMap[LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_HALL_ID][page_info]=LegionCrossServerHallUIAdapter
adapterMap[LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_HALL_ID][page_treads]=LegionCrossServerTrendsUIAdapter
end
S[5731]=function(a)
removeNotification(g.noteConst.HERO_ADD_YANWU_OK,a)
removeNotification(g.noteConst.HERO_REMOVE_YANWU_OK,a)
removeNotification(g.noteConst.HERO_TRANSFER_YANWU_OK,a)
removeNotification(g.noteConst.FORMATION_HERO_ON_OK,a)
removeNotification(g.noteConst.YANWU_REINFORCE_OK,a)
removeNotification(g.noteConst.YANWU_ADVANCED_OK,a)
end
S[5732]=function(a)removeNotification(g.noteConst.REFINERY_ADD_ICON,a)removeNotification(g.noteConst.REFINERY_SHOW,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.HERO_NEW,a)removeNotification(g.noteConst.HERO_DEL,a)removeNotification(g.noteConst.NOTE_DECOMPOSE_BTN_STATE_CHG,a)end
S[5733]=function(a)
if a._cellArr then
for b,c in ipairs(a._cellArr)do
a._cellPool[#a._cellPool+1]=c
c:setPosition(ccp(2000,2000))
c:setVisible(false)
c:clearData()
end
a._cellArr={}
end
end
S[5734]=function(a)if a._effect_cache then for b,c in pairs(a._effect_cache)do c:removeFromParentAndCleanup(true)end end a._effect_cache=nil if a._process_cache then for d,e in pairs(a._process_cache)do e:removeFromParentAndCleanup(true)end end a._process_cache=nil end
S[5735]=function(a)if a._lightenArmature then a._lightenArmature:setVisible(true)return end a._lightenArmature=CCArmature:create"tianmingTX_xiaofazhen"a._lightenArmature:setPosition(ccp(0,0))local b=a._lightenArmature:getAnimation()b:play"tianmingTX_xiaofazhen"a._layout:addNode(a._lightenArmature)end
S[5736]=function(a)
if a._listView then
a._listView:dispose()
a._listView=nil
end
if a._listView_bg then
a._listView_bg:dispose()
a._listView_bg=nil
end
if a._listView_line then
a._listView_line:dispose()
a._listView_line=nil
end
super.dispose(a)
end
S[5737]=function(a)
if a.bt_show:getTitleText()==lang("zyl_bag_8")then
a:compose(1)
elseif a.bt_show:getTitleText()==lang("zyl_bag_9")then
a:go()
elseif a.bt_show:getTitleText()==lang("zyl_bag_7")then
a:compose(1)
end
end
S[5738]=function(a)
if a.proxy.currentSelectedType==DecomposeConst.ITEM then
a.proxy.selectedItemsMap[a._data.id]=nil
else
a.proxy.selectedItemsMap[a._data.hid]=nil
end
a._clearCall()
a:removeFromParentAndCleanup(true)
sendNotification(g.noteConst.NOTE_DECOMPOSE_BTN_STATE_CHG)
end
S[5739]=function(a)
if a.taskReader then return a.taskReader end
local b=g.databaseManager.act9YearsBattlePassTaskReader:getAllIds()
a.taskReader={}
for c,d in ipairs(b)do
a.taskReader[c]=g.databaseManager.act9YearsBattlePassTaskReader:getRowById(d)
end
return a.taskReader
end
S[5740]=function(a)
if not a:isFunctionOpen()then
return false
end
local b=false
if a._remainNum.personalFreight and a._remainNum.personalFreight>0 then
b=true
elseif a._isMaster and(a._remainNum.legionFreight and a._remainNum.legionFreight>0)then
b=true
end
return b
end
S[5741]=function(a)
if(a.item["formationPos"]==nil)then
a.proxy:sendAddHunShi(a.formationPos,a.pos,a.item)
else
a.proxy:sendTransferSoulStone(a.item["formationPos"],a.formationPos,a.item["brochurePos"],a.pos)
end
end
S[5742]=function(a)
local b=a._inviteType
local c=a._listView:getCellByCellTypeFromPool("TreasureCartInviteCell")
if c~=nil then
return c
end
local d={}
d.cart_id=a.cart_id
d.carriageIndex=a._carriageIndex
c=TreasureCartInviteCell:new(d)
c:setCellType("TreasureCartInviteCell")
return c
end
S[5743]=function(a)
local b=a._tileObjectDto:getCityBuildId()
if(not b and a._itemDataTable)then
Logger.showFatal(string.format("物品数据有误 %s %s",g.util:tableToString(a._tileObjectDto.mapCoorDto.coor),g.util:tableToString(a._itemDataTable)))
end
return b
end
S[5744]=function(a)
local b=a._tileObjectDto:getPlaceItemId()
if(not b and a._itemDataTable)then
Logger.showFatal(string.format("物品数据有误 %s %s",g.util:tableToString(a._tileObjectDto.mapCoorDto.coor),g.util:tableToString(a._itemDataTable)))
end
return b
end
S[5745]=function(a)
local b=a.buttonNameConfig[a._shopType]
if(b)then
for c=1,3 do
local d=b[c]
local e=a["bt_tag"..c]
if(d)then
e:setTitleText(d)
else
e:setVisible(false)
end
end
end
end
S[5746]=function(a)
local b=a.userData.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId
if a.userData.userSelfInfo.BaseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_MARCH then
b=a.userData.userSelfInfo.BaseUserWarInfo.BaseMarch.TargetBuildId
end
local c=a.builderData:getItemTableByBuildId(b)
return c
end
S[5747]=function(a)
local b=g.mainData.legionCrossServerData:getImpeachNumber()
local c=false
if b>0 then
c=true
end
a._lb_impeach:setVisible(c)
a._lb_impeach_limit:setVisible(c)
a._lb_impeach_name:setVisible(c)
a._lb_impeach:setText(tostring(b))
end
S[5748]=function(a)
local b=proxy:getChapterGotRewards(a._chapterDto.id)
for c=1,3 do
local d=a["_boxBtn"..c]
if b:getBitValueByIndex(c)==1 then
d:setBright(false)
a:_clearArmatureByIndex(c)
else
d:setBright(true)
end
end
end
S[5749]=function(a)
local b=function()
a.dataTb["praised_num"]=a.dataTb["praised_num"]+1
a.Label_praise_number:setText(a.dataTb["praised_num"])
a:resetBtnPraisestate()
end
a._proxy:doPraise(a.dto.serverId,a.dto.pid,b)
end
S[5750]=function(a)
local b=0
if a._isAllLighten then
b=-20
end
a._centerStarImg:stopAllActions()
a._centerStarImg:setPositionY(a._centerStarOriPosY+b)
g.uiEffectUtil:playFloat(a._centerStarImg,ccp(0,10),ccp(0,-10),1)
end
S[5751]=function(a)
local b={}
b["Button_-_0"]=function()
a._dataClass:addGiftExchangeChoice(a._type,-1)
a:refreshExchangeNum()
end
b["Button_+_0"]=function()
a._dataClass:addGiftExchangeChoice(a._type,1)
a:refreshExchangeNum()
end
return b
end
S[5752]=function(a)
local b={}
for c,d in ipairs(a._dbReader["reward"])do
local e=a.btnState
if e==2 then
e=3
end
table.insert(b,{item=d,isGetState=e})
end
a._listView_buyGet:resetData(b)
end
S[5753]=function(a)
local b={}
for c,d in ipairs(a:mapToTable(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_BINGFU_FRAGMENT)))do
if d.dbItem.sell==1 then
table.insert(b,d)
end
end
a:sortItem(b)
return b
end
S[5754]=function(a,b)
a.armature=LihuiSprite:new()
a.armature:addFazhen()
a.armature.fazhen:setPosition(ccp(0,29))
a.armature:setId(b)
a.armature:setPositionY(-20)
a.panel_hero:addChild(a.armature)
end
S[5755]=function(a,b)
a.dressMap={}
a.dress_new={}
if type(b)~="table"then return end
for c,d in pairs(b)do
d=tonumber(d)
a.dressMap[d]=true
end
a:initBookData(b)
a:regPush()
end
S[5756]=function(a,b)
table.sort(b,
function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality<b.dbItem.quality
end
if a.templateId~=b.templateId then
return a.templateId<b.templateId
end
end
)
end
S[5757]=function(a,b)
table.sort(b,function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality>b.dbItem.quality
end
if a.num~=b.num then
return a.num>b.num
end
end)
end
S[5758]=function(a,b)table.sort(b,function(a,b)if a.isReceive~=b.isReceive then return a.isReceive<b.isReceive end if a.isGet~=b.isGet then return a.isGet>b.isGet end return a.index<b.index end)end
S[5759]=function(a,b)
table.sort(b,function(a,b)
if a.isReceive~=b.isReceive then
return a.isReceive>b.isReceive
end
if a.status~=b.status then
return a.status>b.status
end
return a.id<b.id
end)
end
S[5760]=function(a,b)
if a.icon==nil then
a.icon=BaseHeroIcon:new()
a.icon:setHeroInfo(b,100)
a.img_slot:addChild(a.icon)
else
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
a:addHeroIcon(b)
return
end
end
S[5761]=function(a,b)local c=CCFadeTo:create(1.3,255)local d=CCFadeTo:create(1.3,180)local e=CCArray:create()e:addObject(c)e:addObject(d)b:runAction(CCRepeatForever:create(CCSequence:create(e)))end
S[5762]=function(a,b)
local c=HeadIcon:new()
local d={
utid=b.utid,
size=100,
quality=b.quality,
fashionId=b.dress_id,
frameId=b.avatar_id,
title_id=b.title_id
}
c:setData(d)
a:addUserHead(c)
end
S[5763]=function(a,b)
local c=a:getBrochureExpGoods()
local d={}
local e=b
for f,g in ipairs(c)do
local h=math.floor(e/g.enhance_provide_exp)
e=e%g.enhance_provide_exp
d[g.id]=h
end
return d
end
S[5764]=function(a,b)
local c=a:getGodAnimalLevelExpGoods()
local d={}
local e=b
for f,g in ipairs(c)do
local h=math.floor(e/g.enhance_provide_exp)
e=e%g.enhance_provide_exp
d[g.id]=h
end
return d
end
S[5765]=function(a,b)
local c=a:getGodAnimalProgressExpGoods()
local d={}
local e=b
for f,g in ipairs(c)do
local h=math.floor(e/g.enhance_provide_exp)
e=e%g.enhance_provide_exp
d[g.id]=h
end
return d
end
S[5766]=function(a,b)
local c=a:getHeroExpGoods()
local d={}
local e=b
for f,g in ipairs(c)do
local h=math.floor(e/g.hero_provide_exp)
e=e%g.hero_provide_exp
d[g.id]=h
end
return d
end
S[5767]=function(a,b)
local c=a:getPetExpGoods()
local d={}
local e=b
for f,g in ipairs(c)do
local h=math.floor(e/g.enhance_provide_exp)
e=e%g.enhance_provide_exp
d[g.id]=h
end
return d
end
S[5768]=function(a,b)
local c=a:getSpiritExpGoods()
local d={}
local e=b
for f,g in ipairs(c)do
local h=math.floor(e/g.enhance_provide_exp)
e=e%g.enhance_provide_exp
d[g.id]=h
end
return d
end
S[5769]=function(a,b)
local c=a:getTreasureExpGoods()
local d={}
local e=b
for f,g in ipairs(c)do
local h=math.floor(e/g.enhance_provide_exp)
e=e%g.enhance_provide_exp
d[g.id]=h
end
return d
end
S[5770]=function(a,b)
local c=g.timeUtil:getDayTimeStringBySecond(b,true)
local d=""
if a._curState==a._dataClass.STATE_SHOW then
d=string.format(lang("translate_3897"),c)
else
d=string.format(lang("translate_2428"),c)
end
return d
end
S[5771]=function(a,b)
local c=150
local d=15
local e,f=g.richTextUtil:hypertextToTable(b)
local h=g.richTextUtil:createRichTextFromTable(e,CCSize(550-c-d,0),f)
h:setAnchorPoint(ccp(0,0))
return h
end
S[5772]=function(a,b)local c=#a.btnList for d=1,c do if b==d then a.btnLabelList[d]:setColor(ccc3(0xA1,0x1A,0x06))else a.btnLabelList[d]:setColor(ccc3(0xf8,0xd0,0x55))end end end
S[5773]=function(a,b,c)a.current_id=c a.record=g.databaseManager.fashionReader:getRowById(a.current_id)super.ctor(a)a.proxy=FashionProxy:ins()a:addNoter()a:initLayout()a:update()a:loadRes()end
S[5774]=function(a,b,c)
b:loadTexture(c.path)
b:setFlipX(false)
b:setFlipY(false)
for d,e in pairs(c.direction)do
if e==1 then
b:setFlipX(true)
elseif e==2 then
b:setFlipY(true)
end
end
end
S[5775]=function(a,b,c)
super.ctor(a)
a.proxy=PloyProxy:ins()
a.page=0
a.proxy:checkDataAvialable(function()
a:_initLayout()
a:_initListView()
a:_initButtons()
a:regNoter()
a:update()
end)
end
S[5776]=function(a,b,c)
local d
if b==LEADER then
d=a._listViewLeaderReward:getCellByCellTypeFromPool("RewardCell")
else
d=a._listViewPassengerRewardTab[c]:getCellByCellTypeFromPool("RewardCell")
end
if d~=nil then
return d
end
d=RewardCell:new(CELL_SIZE_REWARD)
d:setCellType("RewardCell")
return d
end
S[5777]=function(a,b,c)
local d=g.mainData.ployData.ployItemMap[b]
local e=d.progress_level+1
d:setLevel(e)
g.mainData.ployData:setCalculateFlag()
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.NOTE_PLOY_UPDATE)
if c then
c()
end
end
S[5778]=function(a,b,c)
local d=false
local e=a.data
if b and b~=""and EFFECTINDEXCHANGE[c]then
local f=e[tostring(EFFECTINDEXCHANGE[c])]
if f and g.util:getTblLen(f)>1 then
d=true
end
end
return d
end
S[5779]=function(a,b,c,d)
if(a:isArmCanAddGift(b,c)==false)then
return
end
g.network:sendMsg(g.netConst.CS_FORGE_GIFTARM,function(e,f)
a:onArmAddGift(b,c,d)
end,{b.id,c})
end
S[5780]=function(a,b,c,d)
if(a:isPetCanAddGift(b,c)==false)then
return
end
g.network:sendMsg(g.netConst.CS_FORGE_GIFTPETE,function(e,f)
a:onPetAddGift(b,c,d)
end,{b.id,c})
end
S[5781]=function(a,b,c,d)
if(a:isTreasureCanAddGift(b,c)==false)then
return
end
g.network:sendMsg(g.netConst.CS_FORGE_GIFTTREASURE,function(e,f)
a:onTreasureAddGift(b,c,d)
end,{b.id,c})
end
S[5782]=function(a,b,c,d)
local e=HeroFormationInfo:new()
e:init(b)
FormationProxy:ins().heroFormationInfo=e
g.moduleManager.open(g.sceneNameConst.formationSceneOther,{["ban_touch_all"]=true},true)
if(d)then
d()
end
end
S[5783]=function(a,b,c,d)local e=d or 1 local f=0 for g=1,e do for h,i in ipairs(c)do if b<i[1]then f=f+i[2]break end end b=b+1 end return f end
S[5784]=function(a,b,...)super.ctor(a,b,...)local c={...}local d=c[1]a._data=d.data a._composeData=d.composeData a._type=d.type a._callBack=d.cb a:init()end
S[5785]=function(a)a._bag_is_update=true a._proxy:resetBaowoAdvanceCostItems()if not a._is_play_effect and not a._in_advance_req and(not a.panel or a.panel:isVisible())then a:cleanCostItems()a._cost_item_nums={}a._forhead_item_nums={}a:initCostItems()end end
S[5786]=function(a)
a.content=a.panel:getUIByName("Label_content")
a.content:setVisible(false)
a.headImg=a.panel:getUIByName("Image_head")
a:createInputBox()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[5787]=function(a)a.label_autowash_des:setText(oneKeyIndex_des_map[a.attr_index])local b=ccc3(g.qualityColourConst.getColourByQualityId(oneKeyIndex_quality_map[a.attr_index]))a.label_autowash_des:setColor(b)local c=a.select_oneKeyIndex_map[a.attr_index]a.image_autowash_on:setVisible(c or false)end
S[5788]=function(a)
a.num=a.num+1
local b=nil
if(a.num<a.num_max)then
b=function()a:playEffect()end
end
UIEffectUtil:playArmatureOnce("shouzhizhiyinTX",nil,ccp(900,300),1,a.panel,nil,b)
end
S[5789]=function(a)
a.panel=g.baseJsonUI:new("UI_emptyBag_Bg")
a.panel_go=a.panel:getUIByName("Panel_go")
a.lb_info=a.panel:getUIByName("Label_info")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a:setData()
end
S[5790]=function(a)
a:removeNoter()
if a.infoItem1 then
a.infoItem1:dispose()
end
if a.infoItem2 then
a.infoItem2:dispose()
end
if a.warnEffect then
a.warnEffect:removeFromParentAndCleanup(true)
a.warnEffect=nil
end
a:removeRes()
super.dispose(a)
end
S[5791]=function(a)
g.assetManager:removeSpriteFrameByName("UI_cuplicate")
a:removeRes()
if a._normalSp then
a._normalSp:dispose()
end
a._normalSp=nil
if a._bgSound then
AudioEngine.stopEffect(a._bgSound)
a._bgSound=nil
end
a:removeBindable()
super.dispose(a)
end
S[5792]=function(a)
super.ctor(a)
a._proxy=LegionCrossFreightProxy:ins()
a._dataClass=g.mainData.legionCrossFreightData
a._listViewRewardTab={}
a._listViewPassenger=nil
a._leaderHeadIcon=nil
a._isLeader=false
a._index=-1
a._carriageIndex=0
a:initCellUI()
end
S[5793]=function(a)
if a._fragmentLayout then
if a._fragmentLayout:getParent()then
a._fragmentLayout:removeFromParentAndCleanup(true)
end
a._fragmentLayout=nil
end
if a._fragmentResMap then
for b,c in pairs(a._fragmentResMap)do
g.assetManager:removeRes(c)
end
a._fragmentResMap=nil
end
end
S[5794]=function(a)if a._timeLblAdapter then a._timeLblAdapter:dispose()a._timeLblAdapter=nil end a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a.label_rewardDes,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)a._timeLblAdapter:setLessTime(a:getLessTime())end
S[5795]=function(a)
if a._unionData then return a._unionData end
a._unionData={}
for b,c in pairs(a.record.hero_union)do
local d=ChessUnionDto:new()
d:setData({id=c})
a._unionData[c]=d
end
return a._unionData
end
S[5796]=function(a)
if a.itemIcon then
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
end
a.itemIcon=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,a.pillItem.dbItem.id,1,g.priceTypeConst.TYPE_5)
a.img_icon:addChild(a.itemIcon)
end
S[5797]=function(a)
if not a._show_list then
a._show_list={}
end
if not a._show_list[a._cur_type]then
a._show_list[a._cur_type]=a:getShowReviewList()
end
local b=a._show_list[a._cur_type]or{}
a._list_show_adapter:resetData(b)
end
S[5798]=function(a)
if not tolua.isnull(a.ployBg)then
a.ployBg:dispose()
a.ployBg:removeFromParentAndCleanup(true)
a.ployBg=nil
end
a.ployBg=PloyIconEffect:new()
a.ployBg:setItem(a.item)
a.panel_ploy:addChild(a.ployBg)
end
S[5799]=function(a)
local b,c=g.mainData.userdata.server_id,g.mainData.userdata.pid
local d,e=a.friendData["server_id"],a.friendData["pid"]
a.proxy:onUserAtkOtherServer(b,c,d,e,a.friendData,function()
end)
end
S[5800]=function(a)local b=DotaPurgatoryCopyFightSceneTips:new()a:addWidget(b)b:setData({elite_data=a.elite_data},a)b:setPosition(ccp(0,475))g.util:adapterNodePosition(b,true)a._tips_daily=b a._tips_daily:refreshLayout()end
S[5801]=function(a)
local b=g.mainData.worldChampionData:getCruStateDto().state
if g.mainData.worldChampionData:cruIsCanSupportState()then
if g.mainData.worldChampionData:isCanSupport(b)then
if not g.mainData.worldChampionData:isHasSupportByState(b,a.curGrade)then
return true
end
end
end
return false
end
S[5802]=function(a)
local b=g.timeManager:getServerTime()
if a._cardEndTime>b then
local c=a._robGrainRechargeReader:getRowById(1)
a._remainNum.personalFreight=a._remainNum.personalFreight+c["privilege2"]
a._remainNum.rob=a._remainNum.rob+c["privilege3"]
end
end
S[5803]=function(a)local b={}b.Panel_beforeClick=g.soundConst.SOUND_UI_NORMAL_CLICK b.Panel_afterClick=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_add=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_select=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_replace=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_scan=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[5804]=function(a)
local b={}
b["Button_exit"]=4
b["Button_equip_looks"]=2
b["Button_equip_attr"]=2
b["Button_strength"]=2
b["Button_reborn"]=2
b["Button_huoqu"]=2
b["Button_qiehuan"]=2
b["Button_book"]=58
b["Button_bright_book"]=2
return b
end
S[5805]=function(a)
local b={}
local c=g.databaseManager.brochureCopyRankListReader:getAllIds()
for d,e in ipairs(c)do
local f=g.databaseManager.brochureCopyRankListReader:getRowById(e)
f["rank_num"]=d
f["index_num"]=d
b[d]=f
end
return b
end
S[5806]=function(a)
local b={}
local c=g.databaseManager.fiendRewardReader:getAllIds()
for d,e in ipairs(c)do
local f=g.databaseManager.fiendRewardReader:getRowById(e)
f["rank_num"]=d
f["index_num"]=d
b[d]=f
end
return b
end
S[5807]=function(a)
local b={}
local c=g.databaseManager.rebelRankRewardReader:getAllIds()
for d,e in ipairs(c)do
local f=g.databaseManager.rebelRankRewardReader:getRowById(e)
f["rank_num"]=d
f["index_num"]=d
b[d]=f
end
return b
end
S[5808]=function(a)local b={}local c=g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_GODARM_GEM)for d,e in pairs(c)do if e.tempItemType==g.itemConsts.ITEM_TYPE_GODARM_GEM then table.insert(b,e)end end a:sortGemData(b)return b end
S[5809]=function(a,b)
a.num=a.num+b
if a.num>a.proxy:getCanBuyTimes()then a.num=a.proxy:getCanBuyTimes()end
a.lb_num:setText(a.num)
a.lb_cost:setText(a:getPriceByNum(a.num))
end
S[5810]=function(a,b)
a:removeItem()
a.petInfoItemAttr=PetInfoItemAttr:new()
a.petInfoItemAttr:setDbItem(b)
a.listView:pushBackCustomItem(a.petInfoItemAttr)
a.petInfoItemSkill=PetInfoItemSkill:new()
a.petInfoItemSkill:setDbItem(b)
a.listView:pushBackCustomItem(a.petInfoItemSkill)
end
S[5811]=function(a,b)
a:removeTime()
a.Label_fuhuo_time:setText(g.timeUtil:getTimeString(b))
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_fuhuo_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(b)
end
S[5812]=function(a,b)
a:removeTime()
a.Label_tishi_time:setText(g.timeUtil:getTimeString(b))
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.timeLabel,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(b)
end
S[5813]=function(a,b)
a:removeTime()
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_other_right,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a.Label_other_right:setText(g.timeUtil:getTimeString(b))
a._timeLblAdapter:setLessTime(b)
end
S[5814]=function(a,b)
g.network:sendMsg(a:_moduleRequestMethodName(),function(c,d)
if a._dataClass:checkErrorStr(c)then
a._dataClass:parseData(c)
if b then b(true)end
else
if b then b(false)end
end
end,{})
end
S[5815]=function(a,b)
if a._selectDataList==nil then a._selectDataList={}end
if a._selectDataList[b.dbItem.quality]==nil then
a._selectDataList[b.dbItem.quality]={}
end
a._selectDataList[b.dbItem.quality][b.id]=b
end
S[5816]=function(a,b)
if a.heroIcon==nil then
a.heroIcon=BaseHeroIcon:new()
a.heroIcon:setHtid(b.id,100)
a.img_slot:addChild(a.heroIcon)
else
a.heroIcon:removeFromParentAndCleanup(true)
a.heroIcon=nil
a:addHeroIcon(b)
end
end
S[5817]=function(a,b)
if b.titleCData.is_infinite==1 then
if b.time~=0 then
return true
else
return false
end
else
local c=g.timeManager:getServerTime()
if b.time~=0 and c<b.time+b.titleCData.time then
return true
else
return false
end
end
end
S[5818]=function(a,b)if b<=0 then return true end local c=a.activeTime[b].reward_end_time local d=g.timeManager:getServerTime()local e=g.timeUtil:getToday0AmTimeStamp(a.second)local f=d-e return math.ceil(f/86400)>c end
S[5819]=function(a,b)
if(a["value"]["num"]>b["value"]["num"])then
return true
elseif(a["value"]["num"]<b["value"]["num"])then
return false
end
return a["value"]["per"]<b["value"]["per"]
end
S[5820]=function(a,b)
local c,d=a:getRoundAndBeiginTime()
local e=g.timeManager:getServerTime()-d
local f=a:getAllPhases()
for h,i in ipairs(f)do
if e>=i[1]and e<=i[2]then
return i
end
end
end
S[5821]=function(a,b)local c,d=b:isGreatSealCanLevelUp()if d=="level_limit"then g.alertSuspend:showAlert(lang"translate_745")elseif d=="no_item"then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a.itemList[1]})end return c end
S[5822]=function(a,b)
local c=b.data
local d=g.mainData.superMapMapFodderData.propData
local e=d:getPropData(c.newItemInfo.ItemId)
if c.oldItem and c.oldItem.ItemBaseInfo then
a:removeEntity(c.oldItem.ItemBaseInfo.ItemId)
end
a:addEntity(e)
end
S[5823]=function(a,b,c)
a.network:sendMsg(
g.netConst.CS_CC_USER_ENTER,
function(c,d)
if c.err==0 then
local e={
guild_gift=c.guild_gift,
speed_up_cost=c.speed_up_cost
}
b(e)
else
a:dealRespErrCode(c.err)
end
end
)
end
S[5824]=function(a,b,c)
a:clearAllState()
a._is_team_battle_cs=true
LegionCrossFreightProxy:ins()
a._proxy=TeamRobReportProxy:ins()
a._roundTest=0
a._leftNum=0
a._rightNum=0
a._winRecord=a._proxy:getFightEndData().winNumMap
a:dataReady()
end
S[5825]=function(a,b,c)
super.ctor(a)
c=c or{}
a._sure_back=c["sureCb"]
a._proxy=GodAnimalTowerProxy:ins()
a._left_buy_num=a._proxy:getLeftBuyTimes()
a:initLayout()
a:updateBuyNum(1)
a:setOutSideClose(true)
end
S[5826]=function(a,b,c)
super.ctor(a,b,c)
a.heroInfo=c
a.proxy=HeroDressProxy:ins()
a.proxy.is_show_lihui=true
a.motion_id_map={}
a.list_view_hero_story=nil
a.armature_name=nil
a:initLayout()
a:initDressDataList()
end
S[5827]=function(a,b,c)
if a.achievementList[b]then
a.achievementList[b]["number"]=c
local d=a.achievementList[b]["id"]
local e=AchievementDto:new(b)
if e.targetNum<=c then
a:setShareStateByShareId(d,1)
end
end
end
S[5828]=function(a,b,c)
if b=="sensitive_word"then
g.alertSuspend:showAlert(lang("translate_2427"))
return
end
a._search_list=b.data
a._all_search_num=tonumber(b.count)
a._search_Offset=tonumber(b.offset)+LegionCrossServerConst.PGGE_REQUEST_NUM
sendNotification(g.netConst.CS_LEGION_CROSS_SERVER_SEARCHGUILD)
end
S[5829]=function(a,b,c)
local d,e
if c>1000000 then
d="PlayerTitleItem"
e=PlayerTitleItem
else
d="HeroTitleItem"
e=HeroTitleItem
end
local f=a.mainLVA:getCellByCellTypeFromPool(d)
if f~=nil then
return f
end
f=e:new()
f:setCellType(d)
return f
end
S[5830]=function(a,b,c,d)if d.gid==nil then return end a.tempNums[b][d.gid]=nil if a.tempNums[c]==nil then a.tempNums[c]={}end a.tempNums[c][d.gid]=d end
S[5831]=function(a,b,c,d,e)
if(b==true)then
g.mainData.userdata:setDressId(d)
g.mainData.heroFormationData.rpNode_arm:clearState()
if(e)then
e()
end
sendNotification(g.noteConst.NOTE_FASHION_CHANGE,1)
FormationTipUtil:showFcTip()
end
end
S[5832]=function(a,b,c,d,e)
local f=g.mainData.greatSealData:getGreatSealByPos(d)
if f then
f.formationPos=nil
end
e.formationPos=d
g.mainData.greatSealData:setCalculateFlag()
sendNotification(g.noteConst.NOTE_ADD_GREATSEAL_OK,{e})
FormationTipUtil:showFcTip()
end
S[5833]=function(a,b,c,d,e,f)
if(b=="ok")then
g.spendManager:spendByInfo(g.priceTypeConst.GOLD,e)
g.mainData.heroFormationData.partner[d]=0
if(f)then
f()
end
sendNotification(g.noteConst.OPEN_PARTNER_OK)
end
end
S[5834]=function(a)
a.Panel_dadou:setVisible(false)
local b=a.itemData:isBuildFighting()
if not a.fightEffect then
a.fightEffect=g.uiEffectUtil:playArmature("clanContend_dadou","clanContend_dadou",ccp(0,0),0,a.Panel_dadou,0)
end
a.Panel_dadou:setVisible(b)
end
S[5835]=function(a)
a.attr_heroAura_addall={}
local b=a:getAllHeroInfo()
for c,d in ipairs(b)do
for e,f in pairs(d["heroAttrInfo"]:getAuraAttrAllMap())do
a.attr_heroAura_addall[e]=(a.attr_heroAura_addall[e]or 0)+f
end
end
end
S[5836]=function(a)
a.attr_heroColorGold_addall={}
local b=a:getAllHeroInfo()
for c,d in ipairs(b)do
for e,f in pairs(d["heroAttrInfo"]:getColorGoldAttrAllMap())do
a.attr_heroColorGold_addall[e]=(a.attr_heroColorGold_addall[e]or 0)+f
end
end
end
S[5837]=function(a)
a.attr_heroDarkGold_addall={}
local b=a:getAllHeroInfo()
for c,d in ipairs(b)do
for e,f in pairs(d["heroAttrInfo"]:getDarkGoldAttrAllMap())do
a.attr_heroDarkGold_addall[e]=(a.attr_heroDarkGold_addall[e]or 0)+f
end
end
end
S[5838]=function(a)
a.attr_heroGildGold_addall={}
local b=a:getAllHeroInfo()
for c,d in ipairs(b)do
for e,f in pairs(d["heroAttrInfo"]:getGildGoldAttrAllMap())do
a.attr_heroGildGold_addall[e]=(a.attr_heroGildGold_addall[e]or 0)+f
end
end
end
S[5839]=function(a)
a.attr_heroGold_addall={}
local b=a:getAllHeroInfo()
for c,d in ipairs(b)do
for e,f in pairs(d["heroAttrInfo"]:getGoldAttrAllMap())do
a.attr_heroGold_addall[e]=(a.attr_heroGold_addall[e]or 0)+f
end
end
end
S[5840]=function(a)
a.attr_heroPurpleGold_addall={}
local b=a:getAllHeroInfo()
for c,d in ipairs(b)do
for e,f in pairs(d["heroAttrInfo"]:getPurpleGoldAttrAllMap())do
a.attr_heroPurpleGold_addall[e]=(a.attr_heroPurpleGold_addall[e]or 0)+f
end
end
end
S[5841]=function(a)
a.attr_heroTrayGold_addall={}
local b=a:getAllHeroInfo()
for c,d in ipairs(b)do
for e,f in pairs(d["heroAttrInfo"]:getTrayGoldAttrAllMap())do
a.attr_heroTrayGold_addall[e]=(a.attr_heroTrayGold_addall[e]or 0)+f
end
end
end
S[5842]=function(a)
a.data={}
local b=g.databaseManager.heroDressBookPointReader:getAllIds()
for c,d in ipairs(b)do
local e=g.databaseManager.heroDressBookPointReader:getRowById(d)
table.insert(a.data,e)
end
a.listViewAdapter:resetData(a.data)
end
S[5843]=function(a)a.item=a.item or g.mainData.greatSealData:getGreatSealById(1)a:initQueue(g.mainData.greatSealData:getGreatSeals())a:addNoter()a:loadRes()a:initLayout()a:setItem()a:setPage()a:panelReady()end
S[5844]=function(a)
a.item_list={}
a.panel=g.baseJsonUI:new("UI_heroDetail_detailBg")
a.panel:setTouchEnabled(false)
a.listView=a.panel:getUIByName("ListView_3")
a.height,a.height_union=0,0
g.assetManager:loadRes(shouzhizhiyinTX)
a:parseEffectConfig()
end
S[5845]=function(a)
a.touchPnl:setTouchEnabled(false)
local b=CCArray:create()
b:addObject(CCFadeOut:create(0.5))
local c=function()
a:removeFromParentAndCleanup(true)
end
b:addObject(CCCallFunc:create(c))
a:runAction(CCSequence:create(b))
end
S[5846]=function(a)
a:initData()
a:initlayout()
a:setListView()
a:refreshUI()
a:_addNoter()
a:initTimer()
a.timeId=g.timerManager:addTimer(1,function()
a:initTimer()
end)
a:initTimer()
a:setTaskRpState()
end
S[5847]=function(a)
for b,c in pairs(a.selectedItemsMap)do
if not a.selectedItemsTmpMap[b]then
a.selectedItemsTmpMap[b]=c
else
a.selectedItemsTmpMap[b].num=a.selectedItemsTmpMap[b].num+c.num
end
a.currentSelectedNum=a.currentSelectedNum+1
end
end
S[5848]=function(a)
if a._sceneArmatureContainer and a._sceneArmatureContainer:getParent()then
a._sceneArmatureContainer:removeAllChildrenWithCleanup(true)
end
if a._armatureNames then
for b,c in pairs(a._armatureNames)do
g.assetManager:removeRes(string.format("sceneEffect/%s",b))
end
end
a._armatureNames={}
end
S[5849]=function(a)if a._starArmature1 then a._starArmature1:setVisible(true)if a._starArmature2 then a._starArmature2:setVisible(true)end return end a._starArmature1=g.uiEffectUtil:playArmature("fubentongguanTX","fubentongguanTX_changtai",ccp(a._starImg:getPosition()),1,a._container,999)end
S[5850]=function(a)if a._timeLblAdapter then a._timeLblAdapter:setLessTime(a:getLessTime())return end a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a.lb_lessTimer,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)a._timeLblAdapter:setLessTime(a:getLessTime())end
S[5851]=function(a)if a._timerId~=nil and a._timerId~=-1 then g.timerManager:removeTimer(a._timerId)a._timerId=-1 end if a._sweepWatchdogTimerId~=nil and a._sweepWatchdogTimerId~=-1 then g.timerManager:removeTimer(a._sweepWatchdogTimerId)a._sweepWatchdogTimerId=-1 end end
S[5852]=function(a)if a.heroInfo.isProtagonist then a.button_lock:setVisible(false)return else a.button_lock:setVisible(true)end if not a.heroInfo:getIsLock()then a.button_lock:loadTextures("jsonUI/publicSource/button/public_button_heroxilian_lock1.png",nil,nil)else a.button_lock:loadTextures("jsonUI/publicSource/button/public_button_heroxilian_lock2.png",nil,nil)end end
S[5853]=function(a)
if not a.uiSkill then
a.uiSkill=g.baseJsonUI:new("UI_ploy_icon_skillItem")
a.uiSkill:setSize(CCSize(220,270))
a.listView:pushBackCustomItem(a.uiSkill)
a.lbSkill=a.uiSkill:getUIByName("Label_2")
a.lbSkill:setPositionY(270)
end
end
S[5854]=function(a)
if(a.item["formationPos"]==nil)then
a.proxy:sendAddPloy(a.formationPos,a.item.dbItem.id)
else
a.proxy:sendTransPloy(a.item["formationPos"],a.formationPos)
end
if(a.callback_close)then a.callback_close()end
end
S[5855]=function(a)
local b,c=a:canGetReward()
if b[1]then
a.Button_all:setTouchEnabled(true)
g.util:shader(a.Button_all,0,true)
else
a.Button_all:setTouchEnabled(false)
g.util:shader(a.Button_all,1,true)
end
end
S[5856]=function(a)
local b=CCArray:create()
local c=CCScaleTo:create(0.1,0.3)
b:addObject(c)
local d=CCCallFunc:create(function()
super.close(a)
end)
b:addObject(d)
a._panel:runAction(CCSequence:create(b))
end
S[5857]=function(a)
local b=CCArray:create()
local c=CCScaleTo:create(0.1,0.3)
b:addObject(c)
local d=CCCallFunc:create(function()
super.close(a)
end)
b:addObject(d)
a.panel:runAction(CCSequence:create(b))
end
S[5858]=function(a)
local b=PetProgressItemSlot:new()
local c=a.panel:getUIByName("Image_frame1")
b:regUi(c)
a["slot_1"]=b
local d=PetProgressItemSlot:new()
local e=a.panel:getUIByName("Image_frame2")
d:regUi(e)
a["slot_2"]=d
end
S[5859]=function(a)
local b=a._centerStarImg
local c=ccp(b:getPosition())
local d=CCArray:create()
d:addObject(CCMoveTo:create(40/60,ccp(c.x,c.y-20)))
b:runAction(CCSequence:create(d))
end
S[5860]=function(a)
local b=a.proxy.activeTime[a.day]["active_end_time"]
local c=g.timeUtil:getSecondByString(g.openServerTime)
local d=g.timeUtil:getToday0AmTimeStamp(c)
local e=d+24*60*60*b
return e-g.timeManager:getServerTime()
end
S[5861]=function(a)
local b=a.proxy.activeTime[a.day]["reward_end_time"]
local c=g.timeUtil:getSecondByString(g.openServerTime)
local d=g.timeUtil:getToday0AmTimeStamp(c)
local e=d+24*60*60*b
return e-g.timeManager:getServerTime()
end
S[5862]=function(a)
local b={}
b["Button_fight"]=function(...)
local b=function()
g.util:shader(a.Button_fight,1,true)
sendNotification(g.superMapBrawlConst.CC_NOTE_GOTO_BATTLE_LIST)
end
a._proxy:sendChallenge(a.userInfo.BaseUserInfo.Uid,b)
end
return b
end
S[5863]=function(a)
local b={}
b["Button_fight"]=function(...)
local b=function()
g.util:shader(a.Button_fight,1,true)
sendNotification(g.superMapConst.CC_NOTE_GOTO_BATTLE_LIST)
end
a._proxy:sendChallenge(a.userInfo.BaseUserInfo.Uid,b)
end
return b
end
S[5864]=function(a,b)
a._lb_name:setText(a._data.name)
a._lb_name:setColor(ccc3(255,200,92))
a._lb_info:setText(a._data.name_des)
a._lb_num:setText(a._dataClass._myGift[a._data.id]or 0)
end
S[5865]=function(a,b)
a.image_fc:setText(b*g.mainData.heroFormationData:getHeroNum())
local c=a.image_fc:getSize().width+a.image_zhanli:getSize().width
a.image_zhanli:setPositionX(a:getSize().width/2-c/2)
end
S[5866]=function(a,b)
if b==1 then
a.plusImg:setVisible(true)
a.equalImg:setVisible(false)
elseif b==2 then
a.plusImg:setVisible(false)
a.equalImg:setVisible(true)
else
a.plusImg:setVisible(false)
a.equalImg:setVisible(false)
end
end
S[5867]=function(a,b)
local c=HeadIcon:new()
local d={
utid=b.utid,
size=90,
quality=b.quality,
fashionId=b.dress_id,
frameId=b.avatar,
}
c:setData(d)
c:setPosition(ccp(0,0))
return c
end
S[5868]=function(a,b)
local c=a:getDbReader()
if a:getIsRechargedByType(b)then
local d=c:getRowById(b)
local e=d["time"]
for f=1,e do
local g=a:getIsCanReceiveByTypeAndDay(b,f)
if g then
return true
end
end
end
return false
end
S[5869]=function(a,b)
local c=b.data
local d=c.carriageIndex
a._tempInfo.defender[d]=c.playerData
a._proxy:funcTip("邀请押镖 当前defender",a._dataClass:getTempNewCartInfo(a._type).defender)
a._tempWidgetTable[d]:setData(c.playerData,d)
end
S[5870]=function(a,b)
local c=b.data
local d=c.carriageIndex
local e=a._tempInfo.passenger[d]
table.insert(e,c.playerData)
a._proxy:funcTip("邀请乘客 当前Passenger",a._tempInfo.passenger)
a._carriageTable[5-d]:setData(d)
end
S[5871]=function(a,b)
local c=g.mainData.legionCrossServerData:getGuildMemberType()
local d=b["member_type"]
local e=a:getAppointPrivilege(c,d)
if e then
g.moduleManager.open(g.panelNameConst.legionCrossServerAppointPanel,b)
else
g.alertSuspend:showAlert(lang("legion_appoint_tips"))
end
end
S[5872]=function(a,b,c)
a:loadRes(b)
if(a.effect_book)then
a.effect_book:removeFromParentAndCleanup(true)
a.effect_book=nil
end
a.effect_book=g.uiEffectUtil:playArmature(b,c,ccp(1136/2,640/2),0,a.panel_effect_down)
end
S[5873]=function(a,b,c)
a:loadRes(b)
if(a.effect_foot)then
a.effect_foot:removeFromParentAndCleanup(true)
a.effect_foot=nil
end
a.effect_foot=g.uiEffectUtil:playArmature(b,c,ccp(1136/2,640/2),0,a.panel_effect_down)
end
S[5874]=function(a,b,c)
super.ctor(a,b)
a._proxy=LegionCrossFreightProxy:ins()
a._dataClass=g.mainData.legionCrossFreightData
a._tempWidgetTable={}
a.cart_id=c.cart_id
a._carriageIndex=c.carriageIndex
a._listData=c.listData
a:dataReady()
end
S[5875]=function(a,b,c)
super.setData(a,b,c)
a:createIcon(b.reward,b.isShowName)
a._text:setVisible(false)
if b.max then
if b.type~=1 and c~=b.max then
a._text:setVisible(true)
end
end
end
S[5876]=function(a,b,c)
if not a.counsellor[c]then
a.counsellor[c]=CounsellorInfo:new()
a.counsellor[c].position=c
end
if b then
a.counsellor[c]:addCounsellor(b)
else
a.counsellor[c]:removeCounsellor()
end
end
S[5877]=function(a,b,c)
local d
if b==LEADER then
d=a._listViewLeaderReward:getCellByCellTypeFromPool("RewardCell_")
else
d=a._listViewPassengerRewardTab[c]:getCellByCellTypeFromPool("RewardCell_")
end
if d~=nil then
return d
end
d=RewardCell:new(CELL_SIZE_REWARD)
d:setCellType("RewardCell_"..b)
return d
end
S[5878]=function(a,b,c,d,e)
for f=1,#b do
local g=b[f]
g:setOpacity(0)
end
local h=19/60
local i=1
Logger.showInfo("items-kkk-%s",b)
a:_moveRewardMotion(e,h,i,b,c)
end
S[5879]=function(a,b,c,d,e,f,g,h)for i,j in ipairs(a.datas[tostring(d)].active_two_data)do if j.disId==e then j.buyNum=j.buyNum+f end end if h then h(f,g)end end
S[5880]=function(a)
a.imageAct=ImageView:create()
a.imageAct:setAnchorPoint(CCPoint(1,1))
a.imageAct:setPosition(ccp(80,80))
a:addChild(a.imageAct)
local b=g.resPathConst.PublicSourceIcon.."public_tm_itemIcon"..".png"
a.imageAct:loadTexture(b)
end
S[5881]=function(a)
a.panel=g.baseJsonUI:new("UI_Contest_scoreReport")
a:addWidget(a.panel)
a.ListView_show=a.panel:getUIByName("ListView_show")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_show,ContestReportCell,160,1,1,466,10)
end
S[5882]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_onHook")
a:initWidgetVariables(a.panel)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setOutSideClose(true)
a:initPanel()
end
S[5883]=function(a)
a.redPoints={}
local b=a.redPoints
b.playerTitle=AdRpNode:new()
b.playerTitle:setChangeCallback(
function(b)
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_PLAYERTITLE,isShow=a.redPoints.playerTitle:getState()})
end
)
end
S[5884]=function(a)if a.rebornItem then a.rebornItem:removeIcons()a.rebornItem:setVisible(false)end if a.refineryItem then a.refineryItem:removeIcons()a.refineryItem:setVisible(false)end if a.composeItem then a.composeItem:removeIcons()a.composeItem:setVisible(false)end end
S[5885]=function(a)
if g.mainData.nationalWarData.national_end then
g.alertSuspend:showAlert(lang("translate_2731"))
return
end
if not g.mainData.nationalWarData:nationalWarIsOpen()then
g.alertSuspend:showAlert(lang("translate_2732"))
return
end
g.moduleManager.open(g.sceneNameConst.nationalWarMapScene,nil,true)
end
S[5886]=function(a)
local b=CCArray:create()
b:addObject(CCDelayTime:create(154/FrameRate))
local c=function()
a:setOutSideClose(true,true)
FormationTipUtil:showFcTip()
end
b:addObject(CCCallFunc:create(c))
a:runAction(CCSequence:create(b))
end
S[5887]=function(a)
local b=a._check_box:getSelectedState()
local c=a._callback(not b,a._item,a._index)
if not b then
if c then
a._check_box:setSelectedState(true)
else
a._check_box:setSelectedState(false)
end
else
a._check_box:setSelectedState(false)
end
end
S[5888]=function(a)
local b=a.rateSegment
if not b then
return a.remainTime
end
local c=g.timeManager:getServerTime()
local d=b.MarchRateEndTime or(c+a.remainTime)
local e=math.max(0,d-c)
return math.min(a.remainTime,e)
end
S[5889]=function(a)
local b=g.mainData.collectionData:getInfo().todayLikeNum
local c=g.mainData.collectionData:getCollectionConfigStaticData()[1]
local d=c.like_timeslimit
if b>=d then
g.alertSuspend:showAlert(lang("translate_2895"))
return
end
a.proxy:csLike(a.uid)
end
S[5890]=function(a)local b={}b.Button_reduce500=function()a:onButtonReduce(10)end b.Button_add500=function()a:onButtonAdd(10)end b.Button_reduce=function()a:onButtonReduce(1)end b.Button_add=function()a:onButtonAdd(1)end return b end
S[5891]=function(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_type_1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_type_2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_type_3"]=g.soundConst.SOUND_UI_NORMAL_CLICK
for c=1,9 do
b["Image_attack1_frame_"..c]=58
end
return b
end
S[5892]=function(a)
local b={}
b["Button_check"]=function()a:checkHandler()end
b["Button_impeachment"]=function()a:impeachmentHandler()end
b["Button_quit"]=function()a:quitHandler()end
b["Button_remove"]=function()a:removeHandler()end
return b
end
S[5893]=function(a)
local b={}
b["Button_enter"]=function()a:_confirmHandler()end
b["Button_cancel"]=function()a:_cancelHandler()end
b["Image_attr_down1"]=function()a:_selectedHandler_1()end
b["Image_attr_down2"]=function()a:_selectedHandler_2()end
return b
end
S[5894]=function(a)
local b={}
b["Button_exit"]=function()a:close()end
b["Button_attr"]=function()g.moduleManager.open(g.panelNameConst.ployDetailAttrPanel)end
b["Button_fragment_bag"]=function()g.moduleManager.open(g.panelNameConst.bagPloyPanel)end
return b
end
S[5895]=function(a)
local b={}
b["Button_exit"]=function()a:close()end
b["Button_huoqu"]=function()a:onButtonHuoqu()end
b["Button_qiehuan"]=function()a:onButtonQiehuan()end
b["Button_tujian"]=function()a:onButtonTujian()end
return b
end
S[5896]=function(a)
local b={}
b["Button_exit"]=function()a:close()end
b["Button_refinery"]=function()a:refinery()end
b["Button_addLimit"]=function()a:openGrid()end
b["Button_sell"]=function()a:refinery()end
return b
end
S[5897]=function(a)
local b={}
b["Button_rename"]=function()a:renameHandler()end
b["Button_clanIcon"]=function()a:clanIconHandler()end
b["Button_password"]=function()a:passwordHandler()end
b["Button_clanqq"]=function()a:qqHandler()end
return b
end
S[5898]=function(a)
local b={}
b["Button_starSoul"]=function()a:onButtonStarSoul()end
b["Button_herobreach"]=function()a:onButtonHerobreach()end
b["Button_awake"]=function()a:onButtonAwake()end
b["Button_pill"]=function()a:onButtonPill()end
return b
end
S[5899]=function(a)
local b={}
b["Image_iconBg"]=function()
if g.mainData.userdata.server_id==a.data.server_id and g.mainData.userdata.pid==a.data.pid then
return
end
g.moduleManager.open(g.panelNameConst.superMapRanklistInfoPanel,a.data)
end
return b
end
S[5900]=function(a,b)
a._list_index=b
if a._list_index>a._list_max_num then
a._list_index=1
elseif a._list_index<1 then
a._list_index=a._list_max_num
end
a.arm=a._list_data[a._list_index]
a.arm_type=a.arm["type"]
a:updateArm()
end
S[5901]=function(a,b)
a.data=b
a.item=b.item
a.beginAccTime=b.beginAccTime
a.clanConfig=g.databaseManager.clanContendReader:getRowById(1)
a.maxAccTime=a.clanConfig.onHook_upperLimit
a.minAccTime=a.clanConfig.onHook_lowerLimit
a:initCell()
a:updateCell()
end
S[5902]=function(a,b)
a.item=b.item
a.itemData=a.item:getItemData()
a.userData=g.mainData.superMapBrawlMapData.userData
a.guildsData=g.mainData.superMapBrawlMapData.guildsData
a.cityDbReader=a.itemData:getCityDb()
a:initCell()
a:updateCell()
end
S[5903]=function(a,b)
a.item=b.item
a.itemData=a.item:getItemData()
a.userData=g.mainData.superMapMapData.userData
a.guildsData=g.mainData.superMapMapData.guildsData
a.cityDbReader=a.itemData:getCityDb()
a:initCell()
a:updateCell()
end
S[5904]=function(a,b)
a.item=b.item
a.itemData=a.item:getItemData()
a.userData=g.mainData.superMapScuffleMapData.userData
a.guildsData=g.mainData.superMapScuffleMapData.guildsData
a.cityDbReader=a.itemData:getCityDb()
a:initCell()
a:updateCell()
end
S[5905]=function(a,b)
super.ctor(a,b)
a._proxy=LegionCrossFreightProxy:ins()
a._dataClass=g.mainData.legionCrossFreightData
a._dbReader=a._dataClass._robGrainRechargeReader:getRowById(1)
a:initLayout()
a:setOutSideClose(true)
a:initData()
a:addNoter()
end
S[5906]=function(a,b)
for c,d in ipairs(b)do
if(d["priceType1"]==g.priceTypeConst.GOLD and d["price1"]>0)then
return true
end
if(d["priceType2"]==g.priceTypeConst.GOLD and d["price2"]>0)then
return true
end
end
return false
end
S[5907]=function(a,b)if a._resourcesUI==nil then a._resourcesUI=ResourcesUI:new()a:addChild(a._resourcesUI)end if b~=PAGE_ADVANCE then a._resourcesUI:regInfo(resourcesUIMap[b])else if a._resourcesUI then a._resourcesUI:dispose()a._resourcesUI=nil end end end
S[5908]=function(a,b)
local c=g.mainData.heroFormationData:getSpiritInfo(b)
for d=1,6 do
local e=c:getItem(d)
if(e)then
local f=SpiritProxy:ins():checkCanOperate(e)
if(f==true)then
return true
end
end
end
return false
end
S[5909]=function(a,b)
local c=g.mainData.herosData
for d,e in pairs(b.partner)do
c:getHeroInfo(d):addExp(e)
end
g.alertSuspend:showAlert(lang("translate_1046"))
AudioEngine.playEffectByID(g.soundConst.SOUND_BUY_SUCCESS)
sendNotification(g.noteConst.FORMATION_HERO_HEROENCOURAGE_QUICK_LVUP)
end
S[5910]=function(a,b)
local c=g.mainData.herosData:getMajorHeroInfo()
local d=g.userHeadManager:getUserHead(g.pid,nil,99,99,g.mainData.userdata.utid,NOTE_USERHEAD,c:getQuality(),g.mainData.userdata.dress_id)
a:addHead(d)
end
S[5911]=function(a,b)
local c={}
if b.link_target_id then
for d,e in ipairs(b.link_target_id)do
local f=LinkDto:new({linkType=g.linkGuideConst.LINK_TYPE1,id=e})
table.insert(c,f)
end
end
a:sortCopy(c)
return c
end
S[5912]=function(a,b,c)
super.ctor(a,b,c)
a.heroInfo=c[1]
a.gift=c[2]
a.cb=c[4]or c[3]
a.proxy=HeroProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
S[5913]=function(a,b,c)
super.setData(a,b)
a.index=c
a.pageLab:setText(tostring(c))
a.panel:addTouchEventListener(
function(b,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
a:cellSelectedBySelf()
end
end
)
end
S[5914]=function(a,b,c)
super.setData(a,b,c)
a.index=b.index
a.record=g.databaseManager.ploySlotReader:getRowById(a.index)
a.selectId=b.selectId
a.imgSelect:setVisible(a.selectId==a.index)
a:updateSlot()
end
S[5915]=function(a,b,c)
super.setData(a,b,c)
a.index=c
a.nameLab:setText(b.sData.name)
if b.sData.icon then
a:createIcon(b.sData.icon[1])
end
a:dealRewards(b)
a:dataChange()
end
S[5916]=function(a,b,c)
local d=nil
if c==true then
d=false
elseif c==false then
d=true
end
g.network:sendMsg(a:rebornHeroMethodName(),function(d,e)a:onRebornHeroInterFace(d,e,b,c)end,{b,d})
end
S[5917]=function(a,b,c,d)a._pageDto=b a._motionEndCb=d a:_initLihui()for e=1,MAX_STAR_NUM do local f=a[string.format("_rewardLbl%d",e)]f:setText""end a:_setFixContent()if a._motionEndCb then a._motionEndCb()end end
S[5918]=function(a)
a._btn_check:setTouchEnabled(false)
a._btn_check:setVisible(false)
a._btn_remove:setTouchEnabled(false)
a._btn_remove:setVisible(false)
a._btn_impeach:setTouchEnabled(false)
a._btn_impeach:setVisible(false)
a._btn_quit:setTouchEnabled(false)
a._btn_quit:setVisible(false)
end
S[5919]=function(a)
a._callback=nil
a._proxy=nil
a._data=nil
if a.icon then
a.icon:removeFromParentAndCleanup(true)
end
a.icon=nil
if a._img_jiban then
a._img_jiban:removeFromParentAndCleanup(true)
end
a._img_jiban=nil
a._icon_type=nil
super.dispose(a)
end
S[5920]=function(a)
a._headPanel:setScaleX(1)
a._headPanel:setScaleY(1)
local b=CCScaleBy:create(1.5,1.03,1.03)
local c=b:reverse()
a._headPanel:stopAllActions()
a._headPanel:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(b,c)))
end
S[5921]=function(a)
a._headPanel:setScaleX(1.05)
a._headPanel:setScaleY(1.05)
local b=CCScaleBy:create(1.5,1.06,1.06)
local c=b:reverse()
a._headPanel:stopAllActions()
a._headPanel:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(b,c)))
end
S[5922]=function(a)
a._proxy:funcTip("当前页 "..a._curPage)
if a._curPage<1 then
a._dataClass:dataTip("未初始化页签index")
return
end
local b=a._dataClass:getRankConfigDataByType(a._curPage)
a._proxy:funcTip("排行榜配置数据 "..a._curPage,b)
a._listView:resetData(b)
end
S[5923]=function(a)
a.armature=LihuiSprite:new()
a.armature:addFazhen()
a.armature.fazhen:setPosition(ccp(0,29))
a.armature:setId(a.heroInfo:getLihuiId())
a.armature:setPositionY(-20)
a._astrolabeListItemAdapter:insertFixedCell(a.armature)
end
S[5924]=function(a)
a.menuTab={}
local b=a.proxy:getTopList()
for c,d in ipairs(a.proxy:getTopList())do
local e=1085-(90*(c-1))
local f=500
a:addTopBtn(d,ccp(e,f))
end
end
S[5925]=function(a)
g.mainData.legionCrossServerData:bindSetter("_guild_build_change",a.updateBuildNum,a)
g.mainData.legionCrossServerData:bindSetter("_guild_name",a.updateGuildName,a)
g.mainData.legionCrossServerData:bindSetter("_guild_qq_change",a.updateGuildQQ,a)
g.mainData.legionCrossServerData:bindSetter("_guild_icon_change",a.updateGuildIcon,a)
end
S[5926]=function(a)
if a._cellPool and#a._cellPool>0 then
local b=a._cellPool[#a._cellPool]
table.remove(a._cellPool,#a._cellPool)
b:setVisible(true)
return b
end
local c=ResourcesCell:new()
a._container:addChild(c)
return c
end
S[5927]=function(a)
if a.is_darkGoldMax then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["before_darkGold"],a)
a:resetDataByTid(a.dbItem["before_darkGold"])
a.to_darkGold_tid=nil
end
a:setDarkGoldRankAndLevel(0,0)
a:_init()
a:_calculateAttr()
end
S[5928]=function(a)
if a.is_goldMax then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["before_gold"],a)
a:resetDataByTid(a.dbItem["before_gold"])
a.to_gold_tid=nil
end
a:setGoldRankAndLevel(0,0)
a:_init()
a:_calculateAttr()
end
S[5929]=function(a)
if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_ACT_MONSTER_NIAN)then
local b=require("game.modules.actMonsterNian.ActMonsterNianProxy"):ins()
b:checkDataAvialable(
function(...)
g.moduleManager.open(g.sceneNameConst.actMonsterNianScene,nil,true)
end
)
else
g.alertSuspend:showAlert(lang("translate_2065"))
end
end
S[5930]=function(a)
if(a:isPartnerFull()==false)then
for b,c in pairs(g.mainData.herosData.heroInfoMap)do
if(a.unionMap[c["record"]["prototype"]]==nil)then
return true
end
end
end
if(FormationUtil:isCanOpenUnion())then
return true
end
return false
end
S[5931]=function(a)
if(#a.msg_list>0)then
local b=a.msg_list[1]
table.remove(a.msg_list,1)
return b
end
if(#a.msg_list_history>0)then
local c=a.msg_list_history[1]
table.remove(a.msg_list_history,1)
return c
end
end
S[5932]=function(a)
local b=a._input_old:getText()
local c=a._input_new:getText()
local d=a._input_again:getText()
if b and c and d then
local e=function()
a:close()
end
a._proxy:sendResetPassword(b,c,d,e)
end
end
S[5933]=function(a)
local b=g.mainData.ployData.ployItemMap[g.mainData.ployData.slots[a.index]]
a.imageSlot1:loadTexture(ColorMap[b.dbItem.quality])
a.imageSlot:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,b.dbItem.slot_pic))
end
S[5934]=function(a)
local b=g.timeUtil:getSecondByString(g.openServerTime)
local c=g.timeUtil:getToday0AmTimeStamp(b)
local d=g.databaseManager.currentConfigReader:activityOpenOnlineTime()
local e=24*60*60*d+c+g.config.startSecondPerDay
return e>g.timeManager:getServerTime()
end
S[5935]=function(a,b)
a.armature=LihuiSprite:new()
a.armature:addFazhen()
a.armature.fazhen:setPosition(ccp(0,29))
a.armature:setId(a.record["lh_id"])
a.armature:setScale(0.7)
a.panel_hero:addChild(a.armature)
end
S[5936]=function(a,b)
if b==true then
g.util:shader(a._Btn_rec,0,true)
else
g.util:shader(a._Btn_rec,1,true)
end
if a.data.type~=3 then
a._Btn_rec:setTouchEnabled(b)
else
a._Btn_rec:setTouchEnabled(true)
end
end
S[5937]=function(a,b)
if type(b)~="table"then b={}end
a.ploys=toarray(b.ploys)or{}
a.slots=toarray(b.slot)or{}
a:initPloy(a.ploys,a.slots)
a:setCalculateFlag()
a:checkRedPoint(true)
end
S[5938]=function(a,b)local c,d=a.proxy:getCanTouchLevelUp(b)if d=="level_limit"then g.alertSuspend:showAlert(lang"pet_5")elseif d=="no_item"then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a.itemList[1]})end return c end
S[5939]=function(a,b)local c,d=a.proxy:isHeroCanLevelUp(b)if d=="level_limit"then g.alertSuspend:showAlert(lang"hero_levelUp_limit_level")elseif d=="item_limit"then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a.itemList[1]})end return c end
S[5940]=function(a,b)
local c=a.arm["star_level"]+1
local d=a.arm["dbItem"]["star_cost"][c]
if(d and d[b])then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=d[b]})
end
end
S[5941]=function(a,b)local c=a:getSlot(b)local d=FormationUtil:isHaveBetterSpirit(a.currentPosition,b)local e=g.mainData.heroFormationData:getSpiritInfo(a.currentPosition)local f=e:getItem(b)d=d or FormationUtil:isSpiritCanProgress(f)c:showUiPoint(d)end
S[5942]=function(a,b)
local c=b
for d,e in ipairs(pos_list)do
local f=c[e]
local g="solt"..e
local h=a[g]
if(f)then
local i=a._getHeroInfoFunc(f)
h:addItem(i)
else
h:removeItem()
end
end
end
S[5943]=function(a,b)
local c=b
local d=0
for e,f in ipairs(attack_sep_list)do
local g=a._layout:getUIByName("Label_shunxu"..f)
if(c[f])then
d=d+1
g:setText(attack_sep_str[d])
else
g:setText(" ")
end
end
end
S[5944]=function(a,b)local c={}local d=0 for e,f in pairs(b)do d=d+1 local g=math.ceil(d/2)if not c[g]then c[g]={}end c[g][e]=f end return c end
S[5945]=function(a,b,c)
super.ctor(a,b)
c=c or{}
a.use_type=c["use_type"]or TYPE_FORMATION
a.protection_id=c["id"]
a.sure_back=c["sure_back"]
a.index=c["index"]or 1
a:initPanel()
a:addNoter()
end
S[5946]=function(a,b,c)super.ctor(a,b,c)a._proxy=ArmProxy:ins()a._proxy.baoWuMatrialMap={}a._proxy.baoWuMatrialIndex={}a._lst_send_success=true a._bag_is_update=true a._cur_click_tag=0 a:initLayout()a:addNoter()end
S[5947]=function(a,b,c)
super.setData(a,b,c)
local d=c%5
if d==0 then d=5 end
if d==a._lastType then return end
a._lastType=d
a._roadBgImg:loadTexture(string.format("%scopyRoad/road_bg%d.jpg",g.resPathConst.GameImage,d))
end
S[5948]=function(a,b,c)
local d=a:getHasPrice(b)
local e,f=0
for g=b.buyNum,b.buyNum+c-1 do
e=e+b:getCurrentIncreaseGold(b.dbShopItem.increase_array,g)+b.basePrice
end
f=e>d
return e,f
end
S[5949]=function(a)
a.armBg=BaseItemBigIcon:new()
a.armBg:setTemplateId(a.arm["dbItem"]["id"])
a.panel_arm:addChild(a.armBg,1)
a.armBg:setPosition(ccp(0,170))
a.armBg:setScale(1.1)
a.armBg:playFloat()
end
S[5950]=function(a)a.isProWash=false a.proWashItems:setVisible(false)a.image_attr1:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_heroxilian_attr1"))a.image_attr2:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_heroxilian_attr2"))a.select_attr_index=1 a:updateAttrItem()end
S[5951]=function(a)a.isProWash=true a.proWashItems:setVisible(true)a.image_attr1:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_heroxilian_attr3"))a.image_attr2:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_heroxilian_attr4"))a.select_attr_index=3 a:updateAttrItem()end
S[5952]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fight_main_cell1")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.sx,a.sy=a:getPosition()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[5953]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fight_main_cell4")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.sx,a.sy=a:getPosition()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[5954]=function(a)a:clearItem()if a.rebornItem==nil then a.rebornItem=RebornItemPanel:new()a.layer:addChild(a.rebornItem)a.rebornItem.shakeScreen=function()a:shakeScreen()end end a.rebornItem:setVisible(true)a.rebornItem:init_index(a.currentSelectedButton)end
S[5955]=function(a)
if a._img_head and not tolua.isnull(a._img_head)then
a._img_head:removeFromParentAndCleanup(true)
a._img_head=nil
end
if a._head_frame and not tolua.isnull(a._head_frame)then
a._head_frame:dispose()
a._head_frame:removeFromParentAndCleanup(true)
end
a._head_frame=nil
end
S[5956]=function(a)
if a._tDBData then
return a._tDBData
end
a._tDBData={}
local b=a:getDbReader()
local c=b:getAllIds()
for d,e in ipairs(c)do
a._tDBData[#a._tDBData+1]=b:getRowById(e)
end
return a._tDBData
end
S[5957]=function(a)
if a.effectSpriteUp then
a.effectSpriteUp:dispose()
a.effectSpriteUp=nil
end
if a.effectSpriteDown then
a.effectSpriteDown:dispose()
a.effectSpriteDown=nil
end
if a.spine_other then
a.spine_other:dispose()
a.spine_other=nil
end
a.info=nil
super.dispose(a)
end
S[5958]=function(a)if a.panel and not a.panel:isVisible()then return end for b,c in pairs(a.itemIcon)do local d=g.mainData.bagData:getNumByTempId(b)c:updateNums(d)local e=a.itemPlus[b]e:setVisible(d<=0)end end
S[5959]=function(a)
local b=PAGE_INDEX[a._curIndex or 1]
for c,d in ipairs(PAGE_INDEX)do
local e=a._curIndex==c
for f,g in pairs(d)do
a[PANEL_NODE[g]]:setVisible(e)
a[IMAGE_NODE[g]]:setVisible(e)
end
end
end
S[5960]=function(a)local b=a._item.dbItem.quality a._label_hunli:setText(a._curSoulPow)a._label_curLevel:setText(a._curLevel)if a._isMax then a._imagerPoint:setVisible(false)a._label_nextLevel:setVisible(false)else a._label_nextLevel:setText(a._nextGiftData.id)end end
S[5961]=function(a)
local b=a.initData
local c=g.databaseManager.godArmBookReader:getRowById(b.id)
a.costLab:setText(c.reset_cost[1][3])
local d=GodArmBookUtil.getAllStarRes(b.id,b.star)
a.resList=d
a._listViewAdapter:resetData(d)
end
S[5962]=function(a)
local b=a.proxy:getGotRewards()
for c,d in ipairs(a.datas)do
if d then
d.isGet=b[tostring(d.recharge)]
d.fn=function()a:resetListData()end
end
end
a:sortByGet(a.datas)
return a.datas
end
S[5963]=function(a)
local b=function(a)
g.rewardManager:addRewardsByFixTb(a,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a)
end
if a.lastReward and a.lastReward[1]then
a.proxy:recvReward(b)
else
g.alertSuspend:showAlert(lang("translate_4509"))
end
end
S[5964]=function(a)local b={}b.Button_fight=function()if a._fightCb then a._fightCb()end end b.Button_sweep1=function()g.moduleManager.open(g.panelNameConst.formationPanel)end b.Button_sweep=function()if a._sweepCb then a._sweepCb()end end return b end
S[5965]=function(a)
local b={}
for c,d in ipairs(a.dbItem["greatSeal_skill"])do
local e,f=d[1],d[2]
local g=1
table.insert(b,{type=2,gift_id=f,require_level=e,skill_level=g})
end
return b
end
S[5966]=function(a)
local b={}
for c,d in pairs(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_PET))do
if(not d.dbItem.befor_id)and(not d:isUpGold())then
table.insert(b,d)
end
end
a:sortPetItemLower(b)
return b
end
S[5967]=function(a,b)
b:stopAllActions()
local c=ccp(b:getPositionX(),b:getPositionY())
local d=ccp(568,320)
d=b:getParent():convertToNodeSpace(d)
b:setPosition(d)
g.uiEffectUtil:playMoveTo(b,1,18,c)
end
S[5968]=function(a,b)
b=a._dataClass.ready_treasure_cart["reward_refresh_id"]
local c=a._dataClass._configDbReader:getRowById(1)["random_baseReward"]
local d=a._dataClass._configDbReader:getRowById(1)["random_reward"..b]
local e=a:mergeTable(c,d)
a._listView:resetData(e)
end
S[5969]=function(a,b)
if not b or b<=0 then return end
if a._star then
a._star:removeFromParentAndCleanup(true)
end
a._star=PetAdvanceStarView:new()
a._star:regUI(a.panelStar,a.panelStar:getSize().width,2)
a._star:setStarNum(b)
end
S[5970]=function(a,b)if not g.mainData.copyData:checkCopyHasOpen(b)then return 0,0 end if copyProxy:getCopyStarNum(b)<3 then return 0,0 end local c=g.mainData.copyData:getCopyCanDefeatNum(b)local d=g.mainData.copyData:getCopyMaxNum(b)return c,d end
S[5971]=function(a,b)
if(a["arrange_piority"]>b["arrange_piority"])then
return true
elseif(a["arrange_piority"]<b["arrange_piority"])then
return false
elseif(a["id"]>b["id"])then
return true
elseif(a["id"]<b["id"])then
return false
end
return false
end
S[5972]=function(a,b)
local c=ImageView:create()
c:loadTexture(g.resPathConst.PublicSource.."icon/public_icon_redPoint.png")
local d=b:getSize()
local e=ccp(d.width*.5-12,d.height*.5-12)
c:setPosition(e)
b:addChild(c)
return c
end
S[5973]=function(a,b)
local c=ImageView:create()
c:loadTexture(g.resPathConst.PublicSource.."icon/public_icon_redPoint.png")
local d=b:getSize()
local e=ccp(d.width*.5-12,d.height*.5-20)
c:setPosition(e)
b:addChild(c)
return c
end
S[5974]=function(a,b)
local c=a.adapterInsMap[b]
if(c==nil)then
local d=adapterMap[b]
c=d:new()
a.adapterInsMap[b]=c
c.ployPanel=a
c:setItem(a.item)
else
c:update(a.item)
end
return c
end
S[5975]=function(a,b)
local c=a.userData.userSelfInfo.BaseUserInfo.GuildId
for d,e in ipairs(a.attQuene)do
local f=e.user
if f then
if c~=f.BaseUserInfo.GuildId and f.BaseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK then
return false
end
end
end
return true
end
S[5976]=function(a,b)
local c=a.userData.userSelfInfo.BaseUserInfo.GuildId
for d,e in ipairs(a.attQuene)do
local f=e.user
if f then
if c~=f.BaseUserInfo.GuildId and f.BaseUserWarInfo.State==g.superMapCopyConst.EGuildWarUserState.GWUS_DEF_ATK then
return false
end
end
end
return true
end
S[5977]=function(a,b)
local c={}
for d,e in pairs(b)do
local f={}
f.buildtID=d
f.num=e
table.insert(c,f)
end
table.sort(c,function(a,b)
return a.buildtID>b.buildtID
end)
return c
end
S[5978]=function(a,b,c)
super.ctor(a)
a._curIndex=1
a.data=c.data
a.uid=c.friendData.uid
a.name=c.friendData.uname
a.proxy=CollectionProxy:ins()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
S[5979]=function(a,b,c)
local d,e
if b==1 then
e=ArenaCsFirstPlayerItem
d=1
else
e=ArenaCsPlayerItem
d=2
end
local f=a.playerLVA:getCellByCellTypeFromPool("ArenaCsFirstPlayerItem_"..d)
if f~=nil then
return f
end
f=e:new()
f:setCellType("ArenaCsPlayerItem_"..d)
return f
end
S[5980]=function(a,b,c)
local d=a.userData.userSelfInfo.BaseUserInfo.GuildId
for e,f in ipairs(c)do
local h=f.user
if h then
if d~=h.BaseUserInfo.GuildId and h.BaseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK then
return false
end
end
end
return true
end
S[5981]=function(a,b,c)
local d=nil
if c==true then
d=g.mainData.herosData:getMajorHeroInfo()
end
for e,f in pairs(a.position)do
local h=a:getHeroInfo(e)
if(h)then
if h~=d then
h:addExp(b)
end
end
end
end
S[5982]=function(a,b,c,d,e)
local f=g.mainData.greatSealData:getGreatSealByPos(d)
local h=g.mainData.greatSealData:getGreatSealByPos(e)
f.formationPos=e
if h then
h.formationPos=d
end
sendNotification(g.noteConst.NOTE_ADD_GREATSEAL_OK,{item})
FormationTipUtil:showFcTip()
end
S[5983]=function(a,b,c,d,e,f)
local h=HeadIcon:new()
local i={
utid=c,
size=b,
quality=d or g.itemQualityConst.ITEN_QUALITY_WHITE,
fashionId=e,
frameId=f,
}
h:setData(i)
h.playerTitle:setVisible(false)
return h
end
S[5984]=function(a)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_BUILD_LIST_CHANGE,function(b)a:onPushBuildListChange(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_DOBATTLE_BEGIN,function(b)a:onPushDoBattleBegin(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_DOBATTLE_END,function(b)a:onPushDoBattleEnd(b)end)
end
S[5985]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,BagArmCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
a._listViewAdapter2=ListViewWithBaseCellAdapter:new()
a._listViewAdapter2:regUI(a.listview2,BagFragmentCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
end
S[5986]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,BagAwakeCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
a._listViewAdapter2=ListViewWithBaseCellAdapter:new()
a._listViewAdapter2:regUI(a.listview2,BagAwakeFragmentCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
end
S[5987]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,BagGodCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
a._listViewAdapter2=ListViewWithBaseCellAdapter:new()
a._listViewAdapter2:regUI(a.listview2,BagGodFragmentCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
end
S[5988]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,BagPetCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
a._listViewAdapter2=ListViewWithBaseCellAdapter:new()
a._listViewAdapter2:regUI(a.listview2,BagPetFragmentCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
end
S[5989]=function(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listview,BagSoulCell,133,5,BagConsts.ROW_HAS_NUM,460,8)a._listViewAdapter2=ListViewWithBaseCellAdapter:new()a._listViewAdapter2:regUI(a.listview2,BagSoulFragmentCell,133,5,BagConsts.ROW_HAS_NUM,460,8)end
S[5990]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,BagSoulStoneCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
a._listViewAdapter2=ListViewWithBaseCellAdapter:new()
a._listViewAdapter2:regUI(a.listview2,BagSoulStoneFragmentCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
end
S[5991]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,BagTreasureCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
a._listViewAdapter2=ListViewWithBaseCellAdapter:new()
a._listViewAdapter2:regUI(a.listview2,BagTreasureFragmentCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
end
S[5992]=function(a)
a._pageNavigator=PageNavigator:new()
a._pageNavigator:regUI(nil,nil,nil,nil,g.soundConst.SOUND_CHANGE_PAGE_BTN)
a._listViewAdapter=ListViewWithPageNavigatorAdapter:new()
a._listViewAdapter:regInfo(a._list_view,a._pageNavigator,1,CollectionContentSix,900)
a._listViewAdapter:setTouchMovedEnabled(true)
end
S[5993]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fight_main_cell6")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_des:setVisible(false)
a:setBlackBg(false)
end
S[5994]=function(a)a:clearTimer()if a._pauseSweep or a._isComplete then return end if a.setVisible then a:setVisible(true)end if a._needAddNum==nil then a._needAddNum=0 end if a._needAddNum>0 then a:reSweep()else if a.sweepEnd then a:sweepEnd()end end end
S[5995]=function(a)
a:removeNoter()
a._data=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a:removeLihui()
if a._panel and a._panel:getParent()then
a._panel:removeFromParentAndCleanup(true)
end
a._panel=nil
super.dispose(a)
end
S[5996]=function(a)super.ctor(a)a.txQuality={}a.fragmentTyps={}a.fragmentTyps[g.itemConsts.ITEM_TYPE_HEROFRAGMENT]=true a.fragmentTyps[g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT]=true a.fragmentTyps[g.itemConsts.ITEM_TYPE_FRAGMENT]=true a.fragmentTyps[g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT]=true end
S[5997]=function(a)
if a._curGrade==a._proxy:getCurGrade()then return end
a._curGrade=a._proxy:getCurGrade()
local b=a._proxy:getGradeDataByID(a._curGrade)["rank_name"]
a.Label_rank_name:setText(b)
a._proxy:getPromotionInfo(function()a:freshHeroItem()end)
end
S[5998]=function(a)
if a._lb_add_att then
local b=1
local c=CCFadeIn:create(b)
local d=CCFadeOut:create(b)
local e=CCArray:create()
e:addObject(c)
e:addObject(d)
a._lb_add_att:runAction(CCRepeatForever:create(CCSequence:create(e)))
end
end
S[5999]=function(a)
if a.actDbData then return a.actDbData end
a.actDbData={}
local b=g.databaseManager.activityBackActivityReader:getAllIds()
for c,d in ipairs(b)do
local e=g.databaseManager.activityBackActivityReader:getRowById(d)
table.insert(a.actDbData,e)
end
return a.actDbData
end
S[6000]=function(a)
if a.allTab then return a.allTab end
a.allTab={}
local b=g.databaseManager.fashionBrightBookTabReader:getAllIds()
for c,d in ipairs(b)do
local e=g.databaseManager.fashionBrightBookTabReader:getRowById(d)
table.insert(a.allTab,e)
end
return a.allTab
end
