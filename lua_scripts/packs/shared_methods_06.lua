local S=require("packs.init").S
S[3751]=function(a,b)local c=function(a,c)b(a)end g.network:sendMsg(g.netConst.SC_UNIFY_WORLD_CHATMESSAGE,c)end
S[3752]=function(a,b,c)g.network:sendMsg(b,
function(b,c)a:onGetOtherPositionInfo(b,c)end,c)end
S[3753]=function(a,b,c)
super.ctor(a)
a.proxy=WorldTeamProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
S[3754]=function(a,b,c)super.ctor(a)a:initLayout()a:init()a:setAllStar()a:regNote()end
S[3755]=function(a,b,c)super.ctor(a,b)a:initLayout(c)a:_initData(c)a:setOutSideClose(true)end
S[3756]=function(a,b,c)
super.ctor(a,b,c)
a._dataClass=g.mainData.cleanBattleBossData
a._type=c.typeId
end
S[3757]=function(a,b,c)super.ctor(a,b,c)a.args=c a:initLayout()a:setOutSideClose(true)end
S[3758]=function(a,b,c)super.ctor(a,b,c)a.arm=c a:initLayout()a:setOutSideClose(true)end
S[3759]=function(a,b,c)super.ctor(a,b,c)a.heroInfo=c a:initLayout()a:setOutSideClose(true)end
S[3760]=function(a,b,c)super.setData(a,b,c)a._data=b a._is_max_num=nil a:updateCell(b)end
S[3761]=function(a,b,c)super.setData(a,b,c)a._data=b a._is_select=false a:updateCell(b)end
S[3762]=function(a,b,c)super.setData(a,b,c)a._data=b a:updateCell(b)a:setUserHead()end
S[3763]=function(a,b,c)
table.sort(c,BingFuUtil.sortItem2)
local d=c[1]
return BingFuUtil.sortItem(d,b)
end
S[3764]=function(a,b,c)
table.sort(c,BrochureUtil.sortItem2)
local d=c[1]
return BrochureUtil.sortItem(d,b)
end
S[3765]=function(a,b,c)
table.sort(c,SpiritUtil.sortItem)
local d=c[1]
return SpiritUtil.sortItem(d,b)
end
S[3766]=function(a,b,c)
table.sort(c,soulJadeUtil.sortItem2)
local d=c[1]
return soulJadeUtil.sortItem(d,b)
end
S[3767]=function(a,b,c)
table.sort(c,soulStoneUtil.sortItem2)
local d=c[1]
return soulStoneUtil.sortItem(d,b)
end
S[3768]=function(a,b,c)for d,e in pairs(b)do b[d]=e*a:getUnionAttrPercent(c,d)end end
S[3769]=function(a,b,c)if#b<MAX_REPORT then a.reportFull=true else a.reportFull=false end a._reportData=b c()end
S[3770]=function(a,b,c)
local d=4/5*1/c
a.Panel_dabenyingMy_all:setScale(d)
a.Panel_dabenying_all:setScale(d)
end
S[3771]=function(a,b,c,d)local e=function()d()end Logger.showInfo("celldata--%s",c["data"])d()end
S[3772]=function(a,b,c,d,e)
if a._effect_util then
a._effect_util:playSucessEffect("qianghua",b,c,d,e)
end
end
S[3773]=function(a,...)
a.dbShopItem=nil
a.dbShopId=0
a.dbShopItemId=0
a.is_multi=false
super.ctor(a,...)
end
S[3774]=function(a)a._btn_server_open:setVisible(false)a._img_server:setVisible(true)a._img_server:runAction(CCScaleTo:create(.1,1))end
S[3775]=function(a)
a._img_head:ignoreAnchorPointForPosition(false)
a._img_head:setAnchorPoint(ccp(0.5,0.5))
a._img_bg_icon:addNode(a._img_head)
end
S[3776]=function(a)
a._isSelect=false
a.img_sign:setVisible(false)
a.proxy.itemChoose.currentSelected=nil
a.proxy.itemChoose.index=nil
end
S[3777]=function(a)
a._listRewardViewAdapter=ListViewWithBaseCellAdapter:new()
a._listRewardViewAdapter:regUI(a.listview,BabelTowerRewardItemCell,80,0,1,80,0)
end
S[3778]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._listView_item,ListItem,100,5,1,100,0)
end
S[3779]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_Item,ActivityItemCell,130,5,1,130,0)
end
S[3780]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_item,nil,166,5,1,166,0)
end
S[3781]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_reward,ActSingleRechargeCell,166,5,1,900,0)
end
S[3782]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,ActivityDiscountCell,155,5,1,900,0)
end
S[3783]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,PloyBookCell,254,25,1,452,0)
end
S[3784]=function(a)
a._loadMotionMap=a._loadMotionMap or{}
for b,c in pairs(a._loadMotionMap)do
g.assetManager:removeHeroRes(b)
end
end
S[3785]=function(a)
a._pageNavigator:setCurrentPage(a:getBuyTimes(a.currentItem))
a:setPriceStatus(a.currentItem,a._pageNavigator:getCurrentPage())
end
S[3786]=function(a)
a._panel=nil
a._data=nil
a._proxy=nil
a:clearData()
a:removeNoter()
super.dispose(a)
end
S[3787]=function(a)
a.cellBtn:setTouchEnabled(false)
a.cellBtn:setBright(false)
a.cellBtn:setTitleColor(ccc3(255,255,255))
end
S[3788]=function(a)
a.cellBtn:setTouchEnabled(true)
a.cellBtn:setBright(true)
a.cellBtn:setTitleColor(ccc3(0xbf,0xa2,0x75))
end
S[3789]=function(a)
a.formationBookAttrCell=FormationBookAttrCell:new()
a.panel_formationAttrs=a.panel:getUIByName("Panel_formationAttrs")
a.panel_formationAttrs:addChild(a.formationBookAttrCell)
end
S[3790]=function(a)
a.headImage:ignoreAnchorPointForPosition(false)
a.headImage:setAnchorPoint(ccp(0.5,0.5))
a._head_icon:addNode(a.headImage)
end
S[3791]=function(a)
a.historicalListTab=nil
if a._listView_morecontent then
a._listView_morecontent:removeAllItems()
end
if a._listView_morecontent2 then
a._listView_morecontent2:removeAllItems()
end
end
S[3792]=function(a)a.id=nil a.title=nil a.condition=nil a.reward=nil a.proxy=nil super.dispose(a)end
S[3793]=function(a)
a.image_xuanzhong:setVisible(true)
if a.callBack and type(a.callBack)=="function"then
a.callBack(a._curpos)
end
end
S[3794]=function(a)a.item=a.queue.currentItem.value a:setItem()a.uiAdapter:update(a.item)a:setTabBtnListVisible()end
S[3795]=function(a)
a.items={}
super.ctor(a)
a.proxy=ActSingleRechargeProxy:ins()
a:initlayout()
a:initList()
end
S[3796]=function(a)
a.panel=g.baseJsonUI:new("UI_TKCeremony_buyExp")
a:addWidget(a.panel)
a:initComp()
a:setOutSideClose(true)
end
S[3797]=function(a)
a.panel=g.baseJsonUI:new("UI_TKCeremony_recharge")
a:addWidget(a.panel)
a:initComp()
a:setOutSideClose(true)
end
S[3798]=function(a)
a:clearTimer()
if a.armature then
a.armature:dispose()
a.armature:removeFromParentAndCleanup(true)
a.armature=nil
end
end
S[3799]=function(a)
a:removeEffect()
a:removeNoter()
a:removeRes()
a:removeHeroArmature()
a:removeGodArmArmatrueView()
super.dispose(a)
end
S[3800]=function(a)
a:removeEffect()
a:removeTime()
a:removeNoter()
a:removeRes()
a:removeItem()
super.dispose(a)
end
S[3801]=function(a)
a:removeNote()
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
a.panel:removeFromParentAndCleanup(true)
end
S[3802]=function(a)
a:removeOtherData()
a:removeEffect()
a:removeTime()
a:removeNoter()
a:removeRes()
super.dispose(a)
end
S[3803]=function(a)
a:removeTimer()
a.timer=g.timerManager:addTimer(0.1,function()
a:onTimer()
end,nil,0)
end
S[3804]=function(a)
a:removeTimer()
a.timer=g.timerManager:addTimer(1,function()
a:onTimer()
end,nil,0)
end
S[3805]=function(a)
a:setOutSideClose(true)
a.panel=g.baseJsonUI:new("UI_mythicalAnimal_skillPreviewPanel")
a:addWidget(a.panel)
a:initComp()
end
S[3806]=function(a)
a:setOutSideClose(true,true)
if a._dto.motionEndCb then
a._dto.motionEndCb()
end
g.guideManager:register(a)
end
S[3807]=function(a)g.network:regPushCallback(a:pushmethodName(),function(b,c)a:onpushReceiveData(b,c)end,{})end
S[3808]=function(a)g.stat.sendStat(g.pointConst.POINT_ASTROLABE)regNotification(g.noteConst.NOTE_STAR_SOUL_CLOSE,a.checkRedPoint,a)a:_initLayout()end
S[3809]=function(a)
g.util:shader(a._btn_apply,0)
a._btn_apply:setTouchEnabled(true)
a._btn_apply:setTitleText(lang("legion_apply"))
end
S[3810]=function(a)
g.util:shader(a._btn_apply,1)
a._btn_apply:setTouchEnabled(false)
a._btn_apply:setTitleText(lang("legion_have_apply"))
end
S[3811]=function(a)
print('========isHasSupportRedPoint==',a._proxy:isHasSupportRedPoint())
a.panel:getUIByName("Image_zhuweiRedP"):setVisible(a._proxy:isHasSupportRedPoint())
end
S[3812]=function(a)
super.ctor(a)
a._proxy=ClassicsWarProxy:ins()
a:_initLayout()
a:_initPanel()
a:setOutSideClose(true)
end
S[3813]=function(a)
super.ctor(a)
a._proxy=LegionCrossServerProxy:ins()
a:initLayout()
a:addBindable()
a:setOutSideClose(true)
end
S[3814]=function(a)super.ctor(a)a.id=2 a.items={}a.proxy=ActSevenDayProxy:ins()a:initlayout()end
S[3815]=function(a)
super.ctor(a)
a.proxy=ActFundProxy:ins()
a.dbdata=a.proxy:getDbData()
a:initlayout()
end
S[3816]=function(a)
super.ctor(a)
a.proxy=RoyalCityProxy:ins()
a:initPanel()
a:refreshListview()
a:setOutSideClose(true)
end
S[3817]=function(a)
super.ctor(a)
a.proxy=a:getProxy()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
S[3818]=function(a)
for b,c in ipairs(a.bookCells)do
c:removeFromParentAndCleanup(true)
end
a.bookCells={}
super.clearData(a)
end
S[3819]=function(a)for b,c in pairs(a.newHeroInfoMap)do c.isNew=nil a.newHeroInfoMap[b]=nil end a:checkIsNew()end
S[3820]=function(a)
for b,c in pairs(a.sellMap)do
if c.dbItem.quality>g.itemQualityConst.ITEN_QUALITY_PURPLE then
return true
end
end
return false
end
S[3821]=function(a)
if a._attrPanel==nil then
a:createAttribute(a._data:getTotalAttr())
else
a:clearAttrPanel()
a:addAttrPanel()
end
end
S[3822]=function(a)if a._is_play_effect then return end if a.queue then a.queue.currentItem=a.queue.currentItem.next a:touchChangeGreatSeal()end end
S[3823]=function(a)if a._is_play_effect then return end if a.queue then a.queue.currentItem=a.queue.currentItem.pre a:touchChangeGreatSeal()end end
S[3824]=function(a)
if a._resourcesUI then
a._resourcesUI:dispose()
end
a._resourcesUI=nil
a.proxy.params=nil
super.dispose(a)
end
S[3825]=function(a)
if a._successSprite then
a._successSprite:dispose()
if a._successSprite:getParent()then
a._successSprite:removeFromParentAndCleanup(true)
end
end
end
S[3826]=function(a)
if a.isActivate then
if a:isGreatSealCanLevelUpStatus()then
return true
end
if a:isCanProgressUp()then
return true
end
return false
else
return false
end
end
S[3827]=function(a)
if a:getQualityState()==1 then
return a:getRedGift()
elseif a:getQualityState()==2 then
return a:getGoldGift()
end
end
S[3828]=function(a)
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_270,true)then
g.moduleManager.open(g.panelNameConst.greatSealPanel)
end
end
S[3829]=function(a)
local b=FormationUtil:getPositionRpState()
for c,d in ipairs(b)do
if(d==true)then
return d
end
end
return false
end
S[3830]=function(a)
local b=a._proxy:getInfoData()
local c=b["leader_name"]
if a._lb_guild_leader then
a._lb_guild_leader:setText(c)
end
end
S[3831]=function(a)
local b=a._proxy:getInfoData()
local c=b["post"]
if a._lb_notice then
a._lb_notice:setText(c)
end
end
S[3832]=function(a)
local b=a._proxy:getInfoData()
local c=b["post"]
if a._lb_post then
a._lb_post:setText(c)
end
end
S[3833]=function(a)
local b=function()a.isStart=true a:close()end
a._proxy:departTreasureCart(a.ready_treasure_cart.cart_id,b)
end
S[3834]=function(a)
local b={}
b["Button_confirm"]=2
b["Button_cancel"]=2
b["Button_reduce"]=64
b["Button_add"]=64
return b
end
S[3835]=function(a)
local b={}
b["Button_exit"]=4
b["Button_huoqu"]=2
b["Button_qiehuan"]=2
b["Button_tujian"]=2
return b
end
S[3836]=function(a)
local b={}
b["Button_levelUp"]=2
b["Image_exp1"]=58
b["Image_exp2"]=58
b["Image_exp3"]=58
return b
end
S[3837]=function(a)
local b={}
b["Button_starSoul"]=2
b["Button_herobreach"]=2
b["Button_awake"]=2
b["Button_pill"]=2
return b
end
S[3838]=function(a,b)
a._data=b["dbItem"]
if a._listViewAdapter then
a._listViewAdapter:resetData(a:checkStronghLink(a._data))
end
end
S[3839]=function(a,b)a.dto.fightReport=b.fightReport g.moduleManager.open(g.panelNameConst_TM.copyFailPanel,{dto=a.dto})end
S[3840]=function(a,b)
a.gift_data=b:getGiftData2()
a.progress_level=b.progress_level
a.isActivate=b.isActivate
a:_initGift(2)
end
S[3841]=function(a,b)
a.label_condition:setText(b["title"])
a.reward=b["reward"]
a._listViewAdapter:resetData(a.reward)
end
S[3842]=function(a,b)
a:close()
g.moduleManager.open(g.panelNameConst.superMapClickBuildingInfoPanel,{data=a.data,tabId=3})
end
S[3843]=function(a,b)super.ctor(a,b)a:addNoter()a:loadRes()a:initData(b)a:initCpt()end
S[3844]=function(a,b)
super.setData(a,b)
a.data=b
a.cur_stage_index=a.proxy:getCurStageIndex()
a:initCell()
end
S[3845]=function(a,b)
for c,d in ipairs(a._goldProducePriceTb)do
if d[1]>b then return d[2]end
end
return 0
end
S[3846]=function(a,b)
for c,d in ipairs(a.record["skill_level_up_require"])do
if(d[1]>b)then
return d
end
end
end
S[3847]=function(a,b)
for c,d in ipairs(a["bingfu"])do
if(d:isHaveTid(b))then
return true
end
end
return false
end
S[3848]=function(a,b)
for c,d in ipairs(a["brochure"])do
if(d:isHaveTid(b))then
return true
end
end
return false
end
S[3849]=function(a,b)
for c,d in ipairs(b)do
local e=a:getBtnByNodeId(d)
if e then e:checkNodeOpen()end
end
end
S[3850]=function(a,b)
for c,d in pairs(a.menuTab)do
if d["dto"]["nodeId"]==b then
return d
end
end
return nil
end
S[3851]=function(a,b)
if a._attrPanel==nil then
a:createAttribute(b["attrMap"])
else
a:clearAttrPanel()
a:addAttrPanel(b)
end
end
S[3852]=function(a,b)if b then g.util:shader(a,1,true)else g.util:shader(a,0,true)end end
S[3853]=function(a,b)
if b.progress>=b.sData.num and not b.gotten then
return 1
elseif b.gotten then
return 3
else
return 2
end
end
S[3854]=function(a,b)
if(a.motion_id_map[b]==nil)then
g.assetManager:loadRoleRes(b)
a.motion_id_map[b]=true
end
end
S[3855]=function(a,b)
if(b)then
a.soundId=AudioEngine.playEffectByID(b)
if(a.soundId)then
a:removeEnterHeroSound()
end
end
end
S[3856]=function(a,b)
local c=a._webConfigData.seven_open
for d,e in ipairs(c)do
if e==b then return true end
end
return false
end
S[3857]=function(a,b)
local c=a.entities[b]
if not c then return end
a.entities[b]=nil
a:returnEntityToPool(c)
end
S[3858]=function(a,b)
local c=b.data["id"]
if a.curItem then
a.curItem:setVisible(false)
end
a:setItem(c)
end
S[3859]=function(a,b)
local c=g.databaseManager.copyReader:getCopyInfoById(b)
return c["exp_1_hero"]*tonumber(g.mainData.userdata.level)
end
S[3860]=function(a,b)
local c=g.timeUtil:getDayTimeStringBySecond(b,true)
local d=string.format(lang("translate_2428"),c)
return d
end
S[3861]=function(a,b)local c=tonumber(b.gid)local d=a:getBagByGid(c)d[c]=b a.bagItemTbAdd=true end
S[3862]=function(a,b)local c=#b if(c>0)then local d=math.random(1,c)return b[d]end end
S[3863]=function(a,b,c)
a._listViewAdapter:selectedIndex(b)
a._listViewAdapter:jumpToIndex(b)
a._chapterId=c:getData().id
end
S[3864]=function(a,b,c)
a.label_att_name:setVisible(not b)
a.label_att_num:setVisible(not b)
a.label_att_per:setVisible(not b)
end
S[3865]=function(a,b,c)
super.ctor(a)
a.data=c
a:initLayout()
a:setOutSideClose(true)
a:addDataToUI()
end
S[3866]=function(a,b,c)super.ctor(a,b)a.data=c a.proxy=EquipmentStoreProxy:ins()a:dataReady()end
S[3867]=function(a,b,c)
super.setData(a,b)
a._data=b.reward
a.isRewardRec=b.isRewardRec
a:initCell()
end
S[3868]=function(a,b,c)for d,e in ipairs(b)do if c<e[1]then return e[2]end end return 0 end
S[3869]=function(a,b,c)
if b:hasIncreaseGold()then
return a:getVipPrice(b,c)
else
return a:getPrice(b,c)
end
end
S[3870]=function(a,b,c)
if not b then
return
end
if c then
a._list_adapter_enemy:resetData(b)
else
a._list_adapter_my:resetData(b)
end
end
S[3871]=function(a)
AudioEngine.stopMusic()
local b=g.databaseManager.smallGameConfigReader:getAllDbData()
local c=b[1].victory_sound
AudioEngine.playEffectByID(c)
end
S[3872]=function(a)
a._apply_list=a._proxy:getApplyList()
if a._list_adapter then
a._list_adapter:resetData(a._apply_list)
end
a:updateTypeLayer()
end
S[3873]=function(a)
a._cartDbReader=g.databaseManager.legionCrossFreightCartReader
a._configDbReader=g.databaseManager.legionCrossFreightConfigReader
a._robGrainRechargeReader=g.databaseManager.legionCrossFreightRobGrainRechargeReader
a._hasInitConfigDBReader=true
end
S[3874]=function(a)
a._enterState=a._dataClass:getActivityState()
a.tabButton:setDefaultSelect(a._switchWidgetTab[1].btn)
a:switchWidgetCallback(1)
end
S[3875]=function(a)
a._input_post:setVisible(true)
a._input_post:setEnabled(true)
a._input_slogan:setEnabled(true)
a._input_slogan:setVisible(true)
end
S[3876]=function(a)
a._pageNavigator:setCurrentPage(a._pageNavigator:getCurrentPage()+10)
a:setPriceStatus(a._data,a._pageNavigator:getCurrentPage())
end
S[3877]=function(a)
a._pageNavigator:setCurrentPage(a._pageNavigator:getCurrentPage()+10)
a:setPriceStatus(a.currentItem,a._pageNavigator:getCurrentPage())
end
S[3878]=function(a)
a._pageNavigator:setCurrentPage(a._pageNavigator:getCurrentPage()-10)
a:setPriceStatus(a._data,a._pageNavigator:getCurrentPage())
end
S[3879]=function(a)
a._pageNavigator:setCurrentPage(a._pageNavigator:getCurrentPage()-10)
a:setPriceStatus(a.currentItem,a._pageNavigator:getCurrentPage())
end
S[3880]=function(a)
a._proxy:funcTip("当前购买记录",a._dataClass._rechargeTime)
local b=a._dataClass:getRechargeDbData()
a._listView:resetData(b)
end
S[3881]=function(a)a.chatComponent=UnifyWorldChatMainComponent:new()a._panel_bottom:addChild(a.chatComponent)a.chatComponent:setPosition(ccp(845,290))end
S[3882]=function(a)a.icon_before1:setVisible(false)a.icon_before2:setVisible(false)a.icon_before3:setVisible(false)a.icon_after:setVisible(false)end
S[3883]=function(a)
a.panel=g.baseJsonUI:new("UI_activity_vipBenefitMenu")
a:addChild(a.panel)
a.ListView_gold=a.panel:getUIByName("ListView_show")
end
S[3884]=function(a)
a.panel=g.baseJsonUI:new("UI_bingfu_handbook_attr")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_attr")
end
S[3885]=function(a)
a.panel=g.baseJsonUI:new("UI_brochure_DetailBg")
a.listView=a.panel:getUIByName("ListView_2")
a.listView:setDirection(1)
end
S[3886]=function(a)
a.panel=g.baseJsonUI:new("UI_collection_attrPreview")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_attr")
end
S[3887]=function(a)
a.panel=g.baseJsonUI:new("UI_godarm_handbook_attr")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_attr")
end
S[3888]=function(a)
a.panel=g.baseJsonUI:new("UI_halidom_show_attr_cell")
a.panel_title=a.panel:getUIByName("Panel_title")
a:addChild(a.panel)
end
S[3889]=function(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_attr")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
S[3890]=function(a)
a.panel=g.baseJsonUI:new("UI_hero_darkGold_attr")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
S[3891]=function(a)
a.panel=g.baseJsonUI:new("UI_hero_purplegold_attr")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
S[3892]=function(a)
a.panel=g.baseJsonUI:new("UI_hunshi_xilian_shuoming")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
S[3893]=function(a)
a.panel=g.baseJsonUI:new("UI_hunyu_xilian_shuoming")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
S[3894]=function(a)
a.panel=g.baseJsonUI:new("UI_jewel_darkGold_attr")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
S[3895]=function(a)
a.panel=g.baseJsonUI:new("UI_jewel_gold_attrs")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
S[3896]=function(a)
a.panel=g.baseJsonUI:new("UI_jewel_purpleGold_attr")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
S[3897]=function(a)
a.panel=g.baseJsonUI:new("UI_mythicalAnimal_handbook_attr")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_attr")
end
S[3898]=function(a)
a.panel=g.baseJsonUI:new("UI_ploy_main_attr_cell")
a.panel_title=a.panel:getUIByName("Panel_title")
a:addChild(a.panel)
end
S[3899]=function(a)
a.selectedItemsMap={}
for b,c in pairs(a.selectedItemsTmpMap)do
a.selectedItemsMap[b]=c
end
a:clearTmpItemMap()
end
S[3900]=function(a)
a:dataTip("退出功能场景，恢复游戏速度")
a._isInScene=false
CCDirector:sharedDirector():getScheduler():setTimeScale(a._gameSpeedOutSide)
a._gameSpeedOutSide=1
end
S[3901]=function(a)
a:removeNoter()
a._listView_buyGet:dispose()
a._listView_dailyGet:dispose()
a.weekCardTimerAdapter:dispose()
super.dispose(a)
end
S[3902]=function(a)
a:removeNoter()
a._proxy:clearWidgetTable(a._tempWidgetTable)
a._tempWidgetTable=nil
a._listView:dispose()
super:dispose()
end
S[3903]=function(a)
g.assetManager:loadRes(baoxiangTX_A)
g.assetManager:loadRes(baoxiangTX)
g.assetManager:loadRes(baoxiangTX_A_1)
g.assetManager:loadRes(baoxiangTX_A_2)
end
S[3904]=function(a)
g.assetManager:removeRes(baoxiangTX_A)
g.assetManager:removeRes(baoxiangTX)
g.assetManager:removeRes(baoxiangTX_A_1)
g.assetManager:removeRes(baoxiangTX_A_2)
end
S[3905]=function(a)
g.mainData.collectionData:bindSetter("info_changed",a.refreshUI,a)
g.mainData.collectionData:bindSetter("info",a.refreshUI,a)
end
S[3906]=function(a)
g.moduleManager.open(g.panelNameConst.ployDetailPanel,{item=a.item,["type"]=0,["is_other_view"]=true})
end
S[3907]=function(a)
super.ctor(a)
a.items={}
a.reward={}
a._proxy=ActNewWeekFundProxy:ins()
a:initLayout()
end
S[3908]=function(a)
super.ctor(a)
a.items={}
a.reward={}
a._proxy=ActSixYearFundProxy:ins()
a:initLayout()
end
S[3909]=function(a)
super.ctor(a)
a.proxy=ActivityVipBenefitProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
S[3910]=function(a)
super.ctor(a)
a.sellMap={}
a.currentSelectedNum=0
a.currentPrice=0
a.currentType=0
a.currentClass=0
end
S[3911]=function(a)
for b,c in ipairs(a._mapCells)do
c:dispose()
c:removeFromParentAndCleanup(true)
c=nil
end
a._mapCells=nil
end
S[3912]=function(a)
if a._armBg then
a._armBg:dispose()
a._armBg:removeFromParentAndCleanup(true)
end
a._armBg=nil
super.dispose(a)
end
S[3913]=function(a)
if a._attrPanel==nil then
a:createAttribute(a._data.dbItem["attr"])
else
a:clearAttrPanel()
a:addAttrPanel()
end
end
S[3914]=function(a)if a._is_animation then return end a._is_animation=true sendNotification(g.noteConst.ARM_ADD_ATT_PLAY_ACTION,true)sendNotification(g.noteConst.ARM_ADD_ATT_VISIBLE,true)end
S[3915]=function(a)
if a._list_adapter then
a._list_adapter:dispose()
a._list_adapter=nil
end
a._panel:removeFromParentAndCleanup(true)
super.dispose(a)
end
S[3916]=function(a)if a._resMap then for b,c in ipairs(a._resMap)do g.assetManager:removeRes(c)end end a._resMap=nil end
S[3917]=function(a)if a._urlMap then for b,c in ipairs(a._urlMap)do g.assetManager:removeRes(c)end end a._urlMap=nil end
S[3918]=function(a)
if a.armature then
a.armature:dispose()
a.armature:removeFromParentAndCleanup(true)
a.armature=nil
end
super.clearData(a)
end
S[3919]=function(a)
if a.armature then
a.armature:dispose()
a.armature:removeFromParentAndCleanup(true)
a.armature=nil
end
super.dispose(a)
end
S[3920]=function(a)
if a.armature then
a.armature:dispose()
a.armature:removeFromParentAndCleanup(true)
end
a.armature=nil
super.dispose(a)
end
S[3921]=function(a)
if a.armature_tubiao then return end
a.armature_tubiao=UIEffectUtil:playArmature("effect_icon",nil,ccp(0,0),0,a.panel_icon_effect)
end
S[3922]=function(a)
if not a._jiban_items then
return
end
for b,c in pairs(a._jiban_items)do
c:removeFromParentAndCleanup(true)
end
a._jiban_items=nil
end
S[3923]=function(a)
if not tolua.isnull(a.cell_attrs)then
a.cell_attrs:dispose()
a.cell_attrs:removeFromParentAndCleanup(true)
a.cell_attrs=nil
end
end
S[3924]=function(a)if not tolua.isnull(a.heroSprite)then a.heroSprite:dispose()a.heroSprite:removeFromParentAndCleanup(true)a.heroSprite=nil end end
S[3925]=function(a)local b=a._bgImg b:setScale(0.5)g.uiEffectUtil:playScaleTo2(b,0.5,1.1,1,1,6,8)end
S[3926]=function(a)
local b=a._inputBox:getText()
local c=function()
a:close()
end
a._proxy:sendSetQQ(b,c)
end
S[3927]=function(a)
local b=a:getDbConfigData()
local c=a:getTimeByDbTime(string.format("%06d",b.close_time))
return c+b.close_duringtime
end
S[3928]=function(a)
local b=g.mainData.collectionData:refreshFashionRp()
if not a._leftRed then
a._leftRed=b
end
a._image_red_shizhuang:setVisible(b)
end
S[3929]=function(a)
local b=g.mainData.collectionData:refreshGodAnimalRp()
if not a._leftRed then
a._leftRed=b
end
a._image_red_godanimal:setVisible(b)
end
S[3930]=function(a)
local b=g.mainData.collectionData:refreshHalidomRp()
if not a._leftRed then
a._leftRed=b
end
a._image_godArmRed:setVisible(b)
end
S[3931]=function(a)
local b=g.timeUtil:getDateByTime(g.timeManager:getServerTime())
return tostring(b.year)..b.month..b.day
end
S[3932]=function(a)
local b=0
for c,d in pairs(a._taskRecord)do
if d.status>1 then
b=b+1
end
end
return b
end
S[3933]=function(a)local b=0 for c,d in pairs(a.partner)do if(d~=0)then b=b+1 end end return b end
S[3934]=function(a)local b=0 for c,d in pairs(a.position)do if(d~=0)then b=b+1 end end return b end
S[3935]=function(a)local b={}b.Button_wash=58 b.Button_cancel=58 b.Button_replace=58 b.Button_lock=58 b.Button_attrchange=58 return b end
S[3936]=function(a)local b={}b.LISTVIEW_LEN=150 b.LISTVIEW_GAP=3 b.BaseSweepItem=require"game.modules.dota.dotaElite.DotaEliteSweepItem"b.BaseSweepTotleItem=require"game.modules.dota.dotaElite.DotaEliteSweepItem"a.const=b end
S[3937]=function(a)local b={}b.LISTVIEW_LEN=150 b.LISTVIEW_GAP=3 b.BaseSweepItem=require"game.modules.dota.purgatory.DotaPurgatorySweepItem"b.BaseSweepTotleItem=require"game.modules.dota.purgatory.DotaPurgatorySweepItem"a.const=b end
S[3938]=function(a)local b={}for c,d in pairs(a.skinMapNew or{})do table.insert(b,d)end return#b end
S[3939]=function(a)local b={}for c=1,SLOT_NUM do local d=string.format("Image_hunshi_slot%s",c)b[d]=57 end return b end
S[3940]=function(a)local b={}for c=1,SLOT_NUM do local d=string.format("Image_hunyu_slot%s",c)b[d]=57 end return b end
S[3941]=function(a)local b={}for c=1,SLOT_NUM do local d=string.format("Image_slot%s",c)b[d]=57 end return b end
S[3942]=function(a)local b={}for c=1,SLOT_NUM do local d=string.format("Image_spirit%s",c)b[d]=57 end return b end
S[3943]=function(a)
local b={}
for c=1,3 do
b["Button_zhankuang"..c]=function()a:_btnZhankuang(c)end
end
return b
end
S[3944]=function(a)
local b={}
for c=1,7 do
b["Button_zhankuang"..c]=function()a:_btnZhankuang(c)end
end
return b
end
S[3945]=function(a,b)
a.dto.fightReport=b["fightReport"]
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=a.dto})
end
S[3946]=function(a,b)
a.dto.fightReport=b["fightReport"]
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=a.dto})
end
S[3947]=function(a,b)
a.dto.fightReport=b["fightReport"]
g.moduleManager.open(g.panelNameConst_TM.copyFailPanel,{dto=a.dto})
end
S[3948]=function(a,b)
a.isShowChoose=b
a.Image_choose:setVisible(b)
a.Button_open:setVisible(not b)
a.Button_close:setVisible(b)
end
S[3949]=function(a,b)a.network.mToken="0"a.login_result=a.network:connect(b.ip,b.port)a:login()end
S[3950]=function(a,b)a.queue=nil if b then a.queue=CircularQueue:new()a.queue:init(b,a.item)end end
S[3951]=function(a,b)for c,d in ipairs(b.record.colorGold_gift)do if a:isCanAddColorGoldGift(b,d)then return true end end return false end
S[3952]=function(a,b)for c,d in ipairs(b.record.gildGold_gift)do if a:isCanAddGildGoldGift(b,d)then return true end end return false end
S[3953]=function(a,b)for c,d in ipairs(b.record.trayGold_gift)do if a:isCanAddTrayGoldGift(b,d)then return true end end return false end
S[3954]=function(a,b)
for c,d in pairs(a._allUserList)do
if(d==b)then
table.remove(b,c)
return
end
end
end
S[3955]=function(a,b)for c=1,6 do local d=a[string.format("select_%s",c)]d:setVisible(c==b)end end
S[3956]=function(a,b)
if a._isSelect then
return
end
if a._callBack and type(a._callBack)=="function"then
a._callBack(a.data)
end
end
S[3957]=function(a,b)
if b~=nil and type(b)=="number"then
a._curPage=b
end
a._proxy:getRankListRequest(a._curPage,5)
end
S[3958]=function(a,b)
local c=a._entityBatchManager:getAllEntities()
for d,e in pairs(c)do
if e then
e:refreshInfoUI()
end
end
end
S[3959]=function(a,b)
local c=a[string.format("slot_%s",b)]
if(c:isOpen())then
a.onTouchPosition(b)
end
end
S[3960]=function(a,b,c)
a.builderEffectCpt:onMapScaling(b,c)
sendNotification(g.superMapConst.CC_NOTE_MAP_SCALE,{oldSca=b,newSca=c})
end
S[3961]=function(a,b,c)super.ctor(a,b)a.initData=c a:loadRes()a:initPanel()a:setBlackBg()end
S[3962]=function(a,b,c)
if b==1 then
a:getRankUserData(c)
elseif b==2 then
a:getRankResultData(c)
elseif b==3 then
end
end
S[3963]=function(a,b,c)
if c==TOUCH_EVENT_ENDED and a.proxy.tabIndex~=a.data then
sendNotification(g.noteConst.RANKLIST_SELECT_TAB,a.data)
end
end
S[3964]=function(a,b,c)local d=0 for e,f in ipairs(b)do if f<=c then d=d+1 end end return d end
S[3965]=function(a,b,c)local d={}for e=b,c do d[e]=a.heroInfo:getLevelTotalExp(e)end return d end
S[3966]=function(a,b,c)local d={}for e=b,c do d[e]=a.item:getLevelTotalExp(e)end return d end
S[3967]=function(a,b,c,d)
if not d then
return
end
local e=a:getAttackInfoByCity(b,c)
if e then
return e[d]
end
end
S[3968]=function(a,b,c,d,e,f,g)SuperMapUtil:dealPathPn(a._map,b,c,d,e,f,g)end
S[3969]=function(a)
a._heroDto=nil
if(a.item)then
a.item:dispose()
a.item:removeFromParentAndCleanup(true)
a.item=nil
end
end
S[3970]=function(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listview,nil,136,2,BagConsts.ROW_HAS_NUM,460,2)end
S[3971]=function(a)
a._proxy=YanWuProxy:ins()
a.panel=g.baseJsonUI:new("UI_yanwu_mainItem")
a.listView=a.panel:getUIByName("ListView_info")
end
S[3972]=function(a)
a.mToken="0"
a.mOffset=0
a.mId=1
a.mContext={}
a._timestamp_map={}
a.log_print={}
end
S[3973]=function(a)
a.proxy:setUpdateListFun(nil)
a.proxy=nil
a._listViewAdapter:dispose()
a._timeLblAdapter:dispose()
super.dispose(a)
end
S[3974]=function(a)
a:clearTimer()
if HAS_MOTION then
a._timerId=g.timerManager:addTimer(a._timeGap,function()a:_onTimer()end)
end
end
S[3975]=function(a)
a:removeHeadImage()
if a._note_head_icon and hasNotification(a._note_head_icon,a)then
removeNotification(a._note_head_icon,a)
end
a._note_head_icon=nil
end
S[3976]=function(a)
a:removeNoter()
a._myRankWidgetTab=nil
a._scoreWidgetTab=nil
a:clearWidgetTable(a._iconTable)
a._iconTable=nil
super:dispose()
end
S[3977]=function(a)
a:removeUserHead()
if a._note_head_icon and hasNotification(a._note_head_icon,a)then
removeNotification(a._note_head_icon,a)
end
a._note_head_icon=nil
end
S[3978]=function(a)
a:stopAllActions()
a:removeNoter()
if a.cartSpine then
a.cartSpine:dispose()
a.cartSpine=nil
end
super:dispose()
end
S[3979]=function(a)
a:updateTimeInfo()
local b=g.timeManager:getServerTime()
local c=a.beginAccTime+a.maxAccTime-b
a:addTime(c)
end
S[3980]=function(a)g.guideManager:unregister(a)a.progressBarAdapter:dispose()a:removeRes()a:removeNote()a.panel:removeFromParentAndCleanup(true)end
S[3981]=function(a)
for b,c in pairs(a._taskRecord)do
if c.status==2 then
Logger.showTrace(">>>>>>>>>>>>红点判断 任务奖励未领取："..b)
return true
end
end
return false
end
S[3982]=function(a)
for b,c in pairs(a.effectNodes)do
if c then
c:dispose()
c:removeFromParentAndCleanup(true)
end
end
a.effectNodes=nil
end
S[3983]=function(a)
for b,c in pairs(a.itemInfoNodes)do
if c then
c:dispose()
c:removeFromParentAndCleanup(true)
end
end
a.itemInfoNodes=nil
end
S[3984]=function(a)
if a._armature and a._armature.getParent and a._armature:getParent()then
a._armature:removeFromParentAndCleanup(true)
a._armature=nil
end
end
S[3985]=function(a)
if a._cells then
for b,c in ipairs(a._cells)do
if c then c:dispose()end
end
a._cells=nil
end
end
S[3986]=function(a)
if a.data.attr_id then
a:setQualityColor()
a:setDesc()
else
a:setDesc(true)
end
a.image_xuanzhong:setVisible(false)
end
S[3987]=function(a)
if a.proxy.bindableData.open==false then
return
end
a:_initLayout()
a:init()
a:_initLastTimer()
a:_initRefreshTime()
end
S[3988]=function(a)
if a.proxy.currentSelectItemTid==a._data.dbItem.id then
a.effectSprite:setVisible(true)
else
a.effectSprite:setVisible(false)
end
end
S[3989]=function(a)
if a.setTitle then
a:setTitle()
end
if a.setBuyTimes then
a:setBuyTimes()
end
if a.setDes then
a:setDes()
end
end
S[3990]=function(a)
if g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_GOD)==true then
return
end
if(a.godArmMainPanel)then
a.godArmMainPanel:sendRemoveArm()
end
end
S[3991]=function(a)if not a.proxy:singleChallengeIsOpen()then g.alertSuspend:showAlert(lang"translate_3004")return end g.moduleManager.open(g.panelNameConst.unifyWorldSingleCombatPanel)end
S[3992]=function(a)
if not(tolua.isnull(a.godAnimalItemIcon))then
a.godAnimalItemIcon:removeFromParentAndCleanup(true)
a.godAnimalItemIcon=nil
end
super.dispose(a)
end
S[3993]=function(a)
if(a._hero_armature)then
a._hero_armature:dispose()
a._hero_armature:removeFromParentAndCleanup(true)
a._hero_armature=nil
end
a._hero_motion_id=nil
end
S[3994]=function(a)
local b=CCArmature:create("fubenjian")
local c=b:getAnimation()
c:play("fubenjian",-1,-1,1)
return b
end
S[3995]=function(a)
local b=a._info_data["qq"]
if b then
a._lb_qq:setText(b)
else
a._lb_qq:setText(lang("legion_not_set"))
end
end
S[3996]=function(a)
local b=a:getExpData()
for c,d in ipairs(b)do
if d.value<d.max then
return false
end
end
return true
end
S[3997]=function(a)
local b=g.classicsWarRedTree:getState(g.redDotNodeConst.RED_CLASSICSWAR)
if b==g.redDotNodeConst.REDDOT_TYPE_NIL or b==nil then
return false
end
return true
end
S[3998]=function(a)
local b=g.mainData.worldChampionData:getCruStateDto()
a._proxy:updateFightInfo(b.state,function()a:_refreshPanel(true)end)
end
S[3999]=function(a)local b={}b.Button_advance=function()a:_lvUpHandler()end b.Button_tishi=function()a:_tipsHandler()end return b end
S[4000]=function(a)local b={}b.Button_back=function()a:close()end b.Button_add=function()a:add()end return b end
S[4001]=function(a)
local b={}
b.Button_check=function()a:_btnCheck()end
b.Panel_click=function()a:_btnChallenge()end
return b
end
S[4002]=function(a)local b={}b.Button_refine_one=function()a:onAdvanceBtnHandler()end b.Button_refine_five=function()a:onAdvanceTimesBtnHandler()end return b end
S[4003]=function(a)
local b={}
b["Button_xiangqing"]=function(...)g.moduleManager.open(g.panelNameConst.superMapFightReportPersonPanel,a.data)end
return b
end
S[4004]=function(a)local b={}for c,d in pairs(a.proxy.selectedItemsMap)do table.insert(b,c)end return#b>0 end
S[4005]=function(a)
local b={}
if(a["price2"]and a["price2Id"])then
b[a["price2Id"]]=a["price2"]
end
return b
end
S[4006]=function(a)
local b="UI_shenqibaoshixiangqianiTX_baodian"
g.uiEffectUtil:playArmatureOnce(b,b,ccp(0,0),1,a.panel_effect_up)
AudioEngine.playEffectByID(511)
end
S[4007]=function(a)
return{
["Button_confirm"]=function(...)a:confirmHandler()end,
["Button_cancel"]=function(...)a:closeHandler()end,
}
end
S[4008]=function(a,b)
a.Label_time:setText(b.."s")
a.ProgressBar_bar:setPercent(100)
a.Panel_pickUp_progressBar:setVisible(true)
a:addTimer()
end
S[4009]=function(a,b)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_list,ActivityListBtnCell,90,0,1,90,0)
end
S[4010]=function(a,b)a.attrMap={}for c,d in ipairs(b)do a.attrMap[d[1]]=d[2]end end
S[4011]=function(a,b)
a:closeTimer()
local c=function()a:onTime()end
a.timeId=g.timerManager:addTimer(b,c)
end
S[4012]=function(a,b)
super.ctor(a,b)
a:setSize(CCSize(100,150))
a:setTouchEnabled(true)
a:setStatus(false)
end
S[4013]=function(a,b)
if a["_levelUpExpConfig_"..b]==nil then
a["_levelUpExpConfig_"..b]=a:getRowById(b)
end
return a["_levelUpExpConfig_"..b]
end
S[4014]=function(a,b)
if b.isNpc then
return
end
FormationProxy:ins():sendGetOtherPositionInfoByMethod(g.netConst.CS_CONTEST_GETBATTLEDATA,{b.serverId,b.pid})
end
S[4015]=function(a,b)
if b>1 then
a.lblIconNum:setText(b)
a.lblIconNum:setVisible(true)
else
a.lblIconNum:setVisible(false)
end
end
S[4016]=function(a,b)
if not b then return end
for c,d in pairs(a:getGreatSeals())do
if d.formationPos==b then
return d
end
end
end
S[4017]=function(a,b)local c=a.itemList[b]g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=c})end
S[4018]=function(a,b)local c=a:getGuideArm(b)g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=c})end
S[4019]=function(a,b)
local c=b.data
if a.rpNodes[c["key"]]then
a.rpNodes[c["key"]]:clearState()
end
end
S[4020]=function(a,b)
local c=nil
for d,e in ipairsByKey(a.giftMap_strength)do
if b>=d then
c=e
else
return c
end
end
return c
end
S[4021]=function(a,b)
local c=86400
local d=g.timeManager:getServerTime()
local e=g.timeUtil:getToday0AmTimeStamp(d)
return e+b*c
end
S[4022]=function(a,b)
local c={}
for d,e in pairs(a:getBagMapByBagType(b))do
table.insert(c,e)
end
return c
end
S[4023]=function(a,b)
local c={}
local d=a:getTidByHeroId(b);
if d then
c=a:getDirectInfoById(d)
return c
end
return c
end
S[4024]=function(a,b,c)
super.ctor(a,b)
if not c then
Logger.showFatal("未传说明数据")
end
a.initData=c
a:_initLayout()
end
S[4025]=function(a,b,c)super.ctor(a,b,c)a._callback=c.callback a._index=c.index a:_initLayout()end
S[4026]=function(a,b,c)
super.ctor(a,b,c)
a._proxy=LegionCopyProxy:ins()
a._chapter_id=c
a:dataReady()
end
S[4027]=function(a,b,c)super.setData(a,b)a.index=c a.data=b a.lb_page:setText(tostring(c))end
S[4028]=function(a,b,c)
super.setData(a,b,c)
a._data=g.mainData.greatSealData.greatSealMap[b]
a:setStatus()
end
S[4029]=function(a,b,c)
if b and next(b)then
sendNotification(g.noteConst.REFINERY_SHOW,{type=DecomposeConst.BUTTON_REFINERY_YANWU,reward=b})
end
end
S[4030]=function(a,b,c,d)a._data=b local e=a.index a.index=c a._is_add_all=d a:updateLayout(e)end
S[4031]=function(a,b,c,d)if b and c and d then if b and b[c]and b[c][d]then return true end end end
S[4032]=function(a,...)
super.ctor(a,...)
a._jsonUI=nil
a._copyId=nil
g.assetManager:loadRes("common/fubenrenchuxianTX")
a:_initLayout()
end
S[4033]=function(a)
EnFestivalProxy=require("game.modules.activity.EnFestivalProxy")
g.bindableDataChecker:checkDataAvialable(
function()EnFestivalProxy:ins():openMillionQuizPanel()end,
{g.mainData.millionQuizData}
)
end
S[4034]=function(a)
a._cur_raffle_id=nil
a._list_datas=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
super.dispose(a)
end
S[4035]=function(a)
a._listViewAdapter:resetData(a.proxy:getGoodItemsByType(g.shopConst.GOODSITEM))
a.shopFlag=false
a:_startMotion(a._listViewAdapter,0.06)
end
S[4036]=function(a)
a._proxy=nil
a._type=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
super.dispose(a)
end
S[4037]=function(a)
a._proxy=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._des_array=nil
super.dispose(a)
end
S[4038]=function(a)
a._proxy=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a:removeNoter()
super.dispose(a)
end
S[4039]=function(a)
a._type=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a:removeNoter()
super.dispose(a)
end
S[4040]=function(a)
a._user_data=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._proxy=nil
super.dispose(a)
end
S[4041]=function(a)
a.index=1
a.proxy=FormationProxy:ins()
a:regNote()
a:loadEffect()
a:initLayout()
a:update()
end
S[4042]=function(a)a.panel=g.baseJsonUI:new"UI_clanContend_win_tishi"a:addChild(a.panel)a:initWidgetVariables(a.panel)a.Image_bg:setVisible(false)end
S[4043]=function(a)
a.panel=nil
if a._timeLblAdapter then
a._timeLblAdapter:dispose()
a._timeLblAdapter=nil
end
a:removeBindable()
super.dispose(a)
end
S[4044]=function(a)a.panel_grow:setVisible(false)a:clearHeroStatusBar()a.panel_attr:setVisible(true)a.selected=false a.img_arrow:setRotation(0)end
S[4045]=function(a)
a.proxy=nil
a:closeItems()
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
super.dispose(a)
end
S[4046]=function(a)
a:_removeNoter()
a:removeRes()
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
super.dispose(a)
end
S[4047]=function(a)
a:clearCellAttrs()
a.cell_attrs=PloyStrengthAttrs:new(#a.item["dbItem"]["base_ids"])
a.listViewAttr:pushBackCustomItem(a.cell_attrs)
end
S[4048]=function(a)
a:clearSceneArmature()
g.assetManager:removeRes(COPY_SWORD_ARMATURE_URL)
a:clearAllPoints()
a._chapterId=nil
a._pointContainer=nil
super.dispose(a)
end
S[4049]=function(a)
a:removeItem()
a.collectionAttrDetailItemAttr=CollectionAttrDetailItemAttr:new()
a.collectionAttrDetailItemAttr:setData(a.data)
a.listView:pushBackCustomItem(a.collectionAttrDetailItemAttr)
end
S[4050]=function(a)
a:removeNote()
a:disposePanel()
if a.arbrochureBgmBg then
a.arbrochureBgmBg:dispose()
a.arbrochureBgmBg=nil
end
super.dispose(a)
end
S[4051]=function(a)
a:removeNote()
a:removeHeroArmature()
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
super.dispose(a)
end
S[4052]=function(a)
a:removeNote()
a:removeRes()
if a.actTimer then
a.actTimer:dispose()
a.actTimer=nil
end
super.dispose(a)
end
S[4053]=function(a)
a:removeNoter()
a:removeRes()
if a._listViewAdapter then
a._listViewAdapter:dispose()
a._listViewAdapter=nil
end
super.dispose(a)
end
S[4054]=function(a)a:removeNoter()if a.mainLVA then a.mainLVA:dispose()end a.mainLVA=nil a.panel=nil super.clear(a)end
S[4055]=function(a)
a:setBuyTimesStatus()
a:setBuyLimitStatus()
if a.icon then
a.icon:setIconInfoByTb(a._data.rewardFormat,a:getTip())
end
end
S[4056]=function(a)
g.assetManager:loadRes(string.format("%s%s",ARM_PATH,"robGrainCart_single"))
g.assetManager:loadRes(string.format("%s%s",ARM_PATH,"robGrainCart_more"))
end
S[4057]=function(a)
g.assetManager:removeRes(string.format("%s%s",ARM_PATH,"robGrainCart_single"))
g.assetManager:removeRes(string.format("%s%s",ARM_PATH,"robGrainCart_more"))
end
S[4058]=function(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_GOLD_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_SHOP_GOLD_REFRESH,a._refresh,a)
end
S[4059]=function(a)
super._addNoter(a)
regNotification(g.shopConst.NOTE_SHOP_TOWER_BUY,a._buy,a)
regNotification(g.shopConst.NOTE_SHOP_TOWER_REFRESH,a._refresh,a)
end
S[4060]=function(a)
super.ctor(a)
a._proxy=CleanBattleBossProxy:ins()
a._dataClass=g.mainData.cleanBattleBossData
a._headIcon=nil
a:initCellUI()
end
S[4061]=function(a)
super.ctor(a)
a._proxy=CleanBattleBossProxy:ins()
a._dataClass=g.mainData.cleanBattleBossData
a._type=0
a:initCellUI()
end
S[4062]=function(a)
super.ctor(a)
a.network=SuperMapNetwork:ins()
a.isAutoBattle=false
a.configReader=g.databaseManager.clanContendReader:getRowById(1)
end
S[4063]=function(a)for b=1,10 do local c=a.dataInfoArray[b].rewards if g.util:checkBagsFullByRewards(c)then return true end end return false end
S[4064]=function(a)
if a._drawSoundId then
AudioEngine.stopEffect(a._drawSoundId)
end
g.moduleManager.open(g.panelNameConst.heroInfoTips,{hid=a.cur_hero_tid})
end
S[4065]=function(a)
if a._effect_util then
a._effect_util:dispose()
a._effect_util=nil
end
a.proxy=nil
a.currentData=nil
super.dispose(a)
end
S[4066]=function(a)
if a._isAotoWash then
a._button_auto:setTitleText(lang("translate_3910"))
a._button_auto:stopAllActions()
a._isAotoWash=false
a._autoWashCb=nil
end
end
S[4067]=function(a)
if a._is_max_num then
g.alertSuspend:showAlert(lang("legion_max_number_tip"))
else
a._proxy:doApply(a._data,a,a.applyCallBack)
end
end
S[4068]=function(a)if a._is_play_effect then return end if not a._lst_send_success or not a._bag_is_update then return end a._proxy:sendArmUpgradeLevelRequest(a._arm,a._multimes_times)end
S[4069]=function(a)
if a._is_play_effect then
return
end
if(a.queue)then
a.queue.currentItem=a.queue.currentItem["next"]
a:touchChangePloy()
end
end
S[4070]=function(a)
if a._is_play_effect then
return
end
if(a.queue)then
a.queue.currentItem=a.queue.currentItem["pre"]
a:touchChangePloy()
end
end
S[4071]=function(a)
if a._list_apapter then
a._list_apapter:dispose()
end
a._list_apapter=nil
a._recharge_id=nil
a._proxy=nil
super.dispose(a)
end
S[4072]=function(a)
if a._usersData then return a._usersData end
if g.mainData and g.mainData.superMapMapFodderData then
return g.mainData.superMapMapFodderData:getUserData()
end
return nil
end
S[4073]=function(a)if a.proxy:isCanTransferWash(a.heroInfo,true)==false then return end g.moduleManager.open(g.panelNameConst.heroAttrTranslatePanel,a.heroInfo)end
S[4074]=function(a)if a.swordArmature==nil then a.swordArmature=a:createSwordArmature()a:addNode(a.swordArmature)a.swordArmature:setPositionY(165)else end end
S[4075]=function(a)if a.timer~=nil then g.timerManager:removeTimer(a.timer)a.timer=nil end a:removeHeadNote()a:removeFromParentAndCleanup(true)end
S[4076]=function(a)if not a._numLbl then return end local b=g.mainData.bagData:getNumByTempId(a._data[2])a._numLbl:setText(b)end
S[4077]=function(a)
if not a._sub_panel_data then
return
end
for b,c in pairs(a._sub_panel_data)do
c:dispose()
c=nil
end
a._sub_panel_data=nil
end
S[4078]=function(a)
if not a._swordArmature then
a._swordArmature=a:createSwordArmature()
a._chapterBgImg:addNode(a._swordArmature)
a._swordArmature:setPositionY(210)
end
end
S[4079]=function(a)
if not a._swordArmature then
a._swordArmature=a:createSwordArmature()
a._nameBgImg:addNode(a._swordArmature)
a._swordArmature:setPositionY(210)
end
end
S[4080]=function(a)
if(a.armature)then
a.armature:dispose()
if a.armature then
a.armature:removeFromParentAndCleanup(true)
end
a.armature=nil
end
end
S[4081]=function(a)
if(a.heroInfo["quality"]>=5)then
g.moduleManager.open(g.panelNameConst.heroAwakePanel,a.heroInfo)
a:close()
end
end
S[4082]=function(a)
if(a.playerTitle)then
a.playerTitle:dispose()
if a.playerTitle then
a.playerTitle:removeFromParentAndCleanup(true)
end
a.playerTitle=nil
end
end
S[4083]=function(a)
if(a.spine)then
a.spine:dispose()
if a.spine then
a.spine:removeFromParentAndCleanup(true)
end
a.spine=nil
end
end
S[4084]=function(a)local b=a._arm.progress_attrMap local c=a:getNeedAttData(b)or{}if a._list_att_adapter then a._list_att_adapter:resetData(c)end end
S[4085]=function(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("ActivityBackGiftCell")
if b~=nil then
return b
end
b=ActivityBackItemCell:new()
b:setCellType("ActivityBackGiftCell")
return b
end
S[4086]=function(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("RechargeItem")
if b~=nil then
return b
end
b=RechargeItem:new()
b:setCellType("RechargeItem")
return b
end
S[4087]=function(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("RewardCell")
if b~=nil then
return b
end
b=RewardCell:new()
b:setCellType("RewardCell")
return b
end
S[4088]=function(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("RewardItem")
if b~=nil then
return b
end
b=RewardItem:new()
b:setCellType("RewardItem")
return b
end
S[4089]=function(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("RewardPreviewCell")
if b~=nil then
return b
end
b=RewardPreviewCell:new()
b:setCellType("RewardPreviewCell")
return b
end
S[4090]=function(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("RewardPreviewCell2")
if b~=nil then
return b
end
b=RewardPreviewCell2:new()
b:setCellType("RewardPreviewCell2")
return b
end
S[4091]=function(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("SuperMapClickBuildingBattleCell")
if b~=nil then
return b
end
b=SuperMapClickBuildingBattleCell:new()
b:setCellType("SuperMapClickBuildingBattleCell")
return b
end
S[4092]=function(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("SuperMapClickBuildingInfoCell")
if b~=nil then
return b
end
b=SuperMapClickBuildingInfoCell:new()
b:setCellType("SuperMapClickBuildingInfoCell")
return b
end
S[4093]=function(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("SuperMapEnemyAttackCell")
if b~=nil then
return b
end
b=SuperMapEnemyAttackCell:new()
b:setCellType("SuperMapEnemyAttackCell")
return b
end
S[4094]=function(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("SuperMapFightReportPersonCell")
if b~=nil then
return b
end
b=SuperMapFightReportPersonCell:new()
b:setCellType("SuperMapFightReportPersonCell")
return b
end
S[4095]=function(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("SuperMapFightReportTeamCell")
if b~=nil then
return b
end
b=SuperMapFightReportTeamCell:new()
b:setCellType("SuperMapFightReportTeamCell")
return b
end
S[4096]=function(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("SuperMapRewardViewCell")
if b~=nil then
return b
end
b=SuperMapRewardViewCell:new()
b:setCellType("SuperMapRewardViewCell")
return b
end
S[4097]=function(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("SuperMapRewardViewItemCell")
if b~=nil then
return b
end
b=SuperMapRewardViewItemCell:new()
b:setCellType("SuperMapRewardViewItemCell")
return b
end
S[4098]=function(a)
local b=a._listViewAdapter:getCellByCellTypeFromPool("SuperMapTaskCell")
if b~=nil then
return b
end
b=SuperMapTaskCell:new()
b:setCellType("SuperMapTaskCell")
return b
end
S[4099]=function(a)
local b=a._listViewUserAdapter:getCellByCellTypeFromPool("RewardCell")
if b~=nil then
return b
end
b=RewardCell:new()
b:setCellType("RewardCell")
return b
end
S[4100]=function(a)
local b=a.attack_listViewAdapter:getCellByCellTypeFromPool("attackList")
if b~=nil then
return b
end
b=SuperMapClickBuildingCell_2:new()
b:setCellType("attackList")
return b
end
S[4101]=function(a)
local b=a.defense_listViewAdapter:getCellByCellTypeFromPool("defenseList")
if b~=nil then
return b
end
b=SuperMapClickBuildingCell_2:new()
b:setCellType("defenseList")
return b
end
S[4102]=function(a)
local b=a.fight_listViewAdapter:getCellByCellTypeFromPool("fightList")
if b~=nil then
return b
end
b=SuperMapClickBuildingCell_1:new()
b:setCellType("fightList")
return b
end
S[4103]=function(a)
local b=a.listViewAdapter:getCellByCellTypeFromPool("HeroDressBookGiftCell")
if b~=nil then
return b
end
b=HeroDressBookGiftCell:new()
b:setCellType("HeroDressBookGiftCell")
return b
end
S[4104]=function(a)
local b=a:getOpenServerDay()
local c=g.databaseManager.activityOpenCarnival:getRowById(1)
if b>c["reward_end_time"]then
return false
end
return true
end
S[4105]=function(a)
local b=a:getPeriod()
if b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_NORMAL or b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_FIGHT then
return true
end
return false
end
S[4106]=function(a)
local b=g.databaseManager.currentConfigReader:getConfig()
a._arm_need_user_level=b["redArm_evolve"][1]
a._arm_master_star_level=b["redArm_evolve"][2]
end
S[4107]=function(a)
local b=110
for c,d in ipairs(a._config["price_cd"])do
if b<=d[1]then
return d[2]
end
end
end
S[4108]=function(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_change=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_discharge=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[4109]=function(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_change1=g.soundConst.SOUND_CHANGE_PAGE_BTN b.Button_change2=g.soundConst.SOUND_CHANGE_PAGE_BTN return b end
S[4110]=function(a)local b={}b.Button_fight=g.soundConst.SOUND_TX_UI_FUBEN b.Button_sweep1=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_sweep=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[4111]=function(a)
local b={}
for c=1,13 do
b["Image_skill"..c.."icon"]=function()
a:onIcon(c)
end
end
return b
end
S[4112]=function(a)
local b={}
for c=1,17 do
b["Image_skill"..c.."icon"]=function()
a:onIcon(c)
end
end
return b
end
S[4113]=function(a)local b="baowuhecheng_guangqiu_1"local c=CCArmature:create(b)c.name=b local d=c:getAnimation()d:play(b)return c end
S[4114]=function(a,b)
a._confirmBtn:setVisible(b)
a.openBox:setVisible(b)
a.panel_again:setVisible(b)
a.panel_have:setVisible(b)
end
S[4115]=function(a,b)a.currentSelectedButton=b if a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_HERO then a.img_note:setVisible(true)else a.img_note:setVisible(false)end end
S[4116]=function(a,b)
a.heroInfo=b["heroInfo"]
a.attr_before=b["attr_before"]
a.attr_after=b["attr_after"]
a.rank_before=b["rank_before"]
end
S[4117]=function(a,b)a.queue=nil if(b)then a.queue=CircularQueue:new()a.queue:init(b,a.item)end end
S[4118]=function(a,b)
g.network:sendMsg(a:rebornArmMethodName(),function(b,c)a:onRebornArmInterFace(b,c)end,{b})
end
S[4119]=function(a,b)
g.network:sendMsg(a:rebornAwakeMethodName(),function(b,c)a:onRebornAwakeInterFace(b,c)end,{b})
end
S[4120]=function(a,b)
g.network:sendMsg(a:rebornGodAnimalMethodName(),function(b,c)a:onRebornGodAnimalInterFace(b,c)end,{b})
end
S[4121]=function(a,b)
g.network:sendMsg(a:rebornGodMethodName(),function(b,c)a:onRebornGodInterFace(b,c)end,{b})
end
S[4122]=function(a,b)
g.network:sendMsg(a:rebornPetMethodName(),function(b,c)a:onRebornPetInterFace(b,c)end,{b})
end
S[4123]=function(a,b)
g.network:sendMsg(a:rebornTreasueMethodName(),function(b,c)a:onRebornTreasureInterFace(b,c)end,{b})
end
S[4124]=function(a,b)
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_JIUGUANG,isShow=b})
sendNotification(g.noteConst.NOTE_RAFFLE_RED_POINT,nil)
end
S[4125]=function(a,b)
super.ctor(a,b)
a.data=b
a.proxy=FirstRideProxy:ins()
a:_addNote()
a:initlayout()
end
S[4126]=function(a,b)
table.sort(b,function(a,b)
if a.arrange_priority~=b.arrange_priority then
return a.arrange_priority<b.arrange_priority
end
end)
end
S[4127]=function(a,b)
table.sort(b,function(a,b)
if a.damage~=b.damage then
return a.damage>b.damage
end
end
)
end
S[4128]=function(a,b)
for c,d in ipairs(a.chooseWidget)do
if c~=b then
d:setVisible(false)
else
d:setVisible(true)
end
end
end
S[4129]=function(a,b)
for c,d in pairs(a.menuTab or{})do
if d["dto"]["nodeId"]==b then
return d
end
end
return nil
end
S[4130]=function(a,b)
if a.builderData then
a.builderData:dispose()
a.builderData=nil
end
a.builderData=SuperMapItemsData:new({buildInfo=b})
end
S[4131]=function(a,b)
if(b)then
return ccc3(g.colorConst.getRGB(g.colorConst.color_52f91e))
else
return ccc3(0xec,0xd7,0xb7)
end
end
S[4132]=function(a,b)
if(b["data"])then
if a.playAction then
a:playAction()
end
else
if a.stopLabelAction then
a:stopLabelAction()
end
end
end
S[4133]=function(a,b)local c=a._totalData local d=DiscoverSweepDto:new()for e,f in pairs(c)do d=d+f end return d end
S[4134]=function(a,b)local c=function(b)if b=="fail"then a:fail()end end a.proxy:normalAttackResult(c,{},false)end
S[4135]=function(a,b,c)super.ctor(a,b)a.data=c a:initPanel()a:showItems(c)a:showCost(c)end
S[4136]=function(a,b,c)super.setData(a,b,c)a._data=b a._index=c a:updateCell()a:setUserHead()end
S[4137]=function(a,b,c)if not b then return end local d=a.panel:getUIByName(string.format("Image_close%d",b))d:setVisible(c)end
S[4138]=function(a,b,c)local d=function()end local e=function()end a:centerTile(b,5,d,e,true,c)end
S[4139]=function(a,b,c,d)
super.initData(a,b,c,d)
a:_init()
a:initBaseData(false)
a:_calculateAttr()
end
S[4140]=function(a,b,c,d)
if a:checkIsHaveData(a._kill_data,b,c)then
return a._kill_data[b][c][d]
end
end
S[4141]=function(a,b,c,d)
if a:checkIsHaveData(a._streak_data,b,c)then
return a._streak_data[b][c][d]
end
end
S[4142]=function(a,b,c,d)local e=a.entities[b]if e and c and d then e:setPosition(ccp(c,d))end end
S[4143]=function(a,b,c,d)local e="function fun(level) local data %s return data end return fun"e=string.format(e,b)local f=loadstring(e)()return f(d)end
S[4144]=function(a,b,...)
super.ctor(a,b)
a._closeCb=b.closeCb
a._closeCbParam=b.closeCbParam
a:_initLayout(b.item)
end
S[4145]=function(a)
a.Button_huigu:setVisible(a._index<a._maxIndex)
a.Button_zhuwei:setVisible(false)
a.Button_updateZhanli:setVisible(false)
a:addTimer()
end
S[4146]=function(a)a._resourcesUI=ResourcesFreeCombineUI:new()a:addChild(a._resourcesUI)a._resourcesUI:regInfo{g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}end
S[4147]=function(a)a._resourcesUI=ResourcesFreeCombineUI:new()a:addChild(a._resourcesUI)a._resourcesUI:regInfo{g.priceTypeConst.GOLD,g.priceTypeConst.COPPER}end
S[4148]=function(a)
a.db=nil
a:removeNoter()
a.proxy=nil
a._listViewAdapter:dispose()
a._timeLblAdapter1:dispose()
super.dispose(a)
end
S[4149]=function(a)
a.panel=g.baseJsonUI:new("UI_CSTeamBattle_promotion32qiang")
a:addWidget(a.panel)
a:initComp()
a:setDataToUI()
a:regNote()
end
S[4150]=function(a)a.proxy=GodArmProxy:ins()a.select_oneKeyIndex_map={}a.is_ban_button=nil a:loadRes()a:regNote()a:initLayout()end
S[4151]=function(a)
a.skillMap={}
for b,c in ipairs(a.dbItem.progress_skill)do
a.skillMap[c[1]]=c[2]
end
end
S[4152]=function(a)
a.tabButtons:dispose()
a._listViewAdapter:dispose()
sendNotification(g.superMapConst.CC_HIDE_MAP_ITEMS,true)
a:removeNoter()
super.dispose(a)
end
S[4153]=function(a)a:addNoter()a:loadEffect()a:_initLayout()a:_initListView()a:_update()a:updateRedStatus()a:sceneReady()end
S[4154]=function(a)
a:addNoter()
a:loadRes()
a:initLayout()
a:setItem()
a:addSpine()
a:setPage()
a:panelReady()
end
S[4155]=function(a)
a:clearPic()
if a.heroArmature==nil then
a.heroArmature=g.spineSpriteManager:getLihuiOffsetSprite(1500)
a.panel_pic:addChild(a.heroArmature)
end
end
S[4156]=function(a)a:loadEffect()a:regNote()a:initListView()a:initBtnInfo()a:initOthers()a:changeSelectedBt()a:onBtnCallback()end
S[4157]=function(a)a:regNote()a:initLayout()a:initListView()a:initBtnInfo()a:initComposeIcons()a:onBtnCallback()a:panelReady()end
S[4158]=function(a)
super.ctor(a)
a._proxy=CleanBattleBossProxy:ins()
a._dataClass=g.mainData.cleanBattleBossData
a._index=-1
a:initCellUI()
end
S[4159]=function(a)
for b,c in ipairs(a._slotList)do
if(a._item)then
c:onTouchOver(not a:isPointOutRect(c.rect))
end
end
end
S[4160]=function(a)for b=1,2 do local c=GodAnimalRedAndGoldItemSlot:new()c:regUi(a["panel_item"..b])a["slot_item"..b]=c end end
S[4161]=function(a)
for b=1,2 do
local c=HeroProgressItemSlot:new()
c:regUi(a["panel_item"..b])
a["slot_item"..b]=c
end
end
S[4162]=function(a)for b=1,4 do a["label_attr_name"..b]:setText" "a["label_attr_value"..b]:setText" "a["label_attr_add"..b]:setText" "end end
S[4163]=function(a)
for b=1,6 do
a[string.format("select_%s",b)]=a.panel:getUIByName(string.format("Image_select%s",b))
end
end
S[4164]=function(a)
if a._index==1 then
a.tabButtons:setDefaultSelect(a.btnAwake)
elseif a._index==2 then
a.tabButtons:setDefaultSelect(a.btnAwakeFragment)
end
end
S[4165]=function(a)
if a._index==1 then
a.tabButtons:setDefaultSelect(a.btnEquipment)
elseif a._index==2 then
a.tabButtons:setDefaultSelect(a.btnFragment)
end
end
S[4166]=function(a)
if a._index==1 then
a.tabButtons:setDefaultSelect(a.btnGod)
elseif a._index==2 then
a.tabButtons:setDefaultSelect(a.btnGodFragment)
end
end
S[4167]=function(a)
if a._index==1 then
a.tabButtons:setDefaultSelect(a.btnPet)
elseif a._index==2 then
a.tabButtons:setDefaultSelect(a.btnPetFragment)
end
end
S[4168]=function(a)if a._index==1 then a.tabButtons:setDefaultSelect(a.btnSoul)elseif a._index==2 then a.tabButtons:setDefaultSelect(a.btnSoulFragment)end end
S[4169]=function(a)
if a._index==1 then
a.tabButtons:setDefaultSelect(a.btnTreasure)
elseif a._index==2 then
a.tabButtons:setDefaultSelect(a.btnTreasureFragment)
end
end
S[4170]=function(a)
if a._isSelect==false then
a._isSelect=true
a.img_choose:setVisible(true)
else
a._isSelect=false
a.img_choose:setVisible(false)
end
end
S[4171]=function(a)
if a.data.maxskill then
local b=g.databaseManager.skillReader:getRowById(a.data.maxskill)
a._label_content:setText(b.desc)
end
end
S[4172]=function(a)
if a.devilBoss then
for b,c in ipairs(a.devilBoss)do
c:dispose()
c:removeFromParentAndCleanup(true)
end
end
a.devilBoss=nil
end
S[4173]=function(a)
if a.isActivate then
if a:isGreatSealCanLevelUpStatus()then
return true
end
if a:isCanProgressUp()then
return true
end
return false
else
return a:checkCanActivate()
end
end
S[4174]=function(a)if a.item.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_DARK_GOLD and g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_182)then return true end return false end
S[4175]=function(a)if a.item.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_GOLD and g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_159)then return true end return false end
S[4176]=function(a)
if a.selected_1 then
a:startWash(6)
elseif a.selected_2 then
a:startWash(7)
else
g.alertSuspend:showAlert(lang("translate_3906"))
end
end
S[4177]=function(a)
if a.slotTab then
for b,c in pairs(a.slotTab)do
c:dispose()
c:removeFromParentAndCleanup(true)
end
a.slotTab=nil
end
end
S[4178]=function(a)
if(a._icon)then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
a._label_level:setText(" ")
a:setImageDesVisible(true)
end
S[4179]=function(a)local b=g.databaseManager.clanCrossServerReader:getRenameCost()local c=g.util.getCostByTimes(b,g.mainData.legionCrossServerData.clan_uname_change_num or 1)return c end
S[4180]=function(a)
local b=g.databaseManager.herogiftReader:getRowById(a.gift)
a.labelTitle:setText(b.name)
a.labelDes:setText(b.des)
end
S[4181]=function(a)local b={}b.Button_levelUpFive=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_levelUp=g.soundConst.SOUND_UI_NORMAL_CLICK b.Image_exp1=58 b.Image_exp2=58 return b end
S[4182]=function(a)
local b={}
b["Button_accept"]=function()a:acceptHandler()end
b["Button_refuse"]=function()a:refuseHandler()end
return b
end
S[4183]=function(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_confirm"]=function()a:onButtonConfirm()end
return b
end
S[4184]=function(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_goback"]=function()a:goBack()end
return b
end
S[4185]=function(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_next"]=function()a:godAnimalInfoPanel()end
return b
end
S[4186]=function(a)
local b={}
b["Button_buy"]=function()a:selected()end
b["Button_duihuan"]=function()a:selected()end
return b
end
S[4187]=function(a)
local b={}
b["Button_cancel"]=function()a:_cancelHandler()end
b["Button_confirm"]=function()a:_sureBtnHandler()end
return b
end
S[4188]=function(a)
local b={}
b["Button_cancel"]=function()a:_cancleHandler()end
b["Button_jump"]=function()a:_link()end
return b
end
S[4189]=function(a)
local b={}
b["Button_cancel"]=function()a:close()end
b["Button_confirm"]=function()a:onConfirm()end
return b
end
S[4190]=function(a)
local b={}
b["Button_change"]=function()a:onChange()end
b["Button_takeOff"]=function()a:onTakeOff()end
return b
end
S[4191]=function(a)
local b={}
b["Button_close"]=function()a:_cancelHandler()end
b["Button_use"]=function()a:_sureBtnHandler()end
return b
end
S[4192]=function(a)
local b={}
b["Button_confirm"]=function()a:_okHandler()end
b["Button_cancel"]=function()a:close()end
return b
end
S[4193]=function(a)
local b={}
b["Button_confirm"]=function()
if a._cb then
a._cb(a.result)
end
a:close()
end
return b
end
S[4194]=function(a)
local b={}
b["Button_equip"]=function()a:addArmHandler()end
b["Image_frame"]=function()a:onTouchIcon()end
return b
end
S[4195]=function(a)
local b={}
b["Button_equip"]=function()a:addItemHandler()end
b["Button_tihuan"]=function()a:addItemHandler()end
return b
end
S[4196]=function(a)
local b={}
b["Button_equip"]=function()a:addItemHandler()end
b["Image_frame"]=function()a:onTouchIcon()end
return b
end
S[4197]=function(a)
local b={}
b["Button_exit"]=function()a:close()end
b["Button_attr"]=function()a:onButtonAttr()end
return b
end
S[4198]=function(a)
local b={}
b["Button_get"]=function()a:onClick()end
b["Button_goto"]=function()a:onGoto()end
return b
end
S[4199]=function(a)
local b={}
b["Button_in"]=function()a.onButtonCallback()end
b["Image_frame"]=function()a:onTouchIcon()end
return b
end
S[4200]=function(a)
local b={}
b["Button_loot"]=function()a:translate()end
b["Button_go"]=function()a:equip()end
return b
end
S[4201]=function(a)
local b={}
b["Button_recharge"]=function()a:onRecharge()end
b["Button_get"]=function()a:onGetReward()end
return b
end
S[4202]=function(a)
local b={}
b["Button_recharge"]=function()a:rehcargeHandler()end
b["Button_reward"]=function()a:rehcargeHandler()end
return b
end
S[4203]=function(a)
local b={}
b["Button_return"]=function()a:close()end
b["Button_get"]=function()a:_buyHandler()end
return b
end
S[4204]=function(a)
local b={}
b["Button_search"]=function()a:searchHandler()end
b["Button_found"]=function()a:foundHandler()end
return b
end
S[4205]=function(a)
local b={}
b["Button_sort"]=function()a:openGird()end
b["Button_confirm"]=function()a:sortBag()end
return b
end
S[4206]=function(a)
local b={}
b["Image_bg"]=function()a:slotHandler()end
b["Button_close"]=function()a:removeItem()end
return b
end
S[4207]=function(a)
local b={}
b["Image_iconBg"]=function()a:headHanlder()end
b["Image_bg"]=function()a:bgHandler()end
return b
end
S[4208]=function(a)
local b={}
b["Panel_click"]=function()a:memberClick()end
b["Panel_none_player"]=function()a:noNemberClick()end
return b
end
S[4209]=function(a,b)
g.moduleManager.open(g.panelNameConst.formationHeroDetail,{b or g.mainData.herosData:getMajorHeroInfo()["hid"],0,4})
end
S[4210]=function(a,b)
g.network:sendMsg(a:openHeroGridMethodName(),function(c,d)a:onOpenHeroGrid(c,d,b)end,{})
end
S[4211]=function(a,b)
g.network:sendMsg(a:updateFightInfoMethodName(),
function(c,d)
a:onUpdateFightInfo(c,d,b)
end,
{})
end
S[4212]=function(a,b)
super.ctor(a,b)
a.proxy=PloyProxy:ins()
a:setSize(CCSize(457,160))
a:initLayout()
end
S[4213]=function(a,b)
super.ctor(a,b)
a.proxy=SoulStoneProxy:ins()
a:setSize(CCSize(457,160))
a:initLayout()
end
S[4214]=function(a,b)
super.ctor(a,b)
a:setSize(CCSize(125,115))
a.proxy=FashionProxy:ins()
a:initLayout()
end
S[4215]=function(a,b)
if LegionCrossServerConst.LEADER==b then
a._proxy:resetLeader(b,a._data)
else
a._proxy:appointMemberType(b,a._data)
end
end
S[4216]=function(a,b)if a.image_five then a.image_five:loadTexture(g.resPathConst.PublicSource.."bg/public_bg_chongwu_stone2.png")end a:setCanOperate(true)if b then b()end end
S[4217]=function(a,b)
if a.mContext[b]==nil then
Logger.showFatal(string.format("callback:%s is not exits",b))
return
end
a.mContext[b]=nil
end
S[4218]=function(a,b)
if b then
g.util:shader(a._img_ball,1,true)
else
g.util:shader(a._img_ball,0,true)
end
end
S[4219]=function(a,b)
if b==true then
a._choose=true
a.img_gou:setVisible(true)
else
a._choose=false
a.img_gou:setVisible(false)
end
end
S[4220]=function(a,b)local c,d=b.data[1],b.data[2]if d then a:checkSlots()else a:slotClear()end end
S[4221]=function(a,b)
local c=g.databaseManager.currentConfigReader:getComposeLimit()
for d,e in ipairs(c)do
if e==b then
return true
end
end
return false
end
S[4222]=function(a,b)
local c=g.timeManager:getServerTime()
local d=os.date("%w",c)
return(tonumber(d)==tonumber(b))
end
S[4223]=function(a,b)
local c=function()
if b then
b()
end
a:close()
end
g.util:performWithDelay(a.panel,c,2.5)
end
S[4224]=function(a,b,c)
super.ctor(a)
a.proxy=ActPhotoProxy:ins()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
S[4225]=function(a,b,c)
super.ctor(a,b,c)
a.args=c
a:initLayout()
a:_initButtons()
a:setOutSideClose(true)
end
S[4226]=function(a,b,c)
super.setData(a,b,c)
a.rankIndex=c
a:_refreshContent()
a._listViewAdapter:resetData(b["reward"])
end
S[4227]=function(a,b,c)
local d=BaseCountryIcon:new()
d:setAnchorPoint(ccp(0,0))
b:addChild(d)
d:setIdOf3Icon(c)
end
S[4228]=function(a,b,c)local d=a.heroWashConfig["lucky_reward_limit"..b][c]local e=g.mainData.heroWashData:getHeroWashLuckyNum(b)return e>=d end
S[4229]=function(a,b,c)
local d=a:_getFuncTb()
if d[b]then
d[b](c)
else
Logger.showFatal("spendByInfo没有处理的类型"..b)
end
end
S[4230]=function(a,b,c)
local d=g.databaseManager.affixReader:getRowById(b)
if(d["type"]==2)then
return c/100
else
return c
end
end
S[4231]=function(a,b,c)
local d=g.mainData.heroFormationData.armUnionMap[b]
if(d[c])then
return true,d[c]
end
return false
end
S[4232]=function(a,b,c,d)
c.formationPos=nil
g.mainData.greatSealData:setCalculateFlag()
sendNotification(g.noteConst.NOTE_REMOVE_GREATSEAL_OK,1)
FormationTipUtil:showFcTip()
end
S[4233]=function(a,b,c,d)local e=g.databaseManager.copyReader:getCopyInfoById(b)local f=e.chapterId a:checkChapterDataReady(f,c,d)end
S[4234]=function(a)
CCDirector:sharedDirector():getScheduler():setTimeScale(1)
if g.layerManager.touchEffectLayer.quicken then
g.layerManager.touchEffectLayer.quicken:setVisible(false)
end
end
S[4235]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_rewardList,ActivityRechargeCell,191,5,1,900,0)
a:resetListData()
end
S[4236]=function(a)
a._proxy:clearData()
a._proxy=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
super.dispose(a)
end
S[4237]=function(a)a.attr_item1:setData(a.heroInfo,a.isProWash and 3 or 1)a.attr_item2:setData(a.heroInfo,a.isProWash and 4 or 2)end
S[4238]=function(a)
a.attributes={}
for b,c in ipairs(a.record["attributes"])do
a.attributes[c[1]]=c[2]
end
end
S[4239]=function(a)a.img_qianghua_red:setVisible(a.currentData:checkReinforceRedPoint())for b,c in ipairs(a._listViewLeftAdapter:getShowAllCell())do c:setStatus()end end
S[4240]=function(a)
a.pageData=a.proxy:getPageData()
a.curPage=a.proxy:getRoundSession()
a.curPhase=a.proxy:getCurPhase()[3]
end
S[4241]=function(a)a.panel:removeFromParentAndCleanup(true)a.proxy=nil a:removeRes()a:removeNote()a.progressBarAdapter:removeTimer()super.dispose(a)end
S[4242]=function(a)
a.panel=g.baseJsonUI:new("UI_cuplicate_fresherReward")
a:addWidget(a.panel)
a:initComp()
a:setOutSideClose(true)
a:regNote()
end
S[4243]=function(a)
a.userdata=g.mainData.superMapMapData:getUserData()
a.userSelfInfo=a.userdata.userSelfInfo
a.configData=g.databaseManager.clanContendReader:getRowById(1)
end
S[4244]=function(a)
a:_pauseEffect()
if not a._copyChapterDto then return nil end
local b=a._copyChapterDto.background_EffectSound
if b then
a._effectSoundId=AudioEngine.playEffectByID(b)
end
end
S[4245]=function(a)
a:initTimeCompnent()
if a.args=="init"then
a:dataReady()
return
end
a.proxy:checkDataAvialable(function(...)
a:dataReady()
end)
end
S[4246]=function(a)
a:intButtonNameConfig()
a:initGetItemsFunMap()
a:_initlayout()
a:_initNavigator()
a:_initListView()
a:_setTagButtons()
a:onBtnCallback(1)
end
S[4247]=function(a)
a:playSound()
a._timeLblAdapterPeriod=LessTimeLabelAdapter:new()
a._timeLblAdapterPeriod:regInfo(a.placeLab,a._lessTimerChangeFuncPeriod,a,a._lessTimerCompletePeriod,a)
end
S[4248]=function(a)
a:removeNoter()
a:clearWidgetTable(a._normalRewardIcon)
a._normalRewardIcon=nil
a:clearWidgetTable(a._advancedRewardIcon)
a._advancedRewardIcon=nil
super:dispose()
end
S[4249]=function(a)
copyProxy:fightForceClose()
g.moduleManager.close(g.panelNameConst.copySweepPanel)
g.linkTargetManager:linkById(a._linkId,a._linkData)
a:close()
end
S[4250]=function(a)
g.mainData.bagData:unbindSetter("bagItemTbRemove",a)
g.mainData.bagData:unbindSetter("bagItemTbAdd",a)
g.mainData.bagData:unbindSetter("bagItemNumChange",a)
end
S[4251]=function(a)
g.mainData.collectionData:bindSetter("info_changed",a.refreshUI,a,true)
g.mainData.collectionData:bindSetter("info",a.refreshUI,a,true)
end
S[4252]=function(a)
super.backScene(a)
if a.proxy.timeRefreshFlag then
a.proxy:checkDataAvialable(function()a:updateScene()end)
else
a:updateScene()
end
end
S[4253]=function(a)
super.ctor(a)
a._proxy=LegionCrossServerTrendsProxy:ins()
a:initLayout()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
S[4254]=function(a)
super.ctor(a)
a._roadImg=ImageView:create()
a._roadImg:setAnchorPoint(ccp(0,0))
a:addChild(a._roadImg)
end
S[4255]=function(a)
super.ctor(a)
a.proxy=SuperMapProxy:ins()
a:initLayout()
a:setOutSideClose(true)
a:setBtnRpState()
a:_addNoter()
end
S[4256]=function(a)
for b,c in ipairs(a.effectSprites)do
c:dispose()
c:removeFromParentAndCleanup(true)
end
a.effectSprites={}
super.clear(a)
end
S[4257]=function(a)
for b,c in ipairs(a.reward1)do
c:clearData()
end
for d,e in ipairs(a.reward2)do
e:clearData()
end
end
S[4258]=function(a)
for b,c in pairs(a.menuTab or{})do
if c then
c:dispose()
c:removeFromParentAndCleanup(true)
end
end
a.menuTab=nil
end
S[4259]=function(a)
if a._listViewRankAdapter then
a._listViewRankAdapter:dispose()
a._listViewRankAdapter=nil
end
if a._listViewOpponentAdapter then
a._listViewOpponentAdapter:dispose()
a._listViewOpponentAdapter=nil
end
end
S[4260]=function(a)
if a._mainScene then
a._mainScene:dispose()
if a._mainScene:getParent()then
a._mainScene:removeFromParentAndCleanup(true)
end
end
a._mainScene=nil
end
S[4261]=function(a)
if a._spine then
a._spine:dispose()
if a._spine:getParent()then
a._spine:removeFromParentAndCleanup(true)
end
a._spine=nil
end
end
S[4262]=function(a)
if a._timeLblAdapter1 then a._timeLblAdapter1:dispose()a._timeLblAdapter1=nil end
if a._timeLblAdapter2 then a._timeLblAdapter2:dispose()a._timeLblAdapter2=nil end
end
S[4263]=function(a)if a.armature then a.armature:dispose()if a.armature:getParent()then a.armature:removeFromParentAndCleanup(true)end a.armature=nil end end
S[4264]=function(a)if a.heroStatusBar then a.heroStatusBar:dispose()if a.heroStatusBar:getParent()then a.heroStatusBar:removeFromParentAndCleanup(true)end a.heroStatusBar=nil end end
S[4265]=function(a)
if a.items and next(a.items)then
for b,c in ipairs(a.items)do
if c then c:removeFromParentAndCleanup(true)end
end
end
end
S[4266]=function(a)if a.panel and not a.panel:isVisible()then return end a:updateData()a:updateGift()a:setCost()a:updateLevelView()end
S[4267]=function(a)if a.panel and not a.panel:isVisible()then return end if a.setCost then local b=a:checkIsMax()a:setCost(b)end end
S[4268]=function(a)
if a.panel_brochure then
a.panel_brochure:dispose()
a.panel_brochure=nil
end
if a.panel_guide then
a.panel_guide:dispose()
a.panel_guide=nil
end
end
S[4269]=function(a)if a.spine then a.spine:dispose()if a.spine:getParent()then a.spine:removeFromParentAndCleanup(true)end a.spine=nil end end
S[4270]=function(a)
if a.ui then
a.ui:dispose()
if a.ui:getParent()then
a.ui:removeFromParentAndCleanup(true)
end
a.ui=nil
end
end
S[4271]=function(a)
if g.mainData.legionCrossServerData:getGuildID()then
g.moduleManager.open(g.panelNameConst.legionCrossServerCopyPanel)
else
g.alertSuspend:showAlert(lang("chat_27"))
end
end
S[4272]=function(a)
if g.mainData.userdata.boss_close==true then
g.alertSuspend:showAlert(lang("shen_2"))
return
end
g.moduleManager.open(g.panelNameConst.bossPanel)
end
S[4273]=function(a)if not a._numLbl then return end local b=g.mainData.actHappyLotteryData.copper_cup b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4274]=function(a)if not a._numLbl then return end local b=g.mainData.actHappyLotteryData.golden_cup b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4275]=function(a)if not a._numLbl then return end local b=g.mainData.actHappyLotteryData.happy_lottery_coin b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4276]=function(a)if not a._numLbl then return end local b=g.mainData.actHappyLotteryData.lucky_coin b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4277]=function(a)if not a._numLbl then return end local b=g.mainData.actHappyLotteryData.pottery_cup b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4278]=function(a)if not a._numLbl then return end local b=g.mainData.userdata.fc b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4279]=function(a)if not a._numLbl then return end local b=g.mainData.userdata.grain b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4280]=function(a)if not a._numLbl then return end local b=g.mainData.userdata.hero_legend_coin b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4281]=function(a)if not a._numLbl then return end local b=g.mainData.userdata.huntdeer_coin b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4282]=function(a)if not a._numLbl then return end local b=g.mainData.userdata.legend_book_coin b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4283]=function(a)if not a.item:getIsLock()then a.button_lock:loadTextures("jsonUI/publicSource/button/public_button_realwash_lock1.png",nil,nil)else a.button_lock:loadTextures("jsonUI/publicSource/button/public_button_realwash_lock2.png",nil,nil)end end
S[4284]=function(a)
local b=CCArmature:create("newziUI")
local c=b:getAnimation()
c:play("newziUI")
b:setAnchorPoint(ccp(0,0))
return b
end
S[4285]=function(a)local b=RefinerySlot if a.proxy:checkIsTen()then b=RefinerySlot2 end a.slot=b:new()a.panel_slot:addChild(a.slot)end
S[4286]=function(a)
local b=a._proxy:getTaskRed()
a._img_task_red:setVisible(b)
local c=a._proxy:getTraceRed()
a._img_trace_red:setVisible(c)
end
S[4287]=function(a)
local b=a:_getItemByTimeState(a:getState())
for c=1,4 do
a["Button_group"..c]:setVisible(c<=b.groupNum)
end
end
S[4288]=function(a)
local b=false
if ArmConst.isArm(a.arm_type)then
if a.arm.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_ORANGE then
b=true
end
end
return b
end
S[4289]=function(a)
local b={
Image_redDot=a.panel:getUIByName("Image_redDot"),
}
a.chatBtnComponent=FirstRideChatBtnComponent:new(b)
a.panel:addChild(a.chatBtnComponent)
end
S[4290]=function(a)
local b={
Label_rank=a.panel:getUIByName("Label_num"),
}
a.rankBtnComponent=FirstRideRankBtnComponent:new(b)
a.panel:addChild(a.rankBtnComponent)
end
S[4291]=function(a)
local b={}
b["godArm"]=a.item
b["callback"]=function()
end
g.moduleManager.open(g.panelNameConst.godArmGoldOkPanel,b)
end
S[4292]=function(a)
local b={}
for c,d in ipairs(a:getYanWu())do
table.insert(b,d)
end
a:sortYanWuItemLower(b)
return b
end
S[4293]=function(a,b)
a.heroInfo=b
local c=a:getClassList()
for d,e in ipairs(c)do
a:pushBackItem(e:new())
end
end
S[4294]=function(a,b)
a.initData=b
a.tmpData={}
a.isIgnoreGold=g.mainData.configData:getConfig("dotaEliteSweepGoldIgnore")
a.restNum=DotaProxy:getEliteAttackTimes()
end
S[4295]=function(a,b)
a.initData=b
a.tmpData={}
a.isIgnoreGold=g.mainData.configData:getConfig("dotaPurgatorySweepGoldIgnore")
a.restNum=DotaProxy:getPurgatoryAttackTimes()
end
S[4296]=function(a,b)
a.label_progress:setText(string.format(lang("arm_27"),b["progress_level"]))
a.label_level:setText("LV."..b["reinforce_level"])
end
S[4297]=function(a,b)
a.profile=b
if a.profile then
a.profile:setAnchorPoint(CCPoint(.5,.5))
a.Image_icon:addChild(a.profile)
end
end
S[4298]=function(a,b)
a.profile=b
if a.profile then
a.profile:setPosition(ccp(0,0))
a.headPnl:addChild(a.profile)
end
end
S[4299]=function(a,b)
a.userHead=b
if a.userHead then
a.userHead:setAnchorPoint(CCPoint(0,0))
a.headPnl:addNode(a.userHead)
end
end
S[4300]=function(a,b)
a:initData()
if b and b.updataType then
if b.updataType==a._cur_index then
a:updateLayer()
end
else
a:updateLayer()
end
end
S[4301]=function(a,b)
a:updateArmUnionMap(b)
local c=a:getHeroInfo(b)
local d=c.unionInfo:updateArmUnionState()
c.heroAttrInfo:setCalculateFlag()
return d
end
S[4302]=function(a,b)
super.ctor(a,b)
a.proxy=ActivityDiscountProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
S[4303]=function(a,b)
if a._tempCartTimerId>0 then
g.timerManager:removeTimer(a._tempCartTimerId)
end
a._tempCartTimerId=-1
a._tempCartInfo=nil
a._tempCartType=0
end
S[4304]=function(a,b)
if b>#a._cartFilter then
g.alertSuspend:showAlert(lang("translate_3918")..tostring(b))
return true
end
return a._cartFilter[b]
end
S[4305]=function(a,b)
if type(b)~="table"then b={}end
a.list=toarray(b["formation"])
a:_updateMap()
a:_updateHidIndexMap()
end
S[4306]=function(a,b)
local c=a.buddy[b]
if(c==0)then return nil end
local d=g.mainData.herosData:getHeroInfo(c)
return d
end
S[4307]=function(a,b)
local c=a.partner[b]
if(c==0)then return nil end
local d=g.mainData.herosData:getHeroInfo(c)
return d
end
S[4308]=function(a,b)
local c=a.position[b]
if(c==nil)then return nil end
local d=g.mainData.herosData:getHeroInfo(c)
return d
end
S[4309]=function(a,b)local c=tonumber(b.gid)local d=a:getBagByGid(c)d[c]=b a.bagItemTbAdd=true a._equipTypeCache=nil end
S[4310]=function(a,b)local c=function(c,d)a:onGetRecommendFriendList(c,d,b)end g.network:sendMsg(g.netConst.CS_FRIEND_GETRECOMMENDFRIENDLIST,c)end
S[4311]=function(a,b)local c=function(c,d)a:onRefuseAllFriend(c,d,b)end g.network:sendMsg(g.netConst.CS_FRIEND_REFUSE_ALL_FRIEND,c)end
S[4312]=function(a,b)
local c={}
c[1]="country_1"
c[2]="country_2"
c[3]="country_3"
c[4]="country_4"
return c[b]
end
S[4313]=function(a,b,c)g.network:sendMsg("exchange.composeGem",function(b,d)a:onComposeGem(b,d,c)end,{b,1})end
S[4314]=function(a,b,c)
super.ctor(a,b)
a.initData=c
a:initHeroInfo()
a.itemList=a.heroUnionEncourageInfo.expItemList
a:initPanel()
end
S[4315]=function(a,b,c)
super.ctor(a,b,c)
a.data=c
a:initlayout()
a:setData(c)
a:setOutSideClose(true)
end
S[4316]=function(a,b,c)
super.setData(a,b)
a.tabIndex=c
local d=a.tabName[a.tabIndex]
a.cellBtn:setTitleText(d)
end
S[4317]=function(a,b,c)
super.setData(a,b,c)
a.contentIndex=c
a.rankIndex=b.rank
a:_refreshContent()
a:refreshContent()
end
S[4318]=function(a,b,c)
super.setData(a,b,c)
a.nameLab:setText(b.name)
a.selectImg:setVisible(a.data.bSelect)
end
S[4319]=function(a,b,c)
for d,e in ipairs(b)do
local f=a:checkIsEnoughByFixSingleData(e,c)
if f==false then
return f
end
end
return true
end
S[4320]=function(a,b,c)
for d,e in ipairs(b)do
local f=a:checkItemIsEnoughByFixSingleData(e,c)
if f==false then
return f
end
end
return true
end
S[4321]=function(a,b,c)
if not b or not c then
return
end
if a._attack_info and a._attack_info[b]then
return a._attack_info[b][c]
end
end
S[4322]=function(a,b,c,d,e)
sendNotification(g.noteConst.REBORN_SHOW,{no_hero_destiny=e})
g.mainData.heroFormationData:updateState()
FormationTipUtil:showFcTip()
end
S[4323]=function(a)a._cell_attrs_count=nil if not tolua.isnull(a.cell_attrs)then a.cell_attrs:dispose()a.cell_attrs:removeFromParentAndCleanup(true)a.cell_attrs=nil end end
S[4324]=function(a)
a._proxy:getTempleInfo(function(b)
a:_addNote()
a.data=b
a:_addTimer()
a:_refreshPanel()
a:panelReady()
end)
end
S[4325]=function(a)
a._resourcesUI=ResourcesFreeCombineUI:new()
a._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
a:addChild(a._resourcesUI)
end
S[4326]=function(a)
a._resourcesUI=ResourcesFreeCombineUI:new()
a:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.EXECUTION,g.priceTypeConst.COPPER})
end
S[4327]=function(a)a.canSend=false a.timeInter=g.timerManager:addTimer(1,nil,function()a.canSend=true end,1,nil,nil,0)end
S[4328]=function(a)
a.canSend=false
a.timeInter=g.timerManager:addTimer(8,nil,function()a.canSend=true end,1,nil,nil,0)
end
S[4329]=function(a)
a.panel=g.baseJsonUI:new("UI_dota_quick_buy")
a:addWidget(a.panel)
a:initPanel()
a:initPanelData(1)
a:setOutSideClose(true)
end
S[4330]=function(a)
a.panel=g.baseJsonUI:new("UI_explore_quick_buy")
a:addWidget(a.panel)
a:initPanel()
a:initPanelData(1)
a:setOutSideClose(true)
end
S[4331]=function(a)
a.panel=g.baseJsonUI:new("UI_fashion_handbook_gift")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_attr")
a:_initGift()
end
S[4332]=function(a)a.panel_grow:setVisible(true)a:addHeroStatusBar(a._data)a.panel_attr:setVisible(false)a.selected=true a.img_arrow:setRotation(180)end
S[4333]=function(a)a.waitBtn:setVisible(false)a.goBtn:setVisible(false)a.shadowImg:setVisible(false)a.blackBg:setVisible(false)a:loadRes()end
S[4334]=function(a)
a:removeIcon()
if a.effectSprite then
a.effectSprite:dispose()
a.effectSprite:removeFromParentAndCleanup(true)
a.effectSprite=nil
end
super.dispose(a)
end
S[4335]=function(a)
a:removeNoter()
a._listView:dispose()
a._listView=nil
a._proxy:clearWidgetTable(a._tempWidgetTable)
a._tempWidgetTable=nil
super:dispose()
end
S[4336]=function(a)
a:removeNoter()
if a._headIcon then
a._headIcon:dispose()
end
if a._legionIcon then
a._legionIcon:removeFromParentAndCleanup(true)
end
super:dispose()
end
S[4337]=function(a)a:removeNoter()if a._itemListView then a._itemListView:dispose()a._itemListView=nil end a.panel:removeFromParentAndCleanup(true)super.dispose(a)end
S[4338]=function(a)
a:showMask(false)
a.reviveItem:setVisible(false)
a.Button_start:setVisible(true)
a.Button_chongsheng:setVisible(false)
a.timeItem:setWatchFightStateShow()
end
S[4339]=function(a)a:updateLayout()a._new_item_id=nil a._new_id_table=nil a._is_update_data=nil a.SwapMainPanel:setIsPlayEffect()a._is_play_effect=nil if true then return end end
S[4340]=function(a)
super.cancelSelected(a)
a.img_bg:setVisible(true)
a.img_bg2:setVisible(false)
a.lb_page:setColor(ccc3(0xec,0xd7,0xb7))
end
S[4341]=function(a)
super.ctor(a)
local b=g.databaseManager:ins().currentConfigReader:getRowById(1)
a.expItemList=b.godAnimal_strenth_item
a.progressItemList=b.godAnimal_progress_item
end
S[4342]=function(a)
super.setSelected(a)
a.img_bg:setVisible(false)
a.img_bg2:setVisible(true)
a.lb_page:setColor(ccc3(0xff,0xff,0xff))
end
S[4343]=function(a)
table.sort(a.condidate or{},function(a,b)
return tonumber(a.fight_force)>tonumber(b.fight_force)
end)
return a.condidate
end
S[4344]=function(a)
table.sort(a.promoted or{},function(a,b)
return tonumber(a.fight_force)>tonumber(b.fight_force)
end)
return a.promoted
end
S[4345]=function(a)
for b=1,2 do
local c=a.HeroProgressItemSlot:new()
c:regUi(a["panel_item"..b])
a["slot_item"..b]=c
end
end
S[4346]=function(a)
for b=1,#a.items do
if a.items[b]then a.items[b]:removeFromParentAndCleanup(true)end
end
a.items={}
end
S[4347]=function(a)
if a._cur_type~=a._apply_type then
a._cur_type=a._apply_type
if not a._apply_list then
a._proxy:doApplyList()
else
a:updateList()
end
end
end
S[4348]=function(a)
if a.armature then
a.armature:dispose()
a.armature:removeFromParentAndCleanup(true)
a.armature=nil
end
a:clearTimer()
super.dispose(a)
end
S[4349]=function(a)
if a.rewardLVA1 then
a.rewardLVA1:dispose()
end
if a.rewardLVA2 then
a.rewardLVA2:dispose()
end
a:removeNote()
super.clear(a)
end
S[4350]=function(a)
if a.timeId then
g.timerManager:removeTimer(a.timeId)
a.timeId=nil
end
a:_removeNoter()
a:removeListView()
super.dispose(a)
end
S[4351]=function(a)if a.uiAdapter then a.uiAdapter.touch_flag=true end if a.queue then a.queue.currentItem=a.queue.currentItem.next a:touchChangeArm()end end
S[4352]=function(a)if a.uiAdapter then a.uiAdapter.touch_flag=true end if a.queue then a.queue.currentItem=a.queue.currentItem.pre a:touchChangeArm()end end
S[4353]=function(a)
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_14,true)then
return
end
g.moduleManager.open(g.sceneNameConst.dotaScene,nil,true)
end
S[4354]=function(a)
if not g.mainData.shopFirstRideData:isShopFunctionOpen()then
g.tipsManager:showTextTips(lang("translate_437"))
return
end
g.shopManager:openShopById(g.shopConst.SHOP_TYPE_FIRSTRIDE)
end
S[4355]=function(a)
if(a.HeroProxy:ins():isCanEnterHeroUpgrade(a.heroInfo,true))then
g.moduleManager.open(g.panelNameConst.heroUpgradePanel,a.heroInfo)
end
end
S[4356]=function(a)
if(a.arm["dbItem"])then
g.moduleManager.open(g.panelNameConst.armExtMain,{a.arm,nil,["only_show_armInfo"]=true})
end
end
S[4357]=function(a)
if(a.calculateFlag==true)then
a.attrMap={}
a.attrAllMap={}
a:_calculateBaseAttr()
a:_calculateAllAttr()
a.calculateFlag=false
end
end
S[4358]=function(a)
if(a.callback)then
a.callback()
end
if a._effect_util then
a._effect_util:dispose()
a._effect_util=nil
end
super.clear(a)
end
S[4359]=function(a)
if(not a.item.isActivate)then
return
end
local b=a.proxy:isPloyCanProgressUp(a.item.dbItem.id)
a.image_jinjie_redpoint:setVisible(b)
end
S[4360]=function(a)
local b=a.proxy.dress_info[a.current_id]
g.moduleManager.open(g.panelNameConst.fashionGiftPanel,{id=a.current_id,level=b})
end
S[4361]=function(a)
local b=a.skillMap[0]
for c,d in ipairsByKey(a.skillMap)do
if a.progress_level>=c then
b=d
else
break
end
end
return b
end
S[4362]=function(a)
local b=g.databaseManager.clanContendReader:getRowById(1)
local c=g.timeManager:getServerTime()
local d=a.MarchTime+b.walk_CD
return c<d
end
S[4363]=function(a)
local b=g.mainData.contestData.updatePowerTime or 0
local c=g.databaseManager.contestConfigReader:getDbByKey("update_cd")
return b+c-g.timeManager:getServerTime()
end
S[4364]=function(a)
local b=g.mainData.heroFormationData:getPrototypeMap()
a.formationCache={}
for c,d in pairs(b)do
a.formationCache[c]=1
end
end
S[4365]=function(a)
local b=g.mainData.worldChampionData.updatePowerTime or 0
local c=g.databaseManager.worldChampionConfigReader:getDbByKey("update_cd")
return b+c-g.timeManager:getServerTime()
end
S[4366]=function(a)
local b={}
b["Button_+"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_-"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_use"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[4367]=function(a)
local b={}
b["Button_advance"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_directive"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_auto"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[4368]=function(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_reset"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_more"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[4369]=function(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_shuoming"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[4370]=function(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_state"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["CheckBox_tips_btn"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[4371]=function(a)
local b={}
b["Button_back"]=4
b["Button_levelUp"]=4
b["Button_formationMaster"]=4
b["Button_equip"]=4
b["Button_help"]=4
return b
end
S[4372]=function(a)
local b={}
b["Button_buy"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_score"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_receive"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[4373]=function(a)
local b={}
b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["CheckBox_8"]=g.soundConst.SOUND_SELECTED
return b
end
S[4374]=function(a)
local b={}
b["Button_chat"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_arrangement"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_invite"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[4375]=function(a)
local b={}
b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_CLOSE
b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[4376]=function(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_attr"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_fragment_bag"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[4377]=function(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_formation"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_explain"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[4378]=function(a)
local b={}
b["Button_extend"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_endCapture"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_capture"]=g.soundConst.SOUND_TX_UI_FUBEN
return b
end
S[4379]=function(a)
local b={}
b["Button_get"]=function(...)a:getReward()end
b["Button_recharge"]=function(...)a:getReward()end
return b
end
S[4380]=function(a)
local b={}
b["Button_goldrecharge1"]=function()a:btnHandler(1)end
b["Button_goldrecharge2"]=function()a:btnHandler(2)end
return b
end
S[4381]=function(a)
local b={}
b["Button_goto"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_equip_show"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_equip_attr"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[4382]=function(a)
local b={}
b["Button_have"]=function(...)a:getReward()end
b["Button_go"]=function(...)a:getReward()end
return b
end
S[4383]=function(a)
local b={}
b["Button_jia1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_jia2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_jia3"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[4384]=function(a)
local b={}
b["Button_out"]=function()a:showView(true)end
b["Button_in"]=function()a:showView(false)end
return b
end
S[4385]=function(a)
local b={}
b["Button_record"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_Refresh"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_24"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[4386]=function(a)
local b={}
b["Button_return"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_enter"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_pull1_1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[4387]=function(a)
local b={}
b["Button_return"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_zhuwei"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_huigu"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[4388]=function(a)
local b={}
b["Button_sign"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_jxsign"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_busign"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[4389]=function(a)
local b={}
b["Button_star"]=g.soundConst.SOUND_UI_NORMAL_NORMAL
b["Button_details"]=g.soundConst.SOUND_UI_NORMAL_NORMAL
b["Button_reset"]=g.soundConst.SOUND_UI_NORMAL_NORMAL
return b
end
S[4390]=function(a)
local b={}
b["Button_starUp"]=g.soundConst.SOUND_UI_NORMAL_CLICK
for c=1,4 do
b["Image_frame"..c]=g.soundConst.SOUND_UI_NORMAL_CLICK
end
return b
end
S[4391]=function(a)
local b={}
b["Button_sure_post"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_sure_slogan"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_set"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[4392]=function(a)
local b={}
b["Button_toRed"]=2
b["Button_exit"]=2
b["Panel_touch"]=58
b["Panel_icon1"]=58
b["Panel_icon2"]=58
return b
end
S[4393]=function(a)
local b={}
b["Button_use"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_bg_choose"]=g.soundConst.SOUND_SELECTED
return b
end
S[4394]=function(a)
local b={}
b["Panel_receive1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_receive2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_receive3"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[4395]=function(a)
local b="zhandoushengliTX_hengfu_guang"
g.uiEffectUtil:playArmature(b,b,ccp(a._titleMask:getSize().width*.5,0),1,a._titleMask)
end
S[4396]=function(a,b)
a._dataLen=a._dataLen+1
a._listViewUnfixedHeightAdapter:addData(b)
if a._dataLen>2 then
a._listViewUnfixedHeightAdapter:scrollToPercent(100,0.2)
end
end
S[4397]=function(a,b)
a.autoChooseId=b
for c,d in ipairs(a.autoChooseImg)do
d:setVisible(false)
end
a.autoChooseImg[b]:setVisible(true)
end
S[4398]=function(a,b)
a.dbItem=b
a.reinforce_exp=0
a.reinforce_level=1
a.progress_level=0
a:initGiftMap1()
a:initGiftMap2()
a:_calculateAttr()
end
S[4399]=function(a,b)
for c,d in ipairs(a.DoBattleQueue)do
if d.AtkUid==b or d.DefUid==b then
return true,d.BeginTime
end
end
return false
end
S[4400]=function(a,b)
if b then
a.image_red:setVisible(false)
a:addNewTips()
else
a.image_red:setVisible(a.data.isRedShow)
a:removeNewTips()
end
end
S[4401]=function(a,b)
local c=HeroFormationInfo:new()
c:init(b)
FormationProxy.heroFormationInfo=c
g.moduleManager.open(g.sceneNameConst.formationSceneOther,nil,true)
end
S[4402]=function(a,b)
local c=a.productData[b]
local d=0
if c then
for e,f in pairs(c)do
d=d+1
end
end
return d
end
S[4403]=function(a,b)
local c=a:getAllOpenedChapters()or{}
c[#c+1]=tonumber(b)
g.mainData.configData:setConfig("opened_copy_chapters",c)
end
S[4404]=function(a,b)
local c=a:getRowById(b)
local d={}
d.id=b
d.picture=c.picture
d.linkId=c.jump_id
return d
end
S[4405]=function(a,b)
local c=b.data
local d=c.index
if c.id==string.format("actRecharge_%s",a.index)then
a:onGet(d)
end
end
S[4406]=function(a,b)
local c=b.data
local d=c.index
if c.id==string.format("actSingleRecharge_%s",a.index)then
a:getReward(d)
end
end
S[4407]=function(a,b)
local c=g.mainData.heroSkinData.skinMap
if not c then
return false
end
if c[b]and c[b].isActivate then
return true
end
return false
end
S[4408]=function(a,b)
local c=g.mainData.ployData.ployItemMap
if not c then
return false
end
if c[b]and c[b].isActivate then
return true
end
return false
end
S[4409]=function(a,b)
local c=0
b=b*100
for d,e in ipairs(a._percentTb)do
if e<=b then
c=d
else
break
end
end
return c
end
S[4410]=function(a,b,c)
super.setData(a,b,c)
a._index=c
a._data=b
a:addItemIcon(a._data)
a:checkSelected()
end
S[4411]=function(a,b,c)
local d=CopyAccountDto:new()
d.type=CopyAccountDto.TYPE_KING_ROAD
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=d})
end
S[4412]=function(a,b,c)
local d=b.darkGold_get_attr_Map
local e=b.darkGold_get_attr_allMap
local f=b:getDarkGoldAllAttr()
local g=(f[c]or 0)
return g
end
S[4413]=function(a,b,c)
local d=b.darkGold_get_attr_Map
local e=b.darkGold_get_attr_allMap
local f=b:getPurpleGoldAllAttr()
local g=(f[c]or 0)
return g
end
S[4414]=function(a,b,c)local d=clone(b,true)for e,f in ipairs(d)do f[3]=f[3]*c end return d end
S[4415]=function(a,b,c,d)
if b==SuperMapConst.COMPETITION_PHASE.COMPETITION_PREPARE or b==SuperMapConst.COMPETITION_PHASE.COMPETITION_DISPLAY_PHASE then
a:isShow(false)
else
a:isShow(true)
end
end
S[4416]=function(a,b,c,d)
local e=g.databaseManager.herogiftReader:getRowById(d)
b:setText(e.name or"")
c:setText(e.des)
end
S[4417]=function(a,...)
super.ctor(a,...)
a.chapter_id=nil
a.strongh_ids={}
a.map_strongh_ids={}
a.star_num=0
a.box_reward_tag=0
end
S[4418]=function(a)
a._cartFilter={}
local b=g.mainData.configData:getConfig("legionCrossFreightFilter_new")
for c,d in ipairs(b)do
a._cartFilter[c]=d
end
end
S[4419]=function(a)
a._listViewAdapter:setTouchMovedEnabled(false)
local function b()
a._listViewAdapter:setTouchMovedEnabled(true)
end
g.motionManager:showItemsByStep(a._listViewAdapter:getShowAllCell(),b)
end
S[4420]=function(a)a.attr_item1=GodArmRealWashAttrItem:new()a.attr_item2=GodArmRealWashAttrItem:new()a.panel_attr1:addChild(a.attr_item1)a.panel_attr3:addChild(a.attr_item2)end
S[4421]=function(a)
a.contentList:setTouchMovedEnabled(false)
local function b()
a.contentList:setTouchMovedEnabled(true)
end
g.motionManager:showItemsByStep(a.contentList:getShowAllCell(),b)
end
S[4422]=function(a)
a.db=a.proxy:getDbData()
a.proxy:refreshCurrentDay()
a:initlayout()
a:initList()
a:setData()
a:addBindable()
end
S[4423]=function(a)
a.hero_isLihui=not a.hero_isLihui
if(a.hero_isLihui)then
a.button_qiehuan:loadTextureNormal("jsonUI/publicSource/button/public_button_xiaoren.png")
else
a.button_qiehuan:loadTextureNormal("jsonUI/publicSource/button/public_button_lihui.png")
end
a:addHeroView()
end
S[4424]=function(a)a.itemMax1=g.mainData.bagData:getNumByTempId(181001)a.itemMax2=g.mainData.bagData:getNumByTempId(181002)a._add_level=0 a.select_num=0 end
S[4425]=function(a)
a.listViewAdapter:setTouchMovedEnabled(false)
local function b()
a.listViewAdapter:setTouchMovedEnabled(true)
end
g.motionManager:showItemsByStep(a.listViewAdapter:getShowAllCell(),b)
end
S[4426]=function(a)
a.panel=g.baseJsonUI:new("UI_Decompose_RebornSelectPanel")
a.listview=a.panel:getUIByName("ListView_show")
a:setOutSideClose(true)
a:addWidget(a.panel)
end
S[4427]=function(a)a.proxy=HeroProxy:ins()a.isBtnAvailable=true a.itemList=a.proxy.expItemList a:initLayout()a:regNote()a:loadRes()end
S[4428]=function(a)
a.star1:dispose()
a.star2:dispose()
a:removeNote()
a.panel:removeFromParentAndCleanup(true)
a.proxy=nil
super.dispose(a)
end
S[4429]=function(a)
a.tfd_time:setText(lang("act_star_daojishi")..string.format("%s",g.timeUtil:getTimeString(a.sec)))
a.sec=a.sec-1
end
S[4430]=function(a)
a:checkCopyData(a._data.dbItem,function()
if a._listViewAdapter then
a._listViewAdapter:resetData(a:checkStronghLink(a._data.dbItem))
end
end)
end
S[4431]=function(a)a:loadRes()a.panel=g.baseJsonUI:new"UI_envelope_record"a:addWidget(a.panel)a:initComp()a:setOutSideClose(true,false,true)end
S[4432]=function(a)a:removeNote()a.proxy:clearMap()a.icon=nil a.currentSelectedItemPriceType=nil a.currentSelectedItemPriceMoney=nil a:removeFromParentAndCleanup(true)a.proxy=nil end
S[4433]=function(a)a:removeNote()a.star1:dispose()a.star2:dispose()a.panel:removeFromParentAndCleanup(true)a.proxy=nil super.dispose(a)end
S[4434]=function(a)g.assetManager:removeRes(baoxiangTX_A)g.assetManager:removeRes(baoxiangTX)g.assetManager:removeRes(baoxiangTX_A_1)g.assetManager:removeRes(baoxiangTX_A_2)g.assetManager:removeRes"common/BG_lianyufubenTX_2"end
S[4435]=function(a)
g.moduleManager.open(g.panelNameConst.chatPanel,{channel=g.chatConst.CHAT_TAB_PRIVATE,
toName=a._data.uname,quality=a._data.quality})
end
S[4436]=function(a)
regNotification(g.noteConst.USER_HEAD_CHANGE,a.refreshUserHead,a)
regNotification(g.noteConst.USER_HEADFRAME_CHANGE,a.refreshUserHeadFrame,a)
regNotification(NOTE_USERHEAD,a.addHeadHandler,a)
end
S[4437]=function(a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
if a._giftChangeNoteKey and g.noteConst[a._giftChangeNoteKey]then
removeNotification(g.noteConst[a._giftChangeNoteKey],a)
end
end
S[4438]=function(a)
super.dispose(a)
a.panel=nil
a.proxy.currentItem=nil
a.proxy=nil
a.currentItem=nil
a.callback=nil
a.itemId=nil
end
S[4439]=function(a)super.loadRes(a)g.assetManager:loadRes(chongwushengxingTX_bomb)g.assetManager:loadRes(chongwushengxingTX_juanzhou)g.assetManager:loadRes(hongzhuangTX_xishou)g.assetManager:loadRes(hongzhuangTX_fire)end
S[4440]=function(a)super.removeRes(a)g.assetManager:removeRes(chongwushengxingTX_bomb)g.assetManager:removeRes(chongwushengxingTX_juanzhou)g.assetManager:removeRes(hongzhuangTX_xishou)g.assetManager:removeRes(hongzhuangTX_fire)end
S[4441]=function(a)super.setBind(a)g.mainData.herosData:bindSetter("dataChangeFlag",a.update_Items,a)g.mainData.herosData:bindSetter("num",a.update_Items,a)end
S[4442]=function(a)
for b,c in ipairs(a:getSkillData())do
if a.progress_level>=c.require_level then
return g.databaseManager.skillReader:getRowById(c.gift_id)
end
end
end
S[4443]=function(a)
for b,c in ipairs(a:getSkillData())do
if a.progress_rank>=c.require_level then
return g.databaseManager.skillReader:getRowById(c.gift_id)
end
end
end
S[4444]=function(a)
for b,c in pairs(a.effect_name_map)do
g.assetManager:removeRes(string.format("common/%s",b))
end
a.effect_foot=nil
a.effect_book=nil
end
S[4445]=function(a)
if a._icon then
a._icon:removeFromParentAndCleanup(true)
end
a._icon=nil
if a._quality_icon then
a._quality_icon:removeFromParentAndCleanup(true)
end
a._quality_icon=nil
end
S[4446]=function(a)
if a._timeCloseLblAdapter then return end
a._timeCloseLblAdapter=LessTimeLabelAdapter:new()
a._timeCloseLblAdapter:regInfo(a.lb_time,a._lessTimerChangeFunc,a,a._lessTimerCloseComplete,a)
end
S[4447]=function(a)
if a.copyIcon then
a.shopIcon:removeFromParentAndCleanup(true)
a.shopIcon=nil
end
if a.functionIcon then
a.functionIcon:removeFromParentAndCleanup(true)
a.functionIcon=nil
end
end
S[4448]=function(a)if a.headImage1 then a.headImage1:removeFromParentAndCleanup(true)a.headImage1=nil end if a.headImage2 then a.headImage2:removeFromParentAndCleanup(true)a.headImage2=nil end end
S[4449]=function(a)
if a.iconTitle then
a.iconTitle:removeFromParentAndCleanup(true)
a.iconTitle=nil
end
if a.iconRTPath then
a.iconRTPath:removeFromParentAndCleanup(true)
a.iconRTPath=nil
end
end
S[4450]=function(a)if a.palyTab[1]==nil then return end a:setInfoData(a.palyTab[1])a:palyEffect()table.remove(a.palyTab,1)end
S[4451]=function(a)if not a._numLbl then return end local b=g.mainData.actBingoData:getDoubleStarNum()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4452]=function(a)if not a._numLbl then return end local b=g.mainData.actBingoData:getStarNum()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4453]=function(a)if not a._numLbl then return end local b=g.mainData.activitySaveGoldData:getScore()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4454]=function(a)if not a._numLbl then return end local b=g.mainData.activitySaveGoldData:getTicket()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4455]=function(a)if not a._numLbl then return end local b=g.mainData.dayTaskData:getSuperCheckInScore()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4456]=function(a)if not a._numLbl then return end local b=g.mainData.legionData:getGuildContribute()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4457]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getActivity_8years_exchange()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4458]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getActivity_8years_score()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4459]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getArenaCoin()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4460]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getBingFuCoin()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4461]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getBingshurCoin()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4462]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getBossCoin()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4463]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getBrochureCoin()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4464]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getBrochurePoint()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4465]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getClassicWarCoin()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4466]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getCrossTech()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4467]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getDarkGoldCoin()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4468]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getFame()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4469]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getFirstRideCoin()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4470]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getHeroSoul()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4471]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getHunshixilian_coin()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4472]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getNationalWarCoin()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4473]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getPetCoin()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4474]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getQushuiyanCoin()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4475]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getRebelCoin()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4476]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getSecret_pass_score()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4477]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getSkincoin_darkgold()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4478]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getSkincoin_gold()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4479]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getSkincoin_orange()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4480]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getSkincoin_purplen()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4481]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getSkincoin_red()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4482]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getSpiritCoin()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4483]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getTowerCoin()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4484]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getUnifyWorldCoin()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4485]=function(a)if not a._numLbl then return end local b=g.mainData.userdata:getWroldTeamCoin()b=g.util.dealNumToWanStr(b)a._numLbl:setText(b)end
S[4486]=function(a)
if not a._panel_myrank_item then
a:initSelfInfo()
end
if a._panel_myrank_item then
a._panel_myrank_item:setData(a.proxy.rankTabIndex,a.proxy:getSelfContent())
end
end
S[4487]=function(a)
if not a._targetBuilder then
a._targetBuilder=PathTargetBuilder:new({
mapIns=a.mapIns,
strategy=PathTargetHexStrategy:new({mapIns=a.mapIns})
})
end
end
S[4488]=function(a)
if(a.arm:isStarMax())then
return
end
a.proxy:sendUpgradeStarAwake(a.arm,function()a:update()a:showGiftPanel()end)
end
S[4489]=function(a)
if(a.arm:isStarMax())then
return
end
a.proxy:sendUpgradeStarTreasure(a.arm,function()a:update()a:showGiftPanel()end)
end
S[4490]=function(a)
if(a.armBg)then
a.armBg:dispose()
if a.armBg:getParent()then
a.armBg:removeFromParentAndCleanup(true)
end
a.armBg=nil
end
end
S[4491]=function(a)
if(a.armature)then
a.armature:dispose()
if a.armature:getParent()then
a.armature:removeFromParentAndCleanup(true)
end
a.armature=nil
end
end
S[4492]=function(a)local b=CCArray:create()b:addObject(CCFadeTo:create(30/FrameRate,.7*255))a.lay_bg:runAction(CCSequence:create(b))end
S[4493]=function(a)
local b=ImageView:create()
b:setAnchorPoint(ccp(0,0))
b:setPosition(ccp(25,25))
b:loadTexture("jsonUI/publicSource/icon/public_icon_plus.png")
return b
end
S[4494]=function(a)
local b=a._data["tempItemType"]
if g.priceTypeConst.HERO==b then
a:addHeroIcon()
elseif g.priceTypeConst.ITEM==b then
a:addItemIcon()
end
end
S[4495]=function(a)
local b=a.item.dbItem.fragment_id[1][1]
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=b})
end
S[4496]=function(a)local b=a:getCollectionFashionExStaticData()for c,d in ipairs(b)do if a:unlockFashionExById(d.id)then a:addCollectionAttr(d.active_attr_all)end end end
S[4497]=function(a)local b=a:getCollectionGodArmStaticData()for c,d in ipairs(b)do if a:unlockGodArmById(d.id)then a:addCollectionAttr(d.active_attr_all)end end end
S[4498]=function(a)local b=a:getCollectionHalidomStaticData()for c,d in ipairs(b)do if a:unlockHalidomById(d.id)then a:addCollectionAttr(d.active_attr_all)end end end
S[4499]=function(a)
local b=g.databaseManager.openSwitchReader:getRowById(g.openSwitchConst.NODE_195)["require_lv"]
if g.mainData.userdata.level>=b then
return true
end
return false,b
end
S[4500]=function(a)
local b=1
local c=a:getAllDbData()
for d,e in ipairs(c)do
if b<e.skill_group then
b=e.skill_group
end
end
return b
end
