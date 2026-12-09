local S=require("packs.init").S;S[2]=S[2]or function(a)end S[2251]=function(a)if a.mainLVA then a.mainLVA:dispose()end
super.clear(a)end S[2252]=function(a)if a.panel then a.panel:removeFromParentAndCleanup(true)a.panel=nil end end S[2253]
=function(a)if a.redPoints then return a.redPoints.playerTitle:getState()else return false end end S[2254]=function(a)if
a.rewardLVA then a.rewardLVA:dispose()end super.clear(a)end S[2255]=function(a)if a.showLVA then a.showLVA:dispose()end
super.clear(a)end S[2256]=function(a)if a.soundId then AudioEngine.stopEffect(a.soundId)a.soundId=nil end end S[2257]=
function(a)if a.starPreviewLVA then a.starPreviewLVA:dispose()end super.clear(a)end S[2258]=function(a)if a.userHead
then a.userHead:removeFromParentAndCleanup(true)a.userHead=nil end end S[2259]=function(a)if a.userImage then a.
userImage:removeFromParentAndCleanup(true)a.userImage=nil end end S[2260]=function(a)if a:isSelect()then a:compose()else
a:quickCompose()end end S[2261]=function(a)if not a.iconItem and a._data then a:initItem(a._data)end end S[2262]=
function(a)if not a:unifyWorldIsOpen()then Logger.showWarning("一统天下未开启！")return false end return false end S[2263]=
function(a)if(a._selectCellNum>a._selectCellMax)then a._selectCellNum=a._selectCellMax end end S[2264]=function(a)if(a.
attrList_buddyAddAll==nil)then a:calculateAttrBuddyAddAll()end return a.attrList_buddyAddAll end S[2265]=function(a)if(a
.attr_brochureGiftAddAll==nil)then a:calculateAttrBrochureGiftAddAll()end return a.attr_brochureGiftAddAll end S[2266]=
function(a)if(a.attr_protection_addall==nil)then a:calculateAttrProtectionAddall()end return a.attr_protection_addall
end S[2267]=function(a)if(a.buddy_attr_map==nil)then a:calculateAttrBuddyAddAll()end return a.buddy_attr_map end S[2268]
=function(a)if(a.callback)then a.callback()end super.close(a)end S[2269]=function(a)local b=a._call_back super.close(a)
if b then b()end end S[2270]=function(a)local b=a.call_back super.close(a)if b then b()end end S[2271]=function(a)local
b=a.callback super.close(a)if b then b()end end S[2272]=function(a)local b=a:getDbData()return b and b:getRowById(1)or
nil end S[2273]=function(a)local b=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_112)return b end S[
2274]=function(a)local b={}b["Button_equip"]=2 b["Button_tihuan"]=2 return b end S[2275]=function(a)local b={}b[
"Button_exit"]=4 b["Button_attr"]=2 return b end S[2276]=function(a)local b={}b["Button_in"]=62 b["Image_frame"]=58
return b end S[2277]=function(a)local b={}b["Button_loot"]=2 b["Button_go"]=2 return b end S[2278]=function(a)local b={}
b["Button_use"]=2 b["Button_back"]=2 return b end S[2279]=function(a)local b={}b["type"]=g.superMapBrawlConst.
MAP_ACT_INFO.NORMAL_TYPE return b end S[2280]=function(a)local b={}b["type"]=g.superMapConst.MAP_ACT_INFO.MARCH_TYPE
return b end S[2281]=function(a)local b={}b["type"]=g.superMapConst.MAP_ACT_INFO.NORMAL_TYPE return b end S[2282]=
function(a)local b={}b["type"]=g.superMapConst.MAP_ACT_INFO.REVIVING_TYPE return b end S[2283]=function(a)local b={}b[
"type"]=g.superMapConst.MAP_ACT_INFO.STATIONED_TYPE return b end S[2284]=function(a)local b={}b["type"]=g.
superMapCopyConst.MAP_ACT_INFO.NORMAL_TYPE return b end S[2285]=function(a)local b={}b["type"]=g.superMapFodderConst.
MAP_ACT_INFO.NORMAL_TYPE return b end S[2286]=function(a)local b={}b["type"]=g.superMapScuffleConst.MAP_ACT_INFO.
NORMAL_TYPE return b end S[2287]=function(a)return{Button_buy=g.soundConst.SOUND_UI_NORMAL_CLICK,Button_buy2=g.
soundConst.SOUND_UI_NORMAL_CLICK,}end S[2288]=function(a,b)a._guideDto=b local c=nil if b.subFlag==1 then end end S[2289
]=function(a,b)a._itemContainer=Layout:create()b:addChild(a._itemContainer)end S[2290]=function(a,b)a._selectDataList[b.
dbItem.quality][b.id]=nil end S[2291]=function(a,b)a.progress_level=b or 0 a:_calculateAttr()a:_setCalculateFlag()end S[
2292]=function(a,b)a.reinforce_level=b or 0 a:_calculateAttr()a:_setCalculateFlag()end S[2293]=function(a,b)a.star_level
=b or 0 a:_calculateAttr()a:_setCalculateFlag()end S[2294]=function(a,b)a:clearIcon()if b then b()end if true then
return end end S[2295]=function(a,b)super.ctor(a)a:initlayout()a:setData(b)end S[2296]=function(a,b)super.ctor(a)a:
parseData(b)a:regPush()end S[2297]=function(a,b)for c,d in ipairs(b)do a:spend(d)end end S[2298]=function(a,b)for c,d in
pairs(b)do a[c]=d end end S[2299]=function(a,b)if a.cbFun then a.cbFun(b)a:close()end end S[2300]=function(a,b)if b and
not tolua.isnull(b)then b:pauseSchedulerAndActions()end end S[2301]=function(a,b)if b and not tolua.isnull(b)then b:
resumeSchedulerAndActions()end end S[2302]=function(a,b)if b.ret~="ok"then return end sendNotification(g.noteConst.
NOTE_CLASSICSWAR_TEAM_DISMISS)end S[2303]=function(a,b)if b==nil then b=false end a.iconQuality:setVisible(b)end S[2304]
=function(a,b)if b==1 then return lang("translate_3633")else return lang("translate_3634")end end S[2305]=function(a,b)
if not sessionPhasesArry then sessionPhasesArry=a:getSessionPhases()end return sessionPhasesArry[b]end S[2306]=function(
a,b)if(next(b))then a.tabButtons:setBtnVisible(b)end end S[2307]=function(a,b)local c=FormationUtil:
getPositionRpStateByPos(b)a:showUiPointByIndex(b,c)end S[2308]=function(a,b)local c=b.data a:slotRemoveItem(c)a.
updateCallback()end S[2309]=function(a,b)local c=b.data a:slotRemoveItem(c)a:updateCallback()end S[2310]=function(a,b)
local c=g.databaseManager.copyReader:getCopyInfoById(b)return c.hasBox end S[2311]=function(a,b)local c=""return(c..g.
timeUtil:getDayTimeStringBySecond(b))end S[2312]=function(a,b)local function c()proxy:fightFailed(b.fightReport)end c()
end S[2313]=function(a,b)return a.battleReporteData:getTeamNumber(a._city_id,a._round,b)end S[2314]=function(a,b)return(
a.state_str..g.timeUtil:getDayTimeStringBySecond(b,true))end S[2315]=function(a,b,c)a._chapter_id=b a._copyId=c a:
refreshLayout()end S[2316]=function(a,b,c)a._chapter_id=b a._copyId=c a:updateLayout()end S[2317]=function(a,b,c)a._type
=b a._data=c a:updateView()end S[2318]=function(a,b,c)a.fightCallback=b a.fightCallbackArgs=c a:prepareFightData()end S[
2319]=function(a,b,c)a.index=c a.data=b a:updateView()end S[2320]=function(a,b,c)a.washAttr[b].attr_lock=c a:
setWashData()end S[2321]=function(a,b,c)super.ctor(a,b,c)a:_initLayout()end S[2322]=function(a,b,c)super.ctor(a,b,c)if a._closedDuringCtor then return end a:
dataReady()end S[2323]=function(a,b,c)super.ctor(a,b,c)a:initLayout()end S[2324]=function(a,b,c)super.setData(a,b,c)a:
updateLayer()end S[2325]=function(a,b,c)local d=a:getSlot(b)d:addArm(c)end S[2326]=function(a,b,c)local d=a:getSlot(b)d:
addItem(c)end S[2327]=function(a,b,c)local d=a:getStarNumByStronghId(b,c)return d<1 end S[2328]=function(a,b,c,d)_type=b
_callback=c _callbackparam=d _callback(_callbackparam)end S[2329]=function(a,b,c,d)if b=="ok"then if c then c()end end
end S[2330]=function(a,b,c,d)if b=="ok"then if d then d()end end end S[2331]=function(a,b,...)super.ctor(a,b,...)a:
_initLayout()end S[2332]=function(a,b,...)super.ctor(a,b,...)a:addActivity()end S[2333]=function(a,b,...)super.ctor(a,b,
...)a:init()end S[2334]=function(a,b,...)super.ctor(a,b,...)a:initLayout()end S[2335]=function(a)SuperMapNetwork:
removePushCallback(g.netConst.SC_CC_USER_ALLDATA)SuperMapNetwork:removePushCallback(g.netConst.
SC_CROSSGUILDWAR_BUYUGUILDGIFT)end S[2336]=function(a)a._dataClass=g.mainData.cleanBattleBossData a._bossBattleInfo=nil
super.ctor(a)end S[2337]=function(a)a._lastDataRef=nil a._lastIndex=nil a.data=nil a.index=nil end S[2338]=function(a)a.
_pageNavigator:setCurrentPage(1)a:setPriceStatus(a._pageNavigator:getCurrentPage())end S[2339]=function(a)a._proxy:
sendGetReward(a._data,function()a:completeCall()end)end S[2340]=function(a)a.armature:dispose()a._timeLblAdapter1:
dispose()super.dispose(a)end S[2341]=function(a)a.armature:setCallBack(nil)a.armature:playArmature(g.fightConst.STAND_)
end S[2342]=function(a)a.data=nil a.index=nil a._lastDataRef=nil a._lastIndex=nil end S[2343]=function(a)a.img_choose:
setVisible(true)sendNotification(g.noteConst.NOTE_GREATSEAL_ICON_SELECTED,a._data)end S[2344]=function(a)a.listview:
removeAllItems()if(a.icon_list)then a.icon_list=nil end end S[2345]=function(a)a.panel=nil a.proxy=nil a._isSelect=false
a._data=nil end S[2346]=function(a)a.proxy=ActDailyFundDrawProxy:ins()a:initLayout()super.ctor(a)end S[2347]=function(a)
a.proxy=ActQuarterProxy:ins()a:initLayout()super.ctor(a)end S[2348]=function(a)a.proxy=ActTreasureBowlProxy:ins()a:
initLayout()super.ctor(a)end S[2349]=function(a)a.proxy=ActivityCounsellorxilianActProxy:ins()a:initLayout()super.ctor(a
)end S[2350]=function(a)a.proxy=CleanBattleProxy:ins()a:initLayout()super.ctor(a)end S[2351]=function(a)a.proxy=
SuperMapEnterProxy:ins()a:initLayout()super.ctor(a)end S[2352]=function(a)a.proxy=a:getProxy()a:initLayout()super.ctor(a
)end S[2353]=function(a)a:_initLayout()a:addNoter()a:_init()a:_update()end S[2354]=function(a)a:initData()a:_initLayout(
)a:addNoter()a:setBlackBg()end S[2355]=function(a)a:initlayout()a:initList()a:regNote()a:setData()end S[2356]=function(a
)a:loadRes()a:_addNoter()a:_initLayout()a:panelReady()end S[2357]=function(a)a:loadRes()a:addNoter()a:_initLayout()a:
panelReady()end S[2358]=function(a)a:loadRes()a:addNoter()a:panelReady()a:_initLayout()end S[2359]=function(a)a:loadRes(
)a:initData()a:addNoter()a:initlayout()end S[2360]=function(a)a:loadRes()a:initPanel()a:setDataToUI()a:regNote()end S[
2361]=function(a)a:loadRes()a:regNoter()a:_initLayout()a:panelReady()end S[2362]=function(a)a:regNote()a:loadRes()a.
isBtnAvailable=true a:initLayout()end S[2363]=function(a)a:removeNode()a:updateInfo()a:updatePanel()a:updateListView()
end S[2364]=function(a)a:removeNote()a.proxy:sendSetRequest()a.panel:removeFromParentAndCleanup(true)end S[2365]=
function(a)g.moduleManager.open(g.panelNameConst.copySelectPanel,{copyKind=CopyConsts.COPY_KIND_DAILY})end S[2366]=
function(a)g.moduleManager.open(g.panelNameConst.mailPanel,{g.mailConst.MAIL_BTN_ALL})end S[2367]=function(a)g.
moduleManager.open(g.panelNameConst.ranklistPanel,{g.ranklistConst.TOP_KING})end S[2368]=function(a)regNotification(g.
shopConst.NOTE_UNIFYWORLD_CLOSE,a.close,a)super._addNoter(a)end S[2369]=function(a)removeNotification(g.netConst.
CS_LEGION_CROSS_SERVER_SEARCHGUILD,a)removeNotification(g.netConst.CS_LEGION_CROSS_SERVER_GETGUILDLIST,a)end S[2370]=
function(a)removeNotification(g.netConst.CS_LEGION_CROSS_SERVER_TRANSPRESIDENT,a)removeNotification(g.noteConst.
NOTE_LEGION_CROSS_SERVER_CLOSE_SETTING,a)end S[2371]=function(a)removeNotification(g.noteConst.ARM_ADD_ATT_VISIBLE,a)
removeNotification(g.noteConst.ARM_ADD_ATT_PLAY_ACTION,a)end S[2372]=function(a)removeNotification(g.noteConst.
ARM_ADVANCE_OK,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end S[2373]=function(a)removeNotification(g.noteConst.
ARM_REINFORCE_OK,a)removeNotification(g.noteConst.ARM_ADVANCE_OK,a)end S[2374]=function(a)removeNotification(g.noteConst
.ARM_REINFORCE_OK,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end S[2375]=function(a)removeNotification(g.
noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.AWAKE_ARM_ADVANCE_OK,a)end S[2376]=function(a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.COLOR_GOLD_GIFT_CHANGE,a)end S[2377]=S[2
]S[2378]=function(a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.HERO_LV_UP_OK,a)end
S[2379]=S[2]S[2380]=function(a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.
NOTE_REMOVE_PLOY_OK,a)end S[2381]=function(a)removeNotification(g.noteConst.GODARMBOOK_STARUP,a)removeNotification(g.
noteConst.BAG_DATA_CHANGE,a)end S[2382]=function(a)removeNotification(g.noteConst.NOTE_LEGION_BATTLE_NEW_FIGHT,a)
removeNotification(g.noteConst.NOTE_LEGION_BATTLE_FIGHT_END,a)end S[2383]=function(a)removeNotification(g.noteConst.
NOTE_LEGION_CROSS_FREIGHT_REFRESH_QUALITY,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end S[2384]=function(a)
removeNotification(g.noteConst.NOTE_PLOY_UPDATE,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end S[2385]=function(
a)removeNotification(g.noteConst.PETBOOK_STARUP,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end S[2386]=function(
a)super._addNoter(a)regNotification(g.shopConst.NOTE_SHOP_GOLD_BUY,a._refresh,a)end S[2387]=function(a)super.
closeHandler(a)a.proxy:fightForceClose()g.moduleManager.backScene()end S[2388]=function(a)super.ctor(a)a._proxy=
ActivityBusinessmanProxy:ins()a:_initLayout()end S[2389]=function(a)super.ctor(a)a._proxy=AventureProxy:ins()a:
dataReady()end S[2390]=function(a)super.ctor(a)a._proxy=ChessProxy:ins()a:_initLayout()end S[2391]=function(a)super.
ctor(a)a._proxy=ChickenCityProxy:ins()a:_initLayout()end S[2392]=function(a)super.ctor(a)a._proxy=ClassicsWarProxy:ins()
a:_initLayout()end S[2393]=function(a)super.ctor(a)a._proxy=ContestProxy:ins()a:_initLayout()end S[2394]=function(a)
super.ctor(a)a._proxy=LegionCrossProxy:ins()a:initLayout()end S[2395]=function(a)super.ctor(a)a._proxy=
LegionCrossServerProxy:ins()a:dataReady()end S[2396]=function(a)super.ctor(a)a._proxy=SaveGoldProxy:ins()a:initLayout()
end S[2397]=function(a)super.ctor(a)a._proxy=SuperMapMapProxy:ins()a:initLayout()end S[2398]=function(a)super.ctor(a)a.
_proxy=TopKingServerProxy:ins()a:initLayout()end S[2399]=function(a)super.ctor(a)a._proxy=TrialRoadProxy:ins()a:
_initLayout()end S[2400]=function(a)super.ctor(a)a._proxy=WorldChampionProxy:ins()a:_initLayout()end S[2401]=function(a)
super.ctor(a)a._proxy=WorldSoloProxy:ins()a:initLayout()end S[2402]=function(a)super.ctor(a)a.proxy=ActGrouponProxy:ins(
)a:initlayout()end S[2403]=function(a)super.ctor(a)a.proxy=ActNineYearsBattleProxy:ins()a:initCellUI()end S[2404]=
function(a)super.ctor(a)a.proxy=ActNineYearsCakeProxy:ins()a:initUI()end S[2405]=function(a)super.ctor(a)a.proxy=
ActNineYearsLuckEggProxy:ins()a:initCellUI()end S[2406]=function(a)super.ctor(a)a.proxy=ActNineYearsProxy:ins()a:
initLayout()end S[2407]=function(a)super.ctor(a)a.proxy=ActiveTaskShopProxy:ins()a:initCellUI()end S[2408]=function(a)
super.ctor(a)a.proxy=ActivityMenuProxy:ins()a:addNoter()end S[2409]=function(a)super.ctor(a)a.proxy=
ActivityRechargeProxy:ins()a:initIcon()end S[2410]=function(a)super.ctor(a)a.proxy=DecomposeProxy:ins()a:initLayout()end
S[2411]=function(a)super.ctor(a)a.proxy=FirstRideProxy:ins()a:initLayout()end S[2412]=function(a)super.ctor(a)a.proxy=
RanklistProxy:ins()a:init()end S[2413]=function(a)super.ctor(a)a.proxy=RoyalCityProxy:ins()a:initPanel()end S[2414]=
function(a)super.ctor(a)a.proxy=ShopProxy:ins()a:initlayout()end S[2415]=function(a)super.ctor(a)a.proxy=
SuperMapMapProxy:ins()a:initLayout()end S[2416]=function(a)super.ctor(a)a.proxy=UnifyWorldProxy:ins()a:initLayout()end S
[2417]=function(a)super.ctor(a)a.proxy=a:getProxy()a:initLayout()end S[2418]=function(a)super.ctor(a)regNotification(g.
noteConst.BAG_DATA_CHANGE,a._bagChangeHandler,a)end S[2419]=function(a)super.initLayout(a)a.image_title:loadTexture(g.
resPathConst.PublicWordSource.."public_word_shiqitianfu.png")end S[2420]=function(a)super.loadRes(a)g.assetManager:
loadRes(jinengjiesuoTX)g.assetManager:loadRes"raffle/Bossxz_jinengming"end S[2421]=function(a)super.regNote(a)
regNotification(g.noteConst.ARM_DEVELOP_BAG_UPDATE,a.update_Items,a)end S[2422]=function(a)super.regNote(a)
regNotification(g.noteConst.BAG_CHOOSECELLCALL,a.onChooseItemCellCallBack,a)end S[2423]=function(a)super.removeRes(a)g.
assetManager:removeRes(jinengjiesuoTX)g.assetManager:removeRes"raffle/Bossxz_jinengming"end S[2424]=function(a)if
CCDirector and CCDirector.getCurrentTime then return CCDirector:getCurrentTime()end return os.clock()end S[2425]=
function(a)if a._data then a._label:setText(a._data:getData())end end S[2426]=function(a)if a._nextGuideCb then local b=
a._nextGuideCb a._nextGuideCb=nil b()end end S[2427]=function(a)if a._openSwitchNode then return{g.openSwitchConst[a.
_openSwitchNode]}end return{}end S[2428]=function(a)if a.item then return AudioEngine.playEffectByID(a.item["dbItem"].
default_sound)end end S[2429]=function(a)if not a._reader then a._reader=g.databaseManager.hunshiAltarTechReader end
return a._reader end S[2430]=function(a)if(a:getHeroNum()>=a:getPositionOpenNum())then return false end return true end
S[2431]=function(a)local b,c=a:getCurGiftNeedLevel()a._last_gift_id=b a._last_gift_need_level=c end S[2432]=function(a)
local b,c=g.databaseManager.currentConfigReader:getBuyTokenCost()a:openBuyTokenPanel(c)end S[2433]=function(a)local b=a.
_dataClass._rechargeDbReader:getAllIds()a._listView:resetData(b)end S[2434]=function(a)local b=a._pageNavigator:
getCurrentPage()a:shopBuyByNum(a.currentItem,b)end S[2435]=S[2]S[2436]=function(a)local b=g.mainData.configData:
getConfig"unifyWorldPowerOpen"a.img_redpoint_bingli:setVisible(not b)end S[2437]=function(a)local md=(_G.TMContext and _G.TMContext.isActive and _G.TMContext.isActive()and g.mainData_TM)or g.mainData local mi=md.legionCrossServerData and md.legionCrossServerData._member_info local b=(mi and mi.can_sign)and true or false if a._img_sign_red then a._img_sign_red:setVisible(b)end end S[2438]=function(a)local md=(_G.TMContext and _G.TMContext.isActive and _G.TMContext.isActive()and g.mainData_TM)or g.mainData local b=(md.legionCrossServerData and md.legionCrossServerData:getGuildName())or""if a._lb_legion_name then a._lb_legion_name:setText(b)end end S[2439]=function(a)local md=(_G.TMContext and _G.TMContext.isActive and _G.TMContext.isActive()and g.mainData_TM)or g.mainData local b=(md.legionCrossServerMemberData and md.legionCrossServerMemberData:checkHasApply())and true or false if a._img_apply_red then a._img_apply_red:setVisible(b)end end S[2440]=function(a)local md=(_G.TMContext and _G.TMContext.isActive and _G.TMContext.isActive()and g.mainData_TM)or g.mainData local b=(md.legionCrossServerMemberData and md.legionCrossServerMemberData:checkHasApply())and true or false if a._img_member_red then a._img_member_red:setVisible(b)end end S[2441]=function(a)local b=g.recordUtil.
getCurVoiceLevel()a.voiceShader.volumeBar:setPercentage(b)end S[2442]=function(a)local b=string.format("%s.png",a.
imgName)return CCSprite:createWithSpriteFrameName(b)end S[2443]=function(a)local b={}b.Button_advance=function()a:
_lvUpHandler()end return b end S[2444]=function(a)local b={}b.Button_check=function()a:_btnCheck()end return b end S[
2445]=function(a)local b={}b.Button_confirm=function()a:close()end return b end S[2446]=function(a)local b={}b.
Button_exit=function()a:close()end return b end S[2447]=function(a)local b={}b.Button_invite=function()a:
_btnInviteHandler()end return b end S[2448]=function(a)local b={}b.Button_look_over=function()a:_btnLookOver()end return
b end S[2449]=function(a)local b={}b.Button_tab2=function()a:close()end return b end S[2450]=function(a)local b={}b.
Image_monster=function()a:selected()end return b end S[2451]=function(a)local b={}b.Panel_touch=function()a:
_goFormation()end return b end S[2452]=function(a)local b="baowuhecheng_ui_1"local c=CCArmature:create(b)c.name=b return
c end S[2453]=function(a)return a:mapToTable(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_FRAGMENT))end S[
2454]=function(a)return a:mapToTable(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_HEROFRAGMENT))end S[2455
]=function(a)return a:mapToTable(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_TREASURE))end S[2456]=
function(a)return{g.mainData.bagData,g.mainData.userdata,g.mainData.herosData}end S[2457]=function(a)return{g.mainData.
userdata,g.mainData.babelTowerData,g.mainData.babelTowerBagData}end S[2458]=function(a,b)a.DeadNum=0 a.FreeReviveNum=0 a
.BaseUserWarInfo:resetData(b)end S[2459]=function(a,b)a.ListView_show:pushBackCustomItem(b)table.insert(a.item_list,b)
end S[2460]=function(a,b)a.Panel_end:setVisible(true)a.Label_end_time:setText(b.."s")end S[2461]=function(a,b)a.
Panel_start:setVisible(true)a.Label_start_time:setText(b.."s")end S[2462]=function(a,b)a._cur_page=pageMap[a.
_cur_build_id][b]a:showCurAdapter()end S[2463]=function(a,b)a._proxy:setType(b)a._type=b a:updateList()end S[2464]=
function(a,b)a.isBtnAvailable=true a.progressBarAdapter:removeTimer()a:setHeroInfo(b)end S[2465]=function(a,b)a.listView
:pushBackCustomItem(b)table.insert(a.item_list,b)end S[2466]=function(a,b)a.objectIds=a.objectIds or{}a.objectIds[1]=b
end S[2467]=function(a,b)a.pageNavigator:regPageInfo(a.canBuyTimes,1)a:setBuyNum(b)end S[2468]=function(a,b)a.proxy:
fightFailed(b.fightReport,a._chapter_id,a._copyId)end S[2469]=function(a,b)a.proxy:fightSuccess(b.fightReport,a.
_chapter_id,a._copyId)end S[2470]=function(a,b)a.tabButtons:setDefaultSelect(a.panel:getUIByName(tostring(b)))end S[2471
]=function(a,b)a:parseData(b,a.loginRet)sendNotification(g.superMapConst.CC_NOTI_PUSH_ALLDATA)end S[2472]=function(a,b)a
:setListData()a:checkDayBtnRedPointShow()a:checkTabBtnRedPoint(a.day)end S[2473]=function(a,b)g.moduleManager.open(g.
panelNameConst.activityPanel,g.activityConst.ACTIVITY_22)end S[2474]=function(a,b)g.moduleManager.open(g.panelNameConst.
copyPanel,{copyChapterId=b})end S[2475]=function(a,b)g.moduleManager.open(g.panelNameConst.copyPanel,{copyId=b})end S[
2476]=function(a,b)g.moduleManager.open(g.panelNameConst.ranklistPanel,{type=b})end S[2477]=function(a,b)g.moduleManager
.open(g.panelNameConst.strengthenPowerPanel,g.strengthenPowerConst.POWER_ITEM_1)end S[2478]=function(a,b)g.motionManager
:shakeScreen(a,2,nil,nil,nil,b)end S[2479]=function(a,b)g.motionManager:shakeScreen(a,2,3,0.03,nil,b)end S[2480]=
function(a,b)super.ctor(a)a.data=b a.endCallback=b.endCallBack end S[2481]=function(a,b)super.ctor(a,true)a.data=b a:
sceneReady()end S[2482]=function(a,b)super.setSelected(a,b)proxy:linkById(a._info.linkId)end S[2483]=function(a,b)for c,
d in pairs(a._btnList)do d:refreshRedPoint()end end S[2484]=function(a,b)if b then g.moduleManager.open(g.panelNameConst
.legionCrossServerCheckMemberPanel,b)end end S[2485]=function(a,b)if b then return a:getIdsByConditionStr(string.format(
'composit_hero_id = "%d"',b))end end S[2486]=function(a,b)if b then return a:getIdsByConditionStr(string.format(
'composit_id = "%d"',b))end end S[2487]=function(a,b)if b:getOpenGold()or b:getOpenRed()then return true end return
false end S[2488]=function(a,b)if b~=a.index then a.index=b a:resetTexture()end end S[2489]=function(a,b)if(b["wday"]==1
)then a.formationBookInfo:resetResetNum()end end S[2490]=function(a,b)local c=a:getColorType(b)return string.format(
"landframe_%s.png",c)end S[2491]=function(a,b)local c=a:getRowById(b)if c then return c["add_effect"]end end S[2492]=
function(a,b)local c=a:getRowById(b)if c then return c["name"]end end S[2493]=function(a,b)if not b or(tonumber(b)or 0)<=0 then return""end local c=a:getRowById(b)if c
then return c["post"]end return""end S[2494]=function(a,b)local c=b.data a._listViewAdapter:scrollToPercent(c,1,true)end S[2495]
=function(a,b)local c=b.data local d=c.index a:getReward(d)end S[2496]=function(a,b)local c=b.data.coor a.sMap:
setlocalization(c,true)end S[2497]=function(a,b)local c=b["data"]a:slotRemoveItem(c)a.updateCallback()end S[2498]=
function(a,b)local c=g.mainData.herosData:getMajorHeroInfo()c:addExp(b)end S[2499]=function(a,b)local c=g.tiledUtil:
simplreCoorToKey(b)return a:getItemTableByCoorId(c)end S[2500]=function(a,b)local c=string.sub(tostring(b),1,4)return c
end S[2501]=function(a,b,c)a.position=c a:_parseData(b)a:setCalculateFlag()end S[2502]=function(a,b,c)a.proxy:
csGetScoreReward(b,c,function(...)end)end S[2503]=function(a,b,c)super.ctor(a)if not c and a.abortCtor then a:abortCtor()return end a.initData=c a:init()end S[2504]=function(
a,b,c)super.ctor(a)a:initLayout()a:init()end S[2505]=function(a,b,c)super.setData(a,b,c)a:_createIcon(b)end S[2506]=
function(a,b,c)super.setData(a,b,c)a:createIcon(b)end S[2507]=function(a)a._proxy:getAuditionRecord(function()a:
_initPanel()a:panelReady()end)end S[2508]=function(a)a._proxy=nil a._info=nil a:removeLihui()super.dispose(a)end S[2509]
=function(a)a._proxy=nil a._panel=nil a:removeHeadIcon()super.dispose(a)end S[2510]=function(a)a._proxy=nil a._panel=nil
a:removeItems()super.dispose(a)end S[2511]=function(a)a._proxy=nil a._text=nil a:removeNoter()super.dispose(a)end S[2512
]=function(a)a._streak_name_talbe=nil a:removeEffectCache()a:removeRes()super.dispose(a)end S[2513]=function(a)a.
_template_id=nil a._item=nil a._size=nil super.dispose(a)end S[2514]=function(a)a._type=nil a._data=nil a:removeNoter()
super.dispose(a)end S[2515]=function(a)a.isCurrent=true a.isPass=false if a.isActivate then a.isOpen=true end end S[2516
]=S[2]S[2517]=function(a)a.item_list=nil g.assetManager:removeRes(shouzhizhiyinTX)a.panel:removeFromParentAndCleanup(
true)end S[2518]=function(a)a.proxy=nil a:removeNoter()a:clearMapCells()super.dispose(a)end S[2519]=function(a)a.proxy=
nil a:removeRes()a:unregNoter()super.dispose(a)end S[2520]=function(a)a:_removeEffect()a:_clearCopyDialog()a.
swordArmature=nil super.dispose(a)end S[2521]=function(a)a:addNoter()a:initLayout()a:setOutSideClose(true)a:
updateRedState()end S[2522]=function(a)a:initLayout()a:addNoter()a:refreshItems()a:setOutSideClose(true)end S[2523]=
function(a)a:initLayout()a:setOutSideClose(true)a:updateList()a:addNoter()end S[2524]=function(a)a:initLayout()a:
updateList()a:updateReward()a:setOutSideClose(true)end S[2525]=function(a)a:initlayout()a:addNoter()a:refreshUI()a:
setOutSideClose(true)end S[2526]=function(a)a:removeArm()if(a._arm==nil)then return end a:updateListView()if a.
_list_view and a._list_view.jumpToTop then pcall(function()a._list_view:jumpToTop()end)end end S[2527]=function(a)a:
removeEffect()a:removeNoter()a:removeRes()super.dispose(a)end S[2528]=function(a)a:removeItem()if(a.item==nil)then
return end a:updateListView()end S[2529]=function(a)a:removeNoter()a.proxy=nil a.panel=nil super.dispose(a)end S[2530]=
function(a)a:removeNoter()a:removeListView()a:removeTime()super.dispose(a)end S[2531]=function(a)a:removeNoter()a:
removeRes()a:_removeHeadImage()super.dispose(a)end S[2532]=function(a)a:removeNoter()a:removeRes()a:clearItemInfoNodes()
super.dispose(a)end S[2533]=function(a)a:removeNoter()a:removeRes()a:disposeEffect()super.dispose(a)end S[2534]=function
(a)a:removeTime()a:_removeHeadImage()a:_removeHeadImage2()super.dispose(a)end S[2535]=function(a)a:removeTime()a:
_removeHeadImage()a:_removeHeadImageRight()super.dispose(a)end S[2536]=function(a)a:removeTime()a:removeNoter()a:
removeListView()super.dispose(a)end S[2537]=function(a)a:removeUI()removeNotification(g.fightNote.FN_JUMPFIGHT,a)super.
dispose(a)end S[2538]=function(a)a:setItem()if a.uiAdapter then a.uiAdapter:update(a.item)end end S[2539]=function(a)g.
assetManager:addSpriteFrame(string.format("%s%s",g.resPathConst.superMapBuildPath,"tileBuild"))end S[2540]=function(a)g.
assetManager:addSpriteFrame(string.format("%s%s",g.resPathConst.superMapPath,"heroIcon/heroIcon"))end S[2541]=function(a
)g.assetManager:removeSpriteFrame(string.format("%s%s",g.resPathConst.superMapBuildPath,"tileBuild"))end S[2542]=
function(a)g.assetManager:removeSpriteFrame(string.format("%s%s",g.resPathConst.superMapPath,"heroIcon/heroIcon"))end S[
2543]=function(a)g.guideManager:unregister(a)a:removeNote()a.panel:removeFromParentAndCleanup(true)end S[2544]=function(
a)g.moduleManager.open(g.panelNameConst.collectionDetail2,a.data)a:close()end S[2545]=function(a)g.moduleManager.open(g.
panelNameConst.collectionDetailPanel,a.data)a:close()end S[2546]=function(a)g.moduleManager.open(g.panelNameConst.
heroPillPanel,a.heroInfo)a:close()end S[2547]=function(a)g.timerManager:removeTimer(a._timerId)a._timerId=-1 a:
freightTimeEndCallback()end S[2548]=function(a)super.backScene(a)a:checkFormationStatus()a:normalBtnHandler()a:
updateNum()end S[2549]=function(a)super.ctor(a)a:addNoter()a:initLayout()a:initData()end S[2550]=function(a)super.ctor(a
)a:addNoter()a:loadRes()a:initLayout()end S[2551]=S[2]S[2552]=function(a)super.showFinished(a)a:initRotateList()a:
addLihuiSprite()a:addResourceUI()end S[2553]=function(a)for b,c in ipairs(a._urlMap)do g.assetManager:removeRes(c)end
end S[2554]=function(a)for b,c in pairs(CONTEST_CAN_ZHUWEI)do if a==c then return true end end return false end S[2555]=
function(a)for b,c in pairs(a.color_graphs)do a:addVexGraphsNode(c,b)end end S[2556]=function(a)for b,c in pairs(a.
motion_id_map)do g.assetManager:removeHeroRes(b)end end S[2557]=function(a)if SwapConst.OP_HERO==a._type then a:
updateAddHero()else a:updateAddArmIcon()end end S[2558]=function(a)if SwapConst.OP_HERO==a._type then a:
updateSelectdHero()else a:updateSelectArmIcon()end end S[2559]=function(a)if a._auto_refresh_cd_timer then g.
timerManager:removeTimer(a._auto_refresh_cd_timer)a._auto_refresh_cd_timer=nil end end S[2560]=function(a)if a._backCb
then a._backCb()a._backCb=nil end a:close()end S[2561]=function(a)if a._cd_timer then g.timerManager:removeTimer(a.
_cd_timer)a._cd_timer=nil end end S[2562]=function(a)if a._cd_timer then g.timerManager:removeTimer(a._cd_timer)end a.
_cd_timer=nil end S[2563]=function(a)if a._is_play_effect then return end local b=a._list_index+1 a:updateSelectIndex(b)
end S[2564]=function(a)if a._is_play_effect then return end local b=a._list_index-1 a:updateSelectIndex(b)end S[2565]=
function(a)if a._lb_add_att then a._lb_add_att:stopAllActions()a._lb_add_att:setOpacity(255)end end S[2566]=function(a)
if a._stop_timer then g.timerManager:removeTimer(a._stop_timer)end a._stop_timer=nil end S[2567]=function(a)if a._timer
then g.timerManager:removeTimer(a._timer)a._timer=nil end end S[2568]=function(a)if a._timer then g.timerManager:
removeTimer(a._timer)end a._timer=nil end S[2569]=function(a)if a._timerId then g.timerManager:removeMsTimer(a._timerId)
a._timerId=nil end end S[2570]=function(a)if a._timerId then g.timerManager:removeTimer(a._timerId)a._timerId=nil end
end S[2571]=function(a)if a._triggerTimer then g.timerManager:removeTimer(a._triggerTimer)a._triggerTimer=nil end end S[
2572]=function(a)if a._trrigeTimer then g.timerManager:removeTimer(a._trrigeTimer)a._trrigeTimer=nil end end S[2573]=
function(a)if a.bt_buy:isVisible()==true then return a.bt_buy else return a.bt_exchange end end S[2574]=function(a)if a.
effectRes then g.assetManager:removeRes(a.effectRes)a.effectRes=nil end end S[2575]=function(a)if a.headNote~=nil then
removeNotification(a.headNote,a)a.headNote=nil end end S[2576]=function(a)if a.label_add_att then a.label_add_att:
stopAllActions()a.label_add_att:setOpacity(255)end end S[2577]=function(a)if a.progress_level>=a:getMaxLevel()then
return nil else return a.progress_level+1 end end S[2578]=function(a)if a.timeId then g.timerManager:removeTimer(a.
timeId)a.timeId=nil end end S[2579]=function(a)if a.timer then g.timerManager:removeTimer(a.timer)a.timer=nil end end S[
2580]=function(a)if a.timerId then g.timerManager:removeTimer(a.timerId)a.timerId=nil end end S[2581]=function(a)if a.
typeFun[a.type]then a.typeFun[a.type]()end end S[2582]=function(a)if(a._icon)then a._icon:removeFromParentAndCleanup(
true)a._icon=nil end end S[2583]=function(a)if(a.enter_soundId)then AudioEngine.stopEffect(a.enter_soundId)a.
enter_soundId=nil end end S[2584]=function(a)if(a.item)then a.item:removeFromParentAndCleanup(true)a.item=nil end end S[
2585]=function(a)if(a.soundId)then AudioEngine.stopEffect(a.soundId)a.soundId=nil end end S[2586]=function(a)local b=a.
_histroyExpInfo return b[1],b[2],b[3]end S[2587]=function(a)local b=a._proxy:checkDirectWashSoulStone(a._item)a.
_image_red:setVisible(b)end S[2588]=function(a)local b=super.createTabSound(a)b["Button_auto"]=g.soundConst.
SOUND_UI_NORMAL_CLICK return b end S[2589]=function(a)local b=super.createTabSound(a)b["Button_check"]=g.soundConst.
SOUND_UI_NORMAL_CLICK return b end S[2590]=function(a)local b=#a.proxy:getMaked()a._listViewAdapter:selectedIndex(b+1)
end S[2591]=function(a)local b={}b.Button_done=function(...)a:_completeHandler()end return b end S[2592]=function(a)
local b={}b.Button_done=function(...)a:completeHandler()end return b end S[2593]=function(a)local b={}b["Button1"]=
function()a:cellSelectedBySelf()end return b end S[2594]=function(a)local b={}b["Button_5"]=function()a:setSelected()end
return b end S[2595]=function(a)local b={}b["Button_add"]=function()a:applyHandler()end return b end S[2596]=function(a)
local b={}b["Button_advance"]=function()a:_lvUpHandler()end return b end S[2597]=function(a)local b={}b["Button_all"]=
function()a:getAllTaskReward()end return b end S[2598]=function(a)local b={}b["Button_attr"]=function()a:onButtonAttr()
end return b end S[2599]=function(a)local b={}b["Button_back"]=function()a:close()end return b end S[2600]=function(a)
local b={}b["Button_back"]=function()a:closeHandler()end return b end S[2601]=function(a)local b={}b["Button_back"]=
function()a:closePanel()end return b end S[2602]=function(a)local b={}b["Button_box"]=function()a:_boxHandler()end
return b end S[2603]=function(a)local b={}b["Button_box"]=function()a:boxHandler()end return b end S[2604]=function(a)
local b={}b["Button_buy"]=function()a:buyHandler()end return b end S[2605]=function(a)local b={}b["Button_buy"]=function
()a:purchaseCallF()end return b end S[2606]=function(a)local b={}b["Button_buy"]=function()a:reward()end return b end S[
2607]=function(a)local b={}b["Button_check"]=function()a:checkHandler()end return b end S[2608]=function(a)local b={}b[
"Button_choose"]=function()a:selected()end return b end S[2609]=function(a)local b={}b["Button_close"]=function()a:
close()end return b end S[2610]=function(a)local b={}b["Button_confirm"]=function()a:_getReward()end return b end S[2611
]=function(a)local b={}b["Button_confirm"]=function()a:_getRewardHandler()end return b end S[2612]=function(a)local b={}
b["Button_confirm"]=function()a:chooseItem()end return b end S[2613]=function(a)local b={}b["Button_confirm"]=function()
a:close()end return b end S[2614]=function(a)local b={}b["Button_confirm"]=function()a:closeHandler()end return b end S[
2615]=function(a)local b={}b["Button_confirm"]=function()a:confirmHandler()end return b end S[2616]=function(a)local b={
}b["Button_confirm"]=function()a:getReward()end return b end S[2617]=function(a)local b={}b["Button_confirm"]=function()
a:getRewardHandler()end return b end S[2618]=function(a)local b={}b["Button_confirm"]=function()a:onButtonConfirm()end
return b end S[2619]=function(a)local b={}b["Button_confirm"]=function()a:sureHandler()end return b end S[2620]=function
(a)local b={}b["Button_exit"]=function()a:back()end return b end S[2621]=function(a)local b={}b["Button_exit"]=function(
)a:close()end return b end S[2622]=function(a)local b={}b["Button_found"]=function()a:createHandler()end return b end S[
2623]=function(a)local b={}b["Button_gain"]=function()a:_getReward()end return b end S[2624]=function(a)local b={}b[
"Button_get"]=function()a:getReward()end return b end S[2625]=function(a)local b={}b["Button_get"]=function()a:
getRewardHandler()end return b end S[2626]=function(a)local b={}b["Button_get"]=function()a:reward()end return b end S[
2627]=function(a)local b={}b["Button_go"]=function()a:selected()end return b end S[2628]=function(a)local b={}b[
"Button_grow"]=function()a:jump()end return b end S[2629]=function(a)local b={}b["Button_meau"]=function()a:btnHandler()
end return b end S[2630]=function(a)local b={}b["Button_position"]=function()a:positionHandler()end return b end S[2631]
=function(a)local b={}b["Button_receive"]=function()a:setSelected()end return b end S[2632]=function(a)local b={}b[
"Button_recharge"]=function()a:purchaseCallF()end return b end S[2633]=function(a)local b={}b["Button_refuse"]=function(
)a:refuseHandler()end return b end S[2634]=function(a)local b={}b["Button_rename"]=function()a:setHandler()end return b
end S[2635]=function(a)local b={}b["Button_rename"]=function()a:sureHandler()end return b end S[2636]=function(a)local b
={}b["Button_return"]=function()a:close()end return b end S[2637]=function(a)local b={}b["Button_return"]=function()a:
closeHandler()end return b end S[2638]=function(a)local b={}b["Button_send"]=function()a:onButtonSend()end return b end
S[2639]=function(a)local b={}b["Button_server"]=function()a:cellSelectedBySelf()end return b end S[2640]=function(a)
local b={}b["Button_show"]=function()a:btCallBack()end return b end S[2641]=S[2]S[2642]=function(a)local b={}b[
"Button_spirit"]=function()a:purchaseCallF()end return b end S[2643]=function(a)local b={}b["Button_sure"]=function()a:
transfer()end return b end S[2644]=function(a)local b={}b["Button_tabs"]=function()a:cellSelectedBySelf()end return b
end S[2645]=function(a)local b={}b["Button_tishi"]=function()a:onTishi()end return b end S[2646]=function(a)local b={}b[
"Button_toRed"]=function()a:onButtonUpgrade()end return b end S[2647]=function(a)local b={}b["Button_use"]=function()a:
onAdd()end return b end S[2648]=function(a)local b={}b["Button_use"]=function()a:selected()end return b end S[2649]=
function(a)local b={}b["CheckBox_12"]=function()a:onCheckBox()end return b end S[2650]=function(a)local b={}b[
"Image_ball"]=function()a:onImage()end return b end S[2651]=function(a)local b={}b["Image_bg"]=function()a:onTouch()end
return b end S[2652]=function(a)local b={}b["Image_bg"]=function()a:onclickbgHandler()end return b end S[2653]=function(
a)local b={}b["Image_bg"]=function()a:selectHandle()end return b end S[2654]=function(a)local b={}b["Image_bg_choose"]=
function()a:selected()end return b end S[2655]=function(a)local b={}b["Image_frame"]=function()a:onTouch()end return b
end S[2656]=function(a)local b={}b["Image_gouBg"]=function()a:onTouch()end return b end S[2657]=function(a)local b={}b[
"Image_icon"]=function()a:getReward()end return b end S[2658]=function(a)local b={}b["Image_itembg"]=function()a:onIcon(
)end return b end S[2659]=function(a)local b={}b["Image_slot"]=function()a:cellSelectedBySelf()end return b end S[2660]=
function(a)local b={}b["Panel_1"]=function()a:selected()end return b end S[2661]=function(a)local b={}b["Panel_36"]=
function()a:selectedStatus()end return b end S[2662]=function(a)local b={}b["Panel_4"]=function()a:onSelected()end
return b end S[2663]=function(a)local b={}b["Panel_6"]=function()a:cellSelectedBySelf()end return b end S[2664]=function
(a)local b={}b["Panel_display"]=function()a:onClick()end return b end S[2665]=function(a)local b={}b["Panel_touch"]=
function()a:cellSelectedBySelf()end return b end S[2666]=function(a,b)a.actId=b a.proxy=ActStarProxy:ins()a:init()end S[
2667]=function(a,b)a.index=b.data.index a:setMember(b.data.data)end S[2668]=function(a,b)a.item=b a.selectLevel=b.
progress_level+1 a:updateValue()end S[2669]=function(a,b)a:initItem(b)a._data=b super.setData(a,b)end S[2670]=function(a
,b)a:onTimerChangeSwitchTexture(b)return(g.timeUtil:getDayTimeStringBySecond(b,true))end S[2671]=function(a,b)super.
ctor(a,b)a:initData(b)a:initCpt()end S[2672]=function(a,b)super.ctor(a,b)a:setSize(CCSize(468,165))end S[2673]=function(
a,b)if a._listViewAdapter then a._listViewAdapter:resetData(a:checkStronghLink(b))end end S[2674]=function(a,b)if a[
"rpNode_"..b]then a["rpNode_"..b]:clearState()end end S[2675]=function(a,b)if b then b:dispose()b:
removeFromParentAndCleanup(true)b=nil end return end S[2676]=function(a,b)local c=a.proxy:getRewardViewDataByType(b)a.
_listViewAdapter:resetData(c)end S[2677]=function(a,b)local c=a:getChapterInfoById(b)if c then return c:
getAllShowStronghIds()end end S[2678]=function(a,b)local d=a:getDataByDay(b)local c=(d and d.active_one)or{}a:sortByGet(c)return c end S[
2679]=function(a,b)local d=a:getDataByDay(b)local c=(d and d.active_three)or{}a:sortByGet(c)return c end S[2680]=function(a,b)local c=a:
getDoBattleIndex(b)table.remove(a.DoBattleQueue,c)end S[2681]=function(a,b)local c=a:getRechargeTimeByType(b)if c and c>
0 then return true end end S[2682]=function(a,b)local c=b.data["num"]*10 or 0 a:rechargeChange(c)end S[2683]=function(a,
b)local c=b["data"]a.proxy:sendSetPartnerRequest(a.currentPosition,c)end S[2684]=function(a,b)local c=g.databaseManager.
heroReader:getRowById(b)a:_initSkill(c)end S[2685]=function(a,b)local c=g.tiledUtil:simplreCoorToKey(b)a.mapObjectsDto:
removeTileObjectByCoorId(c)end S[2686]=S[2]S[2687]=function(a,b)local c=#b for d=1,c do b[d]=nil end end S[2688]=
function(a,b)return g.mainData.userdata.level>=g.mainData.userdata.hero_position_map[b]end S[2689]=function(a,b)return
string.format(lang("activity_3"),g.timeUtil:getDayTimeStringBySecond(b))end S[2690]=function(a,b)return string.format(
lang("shen_124"),g.timeUtil:getDayTimeStringBySecond(b))end S[2691]=function(a,b)return string.format(lang(
"translate_2428"),g.timeUtil:getDayTimeStringBySecond(b))end S[2692]=function(a,b)return string.format(lang(
"translate_2685"),g.timeUtil:getTimeString(b))end S[2693]=function(a,b,c)b=tonumber(b)return super.new(a,b,c)end S[2694]
=function(a,b,c)super.ctor(a)a:initLayout()a:setOutSideClose(true)end S[2695]=function(a,b,c)local d=a:
getRankRewradData(b)if c then c(d)end end S[2696]=function(a,b,c)return a:checkIsEnoughByInfo(b[1],b[2],c)end S[2697]=
function(a,b,c)return a:checkItemIsEnoughByInfo(b[1],b[2],c)end S[2698]=function(a,b,c,d)a.energyListData=b if b and d
then d(b)end end S[2699]=function(a,b,c,d)if b then d(b)else Logger.showFatal("试练塔发送请求没通过")end end S[2700]=function(a,
...)super.ctor(a,...)a.isActivate=false a.attrMap={}end S[2701]=function(a)Logger.showTrace("\n当前镖车押镖结束")g.alertSuspend:
showAlert(lang("translate_3969"))a:close()end S[2702]=function(a)SLOT_NUM=g.mainData.userdata.currentConfig.
spirit_open_num a:regNote()g.assetManager:loadRes"common/zhanhunxiangqianTX"end S[2703]=function(a)a.Panel_spine:
setPositionY(0)a.Panel_spine:setPositionX(a.role_size.width/2)end S[2704]=function(a)a._hero_sprite=g.
actionDisplayManager:getActionSprite(a.data)a:addNode(a._hero_sprite)end S[2705]=function(a)a._panel:getUIByName
"Panel_location1":setVisible(false)a._panel:getUIByName"Panel_location2":setVisible(false)end S[2706]=function(a)a.
_proxy:resetAtkNum(a._copyId,function()a._infoSp:refreshUI()end)end S[2707]=function(a)a._rewardTitleCell=a:
_titleCellMotion(2,260,function()a:_lessNumMotion()end)end S[2708]=function(a)a.label_next_level:setText"MAX"a.
panel_talent:setVisible(false)a.label_max:setVisible(true)end S[2709]=function(a)a.proxy=nil a.reward={}a:closeItems()
super.dispose(a)end S[2710]=function(a)a.zhandouliNumber:setText(g.util.convertNumToShortStr(tonumber(a.data.fight_force
)))end S[2711]=function(a)a:_removeNoter()if a.timer then a:removeTimer()end super.dispose(a)end S[2712]=function(a)a:
removeNoter()a._headIcon:dispose()a._headIcon=nil super:dispose()end S[2713]=function(a)a:removeNoter()a._rankWidgetTab=
nil a._listView:dispose()super:dispose()end S[2714]=function(a)a:removeNoter()a._rewardStateTab=nil a._listView:dispose(
)super:dispose()end S[2715]=function(a)g.moduleManager.open(g.panelNameConst.classicsWarMatchTeamInfoPanel,{openType=g.
classicsWarConst.CLASSICWAR_OPEN_FROM_OUT})end S[2716]=function(a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)a.
_listViewAdapter:dispose()a._listViewAdapter=nil end S[2717]=function(a)super.ctor(a)a.armature=nil a:initLayout()a.
motion_id_map={}end S[2718]=function(a)super.ctor(a)a.builderData=g.mainData.superMapMapData.builderData a:initLayout()
end S[2719]=function(a)super.ctor(a)a.builderData=g.mainData.superMapScuffleMapData.builderData a:initLayout()end S[2720
]=function(a)super.ctor(a)a.items={}a:initlayout()a:initList()end S[2721]=function(a)super.ctor(a)a:initLayout()a:
setSize(CCSize(142,142))end S[2722]=function(a)super.ctor(a)a:initLayout()a:setSize(CCSize(70,70))end S[2723]=function(a
)super.loadRes(a)g.assetManager:loadRes(jinengjiesuoTX)g.assetManager:loadRes("raffle/Bossxz_jinengming")end S[2724]=
function(a)super.removeRes(a)g.assetManager:removeRes(jinengjiesuoTX)g.assetManager:removeRes("raffle/Bossxz_jinengming"
)end S[2725]=function(a)super.showFinished(a)a:loadRes()if a._panel_type then a:initLayout()end end S[2726]=function(a)
for b,c in ipairs(a.bookLVA:getShowAllCell())do c:refreshStarRedP()end end S[2727]=function(a)if a._allTypeData[a.
_cur_type_index]then return a._allTypeData[a._cur_type_index]end return nil end S[2728]=function(a)if a._cur_type~=a.
_member_type then a._cur_type=a._member_type a:updateList()end end S[2729]=function(a)if a._guideFrameHandUI~=nil then a
._guideFrameHandUI:hideHand()a._guideFrameHandUI:hideArmature()end end S[2730]=S[2]S[2731]=function(a)if a._spine then
return a._spine:getPosition()end return a._img:getPosition()end S[2732]=function(a)if a.setBuyTimes then a:setBuyTimes()
end if a.setDes then a:setDes()end end S[2733]=function(a)if a:checkSoulJadeFragmentPoint()then return true end if a:
checkSoulStoneFragmentPoint()then return true end return false end S[2734]=function(a)if not a._isComplete then a.
_pauseSweep=true a:_sweepEnd()end a:close()end S[2735]=function(a)if not a._isComplete then a._pauseSweep=true a:
sweepEnd()end a:close()end S[2736]=S[2]S[2737]=function(a)if(a.formationPos==nil)then Logger.showFatal(
"unFormationPos 装备还没有绑定")return end a.formationPos=nil end S[2738]=function(a)if(a.type==TYPE_FORMATION)then a.proxy:
sendRemovePloy(a.item.formationPos)end end S[2739]=function(a)local b,c=g.databaseManager.currentConfigReader:
getBuyTokenCost()a._proxy:openBuyTokenPanel(c)end S[2740]=function(a)local b=a._inputBox:getText()if b then a._proxy:
sendCreateLegion(b)end end S[2741]=function(a)local b=a:_getDb()local c=b.audio_reaction or 786 AudioEngine.
playEffectByID(c)end S[2742]=function(a)local tbl=a and a["dbItem"]if type(tbl)~="table"or tbl["darkGold_open"]~=1 then
return false end local q=tonumber(a.quality or tbl.quality)or 0 if q>0 then if q<6 then return false end if(tbl.
gold_open==1 or tbl.if_gold==1)and q<7 then return false end end return true end S[2743]=function(a)local b=g.mainData.
heroFormationData.heroUnionEncourageInfo a.encourageRedP:setVisible(b:getCanUnlock())end S[2744]=function(a)local b=g.
mainData.legionCrossServerData:getGuildName()or" "a._lb_guild_name:setText(b)end S[2745]=function(a)local b=g.mainData.
userdata.currentConfig.pet_gold_number return b[1],b[2]end S[2746]=function(a)local b=g.timeManager:getServerTime()local
c=a:getActEndTime()return c-b end S[2747]=function(a)local b={}b.Button_exit=4 b.Button_strength=2 b.
Button_strength_auto=2 return b end S[2748]=function(a)local b={}b["Button_back"]=function(...)a:close()end return b end
S[2749]=function(a)local b={}b["Button_buy"]=function(...)a:buy()end return b end S[2750]=function(a)local b={}b[
"Button_challenge"]=function(...)a:onChallenge()end return b end S[2751]=function(a)local b={}b["Button_click"]=function
(...)a:openCard()end return b end S[2752]=function(a)local b={}b["Button_confirm"]=function(...)a:close()end return b
end S[2753]=function(a)local b={}b["Button_exit"]=function(...)a:close()end return b end S[2754]=function(a)local b={}b[
"Button_get"]=function(...)a:getReward()end return b end S[2755]=function(a)local b={}b["Button_other"]=function(...)a.
clickFun()end return b end S[2756]=function(a)local b={}b["Button_sure"]=function(...)a:backBtnHandler()end return b end
S[2757]=function(a)local b={}b["Panel_hit"]=function(...)a:chllageBoss()end return b end S[2758]=function(a)local b={}b[
"Panel_hit"]=function(...)a:onClick()end return b end S[2759]=function(a,b)a._curPage=b or-1 a._proxy:
getRankListRequest(a._curPage,50)end S[2760]=function(a,b)a.data=b.data a.cb=b.cb a.bookCells={}end S[2761]=function(a,b
)a.filterData=nil a.titleType=b a:refreshPanel()a:refreshButtons()end S[2762]=function(a,b)a.isBtnAvailable=true a.item=
b a:setHistoryExpInfo()a:updateValue()end S[2763]=function(a,b)a.panel_hide:setVisible(true)if b then b()end if true
then return end end S[2764]=function(a,b)a.select_num=b a.label_num:setText(a.select_num)a:updateSelectMaterial()end S[
2765]=function(a,b)a.smTiledMapIns=b.smTiledMapIns a.builderItems=b.builderItems a.effectNodes={}end S[2766]=function(a,
b)a.smTiledMapIns=b.smTiledMapIns a.builderItems=b.builderItems a.itemInfoNodes={}end S[2767]=function(a,b)a:
_calculateAttr()return(a.attrMap and a.attrMap[b])or 0 end S[2768]=function(a,b)a:initAllUserData(b.otherInfo)a:
initSelfUserData(b.selfInfo,b.selfInfoUid)end S[2769]=function(a,b)a:initGift(b.record,math.max(b["star_level"],0))end S
[2770]=function(a,b)g.util.dump(b,"updateupdateupdateupdateupdateupdate")a:setItem(b.data.item)end S[2771]=function(a,b)
super.setCanPurpleGoldUp(a,b)a._btn_auto:setVisible(b and true or false)end S[2772]=function(a,b)for c=1,#INDEXES do a[
"imgSlot"..c]:setVisible(b)end end S[2773]=function(a,b)if a._dirty then a:refreshData()end return a.giftAttrMap[b]or 0
end S[2774]=function(a,b)if a.bEquipAttrAll==1 then return 0 else return a.equipAttrMap[b]or 0 end end S[2775]=function(
a,b)if a.dirty then a:refreshUnionData()end return a.attrMap[b]or 0 end S[2776]=function(a,b)if a.limitBtnCheckFuns[b]
then return a.limitBtnCheckFuns[b]()end return false end S[2777]=function(a,b)if a.limitBtnCheckFuns[b]then return a.
limitBtnCheckFuns[b]()end return true end S[2778]=function(a,b)if b and not tolua.isnull(b)then b:
removeFromParentAndCleanup(true)end return nil end S[2779]=function(a,b)local c=BaseSkillIcon:new()c:setSkillId(b,a.
_icon_size_w)return c end S[2780]=function(a,b)local c=TemplateItem:new()c:initData(b)a:setItemInfo(c)end S[2781]=
function(a,b)local c=a._entityBatchManager:getEntity(b)if c then c:stopMarchState()end end S[2782]=function(a,b)local c=
a:getChapterInfoById(b)if c then return c.star_num else return 0 end end S[2783]=function(a,b)return a.AtkFightInfo[b]or
{},a.DefFightInfo[b]or{}end S[2784]=function(a,b)return a.battleReporteData:getKeyDataByCityAndRound(a._city_id,a._round
,b)or{}end S[2785]=function(a,b,c)a:playLvUpEffect(b,c)AudioEngine.playEffectByID(g.soundConst.SOUND_HERO_LV_UP)end S[
2786]=function(a,b,c)super.ctor(a,b)if not c and a.abortCtor then a:abortCtor()return end a._data=c a:_initLayout()end S[2787]=function(a,b,c)super.ctor(a,b)if not c then if a.abortCtor then a:abortCtor()end return end a.data=c a:
initPanel()end S[2788]=function(a,b,c)super.ctor(a,b)if not c and a.abortCtor then a:abortCtor()return end a.extraData=c a:initPanel()end S[2789]=function(a,b,c)super.ctor(a,
b)if not c and a.abortCtor then a:abortCtor()return end a.initData=c a:init()end S[2790]=function(a,b,c)super.ctor(a,b)if not c then if a.abortCtor then a:abortCtor()end return end a.initData=c a:initPanel()end S[2791]=function(a,b,c)
super.ctor(a,b)if not c then if a.abortCtor then a:abortCtor()end return end a.parent=c a:initPanel()end S[2792]=function(a,b,c)super.setData(a,b,c)a:createIcon(b,c)end S[2793]=
function(a,b,c)super.setData(a,b,c)a:createIcon(b.reward)end S[2794]=function(a,b,c)if b and c then local d=a:
getBuildInfoData(b)d=c end end S[2795]=function(a,b,c)local d=a.productData[b]if d then return d[c]end end S[2796]=
function(a,b,c)local d=a:getDefendQuene(b,c)return next(d)==nil end S[2797]=function(a,b,c,d)a._effect_util:
playSucessEffect("qianghua",0,b,c,d)end S[2798]=function(a,b,c,d)super.ctor(a)a:initData(b,c,d)end S[2799]=function(a,b,
c,d)return c:getAttr(b)+(d[b]or 0)end S[2800]=function(a,b,...)super.ctor(a,b)a:regNote()a:initLayout()end S[2801]=
function(a)Logger.showTrace("商店关闭")a:_initRefreshTime()a._timeCloseLblAdapter:dispose()a._timeCloseLblAdapter=nil end S[
2802]=function(a)a._container=Layout:create()a:addChild(a._container)a._cellPool={}end S[2803]=function(a)a._data=nil if
a._listViewAdapter then a._listViewAdapter:dispose()a._listViewAdapter=nil end end S[2804]=function(a)a._listViewAdapter
:dispose()a._listViewAdapter=nil a.proxy=nil super.dispose(a)end S[2805]=function(a)a._listViewRankAdapter:dispose()a.
_listViewRankAdapter=nil a:removeNoter()super.dispose(a)end S[2806]=function(a)a._proxy.baoWuMatrialMap=a._itemTemp a.
_proxy.baoWuMatrialIndex=a._indexTemp a:close()end S[2807]=function(a)a.datalist=nil a.bookLVA:dispose()a:removeNote()
super.dispose(a)end S[2808]=function(a)a.proxy:updateFightInfo(nil,function()a:_goTargetPage(a._cruPage,true)end)end S[
2809]=function(a)a:removeNoter()a._listViewAdapter:dispose()a._listViewAdapter=nil super.dispose(a)end S[2810]=function(
a)a:removeNoter()a:clearWidgetTable(a._iconTable)a._iconTable=nil super:dispose()end S[2811]=function(a)a:removeNoter()
if a._headIcon then a._headIcon:dispose()end super:dispose()end S[2812]=function(a)g.uiEffectUtil:playScaleTo(a.
_titleImg,3,0.9,41,49)a:_winTitleMotion()end S[2813]=function(a)super.ctor(a)a.currentSelectedNum=0 a.selectedItemsMap={
}a.selectedItemsTmpMap={}end S[2814]=function(a)for b,c in ipairs((heroLegendBookData and heroLegendBookData.chapterRes)or{})do g.assetManager:loadRes("common/"..c)end end S[2815]=function(a)for b,c in ipairs((heroLegendBookData and heroLegendBookData.chapterRes)or{})do g.assetManager:removeRes("common/"..c)end end S[2816]=function(a)for b,c in ipairsByKey(a.skillMap)do if a.progress_level==b then
return c end end end S[2817]=function(a)if a._icon then a._icon:dispose()a._icon=nil end super:dispose()end S[2818]=
function(a)if a._proxy:checkCanChangeIcon(true)then g.moduleManager.open(g.panelNameConst.
legionCrossServerIconChoosePanel)end end S[2819]=function(a)if a._proxy:checkCanRename(true)then g.moduleManager.open(g.
panelNameConst.legionCrossServerRenamePanel)end end S[2820]=function(a)if a._proxy:checkCanSetPassword(true)then g.
moduleManager.open(g.panelNameConst.legionCrossServerResetPasswordPanel)end end S[2821]=function(a)if a._proxy:
checkCanSetQQ(true)then g.moduleManager.open(g.panelNameConst.legionCrossServerSettingQQPanel)end end S[2822]=function(a
)if hasNotification(g.firstRideConst.FIRST_RIDE_REFRESH_BUY_TIMES,a)then removeNotification(g.firstRideConst.
FIRST_RIDE_REFRESH_BUY_TIMES,a)end end S[2823]=function(a)if hasNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,a
)then removeNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,a)end end S[2824]=function(a)if hasNotification(g.
noteConst.BAG_DATA_CHANGE,a)then removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end end S[2825]=function(a)if
hasNotification(g.noteConst.BAG_GUIDE_CLOSE,a)then removeNotification(g.noteConst.BAG_GUIDE_CLOSE,a)end end S[2826]=
function(a)if hasNotification(g.noteConst.HUNSHI_TECH_REFRESH,a)then removeNotification(g.noteConst.HUNSHI_TECH_REFRESH,
a)end end S[2827]=function(a)if hasNotification(g.noteConst.NOTE_REFRESH_CLAN_COIN_RED_POINT,a)then removeNotification(g
.noteConst.NOTE_REFRESH_CLAN_COIN_RED_POINT,a)end end S[2828]=function(a)if hasNotification(g.noteConst.
REFINERY_CELL_SELECTED,a)then removeNotification(g.noteConst.REFINERY_CELL_SELECTED,a)end end S[2829]=function(a)if
hasNotification(g.shopConst.NOTE_SHOP_RED_POINT,a)then removeNotification(g.shopConst.NOTE_SHOP_RED_POINT,a)end end S[
2830]=function(a)if hasNotification(g.superMapConst.CC_NOTE_MAP_TASK_RP,a)then removeNotification(g.superMapConst.
CC_NOTE_MAP_TASK_RP,a)end end S[2831]=function(a)if hasNotification(g.superMapConst.CC_NOTE_REFRESH_ONHOOK_REWARD,a)then
removeNotification(g.superMapConst.CC_NOTE_REFRESH_ONHOOK_REWARD,a)end end S[2832]=function(a)if hasNotification(g.
superMapConst.CC_PUSH_USER_MARCH_SPEED_UP,a)then removeNotification(g.superMapConst.CC_PUSH_USER_MARCH_SPEED_UP,a)end
end S[2833]=function(a)if hasNotification(g.superMapCopyConst.CC_PUSH_BUILD_RECERVE_REWARD,a)then removeNotification(g.
superMapCopyConst.CC_PUSH_BUILD_RECERVE_REWARD,a)end end S[2834]=function(a)if hasNotification(g.superMapFodderConst.
CC_NOTE_MAP_TASK_RP,a)then removeNotification(g.superMapFodderConst.CC_NOTE_MAP_TASK_RP,a)end end S[2835]=function(a)if
hasNotification(g.superMapScuffleConst.CC_NOTE_MAP_TASK_RP,a)then removeNotification(g.superMapScuffleConst.
CC_NOTE_MAP_TASK_RP,a)end end S[2836]=function(a)if hasNotification(g.unifyWorldConst.UNIFY_WORLD_REFRESH_BUY_TIMES,a)
then removeNotification(g.unifyWorldConst.UNIFY_WORLD_REFRESH_BUY_TIMES,a)end end S[2837]=function(a)if not a.
_isTheLastStar then a._infoPanel:setVisible(false)a._infoPanel2:setVisible(false)end end S[2838]=S[2]S[2839]=function(a)
if(a.formationPos)then return g.mainData.heroFormationData:getHeroInfo(a.formationPos)end return nil end S[2840]=
function(a)local b=ChessFormationHeroItem:new()b:setData(a.heroDto)b:showTempEffect()return b end S[2841]=function(a)
local b=FormationItem:new()b:setHeroInfo(a.heroInfo)b:showTempEffect()return b end S[2842]=function(a)local b=a.buildDb
or g.databaseManager.superMapBuilderReader:getRowById(a:getItemId())return b end S[2843]=function(a)local b=a:_getDb()if
(b.auto_pass==1)then return true else return false end end S[2844]=function(a)local b=g.mainData.userdata.currentConfig[
"arm_gold_number"]return b[1],b[2]end S[2845]=function(a)local b=g.mainData.userdata.currentConfig[
"jewel_darkGold_number"]return b[1],b[2]end S[2846]=function(a)local b=g.mainData.userdata.currentConfig[
"jewel_gold_number"]return b[1],b[2]end S[2847]=function(a)local b=g.mainData.userdata.currentConfig[
"pet_darkGold_number"]return b[1],b[2]end S[2848]=function(a)local b=g.mainData.userdata.currentConfig[
"treasure_darkGold_number"]return b[1],b[2]end S[2849]=function(a)local b=g.mainData.userdata.currentConfig[
"treasure_gold_number"]return b[1],b[2]end S[2850]=function(a)local b=g.mainData.worldChampionData:get32RecordData()or{}
a._listViewAdapter:resetData(b)end S[2851]=function(a)local b=function(b)a.reviveItem:setData()end a._proxy:sendReborn(b
)end S[2852]=function(a)local b={}b.Button_zhuwei=function()a.supportCb(a._index)end return b end S[2853]=function(a)
local b={}b["Button_gift"]=function()a.proxy:sendFreeReward()end return b end S[2854]=function(a)local b={}for c=1,3 do
b["Button_zhankuang"..c]=2 end return b end S[2855]=function(a)local b={}for c=1,7 do b["Button_zhankuang"..c]=2 end
return b end S[2856]=function(a)return{["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK,["Button_cancel"]=g.
soundConst.SOUND_UI_NORMAL_CLICK,}end S[2857]=function(a,b)a.checkImage:setVisible(g.mainData.gameAssistantData:
getCheckAutoInfo(a.__data.id))end S[2858]=function(a,b)a.item=b a.select_level=a.item.progress_level+1 a:updateValue()
end S[2859]=function(a,b)a.userHead=b if a.userHead then a.headPnl:addChild(a.userHead)end end S[2860]=function(a,b)a:
convertWashAttr(b)a:_calculateAttr()a:_setCalculateFlag()a:setWashData()end S[2861]=function(a,b)a:initData()a:
updateLayer(true)a:refreshTimer()a:updateCostState()end S[2862]=function(a,b)g.alertSuspend:showAlert(string.format(lang
"translate_1541",b))if true then return end end S[2863]=function(a,b)super.setCanColorGoldUp(a,b)if not b then a.
buttonAuto:setVisible(false)end end S[2864]=function(a,b)if a.curType==0 then a:setVisible(false)else a:setVisible(b)end
end S[2865]=function(a,b)if b and a.godArmProxy.realwash_map[b.dbItem.quality]then return true end return false end S[
2866]=function(a,b)if(b==nil)then return false end return SpiritProxy:ins():checkCanOperate(b)end S[2867]=function(a,b)
if(not a.mapObjectsTable[b])then return nil end return a.mapObjectsTable[b]end S[2868]=function(a,b)local c=
GodAnimalSlot:new()c:regUI(a.panel:getUIByName"Image_slot9")return c end S[2869]=function(a,b)local c=a.
_entityBatchManager:getEntity(b)return c and c:isMarching()or false end S[2870]=function(a,b)local c=a.heroFormationInfo
["partner"][b]return a.heroFormationInfo:getHeroInfo(c)end S[2871]=function(a,b)local c=a.redP[b]c.redP:setVisible(c.cb(
))end S[2872]=function(a,b)local c=a:getChapterInfoById(b)if c then return c["star_num"]else return 0 end end S[2873]=
function(a,b)local c=a:getRowById(b)if c then return tonumber(c["max_level"])end end S[2874]=function(a,b)local c=a:
getRowById(b)if c then return tonumber(c["open_level"])end end S[2875]=function(a,b)local c=g.databaseManager.heroReader
:getRowById(b)a:_initGift(c,0)end S[2876]=function(a,b)local c=g.databaseManager.heroReader:getRowById(b)a:initGift(c,0)
end S[2877]=function(a,b)local c=tonumber(b)local d=a:getBagByGid(c)return d[c]end S[2878]=function(a,b)local function
c()proxy:fightSuccess(b.fightReport,b.lastAttackerId)end c()end S[2879]=function(a,b,c)a.reinforce_level=b or 1 a.
reinforce_exp=c or 0 a:_calculateAttr()end S[2880]=function(a,b,c)super.ctor(a,b)a.buttonState={}a:initPanel()end S[2881
]=function(a,b,c)for d,e in ipairs(b)do a:addRewardByFixSingleData(e,c)end end S[2882]=function(a,b,c)local d=a.
strongh_info[b]if d then d["box_reward_tag"]=c end end S[2883]=function(a,b,c)local d=g.tiledUtil:simplreCoorToKey(b)a.
_itemsData[d]=c end S[2884]=function(a,b,c)return a.battleReporteData:getUserInfoByIndex(a._city_id,a._round,b,c)end S[
2885]=function(a,b,c)return a.battleReporteData:getUserInfoByUid(a._city_id,a._round,b,c)end S[2886]=function(a,b,c,d)a.
dataInfo=b if(d)then d(b,c)end end S[2887]=function(a,b,c,d)if g.mainData and g.mainData.friendData then g.mainData.
friendData.requestFriendData=b end if d then d(b)end end S[2888]=function(a,b,c,d)if(b=="ok")then if(d)then d()end end
end S[2889]=function(a,b,c,d)if(d)then d(b,c)end a:isShowRedPoint()end S[2890]=function(a,b,c,d)local e=b[c]or 0 b[c]=e+
d end S[2891]=function(a,b,c,d)local e=d[b]or 0 d[b]=e+c end S[2892]=function(a,...)if _ins~=nil then Logger.showFatal(
"FloatTipsManager 是一个单例，不能手动初始化")end return super.new(a,...)end S[2893]=function(a,...)if _ins~=nil then Logger.
showFatal("ShopManager 是一个单例，不能手动初始化")end return super.new(a,...)end S[2894]=function(a)a.Button_backward:setVisible(a.
_cruPage~=PAGE_NUM)a.Button_forward:setVisible(a._cruPage~=1)end S[2895]=function(a)a._data=nil if a.icon then a.icon:
removeFromParentAndCleanup(true)a.icon=nil end end S[2896]=function(a)a._effect_util=ArmSucessEffectUtil:new()a.
_effect_util:regPanel(a.panel:getUIByName("Panel_effect"))end S[2897]=function(a)a._pageNavigator:setCurrentPage(1)a:
setPriceStatus(a.currentItem,a._pageNavigator:getCurrentPage())end S[2898]=function(a)a._resourcesUI=
ResourcesFreeCombineUI:new()a:addChild(a._resourcesUI)a._resourcesUI:regInfo()end S[2899]=function(a)a.buildDb=a.buildDb
or g.databaseManager.superMapBuilderReader:getRowById(a.BuildTId)return a.buildDb end S[2900]=function(a)a.cityDb=a.
cityDb or g.databaseManager.superMapCityReader:getRowById(a.BuildId)return a.cityDb end S[2901]=function(a)a.
heroListSlot=HeroListSlot:new()a.heroListSlot:regUI(a.panel:getUIByName("Image_bg2"))end S[2902]=function(a)a.panel=g.
baseJsonUI:new("UI_activity_web_csrank_listview")a.ListView_cell=a.panel:getUIByName("ListView_cell")end S[2903]=
function(a)a.panel=g.baseJsonUI:new("UI_armAndTreasure_mainItem")a._list_view=a.panel:getUIByName("ListView_info")end S[
2904]=function(a)a.panel=g.baseJsonUI:new("UI_beauty_keepsake_mainitem")a.listView=a.panel:getUIByName(
"ListView_information")end S[2905]=function(a)a.panel=g.baseJsonUI:new("UI_mythicalAnimal_info_bg")a.listView=a.panel:
getUIByName("ListView_3")end S[2906]=function(a)a.pl_progress1:setVisible(false)a.pl_progress2:setVisible(false)a.
pl_progress3:setVisible(false)end S[2907]=function(a)a.proxy:getBuffRecord(function(...)g.moduleManager.open(g.
panelNameConst.unifyWorldAllbrowsingPanel)end)end S[2908]=function(a)a.proxy:ployCompose(a.item.dbItem.id,function()a:
setItem()end)end S[2909]=function(a)a.proxy=FormationProxy:ins()a.isAttrMode=false a:regNote()a:initLayout()end S[2910]=
function(a)a.proxy=OpenFuncProxy:ins()a:initlayout()a:initList()a:setData()end S[2911]=function(a)a.proxy=nil if a.
_listViewAdapter then a._listViewAdapter:dispose()end super.dispose(a)end S[2912]=function(a)a:_removeNote()if a.
_heroIcon then a._heroIcon:dispose()end super.dispose(a)end S[2913]=function(a)a:initTabButtons(a.page)a:showUIAdapter(a
.page)a:addResourceUI(a.page)end S[2914]=function(a)a:nextGuide()a:unregGuide()a._cb(a._isSelect)super.close(a)end S[
2915]=function(a)a:removeHeroView()if(a.hero_isLihui)then a:addLihuiSprite()else a:addArmature()end end S[2916]=function
(a)a:removeNewTips()if a.panel then a.panel:removeFromParentAndCleanup(true)a.panel=nil end end S[2917]=function(a)a:
removeNote()a.panel:removeFromParentAndCleanup(true)a.proxy=nil super.dispose(a)end S[2918]=function(a)a:removeNoter()a.
_listView:dispose()a._timeAdapter:dispose()super:dispose()end S[2919]=function(a)a:removeNoter()a:removeRes()g.
guideManager:unregister(a)super.dispose(a)end S[2920]=function(a)a:removeNoter()if a._timeLblAdapter then a.
_timeLblAdapter:dispose()end super.dispose(a)end S[2921]=function(a)g.assetManager:loadRes(LEGION_END_TITLE)g.
assetManager:loadRes(LEGION_END)g.assetManager:loadRes(LEGION_WINEFFECT)end S[2922]=function(a)g.assetManager:loadRes(
"common/jm_effect_fazhen")g.assetManager:loadRes("common/jm_effect_down")g.assetManager:loadRes("common/jm_effect_up")
end S[2923]=function(a)g.assetManager:removeRes(LEGION_END_TITLE)g.assetManager:removeRes(LEGION_END)g.assetManager:
removeRes(LEGION_WINEFFECT)end S[2924]=function(a)g.assetManager:removeRes("common/jm_effect_fazhen")g.assetManager:
removeRes("common/jm_effect_down")g.assetManager:removeRes("common/jm_effect_up")end S[2925]=function(a)g.mainData.
collectionData:unbindSetter("info_changed",a)g.mainData.collectionData:unbindSetter("info",a)end S[2926]=function(a)g.
mainData.huntDeerData:unbindSetter("_trace_pos_change",a)g.mainData.huntDeerData:unbindSetter("_my_pos_change",a)end S[
2927]=function(a)g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a._data})end S[2928]=function(a)g
.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a.item_id_1})end S[2929]=function(a)g.moduleManager
.open(g.panelNameConst.bagGuidePanel,{type="item",data=a.item_id_2})end S[2930]=function(a)for b,c in pairs(a.rpNodes)do
if c.clearState then c:clearState()end end end S[2931]=function(a)for b=a.count_down_time,1,-1 do a["Image_daojishi"..b]
:setVisible(false)end end S[2932]=function(a)if a.BaseMarch then a.BaseMarch:dispose()a.BaseMarch=nil end super.dispose(
a)end S[2933]=function(a)if a.DoBattleQueue then a.DoBattleQueue:dispose()a.DoBattleQueue=nil end super.dispose(a)end S[
2934]=function(a)if a._all_cost_material_ids and a._cur_material_id then a._proxy:sendArmUpgradeRequest(a._arm,a.
_all_cost_material_ids)end end S[2935]=function(a)if a._fragmentLayout then proxy:backupFragmentPos(a._fragmentLayout:
convertToWorldSpace(ccp(0,0)))end end S[2936]=function(a)if a._heroHeadItemMap then for b,c in pairs(a._heroHeadItemMap)
do c:dispose()end end end S[2937]=function(a)if a._heroHeadMap then for b,c in pairs(a._heroHeadMap)do c:dispose()end
end end S[2938]=function(a)if a._icon then a._icon:removeFromParentAndCleanup(true)a._icon=nil end super:dispose()end S[
2939]=function(a)if a._listRewardViewAdapter then a._listRewardViewAdapter:dispose()a._listRewardViewAdapter=nil end
super.dispose(a)end S[2940]=function(a)if a._listView then a._listView:dispose()a._listView=nil end super.dispose(a)end
S[2941]=function(a)if a._listViewAdapter then a._listViewAdapter:dispose()a._listViewAdapter=nil end super.dispose(a)end
S[2942]=function(a)if a._listViewAdapter then a._listViewAdapter:dispose()end a._listViewAdapter=nil super.dispose(a)end
S[2943]=function(a)if a._listViewPlayerAdapter then a._listViewPlayerAdapter:dispose()a._listViewPlayerAdapter=nil end
super.dispose(a)end S[2944]=function(a)if a._listViewWithBaseCellAdapter then a._listViewWithBaseCellAdapter:dispose()a.
_listViewWithBaseCellAdapter=nil end super.dispose(a)end S[2945]=function(a)if a._list_adapter then a._list_adapter:
dispose()end a._list_adapter=nil super.dispose(a)end S[2946]=function(a)if a._list_view then a._list_view:
removeAllItems()end a:unloadEffect()super.dispose(a)end S[2947]=function(a)if a._resourcesUI then a._resourcesUI:
dispose()a._resourcesUI=nil end super.dispose(a)end S[2948]=function(a)if a._rootLayout then a:closeSecondaryList()a.
_rootLayout:removeFromParentAndCleanup(true)a._rootLayout=nil end end S[2949]=function(a)if a._spineSp then a._spineSp:
dispose()a._spineSp=nil end super.dispose(a)end S[2950]=function(a)if a._timeLblAdapter then a._timeLblAdapter:dispose()
a._timeLblAdapter=nil end super.dispose(a)end S[2951]=function(a)if a.armature then a.armature:dispose()a.armature=nil
end super.dispose(a)end S[2952]=function(a)if a.chapterLVA then a.chapterLVA:dispose()end a:removeNote()super.clear(a)
end S[2953]=function(a)if a.mConn~=nil then local b=a.mConn a.mConn=nil b:close()end end S[2954]=function(a)if a.mainLVA
then a.mainLVA:dispose()end a:removeNote()super.clear(a)end S[2955]=function(a)if a.proxy.rankTabIndex~=a.data then
sendNotification(g.noteConst.RANKLIST_SELECT_TAB,a.data)end end S[2956]=function(a)if a.proxy.tabIndex~=a.data then
sendNotification(g.noteConst.RANKLIST_SELECT_TAB,a.data)end end S[2957]=function(a)if a.queue then a.queue.currentItem=a
.queue.currentItem.next a:changeItem()end end S[2958]=function(a)if a.queue then a.queue.currentItem=a.queue.currentItem
.next a:touchChangePet()end end S[2959]=function(a)if a.queue then a.queue.currentItem=a.queue.currentItem.pre a:
changeItem()end end S[2960]=function(a)if a.queue then a.queue.currentItem=a.queue.currentItem.pre a:touchChangePet()end
end S[2961]=function(a)if a.rewardLVA then a.rewardLVA:dispose()end a:removeNote()super.clear(a)end S[2962]=function(a)
if a.showLVA then a.showLVA:dispose()a.showLVA=nil end super.dispose(a)end S[2963]=function(a)if a.taskLVA then a.
taskLVA:dispose()end a:removeNote()super.clear(a)end S[2964]=function(a)if a.timeId==-1 then return end a.timeId=g.
timerManager:removeTimer(a.timeId)end S[2965]=function(a)if a.useravatarbox then a.useravatarbox:setHeadFrameId(g.
mainData.userdata:getHeadFrameId(),100)end end S[2966]=S[2]S[2967]=function(a)if not a._member_info then a._member_info=
g.mainData.legionCrossServerData:getMemberInfo()end return a._member_info end S[2968]=function(a)if(a._config==nil)then
a._config=a:getRowById(1)end return a._config end S[2969]=function(a)if(not a._itemDataTable)then return false end if
not a:updateValid()then return false end return true end S[2970]=function(a)local b=a.battleReporteData:
getAttackInfoByCity(a._city_id,a._round)if b then return#b end end S[2971]=function(a)local b=a:
getCurrentIndexAndSegmentTime()a.curIndex=b.currentIndex return a.MarchPath[a.curIndex]end S[2972]=function(a)local b=a:
getNextLevel()if not b then return nil end return a.dbItem["cost"..b]end S[2973]=function(a)local b=a:mapToTable(g.
mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_SPIRIT))return b end S[2974]=function(a)local b=a:mapToTable(g.
mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_YANWU))return b end S[2975]=function(a)local b=g.mainData.
userdata.hero_partner_num_max for c=1,b do a:addHero(c)end end S[2976]=function(a)local b=g.timeManager:getServerTime()
local c=a.MarchNeedSec-(b-a.MarchStartTime)end S[2977]=function(a)local b=0 for c,d in pairs(a.datas)do b=b+1 end return
b end S[2978]=function(a)local b={}b["Button_close"]=function()a._closeCb(a._closeCbParam)end return b end S[2979]=
function(a,b)a.State=b.State a.Energy=b.Energy a:updateMarchDto(b.MarchData)end S[2980]=function(a,b)a._proxy:support(a.
_heroDataList[b],a._state,function()end)end S[2981]=function(a,b)a.button_index=a.button_index+1 b:setPositionX(a.
pos_x_list[a.button_index])end S[2982]=function(a,b)a:setItem(b)a._panel_tipsTou:setVisible(false)a._image_tips:
setVisible(false)end S[2983]=S[2]S[2984]=function(a,b)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.
menuConst.MAIN_MENU_ZHENGZHAN,isShow=b})end S[2985]=function(a,b)sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ZHENRONG,isShow=b})end S[2986]=function(a,b)super.ctor(a,b)a.
_proxy=SwapCountryProxy:ins()a:initLayout()end S[2987]=function(a,b)super.ctor(a,b)a._proxy=SwapProxy:ins()a:initLayout(
)end S[2988]=function(a,b)super.enterShow(a)a._proxy:checkDataAvialable(function()a:dataReady()end)end S[2989]=function(
a,b)super.enterShow(a)a.proxy:checkDataAvialable(function()a:dataReady()end)end S[2990]=function(a,b)if a.redPointTips[b
]then return a.redPointTips[b]:getState()end return false end S[2991]=function(a,b)if b and not tolua.isnull(b)then b:
removeFromParentAndCleanup(true)end b=nil return end S[2992]=function(a,b)if b then local c=a:getIdsByConditionStr(
string.format('type = "%d"',b))return c end end S[2993]=function(a,b)if b then local c=a:getRowById(b)if c then return c
["name"]end end end S[2994]=function(a,b)if(a.formationPos~=nil)then Logger.showFatal("bindFormationPos 装备还没有解绑")return
end a.formationPos=b end S[2995]=function(a,b)local c=DragFormationItem:new()c:setHeroInfo(b)c:setSourceUI(a)return c
end S[2996]=function(a,b)local c=b.data a:slotRemoveItem(c)a:updateCallback()a:onBagChange()end S[2997]=function(a,b)
local c=b["data"]if c then a:playAddAttAction()else a:stopAddAttAnction()end end S[2998]=function(a,b)local c=proxy:
getChapterGotRewards(a._chapterDto.id)return c:getBitValueByIndex(b)==1 end S[2999]=function(a,b,c)a.lblIconNum:
setColor(b)g.util.addLabelStroke(a.lblIconNum,c)end S[3000]=function(a,b,c)a.listData=b a.stage_id=c a:initUI()a:
refreshListView()end
