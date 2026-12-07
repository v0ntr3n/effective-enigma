local S=require("packs.init").S
S[6001]=function(a)
if a.dbCityData then return a.dbCityData end
local b=g.databaseManager.unifyWorlCityReader
local c=b:getAllIds()
local d={}
for e,f in ipairs(c)do
local h=b:getRowById(f)
table.insert(d,h)
end
a.dbCityData=d
return d
end
S[6002]=function(a)
if a.dbConfigDatas then return a.dbConfigDatas end
local b=g.databaseManager.collectionConfigReader
local c=b:getAllIds()
local d={}
for e,f in ipairs(c)do
local h=b:getRowById(f)
table.insert(d,h)
end
a.dbConfigDatas=d
return d
end
S[6003]=function(a)
if a.dbFashionData then return a.dbFashionData end
local b=g.databaseManager.collectionFashionReader
local c=b:getAllIds()
local d={}
for e,f in ipairs(c)do
local h=b:getRowById(f)
table.insert(d,h)
end
a.dbFashionData=d
return d
end
S[6004]=function(a)if a.dbGodAnimalData then return a.dbGodAnimalData end local b=g.databaseManager.collectionGodAnimalReader local c=b:getAllIds()local d={}for e,f in ipairs(c)do local h=b:getRowById(f)table.insert(d,h)end a.dbGodAnimalData=d return d end
S[6005]=function(a)if a.dbGodArmData then return a.dbGodArmData end local b=g.databaseManager.collectionGodArmReader local c=b:getAllIds()local d={}for e,f in ipairs(c)do local h=b:getRowById(f)table.insert(d,h)end a.dbGodArmData=d return d end
S[6006]=function(a)
if a.dbGodFashionExData then return a.dbGodFashionExData end
local b=g.databaseManager.collectionFashionExReader
local c=b:getAllIds()
local d={}
for e,f in ipairs(c)do
local h=b:getRowById(f)
table.insert(d,h)
end
a.dbGodFashionExData=d
return d
end
S[6007]=function(a)if a.dbHalidomData then return a.dbHalidomData end local b=g.databaseManager.collectionHalidomReader local c=b:getAllIds()local d={}for e,f in ipairs(c)do local h=b:getRowById(f)table.insert(d,h)end a.dbHalidomData=d return d end
S[6008]=function(a)if a.dbPierreData then return a.dbPierreData end local b=g.databaseManager.collectionPierreReader local c=b:getAllIds()local d={}for e,f in ipairs(c)do local h=b:getRowById(f)table.insert(d,h)end a.dbPierreData=d return d end
S[6009]=function(a)
if a.dbPloyData then return a.dbPloyData end
local b=g.databaseManager.collectionPloyReader
local c=b:getAllIds()
local d={}
for e,f in ipairs(c)do
local h=b:getRowById(f)
table.insert(d,h)
end
a.dbPloyData=d
return d
end
S[6010]=function(a)
if a.rListData then return a.rListData end
local b=g.databaseManager.fiendRewardReader:getAllIds()
a.rListData={}
for c,d in ipairs(b)do
local e=g.databaseManager.fiendRewardReader:getRowById(d)
table.insert(a.rListData,e)
end
return a.rListData
end
S[6011]=function(a)
if a.rechargeDbData then return a.rechargeDbData end
a.rechargeDbData={}
local b=g.databaseManager.activityBackRechargeReader:getAllIds()
for c,d in ipairs(b)do
local e=g.databaseManager.activityBackRechargeReader:getRowById(d)
table.insert(a.rechargeDbData,e)
end
return a.rechargeDbData
end
S[6012]=function(a)
if g.mainData.userdata:getAllGold()>=a._spendNum then
if a._sureCb then
a._sureCb()
end
a:close()
return
end
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("world_team_23"),tip2=lang("shen_4")})
a:close()
end
S[6013]=function(a)
if not a.isActivate then return{}end
local b={}
for c,d in ipairs(a.data["attr"])do
local e=g.databaseManager.fashionBrightBookAttrReader:getRowById(d)
for f,h in ipairs(e["attr"])do
b[f]=h
end
end
return b
end
S[6014]=function(a)local b local c for d=1,2 do b=a.heroInfo:getLastWashId(a:weighProWash(d))if b then c=a:weighProWash(d)break end end if b then a.proxy:sendWashSave(a.heroInfo,c,function()a:onWashSaveFinish()end)end end
S[6015]=function(a)
local b=a.proxy.listTemp
local c=0
for d,e in ipairs(attack_sep_list)do
local f=a.panel:getUIByName("Label_shunxu"..e)
if(b[e])then
c=c+1
f:setText(attack_sep_str[c])
else
f:setText(" ")
end
end
end
S[6016]=function(a)
local b={}
b.type=g.modelConst.MT_NORMALEFFECT
b.motion_id="jiemianTX_yinbi"
b.path="main/"
a.copperSprite=g.actionDisplayManager:getActionSprite(b)
a.copperSprite:setPosition(ccp(0,0))
a.image_silver:addNode(a.copperSprite)
a.copperSprite:play()
end
S[6017]=function(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_thumbsup"]=function()a:like()end
b["Button_pageRight"]=function()a:pageChange(1)end
b["Button_pageLeft"]=function()a:pageChange(-1)end
return b
end
S[6018]=function(a)
local b={}
b["Button_chuji"]=function()a:mobaiHandler(1)end
b["Button_zhongji"]=function()a:mobaiHandler(2)end
b["Button_gaoji"]=function()a:mobaiHandler(3)end
b["Button_preview"]=function()a:scanHandler()end
return b
end
S[6019]=function(a)
local b={}
b["Button_confirm"]=function()a:onButtonConfirm()end
b["Button_cancel"]=function()a:onButtonCancel()end
b["Button_reduce"]=function()a:onButtonChangeNum(-1)end
b["Button_add"]=function()a:onButtonChangeNum(1)end
return b
end
S[6020]=function(a,b)
a._allUserList={}
a._allUserDict={}
for c,d in ipairs(type(b)=="table"and b or{})do
local e=UserOtherInfoDto:new(d)
table.insert(a._allUserList,e)
a._allUserDict[d.UserInfo.Uid]=e
end
end
S[6021]=function(a,b)
a._proxy:funcTip("任务/成就 - "..b)
a._curIndex=b
for c=1,#a._switchWidgetTab do
a._switchWidgetTab[c].lb_normal:setVisible(c~=b)
a._switchWidgetTab[c].lb_selected:setVisible(c==b)
end
a:refreshListView(a._curIndex)
end
S[6022]=function(a,b)
a._washData=a.item._washQualityData
if a._qualityLock then
local c=a._washData
local d=0
for e,f in pairs(c)do
if f.isOpen and f.att_quality and f.att_quality>=a._qualityLock then
d=d+1
end
end
a._curQualityHasNum=d
end
end
S[6023]=function(a,b)a:removeUserHead()a.userHead=b if a.userHead then a.userHead:setAnchorPoint(CCPoint(.5,.5))a.headPnl:addNode(a.userHead)UIEffectUtil:playFloat(a.headPnl,ccp(0,10),ccp(0,-10),1)end end
S[6024]=function(a,b)if a.armature_name then a.armature_name:removeFromParentAndCleanup(true)a.armature_name=nil end local c=b.name_art_effect if c then a.armature_name=UIEffectUtil:playArmature(c,nil,ccp(312,533),0,a.panel)a.armature_name:setScale(b.title_scale)end end
S[6025]=function(a,b)
if a.itemIcon==nil then
a.itemIcon=g.priceIconFactory:createIconById(g.priceTypeConst.HERO,b,1,g.priceTypeConst.TYPE_5)
a.img_icon:addChild(a.itemIcon)
else
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
a:addItemIcon(b)
end
end
S[6026]=function(a,b)
if b then
if not a.image_plus then
local c=a:_creatIconPlus()
a.image_plus=c
a._ui:addChild(c)
UIEffectUtil:playFadeOutAndFadeIn(c,1.5,1.5)
end
else
if(a.image_plus)then
a.image_plus:removeFromParentAndCleanup(true)
a.image_plus=nil
end
end
end
S[6027]=function(a,b)
local c=ImageView:create()
c:loadTexture(g.resPathConst.PublicSource.."icon/public_icon_redPoint.png")
local d=b:getSize()
local e=ccp(d.width*.5-12,-d.height*.5+10)
c:setPosition(e)
b:addChild(c)
return c
end
S[6028]=function(a,b)
local c=a:getArmExpGoods()
local d={}
local e=b
for f,g in ipairs(c)do
local h=math.floor(e/g.progress_exp)
e=e%g.progress_exp
table.insert(d,{g.id,h})
end
return d
end
S[6029]=function(a,b)
local c=b.data
if c then
local d=c[2]
if d then
a._proxy:updateLeader(d)
a._info_data=a._proxy:getInfoData()
local e=a._info_data["leader_name"]or""
a._panel:getUIByName("Label_guild_leader"):setText(e)
end
end
end
S[6030]=function(a,b)
local c=b["utid"]
local d=g.databaseManager.heroReader:getInfoById(c)
local e=d["sex"]
if b["dress_id"]then
local f=g.databaseManager.fashionReader:getRowById(b["dress_id"])
return f["model"][e]
else
return d["motion_id"]
end
end
S[6031]=function(a,b)
local c=g.mainData.bagData:getEquipsByType(b)
if(b==7)then
local d={}
for e,f in ipairs(c)do
if(f["dbItem"]["if_not_equip"]~=1)then
table.insert(d,f)
end
end
c=d
end
return c
end
S[6032]=function(a,b)local c={a.img_cost_on1,a.img_cost_on2}for d,e in pairs(c)do e:setVisible(false)end a._select_cost_type=b c[b]:setVisible(true)if a._select_cost_type==COST_ITEM then a.useType=a._first_cost_type else a.useType="money"end end
S[6033]=function(a,b)local c={}b=b or{}for d,e in ipairs(b)do if e==19029 then c[d]={g.priceTypeConst.DARK_GOLD_COIN,0,-1}else c[d]={g.priceTypeConst.ITEM,e,1}end end return c end
S[6034]=function(a,b,c)
super.ctor(a,b,c)
a.arm=c[1]
a.gift=c[2]
a.ispreview=c[3]
a.cb=c[4]
a.proxy=ArmColorGoldProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
S[6035]=function(a,b,c)
super.ctor(a,b,c)
a.arm=c[1]
a.gift=c[2]
a.ispreview=c[3]
a.cb=c[4]
a.proxy=ArmTrayGoldProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
S[6036]=function(a,b,c)
super.ctor(a,b,c)
a.arm=c[1]
a.gift=c[2]
a.ispreview=c[3]
a.cb=c[4]
a.proxy=AwakeGildGoldProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
S[6037]=function(a,b,c)
super.ctor(a,b,c)
a.arm=c[1]
a.gift=c[2]
a.ispreview=c[3]
a.cb=c[4]
a.proxy=BrochureProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
S[6038]=function(a,b,c)
super.ctor(a,b,c)
a.arm=c[1]
a.gift=c[2]
a.ispreview=c[3]
a.cb=c[4]
a.proxy=GodAnimalProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
S[6039]=function(a,b,c)
super.ctor(a,b,c)
a.arm=c[1]
a.gift=c[2]
a.ispreview=c[3]
a.cb=c[4]
a.proxy=GodArmProxy:ins()
a:initLayout()
a:setOutSideClose(true)
end
S[6040]=function(a,b,c)
super.ctor(a,b,c)
a.proxy=BagArmProxy:ins()
a._index=c and c.index or 1
a:initLayout()
a.armFlag=true
a.armFragmentFlag=true
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
S[6041]=function(a,b,c)
super.ctor(a,b,c)
a.proxy=BagAwakeProxy:ins()
a._index=c and c.index or 1
a.awakeFlag=true
a.awakeFragmentFlag=true
a:initLayout()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
S[6042]=function(a,b,c)
super.ctor(a,b,c)
a.proxy=BagGodProxy:ins()
a._index=c and c.index or 1
a.godFlag=true
a.godFragmentFlag=true
a:initLayout()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
S[6043]=function(a,b,c)
super.ctor(a,b,c)
a.proxy=BagPetProxy:ins()
a._index=c and c.index or 1
a.petFlag=true
a.petFragmentFlag=true
a:initLayout()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
S[6044]=function(a,b,c)
super.ctor(a,b,c)
a.proxy=BagSoulStoneProxy:ins()
a._index=c and c.index or 1
a:initLayout()
a.armFlag=true
a.armFragmentFlag=true
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
S[6045]=function(a,b,c)
super.ctor(a,b,c)
a.proxy=BagTreasureProxy:ins()
a._index=c and c.index or 1
a:initLayout()
a.treasureFlag=true
a.treasureFragmentFlag=true
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
S[6046]=function(a,b,c)
local d=false
local e=g.mainData.collectionData:getInfo()
if b and b~=""and EFFECTINDEXCHANGE[c]then
local f=e[tostring(EFFECTINDEXCHANGE[c])]
if f and g.util:getTblLen(f)>1 then
d=true
end
end
return d
end
S[6047]=function(a,b,c,d)
local e={}
for f,g in pairs(AttrConst.per_add_map)do
e[g]=AttrConst.per_final_map[f]
end
d[e[b]]=d[e[b]]and d[e[b]]*(1+c/10000)
end
S[6048]=function(a)a._img_arrow:stopAllActions()local b=1 local c=CCFadeIn:create(b)local d=CCFadeOut:create(b)local e=CCArray:create()e:addObject(c)e:addObject(d)a._img_arrow:runAction(CCRepeatForever:create(CCSequence:create(e)))end
S[6049]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_list,ActivityRechargeCell,330,25,1,510,0)
a._listViewAdapter:regScorllViewEventCb(a.scorllViewEvent,a)
a._listViewAdapter:setBoundariesGap(0,0,20,50)
a:resetData()
a:_startMotion()
end
S[6050]=function(a)
a._listViewAdapter_open=ListViewWithBaseCellAdapter:new()
a._listViewAdapter_open:regUI(a.ListView_open,HunshiTechOpenCell,135,5,1,150,0)
local b=a._proxy:getUnLockListData(a.techDto)
a._listViewAdapter_open:resetData(b)
a.ListView_open:setPositionX(72*(3-#b))
end
S[6051]=function(a)
a._panel=g.baseJsonUI:new("UI_heroDetail_star_talent")
a:addChild(a._panel)
a._panel_title=a._panel:getUIByName("Panel_4")
a._lb_title=a._panel:getUIByName("Label_title")
a._lb_title:setText(lang("hero_star_gift_name"))
a._container=a._panel:getUIByName("Panel_container")
end
S[6052]=function(a)
a.attr_BingShuProgress_addall={}
for b,c in ipairs(a["bingShu"])do
local d=c:getProgressAttrAllMap()
for e,f in pairs(d)do
a.attr_BingShuProgress_addall[f[1]]=(a.attr_BingShuProgress_addall[f[1]]or 0)+f[2]
end
end
end
S[6053]=function(a)
a.panel=g.baseJsonUI:new("UI_Bag_heroGuidePanel")
a.listview=a.panel:getUIByName("ListView_show")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,nil,102,2,1,465,2)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
end
S[6054]=function(a)
a.panel=g.baseJsonUI:new("UI_godarm_handbook_attrTitle")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.titlePnl=a.panel:getUIByName("Panel_title")
a.titleLab=a.panel:getUIByName("Label_title")
a.titleLab:setText(lang("translate_1118"))
end
S[6055]=function(a)
a.panel=g.baseJsonUI:new("UI_godarm_handbook_attrTitle")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.titlePnl=a.panel:getUIByName("Panel_title")
a.titleLab=a.panel:getUIByName("Label_title")
a.titleLab:setText(lang("ui_1505"))
end
S[6056]=function(a)
a.panel=g.baseJsonUI:new("UI_pet_handbook_attrTitle")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.titlePnl=a.panel:getUIByName("Panel_title")
a.titleLab=a.panel:getUIByName("Label_title")
a.titleLab:setText(lang("ui_1505"))
end
S[6057]=function(a)a:timeFinished()a._is_touched=false if a._used_num and a._used_num>0 then if not a._all_cost_material_ids then a._all_cost_material_ids={}end local b=a._all_cost_material_ids[a._cur_material_id]or 0 a._all_cost_material_ids[a._cur_material_id]=b+a._used_num end a:startSendServer()end
S[6058]=function(a)
if a._centerStarArmature1 or a._centerStarArmature2 then
if a._centerStarArmature1 then a._centerStarArmature1:setVisible(true)end
if a._centerStarArmature2 then a._centerStarArmature2:setVisible(true)end
return
end
a._centerStarArmature2=g.uiEffectUtil:playArmature("tianmingTX_zhongxin","tianmingTX_zhongxin",ccp(-3,0),1,a._fazhenImg)
end
S[6059]=function(a)
if not a.majorArm then
local b=g.mainData.herosData:getMajorHeroInfo()
a.majorArm=LihuiSprite:new()
a.majorArm:setId(b:getLihuiId())
a.heroPanel:addChild(a.majorArm)
a.majorArm:setScale(0.7)
else
a.majorArm:setVisible(true)
end
end
S[6060]=function(a)
if not g.mainData.legionCrossServerData:getGuildID()then
g.assetManager:addSpriteFrameByName("UI_clan")
g.assetManager:addSpriteFrameByName("clanBuilding")
g.stat.sendStat(g.pointConst.POINT_LEGION)
end
a:addNoter()
a:initLayout()
a:setOutSideClose(true)
sendNotification(g.noteConst.MAIN_UI_VISIBLE,false)
end
S[6061]=function(a)
local b=a.data.att_quality
local c=ccc3(SoulStoneConst.COLOR_TAB[b][1],SoulStoneConst.COLOR_TAB[b][2],SoulStoneConst.COLOR_TAB[b][3])
a.label_att_name:setColor(c)
a.label_att_num:setColor(c)
a.label_att_per:setColor(c)
end
S[6062]=function(a)
local b={}
b["Button_atk"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_def"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_nor"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_atkview"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_defview"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_norview"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[6063]=function(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_getExp"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_buyLv"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_explain"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_goto"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_getAll"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[6064]=function(a)
local b={}
b["Button_close"]=function()a:close()end
b["Button_filtrate"]=function()
if a.titleType<=3 then
g.moduleManager.open(g.panelNameConst.playerTitleFilterPanel,a)
else
g.moduleManager.open(g.panelNameConst.heroTitleFilterPanel,a)
end
end
return b
end
S[6065]=function(a)
local b={}
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add10"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
b["Button_reduce10"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
b["Button_min"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
b["Button_max"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
return b
end
S[6066]=function(a)
local b={}
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_reduce"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
b["Button_reduce10"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
b["Button_add"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
b["Button_add10"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
return b
end
S[6067]=function(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_genghuan"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_xiexia"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_jinjie"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_awake"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[6068]=function(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_refinery"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_addLimit"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_joss"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_sell"]=g.soundConst.SOUND_REFINERY_BTN
b["Button_compose"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[6069]=function(a)
local b={}
b["Image_head1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_head2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_head3"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_head4"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_left"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_right"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[6070]=function(a)
local b={}
b["Panel_role"]=function(...)
if a.npcData["extra"]["icuid"]==a.proxy.self_icuid then
a:touchSelfHero()
return
end
g.moduleManager.open(g.panelNameConst.royalCityPlayerInfoPanel,{npcData=a.npcData,heroInfo=a.heroInfo})end
return b
end
S[6071]=function(a)
local b={}
for c,d in ipairs(g.mainData.greatSealData:getGreatSeals())do
if d.isActivate then
if not(a.proxy.isHideEquip and d.formationPos and d.formationPos>0)then
table.insert(b,d)
end
end
end
a.bag_listViewAdapter:resetData(b)
end
S[6072]=function(a,b)
a._fightItems=a._fightItems or{}
if not a._fightItems[b]then
local c=a:_getItemByTimeState(b)
local d=c.class
fightitem=d:new()
a.Panel_bg:addChild(fightitem)
a._fightItems[b]=fightitem
end
return a._fightItems[b]
end
S[6073]=function(a,b)
if not b or type(b)~="table"then
return{}
end
local c={}
if b.item then
for d,e in pairs(b.item)do
table.insert(c,{g.priceTypeConst.ITEM,tonumber(d),tonumber(e)})
end
end
return c
end
S[6074]=function(a,b)local c for d,e in ipairs(a:getGemData())do if e.num>=2 and e.dbItem.after then c=e.dbItem.id break end end if c then a.currentSelectItemTid=c if b then b()end else g.alertSuspend:showAlert(lang"translate_1689")end end
S[6075]=function(a,b)
local c=b
a.tabIndex=b.tabId or 2
a.userData=g.mainData.superMapMapFodderData.userData
a.isCoor=b.isCoor
a.coorId=c.coorId
a.baseUserWarInfo=a._proxy.userData:getSelfBaseUserWarInfo()
a.configReader=g.databaseManager.clanContendReader:getRowById(1)
end
S[6076]=function(a,b)
local c=b.data
local d=a.userSelfInfo.BaseUserInfo.GuildId
if c.guildId==d then
return
end
local e=a.itemsData:getCityBuildIDsByGuildId(d)
for f,g in ipairs(e)do
if c.marchDto.TargetBuildId==g then
a:refreshItem(b.data)
end
end
end
S[6077]=function(a,b)
local c=b.data
local d=c.newSca
if d~=1 then
a.Panel_small_screen:setVisible(false)
else
a.Panel_small_screen:setVisible(true)
local e=ccp(a.mapInstance:getPosition())
local f=a:dealPosVec(e)
a.Panel_small_screen:setPosition(f)
end
end
S[6078]=function(a,b)
local c=b.data.dto
if c.AtkUid==a.userData.userSelfInfo.BaseUserInfo.Uid and c.DefUid==0 then
g.alertSuspend:showAlert(lang("translate_3611"))
if a._proxy.isAutoBattle then
a._proxy:autoAttackHandler()
else
a._proxy:setAutoCombat(false)
end
end
end
S[6079]=function(a,b)
local c=false
for d=1,3 do
local e=a.buddy[d]
if e and e~=0 then
local f=g.mainData.herosData:getHeroInfo(e)
if b==f.record.prototype then
c=true
break
end
end
end
if c then
a:setAttrBuddyAddAllCalculateFlag()
end
end
S[6080]=function(a,b)local c=0 if b==ChatConst.CHAT_TAB_WORLD then if#a.worldData>=50 then c=1 table.remove(a.worldData,1)end elseif b==ChatConst.CHAT_TAB_PRIVATE then if#a.privateData>=50 then c=1 table.remove(a.privateData,1)end end return c end
S[6081]=function(a,b)
local c=#b["des_replace"]
local d=b["desc"]
for e,f in ipairs(b["des_replace"])do
local g=a:getSkillValue(f,b["id"])
local h="%[data"..e.."%]"
d=string.gsub(d,h,g)
end
return d
end
S[6082]=function(a,b)
local c={}
for d,e in ipairs(b)do
if e==g.ranklistConst.ALL_PLATFORM then
if g.mainData.userdata.level>=g.databaseManager.currentConfigReader:getAllRankLevel()then
table.insert(c,e)
end
else
table.insert(c,e)
end
end
return c
end
S[6083]=function(a,b,c)a:_hideArrows()if c then return end a.pl_progress3:setVisible(true)local d=b[#b]for e,f in ipairs(d.pre_id)do local g=a.proxy:getCurHpById(f)<=0 a["pl_progress"..e]:setVisible(g)end end
S[6084]=function(a,b,c)
super.ctor(a)
a._allType=nil
a._cur_type_index=1
a._cur_index=1
a._btnList={}
a._proxy=RaffleProxy:ins()
a._proxy:checkDataAvialable(function(...)a:dataReady()end)
Logger.showInfo("self._data---%s",a._data)
end
S[6085]=function(a,b,c)
super.ctor(a)
a._proxy=CleanBattleBossProxy:ins()
a._dataClass=g.mainData.cleanBattleBossData
a._tempWidgetTable={}
a._curPage=c or-1
a._listView=nil
a._tabButtonList=nil
a._timeAdapter=nil
a._isInCd=false
a:dataReady()
end
S[6086]=function(a,b,c)super.ctor(a)a._proxy=CleanBattleBossProxy:ins()a._dataClass=g.mainData.cleanBattleBossData a._tempWidgetTable={}a._myInfo=c.myInfo a._enemyInfo=c.enemyInfo a._isTest=c.isTest a._cbFunc=c.cbFunc a:dataReady()end
S[6087]=function(a,b,c)
super.setData(a,b,c)
a:setAtkIsSelfData(b)
local d=b.BattleTime-g.timeUtil:getToday0AmTimeStamp(b.BattleTime)
a.Label_time1:setText(g.timeUtil:getTimeString(d))
a.Label_time2:setText(g.timeUtil:getTimeString(d))
end
S[6088]=function(a,b,c)
if b and c then
local d={}
for e,f in pairs(b)do
d[e]=f
end
for g,h in pairs(c)do
if not a:getIndexByGuildId(d,h["guild_id"])then
b[#b+1]=h
end
end
end
end
S[6089]=function(a,b,c)
if c then
a.mapIns=c
if a._targetBuilder.setMapIns then
a._targetBuilder:setMapIns(a.mapIns)
else
a._targetBuilder=PathTargetBuilder:new({mapIns=a.mapIns})
end
end
a:_rebuildPath(b or{})
a:stop()
a:startRoute()
end
S[6090]=function(a,b,c)
local d=a.listView:getCellByCellTypeFromPool("SoulStoneSelectItem")
if d~=nil then
return d
end
d=a.cellClass:new()
d:setCellType("SoulStoneSelectItem")
d.callback_close=function()a:close()end
d.formationPos=a.formationPos
d.pos=a.pos
return d
end
S[6091]=function(a,b,c)local d=#b.des_replace local e=b.desc for f,g in ipairs(b.des_replace)do local h=a:getSkillValue(g,b.id,c)local i="%[data"..f.."%]"e=string.gsub(e,i,h)end return e end
S[6092]=function(a,b,c)
local d={}
d.type=g.modelConst.MT_NORMALEFFECT
d.motion_id=b
d.path=c
a.effectSprite=g.actionDisplayManager:getActionSprite(d)
a:addNode(a.effectSprite)
a.effectSprite:play()
a:setSize(a.effectSprite:getContentSize())
end
S[6093]=function(a,b,c)
local d={}
for e=1,b-1 do
table.insert(d,c.strength_level_limit[e])
end
local f=0
for h,i in ipairs(d)do
f=f+g.databaseManager.levelUpExpReader:getTotalExpByIdAndLevel(c.en_id,i)
end
return f
end
S[6094]=function(a,b,c)local d="function fun(level,hero_level,hero_progress_level) local data %s return data end return fun"d=string.format(d,b)local e=loadstring(d)()if a.heroInfo then return e(a.heroInfo:getSkillLevel(c),a.heroInfo.level,a.heroInfo.evolve_level)else return e(1,1,0)end end
S[6095]=function(a,b,c,d)
if not b or not c or not d then
return
end
if a:checkIsHaveData(a._attack_team_key,b,c)then
for e,f in ipairs(a._attack_team_key[b][c])do
local g=f["uid"]
if d==g then
return e
end
end
end
end
S[6096]=function(a,b,c,d)
if not b or not c or not d then
return
end
if a:checkIsHaveData(a._defend_team_key,b,c)then
for e,f in ipairs(a._defend_team_key[b][c])do
local g=f["uid"]
if d==g then
return e
end
end
end
end
S[6097]=function(a)
a.image_red1:setVisible(a.armInfo:getMasterAlert(1)or false)
a.image_red2:setVisible(a.armInfo:getMasterAlert(2)or false)
a.image_red3:setVisible(a.armInfo:getMasterAlert(3)or false)
a.image_red4:setVisible(a.armInfo:getMasterAlert(4)or false)
end
S[6098]=function(a)a.img_red1:setVisible(a.godArmProxy:redPointWash(a.item))a.img_red2:setVisible(a.godArmProxy:redPointUpgrade(a.item))a.img_red3:setVisible(a.godArmProxy:redPointToRedGold(a.item))a.img_red3:setVisible(a.godArmProxy:redPointToRedGold(a.item))end
S[6099]=function(a)
a.panel=g.baseJsonUI:new("UI_royalCity_selectServerItem")
a:addChild(a.panel)
a.lb_serverName=a.panel:getUIByName("Label_serverName")
a.Button_server=a.panel:getUIByName("Button_server")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[6100]=function(a)
a.proxy.currentSelectedCellId=nil
a.proxy.currentSelectedCell=nil
a.proxy:clearIsNew(4)
a.awakeFlag=nil
a.awakeFragmentFlag=nil
if a._listViewAdapter2 then
a._listViewAdapter2:dispose()
a._listViewAdapter2=nil
end
super.dispose(a)
g.util:reload_scripts_dir(g.scriptPath,"/game/modules/bag/bagAwake")
end
S[6101]=function(a)if a.currentItem.item_type==g.priceTypeConst.ITEM then a.label_ownNum:setText(a:hasItemNum())a.label_name:setText(a.currentItem.itemData.dbItem.name)a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.currentItem.itemData.dbItem.quality)))end end
S[6102]=function(a)
if a.extendInfo then
a.arrowBtn:setPosition(ccp(285,-154))
a.infoImg:setScaleX(1)
a.arrowBtn:setScaleY(1)
else
a.arrowBtn:setPosition(ccp(19,-154))
a.infoImg:setScaleX(0)
a.arrowBtn:setScaleY(-1)
end
end
S[6103]=function(a)
if a.gradeReaderData then return a.gradeReaderData end
local b=g.databaseManager.worldChampionGradeReader:getAllIds()
local c={}
for d,e in ipairs(b)do
local f=g.databaseManager.worldChampionGradeReader:getRowById(e)
table.insert(c,f)
end
a.gradeReaderData=c
return a.gradeReaderData
end
S[6104]=function(a)
if a.tip==nil then
a.tip=a:newTip()
a:addNode(a.tip)
a.tip:setPosition(ccp(-5,a:getSize().height-a.tip:getContentSize().height+5))
else
a:clearNewTip()
a:addNewTip()
end
end
S[6105]=function(a)
local b,c=a:canGetReward()
if not b[1]then return end
local d=function()
g.rewardManager:addRewardsByFixTb(c,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)
a:tabsHandler(a.cur_index)
end
a.proxy:recvTaskReward(b,d)
end
S[6106]=function(a)
local b=HeadIcon:new()
local c={
utid=a.friendData.utid,
size=100,
quality=a.friendData.quality,
fashionId=a.friendData.dress_id,
frameId=a.friendData.avatar_id,
title_id=a.friendData.title_id
}
b:setData(c)
a:addUserHead(b)
end
S[6107]=function(a)local b=a._tb.copyChapterId a._proxy:setChapterId(b)a._openCopyId=a._tb.copyId a._proxy:setStronghId(a._openCopyId)if a._proxy:getStronghInfoByChapter(b)then a:dataReady()else a._proxy:checkDataAvialable(function()a:dataReady()end)end end
S[6108]=function(a)
local b=a:getRefineryAwake()
local c={}
local d=g.mainData.userdata.level>=50 and g.itemQualityConst.ITEN_QUALITY_PURPLE or g.itemQualityConst.ITEN_QUALITY_BLUE
for e,f in ipairs(b)do
if f.dbItem.quality<=d then
table.insert(c,f)
end
end
return c
end
S[6109]=function(a)local b=function()a._effect_util:playSucessEffect("hecheng",0)a:checkStatus()a:showInfo(a.currentData)local b=a._listViewLeftAdapter:getCellByIndex(a._listViewLeftAdapter:getSelectedIndex())if b then b:setStatus()end end a.proxy:activate(a.currentData,b)end
S[6110]=function(a)
local b=function()
local b=a:getMasterFun()
g.moduleManager.open(g.panelNameConst.armToRedOkPanel,{arm=a.arm,id_before=a.id_before,callback=b})
end
a.proxy:sendToRed(a.arm,function()b()a:close()end)
end
S[6111]=function(a)
local b={}
b["Button_paihang"]=function(...)g.moduleManager.open(g.panelNameConst.superMapRankPanel)end
b["Button_back"]=function(...)
local b=SuperMapTimeUtil:getcountDown()
if b==SuperMapConst.COMPETITION_PHASE.PREPARATION_PHASE then
a:backScene()
else
a:close()
end
end
return b
end
S[6112]=function(a)
local b={}
b["Button_select"]=
function()
local b={}
for c,d in ipairs(a.typeData)do
if d.bSelect then
b[c]=true
end
end
if next(b)~=nil then
a.parent:resetFilterData(b)
end
a:close()
end
return b
end
S[6113]=function(a,b)
super.ctor(a,b)
a.proxy=GoldShopProxy:ins()
a:_initShopConfig()
a:_initLayout()
a:check()
a.weekFlag=true
g.stat.sendStat(g.pointConst.POINT_SHOP_GOLD)
a.proxy:checkDataAvialable(function(...)a:init()end)
end
S[6114]=function(a,b)
table.sort(b,function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality<b.dbItem.quality
end
if a.dbItem.id~=b.dbItem.id then
return a.dbItem.id<b.dbItem.id
end
end)
end
S[6115]=function(a,b)
table.sort(b,function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality>b.dbItem.quality
end
if a.upgrade_level~=b.upgrade_level then
return a.upgrade_level>b.upgrade_level
end
return a.templateId>b.templateId
end
)
end
S[6116]=function(a,b)
if a._icon==nil then
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a._icon)
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b)
end
end
S[6117]=function(a,b)
if a._icon==nil then
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a._icon)
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:createIcon(b)
end
end
S[6118]=function(a,b)
if a.itemIcon==nil then
a.itemIcon=g.priceIconFactory:createIconById(g.priceTypeConst.HERO,b,1,g.priceTypeConst.TYPE_4,false)
a.img_icon:addChild(a.itemIcon)
else
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
a:addItemIcon(b)
end
end
S[6119]=function(a,b)
if b==1 or b==2 then
return a._rank_info[b]
else
if not a._reward_scan_info or not a._reward_scan_info[b]then
if not a._reward_scan_info then
a._reward_scan_info={}
end
a._reward_scan_info[b]=a:getRewardScanData(b)
end
return a._reward_scan_info[b]
end
end
S[6120]=function(a,b)if g.mainData.friendData:checkFriendLimit()then g.alertSuspend:showAlert(lang"friend_32",0,2)return end local c=function(c,d)a:onAddFriend(c,d,b)end g.network:sendMsg(g.netConst.CS_FRIEND_ADDFRIEND,c,{b.uid})end
S[6121]=function(a,b)
local c
if b==1 then
c=a.equipShow
else
c=a.equipAttr
end
if c~=0 then
local d=a.titleData[c]
if a:checkTitleAct(d)then
return d
else
if b==1 then
a.equipShow=0
else
a.equipAttr=0
end
return
end
else
return
end
end
S[6122]=function(a,b)
local c=a:_creatHeroSlot()
if(b%2==0)then
a.listView_right:pushBackCustomItem(c.heroSlotView.ui)
else
a.listView_left:pushBackCustomItem(c.heroSlotView.ui)
end
c:setIndex(b)
c:regTouchCallback(function()a:onTouchPos(b)end)
return c
end
S[6123]=function(a,b)local c=b.data for d,e in pairs(c)do a:slotAddItem(d,e)local f=a:getSlot(d)UIEffectUtil:playArmature("zhanhunxiangqianTX",nil,ccp(65,65),0,f._icon)end a.updateCallback()AudioEngine.playEffectByID(463)end
S[6124]=function(a,b)
local c=b.dbItem.composit_id
for d,e in pairs(a.bagSoulJadeMap)do
if c==e.templateId then
return true
end
end
local f=g.mainData.heroFormationData:getAllSoulJade()
for h,i in pairs(f)do
if c==i.templateId then
return true
end
end
return false
end
S[6125]=function(a,b)
local c=b.dbItem.composit_id
for d,e in pairs(a.bagSoulStoneMap)do
if c==e.templateId then
return true
end
end
local f=g.mainData.heroFormationData:getAllSoulStone()
for h,i in pairs(f)do
if c==i.templateId then
return true
end
end
return false
end
S[6126]=function(a,b)
local c=g.mainData.userdata.hero_partner_gold[b]
local d=g.mainData.userdata.hero_partner_map[b]
if(c==nil)then
return false
elseif(g.mainData.heroFormationData.partner[b]==nil)then
return(g.mainData.userdata.level>=d)
end
return false
end
S[6127]=function(a,b)
local c=0
local d=15
local e,f=g.richTextUtil:hypertextToTable(b)
local h=g.richTextUtil:createRichTextFromTable(e,CCSize(a._container:getSize().width-c-d,0),f)
h:setAnchorPoint(ccp(0,0))
return h
end
S[6128]=function(a,b)
local c=0
local d={}
local e=0
for f,g in pairs(b)do
if g.reinforce_level>1 then
c=c+g.reinforce_cost
end
if g.progress_exp>0 then
e=e+g.progress_exp
end
end
d=a:getArmExpReward(e)
return c,d
end
S[6129]=function(a,b,customLeft)
local c=customLeft or 150
local d=18
local e,f=g.richTextUtil:hypertextToTable(b)
local w=math.max(150,a._container:getSize().width-c-d)
local h=g.richTextUtil:createRichTextFromTable(e,CCSize(w,0),f)
h:setAnchorPoint(ccp(0,0))
return h
end
S[6130]=function(a,b)
local c=30
local d=30
local e,f=g.richTextUtil:hypertextToTable(b)
local h=g.richTextUtil:createRichTextFromTable(e,CCSize(a._container:getSize().width-c-d,0),f)
h:setAnchorPoint(ccp(0,0))
return h
end
S[6131]=function(a,b)
local c=85
local d=10
local e,f=g.richTextUtil:hypertextToTable(b)
local h=g.richTextUtil:createRichTextFromTable(e,CCSize(a._container:getSize().width-c-d,0),f)
h:setAnchorPoint(ccp(0,0))
return h
end
S[6132]=function(a,b)local c={}for d,e in pairs(a.fightlogic.corpseArray)do if not e.isEnemy then table.insert(c,e)end end a._selfLessHeroNum_daily=#c if a._tips_daily and(not tolua.isnull(a._tips_daily))then a._tips_daily:refreshLayout()end end
S[6133]=function(a,b,c)
super.ctor(a,b,c)
a.arm=c[1]
a.callback=c[2]
a.proxy=ArmEvolveProxy:ins()
a:loadRes()
a:initLayout()
a:initData()
regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)
end
S[6134]=function(a,b,c)
super.ctor(a,b,c)
a.arm=c[1]
a.callback=c[2]
a.proxy=ArmRedProxy:ins()
a:loadRes()
a:regNote()
a:initLayout()
a:initData()
a.master_level=a:getMasterLevel()
end
S[6135]=function(a,b,c)
local d=a.userData.userSelfInfo.BaseUserInfo.Uid
local e={b}
a.network:sendMsg(
g.netConst.CS_CC_MARCH,
function(b,d)
if b.err==0 then
if c then c()end
else
a:dealRespErrCode(b.err)
end
end,
e
)
end
S[6136]=function(a,b,c)
local d=c.dbItem.type
local e=BagItemCell
local f="BagItemCell"
if d==g.itemConsts.NORMAL_FRAGMENT then
e=BagItemFragmentCell
f="BagItemFragmentCell"
end
local h=a._listViewAdapter:getCellByCellTypeFromPool(f)
if h then return h end
h=e:new()
h:setCellType(f)
return h
end
S[6137]=function(a,b,c,d)
if a:checkCanPraise(b,c)then
local e=g.mainData.praiseData:getTypeByTabIndex(b)
g.network:sendMsg(g.netConst.CS_RANKLIST_PRAISE,
function(b,e)
a:onSucessPraise(b,c,d)
end,
{e,c})
return true
end
end
S[6138]=function(a,b,c,d)
local e=a.dbItem["attrBaseMap"][b]or 0
local f=a.dbItem["attrGrowMap"][b]or 0
local g=a.dbItem["attrProgressAddMap"][b]or 0
local h=(e+(c-1)*f+d*g)
return h
end
S[6139]=function(a,b,c,d,e)
a.panel._endedCbMap[b]=c
a.panel:_addEventFunc(b,d)
local f=e or g.soundConst.SOUND_UI_NORMAL_CLICK
a.panel._touchBeginSoundMap=a._touchBeginSoundMap or{}
a.panel._touchBeginSoundMap[b]=f
a.panel:_addEventFunc(b)
end
S[6140]=function(a)a._progress_add_bar:stopAllActions()a._lb_exp:stopAllActions()a._lb_lv_name:stopAllActions()a._lb_lv_name:setOpacity(255)a._lb_level:stopAllActions()a._lb_level:setOpacity(255)sendNotification(g.noteConst.ARM_ADD_ATT_PLAY_ACTION,false)sendNotification(g.noteConst.ARM_ADD_ATT_VISIBLE,false)a._is_animation=false end
S[6141]=function(a)
a._proxy=nil
a._cur_type=nil
a._member_type=nil
a._apply_type=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._member_list=nil
a._apply_list=nil
a._member_send_server=nil
a._apply_send_server=nil
a:removeNoter()
super.dispose(a)
end
S[6142]=function(a)
a.labelName=Label:create()
a.labelName:setFontSize(18)
a.labelName:setColor(ccc3(0xff,0xff,0xff))
a.labelName:setAnchorPoint(CCPoint(0.5,0))
a:addChild(a.labelName)
a.labelName:setText(" ")
a.labelName:setVisible(false)
end
S[6143]=function(a)
a.proxy.is_show_lihui=not a.proxy.is_show_lihui
local b=a.select_index
a.rotateList:resetData(a.dress_data_list)
a.rotateList:jumpToIndex(b)
a:update(b)
if(a.proxy.is_show_lihui)then
a.button_qiehuan:loadTextureNormal("jsonUI/publicSource/button/public_button_xiaoren.png")
else
a.button_qiehuan:loadTextureNormal("jsonUI/publicSource/button/public_button_lihui.png")
end
end
S[6144]=function(a)
a:_setInsScale()
a:_setInsOffset()
if(a._spine)then
return
end
if(not a._tileObjectDto)then
Logger.showFatal("没有找到地图对象信息")
return
end
local b=a:_getDb()
local c=b.cell_place_spine
a._itemHeight=0
if(not c)then
return
else
a:_loadSpine(c)
end
end
S[6145]=function(a)
a:removeNoter()
a._data=nil
for b=1,3 do
if a._listViewAdapter[b]then
a._listViewAdapter[b]:dispose()
a._listViewAdapter[b]=nil
end
end
if a._itemCostListView then
a._itemCostListView:dispose()
a._itemCostListView=nil
end
super.dispose(a)
end
S[6146]=function(a)
a:removeNoter()
a:removeResCache()
if a.colorHash then
for b,c in pairs(a.colorHash)do
if c.sp then
c.count=0
c.sp:removeFromParentAndCleanup(true)
end
end
a.colorHash=nil
end
a.color_graphs_nodes=nil
a.tileColorPath=nil
super.dispose(a)
end
S[6147]=function(a)regNotification(g.fightNote.FN_HEALTHCHANGE,a._healthChangeHandler,a)super.ctor(a,false)regNotification(g.fightNote.FN_HERODEATH,a._heroNumChangeHandler,a)regNotification(g.fightNote.FN_HEROREVIVE,a._heroNumChangeHandler,a)a.elite_data=proxy:getSelectPurgatoryData()a:_initFightTips()a:sceneReady()end
S[6148]=function(a)
if a._timeLblAdapter then
local b=g.mainData.superMapFodderData:getMatchConfigDB()
local c=g.timeManager:getServerTime()
local d=b.attackEnemy_time
local e=a.doBattleBeginArmyDto.BeginTime+d-c
a.Label_time:setText(g.timeUtil:getTimeString(e))
a._timeLblAdapter:setLessTime(e)
end
end
S[6149]=function(a)
if a.icon==nil then
a.icon=ShopItemIcon:new()
a.icon:setIconInfoByTb(a._data.rewardFormat,a:getTip())
a.img_slot:addChild(a.icon)
else
a.icon:setIconInfoByTb(a._data.rewardFormat,a:getTip())
end
a:addArmature()
end
S[6150]=function(a)
if hasNotification(g.noteConst.BAG_DATA_CHANGE,a)then
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
if hasNotification(g.noteConst.HUNSHI_TECH_REFRESH,a)then
removeNotification(g.noteConst.HUNSHI_TECH_REFRESH,a)
end
if hasNotification(g.noteConst.HUNSHI_TECH_GO,a)then
removeNotification(g.noteConst.HUNSHI_TECH_GO,a)
end
end
S[6151]=function(a)
if not g.mainData.legionCrossServerData:getGuildID()then
g.alertSuspend:showAlert(lang("legion_have_quit_legion"))
return
end
local b=g.mainData.legionCrossServerData:getGuildMemberType()
local c=g.databaseManager.clanCrossServerPrivilegeReader:refuseMember(b)
if c then
return true
else
g.alertSuspend:showAlert(lang("legion_refuse_apply_tips"))
return
end
end
S[6152]=function(a)local b=HeroSlotLock:new()b:banTouch()a.panel:getUIByName"Image_slot10":addChild(b)b:setPositionX(b.panel:getSize().width*-.5)b:setPositionY(b.panel:getSize().height*-.5)b.label_des:setText(lang"not_open")return b end
S[6153]=function(a)
local b=a.guildsData:getAllGuildInfoDtos()
local c={}
for d,e in pairs(b)do
c[d]=a.builderData:getCityBuildIDsByGuildId(d)
end
for f,g in pairs(c)do
local h=a:produceGraphs(g,f)
a.color_graphs[f]=h
end
end
S[6154]=function(a)local b=a.proxy:getActStageForTime()a.Label_time:setText(g.timeUtil:getTimeString(b))a:removeTime()a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)a._timeLblAdapter:setLessTime(b)end
S[6155]=function(a)
local b=a.proxy:getOnHookRewardData(a.buildInfo)
local c={}
for d,e in ipairs(b)do
local f={}
f.item=e
f.beginAccTime=a.beginAccTime
table.insert(c,f)
end
a._listViewRewardAdapter:resetData(c)
a._listViewRewardAdapter:centeringContents()
end
S[6156]=function(a)
local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_8YEARS)
if b~=nil then
a._timeConfig={}
a._timeConfig.startTime=b.startTime
a._timeConfig.endTime=b.endTime
a._timeConfig.needOpenTime=b.needOpenTime
a._webConfigData=b:getRowById(1)
a._hasInitConfigDBReader=true
end
end
S[6157]=function(a)
local b=g.mainData.herosData:getMajorHeroInfo()
local c={}
local d=b:getShowBaseAttr()
for e=1,4 do
local f=d[e]
local h=AttrCalculateUtil:getAttr(b,f)
c[f]=h
end
c["quality"]=b:getQuality()
return c
end
S[6158]=function(a)
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"
a.getIcon=ImageView:create()
a.getIcon:setAnchorPoint(CCPoint(0.5,0.5))
a.getIcon:loadTexture(b)
a.getIcon:setPosition(ccp(779,60))
a:addChild(a.getIcon)
a.getIcon:setVisible(false)
end
S[6159]=function(a)
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"
a.getIcon=ImageView:create()
a.getIcon:setAnchorPoint(CCPoint(0.5,0.5))
a.getIcon:loadTexture(b)
a.getIcon:setPosition(ccp(789,66))
a:addChild(a.getIcon)
a.getIcon:setVisible(false)
end
S[6160]=function(a,b)a.headImage=HeadIcon:new()local c={utid=b.UtID,size=66,quality=b.Quality,fashionId=b.DressID,frameId=b.AvatarID or 0,title_id=b.TitleID}a.headImage:setData(c)a.Image_tx:addChild(a.headImage)end
S[6161]=function(a,b)a.icon=BaseHeroIcon:new()a.icon:setHeroInfo(b)a.img_add:addChild(a.icon)a.icon:setTouchEnabled(true)a.icon:addTouchEventListener(function(b,c)a:onTouchHandle(b,c)end)a:checkMoney(b.record.hero_renascence_cost)end
S[6162]=function(a,b)a:removeHeroView()a.armature=LihuiSprite:new()a.armature:addFazhen()a.armature.fazhen:setPosition(ccp(0,29))a.armature:setId(b)a.panel_location:addChild(a.armature)a.armature:setPosition(ccp(0,0))end
S[6163]=function(a,b)
super.ctor(a)
a:addResCache()
b=b or{}
a.parent=b.parent
a.mapIns=b.mapIns
a.batchNode=nil
a.entities={}
a.entityPool={}
a.poolSize=b.poolSize or 50
a:initBatchNode()
a:initEntityPool()
end
S[6164]=function(a,b)
if a.icon==nil then
a.icon=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,b.id,1,g.priceTypeConst.TYPE_5)
a.img_slot:addChild(a.icon)
else
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
a:addItemIcon(b)
return
end
end
S[6165]=function(a,b)
if a.icon==nil then
a.icon=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,b.templateId,1,g.priceTypeConst.TYPE_5)
a.img_slot:addChild(a.icon)
else
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
a:addItemIcon(b)
return
end
end
S[6166]=function(a,b)if a.isBtnAvailable==true then if a:checkPetLevelUpRequest(a.item)==false then return end local c,d,e=a.item:getReinforceExp()if d>=e then b=0 end a.oldLv=c a.proxy:reinforce(a.item,b)a.isBtnAvailable=false end end
S[6167]=function(a,b)if g.stringUtil.utfStrLen(a.mainInputField:getText())>CHAT_INPUT_LIMIT-3 then g.alertSuspend:showAlert(string.format(lang"chat_20",CHAT_INPUT_LIMIT))else a.mainInputField:setText(a.mainInputField:getText().."#"..g.expressionConst.getNameById(b.data.faceId))end end
S[6168]=function(a,b)
if not b or type(b)~="table"then
return{},0
end
local c=b.copper or 0
local d={}
for e,f in pairs(b)do
d[e]=f
end
d.copper=nil
local h=g.util:parseDropsToTable(d)
return h,c
end
S[6169]=function(a,b)
if not tolua.isnull(a._itemIcon)then
a._itemIcon:removeFromParentAndCleanup(true)
a._itemIcon=nil
end
a._itemIcon=BaseItemWithNameIcon:new()
a._itemIcon:setTemplateId(b.dbItem.id,80)
a.img_gem:addChild(a._itemIcon)
a._itemIcon:setPositionY(-20)
end
S[6170]=function(a,b)
local c=b["data"]
for d,e in pairs(c)do
a:slotAddItem(d,e)
local f=a:getSlot(d)
UIEffectUtil:playArmature("zhanhunxiangqianTX",nil,ccp(65,65),0,f._icon)
end
a.updateCallback()
AudioEngine.playEffectByID(463)
end
S[6171]=function(a,b)
local c=g.databaseManager.currentConfigReader:getRecycleLevelLimit()
local d=g.mainData.userdata.level
local e={}
for f,h in ipairs(c)do
e[h[1]]=h[2]
end
if e[b]then
return e[b]<d
else
return true
end
end
S[6172]=function(a,b)local c=#b.des_replace local d=b.short_des for e,f in ipairs(b.des_replace)do local g=a:getSkillValue(f,b.id)local h="%[data"..e.."%]"if d~=nil then d=string.gsub(d,h,g)end end return d end
S[6173]=function(a,b)
local c={}
local d=math.ceil(#b/6)
for e=1,d do
c[e]={}
end
for f,g in ipairs(b)do
local h=math.ceil(f/6)
table.insert(c[h],g)
end
return c
end
S[6174]=function(a,b,c)
super.ctor(a)
a._data=c["data"]
a._pos=c["pos"]
a.hot_pos=c["hot_pos"]
a._proxy=RaffleProxy:ins()
Logger.showInfo("self._data---%s",a._data)
a:_initLayout()
a:setOutSideClose(true)
a:addNoter()
end
S[6175]=function(a,b,c)
super.ctor(a,b)
a._proxy=LegionCrossFreightProxy:ins()
a._dataClass=g.mainData.legionCrossFreightData
a._redPointTable={}
a.data={}
a.dbData={}
a.cartSpine=nil
a._isDeleted=false
a._runInfo={}
a:dataReady()
end
S[6176]=function(a,b,c)
super.setData(a,b,c)
if a._icon then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
a._icon=g.priceIconFactory:createIconByTable(b,a._sizeType,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a._icon)
end
S[6177]=function(a,b,c)
local d=Label:create()
d:setFontSize(c)
d:setColor(ccc3(0xff,0xff,0xff))
d:setAnchorPoint(ccp(0,0))
d:setText(b or" ")
g.util.addLabelStroke(d,ccc3(0x6c,0x47,0x17))
return d
end
S[6178]=function(a,b,c,d,e)
local f=b["exp"]
local h=b["level"]
d:setReinforceLevel(h,f)
if d.formationPos and d.formationPos>0 then
g.mainData.greatSealData:setCalculateFlag()
end
if e then
e(b)
end
sendNotification(g.noteConst.GREATSEAL_REINFORCE_OK,d)
end
S[6179]=function(a)
a.listView=a.panel:getUIByName("ListView_bg2")
a.formationBookItemGroup=FormationBookItemGroup:new()
a.formationBookItemGroup:init(a.listView)
a.formationBookItemGroup.selectBookCallback=function(b,c)a:onSelectBook(b,c)end
a.formationBookItemGroup:selectDefaultItem(g.mainData.heroFormationData.formationBookInfo:getCurIdIndex())
end
S[6180]=function(a)
a.rpNode_root=RpNode:new()
a.rpNode_root:setRootChangeCallback(function(b)a:onRpNodeRootChange(b)end)
a.rpNode_apply=RpNode:new()
a.rpNode_apply:setLeafCheckCallback(function()return a:checkHasApply()end)
a.rpNode_root:addChild(a.rpNode_apply)
a.rpNode_root:getState()
end
S[6181]=function(a)regNotification(g.noteConst.COMPOSE_ADD_ICON,a.onAddIcon,a)regNotification(g.noteConst.REFINERY_SHOW,a.onShowTip,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.updateRedPoint,a)regNotification(g.noteConst.HERO_NEW,a.updateRedPoint,a)regNotification(g.noteConst.HERO_DEL,a.updateRedPoint,a)end
S[6182]=function(a)
regNotification(g.noteConst.FORMATION_PARTNER_ON,a.sendPartnerOn,a)
regNotification(g.noteConst.FORMATION_PARTNER_ON_OK,a.onPartnerOnOK,a)
regNotification(g.noteConst.HERO_LV_UP_OK,a.refreshEncourageRedP,a)
regNotification(g.noteConst.FORMATION_HERO_HEROENCOURAGE_QUICK_LVUP,a.refreshEncourageRedP,a)
regNotification(g.noteConst.FORMATION_PARTNERS_DOWN,a.update,a)
end
S[6183]=function(a)
regNotification(g.noteConst.FORMATION_PARTNER_ON_OK,a.setDataToUI,a)
regNotification(g.noteConst.HERO_LV_UP_OK,a.setDataToUI,a)
regNotification(g.noteConst.FORMATION_HERO_HEROENCOURAGE_QUICK_LVUP,a.setDataToUI,a)
regNotification(g.noteConst.FORMATION_HERO_HEROENCOURAGE_UNLOCK,a.onUnlockGrade,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)
end
S[6184]=function(a)regNotification(g.noteConst.HERO_REMOVE_ARMING_OK,a.close,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)regNotification(g.noteConst.NOTE_WASH_OK,a.updateAttr,a)regNotification(g.noteConst.GODARM_ATTR_UPDATE,a.updateAttr,a)regNotification(g.noteConst.NOTE_WASH_SAVE_OK,a.updateAttr,a)end
S[6185]=function(a)
regNotification(g.noteConst.REBORN_CELL_SELECTED,a.onAddIcon,a)
regNotification(g.noteConst.REBORN_SHOW,a.onShowTip,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.updateRedPoint,a)
regNotification(g.noteConst.HERO_NEW,a.updateRedPoint,a)
regNotification(g.noteConst.HERO_DEL,a.updateRedPoint,a)
end
S[6186]=function(a)removeNotification(g.noteConst.HERO_ADD_HUNSHI_OK,a)removeNotification(g.noteConst.HERO_REMOVE_HUNSHI_OK,a)removeNotification(g.noteConst.HERO_TRANSFER_HUNSHI_OK,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.HUNSHI_REINFORCE_OK,a)removeNotification(g.noteConst.BROCHURE_PROGRESS_OK,a)removeNotification(g.noteConst.FORMATION_HERO_ON_OK,a)end
S[6187]=function(a)removeNotification(g.noteConst.HERO_ADD_HUNYU_OK,a)removeNotification(g.noteConst.HERO_REMOVE_HUNYU_OK,a)removeNotification(g.noteConst.HERO_TRANSFER_HUNYU_OK,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.HUNYU_REINFORCE_OK,a)removeNotification(g.noteConst.BROCHURE_PROGRESS_OK,a)removeNotification(g.noteConst.FORMATION_HERO_ON_OK,a)end
S[6188]=function(a)
if a._timeLblAdapter then
local b=g.databaseManager.clanContendReader:getRowById(1)
local c=g.timeManager:getServerTime()
local d=b.attackBuild_time
local e=a.doBattleBeginArmyDto.BeginTime+d-c
a.Label_32:setText(g.timeUtil:getTimeString(e))
a._timeLblAdapter:setLessTime(e)
end
end
S[6189]=function(a)
if a._timeLblAdapter then
local b=g.databaseManager.clanContendReader:getRowById(2)
local c=g.timeManager:getServerTime()
local d=b.attackBuild_time
local e=a.doBattleBeginArmyDto.BeginTime+d-c
a.Label_time:setText(g.timeUtil:getTimeString(e))
a._timeLblAdapter:setLessTime(e)
end
end
S[6190]=function(a)if a.is_item_levelUp then sendNotification(g.noteConst.ARM_DEVELOP_BAG_UPDATE)end a:removeNoter()if a._resourcesUI then a._resourcesUI:dispose()a._resourcesUI=nil end a.currentAdapterClass=nil a.uiAdapter=nil for b,c in pairs(a.adapterInsMap)do c:dispose()end a.adapterInsMap=nil end
S[6191]=function(a)
if(a._resourcesUI)then
a._resourcesUI:dispose()
a._resourcesUI=nil
end
a:removeRes()
a:clearEffectUtil()
a:removeNote()
local b=function()sendNotification(g.noteConst.HERO_DETAIL_CLOSE)end
a.proxy:sendSetRequest(function()b()super.close(a)end)
end
S[6192]=function(a)
local b,c=a.panel_hunli:getPosition()
local d=a.panel_hunli:getParent():convertToWorldSpace(ccp(b,c-50))
d=g.util:adapterPosition(d,false)
g.moduleManager.open(g.panelNameConst.soulJadeWashTips,{itemData=a.item,pos=d})
end
S[6193]=function(a)local b=CopyAccountDto:new()b.type=CopyAccountDto.TYPE_CLAN_BATTLE_BOSS b.score=100 b.resource=a._dataClass:getBossReward()b.backCb=function(...)g.moduleManager.close(g.panelNameConst.copySuccessPanel)end g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=b})end
S[6194]=function(a)
local b=a._dbReader
local c=function()
a._dataClass._cardDailyReward=true
a.btnState=3
a:initData()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b.privilege1)
g.rewardManager:addRewardsByFixTb(b.privilege1,false)
end
a._proxy:recvWeeklyCardDailyReward(b.privilege1,c)
end
S[6195]=function(a)
local b=a.panel:getUIByName("ListView_show")
b:setTouchEnabled(true)
a.chapterLVA=ListViewWithBaseCellAdapter:new()
a.chapterLVA:regUI(b,HeroTitleFilterItem,75,6,1,368,0)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[6196]=function(a)
local b=a.panel:getUIByName("ListView_show")
b:setTouchEnabled(true)
a.chapterLVA=ListViewWithBaseCellAdapter:new()
a.chapterLVA:regUI(b,PlayerTitleFilterItem,75,6,1,368,0)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[6197]=function(a)
local b=a.proxy.listTemp
for c,d in ipairs(pos_list)do
local e=b[d]
local f="solt"..d
local h=a[f]
if(e)then
local i=g.mainData.herosData:getHeroInfo(e)
h:addItem(i)
else
h:removeItem()
end
end
end
S[6198]=function(a)
local b=a:getAllItems()
local c={
smTiledMapIns=a,
builderItems=b
}
local d=a._map:getTileMaxZOrder()+g.superMapConst.ITEM_ZORDR_LV.builder
a.builderEffectCpt=SuperMapBuilderEffectCpt:new(c)
a._map:addChild(a.builderEffectCpt)
a._map:reorderChild(a.builderEffectCpt,d)
end
S[6199]=function(a)
local b=a:getAllItems()
local c={
smTiledMapIns=a,
builderItems=b
}
local d=a._map:getTileMaxZOrder()+g.superMapConst.ITEM_ZORDR_LV.builder
a.builderInfoCpt=SuperMapItemInfoCpt:new(c)
a._map:addChild(a.builderInfoCpt)
a._map:reorderChild(a.builderInfoCpt,d)
end
S[6200]=function(a)
local b=g.databaseManager.halidomSysReader:getRowById(a.data.halidom_id)
a.halidom_eff=HalidomIconEffect:new()
a.halidom_eff:setDbInfo(b,true)
a._panel_lh:addChild(a.halidom_eff)
a.label_title:setText(b.name)
a.label_content:setText(a.data.des or"")
end
S[6201]=function(a)local b=g.mainData.gameAssistantData:getCheckKaiInfo(a.__data.id)local c=function()a:updateKaiButton()end if not b and not a._copyId then local d=lang"translate_2315"g.alertSuspend:showAlert(d)return end a._proxy:sendSetOpen(a.__data.id,not b,c)end
S[6202]=function(a)
local b=g.resPathConst.UiSource.."friend/complete.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5));
a.icon:loadTexture(b)
a.icon:setPosition(ccp(398,57))
a:addChild(a.icon)
a.icon:setVisible(false)
end
S[6203]=function(a)
local b={}
b.Button_close=g.soundConst.SOUND_UI_NORMAL_BACK
b.Button_huigu=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_reward=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_rank_list=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_rank_listup=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_treasure_shop=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_juncang=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[6204]=function(a)
local b={}
b.type=g.modelConst.MT_NORMALEFFECT
b.motion_id="touxiangkuang_up"
b.path="MagicEffect/"
tmpa=g.actionDisplayManager:getActionSprite(b)
tmpa:playArmature("touxiangkuang_up")
tmpa:playArmatureWithIndex(0)
tmpa:play()
tmpa:setAnchorPoint(ccp(0.5,0.5))
tmpa:setScale(0.6)
return tmpa
end
S[6205]=function(a)
local b={}
b[1]={a._myCart,1}
b[2]={a._legionCart,2}
b[3]={a._specialCart,3}
b[4]={a._treasureCart,4}
b[5]={a._passengerTreasureCart,4}
return b or{}
end
S[6206]=function(a)
local b={}
b["Button_exit"]=function()
local b=g.moduleManager.moduleManagerController
local c=b.panelManager
if c:checkHasOpenPanel(g.panelNameConst.activityHunshixilianActMainPanel)then
sendNotification(g.noteConst.NOTE_ACTIVITY_HUNSHIXILIAN_ACT_REFRESH_WASH)
end
a:close()
end
b["Button_refinery"]=function()a:refinery()end
return b
end
S[6207]=function(a)
local b={}
b["Button_item"]=function()g.moduleManager.open(g.panelNameConst.babelTowerBag)end
b["Button_help"]=function()a:help()end
b["Button_fight"]=function()a:attack()end
b["Button_back"]=function()a:close()end
return b
end
S[6208]=function(a)
local b={}
b["Button_select"]=
function()
local b={}
for c,d in ipairs(a.typeData)do
if d.bSelect then
b[d.quality]=true
end
end
if next(b)~=nil then
a.parent:resetFilterData(b)
end
a:close()
end
return b
end
S[6209]=function(a)local b={}b["Panel_click"]=function()if a.data.server_id==g.mainData.userdata.server_id and a.data.pid==g.mainData.userdata.pid then return end a.data.panelType="all_platform"g.moduleManager.open(g.panelNameConst.ranklistFiendInfoPanel,a.data)end return b end
S[6210]=function(a)
local b={}
for c,d in pairs(a.position)do
if d then
local e=g.mainData.herosData:getHeroInfo(d)
local f=e["record"]["country"]
if(f)then
local h=b[f]or 0
b[f]=h+1
end
end
end
return b
end
S[6211]=function(a)
local b={}
for c,d in pairs(g.mainData.bagData.bagItemMap)do
if d.tempItemType==g.itemConsts.ITEM_TYPE_NORMAL or d.tempItemType==g.itemConsts.ITEM_TYPE_DIRECT then
if d.dbItem.sell and d.dbItem.sell==1 then
table.insert(b,d)
end
end
end
return b
end
S[6212]=function(a)
local b={}
for c,d in pairs(g.mainData.herosData.heroInfoMap)do
if not d.isProtagonist then
table.insert(b,d)
else
if(d:isHaveStar()or d:isAwaked()or d:isUpgrade())then
table.insert(b,d)
end
end
end
return b
end
S[6213]=function(a,b)
a._armBg=BaseItemBigIcon:new()
a._armBg:setTemplateId(b)
a._panel_arm:addChild(a._armBg,1)
a._armBg:playFloat()
if(ArmConst.isArm(a.arm.type))then
a._armBg:setScale(0.9)
else
a._armBg:setScale(1)
end
end
S[6214]=function(a,b)
table.sort(b,function(a,b)
if a.PvPKillNum~=b.PvPKillNum then
return a.PvPKillNum>b.PvPKillNum
end
if a.PvEKillNum~=b.PvEKillNum then
return a.PvEKillNum>b.PvEKillNum
end
if a.Power~=b.Power then
return a.Power>b.Power
end
end)
end
S[6215]=function(a,b)
if a._dto.score and a._dto.score>0 then
a._fameCell=a.CopyAccountCell:new()
a._fameCell:setData(nil,string.format(lang("translate_1834"),a._dto.score))
b:addChild(a._fameCell)
a._fameCell:setPositionX(-30)
end
end
S[6216]=function(a,b)
if a.itemIcon==nil then
a.itemIcon=g.priceIconFactory:createIconById(g.priceTypeConst.HERO_TITLE,b,1,g.priceTypeConst.TYPE_5,false)
a._img_icon:addChild(a.itemIcon)
else
a._img_icon:removeChild(a.itemIcon)
a.itemIcon=nil
a:addItemIcon(b)
end
end
S[6217]=function(a,b)
if a.phase==SuperMapConst.COMPETITION_PHASE.COMPETITION_PREPARE and b<61 then
a:showStartTimeTips(b)
elseif a.phase==SuperMapConst.COMPETITION_PHASE.CONFUSED_PHASE and b<61 then
a:showEndTimeTips(b)
end
if a.moshiFlag and b<6 then
a:moshiTipsShow(b)
end
return g.timeUtil:getTimeString(b)
end
S[6218]=function(a,b)
if a:checkIsLightenById(b)then return false end
if not a:checkCanLightById(b)then return false end
local c=g.databaseManager.astrolabeReader:getAstrolabeDto(b)
return g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.DESTINY_STAR,c.costStarNum,false)and g.spendManager:checkItemIsEnoughByFixTb(c.costItem,false)
end
S[6219]=function(a,b)
if b==nil then
a:upDateRound(3)
a:upDateScore(a._roundTest)
end
if a._bgSound then
AudioEngine.stopEffect(a._bgSound)
a._bgSound=nil
end
AudioEngine.pauseMusic()
local c=a._proxy:getFightEndData()
g.moduleManager.open(g.panelNameConst.legionCrossFreightRobResultPanel,c)
end
S[6220]=function(a,b)
if not b then return end
b:setVisible(false)
b:setPosition(ccp(0,0))
b.data={}
if#a.entityPool<a.poolSize then
table.insert(a.entityPool,b)
else
b:removeFromParentAndCleanup(true)
if b.dispose then
b:dispose()
end
end
end
S[6221]=function(a,b)
local c,d=g.richTextUtil:hypertextToTable(b)
local e=g.richTextUtil:createRichTextFromTable(c,CCSize(360,90),d)
e:setPosition(ccp(50,40))
e:setAnchorPoint(CCPoint(0,0))
a._layout:getUIByName("Image_bg2"):addChild(e)
end
S[6222]=function(a,b)
local c,d=g.richTextUtil:hypertextToTable(b)
local e=g.richTextUtil:createRichTextFromTable(c,CCSize(360,90),d)
e:setPosition(ccp(50,40))
e:setAnchorPoint(CCPoint(0,0))
a.panel:getUIByName("Image_bg2"):addChild(e)
end
S[6223]=function(a,b)
local c={}
local d={}
for e,f in pairs(g.mainData.bingFuData.bingFuMap)do
if f.isActivate then
if f.formationPos then
if f.formationPos~=b then
table.insert(d,f)
end
else
table.insert(c,f)
end
end
end
return c,d
end
S[6224]=function(a,b)
local c={}
local d={}
for e,f in pairs(g.mainData.bingShuData.bingShuMap)do
if f.isActivate then
if f.formationPos then
if f.formationPos~=b then
table.insert(d,f)
end
else
table.insert(c,f)
end
end
end
return c,d
end
S[6225]=function(a,b)
local c={}
local d={}
for e,f in pairs(g.mainData.jobData.jobSkillMap)do
if f.isActivate then
if f.formationPos then
if f.formationPos~=b then
table.insert(d,f)
end
else
table.insert(c,f)
end
end
end
return c,d
end
S[6226]=function(a,b)
local c={}
local d={}
for e,f in pairs(g.mainData.ployData.ployItemMap)do
if f.isActivate then
if f.formationPos then
if f.formationPos~=b then
table.insert(d,f)
end
else
table.insert(c,f)
end
end
end
return c,d
end
S[6227]=function(a,b)
local c={}
local d={}
local e,f=a:rebornGodGetReward(b)
for g,h in pairs(e)do
if h>0 then
c[g]=h
end
end
d=a:itemComposeTable({},a:godDecompose(c),f)
return d,c,f
end
S[6228]=function(a,b,c)
a._proxy:clearWidgetTable(a._tempWidgetTable)
a._tempWidgetTable={}
a._proxy:funcTip("创建奖励",b)
for d,e in ipairs(b)do
a._tempWidgetTable[d]=g.priceIconFactory:createIconByTable(e,c,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
end
end
S[6229]=function(a,b,c)
local d="item"
local e=a._list_adapter:getCellByCellTypeFromPool(d)
if e then
return e
end
local f=nil
if SwapConst.USE_ADD==a._use_type then
f=SwapSelectAddCell:new()
elseif SwapConst.USE_SELECT==a._use_type then
f=SwapSelectToCell:new()
end
f:setCellType(d)
return f
end
S[6230]=function(a)a._lb_level:setText" "a._lb_cost:setText" "a._progress_bar:setPercent(0)a._lb_exp:setText" "a:clearMaterial()a._proxy.baoWuMatrialMap={}a._proxy.baoWuMatrialIndex={}a._matrial_temp={}a._add_level=nil if a._progress_adapter then a._progress_adapter:removeTimer()end end
S[6231]=function(a)
a._tabButtonList=TabButtonList:new()
a._tabButtonList:setAllDefaultSound()
local b={}
b[a.btn_listPersonal]=function()a:changePageCallback(a._dataClass.PERSONAL)end
b[a.btn_listLegionVs]=function()a:changePageCallback(a._dataClass.LEGION_VS)end
a._tabButtonList:setButtons(b)
end
S[6232]=function(a)
a._tabButtonList=TabButtonList:new()
a._tabButtonList:setAllDefaultSound()
local b={}
b[a.btn_personal]=function()a:changePageCallback(a._dataClass.PERSONAL)end
b[a.btn_legionVs]=function()a:changePageCallback(a._dataClass.LEGION_VS)end
a._tabButtonList:setButtons(b)
end
S[6233]=function(a)
a.panel=g.baseJsonUI:new("UI_arm_colorGold_attr")
a.panel:getUIByName("Image_title1"):setVisible(false)
a.panel:getUIByName("Image_deco3"):setVisible(false)
a.panel:getUIByName("Image_deco4"):setVisible(false)
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
S[6234]=function(a)
a.panel=g.baseJsonUI:new("UI_brochure_traygold_attr")
a.panel:getUIByName("Image_title1"):setVisible(false)
a.panel:getUIByName("Image_deco3"):setVisible(false)
a.panel:getUIByName("Image_deco4"):setVisible(false)
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
S[6235]=function(a)
super.ctor(a)
a:loadRes()
a._effect_cache={}
a._streak_name_talbe={}
a._streak_name_talbe[1]="juntuanzhanTX_miaosha"
a._streak_name_talbe[2]="juntuanzhanTX_shuangsha"
a._streak_name_talbe[3]="juntuanzhanTX_sansha"
a._streak_name_talbe[4]="juntuanzhanTX_sisha"
a._streak_name_talbe[5]="juntuanzhanTX_wusha"
a._streak_name_talbe[6]="juntuanzhanTX_liusha"
end
S[6236]=function(a)
super.sceneReady(a)
local b=a._proxy:getIsOpenNotice()
if not b then
local c=a._proxy:getInfoData()
local d=c["post"]
if d and string.len(d)>0 then
g.moduleManager.open(g.panelNameConst.legionCrossServerAnnouncementPanel)
a._proxy:setIsOpenedNotice(true)
end
end
end
S[6237]=function(a)
if a._bgSprite~=nil then a._bgSprite:dispose()end
a._bgSprite=nil
if a._starInfo then
a._starInfo:dispose()
end
a._starInfo=nil
if a._panel and a._panel:getParent()then
a._panel:removeFromParentAndCleanup(true)
end
a._panel=nil
super.clear(a)
end
S[6238]=function(a)
if a.effectSprite then return end
local b={}
b.type=g.modelConst.MT_NORMALEFFECT
b.motion_id="newziUI"
b.path="common/"
a.effectSprite=g.actionDisplayManager:getActionSprite(b)
a.effectSprite:setPosition(ccp(180,70))
a:addNode(a.effectSprite)
a.effectSprite:play()
end
S[6239]=function(a)if a.type==TYPE_FORMATION then a.itemList=g.mainData.heroFormationData:getAllYanWu()for b,c in ipairs(a.itemList)do if a.item==c then a.item_index=b break end end a.queue=CircularQueue:new()a.queue:init(a.itemList,a.item)end end
S[6240]=function(a)
local b=a._other.hasMoney or{}
if next(b)then
local c=b.type
local d=b.price
a.img_gold:loadTexture(g.priceIconFactory:getPriceIconPath(c))
a.lb_gold:setText(d)
end
a:setListViewPos(a._data)
a._listViewAdapter:resetData(a._data)
end
S[6241]=function(a)
local b=a:mapToTable(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_AWAKE))
a:sortArmItemLower(b)
local c={}
for d,e in ipairs(b)do
if e.dbItem.if_refinery==1 and not e:isUpGold()then
table.insert(c,e)
end
end
return c
end
S[6242]=function(a)
local b=g.databaseManager.currentConfigReader:getRowById(1)
local c=b.technology_item
local d=b.hunshi_itemRatio1
local e=b.hunshi_itemRatio2
if a:isUpgradeMaxLv()then return 0 end
local f=a.dbData.skill_lvUpExp[tonumber(a.curLevel)+1]-a.curExp
return f/d,f/e
end
S[6243]=function(a)
local b=g.mainData.actHeroesTreasureData:getActStageForTime()
a.Label_time:setText(g.timeUtil:getTimeString(b))
a:removeTime()
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(b)
end
S[6244]=function(a)
local b={}
local c,d=a:getRoundAndBeiginTime()
for e=1,a:getTotalSession()do
local f=d+config.week_battle_day[e]*SECONEDS_DAY
f=g.timeUtil:getDateByTime(f)
b[e]=string.format("%s.%s",f.month,f.day)
end
return b
end
S[6245]=function(a)
local b={}
local c=g.databaseManager.heroDressReader:getAllIds()
for d,e in ipairs(c)do
local f=g.databaseManager.heroDressReader:getRowById(e)
if f.dress_type==4 then
local h=HeroSkinItem:new()
h:setDBItem(f)
b[e]=h
end
end
return b
end
S[6246]=function(a)
local b={}
local c={800001,800002,800003}
for d,e in ipairs(c)do
local f=g.databaseManager.brochureInfoReader:getRowById(e)
table.insert(b,f)
end
table.sort(b,function(a,b)
return a.enhance_provide_exp>b.enhance_provide_exp
end)
return b
end
S[6247]=function(a,b)
a._devilCell=a.CopyAccountCell:new()
a._devilCell:setData(g.priceTypeConst.DEVIL_COIN,a._dto.devil_coin)
b:addChild(a._devilCell)
a._itemCell=a:_createDropItemCell3(a._dto.drop_item,false)
a._itemCell:setPositionX(150)
b:addChild(a._itemCell)
end
S[6248]=function(a,b)b=a:weighProWash(b)if a.heroInfo:isWashAttrOpen(b)==false then return end local c=a.heroInfo:getLastWashId(a.select_attr_index)local d=a.select_attr_index>2==a.isProWash if c and d then g.alertSuspend:showAlert(lang"translate_860")return end a:selectAttrItem(b)end
S[6249]=function(a,b)
if a._curGrade==a._proxy:getCurGrade()and not b then return end
a._curGrade=a._proxy:getCurGrade()
local c=a._proxy:getGradeDataByID(a._curGrade)["rank_name"]
a.Label_rank_name:setText(c)
a._proxy:getPromotionInfo(function()a:freshHeroItem()end)
end
S[6250]=function(a,b)
if b then
if not a.lock then
a.lock=HeroSlotLock:new()
a.lock:banTouch()
a.lock:setOpenLevel(a.openLevel)
a._ui:addChild(a.lock)
end
else
if(a.lock)then
a.lock:removeFromParentAndCleanup(true)
a.lock=nil
end
end
end
S[6251]=function(a,b)
if b then
local c=""
if LegionCrossServerConst.LEADER==b then
c=lang("legion_reset_leader")
elseif LegionCrossServerConst.VICE_LEADER==b then
c=lang("leigon_appoint_vice_leader")
elseif LegionCrossServerConst.ELDERS==b then
c=lang("leigon_appoint_elders")
elseif LegionCrossServerConst.ORDINARY_MEMBER==b then
c=lang("legion_demoted_member")
end
a._btn_position:setTitleText(c)
end
end
S[6252]=function(a,b)
if g.stringUtil.utfStrLen(a.mainInputField:getText())>CHAT_INPUT_LIMIT-3 then
g.alertSuspend:showAlert(string.format(lang("chat_20"),CHAT_INPUT_LIMIT))
else
a.mainInputField:setText(a.mainInputField:getText().."#"..g.expressionConst.getNameById(b.data.faceId))
end
end
S[6253]=function(a,b)
if not b then
return
end
if b>=6 then
return g.soundConst.SOUND_LEGION_BATTLE_KILL_6
elseif b>=5 then
return g.soundConst.SOUND_LEGION_BATTLE_KILL_5
elseif b>=4 then
return g.soundConst.SOUND_LEGION_BATTLE_KILL_4
elseif b>=3 then
return g.soundConst.SOUND_LEGION_BATTLE_KILL_3
elseif b>=2 then
return g.soundConst.SOUND_LEGION_BATTLE_KILL_2
else
return g.soundConst.SOUND_LEGION_BATTLE_MIAOSHA
end
end
S[6254]=function(a,b)local c=a.datas[tostring(b)]if not c then return false end if c.daily_reward==0 then return true end if not c.active_three then return false end for d,e in pairs(c.active_three)do if e.isGet==1 and e.isReceive==0 then return true end end return false end
S[6255]=function(a,b)
local c=a:getGreatSealExpGoods(b)
local d={}
local e=b.reinforce_exp
for f,g in ipairs(c)do
local h=math.floor(e/g["enhance_provide_exp"])
e=e%g["enhance_provide_exp"]
if h>0 then
d[g.id]=h
end
end
return d
end
S[6256]=function(a,b)
local c=b.dbItem.goup_item
local d={}
for e,f in ipairs(c)do
local h=g.itemFactory:getRecord(f)
table.insert(d,h)
end
table.sort(d,function(a,b)
return a["enhance_provide_exp"]>b["enhance_provide_exp"]
end
)
return d
end
S[6257]=function(a,b)
local c=b[1]
local d={}
d.dbItem=g.itemFactory:getRecord(c.dbItem.befor_id)
d.templateId=c.dbItem.befor_id
d.reinforce_exp=c.reinforce_exp
d.progress_level=c.progress_level
d.break_level=d.dbItem.break_level
return a:rebornPet({d})
end
S[6258]=function(a,b)
local c=0
local d=0
for e,f in pairs(b)do
local g=f.record.refinery_reward
if#g>0 then
for h,i in ipairs(g)do
c=i[1]
d=d+i[3]
end
else
return{}
end
end
return{c,d}
end
S[6259]=function(a,b)
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=a:getMotionId(b)
c.path="hero/"
local d=g.actionDisplayManager:getActionSprite(c)
d:playArmature(g.fightConst.STAND_)
d:dispose()
a.pl_heroPosition:addNode(d)
d:setScale(0.8)
end
S[6260]=function(a,b,c)
super.ctor(a,b,c)
a.beforeAttr={}
a.afterAttr={}
a.arm=c[1]
a.callback=c[2]
a.proxy=SpiritProxy:ins()
a:loadRes()
a:initLayout()
a:initData()
a:regNote()
end
S[6261]=function(a,b,c)
super.setData(a,b,c)
a._data=b
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a.lb_name:setText(b.dbItem.name)
a.lb_des:setText(b.dbItem.des)
a:addItemIcon(b)
end
S[6262]=function(a,b,c)
local d=#b["des_replace"]
local e=b["desc"]
for f,g in ipairs(b["des_replace"])do
local h=a:getSkillValue(g,b["id"],c)
local i="%[data"..f.."%]"
e=string.gsub(e,i,h)
end
return e
end
S[6263]=function(a,b,c)
local d="function fun(level,hero_level,hero_progress_level) local data %s return data end return fun"
d=string.format(d,b)
local e=loadstring(d)()
if(a.heroInfo)then
return e(a.heroInfo:getSkillLevel(c),a.heroInfo["level"],a.heroInfo["evolve_level"])
else
return e(1,1,0)
end
end
S[6264]=function(a,...)
super.ctor(a,...)
a._points=nil
a._chapterId=nil
a._maxSize={0,0}
a._sceneArmatureContainer=Layout:create()
a:addChild(a._sceneArmatureContainer)
a._pointContainer=Layout:create()
a:addChild(a._pointContainer)
g.assetManager:loadRes(COPY_SWORD_ARMATURE_URL)
end
S[6265]=function(a)
a.Button_have:setVisible(false)
a.Image_received:setVisible(false)
a.Button_go:setVisible(false)
if a.data:getReceive()then
a.Image_received:setVisible(true)
elseif a.cur_stage_score>=a.data.dbData.request then
a.Button_have:setVisible(true)
else
a.Button_go:setVisible(true)
end
end
S[6266]=function(a)
a.listview_buff:removeAllItems()
local b=a:getBuffData()
if#b>0 then
for c,d in ipairs(b)do
local e=BabelTowerPVPBuffCell:new()
e:setData(d)
a.listview_buff:pushBackCustomItem(e)
end
a.lb_state:setVisible(false)
else
a.lb_state:setVisible(true)
end
end
S[6267]=function(a)a.tabButtons:resetBtnVisible()local b={}if a.is_other_view then b[PAGE_STRENGTH]=true b[PAGE_ADVANCE]=true b[PAGE_GUIDE]=true end if not a.item.isActivate then b[PAGE_STRENGTH]=true b[PAGE_ADVANCE]=true end if next(b)then a.tabButtons:setBtnVisible(b)end end
S[6268]=function(a)a:clearItem()if a.refineryItem==nil then a.refineryItem=RefineryItemPanel:new()a.layer:addChild(a.refineryItem)a.refineryItem.shakeScreen=function()a:shakeScreen()end end a.refineryItem:setVisible(true)a.refineryItem:init_index(a.currentSelectedButton)a.refineryItem:refreshBtnState()end
S[6269]=function(a)
a:removeHeadIcon()
a._head_icon=g.userHeadManager:getUserHead(nil,nil,100,100,a.data["utid"],nil,1,a.data["dress_id"])
a._head_icon:ignoreAnchorPointForPosition(false)
a._head_icon:setAnchorPoint(ccp(0.5,0.5))
a._img_iconBg:addNode(a._head_icon)
end
S[6270]=function(a)
super.ctor(a)
a._proxy=LegionCrossFreightProxy:ins()
a._dataClass=g.mainData.legionCrossFreightData
a._listViewLeaderHeadIcon=nil
a._listViewLeaderReward=nil
a._listViewPassengerHeadIconTab={}
a._listViewPassengerRewardTab={}
a._rewardIcon=nil
a._isLeader=false
a._index=-1
a._carriageIndex=0
a:initCellUI()
end
S[6271]=function(a)if a._have_items then local b=g.databaseManager.normalInfoReader:getIdsByType(g.itemConsts.NORMAL_ARM_EXP)for c,d in pairs(b)do local e=g.mainData.bagData:getNumByTempId(d)a._marterial_nums[d]=e a:updateMaterialItems(d)end else a:initMaterialItems()a._have_items=true end end
S[6272]=function(a)if a._nextStr then if a._nextStr=="showBuyPanel"then g.moduleManager.open(g.panelNameConst.legionCrossFreightBuyPanel)elseif a._nextStr=="showCartDetail"and a._nextData then local b=a._nextData.cart_id local c=a._dataClass:getCartConfigDataById(a._nextData.cart_tid)a._proxy:getCartDataRequest(b,c.cartType)end end end
S[6273]=function(a)
if a.armBg==nil then
a.armBg=BaseItemBigIcon:new()
a.armBg:setItemInfo(a._data)
a.armBg:playFloat()
a.panel_bigIcon:addChild(a.armBg)
else
a.panel_bigIcon:removeChild(a.armBg)
a.armBg:dispose()
a.armBg=nil
a:_addArmBg()
end
end
S[6274]=function(a)
if g.spendManager:checkItemIsEnoughByInfo(a.cost[2],a.cost[3])then
if a._sureCb then
a._sureCb()
end
return a:close()
end
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a.cost[2]})
a:close()
end
S[6275]=function(a)
if g.util:checkBagsFullByRewards(a.reward)then
return
end
if a.ware_buy_type==2 then
g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a.reward,id=a.id,sureCb=function(b)
a:onChooseCall({data=b})
end})
else
a:onGet()
end
end
S[6276]=function(a)local b,c,d=a._arm:getReinforceExp()local e=a._arm:getReinforceMax()local f=a._arm.dbItem.en_id local h=0 local i i=e for j=b,i do h=h+g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(f,j)end a.onceExpLimit=h end
S[6277]=function(a)
local b=a.proxy:getCurHpById(a.record.id)
local c=a.proxy:getMaxHpById(a.record.id)
a.hp=math.ceil(b/c*100)
a._bar:setPercent(a.hp)
a.Label_hpNum:setText(a.hp.."%")
a:setDefeatState(b)
end
S[6278]=function(a)
local b=a:getCollectionFashionStaticData()
for c,d in ipairs(b)do
if a:unlockFashionById(d.id)then
a:addCollectionAttr(d.active_attr_all)
for e,f in ipairs(d.active_gift)do
local h=g.databaseManager.herogiftReader:getRowById(f).attri_ids
a:addCollectionAttr(h)
end
end
end
end
S[6279]=function(a)
local b=a:getCollectionGodAnimalStaticData()
for c,d in ipairs(b)do
if a:unlockGodAnimalById(d.id)then
a:addCollectionAttr(d.active_attr_all)
for e,f in ipairs(d.active_gift)do
local h=g.databaseManager.herogiftReader:getRowById(f).attri_ids
a:addCollectionAttr(h)
end
end
end
end
S[6280]=function(a)local b=g.mainData.unifyWorldData:calculateScoreMap()a._lb_lian_score:setText(b["1"]..(a.proxy:getInfo().country_id==1 and lang"translate_2991"or""))a._lb_dong_score:setText(b["2"]..(a.proxy:getInfo().country_id==2 and lang"translate_2991"or""))end
S[6281]=function(a)
local b=g.resPathConst.PublicSource.."icon/public_icon_redPoint.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0,0));
a.icon:loadTexture(b)
a.icon:setPosition(ccp(295,160))
a.panel:addChild(a.icon)
a.icon:setVisible(false)
end
S[6282]=function(a)local b={}b.Button_back=function()a:close()end b.Button_left=function()a:leftHandler()end b.Button_right=function()a:rightHandler()end b.Button_change=function()a:onButtonChange()end b.Button_takeOff=function()a:onButtonTakeOff()end return b end
S[6283]=function(a)
local b={}
for c=1,channel_num do
b[c]=c
end
a.pool={}
a.pool_index=1
while(#b>0)do
local d=math.random(1,#b)
table.insert(a.pool,b[d])
table.remove(b,d)
end
end
S[6284]=function(a)
local b={}
local c=g.databaseManager.mainMenuButtonReader:getRowById(2)
for d=1,c["button_number"]do
if a:checkBtnShowByBtnData(c["button_"..d])==nil or a:checkBtnShowByBtnData(c["button_"..d])then
table.insert(b,c["button_"..d])
end
end
return b
end
S[6285]=function(a,b)
a:_removeHeadImage()
a.headImage=HeadIcon:new()
local c={
utid=b.UtID,
size=90,
quality=b.Quality,
fashionId=b.DressID,
frameId=b.AvatarID or 0,
title_id=0
}
a.headImage:setData(c)
a.Image_iconBg:addChild(a.headImage)
end
S[6286]=function(a,b)
table.sort(b,function(a,b)
if a.isGet~=b.isGet then
if b.isGet then
return true
end
if a.isGet then
return false
end
end
if tonumber(a.id)~=tonumber(b.id)then
return tonumber(a.id)<tonumber(b.id)
end
end)
end
S[6287]=function(a,b)
table.sort(b,function(a,b)
if a.isOpen~=b.isOpen then
if b.isOpen then
return true
end
if a.isOpen then
return false
end
end
if tonumber(a.sort_open)~=tonumber(b.sort_open)then
return tonumber(a.sort_open)<tonumber(b.sort_open)
end
end)
end
S[6288]=function(a,b)
if a.itemIcon==nil then
a.itemIcon=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,b.templateId,1,g.priceTypeConst.TYPE_5,false)
a.img_icon:addChild(a.itemIcon)
else
a.img_icon:removeChild(a.itemIcon)
a.itemIcon=nil
a:addItemIcon(b)
end
end
S[6289]=function(a,b)
if a.moveSpeed and a.moveSpeed>0 then
local c=ccp(a.playerSp:getPosition())
local d=b.x-c.x
local e=b.y-c.y
local f=math.sqrt(d*d+e*e)
return f/a.moveSpeed
end
return a.stepTime
end
S[6290]=function(a,b)
if not a.baseUserWarInfo.BaseMarch:isMarchCD()and not a.baseUserWarInfo.BaseMarch:isLimitMarch()then
a.Button_jiasu:setTouchEnabled(true)
g.util:shader(a.Button_jiasu,0,true)
else
g.util:shader(a.Button_jiasu,1,true)
end
return g.timeUtil:getTimeString(b)
end
S[6291]=function(a,b)
if not a.isShowItem then return end
a:setVisible(true)
local c=a.sx
local d=nil
if b then
c=a.sx+400
d=function()a:setVisible(false)end
end
g.uiEffectUtil:playMoveTo(a,1,12,ccp(c,a.sy),d)
end
S[6292]=function(a,b)
if not a.isShowItem then return end
a:setVisible(true)
local c=a.sx
local d=nil
if b then
c=a.sx+400
d=function()a:setVisible(false)end
end
g.uiEffectUtil:playMoveTo(a,1,5,ccp(c,a.sy),d)
end
S[6293]=function(a,b)
if not a.isShowItem then return end
a:setVisible(true)
local c=a.sy
local d=nil
if b then
c=a.sy-0
d=function()a:setVisible(false)end
end
g.uiEffectUtil:playMoveTo(a,1,5,ccp(a.sx,c),d)
end
S[6294]=function(a,b)
if not a.isShowItem then return end
a:setVisible(true)
local c=a.sy
local d=nil
if b then
c=a.sy-400
d=function()a:setVisible(false)end
end
g.uiEffectUtil:playMoveTo(a,1,5,ccp(a.sx,c),d)
end
S[6295]=function(a,b)
if#b<4 then
a.listview:setPositionX(a.listview:getPositionX()+(a.listview:getSize().width-130*#b)/2)
a.listview:setPositionY(a.listview:getPositionY()-(a.listview:getSize().height-110)/2)
end
end
S[6296]=function(a,b)
local c={}
local d=b:getShowBaseAttr()
for e=1,4 do
local f=d[e]
local h=g.databaseManager.affixReader:getName(f)
local i,j,k=AttrCalculateUtil:getAttr(b,f)
table.insert(c,{f,k})
end
return c
end
S[6297]=function(a,b,c,d)
if b==SuperMapConst.COMPETITION_PHASE.COMPETITION_PREPARE then
a.Button_paihang:setVisible(false)
a.Button_zhanbao:setVisible(false)
elseif b==SuperMapConst.COMPETITION_PHASE.PROTECT_PHASE or b==SuperMapConst.COMPETITION_PHASE.CONFUSED_PHASE then
a.Button_paihang:setVisible(true)
a.Button_zhanbao:setVisible(true)
else
a:isShow(false)
end
end
S[6298]=function(a,b,c,d,e)
super.ctor(a)
a._icon=nil
a._sizeType=tonumber(b)or g.priceTypeConst.TYPE_5
local f=SIZE[a._sizeType]
a:setSize(CCSize(f,f))
if c then
a._hasMark=true
a._markRes=d
a._markFunc=e
end
end
S[6299]=function(a,b,c,d,e)local f=b+c*(e+1)local h=f+d local i=g.timeManager:getServerTime()if i<f then return MINESTATE_CAPTURE,(f-i)elseif i>=f and i<h then return MINESTATE_SETTLE,(h-i)else return MINESTATE_NONE,0 end end
S[6300]=function(a)
a._dataClass:clearGiftExchangeChoiceInfo()
a._data=a._dataClass._rechargeDbReader:getRowById(a._id)
a._proxy:funcTip("使用次数兑换礼包",a._data.reward)
a._listView:resetData(a._data.reward)
a._totalNum=a._dataClass._myGift[a._id]
a.lb_giftNum:setText(a._totalNum)
end
S[6301]=function(a)
a._dataClass:enterScene()
a:loadRes()
a:initUI()
a:refreshRemainNum()
a:addEventAndSound()
a:addNoter()
a._proxy:refreshRandomCartRequest(false,function()
a:setCartDataToUI()
a:sceneReady()
a._dataClass._isFirstLogin=false
a:next()
end)
AudioEngine.playEffectByID(115)
end
S[6302]=function(a)
a:closeIcon()
local b=string.format("%snation_warCity/%s.png",g.resPathConst.UiSource,a.countryTab[a.data["country_id"]])
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5));
a.icon:loadTexture(b)
a._pl_headicon:addChild(a.icon)
end
S[6303]=function(a)g.mainData.userdata:unbindSetter("execution",a)if a._info_sprite then a._info_sprite:dispose()end a._info_sprite=nil if a._resourcesUI then a._resourcesUI:dispose()end a._resourcesUI=nil a:removeNoter()if a._effectSoundId then AudioEngine.stopEffectByID(a._effectSoundId)end super.dispose(a)end
S[6304]=function(a)
if a.effectSprite then return end
local b={}
b.type=g.modelConst.MT_NORMALEFFECT
b.motion_id="suimosongliTX_fangkuang"
b.path="common/"
a.effectSprite=g.actionDisplayManager:getActionSprite(b)
a.Image_icon:addNode(a.effectSprite)
a.effectSprite:setPosition(CCPoint(40,40))
a.effectSprite:play()
end
S[6305]=function(a)if a.is_ban_button then return end local b local c for d=1,2 do b=a.heroInfo:getLastWashId(a:weighProWash(d))if b then c=a:weighProWash(d)break end end if b then a.proxy:sendWashCancel(a.heroInfo,c,function()a:onWashFinish()end)end end
S[6306]=function(a)
if(a.calculateFlag==true)then
g.mainData.heroFormationData:clearBingShuProgressAttrAddAll()
a.attrMap={}
for b,c in ipairs(a:getAttrMap())do
a.attrMap[c[1]]=(a.attrMap[c[1]]or 0)+c[2]
end
a.calculateFlag=false
end
end
S[6307]=function(a)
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
end
S[6308]=function(a)local b=string.format("%s%s%s.png",g.resPathConst.PublicSource,"icon/public_icon_petStar",a.type)local c=ImageView:create()c:setAnchorPoint(CCPoint(0,0))c:loadTexture(b)if a.iconW and a.iconH then c:setSize(CCSizeMake(a.iconW,a.iconH))end return c end
S[6309]=function(a)
local b=1
local c=15
local d=CCMoveBy:create(b,ccp(0,c))
local e=CCMoveBy:create(b,ccp(0,-c))
local f=CCArray:create()
f:addObject(d)
f:addObject(e)
return CCRepeatForever:create(CCSequence:create(f))
end
S[6310]=function(a)
local b={}
local c=a:getIdsByConditionStr(string.format('if_exp = "%d"',1))
for d,e in ipairs(c)do
local f=a:getRowById(e)
table.insert(b,f)
end
table.sort(b,function(a,b)
return a.enhance_provide_exp>b.enhance_provide_exp
end)
return b
end
S[6311]=function(a,b)
a.lb_name:setText(b.dbItem.name)
a.lb_info:setText(b.dbItem.des)
a.lb_num:setText(g.mainData.bagData:getNumByTempId(b.templateId))
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a:addItemIcon(b)
end
S[6312]=function(a,b)
a:_removeHeadImage()
a.headImage=HeadIcon:new()
local c={
utid=b.UtID,
size=66,
quality=b.Quality,
fashionId=b.DressID,
frameId=b.AvatarID or 0,
title_id=0,
}
a.headImage:setData(c)
a.Image_tx:addChild(a.headImage)
end
S[6313]=function(a,b)
a:updatePageBtn()
a:updateRdAll()
a._progressBar_main:setPercent(g.mainData.collectionData:getAllCollectionProgress(a._curIndex))
a:initNewBox()
a:addNodeEffect()
a:refreshLike()
local c=function()
a:initAllCollection(b)
end
g.util:performWithDelay(a,c,1/60)
end
S[6314]=function(a,b)for c,d in ipairs(b)do local e=d[1]local f=d[2]if e==g.priceTypeConst.ITEM then if a:checkBagIsFullByTid(f)then return true end elseif e==g.priceTypeConst.HERO then if a:bagIsFullByBagType(BagConsts.BAG_SOUL)then return true end else end end return false end
S[6315]=function(a,b)
if#b["attr"]>0 then
return g.databaseManager.affixReader:getShowValue(b["attr"][1][1],b["attr"][1][2])
end
if#b["per_attr"]>0 then
return string.format("%s%%",b["per_attr"][1][2]/100)
end
end
S[6316]=function(a,b)
local c=g.baseJsonUI:new("UI_heroDress_handbook_dressHero_cell")
c:getUIByName("Label_name"):setText(b["name"])
c:getUIByName("Image_icon"):loadTexture(string.format("gameImage/icon/%s.png",b["book_icon"]))
for d=1,4 do
a["label_attr"..d]=c:getUIByName("Label_attr"..d)
end
return c
end
S[6317]=function(a,b)
local c=string.format("%sachieve/%s.png",g.resPathConst.Icon,b)
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5));
a.icon:loadTexture(c)
a.icon:setPosition(ccp(0,0))
a.pl_position:addChild(a.icon)
end
S[6318]=function(a,b,c)
if ArmConst.isTreasure(a.arm_type)then
local d=function()
if b then
b(c)
end
end
a:createArmature("wujiangshengji_shengji_up",a._layer_icon,ccp(0,-140),2,d)
a:createArmature("wujiangshengji_shengji_down",a._layer_icon,ccp(0,-110),0)
else
end
end
S[6319]=function(a,b,c)
if a.data.isEmpty then
super.showFightBeginIcon(a,b,c)
else
local d=function(...)
a:removeFightBeginUI()
b()
end
a.data.cb=d
a.data.bOppoStart=c
a.ui=PVPFightStartUI:new(a.data)
a:addChild(a.ui)
end
end
S[6320]=function(a,b,c)
if not b.formationPos then return 0 end
local d=b:getArmInfo()
local e=0
for f=1,4 do
local g=d:getArm(f)
if g and g.colorGoldGifts and g.colorGoldGifts[c]and g.colorGoldGifts[c]>0 then
e=e+1
end
end
return e
end
S[6321]=function(a,b,c)
if not b.formationPos then return 0 end
local d=b:getArmInfo()
local e=0
for f=1,4 do
local g=d:getArm(f)
if g and g.trayGoldGifts and g.trayGoldGifts[c]and g.trayGoldGifts[c]>0 then
e=e+1
end
end
return e
end
S[6322]=function(a,b,c)
local d={}
for e,f in ipairs(b)do
local g={item=f,type=1}
table.insert(d,g)
end
for h,i in ipairs(c)do
local j={item=i,type=2}
table.insert(d,j)
end
return d
end
S[6323]=function(a,b,c,d,e)
if b=="ok"then
local f=a:getNetData()
f[tostring(d)]["now_num"]=f[tostring(d)]["now_num"]+1
if e then e()end
a:resetRpState()
elseif b=="time"then
g.alertSuspend:showAlert(lang("activity_10"))
end
end
S[6324]=function(a)UIEffectUtil:playArmature("juntuanjianhseTX_lizixing",nil,ccp(0,0),-1,a.bgImg)UIEffectUtil:playFadeInAndMoveBy(a._name,1,4,200,0)a:setOutSideClose(true,true)local b=function(...)a:setOutSideClose(true,true)end UIEffectUtil:delayDoCallback(a._panel,1,b)end
S[6325]=function(a)
a._item=nil
if(a.icon)then
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
end
for b=1,a._att_num do
local c=a._panel:getUIByName("Label_att_name_"..b)
local d=a._panel:getUIByName("Label_att_"..b)
c:setText(" ")
d:setText(" ")
end
end
S[6326]=function(a)a._proxy=nil a._info_panel_tab=nil a._item_name=nil a._lst_send_success=nil a._is_play_effect=nil a._is_update_data=nil a._new_item_id=nil a._new_id_table=nil a._real_scan_info=nil a._names_table=nil a:clearPanel()a:removeNoter()a._panel:removeFromParentAndCleanup(true)super.dispose(a)end
S[6327]=function(a)
a.armature=LihuiSprite:new()
a.armature:addFazhen()
a.armature.fazhen:setPosition(ccp(0,29))
a.armature:setId(a.heroInfo["record"]["awake_lh_id"]or a.heroInfo:getLihuiId())
a.armature:setPositionY(-20)
a.panel_hero:addChild(a.armature)
end
S[6328]=function(a)
a.gift_attrMap={}
for b,c in ipairs(a.dbItem["bingshu_gift_2"])do
local d,e=c[1],c[2]
if(a.progress_rank>=d)then
local f=g.databaseManager.herogiftReader:getRowById(e)
g.attrUtil:addAttrs(a.gift_attrMap,f["attri_ids"])
end
end
end
S[6329]=function(a)
a.gift_attrMap={}
for b,c in ipairs(a.dbItem["greatSeal_gift"])do
local d,e=c[1],c[2]
if(a.progress_level==d)then
local f=g.databaseManager.herogiftReader:getRowById(e)
g.attrUtil:addAttrs(a.gift_attrMap,f["attri_ids"])
end
end
end
S[6330]=function(a)
a.panel=g.baseJsonUI:new("UI_godarm_grow_base_info")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
for b=1,5 do
a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)
a["label_name"..b]=a.panel:getUIByName("Label_name"..b)
end
end
S[6331]=function(a)
a.panel=g.baseJsonUI:new("UI_godarm_grow_upgrade_info")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
for b=1,5 do
a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)
a["label_name"..b]=a.panel:getUIByName("Label_name"..b)
end
end
S[6332]=function(a)
a.rpState3=false
local b=g.mainData.configData:getConfig("initActFestival")
if g.timeUtil:checkTimeIsToday(b)then
a.rpState3=false
else
g.mainData.configData:setConfig("initActFestival",g.timeManager:getServerTime())
a.rpState3=true
end
sendNotification("show_festival_redPoint",{index=3,isShowRedPoint=a.rpState3})
end
S[6333]=function(a)
a:removeNoter()
a._proxy:clearWidgetTable(a._listViewRewardTab)
a._listViewLeaderHeadIcon:dispose()
a._listViewLeaderHeadIcon=nil
a._listViewLeaderReward:dispose()
a._listViewLeaderReward=nil
a._proxy:clearWidgetTable(a._listViewPassengerHeadIconTab)
a._listViewPassengerHeadIconTab=nil
a._proxy:clearWidgetTable(a._listViewPassengerRewardTab)
a._listViewPassengerRewardTab=nil
super:dispose()
end
S[6334]=function(a)g.assetManager:removeRes(TX_URL1)g.assetManager:removeRes(wupinhuode_huodejiangli_down1)g.mainData.userdata:unbindSetter("level",a)a:removeNoter()a._proxy:breakSweep()a:clearTimer()if a._list_adapter then a._list_adapter:dispose()end a._list_adapter=nil a._panel=nil super.clear(a)end
S[6335]=function(a)g.guideManager:unregister(a)a.proxy.currentSelectedCellId=nil a.proxy.currentSelectedCell=nil a.proxy:clearIsNew(1)a.soulFlag=nil a.soulFragmentFlag=nil if a._listViewAdapter2 then a._listViewAdapter2:dispose()a._listViewAdapter2=nil end a._stopHeroNoter=nil a._heroIsChange=nil super.dispose(a)end
S[6336]=function(a)
if a.brochureBg==nil then
a.brochureBg=BaseItemBigIcon:new()
a.brochureBg:setTemplateId(a._brochureDbItem.id)
a.brochureBg:playFloat()
a.panel_bigIcon:addChild(a.brochureBg)
else
a.panel_bigIcon:removeChild(a.brochureBg)
a.brochureBg:dispose()
a.arbrochureBgmBg=nil
a:_addArmBg()
end
end
S[6337]=function(a)
if(a.fashionBook_records==nil)then
local b={}
local c=g.databaseManager.fashionBookReader:getAllIds()
for d,e in ipairs(c)do
local f=g.databaseManager.fashionBookReader:getRowById(e)
table.insert(b,f)
end
a.fashionBook_records=b
end
a:setCalculateFlag()
a:upDateGiftAttr()
end
S[6338]=function(a)
local b,c=a:getNextGift()
if(b)then
a.panel_stargift:setVisible(true)
local d=g.databaseManager.herogiftReader:getRowById(b)
a.label_stargift:setText(string.format(lang("armRed_5"),d["name"],d["des"],c))
else
a.panel_stargift:setVisible(false)
end
end
S[6339]=function(a)local b=CCArray:create()local c=CCScaleTo:create(.1,.3,1)b:addObject(c)local d=CCCallFunc:create(function()a._img_server:setVisible(false)a._btn_server_open:setVisible(true)end)b:addObject(d)a._img_server:runAction(CCSequence:create(b))end
S[6340]=function(a)
local b={}
b["Button_yijian"]=function(...)g.moduleManager.open(g.panelNameConst.copyOneKeySweepConfigPanel,{itemId=a._itemId})end
b["Button_reset"]=function(...)
local b=CopyProxy:ins()
b:resetCopyListAtkNum(a._stronghLink,function(...)a:_initData()end)
end
return b
end
S[6341]=function(a)
local b={}
local c=g.databaseManager.currentConfigReader:getConfig()["godAnimal_strenth_item"]
for d,e in ipairs(c)do
local f=g.itemFactory:getRecord(e)
table.insert(b,f)
end
table.sort(b,function(a,b)
return a.enhance_provide_exp>b.enhance_provide_exp
end)
return b
end
S[6342]=function(a,b)
if a.effectSpriteDown then
a.effectSpriteDown:removeFromParentAndCleanup(true)
a.effectSpriteDown=nil
end
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=b
c.path="common/"
a.effectSpriteDown=g.actionDisplayManager:getActionSprite(c)
a.icon:addNode(a.effectSpriteDown)
a.effectSpriteDown:play()
end
S[6343]=function(a,b)
if a.effectSpriteUp then
a.effectSpriteUp:removeFromParentAndCleanup(true)
a.effectSpriteUp=nil
end
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=b
c.path="common/"
a.effectSpriteUp=g.actionDisplayManager:getActionSprite(c)
a.icon:addNode(a.effectSpriteUp)
a.effectSpriteUp:play()
end
S[6344]=function(a,b)
if b~=2 then
a._isRed=false
if g.mainData.configData:getConfig("showMoraleGiftRed")then
g.mainData.configData:setConfig("showMoraleGiftRed",false)
end
end
if b~=1 then
a._isRedPurpleGold=false
if g.mainData.configData:getConfig("showPurpleGoldMoraleGiftRed")then
g.mainData.configData:setConfig("showPurpleGoldMoraleGiftRed",false)
end
end
end
S[6345]=function(a,b)if#b<6 then if a.items_fore~=nil then for c,d in pairs(a.items_fore)do if d~=nil and tolua.isnull(d)==false then d:removeFromParentAndCleanup(true)d=nil end end end a.tabList:resetData{}a:_sortPanel(b)else a:_setListView(b)end end
S[6346]=function(a,b)
local c=g.databaseManager.affixReader
local d=""
for e,f in ipairs(b)do
d=string.format("%s%s+%s ",d,c:getName(f[1]),c:getShowValue(f[1],f[2]))
end
if d==""then
d=lang("ui_2017")
end
return d
end
S[6347]=function(a,b)
local c=heroTitleData.titleData[b]
local d=c.titleSData.prototype
local e=heroTitleData.equipAttrTitle[d]
if e then
heroTitleData.titleData[e].equipAttrTitleId=nil
c.equipAttrTitleId=d
heroTitleData.equipAttrTitle[d]=b
else
c.equipAttrTitleId=d
heroTitleData.equipAttrTitle[d]=b
end
heroTitleData.showId=b
end
S[6348]=function(a,b)
local c=heroTitleData.titleData[b]
local d=c.titleSData.prototype
local e=heroTitleData.equipTitle[d]
if e then
heroTitleData.titleData[e].equipTitleId=nil
c.equipTitleId=d
heroTitleData.equipTitle[d]=b
else
c.equipTitleId=d
heroTitleData.equipTitle[d]=b
end
heroTitleData.showId=b
end
S[6349]=function(a,b)
local c=0
if a.strongh_info then
local d=a.strongh_info[b]
if d then
local e=g.databaseManager.copyReader:getRowById(b)
local f=e["star_number"]
for h=1,f do
if d["get_reward"]:getBitValueByIndex(h)==1 then
c=c+1
end
end
end
end
return c
end
S[6350]=function(a,b,c)
super.ctor(a)
g.assetManager:loadRes(COPY_SUCCESS_WIN_TITLE)
a._chapter_id=c.chapter_id
a._copyId=c.id
a._backCb=c.backCb
a:setBlackBg()
a:initLayout()
a:resetData()
a:winTitleMotion()
a:startMotion()
AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_TEN)
end
S[6351]=function(a,b,c)
if b=="ok"then
g.rewardManager:addRewardByInfo(a.currentType,0,a.currentPrice,false)
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
g.alertSuspend:showAlert(string.format(lang("zyl_bag_20"),a.currentPrice,g.priceIconFactory:getPriceNameByTypeAndID(a.currentType)))
a:clearItemMap()
end
end
S[6352]=function(a,b,c)
if"not_In_Guild"==b then
g.mainData.legionCrossServerData:quitLegion()
return
end
g.mainData.legionCrossServerMemberData:updateApplyList(b.data)
g.mainData.legionCrossServerMemberData:setAllApplyNum(b.count)
a._all_apply_num=tonumber(b.count)
a._apply_Offset=tonumber(b.offset)+PGGE_REQUEST_NUM
sendNotification(g.netConst.CS_LEGION_CROSS_SERVER_GETAPPLYLIST)
end
S[6353]=function(a,b,c,d)
a:_removeHeadImage(b)
b=HeadIcon:new()
local e={
utid=d.utid,
size=90,
quality=d.quality,
fashionId=d.dress_id,
frameId=d.avatar_id or 0,
title_id=d.title_id or 0,
}
b:setData(e)
c:addChild(b)
end
S[6354]=function(a,b,c,d)
if not(tolua.isnull(a.godAnimalItemIcon))then
a.godAnimalItemIcon:removeFromParentAndCleanup(true)
a.godAnimalItemIcon=nil
end
a.godAnimalItemIcon=GodAnimalItemIcon:new()
a.godAnimalItemIcon:setTemplateId(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100,1)
a.godAnimalItemIcon:showStar(c)
d:addChild(a.godAnimalItemIcon)
end
S[6355]=function(a,b,c,d,e)
if(b=="ok")then
g.mainData.heroFormationData.formationBookInfo:resetLevel(d)
local f=g.mainData.userdata.currentConfig["formationBook_reset_cost"][1]
g.spendManager:spendByInfo(f[1],f[3])
if(e)then
e()
end
FormationTipUtil:showFcTip()
end
end
S[6356]=function(a)a._proxy=nil a._bag_is_update=nil a._lst_send_success=nil a:removeNoter()a:timeFinished()if a._list_att_adapter then a._list_att_adapter:dispose()end a._list_att_adapter=nil if a._progress_adapter then a._progress_adapter:dispose()end a._progress_adapter=nil a.panel:removeFromParentAndCleanup(true)super.dispose(a)end
S[6357]=function(a)
a.panel=g.baseJsonUI:new("UI_heroDress_handbook_gift")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_gift_list")
a.listViewAdapter=ListViewWithBaseCellAdapter:new()
a.listViewAdapter:regUI(a.listView,nil,120,0,1,460,0)
a.listViewAdapter:regCellCreater(a.cellCreater,a)
end
S[6358]=function(a)
a.panel=g.baseJsonUI:new("UI_jewel_purpleGold_tips")
a:addWidget(a.panel)
a.panel:setAnchorPoint(ccp(0.5*(a.type-1),0))
a.panel:setPosition(a.pos)
a.labelTitle=a.panel:getUIByName("Label_title")
a.labelDes=a.panel:getUIByName("Label_explain")
end
S[6359]=function(a)
a.panel=g.baseJsonUI:new("UI_pet_handbook_attrTitle")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.titlePnl=a.panel:getUIByName("Panel_title")
a.titleLab=a.panel:getUIByName("Label_title")
a.titleLab:setText(lang("translate_2901"))
a.titlePnl:setVisible(false)
end
S[6360]=function(a)
a.panel=g.baseJsonUI:new("UI_treasure_purpleGold_tips")
a:addWidget(a.panel)
a.panel:setAnchorPoint(ccp(0.5*(a.type-1),0))
a.panel:setPosition(a.pos)
a.labelTitle=a.panel:getUIByName("Label_title")
a.labelDes=a.panel:getUIByName("Label_explain")
end
S[6361]=function(a)
a:_removeNoter()
a._proxy=nil
a:clearRouteFinders()
if a.tileColorCpt then
a.tileColorCpt:dispose()
a.tileColorCpt=nil
end
if a.builderEffectCpt then
a.builderEffectCpt:dispose()
a.builderEffectCpt=nil
end
if a.builderInfoCpt then
a.builderInfoCpt:dispose()
a.builderInfoCpt=nil
end
super.dispose(a)
end
S[6362]=function(a)
if a._isInRobPanel[1]or a._isInRobPanel[2]or a._isInRobPanel[3]then
g.alertSuspend:showAlert(lang("translate_3920"))
end
g.moduleManager.close(g.panelNameConst.legionCrossFreightCartDetailPanel)
g.moduleManager.close(g.panelNameConst.legionCrossFreightRobDetailPanel)
g.moduleManager.close(g.panelNameConst.legionCrossFreightRobFormationPanel)
a:clearTempCartInfo()
end
S[6363]=function(a)if a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_ARM or a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_TREASURE then a.img_bg:setVisible(false)a.img_bg2:setVisible(true)a.img_light:setVisible(false)elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_HERO then a.img_bg:setVisible(true)a.img_bg2:setVisible(false)a.img_light:setVisible(true)end end
S[6364]=function(a)
if a.is_ironGoldMax then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["before_ironGold"],a)
a:resetDataByTid(a.dbItem["before_ironGold"])
a.to_ironGold_tid=nil
end
a:setIronGoldRankAndLevel(0,0)
a.ironGoldRoute=1
a.ironGoldGifts={}
a:_init()
a:_calculateAttr()
end
S[6365]=function(a)
if a:getLessTime1()>0 then
a.label_actEndTime:setVisible(true)
a.label_rewardEndTime:setVisible(false)
a.label_activityEnd:setVisible(true)
a.label_rewardEnd:setVisible(false)
else
a.label_actEndTime:setVisible(false)
a.label_rewardEndTime:setVisible(true)
a.label_activityEnd:setVisible(false)
a.label_rewardEnd:setVisible(true)
end
end
S[6366]=function(a)
if(a.item["progress_level"]>0)then
a.label_quality:setText(a.item.dbItem.color.."+"..a.item["progress_level"])
else
a.label_quality:setText(a.item.dbItem.color)
end
a.label_quality:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem.quality)))
end
S[6367]=function(a)
local b=a.data.att_quality
local c=ccc3(SoulStoneConst.COLOR_TAB[b][1],SoulStoneConst.COLOR_TAB[b][2],SoulStoneConst.COLOR_TAB[b][3])
a.label_att_name:setColor(c)
a.label_att_num:setColor(c)
a.label_att_per:setColor(c)
a.label_tishi:setColor(c)
end
S[6368]=function(a)
local b=a:getBagItems()
local c=false
for d,e in ipairs(b)do
local f=0
if g.mainData.equipmentStoreData:isNextAdavance()then
f=a.proxy:getNeedNumForUpStage()
else
f=a.proxy:getNeedNumByItemTplId(e.tid)
end
if e.num>=f then
c=true
break
end
end
return c
end
S[6369]=function(a)
local b=a:getInfo()
local c={}
for d=1,2 do
local e=b.va_buy[tostring(d)]
if e then
c[tostring(d)]=e
else
c[tostring(d)]=0
end
end
b.va_buy=c
a:setInfo(b)
return a:getInfo().va_buy
end
S[6370]=function(a)
local function b(b)
local c={}
if b.fightReport==nil then
Logger.showFatal("战报没传")
end
c["fightReport"]=b.fightReport
c["dto"]=b
c["isSuccess"]=a._isSuccess
g.moduleManager.backScene()
g.battleManager:creatFight(g.fightConst.COPY_REPORT,c)
end
b(a._dto)
end
S[6371]=function(a,b)
a.data=b
a.label_name:setText(a.data["name"])
a:setRedPointVisible(b.isRedShow)
a:setNewIconVisible(a.proxy:isNotShowNewByActId(a.data["id"]))
iconTexturePath=string.format("%s%s.png",g.resPathConst.Icon,a.data["icon"])
a.image:loadTexture(iconTexturePath)
end
S[6372]=function(a,b)a.icon=BaseItemIcon:new()a.icon:setItemInfo(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)a.img_add:addChild(a.icon)a.icon:setTouchEnabled(true)a.icon:addTouchEventListener(function(b,c)a:onTouchHandle(b,c)end)a:checkMoney(b.dbItem.equip_renascence_cost)end
S[6373]=function(a,b)
super.updataNumOfBallet(a,b)
b=b.data
local c=b.string
local d=g.util:split(c,"/")
a._curRound_daily=d[1]
a._maxRound_daily=d[2]
if a._tips_daily and(not tolua.isnull(a._tips_daily))then a._tips_daily:refreshLayout()end
end
S[6374]=function(a,b)
if not g.mainData.legionCrossServerData:getGuildID()then
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return
end
local c=g.mainData.legionCrossServerData:getGuildMemberType()
local d=g.databaseManager.clanCrossServerPrivilegeReader:canChangeIcon(c)
if not d then
if b then
g.alertSuspend:showAlert(lang("legion_appoint_tips"))
end
return
end
return true
end
S[6375]=function(a,b)
if not g.mainData.legionCrossServerData:getGuildID()then
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return
end
local c=g.mainData.legionCrossServerData:getGuildMemberType()
local d=g.databaseManager.clanCrossServerPrivilegeReader:canChangePassword(c)
if not d then
if b then
g.alertSuspend:showAlert(lang("legion_appoint_tips"))
end
return
end
return true
end
S[6376]=function(a,b)
if not g.mainData.legionCrossServerData:getGuildID()then
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return
end
local c=g.mainData.legionCrossServerData:getGuildMemberType()
local d=g.databaseManager.clanCrossServerPrivilegeReader:canRename(c)
if not d then
if b then
g.alertSuspend:showAlert(lang("legion_appoint_tips"))
end
return
end
return true
end
S[6377]=function(a,b)
if not g.mainData.legionCrossServerData:getGuildID()then
g.tipsManager:showTextTips(lang("legion_have_quit_legion"))
return
end
local c=g.mainData.legionCrossServerData:getGuildMemberType()
local d=g.databaseManager.clanCrossServerPrivilegeReader:canSetQQ(c)
if not d then
if b then
g.alertSuspend:showAlert(lang("legion_appoint_tips"))
end
return
end
return true
end
S[6378]=function(a,b)
local c
if b then
c=a._listViewPassenger:getCellByCellTypeFromPool("LeaderHeadIcon")
if c~=nil then
return c
end
c=HeadIconCell:new(CELL_SIZE_HEAD_LEADER)
c:setCellType("LeaderHeadIcon")
else
c=a._listViewPassenger:getCellByCellTypeFromPool("PassengerHeadIcon")
if c~=nil then
return c
end
c=HeadIconCell:new(CELL_SIZE_HEAD_PASSENGER)
c:setCellType("PassengerHeadIcon")
end
return c
end
S[6379]=function(a,b)
local c=function(c,d)
if c.err==0 then
a.userData.userSelfInfo.ReviveReduction=c.ReviveReduction or 0
g.mainData.superMapData:setSpeedUpCost(c.speed_up_cost)
if b then
b()
end
else
a:dealRespErrCode(c.err)
end
end
a.network:sendMsg(g.netConst.CS_CC_USER_REGISTER,c)
end
S[6380]=function(a,b)
local c=#b["des_replace"]
local d=b["desc"]
for e,f in ipairs(b["des_replace"])do
local g=a:getSkillValue(f,b["id"])+a:getDarkGoldValue()/100
local h="%[data"..e.."%]"
d=string.gsub(d,h,g)
end
return d
end
S[6381]=function(a,b,c)
if not b then
return
end
if c then
local d=a._cur_enemy_team[b]
local e=a._list_adapter_enemy:getCellByIndex(d)
if e then
e:shader(1)
end
else
local f=a._cur_my_team[b]
local g=a._list_adapter_my:getCellByIndex(f)
if g then
g:shader(1)
end
end
end
S[6382]=function(a,b,c)
local d,e=a:getHasPrice(b)
local f,g
if e then
f=b.price1*c>d
g=b.price2*c>e
return b.price1*c,f,b.price2*c,g
else
f=b.price1*c>d
return b.price1*c,f
end
end
S[6383]=function(a,b,c)
local d=a.strongh_info[b]
if d then
local e=a.star_num
local f=a:getStronghStarNumById(b)
local g=e-f
d["get_reward"]:setDecimal2BitArray(c)
local h=a:getStronghStarNumById(b)
a.star_num=g+h
if h>0 then
d["is_pass"]=true
end
end
end
S[6384]=function(a,b,c)
local d=g.mainData.userdata
d.gold=d.gold-c[1][3]
a.unlockLevel=a.unlockLevel+1
g.alertSuspend:showAlert(lang("zyl_4"))
AudioEngine.playEffectByID(g.soundConst.SOUND_BUY_SUCCESS)
AudioEngine.playEffectByID(g.soundConst.SOUND_DOTA_CELL_SHOW)
sendNotification(g.noteConst.FORMATION_HERO_HEROENCOURAGE_UNLOCK)
end
S[6385]=function(a)
a._proxy:funcTip("当前多人镖车具体数据 当前type="..a._type,a._dataClass._tempNewCartInfo)
a:removeNoter()
a._proxy:clearWidgetTable(a._tempWidgetTable)
a._tempWidgetTable=nil
a._proxy:clearWidgetTable(a._carriageTable)
a._carriageTable=nil
if a._resourcesUI then
a._resourcesUI:dispose()
a._resourcesUI=nil
end
super:dispose()
end
S[6386]=function(a)
a.attQuene,a.defQuene=a._proxy:getAttackerAndDefanceQueneForThree(a.itemData)
a.fightQuene=a._proxy:getBuildFightQueneForTwo(a.itemData)
a._proxy:setAutoAttackItemData(a.itemData,a.attQuene)
a.attack_listViewAdapter:resetData(a.attQuene)
a.defense_listViewAdapter:resetData(a.defQuene)
a.fight_listViewAdapter:resetData(a.fightQuene)
end
S[6387]=function(a)
a.cellPanel=g.baseJsonUI:new("UI_rankList_leftMeau")
a:addChild(a.cellPanel)
a.cellBtn=a.cellPanel:getUIByName("Button_meau")
a.cellBtn:setBright(true)
a:setSize(a.cellPanel:getSize())
a.cellPanel:addEvent(a:createEventTable())
a.cellPanel:addTouchBeginSoundMap(a:createTabSound())
end
S[6388]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_onHook_item")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Panel_itemPos:setVisible(false)
a.Label_num:setVisible(false)
a.Image_icon:setVisible(false)
end
S[6389]=function(a)
a.panel=g.baseJsonUI:new("UI_lineUp_attrsCell")
a:addChild(a.panel)
for b=1,6 do
a["label_attr"..b.. 1]=a.panel:getUIByName(string.format("Label_order%s_attr1",b))
a["label_attr"..b.. 2]=a.panel:getUIByName(string.format("Label_order%s_attr2",b))
end
end
S[6390]=function(a)
a:removeNote()
a._type=nil
a._data=nil
a.panel=nil
if not tolua.isnull(a.resIcon)then
a.resIcon:removeFromParentAndCleanup(true)
a.resIcon=nil
end
if not tolua.isnull(a.itemIcon)then
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
end
super.dispose(a)
end
S[6391]=function(a)
local b=a.proxy:getEliteCurrent()
local c=a.proxy:getEliteCurrentData()
if c==-1 then
a._listViewHeroAdapter:selectedIndex(b-1)
else
if c.isOpen then
a._listViewHeroAdapter:selectedIndex(b)
else
local d=b-1
if d==0 then
d=1
end
a._listViewHeroAdapter:selectedIndex(d)
end
end
end
S[6392]=function(a)local b={}b.Button_use=function()a:use()end b.Button_add10=function(...)a:addTen()end b.Button_reduce10=function(...)a:reduceTen()end b.Button_min=function(...)a:min()end b.Button_max=function(...)a:max()end return b end
S[6393]=function(a)
local b={}
b["Button_fuhuo"]=function(...)
local b=g.mainData.bagData:getNumByTempId(a.reviveItem[1][2])
if b>0 then
local c=function()a:userRevive()end
a._proxy:sendRevive(c)
else
g.alertSuspend:showAlert(lang("translate_3651"))
end
end
return b
end
S[6394]=function(a)
local b={}
for c,d in ipairs(a:getBrochure())do
if d.dbItem.quality>g.itemQualityConst.ITEN_QUALITY_GREEN and
(d.progress_level>0 or d.reinforce_exp>0)and(d["dbItem"]["composit_id"]~=nil)then
table.insert(b,d)
end
end
a:sortBrochureItemHeighten(b)
return b
end
S[6395]=function(a)local b={}for c,d in pairs(a.bagTreasureMap)do if d.dbItem.if_exp==0 then local e,f=d:getReinforceExp()if e==1 and f==0 and d.progress_level==0 and d.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_RED then table.insert(b,d)end end end return b end
S[6396]=function(a)
local b={}
local c=g.databaseManager.currentConfigReader:getConfig()["pet_level_up_use"]
for d,e in ipairs(c)do
local f=g.databaseManager.normalInfoReader:getRowById(e)
table.insert(b,f)
end
table.sort(b,function(a,b)
return a.enhance_provide_exp>b.enhance_provide_exp
end)
return b
end
S[6397]=function(a,b)
g.network:sendMsg(
g.netConst.CS_CC_GET_ONHOOK_INFO,
function(a,c)
if a.build_code==3 then
if b then b(a)end
else
if a.build_code==1 then
g.alertSuspend:showAlert(lang("translate_3763"))
elseif a.build_code==2 then
g.alertSuspend:showAlert(lang("translate_3764"))
end
end
end
)
end
S[6398]=function(a,b)
table.sort(b,function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality<b.dbItem.quality
end
if a.upgrade_level~=b.upgrade_level then
return(a.upgrade_level or 0)<(b.upgrade_level or 0)
end
return a.templateId<b.templateId
end
)
end
S[6399]=function(a,b)
if a.colorHash[b.coorId]then
a.colorHash[b.coorId].count=a.colorHash[b.coorId].count-1
if a.colorHash[b.coorId].count==0 then
a.colorHash[b.coorId].sp:removeFromParentAndCleanup(true)
a.colorHash[b.coorId]=nil
end
end
end
S[6400]=function(a,b)
if a.icon==nil then
a.icon=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,b.templateId,1,g.priceTypeConst.TYPE_8)
a.icon:showNewTip()
a.img_slot:addChild(a.icon)
else
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
a:addItemIcon(b)
return
end
end
S[6401]=function(a,b)
if not b then
return
end
local c,d,e
if RaffleConst.RAFFLE_NEW_ITEM==a._panel_type then
c=b[1]
d=b[2]
e=b[3]
else
c=g.priceTypeConst.HERO
for f,h in pairs(b)do
d=tonumber(f)
e=h
end
end
return c,d,e
end
S[6402]=function(a,b)if(not b)or(#b<=0)then return end for c,d in ipairs(b)do local e=d[1]local f=d[2]if not a.collection_attr_map[e]then a.collection_attr_map[e]=f else a.collection_attr_map[e]=a.collection_attr_map[e]+f end end end
S[6403]=function(a,b)local c=CCArray:create()a.lay_bg:setOpacity(1*255)c:addObject(CCDelayTime:create(10/60))c:addObject(CCFadeOut:create(10/60))c:addObject(CCCallFunc:create(function()b()end))a.lay_bg:runAction(CCSequence:create(c))end
S[6404]=function(a,b)
local c=b.data
a.tabIndex=b.tabId or 2
a.userData=g.mainData.superMapMapData.userData
a.tileObjectDto=c.tileObjectDto
a.itemData=c.itemData
a.isConnect=c.isConnect
a.baseUserWarInfo=a._proxy.userData:getSelfBaseUserWarInfo()
a.configReader=g.databaseManager.clanContendReader:getRowById(1)
end
S[6405]=function(a,b)
local c=b.path
local d=b.isBigItem
if not c then return end
local e=#c
if not d then e=#c-1 end
if#c==1 then e=1 end
for f=1,e do
local g=c[f]
local h=MapCoorDto:new(g)
a:removeColor(h)
end
end
S[6406]=function(a,b)
local c=g.mainData.userdata.hero_position_map[b]
if(g.mainData.userdata.level<c)then
return false
end
for d,e in pairs(g.mainData.herosData.heroInfoMap)do
local f=e["htid"]
if(g.mainData.heroFormationData.unionMap[f]==nil)then
return true
end
end
return false
end
S[6407]=function(a,b,c)
a._armBg1=BaseItemBigIcon:new()
a._armBg1:setTemplateId(b)
a._panel_arm1:addChild(a._armBg1,1)
a._armBg1:playFloat()
a._armBg2=BaseItemBigIcon:new()
a._armBg2:setTemplateId(c)
a._panel_arm2:addChild(a._armBg2,1)
a._armBg2:playFloat()
end
S[6408]=function(a,b,c)
a.armBg1=BaseItemBigIcon:new()
a.armBg1:setTemplateId(b)
a.panel_arm1:addChild(a.armBg1,1)
a.armBg1:playFloat()
a.armBg2=BaseItemBigIcon:new()
a.armBg2:setTemplateId(c)
a.panel_arm2:addChild(a.armBg2,1)
a.armBg2:playFloat()
end
S[6409]=function(a,b,c)
super.ctor(a,b,c)
a.arm=c[1]
a.preview=c[2]
a.proxy=AwakeGildGoldProxy:ins()
a.indexTab=(a.arm.dbItem.gildGoldgift or a.arm.dbItem.gildgift)[a.preview or a.arm.gildGoldRoute]
a:initLayout()
end
S[6410]=function(a,b,c)
if"not_In_Guild"==b then
g.mainData.legionCrossServerData:quitLegion()
return
end
local d=b
if"ok"==d then
if c then
c()
end
g.alertSuspend:showAlert(lang("legion_sucess_set_password"))
elseif"passWdError"==b then
g.alertSuspend:showAlert(string.format("%s%s",lang("legion_old_password"),lang("legion_password_error")))
end
end
S[6411]=function(a,b,c,d)if b=="sensitive_word"then g.alertSuspend:showAlert(lang"translate_2427")return end if b.ret=="name_not_found"then g.alertSuspend:showAlert(lang"friend_41")return end if"request"==b.rs then if d then d()end end if a.relationTipsTab[b.rs]then a.relationTipsTab[b.rs]()end end
S[6412]=function(a)
a._image_dian1:setVisible(true)
a._image_dian2:setVisible(false)
a._panelTouch:setVisible(false)
a._btnPull1:setVisible(true)
a._btnPull1_1:setVisible(false)
a._btnPull2:setVisible(true)
a._btnPull2_1:setVisible(false)
a._btnPull3:setVisible(true)
a._btnPull3_1:setVisible(false)
a:hideAllList()
end
S[6413]=function(a)
a._pageNavigator=PageNavigator:new()
a._pageNavigator:regUI(nil,nil,nil,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)
local b=g.mainData.userdata.gold
a._pageNavigator:regPageInfo(b,1)
a._pageNavigator:setCurrentPage(a._proxy:getNormalAutoBuyGoldLimit())
a.lb_cost:setText(a._pageNavigator:getCurrentPage())
end
S[6414]=function(a)
a.panel=g.baseJsonUI:new("UI_Tips_ArmJiBan")
a.panel_info=a.panel:getUIByName("Panel_info")
a.panel_title=a.panel:getUIByName("Panel_show")
a.img_title=a.panel:getUIByName("Image_title")
a.img_title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_godarmjiban"))
a:addChild(a.panel)
end
S[6415]=function(a)
a.panel=g.baseJsonUI:new("UI_crossServer_robGrain_invite_panel")
a:addWidget(a.panel)
a:setOutSideClose(true)
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_main"),nil,134,10,1,64)
a._listView:regCellCreater(a.createInviteCell,a)
a:refreshUI()
end
S[6416]=function(a)
if a._itemTemp then
local b=0
for c,d in pairs(a._itemTemp)do
for e=1,d do
local f=c["dbItem"]["enhance_provide_exp"]
local g=c["reinforce_exp"]or 0
b=b+f+g
end
end
a._lb_add_exp:setText(tostring(b))
else
a._lb_add_exp:setText("0")
end
end
S[6417]=function(a)
if(a.ban_touch_hero)then
return
end
if(a.heroInfo)then
local b={}
for c,d in ipairsByKey(toarray(a.proxy.heroFormationInfo.position))do
table.insert(b,d)
end
g.moduleManager.open(g.panelNameConst.formationOtherHeroDetail,{a.heroInfo["hid"],0,nil,b})
end
end
S[6418]=function(a)
local b,c,d=a.friendData["server_id"],a.friendData["pid"],a.friendData["uid"]
g.network:sendMsg(g.netConst.CS_RANKLIST_COLLECT_INFO,function(b,c)
g.moduleManager.open(g.panelNameConst.collectionMainOtherPanel,{data=b,friendData=a.friendData})
end,{b,c})
end
S[6419]=function(a)
local b=a._pageNavigator:getCurrentPage()
local c=g.databaseManager.currentConfigReader:getShopLowerLimit()
if b-500>=c then
a._pageNavigator:setCurrentPage(a._pageNavigator:getCurrentPage()-500)
a.lb_cost:setText(a._pageNavigator:getCurrentPage())
else
a._pageNavigator:setCurrentPage(c)
a.lb_cost:setText(c)
end
end
S[6420]=function(a)
local b=g.mainData.userdata
local c=b.currentConfig.treasure_allRecycle_lv
if b.level>=c and a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_AWAKE and not next(a.proxy:getSelectedItemsTb())then
a.bt_oneBtnRefinery:setVisible(true)
a.bt_refineryConfirm:setVisible(false)
else
a.bt_oneBtnRefinery:setVisible(false)
a.bt_refineryConfirm:setVisible(true)
end
end
S[6421]=function(a)
local b=g.timeManager:getServerTime()
local c=a.beginAccTime+a.maxAccTime-b
a.acc_time=math.min(a.maxAccTime,b-a.beginAccTime)
a.Label_time:setText(g.timeUtil:getTimeString(a.acc_time))
local d=a.acc_time/a.maxAccTime*100
a.ProgressBar_time:setPercent(d)
end
S[6422]=function(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_juntuan"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_chongsheng"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_shouhui"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_big"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_small"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_start"]=g.soundConst.SOUND_UI_NORMAL_OPEN
return b
end
S[6423]=function(a)
local b={}
b["Button_exit"]=function()a:close()end
b["Button_refinery"]=function()a:refinery()end
b["Button_addLimit"]=function()a:openGrid()end
b["Button_sell"]=function()a:refinery()end
b["Button_compose"]=function()a:onButtonCompose()end
return b
end
S[6424]=function(a)
local b={}
b["Button_friend"]=function()a:friendHandler()end
b["Button_talk"]=function()a:chatHandler()end
b["Button_appoint"]=function()a:appointHandler()end
b["Button_check"]=function()a:checkFormationHandler()end
b["Button_pk"]=function()a:fightHandler()end
return b
end
S[6425]=function(a)
local b={}
b["Button_refresh"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_start"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_chooseBg"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_chooseBg2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_open"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_chooseBg"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[6426]=function(a)
local b={}
b["Panel_touch"]=g.soundConst.SOUND_CHAT_SEND_BTN
b["Panel_attack"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_defense"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_fight"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_jiasu"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_xingjun"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_attack"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[6427]=function(a)
local b={}
for c,d in ipairs(a:mapToTable(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_BROCHURE)))do
if not(d.dbItem.if_exp and d.dbItem.if_exp>0)then
if d.refineryLock==false then
table.insert(b,d)
end
end
end
a:sortBrochureItemLower(b)
return b
end
S[6428]=function(a,b)
a.data=b
a.userData=g.mainData.superMapMapData.userData
a.selfInfo=a.userData:getSelfInfo()
a.tileObjectDto=b.tileObjectDto
a.itemData=b.itemData
a.isConnect=b.isConnect
a.baseUserWarInfo=a._proxy.userData:getSelfBaseUserWarInfo()
a.configReader=g.databaseManager.clanContendReader:getRowById(1)
end
S[6429]=function(a,b)
a:clearTmpItemMap()
a.selectedItemsMap={}
for c,d in ipairs(b)do
if c<=ONE_BTN_REFINERY_MAX_NUM then
if a.currentSelectedType==DecomposeConst.ITEM then
table.insert(a.selectedItemsMap,d.id,d)
else
table.insert(a.selectedItemsMap,d.hid,d)
end
else
break
end
end
return a:getSelectedItemsTb()
end
S[6430]=function(a,b)
local c=a._fazhenImg2
c:setVisible(true)
c:setOpacity(0)
local d=CCArray:create()
d:addObject(CCFadeIn:create(40/60))
local e=function()
if b then
b()
end
end
d:addObject(CCCallFunc:create(e))
c:runAction(CCSequence:create(d))
end
S[6431]=function(a,b)
local c={}
local d=g.mainData.activityBackData:getBackPrivilegeById(g.activityBackConst.ACTIVITY_BACK_2)
if d>0 then
for e,f in ipairs(b)do
table.insert(c,{f[1],f[2],math.floor(f[3]*d)})
end
else
c=b
end
return c
end
S[6432]=function(a,b,c)
c=type(c)=="table"and c or{}
a.delayOpen=10
a._proxy=RaffleProxy:ins()
a.flag_first=true
a.luck_per=c["luck_per"]
a.cur_hero_tid=c["tid"]
a._tp=c["typeid"]
a.pos=c["pos"]
c["notTouchOutSide"]=true
super.ctor(a,b,c)
a:setOutSideClose(false)
end
S[6433]=function(a)
a.tabButtons:resetBtnVisible()
local b={}
if(a.is_other_view)then
b[PAGE_STRENGTH]=true
b[PAGE_ADVANCE]=true
b[PAGE_GUIDE]=true
end
if(not a.item.isActivate)then
b[PAGE_STRENGTH]=true
b[PAGE_ADVANCE]=true
end
if(next(b))then
a.tabButtons:setBtnVisible(b)
end
end
S[6434]=function(a)
for b=1,5 do
a.buttonArry[b]:setBright(b~=a.curPage)
a.buttonArry[b]:setTouchEnabled(b~=a.curPage)
local c=ccc3(255,255,255)
if b==a.curPage then
c=ccc3(213,64,18)
end
a.lable_week[b]:setColor(c)
end
end
S[6435]=function(a)
if a.proxy.currentSelectedNum==a.proxy:getRefineryMaxNum()and a._isSelect==false then
if a._shaderType~=1 then
g.util:shader(a.img_bg,1,true)
a._shaderType=1
else
end
else
if a._shaderType~=0 then
g.util:shader(a.img_bg,0,true)
a._shaderType=0
end
end
end
S[6436]=function(a)
local b,c,d=a:getNextGift()
if(b)then
a.panel_stargift:setVisible(true)
local e=g.databaseManager.herogiftReader:getRowById(b)
a.label_stargift:setText(string.format(lang("armRed_11"),e["name"],e["des"],c,d))
else
a.panel_stargift:setVisible(false)
end
end
S[6437]=function(a)
local b,c,d=a:getNextGift()
if(b)then
a.panel_stargift:setVisible(true)
local e=g.databaseManager.herogiftReader:getRowById(b)
a.label_stargift:setText(string.format(lang("armRed_16"),e["name"],e["des"],c,d))
else
a.panel_stargift:setVisible(false)
end
end
S[6438]=function(a)
local b=a.proxy:getRewardInfoState(a.data)
if b==1 then
g.util:shader(a.Button_confirm,0,true)
else
g.util:shader(a.Button_confirm,1,true)
end
a.Button_confirm:setTouchEnabled(b==1)
a.Image_receive:setVisible(b==3)
a.Button_confirm:setVisible(b~=3)
end
S[6439]=function(a)
local b=a:getCollectioPierreStaticData()
for c,d in ipairs(b)do
if a:unlockPierreById(d.id)then
a:addCollectionAttr(d.active_attr_all)
if d.active_gift then
for e,f in ipairs(d.active_gift)do
local h=g.databaseManager.herogiftReader:getRowById(f).attri_ids
a:addCollectionAttr(h)
end
end
end
end
end
S[6440]=function(a)
local b=a:getCollectioPloyStaticData()
for c,d in ipairs(b)do
if a:unlockPloyById(d.id)then
a:addCollectionAttr(d.active_attr_all)
if d.active_gift then
for e,f in ipairs(d.active_gift)do
local h=g.databaseManager.herogiftReader:getRowById(f).attri_ids
a:addCollectionAttr(h)
end
end
end
end
end
S[6441]=function(a)
local b=g.mainData.heroFormationData
local c=g.mainData.bagData:getEquipsTemp()
for d=1,HeroConst.FORMATION_HERO_MAX do
local e=b.position[d]
if(e)then
local f=a:_getPositionHaveArmToFit(c,b:getArmInfo(d),b:getHeroInfo(d))
if(f)then return true end
end
end
return false
end
S[6442]=function(a)
local b=g.mainData.legionCrossServerData:getGuildLevel()
local c=string.format("LV.%d",b)
a._lb_level:setText(c)
local d=a._info_data["curr_exp"]or""
local e=g.databaseManager.clanCrossServerBuildReader:getUpScore(LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_HALL_ID,b)or 0
a._lb_build:setText(string.format("%d/%d",d,e))
end
S[6443]=function(a)
local b=6
local c=0.6
local d=a._hasBoxImg
local e,f=d:getPosition()
local g=CCMoveTo:create(c,ccp(e-b,f-b))
local h=CCMoveTo:create(c,ccp(e,f))
d:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(g,h)))
end
S[6444]=function(a)
local b=6
local c=0.6
local d=a._img_box_tip
local e,f=d:getPosition()
local g=CCMoveTo:create(c,ccp(e-b,f-b))
local h=CCMoveTo:create(c,ccp(e,f))
d:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(g,h)))
end
S[6445]=function(a)local b={}b.Button_use=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_add10=g.soundConst.SOUND_BAG_OPEN_GRID_BTN b.Button_reduce10=g.soundConst.SOUND_BAG_OPEN_GRID_BTN if a.panel and a.panel:getWidgetByName"Button_add50"then b.Button_add50=g.soundConst.SOUND_BAG_OPEN_GRID_BTN end if a.panel and a.panel:getWidgetByName"Button_reduce50"then b.Button_reduce50=g.soundConst.SOUND_BAG_OPEN_GRID_BTN end return b end
S[6446]=function(a,b)
a.godArmArmatrueView=GodAnimalArmatureView:new()
a._panel_arm:addChild(a.godArmArmatrueView,1)
if(a.arm["dbItem"]["lh_id"])then
a.godArmArmatrueView:addLihui(a.arm["dbItem"]["lh_id"])
else
a.godArmArmatrueView:addArmature(a.arm["dbItem"]["motion_id"])
end
a.godArmArmatrueView:setScale(1.1)
end
S[6447]=function(a,b)
a.guildIds={}
a.guildInfoDtos={}
for c,d in ipairs(b.joinGuildInfo)do
local e=BaseGuildInfoDto:new(d)
a.guildInfoDtos[d.GuildId]=e
table.insert(a.guildIds,d.GuildId)
end
table.sort(a.guildIds,function(a,b)
return a<b
end)
end
S[6448]=function(a,b)
a:_getTaskDB(b)
if b==1 then
table.sort(a.taskDB[b],function(b,c)
if a:getTaskState(b)~=a:getTaskState(c)then
return a:getTaskState(b)>a:getTaskState(c)
end
return b.id<c.id
end)
end
return a.taskDB[b]
end
S[6449]=function(a,b)
table.sort(b,function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality<b.dbItem.quality
end
if a.progress_level~=b.progress_level then
return a.progress_level<b.progress_level
end
if a.templateId~=b.templateId then
return a.templateId<b.templateId
end
end
)
end
S[6450]=function(a,b)
table.sort(b,function(a,b)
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
S[6451]=function(a,b)
table.sort(b,function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality>b.dbItem.quality
end
if a.progress_level~=b.progress_level then
return a.progress_level>b.progress_level
end
if a.templateId~=b.templateId then
return a.templateId>b.templateId
end
end
)
end
S[6452]=function(a,b)
if not a.is_pass then
local c=true
for d,e in pairs(a.map_strongh_ids)do
if not c then
break
end
local f=false
if a.strongh_info and a.strongh_info[e]then
local g=a.strongh_info[e]
if g["is_pass"]then
f=true
end
end
c=c and f
end
a.is_pass=c
end
end
S[6453]=function(a,b,c)
a.label_num:setText(c)
local d,e=a:getPriceStatus(b,c)
a.label_costNum:setText(d)
a.img_gold:loadTexture(b.goldTypeIconPath1)
if e then a.label_costNum:setColor(ccc3(0xfe,0x1a,0x0e))else a.label_costNum:setColor(ccc3(0xff,0xff,0xff))end
end
S[6454]=function(a,b,c)
super.ctor(a)
a.historicalListTab={}
a._curState=1
a._curIndex=1
a.data=c
for d=1,g.mainData.collectionData.box_diff do
a["box"..d]=nil
end
a.proxy=CollectionProxy:ins()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
S[6455]=function(a,b,c)super.ctor(a,b,c)a._resourcesUI=nil a.adapterInsMap={}a.item=c.item a.page=c.page or PAGE_INFO a.type=c.type or TYPE_DEFAULT a.is_other_view=c.is_other_view or false a.is_item_levelUp=false a.proxy=SoulStoneProxy:ins()a:dataReady()end
S[6456]=function(a,b,c)
if b and b.hero_legend_link and HeroLegendCopyProxy and HeroLegendCopyProxy.checkChapterDataReadyByCopyId then
if#b.hero_legend_link>0 then
local d=#b.hero_legend_link
local e=function()
d=d-1
if d==0 then
c()
end
end
for f,g in ipairs(b.hero_legend_link)do
HeroLegendCopyProxy:checkChapterDataReadyByCopyId(g,e,a)
end
else
c()
end
else
c()
end
end
S[6457]=function(a,b,c)
if b.hero_pill_link then
if#b.hero_pill_link>0 then
local d=#b.hero_pill_link
local e=function()
d=d-1
if d==0 then
c()
end
end
for f,g in ipairs(b.hero_pill_link)do
PillCopyProxy:checkChapterDataReadyByCopyId(g,e,a)
end
else
c()
end
else
c()
end
end
S[6458]=function(a,b,c)
if b.strongh_link then
if#b.strongh_link>0 then
local d=#b.strongh_link
local e=function()
d=d-1
if d==0 then
c()
end
end
for f,g in ipairs(b.strongh_link)do
copyInfoDataController:checkChapterDataReadyByCopyId(g,e,a)
end
else
c()
end
else
c()
end
end
S[6459]=function(a,b,c)
if"not_In_Guild"==b then
g.mainData.legionCrossServerData:quitLegion()
return
elseif"ok"==b then
a._apply_Offset=0
g.mainData.legionCrossServerMemberData:clearApplyList()
sendNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_CLEAR_APPLY)
elseif"failed"==b then
g.mainData.legionCrossServerMemberData:clearApplyList()
a._apply_Offset=0
a:doApplyList()
else
a:showReturnMessage(b)
end
end
S[6460]=function(a)
a.listViewSkill:removeAllChildrenWithCleanup(true)
local b=a.item:getNextSkills()
for c,d in ipairs(b)do
local e=PloyProgressSkillItem:new()
local f=a.item.progress_level
local g=d[1]
local h=1
e:setSkillId(d[2],g,h,f)
a.listViewSkill:pushBackCustomItem(e)
end
end
S[6461]=function(a)
a.panel=g.baseJsonUI:new("UI_lineUp_main")
a:initFormationSlot()
a.ui=a.panel
local b=a.panel:getUIByName("Panel_1")
b:setTouchEnabled(false)
a.label_num=a.panel:getUIByName("Label_number")
a.label_num:setText(string.format(lang("formation_14"),g.mainData.heroFormationData:getHeroNum()))
end
S[6462]=function(a)
a.purpleGoldGiftAttrMap={}
a.purpleGoldGiftAllAttrMap={}
for b=1,a.purpleGold_rank do
if a.giftMap_purpleGold[b]then
local c=g.databaseManager.herogiftReader:getRowById(a.giftMap_purpleGold[b])
g.attrUtil:addAttrs(a.purpleGoldGiftAttrMap,c["attri_ids"])
g.attrUtil:addAttrs(a.purpleGoldGiftAllAttrMap,c["add_all_attri"])
end
end
end
S[6463]=function(a)
super.ctor(a)
g.assetManager:addSpriteFrameByName("UI_cuplicate")
a._args=tb
a._tabButtons=nil
a._lastTabIndex=nil
a._lastBtn=nil
a._selectSp=nil
a._selectSpContainer=nil
a:loadRes()
a:addBindable()
a:initlayout()
a:updateNum()
a:sceneReady()
a._bgSound=AudioEngine.playEffectByID(100)
end
S[6464]=function(a)
if a.icon==nil then
a.icon=g.priceIconFactory:createIconByTable(a._data.rewardFormat,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,false,g.soundConst.SOUND_CHAT_SEND_BTN)
a.panel_reward:addChild(a.icon)
else
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
a:addIcon()
end
end
S[6465]=function(a)local b=CCArray:create()b:addObject(CCDelayTime:create(145/FrameRate))b:addObject(CCFadeTo:create(1/FrameRate,1*255))b:addObject(CCDelayTime:create(5/FrameRate))b:addObject(CCFadeTo:create(23/FrameRate,0))a.lay_bg:runAction(CCSequence:create(b))end
S[6466]=function(a)local b={}b.Button_add=g.soundConst.SOUND_BAG_OPEN_GRID_BTN b.Button_add10=g.soundConst.SOUND_BAG_OPEN_GRID_BTN b.Button_max=g.soundConst.SOUND_BAG_OPEN_GRID_BTN b.Button_reduce=g.soundConst.SOUND_BAG_OPEN_GRID_BTN b.Button_reduce10=g.soundConst.SOUND_BAG_OPEN_GRID_BTN b.Button_min=g.soundConst.SOUND_BAG_OPEN_GRID_BTN b.Button_cancel=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_confirm=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[6467]=function(a)local b={}b.Button_again=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_confirm=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_yulan=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_one=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_ten=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_chakanxinxi=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_zhanxiannashi=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[6468]=function(a)local b={}b.Button_strength=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_autoAdd=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_quickLevelup=g.soundConst.SOUND_UI_NORMAL_CLICK b.Image_cost1=g.soundConst.SOUND_CHAT_SEND_BTN b.Image_cost2=g.soundConst.SOUND_CHAT_SEND_BTN b.Image_cost3=g.soundConst.SOUND_CHAT_SEND_BTN b.Image_cost4=g.soundConst.SOUND_CHAT_SEND_BTN b.Image_cost5=g.soundConst.SOUND_CHAT_SEND_BTN return b end
S[6469]=function(a)
local b={}
b["Button_battle"]=function()
local b=function()
g.rewardManager:addRewardsByFixTb(a.data["task_reward_item"],false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.data["task_reward_item"])
a:setBtnState()
end
a.proxy:recvTaskReward({a.data["id"]},b)
end
return b
end
S[6470]=function(a)
local b={}
b["Button_toRed"]=function()a:onButtonToRed()end
b["Button_exit"]=function()a:onButtonExit()end
b["Panel_touch"]=function()a:onPanelTouch()end
b["Panel_icon1"]=function()a:onPanelIcon(1)end
b["Panel_icon2"]=function()a:onPanelIcon(2)end
return b
end
S[6471]=function(a,b)
a._soaringCell=a.CopyAccountCell:new()
a._soaringCell:setData(g.priceTypeConst.SOARING_COIN,a._dto.soaring_coin)
b:addChild(a._soaringCell)
if a._dto.drop_item then
a._itemCell=a:_createDropItemCell3(a._dto.drop_item,true)
a._itemCell:setPositionX(150)
b:addChild(a._itemCell)
end
end
S[6472]=function(a,b)
a.tabList:resetData(b)
local c=a.tabList:getShowAllCell()
local d=CCDirector:sharedDirector():getRunningScene():convertToNodeSpace(ccp(568,320))
local e=c[1]:getParent():convertToNodeSpace(d)
a:moveMotion(c,ccp(e.x-70,e.y-45))
end
S[6473]=function(a,b)
b.isMine=true
b.is_same_legion=true
a._treasureCart=b
a:startFreight(4,b)
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.legionCrossFreightTreasureCartPanel)then
g.moduleManager.close(g.panelNameConst.legionCrossFreightTreasureCartPanel)
end
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.legionCrossFreightTreasureCartInvitePanel)then
g.moduleManager.close(g.panelNameConst.legionCrossFreightTreasureCartInvitePanel)
end
end
S[6474]=function(a,b)
for c,d in ipairs(b["base_ids"])do
local e=g.databaseManager.affixReader:getName(d[1])
a["label_attr"..c]:setText(string.format("%s",d[2]))
a["label_name"..c]:setText(string.format("%s:",e))
end
a.attrBonus:setText("")
end
S[6475]=function(a,b)
if a.itemIcon then
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
end
local c=b.dbItem.id
local d=b.num
a.itemIcon=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,c,d,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK)
a.img_icon:addChild(a.itemIcon)
end
S[6476]=function(a,b)
if not a._data or not a._data["info"]then
return
end
local c=a._data["info"]
a.icon=BaseHeroIcon:new()
a.icon:setHeroInfo(c)
a.icon:setPosition(ccp(a._img_slot:getPositionX(),a._img_slot:getPositionY()))
a:addChild(a.icon,0)
end
S[6477]=function(a,b)
if not a._data or not a._data["info"]then
return
end
local c=a._data["info"]
a.icon=BaseHeroIcon:new()
a.icon:setHtid(c)
a.icon:setPosition(ccp(a._img_slot:getPositionX(),a._img_slot:getPositionY()))
a:addChild(a.icon,0)
end
S[6478]=function(a,b)
if not a:checkTime()then
return
end
local c=b.sData.mission_reward
if g.mainData.bagData:bagIsFullByBagReward(c)then
g.alertSuspend:showAlert(lang("translate_1569"))
else
g.network:sendMsg(g.netConst.CS_ACTIVITY_TKCEREMONY_FETCH_TASK_REWARD,function(c,d)a:onFetchTaskReward(c,b)end,{b.id})
end
end
S[6479]=function(a,b)
if not b or type(b)~="table"then
return{},0
end
local c={}
local d=b.copper or 0
if b.item then
for e,f in pairs(b.item)do
table.insert(c,{g.priceTypeConst.ITEM,tonumber(e),tonumber(f)})
end
end
return c,d
end
S[6480]=function(a,b)
local c=a.initData
local d=g.databaseManager.godArmBookReader:getRowById(c.id)
local e=g.databaseManager.godArmBookStarReader:getRowById(d.godArm_star_consume[c.star+1])
local f=e.star_cost[b][1]
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=f})
end
S[6481]=function(a,b)
local c=a.proxy:getPanelShowReward(b)
if a.lastReward then
for d,e in ipairs(c)do
if a.lastReward[d]and a.lastReward[d][3]~=e[3]then
a.rewardChange=true
break
end
end
end
if a.rewardChange then
a.reward_listViewAdapter:resetData(c)
a.lastReward=c
end
end
S[6482]=function(a,b)local c={}for d,e in ipairs(b)do local f=e:getParent():convertToWorldSpace(ccp(e:getPosition()))local g=a.panel:convertToNodeSpace(f)local h=a:getItemEffect()table.insert(c,h)h:setPosition(g)a:addNode(h)end return c end
S[6483]=function(a,b,c)
a.label_att_name:setVisible(not b)
a.label_att_num:setVisible(not b)
a.label_att_per:setVisible(not b)
a.image_suo_no:setVisible(not b)
a.image_suo_yes:setVisible(not b)
a.label_tishi:setVisible(b)
a.label_lock6:setVisible(false)
if b and c then
a.label_tishi:setText(c)
end
end
S[6484]=function(a,b,c)
print("connect --",b,c)
a.host=b
a.mConn=CNetwork:sharedNetwork():newConnection()
a.mConn:registerBodyFunc(function(b,c)
a:onBodyData(b,c)
end)
a.mConn:registerCloseFunc(function()
a:onClosed()
end)
return a.mConn:connect(b,c)
end
S[6485]=function(a,b,c)
super.ctor(a)
a.proxy=SuperMapEnterProxy:ins()
a.data=c
a.beginAccTime=a.data.start_time
a.buildInfo=a.data.build_info
local d=g.databaseManager.clanContendReader:getRowById(1)
a.maxAccTime=d.onHook_upperLimit
a.minAccTime=d.onHook_lowerLimit
a.stageChange=1
a:dataReady()
end
S[6486]=function(a)
AudioEngine.playEffectByID(788)
a.Panel_shengli:setVisible(true)
if not a.victoryEffect then
local b=function()
a.Panel_shengli:setVisible(false)
a.victoryEffect:removeFromParentAndCleanup(true)
a.victoryEffect=nil
end
a.victoryEffect=g.uiEffectUtil:playArmature("clanContend_shengli","clanContend_shengli",ccp(0,0),0,a.Panel_shengli,0,b)
end
end
S[6487]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_click_build_cell1_2")
a:addChild(a.panel)
a.Image_tishi_left=a.panel:getUIByName("Image_tishi_left")
a.Image_tishi_right=a.panel:getUIByName("Image_tishi_right")
a.Label_time=a.panel:getUIByName("Label_time")
a.Image_right=a.panel:getUIByName("Image_right")
a.Image_left=a.panel:getUIByName("Image_left")
end
S[6488]=function(a)
a.panel=g.baseJsonUI:new("UI_jewel_purpleGold_selecttips")
a:addWidget(a.panel)
a.labelDes=a.panel:getUIByName("Label_des")
a.labelGold=a.panel:getUIByName("Label_goldNum")
a.panelCost=a.panel:getUIByName("Panel_show")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[6489]=function(a)
a.panel=g.baseJsonUI:new("UI_pet_purpleGold_selecttips")
a:addWidget(a.panel)
a.labelDes=a.panel:getUIByName("Label_des")
a.labelGold=a.panel:getUIByName("Label_goldNum")
a.panelCost=a.panel:getUIByName("Panel_show")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[6490]=function(a)
a.panel=g.baseJsonUI:new("UI_pet_purpleGold_selecttips_tm")
a:addWidget(a.panel)
a.labelDes=a.panel:getUIByName("Label_des")
a.labelGold=a.panel:getUIByName("Label_goldNum")
a.panelCost=a.panel:getUIByName("Panel_show")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[6491]=function(a)
a.panel=g.baseJsonUI:new("UI_soul_skill_resolve_cell")
a:addChild(a.panel)
a.panel:addEvent(a:_createTabEvent())
a.panel:addTouchBeginSoundMap(a:_createTabSound())
a.Image_icon=a.panel:getUIByName("Image_icon")
a.Image_quality=a.panel:getUIByName("Image_quality")
a.Image_chose=a.panel:getUIByName("Image_chose")
end
S[6492]=function(a)g.assetManager:loadRes(string.format("%s%s",RES_PATH,REBEL_SHOW_DOWN_ARMA))g.assetManager:loadRes(string.format("%s%s",RES_PATH,REBEL_SHOW_UP_ARMA))g.assetManager:loadRes(string.format("%s%s",RES_PATH,WARNING_ARMA))local b=a:_getWordResConst()g.assetManager:loadRes(string.format("%s%s",b.path,b.name))end
S[6493]=function(a)g.assetManager:removeRes(string.format("%s%s",RES_PATH,REBEL_SHOW_DOWN_ARMA))g.assetManager:removeRes(string.format("%s%s",RES_PATH,REBEL_SHOW_UP_ARMA))g.assetManager:removeRes(string.format("%s%s",RES_PATH,WARNING_ARMA))local b=a:_getWordResConst()g.assetManager:removeRes(string.format("%s%s",b.path,b.name))end
S[6494]=function(a)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_buffGtime"),"000000",2)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_buffJtime"),"000000",2)
g.util.addLabelStrokeHex(a.lb_legionNameMy,"000000",2)
g.util.addLabelStrokeHex(a.lb_legionNameEnemy,"000000",2)
g.util.addLabelStrokeHex(a.lb_bossName,"000000",2)
end
S[6495]=function(a)removeNotification(g.noteConst.HERO_ADD_SPIRIT_OK,a)removeNotification(g.noteConst.HERO_REMOVE_SPIRIT_OK,a)removeNotification(g.noteConst.HERO_TRANSFER_SPIRIT_OK,a)removeNotification(g.noteConst.FORMATION_HERO_ON_OK,a)removeNotification(g.noteConst.SPIRIT_REINFORCE_OK,a)removeNotification(g.noteConst.SPIRIT_ADVANCED_OK,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.SPIRIT_TO_RED_OK,a)end
S[6496]=function(a)
if a._curGrade==a._proxy:getCurGrade()then return end
a._curGrade=a._proxy:getCurGrade()
local b=a._proxy:getGradeDataByID(a._curGrade)["rank_name"]
a.Label_rank_name:setText(b)
a:_setHeroShow()
local c=a._proxy:getGradeDataByID(a._curGrade)["player_title_id"][1]
a:setPlayerTitle(c)
end
S[6497]=function(a)
if a._img_post_dialog then
local b=a._proxy:getInfoData()
local c=b["post"]
if c and string.len(c)>0 then
a._img_post_dialog:setVisible(true)
else
a._img_post_dialog:setVisible(false)
end
local d=function()a._img_post_dialog:setVisible(false)end
g.util:performWithDelay(a,d,3)
end
end
S[6498]=function(a)
if a.freightTimerAdapter then
a.freightTimerAdapter:dispose()
a.freightTimerAdapter=nil
end
if a._listView then
a._listView:dispose()
a._listView=nil
end
for b,c in ipairs(a.defenderItem)do
c:dispose()
end
a.defenderItem=nil
a._proxy=nil
a._dataClass=nil
a:removeNoter()
super.dispose(a)
end
S[6499]=function(a)
if(a.progress_record and a.progress_record["progress_hero_cost"][1])then
local b=a.progress_record["progress_hero_cost"][1][1]
local c=0
if(a.heroInfo["htid"]==b)then
c=-1
end
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="hero",data=b,fixNum=c})
end
end
S[6500]=function(a)
local b=a.tabButtons.currentBtn:getTag()
if b==BagConsts.BUTTONAWAKEFRAGMENT then
a._listViewAdapter2:resetData(a:updateData())
a._listViewAdapter:resetData(a.proxy:getItemTbByBagType("awake"))
else
a._listViewAdapter:resetData(a:updateData())
a._listViewAdapter2:resetData(a.proxy:getItemTbByBagType("awake_fragment"))
end
a:updateGridStatus()
end
S[6501]=function(a)
local b=a.tabButtons.currentBtn:getTag()
if b==BagConsts.BUTTONFRAGMENT then
a._listViewAdapter2:resetData(a:updateData())
a._listViewAdapter:resetData(a.proxy:getItemTbByBagType("arm"))
else
a._listViewAdapter:resetData(a:updateData())
a._listViewAdapter2:resetData(a.proxy:getItemTbByBagType("fragment"))
end
a:updateGridStatus()
end
S[6502]=function(a)
local b=a.tabButtons.currentBtn:getTag()
if b==BagConsts.BUTTONGODFRAGMENT then
a._listViewAdapter2:resetData(a:updateData())
a._listViewAdapter:resetData(a.proxy:getItemTbByBagType("god_arm"))
else
a._listViewAdapter:resetData(a:updateData())
a._listViewAdapter2:resetData(a.proxy:getItemTbByBagType("god_arm_fragment"))
end
a:updateGridStatus()
end
S[6503]=function(a)
local b=a.tabButtons.currentBtn:getTag()
if b==BagConsts.BUTTONPETFRAGMENT then
a._listViewAdapter2:resetData(a:updateData())
a._listViewAdapter:resetData(a.proxy:getItemTbByBagType("pet"))
else
a._listViewAdapter:resetData(a:updateData())
a._listViewAdapter2:resetData(a.proxy:getItemTbByBagType("pet_fragment"))
end
a:updateGridStatus()
end
S[6504]=function(a)
local b=a.tabButtons.currentBtn:getTag()
if b==BagConsts.BUTTONTREASUREFRAGMENT then
a._listViewAdapter2:resetData(a:updateData())
a._listViewAdapter:resetData(a.proxy:getItemTbByBagType("treasure"))
else
a._listViewAdapter:resetData(a:updateData())
a._listViewAdapter2:resetData(a.proxy:getItemTbByBagType("treasure_fragment"))
end
a:updateGridStatus()
end
S[6505]=function(a)
local b=a:getHero()
local c={}
local d=g.mainData.userdata.level>=50 and g.itemQualityConst.ITEN_QUALITY_PURPLE or g.itemQualityConst.ITEN_QUALITY_BLUE
for e,f in ipairs(b)do
if f.record.init_quality<=d and f.evolve_level==0 and f.exp==0 then
table.insert(c,f)
end
end
return c
end
S[6506]=function(a)
local b=g.databaseManager.clanContendReader:getRowById(1)
local c=b["initial_energy"]
local d=b["min_energy"]
local e=g.mainData.superMapMapData:getUserData()
local f=e.userSelfInfo
local h=f.BaseUserWarInfo.Energy
if h<d then
h=d
end
a["Label_ziyuan1"]:setText(string.format("%s/%s",h,c))
end
S[6507]=function(a)
local b=function()
a._proxy:startFreightRequest(1,nil,function()
end)
a:close()
end
local c=a._dataClass._newCartQuality[1]
if c<5 then
g.alertManager:showAlert(lang("translate_4439"),b,lang("app_4"),cancelFunc,lang("app_5"),lang("app_6"),true)
else
b()
end
end
S[6508]=function(a,b)
super.ctor(a,b)
a._proxy=LegionCrossFreightProxy:ins()
a._dataClass=g.mainData.legionCrossFreightData
a.ready_treasure_cart=a._dataClass.ready_treasure_cart
a._configDb=a._dataClass._configDbReader:getRowById(1)
a.costType=g.mainData.configData:getConfig("legionCrossFreightRefreshCostType")
a:initLayout()
a:initData()
a:addNoter()
end
S[6509]=function(a,b)if a.isBtnAvailable==true then if a:checkGreatSealLevelUpRequest(a.item)==false then return end local c,d,e=a.item:getReinforceExp()if d>=e then b=0 end local f=function(b)a:onLvUp(b)end a.isBtnAvailable=false a.proxy:reinforceGreatSeal(a.item,b,f)end end
S[6510]=function(a,b,c)
local d=SuperMapTimeUtil:getCurPhases()[4]
c=c or d
super.ctor(a)
a._proxy=SuperMapMapProxy:ins()
local e=function(b,c)
a:initLayout()
a:initlist()
a:setOutSideClose(true)
a:resetData(b["ret"])
end
a._proxy:getGuildBattleLog(e,c)
end
S[6511]=function(a,b,c,d,e,f)
d.route=e
local h=d.dbItem.item_transfer_cost[1]
g.spendManager:spendByInfo(h[1],h[2])
d:_init()
d:_calculateAttr()
g.alertSuspend:showAlert(lang("translate_2835"))
sendNotification(g.noteConst.ARM_TO_GOLD_OK,d)
if f then
f()
end
end
S[6512]=function(a,b,c,d,e,f)
if b then
local h=d.progress_level+1
d:setProgressLevel(h)
g.spendManager:spendByInfo(g.priceTypeConst.COPPER,f)
if d.formationPos and d.formationPos>0 then
g.mainData.greatSealData:setCalculateFlag()
end
if e then
e()
end
sendNotification(g.noteConst.GREATSEAL_PROGRESS_OK,d)
end
end
S[6513]=function(a,b,...)
super.ctor(a,b)
local c={...}
a._data=c[1][1]
a._callBack=c[1][2]
a._other=c[1][3]
if a._other.type==DecomposeConst.BUTTON_REBORN_GOD then
a._data=a:sortGodGem(a._data)
end
a:init()
end
S[6514]=function(a)
a.panel=g.baseJsonUI:new("UI_famousHero_book_heroItem")
a:addChild(a.panel)
a.image_hero=a.panel:getUIByName("Image_hero")
a.image_hero:setPositionY(a.image_hero:getPositionY()-6)
a.image_hero:setVisible(false)
a.panel:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_ENDED then
a:cellSelectedBySelf()
end
end)
end
S[6515]=function(a)a.rpNode_root=RpNode:new()a.rpNode_root:setRootChangeCallback(function(b)a:onRpNodeRootChange(b)end)for b=1,7 do a["rpNode_"..b]=RpNode:new()a["rpNode_"..b]:setLeafCheckCallback(function()return a:checkActRedPointByDay(b)end)a.rpNode_root:addChild(a["rpNode_"..b])end end
S[6516]=function(a)
if a._copyDto.copyDialogStr then
if not a._copyDialog then
a._copyDialog=CopyDialog:new()
a._headImg:getParent():addChild(a._copyDialog)
local b,c=a._headImg:getPosition()
a._copyDialog:setPosition(ccp(b+50,c+120))
a._copyDialog:setVisible(false)
end
else
a:_clearCopyDialog()
end
end
S[6517]=function(a)
if a._tipType==g.shopConst.TIP_TYPE1 then
return lang("shop_refresh_tip1")
elseif a._tipType==g.shopConst.TIP_TYPE2 then
return lang("shop_refresh_tip2")
elseif a._tipType==g.shopConst.TIP_TYPE3 then
return lang("translate_1027")
elseif a._tipType==g.shopConst.TIP_TYPE4 then
return lang("translate_1579")
elseif a._tipType==g.shopConst.TIP_TYPE5 then
return lang("translate_1580")
end
end
S[6518]=function(a)if a.panel and not a.panel:isVisible()then return end if not a.itemIcon then return end for b,c in pairs(a.itemIcon)do local d=g.mainData.bagData:getNumByTempId(b)c:updateNums(d)local e=a.itemPlus and a.itemPlus[b]if e then e:setVisible(d<=0)end end end
S[6519]=function(a)
if g.guideManager:getCurStepDto()~=nil and g.guideManager:getCurStepDto().id>=301 and g.guideManager:getCurStepDto().id<=308 then
local b=g.databaseManager.discoverChooseReader:getFisrtChapterId()
g.moduleManager.open(g.sceneNameConst.discoverAttackScene,b,true)
else
g.moduleManager.open(g.sceneNameConst.discoverScene,nil,true)
end
end
S[6520]=function(a)
if not g.mainData.legionCrossServerData:getGuildID()then
return 0
end
if(a.calculateFlag==true)then
local b=a:getAllTechDto()
local c={}
for d,e in ipairs(b)do
local f=e:getAllAttrMap()
g.attrUtil:combineAttrs(c,f)
end
a.attrs=c
a.calculateFlag=false
end
return a.attrs
end
S[6521]=function(a)local b=a.power_info.power/a.db_config.primary_arm*100 for c,d in ipairs(a.db_config.arm_show)do local e=a._panel:getUIByName("ProgressBar_advance_light"..d[3])e:setPercent(b)e:setVisible(false)if d[2]<=b and b<=d[1]then e:setVisible(true)end end end
S[6522]=function(a)
local b=g.mainData.userdata.hero_partner_num_max
for c=1,b do
local d=g.mainData.userdata.hero_partner_gold[c]
local e=g.mainData.userdata.hero_partner_map[c]
if(d and(g.mainData.heroFormationData.partner[c]==nil)and(g.mainData.userdata.level>=e))then
return true
end
end
return false
end
S[6523]=function(a)
local b=g.mainData.worldChampionData:getCruStateDto()
local c=b.state
if c>WorldChampionConst.CONTEST_CAN_ZHUWEI[1]then
g.alertSuspend:showAlert(lang("translate_2407"),nil,1)
return
elseif c<=WorldChampionConst.CONTEST_CAN_ZHUWEI[1]then
c=WorldChampionConst.CONTEST_CAN_ZHUWEI[1]
end
g.moduleManager.open(g.panelNameConst.worldChampionZhuWeiPanel,{state=c})
end
S[6524]=function(a)
local b=function()
a._effect_util:playSucessEffect("qiyong",0)
a:loadRes("zhenfaTX_qiyong")
g.uiEffectUtil:playArmatureOnce("zhenfaTX_qiyong",nil,ccp(1136/2,640/2),1,a.panel:getUIByName("Panel_effect_down"),1)
a:updateButtonEquip()
a.formationBookItemGroup:showEquipImage()
end
a.proxy:sendUseFormationBook(a.select_book_id,b)
end
S[6525]=function(a)
local b={}
for c,d in ipairs(a:mapToTable(g.mainData.bagData.bagItemMap))do
if d.tempItemType==g.itemConsts.ITEM_TYPE_NORMAL or d.tempItemType==g.itemConsts.ITEM_TYPE_DIRECT then
if d.dbItem.sell and d.dbItem.sell==1 then
table.insert(b,d)
end
end
end
a:sortItem(b)
return b
end
S[6526]=function(a,b)
a.leader={}
a.defender={}
a.passenger={}
for c=1,4 do
a.passenger[c]={}
end
keyTable={}
if b then
for d,e in pairs(b)do
a[d]=e
table.insert(a.keyTable,d)
end
a.isSameLegion=b.is_same_legion or false
end
end
S[6527]=function(a,b)
a:clearTmpItemMap()
a.selectedItemsMap={}
for c,d in ipairs(b)do
if c<=a:getRefineryMaxNum()then
if a.currentSelectedType==DecomposeConst.ITEM then
table.insert(a.selectedItemsMap,d.id,d)
else
table.insert(a.selectedItemsMap,d.hid,d)
end
else
break
end
end
return a:getSelectedItemsTb()
end
S[6528]=function(a,b)local c=a.adapterInsMap[b]if c==nil then local d=adapterMap[b]c=d:new()a.adapterInsMap[b]=c a.panel:addChild(c.panel)c:setItem(a.item)c.greatSealPanel=a else c:update(a.item)end c.panel:setVisible(true)return c end
S[6529]=function(a,b)
local c=a:getBuildInfoData(b)
local d=c["level"]or 0
local e=g.databaseManager.clanBuildReader:getMaxLevel(b)or 0
if tonumber(d)>=e then return end
local f=a._info_data["curr_exp"]or 0
local h=g.databaseManager.clanBuildReader:getUpScore(b,d)or 0
if f>=h then return true end
end
S[6530]=function(a,b)
local c=g.resPathConst.PublicSource.."icon/public_icon_redPoint.png"
local d=ImageView:create()
d:setAnchorPoint(ccp(0.5,0.5));
d:loadTexture(c)
a._redPointTable[b]=d
b:addChild(d)
local e=tab.btn:getSize()
d:setPosition(ccp(e.width/2,e.height/2))
end
S[6531]=function(a,b)
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
local d=g.databaseManager.monsterTmplReader:getRowById(b)
c.motion_id=d.motion_id
c.path="hero/"
local e=g.actionDisplayManager:getActionSprite(c)
e:playArmature(g.fightConst.STAND_)
e:dispose()
a.pl_bossPosition:addNode(e)
e:setScale(0.8)
end
S[6532]=function(a,b)
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
local d=g.databaseManager.monsterTmplReader:getRowById(b)
c.motion_id=d.motion_id
c.path="hero/"
local e=g.actionDisplayManager:getActionSprite(c)
e:playArmature(g.fightConst.STAND_)
e:dispose()
a.pl_heroPosition:addNode(e)
e:setScale(0.8)
end
S[6533]=function(a,b)
local c={}
local d=a.strongh_info[b]
if d then
local e=g.databaseManager.copyReader:getRowById(b)
local f=e["star_number"]
for h=1,f do
if d["old_get_reward"]:getBitValueByIndex(h)~=d["get_reward"]:getBitValueByIndex(h)then
c[#c+1]=h
end
end
end
return c
end
S[6534]=function(a,b,c)
if a.data==nil or a.data.myInfo==nil then
sendNotification(g.fightNote.FN_FIGHTBEGIN,b)
else
local d=function(...)
a:removeFightBeginUI()
b()
end
a.data.cb=d
a.data.bOppoStart=c
a.ui=PVPFightStartUI:new(a.data)
a:addChild(a.ui)
end
end
S[6535]=function(a,b,c)
if not b or not c or type(b["armingDetail"])~="table"then return false end
local d=b["armingDetail"]
for e=1,7 do
local f=d[tostring(e)]
local g=a:isHaveBetterArm(e,f,c)or a:isArmCanProgress(f)
if(g==true)then
return true
end
end
return false
end
S[6536]=function(a,b,c)
local d=a.strongh_info[b]
if d then
local e=d["get_reward"]:clone()
d["old_get_reward"]=e
local f=BitArray:new()
f:setDecimal2BitArray(c)
local g=d["get_reward"]:orBitString(f:getBitString())
a:retsetStarNum(b,g:getDecimalValue())
a:calculateIsPass()
end
end
S[6537]=function(a,b,c)
local d={}
for e,f in ipairs(b)do
table.insert(d,f)
end
for g,h in ipairs(c)do
h["DefIsSelf"]=true
table.insert(d,h)
end
table.sort(d,function(a,b)
return a.BattleTime>b.BattleTime
end)
a:resetData(d)
end
S[6538]=function(a,b,c,d)
local e=b.dbItem.item_transfer_cost[1]
if not g.spendManager:checkIsEnoughByInfo(e[1],e[2],true)then
return false
end
g.network:sendMsg("forge.changeNirvanaGoldArmRoute",function(e,f)
a:onArmChangeRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
S[6539]=function(a,b,c,d)
local e=b.dbItem.item_transfer_cost[1]
if not g.spendManager:checkIsEnoughByInfo(e[1],e[2],true)then
return false
end
g.network:sendMsg("forge.changeNirvanaGoldAwakeRoute",function(e,f)
a:onAwakeChangeRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
S[6540]=function(a,b,c,d)
local e=b.dbItem.item_transfer_cost[1]
if not g.spendManager:checkIsEnoughByInfo(e[1],e[2],true)then
return false
end
g.network:sendMsg("forge.changeNirvanaGoldPetRoute",function(e,f)
a:onPetChangeRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
S[6541]=function(a,b,c,d)
local e=b.dbItem.item_transfer_cost[1]
if not g.spendManager:checkIsEnoughByInfo(e[1],e[2],true)then
return false
end
g.network:sendMsg("forge.changeNirvanaGoldTreasureRoute",function(e,f)
a:onTreasureChangeRoute(e,f,b,c,d)
end,{b.id,c})
return true
end
S[6542]=function(a)
a.Label_before_grade:setText(a._danChangeInfo.beforeRecord.dan_grading)
a.Image_before_grade:loadTexture(string.format("%s%s.png",g.resPathConst.trialRoad,a._danChangeInfo.beforeRecord.resource_icon))
a.Label_after_grade:setText(a._danChangeInfo.afterRecord.dan_grading)
a.Image_after_grade:loadTexture(string.format("%s%s.png",g.resPathConst.trialRoad,a._danChangeInfo.afterRecord.resource_icon))
end
S[6543]=function(a)
a.lb_name:setText(a._brochureDbItem["name"])
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._brochureDbItem["quality"])))
a.lb_type:setText(ArmConst.BROCHURE_TYPE_NAMES[a._brochureDbItem["affix_type"]])
a.lb_type:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._brochureDbItem["quality"])))
a:_addBrochureBg()
end
S[6544]=function(a)
local b=a._data.chapter_id
local c=a._data.copy_id
local d=a._proxy:checkStronghStarIsReach(b,c,a._index)
local e=""
if d then
e=string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_cuplicate_icon_reach")
else
e=string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_cuplicate_icon_undone")
end
a._markImg:loadTexture(e)
end
S[6545]=function(a)local b={}b.Button_back=function()g.guideManager:nextStep(a._guideDto)a:close()end b.Button_refinery=function()a:refinery()end b.Button_addLimit=function()a:openGrid()end b.Button_sell=function()a:refinery()end b.Button_sweep=function()a:onButtonSweep()end return b end
S[6546]=function(a,b)
a.Points=b.Points
a.DeadNum=b.DeadNum
a.LastDeadTime=b.LastDeadTime
a.FreeReviveNum=b.FreeReviveNum
a.BaseUserWarInfo=a.BaseUserWarInfo or BaseUserWarInfoDto:new(b.UserWarInfo)
a.BaseUserInfo=a.BaseUserInfo or BaseUserInfoDto:new(b.UserInfo)
a.BaseUserWarInfo:updateData(b.UserWarInfo)
a.BaseUserInfo:updateData(b.UserInfo)
end
S[6547]=function(a,b)
local c=a[string.format("_armature%d",b)]
if c then
c:removeFromParentAndCleanup(true)
c=nil
a[string.format("_armature%d",b)]=nil
end
local d=a[string.format("_armature%d_down",b)]
if d then
d:removeFromParentAndCleanup(true)
d=nil
a[string.format("_armature%d_down",b)]=nil
end
end
S[6548]=function(a,b)
local c=b.data
a._member_list=a._proxy:getMemberList()
if c and a._list_adapter and a._member_type==a._cur_type then
local d=c[1]
if not d then return end
for e,f in pairs(d)do
local g=a._member_list[f]
if g then
a._list_adapter:changeDataAtIndex(f,g)
end
end
end
end
S[6549]=function(a,b)
local c=b.data
local d=b.id
local e=c.index
a.proxy:make(a.login_num,function()
a:setBtnState()
g.rewardManager:addRewardsByFixTb({a.reward[e]},false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{a.reward[e]})
end,e-1)
end
S[6550]=function(a,b)
local c=b.id
local d={x=b.offset[1],y=b.offset[2]}
local e=b.scale
local f=g.spineSpriteManager:getLihuiSprite(c)
f:setPosition(ccp(f:getPositionX()+d.x,f:getPositionY()+d.y))
f:setScale(e)
return f
end
S[6551]=function(a,b)
local c=nil
local d=a.arm:getArmInfo()
if(d)then
local e=d:getMasterLevel(b)
if(e>a.last_master_level)then
c=function()g.moduleManager.open(g.panelNameConst.armMasterOk,{["level"]=e-1,["id"]=b})end
a.last_master_level=e
end
end
return c
end
S[6552]=function(a,b)
local c={
login_name=g.loginHash.feignRoleId,
groupid=g.server.groupid,
time=g.timeManager:getServerTime(),
qid=g.loginHash.qid,
uid=g.mainData.userdata.uid,
uuid=g.SDKUtil.getDeviceInfo().UUID,
}
local d=g.platformUtil:createParaString(c)
return b.."?actid=123".."&"..d
end
S[6553]=function(a,b,c)
super.ctor(a)
a._proxy=RaffleProxy:ins()
a.show_pos=1
a:loadRes()
a._proxy:checkDataAvialable(function(...)a:dataReady()end)
a._armature={}
a._armature_down={}
a._panel_hero_tb={}
a._heroarmature={}
a._timerId=-1
a._timerId_talk=-1
end
S[6554]=function(a,b,c)
super.setData(a,b,c)
a.index=c
a.nameLab:setText(string.format(lang("translate_2176"),b[1]))
a.expDesLab:setText(string.format(lang("translate_2177"),b[1]))
a.expandBtn:setTitleText(string.format(lang("translate_2178"),b[2]))
end
S[6555]=function(a,b,c)
local d=b["dbItem"]["colorGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_3137"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3139")))
end
return false
end
return true
end
S[6556]=function(a,b,c)
local d=b["dbItem"]["colorGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_3326"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3328")))
end
return false
end
return true
end
S[6557]=function(a,b,c)
local d=b["dbItem"]["colorGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_3395"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3397")))
end
return false
end
return true
end
S[6558]=function(a,b,c)
local d=b["dbItem"]["colorGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_3506"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3508")))
end
return false
end
return true
end
S[6559]=function(a,b,c)
local d=b["dbItem"]["purpleGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_2831"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2832")))
end
return false
end
return true
end
S[6560]=function(a,b,c)
local d=b["dbItem"]["purpleGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_2848"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2849")))
end
return false
end
return true
end
S[6561]=function(a,b,c)
local d=b["dbItem"]["purpleGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_2920"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2921")))
end
return false
end
return true
end
S[6562]=function(a,b,c)
local d=b["dbItem"]["trayGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_3776"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3778")))
end
return false
end
return true
end
S[6563]=function(a,b,c)
local d=b["dbItem"]["trayGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_3779"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3781")))
end
return false
end
return true
end
S[6564]=function(a,b,c)
local d=b["dbItem"]["trayGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_3782"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3784")))
end
return false
end
return true
end
S[6565]=function(a,b,c)
local d=b["dbItem"]["trayGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_3785"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3787")))
end
return false
end
return true
end
S[6566]=function(a,b,c,d)
local e={}
for f,h in pairs(c)do
g.attrUtil:addAttr(e,f,h)
end
g.attrUtil:addAttrs(e,d)
for i,j in pairs(e)do
e[i]=math.floor(j)
end
local k=g.attrUtil:getAttrList(e)
b.attrShowMap=k
end
S[6567]=function(a)a._panel=g.baseJsonUI:new"UI_national_selectCountry_main"a:addWidget(a._panel)a.lb_countrydiv=a._panel:getUIByName"Label_countrydiv"a.pl_country=a._panel:getUIByName"Panel_country"a.pl_effect=a._panel:getUIByName"Panel_effect"a._select_armature=UIEffectUtil:playArmature("nationalwarTX",nil,ccp(0,0),0,a.pl_effect,1)a._select_armature:setVisible(false)end
S[6568]=function(a)
a:removeNoter()
a:removeRes()
a:_removeHeadImage()
for b,c in pairs(a.tabBtns)do
if c.listObj then
c.listObj:dispose()
end
end
if a.tabButtons then a.tabButtons:dispose()a.tabButtons=nil end
if a.tabRewardButtons then a.tabRewardButtons:dispose()a.tabRewardButtons=nil end
super.dispose(a)
end
S[6569]=function(a)
super.ctor(a)
a.groupImg=a.contentPanel:getUIByName("Image_group")
a.nameLab=a.contentPanel:getUIByName("Label_name")
a.scoreLab=a.contentPanel:getUIByName("Label_reward1")
a.fcPnl=a.contentPanel:getUIByName("Panel_fightnum")
a.fcLab=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a.fcPnl:addChild(a.fcLab)
end
S[6570]=function(a)
if a.reward and g.util:checkBagsFullByRewards(a.reward)then
return
end
local b=function()
g.rewardManager:addRewardsByFixTb(a["reward"],false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a["reward"])
if a.cbFun then a.cbFun()end
a:close()
end
a.proxy:getBoxReward(a.id,b)
end
S[6571]=function(a)
if a.userInfo.BaseUserWarInfo.State==g.superMapBrawlConst.EGuildWarUserState.GWUS_MARCH then
a.Image_zhuangtai:setVisible(true)
a.Image_zhuangtai2:setVisible(false)
elseif a.buildInfo:checkUserIsFight(a.userInfo.BaseUserInfo.Uid)then
a.Image_zhuangtai:setVisible(false)
a.Image_zhuangtai2:setVisible(true)
else
a.Image_zhuangtai:setVisible(false)
a.Image_zhuangtai2:setVisible(false)
end
end
S[6572]=function(a)
if a.userInfo.BaseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_MARCH then
a.Image_zhuangtai:setVisible(true)
a.Image_zhuangtai2:setVisible(false)
elseif a.buildInfo:checkUserIsFight(a.userInfo.BaseUserInfo.Uid)then
a.Image_zhuangtai:setVisible(false)
a.Image_zhuangtai2:setVisible(true)
else
a.Image_zhuangtai:setVisible(false)
a.Image_zhuangtai2:setVisible(false)
end
end
S[6573]=function(a)
if not a._data or not a._data["info"]then
return
end
local b=a._data["info"]
a.icon=BaseItemIcon:new()
a.icon:setItemInfo(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
a.icon:setPosition(ccp(a._img_slot:getPositionX(),a._img_slot:getPositionY()))
a:addChild(a.icon,0)
end
S[6574]=function(a)
if not a._data or not a._data["info"]then
return
end
local b=a._data["info"]
a.icon=BaseItemIcon:new()
a.icon:setTemplateId(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
a.icon:setPosition(ccp(a._img_slot:getPositionX(),a._img_slot:getPositionY()))
a:addChild(a.icon,0)
end
S[6575]=function(a)
local b
if a._type==a._dataClass.ROB then
a.lb_title:setText(lang("ui_4669"))
b=a._dataClass._robRecordData
elseif a._type==a._dataClass.REVENGE then
a.lb_title:setText(lang("ui_4656"))
b=a._dataClass._revengeRecordData
end
a._proxy:funcTip("刷新掠夺/复仇记录 "..a._type,b)
a._listView:resetData(b)
end
S[6576]=function(a)
local b=ImageView:create()
b:loadTexture(string.format("res/gameImage/icon/beauty/%s.png",a.data.token_Db.lihui))
b:setAnchorPoint(ccp(0.5,0.5))
b:setScale(0.8)
b:setPosition(ccp(a.panel_hero:getContentSize().width/2,a.panel_hero:getContentSize().height/2))
a.panel_hero:addChild(b)
end
S[6577]=function(a)
local b=a._pageNavigator:getCurrentPage()
local c=100
if b-500>=c then
a._pageNavigator:setCurrentPage(a._pageNavigator:getCurrentPage()-500)
a.lb_cost:setText(a._pageNavigator:getCurrentPage())
else
a._pageNavigator:setCurrentPage(c)
a.lb_cost:setText(c)
end
a._proxy:setNormalAutoBuyGoldLimit(a._pageNavigator:getCurrentPage())
end
S[6578]=function(a)
local b=require("game.modules.teamBattleCS.TeamBattleCSProxy"):ins()
local c=function(...)
if b.openSign=="ok"then
g.moduleManager.open(g.panelNameConst.teamBattleCSPanel)
elseif b.openSign=="not_open"then
g.moduleManager.open(g.panelNameConst.teamBattleCSBetweenPanel)
else
g.alertSuspend:showAlert(lang("translate_1894"))
end
end
b:checkDataAvialable(function(...)c()end)
end
S[6579]=function(a)
local b={}
b["Button_back"]=function(...)
sendNotification(g.shopConst_TM.NOTE_SHOP_RED_POINT)
a._close()
end
b["Button_refresh"]=function(...)a:_refreshList()end
b["Button_shortcutBuy"]=function()a:_quickBuy()end
b["Button_explain"]=function(...)
g.moduleManager.open(g.panelNameConst.introductionPanel,144)
end
return b
end
S[6580]=function(a)
local b={}
for c,d in ipairs(a:getTreasure())do
if d.dbItem.if_exp==0 then
local e,f=d:getReinforceExp()
if e==1 and f==0 and d.progress_level==0 and a:checkComposeQuality(d.dbItem.quality)then
table.insert(b,d)
end
end
end
a:sortArmItemLower(b)
return b
end
S[6581]=function(a,b)
a._armBg=BaseItemBigIcon:new()
a._armBg:setTemplateId(b)
a._panel_arm:addChild(a._armBg,1)
a._armBg:setPosition(ccp(0,150))
a._armBg:playFloat()
if(ArmConst.isArm(a.arm.type))then
a._armBg:setScale(0.9)
else
a._armBg:setScale(1)
end
end
S[6582]=function(a,b)
b=tonumber(b)or 0
a.equipAttr=b
local c=(b~=0 and a.titleData)and a.titleData[a.equipAttr]or nil
if c and c.titleCData then
a.bEquipAttrAll=c.titleCData.equip_all
a.equipAttrMap=g.attrUtil:getAttrMap(c.titleCData.equip_attr)
else
a.bEquipAttrAll=1
a.equipAttrMap={}
end
end
S[6583]=function(a,b)if a._spiritEffect then if not tolua.isnull(a._spiritEffect)and a._spiritEffect:getParent()then a._spiritEffect:removeFromParentAndCleanup(true)end a._spiritEffect=nil end if a.iconItem and not tolua.isnull(a.iconItem)then a.iconItem:setAnchorPoint(ccp(.5,.5))a.iconItem:setPosition(ccp(100,70))end end
S[6584]=function(a,b)
if a.heroInfo and g.mainData.herosData:getHeroInfo(a.heroInfo.hid)==nil then
return 0
end
if b.type==1 and a.heroInfo then
return g.heroDressStoryManager:getDressAngerBuff(a.heroInfo.record.heroStory_dress_id)
end
if b.type==2 and a.heroInfo then
return g.heroDressStoryManager:getDressAttackBuff(a.heroInfo.record.heroStory_dress_id)
end
return 0
end
S[6585]=function(a,b)
local c={}
local d={}
for e,f in pairs(g.mainData.bagData.bagSoulJadeMap)do
table.insert(c,f)
end
local h=g.mainData.heroFormationData:getAllSoulJade()
for i,j in pairs(h)do
if(j["formationPos"]~=b)then
table.insert(d,j)
end
end
return c,d
end
S[6586]=function(a,b)
local c={}
local d={}
for e,f in pairs(g.mainData.bagData.bagSoulStoneMap)do
table.insert(c,f)
end
local h=g.mainData.heroFormationData:getAllSoulStone()
for i,j in pairs(h)do
if(j["formationPos"]~=b)then
table.insert(d,j)
end
end
return c,d
end
S[6587]=function(a,b,c)
super.setData(a,b,c)
a._data=b
a.lb_name:setText(b.dbItem.name)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:composeStatus()
a:addItemIcon(b)
end
S[6588]=function(a,b,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
if a._isSelect==false then
a._isSelect=true
a.img_select:setVisible(true)
a.proxy:pushItemInMap(a._data,a._type)
else
a._isSelect=false
a.img_select:setVisible(false)
a.proxy:popItemFromMap(a._data,a._type)
end
end
end
S[6589]=function(a,b,c)local d=a:getItemByTempId(b)local e={}local f=c for g,h in ipairs(d)do f=f-h.num if f<=0 then table.insert(e,{h.id,f+h.num})break end table.insert(e,{h.id,h.num})end return e end
S[6590]=function(a,b,c,d)
if a._guideFrameHandUI~=nil then
a._guideFrameHandUI:hideHand(true)
a._guideFrameHandUI:hideArmature(true)
return
end
local e=b:getSize()
a._guideFrameHandUI=GuideFrameHandUI:new()
a._guideFrameHandUI:setPosition(ccp(0,e.height/2))
a._guideFrameHandUI:setRadius(c,d)
b:addChild(a._guideFrameHandUI)
end
S[6591]=function(a,b,c,d,e,f)if b then for g,h in ipairs(b)do if not tolua.isnull(h)then if h.initItem and not h.iconItem then h:initItem(h._data or h.data)end h:setVisible(true)if h.setOpacity then h:setOpacity(255)end end end end if e then e()end end
S[6592]=function(a)
g.mainData.legionCrossServerData:unbindSetter("_guild_level_change",a)
g.mainData.legionCrossServerData:unbindSetter("_guild_post_change",a)
g.mainData.legionCrossServerData:unbindSetter("_guild_name",a)
g.mainData.legionCrossServerData:unbindSetter("_guild_qq_change",a)
g.mainData.legionCrossServerData:unbindSetter("_guild_build_change",a)
g.mainData.legionCrossServerData:unbindSetter("_guild_icon_change",a)
g.mainData.legionCrossServerData:unbindSetter("_guild_sign_change",a)
end
S[6593]=function(a)
regNotification(g.noteConst.HERO_ADD_YANWU_OK,a.onAddYanWu,a)
regNotification(g.noteConst.HERO_REMOVE_YANWU_OK,a.onRemoveSpirit,a)
regNotification(g.noteConst.HERO_TRANSFER_YANWU_OK,a.onTransferSpirit,a)
regNotification(g.noteConst.FORMATION_HERO_ON_OK,a.onHeroOnOK,a)
regNotification(g.noteConst.YANWU_REINFORCE_OK,a.update,a)
regNotification(g.noteConst.YANWU_ADVANCED_OK,a.onAdvanceOk,a)
end
S[6594]=function(a)regNotification(g.noteConst.REFINERY_ADD_ICON,a.onAddIcon,a)regNotification(g.noteConst.REFINERY_SHOW,a.onShowTip,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.updateRedPoint,a)regNotification(g.noteConst.HERO_NEW,a.updateRedPoint,a)regNotification(g.noteConst.HERO_DEL,a.updateRedPoint,a)regNotification(g.noteConst.NOTE_DECOMPOSE_BTN_STATE_CHG,a.refreshBtnState,a)end
S[6595]=function(a)
regNotification(g.superMapConst.CC_PUSH_BUILD_GUILD_CHANGE,a.refreshAllQuene,a)
regNotification(g.superMapConst.CC_PUSH_USER_STATE_CHANGE,a.refreshAllQuene,a)
regNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_BEGIN,a.refreshAllQuene,a)
regNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_END,a.refreshAllQuene,a)
regNotification(g.superMapConst.CC_PUSH_ENTER_MAP,a.refreshAllQuene,a)
regNotification(g.superMapConst.CC_NOTE_GOTO_BATTLE_LIST,a.gotoBattleList,a)
end
S[6596]=function(a)
if g.mainData.userdata.search_name_close then
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2217"),lang("friend_18"),nil)
return
end
local b=a._inputBox:getText()
if b and string.len(b)>0 then
a._type=a._search_type
a._proxy:doSearch(b)
else
g.tipsManager:showTextTips(lang("legion_input_name"))
end
end
S[6597]=function(a)
local b=a._proxy:getAttackInfoByFightNum(a._cur_fight_num)
if b then
a._attack_info=b
local c,d=a:getCurAttackUid()
a._my_user_info=a._proxy:getUserInfoByUid(c)
a._enemy_user_info=a._proxy:getUserInfoByUid(d,true)
a:updateNewFightInfo()
else
if a._is_all_finished and a._is_receive_end then
a._is_receive_end=nil
a:showFightEndPanel()
end
end
end
S[6598]=function(a)
local b=g.databaseManager.ployReader:getAllIds()
local c={}
for d,e in ipairs(b)do
local f=g.databaseManager.ployReader:getRowById(e)
if a.page==0 or PAGE_OF_QUALITY[f.quality]==a.page then
if f.if_open==1 then
table.insert(c,e)
end
end
end
a._listViewAdapter:resetData(c)
end
S[6599]=function(a)local b=0 for c,d in pairs(a.bagGodAnimalFragmentMap)do if d.num>=d.dbItem.frag_count then if not a:checkGodAnimalByTempId(d.dbItem.composit_id)then local e=false if a:checkGodAnimalFormationByTempId(d.dbItem.composit_id)then e=true end if not e then b=b+1 end end end end if b>0 then return true else return false end end
S[6600]=function(a)
local b={}
for c,d in ipairs(a:mapToTable(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_BROCHURE)))do
if not(d.dbItem.if_exp and d.dbItem.if_exp>0)then
if d.refineryLock==false and not d:isRedOrGold()then
table.insert(b,d)
end
end
end
a:sortBrochureItemLower(b)
return b
end
S[6601]=function(a,b)
Logger.showInfo("tbpppp--%s",b)
if#b<6 then
if a.items_fore~=nil then
for c,d in pairs(a.items_fore)do
if d~=nil and tolua.isnull(d)==false then
d:removeFromParentAndCleanup(true)
d=nil
end
end
end
a.tabList:resetData({})
a:_sortPanel(b)
else
a:_setListView(b)
end
end
S[6602]=function(a,b)if b then a.attr_item_wash:setVisible(true)a.attr_item_wash:setWashId(b)a.label_explain:setVisible(false)else a.attr_item_wash:setVisible(false)a.label_explain:setVisible(true)end if b then a.button_cancel:setVisible(true)a.button_replace:setVisible(true)else a.button_cancel:setVisible(false)a.button_replace:setVisible(false)end end
S[6603]=function(a,b)
if#b<6 then
a.ListView_list:setPositionX(a.listX+(a.ListView_list:getSize().width-100*#b-5*(#b-1))/2)
a.panel:getUIByName("ListView_show"):setTouchEnabled(false)
else
a.ListView_list:setPositionX(a.listX)
a.panel:getUIByName("ListView_show"):setTouchEnabled(true)
end
end
S[6604]=function(a,b)local c=b.data.data local d=c.message.channel if d==a.channel then if b.data.delete==1 then a.chatContentLVA:removeDataAt(1)end if b.data.data then a.chatContentLVA:addData(b.data.data)if a.autoMove==true then a.chatContentLVA:scrollToPercent(100,.05,false)end end end end
S[6605]=function(a,b)
local c=b.data.data
local d=c.message.channel
if d==a.channel then
if b.data.delete==1 then
a.chatContentLVA:removeDataAt(1)
end
if b.data.data then
a.chatContentLVA:addData(b.data.data)
if a.autoMove==true then
a.chatContentLVA:scrollToPercent(100,0.5,false)
end
end
end
end
S[6606]=function(a,b)
local c=b:convertToWorldSpace(ccp(0,0))
local d=b:getSize()
local e=c.x+g.layerManager.stage_layer_posX*g.layerManager.selfAdaptation_scaleX
local f=c.y
a.rect={e,f,e+d.width,f+d.height}
a.ui=b
TeamDragManager:ins():regSlot(a)
end
S[6607]=function(a,b)local c={a.attr_item1,a.attr_item2}for d,e in ipairs(c)do e:setSelect(d==b or d==b-2)end a.select_attr_index=b a.label_desc1:setText(string.format(lang"translate_861",a.proxy.heroWashConfig.wash_max_star[b]))a:updateOneKeyIndex()a:updateUseRes()a:updateBox()end
S[6608]=function(a,b)
local c={}
c["myInfo"]=a.data["myInfo"]
c["oppoInfo"]=a.data["oppoInfo"]
c["cb"]=function()b()a:removeUI()end
c["bOppoStart"]=c["myInfo"]["fc"]<c["oppoInfo"]["fc"]
a.ui=PVPFightStartUI:new(c)
a:addChild(a.ui)
end
S[6609]=function(a,b,c)
super.setData(a,b,c)
if a._icon then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
a._icon=g.priceIconFactory:createIconByTable(b.item,a._sizeType,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a._icon)
if b.type==2 then
a:addArrow()
end
end
S[6610]=function(a,b,c)
for d=1,3 do
a._panelList[d]:setVisible(d==b and c)
end
a._panelTouch:setVisible(c)
a["_btnPull"..b]:setVisible(not c)
a["_btnPull"..b.."_1"]:setVisible(c)
if c then
local e=a:getListDataById(b)
a._listViewAdapter[b]:resetData(e)
end
end
S[6611]=function(a,b,c,d)
local e=nil
if(b.newType==1)then
e={b.newType,c,d}
g.moduleManager.open(g.panelNameConst.astrolabeHeroAdvanceOkPanel,e)
elseif(b.newType==2)then
e={b.newType,d}
g.moduleManager.open(g.panelNameConst.astrolabeOkPanel,e)
else
Logger.showFatal("newType nil")
end
end
S[6612]=function(a,b,c,d,e,f)
if(b==true)then
g.mainData.userdata:delCopper(e)
a.dress_info[d]=a.dress_info[d]+1
if(d==g.mainData.userdata.attr_dress_id)then
g.mainData.userdata:setAttrDressId(d)
end
if(f)then
f()
end
sendNotification(g.noteConst.NOTE_FASHION_STRENGTH_OK)
end
end
S[6613]=function(a,b,c,d,e,f,g,h)a.panel=b a.pw=c or 180 a.type=d or 1 a.iconW=g a.iconH=h a.icongap=e or-10 a.gap_y=f or 0 if not a.iconW then if a.type==1 then a.iconW=37 else a.iconW=24 end end end
S[6614]=function(a)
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
end
end
S[6615]=function(a)
if a.proxy.itemChoose.currentSelected==nil then
a:close()
else
local b={}
b.id=a.proxy.itemChoose.id
if g.mainData.legionCrossServerData:getGuildIconId()==b.id or a.proxy.itemChoose.id==nil then
a:close()
return
end
a.proxy:sendChangeGuildIcon(a.proxy.itemChoose.id)
a:close()
end
end
S[6616]=function(a)
local b=ImageView:create()
b:loadTexture(string.format("res/gameImage/icon/%s.png",a.after_item.dbItem.large_pic or"yanwu/yanwu_gongji"))
b:setAnchorPoint(ccp(0.5,0.5))
b:setScale(0.8)
b:setPosition(ccp(a.panel_hero:getContentSize().width/2,a.panel_hero:getContentSize().height/2))
a.panel_hero:addChild(b)
end
S[6617]=function(a)
local b=ImageView:create()
b:loadTexture(string.format("res/gameImage/icon/%s.png",a.item.dbItem.large_pic or"yanwu/yanwu_gongji"))
b:setAnchorPoint(ccp(0.5,0.5))
b:setScale(0.8)
b:setPosition(ccp(a.panel_hero:getContentSize().width/2,a.panel_hero:getContentSize().height/2))
a.panel_hero:addChild(b)
end
S[6618]=function(a)
local b={a.Button_chat,a.Button_mail,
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
S[6619]=function(a)local b={}b.Panel_beforeClick=function()a:addHandler()end b.Panel_afterClick=function()a:selectHandler()end b.Button_add=function()a:addHandler()end b.Button_select=function()a:selectHandler()end b.Button_replace=function()a:swapHandler()end b.Button_scan=function()a:scanHandler()end return b end
S[6620]=function(a)
local b={}
local c=a:getAllPhases()
for d=1,a:getTotalSession()do
local e={}
for f,g in ipairs(c)do
if d==g[4]then
table.insert(e,g[3],{g[1],g[2]})
end
end
table.insert(b,d,e)
end
return b
end
S[6621]=function(a)
local b={}
local c=g.databaseManager.astrolabePageReader:getAllIds()
local d=0
local e=1
for f,h in ipairs(c)do
b[#b+1]=h
local i=a:getFirstCanLightId(h)
if i==-1 then
d=d+1
if d>=5 then
break
end
elseif i~=nil then
e=f
end
end
return b,e
end
S[6622]=function(a,b)
a._attrPanel=Layout:create()
a._attrPanel:setSize(CCSize(230,100))
for c,d in ipairs(b)do
local e=a:createLabel(d[1],d[2])
e:setPosition(ccp(10,0-30*c))
a._attrPanel:addChild(e)
end
a.panel_attr:addChild(a._attrPanel)
end
S[6623]=function(a,b)
a.id=b
a.record=g.databaseManager.heroUnionReader:getRowById(b)
a.label_name:setText(a.record["name"])
a:addHero()
a:updateUnion()
a:initAddAttrs()
local c=a.record["des"]or""
c=string.gsub(c,"%[name%]",a.record["des_name"])
a.label_des:setText(c)
end
S[6624]=function(a,b)if(not b)or(#b<=0)then return end for c,d in ipairs(b)do if type(d)=="table"then local e=d[1]local f=d[2]if not a.collection_single_attr_map[e]then a.collection_single_attr_map[e]=f else a.collection_single_attr_map[e]=a.collection_single_attr_map[e]+f end end end end
S[6625]=function(a,b)
local c=b.data
a.smView:setVisible(c)
a.btnsItem:setVisible(c)
a.priceItem:setVisible(c)
a.chatItem:setVisible(c)
a.Panel_top:setVisible(c)
a.Panel_left_adapter:setVisible(c)
a.Panel_right_adapter:setVisible(c)
a.Button_shouhui:setVisible(c)
if not c then
a.smView:refreshEffect(true)
end
end
S[6626]=function(a,b)
local c=nil
local d=g.mainData.heroFormationData:getArms(b)
local e=g.mainData.bagData:getEquipsByType(b)
if(b==7)then
local f={}
for h,i in ipairs(e)do
if(i["dbItem"]["if_not_equip"]~=1)then
table.insert(f,i)
end
end
e=f
end
return e,d
end
S[6627]=function(a,b,c)local d=g.mainData.userdata.currentConfig.colorgold_reset g.spendManager:spendByInfo(g.priceTypeConst.COPPER,d)b.colorGoldRoute=0 b.colorGoldGifts={}b._colorGoldGiftPointUsed=0 b:updateColorGoldGiftMap()b:_calculateAttr()b:_setCalculateFlag()g.mainData.heroFormationData:calculateArmAttrGiftAddAll()sendNotification(g.noteConst.COLOR_GOLD_GIFT_CHANGE)if c then c()end end
S[6628]=function(a,b,c)
local d=g.mainData.userdata.currentConfig.colorgold_reset
g.spendManager:spendByInfo(g.priceTypeConst.GOLD,d)
b.colorGoldRoute=0
b.colorGoldGifts={}
b._colorGoldGiftPointUsed=0
b:updateColorGoldGiftMap()
b:_calculateAttr()
b:_setCalculateFlag()
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
sendNotification(g.noteConst.COLOR_GOLD_GIFT_CHANGE)
if c then
c()
end
end
S[6629]=function(a,b,c)
local d=g.mainData.userdata.currentConfig.gildGold_reset
g.spendManager:spendByInfo(g.priceTypeConst.GOLD,d)
b.gildGoldRoute=0
b.gildGoldGifts={}
b._gildGoldGiftPointUsed=0
b:updateGildGoldGiftMap()
b:_calculateAttr()
b:_setCalculateFlag()
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
sendNotification(g.noteConst.GILD_GOLD_GIFT_CHANGE)
if c then
c()
end
end
S[6630]=function(a,b,c)
local d=g.mainData.userdata.currentConfig.ironGold_reset
g.spendManager:spendByInfo(g.priceTypeConst.GOLD,d)
b.ironGoldRoute=0
b.ironGoldGifts={}
b._ironGoldGiftPointUsed=0
b:updateIronGoldGiftMap()
b:_calculateAttr()
b:_setCalculateFlag()
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
sendNotification(g.noteConst.GILD_GOLD_GIFT_CHANGE)
if c then
c()
end
end
S[6631]=function(a,b,c)
local d=g.mainData.userdata.currentConfig.trayGold_reset
g.spendManager:spendByInfo(g.priceTypeConst.GOLD,d)
b.trayGoldRoute=0
b.trayGoldGifts={}
b._trayGoldGiftPointUsed=0
b:updateTrayGoldGiftMap()
b:_calculateAttr()
b:_setCalculateFlag()
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
sendNotification(g.noteConst.TRAY_GOLD_GIFT_CHANGE)
if c then
c()
end
end
S[6632]=function(a,b,c)
local d={}
local e={}
for f,h in pairs(g.mainData.bagData.bagYanWuMap)do
table.insert(d,h)
end
local i=g.mainData.heroFormationData:getAllYanWu()
for j,k in pairs(i)do
if(k["formationPos"]~=b)then
table.insert(e,k)
end
end
return d,e
end
S[6633]=function(a,b,c,d,e)
if b=="ok"then
local f=g.databaseManager.copyReader:getCopyInfoById(d)
local h=f.boxReward
g.rewardManager:addRewardsByFixTb(h,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,h)
local i=a:getChapterInfoById(c)
if i then
i:setStronghBoxIsGot(d,1)
end
if e then
e()
end
end
end
S[6634]=function(a)
AudioEngine.playEffectByID(2)
a:showProgress()
if a.data.isMine then
local b=a._dataClass:getCartConfigDataById(a.data.cart_tid)
a._proxy:getCartDataRequest(a.data.id,b.cartType,nil,true)
else
local c=a._dataClass:getCartConfigDataById(a.data.cart_tid)
a._proxy:getCartDataRequest(a.data.id,c.cartType)
end
end
S[6635]=function(a)a._lb_level:setText" "a._lb_next_level:setText" "a._progress_bar:setPercent(0)a._lb_exp:setText" "if not a._marterial_items then a._marterial_items={}end if not a._marterial_nums then a._marterial_nums={}end a._all_cost_material_ids={}a._used_num=0 a._cur_material_id=nil a._add_level=nil if a._progress_adapter then a._progress_adapter:removeTimer()end end
S[6636]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,nil,121,5,2,472,0)
a._listViewAdapter:regCellCreater(a.cellCreater1,a)
a._listViewAdapterReward=ListViewWithBaseCellAdapter:new()
a._listViewAdapterReward:regUI(a.listview_reward,nil,121,5,2,472,0)
a._listViewAdapterReward:regCellCreater(a.cellCreater2,a)
end
S[6637]=function(a)
a.item=a.queue.currentItem["value"]
a:setItem()
if(a.currentAdapterPage==PAGE_STRENGTH or a.currentAdapterPage==PAGE_ADVANCE)and(not a.item.isActivate)then
a:showUIAdapter(PAGE_INFO)
a:addResourceUI(PAGE_INFO)
a.tabButtons:setDefaultSelect(a.btnList[1])
else
if(a.uiAdapter)then
a.uiAdapter:update(a.item)
end
end
end
S[6638]=function(a)a.label_name:setText(a.item.dbItem.name)local b=ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem.quality))a.label_name:setColor(b)local c=a.item.pos local d if c and c>0 then d=string.format(lang"hero_spirit_13",c..lang"translate_2605")else d=" "end a.lb_equipDes:setText(d)end
S[6639]=function(a)
for b=1,3 do
local c=HeroColorGoldJieItem:new()
a["panel_rank"..b]:addChild(c,0)
local d=a["panel_rank"..b]:getSize()
c:setAnchorPoint(ccp(0.5,0.5))
c:setPosition(ccp(d.width/2,d.height/2))
c:setScale(0.8)
a["item_jie"..b]=c
end
end
S[6640]=function(a)
for b=1,3 do
local c=HeroTrayGoldJieItem:new()
a["panel_rank"..b]:addChild(c,0)
local d=a["panel_rank"..b]:getSize()
c:setAnchorPoint(ccp(0.5,0.5))
c:setPosition(ccp(d.width/2,d.height/2))
c:setScale(0.8)
a["item_jie"..b]=c
end
end
S[6641]=function(a)
if a.btnType==1 then
elseif a.btnType==2 then
if a.type==2 then
g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a.rewards,sureCb=function(b)
a:onChooseCall({data=b})
end})
else
a:getReward()
end
elseif a.btnType==3 then
g.linkTargetManager:link(g.linkTargetTypeConst.TARGET_TYPE_RECHARGE)
end
end
S[6642]=function(a)
if a.info["spine_id"]then
a.icon:dispose()
a.icon=nil
end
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
S[6643]=function(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_levelUp"]=function()a:onOpenFormationBookLevelUp()end
b["Button_formationMaster"]=function()a:onOpenFormationMasterPanel()end
b["Button_equip"]=function()a:onButtonEquip()end
b["Button_help"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,34)end
return b
end
S[6644]=function(a,b)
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
return a.templateId<b.templateId
end
)
end
S[6645]=function(a,b)table.sort(b,function(a,b)if a.dbItem.quality~=b.dbItem.quality then return a.dbItem.quality>b.dbItem.quality end if a.num~=b.num then return a.num>b.num end if a.dbItem.id~=b.dbItem.id then return a.dbItem.id>b.dbItem.id end end)end
S[6646]=function(a,b)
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
return a.templateId>b.templateId
end
)
end
S[6647]=function(a,b)
table.sort(b,function(a,b)
if a.record.init_quality~=b.record.init_quality then
return a.record.init_quality<b.record.init_quality
end
if a.evolve_level~=b.evolve_level then
return a.evolve_level<b.evolve_level
end
if a.level~=b.level then
return a.level<b.level
end
return a.htid<b.htid
end
)
end
S[6648]=function(a,b)
if b then
local c=a:getRowById(b)
if c then
local d={}
local e=c["count_drop"]
for f,g in pairs(e)do
if g and"table"==type(g)and g[1]then
table.insert(d,tonumber(g[1]))
else
table.insert(d,tonumber(f))
end
end
return d
end
end
end
S[6649]=function(a,b)
if(a.armature_name)then
a.armature_name:removeFromParentAndCleanup(true)
a.armature_name=nil
end
local c=b["name_art_effect"]
if(c)then
g.assetManager:loadRes("common/"..c)
a.armature_name=UIEffectUtil:playArmature(c,nil,ccp(531,220),0,a.panel:getUIByName("Image_bg"))
a.armature_name:setScale(b.title_scale)
end
end
S[6650]=function(a,b)
local c=a._dataClass._curTempNewCartType
local d=a._dataClass._tempNewCartInfo[c]
local e={}
if b==0 then
e={d.leader}
else
e=d.passenger[b]
end
a.data=e
a._carriageIndex=b
if#a.data>0 then
a._proxy:funcTip("车厢 "..a._carriageIndex,e)
end
a:refreshUI()
end
S[6651]=function(a,b)
local c=g.databaseManager.astrolabePageReader:getAstrolabeDto(b)
local d=#c.astrolabeIds
local e=-1
local f=nil
for h=1,d do
f=c.astrolabeIds[h]
if not a:checkIsLightenById(f)then
if a:checkCanLightById(f)then
return f
else
if e~=-1 then
return f
else
return e
end
end
end
e=f
end
return nil
end
S[6652]=function(a,b)
local c=g.mainData.userdata.currentConfig["jewel_gold_number"]
local d=nil
if c[1]==b then
d=a.arm["dbItem"]["gold_union"]
end
local e={b,a.arm.giftMap_gold[b]}
g.moduleManager.open(g.panelNameConst.armGoldAttrPanel,{rank=b,arm=a.arm,gold_gift=e,gold_union=d})
end
S[6653]=function(a,b,c)super.ctor(a,b,c)a._resourcesUI=nil c=c or{}a.adapterInsMap={}a.page=1 a.item=c.item a.type=c.type or TYPE_DEFAULT a.is_other_view=c.is_other_view or false a.proxy=GreatSealProxy:ins()a.proxy:checkDataAvialable(function()a:dataReady()end)end
S[6654]=function(a,b,c)
super.setData(a,b,c)
local d=string.format(".s%s",b.ServerId%10000)
a.Label_name:setText(string.format("%s%s",b.RoleName,d))
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.Quality)))
a.Label_jisha_num:setText(b.PvPKillNum or 0)
a:setHeadImage(b)
end
S[6655]=function(a,b,c)if c==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)if a._isSelect==false then a._isSelect=true a.img_select:setVisible(true)a.proxy:pushCommonItemInMap(a._info)else a._isSelect=false a.img_select:setVisible(false)a.proxy:popCommonItemFromMap(a._info)end if a.onCellNumChangeCallback then a.onCellNumChangeCallback()end end end
S[6656]=function(a,b,c)
local d={}
local e=1
for f,h in ipairs(b)do
if h.require_function_node_id~=nil then
if g.mainData.openSwitchData:isAlreadyOpen(h.require_function_node_id)then
table.insert(d,h)
else
if e<=c then
table.insert(d,h)
e=e+1
end
end
else
table.insert(d,h)
end
end
return d
end
S[6657]=function(a,b,c,d,e,f)
a.lastLightenId=c.id
if c.costStarNum and c.costStarNum>0 then g.spendManager:spendByInfo(g.priceTypeConst.DESTINY_STAR,c.costStarNum)end
if#c.rewards>0 then
g.rewardManager:addRewardsByFixTb(c.rewards,false)
end
g.mainData.astrolabeData:lightNode(c.id)
a:_doCallBack(d,e)
end
S[6658]=function(a)
if a.effectSpriteDown then
a.effectSpriteDown:setVisible(false)
end
if a.effectSpriteUp then
a.effectSpriteUp:setVisible(false)
end
if a.spine_other then
a.spine_other:setVisible(false)
end
if a.info["spine_id"]then
a.icon:setGray(1)
local b=a.icon:getSprite()
b:pause()
else
g.util:shader(a.icon,1)
end
end
S[6659]=function(a)
local b=HeadIcon:new()
local c={
utid=a.extra.utid,
size=100,
quality=a.extra.quality or a.heroInfo.init_quality,
fashionId=a.extra.dress_id,
frameId=a.extra.avatar_id,
title_id=a.extra.title_id
}
b:setData(c)
b:setAnchorPoint(CCPoint(.5,.5))
a.Image_icon:addChild(b)
end
S[6660]=function(a)
local b=a._data.id
local c={}
if a._type==1 then
c=a.proxy.selectedHerosMap
elseif a._type==2 then
c=a.proxy.selectedItemsMap
end
if c[b]~=nil then
a._isSelect=true
else
a._isSelect=false
end
if a._isSelect==false then
a.img_select:setVisible(false)
else
a.img_select:setVisible(true)
end
end
S[6661]=function(a)
local b=a:updateData()
local c={}
for d,e in ipairs(b)do
local f=e.dbItem.frag_count
local h=e.num
if(h>=f)then
table.insert(c,e.dbItem.id)
end
end
if(#c>0)then
a.proxy:quickCompose(c)
else
g.alertSuspend:showAlert(lang("translate_1643"))
end
end
S[6662]=function(a)
local b=a:updateData()
local c={}
for d,e in ipairs(b)do
local f=e.dbItem.frag_count
local h=e.num
if(h>=f)then
table.insert(c,e.dbItem.id)
end
end
if(#c>0)then
a.proxy:quickComposeArm(c)
else
g.alertSuspend:showAlert(lang("translate_1610"))
end
end
S[6663]=function(a)
local b={}
b["Button_arrangement"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_mail"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_chat"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_delete"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_blacklist"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_pk"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_collection"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[6664]=function(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_thumbsupreceive"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_shuoming"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_moreup"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_moredown"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_receive2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_pageRight"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_pageLeft"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
S[6665]=function(a,b)
a.label_cost:setText(b)
if(b==0)then
a.label_waste:setPosition(ccp(a.label_waste_x+50,a.label_waste_y))
a.label_cost:setVisible(false)
a.image_silver:setVisible(false)
else
a.label_waste:setPosition(ccp(a.label_waste_x,a.label_waste_y))
a.label_cost:setVisible(true)
a.image_silver:setVisible(true)
end
end
S[6666]=function(a,b)
for c,d in ipairs(b)do
if type(d)=="table"then
local e=g.itemFactory:creatItem(d)
e:setProtectionPos(c)
a["protection_godanimal"][c]=e
a["protection"][c]=0
a["protection_unionMap"][e:getPrototypeTid()]=true
elseif type(d)=="number"then
a["protection"][c]=d
end
end
end
S[6667]=function(a,b)
if a.resIcon==nil then
a.resIcon=g.priceIconFactory:createIconById(b,0,1,g.priceTypeConst.TYPE_5,false)
a.resIcon:setPosition(ccp(a.img_icon:getPositionX(),a.img_icon:getPositionY()))
a:addChild(a.resIcon)
else
a.resIcon:removeFromParentAndCleanup(true)
a.resIcon=nil
a:addResIcon(b)
end
end
S[6668]=function(a,b)
local c=g.databaseManager.priceIconReader:getRowById(b)
a.lb_name:setText(c.name)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(c.quality)))
a._listViewAdapter:resetData(a:checkStronghLink(c))
local d,e=g.spendManager:checkIsEnoughByInfo(b,0)
a.lb_have:setText(e)
a:addResIcon(b)
end
S[6669]=function(a,b)
local c=(b-1)%3+1
local d=(b-c)/3+1
local e=ccp(a["icon"..d..c]:getPosition())
local f=a.brochure.dbItem
local h=f["purpleGold_gift"..d][c][2]
g.moduleManager.open(g.panelNameConst.petPurpleGoldGiftDesPanel,{e,h,c})
end
S[6670]=function(a,b)
local c={}
local d=a.getItemsFunMap[a._shopType]
if(d)then
c=d(b)
end
local e={}
for f,g in ipairs(c)do
table.insert(e,g)
end
a._listViewAdapter:resetData(a._proxy:getCommonData(e))
a.img_bg:setVisible(a:isItemsCostGold(e))
a:updateListViewPrice()
end
S[6671]=function(a,b,c)
a.network:sendMsg(
g.netConst.CS_CC_CHALLENGE,
function(d,e)
if d.err==0 then
if c then
c()
end
if a.isAutoBattle and b==0 then
a:setAutoCombat(true)
else
a:setAutoCombat(false)
end
else
if a.isAutoBattle then
a:setAutoCombat(false)
end
a:dealRespErrCode(d.err)
end
end,
{b}
)
end
S[6672]=function(a,b,c)
super.ctor(a)
a._proxy=LegionCrossFreightProxy:ins()
a._dataClass=g.mainData.legionCrossFreightData
a.data={}
a._listViewRewardTab={}
a._listViewPassenger=nil
a._leaderHeadIcon=nil
a._isLeader=false
a._carriageIndex=0
a._listViewLeaderHeadIcon=nil
a._listViewLeaderReward=nil
a._listViewPassengerHeadIconTab={}
a._listViewPassengerRewardTab={}
a:dataReady()
end
S[6673]=function(a,b,c)
super.ctor(a,b,c)
a._proxy=GodAnimalProxy:ins()
a:regNote()
a:loadRes()
a.arm=c[1]
a.callback=c[2]or a.callback
a:initLayout()
a._effect_util=ArmSucessEffectUtil:new()
a._effect_util:regPanel(a._panel)
a:hideUI()
a:panelReady()
end
S[6674]=function(a,b,c)
local d=g.resPathConst.PublicSource.."icon/public_icon_redPoint.png"
local e=ImageView:create()
e:setAnchorPoint(ccp(0.5,0.5));
e:loadTexture(d)
a._redPointTable[c]=e
b:addChild(e)
local f=b:getSize()
e:setPosition(ccp(f.width/2,f.height/2))
e:setVisible(false)
end
S[6675]=function(a,b,c,d)
g.mainData.formationData:parseData(b)
a.listTemp={}
for e,f in pairs(g.mainData.formationData.list)do
a.listTemp[e]=f
end
a.mapTemp={}
for h,i in pairs(g.mainData.formationData.map)do
a.mapTemp[h]=i
end
if(d)then
d()
end
end
S[6676]=function(a)a.item=a.queue.currentItem.value a:setItem()if(a.currentAdapterPage==PAGE_STRENGTH or a.currentAdapterPage==PAGE_ADVANCE)and(not a.item.isActivate)then a:showUIAdapter(PAGE_INFO)a:addResourceUI(PAGE_INFO)a.tabButtons:setDefaultSelect(a.btnList[1])else if a.uiAdapter then a.uiAdapter:update(a.item)end end a:setTabBtnListVisible()end
S[6677]=function(a)
a.panel=g.baseJsonUI:new("UI_Decompose_Item")
a.img_icon=a.panel:getUIByName("Image_bg")
a.bt_close=a.panel:getUIByName("Button_close")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:addItemIcon(a._data)
end
S[6678]=function(a)
g.assetManager:loadRes("common/zhuangbeiQH_1")
g.assetManager:loadRes("common/baowujinglian_1")
g.assetManager:loadRes("common/baowujinglian_ui_1")
g.assetManager:loadRes("common/zhuangbeijinglian_1")
g.assetManager:loadRes("common/zhuangbeijinglian_2")
g.assetManager:loadRes("common/zhuangbeijinglian_3")
g.assetManager:loadRes("common/wujiangshengji_bao")
g.assetManager:loadRes("common/wujiangshengji_shengji_down")
g.assetManager:loadRes("common/wujiangshengji_shengji_up")
g.assetManager:loadRes("common/zhuangbeixilianTX_tihuan")
g.assetManager:loadRes("common/zhuangbeixilianTX")
end
S[6679]=function(a)
g.assetManager:removeRes("common/zhuangbeiQH_1")
g.assetManager:removeRes("common/baowujinglian_1")
g.assetManager:removeRes("common/baowujinglian_ui_1")
g.assetManager:removeRes("common/zhuangbeijinglian_1")
g.assetManager:removeRes("common/zhuangbeijinglian_2")
g.assetManager:removeRes("common/zhuangbeijinglian_3")
g.assetManager:removeRes("common/wujiangshengji_bao")
g.assetManager:removeRes("common/wujiangshengji_shengji_down")
g.assetManager:removeRes("common/wujiangshengji_shengji_up")
g.assetManager:removeRes("common/zhuangbeixilianTX_tihuan")
g.assetManager:removeRes("common/zhuangbeixilianTX")
end
S[6680]=function(a)
local b=g.mainData.hunshiTechData:getAllTechDto()
for c,d in pairs(b)do
local e=g.mainData.hunshiTechData:unLockUpgradeArr(d)
for f,h in ipairs(e)do
if h==1 then
a["Image_light"..d.id.."_"..f]:setVisible(true)
else
a["Image_light"..d.id.."_"..f]:setVisible(false)
end
end
end
end
S[6681]=function(a)local b={}b.Button_exit=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_left=g.soundConst.SOUND_CHANGE_PAGE_BTN b.Button_right=g.soundConst.SOUND_CHANGE_PAGE_BTN b.Button_awake=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_chongsheng=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_list=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_equip=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_fragment=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_explain=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
S[6682]=function(a,b)
a.numLab:setText(b)
a.tmpData.addNum=b
a.tmpData.cost=DotaProxy:getCurrentBuyPrice(b)
a.costLab:setText(a.tmpData.cost)
if a.tmpData.cost>g.mainData.userdata.gold then
a.costLab:setColor(ccc3(0xfe,0x1a,0x0e))
else
a.costLab:setColor(ccc3(0xff,0xff,0xff))
end
end
S[6683]=function(a,b)
a.numLab:setText(b)
a.tmpData.addNum=b
a.tmpData.cost=DotaProxy:getPurgatoryCurrentBuyPrice(b)
a.costLab:setText(a.tmpData.cost)
if a.tmpData.cost>g.mainData.userdata.gold then
a.costLab:setColor(ccc3(0xfe,0x1a,0x0e))
else
a.costLab:setColor(ccc3(0xff,0xff,0xff))
end
end
S[6684]=function(a,b)
a:_removeCityHead()
a.head=ImageView:create()
a.head:ignoreContentAdaptWithSize(false)
a.head:setAnchorPoint(CCPoint(0.5,0.5))
a.head:setSize(CCSizeMake(80,80))
local c=string.format("%sclanContend/%s.png",g.resPathConst.UiSource,b["cityHead"])
a.head:loadTexture(c)
a.Image_icon_right:addChild(a.head)
end
S[6685]=function(a,b)
if b==nil then
g.alertSuspend:showAlert(lang("translate_3923"))
return false
end
if type(b)=="string"then
a:dataTip("当前错误码",{b})
if b=="close"then
g.alertSuspend:showAlert(lang("translate_3373"))
elseif ret=="not in guild"then
g.alertSuspend:showAlert(lang("translate_3924"))
else
g.alertSuspend:showAlert("err "..b)
end
return false
end
return true
end
S[6686]=function(a,b)
if not b and not a.isok then return end
local c=false
for d,e in ipairs(a.ployItemMap)do
local f=PloyProxy:ins():isPloyCanProgressUp(d)
local h=PloyProxy:ins():isPloyCanCompose(d)
if f or h then
c=true
break
end
end
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.NOTE_PLOY_UPGRADE_STATE,isShow=c})
end
S[6687]=function(a,b)
if(b==nil)then
b={}
for c=1,6 do
b[c]={{},{},{},{},{},{}}
end
end
b=toarray(b)
for d,e in ipairs(b)do
local f=BrochureInfo:new()
f:init(e,d)
a["brochure"][d]=f
end
end
S[6688]=function(a,b)
if(b==nil)then
b={}
for c=1,6 do
b[c]={{},{},{},{},{},{}}
end
end
b=toarray(b)
for d=1,6 do
local e=SoulJadeInfo:new()
a["soulJade"][d]=e
e:init(b[d],d)
end
end
S[6689]=function(a,b)
if(b==nil)then
b={}
for c=1,6 do
b[c]={{},{},{},{},{},{}}
end
end
b=toarray(b)
for d=1,6 do
local e=SoulStoneInfo:new()
a["soulStone"][d]=e
e:init(b[d],d)
end
end
S[6690]=function(a,b)
if(not a.panel:getParent():isVisible()or not a.panel:isVisible()or not a.Panel_effect:isVisible())or b then
if a.all_effect_cb then
a.all_effect_cb()
end
if a.convergeEffect then
a.convergeEffect:removeFromParentAndCleanup(true)
a.convergeEffect=nil
end
if a.warnEffect then
a.warnEffect:removeFromParentAndCleanup(true)
a.warnEffect=nil
end
end
end
S[6691]=function(a,b)
if"not_In_Guild"==b then
g.mainData.legionCrossServerData:quitLegion()
else
g.mainData.legionCrossServerMemberData:resetData()
g.mainData.legionCrossServerMemberData:updateMemberList(b.data)
g.mainData.legionCrossServerMemberData:setAllMemberNum(b.count)
a._apply_Offset=0
a._all_apply_num=nil
a._all_member_num=tonumber(b.count)
a._member_offSet=tonumber(b.offset)+PGGE_REQUEST_NUM
a._cur_server_member_num=0
end
end
S[6692]=function(a,b)local c=a.adapterInsMap[b]if c==nil then local d=adapterMap[b]c=d:new()a.adapterInsMap[b]=c a.panel:addChild(c.panel)c.is_other_view=a.is_other_view c:setItem(a.item)c.SoulStoneMainPanel=a else c:update(a.item)end c.panel:setVisible(true)return c end
S[6693]=function(a,b)
local c=g.databaseManager.currentConfigReader:getCopyJumpLevelGuide()
local d=g.mainData.userdata.level
if d>=c[1]and d<=c[2]then
g.moduleManager.open(g.panelNameConst.copyPanel)
return
end
if b then
g.moduleManager.open(g.panelNameConst.copySelectPanel,{copyKind=b})
else
g.moduleManager.open(g.panelNameConst.copySelectPanel)
end
end
S[6694]=function(a,b,c)
super.ctor(a,b)
a.proxy=FriendProxy:ins()
a.friendData=c
a.isFriend=g.mainData.friendData:checkFriendByUid(a.friendData.uid)
a.isFriendOpen=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_16)
a._panelType=a.friendData.panelType
a.proxy:checkDataAvialable(function(...)a:initlayout()end)
end
S[6695]=function(a,b,c)
super.ctor(a,b,c)
a.formationPos=c["formationPos"]
a.pos=c["pos"]
a.bagItems=c["bagItems"]
a.heroItems=c["heroItems"]
a.cellClass=SoulStoneSelectItem
a.cellHeight=160
a.heroInfo=g.mainData.heroFormationData:getHeroInfo(a.formationPos)
a:regNote()
a:initLayout()
a:setOutSideClose(true)
end
S[6696]=function(a,b,c)
if not a:checkTime()then
return
end
local d=b.sData["activity_reward"..c]
if g.mainData.bagData:bagIsFullByBagReward(d)then
g.alertSuspend:showAlert(lang("translate_1569"))
else
g.network:sendMsg(g.netConst.CS_ACTIVITY_TKCEREMONY_FETCH_REWARD,function(d,e)a:onFetchReward(d,b,c)end,{b.id,c})
end
end
S[6697]=function(a,b,c)
local d=g.mainData.userdata
d.gold=d.gold-c[1][3]
a.unlockLevel=a.unlockLevel+1
g.alertSuspend:showAlert(lang("zyl_4"))
AudioEngine.playEffectByID(g.soundConst.SOUND_BUY_SUCCESS)
AudioEngine.playEffectByID(g.soundConst.SOUND_SEVENSTAR_GODARM1)
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.FORMATION_HERO_HEROENCOURAGE_UNLOCK)
sendNotification(g.noteConst.FORMATION_HERO_HEROENCOURAGE_QUICK_LVUP)
end
S[6698]=function(a,b,c)
local function d(b,d)
if d==TOUCH_EVENT_ENDED then
if c==1 then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="hero",data=a.heroInfo["record"]["prototype"]})
else
g.moduleManager.open(g.panelNameConst.heroConditionUnionPanel,a.record["id"])
end
return
end
end
b:setTouchEnabled(true)
b:addTouchEventListener(d)
end
S[6699]=function(a)a._heroIsChange=true if a._stopHeroNoter==false then local b=a.tabButtons.currentBtn:getTag()if b==BagConsts.BUTTONSOULFRAGMENT then a._listViewAdapter2:resetData(a:updateData())a._listViewAdapter:resetData(a.proxy:getItemTbByBagType"heros")else a._listViewAdapter:resetData(a:updateData())a._listViewAdapter2:resetData(a.proxy:getItemTbByBagType"soul")end end a:updateGridStatus()end
S[6700]=function(a)a.attr_item1=HeroWashNowAttrItem:new()a.attr_item2=HeroWashNowAttrItem:new()a.panel_attr1:addChild(a.attr_item1)a.panel_attr2:addChild(a.attr_item2)a.attr_item1 .callback=function()a:onSelectAttrItem(1)end a.attr_item2 .callback=function()a:onSelectAttrItem(2)end a.attr_item_wash=HeroWashAttrItem:new()a.panel_attr3:addChild(a.attr_item_wash)end
S[6701]=function(a)
a.panel=g.baseJsonUI:new("UI_playerTitle_filtrate")
a:addWidget(a.panel)
g.util.addLabelStroke(a.panel:getUIByName("Label_title"),ccc3(0x4f,0x20,0x00))
a.panel:getUIByName("Button_select"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a:initComp()
a:regNote()
a:setDataToUI()
a:setOutSideClose(true)
end
S[6702]=function(a)
a:updateItemNum()
local b={a.item[1],a.item[2],a.item_num}
if a._icon==nil then
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_4,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.panel:addChild(a._icon)
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
end
S[6703]=function(a)
if not g.mainData.legionCrossServerData:getGuildID()then
g.alertSuspend:showAlert(lang("legion_have_quit_legion"))
return
end
if a:checkIsBattleTime()then
g.alertSuspend:showAlert(lang("legion_cannot_add_while_battle"))
return
end
local b=g.mainData.legionCrossServerData:getGuildMemberType()
local c=g.databaseManager.clanCrossServerPrivilegeReader:canAddmember(b)
if c then
return true
else
g.alertSuspend:showAlert(lang("legion_agree_apply_tips"))
return
end
end
S[6704]=function(a)
local b,c=a.friendData["server_id"],a.friendData["pid"]
g.network:sendMsg(g.netConst.CS_GET_OTHER_SERVER_FORMATION,function(a,b)
local c=HeroFormationInfo:new()
c:init(a)
FormationProxy:ins().heroFormationInfo=c
g.moduleManager.open(g.sceneNameConst.formationSceneOther,{["ban_touch_all"]=true},true)
end,{b,c})
end
S[6705]=function(a)local b=a:_moduleRequestMethodName()local c=a:_isModuleRequestRepeat()if b==""or b==nil then a:_onModuleDataAvailable()elseif c or(a._moduleRequestTime==0)then g.network:sendMsg(b,function(b,c)a:_onModuleDataAvailable(b,c)end,a:_moduleRequestArgs(),true)a._moduleRequestTime=a._moduleRequestTime+1 else a:_onModuleDataAvailable()end end
S[6706]=function(a)
local b=a:getRefineryBrochure()
local c={}
local d=g.itemQualityConst.ITEN_QUALITY_PURPLE
if g.mainData.userdata.level>=g.mainData.userdata.currentConfig["Brochure_Autorefinery_levellmit"]then
d=g.itemQualityConst.ITEN_QUALITY_ORANGE
end
for e,f in ipairs(b)do
if f.dbItem.quality<=d and(not f:isReinforced())then
table.insert(c,f)
end
end
return c
end
S[6707]=function(a)local b=g.databaseManager.copyReader:getCopyInfoById(a._cellData.data.strongh_id)if b.copyDialogStr then if a._copyDialog==nil then a._copyDialog=DotaDialog:new()a._copyDialog:setDialogStr(b.copyDialogStr,true)a:addChild(a._copyDialog)a._copyDialog:setPosition(ccp(-270,150))a._copyDialog:setFlip()end else a:_clearCopyDialog()end end
S[6708]=function(a,b)
a.ReviveReduction=b.ReviveReduction
a.Points=b.Points
a.DeadNum=b.DeadNum
a.LastDeadTime=b.LastDeadTime
a.FreeReviveNum=b.FreeReviveNum
a.BaseUserWarInfo=a.BaseUserWarInfo or BaseUserWarInfoDto:new(b.UserWarInfo)
a.BaseUserInfo=a.BaseUserInfo or BaseUserInfoDto:new(b.UserInfo)
a.BaseUserWarInfo:updateData(b.UserWarInfo)
a.BaseUserInfo:updateData(b.UserInfo)
end
S[6709]=function(a,b)if a.currentItem.itemData.dbItem.level then if g.mainData.userdata.level<a.currentItem.itemData.dbItem.level then g.alertSuspend:showAlert(string.format(lang"shop_buy_item_use_tip",a.currentItem.itemData.dbItem.level))return end end local c=function()a:close()end a.proxy:shopUse(a.currentItem.itemData.templateId,b,c)end
S[6710]=function(a,b)local c=b.fragment_id[1][1]local d=b.fragment_id[1][2]local e=g.mainData.bagData:getNumByTempId(c)local f=e/d if f>1 then a.bar:setPercent(100)else a.bar:setPercent(f*100)end a.lb_exp:setText(string.format("%s/%s",e,d))return f end
S[6711]=function(a,b)
local c=g.databaseManager.heroReader:getRowById(b)
a.lb_name:setText(c.name)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(c.init_quality)))
a._listViewAdapter:resetData(a:checkStronghLink(c))
local d=g.mainData.herosData:getHtidNum(b)+a._fixNum
a.lb_have:setText(d)
a:addHeroIcon(b)
end
S[6712]=function(a,b)
local c=g.databaseManager.herogiftReader:getRowById(b)
if(c and c["add_all_attri_type"]and c["add_all_attri"])then
local d={}
for e,f in ipairs(c["add_all_attri"])do
d[f[1]]=f[2]
end
local h={["type"]=c["add_all_attri_type"],["attrs"]=d}
table.insert(a.attrList_giftAddAll,h)
end
end
S[6713]=function(a,b,c)
a:dataTip("我相关的镖车结束押镖，类型："..c)
if c==CART_PERSONAL then
a._myCart={}
elseif c==CART_LEGION then
a._legionCart={}
elseif c==CART_SPECIAL then
a._specialCart={}
elseif c==CART_TREASURE then
a._treasureCart={}
end
a._tempFreightReward={}
if a._isInScene then
sendNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_SUCCESS,b.reward)
else
a._tempFreightReward=b.reward
end
end
S[6714]=function(a,b,c)super.ctor(a,b,c)a.baoWuMatrialMap={}a._arm=c.arm a.cb=c.cb a.proxy=ArmProxy:ins()a:calOnceExpLimit()a:initMateril()a:initLayout()a:setOutSideClose(true)if(a.itemMax1 or 0)+(a.itemMax2 or 0)>0 then a:onButtonChgMax()end end
S[6715]=function(a,b,c,d)
if not a._armatureNames[b]then
g.assetManager:loadRes(string.format("sceneEffect/%s",b))
a._armatureNames[b]=true
end
local e=ccp(c or 0,d or 0)
local f=CCArmature:create(b)
a._sceneArmatureContainer:addNode(f)
local h=f:getAnimation()
h:play(b)
f:setPosition(e)
end
S[6716]=function(a)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_ENTER_MAP)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_CHANGE_POS)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_STATE_CHANGE)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_REVIVE)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_MARCH)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_ENERGY_CHANGE)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_POINTS_CHANGE)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_USER_POWER_CHANGE)
SuperMapNetwork:removePushCallback(g.netConst.SC_CC_BATTLE_RESULT)
end
S[6717]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fight_main_cell5")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.sx,a.sy=a:getPosition()
a.timeNumber=g.baseNumberImage:new(g.numberImageConst.LV_BIG_TYPE,0)
a.timeNumber:setAnchorPoint(CCPoint(0.5,0.5))
a.timeNumber:setScale(1.2)
a.Panel_moshi_time:addChild(a.timeNumber)
end
S[6718]=function(a)
removeNotification(g.netConst.CS_LEGION_CROSS_SERVER_GETMEMBERLIST,a)
removeNotification(g.netConst.CS_LEGION_CROSS_SERVER_GETAPPLYLIST,a)
removeNotification(g.netConst.CS_LEGION_CROSS_SERVER_KICKMEMBER,a)
removeNotification(g.netConst.CS_LEGION_CROSS_SERVER_AGREEAPPLY,a)
removeNotification(g.netConst.CS_LEGION_CROSS_SERVER_REFUSEAPPLY,a)
removeNotification(g.netConst.CS_LEGION_CROSS_SERVER_SET_MEMBERTYPE,a)
removeNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_MEMBER_RED,a)
removeNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_CLEAR_APPLY,a)
removeNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_IMPEACH,a)
end
S[6719]=function(a)
super.enterShow(a)
a._cur_fight_num=g.mainData.legionBattleFightData:getCurFightNum()
local b=false
if a._cur_fight_num then
local c=a._proxy:getAttackInfoByFightNum(a._cur_fight_num)
if c then
b=true
end
end
if b then
a._panel_battle:setVisible(true)
a:startNewFight()
else
a._panel_battle:setVisible(false)
a:playStartEffect()
end
a._bgSound=AudioEngine.playEffectByID(111)
end
S[6720]=function(a)
for b,c in pairs(a.selectedItemsMap)do
if a.currentSelectedType==DecomposeConst.HERO then
if c:isHaveStrength()or c:isHaveProgress()or c:isHaveStar()then
return true
end
elseif c.tempItemType==g.itemConsts.ITEM_TYPE_GODARM_GEM then
return false
elseif c.tempItemType==g.itemConsts.ITEM_TYPE_YANWU then
return false
else
if c:isReinforced()or c:isProgressed()then
return true
end
end
end
return false
end
S[6721]=function(a)
if a.effectSprite then
a.effectSprite:dispose()
a.effectSprite=nil
end
if a.effectTreasureSpriteDown then
a.effectTreasureSpriteDown:dispose()
a.effectTreasureSpriteDown=nil
end
if a.effectTreasureSpriteUp then
a.effectTreasureSpriteUp:dispose()
a.effectTreasureSpriteUp=nil
end
if a.effectBrochure then
a.effectBrochure:dispose()
a.effectBrochure=nil
end
if a.pet_view then
a.pet_view:dispose()
a.pet_view=nil
end
end
S[6722]=function(a)
local b,c=a:getDarkGoldRankMax()
for d=1,b do
local e=PetDarkGoldJieItem:new()
a["panel_rank"..d]:addChild(e,0)
local f=a["panel_rank"..d]:getSize()
e:setAnchorPoint(ccp(0.5,0.5))
e:setPosition(ccp(f.width/2,f.height/2))
a["item_jie"..d]=e
end
end
S[6723]=function(a)
local b=a._proxy:getDbReader()
local c=b:getRowById(a._recharge_id)
local d={}
for e=1,c["time"]do
d[e]={
id=e,
items=c["reward"..e],
recivetype=c["type"][e],
recharge_type=a._recharge_id
}
d[e].fn=function()a:rewardSuccess()end
end
return d
end
S[6724]=function(a)
local b=a.proxy.worldTeamInfo:getRestBuyNum()
if(b<=0)then
local c=function()g.moduleManager.open(g.panelNameConst.vipPanel)end
local d={
cancelCb=nil,
sureCb=c,
tip1=nil,
tip2=lang("world_team_31"),
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,d)
return
end
g.moduleManager.open(g.panelNameConst.worldTeamBuyRewardNumPanel)
end
S[6725]=function(a)
local b=a:selectedDataByType(a:getGod(true),"item")
local c={}
for d,e in ipairs(b)do
if e.tempItemType==g.itemConsts.ITEM_TYPE_GODARM_GEM then
for f=1,e.num do
local h=clone(e)
h.num=1
h.index=f
table.insert(c,h)
end
else
table.insert(c,e)
end
end
return c
end
S[6726]=function(a)
local b=g.databaseManager.buddyReader
local c=b:getAllIds()
local d=require("game.modules.formation.FormationProxy"):ins()
for e,f in ipairs(c)do
local h=b:getRowById(f)
local i=h.pre_id and a.buddy[h.pre_id]or not h.pre_id
if not a.buddy[f]and i then
return d:checkCanOpenBuddy(f,true)
end
end
return false
end
S[6727]=function(a)
local b={}
for c,d in pairs(a.selectedItemsMap)do
if b[d.dbItem.quality]==nil then
b[d.dbItem.quality]={}
end
table.insert(b[d.dbItem.quality],d)
end
for e,f in pairs(b)do
if#f<5 then g.alertSuspend:showAlert(lang("zyl_decompose_3"))return false end
end
return true
end
S[6728]=function(a,b)
a.labelName:setText(g.databaseManager.affixReader:getAffixNameById(b[1])..":")
a.labelNum1:setText(g.databaseManager.affixReader:getShowValue(b[1],b[2]))
if b[3]then
a.labelNum2:setText(g.databaseManager.affixReader:getShowValue(b[1],b[3]))
else
a.labelNum2:setText("Max")
end
end
S[6729]=function(a,b)
super.ctor(a,b)
a._proxy=SuperMapMapProxy:ins()
a._sinkEnd=true
if(a._tileObjectDto)then
a:setMapCoorDto(a._tileObjectDto.mapCoorDto)
local c=a._proxy:getItemsData()
local d=a._tileObjectDto:getConfigCoorId()
a._itemDataTable=c:getItemTableByCoorId(d)
a.buildDb=g.databaseManager.superMapBuilderReader:getRowById(a:getItemId())
end
end
S[6730]=function(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_heroLegend_filtrate_cell")
a:addChild(a.panel)
a.nameLab=a.panel:getUIByName("Label_name")
a.bgImg=a.panel:getUIByName("Image_bg")
a.selectImg=a.panel:getUIByName("Image_select")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[6731]=function(a,b)if a:checkActTimeOver(b)then a.is4Rpshow[tostring(b)]=true return not a.is4Rpshow[tostring(b)]end local c=a.datas[tostring(b)]if not c then return false end if a.datas[tostring(b)].discount==1 then a.is4Rpshow[tostring(b)]=true end return not a.is4Rpshow[tostring(b)]end
S[6732]=function(a,b)
local c=nil
if(b)then
c=ccc3(g.colorConst.getRGB(g.colorConst.color_52f91e))
else
c=ccc3(0xec,0xd7,0xb7)
end
a.label_name:setColor(c)
a.label_des:setColor(c)
a.image_bg:setVisible(not b)
a.image_bg_light:setVisible(b)
a.image_flag:setVisible(not b)
a.image_flag_light:setVisible(b)
end
S[6733]=function(a,b)
local c=#b["des_replace"]
local d=b["desc"]
for e,f in ipairs(b["des_replace"])do
local g=a:getSkillValue(f,b["id"])
if e==1 then
g=g+a:getHeroDressStoryValue(b)+a:getBrightBookValue(b)
end
local h="%[data"..e.."%]"
d=string.gsub(d,h,g)
end
return d
end
S[6734]=function(a,b,c)super.ctor(a,b,c)a._index=c and c.index or 1 a.proxy=BagSoulProxy:ins()a.soulFlag=true a.soulFragmentFlag=true a._heroIsChange=false a._stopHeroNoter=false a:initLayout()a.proxy:checkDataAvialable(function(...)a:dataReady()end)sendNotification(g.noteConst.NOTE_GUIDE_COMPOSE,{isShow=false})end
S[6735]=function(a,b,c)
if not a._proxy:checkWashSoulStone(a._item,true)then a:stopAutoWash()return end
if b>0 then
local d=a._item._washQualityData
for e,f in pairs(d)do
if f.isOpen and not f.attr_lock and f.att_quality and f.att_quality>=b then
a:stopAutoWash()
return
end
end
end
a._proxy:soulStoneXiLian(a._item,c)
end
S[6736]=function(a,b,c)
if not a.armBg1 then
a.armBg1=BaseItemBigIcon:new()
a.panel_arm1:addChild(a.armBg1,1)
end
a.armBg1:setTemplateId(b)
a.armBg1:playFloat()
if not a.armBg2 then
a.armBg2=BaseItemBigIcon:new()
a.panel_arm2:addChild(a.armBg2,1)
end
a.armBg2:setTemplateId(c)
a.armBg2:playFloat()
end
S[6737]=function(a,b,c)
if"not_In_Guild"==b then
g.mainData.legionCrossServerData:quitLegion()
return
end
local d=c[1]
g.mainData.legionCrossServerData:onGetBoxReward(d)
local e=g.databaseManager.clanCrossServerReader:getRewardBySchedule(d,g.mainData.userdata.level)
g.rewardManager:addRewardsByFixTb(e,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
sendNotification(g.noteConst.NOTE_LEGION_CROSS_SERVER_HALL_BOX_REWARD)
end
S[6738]=function(a,b,c)
local d=a._dataClass._tempCartInfo
local e={}
if b==0 then
e={d.leader}
else
e=d.passenger[b]or{}
end
super.setData(a,e,c)
a._index=c
a._carriageIndex=b
if#a.data>0 then
a._proxy:funcTip("车厢 "..a._carriageIndex,e)
end
a:refreshUI()
end
S[6739]=function(a,b,c)
local d=g.databaseManager.lvUpMasterReader:getAttr(b,c)
local e=""
for f,h in ipairs(d)do
local i=string.format("%s +%s",g.databaseManager.affixReader:getName(h[1]),g.databaseManager.affixReader:getShowValue(h[1],h[2]))
e=string.format("%s %s",e,i)
end
return e
end
S[6740]=function(a,b,c)
local d={["type"]=2,["fontSize"]=22,["isStroke"]=false,["StrokeSize"]=1,["StrokeColor"]=ccc3(0,0,0)}
local e,f=g.richTextUtil:hypertextToTable(c)
local h=g.richTextUtil:createRichTextFromTable(e,nil,d)
h:setAnchorPoint(CCPoint(0.5,0.5))
b:addChild(h)
end
S[6741]=function(a)
a._tabButtonList=TabButtonList:new()
a._tabButtonList:setAllDefaultSound()
local b={}
b[a.btn_listPersonal]=function()
Logger.showTrace(a._dataClass.PERSONAL)
a:changePageCallback(a._dataClass.PERSONAL)
end
b[a.btn_listLegionVs]=function()
Logger.showTrace(a._dataClass.LEGION_VS)
a:changePageCallback(a._dataClass.LEGION_VS)
end
a._tabButtonList:setButtons(b)
end
S[6742]=function(a)
a.attr_soulJade_addall={}
for b,c in pairs(a:getAllSoulJade())do
for d,e in pairs(c.attrAllMap)do
a.attr_soulJade_addall[d]=(a.attr_soulJade_addall[d]or 0)+e
end
end
local f=a:_getCalculateAttrSoulJadePowGift()
for g,h in pairs(f)do
a.attr_soulJade_addall[g]=(a.attr_soulJade_addall[g]or 0)+h
end
end
S[6743]=function(a)
a.attr_soulStone_addall={}
for b,c in pairs(a:getAllSoulStone())do
for d,e in pairs(c.attrAllMap)do
a.attr_soulStone_addall[d]=(a.attr_soulStone_addall[d]or 0)+e
end
end
local f=a:_getCalculateAttrSoulPowGift()
for g,h in pairs(f)do
a.attr_soulStone_addall[g]=(a.attr_soulStone_addall[g]or 0)+h
end
end
S[6744]=function(a)
a.icon:setVisible(false)
local b=a.proxy:getSingleRechargeStateByNum(a.charge_require,a.recharge_num)
if b==nil then
a.button_recharge:setVisible(true)
a.button_get:setVisible(false)
elseif b then
a.icon:setVisible(true)
a.button_get:setVisible(false)
a.button_recharge:setVisible(false)
else
a.button_recharge:setVisible(false)
a.button_get:setVisible(true)
end
end
S[6745]=function(a)
a.panel=g.baseJsonUI:new("UI_sevendayActivity_preview")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.listView_preview=a.panel:getUIByName("ListView_preview")
a.label_des=a.panel:getUIByName("Label_des")
a.label_des=a.panel:getUIByName("Label_title")
a:setOutSideClose(true)
a:initList()
end
S[6746]=function(a)
if a._data.dbShopId==g.shopConst.SHOP_TYPE_SOUL or a._data.dbShopId==g.shopConst.SHOP_TYPE_AWAKE or
a._data.dbShopId==g.shopConst.SHOP_TYPE_STERY or a._data.dbShopId==g.shopConst.SHOP_TYPE_PET or
a._data.dbShopId==g.shopConst.SHOP_TYPE_HERO_LEGEND or a._data.dbShopId==g.shopConst.SHOP_TYPE_GOD_ANIMAL or
a._data.dbShopId==g.shopConst.SHOP_TYPE_BROCHURE then
return true
else
return false
end
end
S[6747]=function(a)if a._starInfo then a._starInfo:dispose()end a._starInfo=nil if a._bgSprite~=nil then a._bgSprite:dispose()end a._bgSprite=nil if a._boxes~=nil then a._boxes:dispose()end a._boxes=nil if a._panel and a._panel:getParent()then a._panel:removeFromParentAndCleanup(true)end a._panel=nil super.clear(a)end
S[6748]=function(a)
local b=CCSizeMake(670,42)
local c=CCSizeMake(b.width,b.height)
a.inputBox=EditBox:new(c,nil,true)
a.inputBox:setFont("FZY4JW—GB1-0.ttf",24)
a.inputBox:setMaxLength(8)
a.inputBox:setAnchorPoint(CCPoint(0.5,0.5))
a.inputBox:setPosition(ccp(-10,0))
a.inputBgImg:addNode(a.inputBox)
end
S[6749]=function(a)
local b=HeroProxy:ins().upgrade_limit
local c=a.heroInfo["quality"]
if(b and b[c]and#a.heroInfo["record"]["hero_upgrade_ids"]>0)then
a.button_herobreach:setVisible(true)
local d=HeroProxy:ins():isHeroCanUpgrade(a.heroInfo)
a.image_breachRed:setVisible(d)
a:updateButtonPos(a.button_herobreach)
else
a.button_herobreach:setVisible(false)
end
end
S[6750]=function(a)
local b=a._proxy:getDbReader()
local c=b:getRowById(1)
local d=g.timeManager:getServerTime()
local e=g.timeUtil:getToday0AmTimeStamp(a._proxy:getOpenTime())
local f=c["charge_time"]
if d<(e+f*24*3600)then
g.moduleManager.open(g.panelNameConst.vipPanel)
else
g.alertSuspend:showAlert(lang("translate_1831"))
end
end
