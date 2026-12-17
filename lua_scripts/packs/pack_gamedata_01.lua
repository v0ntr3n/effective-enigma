local _P=require("packs.init")local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SC=_P.sc local
_RM=_P.rm local _RT=_P.rt local _RS=_P.rs local _RC=_P.rc _R("game/game_TM/gamedata_TM/BagData",function()return
function(...)module(...,_SC"BindableData",_PS)BagConsts=_RM"bag.BagConst.BagConsts"CheckDecomposeRedPointManager=_RM
"decompose.checkDecomposeRedPointManager.CheckDecomposeRedPointManager"bagItemGridStart=nil bagItemMaxNum=nil bagItemMap
=nil bagArmGridStart=nil bagArmMaxNum=nil bagArmGridOpenTimes=nil bagArmMap=nil bagTreasureGridStart=nil
bagTreasureMaxNum=nil bagTreasureGridOpenTimes=nil bagTreasureMap=nil bagFragmentGridStart=nil bagFragmentMaxNum=nil
bagFragmentMap=nil bagAwakeGridStart=nil bagAwakeMaxNum=nil bagAwakeMap=nil bagAwakeGridOpenTimes=nil
bagAwakeFragmentGridStart=nil bagAwakeFragmentMaxNum=nil bagAwakeFragmentMap=nil bagPetGridStart=nil bagPetMaxNum=nil
bagPetMap=nil bagPetGridOpenTimes=nil bagPetFragmentGridStart=nil bagPetFragmentMaxNum=nil bagPetFragmentMap=nil
bagSpiritGridStart=nil bagSpiritMaxNum=nil bagSpiritMap=nil bagSpiritGridOpenTimes=nil bagTreasureFragmentGridStart=nil
bagTreasureFragmentMaxNum=nil bagTreasureFragmentMap=nil bagGodGridStart=nil bagGodMaxNum=nil bagGodMap=nil
bagGodGridOpenTimes=nil bagGodFragmentGridStart=nil bagGodFragmentMaxNum=nil bagGodFragmentMap=nil bagYanWuMap=nil
bagYanWuGridStart=nil bagYanWuMaxNum=nil bagYanWuFragmentMap=nil bagYanWuFragmentGridStart=nil bagYanWuFragmentMaxNum=
nil bagYanWuSoulMap=nil bagYanWuSoulGridStart=nil bagYanWuSoulMaxNum=nil bagYanWuSoulGridOpenTimes=nil
bagYanWuGridOpenTimes=nil bagGodAnimalGridStart=nil bagGodAnimalMaxNum=nil bagGodAnimalMap=nil bagGodAnimalGridOpenTimes
=nil bagGodAnimalFragmentGridStart=nil bagGodAnimalFragmentMaxNum=nil bagGodAnimalFragmentMap=nil bagHeroLegendMap=nil
bagHeroLegendGridStart=nil bagHeroLegendFragmentMap=nil bagHeroLegendFragmentGridStart=nil bagBrochureMap=nil
bagBrochureGridStart=nil bagBrochureFragmentMap=nil bagBrochureFragmentGridStart=nil bagHalidomFragmentMap=nil
bagHalidomFragmentGridStart=nil bagGemMap=nil bagGemGridStart=nil bagGemGridOpenTimes=nil bagGemMaxNum=nil
bagBingFuFragmentMap=nil bagBingFuFragmentGridStart=nil bagSoulSkillGridStart=nil bagCounsellorMap=nil
bagCounsellorFragmentMap=nil bagCounsellorArmMap=nil bagCounsellorArmFragmentMap=nil bagSoulStoneMap=nil
bagSoulStoneFragmentMap=nil bagPloyFragmentMap=nil bagSoulGridStart=nil bagSoulMaxNum=nil bagSoulMap=nil bagItemsData=
nil tempNums=nil bagItemTbRemove=nil bagItemTbAdd=nil bagItemNumChange=nil bagChange=nil lastTime=nil isNewTb=nil
function methodName(a)return g.netConst_TM.CS_GET_BAG_DATA end _B(_M,"methodArgs",196)function toString(a)return
"BagData_TM"end function parseData(a,b)a.daily_use={}for c,d in pairs(b.daily_use)do a.daily_use[tonumber(c)]=d end a.bagItemGridStart
=tonumber(b.gridStart[BagConsts.BAG_ITEM])a.bagItemMaxNum=tonumber(b.gridMaxNum[BagConsts.BAG_ITEM])a.bagArmGridStart=
tonumber(b.gridStart[BagConsts.BAG_ARM])a.bagArmMaxNum=tonumber(b.gridMaxNum[BagConsts.BAG_ARM])a.bagTreasureGridStart=
tonumber(b.gridStart[BagConsts.BAG_TREASURE])a.bagTreasureMaxNum=tonumber(b.gridMaxNum[BagConsts.BAG_TREASURE])a.bagFragmentGridStart
=tonumber(b.gridStart[BagConsts.BAG_FRAGMENT])a.bagFragmentMaxNum=tonumber(b.gridMaxNum[BagConsts.BAG_FRAGMENT])a.bagSoulGridStart
=tonumber(b.gridStart[BagConsts.BAG_SOUL_FRAGMENT])a.bagSoulMaxNum=tonumber(b.gridMaxNum[BagConsts.BAG_SOUL_FRAGMENT])a.bagAwakeGridStart
=tonumber(b.gridStart[BagConsts.BAG_AWAKE])a.bagAwakeMaxNum=tonumber(b.gridMaxNum[BagConsts.BAG_AWAKE])a.bagAwakeFragmentGridStart
=tonumber(b.gridStart[BagConsts.BAG_AWAKE_FRAGMENT])a.bagAwakeFragmentMaxNum=tonumber(b.gridMaxNum[BagConsts.BAG_AWAKE_FRAGMENT])
a.bagTreasureFragmentGridStart=tonumber(b.gridStart[BagConsts.BAG_TREASURE_FRAGMENT])a.bagTreasureFragmentMaxNum=
tonumber(b.gridMaxNum[BagConsts.BAG_TREASURE_FRAGMENT])a.bagSpiritGridStart=tonumber(b.gridStart[BagConsts.BAG_SPIRIT])a.bagSpiritMaxNum
=tonumber(b.gridMaxNum[BagConsts.BAG_SPIRIT])a.bagArmGridOpenTimes=tonumber(b.gridOpenTimes[BagConsts.BAG_ARM])a.bagTreasureGridOpenTimes
=tonumber(b.gridOpenTimes[BagConsts.BAG_TREASURE])a.bagAwakeGridOpenTimes=tonumber(b.gridOpenTimes[BagConsts.BAG_AWAKE])
a.bagSpiritGridOpenTimes=tonumber(b.gridOpenTimes[BagConsts.BAG_SPIRIT])if g.mainData_TM.userdata.pet_close==false then
a.bagPetGridStart=tonumber(b.gridStart[BagConsts.BAG_PET])or 100001 a.bagPetMaxNum=tonumber(b.gridMaxNum[BagConsts.BAG_PET])
or 200 a.bagPetFragmentGridStart=tonumber(b.gridStart[BagConsts.BAG_PET_FRAGMENT])or 200001 a.bagPetFragmentMaxNum=
tonumber(b.gridMaxNum[BagConsts.BAG_PET_FRAGMENT])or 10000 a.bagPetGridOpenTimes=tonumber(b.gridOpenTimes[BagConsts.BAG_PET])
or 0 end if g.mainData_TM.userdata.godArm_close==false then a.bagGodGridStart=tonumber(b.gridStart[BagConsts.BAG_GOD])or
210001 a.bagGodMaxNum=tonumber(b.gridMaxNum[BagConsts.BAG_GOD])or 200 a.bagGodFragmentGridStart=tonumber(b.gridStart[
BagConsts.BAG_GOD_FRAGMENT])or 220001 a.bagGodFragmentMaxNum=tonumber(b.gridMaxNum[BagConsts.BAG_GOD_FRAGMENT])or 10000
a.bagGodGridOpenTimes=tonumber(b.gridOpenTimes[BagConsts.BAG_GOD])or 0 end if true then a.bagGodAnimalGridStart=tonumber(
b.gridStart[BagConsts.BAG_GOD_ANIMAL])or 310001 a.bagGodAnimalMaxNum=tonumber(b.gridMaxNum[BagConsts.BAG_GOD_ANIMAL])or
200 a.bagGodAnimalFragmentGridStart=tonumber(b.gridStart[BagConsts.BAG_GOD_ANIMAL_FRAGMENT])or 320001 a.bagGodAnimalFragmentMaxNum
=tonumber(b.gridMaxNum[BagConsts.BAG_GOD_ANIMAL_FRAGMENT])or 10000 a.bagGodAnimalGridOpenTimes=tonumber(b.gridOpenTimes[
BagConsts.BAG_GOD_ANIMAL])or 0 end if g.mainData_TM.userdata.yanwu_close==false then a.bagYanWuGridStart=tonumber(b.gridStart[
BagConsts.BAG_YANWU])or 580001 a.bagYanWuMaxNum=tonumber(b.gridMaxNum[BagConsts.BAG_YANWU])or 200 a.bagYanWuFragmentGridStart
=tonumber(b.gridStart[BagConsts.BAG_YANWU_FRAGMENT])or 590001 a.bagYanWuFragmentMaxNum=tonumber(b.gridMaxNum[BagConsts.BAG_YANWU_FRAGMENT])
or 10000 a.bagYanWuGridOpenTimes=tonumber(b.gridOpenTimes[BagConsts.BAG_YANWU])or 0 end a.bagYanWuSoulGridStart=tonumber(
b.gridStart[BagConsts.BAG_YANWU_SOUL])or 600001 a.bagYanWuSoulMaxNum=tonumber(b.gridMaxNum[BagConsts.BAG_YANWU_SOUL])or
10000 a.bagYanWuSoulGridOpenTimes=tonumber(b.gridOpenTimes[BagConsts.BAG_YANWU_SOUL])or 0 a.bagHeroLegendGridStart=
tonumber(b.gridStart[BagConsts.BAG_HERO_LEGEND])or 420001 a.bagHeroLegendFragmentGridStart=tonumber(b.gridStart[
BagConsts.BAG_HERO_LEGEND_FRAGMENT])or 420001 a.bagBrochureGridStart=tonumber(b.gridStart[BagConsts.BAG_BROCHURE])or
510001 a.bagBrochureFragmentGridStart=tonumber(b.gridStart[BagConsts.BAG_BROCHURE_FRAGMENT])or 520001 a.bagHalidomFragmentGridStart
=tonumber(b.gridStart[BagConsts.BAG_HALIDOM_FRAGMENT])or 230001 a.bagGemGridStart=tonumber(b.gridStart[BagConsts.BAG_GEM])
or 240001 a.bagGemGridOpenTimes=tonumber(b.gridOpenTimes[BagConsts.BAG_GEM])or 0 a.bagGemMaxNum=tonumber(b.gridMaxNum[
BagConsts.BAG_GEM])or 10000 a.bagBingFuFragmentGridStart=tonumber(b.gridStart[BagConsts.BAG_BINGFU_FRAGMENT])or 530001 a.bagSoulSkillGridStart
=tonumber(b.gridStart[BagConsts.BAG_SOUL_SKILL])or 540001 a.bagCounsellorArmSoulGridStart=tonumber(b.gridStart[BagConsts.BAG_COUNSELLOR_ARM])
or 630001 a.bagCounsellorArmMaxNum=tonumber(b.gridMaxNum[BagConsts.BAG_COUNSELLOR_ARM])or 10000 a.bagCounsellorArmGridOpenTimes
=tonumber(b.gridOpenTimes[BagConsts.BAG_COUNSELLOR_ARM])or 0 a.bagSoulStoneSoulGridStart=tonumber(b.gridStart[BagConsts.BAG_COUNSELLOR_ARM])
or 650001 a.bagItemMap={}a.bagArmMap={}a.bagSoulMap={}a.bagFragmentMap={}a.bagTreasureMap={}a.bagAwakeMap={}a.bagAwakeFragmentMap
={}a.bagTreasureFragmentMap={}a.bagSpiritMap={}a.bagYanWuMap={}a.bagYanWuFragmentMap={}a.bagYanWuSoulMap={}a.bagPetMap={}
a.bagPetFragmentMap={}a.bagGodMap={}a.bagGodFragmentMap={}a.bagGodAnimalMap={}a.bagGodAnimalFragmentMap={}a.bagHeroLegendMap
={}a.bagHeroLegendFragmentMap={}a.bagBrochureMap={}a.bagBrochureFragmentMap={}a.bagHalidomFragmentMap={}a.bagGemMap={}a.bagBingFuFragmentMap
={}a.bagSoulSkillMap={}a.bagStatueFragmentMap={}a.bagBingShuFragmentMap={}a.bagJobSkillFragmentMap={}a.bagCounsellorMap={}
a.bagCounsellorFragmentMap={}a.bagCounsellorArmMap={}a.bagCounsellorArmFragmentMap={}a.bagSoulStoneMap={}a.bagSoulStoneFragmentMap
={}a.bagGreatSealFragmentMap={}a.bagSoulJadeMap={}a.bagSoulJadeFragmentMap={}a.bagWareHouseMap={}a.bagPloyFragmentMap={}
a.bagItemsData={[BagConsts.BAG_ITEM]=a.bagItemMap,[BagConsts.BAG_ARM]=a.bagArmMap,[BagConsts.BAG_SOUL_FRAGMENT]=a.bagSoulMap,[
BagConsts.BAG_FRAGMENT]=a.bagFragmentMap,[BagConsts.BAG_TREASURE]=a.bagTreasureMap,[BagConsts.BAG_AWAKE]=a.bagAwakeMap,[
BagConsts.BAG_AWAKE_FRAGMENT]=a.bagAwakeFragmentMap,[BagConsts.BAG_TREASURE_FRAGMENT]=a.bagTreasureFragmentMap,[
BagConsts.BAG_SPIRIT]=a.bagSpiritMap,[BagConsts.BAG_PET]=a.bagPetMap,[BagConsts.BAG_PET_FRAGMENT]=a.bagPetFragmentMap,[
BagConsts.BAG_GOD]=a.bagGodMap,[BagConsts.BAG_GOD_FRAGMENT]=a.bagGodFragmentMap,[BagConsts.BAG_GOD_ANIMAL]=a.bagGodAnimalMap,[
BagConsts.BAG_GOD_ANIMAL_FRAGMENT]=a.bagGodAnimalFragmentMap,[BagConsts.BAG_HERO_LEGEND]=a.bagHeroLegendMap,[BagConsts.BAG_HERO_LEGEND_FRAGMENT]
=a.bagHeroLegendFragmentMap,[BagConsts.BAG_BROCHURE]=a.bagBrochureMap,[BagConsts.BAG_BROCHURE_FRAGMENT]=a.bagBrochureFragmentMap,[
BagConsts.BAG_HALIDOM_FRAGMENT]=a.bagHalidomFragmentMap,[BagConsts.BAG_GEM]=a.bagGemMap,[BagConsts.BAG_BINGFU_FRAGMENT]=
a.bagBingFuFragmentMap,[BagConsts.BAG_SOUL_SKILL]=a.bagSoulSkillMap,[BagConsts.BAG_STATUE_FRAGMENT]=a.bagStatueFragmentMap,[
BagConsts.BAG_BINGSHU_FRAGMENT]=a.bagBingShuFragmentMap,[BagConsts.BAG_JOB_SKILL_FRAGMENT]=a.bagJobSkillFragmentMap,[
BagConsts.BAG_YANWU]=a.bagYanWuMap,[BagConsts.BAG_YANWU_FRAGMENT]=a.bagYanWuFragmentMap,[BagConsts.BAG_YANWU_SOUL]=a.bagYanWuSoulMap,[
BagConsts.BAG_COUNSELLOR]=a.bagCounsellorMap,[BagConsts.BAG_COUNSELLOR_FRAGMENT]=a.bagCounsellorFragmentMap,[BagConsts.BAG_COUNSELLOR_ARM]
=a.bagCounsellorArmMap,[BagConsts.BAG_COUNSELLOR_ARM_FRAGMENT]=a.bagCounsellorArmFragmentMap,[BagConsts.BAG_SOUL_STONE]=
a.bagSoulStoneMap,[BagConsts.BAG_SOUL_STONE_FRAGMENT]=a.bagSoulStoneFragmentMap,[BagConsts.BAG_SOUL_JADE]=a.bagSoulJadeMap,[
BagConsts.BAG_SOUL_JADE_FRAGMENT]=a.bagSoulJadeFragmentMap,[BagConsts.BAG_WARE_HOUSE]=a.bagWareHouseMap,[BagConsts.BAG_PLOY_FRAGMENT]
=a.bagPloyFragmentMap,[BagConsts.BAG_GREAT_SEAL_FRAGMENT]=a.bagGreatSealFragmentMap}a:createItemInTb(b[BagConsts.BAG_ITEM],
a.bagItemMap)a:createItemInTb(b[BagConsts.BAG_ARM],a.bagArmMap)a:createItemInTb(b[BagConsts.BAG_TREASURE],a.bagTreasureMap)
a:createItemInTb(b[BagConsts.BAG_FRAGMENT],a.bagFragmentMap)a:createItemInTb(b[BagConsts.BAG_SOUL_FRAGMENT],a.bagSoulMap)
a:createItemInTb(b[BagConsts.BAG_AWAKE],a.bagAwakeMap)a:createItemInTb(b[BagConsts.BAG_AWAKE_FRAGMENT],a.bagAwakeFragmentMap)
a:createItemInTb(b[BagConsts.BAG_TREASURE_FRAGMENT],a.bagTreasureFragmentMap)a:createItemInTb(b[BagConsts.BAG_SPIRIT],a.bagSpiritMap)
a:createItemInTb(b[BagConsts.BAG_PET],a.bagPetMap)a:createItemInTb(b[BagConsts.BAG_PET_FRAGMENT],a.bagPetFragmentMap)a:createItemInTb(
b[BagConsts.BAG_GOD],a.bagGodMap)a:createItemInTb(b[BagConsts.BAG_GOD_FRAGMENT],a.bagGodFragmentMap)a:createItemInTb(b[
BagConsts.BAG_GOD_ANIMAL],a.bagGodAnimalMap)a:createItemInTb(b[BagConsts.BAG_GOD_ANIMAL_FRAGMENT],a.bagGodAnimalFragmentMap)
a:createItemInTb(b[BagConsts.BAG_HERO_LEGEND],a.bagHeroLegendMap)a:createItemInTb(b[BagConsts.BAG_HERO_LEGEND_FRAGMENT],
a.bagHeroLegendFragmentMap)a:createItemInTb(b[BagConsts.BAG_BROCHURE],a.bagBrochureMap)a:createItemInTb(b[BagConsts.BAG_BROCHURE_FRAGMENT],
a.bagBrochureFragmentMap)a:createItemInTb(b[BagConsts.BAG_HALIDOM_FRAGMENT],a.bagHalidomFragmentMap)a:createItemInTb(b[
BagConsts.BAG_BINGFU_FRAGMENT],a.bagBingFuFragmentMap)a:createItemInTb(b[BagConsts.BAG_GEM],a.bagGemMap)a:createItemInTb(
b[BagConsts.BAG_SOUL_SKILL],a.bagSoulSkillMap)a:createItemInTb(b[BagConsts.BAG_STATUE_FRAGMENT],a.bagStatueFragmentMap)a:createItemInTb(
b[BagConsts.BAG_BINGSHU_FRAGMENT],a.bagBingShuFragmentMap)a:createItemInTb(b[BagConsts.BAG_JOB_SKILL_FRAGMENT],a.bagJobSkillFragmentMap)
a:createItemInTb(b[BagConsts.BAG_YANWU],a.bagYanWuMap)a:createItemInTb(b[BagConsts.BAG_YANWU_FRAGMENT],a.bagYanWuFragmentMap)
a:createItemInTb(b[BagConsts.BAG_YANWU_SOUL],a.bagYanWuSoulMap)a:createItemInTb(b[BagConsts.BAG_COUNSELLOR],a.bagCounsellorMap)
a:createItemInTb(b[BagConsts.BAG_COUNSELLOR_FRAGMENT],a.bagCounsellorFragmentMap)a:createItemInTb(b[BagConsts.BAG_COUNSELLOR_ARM],
a.bagCounsellorArmMap)a:createItemInTb(b[BagConsts.BAG_COUNSELLOR_ARM_FRAGMENT],a.bagCounsellorArmFragmentMap)a:createItemInTb(
b[BagConsts.BAG_SOUL_STONE],a.bagSoulStoneMap)a:createItemInTb(b[BagConsts.BAG_SOUL_STONE_FRAGMENT],a.bagSoulStoneFragmentMap)
a:createItemInTb(b[BagConsts.BAG_SOUL_JADE],a.bagSoulJadeMap)a:createItemInTb(b[BagConsts.BAG_SOUL_JADE_FRAGMENT],a.bagSoulJadeFragmentMap)
a:createItemInTb(b[BagConsts.BAG_WARE_HOUSE],a.bagWareHouseMap)a:createItemInTb(b[BagConsts.BAG_PLOY_FRAGMENT],a.bagPloyFragmentMap)
a:createItemInTb(b[BagConsts.BAG_GREAT_SEAL_FRAGMENT],a.bagGreatSealFragmentMap)a:initTempNums()a:checkRedPoint()a.isNewTb
={}a.lastTime=g.timeManager:getServerTime()if a._isReg==nil then a:regPushback()a._isReg=true end if not a._bind then g.mainData_TM.userdata:bindSetter(
"level",function()local a=g.databaseManager_TM.currentConfigReader:getGemOpenLevel()if g.mainData_TM.userdata.level==a
then end local b=g.databaseManager_TM.openSwitchReader:getRowById(g.openSwitchConst_TM.NODE_195).require_lv if g.mainData_TM.userdata.level
==b then end end,a)a._bind=true end a:push2FixedTimeRefreshNoDelay()end function fixedTimeRefreshNoDelay(a)a.daily_use={}
end function createItemInTb(a,b,c)if b==nil then return end for e,f in pairs(toarray(b))do local _ok,_it=pcall(g.itemFactory_TM.creatItem,
g.itemFactory_TM,f,e)if _ok and _it~=nil then c[e]=_it end end end function initTempNums(a)a._equipTypeCache=nil a._rpCache
=nil a._cachedSoulStoneRp=nil a._cachedSoulJadeRp=nil a.tempNums={}for b,c in pairs(a.bagItemsData)do for d,e in pairs(c)
do local f=e.templateId local g=a.tempNums[f]if g==nil then g={}a.tempNums[f]=g end g[d]=e end end end _B(_M,
"getArmNumByTempId",5713)function getMetiralNumByTempId(a,b)local c=false local d=g.itemFactory_TM:getItemTypeByTid(b)if
d==g.itemConsts.ITEM_TYPE_ARM or d==g.itemConsts.ITEM_TYPE_PET then c=true end local e=a.tempNums[b]local f=0 if e==nil
then return f end for h,i in pairs(e)do if c then if i:isReinforced()or i:isProgressed()then else f=f+i.num end else f=f
+i.num end end return f end function getNumByTempId(a,b)local c=a.tempNums[b]local d=0 if c==nil then return d end for e,
f in pairs(c)do d=d+f.num end return d end function getItemByTempId(a,b)local c={}if a.tempNums[b]==nil then return c
end for d,e in pairs(a.tempNums[b])do table.insert(c,e)end return c end _B(_M,"updateTempNums",6877,"regPushback",3807)
function onpushReceiveData(a,b,c)a:updateItemTb(b[1])end _BT(_M,"pushmethodName",291)function updateItemTb(a,b)a:_ensureBagListenerThrottles()
local c={add={},modfiy={},remove={}}local d={}local e=false for f,h in pairs(toarray(b))do local i=a:getItemByGid(f)
local j=h.item_template_id local k=a:getBagTypeByGid(tonumber(f))local l=d[k]or{}if i==nil then if j~=nil then i=g.itemFactory_TM:creatItem(
h,f)if i~=nil then i.bag_type=a:getBagTypeByGid(f)if a.lastTime<i.time then i.isNew=true a.isNewTb[i.id]=i e=true end a:addItemToMap(
i)a:updateTempNums(i,"add")if c.add[i.tempItemType]==nil then c.add[i.tempItemType]={}end c.add[i.tempItemType][i.templateId]
=(c.add[i.tempItemType][i.templateId]or 0)+i.num l.add=true end end else if h.item_id==nil then a:removeItemFromMap(f)a:updateTempNums(
i,"remove")if a.isNewTb[i.id]~=nil then a.isNewTb[i.id]=nil e=true end if c.remove[i.tempItemType]==nil then c.remove[i.tempItemType]
={}end l.remove=true elseif h.item_id==i.id then i.num=h.item_num a.bagItemNumChange=true if c.modfiy[i.tempItemType]==
nil then c.modfiy[i.tempItemType]={}end if c.modfiy[i.tempItemType][i.templateId]==nil then c.modfiy[i.tempItemType][i.templateId]
=i.num else c.modfiy[i.tempItemType][i.templateId]=c.modfiy[i.tempItemType][i.templateId]+i.num end l.modfiy=true else
local m=g.itemFactory_TM:creatItem(h,f)if m~=nil then m.bag_type=a:getBagTypeByGid(f)l.change=true if a.lastTime<m.time
then m.isNew=true a.isNewTb[m.id]=m e=true end if a.tempNums[i.templateId]then a.tempNums[i.templateId][i.gid]=nil end a:updateTempNums(
m,"add")a:changeItemToMap(m)if a.isNewTb[i.id]~=nil then a.isNewTb[i.id]=nil e=true end if c.modfiy[m.tempItemType]==nil
then c.modfiy[m.tempItemType]={}end if c.modfiy[m.tempItemType][m.templateId]==nil then c.modfiy[m.tempItemType][m.templateId]
=m.num else c.modfiy[m.tempItemType][m.templateId]=c.modfiy[m.tempItemType][m.templateId]+m.num end end end end d[k]=l
end a.lastTime=g.timeManager:getServerTime()a.bagChange=true c.changeBagTypes=d a:_emitCoalescedBagChange(c)a._pendingBagRpTypes
=a._pendingBagRpTypes or{}for n,o in pairs(d)do a._pendingBagRpTypes[n]=o end if e then a._pendingCheckIsNew=true end
local p=a:_bagMonoNow()if not a._lastBagRpClock or p<a._lastBagRpClock or(p-a._lastBagRpClock)>=.25 then a._lastBagRpClock
=p local q=a._pendingBagRpTypes a._pendingBagRpTypes=nil a:checkRedPoint(q)if a._pendingCheckIsNew then a._pendingCheckIsNew
=false a:checkIsNew()end elseif not a._bagRpTimer and g and g.timerManager then a._bagRpTimer=g.timerManager:addTimer(
.25,nil,function()a._bagRpTimer=nil a._lastBagRpClock=a:_bagMonoNow()local b=a._pendingBagRpTypes a._pendingBagRpTypes=
nil if b then a:checkRedPoint(b)end if a._pendingCheckIsNew then a._pendingCheckIsNew=false a:checkIsNew()end end,1)end
end function _sendMenuRpIfChanged(a,b,c,d,e)a._rpCache=a._rpCache or{}local f=tostring(b).."_"..tostring(c).."_"..
tostring(d)local g=e and true or false if a._rpCache[f]==g then return end a._rpCache[f]=g local h={key=c}h[d]=g
sendNotification(b,h)end function checkRedPoint(a,b)local c=BagConsts local d=(b==nil)if d or b[c.BAG_ITEM]or b[c.BAG_ITEM_FRAGMENT]
or b[c.BAG_NORMAL]then a:_sendMenuRpIfChanged(g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,g.menuConst_TM.MAIN_MENU_BAG,
"isShow",a:checkItemFragmentPoint())end if d or b[c.BAG_FRAGMENT]or b[c.BAG_ARM]then a:_sendMenuRpIfChanged(g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,
g.menuConst_TM.MAIN_MENU_ZHUANGBEI,"isShow",a:checkFragmentPoint())end if d or b[c.BAG_TREASURE_FRAGMENT]or b[c.BAG_TREASUREFRAGMENT]
or b[c.BAG_TREASURE]then a:_sendMenuRpIfChanged(g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,g.menuConst_TM.MAIN_MENU_BAOWUBEIBAO,
"isShow",a:checkTreasureFragmentPoint())end if d or b[c.BAG_AWAKE_FRAGMENT]or b[c.BAG_AWAKE]then a:_sendMenuRpIfChanged(
g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,g.menuConst_TM.MAIN_MENU_ZHUANSHUBAOWU,"isShow",a:checkAwakeFragmentPoint())
end if d or b[c.BAG_GOD_FRAGMENT]or b[c.BAG_GOD]then a:_sendMenuRpIfChanged(g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,
g.menuConst_TM.MAIN_MENU_GODARM_BAG,"isShow",a:checkGodFragmentPoint())end if d or b[c.BAG_HERO_LEGEND_FRAGMENT]or b[c.BAG_HERO_LEGEND]
then a:_sendMenuRpIfChanged(g.noteConst_TM.NOTE_BAG_SHOW_RED_POINT,"hero_legend","isShow",a:checkHeroLegendFragmentPoint())
end end _B(_M,"getComposeTreasure",6395)function checkTreasureComposePoint(a)if not g.mainData_TM.openSwitchData:isAlreadyOpen(
g.openSwitchConst_TM.NODE_51)then return false end local b=((g.databaseManager_TM and g.databaseManager_TM.currentConfigReader)
or g.databaseManager_TM.currentConfigReader)local c=(b and b:getComposeLimit())or{}local d={}for e=1,#c do d[c[e]]=true
end local f={}local h=g.itemQualityConst.ITEN_QUALITY_RED for i,j in pairs(a.bagTreasureMap)do local k=j.dbItem local l=
k.quality if k.if_exp==0 and l<h and d[l]and j.progress_level==0 then local m,n=j:getReinforceExp()if m==1 and n==0 then
local o=(f[l]or 0)+1 if o>=5 then return true end f[l]=o end end end return false end _BT(_M,"checkComposeQuality",4221,
"getRefierySlotNum",3605)function checkArmRefineryPoint(a)if not g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_48)
then return false end local b=a:getRefierySlotNum()local c=g.itemQualityConst.ITEN_QUALITY_BLUE local d=((g.databaseManager_TM
and g.databaseManager_TM.currentConfigReader)or g.databaseManager_TM.currentConfigReader)local e=(d and d:getRecycleLevelLimit())
or{}local f=g.mainData_TM.userdata.level local h={}for i=1,#e do local j=e[i]h[j[1]]=j[2]end local k=0 for l,m in pairs(
a.bagArmMap)do local n=m.dbItem.quality if n<=c then local o=h[n]if not o or o<f then k=k+1 if k>=b then return true end
end end end return false end function checkGodRefineryPoint(a)if not g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_94)
then return false end local b=a:getRefierySlotNum()local c=g.itemQualityConst.ITEN_QUALITY_PURPLE local d=0 for e,f in
pairs(a.bagGodMap)do if f.dbItem.quality<=c then d=d+1 if d>=b then return true end end end return false end function
checkPetRefineryPoint(a)if not g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_74)then return false
end local b=a:getRefierySlotNum()local c=g.itemQualityConst.ITEN_QUALITY_ORANGE local d=0 for e,f in pairs(a.bagPetMap)
do if f.dbItem.quality<c then d=d+1 if d>=b then return true end end end return false end function
checkBrochureRefineryPoint(a)if not g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_117)then return
false end local b=a:getRefierySlotNum()local c=g.itemQualityConst.ITEN_QUALITY_ORANGE local d=0 for e,f in pairs(a.bagBrochureMap)
do local h=f.dbItem local i=h.if_exp and h.if_exp>0 if h.quality<c and(not i)then d=d+1 if d>=b then return true end end
end return false end function checkGodAnimalRefineryPoint(a)if not g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_102)
then return false end local b=a:getRefierySlotNum()local c=g.itemQualityConst.ITEN_QUALITY_ORANGE local d=0 for e,f in
pairs(a.bagGodAnimalMap)do if f.dbItem.quality<c then d=d+1 if d>=b then return true end end end return false end _BT(_M,
"checkArmRefineryQuality",6171)function checkAwakeRefineryPoint(a)if not g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_50)
then return false end local b=a:getRefierySlotNum()local c=g.mainData_TM.userdata.level>=50 and g.itemQualityConst.ITEN_QUALITY_PURPLE
or g.itemQualityConst.ITEN_QUALITY_BLUE local d=0 for e,f in pairs(a.bagAwakeMap)do if f.dbItem.quality<=c then d=d+1 if
d>=b then return true end end end return false end _B(_M,"checkFragmentPoint",3576,"checkCounsellorArmFragmentPoint",
3575,"checkSoulListFragmentPoint",2733,"checkSoulJadeFragmentPoint",4857)_BT(_M,"checkHasSoulJade",6124)_B(_M,
"checkSoulStoneFragmentPoint",4858)_BT(_M,"checkHasSoulStone",6125)function checkItemFragmentPoint(a)for b,c in pairs(a.bagItemMap)
do if c.dbItem.composite_number and c.num>=c.dbItem.composite_number then return true end end return false end function
checkBrochureFragmentPoint(a)for b,c in pairs(a.bagBrochureFragmentMap)do if c.num>=c.dbItem.frag_count then return true
end end return false end function checkGemComposePoint(a)local b=g.databaseManager_TM.currentConfigReader:getGemOpenLevel()
if not(g.mainData_TM.userdata.level>=b)then return false end for c,d in pairs(a.bagGemMap)do if d.dbItem.after then
local e=a:getNumByTempId(d.dbItem.id)if e>=3 then return true end end end return false end function
checkYanWuSoulComposePoint(a)local b=g.databaseManager_TM.openSwitchReader:getRowById(g.openSwitchConst_TM.NODE_195).require_lv
if not(g.mainData_TM.userdata.level>=b)then return false end for c,d in pairs(a.bagYanWuSoulMap)do if d.dbItem.after
then local e=a:getNumByTempId(d.dbItem.id)if e>=3 then return true end end end return false end function
checkCounsellorFragmentPoint(a)for b,c in pairs(a.bagCounsellorFragmentMap)do if c.num>=c.dbItem.frag_count then return
require"game.modules.counsellor.bag.BagCounsellorProxy":ins():canCompose(c.dbItem.composit_id)end end return false end
_B(_M,"checkTreasureFragmentPoint",3580,"checkAwakeFragmentPoint",3574,"checkGodFragmentPoint",3577,
"checkYanWuFragmentPoint",3581,"checkPetFragmentPoint",3579,"checkHeroLegendFragmentPoint",3578,
"checkGodAnimalFragmentPoint",6599)function getRedIdAndGoldIdByCompositId(a,b)local c=g.databaseManager.godAnimalInfoReader:getRowById(
b)local d={}table.insert(d,b)table.insert(d,c.after_red)table.insert(d,c.gold_id)if c.gold_id then local e=g.databaseManager.godAnimalInfoReader:getRowById(
c.gold_id)table.insert(d,e.darkGold_id)table.insert(d,e.after_purpleGold)table.insert(d,e.after_colorGold)else table.insert(
d,c.darkGold_id)table.insert(d,c.after_purpleGold)table.insert(d,c.after_colorGold)end local f=g.databaseManager.godAnimalInfoReader:getRowById(
d[#d])table.insert(d,f.after_trayGold)return d end function checkGodAnimalByTempId(a,b)local c=a:getRedIdAndGoldIdByCompositId(
b)for d,e in ipairs(c)do if a:getNumByTempId(e)>0 then return true end end return false end _BT(_M,
"checkGodAnimalFormationByTempId",5518)_B(_M,"checkGodAnimalFragmentCompositById",5431,"checkSoulPoint",3309)function
checkIsNew(a)a:filteIsNew()local b,c,d,e=false,false,false,false for f,h in pairs(a.isNewTb)do local i=h.tempItemType if
i==g.itemConsts.ITEM_TYPE_ARM then c=true elseif i==g.itemConsts.ITEM_TYPE_TREASURE then e=true elseif i==g.itemConsts.ITEM_TYPE_AWAKE
then d=true elseif i==g.itemConsts.ITEM_TYPE_NORMAL or i==g.itemConsts.ITEM_TYPE_DIRECT or i==g.itemConsts.ITEM_TYPE_RANDGIFT
then b=true end end a:_sendMenuRpIfChanged(g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,g.menuConst_TM.MAIN_MENU_BAG,
"isNew",b)a:_sendMenuRpIfChanged(g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,g.menuConst_TM.MAIN_MENU_ZHUANGBEI,"isNew",
c)a:_sendMenuRpIfChanged(g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,g.menuConst_TM.MAIN_MENU_BAOWUBEIBAO,"isNew",e)a:_sendMenuRpIfChanged(
g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,g.menuConst_TM.MAIN_MENU_ZHUANSHUBAOWU,"isNew",d)end function filteIsNew(a)
for b,c in pairs(a.isNewTb)do if c.tempItemType==g.itemConsts.ITEM_TYPE_HEROFRAGMENT or c.tempItemType==g.itemConsts.ITEM_TYPE_FRAGMENT
or c.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT or c.tempItemType==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT or c.tempItemType
==g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT or c.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT or c.tempItemType
==g.itemConsts.ITEM_TYPE_YANWU_FRAGMENT or c.tempItemType==g.itemConsts.ITEM_TYPE_COUNSELLOR_FRAGMENT or c.tempItemType
==g.itemConsts.ITEM_TYPE_COUNSELLOR_ARM_FRAGMENT or c.tempItemType==g.itemConsts.ITEM_TYPE_SOUL_STONE_FRAGMENT or c.tempItemType
==g.itemConsts.ITEM_TYPE_SOUL_JADE_FRAGMENT then c.isNew=false a.isNewTb[b]=nil elseif c.tempItemType==g.itemConsts.ITEM_TYPE_ARM
or c.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE or c.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE or c.tempItemType==g.itemConsts.ITEM_TYPE_SPIRIT
or c.tempItemType==g.itemConsts.ITEM_TYPE_HERO_LEGEND or c.tempItemType==g.itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT or
c.tempItemType==g.itemConsts.ITEM_TYPE_PET or c.tempItemType==g.itemConsts.ITEM_TYPE_GOD or c.tempItemType==g.itemConsts.ITEM_TYPE_GOD_ANIMAL
or c.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE or c.tempItemType==g.itemConsts.ITEM_TYPE_YANWU or c.tempItemType==g.itemConsts.ITEM_TYPE_COUNSELLOR
or c.tempItemType==g.itemConsts.ITEM_TYPE_COUNSELLOR_ARM or c.tempItemType==g.itemConsts.ITEM_TYPE_SOUL_STONE or c.tempItemType
==g.itemConsts.ITEM_TYPE_SOUL_JADE then if c.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_BLUE then c.isNew=false a.isNewTb[
b]=nil end end end end function clearIsNew(a,b)for c,d in pairs(a.isNewTb)do if b==1 then elseif b==2 then if d.tempItemType
==g.itemConsts.ITEM_TYPE_ARM or d.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE then d.isNew=false a.isNewTb[c]=nil end
elseif b==3 then if d.tempItemType==g.itemConsts.ITEM_TYPE_NORMAL or d.tempItemType==g.itemConsts.ITEM_TYPE_DIRECT or d.tempItemType
==g.itemConsts.ITEM_TYPE_RANDGIFT then d.isNew=false a.isNewTb[c]=nil end elseif b==4 then if d.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE
then d.isNew=false a.isNewTb[c]=nil end elseif b==5 then if d.tempItemType==g.itemConsts.ITEM_TYPE_SPIRIT then d.isNew=
false a.isNewTb[c]=nil end elseif b==6 then if d.tempItemType==g.itemConsts.ITEM_TYPE_PET then d.isNew=false a.isNewTb[c]
=nil end elseif b==7 then if d.tempItemType==g.itemConsts.ITEM_TYPE_GOD then d.isNew=false a.isNewTb[c]=nil end elseif b
==8 then if d.tempItemType==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then d.isNew=false a.isNewTb[c]=nil end elseif b==9 then
if d.tempItemType==g.itemConsts.ITEM_TYPE_HERO_LEGEND then d.isNew=false a.isNewTb[c]=nil end elseif b==10 then if d.tempItemType
==g.itemConsts.ITEM_TYPE_BROCHURE then d.isNew=false a.isNewTb[c]=nil end elseif b==11 then if d.tempItemType==g.itemConsts.ITEM_TYPE_YANWU
then d.isNew=false a.isNewTb[c]=nil end elseif b==12 then if d.tempItemType==g.itemConsts.ITEM_TYPE_COUNSELLOR then d.isNew
=false a.isNewTb[c]=nil end elseif b==13 then if d.tempItemType==g.itemConsts.ITEM_TYPE_COUNSELLOR_ARM then d.isNew=
false a.isNewTb[c]=nil end elseif b==14 then if d.tempItemType==g.itemConsts.ITEM_TYPE_SOUL_STONE then d.isNew=false a.isNewTb[
c]=nil end elseif b==15 then if d.tempItemType==g.itemConsts.ITEM_TYPE_SOUL_JADE then d.isNew=false a.isNewTb[c]=nil end
end end a:checkIsNew()end _B(_M,"addItemToMap",4309)function removeItemFromMap(a,b)local c=tonumber(b)local d=a:getBagByGid(
c)d[c]=nil a.bagItemTbRemove=true a._equipTypeCache=nil end _B(_M,"changeItemToMap",4309,"getItemByGid",2877,
"getBagByGid",2041)function getBagTypeByGid(a,b)b=tonumber(b)if not b then return nil end if b>10000 and b<=20000 then
return BagConsts.BAG_TREASURE elseif b>20000 and b<=30000 then return BagConsts.BAG_ARM elseif b>30000 and b<=40000 then
return BagConsts.BAG_ITEM elseif b>40000 and b<=50000 then return BagConsts.BAG_FRAGMENT elseif b>50000 and b<=60000
then return BagConsts.BAG_SOUL_FRAGMENT elseif b>60000 and b<=70000 then return BagConsts.BAG_AWAKE elseif b>70000 and b
<=80000 then return BagConsts.BAG_AWAKE_FRAGMENT elseif b>80000 and b<=90000 then return BagConsts.BAG_TREASURE_FRAGMENT
elseif b>90000 and b<=100000 then return BagConsts.BAG_SPIRIT elseif b>100000 and b<=110000 then return BagConsts.BAG_PET
elseif b>200000 and b<=210000 then return BagConsts.BAG_PET_FRAGMENT elseif b>210000 and b<=220000 then return BagConsts.BAG_GOD
elseif b>220000 and b<=230000 then return BagConsts.BAG_GOD_FRAGMENT elseif b>230000 and b<=240000 then return BagConsts.BAG_HALIDOM_FRAGMENT
elseif b>240000 and b<=250000 then return BagConsts.BAG_GEM elseif b>310000 and b<=320000 then return BagConsts.BAG_GOD_ANIMAL
elseif b>320000 and b<=330000 then return BagConsts.BAG_GOD_ANIMAL_FRAGMENT elseif b>410000 and b<=420000 then return
BagConsts.BAG_HERO_LEGEND elseif b>420000 and b<=430000 then return BagConsts.BAG_HERO_LEGEND_FRAGMENT elseif b>510000
and b<=520000 then return BagConsts.BAG_BROCHURE elseif b>520000 and b<=530000 then return BagConsts.BAG_BROCHURE_FRAGMENT
elseif b>530000 and b<=540000 then return BagConsts.BAG_BINGFU_FRAGMENT elseif b>540000 and b<=550000 then return
BagConsts.BAG_SOUL_SKILL elseif b>550000 and b<=560000 then return BagConsts.BAG_STATUE_FRAGMENT elseif b>560000 and b<=
570000 then return BagConsts.BAG_BINGSHU_FRAGMENT elseif b>570000 and b<=580000 then return BagConsts.BAG_JOB_SKILL_FRAGMENT
elseif b>580000 and b<=590000 then return BagConsts.BAG_YANWU elseif b>590000 and b<=600000 then return BagConsts.BAG_YANWU_FRAGMENT
elseif b>600000 and b<=610000 then return BagConsts.BAG_YANWU_SOUL elseif b>610000 and b<=620000 then return BagConsts.BAG_COUNSELLOR
elseif b>620000 and b<=630000 then return BagConsts.BAG_COUNSELLOR_FRAGMENT elseif b>630000 and b<=640000 then return
BagConsts.BAG_COUNSELLOR_ARM elseif b>640000 and b<=650000 then return BagConsts.BAG_COUNSELLOR_ARM_FRAGMENT elseif b>
650000 and b<=660000 then return BagConsts.BAG_SOUL_STONE elseif b>660000 and b<=670000 then return BagConsts.BAG_SOUL_STONE_FRAGMENT
elseif b>670000 and b<=680000 then return BagConsts.BAG_SOUL_JADE elseif b>680000 and b<=690000 then return BagConsts.BAG_SOUL_JADE_FRAGMENT
elseif b>690000 and b<=700000 then return BagConsts.BAG_WARE_HOUSE elseif b>700000 and b<=710000 then return BagConsts.BAG_PLOY_FRAGMENT
elseif b>730000 and b<=740000 then return BagConsts.BAG_GREAT_SEAL_FRAGMENT else end end function getBagByItemType(a,b)
if b==g.itemConsts.ITEM_TYPE_RANDGIFT or b==g.itemConsts.ITEM_TYPE_DIRECT or b==g.itemConsts.ITEM_TYPE_NORMAL or b==g.itemConsts.ITEM_TYPE_GODARM_GEM
then return a.bagItemMap elseif b==g.itemConsts.ITEM_TYPE_ARM then return a.bagArmMap elseif b==g.itemConsts.ITEM_TYPE_TREASURE
then return a.bagTreasureMap elseif b==g.itemConsts.ITEM_TYPE_FRAGMENT then return a.bagFragmentMap elseif b==g.itemConsts.ITEM_TYPE_HEROFRAGMENT
then return a.bagSoulMap elseif b==g.itemConsts.ITEM_TYPE_AWAKE then return a.bagAwakeMap elseif b==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT
then return a.bagAwakeFragmentMap elseif b==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT then return a.bagTreasureFragmentMap
elseif b==g.itemConsts.ITEM_TYPE_SPIRIT then return a.bagSpiritMap elseif b==g.itemConsts.ITEM_TYPE_PET then return a.bagPetMap
elseif b==g.itemConsts.ITEM_TYPE_PET_FRAGMENT then return a.bagPetFragmentMap elseif b==g.itemConsts.ITEM_TYPE_GOD then
return a.bagGodMap elseif b==g.itemConsts.ITEM_TYPE_GOD_FRAGMENT then return a.bagGodFragmentMap elseif b==g.itemConsts.ITEM_TYPE_GOD_ANIMAL
then return a.bagGodAnimalMap elseif b==g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT then return a.bagGodAnimalFragmentMap
elseif b==g.itemConsts.ITEM_TYPE_HERO_LEGEND then return a.bagHeroLegendMap elseif b==g.itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT
then return a.bagHeroLegendFragmentMap elseif b==g.itemConsts.ITEM_TYPE_BROCHURE then return a.bagBrochureMap elseif b==
g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then return a.bagBrochureFragmentMap elseif b==g.itemConsts.ITEM_TYPE_HALIDOM_FRAGMENT
then return a.bagHalidomFragmentMap elseif b==g.itemConsts.ITEM_TYPE_BINGFU_FRAGMENT then return a.bagBingFuFragmentMap
elseif b==g.itemConsts.ITEM_TYPE_GEM then return a.bagGemMap elseif b==g.itemConsts.ITEM_TYPE_SOUL_SKILL then return a.bagSoulSkillMap
elseif b==g.itemConsts.ITEM_TYPE_STATUE_FRAGMENT then return a.bagStatueFragmentMap elseif b==g.itemConsts.ITEM_TYPE_BINGSHU_FRAGMENT
then return a.bagBingShuFragmentMap elseif b==g.itemConsts.ITEM_TYPE_JOB_SKILL_FRAGMENT then return a.bagJobSkillFragmentMap
elseif b==g.itemConsts.ITEM_TYPE_YANWU then return a.bagYanWuMap elseif b==g.itemConsts.ITEM_TYPE_YANWU_FRAGMENT then
return a.bagYanWuFragmentMap elseif b==g.itemConsts.ITEM_TYPE_YANWU_SOUL then return a.bagYanWuSoulMap elseif b==g.itemConsts.ITEM_TYPE_COUNSELLOR_FRAGMENT
then return a.bagCounsellorFragmentMap elseif b==g.itemConsts.ITEM_TYPE_COUNSELLOR then return a.bagCounsellorMap elseif
b==g.itemConsts.ITEM_TYPE_COUNSELLOR_ARM_FRAGMENT then return a.bagCounsellorArmFragmentMap elseif b==g.itemConsts.ITEM_TYPE_COUNSELLOR_ARM
then return a.bagCounsellorArmMap elseif b==g.itemConsts.ITEM_TYPE_SOUL_STONE_FRAGMENT then return a.bagSoulStoneFragmentMap
elseif b==g.itemConsts.ITEM_TYPE_SOUL_STONE then return a.bagSoulStoneMap elseif b==g.itemConsts.ITEM_TYPE_SOUL_JADE_FRAGMENT
then return a.bagSoulJadeFragmentMap elseif b==g.itemConsts.ITEM_TYPE_SOUL_JADE then return a.bagSoulJadeMap elseif b==g.itemConsts.ITEM_TYPE_SOUL_JADE
then return a.bagSoulJadeMap elseif b==g.itemConsts.ITEM_TYPE_TIME_MACHINE_WARE_HOUSE then return a.bagWareHouseMap
elseif b==g.itemConsts.ITEM_TYPE_PLOY_FRAGMENT then return a.bagPloyFragmentMap elseif b==g.itemConsts.ITEM_TYPE_GREAT_SEAL_FRAGMENT
then return a.bagGreatSealFragmentMap end end function getItemsByType(a,b)if b==nil then return end local c={}local d=a:getBagByItemType(
b)for e,f in pairs(d)do if f.tempItemType==b then table.insert(c,f)end end return c end function getEquipsByType(a,b)if
b==9 then return g.mainData_TM.bagData:getGodArms()elseif b==8 then return g.mainData_TM.bagData:getPets()elseif b==7
then return g.mainData_TM.bagData:getAwakes()elseif b==5 or b==6 then return g.mainData_TM.bagData:getTreasuresByType(b)
else return g.mainData_TM.bagData:getArmsByType(b)end end function getEquipsTemp(a)local b={}for c=1,9 do b[c]={}end for
d,e in pairs(a.bagArmMap)do local f=e.dbItem.type if e.formationPos then else table.insert(b[f],e)end end for g,h in
pairs(a.bagTreasureMap)do local i=h.dbItem.type if h:isExpTreasure()==false then if h.formationPos then else table.insert(
b[i],h)end end end for j,k in pairs(a.bagAwakeMap)do if k.formationPos then else if k.dbItem.if_not_equip~=1 then table.insert(
b[7],k)end end end for l,m in pairs(a.bagPetMap)do if m.formationPos==nil then table.insert(b[8],m)end end for n,o in
pairs(a.bagGodMap)do if o.formationPos==nil then table.insert(b[9],o)end end return b end function getArmsByType(a,b)if
not a._equipTypeCache then a._equipTypeCache={}end local c="arm_"..tostring(b)local d=a._equipTypeCache[c]if not d then
d={}for e,f in pairs(a.bagArmMap)do if f.dbItem.type==b then d[#d+1]=f end end a._equipTypeCache[c]=d end local g={}for
h=1,#d do g[h]=d[h]end return g end function getCounsellorArmsByType(a,b)local c={}for d,e in pairs(a.bagCounsellorArmMap)
do if e.dbItem.type==b then table.insert(c,e)end end return c end function getGodArms(a)return a:mapToTable(a.bagGodMap)
end _B(_M,"getGodAnimals",731,"getBrochures",730)function getPets(a)return a:mapToTable(a.bagPetMap)end function
getAwakes(a)return a:mapToTable(a.bagAwakeMap)end _B(_M,"getHeroLegendItems",732)function getTreasuresByType(a,b)if not
a._equipTypeCache then a._equipTypeCache={}end local c="treasure_"..tostring(b)local d=a._equipTypeCache[c]if not d then
d={}for e,f in pairs(a.bagTreasureMap)do if f.dbItem.type==b and f:isExpTreasure()==false then d[#d+1]=f end end a._equipTypeCache[
c]=d end local g={}for h=1,#d do g[h]=d[h]end return g end function getMultiArms(a,b,c,d)local e={}local f=a:getEquipsTemp()
for g=1,9 do local h=f[g]if d then for i,j in ipairs(h)do j:setToAddUnionNum(d)end end table.sort(h,c)local k=h[1]local
l=b.armingDetail[tostring(g)]if l then l:setToAddUnionNum(d)end if k then if l==nil then table.insert(e,k)elseif c(k,l)
then table.insert(e,k)end end end return e end function getMultiSpirits(a,b,c)local d={}local e=g.mainData_TM.heroFormationData:getHeroInfo(
b)local f=g.mainData_TM.heroFormationData:getSpiritInfo(b)local h=g.mainData_TM.userdata.slot2Spirit local i={}for j,k
in pairs(a.bagSpiritMap)do if k.dbItem.if_exp~=1 then table.insert(i,k)end end table.sort(i,c)local l={}for m=1,g.mainData_TM.userdata.currentConfig.spirit_open_num
do local n=h[m]local o=f:getItem(m)if o then else local p=g.mainData_TM.userdata.hero_spirit_map[m]if g.mainData_TM.userdata.level
>=p then local q for r,s in ipairs(i)do local t=s.type if n[s.affix_type]and f:isHaveType(t)==false and l[t]==nil then q
=r l[t]=true break end end if q then d[m]=table.remove(i,q)end end end end return d end _B(_M,"mapToTable",3524)function
getItemNumByBagType(a,b)local function c(a)if not a then return 0 end local b=0 for c in pairs(a)do b=b+1 end return b
end if b==BagConsts.BAG_ARM then return c(a.bagArmMap)elseif b==BagConsts.BAG_TREASURE then return c(a.bagTreasureMap)
elseif b==BagConsts.BAG_SOUL then return g.mainData_TM.herosData:getNum()elseif b==BagConsts.BAG_AWAKE then return c(a.bagAwakeMap)
elseif b==BagConsts.BAG_SPIRIT then return c(a.bagSpiritMap)elseif b==BagConsts.BAG_PET then return c(a.bagPetMap)elseif
b==BagConsts.BAG_GOD then return c(a.bagGodMap)elseif b==BagConsts.BAG_GOD_ANIMAL then return c(a.bagGodAnimalMap)elseif
b==BagConsts.BAG_GEM then return c(a.bagGemMap)elseif b==BagConsts.BAG_YANWU_SOUL then return c(a.bagYanWuSoulMap)elseif
b==BagConsts.BAG_COUNSELLOR then return c(a.bagCounsellorMap)elseif b==BagConsts.BAG_COUNSELLOR_ARM then return c(a.bagCounsellorArmMap)
elseif b==BagConsts.BAG_SOUL_SKILL then return c(a.bagSoulSkillMap)end return 0 end function getGridMaxNum(a,b)do return
8000 end local c=0 local d local e=g.mainData_TM.userdata.vip if b==BagConsts.BAG_ARM then d=g.databaseManager_TM.bagDBReader:getBagById(
BagConsts.DB_BAG_ARM)c=d.buy_storage*a.bagArmGridOpenTimes+d.base_bag_storage+g.databaseManager.vipReader:getArmStorage(
e)elseif b==BagConsts.BAG_TREASURE then d=g.databaseManager_TM.bagDBReader:getBagById(BagConsts.DB_BAG_TREASURE)c=d.buy_storage
*a.bagTreasureGridOpenTimes+d.base_bag_storage+g.databaseManager.vipReader:getTreasureStorage(e)elseif b==BagConsts.BAG_SOUL
then c=g.mainData_TM.herosData:getMaxNum()elseif b==BagConsts.BAG_AWAKE then d=g.databaseManager_TM.bagDBReader:getBagById(
BagConsts.DB_BAG_AWAKE)c=d.buy_storage*a.bagAwakeGridOpenTimes+d.base_bag_storage+g.databaseManager.vipReader:getAwakeStorage(
e)elseif b==BagConsts.BAG_SPIRIT then d=g.databaseManager_TM.bagDBReader:getBagById(BagConsts.DB_BAG_SPIRIT)c=d.buy_storage
*a.bagSpiritGridOpenTimes+d.base_bag_storage+g.databaseManager.vipReader:getSpiritStorage(e)elseif b==BagConsts.BAG_PET
then d=g.databaseManager_TM.bagDBReader:getBagById(BagConsts.DB_BAG_PET)c=d.buy_storage*a.bagPetGridOpenTimes+d.base_bag_storage
+g.databaseManager.vipReader:getPetStorage(e)elseif b==BagConsts.BAG_GOD then d=g.databaseManager_TM.bagDBReader:getBagById(
BagConsts.DB_BAG_GOD)c=d.buy_storage*a.bagGodGridOpenTimes+d.base_bag_storage+g.databaseManager.vipReader:getGodStorage(
e)elseif b==BagConsts.BAG_GOD_ANIMAL then d=g.databaseManager_TM.bagDBReader:getBagById(BagConsts.DB_BAG_GOD_ANIMAL)c=d.buy_storage
*a.bagGodAnimalGridOpenTimes+d.base_bag_storage+g.databaseManager.vipReader:getGodAnimalStorage(e)elseif b==BagConsts.BAG_GEM
then d=g.databaseManager_TM.bagDBReader:getBagById(BagConsts.DB_BAG_GEM)c=d.buy_storage*a.bagGemGridOpenTimes+d.base_bag_storage
+g.databaseManager.vipReader:getGemStorage(e)elseif b==BagConsts.BAG_YANWU_SOUL then d=g.databaseManager_TM.bagDBReader:getBagById(
BagConsts.DB_BAG_YANWU_SOUL)c=d.buy_storage*a.bagYanWuSoulGridOpenTimes+d.base_bag_storage+g.databaseManager.vipReader:getYanWuSoulStorage(
e)elseif b==BagConsts.BAG_COUNSELLOR then d=g.databaseManager_TM.bagDBReader:getBagById(BagConsts.DB_BAG_COUNSELLOR)c=d.base_bag_storage
elseif b==BagConsts.BAG_COUNSELLOR_ARM then d=g.databaseManager_TM.bagDBReader:getBagById(BagConsts.DB_BAG_COUNSELLOR_ARM)
c=d.buy_storage*a.bagCounsellorArmGridOpenTimes+d.base_bag_storage+g.databaseManager.vipReader:getCounsellorArmStorage(e)
elseif b==BagConsts.BAG_SOUL_SKILL then d=g.databaseManager_TM.bagDBReader:getBagById(BagConsts.DB_SOUL_SKILL)c=d.base_bag_storage
else end return c end function checkBagIsFullByTid(a,b)local c=g.itemFactory_TM:getItemTypeByTid(b)if c==g.itemConsts.ITEM_TYPE_ARM
then return a:bagIsFullByBagType(BagConsts.BAG_ARM)elseif c==g.itemConsts.ITEM_TYPE_TREASURE then return a:bagIsFullByBagType(
BagConsts.BAG_TREASURE)elseif c==g.itemConsts.ITEM_TYPE_AWAKE then return a:bagIsFullByBagType(BagConsts.BAG_AWAKE)
elseif c==g.itemConsts.ITEM_TYPE_SPIRIT then return a:bagIsFullByBagType(BagConsts.BAG_SPIRIT)elseif c==g.itemConsts.ITEM_TYPE_PET
then return a:bagIsFullByBagType(BagConsts.BAG_PET)elseif c==g.itemConsts.ITEM_TYPE_GOD then return a:bagIsFullByBagType(
BagConsts.BAG_GOD)elseif c==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then return a:bagIsFullByBagType(BagConsts.BAG_GOD_ANIMAL)
elseif c==g.itemConsts.ITEM_TYPE_GEM then return a:bagIsFullByBagType(BagConsts.BAG_GEM)elseif c==g.itemConsts.ITEM_TYPE_YANWU_SOUL
then return a:bagIsFullByBagType(BagConsts.BAG_YANWU_SOUL)elseif c==g.itemConsts.ITEM_TYPE_COUNSELLOR then return a:bagIsFullByBagType(
BagConsts.BAG_COUNSELLOR)elseif c==g.itemConsts.ITEM_TYPE_COUNSELLOR_ARM then return a:bagIsFullByBagType(BagConsts.BAG_COUNSELLOR_ARM)
elseif c==g.itemConsts.ITEM_TYPE_SOUL_SKILL then return a:bagIsFullByBagType(BagConsts.BAG_SOUL_SKILL)else return false
end end _BT(_M,"checkBagIsFull",7767)_B(_M,"bagIsFullAndLessNumByBagID",4798,"bagIsFullByBagTb",3233)function
bagIsFullByBagID(a,b)local c=BagConsts.BAG[b]local d=a:getGridMaxNum(c)<=a:getItemNumByBagType(c)if d then g.alertSuspend:showAlert(
BagConsts.BAGNAMEMAP[c]..lang"translate_4326"..BagConsts.BAGNAMEMAP[c]..lang"translate_4327")return true else return
false end end function bagIsFullByBagType(a,b)if b==BagConsts.BAG_GOD then if g.mainData_TM.userdata.godArm_close then
return end end local c=a:getGridMaxNum(b)<=a:getItemNumByBagType(b)if c and b==BagConsts.BAG_SOUL_SKILL then g.alertSuspend:showAlert(
lang"translate_3756")return true end if c then g.alertSuspend:showAlert(BagConsts.BAGNAMEMAP[b]..lang"translate_4326"..
BagConsts.BAGNAMEMAP[b]..lang"translate_4327")return true else return false end end _B(_M,"bagIsFullByBagReward",6314,
"getNormalItemByType",5242)function changeFragmentByTid(a,b,c)if not(g.itemFactory_TM:getItemTypeByTid(b)==g.itemFactory_TM:getItemTypeByTid(
c))then return end local d=a:getItemByTempId(b)local e=a:getItemByTempId(c)for f,h in ipairs(d)do a.tempNums[h.templateId][
h.gid]=nil h:resetDataByTid(c)if a.tempNums[h.templateId]==nil then a.tempNums[h.templateId]={}end a.tempNums[h.templateId][
h.gid]=h end for i,j in ipairs(e)do a.tempNums[j.templateId][j.gid]=nil j:resetDataByTid(b)if a.tempNums[j.templateId]==
nil then a.tempNums[j.templateId]={}end a.tempNums[j.templateId][j.gid]=j end end function changeAwakeByTid(a,b,c)if not(
g.itemFactory_TM:getItemTypeByTid(b)==g.itemFactory_TM:getItemTypeByTid(c))then return end local d=a:getItemByTempId(b)
local e=a:getItemByTempId(c)for f,h in ipairs(d)do a.tempNums[h.templateId][h.gid]=nil h:changeTid(c)if a.tempNums[h.templateId]
==nil then a.tempNums[h.templateId]={}end a.tempNums[h.templateId][h.gid]=h end for i,j in ipairs(e)do a.tempNums[j.templateId][
j.gid]=nil j:changeTid(b)if a.tempNums[j.templateId]==nil then a.tempNums[j.templateId]={}end a.tempNums[j.templateId][j.gid]
=j end end _B(_M,"rebornTempNumChange",5830)function getSpiritItemById(a,b)if b==nil then return end b=tonumber(b)local
c=a.bagSpiritMap for d,e in pairs(c)do if e.id==b then return e end end return nil end function getYanWuItemById(a,b)if
b==nil then return end b=tonumber(b)local c=a.bagYanWuMap for d,e in pairs(c)do if e.id==b then return e end end return
nil end _B(_M,"getItemTbByTidAndNum",6589,"getHeroLegendTemplateIdMap",4554,"getGodAnimalNumByTempId",5430)_BT(_M,
"getGodAnimaNumByTidToShop",7312)pcall(function()local function a(a,b,c)local d,e=pcall(require,a)if d and type(e)==
"table"and type(e[b])=="function"and not e["_throttled_"..b]then e["_throttled_"..b]=true local f=e[b]local h="_tmr_"..b
local i="_clk_"..b local j="_arg_"..b local p="_pnd_"..b e[b]=function(a,b,...)if b~=nil then a[j]=b end local d=os.clock()if not a[i]or(d-
a[i])>=c then if a[h]and g and g.timerManager then g.timerManager:removeTimer(a[h])a[h]=nil end a[p]=nil a[i]=d local e=a[j]a[j]=nil return f(a,e or b,...)else a[p]=true if not a[h]and g.timerManager then a[h]=g.timerManager:addTimer(
c,nil,function()a[h]=nil if not a[p]then return end a[p]=nil a[i]=os.clock()local b=a[j]a[j]=nil f(a,b)end,1)end end end end end a(
"game.game_TM.gamedata_TM.AstrolabeData","checkRedPoint",.25)a("game.game_TM.gamedata_TM.TreasureBoxData","checkRPFun",
.25)a("game.game_TM.gamedata_TM.HeroFormationData","_bagChangeHandler",.2)end)function _bagMonoNow(a)if CCDirector and
CCDirector.getCurrentTime then local b=CCDirector:getCurrentTime()if type(b)=="number"then return b end end return os.clock()
end function _ensureBagListenerThrottles(a)if a._bagListenerThrottlesInstalled then return end if not g or not g.timerManager
then return end a._bagListenerThrottlesInstalled=true pcall(function()local function a()if CCDirector and CCDirector.getCurrentTime
then local a=CCDirector:getCurrentTime()if type(a)=="number"then return a end end return os.clock()end local function b(
b,c,d)local e,f=pcall(require,b)if e and type(f)=="table"and type(f[c])=="function"and not f["_throttled_"..c]then f[
"_throttled_"..c]=true local h=f[c]local i="_tmr_"..c local j="_clk_"..c local k="_arg_"..c local p="_pnd_"..c f[c]=function(b,c,...)if c~=
nil then b[k]=c end local e=a()local f=b[j]if not f or e<f or(e-f)>=d then if b[i]and g and g.timerManager then g.timerManager:removeTimer(b[i])b[i]=nil end b[p]=nil b[j]=e local l=b[k]b[k]=nil return h(b,l or c,
...)else b[p]=true if not b[i]and g and g.timerManager then b[i]=g.timerManager:addTimer(d,nil,function()b[i]=nil if not b[p]then return end b[p]=nil b[j]=a()local c=b[
k]b[k]=nil h(b,c)end,1)end end end end end local c={{"game.game_TM.gamedata_TM.AstrolabeData","checkRedPoint",.25},{
"game.game_TM.gamedata_TM.TreasureBoxData","checkRPFun",.25},{"game.game_TM.gamedata_TM.HeroFormationData",
"_bagChangeHandler",.2}}for d=1,#c do local e=c[d]b(e[1],e[2],e[3])end end)end function _mergePendingBagSendData(a,b)if
type(b)~="table"then return end if not a._coalescedBagSendData then a._coalescedBagSendData={add={},modfiy={},remove={},
changeBagTypes={}}end local c=a._coalescedBagSendData if type(b.add)=="table"then c.add=c.add or{}for d,e in pairs(b.add)
do c.add[d]=c.add[d]or{}if type(e)=="table"then for f,g in pairs(e)do c.add[d][f]=(tonumber(c.add[d][f])or 0)+(tonumber(
g)or 0)end end end end if type(b.modfiy)=="table"then c.modfiy=c.modfiy or{}for h,i in pairs(b.modfiy)do c.modfiy[h]=c.modfiy[
h]or{}if type(i)=="table"then for j,k in pairs(i)do c.modfiy[h][j]=k end end end end if type(b.remove)=="table"then c.remove
=c.remove or{}for l,m in pairs(b.remove)do c.remove[l]=m end end if type(b.changeBagTypes)=="table"then c.changeBagTypes
=c.changeBagTypes or{}for n,o in pairs(b.changeBagTypes)do c.changeBagTypes[n]=c.changeBagTypes[n]or{}if type(o)==
"table"then for p,q in pairs(o)do c.changeBagTypes[n][p]=q end end end end end function flushCoalescedBagChange(a)if a._bagChangeNoteTimer
and g and g.timerManager then pcall(function()g.timerManager:removeTimer(a._bagChangeNoteTimer)end)end a._bagChangeNoteTimer
=nil local b=a._coalescedBagSendData a._coalescedBagSendData=nil if b then a._lastBagChangeNoteClock=os.clock()
sendNotification(g.noteConst_TM.BAG_DATA_CHANGE,{send_data=b})a.bagChange=true end end function _emitCoalescedBagChange(
a,b)a:_mergePendingBagSendData(b)local c=os.clock()if not a._lastBagChangeNoteClock or(c-a._lastBagChangeNoteClock)>=.12
or not(g and g.timerManager)then a._lastBagChangeNoteClock=c local d=a._coalescedBagSendData or b a._coalescedBagSendData
=nil sendNotification(g.noteConst_TM.BAG_DATA_CHANGE,{send_data=d})a.bagChange=true elseif not a._bagChangeNoteTimer
then a._bagChangeNoteTimer=g.timerManager:addTimer(.12,nil,function()a._bagChangeNoteTimer=nil a._lastBagChangeNoteClock
=os.clock()local b=a._coalescedBagSendData a._coalescedBagSendData=nil if b then sendNotification(g.noteConst_TM.BAG_DATA_CHANGE,{
send_data=b})a.bagChange=true end end,1)end end do local function b(a)a.bagItemMap=a.bagItemMap or{}a.bagArmMap=a.bagArmMap
or{}a.bagTreasureMap=a.bagTreasureMap or{}a.bagFragmentMap=a.bagFragmentMap or{}a.bagAwakeMap=a.bagAwakeMap or{}a.bagAwakeFragmentMap
=a.bagAwakeFragmentMap or{}a.bagPetMap=a.bagPetMap or{}a.bagPetFragmentMap=a.bagPetFragmentMap or{}a.bagSpiritMap=a.bagSpiritMap
or{}a.bagTreasureFragmentMap=a.bagTreasureFragmentMap or{}a.bagGodMap=a.bagGodMap or{}a.bagGodFragmentMap=a.bagGodFragmentMap
or{}a.bagYanWuMap=a.bagYanWuMap or{}a.bagYanWuFragmentMap=a.bagYanWuFragmentMap or{}a.bagYanWuSoulMap=a.bagYanWuSoulMap
or{}a.bagGodAnimalMap=a.bagGodAnimalMap or{}a.bagGodAnimalFragmentMap=a.bagGodAnimalFragmentMap or{}a.bagHeroLegendMap=a.bagHeroLegendMap
or{}a.bagHeroLegendFragmentMap=a.bagHeroLegendFragmentMap or{}a.bagBrochureMap=a.bagBrochureMap or{}a.bagSoulJadeMap=a.bagSoulJadeMap
or{}a.bagSoulStoneMap=a.bagSoulStoneMap or{}a.bagItemsData=a.bagItemsData or{}end local a=ctor function ctor(c,...)if a
then a(c,...)end b(c)end local c=checkRedPoint if type(c)=="function"then function checkRedPoint(a,...)b(a)local d,e=
pcall(c,a,...)return(d and e and true)or false end end end do local function f(a)a.daily_use=a.daily_use or{}a.bagItemGridStart
=tonumber(a.bagItemGridStart)or 1 a.bagItemMaxNum=tonumber(a.bagItemMaxNum)or 200 a.bagArmGridStart=tonumber(a.bagArmGridStart)
or 10001 a.bagArmMaxNum=tonumber(a.bagArmMaxNum)or 200 a.bagTreasureGridStart=tonumber(a.bagTreasureGridStart)or 20001 a.bagTreasureMaxNum
=tonumber(a.bagTreasureMaxNum)or 200 a.bagFragmentGridStart=tonumber(a.bagFragmentGridStart)or 30001 a.bagFragmentMaxNum
=tonumber(a.bagFragmentMaxNum)or 10000 a.bagSoulGridStart=tonumber(a.bagSoulGridStart)or 40001 a.bagSoulMaxNum=tonumber(
a.bagSoulMaxNum)or 10000 a.bagAwakeGridStart=tonumber(a.bagAwakeGridStart)or 50001 a.bagAwakeMaxNum=tonumber(a.bagAwakeMaxNum)
or 200 a.bagAwakeFragmentGridStart=tonumber(a.bagAwakeFragmentGridStart)or 60001 a.bagAwakeFragmentMaxNum=tonumber(a.bagAwakeFragmentMaxNum)
or 10000 a.bagTreasureFragmentGridStart=tonumber(a.bagTreasureFragmentGridStart)or 70001 a.bagTreasureFragmentMaxNum=
tonumber(a.bagTreasureFragmentMaxNum)or 10000 a.bagSpiritGridStart=tonumber(a.bagSpiritGridStart)or 80001 a.bagSpiritMaxNum
=tonumber(a.bagSpiritMaxNum)or 200 a.bagArmGridOpenTimes=tonumber(a.bagArmGridOpenTimes)or 0 a.bagTreasureGridOpenTimes=
tonumber(a.bagTreasureGridOpenTimes)or 0 a.bagAwakeGridOpenTimes=tonumber(a.bagAwakeGridOpenTimes)or 0 a.bagSpiritGridOpenTimes
=tonumber(a.bagSpiritGridOpenTimes)or 0 a.bagPetGridOpenTimes=tonumber(a.bagPetGridOpenTimes)or 0 a.bagGodGridOpenTimes=
tonumber(a.bagGodGridOpenTimes)or 0 a.bagGodAnimalGridOpenTimes=tonumber(a.bagGodAnimalGridOpenTimes)or 0 a.bagYanWuGridOpenTimes
=tonumber(a.bagYanWuGridOpenTimes)or 0 a.bagYanWuSoulGridOpenTimes=tonumber(a.bagYanWuSoulGridOpenTimes)or 0 a.bagGemGridOpenTimes
=tonumber(a.bagGemGridOpenTimes)or 0 a.bagCounsellorArmGridOpenTimes=tonumber(a.bagCounsellorArmGridOpenTimes)or 0 a.bagTopAnimalGridOpenTimes
=tonumber(a.bagTopAnimalGridOpenTimes)or 0 a.tempNums=a.tempNums or{}a.isNewTb=a.isNewTb or{}end local j=ctor function
ctor(a,...)if j then j(a,...)end f(a)end local k=parseData function parseData(a,b)b=type(b)=="table"and b or{}b.daily_use
=type(b.daily_use)=="table"and b.daily_use or{}b.gridStart=type(b.gridStart)=="table"and b.gridStart or{}b.gridMaxNum=
type(b.gridMaxNum)=="table"and b.gridMaxNum or{}b.gridOpenTimes=type(b.gridOpenTimes)=="table"and b.gridOpenTimes or{}
local c=k(a,b)f(a)return c end local q=getGridMaxNum function getGridMaxNum(a,b)f(a)if string.find(_NAME or"","game_TM",
1,true)then return 8000 end if b==BagConsts.BAG_SOUL then local c=g and g.mainData_TM and g.mainData_TM.herosData return
tonumber(c and c.getMaxNum and c:getMaxNum())or 200 end local d=g and g.databaseManager_TM local e=d and d.bagDBReader
local h=d and d.vipReader local i=tonumber(g and g.mainData_TM and g.mainData_TM.userdata and g.mainData_TM.userdata.vip)or 0
local j={[BagConsts.BAG_ARM]={BagConsts.DB_BAG_ARM,a.bagArmGridOpenTimes,"getArmStorage"},[BagConsts.BAG_TREASURE]={
BagConsts.DB_BAG_TREASURE,a.bagTreasureGridOpenTimes,"getTreasureStorage"},[BagConsts.BAG_AWAKE]={BagConsts.DB_BAG_AWAKE,
a.bagAwakeGridOpenTimes,"getAwakeStorage"},[BagConsts.BAG_SPIRIT]={BagConsts.DB_BAG_SPIRIT,a.bagSpiritGridOpenTimes,
"getSpiritStorage"},[BagConsts.BAG_PET]={BagConsts.DB_BAG_PET,a.bagPetGridOpenTimes,"getPetStorage"},[BagConsts.BAG_GOD]
={BagConsts.DB_BAG_GOD,a.bagGodGridOpenTimes,"getGodStorage"},[BagConsts.BAG_GOD_ANIMAL]={BagConsts.DB_BAG_GOD_ANIMAL,a.bagGodAnimalGridOpenTimes,
"getGodAnimalStorage"},[BagConsts.BAG_GEM]={BagConsts.DB_BAG_GEM,a.bagGemGridOpenTimes,"getGemStorage"},[BagConsts.BAG_YANWU_SOUL]
={BagConsts.DB_BAG_YANWU_SOUL,a.bagYanWuSoulGridOpenTimes,"getYanWuSoulStorage"},[BagConsts.BAG_COUNSELLOR]={BagConsts.DB_BAG_COUNSELLOR,
0,nil},[BagConsts.BAG_COUNSELLOR_ARM]={BagConsts.DB_BAG_COUNSELLOR_ARM,a.bagCounsellorArmGridOpenTimes,
"getCounsellorArmStorage"},[BagConsts.BAG_SOUL_SKILL]={BagConsts.DB_SOUL_SKILL,0,nil},[BagConsts.BAG_TOP_ANIMAL]={
BagConsts.DB_BAG_TOP_ANIMAL,a.bagTopAnimalGridOpenTimes,"getTopAnimalStorage"}}local k=b and j[b]if k and e and e.getBagById
then local l=e:getBagById(k[1])local m=tonumber(l and l.buy_storage)or 5 local n=tonumber(l and l.base_bag_storage)or
200 local o=(k[3]and h and h[k[3]]and tonumber(h[k[3]](h,i)))or 0 return m*(tonumber(k[2])or 0)+n+o end return 200 end
end end end,true)_R("game/game_TM/gamedata_TM/CleanBattleBossData",function(...)module(...,seeall(
"game.gamedata.CleanBattleBossData"),_PS)_isTM=true LegionCrossServerConst=require(
"game.game_TM.consts_TM.LegionCrossServerConst")function parseData(a,b)a:initDataDBReader()a:initConfigDBReader()if not
a:isFunctionOpen()then return end if b==nil then return elseif type(b)=="string"and b=="close"then return end a._data=b
a.match_cross_guild=b.match_cross_guild or{}a:initCleanBattleBaseData()for c,d in pairs(b.buff)do a._buffInfo[c]=d end
for e,f in pairs(b.cross_guild.buff)do a._buffInfo[e]=f end a:dataTip("buff加成",a._buffInfo)a._lastRefreshRobListTime=b.lastRefreshRobListTime
a._lastRefreshRevengeListTime=b.lastRefreshRevengeListTime a._myScore=tonumber(b.integral)a._myRank=b.self_rank a._myRankInLegion
=b.self_rank_in_guild a._myLegionScore=tonumber(b.cross_guild.integral)a._enemyLegionScore=tonumber(b.match_cross_guild.integral)
or 0 a._myLegionRank=0 a:dataTip("积分",{a._myScore,a._myLegionScore,a._enemyLegionScore})for h,i in pairs(a._bossChallengeNumInfo)
do a._bossChallengeNumInfo[h]=b.boss_num[h]or 0 end a._bossChallengeNumInfo.buy=b.boss_num.vip_buy or 0 for j,k in pairs(
a._robNumInfo)do a._robNumInfo[j]=b.plunder_num[j]or 0 end a._robNumInfo.buy=b.plunder_num.vip_buy or 0 for l,m in pairs(
a._revengeNumInfo)do a._revengeNumInfo[l]=b.revenge_num[l]or 0 end a._revengeNumInfo.buy=b.revenge_num.vip_buy or 0 a:dataTip(
"次数信息",{["挑战"]=a._bossChallengeNumInfo,["掠夺"]=a._robNumInfo,["复仇"]=a._revengeNumInfo})a:removeNoter()a:addNoter()if not
a._hasRegFixedTimeRefresh then a:push2FixedTimeRefreshData()a._hasRegFixedTimeRefresh=true end if not a._timerId then
local n=a:getNextRefreshInterval()if n>0 then a._timerId=g.timerManager:addTimer(1,a._onTimerHandler,a._onTimerComplete,
n,a,a)end end a:refreshRedpoint()end function exitTmCleanBttleBoss(a)if g.moduleManager.getCurrentSceneName()==g.sceneNameConst_TM.formationScene
or g.moduleManager.getCurrentSceneName()==g.sceneNameConst_TM.formationSceneOther then g.moduleManager.backScene()g.moduleManager.forceCloseAllPanel()
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_4380"),lang("friend_18"),nil)elseif g.moduleManager.getCurrentSceneName()
==g.sceneNameConst_TM.legionCrossServerScene then g.moduleManager.forceCloseAllPanel()g.moduleManager.open(g.sceneNameConst_TM.legionCrossServerScene)
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_4380"),lang("friend_18"),nil)else g.moduleManager.forceCloseAllPanelByName(
g.sceneNameConst_TM.legionCrossServerScene)g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_4380"),lang(
"friend_18"),nil)end end function initCleanBattleBaseData(a)a._info={}a._info.guildServerId=g.mainData_TM.legionCrossServerData._info_data.leader_serverid
a._info.guildName=g.mainData_TM.legionCrossServerData._guild_name a._info.guildIcon=g.mainData_TM.legionCrossServerData._guild_icon
a._info.crossGuildId=g.mainData_TM.legionCrossServerData._guild_id a._legionName[1]=string.format("s%d.%s",a._info.guildServerId
%10000,a._info.guildName)a._legionIconId[1]=a._info.guildIcon a._legionId[1]=a._info.crossGuildId a._legionServerId[1]=a._info.guildServerId
a._isMatch=a:isMatch()if a._isMatch then a._info.matchServerId=a._data.matchServerId or 0 a._info.matchName=a.match_cross_guild.name
a._info.matchGuildId=a.match_cross_guild.id a._info.matchIcon=a.match_cross_guild.icon a._legionName[2]=string.format(
"s%d.%s",a._info.matchServerId%10000,a._info.matchName)a._legionId[2]=a._info.matchGuildId a._legionServerId[2]=a._info.matchServerId
a._legionIconId[2]=a._info.matchIcon end a:dataTip("boss功能用到的基本信息",{a._isMatch,a._legionId,a._legionServerId,a._legionName,
a._legionIconId})end function getOpenSwitchEnums(a)return{g.openSwitchConst_TM.NODE_1007}end function isMatch(a)return a.match_cross_guild
and a.match_cross_guild.id and(tonumber(a.match_cross_guild.id)>0)end function getGameStartTimeAndNextTime(a)local b=g.mainData.timeMachineData:getTmStartTime()
local c=g.mainData.timeMachineData:getTmEndTime()local d=g.databaseManager_TM.clanBattleBossChallengeReader:getRowById(1)
local e=d["first_startTime"]local f=d["end_time"]local h=e[2]h=string.format("%06d",h)local i=tonumber(string.sub(h,1,2))
local j=tonumber(string.sub(h,3,4))local k=tonumber(string.sub(h,5,6))local l=e[1]*60*60*24 local m=b+l local n=g.timeUtil:getDateByTime(
m)local o=g.timeUtil:getTimeByDate({year=n.year,month=n.month,day=n.day,hour=i,min=j,sec=k})local p=f[2]p=string.format(
"%06d",p)local q=tonumber(string.sub(p,1,2))local r=tonumber(string.sub(p,3,4))local s=tonumber(string.sub(p,5,6))local
t=f[1]*60*60*24 local u=b+t local v=g.timeUtil:getDateByTime(u)local w=g.timeUtil:getTimeByDate({year=v.year,month=v.month,
day=v.day,hour=q,min=r,sec=s})return o,w end function getSettlementTime(a)local b=g.databaseManager_TM.clanBattleBossChallengeReader:getRowById(
1)local c=b["balance_time"]c=string.format("%06d",c)local d=tonumber(string.sub(c,1,2))local e=tonumber(string.sub(c,3,4))
local f=tonumber(string.sub(c,5,6))local h=g.timeUtil:getDateByTime(g.timeManager:getServerTime())local i=g.timeUtil:getTimeByDate({
year=h.year,month=h.month,day=h.day,hour=d,min=e,sec=f})return i end function isSettlement(a)local b=a:getSettlementTime()
if g.timeManager:getServerTime()>=b then return true end return false end function calculateOpenDays(a)local b=g.databaseManager_TM.clanBattleBossChallengeReader:getRowById(
1)local c=b["first_startTime"]local d=c[2]d=string.format("%06d",d)local e=tonumber(string.sub(d,1,2))local f=tonumber(
string.sub(d,3,4))local h=tonumber(string.sub(d,5,6))local i=g.mainData.timeMachineData:getTmStartTimeForHMS(e,f,h)local
j=g.timeManager:getServerTime()local k=(g.timeManager:getServerTime()-i)/(24*60*60)return k end function getCurBossIndex(
a)local b=a:calculateOpenDays()local c=g.databaseManager_TM.clanBattleBossChallengeReader:getRowById(1)local d=c[
"start_time"]local e,f=0,0 local h=false for i=#d,1,-1 do if b>=d[i]then e=i f=d[i]break end end if e==#d then h=true
end return e,f,h end function getRefreshRpInterval(a)local b=a:getSettlementTime()if g.timeManager:getServerTime()>=b
then return 0 else return b-g.timeManager:getServerTime()end end function getNextRefreshInterval(a)local b,c,d=a:getCurBossIndex()
if d then return 0 end local e=g.databaseManager_TM.clanBattleBossChallengeReader:getRowById(1)local f=e["start_time"]
local h=f[b+1]local i=e["first_startTime"]local j=i[2]j=string.format("%06d",j)local k=tonumber(string.sub(j,1,2))local
l=tonumber(string.sub(j,3,4))local m=tonumber(string.sub(j,5,6))local n=g.mainData.timeMachineData:getTmStartTimeForHMS(
k,l,m)local o=n+24*60*60*h-g.timeManager:getServerTime()return o end function isOpen(a,b)if g.SDKUtil.getAppleReviewState()
then return false end local c,d=a:getGameStartTimeAndNextTime()if g.timeManager:getServerTime()<c then if b then g.alertSuspend:showAlert(
lang("translate_4415"),nil,1)end return false end if g.timeManager:getServerTime()>=d then if b then g.alertSuspend:showAlert(
lang("translate_4416"),nil,1)end return false end if not g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_1007,
b)then return false end if not g.mainData_TM.legionCrossServerData:getGuildID()then if b then g.alertSuspend:showAlert(
lang("translate_4412"),nil,1)end return false end return true end _B(_M,"isFunctionOpen",267)function getBossInfo(a)
local b=a:getCurBossIndex()if not b then Logger.showFatal("已经开启了，不应该没有boss的index")return end return a._challengeDbReader:getRowById(
1).boss_htid[b]end function getRemainBuyNumByType(a,b)local c=g.databaseManager_TM.clanBattleBossChallengeReader:getRowById(
b)local d=a:getNumInfoByType(b)local e=#c.purchase_price local f=d.buy+d.free-d.used a:dataTip("目标类型次数剩余购买次数 "..b,{e,d.buy})
return e-d.buy,e,d.buy,f end function buyNum(a,b,c)local d,e,f,h=a:getRemainBuyNumByType(b)if d<=0 then return end if c
then local i=a._challengeDbReader:getRowById(b).purchase_price local j=0 if i[f+1]then j=i[f+1][2]end Logger.showTrace(
"扣除元宝："..j)g.spendManager_TM:spendByInfo(g.priceTypeConst.COPPER,j)end local k=a:getNumInfoByType(b)local l=k.all-k.used
local m if c then k.buy=k.buy+1 k.all=k.all+1 m=k.all-k.used end a:dataTip("购买次数 "..b,{l,m})a:refreshRedpoint()end
function updateChallengeData(a,b)local c=a._myScore local d=a._bossChallengeNumInfo.used a._myScore=a._myScore+b local e
=a:isJoinAfterSecond(g.mainData_TM.legionCrossServerData:getGuildJoinTime())if g.timeManager:getServerTime()>=e and a._isMatch
then a._myLegionScore=a._myLegionScore+b end a._bossChallengeNumInfo.used=a._bossChallengeNumInfo.used+1 a:dataTip(lang(
"translate_4124"),{score={c,a._myScore},challengeTimes={d,a._bossChallengeNumInfo.used}})local f=a:getBossReward()a:dataTip(
"boss挑战奖励",f)g.rewardManager_TM:addRewardsByFixTb(f,false)a:refreshRedpoint()end function updatePVPData(a,b,c,d,e,f)if b
==(ROB+1)then a._robNumInfo.used=a._robNumInfo.used+1 elseif b==(REVENGE+1)then a._revengeNumInfo.used=a._revengeNumInfo.used
+1 end if d<=0 then return end local h=a._myScore a._myScore=h+d local i=a:isJoinAfterSecond(g.mainData_TM.legionCrossServerData:getGuildJoinTime())
if g.timeManager:getServerTime()>=i then a._myLegionScore=a._myLegionScore+d end local j local k local l if b==(ROB+1)
then l=a._robListData[c]a._robListData[c].is_attacked=1 j=a._robListData[c].server_id k=a._robListData[c].pid for m,n in
ipairs(a._robListData)do if n.server_id==j and n.pid==k then local o=a:isJoinAfterSecond(n.join_time)if g.timeManager:getServerTime()
>=o then n.personal_integral=(e or n.personal_integral)-f end end end elseif b==(REVENGE+1)then l=a._revengeListData[c]a._revengeListData[
c].is_attacked=1 j=a._revengeListData[c].server_id k=a._revengeListData[c].pid for p,q in ipairs(a._revengeListData)do
if q.server_id==j and q.pid==k then q.personal_integral=(e or q.personal_integral)-f end end end a:dataTip("PVP修改前端数据 "
..tostring(b),{c,[lang("translate_4125")]={h,d,a._myScore},l})end function refreshRedpoint(a)if not a:isFunctionOpen()
then return end local b=a:getRedPoint()sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_BUILD_RED,{key=
LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_BOSS_ID,isShow=b})end function getRedPoint(a)if not a:isFunctionOpen()
then return false end if a:isSettlement()then return false end local b,c,d,e=a:getRemainBuyNumByType(1)return e>0 end
function _onTimerComplete(a)g.timerManager:removeTimer(a._timerId)a._timerId=nil local b=function()end a:resetState()a:initdata(
b)a:exitTmCleanBttleBoss()end function isJoinAfterSecond(a,b)local c=g.timeUtil:getDateByTime(b)local d=g.timeUtil:getTimeByDate({
year=c.year,month=c.month,day=c.day,hour=0,min=0,sec=0})local e=d+24*60*60 return e end end)_R(
"game/game_TM/gamedata_TM/CollectionData",function()return function(...)module(...,_SC"BindableData",_PS)function
toString(a)return"CollectionData_TM"end function ctor(a)a.info={}a.collection_attr_map={}a._cachedAttrMapByIndex=nil a.info_changed
=false a.box_diff=4 a.level_error=false end _BT(_M,"methodName",294)_B(_M,"collectionIsOpen",871)function parseData(a,b)
a.level_error=false if b=="level error"then a.level_error=true return end a:push2FixedTimeRefreshData()if not a:collectionIsOpen()
then return end a.info_changed=false a.info=b a._cachedAttrMapByIndex=nil a.info.flag_for_client=true if a.info.scoreRewardStatus
then local c={}for d,e in pairs(a.info.scoreRewardStatus)do c[d]=clone(e,true)end a.info.scoreRewardStatus=c end g.mainData_TM.heroDressData:bindSetter(
"heroDressNew",a.mainRpFun,a)g.mainData_TM.userdata:bindSetter("dress_new_fashionBook",a._dressChange,a)a:mainRpFun()end
function _dressChange(a)if g.mainData_TM.userdata.dress_new_fashionBook then a:mainRpFun()end end function mainRpFun(a)
sendNotification(g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst_TM.MAIN_MENU_COLLECTION,isShow=a:checkCollectionAllRP()})
end function fixedTimeRefreshData(a)if not a:collectionIsOpen()then return end local b=a:getInfo()b.todayLikeNum=0 a:setInfo(
b)a.info_changed=false end _B(_M,"getInfoChanged",87)function getInfo(a)return a.info end function setInfo(a,b)a.info=b
a._cachedAttrMapByIndex=nil sendNotification(g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst_TM.MAIN_MENU_COLLECTION,
isShow=a:checkCollectionAllRP()})end _BT(_M,"getCollectionConfigStaticData",6002,"getCollectionFashionStaticData",6003)
_B(_M,"getCollectionGodAnimalStaticData",6004,"getCollectionGodArmStaticData",6005)_BT(_M,
"getCollectionFashionExStaticData",6006)_B(_M,"getCollectionHalidomStaticData",6007,"getCollectioPierreStaticData",6008)
_BT(_M,"getCollectioPloyStaticData",6009)function invalidateCollectionAttrCache(a)a._cachedAttrMapByIndex=nil end
function getCollectionAttrMap(a,b)b=b or 0 if a._cachedAttrMapByIndex and a._cachedAttrMapByIndex[b]then a.collection_attr_map
=a._cachedAttrMapByIndex[b]return a.collection_attr_map end a.collection_attr_map={}if b==1 or b==0 then a:setCollectionFashionAttrMap()
a:setCollectionDressMap()end if b==2 or b==0 then a:setCollectionPloyAttrMap()end a:setCollectionAllProgressAttrMap(b)a:setCollectionLikesAttrMap(
b)a._cachedAttrMapByIndex=a._cachedAttrMapByIndex or{}a._cachedAttrMapByIndex[b]=a.collection_attr_map return a.collection_attr_map
end function setCollectionAllProgressAttrMap(a,b)local c={}local d={}if b==0 then for e=1,#a:getCollectionConfigStaticData()
do local f=a:getCollectionConfigStaticData()[e]local h=f.main_prograss_attrall1 local i=f.main_prograss_attrall2 local j
=f.main_prograss_gift local k=a:getInfo().scoreRewardStatus["page_"..e]or{}for l,m in pairs(k)do local n=tonumber(l)if m
then if h[n]~=0 then table.insert(c,h[n])end if i[n]~=0 then table.insert(c,i[n])end table.insert(d,j[n])end end end
else local o=a:getCollectionConfigStaticData()[b or 1]local p=o.main_prograss_attrall1 local q=o.main_prograss_attrall2
local r=o.main_prograss_gift local s=a:getInfo().scoreRewardStatus["page_"..b]or{}for t,u in pairs(s)do local v=tonumber(
t)if u then if p[v]~=0 then table.insert(c,p[v])end if q[v]~=0 then table.insert(c,q[v])end table.insert(d,r[v])end end
end a:addCollectionAttr(c)for w,x in ipairs(d)do local y=g.databaseManager_TM.herogiftReader:getRowById(x).attri_ids a:addCollectionAttr(
y)end end _BT(_M,"getStaticSingleAttrMap",7388,"setCollectionLikesAttrMap",7999,"setCollectionFashionAttrMap",6278,
"setCollectionGodAnimalAttrMap",6279)_B(_M,"setCollectionGodArmAttrMap",4497,"setCollectionDressMap",4496,
"setCollectionHalidomMap",4498)_BT(_M,"setCollectionPierreAttrMap",6439,"setCollectionPloyAttrMap",6440)_B(_M,
"addSingleCollectionAttr",6624,"addCollectionAttr",6402)function getCollectionAttr(a,b,c)if not a:collectionIsOpen()then
return 0 end local d=a:getCollectionAttrMap(0)return(d and d[b])or 0 end _B(_M,"getCollectionAttrMapForThreeByData",5944)
function checkCollectionAllRP(a)a._cachedAttrMapByIndex=nil if not a:collectionIsOpen()then return false end if a:refreshFashionRp()
then return true end if a:refreshDressRp()then return true end if a:refreshPloyRp()then return true end if a:canGetBoxReward(
1)then return true end if a:canGetBoxReward(2)then return true end return false end _BT(_M,"checkRedPoint",3505)function
canGetBoxReward(a,b)local c=a:getCollectionConfigStaticData()[b or 1]local d=c.collection_score local e=a:getAllScore(b)
local f=a:getInfo().scoreRewardStatus["page_"..b]or{}for g,h in ipairs(d)do if e>=h and(not f[tostring(g)])then return
true end end return false end _B(_M,"refreshFashionRp",5052,"refreshGodAnimalRp",2,"refreshGodArmRp",5053,
"refreshDressRp",5051,"refreshHalidomRp",5054,"refreshPierreRp",2,"refreshPloyRp",5050)function getAllCollectionProgress(
a,b)local c=a:getAllScore()local d,e=a:getMainBoxList(b)return(c-e)/(d[#d].score_limit-e)*100 end function
hasFashionById(a,b)for c,d in pairs(g.mainData_TM.userdata.dress_info)do if b==c then return true end end return false
end _B(_M,"hasGodAnimalById",4557)_BT(_M,"hasGodArmById",5076,"hasGodFashionExById",3749)function hasHalidomById(a,b)
local c=g.mainData.halidomData.halidomMap if not c then return false end if c[b].isActivate then return true end return
false end _BT(_M,"hasPierreById",4407,"hasPloyById",4408)function unlockFashionById(a,b)local c=a:getInfo()["1"]local d=
c[tostring(b)]if d then return true end return false end function unlockGodAnimalById(a,b)local c=a:getInfo()["2"]local
d=c[tostring(b)]if d then return true end return false end function unlockGodArmById(a,b)local c=a:getInfo()["3"]local d
=c[tostring(b)]if d then return true end return false end function unlockFashionExById(a,b)local c=a:getInfo()["4"]local
d=c[tostring(b)]if d then return true end return false end function unlockHalidomById(a,b)local c=a:getInfo()["5"]local
d=c[tostring(b)]if d then return true end return false end function unlockPierreById(a,b)local c=a:getInfo()["6"]local d
=c[tostring(b)]if d then return true end return false end function unlockPloyById(a,b)local c=a:getInfo()["7"]local d=c[
tostring(b)]if d then return true end return false end function setOtherInfo(a,b)a.other_info=b end function
getOtherInfo(a)return a.other_info end function unlockOtherFashionById(a,b)local c=a:getOtherInfo()["1"]local d=c[
tostring(b)]if d then return true end return false end function unlockOtherGodAnimalById(a,b)local c=a:getOtherInfo()[
"2"]local d=c[tostring(b)]if d then return true end return false end function unlockOtherGodArmById(a,b)local c=a:getOtherInfo()[
"3"]local d=c[tostring(b)]if d then return true end return false end function unlockOtherDressById(a,b)local c=a:getOtherInfo()[
"4"]local d=c[tostring(b)]if d then return true end return false end function unlockOtherHalidomById(a,b)local c=a:getOtherInfo()[
"5"]local d=c[tostring(b)]if d then return true end return false end function unlockOtherPierreById(a,b)local c=a:getOtherInfo()[
"6"]local d=c[tostring(b)]if d then return true end return false end function unlockOtherPloyById(a,b)local c=a:getOtherInfo()[
"7"]local d=c[tostring(b)]if d then return true end return false end function getFashionUnlockScore(a)local b=a:getCollectionFashionStaticData()
local c=a:getInfo()["1"]local d=0 for e,f in pairs(c)do if f then d=d+b[tonumber(e)].collction_score end end return d
end function getGodAnimalUnlockScore(a)local b=a:getCollectionGodAnimalStaticData()local c=a:getInfo()["2"]local d=0 for
e,f in pairs(c)do if f then d=d+b[tonumber(e)].collction_score end end return d end function getGodArmUnlockScore(a)
local b=a:getCollectionGodArmStaticData()local c=a:getInfo()["3"]local d=0 for e,f in pairs(c)do if f then d=d+b[
tonumber(e)].collction_score end end return d end function getDressUnlockScore(a)local b=a:getCollectionFashionExStaticData()
local c=a:getInfo()["4"]local d=0 for e,f in pairs(c)do if f then d=d+b[tonumber(e)].collction_score end end return d
end function getHalidomUnlockScore(a)local b=a:getCollectionHalidomStaticData()local c=a:getInfo()["5"]local d=0 for e,f
in pairs(c)do if f then d=d+b[tonumber(e)].collction_score end end return d end function getPierreUnlockScore(a)local b=
a:getCollectioPierreStaticData()local c=a:getInfo()["6"]local d=0 for e,f in pairs(c)do if f then d=d+b[tonumber(e)].collction_score
end end return d end function getPloyUnlockScore(a)local b=a:getCollectioPloyStaticData()local c=a:getInfo()["7"]local d
=0 for e,f in pairs(c)do if f then d=d+b[tonumber(e)].collction_score end end return d end function getAllScore(a,b)
local c=0 if b==1 then c=a:getFashionUnlockScore()+a:getDressUnlockScore()elseif b==2 then c=a:getPloyUnlockScore()end
return c end function getLikeNum(a)return a:getInfo().likedNum or 0 end function canGetLikeReward(a,b)local c=a:getLikeNum()
local d=a:getCollectionConfigStaticData()[b or 1]local e=d.likes_reward_score for f,g in ipairs(e)do local h=a:getInfo().likedRewardStatus
if c>=g and(not h[tostring(f)])then return true end end return false end function getAllGodAnimalsData(a)local b=g.mainData_TM.bagData.bagItemsData.god_animal
local c={}for d,e in pairs(b)do table.insert(c,e)end for f,h in ipairs(g.mainData_TM.heroFormationData:getAllGodAnimals())
do table.insert(c,h)end return c end _BT(_M,"getBoxRewardRep",7177)function getMainBoxList(a,b)local c=a.box_diff local
d=g.mainData_TM.collectionData:getCollectionConfigStaticData()[b or 1]local e=d.collection_score local f=a:getInfo().scoreRewardStatus[
"page_"..(b or 1)]or{}local h for i,j in ipairs(e)do if not f[tostring(i)]then h=i break end end local k if h then k=
math.ceil(h/c)else k=math.ceil(#e/c)end local l={}for m=1,c do local n=k*c-m+1 if e[n]then local o=e[n]table.insert(l,{
index=n,score_limit=o,main_prograss_reward=d.main_prograss_reward[n],main_prograss_gift=d.main_prograss_gift[n],
main_prograss_attrall1=d.main_prograss_attrall1[n],main_prograss_attrall2=d.main_prograss_attrall2[n]})end end table.sort(
l,function(a,b)return a.score_limit<b.score_limit end)local p=0 if k>1 then p=e[k*c-4]end return l,p end function
_rechargeChange(a)if not a:collectionIsOpen()then return end end function onRechargeAccum(a,b)if not a:collectionIsOpen()
then return end end local function c(a)a=type(a)=="table"and a or{}for b=1,8 do local c=tostring(b)if type(a[c])~=
"table"then a[c]={}end end if type(a.scoreRewardStatus)~="table"then a.scoreRewardStatus={}end for d=1,4 do local e=
"page_"..tostring(d)if type(a.scoreRewardStatus[e])~="table"then a.scoreRewardStatus[e]={}end end if type(a.likedRewardStatus)
~="table"then a.likedRewardStatus={}end if a.likedNum==nil then a.likedNum=0 end if a.todayLikeNum==nil then a.todayLikeNum
=0 end return a end local i=ctor function ctor(a,...)if i then i(a,...)end a.info=c(a.info)end local q=parseData
function parseData(a,b)if b=="level error"or b=="activity_close"or b==false or b==nil then a.level_error=true a.info=c(a.info)
return end if type(b)=="table"and next(b)==nil then a.level_error=true a.info=c(b)return end b=c(b)return q(a,b)end
local j=getInfo function getInfo(a)local cur=(j and j(a))or a.info if type(cur)~="table"then cur=c({})a.info=cur else c(
cur)end return cur end do local r=getCollectionAttr function getCollectionAttr(a,b,c)if a.level_error then return 0 end
if type(a.info)~="table"or a.info.flag_for_client==nil then return 0 end local d,e=pcall(r,a,b,c)return(d and type(e)==
"number"and e)or 0 end local k=canGetBoxReward if type(k)=="function"then function canGetBoxReward(a,...)if a.level_error
or type(a.info)~="table"then return false end local b,c=pcall(k,a,...)return(b and c and true)or false end end local l=
canGetLikeReward if type(l)=="function"then function canGetLikeReward(a,...)if a.level_error or type(a.info)~="table"
then return false end local b,c=pcall(l,a,...)return(b and c and true)or false end end local m=checkCollectionAllRP if
type(m)=="function"then function checkCollectionAllRP(a,...)if a.level_error or type(a.info)~="table"then return false
end local b,c=pcall(m,a,...)return(b and c and true)or false end end if type(getFashionUnlockScore)=="function"then
function getFashionUnlockScore(a)if not a.getCollectionFashionStaticData then return 0 end local b,c=pcall(a.getCollectionFashionStaticData,
a)if not b or type(c)~="table"then return 0 end local d=a:getInfo()local e=type(d)=="table"and d["1"]if type(e)~="table"
then return 0 end local f=0 for g,h in pairs(e)do if h and g~="active_gift"then local i=tonumber(g)local j=i and c[i]or
nil if(not j or(j.id~=nil and tonumber(j.id)~=i))and i then for k,l in pairs(c)do if type(l)=="table"and tonumber(l.id)
==i then j=l break end end end if type(j)=="table"and tonumber(j.collction_score)then f=f+tonumber(j.collction_score)end
end end return f end end if type(getGodAnimalUnlockScore)=="function"then function getGodAnimalUnlockScore(a)if not a.getCollectionGodAnimalStaticData
then return 0 end local b,c=pcall(a.getCollectionGodAnimalStaticData,a)if not b or type(c)~="table"then return 0 end
local d=a:getInfo()local e=type(d)=="table"and d["2"]if type(e)~="table"then return 0 end local f=0 for g,h in pairs(e)
do if h and g~="active_gift"then local i=tonumber(g)local j=i and c[i]or nil if(not j or(j.id~=nil and tonumber(j.id)~=i))
and i then for k,l in pairs(c)do if type(l)=="table"and tonumber(l.id)==i then j=l break end end end if type(j)=="table"
and tonumber(j.collction_score)then f=f+tonumber(j.collction_score)end end end return f end end if type(
getGodArmUnlockScore)=="function"then function getGodArmUnlockScore(a)if not a.getCollectionGodArmStaticData then return
0 end local b,c=pcall(a.getCollectionGodArmStaticData,a)if not b or type(c)~="table"then return 0 end local d=a:getInfo()
local e=type(d)=="table"and d["3"]if type(e)~="table"then return 0 end local f=0 for g,h in pairs(e)do if h and g~=
"active_gift"then local i=tonumber(g)local j=i and c[i]or nil if(not j or(j.id~=nil and tonumber(j.id)~=i))and i then
for k,l in pairs(c)do if type(l)=="table"and tonumber(l.id)==i then j=l break end end end if type(j)=="table"and
tonumber(j.collction_score)then f=f+tonumber(j.collction_score)end end end return f end end if type(getDressUnlockScore)
=="function"then function getDressUnlockScore(a)if not a.getCollectionFashionExStaticData then return 0 end local b,c=
pcall(a.getCollectionFashionExStaticData,a)if not b or type(c)~="table"then return 0 end local d=a:getInfo()local e=type(
d)=="table"and d["4"]if type(e)~="table"then return 0 end local f=0 for g,h in pairs(e)do if h and g~="active_gift"then
local i=tonumber(g)local j=i and c[i]or nil if(not j or(j.id~=nil and tonumber(j.id)~=i))and i then for k,l in pairs(c)
do if type(l)=="table"and tonumber(l.id)==i then j=l break end end end if type(j)=="table"and tonumber(j.collction_score)
then f=f+tonumber(j.collction_score)end end end return f end end if type(getHalidomUnlockScore)=="function"then function
getHalidomUnlockScore(a)if not a.getCollectionHalidomStaticData then return 0 end local b,c=pcall(a.getCollectionHalidomStaticData,
a)if not b or type(c)~="table"then return 0 end local d=a:getInfo()local e=type(d)=="table"and d["5"]if type(e)~="table"
then return 0 end local f=0 for g,h in pairs(e)do if h and g~="active_gift"then local i=tonumber(g)local j=i and c[i]or
nil if(not j or(j.id~=nil and tonumber(j.id)~=i))and i then for k,l in pairs(c)do if type(l)=="table"and tonumber(l.id)
==i then j=l break end end end if type(j)=="table"and tonumber(j.collction_score)then f=f+tonumber(j.collction_score)end
end end return f end end if type(getPierreUnlockScore)=="function"then function getPierreUnlockScore(a)if not a.getCollectioPierreStaticData
then return 0 end local b,c=pcall(a.getCollectioPierreStaticData,a)if not b or type(c)~="table"then return 0 end local d
=a:getInfo()local e=type(d)=="table"and d["6"]if type(e)~="table"then return 0 end local f=0 for g,h in pairs(e)do if h
and g~="active_gift"then local i=tonumber(g)local j=i and c[i]or nil if(not j or(j.id~=nil and tonumber(j.id)~=i))and i
then for k,l in pairs(c)do if type(l)=="table"and tonumber(l.id)==i then j=l break end end end if type(j)=="table"and
tonumber(j.collction_score)then f=f+tonumber(j.collction_score)end end end return f end end if type(getPloyUnlockScore)
=="function"then function getPloyUnlockScore(a)if not a.getCollectioPloyStaticData then return 0 end local b,c=pcall(a.getCollectioPloyStaticData,
a)if not b or type(c)~="table"then return 0 end local d=a:getInfo()local e=type(d)=="table"and d["7"]if type(e)~="table"
then return 0 end local f=0 for g,h in pairs(e)do if h and g~="active_gift"then local i=tonumber(g)local j=i and c[i]or
nil if(not j or(j.id~=nil and tonumber(j.id)~=i))and i then for k,l in pairs(c)do if type(l)=="table"and tonumber(l.id)
==i then j=l break end end end if type(j)=="table"and tonumber(j.collction_score)then f=f+tonumber(j.collction_score)end
end end return f end end if type(setCollectionFashionAttrMap)=="function"then local a=setCollectionFashionAttrMap
function setCollectionFashionAttrMap(b,...)pcall(a,b,...)end end if type(setCollectionGodAnimalAttrMap)=="function"then
local a=setCollectionGodAnimalAttrMap function setCollectionGodAnimalAttrMap(b,...)pcall(a,b,...)end end if type(
setCollectionTopAnimalAttrMap)=="function"then local a=setCollectionTopAnimalAttrMap function
setCollectionTopAnimalAttrMap(b,...)pcall(a,b,...)end end if type(setCollectionGodArmAttrMap)=="function"then local a=
setCollectionGodArmAttrMap function setCollectionGodArmAttrMap(b,...)pcall(a,b,...)end end if type(setCollectionDressMap)
=="function"then local a=setCollectionDressMap function setCollectionDressMap(b,...)pcall(a,b,...)end end if type(
setCollectionHalidomMap)=="function"then local a=setCollectionHalidomMap function setCollectionHalidomMap(b,...)pcall(a,
b,...)end end if type(setCollectionPierreAttrMap)=="function"then local a=setCollectionPierreAttrMap function
setCollectionPierreAttrMap(b,...)pcall(a,b,...)end end if type(setCollectionPloyAttrMap)=="function"then local a=
setCollectionPloyAttrMap function setCollectionPloyAttrMap(b,...)pcall(a,b,...)end end if type(
setCollectionAllProgressAttrMap)=="function"then local a=setCollectionAllProgressAttrMap function
setCollectionAllProgressAttrMap(b,...)pcall(a,b,...)end end if type(setCollectionLikesAttrMap)=="function"then local a=
setCollectionLikesAttrMap function setCollectionLikesAttrMap(b,...)pcall(a,b,...)end end end do local function
_ensureTmCollectionInfo(a)if type(a)~="table"then a={}end for b=1,10 do local c=tostring(b)if type(a[c])~="table"then a[
c]={}end end if type(a.scoreRewardStatus)~="table"then a.scoreRewardStatus={}end for d=1,5 do local e="page_"..tostring(
d)if type(a.scoreRewardStatus[e])~="table"then a.scoreRewardStatus[e]={}end end if type(a.likedRewardStatus)~="table"
then a.likedRewardStatus={}end a.likedNum=tonumber(a.likedNum)or 0 a.todayLikeNum=tonumber(a.todayLikeNum)or 0 return a
end local _origGetInfo=getInfo function getInfo(a)local b=_origGetInfo and _origGetInfo(a)or a.info if type(b)~="table"
then b=_ensureTmCollectionInfo({})a.info=b else _ensureTmCollectionInfo(b)end return b end local _origParseData=
parseData function parseData(a,b)if b=="level error"or b=="activity_close"or type(b)~="table"or next(b)==nil then a.level_error
=true a.info=_ensureTmCollectionInfo(a.info)return end return _origParseData(a,_ensureTmCollectionInfo(b))end function
unlockTopAnimalById(a,b)local c=a:getInfo()["8"]return type(c)=="table"and c[tostring(b)]~=nil or false end local
function _otherHas(a,b,c)local d=a:getOtherInfo()local e=type(d)=="table"and d[b]or nil return type(e)=="table"and e[
tostring(c)]~=nil or false end function unlockOtherFashionById(a,b)return _otherHas(a,"1",b)end function
unlockOtherGodAnimalById(a,b)return _otherHas(a,"2",b)end function unlockOtherGodArmById(a,b)return _otherHas(a,"3",b)
end function unlockOtherDressById(a,b)return _otherHas(a,"4",b)end function unlockOtherHalidomById(a,b)return _otherHas(
a,"5",b)end function unlockOtherPierreById(a,b)return _otherHas(a,"6",b)end function unlockOtherPloyById(a,b)return
_otherHas(a,"7",b)end function unlockOtherTopAnimalById(a,b)return _otherHas(a,"8",b)end function hasFashionById(a,b)
local c=g.mainData_TM and g.mainData_TM.userdata and g.mainData_TM.userdata.dress_info or nil if type(c)~="table"then
return false end for d,e in pairs(c)do if e==b or d==b then return true end end return false end function hasHalidomById(
a,b)local c=g.mainData and g.mainData.halidomData and g.mainData.halidomData.halidomMap or nil return type(c)=="table"
and c[b]~=nil and c[b].isActivate==true or false end function getAllGodAnimalsData(a)local b={}local c=g.mainData_TM and
g.mainData_TM.bagData and g.mainData_TM.bagData.bagItemsData or nil local d=type(c)=="table"and c["god_animal"]or{}for e,
f in pairs(type(d)=="table"and d or{})do table.insert(b,f)end local h=g.mainData_TM and g.mainData_TM.heroFormationData
or nil local i=(h and h.getAllGodAnimals)and h:getAllGodAnimals()or{}for j,k in ipairs(type(i)=="table"and i or{})do
table.insert(b,k)end return b end end end end,true)_R("game/game_TM/gamedata_TM/ConfigData",function(...)module(...,_SC
"BindableData",_PS)function ctor(a)a.configData=nil a._isConfig=false a._config={}a.initConfigData={}a.initConfigData[
"hero_show_lihui"]=true a.initConfigData["systemNotification"]=true a.initConfigData["initRechargeSignInStamp"]=0 a.initConfigData[
"initActVipStamp2"]=0 a.initConfigData["initActMineStamp"]=0 a.initConfigData["actNewYearEndStamp"]=0 a.initConfigData[
"actRechargeDoubleEndStamp"]=0 a.initConfigData["hasEnterGodArmBook"]=false a.initConfigData["initActGrouponStamp"]=0 a.initConfigData[
"initActCityStamp"]=0 a.initConfigData["initActRebateStamp"]=0 a.initConfigData["dotaEliteSweepGoldIgnore"]=true a.initConfigData[
"discoverEliteSweepGoldIgnore"]=true a.initConfigData["dotaPurgatorySweepGoldIgnore"]=true a.initConfigData[
"passCityEliteSweepGoldIgnore"]=true a.initConfigData["godArmCopySweepGoldIgnore"]=false a.initConfigData[
"initActLimitRechargeStamp"]=0 a.initConfigData["initActArenaRank"]=0 a.initConfigData["initSignInStamp"]=0 a.initConfigData[
"isDevilCopyBeforeDialog"]=true a.initConfigData["isDevilCopyAfterDialog"]=true a.initConfigData[
"isDevilCopyQuickAttack"]=false a.initConfigData["isSoaringCopyBeforeDialog"]=true a.initConfigData[
"isSoaringCopyAfterDialog"]=true a.initConfigData["isSoaringCopyQuickAttack"]=false a.initConfigData[
"nationalOpenTimeCycle"]=0 a.initConfigData["unifyWorldMapSendTime"]=0 a.initConfigData["unifyWorldSkipFightTime"]=0 a.initConfigData[
"unifyWorldLastCloseEndTime"]=0 a.initConfigData["unifyWorldPowerOpen"]=false a.initConfigData["firstRideChatBubbleOpen"]
=true a.initConfigData["firstRideCheckGroupListTime"]=0 a.initConfigData["firstRideLastFinalEndTime"]=0 a.initConfigData[
"isSixYearBossBeforeDialog"]=true a.initConfigData["isSixYearBossAfterDialog"]=true a.initConfigData[
"isSixYearBossQuickAttack"]=false a.initConfigData["actQuarterAlreadyOpen"]=false a.initConfigData[
"actRareTreasureAlreadyOpen"]=false a.initConfigData["cavernExploreTeamListMyServerOpen"]=false a.initConfigData[
"hunshiTreasuryRed"]=true local b={}for c=1,5 do b[c]=false end a.initConfigData["robGrainFilter"]=b b={}for d=1,16 do b[
d]=true end a.initConfigData["legionCrossFreightFilter_new"]=b a.initConfigData["legionCrossFreightRefreshCostType"]=1
end _BT(_M,"methodName",333)_B(_M,"parseData",5230)function getConfig(a,b)if not a.configData then return a.initConfigData
and a.initConfigData[b]or nil end return a.configData[b]end _B(_M,"setConfig",5624)function _setVaConfig(a,b,c)a._isConfig
=true local d=function(b,c)a:onSetVaConfig(b,c)end g.network:sendMsg(g.netConst_TM.CS_USER_SET_VA_CONFIG,d,{b,c})end _B(
_M,"onSetVaConfig",5577)end)_R("game/game_TM/gamedata_TM/CopyData",function(...)module(...,seeall(
"game.gamedata.CopyData"),_PS)_isTM=true _autoAtk=false _isIgnoreFunctionOpen=false function checkCopyChapterHasOpen(a,b)
b=tonumber(b)if not b then return false end local c=a:_db().copyChapterReader:getCopyChapterInfoById(b)if not c then
return false end if b==1001 then return true end if c.requireChapters and#c.requireChapters>0 then for d,e in ipairs(c.requireChapters)
do if not a:checkCopyChapterIsFinished(e)then return false end end end if not a.normalChapterList and not a.eliteChapterList
then return true end if a.normalChapterList[b]or(a.eliteChapterList and a.eliteChapterList[b])then return a:checkCopyChapterLevelLimit(
b)or a:checkCopyChapterFcLimit(b)else return false end end function getPassCopyNum(a)local b=0 if not a.normalChapterList
or#a.normalChapterList then return 0 end for c,d in pairs(a.normalChapterList)do if a:checkCopyChapterIsFinished(c)then
b=b+1 end end return b end function getCurAtkState(a)return a._autoAtk end _B(_M,"changeAutoAtk",1059)function
resetAutoAtk(a)a._autoAtk=false end function getAutoAtkNextCopyId(a,b)if b==nil then return b end local c=a:getCopyInfoDto(
b)local d=a:_db().copyReader:getCopyInfoById(b)local e=d.openCopyIds if#e<=0 or not e[1]then return nil,false end local
f=a:_db().copyReader:getCopyInfoById(e[1])local g=false if f.chapterId~=d.chapterId then g=true end return e[1],g end
function setIgnoreTmNode(a,b)a._isIgnoreFunctionOpen=b end function getIgnoreTmNode(a)return a._isIgnoreFunctionOpen end
function parseSweepCopyInfo(a,b,c,d,e)a.fresherRewardIndex=b.fresherRewardIndex+1 b=b.copyData local f=a.normalChapterList
a._copyList=a._copyList or{}if b~=nil then local g=nil local h=false for i,j in pairs(b)do if tonumber(i)~=1000 then h=
true break end end for k,l in pairs(b)do k=tonumber(k)g=CopyChapterInfoDto:new()g.id=k g.copyIds={}g.copyIdMap={}g.starNum
=tonumber(l["star"])g.gotPointBoxNum=tonumber(l["box_reward_num"])g.gotRewards=BitArray:new()g.gotRewards:setDecimal2BitArray(
tonumber(l.prize))local m=a:_db().copyChapterReader:getCopyChapterInfoById(k)local n=tonumber(l.pass_strongh)g.passStronghNum
=l.pass_strongh local o=#m.copyIds if n>o then Logger.showWarning(string.format(
"副本的据点数量有修改，检查是否是对的。章节ID：%d，已经通过的据点数量：%d, 实际据点最大数量：%d",k,n,#m.copyIds))n=o end local p=false if n<o then n=n+1 p=true
end for q=1,n do local r=tonumber(m.copyIds[q])g.copyIds[q]=r g.copyIdMap[r]=true if p==false and q==o then local s=a:getCopyInfoDto(
r)s.starNum=3 end end f[g.id]=g end a:_caleAllNextCopy(c)end end end)_R("game/game_TM/gamedata_TM/DotaData",function(...)
module(...,seeall("game.gamedata.DotaData"),_PS)_isTM=true DotaBoxItem=_RT"dota.components.DotaBoxItem"DotaStronghItem=
_RT"dota.components.DotaStronghItem"DotaConst=_RT"dota.DotaConst.DotaConst"DotaEliteItem=_RT
"dota.dotaElite.DotaEliteItem"DotaPurgatoryItem=_RT"dota.purgatory.DotaPurgatoryItem"isRecDay=0 _isRegroup=false
_autoAtk=false _B(_M,"getOpenSwitchEnums",37)function parseData(a,b)if type(b)~="table"then return end if b["ret"]=="ok"
or b["ret"]==nil then a.normal_now_attack_num=b["normal_now_attack_num"]or 0 a.normal_now_attack_recover_time=b[
"normal_now_attack_recover_time"]or 0 a.elite_now_attack_num=b["elite_now_attack_num"]or 0 a.elite_now_attack_recover_time
=b["elite_now_attack_recover_time"]or 0 a.purgatory_now_attack_num=b["attack_num"]or 0 a.purgatory_now_attack_recover_time
=b["attack_num_recover_time"]or 0 a._rank_reward=b["rank_reward"]or false a:setAllTimeMax()super.parseData(a,b)a:updateCountByTime()
end end function fixedTimeRefreshData(a)super.fixedTimeRefreshData(a)a.isRecDay=0 end function resetNormalDota(a)a.normal_now_attack_num
=a:_db().dotaConfigReader:getData().defeat_times super.resetNormalDota(a)end function delLives(a)a.normal_now_attack_num
=a.normal_now_attack_num-1 end function addLives(a)a.normal_now_attack_num=a.normal_now_attack_num+1 end function
addEliteAttackNum(a)a.elite_now_attack_num=a.elite_now_attack_num-1 end function getEliteAttackTimes(a)return a.elite_now_attack_num
>0 and a.elite_now_attack_num or 0 end function checkEliteAttackTimes(a)if a:_mainData().openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_28)
then if a.elite_now_attack_num==nil then return false end if a:checkEliteHasActivate()==false then return false end
return a:getEliteAttackTimes()>0 end return false end _B(_M,"getCanBuyTimes",9,"getNormalCanBuyTimes",9)function
addPurgatoryAttackNum(a)a.purgatory_now_attack_num=a.purgatory_now_attack_num-1 end function getPurgatoryAttackTimes(a)
return a.purgatory_now_attack_num>0 and a.purgatory_now_attack_num or 0 end _B(_M,"getPurgatoryCanBuyTimes",9)function
updateCountByTime(a)if a.delay_timer and a.delay_timer~=-1 then g.timerManager:removeTimer(a.delay_timer)a.delay_timer=-
1 end local b=function()local b=g.timeManager:getServerTime()local c=g.timeUtil:getToday0AmTimeStamp(b)if b>c and b<c+
3600 then a._isRegroup=true else a._isRegroup=false end a:updateAllChangeTime()end a.delay_timer=g.timerManager:addTimer(
1,b)end function dotaUpToLayer(a,b,c)local d=a.chapter a.normal_layer=b if a.normal_max_layer<a.normal_layer then a.normal_max_layer
=a.normal_layer end a:_setChapter(a.normal_layer)a:_initNormalTowerData(a.normal_layer)print("chapter is ",d,a.chapter,a.normal_layer,
"self.is_open ---- ",a.is_open)if d<a.chapter and a:checkIsBox()then print(" self:checkBox() ===== ",a:checkIsBox())a:_initNormalTowerData(
a.normal_layer+1)if not c then sendNotification(a:_noteConst().DOTA_CHANGE_CHAPTER)end else if not c then
sendNotification(a:_noteConst().DOTA_SWEEP_UPDATE)end end end function checkIsBox(a)local b=a:getCurrentData()if not b
then return true end if b:getType()==a.DotaConst.CELLTYPE_BOX then print("current.status is ",b.status)b.status=a.DotaConst.BOX_OPEN
return true else return true end end function setAllTimeMax(a)local b=a:_db().dotaConfigReader:getData()a._maxNormalTime
=b.defeat_times a._normaleCDTime=b.defeat_CD a._maxEliteTime=b.free_elite_times a._eliteCD=b.elite_CD a._maxPurgatoryTime
=b.free_purgatory_times a._purgatoryCD=b.purgatory_CD end function updateNormalTime(a)local b=g.timeManager:getServerTime()
if a.normal_now_attack_num>=a._maxNormalTime then a.normal_now_attack_recover_time=b return end local c=a.normal_now_attack_recover_time
local d=math.floor((b-c)/a._normaleCDTime)if d>0 then a.normal_now_attack_recover_time=c+a._normaleCDTime*d a.normal_now_attack_num
=(a.normal_now_attack_num+d)>a._maxNormalTime and a._maxNormalTime or(a.normal_now_attack_num+d)sendNotification(a:_noteConst().NOTE_DOTA_TIME_UPDATE_STATE)
end end function updateEliteTime(a)local b=g.timeManager:getServerTime()if a.elite_now_attack_num>=a._maxEliteTime then
a.elite_now_attack_recover_time=b return end local c=a.elite_now_attack_recover_time local d=math.floor((b-c)/a._eliteCD)
if d>0 then a.elite_now_attack_recover_time=c+a._eliteCD*d a.elite_now_attack_num=(a.elite_now_attack_num+d)>a._maxEliteTime
and a._maxEliteTime or(a.elite_now_attack_num+d)sendNotification(a:_noteConst().NOTE_DOTA_TIME_UPDATE_STATE)end end
function updatePurgatoryTime(a)local b=g.timeManager:getServerTime()if a.purgatory_now_attack_num>=a._maxPurgatoryTime
then a.purgatory_now_attack_recover_time=b return end local c=a.purgatory_now_attack_recover_time local d=math.floor((b-
c)/a._purgatoryCD)if d>0 then a.purgatory_now_attack_recover_time=c+a._purgatoryCD*d a.purgatory_now_attack_num=(a.purgatory_now_attack_num
+d)>a._maxPurgatoryTime and a._maxPurgatoryTime or(a.purgatory_now_attack_num+d)sendNotification(a:_noteConst().NOTE_DOTA_TIME_UPDATE_STATE)
end end function updateAllChangeTime(a)a:updateNormalTime()a:updateEliteTime()a:updatePurgatoryTime()end function
setRankData(a,b)a._curStage=b["curStage"]a.isRecDay=b["isRecDay"]end function recRankReward(a,b)if a.rankInfo then for c,
d in pairs(a.rankInfo)do if d.activityDay==b then d.isRewardRec=true end end end end function getRankState(a,b)if a.rankInfo
then for c,d in pairs(a.rankInfo)do if d.activityDay==b then return d.isRewardRec end end end return false end function
checkDayRedPoint(a)if a.isRecDay==1 then return false end return true end function checkRankRedPoint(a)if a._rank_reward
and not a._isRegroup then return true end if not a.rankInfo then return false end for b,c in ipairs(a.rankInfo)do if c.isRewardRec
==false then return true end end return false end function getCurAtkState(a)return a._autoAtk end _B(_M,"changeAutoAtk",
1059)function resetAutoAtk(a)a._autoAtk=false end end)_R("game/game_TM/gamedata_TM/FashionData",function()return
function(...)module(...,seeall("core.BindableData"),package.seeall)FormationTipUtil=require(
"game.game_TM.modules_TM.heroFormation.FormationTipUtil")fashionBook_records=nil attrMap=nil calculateFlag=nil function
ctor(self,...)super.ctor(self,...)self.attrMap={}end function init(self)self.attrMap=self.attrMap or{}if(self.fashionBook_records
==nil)then local t={}local reader=g.databaseManager and g.databaseManager.fashionBookReader local ids=(reader and reader:getAllIds())
or{}for _,id in ipairs(ids)do local record=reader:getRowById(id)if type(record)=="table"then table.insert(t,record)end
end self.fashionBook_records=t end self:setCalculateFlag()self:upDateGiftAttr()end function _calculateAttr(self)if(self.calculateFlag
==true)then self.attrMap={}for _,record in ipairs(type(self.fashionBook_records)=="table"and self.fashionBook_records or{})
do local suit_have_num=0 local fids=type(record["fashion_id"])=="table"and record["fashion_id"]or{}local dressInfo=(g.mainData_TM
and g.mainData_TM.userdata and g.mainData_TM.userdata.dress_info)or{}for index,id in ipairs(fids)do local is_have=
dressInfo[id]if(is_have)then suit_have_num=suit_have_num+1 self:_addAttrs(record["attr"..index],self.attrMap)end end if(
#fids>0 and suit_have_num==#fids)then self:_addAttrs(record["suit_attr"],self.attrMap)end end self.calculateFlag=false
end end function setCalculateFlag(self)self.calculateFlag=true end function _addAttrs(self,list,map)if type(list)~=
"table"or type(map)~="table"then return end for index,attr in ipairs(list)do local key,value=attr[1],attr[2]self:_addAttr(
key,value,map)end end function _addAttr(self,key,value,map)if key==nil or value==nil or type(map)~="table"then return
end local value_old=map[key]or 0 map[key]=value_old+value end function getAttr(self,key)self:_calculateAttr()return(self.attrMap
and self.attrMap[key])or 0 end function showAddAttr(self,id)if not id then return end local fashionReader=g.databaseManager
and g.databaseManager.fashionReader local bookReader=g.databaseManager and g.databaseManager.fashionBookReader local
fashionRow=fashionReader and fashionReader:getRowById(id)or nil if type(fashionRow)~="table"then return end local
fashion_book_id=fashionRow["fashion_book_id"]local record=(bookReader and fashion_book_id)and bookReader:getRowById(
fashion_book_id)or nil if type(record)~="table"then return end local suit_have_num=0 local fids=type(record["fashion_id"])
=="table"and record["fashion_id"]or{}local dressInfo=(g.mainData_TM and g.mainData_TM.userdata and g.mainData_TM.userdata.dress_info)
or{}local map={}for index,_id in ipairs(fids)do local is_have=dressInfo[_id]if(is_have)then suit_have_num=suit_have_num+
1 end if(id==_id)then self:_addAttrs(record["attr"..index],map)end end if(#fids>0 and suit_have_num==#fids)then self:_addAttrs(
record["suit_attr"],map)end local list={}for k,v in pairs(map)do table.insert(list,{k,v})end self.giftMap=type(self.giftMap)
=="table"and self.giftMap or{}local giftNum=#self.giftMap self:upDateGiftAttr()local bookList2 local bookName2 if#self.giftMap
>giftNum then local giftId=self.giftMap[#self.giftMap]local giftReader=g.databaseManager and g.databaseManager.herogiftReader
local pointReader=g.databaseManager and g.databaseManager.fashionBookPointReader local gift=giftReader and giftReader:getRowById(
giftId)or nil local pointRecord=pointReader and pointReader:getRowById(#self.giftMap)or nil if type(pointRecord)==
"table"and pointRecord.point_need then bookName2=string.format(lang("translate_2462"),pointRecord.point_need)end if type(
gift)=="table"then bookList2=gift.attri_ids end end local tab={fashionBook=list,fashionBookName=record["name"],bookList2
=bookList2,bookName2=bookName2}g.tipsManager:showAttributeChangeTips(tab)FormationTipUtil:showFcTip()end function
getHavePoint(self)local reader=g.databaseManager and g.databaseManager.fashionBookReader local ids=(reader and reader:getAllIds())
or{}local havePoint=0 for i,id in pairs(ids)do local record=reader:getRowById(tonumber(id))if type(record)=="table"and
record.id and self:checkIsActiveByBookId(record.id)then havePoint=havePoint+(tonumber(record.point)or 0)end end return
havePoint end function checkIsActiveByBookId(self,bookId)local tb=(g.mainData_TM and g.mainData_TM.userdata and g.mainData_TM.userdata.dress_info)
or{}local reader=g.databaseManager and g.databaseManager.fashionBookReader local record=(reader and bookId)and reader:getRowById(
tonumber(bookId))or nil if type(record)~="table"or type(record.fashion_id)~="table"then return false end for k,fashionId
in pairs(record.fashion_id)do if tb[fashionId]then return true end end return false end function upDateGiftAttr(self)
self.giftMap={}local point=self:getHavePoint()local pointReader=g.databaseManager and g.databaseManager.fashionBookPointReader
local ids=(pointReader and pointReader:getAllIds())or{}for _,id in ipairs(ids)do local record=pointReader:getRowById(id)
if type(record)=="table"and record.point_need and point>=record.point_need and record.hero_gift_id then table.insert(
self.giftMap,record.hero_gift_id)end end self.attrList_giftAddAll={}local giftReader=g.databaseManager and g.databaseManager.herogiftReader
if not giftReader then return end for _,giftId in ipairs(self.giftMap)do local gift=giftReader:getRowById(giftId)if(type(
gift)=="table"and gift["gift_type"]and type(gift["attri_ids"])=="table")then local attrs={}for _,v in ipairs(gift[
"attri_ids"])do attrs[v[1]]=v[2]end local t={["type"]=gift["gift_type"],["attrs"]=attrs}table.insert(self.attrList_giftAddAll,
t)end end end end end,true)_R("game/game_TM/gamedata_TM/FormationData",function(...)module(...,_SC"BindableData",_PS)
attack_sep_list={3,6,9,2,5,8}function toString(a)return"FormationData"end _BT(_M,"methodName",307)list=nil map=nil
hid_index_map=nil _B(_M,"parseData",4305,"setList",2025,"_updateMap",3293,"_updateHidIndexMap",5352)end)_R(
"game/game_TM/gamedata_TM/GreatSealData",function(...)module(...,_SC"BindableData",_PS)GreatSealItem=_RT
"greatSeal.GreatSealItem"AttrConst=_RC"AttrConst"function ctor(a,...)super.ctor(a,...)a.greatSealMap={}a.attrMap={}end
function methodName(a)return g.netConst_TM.CS_GREATSEAL_GETINFO end _B(_M,"parseData",5282)function initGreatSeal(a,b)if
a.isInit then return end a.greatSealMap={}local c=g.databaseManager_TM.greatSealInfoReader:getAllIds()for d,e in ipairs(
c)do local f=GreatSealItem:new()local h=g.databaseManager_TM.greatSealInfoReader:getRowById(e)f:setDBItem(h)a.greatSealMap[
e]=f end a.isInit=true end function getGreatSealById(a,b)return a.greatSealMap[b]end _B(_M,"getGreatSealByPos",4016)
function getGreatSeals(a)return a.greatSealMap end _B(_M,"getAttr",1838,"setCalculateFlag",114)function _calculateAttr(a)
if(a.calculateFlag==true)then a.attrMap={}for b,c in pairs(a.greatSealMap)do if c.isActivate and c.formationPos and c.formationPos
>0 then local d={}g.attrUtil:addAttrs(d,c["attrMap"])for e,f in pairs(d)do g.attrUtil:addAttr(a.attrMap,e,f)end for h,i
in pairs(c.gift_attrMap)do g.attrUtil:addAttr(a.attrMap,h,i)end end end a.calculateFlag=false end end _B(_M,
"saveAsShowValue",6566,"calculateUnionAttr",3768)function getOpenSwitchEnums(a)return{g.openSwitchConst_TM.NODE_270}end
function toString(a)return"GreatSealData"end function getReds(a)local b={}for c,d in ipairs(a:getGreatSeals())do b[c]=d:getRed()
end return b end function checkRedPoint(a,b)if not b and not a.isok then return end local c=false for d,e in ipairs(a.greatSealMap)
do if e:checkRedPoint()then c=true end end sendNotification(g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst_TM.MAIN_MENU_GREAT_SEAL,
isShow=c})end end)_R("game/game_TM/gamedata_TM/HeroDressData",function(...)module(...,_SC"BindableData",_PS)
FormationTipUtil=_RT"heroFormation.FormationTipUtil"dressMap=nil _heroDressData=nil _suitData=nil attrMap=nil outputMap=
nil giftMap=nil _B(_M,"ctor",4755,"parseData",5755)local _hddCtor=ctor function ctor(a,...)_hddCtor(a,...)a.dressMap={}a.dress_new={}a._heroDressData={}a._suitData={}a.point=0 a:regPush()end function regPush(a)if a._isInitPush then return end a._isInitPush=true local b=function(b)a.dressMap=a.dressMap or{}a.dress_new=a.dress_new or{}for c,d in pairs(b)do d=tonumber(d)if d then if(a.dressMap[d])then local e=g.databaseManager_TM.heroDressReader:getRowById(d)if e and e["recycle_res"]then g.rewardManager_TM:addRewardsByFixTb(e["recycle_res"],false)end g.alertSuspend:showAlert(lang("translate_4329"))else a.dressMap[d]=true a.dress_new[d]=true a.heroDressNew=not a.heroDressNew a:onGetHeroDress(d)AudioEngine.playEffectByID(428)end end end end (g.network_TM or g.network):ins():regPushCallback("re.tmDresshero.addDress",b,true)end function toString(a)return"HeroDressData"end _B(_M,"initBookData",8329,"_calculateAttr",8012)function _addHeroDressBookBonus(a,b)if not a._heroDressData or not a._heroDressData[b]then return end local c=a._heroDressData[b].bookId local d=g.databaseManager_TM.heroDressReader:getRowById(b)local e=d.is_heroStory==1 local f=e and g.databaseManager.heroStoryDressBookReader or g.databaseManager.heroDressBookReader
local h=f:getRowById(c)local i=e and h["heroStory_dress_tid"]or h["heroDress_tid"]local j=0 local k={}local l={}local m={}
for n,o in ipairs(i)do local p=a._heroDressData[o].isHave if(p)then j=j+1 end if(b==o)and(not e)then a:_addAttrs(h[
"attr"..n],k)a:_addAttrs(h["attr"..n],a.attrMap)end end if(j==#i)then a:_addAttrs(h[e and"book_attr"or"suit_attr"],k)if
e then a:_addAttrs(h["book_attr"],a.dressStoryMap)else a:_addAttrs(h["suit_attr"],a.attrMap)end if not e then local q=f:getOutputData(
c)a:_addOutputs(q,a.outputMap)for r,s in ipairs(q)do table.insert(m,string.format("%s +%d%%",g.bookBonusConst.OUTPUT_NAME[
s[1]],s[2]/100))end end end local t={}for u,v in pairs(k)do table.insert(t,{u,v})end local w=#a.giftMap a:updateGiftMap()
local x local y if#a.giftMap>w and(not e)then local z=a.giftMap[#a.giftMap]local A=g.databaseManager.herogiftReader:getRowById(
z)local B=g.databaseManager.heroDressBookPointReader:getRowById(#a.giftMap)y=string.format(lang("translate_2462"),B.point_need)
x=A.attri_ids end local C={bookList=t,extraList=m,bookName=h["name"],title=e and"public_word_diancangtujianjihuo"or
"public_word_huanxingtujianjihuo",bookList2=x,bookName2=y}g.tipsManager:showAttributeChangeTips(C)g.mainData_TM.heroFormationData:updateState()
FormationTipUtil:showFcTip()end _B(_M,"_addAttrs",4582,"_addAttr",2891)function getAttrStory(a,b,c)return a.dressStoryMap[
b]or 0 end _B(_M,"getAttr",1045,"_addOutputs",4583,"_addOutput",2891,"getOutput",1048)function onGetHeroDress(a,b)if a._heroDressData[
b]and not a._heroDressData[b].isHave then a._heroDressData[b].isHave=true g.mainData_TM.heroFormationData:updateState()
FormationTipUtil:showFcTip()end end _B(_M,"updateGiftMap",7845)end)_R("game/game_TM/gamedata_TM/HeroFormationData",
function()return function(...)module(...,seeall("core.BindableData"),package.seeall)FormationTipUtil=require(
"game.game_TM.modules_TM.heroFormation.FormationTipUtil")ArmInfo=require("game.game_TM.struct_TM.hero.ArmInfo")
BingFuInfo=require("game.struct.hero.BingFuInfo")BingShuInfo=require("game.struct.hero.BingShuInfo")JobSkillInfo=require(
"game.struct.hero.JobSkillInfo")SpiritInfo=require("game.struct.hero.SpiritInfo")YanWuInfo=require(
"game.struct.hero.YanWuInfo")CounsellorInfo=require("game.struct.hero.CounsellorInfo")BrochureInfo=require(
"game.struct.hero.BrochureInfo")SoulSkillInfo=require("game.struct.hero.SoulSkillInfo")MasterInfo=require(
"game.game_TM.struct_TM.hero.MasterInfo")HeroConst=require("game.consts.HeroConst")RpNode=require(
"game.struct.redPoint.RpNode")AttrCalculateUtil=require("game.game_TM.modules_TM.heroFormation.AttrCalculateUtil")
HeroUtil=require("game.game_TM.modules_TM.hero.HeroUtil")FormationUtil=require(
"game.game_TM.modules_TM.heroFormation.FormationUtil")AttrConst=require("game.consts.AttrConst")HeroUnionEncourageInfo=
require("game.game_TM.modules_TM.heroUnion.HeroUnionEncourageInfo")FormationBookInfo=require(
"game.game_TM.struct_TM.hero.FormationBookInfo")MoraleCalculateData=require(
"game.game_TM.modules_TM.heroFormation.MoraleCalculateData")SoulStoneInfo=require("game.struct.hero.SoulStoneInfo")
SoulJadeInfo=require("game.struct.hero.SoulJadeInfo")arming=nil spirit=nil yanWu=nil soulSkill=nil position=nil partner=
nil unionMap=nil armUnionMap=nil htidMap_pos=nil htidMap_partner=nil union_need_hero_map=nil union_need_arm_map=nil
need_awake_map=nil attrList_giftAddAll=nil function toString(self)return"HeroFormationData"end function methodName(self)
return g.netConst_TM.CS_FORMATION_GET_POSITION_INFO end function ctor(self)super.ctor(self)self.position={}self.partner={}self.buddy={}regNotification(g.noteConst_TM.BAG_DATA_CHANGE,
self._bagChangeHandler,self)end function _bagChangeHandler(self,data)if type(data)~="table"or type(data.data)~="table"then return end data=data.data.send_data or{}if type(data.changeBagTypes)~="table"then return end local changeTypeMap=
nil for bagType,v in pairs(data.changeBagTypes)do if bagType==g.bagConsts.BAG_GOD_ANIMAL then changeTypeMap=v break end
end if self.godAnimalData and next(self.godAnimalData)and changeTypeMap then local unions={}for k,v in pairs(self.godAnimalData)
do if changeTypeMap.add then local union=v.unionInfo:updateUnionState()v:_calculateUnionAttr()g.util:mergeTable(unions,
union)elseif changeTypeMap.remove then v.unionInfo:updateUnionState()v:_calculateUnionAttr()elseif changeTypeMap.change
then local union=v.unionInfo:updateUnionState()v:_calculateUnionAttr()end end if next(unions)then g.tipsManager:showAttributeChangeTips({[
"union"]=unions,["gap"]=-50})end FormationTipUtil:showFcTip()end end function parseData(self,data)self["arming"]={}self[
"spirit"]={}self["yanWu"]={}self["counsellor"]={}self["brochure"]={}self["soulSkill"]={}self["soulStone"]={}self[
"position"]=toarray(data["position"])self["partner"]=toarray(data["partner"])self["buddy"]=toarray(data["buddy"]or{})
self["buddyLevelInfo"]=toarray(data["buddyLevelInfo"]or{})self["godAnimal"]=toarray(data["godanimal"])self["bingfu"]={}
self["bingShu"]={}self["jobSkill"]={}self["soulPowerGift"]=toarray(data["soulPowerGift"]or{})self["soulPower"]=data[
"soulPower"]or 0 self["soulJadeQi"]=data["soulJadeQi"]or 0 self["soulJade"]={}self["soulJadeQiGift"]=toarray(data[
"soulJadeQiGift"]or{})self["soulJadeQi"]=data["soulJadeQi"]or 0 local spirit={}for i=1,6 do spirit[i]={{},{},{},{},{},{}}
end data["spirit"]=data["spirit"]or spirit local yanWu={}for i=1,6 do yanWu[i]={{},{},{},{}}end g.mainData_TM.herosData:parseData(
data["allHeros"])self:initMasterInfo()self:initArming(toarray(data["arming"]))self:initSpirit(toarray(data["spirit"]))
self:initYanWu(toarray(data["yanWu"]))self:initBrochure(data["brochure"])self:initSoulSkill(data["soulSkill"])self:initBingFu(
data["bingfu"]or{})self:initBingShu(data["bingshu"])self:initJobSkill(data["jobSkill"])self:initCounsellor(toarray(data[
"arrCounsellor"]))self:initSoulStone(data["soulStone"])self:initSoulJade(data["soulJade"])self:updateUnionMap()for pos,
hid in pairs(self["position"])do local heroInfo=g.mainData_TM.herosData:getHeroInfo(hid)heroInfo:bindFormationPos(pos)
end self["protection"]={}self["protection_godanimal"]={}self["protection_unionMap"]={}self:initProtectionData(toarray(
data["protection"]or{}))self.heroUnionEncourageInfo=HeroUnionEncourageInfo:new()self.heroUnionEncourageInfo:init(data[
"morePowerOpenCount"])self.formationBookInfo=FormationBookInfo:new()self.formationBookInfo:init(data["formationBook"])
self:calculateAttrGiftAddAll()self:calculateArmAttrGiftAddAll()self:calculateSpiritAttrGiftAddAll()self:calculateYanWuAttrGiftAddAll()
self:initGodAnimalData()self:creatRpNode()g.mainData_TM.herosData:checkRedPoint()self:push2FixedTimeRefreshData()end
function fixedTimeRefreshData(self,date)if(date["wday"]==1)then self.formationBookInfo:resetResetNum()end end function
initBrochure(self,data)if(data==nil)then data={}for i=1,6 do data[i]={{},{},{},{},{},{}}end end data=toarray(data)for
index,item in ipairs(data)do local brochureInfo=BrochureInfo:new()brochureInfo:init(item,index)self["brochure"][index]=
brochureInfo end end function initSoulSkill(self,data)if(data==nil)then data={}for i=1,6 do data[i]={{},{},{},{},{},{}}
end end data=toarray(data)for index=1,6 do local soulSkillInfo=SoulSkillInfo:new()soulSkillInfo:init(data[index]or{},
index)self["soulSkill"][index]=soulSkillInfo end end function initBingShu(self,data)if(data==nil)then data={}end data=
toarray(data)for index=1,6 do local bingShuInfo=BingShuInfo:new()bingShuInfo:init(data[index],index)self["bingShu"][
index]=bingShuInfo end end function initJobSkill(self,data)if(data==nil)then data={}end data=toarray(data)for index=1,6
do local jobSkillInfo=JobSkillInfo:new()jobSkillInfo:init(data[index],index)self["jobSkill"][index]=jobSkillInfo end end
function initBingFu(self,data)for i=1,6 do local bingfuInfo=BingFuInfo:new()bingfuInfo:init(0,i)self["bingfu"][i]=
bingfuInfo end for pos,tid in pairs(data)do local _pos=tonumber(pos)local _tid=tonumber(tid)self["bingfu"][_pos]:init(
_tid,_pos)end end function initMasterInfo(self)self.masterInfo=MasterInfo:new()self.masterInfo:init(self)end function
initCounsellor(self,data)for index,item in pairs(data)do local counsellorInfo=CounsellorInfo:new()counsellorInfo:init(
item,tonumber(index))self["counsellor"][index]=counsellorInfo end end function initYanWu(self,data)for index,item in
ipairs(data)do local yanWuInfo=YanWuInfo:new()yanWuInfo:init(item,index)self["yanWu"][index]=yanWuInfo end end function
initSpirit(self,data)for index,item in ipairs(data)do local spiritInfo=SpiritInfo:new()spiritInfo:init(item,index)self[
"spirit"][index]=spiritInfo end end function initSoulJade(self,data)if(data==nil)then data={}for i=1,6 do data[i]={{},{},{},{},{},{}}
end end data=toarray(data)for index=1,6 do local soulJadeInfo=SoulJadeInfo:new()self["soulJade"][index]=soulJadeInfo
soulJadeInfo:init(data[index],index)end end function initSoulStone(self,data)if(data==nil)then data={}for i=1,6 do data[
i]={{},{},{},{},{},{}}end end data=toarray(data)for index=1,6 do local soulStoneInfo=SoulStoneInfo:new()self["soulStone"][
index]=soulStoneInfo soulStoneInfo:init(data[index],index)end end function spiritBookSetCalculateFlag(self)for _,
spiritInfo in ipairs(self["spirit"])do spiritInfo:setCalculateFlag()end end function initArming(self,data)for index,arms
in ipairs(data)do local armInfo=ArmInfo:new()armInfo:init(arms,index)self["arming"][index]=armInfo self:updateArmUnionMap(
index)end end function setEncourageInfoCalculateFlag(self)self.heroUnionEncourageInfo:setDirty()end function
getEncourageAttr(self,key)return self.heroUnionEncourageInfo:getAttr(key)end function initBuddyRecordList(self)self.buddyRecordList
={}local ids=g.databaseManager.buddyReader:getAllIds()for index,id in ipairs(ids)do self.buddyRecordList[index]=g.databaseManager.buddyReader:getRowById(
id)end end function initGodAnimalData(self)if self["godAnimal"]then self.godAnimalData={}for k,v in pairs(self[
"godAnimal"])do local it=(v and v~=0)and g.itemFactory_TM:creatItem(v)or nil if it then self.godAnimalData[k]=it it.isNew
=false self["protection_unionMap"][it:getPrototypeTid()]=true it:bindFormation(true)it:unbindFormation()it:bindFormation()
it:setIndex(k)end end for k,it in pairs(self.godAnimalData)do it:unionInfoInitState()it:_calculateUnionAttr()end end end
function getBuddyLevel(self,id)return self.buddyLevelInfo[id]or 0 end function setBuddyLevel(self,id,level)self.buddyLevelInfo[
id]=level self:setAttrBuddyAddAllCalculateFlag()end function getHaveDownProtecionChange(self,old_items,new_item,index)if
old_items and next(old_items)then if self["protection_godanimal"]then local have_protecion_down=false local
down_id_array={}for id,cur_item in pairs(self["protection_godanimal"])do local db_reader=g.databaseManager.godAnimalProtectionReader:getRowById(
id)local open_level=db_reader["open_level"]local maxLevel=0 if new_item then maxLevel=new_item["progress_level"]end for
k,v in ipairs(old_items)do if k~=index and v.progress_level>maxLevel then maxLevel=v.progress_level end end if
open_level>maxLevel then have_protecion_down=true table.insert(down_id_array,id)end end return have_protecion_down,
down_id_array end end end function getGodAnimalData(self)return self.godAnimalData end function setGodAnimalData(self,
item,index)local old_item=self.godAnimalData if not item then if not self["protection"]then self["protection"]={}end if
self["protection_godanimal"]then for index,item in pairs(self["protection_godanimal"])do self["protection"][index]=0 end
end if index==1 then self["protection_godanimal"]={}self["protection_unionMap"]={}else if old_item and old_item[index]
then local old_id=old_item[index]:getPrototypeTid()local is_same=false for id,cur_item in pairs(self[
"protection_godanimal"])do if old_id==cur_item:getPrototypeTid()then is_same=true break end end if not is_same then self[
"protection_unionMap"][old_id]=false end end end self:setAttrProtectionCalculateFlag()else if old_item and old_item[
index]then local old_id=old_item[index]:getPrototypeTid()local is_same=false for id,cur_item in pairs(self[
"protection_godanimal"])do if old_id==cur_item:getPrototypeTid()then is_same=true break end end if not is_same then self[
"protection_unionMap"][old_id]=false end end self["protection_unionMap"][item:getPrototypeTid()]=true end self.godAnimalData[
index]=item local have_protecion_down,down_id_array=self:getHaveDownProtecionChange(old_item,item,index)if
have_protecion_down then for _,id in pairs(down_id_array)do local cur_item=self["protection_godanimal"][id]self[
"protection_unionMap"][cur_item:getPrototypeTid()]=false self["protection"][id]=0 self["protection_godanimal"][id]=nil
end for k,v in pairs(self.godAnimalData)do v.unionInfo:updateUnionState()v:_calculateUnionAttr()end self:setAttrProtectionCalculateFlag()
end self.rpNode_godAnimal:clearState()g.mainData_TM.heroFormationData:getMoraleCalculateData():setDirty()g.mainData_TM.heroFormationData:getMoraleCalculateData():setRedDirty()
return have_protecion_down end function clearGodAnimalRedP(self)self.rpNode_godAnimal:clearState()end function
clearCounsellorRedP(self)self.rpNode_counsellor:clearState()end function getAllGodAnimals(self)local data={}for _,item
in pairs(type(self.godAnimalData)=="table"and self.godAnimalData or{})do table.insert(data,item)end for _,item in pairs(
type(self["protection_godanimal"])=="table"and self["protection_godanimal"]or{})do table.insert(data,item)end return
data end function getGodAnimalAddAttr(self,key)if self.godAnimalData and next(self.godAnimalData)then local result=0 for
k,v in pairs(self.godAnimalData)do assert(false)local godAnimalData=v local progressAttrMap=godAnimalData.real_progressAttrMap
local giftAttrMap=godAnimalData.giftAttrMap local attrRate=godAnimalData.attrRate local per=1+g.mainData_TM.halidomData:getSystemAttr(
10)/10000 local red_gold_add_attr_value=self:getRedGoldAttrProtectionAddall(godAnimalData,key)result=result+
red_gold_add_attr_value+(progressAttrMap[key]or 0)*per+(giftAttrMap[key]or 0)+godAnimalData:getAttr(key)*attrRate*per
end return result else return 0 end end function getCounsellorInfoAddAttr(self,key)if self.counsellor and next(self.counsellor)
then local result=0 for k,v in pairs(self.counsellor)do result=result+v:getAttr(key)end return result else return 0 end
end function getCounsellorInfo(self,index)return self.counsellor[index]end function setCounsellor(self,item,index)if not
self.counsellor[index]then self.counsellor[index]=CounsellorInfo:new()self.counsellor[index].position=index end if item
then self.counsellor[index]:addCounsellor(item)else self.counsellor[index]:removeCounsellor()end end function
clearAllArmInfoHalidomAddAttr(self)for index,spiritInfo in ipairs(self["spirit"])do spiritInfo:setCalculateFlag()end for
index,armInfo in ipairs(self["arming"])do armInfo:setCalculateFlag()end self.formationBookInfo:clearHalidomAddAttr()for
index,info in ipairs(self["brochure"])do info:setCalculateFlag()end for pos,hid in pairs(self["position"])do local
heroInfo=g.mainData_TM.herosData:getHeroInfo(hid)if(heroInfo)then if(heroInfo.starInfo)then heroInfo.starInfo:setCalculateFlag()
end if(heroInfo.heroAttrInfo)then heroInfo.heroAttrInfo:setCalculateFlag()end end end for pos,hid in pairs(self["buddy"])
do local heroInfo=g.mainData_TM.herosData:getHeroInfo(hid)if(heroInfo)then if(heroInfo.starInfo)then heroInfo.starInfo:setCalculateFlag()
end if(heroInfo.heroAttrInfo)then heroInfo.heroAttrInfo:setCalculateFlag()end end end end function
calculateAttrPetGiftAddAll(self)self.attr_petGiftAddAll={}for index,armInfo in ipairs(self["arming"])do local arm=
armInfo["armingDetail"][tostring(8)]if(arm)then for key,value in pairs(arm["all_attrMap"])do local value_old=self.attr_petGiftAddAll[
key]or 0 self.attr_petGiftAddAll[key]=value_old+value end end end end function getAttrPetGiftAddAll(self,key)if(self.attr_petGiftAddAll
==nil)then self:calculateAttrPetGiftAddAll()end return self.attr_petGiftAddAll[key]or 0 end function
setAttrPetGiftAddAllCalculateFlag(self)self.attr_petGiftAddAll=nil end function calculateAttrBrochureGiftAddAll(self)
self.attr_brochureGiftAddAll={}for index,brochureInfo in pairs(self.brochure)do if brochureInfo then for key,value in
pairs(brochureInfo:getAttrAllMap())do local value_old=self.attr_brochureGiftAddAll[key]or 0 self.attr_brochureGiftAddAll[
key]=value_old+value end end end end function setAttrBrochureGiftAddAllCalculateFlag(self)self.attr_brochureGiftAddAll=
nil end function getAttrBrochureGiftAddAll(self)if(self.attr_brochureGiftAddAll==nil)then self:calculateAttrBrochureGiftAddAll()
end return self.attr_brochureGiftAddAll end function calculateAttrBuddyAddAll(self)self.attrList_buddyAddAll={}self.buddy_attr_map
={}for index,record in ipairs(self.buddyRecordList)do local buddy_id=record["id"]local hid=self.buddy[buddy_id]local
level=self:getBuddyLevel(buddy_id)local attr_plus_pencent={}g.attrUtil:addAttrs(attr_plus_pencent,record[
"attr_plus_pencent"])for i=1,level do local record_upgrade=g.databaseManager.buddyUpgradeReader:getRowById(record[
"buddy_upgrade_consume"][i])g.attrUtil:addAttrs(attr_plus_pencent,record_upgrade["attr_plus_pencent"])end self.buddy_attr_map[
buddy_id]={}local getGoldAtrr=function(heroInfo,key)return heroInfo.heroAttrInfo.gold_attrs_map[key]or 0 end local
getDarkGoldAtrr=function(heroInfo,key)return heroInfo.heroAttrInfo.darkGold_attrs_map[key]or 0 end local
getPurpleGoldAtrr=function(heroInfo,key)return heroInfo.heroAttrInfo.purpleGold_attrs_map[key]or 0 end local
getColorGoldAtrr=function(heroInfo,key)return heroInfo.heroAttrInfo.colorGold_attrs_map[key]or 0 end if(hid and hid~=0)
then local heroInfo=g.mainData_TM.herosData:getHeroInfo(hid)local titleInfo=g.mainData_TM.heroTitleData:getEquipAttrTb(
heroInfo.record.prototype)for k,v in pairs(attr_plus_pencent)do v=v/10000 local value_base=self:getHeroBaseAttr(k,
heroInfo,titleInfo)local key_per=AttrConst.per_add_map[k]local value_per=1 if(key_per)then value_per=self:getHeroBaseAttr(
key_per,heroInfo,titleInfo)/10000+1 end local key_final=AttrConst.per_final_map[k]local value_final_gold=0 local
value_final_darkGold=0 local value_final_purpleGold=0 local value_final_colorGold=0 if(key_final)then value_final_gold=
getGoldAtrr(heroInfo,key_final)value_final_darkGold=getDarkGoldAtrr(heroInfo,key_final)value_final_purpleGold=
getPurpleGoldAtrr(heroInfo,key_final)value_final_colorGold=0 end local value_add_all=(value_base*value_per+
value_final_gold+value_final_darkGold+value_final_purpleGold+value_final_colorGold)*v self.attrList_buddyAddAll[k]=(self.attrList_buddyAddAll[
k]or 0)+value_add_all self.buddy_attr_map[buddy_id][k]=(self.buddy_attr_map[buddy_id][k]or 0)+value_add_all local
key_final_final=AttrConst.percent_final_map[k]if(key_final)then local value_final=(self:getHeroBaseAttr(key_final,
heroInfo,titleInfo)-value_final_gold-value_final_darkGold-value_final_purpleGold-value_final_colorGold)*v if
key_final_final then local final_percent=heroInfo.heroAttrInfo.attrMap[key_final_final]or 0 final_percent=0 value_final=
value_final*(1+final_percent/10000)end self.attrList_buddyAddAll[key_final]=(self.attrList_buddyAddAll[key_final]or 0)+
value_final self.buddy_attr_map[buddy_id][key_final]=(self.buddy_attr_map[buddy_id][key_final]or 0)+value_final end end
end end end function getHeroBaseAttr(self,key,heroInfo,titleInfo)return heroInfo:getAttr(key)+(titleInfo[key]or 0)end
function getBuddyAttrMap(self)if(self.buddy_attr_map==nil)then self:calculateAttrBuddyAddAll()end return self.buddy_attr_map
end function getAttrBuddyAddAll(self)if(self.attrList_buddyAddAll==nil)then self:calculateAttrBuddyAddAll()end return
self.attrList_buddyAddAll end function setAttrBuddyAddAllCalculateFlag(self)self.attrList_buddyAddAll=nil self.buddy_attr_map
=nil end function setAttrProtectionCalculateFlag(self)self.attr_protection_addall=nil end function
getAttrProtectionAddall(self,key)if(self.attr_protection_addall==nil)then self:calculateAttrProtectionAddall()end return
self.attr_protection_addall[key]or 0 end function getAttrProtectionAddallMap(self)if(self.attr_protection_addall==nil)
then self:calculateAttrProtectionAddall()end return self.attr_protection_addall end function
calculateAttrProtectionAddall(self)self.attr_protection_addall={}if not self["protection_godanimal"]then return end for
id,item in pairs(self.protection_godanimal)do local record=g.databaseManager.godAnimalProtectionReader:getRowById(id)
local attr_plus_pencent=record["attr_plus_pencent"]local grow_star=record["grow_star"]local gold_add=record["gold_add"]
local dark_add=record["darkGold_add"]local purple_add=record["purpleGold_add"]local colorGold_add=record["colorGold_add"]
local trayGold_add=record["trayGold_add"]for _,info in pairs(attr_plus_pencent)do local id=info[1]local add_value=
grow_star[item["star_level"]]or 0 local att_num=info[2]+add_value local base_attr=item.attrGetMap[id]or 0 local
real_value=base_attr*att_num/10000 local lst_value=self.attr_protection_addall[id]or 0 local red_gold_add_attr_value=
self:getGoldAttrProtectionAddall(item,id)local real_red_gold_add_attr_value=red_gold_add_attr_value*gold_add/10000 local
dark_gold_add_attr_value=self:getDarkGoldAttrProtectionAddAll(item,id)local real_dark_gold_add_attr_value=
dark_gold_add_attr_value*dark_add/10000 local purple_gold_add_attr_value=self:getPurpleGoldAttrProtectionAddAll(item,id)
local real_purple_gold_add_attr_value=purple_gold_add_attr_value*purple_add/10000 local color_gold_add_attr_value=self:getColorGoldAttrProtectionAddAll(
item,id)local real_color_gold_add_attr_value=color_gold_add_attr_value*colorGold_add/10000 local
tray_gold_add_attr_value=self:getTrayGoldAttrProtectionAddAll(item,id)local real_tray_gold_add_attr_value=
tray_gold_add_attr_value*trayGold_add/10000 self.attr_protection_addall[id]=lst_value+real_value+
real_red_gold_add_attr_value+real_dark_gold_add_attr_value+real_purple_gold_add_attr_value+
real_color_gold_add_attr_value+real_tray_gold_add_attr_value end end end function getRedGoldAttrProtectionAddall(self,
item,key)local red_attrMap=item.red_get_attr_Map local red_attrAllMap=item.red_get_attr_allMap local gold_attrMap=item.gold_get_attr_Map
local gold_attrAllMap=item.gold_get_attr_allMap local darkGold_attrMap=item.darkGold_get_attr_Map or{}local
darkGold_attrAllMap=item.darkGold_get_attr_allMap or{}local purpleGold_attrMap=item.purpleGold_get_attr_Map or{}local
purpleGold_attrAllMap=item.purpleGold_get_attr_allMap or{}local colorGold_attrMap=item.colorGold_get_attr_Map or{}local
colorGold_attrAllMap=item.colorGold_get_attr_allMap or{}local trayGold_attrMap=item.trayGold_get_attr_Map or{}local
trayGold_attrAllMap=item.trayGold_get_attr_allMap or{}local redGiftAttrMap=item.redGiftAttrMap local goldGiftAttrMap=
item.goldGiftAttrMap local darkGoldGiftAttrMap=item.darkGoldGiftAttrMap or{}local purpleGoldGiftAttrMap=item.purpleGoldGiftAttrMap
or{}local purpleGoldGiftAttrAllMap=item.purpleGoldGiftAllAttrMap or{}local colorGoldGiftAttrMap=item.colorGoldGiftAttrMap
or{}local colorGoldGiftAllAttrMap=item.colorGoldGiftAllAttrMap or{}local trayGoldGiftAttrMap=item.trayGoldGiftAttrMap or{}
local trayGoldGiftAllAttrMap=item.trayGoldGiftAllAttrMap or{}local red_gold_add_attr_value=(red_attrMap[key]or 0)+(
red_attrAllMap[key]or 0)+(gold_attrMap[key]or 0)+(gold_attrAllMap[key]or 0)+(redGiftAttrMap[key]or 0)+(goldGiftAttrMap[
key]or 0)+(darkGold_attrMap[key]or 0)+(darkGold_attrAllMap[key]or 0)+(darkGoldGiftAttrMap[key]or 0)+(purpleGold_attrMap[
key]or 0)+(purpleGold_attrAllMap[key]or 0)+(purpleGoldGiftAttrMap[key]or 0)+(purpleGoldGiftAttrAllMap[key]or 0)+(
colorGold_attrMap[key]or 0)+(colorGold_attrAllMap[key]or 0)+(colorGoldGiftAttrMap[key]or 0)+(colorGoldGiftAllAttrMap[key]
or 0)+(trayGold_attrMap[key]or 0)+(trayGold_attrAllMap[key]or 0)+(trayGoldGiftAttrMap[key]or 0)+(trayGoldGiftAllAttrMap[
key]or 0)return red_gold_add_attr_value end function getGoldAttrProtectionAddall(self,item,key)local gold_attrMap=item.gold_get_attr_Map
local gold_attrAllMap=item.gold_get_attr_allMap local goldGiftAttrMap=item.goldGiftAttrMap local gold_add_attr_value=(
gold_attrMap[key]or 0)+(gold_attrAllMap[key]or 0)+(goldGiftAttrMap[key]or 0)return gold_add_attr_value end function
getDarkGoldAttrProtectionAddAll(self,item,key)local darkGold_attr_Map=item.darkGold_get_attr_Map local dark_attrAllMap=
item.darkGold_get_attr_allMap local dark_gold_attr=item:getDarkGoldAllAttr()local dark_gold_add_attr_value=(
dark_gold_attr[key]or 0)return dark_gold_add_attr_value end function getPurpleGoldAttrProtectionAddAll(self,item,key)
local purpleGold_attr_Map=item.darkGold_get_attr_Map local purple_attrAllMap=item.darkGold_get_attr_allMap local
purple_gold_attr=item:getPurpleGoldAllAttr()local purple_gold_add_attr_value=(purple_gold_attr[key]or 0)return
purple_gold_add_attr_value end function getColorGoldAttrProtectionAddAll(self,item,key)local color_gold_attr=item:getColorGoldAllAttr()
local color_gold_add_attr_value=(color_gold_attr[key]or 0)return color_gold_add_attr_value end function
getTrayGoldAttrProtectionAddAll(self,item,key)local tray_gold_attr=item:getTrayGoldAllAttr()local
tray_gold_add_attr_value=(tray_gold_attr[key]or 0)return tray_gold_add_attr_value end function _addAttrGiftAddAll(self,
id)local gift=g.databaseManager.herogiftReader:getRowById(id)if(gift["add_all_attri_type"]and gift["add_all_attri"])then
local attrs={}for _,v in ipairs(gift["add_all_attri"])do attrs[v[1]]=v[2]end local t={["type"]=gift["add_all_attri_type"],[
"attrs"]=attrs}table.insert(self.attrList_giftAddAll,t)end end function calculateAttrGiftAddAll(self)self.attrList_giftAddAll
={}local list_heroInfo=self:getAllHeroInfo()for _,heroInfo in ipairs(list_heroInfo)do for level,id in ipairsByKey(
heroInfo["heroAttrInfo"]["giftMap"])do if(heroInfo["evolve_level"]>=level)then self:_addAttrGiftAddAll(id)end end for
level,id in ipairsByKey(heroInfo["heroAttrInfo"]["awake_giftMap"])do if(heroInfo["awake_rank"]>=level)then self:_addAttrGiftAddAll(
id)end end for level,id in ipairsByKey(heroInfo["heroAttrInfo"]["gold_giftMap"])do if(heroInfo["gold_rank"]>=level)then
self:_addAttrGiftAddAll(id)end end for level,id in ipairsByKey(heroInfo["heroAttrInfo"]["darkGold_giftMap"])do local
gift=g.databaseManager.herogiftReader:getRowById(id)if(heroInfo["darkGold_rank"]>=level and gift.replace_gift==nil)then
self:_addAttrGiftAddAll(id)end end for level,id in ipairsByKey(heroInfo["heroAttrInfo"]["purpleGold_giftMap"])do local
gift=g.databaseManager.herogiftReader:getRowById(id)if(heroInfo["purpleGold_rank"]>=level and gift.replace_gift==nil)
then self:_addAttrGiftAddAll(id)end end for level,id in ipairsByKey(heroInfo["heroAttrInfo"]["colorGold_giftMap"])do
local gift=g.databaseManager.herogiftReader:getRowById(id)self:_addAttrGiftAddAll(id)end for level,id in ipairsByKey(
heroInfo["heroAttrInfo"]["trayGold_giftMap"])do local gift=g.databaseManager.herogiftReader:getRowById(id)self:_addAttrGiftAddAll(
id)end for level,id in ipairsByKey(heroInfo["heroAttrInfo"]["gildGold_giftMap"])do local gift=g.databaseManager.herogiftReader:getRowById(
id)self:_addAttrGiftAddAll(id)end for level,id in ipairsByKey(heroInfo["heroAttrInfo"]["upgrade_giftMap"])do if(heroInfo[
"upgrade_level"]>=level)then self:_addAttrGiftAddAll(id)end end for level,id in ipairsByKey(heroInfo["heroAttrInfo"][
"pill_giftMap"])do if(heroInfo["pill_rank"]>=level)then self:_addAttrGiftAddAll(id)end end end end function
calculateSpiritAttrGiftAddAll(self)self.spirit_attrList_giftAddAll={}local function _addSpiritAttrGiftAddAll(id)local
gift=g.databaseManager.herogiftReader:getRowById(id)if(gift["add_all_attri_type"]and gift["add_all_attri"])then local
attrs={}for _,v in ipairs(gift["add_all_attri"])do attrs[v[1]]=v[2]end local t={["type"]=gift["add_all_attri_type"],[
"attrs"]=attrs}table.insert(self.spirit_attrList_giftAddAll,t)end end local spirits=self:getAllSpirits()for _,spirit in
ipairs(spirits)do if spirit.gold_rank>=g.mainData_TM.userdata.currentConfig["spirit_gold_num"]then
_addSpiritAttrGiftAddAll(spirit.dbItem.gold_gift)end if spirit.darkGold_rank>=g.mainData_TM.userdata.currentConfig[
"spirit_darkgold_num"]then _addSpiritAttrGiftAddAll(spirit.dbItem.darkgold_gift)end end end function
calculateYanWuAttrGiftAddAll(self)self.yanWu_attrList_giftAddAll={}local function _addYanWuAttrGiftAddAll(id)if id==0
then return end local gift=g.databaseManager.herogiftReader:getRowById(id)if(gift["add_all_attri_type"]and gift[
"add_all_attri"])then local attrs={}for _,v in ipairs(gift["add_all_attri"])do attrs[v[1]]=v[2]end local t={["type"]=
gift["add_all_attri_type"],["attrs"]=attrs}table.insert(self.yanWu_attrList_giftAddAll,t)end end local all_yanWu=self:getAllYanWu()
for _,yanWu in ipairs(all_yanWu)do local gift_tab=yanWu.dbItem.quality_gift[yanWu.progress_level]if type(gift_tab)==
"table"then for i,gift_id in ipairs(gift_tab)do _addYanWuAttrGiftAddAll(gift_id)end else local gift_id=gift_tab
_addYanWuAttrGiftAddAll(gift_id)end end end function calculateArmAttrGiftAddAll(self)self.arm_attrList_giftAddAll={}
local calculateGift=function(items,giftMap_key,level_key)for _,item in ipairs(items)do for level,id in ipairsByKey(item[
giftMap_key])do if(item[level_key]>=level)then local gift=g.databaseManager.herogiftReader:getRowById(id)if(gift[
"add_all_attri_type"]and gift["add_all_attri"])then local attrs={}for _,v in ipairs(gift["add_all_attri"])do attrs[v[1]]
=v[2]end local t={["type"]=gift["add_all_attri_type"],["attrs"]=attrs}table.insert(self.arm_attrList_giftAddAll,t)end
end end end end local calculateGoldGift=function(items)for _,item in ipairs(items)do for level,id in ipairsByKey(item.giftMap_gold)
do if(item.gold_rank>=level)then local gift=g.databaseManager.herogiftReader:getRowById(id)if(gift["add_all_attri_type"]
and gift["add_all_attri"])then local attrs={}for _,v in ipairs(gift["add_all_attri"])do attrs[v[1]]=v[2]end local t={[
"type"]=gift["add_all_attri_type"],["attrs"]=attrs}table.insert(self.arm_attrList_giftAddAll,t)end end end end end local
calculateDarkGoldGift=function(items)for _,item in ipairs(items)do for level,id in ipairsByKey(item.giftMap_darkGold)do
if(item.darkGold_rank>=level)then local gift=g.databaseManager.herogiftReader:getRowById(id)if(gift["add_all_attri_type"]
and gift["add_all_attri"])then local attrs={}for _,v in ipairs(gift["add_all_attri"])do attrs[v[1]]=v[2]end local t={[
"type"]=gift["add_all_attri_type"],["attrs"]=attrs}table.insert(self.arm_attrList_giftAddAll,t)end end end end end local
awakes=self:getAllAwakes()for _,awake in ipairs(awakes)do for level,id in ipairsByKey(awake.giftMap_advanced)do if(awake.progress_level
>=level)then local gift=g.databaseManager.herogiftReader:getRowById(id)if(gift["add_all_attri_type"]and gift[
"add_all_attri"])then local attrs={}for _,v in ipairs(gift["add_all_attri"])do attrs[v[1]]=v[2]end local t={["type"]=
gift["add_all_attri_type"],["attrs"]=attrs}table.insert(self.arm_attrList_giftAddAll,t)end end end end local
calculatePurpleGoldGift=function(items)for _,item in ipairs(items)do for level,id in ipairsByKey(item.giftMap_purpleGold)
do if(item.purpleGold_rank>=level)then local gift=g.databaseManager.herogiftReader:getRowById(id)if(gift[
"add_all_attri_type"]and gift["add_all_attri"])then local attrs={}for _,v in ipairs(gift["add_all_attri"])do attrs[v[1]]
=v[2]end local t={["type"]=gift["add_all_attri_type"],["attrs"]=attrs}table.insert(self.arm_attrList_giftAddAll,t)end
end end end end local calculateColorGoldGift=function(items)for _,item in ipairs(items)do for level,id in ipairsByKey(
item.giftMap_colorGold)do local gift=g.databaseManager.herogiftReader:getRowById(id)if(gift["add_all_attri_type"]and
gift["add_all_attri"])then local attrs={}for _,v in ipairs(gift["add_all_attri"])do attrs[v[1]]=v[2]end local t={["type"]
=gift["add_all_attri_type"],["attrs"]=attrs}table.insert(self.arm_attrList_giftAddAll,t)end end end end local
calculateTrayGoldGift=function(items)for _,item in ipairs(items)do for level,id in ipairsByKey(item.giftMap_trayGold)do
local gift=g.databaseManager.herogiftReader:getRowById(id)if(gift["add_all_attri_type"]and gift["add_all_attri"])then
local attrs={}for _,v in ipairs(gift["add_all_attri"])do attrs[v[1]]=v[2]end local t={["type"]=gift["add_all_attri_type"],[
"attrs"]=attrs}table.insert(self.arm_attrList_giftAddAll,t)end end end end calculateGoldGift(awakes)
calculateDarkGoldGift(awakes)calculatePurpleGoldGift(awakes)calculateColorGoldGift(awakes)calculateTrayGoldGift(awakes)
local treasures=self:getAllTreasures()calculateGoldGift(treasures)calculateDarkGoldGift(treasures)
calculatePurpleGoldGift(treasures)calculateColorGoldGift(treasures)calculateTrayGoldGift(treasures)local arms=self:getAllArms()
calculateGoldGift(arms)calculateDarkGoldGift(arms)calculatePurpleGoldGift(arms)calculateColorGoldGift(arms)
calculateTrayGoldGift(arms)calculateGift(arms,"giftMap_star","star_rank")local godArms=self:getAllGodArms()calculateGift(
godArms,"giftMap_red","godArm_red_rank")calculateGift(godArms,"giftMap_gold","godArm_gold_rank")calculateDarkGoldGift(
godArms)calculatePurpleGoldGift(godArms)calculateColorGoldGift(godArms)calculateTrayGoldGift(godArms)local pets=self:getAllPets()
calculateGoldGift(pets)calculateDarkGoldGift(pets)calculatePurpleGoldGift(pets)calculateColorGoldGift(pets)
calculateTrayGoldGift(pets)local bingFus=self:getAllBingFus()calculateGift(bingFus,"giftMap_progress","progress_level")
local calculateGiftBiggest=function(items,giftMap_key,level_key)for _,item in pairs(items)do local max=-1 for level,id
in ipairsByKey(item[giftMap_key])do if(item[level_key]>=level and level>max)then max=level end end local id=item[
giftMap_key][max]if id then local gift=g.databaseManager.herogiftReader:getRowById(id)if(gift["add_all_attri_type"]and
gift["add_all_attri"])then local attrs={}for _,v in ipairs(gift["add_all_attri"])do attrs[v[1]]=v[2]end local t={["type"]
=gift["add_all_attri_type"],["attrs"]=attrs}table.insert(self.arm_attrList_giftAddAll,t)end end end end local bingShus=
self:getAllBingShus()calculateGift(bingShus,"giftMap_progress2","progress_rank")local jobSkills=self:getAllJobSkills()
calculateGift(jobSkills,"giftMap_reinforce","reinforce_level")end function getArmGoldAttrAddAll(self,key)if(self.attr_ArmGold_addall
==nil)then self:calculateArmGoldAttrAddAll()end return self.attr_ArmGold_addall[key]or 0 end function
getArmDarkGoldAttrAddAll(self,key)if(self.attr_ArmDarkGold_addall==nil)then self:calculateArmDarkGoldAttrAddAll()end
return self.attr_ArmDarkGold_addall[key]or 0 end function getArmPurpleGoldAttrAddAll(self,key)if(self.attr_ArmPurpleGold_addall
==nil)then self:calculateArmPurpleGoldAttrAddAll()end return self.attr_ArmPurpleGold_addall[key]or 0 end function
getArmPurpleGoldSuitAttrAddAll(self,key)if(self.attr_ArmPurpleGoldSuit_addall==nil)then self:calculateArmPurpleGoldSuitAttrAddAll()
end return self.attr_ArmPurpleGoldSuit_addall[key]or 0 end function getArmColorGoldAttrAddAll(self,key)if(self.attr_ArmColorGold_addall
==nil)then self:calculateArmColorGoldAttrAddAll()end return self.attr_ArmColorGold_addall[key]or 0 end function
getArmTrayGoldAttrAddAll(self,key)if(self.attr_ArmTrayGold_addall==nil)then self:calculateArmTrayGoldAttrAddAll()end
return self.attr_ArmTrayGold_addall[key]or 0 end function getBingShuProgressAttrAddAll(self,key)if(self.attr_BingShuProgress_addall
==nil)then self:calculateBingShuProgressAttrAddAll()end return self.attr_BingShuProgress_addall[key]or 0 end function
getFurnaceAttrAddAll(self,key)if(self.attr_Furnace_addall==nil)then self:calculateFurnaceAttrAddAll()end return self.attr_Furnace_addall[
key]or 0 end function getSoulStoneAttrAddAll(self,key)if(self.attr_soulStone_addall==nil)then self:calculateSoulStoneAttrAddAll()
end return self.attr_soulStone_addall[key]or 0 end function getSoulJadeAttrAddAll(self,key)if(self.attr_soulJade_addall
==nil)then self:calculateSoulJadeAttrAddAll()end return self.attr_soulJade_addall[key]or 0 end function
calculateArmGoldAttrAddAll(self)self.attr_ArmGold_addall={}for index,armInfo in ipairs(self["arming"])do local map=
armInfo:getGoldAttrAllMap()for k,v in pairs(map)do self.attr_ArmGold_addall[k]=(self.attr_ArmGold_addall[k]or 0)+v end
end end function calculateArmDarkGoldAttrAddAll(self)self.attr_ArmDarkGold_addall={}for index,armInfo in ipairs(self[
"arming"])do local map=armInfo:getDarkGoldAttrAllMap()for k,v in pairs(map)do self.attr_ArmDarkGold_addall[k]=(self.attr_ArmDarkGold_addall[
k]or 0)+v end end end function calculateArmPurpleGoldAttrAddAll(self)self.attr_ArmPurpleGold_addall={}for index,armInfo
in ipairs(self["arming"])do local map=armInfo:getPurpleGoldAttrAllMap()for k,v in pairs(map)do self.attr_ArmPurpleGold_addall[
k]=(self.attr_ArmPurpleGold_addall[k]or 0)+v end end end function calculateArmPurpleGoldSuitAttrAddAll(self)self.attr_ArmPurpleGoldSuit_addall
={}for index,armInfo in ipairs(self["arming"])do local map=armInfo:getPurpleGoldSuitAttrAllMap()for k,v in pairs(map)do
self.attr_ArmPurpleGoldSuit_addall[k]=(self.attr_ArmPurpleGoldSuit_addall[k]or 0)+v end end end function
calculateArmColorGoldAttrAddAll(self)self.attr_ArmColorGold_addall={}for index,armInfo in ipairs(self["arming"])do local
map=armInfo:getColorGoldAttrAllMap()for k,v in pairs(map)do self.attr_ArmColorGold_addall[k]=(self.attr_ArmColorGold_addall[
k]or 0)+v end end end function calculateArmTrayGoldAttrAddAll(self)self.attr_ArmTrayGold_addall={}for index,armInfo in
ipairs(self["arming"])do local map=armInfo:getTrayGoldAttrAllMap()for k,v in pairs(map)do self.attr_ArmTrayGold_addall[k]
=(self.attr_ArmTrayGold_addall[k]or 0)+v end end end function calculateBingShuProgressAttrAddAll(self)self.attr_BingShuProgress_addall
={}for index,info in ipairs(self["bingShu"])do local map=info:getProgressAttrAllMap()for k,v in pairs(map)do self.attr_BingShuProgress_addall[
v[1]]=(self.attr_BingShuProgress_addall[v[1]]or 0)+v[2]end end end function calculateFurnaceAttrAddAll(self)self.attr_Furnace_addall
={}for _,furnace in pairs(g.mainData_TM.furnaceData.furnaceMap)do assert(false)for k,v in pairs(furnace.attrMap)do self.attr_Furnace_addall[
k]=(self.attr_Furnace_addall[k]or 0)+v end for k,v in pairs(furnace.attrSuperMap)do self.attr_Furnace_addall[k]=(self.attr_Furnace_addall[
k]or 0)+v end end end function calculateSoulStoneAttrAddAll(self)self.attr_soulStone_addall={}for _,soulStoneItem in
pairs(self:getAllSoulStone())do for k,v in pairs(soulStoneItem.attrAllMap)do self.attr_soulStone_addall[k]=(self.attr_soulStone_addall[
k]or 0)+v end end local attrAllMap=self:_getCalculateAttrSoulPowGift()for k,v in pairs(attrAllMap)do self.attr_soulStone_addall[
k]=(self.attr_soulStone_addall[k]or 0)+v end end function _getCalculateAttrSoulPowGift(self)local attrAllMap={}local
_soulgiftAll=self:getSoulPowGift()local _curSoulPow=self:getAllSoulStoneSoulPow()for i,v in ipairs(_soulgiftAll)do local
giftDb=g.databaseManager.hunshiSoulGiftReader:getRowById(v)local giftId=giftDb.gift local record=g.databaseManager.herogiftReader:getRowById(
giftId)if(_curSoulPow>=giftDb["hunli_num"]and record["attri_ids"]and#record["attri_ids"]>0)then for _,v in ipairs(record[
"attri_ids"])do attrAllMap[v[1]]=(attrAllMap[v[1]]or 0)+v[2]end end end return attrAllMap end function
calculateSoulJadeAttrAddAll(self)self.attr_soulJade_addall={}for _,soulStoneItem in pairs(self:getAllSoulJade())do for k,
v in pairs(soulStoneItem.attrAllMap)do self.attr_soulJade_addall[k]=(self.attr_soulJade_addall[k]or 0)+v end end local
attrAllMap=self:_getCalculateAttrSoulJadePowGift()for k,v in pairs(attrAllMap)do self.attr_soulJade_addall[k]=(self.attr_soulJade_addall[
k]or 0)+v end end function _getCalculateAttrSoulJadePowGift(self)local attrAllMap={}local _soulgiftAll=self:getSoulJadePowGift()
local _curSoulPow=self:getAllSoulJadeSoulPow()for i,v in ipairs(_soulgiftAll)do local giftDb=g.databaseManager.hunyuSoulGiftReader:getRowById(
v)local giftId=giftDb.gift local record=g.databaseManager.herogiftReader:getRowById(giftId)if(_curSoulPow>=giftDb[
"hunli_num"]and record["attri_ids"]and#record["attri_ids"]>0)then for _,v in ipairs(record["attri_ids"])do attrAllMap[v[
1]]=(attrAllMap[v[1]]or 0)+v[2]end end end return attrAllMap end function clearBingShuProgressAttrAddAll(self)self.attr_BingShuProgress_addall
=nil end function clearArmGoldAttrAddAll(self)self.attr_ArmGold_addall=nil end function clearArmDarkGoldAttrAddAll(self)
self.attr_ArmDarkGold_addall=nil end function clearArmPurpleGoldAttrAddAll(self)self.attr_ArmPurpleGold_addall=nil end
function clearArmColorGoldAttrAddAll(self)self.attr_ArmColorGold_addall=nil end function clearArmTrayGoldAttrAddAll(self)
self.attr_ArmTrayGold_addall=nil end function clearArmPurpleGoldSuitAttrAddAll(self)self.attr_ArmPurpleGoldSuit_addall=
nil end function clearArmColorGoldSuitAttrAddAll(self)self.attr_ArmColorGoldSuit_addall=nil end function
clearArmTrayGoldSuitAttrAddAll(self)self.attr_ArmTrayGoldSuit_addall=nil end function clearFurnaceAttrAddAll(self)self.attr_Furnace_addall
=nil end function clearSoulStoneAttrAddAll(self)self.attr_soulStone_addall=nil end function clearSoulJadeAttrAddAll(self)
self.attr_soulJade_addall=nil end function getHeroGoldAttrAddAll(self,key)if(self.attr_heroGold_addall==nil)then self:calculateHeroGoldAttrAddAll()
end return self.attr_heroGold_addall[key]or 0 end function getHeroDarkGoldAttrAddAll(self,key)if(self.attr_heroDarkGold_addall
==nil)then self:calculateHeroDarkGoldAttrAddAll()end return self.attr_heroDarkGold_addall[key]or 0 end function
getHeroAuraAttrAddAll(self,key)if(self.attr_heroAura_addall==nil)then self:calculateHeroAuraAttrAddAll()end return self.attr_heroAura_addall[
key]or 0 end function getHeroPurpleGoldAttrAddAll(self,key)if(self.attr_heroPurpleGold_addall==nil)then self:calculateHeroPurpleGoldAttrAddAll()
end return self.attr_heroPurpleGold_addall[key]or 0 end function getHeroColorGoldAttrAddAll(self,key)if(self.attr_heroColorGold_addall
==nil)then self:calculateHeroColorGoldAttrAddAll()end return self.attr_heroColorGold_addall[key]or 0 end function
getHeroTrayGoldAttrAddAll(self,key)if(self.attr_heroTrayGold_addall==nil)then self:calculateHeroTrayGoldAttrAddAll()end
return self.attr_heroTrayGold_addall[key]or 0 end function getHeroGildGoldAttrAddAll(self,key)if(self.attr_heroGildGold_addall
==nil)then self:calculateHeroGildGoldAttrAddAll()end return self.attr_heroGildGold_addall[key]or 0 end function
calculateHeroGoldAttrAddAll(self)self.attr_heroGold_addall={}local list_heroInfo=self:getAllHeroInfo()for _,heroInfo in
ipairs(list_heroInfo)do for k,v in pairs(heroInfo["heroAttrInfo"]:getGoldAttrAllMap())do self.attr_heroGold_addall[k]=(
self.attr_heroGold_addall[k]or 0)+v end end end function calculateHeroDarkGoldAttrAddAll(self)self.attr_heroDarkGold_addall
={}local list_heroInfo=self:getAllHeroInfo()for _,heroInfo in ipairs(list_heroInfo)do for k,v in pairs(heroInfo[
"heroAttrInfo"]:getDarkGoldAttrAllMap())do self.attr_heroDarkGold_addall[k]=(self.attr_heroDarkGold_addall[k]or 0)+v end
end end function calculateHeroAuraAttrAddAll(self)self.attr_heroAura_addall={}local list_heroInfo=self:getAllHeroInfo()
for _,heroInfo in ipairs(list_heroInfo)do for k,v in pairs(heroInfo["heroAttrInfo"]:getAuraAttrAllMap())do self.attr_heroAura_addall[
k]=(self.attr_heroAura_addall[k]or 0)+v end end end function calculateHeroPurpleGoldAttrAddAll(self)self.attr_heroPurpleGold_addall
={}local list_heroInfo=self:getAllHeroInfo()for _,heroInfo in ipairs(list_heroInfo)do for k,v in pairs(heroInfo[
"heroAttrInfo"]:getPurpleGoldAttrAllMap())do self.attr_heroPurpleGold_addall[k]=(self.attr_heroPurpleGold_addall[k]or 0)
+v end end end function calculateHeroColorGoldAttrAddAll(self)self.attr_heroColorGold_addall={}local list_heroInfo=self:getAllHeroInfo()
for _,heroInfo in ipairs(list_heroInfo)do for k,v in pairs(heroInfo["heroAttrInfo"]:getColorGoldAttrAllMap())do self.attr_heroColorGold_addall[
k]=(self.attr_heroColorGold_addall[k]or 0)+v end end end function calculateHeroTrayGoldAttrAddAll(self)self.attr_heroTrayGold_addall
={}local list_heroInfo=self:getAllHeroInfo()for _,heroInfo in ipairs(list_heroInfo)do for k,v in pairs(heroInfo[
"heroAttrInfo"]:getTrayGoldAttrAllMap())do self.attr_heroTrayGold_addall[k]=(self.attr_heroTrayGold_addall[k]or 0)+v end
end end function calculateHeroGildGoldAttrAddAll(self)self.attr_heroGildGold_addall={}local list_heroInfo=self:getAllHeroInfo()
for _,heroInfo in ipairs(list_heroInfo)do for k,v in pairs(heroInfo["heroAttrInfo"]:getGildGoldAttrAllMap())do self.attr_heroGildGold_addall[
k]=(self.attr_heroGildGold_addall[k]or 0)+v end end end function clearHeroGoldAttrAddAll(self)self.attr_heroGold_addall=
nil end function clearHeroDarkGoldAttrAddAll(self)self.attr_heroDarkGold_addall=nil end function clearHeroAuraAttrAddAll(
self)self.attr_heroAura_addall=nil end function clearHeroPurpleGoldAttrAddAll(self)self.attr_heroPurpleGold_addall=nil
end function clearHeroColorGoldAttrAddAll(self)self.attr_heroColorGold_addall=nil end function
clearHeroTrayGoldAttrAddAll(self)self.attr_heroTrayGold_addall=nil end function clearHeroGildGoldAttrAddAll(self)self.attr_heroGildGold_addall
=nil end function updateUnionMap(self)self.unionMap={}self.htidMap_pos={}self.htidMap_partner={}self.htidMap_buddy={}
self.union_need_hero_map={}self.union_need_arm_map={}self.need_awake_map={}local heroInfo=nil for _,hid in pairs(self.position)
do heroInfo=g.mainData_TM.herosData:getHeroInfo(hid)if(heroInfo)then self.unionMap[heroInfo["htid"]]=true self.unionMap[
heroInfo["record"]["prototype"]]=true self.htidMap_pos[heroInfo["htid"]]=true self.htidMap_pos[heroInfo["record"][
"prototype"]]=true for id,_ in pairs(heroInfo["unionInfo"]["union_hero_map"])do if(id~=heroInfo["htid"])then self.union_need_hero_map[
id]=true end end for id,_ in pairs(heroInfo["unionInfo"]["union_arm_map"])do self.union_need_arm_map[id]=true end for _,
id in pairs(heroInfo["record"]["awake_arm"])do self.need_awake_map[id]=true end end end for _,hid in pairs(self.partner)
do heroInfo=g.mainData_TM.herosData:getHeroInfo(hid)if(heroInfo)then self.unionMap[heroInfo["htid"]]=true self.unionMap[
heroInfo["record"]["prototype"]]=true self.htidMap_partner[heroInfo["htid"]]=true end end for _,hid in pairs(self.buddy)
do heroInfo=g.mainData_TM.herosData:getHeroInfo(hid)if(heroInfo)then self.unionMap[heroInfo["htid"]]=true self.unionMap[
heroInfo["record"]["prototype"]]=true self.htidMap_buddy[heroInfo["htid"]]=true end end end function updateArmUnionMap(
self,index)if(self.armUnionMap==nil)then self.armUnionMap={}end local armInfo=self["arming"][index]self.armUnionMap[
index]=armInfo:getTidArmMap()end function updateUnionState(self)local list={}for pos,hid in pairs(self["position"])do
local heroInfo=g.mainData_TM.herosData:getHeroInfo(hid)local t=heroInfo.unionInfo:updateHeroUnionState()heroInfo.heroAttrInfo:setCalculateFlag()
for _,info in ipairs(t)do table.insert(list,info)end end for pos,hid in pairs(self["buddy"])do local heroInfo=g.mainData_TM.herosData:getHeroInfo(
hid)if(heroInfo)then local t=heroInfo.unionInfo:updateHeroUnionState()heroInfo.heroAttrInfo:setCalculateFlag()end end
return list end function updateAuraState(self)local list={}for pos,hid in pairs(self["position"])do local heroInfo=g.mainData_TM.herosData:getHeroInfo(
hid)local t=heroInfo:getAuraInfo()heroInfo.heroAttrInfo:setCalculateFlag()for _,auraId in ipairs(t)do table.insert(list,
auraId)end end return list end function updateState(self)for pos,hid in pairs(self["position"])do local heroInfo=g.mainData_TM.herosData:getHeroInfo(
hid)heroInfo.heroAttrInfo:setCalculateFlag()end end function updateArmUnionState(self,pos)self:updateArmUnionMap(pos)
local heroInfo=self:getHeroInfo(pos)local list=heroInfo.unionInfo:updateArmUnionState()heroInfo.heroAttrInfo:setCalculateFlag()
return list end function getHtidList(self)local prototype_list_formation={}local prototype_list_partner={}local
htid_list={}for pos,hid in pairs(self["position"])do local heroInfo=g.mainData_TM.herosData:getHeroInfo(hid)
prototype_list_formation[pos]=heroInfo["record"]["prototype"]htid_list[pos]=heroInfo["record"]["id"]end for pos,hid in
pairs(self["partner"])do local heroInfo=g.mainData_TM.herosData:getHeroInfo(hid)if(heroInfo)then prototype_list_partner[
pos]=heroInfo["record"]["prototype"]end end return prototype_list_formation,prototype_list_partner,htid_list end
function getHeroInfoByPrototype(self,prototype)for pos,hid in pairs(self["position"])do local heroInfo=g.mainData_TM.herosData:getHeroInfo(
hid)if(heroInfo and heroInfo["record"]["prototype"]==prototype)then return heroInfo end end end function getPrototypeMap(
self)local tb={}for pos,hid in pairs(self["position"])do local heroInfo=g.mainData_TM.herosData:getHeroInfo(hid)if
heroInfo then local prototype=heroInfo["record"]["prototype"]tb[prototype]=true end end return tb end function
getAllHeroInfo(self)local temp={}for index=1,HeroConst.FORMATION_HERO_MAX do local heroInfo=self:getHeroInfo(index)if(
heroInfo)then table.insert(temp,heroInfo)end end return temp end function getCountryByFormation(self)local countryMap=
self:getCountryMap()local _map={}for countryId,num in pairs(countryMap)do if _map[num]==nil then _map[num]=countryId
else if _map[num]>countryId then _map[num]=countryId end end end local _data={}for num,id in pairs(_map)do table.insert(
_data,{id=id,num=num})end table.sort(_data,function(target1,target2)if target1.num~=target2.num then return target1.num>
target2.num end end)if _data[1]then return _data[1].id else return-1 end end function getAllPartnerHeroInfo(self)local
temp={}for pos,hid in pairs(self["partner"])do local heroInfo=g.mainData_TM.herosData:getHeroInfo(hid)if(heroInfo)then
table.insert(temp,heroInfo)end end return temp end function getAllBuddyHeroInfo(self)local temp={}for pos,hid in pairs(
self["buddy"])do local heroInfo=g.mainData_TM.herosData:getHeroInfo(hid)if(heroInfo)then table.insert(temp,heroInfo)end
end return temp end function onHeroTitleChange(self,prototype)local bChange=false for i=1,3 do local hid=self.buddy[i]if
hid and hid~=0 then local heroInfo=g.mainData_TM.herosData:getHeroInfo(hid)if prototype==heroInfo.record.prototype then
bChange=true break end end end if bChange then self:setAttrBuddyAddAllCalculateFlag()end end function getHeroInfo(self,
pos)if not self.position then return nil end local hid=self.position[pos]if(hid==nil)then return nil end local heroInfo=g.mainData_TM.herosData:getHeroInfo(hid)
return heroInfo end function getHeroNum(self)if not self.position then return 0 end local num=0 for _,hid in pairs(self.position)do if(hid~=0)then num=num+1
end end return num end function getPartnerNum(self)if not self.partner then return 0 end local num=0 for _,hid in pairs(self.partner)do if(hid~=0)then num=num
+1 end end return num end function getPartnerHeroInfo(self,pos)if not self.partner then return nil end local hid=self.partner[pos]if(hid==nil or hid==0)then return nil end
local heroInfo=g.mainData_TM.herosData:getHeroInfo(hid)return heroInfo end function getBuddyHeroInfo(self,pos)if not self.buddy then return nil end local hid=
self.buddy[pos]if(hid==nil or hid==0)then return nil end local heroInfo=g.mainData_TM.herosData:getHeroInfo(hid)return heroInfo end
function getArmInfo(self,index)local armInfo=self.arming[index]return armInfo end function getSpiritInfo(self,index)
local spiritInfo=self.spirit[index]return spiritInfo end function getYanWuInfo(self,index)local yanWuInfo=self.yanWu[
index]return yanWuInfo end function getBrochureInfo(self,index)local brochureInfo=self.brochure[index]return
brochureInfo end function getBingFuInfo(self,index)return self.bingfu[index]end function getBingShuInfo(self,index)
return self.bingShu[index]end function getJobSkillInfo(self,index)return self.jobSkill[index]end function
getSoulSkillInfo(self,index)local soulSkillInfo=self.soulSkill[index]return soulSkillInfo end function getSoulStoneInfo(
self,index)local soulStoneInfo=self.soulStone[index]return soulStoneInfo end function getSoulJadeInfo(self,index)local
soulJadeInfo=self.soulJade[index]return soulJadeInfo end function swapHeroPosition(self,pos1,pos2)local heroInfo1=self:getHeroInfo(
pos1)local heroInfo2=self:getHeroInfo(pos2)self:checkSwapSoulStone(heroInfo1,heroInfo2)heroInfo1:unbindFormationPos()
heroInfo2:unbindFormationPos()local hid1,hid2=heroInfo1["hid"],heroInfo2["hid"]self.position[pos1]=hid2 self.position[
pos2]=hid1 heroInfo1:bindFormationPos(pos2)heroInfo2:bindFormationPos(pos1)self:updateUnionMap()local union_list=self:updateUnionState()
self:calculateAttrGiftAddAll()self:clearHeroGoldAttrAddAll()self:clearHeroDarkGoldAttrAddAll()self:clearHeroPurpleGoldAttrAddAll()
self:clearHeroColorGoldAttrAddAll()self:clearHeroTrayGoldAttrAddAll()self:clearHeroGildGoldAttrAddAll()self:clearHeroAuraAttrAddAll()
return union_list end function checkSwapSoulStone(self,heroInfo1,heroInfo2)local soulStone1=heroInfo1:getSoulStoneInfo()
local soulStone2=heroInfo2:getSoulStoneInfo()local soulItem1=soulStone1:getItem(1)local soulItem2=soulStone2:getItem(1)
if(not soulItem1 and not soulItem2)or(soulItem1 and soulItem2)then return end if soulStone1 then local canAdd=require(
"game.modules.heroSoulStone.SoulStoneProxy"):ins():checkCanAddSoulStone(heroInfo2.htid)or false if not canAdd then
soulStone1:removeAllItem()end end if soulStone2 then local canAdd=require("game.modules.heroSoulStone.SoulStoneProxy"):ins():checkCanAddSoulStone(
heroInfo1.htid)or false if not canAdd then soulStone2:removeAllItem()end end end function setHero2Position(self,pos,hid)
local heroInfo_old=self:getHeroInfo(pos)if(heroInfo_old)then heroInfo_old:unbindFormationPos()end self.position[pos]=hid
if(hid)then local heroInfo=g.mainData_TM.herosData:getHeroInfo(hid)heroInfo:bindFormationPos(pos)end g.mainData_TM.heroFormationData:getMoraleCalculateData():setRedDirty()
self:updateUnionMap()local union_list=self:updateUnionState()self:calculateAttrGiftAddAll()self:clearHeroGoldAttrAddAll()
self:clearHeroDarkGoldAttrAddAll()self:clearHeroPurpleGoldAttrAddAll()self:clearHeroColorGoldAttrAddAll()self:clearHeroTrayGoldAttrAddAll()
self:clearHeroGildGoldAttrAddAll()self:clearHeroAuraAttrAddAll()return union_list end function setPartner2Position(self,
pos,hid)local heroInfo_old=self:getPartnerHeroInfo(pos)if(heroInfo_old)then heroInfo_old:unbindPartnerPos()end self.partner[
pos]=hid local heroInfo=g.mainData_TM.herosData:getHeroInfo(hid)if(heroInfo)then heroInfo:bindPartnerPos(pos)end self:updateUnionMap()
self:setEncourageInfoCalculateFlag()local union_list=self:updateUnionState()return union_list end function
clearAllPareters(self)local new_partner={}for pos,hid in pairs(self.partner)do local heroInfo=g.mainData_TM.herosData:getHeroInfo(
hid)if heroInfo then heroInfo:unbindPartnerPos()end new_partner[pos]=0 end self.partner=new_partner self:updateUnionMap()
self:setEncourageInfoCalculateFlag()local union_list=self:updateUnionState()return union_list end function
setBuddy2Position(self,pos,hid)local heroInfo_old=self:getBuddyHeroInfo(pos)if(heroInfo_old)then heroInfo_old:unbindBuddyPos()
heroInfo_old.heroAttrInfo:setCalculateFlag()end self.buddy[pos]=hid local heroInfo=g.mainData_TM.herosData:getHeroInfo(
hid)if(heroInfo)then heroInfo:bindBuddyPos(pos)end self:updateUnionMap()self:calculateAttrBuddyAddAll()local union_list=
self:updateUnionState()return union_list end function isFormationHaveArm(self)for index,armInfo in ipairs(self["arming"])
do for type=1,7 do local arm=armInfo["armingDetail"][tostring(type)]if(arm)then return true end end end return false end
function getArms(self,type)local t={}for index,armInfo in ipairs(self["arming"])do local arm=armInfo["armingDetail"][
tostring(type)]if(arm)then table.insert(t,arm)end end return t end function getAllArms(self)local t={}for index,armInfo
in ipairs(self["arming"])do for type=1,4 do local arm=armInfo["armingDetail"][tostring(type)]if(arm)then table.insert(t,
arm)end end end return t end function getAllTreasures(self)local t={}for index,armInfo in ipairs(self["arming"])do for
type=5,6 do local arm=armInfo["armingDetail"][tostring(type)]if(arm)then table.insert(t,arm)end end end return t end
function getAllAwakes(self)local t={}for index,armInfo in ipairs(self["arming"])do local arm=armInfo["armingDetail"][
tostring(7)]if(arm)then table.insert(t,arm)end end return t end function getAllPets(self)local t={}for index,armInfo in
ipairs(self["arming"])do local arm=armInfo["armingDetail"][tostring(8)]if(arm)then table.insert(t,arm)end end return t
end function getAllGodArms(self)local t={}for index,armInfo in ipairs(self["arming"])do local arm=armInfo["armingDetail"][
tostring(9)]if(arm)then table.insert(t,arm)end end return t end function getAllYanWu(self)local t={}local md=(self._mainData
and self:_mainData())or g.mainData local yn=(md and md.userdata and md.userdata.currentConfig and md.userdata.currentConfig[
"yanwu_num"])or 8 for index,yanWuInfo in ipairs(self["yanWu"])do for pos=1,yn do local item=yanWuInfo:getItem(pos)if(
item)then table.insert(t,item)end end end return t end function getAllYanWuSoul(self)local t={}local md=(self._mainData
and self:_mainData())or g.mainData local yn=(md and md.userdata and md.userdata.currentConfig and md.userdata.currentConfig[
"yanwu_num"])or 8 for index,yanWuInfo in ipairs(self["yanWu"])do for pos=1,yn do local item=yanWuInfo:getItem(pos)if(
item)then for pos,yanWuSoulItem in pairs(item.yanwu_soul_slot_map or{})do table.insert(t,yanWuSoulItem)end end end end
return t end function getAllSoulJade(self)local t={}for index,soulJadeInfo in ipairs(self["soulJade"])do local item=
soulJadeInfo:getItem(1)if(item)then table.insert(t,item)end end return t end function getAllSoulStone(self)local t={}for
index,soulStoneInfo in ipairs(self["soulStone"])do local item=soulStoneInfo:getItem(1)if(item)then table.insert(t,item)
end end return t end function getAllSoulStoneSoulPow(self)return self["soulPower"]end function getAllSoulJadeSoulPow(
self)return self["soulJadeQi"]end function getSoulPowGift(self)return self["soulPowerGift"]or{}end function
getSoulJadePowGift(self)return self["soulJadeQiGift"]or{}end function addSoulJadePowGift(self,giftId)self[
"soulJadeQiGift"][#self["soulJadeQiGift"]+1]=giftId end function calSoulPow(self,soulPow,newSoulPow)local socre=self[
"soulPower"]-soulPow+newSoulPow self["soulPower"]=math.max(socre,0)end function calSoulJadePow(self,soulPow,newSoulPow)
local socre=self["soulJadeQi"]-soulPow+newSoulPow self["soulJadeQi"]=math.max(socre,0)end function addSoulPowGift(self,
giftId)self["soulPowerGift"][#self["soulPowerGift"]+1]=giftId end function getAllSpirits(self)local t={}for index,
spiritInfo in ipairs(self["spirit"])do local sn=(g.mainData_TM and g.mainData_TM.userdata and g.mainData_TM.userdata.currentConfig
and g.mainData_TM.userdata.currentConfig["spirit_open_num"])or 8 for pos=1,sn do local item=spiritInfo:getItem(pos)if(
item)then table.insert(t,item)end end end return t end function getAllBingFus(self)local t={}for pos,info in ipairs(self[
"bingfu"])do table.insert(t,info:getItem(pos))end return t end function getAllBingShus(self)local t={}for pos,info in
ipairs(self["bingShu"])do if info:getItem()then table.insert(t,info:getItem(pos))end end return t end function
getAllJobSkills(self)local t={}for pos,info in ipairs(self["jobSkill"])do if info:getItem()then table.insert(t,info:getItem(
pos))end end return t end function getAllBrochures(self)local t={}for index,info in ipairs(self["brochure"])do for _,
item in pairs(info.brochureDetail)do table.insert(t,item)end end return t end function getAllSoulSkills(self)local t={}
for index,info in ipairs(self["soulSkill"])do for _,item in pairs(info.soulSkillDetail)do table.insert(t,item)end end
return t end function isformationHaveHtid(self,htid)return self.unionMap[htid]or false end function addExp2Heros(self,
exp,isExceptMajorHero)local major=nil if isExceptMajorHero==true then major=g.mainData_TM.herosData:getMajorHeroInfo()
end for index,_ in pairs(self.position)do local heroInfo=self:getHeroInfo(index)if(heroInfo)then if heroInfo~=major then
heroInfo:addExp(exp)end end end end function addExp2MajorHero(self,exp)local heroInfo=g.mainData_TM.herosData:getMajorHeroInfo()
heroInfo:addExp(exp)end function getHeroListExceptMajor(self)local major=g.mainData_TM.herosData:getMajorHeroInfo()local
temp={}for index,hid in pairs(self.position)do if hid and hid~=major["hid"]then temp[index]=hid end end return temp end
function getCountryMap(self)local temp={}for index,hid in pairs(self.position)do if hid then local heroInfo=g.mainData_TM.herosData:getHeroInfo(
hid)local country_id=heroInfo["record"]["country"]if(country_id)then local num=temp[country_id]or 0 temp[country_id]=num
+1 end end end return temp end function isHtidOnFormation(self,htid)return self.htidMap_pos and self.htidMap_pos[htid]end function
isHtidOnPartner(self,htid)return self.htidMap_partner and self.htidMap_partner[htid]end function isHtidOnBuddy(self,htid)return self.htidMap_buddy and self.htidMap_buddy[
htid]end function getFc(self)return AttrCalculateUtil:getTotalFc()end function isHaveBuddyToOn(self)if(self:isBuddyFull()
==false)then for hid,heroInfo in pairs(g.mainData_TM.herosData.heroInfoMap)do if(self.unionMap[heroInfo["record"][
"prototype"]]==nil)then return true end end end return false end function isBuddyFull(self)for index,hid in ipairs(self.buddy)
do if(hid==0)then return false end end return true end function isHaveBuddyToOpen(self)local reader=g.databaseManager.buddyReader
local ids=reader:getAllIds()local proxy=require("game.game_TM.modules_TM.formation.FormationProxy"):ins()for k,v in
ipairs(ids)do local record=reader:getRowById(v)local pre=record.pre_id and self.buddy[record.pre_id]or not record.pre_id
if not self.buddy[v]and pre then return proxy:checkCanOpenBuddy(v,true)end end return false end function
isHavePartnerToOn(self)if(self:isPartnerFull()==false)then for hid,heroInfo in pairs(g.mainData_TM.herosData.heroInfoMap)
do if(self.unionMap[heroInfo["record"]["prototype"]]==nil)then return true end end end if(FormationUtil:isCanOpenUnion())
then return true end return false end function isPartnerFull(self)for index,hid in ipairs(self.partner)do if(hid==0)then
local openLevel=g.mainData_TM.userdata.hero_partner_map[index]if(g.mainData_TM.userdata.level>=openLevel)then return
false end end end return true end function getPartnerOpenNum(self)return g.mainData_TM.userdata.hero_partner_num end
function isHavePositionToOn(self)if(self:getHeroNum()>=self:getPositionOpenNum())then return false end return true end
function getPositionOpenNum(self)return g.mainData_TM.userdata.hero_position_num end function getTalkUnionMap(self)local
temp={}local posMap={}local htidMap={}for pos,hid in pairs(self.position)do local heroInfo=g.mainData_TM.herosData:getHeroInfo(
hid)if(heroInfo)then htidMap[heroInfo["htid"]]=true posMap[heroInfo["htid"]]=pos end end for _,hid in pairs(self.position)
do local heroInfo=g.mainData_TM.herosData:getHeroInfo(hid)if(heroInfo)then local unionInfo=heroInfo:getUnionInfo()for
index,data in ipairs(unionInfo.union_hero_list)do local state=HeroUtil:getHeroUnionState(data["record"],htidMap)if(state)
then temp[data["record"]["id"]]=true end end end end return temp,posMap end function isHaveHero(self,htid)return self.htidMap_pos and self.htidMap_pos[
htid]end function isHaveBrochure(self,tid)for _,info in ipairs(self["brochure"])do if(info:isHaveTid(tid))then return
true end end return false end function isHaveBingFu(self,tid)for _,info in ipairs(self["bingfu"])do if(info:isHaveTid(
tid))then return true end end return false end function isHaveItem(self,tid)for index,map in pairs(self.armUnionMap)do
if(map[tid])then return true end end return false end function isHaveGodAnimal(self,tid)return self[
"protection_unionMap"][tid]or false end function isUnionNeedHero(self,htid)return self.union_need_hero_map[htid]end
function isUnionNeedArm(self,tid)return self.union_need_arm_map[tid]end function isNeedAwake(self,tid)return self.need_awake_map[
tid]end function isFormationPosHaveArm(self,formationPos,tid)local map=g.mainData_TM.heroFormationData.armUnionMap[
formationPos]if(map[tid])then return true,map[tid]end return false end function getMinMasterLevelArmProgress(self)local
level=nil for index,armInfo in ipairs(self["arming"])do if(level==nil)then level=armInfo:getMasterLevelAPForJoss()else
level=math.min(level,armInfo:getMasterLevelAPForJoss())end end return level end function jossSetAllArmInfoCalculateFlag(
self)for index,armInfo in ipairs(self["arming"])do armInfo:setCalculateFlag()end end function
getAllOrangePetStarLevelSum(self)local num=0 for index,armInfo in ipairs(self["arming"])do local pet=armInfo:getArm(8)if(
pet and pet["dbItem"]["quality"]>=5)then num=num+pet["progress_level"]end end return num end function
getAllOrangeSpiritProgressLevelSum(self)local num=0 for index,info in ipairs(self["spirit"])do for pos,item in pairs(
info["spiritDetail"])do if(item["dbItem"]["quality"]>=5)then num=num+item["progress_level"]end end end return num end
function getAllOrangeGodItemUpgradeLevelSum(self)local num=0 for index,armInfo in ipairs(self["arming"])do local item=
armInfo:getArm(9)if(item and item["dbItem"]["quality"]>=5)then num=num+item["upgrade_level"]end end return num end
function getPositionRpState(self)local t=FormationUtil:getPositionRpState()for _,state in ipairs(t)do if(state==true)
then return state end end return false end function refreshGodAnimalRedP(self)local items=self.godAnimalData local
godAnimalProxy=require("game.modules.godAnimal.GodAnimalProxy"):ins()GodAnimalRedAndGoldUtil=require(
"game.modules.godAnimal.upRedAndGold.GodAnimalRedAndGoldUtil")for _,item in ipairs(items)do if godAnimalProxy:getCanLevelUp(
item)or godAnimalProxy:getCanStarUp(item)or godAnimalProxy:getCanProgress(item)then return true end end return false end
function refreshCounsellorRedP(self)if not g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_204)then
return false end local counsellorInfos=self.counsellor local CounsellorProxy=require(
"game.modules.counsellor.CounsellorProxy"):ins()local counsellorNumMax=g.mainData_TM.userdata.currentConfig.counsellor_hero_limit
for i=1,counsellorNumMax do if not counsellorInfos[i]or not counsellorInfos[i]:getCounsellorItem()then if next(g.mainData_TM.bagData.bagItemsData[
g.bagConsts.BAG_COUNSELLOR])then return true end end end for _,counsellorInfo in ipairs(counsellorInfos)do local
counsellorItem=counsellorInfo:getCounsellorItem()if counsellorItem then if CounsellorProxy:isCounsellorCanLevelUp(
counsellorItem)or counsellorItem:isCanUpStar()then return true end if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_207)
then local arms=counsellorInfo.arms for i=1,4 do local arm=arms[i]if arm then if arm:isCanUpLevel()or arm:isCanUpStar()
then return true end else if next(g.mainData_TM.bagData:getCounsellorArmsByType(i))then return true end end end end end
end return false end function initProtectionData(self,data)for index,info in ipairs(data)do if type(info)=="table"then
local item=g.itemFactory_TM:creatItem(info)item:setProtectionPos(index)self["protection_godanimal"][index]=item self[
"protection"][index]=0 self["protection_unionMap"][item:getPrototypeTid()]=true elseif type(info)=="number"then self[
"protection"][index]=info end end end function getProtection(self)return self["protection"]or{}end function
getProtectionGodAnimal(self)return self["protection_godanimal"]or{}end function getProtectionUnionMap(self)return self[
"protection_unionMap"]or{}end function setProtectionById(self,pos,id)if not self.protection then self.protection={}end
self.protection[pos]=id end function setProtectionGodAnimalById(self,pos,item)if not self["protection_godanimal"]then
self["protection_godanimal"]={}end local old_item=self["protection_godanimal"][pos]if old_item then local same=false
old_item:setProtectionPos(nil)local old_id=old_item:getPrototypeTid()for k,v in ipairs(self.godAnimalData)do local up_id
=v:getPrototypeTid()if old_id==up_id then same=true end end for cur_pos,cur_item in pairs(self["protection_godanimal"])
do if cur_pos~=pos then if cur_item:getPrototypeTid()==old_id then same=true end end end if not same then self[
"protection_unionMap"][old_id]=false end end self["protection_godanimal"][pos]=item local union_list={}if item then self[
"protection_unionMap"][item:getPrototypeTid()]=true item:setProtectionPos(pos)for k,v in ipairs(self.godAnimalData)do
local temp=v.unionInfo:updateUnionState()g.util:mergeTable(union_list,temp)end else end for k,v in ipairs(self.godAnimalData)
do v:_calculateUnionAttr()end self:setAttrProtectionCalculateFlag()return union_list end function
checkHasProtectionUnion(self,id)if not self.godAnimalData or not next(self.godAnimalData)then return end local map=self:getProtectionUnionMap()
if map[id]then return true end local lock_data=self:getProtection()local has_lock=false for id,info in pairs(lock_data)
do has_lock=true break end if not has_lock then return end for k,v in pairs(self.godAnimalData)do if v.unionInfo then
local map=v.unionInfo.union_map if map[id]then return true end end end return false end function onRpNodeRootChange(self,
isShow)sendNotification(g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst_TM.MAIN_MENU_ZHENRONG,isShow=
isShow})end function creatRpNode(self)self.rpNode_root=RpNode:new()self.rpNode_root:setRootChangeCallback(function(b)
self:onRpNodeRootChange(b)end)self.rpNode_arm=RpNode:new()self.rpNode_arm:setLeafCheckCallback(function()return self:getPositionRpState()
end)self.rpNode_root:addChild(self.rpNode_arm)self.rpNode_root:getState()end function getMoraleCalculateData(self)return
MoraleCalculateData:ins()end end end,true)_R("game/game_TM/gamedata_TM/HeroSkinData",function(...)module(...,_SC"BindableData",_PS)HeroSkinItem=_RS"item.HeroSkinItem"AttrConst=_RC"AttrConst"isInitPush=nil function ctor(a)super.ctor(a)a.skinMap=setmetatable({},{__index=function(_,k)local m=a:_ensureSkinMap()return rawget(m,k)end})a.skinMapNew={}a.attrMap={}a:regPush()end function _ensureSkinMap(a)if type(a.skinMap)~="table"or getmetatable(a.skinMap)~=nil or next(a.skinMap)==nil then a.skinMap=a:_initHeroSkin()end return a.skinMap end function methodName(a)return"tmHeroSkin.getAllHeroSkin"end function parseData(a,b)a.skinMap=a:_initHeroSkin()a.skinMapNew={}local c=toarray(b)for d,e in pairs(c)do if type(e)=="table"and e["skin_id"]and a.skinMap[e["skin_id"]]then a.skinMap[e["skin_id"]]:setData(e)end end a:checkRedPoint()if not a.isInitPush then a:regPush()end end function regPush(a)if a.isInitPush then return end local b=function(b)a:_ensureSkinMap()for c,d in pairs(b)do local sid=tonumber(c)if type(d)=="number"then sid=tonumber(d)end local e=sid and a.skinMap[sid]if not e and sid then local r=(g.databaseManager_TM or g.databaseManager).heroDressReader:getRowById(sid)if r and r.dress_type==4 then e=HeroSkinItem:new()e:setDBItem(r)a.skinMap[sid]=e end end if e then local wasAct=e.isActivate e:setActivate(true)if not wasAct then a.skinMapNew[sid]=true end if type(d)=="table"and d.num~=nil then e:setStarNum(d.num)end AudioEngine.playEffectByID(428)end end a:checkRedPoint()end (g.network_TM or g.network):ins():regPushCallback("re.tmHeroSkin.addSkin",b,true)a.isInitPush=true end function _initHeroSkin(a)local b={}local rdr=g.databaseManager_TM.heroDressReader local c=rdr:getAllIds()local seen={}for _,e in ipairs(c)do seen[e]=true local f=rdr:getRowById(e)if f and f.dress_type==4 then local h=HeroSkinItem:new()h:setDBItem(f)b[e]=h end end if g.databaseManager and g.databaseManager.heroDressReader then for _,e in ipairs(g.databaseManager.heroDressReader:getAllIds())do if not seen[e]then local f=g.databaseManager.heroDressReader:getRowById(e)if f and f.dress_type==4 then local h=HeroSkinItem:new()h:setDBItem(f)b[e]=h end end end end return b end function getSkinById(a,b)return a:_ensureSkinMap()[b]end function getSkins(a)return a:_ensureSkinMap()end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_246}
end _B(_M,"isFunctionOpen",267)function isOpen(a,b)do return false end if g.SDKUtil.getAppleReviewState()then return
false end if g.mainData_TM.userdata.level>=g.databaseManager.heroSkinConfigReader:getRowById(1).open_func and g.mainData_TM.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_246)then return true end if b then g.alertSuspend:showAlert(lang("translate_4260"))end return
false end function toString(a)return"HeroSkinData"end _B(_M,"checkIsNew",3938,"clearNewSkinInfo",3108)function
getSkinsNew(a)return a.skinMapNew end function getRedState(a)if not a:isOpen()then return false end if a:checkIsNew()>0
then return true end for b,c in pairs(a.skinMap or{})do if c.isActivate and c:isSkinCanLevelUp()then return true end end
return false end function checkRedPoint(a)local gTbl=rawget(_G,"g")or g local mc=(type(gTbl)=="table"and rawget(gTbl,
"menuConst_TM"))or g.menuConst sendNotification(mc.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=mc.MAIN_MENU_WUJIANG,isShow=a:getRedState()})
end end)_R("game/game_TM/gamedata_TM/HeroTitleData",function(...)module(...,_SC"BindableData",_PS)AdRpNode=_RS"redPoint.AdRpNode"_B(_M,"ctor",3683)local _htdCtor=ctor function ctor(a,...)_htdCtor(a,...)a.titleData=setmetatable({},{__index=function(_,k)a:_ensureTitleMap()return rawget(a.titleData,k)end})a:_regTitlePush()end function _regTitlePush(a)if a._isInitPush then return end a._isInitPush=true (g.network_TM or g.network):regPushCallback(g.netConst_TM.SC_HERO_TITLE_ACHIEVEMENT_CHG,function(b)a:onGetTitle(b)end,true)end function _ensureTitleMap(a)if getmetatable(a.titleData)~=nil or next(a.titleData)==nil then a.titleData={}a:parseData({})end end function toString(a)return"heroTitleData_TM"end _BT(_M,"methodName",311)function
parseData(a,b)if type(b)~="table"then return end a.equipTitle={}for c,d in pairs(type(b.equipTitle)=="table"and b.equipTitle
or{})do a.equipTitle[tonumber(c)]=d end a.equipAttrTitle={}for e,f in pairs(type(b.equipAttrTitle)=="table"and b.equipAttrTitle
or{})do a.equipAttrTitle[tonumber(e)]=f end local h={}for i,j in pairs(type(b.titleData)=="table"and b.titleData or{})do
h[tonumber(i)]=j end local k=(g.databaseManager_TM or g.databaseManager).heroTitleReader local l=k:getAllIds()local m={{},{},{}}for n,o in ipairs(
l)do local p=k:getRowById(o)if h[o]then a.titleData[o]=h[o]a.titleData[o].data=1 a.titleData[o].titleSData=p a.titleData[
o].attrMap=g.attrUtil:getAttrMap(p.equip_attr)if a.titleData[o].time~=0 then g.attrUtil:addAttrs(a.attrMap,p.open_attr)
end else a.titleData[o]={time=0,data=0,titleSData=p,attrMap=g.attrUtil:getAttrMap(p.equip_attr)}end if m[p.type]==nil
then m[p.type]={}end table.insert(m[p.type],o)end for q,r in pairs(a.equipTitle)do a.titleData[r].equipTitleId=q end for
s,t in pairs(a.equipAttrTitle)do a.titleData[t].equipAttrTitleId=s end a.typeMap=m;(g.network_TM or g.network):regPushCallback(g.netConst_TM.SC_HERO_TITLE_ACHIEVEMENT_CHG,
function(b)a:onGetTitle(b)end)a:createRedPTree()end _BT(_M,"createRedPTree",7244)_B(_M,"getAttr",1045,"getEquipAttrTb",
3518,"getEquipAttr",5020,"getEquipData",3137)function onGetTitle(a,b)a:_ensureTitleMap()for c,d in pairs(b)do local e=tonumber(c)local f=type(d)=="table"and(d.num or 0)or 0 local h=e and a.titleData[e]if h then if h.data~=1 then h.data=type(d)=="table"and(d.data or 1)or 1 if h.data>=1 then g.moduleManager.open(g.panelNameConst_TM.heroTitleGetPanel,e)if a.redPoints and a.redPoints[h.titleSData.type]then a.redPoints[h.titleSData.type]:refreshState()end sendNotification(g.noteConst_TM.PLAYER_TITLE_REDP_CHG)end end if f>0 and h.titleSData and h.titleSData.recycle and h.titleSData.recycle[1]then g.alertSuspend:showAlert(lang("translate_1813"))g.mainData_TM.userdata:addGoldRecharge(f*h.titleSData.recycle[1][3])end end end sendNotification(g.noteConst_TM.PLAYER_TITLE_TITLE_DATA_CHG)end _B(_M,"getFilterData",3723)_BT(_M,"isFunctionOpen",
2273)end)_R("game/game_TM/gamedata_TM/HeroUnlockData",function(...)module(...,_SC"BindableData",_PS)function ctor(a)
super.ctor(a)a.herosData={}g.network:regPushCallback("re.tmHeroBook.notify",function(b)a:updateList(b)sendNotification(g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,{
key=g.menuConst_TM.MAIN_MENU_WUJIANG,isShow=a:checkPoint()})end)end function parseData(a,b)a.herosData=toarray(b)
sendNotification(g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst_TM.MAIN_MENU_WUJIANG,isShow=a:checkPoint()})
end function unlockHero(a,b,c)g.network:sendMsg("tmHeroBook.activate",function(d)a:setUnlockHero(b)sendNotification(g.noteConst_TM.NOTE_TM_HERO_BAG_UNLOCK)
sendNotification(g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst_TM.MAIN_MENU_WUJIANG,isShow=a:checkPoint()})
if c then c()end end,{b})end function checkPoint(a)for b,c in pairs(a.herosData)do if c==1 then return true end end
return false end function getHeroStatus(a,b)return a.herosData[b]or 999 end function setUnlockHero(a,b)if a.herosData[b]
then a.herosData[b]=2 end end function updateList(a,b)for c,d in pairs(b)do a.herosData[tonumber(c)]=d end end function
methodName(a)return"tmHeroBook.getInfo"end end)_R("game/game_TM/gamedata_TM/HerosData",function()return function(...)
module(...,_SC"BindableData",_PS)HeroInfo=require"game.game_TM.struct_TM.hero.HeroInfo"BagConsts=_RM
"bag.BagConst.BagConsts"FormationTipUtil=_RT"heroFormation.FormationTipUtil"heroInfoMap=nil majorHeroInfo=nil htidMap=
nil num=nil dataChangeFlag=nil newHeroInfoMap=nil function toString(a)return"HeroData"end _B(_M,"methodName",2,
"parseData",1344)function _creatHeroInfoMap(a,b)a.heroInfoMap={}a.newHeroInfoMap={}a.htidMap={}a._prototypeHeroMap=nil
for c,d in pairs(b)do local e=HeroInfo:new()e:init(d)a.heroInfoMap[e.hid]=e if e.isProtagonist==true then a:setMajorHeroInfo(
e)end a:updateHtidMap(e.htid,1)a:updateNum(1)end end function updateHtidMap(a,b,c)a._prototypeHeroMap=nil local d=a.htidMap[
b]or 0 a.htidMap[b]=d+c end function updateNum(a,b)a.num=a.num or 0 a.num=a.num+b end function regPushCallback(a)local b
=function(b)a:addNewHero(b)end g.network:regPushCallback(g.netConst_TM.SC_HERO_NEW,b,true)end function checkRedPoint(a)
sendNotification(g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst_TM.MAIN_MENU_WUJIANG,isNew=a:checkIsNew()})
end _B(_M,"clearNewHeroInfoMap",3819)function getProgressHeroNum(a,b)local c=0 for d,e in pairs(a.heroInfoMap)do if e.htid
==b and e:isProgressCost()then c=c+1 end end return c end function delHeroInfo(a,b)for c,d in ipairs(b)do local e=a.heroInfoMap[
d]a.heroInfoMap[d]=nil a.newHeroInfoMap[d]=nil a:updateHtidMap(e.htid,-1)a:updateNum(-1)end a.dataChangeFlag=true a:checkRedPoint()
sendNotification(g.noteConst_TM.HERO_DEL)end _B(_M,"setMajorHeroInfo",582,"getMajorHeroInfo",91)function getMaxNum(a)
return 2000 end function isNumMax(a)return a.num>=a:getMaxNum()end _BT(_M,"getRefierySlotNum",3605)function
checkHeroRefinery(a)if not g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_49)then return false end
local b=0 local c=g.mainData_TM.userdata.level>=50 and g.itemQualityConst.ITEN_QUALITY_PURPLE or g.itemQualityConst.ITEN_QUALITY_BLUE
local d=a:getRefierySlotNum()for e,f in pairs(a.heroInfoMap)do if not f:isOnFormation()then if f:getQuality()<=c then b=
b+1 if b>=d then return true end end end end return false end function getHeroInfoListUnPos(a)local b={}for c,d in pairs(
a.heroInfoMap)do if d:isOnFormation()==false then table.insert(b,d)end end return b end function swapDelHeroInfo(a,b,c)
local d=g.databaseManager_TM.heroReader:getRowById(b)local e=g.databaseManager_TM.heroReader:getRowById(c)b=d.prototype
c=e.prototype local f={}for h,i in pairs(a.heroInfoMap)do if i.formationPos==nil and i.partnerPos==nil then if i.record.prototype
==b or i.record.prototype==c then table.insert(f,i.hid)end end end a:delHeroInfo(f)end function getHeroInfoList(a,b)
local c={}for d,e in pairs(a.heroInfoMap)do if e.formationPos==nil and e.partnerPos==nil then if e.htid==b then table.insert(
c,e)end end end return c end function getHeroInfoListByPrototypeId(a,b)if a._prototypeHeroMap==nil then a._prototypeHeroMap
={}for c,d in pairs(a.heroInfoMap or{})do local e=d.record and d.record.prototype if e then local f=a._prototypeHeroMap[
e]if not f then f={}a._prototypeHeroMap[e]=f end f[#f+1]=d end end end local g=a._prototypeHeroMap[b]if not g then
return{}end local h={}for i=1,#g do h[i]=g[i]end return h end function swapCountryModifyHeroInfo(a,b,c)local d={}local e
={}for f,g in pairs(a.heroInfoMap)do if g.formationPos==nil and g.partnerPos==nil then if g.htid==b then table.insert(d,
g)elseif g.htid==c then table.insert(e,g)end end end local h=#d local i=#e for j,k in ipairs(d)do k:swapChangeHtid(c)k.gold_status
=0 k:setColorGoldGifts{}k.heroAttrInfo:updateColorGoldGiftMap()k:setTrayGoldGifts{}k.heroAttrInfo:updateTrayGoldGiftMap()
k:setGildGoldGifts{}k.heroAttrInfo:updateGildGoldGiftMap()k.heroAttrInfo:setCalculateFlag()end for l,m in ipairs(e)do m:swapChangeHtid(
b)m.gold_status=0 m:setColorGoldGifts{}m.heroAttrInfo:updateColorGoldGiftMap()m:setTrayGoldGifts{}m.heroAttrInfo:updateTrayGoldGiftMap()
m:setGildGoldGifts{}m.heroAttrInfo:updateGildGoldGiftMap()m.heroAttrInfo:setCalculateFlag()end a:updateHtidMap(b,i-h)a:updateHtidMap(
c,h-i)end do function ctor(a)super.ctor(a)a.heroInfoMap=a.heroInfoMap or{}a.newHeroInfoMap=a.newHeroInfoMap or{}a.htidMap
=a.htidMap or{}a.num=a.num or 0 end local b=_creatHeroInfoMap function _creatHeroInfoMap(a,c)return b(a,type(c)=="table"
and c or{})end function checkIsNew(a)local b=0 for c,d in pairs(a.newHeroInfoMap or{})do b=b+1 end return b end function
getNum(a)return a.num or 0 end function getHtidNum(a,b)return(a.htidMap and a.htidMap[b])or 0 end end do require(
"packs.init").once(HeroInfo,"hook_Recheck2HeroInfoCloneV1",function()function HeroInfo:cloneTable(a)local b={}if type(a)
=="table"then for c,d in pairs(a)do b[c]=d end end return b end function HeroInfo.isCanProgress(a)local b=a.record and a.record.progress_id
return type(b)=="table"and#b>0 or false end function HeroInfo.getProgressId(a)local b=a.record and a.record.progress_id
if type(b)~="table"then return nil end return b[(tonumber(a.evolve_level)or 0)+1]end end)local function d(a,b)if a.hid==
nil and tonumber(b)then a.hid=tonumber(b)end if type(a.va_fail_reward)~="table"then a.va_fail_reward={}end a.level=
tonumber(a.level)or 1 a.exp=tonumber(a.exp)or 0 a.evolve_level=tonumber(a.evolve_level)or 0 end function
_creatHeroInfoMap(a,b)a.heroInfoMap={}a.newHeroInfoMap={}a.htidMap={}a._prototypeHeroMap=nil a.num=0 if type(b)~="table"
then return end for c,e in pairs(b)do if type(e)=="table"and e.htid~=nil then local f,h=pcall(function()d(e,c)local a=
HeroInfo:new()a:init(e)return a end)if f and h then local i=tonumber(h.hid)if i then h.hid=i end if h.hid~=nil then a.heroInfoMap[
h.hid]=h if h.isProtagonist==true then a:setMajorHeroInfo(h)end a:updateHtidMap(h.htid,1)a:updateNum(1)end end end end
local j=g and g.mainData_TM and g.mainData_TM.heroFormationData if j and j._pendingRawSlotsR2 and j._rebindPendingPositions
then pcall(j._rebindPendingPositions,j)end end function getHeroInfo(a,b)local c=a.heroInfoMap if type(c)~="table"or b==
nil then return nil end local d=tonumber(b)if d~=nil and c[d]~=nil then return c[d]end if c[b]~=nil then return c[b]end
local e=tostring(b)return c[e]end function addNewHero(a,b)a.heroInfoMap=a.heroInfoMap or{}a.newHeroInfoMap=a.newHeroInfoMap
or{}a.htidMap=a.htidMap or{}if type(b)=="table"then for c,e in pairs(b)do if type(e)=="table"and e.htid~=nil then d(e,c)
local f=HeroInfo:new()f:init(e)local h=tonumber(f.hid)if h then f.hid=h end if f.hid~=nil then a.heroInfoMap[f.hid]=f if
f.isProtagonist==true and not a.majorHeroInfo then a:setMajorHeroInfo(f)end a:updateHtidMap(f.htid,1)a:updateNum(1)if f:getQuality()
>2 then f.isNew=true a.newHeroInfoMap[f.hid]=f end end end end end local i=g and g.mainData_TM and g.mainData_TM.heroFormationData
if i and i._pendingRawSlotsR2 and i._rebindPendingPositions then pcall(i._rebindPendingPositions,i)end sendNotification(
g.noteConst_TM.HERO_NEW)a:checkRedPoint()if i and i.updateState then i:updateState()end if FormationTipUtil and
FormationTipUtil.showFcTip then FormationTipUtil:showFcTip()end end function addNewHeroAndSet2Position(a,b,c)if type(c)
~="table"then return end a.heroInfoMap=a.heroInfoMap or{}a.htidMap=a.htidMap or{}d(c,nil)local e=HeroInfo:new()e:init(c)
local f=tonumber(e.hid)if f then e.hid=f end a.heroInfoMap[e.hid]=e a:updateHtidMap(e.htid,1)a:updateNum(1)if g and g.mainData_TM
and g.mainData_TM.heroFormationData then g.mainData_TM.heroFormationData:setHero2Position(b,e.hid)end end function
delHeroInfo(a,b)if type(b)~="table"then return end a.heroInfoMap=a.heroInfoMap or{}a.newHeroInfoMap=a.newHeroInfoMap or{}
for c,d in ipairs(b)do local e=tonumber(d)local f=tostring(d)local h=(e and a.heroInfoMap[e])or a.heroInfoMap[d]or a.heroInfoMap[
f]if e then a.heroInfoMap[e]=nil a.newHeroInfoMap[e]=nil end a.heroInfoMap[d]=nil a.newHeroInfoMap[d]=nil a.heroInfoMap[
f]=nil a.newHeroInfoMap[f]=nil if h then a:updateHtidMap(h.htid,-1)a:updateNum(-1)end end a.dataChangeFlag=true a:checkRedPoint()
sendNotification(g.noteConst_TM.HERO_DEL)end function clearNewHeroInfo(a,b)if b==nil or type(a.newHeroInfoMap)~="table"
then return end local c=tonumber(b)local d=tostring(b)local e=(c and a.newHeroInfoMap[c])or a.newHeroInfoMap[b]or a.newHeroInfoMap[
d]if e then e.isNew=nil if c then a.newHeroInfoMap[c]=nil end a.newHeroInfoMap[b]=nil a.newHeroInfoMap[d]=nil a:checkIsNew()
end end end do local a=_G.type require("packs.init").once(HeroInfo,"hook_V1192_5HeroInfoV1",function()local d=HeroInfo.getAuraInfo
function HeroInfo.getAuraInfo(b)if not b.formationPos or not b.record or a(b.record.aura_id)~="table"then return{}end
local c,e=pcall(d,b)return(c and a(e)=="table")and e or{}end local c=HeroInfo.getMotionEffect function HeroInfo.getMotionEffect(
a)if not a.record then return nil end if c then local b,d=pcall(c,a)if b then return d end end return a.record.motion_effect
end function HeroInfo.getUnionNum(b)if not b.record then return 0 end local c=a(b.record.union_hero_id)=="table"and#b.record.union_hero_id
or 0 local d=a(b.record.union_arm_id)=="table"and#b.record.union_arm_id or 0 return c+d end end)end end end,true)_R(
"game/game_TM/gamedata_TM/LegionBattleReportData",function(...)module(...,seeall("game.gamedata.LegionBattleReportData"),
_PS)function toString(a)return"tmLegionBattleReportData"end end)_R("game/game_TM/gamedata_TM/LegionCrossFreightData",
function(...)module(...,_SC"BindableData",_PS)LegionCrossFreightCartInfo=_RT
"legionCrossFreight.component.LegionCrossFreightCartInfo"CART_PERSONAL=1 CART_LEGION=2 CART_SPECIAL=3 CART_TREASURE=4
INVITE_DEF=1 INVITE_PASSENGER=2 INVITE_ROB=3 MAX_QUALITY=5 CART_LEN=5 function ctor(a)super.ctor(a)g.network:regPushCallback(
g.netConst_TM.SC_LEGIONCROSS_FREIGHT_PUSH_PAY,function(b)a:payCallback(b)end)g.network:regPushCallback(g.netConst_TM.SC_LEGIONCROSS_FREIGHT_SUCCESS_PERSONAL,
function(b)a:freightSuccessCallback(b,CART_PERSONAL)end)g.network:regPushCallback(g.netConst_TM.SC_LEGIONCROSS_FREIGHT_SUCCESS_LEGION,
function(b)a:freightSuccessCallback(b,CART_LEGION)end)g.network:regPushCallback(g.netConst_TM.SC_LEGIONCROSS_FREIGHT_SUCCESS_SPECIAL,
function(b)a:freightSuccessCallback(b,CART_SPECIAL)end)g.network:regPushCallback(g.netConst_TM.SC_LEGIONCROSS_FREIGHT_ROB_HELP_SUCCESS,
function(b)if a._isInScene then local c=a._remainNum.helpRob a._remainNum.helpRob=c-1 sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)
end end)g.network:regPushCallback(g.netConst_TM.SC_LEGIONCROSS_FREIGHT_REASURECARTARRIVETOFRONT,function(b)a:freightSuccessCallback(
b,CART_TREASURE)end)g.network:regPushCallback(g.netConst_TM.SC_LEGIONCROSS_FREIGHT_AUTODEPARTTREASURECART,function(b)a:autoDepartTreasureCart(
b)end)a._hasInitConfigDBReader=false a._timerId=-1 a._hasRegFixedTimeRefresh=false a._data={}a._cartFilter={}a._isInScene
=false a._isFirstLogin=true a._gameSpeedOutSide=1 a._isInRobPanel={false,false,false}a._cartDbReader=nil a._configDbReader
=nil a._inviteList={}a._newCartQuality={1,1,1}a._myCart={}a._legionCart={}a._specialCart={}a._cartInMap={}a._enemyCarts={}
a._curTempNewCartType=0 a._tempNewCartInfo={}a._tempCartType=0 a._tempCartInfo=nil a._tempCartTimerId=-1 a._lastRefreshTime
=-1 a._lastRobTime=-1 a._rechargeNum=0 a._refreshNum={0,0,0}a._remainNum={personalFreight=0,legionFreight=0,
specialFreight=0,legionSpecialFreight=0,helpDef=0,passenger=0,rob=0,helpRob=0,treasure_group_trans_num=0,
treasure_passenger_num=0}a._robReportData={}a._myCartReportData={}a._tempFreightReward={}a._treasureCartInfoToFront={}a._treasureCart
={ready_treasure_cart={}}a._passengerTreasureCart={}a._cardEndTime=0 a._cardDailyReward=false a:initDataDBReader()a:initConfigDBReader()
end _BT(_M,"initTestData",8281,"methodName",312)function parseData(a,b)if not a:isFunctionOpen()then return end if b==
nil then return elseif b=="close"then return end a._myCrossGuildUid=b.cross_guild_uid a._isMaster=b.cross_guild_position
local c={}for d,e in pairs(type(b.new_cart_quality)=="table"and b.new_cart_quality or{})do a._newCartQuality[tonumber(d)]=e end a._myCart=b.self_cart or{}a._myCart.isMine
=true a._myCart.is_same_legion=true a._legionCart=b.group_cart or{}a._legionCart.isMine=true a._legionCart.is_same_legion
=true a._specialCart=b.fast_cart or{}a._specialCart.isMine=true a._specialCart.is_same_legion=true a._lastRefreshTime=b.last_refresh_time
a._lastRobTime=b.last_rob_time a._rechargeNum=b.recharge_info["1"]a._refreshNum[1]=b.self_refresh_num a._refreshNum[2]=b.multiple_refresh_num
a._refreshNum[3]=b.multiple_refresh_num a._refreshMapNum=b.refresh or 0 a._remainNum.personalFreight=b.self_trans_num a._remainNum.legionFreight
=b.group_trans_num a._remainNum.specialFreight=b.fast_self_trans_num a._remainNum.legionSpecialFreight=b.fast_group_trans_num
a._remainNum.helpDef=b.goon_num a._remainNum.passenger=b.passenger_num a._remainNum.rob=b.loot_num a._remainNum.helpRob=
b.help_loot_num a._remainNum.treasure_group_trans_num=b.treasure_group_trans_num a._remainNum.treasure_passenger_num=b.treasure_passenger_num
a._treasureCart=b.treasure_cart a._passengerTreasureCart=b.passenger_treasure_cart a._cardEndTime=b.card_end_time a._cardDailyReward
=b.card_daily_reward a._cartFilter={}local f=g.mainData_TM.configData:getConfig("legionCrossFreightFilter_new")for h,i
in ipairs(f)do a._cartFilter[h]=i end a:removeNoter()a:addNoter()if not a._hasRegFixedTimeRefresh then a:push2FixedTimeRefreshData()
a._hasRegFixedTimeRefresh=true end a:initDataDBReader()a:initConfigDBReader()a:refreshRedpoint()end _B(_M,
"weekCardBenefits",5802,"getOpenSwitchEnums",689)function fixedTimeRefreshData(a)if not a:isFunctionOpen()then return
end g.network:sendMsg(a:methodName(),function(b,c)a:parseData(b)sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)
end,{})end function isFunctionOpen(a)local b=g.mainData_TM.userdata.xxx_close or false if a._hasInitConfigDBReader~=true
then a:initConfigDBReader()end if g.mainData_TM.userdata.level<a.functionNodeConfig.require_lv then return false elseif
g.mainData_TM.userdata.cross_guild_id==nil then return false end return true end function toString(a)return
"LegionCrossFreightData"end _BT(_M,"initDataDBReader",3873,"initConfigDBReader",2073)_B(_M,"getCartConfigDataById",2039,
"getCartConfigDataByType",5237,"getCartConfigDataByQuality",5238,"getPassengerNumByCarriageId",5132,
"getCartAllRewardById",7961,"getRobRewardByIdAndNum",8351,"getRobTreasureRewardByIdAndNum",8348)_BT(_M,"regetCartFilter",
4418,"saveCartFilter",5209)_B(_M,"getCartFilterByTid",4304,"setCartFilterByTid",4963,"getAllMyCart",6205)function
getAllOthersCart(a)return a._cartInMap or{}end _BT(_M,"saveTempCartInfo",7805)_B(_M,"_onTempCartFreightTimerChange",3545)
_BT(_M,"_onTempCartFreightTimerEnd",6362)_B(_M,"clearTempCartInfo",4303)_BT(_M,"initTempNewCartInfo",7607)_B(_M,
"getTempNewCartInfo",2010)function clearTempNewCartInfo(a,b)a._tempNewCartInfo[b]=nil end _B(_M,"saveInvite",103,
"removeInvite",103,"addNoter",2,"removeNoter",2,"refreshRedpoint",7628,"checkQuickEntry",5740)function checkWeekCardRed(
a)local b=a._cardEndTime>0 and not a._cardDailyReward return b end function refreshCartQuality(a,b,c,d)local e=a._newCartQuality[
b]a._newCartQuality[b]=c local f=a:getCartConfigDataByQuality(c)[b]if e==a._newCartQuality[b]then g.alertSuspend:showAlert(
lang("translate_3921"))else local h=a:getCartConfigDataByQuality(c)[b]g.alertSuspend:showAlert(string.format(lang(
"translate_3922"),h.cart_quality))end if b>CART_PERSONAL then a._tempNewCartInfo[b].cart_tid=f.id end local i={}local j=
0 if b==CART_PERSONAL then a._refreshNum[1]=a._refreshNum[1]+1 j=a._configDbReader:getRowById(1).self_free_refresh if a._refreshNum[
b]<=j or d then return end i=a._configDbReader:getRowById(1).self_gold_refresh[1]local k=g.mainData_TM.userdata:getAllGold()
g.spendManager_TM:spendByInfo(g.priceTypeConst.COPPER,i[3])else local l=a._refreshNum[2]a._refreshNum[2]=l+1 a._refreshNum[
3]=l+1 j=a._configDbReader:getRowById(1).team_free_refresh if a._refreshNum[b]<=j then return end i=a._configDbReader:getRowById(
1).team_item_refresh end end _B(_M,"startFreight",7668)_BT(_M,"changeRobTime",4962)function payWeekCardCallback(a,b)
local c=function()if a.delay_timer then g.timerManager:removeTimer(a.delay_timer)a.delay_timer=nil end if b.voucher and
b.voucher>0 then g.alertManager:showAlert(lang("translate_2672"),function(...)end,lang("friend_18"),nil,lang("ui_2568"),
lang("friend_20"),true)return end local c=a._robGrainRechargeReader:getRowById(1)g.moduleManager.open(g.panelNameConst_TM.gainItemListInfoPanel,
c.reward)g.rewardManager_TM:addRewardsByFixTb(c.reward,false)a._cardEndTime=g.timeUtil:getToday0AmTimeStamp(g.timeManager:getServerTime())
+c.last_time a:weekCardBenefits()sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)end a.delay_timer
=g.timerManager:addTimer(1,nil,c,1)end function payCallback(a,b)if b.id==30 then a:payWeekCardCallback(b)return end if b.voucher
and b.voucher>0 then else a._rechargeNum=a._rechargeNum+1 if a._remainNum then local c=a._remainNum.specialFreight or 0
a._remainNum.specialFreight=c+1 end local d=g.databaseManager_TM.legionCrossFreightRechargeReader:getRowById(b.id)local
e=d.reward for f,h in ipairs(e)do if h[1]==g.priceTypeConst.GOLD then g.mainData_TM.userdata:addGoldRecharge(h[3])end
end end local i=function()if a.delay_timer then g.timerManager:removeTimer(a.delay_timer)a.delay_timer=nil end if b.voucher
and b.voucher>0 then g.alertManager:showAlert(lang("translate_2672"),function(...)end,lang("friend_18"),nil,lang(
"ui_2568"),lang("friend_20"),true)return end local c=g.databaseManager_TM.legionCrossFreightRechargeReader:getRowById(1).reward
g.moduleManager.open(g.panelNameConst_TM.gainItemListInfoPanel,c)sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_REFRESH_SHOP)
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM)end a.delay_timer=g.timerManager:addTimer(
0.01,nil,i,1)end _BT(_M,"freightSuccessCallback",6713,"autoDepartTreasureCart",6473)_B(_M,"enterScene",4748,"leaveScene",
3900,"checkErrorStr",6685,"getTimeStrBySec",5337,"_onTimerHandler",2,"_onTimerComplete",1744,"dataTip",6899)end)_R(
"game/game_TM/gamedata_TM/LegionCrossServerData",function()return function(...)module(...,seeall("core.BindableData"),
package.seeall)LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")FormationTipUtil=require(
"game.game_TM.modules_TM.heroFormation.FormationTipUtil")RpNode=require("game.struct.redPoint.RpNode")_member_info=nil
_info_data=nil _guild_id=nil _guild_name=nil _guild_member_type=nil _guild_rejoin_cd=nil _guild_contribute=0
_guild_level=nil _guild_icon=nil _first_set=nil _is_first_login=nil _legion_is_changed=nil _guild_remove_number=nil
_guild_fight_force=nil _guild_build_change=nil _guild_level_change=nil _guild_post_change=nil _guild_qq_change=nil
_guild_icon_change=nil _guild_progress_change=nil _guild_sign_change=nil function methodName(self)return g.netConst_TM.CS_LEGION_CROSS_SERVER_MEMBERINFO
end function methodArgs(self)return{g.mainData_TM.userdata.server_id,g.mainData_TM.userdata.pid}end function toString(
self)return"LegionCrossServerData"end function ctor(self)super.ctor(self)self.box_progress=0 self.box_task={}self.box_status
={}self:regScUpdateUser()end function parseData(self,data)self:onUpdateGuild(data)self._first_set=true if not self._timerRp
and g.mainData_TM.cleanBattleBossData:isFunctionOpen()then local lessTime=g.mainData_TM.cleanBattleBossData:getRefreshRpInterval()
if lessTime>0 then self._timerRp=g.timerManager:addTimer(1,self._onTimerBossRpHandler,self._onTimerBossRpComplete,
lessTime,self,self)end end self:push2FixedTimeRefreshData()end function onUpdateGuild(self,ret)if"not_In_Guild"==ret
then return end if ret then local pid=ret.pid local server_id=ret.server_id local guild_id=ret.guild_id if pid~=nil and
g.mainData_TM.userdata.pid~=nil and tostring(pid)==tostring(g.mainData_TM.userdata.pid)and server_id~=nil and g.mainData_TM.userdata.server_id
~=nil and(tonumber(server_id)or tostring(server_id))==(tonumber(g.mainData_TM.userdata.server_id)or tostring(g.mainData_TM.userdata.server_id))
then self:initMemberInfo(ret)end self.box_progress=ret.box_progress or 0 self.box_task=ret.box_task or{}self.box_status=
ret.box_status or{}self.join_cross_guild_war=ret.join_cross_guild_war or false self:updateRedState()self:updateBossRed()
self:updateSignRed()self:updateRenameRed()end end function fixedTimeRefreshData(self)if self._member_info then self._member_info[
"contri_type"]=0 self._member_info["va_reward_type"]={}self._guild_remove_number=0 end if self._info_data then self._info_data[
"contri_num"]=0 end if self._member_info then self._member_info["contri_num"]=0 end end function regScUpdateUser(self)
local guildfun=function(ret)self:pushUpdateGuild(ret)end g.network:regPushCallback(g.netConst_TM.CS_LEGION_CROSS_SERVER_REFUSH_GUILD,
guildfun)local progressfun=function(ret)self:pushGuildProgress(ret)end g.network:regPushCallback(g.netConst_TM.CS_LEGION_CROSS_SERVER_REFUSH_PROGRESS,
progressfun)local impeachfun=function(ret)self:pushGuildImpeach(ret)end g.network:regPushCallback(g.netConst_TM.CS_LEGION_CROSS_SERVER_REFUSH_GUILD_IMPEACH,
impeachfun)local signfun=function(ret)self:pushGuildSign(ret)end g.network:regPushCallback(g.netConst_TM.SC_LEGION_CROSS_SERVER_SIGN,
signfun)local boxprogressfun=function(ret)self:pushBoxprogress(ret)end g.network:regPushCallback(g.netConst_TM.SC_CROSSGUILD_BOXPROGRESS,
boxprogressfun)local boxprogressfun=function(ret)self:pushCGWScoreEnough(ret)end g.network:regPushCallback(g.netConst_TM.SC_CROSSGUILD_CGWSCOREENOUGH,
boxprogressfun)end function pushBoxprogress(self,ret)self.box_progress=ret.progress self:updateRedState()end function
pushCGWScoreEnough(self,ret)if ret=="ok"then self.join_cross_guild_war=true end end function pushUpdateGuild(self,ret)if
ret then local pid=ret.pid local server_id=ret.server_id local guild_id=ret.guild_id if pid~=nil and g.mainData_TM.userdata.pid
~=nil and tostring(pid)==tostring(g.mainData_TM.userdata.pid)and server_id~=nil and g.mainData_TM.userdata.server_id~=
nil and(tonumber(server_id)or tostring(server_id))==(tonumber(g.mainData_TM.userdata.server_id)or tostring(g.mainData_TM.userdata.server_id))
then if guild_id and tonumber(guild_id)>0 then if self._first_set then if not self:getGuildID()then local str=string.format(
lang("legion_joined_user_leigon"),ret.guild_name)g.alertSuspend:showAlert(str)g.mainData_TM.userdata.cross_guild_id=
guild_id g.mainData.userdata.tm_cross_guild_id=guild_id g.mainData_TM.legionCrossServerAdapterData.isok=false g.mainData_TM.legionCrossServerRenameData.isok
=false g.bindableDataChecker:checkDataAvialable(function()end,{g.mainData_TM.legionCrossServerAdapterData,g.mainData_TM.legionCrossServerRenameData})
end self._first_set=false end else self._first_set=true self:setLegionIsChanged(true)end self:initMemberInfo(ret)if not
self:getGuildID()then self:quitLegion()end end end end function pushGuildSign(self,ret)self._guild_sign_change=true if
ret.newLv then self:setGuildLevel(ret.newLv)end end function newGuild(self,info)if info then self:initMemberInfo(info,
true)g.mainData_TM.userdata.cross_guild_id=info.guild_id g.mainData.userdata.tm_cross_guild_id=info.guild_id g.mainData_TM.legionCrossServerRenameData.createTime
=info.create_time self._member_info.can_sign=info.is_first_login self:updateBossRed()self:updateSignRed()self:updateRenameRed()
end end function initMemberInfo(self,info,is_new)self._member_info={}self._member_info["guild_id"]=info.guild_id self._member_info[
"guild_name"]=info.guild_name self._member_info["guild_level"]=info.guild_level self._member_info["join_time"]=info.join_time
self._member_info["contri_total"]=info.contri_total or 0 self._member_info["contri_type"]=info.contri_type or 0 self._member_info[
"guild_progress"]=tonumber(info.guild_progress or 0)self._member_info["va_reward_type"]=self:initBuildBoxReward(info.va_reward_type)
or{}self._member_info["contri_num"]=info.contri_num or 0 self._member_info["member_limit"]=info.member_limit or 0 self._member_info[
"can_sign"]=info.can_sign or false if is_new then self._member_info["member_type"]=LegionCrossServerConst.LEADER self._member_info[
"rejoin_cd"]=0 self._member_info["guild_number"]=1 self:setGuildIsFirstLogin(true)else self._member_info["member_type"]=
info.member_type self._member_info["rejoin_cd"]=info.rejoin_cd self._member_info["contri_total"]=info.contri_total self._member_info[
"guild_number"]=info.member_num end self._guild_contribute=tonumber(self._member_info.contri_total or 0)self:setGuildMemberType(
self._member_info.member_type)self:setGuildId(self._member_info.guild_id)self:setGuildJoinCD(self._member_info.rejoin_cd)
self:setGuildJoinTime(self._member_info.join_time)self:setGuildName(self._member_info.guild_name)self:setGuildLevel(self._member_info.guild_level)
self:setGuildNumber(self._member_info.guild_number)self:modifyGuildIcon(info.guild_icon)if self:getGuildID()then self._member_info[
"guild_level"]=self._guild_level or 1 end self._guild_fight_force=info.fight_force self:updateBossRed()self:updateSignRed()
self:updateRenameRed()end function quitLegion(self)g.mainData_TM.userdata.cross_guild_id=0 g.mainData.userdata.tm_cross_guild_id
=0 self:setGuildId(0)self:setGuildLevel(0)self:setGuildMemberType(0)self:setGuildName(nil)self:setGuildNumber(0)g.mainData_TM.hunshiTechData:setCalculateFlag()
FormationTipUtil:showFcTip()g.mainData_TM.legionCrossServerMemberData:resetData()self:updateRedState()self:updateBossRed()
self:updateSignRed()self:updateRenameRed()local scene_table={g.sceneNameConst_TM.awakeCopyScene,g.sceneNameConst_TM.legionCrossServerScene}
local index=1 while(scene_table[index])do local sceneName=g.moduleManager.getCurrentSceneName()if sceneName==scene_table[
index]then g.moduleManager.backScene()g.alertSuspend:showAlert(lang("legion_have_quit_legion"))end index=index+1 end end
function initBuildBoxReward(self,info)if info then local data={}for k,type in pairs(info)do data[type]=true end return
data end end function checkBuildBoxIsGeted(self,type)if self._member_info and type then local reward_data=self._member_info[
"va_reward_type"]if reward_data and reward_data[type]then return true end end end function setGuildId(self,id)self._guild_id
=id end function getGuildID(self)if self._guild_id and tonumber(self._guild_id)>0 then return self._guild_id end end
function setGuildLevel(self,level)self._guild_level=tonumber(level)or 0 end function getGuildLevel(self)return tonumber(self._guild_level)or 0
end function setGuildMemberType(self,type)self._guild_member_type=type end function getGuildMemberType(self)return
tonumber(self._guild_member_type or 0)end function setGuildNumber(self,number)self._guild_number=number end function
getGuildNumber(self)return tonumber(self._guild_number or 0)end function setGuildJoinCD(self,cd)self._guild_rejoin_cd=cd
end function getGuildJoinCD(self)return tonumber(self._guild_rejoin_cd or 0)end function setGuildJoinTime(self,time)self.join_time
=time end function getGuildJoinTime(self)return tonumber(self.join_time or 0)end function setGuildName(self,name)self._guild_name
=name end function setGuildRemoveNumber(self,number)self._guild_remove_number=number end function getGuildRemoveNumber(
self)return self._guild_remove_number end function addGuildRemoveNumber(self,number)if not self._guild_remove_number
then self._guild_remove_number=0 end if not number then return end self._guild_remove_number=self._guild_remove_number+
number end function getGuildName(self)return self._guild_name end function setGuildIsFirstLogin(self,is_login)self._is_first_login
=is_login end function getGuildFightForce(self)return self._guild_fight_force or 0 end function getGuildIsFirstLogin(
self)return self._is_first_login end function getGuildIconId(self)return self._guild_icon end function getImpeachNumber(
self)if self._info_data then return self._info_data["impeach_num"]end return 0 end function setImpeachNumber(self,number)
if self._info_data and number then self._info_data["impeach_num"]=number end end function addImpeachNum(self,add_value)
if self._info_data and add_value then local lst_impeah=self:getImpeachNumber()self._info_data["impeach_num"]=lst_impeah+
add_value end end function getMemberInfo(self)return self._member_info end function pushGuildProgress(self,data)if not
self._member_info then self._member_info={}end if data and data[1]then self._member_info["guild_progress"]=data[1]self._guild_progress_change
=true self:updateRedState()end end function pushGuildImpeach(self,ret)if self._info_data then g.mainData_TM.legionCrossServerData:addImpeachNum(
1)local impeach_num=g.databaseManager_TM.clanCrossServerReader:getRowById(1).impeach local cur_num=g.mainData_TM.legionCrossServerData:getImpeachNumber()
if cur_num>=impeach_num then g.mainData_TM.legionCrossServerData:setImpeachNumber(0)g.mainData_TM.legionCrossServerMemberData:impeachUpdateMemList(
ret.data)g.alertSuspend:showAlert(lang("translate_4418"))end sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_IMPEACH)
end end function getGuildProgress(self)if self._member_info then return self._member_info["guild_progress"]or 0 end end
function addGuildProgress(self,add_value)if self._member_info and add_value then local lst_prgress=self:getGuildProgress()
self._member_info["guild_progress"]=lst_prgress+add_value self._guild_progress_change=true self:updateRedState()end end
function setInfoData(self,data)if type(data)~="table"then data={}end self._info_data={}self._info_data.guild_level=
tonumber(data.guild_level or 0)self._info_data.guild_name=data.guild_name self._info_data.guild_id=tonumber(data.guild_id)
self._info_data.post=data.post or""self._info_data.slogan=data.slogan or""self._info_data.curr_exp=tonumber(data.curr_exp
or 0)self._info_data.member_num=tonumber(data.member_num or 0)self._info_data.member_limit=tonumber(data.member_limit or
0)self._info_data.contri_num=tonumber(data.contri_num or 0)self._info_data.impeach_num=tonumber(data.impeach_num or 0)
self._info_data.leader_name=data.leader_name self:setGuildIsFirstLogin(data["is_first_login"])if data.qq and tonumber(
data.qq)and tonumber(data.qq)>0 then self._info_data.qq=data.qq end self._guild_level=self._info_data.guild_level self._guild_name
=self._info_data.guild_name self._guild_id=self._info_data.guild_id self._guild_fight_force=data.fight_force self._guild_icon
=data.guild_icon self._guild_number=data.member_num self.box_progress=data.box_progress or 0 self.box_task=data.box_task
or{}self.box_status=data.box_status or{}self.join_cross_guild_war=data.join_cross_guild_war or false self._info_data.create_serverid
=data.create_serverid self._info_data.create_pid=data.create_pid self._info_data.leader_serverid=data.leader_serverid
self._info_data.leader_pid=data.leader_pid self._info_data.leader_utid=data.leader_utid self._info_data.leader_level=
data.leader_level self._info_data.create_time=data.create_time self._info_data.status=data.status self._info_data.contri_time
=data.contri_time self._info_data.fight_force_time=data.fight_force_time self.clan_uname_change_num=tonumber(data.clan_uname_change_num
or 0)self.create_time=data.create_time g.mainData_TM.hunshiTechData:setCalculateFlag()FormationTipUtil:showFcTip()self:updateRedState()
end function setLegionIsChanged(self,is_change)self._legion_is_changed=is_change end function getLegionIsChanged(self)
return self._legion_is_changed end function getInfoData(self)return self._info_data end function getMemberLimit(self)if
self._info_data then return self._info_data["member_limit"]end end function setBuildInfoData(self,build_id,info_data)if
build_id and info_data then local build_info=self:getBuildInfoData(build_id)build_info=info_data end end function
getBuildInfoData(self,build_id)if build_id then local info_data=self:getInfoData()if info_data then return info_data[
"va_info"][tonumber(build_id)]end end end function getGuildContribute(self)return 0 end function addGuildContribute(self,
value)if not self._guild_contribute then self._guild_contribute=0 end self._guild_contribute=self._guild_contribute+
value if self._member_info then self._member_info["contri_total"]=self._guild_contribute end g.mainData_TM.userdata:addGuildPoint(
value)end function delGuildContributel(self,value)if not self._guild_contribute then self._guild_contribute=0 end self._guild_contribute
=self._guild_contribute-value if self._member_info then self._member_info["contri_total"]=self._guild_contribute end g.mainData.userdata:delGuildPoint(
value)end function updateLeader(self,data)if data and self._info_data then local pid=data.pid if pid then self._info_data[
"leader_name"]=data.uname self._info_data["leader_pid"]=pid self._info_data["leader_serverid"]=data.serverid self._info_data[
"level"]=data.level end end end function modifyPost(self,data)self._info_data.post=data self._guild_post_change=true end
function modifySlogan(self,data)self._info_data.slogan=data end function modifyQQ(self,qq)self._info_data.qq=qq self._guild_qq_change
=true end function modifyGuildIcon(self,id)self._guild_icon=id self._guild_icon_change=true end function onBuild(self,
ret,args)local type=args[1]if self._member_info then self._member_info.contri_type=type end local add_build=0 local
add_contri=0 local add_progress=0 if self._member_info then self:addGuildContribute(tonumber(add_contri))end self:addGuildProgress(
tonumber(add_progress))self._guild_build_change=true self._info_data["contri_num"]=self._info_data["contri_num"]+1 local
all_cost=g.databaseManager_TM.clanReader:getAllBuildCost()local cost_data=all_cost[type]g.spendManager_TM:spendByFixSingleData(
cost_data)self:addCurrExp(tonumber(add_build))self:updateRedState()end function addCurrExp(self,value)if not value then
return end self._info_data["curr_exp"]=self._info_data["curr_exp"]+value self:onUpgradeBuild(LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_HALL_ID)
end function delCurrExp(self,value)if not value then return end self._info_data["curr_exp"]=math.max(self._info_data[
"curr_exp"]-value,0)end function checkCanUpgarde(self,type)local build_data=self:getBuildInfoData(type)local level=
build_data["level"]or 0 local maxLevel=g.databaseManager_TM.clanBuildReader:getMaxLevel(type)or 0 if tonumber(level)>=
maxLevel then return end local cur_build_num=self._info_data["curr_exp"]or 0 local need_build_num=g.databaseManager_TM.clanBuildReader:getUpScore(
type,level)or 0 if cur_build_num>=need_build_num then return true end end function onUpgradeBuild(self,type)local
can_up_level=self:checkCanUpgarde(type)while(can_up_level)do local cur_info=self:getBuildInfoData(type)local level=
tonumber(cur_info.level)cur_info["level"]=level+1 if LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_HALL_ID==tonumber(
type)then self._info_data["guild_level"]=level+1 self:setGuildLevel(level+1)self._guild_level_change=true end local
level_need=tonumber(g.databaseManager_TM.clanBuildReader:getUpScore(type,level)or 0)local build_num=tonumber(self._info_data[
"curr_exp"]or 0)self:delCurrExp(level_need)self._guild_build_change=true can_up_level=self:checkCanUpgarde(type)end end
function onGetBoxReward(self,type)if self._member_info then if not self._member_info["va_reward_type"]then self._member_info[
"va_reward_type"]={}end self._member_info["va_reward_type"][type]=true self:updateRedState()end end function
getOpenSwitchEnums(self)return{g.openSwitchConst_TM.NODE_210}end function onRpNodeRootChange(self,isShow)
sendNotification(g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst_TM.MAIN_MENU_LEGION_CROSS_SERVER,isShow=
isShow})end function updateRedState(self)end function updateBossRed(self)local bossRp=self:checkBossRp()local state=
bossRp sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_BUILD_RED,{key=LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_BOSS_ID,
isShow=state})end function updateSignRed(self)sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_BUILD_RED,{key=
LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_SIGN_ID,isShow=self:getGuildID()and self._member_info and self._member_info.can_sign})
end function updateRenameRed(self)local isShow=g.mainData_TM.legionCrossServerRenameData:getFuncRedPoint()
sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_BUILD_RED,{key=LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_RENAME_ID,
isShow=isShow})end function checkCanBuildContri(self)if self:getGuildID()then if self._info_data then local
cur_contri_num=self._info_data["contri_num"]local member_limit=self._info_data["member_limit"]if cur_contri_num>=
member_limit+LegionCrossServerConst.UP_BUILD_LIMIT then return false end end local contri_type=0 if self._member_info
then contri_type=self._member_info["contri_type"]end if contri_type and tonumber(contri_type)>0 then return false else
if self._member_info then local cur_contri_num=self._member_info["contri_num"]local member_limit=self._member_info[
"member_limit"]if cur_contri_num>=member_limit+LegionCrossServerConst.UP_BUILD_LIMIT then return false end end return
true end else return false end end function checkCanGetBuildBox(self)if not self:getGuildID()then return end local
dbConfigData=g.databaseManager_TM.hunshiAltarConfigReader:getRowById(1)for k,v in ipairs(dbConfigData["box_active"])do
if v<=self.box_progress and not self.box_status[tostring(k)]then return true end end end function checkBossRp(self)if
not g.mainData_TM.cleanBattleBossData:isOpen()then return false end return g.mainData_TM.cleanBattleBossData:getRedPoint()
end function checkHunshiAltarRp(self)if not self:getGuildID()then return false end local ids=g.databaseManager_TM.hunshiAltarTaskReader:getAllIds()
local listDatas={}for k,v in ipairs(ids)do local data=g.databaseManager_TM.hunshiAltarTaskReader:getRowById(v)if not
self.box_task[tostring(data["id"])]then if data["id"]==1 then if self._member_info and not self._member_info.can_sign
then return true end end if data["id"]==2 then local score=g.mainData_TM.dayTaskData:getScore()if score>=data["num"]then
return true end end end end return false end function _onTimerBossRpHandler(self)end function _onTimerBossRpComplete(
self)g.timerManager:removeTimer(self._timerRp)self._timerRp=nil sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_BUILD_RED,{
key=LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_BOSS_ID,isShow=not g.mainData_TM.cleanBattleBossData:isSettlement()})
end end end,true)_R("game/game_TM/gamedata_TM/LegionCrossServerMemberData",function()return function(...)module(...,
seeall("core.BindableData"),package.seeall)RpNode=require("game.struct.redPoint.RpNode")LegionCrossServerConst=require(
"game.game_TM.consts_TM.LegionCrossServerConst")_member_list=nil _all_member_num=nil _apply_list=nil _all_apply_num=nil
_member_num_change=nil _apply_num_change=nil _member_online_num=nil _apply_online_num=nil function ctor(self)super.ctor(
self)self:regScUpdateUser()end function regScUpdateUser(self)local guildfun=function(ret)self:setAllApplyNum(ret.count)
end g.network:regPushCallback(g.netConst_TM.SC_LEGION_CROSS_SERVER_APPLY,guildfun)end function unRegScUpdateUser(self)g.network:removePushCallback(
g.netConst_TM.SC_LEGION_CROSS_SERVER_APPLY)end function methodName(self)return g.netConst_TM.CS_LEGION_CROSS_SERVER_GETAPPLYLIST
end function methodArgs(self)return{0,LegionCrossServerConst.PGGE_REQUEST_NUM}end function toString(self)return
"LegionCrossServerMemberData"end function parseData(self,ret)if not self._apply_list then self._apply_list={}end if type(
ret)~="table"then return end self:addDataToList(self._apply_list,ret.data)self._all_apply_num=#self._apply_list self:updateRedState()
end function resetData(self)self._member_list={}self._apply_list={}self._all_member_num=0 self._member_online_num=0 self._apply_online_num
=0 if not g.mainData_TM.legionCrossServerData:getGuildID()then self._all_apply_num=0 self:updateRedState()end end
function getApplyList(self)return self._apply_list end function getMemberList(self)return self._member_list end function
setAllMemberNum(self,num)self._all_member_num=tonumber(num or 0)end function getAllMemberNum(self)return self._all_member_num
end function getAllApplyNum(self)return self._all_apply_num end function setAllApplyNum(self,num)self._all_apply_num=
tonumber(num or 0)self:updateRedState()end function getMemberOnlineNum(self)return self._member_online_num end function
getApplyOnlineNum(self)return self._apply_online_num end function sortMemberList(data_a,data_b)local sortMemberType=
function(type_a,type_b)local getResult=function(type_a,type_b)if type_a<type_b then return 1 elseif type_a>type_b then
return 2 end end if type_a==type_b then return 0 end if LegionCrossServerConst.ELDERS==type_a or LegionCrossServerConst.ELDERS
==type_b then if LegionCrossServerConst.ELDERS==type_a then if LegionCrossServerConst.ORDINARY_MEMBER==type_b then
return 1 else return getResult(type_a,type_b)end elseif LegionCrossServerConst.ELDERS==type_b then if
LegionCrossServerConst.ORDINARY_MEMBER==type_a then return 2 else return getResult(type_a,type_b)end end else return
getResult(type_a,type_b)end end local member_type_a=data_a["member_type"]local member_type_b=data_b["member_type"]local
result=sortMemberType(member_type_a,member_type_b)if 1==result then return true elseif 0==result then local online_a=
tonumber(data_a["status"]or 0)local online_b=tonumber(data_b["status"]or 0)if online_a==online_b then local
fight_force_a=data_a["fight_force"]local fight_force_b=data_b["fight_force"]return fight_force_a>fight_force_b else
return online_a<online_b end elseif 2==result then return false end end function sortApplyList(data_a,data_b)local
fight_force_a=data_a["fight_force"]local fight_force_b=data_b["fight_force"]return fight_force_a>fight_force_b end
function updateMemberList(self,data)if not self._member_list then self._member_list={}end if not self._member_online_num
then self._member_online_num=0 end local online_num=self:addDataToList(self._member_list,data)table.sort(self._member_list,
self.sortMemberList)self._member_online_num=self._member_online_num+online_num end function impeachUpdateMemList(self,
data)if not self._member_list then self._member_list={}return end if not self._member_online_num then self._member_online_num
=0 end local online_num=self:updateDataToList(self._member_list,data)table.sort(self._member_list,self.sortMemberList)
self._member_online_num=self._member_online_num+online_num end function updateApplyList(self,data)if not self._apply_list
then self._apply_list={}end if not self._apply_online_num then self._apply_online_num=0 end local online_num=self:addDataToList(
self._apply_list,data)table.sort(self._apply_list,self.sortApplyList)self._apply_online_num=self._apply_online_num+
online_num end function removeMemberList(self,server_id,pid)local removeIndex=0 local index,info=self:getIndexByServerIdAndPid(
self._member_list,server_id,pid)if index and index>0 then local online=tonumber(info["status"]or 0)if
LegionCrossServerConst.ON_LINE==online then self._member_online_num=math.max(self._member_online_num-1,0)end table.remove(
self._member_list,index)self._all_member_num=self._all_member_num-1 self._member_num_change=true removeIndex=index end
return index end function addMemberList(self,server_id,pid)local removeIndex=0 local index=self:getIndexByServerIdAndPid(
self._apply_list,server_id,pid)if index and index>0 then local data={}for k,v in pairs(self._apply_list[index])do data[k]
=v end data.member_type=LegionCrossServerConst.ORDINARY_MEMBER data.contri_point=0 data.contri_total=0 data.can_sign=
true data.status=LegionCrossServerConst.OFF_LINE table.insert(self._member_list,data)self._all_member_num=self._all_member_num
+1 table.remove(self._apply_list,index)self._all_apply_num=self._all_apply_num-1 removeIndex=index self:updateRedState()
self._member_num_change=true self._apply_num_change=true end return removeIndex end function removeApplyList(self,
server_id,pid)local removeIndex=0 local index,info=self:getIndexByServerIdAndPid(self._apply_list,server_id,pid)if index
and index>0 then local online=tonumber(info["status"]or 0)if LegionCrossServerConst.ON_LINE==online then self._apply_online_num
=math.max(self._apply_online_num-1,0)end table.remove(self._apply_list,index)self._all_apply_num=self._all_apply_num-1
removeIndex=index self._apply_num_change=true end self:updateRedState()return removeIndex end function clearApplyList(
self)self._all_apply_num=0 self._apply_list={}self:updateRedState()end function getIndexByServerIdAndPid(self,data,
server_id,pid)if pid~=nil and server_id~=nil and data then for k,v in pairs(data)do if v["pid"]~=nil and tostring(v[
"pid"])==tostring(pid)and v["server_id"]~=nil and(tonumber(v["server_id"])or tostring(v["server_id"]))==(tonumber(
server_id)or tostring(server_id))then return k,v end end end end function addDataToList(self,list_data,data)local
online_num=0 if list_data and data then local per_data={}for k,v in pairs(list_data)do per_data[k]=v end for k,v in
pairs(data)do if not self:getIndexByServerIdAndPid(per_data,k)then list_data[#list_data+1]=v v.qid=k end local online=
tonumber(v["status"]or 0)if LegionCrossServerConst.ON_LINE==online then online_num=online_num+1 end end end return
online_num end function updateDataToList(self,list_data,data)local online_num=0 if list_data and data then local
per_data={}for k,v in pairs(list_data)do per_data[k]=v end for k,new_mem_data in pairs(data)do local index,old_mem_data=
self:getIndexByServerIdAndPid(per_data,new_mem_data["server_id"],new_mem_data["pid"])if index and old_mem_data then
local old_online=tonumber(old_mem_data["status"]or 0)local new_online=tonumber(new_mem_data["status"]or 0)if old_online
==LegionCrossServerConst.OFF_LINE and new_online==LegionCrossServerConst.ON_LINE then online_num=online_num+1 end local
mypid=g.mainData_TM.userdata.pid local my_server_id=g.mainData_TM.userdata.server_id if new_mem_data["pid"]~=nil and
mypid~=nil and tostring(new_mem_data["pid"])==tostring(mypid)and new_mem_data["server_id"]~=nil and my_server_id~=nil
and(tonumber(new_mem_data["server_id"])or tostring(new_mem_data["server_id"]))==(tonumber(my_server_id)or tostring(
my_server_id))then if g.mainData_TM.legionCrossServerData._member_info then g.mainData_TM.legionCrossServerData._member_info[
"member_type"]=new_mem_data.member_type end g.mainData_TM.legionCrossServerData:setGuildMemberType(new_mem_data.member_type)
end list_data[index]=new_mem_data end end end return online_num end function resetLeader(self,server_id,pid)local index=
self:getIndexByServerIdAndPid(self._member_list,server_id,pid)local noter={}if index and index>0 then self._member_list[
index].member_type=LegionCrossServerConst.LEADER table.insert(noter,index)end local mypid=g.mainData_TM.userdata.pid
local my_server_id=g.mainData_TM.userdata.server_id local myindex=self:getIndexByServerIdAndPid(self._member_list,
my_server_id,mypid)if myindex and myindex>0 then self._member_list[myindex].member_type=LegionCrossServerConst.ORDINARY_MEMBER
g.mainData_TM.legionCrossServerData:setGuildMemberType(LegionCrossServerConst.ORDINARY_MEMBER)table.insert(noter,myindex)
end return noter end function appointMemberType(self,member_type,server_id,pid)local noter={}local index=self:getIndexByServerIdAndPid(
self._member_list,server_id,pid)if index and index>0 then self._member_list[index].member_type=member_type table.insert(
noter,index)end return noter end function updateRedState(self)local apply_state=self:checkHasApply()local state=
apply_state sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_MEMBER_RED,{key=g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_MEMBER_RED,
isShow=state})end function checkHasApply(self)if not g.mainData_TM.legionCrossServerData:getGuildID()then return end if
self._all_apply_num then if self._all_apply_num>0 then local mypost=g.mainData_TM.legionCrossServerData:getGuildMemberType()
local canadd=g.databaseManager_TM.clanCrossServerPrivilegeReader:canAddmember(mypost)if canadd then return true end end
end end function onRpNodeRootChange(self,isShow)sendNotification(g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst_TM.MAIN_MENU_LEGION_CROSS_SERVER,
isShow=isShow})end function creatRpNode(self)self.rpNode_root=RpNode:new()self.rpNode_root:setRootChangeCallback(
function(b)self:onRpNodeRootChange(b)end)self.rpNode_apply=RpNode:new()self.rpNode_apply:setLeafCheckCallback(function()
return self:checkHasApply()end)self.rpNode_root:addChild(self.rpNode_apply)self.rpNode_root:getState()end end end,true)
_R("game/game_TM/gamedata_TM/LegionCrossServerRenameData/LegionCrossServerRenameData",function(...)module(...,_SC
"BindableData",_PS)RenameDto=require("game.game_TM.gamedata_TM.LegionCrossServerRenameData.dto.RenameDto")
LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")function ctor(a)super.ctor(a)local b=
function(b)a:pushUpdateNameList(b)end g.network:regPushCallback(g.netConst_TM.SC_LEGIONCROSS_SERVER_RENAME_USEVOUCHER,b)
end function methodName(a)return g.netConst_TM.CS_LEGIONCROSS_SERVER_RENAME_GETINFO end function isFunctionOpen()return
true end function pushUpdateNameList(a,b)a.sameList=b.sameList a.sameNum=b.sameNum a:updateRedState()sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_RENAME_UPDATE_NAMELIST)
end function parseData(a,b)if type(b)~="table"then return end a.data=b a.selfReward=b.selfReward a.sameNum=b.sameNum a.sameList
=b.sameList a.createTime=b.createTime a:initData()a:updateRedState()end function countSamePrefixCountWithStr(a,b,c)local
function d(a)if not a then return 1 end if a<=0x7F then return 1 end if a>=0xC2 and a<=0xDF then return 2 end if a>=0xE0
and a<=0xEF then return 3 end if a>=0xF0 and a<=0xF4 then return 4 end return 1 end local function e(a)if type(a)~=
"string"or a==""then return 0 end local b,c,e=1,0,#a while b<=e do local f=d(a:byte(b))b=b+f c=c+1 end return c end
local function f(a,b)if type(a)~="string"or b<=0 then return""end local c,e,f=1,#a,0 while c<=e and f<b do local g=d(a:byte(
c))c=c+g f=f+1 end return a:sub(1,c-1)end if type(b)~="table"or not c or e(c)<2 then return 0 end local g=f(c,2)local h=
0 for i,j in ipairs(b)do if type(j)=="string"and e(j)>=2 then local k=f(j,2)if k==g then h=h+1 end end end return h end
function initData(a)a.tokenData={}local b=a:getAllDbData()for c,d in ipairs(b)do local e={}e.id=d.id e.db=d local f=
RenameDto:new()f:initData(e)table.insert(a.tokenData,f)end end function getAllDtos(a)return a.tokenData or{}end function
updateRedState(a)local b=a:getFuncRedPoint()sendNotification(g.noteConst_TM.NOTE_LEGION_CROSS_SERVER_RENAME_RED,{key=
LegionCrossServerConst.LEGION_CROSS_SERVER_BUILD_RENAME_ID,isShow=b})end function isGainAll(a)if not g.mainData_TM.legionCrossServerData:getGuildID()
then return end if not a.tokenData or#a.tokenData==0 then return false end for b,c in ipairs(a.tokenData)do if not c:isGetGet()
then return false end end return true end function getFuncRedPoint(a)if not g.mainData_TM.legionCrossServerData:getGuildID()
then return end if not a.tokenData or#a.tokenData==0 then return false end for b,c in ipairs(a.tokenData)do if c:isShowRedPoint()
then return true end end return false end function getActRemainTime(a)local b=a.createTime or g.mainData_TM.legionCrossServerData.create_time
local c=g.databaseManager_TM.clanCrossServerReader:getRowById(1).duration local d=g.timeManager:getServerTime()return(
math.floor(b+c-d))end function isActOpen(a)return a:getActRemainTime()>0 end _BT(_M,"getOpenSwitchEnums",689)function
getDbReader(a)if not a._reader then a._reader=g.databaseManager_TM.clanCrossServerRenameReader end return a._reader end
_B(_M,"getAllDbData",5956,"getDbDataById",2036)end)_R(
"game/game_TM/gamedata_TM/LegionCrossServerRenameData/dto/RenameDto",function(...)module(...,seeall("lib.Class"),_PS)
RewardState={CAN_RECEIVE=1,NOT_ACHIEVED=2,RECEIVED=3,}_B(_M,"ctor",950)function isGetGet(a)if not g.mainData_TM.legionCrossServerRenameData.selfReward
then return false end for b,c in ipairs(g.mainData_TM.legionCrossServerRenameData.selfReward)do if c==a.id then return
true end end return false end function initData(a,b)a.id=b.id a.db=b.db a.isGet=a:isGetGet()a.state=RewardState.NOT_ACHIEVED
end function setGetGet(a,b)if g.mainData_TM.legionCrossServerRenameData and g.mainData_TM.legionCrossServerRenameData.selfReward
then table.insert(g.mainData_TM.legionCrossServerRenameData.selfReward,a.id)end a.isGet=b end function getRewardState(a,
b)local c=g.mainData_TM.legionCrossServerRenameData.sameNum or 0 if a:isGetGet()then a.state=RewardState.RECEIVED elseif
c>=(a.db and a.db.num or 0)then a.state=RewardState.CAN_RECEIVE else a.state=RewardState.NOT_ACHIEVED end return a.state
end function isShowRedPoint(a)return a:getRewardState()==RewardState.CAN_RECEIVE end end)_R(
"game/game_TM/gamedata_TM/MainData",function(...)module(...,seeall("game.gamedata.MainData"),_PS)_M=getfenv(1)_isTM=true
function creatData(self,path,fieldName)local ctx=package.loaded["core.TMContext"]or package.loaded["core/TMContext"]or
rawget(_G,"TMContext")if type(ctx)~="table"then return super.creatData(self,path,fieldName)end local wasActive=ctx.isActive()
if not wasActive then ctx.enter()end local ok,res=xpcall(function()if type(ctx.withProtectedMainlinePushes)=="function"
then return ctx.withProtectedMainlinePushes(function()return super.creatData(self,path,fieldName)end)end return super.creatData(
self,path,fieldName)end,debug.traceback)if not wasActive then ctx.exit()end if not ok then error(res,2)end return res
end end)_R("game/game_TM/gamedata_TM/OpenSwitchData",function(...)module(...,seeall("game.gamedata.OpenSwitchData"),_PS)
_isTM=true function addBindable(a)local b=a:_mainData()a._curLevel=b.userdata.level b.userdata:bindSetter("level",a.openSwitchByLvl,
a)end end)_R("game/game_TM/gamedata_TM/PlayerTitleData",function(...)module(...,_SC"BindableData",_PS)FormationTipUtil=
_RT"heroFormation.FormationTipUtil"AttrCalculateUtil=_RT"heroFormation.AttrCalculateUtil"AdRpNode=_RS"redPoint.AdRpNode"
_B(_M,"ctor",3568)function toString(a)return"playerTitleData_TM"end _BT(_M,"methodName",321)function parseData(a,b)if
type(b)~="table"then b={}end local c={}for d,e in pairs(type(b.titleArr)=="table"and b.titleArr or{})do c[tonumber(d)]=e
end local f=g.databaseManager_TM.playerTitleReader local h=g.databaseManager_TM.achievementPlayerTitleReader local i=f:getAllIds()
local j={{},{},{},{}}for k,l in ipairs(i)do local m=f:getRowById(l)local n=h:getRowById(m.achievement_id)if c[l]then a.titleData[
l]=c[l]a.titleData[l].titleCData=m a.titleData[l].achieveCData=n if a.titleData[l].time~=0 then g.attrUtil:addAttrs(a.attrMap,
m.open_attr)end else a.titleData[l]={time=0,data=0,target_num=n.target_num}a.titleData[l].titleCData=m a.titleData[l].achieveCData
=n end table.insert(j[m.type],l)end a.typeMap=j a:setShowTitle(b.equipTitle)a:setAttrTitle(b.equipAttrTitle)a:refreshEquipTimer()
a.achievementToTitleTb=f:createAchievementToTitleTb()g.network:regPushCallback(g.netConst_TM.SC_PLAYER_TITLE_ACHIEVEMENT_CHG,
function(b)a:onAchievementChg(b)end)a:createRedPTree()end _BT(_M,"initRedPData",5883)_B(_M,"createRedPTree",6982,
"getRedPoint",2253,"sortTitleList",6987,"getSortWeight",5616)_BT(_M,"refreshEquipTimer",8151)function onAchievementChg(a,
b)for c,d in pairs(b)do local e=tonumber(c)local f=a.titleData[a.achievementToTitleTb[e]]if not f then return end if f.data
>=f.target_num then else f.data=d.data if f.data>=f.target_num then if f.titleCData.is_infinite==0 and f.time~=0 then f.data
=0 f.time=g.timeManager:getServerTime()else f.data=f.target_num end g.moduleManager.open(g.panelNameConst.playerTitleGetPanel,
a.achievementToTitleTb[e])a.redPoints[f.titleCData.type]:refreshState()sendNotification(g.noteConst_TM.PLAYER_TITLE_REDP_CHG)
end end end sendNotification(g.noteConst_TM.PLAYER_TITLE_TITLE_DATA_CHG)end _B(_M,"checkTitleAct",5817,"getEquipData",
6121)function equipTitleShow(a,b,c)g.network:sendMsg(g.netConst_TM.CS_PLAYER_TITLE_EQUIP,function(d,e)a:onEquipTitleShow(
d,b,c)end,{b})end _BT(_M,"onEquipTitleShow",4898)function equipTitleAttr(a,b,c)g.network:sendMsg(g.netConst_TM.CS_PLAYER_TITLE_EQUIP_ATTR,
function(d,e)a:onEquipTitleAttr(d,b,c)end,{b})end _BT(_M,"onEquipTitleAttr",7179)function activateTitle(a,b,c)local d=a.titleData[
b]if d.data<d.target_num then g.alertSuspend:showAlert(lang("translate_1216"))else g.network:sendMsg(g.netConst_TM.CS_PLAYER_TITLE_ACTIVATE,
function(d,e)a:onActivateTitle(d,b,c)end,{b})end end _BT(_M,"onActivateTitle",7724)_B(_M,"getAttr",5070,
"getMainHeroAttr",2774)function setShowTitle(a,b)a.equipShow=tonumber(b)or 0 end _B(_M,"setAttrTitle",6582)_BT(_M,
"isFunctionOpen",2273)function getMyTitle(a)return a.equipShow end end)_R("game/game_TM/gamedata_TM/PloyData",function(
...)module(...,_SC"BindableData",_PS)PloyItem=_RT"ploy.PloyItem"PloyProxy=_RT"ploy.PloyProxy"sortList={11,19,14,15,34,35,
37,38,82,85,111,109,114,115,149,150,154,155,158,159,168,169}sortTable={}_B(_M,"ctor",5348)function methodName(a)return g.netConst_TM.CS_PLOY_GETINFO
end _B(_M,"parseData",5937)_BT(_M,"initPloy",7410)function getOpenSwitchEnums(a)return{g.openSwitchConst_TM.NODE_257}end
_B(_M,"getAttrs",7360,"setCalculateFlag",114,"getAttr",1353)_BT(_M,"setPloy",7670)function regNote(a)g.network:regPushCallback(
g.netConst_TM.SC_PLOY_UNLOCK,function(b)a.slots=toarray(b)sendNotification(g.noteConst_TM.NOTE_PLOY_UPDATE)end)end _BT(
_M,"checkRedPoint",6686)end)_R("game/game_TM/gamedata_TM/SuperMapData",function(...)module(...,_SC"BindableData",_PS)
RpNode=_RS"redPoint.RpNode"GiftDto=_RM"superMap.mapView.mapDto.giftDto.GiftDto"function ctor(a,...)super.ctor(a,...)a.itemBuyNum={}a.productData={}g.network:regPushCallback(
g.netConst_TM.SC_CROSSGUILDWAR_BUYUPDATA,function(b)a:_pushBuySuccessHandler(b)end)end function toString(a)return
"SuperMapData"end _BT(_M,"getOpenSwitchEnums",687)_B(_M,"isFunctionOpen",8)function methodName(a)return g.netConst_TM.CS_CROSSGUILDWAR_GET_BASEINFO
end _B(_M,"methodArgs",2)function parseData(a,b)if type(b)~="table"then return end a:push2FixedTimeRefreshData()a.status
=b.status a.itemBuyNum=type(b.buy_item_num)=="table"and b.buy_item_num or(type(b.itemBuyNum)=="table"and b.itemBuyNum or{}) a.Condition={1,2,3}a:setCondition(b)a.member_type=b.member_type or 3 a.condidate=b.condidate
or{}a:setPromotedList(b.promoted)a.bf_index={}if b.round~=nil then a.bf_index[b.round]=b.bf_index end a.rank_list={}for
c=1,5 do a.rank_list[c]={}end if b.rank_list and b.rank_list.rank_list then a.rank_list[1]=b.rank_list.rank_list end a.isPass
=false a.proceed=b.proceed end function getIsPass(a)return a.isPass end function setIsPass(a,b)a.isPass=b end function
parseGiftInfo(a,b)a.productData={}for c,d in pairs(b)do local e={}for f,g in pairs(d)do local h=GiftDto:new(g)e[tostring(
f)]=h end a.productData[tostring(c)]=e end if not a.rpNode_root then a:creatRpNode()end end _B(_M,"getGiftDto",2795,
"getTotalGainNum",4402,"getGainedNum",4950)function setGainSt(a,b,c)local d=a.productData[b]if d then local e=d[c]if e
then e.can_recv=false end end end function setSpeedUpCost(a,b)a.speed_up_cost=b end function getSpeedUpCost(a)local b=g.databaseManager_TM.clanContendReader:getRowById(
1)return a.speed_up_cost or b.gold_walk end _B(_M,"creatRpNode",4918)_BT(_M,"onRpNodeRootChange",943)function
isCheckClanCoinRedPoint(a)local b="3"local c=a:getTotalGainNum(b)local d=a:getGainedNum(b)return c>d end _B(_M,
"refreshStage",1308)function setBfIndex(a,b,c)a.bf_index[c]=b end function getBfIndex(a,b)return a.bf_index[b]end
function setLegionInfo(a,b)a.legionInfo=b end _B(_M,"getLegionInfo",4618)function setCurPage(a,b)a.curPage=b end
function getCurPage(a)return a.curPage end _B(_M,"getCondidateList",4343)function setPromotedList(a,b)a.promoted={}for c,
d in pairs(b or{})do for e,f in pairs(d)do for g,h in ipairs(f)do a.promoted[#a.promoted+1]=h end end end end _B(_M,
"getromotedList",4344)_BT(_M,"getSelfRankInfo",5011)function getRankList(a,b)return a.rank_list[b]end function
setRankList(a,b,c)a.rank_list[c]=b or{}end _B(_M,"isLeader",1219)function getCondition(a)return a.Condition end _B(_M,
"setCondition",5660)function canJoin(a)return a.status==4 end _B(_M,"getIsSign",2146)function setIsSign(a)a.status=2 end
_B(_M,"isConditionReach",5272)function getMatchConfigDB(a)local b={}b.function_begin=20240304 b.week_battle_day={1,2,3,4,
5}b.last_days=7 b.process={{112000,112100},{112100,112200},{112200,114540}}b.protected_mode=10 b.enter_battlefield=10 b.total_number
=1 b.total_combat_power=100 b.sign_in_num=1000 return g.databaseManager_TM.clanContendReader:getRowById(1)end function
_pushBuySuccessHandler(a,b)local c=function()if a.delay_timer then g.timerManager:removeTimer(a.delay_timer)end a.delay_timer
=nil local c=g.databaseManager_TM.directRechargReader:getRowById(b.product_id)if b.buy_num and c.limit_type~=1 then if
not a.itemBuyNum[tostring(b.product_id)]then a.itemBuyNum[tostring(b.product_id)]=0 end a.itemBuyNum[tostring(b.product_id)]
=a.itemBuyNum[tostring(b.product_id)]+b.buy_num end if b.voucher_num>0 then g.alertManager:showAlert(lang(
"translate_2672"),function(...)end,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)return end local d=a:getRechargeReward(
b.product_id)g.rewardManager_TM:addRewardsByFixTb(d,false)g.moduleManager.open(g.panelNameConst_TM.gainItemListInfoPanel,
d)sendNotification(g.noteConst_TM.NOTE_DIRECT_RECHARGE_REFRESH)end a.delay_timer=g.timerManager:addTimer(.1,nil,c,1)end
function getRechargeReward(a,b)local c=g.databaseManager_TM.directRechargReader:getRowById(b)local d=c["reward"]return d
end function checkOnHookRedPoint(a,b)if not b then b=a.proceed end if b.build_code~=3 then return false end local c=g.databaseManager_TM.clanContendReader:getRowById(
1)local d=c.onHook_upperLimit local e=c.onHook_lowerLimit local f=g.timeManager:getServerTime()local h=math.floor((f-b.start_time)
/e)if h>0 then return true else return false end end end)_R("game/game_TM/gamedata_TM/SuperMapTaskData",function(...)
module(...,_SC"BindableData",_PS)SuperMapNetwork=_RT"superMap.SuperMapNetwork"LegionCrossServerConst=require(
"game.game_TM.consts_TM.LegionCrossServerConst")function ctor(a)super.ctor(a)a._taskTypeDatas={}a.taskDatas={}a.network=
SuperMapNetwork:ins()a.network:regPushCallback(g.netConst_TM.SC_CROSSGUILDWAR_TASKNOTIFY,function(b)a:taskNotify(b)end)
end function taskNotify(a,b)for c,d in pairs(b)do local e=a:getTaskListByType(tonumber(c))for f,h in pairs(e)do local i=
a:getTaskDataByTaskId(h["id"])i[1]=d end end sendNotification(g.superMapConst_TM.CC_NOTE_MAP_TASK_RP)end _BT(_M,
"getOpenSwitchEnums",687)_B(_M,"isFunctionOpen",8)function methodName(a)return g.netConst_TM.CS_CROSSGUILDWAR_GETTASKINFO
end function parseData(a,b)a.taskDatas=b a:updateRedState()end function getTaskDatas(a)return a.taskDatas end function
getTaskDataByTaskId(a,b)if not a.taskDatas[tostring(b)]then a.taskDatas[tostring(b)]={0,0}end return a.taskDatas[
tostring(b)]end _BT(_M,"updateRedState",3488)function getSuperMapTaskRpState(a)if type(a.taskDatas)~="table"then return
false end for b,c in pairs(a.taskDatas)do local d=g.databaseManager_TM.superMapTaskReader:getRowById(tonumber(b))if c[1]
>=d["num"]and c[2]==0 then return true end end return false end function getSuperMapTaskRpStateByType(a,b)if type(a.taskDatas)
~="table"then return false end for c,d in pairs(a.taskDatas)do local e=g.databaseManager_TM.superMapTaskReader:getRowById(
tonumber(c))if b==e["target_type"]and d[1]>=e["num"]and d[2]==0 then return true end end return false end function
getTaskListByType(a,b)if a._taskTypeDatas[b]then return a._taskTypeDatas[b]end a._taskTypeDatas[b]={}local c=g.databaseManager_TM.superMapTaskReader:getIdsByConditionStr(
string.format('type = "%d"',b))for d,e in pairs(c)do local f=g.databaseManager_TM.superMapTaskReader:getRowById(e)table.insert(
a._taskTypeDatas[b],f)end return a._taskTypeDatas[b]end end)_R("game/game_TM/gamedata_TM/TimeMachineTraderShopData",
function(...)module(...,_SC"BindableData",_PS)function toString(a)return"TimeMachineTraderShopData"end function ctor(a)g.network:regPushCallback(
g.netConst_TM.SC_TIME_MACHINE_PUSH_NORMAL_PAY,function(b)a:_pushBuySuccessHandler(b)end)end function
_pushBuySuccessHandler(a,b)local c=function()if a.delay_timer then g.timerManager:removeTimer(a.delay_timer)end a.delay_timer
=nil if b.voucherNum and b.voucherNum>0 then g.alertManager:showAlert(lang("translate_2672"),function(...)end,lang(
"friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)return end if tonumber(b.id)~=30 then a.chargeConfig=a:getChargeData()
g.rewardManager_TM:addRewardsByFixTb(a.chargeConfig[tonumber(b.id)].charge_reward_content,false)g.moduleManager.open(g.panelNameConst_TM.gainItemListInfoPanel,
a.chargeConfig[tonumber(b.id)].charge_reward_content)a:addGiftInfoBuyNumByID(b.id,1)else a.fund_high=true a:checkRPFun()end
sendNotification(g.noteConst_TM.NOTE_TIME_MACHINE_PAY_CHANGE)end a.delay_timer=g.timerManager:addTimer(0.01,nil,c,1)end
function methodName(a)return g.netConst_TM.CS_TIME_MACHINE_TRADER_GETINFO end function parseData(a,b)if type(b)~="table"
then return end a.fund_exp=0 a.gift_info=a.gift_info or{}for c,d in pairs(b)do a[c]=d end a.fund_exp=tonumber(a.fund_exp)
or 0 a.fundLv=0 a:setFundLevel()a:checkRPFun()a:push2FixedTimeRefreshData()end function fixedTimeRefreshData(a)a:resetState()
sendNotification(g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst_TM.MAIN_MENU_XINGSHANG,isShow=true,isAct=
true})end function addFundExpNum(a,b)if a.fund_exp==nil then a.fund_exp=0 end a.fund_exp=a.fund_exp+b a:setFundLevel()a:checkRPFun()
end function getFundInfoBuyNumByID(a,b)if not a.fund_info[tostring(b)]then return{normal=false,high=false}end return a.fund_info[
tostring(b)]end function addFundInfoBuyNumByID(a,b)if a.fund_high then a.fund_info[tostring(b)].normal=true a.fund_info[
tostring(b)].high=true else a.fund_info[tostring(b)].normal=true end end function getGiftInfoBuyNumByID(a,b)return(type(a.gift_info)=="table"and tonumber(a.gift_info[
tostring(b)]))or 0 end function addGiftInfoBuyNumByID(a,b,c)a.gift_info=type(a.gift_info)=="table"and a.gift_info or{}a.gift_info[tostring(b)]=(tonumber(a.gift_info[tostring(b)])or 0)+(tonumber(c)or 1)end
function checkRPFun(a)sendNotification(g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst_TM.MAIN_MENU_XINGSHANG,
isShow=a:refreshRP(),isAct=true})end function refreshRP(a)if a:checkGiftRPFun()then return true end for b,c in pairs(
type(a.fund_info)=="table"and a.fund_info or{})do if(tonumber(b)or 0)<=(tonumber(a.fundLv)or 0)then if not c["normal"]
then return true end if a.fund_high and not c["high"]then return true end end end return false end function
checkGiftRPFun(a)if type(a.gift_info)=="table"and a.gift_info["1"]and a.gift_info["1"]<1 then return true end return
false end function setFundLevel(a)local b=tonumber(a.fund_exp)or 0 for c,d in ipairs(a:getFundData())do if d["exp"]<=b
then a.fundLv=d["level"]end end end _BT(_M,"getFundData",5638,"getChargeData",5635)end)_R(
"game/game_TM/gamedata_TM/TreasureBoxData",function(...)module(...,_SC"BindableData",_PS)function toString(a)return
"TreasureBoxData_TM"end function methodName(a)return g.netConst_TM.CS_TIME_MACHINE_TREASUREBOX_GETINFO end function
parseData(a,b)a.data=a:_cloneTable(b)if not hasNotification(g.noteConst_TM.BAG_DATA_CHANGE,a)then regNotification(g.noteConst_TM.BAG_DATA_CHANGE,
a.checkRPFun,a)end a:checkRPFun()end function _cloneTable(a,b)local c={}if type(b)~="table"then return c end for d,e in
ipairs(b)do local f={}for g,h in pairs(e)do f[g]=h end c[d]=f end return c end _BT(_M,"getTBoxDBLevelData",5637,
"getTBoxDBData",5636)function checkRPFun(a)sendNotification(g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst_TM.MAIN_MENU_KAIBAOXIANG,
isShow=a:redPointFun()})end function redPointFun(a)for b,c in ipairs(a:getTBoxDBData())do local d=g.mainData_TM.bagData:getNumByTempId(
c["itemCost"][1][2])if d>0 then return true end local e=type(a.data)=="table"and a.data[b]or nil local f=(e and e.level)
and a:getTBoxDBLevelData()[e.level+1]or nil if e and f and f["BoxLevelExp"..b]<(tonumber(e.exp)or 0)then return true end
end return false end end)_R("game/game_TM/gamedata_TM/UserSexTransferData",function(...)module(...,_SC"BindableData",_PS)
function ctor(a)super.ctor(a)a.count=0 end function isFunctionOpen(a)return g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_106)
end function methodName(a)return"tmTransferSex.getInfo"end _B(_M,"parseData",3112)function setCount(a,b)a.count=b end
function getCount(a)return a.count end end)_R("game/game_TM/gamedata_TM/WorldChampionData",function(...)module(...,
seeall("game.gamedata.WorldChampionData"),_PS)_isTM=true WorldChampionConst=require(
"game.game_TM.consts_TM.WorldChampionConst")WorldChampionStateDto=require(
"game.game_TM.struct_TM.worldChampion.WorldChampionStateDto")WorldChampionHeroDto=require(
"game.game_TM.struct_TM.worldChampion.WorldChampionHeroDto")WorldChampionPromotionHeroDto=require(
"game.game_TM.struct_TM.worldChampion.WorldChampionPromotionHeroDto")function supportSuccess(a,b,c)super.supportSuccess(
a,b,c)a:sendNoteToRoyalCity()end function methodName(a)return g.netConst_TM.CS_TM_WORLD_CHAMPION_GETINFO end function
parseData(a,b)if type(b)~="table"then return end a:push2FixedTimeRefreshData()if b.ret=="data_empty"then a._isok=false
return end if b.ret=="not_open"and not b["begin_time"]then return end a.begin_time=b["begin_time"]a.grade=b["grade"]a.myPos
=b["pos"]a.round=b["round"]a.status=b["status"]a.support_pos=b["support_pos"]a.power=b.fight_force or 0 a.updatePowerTime
=b.update_fmt_time or 0 a._fight32Time=b.challenge_time or 0 a.praise_use_num=b["praise_use_num"]a.va_praise=b[
"va_praise"]a.can_challenge=b["can_challenge"]a._supportMap={}if b.support_pos~=0 then a._supportMap[WorldChampionConst.CONTEST_TIME_STATE_GET1]
=b.support_pos end if b.begin_time==0 then local c=a:getGameStartTimeAndNextTime()a._begainTime=c else a._begainTime=b.begin_time
end a:_initContestState(a._begainTime)a.cruStateDto=nil for d,e in pairs(a._contestStateMap)do e:printString()if e:isInStateTime()
then a.cruStateDto=e break end end if not a.cruStateDto then LuaAssert(sData,"擂台赛开始时间有误")return end local f=g.timeManager:getServerTime()
a:checkRedPoint()a:_addTrigerTimer()a._isok=true end function getDataState(a)return a._isok end function setShowStage(a,
b)a.isShowStage=b end function getShowStage(a)return a.isShowStage end function sendNoteToRoyalCity(a)a:checkRedPoint()
end function checkRedPoint(a)if a.isShowStage then return false end if not a:contestIsOpen()then return false end local
b=a:canCheer()local c=a:canChallenge()local d=true local e=g.mainData_TM.configData:getConfig("open_worldchampion_time")
if not e then return true end if g.timeUtil:checkTimeIsToday(e)then d=false end local f=d or b or c sendNotification(g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,{
key=g.menuConst_TM.MAIN_MENU_TM_WORLD_CHAMPION,isShow=f})end function isFunctionOpen(a)return a:contestIsOpen(false)end
function contestIsOpen(a,b,c)local d=a:getGameStartTimeAndNextTime()if g.timeManager:getServerTime()<d then if b then g.alertSuspend:showAlert(
lang("translate_4312"),nil,1)end return false end local e=g.databaseManager_TM.openSwitchReader:getRowById(g.openSwitchConst_TM.NODE_1003)[
"require_lv"]if g.mainData_TM.userdata.level<e then if b then g.alertSuspend:showAlert(string.format(lang(
"translate_4328"),e),nil,1)end return end return true end function getGameStartTimeAndNextTime(a)local b=g.mainData.timeMachineData:getTmStartTime()
local c=g.mainData.timeMachineData:getTmEndTime()local d=g.databaseManager_TM.worldChampionConfigReader:getDbByKey(
"first_startTime")local e=d[2]e=string.format("%06d",e)local f=tonumber(string.sub(e,1,2))local h=tonumber(string.sub(e,
3,4))local i=tonumber(string.sub(e,5,6))local j=d[1]*60*60*24 local k=b+j local l=g.timeUtil:getDateByTime(k)local m=g.timeUtil:getTimeByDate({
year=l.year,month=l.month,day=l.day,hour=f,min=h,sec=i})return m,c end function setMyPos(a,b)a.myPos=b end function
_posOf32ChangeHandler(a,b)a.csChangePosData={atkName=b.name,atkServerId=b.server_id}a.myPos=b.pos end function
updataPowerSuccess(a,b)a.updatePowerTime=g.timeManager:getServerTime()if a._herosMap and a._herosMap[a.myPos]then a._herosMap[
a.myPos].power=b.fight_force or a.power end if a._heroPromotionData then for c,d in pairs(a._heroPromotionData)do if d
and d["isMe"]and d:isMe()then d.power=b.fight_force or a.power break end end end a.power=b.fight_force or a.power end
function canCheer(a)if a:isInSupportTime()then if not a:isHasSupportByState(nil,1)then return true end end return false
end function canChallenge(a)if not a:contestIsOpen()then return false end if a.cruStateDto and a.cruStateDto.state then
return a.cruStateDto.state==WorldChampionConst.CONTEST_TIME_STATE_GET32 and a.can_challenge==1 end return false end
function getOpenSwitchEnums(a)return{g.openSwitchConst_TM.NODE_1003}end end)_R(
"game/game_TM/gamedata_TM/hunshiTechData/HunshiTechData",function(...)module(...,_SC"BindableData",_PS)
LegionCrossServerConst=require("game.game_TM.consts_TM.LegionCrossServerConst")HunshiTechDto=require(
"game.game_TM.gamedata_TM.hunshiTechData.HunshiTechDto")function ctor(a)super.ctor(a)a:setCalculateFlag()end _BT(_M,
"methodName",330)function parseData(a,b)a.data=type(b)=="table"and b or{}a.techDatas={}local c=a:getAllDbData()for d,e
in ipairs(c)do local f=a.data[tostring(e.id)]or{}local g=HunshiTechDto:new(e,f)g:initData(e,f)a.techDatas[e.id]=g end a:setCalculateFlag()
end function getAllTechDto(a)return a.techDatas or{}end function getTechInfoById(a,b)return a.techDatas[b]end function
getTechRedPoint(a)local b=g.databaseManager.currentConfigReader:getRowById(1)local c=b.technology_item local d,e=g.spendManager_TM:checkIsEnoughByInfo(
c[1][1],0,false)local f=false local h=a:getAllTechDto()for i,j in ipairs(h)do if a:isUnLockUpgrade(j)then f=true break
end end local k=false if(e>0)then k=true else k=false end return f and k end _BT(_M,"updateRedState",3489,
"getOpenSwitchEnums",689,"getDbReader",2429)_B(_M,"getAllDbData",5956,"getMaxGroup",4500,"getDbDataById",2036,
"isUnLockUpgrade",6871,"unLockUpgradeArr",7252)_BT(_M,"getAttrs",6520)_B(_M,"setCalculateFlag",114,"getAttr",3255)end)_R(
"game/game_TM/gamedata_TM/hunshiTechData/HunshiTechDto",function(...)module(...,seeall("lib.Class"),_PS)
HunshiTechAttrDto=require("game.game_TM.gamedata_TM.hunshiTechData.HunshiTechAttrDto")_B(_M,"ctor",950,"initData",4568,
"initAttrDto",1873)function getUpgradeMaxLv(a)return a.dbData.skill_lvSkill end _B(_M,"isUpgradeMaxLv",876,
"getNextStarUpLv",1828,"getUpgradeTotalExp",3204,"getUpgradeNeedExp",3701,"getUpgradeCost",36)_BT(_M,
"getUpgradeCostToNext",6242)_B(_M,"_calculateAttr",5253,"getAllAttrMap",718,"getGiftData",6897)end)_R(
"game/game_TM/gamedata_TM/shopData/BaseShopData",function(...)module(...,seeall("game.gamedata.shopData.BaseShopData"),
_PS)_isTM=true ShopItem=_RT"shop.components.item.ShopItem"function getConstFreeTimes(a)local b=a.shopConfig or(a:_shopMgr()
and a:_shopMgr():findDBShopConfigById(a:getShopType()))return(b and tonumber(b.free_times))or 0 end function
getRefreshMaxNum(a)local b=a.shopConfig or(a:_shopMgr()and a:_shopMgr():findDBShopConfigById(a:getShopType()))return(b
and tonumber(b.refresh_time_limit))or 0 end end)_R("game/game_TM/gamedata_TM/shopData/ShopTowerData",function(...)module(
...,seeall("game.game_TM.gamedata_TM.shopData.BaseShopData"),_PS)function toString(a)return"ShopTowerData"end _B(_M,
"getOpenSwitchEnums",37)function getShopType(a)return g.shopConst.SHOP_TYPE_TOWER end function setShopBind(a)super.setShopBind(
a)g.mainData_TM.dotaData:bindSetter("normal_max_layer",a.shopRed,a)end _B(_M,"getShopData",8060)end)_R(
"game/game_TM/gamedata_TM/shopData/ShopTreasureData",function(...)module(...,seeall(
"game.game_TM.gamedata_TM.shopData.BaseShopData"),_PS)function toString(a)return"ShopTreasureData"end _B(_M,
"getOpenSwitchEnums",37)function getShopType(a)return g.shopConst_TM.SHOP_TYPE_TREASURE end function setShopBind(a)super.setShopBind(
a)end _B(_M,"getShopData",8060)end)_R("game/game_TM/gamedata_TM/tm/tmArenaData/TmArenaData",function(...)module(...,_SC
"BindableData",_PS)TmArenaUserDto=require("game.game_TM.gamedata_TM.tm.tmArenaData.TmArenaUserDto")RpNode=_RS
"redPoint.RpNode"_B(_M,"ctor",1020)function regPush(a)g.network:ins():regPushCallback(g.netConst_TM.SC_TM_ARENA_REFRESHWINNER,
function(b)a:onPushRefreshWinner(b)end)end function unRegPush(a)g.network:ins():removePushCallback(g.netConst_TM.SC_TM_ARENA_REFRESHWINNER)
end function getOpenSwitchEnums(a)return{g.openSwitchConst_TM.NODE_1002}end function isFunctionOpen(a)return g.mainData_TM.openSwitchData:isAlreadyOpen(
g.openSwitchConst_TM.NODE_1002,false)end function methodName(a)return g.netConst_TM.CS_TM_ARENA_GETINFO end function
parseData(a,b)a.data=b if type(a.data)~="table"then return end if a.data.err~='ok'then if a.data.err=='regroup'then
elseif a.data.err=='close'then elseif a.data.err=='no team'then end return end a.atkNum=a.data.atkNum a.curStage=a.data.curStage
a.rankInfo=a.data.rankInfo a.isRecDay=a.data.isRecDay a.isRecClg=a.data.isRecChallenge a.topInfoDtos={}a:paserTopInfo(a.data.topInfo)
if not a.rpNode_root then a:creatRpNode()end a:refreshStage()end function getAllUserDto(a)return a.topInfoDtos or{}end
function paserTopInfo(a,b)for c,d in ipairs(b)do local e=TmArenaUserDto:new()e:initData(d)table.insert(a.topInfoDtos,e)
end table.sort(a.topInfoDtos,function(a,b)return a.rank<b.rank end)end function onPushRefreshWinner(a,b)local c=a:getAllUserDto()
if#c<3 then local d=TmArenaUserDto:new()d:initData(b)table.insert(a.topInfoDtos,d)else for e,f in ipairs(c)do if f.rank
==b.rank then f:updateData(b)break end end end sendNotification(g.noteConst_TM.NOTE_TM_ARENA_REFRESHWINNER)end _B(_M,
"getArenaDbData",2)function getArenaConfigDb(a)return g.databaseManager_TM.tmArenaConfigReader:getRowById(1)end function
getCurStage(a)return a.data.curStage or 1 end function addChallengeNum(a,b)a.atkNum=a.atkNum+b end function getFreeNum(a)
local b=a:getArenaConfigDb()local c=b.free_num or 0 local d=(((c-a.atkNum)>0)and{(c-a.atkNum)}or{0})[1]return c,d end
function getItemCost(a)local b=a:getArenaConfigDb()local c=b.item_consume[1]return c end function creatRpNode(a)a.rpNode_root
=RpNode:new()a.rpNode_root:setRootChangeCallback(function(b)a:onRpNodeRootChange(b)end)a.rpNode_root:setLeafCheckCallback(
function()return a:isCheckEntranceRedPoint()end)a.rpNode_1=RpNode:new()a.rpNode_1:setLeafCheckCallback(function()return
a:checkRpNode1()end)a.rpNode_root:addChild(a.rpNode_1)a.rpNode_2=RpNode:new()a.rpNode_2:setLeafCheckCallback(function()
return a:checkRpNode2()end)a.rpNode_3=RpNode:new()a.rpNode_3:setLeafCheckCallback(function()return a:checkRpNode3()end)a.rpNode_root:addChild(
a.rpNode_3)end function onRpNodeRootChange(a,b)sendNotification(g.menuConst_TM.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst_TM.CAMPAIGN_TM_ARENA})
end _B(_M,"refreshStage",1308)function checkRpNode1(a)local b,c=g.mainData_TM.tmArenaData:getFreeNum()return c>0 end
function checkDayRedPoint(a)if a.isRecDay==0 then return true end return false end function checkRankRedPoint(a)for b,c
in ipairs(a.rankInfo)do if c.isRewardRec==false then return true end end return false end function checkRpNode2(a)return
a:checkDayRedPoint()or a:checkRankRedPoint()end function checkRpNode3(a)local b,c=a:getFreeNum()if a.isRecClg==0 and c<=
0 then return true end return false end function isSubGroup(a)local b=g.timeManager:getServerTime()local c=g.timeUtil:getToday0AmTimeStamp(
b)local d=c+1*60*60 local e=d-b if b>=c and b<d then return true end return false end function getRedPoint(a)if a.data
and a.data.err=='ok'then if a:isSubGroup()then return false end return a:checkRpNode1()or a:checkRpNode2()or a:checkRpNode3()
end end function resetData(a)a.atkNum=0 end _B(_M,"dispose",1003)end)_R(
"game/game_TM/gamedata_TM/tm/tmArenaData/TmArenaUserDto",function(...)module(...,seeall("lib.Class"),_PS)_B(_M,"ctor",
950)function initData(a,b,c)a.item_date=b a.rank=b.rank a.server_id=b.server_id a.pid=b.pid a.utid=b.utid a.uname=b.uname
a.fight_force=b.fight_force a.dress_id=b.dress_id a.avatar_id=b.avatar_id a.quality=b.quality a.title_id=b.title_id a.guild_name
=b.guild_name a.uid=b.uid a.level=b.level end function getShowHeadData(a)local b={}b.utid=a.utid b.quality=a.quality b.dress_id
=a.dress_id b.avatar_id=a.avatar_id or 0 b.title_id=a.title_id return b end function getShowFormationData(a)local b={}b.server_id
=a.server_id b.pid=a.pid b.utid=a.utid b.uname=a.uname b.fight_force=a.fight_force b.dress_id=a.dress_id b.avatar_id=a.avatar_id
b.quality=a.quality b.title_id=a.title_id b.guild_name=a.guild_name b.uid=a.uid b.level=a.level return b end function
isSelf(a)if g.mainData_TM.userdata.server_id==a.server_id and g.mainData_TM.userdata.pid==a.pid then return true end
return false end function updateData(a,b)a.rank=b.rank a.server_id=b.server_id a.pid=b.pid a.utid=b.utid a.uname=b.uname
a.fight_force=b.fight_force a.dress_id=b.dress_id a.avatar_id=b.avatar_id a.quality=b.quality a.title_id=b.title_id a.guild_name
=b.guild_name end end)_R("game/game_TM/gamedata_TM/treasureData/TreasureBaseDto",function(...)module(...,seeall(
"lib.Class"),_PS)_B(_M,"ctor",950)function initData(a,b,c)a.id=b.id a.dbData=b a.isRec=c end _B(_M,"canRec",2)function
getSortValue(a)local b=a.id if a.isRec then b=0-a.id else if a:canRec()then b=100000-b else b=10000-b end end return b
end _B(_M,"updateData",36,"dispos",2)end)_R("game/game_TM/gamedata_TM/treasureData/TreasureCopyDto",function(...)module(
...,seeall("game.game_TM.gamedata_TM.treasureData.TreasureBaseDto"),_PS)TreasureConst=_RT"treasure.const.TreasureConst"
_B(_M,"ctor",950)function canRec(a)if a.isRec then return false end local b=tonumber(a.dbData and a.dbData.taskGoal)or 0
local c=g.mainData_TM and g.mainData_TM.treasureData and g.mainData_TM.treasureData.taskData or nil local d=tonumber(
type(c)=="table"and c[TreasureConst.TREASURE_TYPE_COPY])or 0 return d>=b end _B(_M,"dispos",224)end)_R(
"game/game_TM/gamedata_TM/treasureData/TreasureData",function(...)module(...,_SC"BindableData",_PS)TreasureCopyDto=
require("game.game_TM.gamedata_TM.treasureData.TreasureCopyDto")TreasureFcDto=require(
"game.game_TM.gamedata_TM.treasureData.TreasureFcDto")TreasureMHTDto=require(
"game.game_TM.gamedata_TM.treasureData.TreasureMHTDto")TreasureConst=_RT"treasure.const.TreasureConst"RpNode=_RS
"redPoint.RpNode"_B(_M,"ctor",1020)function regPush(a)g.network:ins():regPushCallback(g.netConst_TM.SC_TREASURE_DATACHANGE,
function(b)a:onPushRefreshTask(b)end)end function unRegPush(a)g.network:ins():removePushCallback(g.netConst_TM.SC_TREASURE_DATACHANGE)
end function getOpenSwitchEnums(a)return{g.openSwitchConst_TM.NODE_1004}end function isFunctionOpen(a)return g.mainData_TM.openSwitchData:isAlreadyOpen(
g.openSwitchConst_TM.NODE_1004,false)end function methodName(a)return g.netConst_TM.CS_TREASURE_GETINFO end function
parseData(a,b)if type(b)~="table"then return end a.taskData={}for c,d in pairs(type(b.data)=="table"and b.data or{})do a.taskData[
tonumber(c)]=d end local e=type(b.status)=="table"and b.status or{}a:paserCopyInfo(e)a:paserFcInfo(e)a:paserMHTInfo(e)if
not a.rpNode_root then a:creatRpNode()end a:refreshStage()end function getDataByType(a,b)if b==TreasureConst.TREASURE_TYPE_FC
then return a.fcDtos elseif b==TreasureConst.TREASURE_TYPE_COPY then return a.copyDtos elseif b==TreasureConst.TREASURE_TYPE_MHT
then return a.mhtDtos end end function isInArr(a,b,c)for d,e in ipairs(b)do if e==c then return true end end return
false end function paserFcInfo(a,b)a.fcDtos={}local c=a:getDbByType(1)for d,e in ipairs(c)do local f=TreasureFcDto:new()
local g=b[tostring(e.id)]f:initData(e,g)table.insert(a.fcDtos,f)end end function paserCopyInfo(a,b)a.copyDtos={}local c=
a:getDbByType(2)for d,e in ipairs(c)do local f=TreasureCopyDto:new()local g=b[tostring(e.id)]f:initData(e,g)table.insert(
a.copyDtos,f)end end function paserMHTInfo(a,b)a.mhtDtos={}local c=a:getDbByType(3)for d,e in ipairs(c)do local f=
TreasureMHTDto:new()local g=b[tostring(e.id)]f:initData(e,g)table.insert(a.mhtDtos,f)end end function getDbData(a)if a._tBeastDBData
then return a._tBeastDBData end a._tBeastDBData={}local b=g.databaseManager_TM.treasureProgresRewardReader local c=b:getAllIds()
for d,e in ipairs(c)do a._tBeastDBData[#a._tBeastDBData+1]=b:getRowById(e)end return a._tBeastDBData end function
getDbById(a,b)return g.databaseManager_TM.treasureProgresRewardReader:getRowById(b)end function getDbByType(a,b)local c=
a:getDbData()local d={}for e,f in ipairs(c)do if f.taskType==b then table.insert(d,f)end end return d end function
onPushRefreshTask(a,b)for c,d in ipairs(b)do for e,f in pairs(d)do a.taskData[tonumber(e)]=f end end a:refreshStage()
sendNotification(g.noteConst_TM.NOTE_TM_TREASURE_REFRESHFREE)end function creatRpNode(a)a.rpNode_root=RpNode:new()a.rpNode_root:setRootChangeCallback(
function(b)a:onRpNodeRootChange(b)end)a.rpNode_root:setLeafCheckCallback(function()return a:getRedPoint()end)end
function onRpNodeRootChange(a,b)sendNotification(g.menuConst_TM.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst_TM.MAIN_MENU_TM_TREASURE,
isShow=b,isAct=true})end function refreshStage(a)if not a:isFunctionOpen()then return end if a.rpNode_root then a.rpNode_root:updateState()
end end function checkRpNode1(a)local b=false for c,d in ipairs(a.fcDtos or{})do if d:canRec()then b=true break end end
return b end function checkRpNode2(a)local b=false for c,d in ipairs(a.copyDtos or{})do if d:canRec()then b=true break
end end return b end function checkRpNode3(a)local b=false for c,d in ipairs(a.mhtDtos or{})do if d:canRec()then b=true
break end end return b end function getRedPoint(a)return a:checkRpNode1()or a:checkRpNode2()or a:checkRpNode3()end _B(_M,
"dispose",1003)end)_R("game/game_TM/gamedata_TM/treasureData/TreasureFcDto",function(...)module(...,seeall(
"game.game_TM.gamedata_TM.treasureData.TreasureBaseDto"),_PS)TreasureConst=_RT"treasure.const.TreasureConst"_B(_M,"ctor",
950)function canRec(a)if a.isRec then return false end local b=tonumber(a.dbData and a.dbData.taskGoal)or 0 local c=g.mainData_TM
and g.mainData_TM.treasureData and g.mainData_TM.treasureData.taskData or nil local d=tonumber(type(c)=="table"and c[
TreasureConst.TREASURE_TYPE_FC])or 0 return d>=b end _B(_M,"dispos",224)end)_R(
"game/game_TM/gamedata_TM/treasureData/TreasureMHTDto",function()return function(...)module(...,seeall(
"game.game_TM.gamedata_TM.treasureData.TreasureBaseDto"),package.seeall)TreasureConst=require(
"game.game_TM.modules_TM.treasure.const.TreasureConst")function ctor(self,...)super.ctor(self,...)end function canRec(
self)if self.isRec then return false end local need_layer=tonumber(self.dbData and self.dbData.taskGoal)or 0 local td=g.mainData_TM
and g.mainData_TM.treasureData and g.mainData_TM.treasureData.taskData or nil local cur_layer=tonumber(type(td)=="table"
and td[TreasureConst.TREASURE_TYPE_MHT])or 0 return cur_layer>=need_layer end function dispos(self)super.dispose(self)
end end end,true)_R("game/gamedata/AchievementData",function(...)module(...,_SC"BindableData",_PS)TaskNote=_RC"TaskNote"
AchievementDto=_RS"achievement.AchievementDto"EnAchievementProxy=_RM"achievement.EnAchievementProxy"AdRpNode=_RS
"redPoint.AdRpNode"achievementList=nil score=nil function ctor(a)super.ctor(a)a.achievementList={}a.score=0 a._boxInfo={}
end function _achievementUpdate(a,b)if type(b)~="table"then return end for c,d in pairs(b)do if type(d.data)=="table"
then a:updateAchievementCompleteNum(d.achieve_id,d.data[2])else a:updateAchievementCompleteNum(d.achieve_id,d.data)end
end sendNotification(TaskNote.ACHIEVEMENT_UPDATE_NOTE,b)a:_checkRedPoint()end function methodName(a)return g.netConst.CS_ACHIEVEMENT_INFO
end function isGotReward(a,b)local c=a:_getInfoById(b)if c.isGotReward==1 then return true end return false end function
getCompleteNum(a,b)local c=a:_getInfoById(b)return c.progress end function _checkSwitchOpen(a)return g.mainData.openSwitchData:isAlreadyOpen(
g.openSwitchConst.NODE_18)end function _initRedPoint(a)local b b=AdRpNode:new()b:setLeafCheckCallback(function()if not a:_checkSwitchOpen()
then return end for b,c in pairs(a.achievementList)do if not a:isGotReward(b)then local d=AchievementDto:new(b)if not d.isShow
or(d.targetNum~=0 and d.targetNum~=nil and d.targetNum>c.progress)then else return true end end end local e=g.databaseManager.achievementPointReader:getAllIds()
for f,h in pairs(e)do if not a:isBoxGotReward(h)then local i=g.databaseManager.achievementPointReader:getInfoById(h)if i.score
<=a.score then return true end end end return false end)b:setChangeCallback(function(a)sendNotification(TaskNote.RED_POINT_UPDATE_NOTE)
end)a.achievementRedP=b g.mainData.dayTaskData.taskRedP:addChild(b)end function _checkRedPoint(a)a.achievementRedP:refreshState()
end function getProgressInfoById(a,b)local c=AchievementDto:new(b)return a:getCompleteNum(b),c end function rewardGot(a,
b)local c=a:_getInfoById(b)c.isGotReward=1 a:_checkRedPoint()end function addScore(a,b)a.score=a.score+b a:_checkRedPoint()
end function updateAchievementCompleteNum(a,b,c)local d=a:_getInfoById(b)local e=d.progress d.progress=c end function
_getInfoById(a,b)local c=a.achievementList[b]if c==nil then c={}c.id=b c.progress=0 c.isGotReward=0 a.achievementList[b]
=c end return c end function parseData(a,b)if type(b)~="table"then return end a.score=tonumber(b.point)or 0 local c=type(
b.achievements)=="table"and b.achievements or{}for d,e in pairs(c)do if type(e)=="table"and e.achieve_id~=nil then local
f=a:_getInfoById(e.achieve_id)f.isGotReward=e.reward_send if e.reward_send==1 then local h=AchievementDto:new(e.achieve_id)
local i=h.targetNum and tonumber(h.targetNum)or 1 local j=tonumber(e.data)or 1 f.progress=math.max(i,j)else f.progress=
tonumber(e.data)or 1 end end end a:_initRedPoint()a:parseAchievementBoxInfo(b.have_receive)local function k(b)a:_achievementUpdate(
b)end if not a._isInited then g.network:regPushCallback(g.netConst.SC_ACHIEVEMENT_UPDATE,k,true)end a._isInited=true end
function fixedTimeRefreshData(a)a:initdata()end function getAllCompleteAchievement(a)local b={}for c in pairs(a.achievementList)
do if a:isGotReward(c)then b[#b+1]=c end end return b end function getCompleteAchievementNum(a)return#a:getAllCompleteAchievement()
end _B(_M,"getAchievementScore",95,"setBoxRewardGot",1591)function isBoxGotReward(a,b)return a._boxInfo[b]or false end
function parseAchievementBoxInfo(a,b)if b==nil then return end for c,d in pairs(b)do a._boxInfo[d]=true end a:_checkRedPoint()
end end)_R("game/gamedata/Act4YearMissionData",function(...)module(...,_SC"BindableData",_PS)AdRpNode=_RS
"redPoint.AdRpNode"STATE_NORMAL=1 STATE_REST=2 STATE_WEEKEND=3 function toString(a)return"act4YearMissionData"end
function methodName(a)return g.netConst.CS_ACT4YEARMISSION_GETINFO end _B(_M,"checkIsOpen",1339,"isFunctionOpen",264)
function getDbData(a)a.dbData=a.dbData or g.festivalManager:getDb(g.festivalConst.ACTIVITY_4YEAR_MISSION)return a.dbData
end function getDbConfig(a)if not a.dbConfig then local db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_4YEAR_MISSION)
a.dbConfig=db and db:getRowById(1)or nil end return a.dbConfig end function parseData(a,b)if not a:checkIsOpen()then
return end a.data=b a.redLoginTaskTag=true a.redLoginShopTag=true a:push2FixedTimeRefreshData()a:setCurRechargeGoldNum(g.mainData.userdata.gold_recharge_accum_all)
g.mainData.userdata:bindSetter("gold_recharge_accum_all",a.rechargeChange,a)g.network:regPushCallback(g.netConst.SC_ACT4YEARMISSION_PROGRESS,
function(b)a:onProgressChg(b)end)regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)end function
onRechargeAccum(a,b)if not a:checkIsOpen()then return end local c=b.data["num"]*10 a.data.rechargeGold=a.data.rechargeGold
+c sendNotification(g.noteConst.NOTE_ACT_4YEAR_MISSION_REFRESH_PANEL)end function rechargeChange(a)if not a:checkIsOpen()
then return end if type(a.data)~="table"then return end local b=((tonumber(g.mainData.userdata.gold_recharge_accum_all)
or 0)-(tonumber(a.cur_recharge_goldNum)or 0))a:setCurRechargeGoldNum(g.mainData.userdata.gold_recharge_accum_all)a.data.rechargeGold
=(tonumber(a.data.rechargeGold)or 0)+b sendNotification(g.noteConst.NOTE_ACT_4YEAR_MISSION_REFRESH_PANEL)end _B(_M,
"setCurRechargeGoldNum",574)function fixedTimeRefreshData(a)a.data.score=0 a.data.refresh_num=0 a.data.va_chest={}a.data.va_recharge
={}a.data.rechargeGold=0 a.data.task_finish=0 for b,c in pairs(a.data.tasks)do c.isGottenReward=0 c.progress=0 end
sendNotification(g.noteConst.NOTE_ACT_4YEAR_MISSION_REFRESH_PANEL)end function refreshTask(a,b)a.data.tasks=b a.data.refresh_num
=a.data.refresh_num+1 end function recieveTaskReward(a)a.data.task_finish=a.data.task_finish+1 end function
recieveBoxReward(a,b)a.data.va_chest[tostring(b)]=true end function exchangeReward(a,b,c)local d=tostring(b)if a.data.va_exchange[
d]then a.data.va_exchange[d]=a.data.va_exchange[d]+c else a.data.va_exchange[d]=c end end function recieveRechargeReward(
a,b)a.data.va_recharge[tostring(b)]=true end function addScore(a,b)a.data.score=a.data.score+b end _B(_M,
"getOpenSwitchEnums",37)function onProgressChg(a,b)for c,d in ipairs(b)do for e,f in ipairs(a.data.tasks)do if d[
"taskId"]==f.id then f.progress=d["progress"]end end end sendNotification(g.noteConst.NOTE_ACT_4YEAR_MISSION_PROGRESSCHANGE)
end function getRPstate(a)if a.redLoginTaskTag then if a:getIsHaveTaskCount()then return true end end if a.redLoginShopTag
then if a:getHaveExchange()then return true end end if a:getIsHaveRechargeReward()then return true end if a:getIsCanReceiveBox()
then return true end return false end function getHaveExchange(a)local b=a:getDbConfig()if not b or not b[
"exchange_times"]then return false end for c=1,#b["exchange_times"]do if a:getIsCanExchange(c)then return true end end
return false end function getIsCanExchange(a,b)local c=a:getDbConfig()if not c or not a.data then return false end local
d=c[string.format("exchange_price%d",b)]local e=a.data.va_exchange and a.data.va_exchange[tostring(b)]if d and g.costManager:isCostEnoughByList(
d)and(not e or e<c.exchange_times[b])then return true end return false end function getIsHaveTaskCount(a)local b=a:getDbConfig()
if not b or not a.data then return false end return(tonumber(a.data.task_finish)or 0)<(tonumber(b["mission_num"])or 0)
end function getIsHaveRechargeReward(a)local b=a:getDbConfig()if not b or not b["recharge_level"]then return false end
for d,e in ipairs(b["recharge_level"])do if a:getIsCanReceiveRecharge(d)then return d end end return false end function
getIsCanReceiveRecharge(a,b)local c=a:getDbConfig()if not c or not c["recharge_level"]or not a.data then return false
end local d=c["recharge_level"][b]return d~=nil and(tonumber(a.data.rechargeGold)or 0)>=d and not(a.data.va_recharge and
a.data.va_recharge[tostring(d)])end function getBoxNum(a)local b=a:getDbConfig()return(b and type(b["box"])=="table")and
#b["box"]or 0 end function getIsCanReceiveBox(a)for b=1,a:getBoxNum()do if a:getIsCanReceiveBoxById(b)then return true
end end return false end function getIsCanReceiveBoxById(a,b)local c=a:getDbConfig()if not c or type(c["box"])~="table"
or not c["box"][b]or not a.data then return false end if not(a.data.va_chest and a.data.va_chest[tostring(b)])then if c[
"box"][b]<=(tonumber(a.data.score)or 0)then return true end end return false end end)_R(
"game/gamedata/ActActiveCelebrationData",function(...)module(...,seeall("game.gamedata.base.BaseFestivalActivityData"),
_PS)TaskNote=_RC"TaskNote"_csMethodConst="CS_ACTIVE_CELEBRATION_GETINFO"_festivalConst="ACTIVITY_ACTIVE_CELEBRATION"
_openSwitchNode="NODE_194"function ctor(a)super.ctor(a)g.network:regPushCallback(g.netConst.SC_ACTIVE_CELEBRATION_UPDATE,
function(b)a:_pushBuySuccessHandler(b)end)end function _pushBuySuccessHandler(a,b)local c=function()if a.delay_timer
then g.timerManager:removeTimer(a.delay_timer)end a.delay_timer=nil if b.voucher then g.alertManager:showAlert(lang(
"translate_2672"),function(...)end,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)return end g.mainData.userdata:addVipExp(
b.vipExp)local c=a:getRechargeReward()g.rewardManager:addRewardsByFixTb(c,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,
c)a:dealRechargeData()sendNotification(g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_RECHARGE_REFRESH)end a.delay_timer
=g.timerManager:addTimer(1,nil,c,1)end function dealRechargeData(a)local b=a.info.activePoint local c=a:getDbData()a.info.recharge
=true for d in pairs(a.info.freeReward)do if b>=c[d].activity_exp then a.info.freeReward[d]=g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_TASK_CAN_RECEIVE
end end a:checkActiveCelebrationRP()end function isFunctionOpen(a)return a:actActiveCelebrationIsOpen()end function
actActiveCelebrationIsOpen(a)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_ACTIVE_CELEBRATION)then return
false end local b=g.databaseManager.openSwitchReader:getInfoById(g.openSwitchConst.NODE_194).require_lv return g.mainData.userdata.level
>=b end function parseData(a,b)a:push2FixedTimeRefreshData()if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_ACTIVE_CELEBRATION)
or b=="close"then Logger.showWarning("活跃庆典活动未开启！")return end a.info_changed=false a:dealData(b)a:_bindGoldRecharge(true)
if not hasNotification(g.act4YearConst.ADD_SCORE,a)then regNotification(g.act4YearConst.ADD_SCORE,a.addScore,a)end a:checkActiveCelebrationRP()
end function addScore(a,b)if not a:actActiveCelebrationIsOpen()then Logger.showWarning("活跃庆典活动未开启！")return end local c=a.info
if type(c)~="table"or type(b)~="table"or type(b.data)~="table"then return end c.activePoint=(tonumber(c.activePoint)or 0)+(tonumber(b.data.diff_score)or 0) local d=g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_TASK_UNFINISH
local e=g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_TASK_CAN_RECEIVE for f,h in ipairs(a:getDbData())do if c.activePoint
>=h.activity_exp and c.freeReward[f]==d then c.freeReward[f]=e end if c.recharge and c.activePoint>=h.activity_exp and c.rechargeReward[
f]==d then c.rechargeReward[f]=e end end a:setInfo(c)end function dealData(a,b)if type(b)~="table"then b={}end a.info=
type(a.info)=="table"and a.info or{}a.info.recharge=tonumber(b.recharge)or 0 a.info.freeReward={}for c,d in pairs(type(b.freeReward)
=="table"and b.freeReward or{})do a.info.freeReward[tonumber(c)or c]=d end a.info.rechargeReward={}for e,f in pairs(type(
b.rechargeReward)=="table"and b.rechargeReward or{})do a.info.rechargeReward[tonumber(e)or e]=f end a.info.activePoint=
tonumber(b.activePoint)or 0 end function setInfo(a,b)a.info=b a:checkActiveCelebrationRP()end function getRechargeReward(
a)local b={}for c,d in ipairs(a:getDbData()[1].goldrecharge1)do table.insert(b,d)end return b end function
checkActiveCelebrationRP(a)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ACTIVE_CELEBRATION,
isShow=a:actActiveCelebrationRP(),isAct=true,})end function checkHasCanReceiveReward(a)local b=g.actActiveCelebrationConst.ACT_ACTIVE_CELEBRATION_TASK_CAN_RECEIVE
for c,d in pairs(a.info.freeReward)do if d==b then return true end end for e,f in pairs(a.info.rechargeReward)do if f==b
then return true end end return false end function actActiveCelebrationRP(a)return a:actActiveCelebrationIsOpen()and a:checkHasCanReceiveReward()
end end)_R("game/gamedata/ActAllServerGiftData",function(...)module(...,_SC"BindableData",_PS)function ctor(a)a.free={}a.buy
={}a.task={}a.taskArray={}a.all_buy_num={}a.curDay=1 a.config={days=0,recharge_id={},open_lv=1}g.network:regPushCallback(
g.netConst.SC_ACTIVITY_ALLSERVERGIFT_BUYGIFT,function(b)a:_pushBuySuccessHandler(b)end)end function
_pushBuySuccessHandler(a,b)local c=function()if a.delay_timer then g.timerManager:removeTimer(a.delay_timer)end a.delay_timer
=nil if b.voucher and tonumber(b.voucher)>0 then g.alertManager:showAlert(lang("translate_2672"),function(...)end,lang(
"friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)return end g.mainData.userdata:addVipExp(b.vip_exp)a:refreshBuyInfo(
b.all_buy_num)a:setSelfBuyArray(b.day)local c=a.config.recharge_id local d=g.databaseManager.allServersGiftReader:getRowById(
c[b.day]).buy_reward g.rewardManager:addRewardsByFixTb(d,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,
d)sendNotification(g.noteConst.NOTE_ALL_SERVER_GIFT_RECHARGE_REFRESH)a:updataRedPoint()end a.delay_timer=g.timerManager:addTimer(
0.01,nil,c,1)end function methodName(a)return g.netConst.CS_ACTIVITY_ALLSERVERGIFT_GETINFO end function toString(a)return
"ActAllServerGiftData"end function parseData(a,b)if type(b)~="table"then return end local c=g.festivalManager and g.festivalManager:getDb(
g.festivalConst.ACTIVITY_ALLSERVER_GIFT)or nil if not c then return end a:push2FixedTimeRefreshData()a.free=b.free a.all_buy_reward
=b.all_buy_reward a.all_buy_limit_reward=b.all_buy_limit_reward a.buy=b.buy a.task={}for d,e in pairs(type(b.task)==
"table"and b.task or{})do if not a.task[tostring(d)]then a.task[tostring(d)]={}end for f,h in pairs(e)do a.task[tostring(
d)][tostring(f)]=h end end a.taskArray=a:_buildTaskList()a.config=g.festivalManager:getDb(g.festivalConst.ACTIVITY_ALLSERVER_GIFT):getRowById(
1)a:refreshBuyInfo(b.all_buy_num)a:refreshCurDay()a:updataRedPoint()end function setAllLimitBuyReward(a)a.all_buy_limit_reward
=true end function getAllLimitBuyReward(a)return a.all_buy_limit_reward end function setAllBuyReward(a)a.all_buy_reward=
true end function getAllBuyReward(a)return a.all_buy_reward end function refreshCurDay(a)local b=g.timeManager:getServerTime()
local c=g.festivalManager:getDb(g.festivalConst.ACTIVITY_ALLSERVER_GIFT).startTime a.curDay=math.floor((b-c)/(24*60*60))
+1 if a.curDay>a.config.days then a.curDay=a.config.days end end function refreshBuyInfo(a,b)a.all_buy_num={}if type(a.config)
~="table"then return end b=type(b)=="table"and b or{}for c=1,(tonumber(a.config.days)or 0)do a.all_buy_num[tostring(c)]=
0 if b[tostring(c)]then a.all_buy_num[tostring(c)]=b[tostring(c)]end end end function getAllBuys(a)local b=0 for c,d in
pairs(type(a.buy)=="table"and a.buy or{})do if d>0 then b=b+1 end end return b end function getAllLimitBuys(a)local b=0
local c=g.mainData.actAllServerGiftData.config.recharge_id for d,e in pairs(a.buy)do local f=c[tonumber(d)]local h=g.databaseManager.allServersGiftReader:getRowById(
f)if e>=h.limit_buy then b=b+1 end end return b end function setSelfBuyArray(a,b)a.buy=type(a.buy)=="table"and a.buy or{}a.buy[tostring(b)]=(tonumber(a.buy[tostring(b)])or 0)+1
end function getSelfBuyArray(a)return a.buy end function setFreeArray(a,b)a.free[tostring(b)]=1 end function
getFreeArray(a)return a.free end function setTaskRecArray(a,b,c)a.task[tostring(b)][tostring(c)]=1 end function
getTaskRecArray(a)return a.task end function getAllBuyNum(a)return a.all_buy_num end function getTaskArray(a)return a.taskArray
end function getCurDay(a)return a.curDay end function _buildTaskList(a)local b={}local c=g.festivalManager:getDb(g.festivalConst.ACTIVITY_ALLSERVER_GIFT):getAllIds()
for d,e in ipairs(c)do local f=g.festivalManager:getDb(g.festivalConst.ACTIVITY_ALLSERVER_GIFT):getRowById(e)b[#b+1]=f
end return b end function fixedTimeRefreshData(a)a:refreshCurDay()a:updataRedPoint()end _B(_M,"isFunctionOpen",540)
function isOpen(a,b)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_ALLSERVER_GIFT)then return false end local
c=g.festivalManager:getDb(g.festivalConst.ACTIVITY_ALLSERVER_GIFT):getRowById(1)local d=g.mainData.userdata.level if d<c.open_lv
then return false end return true end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_263}end function
isRedPoint(a)if not a:isOpen()then return false end if a.free[tostring(a.curDay)]==0 then return true end if not a.all_buy_reward
and a:getAllBuys()>=a.config.days then return true end if not a.all_buy_limit_reward and a:getAllLimitBuys()>=a.config.days
then return true end for b,c in ipairs(a.taskArray)do for d=1,a.config.days do if d<=a.curDay and a.all_buy_num[tostring(
d)]>=c.condition and a.task[tostring(d)][tostring(b)]==0 and a.buy[tostring(d)]>0 then return true end end end return
false end function getAllGiftRedByDay(a,b)for c,d in ipairs(a.taskArray)do if a.all_buy_num[tostring(b)]>=d.condition
and a.task[tostring(b)][tostring(c)]==0 and a.buy[tostring(b)]>0 then return true end end return false end function
getAllTaskReward(a,b)local c={}local d={}for e,f in ipairs(a.taskArray)do if a.all_buy_num[tostring(b)]>=f.condition and
a.task[tostring(b)][tostring(f.id)]==0 and a.buy[tostring(b)]>0 then for g,h in ipairs(f[string.format("day_reward%d",b)])
do c[#c+1]=h end d[#d+1]=f.id end end return c,d end function updataRedPoint(a)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{
key=g.menuConst.MAIN_MENU_ACTIVITY_ALLSERVERGIFT,isShow=a:isRedPoint(),isAct=true})end end)_R(
"game/gamedata/ActBaguaData",function(...)module(...,seeall("game.gamedata.base.BaseFestivalActivityData"),_PS)TaskNote=
_RC"TaskNote"_csMethodConst="CS_BAGUA_GETINFO"_festivalConst="ACTIVITY_BAGUA"_openSwitchNode="NODE_180"function ctor(a)
super.ctor(a)a.pos_id=nil a.reward=nil end function actBaguaIsOpen(a)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_BAGUA)
then return false end local b=g.databaseManager.openSwitchReader:getInfoById(g.openSwitchConst.NODE_180).require_lv
return g.mainData.userdata.level>=b end function parseData(a,b)a:push2FixedTimeRefreshData()if not g.festivalManager:isOpen(
g.festivalConst.ACTIVITY_BAGUA)or b=="activity not open"then Logger.showWarning("八卦阵活动未开启！")return end a.info_changed=
false a.info=b a:_bindGoldRecharge(true)if not hasNotification(TaskNote.TASK_UPDATE_NOTE,a)then regNotification(TaskNote.TASK_UPDATE_NOTE,
a.checkActBaguaRP,a)end end function fixedTimeRefreshData(a)a:resetState()g.network:sendMsg(g.netConst.CS_BAGUA_GETINFO,
function(b)a:parseData(b)a:checkActBaguaRP()if not a:actBaguaIsOpen()then return end sendNotification(g.actBaguaConst.ACT_BAGUA_ZERO_REFRESH)
end,{})a.info_changed=true end function setInfo(a,b)a.info=b a:checkActBaguaRP()end function getActFirstStageEndTime(a)
return a:getActStartTime()+a:getDbData()[1].onetime end function getActStageInfo(a)local b=a:getActStartTime()local c=b+
a:getDbData()[1].onetime local d=a:getActEndTime()local e=g.timeManager:getServerTime()if b<=e and e<c then return{stage
=g.actBaguaConst.ACT_BAGUA_FIRST_STAGE,left_time=c-e}end if c<=e and e<=d then return{stage=g.actBaguaConst.ACT_BAGUA_SECOND_STAGE,
left_time=d-e}end end function checkBoxCanReceivedByIndex(a,b)return g.mainData.dayTaskData:getScore()>=a:getDbData()[1].point[
b]end function checkBoxHasReceivedByIndex(a,b)return a:getInfo().stage_one.box_data[tostring(b)]end function
checkActBaguaRP(a)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ACTIVITY_BAGUA,
isShow=a:actBaguaRP(),isAct=true,})end function actBaguaRP(a)if not a:actBaguaIsOpen()then return false end local b=a:getDbData()[
1]local c=a:getActStageInfo()if c.stage==g.actBaguaConst.ACT_BAGUA_FIRST_STAGE then for d=1,#b.point do if a:checkBoxCanReceivedByIndex(
d)and not a:checkBoxHasReceivedByIndex(d)then return true end end elseif c.stage==g.actBaguaConst.ACT_BAGUA_SECOND_STAGE
then return a:getExchangeItemsNum()>=b.cost_2[1][3]end return false end function getExchangeItemsNum(a)return a:getInfo().stage_two.exchange_items
end end)_R("game/gamedata/ActBattlePassData",function(...)module(...,_SC"BindableData",_PS)function toString(a)return
"ActBattlePassData"end function ctor(a)super.ctor(a)g.network:regPushCallback(g.netConst.SC_ACTIVITY_BATTLE_PASS_PUSHNORMALPAY,
function(b)a:_pushBuySuccessHandler(b)end)end function _pushBuySuccessHandler(a,b)local c=function()if a.delay_timer
then g.timerManager:removeTimer(a.delay_timer)end a.delay_timer=nil if b.voucherNum and b.voucherNum>0 then g.alertManager:showAlert(
lang("translate_2672"),function(...)end,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)return end g.mainData.userdata:addVipExp(
b.vipExp)a.passId=b.id local c=g.databaseManager.actBattlePassOptionalReader:getRowById(a.passId)local d=c["buy_reward"]
g.rewardManager:addRewardsByFixTb(d,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d,true)a:updateRedPoint()
end a.delay_timer=g.timerManager:addTimer(0.01,nil,c,1)end function methodName(a)return g.netConst.CS_ACTIVITY_BATTLE_PASS_GETINFO
end function parseData(a,b)if b=="not open"then a.notOpen=true return end if b=="cfg error"then a.cfgError=true return
end if type(b)~="table"then return end a.passId=tonumber(b["pass_id"])a.passScore=b["pass_score"]a.passInfo=b[
"pass_info"]if not hasNotification(g.act4YearConst.ADD_SCORE,a)then regNotification(g.act4YearConst.ADD_SCORE,a.addScore,
a)end a:updateRedPoint()end function addScore(a,b)if not a:isFunctionOpen()then return end local c=tonumber(b and b.data and b.data.diff_score)or 0 a.passScore
=(tonumber(a.passScore)or 0)+c a.passInfo=a.passInfo or{}a.passId=tonumber(a.passId)or 0 a:updateRedPoint()end function updateRedPoint(a)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{
key=g.menuConst.MAIN_MENU_BATTLEPASS_OPTIONAL,isShow=a:checkRedState(),isAct=true})end function checkRedState(a)if not a:isFunctionOpen()
then return false end local b=a:getFDBData()for c,d in ipairs(b)do if a.passScore>=d["integral"]then local e=a.passInfo[
tostring(d.id)]if not e or not e["normal"]then return true end if a.passId>0 and not e["high"]then return true end end
end return false end function getFDBData(a)if a.FDBdatas then return a.FDBdatas end a.FDBdatas={}local b=g.festivalManager:getDb(
g.festivalConst.BATTLEPASS_OPTIONAL):getAllIds()for c,d in ipairs(b)do local e=g.festivalManager:getDb(g.festivalConst.BATTLEPASS_OPTIONAL):getRowById(
d)table.insert(a.FDBdatas,e)end return a.FDBdatas end function isFunctionOpen(a)if g.SDKUtil.getAppleReviewState()then
return false end return g.festivalManager:isOpen(g.festivalConst.BATTLEPASS_OPTIONAL)end function getOpenSwitchEnums(a)
return{g.openSwitchConst.NODE_262}end end)_R("game/gamedata/ActBeautyData",function(...)module(...,seeall(
"game.gamedata.ActWeeklyData"),_PS)ActBeautyProxy=_RM("activity.actWeekly.ActBeautyProxy"):ins()_pushConst=
"SC_BEAUTY_PUSH_UPDATE"_csMethodConst="CS_BEAUTY_GET_INFO"_actBtnConst="ACTIVITY_71"_taskNumServerField=
"va_activity_num"_taskNumDefaultTable=true _limitUserdataField="activity_beauty_close"_festivalConst="ACTIVITY_BEAUTY"
_proxyField="ActBeautyProxy"_resetOnZero=false end)_R("game/gamedata/ActBindingData",function(...)module(...,_SC
"BindableData",_PS)function toString(a)return"ActBindingData"end function methodName(a)return g.netConst.CS_ACTIVITY_BINDING_GETINFO
end function parseData(a,b)if type(b)~="table"then return end a.isOpen=b.isOpen a.phoneBinding=b.isBind a.isGetReward=b.isReceive
end function getOpenSwitchEnums(a)return{g.databaseManager.activityReader:getNodeIdById(g.activityConst.ACTIVITY_29)}end
function isShow(a)if a.isOpen==false then return false end if a.phoneBinding==1 and a.isGetReward==1 then return false
else return true end end end)_R("game/gamedata/ActBingoData",function()return function(...)module(...,seeall(
"core.BindableData"),package.seeall)function ctor(self)super.ctor(self)self.taskList={}self.bingoRewardList={}end
function methodName(self)return g.netConst.CS_BINGO_GET_INFO end function parseData(self,data)if type(data)~="table"or
not self:getDbData()then return end self:push2FixedTimeRefreshData()g.util.dump(data,"CS_BINGO_GET_INFO==========")self.star1_num
=data.star1_num self.star2_num=data.star2_num self.gridLight=data.grid_light self.gridReward=data.grid_reward self.taskReward
=data.task_reward self.task=data.task self.bingoList=self:_buildBingoList()self.taskList=self:_buildTaskList()self.bingoRewardList
=self:_buildBingoRewardList()self.wheelReward=self:_buildWheelReward()sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{
key=g.menuConst.MAIN_MENU_BINGO,isShow=g.mainData.actBingoData:getRedPoint(),isAct=true})end function getWheelReward(
self)return self.wheelReward end function getTask(self)return self.task end function setTask(self,task)self.task=task
end function addBingoTask(self)local num=self.task["1"]or 0 self.task["1"]=num+1 end function getGridLight(self)return
self.gridLight end function setBingoState(self,id)self.gridLight[tostring(id)]=1 end function getBingoState(self,id)if
self.gridLight[tostring(id)]then return 3 end local i,j=self:changeId(id)local cellData=self.bingoList[i][j].reward
local num=self.star1_num if cellData[1]==g.priceTypeConst.BINGO_DOUBLESTAR then num=self.star2_num end if num>=cellData[
3]then return 1 end return 2 end function changeId(self,id)local x=math.ceil(id/4)local y=math.floor((id-1)%4)+1 return
x,y end function getBingoList(self)return self.bingoList end function getBingoListByType(self,priceType)local
bingoTypeList={}for i=1,4 do for j=1,4 do if self.bingoList[i][j].reward[1]==priceType then bingoTypeList[#bingoTypeList
+1]=self.bingoList[i][j]end end end return bingoTypeList end function _buildBingoList(self)local bingoList={}local
bingoDB=self:getData().cost for i=1,4 do bingoList[i]={}for j=1,4 do local index=(i-1)*4+j local tmp={}tmp.reward=
bingoDB[index]tmp.id=index bingoList[i][j]=tmp end end return bingoList end function _buildTaskList(self)local taskList={}
local ids=g.databaseManager.actBingoTaskRD:getAllIds()for index,id in ipairs(ids)do local tmp={}tmp.db=g.databaseManager.actBingoTaskRD:getRowById(
id)taskList[#taskList+1]=tmp end return taskList end function getLocalDbData(self)table.sort(self.taskList,function(a,b)
if self:getTaskState(a.db.id)~=self:getTaskState(b.db.id)then return self:getTaskState(a.db.id)<self:getTaskState(b.db.id)
end return a.db.id<b.db.id end)return self.taskList end function setVaTask(self,id)self.taskReward[tostring(id)]=1 end
function getTaskState(self,id)if type(self.taskReward)=="table"and self.taskReward[tostring(id)]then return 3 end local
db=g.databaseManager.actBingoTaskRD:getRowById(id)local haveNum=(type(self.task)=="table"and tonumber(self.task[tostring(
id)]))or 0 if db and haveNum>=(tonumber(db.num)or 0)then return 1 end return 2 end function setBingoReward(self,id)self.gridReward[
tostring(id)]=1 end function getBingoRewardState(self,id)if self.gridReward[tostring(id)]then return 3 end local bingo={}
local flag=true local b_id=1 for i=1,4 do if id>4 then b_id=self.bingoList[i][id-4].id else b_id=self.bingoList[id][i].id
end if self:getBingoState(b_id)~=3 then flag=false end end if flag then return 1 end return 2 end function
getBingoReward(self)return self.bingoRewardList end function _buildBingoRewardList(self)local rewardList={}local strList
={"s_%d","l_%d"}local bingoDB=self:getData()for i=1,2 do for j=1,4 do rewardList[#rewardList+1]=bingoDB[string.format(
strList[i],j)]end end return rewardList end function getStarNum(self)return self.star1_num end function getDoubleStarNum(
self)return self.star2_num end function addStarNum(self,num)self.star1_num=self.star1_num+num end function
addDoubleStarNum(self,num)self.star2_num=self.star2_num+num end function _buildWheelReward(self)local wheelList={}local
bingoDB=self:getData()for i=1,10 do wheelList[#wheelList+1]=bingoDB[string.format("reward%d",i)]end return wheelList end
function fixedTimeRefreshData(self)for i,v in ipairs(self.taskList)do if v.db.refresh and v.db.refresh==1 then self.task[
tostring(v.db.id)]=0 end end self:resetState()sendNotification(g.noteConst.NOTE_BINGO_REFRESH)end function
isFunctionOpen(self)return self:isOpen(true)end function isOpen(self,isShow)if not g.festivalManager:isOpen(self:getActivityName())
then if not isShow then g.alertSuspend:showAlert(lang("translate_2934"))end return false end return true end function
getDbData(self)return g.festivalManager:getDb(self:getActivityName())end function getActivityName(self)return g.festivalConst.ACTIVITY_BINGO
end function getData(self)local db=self:getDbData()return db and db:getRowById(1)or nil end function getRedPoint(self)if
not self:isOpen(true)then return false end for i,v in ipairs(self.taskList or{})do if self:getTaskState(v.db.id)==1 then
return true end end for i,v in ipairs(self.bingoRewardList or{})do if self:getBingoRewardState(i)==1 then return true
end end return false end end end,true)_R("game/gamedata/ActChickenData",function(...)module(...,_SC"BindableData",_PS)
function toString(a)return"ActChickenData"end function methodName(a)return g.netConst.CS_ACTIVITY_EATCHICKEN_GETINFO end
_B(_M,"checkGetData",2)function parseData(a,b)a.isEat=b a.timeId=-1 a.isChiCkenEnd=false a:initTime()end function
getChickenAllStartTime(a)local b={}local c=g.databaseManager.activityChickenReader:getAllIds()for d,e in ipairs(c)do
local f=a:getChickenDataById(e)local h=f["get_chicken_time"][1]local i=f["get_chicken_time"][2]local j,k=g.timeUtil:caleStartAndEndTimeByStamp(
g.timeManager:getServerTime(),h,i)b[d]=j end return b end function getCurChickenStartAndEndTimeTime(a)local b=g.databaseManager.activityChickenReader
and g.databaseManager.activityChickenReader:getAllIds()or{}local c=g.timeManager:getServerTime()for d,e in ipairs(b)do
local f=a:getChickenDataById(e)if f and type(f["get_chicken_time"])=="table"then local h=f["get_chicken_time"][1]local i
=f["get_chicken_time"][2]a.openTime,a.closeTime=g.timeUtil:caleStartAndEndTimeByStamp(g.timeManager:getServerTime(),h,i)
if c<a.closeTime then return e end end end local j=b[1]and a:getChickenDataById(b[1])or nil if j and type(j[
"get_chicken_time"])=="table"then local k=j["get_chicken_time"][1]local l=j["get_chicken_time"][2]a.openTime1,a.closeTime1
=g.timeUtil:caleStartAndEndTimeByStamp(g.timeManager:getServerTime(),k,l)else a.openTime1,a.closeTime1=0,0 end return b[
1]or 1 end function getNextChikenOpenTime(a)local b=g.databaseManager.activityChickenReader:getAllIds()local c=g.timeManager:getServerTime()
for d,e in ipairs(b)do local f=a:getChickenDataById(e)local h=f["get_chicken_time"][1]local i=f["get_chicken_time"][2]
local j,k=g.timeUtil:caleStartAndEndTimeByStamp(g.timeManager:getServerTime(),h,i)if c<j then return j end end local l=a:getChickenDataById(
b[1])local m=l["get_chicken_time"][1]local n=l["get_chicken_time"][2]local o,p=g.timeUtil:caleStartAndEndTimeByStamp(g.timeManager:getServerTime(),
m,n)return o+24*60*60 end _B(_M,"getChickenDataById",1354)function isChicken(a)local b=g.databaseManager.activityReader:getNodeIdById(
g.activityConst.ACTIVITY_9)if not g.mainData.openSwitchData:isAlreadyOpen(b)then return false end return a.isEat end
function initTime(a)a.chickenId=a:getCurChickenStartAndEndTimeTime()if a.chickenId then a:setChickenTime()end end
function setChickenTime(a)local b=nil a.openTime=tonumber(a.openTime)or 0 a.closeTime=tonumber(a.closeTime)or 0 a.openTime1
=tonumber(a.openTime1)or 0 local c=g.timeManager:getServerTime()if c<a.openTime then a.isChiCkenEnd=false b=a.openTime-c
elseif c>=a.openTime and c<a.closeTime then b=a.closeTime-c a.isChiCkenEnd=true elseif c>=a.closeTime then a.isChiCkenEnd
=false b=a.openTime1+24*60*60-c end a:startTime(b)end _B(_M,"startTime",4011)function onTime(a)if a.isChiCkenEnd then a.isEat
=false else a.isEat=true end g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_9]:clearState()g.actRedPointManager:setActBtnRp(
g.activityConst.ACTIVITY_9)a:initTime()end _B(_M,"closeTimer",3594)function getOpenSwitchEnums(a)return{g.databaseManager.activityReader:getNodeIdById(
g.activityConst.ACTIVITY_9)}end end)_R("game/gamedata/ActConsumeData",function(...)module(...,_SC"BindableData",_PS)
consume_gold=nil got_rewards=nil function toString(a)return"ActConsumeData"end function methodName(a)return g.netConst.CS_ACTIVITY_CONSUME_GETINFO
end function parseData(a,b)if type(b)~="table"then return end if not b["consume_gold"]then b={}a.consume_gold=0 a.got_rewards
={}end for c,d in pairs(b)do a[c]=d end a.curGold=g.mainData.userdata.gold g.mainData.userdata:bindSetter("gold",a._goldChange,
a)end function _goldChange(a)if a.curGold>g.mainData.userdata.gold then a.consume_gold=a.consume_gold+a.curGold-g.mainData.userdata.gold
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_4]:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_4)
end a.curGold=g.mainData.userdata.gold end function showRedPoint(a)local b=g.databaseManager.activityReader:getNodeIdById(
g.activityConst.ACTIVITY_4)if not g.mainData.openSwitchData:isAlreadyOpen(b)then return false end if not g.festivalManager:isOpen(
g.festivalConst.CONSUME)then return false end local c=g.festivalManager:getDb(g.festivalConst.CONSUME):getAllIds()for d,
e in ipairs(c)do local f=g.festivalManager:getDb(g.festivalConst.CONSUME):getRowById(e)if a.consume_gold>=f["consume"]
then if a:checkGetRewardByNum(f["consume"])==nil then return true end end end return false end function
checkGetRewardByNum(a,b)return a.got_rewards[tostring(b)]end function getOpenSwitchEnums(a)return{g.databaseManager.activityReader:getNodeIdById(
g.activityConst.ACTIVITY_4)}end end)_R("game/gamedata/ActDailyData",function(...)module(...,_SC"BindableData",_PS)
function ctor(a)a.getArray={}a.canGetArray={}a.ExchangeArray={}a.rechargePointRec={}a.buyArray={}a.pageArray={}a.recGoodDay
=0 a.rechargeSum=0 g.network:regPushCallback(g.netConst.CS_DAILY_PUSH_NORMAl,function(b)a:_pushBuySuccessHandler(b)end,
true)g.network:regPushCallback(g.netConst.CS_DAILY_PUSH_PREBUY,function(b)a:_pushPreBuySuccessHandler(b)end,true)end
function _pushPreBuySuccessHandler(a,b)local c=function()if a.delay_timer then g.timerManager:removeTimer(a.delay_timer)
end a.delay_timer=nil if b.currencyNum then a.rechargeSum=a.rechargeSum+b.currencyNum a:setRechargePointData()end if b.voucher
then g.alertManager:showAlert(lang("translate_2672"),function(...)a.canDayPreBuy=false end,lang("friend_18"),nil,lang(
"ui_2568"),lang("friend_20"),true)return end g.alertSuspend:showAlert(lang("qw_33"))g.mainData.userdata:addVipExp(b.vipExp)
a:setCanGetArray(b.canRec)a.canDayPreBuy=false a.tomorrow=b.dayPreBuyTomorrow sendNotification(g.noteConst.NOTE_DAILY_REFRESH)
end a.delay_timer=g.timerManager:addTimer(0.01,nil,c,1)end function _pushBuySuccessHandler(a,b)local c=function()if a.delay_timer
then g.timerManager:removeTimer(a.delay_timer)end a.delay_timer=nil if b.currencyNum then a.rechargeSum=(tonumber(a.rechargeSum)
or 0)+(tonumber(b.currencyNum)or 0)if a.buyArray and a.rechargePointRec then a:setRechargePointData()end end if b.voucher
then g.alertManager:showAlert(lang("translate_2672"),function(...)end,lang("friend_18"),nil,lang("ui_2568"),lang(
"friend_20"),true)return end g.mainData.userdata:addVipExp(b.vipExp)a:setGetArray(b.id)g.rewardManager:addRewardsByFixTb(
b.reward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b.reward)sendNotification(g.noteConst.NOTE_DAILY_REFRESH)
end a.delay_timer=g.timerManager:addTimer(0.01,nil,c,1)end function setRechargePointData(a)local b=a.buyArray[5]g.util.dump(
a.rechargeSum,"rechargeSumrechargeSumrechargeSum")for c,d in ipairs(a.rechargePointRec)do g.util.dump(b[c].point,
"static_data[i].pointstatic_data[i].pointstatic_data[i].point")if a.rechargeSum>=b[c].point and d==1 then a.rechargePointRec[
c]=2 end end g.util.dump(a.rechargePointRec,"rechargePointRecrechargePointRecrechargePointRec")end function methodName(a)
return g.netConst.CS_DAILY_GET_INFO end function toString(a)return"ActDailyData"end function parseData(a,b)if type(b)~=
"table"then return end a:push2FixedTimeRefreshData()a:getConfigDB()a.getArray=type(b.productBuy)=="table"and b.productBuy
or{}a.canGetArray=type(b.canRecDayPreBuy)=="table"and b.canRecDayPreBuy or{}a.ExchangeArray=type(b.redeem)=="table"and b.redeem
or{}a.canDayPreBuy=b.canDayPreBuy a.recGoodDay=tonumber(b.dayRecNum)or 0 a.tomorrow=b.dayPreBuyTomorrow a.rechargeSum=
tonumber(b.rechargeSum)or 0 a.rechargePointRec=a:dealRechargePointRec(b.rechargePointRec)g.util.dump(a.rechargePointRec,
"rechargePointRec==========")a.buyArray=a:_buildBuyList()a.pageArray=a:_buildPageList()a:updataRedPoint()end function
dealRechargePointRec(a,b)local c={}if type(b)~="table"then return c end for d,e in pairs(b)do local f=tonumber(d)if f
then c[f]=e end end return c end function getTodayRecSate(a)return a.tomorrow end function getTodayAllRec(a)for b,c in
ipairs(a.pageArray)do if c.id==1 then for d,e in ipairs(a.buyArray[c.id])do if a:getGoodState(e.id)~=3 then return false
end end end end return true end function getTodayRec(a)for b,c in ipairs(a.pageArray)do if c.id==1 then for d,e in
ipairs(a.buyArray[c.id])do if a:getGoodState(e.id)==3 and e.type~=0 then return true end end end end return false end
function getRecGoodDay(a,b)return a.recGoodDay end function setRecGoodDay(a)if a.tomorrow then return end a.recGoodDay=a.recGoodDay
+1 end function getOneKeyReward(a)local b={}local c={}for d,e in ipairs(a.pageArray)do if e.id==1 then for f,g in ipairs(
a.buyArray[e.id])do if a:getGoodState(g.id)==1 then for h,i in ipairs(g.reward2)do b[#b+1]=i end b[#b+1]=g.reward1[1]c[#
c+1]=g.id end end end end return b,c end function getOneKeyState(a)for b,c in ipairs(a.pageArray)do if c.id==1 then for
d,e in ipairs(a.buyArray[c.id])do if a:getGoodState(e.id)==1 then return true end end end end return false end function
setCanDayBuy(a,b)a.canDayPreBuy=b end function getCanDayBuy(a,b)return a.canDayPreBuy end function setExchangeNum(a,b,c)
local d=a.ExchangeArray[tostring(b)]or 0 a.ExchangeArray[tostring(b)]=d+c end function getExchangeNum(a,b)return a.ExchangeArray[
tostring(b)]or 0 end function getGoldNum(a)local b=a.buyArray[4][1].need_item[1][2]return g.mainData.bagData:getNumByTempId(
b)end function getGoodState(a,b)if a.getArray[tostring(b)]then return 3 end if a.canGetArray[tostring(b)]then return 1
end return 2 end function setCanGetArray(a,b)a.canGetArray=b end function getCanGetArray(a)return a.canGetArray end
function setGetArray(a,b)a.getArray[tostring(b)]=1 end function getGetArray(a)return a.getArray end _B(_M,
"getPayConfigById",1358)function setCurPageID(a,b)a.curPageID=b end function getCurPageID(a)return a.curPageID end
function _buildBuyList(a)local b={}local c=a:_buildGoodList(g.databaseManager.activityDailyRechargeReader)a.curPageID=(c[
1]and c[1].lable_num)or 1 for d,e in ipairs(c)do local f=e.lable_num or 1 if not b[f]then b[f]={}end if f==1 and e.type
==2 then a.specialArray=e else b[f][#b[f]+1]=e end end b[4]={}local h=a:_buildGoodList(g.databaseManager.activityDailyShopReader)
for i,j in ipairs(h)do b[4][#b[4]+1]=j end table.sort(b[4],function(a,b)return(tonumber(a and a.item_sort_id)or 0)<(
tonumber(b and b.item_sort_id)or 0)end)b[5]={}local k=a:_buildGoodList(g.databaseManager.activityDailyGiftReader)for l,m
in ipairs(k)do b[5][#b[5]+1]=m end g.util.dump(b,"goodArrygoodArrygoodArrygoodArry")return b end function sortUIData(a,b)
local c={}local d={}local e={}local f={}for g,h in ipairs(b)do if a.rechargePointRec[h.id]==2 then d[#d+1]=h end end
table.sort(d,function(a,b)return a.point<b.point end)for i,j in ipairs(b)do if a.rechargePointRec[j.id]==1 then e[#e+1]=
j end end table.sort(e,function(a,b)return a.point<b.point end)for k,l in ipairs(b)do if a.rechargePointRec[l.id]==3
then f[#f+1]=l end end table.sort(f,function(a,b)return a.point<b.point end)for m,n in ipairs(d)do c[#c+1]=n end for o,p
in ipairs(e)do c[#c+1]=p end for q,r in ipairs(f)do c[#c+1]=r end return c end function getBuyGood(a)return a.buyArray
end function getSpecialArray(a)return a.specialArray end function getPageArray(a)return a.pageArray end function
_buildPageList(a)local b={}local c=a:getConfigDB()if not c or type(c.daily_open)~="table"then return b end for d,e in
ipairs(c.daily_open)do if e~=5 or(e==5 and a:rechargeGiftIsOpen())then local f={}f.id=e f.title=a.config.daily_title_name[
d]f.desc=a.config[string.format("daily_lable_num%d",e)]or""b[#b+1]=f end end return b end function rechargeGiftIsOpen(a)
local b=g.timeManager:getServerTime()local c=a:getRechargeGiftTime()if b<c then return false end return true end
function getRechargeGiftTime(a)local b=a.config["first_startmonth"]local c=tonumber(string.sub(b,1,4))local d=tonumber(
string.sub(b,5,6))local e=tonumber(string.sub(b,7,8))local f=tonumber(string.sub(b,9,10))local h=tonumber(string.sub(b,
11,12))local i=tonumber(string.sub(b,13,14))return g.timeUtil:getTimeByDate({year=c,month=d,day=e,hour=f,min=h,sec=i})
end function _buildGoodList(a,b)local c={}local d=b:getAllIds()for e,f in ipairs(d)do c[#c+1]=b:getRowById(f)end return
c end function fixedTimeRefreshData(a)g.network:sendMsg(g.netConst.CS_DAILY_GET_INFO,function(b,c)a:parseData(b)
sendNotification(g.noteConst.NOTE_DAILY_REFRESH)end,{})end _B(_M,"isFunctionOpen",540)function getConfigDB(a)if not a.config
then a.config=g.databaseManager.activityDailyConfigReader:getRowById(1)end return a.config end function isOpen(a,b)if a:getLimit()
then return false end local c=a:getConfigDB()if not c then return false end local d=g.timeUtil:getSecondByString2(c.end_time)
local e=g.timeUtil:getSecondByString2(c.start_time)if g.mainData.userdata.level>=c.systemopenlv and g.timeManager:getServerTime()
<=d and g.timeManager:getServerTime()>=e then return true end if not b then g.alertSuspend:showAlert(lang(
"translate_3115"))end end function getLimit(a)return g.mainData.userdata.daily_discount_close end function
getRedByPageId(a,b)for c,d in ipairs(a.buyArray[b])do if b==4 then return false elseif b==5 then if a:checkRechargeGiftRp()
then return true end else if a:getGoodState(d.id)==1 then return true end end end return false end function
checkRechargeGiftRp(a)for b,c in ipairs(a.rechargePointRec)do if c==2 then return true end end return false end function
getRedPoint(a)if not a:isOpen(true)then return false end for b,c in ipairs(a.pageArray or{})do if a:getRedByPageId(c.id)
then return true end end return false end function getOpenSwitchEnums(a)return{g.databaseManager.activityReader:getNodeIdById(
g.activityConst.ACTIVITY_66)}end function updataRedPoint(a)if g.actRedPointManager and g.actRedPointManager.rpNodes and
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_66]then g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_66]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_66)end end end)_R("game/gamedata/ActDailyFundDrawChargeData",
function(...)module(...,seeall("game.gamedata.ActDailyFundDrawData"),_PS)function ctor(a)a.buyNumList={}g.network:regPushCallback(g.netConst.SC_DAILYFUNDRAW_PUSH_UPDATE,
function(b)a:_pushBuySuccessHandler(b)end)end function methodName(a)return g.netConst.CS_DAILYFUNDRAW_CHARGEINFO end
function parseData(a,b)g.util.dump(b,"CS_DAILYFUNDRAW_CHARGEINFOCS_DAILYFUNDRAW_CHARGEINFO==========")a:push2FixedTimeRefreshData()
a.buyNumList=type(b)=="table"and b or{}a.chargeConfig=a:_buildChargeItems()g.util.dump(a.chargeConfig,
"chargeConfigchargeConfigchargeConfig==========")end function setBuyList(a,b)a.buyNumList=type(a.buyNumList)=="table"and a.buyNumList or{}a.buyNumList[tostring(b)]=(tonumber(a.buyNumList[
tostring(b)])or 0)+1 end function getBuyList(a,b)return(type(a.buyNumList)=="table"and tonumber(a.buyNumList[tostring(b)]))or 0 end function getChargeItemInfo(a)if not a.chargeConfig then a.chargeConfig=a:_buildChargeItems()end return a.chargeConfig
end function _buildChargeItems(a)local b={}local c=g.databaseManager.dailyFundDrawChargeReader local d=c:getAllIds()for
e,f in ipairs(d)do b[#b+1]=c:getRowById(f)end return b end function _pushBuySuccessHandler(a,b)local c=function()if a.delay_timer
then g.timerManager:removeTimer(a.delay_timer)end a.delay_timer=nil if b.voucherNum and b.voucherNum>0 then g.alertManager:showAlert(
lang("translate_2672"),function(...)end,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)return end local cfg=a:getChargeItemInfo()local row=cfg[tonumber(b.id)]local rw=row and row.charge_reward_content or{}g.mainData.userdata:addVipExp(
b.vipExp)g.rewardManager:addRewardsByFixTb(rw,false)g.moduleManager.open(
g.panelNameConst.gainItemListInfoPanel,rw)a:setBuyList(b.id)
sendNotification(g.noteConst.NOTE_DAILYFUNDRAW_CHARGE_CHANGE)end a.delay_timer=g.timerManager:addTimer(0.01,nil,c,1)end _B(
_M,"fixedTimeRefreshData",2)end)_R("game/gamedata/ActDailyFundDrawData",function(...)module(...,_SC"BindableData",_PS)_B(
_M,"ctor",1435)function methodName(a)return g.netConst.CS_DAILYFUNDRAW_GETSIGNINFO end function parseData(a,b)g.util.dump(
b,"CS_DAILYFUNDRAW_GETSIGNINFOCS_DAILYFUNDRAW_GETSIGNINFO==========")a:push2FixedTimeRefreshData()if type(b)~="table"
then return end a.signDays={}local c=a:getData()for d=1,(tonumber(c and c.signDays)or 0)do a.signDays[#a.signDays+1]=d
end a.day=b.day or 1 a.sign_list=b.sign_list or{}a.fundSum=b.fund_sum or 0 a.fundRebate=b.principal_rebate or 0 a.fundOwn
=b.fund_own or 0 a.reward=b.fund_received==1 g.util.dump(a:getDbData(),"getDbDatagetDbDatagetDbDatagetDbData==========")
a:updateRedPoint()end function getGainReward(a)return a.reward end function setGainReward(a)a.reward=true end function
getCurSignList(a)return a.sign_list end function setSignList(a,b)a.sign_list[tostring(b)]=1 end function getCurDay(a)
return a.day end function setFundRebate(a,b)a.fundRebate=b end function getFunds(a)return{a.fundRebate,a.fundOwn}end
function setfundOwn(a,b)a.fundOwn=b end function getFundSum(a)return a.fundSum end function setFundSum(a,b)a.fundSum=b
end function getSignDays(a)return a.signDays end _B(_M,"fixedTimeRefreshData",2,"isFunctionOpen",540,"isOpen",4513,
"getDbData",1338)function getActivityName(a)return g.festivalConst.ACTIVITY_DAILYFUNDRAW end _B(_M,"getData",2272,
"updateRedPoint",529)function getMatchConfigDB(a)return g.databaseManager.dailyFundDrawReader:getRowById(1)end function
getActStageForTime(a)local b=g.timeManager:getServerTime()local c=g.mainData.actDailyFundDrawData:getDbData().endTime
local d=g.mainData.actDailyFundDrawData:getDbData():getRowById(1).rewardTiming return c-d-b end function
getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_218}end function canGetSignReward(a)if not a.fundRebate then return
false end if a.fundRebate<=0 or a:getActStageForTime()>0 or a.reward then return false end return true end end)_R(
"game/gamedata/ActDailyFundDrawSaleData",function(...)module(...,seeall("game.gamedata.ActDailyFundDrawData"),_PS)_B(_M,
"ctor",1435)function methodName(a)return g.netConst.CS_DAILYFUNDRAW_GETINFO end function parseData(a,b)g.util.dump(b,
"CS_DAILYFUNDRAW_GETINFOCS_DAILYFUNDRAW_GETINFO==========")a:push2FixedTimeRefreshData()a.saleItems=a:_buildSaleItems()a.ticketNum
=b.lottery_ticket_num or 0 a.curRound=b.cur_round or 1 a.curFloor=b.cur_floor or 1 a.lotteryNum=b.lottery_total_num or 0
a.rewardList={}a.rewardList=b.reward_list g.util.dump(a.rewardList,"self.rewardListself.rewardList==========")g.util.dump(
a:getDbData(),"getDbDatagetDbDatagetDbDatagetDbData==========")a:updateRedPoint()end function getSelectState(a)for b,c
in ipairs(a.saleItems)do if c.rewardType==1 and a.rewardList[tostring(b)]["choose_reward_pos"]==0 then return false end
end return true end function resetLotteryNum(a)if a.curRound<a:getData().totalRound then a.lotteryNum=0 end end function
setLotteryNum(a)a.lotteryNum=a.lotteryNum+1 end function getLotteryNum(a,b,c)return a.lotteryNum end function
getDrawCost(a)local b=a:getData().drawCost local c=0 for d,e in ipairs(b)do if a.lotteryNum>=e[1]-1 then c=e[2]end end
return c end function resetGetRewardNum(a)for b,c in ipairs(a.saleItems)do local d=a.rewardList[tostring(b)]d.choose_reward_pos
=0 for e,f in ipairs(d.reward_info)do if c.rewardType==1 or(c.rewardType==2 and a.curRound<a:getData().totalRound)then d.reward_info[
e]=0 end end end end function setRewardNum(a,b,c)local d=a.rewardList[tostring(b)].reward_info d[c]=d[c]+1 end function
getRewardNum(a,b,c)return a.rewardList[tostring(b)].reward_info[c]end function setAllRewardNum(a,b,c)local d=a.rewardList[
tostring(b)].all_reward_info d[c]=d[c]+1 end function getAllRewardNum(a,b,c)return a.rewardList[tostring(b)].all_reward_info[
c]end function setSelectId(a,b,c)a.rewardList[tostring(b)].choose_reward_pos=c end function getSelectId(a,b)return a.rewardList[
tostring(b)].choose_reward_pos end function getCurRound(a)return a.curRound end function setCurRound(a)local b=a:getData().totalRound
a.curRound=a.curRound+1 if a.curRound>b then a.curRound=b a.curFloor=1 end end function getCurFloor(a)return a.curFloor
end function setCurFloor(a,b)local c=a:getData().highestFloor a.curFloor=a.curFloor+b if a.curFloor>c then a.curFloor=c
end if a.curFloor<1 then a.curFloor=1 end end function getSelectRewrd(a,b)local c={}for d,e in ipairs(a.saleItems[b].reward)
do local f={}f.id=b f.reward=e f.gainCount=a.saleItems[b].gainCount[d]f.roundLimit=a.saleItems[b].roundLimit[d]table.insert(
c,f)end return c end function addTicketNum(a,b)a.ticketNum=a.ticketNum+b end function getTicketNum(a)return a.ticketNum
end function getaleItemList(a)return a.saleItems or{}end function _buildSaleItems(a)local b={}local c=g.databaseManager.dailyFundDrawReader
local d=c:getAllIds()for e,f in ipairs(d)do b[#b+1]=c:getRowById(f)end return b end function canLottery(a)if not a.lotteryNum
then return false end local b=a:getData()if not b or type(b.drawItem)~="table"or not b.drawItem[1]then return false end
local c=b.drawItem if g.mainData.bagData:getNumByTempId(c[1][2])<a:getDrawCost()then return false end return true end
function fixedTimeRefreshData(a)a.ticketNum=0 end end)_R("game/gamedata/ActDailyGiftBagData",function(...)module(...,_SC
"BindableData",_PS)function ctor(a)a.getReward={}g.network:regPushCallback(g.netConst.SC_DAILYGIFTBAG_PUSH_UPDATE,function(b)a:_pushBuySuccessHandler(
b)end)end function methodName(a)return g.netConst.CS_DAILYGIFTBAG_GETINFO end function parseData(a,b)a:push2FixedTimeRefreshData()
g.util.dump(b,"CS_DAILYGIFTBAG_GETINFOCS_DAILYGIFTBAG_GETINFO==========")a.buyArray=a:_buildGoodList()g.util.dump(a.buyArray,
"CS_DAILYGIFTBAG_GETINFOCS_DAILYGIFTBAG_GETINFO==========")a.getReward=type(b)=="table"and type(b.buyInfo)=="table"and b.buyInfo or{}end function setRewardNum(a,b)a.getReward=type(a.getReward)=="table"and a.getReward or{}a.getReward[tostring(b)]=(tonumber(a.getReward[
tostring(b)])or 0)+1 end function
getRewardNum(a,b)return(type(a.getReward)=="table"and tonumber(a.getReward[tostring(b)]))or 0 end function getAllBuyArray(a)if not a.buyArray then a.buyArray=a:_buildGoodList()end return a.buyArray end function
_buildGoodList(a)local b={}local c=g.databaseManager.activityDailyGiftBagReader local d=c:getAllIds()for e,f in ipairs(d)
do b[#b+1]=c:getRowById(f)end table.sort(b,function(a,b)return a.sort_id<b.sort_id end)return b end function
_pushBuySuccessHandler(a,b)local c=function()if a.delay_timer then g.timerManager:removeTimer(a.delay_timer)end a.delay_timer
=nil if b.voucherNum and b.voucherNum>0 then g.alertManager:showAlert(lang("translate_2672"),function(...)end,lang(
"friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)return end local c={}for d,e in ipairs(a:getAllBuyArray())do if tonumber(
b.id)==tonumber(e.id)then c=e.reward break end end g.mainData.userdata:addVipExp(b.vipExp)g.rewardManager:addRewardsByFixTb(
c,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)a:setRewardNum(b.id)sendNotification(g.noteConst.NOTE_DAILYGIFTBAG_INFO_CHANGE)
end a.delay_timer=g.timerManager:addTimer(0.01,nil,c,1)end function fixedTimeRefreshData(a)a:resetState()for b,c in ipairs(
a.buyArray)do if a.getReward[tostring(c.id)]and c.refresh_type==1 then a.getReward[tostring(c.id)]=0 end end
sendNotification(g.noteConst.NOTE_DAILYGIFTBAG_INFO_CHANGE)end _B(_M,"isFunctionOpen",540,"isOpen",102)function
getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_220}end end)_R("game/gamedata/ActDoubleGiftData",function(...)module(
...,_SC"BindableData",_PS)GiftDto=_RM"activityDoubleGift.struct.GiftDto"ScoreDto=_RM"activityDoubleGift.struct.ScoreDto"
RpNode=_RS"redPoint.RpNode"function ctor(a)super.ctor(a)a.gift_data={}g.network:regPushCallback(g.netConst.CS_DOUBLEGIFT_PUSH_NORMAl,
function(b)a:_pushBuySuccessHandler(b)end)end function methodName(a)return g.netConst.CS_DOUBLEGIFT_GET_INFO end _B(_M,
"isFunctionOpen",540,"isOpen",4513,"getWebDbData",1338)function getDbData(a)local b=a:getWebDbData()return b and b:getRowById(
1)or nil end function getActivityName(a)return g.festivalConst.ACTIVITY_DOUBLEGIFT end function parseData(a,b)if type(b)
~="table"or not a:getDbData()then return end a:push2FixedTimeRefreshData()g.util.dump(b,
"CS_DOUBLEGIFT_GET_INFO==========")a.data=b a.total_score=b.integral_num or 0 a.total_pay=b.gold_num or 0 a:initGiftItems(
b.gift_data)a:initScoreItems()end _B(_M,"fixedTimeRefreshData",2)function initGiftItems(a,b)local c=a:getDbData()local d
=g.SDKUtil.getPL()or"appstore"for e=1,#c[d]do local f={}f.index=e f.pay_id=c[d][e]f.pay_price=c.price[e]f.score_price=c.price2[
e]f.item_arr=c.item_id[e]f.button_name=c.button_name[e]f.is_buy=b[e].is_buy f.is_exchange=b[e].is_exchange if a.gift_data[
e]then a.gift_data[e]:initData(f)else local h=GiftDto:new()h:initData(f)table.insert(a.gift_data,h)end end end function
initScoreItems(a)local b=a:getDbData()a.score_data={}for c=1,#b.charge_num do local d={}d.index=c d.charge_num=b.charge_num[
c]d.score=b.score[c]local e=ScoreDto:new()e:initData(d)table.insert(a.score_data,e)end end function creatRpNode(a)a.rpNode_root
=RpNode:new()a.rpNode_root:setRootChangeCallback(function(b)a:onRpNodeRootChange(b)end)a.rpNode_1=RpNode:new()a.rpNode_1:setLeafCheckCallback(
function()return a:checkRpNode1()end)a.rpNode_root:addChild(a.rpNode_1)end function onRpNodeRootChange(a,b)
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_DOUBLEGIFT,isShow=b,isAct=true})
end function _pushBuySuccessHandler(a,b)local c=function()if a.delay_timer then g.timerManager:removeTimer(a.delay_timer)
end a.delay_timer=nil if b.voucher then g.alertManager:showAlert(lang("translate_2672"),function(...)end,lang(
"friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)return end g.mainData.userdata:addVipExp(b.exp)a:resetBuySt(
tonumber(b.index)+1)a.total_score=b.integral_num or a.total_score a.total_pay=b.gold_num or a.total_pay g.rewardManager:addRewardByFixSingleData(
b.reward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{b.reward})sendNotification(g.noteConst.NOTE_DOUBLEGIFT_REFRESH)
end a.delay_timer=g.timerManager:addTimer(0.01,nil,c,1)end function resetBuySt(a,b)if a.gift_data[b]then a.gift_data[b]:setBuySt(
true)end end function checkRpNode1(a)if not a:isOpen(true)then return false end return false end end)_R(
"game/gamedata/ActEightYearsData",function()return function(...)module(...,seeall("core.BindableData"),package.seeall)
ActEightYearsBaseData=require("game.modules.activity.actEightYears.actEightYearsInfo.ActEightYearsBaseData")
ActEightYearsLuckEggData=require("game.modules.activity.actEightYears.actEightYearsInfo.ActEightYearsLuckEggData")
ActEightYearsShopData=require("game.modules.activity.actEightYears.actEightYearsInfo.ActEightYearsShopData")
ActEightYearsTurnTableData=require("game.modules.activity.actEightYears.actEightYearsInfo.ActEightYearsTurnTableData")
function ctor(self)self.baseData=ActEightYearsBaseData:new()self.luckEggData=nil self.shopData=nil self.turnTableData=nil end function
methodName(self)return g.netConst.CS_ACT8YEARS_GETINFO end function toString(self)return"actEightYearsData"end function
getOpenSwitchEnums(self)return{g.openSwitchConst.NODE_239}end function parseData(self,data)self:push2FixedTimeRefreshData()
g.util.dump(data,"ActEightYearsData==========")if type(data)~="table"then return end self.act_day=data.act_day or 2 self:_parseBaseData(
data.sign,data.edict,data.gift_info,data.task_info,data.dinner)self:_parseBuildLuckEggData(data.lucky)self:_parseBuildTurnTableData(
data.wheel)self:_parseShopData(data.year,data.lucky_reward)self:updataRedPoint()if not self.isInitPush then self:regPush()
end end function regPush(self)local fun=function(ret)if ret.lucky_ticket then self.luckEggData:addTicket(tonumber(ret.lucky_ticket))
end if ret.wheel_ticket then self.turnTableData:addWheelTicket(tonumber(ret.wheel_ticket))end self:updataRedPoint()end g.network:ins():regPushCallback(
g.netConst.SC_ACT8YEARS_TICKET_REFRESH,fun)self.isInitPush=true end function _parseBuildTurnTableData(self,data)if self.turnTableData
==nil then self.turnTableData=ActEightYearsTurnTableData:new()end self.turnTableData:parseData(data or{})end function
_parseBuildLuckEggData(self,data)if self.luckEggData==nil then self.luckEggData=ActEightYearsLuckEggData:new()end self.luckEggData:parseData(
data or{})end function _parseBaseData(self,signData,passData,giftData,taskData,dinnerData)if self.baseData==nil then
self.baseData=ActEightYearsBaseData:new()end self.baseData:parseData({sign=signData,edict=passData,gift_info=giftData,
task_info=taskData,dinner=dinnerData})end function _parseShopData(self,exchangeShopData,luckGiftData)if self.shopData==
nil then self.shopData=ActEightYearsShopData:new()end self.shopData:parseData({year=exchangeShopData,lucky_reward=
luckGiftData})end function fixedTimeRefreshData(self)end function isFunctionOpen(self)return self:isOpen(true)end
function isOpen(self,isShow)if not g.festivalManager:isOpen(self:getActivityName())or g.SDKUtil.getAppleReviewState()
then if not isShow then g.alertSuspend:showAlert(lang("translate_2934"))end return false end local require_lv=g.databaseManager.openSwitchReader:getInfoById(
g.openSwitchConst.NODE_239).require_lv if g.mainData.userdata.level<require_lv then return false end return true end
function getDbData(self)return g.festivalManager:getDb(self:getActivityName())end function getActivityName(self)return g.festivalConst.ACTIVITY_8YEARS
end function getData(self)return self:getDbData():getRowById(1)end function getCurActDay(self)return self.act_day end
function fixedTimeRefreshData(self)self:resetState()self:initdata(function()sendNotification(g.noteConst.NOTE_EIGHT_YERAS_ZERO_REFRESH)self:updataRedPoint()end)end function updataRedPoint(self)g.actEightYearsRedManager:updateRedPoint()end end end,true)_R(
"game/gamedata/ActFirstGiftData",function(...)module(...,_SC"BindableData",_PS)function ctor(a)a._gold_recharge=0 a._gold_recharge_all
=0 a._cur_resetTime=0 end function toString(a)return"ActFirstGiftData"end function methodName(a)return g.netConst.CS_ACTIVITY_FIRSTGIFT_INFO
end function parseData(a,b)a._gold_recharge=tonumber(b)or(type(b)=="table"and tonumber(b.gold or b[1]))or 0 a._gold_recharge_all
=g.mainData.userdata.gold_recharge_accum_all a._cur_resetTime=a:getResetBeginTime()a:push2FixedTimeRefreshNoDelay()g.mainData.userdata:bindSetter(
"gold_recharge_accum_all",a.rechargeChange,a)end function fixedTimeRefreshNoDelay(a)local b=a:getResetBeginTime()if a._cur_resetTime
<b then a._gold_recharge=0 g.mainData.userdata:resetFirstRecharge()end end _B(_M,"getResetBeginTime",7489)function
rechargeChange(a)local b=tonumber(g.mainData.userdata.gold_recharge_accum_all)or 0 local c=tonumber(a._gold_recharge_all)
or b local d=b-c a._gold_recharge_all=b a._gold_recharge=(tonumber(a._gold_recharge)or 0)+d end end)_R(
"game/gamedata/ActForwardPurchaseData",function(...)module(...,seeall("game.gamedata.base.BaseFestivalActivityData"),_PS)
_csMethodConst="CS_ACTIVITY_FORWARD_PURCHASE_GETINFO"_staticReaderKey="actForwardPurchaseReader"_timeFestivalConst=
"ACTIVITY_PURCHASEFORWARD_REWARD"function ctor(a)a:regScUpdateForwardPurchase()super.ctor(a)end function
actForwardPurchaseIsOpen(a)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_PURCHASEFORWARD_REWARD)then Logger.showWarning(
"直购活动未开启！")return false end if g.mainData.userdata.activity_forward_furchase_close then Logger.showWarning("直购活动后端关闭！")
return false end if a.info.ret=="activity not open"then Logger.showWarning("直购活动未开启！")return false end local b=a:getWebData()[
1].systemopenlv if not a.level then a.level=g.mainData.userdata.level end if a.level<b then Logger.showWarning("等级不够！")
return false end if a.info.ret=="system end"then Logger.showWarning("直购系统已结束！")return false end return true end function
parseData(a,b)if not a:actForwardPurchaseIsOpen()then Logger.showWarning("直购活动未开启！")return end if g.mainData.userdata.activity_forward_furchase
then Logger.showWarning("直购活动后端关闭！")return end a.info_changed=false a.info=b a.info.flag_for_client=true end function
fixedTimeRefreshData(a)if not a:actForwardPurchaseIsOpen()then Logger.showWarning("直购活动未开启！")return end a:resetState()a.info_changed
=true end function getWebData(a)if a.WebDatas then return a.WebDatas end local b=a.data or g.festivalManager:getDb(g.festivalConst.ACTIVITY_PURCHASEFORWARD_REWARD)
local c={}for d,e in ipairs(b:getAllIds())do table.insert(c,b:getRowById(e))end a.WebDatas=c return c end function
refreshRedpoint(a)if not a:actForwardPurchaseIsOpen()then Logger.showWarning("直购活动未开启！")return end return false end
function checkActForwardPurchaseRP(a)if g.SDKUtil.getAppleReviewState()then return false end if not a:actForwardPurchaseIsOpen()
then Logger.showWarning("直购活动未开启！")return false end return true end function getActForwardPurchaseTimeLeft(a,b)local c=a:getInfo().system_start_time
+b.timeexpire local d=math.min(c,a:getActEndTime())return d-g.timeManager:getServerTime()end function
regScUpdateForwardPurchase(a)g.network:ins():regPushCallback(g.netConst.SC_UPDATE_FORWARD_PURCHASE,function(b)a:onUpdateForwardPurchase(
b)end)end function onUpdateForwardPurchase(a,b)local c=function()if a.delay_timer then g.timerManager:removeTimer(a.delay_timer)
end a.delay_timer=nil if b.voucher then g.alertManager:showAlert(lang("translate_2672"),function(...)local c=a:getInfo()
c.voucher=b.voucher c.flag_for_client=not c.flag_for_client a:setInfo(c)end,lang("friend_18"),nil,lang("ui_2568"),lang(
"friend_20"),true)return end g.mainData.userdata:addVipExp(b.vipExp)g.rewardManager:addRewardsByFixTb(b.reward,false)g.moduleManager.open(
g.panelNameConst.gainItemListInfoPanel,b.reward)local c=a:getInfo()c.va_buy=b.va_buy c.flag_for_client=not c.flag_for_client
a:setInfo(c)end a.delay_timer=g.timerManager:addTimer(0.01,nil,c,1)end end)_R("game/gamedata/ActGrowUpData",function(...)
module(...,_SC"BindableData",_PS)growUpData={}function toString(a)return"ActGrowUpData"end function methodName(a)return
g.netConst.CS_ACTIVITY_GROW_UP_GETINFO end function parseData(a,b)Logger.showInfo("ActGrowUpData--%s",b)a.growUpData=b
end function showRedPoint(a)local b=g.databaseManager.activityReader:getNodeIdById(g.activityConst.ACTIVITY_2)if not g.mainData.openSwitchData:isAlreadyOpen(
b)then return false end local c=g.mainData.userdata.level local d=g.databaseManager.activityGrowUpReader:getAllIds()for
e,f in ipairs(d)do local h=g.databaseManager.activityGrowUpReader:getRowById(f)if h["lv"]<=c and not a:checkIsGetRewardByLv(
h["lv"])then return true end end return false end _B(_M,"checkIsGetRewardByLv",3105)function checkAllRewardGetOver(a)
local b=g.databaseManager.activityReader:getNodeIdById(g.activityConst.ACTIVITY_2)if not g.mainData.openSwitchData:isAlreadyOpen(
b)then return true end local c=g.mainData.userdata.level local d=g.databaseManager.activityGrowUpReader:getAllIds()for e,
f in ipairs(d)do local h=g.databaseManager.activityGrowUpReader:getRowById(f)if not a:checkIsGetRewardByLv(h["lv"])then
return false end end return true end function getOpenSwitchEnums(a)return{g.databaseManager.activityReader:getNodeIdById(
g.activityConst.ACTIVITY_2)}end end)_R("game/gamedata/ActGrowthData",function(...)module(...,_SC"BindableData",_PS)
function toString(a)return"ActGrowthData"end function ctor(a)super.ctor(a)a.initPoint=true end function methodName(a)
return g.netConst.CS_ACTIVITY_GROWTH_GETINFO end function parseData(a,b)Logger.showInfo("self.growthData--%s",a.growthData)
a.growthData=b g.mainData.userdata:bindSetter("vip",a._vipChange,a)end _B(_M,"_vipChange",3443)function
checkAllRewardGetOver(a)local b=g.databaseManager.activityReader:getNodeIdById(g.activityConst.ACTIVITY_6)if not g.mainData.openSwitchData:isAlreadyOpen(
b)then return true end if not a:isBuy()then return false end local c=a.growthData["va_gold"]local d=g.mainData.userdata.level
local e=g.databaseManager.activityGrowthGoldReader:getAllIds()for f,h in ipairs(e)do if not c[tostring(h)]then return
false end end return true end function checkAllBenefitRewardGetOver(a)local b=g.databaseManager.activityReader:getNodeIdById(
g.activityConst.ACTIVITY_21)if not g.mainData.openSwitchData:isAlreadyOpen(b)then return true end local c=a.growthData[
"va_benefit"]local d=g.mainData.userdata.level local e=g.databaseManager.activityGrowthBenefitReader:getAllIds()for f,h
in ipairs(e)do if not c[tostring(h)]then return false end end return true end function isBuy(a)return a.growthData[
"is_buy"]==1 end function checkRedPointTips(a)local b=g.databaseManager.activityReader:getNodeIdById(g.activityConst.ACTIVITY_6)
if not g.mainData.openSwitchData:isAlreadyOpen(b)then return false end a.dbdata=a.dbdata or g.databaseManager.activityGrowthConfigReader:getRowById(
1)if not a:isBuy()and a.dbdata["vip_level"]<=g.mainData.userdata.vip then return a.initPoint elseif not a:isBuy()then
return false end local c=a.growthData["va_gold"]local d=g.mainData.userdata.level local e=g.databaseManager.activityGrowthGoldReader:getAllIds()
for f,h in ipairs(e)do local i=g.databaseManager.activityGrowthGoldReader:getRowById(h)if i["need_level"]<=d and not c[
tostring(i["id"])]then return true end end return false end function checkBenefitRedPointTips(a)local b=g.databaseManager.activityReader:getNodeIdById(
g.activityConst.ACTIVITY_21)if not g.mainData.openSwitchData:isAlreadyOpen(b)then return false end local c=a.growthData[
"va_benefit"]local d=a.growthData["userNum"]local e=g.databaseManager.activityGrowthBenefitReader:getAllIds()local f=g.mainData.userdata.level
for h,i in ipairs(e)do local j=g.databaseManager.activityGrowthBenefitReader:getRowById(i)if not c[tostring(j["id"])]
then return j["need_number"]<=d or j["need_level"]<=f end end return false end function getOpenSwitchEnums(a)return{g.databaseManager.activityReader:getNodeIdById(
g.activityConst.ACTIVITY_6)}end end)_R("game/gamedata/ActHappyLotteryData",function(...)module(...,_SC"BindableData",_PS)
RpNode=_RS"redPoint.RpNode"lucky_coin=0 happy_lottery_coin=0 golden_cup=0 copper_cup=0 pottery_cup=0 _first_ten=nil
_drawn_num=nil _recharge_num=nil _recharge_get=nil _show_buy_flag=nil _day_index=nil _resultNum=nil _is_read_only=false
_is_skip_tips=false exchangeRpTab={}_B(_M,"ctor",223)function toString(a)return"ActHappyLotteryData"end function
methodName(a)return g.netConst.CS_ACTHAPPYLOTTERY_GETINFO end function parseData(a,b)if type(b)~="table"or not next(b)
then a._server_is_open=false else local c=b a._first_ten=c.first_ten or 0 a._drawn_num=c.drawn_num or 0 a._login_tab=c.va_login
or{}a.cur_recharge_goldNum=g.mainData.userdata.gold_recharge_accum_all a.happy_lottery_coin=c.ticket_num or 0 a.golden_cup
=c.gold_bowl_num or 0 a.copper_cup=c.silver_bowl_num or 0 a.pottery_cup=c.copper_bowl_num or 0 a._recharge_num=c.va_recharge_num
or{}a._recharge_get=c.va_recharge_info or{}a._draw_return_tab=c.va_draw_return or{}a._task_finish_num=c.va_task_num or{}
a._welfare_get_info=c.va_task_info or{}a.exchange_tab=c.va_exchange or{}a.sell_tab=c.va_happy_shop or{}a._server_is_open
=true a:setDayIndx()a:addBindable()a:creatRpNode()end end function addBindable(a)regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,
a.onRechargeAccum,a)g.mainData.userdata:bindSetter("gold_recharge_accum_all",a.onRechargeItem,a)g.network:regPushCallback(
g.netConst.SC_ACTHAPPYLOTTERY_FINISHTASK,function(b)a:onChangeTaskNum(b)end)end function onRechargeAccum(a,b)if(not g.festivalManager:isOpen(
g.festivalConst.ACTIVITY_HAPPYLOTTERY))then return end local c=b.data["num"]a:updateRechargeNum(c)end function
onRechargeItem(a)if(not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_HAPPYLOTTERY))or a:getReadOnlyState()then
return end local b={}local c=(g.mainData.userdata.gold_recharge_accum_all-a.cur_recharge_goldNum)a.cur_recharge_goldNum=
g.mainData.userdata.gold_recharge_accum_all a:updateRechargeNum(c/10)end function updateRechargeNum(a,b)if(not g.festivalManager:isOpen(
g.festivalConst.ACTIVITY_HAPPYLOTTERY))then return end if not g.festivalManager:getDb(g.festivalConst.ACTIVITY_HAPPYLOTTERY)
then return end local c=g.festivalManager:getDb(g.festivalConst.ACTIVITY_HAPPYLOTTERY)._dataTable[1]local d=c.recharge_level
for e=1,#d do local f=d[e]/10 if b==f then a:addRechargeTimes(tostring(e))end end end function setDrawReturnNum(a,b,c)a._draw_return_tab[
b]=c a.rpNode_return:clearState()end function setShopBuyNum(a,b,c)if not a.sell_tab[b]then a.sell_tab[b]=0 end a.sell_tab[
b]=a.sell_tab[b]+c end function setTaskNum(a,b)a._welfare_get_info[b]=g.timeManager:getServerTime()a.rpNode_welfare:clearState()
end function setRechargeTaskNum(a,b)if not a._recharge_get[b]then a._recharge_get[b]=0 end a._recharge_get[b]=a._recharge_get[
b]+1 a.rpNode_welfare:clearState()end function addRewardExchangeData(a,b,c)if a.exchange_tab and b and c then if not a.exchange_tab[
b]then a.exchange_tab[b]=0 end a.exchange_tab[b]=a.exchange_tab[b]+c end end function getLuckyCoin(a)return a.lucky_coin
end function addLuckyCoin(a,b)a.lucky_coin=a.lucky_coin+b end function delLuckyCoin(a,b)a.lucky_coin=a.lucky_coin-b end
function getHappyLotteryCoin(a)return a.happy_lottery_coin end function addHappyLotteryCoin(a,b)a.happy_lottery_coin=a.happy_lottery_coin
+b end function delHappyLotteryCoin(a,b)a.happy_lottery_coin=a.happy_lottery_coin-b end function getGoldenCup(a)return a.golden_cup
end function addGoldenCup(a,b)a.golden_cup=a.golden_cup+b end function delGoldenCup(a,b)a.golden_cup=a.golden_cup-b end
function getCopperCup(a)return a.copper_cup end function addCopperCup(a,b)a.copper_cup=a.copper_cup+b end function
delCopperCup(a,b)a.copper_cup=a.copper_cup-b end function getPotteryCup(a)return a.pottery_cup end function
addPotteryCup(a,b)a.pottery_cup=a.pottery_cup+b end function delPotteryCup(a,b)a.pottery_cup=a.pottery_cup-b end
function addDrawTimes(a,b,c)if a._drawn_num then a._drawn_num=a._drawn_num+c end a._resultNum=b a.rpNode_return:clearState()
end function getIsSkipTips(a)return a._is_skip_tips end function setIsSkipTips(a,b)a._is_skip_tips=b or false end
function onChangeTaskNum(a,b)if b and type(b)=="table"then for c,d in pairs(b)do a._task_finish_num[c]=d a.rpNode_welfare:clearState()
end end end function addRechargeTimes(a,b)if not a._recharge_num[b]then a._recharge_num[b]=0 end a._recharge_num[b]=a._recharge_num[
b]+1 a.rpNode_welfare:clearState()end function getSeverIsOpen(a)return a._server_is_open end _B(_M,"setShowBuyFlag",566,
"getShowBuyFlag",72)function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_115}end function setDayIndx(a)if not g.festivalManager:isOpen(
g.festivalConst.ACTIVITY_HAPPYLOTTERY)then return end local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_HAPPYLOTTERY)
if not b then return end local c=b.startTime local d=g.timeUtil:getToday0AmTimeStamp(c)local e=g.timeManager:getServerTime()
a.curTime=e local f=e-d local h=math.ceil(f/(86400))a._day_index=h local i=g.festivalManager:getDb(g.festivalConst.ACTIVITY_HAPPYLOTTERY)
local j=i._dataTable[1]a._is_read_only=j.login_num<a._day_index and true or false end function getReadOnlyState(a)return
a._is_read_only end function setReadOnlyState(a,b)a._is_read_only=b or false end function refreshDateInfo(a)if a:getReadOnlyState()
then return end local b=a._day_index or 1 local c=g.timeUtil:getDateByTime(a.curTime)local d=g.timeManager:getServerTime()
if d>g.timeUtil:getTimeByDate({year=c.year,month=c.month,day=c.day+1,hour=0,min=0,sec=0})then a._day_index=a._day_index+
1 a.rpNode_welfare:clearState()end end function setLoginState(a,b)a._login_tab[b]=g.timeManager:getServerTime()a.rpNode_welfare:clearState()
end function isHaveReturnToOn(a)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_HAPPYLOTTERY)or a:getReadOnlyState()
then return false end local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_HAPPYLOTTERY)if not b then return false
end local c=b._dataTable[1].raffle_times or{}for d=1,#c do local e=a._draw_return_tab[tostring(d)]or nil if a._drawn_num
>=c[d]and not e then return true end end return false end function isHaveWelfareToOn(a)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_HAPPYLOTTERY)
or a:getReadOnlyState()then return false end local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_HAPPYLOTTERY)if
not b then return false end local c=b._dataTable[1]local d=c.task_condition local e=#d local f=tostring(a._day_index)if
not a._login_tab[f]then return true end for h=1,e do local i=d[h][1]local j=d[h][2]local k=0 if i==5 then k=a._recharge_num[
tostring(h)]or 0 local l=a._recharge_get[tostring(h)]or 0 if l<j and k>l then return true end else local m=a._welfare_get_info[
tostring(h)]k=a._task_finish_num[tostring(i)]or 0 if k>=j and(not m)then return true end end end return false end
function isHaveExchcangeToOn(a)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_HAPPYLOTTERY)then return false
end local b=g.festivalManager:getDb(g.festivalConst.ACTIVITY_HAPPYLOTTERY)if not b then return false end local c=b._dataTable[
1]local d={a.golden_cup,a.copper_cup,a.pottery_cup}local e={}local f=c.exchange_price local h=c.exchange_times local i=c.gold_exchange_condition
local j={}local k=false for l=1,#h do local m=1 if f[l][1]==g.priceTypeConst.GOLDEN_CUP then m=1 elseif f[l][1]==g.priceTypeConst.COPPER_COIN
then m=2 else m=3 end j[l]=d[m]>=f[l][3]local n=a.exchange_tab[string.format("%s",l)]or 0 j[l]=j[l]and h[l]>n if a._drawn_num
<i[l]then j[l]=false end e[m]=e[m]or j[l]end k=k or e[1]or e[2]or e[3]for o=1,#e do a.exchangeRpTab[o]=e[o]end
sendNotification(g.noteConst.NOTE_EXCHANGE_SHOW_RED_POINT)return k end function onRpNodeRootChange(a,b)sendNotification(
g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_HAPPYLOTTERY,isShow=b,isAct=true})end function
creatRpNode(a)a.rpNode_root=RpNode:new()a.rpNode_root:setRootChangeCallback(function(b)a:onRpNodeRootChange(b)end)a.rpNode_return
=RpNode:new()a.rpNode_return:setLeafCheckCallback(function()return a:isHaveReturnToOn()end)a.rpNode_root:addChild(a.rpNode_return)
a.rpNode_welfare=RpNode:new()a.rpNode_welfare:setLeafCheckCallback(function()return a:isHaveWelfareToOn()end)a.rpNode_root:addChild(
a.rpNode_welfare)a.rpNode_exchcange=RpNode:new()a.rpNode_exchcange:setLeafCheckCallback(function()return a:isHaveExchcangeToOn()
end)a.rpNode_root:addChild(a.rpNode_exchcange)a.rpNode_root:getState()end end)_R("game/gamedata/ActHeroGiftData",
function(...)module(...,_SC"BindableData",_PS)function ctor(a)a.stateId=1 a.gottenReward={}end function methodName(a)
return g.netConst.CS_ACTIVITY_HEROGIFT_GETINFO end function getSData(a)return g.festivalManager:getDb(g.festivalConst.ACTIVITY_HERO_GIFT)
end function getGottenRewardById(a,b)if a.gottenReward[b]then return a.gottenReward[b]end return false end function
parseData(a,b)if type(b)~="table"or b.gottenReward==nil then return end if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_HERO_GIFT)
then return end local c=a:getSData()local d=c:getAllIds()local e=g.timeManager:getServerTime()local f=e-g.timeUtil:getToday0AmTimeStamp(
e)local h local i=#d a.idLen=i local j={}for k=1,i do j[k]=false end for l,m in ipairs(b.gottenReward)do j[m]=true end a.gottenReward
=j for n,o in ipairs(d)do local p=g.timeUtil:getSecondByStr(c:getRowById(o).time_interval[1])if f<p then h=o break end
end if not h then if f<=g.timeUtil:getSecondByStr(c:getRowById(i).time_interval[2])then h=i+1 else h=i+2 end end a.stateId
=h local q if h==i+1 then q=g.timeUtil:getSecondByStr(c:getRowById(i).time_interval[2])-f+1 elseif h==i+2 then else q=g.timeUtil:getSecondByStr(
c:getRowById(h).time_interval[1])-f end if q then a.stateTimer=g.timerManager:addTimer(q,nil,a.onTimerCallback,1,nil,a)
end a:push2FixedTimeRefreshData()end function fixedTimeRefreshData(a)if g.actRedPointManager.clearAllState then g.actRedPointManager:clearAllState()
end a:resetState()a:unregFixedTimeRefreshData()end function onTimerCallback(a)local b=a:getSData()local c=g.timeManager:getServerTime()
local d=c-g.timeUtil:getToday0AmTimeStamp(c)local e=b:getAllIds()local f=#e local h=a.stateId+1 a.stateId=h local i if h
==f+1 then i=g.timeUtil:getSecondByStr(b:getRowById(f).time_interval[2])-d+1 elseif h==f+2 then else i=g.timeUtil:getSecondByStr(
b:getRowById(h).time_interval[1])-d end if i then a.stateTimer=g.timerManager:addTimer(i,nil,a.onTimerCallback,1,nil,a)
else g.timerManager:removeTimer(a.stateTimer)a.stateTimer=nil end sendNotification(g.noteConst.ACTIVITY_HEROGIFT_STATE_CHANGE)
g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_53]:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_53)
end function enter(a,b)g.network:sendMsg(g.netConst.CS_ACTIVITY_HEROGIFT_ENTER,function(c,d)a:onEnter(c,b)end,{})end
function onEnter(a,b,c)a.receiveList={}local d=#b.receiveList for e=1,d do a.receiveList[e]=b.receiveList[d+1-e]end g.network:regPushCallback(
g.netConst.SC_ACTIVITY_HEROGIFT_OTHER_RECEIVE,function(b)a:onReceiveOtherData(b)end)if c then c()end end function
onReceiveOtherData(a,b)table.insert(a.receiveList,b)if#a.receiveList>10 then table.remove(a.receiveList,1)end
sendNotification(g.noteConst.ACTIVITY_HEROGIFT_RECEIVE_REPORT)end function leave(a)g.network:sendMsg(g.netConst.CS_ACTIVITY_HEROGIFT_LEAVE,
function(b,c)a:onLeave(b)end,{})end function onLeave(a,b)g.network:removePushCallback(g.netConst.SC_ACTIVITY_HEROGIFT_OTHER_RECEIVE)
end function receiveGift(a,b)g.network:sendMsg(g.netConst.CS_ACTIVITY_HEROGIFT_RECEIVE_GIFT,function(c,d)a:onReceiveGift(
c,a.stateId-1,b)end,{a.stateId-1})end function onReceiveGift(a,b,c,d)a.gottenReward[c]=true g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,
b.reward)g.rewardManager:addRewardsByFixTb(b.reward,false)if d then d()end g.actRedPointManager.rpNodes[g.activityConst.ACTIVITY_53]:clearState()
g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_53)end function checkRedPoint(a)if not a.isok then return
false end if a.stateId and a.stateId>1 and a.stateId<=a.idLen+1 then if a.gottenReward[a.stateId-1]then return false
else return true end else return false end end end)_R("game/gamedata/ActHeroesTreasureData",function(...)module(...,_SC
"BindableData",_PS)TASK_STATE={NOT_ACH=1,CAN_REC=2,HAS_REC=3}function ctor(a)a._data={}a._taskData={}a._rechargeData={}a._curGridData
={}a._allRewardData={}a._allNormalReward={}a._mergeNormalData={}a._allSpecialReward={}a._heroesTreasureCoinCostData={}a._goldCostDataList
={}a._curIndex=1 a._goldCostNum=0 a._maxFloor=5 a._maxGoldCostNum=5 a._gridNum=0 a._maxGridNum=24 a._gridInfo={}a._aimRewardIndex
=0 a._aimTmpRewardIndex=0 a._curFloorRewardData={}a._goldRechargeNum=0 a._achieveNum=0 a._hasRecAim=false if a.initRewardData
and g and g.festivalManager and g.festivalConst and g.festivalManager:getDb(g.festivalConst.ACTIVITY_HEROES_TREASURE)
then a:initRewardData()end g.network:regPushCallback(g.netConst.SC_HEROES_TREASURE_TASK_FRESH,function(b)a:onTaskStateChange(
b)end)g.network:regPushCallback(g.netConst.SC_HEROES_TREASURE_RECHARGE_FRESH,function(b)a:onRecharge(b)end)end function
methodName(a)return g.netConst.CS_HEROES_TREASURE_GETINFO end function parseData(a,b)if type(b)~="table"or b=="not open"
or not a:isOpen(true)then return end a:push2FixedTimeRefreshData()a:initRewardData()g.util.dump(b,
"CS_BINGO_GET_INFO==========")a._goldCostNum=b.buy_num a._curIndex=b.layer_id a._aimRewardIndex=b.ultimate_prize_idx or
0 a._gridInfo=b.prize_info a._goldRechargeNum=b.golds_num if not g.util:tableIsNil(a._gridInfo)then for c,d in pairs(a._gridInfo)
do if d.is_ultimate then a._hasRecAim=true break end end end local e=type(b.recharge)=="table"and b.recharge or{}for f,h
in pairs(e)do for i,j in pairs(a._rechargeData)do if h.id==j.id then j.taskState=h.progress j.require=h.require break
end end end local k=type(b.task)=="table"and b.task or{}for l,m in pairs(k)do for n,o in pairs(a._taskData)do if m.id==o.id
then o.achNum=m.num o.taskState=m.progress o.require=m.require if m.type==8 and a._achieveNum<m.num then a._achieveNum=m.num
end end end end g.mainData.userdata:bindSetter("gold_recharge_accum_all",a.rechargeChange,a)g.mainData.dayTaskData:bindSetter(
"score",a.integrationChange,a)a._cur_daily_score=g.mainData.dayTaskData.score a._cur_has_gold=g.mainData.userdata.gold_recharge_accum_all
a:refreshRedpoint()end function initRewardData(a)if not(g.databaseManager and g.databaseManager.activityHeroesTreasure)
then return end local b=g.databaseManager.activityHeroesTreasure:getAllIds()for c,d in pairs(b)do local e=g.databaseManager.activityHeroesTreasure:getRowById(
tonumber(d))a._allRewardData[e.layer_num]=e a._allNormalReward[e.layer_num]={}a._allNormalReward[e.layer_num].layerNum=e.layer_num
a._allNormalReward[e.layer_num].itemData=e.normal_reward a._allSpecialReward[e.layer_num]={}a._allSpecialReward[e.layer_num].layerNum
=e.layer_num a._allSpecialReward[e.layer_num].itemData=e.specially_reward a._curGridData[e.layer_num]=e.coordinate if e.cyclically
==1 then a._maxFloor=e.layer_num end end local f=g.databaseManager.activityHeroesTreasureConfig:getRowById(1)a._heroesTreasureCoinCostData
=f.box_open[1]a._goldCostDataList=f.gold_cost[1]a._maxGoldCostNum=f.gold_num a:initTaskData()a:initRechargeData()end
function initTaskData(a)local b=a:getDbData()for c,d in pairs(b._dataTable)do if not g.util:tableIsNil(d)then a._taskData[
c]=d a._taskData[c].curTaskType=1 a._taskData[c].taskState=TASK_STATE.NOT_ACH end end end function initRechargeData(a)
local b=g.databaseManager.activityHeroesTreasureRecharge:getAllIds()for c,d in pairs(b)do local e=g.databaseManager.activityHeroesTreasureRecharge:getRowById(
tonumber(d))a._rechargeData[d]=e a._rechargeData[d].curTaskType=2 a._rechargeData[d].taskState=TASK_STATE.NOT_ACH end
end function getRewardById(a,b)return a._allRewardData[b]end function getNormalReward(a,b)return a._allNormalReward[b]
end function getMergeNormalReward(a)if a._mergeNormalData and#a._mergeNormalData>0 then return a._mergeNormalData end a._mergeNormalData
={}for b,c in pairs(a._allNormalReward)do a._mergeNormalData[c.layerNum]={}a._mergeNormalData[c.layerNum].itemData={}a._mergeNormalData[
c.layerNum].layerNum=c.layerNum table.insert(a._mergeNormalData[c.layerNum].itemData,c.itemData[1])for d,e in pairs(c.itemData)
do local f=false for g,h in pairs(a._mergeNormalData[c.layerNum].itemData)do if e[1]==h[1]and e[2]==h[2]and e[3]==h[3]
then f=true break end end if not f then table.insert(a._mergeNormalData[c.layerNum].itemData,e)end end end return a._mergeNormalData
end function getHeroesTreasureData(a)return a._heroesTreasureCoinCostData end function getGoldCostList(a)return a._goldCostDataList
end function getGridNum(a)return a._allRewardData[a._curIndex].reward_num end function getCurFloorNum(a)return a._curIndex
end function setAimReward(a,b)a._aimRewardIndex=b end function getAimReward(a)if a._aimRewardIndex>0 then return a._allSpecialReward[
a._curIndex].itemData[a._aimRewardIndex]end return nil end function setTmpAimReward(a,b)a._aimTmpRewardIndex=b end
function getAimTmpReward(a)if a._aimTmpRewardIndex>0 then return a._allSpecialReward[a._curIndex][a._aimTmpRewardIndex]
end return nil end function setNextFloor(a)a._curIndex=(a._curIndex>=a._maxFloor and a._maxFloor or a._curIndex+1)a._aimRewardIndex
=0 a._gridInfo={}a._hasRecAim=false end function fixedTimeRefreshData(a)a:resetTaskData()a._goldCostNum=0
sendNotification(g.noteConst.ACT_HEROES_TREASURE_REFRESH)end _B(_M,"isFunctionOpen",540)function isOpen(a,b)if not g.festivalManager:isOpen(
g.festivalConst.ACTIVITY_HEROESTREASURE)then if not b then g.alertSuspend:showAlert(lang("translate_2934"))end return
false end if a:getActStageForTime()<=0 then return false end return true end function getActivityName(a)return g.festivalConst.ACTIVITY_HEROESTREASURE
end function getDbData(a)return g.festivalManager:getDb(g.festivalConst.ACTIVITY_HEROESTREASURE)end function
getActStageForTime(a)local b=g.timeManager:getServerTime()local c=a:getDbData().endTime return c-b end function
onTaskStateChange(a,b)if not g.util:tableIsNil(b)then for c,d in pairs(a._taskData)do if d.id==b.id then d.achNum=b.num
d.taskState=b.progress end end end a:refreshRedpoint()end function receiveTaskReward(a,b)for c,d in pairs(a._taskData)do
if d.id==b.id then d.achNum=b.require d.taskState=3 end end end function integrationChange(a,b)if not a:isOpen()then
return end local d=tonumber(g.mainData.dayTaskData.score)or 0 local c=d-(tonumber(a._cur_daily_score)or 0)a._cur_daily_score=d a._achieveNum=(tonumber(a._achieveNum)or 0)+c end function
resetTaskData(a)if not a:isOpen()then return end for b,c in pairs(a._taskData)do if c.period==1 then c.taskState=
TASK_STATE.NOT_ACH end end end function onRecharge(a,b)if not a:isOpen()then return end if not g.util:tableIsNil(b)and
not g.util:tableIsNil(b.recharge_ids)then for c,d in pairs(b.recharge_ids)do for e,f in pairs(a._rechargeData)do if d==f.id
then f.taskState=TASK_STATE.CAN_REC break end end end a._goldRechargeNum=b.gold_num end a:refreshRedpoint()end function
rechargeChange(a)if not a:isOpen()then return end local b=(g.mainData.userdata.gold_recharge_accum_all-a._cur_has_gold)a._goldRechargeNum
=a._goldRechargeNum+b end function receieveRecharge(a,b)for c,d in pairs(a._rechargeData)do if d.id==b.id then d.taskState
=3 end end end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_193}end function refreshRedpoint(a)if not a:isOpen()
then Logger.showWarning("活动未开启！")return end local b=false b=a:checkTaskRed()if not b then b=a:checkRechargeRed()end if
not b then b=a:checkCoinRed()end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_HEROESTREASURE,
isShow=b,isAct=true})return false end function checkTaskRed(a)for b,c in pairs(a._taskData)do if c.taskState==TASK_STATE.CAN_REC
then return true end end return false end function checkRechargeRed(a)for b,c in pairs(a._rechargeData)do if c.taskState
==TASK_STATE.CAN_REC then return true end end return false end function checkCoinRed(a)local b=false local c=a:getHeroesTreasureData()
local d=g.mainData.bagData:getNumByTempId(c[2])b=c[3]<=d return b end end)_R("game/gamedata/ActIntegralExchangeData",
function(...)module(...,_SC"BindableData",_PS)function methodName(a)return"activityIntegralExchange.getInfo"end function
isFunctionOpen()return g.festivalManager:isOpen(g.festivalConst.ACTIVITY_INTEGRAL_EXCHANGE)end function parseData(a,b)if
not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_INTEGRAL_EXCHANGE)then return end a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_INTEGRAL_EXCHANGE)
a.rechargeTime=a.db.endTime-86400 local c=a.db:getAllIds()a.listDatas={}local d={}for e,f in ipairs(c)do local h=a.db:getRowById(
f)table.insert(a.listDatas,h)d[tostring(f)]=0 end a.integral=b["integral"]or 0 a.va_reward=b["va_reward"]or d a.recharge
=b["recharge"]or 0 a:push2FixedTimeRefreshData()if a.isBind==true then return end a.isBind=true a:setCurRechargeGoldNum(
g.mainData.userdata.gold_recharge_accum_all)g.mainData.userdata:bindSetter("gold_recharge_accum_all",a._rechargeChange,a)
regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)end function onRechargeAccum(a,b)if a.rechargeTime<g.timeManager:getServerTime()
then return end local c=b.data["num"]*10 or 0 a.recharge=a.recharge+c a.integral=a.integral+c a.isrecharge=not a.isrecharge
end function _rechargeChange(a)if a.rechargeTime<g.timeManager:getServerTime()then return end local b=(g.mainData.userdata.gold_recharge_accum_all
-a.cur_recharge_goldNum)a:setCurRechargeGoldNum(g.mainData.userdata.gold_recharge_accum_all)local c=g.databaseManager.currentConfigReader:getConfig()
a.recharge=a.recharge+b a.integral=a.integral+b*c["switch_relation"]a.isrecharge=not a.isrecharge end _B(_M,
"setCurRechargeGoldNum",574,"fixedTimeRefreshData",175)function getRpState(a)if g.SDKUtil.getAppleReviewState()then
return false end if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_INTEGRAL_EXCHANGE)then return false end if(a.listDatas
==nil)then return false end for b,c in ipairs(a.listDatas)do local d=a.va_reward[tostring(c.id)]or 0 local e=a.integral
or 0 if a.va_reward and d<c.exchange_num and e>c.exchange_limit then return true end end return false end function
getOpenSwitchEnums(a)return{g.databaseManager.activityReader:getNodeIdById(g.activityConst.ACTIVITY_49)}end end)_R(
"game/gamedata/ActKingContendData",function(...)module(...,_SC"BindableData",_PS)Composite=_RM
"actKingContend.struct.base.Composite"CompStageInfo=_RM"actKingContend.struct.CompStageInfo"TotalListInfo=_RM
"actKingContend.struct.TotalListInfo"LeafAchivementDto=_RM"actKingContend.struct.LeafAchivementDto"LeafTaskDto=_RM
"actKingContend.struct.LeafTaskDto"LeafGiftDto=_RM"actKingContend.struct.LeafGiftDto"LeafRankDto=_RM
"actKingContend.struct.LeafRankDto"LeafPosDto=_RM"actKingContend.struct.LeafPosDto"FestivalConfigUnit=_RM
"actKingContend.unit.FestivalConfigUnit"StageUnit=_RM"actKingContend.unit.StageUnit"RpNode=_RS"redPoint.RpNode"function
ctor(a)super.ctor(a)a.activity_csrank_close=false a.select={}a.select_stage_index=1 a.king_contend_score=0 g.network:regPushCallback(
g.netConst.CS_KINGCONTEND_PUSH_TASK,function(b)a:onPushTask(b)end)end function methodName(a)return g.netConst.CS_KINGCONTEND_GET_INFO
end _B(_M,"isFunctionOpen",540)function isOpen(a,b)if g.mainData.userdata.activity_csrank_close then return false end if
a.activity_csrank_close then return false end local c=g.databaseManager.openSwitchReader:getInfoById(g.openSwitchConst.NODE_205)
local d=tonumber(c and c.require_lv)or 0 if(tonumber(g.mainData.userdata and g.mainData.userdata.level)or 0)<d then
return false end if not g.festivalManager:isOpen(a:getActivityName())then if not b then g.alertSuspend:showAlert(lang(
"translate_2934"))end return false end return true end _B(_M,"getWebDbData",1338)function getStageUnit(a)return a.stageUnit
or StageUnit:new()end _B(_M,"getActivityName",277)function parseData(a,b)if type(b)~="table"or b=="not open"or not a:isOpen(
true)then a.activity_csrank_close=true return end a:push2FixedTimeRefreshData()a.data=b a:setCurRechargeGoldNum(g.mainData.userdata.gold_recharge_accum_all)
a:fixDbData()a:fixUnit()a:fixData()a:regBind()if not a.rpNode_root then a:creatRpNode()end end _B(_M,
"fixedTimeRefreshData",2,"setCurRechargeGoldNum",574,"regBind",4929)function _rechargeChange(a)local b=(g.mainData.userdata.gold_recharge_accum_all
-a.cur_recharge_goldNum)a:setCurRechargeGoldNum(g.mainData.userdata.gold_recharge_accum_all)a:addRechargeGiftNum(b/10)a:refreshStage()
end function onRechargeAccum(a,b)local c=b.data["num"]a:addRechargeGiftNum(c)a:refreshStage()end function
addRechargeGiftNum(a,b)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_KINGCONTEND)then return end local c,d=a.stageUnit:getCurClientStage()
local e=a.stageUnit:getStageCound()-1 if c==g.actKingContendConst.TURN_OVER then return false elseif d==g.actKingContendConst.STATUS_STAT
then return false end local f=a.root:get(c)local h=f:get("gift")for i,j in ipairs(h.member)do if j.dbData.charge_require
==b then local k=j:getBuyNum()+1 j:setBuyNum(k)end end end function fixDbData(a)a.webDbReader=a.webDbReader or a:getWebDbData()
a.achievementReader=a.achievementReader or g.databaseManager.csrankAchievementReader a.rankRewardReader=a.rankRewardReader
or g.databaseManager.csrankRankRewardReader a.taskReader=a.taskReader or g.databaseManager.csrankTaskReader a.giftReader
=a.giftReader or g.databaseManager.csrankGiftReader a.descReader=a.descReader or g.databaseManager.csrankDescReader end
function fixUnit(a)a.stageUnit=StageUnit:new()end function fixData(a)if type(a.data)~="table"or not a.webDbReader then
return end a.stage_info=type(a.data.stage_info)=="table"and a.data.stage_info or{}a.cur_stage=a.data.cur_stage local b=a.webDbReader:getAllIds()
a.root=Composite:new()for c,d in pairs(b)do if d~=99 then local e=a.stage_info[tostring(d)]if not e then e={achievement={},
task={},gift={},score=0,percent=0,rank=0}end local f=CompStageInfo:new()local g={}g.stage_id=d g.score=e.score g.percent
=e.percent g.rank=e.rank f:initData(g)a.king_contend_score=a.king_contend_score+e.score a:addCompAchivementDto(d,f,e.achievement)
a:addCompTaskDto(d,f,e.task)a:addCompGiftDto(d,f,e.gift)a:addRankDto(d,f)a.root:add(d,f)end end local h=TotalListInfo:new()
local i={}i.stage_id=99 i.percent=0 h:initData(i)a:addRankDto(99,h)a.root:add(99,h)local j=1 end function
addCompAchivementDto(a,b,c,d)local e=a.webDbReader:getRowById(tonumber(b))local f=e.chengjiu local g=function(a)for b,c
in ipairs(d)do if a==tonumber(c)then return true end end return false end local h=Composite:new()for i,j in ipairs(f)do
local k=LeafAchivementDto:new()local l={}l.achive_id=j l.dbData=a.achievementReader:getRowById(j)l.isGet=g(j)k:initData(
l)h:addMember(k)end c:add("achivement",h)end function addCompTaskDto(a,b,c,d)local e=a.webDbReader:getRowById(b)local f=
e.task local g=Composite:new()for h,i in ipairs(f)do local j=LeafTaskDto:new()local k={}k.task_id=i k.dbData=a.taskReader:getRowById(
i)if d[tostring(i)]then k.progress=d[tostring(i)].progress k.num=d[tostring(i)].num else k.progress=0 k.num=0 end j:initData(
k)g:addMember(j)end c:add("task",g)end function addCompGiftDto(a,b,c,d)local e=a.webDbReader:getRowById(tonumber(b))
local f=e.gift local g=Composite:new()for h,i in ipairs(f)do local j=LeafGiftDto:new()local k={}k.gift_id=i k.dbData=a.giftReader:getRowById(
i)if d[tostring(i)]then k.buy_num=d[tostring(i)].buyNum k.gain_num=d[tostring(i)].gainNum k.ids=d[tostring(i)].ids else
k.buy_num=0 k.gain_num=0 end j:initData(k)g:addMember(j)end c:add("gift",g)end function addRankDto(a,b,c)local d=a.webDbReader:getRowById(
tonumber(b))local e=d.rank local f=Composite:new()for g,h in ipairs(e)do local i=LeafRankDto:new()local j={}j.rank_id=h
j.dbData=a.rankRewardReader:getRowById(h)i:initData(j)f:addMember(i)end c:add("rank",f)end function addPosDto(a,b,c)
local d=c.pos_list if not a.posRoot then a.posRoot=Composite:new()end a.posRoot:clearMember()for e,f in pairs(d)do local
g=a.posRoot:getMember(e)local h=false if not g then h=true g=LeafPosDto:new()end local i={}i.pos_id=tonumber(e)i.serverId
=f.serverId i.pid=f.pid i.utid=f.utid i.dressId=f.dressId i.avatorId=f.avatorId i.name=f.uname i.score=f.score i.quality
=f.quality i.titleId=f.titleId i.fightForce=f.fightForce i.vip=f.vip i.plat=f.plat i.guildName=f.guildName i.level=f.level
i.uid=f.uid g:initData(i)if h then a.posRoot:addMember(g)end end local j=a.root:get(b)j.percent=c.percent j.rank=c.own_rank
j.score=c.score end function initGiftSelectId(a,b,c)a.select[b]=a.select[b]or{}local d={}for e,f in ipairs(c.member)do
local g={}for h,i in ipairs(f.dbData.group_type)do if i==1 then g[h]=1 else g[h]=nil end end d[f.gift_id]=g end a.select[
b]=d end function getSelectedById(a,b,c)local d=a.root:get(b)local e=d:get("gift")local f={}for g,h in ipairs(e.member)
do if h.gift_id==c then f=h:getSelectIds()end end return f end function setSelectedById(a,b,c,d)local e=a.root:get(b)
local f=e:get("gift")for g,h in ipairs(f.member)do if h.gift_id==c then h:setSelectIds(d)end end end function getCoin(a)
local b=0 for c,d in ipairs(a.root.children)do b=b+d.score end a.king_contend_score=b return a.king_contend_score end
function addCoin(a,b)local c,d=a.stageUnit:getCurClientStage()local e=a.root:get(c)e:addScore(b)end function onPushTask(
a,b)if not a.root then return end local c=a.root:get(b.stage_id)local d=c:get("task")for e,f in pairs(b.task_data)do for
h,i in ipairs(d.member)do if i.task_id==tonumber(e)then local j=f.num-i:getNum()local k=j*i.dbData.reward_point a:addCoin(
k)i:setProgress(f.progress)i:setNum(f.num)end end end a:refreshStage()sendNotification(g.noteConst.NOTE_KC_TASK_REFRESH_LIST)
end function setSelectStageIndex(a,b)a.select_stage_index=b end function getSelectStageIndex(a)return a.select_stage_index
end function creatRpNode(a)a.rpNode_root=RpNode:new()a.rpNode_root:setRootChangeCallback(function(b)a:onRpNodeRootChange(
b)end)a.rpNode_1=RpNode:new()a.rpNode_1:setLeafCheckCallback(function()return a:checkRpNode1()or a:checkRpFist(g.actKingContendConst.ACHIEVEMENT_ENTERTIME)
end)a.rpNode_root:addChild(a.rpNode_1)a.rpNode_2=RpNode:new()a.rpNode_2:setLeafCheckCallback(function()return a:checkRpNode2()
or a:checkRpFist(g.actKingContendConst.GIFT_ENTERTIME)end)a.rpNode_root:addChild(a.rpNode_2)a.rpNode_3=RpNode:new()a.rpNode_3:setLeafCheckCallback(
function()return a:checkRpFist(g.actKingContendConst.TASK_ENTERTIME)end)a.rpNode_root:addChild(a.rpNode_3)a:refreshStage()
end function onRpNodeRootChange(a,b)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_KINGCONTEND,
isShow=b,isAct=true})end function checkRpNode1(a)if not a:isOpen(true)then return false end local b,c=a.stageUnit:getCurClientStage()
if b==g.actKingContendConst.TURN_OVER or b==g.actKingContendConst.ACT_OVER then return false elseif c==g.actKingContendConst.STATUS_STAT
then return false end local d=a.root:get(b)local e=d:get("achivement")local f=false for h,i in ipairs(e.member)do if i:getRecieveSt(
d.score)==g.actKingContendConst.ACHIVE_GAIN_ST.CAN_RECEIVE then f=true end end return f end function checkRpNode2(a)if
not a:isOpen(true)then return false end local b,c=a.stageUnit:getCurClientStage()if b==g.actKingContendConst.TURN_OVER
or b==g.actKingContendConst.ACT_OVER then return false elseif c==g.actKingContendConst.STATUS_STAT then return false end
local d=a.root:get(b)local e=d:get("gift")local f=false for h,i in ipairs(e.member)do if i.buy_num>0 and i.gain_num<i.buy_num
then f=true end end return f end function checkRpFist(a,b)if not a:isOpen(true)or not a.stageUnit then return false end
local c,d=a.stageUnit:getCurClientStage()if c==g.actKingContendConst.TURN_OVER or c==g.actKingContendConst.ACT_OVER then
return false elseif d==g.actKingContendConst.STATUS_STAT then return false end local e=g.mainData.configData:getConfig(b)
local f=g.timeManager:getServerTime()if e==nil then return true end if not g.timeUtil:checkTimeIsToday(e)then return
true end return false end _B(_M,"getState",1782)function refreshStage(a)if a.rpNode_root then a.rpNode_1:clearState()a.rpNode_2:clearState()
a.rpNode_3:clearState()a.rpNode_root:clearState()a:getState()sendNotification(g.noteConst.NOTE_KC_REFRESH_REDPOINT)end
end end)_R("game/gamedata/ActLanternRiddlesData",function(...)module(...,seeall(
"game.gamedata.base.BaseFestivalActivityData"),_PS)_csMethodConst="CS_ACTIVITY_LANTERN_RIDDLE_GETINFO"_festivalConst=
"ACTIVITY_LANTERNRIDDLES_CONFIG"function checkIsOpen(a)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_LANTERNRIDDLES_CONFIG)
then return false end return g.mainData.userdata.level>=a:getDbData()[1].level end function parseData(a,b)a:push2FixedTimeRefreshData()
if not a:checkIsOpen()then Logger.showWarning("猜灯谜活动未开启！")return end a.info_changed=false local c={}for d,e in pairs(b)
do table.insert(c,{id=tonumber(d),stage=e})end table.sort(c,function(a,b)return a.id<b.id end)a:setInfo(c)end function
setInfo(a,b)a.info=b sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ACTIVITY_LANTERNRIDDLE,
isShow=a:checkActLanternRiddlesRP(),isAct=true,})end function resetStageBySingleSub(a,b,c)local d=a:getInfo()d[b].stage=
c a:setInfo(d)end function checkActLanternRiddlesRP(a)local b=0 for c,d in ipairs(a.info)do if d.stage==g.actLanternRiddlesConst.OBJECT_WRONG
or d.stage==g.actLanternRiddlesConst.OBJECT_NOT_READ then break end b=b+1 end return b<#a.info end end)_R(
"game/gamedata/ActLimitSingleRechargeData",function(...)module(...,seeall("game.gamedata.base.BaseSingleRechargeData"),
_PS)_className="ActLimitSingleRechargeData"_csMethodLiteral="timeLimitRecharge.getInfo"_festivalConst=
"ACTIVITY_TIME_LIMIT_RECHARGE"_initDefaultFirstReward=true _useStringRewardKey=true function parseData(a,b)a.reward=b a:setCurRechargeGoldNum(
g.mainData.userdata.gold_recharge_accum_all)a:regBind()a:push2FixedTimeRefreshData()end function fixedTimeRefreshData(a)
if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_TIME_LIMIT_RECHARGE)then return end a.dbData=a:getDbdata()for b,
c in ipairs(a.dbData)do if c["reset_type"]==1 then a.reward[tostring(c["id"])]={recharge_num=(c["recharge_gold"]==0)and
1 or 0,recieve_num=0,}end end a.isRechargeChange=not a.isRechargeChange end function addGoldChangeData(a,b)if not g.festivalManager:isOpen(
g.festivalConst.ACTIVITY_TIME_LIMIT_RECHARGE)then return end a.dbData=a:getDbdata()for c,d in ipairs(a.dbData)do if d[
"recharge_gold"]==b then a:setRechargeNumById(d["id"],d["times"])a.isRechargeChange=not a.isRechargeChange end end g.actRedPointManager.rpNodes[
g.activityConst.ACTIVITY_59]:clearState()g.actRedPointManager:setActBtnRp(g.activityConst.ACTIVITY_59)end end)_R(
"game/gamedata/ActLoginRewardData",function(...)module(...,_SC"BindableData",_PS)login_num=0 maked={}function toString(a)
return"ActLoginRewardData"end _B(_M,"methodName",13)function parseData(a,b)if type(b)~="table"then return end for c,d in
pairs(b)do a[c]=d end end function checkShowRedPoint(a)if true then return true end local b=g.databaseManager.activityReader:getNodeIdById(
g.activityConst.ACTIVITY_1)if not g.mainData.openSwitchData:isAlreadyOpen(b)then return false end if not g.festivalManager:isOpen(
g.festivalConst.LOGINREWARD)then return false end for c=1,a.login_num do if not a:checkMakedByDay(c)then return true end
end return false end function checkMakedByDay(a,b)if true then return true end for c,d in pairs(a.maked)do if b==d then
return true end end return false end function getOpenSwitchEnums(a)return{g.databaseManager.activityReader:getNodeIdById(
g.activityConst.ACTIVITY_1)}end end)_R("game/gamedata/ActMonsterNianData",function(...)module(...,seeall(
"game.gamedata.base.BaseMultiCopyData"),_PS)ActMonsterNianChapterInfoDto=_RM
"actMonsterNian.ActMonsterNianChapterInfoDto"_chapterDtoClass=ActMonsterNianChapterInfoDto _toStringName=
"ActMonsterNianData"_csMethodConst="CS_ACT_MONSTER_NIAN_GETINFO"_chapterReaderKey="actMonsterNianCopyChapterReader"
_autoUnlockNextChapter=false _openSwitchNode="NODE_127"left_num=0 function parseData(a,b)a._copy_data={}if b then local
c=b["va_copy"]or{}for d,e in pairs(c)do d=tonumber(d)local f=a:_createChapterDto()f:setData(d,e)a._copy_data[d]=f end a.left_num
=b["left_num"]or 0 a:updateRedState()end a:push2FixedTimeRefreshNoDelay()end function fixedTimeRefreshNoDelay(a)local b=
g.mainData.userdata.currentConfig a.left_num=a.left_num+b.monster_nian_day_num if a.left_num>b.monster_nian_num_limit
then a.left_num=b.monster_nian_num_limit end a:updateRedState()end function getRedTag(a)return g.mainData.configData:getConfig(
"actMonsterNian_red_tag")end function setRedTag(a,b)g.mainData.configData:setConfig("actMonsterNian_red_tag",b)a:updateRedState()
end function updateRedState(a)local b=false if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_ACT_MONSTER_NIAN)then
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_127)then local c=true local d=g.databaseManager.actMonsterNianCopyChapterReader:getAllIds()
for e,f in ipairs(d)do if not a._copy_data[f]then c=false break end end if c then for h,i in pairs(a._copy_data)do if
not a:checkChapterIsFinished(h)then c=false break end end end for j,k in pairs(a._copy_data)do if a:checkHasBoxReward(j)
then b=true break end end if not b and not c and a.left_num>0 then b=true end end end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{
key=g.menuConst.MAIN_MENU_MONSTER_NIAN,isShow=b,isAct=true})end end)_R("game/gamedata/ActMonthlyData",function(...)
module(...,seeall("game.gamedata.ActWeeklyData"),_PS)ActMonthlyProxy=_RM("activity.actWeekly.ActMonthlyProxy"):ins()
_pushConst="CS_MONTHLY_PUSH_UPDATE"_csMethodConst="CS_MONTHLY_GET_INFO"_actBtnConst="ACTIVITY_65"_taskNumServerField=
"va_activity_num"_taskNumDefaultTable=true _limitUserdataField="activity_monthly_close"_festivalConst="ACTIVITY_MONTHLY"
_proxyField="ActMonthlyProxy"_resetOnZero=false end)
