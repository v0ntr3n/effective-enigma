local _P=require("packs.init")local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local
_SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RT=_P.rt local _RC=_P.rc local _RU=_P.ru _R(
"game/game_TM/modules_TM/bag/BaseBagPanel",function(...)module(...,_SM"bag.BaseBagPanel",_PS)super=super.super
BaseBagProxy=_RT"bag.BaseBagProxy"ResourcesFreeCombineUI=_RT"uiModule.ResourcesFreeCombineUI"BagEmptyPanel=_RT
"bag.components.bagEmpty.BagEmptyPanel"function _startMotion(a)if a._listViewAdapter then a._listViewAdapter:setTouchMovedEnabled(
true)end if a._listViewAdapter2 then a._listViewAdapter2:setTouchMovedEnabled(true)end if a._listViewAdapter3 then a._listViewAdapter3:setTouchMovedEnabled(
true)end end _BT(_M,"setBind",5148,"unBind",4250,"regNote",3457,"removeNote",5038)_B(_M,"initOthers",2898)function
createTabEvent(a)local b={}b.Button_back=function()a:close()end return b end _B(_M,"createTabSound",1817)function
refinery(a)local b=a.tabButtons.currentBtn:getTag()if b==BagConsts.BUTTONEQUIP then g.decomposeManager_TM:openLinkById(4)
elseif b==BagConsts.BUTTONFRAGMENT or b==BagConsts.BUTTONSOULFRAGMENT or b==BagConsts.BUTTONAWAKEFRAGMENT or b==
BagConsts.BUTTONTREASUREFRAGMENT or b==BagConsts.BUTTONPETFRAGMENT or b==BagConsts.BUTTONGODFRAGMENT or b==BagConsts.BUTTONGODANIMALFRAGMENT
or b==BagConsts.BUTTONHEROLEGEND or b==BagConsts.BUTTONHEROLEGENDFRAGMENT or b==BagConsts.BUTTONBROCHUREFRAGMENT then if
#a.proxy:getItemTbByBagType(BagConsts.BAG[b])>0 then g.moduleManager.open(g.panelNameConst_TM.bagFragmentSellPanel,{
index=b})else g.alertSuspend:showAlert(lang"zyl_bag_1")end elseif b==BagConsts.BUTTONITEM then if#a.proxy:getNormalSaleItems()
>0 then g.moduleManager.open(g.panelNameConst_TM.bagFragmentSellPanel,{index=b})else g.alertSuspend:showAlert(lang
"zyl_bag_1")end elseif b==BagConsts.BUTTONTREASURE then g.decomposeManager_TM:openLinkById(5)elseif b==BagConsts.BUTTONSOUL
then g.decomposeManager_TM:openLinkById(3)elseif b==BagConsts.BUTTONAWAKE then g.decomposeManager_TM:openLinkById(8)
elseif b==BagConsts.BUTTONSPIRIT then g.decomposeManager_TM:openLinkById(12)elseif b==BagConsts.BUTTONPET then g.decomposeManager_TM:openLinkById(
10)elseif b==BagConsts.BUTTONGOD then g.decomposeManager_TM:openLinkById(14)elseif b==BagConsts.BUTTONGODANIMAL then g.decomposeManager_TM:openLinkById(
15)elseif b==BagConsts.BUTTONBROCHURE then g.decomposeManager_TM:openLinkById(18)elseif b==BagConsts.BUTTONYANWU then g.decomposeManager_TM:openLinkById(
19)end end _BT(_M,"getBagDBById",1357)function openGrid(a)local b,c,d=a:getGridStatus()if d.buy_storage_limit<=c and g.mainData_TM.userdata.vip
==g.databaseManager.vipReader:getMaxVipLevel()then g.alertSuspend:showAlert(lang"zyl_bag_2")return end local e=function()
if g.mainData_TM.userdata.vip==g.databaseManager.vipReader:getMaxVipLevel()then g.alertSuspend:showAlert(lang"zyl_bag_3")
return else g.moduleManager.open(g.panelNameConst_TM.vipPanel)end end a:openGridTips()end function getGridStatus(a)local
b,c local d=a.tabButtons.currentBtn:getTag()if d==BagConsts.BUTTONEQUIP then b=BagConsts.DB_BAG_ARM c=g.mainData_TM.bagData.bagArmGridOpenTimes
elseif d==BagConsts.BUTTONTREASURE then b=BagConsts.DB_BAG_TREASURE c=g.mainData_TM.bagData.bagTreasureGridOpenTimes
elseif d==BagConsts.BUTTONSOUL then b=BagConsts.DB_BAG_HERO c=g.mainData_TM.userdata.hero_bag_buy_times elseif d==
BagConsts.BUTTONAWAKE then b=BagConsts.DB_BAG_AWAKE c=g.mainData_TM.bagData.bagAwakeGridOpenTimes elseif d==BagConsts.BUTTONSPIRIT
then b=BagConsts.DB_BAG_SPIRIT c=g.mainData_TM.bagData.bagSpiritGridOpenTimes elseif d==BagConsts.BUTTONPET then b=
BagConsts.DB_BAG_PET c=g.mainData_TM.bagData.bagPetGridOpenTimes elseif d==BagConsts.BUTTONGOD then b=BagConsts.DB_BAG_GOD
c=g.mainData_TM.bagData.bagGodGridOpenTimes elseif d==BagConsts.BUTTONGODANIMAL then b=BagConsts.DB_BAG_GOD_ANIMAL c=g.mainData_TM.bagData.bagGodAnimalGridOpenTimes
elseif d==BagConsts.BUTTONGEM then b=BagConsts.DB_BAG_GEM c=g.mainData_TM.bagData.bagGemGridOpenTimes elseif d==
BagConsts.BUTTONYANWUSOUL then b=BagConsts.DB_BAG_YANWU_SOUL c=g.mainData_TM.bagData.bagYanWuSoulGridOpenTimes elseif d
==BagConsts.BUTTONCOUNSELLOR then b=BagConsts.DB_BAG_COUNSELLOR c=0 elseif d==BagConsts.BUTTONCOUNSELLORARM then b=
BagConsts.DB_BAG_COUNSELLOR_ARM c=g.mainData_TM.bagData.bagCounsellorArmGridOpenTimes end local e=a:getBagDBById(b)
return b,c,e end function openGridTips(a)local b,c,d=a:getGridStatus()local e=a:getCurrentOpenGridGold(c,d.buy_storage_price)
local f=string.format(lang"zyl_bag_4",e,d.buy_storage,BagConsts.BAGNAME[b])if d.buy_storage_limit<=c then g.alertSuspend:showAlert(
lang"zyl_bag_5")return true end local h=function()if d.buy_storage_limit<=c then g.alertSuspend:showAlert(lang
"zyl_bag_5")return elseif g.spendManager_TM:checkIsEnoughByInfo(g.priceTypeConst.GOLD,e,true)then if b==BagConsts.DB_BAG_HERO
then a.proxy:openHeroGrid(e)else a.proxy:openGrid(BagConsts.BAG[b],d.buy_storage,e)end end end local i={cancelCb=nil,
sureCb=h,tip1=f,tip2=lang"zyl_bag_6",spendNum=e,title=lang"bag_tip",cancelBtnText=lang"bag_cancel",sureBtnText=lang
"bag_confirm"}g.moduleManager.open(g.panelNameConst_TM.spendGoldPanel,i)end function emptyStatus(a,b)if not b then if a._emptyPanel
==nil then a._emptyPanel=BagEmptyPanel:new{data=a.tabButtons.currentBtn:getTag()}a._emptyPanel:setPosition(ccp(150,180))
a:addWidget(a._emptyPanel)else a._emptyPanel:removeFromParentAndCleanup(true)a._emptyPanel=nil a:emptyStatus(b)end else
if a._emptyPanel then a._emptyPanel:removeFromParentAndCleanup(true)a._emptyPanel=nil end end end function _update(a)a._dataIsChange
=true if a._stopNoter==false then a:update_Items()a:updateRedPoint()end end _B(_M,"bindBagDataAdd",829,"bindNumChange",
829,"bindBagDataRemove",829,"createRedIcon",5213,"getName",2)end)_R("game/game_TM/modules_TM/bag/BaseBagProxy",function(
...)BagConsts=_RM"bag.BagConst.BagConsts"module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951,"ctor",223)function essentialData(
a)return{g.mainData_TM.userdata,g.mainData_TM.bagData,g.mainData_TM.copyData,g.mainData_TM.heroFormationData,g.mainData_TM.herosData,
g.mainData_TM.heroLegendBookData}end function getItemTbByBagType(a,b)local c={}for d,e in pairs(a:getBagMapByBagType(b))
do table.insert(c,e)end if b==BagConsts.BAG_ARM then for f,h in ipairs(g.mainData_TM.heroFormationData:getAllArms())do
table.insert(c,h)end elseif b==BagConsts.BAG_TREASURE then for i,j in ipairs(g.mainData_TM.heroFormationData:getAllTreasures())
do table.insert(c,j)end elseif b==BagConsts.BAG_AWAKE then for k,l in ipairs(g.mainData_TM.heroFormationData:getAllAwakes())
do table.insert(c,l)end elseif b==BagConsts.BAG_SPIRIT then for m,n in ipairs(g.mainData_TM.heroFormationData:getAllSpirits())
do table.insert(c,n)end elseif b==BagConsts.BAG_PET then for o,p in ipairs(g.mainData_TM.heroFormationData:getAllPets())
do table.insert(c,p)end elseif b==BagConsts.BAG_GOD then for q,r in ipairs(g.mainData_TM.heroFormationData:getAllGodArms())
do table.insert(c,r)end elseif b==BagConsts.BAG_GOD_ANIMAL then for s,t in ipairs(g.mainData_TM.heroFormationData:getAllGodAnimals())
do table.insert(c,t)end elseif b==BagConsts.BAG_BROCHURE then for u,v in ipairs(g.mainData_TM.heroFormationData:getAllBrochures())
do table.insert(c,v)end elseif b==BagConsts.BAG_SOUL_SKILL then for w,x in ipairs(g.mainData_TM.heroFormationData:getAllSoulSkills())
do table.insert(c,x)end elseif b==BagConsts.BAG_YANWU then for y,z in ipairs(g.mainData_TM.heroFormationData:getAllYanWu())
do table.insert(c,z)end elseif b==BagConsts.BAG_YANWU_SOUL then for A,B in ipairs(g.mainData_TM.heroFormationData:getAllYanWuSoul())
do table.insert(c,B)end elseif b==BagConsts.BAG_COUNSELLOR then for C,D in pairs(g.mainData_TM.heroFormationData.counsellor)
do if D:getCounsellorItem()then table.insert(c,D:getCounsellorItem())end end elseif b==BagConsts.BAG_COUNSELLOR_ARM then
for E,F in pairs(g.mainData_TM.heroFormationData.counsellor)do for G,H in pairs(F.arms)do table.insert(c,H)end end
elseif b==BagConsts.BAG_SOUL_STONE then for I,J in ipairs(g.mainData_TM.heroFormationData.soulStone)do for K,L in pairs(
J.soulStone)do table.insert(c,L)end end elseif b==BagConsts.BAG_SOUL_JADE then for M,N in ipairs(g.mainData_TM.heroFormationData.soulJade)
do for O,P in pairs(N.soulStone)do table.insert(c,P)end end end if b==BagConsts.BAG_ITEM then a:sortItemBagData(c)elseif
b==BagConsts.BAG_ARM then a:sortArmBagData(c)elseif b==BagConsts.BAG_FRAGMENT then a:sortFragmentBagData(c)elseif b==
BagConsts.BAG_TREASURE then a:sortTreasureBagData(c)elseif b==BagConsts.BAG_SOUL_FRAGMENT then a:sortSoulFragmentBagData(
c)elseif b==BagConsts.BAG_SOUL then a:sortSoulBagData(c)elseif b==BagConsts.BAG_AWAKE then a:sortAwakeBagData(c)elseif b
==BagConsts.BAG_AWAKE_FRAGMENT then a:sortAwakeFragmentBagData(c)elseif b==BagConsts.BAG_TREASURE_FRAGMENT then a:sortTreasureFragmentBagData(
c)elseif b==BagConsts.BAG_SPIRIT then a:sortSpiritBagData(c)elseif b==BagConsts.BAG_PET then a:sortPetBagData(c)elseif b
==BagConsts.BAG_PET_FRAGMENT then a:sortPetFragmentBagData(c)elseif b==BagConsts.BAG_GOD then a:sortGodBagData(c)elseif
b==BagConsts.BAG_GOD_FRAGMENT then a:sortGodFragmentBagData(c)elseif b==BagConsts.BAG_GOD_ANIMAL then a:sortGodAnimalBagData(
c)elseif b==BagConsts.BAG_GOD_ANIMAL_FRAGMENT then a:sortGodAnimalFragmentBagData(c)elseif b==BagConsts.BAG_HERO_LEGEND
then a:sortHeroLegendBagData(c)elseif b==BagConsts.BAG_HERO_LEGEND_FRAGMENT then a:sortHeroLegendFragmentBagData(c)
elseif b==BagConsts.BAG_BROCHURE then a:sortBrochureBagData(c)elseif b==BagConsts.BAG_BROCHURE_FRAGMENT then a:sortBrochureFragmentBagData(
c)elseif b==BagConsts.BAG_YANWU then a:sortYanWuBagData(c)elseif b==BagConsts.BAG_YANWU_FRAGMENT then a:sortYanWuFragmentBagData(
c)elseif b==BagConsts.BAG_YANWU_SOUL then a:sortYanWuSoulBagData(c)elseif b==BagConsts.BAG_COUNSELLOR then a:sortCounsellorBagData(
c)elseif b==BagConsts.BAG_COUNSELLOR_FRAGMENT then a:sortCounsellorFragmentBagData(c)elseif b==BagConsts.BAG_COUNSELLOR_ARM
then a:sortCounsellorArmBagData(c)elseif b==BagConsts.BAG_COUNSELLOR_ARM_FRAGMENT then a:sortCounsellorArmFragmentBagData(
c)elseif b==BagConsts.BAG_SOUL_STONE then a:sortSoulStoneBagData(c)elseif b==BagConsts.BAG_SOUL_STONE_FRAGMENT then a:sortSoulStoneFragmentBagData(
c)end return c end _B(_M,"sortYanWuSoulBagData",7515)_BT(_M,"getNormalSaleItems",6211,"getBagMapByBagType",5006)function
getAllHeroIds(a)local b={}local c=a:getItemTbByBagType(BagConsts.BAG_SOUL)for d,e in ipairs(c)do table.insert(b,e.hid)
end return b end _B(_M,"openGrid",4967)function onOpenGrid(a,b,c,d,e)if b=="ok"then AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
local f=g.databaseManager.bagDBReader:getBagById(BagConsts.BAGMAPTOID[d])if d==BagConsts.BAG_ARM then g.mainData_TM.bagData.bagArmGridOpenTimes
=g.mainData_TM.bagData.bagArmGridOpenTimes+1 elseif d==BagConsts.BAG_TREASURE then g.mainData_TM.bagData.bagTreasureGridOpenTimes
=g.mainData_TM.bagData.bagTreasureGridOpenTimes+1 elseif d==BagConsts.BAG_AWAKE then g.mainData_TM.bagData.bagAwakeGridOpenTimes
=g.mainData_TM.bagData.bagAwakeGridOpenTimes+1 elseif d==BagConsts.BAG_SPIRIT then g.mainData_TM.bagData.bagSpiritGridOpenTimes
=g.mainData_TM.bagData.bagSpiritGridOpenTimes+1 elseif d==BagConsts.BAG_PET then g.mainData_TM.bagData.bagPetGridOpenTimes
=g.mainData_TM.bagData.bagPetGridOpenTimes+1 elseif d==BagConsts.BAG_GOD then g.mainData_TM.bagData.bagGodGridOpenTimes=
g.mainData_TM.bagData.bagGodGridOpenTimes+1 elseif d==BagConsts.BAG_GOD_ANIMAL then g.mainData_TM.bagData.bagGodAnimalGridOpenTimes
=g.mainData_TM.bagData.bagGodAnimalGridOpenTimes+1 elseif d==BagConsts.BAG_GEM then g.mainData_TM.bagData.bagGemGridOpenTimes
=g.mainData_TM.bagData.bagGemGridOpenTimes+1 elseif d==BagConsts.BAG_YANWU_SOUL then g.mainData_TM.bagData.bagYanWuSoulGridOpenTimes
=g.mainData_TM.bagData.bagYanWuSoulGridOpenTimes+1 elseif d==BagConsts.BAG_COUNSELLOR_ARM then g.mainData_TM.bagData.bagCounsellorArmGridOpenTimes
=g.mainData_TM.bagData.bagCounsellorArmGridOpenTimes+1 end g.alertSuspend:showAlert(string.format(lang("zyl_bag_10"),f.buy_storage,
BagConsts.BAGNAMEMAP[d]))g.spendManager_TM:spendByInfo(g.priceTypeConst.GOLD,e)sendNotification(g.noteConst_TM.BAG_OPENSLOTCALL)
end end _BT(_M,"openGridmethodName",290,"getCurrentGridNumByBagType",1363,"getGridMaxNum",1362)function
sortTreasureFragmentBagData(a,b)table.sort(b,function(a,b)local c=a:isComposeTreasure()local d=b:isComposeTreasure()if c
==true and d==false then return true elseif c==false and d==true then return false end if a.dbItem.quality~=b.dbItem.quality
then return a.dbItem.quality>b.dbItem.quality end if a.num~=b.num then return a.num>b.num end if a.templateId~=b.templateId
then return a.templateId<b.templateId end end)end _B(_M,"sortSpiritBagData",7235,"sortYanWuBagData",7235,
"sortBrochureBagData",7440)function sortBrochureFragmentBagData(a,b)table.sort(b,function(a,b)local c=a:isComposeBrochure()
local d=b:isComposeBrochure()if c==true and d==false then return true elseif c==false and d==true then return false end
if a.dbItem.quality~=b.dbItem.quality then return a.dbItem.quality>b.dbItem.quality end if a.num~=b.num then return a.num
>b.num end if a.templateId~=b.templateId then return a.templateId<b.templateId end end)end function sortPetBagData(a,b)
table.sort(b,function(a,b)local c=a:getHeroInfo()local d=b:getHeroInfo()if c and d==nil then return true elseif c==nil
and d then return false end if a.dbItem.quality~=b.dbItem.quality then return a.dbItem.quality>b.dbItem.quality end if a.progress_level
~=b.progress_level then return a.progress_level>b.progress_level end if a.reinforce_level~=b.reinforce_level then return
a.reinforce_level>b.reinforce_level end if a.dbItem.item_class~=b.dbItem.item_class then return a.dbItem.item_class>b.dbItem.item_class
end if a.templateId~=b.templateId then return a.templateId<b.templateId end end)end function sortGodAnimalBagData(a,b)
table.sort(b,function(a,b)local c=a:getIsBindFormation()or false local d=b:getIsBindFormation()or false if c and d==
false then return true elseif c==false and d then return false end if a.dbItem.quality~=b.dbItem.quality then return a.dbItem.quality
>b.dbItem.quality end if a.progress_level~=b.progress_level then return a.progress_level>b.progress_level end if a.star_level
~=b.star_level then return a.star_level>b.star_level end if a.reinforce_level~=b.reinforce_level then return a.reinforce_level
>b.reinforce_level end if a.dbItem.item_class~=b.dbItem.item_class then return a.dbItem.item_class>b.dbItem.item_class
end if a.templateId~=b.templateId then return a.templateId<b.templateId end end)end function sortPetFragmentBagData(a,b)
table.sort(b,function(a,b)local c=a:isComposePet()local d=b:isComposePet()if c==true and d==false then return true
elseif c==false and d==true then return false end if a.dbItem.quality~=b.dbItem.quality then return a.dbItem.quality>b.dbItem.quality
end if a.num~=b.num then return a.num>b.num end if a.templateId~=b.templateId then return a.templateId<b.templateId end
end)end function sortGodAnimalFragmentBagData(a,b)table.sort(b,function(a,b)local c=a:isComposeGodAnimal()local d=b:isComposeGodAnimal()
if c==true and d==false then return true elseif c==false and d==true then return false end if a.dbItem.quality~=b.dbItem.quality
then return a.dbItem.quality>b.dbItem.quality end if a.num~=b.num then return a.num>b.num end if a.templateId~=b.templateId
then return a.templateId<b.templateId end end)end function sortYanWuFragmentBagData(a,b)table.sort(b,function(a,b)local
c=a:isComposeYanWu()local d=b:isComposeYanWu()if c==true and d==false then return true elseif c==false and d==true then
return false end if a.dbItem.quality~=b.dbItem.quality then return a.dbItem.quality>b.dbItem.quality end if a.num~=b.num
then return a.num>b.num end if a.templateId~=b.templateId then return a.templateId<b.templateId end end)end function
sortHeroLegendFragmentBagData(a,b)table.sort(b,function(a,b)local c=a:isComposeHeroLegend()local d=b:isComposeHeroLegend()
if c==true and d==false then return true elseif c==false and d==true then return false end if a.dbItem.quality~=b.dbItem.quality
then return a.dbItem.quality>b.dbItem.quality end if a.num~=b.num then return a.num>b.num end if a.templateId~=b.templateId
then return a.templateId<b.templateId end end)end function sortBrochureFragmentBagData(a,b)table.sort(b,function(a,b)
local c=a:isComposeBrochure()local d=b:isComposeBrochure()if c==true and d==false then return true elseif c==false and d
==true then return false end if a.dbItem.quality~=b.dbItem.quality then return a.dbItem.quality>b.dbItem.quality end if
a.num~=b.num then return a.num>b.num end if a.templateId~=b.templateId then return a.templateId<b.templateId end end)end
_B(_M,"sortHeroLegendBagData",6450)function sortGodFragmentBagData(a,b)table.sort(b,function(a,b)local c=a:isComposeGod()
local d=b:isComposeGod()if c==true and d==false then return true elseif c==false and d==true then return false end if a.dbItem.quality
~=b.dbItem.quality then return a.dbItem.quality>b.dbItem.quality end if a.num~=b.num then return a.num>b.num end if a.templateId
~=b.templateId then return a.templateId<b.templateId end end)end _B(_M,"sortAwakeFragmentBagData",7290)function
sortItemBagData(a,b)table.sort(b,function(a,b)local c=a:isComposeItem()local d=b:isComposeItem()if c==true and d==false
then return true elseif c==false and d==true then return false end if a.tempItemType~=b.tempItemType then return a.tempItemType
>b.tempItemType end if a.dbItem.quality~=b.dbItem.quality then return a.dbItem.quality>b.dbItem.quality end if a.templateId
~=b.templateId then return a.templateId<b.templateId end return a.num>b.num end)end function sortArmBagData(a,b)table.sort(
b,function(a,b)local c=a:getHeroInfo()local d=b:getHeroInfo()if c and d==nil then return true elseif c==nil and d then
return false end if a.dbItem.quality~=b.dbItem.quality then return a.dbItem.quality>b.dbItem.quality end if a.dbItem.item_class
~=b.dbItem.item_class then return a.dbItem.item_class>b.dbItem.item_class end if a.progress_level~=b.progress_level then
return a.progress_level>b.progress_level end if a.reinforce_level~=b.reinforce_level then return a.reinforce_level>b.reinforce_level
end if a.type~=b.type then return a.type<b.type end if a.templateId~=b.templateId then return a.templateId<b.templateId
end end)end function sortCounsellorBagData(a,b)table.sort(b,function(a,b)local c=a.formationPos local d=b.formationPos
if c and d==nil then return true elseif c==nil and d then return false end if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality>b.dbItem.quality end if a.dbItem.item_class~=b.dbItem.item_class then return a.dbItem.item_class
>b.dbItem.item_class end if a.advance_level~=b.advance_level then return a.advance_level>b.advance_level end if a.reinforce_level
~=b.reinforce_level then return a.reinforce_level>b.reinforce_level end if a.templateId~=b.templateId then return a.templateId
<b.templateId end end)end function sortCounsellorArmBagData(a,b)table.sort(b,function(a,b)local c=a:getCounsellorItem()
local d=b:getCounsellorItem()if c and d==nil then return true elseif c==nil and d then return false end if a.dbItem.quality
~=b.dbItem.quality then return a.dbItem.quality>b.dbItem.quality end if a.dbItem.item_class~=b.dbItem.item_class then
return a.dbItem.item_class>b.dbItem.item_class end if a.advance_level~=b.advance_level then return a.advance_level>b.advance_level
end if a.reinforce_level~=b.reinforce_level then return a.reinforce_level>b.reinforce_level end if a.type~=b.type then
return a.type<b.type end if a.templateId~=b.templateId then return a.templateId<b.templateId end end)end function
sortSoulStoneBagData(a,b)table.sort(b,function(a,b)local c=a.formationPos local d=b.formationPos if c and d==nil then
return true elseif c==nil and d then return false end if a.dbItem.quality~=b.dbItem.quality then return a.dbItem.quality
>b.dbItem.quality end if a.dbItem.item_class~=b.dbItem.item_class then return a.dbItem.item_class>b.dbItem.item_class
end if a.advance_level~=b.advance_level then return a.advance_level>b.advance_level end if a.reinforce_level~=b.reinforce_level
then return a.reinforce_level>b.reinforce_level end if a.type~=b.type then return a.type<b.type end if a.templateId~=b.templateId
then return a.templateId<b.templateId end end)end function sortAwakeBagData(a,b)table.sort(b,function(a,b)local c=a:getHeroInfo()
local d=b:getHeroInfo()if c and d==nil then return true elseif c==nil and d then return false end if a.dbItem.quality~=b.dbItem.quality
then return a.dbItem.quality>b.dbItem.quality end if a.dbItem.item_class~=b.dbItem.item_class then return a.dbItem.item_class
>b.dbItem.item_class end if a.progress_level~=b.progress_level then return a.progress_level>b.progress_level end if a.templateId
~=b.templateId then return a.templateId<b.templateId end end)end function sortGodBagData(a,b)table.sort(b,function(a,b)
local c=a:getHeroInfo()local d=b:getHeroInfo()if c and d==nil then return true elseif c==nil and d then return false end
if a.dbItem.quality~=b.dbItem.quality then return a.dbItem.quality>b.dbItem.quality end if a.upgrade_level~=b.upgrade_level
then return a.upgrade_level>b.upgrade_level end if a.templateId~=b.templateId then return a.templateId<b.templateId end
end)end _B(_M,"sortFragmentBagData",7290,"sortCounsellorFragmentBagData",6450,"sortCounsellorArmFragmentBagData",6450)
function sortSoulStoneFragmentBagData(a,b)table.sort(b,function(a,b)if a.dbItem.type~=b.dbItem.type then return a.dbItem.type
<b.dbItem.type end if a.dbItem.quality~=b.dbItem.quality then return a.dbItem.quality>b.dbItem.quality end if a.num~=b.num
then return a.num>b.num end if a.templateId~=b.templateId then return a.templateId<b.templateId end end)end _B(_M,
"sortTreasureBagData",7440)function sortSoulFragmentBagData(a,b)table.sort(b,function(a,b)local c=a:isComposeHero()local
d=b:isComposeHero()if c==true and d==false then return true elseif c==false and d==true then return false end local e=a:getFormationPos()
or false local f=b:getFormationPos()or false if e==true and f==false then return true elseif e==false and f==true then
return false end local g=a:getPartnerPos()or false local h=b:getPartnerPos()or false if g==true and h==false then return
true elseif g==false and h==true then return false end local i=a:getJiBan()and true or false local j=b:getJiBan()and
true or false if i==true and j==false then return true elseif i==false and j==true then return false end if a.dbItem.quality
~=b.dbItem.quality then return a.dbItem.quality>b.dbItem.quality end if a.num~=b.num then return a.num>b.num end if a.templateId
~=b.templateId then return a.templateId<b.templateId end end)end function sortSoulBagData(a,b)table.sort(b,function(b,c)
local d=b.isProtagonist local e=c.isProtagonist if d==true and e==false then return true elseif d==false and e==true
then return false end local f=b.formationPos and true or false local h=c.formationPos and true or false if f==true and h
==false then return true elseif f==false and h==true then return false end local i=b.partnerPos and true or false local
j=c.partnerPos and true or false if i==true and j==false then return true elseif i==false and j==true then return false
end local k=b.buddyPos and true or false local l=c.buddyPos and true or false if k==true and l==false then return true
elseif k==false and l==true then return false end local m=g.mainData_TM.heroFormationData:isUnionNeedHero(b.record.id)
and true or false local n=g.mainData_TM.heroFormationData:isUnionNeedHero(c.record.id)and true or false if m==true and n
==false then return true elseif m==false and n==true then return false end if b.record.init_quality~=c.record.init_quality
then return b.record.init_quality>c.record.init_quality end if b.record.qualification~=c.record.qualification then
return b.record.qualification>c.record.qualification end if b.evolve_level~=c.evolve_level then return b.evolve_level>c.evolve_level
end if b.exp~=c.exp then return b.exp>c.exp end if b.record.country~=c.record.country then local o=a:getCountryMax()
local p=b.record.country==o local q=c.record.country==o if p==true and q==false then return true elseif p==false and q==
true then return false else return b.record.country<c.record.country end end if b.record.id~=c.record.id then return b.record.id
<c.record.id end end)end function getCountryMax(a)local b=g.mainData_TM.heroFormationData:getCountryMap()local c={}for d,
e in pairs(b)do if c[e]==nil then c[e]=d else if c[e]>d then c[e]=d end end end local f={}for h,i in pairs(c)do table.insert(
f,{id=i,num=h})end table.sort(f,function(a,b)if a.num~=b.num then return a.num>b.num end end)if f[1]then return f[1].id
else return-1 end end _BT(_M,"clearIsNew",3403)end)_R("game/game_TM/modules_TM/bag/bagArm/BagArmCell",function(...)
module(...,_SM"bag.bagArm.BagArmCell",_PS)super=super.super BaseItemIcon=require(
"game.game_TM.struct_TM.itemIcon.BaseItemIcon")BagArmProxy=_RT"bag.bagArm.BagArmProxy"_data=nil _B(_M,"ctor",7496,
"addItemIcon",7349)_BT(_M,"iconSelected",4522)_BT(_M,"createLabel",7738)end)_R(
"game/game_TM/modules_TM/bag/bagArm/BagArmPanel",function(...)module(...,seeall(
"game.game_TM.modules_TM.bag.BaseBagPanel"),_PS)BagArmProxy=_RT"bag.bagArm.BagArmProxy"BagArmCell=_RT
"bag.bagArm.BagArmCell"BagFragmentCell=_RT"bag.bagArm.BagFragmentCell"armFlag=nil armFragmentFlag=nil _B(_M,"ctor",6040,
"initLayout",8296)function change_bt(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_101,false)
then a.bt_joss:setVisible(false)a.bt_add:setPositionX(a._bt_add_posX)a.bt_refinery:setPositionX(a._bt_refinery_posX)a.bt_cell:setPositionX(
a._bt_cell_posX)a.bt_compose:setPositionX(a._bt_compose_posX)else a.bt_joss:setVisible(false)a.bt_add:setPositionX(a._bt_add_posX
+60)a.bt_refinery:setPositionX(a._bt_refinery_posX+60)a.bt_cell:setPositionX(a._bt_cell_posX+60)a.bt_compose:setPositionX(
a._bt_compose_posX+60)end end _BT(_M,"createTabEvent",6835)_B(_M,"createTabSound",6068)function initOthers(a)a._resourcesUI
=ResourcesFreeCombineUI:new()a:addChild(a._resourcesUI)a._resourcesUI:regInfo({g.priceTypeConst.TOWER_COIN,g.priceTypeConst.EXECUTION,
g.priceTypeConst.COPPER})end _B(_M,"onButtonCompose",6662,"initListView",5985)_BT(_M,"regNote",2421,"removeNote",1767)_B(
_M,"initBtnInfo",7702,"changeSelectedBt",4165,"updateGridStatus",7121)_BT(_M,"updateRedPoint",6861)function
onBtnCallback(a)local b=a.tabButtons.currentBtn:getTag()if b==BagConsts.BUTTONFRAGMENT then a.panel_openGrid:setVisible(
false)a.bt_refinery:setVisible(false)a.bt_cell:setVisible(false)a.bt_add:setVisible(false)a.listview:setVisible(false)a.listview2:setVisible(
true)a.bt_compose:setVisible(a.proxy:isOpenQuickComposeArm())else a.panel_openGrid:setVisible(false)a.bt_cell:setVisible(
false)a.bt_refinery:setVisible(true)a.bt_add:setVisible(false)a.listview:setVisible(true)a.listview2:setVisible(false)a.bt_compose:setVisible(
false)end a:updateRedPoint()if b==BagConsts.BUTTONEQUIP and a.armFlag then a._listViewAdapter:resetData(a:updateData())a.armFlag
=false a:_startMotion()elseif b==BagConsts.BUTTONFRAGMENT and a.armFragmentFlag then a._listViewAdapter2:resetData(a:updateData())
a.armFragmentFlag=false a:_startMotion()else a:updateData()end end _B(_M,"update_Items",6501,"dispose",4746)_BT(_M,
"getName",357)end)_R("game/game_TM/modules_TM/bag/bagArm/BagArmProxy",function()return function(...)module(...,_SM
"bag.bagArm.BagArmProxy",_PS)_M=getfenv(1)local _BaseProxyTM=require("core.BaseProxy_TM")_getMainData=_BaseProxyTM._getMainData
_getDatabaseManager=_BaseProxyTM._getDatabaseManager _getNetwork=_BaseProxyTM._getNetwork _getOpenSwitchData=
_BaseProxyTM._getOpenSwitchData _B(_M,"ins",3539)function quickComposeArm(a,b)if(a:isOpenQuickComposeArm()==false)then
return end if g.mainData_TM.bagData:bagIsFullByBagType(g.bagConsts.BAG_ARM)then return end g.network:sendMsg(
"tmExchange.quickComposeArm",function(b,c)a:onQuickComposeArm(b,c)end,{b})end end end,true)_R(
"game/game_TM/modules_TM/bag/bagAwake/BagAwakeCell",function(...)module(...,_SM"bag.bagAwake.BagAwakeCell",_PS)super=
super.super BaseItemIcon=require("game.game_TM.struct_TM.itemIcon.BaseItemIcon")_data=nil _type=nil _B(_M,"addItemIcon",
7349)_BT(_M,"iconSelected",4522)_BT(_M,"createLabel",7738)end)_R("game/game_TM/modules_TM/bag/bagAwake/BagAwakePanel",
function(...)module(...,seeall("game.game_TM.modules_TM.bag.BaseBagPanel"),_PS)BagAwakeProxy=_RT
"bag.bagAwake.BagAwakeProxy"BagAwakeCell=_RT"bag.bagAwake.BagAwakeCell"BagAwakeFragmentCell=_RT
"bag.bagAwake.BagAwakeFragmentCell"awakeFlag=nil awakeFragmentFlag=nil _B(_M,"ctor",6041,"initLayout",8231,
"createTabEvent",6423,"createTabSound",5611,"initOthers",1872,"onButtonCompose",7648,"initListView",5986)_BT(_M,
"regNote",2421,"removeNote",3570)_B(_M,"initBtnInfo",7701,"changeSelectedBt",4164,"updateGridStatus",7120)_BT(_M,
"updateRedPoint",6860)function onBtnCallback(a)local b=a.tabButtons.currentBtn:getTag()if b==BagConsts.BUTTONAWAKEFRAGMENT
then a.panel_openGrid:setVisible(false)a.bt_refinery:setVisible(false)a.bt_cell:setVisible(false)a.bt_add:setVisible(
false)a.listview:setVisible(false)a.listview2:setVisible(true)a.bt_compose:setVisible(a.proxy:isOpenQuickCompose())else
a.panel_openGrid:setVisible(false)a.bt_refinery:setVisible(true)a.bt_cell:setVisible(false)a.bt_add:setVisible(false)a.listview:setVisible(
true)a.listview2:setVisible(false)a.bt_compose:setVisible(false)a:updateGridStatus()end a.proxy.currentSelectedCellId=
nil a.proxy.currentSelectedCell=nil a:updateData()a:updateRedPoint()if b==BagConsts.BUTTONAWAKE and a.awakeFlag then a._listViewAdapter:resetData(
a:updateData())a.awakeFlag=false a:_startMotion()elseif b==BagConsts.BUTTONAWAKEFRAGMENT and a.awakeFragmentFlag then a._listViewAdapter2:resetData(
a:updateData())a.awakeFragmentFlag=false a:_startMotion()end end _B(_M,"update_Items",6500,"dispose",6100)_BT(_M,
"getName",358)end)_R("game/game_TM/modules_TM/bag/bagAwake/BagAwakeProxy",function()return function(...)module(...,_SM
"bag.bagAwake.BagAwakeProxy",_PS)_M=getfenv(1)local _BaseProxy_TM=require("core.BaseProxy_TM")_getMainData=_BaseProxy_TM._getMainData
_getDatabaseManager=_BaseProxy_TM._getDatabaseManager _getNetwork=_BaseProxy_TM._getNetwork _getOpenSwitchData=
_BaseProxy_TM._getOpenSwitchData _B(_M,"ins",3539)_quickComposeRpc="tmExchange.quickComposeAwake"end end,true)_R(
"game/game_TM/modules_TM/bag/bagGod/BagGodCell",function(...)module(...,_SM"bag.bagGod.BagGodCell",_PS)super=super.super
BaseItemIcon=require("game.game_TM.struct_TM.itemIcon.BaseItemIcon")_data=nil _type=nil _B(_M,"addItemIcon",6985)_BT(_M,
"iconSelected",4523)_BT(_M,"createLabel",7738)end)_R("game/game_TM/modules_TM/bag/bagGod/BagGodPanel",function(...)
module(...,seeall("game.game_TM.modules_TM.bag.BaseBagPanel"),_PS)BagGodProxy=_RT"bag.bagGod.BagGodProxy"BagGodCell=_RT
"bag.bagGod.BagGodCell"BagGodFragmentCell=_RT"bag.bagGod.BagGodFragmentCell"godFlag=nil godFragmentFlag=nil _B(_M,"ctor",
6042)function initLayout(a)a.panel=g.baseJsonUI:new("UI_Bag_GodarmPannel")a.listview=a.panel:getUIByName("ListView_show")
a.listview2=a.panel:getUIByName("ListView_show1")a.btnGod=a.panel:getUIByName("Button_godarm")a.btnGodFragment=a.panel:getUIByName(
"Button_godarmFragment")a.panel_openGrid=a.panel:getUIByName("Panel_openGrid")a.lb_limit=a.panel:getUIByName(
"Label_limit")a.lb_limit_has=a.panel:getUIByName("Label_limitNum1")a.lb_limit_max=a.panel:getUIByName("Label_limitNum2")
a.bt_refinery=a.panel:getUIByName("Button_refinery")a.bt_cell=a.panel:getUIByName("Button_sell")a.bt_add=a.panel:getUIByName(
"Button_addLimit")a.bt_compose=a.panel:getUIByName("Button_yijianhecheng")g.util.addLabelStroke(a.lb_limit,ccc3(0,0,0))g.util.addLabelStroke(
a.lb_limit_has,ccc3(0,0,0))g.util.addLabelStroke(a.lb_limit_max,ccc3(0,0,0))a.bt_refinery:enableTitleStroke(ccc3(0x5c,
0x33,0x22),1,true)a:addWidget(a.panel)a:setBlackBg()a.bt_refinery:setTitleOffsetPosition(ccp(20,0))a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())a:panelReady()end function createTabEvent(a)local b={}b["Button_exit"]=
function()a:close()end b["Button_refinery"]=function()a:refinery()end b["Button_addLimit"]=function()a:openGrid()end b[
"Button_sell"]=function()a:refinery()end b["Button_yijianhecheng"]=function()a:onButtonCompose()end return b end
function createTabSound(a)local b={}b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_refinery"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_addLimit"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_sell"]=g.soundConst.SOUND_UI_NORMAL_CLICK b[
"Button_yijianhecheng"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end _B(_M,"initListView",5987)_BT(_M,"regNote",2421,
"removeNote",3570)_B(_M,"initOthers",1872,"initBtnInfo",7703,"changeSelectedBt",4166,"updateGridStatus",7122)_BT(_M,
"updateRedPoint",6862)function onBtnCallback(a)local b=a.tabButtons.currentBtn:getTag()if b==BagConsts.BUTTONGODFRAGMENT
then a.panel_openGrid:setVisible(false)a.bt_refinery:setVisible(false)a.bt_cell:setVisible(false)a.bt_add:setVisible(
false)a.listview:setVisible(false)a.listview2:setVisible(true)a.bt_compose:setVisible(true)else a.panel_openGrid:setVisible(
false)a.bt_refinery:setVisible(true)a.bt_cell:setVisible(false)a.bt_add:setVisible(false)a.listview:setVisible(true)a.listview2:setVisible(
false)a.bt_compose:setVisible(false)a:updateGridStatus()end a.proxy.currentSelectedCellId=nil a.proxy.currentSelectedCell
=nil a:updateData()a:updateRedPoint()if b==BagConsts.BUTTONGOD and a.godFlag then a._listViewAdapter:resetData(a:updateData())
a.godFlag=false a:_startMotion()elseif b==BagConsts.BUTTONGODFRAGMENT and a.godFragmentFlag then a._listViewAdapter2:resetData(
a:updateData())a.godFragmentFlag=false a:_startMotion()end end _B(_M,"update_Items",6502)function onButtonCompose(a)
local b=a:updateData()local c={}for d,e in ipairs(b)do local f=e.dbItem.frag_count local h=e.num if(h>=f)then table.insert(
c,e.dbItem.id)end end if(#c>0)then a.proxy:quickComposeGod(c)else g.alertSuspend:showAlert(lang("translate_4433"))end
end _B(_M,"dispose",5539)_BT(_M,"getName",361)end)_R("game/game_TM/modules_TM/bag/bagGod/BagGodProxy",function(...)
module(...,seeall("game.game_TM.modules_TM.bag.BaseBagProxy"),_PS)_B(_M,"ins",951,"ctor",223,"composeGod",4821)_BT(_M,
"onComposeGod",5586)function quickComposeGod(a,b)g.network:sendMsg("tmExchange.quickComposeGodArm",function(b,c)a:onQuickComposeGod(
b,c)end,{b})end _BT(_M,"onQuickComposeGod",5720,"composeGodMethodName",287)end)_R(
"game/game_TM/modules_TM/bag/bagItem/BagItemPanel",function(...)module(...,seeall(
"game.game_TM.modules_TM.bag.BaseBagPanel"),_PS)BagItemProxy=_RT"bag.bagItem.BagItemProxy"BagItemCell=_RT
"bag.bagItem.BagItemCell"BagItemFragmentCell=_RT"bag.bagItem.BagItemFragmentCell"_B(_M,"ctor",5021)function initLayout(a)
a.panel=g.baseJsonUI:new("UI_Bag_ItemPanel")a.listview=a.panel:getUIByName("ListView_show")a.btnItem=a.panel:getUIByName(
"Button_item")a.btnSale=a.panel:getUIByName("Button_sale")a.btnSale:setVisible(false)a.btnSale=a.panel:getUIByName(
"Button_pilianghecheng")a.btnSale:setVisible(true)a:addWidget(a.panel)a:setBlackBg()a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())a:panelReady()g.stat.sendStat(g.pointConst.POINT_BAG_ITEM)end _B(_M,
"initListView",4974)function initOthers(a)a._resourcesUI=ResourcesFreeCombineUI:new()a:addChild(a._resourcesUI)a._resourcesUI:regInfo({
g.priceTypeConst.VOUCHER_COIN,g.priceTypeConst.EXECUTION,g.priceTypeConst.COPPER})end _B(_M,"cellCreater",6136)function
onButtonCompose(a)local b=a:updateData()local c={}for d,e in ipairs(b)do local f=e.dbItem.composite_number local h=e.num
if(f and h>=f)then table.insert(c,e.dbItem.id)end end if(#c>0)then a.proxy:quickComposeItem(c)else g.alertSuspend:showAlert(
lang("translate_4432"))end end _B(_M,"initBtnInfo",7294)function createTabEvent(a)local b={}b["Button_back"]=function()a:close()
end b["Button_sale"]=function()a:refinery()end b["Button_pilianghecheng"]=function()a:onButtonCompose()end return b end
function createTabSound(a)local b={}b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_sale"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_pilianghecheng"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function onBtnCallback(a)a:update_Items()a:_startMotion()
end _BT(_M,"regNote",2422,"removeNote",1768)_B(_M,"onChooseItemCellCallBack",4801,"dispose",1403)_BT(_M,"getName",363)
end)_R("game/game_TM/modules_TM/bag/bagItem/BagItemProxy",function(...)module(...,seeall(
"game.game_TM.modules_TM.bag.BaseBagProxy"),_PS)ActNewYearProxy=_RM"actNewYear.ActNewYearProxy"_B(_M,"ins",951,"ctor",
223,"useGoods",5492)function onUseGoods(a,b,c,d,e,f)local h={}for i,j in pairs(b)do if"hero"==i then g.moduleManager.open(
g.panelNameConst_TM.gainSignalItemShowPanel,g.util:parseDropsToTable(b))if e then e()end return elseif"execution"==i or
"energy"==i or"master_exp"==i then AudioEngine.playEffectByID(g.soundConst.SOUND_GAIN)g.rewardManager_TM:addRewardsByFixTb(
g.util:parseDropsToTable(b),true)if e then e()end return elseif"recharge_count"==i then AudioEngine.playEffectByID(g.soundConst.SOUND_GAIN)
sendNotification(g.noteConst_TM.NOTE_RECHARGE_ACCUM,{num=j})g.alertSuspend:showAlert(lang("zyl_bag_15")..j..g.databaseManager.priceIconReader:getName(
g.priceTypeConst.RECHARGE_ACCUM))if e then e()end return else if"newYearGift"==i then g.rewardManager_TM:addRewardsByFixTb(
j,false)h=j local ny=g.mainData_TM.activityData:getNewYearData()if type(ny)=="table"then ny["recive_info"]=ny["recive_info"]or{}ny["recive_info"][tostring(f)]=true end local k=ActNewYearProxy:ins()k:initCurNum()
k:getRpState()end end end local l=a:itemShow(g.util:parseDropsToTable(b))if#h>0 then for m,n in ipairs(h)do table.insert(
l,n)end g.moduleManager.open(g.panelNameConst_TM.gainItemListInfoPanel,l)else g.moduleManager.open(g.panelNameConst_TM.gainItemListInfoSpecialPanel,{
id=4,items=l})end g.rewardManager_TM:addRewardsByFixTb(g.util:parseDropsToTable(b),false)AudioEngine.playEffectByID(g.soundConst.SOUND_GAIN)
if e then e()end end _BT(_M,"itemShow",7750)function useGoodsmethodName(a)return g.netConst_TM.CS_BAG_USE_ITEM end _B(_M,
"composeItem",4823)_BT(_M,"onComposeItem",4734)function composeItemMethodName(a)return"tmExchange.composeNormal"end _B(
_M,"checkIsExpire",3742)function calcuUseMax(a,b)local c=99999 if b.use_max_type==g.bagConsts.USEMAXTYPE.EXP then local
d=g.databaseManager.levelUpExpReader local e=d:getTotalExpByIdAndLevel(1,b.user_level_max)local f=g.mainData_TM.herosData:getMajorHeroInfo()
local h,i,j=f:getExpInfo()local k=d:getTotalExpByIdAndLevel(1,h)+i local l=e-k c=math.ceil(l/b.count)end return c end
function quickComposeItem(a,b)g.network:sendMsg("tmExchange.quickComposeItemNormal",function(b,c)a:onQuickComposeItem(b,
c)end,{b})end _BT(_M,"onQuickComposeItem",5720)end)_R("game/game_TM/modules_TM/bag/bagPet/BagPetCell",function(...)
module(...,_SM"bag.bagPet.BagPetCell",_PS)super=super.super PetItemIcon=require(
"game.game_TM.struct_TM.itemIcon.PetItemIcon")_data=nil _type=nil _B(_M,"addItemIcon",7429)_BT(_M,"iconSelected",4815)
_BT(_M,"createLabel",7738)end)_R("game/game_TM/modules_TM/bag/bagPet/BagPetFragmentCell",function(...)module(...,_SM
"bag.bagPet.BagPetFragmentCell",_PS)_M=getfenv(1)BagPetProxy=_RT"bag.bagPet.BagPetProxy"function ctor(a)super.ctor(a)a.proxy
=BagPetProxy:ins()a.panel=g.baseJsonUI:new("UI_Bag_petFragmentCell")a.img_icon=a.panel:getUIByName("Image_item")a.lb_name
=a.panel:getUIByName("Label_name")a.lb_notenough=a.panel:getUIByName("Label_tips")a.lb_num=a.panel:getUIByName(
"Label_num")a.bt_show=a.panel:getUIByName("Button_show")a.lb_count=a.panel:getUIByName("Label_count")a.bt_show:enableTitleStroke(
ccc3(0x5c,0x33,0x20),1,true)a.lb_num:setColor(ccc3(0xff,0xff,0xff))a.lb_count:setColor(ccc3(0xbf,0xa2,0x75))a:addChild(a.panel)
a:setSize(a.panel:getSize())a.panel:addEvent(a:createEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.bt_show:setTitleOffsetY(
1)end end)_R("game/game_TM/modules_TM/bag/bagPet/BagPetPanel",function(...)module(...,seeall(
"game.game_TM.modules_TM.bag.BaseBagPanel"),_PS)BagPetProxy=_RT"bag.bagPet.BagPetProxy"BagPetCell=_RT
"bag.bagPet.BagPetCell"BagPetFragmentCell=_RT"bag.bagPet.BagPetFragmentCell"petFlag=nil petFragmentFlag=nil _B(_M,"ctor",
6043,"initLayout",8182,"createTabEvent",5896,"createTabSound",5111,"initListView",5988)_BT(_M,"regNote",2421,
"removeNote",3570)_B(_M,"initBtnInfo",7704)function initOthers(a)a._resourcesUI=ResourcesFreeCombineUI:new()a:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.PET_COIN,g.priceTypeConst.COPPER})end _B(_M,"changeSelectedBt",4167,
"updateGridStatus",7123)_BT(_M,"updateRedPoint",6863)_B(_M,"onBtnCallback",7988,"update_Items",6503,"dispose",5538)_BT(
_M,"getName",364)end)_R("game/game_TM/modules_TM/bag/bagPet/BagPetProxy",function(...)module(...,seeall(
"game.game_TM.modules_TM.bag.BaseBagProxy"),_PS)_B(_M,"ins",951,"ctor",223,"composePet",4824)_BT(_M,"onComposePet",5586,
"composePetMethodName",289)end)_R("game/game_TM/modules_TM/bag/bagSoul/BagSoulCell",function()return function(...)module(
...,seeall("ui.BaseListViewCell"),package.seeall)BaseHeroIcon=require("game.game_TM.struct_TM.heroIcon.BaseHeroIcon")
BagSoulProxy=require("game.game_TM.modules_TM.bag.bagSoul.BagSoulProxy")BagHeroStatusBar=require(
"game.game_TM.modules_TM.bag.components.bagHeroStatusBar.BagHeroStatusBar")UIEffectUtil=require("ui.UIEffectUtil")
function ctor(self)super.ctor(self)self.proxy=BagSoulProxy:ins()self.panel=g.baseJsonUI:new(
"UI_timeMachine_Bag_heroCell")self.panel_attr=self.panel:getUIByName("Panel_talent")self.lb_attr=self.panel:getUIByName(
"Label_talentNum")self.lb_level=self.panel:getUIByName("Label_level")self.lb_name=self.panel:getUIByName("Label_name")
self.img_icon=self.panel:getUIByName("Image_icon")self.img_status=self.panel:getUIByName("Image_inTeam")self.img_unlockBg
=self.panel:getUIByName("Image_unlockBg")self.img_activation=self.panel:getUIByName("Image_activation")self.panel_unlock
=self.panel:getUIByName("Panel_unlock")self.img_lock=self.panel:getUIByName("Image_lock")self.lb_condition=self.panel:getUIByName(
"Label_condition")self.panel_unlock:setVisible(false)g.util.addLabelStroke(self.lb_name,ccc3(0,0,0))self:addChild(self.panel)
self.panel:addEvent(self:createTabEvent())self:setSize(self.panel:getSize())self.selected=false g.assetManager:loadRes(
"common/UI_effcet_jihuo")end function createTabEvent(self)local tab={}tab["Panel_activation"]=function()local htid=self._data.record.prototype
if g.mainData_TM.heroUnlockData:getHeroStatus(htid)==1 then g.mainData_TM.heroUnlockData:unlockHero(htid,function()g.moduleManager.open(
g.panelNameConst_TM.gainSignalItemShowPanel,{type=g.priceTypeConst.HERO,id=htid,number=1})end)end end return tab end
function changeBtn(self)if self.proxy.currentSelectedCell and self.proxy.currentSelectedCellId~=self._data.hid then self.proxy.currentSelectedCell:resetCell()
self.proxy.currentSelectedCellId=nil self.proxy.currentSelectedCell=nil end if self.selected==false then self:resetSelectedCell()
self.proxy.currentSelectedCellId=self._data.hid self.proxy.currentSelectedCell=self else self:resetCell()self.proxy.currentSelectedCellId
=nil self.proxy.currentSelectedCell=nil end end function resetSelectedCell(self)self.panel_grow:setVisible(true)self:addHeroStatusBar(
self._data)self.panel_attr:setVisible(false)self.selected=true self.img_arrow:setRotation(180)end function resetCell(
self)self.panel_grow:setVisible(false)self:clearHeroStatusBar()self.panel_attr:setVisible(true)self.selected=false self.img_arrow:setRotation(
0)end function setData(self,data,index)super.setData(self,data,index)self._data=data if data.hid then self.lb_name:setText(
string.format("%s%s",data:getName(),(data.evolve_level>0)and"+"..data.evolve_level or""))self.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
data:getQuality())))self.lb_attr:setText(string.format("%s",data.record.qualification))self.lb_level:setText(string.format(
"%s",data.level))if data:isOnFormation()then self.img_status:setVisible(true)if data.formationPos then self.img_status:loadTexture(
g.resPathConst.UI_BAG_HERO.."yishangzhen.png")elseif data.partnerPos then self.img_status:loadTexture(g.resPathConst.UI_BAG_HERO
.."xiaohuoban.png")elseif data.buddyPos then self.img_status:loadTexture(g.resPathConst.UI_BAG_HERO.."zhuzhenjun.png")
end else if g.mainData_TM.heroFormationData:isUnionNeedHero(data.record.id)then self.img_status:loadTexture(g.resPathConst.UI_BAG_HERO
.."jiban.png")self.img_status:setVisible(true)if data.isNew then self.img_status:setVisible(false)end else self.img_status:setVisible(
false)end end self.panel_unlock:setVisible(false)if self.panel_attr then self.panel_attr:setVisible(true)end self:addItemIcon(
data)else self.lb_name:setText(data.record.name)self.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
data.record.init_quality)))self.lb_attr:setText(data.record.qualification)self.lb_level:setText("1")self:addItemIcon2(
data)self.img_status:setVisible(false)local htid=data.record.prototype local status=g.mainData_TM.heroUnlockData:getHeroStatus(
htid)self.panel_unlock:setVisible(true)self.img_lock:setVisible(status==0)self.effect_activation=self.effect_activation
or UIEffectUtil:playArmature("UI_effcet_jihuo",nil,ccp(0,0),1,self.img_activation,0,nil,nil,1)self.img_activation:setVisible(
status==1)self.effect_activation:setVisible(status==1)self.img_unlockBg:setVisible(true)local des=""if type(data.record.achievement_id)
=="table"then for k,v in ipairs(data.record.achievement_id)do local unlockRecord=g.databaseManager_TM.heroUnlockReader:getRowById(
v)if unlockRecord then if des~=""then des=des.."\n"end des=des..tostring(unlockRecord.name or"")end end end self.lb_condition:setText(
status==1 and""or des)if self.panel_attr then self.panel_attr:setVisible(false)end end end function addItemIcon(self,
itemInfo)if self.itemIcon==nil then self.itemIcon=BaseHeroIcon:new()self.itemIcon:setHeroInfo(itemInfo)self.itemIcon:showNewTip()
self.img_icon:addChild(self.itemIcon)self.itemIcon:setTouchEnabled(true)self.itemIcon:addTouchEventListener(function(
sender,eventType)self:iconSelected(sender,eventType)end)else self.itemIcon:removeFromParentAndCleanup(true)self.itemIcon
=nil self:addItemIcon(itemInfo)end end function addItemIcon2(self,itemInfo)if self.itemIcon==nil then self.itemIcon=g.priceIconFactory_TM:createIconById(
g.priceTypeConst.HERO,itemInfo.record.prototype,1,g.priceTypeConst.TYPE_5,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,
true,self._data.hid)self.img_icon:addChild(self.itemIcon)self.itemIcon:setTouchEnabled(true)else self.itemIcon:removeFromParentAndCleanup(
true)self.itemIcon=nil self:addItemIcon2(itemInfo)end end function addHeroStatusBar(self,heroData)if self.heroStatusBar
==nil then self.heroStatusBar=BagHeroStatusBar:new({data=heroData})self.panel_grow:addChild(self.heroStatusBar)self.heroStatusBar:regGuide()
end end function clearHeroStatusBar(self)if self.heroStatusBar then self.heroStatusBar:dispose()if self.heroStatusBar:getParent()
then self.heroStatusBar:removeFromParentAndCleanup(true)end self.heroStatusBar=nil end end function iconSelected(self,
sender,eventType)if eventType==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)g.moduleManager.open(
g.panelNameConst_TM.formationHeroDetail,{self._data.hid,nil,nil,self.proxy:getAllHeroIds()})end end function setSelected(
self)end function cancelSelected(self)self.panel_grow:setVisible(false)self.panel_attr:setVisible(true)self.selected=
false self.img_arrow:setRotation(0)end function getHeroInfo(self)return self._data end function getGuideBtn(self)return
self.img_arrow end function regGuideNextStepCb(self,cb)self._nextStepGuideCb=cb end function guideNextStep(self)if self._nextStepGuideCb
then self._nextStepGuideCb()self._nextStepGuideCb=nil end end function dispose(self)super.dispose(self)if self.effect_activation
then self.effect_activation:dispose()self.effect_activation=nil end g.assetManager:removeRes("common/UI_effcet_jihuo")
self:clearHeroStatusBar()end end end,true)_R("game/game_TM/modules_TM/bag/bagSoul/BagSoulFragmentCell",function(...)
module(...,_SM"bag.bagSoul.BagSoulFragmentCell",_PS)BagSoulProxy=_RT"bag.bagSoul.BagSoulProxy"function composeStatus(a)
local b=a._data.frag_count local c=a._data.num if b==nil then Logger.showFatal("没有配置合成数量")end a.bt_use:setTitleFontSize(
28)a.bt_use:setTitleText(lang("zyl_bag_9"))a.bt_use:loadTextureNormal(g.resPathConst.PublicSource..
"button/public_button_normal.png")a.lb_notenough:setVisible(false)a:removeArmature()a.lb_num:setText(string.format("%s",
c))end function createEvent(a)local b={}b["Button_use"]=function()a:go()end return b end end)_R(
"game/game_TM/modules_TM/bag/bagSoul/BagSoulPanel",function()return function(...)module(...,seeall(
"game.game_TM.modules_TM.bag.BaseBagPanel"),package.seeall)BagSoulProxy=require(
"game.game_TM.modules_TM.bag.bagSoul.BagSoulProxy")BagSoulCell=require("game.game_TM.modules_TM.bag.bagSoul.BagSoulCell")
BagSoulFragmentCell=require("game.game_TM.modules_TM.bag.bagSoul.BagSoulFragmentCell")soulFlag=nil soulFragmentFlag=nil
function ctor(self,options,args)super.ctor(self,options,args)self._index=args and args.index or 1 self.proxy=
BagSoulProxy:ins()self.soulFlag=true self.soulFragmentFlag=true self._heroIsChange=false self._stopHeroNoter=false self:initLayout()
self.proxy:checkDataAvialable(function(...)self:dataReady();end)sendNotification(g.noteConst_TM.NOTE_GUIDE_COMPOSE,{
isShow=false})end function showFinished(self)g.guideManager:register(self)super.showFinished(self)end function
initLayout(self)self.panel=g.baseJsonUI:new("UI_Bag_heroPanel")self.listview=self.panel:getUIByName("ListView_show")self.listview2
=self.panel:getUIByName("ListView_show2")self.btnSoul=self.panel:getUIByName("Button_hero")self.btnSoulFragment=self.panel:getUIByName(
"Button_heroFragment")self.panel_openGrid=self.panel:getUIByName("Panel_openGrid")self.lb_limit_has=self.panel:getUIByName(
"Label_limitNum1")self.lb_limit_max=self.panel:getUIByName("Label_limitNum2")self.bt_refinery=self.panel:getUIByName(
"Button_refinery")self.bt_back=self.panel:getUIByName("Button_back")self.lb_limit=self.panel:getUIByName("Label_limit")
self.bt_cell=self.panel:getUIByName("Button_sell")self.bt_add=self.panel:getUIByName("Button_addLimit")self.bt_sweep=
self.panel:getUIByName("Button_sweep")self:addWidget(self.panel);self.bt_refinery:enableTitleStroke(ccc3(0x5c,0x33,0x20),
1,true)g.util.addLabelStroke(self.lb_limit,ccc3(0,0,0))g.util.addLabelStroke(self.lb_limit_has,ccc3(0,0,0))g.util.addLabelStroke(
self.lb_limit_max,ccc3(0,0,0))self:setBlackBg()self.bt_refinery:setTitleOffsetPosition(ccp(20,0))self.panel:addEvent(
self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())self:panelReady()g.stat.sendStat(g.pointConst.POINT_BAG_HERO)
end function createTabEvent(self)local tab={}tab["Button_back"]=function()g.guideManager:nextStep(self._guideDto);self:close()
end tab["Button_refinery"]=function()self:refinery()end tab["Button_addLimit"]=function()self:openGrid()end tab[
"Button_sell"]=function()self:refinery()end tab["Button_sweep"]=function()self:onButtonSweep()end return tab end
function createTabSound(self)local tab={}tab["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK tab["Button_refinery"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Button_addLimit"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_sell"]=g.soundConst.SOUND_REFINERY_BTN tab[
"Button_sweep"]=g.soundConst.SOUND_UI_NORMAL_CLICK return tab end function onButtonSweep(self)g.moduleManager.open(g.panelNameConst_TM.bagSoulFragmentSweepPanel)
end function regNote(self)super.regNote(self)regNotification(g.noteConst_TM.HERO_NEW,self.update_Items,self)
regNotification(g.noteConst_TM.HERO_DEL,self.update_Items,self)regNotification(g.noteConst_TM.FORMATION_HERO_ON_OK,self.update_Items,
self)regNotification(g.noteConst_TM.NOTE_TM_HERO_BAG_UNLOCK,self.refreshHero,self)end function removeNote(self)super.removeNote(
self)removeNotification(g.noteConst_TM.HERO_NEW,self)removeNotification(g.noteConst_TM.HERO_DEL,self)removeNotification(
g.noteConst_TM.FORMATION_HERO_ON_OK,self)removeNotification(g.noteConst_TM.NOTE_TM_HERO_BAG_UNLOCK,self)end function
upToTopLayer(self)super.upToTopLayer(self)self._stopHeroNoter=false if self._heroIsChange==true then self:update_Items()
self._heroIsChange=false end end function downToSecondLayer(self)super.downToSecondLayer(self)self._stopHeroNoter=true
end function initListView(self)self._listViewAdapter=ListViewWithBaseCellAdapter:new()self._listViewAdapter:regUI(self.listview,
BagSoulCell,133,5,BagConsts.ROW_HAS_NUM,460,8)self._listViewAdapter2=ListViewWithBaseCellAdapter:new()self._listViewAdapter2:regUI(
self.listview2,BagSoulFragmentCell,133,5,BagConsts.ROW_HAS_NUM,460,8)end function initBtnInfo(self)self.btnSoul:setTitleText(
lang("bag_hero"))self.btnSoul:setTag(BagConsts.BUTTONSOUL)self.btnSoulFragment:setTitleText(lang("bag_hero_fragment"))
self.btnSoulFragment:setTag(BagConsts.BUTTONSOULFRAGMENT)self.tabButtons=TabButtonList:new()self.tabButtons:setButtonTitleColorAndStroke(
ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))self.tabButtons:setAllDefaultSound()
local btnMap={}btnMap[self.btnSoul]=function()self:onBtnCallback()end btnMap[self.btnSoulFragment]=function()self:onBtnCallback()
end self.tabButtons:setButtons(btnMap)self.tabButtons:setDefaultSelect(self.btnSoul)self:updateGridStatus()end function
changeSelectedBt(self)if self._index==1 then self.tabButtons:setDefaultSelect(self.btnSoul)elseif self._index==2 then
self.tabButtons:setDefaultSelect(self.btnSoulFragment)end end function setBind(self)super.setBind(self)g.mainData_TM.herosData:bindSetter(
"dataChangeFlag",self.update_Items,self)g.mainData_TM.herosData:bindSetter("num",self.update_Items,self)end function
unBind(self)super.unBind(self)g.mainData_TM.herosData:unbindSetter("dataChangeFlag",self)g.mainData_TM.herosData:unbindSetter(
"num",self)end function update_Items(self)self._heroIsChange=true if self._stopHeroNoter==false then local tag=self.tabButtons.currentBtn:getTag()
if tag==BagConsts.BUTTONSOULFRAGMENT then self._listViewAdapter2:resetData(self:updateData())self._listViewAdapter:resetData(
self.proxy:getItemTbByBagType("heros"))else self._listViewAdapter:resetData(self:updateData())self._listViewAdapter2:resetData(
self.proxy:getItemTbByBagType("soul"))end end self:updateGridStatus()end function refreshHero(self)self:update_Items()
self._listViewAdapter:jumpToIndex(1)end function updateGridStatus(self)local tag=self.tabButtons.currentBtn:getTag()if
tag==BagConsts.BUTTONSOUL then local currentNum=self.proxy:getCurrentHeroNum()local maxNum=self.proxy:getHeroMaxNum()
self.lb_limit_has:setText(currentNum)self.lb_limit_max:setText("/"..maxNum)if currentNum<maxNum then self.lb_limit_has:setColor(
ccc3(0x42,0xcd,0x46))else self.lb_limit_has:setColor(ccc3(0xdc,0x37,0x37))end end end function updateRedPoint(self)end
function onBtnCallback(self)local tag=self.tabButtons.currentBtn:getTag()if tag==BagConsts.BUTTONSOULFRAGMENT then self.panel_openGrid:setVisible(
false)self.bt_refinery:setVisible(false)self.bt_cell:setVisible(false)self.bt_add:setVisible(false)self.listview:setVisible(
false)self.listview2:setVisible(true)local isOpen_sweep=g.mainData_TM.userdata.level>=g.mainData_TM.userdata.currentConfig[
"hero_sweep_all_openLv"]self.bt_sweep:setVisible(false)g.guideManager:nextStep(self._guideDto)else self.panel_openGrid:setVisible(
false)self.bt_cell:setVisible(false)self.bt_refinery:setVisible(true)self.bt_add:setVisible(false)self:updateGridStatus()
self.listview:setVisible(true)self.listview2:setVisible(false)self.bt_sweep:setVisible(false)end self.proxy.currentSelectedCellId
=nil self.proxy.currentSelectedCell=nil self:updateData()self:updateRedPoint()if tag==BagConsts.BUTTONSOUL and self.soulFlag
then self._listViewAdapter:resetData(self:updateData())self.soulFlag=false self:_startMotion()elseif tag==BagConsts.BUTTONSOULFRAGMENT
and self.soulFragmentFlag then self._listViewAdapter2:resetData(self:updateData())self.soulFragmentFlag=false self:_startMotion()
end end function dispose(self)g.guideManager:unregister(self)self.proxy.currentSelectedCellId=nil self.proxy.currentSelectedCell
=nil self.proxy:clearIsNew(1)self.soulFlag=nil self.soulFragmentFlag=nil if self._listViewAdapter2 then self._listViewAdapter2:dispose()
self._listViewAdapter2=nil end self._stopHeroNoter=nil self._heroIsChange=nil super.dispose(self)end function getName(
self)return g.panelNameConst_TM.bagSoulPanel end function getGuideName(self)return"BagSoulPanel"end function
checkOnceGuide(self)if g.mainData_TM.userdata.level>=8 and g.mainData_TM.userdata.level<=9 then if g.mainData_TM.bagData:checkSoulPoint()
==true then return true end end return false end function guideProcess(self,guideDto)self._guideDto=guideDto local
nextStep=function()g.guideManager:nextStep(guideDto)end if guideDto.subFlag==2 or guideDto.subFlag==4 then local
listViewAdapter=self._listViewAdapter if guideDto.subFlag==2 then local info=listViewAdapter:getCellByIndex(1):getHeroInfo()
if info.evolve_level and info.evolve_level>0 then g.guideManager:jump(self._guideDto)return end else listViewAdapter=
self._listViewAdapter2 end g.guideUIManager:lockScreen(ccp(0,0),0,0)g.guideUIManager:setBlack(ccp(0,0),0,0)local delay=
CCDelayTime:create(1/60)local cb=CCCallFunc:create(function()self.listview:setTouchMovedEnabled(false)local cell=
listViewAdapter:getCellByIndex(1)local btn=cell:getGuideBtn()cell:regGuideNextStepCb(nextStep)local _x,_y=btn:getPosition()
local _size=btn:getSize()local pos=btn:getParent():convertToWorldSpace(ccp(_x,_y))pos=g.util:adapterPosition(pos,false)
if guideDto.isLock then g.guideUIManager:lockScreen(pos,_size.width/2,_size.height/2)if guideDto.isBlackBg then g.guideUIManager:setBlack(
pos,_size.width/2,_size.height/2)else g.guideUIManager:hideBlack()end else g.guideUIManager:unlockScreen()end g.guideUIManager:showGuideFrame(
pos,_size.width/2,_size.height/2)end)self:runAction(CCSequence:createWithTwoActions(delay,cb))elseif guideDto.subFlag==3
then self:_guideLogic(self.btnSoulFragment)elseif guideDto.subFlag==1 then self:_guideLogic(self.bt_back)end end
function _guideLogic(self,btn)local _x,_y=btn:getPosition()local _size=btn:getSize()local pos=btn:getParent():convertToWorldSpace(
ccp(_x,_y))pos=g.util:adapterPosition(pos,false)if self._guideDto.isLock then g.guideUIManager:lockScreen(pos,_size.width
/2,_size.height/2)if self._guideDto.isBlackBg then g.guideUIManager:setBlack(pos,_size.width/2,_size.height/2)end end g.guideUIManager:showGuideFrame(
pos,_size.width/2,_size.height/2)end function guideClear(self)if self._guideDto and self._guideDto.subFlag==2 then self.listview:setTouchMovedEnabled(
true)end self._guideDto=nil end function updateData(self)data=super.updateData(self)if self.tabButtons.currentBtn:getTag()
==BagConsts.BUTTONSOUL then self:addUnlockHero(data)end return data end function addUnlockHero(self,data)local
unlockHerosData=g.mainData_TM.heroUnlockData.herosData for k,v in pairs(data)do local htid=v.record.prototype
unlockHerosData[htid]=2 end local tab1={}local tab2={}local bagNum=#data for k,v in pairs(unlockHerosData)do if v<2 then
local record=g.databaseManager_TM.heroReader:getRowById(k)local achId=record and type(record.achievement_id)=="table"and
record.achievement_id[1]or nil local unlockRecord=achId and g.databaseManager_TM.heroUnlockReader:getRowById(achId)or
nil if record and unlockRecord then if unlockRecord.type==202 then table.insert(tab1,{record=record,unlockRecord=
unlockRecord})else table.insert(tab2,{record=record,unlockRecord=unlockRecord})end end end end local fun=function(a,b)
return a.unlockRecord.target_num<b.unlockRecord.target_num end table.sort(tab1,fun)table.sort(tab2,fun)if bagNum%2==1
then tab1,tab2=tab2,tab1 end for i=1,math.max(#tab1,#tab2)do if tab1[i]then table.insert(data,{record=tab1[i].record})
end if tab2[i]then table.insert(data,{record=tab2[i].record})end end end end end,true)_R(
"game/game_TM/modules_TM/bag/bagSoul/BagSoulProxy",function(...)module(...,seeall(
"game.game_TM.modules_TM.bag.BaseBagProxy"),_PS)RaffleConst=_RC"RaffleConst"currentSelectedCellId=nil
currentSelectedCell=nil _B(_M,"ins",951,"ctor",223,"composeHero",4822)_BT(_M,"onComposeHero",5488,
"composeHeroMethodName",288)_B(_M,"openHeroGrid",4210)function onOpenHeroGrid(a,b,c,d)if b==true then AudioEngine.playEffectByID(
g.soundConst.SOUND_MISSION_GAIN)local e=g.databaseManager.bagDBReader:getBagById(BagConsts.DB_BAG_HERO)g.mainData_TM.userdata.hero_bag_buy_times
=g.mainData_TM.userdata.hero_bag_buy_times+1 g.alertSuspend:showAlert(string.format(lang("zyl_bag_17"),e.buy_storage))g.spendManager_TM:spendByInfo(
g.priceTypeConst.GOLD,d)sendNotification(g.noteConst_TM.BAG_OPENSLOTCALL)end end _BT(_M,"openHeroGridMethodName",334,
"getCurrentHeroNum",897,"getHeroMaxNum",896)end)_R("game/game_TM/modules_TM/bag/bagTreasure/BagTreasureCell",function(
...)module(...,_SM"bag.bagTreasure.BagTreasureCell",_PS)super=super.super BaseItemIcon=require(
"game.game_TM.struct_TM.itemIcon.BaseItemIcon")_data=nil _B(_M,"addItemIcon",7349)_BT(_M,"iconSelected",4522)_BT(_M,
"createLabel",7738)end)_R("game/game_TM/modules_TM/bag/bagTreasure/BagTreasureFragmentCell",function(...)module(...,_SM
"bag.bagTreasure.BagTreasureFragmentCell",_PS)BagTreasureProxy=_RT"bag.bagTreasure.BagTreasureProxy"function ctor(a)
super.super.ctor(a)a.proxy=BagTreasureProxy:ins()a.panel=g.baseJsonUI:new("UI_Bag_TreasureFragmentCell")a.img_icon=a.panel:getUIByName(
"Image_item")a.lb_name=a.panel:getUIByName("Label_name")a.lb_notenough=a.panel:getUIByName("Label_tips")a.lb_num=a.panel:getUIByName(
"Label_num")a.bt_show=a.panel:getUIByName("Button_show")a.lb_count=a.panel:getUIByName("Label_count")a.bt_show:enableTitleStroke(
ccc3(0x5c,0x33,0x20),1,true)a.lb_num:setColor(ccc3(0xff,0xff,0xff))a.lb_count:setColor(ccc3(0xbf,0xa2,0x75))a:addChild(a.panel)
a:setSize(a.panel:getSize())a.panel:addEvent(a:createEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.bt_show:setTitleOffsetY(
1)end end)_R("game/game_TM/modules_TM/bag/bagTreasure/BagTreasurePanel",function(...)module(...,seeall(
"game.game_TM.modules_TM.bag.BaseBagPanel"),_PS)BagTreasureProxy=_RT"bag.bagTreasure.BagTreasureProxy"BagTreasureCell=
_RT"bag.bagTreasure.BagTreasureCell"BagTreasureFragmentCell=_RT"bag.bagTreasure.BagTreasureFragmentCell"treasureFlag=nil
treasureFragmentFlag=nil _B(_M,"ctor",6045)function initLayout(a)a.panel=g.baseJsonUI:new("UI_Bag_TreasurePannel")a.listview
=a.panel:getUIByName("ListView_show")a.listview2=a.panel:getUIByName("ListView_show1")a.btnTreasure=a.panel:getUIByName(
"Button_treasure")a.btnTreasureFragment=a.panel:getUIByName("Button_treasureFragment")a.panel_openGrid=a.panel:getUIByName(
"Panel_openGrid")a.lb_limit=a.panel:getUIByName("Label_limit")a.lb_limit_has=a.panel:getUIByName("Label_limitNum1")a.lb_limit_max
=a.panel:getUIByName("Label_limitNum2")a.bt_refinery=a.panel:getUIByName("Button_refinery")a.bt_cell=a.panel:getUIByName(
"Button_sell")a.bt_add=a.panel:getUIByName("Button_addLimit")a.bt_compose=a.panel:getUIByName("Button_compose")g.util.addLabelStroke(
a.lb_limit,ccc3(0,0,0))g.util.addLabelStroke(a.lb_limit_has,ccc3(0,0,0))g.util.addLabelStroke(a.lb_limit_max,ccc3(0,0,0))
a.bt_refinery:enableTitleStroke(ccc3(0x5c,0x33,0x22),1,true)a:addWidget(a.panel)a:setBlackBg()a.bt_refinery:setTitleOffsetPosition(
ccp(20,0))a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:panelReady()g.stat.sendStat(
g.pointConst.POINT_BAG_TREASURE)end _B(_M,"createTabEvent",6423,"createTabSound",5610,"onButtonCompose",6661,
"initListView",5991)_BT(_M,"regNote",2421,"removeNote",1767)_B(_M,"initBtnInfo",7705,"changeSelectedBt",4169,
"updateGridStatus",7124)_BT(_M,"updateRedPoint",6864)function onBtnCallback(a)local b=a.tabButtons.currentBtn:getTag()if
b==BagConsts.BUTTONTREASUREFRAGMENT then a.panel_openGrid:setVisible(false)a.bt_cell:setVisible(false)a.bt_add:setVisible(
false)a.bt_refinery:setVisible(false)a.listview:setVisible(false)a.listview2:setVisible(true)a.bt_compose:setVisible(a.proxy:isOpenQuickCompose())
else a.panel_openGrid:setVisible(false)a.bt_cell:setVisible(false)a.bt_add:setVisible(false)a.bt_refinery:setVisible(
true)a.listview:setVisible(true)a.listview2:setVisible(false)a.bt_compose:setVisible(false)end a:updateRedPoint()if b==
BagConsts.BUTTONTREASURE and a.treasureFlag then a._listViewAdapter:resetData(a:updateData())a.treasureFlag=false a:_startMotion()
elseif b==BagConsts.BUTTONTREASUREFRAGMENT and a.treasureFragmentFlag then a._listViewAdapter2:resetData(a:updateData())
a.treasureFragmentFlag=false a:_startMotion()else a:updateData()end end _B(_M,"update_Items",6504,"dispose",4747)_BT(_M,
"getName",366)end)_R("game/game_TM/modules_TM/bag/bagTreasure/BagTreasureProxy",function()return function(...)module(...,
_SM"bag.bagTreasure.BagTreasureProxy",_PS)_M=getfenv(1)local _BaseProxy_TM=require("core.BaseProxy_TM")_getMainData=
_BaseProxy_TM._getMainData _getDatabaseManager=_BaseProxy_TM._getDatabaseManager _getNetwork=_BaseProxy_TM._getNetwork
_getOpenSwitchData=_BaseProxy_TM._getOpenSwitchData _B(_M,"ins",3539)function quickCompose(a,b)if(a:isOpenQuickCompose()
==false)then return end if g.mainData_TM.bagData:bagIsFullByBagType(g.bagConsts.BAG_TREASURE)then return end g.network:sendMsg(
"tmExchange.quickComposeTreasure",function(b,c)a:onQuickCompose(b,c)end,{b})end end end,true)_R(
"game/game_TM/modules_TM/bag/bagWareHouse/BagWareHouseCell",function(...)module(...,_SU"BaseListViewCell",_PS)
BaseItemIcon=require("game.game_TM.struct_TM.itemIcon.BaseItemIcon")_B(_M,"ctor",1015)function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_timeMachine_Bag_ItemCell")a:addChild(a.panel)a.Image_icon=a.panel:getUIByName("Image_icon")a.Label_name=a.panel:getUIByName(
"Label_name")a.Label_describe=a.panel:getUIByName("Label_describe")end function setData(a,b,c)super.setData(a,b,c)a.Label_name:setText(
b.dbItem.name)a.Label_describe:setText(b.dbItem.des)a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
b.dbItem.quality)))a:addItemIcon(b)end function addItemIcon(a,b)if a.itemIcon==nil then a.itemIcon=g.priceIconFactory_TM:createIconById(
g.priceTypeConst.ITEM,b.templateId,1,g.priceTypeConst.TYPE_5,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,false,g.soundConst.SOUND_CHAT_SEND_BTN)
a.itemIcon:setItemInfo(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)a.itemIcon:showNewTip()a.Image_icon:addChild(a.itemIcon)
else a.itemIcon:removeFromParentAndCleanup(true)a.itemIcon=nil a:addItemIcon(b)end end end)_R(
"game/game_TM/modules_TM/bag/bagWareHouse/BagWareHousePanel",function(...)module(...,seeall(
"game.game_TM.modules_TM.bag.BaseBagPanel"),_PS)BagWareHouseCell=_RT"bag.bagWareHouse.BagWareHouseCell"BagWareHouseProxy
=_RT"bag.bagWareHouse.BagWareHouseProxy"function ctor(a,b,c)super.ctor(a,b,c)a.proxy=BagWareHouseProxy:ins()a:initLayout()
a:dataReady()end function initLayout(a)a.panel=g.baseJsonUI:new("UI_timeMachine_Bag_ItemPanel")a.listview=a.panel:getUIByName(
"ListView_show")a.btnItem=a.panel:getUIByName("Button_item")a.btnget=a.panel:getUIByName("Button_get")a:addWidget(a.panel)
a:setBlackBg()a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:panelReady()end _B(
_M,"initListView",4974)function initBtnInfo(a)a.btnItem:setTitleText(lang("bag_button_item"))a.btnItem:setTag(BagConsts.BUTTON_WARE_HOUSE)
a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(
0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local b={}b[a.btnItem]=function()a:onBtnCallback()
end a.tabButtons:setButtons(b)a.tabButtons:setDefaultSelect(a.btnItem)end function updateData(a)local b=a.proxy:getItemTbByBagType(
BagConsts.BAG[a.tabButtons.currentBtn:getTag()])if#b>0 then g.util:shader(a.btnget,0)a.btnget:setTouchEnabled(true)else
g.util:shader(a.btnget,1)a.btnget:setTouchEnabled(false)end a:updateGridStatus()return b end function cellCreater(a,b,c)
local d=c.dbItem.type local e=BagWareHouseCell local f="BagWareHouseCell"local g=a._listViewAdapter:getCellByCellTypeFromPool(
f)if g then return g end g=e:new()g:setCellType(f)return g end function createTabEvent(a)local b={}b["Button_back"]=
function()a:close()end b["Button_get"]=function()a:getReward()end return b end function createTabSound(a)local b={}b[
"Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function getReward(a)a.proxy:getReward()end function getName(a)return g.panelNameConst_TM.bagWareHousePanel end end)_R(
"game/game_TM/modules_TM/bag/bagWareHouse/BagWareHouseProxy",function(...)module(...,seeall(
"game.game_TM.modules_TM.bag.BaseBagProxy"),_PS)_B(_M,"ins",951,"ctor",223)function getReward(a)g.network:sendMsg(
"tmBag.recvWareHouse",function(b,c)a:onGetReward(b,c)end)end function onGetReward(a,b,c)if b=="ok"then g.alertSuspend:showAlert(
lang("friend_6"))end end end)_R("game/game_TM/modules_TM/bag/components/bagEmpty/BagEmptyCell",function(...)module(...,
_SM"bag.components.bagEmpty.BagEmptyCell",_PS)super=super.super _BT(_M,"selected",7411)function setData(a)a:clearIcon()a.img_icon:setVisible(
false)a.linkDb=g.databaseManager_TM.timeMachinelinkConfigDBReader:getRowById(a._linkId)a.lb_info:setText(string.format(
"%s>>",a.linkDb.name))if a.linkDb.link_type==g.linkGuideConst.LINK_SHOP then a:setShopIcon()elseif a.linkDb.link_type==g.linkGuideConst.LINK_FUNCTION
then a:setFunctionIcon()end end end)_R("game/game_TM/modules_TM/bag/components/bagFragmentCompose/BagFragmentCompose",
function(...)module(...,_SU"BasePanel",_PS)PageNavigator=require"ui.PageNavigatorUI"USEMAX=99999 _B(_M,"ctor",5784,
"init",7857,"setItemInfo",7882)_BT(_M,"addItemIcon",7130)_B(_M,"addTen",1645,"reduceTen",1646,"createTabEvent",7033,
"createTabSound",6445,"dispose",3657)_BT(_M,"getName",359)_B(_M,"min",606,"max",1392)function useItem(a)local b=(a._pageNavigator
and tonumber(a._pageNavigator:getCurrentPage()))or 1 if b<1 then b=1 end if b>USEMAX then b=USEMAX end local c=a._callBack
a._callBack=nil a:close()if c then pcall(c,b)end end function reOpen(a,b)if type(b)~="table"then return end a._data=b.data
or a._data a._composeData=b.composeData or a._composeData a._type=b.type a._callBack=b.cb or a._callBack if a._data and
a._composeData then a:setItemInfo(a._data)end end end)_R(
"game/game_TM/modules_TM/bag/components/bagFragmentSell/BagFragmentSellProxy",function(...)module(...,_SM
"bag.components.bagFragmentSell.BagFragmentSellProxy",_PS)super=super.super sellMap=nil currentSelectedNum=nil
currentPrice=nil currentType=nil currentClass=nil _B(_M,"ins",951)_BT(_M,"essentialData",1494)_BT(_M,"getArmFragment",
3709,"getHeroFragment",3713,"getAwakeFragment",3707,"getTreasureFragment",3717,"getPetFragment",3716,"getGodFragment",
3712,"getGodAnimalFragment",3711,"getHeroLegendItem",3714,"getHeroLegendFragment",3715,"getBrochureFragment",3708,
"getBingFuFragment",5753,"getItem",6525)_BT(_M,"filterQualityData",7822)function refineryHeroLegend(a,b)if#b<=0 then
return end g.network:sendMsg("tmRefinery.refineryHeroLegend",function(b,c)a:onRefineryHeroLegend(b,c)end,{b})end _BT(_M,
"onRefineryHeroLegend",6351)_BT(_M,"onRefineryArmFragmentInterFace",6351,"refineryArmFragmentMethodName",323)_BT(_M,
"onRefineryHeroFragmentInterFace",6351,"refineryHeroFragmentMethodName",327)end)_R(
"game/game_TM/modules_TM/bag/components/bagFullTip/BagFullTip",function(...)module(...,_SU"BasePanel",_PS)BagConsts=_RM
"bag.BagConst.BagConsts"BagArmProxy=_RT"bag.bagArm.BagArmProxy"BagSoulProxy=_RT"bag.bagSoul.BagSoulProxy"BagAwakeProxy=
_RT"bag.bagAwake.BagAwakeProxy"BagSpiritProxy=_RM"bag.bagSpirit.BagSpiritProxy"BagPetProxy=_RT"bag.bagPet.BagPetProxy"
BagGodProxy=_RT"bag.bagGod.BagGodProxy"BagGodAnimalProxy=_RM"bag.bagGodAnimal.BagGodAnimalProxy"BagGemProxy=_RM
"halidom.bag.gemBag.BagGemProxy"BagYanWuProxy=_RM"bag.bagYanWu.BagYanWuProxy"BagCounsellorArmProxy=_RM
"counsellorArm.bag.BagCounsellorArmProxy"_B(_M,"ctor",3272)function _initProxy(a)if a._id==BagConsts.DB_BAG_ARM then a.currentBagOpenTimes
=g.mainData_TM.bagData.bagArmGridOpenTimes a.proxy=BagArmProxy:ins()elseif a._id==BagConsts.DB_BAG_TREASURE then a.currentBagOpenTimes
=g.mainData_TM.bagData.bagTreasureGridOpenTimes a.proxy=BagArmProxy:ins()elseif a._id==BagConsts.DB_BAG_HERO then a.currentBagOpenTimes
=g.mainData_TM.userdata.hero_bag_buy_times a.proxy=BagSoulProxy:ins()elseif a._id==BagConsts.DB_BAG_AWAKE then a.currentBagOpenTimes
=g.mainData_TM.bagData.bagAwakeGridOpenTimes a.proxy=BagAwakeProxy:ins()elseif a._id==BagConsts.DB_BAG_SPIRIT then a.currentBagOpenTimes
=g.mainData_TM.bagData.bagSpiritGridOpenTimes a.proxy=BagSpiritProxy:ins()elseif a._id==BagConsts.DB_BAG_PET then a.currentBagOpenTimes
=g.mainData_TM.bagData.bagPetGridOpenTimes a.proxy=BagPetProxy:ins()elseif a._id==BagConsts.DB_BAG_GOD then a.currentBagOpenTimes
=g.mainData_TM.bagData.bagGodGridOpenTimes a.proxy=BagGodProxy:ins()elseif a._id==BagConsts.DB_BAG_GOD_ANIMAL then a.currentBagOpenTimes
=g.mainData_TM.bagData.bagGodAnimalGridOpenTimes a.proxy=BagGodAnimalProxy:ins()elseif a._id==BagConsts.DB_BAG_GEM then
a.currentBagOpenTimes=g.mainData_TM.bagData.bagGemGridOpenTimes a.proxy=BagGemProxy:ins()elseif a._id==BagConsts.DB_BAG_YANWU_SOUL
then a.currentBagOpenTimes=g.mainData_TM.bagData.bagYanWuSoulGridOpenTimes a.proxy=BagYanWuProxy:ins()elseif a._id==
BagConsts.DB_BAG_COUNSELLOR_ARM then a.currentBagOpenTimes=g.mainData_TM.bagData.bagCounsellorArmGridOpenTimes a.proxy=
BagCounsellorArmProxy:ins()end a.proxy:checkDataAvialable(function(...)a:dataReady()end)end _B(_M,"dataReady",129,
"_initLayout",7611,"createTabEvent",4205,"createTabSound",3375)_BT(_M,"openGird",8030,"sortBag",1567)_B(_M,
"getCurrentOpenGridGold",3643,"dispose",965)_BT(_M,"getBagDBById",1357)_BT(_M,"getName",360)end)_R(
"game/game_TM/modules_TM/bag/components/bagGuide/BagGuidePanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"BagGuideCell=_RT"bag.components.bagGuide.BagGuideCell"
copyInfoDataController=_RT("copy.copyPanel.CopyInfoDataController"):ins()CopyProxy=_RT"copy.CopyProxy"LinkDto=require(
"game.game_TM.struct_TM.link.LinkDto")_B(_M,"ctor",5135)_BT(_M,"regNote",3482,"removeNote",2825)_B(_M,"_initLayout",8023)
_BT(_M,"createTabEvent",6340)_B(_M,"createTabSound",3378)function _initData(a)local b=nil local c=nil if type(a._data)==
"table"then if a._type=="item"then b=a._data.dbItem.id c=a._data.dbItem a:checkCopyData(c,function()if a.panel then a:setItemInfo(
a._data)end end)a._stronghLink=c.strongh_link else end else if a._type=="item"then b=a._data c=g.itemFactory_TM:getRecord(
a._data)if not c then a:close()return end a:checkCopyHeroLegendData(c,function()a:checkCopyData(c,function()if a.panel
then a:setItemInfoById(a._data)end end)a._stronghLink=c.strongh_link end)elseif a._type=="res"then c=g.databaseManager_TM.priceIconReader:getRowById(
a._data)if not c then a:close()return end a:checkCopyHeroLegendData(c,function()a:checkCopyData(c,function()if a.panel
then a:setResInfoById(a._data)end end)end)else c=g.databaseManager_TM.heroReader:getRowById(a._data)if not c then a:close()
return end a:checkCopyHeroLegendData(c,function()a:checkCopyData(c,function()if a.panel then a:setHeroInfoById(a._data)
end end)end)end end a:_setItemId(b,c)end _BT(_M,"_setItemId",6954)function setItemInfo(a,b)a.lb_name:setText(b.dbItem.name)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))a._listViewAdapter:resetData(a:checkStronghLink(
b.dbItem))if b.tempItemType==g.itemConsts.ITEM_TYPE_FRAGMENT or b.tempItemType==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT
or b.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT then a.lb_have:setText(string.format("%s/%s",b.num+a._fixNum,b.dbItem.frag_count))
else a.lb_have:setText(b.num)end a:addItemIcon(b.dbItem.id)end function setItemInfoById(a,b)local c=g.itemFactory_TM:getRecord(
b)if not c then return end local d=g.itemFactory_TM:getItemTypeByTid(b)a.lb_name:setText(c.name)a.lb_name:setColor(ccc3(
g.qualityColourConst.getColourByQualityId(c.quality)))a._listViewAdapter:resetData(a:checkStronghLink(c))local e=g.mainData_TM.bagData:getNumByTempId(
b)+a._fixNum if d==g.itemConsts.ITEM_TYPE_FRAGMENT or d==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT or d==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT
then a.lb_have:setText(string.format("%s/%s",e,c.frag_count))else a.lb_have:setText(e)end a:addItemIcon(b)end _BT(_M,
"setResInfoById",6668,"setHeroInfoById",6711)_B(_M,"checkCopyHeroLegendData",6456,"checkCopyData",6458,
"checkStronghLink",7698,"sortCopy",7014)_BT(_M,"addHeroIcon",6761,"addItemIcon",7539,"addResIcon",6667)_B(_M,"dispose",
6390)_BT(_M,"getName",362)end)_R("game/game_TM/modules_TM/bag/components/bagHeroStatusBar/BagHeroButtonBar",function(...)
module(...,_SM"bag.components.bagHeroStatusBar.BagHeroButtonBar",_PS)super=super.super function openSwitchStatus(a)local
b=false if a._data.index==2 then b=g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_1)elseif a._data.index
==3 then b=g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_6)elseif a._data.index==4 then b=g.mainData_TM.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_29)else end if b then a.img_lock:setVisible(false)else a.img_lock:setVisible(true)end a.bt_grow:setTitleText(
a._data.name)end function jump(a)if a._data.index==2 then if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_1,
true)==false then return end elseif a._data.index==3 then if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_6,
true)==false then return end elseif a._data.index==4 then if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_29,
true)==false then return end else end a:_guideNextStep()g.moduleManager.open(g.panelNameConst_TM.formationHeroDetail,{a._data.hid,
nil,a._data.index})end end)_R("game/game_TM/modules_TM/bag/components/bagItemChoose/BagChooseCell",function(...)module(
...,_SM"bag.components.bagItemChoose.BagChooseCell",_PS)super=super.super BagChooseProxy=_RT
"bag.components.bagItemChoose.BagChooseProxy"BaseItemIcon=require("game.game_TM.struct_TM.itemIcon.BaseItemIcon")
_isSelect=nil _index=nil _data=nil _B(_M,"ctor",7674)function selected(a,b,c)if c==TOUCH_EVENT_ENDED then local d=(a._data and a._data[1]==g.priceTypeConst.SKIN and g.mainData_TM.heroSkinData)and g.mainData_TM.heroSkinData:getSkinById(a._data[2])or nil if d and d.isActivate and not d.dbItem.heroSkin_dressStar_open then g.alertSuspend:showAlert(lang("translate_4267"))return end if d and d.start_level==d.dbItem.star_limit then g.alertSuspend:showAlert(lang("translate_4513"))return end local e=false if d and not d.isActivate and not d.dbItem.heroSkin_dressStar_open then e=true end sendNotification(g.noteConst_TM.NOTE_HEROSKIN_BAG_SELECT,e)if a._isSelect==false then if a.proxy.itemChoose.currentSelected then a.proxy.itemChoose.currentSelected:cancleSelect()end a.proxy.itemChoose.currentSelected=a a.proxy.itemChoose.index=a._index a._isSelect=true a.img_sign:setVisible(true)else a:cancleSelect()end AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)end end function addItemIcon(a,b)if a.itemIcon==nil then a.itemIcon=g.priceIconFactory_TM:createIconByTable(
b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a.itemIcon:setPosition(ccp(a.img_icon:getPositionX(),
a.img_icon:getPositionY()))a:addChild(a.itemIcon)if not a.imageIsHave then a.imageIsHave=ImageView:create()a.imageIsHave:loadTexture(
string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_yiyongyou"))a.imageIsHave:setPosition(ccp(a.img_icon:getPositionX()
+a.img_icon:getSize().width,a.img_icon:getPositionY()+a.img_icon:getSize().height))a.imageIsHave:setAnchorPoint(ccp(1,1))
a:addChild(a.imageIsHave)end local c=b[1]local d,e if c==g.priceTypeConst.ITEM then a.imageIsHave:setVisible(false)local
f=a.itemIcon:getItemInfo()d=f.dbItem.name e=f.dbItem.quality elseif c==g.priceTypeConst.FASHION then local di=g.mainData_TM.userdata and g.mainData_TM.userdata.dress_info local h=(di and di[b[2]]~=nil)==true a.imageIsHave:setVisible(h)local i=g.databaseManager_TM.fashionReader:getRowById(b[2])d=i and i.name or""e=i and i.quality or 1 elseif c==g.priceTypeConst.HERO_DRESS then local dm=g.mainData_TM.heroDressData and g.mainData_TM.heroDressData.dressMap local j=(dm and dm[b[2]])==true a.imageIsHave:setVisible(j)local k=g.databaseManager_TM.heroDressReader:getRowById(b[2])d=k and g.priceIconFactory_TM:formatHeroDressName(b[2],k.name)or""e=k and k.quality or 1 elseif b[1]==g.priceTypeConst.HERO_TITLE then local td=g.mainData_TM.heroTitleData and g.mainData_TM.heroTitleData.titleData local te=td and td[b[2]]local l=(te and te.data~=0)==true a.imageIsHave:setVisible(l)local m=g.databaseManager_TM.heroTitleReader:getRowById(b[2])d=m and m.name or""e=m and m.quality or 1 elseif c==g.priceTypeConst.SKIN then local sk=g.mainData_TM.heroSkinData and g.mainData_TM.heroSkinData:getSkinById(b[2])local o=(sk and sk.isActivate)==true a.imageIsHave:setVisible(o)local p=g.databaseManager_TM.heroDressReader:getRowById(b[2])d=p and g.priceIconFactory_TM:formatHeroDressName(b[2],p.name)or""e=p and p.quality or 1 elseif c==g.priceTypeConst.ITWM_HEAD_FRAME then local hasHf=false local va=g.mainData_TM.userdata and g.mainData_TM.userdata.va_avatar if type(va)=="table"then for _,id in pairs(va)do if tonumber(id)==b[2]then hasHf=true break end end end a.imageIsHave:setVisible(hasHf)local hf=g.databaseManager.headFrameReader:getRowById(b[2])d=hf and hf.avatar_box_name or""e=hf and hf.avatar_box_quality or 1 else a.imageIsHave:setVisible(false)d=g.priceIconFactory_TM:getPriceNameByTypeAndID(c,b[2]or 0)e=g.priceIconFactory_TM:getPriceQualityByTypeAndID(c,b[2]or 0)or 1 end a.lb_name:setText(d)if c==g.priceTypeConst.SKIN then g.util.addLabelStrokeHex(a.lb_name,"0b0e89",1)a.lb_name:setColor(ccc3(255,230,242))else g.util.addLabelStrokeHex(a.lb_name,"000000",1)a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(e)))end else a:removeChild(
a.itemIcon)a:removeChild(a.imageIsHave)a.itemIcon=nil a.imageIsHave=nil a:addItemIcon(b)end end end)_R("game/game_TM/modules_TM/bag/components/bagItemChoose/BagItemChoosePanel",function(...)module(...,_SM"bag.components.bagItemChoose.BagItemChoosePanel",_PS)super=super.super _M=getfenv(1)BagChooseCell=_RT"bag.components.bagItemChoose.BagChooseCell"BagChooseProxy=_RT"bag.components.bagItemChoose.BagChooseProxy"function ctor(a,b,c)super.ctor(a,b,c)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.proxy=BagChooseProxy:ins()a._data=c.data a._id=c.id a._sureCb=c.sureCb a._num=c.num or 1 a.select_max_num=c.select_max_num a.flag=c.flag a:init()a:addNoter()end function addNoter(a)regNotification(g.noteConst_TM.NOTE_HEROSKIN_BAG_SELECT,a.resetMaxNum,a)end function removeNoter(a)removeNotification(g.noteConst_TM.NOTE_HEROSKIN_BAG_SELECT,a)end function chooseItem(a)if a.proxy.itemChoose.currentSelected==nil then g.alertSuspend:showAlert(lang("zyl_bag_26"))else local b=function()local b={}b.id=a._id b.index=a.proxy.itemChoose.index b.num=a._pageNavigator:getCurrentPage()b.flag=a.flag sendNotification(g.noteConst_TM.BAG_CHOOSECELLCALL,b)if a._sureCb then a._sureCb(b)end a:close()end local c,d=a:checkHeroTitle(a.proxy.itemChoose.index)if c then local e={lang("translate_2036"),lang("translate_2502"),lang("translate_2503"),lang("translate_2841")}local f={cancelCb=nil,sureCb=b,tip1=e[d],tip2="",spendNum=0,title=lang("friend_20"),cancelBtnText=lang("friend_19"),sureBtnText=lang("friend_18")}g.moduleManager.open(g.panelNameConst_TM.spendGoldPanel,f)else b()end end end function checkHeroTitle(a,b)local c=a._data and a._data[b]if not c then return false end if c[1]==g.priceTypeConst.HERO_TITLE then local td=g.mainData_TM.heroTitleData and g.mainData_TM.heroTitleData.titleData local d=td and td[c[2]]if d and d.data~=0 then return true,1 end elseif c[1]==g.priceTypeConst.FASHION then local di=g.mainData_TM.userdata and g.mainData_TM.userdata.dress_info if di and di[c[2]]then return true,2 end elseif c[1]==g.priceTypeConst.HERO_DRESS then local dm=g.mainData_TM.heroDressData and g.mainData_TM.heroDressData.dressMap if dm and dm[c[2]]then local h=g.databaseManager_TM.heroDressReader:getRowById(c[2])if h and h.is_heroStory==1 then return true,4 end return true,3 end end return false end function dispose(a)a.proxy.itemChoose={}a.proxy=nil a._pageNavigator=nil a:removeNoter()super.dispose(a)end function getName(a)return g.panelNameConst_TM.bagItemChoosePanel end end)_R("game/game_TM/modules_TM/bag/components/bagArmTip/BagArmTipPanel",function(...)module(...,seeall("ui.BasePanel"),
package.seeall)ArmInfoPanel=require("game.game_TM.ui_TM.itemsTipsUI.arm.ArmInfoPanel")function ctor(self,options,...)
super.ctor(self,options,...)local arg={...}if type(arg[1])~="table"then if self.abortCtor then self:abortCtor()else self._closedDuringCtor
=true end return end self:_initLayout(arg[1])end function _initLayout(self,item)self.panel=g.baseJsonUI:new(
"UI_Tips_ArmTipsPanel")self.panel_show=self.panel:getUIByName("Panel_show")self:addWidget(self.panel)self.panel:addEvent(
self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())local size=self.panel:getSize()self.panel:setPosition(
ccp((g.config.fixSize.width-size.width)*0.5,(g.config.fixSize.height-size.height)*0.5))self.panelArmInfo=ArmInfoPanel:new({
data=item,closeCb=self.close,closeCbParam=self})self.panel_show:addChild(self.panelArmInfo)end function setTitleName(
self,type)if type==g.itemConsts.ITEM_TYPE_ARM then self.lb_title:setText(lang("zyl_bag_18"))elseif type==g.itemConsts.ITEM_TYPE_TREASURE
then self.lb_title:setText(lang("zyl_bag_19"))end end function createTabEvent(self)local tab={}tab["Button_return"]=
function()self:close()end return tab end function createTabSound(self)local tab={}tab["Button_return"]=g.soundConst.SOUND_UI_NORMAL_CLOSE
return tab end function dispose(self)self.panelArmInfo:removeRes()super.dispose(self)end function getName(self)return g.panelNameConst_TM.bagArmTipPanel
end end)_R("game/game_TM/modules_TM/bag/components/bagAwakeTip/BagAwakeTipPanel",function(...)module(...,seeall(
"ui.BasePanel"),package.seeall)AwakeInfoPanel=require("game.game_TM.ui_TM.itemsTipsUI.awake.AwakeInfoPanel")function
ctor(self,options,...)super.ctor(self,options,...)local arg={...}if type(arg[1])~="table"then if self.abortCtor then
self:abortCtor()else self._closedDuringCtor=true end return end self:_initLayout(arg[1])end function _initLayout(self,
item)self.panel=g.baseJsonUI:new("UI_privateTreasure_infoBg")self.panel_show=self.panel:getUIByName("Panel_show")self:addWidget(
self.panel)self.panel:addEvent(self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())local size=
self.panel:getSize()self.panel:setPosition(ccp((g.config.fixSize.width-size.width)*0.5,(g.config.fixSize.height-size.height)
*0.5))self.panelArmInfo=AwakeInfoPanel:new({data=item,closeCb=self.close,closeCbParam=self})self.panel_show:addChild(
self.panelArmInfo)end function createTabEvent(self)local tab={}tab["Button_return"]=function()self:close()end return tab
end function createTabSound(self)local tab={}tab["Button_return"]=g.soundConst.SOUND_UI_NORMAL_CLOSE return tab end
function dispose(self)super.dispose(self)end function getName(self)return g.panelNameConst_TM.bagAwakeTipPanel end end)
