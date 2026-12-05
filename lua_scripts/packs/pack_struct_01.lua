local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _RT=_P.rt local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/game_TM/struct_TM/copy/CopyDto",function(...) module(...,seeall("game.struct.copy.CopyDto"),_PS)_M=getfenv(1)combat=nil
function parseDB2Dto(a,b)
if b==nil then
Logger.showTrace("CopyDto parseDB2Dto dtTable is nil")
return
end
super.parseDB2Dto(a,b)
a.fund_exp=b.fund_exp
a.combat=b.combat or 0
end end)
_R("game/game_TM/struct_TM/fashionIcon/FashionIcon",function(...) module(...,seeall("game.struct.fashionIcon.FashionIcon"),_PS)_M=getfenv(1)
function initlayout(a)super.initlayout(a)a:addActivity()end
function addActivity(a)
a.imageAct=ImageView:create()
a.imageAct:setAnchorPoint(CCPoint(1,1))
a.imageAct:setPosition(ccp(80,80))
a:addChild(a.imageAct)
local b=g.resPathConst.PublicSourceIcon.."public_tm_itemIcon.png"
a.imageAct:loadTexture(b)
end
function setData(a,b,c)
local d=g.databaseManager_TM or g.databaseManager
local e=g.mainData_TM or g.mainData
a.record=d.fashionReader:getRowById(b)
a._frame=g.util:getColorBgPathByQuality(a.record["quality"])
a.iconQuality:loadTexture(a._frame)
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a.record["icon"][e.userdata.sex]))
a:setType(c)
if a.imageAct then
a.imageAct:setScale(a._iconSize/80)
a.imageAct:setPosition(ccp(a._iconSize,a._iconSize))
end
end end)
_R("game/game_TM/struct_TM/fashionIcon/HeroDressIcon",function(...) module(...,seeall("game.struct.fashionIcon.HeroDressIcon"),_PS)_M=getfenv(1)
function initlayout(a)
a:addImage()
a:addLabelName()
a:addActivity()
end
_B(_M,"addActivity",5880)
function setData(a,b,c)
a.record=g.databaseManager.heroDressReader:getRowById(b)
a._frame=g.util:getColorBgPathByQuality(a.record["quality"])
a.iconQuality:loadTexture(a._frame)
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a.record["head_pic"]))
a:setType(c)
if a.imageAct then
a.imageAct:setScale(a._iconSize/80)
a.imageAct:setPosition(ccp(a._iconSize,a._iconSize))
end
end end)
_R("game/game_TM/struct_TM/hero/ArmInfo",function(...) module(...,seeall("game.struct.hero.ArmInfo"),_PS)
_M=getfenv(1)
ItemFactory=require("game.game_TM.struct_TM.item.ItemFactory"):ins()
_B(_M,"_isHigherGoldAndHalidomEnabled",6) end)
_R("game/game_TM/struct_TM/hero/FormationBookInfo",function(...) module(...,seeall("game.struct.hero.FormationBookInfo"),_PS)_M=getfenv(1)
_B(_M,"_getAttrBonusMultiplier",10) end)
_R("game/game_TM/struct_TM/hero/HeroAttrInfo",function(...) module(...,seeall("game.struct.hero.HeroAttrInfo"),_PS)_M=getfenv(1)
_B(_M,"_isTMMode",8) end)
_R("game/game_TM/struct_TM/hero/HeroInfo",function(...) module(...,seeall("game.struct.hero.HeroInfo"),_PS)
_M=getfenv(1)
UnionInfo=require("game.game_TM.struct_TM.hero.UnionInfo")
StarInfo=require("game.game_TM.struct_TM.hero.StarInfo")
HeroAttrInfo=require("game.game_TM.struct_TM.hero.HeroAttrInfo")
AttrCalculateUtil=_RT"heroFormation.AttrCalculateUtil"
_B(_M,"_markWashDirty",2,"_syncJointSkillState",2)
function init(a,b)
a.hid=b["hid"]
a:_setHtid(b["htid"])
a.dress_id=b["dress_id"]or 0
a.level=b["level"]
a.exp=b["exp"]
a.evolve_level=b["evolve_level"]
a.va_fail_reward=a:cloneTable(b["va_fail_reward"])
a.upgrade_level=b["upgrade_level"]or 0
a.va_use_wash=b["va_use_wash"]or{}
a.va_last_wash=b["va_last_wash"]or{}
a.va_wash_count=b["va_wash_count"]or{}
a.is_lock=b["is_lock"]or 0
a:setAwakeRankAndLevel(b["awake_rank"]or 0,b["awake_level"]or 0)
a:setGoldRankAndLevel(b["gold_rank"]or 0,b["gold_level"]or 0)
a.gold_status=b["gold_status"]or 0
a:setDarkGoldRankAndLevel(b["dark_gold_rank"]or 0,b["dark_gold_level"]or 0)
a:setPurpleGoldRankAndLevel(b["purple_gold_rank"]or 0,b["purple_gold_level"]or 0)
a:setColorGoldRankAndLevel(b["color_gold_rank"]or 0,b["color_gold_level"]or 0)
a:setColorGoldGifts(b["va_color_gold_gift"]or{})
a:setTrayGoldRankAndLevel(b["nirvana_gold_rank"]or 0,b["nirvana_gold_level"]or 0)
a:setTrayGoldGifts(b["va_nirvana_gold_gift"]or{})
a:setGildGoldRankAndLevel(b["gild_gold_rank"]or 0,b["gild_gold_level"]or 0)
a:setGildGoldGifts(b["va_gild_gold_gift"]or{})
a:setPillRankAndLevel(b["hero_pill_rank"]or 0,b["hero_pill_level"]or 0)
a.addPills=b["va_inlay"]or{}
a._histroyExpInfo={}
a:_initProtagonist()
a:_saveHistroyExpInfo()
a:initStarInfo()
a:setStarLevel(b["hero_star_pos"]or 0,b["hero_star_level"]or 1)
a:initHeroWashInfo()
a:initAttrInfo()
a:initUnionInfo()
a:updateRecommendFc()
end
function getAngrySkill(a)
local b=a.record["angry_atk"]
if a.is_darkGoldMax then
b=a.record["angry_atk"]
elseif a.is_goldMax then
b=a.record["angry_atk"]
elseif a.is_awakeChange and a.record["awake_angry_atk"]then
b=a.record["awake_angry_atk"]
end
local c=a.heroAttrInfo["replace_anger_skill"]or b
local d=1
if(a.isProtagonist)then
c=angrySkill or c
end
return c,d
end
function transferSexChangeHtid(a,b)
if(a.isProtagonist==false)then
Logger.showFatal("transferSexChangeHtid,不是主角")
end
a:_setHtid(b)
g.mainData.userdata:setUtid(b)
a:setColorGoldGifts({})
a.heroAttrInfo:updateColorGoldGiftMap()
a:setTrayGoldGifts({})
a.heroAttrInfo:updateTrayGoldGiftMap()
a:setGildGoldGifts({})
a.heroAttrInfo:updateGildGoldGiftMap()
a.heroAttrInfo:setCalculateFlag()
a:initUnionInfo()
a:unionInfoInitState()
if(a.formationPos)then
g.mainData.heroFormationData:updateUnionMap()
end
end
function isProgressCost(a)
if(a:isHaveStar())then return false end
if(a:isHaveProgress())then return false end
if(a:isHaveStrength())then return false end
if(a.formationPos)then return false end
if(a.partnerPos)then return false end
if(a.buddyPos)then return false end
return true
end
_B(_M,"isHaveWash",6,"isWashAttrOpen",101)
function goldLevelUpQuick(a,b,c)
a:setGoldRankAndLevel(b,c)
a.heroAttrInfo:setCalculateFlag()
if(a.formationPos)then
g.mainData.heroFormationData:calculateAttrGiftAddAll()
g.mainData.heroFormationData:clearHeroGoldAttrAddAll()
end
a.gold_status=0
if a.is_goldMax then
a:goldChangeHtid(a["record"]["gold_id"])
end
end
function darkGoldLevelUpQuick(a,b,c)
a:setDarkGoldRankAndLevel(b,c)
a.heroAttrInfo:setCalculateFlag()
if(a.formationPos)then
g.mainData.heroFormationData:calculateAttrGiftAddAll()
g.mainData.heroFormationData:clearHeroDarkGoldAttrAddAll()
g.mainData.heroFormationData:getMoraleCalculateData():setDirty()
g.mainData.heroFormationData:getMoraleCalculateData():setRedDirty()
end
if a.is_darkGoldMax then
a:darkGoldChangeHtid(a["record"]["darkGold_id"])
end
end
function purpleGoldLevelUpQuick(a,b,c)
a:setPurpleGoldRankAndLevel(b,c)
a.heroAttrInfo:setCalculateFlag()
if(a.formationPos)then
g.mainData.heroFormationData:calculateAttrGiftAddAll()
g.mainData.heroFormationData:clearHeroPurpleGoldAttrAddAll()
g.mainData.heroFormationData:getMoraleCalculateData():setDirty()
g.mainData.heroFormationData:getMoraleCalculateData():setRedDirty()
end
if a.is_purpleGoldMax then
a:purpleGoldChangeHtid(a["record"]["purpleGold_id"])
end
end
function colorGoldLevelUp(a)
local b,c=a:getNextColorGoldRankAndLevel()
a:setColorGoldRankAndLevel(b,c)
a.heroAttrInfo:setCalculateFlag()
if(a.formationPos)then
g.mainData.heroFormationData:calculateAttrGiftAddAll()
g.mainData.heroFormationData:clearHeroColorGoldAttrAddAll()
end
if a.is_colorGoldMax then
a:colorGoldChangeHtid(a["record"]["colorGold_id"])
end
a.heroAttrInfo:_calculateAttr()
end
function colorGoldLevelUpQuick(a,b,c)
a:setColorGoldRankAndLevel(b,c)
a.heroAttrInfo:setCalculateFlag()
if(a.formationPos)then
g.mainData.heroFormationData:calculateAttrGiftAddAll()
g.mainData.heroFormationData:clearHeroColorGoldAttrAddAll()
end
if a.is_colorGoldMax then
a:colorGoldChangeHtid(a["record"]["colorGold_id"])
end
a.heroAttrInfo:_calculateAttr()
end
_B(_M,"isIronGoldMax",6,"isCanUpTrayGold",6,"isCanUpGildGold",6)
function isCanUpPill(a)
if#a.record["pill_cost_id"]==0 then
return false
end
return false
end
_B(_M,"getAuraInfo",37) end)
_R("game/game_TM/struct_TM/hero/StarInfo",function(...) module(...,seeall("game.struct.hero.StarInfo"),_PS)_M=getfenv(1)
_B(_M,"_getHalidomGrowPerAdd",9) end)
_R("game/game_TM/struct_TM/heroOther/HeroFormationInfo",function(...) module(...,seeall("game.struct.heroOther.HeroFormationInfo"),_PS)
_M=getfenv(1)
HeroInfo=require("game.game_TM.struct_TM.heroOther.HeroInfo")
ArmInfo=require("game.game_TM.struct_TM.hero.ArmInfo")
HeroUnionEncourageInfo=_RT"heroUnionOther.HeroUnionEncourageInfo"
_B(_M,"_isTMFormation",8) end)
_R("game/game_TM/struct_TM/heroOther/HeroInfo",function()return function(...) module(...,seeall("game.struct.heroOther.HeroInfo"),_PS)
_M=getfenv(1)
local _HeroBase=_RS"hero.HeroInfo"
local _HeroTM=require("game.game_TM.struct_TM.hero.HeroInfo")
for _k,_v in pairs(_HeroTM)do
if _k~="_M"and _k~="_NAME"and _k~="_PACKAGE"and _k~="super"
and rawget(_M,_k)==rawget(_HeroBase,_k)then
_M[_k]=_v
end
end
_B(_M,"_supportsIronGold",6)
function _getUnionInfoClass(a)return require("game.game_TM.struct_TM.heroOther.UnionInfo")end
function _getFormationProxy(a)
return require("game.game_TM.modules_TM.formation.FormationProxy"):ins()
end end end,true)
_R("game/game_TM/struct_TM/item/ArmItem",function()return function(...) module(...,seeall("game.struct.item.ArmItem"),_PS)_M=getfenv(1)
_B(_M,"_tmSkipGildAndIronGold",8,"isUpGildGold",6)
function isCanUpDarkGold(a)
local b=g.mainData_TM or g.mainData
if not b.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_150)then
return false
end
local c=a["dbItem"]["darkGold_open"]
return c~=nil and c==1
end
_B(_M,"isCanUpTrayGold",6)
local function _quickTierUp(a,b,c,d,e,f,h,i)
a[b](a,c,d)
local j=g.mainData_TM or g.mainData
if a[e]then
a[f]=a.dbItem["id"]
if a.formationPos==nil then
j.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem[h],a)
end
a:resetDataByTid(a.dbItem[h])
a:_init()
end
a:_calculateAttr()
a:_setCalculateFlag()
if i and a.formationPos then
j.heroFormationData:getMoraleCalculateData():setDirty()
j.heroFormationData:getMoraleCalculateData():setRedDirty()
end
end
function goldLevelUpQuick(a,b,c)
_quickTierUp(a,"setGoldRankAndLevel",b,c,"is_goldMax","to_gold_tid","gold_id",false)
end
function darkGoldLevelUpQuick(a,b,c)
_quickTierUp(a,"setDarkGoldRankAndLevel",b,c,"is_darkGoldMax","to_darkGold_tid","darkGold_id",true)
end
function purpleGoldLevelUpQuick(a,b,c)
_quickTierUp(a,"setPurpleGoldRankAndLevel",b,c,"is_purpleGoldMax","to_purpleGold_tid","after_purpleGold",true)
end
function colorGoldLevelUpQuick(a,b,c)
_quickTierUp(a,"setColorGoldRankAndLevel",b,c,"is_colorGoldMax","to_colorGold_tid","after_colorGold",true)
end end end,true)
_R("game/game_TM/struct_TM/item/AwakeItem",function()return function(...) module(...,seeall("game.struct.item.AwakeItem"),_PS)
_M=getfenv(1)
local _TreasureBase=_RS"item.TreasureItem"
local _TreasureTM=require("game.game_TM.struct_TM.item.TreasureItem")
for _k,_v in pairs(_TreasureTM)do
if _k~="_M"and _k~="_NAME"and _k~="_PACKAGE"and _k~="super"
and rawget(_M,_k)==rawget(_TreasureBase,_k)then
_M[_k]=_v
end
end
_B(_M,"_tmSkipGildAndIronGold",8,"_tmIsAwakeTM",8,"getMaxMorale",9,"getMaxPurpleGoldMorale",9,"isCanUpTrayGold",6)
local function _quickAwakeTierUp(a,b,c,d,e,f,h)
a[b](a,c,d)
local i=g.mainData_TM or g.mainData
if a[e]then
a[f]=a.dbItem["id"]
if a.formationPos==nil then
i.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem[h],a)
end
a:resetDataByTid(a.dbItem[h])
a:_init()
end
a:_calculateAttr()
a:_setCalculateFlag()
end
function goldLevelUpQuick(a,b,c)
_quickAwakeTierUp(a,"setGoldRankAndLevel",b,c,"is_goldMax","to_gold_tid","gold_id")
end
function darkGoldLevelUpQuick(a,b,c)
_quickAwakeTierUp(a,"setDarkGoldRankAndLevel",b,c,"is_darkGoldMax","to_darkGold_tid","darkGold_id")
end
function purpleGoldLevelUpQuick(a,b,c)
_quickAwakeTierUp(a,"setPurpleGoldRankAndLevel",b,c,"is_purpleGoldMax","to_purpleGold_tid","after_purpleGold")
end end end,true)
_R("game/game_TM/struct_TM/item/GodItem",function()return function(...) module(...,seeall("game.struct.item.GodItem"),_PS)
_M=getfenv(1)
local _ArmBase=_RS"item.ArmItem"
local _ArmTM=require("game.game_TM.struct_TM.item.ArmItem")
for _k,_v in pairs(_ArmTM)do
if _k~="_M"and _k~="_NAME"and _k~="_PACKAGE"and _k~="super"
and rawget(_M,_k)==rawget(_ArmBase,_k)then
_M[_k]=_v
end
end
_B(_M,"_tmSkipGildAndIronGold",8,"_tmIsGodTM",8,"isCanUpTrayGold",6)
local function _quickGodTierUp(a,b,c,d,e,f,h,i)
a[b](a,c,d)
local j=g.mainData_TM or g.mainData
if a[e]then
a[f]=a.dbItem["id"]
if a.formationPos==nil then
j.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem[h],a)
end
a:changeTid(a.dbItem[h])
_ArmTM._init(a)
end
a:_calculateAttr()
a:_setCalculateFlag()
if i and a.formationPos then
j.heroFormationData:getMoraleCalculateData():setDirty()
j.heroFormationData:getMoraleCalculateData():setRedDirty()
end
end
function darkGoldLevelUpQuick(a,b,c)
_quickGodTierUp(a,"setDarkGoldRankAndLevel",b,c,"is_darkGoldMax","to_darkGold_tid","darkGold_id",true)
end
function purpleGoldLevelUpQuick(a,b,c)
_quickGodTierUp(a,"setPurpleGoldRankAndLevel",b,c,"is_purpleGoldMax","to_purpleGold_tid","after_purpleGold",true)
end
function colorGoldLevelUpQuick(a,b,c)
_quickGodTierUp(a,"setColorGoldRankAndLevel",b,c,"is_colorGoldMax","to_colorGold_tid","after_colorGold",false)
end end end,true)
_R("game/game_TM/struct_TM/item/ItemFactory",function(...) module(...,seeall("game.struct.item.ItemFactory"),_PS)
_M=getfenv(1)
BaseItem=require("game.game_TM.struct_TM.item.BaseItem")
NormalItem=require("game.game_TM.struct_TM.item.NormalItem")
DirectItem=require("game.game_TM.struct_TM.item.DirectItem")
ArmItem=require("game.game_TM.struct_TM.item.ArmItem")
RandGiftItem=require("game.game_TM.struct_TM.item.RandGiftItem")
FragmentItem=require("game.game_TM.struct_TM.item.FragmentItem")
TreasureFragmentItem=require("game.game_TM.struct_TM.item.TreasureFragmentItem")
HeroFragment=require("game.game_TM.struct_TM.item.HeroFragment")
TreasureItem=require("game.game_TM.struct_TM.item.TreasureItem")
AwakeItem=require("game.game_TM.struct_TM.item.AwakeItem")
AwakeFragmentItem=require("game.game_TM.struct_TM.item.AwakeFragmentItem")
PetItem=require("game.game_TM.struct_TM.item.PetItem")
PetFragmentItem=require("game.game_TM.struct_TM.item.PetFragmentItem")
GodItem=require("game.game_TM.struct_TM.item.GodItem")
GodFragmentItem=require("game.game_TM.struct_TM.item.GodFragmentItem")
GreatSealFragmentItem=require("game.game_TM.struct_TM.item.GreatSealFragmentItem")
_ins=nil
_B(_M,"ins",3539)
function _getDatabaseManager(a)return g.databaseManager_TM or g.databaseManager end
function _applyModeReaderMapOverrides(a,b,c)
b[g.itemConsts.ITEM_TYPE_TIME_MACHINE_WARE_HOUSE]=c.wareHouseInfoReader
b[g.itemConsts.ITEM_TYPE_TOP_ANIMAL]=nil
b[g.itemConsts.ITEM_TYPE_TOP_ANIMAL_FRAGMENT]=nil
end
function _applyModeClassMapOverrides(a,b)
b[g.itemConsts.ITEM_TYPE_TIME_MACHINE_WARE_HOUSE]=a.BaseItem
b[g.itemConsts.ITEM_TYPE_TOP_ANIMAL]=nil
b[g.itemConsts.ITEM_TYPE_TOP_ANIMAL_FRAGMENT]=nil
end
function _getModeItemTypeByTid(a,b)
if b>5200000 and b<=5300000 then
return g.itemConsts.ITEM_TYPE_TIME_MACHINE_WARE_HOUSE
end
return nil
end
_B(_M,"_supportsTopAnimalTid",6) end)
_R("game/game_TM/struct_TM/item/PetItem",function()return function(...) module(...,seeall("game.struct.item.PetItem"),_PS)
_M=getfenv(1)
local _BaseArmItem=_RS"item.ArmItem"
local _TmArmItem=require("game.game_TM.struct_TM.item.ArmItem")
for _k,_v in pairs(_TmArmItem)do
if _k~="_M"and _k~="_NAME"and _k~="_PACKAGE"and _k~="super"and rawget(_M,_k)==rawget(_BaseArmItem,_k)then
rawset(_M,_k,_v)
end
end
function initBaseData(a,b)
_TmArmItem.initBaseData(a,b)
if b then
a.break_level=0
else
a.break_level=a.text["break_level"]or 0
end
end
function _init(a)
_TmArmItem._init(a)
a.all_attrMap={}
a:initUnlockSkillMap()
a:initBreakUnlockMap()
end
function _calculateAttr(a)
a:_clearAttrMap(a.attrMap)
for b,c in ipairs(a.dbItem["base_ids"])do
local d=c[1]
local e={d,a:_calculateAttrBase(d,a.reinforce_level,a.progress_level,a.break_level)}
table.insert(a.attrMap,e)
end
a:_calculateSkills()
a:_caculateGoldAttrMap()
a:_caculateDarkGoldAttrMap()
a:_caculatePurpleGoldAttrMap()
a:_caculateColorGoldAttrMap()
a:_caculateTrayGoldAttrMap()
end
function initGiftMap(a)
_TmArmItem.initGiftMap(a)
if(a.route and a.route>0 and a["dbItem"]["purpleGold_gift"..a.route])then
for b,c in ipairs(a["dbItem"]["purpleGold_gift"..a.route])do
local d,e=c[1],c[2]
a.giftMap_purpleGold[d]=e
end
end
end
function _calculateSkills(a)
a:_clearAttrMap(a.gift_attrMap)
a.all_attrMap={}
a.skills={}
for b,c in ipairs(a.dbItem["skills"])do
a.skills[c]=a:_calculateSkillLevel(c,a.progress_level)
end
for d,e in ipairs(a.dbItem["break_skills"])do
a.skills[e]=a:_calculateSkillLevel(e,a.break_level)
end
if a.dbItem["quality"]>=7 then
a:_calculateSkillLevel(a.dbItem["gold_skill"],a.break_level)
end
a:_calculateGoldGiftAttr()
if a.dbItem["quality"]>=8 then
a:_calculateSkillLevel(a.dbItem["darkGold_skill"],a.break_level)
end
if a.dbItem["quality"]>=9 then
a:_calculateSkillLevel(a.dbItem["purpleGold_skill"],a.break_level)
end
if a.dbItem["quality"]>=10 then
a:_calculateSkillLevel(a.dbItem["colorGold_skill"],a.break_level)
end
if a.dbItem["quality"]>=11 then
a:_calculateSkillLevel(a.dbItem["trayGold_skill"],a.break_level)
end
a:_calculateColorGoldGiftAttr()
a:_calculateTrayGoldGiftAttr()
end end end,true)
_R("game/game_TM/struct_TM/item/TreasureItem",function()return function(...) module(...,seeall("game.struct.item.TreasureItem"),_PS)
_M=getfenv(1)
local _BaseArmItem=_RS"item.ArmItem"
local _TmArmItem=require("game.game_TM.struct_TM.item.ArmItem")
for _k,_v in pairs(_TmArmItem)do
if _k~="_M"and _k~="_NAME"and _k~="_PACKAGE"and _k~="super"and rawget(_M,_k)==rawget(_BaseArmItem,_k)then
rawset(_M,_k,_v)
end
end
function goldLevelUpQuick(a,b,c)
a:setGoldRankAndLevel(b,c)
if a.is_goldMax then
a.to_gold_tid=a.dbItem["id"]
if(a.formationPos==nil)then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["gold_id"],a)
end
a:resetDataByTid(a.dbItem["gold_id"])
a:_init()
end
a:_calculateAttr()
a:_setCalculateFlag()
end
function darkGoldLevelUpQuick(a,b,c)
a:setDarkGoldRankAndLevel(b,c)
if a.is_darkGoldMax then
a.to_darkGold_tid=a.dbItem["id"]
if(a.formationPos==nil)then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],a.dbItem["darkGold_id"],a)
end
a:resetDataByTid(a.dbItem["darkGold_id"])
a:_init()
end
a:_calculateAttr()
a:_setCalculateFlag()
if(a.formationPos)then
g.mainData.heroFormationData:getMoraleCalculateData():setDirty()
g.mainData.heroFormationData:getMoraleCalculateData():setRedDirty()
end
end
function _calculateAttr(a)
a:_clearAttrMap(a.attrMap)
a:_clearAttrMap(a.progress_attrMap)
for b,c in ipairs(a.dbItem["base_ids"])do
local d=c[1]
local e={d,a:_calculateAttrBase(d,a.reinforce_level),a:_calculateAttrBase(d,a.reinforce_level+1)}
table.insert(a.attrMap,e)
end
for f,g in ipairs(a.dbItem["progress_add"])do
local h=g[1]
local i=g[2]
local j={h,i*a.progress_level,i*(a.progress_level+1)}
table.insert(a.progress_attrMap,j)
end
a:_calculateGiftAttr()
a:_calculateWashAttr()
a:_calculateStarAttr()
a:_caculateGoldAttrMap()
a:_caculateDarkGoldAttrMap()
a:_caculatePurpleGoldAttrMap()
a:_caculateRuneAttrMap()
a:_caculateColorGoldAttrMap()
a:_caculateTrayGoldAttrMap()
end
function initGiftMap(a)
a.giftMap_strength={}
a.giftMap_advanced={}
a.giftMap_gold={}
a.giftMap_darkGold={}
a.giftMap_purpleGold={}
a.giftMap_colorGold={}
a.giftMap_star={}
a.gift_attrMap={}
if(a["dbItem"]["strength_gift"])then
for b,c in ipairs(a["dbItem"]["strength_gift"])do
local d,e=c[1],c[2]
a.giftMap_strength[d]=e
end
end
if(a["dbItem"]["advanced_gift"])then
for f,g in ipairs(a["dbItem"]["advanced_gift"])do
local h,i=g[1],g[2]
a.giftMap_advanced[h]=i
end
end
if(a["dbItem"]["gold_gift"])then
for j,k in ipairs(a["dbItem"]["gold_gift"])do
local l,m=k[1],k[2]
a.giftMap_gold[l]=m
end
end
if(a["dbItem"]["darkGold_gift"])then
for n,o in ipairs(a["dbItem"]["darkGold_gift"])do
local p,q=o[1],o[2]
a.giftMap_darkGold[p]=q
end
end
if(a.route and a.route>0 and a["dbItem"]["purpleGold_gift"..a.route])then
for r,s in ipairs(a["dbItem"]["purpleGold_gift"..a.route])do
local t,u=s[1],s[2]
a.giftMap_purpleGold[t]=u
end
end
if(a["dbItem"]["star_gift"])then
for v,w in ipairs(a["dbItem"]["star_gift"])do
local x,y=w[1],w[2]
a.giftMap_star[x]=y
end
end
a:updateColorGoldGiftMap()
a:updateTrayGoldGiftMap()
end
_B(_M,"isCanUpTrayGold",6) end end,true)
_R("game/game_TM/struct_TM/itemIcon/BaseItemIcon",function(...) module(...,seeall("game.struct.itemIcon.BaseItemIcon"),_PS)
_M=getfenv(1)
TemplateItem=require("game.game_TM.struct_TM.item.TemplateItem")
_B(_M,"ctor",2332,"addActivity",5880)
function setItemInfo(a,b,c)
super.setItemInfo(a,b,c)
if a.imageAct then
a.imageAct:setScale(a._iconSize/80)
a.imageAct:setPosition(ccp(a._iconSize,a._iconSize))
end
if g.itemFactory:getItemTypeByTid(a.itemInfo.templateId)==g.itemConsts.ITEM_TYPE_TIME_MACHINE_WARE_HOUSE then
if a.imageAct then
a.imageAct:setVisible(false)
end
end
end end)
_R("game/game_TM/struct_TM/itemIcon/PloyItemIcon",function(...) module(...,seeall("game.struct.itemIcon.PloyItemIcon"),_PS)_M=getfenv(1)
_B(_M,"ctor",2332,"addActivity",5880)
function setItemInfo(a,b,c)
super.setItemInfo(a,b,c)
a.imageAct:setPosition(ccp(a._iconSize,a._iconSize))
end end)
_R("game/game_TM/struct_TM/itemIcon/ShopItemIcon",function(...) module(...,seeall("game.struct.itemIcon.ShopItemIcon"),_PS)
_M=getfenv(1)
TemplateItem=require("game.game_TM.struct_TM.item.TemplateItem")
FragmentMap=clone(super.FragmentMap)
FragmentMap[g.itemConsts.ITEM_TYPE_TOP_ANIMAL_FRAGMENT]=nil
_B(_M,"ctor",2332)
function addActivity(a)
a.imageAct=ImageView:create()
a.imageAct:setAnchorPoint(CCPoint(1,1))
a.imageAct:setPosition(ccp(45,45))
a.icon:addChild(a.imageAct)
local b=g.resPathConst.PublicSourceIcon.."public_tm_itemIcon"..".png"
a.imageAct:loadTexture(b)
end
function setTemplateId(a,b,c,d,e,f)
super.setTemplateId(a,b,c,d,e,f)
if a.itemInfo.type==g.priceTypeConst.ITEM and g.itemFactory:getItemTypeByTid(a.itemInfo.id)==g.itemConsts.ITEM_TYPE_TIME_MACHINE_WARE_HOUSE then
if a.imageAct then
a.imageAct:setVisible(false)
end
end
end end)
_R("game/game_TM/struct_TM/link/LinkDto",function(...) module(...,seeall("game.struct.link.LinkDto"),_PS)
_M=getfenv(1)
enShopProxy=_RT("shop.EnShopProxy"):ins()
function _getLinkConfigReader(a)
local b=g.databaseManager_TM or g.databaseManager
return b.timeMachinelinkConfigDBReader
end end)
_R("game/game_TM/struct_TM/worldChampion/WorldChampionPromotionHeroDto",function(...) module(...,seeall("game.struct.worldChampion.WorldChampionPromotionHeroDto"),_PS)
_M=getfenv(1)
WorldChampionConst=require("game.game_TM.consts_TM.WorldChampionConst")
function _getEntryCutoffState(a)return a.WorldChampionConst.CONTEST_TIME_STATE_GET32_1 end end)
_R("game/game_TM/struct_TM/worldChampion/WorldChampionStateDto",function(...) module(...,seeall("game.struct.worldChampion.WorldChampionStateDto"),_PS)
_M=getfenv(1)
WorldChampionConst=require("game.game_TM.consts_TM.WorldChampionConst")
function _initTimeData(a)
a._timeData={}
local b={}
b[WorldChampionConst.CONTEST_STATE_TIME1]={desc=lang("ui_2501")}
b[WorldChampionConst.CONTEST_STATE_TIME2]={desc=lang("ui_2501")}
b[WorldChampionConst.CONTEST_STATE_TIME3]={desc=lang("ui_2501")}
a._timeData[WorldChampionConst.CONTEST_TIME_STATE_NOTOPEN]=b
b={}
b[WorldChampionConst.CONTEST_STATE_TIME1]={desc=lang("translate_2363")}
b[WorldChampionConst.CONTEST_STATE_TIME2]={desc=lang("translate_2364")}
b[WorldChampionConst.CONTEST_STATE_TIME3]={desc=lang("translate_2365")}
a._timeData[WorldChampionConst.CONTEST_TIME_STATE_GET32]=b
b={}
b[WorldChampionConst.CONTEST_STATE_TIME1]={desc=lang("translate_4304")}
b[WorldChampionConst.CONTEST_STATE_TIME2]={desc=lang("translate_4305")}
b[WorldChampionConst.CONTEST_STATE_TIME3]={desc=lang("translate_4306")}
a._timeData[WorldChampionConst.CONTEST_TIME_STATE_GET32_1]=b
b={}
b[WorldChampionConst.CONTEST_STATE_TIME1]={desc=lang("translate_2366")}
b[WorldChampionConst.CONTEST_STATE_TIME2]={desc=lang("translate_2367")}
b[WorldChampionConst.CONTEST_STATE_TIME3]={desc=lang("translate_2368")}
a._timeData[WorldChampionConst.CONTEST_TIME_STATE_GET16]=b
b={}
b[WorldChampionConst.CONTEST_STATE_TIME1]={desc=lang("translate_2369")}
b[WorldChampionConst.CONTEST_STATE_TIME2]={desc=lang("translate_2370")}
b[WorldChampionConst.CONTEST_STATE_TIME3]={desc=lang("translate_2371")}
a._timeData[WorldChampionConst.CONTEST_TIME_STATE_GET8]=b
b={}
b[WorldChampionConst.CONTEST_STATE_TIME1]={desc=lang("translate_2372")}
b[WorldChampionConst.CONTEST_STATE_TIME2]={desc=lang("translate_2373")}
b[WorldChampionConst.CONTEST_STATE_TIME3]={desc=lang("translate_2374")}
a._timeData[WorldChampionConst.CONTEST_TIME_STATE_GET4]=b
b={}
b[WorldChampionConst.CONTEST_STATE_TIME1]={desc=lang("translate_2375")}
b[WorldChampionConst.CONTEST_STATE_TIME2]={desc=lang("translate_2376")}
b[WorldChampionConst.CONTEST_STATE_TIME3]={desc=lang("translate_2377")}
a._timeData[WorldChampionConst.CONTEST_TIME_STATE_GET2]=b
b={}
b[WorldChampionConst.CONTEST_STATE_TIME1]={desc=lang("translate_2377")}
b[WorldChampionConst.CONTEST_STATE_TIME2]={desc=lang("translate_2378")}
b[WorldChampionConst.CONTEST_STATE_TIME3]={desc=lang("translate_4307")}
a._timeData[WorldChampionConst.CONTEST_TIME_STATE_GET1]=b
b={}
local c=(g.mainData_TM and g.mainData_TM.worldChampionData)or(g.mainData and g.mainData.worldChampionData)
if c and type(c.getShowStage)=="function"and c:getShowStage()then
b[WorldChampionConst.CONTEST_STATE_TIME1]={desc=lang("translate_4324")}
b[WorldChampionConst.CONTEST_STATE_TIME2]={desc=lang("translate_4324")}
b[WorldChampionConst.CONTEST_STATE_TIME3]={desc=lang("translate_4324")}
else
b[WorldChampionConst.CONTEST_STATE_TIME1]={desc=lang("translate_4307")}
b[WorldChampionConst.CONTEST_STATE_TIME2]={desc=lang("translate_4307")}
b[WorldChampionConst.CONTEST_STATE_TIME3]={desc=lang("translate_4307")}
end
a._timeData[WorldChampionConst.CONTEST_TIME_STATE_END]=b
end
function _initTime(a)
if a._getMap then
local b=a._getMap[a.state]
if b then b()end
return
end
a._getMap={
[WorldChampionConst.CONTEST_TIME_STATE_NOTOPEN]=function()a:_setGetNotOpen()end,
[WorldChampionConst.CONTEST_TIME_STATE_GET32]=function()a:_setGet32()end,
[WorldChampionConst.CONTEST_TIME_STATE_GET32_1]=function()a:_setGet32_1()end,
[WorldChampionConst.CONTEST_TIME_STATE_GET16]=function()a:_setGet16()end,
[WorldChampionConst.CONTEST_TIME_STATE_GET8]=function()a:_setGet8()end,
[WorldChampionConst.CONTEST_TIME_STATE_GET4]=function()a:_setGet4()end,
[WorldChampionConst.CONTEST_TIME_STATE_GET2]=function()a:_setGet2()end,
[WorldChampionConst.CONTEST_TIME_STATE_GET1]=function()a:_setGet1()end,
[WorldChampionConst.CONTEST_TIME_STATE_END]=function()a:_setGetEnd()end,
}
local c=a._getMap[a.state]
if c then c()end
end
function _setGet32(a)
a.startTime=a._begainTime
a.delayStartTime=a.startTime
a.finishTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("preliminaries_last_time")
a.delayFinishTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time")
a.linkNextState=WorldChampionConst.CONTEST_TIME_STATE_GET32_1
end
function _setGet32_1(a)
a.startTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time")
a.delayStartTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time1")
a.finishTime=a.delayStartTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_time")*5
a.delayFinishTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time2")
a.linkNextState=WorldChampionConst.CONTEST_TIME_STATE_GET16
end
function _setGet16(a)
a.startTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time2")
a.delayStartTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time2")
a.finishTime=a.delayStartTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_time")*5
a.delayFinishTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time3")
a.linkNextState=WorldChampionConst.CONTEST_TIME_STATE_GET8
end
function _setGet8(a)
a.startTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time3")
a.delayStartTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time3")
a.finishTime=a.delayStartTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_time")*5
a.delayFinishTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time4")
a.linkNextState=WorldChampionConst.CONTEST_TIME_STATE_GET4
end
function _setGet4(a)
a.startTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time4")
a.delayStartTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time4")
a.finishTime=a.delayStartTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_time")*5
a.delayFinishTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time5")
a.linkNextState=WorldChampionConst.CONTEST_TIME_STATE_GET2
end
function _setGet2(a)
a.startTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time5")
a.delayStartTime=a.startTime
a.finishTime=a.delayStartTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_time")*5
a.delayFinishTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time6")
a.linkNextState=WorldChampionConst.CONTEST_TIME_STATE_GET1
end
function _setGet1(a)
a.startTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time6")
a.delayStartTime=a.startTime+g.databaseManager.worldChampionConfigReader:getDbByKey("cheer_last_time")
a.finishTime=a.delayStartTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_time")*5
a.delayFinishTime=a._begainTime+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_start_time")+g.databaseManager.worldChampionConfigReader:getDbByKey("promotion_last_time")
a.linkNextState=WorldChampionConst.CONTEST_TIME_STATE_END
end
function getGameStartTimeAndNextTime(a)
local b=g.mainData.timeMachineData:getTmStartTime()
local c=g.mainData.timeMachineData:getTmEndTime()
local d=g.databaseManager.worldChampionConfigReader:getDbByKey("first_startTime")
local e=d[2]
e=string.format("%06d",e)
local f=tonumber(string.sub(e,1,2))
local h=tonumber(string.sub(e,3,4))
local i=tonumber(string.sub(e,5,6))
local j=d[1]*60*60*24
local k=b+j
local l=g.timeUtil:getDateByTime(k)
local m=g.timeUtil:getTimeByDate({year=l.year,month=l.month,day=l.day,hour=f,min=h,sec=i})
return m,c
end end)
_R("game/sprite/BaseClass",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"updataZOrder",3228)
function sleepTime(a,b)
a:pauseSchedulerAndAction()
fightPerformWithDelay(function()
if(tolua.isnull(a))then
return
end
a.startTime=CCDirector:getCurrentTime()
a:resumeSchedulerAndAction()
end,b)
end
function doParabolaAction(a,b,c,d,e,f)
if(a:getActionByTag(10))then
a:stopActionByTag(10)
end
local g=b.x;
local h=b.y;
local i=c.x;
local j=c.y;
local k=((i-g)^2+(j-h)^2)^0.5/d
local l=ccBezierConfig()
f=f or 0
local m=math.abs(i-g)*f
l.controlPoint_1=ccp(g+(i-g)*0.25,(j+h)*0.5+m);
l.controlPoint_2=ccp(g+(i-g)*0.75,(j+h)*0.5+m);
l.endPosition=ccp(c.x,c.y);
local n=CCBezierTo:create(k,l);
local o=nil
local p=CCRotateTo:create(k,math.atan2(j-l.controlPoint_2 .y,i-l.controlPoint_2 .x)/math.pi*180*-1);
o=CCEaseInOut:create(CCSpawn:createWithTwoActions(n,p),0.9);
local q=CCArray:create()
q:addObject(o)
if(e)then
q:addObject(CCCallFunc:create(e))
end
o=CCSequence:create(q)
o:setTag(10)
a:runAction(o)
end
function doFlexibleAction(a,b,c,d,e,f,g)
a:setAnchorPoint(0,0.5)
local h=b.x;
local i=b.y;
local j=c.x;
local k=c.y;
local l=a:getContentSize().width
a:setRotation(math.atan2(k-i,j-h)/math.pi*180*-1)
local m=getDistance(b,c)
local n=e>1 and math.floor(m/l)-1 or 0
local o=nil
if(n>0)then
o=CCBatchNode:create()
end
for p=0,n-1 do
local q=a.motionArmature and a:createArmatureByName(a.data.motion_id)or CCSprite:create(a.data.path..".png")
if(a.motionArmature)then
q:getAnimation():playWithIndex(0)
end
o:addChild(q,0,0)
q:ignoreAnchorPointForPosition(false)
q:setAnchorPoint(ccp(0,0))
q:setPositionX(p*l)
end
local r=l*(n+1)
a:setContentSize(r,a:getContentSize().height)
if(o)then
o:ignoreAnchorPointForPosition(false)
o:setAnchorPoint(ccp(0,0))
o:setContentSize(r-l,a:getContentSize().height)
o:setPositionX(l)
a:addChild(o)
a.bachNode=o
end
a:setScaleX(0)
local s=CCArray:create()
if(f==0)then
s:addObject(CCScaleTo:create(0,m/r,1))
s:addObject(CCDelayTime:create(d))
else
s:addObject(CCScaleTo:create(d,m/r,1))
end
s:addObject(CCScaleTo:create(d,m/r,1))
if(g)then
s:addObject(CCCallFunc:create(g))
end
a:runAction(CCSequence:create(s))
end
function fadeOutAndRemove(a,b,c)
if(b==0)then
if(c)then
a:setVisible(false)
else
a:removeFromParentAndCleanup(true)
end
return
end
local d=CCArray:create()
d:addObject(CCFadeOut:create(b))
d:addObject(CCCallFuncN:create(function()
if(c)then
a:setVisible(false)
else
a:removeFromParentAndCleanup(true)
end
end))
a:runAction(CCSequence:create(d))
end
function moveToPostion(a,b,c,d,e,f,g,h)
if(a:getActionByTag(10))then
a:stopActionByTag(10)
end
local i=b.x-a:getPositionX()
local j=b.y-a:getPositionY()
local k=(i^2+j^2)^0.5
if(f)then
c=k/f
else
f=k/c
end
local l=CCArray:create()
if(i+j~=0)then
local m=CCMoveTo:create(f,ccp(b.x,b.y))
if(h)then
if(h[1]==1)then
m=CCEaseIn:create(m,h[2]or 2.5)
elseif(h[1]==2)then
CCEaseOut:create(m,h[2]or 2.5)
end
elseif(g)then
m=CCEaseInOut:create(m,2.5)
end
l:addObject(m)
end
if(d)then
l:addObject(CCCallFunc:create(d))
end
local n=CCSequence:create(l)
n:setTag(10)
a:runAction(n)
if(not e)then
if(i>0)then
a:setScaleX(a:getScaleY()*1)
elseif(i<0)then
a:setScaleX(a:getScaleY()*-1)
end
end
end
function DelayTime(a,b,c)g.util:performWithDelay(a,b,c)end end)
_R("game/sprite/DiscoverEffectSprite",function(...) module(...,seeall"game.sprite.EffectSprite",_PS)config=g.databaseManager.battleConfigReader:getInfoById(1)_effect_path=nil _talk_panel=nil isRoleModel=true _effect_cache=nil _process_cache=nil
function dispose(a)if a._talk_panel then a._talk_panel:removeFromParentAndCleanup(true)end a._talk_panel=nil a._effect_path=nil a:removeRes()a:removeEffectCache()super.dispose(a)end
_B(_M,"loadRes",4925,"removeRes",4926,"removeEffectCache",5734)
function ctor(a,b)super.ctor(a,b)a.uid=b.uid a:init()a:loadSpriteFrames()a._effect_cache={}a._process_cache={}end
function getEffectPath(a)a._effect_path={}local b=g.mainData.userdata.utid local c=g.mainData.userdata.dress_id local d=g.databaseManager.currentConfigReader:getHeroTypeByUtid(b)local e={}if 1==d then table.insert(e,"EFFECT_male")table.insert(e,"PROCESS_male")elseif 2==d then table.insert(e,"EFFECT_female")table.insert(e,"PROCESS_female")end local f=g.databaseManager.effectReader local h=g.databaseManager.fashionReader:getRowById(tonumber(c))for i,j in pairs(e)do local k=h[j]for l,m in pairs(k)do for n,o in pairs(m)do if o and o>0 then local p=f:getRowById(o)local q=p.effect table.insert(a._effect_path,q)end end end end end
function loadSpriteFrames(a)local function b(a)local b=table.concat{"gameImage/fightImage/",a}if CCTextureCache:sharedTextureCache():textureForKey(table.concat{b,".pvr.ccz"})then return end CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(table.concat{b,".plist"})end b"fightChar"end
function init(a)a:normal()end
_B(_M,"normal",816)
function playHurt(a)a:playArmature(g.fightConst.HURT_)end
function playDeath(a)a:playArmature(g.fightConst.DEATH_)end
function playMove(a)a:playArmature"MOVE"end
function playMoveAttack(a)a:playArmature"ATTACK"end
function playAttack(a)a:playArmature(g.fightConst.SKILL_ATTACK_)end
function playSkillAttack(a)a:playArmature(g.fightConst.SKILL_ANGRY_)end
function playEffectByName(a,b)if b then a:playArmature(b)end end
function getBodyPositionByType(a,b,c)local d if b==0 then d=a:getconvertPosition("mode_body",c)elseif b==1 then d=a:getconvertPosition("mode_head",c)else d=a.motionArmature:convertToWorldSpace(ccp(0,0))if c then d=a:getParent():convertToNodeSpace(d)else d=a:convertToNodeSpace(d)end end return d end
function addEffect(a,b)local c=b.effect local d={}d.type=g.modelConst.MT_EFFECT d.motion_id=c local e if a._effect_cache[c]then e=a._effect_cache[c]e:setVisible(true)e:setScale(1)else e=g.actionDisplayManager:creatActionSprite(d)a._effect_cache[c]=e a:addChild(e)end e:setCallBack(function()e:setVisible(false)e:setScale(1)end)if b.id then e:setEffectInfo(b.id)end local f=b.hanging_point local h=b.is_not_flip local i=b.rand_offset local j f=f or 2 local k=b.layer or 0 e:setZOrder(k+a:getZOrder())if h then e:setScaleX(e:getScaleX()*-1)end j=a:getBodyPositionByType(f)if i then if i~=0 then j.x=j.x+getDZJRandom(-i,i)j.y=j.y+getDZJRandom(-i,i)end end e:setPosition(j)e:playArmatureWithIndex(0)return e end
function addGlobalEffect(a,b)local c=b local d=c.position local e=c.effectData local f={}f.type=g.modelConst.MT_EFFECT f.motion_id=e.effect local h if a._process_cache[f.motion_id]then h=a._process_cache[f.motion_id]h:setScale(1)h:setVisible(true)else h=g.actionDisplayManager:creatActionSprite(f)a._process_cache[f.motion_id]=h a:getParent():addNode(h)end h:setCallBack(function()h:setVisible(false)end)h:setEffectInfo(e.id)h:updataZOrder()h:setZOrder(2)h:setPosition(d.x,d.y)h:playArmatureWithIndex(0)end
function bindingFrameEvent(a)if not a._effect_path then a:getEffectPath()a:loadRes()end a.motionArmature:getAnimation():setFrameEventCallFunc(function(b,c,d,e)if string.find(c,"EFFECT")then a:frameEventCallBack(c,1)elseif string.find(c,"PROCESS")then a:frameEventCallBack(c,2)end end)end
function frameEventCallBack(a,b,c)if not b or not c then return end local d=g.mainData.userdata.utid local e=g.mainData.userdata.dress_id local f local h local i=g.databaseManager.currentConfigReader:getHeroTypeByUtid(d)if 1==c then h=tonumber(string.sub(b,string.len"EFFECT"+1,string.len(b)))if 1==i then f="EFFECT_male"elseif 2==i then f="EFFECT_female"end elseif 2==c then h=tonumber(string.sub(b,string.len"PROCESS"+1,string.len(b)))if 1==i then f="PROCESS_male"elseif 2==i then f="PROCESS_female"end end local j=g.databaseManager.effectReader local k=g.databaseManager.fashionReader:getRowById(tonumber(e))local l=k[f]local m=l[h]or{}for n,o in pairs(m)do if o and o>0 then local p=j:getRowById(o)if 1==c then a:addEffect(p)else local q={}q.position=ccp(600,250)q.effectData=p a:addGlobalEffect(q)end end end end
_B(_M,"playSoundEffect",2172)
function showDeleteBleedAndPowerAction(a,b,c)if b==0 then return end local d if c then d=g.baseNumberImage:new(g.numberImageConst.FIGHT_BAOJI)else d=g.baseNumberImage:new(g.numberImageConst.FIGHT_PUGONG)end local e=1.3 d:setText("-"..b)d:setScale(e)d:setAnchorPoint(ccp(.5,.5))if c then d:setAnchorPoint(ccp(0,.5))local f="burst"local h=CCSprite:createWithSpriteFrameName(f..".png")h:setAnchorPoint(ccp(1,.5))h:setPositionY(d:getContentSize().height*.5)d:addNode(h)end local i=a:getconvertPosition("mode_head",true)d:setPosition(ccp(i.x,i.y+105))a:getParent():addChild(d)local j=CCArray:create()d:setZOrder(g.fightConst.MAXZORDER*2+3)local k=config.base_up_run/config.base_up_rate local l=c and config.show_delay/1000 or 0 local m=CCArray:create()m:addObject(CCMoveBy:create(k/2,ccp(0,config.base_up_run/2)))m:addObject(CCDelayTime:create(l))m:addObject(CCMoveBy:create(k/2,ccp(0,config.base_up_run/2)))local n=CCSpawn:createWithTwoActions(CCSequence:create(m),CCSequence:createWithTwoActions(CCDelayTime:create(k/2+l),CCFadeOut:create(k/2)))j:addObject(n)j:addObject(CCCallFunc:create(function()if _G.__deferRemoveNodeSafe then _G.__deferRemoveNodeSafe(d)end end))local o=CCSpeed:create(CCSequence:create(j),6)d:runAction(o)end
_B(_M,"showDeclareCharacter",598,"playDialogForever",192,"playDialogOnce",192)
function stopDialogActions(a)if not a._talk_panel then return end a._talk_panel:stopAllActions()a._talk_panel:setScale(1)end
function setDialogVisible(a,b)if a._talk_panel then a:stopDialogActions()a._talk_panel:setVisible(b)end end end)
_R("game/sprite/EffectSprite",function()return function(...)
module(...,seeall("game.sprite.BaseClass"),package.seeall)local DZJShader=require("game.battle.fight.shaders")
BaseHeroIcon=require("game.struct.heroIcon.BaseHeroIcon")PetItemIcon=require("game.struct.itemIcon.PetItemIcon")
BingFuItemIcon=require("game.struct.itemIcon.BingFuItemIcon")data=nil id=0 type=0 motionArmature=nil
MovementEventType={START=0,COMPLETE=1,LOOP_COMPLETE=2}local shaderMap={"DZJ_StoneShader_frag","DZJ_IceShader_frag","DZJ_VanishShader_frag","DZJ_Invisible_frag","DZJ_BanishShader_frag","DZJ_PoisonShader_frag","DZJ_ChangeColorShader_frag"}
function createInstance()if(IS_SERVER)then return{}end return CCLayer:create()end
function ctor(self,data)self.data=data self:ignoreAnchorPointForPosition(false)if(data.motion_id)then
self.motion_id=data.motion_id self:createMotionArmature()self:bindingFrameEvent()else self:createNomalSprite()
end end function createNomalSprite(self)if(self.data.path)then self.sprite=CCSprite:create(self.data.path..".png")
self:setContentSize(self.sprite:getContentSize())self.sprite:setPosition(ccp(self:getContentSize().width/2,self:getContentSize().height/2))
self:addChild(self.sprite)local size=self.sprite:getContentSize()self:setContentSize(size)elseif(self.data.text)then
local label=CCLabelTTF:create(self.data.text,"",25)label:setColor(ccc3(255,0,0));self:setContentSize(label:getContentSize())
label:ignoreAnchorPointForPosition(false)label:setAnchorPoint(ccp(0.5,0.5))label:setPosition(ccp(self:getContentSize().width/2,self:getContentSize().height/2))
local size=label:getContentSize()self:setContentSize(size)self:addChild(label)end end
function createMotionArmature(self)local armatureName=self.motion_id self.motionArmature=self:createArmatureByName(armatureName)
if(self.isRoleModel)then self.scale=640/720 if(self.data.is_scale)then self.scale=640/720/1.38 end self.motionArmature:setScale(self.scale)
end local size=self.motionArmature:getContentSize()size.height=size.height*self.motionArmature:getScale()
size.width=size.width*self.motionArmature:getScale()self:setContentSize(size)self.anchorPoint=self.motionArmature:getAnchorPoint()
self:ignoreAnchorPointForPosition(false)self:setAnchorPoint(self.anchorPoint)self.motionArmaturePosition=ccp(size.width*self.anchorPoint.x,size.height*self.anchorPoint.y)
self.motionArmature:setPosition(self.motionArmaturePosition)self.motionArmature:setZOrder(1)self:addChild(self.motionArmature)
if(self.isRoleModel)then if(self.data.scale_factor)then self:setScale(self.data.scale_factor)end if self.data.boss_effect and self.data.boss_effect==1 then
local boos_effect=self:createArmatureByName("yuanquanTX")boos_effect:getAnimation():play("yuanquanTX")
self:addChild(boos_effect)local pos=self:getBodyPositionByType(-1)boos_effect:setPosition(pos)boos_effect:setZOrder(-1)
end end end function adjustArmaturePosition(self,type)if(type==1)then self.isPetDefend=true self.motionArmature:setPosition(ccp(self.motionArmaturePosition.x-90,self.motionArmaturePosition.y))
else self.isPetDefend=false self.motionArmature:setPosition(self.motionArmaturePosition)end end
function setFrameEventCallFunc(self,func)self.frameEventCallFunc=func end
function bindingFrameEvent(self)self.motionArmature:getAnimation():setFrameEventCallFunc(function(bone,frameEventName,orginFrameIndex,currentFrameIndex)
if(frameEventName=="showSkillName")then end if self.frameEventCallFunc then self.frameEventCallFunc(frameEventName)
end end)end function getNomalScaleX(self)local scale=self:getScaleX()local node=self for i=1,10 do local temp=node:getParent()
if(temp)then scale=scale*temp:getScaleX()node=temp else break end end return scale>0 and 1 or-1 end
function addPetSkillName(self,data)local pos=self:getconvertPosition("mode_head");pos.y=pos.y local skillNameLabel=Label:create()
skillNameLabel:setFontSize(26)skillNameLabel:setColor(ccc3(255,255,255))skillNameLabel:setPosition(ccp(135,30))
skillNameLabel:setAnchorPoint(ccp(0.5,0.5))self:addChild(skillNameLabel)skillNameLabel:setPosition(pos)
skillNameLabel:setText(data.pet_name)skillNameLabel:setOpacity(0)skillNameLabel:runAction(CCFadeIn:create(0.15/(data.timeScale or 1)))
skillNameLabel:setScale(1/self:getScaleY())skillNameLabel:setZOrder(99)skillNameLabel:setColor(ccc3(g.qualityColourConst.getColourByQualityId(data.pet_quality)))
g.util.addLabelStroke(skillNameLabel,ccc3(0,0,0))g.util:performWithDelay(self,function()skillNameLabel:setScaleX(self:getNomalScaleX()*skillNameLabel:getScaleX())
end,0.01)g.util:performWithDelay(self,function()skillNameLabel:runAction(CCFadeOut:create(0.2/(data.timeScale or 1)))
skillNameLabel:runAction(CCMoveBy:create(0.2/(data.timeScale or 1),ccp(-200,0)))end,1/(data.timeScale or 1))
end function addChildSkillName(self,data)self.childSkillName=self.childSkillName or g.util:createScale9Sprite("roundbg.png",42,16,2,1,2.6,60/35)
local pos=self:getconvertPosition("mode_head");pos.y=pos.y if self.childSkillName.roleIcon then self.childSkillName.roleIcon:removeFromParentAndCleanup(true)
self.childSkillName.roleIcon=nil end if(not self.childSkillName.roleIcon)then local roleIcon=self:getRoleIcon(data.htid,2,data.isPet,data)
self.childSkillName:addChild(roleIcon)self.childSkillName.roleIcon=roleIcon end self.childSkillName:setPosition(pos)
if(not self.childSkillName:getParent())then self:addChild(self.childSkillName)self.childSkillName:setZOrder(99)
self.childSkillName.nameLabel=Label:create()self.childSkillName.nameLabel:setFontSize(26)self.childSkillName.nameLabel:setColor(ccc3(255,255,255))
self.childSkillName.nameLabel:setPosition(ccp(135,30))self.childSkillName.nameLabel:setAnchorPoint(ccp(0,0.5))
self.childSkillName:addChild(self.childSkillName.nameLabel)if(data.type==1)then local labelTemp=Label:create()
if data.isBingFuSkill then labelTemp:setText(lang("translate_2102"))else labelTemp:setText(lang("dzj_str_4"))
end labelTemp:setFontSize(26)labelTemp:setColor(ccc3(255,218,34))labelTemp:setPosition(ccp(70,30))
labelTemp:setAnchorPoint(ccp(0,0.5))self.childSkillName:addChild(labelTemp)self.childSkillName.labelTemp=labelTemp
else self.childSkillName:setScale(1/self:getScaleY())self.childSkillName.nameLabel:setPosition(ccp(80,30))
end local effectReader=g.databaseManager.effectReader local effectInfo=effectReader:getRowById(346)local zorder=effectInfo.layer or 0
local effectdata={}effectdata.type=g.modelConst.MT_EFFECT effectdata.motion_id=effectInfo.effect local effectSprite=g.actionDisplayManager:creatActionSprite(effectdata)
effectSprite:playArmatureWithIndex(0)effectSprite:setEffectInfo(346)self:addChild(effectSprite)self.childSkillName.effectSprite=effectSprite
effectSprite:setPosition(pos)effectSprite:setAnchorPoint(0,0.5)if(data.isEnemy)then self.childSkillName:setScaleX(-1*self.childSkillName:getScaleX())
else self.childSkillName:setScaleX(1*self.childSkillName:getScaleX())end else if self.childSkillName.labelTemp then
if data.isBingFuSkill then self.childSkillName.labelTemp:setText(lang("translate_2102"))else self.childSkillName.labelTemp:setText(lang("dzj_str_4"))
end end end self.childSkillName.nameLabel:setText(data.skillName)local size=self.childSkillName.nameLabel:getContentSize()
self.childSkillName:setContentSize(CCSizeMake(size.width+160,60))self.childSkillName.effectSprite:play()
self.childSkillName.effectSprite:setTimeScale((data.timeScale or 1))self.childSkillName:stopAllActions()
self.childSkillName:setVisible(true)self.childSkillName:setOpacity(0)self.childSkillName:runAction(CCFadeIn:create(0.15/(data.timeScale or 1)))
g.util:performWithDelay(self.childSkillName,function()self.childSkillName:runAction(CCFadeOut:create(0.2/(data.timeScale or 1)))
self.childSkillName:runAction(CCMoveBy:create(0.2/(data.timeScale or 1),ccp(-200,0)))end,1.4/(data.timeScale or 1))
end function getRoleIcon(self,htid,sizeType,isPet,data)if(isPet)then local itemIcon=PetItemIcon:new()
itemIcon:setTemplateId(htid,60)return itemIcon end if data["isBingFuSkill"]then local bingfuIcon=BingFuItemIcon:new()
bingfuIcon:setTempId(data.bingfu_tid,60)return bingfuIcon end local heroIcon=nil local isHero=g.heroConst.isHero(htid)
if(isHero)then heroIcon=BaseHeroIcon:new()heroIcon:setRecord(self.record)heroIcon:setType(60)else
heroIcon=g.priceIconFactory:createIconById(g.priceTypeConst.MONSTER,htid,nil,sizeType)end return heroIcon
end function setEffectInfo(self,id)local effectInfo=g.databaseManager.effectReader:getRowById(id)self.effectInfo=self.effectInfo or effectInfo
local Zorder=effectInfo.layer or 0 local position=effectInfo.hanging_point local posOffset=effectInfo.rand_offset
local xyPosition=effectInfo.offset or{}local isNoFlip=effectInfo.is_not_flip local zoomInfo=effectInfo.zoom or{}
local rotate=effectInfo.rotate local skew=effectInfo.skew or{}local shader_type=effectInfo.shader_type if(#effectInfo.sound>0)then
self.soundHandle=AudioEngine.playEffectByID(effectInfo.sound[1])for i=1,#effectInfo.sound do self.soundHandle=AudioEngine.playEffectByID(effectInfo.sound[i])
end end for _,info in ipairs(effectInfo.bone_change)do self:changeDisplayWithIndex(info[1],string.format("gameImage/%s",info[2]),false,info[3])
end self:setZOrder(Zorder)if(zoomInfo[1])then self:setScaleX(self:getScaleX()*zoomInfo[1])end if(zoomInfo[2])then
self:setScaleY(self:getScaleY()*zoomInfo[2])end if(rotate)then self:setRotation(rotate)end if(skew[1])then
self:setSkewX(skew[1])self:setSkewY(skew[2])end self:setEffectShader(shader_type)if(effectInfo.shader_color and#effectInfo.shader_color>0)then
local color=effectInfo.shader_color self:setColor(ccc3(color[1],color[2],color[3]))end if(effectInfo.isClip)then
self:setClippEnable()end if(effectInfo.pet_name and effectInfo.pet_id)then local dataInfo={}dataInfo.isEnemy=self.isEnemy
dataInfo.type=2 dataInfo.pet_name=effectInfo.pet_name dataInfo.htid=effectInfo.pet_id dataInfo.pet_quality=effectInfo.pet_quality
dataInfo.isPet=true self:addPetSkillName(dataInfo)end end
function setClippEnable(self)if(not self.motionArmature)then return end local size=self:getContentSize()
local clipNode=CCScrollView:create();self.motionArmature:retain()self.motionArmature:removeFromParentAndCleanup(true)
clipNode:addChild(self.motionArmature)self.motionArmature:release()clipNode:ignoreAnchorPointForPosition(false)
clipNode:setAnchorPoint(ccp(0,0))clipNode:setPosition(ccp(0,0))clipNode:setContentSize(size)clipNode:setViewSize(size)
clipNode:setContentOffset(ccp(0,0))clipNode:setDirection(kCCScrollViewDirectionHorizontal);clipNode:setBounceable(false)
clipNode:setTouchEnabled(false)self:addChild(clipNode)end
function getconvertPosition(self,bodyName,isWordSpace)local bone=self.motionArmature:getBone(bodyName)if(not bone)then
Logger.showFatal(string.format("人物唯%s没有这个骨骼点%s",self.motion_id,bodyName));end local pos=ccp(bone:getPosition())
pos=self.motionArmature:convertToWorldSpace(pos);if(isWordSpace)then pos=self:getParent():convertToNodeSpace(pos)
else pos=self:convertToNodeSpace(pos)end return pos;end
function createArmatureByName(self,aName)return CCArmature:create(aName)end
function pauseSchedulerAndAction(self)self:pauseSchedulerAndActions()self:freezeActions()end
function resumeSchedulerAndAction(self)self:resumeSchedulerAndActions()self:unFreezeActions()end
function freezeActions(self)if(self.motionArmature)then self.motionArmature:pauseSchedulerAndActions()end
end function unFreezeActions(self)if(self.motionArmature)then self.motionArmature:resumeSchedulerAndActions()
end end function dispose(self)g.assetManager:removeHeroRes(self.motion_id)end
function playArmature(self,name)self.currentMoveName=name local temp=self.pause and self.motionArmature:resumeSchedulerAndActions()
self.pause=false self.motionArmature:getAnimation():play(name)if(self.soulArmature)then self.soulArmature:getAnimation():play(name)
end end function playArmatureWithIndex(self,index)local temp=self.pause and self.motionArmature:resumeSchedulerAndActions()
self.pause=false self.motionArmature:getAnimation():playWithIndex(index)end
function play(self)local temp=self.pause and self.motionArmature:resumeSchedulerAndActions()self.pause=false
self.motionArmature:getAnimation():playWithIndex(0)end
function stop(self)local anim=self.motionArmature and self.motionArmature:getAnimation()if anim then if anim.stop then
anim:stop()elseif anim.gotoAndPause and anim.getCurrentMovementID then local ok,movId=pcall(anim.getCurrentMovementID,anim)
if ok and _G.type(movId)=="string"and movId~=""then pcall(anim.gotoAndPause,anim,0)end end end if self.motionArmature then
self.motionArmature:pauseSchedulerAndActions()end self.pause=true end
function setColor(self,c3color)(self.motionArmature or self.sprite):setColor(c3color)end
function setShader(self,...)if(self.normalBones)then for k,v in pairs(self.normalBones)do if(not tolua.isnull(v))then
v:setShaderWithVertexShaderByteArray(DZJShader.DZJ_Shader_vert,DZJShader.DZJ_ShaderNormal_frag)v:setColor(ccc3(255,255,255))
end end end(self.motionArmature or self.sprite):setShaderWithVertexShaderByteArray(...)end
function setGray(self,isRecover)if(isRecover)then(self.motionArmature or self.sprite):setShaderWithVertexShaderByteArray(DZJShader.DZJ_Shader_vert,DZJShader.DZJ_ShaderNormal_frag)
else(self.motionArmature or self.sprite):setShaderWithVertexShaderByteArray(DZJShader.DZJ_Shader_vert,DZJShader.DZJ_GrayShader_frag)
end end function setTimeScale(self,scale)self.motionArmature:getAnimation():setSpeedScale(scale)end
function setCallBack(self,func)self.callBack=func self.motionArmature:getAnimation():setMovementEventCallFunc(function(armature,movementType,movementID)
if(self.callBack and movementType>0)then self.callBack()end end)end
function setEffectShader(self,shader_type)if(shader_type)then self:setShader(DZJShader.DZJ_Shader_vert,DZJShader[shaderMap[shader_type]])
end end function setMovementLoopByName(self,name,loop)self.motionArmature:getAnimation():setMovementLoopByName(name,loop)
end function changeDisplay(self,displayArray)local changeClothReader=g.databaseManager.changeClothReader
for i=1,#displayArray do local changeDisplayID=displayArray[i]local info=changeClothReader:getRowById(changeDisplayID)
self:changeDisplayWithIndex(info.bone_name,info.resource,info.is_normal_shader,info.type,info.index)end
end function changeDisplayWithIndex(self,boneName,skinName,isNormal,type,index)local bone=self.motionArmature:getBone(boneName);
if(not bone)then Logger.showInfo("bone not exist")return end index=index or 0 local skin=nil if(type==1)then
skin=CCSprite:create(skinName)else skin=CCArmature:create(skinName)end bone:removeDisplay(index)bone:addDisplay(skin,index);
if(isNormal)then self.normalBones=self.normalBones or{}table.insert(self.normalBones,bone)bone:setShaderWithVertexShaderByteArray(DZJShader.DZJ_Shader_vert,DZJShader.DZJ_ShaderNormal_frag)
bone:setColor(ccc3(255,255,255))end end
function weakRemove(self)self.motionArmature=nil self:setVisible(false)self:stopAllActions()self:removeAllChildrenWithCleanup(true)
end function setAnchorPointToBodyPoint(self,isRecover)if(isRecover)then self:setAnchorPoint(self.anchorPoint)
return end local pos=self:getconvertPosition("mode_body")local size=self:getContentSize()self:setAnchorPoint(ccp(pos.x/size.width,pos.y/size.height))
end function addParticle(self,plistFile)local path=g.util:getArmatureResPath(table.concat({"particle/",plistFile,".plist"}))
local particle=CCParticleSystemQuad:create(path)self:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCCallFunc:create(function()
particle:setPosition(self:getconvertPosition("particle",true))end),CCDelayTime:create(1/30))))self:getParent():addChild(particle)
particle:setZOrder(self:getZOrder())self:registerScriptHandler(function(event)if event=="cleanup"then
particle:removeFromParentAndCleanup(true)end end)end
end end,true)
_R("game/sprite/LegionBattleSprite",function(...) module(...,seeall("game.sprite.EffectSprite"),_PS)
UIEffectUtil=_RU"UIEffectUtil"
config=g.databaseManager.battleConfigReader:getInfoById(1)
isRoleModel=true
FrameRate=60
_is_death=nil
function dispose(a)
a._guang_table=nil
a:removeEffectCache()
super.dispose(a)
end
function clear(a)a._guang_table=nil a:removeEffectCache()end
_B(_M,"removeEffectCache",3693)
function ctor(a,b)
super.ctor(a,b)
a.uid=b.uid
a._guang_table={"juntuanzhanTX_bluefire","juntuanzhanTX_redfire"}
a._effect_cache={}
a:init()
end
function init(a)a:normal()end
_B(_M,"normal",816)
function playChuchangEffect(a,b)
if a._is_death then
return
end
local c=b["start_pos"]or ccp(0,0)
local d=b["end_pos"]or ccp(0,0)
local e=b["call_back"]
local f=a:getScaleX()
a:setPosition(c)
local g=d.x-c.x
local h=ccp(c.x+g*0.25,c.y+150)
local i=ccBezierConfig()
i.controlPoint_1=c
i.controlPoint_2=h
i.endPosition=d
local j=0.3
local k=CCArray:create()
k:addObject(CCBezierTo:create(j,i))
k:addObject(CCScaleTo:create(0.08,f,0.9))
k:addObject(CCScaleTo:create(0.08,f,1))
k:addObject(CCCallFunc:create(function()
if e then
e()
end
end)
)
a:runAction(CCSequence:create(k))
end
function playFrontAttackEffect(a,b,c)
if not b or not c then
return
end
if a._is_death then
return
end
local d=c["start_pos"]or ccp(0,0)
local e=c["end_pos"]or ccp(0,0)
local f=c["back_pos"]or ccp(0,0)
local g=c["is_left"]
local h=c["call_back"]
local i=c["is_win"]
if b==1 then
if i then
a:playKillAttackEffect(d,f,e,g,h)
else
a:playKillLoseEffect(d,e,g,h)
end
else
a:playFrontMoveEffect(d,e,g,h)
end
end
function playBehindAttackEffect(a,b,c)
if not b or not c then
return
end
if a._is_death then
return
end
local d=c["start_pos"]or ccp(0,0)
local e=c["end_pos"]or ccp(0,0)
local f=c["back_pos"]or ccp(0,0)
local g=c["is_left"]
local h=c["call_back"]
local i=c["is_win"]
if b==1 then
if i then
a:playKillAttackEffect(d,f,e,g,h)
else
a:playKillLoseEffect(d,e,g,h)
end
else
a:playBehindMoveEffect(d,e,g,h)
end
end
function playKillAttackEffect(a,b,c,d,e,f)
local g=-1
if e then
g=1
end
local h=a:getScaleX()
local i=CCArray:create()
local j=CCScaleTo:create(4/FrameRate,1*h,0.85)
local k=CCMoveBy:create(4/FrameRate,ccp(8*g,16))
local l=CCRotateTo:create(4/FrameRate,5)
i:addObject(CCSpawn:create(a:initArrayWithObject({j,k,l})))
local m=c.x-b.x
local n=ccp(b.x+m*0.25,b.y+50)
local o=ccBezierConfig()
o.controlPoint_1=b
o.controlPoint_2=n
o.endPosition=c
local p=CCBezierTo:create(20/FrameRate,o)
local q=CCScaleTo:create(10/FrameRate,1*h,0.97)
local r=CCRotateTo:create(10/FrameRate,-2)
local s=CCSpawn:create(a:initArrayWithObject({q,b_b_action}))
local t=CCScaleTo:create(10/FrameRate,1*h,1)
local u=CCRotateTo:create(10/FrameRate,-10)
local v=CCSpawn:create(a:initArrayWithObject({t,u}))
local w=CCSequence:create(a:initArrayWithObject({s,v}))
i:addObject(CCSpawn:create(a:initArrayWithObject({p,w})))
local x=CCScaleTo:create(2/FrameRate,1*h,0.85)
local y=CCMoveBy:create(2/FrameRate,ccp(20*g,24))
local z=CCRotateTo:create(2/FrameRate,0)
i:addObject(CCSpawn:create(a:initArrayWithObject({x,y,z})))
local A=CCScaleTo:create(3/FrameRate,1*h,1.1)
local B=CCMoveBy:create(3/FrameRate,ccp(-20*g,-24))
local C=CCRotateTo:create(3/FrameRate,-10)
i:addObject(CCSpawn:create(a:initArrayWithObject({A,B,C})))
local D=CCScaleTo:create(4/FrameRate,1*h,0.9)
local E=CCMoveTo:create(4/FrameRate,d)
local F=CCRotateTo:create(4/FrameRate,5)
i:addObject(CCSpawn:create(a:initArrayWithObject({D,E,F})))
local G=CCScaleTo:create(3/FrameRate,1*h,1)
local H=CCMoveBy:create(3/FrameRate,ccp(-118*g,-10))
local I=CCRotateTo:create(3/FrameRate,0)
i:addObject(CCSpawn:create(a:initArrayWithObject({G,H,I})))
i:addObject(CCDelayTime:create(7/FrameRate))
local J=b.x-d.x
local K=ccp(d.x+J*0.25,d.y+50)
local L=ccBezierConfig()
L.controlPoint_1=d
L.controlPoint_2=K
L.endPosition=b
local M=CCBezierTo:create(7/FrameRate,L)
local N=CCDelayTime:create(3/FrameRate)
local O=CCRotateTo:create(4/FrameRate,-5)
local P=CCSequence:create(a:initArrayWithObject({N,O}))
i:addObject(CCSpawn:create(a:initArrayWithObject({M,P})))
local Q=CCScaleTo:create(3/FrameRate,1*h,0.85)
local R=CCMoveBy:create(3/FrameRate,ccp(5*g,15))
local S=CCRotateTo:create(3/FrameRate,-3)
i:addObject(CCSpawn:create(a:initArrayWithObject({Q,R,S})))
local T=CCScaleTo:create(3/FrameRate,1*h,1)
local U=CCMoveBy:create(3/FrameRate,ccp(-5*g,-15))
local V=CCRotateTo:create(3/FrameRate,0)
i:addObject(CCSpawn:create(a:initArrayWithObject({T,U,V})))
i:addObject(CCCallFunc:create(function()
if f then
f()
end
end))
a:runAction(CCSequence:create(i))
end
function playFrontMoveEffect(a,b,c,d,e)
local f=-1
if d then
f=1
end
local g=a:getScaleX()
local h=CCArray:create()
local i=CCScaleTo:create(4/FrameRate,1*g,0.9)
local j=CCMoveBy:create(4/FrameRate,ccp(0,11))
h:addObject(CCSpawn:create(a:initArrayWithObject({i,j})))
local k=CCScaleTo:create(7/FrameRate,1*g,1)
local l=CCMoveBy:create(7/FrameRate,ccp(176*f,-11))
local m=CCRotateTo:create(7/FrameRate,-10)
h:addObject(CCSpawn:create(a:initArrayWithObject({k,l,m})))
local n=CCMoveBy:create(5/FrameRate,ccp(33*f,0))
local o=CCRotateTo:create(5/FrameRate,10)
h:addObject(CCSpawn:create(a:initArrayWithObject({n,o})))
local p=CCMoveBy:create(2/FrameRate,ccp(-17*f,0))
local q=CCRotateTo:create(2/FrameRate,0)
h:addObject(CCSpawn:create(a:initArrayWithObject({p,q})))
h:addObject(CCDelayTime:create(3/FrameRate))
local r=CCScaleTo:create(3/FrameRate,1*g,0.9)
local s=CCMoveBy:create(3/FrameRate,ccp(0,10))
h:addObject(CCSpawn:create(a:initArrayWithObject({r,s})))
local t=CCScaleTo:create(3/FrameRate,1*g,1)
local u=CCMoveBy:create(3/FrameRate,ccp(0,-10))
h:addObject(CCSpawn:create(a:initArrayWithObject({t,u})))
local v=CCScaleTo:create(2/FrameRate,1*g,0.9)
local w=CCMoveBy:create(2/FrameRate,ccp(0,10))
h:addObject(CCSpawn:create(a:initArrayWithObject({v,w})))
local x=CCScaleTo:create(4/FrameRate,1*g,0.95)
local y=CCMoveBy:create(4/FrameRate,ccp(0,-5))
h:addObject(CCSpawn:create(a:initArrayWithObject({x,y})))
local z=b.x-c.x
local A=ccp(b.x+z*0.25,b.y+80)
local B=ccBezierConfig()
B.controlPoint_1=c
B.controlPoint_2=A
B.endPosition=b
local C=CCBezierTo:create(15/FrameRate,B)
local D=CCDelayTime:create(9/FrameRate)
local E=CCScaleTo:create(4/FrameRate,1*g,1)
local F=CCSequence:create(a:initArrayWithObject({D,E}))
h:addObject(CCSpawn:create(a:initArrayWithObject({C,F})))
local G=CCScaleTo:create(2/FrameRate,1*g,0.9)
local H=CCMoveBy:create(2/FrameRate,ccp(0,11))
h:addObject(CCSpawn:create(a:initArrayWithObject({G,H})))
local I=CCScaleTo:create(2/FrameRate,1*g,1)
local J=CCMoveBy:create(2/FrameRate,ccp(0,-11))
h:addObject(CCSpawn:create(a:initArrayWithObject({I,J})))
h:addObject(CCCallFunc:create(function()
a:setPosition(b)
if e then
e()
end
end))
a:runAction(CCSequence:create(h))
end
function playBehindMoveEffect(a,b,c,d,e)
local f=-1
if d then
f=1
end
local g=a:getScaleX()
local h=CCArray:create()
h:addObject(CCDelayTime:create(8/FrameRate))
local i=CCScaleTo:create(3/FrameRate,1*g,0.9)
local j=CCMoveBy:create(3/FrameRate,ccp(0,9))
h:addObject(CCSpawn:create(a:initArrayWithObject({i,j})))
local k=CCScaleTo:create(7/FrameRate,1*g,1)
local l=CCMoveBy:create(7/FrameRate,ccp(219*f,-6))
local m=CCRotateTo:create(7/FrameRate,-10)
h:addObject(CCSpawn:create(a:initArrayWithObject({k,l,m})))
local n=CCScaleTo:create(3/FrameRate,1*g,0.9)
local o=CCMoveBy:create(3/FrameRate,ccp(14*f,5))
local p=CCRotateTo:create(3/FrameRate,0)
h:addObject(CCSpawn:create(a:initArrayWithObject({n,o,p})))
local q=CCScaleTo:create(2/FrameRate,1*g,1)
local r=CCRotateTo:create(2/FrameRate,10)
h:addObject(CCSpawn:create(a:initArrayWithObject({q,r})))
local s=CCMoveBy:create(2/FrameRate,ccp(-15*f,4))
local t=CCRotateTo:create(2/FrameRate,0)
h:addObject(CCSpawn:create(a:initArrayWithObject({s,t})))
local u=CCScaleTo:create(3/FrameRate,1*g,0.9)
local v=CCMoveBy:create(3/FrameRate,ccp(0,4))
h:addObject(CCSpawn:create(a:initArrayWithObject({u,v})))
local w=CCScaleTo:create(3/FrameRate,1*g,1)
local x=CCMoveBy:create(3/FrameRate,ccp(0,-8))
h:addObject(CCSpawn:create(a:initArrayWithObject({w,x})))
local y=CCScaleTo:create(2/FrameRate,1*g,0.9)
local z=CCMoveBy:create(2/FrameRate,ccp(0,8))
h:addObject(CCSpawn:create(a:initArrayWithObject({y,z})))
local A=b.x-c.x
local B=ccp(b.x+A*0.25,b.y+80)
local C=ccBezierConfig()
C.controlPoint_1=c
C.controlPoint_2=B
C.endPosition=b
local D=CCBezierTo:create(15/FrameRate,C)
local E=CCDelayTime:create(9/FrameRate)
local F=CCScaleTo:create(4/FrameRate,1*g,1)
local G=CCSequence:create(a:initArrayWithObject({E,F}))
h:addObject(CCSpawn:create(a:initArrayWithObject({D,G})))
local H=CCScaleTo:create(2/FrameRate,1*g,0.9)
local I=CCMoveBy:create(2/FrameRate,ccp(0,11))
h:addObject(CCSpawn:create(a:initArrayWithObject({H,I})))
local J=CCScaleTo:create(2/FrameRate,1*g,1)
local K=CCMoveBy:create(2/FrameRate,ccp(0,-11))
h:addObject(CCSpawn:create(a:initArrayWithObject({J,K})))
h:addObject(CCCallFunc:create(function()
a:setPosition(b)
if e then
e()
end
end))
a:runAction(CCSequence:create(h))
a:runAction(CCSequence:create(h))
end
function playKillLoseEffect(a,b,c,d,e)
local f=1
if d then
f=-1
end
local g=CCArray:create()
g:addObject(CCDelayTime:create(36/FrameRate))
local h=CCMoveBy:create(15/FrameRate,ccp(454*f,201))
local i=CCRotateTo:create(15/FrameRate,135)
g:addObject(CCSpawn:create(a:initArrayWithObject({h,i})))
g:addObject(CCCallFunc:create(function()
if e then
e()
end
end))
a:runAction(CCSequence:create(g))
end
function playDeathEffect(a,b)
a._is_death=true
local c="juntuanzhandou_death_up"
local d="juntuanzhandou_death_down"
local e=function()
a:removeEffectCache()
if b then
b()
end
end
local f=a:getconvertPosition("mode_body")
local g=a:getContentSize()
local h=a:createArmature(c,a,ccp(f.x,g.height*0.5),1,true,e)
h:setScale(0.5)
local i=a:createArmature(d,a,ccp(f.x,g.height*0.5),0,true)
i:setScale(0.5)
local j=CCDelayTime:create(5/FrameRate)
local k=CCCallFunc:create(function()
if a and not tolua.isnull(a)then
a.motionArmature:setVisible(false)
a:stopGuangEffect()
end
end)
a:runAction(CCSequence:create(a:initArrayWithObject({j,k})))
end
function playGuangEffect(a,b)
if a._is_death then
return
end
local c=a:getconvertPosition("mode_body")
local d=a:getContentSize()
local e=a._effect_cache[b]
if not e then
e=a:createArmature(b,a,ccp(c.x,d.height*0.5),1,true)
else
e:setVisible(true)
end
for f,g in pairs(a._guang_table)do
if g~=b then
local h=a._effect_cache[g]
if h then
h:setVisible(false)
end
end
end
end
function stopGuangEffect(a)
if not a._effect_cache then
a._effect_cache={}
end
for b,c in pairs(a._guang_table)do
local d=a._effect_cache[c]
if d and not tolua.isnull(d)then
d:removeFromParentAndCleanup(true)
a._effect_cache[c]=nil
end
end
end
function createArmature(a,b,c,d,e,f,g)
if not a._effect_cache then
a._effect_cache={}
end
if b and c then
d=d or ccp(0,0)
e=e or 0
speed_scale=speed_scale or 1
local h=a._effect_cache[b]
if h then
h:setVisible(true)
h:setScale(1)
h:setZOrder(e)
else
h=CCArmature:create(b)
c:addChild(h,e)
if f then
a._effect_cache[b]=h
end
end
h:setPosition(d)
local i=h:getAnimation()
i:setSpeedScale(speed_scale)
i:playWithIndex(0)
i:setMovementEventCallFunc(function(a,b,c)
if 1==b then
if f then
h:setVisible(false)
i:setSpeedScale(1)
else
h:removeFromParentAndCleanup(true)
end
if g then
g()
end
end
end)
return h
end
end
function initArrayWithObject(a,b)
b=b or{}
local c=CCArray:create()
for d,e in pairs(b)do
c:addObject(e)
end
return c
end
_B(_M,"playSoundEffect",2172) end)
_R("game/sprite/NormalEffectSprite",function()return function(...)
module(...,seeall("lib.Class"),package.seeall)local DZJShader=require("game.battle.fight.shaders")
function createInstance()return CCLayer:create()end
function ctor(self,data)self.data=data if(data.motion_id)then self:createMotionArmature()end end
function createMotionArmature(self)local armatureName=self.data.motion_id self.motionArmature=CCArmature:create(armatureName)
self:setContentSize(self.motionArmature:getContentSize())self.anchorPoint=self.motionArmature:getAnchorPoint()
self:ignoreAnchorPointForPosition(false)self:setAnchorPoint(self.anchorPoint)self.motionArmature:setPosition(ccp(self:getContentSize().width*self.anchorPoint.x,self:getContentSize().height*self.anchorPoint.y))
self.motionArmature:setZOrder(1)self:addChild(self.motionArmature)self.motionArmature:getAnimation():setMovementEventCallFunc(function(armature,movementType,movementID)
if(self.callBack and movementType>0)then self.callBack()end end)end
function setCallBack(self,func)self.callBack=func end
function dispose(self)g.assetManager:removeRes(self.data.path..self.data.motion_id)end
function playArmature(self,name)self.motionArmature:getAnimation():play(name)if(self.soulArmature)then
self.soulArmature:getAnimation():play(name)end end
function playArmatureWithIndex(self,index)self.motionArmature:getAnimation():playWithIndex(index)end
function play(self)self.motionArmature:getAnimation():playWithIndex(0)end
function setTimeScale(self,scale)self.motionArmature:getAnimation():setSpeedScale(scale)end
function stop(self)local anim=self.motionArmature and self.motionArmature:getAnimation()if not anim then return end
if anim.stop then anim:stop()elseif anim.gotoAndPause and anim.getCurrentMovementID then local ok,movId=pcall(anim.getCurrentMovementID,anim)
if ok and type(movId)=="string"and movId~=""then pcall(anim.gotoAndPause,anim,0)end end end
function resumeSchedulerAndAction(self)self.motionArmature:resumeSchedulerAndActions()end
function pauseSchedulerAndAction(self)self.motionArmature:pauseSchedulerAndActions()end
function setColor(self,c3color)self.motionArmature:setColor(c3color)end
function setGray(self,isRecover)if(isRecover)then self.motionArmature:setShaderWithVertexShaderByteArray(DZJShader.DZJ_Shader_vert,DZJShader.DZJ_ShaderNormal_frag)
else self.motionArmature:setShaderWithVertexShaderByteArray(DZJShader.DZJ_Shader_vert,DZJShader.DZJ_GrayShader_frag)
end end function setShader(self,...)self.motionArmature:setShaderWithVertexShaderByteArray(...)end
function setMovementLoopByName(self,name,loop)self.motionArmature:getAnimation():setMovementLoopByName(name,loop)
end function delayTime(self,callback,delay)g.util:performWithDelay(self,callback,delay)end
end end,true)
_R("game/sprite/NpcSprite",function(...) module(...,seeall("game.sprite.EffectSprite"),_PS)isRoleModel=true
function ctor(a,b)
super.ctor(a,b)
a.npcData=b.npcData
a.nid=b.npcData.id
a.npc_id=b.npcData["npc_id"]
a:init(b)
end
function init(a,b)
a:normal()
a:initNpcName(b)
a:initBodyEffect(b)
a:initMotionEffect(b)
end
_B(_M,"normal",816,"playArmature",7617)
function initNpcName(a,b)
if b.npcData==nil or b.npcData["npc_name"]==nil then return end
a.label=Label:create()
a.label:setAnchorPoint(CCPoint(.5,.5));
a.label:setZOrder(3)
a.label:setFontSize(30)
a.label:setText(b.npcData["npc_name"])
a:addChild(a.label)
end
function initMotionEffect(a,b)
if(not IS_SERVER)then
if b.motion_effect and#b.motion_effect>0 then
a.motion_effect_list={}
for c,d in ipairs(b.motion_effect)do
local e={}
e.type=g.modelConst.MT_NORMALEFFECT
e.motion_id=d[1]
e.path="MagicEffect/"
local f=g.actionDisplayManager:getActionSprite(e)
f:setZOrder(d[2])
f:play()
f:setScale(a.scale)
local h=a.motionArmature:convertToWorldSpace(ccp(0,0));
h=a:convertToNodeSpace(h)
f:setPosition(h)
a:addChild(f)
table.insert(a.motion_effect_list,f)
end
end
end
end
function initBodyEffect(a,b)
if(not IS_SERVER)then
if b.body_effect and#b.body_effect>0 then
a.body_effect_list={}
for c,d in ipairs(b.body_effect)do
local e={}
e.type=g.modelConst.MT_NORMALEFFECT
e.motion_id=d[1]
e.path="MagicEffect/"
local f=g.actionDisplayManager:getActionSprite(e)
f:setZOrder(d[2])
f:play()
f:setScale(a.scale)
local h=a.motionArmature:convertToWorldSpace(ccp(0,0));
h=a:convertToNodeSpace(h)
f:setPosition(h)
a:addChild(f)
table.insert(a.body_effect_list,f)
end
end
end
end
function dispose(a)
if a.body_effect_list and#a.body_effect_list>0 then
for b,c in ipairs(a.body_effect_list)do
c:removeFromParentAndCleanup(true)
end
end
if a.motion_effect_list and#a.motion_effect_list>0 then
for d,e in ipairs(a.motion_effect_list)do
e:removeFromParentAndCleanup(true)
end
end
a.body_effect_list={}
a.motion_effect_list={}
a.label=nil
super.dispose(a)
end end)
_R("game/sprite/RoleSprite",function(...) module(...,seeall("game.sprite.EffectSprite"),_PS)
numberLabel=_RU"BaseNumberImage"
config=g.databaseManager.battleConfigReader:getInfoById(1)
team=nil
skillProgressBar=nil
lifeProgressBar=nil
skillGoldProgressBar=nil
skillGildedEnergyBar=nil
isRoleModel=true
function ctor(a,b)
super.ctor(a,b)
a._buffs={}
a._effects={}
a.teamId=b.teamId
a:bindingArmatureEvent()
a:bindingFrameEvent()
a.movementEventCallFuncTable={}
a:registerScriptHandler(function(b)
if b=="enter"then
a:updataZOrder()
end
end)
a.bleedActionArray={}
a.declareCharacterActionArray={}
a.globalEffectArray={}
a.delayDeclareCharacter={}
a.contentSize=a:getContentSize()
a:addSkillAndLifeBar()
if(a.teamId~=g.fightConst.FTT_SELF)then
a:setScaleX(a:getScaleY()*-1)
end
if(a.data.change_cloth_id and#a.data.change_cloth_id>0)then
Logger.showInfo(a.motion_id.." change skin")
a:changeDisplay(a.data.change_cloth_id)
end
end
function addSoulArmature(a,b)
local c=a.motion_id
a.soulArmature=a:createArmatureByName(c)
a.soulArmature:setPosition(ccp(a.motionArmature:getPosition()))
a.soulArmature:setZOrder(0)
a.soulArmature:setScale((b or 1.5))
a.soulArmature:setScaleY(-b*0.15)
a.soulArmature:setSkewX(-35)
if(a.teamId~=g.fightConst.FTT_SELF)then
a.soulArmature:setSkewX(35)
end
a.soulArmature:setOpacity(180)
if(a.teamId==g.fightConst.FTT_SELF)then
a.soulArmature:setColor(ccc3(0,0,0))
else
a.soulArmature:setColor(ccc3(0,0,0))
end
a.soulArmature:setShaderWithVertexShaderByteArray(DZJShader.DZJ_Shader_vert,DZJShader.DZJ_GrayShader_frag)
a:addChild(a.soulArmature)
end
function removeSoulArmature(a)
if(a.soulArmature)then
a.soulArmature:removeFromParentAndCleanup(true)
a.soulArmature=nil
end
end
function setIsPhantom(a,b)
if(a:getActionByTag(12))then
a:stopActionByTag(12)
end
if(b)then
a:addPhantom()
end
end
function addPhantom(a)
local b=CCRepeatForever:create(CCSequence:createWithTwoActions(CCCallFunc:create(function()
local b=a.motionArmature:boundingBox()
b.size.width=b.size.width>100 and b.size.width or 100
b.size.height=b.size.height>100 and b.size.height or 100
local c=CCRenderTexture:create(b.size.width,b.size.height,kCCTexture2DPixelFormat_RGBA4444);
c:begin();
a.motionArmature:visit();
c:endToLua();
local d=CCSprite:createWithTexture(c:getSprite():getTexture())
d:setFlipY(true)
d:setPosition(ccp(a:getPosition()))
d:setZOrder(a:getZOrder()-1)
d:setShaderWithVertexShaderByteArray(DZJShader.DZJ_Shader_vert,DZJShader.DZJ_GrayShader_frag)
d:setColor(ccc3(120,120,240))
a:getParent():addChild(d)
d.sprite=d
d:setAnchorPoint(a.anchorPoint)
d:setScaleX(a:getScaleX())
d:setScaleY(a:getScaleY())
a.fadeOutAndRemove(d,1)
end),CCDelayTime:create(1/60)))
b:setTag(12)
a:runAction(b)
end
function addSkillAndLifeBar(a)
local b=nil
b=CCSprite:createWithSpriteFrameName("bar1.png")
a.lifeProgressBar=a:createProgressBar(b,100)
a.lifeProgressBar2=a:createProgressBar(b,100)
a.lifeProgressBar2:setShaderWithVertexShaderByteArray(DZJShader.DZJ_Shader_vert,DZJShader.DZJ_WhiteColorShader_frag)
a.barBg=CCSprite:createWithSpriteFrameName("barBg.png")
a.barBg:setAnchorPoint(0.5,0.5)
local c=CCSpriteBatchNode:create("gameImage/fightImage/careerInfoIcon.pvr.ccz")
local d=a.barBg:getContentSize()
c:setContentSize(d)
c:addChild(a.barBg)
local e=ccp(d.width*0.5,d.height*0.5+7)
a.barBg:setPosition(e)
c:setAnchorPoint(0,0)
a.barNode=CCNode:create()
a.barNode:ignoreAnchorPointForPosition(false)
a.barNode:setContentSize(a.barBg:getContentSize())
a.barNode:setAnchorPoint(0.5,0.5)
a.barNode:addChild(c)
a.barNode:setZOrder(10)
a:addChild(a.barNode)
a.lifeProgressBar:setPosition(e)
a.lifeProgressBar2:setPosition(e)
a.barNode:addChild(a.lifeProgressBar2)
a.barNode:addChild(a.lifeProgressBar)
b=CCSprite:createWithSpriteFrameName("anger.png")
a.skillProgressBar=a:createProgressBar(b,0)
a.angerBarBg=CCSprite:createWithSpriteFrameName("anger_bg.png")
a.angerBarBg:setAnchorPoint(0.5,0.5)
local f=ccp(d.width*0.5,d.height*0.5)
a.angerBarBg:setPosition(f)
c:addChild(a.angerBarBg)
a.barNode:addChild(a.skillProgressBar)
a.skillProgressBar:setPosition(f)
b=CCSprite:createWithSpriteFrameName("power.png")
a.skillGoldProgressBar=a:createProgressBar(b,100)
a.angerGoldBarBg=CCSprite:createWithSpriteFrameName("power_bg.png")
a.angerGoldBarBg:setAnchorPoint(0.5,0.5)
local h=ccp(d.width*0.5,d.height*0.5+14)
a.angerGoldBarBg:setPosition(h)
c:addChild(a.angerGoldBarBg)
a.barNode:addChild(a.skillGoldProgressBar)
a.skillGoldProgressBar:setScale(0.96)
a.skillGoldProgressBar:setPosition(h)
b=CCSprite:createWithSpriteFrameName("liujin_power.png")
a.skillGildedEnergyBar=a:createProgressBar(b,100)
a.gildedEnergyBarBg=CCSprite:createWithSpriteFrameName("power_bg.png")
a.gildedEnergyBarBg:setAnchorPoint(0.5,0.5)
local i=ccp(d.width*0.5,d.height*0.5+21)
a.gildedEnergyBarBg:setPosition(i)
c:addChild(a.gildedEnergyBarBg)
a.barNode:addChild(a.skillGildedEnergyBar)
a.skillGildedEnergyBar:setScale(0.96)
a.skillGildedEnergyBar:setPosition(i)
if a.data.is_counsellor_hero then
a.barBg:setVisible(false)
a.angerGoldBarBg:setVisible(false)
a.gildedEnergyBarBg:setVisible(false)
a.lifeProgressBar:setVisible(false)
a.lifeProgressBar2:setVisible(false)
end
if(a.teamId==g.fightConst.FTT_ENEMY)then
a.barNode:setScaleX(-1)
end
local j=a.lifeProgressBar:getContentSize().width/3
local k=CCSpriteBatchNode:create("gameImage/fightImage/careerInfoIcon.pvr.ccz")
k:setContentSize(d)
k:setAnchorPoint(0,0)
a.barNode:addChild(k)
for l=1,2 do
local m=CCSprite:createWithSpriteFrameName("barSplit.png")
m:setAnchorPoint(ccp(0,0.5))
m:setPosition(ccp(j*l,i.y+7))
k:addChild(m)
end
a.barNode:setOpacity(0)
a:updataBarPosition()
end
function checkGoldPower(a)
local b=(a.data and a.data.init_quality)or 0
local c=a.rage_gold_base or 0
if c<=0 and b<g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD and a.angerGoldBarBg and a.skillGoldProgressBar then
a.angerGoldBarBg:setVisible(false)
a.skillGoldProgressBar:setVisible(false)
end
end
function checkGildedEnergy(a)
local b=a.maxGildedEnergy or 0
a.skillGildedEnergyBar:setVisible(b>0)
a.gildedEnergyBarBg:setVisible(b>0)
end
function updataBarPosition(a)
local b=a:getconvertPosition("mode_head");
b.y=b.y
if(a.lifeProgressBar)then
a.barNode:setPosition(b.x,b.y)
end
end
function createProgressBar(a,b,c)
local d=nil
d=CCProgressTimer:create(b)
d:setType(kCCProgressTimerTypeBar)
d:setMidpoint(ccp(0,0))
d:setBarChangeRate(ccp(1,0))
d:setPercentage(c)
return d
end
function changeRoleModle(a,b,c)
a.motionArmature:removeFromParentAndCleanup(true)
a.motion_id=b
a:createMotionArmature()
a:updataBarPosition()
a:bindingArmatureEvent()
a:bindingFrameEvent()
if(a.movementEventCallFunc and c)then
a.movementEventCallFunc()
end
a.addBulletCallFunc=nil
a.addEffectCallFunc=nil
a.audioCallFunc=nil
a.movementEventCallFunc=nil
end
function getBodyPositionByType(a,b,c)
local d=nil
if(b==0)then
d=a:getconvertPosition("mode_body",c)
elseif(b==1)then
d=a:getconvertPosition("mode_head",c)
else
d=a.motionArmature:convertToWorldSpace(ccp(0,0));
if(c)then
d=a:getParent():convertToNodeSpace(d)
else
d=a:convertToNodeSpace(d)
end
end
return d
end
function adjustArmaturePosition(a,b)
if(b==1)then
a.isPetDefend=true
a.motionArmature:setPosition(ccp(a.motionArmaturePosition.x-90,a.motionArmaturePosition.y))
else
a.isPetDefend=false
a.motionArmature:setPosition(a.motionArmaturePosition)
for c,d in ipairs(a._buffs)do
if not tolua.isnull(d)then
a:buff_status(d,true)
end
end
for e,f in ipairs(a._effects)do
if not tolua.isnull(f and f.EffectSprite)then
a:setEffectStatus(f.EffectSprite,f.effectInfo,f.isHitEffect)
end
end
end
end
function addBuff(a,b)
a:addChild(b)
table.insert(a._buffs,b)
a:buff_status(b)
end
function buff_status(a,b,c)
if(#b.buffData.last_effect>0)then
local d=g.databaseManager.effectReader
local e=d:getRowById(b.buffData.last_effect[1])
if(b.motionArmature)then
b:playArmatureWithIndex(e.default_play or 0)
if(b.buffData.autoRemove)then
b:setCallBack(function()
b:weakRemove()
end)
end
end
if not c then
b:setEffectInfo(b.buffData.last_effect[1])
end
local f=e.rand_offset
local h=e.layer
local i=e.hanging_point
local j=e.is_not_flip
local k=e.offset
local l=a:getBodyPositionByType(i)
if(f)then
if(f~=0)then
l.x=l.x+getDZJRandom(-f,f)
l.y=l.y+getDZJRandom(-f,f)
end
end
b:setPosition(l)
b:setZOrder(h)
if(a.isEnemy and j)then
b:setScaleX(b:getScaleX()*-1)
end
if(k[1])then
b:setPositionX(b:getPositionX()+k[1])
end
if(k[2])then
b:setPositionY(b:getPositionY()+k[2])
end
end
end
function setMovementEventCallFunc(a,b,c)
a.movementEventCallFuncTable=a.movementEventCallFuncTable or{}
a.movementEventCallFuncTable[c]=a.movementEventCallFuncTable[c]or{}
table.insert(a.movementEventCallFuncTable[c],b)
end
function setHurtFrameEventCallFunc(a,b,c,d)
a.hurtFrameEvent=b
local e=a:addEffect({effect=c,layer=-999},true,nil,true)
e:setTag(11)
e.motionArmature:getAnimation():setFrameEventCallFunc(function(b,c,f,g)
if(_FIGHTLOGIC.allfight_over)then
return
end
if((string.find(c,"[Hh][Uu][Rr][Tt]")or string.find(c,"[Hh][Uu][Rr][Tt][Ee]"))and a.hurtFrameEvent)then
a.hurtFrameEvent(e,d)
end
end)
e:playArmatureWithIndex(0)
end
function setFrameEventCallFunc(a,b,c)a.frameEventCallFunc={b,c}end
function bindingFrameEvent(a)
a.motionArmature:getAnimation():setFrameEventCallFunc(function(b,c,d,e)
if(a.frameEventCallFunc and a.currentMotionName==a.frameEventCallFunc[2])then
if(string.find(c,"EFFECT"))then
a.frameEventCallFunc[1](c,1)
elseif(string.find(c,"PROCESS"))then
a.frameEventCallFunc[1](c,2)
elseif(string.find(c,"BULLET"))then
a.frameEventCallFunc[1](c,3)
elseif(string.find(c,"AUDIO"))then
a.frameEventCallFunc[1](c,4)
elseif(string.find(c,"TP"))then
a.frameEventCallFunc[1](c,5)
elseif(string.find(c,"[Hh][Uu][Rr][Tt]"))then
a.frameEventCallFunc[1](c,6)
elseif(c=="UP"or c=="DOWN")then
a.frameEventCallFunc[1](c,7)
elseif(c=="ZOOMS"or c=="ZOOME")then
a.frameEventCallFunc[1](c,8)
elseif(c=="WHITE"or c=="BLACK")then
a.frameEventCallFunc[1](c,9)
elseif(c=="LEFT"or c=="RIGHT")then
elseif(c=="SLOWJIN"or c=="SLOWCHU")then
a.frameEventCallFunc[1](c,11)
elseif(c=="SHADOWS")then
a:setIsPhantom(true)
elseif(c=="SHADOWE")then
a:setIsPhantom(false)
elseif(c=="CGIN"or c=="CGOUT")then
a.frameEventCallFunc[1](c,12)
elseif(c=="ROLEIN"or c=="ROLEOUT")then
a.frameEventCallFunc[1](c,13)
elseif(c=="SHAKE")then
a.frameEventCallFunc[1](c,14)
elseif(c=="BACK")then
a.frameEventCallFunc[1](c,15)
elseif(string.find(c,"ANJINTX_TEXIE"))then
a.frameEventCallFunc[1](c,16)
elseif(string.find(c,"TEXIE_JINGTOU"))then
a.frameEventCallFunc[1](c,17)
elseif(c=="TEXIE_OUT")then
a.frameEventCallFunc[1](c,18)
end
end
end)
end
function setDeathFunc(a,b)a.deathFunc=b end
function bindingArmatureEvent(a)
a.motionArmature:getAnimation():setMovementEventCallFunc(function(b,c,d)
if(not _FIGHTLOGIC)then
return
end
if(a.movementEventCallFuncTable[c..d])then
for e=#a.movementEventCallFuncTable[c..d],1,-1 do
a.movementEventCallFuncTable[c..d][e]()
if(tolua.isnull(a))then
return
end
table.remove(a.movementEventCallFuncTable[c..d],e)
end
end
if(c>0)then
a.frameEventCallFunc=nil
end
if d==g.fightConst.DEATH_ then
a.frameEventCallFunc=nil
if(c==MovementEventType.START and a.fightState==g.fightConst.FST_DEATH and not a:getActionByTag(11))then
local f=-50
if(a.teamId==g.fightConst.FTT_ENEMY)then
f=50
end
if(not _FIGHTLOGIC.roleActionArray[a.hid])then
local h=CCMoveBy:create(0.1,ccp(f,0))
h=CCEaseInOut:create(h,0.2)
a:runAction(h)
end
if(not a.record.is_keep_corpse)then
local i=a.record.disappear_time and a.record.disappear_time or config.disappear_time
a:DelayTime(function()
local b=g.databaseManager.effectReader
local c=#a.record.disappear_effect>0 and a.record.disappear_effect or config.disappear_effect
for d=1,#c do
local e=b:getRowById(c[d])
a:addEffect(e,true)
end
a:fadeOutAndRemove(0,true)
a:removeTotalDemegeLabel()
if(a.deathFunc)then
local f=a.deathFunc
a.deathFunc=nil
f()
end
end,((i or 0)+2)/60)
end
elseif((c==MovementEventType.COMPLETE or c==MovementEventType.LOOP_COMPLETE)and a.fightState==g.fightConst.FST_DEATH)then
else
end
elseif d==g.fightConst.VICTORY_ then
a.frameEventCallFunc=nil
elseif d==g.fightConst.HURT_ and c==MovementEventType.COMPLETE then
end
end)
end
function addEffect(a,b,c,d,e)
local f=b.effect
local h={}
h.type=g.modelConst.MT_EFFECT
h.motion_id=f
local i=g.actionDisplayManager:creatActionSprite(h)
i:setTag(10)
i:setCallBack(function()
if(not d)then
i:removeFromParentAndCleanup(true)
end
end)
if(c)then
a:getParent():addChild(i)
else
a:addChild(i)
end
if(b.id)then
i:setEffectInfo(b.id)
end
local j=b.hanging_point
local k=b.is_not_flip
local l=b.rand_offset
local m=nil
j=j or 2
if(c)then
local n=b.layer or 0
m=a:getBodyPositionByType(j,true)
if(not a.isEnemy)then
i:setScaleX(i:getScaleX()*-1)
end
i:setZOrder(n+a:getZOrder())
else
if(a.isEnemy and k)then
i:setScaleX(i:getScaleX()*-1)
end
m=a:getBodyPositionByType(j)
end
if(l)then
if(l~=0)then
m.x=m.x+getDZJRandom(-l,l)
m.y=m.y+getDZJRandom(-l,l)
end
end
if(b.offset)then
m.x=b.offset[1]and m.x+b.offset[1]or m.x
m.y=b.offset[2]and m.y+b.offset[2]or m.y
end
i:setPosition(m)
if(not e)then
i:playArmatureWithIndex(b.default_play or 0)
end
if a.isPetDefend then
table.insert(a._effects,{EffectSprite=i,isHitEffect=c,effectInfo=b})
end
return i
end
function setEffectStatus(a,b,c,d)
local e=c.hanging_point
local f=c.is_not_flip
local g=c.rand_offset
local h=nil
e=e or 2
if(d)then
local i=c.layer or 0
h=a:getBodyPositionByType(e,true)
if(not a.isEnemy)then
b:setScaleX(b:getScaleX()*-1)
end
b:setZOrder(i+a:getZOrder())
else
if(a.isEnemy and f)then
b:setScaleX(b:getScaleX()*-1)
end
h=a:getBodyPositionByType(e)
end
if(g)then
if(g~=0)then
h.x=h.x+getDZJRandom(-g,g)
h.y=h.y+getDZJRandom(-g,g)
end
end
if(c.offset)then
h.x=c.offset[1]and h.x+c.offset[1]or h.x
h.y=c.offset[2]and h.y+c.offset[2]or h.y
end
b:setPosition(h)
end
function removeEffect(a)
local b=a:getChildren()
local c={}
for d=0,b:count()-1 do
local e=b:objectAtIndex(d)
if(e.motionArmature)then
table.insert(c,e)
end
end
for f=#c,1,-1 do
c[f]:removeFromParentAndCleanup(true)
end
for g,h in pairs(a.globalEffectArray)do
h:removeFromParentAndCleanup(true)
a.globalEffectArray[g]=nil
end
end
function removeEffectByTag(a,b)
if(b<=0)then
return
end
local c=a:getChildren()
local d={}
for e=0,c:count()-1 do
local f=c:objectAtIndex(e)
if(f.getTag and f:getTag()==b)then
table.insert(d,f)
end
end
for g=#d,1,-1 do
if(d[g].soundHandle)then
AudioEngine.stopEffect(d[g].soundHandle)
end
d[g]:removeFromParentAndCleanup(true)
end
end
function addEffectEventListenerByTag(a,b,c,d)
local e=a:getChildByTag(b)
if(d)then
e=e.motionArmature:getBone(d):getChildArmature()
e.setCallBack=function(a,b)
a.callBack=b
a:getAnimation():setMovementEventCallFunc(function(b,c,d)
if(a.callBack and c>0)then
a.callBack()
end
end)
end
end
if(e)then
e:setCallBack(function()
e:setCallBack(nil)
if(d)then
e.callBack=nil
end
c()
end)
else
c()
end
end
function sleepGlobalEffect(a,b,c,d)
for e,f in pairs(a.globalEffectArray)do
f:sleepTime(b)
end
local g=a:getChildren()
for h=0,g:count()-1 do
local i=g:objectAtIndex(h)
if(i.getTag and i:getTag()==11)then
i:sleepTime(b)
end
end
end
function showDeleteBleedAndPowerAction(a,b,c,d,e,f,h)
if(b==0)then
if(a.isLastHurtNum)then
a:removeTotalDemegeLabel(true)
end
return
end
for i,j in pairs(a.bleedActionArray)do
j:setSpeed(j:getSpeed()+0.25)
i:setPositionY(i:getPositionY()+30)
end
local k=nil
if(b<0)then
if(c and not d)then
k=numberLabel:new(g.numberImageConst.FIGHT_BAOJI)
else
k=numberLabel:new(g.numberImageConst.FIGHT_PUGONG)
end
k:setText(b)
else
k=numberLabel:new(g.numberImageConst.FIGHT_ZHILIAO)
k:setText((e and""or"+")..b)
end
k:setAnchorPoint(ccp(0.5,0.5))
local l=a:getconvertPosition("mode_head",true);
if(c or d)and not e then
k:setAnchorPoint(ccp(0,0.5))
local m="burst"
if(d)then
m="parry"
end
local n=CCSprite:createWithSpriteFrameName(m..".png")
n:setAnchorPoint(ccp(1,0.5))
n:setPositionY(k:getContentSize().height*0.5)
k:addNode(n)
n:setScale(1/0.7)
end
local o=CCNode:create()
o:addChild(k)
o:setPosition(ccp(l.x,l.y+a.lifeProgressBar:getContentSize().height*0.5))
a:getParent():addChild(o)
local p=CCArray:create()
o:setZOrder(g.fightConst.MAXZORDER*2+3)
if(f)then
o:setPosition(ccp(l.x,l.y+a.lifeProgressBar:getContentSize().height*0.5+30))
k:setAnchorPoint(ccp(0.5,0.5))
o:setZOrder(g.fightConst.MAXZORDER*2+4)
a.showTotalDemegeLabel=o
a.srcNum=nil
a.showTotalDemegeLabel.label=k
a.showTotalDemegeLabel.label:setText(math.abs(b))
a.showTotalDemegeLabel.num=math.abs(b)
a:showNumberAction(k,a.showTotalDemegeLabel.num,"",false,false)
return
end
if(not a.showTotalDemegeLabel)then
if(h)then
a:showDeleteBleedAndPowerAction(b,c,false,true,true)
end
else
if(not h)then
a:removeTotalDemegeLabel()
else
a.showTotalDemegeLabel.num=a.showTotalDemegeLabel.num+math.abs(b)
a:showNumberAction(a.showTotalDemegeLabel.label,a.showTotalDemegeLabel.num,"",false,false)
end
end
local q=config.base_up_run/config.base_up_rate
local r=config.show_delay/1000
local s=0.2
local t=CCArray:create()
k:setScale(0)
if(h)then
a.showTotalDemegeLabel.isLastHurtNum=a.isLastHurtNum
t:addObject(CCScaleTo:create(s*0.8,0.7,1.4))
t:addObject(CCScaleTo:create(s*0.2,0.7,0.7))
else
t:addObject(CCScaleTo:create(s*0.8,2,2))
t:addObject(CCScaleTo:create(s*0.2,1,1))
end
local u=CCSpawn:createWithTwoActions(CCSequence:create(t),CCMoveBy:create(s,ccp(0,config.base_up_run*0.7)))
p:addObject(u)
if(not h)then
p:addObject(CCDelayTime:create(0.5))
end
p:addObject(CCFadeOut:create(q/2))
p:addObject(CCCallFunc:create(function()
if(a.showTotalDemegeLabel and a.showTotalDemegeLabel.isLastHurtNum)then
a:removeTotalDemegeLabel(true)
end
o:removeFromParentAndCleanup(true)
if(not tolua.isnull(a))then
a.bleedActionArray[o]=nil
a:showDelayDeclareCharacter()
end
end))
local v=CCSpeed:create(CCSequence:create(p),1)
k:runAction(v)
a.bleedActionArray[o]=v
return k
end
function removeTotalDemegeLabel(a,b)
if(a.showTotalDemegeLabel)then
a.isLastHurtNum=false
local c=a.showTotalDemegeLabel
if(b)then
local d=CCArray:create()
d:addObject(CCDelayTime:create(0.7))
d:addObject(CCFadeOut:create(0.1))
d:addObject(CCCallFuncN:create(function()
if(c.label.numberMotion)then
g.numberUtil:removeNumberMotion(c.label.numberMotion)
end
c:removeFromParentAndCleanup(true)
end))
c:runAction(CCSequence:create(d))
else
if(c.label.numberMotion)then
g.numberUtil:removeNumberMotion(c.label.numberMotion)
end
c:removeFromParentAndCleanup(true)
end
a.showTotalDemegeLabel=nil
a.srcNum=nil
end
end
function showNumberAction(a,b,c,d,e,f)
d=d or""
a.srcNum=a.srcNum or c
if(c-a.srcNum==0)then
b:setText(a.srcNum)
return
end
local h="%d"..d
local i=a.srcNum
local j=c-a.srcNum
a.srcNum=c
local k={
label=b,
startNumber=i,
endNumber=c,
motionTime=0.25,
maxScale=1,
motionSection=math.abs(c-i)>5 and 5 or math.abs(c-i),
strfmt=h,
callback=function()
if(tolua.isnull(a)or tolua.isnull(b))then
return
end
local e=c
b:setText(e..d)
end
}
local l=b:getParent()
l:stopActionByTag(101)
l:setScale(1)
local m=CCArray:create()
m:addObject(CCScaleTo:create(0.15*0.8,1,2))
m:addObject(CCScaleTo:create(0.15*0.2,1,1))
local n=CCSequence:create(m)
n:setTag(101)
l:runAction(n)
if(b.numberMotion)then
g.numberUtil:removeNumberMotion(b.numberMotion)
end
b.numberMotion=g.numberUtil:numberMotion(k)
end
function showDelayDeclareCharacter(a)
if(next(a.bleedActionArray)~=nil or _FIGHTLOGIC.roleActionArray[a.hid])then
return
end
for b=1,#a.delayDeclareCharacter do
local c=table.remove(a.delayDeclareCharacter,1)
a:showDeclareCharacter(c.string,c.Num,c.type)
end
end
function showDeclareCharacter(a,b,c,d)
if(_FIGHTLOGIC.roleActionArray[a.hid]or next(a.bleedActionArray)~=nil)then
a.delayDeclareCharacter=a.delayDeclareCharacter or{}
table.insert(a.delayDeclareCharacter,{string=b,Num=c,type=d})
return
end
if(_G.type(b)=="table")then
if(b.sound)then
AudioEngine.playEffectByID(b.sound)
end
b=b.str
end
for e,f in pairs(a.declareCharacterActionArray)do
f:setSpeed(f:getSpeed()+0.25)
e:setPositionY(e:getPositionY()+30)
end
local h
if"xiandu"==b then
h=CCSprite:create("gameImage/fightImage/xiandu.png")
else
h=CCSprite:createWithSpriteFrameName(b..".png")
end
local i=a:getconvertPosition("mode_head",true);
local j=1
if(c)then
if(c<0)then
j=-1
end
local k=nil
local l=c
if(c>0)then
l="+"..c
k=numberLabel:new("nuqitisheng")
else
k=numberLabel:new("nuqijiangdi")
end
local m=h:getContentSize()
k:setText(l)
k:setPosition(ccp(m.width,m.height*0.5))
k:setAnchorPoint(ccp(0,0.5))
i.x=i.x-m.width*0.5
h:addChild(k)
local n=c<0 and{324,325}or{333,334}
for o=1,#n do
local p=g.databaseManager.effectReader:getRowById(n[o])
a:addEffect(p)
end
end
h:setZOrder(g.fightConst.MAXZORDER*2+4)
a:getParent():addChild(h)
local q=CCArray:create()
local r=config.base_up_run*0.8/config.base_up_rate
if(d==2)then
i.y=i.y-80
h:setScale(0.5)
q:addObject(CCMoveBy:create(15/60,ccp(0,80*j)))
q:addObject(CCDelayTime:create(15/60))
q:addObject(CCMoveBy:create(5/60,ccp(0,30*j)))
q:addObject(CCCallFunc:create(function()
FightUtils:checkIsSkillNeedCompleteHurt(_FIGHTLOGIC)
h:removeFromParentAndCleanup(true)
end))
h:runAction(CCSequence:create(q))
q=CCArray:create()
q:addObject(CCScaleTo:create(10/60,2))
q:addObject(CCScaleTo:create(5/60,1))
q:addObject(CCDelayTime:create(15/60))
q:addObject(CCFadeOut:create(5/60))
h:runAction(CCSequence:create(q))
else
local s=config.show_delay/1000*1.2
local t=0.2
local u=CCArray:create()
local v=0.8
u:addObject(CCScaleTo:create(t*0.8,1.8))
u:addObject(CCScaleTo:create(t*0.2,1))
u:addObject(CCDelayTime:create(s))
u:addObject(CCMoveBy:create(r*v,ccp(0,config.base_up_run*v*j)))
u:addObject(CCMoveBy:create(r*(1-v),ccp(0,config.base_up_run*j*(1-v))))
local w=CCSpawn:createWithTwoActions(CCSequence:create(u),CCSequence:createWithTwoActions(CCDelayTime:create(r/2+s+t),CCFadeOut:create(r/2)))
q:addObject(w)
q:addObject(CCCallFunc:create(function()
a.declareCharacterActionArray[h]=nil
h:removeFromParentAndCleanup(true)
FightUtils:checkIsSkillNeedCompleteHurt(_FIGHTLOGIC)
end))
local x=CCSpeed:create(CCSequence:create(q),1)
a.declareCharacterActionArray[h]=x
h:runAction(x)
end
h:setPosition(i.x,i.y+a.lifeProgressBar:getContentSize().height*0.5+20)
end
function showDeclareCharacter2(a,b,c)
local d=CCSprite:create("gameImage/fightImage/shanghaijiacheng.png")
local e=CCSprite:create("gameImage/fightImage/bei.png")
local f=a:getconvertPosition("mode_head",true);
local h=1
local i=b
local j=numberLabel:new(g.numberImageConst.FIGHT_ZHILIAO)
j:setText(i)
local k=d:getContentSize()
j:setText(i)
local l=j:getContentSize()
j:setPosition(ccp(k.width,k.height*0.5))
j:setAnchorPoint(ccp(0,0.5))
f.x=f.x-k.width*0.5
d:addChild(j)
e:setPosition(ccp(k.width+l.width,k.height*0.5))
e:setAnchorPoint(ccp(0,0.5))
d:addChild(e)
d:setZOrder(g.fightConst.MAXZORDER*2+4)
a:getParent():addChild(d)
d:setScale(0.5)
d:setOpacity(0)
local m=CCArray:create()
m:addObject(CCScaleTo:create(10/60,1.5))
m:addObject(CCScaleTo:create(7/60,1))
m:addObject(CCDelayTime:create(30/60))
m:addObject(CCMoveBy:create(16/60,ccp(0,10)))
d:runAction(CCSpeed:create(CCSequence:create(m),c or 1))
d:runAction(CCSpeed:create(CCMoveBy:create(17/60,ccp(0,50)),c or 1))
local n=CCArray:create()
n:addObject(CCFadeIn:create(10/60))
n:addObject(CCDelayTime:create(47/60))
n:addObject(CCFadeOut:create(16/60))
n:addObject(CCCallFunc:create(function()
d:removeFromParentAndCleanup(true)
end))
d:runAction(CCSpeed:create(CCSequence:create(n),c or 1))
d:setPosition(f.x,f.y+a.lifeProgressBar:getContentSize().height*0.5+20)
local o=b<0 and{324,325}or{333,334}
for p=1,#o do
local q=g.databaseManager.effectReader:getRowById(o[p])
a:addEffect(q)
end
end
function showPopdialog(a,b)
local c=g.resPathConst.PublicSource.."bg/public_bg_popdialog1.png"
if(b.pop_type==2)then
c=g.resPathConst.PublicSource.."bg/public_bg_popdialog2.png"
end
local d=CCSprite:create(c)
local e=d:getContentSize()
local f=CCLabelTTF:create(b.pop_dialog_1_text,"",26)
f:setColor(ccc3(0,0,0))
local h=b["pop_dialog_1_duration"]/1000
f:setPosition(e.width*0.5,e.height*0.5)
if(b.pop_type==1)then
d:setAnchorPoint(ccp(57/e.width,0))
else
d:setAnchorPoint(ccp(14/e.width,0))
f:setPosition(e.width*0.5,e.height*0.5+13)
end
if(a.teamId~=g.fightConst.FTT_SELF)then
f:setScaleX(-1)
end
d:addChild(f)
d:setZOrder(g.fightConst.MAXZORDER*2+4)
local i=a:getconvertPosition("mode_head");
d:setPosition(i.x+20,i.y)
a:addChild(d)
local j=CCArray:create()
j:addObject(CCDelayTime:create(h))
j:addObject(CCCallFunc:create(function()d:removeFromParentAndCleanup(true)end))
d:runAction(CCSequence:create(j))
end
function updataProgressBar(a,b,c,d)
c=c>100 and 100 or c
if(b=="lifeProgressBar")then
a[b]:stopAllActions()
a.lifeProgressBar2:stopAllActions()
if(not a.barLabel and ISFIGHTDEBUG)then
a.barLabel=CCLabelTTF:create("","",20)
a.barLabel:setColor(ccc3(0,255,0))
local e=a:getconvertPosition("mode_head");
a.barLabel:setPosition(e.x,e.y+15)
a:addChild(a.barLabel)
a.barLabel:setZOrder(10)
if(a.teamId==g.fightConst.FTT_ENEMY)then
a.barLabel:setScaleX(-1)
end
end
local f=ISFIGHTDEBUG and a.barLabel:setString(a.health)
local h=a[b]:getPercentage()
a.lifeProgressBar2:runAction(CCProgressFromTo:create(math.abs(h-c)/140,h,c))
a[b]:runAction(CCProgressFromTo:create(math.abs(h-c)/200,h,c))
if(a.teamId==g.fightConst.FTT_SELF)then
sendNotification(g.fightNote.FN_REFREHESKILLPOWER,{type=1,id=a.hid})
end
elseif(b=="skillGoldProgressBar")then
a[b]:stopAllActions()
if a.rage_gold_base>0 then
if(not a.skillGoldBarLabel and ISFIGHTDEBUG)then
a.skillGoldBarLabel=CCLabelTTF:create("","",20)
a.skillGoldBarLabel:setColor(ccc3(0,255,0))
local i=a:getconvertPosition("mode_head");
a.skillGoldBarLabel:setPosition(i.x,i.y-15)
a:addChild(a.skillGoldBarLabel)
a.skillGoldBarLabel:setZOrder(10)
if(a.teamId==g.fightConst.FTT_ENEMY)then
a.skillGoldBarLabel:setScaleX(-1)
end
end
local j=ISFIGHTDEBUG and a.skillGoldBarLabel:setString(string.format("--%s--",a.SkillGoldPower))
local k=a[b]:getPercentage()
a[b]:runAction(CCProgressFromTo:create(math.abs(k-c)/a.rage_gold_base,k,c))
if(a.teamId==g.fightConst.FTT_SELF)then
sendNotification(g.fightNote.FN_REFREHESKILLPOWER,{type=3,id=a.hid})
end
else
a[b]:setPercentage(0)
end
elseif(b=="skillGildedEnergyBar")then
a[b]:stopAllActions()
if a.maxGildedEnergy>0 then
a:checkGildedEnergy()
if(not a.skillGildedEnergyBarLabel and ISFIGHTDEBUG)then
a.skillGildedEnergyBarLabel=CCLabelTTF:create("","",20)
a.skillGildedEnergyBarLabel:setColor(ccc3(0,255,0))
local l=a:getconvertPosition("mode_head");
a.skillGildedEnergyBarLabel:setPosition(l.x,l.y-30)
a:addChild(a.skillGildedEnergyBarLabel)
a.skillGildedEnergyBarLabel:setZOrder(10)
if(a.teamId==g.fightConst.FTT_ENEMY)then
a.skillGildedEnergyBarLabel:setScaleX(-1)
end
end
local m=ISFIGHTDEBUG and a.skillGildedEnergyBarLabel:setString(string.format("--%s--%s--",a.curGildedEnergy,a.maxGildedEnergy))
local n=a[b]:getPercentage()
a[b]:runAction(CCProgressFromTo:create(math.abs(n-c)/a.maxGildedEnergy,n,c))
if(a.teamId==g.fightConst.FTT_SELF)then
sendNotification(g.fightNote.FN_REFREHESKILLPOWER,{type=4,id=a.hid})
end
else
a[b]:setPercentage(0)
end
else
a[b]:stopAllActions()
if(not a.skillBarLabel and ISFIGHTDEBUG)then
a.skillBarLabel=CCLabelTTF:create("","",20)
a.skillBarLabel:setColor(ccc3(0,255,0))
local o=a:getconvertPosition("mode_head");
a.skillBarLabel:setPosition(o.x,o.y)
a:addChild(a.skillBarLabel)
a.skillBarLabel:setZOrder(10)
if(a.teamId==g.fightConst.FTT_ENEMY)then
a.skillBarLabel:setScaleX(-1)
end
end
local p=ISFIGHTDEBUG and a.skillBarLabel:setString(string.format("%s/%s--%s--%s",a.SkillPower,a.rage_base,a.realAngry_atk.id,a.realAngry_atk.record.name))
local q=a[b]:getPercentage()
a[b]:runAction(CCProgressFromTo:create(math.abs(q-c)/200,q,c))
if(a.teamId==g.fightConst.FTT_SELF)then
sendNotification(g.fightNote.FN_REFREHESKILLPOWER,{type=2,id=a.hid})
end
end
if(not d)then
a.barNode:stopAllActions()
a.barNode:setOpacity(255)
local r=CCArray:create()
r:addObject(CCDelayTime:create(config.show_hp_time/1000))
r:addObject(CCFadeOut:create(0.1))
local s=CCSequence:create(r)
a.barNode:runAction(s)
end
end
function moveWithGravity(a,b,c,d,e)
e=e and-e
if(a:getActionByTag(11))then
a.speed=a.speed+b
a.moveWithGravityCallfun=d
a.gravity=e or-5000
return
end
if(b.x==0 and b.y==0)then
d()
return
end
local f=30
local g=-100
local h=nil
local i=3
a.startTime=CCDirector:getCurrentTime()
h=CCRepeatForever:create(CCSequence:createWithTwoActions(CCDelayTime:create(1.0/f),CCCallFunc:create(function()
local b=CCDirector:getCurrentTime()
local d=b-a.startTime
d=d>0.1 and 0.1 or d
a.startTime=b
if(d==0)then
return
end
d=d*CCDirector:sharedDirector():getScheduler():getTimeScale()
local e=ccp(a:getPositionX(),a:getPositionY())
e.x=e.x+a.speed.x*d
e.y=e.y+a.speed.y*d
local f=e.y>c.minY and 1 or 100
g=a.speed.x*g<0 and g or g*-1
a.speed.x=a.speed.x*(a.speed.x+g*f*d)>0 and a.speed.x+g*f*d or 0
a.speed.y=(e.y~=c.minY or a.speed.y~=0)and a.speed.y+a.gravity*d or 0
if(e.x<c.minX)then
e.x=c.minX
a.speed.x=a.speed.x*-0.25
if(a.currentMoveName~="FLY")then
a:playArmature("FLY")
end
end
if(e.x>c.maxX)then
e.x=c.maxX
a.speed.x=a.speed.x*-0.25
if(a.currentMoveName~="FLY")then
a:playArmature("FLY")
end
end
if(e.y>800)then
e.y=800
a.speed.y=0
end
if(e.y<c.minY)then
a.speed.y=a.speed.y*-0.35
if(math.abs(a.speed.y)<400 or i<=0)then
a.speed.y=0
end
i=i-1
if((math.abs(a.speed.y)>400 or a.currentMoveName=="FLY")and a.currentMoveName~="FALL")then
a:playArmature("FALL")
end
e.y=c.minY
end
a:setPosition(e)
if(a.speed.y==0 and a.speed.x==0 and e.y==c.minY)then
a:stopActionByTag(11)
a.moveWithGravityCallfun()
end
end)))
a.speed=fightPoint(0,0)
a.speed=a.speed+b
a.moveWithGravityCallfun=d
a.gravity=e or-5000
h:setTag(11)
a:runAction(h)
end
function revive(a)
a:setVisible(true)
a.delayDeclareCharacter={}
a.motionArmature:stopAllActions()
if(a.motionArmature)then
a.motionArmature:runAction(CCFadeIn:create(0.15))
end
end
function playArmature(a,b)a.currentMotionName=b super.playArmature(a,b)end
function freezeActions(a)super.freezeActions(a)end
function unFreezeActions(a)
if(not a:checkBuffStates("is_freezing"))then
super.unFreezeActions(a)
end
end
function changeMotionArmatureSC(a)
local b=460/720
if a.data then
if a.data.is_scale then
b=400/720
end
a.motionArmature:setScale(b)
end
end end)
_R("game/sprite/SpineSprite",function()return function(...) module(...,_SU"BaseUI",_PS)
jsonPath=nil
atlasPath=nil
scale=1
trackIndex=0
animation=nil
animationNum=0
animationArr=nil
curAnimation=nil
curAnimationLoop=true
timeScale=1
modelId=nil
isPlaceholder=false
local DZJShader=require("game.battle.fight.shaders")
local shaderMap={"DZJ_ShaderNormal_frag","DZJ_StoneShader_frag","DZJ_IceShader_frag","DZJ_VanishShader_frag","DZJ_Invisible_frag","DZJ_BanishShader_frag","DZJ_PoisonShader_frag","DZJ_ChangeColorShader_frag"}
local _warnedSpineKeys={}
local function _isAnimValid(a)
if a==nil then
return false
end
if tolua and tolua.isnull then
local b,c=pcall(tolua.isnull,a)
if b and c then
return false
end
end
return true
end
local function _warnOnce(a,b)
if _warnedSpineKeys[a]then
return
end
_warnedSpineKeys[a]=true
if Logger and Logger.showWarning then
Logger.showWarning(b)
elseif print then
print("[WARN][SpineSprite] "..tostring(b))
end
end
local function _zeroPoint()
if ccp then
return ccp(0,0)
end
return{x=0,y=0}
end
local function _zeroSize()
if CCSizeMake then
return CCSizeMake(0,0)
end
if CCSize then
return CCSize(0,0)
end
return{width=0,height=0}
end
local function _deferCallback(a,b)
if type(b)~="function"then
return
end
if g and g.timerManager and g.timerManager.addTimer then
local c
c=g.timerManager:addTimer(1/60,nil,function()
if c and g and g.timerManager and g.timerManager.removeTimer then
pcall(g.timerManager.removeTimer,g.timerManager,c)
end
if a and tolua and tolua.isnull then
local d,e=pcall(tolua.isnull,a)
if d and e then
return
end
end
if a and a._isDisposed then
return
end
pcall(b)
end,1)
else
pcall(b)
end
end
function ctor(a,b,c,d)
a.jsonPath=tostring(b or"")
a.atlasPath=tostring(c or"")
a.scale=d or 1
a.animationArr={}
a._animLowerMap={}
a.animationNum=0
a.trackEntry=nil
a.isPlaceholder=false
a._modelRetained=false
a._placeholderEndFired=false
if b==nil or a.jsonPath==""or c==nil or a.atlasPath==""then
_warnOnce("empty_path:"..a.jsonPath..":"..a.atlasPath,
string.format("SpineSprite素材内容为空 (json='%s', atlas='%s') — 使用安全占位节点",a.jsonPath,a.atlasPath))
a.modelId=string.format("%s_%s",a.jsonPath,a.atlasPath)
if spine and spine.SpineLuaAnimation and spine.SpineLuaAnimation.createFromCache then
a.animation=spine.SpineLuaAnimation:createFromCache("")
end
a.isPlaceholder=true
if _isAnimValid(a.animation)then
a:addNode(a.animation)
end
return
end
a.modelId=string.format("%s_%s",a.jsonPath,a.atlasPath)
if spine and spine.SpineLuaAnimation then
if not spine.SpineLuaAnimation:hasSkeletonData(a.modelId)then
spine.SpineLuaAnimation:setSkeletonDataToCache(a.modelId,a.jsonPath,a.atlasPath,a.scale)
end
a.animation=spine.SpineLuaAnimation:createFromCache(a.modelId)
end
a:_cacheModelId()
if _isAnimValid(a.animation)and a.animation.getAnimationCount then
a.animationNum=tonumber(a.animation:getAnimationCount())or 0
else
a.animationNum=0
end
for e=1,a.animationNum do
local f=a.animation:getAnimationName(e-1)
if type(f)=="string"and f~=""then
table.insert(a.animationArr,f)
local g=string.lower(f)
if a._animLowerMap[g]==nil then
a._animLowerMap[g]=f
end
end
end
a.isPlaceholder=(not _isAnimValid(a.animation))or(a.animationNum<=0)
if not a.isPlaceholder then
a:setTimeScale(2)
else
a.timeScale=2
end
if _isAnimValid(a.animation)then
a:addNode(a.animation)
end
end
function _resolveAnimationName(a,b)
if type(b)~="string"or b==""then
return b
end
if a.animationArr then
for c=1,#a.animationArr do
if a.animationArr[c]==b then
return b
end
end
end
if a._animLowerMap then
local d=a._animLowerMap[string.lower(b)]
if d~=nil then
return d
end
end
return b
end
function setFlipX(a,b)
if not _isAnimValid(a.animation)then
return
end
local c=tonumber(a.animation:getScaleX())or 1
if b then
if c>0 then
a.animation:setScaleX(-1*c)
end
else
if c<0 then
a.animation:setScaleX(-1*c)
else
a.animation:setScaleX(c)
end
end
end
function setColor(a,b)
if not _isAnimValid(a.animation)or b==nil then
return
end
a.animation:setColor(b)
end
function _cacheModelId(a)
if a.modelId and g and g.spineSpriteManager and g.spineSpriteManager.retainModelId then
a._modelRetained=true
g.spineSpriteManager:retainModelId(a.modelId)
end
end
function getOriginPosition(a)
if not _isAnimValid(a.animation)or a.isPlaceholder then
return _zeroPoint()
end
a.animation:update(0)
local b=a.animation:boundingBox()
if type(b)=="table"then
if type(b.origin)=="table"then
return b.origin
end
local c=tonumber(b.x)or 0
local d=tonumber(b.y)or 0
if ccp then
return ccp(c,d)
end
return{x=c,y=d}
end
return _zeroPoint()
end
_B(_M,"getContentSize",266)
function getSize(a)
if not _isAnimValid(a.animation)or a.isPlaceholder then
return _zeroSize()
end
a.animation:update(0)
local b=a.animation:boundingBox()
if type(b)=="table"then
if type(b.size)=="table"then
return b.size
end
local c=tonumber(b.width)or 0
local d=tonumber(b.height)or 0
if CCSizeMake then
return CCSizeMake(c,d)
end
if CCSize then
return CCSize(c,d)
end
return{width=c,height=d}
end
return _zeroSize()
end
function setTimeScale(a,b)
if not _isAnimValid(a.animation)then
return
end
local c=b or 1
if a.timeScale~=c then
a.timeScale=c
a.animation:setTimeScale(c)
end
end
function getAnimationName(a,b)
if not _isAnimValid(a.animation)then
return nil
end
return a.animation
end
function addAnimation(a,b,c,d)
if not _isAnimValid(a.animation)or a.isPlaceholder or(a.animationNum or 0)<=0 then
return
end
if type(b)~="string"or b==""then
return
end
a.trackIndex=d or 0
local e=a:_resolveAnimationName(b)
a.animation:addAnimation(a.trackIndex,e,c or false)
end
function setMix(a,b,c,d)
if not _isAnimValid(a.animation)or a.isPlaceholder or(a.animationNum or 0)<=0 then
return
end
if type(b)~="string"or b==""or type(c)~="string"or c==""then
return
end
a.animation:setMix(a:_resolveAnimationName(b),a:_resolveAnimationName(c),d or 0)
end
function setAnchorPoint(a,b)
if not _isAnimValid(a.animation)or b==nil then
return
end
local c=a:getSize()
local d=a:getOriginPosition()
local e=-(d.x or 0)-(c.width or 0)*(b.x or 0)
local f=-(d.y or 0)-(c.height or 0)*(b.y or 0)
a.animation:setPosition(ccp(e,f))
end
function playAnimation(a,b,c,d)
if not _isAnimValid(a.animation)then
_warnOnce("removed:"..tostring(a.jsonPath),"playAnimation::模型已经被移除了: "..tostring(a.jsonPath))
a.trackEntry=nil
return nil
end
if type(b)~="string"or b==""then
a.trackEntry=nil
return nil
end
a.trackIndex=d or 0
local e=c
if e==nil then e=true end
if a.isPlaceholder or(a.animationNum or 0)<=0 then
a.curAnimation=b
a.curAnimationLoop=e
a.trackEntry=nil
a._placeholderEndFired=false
_warnOnce(
"placeholder:"..tostring(a.modelId)..":"..tostring(b),
string.format("%s 处于占位节点状态(0 animations)，跳过动作：%s",tostring(a.jsonPath),tostring(b))
)
return nil
end
local f=a:_resolveAnimationName(b)
if a.curAnimation~=b or a.curAnimationLoop~=e or e==false then
a.curAnimation=b
a.curAnimationLoop=e
a._placeholderEndFired=false
a.trackEntry=a.animation:setAnimation(a.trackIndex,f,e)
if a.trackEntry==nil then
_warnOnce(
"missing_anim:"..tostring(a.modelId)..":"..tostring(b),
tostring(a.jsonPath).."没有找到对应的动作名称："..tostring(b)
)
end
end
return a.trackEntry
end
function clearCurAnimation(a)a.curAnimation=nil end
function addEventListener(a,b,c)
if not _isAnimValid(a.animation)or type(c)~="function"then
return
end
local d=g and g.spineEventConst
if not d then
return
end
if a.isPlaceholder or(a.animationNum or 0)<=0 or a.trackEntry==nil then
if not a._placeholderEndFired then
if b==d.END_EVENT then
a._placeholderEndFired=true
local e=a.trackIndex or 0
_deferCallback(a,function()c(e)end)
elseif b==d.COMPLETE_EVENT and a.curAnimationLoop==false then
a._placeholderEndFired=true
local f=a.trackIndex or 0
_deferCallback(a,function()c(f,1)end)
end
end
return
end
if b==d.START_EVENT then
a.animation:setLuaStartListener(a.trackEntry,c)
elseif b==d.END_EVENT then
a.animation:setLuaEndListener(a.trackEntry,c)
elseif b==d.COMPLETE_EVENT then
a.animation:setLuaCompleteListener(a.trackEntry,c)
elseif b==d.FRAME_EVENT then
a.animation:setLuaEventListener(a.trackEntry,c)
end
end
_B(_M,"removeEventListener",2,"createInstance",239)
function dispose(a)
a._isDisposed=true
if a._modelRetained and a.modelId and g and g.spineSpriteManager and g.spineSpriteManager.releaseModelId then
a._modelRetained=false
g.spineSpriteManager:releaseModelId(a.modelId)
end
super.dispose(a)
end
_B(_M,"gotoAndPlay",36,"gotoAndStop",36,"stop",2)
function pause(a)
if _isAnimValid(a.animation)then
a.animation:clearTracks()
end
end
function resume(a)
if not _isAnimValid(a.animation)or a.isPlaceholder or(a.animationNum or 0)<=0 then
return
end
if type(a.curAnimation)~="string"or a.curAnimation==""then
return
end
a.trackEntry=a.animation:setAnimation(
a.trackIndex or 0,
a:_resolveAnimationName(a.curAnimation),
a.curAnimationLoop)
end
_B(_M,"getCurrentFrame",2,"getTotalFrames",2,"getFrameObject",36)
function setGray(a,b)
local c=b
if b==nil then c=1 end
if _isAnimValid(a.animation)and g and g.util and g.util.grayShaderWithNode then
g.util:grayShaderWithNode(a.animation,c)
end
end
function setShader(a,b)
if b and shaderMap[b]and _isAnimValid(a.animation)and a.animation.setShaderWithVertexShaderByteArray then
a.animation:setShaderWithVertexShaderByteArray(DZJShader.DZJ_Shader_vert,DZJShader[shaderMap[b]])
end
end end end,true)
_R("game/sprite/TemplateSprite",function(...) module(...,seeall("game.sprite.EffectSprite"),_PS)isRoleModel=true
function ctor(a,b)
super.ctor(a,b)
a.uid=b.uid
a.heroTag=1
a.isRun=false
a.isGoOnWalk=false
a.m_speed=200
a:init(b)
end
function init(a,b)a:showUserName(b.name)a:normal()end
_B(_M,"normal",816)
function showUserName(a,b)
a.label=Label:create()
a.label:setAnchorPoint(CCPoint(.5,.5));
a.label:setPosition(ccp(60,120))
a.label:setZOrder(3)
a.label:setFontSize(30)
a.label:setText(b)
a:addChild(a.label)
end
function walkHeroToPos(a,b,c)
if not a.isGoOnWalk then
a.isGoOnWalk=true
a:playArmature(g.fightConst.MOVE_)
end
if a.isRun then
a:stopActionByTag(1)
end
local d=ccp(a:getPositionX(),a:getPositionY());
local e=ccpSub(b,d);
local f=ccpDistance(b,d);
local h=math.abs(f)/a.m_speed;
local function i(b)
a.isGoOnWalk=false;
a.isRun=false;
if c then
c()
end
a:playArmature(g.fightConst.STAND_)
end
local j=CCCallFuncN:create(i);
local k=CCMoveBy:create(h,e);
local l=CCSequence:createWithTwoActions(k,j);
l:setTag(a.heroTag)
a:runAction(l)
a.isRun=true
if e.x>0 then
a:setScaleX(1)
a.label:setScaleX(1)
else
a:setScaleX(-1)
a.label:setScaleX(-1)
end
end
function stopAllAction(a)
a:stopAllActions()
a.isGoOnWalk=false
a.isRun=false
a:playArmature(g.fightConst.STAND_)
end
_B(_M,"checkHeroPos",7964)
function dispose(a)
super.dispose(a)
a:stopAllAction()
a.uid=nil
a.heroTag=nil
a.isRun=nil
a.isGoOnWalk=nil
a.m_speed=nil
a.m_checkRect=nil
end end)
_R("game/sprite/UserRoleSprite",function(...) module(...,seeall("game.sprite.EffectSprite"),_PS)isRoleModel=true
function ctor(a,b)
a.m_speed=200
super.ctor(a,b)
a:normal()
end
_B(_M,"normal",816,"dispose",964)
function setCheckRect(a,b)a.m_checkRect=b end
function walkHeroToPos(a,b,c)
if not a.isGoOnWalk then
a.isGoOnWalk=true
a:playArmature(g.fightConst.MOVE_)
end
if a.isRun then
a:stopActionByTag(722)
end
local d=ccp(a:getPositionX(),a:getPositionY());
local e=a:checkHeroPos(a.m_checkRect,b);
local f=ccpSub(e,d);
local h=ccpDistance(e,d);
local i=math.abs(h)/a.m_speed;
local function j(b)
a.isGoOnWalk=false;
a.isRun=false;
if c then
c()
end
a:playArmature(g.fightConst.STAND_)
end
local k=CCCallFuncN:create(j);
local l=CCMoveBy:create(i,f);
local m=CCSequence:createWithTwoActions(l,k);
m:setTag(722)
a:runAction(m)
a.isRun=true
if f.x>0 then
a:setScaleX(1)
if a.panel then a.panel:setScaleX(1)end
else
a:setScaleX(-1)
if a.panel then a.panel:setScaleX(-1)end
end
end
_B(_M,"setMoveBackFun",36)
function sendChangePosition(a)a.moveFun(a:getPositionX(),a:getPositionY())end
_B(_M,"checkHeroPos",7964,"setDirection",707) end)
_R("game/sprite/spineSprite/BaseLihuiSpineSprite",function(...) module(...,seeall("game.sprite.spineSprite.HeroSpineSprite"),_PS)
function _groupSpineBaseInfo(a,b)
local c=g.databaseManager.spineReader:getRowById(b)
local d={}
d.id=c.id
d.json=string.format("%slihui/%s.json",g.resPathConst.SpineRes,c.json)
d.atlas=string.format("%slihui/%s.atlas",g.resPathConst.SpineRes,c.atlas)
d.scale=c.scale
d.effect=c.effect
d.autio=c.autio
return d
end end)
_R("game/sprite/spineSprite/EffectSpineSprite",function(...) module(...,seeall("game.sprite.SpineSprite"),_PS)
function ctor(a,b,c,d)
a._info={}
a._info.json=string.format("%seffect/%s.json",g.resPathConst.SpineRes,b)
a._info.atlas=string.format("%seffect/%s.atlas",g.resPathConst.SpineRes,c)
super.ctor(a,a._info.json,a._info.atlas,d or 1)
end end)
_R("game/sprite/spineSprite/HeroEffectSpineSprite",function()return function(...)
module(...,seeall("ui.BaseUI"),package.seeall)
function setData(self,id,motionEndCb,loadResFunc)self._loadResFunc=loadResFunc self._motionEndCb=motionEndCb
local reader=g.databaseManager and g.databaseManager.spineEffectReader local info=reader and reader:getRowById(id)or nil
if type(info)~="table"then if self._motionEndCb then self._motionEndCb()end return false end if info.effect_id then
self:_addArmatureEffect(info.effect_id)return false end self:_addSpineEffect(info)return true end
function _addSpineEffect(self,info)self._spine=g.spineSpriteManager:getEffectSprite(info["json_name"],info["atlas_name"])
local scale=info["scale"]self:setScaleX(scale[1]or 1)self:setScaleY(scale[2]or 1)self._spine:playAnimation(info["effect_name"])
if#info["anchor_offset"]==2 then self._spine:setAnchorPoint(ccp(info["anchor_offset"][1],info["anchor_offset"][2]))
end local f=1 if info["flip"]~=1 then self._spine:setFlipX(true)f=-1 end local pos=ccp((info["offset"][1]or 0)*f,info["offset"][2]or 0)
self._spine:setPosition(pos)local alpha=info["opacity"]or 1 self:setOpacity(alpha)self:addChild(self._spine,info["layer"]or 1)
self.layer=info["layer"]or 1 self._spine:addEventListener(g.spineEventConst.END_EVENT,function(index)if self._motionEndCb then
self._motionEndCb()end end)end
function setFlipX(self,bool)local scale=1 if bool then scale=-1 end if self._effectSprite then if self._eScale then
scale=self._eScale*scale end self._effectSprite:setScaleX(scale)else if self._spine then self._spine:setFlipX(bool)end
end end function _addArmatureEffect(self,id)local effectReader=g.databaseManager and g.databaseManager.effectReader
local effectInfo=effectReader and effectReader:getRowById(id)or nil if type(effectInfo)~="table"then if self._motionEndCb then
self._motionEndCb()end return end local name=effectInfo.effect local data={}data.type=g.modelConst.MT_NORMALEFFECT
data.path="MagicEffect/"data.motion_id=name self._loadResFunc(data.path..data.motion_id)local effectSprite=g.actionDisplayManager:creatActionSprite(data)
self._effectSprite=effectSprite effectSprite:setTag(10)effectSprite.motionArmature:getAnimation():setMovementEventCallFunc(function(armature,movementType,movementID)
if(movementType>0)then self:_clearEffectSprite()if self._motionEndCb then self._motionEndCb()end end end)
if self._eScale then effectSprite:setScale(self._eScale)end self:addNode(effectSprite)local offset=type(effectInfo.offset)=="table"and effectInfo.offset or{}
local pos=ccp(offset[1]or 0,offset[2]or 0)effectSprite:setPosition(pos)effectSprite:playArmatureWithIndex(0)
self.layer=effectInfo.layer or 1 end
function createInstance(self)return Layout:create()end
function _clearSpine(self)if self._spine then self._spine:dispose()if self._spine:getParent()then self._spine:removeFromParentAndCleanup(true)
end self._spine=nil end end function _clearEffectSprite(self)if self._effectSprite then if self._effectSprite:getParent()then
self._effectSprite:removeFromParentAndCleanup(true)end self._effectSprite=nil end end
function dispose(self)self:_clearEffectSprite()self:_clearSpine()super.dispose(self)end
end end,true)
_R("game/sprite/spineSprite/HeroLihuiSpineSprite",function()return function(...) module(...,seeall"game.sprite.spineSprite.HeroSpineSprite",_PS)
function _setSpineOrder(a,b)if a:getAnimationName()then a:getAnimationName():setZOrder(b or 100)end end
function _setEffectOrder(a,b,c)if a.EffectSprite and a.EffectSprite[b]then a.EffectSprite[b]:setZOrder(c)end end
function dispose(a)a:_delEffect()super.dispose(a)end
if not _patchedCrash4HeroLihuiSpineV12 then _patchedCrash4HeroLihuiSpineV12=true local function c(a,b)if type(a)~="function"then return end if type(_G.fightPerformWithDelay)=="function"then _G.fightPerformWithDelay(a,b)elseif g and g.timerManager and g.timerManager.addTimer then local c c=g.timerManager:addTimer(b or(2/60),nil,function()if c and g and g.timerManager then pcall(g.timerManager.removeTimer,g.timerManager,c)end pcall(a)end,1)else pcall(a)end end function _groupSpineBaseInfo(a,b)local c=b and g.databaseManager.spineReader:getRowById(b)or nil if not c then return{id=b or 0,json="",atlas="",scale={.097,.09},effect={},autio={}}end return{id=c.id,json=string.format("%slihui/%s.json",g.resPathConst.SpineRes,tostring(c.json or"")),atlas=string.format("%slihui/%s.atlas",g.resPathConst.SpineRes,tostring(c.atlas or"")),scale=c.scale or{.097,.09},effect=c.effect or{},autio=c.autio}end function _addEffectByTb(a,b,d,e)a.EffectSprite={}a._endCall=d a._endCallTriggered=false if e then AudioEngine.playEffectByID(e)end if d and _G.type(d)=="function"then c(function()if not a._endCallTriggered then a._endCallTriggered=true d()end end,2/60)end end function _playEffect(a,b,d,e,f)if e and not tolua.isnull(a)then local g=a:getAnimationName()if g and not tolua.isnull(g)then g:setVisible(true)end a:playAnimation(e,f)end if not a._endCallTriggered and a._endCall then a._endCallTriggered=true local h=a._endCall c(function()if h then h()end end,1/60)end end function _delEffect(a)local b=a.EffectSprite a.EffectSprite=nil if type(b)=="table"then for c,d in pairs(b)do if d then pcall(d.dispose,d)if not tolua.isnull(d)and d.getParent and d:getParent()then d:removeFromParentAndCleanup(true)end end end end end end if not _patchedV1192_6_HeroLihuiSpineSprite then _patchedV1192_6_HeroLihuiSpineSprite=true local b,c,d,e,f,h,a=_G.type,_G.tonumber,_G.tostring,_G.pairs,_G.ipairs,_G.next,_G.pcall if _G.__patchSpineSpriteClassV1192_6 then a(_G.__patchSpineSpriteClassV1192_6)end end end end,true)
_R("game/sprite/spineSprite/HeroSpineSprite",function()return function(...) module(...,seeall"game.sprite.SpineSprite",_PS)HeroEffectSpineSprite=require"game.sprite.spineSprite.HeroEffectSpineSprite"
function ctor(a,b)a._info=a:_groupSpineBaseInfo(b)super.ctor(a,a._info.json,a._info.atlas,1)a.animation:setScaleX(a._info.scale[1]or.097)a.animation:setScaleY(a._info.scale[2]or.09)a._eScale=1 a._spineEffectMap={}a._effectResMap={}end
function setAllScale(a,b,c)a:setScale(b)a._eScale=c end
function playAnimation(a,b,c,d,e)super.playAnimation(a,b,c,d)if e then return end a:addEventListener(g.spineEventConst.COMPLETE_EVENT,function(b,c)if a._completeCb then a._completeCb()end end)a:addEventListener(g.spineEventConst.FRAME_EVENT,function(b,c)a:eventHandler(b,c)end)end
function setCompleteCb(a,b)a._completeCb=b end
function eventHandler(a,b,c)local d=c.eventData local e=d.name local f="@EFFECT_"if string.find(e,f)==1 then local g=string.gsub(e,f,"")g=tonumber(g)a:_addEffect(a:_getEffectByIndex(g))end end
_B(_M,"_addEffect",598)
function setFlipX(a,b)a._isFlipX=b super.setFlipX(a,b)a:_setEffectFlipX()end
function _setEffectFlipX(a)for b in pairs(a._spineEffectMap)do b:setFlipX(a._isFlipX)end end
function _disposeEffect(a,b)if b then b:dispose()if b:getParent()then b:removeFromParentAndCleanup(true)end b=nil end end
function _getEffectByIndex(a,b)local c=a._info.effect[b]if not c then end return c[1]end
function _groupSpineBaseInfo(a,b)local c=g.databaseManager.spineReader:getRowById(b)local d={}d.id=c.id d.json=string.format("%shero/%s.json",g.resPathConst.SpineRes,c.json)d.atlas=string.format("%shero/%s.atlas",g.resPathConst.SpineRes,c.atlas)d.scale=c.scale d.effect=c.effect d.autio=c.autio return d end
function dispose(a)for b in pairs(a._spineEffectMap)do a:_disposeEffect(b)end a._spineEffectMap=nil for c in pairs(a._effectResMap)do g.assetManager:removeRes(c)end super.dispose(a)end
if not _G.__ensureCrash4LoadingToTownUafGuardsV12 then pcall(require,"core.BaseProxy")end if _G.__ensureCrash4LoadingToTownUafGuardsV12 then pcall(_G.__ensureCrash4LoadingToTownUafGuardsV12)end if not _patchedCrash4HeroSpineV12 then _patchedCrash4HeroSpineV12=true function _groupSpineBaseInfo(a,b)local c=b and g.databaseManager.spineReader:getRowById(b)or nil if not c then return{id=b or 0,json="",atlas="",scale={.097,.09},effect={},autio={}}end return{id=c.id,json=string.format("%shero/%s.json",g.resPathConst.SpineRes,tostring(c.json or"")),atlas=string.format("%shero/%s.atlas",g.resPathConst.SpineRes,tostring(c.atlas or"")),scale=c.scale or{.097,.09},effect=c.effect or{},autio=c.autio}end function ctor(a,b)if _G.__ensureCrash4LoadingToTownUafGuardsV12 then pcall(_G.__ensureCrash4LoadingToTownUafGuardsV12)end a._info=a:_groupSpineBaseInfo(b)super.ctor(a,a._info.json,a._info.atlas,1)if a.animation and not tolua.isnull(a.animation)then local c=a._info.scale or{}a.animation:setScaleX(c[1]or.097)a.animation:setScaleY(c[2]or.09)end a._eScale=1 a._spineEffectMap={}a._effectResMap={}end function playAnimation(a,b,c,d,e)super.playAnimation(a,b,c,d)if e then return end if not a.animation or tolua.isnull(a.animation)or a.trackEntry==nil then return end a:addEventListener(g.spineEventConst.COMPLETE_EVENT,function(b,c)if a._completeCb then a._completeCb()end end)a:addEventListener(g.spineEventConst.FRAME_EVENT,function(b,c)a:eventHandler(b,c)end)end function _disposeEffect(a,b)if b then pcall(b.dispose,b)if not tolua.isnull(b)and b.getParent and b:getParent()then b:removeFromParentAndCleanup(true)end end end function dispose(a)if type(a._spineEffectMap)=="table"then for b in pairs(a._spineEffectMap)do a:_disposeEffect(b)end end a._spineEffectMap=nil if type(a._effectResMap)=="table"then for c in pairs(a._effectResMap)do pcall(g.assetManager.removeRes,g.assetManager,c)end end a._effectResMap=nil if not tolua.isnull(a)and super and super.dispose then super.dispose(a)end end end if not _patchedV1192_6_HeroSpineSprite then _patchedV1192_6_HeroSpineSprite=true local j,k,l,m,n,o,b=_G.type,_G.tonumber,_G.tostring,_G.pairs,_G.ipairs,_G.next,_G.pcall if _G.__patchSpineSpriteClassV1192_6 then b(_G.__patchSpineSpriteClassV1192_6)end function playAnimation(a,c,d,e,f)if _G.__patchSpineSpriteClassV1192_6 then b(_G.__patchSpineSpriteClassV1192_6)end super.playAnimation(a,c,d,e)if f then return end if not a.animation or(tolua and tolua.isnull and tolua.isnull(a.animation))or a.trackEntry==nil then if d==false then a:addEventListener(g.spineEventConst.COMPLETE_EVENT,function()if a._completeCb then a._completeCb()end end)end return end a:addEventListener(g.spineEventConst.COMPLETE_EVENT,function(b,c)if a._completeCb then a._completeCb()end end)a:addEventListener(g.spineEventConst.FRAME_EVENT,function(b,c)a:eventHandler(b,c)end)end end end end,true)
_R("game/sprite/spineSprite/LihuiSpineSprite",function(...) module(...,seeall("game.sprite.spineSprite.UserRoleSpineSprite"),_PS)
BaseLihuiSpineSprite=require("game.sprite.spineSprite.BaseLihuiSpineSprite")
function getSpineSprite(a,b)return BaseLihuiSpineSprite:new(b)end
_B(_M,"createInstance",239) end)
_R("game/sprite/spineSprite/UserRoleSpineSprite",function(...) module(...,_SU"BaseUI",_PS)
function ctor(a,b)super.ctor(a)a._id=b a.bg_effect_list={}a._sp=a:getSpineSprite(b)a:addChild(a._sp)local c=g.databaseManager.spineReader:getRowById(b).lihui_bg if#c>0 then for d,e in ipairs(c)do a:addBgEffect(e)end end end
_B(_M,"addBgEffect",598)
function setColor(a,b)a._sp:setColor(b)end
function setFlipX(a,b)a._sp:setFlipX(b)if#a.bg_effect_list>0 then for c,d in ipairs(a.bg_effect_list)do d:setFlipX(b)end end end
function setAnchorPoint(a,b)a._sp:setAnchorPoint(b)end
function getSprite(a)return a._sp end
function getSpineSprite(a,b)return g.spineSpriteManager:getHeroSprite(b)end
function getSize(a)return a._sp:getSize()end
function getContentSize(a)return a._sp:getContentSize()end
function dispose(a)a.bg_effect_list={}if a._sp then a._sp:dispose()a._sp=nil end super.dispose(a)end
if not _G.__ensureCrash4LoadingToTownUafGuardsV12 then pcall(require,"core.BaseProxy")end if _G.__ensureCrash4LoadingToTownUafGuardsV12 then pcall(_G.__ensureCrash4LoadingToTownUafGuardsV12)end if not _patchedCrash4UserRoleSpineV12 then _patchedCrash4UserRoleSpineV12=true function ctor(a,b)if _G.__ensureCrash4LoadingToTownUafGuardsV12 then pcall(_G.__ensureCrash4LoadingToTownUafGuardsV12)end super.ctor(a)a._id=b a.bg_effect_list={}a._sp=a:getSpineSprite(b)if a._sp and not tolua.isnull(a._sp)then a:addChild(a._sp)end local c=b and g.databaseManager.spineReader:getRowById(b)or nil local d=c and c.lihui_bg or nil if type(d)=="table"and#d>0 then for e,f in ipairs(d)do a:addBgEffect(f)end end end function setColor(a,b)if a._sp and not tolua.isnull(a._sp)then a._sp:setColor(b)end end function setFlipX(a,b)if a._sp and not tolua.isnull(a._sp)then a._sp:setFlipX(b)end if type(a.bg_effect_list)=="table"then for c,d in ipairs(a.bg_effect_list)do if d and not tolua.isnull(d)and d.setFlipX then d:setFlipX(b)end end end end function getAnimation(a)return a._sp and a._sp.animation or nil end function setAnchorPoint(a,b)if a._sp and not tolua.isnull(a._sp)then a._sp:setAnchorPoint(b)end end function getSize(a)if a._sp and not tolua.isnull(a._sp)then return a._sp:getSize()end return CCSize(0,0)end function getContentSize(a)if a._sp and not tolua.isnull(a._sp)then return a._sp:getContentSize()end return CCSize(0,0)end function playArmature(a,b,c)if c==nil then c=true end if a._sp and not tolua.isnull(a._sp)then a._sp:playAnimation(b,c)end end end if not _patchedRecheck4UserRoleSpineV1 then _patchedRecheck4UserRoleSpineV1=true function addBgEffect(a,b)if type(b)~="string"or b==""or not(g and g.spineSpriteManager)then return end local c,d=pcall(g.spineSpriteManager.getEffectSprite,g.spineSpriteManager,b,b)if c and d and not tolua.isnull(d)then pcall(d.playAnimation,d,g.spineConst.LIHUI,true)a:addChild(d,-1)a.bg_effect_list=a.bg_effect_list or{}table.insert(a.bg_effect_list,d)end end function dispose(a)if type(a.bg_effect_list)=="table"then for b=#a.bg_effect_list,1,-1 do local c=a.bg_effect_list[b]a.bg_effect_list[b]=nil if c then pcall(c.dispose,c)if not tolua.isnull(c)and c.getParent and c:getParent()then c:removeFromParentAndCleanup(true)end end end end a.bg_effect_list={}local d=a._sp a._sp=nil if d then pcall(d.dispose,d)if not tolua.isnull(d)and d.getParent and d:getParent()then d:removeFromParentAndCleanup(true)end end if not tolua.isnull(a)and super and super.dispose then super.dispose(a)end end end end)
_R("game/struct/ListViewTitleDto",function(...) module(...,seeall("lib.Class"),_PS)IsTitleData=nil
function ctor(a)a.IsTitleData=true a.data=nil end
_B(_M,"setData",575)
function getData(a)return a.data end end)
_R("game/struct/ListViewUnfixedHeightDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",107)
function setData(a,b)
a._data=b
a._width=1
a._height=1
end
_B(_M,"getData",48)
function setCellSize(a,b,c)a._width=b a._height=c end
function setCellHeight(a,b)a._height=b end
_B(_M,"getCellHeight",52) end)
_R("game/struct/ListViewUnfixedWidthDto",function(...) module(...,seeall("game.struct.ListViewUnfixedHeightDto"),_PS)_M=getfenv(1)
function setCellWidth(a,b)a._width=b end
_B(_M,"getCellWidth",76) end)
_R("game/struct/achievement/AchievementDto",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"new",2030)
function ctor(a,b)
a.id=b
local c=nil
c=g.databaseManager.achievementReader:getRowById(b)
a.name=c.name
a.description=c.des or lang("translate_42")
a.icon=c.icon or"gameImage/icon/item/100001.png"
a.levelLimit=0
a.priority=c.arrange_priority
a.openCopyChapters=nil
a.openDialogId=nil
a.mainType=c.main_type
a.targetType=c.type
a.targetNum=c.target_num or 1
a.targetId=c.link_target_data
a.linkId=c.link_target_id
a.linkData=c.link_target_data
a.rewards=c.reward
a.score=c.score
a.foreId=tonumber(c.fore_achievement)
if a.foreId==0 then a.foreId=nil end
a.backId=c.back_achievement
a.protoId=c.proto_id
a.isShow=c.is_show
if a.isShow==0 then
a.isShow=false
else
a.isShow=true
end
a.completeNum=0
end end)
_R("game/struct/astrolabe/AstrolabeDto",function(...) module(...,seeall("lib.Class"),_PS)
id=nil
name=nil
description=nil
icon=nil
page=nil
iconPos=nil
iconType=nil
foreId=nil
backId=nil
addAttrs=nil
costStarNum=nil
costItem=nil
rewards=nil
changeHeroId=nil
newType=nil
body1=nil
body2=nil
function parseDbTable(a,b)
a.id=b.id
a.name=b.name
a.description=b.des
a.icon=b.icon
a.page=b.page
a.iconPos=b.icon_location
a.iconType=b.icon_type
a.foreId=b.fore_id
a.backId=b.back_id
a.addAttrs=b.base_attr
a.costStarNum=b.cost_destiny_star or 0
a.costItem=b.cost_star
a.changeHeroQuality=b.change_hero_quality or 0
a.rewards=b.destiny_reward
a.tips=b.tips
a.changeHeroId=b.new_hero_id
a.newType=b.new_type
a.body1=b.male_destiny_bg
a.body2=b.female_destiny_bg
a.rewardType=b.reward_type
end
function getCostNum(a)local b=a.costItem[1]return b[2]end end)
_R("game/struct/astrolabe/AstrolabePageDto",function(...) module(...,seeall("lib.Class"),_PS)
id=nil
name=nil
description=nil
skillDesc=nil
bg=nil
astrolabeIds=nil
function parseDbTable(a,b)
a.id=b.id
a.name=b.name
a.description=b.des
a.skillDesc=b.skill_des
a.icon=b.icon
a.bg=b.background_pic
a.astrolabeIds=b.destiny_ids
a._attrMajorArr=nil
a.titleImgMap=b.art_word
end
function getAllAttrListExceptTheLast(a)
if a._attrMajorArr then return a._attrMajorArr,a._attrAllArr end
local b={}
local c={}
for d=1,#a.astrolabeIds-1 do
local e=g.databaseManager.astrolabeReader:getAstrolabeDto(a.astrolabeIds[d])
if e.rewardType==5 then
a:_mergeAttrForMap(e.addAttrs,c)
elseif e.rewardType==1 then
a:_mergeAttrForMap(e.addAttrs,b)
end
end
local f={}
for h,i in pairs(c)do
f[#f+1]={h,i}
end
a._attrMajorArr=f
f={}
for j,k in pairs(b)do
f[#f+1]={j,k}
end
a._attrAllArr=f
return a._attrMajorArr,a._attrAllArr
end
_B(_M,"_mergeAttrForMap",5482) end)
_R("game/struct/celebrity/CelebrityDto",function(...) module(...,seeall("lib.Class"),_PS)
id=nil;
fore_id=nil;
hero_id=nil;
contry=nil;
des=nil;
reputation_require=nil;
strongh_id=nil;
differ_contry_challenge_reward=nil;
same_contry_challenge_reward=nil;
attribute_factor=nil;
meet_item_cost=nil;
differ_contry_meet_reward=nil;
same_contry_meet_reward=nil;
show_fc_increase=nil
function ctor(a,...)
super.ctor(a,...)
a.id=nil;
a.fore_id=nil;
a.hero_id=nil;
a.contry=nil;
a.des=nil;
a.reputation_require=nil;
a.strongh_id=nil;
a.differ_contry_challenge_reward=nil;
a.same_contry_challenge_reward=nil;
a.attribute_factor=nil;
a.meet_item_cost=nil;
a.differ_contry_meet_reward=nil;
a.same_contry_meet_reward=nil;
a.show_fc_increase=nil;
end
function parseDBtoDto(a,b)
if b==nil then return;end
a.id=b.id;
a.fore_id=b.fore_id;
a.hero_id=b.hero_id;
a.contry=b.contry;
a.des=b.des;
a.reputation_require=b.reputation_require;
a.strongh_id=b.strongh_id;
a.differ_contry_challenge_reward=b.differ_contry_challenge_reward;
a.same_contry_challenge_reward=b.same_contry_challenge_reward;
a.attribute_factor=b.attribute_factor;
a.meet_item_cost=b.meet_item_cost;
a.differ_contry_meet_reward=b.differ_contry_meet_reward;
a.same_contry_meet_reward=b.same_contry_meet_reward;
a.show_fc_increase=b.show_fc_increase;
end end)
_R("game/struct/celebrity/CelebrityInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
heroInfo=nil
celeInfo=nil
fragmentInfo=nil
copyInfo=nil
postName=nil
isOpen=nil
function getRecodeToListViewCell(a)
local b={};
b.isOpen=a.isOpen;
b.htid=a.celeInfo.hero_id;
return b;
end
function getRecodeToCeleInfoPanel(a)
local b={};
b.isOpen=a.isOpen;
b.heroInfo=a.heroInfo;
b.celeInfo=a.celeInfo;
b.fragmentInfo=a.fragmentInfo;
b.copyInfo=a.copyInfo;
b.postName=a.postName;
return b
end
function setHeroDBInfo(a)
local b=a.celeInfo.hero_id;
local c=g.databaseManager.heroReader:getInfoById(b);
if not next(c)then
Logger.showFatal(string.format("heroReader没有读到id =",b));
return nil
end
local d={}
d.name=c.name;
d.qualification=c.qualification;
d.baseAtts={}
for e=6,8 do
local f=c.base_attrs[e]or{}
d.baseAtts[e]=f[2]or 0
end
c.com_atk=c.com_atk or 40501;
local h=g.databaseManager.skillReader:getRowById(c.com_atk)
local i=h["name"]or""
local j=h["desc"]or""
d.AtkCom=i.." "..j;
c.angry_atk=c.angry_atk or 40501;
local k=g.databaseManager.skillReader:getRowById(c.angry_atk)
i=k["name"]or""
j=k["desc"]or""
d.AtkAngry=i.." "..j;
d.heroAtkType=c.hero_atk_type
a.heroInfo=d
end
function setPostInfo(a)
local b=a.celeInfo.reputation_require;
local c=g.databaseManager.postReader:getRowById(b);
if next(c)then
a.postName=c.name;
else
a.postName=lang("translate_43");
end
end
function setFragmentInfo(a)
local b=a.celeInfo.hero_id;
local c={}
local d=g.databaseManager.heroFragmentInfoReader:getFragmentRowByHeroId(b);
local e=g.databaseManager.heroReader:getRowById(b);
if not next(d)then
Logger.showFatal(string.format("item_soul表没有配hid =%s的英雄记录",hid));
end
local f=d.id;
local h=e.frag_count;
local i=g.mainData.bagData:getNumByTempId(f);
local j={}
j.fragmentTid=f or-1;
j.frag_exchange_count=h or-1;
j.fragment_count=i or 0;
a.fragmentInfo=j;
end
function setCopyInfo(a)
local b=a.celeInfo.strongh_id;
local c=a:getCopyIdByChapterId(b);
local d=g.mainData.copyData:getCopyInfoDto(c);
local e={};
e.hasTimes=d.canDefeatNum;
e.resetTimes=d.resetNum;
e.copyId=c;
e.chapterId=b;
local f=g.databaseManager.copyReader:getCopyInfoById(c)["recommendFc"];
local h=a.celeInfo.show_fc_increase;
print("plpl",d.totTimes,h,f)
e.fightCount=d.totTimes*h+f;
a.copyInfo=e;
end
_B(_M,"getCopyIdByChapterId",3748)
function addFragmentNum(a,b)a.fragmentInfo.fragment_count=a.fragmentInfo.fragment_count+b;end
function delHasTimes(a,b)
local c=g.mainData.copyData:getCopyInfoDto(a.copyInfo.copyId);
a.copyInfo.hasTimes=c.canDefeatNum;
end
function addResetTimes(a)
local b=g.mainData.copyData:getCopyInfoDto(a.copyInfo.copyId);
a.copyInfo.hasTimes=b.canDefeatNum;
a.copyInfo.resetTimes=b.resetNum;
end end)
_R("game/struct/chess/ChessBaseItemDto",function(...) module(...,seeall("lib.Class"),_PS)
gid=nil
sId=nil
id=nil
record=nil
_B(_M,"ctor",223)
function setData(a,b,c)
a.gid=c
a.sId=b.item_id
a.id=b.item_template_id
end end)
_R("game/struct/chess/ChessCopyDto",function(...) module(...,seeall("lib.Class"),_PS)
COPY_GOLD_BASENUM=1
COPY_GOLD_WINMUM=2
COPY_GOLD_STREAK_WINNUM=3
COPY_GOLD_STREAK_LOSENUM=4
COPY_GOLD_INTERESTNUM=5
GOLD_REWARD_DESC={
[COPY_GOLD_BASENUM]=lang("translate_2422"),
[COPY_GOLD_WINMUM]=lang("translate_2423"),
[COPY_GOLD_STREAK_WINNUM]=lang("translate_2424"),
[COPY_GOLD_STREAK_LOSENUM]=lang("translate_2425"),
[COPY_GOLD_INTERESTNUM]=lang("translate_2426"),
}
COPY_TYPE_SUCCESS=1
COPY_TYPE_LOSE=2
COPY_TYPE_PEACE=3
copyType=nil
repeatTimes=nil
goldReward=nil
subHp=nil
exp=nil
dropEquipData=nil
callBack=nil end)
_R("game/struct/chess/ChessGoodsDto",function(...) module(...,seeall("lib.Class"),_PS)
ChessUnionDto=_RS"chess.ChessUnionDto"
pos=nil
hid=nil
function setData(a,b)
a.pos=b.pos
a.hid=b.hid
a.record=g.databaseManager.chessHeroReader:getRowById(a.hid)
a.dbRecord=g.databaseManager.monsterReader:getRowById(a.record["monster_id1"])
end
function getMotionId(a)return a.dbRecord.motion_id end
_B(_M,"getUnionDataList",5795) end)
_R("game/struct/chess/ChessHeroDto",function(...) module(...,seeall("lib.Class"),_PS)
ChessUnionDto=_RS"chess.ChessUnionDto"
ChessEquipDto=_RS"chess.ChessItemEquipDto"
hid=nil
record=nil
pos=nil
level=nil
num=1
isBindFormation=nil
equipDataMap=nil
maxEquipNum=nil
function ctor(a)
super.ctor(a)
a.level=1
a.hid=nil
a.record=nil
a.num=1
a.pos=0
a.isBindFormation=false
a.equipDataMap={}
a.maxEquipNum=g.databaseManager.chessConfigReader:getDbByKey("hero_equip_num")
end
function setData(a,b,c)
a.pos=c
a.hid=b.hid
a.record=g.databaseManager.chessHeroReader:getRowById(a.hid)
a.level=b.level or 1
a.dbRecord=g.databaseManager.monsterReader:getRowById(a.record["monster_id"..a.level])
a:_freshEquip(b.equip)
end
function setDataById(a,b)
a.hid=b
a.record=g.databaseManager.chessHeroReader:getRowById(a.hid)
a.level=1
a.dbRecord=g.databaseManager.monsterReader:getRowById(a.record["monster_id"..a.level])
end
function _freshEquip(a,b)
if b==nil then
b={}
end
a.equipDataMap={}
for c,d in pairs(b)do
local e=tonumber(c)
local f=ChessEquipDto:new()
f:setData(d)
a:dressOnEquip(f,e)
end
end
function getMotionId(a)return a.dbRecord.motion_id end
function getLevelId(a)return a.record["monster_id"..a.level]end
function freshEquipBindInfo(a)
local b=g.chessConst.CHESS_KIND_POOL
if a.isBindFormation then b=g.chessConst.CHESS_KIND_FORMATION end
for c,d in pairs(a.equipDataMap)do
d.bindData.kind=b
d.bindData.heroPos=a.pos
Logger.showTrace("============无奈 ======= %s",d.bindData)
end
end
function setBindFormation(a,b)
a.isBindFormation=b
local c=g.chessConst.CHESS_KIND_POOL
if a.isBindFormation then c=g.chessConst.CHESS_KIND_FORMATION end
for d,e in pairs(a.equipDataMap)do
e.bindData.kind=c
e.bindData.heroPos=a.pos
end
end
_B(_M,"getUnionDataList",5795)
function hasEmptyEquipPos(a)
for b=1,a.maxEquipNum do
if a.equipDataMap[b]==nil then
return b
end
end
return nil
end
function getHasEquipNum(a)
local b=0
for c,d in pairs(a.equipDataMap)do
b=b+1
end
return b
end
function getEquipDataTb(a)
local b={}
for c=1,a.maxEquipNum do
if a.equipDataMap[c]then
table.insert(b,a.equipDataMap[c])
else
table.insert(b,{})
end
end
return b
end
function dressOnEquip(a,b,c)
local d=a.equipDataMap[c]
if d then
d:bennTakeOff()
end
a.equipDataMap[c]=b
local e=g.chessConst.CHESS_KIND_POOL
if a.isBindFormation then e=g.chessConst.CHESS_KIND_FORMATION end
local f={kind=e,heroPos=a.pos,equipPos=c}
b:bennDressOn(f)
end
function takeOffEquip(a,b)
local c=a.equipDataMap[b]
if c then c:bennTakeOff()end
a.equipDataMap[b]=nil
end
function getEquipDtoByPos(a,b)return a.equipDataMap[b]end end)
_R("game/struct/chess/ChessItemEquipDto",function(...) module(...,seeall("game.struct.chess.ChessBaseItemDto"),_PS)
record=nil
level=nil
bindData=nil
chessEquipAttrDto=nil
isNew=nil
_B(_M,"ctor",223)
function setData(a,b,c)
super.setData(a,b,c)
a.record=g.databaseManager.chessEquipReader:getRowById(a.id)
a.level=b.level or 1
a.isNew=false
end
function setBindId(a,b)a.bindId=b or 0 end
function bennTakeOff(a)a.bindData=nil end
function bennDressOn(a,b)a.bindData=b end
function isBeDressed(a)if a.bindData then return true end return false end
function getBindHeroDto(a)
if a:isBeDressed()==false then return nil end
local b=nil
if a.bindData.kind==g.chessConst.CHESS_KIND_POOL then
b=g.mainData.chessData:getHasHeroData()
elseif a.bindData.kind==g.chessConst.CHESS_KIND_FORMATION then
b=g.mainData.chessData:getFormationHeroData()
end
return b[a.bindData.heroPos]
end end)
_R("game/struct/chess/ChessPlayerDto",function(...) module(...,seeall("lib.Class"),_PS)
uuid=nil
pid=nil
serverId=nil
name=nil
hpMax=nil
hp=nil
utid=nil
dressId=nil
power=nil
isReady=nil
level=nil
exp=nil
maxLevel=nil
goldCoin=nil
point=nil
npcId=nil
function ctor(a)
super.ctor(a)
a.pid=0
a.serverId=0
a.utid=0
a.hp=0
a.isReady=true
a.name=""
a.point=0
a.level=nil
a.maxLevel=g.databaseManager.chessConfigReader:getDbByKey("max_level")
end
function setData(a,b)
a.uuid=b.uuid
a.pid=b.pid
a.serverId=b.server_id or 0
a.name=b.name
a.hp=b.hp or 0
a.hpMax=b.hpMax
a.utid=b.utid
a.dressId=b.dress_id
a.power=b.fight_force or 0
a.exp=b.exp or 0
a.level=a:_getLevelByExp(a.exp)
a.goldCoin=b.gold or 0
a.point=b.point or 0
end
function setDataByNpc(a,b)
a.isNpc=true
a.npcId=b.id
local c=g.databaseManager.chessNpcReader:getRowById(a.npcId)
a.utid=c.show_id
local d=g.databaseManager.teamReader:getRowById(c.strongh_id)
a.name=d.name
a.hp=g.databaseManager.chessConfigReader:getDbByKey("player_hp")
a.hpMax=g.databaseManager.chessConfigReader:getDbByKey("player_hp")
end
function setExp(a,b)a.exp=b or 0 a.level=a:_getLevelByExp(a.exp)end
function setGoldCoin(a,b)a.goldCoin=b end
function setReady(a,b)a.isReady=b end
function isMe(a)
if a.pid==g.mainData.userdata.pid and a.serverId==g.mainData.userdata.server_id then
return true
end
return false
end
function getMotionId(a)
if a.isNpc then
local b=g.databaseManager.monsterReader:getRowById(a.utid)
b=g.databaseManager.monsterTmplReader:getRowById(b.prototype_id)
return b.motion_id
end
local c=g.databaseManager.heroReader:getInfoById(a.utid)
local d=g.databaseManager.fashionReader:getRowById(a.dressId)
local e=d["model"][c.sex]
return e
end
_B(_M,"getHeadPicByHtid",7254)
function _getLevelByExp(a,b)
if a._levelExpTb==nil then
a._levelExpTb=g.databaseManager.chessConfigReader:getDbByKey("player_level_exp")
end
local c=nil
for d,e in pairs(a._levelExpTb)do
if b<e[2]then
c=e[1]-1
break
end
end
if c==nil then
c=a._levelExpTb[#a._levelExpTb][1]
end
if c>a.maxLevel then
c=a.maxLevel
end
return c
end
function getCurLevelExp(a)return a.exp end
function getNextLevelExp(a)
if a._levelExpTb[a.level+1]then
return a._levelExpTb[a.level+1][2]
else
return 0
end
end
function isToMaxLevel(a)return a.level==a.maxLevel end end)
_R("game/struct/chess/ChessUnionDto",function(...) module(...,seeall("lib.Class"),_PS)
ChessHeroDto=_RS"chess.ChessHeroDto"
id=nil
level=nil
num=nil
_B(_M,"ctor",223)
function setData(a,b)
a.id=b.id
a.record=g.databaseManager.chessUnionReader:getRowById(a.id)
a.num=b.num or 0
if b.level then
a.level=b.level
else
a.level=a:getLevelByNum(a.num)
end
end
function getLevelByNum(a,b)
if b<=0 then return 0 end
for c=3,1,-1 do
local d=a.record["num"..c]or 999
if b>=d then
return c
end
end
return 0
end
function getHeroList(a)
if a._unionHeroList then return a._unionHeroList end
a._unionHeroList={}
for b,c in pairs(a.record.hero_ids)do
local d=ChessHeroDto:new()
d:setDataById(c)
table.insert(a._unionHeroList,d)
end
return a._unionHeroList
end end)
_R("game/struct/chess/chessIcon/ChessBaseIcon",function(...) module(...,_SU"BaseUI",_PS)
TemplateItem=_RS"item.TemplateItem"
ColorMap={
[g.itemQualityConst.ITEN_QUALITY_WHITE]="gameImage/frame/frame_1.png",
[g.itemQualityConst.ITEN_QUALITY_GREEN]="gameImage/frame/frame_2.png",
[g.itemQualityConst.ITEN_QUALITY_BLUE]="gameImage/frame/frame_3.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="gameImage/frame/frame_4.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="gameImage/frame/frame_5.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="gameImage/frame/frame_6.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="gameImage/frame/frame_7.png",
[g.itemQualityConst.ITEN_QUALITY_DARK_GOLD]="gameImage/frame/frame_8.png"
}
_B(_M,"createInstance",199,"dispose",224,"ctor",7726)
function setItemInfo(a,b,c)
a.itemInfo=b
a.iconQuality:loadTexture(ColorMap[a.itemInfo.dbItem.quality])
a:updateNums(a.itemInfo.num)
if c==nil then
c=a._iconSize
else
a._iconSize=c
end
a.icon:loadTexture(a.itemInfo.picPath)
a:setSize(CCSize(a._iconSize,a._iconSize))
a.iconQuality:setSize(CCSize(a._iconSize,a._iconSize))
a.icon:setSize(CCSize(a._iconSize-2,a._iconSize-2))
a.icon:setPosition(ccp(a._iconSize/2,a._iconSize/2))
a.iconQuality:setPosition(ccp(a._iconSize/2,a._iconSize/2))
a.lblIconNum:setPosition(ccp(a._iconSize-5,5))
end
_B(_M,"showNewTip",1304,"addNewTip",6104,"newTip",4284,"clearNewTip",1285,"setBgVisible",2303,"getItemInfo",90,"changeLabelNumColorAndStroke",2999,"updateNums",4015,"setOpacity",2154,"getColor",2147,"getIconQuality",84) end)
_R("game/struct/chess/chessIcon/ChessEquipIcon",function(...) module(...,seeall("game.struct.chess.chessIcon.ChessBaseIcon"),_PS)
ChessIconInfoDto=_RS"chess.chessIcon.ChessIconInfoDto"
function setData(a,b,c,d)
local e=ChessIconInfoDto:new()
e.tempId=b
e.num=c or 1
e.dbItem=g.databaseManager.chessEquipReader:getRowById(b)
e.picPath=string.format("%s%s.png",g.resPathConst.Icon,e.dbItem.icon)
a:setItemInfo(e,d)
end end)
_R("game/struct/chess/chessIcon/ChessIconInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
tempId=nil
num=nil
dbItem=nil
picPath=nil end)
_R("game/struct/chickenCity/ChickenCityAreaDto",function(...) module(...,seeall("lib.Class"),_PS)
chickenCityConst=_RC"ChickenCityConst"
ChickenCityHeroDto=_RS"chickenCity.ChickenCityHeroDto"
areaId=nil
isLimit=nil
areaState=nil
outAreaState=nil
playerMap=nil
record=nil
pageNum=nil
pageHasNum=nil
_posNpcMap=nil
_npcHeroMap=nil
function ctor(a,b)
super.ctor(a)
a.isLimit=true
a.areaId=b.id
a.areaState=chickenCityConst.AREA_STATE_NORAL
a.record=g.databaseManager.chickenCityReader:getRowById(a.areaId)
a.outAreaState=a.record.loser_reward_level
a.pageHasNum=g.databaseManager.chickenConfigReader:getDbByKey("people_num")
a.pageNum=math.ceil(a.record.player_num/a.pageHasNum)
a:_setPosNpcMap()
a.playerMap={}
end
function setAreaState(a,b)a.areaState=b end
function setOutAreaState(a,b)a.outAreaState=b end
function resetHeroInfo(a,b,c)
a.playerMap={}
b=b or{}
for d,e in pairs(b)do
Logger.showTrace("=======真人 pos = %s",e.position)
local f=e.position
local g={sData=e}
local h=ChickenCityHeroDto:new()
h:setData(g)
a.playerMap[f]=h
end
if c==nil then c=true end
if c==true then
for i=1,a.record.player_num do
if not a.playerMap[i]then
a.playerMap[i]=a:getNpcInfoByPos(i)
end
end
end
end
function getNpcInfoByPos(a,b)
if a._npcHeroMap==nil then a._npcHeroMap={}end
if a._npcHeroMap[b]then return a._npcHeroMap[b]end
local c=a._posNpcMap[b]or 1
local d=g.databaseManager.chickenCityNpcReader:getRowById(c)
local e=ChickenCityHeroDto:new()
local f={record=d,area=a.areaId,position=b}
e:setDataForNpc(f)
a._npcHeroMap[b]=e
return e
end
function _setPosNpcMap(a)
a._posNpcMap={}
local b=g.databaseManager.chickenCityPositionReader:getAllIds()
for c,d in ipairs(b)do
local e=g.databaseManager.chickenCityPositionReader:getRowById(d)
if e.city_quality==a.record.city_quality then
local f=e.position_section[1]
local h=e.position_section[2]
for i=f,h do
if not a._posNpcMap[i]then
a._posNpcMap[i]=e.position_npc_id
end
end
end
end
end
function getPageListData(a)
local b={}
for c=1,a.pageNum do
table.insert(b,c)
end
return b
end
function getHeroDataByPage(a,b)
local c=a.pageHasNum*(b-1)+1
local d=a.pageHasNum*b
local e={}
for f=c,d do
local g=f%a.pageHasNum
if g==0 then g=a.pageHasNum end
e[g]=a.playerMap[f]
end
return e
end
function getPageByPos(a,b)return math.ceil(b/a.pageHasNum)end
function getHeroDtoByPos(a,b)return a.playerMap[b]end end)
_R("game/struct/chickenCity/ChickenCityBuffDto",function(...) module(...,seeall("lib.Class"),_PS)
buffId=nil
itemId=nil
_armDto=nil
record=nil
affixIds=nil
function setDataById(a,b)
a.buffId=b
a.buffRecord=g.databaseManager.chickenCityArmReader:getRowById(a.buffId)
a.itemId=a.buffRecord.arm_id
a.record=g.databaseManager.armInfoReader:getRowById(a.buffRecord.arm_id)
a.attrIds=a.record.base_ids
end end)
_R("game/struct/chickenCity/ChickenCityHeroDto",function(...) module(...,seeall("lib.Class"),_PS)
ChickenCityBuffDto=_RS"chickenCity.ChickenCityBuffDto"
chickenCityConst=_RC"ChickenCityConst"
isNpc=nil
serverId=nil
pid=nil
areaId=nil
position=nil
buffDtoMap=nil
playerType=nil
power=nil
name=nil
uid=nil
teamId=nil
registerTime=nil
npcRecord=nil
teamRecord=nil
_npcShowIndex=nil
npcShowId=nil
level=nil
utid=nil
dressId=nil
_battleinfo=nil
isout=nil
function ctor(a)
super.ctor(a)
a.posIndex=0
a.areaId=0
a.buffData=nil
a.isNpc=false
end
function setData(a,b)
local c=b.sData
a.serverId=c.server_id
a.position=c.position
a.areaId=c.area
a.pid=c.pid
a.power=c.fight_force
a.uid=c.uid
a.teamId=c.team_id
a.registerTime=c.register_time
local d=c.va_info
a.name=d.name
a.level=d.level
a.utid=d.utid
a.record=g.databaseManager.heroReader:getInfoById(a.utid)
a.dressId=d.mainshop
a:initBuff(d.buff)
end
function setDataForNpc(a,b)
a.isNpc=true
a.areaId=b.area
a.position=b.position
a.npcRecord=b.record
a.power=a.npcRecord.fight_show
a.name=a.npcRecord.rand_name
a.level=a.npcRecord.level or 1
a._npcShowIndex=b.record.npc_show or 1
a.teamRecord=g.databaseManager.teamReader:getRowById(a.npcRecord.npc_group)
a:_setNpcBattleInfo()
a.record=g.databaseManager.monsterReader:getRowById(a:_getNpcUtid())
end
function initBuff(a,b)
b=b or{}
a.buffDtoMap={}
for c,d in pairs(b)do
local e=d
local f=ChickenCityBuffDto:new()
f:setDataById(e)
a.buffDtoMap[d]=f
end
end
function addBuff(a,b)
b=b or{}
a.buffDtoMap=a.buffDtoMap or{}
for c,d in pairs(b)do
local e=d
local f=ChickenCityBuffDto:new()
f:setDataById(e)
a.buffDtoMap[d]=f
end
end
function isHasBuff(a)
if a.isNpc then
local b=a.areaId..a.position
if g.mainData.chickenCityData:isHasBuffByKey(b)then
return true
end
return false
end
if a.buffDtoMap and next(a.buffDtoMap)~=nil then return true end
return false
end
function getBuffData(a)
if a.isNpc then
local b=a.areaId..a.position
local c=g.mainData.chickenCityData:isHasBuffByKey(b)
if c then
buffIndexs=c.buffIds or{}
local d={}
for e,f in pairs(buffIndexs)do
local h=f
local i=ChickenCityBuffDto:new()
i:setDataById(h)
d[f]=i
end
return d
else
return{}
end
end
return a.buffDtoMap
end
function setBattleInfo(a,b)
a._battleinfo={}
for c,d in pairs(b)do
if a.utid~=d.htid then
local e={}
e.id=d.htid
e.evolveLevel=d.evolve_level
e.pos=d.position
if d.dress_id~=0 then e.dressId=d.dress_id end
a._battleinfo[e.pos]=e
end
end
end
function _setNpcBattleInfo(a)
a._battleinfo={}
for b,c in pairs(a.teamRecord.monsters)do
if a:_getNpcUtid()~=c[1]then
local d={}
d.id=c[1]
d.pos=c[2]
a._battleinfo[d.pos]=d
end
end
end
function getBattleDatas(a)return a._battleinfo end
function getMainHeroId(a)
if a.isNpc then
return a:_getNpcUtid()
else
return a.utid
end
end
function getMotionId(a)
if a.isNpc then
local b=g.databaseManager.monsterReader:getRowById(a:_getNpcUtid())
b=g.databaseManager.monsterTmplReader:getRowById(b.prototype_id)
return b.motion_id
else
local c=g.databaseManager.heroReader:getInfoById(a.utid)
local d=g.databaseManager.fashionReader:getRowById(a.dressId)
local e=d["model"][c.sex]
return e
end
end
function _getNpcUtid(a)
if a.npcShowId then return a.npcShowId end
for b,c in ipairs(a.teamRecord.monsters)do
if a._npcShowIndex==b then
a.npcShowId=c[1]
end
end
return a.npcShowId
end
function getLiHuiId(a)
local b=g.databaseManager.heroReader:getInfoById(a.utid)
local c=g.databaseManager.fashionReader:getRowById(a.dressId)
local d=c["lihui_id"][b.sex]
return d
end
_B(_M,"getQuality",2) end)
_R("game/struct/chickenCity/ChickenCityMapAccount",function(...) module(...,seeall("lib.Class"),_PS)
mapPicUrlTb={"jsonUI/publicSource/big/public_big_chijizuo.jpg","jsonUI/publicSource/big/public_big_chijiyou.jpg"}
MAP_TYPE_1=1
MAP_TYPE_2=2
mapType=nil
areaDataMap=nil end)
_R("game/struct/classicsWar/ClassicsWarFightResultDto",function(...) module(...,seeall("lib.Class"),_PS)
fight_result_win=1
fight_result_lose=0
isAutoResult=nil
fightResult=nil
winTeam=nil
loseTeam=nil
copyAccountDto=nil end)
_R("game/struct/classicsWar/ClassicsWarFormationDto",function(...) module(...,seeall("lib.Class"),_PS)formationType=nil end)
_R("game/struct/classicsWar/ClassicsWarHeroDto",function(...) module(...,seeall("lib.Class"),_PS)
isNpc=nil
heroType=nil
uuid=nil
uid=nil
serverId=nil
pid=nil
hid=nil
name=nil
groupId=nil
power=nil
level=nil
dressId=nil
slotIndex=nil
fightGread=nil
fightRecord=nil
isTeamLeader=nil
isReady=nil
guildId=nil
titleId=nil
function ctor(a)
super.ctor(a)
a.level=1
a.hid=nil
a.record=nil
a.slotIndex=nil
a.isReady=false
a.isTeamLeader=false
end
function setData(a,b,c)
a.slotIndex=c
a.uuid=b.uuid
a.fightRecord=b.point or 0
a.isTeamLeader=b.isLeader==1
a.isReady=b.isReady==1
a.level=b.level or 1
a.power=b.fight_force
local d=b.extra or{}
a.serverId=d.server_id
a.pid=d.pid
a.uid=d.uid
a.groupId=d.group_id
a.name=d.uname
a.hid=d.htid
a.dressId=d.dress_id or 1
a.guildId=d.guild_id or 0
a.titleId=d.team_title
a.isNpc=d.isNpc~=0
a.heroType=d.isNpc
end
function setReady(a,b)a.isReady=b end
function isHasAddAttr(a)
if a.heroType==0 or a.heroType==2 then
return true
end
return false
end
function checkIsNpc(a)return a.heroType~=0 end
_B(_M,"isSelf",3697)
function getMotionId(a)
if a:isSelf()then
a.hid=g.mainData.userdata.utid
a.dressId=g.mainData.userdata.dress_id or 1
end
local b=g.databaseManager.heroReader:getRowById(a.hid)
local c=g.databaseManager.fashionReader:getRowById(a.dressId)
local d=c["model"][b.sex]
return d
end
function setSlotIndex(a,b)a.slotIndex=b end end)
_R("game/struct/contest/ContestHeroDto",function(...) module(...,seeall("lib.Class"),_PS)
ContestConst=_RC"ContestConst"
state=nil
pos=nil
isNpc=nil
serverId=nil
pid=nil
npcId=nil
power=nil
name=nil
level=nil
dressId=nil
avatarId=nil
utid=nil
record=nil
npcRecord=nil
teamRecord=nil
titleId=nil
battleInfo=nil
isWin=nil
battleRecordId=nil
isAtk=nil
function setData(a,b,c,d)
a.state=d
a.pos=c
if b.npc_id==0 then
a.isNpc=false
a.npcId=0
a.pid=b.pid
a.serverId=b.server_id
local e=b.va_info
a.power=e.fight_force
a.name=e.name
a.level=e.level
a.utid=e.utid
a.record=g.databaseManager.heroReader:getInfoById(a.utid)
a.dressId=e.dress_id
a.avatarId=e.avatar_id
else
a:_setNpcData(b.npc_id)
end
end
function _setNpcData(a,b)
a.isNpc=true
a.npcId=b
a.pid=0
a.serverId=0
a.npcRecord=g.databaseManager.contestNpcReader:getRowById(a.npcId)
a.name=a.npcRecord.rand_name
a.power=a.npcRecord.fight_show
a.teamRecord=g.databaseManager.teamReader:getRowById(a.npcRecord.npc_group)
a.utid=a.teamRecord.monsters[1][1]
a.record=g.databaseManager.monsterReader:getRowById(a.utid)
end
function setDataForRank(a,b)
a.isNpc=false
a.name=b.name
a.serverId=b.server_id
a.serverName=b.serverName
a.level=b.level or 1
a.pid=b.pid
a.utid=b.utid
a.record=g.databaseManager.heroReader:getInfoById(a.utid)
a.dressId=b.dress_id
a.titleId=b.title_id
a.power=b.fight_force
end
function setDataForRecord(a,b)
a.isWin=(b.isWin==1)
a.battleRecordId=b.brid
local c=b.atk
a.isAtk=true
if next(b.def)then
a.isAtk=false
c=b.def
end
if c.npc_id==0 then
a.isNpc=false
a.pid=c.pid
a.serverId=c.server_id
a.name=c.name
else
a:_setNpcData(c.npc_id)
end
end
function isMe(a)
if a.isNpc then return false end
if a.serverId==g.mainData.userdata.server_id and a.pid==g.mainData.userdata.pid then
return true
end
return false
end
function getMotionId(a)
if a.isNpc then
local b=g.databaseManager.monsterTmplReader:getRowById(a.record.prototype_id)
return b.motion_id
else
local c=g.databaseManager.fashionReader:getRowById(a.dressId)
local d=c["model"][a.record.sex]
return d
end
end
function getLiHuiId(a)
if a.isNpc then return end
local b=g.databaseManager.heroReader:getInfoById(a.utid)
local c=g.databaseManager.fashionReader:getRowById(a.dressId)
local d=c["lihui_id"][b.sex]
return d
end
function setBattleInfo(a,b)a.battleInfo={}end end)
_R("game/struct/contest/ContestPromotionHeroDto",function(...) module(...,seeall("game.struct.worldChampion.WorldChampionPromotionHeroDto"),_PS)
_M=getfenv(1)
ContestConst=_RC"ContestConst"
function _getEntryCutoffState(a)return a.ContestConst.CONTEST_TIME_STATE_GET16 end end)
_R("game/struct/contest/ContestStateDto",function(...) module(...,seeall("lib.Class"),_PS)
ContestConst=_RC"ContestConst"
_begainTime=nil
state=nil
startTime=nil
delayStartTime=nil
finishTime=nil
delayFinishTime=nil
linkNextState=nil
_B(_M,"printString",2)
function ctor(a)super.ctor(a)a:_initTimeData()end
function setData(a,b)
b=type(b)=="table"and b or{}
a.state=b.state
a._begainTime=tonumber(b.begainTime)or 0
a:_initTime()
end
function isInStateTime(a)
local b=g.timeManager:getServerTime()
if b>=a.startTime and b<a.delayFinishTime then
return true
end
return false
end
function isFinish(a)
local b=g.timeManager:getServerTime()
if b>=a.finishTime then return true end
return false
end
function isPromoting(a)
local b=g.timeManager:getServerTime()
if b>=a.delayStartTime and b<=a.finishTime then return true end
return false
end
function getLeastTime(a)
local b=g.timeManager:getServerTime()
if b>=a.startTime and b<a.delayStartTime then
if a.startTime~=a.delayStartTime then
return a.delayStartTime-b,ContestConst.CONTEST_STATE_TIME1
end
end
if b>=a.delayStartTime and b<a.finishTime then
return a.finishTime-b,ContestConst.CONTEST_STATE_TIME2
end
if b>=a.finishTime and b<=a.delayFinishTime then
return a.delayFinishTime-b,ContestConst.CONTEST_STATE_TIME3
end
end
function isDeLayFinish(a)return a.delayFinishTime>a.finishTime end
function getCruStateTime(a)return a.cruStateTime end
function getStateTimeDataByState(a,b)return a._timeData[a.state][b]end
function isCanSupport(a)
local b=g.timeManager:getServerTime()
if b>a.startTime and b<a.delayStartTime then
return true
end
return false
end
function _initTimeData(a)
a._timeData={}
local b={}
b[ContestConst.CONTEST_STATE_TIME1]={desc=lang("ui_2501")}
b[ContestConst.CONTEST_STATE_TIME2]={desc=lang("ui_2501")}
b[ContestConst.CONTEST_STATE_TIME3]={desc=lang("ui_2501")}
a._timeData[ContestConst.CONTEST_TIME_STATE_NOTOPEN]=b
b={}
b[ContestConst.CONTEST_STATE_TIME1]={desc=lang("translate_2363")}
b[ContestConst.CONTEST_STATE_TIME2]={desc=lang("translate_2364")}
b[ContestConst.CONTEST_STATE_TIME3]={desc=lang("translate_2365")}
a._timeData[ContestConst.CONTEST_TIME_STATE_GET32]=b
b={}
b[ContestConst.CONTEST_STATE_TIME1]={desc=lang("translate_2366")}
b[ContestConst.CONTEST_STATE_TIME2]={desc=lang("translate_2367")}
b[ContestConst.CONTEST_STATE_TIME3]={desc=lang("translate_2368")}
a._timeData[ContestConst.CONTEST_TIME_STATE_GET16]=b
b={}
b[ContestConst.CONTEST_STATE_TIME1]={desc=lang("translate_2369")}
b[ContestConst.CONTEST_STATE_TIME2]={desc=lang("translate_2370")}
b[ContestConst.CONTEST_STATE_TIME3]={desc=lang("translate_2371")}
a._timeData[ContestConst.CONTEST_TIME_STATE_GET8]=b
b={}
b[ContestConst.CONTEST_STATE_TIME1]={desc=lang("translate_2372")}
b[ContestConst.CONTEST_STATE_TIME2]={desc=lang("translate_2373")}
b[ContestConst.CONTEST_STATE_TIME3]={desc=lang("translate_2374")}
a._timeData[ContestConst.CONTEST_TIME_STATE_GET4]=b
b={}
b[ContestConst.CONTEST_STATE_TIME1]={desc=lang("translate_2375")}
b[ContestConst.CONTEST_STATE_TIME2]={desc=lang("translate_2376")}
b[ContestConst.CONTEST_STATE_TIME3]={desc=lang("translate_2377")}
a._timeData[ContestConst.CONTEST_TIME_STATE_GET2]=b
b={}
b[ContestConst.CONTEST_STATE_TIME1]={desc=lang("translate_2377")}
b[ContestConst.CONTEST_STATE_TIME2]={desc=lang("translate_2378")}
b[ContestConst.CONTEST_STATE_TIME3]={desc=lang("translate_2379")}
a._timeData[ContestConst.CONTEST_TIME_STATE_GET1]=b
b={}
b[ContestConst.CONTEST_STATE_TIME1]={desc=lang("translate_2380")}
b[ContestConst.CONTEST_STATE_TIME2]={desc=lang("translate_2380")}
b[ContestConst.CONTEST_STATE_TIME3]={desc=lang("translate_2380")}
a._timeData[ContestConst.CONTEST_TIME_STATE_END]=b
end
function _initTime(a)
if a._getMap then
local b=a._getMap[a.state]
if b then b()end
return
end
a._getMap={
[ContestConst.CONTEST_TIME_STATE_NOTOPEN]=function()a:_setGetNotOpen()end,
[ContestConst.CONTEST_TIME_STATE_GET32]=function()a:_setGet32()end,
[ContestConst.CONTEST_TIME_STATE_GET16]=function()a:_setGet16()end,
[ContestConst.CONTEST_TIME_STATE_GET8]=function()a:_setGet8()end,
[ContestConst.CONTEST_TIME_STATE_GET4]=function()a:_setGet4()end,
[ContestConst.CONTEST_TIME_STATE_GET2]=function()a:_setGet2()end,
[ContestConst.CONTEST_TIME_STATE_GET1]=function()a:_setGet1()end,
[ContestConst.CONTEST_TIME_STATE_END]=function()a:_setGetEnd()end,
}
local c=a._getMap[a.state]
if c then c()end
end
function _setGetNotOpen(a)
a.startTime=0
a.delayStartTime=0
a.finishTime=0
a.delayFinishTime=a._begainTime
a.linkNextState=ContestConst.CONTEST_TIME_STATE_GET32
end
function _setGet32(a)
a.startTime=a._begainTime
a.delayStartTime=a.startTime
a.finishTime=a._begainTime+g.databaseManager.contestConfigReader:getDbByKey("preliminaries_last_time")
a.delayFinishTime=a._begainTime+g.databaseManager.contestConfigReader:getDbByKey("promotion_start_time")
a.linkNextState=ContestConst.CONTEST_TIME_STATE_GET16
end
function _setGet16(a)
a.startTime=a._begainTime+g.databaseManager.contestConfigReader:getDbByKey("promotion_start_time")
a.delayStartTime=a._begainTime+g.databaseManager.contestConfigReader:getDbByKey("promotion_start_time1")
a.finishTime=a.delayStartTime+g.databaseManager.contestConfigReader:getDbByKey("promotion_time")*5
a.delayFinishTime=a._begainTime+g.databaseManager.contestConfigReader:getDbByKey("promotion_start_time2")
a.linkNextState=ContestConst.CONTEST_TIME_STATE_GET8
end
function _setGet8(a)
a.startTime=a._begainTime+g.databaseManager.contestConfigReader:getDbByKey("promotion_start_time2")
a.delayStartTime=a._begainTime+g.databaseManager.contestConfigReader:getDbByKey("promotion_start_time2")
a.finishTime=a.delayStartTime+g.databaseManager.contestConfigReader:getDbByKey("promotion_time")*5
a.delayFinishTime=a._begainTime+g.databaseManager.contestConfigReader:getDbByKey("promotion_start_time3")
a.linkNextState=ContestConst.CONTEST_TIME_STATE_GET4
end
function _setGet4(a)
a.startTime=a._begainTime+g.databaseManager.contestConfigReader:getDbByKey("promotion_start_time3")
a.delayStartTime=a._begainTime+g.databaseManager.contestConfigReader:getDbByKey("promotion_start_time3")
a.finishTime=a.delayStartTime+g.databaseManager.contestConfigReader:getDbByKey("promotion_time")*5
a.delayFinishTime=a._begainTime+g.databaseManager.contestConfigReader:getDbByKey("promotion_start_time4")
a.linkNextState=ContestConst.CONTEST_TIME_STATE_GET2
end
function _setGet2(a)
a.startTime=a._begainTime+g.databaseManager.contestConfigReader:getDbByKey("promotion_start_time4")
a.delayStartTime=a.startTime
a.finishTime=a.delayStartTime+g.databaseManager.contestConfigReader:getDbByKey("promotion_time")*5
a.delayFinishTime=a._begainTime+g.databaseManager.contestConfigReader:getDbByKey("promotion_start_time5")
a.linkNextState=ContestConst.CONTEST_TIME_STATE_GET1
end
function _setGet1(a)
a.startTime=a._begainTime+g.databaseManager.contestConfigReader:getDbByKey("promotion_start_time5")
a.delayStartTime=a.startTime+g.databaseManager.contestConfigReader:getDbByKey("cheer_last_time")
a.finishTime=a.delayStartTime+g.databaseManager.contestConfigReader:getDbByKey("promotion_time")*5
a.delayFinishTime=a._begainTime+g.databaseManager.contestConfigReader:getDbByKey("promotion_start_time")+g.databaseManager.contestConfigReader:getDbByKey("promotion_last_time")
a.linkNextState=ContestConst.CONTEST_TIME_STATE_END
end
function _setGetEnd(a)
a.startTime=a._begainTime+g.databaseManager.contestConfigReader:getDbByKey("promotion_start_time")+g.databaseManager.contestConfigReader:getDbByKey("promotion_last_time")
a.delayStartTime=a.startTime
a.finishTime=a._begainTime+g.databaseManager.contestConfigReader:getDbByKey("spaceTime")
a.delayFinishTime=a._begainTime+g.databaseManager.contestConfigReader:getDbByKey("spaceTime")
a.linkNextState=ContestConst.CONTEST_TIME_STATE_GET32
end end)
_R("game/struct/copy/CopyAccountDto",function(...) module(...,seeall("lib.Class"),_PS)
TYPE_COPY=1
TYPE_ARENA=2
TYPE_ROBTREASURE=3
TYPE_MINE=4
TYPE_DAILY_COPY=5
TYPE_TOWER=6
TYPE_WORLD_BOSS=7
TYPE_TOWER_ELITE=8
TYPE_FRIEND=9
TYPE_COPY_ELITE=10
TYPE_COPY_REBEL=11
TYPE_GUILD_FIGHT=12
TYPE_FIGHT_REPORT=13
TYPE_FIGHT_PREY_SPIRIT=14
TYPE_ARENACS=15
TYPE_LEGION_MAN=16
TYPE_PASS_CITY=17
TYPE_WORLD_TEAM=18
TYPE_WORLD_CROSS_BATTLE=19
TYPE_MINE_CS=20
TYPE_AWAKE_COPY=21
TYPE_TOP_KING=22
TYPE_GOD_ANIMAL_TOWER=23
TYPE_KING_ROAD=24
TYPE_ROB_GRAIN=25
TYPE_LEGION_CROSS_REPORT=26
TYPE_BROCHURE_COPY=27
TYPE_HUNT_DEER=28
TYPE_SOUL_GENERAL=29
TYPE_BABEL_TOWER_PVP=30
TYPE_BABEL_TOWER_PVE=31
TYPE_DISCOVER_ELITE=32
TYPE_TEAM_BATTLE_CS=33
TYPE_TWINS_BATTLE=34
TYPE_CHICKENCITY_BATTLE=35
TYPE_ROYALCITY=36
TYPE_CLASSICS_WAR=37
TYPE_DEVILD_COPY_PVE=38
TYPE_DEVILD_COPY_PVP=39
TYPE_NATIOINAL_WAR=40
TYPE_UNIFY_WORLD=41
TYPE_FIRST_RIDE_COPY=42
TYPE_SOARING_COPY_PVE=43
TYPE_SOARING_COPY_PVP=44
TYPE_SIXYEARBOSS_COPY_PVE=45
TYPE_LEGION_CROSS_FREIGHT_ROB=46
TYPE_CLAN_BATTLE_BOSS=47
TYPE_TM_ARENA_COPY=48
TYPE_TM_FRIEND=49
type=nil
starNum=1
lessNum=0
starBitArray=nil
beChallengePlayerName=nil
oldRank=nil
newRank=nil
isRobSuccess=nil
htid=nil
dressId=nil
htids=nil
tower_coin=nil
fame=nil
copper=nil
gold=nil
exp=nil
arena_coin=nil
drop=nil
worldboss=nil
rebel_coin=nil
devil_coin=nil
soaring_coin=nil
resource=nil
isFirstReward=false
isLastShot=false
prestige=nil
damage=nil
enemyDamage=nil
enemyHp=nil
hp=nil
otherUid=nil
fightReportId=nil
isRobot=nil
round=nil
contribution=nil
backCb=nil
backCbInstance=nil
refightCb=nil
refightCbInstance=nil
myInfo=nil
friendInfo=nil
fightReport=nil
battle_bg=nil
motionEndCb=nil
battleBtCb=nil
fightResultHtmlArr=nil
worldTeamRewardInfoArr=nil
isInterService=false
formationMsgMethod=""
formationMsgData={}
awakeCopyInfo=nil
failLinkedCb=nil
auto_close=false end)
_R("game/struct/copy/CopyChapterDto",function(...) module(...,seeall("lib.Class"),_PS)
id=nil
name=nil
chapterName=nil
description=nil
icon=nil
background_pic=nil
background_music=nil
background_EffectSound=nil
level_limit=nil
copyIds=nil
rewards=nil
scores=nil
copyType=nil
nextChapterId=nil
preChapterId=nil
copyIdsIndex=nil
openChapters=nil
requireChapters=nil
isShow=nil
firstDialogId=nil
nameWordImage=nil
dropItems=nil
hasTransferEffect=nil
transferEffects=nil
transferDialogId=nil
beforeTransferEffects=nil
_B(_M,"ctor",7578)
function parseDB2Dto(a,b)
if b==nil then return end
a.id=b.id
a.name=b.name
a.chapterName=b.chapter
a.description=b.description
a.icon=b.icon
a.iconOffset=b.icon_offset
a.isShow=b.is_show
a.firstDialogId=b.copy_first_dialog_id
a.nameWordImage=b.image_name_word
a.fightEndFragmentMotionInfo=b.starsFall
local c=g.databaseManager.copyBgReader:getAllIds()
local d=false;
for e,f in ipairs(c)do
if a.id==f then d=true break;end
end
if d then
a.background_pic=g.databaseManager.copyBgReader:getRowById(a.id).bg
else
a.background_pic="sceneBg1.jpg";
end
a.background_music=b.background_music
a.background_EffectSound=b.background_sound
a.level_limit=b.level_require
a.fc_require=b.fc_require
a.copyType=b.copy_type
a.nextChapterId=b.next_copy
a.preChapterId=b.pre_copy
a.openChapters=b.open_copy_id
a.passCopyDes=b.passcopy_des
a.requireChapters=b.require_copy_id or{}
a.sceneEffect=b.effect or{}
a.openFuncNamePic=b.open_function_name
a.dropItems=b.hero_drop or{}
a.hasTransferEffect=b.if_effect or 0
a.transferEffects=b.transEffect
a.transferDialogId=b.trans_dialoggroup or 0
a.beforeTransferEffects=b.trans_backEffect
a.copyIds={}
local h=1
while true do
local i=b["strongh_"..h]
if i==nil then break end
table.insert(a.copyIds,i)
h=h+1
end
if#a.copyIds~=b.strongh_number then
Logger.showFatal(string.format("副本章节的据点数量填写不匹配，章节ID为:%d",a.id))
end
a.copyIdsIndex={}
for j=1,999 do
local k=b["strongh_"..j]
if k~=nil and k~=0 and k~=""then a.copyIdsIndex[k]=j
else break end
end
a.rewards={}
if b.reward_1~=nil and#b.reward_1>0 then
table.insert(a.rewards,b.reward_1)
if b.reward_2~=nil and#b.reward_2>0 then
table.insert(a.rewards,b.reward_2)
if b.reward_3~=nil and#b.reward_3>0 then table.insert(a.rewards,b.reward_3)end
end
end
a.scores=b.score_require or{}
if#a.rewards~=#a.scores then
Logger.showFatal(string.format("副本章节的奖励数量填写不匹配，字段名称为score_require和reward_x，章节ID为:%d",a.id))
end
end
_B(_M,"getBoxNum",194,"getMaxStarNum",881,"getProgressMaxStarNum",881,"getRewardByBoxIndex",762,"getScoreByBoxIndex",763) end)
_R("game/struct/copy/CopyChapterInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
id=nil
gotRewards=nil
copyIds=nil
copyIdMap=nil
starNum=nil
gotPointBoxNum=0
function ctor(a,...)
super.ctor(a,...)
a.id=nil
a.gotRewards=nil
a.copyIds={}
a.copyIdMap={}
a.starNum=0
a.gotPointBoxNum=0
end end)
_R("game/struct/copy/CopyDto",function(...) module(...,seeall("lib.Class"),_PS)
id=nil
name=nil
description=nil
icon=nil
stronghType=nil
backgroundMusic=nil
openCopyIds=nil
chanllengeTimesLimit=nil
executionSpendSuccess=nil
executionSpendFailed=nil
levelLimit=nil
dropItems=nil
dropItems_first=nil
showMonsters=nil
expReward=nil
sweepStar=nil
chapterId=nil
pos=nil
boxPos=nil
boxIcon=nil
hasBox=nil
boxReward=nil
appearance_type=nil
difficulties=nil
recommendFc=nil
story1=nil
story2=nil
dialogPrefight=nil
dialogSuccess=nil
dialogFail=nil
maxStarNum=nil
attackControls=nil
attackControls_first=nil
judge=nil
judge_first=nil
exp_1_hero=nil
exp_1=nil
copper_1=nil
exp_2_hero=nil
exp_2=nil
copper_2=nil
exp_3_hero=nil
exp_3=nil
copper_3=nil
pic=nil
isStartFightMotion=nil
copyDialogStr=nil
infoHeroHalfPic=nil
infoHeroBgPic=nil
fightEndFragmentMotionInfo=nil
stronghHead=nil
heroOrEquipDrop=nil
team_id=nil
_B(_M,"ctor",950)
function parseDB2Dto(a,b)
if b==nil then
Logger.showTrace("CopyDto parseDB2Dto dtTable is nil");
return
end
a.id=b.id
a.name=b.name
a.team_id=b.team_id
a.description=b.description
a.icon=b.icon_id
a.stronghType=b.strongh_type
a.backgroundMusic=b.background_music
a.openCopyIds=b.open_strongh_id
a.chanllengeTimesLimit=b.default_limit
a.executionSpendSuccess=b.stamina_cost_win
a.executionSpendFailed=b.stamina_cost_lose
a.levelLimit=b.level_require
a.dropItems=b.show_loops
a.dropItems_first=b.show_loops
a.showMonsters=b.show_monsters
a.expReward=b.exp_reward
a.sweepStar=b.sweep_star
a.chapterId=b.at_copy_id
a.recommendFc=b.recommend_fc or 0
a.maxStarNum=b.star_number
a.pic=b.pic
a.enterEffectId=b.enter_sound or 58
a.isStartFightMotion=b.is_not_start_action~=1
a.copyDialogStr=b.copy_dialog
a.monster_jump_type=b.monster_jump_type
a.point_id=b.point_id
a.fightEndFragmentMotionInfo=b.starsFall
a.stronghHead=b.strongh_head
local c=g.databaseManager.stronghPosReader:getAllIds()
local d=false;
for e,f in ipairs(c)do
if a.id==f then d=true break;end
end
if d then
local h=g.databaseManager.stronghPosReader:getRowById(a.id)
a.pos=h.pos
a.boxPos=h.boxPos or{a.pos[1]+100,a.pos[2]}
a.strongh_pic=h.icon
a.boxIcon=h.boxIcon or""
else
a.pos=b.strongh_location
a.boxPos=b.strongh_location
a.strongh_pic=b.strongh_pic
end
if b.is_box_reward==1 then
a.hasBox=true
else
a.hasBox=false
end
a.boxReward=b.box_reward
a.appearance_type=b.appearance_type
a.difficulties=b.difficlties or 1
a.story1=b.prewar_plot or{}
a.story2=b.postwar_plot or{}
a.dialogPrefight=b.pre_dialog_id
a.dialogSuccess=b.victor_dialog_id
a.dialogFail=b.fail_dialog_id
a.heroOrEquipDrop=b.drop_hero_equip or{}
a.attackControls=b.attack_control
a.attackControls_first=b.first_attack_control
a.judge=b.judge
a.judge_first=b.first_judge
a.infoHeroHalfPic=b.half_length
a.infoHeroBgPic=b.bg_challenge
a.exp_1_hero=b.normal_player_reward
a.exp_1=b.normal_exp_reward or 0
a.copper_1=b.normal_copper_reward
a.copper_1_base=b.normal_copper_base or 0
a.exp_2_hero=b.elite_player_reward
a.exp_2=b.elite_exp_reward
a.copper_2=b.elite_copper_reward
a.exp_3_hero=b.hard_player_reward
a.exp_3=b.hard_exp_reward
a.copper_3=b.hard_copper_reward
a.legend_coin=b.legendCoin_base or 0
a.require_strongh_id=b.require_strongh_id
a._storys={}
for i,j in ipairs(a.story1)do
table.insert(a._storys,j)
end
for k,l in ipairs(a.story2)do
table.insert(a._storys,l)
end
a._fightInfo={}
a._fightInfo["pic"]=b.pic
a._fightInfo["music"]=b.music
a._fightInfo["appearance_type"]=b.appearance_type
a._fightInfo["dialog"]=b.battle_dialog_ids
a._fightInfo["judge"]=b.judge
a._fightInfo["isDialog"]=b.is_plot_strongh
a._fightInfo["fightShowHero"]=b.show_hero
a._firstFightInfo={}
a._firstFightInfo["pic"]=b.first_pic
a._firstFightInfo["music"]=b.first_music
a._firstFightInfo["appearance_type"]=b.first_appearance_type
a._firstFightInfo["dialog"]=b.first_battle_dialog_ids
a._firstFightInfo["judge"]=b.first_judge
a._firstFightInfo["isDialog"]=b.is_first_plot_strongh
a._firstFightInfo["isDialog"]=b.is_first_plot_strongh
a._firstFightInfo["fightShowHero"]=b.first_show_hero
a.starConditionStarArr=b.get_star
a.starConditionRewardArr={b.star_reward1,b.star_reward2,b.star_reward3}
a.starConditionArr={}
for m,n in ipairs(a.starConditionStarArr)do
a.starConditionArr[m]={starId=n,reward=a.starConditionRewardArr[m][1]}
end
end
function getPlots(a)return a._storys end end)
_R("game/struct/copy/CopyInfoDto",function(...) module(...,seeall("lib.Class"),_PS)
BitArray=require("lib.BitArray")
id=nil
canDefeatNum=nil
resetNum=nil
starNum=nil
boxRewardIsGot=nil
starStatusBitArr=nil
function ctor(a,...)
super.ctor(a,...)
a.id=nil
a.canDefeatNum=nil
a.resetNum=0
a.starNum=0
a.boxRewardIsGot=false
a.starIndexChangeArr={}
a.starStatusBitArr=BitArray:new()
end
function resetStarNum(a,b)
if b>a.starNum then
a.starNum=b
end
end
function resetStarNumByBitDecimal(a,b)
a.starStatusBitArr:setDecimal2BitArray(b)
a.starNum=0
for c=1,3 do
a.starNum=a.starNum+a.starStatusBitArr:getBitValueByIndex(c)
end
end
function _starIndexChange(a)
a.starIndexChangeArr={}
for b=1,3 do
if a._oldStarStatus:getBitValueByIndex(b)~=a.starStatusBitArr:getBitValueByIndex(b)then
a.starIndexChangeArr[#a.starIndexChangeArr+1]=b
end
end
end
function addStarNumByBitDecimal(a,b)
a._oldStarStatus=a.starStatusBitArr:clone()
local c=BitArray:new()
c:setDecimal2BitArray(b)
local d=a.starStatusBitArr:orBitString(c:getBitString())
a:resetStarNumByBitDecimal(d:getDecimalValue())
a:_starIndexChange()
return c
end end)
_R("game/struct/copy/DailyCopyDto",function(...) module(...,seeall("lib.Class"),_PS)
id=nil
name=nil
icon=nil
openLevel=nil
openDays=nil
maxNum=nil
copyIds=nil
function praseDbData(a,b)
a.id=b.id
a.name=b.copy_name
a.icon=b.copy_icon
a.openLevel=b.open_level
a.openDays=b.open_time
a.maxNum=b.challenge_times
a.copyIds=b.strongh_id
a.resultType=b.result_type
end
function getCopyInfoByIndex(a,b)return{copyId=a.copyIds[b]}end end)
_R("game/struct/copy/DailyCopyPointDto",function(...) module(...,seeall("lib.Class"),_PS)
function praseDbData(a,b)
a.id=b.id
a.name=b.name
a.difficult=b.duiyingnandu
a.difficultName=b.difficult
a.openLevel=b.open_level
a.foreId=b.before_strongh
a.nextId=b.after_strongh
a.copyId=b.strongh_id
a.passConditionId=b.pass_condition
a.picId=b.picture_offset_id
a.rewards=b.top_reward
local c=1
while true do
local d="reward"..c
if b[d]~=nil then
a[d]=b[d]
else
break
end
c=c+1
end
a.fightTips=b.reward_intro
a.fightTipsType=b.reward_type
a.newDropWord=b.new_difficuilty_word
a.background_pic=b.background_pic
a.hero_id=b.hero_id
a.bg_pos=b.bg_pos
a.spineName=b.spine_name
a.effectSoundId=b.sound_id
end end)
_R("game/struct/counter/Counter",function(...) module(...,seeall("lib.Class"),_PS)_count=nil _cb=nil
function init(a,b,c)a._count=b a._cb=c end
function getReady(a)
a._count=a._count-1
if a._count==0 then
a._cb()
end
end
function dispose(a)a._cb=nil end end)
