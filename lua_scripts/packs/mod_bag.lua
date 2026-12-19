local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local
_SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru _R("game/modules/bag/BaseBagFragmentCell",
function()return function(...)module(...,_SU"BaseListViewCell",_PS)_M=getfenv(1)BagConsts=_RM"bag.BagConst.BagConsts"
_btnField="bt_show"_btnUiName="Button_show"_iconUiName="Image_item"_nameUiName="Label_name"_tipsUiName="Label_tips"
_numUiName="Label_num"_countUiName="Label_count"_fragCountField="frag_count"_compositIdField="composit_id"local
_baseCtor _baseCtor=function(a)super.ctor(a)if a.ctor~=_baseCtor then return end a:_initFragmentCell()end ctor=_baseCtor
function _initFragmentCell(a)if a._proxyField then a.proxy=a[a._proxyField]:ins()end if a._initGuideField then a._nextStepGuideCb
=nil end a.panel=g.baseJsonUI:new(a._uiName)a.img_icon=a.panel:getUIByName(a._iconUiName)a.lb_name=a.panel:getUIByName(a._nameUiName)
a.lb_notenough=a.panel:getUIByName(a._tipsUiName)a.lb_num=a.panel:getUIByName(a._numUiName)if a._statusUiName then a.img_status
=a.panel:getUIByName(a._statusUiName)end a.lb_count=a.panel:getUIByName(a._countUiName)local b=a.panel:getUIByName(a._btnUiName)
a[a._btnField]=b if a._strokeNameInCtor then g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))end local c=a._btnStrokeColor b:enableTitleStroke(
c and ccc3(c[1],c[2],c[3])or ccc3(0x5c,0x33,0x20),1,true)a.lb_num:setColor(ccc3(0xff,0xff,0xff))a.lb_count:setColor(ccc3(
0xbf,0xa2,0x75))a:addChild(a.panel)if a._hideIconImg then a.img_icon:setVisible(false)end if a._alignNumAfterCount then
a.lb_num:setAnchorPoint(ccp(0,0.5))local d=a.lb_count:getSize()local e,f=a.lb_count:getPosition()a.lb_num:setPosition(
ccp(d.width/2+e+5,f))end a:setSize(a.panel:getSize())a.panel:addEvent(a:createEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())
if a._titleOffsetY then b:setTitleOffsetY(a._titleOffsetY)end if a._numPosOffset then local h=ccp(a.lb_num:getPosition())
a.lb_num:setPosition(ccp(h.x+a._numPosOffset[1],h.y+a._numPosOffset[2]))end end function setData(a,b,c)super.setData(a,b,
c)if a._guardNilData and not b then return end a._data=b a.lb_name:setText(b.dbItem.name)a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
b.dbItem.quality)))if not a._strokeNameInCtor then local d=a._nameStrokeColor g.util.addLabelStroke(a.lb_name,d and ccc3(
d[1],d[2],d[3])or ccc3(0,0,0))end if a._afterSetName then a:_afterSetName(b)end a:composeStatus()a:addItemIcon(b)end
function addArmature(a)if a.armature==nil then a.armature=a:createArmature()a[a._btnField]:addNode(a.armature)end end
function removeArmature(a)if a.armature then if not(tolua and tolua.isnull and tolua.isnull(a.armature))then a.armature:removeFromParentAndCleanup(
true)end a.armature=nil end end function createArmature(a)local b=CCArmature:create("hechenganniuTX")b:getAnimation():play(
"hechenganniuTX",-1,-1,1)b:setAnchorPoint(ccp(0.5,0.5))return b end function composeStatus(a)local b=a._fragCountOnData
and a._data.frag_count or a._data.dbItem[a._fragCountField]if a._fragCountOnData and b==nil then Logger.showFatal(
"没有配置合成数量")end local c=a._data.num local d=a[a._btnField]d:setTitleFontSize(28)if c>=b then if math.floor(c/b)>=2 then d:setTitleText(
lang("zyl_bag_7"))d:setTitleFontSize(24)else d:setTitleText(lang("zyl_bag_8"))end d:loadTextureNormal(g.resPathConst.PublicSource
.."button/public_button_normal_press.png")a.lb_notenough:setVisible(false)a:addArmature()else d:setTitleText(lang(
"zyl_bag_9"))d:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal.png")a.lb_notenough:setVisible(
true)a:removeArmature()end a.lb_num:setText(string.format("%s/%s",c,b))end function createEvent(a)local b={[a._btnUiName]
=function()a:btCallBack()end}if a._hasClickPanel then b["Panel_click"]=function()a:click()end end return b end function
createTabSound(a)local b={[a._btnUiName]=g.soundConst.SOUND_UI_NORMAL_CLICK}if a._hasClickPanel then b["Panel_click"]=g.soundConst.SOUND_UI_NORMAL_CLICK
end return b end function btCallBack(a)local b=a[a._btnField]:getTitleText()if b==lang("zyl_bag_8")then a:compose(1)
elseif b==lang("zyl_bag_7")then local c=a._composeAfterRecord and g.itemFactory:getRecord(a._data.dbItem.composite_after)
or a._data[a._composeDataField]local d={data=a._data,composeData=c,cb=function(b)a:compose(b)end}if a._composePanelType
then d.type=a._composePanelType end g.moduleManager.open(g.panelNameConst.bagFragmentCompose,d)elseif b==lang(
"zyl_bag_9")or a._fragCountOnData then a:go()end end function compose(a,b)local c=a._bagTypeKey and a.BagConsts[a._bagTypeKey]
if not a._bagTypeKey or g.mainData.bagData:bagIsFullByBagType(c)==false then if a._checkGridRoom then local d=a.proxy:getCurrentGridNumByBagType(
c)local e=a.proxy:getGridMaxNum(c)if e-d<b then g.alertSuspend:showAlert(lang("translate_2186"))return end end a.proxy[a._composeMethod](
a.proxy,a._data.templateId,b,a._data.dbItem[a._compositIdField])end end _B(_M,"go",2927)function addItemIcon(a,b)if a.itemIcon
==nil then local c=a._iconTipsNone and g.priceTypeConst.TIPS_TYPE_NONE or g.priceTypeConst.TIPS_TYPE_CLICK local d=not a._iconTipsNone
a.itemIcon=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,b.templateId,1,g.priceTypeConst.TYPE_5,false,c,false,
d,false,g.soundConst.SOUND_CHAT_SEND_BTN)if a._attachIconToImg then a.img_icon:addChild(a.itemIcon)else a.itemIcon:setPosition(
ccp(a.img_icon:getPositionX(),a.img_icon:getPositionY()))a:addChild(a.itemIcon)end else if a._attachIconToImg then a.itemIcon:removeFromParentAndCleanup(
true)else a:removeChild(a.itemIcon)end a.itemIcon=nil a:addItemIcon(b)end end _B(_M,"setSelected",2,"cancelSelected",2)
end end,true)_R("game/modules/bag/BaseBagPanel",function()return function(...)module(...,_SU"BasePanel",_PS)alert=_RU
"Alert"BaseBagProxy=_RM"bag.BaseBagProxy"TabButtonList=_RU"TabButtonList"BagConsts=_RM"bag.BagConst.BagConsts"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
BagEmptyPanel=_RM"bag.components.bagEmpty.BagEmptyPanel"NEWEFFECT="common/newziUI"COMPOSEBUTTON="bag/hechenganniuTX"
local FRAGMENT_SELL_BTN_KEYS={"BUTTONFRAGMENT","BUTTONSOULFRAGMENT","BUTTONAWAKEFRAGMENT","BUTTONTREASUREFRAGMENT",
"BUTTONPETFRAGMENT","BUTTONGODFRAGMENT","BUTTONGODANIMALFRAGMENT","BUTTONHEROLEGEND","BUTTONHEROLEGENDFRAGMENT",
"BUTTONBROCHUREFRAGMENT","BUTTONTOPANIMALFRAGMENT",}local DECOMPOSE_LINK_BY_BTN_KEY={{"BUTTONEQUIP",2},{"BUTTONSOUL",1},{
"BUTTONAWAKE",7},{"BUTTONSPIRIT",12},{"BUTTONPET",10},{"BUTTONGOD",13},{"BUTTONGODANIMAL",15},{"BUTTONBROCHURE",18},{
"BUTTONYANWU",19},{"BUTTONTOPANIMAL",23},}local GRID_STATUS_BY_BTN_KEY={{"BUTTONEQUIP","DB_BAG_ARM",
"bagArmGridOpenTimes"},{"BUTTONTREASURE","DB_BAG_TREASURE","bagTreasureGridOpenTimes"},{"BUTTONAWAKE","DB_BAG_AWAKE",
"bagAwakeGridOpenTimes"},{"BUTTONSPIRIT","DB_BAG_SPIRIT","bagSpiritGridOpenTimes"},{"BUTTONPET","DB_BAG_PET",
"bagPetGridOpenTimes"},{"BUTTONGOD","DB_BAG_GOD","bagGodGridOpenTimes"},{"BUTTONGODANIMAL","DB_BAG_GOD_ANIMAL",
"bagGodAnimalGridOpenTimes"},{"BUTTONGEM","DB_BAG_GEM","bagGemGridOpenTimes"},{"BUTTONYANWUSOUL","DB_BAG_YANWU_SOUL",
"bagYanWuSoulGridOpenTimes"},{"BUTTONCOUNSELLOR","DB_BAG_COUNSELLOR",nil},{"BUTTONCOUNSELLORARM","DB_BAG_COUNSELLOR_ARM",
"bagCounsellorArmGridOpenTimes"},{"BUTTONTOPANIMAL","DB_BAG_TOP_ANIMAL","bagTopAnimalGridOpenTimes"},}_B(_M,"ctor",3019,
"dataReady",4156,"loadEffect",1696,"unloadEffect",1703)function _startMotion(a)a._listViewAdapter:setTouchMovedEnabled(
false)g.motionManager:showItemsByStep(a._listViewAdapter:getShowAllCell(),function()a._listViewAdapter:setTouchMovedEnabled(
true)end,0.03)end _B(_M,"setBind",5148,"unBind",4250,"regNote",3457,"removeNote",5038,"upToTopLayer",3572,
"downToSecondLayer",1027,"initLayout",2,"initListView",3970,"initBtnInfo",2,"initOthers",2898,"changeSelectedBt",2,
"updateGridStatus",2)function createTabEvent(a)return{Button_back=function()a:close()end}end function createTabSound(a)
return{Button_back=g.soundConst.SOUND_UI_NORMAL_BACK}end function refinery(a)local b=a.tabButtons.currentBtn:getTag()for
c,d in ipairs(DECOMPOSE_LINK_BY_BTN_KEY)do local e=BagConsts[d[1]]if e~=nil and b==e then g.decomposeManager:openLinkById(
d[2])return end end for f,h in ipairs(FRAGMENT_SELL_BTN_KEYS)do local i=BagConsts[h]if i~=nil and b==i then if#a.proxy:getItemTbByBagType(
BagConsts.BAG[b])>0 then g.moduleManager.open(g.panelNameConst.bagFragmentSellPanel,{index=b})else g.alertSuspend:showAlert(
lang("zyl_bag_1"))end return end end if b==BagConsts.BUTTONITEM then if#a.proxy:getNormalSaleItems()>0 then g.moduleManager.open(
g.panelNameConst.bagFragmentSellPanel,{index=b})else g.alertSuspend:showAlert(lang("zyl_bag_1"))end end end _B(_M,
"getBagDBById",1357)function openGrid(a)local b,c,d=a:getGridStatus()if d.buy_storage_limit<=c and g.mainData.userdata.vip
==g.databaseManager.vipReader:getMaxVipLevel()then g.alertSuspend:showAlert(lang("zyl_bag_2"))return end a:openGridTips()
end function getGridStatus(a)local b,c local d=a.tabButtons.currentBtn:getTag()if d==BagConsts.BUTTONSOUL then b=
BagConsts.DB_BAG_HERO c=g.mainData.userdata.hero_bag_buy_times else for e,f in ipairs(GRID_STATUS_BY_BTN_KEY)do local h=
BagConsts[f[1]]if h~=nil and d==h then b=BagConsts[f[2]]c=f[3]and g.mainData.bagData[f[3]]or 0 break end end end return
b,c,(b and a:getBagDBById(b)or nil)end function openGridTips(a)local b,c,d=a:getGridStatus()if not b or not d then
return true end local e=a:getCurrentOpenGridGold(c,d.buy_storage_price)local f=string.format(lang("zyl_bag_4"),e,d.buy_storage,
BagConsts.BAGNAME[b])if d.buy_storage_limit<=c then g.alertSuspend:showAlert(lang("zyl_bag_5"))return true end local h=
function()if d.buy_storage_limit<=c then g.alertSuspend:showAlert(lang("zyl_bag_5"))return elseif g.spendManager:checkIsEnoughByInfo(
g.priceTypeConst.GOLD,e,true)then if b==BagConsts.DB_BAG_HERO then a.proxy:openHeroGrid(e)else a.proxy:openGrid(
BagConsts.BAG[b],d.buy_storage,e)end end end g.moduleManager.open(g.panelNameConst.spendGoldPanel,{cancelCb=nil,sureCb=h,
tip1=f,tip2=lang("zyl_bag_6"),spendNum=e,title=lang("bag_tip"),cancelBtnText=lang("bag_cancel"),sureBtnText=lang(
"bag_confirm"),})end function onBagOpemSlotCall(a)a:updateGridStatus()end _B(_M,"getCurrentOpenGridGold",3643)function
onBtnCallback(a)a:update_Items()end _B(_M,"update_Items",1063,"updateData",4633)function emptyStatus(a,b)if a._emptyPanel
then a._emptyPanel:removeFromParentAndCleanup(true)a._emptyPanel=nil end if not b then a._emptyPanel=BagEmptyPanel:new({
data=a.tabButtons.currentBtn:getTag()})a._emptyPanel:setPosition(ccp(150,180))a:addWidget(a._emptyPanel)end end local
function _refreshItemsAndRed(a)a:update_Items()a:updateRedPoint()end function _update(a)a._dataIsChange=true if a._stopNoter
==false then _refreshItemsAndRed(a)end end bindBagDataAdd=_refreshItemsAndRed bindNumChange=_refreshItemsAndRed
bindBagDataRemove=_refreshItemsAndRed _B(_M,"updateRedPoint",2)function createRedIcon(a)local b=ImageView:create()b:setAnchorPoint(
CCPoint(0,0))b:loadTexture(g.resPathConst.PublicSource.."icon/public_icon_redPoint.png")b:setPosition(ccp(10,-5))return
b end _B(_M,"backPanel",1293,"dispose",6935,"getName",207)end end,true)_R("game/modules/bag/BaseBagProxy",function()
return function(...)BagConsts=_RM"bag.BagConst.BagConsts"module(...,_SC"BaseProxy",_PS)_M=getfenv(1)function ins(a)if
not rawget(_M,"_ins")then rawset(_M,"_ins",_M:new())end return rawget(_M,"_ins")end _B(_M,"ctor",223)function
essentialData(a)return{g.mainData.userdata,g.mainData.bagData,g.mainData.copyData,g.mainData.heroFormationData,g.mainData.herosData,
g.mainData.heroLegendBookData,}end local FORMATION_GETTER_BY_BAG_KEY={{"BAG_ARM","getAllArms"},{"BAG_TREASURE",
"getAllTreasures"},{"BAG_AWAKE","getAllAwakes"},{"BAG_SPIRIT","getAllSpirits"},{"BAG_PET","getAllPets"},{"BAG_GOD",
"getAllGodArms"},{"BAG_GOD_ANIMAL","getAllGodAnimals"},{"BAG_BROCHURE","getAllBrochures"},{"BAG_SOUL_SKILL",
"getAllSoulSkills"},{"BAG_YANWU","getAllYanWu"},{"BAG_YANWU_SOUL","getAllYanWuSoul"},{"BAG_TOP_ANIMAL",
"getAllTopAnimals"},}local SORT_METHOD_BY_BAG_KEY={{"BAG_ITEM","sortItemBagData"},{"BAG_ARM","sortArmBagData"},{
"BAG_FRAGMENT","sortFragmentBagData"},{"BAG_TREASURE","sortTreasureBagData"},{"BAG_SOUL_FRAGMENT",
"sortSoulFragmentBagData"},{"BAG_SOUL","sortSoulBagData"},{"BAG_AWAKE","sortAwakeBagData"},{"BAG_AWAKE_FRAGMENT",
"sortAwakeFragmentBagData"},{"BAG_TREASURE_FRAGMENT","sortTreasureFragmentBagData"},{"BAG_SPIRIT","sortSpiritBagData"},{
"BAG_PET","sortPetBagData"},{"BAG_PET_FRAGMENT","sortPetFragmentBagData"},{"BAG_GOD","sortGodBagData"},{
"BAG_GOD_FRAGMENT","sortGodFragmentBagData"},{"BAG_GOD_ANIMAL","sortGodAnimalBagData"},{"BAG_GOD_ANIMAL_FRAGMENT",
"sortGodAnimalFragmentBagData"},{"BAG_HERO_LEGEND","sortHeroLegendBagData"},{"BAG_HERO_LEGEND_FRAGMENT",
"sortHeroLegendFragmentBagData"},{"BAG_BROCHURE","sortBrochureBagData"},{"BAG_BROCHURE_FRAGMENT",
"sortBrochureFragmentBagData"},{"BAG_YANWU","sortYanWuBagData"},{"BAG_YANWU_FRAGMENT","sortYanWuFragmentBagData"},{
"BAG_YANWU_SOUL","sortYanWuSoulBagData"},{"BAG_COUNSELLOR","sortCounsellorBagData"},{"BAG_COUNSELLOR_FRAGMENT",
"sortCounsellorFragmentBagData"},{"BAG_COUNSELLOR_ARM","sortCounsellorArmBagData"},{"BAG_COUNSELLOR_ARM_FRAGMENT",
"sortCounsellorArmFragmentBagData"},{"BAG_SOUL_STONE","sortSoulStoneBagData"},{"BAG_SOUL_STONE_FRAGMENT",
"sortSoulStoneFragmentBagData"},{"BAG_TOP_ANIMAL","sortTopAnimalBagData"},{"BAG_TOP_ANIMAL_FRAGMENT",
"sortTopAnimalFragmentBagData"},}local GRID_OPEN_FIELD_BY_BAG_KEY={{"BAG_ARM","bagArmGridOpenTimes"},{"BAG_TREASURE",
"bagTreasureGridOpenTimes"},{"BAG_AWAKE","bagAwakeGridOpenTimes"},{"BAG_SPIRIT","bagSpiritGridOpenTimes"},{"BAG_PET",
"bagPetGridOpenTimes"},{"BAG_GOD","bagGodGridOpenTimes"},{"BAG_GOD_ANIMAL","bagGodAnimalGridOpenTimes"},{"BAG_GEM",
"bagGemGridOpenTimes"},{"BAG_YANWU_SOUL","bagYanWuSoulGridOpenTimes"},{"BAG_COUNSELLOR_ARM",
"bagCounsellorArmGridOpenTimes"},{"BAG_TOP_ANIMAL","bagTopAnimalGridOpenTimes"},}function getItemTbByBagType(a,b)local c
={}for d,e in pairs(a:getBagMapByBagType(b)or{})do table.insert(c,e)end local f=g.mainData.heroFormationData local h=
false for i,j in ipairs(FORMATION_GETTER_BY_BAG_KEY or{})do local k=BagConsts[j[1]]if k~=nil and b==k then for l,m in
ipairs(f[j[2]](f))do table.insert(c,m)end h=true break end end if not h then if b==BagConsts.BAG_COUNSELLOR then for n,o
in pairs(f.counsellor)do if o:getCounsellorItem()then table.insert(c,o:getCounsellorItem())end end elseif b==BagConsts.BAG_COUNSELLOR_ARM
then for p,q in pairs(f.counsellor)do for r,s in pairs(q.arms)do table.insert(c,s)end end elseif b==BagConsts.BAG_SOUL_STONE
then for t,u in ipairs(f.soulStone)do for v,w in pairs(u.soulStone)do table.insert(c,w)end end elseif b==BagConsts.BAG_SOUL_JADE
then for x,y in ipairs(f.soulJade)do for z,A in pairs(y.soulStone)do table.insert(c,A)end end end end for B,C in ipairs(
SORT_METHOD_BY_BAG_KEY)do local D=BagConsts[C[1]]if D~=nil and b==D then a[C[2]](a,c)break end end return c end _B(_M,
"getNormalSaleItems",6211,"getBagMapByBagType",5006)function getAllHeroIds(a)local b={}for c,d in ipairs(a:getItemTbByBagType(
BagConsts.BAG_SOUL))do table.insert(b,d.hid)end return b end _B(_M,"openGrid",4967)function onOpenGrid(a,b,c,d,e)if b==
"ok"then AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)local f=g.databaseManager.bagDBReader:getBagById(
BagConsts.BAGMAPTOID[d])local h=g.mainData.bagData for i,j in ipairs(GRID_OPEN_FIELD_BY_BAG_KEY)do local k=BagConsts[j[1]]
if k~=nil and d==k then local l=j[2]h[l]=h[l]+1 break end end g.alertSuspend:showAlert(string.format(lang("zyl_bag_10"),
f.buy_storage,BagConsts.BAGNAMEMAP[d]))g.spendManager:spendByInfo(g.priceTypeConst.GOLD,e)sendNotification(g.noteConst.BAG_OPENSLOTCALL)
end end _B(_M,"openGridmethodName",290,"getCurrentGridNumByBagType",1363,"getGridMaxNum",1362)function _onComposeSingle(
a,b,c,d)if b=="ok"then g.moduleManager.open(g.panelNameConst.gainSignalItemShowPanel,{type=g.priceTypeConst.ITEM,id=d,
number=c[2],})end end function _isOpenQuickComposeMulti(a)local b=g.mainData.userdata.currentConfig and g.mainData.userdata.currentConfig[
"arm_compose_multi_openLv"]if type(b)~="table"then return false end return g.mainData.userdata.level>=(b[1]or 999)or g.mainData.userdata.vip
>=(b[2]or 999)end function _onQuickComposeMulti(a,b)if type(b)~="table"then return end local c={}if type(b.items)==
"table"then local counts={}for _,tid in ipairs(b.items)do local id=tonumber(tid)if id and id>0 then counts[id]=(counts[
id]or 0)+1 end end for id,cnt in pairs(counts)do table.insert(c,{g.priceTypeConst.ITEM,id,cnt})end else for d,e in pairs(
b)do local id=tonumber(d)local cnt=tonumber(e)if id and id>0 and cnt and cnt>0 then table.insert(c,{g.priceTypeConst.ITEM,
id,cnt})end end end if#c>0 then g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)end end local function
_compileRule(a)local b,c=a:match("^([A-Z<>]+):(.+)$")if b=="B"then return function(a,b)local d,e=a[c](a),b[c](b)if d==
true and e==false then return true end if d==false and e==true then return false end end elseif b=="M"then return
function(a,b)local d,e=a[c](a),b[c](b)if d and e==nil then return true end if d==nil and e then return false end end
elseif b=="OB"then return function(a,b)local d,e=a[c](a)or false,b[c](b)or false if d and e==false then return true end
if d==false and e then return false end end elseif b=="OF"then return function(a,b)local d,e=a[c](a)or false,b[c](b)or
false if d==true and e==false then return true end if d==false and e==true then return false end end elseif b=="JB"then
return function(a,b)local d,e=a[c](a)and true or false,b[c](b)and true or false if d~=e then return d end end elseif b==
"P"then return function(a,b)local d,e=a[c],b[c]if d and e==nil then return true end if d==nil and e then return false
end end elseif b=="D>"then return function(a,b)local d,e=a.dbItem[c],b.dbItem[c]if d~=e then return d>e end end elseif b
=="D<"then return function(a,b)local d,e=a.dbItem[c],b.dbItem[c]if d~=e then return d<e end end elseif b=="F>"then
return function(a,b)local d,e=a[c],b[c]if d~=e then return d>e end end elseif b=="F<"then return function(a,b)local d,e=
a[c],b[c]if d~=e then return d<e end end end end local function _makeSorter(a,b)local c={}for d,e in ipairs(a)do c[d]=
_compileRule(e)end local f=#c return function(a,d)table.sort(d,function(a,d)for e=1,f do local g=c[e](a,d)if g~=nil then
return g end end if b then return a[b]>d[b]end end)end end local FRAG_TAIL={"D>:quality","F>:num","F<:templateId"}local
function _fragSpec(a)return{"B:"..a,"D>:quality","F>:num","F<:templateId"}end local SORT_SPECS={sortYanWuSoulBagData={{
"M:getYanWuInfo","D>:quality","D>:gem_level","F>:num","F>:templateId"}},sortTreasureFragmentBagData={_fragSpec(
"isComposeTreasure")},sortSpiritBagData={{"M:getHeroInfo","D>:quality","F>:reinforce_level","F<:templateId"}},
sortYanWuBagData={{"M:getHeroInfo","D>:quality","F>:reinforce_level","F<:templateId"}},sortBrochureBagData={{
"M:getHeroInfo","D>:quality","F>:progress_level","F>:reinforce_level","F<:templateId"}},sortBrochureFragmentBagData={
_fragSpec("isComposeBrochure")},sortPetBagData={{"M:getHeroInfo","D>:quality","F>:progress_level","F>:reinforce_level",
"D>:item_class","F<:templateId"}},sortGodAnimalBagData={{"OB:getIsBindFormation","D>:quality","F>:progress_level",
"F>:star_level","F>:reinforce_level","D>:item_class","F<:templateId"}},sortTopAnimalBagData={{"OB:getIsBindFormation",
"D>:quality","F>:star_level","F>:reinforce_level","D>:item_class","F<:templateId"}},sortPetFragmentBagData={_fragSpec(
"isComposePet")},sortGodAnimalFragmentBagData={_fragSpec("isComposeGodAnimal")},sortTopAnimalFragmentBagData={_fragSpec(
"isComposeTopAnimal")},sortYanWuFragmentBagData={_fragSpec("isComposeYanWu")},sortHeroLegendFragmentBagData={_fragSpec(
"isComposeHeroLegend")},sortHeroLegendBagData={FRAG_TAIL},sortGodFragmentBagData={_fragSpec("isComposeGod")},
sortAwakeFragmentBagData={_fragSpec("isComposeArm")},sortItemBagData={{"B:isComposeItem","F>:tempItemType","D>:quality",
"F<:templateId"},"num"},sortArmBagData={{"M:getHeroInfo","D>:quality","D>:item_class","F>:progress_level",
"F>:reinforce_level","F<:type","F<:templateId"}},sortCounsellorBagData={{"P:formationPos","D>:quality","D>:item_class",
"F>:advance_level","F>:reinforce_level","F<:templateId"}},sortCounsellorArmBagData={{"M:getCounsellorItem","D>:quality",
"D>:item_class","F>:advance_level","F>:reinforce_level","F<:type","F<:templateId"}},sortSoulStoneBagData={{
"P:formationPos","D>:quality","D>:item_class","F>:advance_level","F>:reinforce_level","F<:type","F<:templateId"}},
sortAwakeBagData={{"M:getHeroInfo","D>:quality","D>:item_class","F>:progress_level","F<:templateId"}},sortGodBagData={{
"M:getHeroInfo","D>:quality","F>:upgrade_level","F<:templateId"}},sortFragmentBagData={_fragSpec("isComposeArm")},
sortCounsellorFragmentBagData={FRAG_TAIL},sortCounsellorArmFragmentBagData={FRAG_TAIL},sortSoulStoneFragmentBagData={{
"D<:type","D>:quality","F>:num","F<:templateId"}},sortTreasureBagData={{"M:getHeroInfo","D>:quality","F>:progress_level",
"F>:reinforce_level","F<:templateId"}},sortSoulFragmentBagData={{"B:isComposeHero","OF:getFormationPos",
"OF:getPartnerPos","JB:getJiBan","D>:quality","F>:num","F<:templateId"}},}for name,cfg in pairs(SORT_SPECS)do _M[name]=
_makeSorter(cfg[1],cfg[2])end function sortSoulBagData(a,b)table.sort(b,function(b,c)if b.isProtagonist==true and c.isProtagonist
==false then return true end if b.isProtagonist==false and c.isProtagonist==true then return false end for d,e in ipairs({
"formationPos","partnerPos","buddyPos"})do local f,h=b[e]and true or false,c[e]and true or false if f~=h then return f
end end local i=g.mainData.heroFormationData local j=i:isUnionNeedHero(b.record.id)and true or false local k=i:isUnionNeedHero(
c.record.id)and true or false if j~=k then return j end if b.record.init_quality~=c.record.init_quality then return b.record.init_quality
>c.record.init_quality end if b.record.qualification~=c.record.qualification then return b.record.qualification>c.record.qualification
end if b.evolve_level~=c.evolve_level then return b.evolve_level>c.evolve_level end if b.exp~=c.exp then return b.exp>c.exp
end if b.record.country~=c.record.country then local l=a:getCountryMax()local m,n=(b.record.country==l),(c.record.country
==l)if m~=n then return m end return b.record.country<c.record.country end if b.record.id~=c.record.id then return b.record.id
<c.record.id end end)end function getCountryMax(a)local b=g.mainData.heroFormationData:getCountryMap()local c={}for d,e
in pairs(b)do if c[e]==nil or c[e]>d then c[e]=d end end local f={}for h,i in pairs(c)do table.insert(f,{id=i,num=h})end
table.sort(f,function(a,b)if a.num~=b.num then return a.num>b.num end end)return f[1]and f[1].id or-1 end _B(_M,
"clearIsNew",3403)end end,true)_R("game/modules/bag/bagArm/BagArmCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ArmConst=_RC"ArmConst"BaseItemIcon=_RS"itemIcon.BaseItemIcon"BagArmProxy=_RM"bag.bagArm.BagArmProxy"_B(_M,"ctor",7496,
"setData",7833,"addAttrPanel",3691,"addItemIcon",7349,"iconSelected",4522,"clearAttrPanel",1548,"createAttribute",6840,
"createLabel",7808,"setSelected",2,"cancelSelected",2)end)_R("game/modules/bag/bagArm/BagArmPanel",function(...)module(
...,_SM"bag.BaseBagPanel",_PS)BagArmProxy=_RM"bag.bagArm.BagArmProxy"BagArmCell=_RM"bag.bagArm.BagArmCell"
BagFragmentCell=_RM"bag.bagArm.BagFragmentCell"_B(_M,"ctor",6040,"initLayout",8296)function change_bt(a)if g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_101,false)then a.bt_joss:setVisible(true)a.bt_add:setPositionX(a._bt_add_posX)a.bt_refinery:setPositionX(
a._bt_refinery_posX)a.bt_cell:setPositionX(a._bt_cell_posX)a.bt_compose:setPositionX(a._bt_compose_posX)else a.bt_joss:setVisible(
false)a.bt_add:setPositionX(a._bt_add_posX+60)a.bt_refinery:setPositionX(a._bt_refinery_posX+60)a.bt_cell:setPositionX(a._bt_cell_posX
+60)a.bt_compose:setPositionX(a._bt_compose_posX+60)end end _B(_M,"createTabEvent",6835,"createTabSound",6068)function
initOthers(a)a._resourcesUI=ResourcesFreeCombineUI:new()a:addChild(a._resourcesUI)a._resourcesUI:regInfo({g.priceTypeConst.TOWER_COIN,
g.priceTypeConst.EXECUTION,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})end _B(_M,"onButtonCompose",6662,
"initListView",5985,"regNote",2421,"removeNote",1767,"initBtnInfo",7702,"changeSelectedBt",4165,"updateGridStatus",7121,
"updateRedPoint",6861)function onBtnCallback(a)local b=a.tabButtons.currentBtn:getTag()if b==BagConsts.BUTTONFRAGMENT
then a.panel_openGrid:setVisible(false)a.bt_refinery:setVisible(false)a.bt_cell:setVisible(true)a.bt_add:setVisible(
false)a.listview:setVisible(false)a.listview2:setVisible(true)a.bt_compose:setVisible(a.proxy:isOpenQuickComposeArm())
else a.panel_openGrid:setVisible(true)a.bt_cell:setVisible(false)a.bt_refinery:setVisible(true)a.bt_add:setVisible(true)
a.listview:setVisible(true)a.listview2:setVisible(false)a.bt_compose:setVisible(false)end a:updateRedPoint()if b==
BagConsts.BUTTONEQUIP and a.armFlag then a._listViewAdapter:resetData(a:updateData())a.armFlag=false a:_startMotion()
elseif b==BagConsts.BUTTONFRAGMENT and a.armFragmentFlag then a._listViewAdapter2:resetData(a:updateData())a.armFragmentFlag
=false a:_startMotion()else a:updateData()end end _B(_M,"update_Items",6501,"dispose",4746,"getName",357)end)_R(
"game/modules/bag/bagArm/BagArmProxy",function(...)module(...,_SM"bag.BaseBagProxy",_PS)_M=getfenv(1)RaffleConst=_RC
"RaffleConst"_B(_M,"ins",3539,"composeArm",4820)onComposeArm=_onComposeSingle function composeArmMethodName(a)return g.netConst.CS_BAG_COMPOSE_ARM
end isOpenQuickComposeArm=_isOpenQuickComposeMulti function quickComposeArm(a,b)if a:isOpenQuickComposeArm()==false or g.mainData.bagData:bagIsFullByBagType(
g.bagConsts.BAG_ARM)then return end g.network:sendMsg("exchange.quickComposeArm",function(b,c)a:onQuickComposeArm(b,c)
end,{b})end onQuickComposeArm=_onQuickComposeMulti end)_R("game/modules/bag/bagArm/BagFragmentCell",function(...)module(
...,_SM"bag.BaseBagFragmentCell",_PS)BagArmProxy=_RM"bag.bagArm.BagArmProxy"_proxyField="BagArmProxy"_uiName=
"UI_Bag_ArmFragmentCell"_btnStrokeColor={0x82,0x3d,0x0f}_composeDataField="armData"_bagTypeKey="BAG_ARM"_composeMethod=
"composeArm"end)_R("game/modules/bag/bagAwake/BagAwakeCell",function(...)module(...,_SU"BaseListViewCell",_PS)ArmConst=
_RC"ArmConst"BaseItemIcon=_RS"itemIcon.BaseItemIcon"_B(_M,"ctor",7078,"setData",7669,"addAttrPanel",3691,"addItemIcon",
7349,"iconSelected",4522,"clearAttrPanel",1548,"createAttribute",7910,"createLabel",7808,"setSelected",2,
"cancelSelected",2)end)_R("game/modules/bag/bagAwake/BagAwakeFragmentCell",function(...)module(...,_SM
"bag.BaseBagFragmentCell",_PS)BagAwakeProxy=_RM"bag.bagAwake.BagAwakeProxy"_proxyField="BagAwakeProxy"_uiName=
"UI_privateTreasure_fragmentCell"_titleOffsetY=1 _composeDataField="awakeData"_bagTypeKey="BAG_AWAKE"_checkGridRoom=true
_composeMethod="composeAwake"end)_R("game/modules/bag/bagAwake/BagAwakePanel",function(...)module(...,_SM
"bag.BaseBagPanel",_PS)BagAwakeProxy=_RM"bag.bagAwake.BagAwakeProxy"BagAwakeCell=_RM"bag.bagAwake.BagAwakeCell"
BagAwakeFragmentCell=_RM"bag.bagAwake.BagAwakeFragmentCell"_B(_M,"ctor",6041,"initLayout",8231,"createTabEvent",6423,
"createTabSound",5611)function initOthers(a)a._resourcesUI=ResourcesFreeCombineUI:new()a:addChild(a._resourcesUI)a._resourcesUI:regInfo({
g.priceTypeConst.REBEL_COIN,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})end _B(_M,"onButtonCompose",7648,
"initListView",5986,"regNote",2421,"removeNote",3570,"initBtnInfo",7701,"changeSelectedBt",4164,"updateGridStatus",7120,
"updateRedPoint",6860)function onBtnCallback(a)local b=a.tabButtons.currentBtn:getTag()if b==BagConsts.BUTTONAWAKEFRAGMENT
then a.panel_openGrid:setVisible(false)a.bt_refinery:setVisible(false)a.bt_cell:setVisible(true)a.bt_add:setVisible(
false)a.listview:setVisible(false)a.listview2:setVisible(true)a.bt_compose:setVisible(a.proxy:isOpenQuickCompose())else
a.panel_openGrid:setVisible(true)a.bt_refinery:setVisible(true)a.bt_cell:setVisible(false)a.bt_add:setVisible(true)a.listview:setVisible(
true)a.listview2:setVisible(false)a.bt_compose:setVisible(false)a:updateGridStatus()end a.proxy.currentSelectedCellId=
nil a.proxy.currentSelectedCell=nil a:updateData()a:updateRedPoint()if b==BagConsts.BUTTONAWAKE and a.awakeFlag then a._listViewAdapter:resetData(
a:updateData())a.awakeFlag=false a:_startMotion()elseif b==BagConsts.BUTTONAWAKEFRAGMENT and a.awakeFragmentFlag then a._listViewAdapter2:resetData(
a:updateData())a.awakeFragmentFlag=false a:_startMotion()end end _B(_M,"update_Items",6500,"dispose",6100,"getName",358)
end)_R("game/modules/bag/bagAwake/BagAwakeProxy",function(...)module(...,_SM"bag.BaseBagProxy",_PS)_M=getfenv(1)
_quickComposeRpc="exchange.quickComposeAwake"RaffleConst=_RC"RaffleConst"_B(_M,"ins",3539)function composeAwake(a,b,c,d)
g.network:sendMsg(a:composeAwakeMethodName(),function(b,c)a:onComposeAwake(b,c,d)end,{b,c})end onComposeAwake=
_onComposeSingle function composeAwakeMethodName(a)return g.netConst.CS_BAG_COMPOSE_AWAKE end isOpenQuickCompose=
_isOpenQuickComposeMulti function quickCompose(a,b)if a:isOpenQuickCompose()==false or g.mainData.bagData:bagIsFullByBagType(
g.bagConsts.BAG_AWAKE)then return end g.network:sendMsg(a._quickComposeRpc,function(b,c)a:onQuickCompose(b,c)end,{b})end
onQuickCompose=_onQuickComposeMulti end)_R("game/modules/bag/bagGod/BagGodCell",function(...)module(...,_SU
"BaseListViewCell",_PS)BaseItemIcon=_RS"itemIcon.BaseItemIcon"_B(_M,"ctor",7077,"setData",7765,"addAttrPanel",3821,
"addItemIcon",6985,"iconSelected",4523,"clearAttrPanel",1548,"createAttribute",8002,"createLabel",7788,"setSelected",2,
"cancelSelected",2)end)_R("game/modules/bag/bagGod/BagGodFragmentCell",function(...)module(...,_SM
"bag.BaseBagFragmentCell",_PS)BagGodProxy=_RM"bag.bagGod.BagGodProxy"_proxyField="BagGodProxy"_uiName=
"UI_Bag_GodarmFragmentCell"_titleOffsetY=1 _composeDataField="godData"_bagTypeKey="BAG_GOD"_composeMethod="composeGod"
_attachIconToImg=true end)_R("game/modules/bag/bagGod/BagGodPanel",function(...)module(...,_SM"bag.BaseBagPanel",_PS)
BagGodProxy=_RM"bag.bagGod.BagGodProxy"BagGodCell=_RM"bag.bagGod.BagGodCell"BagGodFragmentCell=_RM
"bag.bagGod.BagGodFragmentCell"_B(_M,"ctor",6042)function initLayout(a)a.panel=g.baseJsonUI:new("UI_Bag_GodarmPannel")a.listview
=a.panel:getUIByName("ListView_show")a.listview2=a.panel:getUIByName("ListView_show1")a.btnGod=a.panel:getUIByName(
"Button_godarm")a.btnGodFragment=a.panel:getUIByName("Button_godarmFragment")a.panel_openGrid=a.panel:getUIByName(
"Panel_openGrid")a.lb_limit=a.panel:getUIByName("Label_limit")a.lb_limit_has=a.panel:getUIByName("Label_limitNum1")a.lb_limit_max
=a.panel:getUIByName("Label_limitNum2")a.bt_refinery=a.panel:getUIByName("Button_refinery")a.bt_cell=a.panel:getUIByName(
"Button_sell")a.bt_add=a.panel:getUIByName("Button_addLimit")g.util.addLabelStroke(a.lb_limit,ccc3(0,0,0))g.util.addLabelStroke(
a.lb_limit_has,ccc3(0,0,0))g.util.addLabelStroke(a.lb_limit_max,ccc3(0,0,0))a.bt_refinery:enableTitleStroke(ccc3(0x5c,
0x33,0x22),1,true)a:addWidget(a.panel)a:setBlackBg()a.bt_refinery:setTitleOffsetPosition(ccp(20,0))a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())a:panelReady()end _B(_M,"createTabEvent",5896,"createTabSound",5111,
"initListView",5987,"regNote",2421,"removeNote",3570)function initOthers(a)a._resourcesUI=ResourcesFreeCombineUI:new()a:addChild(
a._resourcesUI)a._resourcesUI:regInfo({g.priceTypeConst.GODARM_COIN,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})end
_B(_M,"initBtnInfo",7703,"changeSelectedBt",4166,"updateGridStatus",7122,"updateRedPoint",6862)function onBtnCallback(a)
local b=a.tabButtons.currentBtn:getTag()if b==BagConsts.BUTTONGODFRAGMENT then a.panel_openGrid:setVisible(false)a.bt_refinery:setVisible(
false)a.bt_cell:setVisible(true)a.bt_add:setVisible(false)a.listview:setVisible(false)a.listview2:setVisible(true)else a.panel_openGrid:setVisible(
true)a.bt_refinery:setVisible(true)a.bt_cell:setVisible(false)a.bt_add:setVisible(true)a.listview:setVisible(true)a.listview2:setVisible(
false)a:updateGridStatus()end a.proxy.currentSelectedCellId=nil a.proxy.currentSelectedCell=nil a:updateData()a:updateRedPoint()
if b==BagConsts.BUTTONGOD and a.godFlag then a._listViewAdapter:resetData(a:updateData())a.godFlag=false a:_startMotion()
elseif b==BagConsts.BUTTONGODFRAGMENT and a.godFragmentFlag then a._listViewAdapter2:resetData(a:updateData())a.godFragmentFlag
=false a:_startMotion()end end _B(_M,"update_Items",6502,"dispose",5539,"getName",361)end)_R(
"game/modules/bag/bagGod/BagGodProxy",function(...)module(...,_SM"bag.BaseBagProxy",_PS)_B(_M,"ins",951,"ctor",223,
"composeGod",4821,"onComposeGod",5586,"composeGodMethodName",287)end)_R("game/modules/bag/bagGodAnimal/BagGodAnimalCell",
function(...)module(...,_SU"BaseListViewCell",_PS)BaseItemIcon=_RS"itemIcon.BaseItemIcon"GodAnimalItemIcon=_RS
"itemIcon.GodAnimalItemIcon"BagGodAnimalProxy=_RM"bag.bagGodAnimal.BagGodAnimalProxy"function ctor(a)super.ctor(a)a.proxy
=BagGodAnimalProxy:ins()a.panel=g.baseJsonUI:new("UI_mythicalAnimal_item")a.panel_attr=a.panel:getUIByName(
"Panel_attribute")a.img_icon=a.panel:getUIByName("Image_icon")a.lb_name=a.panel:getUIByName("Label_name")a.lb_level=a.panel:getUIByName(
"Label_level")a.lb_owner=a.panel:getUIByName("Label_tips")a.lb_breakLevel=a.panel:getUIByName("Label_breakLevel")a.lb_breakLevel:setVisible(
false)g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))a:addChild(a.panel)a:setSize(a.panel:getSize())end _B(_M,"setData",
7645,"addAttrPanel",3691)function addItemIcon(a,b)if a.itemIcon==nil then a.itemIcon=GodAnimalItemIcon:new()a.itemIcon:setItemInfo(
b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)a.itemIcon:setPosition(ccp(a.img_icon:getPositionX(),a.img_icon:getPositionY()))
a.itemIcon:showNewTip()a.itemIcon:showStar()a:addChild(a.itemIcon)a.itemIcon:setTouchEnabled(true)a.itemIcon:addTouchEventListener(
function(b,c)a:iconSelected(b,c)end)else a.itemIcon:removeFromParentAndCleanup(true)a.itemIcon=nil a:addItemIcon(b)end
end function iconSelected(a,b,c)if c==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
g.moduleManager.open(g.panelNameConst.godAnimalMainPanel,{item=a._data})end end _B(_M,"clearAttrPanel",1548,
"createAttribute",7910,"createLabel",7788,"setSelected",2,"cancelSelected",2)end)_R(
"game/modules/bag/bagGodAnimal/BagGodAnimalFragmentCell",function(...)module(...,_SM"bag.BaseBagFragmentCell",_PS)
BagGodAnimalProxy=_RM"bag.bagGodAnimal.BagGodAnimalProxy"_proxyField="BagGodAnimalProxy"_uiName=
"UI_mythicalAnimal_item_get"_btnStrokeColor={0x82,0x3d,0x0f}_composeDataField="godAnimalData"_bagTypeKey=
"BAG_GOD_ANIMAL"_composeMethod="composeGodAnimal"end)_R("game/modules/bag/bagGodAnimal/BagGodAnimalPanel",function(...)
module(...,_SM"bag.BaseBagPanel",_PS)BagGodAnimalProxy=_RM"bag.bagGodAnimal.BagGodAnimalProxy"BagGodAnimalCell=_RM
"bag.bagGodAnimal.BagGodAnimalCell"BagGodAnimalFragmentCell=_RM"bag.bagGodAnimal.BagGodAnimalFragmentCell"function ctor(
a,b,c)super.ctor(a,b,c)a.proxy=BagGodAnimalProxy:ins()a._index=c and c.index or 1 a:initLayout()a.godAnimalFlag=true a.godAnimalFragmentFlag
=true a.proxy:checkDataAvialable(function(...)a:dataReady()end)end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_mythicalAnimal_bag")a.listview=a.panel:getUIByName("ListView_show")a.listview2=a.panel:getUIByName("ListView_show1")
a.btnGodAnimal=a.panel:getUIByName("Button_mythicalAnimal")a.btnGodAnimalFragment=a.panel:getUIByName(
"Button_mythicalAnimal_Fragment")a.panel_openGrid=a.panel:getUIByName("Panel_openGrid")a.lb_limit=a.panel:getUIByName(
"Label_limit")a.lb_limit_has=a.panel:getUIByName("Label_limitNum1")a.lb_limit_max=a.panel:getUIByName("Label_limitNum2")
a.bt_refinery=a.panel:getUIByName("Button_refinery")a.bt_cell=a.panel:getUIByName("Button_sell")a.bt_add=a.panel:getUIByName(
"Button_addLimit")g.util.addLabelStroke(a.lb_limit,ccc3(0,0,0))g.util.addLabelStroke(a.lb_limit_has,ccc3(0,0,0))g.util.addLabelStroke(
a.lb_limit_max,ccc3(0,0,0))a.bt_refinery:enableTitleStroke(ccc3(0x5c,0x33,0x22),1,true)a:addWidget(a.panel)a:setBlackBg()
a.bt_refinery:setTitleOffsetPosition(ccp(20,0))a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())
a:panelReady()end _B(_M,"createTabEvent",5896,"createTabSound",5110)function initListView(a)a._listViewAdapter=
ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listview,BagGodAnimalCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
a._listViewAdapter2=ListViewWithBaseCellAdapter:new()a._listViewAdapter2:regUI(a.listview2,BagGodAnimalFragmentCell,135,
5,BagConsts.ROW_HAS_NUM,460,8)end _B(_M,"regNote",2421,"removeNote",1767)function initBtnInfo(a)a.btnGodAnimal:setTitleText(
lang("ui_2058"))a.btnGodAnimal:setTag(BagConsts.BUTTONGODANIMAL)a.btnGodAnimalFragment:setTitleText(lang("ui_2059"))a.btnGodAnimalFragment:setTag(
BagConsts.BUTTONGODANIMALFRAGMENT)a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,
0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local b={}b[a.btnGodAnimal]
=function()a:onBtnCallback()end b[a.btnGodAnimalFragment]=function()a:onBtnCallback()end a.tabButtons:setButtons(b)a.tabButtons:setDefaultSelect(
a.btnGodAnimal)a:updateGridStatus()end function changeSelectedBt(a)if a._index==1 then a.tabButtons:setDefaultSelect(a.btnGodAnimal)
elseif a._index==2 then a.tabButtons:setDefaultSelect(a.btnGodAnimalFragment)end end function updateGridStatus(a)local b
=a.tabButtons.currentBtn:getTag()if b==BagConsts.BUTTONGODANIMAL then local c=a.proxy:getCurrentGridNumByBagType(
BagConsts.BAG[b])local d=a.proxy:getGridMaxNum(BagConsts.BAG[b])a.lb_limit_has:setText(c)a.lb_limit_max:setText("/"..d)
if c<d then a.lb_limit_has:setColor(ccc3(0x42,0xcd,0x46))else a.lb_limit_has:setColor(ccc3(0xdc,0x37,0x37))end end end
function initOthers(a)a._resourcesUI=ResourcesFreeCombineUI:new()a:addChild(a._resourcesUI)a._resourcesUI:regInfo({g.priceTypeConst.GODANIMAL_COIN,
g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})end function updateRedPoint(a)local b=g.mainData.bagData:checkGodAnimalFragmentPoint()
if a.redIcon==nil and b then a.redIcon=a:createRedIcon()a.btnGodAnimalFragment:addChild(a.redIcon)a.redIcon:setPositionX(
a.redIcon:getPositionX()+47)a.redIcon:setPositionY(a.redIcon:getPositionY()-25)elseif a.redIcon and b==false then a.redIcon:removeFromParentAndCleanup(
true)a.redIcon=nil end end function onBtnCallback(a)local b=a.tabButtons.currentBtn:getTag()if b==BagConsts.BUTTONGODANIMALFRAGMENT
then a.panel_openGrid:setVisible(false)a.bt_refinery:setVisible(false)a.bt_cell:setVisible(true)a.bt_add:setVisible(
false)a.listview:setVisible(false)a.listview2:setVisible(true)else a.panel_openGrid:setVisible(true)a.bt_cell:setVisible(
false)a.bt_refinery:setVisible(true)a.bt_add:setVisible(true)a.listview:setVisible(true)a.listview2:setVisible(false)end
a:updateRedPoint()if b==BagConsts.BUTTONGODANIMAL and a.godAnimalFlag then a._listViewAdapter:resetData(a:updateData())a.godAnimalFlag
=false a:_startMotion()elseif b==BagConsts.BUTTONGODANIMALFRAGMENT and a.godAnimalFragmentFlag then a._listViewAdapter2:resetData(
a:updateData())a.godAnimalFragmentFlag=false a:_startMotion()else a:updateData()end end function update_Items(a)local b=
a.tabButtons.currentBtn:getTag()if b==BagConsts.BUTTONGODANIMALFRAGMENT then a._listViewAdapter2:resetData(a:updateData())
a._listViewAdapter:resetData(a.proxy:getItemTbByBagType("god_animal"))else a._listViewAdapter:resetData(a:updateData())a._listViewAdapter2:resetData(
a.proxy:getItemTbByBagType("god_animal_fragment"))end a:updateGridStatus()end function dispose(a)a.proxy:clearIsNew(8)a.godAnimalFlag
=nil a.godAnimalFragmentFlag=nil if a._listViewAdapter2 then a._listViewAdapter2:dispose()a._listViewAdapter2=nil end
super.dispose(a)end function getName(a)return g.panelNameConst.bagGodAnimalPanel end end)_R(
"game/modules/bag/bagGodAnimal/BagGodAnimalProxy",function(...)module(...,_SM"bag.BaseBagProxy",_PS)_B(_M,"ins",951,
"ctor",223)function composeGodAnimal(a,b,c,d)if g.mainData.bagData:checkGodAnimalFragmentCompositById(d)then g.alertManager:showAlert(
lang("translate_2235"),function()g.network:sendMsg(a:composeGodAnimalMethodName(),function(b,c)a:onComposeGodAnimal(b,c,
d)end,{b,c})end)return end g.network:sendMsg(a:composeGodAnimalMethodName(),function(b,c)a:onComposeGodAnimal(b,c,d)end,{
b,c})end _B(_M,"onComposeGodAnimal",5586)function composeGodAnimalMethodName(a)return g.netConst.CS_BAG_COMPOSE_GOD_ANIMAL
end end)_R("game/modules/bag/bagHeroLegend/BagHeroLegendCell",function(...)module(...,_SU"BaseListViewCell",_PS)
HeroLegendIcon=_RS"itemIcon.HeroLegendIcon"TemplateHeroLegendFullScreenTips=_RU
"fullScreenTips.TemplateHeroLegendFullScreenTips"function ctor(a)super.ctor(a)a.panel=g.baseJsonUI:new(
"UI_Bag_heroLegendCell")a.img_icon=a.panel:getUIByName("Image_icon")a.lb_name=a.panel:getUIByName("Label_name")a.label_num
=a.panel:getUIByName("Label_num")a.button_use=a.panel:getUIByName("Button_use")a.button_use:enableTitleStroke(ccc3(0x5c,
0x33,0x20),1,true)g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))a.img_icon:setVisible(false)a:addChild(a.panel)a:setSize(a.panel:getSize())
a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end function createTabEvent(a)local
b={}b["Button_use"]=function()a:onButton()end return b end _B(_M,"createTabSound",1980)function onButton(a)g.moduleManager.open(
g.panelNameConst.heroLegendItemPanel,{item=a._data})end function setData(a,b,c)super.setData(a,b,c)a._data=b a.lb_name:setText(
b.dbItem.name)a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))a:addItemIcon(b)local
d=b:getBookOpenNum()local e=#b.dbItem["activate_heroLegend"]a.label_num:setText(string.format("%s/%s",d,e))end function
addItemIcon(a,b)if a.itemIcon==nil then a.itemIcon=HeroLegendIcon:new()a.itemIcon:setItemInfo(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
a.itemIcon:setPosition(ccp(a.img_icon:getPositionX(),a.img_icon:getPositionY()))a.itemIcon:showNewTip()a:addChild(a.itemIcon)
g.fullScreenTipsManager:regNode(a.itemIcon,g.fullScreenTipsManager.HERO_LEGEND_ITEM,{item=b})else a.itemIcon:removeFromParentAndCleanup(
true)a.itemIcon=nil a:addItemIcon(b)end end _B(_M,"setSelected",2,"cancelSelected",2)end)_R(
"game/modules/bag/bagHeroLegend/BagHeroLegendFragmentCell",function(...)module(...,_SM"bag.BaseBagFragmentCell",_PS)
BagHeroLegendProxy=_RM"bag.bagHeroLegend.BagHeroLegendProxy"HeroLegendFragmentIcon=_RS"itemIcon.HeroLegendFragmentIcon"
_proxyField="BagHeroLegendProxy"_uiName="UI_Bag_petFragmentCell"_hideIconImg=true _titleOffsetY=1 _composeDataField=
"composit_record"_composeMethod="composeHeroLegend"function addItemIcon(a,b)if a.itemIcon==nil then a.itemIcon=a.HeroLegendFragmentIcon:new()
a.itemIcon:setItemInfo(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)a.itemIcon:setPosition(ccp(a.img_icon:getPositionX(),
a.img_icon:getPositionY()))a.itemIcon:showNewTip()a:addChild(a.itemIcon)g.fullScreenTipsManager:regNode(a.itemIcon,g.fullScreenTipsManager.HERO_LEGEND_ITEM,{
item=b})else a.itemIcon:removeFromParentAndCleanup(true)a.itemIcon=nil a:addItemIcon(b)end end end)_R(
"game/modules/bag/bagHeroLegend/BagHeroLegendPanel",function(...)module(...,_SM"bag.BaseBagPanel",_PS)BagHeroLegendProxy
=_RM"bag.bagHeroLegend.BagHeroLegendProxy"BagHeroLegendCell=_RM"bag.bagHeroLegend.BagHeroLegendCell"
BagHeroLegendFragmentCell=_RM"bag.bagHeroLegend.BagHeroLegendFragmentCell"function ctor(a,b,c)super.ctor(a,b,c)a.proxy=
BagHeroLegendProxy:ins()a._index=c and c.index or 1 a.heroLegendFlag=true a.heroLegendFragmentFlag=true a:initLayout()a.proxy:checkDataAvialable(
function(...)a:dataReady()end)end function initLayout(a)a.panel=g.baseJsonUI:new("UI_Bag_petPanel")a.listview=a.panel:getUIByName(
"ListView_show")a.listview2=a.panel:getUIByName("ListView_show1")a.btnPet=a.panel:getUIByName("Button_pet")a.btnPetFragment
=a.panel:getUIByName("Button_petFragment")a.panel_openGrid=a.panel:getUIByName("Panel_openGrid")a.lb_limit=a.panel:getUIByName(
"Label_limit")a.lb_limit_has=a.panel:getUIByName("Label_limitNum1")a.lb_limit_max=a.panel:getUIByName("Label_limitNum2")
a.bt_refinery=a.panel:getUIByName("Button_refinery")a.bt_sell=a.panel:getUIByName("Button_sell")a.bt_add=a.panel:getUIByName(
"Button_addLimit")a.img_name=a.panel:getUIByName("Image_name")a.img_name:loadTexture(
"jsonUI/publicSource/word/public_word_zhuanji.png")a.lb_limit:setVisible(false)a.lb_limit_has:setVisible(false)a.lb_limit_max:setVisible(
false)a:addWidget(a.panel)a:setBlackBg()a.bt_refinery:setTitleOffsetPosition(ccp(20,0))a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())a:panelReady()end function createTabEvent(a)local b={}b["Button_exit"]=
function()a:close()end b["Button_sell"]=function()a:refinery()end return b end function createTabSound(a)local b={}b[
"Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_sell"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function initOthers(a)a._resourcesUI=ResourcesFreeCombineUI:new()a:addChild(a._resourcesUI)a._resourcesUI:regInfo({g.priceTypeConst.GOLD,
g.priceTypeConst.COPPER,g.priceTypeConst.HERO_LEGEND_COIN})end function refinery(a)local b=a.tabButtons.currentBtn:getTag()
if b==BagConsts.BUTTONHEROLEGEND then if#a.proxy:getSalesItems()>0 then g.moduleManager.open(g.panelNameConst.bagFragmentSellPanel,{
index=BagConsts.BUTTONHEROLEGEND})else g.alertSuspend:showAlert(lang("zyl_bag_1"))end else if#a.proxy:getSalesFragments()
>0 then g.moduleManager.open(g.panelNameConst.bagFragmentSellPanel,{index=BagConsts.BUTTONHEROLEGENDFRAGMENT})else g.alertSuspend:showAlert(
lang("zyl_bag_1"))end end end function initListView(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(
a.listview,BagHeroLegendCell,135,5,BagConsts.ROW_HAS_NUM,460,8)a._listViewAdapter2=ListViewWithBaseCellAdapter:new()a._listViewAdapter2:regUI(
a.listview2,BagHeroLegendFragmentCell,135,5,BagConsts.ROW_HAS_NUM,460,8)end _B(_M,"regNote",226,"removeNote",227)
function initBtnInfo(a)a.btnPet:setTitleText(lang("translate_1315"))a.btnPet:setTag(BagConsts.BUTTONHEROLEGEND)a.btnPetFragment:setTitleText(
lang("translate_1316"))a.btnPetFragment:setTag(BagConsts.BUTTONHEROLEGENDFRAGMENT)a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(
ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()
local b={}b[a.btnPet]=function()a:onBtnCallback()end b[a.btnPetFragment]=function()a:onBtnCallback()end a.tabButtons:setButtons(
b)a.tabButtons:setDefaultSelect(a.btnPet)a:updateGridStatus()end _B(_M,"changeSelectedBt",4167)function updateRedPoint(a)
local b=g.mainData.bagData:checkHeroLegendFragmentPoint()if a.redIcon==nil and b then a.redIcon=a:createRedIcon()a.btnPetFragment:addChild(
a.redIcon)a.redIcon:setPositionX(a.redIcon:getPositionX()+47)a.redIcon:setPositionY(a.redIcon:getPositionY()-25)elseif a.redIcon
and b==false then a.redIcon:removeFromParentAndCleanup(true)a.redIcon=nil end end function onBtnCallback(a)local b=a.tabButtons.currentBtn:getTag()
a.panel_openGrid:setVisible(false)a.bt_refinery:setVisible(false)a.bt_sell:setVisible(true)a.bt_add:setVisible(false)if
b==BagConsts.BUTTONHEROLEGENDFRAGMENT then a.listview:setVisible(false)a.listview2:setVisible(true)else a.panel_openGrid:setVisible(
false)a.listview:setVisible(true)a.listview2:setVisible(false)a:updateGridStatus()end a.proxy.currentSelectedCellId=nil
a.proxy.currentSelectedCell=nil a:updateData()a:updateRedPoint()if b==BagConsts.BUTTONHEROLEGEND and a.heroLegendFlag
then a._listViewAdapter:resetData(a:updateData())a.heroLegendFlag=false a:_startMotion()elseif b==BagConsts.BUTTONHEROLEGENDFRAGMENT
and a.heroLegendFragmentFlag then a._listViewAdapter2:resetData(a:updateData())a.heroLegendFragmentFlag=false a:_startMotion()
end end function update_Items(a)if a.tabButtons and a.tabButtons.currentBtn then local b=a.tabButtons.currentBtn:getTag()
if b==BagConsts.BUTTONHEROLEGENDFRAGMENT then a._listViewAdapter2:resetData(a:updateData())a._listViewAdapter:resetData(
a.proxy:getItemTbByBagType("hero_legend"))else a._listViewAdapter:resetData(a:updateData())a._listViewAdapter2:resetData(
a.proxy:getItemTbByBagType("hero_legend_fragment"))end a:updateGridStatus()end end function dispose(a)a.proxy.currentSelectedCellId
=nil a.proxy.currentSelectedCell=nil a.proxy:clearIsNew(9)a.heroLegendFlag=nil a.heroLegendFragmentFlag=nil if a._listViewAdapter2
then a._listViewAdapter2:dispose()a._listViewAdapter2=nil end super.dispose(a)end function getName(a)return g.panelNameConst.bagHeroLegendPanel
end end)_R("game/modules/bag/bagHeroLegend/BagHeroLegendProxy",function(...)module(...,_SM"bag.BaseBagProxy",_PS)_B(_M,
"ins",951)function composeHeroLegend(a,b,c,d)g.network:sendMsg("exchange.composeHeroLegend",function(b,c)a:onComposeHeroLegend(
b,c,d)end,{b,c})end _B(_M,"onComposeHeroLegend",4734)function getSalesItems(a)local b={}for c,d in pairs(g.mainData.bagData.bagHeroLegendMap)
do if d.dbItem.sell and d.dbItem.sell==1 then table.insert(b,d)end end return b end function getSalesFragments(a)local b
={}for c,d in pairs(g.mainData.bagData.bagHeroLegendFragmentMap)do if d.dbItem.sell and d.dbItem.sell==1 then table.insert(
b,d)end end return b end end)_R("game/modules/bag/bagItem/BagItemCell",function()return function(...)module(...,seeall(
"ui.BaseListViewCell"),package.seeall)BagItemProxy=require("game.modules.bag.bagItem.BagItemProxy")LessTimeLabelAdapter=
require("ui.LessTimeLabelAdapter")function ctor(self)super.ctor(self)self.proxy=BagItemProxy:ins()self.panel=g.baseJsonUI:new(
"UI_Bag_ItemCell")self.bt=self.panel:getUIByName("Button_use")self.lb_name=self.panel:getUIByName("Label_name")self.lb_info
=self.panel:getUIByName("Label_describe")self.img_icon=self.panel:getUIByName("Image_icon")self.lb_time=self.panel:getUIByName(
"Label_time")self.lb_time_num=self.panel:getUIByName("Label_time_num")self.time_LblAdapter=LessTimeLabelAdapter:new()
self.time_LblAdapter:regInfo(self.lb_time_num,self._lessTimerChangeFunc1,self,self._lessTimerComplete1,self)self.bt:enableTitleStroke(
ccc3(0x5c,0x33,0x20),1,true)g.util.addLabelStroke(self.lb_name,ccc3(0,0,0))g.util.addLabelStroke(self.lb_time,ccc3(0,0,0))
g.util.addLabelStroke(self.lb_time_num,ccc3(0,0,0))self:addChild(self.panel)self:setSize(self.panel:getSize())self.panel:addTouchBeginSoundMap(
self:createTabSound())self.panel:addEvent(self:createTabEvent())self.bt:setTitleOffsetY(1)end function createTabEvent(
self)local tab={}tab["Button_use"]=function()self:selected()end return tab end function createTabSound(self)local tab={}
tab["Button_use"]=g.soundConst.SOUND_UI_NORMAL_CLICK return tab end function selected(self)if self._data.dbItem.link_target_id
then g.linkTargetManager:linkById(self._data.dbItem.link_target_id,self._data.dbItem.link_target_data)sendNotification(g.noteConst.BAG_CLOSE)
return end if self._data.tempItemType==g.itemConsts.ITEM_TYPE_DIRECT then if self:checkBagIsFullByTable(self._data.dbItem.use_bag_ids)
then return end if self._data.dbItem.level and self._data.dbItem.user_level_max then if g.mainData.userdata.level<self._data.dbItem.level
or g.mainData.userdata.level>=self._data.dbItem.user_level_max then if self._data.dbItem.use_max_type==g.bagConsts.USEMAXTYPE.EXP
then g.alertSuspend:showAlert(string.format(lang("translate_3146"),self._data.dbItem.level,(self._data.dbItem.user_level_max
-1)))return end end end if self._data.dbItem.level then if g.mainData.userdata.level<self._data.dbItem.level then g.alertSuspend:showAlert(
string.format(lang("zyl_bag_11"),self._data.dbItem.level))return end end if self._data.dbItem.user_level_max then if g.mainData.userdata.level
>=self._data.dbItem.user_level_max then g.alertSuspend:showAlert(string.format(lang("translate_3147"),self._data.dbItem.user_level_max))
return end end local daily_limit=self._data.dbItem.daily_limit if daily_limit and(g.mainData.bagData.daily_use[self._data.templateId]
or 0)>=daily_limit then g.alertSuspend:showAlert(string.format(lang("translate_2204"),daily_limit))return end if self:checkIsDelay(
self._data)then return end if self.proxy:checkIsExpire(self._data)then g.alertSuspend:showAlert(lang("translate_2713"))
return end if#self._data.dbItem.choose<1 then if self._data.num>1 and(not self._data.dbItem.limit_use)then g.moduleManager.open(
g.panelNameConst.baseItemBatchUsePanel,{data=self._data,cb=function(currentNum)local callback=function()g.moduleManager.close(
g.panelNameConst.baseItemBatchUsePanel)end self.proxy:useGoods(self._data.id,currentNum,{},true,callback,self._data.dbItem.new_year_id)
end,calcuUseMax=function()return self.proxy:calcuUseMax(self._data.dbItem)end})else local daily_limit=self._data.dbItem.daily_limit
local callback=nil local daily_use=g.mainData.bagData.daily_use local tid=self._data.templateId if daily_limit then
callback=function()daily_use[tid]=(daily_use[tid]or 0)+1 end end self.proxy:useGoods(self._data.id,1,{},nil,callback,
self._data.dbItem.new_year_id)end else g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=self._data.dbItem.choose,
id=self._data.id,num=self._data.num,select_max_num=self._data.dbItem.select_max_num})end elseif self._data.tempItemType
==g.itemConsts.ITEM_TYPE_RANDGIFT then if self:checkIsDelay(self._data)then return end if self:checkBagIsFullByTable(
self._data.dbItem.use_bag_ids)==false and self:randGiftUseLevel(self._data.dbItem.use_level_min,self._data.dbItem.use_level_max)
and self:checkRequireIds(self._data.dbItem.require_ids)then if self._data.num>1 then g.moduleManager.open(g.panelNameConst.baseItemBatchUsePanel,{
data=self._data,use_max=100000,cb=function(currentNum)local callback=function()g.moduleManager.close(g.panelNameConst.baseItemBatchUsePanel)
end self.proxy:useGoods(self._data.id,currentNum,{},true,callback)end})else self.proxy:useGoods(self._data.id,1,{})end
end elseif self._data.tempItemType==g.itemConsts.ITEM_TYPE_NORMAL then if self._data.dbItem.type==g.itemConsts.NORMAL_ENVELOPE
then g.moduleManager.open(g.panelNameConst.envelopeSendPanel,self._data)else g.linkTargetManager:linkById(self._data.dbItem.link_target_id,
self._data.dbItem.link_target_data)end elseif self._data.tempItemType==g.itemConsts.ITEM_TYPE_GODARM_GEM then if not g.mainData.userdata.godArm_close
then g.moduleManager.open(g.panelNameConst.godArmGoldStoneComposePanel,{self._data.dbItem["id"]})end elseif self._data.tempItemType
==g.itemConsts.ITEM_TYPE_PILL then end end function checkIsDelay(self,data)local delay=false if data.dbItem["delay_day"]
and data.dbItem["delay_day"]>0 then local time=g.timeManager:getServerTime()if(math.floor((time+3600*8)/(60*60*24))-math.floor((
data.time+3600*8)/(60*60*24)))>=data.dbItem["delay_day"]then delay=false else delay=true g.alertSuspend:showAlert(string.format(
lang("translate_975"),self:getDelayStr(data.time,data.dbItem["delay_day"])))end end return delay end function
getDelayStr(self,create_time,delay_day)local time=(math.floor((create_time+3600*8)/(60*60*24))+delay_day)*60*60*24
return string.format("%s",os.date(lang("translate_976"),time))end function randGiftUseLevel(self,minLevel,maxLevel)local
level=g.mainData.userdata.level if level<minLevel then g.alertSuspend:showAlert(string.format(lang("zyl_bag_11"),
minLevel))return false elseif level>maxLevel then g.alertSuspend:showAlert(string.format(lang("zyl_bag_12"),maxLevel))
return false else return true end end function checkBagIsFullByTable(self,tb)if#tb then return g.mainData.bagData:bagIsFullByBagTb(
tb)else return false end end function checkRequireIds(self,tb)if#tb<=0 then return true end for _,value in ipairs(tb)do
local require_id=value[1]local require_num=value[2]local bag_has=g.mainData.bagData:getNumByTempId(require_id)if bag_has
>=require_num then return true else local name=g.itemFactory:getRecord(require_id).name g.alertSuspend:showAlert(string.format(
lang("zyl_bag_13"),name,require_num))return false end end end function setData(self,data,index)super.setData(self,data,
index)self._data=data self.lb_name:setScale(1.0)self.lb_name:setText(data.dbItem.name or"")if self.lb_name.getContentSize
then local nw=self.lb_name:getContentSize().width if nw>270 then self.lb_name:setScale(270/nw)end end local desc=
tostring(data.dbItem.function_des or"")if#desc>88 then local cut=85 while cut>1 and(string.byte(desc,cut+1)or 0)>=128
and(string.byte(desc,cut+1)or 0)<192 do cut=cut-1 end desc=string.sub(desc,1,cut).."..."end self.lb_info:setScale(1.0)
self.lb_info:setText(desc)if self.lb_info.getContentSize then local isz=self.lb_info:getContentSize()local sx=(isz.width
>195)and(195/isz.width)or 1.0 local sy=(isz.height>72)and(72/isz.height)or 1.0 local s=math.min(sx,sy)if s<1.0 then self.lb_info:setScale(
s)end end self.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(data.dbItem.quality)))if self._data.dbItem.link_target_id
or self._data.tempItemType==g.itemConsts.ITEM_TYPE_DIRECT or self._data.tempItemType==g.itemConsts.ITEM_TYPE_RANDGIFT or
self._data.tempItemType==g.itemConsts.ITEM_TYPE_GODARM_GEM then self.bt:setVisible(true)else self.bt:setVisible(false)
end if self._data.tempItemType==g.itemConsts.ITEM_TYPE_NORMAL then if self._data.dbItem.type==g.itemConsts.NORMAL_ENVELOPE
then self.bt:setVisible(true)end end if self._data.dbItem.use_icon_text==nil then self.bt:setTitleText(lang("zyl_bag_14"))
else self.bt:setTitleText(self._data.dbItem.use_icon_text)end self:addItemIcon(data)if data["text"]["expire_time"]then
self.lb_time:setVisible(true)self.lb_time_num:setVisible(true)local over_time=data["text"]["expire_time"]-g.timeManager:getServerTime()
if over_time>0 then self.time_LblAdapter:setLessTime(over_time)else self.lb_time_num:setText(lang("translate_2714"))end
elseif data.time and data.dbItem.time then self.lb_time:setVisible(true)self.lb_time_num:setVisible(true)local over_time
=data.time+data.dbItem.time-g.timeManager:getServerTime()if over_time>0 then self.time_LblAdapter:setLessTime(over_time)
else self.lb_time_num:setText(lang("translate_2714"))end else self.lb_time:setVisible(false)self.lb_time_num:setVisible(
false)end end function addItemIcon(self,itemInfo)if self.itemIcon==nil then self.itemIcon=g.priceIconFactory:createIconById(
g.priceTypeConst.ITEM,itemInfo.templateId,1,g.priceTypeConst.TYPE_5,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,
false,g.soundConst.SOUND_CHAT_SEND_BTN)self.itemIcon:setItemInfo(itemInfo,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
self.itemIcon:showNewTip()self.img_icon:addChild(self.itemIcon)else self.itemIcon:removeFromParentAndCleanup(true)self.itemIcon
=nil self:addItemIcon(itemInfo)end end function setSelected(self)end function cancelSelected(self)end function
_lessTimerChangeFunc1(self,sec)if sec>0 then return string.format("%s",g.timeUtil:getDayTimeStringBySecond(sec))else
return lang("translate_2714")end end function _lessTimerComplete1(self)if self.time_LblAdapter then self.time_LblAdapter:dispose()
self.time_LblAdapter=nil end end function dispose(self)if self.time_LblAdapter then self.time_LblAdapter:dispose()self.time_LblAdapter
=nil end super.dispose(self)end end end,true)_R("game/modules/bag/bagItem/BagItemFragmentCell",function(...)module(...,
_SM"bag.BaseBagFragmentCell",_PS)BagItemProxy=_RM"bag.bagItem.BagItemProxy"_proxyField="BagItemProxy"_uiName=
"UI_Bag_ArmFragmentCell"_btnStrokeColor={0x82,0x3d,0x0f}_fragCountField="composite_number"_composeAfterRecord=true
_composeMethod="composeItem"_compositIdField="composite_after"end)_R("game/modules/bag/bagItem/BagItemPanel",function(
...)module(...,_SM"bag.BaseBagPanel",_PS)BagItemProxy=_RM"bag.bagItem.BagItemProxy"BagItemCell=_RM
"bag.bagItem.BagItemCell"BagItemFragmentCell=_RM"bag.bagItem.BagItemFragmentCell"_B(_M,"ctor",5021)function initLayout(a)
a.panel=g.baseJsonUI:new("UI_Bag_ItemPanel")a.listview=a.panel:getUIByName("ListView_show")a.btnItem=a.panel:getUIByName(
"Button_item")a:addWidget(a.panel)a:setBlackBg()a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())
a:panelReady()g.stat.sendStat(g.pointConst.POINT_BAG_ITEM)end _B(_M,"initListView",4974)function initOthers(a)a._resourcesUI
=ResourcesFreeCombineUI:new()a:addChild(a._resourcesUI)a._resourcesUI:regInfo({g.priceTypeConst.EXECUTION,g.priceTypeConst.COPPER,
g.priceTypeConst.GOLD})end _B(_M,"cellCreater",6136,"initBtnInfo",7294)function createTabEvent(a)local b={}b[
"Button_back"]=function()a:close()end b["Button_sale"]=function()a:refinery()end return b end function createTabSound(a)
local b={}b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_sale"]=g.soundConst.SOUND_UI_NORMAL_CLICK return
b end function onBtnCallback(a)a:update_Items()a:_startMotion()end _B(_M,"regNote",2422,"removeNote",1768,
"onChooseItemCellCallBack",4801,"dispose",1403,"getName",363)end)_R("game/modules/bag/bagItem/BagItemProxy",function(...)
module(...,_SM"bag.BaseBagProxy",_PS)ActNewYearProxy=_RM"actNewYear.ActNewYearProxy"_B(_M,"ins",951,"ctor",223,
"useGoods",5492)function onUseGoods(a,b,c,d,e,f)local h={}for i,j in pairs(b)do if"hero"==i then g.moduleManager.open(g.panelNameConst.gainSignalItemShowPanel,
g.util:parseDropsToTable(b))if e then e()end return elseif"execution"==i or"energy"==i or"master_exp"==i then
AudioEngine.playEffectByID(g.soundConst.SOUND_GAIN)g.rewardManager:addRewardsByFixTb(g.util:parseDropsToTable(b),true)if
e then e()end return elseif"recharge_count"==i then AudioEngine.playEffectByID(g.soundConst.SOUND_GAIN)sendNotification(
g.noteConst.NOTE_RECHARGE_ACCUM,{num=j})g.alertSuspend:showAlert(lang("zyl_bag_15")..j..g.databaseManager.priceIconReader:getName(
g.priceTypeConst.RECHARGE_ACCUM))if e then e()end return else if"newYearGift"==i then g.rewardManager:addRewardsByFixTb(
j,false)h=j local ny=g.mainData.activityData:getNewYearData()if type(ny)=="table"then ny["recive_info"]=ny["recive_info"]or{}ny["recive_info"][tostring(f)]=true end local k=ActNewYearProxy:ins()k:initCurNum()
k:getRpState()end end end local l=a:itemShow(g.util:parseDropsToTable(b))if#h>0 then for m,n in ipairs(h)do table.insert(
l,n)end g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,l)else g.moduleManager.open(g.panelNameConst.gainItemListInfoSpecialPanel,{
id=4,items=l})end g.rewardManager:addRewardsByFixTb(g.util:parseDropsToTable(b),false)AudioEngine.playEffectByID(g.soundConst.SOUND_GAIN)
if e then e()end end _B(_M,"itemShow",7750)function useGoodsmethodName(a)return g.netConst.CS_BAG_USE_ITEM end _B(_M,
"composeItem",4823,"onComposeItem",4734)function composeItemMethodName(a)return"exchange.composeNormal"end _B(_M,
"checkIsExpire",3742)function calcuUseMax(a,b)local c=100000 if b.use_max_type==g.bagConsts.USEMAXTYPE.EXP then local d=g.databaseManager.levelUpExpReader
local e=d:getTotalExpByIdAndLevel(1,b.user_level_max)local f=g.mainData.herosData:getMajorHeroInfo()local h,i,j=f:getExpInfo()
local k=d:getTotalExpByIdAndLevel(1,h)+i local l=e-k c=math.ceil(l/b.count)end return c end end)_R(
"game/modules/bag/bagPet/BagPetCell",function(...)module(...,_SU"BaseListViewCell",_PS)PetItemIcon=_RS
"itemIcon.PetItemIcon"_B(_M,"ctor",7417,"setData",7619,"addAttrPanel",3691,"addItemIcon",7429,"iconSelected",4815,
"clearAttrPanel",1548,"createAttribute",7910,"createLabel",7787,"setSelected",2,"cancelSelected",2)end)_R(
"game/modules/bag/bagPet/BagPetFragmentCell",function(...)module(...,_SM"bag.BaseBagFragmentCell",_PS)BagPetProxy=_RM
"bag.bagPet.BagPetProxy"_proxyField="BagPetProxy"_uiName="UI_Bag_petFragmentCell"_titleOffsetY=1 _numPosOffset={15,-2}
_composeDataField="petData"_bagTypeKey="BAG_PET"_composeMethod="composePet"end)_R("game/modules/bag/bagPet/BagPetPanel",
function(...)module(...,_SM"bag.BaseBagPanel",_PS)BagPetProxy=_RM"bag.bagPet.BagPetProxy"BagPetCell=_RM
"bag.bagPet.BagPetCell"BagPetFragmentCell=_RM"bag.bagPet.BagPetFragmentCell"_B(_M,"ctor",6043,"initLayout",8182,
"createTabEvent",5896,"createTabSound",5111,"initListView",5988,"regNote",2421,"removeNote",3570,"initBtnInfo",7704)
function initOthers(a)a._resourcesUI=ResourcesFreeCombineUI:new()a:addChild(a._resourcesUI)a._resourcesUI:regInfo({g.priceTypeConst.PET_COIN,
g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})end _B(_M,"changeSelectedBt",4167,"updateGridStatus",7123,
"updateRedPoint",6863,"onBtnCallback",7988,"update_Items",6503,"dispose",5538,"getName",364)end)_R(
"game/modules/bag/bagPet/BagPetProxy",function(...)module(...,_SM"bag.BaseBagProxy",_PS)_B(_M,"ins",951,"ctor",223,
"composePet",4824,"onComposePet",5586,"composePetMethodName",289)end)_R("game/modules/bag/bagSoul/BagSoulCell",function(
...)module(...,_SU"BaseListViewCell",_PS)BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"BagSoulProxy=_RM
"bag.bagSoul.BagSoulProxy"BagHeroStatusBar=_RM"bag.components.bagHeroStatusBar.BagHeroStatusBar"function ctor(a)super.ctor(
a)a.proxy=BagSoulProxy:ins()a.panel=g.baseJsonUI:new("UI_Bag_heroCell")a.panel_attr=a.panel:getUIByName("Panel_talent")a.lb_attr
=a.panel:getUIByName("Label_talentNum")a.lb_level=a.panel:getUIByName("Label_level")a.lb_name=a.panel:getUIByName(
"Label_name")a.img_icon=a.panel:getUIByName("Image_icon")a.img_status=a.panel:getUIByName("Image_inTeam")g.util.addLabelStroke(
a.lb_name,ccc3(0,0,0))a:addChild(a.panel)a:setSize(a.panel:getSize())a.selected=false end function createTabEvent(a)
local b={}b["Image_grow"]=function()a:changeBtn();end return b end _B(_M,"changeBtn",6819,"resetSelectedCell",4332,
"resetCell",4044)function setData(a,b,c)super.setData(a,b,c)a._data=b a.lb_name:setText(string.format("%s%s",b:getName(),(
b.evolve_level>0)and"+"..b.evolve_level or""))a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b:getQuality())))
a.lb_attr:setText(string.format("%s",b.record.qualification))a.lb_level:setText(string.format("%s",b.level))if b:isOnFormation()
then a.img_status:setVisible(true)if b.formationPos then a.img_status:loadTexture(g.resPathConst.UI_BAG_HERO..
"yishangzhen.png")elseif b.partnerPos then a.img_status:loadTexture(g.resPathConst.UI_BAG_HERO.."xiaohuoban.png")elseif
b.buddyPos then a.img_status:loadTexture(g.resPathConst.UI_BAG_HERO.."zhuzhenjun.png")end else if g.mainData.heroFormationData:isUnionNeedHero(
b.record.id)then a.img_status:loadTexture(g.resPathConst.UI_BAG_HERO.."jiban.png")a.img_status:setVisible(true)if b.isNew
then a.img_status:setVisible(false)end else a.img_status:setVisible(false)end end a:addItemIcon(b)end _B(_M,
"addItemIcon",6846)function addHeroStatusBar(a,b)if a.heroStatusBar==nil then a.heroStatusBar=BagHeroStatusBar:new({data
=b})a.panel_grow:addChild(a.heroStatusBar)a.heroStatusBar:regGuide()end end _B(_M,"clearHeroStatusBar",4264,
"iconSelected",5405,"setSelected",2,"cancelSelected",3551,"getHeroInfo",48)function getGuideBtn(a)return a.img_arrow end
_B(_M,"regGuideNextStepCb",562,"guideNextStep",1773)function dispose(a)super.dispose(a)a:clearHeroStatusBar()end end)_R(
"game/modules/bag/bagSoul/BagSoulFragmentCell",function(...)module(...,_SM"bag.BaseBagFragmentCell",_PS)BagSoulProxy=_RM
"bag.bagSoul.BagSoulProxy"_proxyField="BagSoulProxy"_initGuideField=true _uiName="UI_Bag_heroFragmentCell"_iconUiName=
"Image_icon"_tipsUiName="Label_notEnough"_numUiName="Label_numEnough"_statusUiName="Image_inTeam"_countUiName=
"Label_num"_btnUiName="Button_use"_btnField="bt_use"_strokeNameInCtor=true _titleOffsetY=1 _fragCountOnData=true
_composeDataField="heroDbItem"_composePanelType="hero"_bagTypeKey="BAG_SOUL"_composeMethod="composeHero"_compositIdField
="composit_hero_id"_attachIconToImg=true function dispose(a)a._nextStepGuideCb=nil super.dispose(a)end function
_afterSetName(a)local b=a._data:getFormationPos()and true or false local c=a._data:getPartnerPos()and true or false
local d=a._data:getJiBan()and true or false a.img_status:setVisible(true)if b then a.img_status:loadTexture(g.resPathConst.UI_BAG_HERO
.."yishangzhen.png")elseif c then a.img_status:loadTexture(g.resPathConst.UI_BAG_HERO.."xiaohuoban.png")elseif d then a.img_status:loadTexture(
g.resPathConst.UI_BAG_HERO.."jiban.png")else a.img_status:setVisible(false)end end function compose(a,b)super.compose(a,
b)a:guideNextStep()end function getGuideBtn(a)return a.bt_use end _B(_M,"regGuideNextStepCb",562,"guideNextStep",2117)
end)_R("game/modules/bag/bagSoul/BagSoulPanel",function(...)module(...,_SM"bag.BaseBagPanel",_PS)BagSoulProxy=_RM
"bag.bagSoul.BagSoulProxy"BagSoulCell=_RM"bag.bagSoul.BagSoulCell"BagSoulFragmentCell=_RM
"bag.bagSoul.BagSoulFragmentCell"_B(_M,"ctor",6734,"showFinished",1411,"initLayout",8199,"createTabEvent",6545,
"createTabSound",5387,"onButtonSweep",1117)function regNote(a)super.regNote(a)regNotification(g.noteConst.HERO_NEW,a.update_Items,
a)regNotification(g.noteConst.HERO_DEL,a.update_Items,a)regNotification(g.noteConst.FORMATION_HERO_ON_OK,a.update_Items,
a)end function removeNote(a)super.removeNote(a)removeNotification(g.noteConst.HERO_NEW,a)removeNotification(g.noteConst.HERO_DEL,
a)removeNotification(g.noteConst.FORMATION_HERO_ON_OK,a)end _B(_M,"upToTopLayer",3571,"downToSecondLayer",1026,
"initListView",5989,"initBtnInfo",7666,"changeSelectedBt",4168,"setBind",4441,"unBind",3690,"update_Items",6699,
"updateGridStatus",6859)function updateRedPoint(a)local b=g.mainData.bagData:checkSoulPoint()if a.redIcon==nil and b
then a.redIcon=a:createRedIcon()a.btnSoulFragment:addChild(a.redIcon)a.redIcon:setPositionX(a.redIcon:getPositionX()+47)
a.redIcon:setPositionY(a.redIcon:getPositionY()-25)elseif a.redIcon and b==false then a.redIcon:removeFromParentAndCleanup(
true)a.redIcon=nil end end function onBtnCallback(a)local b=a.tabButtons.currentBtn:getTag()if not a.bt_composeAll and a.bt_sweep and a.bt_sweep.clone then local cb=a.bt_sweep:clone()local sx,sy=a.bt_sweep:getPosition()cb:setName("Button_composeAll")cb:setPosition(ccp(sx-120,sy))cb:setTitleText("")local kids=cb:getChildren()local setLbl=false if kids then for ci=0,kids:count()-1 do local ch=tolua.cast(kids:objectAtIndex(ci),"Label")if ch and ch.setText then ch:setText("Ghép nhanh")setLbl=true end end end if not setLbl then cb:setTitleText("Ghép nhanh")cb:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)end cb:setTouchEnabled(true)cb:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED then a:onButtonComposeAll()end end)a.bt_sweep:getParent():addChild(cb,10)a.bt_composeAll=cb end if b==BagConsts.BUTTONSOULFRAGMENT
then a.panel_openGrid:setVisible(false)a.bt_refinery:setVisible(false)a.bt_cell:setVisible(true)a.bt_add:setVisible(
false)a.listview:setVisible(false)a.listview2:setVisible(true)local c=g.mainData.userdata.level>=g.mainData.userdata.currentConfig.hero_sweep_all_openLv
a.bt_sweep:setVisible(c)if a.bt_composeAll then a.bt_composeAll:setVisible(true)end g.guideManager:nextStep(a._guideDto)else a.panel_openGrid:setVisible(true)a.bt_cell:setVisible(
false)a.bt_refinery:setVisible(true)a.bt_add:setVisible(true)a:updateGridStatus()a.listview:setVisible(true)a.listview2:setVisible(
false)a.bt_sweep:setVisible(false)if a.bt_composeAll then a.bt_composeAll:setVisible(false)end end a.proxy.currentSelectedCellId=nil a.proxy.currentSelectedCell=nil a:updateData()a:updateRedPoint()
if b==BagConsts.BUTTONSOUL and a.soulFlag then a._listViewAdapter:resetData(a:updateData())a.soulFlag=false a:_startMotion()
elseif b==BagConsts.BUTTONSOULFRAGMENT and a.soulFragmentFlag then a._listViewAdapter2:resetData(a:updateData())a.soulFragmentFlag
=false a:_startMotion()end end function onButtonComposeAll(a)if a._composingAll then return end local items=a.proxy:getItemTbByBagType(BagConsts.BAG_SOUL_FRAGMENT)or{}local room=math.max(0,(a.proxy:getHeroMaxNum()or 0)-(a.proxy:getCurrentHeroNum()or 0))local q={}local hasReady=false for _,it in ipairs(items)do if it and it.isComposeHero and it:isComposeHero()and(tonumber(it.frag_count)or 0)>0 then hasReady=true local can=math.floor((tonumber(it.num)or 0)/tonumber(it.frag_count))if room>0 and can>0 then local take=math.min(can,room,5000)q[#q+1]={tid=it.templateId,cnt=take}room=room-take end end end if#q==0 then if hasReady and room<=0 then g.alertSuspend:showAlert("Túi tướng đã đầy!")else g.alertSuspend:showAlert("Không có mảnh tướng nào đủ để ghép")end return end a._composingAll=true local total=0 local function step(i)if i>#q then a._composingAll=false if not tolua.isnull(a.panel)then a:updateData()a:updateRedPoint()end g.alertSuspend:showAlert("Đã ghép nhanh "..total.." tướng!")return end local e=q[i]g.network:sendMsg(a.proxy:composeHeroMethodName(),function(res)if res~=nil and res~=false and res~="err"and res~="fail"then total=total+e.cnt end step(i+1)end,{e.tid,e.cnt})end step(1)end _B(_M,"dispose",6335,"getName",365)function getGuideName(a)return"BagSoulPanel"end _B(_M,
"checkOnceGuide",4624,"guideProcess",8294,"_guideLogic",7382,"guideClear",3316)pcall(function()local a,b=pcall(require,
"game.modules.bag.bagSoul.BagSoulProxy")require("packs.init").once(b,"hook_Audit3BagSoulProxy",function()function b:onComposeHero(
a,b,c)if a==nil or a==false or a=="err"or a=="fail"then return end if type(a)=="table"and(a.err=="err"or a.err=="fail"or
a.ret=="err"or a.ret=="fail")then return end local d={type=g.priceTypeConst.HERO,id=c,number=(type(b)=="table"and
tonumber(b[2]))or 1}g.moduleManager.open(g.panelNameConst.gainSignalItemShowPanel,d)end end)end)end)_R(
"game/modules/bag/bagSoul/BagSoulProxy",function(...)module(...,_SM"bag.BaseBagProxy",_PS)RaffleConst=_RC"RaffleConst"_B(
_M,"ins",951,"ctor",223,"composeHero",4822,"onComposeHero",5488,"composeHeroMethodName",288,"openHeroGrid",4210)function
onOpenHeroGrid(a,b,c,d)if b==true then AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)local e=g.databaseManager.bagDBReader:getBagById(
BagConsts.DB_BAG_HERO)g.mainData.userdata.hero_bag_buy_times=g.mainData.userdata.hero_bag_buy_times+1 g.alertSuspend:showAlert(
string.format(lang("zyl_bag_17"),e.buy_storage))g.spendManager:spendByInfo(g.priceTypeConst.GOLD,d)sendNotification(g.noteConst.BAG_OPENSLOTCALL)
end end _B(_M,"openHeroGridMethodName",334,"getCurrentHeroNum",897,"getHeroMaxNum",896)end)_R(
"game/modules/bag/bagSoul/sweep/BagSoulFragmentSweepCell",function(...)module(...,_SU"BaseListViewCell",_PS)
BagSoulFragmentSweepProxy=_RM"bag.bagSoul.sweep.BagSoulFragmentSweepProxy"function ctor(a)super.ctor(a)a.panel=g.baseJsonUI:new(
"UI_Bag_fragment_sweep_cell")a.img_icon=a.panel:getUIByName("Image_icon")a.lb_name=a.panel:getUIByName("Label_name")a.lb_numEnough
=a.panel:getUIByName("Label_numEnough")a.lb_num=a.panel:getUIByName("Label_num")a.img_choose=a.panel:getUIByName(
"Image_choose")a:addChild(a.panel)a:setSize(a.panel:getSize())a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(
a:createTabSound())a.img_icon:setVisible(false)g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))a._isSelect=false a.proxy=
BagSoulFragmentSweepProxy:ins()end _B(_M,"createTabEvent",2661,"createTabSound",1992)function selectedStatus(a)local b=
not a._isSelect local c=a.proxy:getSelectItemNum()if(b)then if(c>=5)then g.alertSuspend:showAlert(lang("translate_1608"))
return end a.proxy:addSelectItem(a._data)else a.proxy:removeSelectItem(a._data)end a._isSelect=b a.img_choose:setVisible(
a._isSelect)if(a.onButtonCallback)then a.onButtonCallback(a.proxy:getSelectItemNum())end end function setData(a,b,c)
super.setData(a,b,c)a._data=b a._isSelect=a.proxy:isItemSelect(a._data)a.lb_name:setText(b.dbItem.name)a.lb_name:setColor(
ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))a.img_choose:setVisible(a._isSelect)a:addItemIcon(b)
local d=a._data.frag_count local e=a._data.num a.lb_numEnough:setText(string.format("%s/%s",e,d))end _B(_M,"addItemIcon",
6808,"dispose",3147)end)_R("game/modules/bag/bagSoul/sweep/BagSoulFragmentSweepConfirmPanel",function(...)module(...,_SU
"BasePanel",_PS)BagSoulFragmentSweepProxy=_RM"bag.bagSoul.sweep.BagSoulFragmentSweepProxy"CopyOneKeySweepProxy=_RM
"copy.copyOneKeySweep.CopyOneKeySweepProxy"function ctor(a,b,c)super.ctor(a,b)a.sweepProxy=BagSoulFragmentSweepProxy:ins()
a.proxy=CopyOneKeySweepProxy:ins()a:_initLayout()a:setOutSideClose(true)a.sweepProxy:checkItemList(function(b,c)a._sweepNum
=b a:_refreshNumLbl(b,c)end)end function _initLayout(a)a._layout=g.baseJsonUI:new("UI_Bag_fragment_sweep_confirm")a:addWidget(
a._layout)a._layout:addEvent(a:_createEvents())a._layout:addTouchBeginSoundMap(a:_createTabSound())a._sweepNumLbl=a._layout:getUIByName(
"Label_number2")a._sweepTitleLbl=a._layout:getUIByName("Label_sweep")a:_initCheckBox()end function _refreshNumLbl(a,b,c)a._sweepNumLbl:setText(string.format("%d/%d",b,c))if a._sweepTitleLbl and a._sweepNumLbl then local lx=a._sweepTitleLbl:getPositionX()local lw=a._sweepTitleLbl:getContentSize().width local ax=a._sweepTitleLbl:getAnchorPoint().x local rx=lx+lw*(1-ax)+8 a._sweepNumLbl:setAnchorPoint(ccp(0,a._sweepNumLbl:getAnchorPoint().y))if a._sweepNumLbl:getPositionX()<rx then a._sweepNumLbl:setPositionX(rx)end end end
function _initCheckBox(a)a._checkBoxTilidan=a._layout:getUIByName("CheckBox_open1")local function b(b,c)AudioEngine.playEffectByID(
g.soundConst.SOUND_SELECTED)a.proxy:changeAutoSpendTilidan(a._checkBoxTilidan:getSelectedState())end a._checkBoxTilidan:addEventListenerCheckBox(
b)a._checkBoxTilidan:setSelectedState(a.proxy:getIsAutoSpendTilidan())a._checkBoxFightRebel=a._layout:getUIByName(
"CheckBox_open2")local function c(b,c)AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)a.proxy:changeAutoFightRebel(
a._checkBoxFightRebel:getSelectedState())end a._checkBoxFightRebel:addEventListenerCheckBox(c)a._checkBoxFightRebel:setSelectedState(
a.proxy:getIsAutoFightRebel())local d=function(b,c)a._sweepNum=b a:_refreshNumLbl(b,c)end a._checkBoxElite=a._layout:getUIByName(
"CheckBox_open3")local function e(b,c)if c==CHECKBOX_STATE_EVENT_SELECTED then AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
end a.proxy._isFightElite=a._checkBoxElite:getSelectedState()a.sweepProxy:checkItemList(d)end a._checkBoxElite:addEventListenerCheckBox(
e)a._checkBoxElite:setSelectedState(a.proxy._isFightElite)end function _okHandler(a)if a._sweepNum==0 then g.tipsManager:showTextTips(
lang("translate_118"))return end a.proxy:setCopyIds(a.sweepProxy.copy_list)a.proxy:startSweep()a:close()end _B(_M,
"_createEvents",4192,"_createTabSound",3349)function getName(a)return g.panelNameConst.bagSoulFragmentSweepConfirmPanel
end end)_R("game/modules/bag/bagSoul/sweep/BagSoulFragmentSweepPanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"BagSoulFragmentSweepCell=_RM
"bag.bagSoul.sweep.BagSoulFragmentSweepCell"BagSoulProxy=_RM"bag.bagSoul.BagSoulProxy"BagSoulFragmentSweepProxy=_RM
"bag.bagSoul.sweep.BagSoulFragmentSweepProxy"CopyProxy=_RM"copy.CopyProxy"function ctor(a,b,c)super.ctor(a,b,c)a.proxy=
BagSoulProxy:ins()a.sweepProxy=BagSoulFragmentSweepProxy:ins()a.sweepProxy:initSelectMap()a:initLayout()end function
initLayout(a)a.panel=g.baseJsonUI:new("UI_Bag_fragment_sweep_panel")a.listview=a.panel:getUIByName("ListView_fragment")a.button_reset
=a.panel:getUIByName("Button_reset")a.button_sweep=a.panel:getUIByName("Button_sweep")a.label_num=a.panel:getUIByName(
"Label_num")a.label_num:setText(0)a.button_reset:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.button_sweep:enableTitleStroke(
ccc3(0x5c,0x33,0x20),1,true)a:addWidget(a.panel)a:setOutSideClose(true)a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,BagSoulFragmentSweepCell,114,2,2,460,8)a._listViewAdapter:regCellCreater(a.cellCreater,
a)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())local b=a.proxy:getItemTbByBagType(
"soul")local c={}for d,e in ipairs(b)do if(#e["dbItem"]["strongh_link"]>0)then table.insert(c,e)end end a._listViewAdapter:resetData(
c)end function cellCreater(a,b,c)local d=a._listViewAdapter:getCellByCellTypeFromPool("BagSoulFragmentSweepCell")if d==
nil then d=BagSoulFragmentSweepCell:new()d:setCellType("BagSoulFragmentSweepCell")end d.onButtonCallback=function(b)a.label_num:setText(
b)end return d end function createTabEvent(a)local b={}b["Button_sweep"]=function()a:onButtonSweep()end b["Button_reset"]
=function()a:onButtonReset()end return b end function createTabSound(a)local b={}b["Button_sweep"]=2 b["Button_reset"]=2
return b end function onButtonReset(a)if(a.sweepProxy:getSelectItemNum()>0)then local b={}for c,d in pairs(a.sweepProxy.selectMap)
do for e,f in ipairs(d["dbItem"]["strongh_link"])do table.insert(b,f)end end a.sweepProxy:checkItemList(function()local
a=CopyProxy:ins()a:resetCopyListAtkNum(b,function()end)end)else g.alertSuspend:showAlert(lang("translate_1609"))end end
function onButtonSweep(a)if(a.sweepProxy:getSelectItemNum()>0)then g.moduleManager.open(g.panelNameConst.bagSoulFragmentSweepConfirmPanel)
else g.alertSuspend:showAlert(lang("translate_1609"))end end function getName(a)return g.panelNameConst.bagSoulFragmentSweepPanel
end end)_R("game/modules/bag/bagSoul/sweep/BagSoulFragmentSweepProxy",function(...)module(...,_SC"BaseProxy",_PS)
copyInfoDataController=_RM("copy.copyPanel.CopyInfoDataController"):ins()copyProxy=_RM("copy.CopyProxy"):ins()
goldShopProxy=_RM("shop.goldShop.GoldShopProxy"):ins()enRebelProxy=_RM("rebel.EnRebelProxy"):ins()copyOneKeySweepProxy=
_RM("copy.copyOneKeySweep.CopyOneKeySweepProxy"):ins()_B(_M,"ins",951)function initSelectMap(a)a.selectMap={}end
function isItemSelect(a,b)if a.selectMap[b.id]then return true end return false end function addSelectItem(a,b)a.selectMap[
b.id]=b end function removeSelectItem(a,b)if a.selectMap[b.id]then a.selectMap[b.id]=nil end end function
getSelectItemNum(a)local b=0 for c,d in pairs(a.selectMap)do b=b+1 end return b end function checkItemList(a,b)local c,d
=0,0 a.copy_list={}local e={}for f,g in pairs(a.selectMap or{})do e[#e+1]=g end if#e==0 then if b then b(0,0)end return
end goldShopProxy:checkDataAvialable(function()local f=1 local function g()if f>#e then if b then b(c,d)end return end
local h=e[f]f=f+1 a:_checkDataReady(function(a,b)c=c+(a or 0)d=d+(b or 0)g()end,h)end g()end)end function checkItemId(a,
b,c)goldShopProxy:checkDataAvialable(function()a:_checkDataReady(c,b)end)end function _checkDataReady(a,b,c)local d=
copyOneKeySweepProxy._isFightElite and c.dbItem.strongh_link or c.dbItem.strongh_link_normal if not d or#d==0 then local
e,f=a:_caleCanSweepNum{}if b then b(e,f)end return end local h={}for i,j in ipairs(d)do if g.mainData.copyData:checkCopyHasOpen(
j)then table.insert(h,j)end end if#h==0 then local k,l=a:_caleCanSweepNum(d)if b then b(k,l)end return end local m=1
local function n()if m>#h then local c,e=a:_caleCanSweepNum(d)if b then b(c,e)end return end local f=h[m]m=m+1 local i=
false local j=g.timerManager and g.timerManager:addTimer(3.0,function()if i then return end i=true n()end,nil,1)
copyInfoDataController:checkChapterDataReadyByCopyId(f,function()if j and g.timerManager then pcall(function()g.timerManager:removeTimer(
j)end)end if i then return end i=true n()end)end n()end function _caleCanSweepNum(a,b)local c=0 local d=0 for e,f in
ipairs(b)do local g,h=a:getCopyCanSweepNum(f)if h>0 then d=d+g c=c+h table.insert(a.copy_list,{id=f})end end return d,c
end _B(_M,"getCopyCanSweepNum",5970)end)_R("game/modules/bag/bagSpirit/BagSpiritCell",function(...)module(...,_SU
"BaseListViewCell",_PS)SpiritItemIcon=_RS"itemIcon.SpiritItemIcon"function ctor(a)super.ctor(a)a.panel=g.baseJsonUI:new(
"UI_spirit_bagCell")a.panel_attr=a.panel:getUIByName("Panel_attribute")a.img_icon=a.panel:getUIByName("Image_icon")a.lb_name
=a.panel:getUIByName("Label_name")a.lb_owner=a.panel:getUIByName("Label_tips")a.lb_level=a.panel:getUIByName(
"Label_level")g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))a:addChild(a.panel)a:setSize(a.panel:getSize())end function
setData(a,b,c)super.setData(a,b,c)a._data=b a._type=b.tempItemType a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
b.dbItem.quality)))a.lb_name:setText(b.dbItem.name)a.lb_level:setText(string.format("LV.%s",b.reinforce_level))local d=b:getHeroInfo()
if d then a.lb_owner:setVisible(true)a.lb_owner:setText(string.format(lang("bag_equip"),d:getName()))else a.lb_owner:setVisible(
false)end a:addAttrPanel()a:addItemIcon(b)end _B(_M,"addAttrPanel",3691)function addItemIcon(a,b)if a.itemIcon==nil then
a.itemIcon=SpiritItemIcon:new()a.itemIcon:setItemInfo(b)a.itemIcon:setPosition(ccp(a.img_icon:getPositionX(),a.img_icon:getPositionY()))
a.itemIcon:showNewTip()a:addChild(a.itemIcon)a.itemIcon:setTouchEnabled(true)a.itemIcon:addTouchEventListener(function(b,
c)a:iconSelected(b,c)end)else a.itemIcon:removeFromParentAndCleanup(true)a.itemIcon=nil a:addItemIcon(b)end end _B(_M,
"iconSelected",4816,"clearAttrPanel",1548,"createAttribute",7910,"createLabel",7577,"setSelected",2,"cancelSelected",2,
"dispose",1635)end)_R("game/modules/bag/bagSpirit/BagSpiritPanel",function(...)module(...,_SM"bag.BaseBagPanel",_PS)
BagSpiritProxy=_RM"bag.bagSpirit.BagSpiritProxy"BagSpiritCell=_RM"bag.bagSpirit.BagSpiritCell"function ctor(a,b,c)super.ctor(
a,b,c)a.proxy=BagSpiritProxy:ins()a._index=c and c.index or 1 a.spiritFlag=true a:initLayout()a.proxy:checkDataAvialable(
function(...)a:dataReady()end)end function initLayout(a)a.panel=g.baseJsonUI:new("UI_spirit_bagPanel")a.listview=a.panel:getUIByName(
"ListView_show")a.listview2=a.panel:getUIByName("ListView_show1")a.btnSpirit=a.panel:getUIByName("Button_spirit")a.panel_openGrid
=a.panel:getUIByName("Panel_openGrid")a.lb_limit=a.panel:getUIByName("Label_limit")a.lb_limit_has=a.panel:getUIByName(
"Label_limitNum1")a.lb_limit_max=a.panel:getUIByName("Label_limitNum2")a.bt_refinery=a.panel:getUIByName(
"Button_refinery")a.bt_cell=a.panel:getUIByName("Button_sell")a.bt_add=a.panel:getUIByName("Button_addLimit")g.util.addLabelStroke(
a.lb_limit,ccc3(0,0,0))g.util.addLabelStroke(a.lb_limit_has,ccc3(0,0,0))g.util.addLabelStroke(a.lb_limit_max,ccc3(0,0,0))
a.bt_refinery:enableTitleStroke(ccc3(0x5c,0x33,0x22),1,true)a:addWidget(a.panel)a:setBlackBg()a.bt_refinery:setTitleOffsetPosition(
ccp(20,0))a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:panelReady()end
function _btnSpiritRefining(a)g.moduleManager.open(g.panelNameConst.spiritRefiningPanel,nil,true)end function
createTabEvent(a)local b={}b["Button_exit"]=function()a:close()end b["Button_refinery"]=function()a:refinery()end b[
"Button_addLimit"]=function()a:openGrid()end b["Button_sell"]=function()a:refinery()end b.Button_refineSell=function()a:_btnSpiritRefining()
end return b end _B(_M,"createTabSound",5111)function initListView(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,BagSpiritCell,135,5,BagConsts.ROW_HAS_NUM,460,8)end _B(_M,"regNote",2421,
"removeNote",3570)function initBtnInfo(a)a.btnSpirit:setTitleText(lang("bag_spirit"))a.btnSpirit:setTag(BagConsts.BUTTONSPIRIT)
a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(
0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local b={}b[a.btnSpirit]=function()a:onBtnCallback()
end a.tabButtons:setButtons(b)a.tabButtons:setDefaultSelect(a.btnSpirit)a:updateGridStatus()end function
changeSelectedBt(a)if a._index==1 then a.tabButtons:setDefaultSelect(a.btnSpirit)elseif a._index==2 then end end
function updateGridStatus(a)local b=a.tabButtons.currentBtn:getTag()if b==BagConsts.BUTTONSPIRIT then local c=a.proxy:getCurrentGridNumByBagType(
BagConsts.BAG[b])local d=a.proxy:getGridMaxNum(BagConsts.BAG[b])a.lb_limit_has:setText(c)a.lb_limit_max:setText("/"..d)
if c<d then a.lb_limit_has:setColor(ccc3(0x42,0xcd,0x46))else a.lb_limit_has:setColor(ccc3(0xdc,0x37,0x37))end end end
_B(_M,"updateRedPoint",2)function onBtnCallback(a)local b=a.tabButtons.currentBtn:getTag()if b==BagConsts.BUTTONSPIRIT
then a.panel_openGrid:setVisible(true)a.bt_refinery:setVisible(true)a.bt_cell:setVisible(false)a.bt_add:setVisible(true)
a.listview:setVisible(true)a.listview2:setVisible(false)a:updateGridStatus()else a.panel_openGrid:setVisible(false)a.bt_refinery:setVisible(
false)a.bt_cell:setVisible(true)a.bt_add:setVisible(false)a.listview:setVisible(false)a.listview2:setVisible(true)end a:updateData()
a:updateRedPoint()if b==BagConsts.BUTTONSPIRIT and a.spiritFlag then a._listViewAdapter:resetData(a:updateData())a.spiritFlag
=false a:_startMotion()end end function update_Items(a)a._listViewAdapter:resetData(a.proxy:getItemTbByBagType("spirit"))
a:updateGridStatus()end function initOthers(a)a._resourcesUI=ResourcesFreeCombineUI:new()a:addChild(a._resourcesUI)a._resourcesUI:regInfo({
g.priceTypeConst.SPIRIT_COIN,g.priceTypeConst.EXECUTION,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})end function
dispose(a)a.proxy:clearIsNew(5)a.spiritFlag=nil super.dispose(a)end function getName(a)return g.panelNameConst.bagSpiritPanel
end end)_R("game/modules/bag/bagSpirit/BagSpiritProxy",function(...)module(...,_SM"bag.BaseBagProxy",_PS)_B(_M,"ins",951,
"ctor",223)end)_R("game/modules/bag/bagTopAnimal/BagTopAnimalCell",function(...)module(...,_SU"BaseListViewCell",_PS)
BaseItemIcon=_RS"itemIcon.BaseItemIcon"TopAnimalItemIcon=_RS"itemIcon.TopAnimalItemIcon"BagTopAnimalProxy=_RM
"bag.bagTopAnimal.BagTopAnimalProxy"function ctor(a)super.ctor(a)a.proxy=BagTopAnimalProxy:ins()a.panel=g.baseJsonUI:new(
"UI_topLevelAnimal_item")a.panel_attr=a.panel:getUIByName("Panel_attribute")a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_name=a.panel:getUIByName("Label_name")a.lb_level=a.panel:getUIByName("Label_level")a.lb_owner=a.panel:getUIByName(
"Label_tips")a.lb_breakLevel=a.panel:getUIByName("Label_breakLevel")a.lb_breakLevel:setVisible(false)g.util.addLabelStroke(
a.lb_name,ccc3(0x88,0x34,0x32))a:addChild(a.panel)a:setSize(a.panel:getSize())end _B(_M,"setData",7645,"addAttrPanel",
3691)function addItemIcon(a,b)if a.itemIcon==nil then a.itemIcon=TopAnimalItemIcon:new()a.itemIcon:setItemInfo(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
a.itemIcon:setPosition(ccp(a.img_icon:getPositionX(),a.img_icon:getPositionY()))a.itemIcon:showNewTip()a.itemIcon:showStar()
a:addChild(a.itemIcon)a.itemIcon:setTouchEnabled(true)a.itemIcon:addTouchEventListener(function(b,c)a:iconSelected(b,c)
end)else a.itemIcon:removeFromParentAndCleanup(true)a.itemIcon=nil a:addItemIcon(b)end end function iconSelected(a,b,c)
if c==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)g.moduleManager.open(g.panelNameConst.topAnimalMainPanel,{
item=a._data})end end _B(_M,"clearAttrPanel",1548,"createAttribute",7910)function createLabel(a,b,c)local d=Label:create()
d:setFontSize(22)d:setColor(ccc3(0xff,0xc8,0x5c))d:setAnchorPoint(ccp(0,0))d:setText(g.databaseManager.affixReader:getRowById(
b)["display_name"]..":")local e=Label:create()e:setFontSize(22)e:setColor(ccc3(0xff,0xf8,0xd0))e:setAnchorPoint(ccp(0,0))
e:setText(string.format(" %s",g.databaseManager.affixReader:getShowValue(b,c)))local f=Layout:create()local ex=math.max(50,d:getSize().width+6)f:setSize(
CCSizeMake(math.max(100,ex+e:getSize().width),30))f:addChild(d)e:setPositionX(ex)f:addChild(e)return f end _B(_M,"setSelected",2,"cancelSelected",2)end)
_R("game/modules/bag/bagTopAnimal/BagTopAnimalFragmentCell",function(...)module(...,_SM"bag.BaseBagFragmentCell",_PS)
BagTopAnimalProxy=_RM"bag.bagTopAnimal.BagTopAnimalProxy"_proxyField="BagTopAnimalProxy"_uiName=
"UI_topLevelAnimal_item_get"_btnStrokeColor={0x82,0x3d,0x0f}_nameStrokeColor={0x88,0x34,0x32}_composeDataField=
"topAnimalData"_bagTypeKey="BAG_TOP_ANIMAL"_composeMethod="composeTopAnimal"end)_R(
"game/modules/bag/bagTopAnimal/BagTopAnimalPanel",function(...)module(...,_SM"bag.BaseBagPanel",_PS)BagTopAnimalProxy=
_RM"bag.bagTopAnimal.BagTopAnimalProxy"BagTopAnimalCell=_RM"bag.bagTopAnimal.BagTopAnimalCell"BagTopAnimalFragmentCell=
_RM"bag.bagTopAnimal.BagTopAnimalFragmentCell"function ctor(a,b,c)super.ctor(a,b,c)a.proxy=BagTopAnimalProxy:ins()a._index
=c and c.index or 1 a:initLayout()a.topAnimalFlag=true a.topAnimalFragmentFlag=true a.proxy:checkDataAvialable(function(
...)a:dataReady()end)end function initLayout(a)a.panel=g.baseJsonUI:new("UI_topLevelAnimal_bag")a.listview=a.panel:getUIByName(
"ListView_show")a.listview2=a.panel:getUIByName("ListView_show1")a.btnTopAnimal=a.panel:getUIByName(
"Button_mythicalAnimal")a.btnTopAnimalFragment=a.panel:getUIByName("Button_mythicalAnimal_Fragment")a.panel_openGrid=a.panel:getUIByName(
"Panel_openGrid")a.lb_limit=a.panel:getUIByName("Label_limit")a.lb_limit_has=a.panel:getUIByName("Label_limitNum1")a.lb_limit_max
=a.panel:getUIByName("Label_limitNum2")a.bt_refinery=a.panel:getUIByName("Button_refinery")a.bt_cell=a.panel:getUIByName(
"Button_sell")a.bt_add=a.panel:getUIByName("Button_addLimit")g.util.addLabelStroke(a.lb_limit,ccc3(0,0,0))g.util.addLabelStroke(
a.lb_limit_has,ccc3(0,0,0))g.util.addLabelStroke(a.lb_limit_max,ccc3(0,0,0))a.bt_refinery:enableTitleStroke(ccc3(0x5c,
0x33,0x22),1,true)a:addWidget(a.panel)a:setBlackBg()a.bt_refinery:setTitleOffsetPosition(ccp(20,0))a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())a:panelReady()end _B(_M,"createTabEvent",5896,"createTabSound",5110)
function initListView(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listview,
BagTopAnimalCell,135,5,BagConsts.ROW_HAS_NUM,460,8)a._listViewAdapter2=ListViewWithBaseCellAdapter:new()a._listViewAdapter2:regUI(
a.listview2,BagTopAnimalFragmentCell,135,5,BagConsts.ROW_HAS_NUM,460,8)end function openGridTips(a)local b,c,d=a:getGridStatus()
local e=a:getCurrentOpenGridGold(c,d.buy_storage_price)local f=string.format(lang("zyl_bag_4"),e,d.buy_storage,BagConsts.BAGNAME[
b])if d.buy_storage_limit<=c then g.alertSuspend:showAlert(lang("zyl_bag_5"))return true end local h=function()if d.buy_storage_limit
<=c then g.alertSuspend:showAlert(lang("zyl_bag_5"))return elseif g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,
e,true)then if b==BagConsts.DB_BAG_HERO then a.proxy:openHeroGrid(e)else a.proxy:openGrid(BagConsts.BAG[b],d.buy_storage,
e)end end end local i={cancelCb=nil,sureCb=h,tip1=f,tip2="",spendNum=e,title=lang("bag_tip"),cancelBtnText=lang(
"bag_cancel"),sureBtnText=lang("bag_confirm")}g.moduleManager.open(g.panelNameConst.spendGoldPanel,i)end _B(_M,"regNote",
2421,"removeNote",1767)function initBtnInfo(a)a.btnTopAnimal:setTitleText(lang("ui_5126"))a.btnTopAnimal:setTag(
BagConsts.BUTTONTOPANIMAL)a.btnTopAnimalFragment:setTitleText(lang("ui_5127"))a.btnTopAnimalFragment:setTag(BagConsts.BUTTONTOPANIMALFRAGMENT)
a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(
0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local b={}b[a.btnTopAnimal]=function()a:onBtnCallback()
end b[a.btnTopAnimalFragment]=function()a:onBtnCallback()end a.tabButtons:setButtons(b)a.tabButtons:setDefaultSelect(a.btnTopAnimal)
a:updateGridStatus()end function changeSelectedBt(a)if a._index==1 then a.tabButtons:setDefaultSelect(a.btnTopAnimal)
elseif a._index==2 then a.tabButtons:setDefaultSelect(a.btnTopAnimalFragment)end end function updateGridStatus(a)local b
=a.tabButtons.currentBtn:getTag()if b==BagConsts.BUTTONTOPANIMAL then local c=a.proxy:getCurrentGridNumByBagType(
BagConsts.BAG[b])local d=a.proxy:getGridMaxNum(BagConsts.BAG[b])a.lb_limit_has:setText(c)a.lb_limit_max:setText("/"..d)
if c<d then a.lb_limit_has:setColor(ccc3(0x42,0xcd,0x46))else a.lb_limit_has:setColor(ccc3(0xdc,0x37,0x37))end end end
function initOthers(a)a._resourcesUI=ResourcesFreeCombineUI:new()a:addChild(a._resourcesUI)a._resourcesUI:regInfo({g.priceTypeConst.TOPANIMAL_COIN,
g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})end function updateRedPoint(a)local b=g.mainData.bagData:checkTopAnimalFragmentPoint()
if a.redIcon==nil and b then a.redIcon=a:createRedIcon()a.btnTopAnimalFragment:addChild(a.redIcon)a.redIcon:setPositionX(
a.redIcon:getPositionX()+47)a.redIcon:setPositionY(a.redIcon:getPositionY()-25)elseif a.redIcon and b==false then a.redIcon:removeFromParentAndCleanup(
true)a.redIcon=nil end end function onBtnCallback(a)local b=a.tabButtons.currentBtn:getTag()if b==BagConsts.BUTTONTOPANIMALFRAGMENT
then a.panel_openGrid:setVisible(false)a.bt_refinery:setVisible(false)a.bt_cell:setVisible(false)a.bt_add:setVisible(
false)a.listview:setVisible(false)a.listview2:setVisible(true)else a.panel_openGrid:setVisible(true)a.bt_cell:setVisible(
false)a.bt_refinery:setVisible(true)a.bt_add:setVisible(true)a.listview:setVisible(true)a.listview2:setVisible(false)end
a:updateRedPoint()if b==BagConsts.BUTTONTOPANIMAL and a.topAnimalFlag then a._listViewAdapter:resetData(a:updateData())a.topAnimalFlag
=false a:_startMotion()elseif b==BagConsts.BUTTONTOPANIMALFRAGMENT and a.topAnimalFragmentFlag then a._listViewAdapter2:resetData(
a:updateData())a.topAnimalFragmentFlag=false a:_startMotion()else a:updateData()end end function update_Items(a)local b=
a.tabButtons.currentBtn:getTag()if b==BagConsts.BUTTONTOPANIMALFRAGMENT then a._listViewAdapter2:resetData(a:updateData())
a._listViewAdapter:resetData(a.proxy:getItemTbByBagType("top_animal"))else a._listViewAdapter:resetData(a:updateData())a._listViewAdapter2:resetData(
a.proxy:getItemTbByBagType("top_animal_fragment"))end a:updateGridStatus()end function dispose(a)a.proxy:clearIsNew(16)a.topAnimalFlag
=nil a.topAnimalFragmentFlag=nil if a._listViewAdapter2 then a._listViewAdapter2:dispose()a._listViewAdapter2=nil end
super.dispose(a)end function getName(a)return g.panelNameConst.bagTopAnimalPanel end end)_R(
"game/modules/bag/bagTopAnimal/BagTopAnimalProxy",function(...)module(...,_SM"bag.BaseBagProxy",_PS)_B(_M,"ins",951,
"ctor",223)function composeTopAnimal(a,b,c,d)if g.mainData.bagData:checkTopAnimalFragmentCompositById(d)then g.alertManager:showAlert(
lang("translate_4530"),function()g.network:sendMsg(a:composeTopAnimalMethodName(),function(b,c)a:onComposeTopAnimal(b,c,
d)end,{b,c})end)return end g.network:sendMsg(a:composeTopAnimalMethodName(),function(b,c)a:onComposeTopAnimal(b,c,d)end,{
b,c})end _B(_M,"onComposeTopAnimal",5586)function composeTopAnimalMethodName(a)return g.netConst.CS_BAG_COMPOSE_TOP_ANIMAL
end end)_R("game/modules/bag/bagTreasure/BagTreasureCell",function(...)module(...,_SU"BaseListViewCell",_PS)BaseItemIcon
=_RS"itemIcon.BaseItemIcon"_B(_M,"ctor",7416,"setData",7867,"addAttrPanel",3691,"addItemIcon",7349,"iconSelected",4522,
"clearAttrPanel",1548,"createAttribute",6840,"createLabel",7808,"setSelected",2,"cancelSelected",2,"dispose",1636)end)_R(
"game/modules/bag/bagTreasure/BagTreasureFragmentCell",function(...)module(...,_SM"bag.BaseBagFragmentCell",_PS)
BagTreasureProxy=_RM"bag.bagTreasure.BagTreasureProxy"_proxyField="BagTreasureProxy"_uiName=
"UI_Bag_TreasureFragmentCell"_alignNumAfterCount=true _titleOffsetY=1 _composeDataField="treasureData"_bagTypeKey=
"BAG_TREASURE"_composeMethod="composeTreasure"end)_R("game/modules/bag/bagTreasure/BagTreasurePanel",function(...)module(
...,_SM"bag.BaseBagPanel",_PS)BagTreasureProxy=_RM"bag.bagTreasure.BagTreasureProxy"BagTreasureCell=_RM
"bag.bagTreasure.BagTreasureCell"BagTreasureFragmentCell=_RM"bag.bagTreasure.BagTreasureFragmentCell"_B(_M,"ctor",6045)
function initLayout(a)a.panel=g.baseJsonUI:new("UI_Bag_TreasurePannel")a.listview=a.panel:getUIByName("ListView_show")a.listview2
=a.panel:getUIByName("ListView_show1")a.btnTreasure=a.panel:getUIByName("Button_treasure")a.btnTreasureFragment=a.panel:getUIByName(
"Button_treasureFragment")a.panel_openGrid=a.panel:getUIByName("Panel_openGrid")a.lb_limit=a.panel:getUIByName(
"Label_limit")a.lb_limit_has=a.panel:getUIByName("Label_limitNum1")a.lb_limit_max=a.panel:getUIByName("Label_limitNum2")
a.bt_refinery=a.panel:getUIByName("Button_refinery")a.bt_cell=a.panel:getUIByName("Button_sell")a.bt_add=a.panel:getUIByName(
"Button_addLimit")a.bt_compose=a.panel:getUIByName("Button_compose")g.util.addLabelStroke(a.lb_limit,ccc3(0,0,0))g.util.addLabelStroke(
a.lb_limit_has,ccc3(0,0,0))g.util.addLabelStroke(a.lb_limit_max,ccc3(0,0,0))a.bt_refinery:enableTitleStroke(ccc3(0x5c,
0x33,0x22),1,true)a:addWidget(a.panel)a:setBlackBg()a.bt_refinery:setTitleOffsetPosition(ccp(20,0))a.bt_refinery:setVisible(
false)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:panelReady()g.stat.sendStat(
g.pointConst.POINT_BAG_TREASURE)end _B(_M,"createTabEvent",6423,"createTabSound",5610,"onButtonCompose",6661,
"initListView",5991,"regNote",2421,"removeNote",1767,"initBtnInfo",7705,"changeSelectedBt",4169,"updateGridStatus",7124,
"updateRedPoint",6864)function onBtnCallback(a)local b=a.tabButtons.currentBtn:getTag()if b==BagConsts.BUTTONTREASUREFRAGMENT
then a.panel_openGrid:setVisible(false)a.bt_cell:setVisible(true)a.bt_add:setVisible(false)a.listview:setVisible(false)a.listview2:setVisible(
true)a.bt_compose:setVisible(a.proxy:isOpenQuickCompose())else a.panel_openGrid:setVisible(true)a.bt_cell:setVisible(
false)a.bt_add:setVisible(true)a.listview:setVisible(true)a.listview2:setVisible(false)a.bt_compose:setVisible(false)end
a:updateRedPoint()if b==BagConsts.BUTTONTREASURE and a.treasureFlag then a._listViewAdapter:resetData(a:updateData())a.treasureFlag
=false a:_startMotion()elseif b==BagConsts.BUTTONTREASUREFRAGMENT and a.treasureFragmentFlag then a._listViewAdapter2:resetData(
a:updateData())a.treasureFragmentFlag=false a:_startMotion()else a:updateData()end end _B(_M,"update_Items",6504,
"dispose",4747,"getName",366)end)_R("game/modules/bag/bagTreasure/BagTreasureProxy",function(...)module(...,_SM
"bag.BaseBagProxy",_PS)_M=getfenv(1)RaffleConst=_RC"RaffleConst"_B(_M,"ins",3539)function composeTreasure(a,b,c,d)g.network:sendMsg(
a:composeTreasureMethodName(),function(b,c)a:onComposeTreasure(b,c,d)end,{b,c})end onComposeTreasure=_onComposeSingle
function composeTreasureMethodName(a)return g.netConst.CS_BAG_COMPOSE_TREASURE end isOpenQuickCompose=
_isOpenQuickComposeMulti function quickCompose(a,b)if a:isOpenQuickCompose()==false or g.mainData.bagData:bagIsFullByBagType(
g.bagConsts.BAG_TREASURE)then return end g.network:sendMsg("exchange.quickComposeTreasure",function(b,c)a:onQuickCompose(
b,c)end,{b})end onQuickCompose=_onQuickComposeMulti end)_R("game/modules/bag/bagYanWu/BagYanWuCell",function(...)module(
...,_SU"BaseListViewCell",_PS)YanWuItemIcon=_RS"itemIcon.YanWuItemIcon"function ctor(a)super.ctor(a)a.panel=g.baseJsonUI:new(
"UI_yanwu_bagCell")a.panel_attr=a.panel:getUIByName("Panel_attribute")a.img_icon=a.panel:getUIByName("Image_icon")a.lb_name
=a.panel:getUIByName("Label_name")a.lb_owner=a.panel:getUIByName("Label_tips")a.lb_level=a.panel:getUIByName(
"Label_level")a.lb_quality=a.panel:getUIByName("Label_pinzhi")g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))a:addChild(a.panel)
a:setSize(a.panel:getSize())end function setData(a,b,c)super.setData(a,b,c)a._data=b a._type=b.tempItemType a.lb_name:setColor(
ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))a.lb_name:setText(b.dbItem.name)a.lb_level:setText(
string.format("LV.%s",b.reinforce_level))a.lb_quality:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a.lb_quality:setText(string.format(lang("translate_3415"),b.dbItem.color,b.progress_level))local d=b:getHeroInfo()if d
then a.lb_owner:setVisible(true)a.lb_owner:setText(string.format(lang("bag_equip"),d:getName()))else a.lb_owner:setVisible(
false)end a:addAttrPanel()a:addItemIcon(b)end _B(_M,"addAttrPanel",3691)function addItemIcon(a,b)if a.itemIcon==nil then
a.itemIcon=YanWuItemIcon:new()a.itemIcon:setItemInfo(b)a.itemIcon:setPosition(ccp(a.img_icon:getPositionX(),a.img_icon:getPositionY()))
a.itemIcon:showNewTip()a:addChild(a.itemIcon)a.itemIcon:setTouchEnabled(true)a.itemIcon:addTouchEventListener(function(b,
c)a:iconSelected(b,c)end)else a.itemIcon:removeFromParentAndCleanup(true)a.itemIcon=nil a:addItemIcon(b)end end function
iconSelected(a,b,c)if c==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)g.moduleManager.open(
g.panelNameConst.yanWuMainPanel,{["item"]=a._data})end end _B(_M,"clearAttrPanel",1548)function createAttribute(a,b)a._attrPanel
=Layout:create()a._attrPanel:setSize(a.panel_attr:getSize())for c,d in ipairs(b)do if c<=4 then local e=a:createLabel(d[
1],d[2])e:setPosition(ccp(0,a.panel_attr:getSize().height-30*c+40))a._attrPanel:addChild(e)end end a._attrPanel:setScale(
0.7)a.panel_attr:addChild(a._attrPanel)end _B(_M,"createLabel",7577,"setSelected",2,"cancelSelected",2,"dispose",1635)
end)_R("game/modules/bag/bagYanWu/BagYanWuFragmentCell",function()return function(...)module(...,_SM
"bag.BaseBagFragmentCell",_PS)BagYanWuProxy=_RM"bag.bagYanWu.BagYanWuProxy"_proxyField="BagYanWuProxy"_uiName=
"UI_yanwu_bagfragmentCell"_btnStrokeColor={0x82,0x3d,0x0f}_guardNilData=true _hasClickPanel=true _composeDataField=
"yanWuData"_composeMethod="composeYanWu"_iconTipsNone=true local function _fillProgressTable(a,b,c)if next(b)then local
d=b[c+1]for e,f in ipairs(b[c])do local g=d and d[e][2]or f[2]table.insert(a,{f[1],f[2],g})end end end function click(a)
local b=g.databaseManager.yanWuInfoReader:getRowById(a._data.dbItem.composit_id)local c={attrMap={},progressAttrMap={},
progressGiftAttrMap={},reinforce_level=0,progress_level=1,tempItemType=g.itemConsts.ITEM_TYPE_YANWU,dbItem=b,large_pic=b.large_pic
and(g.resPathConst.Icon..b.large_pic..".png")or nil,}for d,e in ipairs(b["base_ids"])do local f=e[1]table.insert(c.attrMap,{
f,a:_calculateAttrBase(c,f,0),a:_calculateAttrBase(c,f,1)})end _fillProgressTable(c.progressAttrMap,b["attrProgressMap"],
1)_fillProgressTable(c.progressGiftAttrMap,b["attrProgressGiftMap"],1)g.moduleManager.open(g.panelNameConst.yanWuPrePanel,{[
"item"]=c,["type"]=1})end function _calculateAttrBase(a,b,c,d)local e=b.dbItem["attrBaseMap"][c]or 0 local f=b.dbItem[
"attrGrowMap"][c]or 0 return e+d*f end end end,true)_R("game/modules/bag/bagYanWu/BagYanWuPanel",function(...)module(...,
_SM"bag.BaseBagPanel",_PS)BagYanWuProxy=_RM"bag.bagYanWu.BagYanWuProxy"BagYanWuCell=_RM"bag.bagYanWu.BagYanWuCell"
BagYanWuFragmentCell=_RM"bag.bagYanWu.BagYanWuFragmentCell"BagYanWuSoulCell=_RM"bag.bagYanWu.BagYanWuSoulCell"function
ctor(a,b,c)super.ctor(a,b,c)a.proxy=BagYanWuProxy:ins()a._index=c and c.index or 1 a.yanWuFlag=true a.yanWuFragmentFlag=
true a.yanWuSoulFlag=true a:initLayout()a.proxy:checkDataAvialable(function(...)a:dataReady()end)end function initLayout(
a)a.panel=g.baseJsonUI:new"UI_yanwu_bagPanel"a.listview=a.panel:getUIByName"ListView_show"a.listview2=a.panel:getUIByName
"ListView_show1"a.listview3=a.panel:getUIByName"ListView_show2"a.btnYanWu=a.panel:getUIByName"Button_1"a.btnYanWuFragment
=a.panel:getUIByName"Button_2"a.btnYanWuSoul=a.panel:getUIByName"Button_3"a.panel_openGrid_soul=a.panel:getUIByName
"Panel_openGrid_soul"a.lb_limit_soul=a.panel:getUIByName"Label_limit_soul"a.lb_limit_has_soul=a.panel:getUIByName
"Label_limitNum1_soul"a.lb_limit_max_soul=a.panel:getUIByName"Label_limitNum2_soul"a.panel_openGrid=a.panel:getUIByName
"Panel_openGrid"a.lb_limit=a.panel:getUIByName"Label_limit"a.lb_limit_has=a.panel:getUIByName"Label_limitNum1"a.lb_limit_max
=a.panel:getUIByName"Label_limitNum2"a.bt_refinery=a.panel:getUIByName"Button_refinery"a.btnAddLimit=a.panel:getUIByName
"Button_addLimit_soul"a.btnCompose=a.panel:getUIByName"Button_compose_soul"g.util.addLabelStroke(a.lb_limit_soul,ccc3(0,
0,0))g.util.addLabelStroke(a.lb_limit_has_soul,ccc3(0,0,0))g.util.addLabelStroke(a.lb_limit_max_soul,ccc3(0,0,0))a.bt_refinery:enableTitleStroke(
ccc3(0x5c,0x33,0x22),1,true)a:addWidget(a.panel)a:setBlackBg()a.bt_refinery:setTitleOffsetPosition(ccp(20,0))a.panel:addEvent(
a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:panelReady()end function createTabEvent(a)local b={}
b.Button_exit=function()a:close()end b.Button_refinery=function()a:refinery()end b.Button_compose_soul=function()a:compose()
end b.Button_addLimit_soul=function()a:openGrid()end return b end function createTabSound(a)local b={}b.Button_exit=g.soundConst.SOUND_UI_NORMAL_BACK
b.Button_refinery=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_compose_soul=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_addLimit_soul
=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function initListView(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,BagYanWuCell,135,5,BagConsts.ROW_HAS_NUM,460,8)a._listViewAdapter2=
ListViewWithBaseCellAdapter:new()a._listViewAdapter2:regUI(a.listview2,BagYanWuFragmentCell,135,5,BagConsts.ROW_HAS_NUM,
460,8)a._listViewAdapter3=ListViewWithBaseCellAdapter:new()a._listViewAdapter3:regUI(a.listview3,BagYanWuSoulCell,135,5,
BagConsts.ROW_HAS_NUM,460,8)end _B(_M,"regNote",2421,"removeNote",3570)function initBtnInfo(a)a.btnYanWu:setTitleText(
lang"ui_4018")a.btnYanWu:setTag(BagConsts.BUTTONYANWU)a.btnYanWuFragment:setTitleText(lang"ui_4019")a.btnYanWuFragment:setTag(
BagConsts.BUTTONYANWUFRAGMENT)a.btnYanWuSoul:setTitleText(lang"translate_3525")a.btnYanWuSoul:setTag(BagConsts.BUTTONYANWUSOUL)
a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(
0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local b={}b[a.btnYanWu]=function()a:onBtnCallback()
end b[a.btnYanWuFragment]=function()a:onBtnCallback()end b[a.btnYanWuSoul]=function()a:onBtnCallback()end a.tabButtons:setButtons(
b)a.tabButtons:setDefaultSelect(a.btnYanWu)a:updateGridStatus()end function changeSelectedBt(a)if a._index==1 then a.tabButtons:setDefaultSelect(
a.btnYanWu)elseif a._index==2 then a.tabButtons:setDefaultSelect(a.btnYanWuFragment)elseif a._index==3 then a.tabButtons:setDefaultSelect(
a.btnYanWuSoul)end end function updateGridStatus(a)local b=a.tabButtons.currentBtn:getTag()if b==BagConsts.BUTTONYANWUSOUL
then local c=a.proxy:getCurrentGridNumByBagType(BagConsts.BAG[b])local d=a.proxy:getGridMaxNum(BagConsts.BAG[b])a.lb_limit_has_soul:setText(
c)a.lb_limit_max_soul:setText("/"..d)if c<d then a.lb_limit_has_soul:setColor(ccc3(0x42,0xcd,0x46))else a.lb_limit_has_soul:setColor(
ccc3(0xdc,0x37,0x37))end end end function updateRedPoint(a)local b=g.mainData.bagData:checkYanWuFragmentPoint()if a.redIcon
==nil and b then a.redIcon=a:createRedIcon()a.btnYanWuFragment:addChild(a.redIcon)a.redIcon:setPositionX(a.redIcon:getPositionX()
+47)a.redIcon:setPositionY(a.redIcon:getPositionY()-25)elseif a.redIcon and b==false then a.redIcon:removeFromParentAndCleanup(
true)a.redIcon=nil end local c=g.mainData.bagData:checkYanWuSoulComposePoint()if a.redIconSoul==nil and c then a.redIconSoul
=a:createRedIcon()a.btnYanWuSoul:addChild(a.redIconSoul)a.redIconSoul:setPositionX(a.redIconSoul:getPositionX()+47)a.redIconSoul:setPositionY(
a.redIconSoul:getPositionY()-25)elseif a.redIconSoul and c==false then a.redIconSoul:removeFromParentAndCleanup(true)a.redIconSoul
=nil end end function onBtnCallback(a)local b=a.tabButtons.currentBtn:getTag()if b==BagConsts.BUTTONYANWU and a.yanWuFlag
then a._listViewAdapter:resetData(a:updateData())a.yanWuFlag=false a:_startMotion()elseif b==BagConsts.BUTTONYANWUFRAGMENT
and a.yanWuFragmentFlag then a._listViewAdapter2:resetData(a:updateData())a.yanWuFragmentFlag=false a:_startMotion()
elseif b==BagConsts.BUTTONYANWUSOUL and a.yanWuSoulFlag then a._listViewAdapter3:resetData(a:updateData())a.yanWuSoulFlag
=false a:_startMotion()end if b==BagConsts.BUTTONYANWU then a.panel_openGrid:setVisible(false)a.bt_refinery:setVisible(
true)a.listview:setVisible(true)a.listview2:setVisible(false)a.listview3:setVisible(false)a.panel_openGrid_soul:setVisible(
false)a.btnAddLimit:setVisible(false)a.btnCompose:setVisible(false)elseif b==BagConsts.BUTTONYANWUFRAGMENT then a.panel_openGrid:setVisible(
false)a.bt_refinery:setVisible(false)a.listview:setVisible(false)a.listview2:setVisible(true)a.listview3:setVisible(
false)a.panel_openGrid_soul:setVisible(false)a.btnAddLimit:setVisible(false)a.btnCompose:setVisible(false)else a.panel_openGrid:setVisible(
false)a.bt_refinery:setVisible(false)a.listview:setVisible(false)a.listview2:setVisible(false)a.listview3:setVisible(
true)a.panel_openGrid_soul:setVisible(true)a.btnAddLimit:setVisible(true)a.btnCompose:setVisible(true)a:updateGridStatus()
end a.proxy.currentSelectedCellId=nil a.proxy.currentSelectedCell=nil a:updateData()a:updateRedPoint()end function
update_Items(a)local b=a.tabButtons.currentBtn:getTag()if b==BagConsts.BUTTONYANWUFRAGMENT then a._listViewAdapter2:resetData(
a:updateData())a._listViewAdapter:resetData(a.proxy:getItemTbByBagType"yanwu")elseif b==BagConsts.BUTTONYANWUSOUL then a._listViewAdapter3:resetData(
a:updateData())a._listViewAdapter:resetData(a.proxy:getItemTbByBagType"yanwu")a._listViewAdapter2:resetData(a.proxy:getItemTbByBagType
"yanwu_fragment")else a._listViewAdapter:resetData(a:updateData())a._listViewAdapter2:resetData(a.proxy:getItemTbByBagType
"yanwu_fragment")end a:updateGridStatus()end function compose(a)local b=g.databaseManager.currentConfigReader:getYanWuSoulComposeMultiOpenLv()
if g.mainData.userdata.vip<b then g.alertSuspend:showAlert(string.format(lang"translate_2032",b))return end if not g.mainData.bagData:checkYanWuSoulComposePoint()
then g.alertSuspend:showAlert(lang"translate_3526")return end local c=function()a.proxy:yanWuSoulCompose()end local d=g.databaseManager.currentConfigReader:getYanWuSoulLimit()
local e={cancelCb=nil,sureCb=c,tip1=lang"translate_3527",tip2=string.format(lang"translate_3528",d),spendNum=0,title=
lang"friend_20",cancelBtnText=lang"bag_cancel",sureBtnText=lang"bag_confirm"}g.moduleManager.open(g.panelNameConst.spendGoldPanel,
e)end _B(_M,"initOthers",4146)function dispose(a)a.proxy:clearIsNew(11)a.proxy.currentSelectedCellId=nil a.proxy.currentSelectedCell
=nil a.yanWuFlag=nil a.yanWuFragmentFlag=nil a.yanWuSoulFlag=nil if a._listViewAdapter then a._listViewAdapter:dispose()
a._listViewAdapter=nil end if a._listViewAdapter2 then a._listViewAdapter2:dispose()a._listViewAdapter2=nil end if a._listViewAdapter3
then a._listViewAdapter3:dispose()a._listViewAdapter3=nil end super.dispose(a)end function getName(a)return g.panelNameConst.bagYanWuPanel
end end)_R("game/modules/bag/bagYanWu/BagYanWuProxy",function(...)module(...,_SM"bag.BaseBagProxy",_PS)_B(_M,"ins",951,
"ctor",223)function composeYanWu(a,b,c,d)g.network:sendMsg(g.netConst.CS_BAG_COMPOSE_YANWU,function(b,c)a:onComposeYanWu(
b,c,d)end,{b,c})end function onComposeYanWu(a,b,c,d)if b=="ok"then local e={}e.type=g.priceTypeConst.ITEM e.id=d e.number
=c[2]e.hide_btn=true g.moduleManager.open(g.panelNameConst.gainSignalItemShowPanel,e)end end function yanWuSoulCompose(a)
local function b()local a=(g.mainData and g.mainData.bagData and g.mainData.bagData.bagYanWuSoulMap)or{}local b={}for c,
d in pairs(a)do if d and(tonumber(d.num)or 0)>=3 and d.dbItem and d.dbItem.after then table.insert(b,d.templateId)end
end table.sort(b)return b[1]end if not b()then g.alertSuspend:showAlert(lang"translate_2033")return end local function c()
local c={}local d=0 local function e()d=d+1 local f=(d<=200)and b()or nil if not f then if next(c)~=nil then a:onYanWuSoulCompose(
c,{})end return end local h=g.itemFactory:getRecord(f)local i=h and h.after g.network:sendMsg(
"exchange.composeYanWuSoul",function(b)if b=="ok"and i then c[tostring(i)]=(c[tostring(i)]or 0)+1 e()else if next(c)~=
nil then a:onYanWuSoulCompose(c,{})end end end,{f,1})end e()end local d=g.databaseManager.currentConfigReader local e=(d.getRawConfig
and d:getRawConfig())or d:getRowById(1)local f=(e and e.yanwu_soul_compose_multi_openLv)or 4 if tonumber(g.mainData.userdata.vip
or 0)<f then c()return end g.network:sendMsg("exchange.quickComposeYanWuSoul",function(b,d)if type(b)=="table"then a:onYanWuSoulCompose(
b,d)else c()end end,{})end function onYanWuSoulCompose(a,b,c)if type(b)~="table"or next(b)==nil then return end local d={}
for e,f in pairs(b)do local h=tonumber(e)local i=tonumber(f)or 0 if h and i>0 then table.insert(d,{4,h,i})end end if#d>0
then g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)end end end)_R(
"game/modules/bag/bagYanWu/BagYanWuSoulCell",function(...)module(...,_SU"BaseListViewCell",_PS)function ctor(a)super.ctor(
a)a.panel=g.baseJsonUI:new("UI_yanwu_soul_cell")a.img_icon=a.panel:getUIByName("Image_icon")a.lb_name=a.panel:getUIByName(
"Label_name")a.panel_attr=a.panel:getUIByName("Panel_attr")a.lb_equip=a.panel:getUIByName("Label_equip")a.bt_go=a.panel:getUIByName(
"Button_go")g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))a:addChild(a.panel)a:setSize(a.panel:getSize())a.panel:addTouchBeginSoundMap(
a:createTabSound())a.panel:addEvent(a:createTabEvent())end function setData(a,b,c)super.setData(a,b,c)a._data=b a.lb_name:setColor(
ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))a.lb_name:setText(b.dbItem.name)local d=a._data:getYanWuInfo()
if d then local e=d:getHeroInfo()local f=nil if(e)then f=e:getName()else f=" "end a.lb_equip:setVisible(true)a.lb_equip:setText(
string.format(lang("translate_3521"),f,d.dbItem.name))a.bt_go:setVisible(false)else a.lb_equip:setVisible(false)a.bt_go:setVisible(
true)end a:addItemIcon(b)a:addAttrPanel()end _B(_M,"addItemIcon",6475,"addAttrPanel",3913,"clearAttrPanel",1548)function
createAttribute(a,b)a._attrPanel=Layout:create()a._attrPanel:setSize(a.panel_attr:getSize())for c,d in ipairs(b)do local
e=a:createLabel(d[1],d[2])e:setPosition(ccp(0,(a.panel_attr:getSize().height+10)-30*c))a._attrPanel:addChild(e)end a.panel_attr:addChild(
a._attrPanel)if(#b)>=4 then a.panel_attr:setScale(0.7)else a.panel_attr:setScale(1)end end _B(_M,"createLabel",7577)
function createLabelNormal(a,b,c)local d=Label:create()d:setFontSize(22)d:setColor(ccc3(0xff,0xc8,0x5c))d:setAnchorPoint(
ccp(1,0))d:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")local e=Label:create()e:setFontSize(
22)e:setColor(ccc3(0xff,0xff8,0xd0))e:setAnchorPoint(ccp(0,0))e:setText(string.format("  +%s",g.databaseManager.affixReader:getShowValue(
b,c)))local f=Layout:create()f:setSize(CCSizeMake(100,30))f:addChild(d)d:setPositionX(55)e:setPositionX(50)f:addChild(e)
return f end _B(_M,"createTabEvent",2627,"createTabSound",1950)function selected(a)local b=g.databaseManager.openSwitchReader:getRowById(
g.openSwitchConst.NODE_195)["require_lv"]if g.mainData.userdata.level>=b then g.moduleManager.open(g.panelNameConst.yanWuSoulComposePanel)
else g.alertSuspend:showAlert(string.format(lang("zyl_bag_11"),b))end end _B(_M,"setSelected",2,"cancelSelected",2)end)
_R("game/modules/bag/components/bagEmpty/BagEmptyCell",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"createInstance",
239,"ctor",3017,"_initLayout",6856,"selected",7411)function setData(a)a:clearIcon()a.img_icon:setVisible(false)a.linkDb=
g.databaseManager.linkConfigDBReader:getRowById(a._linkId)a.lb_info:setText(string.format("%s>>",a.linkDb.name))if a.linkDb.link_type
==g.linkGuideConst.LINK_SHOP then a:setShopIcon()elseif a.linkDb.link_type==g.linkGuideConst.LINK_FUNCTION then a:setFunctionIcon()
end end _B(_M,"setShopIcon",6984,"setFunctionIcon",6983,"clearIcon",4447)function dispose(a)a:clearIcon()super.dispose(a)
end end)_R("game/modules/bag/components/bagEmpty/BagEmptyPanel",function(...)module(...,_SU"BaseUI",_PS)BagEmptyCell=_RM
"bag.components.bagEmpty.BagEmptyCell"_B(_M,"createInstance",239)function ctor(a,b,...)super.ctor(a,b)a._bagId=b.data a:_initLayout()
end _B(_M,"_initLayout",5789)function setData(a)local b=g.databaseManager.bagDBReader:getRowById(a._bagId)a.lb_info:setText(
b.des)a:setGuide(b.link)end function setGuide(a,b)local c=0 for d=#b,1,-1 do c=c+1 local e=BagEmptyCell:new({data=b[d]})
a.panel_go:addChild(e)if#b==1 then e:setPositionY((a.panel_go:getSize().height-e:getSize().height)/2)else e:setPositionY((
e:getSize().height+40)*(c-1))end end end _B(_M,"dispose",2)end)_R(
"game/modules/bag/components/bagFragmentCompose/BagFragmentCompose",function(...)module(...,_SU"BasePanel",_PS)
PageNavigator=require"ui.PageNavigatorUI"USEMAX=100000 _B(_M,"ctor",5784,"init",7857,"setItemInfo",7882,"addItemIcon",
7130,"addTen",1645,"reduceTen",1646,"createTabEvent",7033,"createTabSound",6445,"dispose",3657,"getName",359,"min",606,
"max",1392)function useItem(a)local b=(a._pageNavigator and tonumber(a._pageNavigator:getCurrentPage()))or 1 if b<1 then
b=1 end if b>USEMAX then b=USEMAX end local c=a._callBack a._callBack=nil a:close()if c then pcall(c,b)end end function
reOpen(a,b)if type(b)~="table"then return end a._data=b.data or a._data a._composeData=b.composeData or a._composeData a._type
=b.type a._callBack=b.cb or a._callBack if a._data and a._composeData then a:setItemInfo(a._data)end end end)_R(
"game/modules/bag/components/bagFragmentSell/BagFragmentSellCell",function(...)module(...,_SU"BaseListViewCell",_PS)
BagFragmentSellProxy=_RM"bag.components.bagFragmentSell.BagFragmentSellProxy"function ctor(a)super.ctor(a)a.proxy=
BagFragmentSellProxy:ins()a.panel=g.baseJsonUI:new("UI_Bag_SellCell")a.img_icon=a.panel:getUIByName("Image_icon")a.lb_name
=a.panel:getUIByName("Label_name")a.lb_numEnough=a.panel:getUIByName("Label_numEnough")a.lb_num=a.panel:getUIByName(
"Label_num")a.img_choose=a.panel:getUIByName("Image_choose")a.lb_price=a.panel:getUIByName("Label_price")a.lb_price_num=
a.panel:getUIByName("Label_priceNum")a.img_resource=a.panel:getUIByName("Image_resource")a:addChild(a.panel)a:setSize(a.panel:getSize())
a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.img_icon:setVisible(false)g.util.addLabelStroke(
a.lb_name,ccc3(0,0,0))a._isSelect=false end _B(_M,"createTabEvent",2661,"createTabSound",1992)function selectedStatus(a)
local b=g.databaseManager.currentConfigReader:getSellItemLimit()if a._isSelect==false then if g.util:getTblLen(a.proxy.sellMap)
>=b then g.alertSuspend:showAlert(lang("translate_2701"))return end if a._data["text"]["expire_time"]then if a._data[
"text"]["expire_time"]<g.timeManager:getServerTime()then g.alertSuspend:showAlert(lang("translate_2808"))return end end
a._isSelect=true a.img_choose:setVisible(true)a.proxy:pushItemInMap(a._data)a.proxy.currentPrice=a.proxy.currentPrice+a:getPrice()
else a._isSelect=false a.img_choose:setVisible(false)a.proxy:popItemFromMap(a._data)a.proxy.currentPrice=a.proxy.currentPrice
-a:getPrice()end sendNotification(g.noteConst.BAG_SELLCELL_SELECTED)end function setData(a,b,c)super.setData(a,b,c)a._data
=b a.lb_name:setText(b.dbItem.name)a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a.img_choose:setVisible(false)a.img_resource:loadTexture(g.priceIconFactory:getPriceIconPath(a.proxy.currentType))a.lb_price_num:setText(
string.format("%s",a:getOnePrice()))a:composeStatus()a:_initSelectedStatus()a:addItemIcon(b)end function
_initSelectedStatus(a)if a.proxy.sellMap[a._data.id]then a._isSelect=true a.img_choose:setVisible(true)else a._isSelect=
false a.img_choose:setVisible(false)end end function getPrice(a)local b=a._data.dbItem["refinery_reward"]or a._data.dbItem[
"hero_refinery_reward"]local c=b[1][1]local d=b[1][3]return d*a._data.num end function getOnePrice(a)local b=a._data.dbItem[
"refinery_reward"]or a._data.dbItem["hero_refinery_reward"]local c=b[1][1]local d=b[1][3]return d end function
composeStatus(a)if a._data.tempItemType==g.itemConsts.ITEM_TYPE_NORMAL or a._data.tempItemType==g.itemConsts.ITEM_TYPE_HERO_LEGEND
or a._data.tempItemType==g.itemConsts.ITEM_TYPE_DIRECT or a._data.tempItemType==g.itemConsts.ITEM_TYPE_BINGFU_FRAGMENT
then a.lb_numEnough:setText(string.format("%s",a._data.num))else local b=a._data.dbItem.frag_count or a._data.frag_count
local c=a._data.num a.lb_numEnough:setText(string.format("%s/%s",c,b))end end _B(_M,"addItemIcon",6808,"setSelected",2,
"cancelSelected",2,"dispose",3147)end)_R("game/modules/bag/components/bagFragmentSell/BagFragmentSellPanel",function(...)
module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"BagConsts=_RM
"bag.BagConst.BagConsts"BagFragmentSellCell=_RM"bag.components.bagFragmentSell.BagFragmentSellCell"BagFragmentSellProxy=
_RM"bag.components.bagFragmentSell.BagFragmentSellProxy"function ctor(a,b,c)super.ctor(a,b,c)if type(c)~="table"then if
a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.proxy=BagFragmentSellProxy:ins()a._index=c.index
a.proxy:checkDataAvialable(function(...)a:dataReady()end)end function dataReady(a)a.proxy.currentClass=a._index a:regNote()
a:setBind()a:_initLayout()end _B(_M,"setBind",2,"unBind",2)function regNote(a)regNotification(g.noteConst.BAG_SELLCELL_SELECTED,
a.updateLayout,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a._initData,a)end function removeNote(a)if hasNotification(
g.noteConst.BAG_SELLCELL_SELECTED,a)then removeNotification(g.noteConst.BAG_SELLCELL_SELECTED,a)end if hasNotification(g.noteConst.BAG_DATA_CHANGE,
a)then removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end end function _initLayout(a)a.panel=g.baseJsonUI:new(
"UI_Bag_fragmentSellPanel")a.listview=a.panel:getUIByName("ListView_fragment")a.lb_price=a.panel:getUIByName(
"Label_price")a.lb_priceNum=a.panel:getUIByName("Label_priceNum")a.img_icon=a.panel:getUIByName("Image_icon")a.lb_chooseNum
=a.panel:getUIByName("Label_chooseNum")a.lb_num=a.panel:getUIByName("Label_num")a.bt_choose=a.panel:getUIByName(
"Button_choose")a.bt_sell=a.panel:getUIByName("Button_sell")a.bt_choose:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.bt_sell:enableTitleStroke(
ccc3(0x5c,0x33,0x20),1,true)a:addWidget(a.panel)a:setOutSideClose(true)a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,BagFragmentSellCell,114,2,2,460,8)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(
a:createTabSound())a:_initData()end function _initData(a)local b={}if a._index==BagConsts.BUTTONFRAGMENT then b=a.proxy:getArmFragment()
a.proxy.currentType=g.priceTypeConst.TOWER_COIN elseif a._index==BagConsts.BUTTONSOULFRAGMENT then b=a.proxy:getHeroFragment()
a.proxy.currentType=g.priceTypeConst.HERO_SOUL elseif a._index==BagConsts.BUTTONAWAKEFRAGMENT then b=a.proxy:getAwakeFragment()
a.proxy.currentType=g.priceTypeConst.REBEL_COIN elseif a._index==BagConsts.BUTTONTREASUREFRAGMENT then b=a.proxy:getTreasureFragment()
a.proxy.currentType=g.priceTypeConst.COPPER elseif a._index==BagConsts.BUTTONPETFRAGMENT then b=a.proxy:getPetFragment()
a.proxy.currentType=g.priceTypeConst.PET_COIN elseif a._index==BagConsts.BUTTONITEM then b=a.proxy:getItem()a.proxy.currentType
=g.priceTypeConst.COPPER elseif a._index==BagConsts.BUTTONGODFRAGMENT then b=a.proxy:getGodFragment()a.proxy.currentType
=g.priceTypeConst.GODARM_COIN elseif a._index==BagConsts.BUTTONGODANIMALFRAGMENT then b=a.proxy:getGodAnimalFragment()a.proxy.currentType
=g.priceTypeConst.GODANIMAL_COIN elseif a._index==BagConsts.BUTTONHEROLEGEND then b=a.proxy:getHeroLegendItem()a.proxy.currentType
=g.priceTypeConst.HERO_LEGEND_COIN elseif a._index==BagConsts.BUTTONHEROLEGENDFRAGMENT then b=a.proxy:getHeroLegendFragment()
a.proxy.currentType=g.priceTypeConst.HERO_LEGEND_COIN elseif a._index==BagConsts.BUTTONBROCHUREFRAGMENT then b=a.proxy:getBrochureFragment()
a.proxy.currentType=g.priceTypeConst.BROCHURE_COIN elseif a._index==BagConsts.BUTTONBINGFURAGMENT then b=a.proxy:getBingFuFragment()
a.proxy.currentType=53 end a._listViewAdapter:resetData(b)a:updateLayout()end function updateLayout(a)a.lb_num:setText(a.proxy.currentSelectedNum)
a.lb_priceNum:setText(a.proxy.currentPrice)a.img_icon:loadTexture(g.priceIconFactory:getPriceIconPath(a.proxy.currentType))
end function createTabEvent(a)local b={}b["Button_choose"]=function()a:openChoosePanel()end b["Button_sell"]=function()a:itemSell()
end return b end function openChoosePanel(a)if a._index==BagConsts.BUTTONBROCHUREFRAGMENT and g.mainData.userdata.level
>=g.mainData.userdata.currentConfig["Brochure_Autorefinery_levellmit"]then g.moduleManager.open(g.panelNameConst.bagSellChoosePanel2,{
index=a._index,callback=function(b)a:itemFilter(b)end})else g.moduleManager.open(g.panelNameConst.bagSellChoosePanel,{
index=a._index,callback=function(b)a:itemFilter(b)end})end end function createTabSound(a)local b={}b["Button_choose"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_sell"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function itemFilter(a,b)a.proxy:filterChoose(b)a:_initData()
end function itemSell(a)local b={}for c,d in pairs(a.proxy.sellMap)do table.insert(b,d.id)end if#b<=0 then g.alertSuspend:showAlert(
lang("zyl_bag_21"))return end local e=function()a.proxy:refinery(b)end local f=""if a._index==BagConsts.BUTTONITEM or a._index
==BagConsts.BUTTONHEROLEGEND then f=lang("zyl_bag_68")else f=lang("zyl_bag_23")end local h={cancelCb=nil,sureCb=e,
spendNum=0,title=lang("bag_tip"),tip2=a.proxy:checkHasHighQuality()and lang("zyl_bag_22")or nil,tip1=string.format(f,a.proxy.currentSelectedNum,
a.proxy.currentPrice,g.priceIconFactory:getPriceNameByTypeAndID(a.proxy.currentType)),cancelBtnText=lang("bag_cancel"),
sureBtnText=lang("bag_confirm")}g.moduleManager.open(g.panelNameConst.spendGoldPanel,h)end function dispose(a)a.proxy:clearItemMap()
a.proxy=nil a:removeNote()a:unBind()if a._listViewAdapter then a._listViewAdapter:dispose()a._listViewAdapter=nil end
super.dispose(a)end function getName(a)return g.panelNameConst.bagFragmentSellPanel end end)_R(
"game/modules/bag/components/bagFragmentSell/BagFragmentSellProxy",function(...)module(...,_SC"BaseProxy",_PS)BagConsts=
_RM"bag.BagConst.BagConsts"_B(_M,"ins",951,"ctor",3910,"essentialData",1494,"pushItemInMap",3128,"popItemFromMap",3129,
"clearItemMap",1665,"mapToTable",3524,"getArmFragment",3709,"getHeroFragment",3713,"getAwakeFragment",3707,
"getTreasureFragment",3717,"getPetFragment",3716,"getGodFragment",3712,"getGodAnimalFragment",3711,"getHeroLegendItem",
3714,"getHeroLegendFragment",3715,"getBrochureFragment",3708,"getBingFuFragment",5753,"getItem",6525,"sortItem",6114,
"sortPetFragment",6843,"sortGodFragment",6843,"sortGodAnimalFragment",6843,"sortHeroLegendItem",6114,
"sortHeroLegendFragment",6114,"sortBrochureFragment",6114,"sortBingFuFragment",6114,"sortTreasureFragment",6114,
"sortArmFragment",6844,"sortHeroFragment",6949,"filterChoose",8130,"filterQualityData",7822,"checkHasHighQuality",3820,
"refinery",7319)function refineryHeroLegend(a,b)if#b<=0 then return end g.network:sendMsg("refinery.refineryHeroLegend",
function(b,c)a:onRefineryHeroLegend(b,c)end,{b})end _B(_M,"onRefineryHeroLegend",6351,"refineryArmFragmentInterFace",
4790,"onRefineryArmFragmentInterFace",6351,"refineryArmFragmentMethodName",323,"refineryHeroFragmentInterFace",4794,
"onRefineryHeroFragmentInterFace",6351,"refineryHeroFragmentMethodName",327)end)_R(
"game/modules/bag/components/bagFullTip/BagFullTip",function(...)module(...,_SU"BasePanel",_PS)BagConsts=_RM
"bag.BagConst.BagConsts"BagArmProxy=_RM"bag.bagArm.BagArmProxy"BagSoulProxy=_RM"bag.bagSoul.BagSoulProxy"BagAwakeProxy=
_RM"bag.bagAwake.BagAwakeProxy"BagSpiritProxy=_RM"bag.bagSpirit.BagSpiritProxy"BagPetProxy=_RM"bag.bagPet.BagPetProxy"
BagGodProxy=_RM"bag.bagGod.BagGodProxy"BagGodAnimalProxy=_RM"bag.bagGodAnimal.BagGodAnimalProxy"BagTopAnimalProxy=_RM
"bag.bagTopAnimal.BagTopAnimalProxy"BagGemProxy=_RM"halidom.bag.gemBag.BagGemProxy"BagYanWuProxy=_RM
"bag.bagYanWu.BagYanWuProxy"BagCounsellorArmProxy=_RM"counsellorArm.bag.BagCounsellorArmProxy"_B(_M,"ctor",3272)function
_initProxy(a)if a._id==BagConsts.DB_BAG_ARM then a.currentBagOpenTimes=g.mainData.bagData.bagArmGridOpenTimes a.proxy=
BagArmProxy:ins()elseif a._id==BagConsts.DB_BAG_TREASURE then a.currentBagOpenTimes=g.mainData.bagData.bagTreasureGridOpenTimes
a.proxy=BagArmProxy:ins()elseif a._id==BagConsts.DB_BAG_HERO then a.currentBagOpenTimes=g.mainData.userdata.hero_bag_buy_times
a.proxy=BagSoulProxy:ins()elseif a._id==BagConsts.DB_BAG_AWAKE then a.currentBagOpenTimes=g.mainData.bagData.bagAwakeGridOpenTimes
a.proxy=BagAwakeProxy:ins()elseif a._id==BagConsts.DB_BAG_SPIRIT then a.currentBagOpenTimes=g.mainData.bagData.bagSpiritGridOpenTimes
a.proxy=BagSpiritProxy:ins()elseif a._id==BagConsts.DB_BAG_PET then a.currentBagOpenTimes=g.mainData.bagData.bagPetGridOpenTimes
a.proxy=BagPetProxy:ins()elseif a._id==BagConsts.DB_BAG_GOD then a.currentBagOpenTimes=g.mainData.bagData.bagGodGridOpenTimes
a.proxy=BagGodProxy:ins()elseif a._id==BagConsts.DB_BAG_GOD_ANIMAL then a.currentBagOpenTimes=g.mainData.bagData.bagGodAnimalGridOpenTimes
a.proxy=BagGodAnimalProxy:ins()elseif a._id==BagConsts.DB_BAG_GEM then a.currentBagOpenTimes=g.mainData.bagData.bagGemGridOpenTimes
a.proxy=BagGemProxy:ins()elseif a._id==BagConsts.DB_BAG_YANWU_SOUL then a.currentBagOpenTimes=g.mainData.bagData.bagYanWuSoulGridOpenTimes
a.proxy=BagYanWuProxy:ins()elseif a._id==BagConsts.DB_BAG_COUNSELLOR_ARM then a.currentBagOpenTimes=g.mainData.bagData.bagCounsellorArmGridOpenTimes
a.proxy=BagCounsellorArmProxy:ins()elseif a._id==BagConsts.DB_BAG_TOP_ANIMAL then a.currentBagOpenTimes=g.mainData.bagData.bagTopAnimalGridOpenTimes
a.proxy=BagTopAnimalProxy:ins()end a.proxy:checkDataAvialable(function(...)a:dataReady()end)end _B(_M,"dataReady",129,
"_initLayout",7611,"createTabEvent",4205,"createTabSound",3375,"openGird",8030,"sortBag",1567,"getCurrentOpenGridGold",
3643,"getBagDBById",1357,"dispose",965,"getName",360)end)_R("game/modules/bag/components/bagGuide/BagGuideCell",function(
...)module(...,_SU"BaseGuideCell",_PS)_B(_M,"ctor",7614)end)_R("game/modules/bag/components/bagGuide/BagGuidePanel",
function(...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"BagGuideCell=_RM
"bag.components.bagGuide.BagGuideCell"copyInfoDataController=_RM("copy.copyPanel.CopyInfoDataController"):ins()
HeroLegendCopyProxy=_RM("heroLegend.copy.HeroLegendCopyProxy"):ins()CopyProxy=_RM"copy.CopyProxy"LinkDto=_RS
"link.LinkDto"_B(_M,"ctor",5135,"regNote",3482,"removeNote",2825,"_initLayout",8023,"createTabEvent",6340,
"createTabSound",3378)function _initData(a)local b=nil local c=nil if type(a._data)=="table"then if a._type=="item"then
b=a._data.dbItem.id c=a._data.dbItem a:checkCopyHeroLegendData(c,function()a:checkCopyData(c,function()if a.panel then a:setItemInfo(
a._data)end end)a._stronghLink=c.strongh_link end)else end else if a._type=="item"then b=a._data c=g.itemFactory:getRecord(
a._data)if not c then a:close()return end a:checkCopyHeroLegendData(c,function()a:checkCopyData(c,function()if a.panel
then a:setItemInfoById(a._data)end end)a._stronghLink=c.strongh_link end)elseif a._type=="res"then c=g.databaseManager.priceIconReader:getRowById(
a._data)if not c then a:close()return end a:checkCopyHeroLegendData(c,function()a:checkCopyData(c,function()if a.panel
then a:setResInfoById(a._data)end end)end)else c=g.databaseManager.heroReader:getRowById(a._data)if not c then a:close()
return end a:checkCopyHeroLegendData(c,function()a:checkCopyData(c,function()if a.panel then a:setHeroInfoById(a._data)
end end)end)end end a:_setItemId(b,c)end _B(_M,"_setItemId",6954,"setItemInfo",7853,"setItemInfoById",7871,
"setResInfoById",6668,"setHeroInfoById",6711,"checkCopyHeroLegendData",6456,"checkCopyData",6458,"checkStronghLink",7698,
"sortCopy",7014,"addHeroIcon",6761,"addItemIcon",7539,"addResIcon",6667,"dispose",6390,"getName",362)end)_R(
"game/modules/bag/components/bagHeroStatusBar/BagHeroButtonBar",function(...)module(...,_SU"BaseUI",_PS)_B(_M,
"createInstance",239,"ctor",3650,"_initLayout",6773,"createTabEvent",2628)function openSwitchStatus(a)local b=false if a._data.index
==2 then b=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_1)elseif a._data.index==3 then b=g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_6)elseif a._data.index==4 then b=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_29)
else end if b then a.img_lock:setVisible(false)else a.img_lock:setVisible(true)end a.bt_grow:setTitleText(a._data.name)
end function jump(a)if a._data.index==2 then if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_1,true)==
false then return end elseif a._data.index==3 then if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_6,
true)==false then return end elseif a._data.index==4 then if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_29,
true)==false then return end else end a:_guideNextStep()g.moduleManager.open(g.panelNameConst.formationHeroDetail,{a._data.hid,
nil,a._data.index})end function getGuideBtn(a)return a.bt_grow end function regGuideNextStepCb(a,b)a._guideNextStepCb=b
end _B(_M,"_guideNextStep",1771)end)_R("game/modules/bag/components/bagHeroStatusBar/BagHeroStatusBar",function(...)
module(...,_SU"BaseUI",_PS)BagHeroButtonBar=_RM"bag.components.bagHeroStatusBar.BagHeroButtonBar"_B(_M,"createInstance",
239,"ctor",3650)function _initLayout(a)a:setSize(CCSize(270,85))local b={}local c=a._data["record"]["hero_destiny_ids"]
if c then a.bar_destiny=BagHeroButtonBar:new({data={name=lang("ui_793"),index=4,hid=a._data.hid}})table.insert(b,a.bar_destiny)
end a.bar_progress=BagHeroButtonBar:new({data={name=lang("ui_153"),index=3,hid=a._data.hid}})table.insert(b,a.bar_progress)
if not a._data.isProtagonist then a.bar_levelUp=BagHeroButtonBar:new({data={name=lang("translate_825"),index=2,hid=a._data.hid}})
table.insert(b,a.bar_levelUp)end for d,e in ipairs(b)do e:setPositionX(a:getSize().width-e:getSize().width*d)a:addChild(
e)end end _B(_M,"dispose",1412)function getGuideName(a)return"BagHeroStatusBar"end _B(_M,"regGuide",634)function
guideProcess(a,b)a._guideDto=b local function c()g.guideManager:nextStep(a._guideDto)end if b.subFlag==2 then a.bar_progress:regGuideNextStepCb(
c)local d=a.bar_progress:getGuideBtn()a:_guideLogic(d)end end _B(_M,"_guideLogic",7382,"guideClear",108)end)_R(
"game/modules/bag/components/bagItemChoose/BagChooseCell",function(...)module(...,_SU"BaseListViewCell",_PS)
BagChooseProxy=_RM"bag.components.bagItemChoose.BagChooseProxy"BaseItemIcon=_RS"itemIcon.BaseItemIcon"_B(_M,"ctor",7674)
function selected(a,b,c)if c==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)local d=(a._data[1]==g.priceTypeConst.SKIN and g.mainData.heroSkinData)and g.mainData.heroSkinData:getSkinById(a._data[2])or nil if d and d.isActivate and not d.dbItem.heroSkin_dressStar_open then g.alertSuspend:showAlert(lang("translate_4267"))return end if d and d.start_level==d.dbItem.star_limit then g.alertSuspend:showAlert(lang("translate_4513"))return end local e=false if d and not d.isActivate and not d.dbItem.heroSkin_dressStar_open then e=true end sendNotification(g.noteConst.NOTE_HEROSKIN_BAG_SELECT,e)if a._isSelect==false then if a.proxy.itemChoose.currentSelected
then a.proxy.itemChoose.currentSelected:cancleSelect()end a.proxy.itemChoose.currentSelected=a a.proxy.itemChoose.index=
a._index a._isSelect=true a.img_sign:setVisible(true)else a:cancleSelect()end AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
end end _B(_M,"cancleSelect",3776,"setData",5184)function addItemIcon(a,b)if a.itemIcon==nil then a.itemIcon=g.priceIconFactory:createIconByTable(
b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a.itemIcon:setPosition(ccp(a.img_icon:getPositionX(),
a.img_icon:getPositionY()))a:addChild(a.itemIcon)if not a.imageIsHave then a.imageIsHave=ImageView:create()a.imageIsHave:loadTexture(
string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_yiyongyou"))a.imageIsHave:setPosition(ccp(a.img_icon:getPositionX()
+a.img_icon:getSize().width,a.img_icon:getPositionY()+a.img_icon:getSize().height))a.imageIsHave:setAnchorPoint(ccp(1,1))
a:addChild(a.imageIsHave)end local c=b[1]local d,e,f if c==g.priceTypeConst.ITEM then a.imageIsHave:setVisible(false)
local h=a.itemIcon:getItemInfo()d=h.dbItem.name e=h.dbItem.quality elseif c==g.priceTypeConst.FASHION then local di=g.mainData.userdata and g.mainData.userdata.dress_info local i=(di and di[b[2]]~=nil)==true a.imageIsHave:setVisible(i)local j=g.databaseManager.fashionReader:getRowById(b[2])d=j and j.name or""e=j and j.quality or 1 elseif c==g.priceTypeConst.HERO_DRESS then local dm=g.mainData.heroDressData and g.mainData.heroDressData.dressMap local k=(dm and dm[b[2]])==true a.imageIsHave:setVisible(k)local l=g.databaseManager.heroDressReader:getRowById(b[2])d=l and g.priceIconFactory:formatHeroDressName(b[2],l.name)or""e=l and l.quality or 1 elseif b[1]==g.priceTypeConst.HERO_TITLE then local td=g.mainData.heroTitleData and g.mainData.heroTitleData.titleData local te=td and td[b[2]]local m=(te and te.data~=0)==true a.imageIsHave:setVisible(m)local n=g.databaseManager.heroTitleReader:getRowById(b[2])d=n and n.name or""e=n and n.quality or 1 elseif c==g.priceTypeConst.SKIN then local sk=g.mainData.heroSkinData and g.mainData.heroSkinData:getSkinById(b[2])local o=(sk and sk.isActivate)==true a.imageIsHave:setVisible(o)local p=g.databaseManager.heroDressReader:getRowById(b[2])d=p and g.priceIconFactory:formatHeroDressName(b[2],p.name)or""e=p and p.quality or 1 f=4 elseif c==g.priceTypeConst.ITWM_HEAD_FRAME then local hasHf=false local va=g.mainData.userdata and g.mainData.userdata.va_avatar if type(va)=="table"then for _,id in pairs(va)do if tonumber(id)==b[2]then hasHf=true break end end end a.imageIsHave:setVisible(hasHf)local hf=g.databaseManager.headFrameReader:getRowById(b[2])d=hf and hf.avatar_box_name or""e=hf and hf.avatar_box_quality or 1 else a.imageIsHave:setVisible(false)d=g.priceIconFactory:getPriceNameByTypeAndID(c,b[2]or 0)e=g.priceIconFactory:getPriceQualityByTypeAndID(c,b[2]or 0)or 1 end a.lb_name:setText(d)a.lb_name:setText(d)if f and f==4 then g.util.addLabelStrokeHex(a.lb_name,"0b0e89",1)a.lb_name:setColor(
ccc3(255,230,242))else g.util.addLabelStrokeHex(a.lb_name,"000000",1)a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
e)))end else a:removeChild(a.itemIcon)a:removeChild(a.imageIsHave)a.itemIcon=nil a.imageIsHave=nil a:addItemIcon(b)end
end _B(_M,"setSelected",2,"cancelSelected",2,"dispose",956)end)_R(
"game/modules/bag/components/bagItemChoose/BagChooseProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951,
"ctor",1205)function essentialData(a)return{g.mainData.userdata,g.mainData.bagData,g.mainData.heroTitleData}end end)_R(
"game/modules/bag/components/bagItemChoose/BagItemChoosePanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"BagChooseCell=_RM
"bag.components.bagItemChoose.BagChooseCell"BagChooseProxy=_RM"bag.components.bagItemChoose.BagChooseProxy"PageNavigator
=_RU"PageNavigatorUI"USEMAX=100000 function ctor(a,b,c)super.ctor(a,b,c)if type(c)~="table"then if a.abortCtor then a:abortCtor()
else a._closedDuringCtor=true end return end a.proxy=a.BagChooseProxy:ins()a._data=c.data a._id=c.id a._sureCb=c.sureCb
a._num=c.num or 1 a.select_max_num=c.select_max_num a.flag=c.flag a:init()a:addNoter()end function init(a)a.panel=g.baseJsonUI:new(
"UI_Bag_ItemChoose")a.listview=a.panel:getUIByName("ListView_show")a.bt=a.panel:getUIByName("Button_confirm")a.lb_nums=a.panel:getUIByName(
"Label_num")a:addWidget(a.panel)a.bt:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a._pageNavigator=PageNavigator:new()a._pageNavigator:regUI(
a.panel:getUIByName("Button_reduce"),a.panel:getUIByName("Button_add"),a.lb_nums,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)
g.util:performWithDelay(a.panel,function()if not a.panel or tolua.isnull(a.panel)then return end local r10=a.panel:getUIByName("Button_reduce10")local a10=a.panel:getUIByName("Button_add10")local tex="jsonUI/publicSource/button/public_button_anniu5.png"if r10 then local rx,ry=r10:getPosition()local r1k=Button:create()r1k:loadTextures(tex,tex,tex)r1k:setScale(0.75)r1k:setName("Button_reduce1000")r1k:setPosition(ccp(rx,ry-56))r1k:setTitleText("-1000")r1k:setTitleFontSize(24)r1k:enableTitleStroke(ccc3(0x5c,0x26,0x0a),2,true)r1k:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED and a._pageNavigator then a._pageNavigator:setCurrentPage(math.max(1,(a._pageNavigator:getCurrentPage()or 1)-1000))end end)r10:getParent():addChild(r1k,10)end if a10 then local ax,ay=a10:getPosition()local a1k=Button:create()a1k:loadTextures(tex,tex,tex)a1k:setScale(0.75)a1k:setName("Button_add1000")a1k:setPosition(ccp(ax,ay-56))a1k:setTitleText("+1000")a1k:setTitleFontSize(24)a1k:enableTitleStroke(ccc3(0x5c,0x26,0x0a),2,true)a1k:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED and a._pageNavigator then a._pageNavigator:setCurrentPage(math.min(a._max_num or USEMAX,(a._pageNavigator:getCurrentPage()or 1)+1000))end end)a10:getParent():addChild(a1k,10)end end,0)
a:setOutSideClose(true)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listview,a.BagChooseCell,
105,30,1,204,0)a._listViewAdapter:resetData(a._data)a.panel:setTouchEnabled(false)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(
a:createTabSound())a:setListViewPos(a._data)local b=a._num<=USEMAX and a._num or USEMAX a._max_num=b if a.select_max_num
then a._max_num=a._max_num<=a.select_max_num and a._max_num or a.select_max_num end a._pageNavigator:regPageInfo(a._max_num,
1)a._pageNavigator:setCurrentPage(1)end function addNoter(a)regNotification(g.noteConst.NOTE_HEROSKIN_BAG_SELECT,a.resetMaxNum,
a)end function removeNoter(a)removeNotification(g.noteConst.NOTE_HEROSKIN_BAG_SELECT,a)end function resetMaxNum(a,b)if b.data
then a._pageNavigator:regPageInfo(1,1)else a._pageNavigator:regPageInfo(a._max_num,1)end a._pageNavigator:setCurrentPage(
1)end function setListViewPos(a,b)if#b<=4 then a.listview:setPositionX(a.listview:getPositionX()+(a.listview:getSize().width
-105*#b-30*(#b-1))/2)end end function createTabEvent(a)local b={}b["Button_confirm"]=function()a:chooseItem()end b[
"Button_reduce10"]=function()a:reduceTen()end b["Button_add10"]=function()a:addTen()end b["Button_add50"]=function(...)a:max()
end b["Button_reduce50"]=function(...)a:min()end return b end function createTabSound(a)local b={}b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_add10"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN b["Button_reduce10"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN b[
"Button_add50"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN b["Button_reduce50"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN return b
end _B(_M,"min",606,"max",785,"addTen",1645,"reduceTen",1646)function chooseItem(a)if a.proxy.itemChoose.currentSelected
==nil then g.alertSuspend:showAlert(lang("zyl_bag_26"))else local b=function()local b={}b.id=a._id b.index=a.proxy.itemChoose.index
b.num=a._pageNavigator:getCurrentPage()b.flag=a.flag sendNotification(g.noteConst.BAG_CHOOSECELLCALL,b)if a._sureCb then
a._sureCb(b)end a:close()end local c,d=a:checkHeroTitle(a.proxy.itemChoose.index)if c then local e={lang(
"translate_2036"),lang("translate_2502"),lang("translate_2503"),lang("translate_2841")}local f={cancelCb=nil,sureCb=b,
tip1=e[d],tip2="",spendNum=0,title=lang("friend_20"),cancelBtnText=lang("friend_19"),sureBtnText=lang("friend_18")}g.moduleManager.open(
g.panelNameConst.spendGoldPanel,f)else b()end end end function checkHeroTitle(a,b)local c=a._data and a._data[b]if not c then return false end if c[1]==g.priceTypeConst.HERO_TITLE then local td=g.mainData.heroTitleData and g.mainData.heroTitleData.titleData local d=td and td[c[2]]if d and d.data~=0 then return true,1 end elseif c[1]==g.priceTypeConst.FASHION then local di=g.mainData.userdata and g.mainData.userdata.dress_info if di and di[c[2]]then return true,2 end elseif c[1]==g.priceTypeConst.HERO_DRESS then local dm=g.mainData.heroDressData and g.mainData.heroDressData.dressMap if dm and dm[c[2]]then local h=g.databaseManager.heroDressReader:getRowById(c[2])if h and h.is_heroStory==1 then return true,4 end return true,3 end end return false end function dispose(a)if a._listViewAdapter then a._listViewAdapter:dispose()a._listViewAdapter=nil end a.proxy.itemChoose
={}a.proxy=nil a._pageNavigator=nil a:removeNoter()super.dispose(a)end function getName(a)return g.panelNameConst.bagItemChoosePanel
end end)_R("game/modules/bag/components/bagSellChoosePanel/BagSellChoosePanel",function(...)module(...,_SU"BasePanel",
_PS)BagConsts=_RM"bag.BagConst.BagConsts"_B(_M,"ctor",4025)function _initLayout(a)a.panel=g.baseJsonUI:new(
"UI_Bag_ChoosePanel")a.img_choose1=a.panel:getUIByName("Image_choose1")a.img_choose2=a.panel:getUIByName("Image_choose2")
a.lb_quality1=a.panel:getUIByName("Label_quality1")a.lb_quality2=a.panel:getUIByName("Label_quality2")a.bt_cancel=a.panel:getUIByName(
"Button_close")a.bt_confirm=a.panel:getUIByName("Button_confirm")a:addWidget(a.panel)if a._index==BagConsts.BUTTONHEROLEGEND
or a._index==BagConsts.BUTTONHEROLEGENDFRAGMENT then a.lb_quality1:setText(lang("ui_3007"))a.lb_quality2:setText(lang(
"ui_3365"))a.lb_quality1:setColor(ccc3(0xD7,0x38,0xEE))a.lb_quality2:setColor(ccc3(0xFD,0x6C,0x1D))else a.lb_quality1:setText(
lang("zyl_bag_27"))a.lb_quality2:setText(lang("zyl_bag_28"))end a.bt_cancel:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,
true)a.bt_confirm:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a:setOutSideClose(true)a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())a:_init()end function createTabSound(a)local b={}b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Image_chooseBg1"]=g.soundConst.SOUND_SELECTED b[
"Image_chooseBg2"]=g.soundConst.SOUND_SELECTED return b end function _init(a)local b=a.panel:getSize()a.panel:setPosition(
ccp((g.config.fixSize.width-b.width)*0.5,(g.config.fixSize.height-b.height)*0.5))a.choose1=false a.choose2=false a.img_choose1:setVisible(
false)a.img_choose2:setVisible(false)end function createTabEvent(a)local b={}b["Button_close"]=function()a:close()end b[
"Button_confirm"]=function()a:confirm()end b["Image_chooseBg1"]=function()a:selected(1)end b["Image_chooseBg2"]=function()
a:selected(2)end return b end function selected(a,b)if b==1 then if a.choose1==false then a.choose1=true a.img_choose1:setVisible(
true)else a.choose1=false a.img_choose1:setVisible(false)end end if b==2 then if a.choose2==false then a.choose2=true a.img_choose2:setVisible(
true)else a.choose2=false a.img_choose2:setVisible(false)end end end function confirm(a)local b={}if a.choose1 then if a._index
==BagConsts.BUTTONHEROLEGEND or a._index==BagConsts.BUTTONHEROLEGENDFRAGMENT then table.insert(b,g.itemQualityConst.ITEN_QUALITY_PURPLE)
else table.insert(b,g.itemQualityConst.ITEN_QUALITY_BLUE)end end if a.choose2 then if a._index==BagConsts.BUTTONHEROLEGEND
or a._index==BagConsts.BUTTONHEROLEGENDFRAGMENT then table.insert(b,g.itemQualityConst.ITEN_QUALITY_ORANGE)else table.insert(
b,g.itemQualityConst.ITEN_QUALITY_PURPLE)end end if#b>0 then a._callback(b)end a:close()end function dispose(a)super.dispose(
a)a._callback=nil a.choose1=nil a.choose2=nil end function getName(a)return g.panelNameConst.bagSellChoosePanel end end)
_R("game/modules/bag/components/bagSellChoosePanel/BagSellChoosePanel2",function(...)module(...,_SU"BasePanel",_PS)
BagConsts=_RM"bag.BagConst.BagConsts"_B(_M,"ctor",4025)function _initLayout(a)a.panel=g.baseJsonUI:new(
"UI_Bag_ChoosePanel2")a.img_choose1=a.panel:getUIByName("Image_choose1")a.img_choose2=a.panel:getUIByName(
"Image_choose2")a.img_choose3=a.panel:getUIByName("Image_choose3")a.lb_quality1=a.panel:getUIByName("Label_quality1")a.lb_quality2
=a.panel:getUIByName("Label_quality2")a.lb_quality3=a.panel:getUIByName("Label_quality3")a.bt_cancel=a.panel:getUIByName(
"Button_close")a.bt_confirm=a.panel:getUIByName("Button_confirm")a:addWidget(a.panel)if a._index==BagConsts.BUTTONHEROLEGEND
or a._index==BagConsts.BUTTONHEROLEGENDFRAGMENT then a.lb_quality1:setText(lang("ui_3007"))a.lb_quality2:setText(lang(
"ui_3365"))a.lb_quality1:setColor(ccc3(0xD7,0x38,0xEE))a.lb_quality2:setColor(ccc3(0xFD,0x6C,0x1D))else a.lb_quality1:setText(
lang("zyl_bag_27"))a.lb_quality2:setText(lang("zyl_bag_28"))a.lb_quality3:setText(lang("ui_3365"))end a.bt_cancel:enableTitleStroke(
ccc3(0x5c,0x33,0x20),1,true)a.bt_confirm:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a:setOutSideClose(true)a.panel:addEvent(
a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:_init()end function createTabSound(a)local b={}b[
"Button_close"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK b[
"Image_chooseBg1"]=g.soundConst.SOUND_SELECTED b["Image_chooseBg2"]=g.soundConst.SOUND_SELECTED b["Image_chooseBg3"]=g.soundConst.SOUND_SELECTED
return b end function _init(a)local b=a.panel:getSize()a.panel:setPosition(ccp((g.config.fixSize.width-b.width)*0.5,(g.config.fixSize.height
-b.height)*0.5))a.choose1=false a.choose2=false a.choose3=false a.img_choose1:setVisible(false)a.img_choose2:setVisible(
false)a.img_choose3:setVisible(false)end function createTabEvent(a)local b={}b["Button_close"]=function()a:close()end b[
"Button_confirm"]=function()a:confirm()end b["Image_chooseBg1"]=function()a:selected(1)end b["Image_chooseBg2"]=function()
a:selected(2)end b["Image_chooseBg3"]=function()a:selected(3)end return b end function selected(a,b)if b==1 then if a.choose1
==false then a.choose1=true a.img_choose1:setVisible(true)else a.choose1=false a.img_choose1:setVisible(false)end end if
b==2 then if a.choose2==false then a.choose2=true a.img_choose2:setVisible(true)else a.choose2=false a.img_choose2:setVisible(
false)end end if b==3 then if a.choose3==false then a.choose3=true a.img_choose3:setVisible(true)else a.choose3=false a.img_choose3:setVisible(
false)end end end function confirm(a)local b={}if a.choose1 then if a._index==BagConsts.BUTTONHEROLEGEND or a._index==
BagConsts.BUTTONHEROLEGENDFRAGMENT then table.insert(b,g.itemQualityConst.ITEN_QUALITY_PURPLE)else table.insert(b,g.itemQualityConst.ITEN_QUALITY_BLUE)
end end if a.choose2 then if a._index==BagConsts.BUTTONHEROLEGEND or a._index==BagConsts.BUTTONHEROLEGENDFRAGMENT then
table.insert(b,g.itemQualityConst.ITEN_QUALITY_ORANGE)else table.insert(b,g.itemQualityConst.ITEN_QUALITY_PURPLE)end end
if a.choose3 then if a._index==BagConsts.BUTTONHEROLEGEND or a._index==BagConsts.BUTTONHEROLEGENDFRAGMENT then table.insert(
b,g.itemQualityConst.ITEN_QUALITY_ORANGE)else table.insert(b,g.itemQualityConst.ITEN_QUALITY_ORANGE)end end if#b>0 then
a._callback(b)end a:close()end function dispose(a)super.dispose(a)a._callback=nil a.choose1=nil a.choose2=nil a.choose3=
nil end function getName(a)return g.panelNameConst.bagSellChoosePanel2 end end)_R(
"game/modules/bag/components/itemGroupChoosePanel/ItemGroupChooseCell",function(...)module(...,_SU"BaseListViewCell",_PS)
UIEffectUtil=_RU"UIEffectUtil"function ctor(a)super.ctor(a)a._panel=g.baseJsonUI:new("UI_Bag_GroupChooseCell")a:addChild(
a._panel)a:setSize(a._panel:getSize())a._panel:setTouchEnabled(false)a.imageIcon=a._panel:getUIByName("Image_icon")a._imageChoose
=a._panel:getUIByName("Image_choose")end function setData(a,b,c)super.setData(a,b,c)a.data=b a.data.index=c a.index=c a.id
=b.id a._item=b.item a:_update()end function _update(a)a._imageChoose:setVisible(a.id==a.index)if a._icon then a._icon:removeFromParentAndCleanup(
true)a._icon=nil end if a._item then a._icon=g.priceIconFactory:createIconByTable(a._item,g.priceTypeConst.TYPE_5,true)
else a._icon=a:_creatIconPlus()end a.imageIcon:addChild(a._icon)end _B(_M,"setChosen",929,"_creatIconPlus",5158)end)_R(
"game/modules/bag/components/itemGroupChoosePanel/ItemGroupChooseFromCell",function(...)module(...,_SU"BaseListViewCell",
_PS)function ctor(a)super.ctor(a)a._panel=g.baseJsonUI:new("UI_Bag_ItemGroupChooseCell")a:addChild(a._panel)a:setSize(a._panel:getSize())
a._panel:setTouchEnabled(false)a._icon=a._panel:getUIByName("Image_icon")a._imageChoose=a._panel:getUIByName(
"Image_choose")a._imageChooseBg=a._panel:getUIByName("Image_chooseBg")a._imageLock=a._panel:getUIByName(
"Image_chooseLock")a._imageLock:setTouchEnabled(true)a._labelName=a._panel:getUIByName("Label_item")a._panel:addEvent({
Image_chooseBg=function()sendNotification(g.noteConst.NOTE_ITEM_GROUP_CHOOSE_SELECT,a.index)end,Image_chooseLock=
function()if a.limit then g.alertSuspend:showAlert(a.limit..lang("translate_2491"))end end})a._panel:addTouchBeginSoundMap({
Image_chooseBg=g.soundConst.SOUND_UI_NORMAL_CLICK,Image_chooseLock=g.soundConst.SOUND_UI_NORMAL_CLICK})end function
setData(a,b,c)super.setData(a,b,c)a.data=b a.index=c a.limit=b.limit a.id=b.id a._item=b.item a:_update()end function
_update(a)if a.limit and a.limit>g.mainData.userdata.level then a._imageLock:setVisible(true)a._imageChooseBg:setTouchEnabled(
false)a._imageChoose:setVisible(false)else a._imageLock:setVisible(false)a._imageChooseBg:setTouchEnabled(true)a._imageChoose:setVisible(
a.id==a.index)end if a._item then local b=g.priceIconFactory:createIconByTable(a._item,g.priceTypeConst.TYPE_5,true,2,
false,true)a._icon:addChild(b)a._labelName:setText(g.priceIconFactory:getPriceNameByTypeAndID(a._item[1],a._item[2]))a._labelName:setColor(
ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(a._item[1],a._item[2]))))
end end _B(_M,"setChosen",929)end)_R("game/modules/bag/components/itemGroupChoosePanel/ItemGroupChoosePanel",function(
...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ItemGroupChooseCell=_RM
"bag.components.itemGroupChoosePanel.ItemGroupChooseCell"ItemGroupChooseFromCell=_RM
"bag.components.itemGroupChoosePanel.ItemGroupChooseFromCell"function ctor(a,b,c)super.ctor(a,b)if type(c)~="table"then
if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.result=c.result and clone(c.result)or{}a.rewards
=c.rewards or{}a.limits=c.limits or{}a._cb=c.cb a._chosenId=c.id or 1 a.title=c.title or lang("ui_236")a.des=c.des or
lang("ui_237")a:initLayout()a:setOutSideClose(true)regNotification(g.noteConst.NOTE_ITEM_GROUP_CHOOSE_SELECT,a.onItemChosen,
a)end function getName(a)return g.panelNameConst.itemGroupChoosePanel end function initLayout(a)a._panel=g.baseJsonUI:new(
"UI_Bag_ItemGroupChoose")a:addWidget(a._panel)a._labelTitle=a._panel:getUIByName("Label_title")a._labelDes=a._panel:getUIByName(
"Label_describe")a._labelTitle:setText(a.title)a._labelDes:setText(a.des)a._listView=a._panel:getUIByName(
"ListView_group")a._listViewX=a._listView:getPositionX()a._listViewLength=a._listView:getSize().width a._listViewAdapter
=ListViewWithBaseCellAdapter:new()local b=#a.rewards local c=20 local d=(112+c)*b-c if d<a._listViewLength then a._listView:setPositionX(
a._listViewX+(a._listViewLength-d)/2)end a._listViewAdapter:regUI(a._listView,nil,112,c,1,112,0)a._listViewAdapter:regCellCreater(
a._cellCreater,a)a._listViewAdapter:regCellSelectedCallBack(a._onCellSelected,a)a._listViewFrom=a._panel:getUIByName(
"ListView_show")a._listViewFromX=a._listViewFrom:getPositionX()a._listViewFromLength=a._listViewFrom:getSize().width a._listViewAdapterFrom
=ListViewWithBaseCellAdapter:new()a._listViewAdapterFrom:regCellCreater(a._cellCreater2,a)a:initListView()a._listViewAdapter:jumpToIndex(
a._chosenId)a:updateListViewBelow()a._panel:addEvent(a:_createEventTab())a._panel:addTouchBeginSoundMap(a:_createTabSound())
end function initListView(a)local b={}for c=1,#a.rewards do local d=a.result[c]table.insert(b,{item=d and a.rewards[c][d],
id=a._chosenId})end a._listViewAdapter:resetData(b)end _B(_M,"_onCellSelected",7051)function updateListViewBelow(a)local
b=a._chosenId local c=a.rewards[b]local d=#c local e=20 local f=(105+e)*d-e if f<a._listViewFromLength then a._listViewFrom:setPositionX(
a._listViewFromX+(a._listViewFromLength-f)/2)else a._listViewFrom:setPositionX(a._listViewFromX)end e=20 a._listViewAdapterFrom:regUI(
a._listViewFrom,nil,105,e,1,204,0)local g={}for h=1,d do local i=a.limits[b]table.insert(g,{item=c[h],limit=i and i[h],
id=a.result[b]})end a._listViewAdapterFrom:resetData(g)if a.result[b]and a.result[b]>1 then a._listViewAdapterFrom:jumpToIndex(
a.result[b]-1)else a._listViewAdapterFrom:jumpToIndex(1)end end _B(_M,"_createEventTab",4193,"_createTabSound",1933)
function _cellCreater(a,b,c)local d=a._listViewAdapter:getCellByCellTypeFromPool("ItemGroupChooseCell")if d~=nil then
return d end d=ItemGroupChooseCell:new()d:setCellType("ItemGroupChooseCell")return d end function _cellCreater2(a,b,c)
local d=a._listViewAdapterFrom:getCellByCellTypeFromPool("ItemGroupChooseFromCell")if d~=nil then return d end d=
ItemGroupChooseFromCell:new()d:setCellType("ItemGroupChooseFromCell")return d end _B(_M,"onItemChosen",7194,"dispose",
1748)end)_R("game/modules/bag/components/bagArmTip/BagArmTipPanel",function(...)module(...,seeall("ui.BasePanel"),
package.seeall)ArmInfoPanel=require("ui.itemsTipsUI.arm.ArmInfoPanel")function ctor(self,options,...)super.ctor(self,
options,...)local arg={...}if type(arg[1])~="table"then if self.abortCtor then self:abortCtor()else self._closedDuringCtor
=true end return end self:_initLayout(arg[1])end function _initLayout(self,item)self.panel=g.baseJsonUI:new(
"UI_Tips_ArmTipsPanel")self.panel_show=self.panel:getUIByName("Panel_show")self:addWidget(self.panel)self.panel:addEvent(
self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())local size=self.panel:getSize()self.panel:setPosition(
ccp((g.config.fixSize.width-size.width)*0.5,(g.config.fixSize.height-size.height)*0.5))self.panelArmInfo=ArmInfoPanel:new({
data=item,closeCb=self.close,closeCbParam=self})self.panel_show:addChild(self.panelArmInfo)end function setTitleName(
self,type)if type==g.itemConsts.ITEM_TYPE_ARM then self.lb_title:setText(lang("zyl_bag_18"))elseif type==g.itemConsts.ITEM_TYPE_TREASURE
then self.lb_title:setText(lang("zyl_bag_19"))end end function createTabEvent(self)local tab={}tab["Button_return"]=
function()self:close()end return tab end function createTabSound(self)local tab={}tab["Button_return"]=g.soundConst.SOUND_UI_NORMAL_CLOSE
return tab end function dispose(self)self.panelArmInfo:removeRes()super.dispose(self)end function getName(self)return g.panelNameConst.bagArmTipPanel
end end)_R("game/modules/bag/components/bagAwakeTip/BagAwakeTipPanel",function(...)module(...,seeall("ui.BasePanel"),
package.seeall)AwakeInfoPanel=require("ui.itemsTipsUI.awake.AwakeInfoPanel")function ctor(self,options,...)super.ctor(
self,options,...)local arg={...}if type(arg[1])~="table"then if self.abortCtor then self:abortCtor()else self._closedDuringCtor
=true end return end self:_initLayout(arg[1])end function _initLayout(self,item)self.panel=g.baseJsonUI:new(
"UI_privateTreasure_infoBg")self.panel_show=self.panel:getUIByName("Panel_show")self:addWidget(self.panel)self.panel:addEvent(
self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())local size=self.panel:getSize()self.panel:setPosition(
ccp((g.config.fixSize.width-size.width)*0.5,(g.config.fixSize.height-size.height)*0.5))self.panelArmInfo=AwakeInfoPanel:new({
data=item,closeCb=self.close,closeCbParam=self})self.panel_show:addChild(self.panelArmInfo)end function createTabEvent(
self)local tab={}tab["Button_return"]=function()self:close()end return tab end function createTabSound(self)local tab={}
tab["Button_return"]=g.soundConst.SOUND_UI_NORMAL_CLOSE return tab end function dispose(self)super.dispose(self)end
function getName(self)return g.panelNameConst.bagAwakeTipPanel end end)_R(
"game/modules/bag/components/bagItemBatchUse/BagItemBatchUsePanel",function(...)module(...,seeall("ui.BasePanel"),
package.seeall)PageNavigator=require("ui.PageNavigatorUI")BaseItemIcon=require("game.struct.itemIcon.BaseItemIcon")
BagItemProxy=require("game.modules.bag.bagItem.BagItemProxy")USEMAX=100000 function ctor(self,options,...)super.ctor(self,
options,...)self.proxy=BagItemProxy:ins()local arg={...}if type(arg[1])~="table"then if self.abortCtor then self:abortCtor()
else self._closedDuringCtor=true end return end self._data=arg[1]self:init()end function init(self)self.panel=g.baseJsonUI:new(
"UI_Bag_ItemUsePanel")self.img_icon=self.panel:getUIByName("Image_icon")self.lb_name=self.panel:getUIByName("Label_name")
self.lb_have=self.panel:getUIByName("Label_ownNum")self.lb_nums=self.panel:getUIByName("Label_num")self.bt_use=self.panel:getUIByName(
"Button_use")self.bt_use:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)g.util.addLabelStroke(self.lb_name,ccc3(0,0,0))
self:addWidget(self.panel)self:setOutSideClose(true)self._pageNavigator=PageNavigator:new()self._pageNavigator:regUI(
self.panel:getUIByName("Button_reduce"),self.panel:getUIByName("Button_add"),self.lb_nums,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)
self.panel:addEvent(self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())self:setItemInfo(self._data)
end function setItemInfo(self,iteminfo)self:addItemIcon(iteminfo)self.lb_name:setText(iteminfo.dbItem.name)self.lb_name:setColor(
ccc3(g.qualityColourConst.getColourByQualityId(iteminfo.dbItem.quality)))self.lb_have:setText(iteminfo.num)self._pageNavigator:regPageInfo(
iteminfo.num<=USEMAX and iteminfo.num or USEMAX,1)end function addItemIcon(self,itemInfo)if self.itemIcon==nil then self.itemIcon
=BaseItemIcon:new()self.itemIcon:setItemInfo(itemInfo,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)self.img_icon:addChild(
self.itemIcon)else self.img_icon:removeChild(self.itemIcon)self.itemIcon=nil self:addItemIcon(itemInfo)end end function
addTen(self)self._pageNavigator:setCurrentPage(self._pageNavigator:getCurrentPage()+10)end function reduceTen(self)self._pageNavigator:setCurrentPage(
self._pageNavigator:getCurrentPage()-10)end function createTabEvent(self)local tab={}tab["Button_use"]=function()self:useItem()
end tab["Button_add10"]=function(...)self:addTen()end tab["Button_reduce10"]=function(...)self:reduceTen()end return tab
end function createTabSound(self)local tab={}tab["Button_use"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_add10"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN
tab["Button_reduce10"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN return tab end function useItem(self)local currentNum=self._pageNavigator:getCurrentPage()
if currentNum<=USEMAX then self.proxy:useGoods(self._data.id,currentNum,{},true)else Logger.showFatal("超出最大使用量")end self:close()
end function dispose(self)self.proxy=nil self._pageNavigator=nil super.dispose(self)end function getName(self)return g.panelNameConst.bagItemBatchUsePanel
end end)
