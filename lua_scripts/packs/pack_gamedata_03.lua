local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SC=_P.sc local _RM=_P.rm local
_RS=_P.rs local _RC=_P.rc _R("game/gamedata/BossData",function(...)module(...,_SC"BindableData",_PS)function toString(a)
return"BossData"end function ctor(a)super.ctor(a)a.timeId=-1 a.timer=-1 a.openBoxOverTimeId=-1 a.fiendMaxDamage=0 a.
atker={}end _B(_M,"methodName",292)function parseData(a,b)if type(b)~="table"then return end a.boss=type(b["boss"])==
"table"and b["boss"]or{}a.atker=type(b["atker"])=="table"and b["atker"]or{}a.boss["max_hp"]=tonumber(a.boss["max_hp"])or
0 a.boss["hp"]=tonumber(a.boss["hp"])or 0 a.kill_uid={}a.dbConfigData=g.databaseManager.fiendConfigReader:getRowById(1)
if a.atker and a.atker["attack_time"]then a:startTime(a.atker["attack_time"]+a.dbConfigData["challenge_cd"]-g.
timeManager:getServerTime())end a:regCallback()a:push2FixedTimeRefreshData()end _B(_M,"fixedTimeRefreshData",175,
"updateMaxDamage",1600)function regCallback(a)if a.isReg then return end a.isReg=true local b=function(b)a:onBossOpen(b)
end g.network:regPushCallback(g.netConst.SC_BOSS_OPEN_BOSS,b)regNotification(g.shopConst.NOTE_SHOP_RED_POINT,a.
_updateShopRp,a)end _B(_M,"_updateShopRp",2105)function onBossOpen(a,b)if a.boss["level"]and b["level"]then b[
"isNewBoss"]=a.boss["level"]<b["level"]end a.boss=b sendNotification(g.netConst.SC_BOSS_OPEN_BOSS,b)end function
checkIsOpenBoxTime(a)local b=a.dbConfigData if not b or type(b["exist_time"])~="table"or not b["exist_time"][2]then
return false end local c=g.timeUtil:getToday0AmTimeStamp(g.timeManager:getServerTime())local d=tonumber(b["box_exist_cd"
])or 0 local e=tonumber(g.timeUtil:getSecondByStr(b["exist_time"][2]))or 0 local f=c+e local h=c+d+e return f<=g.
timeManager:getServerTime()and h>g.timeManager:getServerTime()end function getOpenBoxLimitNumByRank(a)local b=a.
dbConfigData["open_num"]if not a.atker["rank"]or tonumber(a.atker["rank"])==0 then return b end for c,d in pairs(a.
kill_uid)do if tonumber(d["kill_uid"])==g.mainData.userdata.uid then b=b+1 end end local e=a:getRewardPreviewListData()
for f,h in ipairs(e)do if h["rank"][1]<=a.atker["rank"]and h["rank"][2]>=a.atker["rank"]then b=h["openBox_num"]+b return
b end end return b end function startTime(a,b)if b<1 then return end a:stopTime()a.isAtkCd=true local c=function()a:
onTime()end a.timeId=g.timerManager:addTimer(b,c)end _B(_M,"stopTime",3698)function onTime(a)a:stopTime()a.isAtkCd=false
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.CAMPAIGN_BOSS})end function checkRedPointShow(a)
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_52)then return false end local b=g.mainData.
shopArenaData:checkReward()if b then return true end local c=a:checkIsOpenBoxTime()if c then if a.atker and a.atker[
"open_box_num"]then return a.atker["open_box_num"]<a:getOpenBoxLimitNumByRank()end end local d=a:checkBossOpenTime()if d
then a.attacklimit=a:getAttackNumCdByUserLv()if type(a.atker)=="table"and a.atker["attack_num"]and a.attacklimit<=a.
atker["attack_num"]then return false end end if not a.isAtkCd and not d then return false end return not a.isAtkCd end
function getAttackNumCdByUserLv(a)if not a.dbConfigData then return 0 end return g.util.getCostByTimes(a.dbConfigData[
"attack_num"],g.mainData.userdata.level)end _B(_M,"getRewardPreviewListData",6010)function checkBossOpenTime(a)if not a.
dbConfigData then return true end local b=g.timeManager:getServerTime()local c=g.timeUtil:getToday0AmTimeStamp(b)local d
=g.timeUtil:getSecondByStr(a.dbConfigData["exist_time"][1])+c local e=g.timeUtil:getSecondByStr(a.dbConfigData[
"exist_time"][2])+c return d<=g.timeManager:getServerTime()and e>g.timeManager:getServerTime()end function
getFiendOpenLessTime(a)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_52)then return 0 end if not
a.isok then return 0 end local b=a.dbConfigData if b==nil then b=g.databaseManager.fiendConfigReader:getRowById(1)end
local c=g.timeUtil:getToday0AmTimeStamp(g.timeManager:getServerTime())local d=c+g.timeUtil:getSecondByStr(b["exist_time"
][1])if d<=0 then d=c+g.timeUtil:getSecondByStr(b["exist_time"][1])+86400 end return d end function getOpenSwitchEnums(a
)return{g.openSwitchConst.NODE_52}end end)_R("game/gamedata/BrochureBookData",function(...)module(...,_SC"BindableData",
_PS)FormationTipUtil=_RM"heroFormation.FormationTipUtil"ItemConsts=_RC"ItemConsts"BrochureUpgradeConst=_RC
"BrochureUpgradeConst"_brochure_point=nil _book_list=nil _book_num=nil function ctor(a)a._book_list={}a._book_num=0
regNotification(g.noteConst.BAG_DATA_CHANGE,a.onGetBrochure,a)end function toString(a)return"BrochureBookData"end
function methodName(a)return g.netConst.CS_GOD_ANIMAL_GETBASEDATA end function methodArgs(a)return{"brochure"}end
function parseData(a,b)if type(b)~="table"then return end for c,d in pairs(type(b.va_tids)=="table"and b.va_tids or{})do
a._book_list[d]=true for e,f in pairs(a:getRelatedIds(d))do a._book_list[f]=true end local h=g.databaseManager.
brochureStrengthenConfigReader:getAddPointNeedLevel(BrochureUpgradeConst.TYPE_BOOK)local i=g.itemFactory:getRecord(d)
local j=i["if_exp"]if i["quality"]>=h and j~=1 and not(i.before_red or i.before_gold)then a._book_num=a._book_num+1 end
end end function getRelatedIds(a,b)local c=g.itemFactory:getRecord(b)local d={b}if c.before_red then table.insert(d,c.
before_red)end if c.after_red then table.insert(d,c.after_red)end if c.before_gold then table.insert(d,c.before_gold)
local e=g.itemFactory:getRecord(c.before_gold)if e.before_red then table.insert(d,e.before_red)end if e.after_red then
table.insert(d,e.after_red)end end if c.gold_id then table.insert(d,c.gold_id)local f=g.itemFactory:getRecord(c.gold_id)
if f.before_red then table.insert(d,f.before_red)end if f.after_red then table.insert(d,f.after_red)end end return d end
function onGetBrochure(a,b)local c=b.data.send_data local d=c["add"][ItemConsts.ITEM_TYPE_BROCHURE]if d then a:
checkBrochureBook(d)end end function checkBrochureBook(a,b)if not b then return end local c=g.databaseManager.
brochureStrengthenConfigReader:getAddPointNeedLevel(BrochureUpgradeConst.TYPE_BOOK)local d,e=g.databaseManager.
brochureStrengthenReader:getNextIdByTypeAndValue(BrochureUpgradeConst.TYPE_BOOK,a._book_num)local f=""for h,i in pairs(b
)do if not a._book_list[h]then for j,k in ipairs(a:getRelatedIds(h))do a._book_list[k]=true end local l=g.itemFactory:
getRecord(h)local m=l["if_exp"]local n=l.before_gold local o if l["quality"]>=c and m~=1 and not(l.before_red or l.
before_gold)then a._book_num=a._book_num+1 f=l["name"]end end end if d and a._book_num>=e then local p=g.databaseManager
.brochureStrengthenReader:getAddValueById(d)local q=string.format(lang("translate_1568"),p)local r={q}local s={
brochureBook=r,bookName=f}g.tipsManager:showAttributeChangeTips(s)end end function checkIsInBook(a,b)if a._book_list
then return a._book_list[b]end end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_117}end end)_R(
"game/gamedata/BrochureCopyData",function(...)module(...,_SC"BindableData",_PS)RpNode=_RS"redPoint.RpNode"function
toString(a)return"brochureCopyData"end function ctor(a)super.ctor(a)a.isEnter=false a.redP=false end function
methodName(a)return g.netConst.CS_BROCHURECOPY_GETINFO end function parseData(a,b)a.copyLen=#(g.databaseManager.
brochureCopyMainReader:getAllIds())if type(b)=="table"and b.isOpen then local c={}for d,e in pairs(b.hero_gift)do c[
tonumber(d)]=e end for f,h in pairs(b)do a[f]=h end a.hero_gift=c if a.progress<=a.copyLen and a.challenge_num>0 then a.
redP=true end a.sweep_data={}for i,j in pairs(b.sweep_data)do a.sweep_data[tonumber(i)]=j end else a.isOpen=false a.
hero_gift={}end a:push2FixedTimeRefreshNoDelay()end function fixedTimeRefreshNoDelay(a)a:resetState()if a.isEnter then g
.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_1349"))end end function getOpenSwitchEnums(a)return{g.
openSwitchConst.NODE_117}end function setRedPoint(a,b)a.redP=b sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{
key=g.menuConst.CAMPAIGN_BROCHURECOPY})end function getRedPoint(a)return a.redP end end)_R(
"game/gamedata/BrochureUpgradeData",function(...)module(...,_SC"BindableData",_PS)brochure_upgrade_map=nil
brochure_upgrade_ids=nil function toString(a)return"BrochureUpgradeData"end function methodName(a)return
"brochureStrategy.getInfo"end function ctor(a)super.ctor(a)a.brochure_upgrade_level=1 a.brochure_upgrade_map={}a.
brochure_upgrade_ids={}a.base_max=0 a.upgrade_max=0 a.upgrade_pre_max=0 a:setCalculateFlag()end function parseData(a,b)
if type(b)~="table"then return end local c=g.databaseManager.brochureStrengthenConfigReader:getBaseIds()or{}a.base_max=#
c local d=g.databaseManager.brochureStrengthenConfigReader:getUpgradeIds()or{}a.upgrade_max=#d local e=g.databaseManager
.brochureStrengthenConfigReader:getPreUpgradeIds()or{}a.upgrade_pre_max=#e a.brochure_upgrade_level=tonumber(b[
"brochure_strategy_level"])or 1 a.brochure_upgrade_map={}for f=1,a.base_max do a.brochure_upgrade_map[f]=0 end local h=
type(b["va_brochure_strategy"])=="table"and b["va_brochure_strategy"]or{}for i,j in ipairs(h)do a.brochure_upgrade_map[i
]=tonumber(j)or 0 end a.brochure_upgrade_ids=type(b["va_get_brochure_strategy"])=="table"and b[
"va_get_brochure_strategy"]or{}if a._reg==nil then a:regPushback()a._reg=true end end function regPushback(a)g.network:
regPushCallback("re.brochureStrategy.addStrategy",function(b,c)a:onpushReceiveData(b,c)end,true)end function
onpushReceiveData(a,b,c)for d,e in ipairs(b)do local f=g.databaseManager.brochureStrengthenReader:getRowById(e)g.
mainData.userdata:addBrochurePoint(f["strategy"])g.tipsManager:showTextTips(string.format(lang("translate_1570"),f[
"strategy"]),nil,nil,nil,3)a:insertActUpgradeId(e)end end function insertActUpgradeId(a,b)table.insert(a.
brochure_upgrade_ids,b)end function upgradeLevel(a)a.brochure_upgrade_level=a.brochure_upgrade_level+1 for b=1,a.
base_max do a.brochure_upgrade_map[b]=0 end a:setCalculateFlag()end function createAttrData(a)local b={}local c=
tonumber(a.brochure_upgrade_level)or 1 local d=tonumber(a.base_max)or#(g.databaseManager.brochureStrengthenConfigReader:
getBaseIds()or{})a.base_max=d a.brochure_upgrade_map=type(a.brochure_upgrade_map)=="table"and a.brochure_upgrade_map or{
}for e=1,c-1 do for f=1,d do local h=g.databaseManager.brochureStrengthenConfigReader:
getStrengthenMaxAddByLevelAndIndex(e,f)if b[f]==nil then b[f]=h else b[f]=b[f]+h end end end for i,j in ipairs(a.
brochure_upgrade_map)do if b[i]==nil then b[i]=j else b[i]=b[i]+j end end local k={}local l=g.databaseManager.
brochureStrengthenConfigReader:getBaseIds()or{}for m,n in ipairs(l)do table.insert(k,{n,b[m]})end return k end function
createUpgradeAttrData(a,b)local c=0 if b then c=1 end local d={}local e=tonumber(a.brochure_upgrade_level)or 1 local f=
tonumber(a.upgrade_max)or#(g.databaseManager.brochureStrengthenConfigReader:getUpgradeIds()or{})a.upgrade_max=f for h=1,
e-1-c do for i=1,f do local j=g.databaseManager.brochureStrengthenConfigReader:getUpgradeAddByLevelAndIndex(h,i)if d[i]
==nil then d[i]=j else d[i]=d[i]+j end end end local k={}local l=g.databaseManager.brochureStrengthenConfigReader:
getUpgradeIds()for m,n in ipairs(l)do table.insert(k,{n,d[m]or 0,m})end return k end function createPreUpgradeAttrData(a
,b)local c=0 if b then c=1 end local d={}for e=1,a.brochure_upgrade_level-1-c do for f=1,a.upgrade_pre_max do local h=g.
databaseManager.brochureStrengthenConfigReader:getPreUpgradeAddByLevelAndIndex(e,f)if d[f]==nil then d[f]=h else d[f]=d[
f]+h end end end local i={}local j=g.databaseManager.brochureStrengthenConfigReader:getPreUpgradeIds()for k,l in ipairs(
j)do table.insert(i,{l,d[k]or 0,k,true})end return i end function getAttrData(a)return a:createAttrData()end function
getBaseUpgradeAttrData(a,b)return a:createUpgradeAttrData(b)end function getPreUpgradeAttrData(a,b)return a:
createPreUpgradeAttrData(b)end function getUpgradeAttrData(a)local b={}for c,d in ipairs(a:getBaseUpgradeAttrData())do
table.insert(b,d)end for e,f in ipairs(a:getPreUpgradeAttrData())do table.insert(b,f)end return b end function
getBeforeUpgradeAttrData(a)local b={}for c,d in ipairs(a:getBaseUpgradeAttrData(true))do table.insert(b,d)end for e,f in
ipairs(a:getPreUpgradeAttrData(true))do table.insert(b,f)end return b end function setCalculateFlag(a)a._calculateFlag=
true end function getAttr(a,b)if(a._calculateFlag==true)then a._calculateFlag=false a.total_attrMap={}local c={}local d=
{}local e={}g.attrUtil:addAttrs(c,a:getAttrData())g.attrUtil:addAttrs(d,a:getPreUpgradeAttrData())g.attrUtil:addAttrs(e,
a:getBaseUpgradeAttrData())for f,h in pairs(c)do c[f]=h*(1+(d[f]or 0)/10000)end g.attrUtil:combineAttrs(a.total_attrMap,
c)g.attrUtil:combineAttrs(a.total_attrMap,e)end return a.total_attrMap[b]end _B(_M,"getUpgradeStatus",3996)function
getExpData(a)local b={}local c=a.brochure_upgrade_level local d=g.databaseManager.brochureStrengthenConfigReader local e
=d:getBaseIds()for f,h in ipairs(e)do local i=d:getStrengthenAddByLevelAndIndex(c,f)local j=d:
getStrengthenMaxAddByLevelAndIndex(c,f)local k=(a.brochure_upgrade_map and a.brochure_upgrade_map[f])or 0 table.insert(b
,{type=h,value=k,index=f,max=j,add=i})end return b end function redPointStatus(a)if not g.mainData.openSwitchData:
isAlreadyOpen(g.openSwitchConst.NODE_117)then return false end local b=g.databaseManager.brochureStrengthenConfigReader
if a.brochure_upgrade_level>=b:getConfig()["upgrade_limit"]then return false end if a:getUpgradeStatus()then local c=b:
getUpgradeCostByLevel(a.brochure_upgrade_level)if g.mainData.userdata:getBrochurePoint()>=c then return true end else
local d=b:getStrengthenCostByLevel(a.brochure_upgrade_level)if g.mainData.userdata:getBrochurePoint()>=d then return
true end end return false end function checkRedPoint(a)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g
.menuConst.NOTE_BROHURE_UPGRADE_STATE,isShow=a:redPointStatus()})end end)_R("game/gamedata/CelebrityData",function(...)
module(...,_SC"BindableData",_PS)CelebrityDto=_RS"celebrity.CelebrityDto";CopyChapterInfoDto=_RS
"copy.CopyChapterInfoDto"CopyInfoDto=_RS"copy.CopyInfoDto"BitArray=require("lib.BitArray")_visitList=nil;function
methodName(a)return g.netConst.CS_CELEBRITY_PASSTIMES end _B(_M,"methodArgs",37)function toString(a)return
"CelebrityData"end function parseData(a,b)if type(b)~="table"then if Logger and Logger.showWarning then Logger.
showWarning(tostring(a:methodName()).."请求没有回来数据")end return end g.mainData.copyData.celebrityChapterList=g.mainData.
copyData.celebrityChapterList or{}local c=g.mainData.copyData.celebrityChapterList;g.mainData.copyData._copyList=g.
mainData.copyData._copyList or{}local d={};local e=g.databaseManager.celebrityReader:getAllIds();for f,h in pairs(e)do
local i=g.databaseManager.celebrityReader:getInfoById(h);d[i.strongh_id]=true;end for j,k in pairs(d)do j=tonumber(j);
local l=b[tostring(j)]or{};local m=CopyChapterInfoDto:new();m.id=j;m.copyIds={};m.starNum=tonumber(l["star"])or 0;m.
gotRewards=BitArray:new();local n=g.databaseManager.copyChapterReader:getCopyChapterInfoById(j);if n and type(n.copyIds)
=="table"then local o=0 local p=tonumber(l["pass_strongh"])or 0;if p<#n.copyIds then p=p+1 isAdd=true end for q=1,p do
local r=n.copyIds[q];m.copyIds[q]=tonumber(r)local s=CopyInfoDto:new()s.id=tonumber(r)s.resetNum=l["reset"]or 0;s.
starNum=l["starNum"]or 0;local t=g.databaseManager.copyReader:getCopyInfoById(r).chanllengeTimesLimit;local u=g.
databaseManager.postReader:getTaskInfoById(g.mainData.userdata.post).celebrity_challenge_limit local v=l["pass"]or 0;s.
canDefeatNum=s.resetNum+u+t+-v;s.totTimes=l["times"]or 0;print("CelebrityData ,copyInfo.resetNum",u,v,s.resetNum,t,v,g.
mainData.userdata.post)g.mainData.copyData._copyList[r]=s end c[m.id]=m;end end end end)_R("game/gamedata/ChessBagData",
function(...)module(...,_SC"BindableData",_PS)ChessEquipDto=_RS"chess.ChessItemEquipDto"_equipDataMap=nil function
methodName(a)return g.netConst.CS_CHESSBAG_GETBAGINFO end function ctor(a)super.ctor(a)a._equipDataMap={}end function
cleanData(a)a._equipDataMap={}end function parseData(a,b)if type(b)~="table"or b.ret~="ok"then if b.ret==
"not_in_match_time"then end return end a:cleanData()a._equipDataMap={}local c=b.data or{}for d,e in pairs(c)do local f=a
:_createEequipDto(d,e)a._equipDataMap[d]=f end a:_regSc()end function _regSc(a)if a._regScTag==true then return end a.
_regScTag=true g.network:regPushCallback(g.netConst.SC_CHESSBAG_CHANGE,function(b)a:_scChessBagChangeHandler(b)end)end
function _scChessBagChangeHandler(a,b)local c=b or{}for d,e in pairs(c)do if next(e)==nil then a._equipDataMap[d]=nil
else local f=a:_createEequipDto(d,e)f.isNew=true a._equipDataMap[d]=f end end sendNotification(g.noteConst.
NOTE_CHESS_BAG_CHANGE)end function _createEequipDto(a,b,c)local d=ChessEquipDto:new()d:setData(c,b)return d end function
getEquipDataTb(a)local b={}for c,d in pairs(a._equipDataMap)do table.insert(b,d)end return b end function
getEquipDataMap(a)return a._equipDataMap end end)_R("game/gamedata/ChessData",function(...)module(...,_SC"BindableData",
_PS)ChessPlayerDto=_RS"chess.ChessPlayerDto"ChessHeroShopData=_RM"chess.heroShop.ChessHeroShopData"ChessFightData=_RM
"chess.chessMain.data.ChessFightData"ChessUnionDto=_RS"chess.ChessUnionDto"ChessHeroDto=_RS"chess.ChessHeroDto"
ChessConst=_RC"ChessConst"points=nil goldCoin=nil exp=nil hp=nil gameId=nil gameIdState=nil _matchStartTime=nil
_matchReadyFinshTime=nil _round=nil winNum=nil loseNum=nil peaceNum=nil chessHeroShopData=nil _chessFormationData=nil
chessFightData=nil timeState=nil _chessUnionMap=nil _redayStartTime=nil _fightStartTime=nil _rankData=nil function
methodName(a)return g.netConst.CS_CHESS_GETINGO end _B(_M,"getOpenSwitchEnums",37)function ctor(a)super.ctor(a)a.point=0 a.points=0 a.exp=0 a.hp=100 a.gameId=0 a.gameIdState=1 a._round=1 a.winNum=0 a.loseNum=0 a.peaceNum=0 a._chessFormationData={}a._chessUnionMap={}a._rankData={}a._bagData={}a.goldCoin=0 a.chessHeroShopData=ChessHeroShopData:ins()a.chessFightData=ChessFightData:ins()a:_regSc()end function
parseData(a,b)a:freshInfo(b)end function freshInfo(a,b)if type(b)~="table"then return end a.points=b.point a.gameId=b.
game_id or 0 a.gameIdState=b.is_over or 1 if a.gameId==0 then return end a._round=b.round or 1 local c=b.round_count a.
winNum=c.win_num or 0 a.loseNum=c.lose_num or 0 a.peaceNum=c.eco_num or 0 a.timeState=b.status a._redayStartTime=b.
round_start_time a._fightStartTime=b.round_battle_time a.goldCoin=b.gold a.hp=b.hp a.exp=b.exp a.chessFightData:
freshFormationData(b.va_formation)a.chessFightData:freshHasHeroData(b.va_pool)a.chessFightData:setPlayerData(b.va_member
)a.chessFightData:freshEnemyDto(b.enemy)a.chessFightData:setFightData(b.va_brid)a.chessHeroShopData:freshInfo(b.va_shop)
a:freshUnion()end function _regSc(a)if a._regScTag then return end a._regScTag=true g.network:regPushCallback(g.netConst
.SC_CHESS_MATCH_SUCCESS,function(b)a:_matchSuccessHandler(b)end)g.network:regPushCallback(g.netConst.SC_CHESS_MATCH_FAIL
,function(b)a:_matchFailHandler(b)end)g.network:regPushCallback(g.netConst.SC_CHESS_READY,function(b)a:_scReadyHandle(b)
end)g.network:regPushCallback(g.netConst.SC_CHESS_READY_TIMEOUT,function(b)a:_readyTimeOutHandler(b)end)g.network:
regPushCallback(g.netConst.SC_CHESS_READY_ALLSUCCESS,function(b)a:_scAllReadyHandler(b)end)end function
_readyTimeOutHandler(a)sendNotification(g.noteConst.NOTE_CHESS_READY_TIMEOUT)end function _matchSuccessHandler(a,b)a.
chessFightData:setPlayerData(b)sendNotification(g.noteConst.NOTE_CHESS_MATCH_SUCCESS)end function _matchFailHandler(a)
sendNotification(g.noteConst.NOTE_CHESS_MATCH_FAILD)end function _scReadyHandle(a,b)a.chessFightData:freshReadyState(b)
sendNotification(g.noteConst.NOTE_CHESS_READY_STATE_CHANGE)end function _scAllReadyHandler()sendNotification(g.noteConst
.NOTE_CHESS_ALL_READY_SUCCESS)end function chessIsOpen(a)if not a:isInOpenTime()then return false end return true end
function isInOpenTime(a)local b=g.databaseManager.chessConfigReader:getDbByKey("open_time")local c=g.timeManager:
getServerTime()local d=g.timeUtil:getToday0AmTimeStamp(c)for e,f in pairs(b)do local h=d+g.timeUtil:getSecondByStr(f[1])
local i=d+g.timeUtil:getSecondByStr(f[2])if c>h and c<i then return true,{starTime=h,endTime=i}end end return false end
function isOverGame(a)return a.gameIdState==1 end function getHasReadyNum(a)return a.chessFightData:getHasReadyNum()end
function getPlayers(a)return a.chessFightData:getPlayerData()end function isAllReady(a)return a.chessFightData:
isAllReady()end function getMatchStartTime(a)return a._matchStartTime end function matchSuccess(a,b)a._matchStartTime=b.
start_time end function readySuccess(a,b)a.chessFightData:freshReadyState(b)end function getCruEnemyDto(a)return a.
chessFightData:getEnemyDto()end function getMyDto(a)return a.chessFightData:getMyDto()end function getRound(a)return a.
_round or 1 end function getRedayStartTime(a)return a._redayStartTime end function getFightStartTime(a)return a.
_fightStartTime end function getFightRecordNum(a)return{a.winNum,a.loseNum,a.peaceNum}end function getHasNumByHid(a,b)
return a.chessFightData:getHasNumByHid(b)end function getFormationHeroData(a)return a.chessFightData:
getFormationHeroData()end function getHasHeroData(a)return a.chessFightData:getHasHeroData()end function
getCurFightData(a)return a.chessFightData:getFightDataByRound(a._round)end function getLevel(a)local b=a.exp or 0 if a.
_levelExpTb==nil then a._levelExpTb=g.databaseManager.chessConfigReader:getDbByKey("player_level_exp")end local c=nil
for d,e in pairs(a._levelExpTb)do if b<e[2]then c=e[1]-1 break end end if c==nil then c=a._levelExpTb[#a._levelExpTb][1]
end local f=g.databaseManager.chessConfigReader:getDbByKey("max_level")if c>f then c=f end return c end function
alertGoldCoin(a,b)a.goldCoin=a.goldCoin+b local c=a.chessFightData:getMyDto()c:setGoldCoin(a.goldCoin)end function
slertExp(a,b)a.exp=a.exp+b local c=a.chessFightData:getMyDto()c:setExp(a.exp)end function buyExpSuccess(a,b,c)a:
alertGoldCoin(b)a:slertExp(c)end function freshUnion(a)a._chessUnionMap={}local b=a:getFormationHeroData()local c={}
local d={}for e,f in pairs(b)do for g,h in pairs(f.record.hero_union)do if c[h]==nil then c[h]=1 else if d[f.hid]==nil
then c[h]=c[h]+1 end end end d[f.hid]=true end for i,j in pairs(c)do local k=ChessUnionDto:new()k:setData({id=i,num=j})a
._chessUnionMap[i]=k end end function getUnionData(a)return a._chessUnionMap or{}end function buyHeroSuccess(a,b)a.
chessFightData:freshFormationData(b.va_formation)a.chessFightData:freshHasHeroData(b.va_pool)a.chessHeroShopData:
freshInfo(b.va_shop)end function sellHeroSuccess(a,b)a.chessFightData:freshFormationData(b.va_formation)a.chessFightData
:freshHasHeroData(b.va_pool)a:freshUnion()end function setRankData(a,b)a._rankData={}for c,d in pairs(b)do local e={}e.
playerDto=ChessPlayerDto:new()e.playerDto:setData(d.va_info)e.heros={}local f=d.formation_info or{}for g,h in pairs(f)do
if h.hid~=0 then local i=ChessHeroDto:new()i:setData(h)e.heros[tonumber(g)]=i end end e.unions={}f=d.union_info or{}for
j,k in pairs(f)do local l=ChessUnionDto:new()l:setData(k)table.insert(e.unions,l)end e.rank=tonumber(d.rank)table.
insert(a._rankData,e)end table.sort(a._rankData,function(a,b)return a.rank<b.rank end)end function getRankData(a)return
a._rankData end function setPointRankData(a,b)a._pointRankData={}a._myPointDto=ChessPlayerDto:new()a._myPointDto:
setData(b.myrank.va_extra or{})for c,d in pairs(b.other)do local e={}e.rank=d.rank e.playerDto=ChessPlayerDto:new()e.
playerDto:setData(d.va_extra)table.insert(a._pointRankData,e)end table.sort(a._pointRankData,function(a,b)return a.rank<
b.rank end)end function getPointRankData(a)return a._pointRankData end function getRankPointDto(a)return a._myPointDto
end end)_R("game/gamedata/ChickenCityData",function(...)module(...,_SC"BindableData",_PS)chickenCityConst=_RC
"ChickenCityConst"chickenCityAreaDto=_RS"chickenCity.ChickenCityAreaDto"ChickenCityHeroDto=_RS
"chickenCity.ChickenCityHeroDto"_firstStarTime=nil _enlistStartTime=nil _enlistFinishTime=nil _normalStartTime=nil
_honourStartTime=nil _honourFinishTime=nil _restFinishTime=nil _foreshowStartLeastTime=nil _foreshowEndLeastTime=nil
_enlistLastTime=nil _normalFightLastTime=nil _normalRewardLastTime=nil _normalChickenCount=nil _honourfightLastTime=nil
_honourRewardLastTime=nil _honourChickenCount=nil _restLastTime=nil _isEnlist=nil _isOut=nil _areaId=nil _areaPos=nil
_hasBuyNum=nil _challengeNum=nil _restoreLastFinishTime=nil _buffAreaIds=nil _heroDto=nil _gameAreaMap=nil _outAreaMap=
nil _round=nil _curWheel=nil _lastFreshBattleTime=nil _newsDataList=nil _rankDataList=nil NEWS_MAX_NUM=15 RANK_NAX_NUM=5
_rp_time=nil _noServerData=false function methodName(a)return g.netConst.CS_CHICKEN_CITY_GETINFO end function
getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_135}end function _switchNodeOpen(a,b)local c=b.data for d,e in pairs(
c)do if e==g.openSwitchConst.NODE_135 then a:_freshInfo()end end end function _addOpenTimeTriger(a)if a._openTrrigeTimer
then return end local b=a._firstStarTime-g.timeManager:getServerTime()local c=function()if g.mainData.openSwitchData:
isAlreadyOpen(g.openSwitchConst.NODE_135,false)then a:_freshInfo()end if a._openTrrigeTimer then g.timerManager:
removeTimer(a._openTrrigeTimer)a._openTrrigeTimer=nil end end if b>0 then a._openTrrigeTimer=g.timerManager:addTimer(1,
nil,c,b,nil,nil,0)end end _B(_M,"_testTimeLog",2)function _freshInfo(a,b)g.network:sendMsg(g.netConst.
CS_CHICKEN_CITY_GETINFO,function(c,d)a:parseData(c)if b then b()end end)end function ctor(a)super.ctor(a)a._gameMapId=1
a._outMapId=2 a._noServerData=false regNotification(g.noteConst.OPENSWITCH_OPEN_NOTE,a._switchNodeOpen,a)end function
parseData(a,b)Logger.showInfo("ChickenCityData-=-%s",b)a:_initConfigTime()a._firstStarTime=tonumber(a._firstStarTime)or
0 if g.timeManager:getServerTime()<a._firstStarTime then a:_addOpenTimeTriger()return end b=b or{}if next(b)==nil then a
._noServerData=true return end a._noServerData=false local c=b.map a:_initTime(c.begin_date)a._round=c.round or 0 local
d=c.special or{}a._buffAreaIds={}for e,f in pairs(d)do local h=f.area..f.position local i={}i[f.buff]=f.buff a.
_buffAreaIds[h]={areaId=f.area,pos=f.position,buffIds=i}end if not a._gameAreaMap then a._gameAreaMap={}local j=g.
databaseManager.chickenCityMapReader:getRowById(a._gameMapId)local k=j.map_city_id for l,m in pairs(k)do local n=
chickenCityAreaDto:new({id=m})a._gameAreaMap[m]=n end else for o,p in pairs(a._gameAreaMap)do p:setAreaState(
chickenCityConst.AREA_STATE_NORAL)end end local q=c.map or{}a:_freshState(a._gameAreaMap,q,chickenCityConst.
AREA_STATE_HASOUT,true)q=c.reward or{}a:_freshState(a._gameAreaMap,q,chickenCityConst.AREA_STATE_REWARD,true)q=c.prepare
or{}a:_freshState(a._gameAreaMap,q,chickenCityConst.AREA_STATE_WILLOUT,true)if not a._outAreaMap then a._outAreaMap={}
local r=g.databaseManager.chickenCityMapReader:getRowById(a._outMapId)local s=r.map_city_id for t,u in pairs(s)do local
v=chickenCityAreaDto:new({id=u})a._outAreaMap[u]=v end end local w=b.user or{}if next(w)==nil then a._isEnlist=false
else a._isEnlist=true end a._isOut=w.player_type or 0 a._areaId=w.area a._areaPos=w.position a._hasBuyNum=w.buy_num or 0
a._challengeNum=w.challenge_num or 0 a._lastFreshBattleTime=w.update_fmt_time or 0 local x=w.challenge_time or g.
timeManager:getServerTime()local y=g.databaseManager.chickenConfigReader:getDbByKey("reply")a._restoreLastFinishTime=x+y
a._newsDataList={}a:_initRankList(b.rankList)if not a._isSc then a._isSc=true g.network:regPushCallback(g.netConst.
SC_CHICKEN_CITY_GETMYPOSITION,function(b)a:_freshPosition(b)end)g.network:regPushCallback(g.netConst.
SC_CHICKEN_CITY_NEWS,function(b)a:_freshNews(b)end)g.network:regPushCallback(g.netConst.SC_CHICKEN_CITY_AUTO_REGISTER,
function(b)a:_freshInfo()end)end if a._isEnlist then a:_addReBackPointTimer()end a:_addTimeTriger()a._curWheel=a:
getCurWheel()a:checkChickenCityRed()end function _freshState(a,b,c,d,e)for f,g in pairs(c)do if b[g]then if e then b[g]:
setAreaState(d)else b[g]:setOutAreaState(d)end end end end function _freshPosition(a,b)a:setPlayerAreaPos(b.area,b.
position)end function _initConfigTime(a)local b=g.databaseManager and g.databaseManager.chickenConfigReader or nil if
not b or type(b.getDbByKey)~="function"then return end a._firstStarTime=g.timeUtil:getSecondByString(b:getDbByKey(
"first_time"))a._enlistLastTime=g.databaseManager.chickenConfigReader:getDbByKey("login_time")a._manualEnlistLastTime=g.
databaseManager.chickenConfigReader:getDbByKey("login_time_manual")a._normalFightLastTime=g.databaseManager.
chickenConfigReader:getDbByKey("knockout_time")a._normalRewardLastTime=g.databaseManager.chickenConfigReader:getDbByKey(
"knockout_award_time")a._normalChickenCount=g.databaseManager.chickenConfigReader:getDbByKey("day")[1]a.
_honourfightLastTime=g.databaseManager.chickenConfigReader:getDbByKey("honer_time")a._honourRewardLastTime=g.
databaseManager.chickenConfigReader:getDbByKey("honer_award_time")a._honourChickenCount=g.databaseManager.
chickenConfigReader:getDbByKey("day")[2]a._restLastTime=g.databaseManager.chickenConfigReader:getDbByKey("rest_time")end
function _initTime(a,b)if b==nil then return end a._enlistStartTime=b a._enlistFinishTime=a._enlistStartTime+a.
_enlistLastTime a._manualEnlistFinishTime=a._enlistStartTime+a._manualEnlistLastTime a._normalStartTime=a.
_enlistFinishTime a._honourStartTime=a._normalStartTime+a:getNormalAllTime()a._honourFinishTime=a._honourStartTime+a:
getHonourAllTime()a._restFinishTime=a._honourFinishTime+a._restLastTime end function getNormalAllTime(a)return(a.
_normalFightLastTime+a._normalRewardLastTime)*a._normalChickenCount end function getHonourAllTime(a)return(a.
_honourfightLastTime+a._honourRewardLastTime)*a._honourChickenCount end function isOpen(a)if not g.mainData.
openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_135,false)then return false,lang("translate_2244")end if a.
_noServerData then return false,lang("translate_2673")end local b=g.timeManager:getServerTime()return a:_stateByTime(b)
end function _stateByTime(a,b)if g.mainData.userdata.chickencity_close then return false,chickenCityConst.
CHICKEN_PROGRESS_NOTOPEN end local c=b if c<a._firstStarTime then return false,chickenCityConst.CHICKEN_PROGRESS_NOTOPEN
end if c>=a._honourFinishTime and c<a._restFinishTime then return false,chickenCityConst.CHICKEN_PROGRESS_REST end if c
>=a._enlistStartTime and c<a._enlistFinishTime then local d=chickenCityConst.CHICKEN_ENLISH_MANUAL if c>a.
_manualEnlistFinishTime then d=chickenCityConst.CHICKEN_ENLISH_AUTO end return true,chickenCityConst.
CHICKEN_PROGRESS_ENLISH,d end if c>=a._normalStartTime and c<a._honourStartTime then return true,chickenCityConst.
CHICKEN_PROGRESS_NORMAL end if c>=a._honourStartTime and c<a._honourFinishTime then return true,chickenCityConst.
CHICKEN_PROGRESS_HONOURL end return false,lang("translate_2245")end function _addTimeTriger(a)if a._trrigeTimer then
return end local b,c=a:isOpen()if b then a:_addRoundingTimeTriger()else if c==chickenCityConst.CHICKEN_PROGRESS_REST
then a:_addRestTimeTriger()return end end end function _addRestTimeTriger(a)local b=g.timeManager:getServerTime()local c
=a._restFinishTime-b if c>0 then local d=function()a:_resEndFreshData()end local e=function()c=c-1 end a._trrigeTimer=g.
timerManager:addTimer(1,e,d,c,nil,nil,0)else end end function _addRoundingTimeTriger(a)local b=a:getFinishTime()local c=
g.timeManager:getServerTime()local d=b-c a._foreshowEndLeastTime,a._foreshowStartLeastTime=a:_getForeshowLeastTime()
local e=function()d=d-1 a:_perSecCallBack()end local f=function()a:_roundingTimeTrigerFinish()end a._trrigeTimer=g.
timerManager:addTimer(1,e,f,d,nil,nil,0)end function _perSecCallBack(a)if a._foreshowEndLeastTime and a.
_foreshowEndLeastTime<=0 then a:_rewarTimeFresh()a._foreshowEndLeastTime=nil else if a._foreshowEndLeastTime then a.
_foreshowEndLeastTime=a._foreshowEndLeastTime-1 end end if a._foreshowStartLeastTime and a._foreshowStartLeastTime<=0
then a:_foreshowTimeFresh()else if a._foreshowStartLeastTime then a._foreshowStartLeastTime=a._foreshowStartLeastTime-1
end end end function _roundingTimeTrigerFinish(a)a:_removeTimerTriger()a:_roundingEndFreshData()a:_addTimeTriger()a:
_freshInfo(function()sendNotification(g.noteConst.NOTE_CHICKENCITY_ROUND_END)end)end _B(_M,"_removeTimerTriger",2572)
function _rewarTimeFresh(a)for b,c in pairs(a._gameAreaMap)do if c.areaState==chickenCityConst.AREA_STATE_WILLOUT then c
:setAreaState(chickenCityConst.AREA_STATE_HASOUT)end end if a:isOutByAreaId(a._areaId)then a._isOut=1 end
sendNotification(g.noteConst.NOTE_CHICKENCITY_REWARD_TIME)end function _foreshowTimeFresh(a)if a._curWheel>=a.
_normalChickenCount+a._honourChickenCount then return end a._curWheel=a._curWheel+1 a._foreshowEndLeastTime,a.
_foreshowStartLeastTime=a:_getForeshowLeastTime()if not a._foreshowTimeFreshTag then a._foreshowTimeFreshTag=true a:
_freshInfo(function()a._foreshowTimeFreshTag=false sendNotification(g.noteConst.NOTE_CHICKENCITY_FORESHOW_TIME)end)end
end function getForeshowFinishTime(a)return a._foreshowEndLeastTime or 0 end function getNextForeshowStartTime(a)return
a._foreshowStartLeastTime or 0 end function isRewarding(a)local b,c=a:isOpen()if not b then return false end local d=g.
timeManager:getServerTime()local e=g.timeManager:getServerTime()if c==chickenCityConst.CHICKEN_PROGRESS_NORMAL then
local f=a:getNormalRountCount()local h=a._enlistStartTime+a._enlistLastTime+(f-1)*(a._normalFightLastTime+a.
_normalRewardLastTime)+a._normalFightLastTime local i=h+a._normalRewardLastTime if e>=h and e<=i then return true end
elseif c==chickenCityConst.CHICKEN_PROGRESS_HONOURL then local j=a:getHonourRountCount()local k=a._enlistStartTime+a.
_enlistLastTime+a._normalChickenCount*(a._normalFightLastTime+a._normalRewardLastTime)k=k+(j-1)*(a._honourfightLastTime+
a._honourRewardLastTime)+a._honourfightLastTime local l=k+a._honourRewardLastTime if e>=k and e<=l then return true end
end return false end function _roundingEndFreshData(a)a._curWheel=0 a._isEnlist=false a._foreshowStartLeastTime=nil a.
_foreshowEndLeastTime=nil a:_removeRebckTimer()end function _resEndFreshData(a)a._round=a._round+1 a._curWheel=0 a.
_isEnlist=false local b=a._restFinishTime a:_initTime(b)a:_removeTimerTriger()a:_addTimeTriger()sendNotification(g.
noteConst.NOTE_CHICKENCITY_NEWROUND_START)end function getNormalRountCount(a)local b,c=a:isOpen()if b then if c==
chickenCityConst.CHICKEN_PROGRESS_NORMAL then local d=g.timeManager:getServerTime()local e=a._normalFightLastTime+a.
_normalRewardLastTime local f=d-a._normalStartTime return math.ceil(f/e)elseif c==chickenCityConst.
CHICKEN_PROGRESS_HONOURL then return a._normalChickenCount end end return 0 end function getHonourRountCount(a)local b,c
=a:isOpen()if b then if c==chickenCityConst.CHICKEN_PROGRESS_HONOURL then local d=g.timeManager:getServerTime()local e=a
._honourfightLastTime+a._honourRewardLastTime local f=d-a._honourStartTime return math.ceil(f/e)end end return 0 end _B(
_M,"getGameCount",68)function getGameAreaMap(a)return a._gameAreaMap end function getGameMapId(a)return a._gameMapId end
function getOutAreaMap(a)return a._outAreaMap end function getOutMapId(a)return a._outMapId end function
getAreaByAreaId(a,b,c)if c then return a._outAreaMap[b]end return a._gameAreaMap[b]end function getFinishTime(a)return a
._honourFinishTime end function isEnlist(a)return a._isEnlist end function getPlayerAreaPos(a)return a._areaId,a.
_areaPos end function setPlayerAreaPos(a,b,c)a._areaId=b or a._areaId a._areaPos=c or a._areaPos end function
isOutByAreaId(a,b)local c=a._gameAreaMap[b]if c and c.areaState==chickenCityConst.AREA_STATE_HASOUT then return true
else return false end end function getRoundDesc(a)local b=a:isOpen()local c=a._round if not b then c=a._round+1 end
local d=math.ceil(c/3)local e=c%3 e=e==0 and 3 or e return lang("ui_71")..d..lang("translate_2246")end function
isBuffAreaById(a,b)for c,d in pairs(a._buffAreaIds)do if b==d.areaId then return true end end return false end function
isHasBuffByKey(a,b)return a._buffAreaIds[b]end function delBuffByKeyAndId(a,b,c,d)local e=b..c local f=d or{}if a.
_buffAreaIds[e]then for g,h in pairs(f)do a._buffAreaIds[e].buffIds[h]=nil end if next(a._buffAreaIds[e].buffIds)==nil
then a._buffAreaIds[e]=nil end end end function clearBuffArea(a,b)a._buffAreaIds[b]=nil end function freshNpcBuffData(a,
b)local c=b or{}a._buffAreaIds={}for d,e in pairs(c)do local f=e.area..e.position local g={}g[e.buff]=e.buff a.
_buffAreaIds[f]={areaId=e.area,pos=e.position,buffIds=g}end end function isOut(a)return a._isOut==1 end function
_addReBackPointTimer(a)local b=g.databaseManager.chickenConfigReader:getDbByKey("point")if a._challengeNum>=b then a:
_removeRebckTimer()a._restoreLastFinishTime=0 return end if a._rebackTimer then return end local c=g.timeManager:
getServerTime()if a._restoreLastFinishTime==0 then local d=g.databaseManager.chickenConfigReader:getDbByKey("reply")a.
_restoreLastFinishTime=c+d end local e=a._restoreLastFinishTime-c if e<=0 then return end local f=function()a:
_rebackTimeEndback()end a._rebackTimer=g.timerManager:addTimer(1,nil,f,e,nil,nil,0)end function _removeRebckTimer(a)if a
._rebackTimer then g.timerManager:removeTimer(a._rebackTimer)a._rebackTimer=nil end end function _rebackTimeEndback(a)
local b=g.databaseManager.chickenConfigReader:getDbByKey("point")if a._challengeNum<b then a._challengeNum=a.
_challengeNum+1 end local c=g.databaseManager.chickenConfigReader:getDbByKey("reply")a._restoreLastFinishTime=g.
timeManager:getServerTime()+c g.timerManager:removeTimer(a._rebackTimer)a._rebackTimer=nil a:_addReBackPointTimer()end
function buyChallengeNumSucc(a,b)a._hasBuyNum=a._hasBuyNum+b a:alerChallengeNum(b)end function alerChallengeNum(a,b)a.
_challengeNum=a._challengeNum+b a:_addReBackPointTimer()end function getChallengeNum(a)return a._challengeNum end
function getRstoreLastFinishTime(a)return a._restoreLastFinishTime end function getHasBuyNum(a)return a._hasBuyNum end
function getEnlistFinishTime(a)return a._enlistFinishTime end function getDayOfCruRound(a)return a._curWheel end
function getLastFreshBattleTime(a)return a._lastFreshBattleTime end function freshBattleSucc(a,b)a._lastFreshBattleTime=
b end function getCurWheel(a)if a._curWheel then return a._curWheel end local b,c=a:isOpen()local d=0 if b then if c==
chickenCityConst.CHICKEN_PROGRESS_NORMAL then local e=g.timeManager:getServerTime()local f=a._normalFightLastTime+a.
_normalRewardLastTime local h=e-a._normalStartTime d=math.ceil(h/f)elseif c==chickenCityConst.CHICKEN_PROGRESS_HONOURL
then local i=g.timeManager:getServerTime()local j=a._honourfightLastTime+a._honourRewardLastTime local k=i-a.
_honourStartTime d=a._normalChickenCount+math.ceil(k/j)end end a._curWheel=d return a._curWheel end function
_getForeshowLeastTime(a)local b=0 local c=0 local d=0 local e=0 local f=g.timeManager:getServerTime()local h=a:
getCurWheel()if h==0 then c=a._normalStartTime+a._normalFightLastTime-f e=a._normalStartTime+a._normalFightLastTime b=a.
_normalStartTime-f d=a._normalStartTime elseif h<=a._normalChickenCount then local i=a._normalFightLastTime+a.
_normalRewardLastTime c=a._normalStartTime+h*i-f-a._normalRewardLastTime e=a._normalStartTime+h*i-a.
_normalRewardLastTime if c<0 then c=a._normalStartTime+h*i-f+a._normalFightLastTime end b=a._normalStartTime+h*i-f d=a.
_normalStartTime+(h-1)*i elseif h>a._normalChickenCount then local j=a._honourfightLastTime+a._honourRewardLastTime c=a.
_honourStartTime+(h-a._normalChickenCount)*j-f-a._honourRewardLastTime e=a._honourStartTime+(h-a._normalChickenCount)*j-
a._honourRewardLastTime if c<0 then c=a._honourStartTime+(h-a._normalChickenCount)*j-f+a._honourfightLastTime end b=a.
_honourStartTime+(h-a._normalChickenCount)*j-f d=a._honourStartTime+(h-a._normalChickenCount-1)*j end return c,b,d,e end
function checkChickenCityRed(a)local b=g.timeManager:getServerTime()local c=g.timeUtil:getDateByTime(b)local d,e,f,h=a:
_getForeshowLeastTime()local i,j,k=a:isOpen()if i then if j==chickenCityConst.CHICKEN_PROGRESS_ENLISH then if k and k==
chickenCityConst.CHICKEN_ENLISH_MANUAL and not a:isEnlist()then if not a._rp_time then a._rp_time=b sendNotification(g.
menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_CHICKENCITY,isShow=true,isNew=false,isAct=true})
return end end end if(j==chickenCityConst.CHICKEN_PROGRESS_NORMAL or j==chickenCityConst.CHICKEN_PROGRESS_HONOURL)and a:
isEnlist()then if f<=b and b<h then local l=g.databaseManager.chickenConfigReader:getDbByKey("red_time")if l[1][1]<=c.
hour and c.hour<=l[1][2]or l[2][1]<=c.hour and c.hour<=l[2][2]then if not a._rp_time then a._rp_time=b sendNotification(
g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_CHICKENCITY,isShow=true,isNew=false,isAct=true})
return end end local m=g.databaseManager.chickenConfigReader:getDbByKey("end_red_time")local n=h-m if n<=b and b<h then
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_CHICKENCITY,isShow=true,isNew=
false,isAct=true})return end end end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.
MAIN_MENU_CHICKENCITY,isShow=false,isNew=false,isAct=true})return end sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_CHICKENCITY,isShow=false,isNew=false,isAct=false})end function
_freshNews(a,b)Logger.showTrace("==== _freshNews")local c=a:_createNewsDto(b)table.insert(a._newsDataList,1,c)if#a.
_newsDataList>NEWS_MAX_NUM then local d={}for e=1,NEWS_MAX_NUM do table.insert(d,a._newsDataList[e])end a._newsDataList=
d end sendNotification(g.noteConst.NOTE_CHICKENCITY_NEWS_FRESH)end function _createNewsDto(a,b)local c={}c.areaId=b.area
local d=b.user c.winer={serverId=d.serverId,uid=d.uid,name=d.name}d=b.enemy c.loser={serverId=d.serverId,uid=d.uid,name=
d.name}return c end function clearNews(a)a._newsDataList={}end function getNewsData(a)return a._newsDataList end
function _initRankList(a,b)a._rankDataList={}b=b or{}local c={}for d,e in pairs(b)do local f=ChickenCityHeroDto:new()f:
setData({sData=e})c[e.position]=f end for g=1,RANK_NAX_NUM do if c[g]then a._rankDataList[g]=c[g]else a._rankDataList[g]
={}end end end function getRankDataList(a)return a._rankDataList end end)_R("game/gamedata/CityData",function(...)
module(...,_SC"BindableData",_PS)w=40 h=20 marx=0 xnum=0;ynum=0;tnum=0;baseXList=nil;baseYList=nil;baseList=nil;
fixedList=nil function ctor(a)a.baseXList={}a.baseYList={}a.baseList={}a.fixedList={}a.w=40;a.h=20;a.marx=0;a.xnum=40 a.
ynum=32 a:saveData(a.xnum,a.ynum)end _ins=nil;_B(_M,"ins",951,"methodArgs",13)function parseData(a,b)local c=b if c==nil
then c=a:_getDataFromReader()end a:saveData(c.xnum,c.ynum)for d,e in ipairs(type(c.fixed)=="table"and c.fixed or{})do a:
addFixedList(e.id,e.xid,e.yid,e.xn,e.yn)end end _B(_M,"_getDataFromReader",37)function saveData(a,b,c)b=tonumber(b)or 0
c=tonumber(c)or 0 a.xnum=b;a.ynum=c;a.tnum=b*c;for d=1,a.xnum do a.baseXList[d]={}for e=1,a.ynum do local f={}f.xid=d;f.
yid=e;f.tid=(d-1)*b+e;f.fixId=0;a.baseXList[d][e]=f a.baseYList[e]=a.baseYList[e]or{};a.baseYList[e][d]=f;table.insert(a
.baseList,f)end end end function addFixedList(a,b,c,d,e,f)local g=c+e-1;local h=d+f-1;local i=(c-1)*a.ynum+d for j=c,g
do for k=d,h do a.baseXList[j][k].fixId=b;end end local l=b;a.fixedList[l]={id=b,xid=c,yid=d,xn=e,yn=f,tid=i}end
function getBuildAreaByFixedId(a,b)return a.fixedList[b]end function getAllFixedIdArr(a)local b={}if a.fixedList then
for c in pairs(a.fixedList)do b[#b+1]=c end end return b end function removeFixed(a,b,c,d,e)local f=b+d-1;local g=c+e-1;
for h=b,f do for i=c,g do a.baseXList[h][i].fixId=0;end end local j=b.."_"..c;if a.fixedList[j]then a.fixedList[j]=nil
end end function getYListByXid(a,b)return a.baseXList[b]end function getXListByYid(a,b)return a.baseYList[b]end function
getElementByXY(a,b,c)return a.baseXList[b][c]end function getElementByTid(a,b)return a.baseList[b]end end)_R(
"game/gamedata/ClassicsWarData",function()return function(...)module(...,seeall("core.BindableData"),package.seeall)
fightRecord=nil rewardTimes=nil buyRewardTimes=nil rank=nil historyTopRank=nil inviteTeamData=nil rewardFightNum=nil
noRewardFightNum=nil function methodName(self)return g.netConst.CS_CLASSICSWAR_GETINFO end function toString(self)return
"ClassicsWarData"end function getOpenSwitchEnums(self)return{g.openSwitchConst.NODE_149}end function isFunctionOpen(self
)if g.mainData.userdata.classic_war_close then return false end return true end function isOpen(self)if g.mainData.
userdata.classic_war_close then return false end return true end function ctor(self)super.ctor(self)self.fightRecord=0
self.rewardTimes=0 self.buyRewardTimes=0 self.noRewardFightNum=0 self.rank=0 self.historyTopRank=10000000 self.inviteTeamData={}g.network:
regPushCallback(g.netConst.SC_CLASSICSWAR_INVITE,function(ret)self:_newInvitePushHandler(ret)end)end function parseData(
self,sData)if type(sData)~="table"or sData.ret~="ok"then return end self.buyRewardTimes=sData.buy_num or 0 local
defaultTimes=g.databaseManager.classicsWarConfigReader:getDbByKey("rewardNum")local userNum=sData.reward_num or 0 self.
rewardTimes=defaultTimes+self.buyRewardTimes-userNum self.noRewardFightNum=sData.no_reward_num or 0 self.fightRecord=
sData.point or 0 self.historyTopRank=sData.top_rank self.rank=sData.rank if sData.myTeamInfo.ret=="ok"then g.mainData.
classicsFormationData:freFreshTeamInfo(sData.myTeamInfo.team_info)end if not self._oneTag then self._oneTag=true self:
push2FixedTimeRefreshNoDelay()end g.classicsWarRedTree:dataReady()end function fixedTimeRefreshNoDelay(self)Logger.
showTrace("=================跨天刷新--------------")sendNotification(g.noteConst.NOTE_CLASSICSWARD_DAYO)end function
getLeastNoRewardFightNum(self)return g.databaseManager.vipReader:getClassicsWarNoRewardFightTimes(g.mainData.userdata.
vip)-(self.noRewardFightNum or 0)end function alertRewardTimes(self,num)self.rewardTimes=self.rewardTimes+num end function
buyRewardTimesSuccess(self,buyNum)self:alertRewardTimes(buyNum)self.buyRewardTimes=self.buyRewardTimes+buyNum end
function getTitleRecord(self)return self:getTitleRecordByPointAndRank(self.fightRecord,self.rank)end function
getTitleRecordByPointAndRank(self,point,rank)local argPoint=point or 0 local argRank=rank or 0 local ids=g.
databaseManager.classicsWarTitleReader:getAllIds()for i=#ids,1,-1 do local record=g.databaseManager.
classicsWarTitleReader:getRowById(ids[i])local rank=record.title_need_rank if(rank==nil and argPoint>=record.
title_need_point)or(rank~=nil and argRank~=0 and argRank<=rank and argPoint>=record.title_need_point)then return record
end end end function alerFightRecord(self,num)if not num then return end self.fightRecord=self.fightRecord+num end
function getFightPoint(self)return self.fightRecord end function getFightType(self)local cruTime=g.timeManager:
getServerTime()local cruTimedata=g.timeUtil:getDateByTime(cruTime+24*60*60)return g.classicsWarConst.WEEKDAY_ROAD_MAP[
cruTimedata.wday]end function cruIsDoubleRewardTime(self)local times=g.databaseManager.classicsWarConfigReader:
getDbByKey("doubleRewardTime")local cruTime=g.timeManager:getServerTime()local day0=g.timeUtil:getToday0AmTimeStamp(
cruTime)for k,v in pairs(times)do if cruTime>day0+self:_getTime(v[1])and cruTime<day0+self:_getTime(v[2])then return
true end end return false end function _getTime(self,str)local hour=tonumber(string.sub(str,1,2))local min=tonumber(
string.sub(str,3,4))local sec=tonumber(string.sub(str,5,6))return hour*60*60+min*60+sec end function getInviteData(self)
return self.inviteTeamData end function getStartAndFinishTime(self)local cruTime=g.timeManager:getServerTime()local day0
=g.timeUtil:getToday0AmTimeStamp(cruTime)local opentimes=g.databaseManager.classicsWarConfigReader:getDbByKey(
"open_time")local startTime=day0 if opentimes[1]~=0 then startTime=day0+self:_getTime(opentimes[1])end local endTime=
day0+self:_getTime(opentimes[2])return startTime,endTime end function isInAccountTime(self)local cruTime=g.timeManager:
getServerTime()local day0=g.timeUtil:getToday0AmTimeStamp(cruTime)local cruTimedata=g.timeUtil:getDateByTime(cruTime)if
cruTimedata.wday==1 then return true end local startTime,endTime=self:getStartAndFinishTime()if not(cruTime>startTime
and cruTime<endTime)then return true end end function setRankList(self,ret)self.rank=ret.my_rank or 0 self._rankData={}
local data=ret.rank_list or{}for k,v in pairs(data)do local dto={}dto.name=v.uname dto.pid=v.pid dto.serverId=v.
server_id dto.level=v.level dto.rank=v.rank dto.power=v.fight_force dto.guildId=v.guild_id dto.guildName=v.guild_name
dto.htid=v.htid dto.dressId=v.dress_id dto.utid=v.utid dto.point=v.point local record=g.databaseManager.heroReader:
getRowById(v.htid)dto.quality=record["init_quality"]table.insert(self._rankData,dto)end end function getRankList(self)
return self._rankData end function _newInvitePushHandler(self,ret)local dto={}dto.time=g.timeManager:getServerTime()dto.
teamId=ret.team_id dto.leaderName=ret.uname dto.guildName=ret.guildName dto.leaderTitleId=ret.team_title dto.quality=ret
.quality self.inviteTeamData[dto.teamId]=dto self:setNewInviteTag(true)sendNotification(g.noteConst.
NOTE_CLASSICSWAR_INVITE_FRESH)end function setNewInviteTag(self,b)self.newInviteTeam=b g.classicsWarRedTree:
freshNodeState(g.redDotNodeConst.RED_CLASSICSWAR_NEW_INVITE)sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=
g.menuConst.MAIN_TIPS_MENU_CLASSICS_WAR_MATCHTEAM})end function removeInviteByTeamId(self,teamId)if teamId==nil then
return end self.inviteTeamData[teamId]=nil end function checkShowmainMenuMatchTips(self)if not self.newInviteTeam then
return false end return true end end end,true)_R("game/gamedata/CleanBattleBossData",function(...)module(...,_SC
"BindableData",_PS)_isTM=false _B(_M,"_db",2140,"_mainData",2141,"_netConst",2142,"_noteConst",2143)function _rewardMgr(
a)return a._isTM and(g.rewardManager_TM or g.rewardManager)or g.rewardManager end FUNC_NAME=lang("translate_4119")ROB=1
REVENGE=2 PERSONAL=1 LEGION_IN=2 LEGION_VS=3 AVAILABLE=1 UNAVAILABLE=0 function ctor(a)super.ctor(a)local nc=a:_netConst()local pushKey=nc and nc.SC_CLEANBATTLE_BOSS_PUSH_PAY or g.netConst.SC_CLEANBATTLE_BOSS_PUSH_PAY
g.network:regPushCallback(pushKey,function(b)a:payCallback(b)end)a._timerId=-1 a._hasInitConfigDBReader=false a._hasRegFixedTimeRefresh=false a:initDataDBReader()a:initData()end function initData(a)a._info=nil a.
_legionName={lang("translate_4120"),lang("translate_4121")}a._legionId={1,2}a._legionServerId={90030001}a._legionIconId=
{1,2}a._isMatch=false a._buffInfo={}a._myScore=111 a._myRank=0 a._myRankInLegion=0 a._myLegionScore=1 a.
_enemyLegionScore=0 a._myLegionRank=0 a._bossData={}a._bossChallengeNumInfo={all=0,free=0,buy=0,gift=0,used=0}a.
_robListData={}a._robRecordData={}a._robNumInfo={all=0,free=0,buy=0,gift=0,used=0}a._lastRefreshRobListTime=0 a.
_revengeListData={}a._revengeRecordData={}a._revengeNumInfo={all=0,free=0,buy=0,gift=0,used=0}a.
_lastRefreshRevengeListTime=0 a._rankListData={[PERSONAL]={},[LEGION_IN]={},[LEGION_VS]={}}a._rankListPreviewData={[
PERSONAL]={},[LEGION_IN]={},[LEGION_VS]={}}a._myRankData={[PERSONAL]={},[LEGION_IN]={},[LEGION_VS]={}}a._rechargeTime={0
,0,0}a._myGift={0,0,0}a._giftExchangeChoiceInfo={0,0,0}end function methodName(a)return a:_netConst().
CS_CLEANBATTLE_BOSS_GETBASEINFO end function parseData(a,b)if not a:isFunctionOpen()then return end if b==nil then
return elseif type(b)=="string"and b=="close"then g.alertSuspend:showAlert(lang("translate_3373"))return end a:
initDataDBReader()a:initConfigDBReader()a._data=b a:initCleanBattleBaseData()for c,d in pairs(b.buff)do a._buffInfo[c]=d
end for e,f in pairs(b.cross_guild.buff)do a._buffInfo[e]=f end a:dataTip("buff加成",a._buffInfo)a._myScore=tonumber(b.
integral)a._myRank=b.self_rank a._myRankInLegion=b.self_rank_in_guild a._myLegionScore=tonumber(b.cross_guild.integral)a
._enemyLegionScore=tonumber(b.match_cross_guild.integral)or 0 a._myLegionRank=0 a:dataTip("积分",{a._myScore,a.
_myLegionScore,a._enemyLegionScore})for h,i in pairs(a._bossChallengeNumInfo)do a._bossChallengeNumInfo[h]=b.boss_num[h]
or 0 end a._bossChallengeNumInfo.buy=b.boss_num.vip_buy for j,k in pairs(a._robNumInfo)do a._robNumInfo[j]=b.plunder_num
[j]or 0 end a._robNumInfo.buy=b.plunder_num.vip_buy for l,m in pairs(a._revengeNumInfo)do a._revengeNumInfo[l]=b.
revenge_num[l]or 0 end a._revengeNumInfo.buy=b.revenge_num.vip_buy a:dataTip("次数信息",{["挑战"]=a._bossChallengeNumInfo,[
"掠夺"]=a._robNumInfo,["复仇"]=a._revengeNumInfo})local n=a._rechargeDbReader:getAllIds()local bnMap=type(b.buy_num)=="table"and b.buy_num or{}local bgMap=type(b.buy_gift_info)=="table"and b.buy_gift_info or{}for o,p in ipairs(n)do a.
_rechargeTime[p]=bnMap[tostring(p)]or 0 a._myGift[p]=bgMap[tostring(p)]or 0 end a:removeNoter()a:addNoter(
)if not a._hasRegFixedTimeRefresh then a:push2FixedTimeRefreshData()a._hasRegFixedTimeRefresh=true end a:
refreshRedpoint()end function initCleanBattleBaseData(a)a._info=g.mainData.cleanBattleData:getCleanInfo()a._legionName[1
]=string.format("s%d.%s",a._info.guildServerId%10000,a._info.guildName)a._legionIconId[1]=a._info.guildIcon a._legionId[
1]=a._info.crossGuildId a._legionServerId[1]=a._info.guildServerId a._isMatch=g.mainData.cleanBattleData:isMatch()if a.
_isMatch then a._legionName[2]=string.format("s%d.%s",a._info.matchServerId%10000,a._info.matchName)a._legionId[2]=a.
_info.matchGuildId a._legionServerId[2]=a._info.matchServerId a._legionIconId[2]=a._info.matchIcon end a:dataTip(
"boss功能用到的基本信息",{a._isMatch,a._legionId,a._legionServerId,a._legionName,a._legionIconId})end function
getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_230}end function fixedTimeRefreshData(a)g.network:sendMsg(a:
methodName(),function(b,c)a:parseData(b)if not a._isTM then sendNotification(g.noteConst.xxx)end end,{})end function
isFunctionOpen(a)if not g.mainData.cleanBattleData:isFunctionOpen()then g.alertSuspend:showAlert(lang("translate_3373"))
return false end local b=g.databaseManager.clanBattleTabReader:getRowById(3)if b.if_open~=1 then g.alertSuspend:
showAlert(lang("translate_3373"))return false end local c=g.mainData.cleanBattleData.day local d=g.databaseManager.
clanBattleBossChallengeReader:getRowById(1).start_time a:dataTip(string.format("军团竞赛开启的第%s天",c),d)for e,f in ipairs(d)do
if c==f then return true end end g.alertSuspend:showAlert(lang("translate_4122"))return false end function toString(a)
return"CleanBattleBossData"end function initDataDBReader(a)local b=a:_db()a._challengeDbReader=b.
clanBattleBossChallengeReader a._buffDbReader=b.clanBattleBossBuffReader a._rankDbReader=b.clanBattleBossRankReader a._rechargeDbReader=b.clanBattleBossRechargeReader or(g.databaseManager and g.databaseManager.clanBattleBossRechargeReader)a._hasInitConfigDBReader=true end _B(_M,
"initConfigDBReader",2)function getBuffInfoByType(a,b)if b==1 then return a._buffInfo["10001"]or 0 else return a.
_buffInfo["10000"]or 0 end end function getBossReward(a)local b=a._challengeDbReader:getRowById(1)return b.reward end
function getBossInfo(a)return a._challengeDbReader:getRowById(1).boss_htid[1]end function getFightBg(a,b)local c=a.
_challengeDbReader:getRowById(b)return c.background_id or 9 end function getNumInfoByType(a,b)local c if b==1 then c=a.
_bossChallengeNumInfo elseif(b-1)==ROB then c=a._robNumInfo else c=a._revengeNumInfo end return c end function
getRemainBuyNumByType(a,b)local c=a._challengeDbReader:getRowById(b)local d=a:getNumInfoByType(b)local e=g.mainData.
userdata.vip local f=0 for h,i in ipairs(c.Purchase_frequency)do if i[1]>e then break end f=i[2]end a:dataTip(
"目标类型次数剩余购买次数 "..b,{f,d.buy})return f-d.buy,f,d.buy end function getRechargeDbData(a)local b=a._rechargeDbReader:
getAllIds()local c={}for d,e in ipairs(b)do c[d]=a._rechargeDbReader:getRowById(e)end return c end function
clearGiftExchangeChoiceInfo(a)a._giftExchangeChoiceInfo={0,0,0}end function addGiftExchangeChoice(a,b,c)local d if a.
_giftExchangeChoiceInfo[b]then local e=a._myGift[1]d=a._giftExchangeChoiceInfo[b]if c<0 then a._giftExchangeChoiceInfo[b
]=math.max(0,d+c)else local f=0 for h,i in ipairs(a._giftExchangeChoiceInfo)do f=f+i end if f>=e then g.alertSuspend:
showAlert(lang("translate_4123"))return else a._giftExchangeChoiceInfo[b]=d+c end end end a:dataTip("次数礼包兑换选择 "..b,{d,a.
_giftExchangeChoiceInfo[b]})end function getRankConfigDataByType(a,b)if b~=PERSONAL and b~=LEGION_IN and b~=LEGION_VS
then a:dataTip("排行榜类型错误 "..b)return{}end local c=a._rankDbReader:getIdsByConditionStr(string.format('rankType = "%d"',b)
)local d={}for e,f in ipairs(c)do local g=a._rankDbReader:getRowById(f)d[e]=g end return d end function
getLastRefreshTimeByType(a,b)if b==ROB then return a._lastRefreshRobListTime else return a._lastRefreshRevengeListTime
end end _B(_M,"addNoter",2,"removeNoter",2)function setRankListData(a,b,c,d)local e if b==1 then e=d.rank_list or{}a.
_myRank=d.self_rank or a._myRank elseif b==2 then e=d.rank_list or{}a._myRankInLegion=d.self_rank_in_guild or a.
_myRankInLegion else e=d for f,g in ipairs(e)do if g.cross_guild_id==a._legionId[1]then a._myLegionRank=f a.
_myLegionScore=tonumber(g.guild_integral)else a._enemyLegionScore=tonumber(g.guild_integral)end end end if c<10 then a.
_rankListPreviewData[b]=e else a._rankListData[b]=e end end function buyNum(a,b,c,d)if d then local e=a.
_challengeDbReader:getRowById(b).purchase_price local f=g.mainData.userdata.vip local h=0 for i,j in ipairs(e)do if j[1]
>f then break end h=j[2]end Logger.showTrace("扣除元宝："..h)g.spendManager:spendByInfo(g.priceTypeConst.GOLD,h)end local k=a
:getNumInfoByType(b)local l=k.all-k.used local m if d then k.buy=k.buy+c k.all=k.all+c m=k.all-k.used else k.gift=k.gift
+c k.all=k.all+c m=k.all-k.used end a:dataTip("购买次数 "..b,{l,m})end function payCallback(a,b)a:dataTip("接收到购买推送",b)local
c=tonumber(b.id)if b.voucher_num and b.voucher_num>0 then a:dataTip("返还了代金券，不修改礼包购买次数",{["代金券"]=b.voucher_num})else a.
_rechargeTime[c]=a._rechargeTime[c]+1 a._myGift[c]=a._myGift[c]+1 local d=a._rechargeDbReader:getRowById(c)local e=d.
reward_item a:dataTip("购买礼包获得的普通奖励（修改前端货币）",e)a:_rewardMgr():addRewardsByFixTb(e,false)a:_mainData().userdata:addVipExp(
b.exp)end local f=function()if a.delay_timer then g.timerManager:removeTimer(a.delay_timer)a.delay_timer=nil end if b.
voucher_num and b.voucher_num>0 then g.alertManager:showAlert(lang("translate_2672"),function(...)end,lang("friend_18"),
nil,lang("ui_2568"),lang("friend_20"),true)return end local d=a._rechargeDbReader:getRowById(c)local e=d.reward_item
local f={{0,c,1}}for h,i in ipairs(e)do f[#f+1]=i end g.moduleManager.open(g.panelNameConst.
cleanBattleGainGiftRewardPanel,f)sendNotification(a:_noteConst().NOTE_CLEANBATTLE_BOSS_REFRESH_SHOP)end a.delay_timer=g.
timerManager:addTimer(1,nil,f,1)end function useGift(a,b,c)local d=a._myGift[b]local e=0 for f,g in pairs(c)do e=e+g end
a._myGift[b]=d-e local h=a._rechargeDbReader:getRowById(b)local i=h.reward if h.pack_type==1 then for j,k in pairs(c)do
local l=i[j][1]a:buyNum(l,k*i[j][2],false)end else local m=c[1]local n=i[1][1]local o=a._buffDbReader:getRowById(n)if a.
_buffInfo[tostring(n)]==nil then a._buffInfo[tostring(n)]=o.markup_ratio*m else a._buffInfo[tostring(n)]=a._buffInfo[
tostring(n)]+o.markup_ratio*m end end end function setPVPListData(a,b,c,d)if b==ROB then a._robListData=d else a.
_revengeListData=d end end function setPVPRecordData(a,b,c,d)local e if b==ROB then a._robRecordData=d e=a.
_robRecordData else a._revengeRecordData=d e=a._revengeRecordData end a:dataTip("保存PVP记录 "..b,e)end function
updateChallengeData(a,b)local c=a._myScore local d=a._bossChallengeNumInfo.used a._myScore=a._myScore+b a._myLegionScore
=a._myLegionScore+b a._bossChallengeNumInfo.used=a._bossChallengeNumInfo.used+1 a:dataTip(lang("translate_4124"),{score=
{c,a._myScore},challengeTimes={d,a._bossChallengeNumInfo.used}})local e=a:getBossReward()a:dataTip("boss挑战奖励",e)g.
rewardManager:addRewardsByFixTb(e,false)end function updatePVPData(a,b,c,d,e,f)if b==(ROB+1)then a._robNumInfo.used=a.
_robNumInfo.used+1 elseif b==(REVENGE+1)then a._revengeNumInfo.used=a._revengeNumInfo.used+1 end if d<=0 then return end
local g=a._myScore a._myScore=g+d a._myLegionScore=a._myLegionScore+d local h local i local j if b==(ROB+1)then j=a.
_robListData[c]a._robListData[c].is_attacked=1 h=a._robListData[c].server_id i=a._robListData[c].pid for k,l in ipairs(a
._robListData)do if l.server_id==h and l.pid==i then l.personal_integral=(e or l.personal_integral)-f end end elseif b==
(REVENGE+1)then j=a._revengeListData[c]a._revengeListData[c].is_attacked=1 h=a._revengeListData[c].server_id i=a.
_revengeListData[c].pid for m,n in ipairs(a._revengeListData)do if n.server_id==h and n.pid==i then n.personal_integral=
(e or n.personal_integral)-f end end end a:dataTip("PVP修改前端数据 "..tostring(b),{c,[lang("translate_4125")]={g,d,a._myScore
},j})end function refreshRedpoint(a)if not a:isFunctionOpen()then return end local b=false end function checkErrorStr(a,
b)if b==nil then g.alertSuspend:showAlert(lang("translate_3923"))return false elseif b=={}then g.alertSuspend:showAlert(
lang(a._isTM and"translate_4417"or"translate_4126"))return false end if type(b)=="string"then a:dataTip("当前错误码",{b})if b
=="not open"or b=="close"then g.alertSuspend:showAlert(lang(a._isTM and"translate_4416"or"translate_4127"))else g.
alertSuspend:showAlert("err "..b)end return false end return true end _B(_M,"getTimeStrBySec",5337,"_onTimerHandler",2,
"_onTimerComplete",1744,"dataTip",103)end)_R("game/gamedata/CleanBattleData",function()return function(...)module(...,
seeall("core.BindableData"),package.seeall)SuperMapTimeUtil=require(
"game.modules.superMapEmper.enterView.SuperMapTimeUtil")SuperMapEmperConst=require("game.consts.SuperMapEmperConst")
function ctor(self,...)super.ctor(self,...)self.rankList={weekly={},daily={}}self.cleanInfo={crossGuildId=0,guildServerId=0,guildName="",guildIcon=1,matchServerId=0,matchName="",matchGuildId=0,matchIcon=1}self.allThemeScore={}self.achiInfo={}self.mvpInfo={}self.mvpInfoList={}self.pageArray={}self.curScore=0 self.rank=0 g.network:regPushCallback(g.netConst.SC_CLEANBATTLE_BUYUPDATA,function(ret)
self:_pushBuySuccessHandler(ret)end)g.network:regPushCallback(g.netConst.SC_CLEANBATTLE_UPDATASCORE,function(ret)self:
addCleanScore(ret.score)for k,v in pairs(ret.achiInfo)do self:setAchProgress(k,v.recvdScore)end sendNotification(g.
noteConst.NOTE_CLEANBATTLE_SCORE_CHANGE)end)end function toString(self)return"CleanBattleData"end function
getOpenSwitchEnums(self)return{g.openSwitchConst.NODE_230}end function isFunctionOpen(self)return self:isOpen()end
function isOpen(self,isShow)if g.SDKUtil.getAppleReviewState()then return false end if SuperMapTimeUtil:
cleanBattleIsOpen()and not g.mainData.userdata.cg_clan_battle_close and g.mainData.userdata.cross_guild_id>0 and g.
mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_230)and g.festivalManager:isOpen(g.festivalConst.
ACTIVITY_CLAN_BATTLE)then return true end if isShow then g.alertSuspend:showAlert(lang("translate_2732"))end return
false end function methodName(self)return g.netConst.CS_CLEANBATTLE_GETBASEINFO end function methodArgs(self)end
function parseData(self,data)self:push2FixedTimeRefreshData()g.util.dump(data,"CleanBattleDataCleanBattleData=========="
)self.themeData=self:_buildThemeData()g.util.dump(self.themeData,"themeDatathemeData==========")self.pageArray=self:
_buildPageList()self.allThemeScore=data.allThemeScore or{}self.cleanInfo=data or{}self.score=data.selfScoreTheme self.
getBoxId=data.scoreReward or{}self.buyNum=data.rechargeInfo or{}self.matchGuildId=data.matchGuildId or 0 self.
mvpInfoList=data.mvpInfo or{}self.achiInfo=data.achiInfo or{}self.mvpInfo={}self.rankList={}self.rank=nil self.curScore=
0 self.curPageID=SuperMapEmperConst.PAGEID.DETAIL self:getRankReward()if not self.timeId then self.timeId=g.timerManager
:addTimer(1,function()self:initTime()end)end end function getMvpInfoById(self,id)return self.mvpInfoList[tostring(id)]
end function setAchProgress(self,id,progress)if not self.achiInfo[tostring(id)]then self.achiInfo[tostring(id)]={}end
self.achiInfo[tostring(id)].recvdScore=progress end function getAchProgress(self,id)if self.achiInfo[tostring(id)]then
return self.achiInfo[tostring(id)].recvdScore end return 0 end function setCurPageID(self,page)self.curPageID=page end
function getCurPageID(self)if not self:isMatch()and self.phase>SuperMapEmperConst.CLANBATTLE_PHASE.MATCHING_PHASE and
self.phase<SuperMapEmperConst.CLANBATTLE_PHASE.COMPETITION_DISPLAY_PHASE then self.curPageID=SuperMapEmperConst.PAGEID.
DAILY end return self.curPageID end function getPageArray(self)return self.pageArray end function _buildPageList(self)
local pageArray={}local db=g.databaseManager.clanBattleTabReader local ids=db:getAllIds()for index,id in ipairs(ids)do
local d=db:getRowById(id)if d.if_open==1 then pageArray[#pageArray+1]=d end end table.sort(pageArray,function(a,b)return
a.tab_id<b.tab_id end)return pageArray end function initTime(self)local phase,startTime,countTime,day=SuperMapTimeUtil:
getcountDown()self.day=day if self.phase~=phase then self.phase=phase sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ACTIVITY_CLANBATTLE,isShow=self:updateRedPoint(),isAct=true})
end end function getCurPhase(self)return self.phase end function closeTimer(self)if self.timeId~=-1 then self.timeId=g.
timerManager:removeTimer(self.timeId)self.timeId=-1 end end function getRankScore(self)return self.curScore end function
getRank(self)return self.rank end function setRankInfo(self,info)self.rankList=info end function getRankList(self,daily,
isSelf)local rankList={}local info=self.rankList.weekly if daily then info=self.rankList.daily end local guildID=self.
cleanInfo.crossGuildId if isSelf then for i,v in ipairs(info or{})do if guildID==v.userInfo.crossGuildId then rankList[#
rankList+1]=v end end table.sort(rankList,function(a,b)return tonumber(a.score)>tonumber(b.score)end)else rankList=info
end local userData=g.mainData.userdata self.curScore=0 for i,v in ipairs(rankList or{})do local user=v.userInfo if user.
pid==userData.pid and user.server_id==userData.server_id then self.rank=i self.curScore=v.score end end return rankList
end function setMvpInfo(self,info)self.mvpInfo=info end function getMvpInfo(self)return self.mvpInfo end function
getBattleResult(self)return self.mvpInfo.isWarWin end function getCleanInfo(self)return self.cleanInfo end function
getThemeScore(self,day)return self.allThemeScore[tostring(day)]end function isMatch(self)return(tonumber(self.
matchGuildId)or 0)>0 end function getCleanScore(self)return self.score end function addCleanScore(self,num)self.score=
num sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ACTIVITY_CLANBATTLE,isShow=
self:updateRedPoint(),isAct=true})end function getBuyNumById(self,id)if self.buyNum[tostring(id)]then return self.buyNum
[tostring(id)]end return 0 end function setGetBoxId(self,day,id)self.getBoxId[tostring(id)]=1 end function getThemeData(
self)return self.themeData end function getBoxState(self,day,page,index,id)local limit=self:getThemeData()[day][
"stepRewardLimit"][page][index]if self.getBoxId[tostring(id)]then return 3 end if self.score>=limit then return 1 end
return 2 end function getGiftData(self,day)local dailyGift=self:getThemeData()[day].db.dailyGift local chargeData={}for
i,v in ipairs(dailyGift)do chargeData[#chargeData+1]=g.databaseManager.clanBattleChargeReader:getRowById(v)end return
chargeData end function getMatchConfigDB(self)local db=g.festivalManager and g.festivalManager:getDb(g.festivalConst.
ACTIVITY_CLAN_BATTLE)or nil return db and db:getRowById(1)or nil end function _buildThemeData(self)local themeList={}
local mcfg=self:getMatchConfigDB()if not mcfg then return themeList end local maxId=mcfg.stepBoxCount local ids=g.
databaseManager.clanBattleThemeReader:getAllIds()function insetData(id,d,v)local index=math.floor((id-1)/3)+1 if not d[
index]then d[index]={}end table.insert(d[index],v)end for index,id in ipairs(ids)do local tmp={}local db=g.
databaseManager.clanBattleThemeReader:getRowById(id)tmp.db=db tmp.stepRewardLimit={}tmp.stepRewardValue={}for i,v in
ipairs(db.stepRewardLimit)do insetData(i,tmp.stepRewardLimit,v)end for i,v in ipairs(db.stepRewardValue)do insetData(i,
tmp.stepRewardValue,v)end tmp.stepReward={}for i=1,maxId do local index=math.floor((i-1)/3)+1 if not tmp.stepReward[
index]then tmp.stepReward[index]={}end table.insert(tmp.stepReward[index],{db[string.format("stepReward%d",i)],i})end
themeList[#themeList+1]=tmp end return themeList end function _pushBuySuccessHandler(self,ret)local timeFinished=
function()if self.delay_timer then g.timerManager:removeTimer(self.delay_timer)end self.delay_timer=nil if ret.buy_num
then if not self.buyNum[tostring(ret.id)]then self.buyNum[tostring(ret.id)]=0 end self.buyNum[tostring(ret.id)]=self.
buyNum[tostring(ret.id)]+1 end if ret.voucher_num>0 then g.alertManager:showAlert(lang("translate_2672"),function(...)
end,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)return end local reward=self:getRechargeReward(
tonumber(ret.id))g.rewardManager:addRewardsByFixTb(reward,false)g.moduleManager.open(g.panelNameConst.
gainItemListInfoPanel,reward)g.mainData.userdata:addVipExp(ret.exp)sendNotification(g.noteConst.
NOTE_CLEANBATTLE_CHARGE_CHANGE)end self.delay_timer=g.timerManager:addTimer(0.01,nil,timeFinished,1)end function
getRechargeReward(self,id)return g.databaseManager.clanBattleChargeReader:getRowById(id).charge_reward_content end
function getRankReward(self,index)if self.reward and self.reward[index]then table.sort(self.reward[index],function(a,b)
return tonumber(a.id)<tonumber(b.id)end)return self.reward[index]end self.reward={}local ids=g.databaseManager.
clanBattleRankReader:getAllIds()for i,id in ipairs(ids)do local db=g.databaseManager.clanBattleRankReader:getRowById(id)
if db and db.rankType~=nil then if not self.reward[db.rankType]then self.reward[db.rankType]={}end table.insert(self.
reward[db.rankType],db)end end end function getThemeGift(self,day)local reward={}local tmp={}local maxId=self:
getMatchConfigDB().stepBoxCount local db=g.databaseManager.clanBattleThemeReader:getRowById(day)for i=1,maxId do for k,v
in ipairs(db[string.format("stepReward%d",i)])do local index=v[1]*1000000+v[2]if not tmp[index]then reward[#reward+1]={v
[1],v[2],-1}tmp[index]=1 end end end return reward end function getTaskIcon(self,day)local iconList={}local db=g.
databaseManager.clanBattleThemeReader:getRowById(day)for i,v in ipairs(db.openAch)do local taskTmp=g.databaseManager.
clanBattleAchievementReader:getRowById(v)if taskTmp.icon then iconList[#iconList+1]=taskTmp.icon end end return iconList
end function isBoxRed(self)if(tonumber(self.day)or 0)>0 then local db=g.databaseManager.clanBattleThemeReader:
getRowById(self.day)if type(db)=="table"then local _sc=tonumber(self.score)or 0 local _got=type(self.getBoxId)=="table"
and self.getBoxId or{}for i,limit in ipairs(db.stepRewardLimit or{})do if _sc>=(tonumber(limit)or 0)and not _got[
tostring(i)]then return true end end end end return false end function isBattle(self)if not self.phase then return false
end return self.phase>SuperMapEmperConst.CLANBATTLE_PHASE.ACTIVITY6_PHASE and self.phase<SuperMapEmperConst.
CLANBATTLE_PHASE.COMPETITION_BRAWL_DISPLAY_PHASE end function updateRedPoint(self)if self:isBoxRed()or self:isBattle()
then return true end return false end function fixedTimeRefreshData(self)self.score=0 self.getBoxId={}self.buyNum={}self
.achiInfo={}sendNotification(g.noteConst.NOTE_CLEANBATTLE_SCORE_CHANGE)sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_ACTIVITY_CLANBATTLE,isShow=self:updateRedPoint(),isAct=true})
end end end,true)_R("game/gamedata/CollectionData",function()return function(...)module(...,_SC"BindableData",_PS)local
function _ensureCollectionInfo(a)if type(a)~="table"then a={}end for b=1,10 do local c=tostring(b)if type(a[c])~="table"
then a[c]={}end end if type(a.scoreRewardStatus)~="table"then a.scoreRewardStatus={}end for d=1,5 do local e="page_"..
tostring(d)if type(a.scoreRewardStatus[e])~="table"then a.scoreRewardStatus[e]={}end end if type(a.likedRewardStatus)~=
"table"then a.likedRewardStatus={}end a.likedNum=tonumber(a.likedNum)or 0 a.todayLikeNum=tonumber(a.todayLikeNum)or 0
return a end function ctor(a)a.info=_ensureCollectionInfo({})a.collection_attr_map={}a._cachedAttrMapByIndex=nil a.
info_changed=false a.box_diff=4 a.level_error=false end _B(_M,"methodName",294,"collectionIsOpen",871)function
parseData(a,b)a.level_error=false if b=="level error"or type(b)~="table"then a.info=_ensureCollectionInfo(a.info)if b==
"level error"then a.level_error=true Logger.showWarning("珍宝阁未开启！")end return end a:push2FixedTimeRefreshData()if not a:
collectionIsOpen()then Logger.showWarning("珍宝阁未开启！")return end a.info_changed=false a._cachedAttrMapByIndex=nil a.info=
_ensureCollectionInfo(b)a.info.flag_for_client=true if a.info.scoreRewardStatus then local c={}for d,e in pairs(a.info.
scoreRewardStatus)do c[d]=clone(e,true)end a.info.scoreRewardStatus=c end a.gold_recharge_accum_all=g.mainData.userdata.
gold_recharge_accum_all g.mainData.userdata:bindSetter("gold_recharge_accum_all",a._rechargeChange,a)if not
hasNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a)then regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum
,a)end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_COLLECTION,isShow=a:
checkCollectionAllRP()})end function fixedTimeRefreshData(a)if not a:collectionIsOpen()then Logger.showWarning("珍宝阁未开启！"
)return end local b=a:getInfo()b.todayLikeNum=0 a:setInfo(b)a.info_changed=false end _B(_M,"getInfoChanged",87)function
getInfo(a)local cur=a.info if type(cur)~="table"then cur=_ensureCollectionInfo({})a.info=cur else _ensureCollectionInfo(
cur)end return cur end function setInfo(a,b)a.info=_ensureCollectionInfo(b)a._cachedAttrMapByIndex=nil sendNotification(
g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_COLLECTION,isShow=a:checkCollectionAllRP()})end _B(
_M,"getCollectionConfigStaticData",6002,"getCollectionFashionStaticData",6003,"getCollectionGodAnimalStaticData",6004)
function getCollectionTopAnimalStaticData(a)if a.dbTopAnimalData then return a.dbTopAnimalData end local b=g.
databaseManager.collectionTopAnimalReader local c=b:getAllIds()local d={}for e,f in ipairs(c)do local h=b:getRowById(f)
table.insert(d,h)end a.dbTopAnimalData=d return d end _B(_M,"getCollectionGodArmStaticData",6005,
"getCollectionFashionExStaticData",6006,"getCollectionHalidomStaticData",6007,"getCollectioPierreStaticData",6008,
"getCollectioPloyStaticData",6009)function invalidateCollectionAttrCache(a)a._cachedAttrMapByIndex=nil end function
getCollectionAttrMap(a,b)b=b or 0 if a._cachedAttrMapByIndex and a._cachedAttrMapByIndex[b]then a.collection_attr_map=a.
_cachedAttrMapByIndex[b]return a.collection_attr_map end a.collection_attr_map={}if b==1 or b==0 then a:
setCollectionFashionAttrMap()a:setCollectionGodAnimalAttrMap()a:setCollectionGodArmAttrMap()a:setCollectionDressMap()a:
setCollectionHalidomMap()a:setCollectionTopAnimalAttrMap()end if b==2 or b==0 then a:setCollectionPierreAttrMap()a:
setCollectionPloyAttrMap()end a:setCollectionAllProgressAttrMap(b)a:setCollectionLikesAttrMap(b)a._cachedAttrMapByIndex=
a._cachedAttrMapByIndex or{}a._cachedAttrMapByIndex[b]=a.collection_attr_map return a.collection_attr_map end function
setCollectionAllProgressAttrMap(a,b)local c={}local d={}if b==0 then for e=1,#a:getCollectionConfigStaticData()do local
f=a:getCollectionConfigStaticData()[e]local h=f.main_prograss_attrall1 local i=f.main_prograss_attrall2 local j=f.
main_prograss_gift local k=a:getInfo().scoreRewardStatus["page_"..e]for l,m in pairs(k)do local n=tonumber(l)if m then
if h[n]~=0 then table.insert(c,h[n])end if i[n]~=0 then table.insert(c,i[n])end table.insert(d,j[n])end end end else
local o=a:getCollectionConfigStaticData()[b or 1]local p=o.main_prograss_attrall1 local q=o.main_prograss_attrall2 local
r=o.main_prograss_gift local s=a:getInfo().scoreRewardStatus["page_"..b]for t,u in pairs(s)do local v=tonumber(t)if u
then if p[v]~=0 then table.insert(c,p[v])end if q[v]~=0 then table.insert(c,q[v])end table.insert(d,r[v])end end end a:
addCollectionAttr(c)for w,x in ipairs(d)do local y=g.databaseManager.herogiftReader:getRowById(x).attri_ids a:
addCollectionAttr(y)end end _B(_M,"getStaticSingleAttrMap",7388,"setCollectionLikesAttrMap",7999,
"setCollectionFashionAttrMap",6278,"setCollectionGodAnimalAttrMap",6279)function setCollectionTopAnimalAttrMap(a)local b
=a:getCollectionTopAnimalStaticData()for c,d in ipairs(b)do if a:unlockTopAnimalById(d.id)then a:addCollectionAttr(d.
active_attr_all)for e,f in ipairs(d.active_gift)do local h=g.databaseManager.herogiftReader:getRowById(f).attri_ids a:
addCollectionAttr(h)end end end end _B(_M,"setCollectionGodArmAttrMap",4497,"setCollectionDressMap",4496,
"setCollectionHalidomMap",4498,"setCollectionPierreAttrMap",6439,"setCollectionPloyAttrMap",6440,
"addSingleCollectionAttr",6624,"addCollectionAttr",6402)function getCollectionAttr(a,b,c)if not a:collectionIsOpen()then
Logger.showWarning("珍宝阁未开启！")return 0 end return a:getCollectionAttrMap(0)[b]or 0 end _B(_M,
"getCollectionAttrMapForThreeByData",5944)function checkCollectionAllRP(a)if not a:collectionIsOpen()then Logger.
showWarning("珍宝阁未开启！")return false end if a:refreshFashionRp()then return true end if a:refreshGodAnimalRp()then return
true end if a:refreshTopAnimalRp()then return true end if a:refreshDressRp()then return true end if a:refreshHalidomRp()
then return true end if a:refreshPierreRp()then return true end if a:refreshPloyRp()then return true end if a:
canGetBoxReward(1)then return true end if a:canGetBoxReward(2)then return true end return false end _B(_M,
"checkRedPoint",3505)function canGetBoxReward(a,b)local c=b or 1 local d=a:getCollectionConfigStaticData()[c]if not d or
type(d.collection_score)~="table"then return false end local e=d.collection_score local f=a:getAllScore(c)local g=a:
getInfo().scoreRewardStatus local h=(type(g)=="table"and type(g["page_"..c])=="table")and g["page_"..c]or{}for i,j in
ipairs(e)do if f>=j and(not h[tostring(i)])then return true end end return false end _B(_M,"refreshFashionRp",5052)
function refreshGodAnimalRp(a)local b=a:getCollectionGodAnimalStaticData()for c,d in ipairs(b)do if a:hasGodAnimalById(d
.godanimal_id)and(not a:unlockGodAnimalById(d.id))then return true end end return false end function refreshTopAnimalRp(
a)local b=a:getCollectionTopAnimalStaticData()for c,d in ipairs(b)do if a:hasTopAnimalById(d.topanimal_id)and(not a:
unlockTopAnimalById(d.id))then return true end end return false end _B(_M,"refreshGodArmRp",5053,"refreshDressRp",5051,
"refreshHalidomRp",5054)function refreshPierreRp(a)local b=a:getCollectioPierreStaticData()for c,d in ipairs(b)do if a:
hasPierreById(d.dressHero_id)and(not a:unlockPierreById(d.id))then return true end end return false end _B(_M,
"refreshPloyRp",5050)function getAllCollectionProgress(a,b)local c=b or 1 local d=a:getAllScore(c)local e,f=a:
getMainBoxList(c)f=tonumber(f)or 0 local g=type(e)=="table"and e[#e]or nil local h=((g and tonumber(g.score_limit))or 0)
-f if h<=0 then return 0 end return(d-f)/h*100 end function hasFashionById(a,b)local c=g.mainData.userdata and g.
mainData.userdata.dress_info or nil if type(c)~="table"then return false end for d,e in pairs(c)do if b==d or b==e then
return true end end return false end _B(_M,"hasGodAnimalById",4557)function hasTopAnimalById(a,b)for c,d in ipairs(a:
getAllTopAnimalsData())do if d.dbItem.id==b or d.dbItem.prototype==b then return true end end return false end _B(_M,
"hasGodArmById",5076,"hasGodFashionExById",3749)function hasHalidomById(a,b)local c=g.mainData.halidomData and g.
mainData.halidomData.halidomMap or nil if type(c)~="table"or not c[b]then return false end if c[b].isActivate then
return true end return false end _B(_M,"hasPierreById",4407,"hasPloyById",4408)local function _hasUnlockedEntry(a,b,c)if
type(a)~="table"or c==nil then return false end local d=a[b]return type(d)=="table"and d[tostring(c)]and true or false
end local function _sumBucketUnlockScore(a,b,c)if type(a)~="table"or type(b)~="table"then return 0 end local d=b[c]if
type(d)~="table"then return 0 end local e=0 for f,g in pairs(d)do if g and f~="active_gift"then local h=tonumber(f)local
i=h and a[h]or nil if not i or i.id~=h then i=nil for j,k in ipairs(a)do if k and k.id==h then i=k break end end end if
i and i.collction_score then e=e+(tonumber(i.collction_score)or 0)end end end return e end function unlockFashionById(a,
b)return _hasUnlockedEntry(a:getInfo(),"1",b)end function unlockGodAnimalById(a,b)return _hasUnlockedEntry(a:getInfo(),
"2",b)end function unlockTopAnimalById(a,b)return _hasUnlockedEntry(a:getInfo(),"8",b)end function unlockGodArmById(a,b)
return _hasUnlockedEntry(a:getInfo(),"3",b)end function unlockFashionExById(a,b)return _hasUnlockedEntry(a:getInfo(),"4"
,b)end function unlockHalidomById(a,b)return _hasUnlockedEntry(a:getInfo(),"5",b)end function unlockPierreById(a,b)
return _hasUnlockedEntry(a:getInfo(),"6",b)end function unlockPloyById(a,b)return _hasUnlockedEntry(a:getInfo(),"7",b)
end function setOtherInfo(a,b)a.other_info=_ensureCollectionInfo(b)end function getOtherInfo(a)a.other_info=
_ensureCollectionInfo(a.other_info)return a.other_info end function unlockOtherFashionById(a,b)return _hasUnlockedEntry(
a:getOtherInfo(),"1",b)end function unlockOtherGodAnimalById(a,b)return _hasUnlockedEntry(a:getOtherInfo(),"2",b)end
function unlockOtherTopAnimalById(a,b)return _hasUnlockedEntry(a:getOtherInfo(),"8",b)end function
unlockOtherGodArmById(a,b)return _hasUnlockedEntry(a:getOtherInfo(),"3",b)end function unlockOtherDressById(a,b)return
_hasUnlockedEntry(a:getOtherInfo(),"4",b)end function unlockOtherHalidomById(a,b)return _hasUnlockedEntry(a:
getOtherInfo(),"5",b)end function unlockOtherPierreById(a,b)return _hasUnlockedEntry(a:getOtherInfo(),"6",b)end function
unlockOtherPloyById(a,b)return _hasUnlockedEntry(a:getOtherInfo(),"7",b)end function getFashionUnlockScore(a)return
_sumBucketUnlockScore(a:getCollectionFashionStaticData(),a:getInfo(),"1")end function getGodAnimalUnlockScore(a)return
_sumBucketUnlockScore(a:getCollectionGodAnimalStaticData(),a:getInfo(),"2")end function getTopAnimalUnlockScore(a)return
_sumBucketUnlockScore(a:getCollectionTopAnimalStaticData(),a:getInfo(),"8")end function getGodArmUnlockScore(a)return
_sumBucketUnlockScore(a:getCollectionGodArmStaticData(),a:getInfo(),"3")end function getDressUnlockScore(a)return
_sumBucketUnlockScore(a:getCollectionFashionExStaticData(),a:getInfo(),"4")end function getHalidomUnlockScore(a)return
_sumBucketUnlockScore(a:getCollectionHalidomStaticData(),a:getInfo(),"5")end function getPierreUnlockScore(a)return
_sumBucketUnlockScore(a:getCollectioPierreStaticData(),a:getInfo(),"6")end function getPloyUnlockScore(a)return
_sumBucketUnlockScore(a:getCollectioPloyStaticData(),a:getInfo(),"7")end function getAllScore(a,b)local c=0 if b==1 then
c=a:getFashionUnlockScore()+a:getGodAnimalUnlockScore()+a:getGodArmUnlockScore()+a:getDressUnlockScore()+a:
getHalidomUnlockScore()elseif b==2 then c=a:getPierreUnlockScore()+a:getPloyUnlockScore()+a:getTopAnimalUnlockScore()end
return c end function getLikeNum(a)return a:getInfo().likedNum or 0 end function canGetLikeReward(a,b)local c=tonumber(a
:getLikeNum())or 0 local d=a:getCollectionConfigStaticData()[b or 1]if not d or type(d.likes_reward_score)~="table"then
return false end local e=d.likes_reward_score local f=type(a:getInfo().likedRewardStatus)=="table"and a:getInfo().
likedRewardStatus or{}for g,h in ipairs(e)do if c>=h and(not f[tostring(g)])then return true end end return false end
function getAllGodAnimalsData(a)local b=g.mainData.bagData and g.mainData.bagData.bagItemsData or nil local c=type(b)==
"table"and b["god_animal"]or{}local d={}for e,f in pairs(type(c)=="table"and c or{})do table.insert(d,f)end local h=(g.
mainData.heroFormationData and g.mainData.heroFormationData.getAllGodAnimals)and g.mainData.heroFormationData:
getAllGodAnimals()or{}for i,j in ipairs(type(h)=="table"and h or{})do table.insert(d,j)end return d end function
getAllTopAnimalsData(a)local b=g.mainData.bagData and g.mainData.bagData.bagItemsData or nil local c=type(b)=="table"and
b["top_animal"]or{}local d={}for e,f in pairs(type(c)=="table"and c or{})do table.insert(d,f)end local h=(g.mainData.
heroFormationData and g.mainData.heroFormationData.getAllTopAnimals)and g.mainData.heroFormationData:getAllTopAnimals()
or{}for i,j in ipairs(type(h)=="table"and h or{})do table.insert(d,j)end return d end _B(_M,"getBoxRewardRep",7177)
function getMainBoxList(a,b)local c=a.box_diff local d=g.mainData.collectionData:getCollectionConfigStaticData()[b or 1]
local e=d.collection_score local f=a:getInfo().scoreRewardStatus["page_"..(b or 1)]local h=nil for i,j in ipairs(e)do if
not f[tostring(i)]then h=i break end end local k=nil if h then k=math.ceil(h/c)else k=math.ceil(#e/c)end local l={}for m
=1,c do local n=k*c-m+1 if e[n]then local o=e[n]table.insert(l,{index=n,score_limit=o,main_prograss_reward=d.
main_prograss_reward[n],main_prograss_gift=d.main_prograss_gift[n],main_prograss_attrall1=d.main_prograss_attrall1[n],
main_prograss_attrall2=d.main_prograss_attrall2[n],})end end table.sort(l,function(a,b)return a.score_limit<b.
score_limit end)local p=0 if k>1 then p=e[k*c-4]end return l,p end function _rechargeChange(a)if not a:collectionIsOpen(
)then Logger.showWarning("珍宝阁未开启！")return end end function onRechargeAccum(a,b)if not a:collectionIsOpen()then Logger.
showWarning("珍宝阁未开启！")return end end end end,true)_R("game/gamedata/ConfigData",function(...)module(...,_SC
"BindableData",_PS)function ctor(a)a.configData=nil a._isConfig=false a._config={}a.initConfigData={}a.initConfigData[
"hero_show_lihui"]=true a.initConfigData["systemNotification"]=true a.initConfigData["initRechargeSignInStamp"]=0 a.
initConfigData["initActVipStamp2"]=0 a.initConfigData["initActMineStamp"]=0 a.initConfigData["actNewYearEndStamp"]=0 a.
initConfigData["actRechargeDoubleEndStamp"]=0 a.initConfigData["hasEnterGodArmBook"]=false a.initConfigData[
"initActGrouponStamp"]=0 a.initConfigData["initActCityStamp"]=0 a.initConfigData["initActRebateStamp"]=0 a.
initConfigData["dotaEliteSweepGoldIgnore"]=true a.initConfigData["discoverEliteSweepGoldIgnore"]=true a.initConfigData[
"dotaPurgatorySweepGoldIgnore"]=true a.initConfigData["passCityEliteSweepGoldIgnore"]=true a.initConfigData[
"godArmCopySweepGoldIgnore"]=false a.initConfigData["initActLimitRechargeStamp"]=0 a.initConfigData["initActArenaRank"]=
0 a.initConfigData["initSignInStamp"]=0 a.initConfigData["isDevilCopyBeforeDialog"]=true a.initConfigData[
"isDevilCopyAfterDialog"]=true a.initConfigData["isDevilCopyQuickAttack"]=false a.initConfigData[
"isSoaringCopyBeforeDialog"]=true a.initConfigData["isSoaringCopyAfterDialog"]=true a.initConfigData[
"isSoaringCopyQuickAttack"]=false a.initConfigData["nationalOpenTimeCycle"]=0 a.initConfigData["unifyWorldMapSendTime"]=
0 a.initConfigData["unifyWorldSkipFightTime"]=0 a.initConfigData["unifyWorldLastCloseEndTime"]=0 a.initConfigData[
"unifyWorldPowerOpen"]=false a.initConfigData["firstRideChatBubbleOpen"]=true a.initConfigData[
"firstRideCheckGroupListTime"]=0 a.initConfigData["firstRideLastFinalEndTime"]=0 a.initConfigData[
"isSixYearBossBeforeDialog"]=true a.initConfigData["isSixYearBossAfterDialog"]=true a.initConfigData[
"isSixYearBossQuickAttack"]=false a.initConfigData["actQuarterAlreadyOpen"]=false a.initConfigData[
"actRareTreasureAlreadyOpen"]=false a.initConfigData["cavernExploreTeamListMyServerOpen"]=false a.initConfigData[
"hunshiTreasuryRed"]=true local b={}for c=1,5 do b[c]=false end a.initConfigData["robGrainFilter"]=b a.initConfigData[
"shareTimeList"]={["daily"]=0,["gift"]={}}a.initConfigData["invitedIdList"]={["time"]=0,["idList"]={}}b={}for d=1,16 do
b[d]=true end a.initConfigData["legionCrossFreightFilter_new"]=b a.initConfigData["legionCrossFreightRefreshCostType"]=1
end _B(_M,"methodName",333,"parseData",5230)function getConfig(a,b)return a.configData[b]end _B(_M,"setConfig",5624)
function _setVaConfig(a,b,c)a._isConfig=true local d=function(b,c)a:onSetVaConfig(b,c)end g.network:sendMsg(g.netConst.
CS_USER_SET_VA_CONFIG,d,{b,c})end _B(_M,"onSetVaConfig",5577)end)_R("game/gamedata/ContestData",function()return
function(...)module(...,seeall("game.gamedata.base.BaseContestData"),package.seeall)ContestConst=require(
"game.consts.ContestConst")ContestStateDto=require("game.struct.contest.ContestStateDto")ContestHeroDto=require(
"game.struct.contest.ContestHeroDto")ContestPromotionHeroDto=require("game.struct.contest.ContestPromotionHeroDto")
_constField="ContestConst"_stateDtoField="ContestStateDto"_heroDtoField="ContestHeroDto"_promotionDtoField=
"ContestPromotionHeroDto"_openConfigKey="open_contest_time"_heroRankTb=nil csChangePosData=nil function methodName(self)
return g.netConst.CS_CONTEST_GETINFO end function _switchNodeOpen(self,data)if self:contestIsOpen()and not self._isok
then self:csGetInfo()end end function ctor(self)super.ctor(self)regNotification(g.noteConst.OPENSWITCH_OPEN_NOTE,self.
_switchNodeOpen,self)end function _getPromotionFinishNote(self)return g.noteConst.NOTE_CONTEST_FINISH end function
_getDelayFinishNote(self)return g.noteConst.NOTE_CONTEST_DELAY_FINISH end function parseData(self,sData)if type(sData)~=
"table"or sData.ret=="data_empty"then self._isok=false return end self.myPos=sData.pos self.power=sData.fight_force or 0
self.updatePowerTime=sData.update_fmt_time or 0 self._supportMap={}if sData.support_pos~=nil and sData.support_pos~=0
then self._supportMap[ContestConst.CONTEST_TIME_STATE_GET1]={[sData.support_pos]=sData.support_pos}end if sData.
begin_time==0 then local startTime=g.databaseManager.contestConfigReader:getDbByKey("startTime")self._begainTime=g.
timeUtil:getSecondByString2(startTime)else self._begainTime=sData.begin_time end self:_initContestState(self._begainTime
)if not self:_resolveCurrentStateDto(sData)then return end self._fight32Time=sData.challenge_time or 0 self:
_addTrigerTimer()if not self._isSc then self._isSc=true g.network:regPushCallback(g.netConst.SC_CONTEST_CHANGE_POS_OF32,
function(ret)self:_posOf32ChangeHandler(ret)end)end self:sendNoteToRoyalCity()self._isok=true end function
_posOf32ChangeHandler(self,ret)self.csChangePosData={atkName=ret.name,atkServerId=ret.server_id}self.myPos=ret.pos
sendNotification(g.noteConst.NOTE_CONTEST_CHANGE_POS_SC)end function _csPromotionInfo(self,endCallback)g.network:
sendMsg(g.netConst.CS_CONTEST_GETPROMOTIONiNFO,function(ret,args)self:resetPromotionHeroData(ret)if endCallback then
endCallback()end end,{})end function contestIsOpen(self)if g.mainData.userdata.contest_close then return false end if
not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_133,false)then return false end local startTime=g.
databaseManager.contestConfigReader:getDbByKey("startTime")startTime=g.timeUtil:getSecondByString2(startTime)if g.
timeManager:getServerTime()<startTime then return false end if not self._isok then return false end return true end
function isEnterState(self,state)if state==ContestConst.CONTEST_TIME_STATE_GET32 then return self.myPos~=-1 end if self:
_isPromotionStateVal(state)and self._heroPromotionData then for _,v in pairs(self._heroPromotionData)do if v:isMe()then
return v:isEnterState(state)end end end return false end function updataPowerSuccess(self,ret)self.updatePowerTime=g.
timeManager:getServerTime()if self._herosMap and self._herosMap[self.myPos]then self._herosMap[self.myPos].power=ret.
fight_force or self.power end if self._heroPromotionData then for _,v in pairs(self._heroPromotionData)do if v:isMe()
then v.power=ret.fight_force or self.power break end end end self.power=ret.fight_force or self.power end function
getMyHeroDtoOfPromotion(self)if self._heroPromotionData then for _,v in pairs(self._heroPromotionData)do if v:isMe()then
return v end end end end function getUpdatePowerTime(self)return self.updatePowerTime end function
resetPromotionHeroData(self,ret)if not self._heroPromotionData then self._heroPromotionData={}for i=1,ContestConst.
CONTEST_TOTAL_NUM do self._heroPromotionData[i]=ContestPromotionHeroDto:new()end end if ret==nil then return end local
playerLists=ret.playerLists or{}for k,info in pairs(playerLists)do local state=8-tonumber(k)local stateIsFinish=self.
_contestStateMap[state]:isFinish()for key,v in pairs(info.playerLists or{})do local herodto=self._heroPromotionData[
tonumber(key)]herodto:setPromotionData(v,state,stateIsFinish and true or false)end end end function
getPromotionHeroData(self)return self._heroPromotionData end function getSupportHerosBySatate(self,state)if self.
_heroSupportData then return self._heroSupportData end self._heroSupportData={}for _,v in pairs(self._heroPromotionData)
do if v:isEnterState(state)then table.insert(self._heroSupportData,v)end end table.sort(self._heroSupportData,function(a
,b)return a.power>b.power end)return self._heroSupportData end function getMySupportDataByState(self,state)local tb={}if
type(self._supportMap)~="table"or not self._supportMap[state]then return tb end for _,pos in pairs(self._supportMap[
state])do table.insert(tb,self._heroPromotionData[pos])end table.sort(tb,function(a,b)return a.power>b.power end)return
tb end function supportSuccess(self,state,pos)self._supportMap=self._supportMap or{}self._supportMap[state]=self.
_supportMap[state]or{}self._supportMap[state][pos]=pos end function isHasSupportByStatePos(self,state,pos)if type(self.
_supportMap)~="table"or not self._supportMap[state]then return false end if next(self._supportMap[state])then return
true end if not self._supportMap[state][pos]then return false end return true end function isHasSupportByState(self,
state)state=state or ContestConst.CONTEST_TIME_STATE_GET1 return type(self._supportMap)=="table"and self._supportMap[
state]~=nil end function setRankData(self,ret)self._heroRankTb={}for _,v in pairs(ret)do local dto=ContestHeroDto:new()
dto:setDataForRank(v)table.insert(self._heroRankTb,dto)end end function getHeroRankDatas(self)return self._heroRankTb
end function cruHasSupportSign(self)return self:isInSupportTime()and not self:isHasSupportByState()end end end,true)_R(
"game/gamedata/CopyData",function(...)module(...,_SC"BindableData",_PS)CopyChapterInfoDto=_RS"copy.CopyChapterInfoDto"
CopyInfoDto=_RS"copy.CopyInfoDto"CopyConst=_RM"copy.CopyConsts"BitArray=require("lib.BitArray")normalChapterList=nil
eliteChapterList=nil celebrityChapterList=nil _copyList=nil _isTM=false _B(_M,"_db",2140,"_mainData",2141,"_netConst",
2142)function methodName(a)return a:_netConst().CS_COPY_LIST end function parseData(a,b)a:parseCopyInfo(b,CopyConst.
COPY_TYPE_1)a:push2FixedTimeRefreshData()end function parseCopyInfo(a,b,c,d,e)if _G.type(b)~="table"then return end
local f=c a.fresherRewardIndex=(tonumber(b.fresherRewardIndex)or 0)+1 b=_G.type(b.copyData)=="table"and b.copyData or{}
local g=nil if f==CopyConst.COPY_TYPE_1 then a.normalChapterList={}g=a.normalChapterList elseif f==CopyConst.COPY_TYPE_2
then a.eliteChapterList={}g=a.eliteChapterList elseif f==CopyConst.COPY_TYPE_3 then a.celebrityChapterList={}g=a.
celebrityChapterList else Logger.showFatal("没有识别的副本类型"..f)return end a._copyList=a._copyList or{}if b~=nil then local h=
nil local i=false for j,k in pairs(b)do if tonumber(j)~=1000 then i=true break end end if not i then if f==CopyConst.
COPY_TYPE_1 then b={}local l={}l["star"]=0 l["prize"]=0 l["pass_strongh"]=0 l["box_reward_num"]=0 b["1001"]=l if not a.
_isTM then local m={}m["star"]=0 m["prize"]=0 m["pass_strongh"]=0 m["box_reward_num"]=0 b["1000"]=m end elseif f==
CopyConst.COPY_TYPE_2 then b={}local n={}n["star"]=0 n["prize"]=0 n["pass_strongh"]=0 n["box_reward_num"]=0 b["2001"]=n
end end for o,p in pairs(b)do o=tonumber(o)h=CopyChapterInfoDto:new()h.id=o h.copyIds={}h.copyIdMap={}h.starNum=
tonumber(p["star"])h.gotPointBoxNum=tonumber(p["box_reward_num"])h.gotRewards=BitArray:new()h.gotRewards:
setDecimal2BitArray(tonumber(p.prize))local q=a:_db().copyChapterReader:getCopyChapterInfoById(o)local r=0 local s=
tonumber(p.pass_strongh)h.passStronghNum=p.pass_strongh local t=#q.copyIds if s>t then Logger.showWarning(string.format(
"副本的据点数量有修改，检查是否是对的。章节ID：%d，已经通过的据点数量：%d, 实际据点最大数量：%d",o,s,#q.copyIds))s=t end local u=false if s<t then s=s+1 u=true
end for v=1,s do local w=tonumber(q.copyIds[v])h.copyIds[v]=w h.copyIdMap[w]=true if u==false and v==t then local x=a:
getCopyInfoDto(w)x.starNum=(a._isTM and d)and(e and 1 or 3)or 1 end end g[h.id]=h end a:_caleAllNextCopy(f)end end
function checkCopyChapterHasOpen(a,b)b=tonumber(b)local c=a:_db().copyChapterReader:getCopyChapterInfoById(b)if c.
requireChapters and#c.requireChapters>0 then for d,e in ipairs(c.requireChapters)do if not a:checkCopyChapterIsFinished(
e)then return false end end end if a.normalChapterList[b]or(a.eliteChapterList and a.eliteChapterList[b])then return a:
checkCopyChapterLevelLimit(b)or a:checkCopyChapterFcLimit(b)else return false end end function checkCopyChapterFcLimit(a
,b)b=tonumber(b)local c=a:_db().copyChapterReader:getCopyChapterInfoById(b)if(c.fc_require==nil or c.fc_require==0)then
return false end return c.fc_require<=a:_mainData().userdata.fight_force_max end function checkCopyChapterLevelLimit(a,b
)b=tonumber(b)local c=a:_db().copyChapterReader:getCopyChapterInfoById(b)return c.level_limit<=a:_mainData().userdata.
level end function checkCopyHasOpen(a,b)local c=a:_db().copyReader:getCopyInfoById(b).chapterId if not a:
checkCopyChapterHasOpen(c)then return false end local d=a:getChapterInfoDtoById(c)if not d then return false end return
d.copyIdMap[b]or false end function checkDataCbByType(a,b,c,d)local e=nil if b==CopyConst.COPY_TYPE_1 then e=a.
normalChapterList elseif b==CopyConst.COPY_TYPE_2 then e=a.eliteChapterList elseif b==CopyConst.COPY_TYPE_3 then e=a.
celebrityChapterList else Logger.showFatal("没有识别的副本类型"..b)return end if e then if c then c(d)end return end local
function f(e)a:parseCopyInfo(e,b)if c then c(d)end end g.network:sendMsg(a:_netConst().CS_COPY_LIST,f,{b})end function
methodArgs(a)return{CopyConst.COPY_TYPE_1}end function _caleAllNextCopy(a,b)local c=nil local d=nil if b==CopyConst.
COPY_TYPE_1 then d=a.normalChapterList elseif b==CopyConst.COPY_TYPE_2 then d=a.eliteChapterList elseif b==CopyConst.
COPY_TYPE_3 then d=a.celebrityChapterList else Logger.showFatal("没有识别的副本类型"..b)return end for e,f in pairs(d)do c=f if#c
.copyIds>0 then a:caleNextCopyByCopyId(c.copyIds[#c.copyIds])end end end function caleNextCopyByCopyId(a,b)local c={}if
b==nil then return c end local d=a:getCopyInfoDto(b)if d.starNum<1 then return c end local e=a:_db().copyReader:
getCopyInfoById(b)local f=e.openCopyIds for g=1,#f do local h=tonumber(f[g])local i=a:getCopyInfoDto(h)if i.starNum<1
then i=a:_db().copyReader:getCopyInfoById(h)if e.chapterId==i.chapterId then table.insert(c,h)end local j=a:
_getOrCreateChapterInfo(i.chapterId)local k=true k=not j.copyIdMap[h]if k then table.insert(j.copyIds,h)end j.copyIdMap[
h]=true end end a:_checkOpenNextChapter(e)return c end function _checkOpenNextChapter(a,b)local c=a:_db().
copyChapterReader:getCopyChapterInfoById(b.chapterId)if c.copyIds[#c.copyIds]~=b.id then return false end for d=1,#c.
openChapters do a:openChapter(c.openChapters[d])end return true end function openChapters(a,b)if b==nil then return
false end for c,d in ipairs(b)do a:openChapter(d)end return true end function checkCopyChapterIsFinished(a,b)if b==nil
then return true end local c=a:_db().copyChapterReader:getCopyChapterInfoById(b)local d=a:getChapterInfoDtoById(b)if not
d then return false end local e=#d.copyIds if#c.copyIds==e then local f=a:getCopyInfoDto(c.copyIds[#c.copyIds])return f.
starNum>0 end return false end function checkCopyIsFighted(a,b)local c=a:getCopyInfoDto(b)if c==nil then return false
end return c.starNum>0 end function openChapter(a,b)if b==nil then return end local c=a:_db().copyChapterReader:
getCopyChapterInfoById(b)if c.requireChapters and#c.requireChapters>0 then for d,e in ipairs(c.requireChapters)do if not
a:checkCopyChapterIsFinished(e)then return end end end local f=a:_getOrCreateChapterInfo(b)if f.copyIds[1]~=c.copyIds[1]
then local g=a:getCopyInfoDto(c.copyIds[1])table.insert(f.copyIds,g.id)f.copyIdMap[g.id]=true end end function
_getOrCreateChapterInfo(a,b)local c=a:_db().copyChapterReader:getCopyChapterInfoById(b)local d={}if c.copyType==
CopyConst.COPY_TYPE_1 then d=a.normalChapterList elseif c.copyType==CopyConst.COPY_TYPE_2 then d=a.eliteChapterList
elseif c.copyType==CopyConst.COPY_TYPE_3 then d=a.celebrityChapterList end local e=d[b]if e then return e end e=
CopyChapterInfoDto:new()e.gotRewards=BitArray:new()e.gotRewards:setDecimal2BitArray(0)e.id=b d[b]=e return e end
function getChapterInfoDtoById(a,b)local c=nil if a.normalChapterList then c=a.normalChapterList[b]if c then return c
end end if a.celebrityChapterList then c=a.celebrityChapterList[b]if c then return c end end if a.eliteChapterList then
return a.eliteChapterList[b]end return nil end function fixedTimeRefreshData(a)print(
"-==============fixedTimeRefreshView")a:_reInitCopyInfo()super.fixedTimeRefreshData(a)end function _reInitCopyInfo(a)if
not a._copyList then return end for b,c in pairs(a._copyList)do c.resetNum=0 c.canDefeatNum=a:_db().copyReader:
getCopyInfoById(b).chanllengeTimesLimit end end function getCopyInfoDto(a,b)if not a._copyList[b]then local c=
CopyInfoDto:new()c.id=tonumber(b)c.canDefeatNum=a:_db().copyReader:getCopyInfoById(b).chanllengeTimesLimit c.resetNum=0
c.starNum=0 a._copyList[b]=c end return a._copyList[b]end function getCopyCanDefeatNum(a,b)local c=a:getCopyInfoDto(b)if
c then return c.canDefeatNum end return 0 end function getCopyMaxNum(a,b)local c=a:_db().copyReader:getCopyInfoById(b)
return c.chanllengeTimesLimit end function checkCopyChapterHasNotGetBoxReward(a,b)local c=a:_db().copyChapterReader:
getCopyChapterInfoById(b)local d=nil local e=1 local f=0 local g=a:getChapterInfoDtoById(b)if g then f=g.starNum else
return false end for h=1,3 do d=c:getScoreByBoxIndex(h)if d and d<=f and g.gotRewards:getBitValueByIndex(h)==0 then
return true end end return false end function getPassCopyNum(a)local b=0 for c,d in pairs(a.normalChapterList)do if a:
checkCopyChapterIsFinished(c)then b=b+1 end end return b end function getAllBoxByChapter(a,b)local c=a:_db().
copyChapterReader:getCopyChapterInfoById(b)local d=c.copyIds local e={}for f=1,#d do local g=d[f]if a:
checkHasBoxByCopyId(g)then e[#e+1]=g end end return e end function checkHasBoxByCopyId(a,b)local c=a:_db().copyReader:
getCopyInfoById(b)return c.hasBox end end)_R("game/gamedata/CrossBattleData",function(...)module(...,_SC"BindableData",
_PS)RpNode=_RS"redPoint.RpNode"CrossBattleConst=_RC"CrossBattleConst"function methodName(a)return g.netConst.
CS_CROSSBATTLE_GET_INFO end _B(_M,"methodArgs",37)function toString(a)return"CrossBattleData"end _B(_M,"ctor",223)
function parseData(a,b)if type(b)~="table"or next(b)==nil then return end a:resetTimer()if b.stage=="cult"then a.enemys=
b.topList else a.enemys=b.enemies a.win_num=b.win_num a.atk_num=b.atk_num a.is_angry=b.is_angry a.bought_refresh=b.
refresh_num a.bought_angry=b.buy_angry_num a.bought_atk=b.buy_atk_num a.rec_box=b.fetch_win_reward_info a.score=b.score
a.max_fight_force=b.hero_max_fight_force local c,d,e=a:getTimePointsAndThisState()Logger.showInfo("HEU--%s--%s",a:
getRefreshPrice(),a:getChallengePrice(4))g.mainData.userdata:bindSetter("level",a.resetRewardInfo,a)a:resetRewardInfo()
end a.is_auto=false a:push2FixedTimeRefreshData()sendNotification(g.noteConst.NOTE_CROSSBATTLE_PASS_DAY)a:resetRedPoint(
)end function fixedTimeRefreshData(a)Logger.showInfo("fixedTimeRefreshData--CROSS")local b=g.databaseManager.
crossBattleConfigReader:getRowById(1)a.atk_num=b["challenge_times"]a.rec_box={}a.bought_atk=0 a.win_num=0 a.
bought_challenge_num=0 a:initdata()end _B(_M,"getCurJifen",95)function addJiFen(a,b)a.score=a.score+b end function
changeAngry(a)if a.is_angry==0 then a.is_angry=1 else a.is_angry=0 end end function getAuto(a)return a.is_auto end
function setAuto(a,b)a.is_auto=b end function getAngry(a)return a.is_angry end function getAtkNum(a)return a.atk_num or 0 end
function decAtkNum(a)if a.is_angry==1 then a.atk_num=(a.atk_num or 0)-a:getAngryUse()else a.atk_num=(a.atk_num or 0)-1 end end
function getWinNum(a)return a.win_num or 0 end function getRefreshPrice(a)local b=g.databaseManager.crossBattleConfigReader:
getRowById(1)local c=b.refresh_use local d=0 d=g.util.getCostByTimes(c,a.bought_refresh or 0)return d end function
getAngryPrice(a)local b=g.databaseManager.crossBattleConfigReader:getRowById(1)local c=b.angry_cost local d=0 d=g.util.
getCostByTimes(c,a.bought_angry or 0)return d end function addAngryedNum(a)a.bought_angry=(a.bought_angry or 0)+1 end function
addBoughtRefresh(a)a.bought_refresh=(a.bought_refresh or 0)+1 end function getChallengePrice(a,b)local c=g.databaseManager.
crossBattleConfigReader:getRowById(1)local d=c.challenge_price local e=0 local ba=a.bought_atk or 0 for f=1,b do local h=0 h=g.util.getCostByTimes(
d,ba+f-1)e=e+h end return e end function getMaxChallenge(a)local b=g.databaseManager.crossBattleConfigReader:
getRowById(1)return b.challenge_limit end function resetRewardDailyWin(a)a.daily_reward={}local b=g.databaseManager.
crossBattleConfigReader:getRowById(1)for c,d in pairs(b.daily_win_reward)do local e={}e["need_num"]=d e["reward"]=b[
"win_reward"..c]e["state"]=0 table.insert(a.daily_reward,e)end end function resetEnemy(a,b)a.enemys=b end function
setEnemyDefeat(a,b)a.enemys[b]["defeat"]=true end function getEnemy(a)return a.enemys end function sortEnemyForAuto(a)
local b={}return a.enemys end function getAutoPos(a)local b=a:sortEnemyForAuto()local c=-1 for d=1,#b do if b[d][
"defeat"]==false then c=d-1 break end end return c end function updateAttackNum(a,b)a.atk_num=(a.atk_num or 0)+b end function
updateBoughtAttackNum(a,b)a.bought_atk=(a.bought_atk or 0)+b end function getBoughtAttackNum(a)return a.bought_atk or 0 end function
getJifen(a,b)local c=g.databaseManager.crossBattleConfigReader:getRowById(1)local d=a.max_fight_force if d==nil or a.
enemys[b].hero_max_fight_force==nil then return 0 end local e=a.enemys[b].hero_max_fight_force/d if e<=0.5 then e=0.5
elseif e>=1.5 then e=1.5 end local f=math.floor(c.base_score*e)return f end function win(a)a.win_num=a.win_num+1 a:
resetRewardInfo()end function resetRewardInfo(a)local b=g.databaseManager.crossBattleConfigReader:getRowById(1)a.
luckInfo={}local c=a.win_num or 0 for d=1,#(b.daily_win_reward)do local e={}e.need_num=b.daily_win_reward[d]e.reward=b[
"win_reward"..d.."_1"]local f=g.mainData.userdata.level if f>=b.daily_win_reward_lvl[1]and f<b.daily_win_reward_lvl[2]
then e.reward=b["win_reward"..d.."_2"]end e.state=0 if e.need_num<=c then e.state=1 for h,i in pairs(a.rec_box or{})do
if tonumber(h)==e.need_num then e.state=-1 end end else e.state=0 end a.luckInfo[d]=e end return a.luckInfo end function
checkBoxRed(a)if a.luckInfo==nil or next(a.luckInfo)==nil then return false end for b,c in pairs(a.luckInfo)do if c.
state==1 then return true end end return false end function receiveBox(a,b)a.luckInfo[b]["state"]=-1 a.rec_box[tostring(
a.luckInfo[b].need_num)]=true end function getRewardInfo(a)return a.luckInfo end _B(_M,"getAngryUse",10)function
resetRedPoint(a)sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.CAMPAIGN_CROSSBATTLE})end
function checkRedPoint(a)if a.battle_state==CrossBattleConst.STATE_BATTLE and a.atk_num~=nil and(a:checkBoxRed()==true
or(a.atk_num>0))then Logger.showInfo("checkRedPoint--")return true else Logger.showInfo("checkRedPoint--false")return
false end end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_87}end function getOpenStr(a)local b=g.
databaseManager.crossBattleConfigReader:getRowById(1)local c=string.format("%06d",b.begin_time[2])return lang("number_"
..b.begin_time[1]),string.sub(c,1,2)..":"..string.sub(c,3,4)..":"..string.sub(c,5,6)end function
getTimePointsAndThisState(a)local b=g.databaseManager.crossBattleConfigReader:getRowById(1)local c={(b.begin_time[1]+1)%
7,g.timeUtil:getSecondByStr(b.begin_time[2])}local d={(b.end_time[1]+1)%7,g.timeUtil:getSecondByStr(b.end_time[2])}local
e={(b.reward_time[1]+1)%7,g.timeUtil:getSecondByStr(b.reward_time[2])}local f=g.timeManager:getServerTime()local h=g.
timeUtil:getDateByTime(f)local i=f-h.wday*86400-h.hour*60*60-h.min*60-h.sec local j=i+c[1]*86400+c[2]local k=i+c[1]*
86400+c[2]local l=i+d[1]*86400+d[2]local m=i+e[1]*86400+e[2]if c[1]>d[1]then l=l+7*86400 m=m+7*86400 else if c[1]>e[1]
then m=m+7*86400 end end if f<k then k=k-7*86400 l=l-7*86400 m=m-7*86400 else if f>k+7*86400 then k=k+7*86400 l=l+7*
86400 m=m+7*86400 end end local n=CrossBattleConst.STATE_CULT local o=k+7*86400-f if f<l and f>=k then n=
CrossBattleConst.STATE_BATTLE o=l-f elseif f>=l and f<m then n=CrossBattleConst.STATE_REWARD o=m-f end return n,o,c,d,e
end function mainCheckState(a)local b,c=a:getTimePointsAndThisState()a.battle_state=b return b,c end function
resetTimer(a)a:closeTimer()local b,c=a:mainCheckState()Logger.showInfo("当前状态---%s,%s",b,c)local d=function()a:
changeState()end if c<=0 then return end a.timeId=g.timerManager:addTimer(c,d)end function changeState(a)a:resetTimer()a
:initdata()Logger.showInfo("state change -------------------------------------------------------------%s",a.battle_state
)end function getState(a)return a.battle_state end function closeTimer(a)if a.timeId~=nil then a.timeId=g.timerManager:
removeTimer(a.timeId)a.timeId=nil end end end)_R("game/gamedata/DailyCopyData",function(...)module(...,_SC"BindableData"
,_PS)CopyNote=_RC"CopyNote"function ctor(a)super.ctor(a)a._data={}local b=((g.isTM or string.find(tostring(a._NAME or"")
,"game_TM",1,true)~=nil)and g.noteConst_TM)or g.noteConst regNotification(b.OPENSWITCH_OPEN_NOTE,a._switchNodeOpen,a)
regNotification(b.LEVEL_CHANGE_NOTE,a._switchNodeOpen,a)end function _levelChange(a,b)a:checkAllDailyCopyData()end
function _switchNodeOpen(a,b)a:checkAllDailyCopyData()end function getAllCopyCanFightNum(a)local b=a:_getAllOpenCopyIds(
)local c=0 for d,e in pairs(b)do c=c+a:getLastNumById(e)end return c end function checkAllDailyCopyData(a,b,c,d)if not g
.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_27)then a:_doBack(b,c)return end local e=a:
_getAllOpenCopyIds()a._data=a._data or{}local f=0 local function h()f=f+1 if f>#e then local i=a:hasDailyCopyRedPoint()
sendNotification(CopyNote.DAILY_COPY_RED_POINT_CHANGE,{isSweep=d})sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE
,{key=g.menuConst.CAMPAIGN_DAY})a:_doBack(b,c)a:push2FixedTimeRefreshData()else a:getDataFromServer(e[f],h)end end h()
end function hasDailyCopyRedPoint(a)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_27)then return
false end for b,c in pairs(a._data)do if a:hasDailyCopyRedPointById(b)then return true end end return false end function
hasDailyCopyRedPointById(a,b)if not a:_checkHasOpenCopyById(b)then return false end local c=a._data[b]if c then return c
.lastNum>0 end return false end function _checkHasOpenCopyById(a,b)if not g.mainData.openSwitchData:isAlreadyOpen(g.
openSwitchConst.NODE_27)then return false end b=b local c=g.databaseManager.dailyCopyReader:getDailyCopyDto(b)if g.
mainData.userdata.level>=c.openLevel and(not c.openSwitchNode or g.mainData.openSwitchData:isAlreadyOpen(c.
openSwitchNode))then if a:checkHasOnWeekDay(c.openDays)then return true end end return false end function
_getAllOpenCopyIds(a)local b=g.databaseManager.dailyCopyReader:getAllCopyIDs()table.sort(b)local c={}for d=1,#b do local
e=tonumber(b[d])if a:_checkHasOpenCopyById(e)then c[#c+1]=e end end return c end _B(_M,"checkHasOnWeekDay",3396,
"checkIsWeekDayByDay",4222)function getDataFromServer(a,b,c,d)a._data=a._data or{}if a._data[b]then a:_doBack(c,d)return
end local e={}e.lastNum=0 e.passIds={}a._data[b]=e g.network:sendMsg(g.netConst.CS_DAILY_COPY_GET_INFO,function(e)a:
_parseInfo(b,e,c,d)end,{b})end function _parseInfo(a,b,c,d,e)local f={}f.lastNum=c.last_num f.passIds=c.pass a._data[b]=
f a:_doBack(d,e)end function fixedTimeRefreshData(a)if a._data then for b,c in pairs(a._data)do local d=g.
databaseManager.dailyCopyReader:getDailyCopyDto(b)c.lastNum=d.maxNum end end sendNotification(CopyNote.
DAILY_COPY_RED_POINT_CHANGE)end function passCopyPoint(a,b,c)if a:checkCopyPointHasPass(b,c)then return false end local
d=a._data[b]if d then d.passIds[#d.passIds+1]=c end sendNotification(CopyNote.DAILY_COPY_POINT_PASS)return true end
function checkCopyPointHasPass(a,b,c)if not c then return true end local d=a._data[b]if d then for e,f in ipairs(d.
passIds)do if f==c then return true end end end return false end function reduceFightNum(a,b,c,d)local e=a._data[b]if e
then e.lastNum=e.lastNum-c a:checkAllDailyCopyData(nil,nil,d)end end function sweepReduceFightNum(a,b,c,d)a:
reduceFightNum(b,c,d)end function getLastNumById(a,b)local c=a._data[b]if not c then return 0 end return c.lastNum or 0
end _B(_M,"_doBack",1266)end)_R("game/gamedata/DarkGoldCopyData",function(...)module(...,seeall(
"game.gamedata.base.BaseMultiCopyData"),_PS)DarkGoldCopyChapterInfoDto=_RM
"darkGoldCopy.struct.DarkGoldCopyChapterInfoDto"_chapterDtoClass=DarkGoldCopyChapterInfoDto _toStringName=
"DarkGoldCopyData"_csMethodConst="CS_DARKGOLDCOPY_GET_INFO"_chapterReaderKey="darkGoldCopyChapterReader"_freeNumKey=
"darkGoldCopy_freeNum"_limitNumKey="darkGoldCopy_limitNum"_openSwitchNode="NODE_136"end)_R("game/gamedata/DayTaskData",
function(...)module(...,_SC"BindableData",_PS)TaskDto=_RS"task.TaskDto"TaskConsts=_RM"task.TaskConsts"TaskNote=_RC
"TaskNote"AdRpNode=_RS"redPoint.AdRpNode"taskList=nil _allTaskIds=nil isTaskDataChange=nil score=nil super_checkin_score
=nil function ctor(a)a.taskRedP=AdRpNode:new()a.taskRedP:setChangeCallback(function(a)sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_RENWU,isShow=a,isAct=true})end)end function addScore(a,b)local c=tonumber(b)or 0 a.score=(tonumber(a.score)or 0)+c a:_checkRedPoint()sendNotification(g.act4YearConst.ADD_SCORE,{diff_score=c})end _B(_M,"setBoxRewardGot",
1591)function isBoxGotReward(a,b)return a._boxInfo[b]or false end function parseBoxInfo(a,b)if b==nil then return end
for c in pairs(b)do local d=g.databaseManager.dayTaskPointReader:getIdByScore(c)a._boxInfo[d]=true end end function
methodName(a)return g.netConst.CS_DAYTASK_LIST end function getRefreshUserLevel(a)return a._userLevel end function
parseData(a,b)a.taskList={}a._boxInfo={}if b==nil then return end a:_initRedPoint()a.super_checkin_score=tonumber(b[
"super_checkin_score"])or 0 a.score=tonumber(b["active_point"]or b["point"])or 0 a._userLevel=b["level"]a:parseBoxInfo(b["va_receive_point"])a._allTaskIds
=g.databaseManager.dayTaskReader:getAllIds()a:taskUpdate(b["dailytask"])a:_regNotBeginDayTask()a.isTaskDataChange=false
local function c(b)a:taskUpdate(b)sendNotification(TaskNote.TASK_UPDATE_NOTE)end if not a._isInited then g.network:
regPushCallback(g.netConst.SC_DAYTASK_UPDATE,c)end a._isInited=true a:push2FixedTimeRefreshData()a:
push2FixedTimeRefreshNoDelay()end function fixedTimeRefreshData(a)a:resetState()a:initdata(function()sendNotification(TaskNote.TASK_UPDATE_NOTE)end)end function _initRedPoint(a)local b b=
AdRpNode:new()b:setLeafCheckCallback(function()for b,c in pairs(a.taskList)do if a:isTaskCanShow(c)and c.status==
TaskConsts.STATUS_CAN_SUBMIT then return true end end local d=g.databaseManager.dayTaskPointReader:getAllIds()for e,f in
pairs(d)do if not a:isBoxGotReward(f)then local h=g.databaseManager.dayTaskPointReader:getInfoById(f,a:
getRefreshUserLevel())if h.score<=(tonumber(a.score)or 0)and#h["reward"]>0 then return true end end end return false end
)b:setChangeCallback(function(a)sendNotification(TaskNote.RED_POINT_UPDATE_NOTE)end)a.dayTaskRedP=b a.taskRedP:addChild(
b)end function _checkRedPoint(a)a.dayTaskRedP:refreshState()end function isTaskCanShow(a,b)if b.openTime then return b.
openTime<g.timeManager:getServerTime()and b.closeTime>g.timeManager:getServerTime()and b.levelLimit<=g.mainData.userdata
.level end return b.levelLimit<=(g.mainData.userdata.level or 0)end function _regNotBeginDayTask(a)local function b(b)a.
isTaskDataChange=not a.isTaskDataChange end for c=1,#a._allTaskIds do local d=a._allTaskIds[c]local e=a.taskList[d]if e
==nil then e=TaskDto:new(d,TaskDto.DAILY_TASK)if e.openTime then local f=e.openTime-g.timeManager:getServerTime()if f>0
then g.timerManager:addTimer(f,nil,b,1,nil,d)end end a.taskList[d]=e end end end function taskUpdate(a,b)if b==nil then
return end for c,d in pairs(b)do local e=tonumber(c)local f=a.taskList[e]if f==nil then f=TaskDto:new(e,TaskDto.
DAILY_TASK)a.taskList[e]=f end f:updateStatusByServerObj(d)end a:_checkRedPoint()end function getScore(a)return a.score
or 0 end function getSuperCheckInScore(a)return a.super_checkin_score or 0 end function addSuperCheckInScore(a,b)a.
super_checkin_score=(tonumber(a.super_checkin_score)or 0)+(tonumber(b)or 0)end function delSuperCheckInScore(a,b)a.super_checkin_score=(tonumber(a.
super_checkin_score)or 0)-(tonumber(b)or 0)end function fixedTimeRefreshNoDelay(a)a.super_checkin_score=0 sendNotification(g.noteConst.
NOTE_SUPER_CHECK_IN_REFRESH_PANEL)end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_18}end end)_R(
"game/gamedata/DestinyData",function(...)module(...,_SC"BindableData",_PS)DestinyConst=_RM
"destiny.destinyConst.DestinyConst"DestinyItem=_RM"destiny.components.DestinyItem"destinyPageMap=nil destinyAttrMap=nil activityMap=nil function ctor(a)super.ctor(a)a.destinyPageMap={}a.destinyAttrMap={}a.activityMap={}end function methodName(a)return g.netConst.CE_DESTINY_GET_INFO end _B(_M,"methodArgs",196)function
getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_20}end function toString(a)return"DestinyData"end function parseData(
a,b)a.destinyPageMap=a:createDestinyMap()for c,d in pairs(b)do local e=a.destinyPageMap[tonumber(c)]for f,h in
ipairsByKey(toarray(e))do if f<=d then h:setStatus(DestinyConst.STAR_CLOSE)end end end a.destinyAttrMap=a:createAttrMap(
)a.activityMap=a:creatActivityMap()print("============== activityMap ==============")print(g.util:tableToString(a.
activityMap))end function createDestinyMap(a)local b=g.databaseManager.destinyPageReader:getAllPageData()local c={}for d
,e in pairs(b)do local f={}for h,i in ipairs(type(e and e.destiny_ids)=="table"and e.destiny_ids or{})do local j=
DestinyItem:new()j:setData(DestinyConst.STAR_OPEN,g.databaseManager.destinyReader:getRowById(i))f[i]=j end c[d]=f end
return c end function createAttrMap(a)local b={}for c,d in pairs(a.destinyPageMap)do for e,f in pairs(d)do if f.status==
DestinyConst.STAR_CLOSE and f.data.reward_type==DestinyConst.REWARD_TYPE_1 then local g=f.data.base_attr[1][1]local h=f.
data.base_attr[1][2]if b[g]==nil then b[g]=h else b[g]=b[g]+h end end end end return b end function addAttrToMap(a,b)if
b.data.reward_type==DestinyConst.REWARD_TYPE_1 then local c=b.data.base_attr[1][1]local d=b.data.base_attr[1][2]if a.
destinyAttrMap[c]==nil then a.destinyAttrMap[c]=d else a.destinyAttrMap[c]=a.destinyAttrMap[c]+d end end end function
groupAllAddedAttrs(a)local b={}for c,d in pairs(a.destinyAttrMap or{})do table.insert(b,{c,d})end return b end function
getAttr(a,b)a.destinyAttrMap=a.destinyAttrMap or{}return a.destinyAttrMap[b]or 0 end function creatActivityMap(a)local b
={}for c,d in pairs(a.destinyPageMap)do for e,f in pairs(d)do if f.status==DestinyConst.STAR_CLOSE and f.data.
reward_type==DestinyConst.REWARD_TYPE_4 then b[f.data.activity_id]=true end end end return b end function
addToMapActivity(a,b)local c=b.data.activity_id a.activityMap[c]=true end function getActivity(a,b)a.activityMap=a.
activityMap or{}return a.activityMap[b]or false end end)_R("game/gamedata/DevilCopyData",function(...)module(...,seeall(
"game.gamedata.base.BaseDefeatCopyData"),_PS)_toStringName="DevilCopyData"_csMethodLiteral="devilCopy.getLoginInfo"
_configReaderKey="devilConfigReader"_openSwitchNode="NODE_157"function checkIsOpen(a)if not g.mainData.openSwitchData:
isAlreadyOpen(g.openSwitchConst.NODE_157)then return false end if not g.mainData.userdata.devil_copy_shop_close_time or
tonumber(g.mainData.userdata.devil_copy_shop_close_time)==0 then return true end if tonumber(g.timeManager:
getServerTime())>=tonumber(g.mainData.userdata.devil_copy_shop_close_time)then return false end return true end function
getDevilConfigReader(a)return a:_getConfigRow()end end)_R("game/gamedata/DiscoverData",function(...)module(...,_SC
"BindableData",_PS)DiscoverEliteItem=_RM"discover.elite.DiscoverEliteItem"RpNode=_RS"redPoint.RpNode"_discover_times=nil
_enemy_info=nil _reward_chapters=nil _pass_chapters=nil _schedule_info=nil _schedule_change=nil eliteData=nil
NEXT_DISCOVER_ELITE_NUM=4 function ctor(a)super.ctor(a)a._reward_chapters={}a._pass_chapters={}a._schedule_info={}a.
eliteData={}a.elite_max_layer=0 a.elite_cur_layer=0 a.elite_attack_num=0 a.elite_buy_attack_num=0 end function
methodName(a)return g.netConst.CS_DISCOVER_GET_REWARD_CITY end _B(_M,"methodArgs",37)function toString(a)return
"DiscoverData"end function parseData(a,b)if type(b)~="table"then return end a._reward_chapters={}a._pass_chapters={}a.
_schedule_info={}local c=type(b["reward"])=="table"and b["reward"]or{}for d,e in pairs(c)do a._reward_chapters[e]=true
end local f=type(b["pass_city"])=="table"and b["pass_city"]or{}for g,h in pairs(f)do a._pass_chapters[h]=true end local
i=type(b["kill_num"])=="table"and b["kill_num"]or{}for j,k in pairs(i)do if type(k)=="table"then local l=k["city"]local
m=k["kill_num"]if l and m then local n={}n["kill_num"]=m n["max_num"]=a:getMaxMonsterNumById(l)a._schedule_info[l]=n end
end end for o,p in pairs(a._schedule_info)do a:setNextScheduleInfo(o)end a.elite_max_layer=tonumber(b["elite_max_layer"]
)or 0 a.elite_cur_layer=tonumber(b["elite_cur_layer"])or 0 a.elite_attack_num=tonumber(b["elite_attack_num"])or 0 a.
elite_buy_attack_num=tonumber(b["elite_buy_attack_num"])or 0 a:_initEliteTowerData()a:push2FixedTimeRefreshData()end
function fixedTimeRefreshData(a)a.elite_attack_num=0 a.elite_buy_attack_num=0 end function getMaxMonsterNumById(a,b)if b
then local c=g.databaseManager.discoverChooseReader:getMonsterNumberById(b)return c+1 end end function addBindable(a)g.
mainData.userdata:bindSetter("energy",a.updateEnergy,a)end function updateEnergy(a)local b,c=a:getCanDiscoverTimes()a.
_discover_times=c or 0 sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_JIAOFEI,num
=a._discover_times,isAct=false})end function setEnemyInfoById(a,b,c)if not a._enemy_info then a._enemy_info={}end if b
and c then local d={}d["cur_hp"]=c.cur_hp d["monster_id"]=c.monster_id d["attack_times"]=c.attack_times d["kill_num"]=c.
kill_num or 0 d["is_pass"]=c.is_pass or 0 d["have_first_reward"]=c.have_first_reward or 0 a._enemy_info[b]=d end end
function attackBoss(a,b,c)if not b or not c then return end local d=a:getEnemyInfoById(b)if not d then return end local
e={}if c["new"]then e["cur_hp"]=c["new"]["cur_hp"]e["monster_id"]=c["new"]["monster_id"]e["attack_times"]=0 e["kill_num"
]=0 e["is_pass"]=1 e["have_first_reward"]=d["have_first_reward"]if not d["have_first_reward"]or d["have_first_reward"]<=
0 then a._reward_chapters[b]=true end if not a._pass_chapters[b]then a._pass_chapters[b]=true a:checkElite()end if a.
_schedule_info[b]then a._schedule_info[b]["kill_num"]=0 a:setNextScheduleInfo(b)end a._schedule_change=true end a:
setEnemyInfoById(b,e)end function attackMonster(a,b,c)if not b or not c then return end local d=a:getEnemyInfoById(b)if
not d then return end local e={}local f=d["kill_num"]or 0 local g=d["attack_times"]if c["new"]then f=f+1 g=0 e["cur_hp"]
=c["new"]["cur_hp"]e["monster_id"]=c["new"]["monster_id"]if a._schedule_info[b]then local h=a._schedule_info[b][
"kill_num"]a._schedule_info[b]["kill_num"]=h+1 a._schedule_change=true else a._schedule_info[b]={}a._schedule_info[b][
"kill_num"]=1 a._schedule_info[b]["max_num"]=a:getMaxMonsterNumById(b)a._schedule_change=true end else local i=c[
"damage"]e["cur_hp"]=math.max(d["cur_hp"]-i,0)e["monster_id"]=d["monster_id"]g=g+1 end e["attack_times"]=g e["kill_num"]
=f e["have_first_reward"]=d["have_first_reward"]e["is_pass"]=d["is_pass"]a:setEnemyInfoById(b,e)end function
setNextScheduleInfo(a,b)if not b then return end local c=g.databaseManager.discoverChooseReader:getChooseDisoverByID(b)
local d=c["next_id"]local e=a:getIsPassById(b)if d and not a._schedule_info[d]and e then local f={}f["kill_num"]=0 f[
"max_num"]=a:getMaxMonsterNumById(d)a._schedule_info[d]=f end end function getCanDiscoverTimes(a)local b=g.
databaseManager.discoverConfigReader:getDiscoverConfig()local c=b["use_energy"]local d=nil for e,f in pairs(c)do local h
=f[1]local i=f[2]if h and g.priceTypeConst.ENERGY==h and i then d=i break end end local j=g.mainData.userdata:getEnergy(
)if j and d then local k=math.floor(j/d)if k>0 then return true,k else return false end end return false end function
getCanGetRewardChapter(a)if a._reward_chapters then for b,c in pairs(a._reward_chapters)do if c then return true end end
end end function getFirstReward(a,b)if not b then return end local c=a:getEnemyInfoById(b)if not c then return end c[
"have_first_reward"]=1 a._reward_chapters[b]=nil end function getIsPassById(a,b)if not b then return end return a.
_pass_chapters[b]end function getEnemyInfoById(a,b)if a._enemy_info and b then return a._enemy_info[b]end end function
getCanGetRewardById(a,b)if a._reward_chapters and b then return a._reward_chapters[b]end end function
getScheduleInfoById(a,b)if a._schedule_info then return a._schedule_info[b]end end function onRpNodeRootChange(a,b)
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_JIAOFEI,isShow=b})end function
creatRpNode(a)if not a.rpNode_root then a.rpNode_root=RpNode:new()a.rpNode_root:setRootChangeCallback(function(b)a:
onRpNodeRootChange(b)end)a.rpNode_times=RpNode:new()a.rpNode_times:setLeafCheckCallback(function()return a:
getCanDiscoverTimes()end)a.rpNode_root:addChild(a.rpNode_times)end end function getHaveTimesOrBoxReward(a)if a:
getCanGetRewardChapter()then return true end return a:getCanDiscoverTimes()end function getFarestChapterInfo(a)local b=g
.databaseManager.discoverChooseReader:getFisrtChapterId()if a._schedule_info and a._schedule_info[b]then local c=b local
d=c while(c and a._schedule_info[c])do d=c local e=g.databaseManager.discoverChooseReader:getChooseDisoverByID(c)c=e[
"next_id"]end local f={}f["id"]=d f["kill_num"]=a._schedule_info[d]["kill_num"]f["max_num"]=a._schedule_info[d][
"max_num"]return f else local h={}h["id"]=b h["kill_num"]=0 h["max_num"]=a:getMaxMonsterNumById(b)return h end end
function getFisrtChapterFirstPass(a)local b=g.databaseManager.discoverChooseReader:getFisrtChapterId()if a.
_schedule_info and a._schedule_info[b]then local c=a._schedule_info[b]local d=c["kill_num"]if d and d>=1 then return
true end end end function getSecondChapterId(a)local b=g.databaseManager.discoverChooseReader:getFisrtChapterId()local c
=g.databaseManager.discoverChooseReader:getChooseDisoverByID(b)return c["next_id"]end function
getSecondChapterFirstPass(a)local b=a:getSecondChapterId()if a._schedule_info and a._schedule_info[b]then local c=a.
_schedule_info[b]local d=c["kill_num"]if d and d>=1 then return true end end end function getIsFirstChapterSecondEnemy(a
,b)if not b then return end local c=g.databaseManager.discoverChooseReader:getFisrtChapterId()if c==b then local d=a.
_schedule_info[c]local e=d["kill_num"]if e and e==2 then return true end end end _B(_M,"setEliteLayer",577)function
addEliteAttackNum(a)a.elite_attack_num=a.elite_attack_num+1 sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=
g.menuConst.MAIN_TIPS_MENU_DISCOVER_ELITE})end function addEliteAttackBuyTimes(a,b)a.elite_buy_attack_num=a.
elite_buy_attack_num+b sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.
MAIN_TIPS_MENU_DISCOVER_ELITE})end function getEliteAttackTimes(a)return g.databaseManager.discoverConfigReader:
getFreeEliteTimes()+a.elite_buy_attack_num-a.elite_attack_num end function isOpen(a)return g.mainData.userdata.level>=g.
databaseManager.discoverConfigReader:getEliteOpenLv()end function checkEliteAttackTimes(a)if not a:isOpen()then return
false end if a.elite_buy_attack_num==nil or a.elite_attack_num==nil then return false end if a:checkEliteHasActivate()==
false then return false end if a:getEliteAttackTimes()>0 then return true else return false end end function checkTip(a)
if a._first_login==nil then a._first_login=true return a:checkEliteAttackTimes()else return false end end function
checkEliteHasActivate(a)for b,c in ipairs(a.eliteData)do if not(c==-1)then if c.isActivate==true then return true end
end end return false end function getCanBuyTimes(a)return g.databaseManager.vipReader:getDiscoverBuyLimit(g.mainData.
userdata.vip)-a.elite_buy_attack_num end function checkElite(a)for b,c in ipairs(a.eliteData)do if not(c==-1)then if not
c.isActivate then if a:getIsPassById(c.dbItem["pre_id"])then c.isActivate=true if c.isCurrent then c.isOpen=true end
sendNotification(g.noteConst.NOTE_DISCOVER_ELITE_RED_POINT)end end end end end function _initEliteTowerData(a)a.
eliteData={}a.elite_max_layer=tonumber(a.elite_max_layer)or 0 local b=g.databaseManager.discoverEliteReader:
getDiscoverEliteDataByMaxNum(a.elite_max_layer+NEXT_DISCOVER_ELITE_NUM)or{}for c,d in ipairs(b)do local e=
DiscoverEliteItem:new()local f=false local h=false local i=false local j=false if d==-1 then a.eliteData[c]=-1 else if a
:getIsPassById(d["pre_id"])then j=true if a.elite_max_layer>=d.id then h=true end end if a.elite_max_layer+1==d.id then
i=true if j then f=true end end e:initData(d,h,i,f,j)a.eliteData[d.id]=e end end for k,l in ipairs(a.eliteData)do if not
(l==-1)then if l.isActivate then local m=l.dbItem["pre_elite_id"]if m then if a.eliteData[m].isPass==true then l.isOpen=
true end else l.isOpen=true end end end end end _B(_M,"eliteDiscoverUp",4592)function createNewEliteData(a,b)local c=
DiscoverEliteItem:new()if g.databaseManager.discoverEliteReader:checkHasId(b)then local d=g.databaseManager.
discoverEliteReader:getRowById(b)local e,f if a:getIsPassById(d["pre_id"])then e=true end c:initData(d,false,false,f,e)
return c else return nil end end end)_R("game/gamedata/DotaData",function(...)module(...,_SC"BindableData",_PS)
DotaBoxItem=_RM"dota.components.DotaBoxItem"DotaStronghItem=_RM"dota.components.DotaStronghItem"DotaConst=_RM
"dota.DotaConst.DotaConst"DotaEliteItem=_RM"dota.dotaElite.DotaEliteItem"DotaPurgatoryItem=_RM
"dota.purgatory.DotaPurgatoryItem"NEXT_DOTA_ELITE_NUM=4 normal_layer=nil is_open=nil normal_reset=nil normal_max_layer=
nil normal_max_attack_layer=nil normalData=nil chapter=nil lose_times=nil elite_max_layer=nil elite_buy_attack_num=nil
normal_buy_attack_num=nil elite_attack_num=nil eliteData=nil purgatory_max_layer=nil purgatory_cur_layer=nil
purgatory_attack_num=nil purgatory_buy_attack_num=nil purgatoryData=nil _isTM=false _B(_M,"_db",2140,"_mainData",2141,
"_netConst",2142,"_noteConst",2143,"ctor",950)function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_14}end
function methodName(a)return a:_netConst().CS_DOTA_INFO end function toString(a)return"DotaData"end function parseData(a
,b)if type(b)~="table"then return end a.normal_layer=tonumber(b["normal_layer"])or 0 a.normal_max_layer=tonumber(b[
"normal_max_layer"])or 0 a.is_open=tonumber(b["is_open"])or 0 a.lose_times=tonumber(b["defeat_num"])or 0 a.normal_reset=
tonumber(b["normal_reset_num"])or 0 a.normal_buy_attack_num=tonumber(b["normal_buy_attack_num"])or 0 a.
normal_buy_attack_num_used=tonumber(b["normal_buy_attack_num_used"])or 0 a.normal_max_attack_layer=tonumber(b[
"normal_max_attack_layer"])or 0 a.elite_attack_num=tonumber(b["elite_attack_num"])or 0 a.elite_max_layer=tonumber(b[
"elite_max_layer"])or 0 a.elite_buy_attack_num=tonumber(b["elite_buy_attack_num"])or 0 a.elite_cur_layer=tonumber(b[
"elite_cur_layer"])or 0 a:_setChapter(a.normal_layer)a:_initNormalTowerData(a.normal_layer)a:checkNextChapter()a:
_initEliteTowerData()a:push2FixedTimeRefreshData()a.purgatory_max_layer=b["purgatory_max_layer"]or 0 a.
purgatory_buy_attack_num=b["purgatory_buy_time"]or 0 a.purgatory_attack_num=b["purgatory_attack_time"]or 0 a.
purgatory_cur_layer=b["purgatory_last_layer"]or 1 a:_initPurgatoryData()end function fixedTimeRefreshData(a)a.is_open=0
a.lose_times=0 a.normal_reset=0 a.elite_attack_num=0 a.elite_buy_attack_num=0 a.normal_buy_attack_num=0 a.
purgatory_attack_num=0 a.purgatory_buy_attack_num=0 end function resetNormalDota(a)a.normal_reset=a.normal_reset+1 a.
lose_times=0 a.normal_layer=0 a.is_open=0 a:_setChapter(a.normal_layer)a:_initNormalTowerData(a.normal_layer)end
function _setChapter(a,b)if a:_db().dotaMonsterReader:checkNextChapter(b+1)then local c=a:_db().dotaMonsterReader:
getRowById(b+1)a.chapter=c.chapter end end function _initNormalTowerData(a,b)local c=a:_db().dotaMonsterReader:
getChapterById(b)if c==0 then print("后面没有数据了")return end a.normalData={}for d,e in ipairs(c)do local f=a:_db().
dotaMonsterReader:getRowById(e)local g=a.DotaStronghItem:new()if e<=a.normal_layer then g:setData(a.DotaConst.
NORMAL_PASS,f)elseif e==a.normal_layer+1 then g:setData(a.DotaConst.NORMAL_CURRENT,f)else g:setData(a.DotaConst.
NORMAL_UNOPEN,f)end table.insert(a.normalData,g)if f.is_box==1 then local h=a.DotaBoxItem:new()local i,j if g.status==a.
DotaConst.NORMAL_PASS then j=true else j=false end if j then i=a.is_open if i==a.DotaConst.BOX_OPEN then a.is_open=0
local k=a:_db().dotaMonsterReader:checkNextChapter(b+1)if k then a:_initNormalTowerData(b+1)sendNotification(a:
_noteConst().DOTA_CHANGE_CHAPTER)return else j=false end end else a.is_open=0 i=a.DotaConst.BOX_UNOPEN end h:setData(f,i
,j)table.insert(a.normalData,h)end end end function checkNextChapter(a,b)local c=a.normal_layer+1 local d=a:_db().
dotaMonsterReader:checkNextChapter(c)if(not a:getCurrentData())and d then print("checkNextChapter is true")a:
_setChapter(c)a:_initNormalTowerData(c)if not b then sendNotification(a:_noteConst().DOTA_CHANGE_CHAPTER)end return true
end return false end function getNextLayer(a,b)return a:_db().dotaMonsterReader:checkNextChapter(b)end function
getCurrentData(a)for b,c in ipairs(type(a.normalData)=="table"and a.normalData or{})do if c:getType()==a.DotaConst.
CELLTYPE_BOX then if c.isCurrent then return c end elseif c:getType()==a.DotaConst.CELLTYPE_STRONGH then if c.status==a.
DotaConst.NORMAL_CURRENT then return c end end end end function dotaUp(a,b)local c=a.chapter a.normal_layer=a.
normal_layer+1 if a.normal_max_layer<a.normal_layer then a.normal_max_layer=a.normal_layer end a:_setChapter(a.
normal_layer)a:_initNormalTowerData(a.normal_layer)print("chapter is ",c,a.chapter,a.normal_layer,"self.is_open ---- ",a
.is_open)if c<a.chapter and a:checkBox()then print(" self:checkBox() ===== ",a:checkBox())a:_initNormalTowerData(a.
normal_layer+1)if not b then sendNotification(a:_noteConst().DOTA_CHANGE_CHAPTER)end else if not b then
sendNotification(a:_noteConst().DOTA_SWEEP_UPDATE)end end end function checkElite(a)for b,c in ipairs(a.eliteData)do if
not(c==-1)then if not c.isActivate then if a.normal_max_layer>=c.dbItem.pre_id then c.isActivate=true if c.isCurrent
then c.isOpen=true end if a:_mainData().openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_28)then g.alertSuspend:
showAlert(string.format(lang("dota_tip_5"),c.name))end sendNotification(a:_noteConst().DOTA_ELITE_RED_POINT)end end end
end end function checkEliteHasActivate(a)for b,c in ipairs(type(a.eliteData)=="table"and a.eliteData or{})do if not(c==-
1)then if c.isActivate==true then return true end end end return false end function delLives(a)local b=a:getCurrentData(
)if b and b:getType()==a.DotaConst.CELLTYPE_STRONGH then if b.data.id==1 then return end end local c=g.databaseManager.
dotaConfigReader:getDefeatTimes()if a.lose_times<c then a.lose_times=a.lose_times+1 else a.normal_buy_attack_num_used=a.
normal_buy_attack_num_used+1 end end function addLives(a)local b=a:getCurrentData()if b and b:getType()==a.DotaConst.
CELLTYPE_STRONGH then if b.data.id==1 then return end end if a.lose_times>0 then a.lose_times=a.lose_times-1 else a.
normal_buy_attack_num_used=a.normal_buy_attack_num_used-1 end end function checkBox(a)local b=a:getCurrentData()if not b
then return true end if b:getType()==a.DotaConst.CELLTYPE_BOX then print("current.status is ",b.status)return b.status==
a.DotaConst.BOX_OPEN else return true end end function openBox(a,b)if a:checkBox()then a.is_open=0 if a:
checkNextChapter(b)==false then sendNotification(a:_noteConst().DOTA_SWEEP_UPDATE)end end end function
_initEliteTowerData(a)a.eliteData={}a.elite_max_layer=tonumber(a.elite_max_layer)or 0 a.normal_max_layer=tonumber(a.
normal_max_layer)or 0 local b=a:_db().dotaEliteReader:getDotaEliteDataByMaxNum(a.elite_max_layer+NEXT_DOTA_ELITE_NUM)for
c,d in ipairs(b or{})do local e=a.DotaEliteItem:new()local f=false local g=false local h=false local i=false if d==-1
then a.eliteData[c]=-1 else if(tonumber(d["pre_id"])or 0)<=a.normal_max_layer then i=true if a.elite_max_layer>=d.id
then g=true end end if a.elite_max_layer+1==d.id then h=true if i then f=true end end e:initData(d,g,h,f,i)a.eliteData[d
.id]=e end end for j,k in ipairs(a.eliteData)do if not(k==-1)then if k.isActivate then local l=k.dbItem["pre_elite_id"]
if l then if a.eliteData[l].isPass==true then k.isOpen=true end else k.isOpen=true end end end end end _B(_M,
"addEliteAttackNum",716)function getEliteLayer(a,b)return a.elite_cur_layer end _B(_M,"setEliteLayer",577,"eliteDotaUp",
4592,"addEliteAttackBuyTimes",1039)function getEliteAttackTimes(a)local b=g.databaseManager.dotaConfigReader:
getFreeEliteTimes()+a.elite_buy_attack_num-a.elite_attack_num return b end function checkEliteAttackTimes(a)if g.
mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_28)then if a.elite_buy_attack_num==nil or a.
elite_attack_num==nil then return false end if a:checkEliteHasActivate()==false then return false end if a:
getEliteAttackTimes()>0 then return true else return false end else return false end end function getCanBuyTimes(a)
return g.databaseManager.vipReader:getDotaBuyLimit(g.mainData.userdata.vip)-a.elite_buy_attack_num end function
getNormalCanBuyTimes(a)return g.databaseManager.vipReader:getDotaNormalBuyLimit(g.mainData.userdata.vip)-a.
normal_buy_attack_num end function addNormalAttackBuyTimes(a,b)a.normal_buy_attack_num=a.normal_buy_attack_num+b end
function createNewEliteData(a,b)local c=a.DotaEliteItem:new()if a:_db().dotaEliteReader:checkHasId(b)then local d=a:_db(
).dotaEliteReader:getRowById(b)local e,f if d["pre_id"]<=a.normal_max_layer then e=true end c:initData(d,false,false,f,e
)return c else return nil end end function normalTowerIsNew(a)return a.normal_max_layer<1 end function isOpen(a)return a
:_mainData().userdata.level>=a:_db().dotaConfigReader:getPurgatoryOpenLv()end function checkPurgatoryAttackTimes(a)if
not a:isOpen()then return false end if a.purgatory_buy_attack_num==nil or a.purgatory_attack_num==nil then return false
end if a:checkPurgatoryHasActivate()==false then return false end if a:getPurgatoryAttackTimes()>0 then return true else
return false end end function checkPurgatoryHasActivate(a)for b,c in ipairs(a.purgatoryData)do if not(c==-1)then if c.
isActivate==true and a:isLevelReachById(c.dbItem.id)then return true end end end return false end function
checkPurgatory(a)for b,c in ipairs(a.purgatoryData)do if not(c==-1)then if not c.isActivate then if a.normal_max_layer>=
c.dbItem.pre_id then c.isActivate=true if c.isCurrent then c.isOpen=true end sendNotification(a:_noteConst().
NOTE_DOTA_PURGATORY_RED_POINT)end end end end end function setPurgatoryLayer(a,b)a.purgatory_cur_layer=b end function
addPurgatoryAttackNum(a)a.purgatory_attack_num=a.purgatory_attack_num+1 end function addPurgatoryAttackBuyTimes(a,b)a.
purgatory_buy_attack_num=a.purgatory_buy_attack_num+b end function getPurgatoryAttackTimes(a)return g.databaseManager.
dotaConfigReader:getFreePurgatoryTimes()+a.purgatory_buy_attack_num-a.purgatory_attack_num end function
getPurgatoryCanBuyTimes(a)return g.databaseManager.vipReader:getPurgatoryBuyLimit(g.mainData.userdata.vip)-a.
purgatory_buy_attack_num end function _initPurgatoryData(a)a.purgatoryData={}local b=a:_db().dotaPurgatoryReader:
getDotaPurgatoryDataByMaxNum(a.purgatory_max_layer+NEXT_DOTA_ELITE_NUM)for c,d in ipairs(b)do local e=a.
DotaPurgatoryItem:new()local f=false local g=false local h=false local i=false if d==-1 then a.purgatoryData[c]=-1 else
if d["pre_id"]<=a.normal_max_layer then i=true if a.purgatory_max_layer>=d.id then g=true end end if a.
purgatory_max_layer+1==d.id then h=true if i then f=true end end e:initData(d,g,h,f,i)a.purgatoryData[d.id]=e end end
for j,k in ipairs(a.purgatoryData)do if not(k==-1)then if k.isActivate then local l=k.dbItem["pre_purgatory_id"]if l
then if a.purgatoryData[l].isPass==true then k.isOpen=true end else k.isOpen=true end end end end end function
dotaPurgatoryUp(a)a.purgatory_max_layer=a.purgatory_max_layer+1 local b=a:createNewPurgatoryData(#a.purgatoryData+1)if b
then a.purgatoryData[#a.purgatoryData+1]=b end end function createNewPurgatoryData(a,b)local c=a.DotaPurgatoryItem:new()
if a:_db().dotaPurgatoryReader:checkHasId(b)then local d=a:_db().dotaPurgatoryReader:getRowById(b)local e,f if d[
"pre_id"]<=a.normal_max_layer then e=true end c:initData(d,false,false,f,e)return c else return nil end end function
isLevelReachById(a,b)local c=a:_db().dotaPurgatoryReader:getRowById(b).open_level if a:_mainData().userdata.level>=c
then return true end return false end end)_R("game/gamedata/DrinkData",function(...)module(...,_SC"BindableData",_PS)
function toString(a)return"drinkData"end function methodName(a)return g.netConst.CS_DRINK_GETDRINKINFO end function
parseData(a,b)a._configData=a._configData or g.databaseManager.drinkReader:getRowById(1)if type(b)~="table"then b={}end
a._mainData=b a._mainData.drinkLimit=99 end function getDrinkLimit(a)return a._configData.free_drink+g.databaseManager.
postReader:getFreeDrinkByPost(g.mainData.userdata.post)end function getDrinkCost(a)local b=a._mainData.drinkCount-a:
getDrinkLimit()if b<=0 then return 0 else return getCostByTimes(a._configData.buy_drink_cost,b)end end end)_R(
"game/gamedata/EliteCopyData",function(...)module(...,_SC"BindableData",_PS)CopyConst=_RM"copy.CopyConsts"function
methodName(a)return g.netConst.CS_COPY_LIST end function parseData(a,b)if b==nil then return end g.mainData.copyData:
parseCopyInfo(b,CopyConst.COPY_TYPE_2)end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_21}end function
methodArgs(a)return{CopyConst.COPY_TYPE_2}end end)_R("game/gamedata/EnvelopeData",function(...)module(...,_SC
"BindableData",_PS)function toString(a)return"envelopeData"end function ctor(a)super.ctor(a)a._bReachLimit=false a.
myReady=false end function myGetReady(a)if a.myReady then return end a:push2FixedTimeRefreshData()a.myReady=true end
function fixedTimeRefreshData(a)a._bReachLimit=false end end)_R("game/gamedata/EquipmentStoreData",function(...)module(
...,_SC"BindableData",_PS)RpNode=_RS"redPoint.RpNode"EquipmentStoreProxy=_RM"equipmentStore.EquipmentStoreProxy"
EquipmentStoreMateriaItem=_RM"equipmentStore.struct.EquipmentStoreMateriaItem"function ctor(a,...)super.ctor(a,...)a._curLevel=0 a.old_level=0 a.curDbId=0 a.old_id=0 a._exp=0 a.todayExp=0 a.cur_stage=0 a.attr={}a.gift_attrMap={}a:setCalculateFlag()regNotification(g.noteConst.BAG_DATA_CHANGE,a.regBagDataChange,a)end
function toString(a)return"EquipmentStoreData"end _B(_M,"getOpenSwitchEnums",37)function isFunctionOpen(a)local b=g.
databaseManager and(g.databaseManager.equipmentStoreReaser or g.databaseManager.equipmentStoreReader)or nil if not b
then return false end return(tonumber(g.mainData.userdata and g.mainData.userdata.level)or 0)>=100 end function
isFunctionOpenTime(a,b)local c=g.mainData.userdata.currentConfig["OpenTime"]local d=g.timeManager:getServerTime()local e
=g.timeUtil:getSecondByString2(c)if d<e then if not b then g.alertSuspend:showAlert(lang("translate_4043"))end return
false end return true end function methodName(a)return g.netConst.CS_EQUIPMENTSTORE_GETINFO end _B(_M,"methodArgs",2)
function parseData(a,b)if type(b)~="table"then return end a._reader=g.databaseManager and(g.databaseManager.
equipmentStoreReaser or g.databaseManager.equipmentStoreReader)or nil if not a._reader then return end a.cur_config=a.
cur_config or g.databaseManager.currentConfigReader:getConfig()if not a.proxy then a.proxy=EquipmentStoreProxy:ins()end
a._exp=b.exp or 0 a.cur_stage=b.rank or 0 a.todayExp=b.todayExp or 0 a:fixData()end function regBagDataChange(a)g.
mainData.equipmentStoreData:refreshStage()end function getReader(a)return a._reader or g.databaseManager.
equipmentStoreReaser end function getAllDbData(a)if a._tDBData then return a._tDBData end a._tDBData={}local b=a:
getReader()if not b then return a._tDBData end local c=b:getAllIds()for d,e in ipairs(c)do a._tDBData[#a._tDBData+1]=b:
getRowById(e)end return a._tDBData end function getDbDataById(a,b)return g.databaseManager.equipmentStoreReaser:
getRowById(b)end function fixData(a,b)b=b or 0 a._exp=a._exp+b a.todayExp=a.todayExp+b a.curDbId=0 a.nextDbId=1 local c=
0 local d=a:getAllDbData()local e=a:getCurIdExp()local f=tonumber(a.cur_config and a.cur_config.arms_level_limit)or 0 if
f>0 and a._exp>=e and not a:isMaxStage()then a.curDbId=(a.cur_stage+1)*f else for g,h in ipairs(type(d)=="table"and d or
{})do if f>0 and g>(a.cur_stage+1)*f then break end c=c+(tonumber(h and h.level_exp)or 0)if a._exp>=c then a.curDbId=h.
id else break end end end a.nextDbId=a.curDbId+1 a._curLevel=(a.curDbId-1)%a.cur_config.arms_level_limit if not a.
rpNode_root then a:creatRpNode()end a:refreshStage()a:setCalculateFlag()end function isMaxStage(a)local b=a:getReader()
if not b or not a.cur_config then return true end local c=b:getAllIds()local d=math.floor((#c-1)/a.cur_config.
arms_level_limit)return a.cur_stage>=d end function addExp(a,b)a.old_level=a._curLevel a.old_id=a.curDbId a:fixData(b)
end function isUpLevel(a)return((tonumber(a._curLevel)or 0)>(tonumber(a.old_level)or 0))end function upLevelChangeIds(a,b,c)return{a.old_id,a.curDbId}
end function getCurIdExp(a)local b=a:getAllDbData()local c=0 local d=tonumber(a.cur_config and a.cur_config.
arms_level_limit)or 0 for e,f in ipairs(type(b)=="table"and b or{})do if d>0 and e>((tonumber(a.cur_stage)or 0)+1)*d
then break end c=c+(tonumber(f and f.level_exp)or 0)end return c end function getNextAdvancedExp(a)local b=a:
getCurIdExp()local c=b-a._exp return c end function getAllExp(a)local b=0 local c=a:getAllDbData()for d,e in ipairs(c)do
b=b+e.level_exp end return b end function getCurLevelTotalExp(a)local b=0 local c=a:getAllDbData()for d,e in ipairs(c)do
if e.id>a.curDbId then break end b=b+e.level_exp end return b,a._exp-b end function getNextLevelNeedExp(a)return a:
getDbDataById(a.nextDbId).level_exp end function getCurStage(a)return a.cur_stage end function getCurLevel(a)return a.
_curLevel end function isCurMax(a)local b=g.databaseManager.equipmentStoreReaser:getAllIds()return a.curDbId>=#b end
function isNextMax(a)local b=g.databaseManager.equipmentStoreReaser:getAllIds()return a.nextDbId>=#b end function
isNextAdavance(a)local b=a:getCurIdExp()return((a._exp>=b and not a:isCurMax())and{true}or{false})[1]end function
isTodayMaxExp(a,b)b=b or 0 return a.todayExp+b>=a.cur_config.arms_exp_limit end function getTodayDisMaxExp(a)return a.
cur_config.arms_exp_limit-a.todayExp end function getTotalNumByAttrId(a)local b=a:getAllDbData()a.attr={}if a.curDbId
then for c,d in ipairs(b)do if d.id<=a.curDbId then local e=d.level_all_atts if d.level_all_atts~=0 then for f,h in
ipairs(e)do if h~=0 then local i={}i[h[1]]=h[2]g.attrUtil:combineAttrs(a.attr,i)end end end end end end end function
calcuGiftAttr(a)local b=a:getAllDbData()a.gift_attrMap={}if a.curDbId then for c,d in ipairs(b)do if d.id<=a.curDbId
then if d.advanced_gift then local e=g.databaseManager.herogiftReader:getRowById(d.advanced_gift)for f,h in ipairs(e[
"attri_ids"])do local i={}i[h[1]]=h[2]g.attrUtil:combineAttrs(a.gift_attrMap,i)end end end end end end function getAttr(
a,b)if a.calculateFlag and a:isFunctionOpen()then a:getTotalNumByAttrId()a:calcuGiftAttr()a.calculateFlag=false end
local c=a.attr[b]or 0 local d=a.gift_attrMap[b]or 0 return c+d end _B(_M,"setCalculateFlag",114)function
onRpNodeRootChange(a,b)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.
MAIN_MENU_EQUIPMENTSTORE,isShow=b})end function creatRpNode(a)a.rpNode_root=RpNode:new()a.rpNode_root:
setRootChangeCallback(function(b)a:onRpNodeRootChange(b)end)a.rpNode_root:setLeafCheckCallback(function()return a:
isShowRed()end)a:getState()end _B(_M,"getState",1782,"refreshStage",2130)function getBagItems(a)local b={}if not a:
isCurMax()then if a:isNextAdavance()then b=a:getDbDataById(a.nextDbId).advanced_cost else local c=g.databaseManager.
currentConfigReader:getConfig()b=c.level_cost end end local d={}for e,f in ipairs(b)do local h=0 if f[1]==g.
priceTypeConst.ITEM then h=g.mainData.bagData:getNumByTempId(f[2])else local i,j=g.spendManager:checkIsEnoughByInfo(f[1]
,0,false)h=j end local k=EquipmentStoreMateriaItem:new()k:initData(f[2],h,f[3],f[1])table.insert(d,k)end return d end
function setFirstFlag(a)local b=CCUserDefault:sharedUserDefault():getBoolForKey("EquipmentStoreData_isNotFirstEnter")if
not b then CCUserDefault:sharedUserDefault():setBoolForKey("EquipmentStoreData_isNotFirstEnter",true)end end _B(_M,
"checkBagItems",6368)function isShowRed(a)local b=CCUserDefault:sharedUserDefault():getBoolForKey(
"EquipmentStoreData_isNotFirstEnter")if not b then return true end local c=false if not a:isTodayMaxExp()and a:
checkBagItems()and a:isFunctionOpenTime(true)then c=true end return c end end)_R("game/gamedata/FashionBrightBookData",
function(...)module(...,_SC"BindableData",_PS)SlotDTO=_RM"fashionBrightBook.dto.SlotDTO"LineDTO=_RM
"fashionBrightBook.dto.LineDTO"BagItemDTO=_RM"fashionBrightBook.dto.BagItemDTO"function toString(a)return
"FashionBrightBookData"end function ctor(a)super.ctor(a)a.attr_list={}a.book_list={}a.attrMap={}a.slotData={}a.
slotChange=false end function methodName(a)return"dressBrightBook.getInfo"end function parseData(a,b)if type(b)~="table"
then return end a.data=b a.attr_list=type(b["attr_list"])=="table"and b["attr_list"]or{}b["book_list"]=type(b[
"book_list"])=="table"and b["book_list"]or{}a.book_list=b["book_list"]a.attrRecord={}local c=g.databaseManager.
fashionBrightBookAttrReader:getAllIds()for d,e in ipairs(c)do local f=g.databaseManager.fashionBrightBookAttrReader:
getRowById(e)a.attrRecord[f["id"]]=f end for h,i in pairs(a.book_list)do a:initSlotData(tonumber(h),i)a:
initLineDataById(tonumber(h))end a:resetActivateLineNum()a:resetAllAttrMap()a.default_fashion_id=g.mainData.userdata.
default_fashion_id or g.mainData.userdata.dress_id g.mainData.userdata:bindSetter("default_fashion_id",a.
_dressIdUpdateResetData,a)end function _dressIdUpdateResetData(a)if not a.slotData then return end for b,c in pairs(a.
slotData)do for d,e in pairs(c)do local f=a.slotData[tonumber(b)][tonumber(d)]if f.slot_id==a.default_fashion_id and a.
default_fashion_id~=g.mainData.userdata.default_fashion_id then f:setData(0)a:resetActivateLineNumByBookId(f.book_id)end
end end a.default_fashion_id=g.mainData.userdata.default_fashion_id a:resetAllAttrMap()g.mainData.userdata:updateFc()end
function resetActivateLineNum(a)a.lineActivateNumTab={}for b,c in ipairs(type(a.lineTab)=="table"and a.lineTab or{})do a
:resetActivateLineNumByBookId(b)end end function resetActivateLineNumByBookId(a,b)a.lineActivateNumTab[b]=0 for c,d in
pairs(a.lineTab[b])do d:checkActivate()if d:isActivate()then a.lineActivateNumTab[b]=a.lineActivateNumTab[b]+1 end end
end function getLineActivateNumByBookId(a,b)return a.lineActivateNumTab[b]end function initSlotData(a,b,c)if not a.
slotData then a.slotData={}end a.slotData[b]={}local d=g.databaseManager.fashionBrightBookMapReader:
getIdsByConditionStr(string.format('book_id == "%d"',b))for e,f in pairs(c)do local h=g.databaseManager.
fashionBrightBookMapReader:getRowById(e)if h.type==1 then local i=SlotDTO:new()i:setRecord(h)local j=h["id"]i:setData(f
or 0)a.slotData[b][j]=i end end end function getFashionBrightBookRP(a)if not g.mainData.openSwitchData:isAlreadyOpen(g.
openSwitchConst.NODE_186)then return false end local b=g.mainData.configData:getConfig("fashionBrightBookRp"..g.pid)if
not b then return true end for c,d in pairs(a.slotData)do for e,f in pairs(d)do if f.slot_id==0 then if a:
checkAllFashionQuality(f.quality)then return true end end end end return false end function checkAllFashionQuality(a,b)a
.dress_info=g.mainData.userdata.dress_info for c,d in pairs(a.dress_info)do if not(g.mainData.userdata.
default_fashion_ids[c]and g.mainData.userdata.dress_id~=c)then local e=g.databaseManager.fashionReader:getRowById(c)
local f=BagItemDTO:new()f:setRecord(e)if not f:isEquipped()and e.quality==b then if g.mainData.userdata.attr_dress_id~=e
.id then return true end end end end return false end function getSlotIsActivateById(a,b)for c,d in pairs(a.slotData)do
for e,f in pairs(d)do if f.slot_id==b then return true end end end return false end function initLineDataById(a,b)if not
a.lineTab then a.lineTab={}end a.lineTab[b]={}local c=g.databaseManager.fashionBrightBookMapReader:getIdsByConditionStr(
string.format('book_id == "%d"',b))for d,e in ipairs(c)do local f=g.databaseManager.fashionBrightBookMapReader:
getRowById(e)if f.type==2 then local h=LineDTO:new(d)h:setRecord(f)h:checkActivate()table.insert(a.lineTab[b],h)end end
end function getLineTabByID(a,b)return a.lineTab[b]end function getAttrListByBookId(a,b)return a.attrMap[b]end function
getAttr(a,b)local c=0 for d,e in pairs(a.attrMap)do for f,g in pairs(e)do if b==f then c=c+g end end end return c end
function resetAllAttrMap(a)a.attrMap={}a.attackBuffNum=0 a.angerBuffNum=0 a.giftActivateNum=0 local b=a:getTabList()for
c,d in ipairs(b)do a:resetAttrMapById(tonumber(c))end end function resetAttrMapById(a,b)a.attrMap=a.attrMap or{}a.
attrMap[b]={}a:resetAttrMapByData(a.slotData and a.slotData[b]or nil,b)a:resetAttrMapByData(a.lineTab and a.lineTab[b]or
nil,b)a:resetActivateGiftAttr(b)a:resetFightRatioValue(b)end function resetAttrMapByData(a,b,c)for d,e in pairs(type(b)
=="table"and b or{})do if e.checkActivate then e:checkActivate()end if e:isActivate()then for f,h in ipairs(e["attr"])do
local i=g.databaseManager.fashionBrightBookAttrReader:getRowById(h)a:addAttrNum(i["attr"],c)end end end end function
addAttrNum(a,b,c)for d,e in ipairs(b)do if not a.attrMap[c][e[1]]then a.attrMap[c][e[1]]=0 end a.attrMap[c][e[1]]=a.
attrMap[c][e[1]]+e[2]end end function resetActivateGiftAttr(a,b)local c={}local d=a:getTabList()local e=a:
getLineActivateNumByBookId(b)local f=d[b]["dresshero_gift"][g.mainData.userdata.sex]if f and e>=f[1]and a.
giftActivateNum>=d[b]["gift2_num"]then a.giftActivateNum=a.giftActivateNum+1 end for h,i in ipairs(d[b]["gift_id"])do if
i[1]<=e and a.giftActivateNum>=d[b]["gift2_num"]then local j=g.databaseManager.herogiftReader:getRowById(i[2])a.
giftActivateNum=a.giftActivateNum+1 if(j["gift_type"]and j["attri_ids"])then a:addAttrNum(j["attri_ids"],b)end end end
end function resetFightRatioValue(a,b)local c=a:getTabList()local d=a:getLineActivateNumByBookId(b)local e=c[b][
"dresshero_gift"][g.mainData.userdata.sex]if e and d>=e[1]and a.giftActivateNum>=c[b]["gift2_num"]then local f=g.
databaseManager.fashionBrightBookGiftReader:getRowById(e[2])for h,i in ipairs(f["attack_init"])do a.attackBuffNum=a.
attackBuffNum+i[2]end for j,k in ipairs(f["anger_init"])do a.angerBuffNum=a.angerBuffNum+k[2]end end end function
getBrightBookAttackBuff(a)if a.attackBuffNum==0 then return 0 end return a.attackBuffNum/100 end function
getBrightBookAngerBuff(a)if a.angerBuffNum==0 then return 0 end return a.angerBuffNum/100 end _B(_M,"getTabList",6000)
function getAttrRecordById(a,b)return a.attrRecord[b]end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_186
}end end)_R("game/gamedata/FashionData",function()return function(...)module(...,seeall("core.BindableData"),package.
seeall)FormationTipUtil=require("game.modules.heroFormation.FormationTipUtil")fashionBook_records=nil attrMap=nil calculateFlag=nil function ctor(self,...)super.ctor(self,...)self.attrMap={}end function init(self)self.attrMap=self.attrMap or{}if(self.fashionBook_records==nil)then local t={}local reader=g.databaseManager and
g.databaseManager.fashionBookReader local ids=(reader and reader:getAllIds())or{}for _,id in ipairs(ids)do local record=
reader:getRowById(id)if type(record)=="table"then table.insert(t,record)end end self.fashionBook_records=t end self:
setCalculateFlag()self:upDateGiftAttr()end function _calculateAttr(self)if(self.calculateFlag==true)then self.attrMap={}
for _,record in ipairs(type(self.fashionBook_records)=="table"and self.fashionBook_records or{})do local suit_have_num=0
local fids=type(record["fashion_id"])=="table"and record["fashion_id"]or{}local dressInfo=(g.mainData and g.mainData.
userdata and g.mainData.userdata.dress_info)or{}for index,id in ipairs(fids)do local is_have=dressInfo[id]if(is_have)
then suit_have_num=suit_have_num+1 self:_addAttrs(record["attr"..index],self.attrMap)end end if(#fids>0 and
suit_have_num==#fids)then self:_addAttrs(record["suit_attr"],self.attrMap)end end self.calculateFlag=false end end
function setCalculateFlag(self)self.calculateFlag=true end function _addAttrs(self,list,map)if type(list)~="table"or
type(map)~="table"then return end for index,attr in ipairs(list)do local key,value=attr[1],attr[2]self:_addAttr(key,
value,map)end end function _addAttr(self,key,value,map)if key==nil or value==nil or type(map)~="table"then return end
local value_old=map[key]or 0 map[key]=value_old+value end function getAttr(self,key)self:_calculateAttr()return(self.
attrMap and self.attrMap[key])or 0 end function showAddAttr(self,id)if not id then return end local fashionReader=g.
databaseManager and g.databaseManager.fashionReader local bookReader=g.databaseManager and g.databaseManager.
fashionBookReader local fashionRow=fashionReader and fashionReader:getRowById(id)or nil if type(fashionRow)~="table"then
return end if fashionRow.is_infinite==0 then return end local fashion_book_id=fashionRow["fashion_book_id"]local record=
(bookReader and fashion_book_id)and bookReader:getRowById(fashion_book_id)or nil if type(record)~="table"then return end
local suit_have_num=0 local fids=type(record["fashion_id"])=="table"and record["fashion_id"]or{}local dressInfo=(g.
mainData and g.mainData.userdata and g.mainData.userdata.dress_info)or{}local map={}for index,_id in ipairs(fids)do
local is_have=dressInfo[_id]if(is_have)then suit_have_num=suit_have_num+1 end if(id==_id)then self:_addAttrs(record[
"attr"..index],map)end end if(#fids>0 and suit_have_num==#fids)then self:_addAttrs(record["suit_attr"],map)end local
list={}for k,v in pairs(map)do table.insert(list,{k,v})end self.giftMap=type(self.giftMap)=="table"and self.giftMap or{}
local giftNum=#self.giftMap self:upDateGiftAttr()local bookList2 local bookName2 if#self.giftMap>giftNum then local
giftId=self.giftMap[#self.giftMap]local giftReader=g.databaseManager and g.databaseManager.herogiftReader local
pointReader=g.databaseManager and g.databaseManager.fashionBookPointReader local gift=giftReader and giftReader:
getRowById(giftId)or nil local pointRecord=pointReader and pointReader:getRowById(#self.giftMap)or nil if type(
pointRecord)=="table"and pointRecord.point_need then bookName2=string.format(lang("translate_2462"),pointRecord.
point_need)end if type(gift)=="table"then bookList2=gift.attri_ids end end local tab={fashionBook=list,fashionBookName=
record["name"],bookList2=bookList2,bookName2=bookName2}g.tipsManager:showAttributeChangeTips(tab)FormationTipUtil:
showFcTip()end function getHavePoint(self)local reader=g.databaseManager and g.databaseManager.fashionBookReader local
ids=(reader and reader:getAllIds())or{}local havePoint=0 for i,id in pairs(ids)do local record=reader:getRowById(
tonumber(id))if type(record)=="table"and record.id and self:checkIsActiveByBookId(record.id)then havePoint=havePoint+(
tonumber(record.point)or 0)end end return havePoint end function checkIsActiveByBookId(self,bookId)local tb=(g.mainData
and g.mainData.userdata and g.mainData.userdata.dress_info)or{}local reader=g.databaseManager and g.databaseManager.
fashionBookReader local record=(reader and bookId)and reader:getRowById(tonumber(bookId))or nil if type(record)~="table"
or type(record.fashion_id)~="table"then return false end for k,fashionId in pairs(record.fashion_id)do if tb[fashionId]
then return true end end return false end function upDateGiftAttr(self)self.giftMap={}local point=self:getHavePoint()
local pointReader=g.databaseManager and g.databaseManager.fashionBookPointReader local ids=(pointReader and pointReader:
getAllIds())or{}for _,id in ipairs(ids)do local record=pointReader:getRowById(id)if type(record)=="table"and record.
point_need and point>=record.point_need and record.hero_gift_id then table.insert(self.giftMap,record.hero_gift_id)end
end self.attrList_giftAddAll={}local giftReader=g.databaseManager and g.databaseManager.herogiftReader if not giftReader
then return end for _,giftId in ipairs(self.giftMap)do local gift=giftReader:getRowById(giftId)if(type(gift)=="table"and
gift["gift_type"]and type(gift["attri_ids"])=="table")then local attrs={}for _,v in ipairs(gift["attri_ids"])do attrs[v[
1]]=v[2]end local t={["type"]=gift["gift_type"],["attrs"]=attrs}table.insert(self.attrList_giftAddAll,t)end end end end
end,true)_R("game/gamedata/FiendData",function(...)module(...,_SC"BindableData",_PS)fiendMaxDamage=1 function toString(a
)return"FiendData"end function ctor(a)super.ctor(a)a.timeId=-1 a.timeOverId=-1 a.timer=-1 a.openBoxOverTimeId=-1 local b
=function(b)a:onBossOpen(b)end g.network:regPushCallback(g.netConst.SC_FIEND_OPEN_FIEND,b)local c=function(b)a:
onBossOver(b)end g.network:regPushCallback(g.netConst.SC_FIEND_FIEND_OVER,c)regNotification(g.shopConst.
NOTE_SHOP_RED_POINT,a._updateShopRp,a)end _B(_M,"methodName",13)function parseData(a,b)if type(b)~="table"or b[
"is_open_box"]==nil then return end a.isOpenBox=b["is_open_box"]a.kill_uid=b["kill_uid"]a.magic=b["magic"]a.fiend=b[
"fiend"]a.atker=b["atker"]a.fiendMaxDamage=a.atker["his_max_damage"]a.dbConfigData=g.databaseManager.fiendConfigReader:
getRowById(1)if a.atker and a.atker["cd_time"]then a:startTime(a.atker["cd_time"]+a.dbConfigData["challenge_cd"]-g.
timeManager:getServerTime())end a:push2FixedTimeRefreshData()end _B(_M,"fixedTimeRefreshData",2)function onBossOpen(a,b)
sendNotification(g.netConst.SC_FIEND_OPEN_FIEND,b)a.fiend=b sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=
g.menuConst.CAMPAIGN_BOSS})end function getLessTime(a)local b=a.fiend local c=a.dbConfigData local d=b["gen_time"]+c[
"last_time"]-g.timeManager:getServerTime()return d end function onBossOver(a,b)if not a.dbConfigData then return end a.
sendFiend=b["fiend_id"]g.timerManager:removeTimer(a.timer)a.timer=g.timerManager:addTimer(1+math.random(60),nil,a.
sendReward,1,nil,a)a.fiend=nil a.magic={}a.magic["cur_magic"]=0 a.magic["max_magic"]=b["max_magic"]a.magic["level"]=b[
"level"]a.magic["reset_time"]=g.timeManager:getServerTime()a.isOpenBox=b["kill_uid"]~=0 sendNotification(g.netConst.
SC_FIEND_FIEND_OVER,b)sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.CAMPAIGN_BOSS})a:
removeOpenBoxTime()local c=function()a:onOpenBoxOverTime()end a.openBoxOverTimeId=g.timerManager:addTimer(a:
getOpenBoxTime(),c)end function onOpenBoxOverTime(a)a:removeOpenBoxTime()sendNotification(g.menuConst.
NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.CAMPAIGN_BOSS})end function removeOpenBoxTime(a)if a.openBoxOverTimeId==-1
then return end a.openBoxOverTimeId=g.timerManager:removeTimer(a.timeId)a.openBoxOverTimeId=-1 end function sendReward(a
)g.timerManager:removeTimer(a.timer)local b=function(b,c)a:onSendReward(b,c)end g.network:sendMsg(g.netConst.
CS_FIEND_SEND_REWARD,b,{a.sendFiend})end function onSendReward(a,b,c)a.fiend=nil end _B(_M,"_updateShopRp",2105,
"updateMaxDamage",1600)function startTime(a,b)if b<1 then return end a:stopTime()a.isCd=true local c=function()a:onTime(
)end a.timeId=g.timerManager:addTimer(b,c)end _B(_M,"stopTime",3698)function onTime(a)a:stopTime()a.isCd=false
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.CAMPAIGN_BOSS})end function checkRedPointShow(a)
if true then return false end if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_52)then return false
end local b=g.mainData.shopArenaData:checkReward()if b then return true end if a.isOpenBox and a:getOpenBoxTime()>0 then
return a.atker["open_num"]<a:getOpenBoxLimitNumByRank()end if a.fiend==nil then return false end if a.fiend["hp"]==0
then return false end return not a.isCd end function getOpenBoxTime(a)local b=a.magic local c=a.dbConfigData if b==nil
or c==nil then return 0 end local d=b["reset_time"]+c["box_exist_cd"]-g.timeManager:getServerTime()return d end function
getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_52}end function getOpenBoxLimitNumByRank(a)local b=a.dbConfigData[
"open_num"]if not a.atker["rank"]or tonumber(a.atker["rank"])==0 then return b end local c=b if a.kill_uid==g.mainData.
userdata.uid then c=c+1 end local d=a:getRewardPreviewListData()for e,f in ipairs(d)do if f["rank"][1]<=a.atker["rank"]
and f["rank"][2]>=a.atker["rank"]then c=f["openBox_num"]+c return c end end return c end _B(_M,
"getRewardPreviewListData",6010)end)_R("game/gamedata/FindBackData",function()return function(...)module(...,seeall(
"core.BindableData"),package.seeall)function ctor(self)super.ctor(self)self.data={}self.isShowBtn=true end function
toString(self)return"FindBackData"end function methodName(self)return"recoverReward.getInfo"end function
_checkSwitchOpen(self)return g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_84)end function
getOpenSwitchEnums(self)return{g.openSwitchConst.NODE_84}end function isShow(self)return type(self.data)=="table"and#
self.data>0 and self.isShowBtn==true end function setShow(self,isShow)self.isShowBtn=isShow end function parseData(self,
data)self.data=(type(data)=="table")and data or{}end end end,true)_R("game/gamedata/FirstRideBaseData",function(...)
module(...,_SC"BindableData",_PS)FirstRideNetwork=_RM"firstRide.FirstRideNetwork"_csMethodConst=
"CS_FIRST_RIDE_GET_BASE_INFO"_isTaskPayload=false _B(_M,"ctor",2,"isFunctionOpen",892)function getOpenSwitchEnums(a)
return{g.openSwitchConst.NODE_183}end _B(_M,"methodName",739)function parseData(a,b)if b=="not open"then g.mainData.
firstRideData.first_ride_close=true Logger.showWarning("一骑当千未开启！")return end if not g.mainData.firstRideData:
firstRideIsOpen()then Logger.showWarning("一骑当千未开启！")return end if a._isTaskPayload then g.mainData.firstRideData.
task_info=(b=="stage")and{}or b else g.mainData.firstRideData.info=b sendNotification(g.firstRideConst.
FIRST_RIDE_RECEIVE_INVITE_LIST_COMPLETE)end sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.
MAIN_MENU_FIRST_RIDE,isOpen=true,isShow=g.mainData.firstRideData:checkFirstRideRP(),})end end)_R(
"game/gamedata/FirstRideData",function(...)module(...,_SC"BindableData",_PS)FirstRideNetwork=_RM
"firstRide.FirstRideNetwork"function ctor(a)a.first_ride_close=false a.info={va_buy={}}a.task_info={}a.buff_info={}a.startInfo={}
a.server_list={}a.route_hero_data={[1]={left={},right={},},[2]={left={},right={},},[3]={left={},right={},},}a.
select_server_id=nil a.select_server_name=nil a.init_resource=nil a.my_transfer_id=nil a.my_fr_uid=nil a.my_arrived_time
=0 a.kill_tab={}a.buy_buff_record=nil a.watch_room_id=nil a.invite_type=nil a.power_click_time=0 a.join_time=0 a.
sub_cd_time=0 a.watch_time=0 a.info_changed=false a.clicked_tips_menu=false a.my_rank=g.firstRideConst.MY_RANK_TAB.
TAB_NO_SET a.report_list={}a:regPush()a:regNetPush()end function isFunctionOpen(a)return a:firstRideIsOpen()end function
getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_183}end _B(_M,"methodName",306)function firstRideIsOpen(a)g.util.
dump(g.mainData.userdata.first_ride_close,"first_ride_closefirst_ride_closefirst_ride_close")g.util.dump(a.
first_ride_close,"self.first_ride_closeself.first_ride_close")if g.mainData.userdata.first_ride_close then return false
end if a.first_ride_close then return false end local b=g.timeManager:getServerTime()local c=a:getFirstRideOpenTime()if
b<c then return false end local d=g.databaseManager.openSwitchReader:getInfoById(g.openSwitchConst.NODE_183).require_lv
if g.mainData.userdata.level<d then return false end if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.
NODE_183)then return false end local e=g.mainData.firstRideData:getDbConfigData().server_switch local f=g.mainData.
firstRideData:getDbConfigData().server_id local h=false if e==1 then for i,j in ipairs(f)do if tonumber(j)==tonumber(g.
mainData.userdata.server_id)then h=true end end end if e==0 then h=true end if h==false then return false end return
true end function parseData(a,b)if b=="not open"then a.first_ride_close=true Logger.showWarning("一骑当千未开启！")return end if
not a:firstRideIsOpen()then Logger.showWarning("一骑当千未开启！")return end a:push2FixedTimeRefreshData()a.power_click_time=0 a
.info_changed=false a.info=b a.task_info=b.task a.info.flag_for_client=true a.startInfo={}a:initServerList()a.
gold_recharge_accum_all=g.mainData.userdata.gold_recharge_accum_all g.mainData.userdata:bindSetter(
"gold_recharge_accum_all",a._rechargeChange,a)if not hasNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a)then
regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)end if not hasNotification(g.noteConst.
TOP_LAYER_CHANGE,a)then regNotification(g.noteConst.TOP_LAYER_CHANGE,a.topLayerChange,a)end sendNotification(g.
firstRideConst.FIRST_RIDE_TASK_CHANGE)sendNotification(g.firstRideConst.FIRST_RIDE_RECEIVE_INVITE_LIST_COMPLETE)
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_FIRST_RIDE,isOpen=true,isShow=a:
checkFirstRideRP()})end function _rechargeChange(a)if not a:firstRideIsOpen()then Logger.showWarning("一骑当千未开启！")return
end end function onRechargeAccum(a,b)if not a:firstRideIsOpen()then Logger.showWarning("一骑当千未开启！")return end end
function fixedTimeRefreshData(a)if not a:firstRideIsOpen()then Logger.showWarning("一骑当千未开启！")return end a:resetState()
local b=a.info a:setInfo(b)a.info_changed=true a.clicked_tips_menu=false sendNotification(g.firstRideConst.
FIRST_RIDE_TIPS_MENU)end function firstRideTipsMenuIsOpen(a)if not a:firstRideIsOpen()then return false end local b=a:
getPeriodFirstRide()if b.period==g.firstRideConst.FIRST_RIDE_PERIOD_SIGN and a.info.isEnrolled then return false end if(
not a:duringFirstRideActive())and b.period~=g.firstRideConst.FIRST_RIDE_PERIOD_SIGN then return false end if a:
duringFirstRideActive()and(b.period==g.firstRideConst.FIRST_RIDE_PERIOD_CLOSE or b.period==g.firstRideConst.
FIRST_RIDE_PERIOD_LIKE)then return false end if a:duringFirstRideActive()and a.clicked_tips_menu then return false end
return true end _B(_M,"getInfoChanged",87,"getInfo",86,"setInfo",579)function regPush(a)g.network:ins():regPushCallback(
"re.firstRide.enter",function(b)a:onChangeSquadEnter(b)end)g.network:ins():regPushCallback("re.firstRide.changeReady",
function(b)a:onChangeReady(b)end)g.network:ins():regPushCallback("re.firstRide.leave",function(b)a:onChangeSquadLeave(b)
end)g.network:ins():regPushCallback("re.firstRide.kick",function(b)a:onChangeSquadKick(b)end)g.network:ins():
regPushCallback("re.firstRide.dismiss",function(b)a:onChangeSquadDismiss(b)end)g.network:ins():regPushCallback(
"re.firstRide.enroll",function(b)a:onChangeSquadEnroll(b)end)g.network:ins():regPushCallback("re.firstRide.autoEnroll",
function(b)a:onChangeSquadAutoEnroll(b)end)g.network:ins():regPushCallback("re.firstRide.invite",function(b)a:
onFirstRideInvite(b)end)g.network:ins():regPushCallback("re.firstRide.chat",function(b)a:onFirstRideChat(b)end)g.network
:ins():regPushCallback("re.firstRide.rank",function(b)a:onFirstRideRank(b)end)g.network:ins():regPushCallback(
"re.firstRide.task",function(b)a:onTaskChange(b)end)end function regNetPush(a)FirstRideNetwork:ins():regPushCallback(
"re.firstRide.chat",function(b)a:onFirstRideChat(b)end)FirstRideNetwork:ins():regPushCallback("re.firstRide.rank",
function(b)a:onFirstRideRank(b)end)end function onFirstRideChat(a,b)sendNotification(g.firstRideConst.FIRST_RIDE_CHAT,b)
end function onFirstRideRank(a,b)local c=b if not b then return end local d=-1 for e,f in ipairs(b)do if f.pid==g.
mainData.userdata.pid and f.server_id==g.mainData.userdata.server_id then d=e g.mainData.firstRideData:setMyRank(d)break
end end if d==-1 then g.mainData.firstRideData:setMyRank(g.firstRideConst.MY_RANK_TAB.TAB_NO_RANK)end sendNotification(g
.firstRideConst.NOTE_FIRST_RIDE_REFRESH_MYRANK)end function onFirstRideInvite(a,b)a.info.lastInviteTime=b.lastInviteTime
sendNotification(g.firstRideConst.FIRST_RIDE_RECEIVE_INVITE_LIST_COMPLETE)sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_FIRST_RIDE,isOpen=true,isShow=g.mainData.firstRideData:
checkFirstRideRP()})end function onChangeSquadAutoEnroll(a,b)if a.info.isLeader then return end a.info.isAutoEnroll=b.
autoEnroll sendNotification(g.firstRideConst.FIRST_RIDE_AUTO_ENROLL,b.autoEnroll)end function onChangeSquadEnroll(a,b)if
not b then return end a.info.isEnrolled=true sendNotification(g.firstRideConst.FIRST_RIDE_ENROLL)sendNotification(g.
firstRideConst.FIRST_RIDE_TIPS_MENU)end function onChangeSquadDismiss(a,b)if not b then return end if a.info.isLeader
then return end a.info.isAutoEnroll=false a.info.isEnrolled=false a.info.isLeader=false a.info.isReady=false a.info.
squadId=0 a.info.posId=-1 a.info.squadInfo={}sendNotification(g.firstRideConst.FIRST_RIDE_DISMISS)end function
onChangeSquadLeave(a,b)if b.pid==g.mainData.userdata.pid and b.serverId==g.mainData.userdata.server_id then return end a
.info.squadInfo=b.squadInfo sendNotification(g.firstRideConst.FIRST_RIDE_CHANGE_SQUAD_LEAVE,b)end function
onChangeReady(a,b)if b.pid==g.mainData.userdata.pid and b.serverId==g.mainData.userdata.server_id then return end for c,
d in ipairs(a.info.squadInfo)do if d.pid==b.pid and d.serverId==b.serverId then d.isReady=b.isReady end end
sendNotification(g.firstRideConst.FIRST_RIDE_CHANGE_READY,b)end function onChangeSquadEnter(a,b)if b.pid==g.mainData.
userdata.pid and b.serverId==g.mainData.userdata.server_id then return end a.info.squadInfo=b.squadInfo
sendNotification(g.firstRideConst.FIRST_RIDE_CHANGE_SQUAD_ENTER,b)end function onChangeSquadKick(a,b)if a.info.isLeader
then return end if b.pid==g.mainData.userdata.pid and b.serverId==g.mainData.userdata.server_id then a.info.isAutoEnroll
=false a.info.isEnrolled=false a.info.isLeader=false a.info.isReady=false a.info.squadId=0 a.info.posId=-1 a.info.
squadInfo={}sendNotification(g.firstRideConst.FIRST_RIDE_PERIOD_CHANGE)else a.info.squadInfo=b.squadInfo
sendNotification(g.firstRideConst.FIRST_RIDE_CHANGE_SQUAD_KICK,b)end end function getPeriodFirstRide(a)local b=g.
mainData.firstRideData:getFirstRideOpenTime()local c=g.timeManager:getServerTime()local d=c-b local e=g.mainData.
firstRideData:getDbConfigData()local f=e.during_next local h=e.sign_time local i=e.like_startime local j=e.
like_duringtime local k=e.group_time local l=e.fight_time local m=e.cheer_time local n=e.final_time local o=e.close_time
local p={}local q={}if not a:duringFirstRideActive()then local r=b+(a:getFirstRideOpenCycle()-1)*f local s=r+h local t=s
+(g.timeUtil:getSecondByStr(i)-g.timeUtil:getSecondByStr(k[1][1]))local u=t+j if c>=r and c<=s then q.period=g.
firstRideConst.FIRST_RIDE_PERIOD_SIGN q.left_time=s-c+1 return q elseif c>=t and c<=u then q.period=g.firstRideConst.
FIRST_RIDE_PERIOD_LIKE q.left_time=u-c+1 return q else q.period=g.firstRideConst.FIRST_RIDE_PERIOD_STOP q.left_time=f-(d
%f)+1 return q end end local v=a:getTimeByDbTime(string.format("%06d",i))local w=v+j if c>=v and c<=w then q.period=g.
firstRideConst.FIRST_RIDE_PERIOD_LIKE q.left_time=w-c+1 return q end for x,y in ipairs(k)do local z=a:getTimeByDbTime(
string.format("%06d",y[1]))local A=z-h p.start_time=A if c>=A and c<=z then q.period=g.firstRideConst.
FIRST_RIDE_PERIOD_SIGN q.left_time=z-c+1 end end for B,C in ipairs(k)do local D=a:getTimeByDbTime(string.format("%06d",C
[1]))local E=a:getTimeByDbTime(string.format("%06d",C[2]))if c>=D and c<=E then q.period=g.firstRideConst.
FIRST_RIDE_PERIOD_GROUP q.left_time=E-c+1 end end for F,G in ipairs(l)do local H=a:getTimeByDbTime(string.format("%06d",
G[1]))local I=a:getTimeByDbTime(string.format("%06d",G[2]))if c>=H and c<=I then q.period=g.firstRideConst.
FIRST_RIDE_PERIOD_FIGHT q.left_time=I-c+1 end end for J,K in ipairs(m)do local L=a:getTimeByDbTime(string.format("%06d",
K[1]))local M=a:getTimeByDbTime(string.format("%06d",K[2]))if c>=L and c<=M then q.period=g.firstRideConst.
FIRST_RIDE_PERIOD_CHEER q.left_time=M-c+1 end end for N,O in ipairs(n)do local P=a:getTimeByDbTime(string.format("%06d",
O[1]))local Q=a:getTimeByDbTime(string.format("%06d",O[2]))if c>=P and c<=Q then q.period=g.firstRideConst.
FIRST_RIDE_PERIOD_FINAL q.left_time=Q-c+1 end end for R,S in ipairs(o)do local T=a:getTimeByDbTime(string.format("%06d",
S[1]))local U=a:getTimeByDbTime(string.format("%06d",S[2]))p.end_time=U if c>=T and c<=U then q.period=g.firstRideConst.
FIRST_RIDE_PERIOD_CLOSE q.left_time=U-c+1 end end if g.util:getTblLen(q)<=0 then q.period=g.firstRideConst.
FIRST_RIDE_PERIOD_STOP if c<p.start_time then q.left_time=p.start_time-c+1 end if c>p.end_time then q.left_time=(p.
start_time+f+1)-c+1 end end return q end function getCurPeriod(a)local b=a:getPeriodFirstRide()if not b or not next(b)
then return end local c=b.period return g.firstRideConst.ROUND_ENUM[c]end function duringFirstRideActive(a)local b=g.
mainData.firstRideData:getDbConfigData()local c=b.sign_time local d=a:getFirstRideOpenTime()+c local e=g.timeUtil:
getToday0AmTimeStamp(d)local f=g.timeManager:getServerTime()local h=g.timeUtil:getToday0AmTimeStamp(f)local i=h-e local
j=a:getDbConfigData()local k=j.during_next if(i%k)==0 then return true end return false end function getDbConfigData(a)
if a.dbConfigData then return a.dbConfigData end a.dbConfigData=g.databaseManager.firstRideConfigReader:getRowById(1)
return a.dbConfigData end function getFirstRideOpenTime(a)local b=a:getDbConfigData()local c=b and tostring(b[
"exist_time"]or"")or""if#c<14 then return 0 end local d=tonumber(string.sub(c,1,4))local e=tonumber(string.sub(c,5,6))
local f=tonumber(string.sub(c,7,8))local h=tonumber(string.sub(c,9,10))local i=tonumber(string.sub(c,11,12))local j=
tonumber(string.sub(c,13,14))return g.timeUtil:getTimeByDate({year=d,month=e,day=f,hour=h,min=i,sec=j})end function
getFirstRideEndTime(a)local b=a:getFirstRideOpenCycle()return a:getFirstRideOpenTime()+last_time*b end function
getFirstRideOpenCycle(a)local b=a:getDbConfigData()local c=b["during_next"]local d=g.timeManager:getServerTime()local e=
a:getFirstRideOpenTime()local f=d-e return math.ceil(f/c)end function getFirstRideLeftTime(a)return a:
getFirstRideEndTime()-g.timeManager:getServerTime()end _B(_M,"getFirstRideCloseEndTime",3927,"getTimeByDbTime",7175)
function firstRidePlayerState(a)if a.info.isEnrolled and a.info.squadId==0 then return g.firstRideConst.
FIRST_RIDE_SIGNED_SINGLE elseif a.info.isEnrolled and a.info.squadId~=0 then return g.firstRideConst.
FIRST_RIDE_SIGNED_GROUP elseif a.info.isEnrolled==false and a.info.squadId~=0 then return g.firstRideConst.
FIRST_RIDE_HAVE_GROUP end end function isLeader(a)return a.info.isLeader end function checkNewGroupInvite(a)local b=a:
getPeriodFirstRide()if b.period~=g.firstRideConst.FIRST_RIDE_PERIOD_SIGN then return false end if a.info.
refuse_invitation then return false end local c=g.mainData.userdata.pid local d=g.mainData.userdata.server_id local e=g.
localDataManager:getNumber(c..d.."firstRideCheckGroupListTime")or 0 local f=a.info.lastInviteTime or 0 g.util.dump(e,
"check_timecheck_timecheck_time")g.util.dump(f,"lastInviteTimelastInviteTimelastInviteTime")if f>e then return true end
return false end function checkFirstRideRP(a)if not a:firstRideIsOpen()then Logger.showWarning("一骑当千未开启！")return false
end if a:checkNewGroupInvite()then return true end if a:checkTaskHasCanReceive()then return true end return false end
function getFirstRideCurOpenTime(a)local b=a:getDbConfigData()local c=b["during_next"]local d=g.timeManager:
getServerTime()local e=a:getFirstRideOpenTime()local f=(d-e)%c return d-f end function getMyTeamDirection(a)local b=a.
info.my_country_id if b==0 then return"left"end local c=a.info.vs.left if not next(c)then return"left"end for d,e in
pairs(c.country)do if e==b then return"left"end end return"right"end function dealTransferIdToIndex(a,b,c)local d=b+1
local e=a:getMyTeamDirection()if e=="left"then return d end if c==2 then if d<=2 then d=d+2 else d=d-2 end return d end
if c==3 then if d<=3 then d=d+3 else d=d-3 end return d end end function getFinalEndTime(a)local b=a:getDbConfigData()
local c=b.final_time for d,e in ipairs(c)do local f=a:getTimeByDbTime(string.format("%06d",e[2]))return f end end
function getBattleReadyTime(a)local b=a:getPeriodFirstRide()local c=a:getDbConfigData()local d=c.fight_time local e=c.
final_time local f=g.timeManager:getServerTime()local h=0 if b.period==g.firstRideConst.FIRST_RIDE_PERIOD_FIGHT then for
i,j in ipairs(d)do local k=a:getTimeByDbTime(string.format("%06d",j[1]))local l=k+c.first_ready if f>=k and f<=l then h=
l-f end end elseif b.period==g.firstRideConst.FIRST_RIDE_PERIOD_FINAL then for m,n in ipairs(e)do local o=a:
getTimeByDbTime(string.format("%06d",n[1]))local p=o+c.second_ready if f>=o and f<=p then h=p-f end end end return h end
function hasMyRoadData(a)local b=g.mainData.userdata.pid local c=g.mainData.userdata.server_id for d,e in pairs(a.
startInfo)do if e.pid==b and e.serverId==c then return true end end return false end function addFirstRideCoin(a,b)a.
star2_num=a.star2_num+b end function getRewardDbTab(a)if a._fragmentDBData and next(a._fragmentDBData)then return a.
_fragmentDBData end a._fragmentDBData={}local b=g.databaseManager.firstRidePersonalRewardReader local c=b:getAllIds()for
d,e in ipairs(c)do a._fragmentDBData[#a._fragmentDBData+1]=b:getRowById(e)end return a._fragmentDBData end function
getCampRewardTab(a)if a._campRewardTab and next(a._campRewardTab)then return a._campRewardTab end local b=a:
getRewardDbTab()a._campRewardTab={}local c={reward=b[1].nationalvictory_reward,rank={1,1}}table.insert(a._campRewardTab,
c)local d={reward=b[1].nationaldefeat_reward,rank={2,2}}table.insert(a._campRewardTab,d)return a._campRewardTab end
function getTitleRewardTab(a)if a._titleRewardTab and next(a._titleRewardTab)then return a._titleRewardTab end local b=a
:getRewardDbTab()a._titleRewardTab={}table.insert(a._titleRewardTab,b[1].per_wintitle)return a._titleRewardTab end
function getPrelimRewardTab(a)if a._prelimRewardFirstTab and next(a._prelimRewardFirstTab)then return a.
_prelimRewardFirstTab end local b=a:getRewardDbTab()a._prelimRewardFirstTab={}for c,d in ipairs(b)do local e={reward=d.
fisrt_per_reward,rank=d.rank}table.insert(a._prelimRewardFirstTab,e)end return a._prelimRewardFirstTab end function
getFinalsRewardTab(a)if a._prelimRewardFinalTab and next(a._prelimRewardFinalTab)then return a._prelimRewardFinalTab end
local b=a:getRewardDbTab()a._prelimRewardFinalTab={}for c,d in ipairs(b)do local e={reward=d.final_per_reward,rank=d.
rank}table.insert(a._prelimRewardFinalTab,e)end return a._prelimRewardFinalTab end function getMyRank(a)return a.my_rank
end function setMyRank(a,b)a.my_rank=b end function setReportList(a,b)a.report_list=b end function getReportList(a)
return a.report_list end function recordMyTransferId(a)if a.startInfo[a.my_fr_uid]then a.my_transfer_id=a.startInfo[a.
my_fr_uid].transferId end end function addStartInfo(a,b)if not b.uname then return end a.startInfo[b.id]=b a:
recordMyTransferId()end function removeStartInfoById(a,b)if a.startInfo[b]then a.startInfo[b]=nil end end function
resetStartInfo(a,b)a.startInfo={}end function initServerList(a)for b,c in pairs(g.firstRideConst.
FIRST_RIDE_SERVER_CHANNEL_TAB)do a.server_list[b]={}end end function resaveServerList(a,b)a:initServerList()for c,d in
ipairs(b)do local e=a:getPlatformByServerId(d.server_id)table.insert(a.server_list[e],{_type=g.firstRideConst.
FIRST_RIDE_SERVER_CHANNEL_TYPE_TAB.SERVER,server_info=d})end end _B(_M,"getPlatformByServerId",2500)function
getServerList(a,b)return a.server_list[b]end function getCdLeftTime(a)local b=g.timeManager:getServerTime()local c=a:
getDbConfigData()local d=c.cd-(b-a.my_arrived_time)d=math.max(0,d)return d end function getRandomMyTransferId(a,b)math.
randomseed(os.clock())if a:getMyTeamDirection()=="left"then if b==2 then return math.random(0,1)end if b==3 then return
math.random(0,2)end else if b==2 then return math.random(2,3)end if b==3 then return math.random(3,5)end end end
function getDbTaskData(a)if a.dbTaskData then return a.dbTaskData end local b=g.databaseManager.firstRideTaskReader
local c=b:getAllIds()local d={}for e,f in ipairs(c)do local h=b:getRowById(f)table.insert(d,h)end a.dbTaskData=d return
d end function getFightTaskData(a)local b={}for c,d in ipairs(a:getDbTaskData())do if d.period==1 then table.insert(b,d)
end end local e={}for f,g in ipairs(b)do if not e[g.type]then e[g.type]={}end table.insert(e[g.type],g)table.sort(e[g.
type],function(a,b)return a.num<b.num end)end return a:getViewDataByData(e)end function getFinalTaskData(a)local b={}for
c,d in ipairs(a:getDbTaskData())do if d.period==2 then table.insert(b,d)end end local e={}for f,g in ipairs(b)do if not
e[g.type]then e[g.type]={}end table.insert(e[g.type],g)table.sort(e[g.type],function(a,b)return a.num<b.num end)end
return a:getViewDataByData(e)end function getViewDataByData(a,b)local c={}for d,e in ipairs(b)do local f=false for h,i
in ipairs(e)do for j,k in pairs(a.task_info)do if i.id==k.task_id then if k.num<i.num and f==false then f=true table.
insert(c,i)elseif k.state==g.firstRideConst.FIRST_RIDE_TASK_CAN_RECEIVE and f==false then f=true table.insert(c,i)end
end end end if f==false then table.insert(c,e[#e])end end table.sort(c,function(b,c)b.cs_state=0 c.cs_state=0 for d,e in
pairs(a.task_info)do if b.id==e.task_id then b.cs_state=e.state end if c.id==e.task_id then c.cs_state=e.state end end
return b.cs_state>c.cs_state end)return c end function dealTaskSameTypeData(a,b)for c,d in ipairs(b)do for e,f in pairs(
a.task_info)do if d.id==f.task_id then if f.num<d.num then return d else if f.state==g.firstRideConst.
FIRST_RIDE_TASK_CAN_RECEIVE then return d end end end end end return b[#b]end function setTaskNumInfoByType(a,b,c)for d,
e in ipairs(a:getDbTaskData())do if e.type==tonumber(b)then local f=e.id for h,i in pairs(a.task_info)do if f==i.task_id
then i.num=c if c>=e.num and i.state==g.firstRideConst.FIRST_RIDE_TASK_UNFINISH then i.state=g.firstRideConst.
FIRST_RIDE_TASK_CAN_RECEIVE end end end end end end function onTaskChange(a,b)for c,d in pairs(b)do a:
setTaskNumInfoByType(c,d)end sendNotification(g.firstRideConst.FIRST_RIDE_TASK_CHANGE)sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_FIRST_RIDE,isOpen=true,isShow=g.mainData.firstRideData:
checkFirstRideRP()})end function setTaskStateInfoById(a,b,c)for d,e in pairs(a.task_info)do if b==e.task_id then e.state
=c sendNotification(g.firstRideConst.FIRST_RIDE_TASK_CHANGE)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{
key=g.menuConst.MAIN_MENU_FIRST_RIDE,isOpen=true,isShow=g.mainData.firstRideData:checkFirstRideRP()})break end end end
function getAllTaskReward(a)local b={}local c={}local d={}for e,f in pairs(a.task_info)do if f.state==g.firstRideConst.
FIRST_RIDE_TASK_CAN_RECEIVE then table.insert(b,f.task_id)f.state=g.firstRideConst.FIRST_RIDE_TASK_RECEIVED end end for
h,i in ipairs(b)do local j=g.databaseManager.firstRideTaskReader:getRowById(i)table.insert(d,j)local k=j.
task_reward_item if k and next(k)then for l,m in ipairs(k)do table.insert(c,m)end end end if c and next(c)then g.
rewardManager:addRewardsByFixTb(c,false)end sendNotification(g.firstRideConst.FIRST_RIDE_TASK_CHANGE)sendNotification(g.
menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_FIRST_RIDE,isOpen=true,isShow=g.mainData.
firstRideData:checkFirstRideRP()})end function checkTaskHasCanReceive(a)if not a.task_info then return false end for b,c
in pairs(a.task_info)do if c.state==g.firstRideConst.FIRST_RIDE_TASK_CAN_RECEIVE then return true end end return false
end function getTaskNumById(a,b)for c,d in pairs(a.task_info)do if b==d.task_id then return d.num end end return 0 end
function getTaskTimeById(a,b)for c,d in pairs(a.task_info)do if b==d.task_id and d.time then return d.time end end
return 0 end function getTaskCdBuffLeftTime(a)if not a.buff_info then return 0 end local b=g.timeManager:getServerTime()
local c=a.buff_info["1"]local d=c-b return math.max(0,d)end function getTaskStateById(a,b)for c,d in pairs(a.task_info)
do if b==d.task_id then return d.state end end return g.firstRideConst.FIRST_RIDE_TASK_UNFINISH end function
getTaskBuffScoreByPeriod(a)local b={}local c=a:getPeriodFirstRide()if c.period==g.firstRideConst.FIRST_RIDE_PERIOD_FIGHT
then for d,e in ipairs(a:getDbTaskData())do if e.period==1 and e.task_reward_buff and e.task_reward_buff[1]and e.
task_reward_buff[1][1]==2 then return e.task_reward_buff[1]end end elseif c.period==g.firstRideConst.
FIRST_RIDE_PERIOD_FINAL then for f,h in ipairs(a:getDbTaskData())do if h.period==2 and h.task_reward_buff and h.
task_reward_buff[1]and h.task_reward_buff[1][1]==2 then return h.task_reward_buff[1]end end end end function
getTaskBuffTimeByTypeTab(a,b)local c={}local d=a:getPeriodFirstRide()if d.period==g.firstRideConst.
FIRST_RIDE_PERIOD_FIGHT then for e,f in ipairs(a:getDbTaskData())do if f.period==1 then table.insert(c,f)end end elseif
d.period==g.firstRideConst.FIRST_RIDE_PERIOD_FINAL then for h,i in ipairs(a:getDbTaskData())do if i.period==2 then table
.insert(c,i)end end end local j=nil for k,l in ipairs(c)do for m,n in ipairs(l.task_reward_buff)do if n[1]==3 then j=l.
type break end end end if not j then return end for o,p in pairs(a.task_info)do for q,r in ipairs(c)do if r.id==p.
task_id and r.type==j then p.time=b end end end sendNotification(g.firstRideConst.FIRST_RIDE_TASK_CHANGE)end _B(_M,
"topLayerChange",2)end)_R("game/gamedata/FirstRideTaskData",function(...)module(...,seeall(
"game.gamedata.FirstRideBaseData"),_PS)_csMethodConst="CS_FIRST_RIDE_GET_TASK_INFO"_isTaskPayload=true end)_R(
"game/gamedata/FormationData",function(...)module(...,_SC"BindableData",_PS)attack_sep_list={3,6,9,2,5,8}function
toString(a)return"FormationData"end _B(_M,"methodName",307)list=nil map=nil hid_index_map=nil _B(_M,"parseData",4305,
"setList",2025,"_updateMap",3293,"_updateHidIndexMap",5352)end)_R("game/gamedata/FriendData",function(...)module(...,_SC
"BindableData",_PS)function toString(a)return"FriendData"end friendList={}blackList={}todayReceiveTimes=nil
isChengeBlackList=false function ctor(a)super.ctor(a)a.requestFriendData={}a.typeFun={}a.typeFun["none"]=function(b)
local c=a:getFriendDataByUid(b.uid)a:removeFriend(b)sendNotification(g.noteConst.FRIEND_DEL_FRIEND,c)end a.typeFun[
"blacked"]=function(b)a:removeFriend(b)if not a:checkBlackListByUid(b["uid"])then sendNotification(g.noteConst.
FRIEND_ADD_FRIEND_TO_BLACK,b)end end a.typeFun["friend"]=function(b)if not a:checkFriendByUid(b["uid"])then b.isPresent=
a:checkTodayIsPresentByUid(b.uid)a:addFriend(b)sendNotification(g.noteConst.FRIEND_CONSENT_FRIEND,b)end end a.typeFun[
"requested"]=function(b)a:addRequestFriend(b)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst
.MAIN_MENU_HAOYOU,isShow=true})sendNotification(g.noteConst.FRIEND_REQUESTED_ADD,b)end a.typeFun["black"]=function(b)a:
addBlackPlayer(b)end a.typeFun["black_each_other"]=function(b)a:addBlackPlayer(b)end end function methodName(a)return g.
netConst.CS_FRIEND_GETINFO end function parseData(a,b)if type(b)~="table"then b={}end a.friendList=type(b["friendList"])
=="table"and b["friendList"]or{}a.blackList=type(b["blackList"])=="table"and b["blackList"]or{}a.todayPresentUids=type(b
["todayPresentUids"])=="table"and b["todayPresentUids"]or{}a.todayReceiveTimes=tonumber(b["todayReceiveTimes"])or 0 a:
push2FixedTimeRefreshData()a:regNotifyrs()a:regNotify()a:regPresentEnergyrs()end function fixedTimeRefreshData(a)a.
todayPresentUids={}a.todayReceiveTimes=0 end function regPresentEnergyrs(a)local b=function(b,c)a:onPresentEnergyrs(b,c)
end g.network:regPushCallback(g.netConst.SC_FRIENDENERGY_PRESENTENERGYRS,b)end function onPresentEnergyrs(a)if a:
checkIsGet()then sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_HAOYOU,isShow=
true})sendNotification(g.noteConst.FRIEND_SHOW_RED_POINT)end end function checkIsGet(a)local b=a:getFriendEnergyLimit()
local c=a.todayReceiveTimes or 0 if c>=b then return false end return true end _B(_M,"getFriendEnergyLimit",884)function
addTodayPresentUids(a,b)for c,d in ipairs(b)do table.insert(a.todayPresentUids,d)end end function
checkTodayIsPresentByUid(a,b)for c,d in ipairs(a.todayPresentUids)do if d==b then return true end end return false end
function regNotifyrs(a)local b=function(b,c)a:onNotifyrs(b,c)end g.network:regPushCallback(g.netConst.SC_FRIEND_NOTIFYRE
,b)end function onNotifyrs(a,b,c)local d=b[1]local e=b[2]if a.typeFun[e]then a.typeFun[e](d)end end function regNotify(a
)local b=function(b)a:onNotify(b)end g.network:regPushCallback(g.netConst.SC_FRIEND_NOTIFY,b)end function onNotify(a,b)
for c,d in pairs(a.friendList)do if b[1]==d.uid then d.status=b[2]if d.status~=1 then d.logoff_time=g.timeManager:
getServerTime()end end end end function addRequestFriend(a,b)table.insert(a.requestFriendData,b)end function
removeRequestFriend(a,b)for c,d in ipairs(a.requestFriendData)do if d.uid==b.uid then table.remove(a.requestFriendData,c
)return end end end function addFriend(a,b)table.insert(a.friendList,b)end function getFriendDataByUid(a,b)for c,d in
ipairs(a.friendList)do if d.uid==b then return d end end return nil end function getFriendAllUid(a)local b={}for c,d in
ipairs(a.friendList)do if d.uid then table.insert(b,d.uid)end end return b end function removeFriend(a,b)for c,d in
ipairs(a.friendList)do if d.uid==b.uid then table.remove(a.friendList,c)return end end end function removeBlackPlayer(a,
b)for c,d in ipairs(a.blackList)do if d.uid==b.uid then table.remove(a.blackList,c)return end end a.isChengeBlackList=
true end function addBlackPlayer(a,b)table.insert(a.blackList,b)a.isChengeBlackList=true end function checkFriendByUid(a
,b)for c,d in pairs(a.friendList)do if d.uid==b then return true end end return false end function checkBlackListByUid(a
,b)for c,d in pairs(a.blackList)do if d.uid==b then return true end end return false end function getBlackListUidMap(a)
local b={}for c,d in ipairs(a.blackList)do b[d.uid]=true end return b end function checkFriendLimit(a)if#a.friendList>=a
:friendLimit()then return true end return false end function friendLimit(a)return g.databaseManager.currentConfigReader:
friendLimit()end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_16}end function getPresentData(a)return a.
todayPresentUids end function setPresentData(a,b)a.todayPresentUids=b end function getFriendDataList(a)return a.
friendList end end)_R("game/gamedata/FurnaceData",function(...)module(...,seeall(
"game.gamedata.base.BaseArtifactEquipData"),_PS)FurnaceItem=_RM"furnace.FurnaceItem"_itemClass=FurnaceItem _mapField=
"furnaceMap"_infoReaderKey="furnaceInfoReader"_csMethodLiteral="furnacesTreasures.getInfo"_toStringName="FurnaceData"
_openSwitchNode="NODE_199"_upgradeMenuNoteKey="NOTE_FURNACE_UPGRADE_STATE"_redsGetterMethod="getStatues"function
parseData(a,b)a:initFurnace()local c=toarray(b)for d,e in pairs(c)do a.furnaceMap[e["furnace_id"]]:setData(e)end a.
calculateFlag=true g.mainData.heroFormationData:calculateFurnaceAttrAddAll()a:checkRedPoint(true)end function
initFurnace(a,b)a:_initArtifactItems()end function getFurnaceById(a,b)return a.furnaceMap[b]end function getFurnaces(a)
return a.furnaceMap end function _calculateAttr(a)if a.calculateFlag==true then a.attrMap={}a.attrSuperMap={}for b,c in
pairs(a.furnaceMap)do for d,e in pairs(c.attrMap)do a.attrMap[d]=(a.attrMap[d]or 0)+e end for f,g in pairs(c.
attrSuperMap)do a.attrSuperMap[f]=(a.attrSuperMap[f]or 0)+g end end a.calculateFlag=false end end end)_R(
"game/gamedata/GameAssistantData",function(...)module(...,_SC"BindableData",_PS)PAGE_TASK_1=1 PAGE_PUTONG_2=2
PAGE_JIAOFEI_3=3 PAGE_LIANYU_4=4 PAGE_EMENG_5=5 function toString(a)return"gameAssistantData"end _B(_M,"methodName",13)
function ctor(a)super.ctor(a)a.pageList=nil a.finishList={}a.rewardLogInfo={}a.rewardLogByIdInfo={}a.checkInfo={}a.isOpenData={}a.isAutoData={}a.moneyCost={}a.cacheConfig={}a._data={AssistInfo={},log={},batch=0}a.va_config={}a:initCopyData()end _B(_M,"isOpen",36)function parseData(a,b)if type(b)~="table"then return end a.finishList={}a._data=b
a._data.AssistInfo=type(a._data.AssistInfo)=="table"and a._data.AssistInfo or{}a.paramData={}a.cacheConfig={}a.moneyCost
={}a:handleDataCopy(a._data.log)a.isOpenData={}for c,d in pairs(a._data.AssistInfo)do c=tonumber(c)a.isOpenData[c]=d.
is_open==1 end a.isAutoData={}for e,f in pairs(a._data.AssistInfo)do e=tonumber(e)a.isAutoData[e]=f.is_auto_cost==1 end
if not a.checkInfo then a.checkInfo={}local g=a:getAllIds()for h,i in pairs(g)do a.checkInfo[i]=a:getOriginData(i)end
end a:updateFinishData()a:handlePageInfo()a:initConfigData()a:initCopyData()end function initConfigData(a)a.va_config={}
for b,c in pairs(a._data.AssistInfo)do local d=tonumber(b)a.va_config[d]=c.va_config end end function handleDataCopy(a,b
)if type(b)~="table"then return end for c,d in pairs(b)do if d.va_reward.reward then d.va_reward.totalreward={}for e,f
in pairs(d.va_reward.reward)do table.insert(d.va_reward.totalreward,f)end end if d.va_reward.drop then d.va_reward.
totalreward=d.va_reward.totalreward or{}local h=g.util:parseDropsToTable_ZhenZ(d.va_reward.drop)for i,j in pairs(h)do
table.insert(d.va_reward.totalreward,j)end end d.id=tonumber(c)end end function getBatchNum(a)return a._data and a._data
.batch or 0 end function setBatchNum(a,b)a._data=a._data or{}a._data.batch=b end function getLogData(a)return(a._data
and a._data.log)or{}end function setLogData(a,b)a._data.log=b end function addLogData(a,b)for c,d in pairs(b)do if a.
_data.log[c]then for e,f in pairs(d.va_reward.totalreward)do table.insert(a._data.log[c].va_reward.totalreward,f)end a.
_data.log[c].va_reward.totalreward=g.util:mergeRewards(a._data.log[c].va_reward.totalreward)a._data.log[c].num=d.num+a.
_data.log[c].num a._data.log[c].last_num=d.last_num+a._data.log[c].last_num else a._data.log[c]=d end end end function
initCopyData(a)a.checkCopyInfo={}a.checkCopyInfo[3]={["isKai"]=false,["isAuto"]=false,["chapterId"]=0,["copyId"]=0}a.
checkCopyInfo[4]={["isKai"]=false,["isAuto"]=false,["chapterId"]=0,["copyId"]=0}end function handlePageInfo(a)a.pageList
={}a.pageList[PAGE_TASK_1]={}a.pageList[PAGE_PUTONG_2]={}a.pageList[PAGE_JIAOFEI_3]={}a.pageList[PAGE_LIANYU_4]={}a.
pageList[PAGE_EMENG_5]={}local b=a:getAllIds()for c,d in pairs(b)do local e=g.databaseManager.gameAssistantReader:
getRowById(d)local f=e and e.classify or nil if f and a.pageList[f]then table.insert(a.pageList[f],e)end end end
function updateFinishData(a)for b,c in pairs(a._data.AssistInfo)do b=tonumber(b)local d=g.databaseManager.
gameAssistantReader:getRowById(b)if d.complete_data>0 and c.totalNum>=d.complete_data then a:addFinishInfo(b)end end end
function addAssistInfoTotalNumById(a,b,c)if c>0 then b=tostring(b)a._data.AssistInfo[b].totalNum=a._data.AssistInfo[b].
totalNum+c a:updateFinishData()end end function addFinishInfo(a,b)local c=true for d,e in pairs(a.finishList)do if e==b
then c=false break end end if c then table.insert(a.finishList,b)end end function getFinishInfo(a)return a.finishList
end function setCheckAutoInfo(a,b,c)a.checkInfo[b].isAuto=c end function getCheckAutoInfo(a,b)return a.checkInfo[b].
isAuto end function setCheckKaiInfo(a,b,c)a.checkInfo[b].isKai=c end function getCheckKaiInfo(a,b)return a.checkInfo[b].
isKai end function getOriginData(a,b)local c={["isKai"]=a.isOpenData[b],["isAuto"]=a.isAutoData[b]}return c end function
getCheckForKaiInfo(a,b,c)local d={}if c then for e,f in pairs(a.checkInfo)do if f.isKai then d[e]=f end end else for h,i
in pairs(a.checkInfo)do local j=g.databaseManager.gameAssistantReader:getRowById(h)if i.isKai and j.classify==b then d[h
]=i end end end return d end function getAllIds(a)local r=g.databaseManager and g.databaseManager.gameAssistantReader return(r and r:getAllIds())or{}end
function getAllInfoByIndex(a,b)if not a.pageList then a:handlePageInfo()end local c=a.pageList[b]return c end function
setConfigById(a,b,c)for d,e in pairs(c)do a.va_config[b][d]=e end table.insert(a.cacheConfig,b)a:sendParams()end
function sendParams(a)if next(a.cacheConfig)and not a.sending then local b=a.cacheConfig[1]table.remove(a.cacheConfig,1)
a.sending=true g.network:sendMsg(g.netConst.CS_ASSISTANT_SETPARAMS,function(b,c)a.sending=false a:sendParams()end,{b,a.
va_config[b]})else end end function getConfigById(a,b)return a.va_config and a.va_config[b]or nil end function
setMoneyCostByType(a,b,c,d)a.moneyCost[b]={["num"]=c,["cost"]=d}end function getMoneyCostByType(a,b)return a.moneyCost[b
]end function resetMoneyCost(a)a.moneyCost={}end end)_R("game/gamedata/GameMasterData",function(...)module(...,_SC
"BindableData",_PS)function toString(a)return"gameMasterData"end function myGetQueData(a,b)local c=function(c)a.
_questionData=c.msg a:myParseData()b()end local d={action="answer",}g.SDKUtil.question(c,d)end function myParseData(a)
local b={}local c={}local d=false for e,f in ipairs(type(a._questionData)=="table"and a._questionData or{})do if f.
answer~=""then table.insert(b,f)d=true else table.insert(c,f)end end a._ansNum=#b local g={}for h,i in ipairs(b)do table
.insert(g,i)end for j,k in ipairs(c)do table.insert(g,k)end a._questionData=g a:setRedPoint(d)end function setRedPoint(a
,b)a._isRedPoint=b sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_LIANXI_GM,
isShow=b,isAct=true})end function getRedPoint(a)return a._isRedPoint end end)_R("game/gamedata/GeneralBookData",function
(...)module(...,seeall("game.gamedata.base.BaseArtifactEquipData"),_PS)GeneralBookItem=_RM"generalBook.GeneralBookItem"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"_itemClass=GeneralBookItem _mapField="generalBookMap"_infoReaderKey=
"generalBookInfoReader"_csMethodConst="CS_GENERAL_BOOK_GETINFO"_toStringName="GeneralBookData"_openSwitchNode="NODE_229"_redsGetterMethod=
"getGeneralBooks"_initAttrMapInCtor=true _sortShowValueList=true function parseData(a,b)local c=toarray(b)a:
_initArtifactItems()for d,e in pairs(c)do a.generalBookMap[d]:setData(e)end a.calculateFlag=true if a._calculateAttr then a:_calculateAttr()end a:checkRedPoint()if not hasNotification(g.noteConst.NOTE_GENERAL_BOOK_BINGFU_REBORN,a)then regNotification(g.noteConst.
NOTE_GENERAL_BOOK_BINGFU_REBORN,a.refreshData,a)end if not hasNotification(g.noteConst.BINGFU_PROGRESS_OK,a)then
regNotification(g.noteConst.BINGFU_PROGRESS_OK,a.onBingFuProgressOk,a)end if not hasNotification(g.noteConst.
NOTE_GENERAL_BOOK_REFRESH,a)then regNotification(g.noteConst.NOTE_GENERAL_BOOK_REFRESH,a.checkRedPoint,a)end end
function onBingFuProgressOk(a,b)a:checkRedPoint()if b.data.progress_level>=5 then a:refreshData()end end function
refreshData(a)g.network:sendMsg(g.netConst.CS_GENERAL_BOOK_GETINFO,function(b)a:parseData(b)FormationTipUtil:showFcTip()
sendNotification(g.noteConst.NOTE_GENERAL_BOOK_REFRESH)end,{})end function getItemById(a,b)return a.generalBookMap[b]end
function getGeneralBooks(a)return a.generalBookMap end function _calculateAttr(a)if a.calculateFlag==true then a.attrMap
={}for b,c in pairs(a.generalBookMap)do g.attrUtil:addAttrs(a.attrMap,c["attrList"])end a.attrList=g.attrUtil:
getAttrList(a.attrMap)table.sort(a.attrList,function(a,b)if(a[1]>101)and(b[1]>101)and(a[1]<120)and(b[1]<120)then return(
a[1]%10%7)<(b[1]%10%7)elseif(a[1]<=101 or a[1]>=120)and(b[1]<=100 or b[1]>=120)then return a[1]<b[1]else return(a[1]>101
)and(a[1]<120)end end)a.calculateFlag=false end end function checkRedPoint(a,b)local c=(g.mainData.configData:getConfig(
"generalBookEnter")==nil)local d=a:getReds()for e,f in ipairs(d)do if f then c=true end end sendNotification(g.menuConst
.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_GENERAL_BOOK,isShow=c})end end)_R(
"game/gamedata/GodAnimalBookData",function(...)module(...,seeall("game.gamedata.base.BaseCollectionBookData"),_PS)
_toStringName="godAnimalBookData"_csMethodConst="CS_GOD_ANIMAL_GETBASEDATA"_bookArgKey="godanimal"_openSwitchNode=
"NODE_102"_bookReaderKey="godAnimalBookReader"_tidField="godAnimal_tid"_dataMapField="_godAnimalData"_bonusTitleKey=
"public_word_shenshoutujianjihuo"_bagChangeHandlerName="onGetGodAnimal"_hasStarSystem=false _enableRedPoint=false
_enableStarGiftOnParse=false _B(_M,"ctor",223)function onGetGodAnimal(a,b)local c=b.data.send_data a:_handleNewItemsMap(
c["add"][ItemConsts.ITEM_TYPE_GOD_ANIMAL])end _B(_M,"_addGodAnimalBookBonus",695)end)_R(
"game/gamedata/GodAnimalExploreData",function()return function(...)module(...,seeall("core.BindableData"),package.seeall
)function ctor(self)self.info={va_map={},va_adventure_buy={0,0,0},va_map_buy={0}}self.info_changed=false self.map_fresh=false self.info_changed_by_explore_times=false
self.map_fresh_choose=false self.map_inspire=false end function methodName(self)return g.netConst.
CS_GOD_ANIMAL_ADVENTURE_GETINFO end function godAnimalExploreIsOpen(self)local row=g.databaseManager.openSwitchReader:
getRowById(g.openSwitchConst.NODE_160)local require_lv=tonumber(row and row["require_lv"])or 0 if(tonumber(g.mainData.
userdata and g.mainData.userdata.level)or 0)<require_lv then return false end return true end function parseData(self,
data)if data=="not open"then Logger.showWarning("神兽探险未开启！")return end self:push2FixedTimeRefreshData()if not self:
godAnimalExploreIsOpen()then Logger.showWarning("神兽探险未开启！")return end self.info_changed=false self.
info_changed_by_explore_times=false self.map_fresh=false self.map_inspire=false self.info=data self.info.flag_for_client
=true self.gold_recharge_accum_all=g.mainData.userdata.gold_recharge_accum_all g.mainData.userdata:bindSetter(
"gold_recharge_accum_all",self._rechargeChange,self)if not hasNotification(g.noteConst.NOTE_RECHARGE_ACCUM,self)then
regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,self.onRechargeAccum,self)end end function _rechargeChange(self)if not
self:godAnimalExploreIsOpen()then Logger.showWarning("神兽探险未开启！")return end end function onRechargeAccum(self,data)if not
self:godAnimalExploreIsOpen()then Logger.showWarning("神兽探险未开启！")return end end function fixedTimeRefreshData(self)if not
self:godAnimalExploreIsOpen()then Logger.showWarning("神兽探险未开启！")return end self:resetState()local info=self.info info.
va_adventure_buy[1]=0 info.va_adventure_buy[3]=0 info.va_map_buy[1]=0 self:setInfo(info)self.info_changed=true end
function getInfoChanged(self)return self.info_changed end function getInfo(self)return self.info end function setInfo(
self,info)self.info=info end function getMapInfo(self)local map_tab={}for k,v in pairs(self.info.va_map)do map_tab[
tonumber(k)]=v end return map_tab end function getLastExploreTimes(self)if not self:godAnimalExploreIsOpen()then Logger.
showWarning("神兽探险未开启！")return end local already_buy_explore_times=self.info.va_adventure_buy[3]local free_explore_times=
g.databaseManager.godAnimalExploreReader:getRowById(1).explore_times local buy_explore_times=self.info.va_adventure_buy[
1]local last_explore_times=buy_explore_times+free_explore_times-already_buy_explore_times return last_explore_times end
function getLastExploreBuyTimes(self)if not self:godAnimalExploreIsOpen()then Logger.showWarning("神兽探险未开启！")return end
local buy_explore_times=self.info.va_adventure_buy[1]local buy_limit=g.databaseManager.vipReader:
getGodAnimalExploreBuyMax(g.mainData.userdata.vip)local last_explore_buy_times=buy_limit-buy_explore_times return
last_explore_buy_times end function hasFreeExploreTimes(self)if not self:godAnimalExploreIsOpen()then Logger.
showWarning("神兽探险未开启！")return false end if type(self.info)~="table"or type(self.info.va_adventure_buy)~="table"then
return false end local already_explore_times=tonumber(self.info.va_adventure_buy[3])or 0 local row=g.databaseManager.
godAnimalExploreReader:getRowById(1)local free_explore_times=tonumber(row and row.explore_times)or 0 if
already_explore_times<free_explore_times then return true end return false end function checkGodAnimalExploreRP(self)if
not self:godAnimalExploreIsOpen()then Logger.showWarning("神兽探险未开启！")return false end if g.util:getTblLen(self.info)<=0
then Logger.showWarning("神兽探险未开启！")return false end for k,map_data in pairs(self.info.va_map)do for k,pos_data in pairs(
map_data.godAnimal)do if pos_data.finished==true and pos_data.rewareded==false then return true end end end return false
end end end,true)_R("game/gamedata/GodAnimalTowerData",function(...)module(...,_SC"BindableData",_PS)layer_map=nil
function ctor(a,...)super.ctor(a,...)a.layer_map={}end function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_102}
end function methodName(a)return g.netConst.CS_GODANIMAL_GETINFO end function toString(a)return"GodAnimalTowerData"end
function parseData(a,b)if type(b)~="table"then return end a.reset_num=tonumber(b["reset_num"])or 0 a.challenge_num=b[
"challenge_num"]a.pass_layer=b["pass_layer"]a.cur_layer=b["cur_layer"]a.cur_pos=b["cur_pos"]a.challenge_buy_num=b[
"challenge_buy_num"]or 0 a.va_box=a:changeVaBox(b["va_box"])a.is_skip=b["is_skip"]or 0 a:push2FixedTimeRefreshData()end
function changeVaBox(a,b)local c={}for d,e in pairs(type(b)=="table"and b or{})do c[tonumber(d)]=e end return c end
function reset(a)a.reset_num=a.reset_num+1 a.challenge_num=0 a.pass_layer=0 a.cur_layer=1 a.cur_pos=0 a.
challenge_buy_num=0 a.va_box={}a.layer_map={}end function addBuyAttackTimes(a,b)a.challenge_buy_num=a.challenge_buy_num+
b end function fixedTimeRefreshData(a)a.reset_num=0 end function checkHasFreeBox(a)if a.pass_layer==0 then return false
end for b=1,a.pass_layer do if a.va_box[b]==nil then return true end end return false end function getBoxGainByLayer(a,b
)if a.va_box[b]==nil then return false else return true end end function getCanAttackTimes(a)local b=a.challenge_num
local c=g.databaseManager.godAnimalTowerConfigReader:getRoundTimes()+a.challenge_buy_num return c-b end function
getCanResetTimes(a)local b=a.reset_num local c=g.databaseManager.godAnimalTowerConfigReader:getResetTimes()return c-b
end function checkRedPoint(a)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_102,false)then return
false end if a.reset_num==nil or a.challenge_num==nil then return false end if a:getCanAttackTimes()>0 or a:
getCanResetTimes()>0 or a:checkHasFreeBox()or g.mainData.godAnimalExploreData:checkGodAnimalExploreRP()then return true
else return false end end end)_R("game/gamedata/GodArmBookData",function(...)module(...,seeall(
"game.gamedata.base.BaseCollectionBookData"),_PS)_toStringName="godArmBookData"_csMethodConst="CS_BOOK_GETALLDATA"
_bookArgKey="godarm"_openSwitchNode="NODE_74"_bookReaderKey="godArmBookReader"_bookStarReaderKey="godArmBookStarReader"
_bookGiftReaderKey="godArmBookGiftReader"_tidField="godArm_tid"_dataMapField="_godArmData"_rootRedField="godArmBookRedP"
_starConsumeField="godArm_star_consume"_bonusTitleKey="public_word_shenbingtujianjihuo"_formationStarSumMethod=
"getAllOrangeGodItemUpgradeLevelSum"_formationStarAlertKey="translate_1297"_starUpPanelKey="godArmBookStarUpPanel"
_unlockGiftPanelKey="godArmBookUnlockGiftPanel"_starUpSuccessPanelKey="godArmBookStarUpSuccessPanel"_resetPanelKey=
"godArmBookResetPanel"_starUpNoteKey="GODARMBOOK_STARUP"_refreshResetNoteConst="GODARM_BOOK_REFRESH_RESET_TIMES"
_bagChangeHandlerName="onGetGodArm"_availItemTypeKey="ITEM_TYPE_GOD"_useServerProgress=true _enableRedPoint=true
_enableStarGiftOnParse=true _redDefaultFalse=true function onGetGodArm(a,b)local c=b.data.send_data local d=c["add"][
ItemConsts.ITEM_TYPE_GOD]if d then a:checkChgGodArm(d)end local e=c["modfiy"][ItemConsts.ITEM_TYPE_GOD]if e then a:
checkChgGodArm(e)end end function checkChgGodArm(a,b)a:_handleNewItemsMap(b)end _B(_M,"_addGodArmBookBonus",695)function
_isBagItemUnmodified(a,b)return not b:isHasWashed()and b.upgrade_level==0 and not b:isHaveRealWashed()end end)_R(
"game/gamedata/GodArmCopyData",function(...)module(...,_SC"BindableData",_PS)isLessNumChange=false function
getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_94}end _B(_M,"isFunctionOpen",744)function methodName(a)return g.
netConst.CS_GODARM_COPY_GETINFO end function parseData(a,b)a.isLessNumChange=false if type(b)~="table"then return end a.
_totalAttackCount=tonumber(b.total_count)or 0 a:setMaxLayer(b.max_layer)a:setBuyCount(b.buy_count)a:setAttackCount(b.
attack_count)a:push2FixedTimeRefreshData()a:_changeLessNum()a._cur_layer=b.last_layer or 0 end function getCurrentLayer(
a)if a._cur_layer==0 then local b=g.databaseManager.godArmCopyReader:getMaxLayer()if a:getMaxLayer()<b then return a:
getMaxLayer()+1 else return a:getMaxLayer()end else return a._cur_layer end end function setCurrentLayer(a,b)a.
_cur_layer=b end function fixedTimeRefreshData(a)a:setBuyCount(0)a:setAttackCount(0)super.fixedTimeRefreshData(a)a:
_changeLessNum()end function getHasRedPoint(a)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_94)then
return a:getLessAttackCount()>0 end return false end function checkHasRedPoint(a)sendNotification(g.menuConst.
NOTE_GOD_ARM_RP_STATE,{key=g.menuConst.GOD_ARM_MONSTER})end function _changeLessNum(a)a.isLessNumChange=not a.
isLessNumChange a:checkHasRedPoint()end function setBuyCount(a,b)a._buyCount=b end function getBuyCount(a)return a.
_buyCount or 0 end function addBuyCount(a,b)a:setBuyCount(a:getBuyCount()+b)end function setAttackCount(a,b)a.
attackCount=b end function getAttackCount(a)return a.attackCount or 0 end function addAttackCount(a,b)a:setAttackCount(a
:getAttackCount()+b)a._totalAttackCount=a._totalAttackCount+b end function setMaxLayer(a,b)if a._maxLayer and b<=a.
_maxLayer then return end a._maxLayer=b end function getMaxLayer(a)return a._maxLayer end function fightSuccess(a,b)a:
setCurrentLayer(b)a:setMaxLayer(b)a:addAttackCount(1)a:_changeLessNum()end function buyAttackNum(a,b)a:addBuyCount(b)a:
_changeLessNum()end function getLessAttackCount(a)local b=g.databaseManager.vipReader:getGodArmAttackNum(g.mainData.
userdata.vip)local c=b-a:getAttackCount()+a:getBuyCount()if g.mainData.activityBackData:isBackOpen()then local d=g.
mainData.activityBackData:getBackPrivilegeById(g.activityBackConst.ACTIVITY_BACK_7)c=c+d end return c end function
getTotalAttackCount(a)return a._totalAttackCount end end)_R("game/gamedata/GodArmRaffleData",function(...)module(...,_SC
"BindableData",_PS)GodArmRaffleConst=_RC"GodArmRaffleConst"RpNode=_RS"redPoint.RpNode"_raffle_info=nil _have_ten_raffle=
nil raffle_num_change=nil _is_called=nil _B(_M,"methodName",309,"methodArgs",37)function toString(a)return
"GodArmRaffleData"end function parseData(a,b)a:setRaffleInfo(b)if not a._is_called then a:addBindable()a._is_called=true a:push2FixedTimeRefreshData()
end end _B(_M,"addBindable",1711)function fixedTimeRefreshData(a)if a._raffle_info then local b={GodArmRaffleConst.
RAFFLE_GOD_ID}for c,d in pairs(b)do if a._raffle_info[d]then a._raffle_info[d]["gold_num_today"]=0 a._raffle_info[d]["free_num"]=0 end end end a:resetState()if a._is_called then pcall(a.updateRedState,a)end end
function setRaffleInfo(a,b)a._have_ten_raffle={}a._raffle_info={}a._luck_info={}if type(b)=="table"and b[
"godarm_raffle_num"]then local c=g.databaseManager.godArmReader:getRowById(GodArmRaffleConst.RAFFLE_GOD_ID)local d={}d[
"raffle_num"]=b["godarm_raffle_num"]+c["base_count"]d["free_num"]=b["godarm_free_num"]d["luck_num"]=b["godarm_luck_num"]
d["gold_num_today"]=b["gold_num_today"]or 0 local e=b["va_godarm_luck_hero"]or{}local f={}for h,i in pairs(e)do f[i]=
true end d["luck_info"]=f d["lst_free_time"]=g.timeUtil:getToday0AmTimeStamp(b["godarm_get_free_time"])a._raffle_info[
GodArmRaffleConst.RAFFLE_GOD_ID]=d local j=false local k=b["godarm_first_muti_raffle"]if k and k>0 then j=true end a.
_have_ten_raffle[GodArmRaffleConst.RAFFLE_GOD_ID]=j a:initRefreshTimer(GodArmRaffleConst.RAFFLE_GOD_ID)end if a.
_is_called then a:updateRedState()end end function getFirstTenRaffle(a,b)if b and a._have_ten_raffle then return not a.
_have_ten_raffle[b]end end function setFirstTenRaffle(a,b,c)a._have_ten_raffle[b]=c end _B(_M,"getRaffleInfo",66)
function getFreeTimes(a,b)local c=0 if a._raffle_info and a._raffle_info[b]then c=a._raffle_info[b]["free_num"]or 0 end
return c end function getFreeLimitTimesById(a,b)local c=g.databaseManager.godArmReader:getRowById(b)return c[
"day_free_time"]end function getIsFree(a,b)local c=a:getFreeTimes(b)local d=a:getFreeLimitTimesById(b)if c and c<d then
return true end end function getCanRecoveryFree(a,b)local c=g.databaseManager.godArmReader:getRowById(b)local d=c[
"refresh_day"]if d and d>0 then local e=a:getFreeLimitTimesById(b)local f=a:getFreeTimes(b)if f>=e then local h=a.
_raffle_info[b]["lst_free_time"]local i=g.timeManager:getServerTime()return true,h+d*24*3600-i else return false,0 end
end end function getRaffleNumById(a,b)if b and a._raffle_info and a._raffle_info[b]then return a._raffle_info[b][
"raffle_num"]or 0 end end function getRealRaffleNumById(a,b)local c=b or GodArmRaffleConst.RAFFLE_GOD_ID local d=a:
getRaffleNumById(c)or 0 local e=g.databaseManager.godArmReader:getRowById(c)local f=e["base_count"]or 0 return math.max(
d-f,0)end function getBuyLimitById(a,b)if b==GodArmRaffleConst.RAFFLE_GOD_ID then local c=g.databaseManager.vipReader:
getGodArmRecuitLimit(g.mainData.userdata.vip)return c end end function getGoldToadyNumById(a,b)if a._raffle_info and b
and a._raffle_info[b]then return a._raffle_info[b]["gold_num_today"]end return 0 end function addGoldToadyNumById(a,b,c)
if not a._raffle_info[b]then a._raffle_info[b]={}end local d=a._raffle_info[b]["gold_num_today"]or 0 a._raffle_info[b][
"gold_num_today"]=d+c end function getLeftGoldTodayNum(a,b)local c=a:getBuyLimitById(b)local d=a:getGoldToadyNumById(b)
return math.max(c-d,0)end function freshInfoAfterRaffle(a,b)if b and a._raffle_info[b]then local c=a:getIsFree(b)if c
then a._raffle_info[b]["free_num"]=a._raffle_info[b]["free_num"]+1 a._raffle_info[b]["lst_free_time"]=g.timeUtil:
getToday0AmTimeStamp(g.timeManager:getServerTime())end end end function addRaffleNumber(a,b,c)if a._raffle_info and b
and c>0 then local d=a._raffle_info[b]if d then d["raffle_num"]=d["raffle_num"]+c end a.raffle_num_change=true end end
function getRewardCopperByIdAndType(a,b,c)local d=g.databaseManager.godArmReader:getRowById(b)local e={}if c==
GodArmRaffleConst.RAFFLE_SIGNAL then e=d["copper_one"]elseif c==GodArmRaffleConst.RAFFLE_MULTILE then e=d["copper_ten"]
end return e[1][1],e[1][3]end function getMaxLuckNumById(a,b)local c=g.databaseManager.godArmReader:getRowById(b)local d
=c["luck_top"]return d or 0 end function setLuckNumById(a,b,c)if not b or not c then return end if a._raffle_info[b]then
local d=a._raffle_info[b]["luck_num"]or 0 a._raffle_info[b]["luck_num"]=c a._raffle_info[b]["add_luck"]=c-d end end
function getCurLuckNumById(a,b)local c=a:getMaxLuckNumById(b)if c>0 then local d=0 if a._raffle_info[b]and a.
_raffle_info[b]["luck_num"]then d=a._raffle_info[b]["luck_num"]end return math.min(d,c)end end function
getAddLuckNumById(a,b)if b and a._raffle_info[b]then return a._raffle_info[b]["add_luck"]or 0 end end function
getPerLuckNumById(a,b)if b and a._raffle_info[b]then local c=a:getMaxLuckNumById(b)if c>0 then local d=a._raffle_info[b]
["add_luck"]or 0 local e=a._raffle_info[b]["luck_num"]or 0 return math.min(e-d,c)end end end function setLuckBoomById(a,
b,c)if not c then return end if a._raffle_info and a._raffle_info[b]then a._raffle_info[b]["luck_boom"]=c end end
function getLuckBoomById(a,b)if b and a._raffle_info[b]then return a._raffle_info[b]["luck_boom"]end end function
getLuckInfo(a,b)if a._raffle_info and b and a._raffle_info[b]then return a._raffle_info[b]["luck_info"]end end function
setLuckState(a,b,c)local d=a._raffle_info[b]["luck_info"]d[c]=true local e=0 for f,g in pairs(d)do e=e+1 end if e>=3
then a._raffle_info[b]["luck_info"]={}end end function initRefreshTimer(a,b)if not a._refresh_time_table then a.
_refresh_time_table={}end a:removeRefreshTimer(b)local c=function()a:removeRefreshTimer(b)local c=a._raffle_info[b][
"free_num"]a._raffle_info[b]["free_num"]=math.max(c-1,0)a:updateRedState()end local d,e=a:getCanRecoveryFree(b)if d then
if e>0 then local f=g.timerManager:addTimer(e,nil,function()c()end,1,nil,nil,0)a._refresh_time_table[b]=f end end end
function removeRefreshTimer(a,b)if a._refresh_time_table and a._refresh_time_table[b]then local c=a._refresh_time_table[
b]g.timerManager:removeTimer(c)a._refresh_time_table[b]=nil end end function getIsEnoughItems(a,b)if not b then return
end local c=g.databaseManager.godArmReader:getRowById(b)local d=c["raffle_item"]local e=true for f,h in pairs(d)do local
i=tonumber(h[1])local j=tonumber(h[2])local k=g.mainData.bagData:getNumByTempId(i)if k<j then e=false end end return e
end function getLuckRedPoint(a,b)local c=a:getLuckInfo(b)if c then local d=a:getCurLuckNumById(b)or 0 local e=g.
databaseManager.godArmReader:getRowById(b)local f=e["luck_godarm_gift"]or{}for h,i in ipairs(f)do local j=i[1]local k=c[
j]if not k then if d>=j then return true end end end end return false end function getRedStateById(a,b)if not b then
return false end local c=a:getIsFree(b)local d=a:getIsEnoughItems(b)local e=a:getLuckRedPoint(b)return c or d or e end
function updateRedState(a)sendNotification(g.menuConst.NOTE_GOD_ARM_RP_STATE,{key=g.menuConst.GOD_ARM_RECRUIT})end
function getGodArmRaffleRedState(a)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_94)then local b=a:
getRedStateById(GodArmRaffleConst.RAFFLE_GOD_ID)return b else return false end end _B(_M,"onRpNodeRootChange",4124,
"creatRpNode",2)function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_94}end _B(_M,"isFunctionOpen",744)end)_R(
"game/gamedata/GreatSealData",function(...)module(...,seeall("game.gamedata.base.BaseArtifactEquipData"),_PS)
GreatSealItem=_RM"greatSeal.GreatSealItem"_itemClass=GreatSealItem _mapField="greatSealMap"_infoReaderKey=
"greatSealInfoReader"_csMethodConst="CS_GREATSEAL_GETINFO"_toStringName="GreatSealData"_openSwitchNode="NODE_270"
_upgradeMenuNoteKey="NOTE_GREATSEAL_UPGRADE_STATE"_redsGetterMethod="getStatues"_initAttrMapInCtor=true _B(_M,
"parseData",5282)function initGreatSeal(a,b)if a.isInit then return end a:_initArtifactItems()a.isInit=true end function
getGreatSealById(a,b)return a.greatSealMap[b]end _B(_M,"getGreatSealByPos",4016)function getGreatSeals(a)return a.
greatSealMap end function _calculateAttr(a)if a.calculateFlag==true then a.attrMap={}for b,c in pairs(a.greatSealMap)do
if c.isActivate and c.formationPos and c.formationPos>0 then local d={}g.attrUtil:addAttrs(d,c["attrMap"])for e,f in
pairs(d)do g.attrUtil:addAttr(a.attrMap,e,f)end for h,i in pairs(c.gift_attrMap)do g.attrUtil:addAttr(a.attrMap,h,i)end
end end a.calculateFlag=false end end end)_R("game/gamedata/GuideData",function(...)module(...,_SC"BindableData",_PS)
function ctor(a)super.ctor(a)a.hasGuide=false a.is_stat_lock=false end _B(_M,"methodName",13)end)_R(
"game/gamedata/HalidomData",function(...)module(...,_SC"BindableData",_PS)HalidomItem=_RM"halidom.main.item.HalidomItem"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"halidomMap=nil current_id=nil _B(_M,"ctor",950)function methodName(a
)return"halidom.getInfo"end function toString(a)return"HalidomData"end function parseData(a,b)if type(b)=="table"and
next(b)then a.current_id=b["current"]or 1 a:_initHalidom(b["halidomInfo"])a.calculateFlag=true end if not a._bind then g
.mainData.userdata:bindSetter("level",function()local b=g.databaseManager.currentConfigReader:getGemOpenLevel()if g.
mainData.userdata.level==b then a:checkRedPoint()end end,a)g.mainData.halidomIdleData:bindSetter("card_end_time",
function()for b,c in pairs(a.halidomMap or{})do c:reCalculateAttr()end a:setCalculateFlag()a:_calculateAttr()
sendNotification(g.noteConst.HALIDOM_WEEKLY_REFRESH)FormationTipUtil:showFcTip()end,a)a._bind=true end end function
_initHalidom(a,b)a.halidomMap={}local c=g.databaseManager.halidomSysReader:getAllIds()for d,e in ipairs(c)do local f=
HalidomItem:new()local h=g.databaseManager.halidomSysReader:getRowById(e)f:setDBItem(h)a.halidomMap[e]=f end for i,j in
ipairs(b)do a.halidomMap[j.halidomId]:setData(j)end for k,l in pairs(a.halidomMap)do l:freshActiviteUnion()l:
reCalculateAttr()end end function getAllGems(a)local b={}for c,d in pairs(a.halidomMap)do for e,f in pairs(d.
halidom_slot_map or{})do table.insert(b,f)end end return b end function _calculateAttr(a)if(a.calculateFlag==true)then a
.attrMap={}a.system_attrMap={}for b,c in pairs(type(a.halidomMap)=="table"and a.halidomMap or{})do if(c.isActivate)then
g.attrUtil:addAttrs(a.attrMap,c["attrMap"])g.attrUtil:addAttrs(a.attrMap,c["weekly_attrMap"])for d,e in pairs(c[
"gift_attrMap"])do g.attrUtil:addAttr(a.attrMap,d,e)end for f,h in pairs(c["system_attrMap"])do g.attrUtil:addAttr(a.
system_attrMap,f,h)end for i,j in pairs(c["wash_attrMap"])do g.attrUtil:addAttr(a.attrMap,i,j)end end end if g.mainData.
openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_163)then for k,l in ipairs(g.mainData.jobData:getJobHalidomGifts())
do local m=g.databaseManager.halidomSystemGiftReader:getRowById(l)g.attrUtil:addAttrs(a.system_attrMap,m["scale"])end
end for n,o in pairs(type(a.halidomMap)=="table"and a.halidomMap or{})do if(o.isActivate)then local p=o:
getActiviteUnionAddPercent()for q,r in pairs(o["gem_attrMap"])do if p[q]then r=r*(1+o.progress_gem_add/10000+a:
_getSystemAttr(12)/10000+p[q]/10000)else r=r*(1+o.progress_gem_add/10000+a:_getSystemAttr(12)/10000)end g.attrUtil:
addAttr(a.attrMap,q,r)end for s,t in pairs(o["colorGem_attrMap"])do if p[s]then local u=(1+o.progress_colorgem_add/10000
)t=t*u else local v=(1+o.progress_colorgem_add/10000)t=t*v end g.attrUtil:addAttr(a.attrMap,s,t)end end end a.
calculateFlag=false end end function setCalculateFlag(a)a.calculateFlag=true g.mainData.heroFormationData:
clearAllArmInfoHalidomAddAttr()end _B(_M,"getAttr",2767)function _getSystemAttr(a,b)return a.system_attrMap[b]or 0 end
function getSystemAttr(a,b)if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_120)==false)then return 0
end a:_calculateAttr()return a.system_attrMap[b]or 0 end function checkRedPoint(a)sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.NOTE_HALIDOM_UPGRADE_STATE,isShow=a:getRedPoint()})end function
getRedPoint(a)for b,c in pairs(a.halidomMap or{})do if c:checkRedPoint()then return true end end if g.mainData.
openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_264)then if g.mainData.halidomIdleData:getHalidomIdleRp()then return
true end end return false end end)_R("game/gamedata/HalidomIdleData",function(...)module(...,_SC"BindableData",_PS)
SlotDTO=_RM"halidomIdle.dto.SlotDTO"BagItemDTO=_RM"halidomIdle.dto.BagItemDTO"function toString(a)return
"HalidomIdleData"end function ctor(a)super.ctor(a)a.attr_list={}a.book_list={}a.attrMap={}a.slotData={}a.slotChange=
false g.network:regPushCallback(g.netConst.SC_HALIDOMCOLLECTION_PUSH_PAY,function(b)a:payCallback(b)end)g.network:
regPushCallback(g.netConst.SC_HALIDOMCOLLECTION_AUTORECVREWARD,function(b)a:autoRecvReward(b)end)end function
payCallback(a,b)g.mainData.userdata:addVipExp(b.vipExp)local c=function()if a.delay_timer then g.timerManager:
removeTimer(a.delay_timer)a.delay_timer=nil end if b.voucher and b.voucher>0 then g.alertManager:showAlert(lang(
"translate_2672"),function(...)end,lang("friend_18"),nil,lang("ui_2568"),lang("friend_20"),true)return end a.
_weeklyPlandbReader=g.databaseManager.halidomIdleWeeklyPlanReader:getRowById(1)g.rewardManager:addRewardsByFixTb(a.
_weeklyPlandbReader.reward,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a._weeklyPlandbReader.
reward)a.card_end_time=g.timeUtil:getToday0AmTimeStamp(g.timeManager:getServerTime())+a._weeklyPlandbReader.last_time a.
fast_recv=a.fast_recv+a._weeklyPlandbReader.privilege1 end a.delay_timer=g.timerManager:addTimer(0.01,nil,c,1)end
function autoRecvReward(a,b)a.last_recv_time=b["last_recv_time"]a.last_calcu_time=b["last_calcu_time"]a.cur_reward=b[
"remain_reward"]if a.isAutoRecvRewardTips then g.alertSuspend:showAlert(lang("translate_4493"))end end function
methodName(a)return g.netConst.CS_HALIDOMCOLLECTION_GETINFO end function parseData(a,b)if type(b)~="table"then return
end a.data=b a.halidom_list=type(b["halidom_list"])=="table"and b["halidom_list"]or{}a.fast_recv=b["fast_recv"]a.
card_end_time=b["card_end_time"]a.card_daily_reward=b["card_daily_reward"]a.last_recv_time=b["last_recv_time"]a.
cur_reward=b["cur_reward"]a.last_calcu_time=b["last_calcu_time"]for c,d in pairs(a.halidom_list)do a:initSlotData(
tonumber(c),d)end a:push2FixedTimeRefreshData()end _B(_M,"fixedTimeRefreshData",3564)function initSlotData(a,b,c)if not
a.slotData then a.slotData={}end a.slotData[b]={}for d,e in pairs(c)do local f=g.databaseManager.halidomIdleMapReader:
getRowById(d)local h=SlotDTO:new()h:setRecord(f)h:setData(tonumber(e))a.slotData[b][tonumber(d)]=h end end function
getHalidomIdleRp(a)if not a.halidom_list then return false end if a:isGetCardDailyReward()then return true end if a:
isFastRecvNumRp()then return true end if a:isMaxRecvTimeRp()then return true end for b,c in pairs(a.halidom_list)do if a
:IsCanEquippedRpByIndex(tonumber(b))then return true end end return false end function IsCanEquippedRpByIndex(a,b)local
c=g.databaseManager.halidomIdleTabReader:getRowById(b)local d=c["quality"]if not g.mainData.halidomData.halidomMap then
return false end if a:cheakSlotByBookIdIsFull(b)then return false end for e,f in pairs(g.mainData.halidomData.halidomMap
)do local h=f["dbItem"]if f.isActivate and h.quality>=d then local i=BagItemDTO:new()i:setRecord(f)local j=i:isEquipped(
)if not j then return true end end end return false end function cheakSlotByBookIdIsFull(a,b)for c,d in pairs(a.slotData
[b])do if d.slot_id==0 then return false end end return true end function isGetCardDailyReward(a)if a.card_end_time and
a.card_end_time>0 then return not a.card_daily_reward end return false end function isFastRecvNumRp(a)return a.fast_recv
and a.fast_recv>0 end function isMaxRecvTimeRp(a)local b=g.databaseManager.halidomIdleConfigReader:getRowById(1)local c=
g.timeManager:getServerTime()local d=c-a.last_recv_time return d>b.limit_time end function isFunctionOpen(a)local b=g.
databaseManager.halidomIdleConfigReader:getRowById(1)if not b or not b.quality then return false end local c=g.mainData
and g.mainData.halidomData and g.mainData.halidomData.halidomMap or nil for d,e in pairs(type(c)=="table"and c or{})do
if e.isActivate then local f=e["dbItem"]if f.quality>=b.quality then return true end end end return false end function
getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_264}end end)_R("game/gamedata/HeroBookData",function(...)module(...,
_SC"BindableData",_PS)function ctor(a)a.recoIds0={101,102,103,104,105,106,107,108,109,110,111,112,113,114,115,116,117,
121,122,123,124,125,126,153,154,155,156,157,158,159,160,161,162,163,165,166,167,1103,1104,1105,1106,1107,1108,1109,1110,
1111,1112,1113,1114,1115,1116,1117,201,202,203,204,205,206,207,208,209,210,211,212,213,214,215,216,217,220,221,222,223,
224,225,229,251,253,254,255,256,257,258,259,260,261,262,1203,1204,1205,1206,1207,1208,1209,1210,1211,1212,1213,1214,1215
,1216,1217,301,302,303,304,305,306,307,308,309,310,311,312,313,314,315,316,317,320,321,322,323,324,325,326,356,357,359,
360,362,363,364,1303,1304,1305,1306,1307,1308,1309,1310,1311,1312,1313,1314,1315,1316,1317,401,402,403,404,405,406,407,
408,409,410,411,412,413,414,415,417,418,419,420,421,422,424,425,426,454,455,456,457,458,459,460,461,462,463,1403,1404,
1405,1406,1407,1408,1409,1410,1411,1412,1413,1414,1415,1417,1418,2101,2102,2103,2104,2105,2106,2107,2108,2109,2110,2111,
2112,2113,2114,2115,2116,2117,2201,2202,2203,2204,2205,2206,2207,2208,2209,2210,2211,2212,2213,2214,2215,2216,2217,2301,
2302,2303,2304,2305,2306,2307,2308,2309,2310,2311,2312,2313,2314,2315,2316,2317,2401,2402,2403,2404,2405,2406,2407,2408,
2409,2410,2411,2412,2413,2414,2415,2417,2418,2901,2902,2904,3101,3102,3103,3104,3105,3106,3107,3108,3109,3110,3111,3112,
3113,3114,3115,3116,3117,3201,3202,3203,3204,3205,3206,3207,3208,3209,3210,3211,3212,3213,3214,3215,3216,3217,3301,3302,
3303,3304,3305,3306,3307,3308,3309,3310,3311,3312,3313,3314,3315,3316,3317,3401,3402,3403,3404,3405,3406,3407,3408,3409,
3410,3411,3412,3413,3414,3415,3417,3418,3901,3902,3904,4101,4102,4103,4104,4105,4106,4107,4108,4109,4110,4111,4112,4113,
4114,4115,4116,4117,4201,4202,4203,4204,4205,4206,4207,4208,4209,4210,4211,4212,4213,4214,4215,4216,4217,4301,4302,4303,
4304,4305,4306,4307,4308,4309,4310,4311,4312,4313,4314,4315,4316,4317,4401,4402,4403,4404,4405,4406,4407,4408,4409,4410,
4411,4412,4413,4414,4415,4417,4418,4901,4902,4904,}end function getRecoIds(a)if a.recoIds then return a.recoIds end a.
recoIds=a.recoIds0 local b=g.databaseManager.heroReader:getAllIds()for c,d in pairs(b)do if d>8000 then local e=g.
databaseManager.heroReader:getRowById(d)if e.hero_ironGold_open==1 then table.insert(a.recoIds,d)end elseif d>7000 then
local f=g.databaseManager.heroReader:getRowById(d)if f.hero_gildGold_open==1 then table.insert(a.recoIds,d)end elseif d>
6000 then local h=g.databaseManager.heroReader:getRowById(d)if h.hero_trayGold_open==1 then table.insert(a.recoIds,d)end
elseif d>5000 then local i=g.databaseManager.heroReader:getRowById(d)if i.hero_colorGold_open==1 then table.insert(a.
recoIds,d)end end end return a.recoIds end end)_R("game/gamedata/HeroDressData",function(...)module(...,_SC
"BindableData",_PS)FormationTipUtil=_RM"heroFormation.FormationTipUtil"dressMap=nil _heroDressData=nil _suitData=nil
attrMap=nil outputMap=nil giftMap=nil _B(_M,"ctor",4755,"parseData",5755)local _hddCtor=ctor function ctor(a,...)_hddCtor(a,...)a.dressMap={}a.dress_new={}a._heroDressData={}a._suitData={}a.point=0 a:regPush()end function regPush(a)if a._isInitPush then return end a._isInitPush=true local b=function(b)a.dressMap=a.dressMap or{}a.dress_new=a.dress_new or{}for c,d in pairs(b)do d=tonumber(d)if d then if(a.dressMap[d])then local e=g.databaseManager.heroDressReader:getRowById(d)if e and e["recycle_res"]then g.rewardManager:addRewardsByFixTb(e["recycle_res"],false)end g.alertSuspend:showAlert(lang("translate_1168"))else a.dressMap[d]=true a.dress_new[d]=true if g.databaseManager.heroDressBookReader:checkHasId(d)then local f=g.databaseManager.heroDressBookReader:getRowById(d)a.point=(a.point or 0)+f.point end a:onGetHeroDress(d)AudioEngine.playEffectByID(428)end end end end g.network:ins():regPushCallback("re.dresshero.addDress",b,true)end function toString(a)return"HeroDressData"end _B(_M,"initBookData",8329,"_calculateAttr",8012)function _addHeroDressBookBonus(a,b)if not a._heroDressData or not a._heroDressData[b]then return end local c=a._heroDressData[b].bookId
local d=g.databaseManager.heroDressReader:getRowById(b)local e=d.is_heroStory==1 local f=e and g.databaseManager.
heroStoryDressBookReader or g.databaseManager.heroDressBookReader local h=f:getRowById(c)local i=e and h[
"heroStory_dress_tid"]or h["heroDress_tid"]local j=0 local k={}local l={}local m={}for n,o in ipairs(i)do local p=a.
_heroDressData[o].isHave if(p)then j=j+1 end if(b==o)and(not e)then a:_addAttrs(h["attr"..n],k)a:_addAttrs(h["attr"..n],
a.attrMap)end end if(j==#i)then a:_addAttrs(h[e and"book_attr"or"suit_attr"],k)if e then a:_addAttrs(h["book_attr"],a.
dressStoryMap)else a:_addAttrs(h["suit_attr"],a.attrMap)end if not e then local q=f:getOutputData(c)a:_addOutputs(q,a.
outputMap)for r,s in ipairs(q)do table.insert(m,string.format("%s +%d%%",g.bookBonusConst.OUTPUT_NAME[s[1]],s[2]/100))
end end end local t={}for u,v in pairs(k)do table.insert(t,{u,v})end local w=#a.giftMap a:updateGiftMap()local x local y
if#a.giftMap>w and(not e)then local z=a.giftMap[#a.giftMap]local A=g.databaseManager.herogiftReader:getRowById(z)local B
=g.databaseManager.heroDressBookPointReader:getRowById(#a.giftMap)y=string.format(lang("translate_2462"),B.point_need)x=
A.attri_ids end local C={bookList=t,extraList=m,bookName=h["name"],title=e and"public_word_diancangtujianjihuo"or
"public_word_huanxingtujianjihuo",bookList2=x,bookName2=y}g.tipsManager:showAttributeChangeTips(C)g.mainData.
heroFormationData:updateState()FormationTipUtil:showFcTip()end _B(_M,"_addAttrs",4582,"_addAttr",2891)function
getAttrStory(a,b,c)return a.dressStoryMap[b]or 0 end _B(_M,"getAttr",1045,"_addOutputs",4583,"_addOutput",2891,
"getOutput",1048)function onGetHeroDress(a,b)if a._heroDressData[b]and not a._heroDressData[b].isHave then a.
_heroDressData[b].isHave=true a:_addHeroDressBookBonus(b)end end _B(_M,"updateGiftMap",7845)end)_R(
"game/gamedata/HeroFormationData",function(...)module(...,_SC"BindableData",_PS)FormationTipUtil=_RM
"heroFormation.FormationTipUtil"ArmInfo=_RS"hero.ArmInfo"BingFuInfo=_RS"hero.BingFuInfo"BingShuInfo=_RS
"hero.BingShuInfo"JobSkillInfo=_RS"hero.JobSkillInfo"SpiritInfo=_RS"hero.SpiritInfo"YanWuInfo=_RS"hero.YanWuInfo"
CounsellorInfo=_RS"hero.CounsellorInfo"BrochureInfo=_RS"hero.BrochureInfo"SoulSkillInfo=_RS"hero.SoulSkillInfo"
MasterInfo=_RS"hero.MasterInfo"HeroConst=_RC"HeroConst"RpNode=_RS"redPoint.RpNode"AttrCalculateUtil=_RM
"heroFormation.AttrCalculateUtil"HeroUtil=_RM"hero.HeroUtil"FormationUtil=_RM"heroFormation.FormationUtil"AttrConst=_RC
"AttrConst"HeroUnionEncourageInfo=_RM"heroUnion.HeroUnionEncourageInfo"FormationBookInfo=_RS"hero.FormationBookInfo"
MoraleCalculateData=_RM"heroFormation.MoraleCalculateData"SoulStoneInfo=_RS"hero.SoulStoneInfo"SoulJadeInfo=_RS
"hero.SoulJadeInfo"HeroSkinInfo=_RS"hero.HeroSkinInfo"arming=nil spirit=nil yanWu=nil soulSkill=nil position={}partner={}buddy={} unionMap=nil armUnionMap=nil htidMap_pos=nil htidMap_partner=nil union_need_hero_map=nil union_need_arm_map=nil
need_awake_map=nil attrList_giftAddAll=nil function toString(a)return"HeroFormationData"end _B(_M,"methodName",308,
"ctor",2418)function _bagChangeHandler(a,b)if type(b)~="table"or type(b.data)~="table"then return end b=b.data.send_data or{}if type(b.changeBagTypes)~="table"then return end local c=nil for d,e in pairs(b.changeBagTypes)do if d
==g.bagConsts.BAG_GOD_ANIMAL then c=e break end end for f,h in pairs(b.changeBagTypes)do if f==g.bagConsts.
BAG_TOP_ANIMAL then a:clearTopAnimalRedP()sendNotification(g.noteConst.FORMATION_TOPANIMAL_CHG_OK)break end end if a.
godAnimalData and next(a.godAnimalData)and c then local i={}for j,k in pairs(a.godAnimalData)do if c.add then local l=k.
unionInfo:updateUnionState()k:_calculateUnionAttr()g.util:mergeTable(i,l)elseif c.remove then k.unionInfo:
updateUnionState()k:_calculateUnionAttr()elseif c.change then local m=k.unionInfo:updateUnionState()k:
_calculateUnionAttr()end end if next(i)then g.tipsManager:showAttributeChangeTips({["union"]=i,["gap"]=-50})end
FormationTipUtil:showFcTip()end end function parseData(a,b)a["arming"]={}a["spirit"]={}a["yanWu"]={}a["counsellor"]={}a[
"brochure"]={}a["soulSkill"]={}a["soulStone"]={}a["position"]=toarray(b["position"])a["partner"]=toarray(b["partner"])a[
"buddy"]=toarray(b["buddy"]or{})a["buddyLevelInfo"]=toarray(b["buddyLevelInfo"]or{})a["godAnimal"]=toarray(b["godanimal"
])a["topAnimal"]=toarray(b["topanimal"])a["bingfu"]={}a["bingShu"]={}a["jobSkill"]={}a["soulPowerGift"]=toarray(b[
"soulPowerGift"]or{})a["soulPower"]=b["soulPower"]or 0 a["soulJadeQi"]=b["soulJadeQi"]or 0 a["soulJade"]={}a[
"soulJadeQiGift"]=toarray(b["soulJadeQiGift"]or{})a["soulJadeQi"]=b["soulJadeQi"]or 0 a["attrSkins"]={}local c={}for d=1
,6 do c[d]={{},{},{},{},{},{}}end b["spirit"]=b["spirit"]or c local e={}for f=1,6 do e[f]={{},{},{},{}}end b["yanWu"]=b[
"yanWu"]or e g.mainData.herosData:parseData(b["allHeros"])g.mainData.jointSkillData:parseData(b["jointSkill"])a:
initMasterInfo()a:initArming(toarray(b["arming"]))a:initSpirit(toarray(b["spirit"]))a:initYanWu(toarray(b["yanWu"]))a:
initBrochure(b["brochure"])a:initSoulSkill(b["soulSkill"])a:initBingFu(b["bingfu"])a:initBingShu(b["bingshu"])a:
initJobSkill(b["jobSkill"])a:initCounsellor(toarray(b["arrCounsellor"]))a:initSoulStone(b["soulStone"])a:initSoulJade(b[
"soulJade"])a:initHeroSkin(b["attrSkins"])a:updateUnionMap()for h,i in pairs(a["position"]or{})do if i and i~=0 then
local j=g.mainData.herosData:getHeroInfo(i)if j then j:bindFormationPos(h)end end end for k,l in pairs(a["partner"])do
if(l~=0)then local m=g.mainData.herosData:getHeroInfo(l)m:bindPartnerPos(k)end end for n,o in pairs(a["buddy"]or{})do if
(o~=0)then local p=g.mainData.herosData:getHeroInfo(o)p:bindBuddyPos(n)end end a["protection"]={}a[
"protection_godanimal"]={}a["protection_unionMap"]={}a:initProtectionData(toarray(b["protection"]or{}))a.
heroUnionEncourageInfo=HeroUnionEncourageInfo:new()a.heroUnionEncourageInfo:init(b["morePowerOpenCount"])a.
formationBookInfo=FormationBookInfo:new()a.formationBookInfo:init(b["formationBook"])a:calculateAttrGiftAddAll()a:
calculateArmAttrGiftAddAll()a:calculateSpiritAttrGiftAddAll()a:calculateYanWuAttrGiftAddAll()a:
calculateSkinAttrGiftAddAll()a:initBuddyRecordList()a:initGodAnimalData()a:initTopAnimalData()a:creatRpNode()g.mainData.
herosData:checkRedPoint()a:push2FixedTimeRefreshData()end _B(_M,"fixedTimeRefreshData",2489,"initBrochure",6687,
"initSoulSkill",6763)function initHeroSkin(a,b)b=toarray(b)g.util.dump(b,"initHeroSkin====")for c=1,6 do local d=(b[c]
and{b[c].skin_id}or{0})[1]local e=HeroSkinInfo:new()e:init(d,c)a["attrSkins"][c]=e end end _B(_M,"initBingShu",5572,
"initJobSkill",5573)function initBingFu(a,b)for c=1,6 do local d=BingFuInfo:new()d:init(0,c)a["bingfu"][c]=d end for e,f
in pairs(type(b)=="table"and b or{})do local g=tonumber(e)local h=tonumber(f)a["bingfu"][g]:init(h,g)end end _B(_M,
"initMasterInfo",1877,"initCounsellor",4716,"initYanWu",4510,"initSpirit",4509,"initSoulJade",6688,"initSoulStone",6689,
"spiritBookSetCalculateFlag",2222,"initArming",4945,"setEncourageInfoCalculateFlag",526,"getEncourageAttr",1047,
"initBuddyRecordList",5022,"initGodAnimalData",7583)function initTopAnimalData(a)if a["topAnimal"]then a.topAnimalData={
}for b,c in pairs(a["topAnimal"])do a.topAnimalData[b]=g.itemFactory:creatItem(c)a.topAnimalData[b].isNew=false a.
topAnimalData[b]:bindFormation(true)a.topAnimalData[b]:unbindFormation()a.topAnimalData[b]:bindFormation()a.
topAnimalData[b]:setIndex(b)end end end function getBuddyLevel(a,b)return a.buddyLevelInfo[b]or 0 end _B(_M,
"setBuddyLevel",2047,"getHaveDownProtecionChange",7413,"getGodAnimalData",82,"setGodAnimalData",8308)function
clearGodAnimalRedP(a)a.rpNode_godAnimal:clearState()end function getTopAnimalData(a)return a.topAnimalData end function
setTopAnimalData(a,b,c)a.topAnimalData[c]=b a.rpNode_topAnimal:clearState()end function clearTopAnimalRedP(a)a.
rpNode_topAnimal:clearState()end function clearCounsellorRedP(a)a.rpNode_counsellor:clearState()end function
getAllGodAnimals(a)local b={}for c,d in pairs(a.godAnimalData or{})do table.insert(b,d)end for e,f in pairs(a[
"protection_godanimal"]or{})do table.insert(b,f)end return b end function getGodAnimalAddAttr(a,b)if a.godAnimalData and
next(a.godAnimalData)then local c=0 for d,e in pairs(a.godAnimalData)do local f=e local h=f.real_progressAttrMap local i
=f.giftAttrMap local j=f.attrRate local k=1+g.mainData.halidomData:getSystemAttr(10)/10000 local l=a:
getRedGoldAttrProtectionAddall(f,b)c=c+l+(h[b]or 0)*k+(i[b]or 0)+f:getAttr(b)*j*k end return c else return 0 end end
function getAllTopAnimals(a)local b={}for c,d in pairs(type(a.topAnimalData)=="table"and a.topAnimalData or{})do table.
insert(b,d)end return b end function getTopAnimalAddAttr(a,b)if a.topAnimalData and next(a.topAnimalData)then local c=0
for d,e in pairs(a.topAnimalData)do local f=e local g={}local h=f.giftAttrMap local i=f.attrRate local j=1 local k=0 c=c
+k+(g[b]or 0)*j+(h[b]or 0)+f:getAttr(b)*i*j end return c else return 0 end end _B(_M,"getCounsellorInfoAddAttr",5120)
function getCounsellorInfo(a,b)return a.counsellor[b]end _B(_M,"setCounsellor",5876)function
clearAllArmInfoHalidomAddAttr(a)for b,c in ipairs(a["spirit"]or{})do c:setCalculateFlag()end for d,e in ipairs(a[
"arming"]or{})do e:setCalculateFlag()end if a.formationBookInfo then a.formationBookInfo:clearHalidomAddAttr()end for f,
h in ipairs(a["brochure"]or{})do h:setCalculateFlag()end for i,j in pairs(a["position"]or{})do local k=g.mainData.
herosData:getHeroInfo(j)if(k)then if(k.starInfo)then k.starInfo:setCalculateFlag()end if(k.heroAttrInfo)then k.
heroAttrInfo:setCalculateFlag()end end end for l,m in pairs(a["buddy"]or{})do local n=g.mainData.herosData:getHeroInfo(m
)if(n)then if(n.starInfo)then n.starInfo:setCalculateFlag()end if(n.heroAttrInfo)then n.heroAttrInfo:setCalculateFlag()
end end end end function calculateAttrPetGiftAddAll(a)a.attr_petGiftAddAll={}for b,c in ipairs(a["arming"]or{})do local
d=c["armingDetail"][tostring(8)]if(d)then for e,f in pairs(d["all_attrMap"])do local g=a.attr_petGiftAddAll[e]or 0 a.
attr_petGiftAddAll[e]=g+f end end end end _B(_M,"getAttrPetGiftAddAll",3250)function setAttrPetGiftAddAllCalculateFlag(a
)a.attr_petGiftAddAll=nil end _B(_M,"calculateAttrBrochureGiftAddAll",5686)function
setAttrBrochureGiftAddAllCalculateFlag(a)a.attr_brochureGiftAddAll=nil end _B(_M,"getAttrBrochureGiftAddAll",2265)
function calculateAttrSoulSkillGiftAddAll(a)a.attr_soulSkillGiftAddAll={}for b,c in pairs(a.soulSkill)do if c then for d
,e in pairs(c:getAttrAllMap())do local f=a.attr_soulSkillGiftAddAll[d]or 0 a.attr_soulSkillGiftAddAll[d]=f+e end end end
end function setAttrSoulSkillGiftAddAllCalculateFlag(a)a.attr_soulSkillGiftAddAll=nil end function
getAttrSoulSkillGiftAddAll(a,b)if(a.attr_soulSkillGiftAddAll==nil)then a:calculateAttrSoulSkillGiftAddAll()end return a.
attr_soulSkillGiftAddAll[b]or 0 end function calculateAttrBuddyAddAll(a)a.attrList_buddyAddAll={}a.buddy_attr_map={}for
b,c in ipairs(a.buddyRecordList)do local d=c["id"]local e=a.buddy[d]local f=a:getBuddyLevel(d)local h={}g.attrUtil:
addAttrs(h,c["attr_plus_pencent"])for i=1,f do local j=g.databaseManager.buddyUpgradeReader:getRowById(c[
"buddy_upgrade_consume"][i])g.attrUtil:addAttrs(h,j["attr_plus_pencent"])end a.buddy_attr_map[d]={}local k=function(a,b)
return a.heroAttrInfo.gold_attrs_map[b]or 0 end local l=function(a,b)return a.heroAttrInfo.darkGold_attrs_map[b]or 0 end
local m=function(a,b)return a.heroAttrInfo.purpleGold_attrs_map[b]or 0 end local n=function(a,b)return a.heroAttrInfo.
colorGold_attrs_map[b]or 0 end if(e and e~=0)then local o=g.mainData.herosData:getHeroInfo(e)local p=g.mainData.
heroTitleData:getEquipAttrTb(o.record.prototype)for q,r in pairs(h)do r=r/10000 local s=a:getHeroBaseAttr(q,o,p)local t=
AttrConst.per_add_map[q]local u=1 if(t)then u=a:getHeroBaseAttr(t,o,p)/10000+1 end local v=AttrConst.per_final_map[q]
local w=0 local x=0 local y=0 local z=0 if(v)then w=k(o,v)x=l(o,v)y=m(o,v)z=0 end local A=(s*u+w+x+y+z)*r a.
attrList_buddyAddAll[q]=(a.attrList_buddyAddAll[q]or 0)+A a.buddy_attr_map[d][q]=(a.buddy_attr_map[d][q]or 0)+A local B=
AttrConst.percent_final_map[q]if(v)then local C=(a:getHeroBaseAttr(v,o,p)-w-x-y-z)*r if B then local D=o.heroAttrInfo.
attrMap[B]or 0 D=0 C=C*(1+D/10000)end a.attrList_buddyAddAll[v]=(a.attrList_buddyAddAll[v]or 0)+C a.buddy_attr_map[d][v]
=(a.buddy_attr_map[d][v]or 0)+C end end end end end _B(_M,"getHeroBaseAttr",2799,"getBuddyAttrMap",2267,
"getAttrBuddyAddAll",2264,"setAttrBuddyAddAllCalculateFlag",797)function setAttrProtectionCalculateFlag(a)a.
attr_protection_addall=nil end _B(_M,"getAttrProtectionAddall",3251,"getAttrProtectionAddallMap",2266,
"calculateAttrProtectionAddall",8179,"getRedGoldAttrProtectionAddall",8300,"getGoldAttrProtectionAddall",5440,
"getDarkGoldAttrProtectionAddAll",4412,"getPurpleGoldAttrProtectionAddAll",4413,"getColorGoldAttrProtectionAddAll",3140,
"getTrayGoldAttrProtectionAddAll",3141,"_addAttrGiftAddAll",6712)function calculateAttrGiftAddAll(a)a.
attrList_giftAddAll={}local b=a:getAllHeroInfo()for c,d in ipairs(b)do for e,f in ipairsByKey(d["heroAttrInfo"][
"giftMap"])do if(d["evolve_level"]>=e)then a:_addAttrGiftAddAll(f)end end for h,i in ipairsByKey(d["heroAttrInfo"][
"awake_giftMap"])do if(d["awake_rank"]>=h)then a:_addAttrGiftAddAll(i)end end for j,k in ipairsByKey(d["heroAttrInfo"][
"gold_giftMap"])do if(d["gold_rank"]>=j)then a:_addAttrGiftAddAll(k)end end for l,m in ipairsByKey(d["heroAttrInfo"][
"darkGold_giftMap"])do local n=g.databaseManager.herogiftReader:getRowById(m)if(d["darkGold_rank"]>=l and n.replace_gift
==nil)then a:_addAttrGiftAddAll(m)end end for o,p in ipairsByKey(d["heroAttrInfo"]["purpleGold_giftMap"])do local q=g.
databaseManager.herogiftReader:getRowById(p)if(d["purpleGold_rank"]>=o and q.replace_gift==nil)then a:
_addAttrGiftAddAll(p)end end for r,s in ipairsByKey(d["heroAttrInfo"]["colorGold_giftMap"])do local t=g.databaseManager.
herogiftReader:getRowById(s)a:_addAttrGiftAddAll(s)end for u,v in ipairsByKey(d["heroAttrInfo"]["trayGold_giftMap"])do
local w=g.databaseManager.herogiftReader:getRowById(v)a:_addAttrGiftAddAll(v)end for x,y in ipairsByKey(d["heroAttrInfo"
]["gildGold_giftMap"])do local z=g.databaseManager.herogiftReader:getRowById(y)a:_addAttrGiftAddAll(y)end for A,B in
ipairsByKey(d["heroAttrInfo"]["ironGold_giftMap"])do local C=g.databaseManager.herogiftReader:getRowById(B)a:
_addAttrGiftAddAll(B)end for D,E in ipairsByKey(d["heroAttrInfo"]["upgrade_giftMap"])do if(d["upgrade_level"]>=D)then a:
_addAttrGiftAddAll(E)end end for F,G in ipairsByKey(d["heroAttrInfo"]["pill_giftMap"])do if(d["pill_rank"]>=F)then a:
_addAttrGiftAddAll(G)end end local H=g.mainData.jointSkillData:getJointSkillItem(d.htid)if H then for I,J in
ipairsByKey(H["giftMap_progress"])do if(H["progress_rank"]>=I)then a:_addAttrGiftAddAll(J)end end end end end function
calculateSkinAttrGiftAddAll(a)a.skin_attrList_giftAddAll={}local b=a:getAllHeroSkin()for c,d in ipairs(b)do for e,f in
pairs(d.gift_attrMap)do table.insert(a.skin_attrList_giftAddAll,f)end end end function calculateSpiritAttrGiftAddAll(a)a
.spirit_attrList_giftAddAll={}local function b(b)local c=g.databaseManager.herogiftReader:getRowById(b)if(c[
"add_all_attri_type"]and c["add_all_attri"])then local d={}for e,f in ipairs(c["add_all_attri"])do d[f[1]]=f[2]end local
h={["type"]=c["add_all_attri_type"],["attrs"]=d}table.insert(a.spirit_attrList_giftAddAll,h)end end local c=a:
getAllSpirits()for d,e in ipairs(c)do if e.gold_rank>=g.mainData.userdata.currentConfig["spirit_gold_num"]then b(e.
dbItem.gold_gift)end if e.darkGold_rank>=g.mainData.userdata.currentConfig["spirit_darkgold_num"]then b(e.dbItem.
darkgold_gift)end if e.purpleGold_rank>=g.mainData.userdata.currentConfig["spirit_purpleGold_num"]then b(e.dbItem.
purpleGold_gift)end end end _B(_M,"calculateYanWuAttrGiftAddAll",7793)function calculateArmAttrGiftAddAll(a)a.
arm_attrList_giftAddAll={}local b=function(b,c,d)for e,f in ipairs(b)do for h,i in ipairsByKey(f[c])do if(f[d]>=h)then
local j=g.databaseManager.herogiftReader:getRowById(i)if(j["add_all_attri_type"]and j["add_all_attri"])then local k={}
for l,m in ipairs(j["add_all_attri"])do k[m[1]]=m[2]end local n={["type"]=j["add_all_attri_type"],["attrs"]=k}table.
insert(a.arm_attrList_giftAddAll,n)end end end end end local c=function(b)for c,d in ipairs(b)do for e,f in ipairsByKey(
d.giftMap_gold)do if(d.gold_rank>=e)then local h=g.databaseManager.herogiftReader:getRowById(f)if(h["add_all_attri_type"
]and h["add_all_attri"])then local i={}for j,k in ipairs(h["add_all_attri"])do i[k[1]]=k[2]end local l={["type"]=h[
"add_all_attri_type"],["attrs"]=i}table.insert(a.arm_attrList_giftAddAll,l)end end end end end local d=function(b)for c,
d in ipairs(b)do for e,f in ipairsByKey(d.giftMap_darkGold)do if(d.darkGold_rank>=e)then local h=g.databaseManager.
herogiftReader:getRowById(f)if(h["add_all_attri_type"]and h["add_all_attri"])then local i={}for j,k in ipairs(h[
"add_all_attri"])do i[k[1]]=k[2]end local l={["type"]=h["add_all_attri_type"],["attrs"]=i}table.insert(a.
arm_attrList_giftAddAll,l)end end end end end local e=a:getAllAwakes()for f,h in ipairs(e)do for i,j in ipairsByKey(h.
giftMap_advanced)do if(h.progress_level>=i)then local k=g.databaseManager.herogiftReader:getRowById(j)if(k[
"add_all_attri_type"]and k["add_all_attri"])then local l={}for m,n in ipairs(k["add_all_attri"])do l[n[1]]=n[2]end local
o={["type"]=k["add_all_attri_type"],["attrs"]=l}table.insert(a.arm_attrList_giftAddAll,o)end end end end local p=
function(b)for c,d in ipairs(b)do for e,f in ipairsByKey(d.giftMap_purpleGold)do if(d.purpleGold_rank>=e)then local h=g.
databaseManager.herogiftReader:getRowById(f)if(h["add_all_attri_type"]and h["add_all_attri"])then local i={}for j,k in
ipairs(h["add_all_attri"])do i[k[1]]=k[2]end local l={["type"]=h["add_all_attri_type"],["attrs"]=i}table.insert(a.
arm_attrList_giftAddAll,l)end end end end end local q=function(b)for c,d in ipairs(b)do for e,f in ipairsByKey(d.
giftMap_colorGold)do local h=g.databaseManager.herogiftReader:getRowById(f)if(h["add_all_attri_type"]and h[
"add_all_attri"])then local i={}for j,k in ipairs(h["add_all_attri"])do i[k[1]]=k[2]end local l={["type"]=h[
"add_all_attri_type"],["attrs"]=i}table.insert(a.arm_attrList_giftAddAll,l)end end end end local r=function(b)for c,d in
ipairs(b)do for e,f in ipairsByKey(d.giftMap_trayGold)do local h=g.databaseManager.herogiftReader:getRowById(f)if(h[
"add_all_attri_type"]and h["add_all_attri"])then local i={}for j,k in ipairs(h["add_all_attri"])do i[k[1]]=k[2]end local
l={["type"]=h["add_all_attri_type"],["attrs"]=i}table.insert(a.arm_attrList_giftAddAll,l)end end end end local s=
function(b)for c,d in ipairs(b)do for e,f in ipairsByKey(d.giftMap_gildGold)do local h=g.databaseManager.herogiftReader:
getRowById(f)if(h["add_all_attri_type"]and h["add_all_attri"])then local i={}for j,k in ipairs(h["add_all_attri"])do i[k
[1]]=k[2]end local l={["type"]=h["add_all_attri_type"],["attrs"]=i}table.insert(a.arm_attrList_giftAddAll,l)end end end
end local t=function(b)for c,d in ipairs(b)do for e,f in ipairsByKey(d.giftMap_ironGold)do local h=g.databaseManager.
herogiftReader:getRowById(f)if(h["add_all_attri_type"]and h["add_all_attri"])then local i={}for j,k in ipairs(h[
"add_all_attri"])do i[k[1]]=k[2]end local l={["type"]=h["add_all_attri_type"],["attrs"]=i}table.insert(a.
arm_attrList_giftAddAll,l)end end end end c(e)d(e)p(e)q(e)r(e)s(e)t(e)local u=a:getAllTreasures()c(u)d(u)p(u)q(u)r(u)s(u
)local v=a:getAllArms()c(v)d(v)p(v)q(v)r(v)s(v)b(v,"giftMap_star","star_rank")local w=a:getAllGodArms()b(w,"giftMap_red"
,"godArm_red_rank")b(w,"giftMap_gold","godArm_gold_rank")d(w)p(w)q(w)r(w)s(w)local x=a:getAllPets()c(x)d(x)p(x)q(x)r(x)
s(x)local y=a:getAllBingFus()b(y,"giftMap_progress","progress_level")local z=function(b,c,d)for e,f in pairs(b)do local
h=-1 for i,j in ipairsByKey(f[c])do if(f[d]>=i and i>h)then h=i end end local k=f[c][h]if k then local l=g.
databaseManager.herogiftReader:getRowById(k)if(l["add_all_attri_type"]and l["add_all_attri"])then local m={}for n,o in
ipairs(l["add_all_attri"])do m[o[1]]=o[2]end local p={["type"]=l["add_all_attri_type"],["attrs"]=m}table.insert(a.
arm_attrList_giftAddAll,p)end end end end local A=a:getAllBingShus()b(A,"giftMap_progress2","progress_rank")local B=a:
getAllJobSkills()b(B,"giftMap_reinforce","reinforce_level")end _B(_M,"getArmGoldAttrAddAll",3237,
"getArmDarkGoldAttrAddAll",3236,"getArmPurpleGoldAttrAddAll",3239,"getArmPurpleGoldSuitAttrAddAll",3238,
"getArmColorGoldAttrAddAll",3235,"getArmTrayGoldAttrAddAll",3240)function getArmGildGoldAttrAddAll(a,b)if(a.
attr_ArmGildGold_addall==nil)then a:calculateArmGildGoldAttrAddAll()end return a.attr_ArmGildGold_addall[b]or 0 end
function getArmIronGoldAttrAddAll(a,b)if(a.attr_ArmIronGold_addall==nil)then a:calculateArmIronGoldAttrAddAll()end
return a.attr_ArmIronGold_addall[b]or 0 end _B(_M,"getBingShuProgressAttrAddAll",3241,"getFurnaceAttrAddAll",3242,
"getSoulStoneAttrAddAll",3253,"getSoulJadeAttrAddAll",3252)function calculateArmGoldAttrAddAll(a)a.attr_ArmGold_addall={
}for b,c in ipairs(a["arming"]or{})do local d=c:getGoldAttrAllMap()for e,f in pairs(d)do a.attr_ArmGold_addall[e]=(a.
attr_ArmGold_addall[e]or 0)+f end end end function calculateArmDarkGoldAttrAddAll(a)a.attr_ArmDarkGold_addall={}for b,c
in ipairs(a["arming"]or{})do local d=c:getDarkGoldAttrAllMap()for e,f in pairs(d)do a.attr_ArmDarkGold_addall[e]=(a.
attr_ArmDarkGold_addall[e]or 0)+f end end end function calculateArmPurpleGoldAttrAddAll(a)a.attr_ArmPurpleGold_addall={}
for b,c in ipairs(a["arming"]or{})do local d=c:getPurpleGoldAttrAllMap()for e,f in pairs(d)do a.
attr_ArmPurpleGold_addall[e]=(a.attr_ArmPurpleGold_addall[e]or 0)+f end end end function
calculateArmPurpleGoldSuitAttrAddAll(a)a.attr_ArmPurpleGoldSuit_addall={}for b,c in ipairs(a["arming"]or{})do local d=c:
getPurpleGoldSuitAttrAllMap()for e,f in pairs(d)do a.attr_ArmPurpleGoldSuit_addall[e]=(a.attr_ArmPurpleGoldSuit_addall[e
]or 0)+f end end end function calculateArmColorGoldAttrAddAll(a)a.attr_ArmColorGold_addall={}for b,c in ipairs(a[
"arming"]or{})do local d=c:getColorGoldAttrAllMap()for e,f in pairs(d)do a.attr_ArmColorGold_addall[e]=(a.
attr_ArmColorGold_addall[e]or 0)+f end end end function calculateArmTrayGoldAttrAddAll(a)a.attr_ArmTrayGold_addall={}for
b,c in ipairs(a["arming"]or{})do local d=c:getTrayGoldAttrAllMap()for e,f in pairs(d)do a.attr_ArmTrayGold_addall[e]=(a.
attr_ArmTrayGold_addall[e]or 0)+f end end end function calculateArmGildGoldAttrAddAll(a)a.attr_ArmGildGold_addall={}for
b,c in ipairs(a["arming"]or{})do local d=c:getGildGoldAttrAllMap()for e,f in pairs(d)do a.attr_ArmGildGold_addall[e]=(a.
attr_ArmGildGold_addall[e]or 0)+f end end end function calculateArmIronGoldAttrAddAll(a)a.attr_ArmIronGold_addall={}for
b,c in ipairs(a["arming"]or{})do local d=c:getIronGoldAttrAllMap()for e,f in pairs(d)do a.attr_ArmIronGold_addall[e]=(a.
attr_ArmIronGold_addall[e]or 0)+f end end end _B(_M,"calculateBingShuProgressAttrAddAll",6052)function
calculateFurnaceAttrAddAll(a)a.attr_Furnace_addall={}for b,c in pairs(g.mainData.furnaceData.furnaceMap)do for d,e in
pairs(c.attrMap)do a.attr_Furnace_addall[d]=(a.attr_Furnace_addall[d]or 0)+e end for f,h in pairs(c.attrSuperMap)do a.
attr_Furnace_addall[f]=(a.attr_Furnace_addall[f]or 0)+h end end end _B(_M,"calculateSoulStoneAttrAddAll",6743,
"_getCalculateAttrSoulPowGift",7407,"calculateSoulJadeAttrAddAll",6742,"_getCalculateAttrSoulJadePowGift",7406)function
clearBingShuProgressAttrAddAll(a)a.attr_BingShuProgress_addall=nil end function clearArmGoldAttrAddAll(a)a.
attr_ArmGold_addall=nil end function clearArmDarkGoldAttrAddAll(a)a.attr_ArmDarkGold_addall=nil end function
clearArmPurpleGoldAttrAddAll(a)a.attr_ArmPurpleGold_addall=nil end function clearArmColorGoldAttrAddAll(a)a.
attr_ArmColorGold_addall=nil end function clearArmTrayGoldAttrAddAll(a)a.attr_ArmTrayGold_addall=nil end function
clearArmGildGoldAttrAddAll(a)a.attr_ArmGildGold_addall=nil end function clearArmIronGoldAttrAddAll(a)a.
attr_ArmIronGold_addall=nil end _B(_M,"clearArmPurpleGoldSuitAttrAddAll",113,"clearArmColorGoldSuitAttrAddAll",112)
function clearArmTrayGoldSuitAttrAddAll(a)a.attr_ArmTrayGoldSuit_addall=nil end function clearFurnaceAttrAddAll(a)a.
attr_Furnace_addall=nil end function clearSoulStoneAttrAddAll(a)a.attr_soulStone_addall=nil end function
clearSoulJadeAttrAddAll(a)a.attr_soulJade_addall=nil end _B(_M,"getHeroGoldAttrAddAll",3247,"getHeroDarkGoldAttrAddAll",
3245,"getHeroAuraAttrAddAll",3243,"getHeroPurpleGoldAttrAddAll",3248,"getHeroColorGoldAttrAddAll",3244,
"getHeroTrayGoldAttrAddAll",3249,"getHeroGildGoldAttrAddAll",3246)function getHeroIronGoldAttrAddAll(a,b)if(a.
attr_heroIronGold_addall==nil)then a:calculateHeroIronGoldAttrAddAll()end return a.attr_heroIronGold_addall[b]or 0 end
_B(_M,"calculateHeroGoldAttrAddAll",5839,"calculateHeroDarkGoldAttrAddAll",5837,"calculateHeroAuraAttrAddAll",5835,
"calculateHeroPurpleGoldAttrAddAll",5840,"calculateHeroColorGoldAttrAddAll",5836,"calculateHeroTrayGoldAttrAddAll",5841,
"calculateHeroGildGoldAttrAddAll",5838)function calculateHeroIronGoldAttrAddAll(a)a.attr_heroIronGold_addall={}local b=a
:getAllHeroInfo()for c,d in ipairs(b)do for e,f in pairs(d["heroAttrInfo"]:getIronGoldAttrAllMap())do a.
attr_heroIronGold_addall[e]=(a.attr_heroIronGold_addall[e]or 0)+f end end end function clearHeroGoldAttrAddAll(a)a.
attr_heroGold_addall=nil end function clearHeroDarkGoldAttrAddAll(a)a.attr_heroDarkGold_addall=nil end function
clearHeroAuraAttrAddAll(a)a.attr_heroAura_addall=nil end function clearHeroPurpleGoldAttrAddAll(a)a.
attr_heroPurpleGold_addall=nil end function clearHeroColorGoldAttrAddAll(a)a.attr_heroColorGold_addall=nil end function
clearHeroTrayGoldAttrAddAll(a)a.attr_heroTrayGold_addall=nil end function clearHeroGildGoldAttrAddAll(a)a.
attr_heroGildGold_addall=nil end function clearHeroIronGoldAttrAddAll(a)a.attr_heroIronGold_addall=nil end _B(_M,
"updateUnionMap",8286,"updateArmUnionMap",4651)function updateUnionState(a)local b={}for c,d in pairs(a["position"]or{})
do local e=g.mainData.herosData:getHeroInfo(d)local f=e.unionInfo:updateHeroUnionState()e.heroAttrInfo:setCalculateFlag(
)for h,i in ipairs(f)do table.insert(b,i)end end for j,k in pairs(a["buddy"]or{})do local l=g.mainData.herosData:
getHeroInfo(k)if(l)then local m=l.unionInfo:updateHeroUnionState()l.heroAttrInfo:setCalculateFlag()end end return b end
function updateAuraState(a)local b={}for c,d in pairs(a["position"]or{})do local e=g.mainData.herosData:getHeroInfo(d)
local f=e:getAuraInfo()e.heroAttrInfo:setCalculateFlag()for h,i in ipairs(f)do table.insert(b,i)end end return b end
function updateState(a)for b,c in pairs(a["position"]or{})do local d=g.mainData.herosData:getHeroInfo(c)d.heroAttrInfo:
setCalculateFlag()end end _B(_M,"updateArmUnionState",4301)function getHtidList(a)local b={}local c={}local d={}for e,f
in pairs(a["position"]or{})do local h=g.mainData.herosData:getHeroInfo(f)b[e]=h["record"]["prototype"]d[e]=h["record"][
"id"]end for i,j in pairs(a["partner"])do local k=g.mainData.herosData:getHeroInfo(j)if(k)then c[i]=k["record"][
"prototype"]end end return b,c,d end function getHeroInfoByPrototype(a,b)for c,d in pairs(a["position"]or{})do local e=g
.mainData.herosData:getHeroInfo(d)if(e and e["record"]["prototype"]==b)then return e end end end function
getPrototypeMap(a)local b={}for c,d in pairs(a["position"]or{})do local e=g.mainData.herosData:getHeroInfo(d)if e then
local f=e["record"]["prototype"]b[f]=true end end return b end _B(_M,"getAllHeroInfo",4642,"getCountryByFormation",7485,
"getAllPartnerHeroInfo",5169)function getAllBuddyHeroInfo(a)local b={}for c,d in pairs(a["buddy"]or{})do local e=g.
mainData.herosData:getHeroInfo(d)if(e)then table.insert(b,e)end end return b end _B(_M,"onHeroTitleChange",6079,
"getHeroInfo",4308,"getHeroNum",3934,"getPartnerNum",3933,"getPartnerHeroInfo",4307,"getBuddyHeroInfo",4306)function
getArmInfo(a,b)local c=a.arming[b]return c end function getSpiritInfo(a,b)local c=a.spirit[b]return c end function
getYanWuInfo(a,b)local c=a.yanWu[b]return c end function getBrochureInfo(a,b)local c=a.brochure[b]return c end _B(_M,
"getBingFuInfo",757,"getBingShuInfo",756,"getJobSkillInfo",761)function getSoulSkillInfo(a,b)local c=a.soulSkill[b]
return c end function getSoulStoneInfo(a,b)local c=a.soulStone[b]return c end function getSoulJadeInfo(a,b)local c=a.
soulJade[b]return c end function swapHeroPosition(a,b,c)local d=a:getHeroInfo(b)local e=a:getHeroInfo(c)a:
checkSwapSoulStone(d,e)d:unbindFormationPos()e:unbindFormationPos()local f,g=d["hid"],e["hid"]a.position[b]=g a.position
[c]=f d:bindFormationPos(c)e:bindFormationPos(b)a:updateUnionMap()local h=a:updateUnionState()a:calculateAttrGiftAddAll(
)a:clearHeroGoldAttrAddAll()a:clearHeroDarkGoldAttrAddAll()a:clearHeroPurpleGoldAttrAddAll()a:
clearHeroColorGoldAttrAddAll()a:clearHeroTrayGoldAttrAddAll()a:clearHeroGildGoldAttrAddAll()a:
clearHeroIronGoldAttrAddAll()a:clearHeroAuraAttrAddAll()return h end _B(_M,"checkSwapSoulStone",7355)function
setHero2Position(a,b,c)local d=a:getHeroInfo(b)if(d)then d:unbindFormationPos()end a.position[b]=c if(c)then local e=g.
mainData.herosData:getHeroInfo(c)e:bindFormationPos(b)end g.mainData.heroFormationData:getMoraleCalculateData():
setRedDirty()a:updateUnionMap()local f=a:updateUnionState()a:calculateAttrGiftAddAll()a:clearHeroGoldAttrAddAll()a:
clearHeroDarkGoldAttrAddAll()a:clearHeroPurpleGoldAttrAddAll()a:clearHeroColorGoldAttrAddAll()a:
clearHeroTrayGoldAttrAddAll()a:clearHeroGildGoldAttrAddAll()a:clearHeroIronGoldAttrAddAll()a:clearHeroAuraAttrAddAll()
return f end function setPartner2Position(a,b,c)local d=a:getPartnerHeroInfo(b)if(d)then d:unbindPartnerPos()end a.
partner[b]=c local e=g.mainData.herosData:getHeroInfo(c)if(e)then e:bindPartnerPos(b)end a:updateUnionMap()a:
setEncourageInfoCalculateFlag()local f=a:updateUnionState()g.mainData.heroFormationData.rpNode_partner:clearState()
return f end function clearAllPareters(a)local b={}for c,d in pairs(a.partner)do local e=g.mainData.herosData:
getHeroInfo(d)if e then e:unbindPartnerPos()end b[c]=0 end a.partner=b a:updateUnionMap()a:
setEncourageInfoCalculateFlag()local f=a:updateUnionState()g.mainData.heroFormationData.rpNode_partner:clearState()
return f end function setBuddy2Position(a,b,c)local d=a:getBuddyHeroInfo(b)if(d)then d:unbindBuddyPos()d.heroAttrInfo:
setCalculateFlag()end a.buddy[b]=c local e=g.mainData.herosData:getHeroInfo(c)if(e)then e:bindBuddyPos(b)end a:
updateUnionMap()a:calculateAttrBuddyAddAll()local f=a:updateUnionState()g.mainData.heroFormationData.rpNode_buddy:
clearState()return f end function isFormationHaveArm(a)for b,c in ipairs(a["arming"]or{})do for d=1,7 do local e=c[
"armingDetail"][tostring(d)]if(e)then return true end end end return false end function getArms(a,b)local c={}for d,e in
ipairs(a["arming"]or{})do local f=e["armingDetail"][tostring(b)]if(f)then table.insert(c,f)end end return c end function
getAllArms(a)local b={}for c,d in ipairs(a["arming"]or{})do for e=1,4 do local f=d["armingDetail"][tostring(e)]if(f)then
table.insert(b,f)end end end return b end function getAllTreasures(a)local b={}for c,d in ipairs(a["arming"]or{})do for
e=5,6 do local f=d["armingDetail"][tostring(e)]if(f)then table.insert(b,f)end end end return b end function
getAllAwakes(a)local b={}for c,d in ipairs(a["arming"]or{})do local e=d["armingDetail"][tostring(7)]if(e)then table.
insert(b,e)end end return b end function getAllPets(a)local b={}for c,d in ipairs(a["arming"]or{})do local e=d[
"armingDetail"][tostring(8)]if(e)then table.insert(b,e)end end return b end function getAllGodArms(a)local b={}for c,d
in ipairs(a["arming"]or{})do local e=d["armingDetail"][tostring(9)]if(e)then table.insert(b,e)end end return b end
function getAllYanWu(a)local b={}for c,d in ipairs(a["yanWu"]or{})do for e=1,(tonumber(g.mainData.userdata and g.
mainData.userdata.currentConfig and g.mainData.userdata.currentConfig["yanwu_num"])or 0)do local f=d:getItem(e)if(f)then
table.insert(b,f)end end end return b end function getAllYanWuSoul(a)local b={}for c,d in ipairs(a["yanWu"]or{})do for e
=1,(tonumber(g.mainData.userdata and g.mainData.userdata.currentConfig and g.mainData.userdata.currentConfig["yanwu_num"
])or 0)do local f=d:getItem(e)if(f)then for h,i in pairs(f.yanwu_soul_slot_map or{})do table.insert(b,i)end end end end
return b end function getAllSoulJade(a)local b={}for c,d in ipairs(a["soulJade"]or{})do local e=d:getItem(1)if(e)then
table.insert(b,e)end end return b end function getAllSoulStone(a)local b={}for c,d in ipairs(a["soulStone"]or{})do local
e=d:getItem(1)if(e)then table.insert(b,e)end end return b end function getAllSoulStoneSoulPow(a)return a["soulPower"]end
function getAllSoulJadeSoulPow(a)return a["soulJadeQi"]end function getSoulPowGift(a)return a["soulPowerGift"]or{}end
function getSoulJadePowGift(a)return a["soulJadeQiGift"]or{}end _B(_M,"addSoulJadePowGift",2028,"calSoulPow",3533,
"calSoulJadePow",3532,"addSoulPowGift",2029)function getAllSpirits(a)local b={}for c,d in ipairs(a["spirit"]or{})do for
e=1,(tonumber(g.mainData.userdata and g.mainData.userdata.currentConfig and g.mainData.userdata.currentConfig[
"spirit_open_num"])or 0)do local f=d:getItem(e)if(f)then table.insert(b,f)end end end return b end function getSkinInfo(
a,b)local c=a.attrSkins[b]return c end function getAllHeroSkin(a)local b={}for c,d in ipairs(a["attrSkins"])do if d:
getItem()then table.insert(b,d:getItem(c))end end return b end function getAllBingFus(a)local b={}for c,d in ipairs(a[
"bingfu"]or{})do table.insert(b,d:getItem(c))end return b end function getAllBingShus(a)local b={}for c,d in ipairs(a[
"bingShu"]or{})do if d:getItem()then table.insert(b,d:getItem(c))end end return b end function getAllJobSkills(a)local b
={}for c,d in ipairs(a["jobSkill"]or{})do if d:getItem()then table.insert(b,d:getItem(c))end end return b end _B(_M,
"getAllBrochures",4777,"getAllSoulSkills",4778)function isformationHaveHtid(a,b)return a.unionMap[b]or false end _B(_M,
"addExp2Heros",5981,"addExp2MajorHero",2498,"getHeroListExceptMajor",5212,"getCountryMap",6210,"isHtidOnFormation",760)
function isHtidOnPartner(a,b)return a.htidMap_partner and a.htidMap_partner[b]end function isHtidOnBuddy(a,b)return a.htidMap_buddy and a.htidMap_buddy[b]end _B(
_M,"getFc",236,"isHaveBuddyToOn",5377,"isBuddyFull",3064,"isHaveBuddyToOpen",6726,"isHavePartnerToOn",5930,
"isPartnerFull",5371,"getPartnerOpenNum",672,"isHavePositionToOn",2430,"getPositionOpenNum",673,"getTalkUnionMap",7655,
"isHaveHero",760,"isHaveBrochure",3848,"isHaveBingFu",3847,"isHaveItem",3510,"isHaveGodAnimal",1262)function
isUnionNeedHero(a,b)return a.union_need_hero_map[b]end function isUnionNeedArm(a,b)return a.union_need_arm_map[b]end
function isNeedAwake(a,b)return a.need_awake_map[b]end _B(_M,"isFormationPosHaveArm",4231)function
getMinMasterLevelArmProgress(a)local b=nil for c,d in ipairs(a["arming"]or{})do if(b==nil)then b=d:
getMasterLevelAPForJoss()else b=math.min(b,d:getMasterLevelAPForJoss())end end return b end function
jossSetAllArmInfoCalculateFlag(a)for b,c in ipairs(a["arming"]or{})do c:setCalculateFlag()end end function
getAllOrangePetStarLevelSum(a)local b=0 for c,d in ipairs(a["arming"]or{})do local e=d:getArm(8)if(e and e["dbItem"][
"quality"]>=5)then b=b+e["progress_level"]end end return b end _B(_M,"getAllOrangeSpiritProgressLevelSum",5561)function
getAllOrangeGodItemUpgradeLevelSum(a)local b=0 for c,d in ipairs(a["arming"]or{})do local e=d:getArm(9)if(e and e[
"dbItem"]["quality"]>=5)then b=b+e["upgrade_level"]end end return b end _B(_M,"getPositionRpState",3829)function
refreshGodAnimalRedP(a)local b=a.godAnimalData local c=require("game.modules.godAnimal.GodAnimalProxy"):ins()
GodAnimalRedAndGoldUtil=require("game.modules.godAnimal.upRedAndGold.GodAnimalRedAndGoldUtil")for d,e in pairs(b)do if c
:getCanLevelUp(e)or c:getCanStarUp(e)or c:getCanProgress(e)then return true end end return false end function
refreshTopAnimalRedP(a)local b=a.topAnimalData local c=require("game.modules.topAnimal.TopAnimalProxy"):ins()if not
next(b)and g.mainData.bagData:getItemNumByBagType(g.bagConsts.BAG_TOP_ANIMAL)>0 then return true end for d,e in pairs(b)
do if c:getCanLevelUp(e)or c:getCanStarUp(e)then return true end end return false end function refreshCounsellorRedP(a)
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_204)then return false end local b=a.counsellor
local c=require("game.modules.counsellor.CounsellorProxy"):ins()local d=g.mainData.userdata.currentConfig.
counsellor_hero_limit for e=1,d do if not b[e]or not b[e]:getCounsellorItem()then if next(g.mainData.bagData.
bagItemsData[g.bagConsts.BAG_COUNSELLOR])then return true end end end for f,h in ipairs(b)do local i=h:
getCounsellorItem()if i then if c:isCounsellorCanLevelUp(i)or i:isCanUpStar()then return true end if next(i.washReturn
or{})then return true end if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_207)then local j=h.arms for
k=1,4 do local l=j[k]if l then if l:isCanUpLevel()or l:isCanUpStar()then return true end else if next(g.mainData.bagData
:getCounsellorArmsByType(k))then return true end end end end end end return false end _B(_M,"initProtectionData",6666)
function getProtection(a)return a["protection"]or{}end _B(_M,"getProtectionGodAnimal",664,"getProtectionUnionMap",665,
"setProtectionById",3139,"setProtectionGodAnimalById",8031,"checkHasProtectionUnion",7109,"onRpNodeRootChange",2985)
function creatRpNode(a)a.rpNode_root=RpNode:new()a.rpNode_root:setRootChangeCallback(function(b)a:onRpNodeRootChange(b)
end)a.rpNode_partner=RpNode:new()a.rpNode_partner:setLeafCheckCallback(function()return a:isHavePartnerToOn()end)a.
rpNode_root:addChild(a.rpNode_partner)a.rpNode_arm=RpNode:new()a.rpNode_arm:setLeafCheckCallback(function()return a:
getPositionRpState()end)a.rpNode_root:addChild(a.rpNode_arm)a.rpNode_buddy=RpNode:new()a.rpNode_buddy:
setLeafCheckCallback(function()return a:isHaveBuddyToOn()or a:isHaveBuddyToOpen()end)a.rpNode_root:addChild(a.
rpNode_buddy)a.rpNode_godAnimal=RpNode:new()a.rpNode_godAnimal:setLeafCheckCallback(function()return a:
refreshGodAnimalRedP()end)a.rpNode_root:addChild(a.rpNode_godAnimal)a.rpNode_topAnimal=RpNode:new()a.rpNode_topAnimal:
setLeafCheckCallback(function()return a:refreshTopAnimalRedP()end)a.rpNode_root:addChild(a.rpNode_topAnimal)a.
rpNode_counsellor=RpNode:new()a.rpNode_counsellor:setLeafCheckCallback(function()return a:refreshCounsellorRedP()end)a.
rpNode_root:addChild(a.rpNode_counsellor)a.rpNode_root:getState()end function getMoraleCalculateData(a)return
MoraleCalculateData:ins()end end)_R("game/gamedata/HeroGoldTaskData",function(...)module(...,_SC"BindableData",_PS)
AdRpNode=_RS"redPoint.AdRpNode"STATE_NORMAL=1 STATE_REST=2 STATE_WEEKEND=3 function ctor(a)super.ctor(a)a.taskTable={}a.weeklyTask={}a.completeNum=0 a.freeRefreshNum=0 a.normalRefreshNum=0 a.ensureRefreshNum=0 end function toString(a)return"heroGoldTaskData"end function methodName(a)return g.netConst.CS_HERO_GOLD_TASK_GET_INFO end function parseData(a,b)if type(b)~="table"
then return end for c,d in pairs(b)do a[c]=d end if not a.registered then a:push2FixedTimeRefreshNoDelay()end a.
completeNum=tonumber(a.completeNum)or 0 a.freeRefreshNum=tonumber(a.freeRefreshNum)or 0 a.normalRefreshNum=tonumber(a.
normalRefreshNum)or 0 a.ensureRefreshNum=tonumber(a.ensureRefreshNum)or 0 a.err_code=a.err_code or"ok"if a.err_code==
"no team"then return end a.taskTable=type(a.taskTable)=="table"and a.taskTable or{}a.currentIndex=nil for e=1,3 do if a.
taskTable[e]and a.taskTable[e].id==a.currentTask then a.currentIndex=e break end end if not a.top3Available or a.
top3Available==0 or type(a.top3List)~="table"then a.top3List=nil else for f,h in ipairs(a.top3List)do h.rank_num=f end
end a.weeklyTask=type(a.weeklyTask)=="table"and a.weeklyTask or{}local i=a.weeklyTask local j=g.databaseManager.
heroGoldTaskWeeklyTaskReader:getAllIds()for k,l in ipairs(j)do local m=tostring(l)if i[m]then i[l]=i[m]i[m]=nil i[l].id=
l else i[l]={id=l,progress=0,isGottenReward=0}end end a.weeklyTask=i a:checkState()a:initRedPData()g.network:
regPushCallback(g.netConst.SC_HERO_GOLD_TASK_REFRESH_PROGRESS,function(b)a:onProgressChg(b)end)end function
fixedTimeRefreshNoDelay(a)if a.err_code=="no team"then a:initdata()end a.currentIndex=nil a.freeRefreshNum=0 a.
normalRefreshNum=0 a.completeNum=0 for b=1,3 do a.taskTable[b].progress=0 end a:checkState()sendNotification(g.noteConst
.NOTE_HERO_GOLD_TASK_REFRESH_PANEL)end function checkState(a)local b=g.timeManager:getServerTime()local c=tonumber(os.
date("%w",b))if c==6 or c==0 then a.state=STATE_WEEKEND a.ensureRefreshNum=0 elseif c==5 then local d=g.timeUtil:
getDateByTime(b)local e=g.timeUtil:getTimeByDate({year=d.year,month=d.month,day=d.day,hour="23"})if b<e then a.state=
STATE_NORMAL local f=function(...)a.restTimer=nil a:checkState()sendNotification(g.noteConst.
NOTE_HERO_GOLD_TASK_REFRESH_PANEL)end a.restTimer=g.timerManager:addTimer(e-b,nil,f,1)else a.state=STATE_REST end else a
.state=STATE_NORMAL end sendNotification(g.noteConst.NOTE_HERO_GOLD_TASK_WEEKLY_REDP)sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_HEROGOLDTASK,isOpen=(a.state==STATE_NORMAL),isAct=true})end
function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_121}end function onProgressChg(a,b)local c={false,false}for
d,e in ipairs(b)do if e.type==1 then for f=1,3 do if a.taskTable[f].id==e.taskId then a.taskTable[f].progress=e.progress
break end end c[1]=true else a.weeklyTask[e.taskId].progress=e.progress c[2]=true end end if c[1]then a.redPoint.dayRedP
:refreshState()sendNotification(g.noteConst.NOTE_HERO_GOLD_TASK_REFRESH_PANEL)end if c[2]then a.redPoint.weekRedP:
refreshState()sendNotification(g.noteConst.NOTE_HERO_GOLD_TASK_REFRESH_WEEKLY)end g.loadingManager:hideDataLoading(
"heroGoldTaskContribute")end _B(_M,"getRedPoint",2248)function initRedPData(a)a.redPoint={}local b=a.redPoint b.weekRedP
=AdRpNode:new()b.weekRedP:setLeafCheckCallback(function()for b,c in pairs(type(a.weeklyTask)=="table"and a.weeklyTask or
{})do local d=g.databaseManager.heroGoldTaskWeeklyTaskReader:getRowById(b)if d and(tonumber(c.progress)or 0)>=(tonumber(
d.target_num)or math.huge)and c.isGottenReward==0 then return true end end return false end)b.weekRedP:
setChangeCallback(function(a)sendNotification(g.noteConst.NOTE_HERO_GOLD_TASK_WEEKLY_REDP)end)b.dayRedP=AdRpNode:new()b.
dayRedP:setLeafCheckCallback(function()local b=g.databaseManager.heroGoldTaskReader:getRowById(1)if not b or(tonumber(a.
completeNum)or 0)>=(tonumber(b.task_limit)or 0)then return false else return true end end)b.allRedP=AdRpNode:new()b.
allRedP:addChild(b.weekRedP)b.allRedP:addChild(b.dayRedP)b.allRedP:setChangeCallback(function(b)sendNotification(g.
menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_HEROGOLDTASK,isShow=(a.state==STATE_NORMAL)and b,
isAct=true})end)b.allRedP:getState()b.weekRedP:refreshState()end end)_R("game/gamedata/HeroLegendBookData",function(...)
module(...,_SC"BindableData",_PS)bookData=nil FormationTipUtil=_RM"heroFormation.FormationTipUtil"RpNode=_RS
"redPoint.RpNode"function toString(a)return"heroLegendBookData"end function ctor(a)super.ctor(a)a.attrMap={}a.
bonusAttrMap={}a.masterAttrMap={}a.chapterOpenCache={}end function methodName(a)return g.netConst.CS_HEROLEGEND_GET_INFO
end function parseData(a,b)local c=g.databaseManager.heroLegendBookReader local d=g.databaseManager.
heroLegendMasterReader local e=c:getAllIds()local f={}local h=g.databaseManager.heroLegendChapterReader local i=h:
getAllIds()local j={}local k={}local l=0 for m=1,#i do j[m]={id=i[m],bookIds={},haveNum=0}k[m]=h:getRowById(m).
interface_armature end for n,o in ipairs(e)do local p=c:getRowById(o)f[o]={isHave=false,cData=p}table.insert(j[p.chapter
].bookIds,o)end for q,r in ipairs(type(b)=="table"and b or{})do if f[r]then f[r].isHave=true local s=c:getRowById(r)if s then g.attrUtil:
addAttrs(a.attrMap,s.activate_attribute_base)g.attrUtil:addAttrs(a.bonusAttrMap,s.activate_attribute_pencent)if j[s.chapter]then j[s.chapter
].haveNum=j[s.chapter].haveNum+1 end l=l+1 end end end a.allOpenNum=l a.masterLv=d:getMasterLevel(l)a.masterAttrMap=d:getAllAttr(a.
masterLv)a.bookData=f a.chapterRes=k a.chapterTable=j a:push2FixedTimeRefreshData()a:initRedPoint()if not
hasNotification(g.noteConst.BAG_DATA_CHANGE,a)then regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagDataChange,a)end
end function initHalidomFixIds(a)a.halidomFixIds={}local b=g.databaseManager.currentConfigReader:getConfig()for c,d in
ipairs(b["halidomFix_legend_ids"])do a.halidomFixIds[d]=true end end function getHalidomAddPer(a,b)if(a.halidomFixIds==
nil)then a:initHalidomFixIds()end if a.halidomFixIds[b]then return g.mainData.halidomData:getSystemAttr(9)end return 0
end function initRedPoint(a)a.redPoint=RpNode:new()for b,c in ipairs(a.chapterTable)do c.redPoint=RpNode:new()c.redPoint
:setLeafCheckCallback(function()return a:checkChapterRedPoint(b)end)a.redPoint:addChild(c.redPoint)end a.bagRedP=RpNode:
new()a.bagRedP:setLeafCheckCallback(function()return g.mainData.bagData:checkHeroLegendFragmentPoint()end)a.redPoint:
addChild(a.bagRedP)a.redPoint:setRootChangeCallback(function(a)sendNotification(g.noteConst.
NOTE_HEROLEGEND_BOOK_RED_POINT)end)end function clearAllRedP(a)if a.chapterTable then for b,c in ipairs(a.chapterTable)
do c.redPoint:clearState()end end end function checkChapterRedPoint(a,b)if a:bChapterOpen(b)then local c=a.chapterTable[
b].bookIds for d,e in ipairs(c)do if a:bCanOpen(e)then return true end end return false else return false end end
function bChapterOpen(a,b)if a.chapterOpenCache[b]then return true end local c=a.chapterTable and a.chapterTable[b-1]or
nil local d=g.databaseManager.heroLegendChapterReader:getRowById(b)local e=tonumber(g.mainData.userdata and g.mainData.
userdata.level)or 0 if b==1 or(d and c and e>=(tonumber(d.open_condition_lv)or 0)and(tonumber(c.haveNum)or 0)>=(
tonumber(d.open_condition_num)or 0))then a.chapterOpenCache[b]=true return true else return false end end function
bCanOpen(a,b)local c=a.bookData[b]if c.isHave then return false else local d=c.cData.item_ids local e=true for f,h in
ipairs(d)do if g.mainData.bagData:getNumByTempId(h)==0 then e=false break end end return e end end function
getResNumByQuality(a,b,c)local d=a.bookData[b]local e=0 local f=d.cData.item_ids for h,i in ipairs(f)do if g.itemFactory
:getRecord(i).quality==c then if g.mainData.bagData:getNumByTempId(i)~=0 then e=e+1 end end end return e end _B(_M,
"fixedTimeRefreshData",2)function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_113}end _B(_M,"getAttr",1045)
function getPercentAttr(a,b)return a.bonusAttrMap[b]or 0 end function getMasterAttr(a,b)return a.masterAttrMap[b]or 0
end function updateDireNeedHeroLegendMap(a)local b={}local c=g.mainData.bagData:getHeroLegendTemplateIdMap()for d,e in
pairs(a.bookData)do local f=e["isHave"]local h=e["cData"]if(a:bChapterOpen(h["chapter"])and not f)then local i={}for j,k
in ipairs(h["item_ids"])do if not c[k]then table.insert(i,k)end end if(#i==1)then b[i[1]]=true end end end a.
direNeedHeroLegendMap=b end function onBagDataChange(a,b)local c=b["data"]["send_data"]["add"]local d=b["data"][
"send_data"]["remove"]local e=b["data"]["send_data"]["modfiy"]local f=g.itemConsts.ITEM_TYPE_HERO_LEGEND if(c[f]or d[f])
then a:clearDireNeedHeroLegend()end f=g.itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT if(c[f]or d[f]or e[f])then a.bagRedP:
clearState()end end function isDireNeedHeroLegend(a,b)if(a.direNeedHeroLegendMap==nil)then a:
updateDireNeedHeroLegendMap()end return a.direNeedHeroLegendMap[b]or false end function clearDireNeedHeroLegend(a)a.
direNeedHeroLegendMap=nil end function isBookOpen(a,b)if not a.bookData then return false end if not a.bookData[b]then
Logger.showFatal(string.format("找不到对应武将列传id，请策划查询，id为%d",b))end return a.bookData[b].isHave end function openBook(a,b,c)
local d=a.bookData[b].cData.item_ids local e=true local f=g.mainData.bagData for h,i in ipairs(d)do if f:getNumByTempId(
i)==0 then e=false break end end if e then g.loadingManager:showDataLoading("heroLegendOpen")g.network:sendMsg(g.
netConst.CS_HEROLEGEND_OPEN,function(d,e)a:onOpenBook(d,b,c)end,{b})else g.alertSuspend:showAlert(lang("translate_1301")
)end end function onOpenBook(a,b,c,d)if g and g.loadingManager then pcall(g.loadingManager.hideDataLoading,g.loadingManager,"heroLegendOpen")end a.bookData[c].isHave=true local e=g.databaseManager.heroLegendBookReader:
getRowById(c)g.attrUtil:addAttrs(a.attrMap,e.activate_attribute_base)g.attrUtil:addAttrs(a.bonusAttrMap,e.
activate_attribute_pencent)a.chapterTable[e.chapter].haveNum=a.chapterTable[e.chapter].haveNum+1 a.allOpenNum=a.
allOpenNum+1 local f=g.databaseManager.heroLegendMasterReader:getRowById(1)if a.allOpenNum==f.open_lv[a.masterLv+1]then
a.masterLv=a.masterLv+1 g.attrUtil:addAttrs(a.masterAttrMap,f["attr_"..a.masterLv])local h=a:createMasterSuccessWidget(a
.masterLv)local i=Layout:create()i:setSize(CCSize(1136,768))i:setTouchEnabled(true)i:addChild(h)h:setPosition(ccp(0,64))
local j=g.alertSuspend:showTouchWidgetAlert(i,0,ccp(0,-64))local function k(a,b)if b==TOUCH_EVENT_ENDED then j:
removeFromParentAndCleanup(true)end end i:addTouchEventListener(k)end if d then d()end FormationTipUtil:showFcTip()
sendNotification(g.noteConst.HEROLEGEND_ON_OPEN_BOOK)end function createMasterSuccessWidget(a,b)local c=g.
databaseManager.affixReader local d=g.databaseManager.heroLegendMasterReader:getRowById(1)local e=d["attr_"..b][1]local
f=g.baseJsonUI:new("UI_heroLegend_master_hint")f:getUIByName("Label_des"):setText(string.format(lang("translate_1302"),d
.open_lv[b]))f:getUIByName("Label_attrName"):setText(string.format(lang("translate_1303"),c:getAffixNameById(e[1])))f:
getUIByName("Label_attr"):setText(string.format("+%s%%",e[2]/100))return f end function getRedState(a)if a.redPoint then
return a.redPoint:getState()else return false end end end)_R("game/gamedata/HeroLegendCopyData",function(...)module(...,
seeall("game.gamedata.base.BaseMultiCopyData"),_PS)HeroLegendChapterInfoDto=_RS"heroLegend.HeroLegendChapterInfoDto"
_chapterDtoClass=HeroLegendChapterInfoDto _toStringName="HeroLegendCopyData"_csMethodConst="CS_HEROLEGENDCOPY_GET_INFO"
_chapterReaderKey="heroLegendCopyChapterReader"_vaCopyKey="copyData"_openSwitchNode="NODE_113"_requireIsOkForRed=false
_attack_times=nil function parseData(a,b)super.parseData(a,b)if b then a._attack_times=b["attack_num"]or 0 else a.
_attack_times=0 end end function fixedTimeRefreshData(a)a._attack_times=0 a._left_attack_times=g.databaseManager.
currentConfigReader:getHeroLegendCopyAttackTimes()a:updateRedState()end function getLeftAttackTimes(a)local b=g.
databaseManager.currentConfigReader:getHeroLegendCopyAttackTimes()return b-(a._attack_times or 0)end function
addAttackTimes(a,b)a._attack_times=a._attack_times+b a:updateRedState()end function updateRedState(a)sendNotification(g.
noteConst.NOTE_HEROLEGEND_COPY_RED)end end)_R("game/gamedata/HeroLegendRaffleData",function(...)module(...,_SC
"BindableData",_PS)RpNode=_RS"redPoint.RpNode"lucky_box=nil lucky_num=nil idx=nil free_num=nil today_num=nil function
toString(a)return"heroLegendRaffleData"end function ctor(a)a.tmpData={}a.free_num=0 a.lucky_num=0 a.today_num=0 a.idx=0 a.lucky_box={false,false,false}end function methodName(a)return g.netConst.CS_HEROLEGEND_RAFFLE_GET_INFO end function parseData(a,b)if type(b)~="table"then return end for c,d in pairs(b)do a[c]=d
end local e={false,false,false}for f,g in ipairs(type(a.lucky_box)=="table"and a.lucky_box or{})do e[g]=true end a.
isQuickSpend=false a.lucky_box=e a:push2FixedTimeRefreshData()end function fixedTimeRefreshData(a)local b=g.
databaseManager.heroLegendRaffleReader:getRowById(1)a.free_num=b.day_free_time a.today_num=0 sendNotification(g.
noteConst.HEROLEGEND_RAFFLE_DALIY_REFRESH)end function getRedState(a)if not a.free_num then return false end if a.
free_num>0 then return true end local b=g.databaseManager.heroLegendRaffleReader:getRowById(1).luck_heroLegend_gift for
c=1,3 do if not a.lucky_box[c]and(a.lucky_num>=b[c][1])then return true end end return false end function
getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_113}end function raffle(a,b,c)local d=g.databaseManager.
heroLegendRaffleReader:getRowById(1)local e=g.mainData.userdata local f=false local h=0 local i=g.databaseManager.
vipReader:getValueByVipAndKey(e.vip,"heroLegend_recruit_times")local j=true if b==1 then if a.free_num>0 then f=true
else h=d.raffle_item end else h=d.multi_raffle_item end if not f and(a.today_num+b>i)then g.moduleManager.open(g.
panelNameConst.vipNotEnoughPanel,{tip1=string.format(lang("translate_1298"),i-a.today_num),tip2=lang("translate_1299")})
return end local k=0 if h>e:getLegendBookCoin()then k=h-e:getLegendBookCoin()end if k>0 then if a.isQuickSpend then if e
.gold<k then g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("world_team_23"),tip2=lang("shen_4")})
else g.network:sendMsg(g.netConst.CS_HEROLEGEND_RAFFLE_RAFFLE,function(d,e)a:onRaffle(d,b,c,f,h,k)end,{b})end else local
l=function()g.network:sendMsg(g.netConst.CS_HEROLEGEND_RAFFLE_RAFFLE,function(d,e)a:onRaffle(d,b,c,f,h,k)end,{b})end
local m={sureCb=l,tip1=string.format(lang("translate_1300"),k,k,b),spendNum=k,bCheck=a.isQuickSpend,checkCb=function(b)a
.isQuickSpend=b end}g.moduleManager.open(g.panelNameConst.spendGoldNewPanel,m)end else g.network:sendMsg(g.netConst.
CS_HEROLEGEND_RAFFLE_RAFFLE,function(d,e)a:onRaffle(d,b,c,f,h,k)end,{b})end end function onRaffle(a,b,c,d,e,f,h)local i=
g.databaseManager.heroLegendRaffleReader:getRowById(1)if e then a.free_num=a.free_num-1 else a.today_num=a.today_num+c
local j=g.mainData.userdata j.gold=j.gold-h j.legend_book_coin=j.legend_book_coin-(f-h)end a.lucky_num=b.lucky_num a.idx
=(a.idx-c)%i.count_string[1][1]local k if c==1 then k=i.copper_one else k=i.copper_ten end g.rewardManager:
addRewardsByFixTb(k,false)if d then d(b)end end function receiveLuckReward(a,b,c)g.network:sendMsg(g.netConst.
CS_HEROLEGEND_RAFFLE_RECEIVE_REWARD,function(d,e)a:onReceiveLuckReward(d,b,c)end,{b,c-1})end function
onReceiveLuckReward(a,b,c,d)local e=g.databaseManager.heroLegendRaffleReader:getRowById(1)local f=g.databaseManager.
directInfoReader:getRowById(e.luck_heroLegend_gift[c][2]).choose[d]a.lucky_box[c]=true local h=true for i=1,3 do if not
a.lucky_box[i]then h=false break end end if h then a.lucky_box={false,false,false}a.lucky_num=a.lucky_num-e.luck_top end
g.moduleManager.close(g.panelNameConst.heroLegendChoosePanel)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel
,{f})sendNotification(g.noteConst.NOTE_HEROLEGEND_ON_RECEIVE_REWARD)end end)_R("game/gamedata/HeroSkinData",function(...
)module(...,_SC"BindableData",_PS)HeroSkinItem=_RS"item.HeroSkinItem"AttrConst=_RC"AttrConst"isInitPush=nil attrMap=nil function ctor(a)super.ctor(a)a.skinMap=setmetatable({},{__index=function(_,k)local m=a:_ensureSkinMap()return rawget(m,k)end})a.skinMapNew={}a.attrMap={}a:regPush()end function _ensureSkinMap(a)if type(a.skinMap)~="table"or getmetatable(a.skinMap)~=nil or next(a.skinMap)==nil then a.skinMap=a:_initHeroSkin()end return a.skinMap end function methodName(a)return g.netConst.CS_HEROSKIN_GETALLHEROSKIN end function parseData(a,b)a.skinMap=a:_initHeroSkin()a.skinMapNew={}local c=toarray(b)for d,e in pairs(c)do if type(e)=="table"and e["skin_id"]and a.skinMap[e["skin_id"]]then a.skinMap[e["skin_id"]]:setData(e)end end a:_calculateAttr()if not a.isInitPush then a:regPush()end end function regPush(a)if a.isInitPush then return end local b=function(b)a:_ensureSkinMap()for c,d in pairs(b)do local sid=tonumber(c)if type(d)=="number"then sid=tonumber(d)end local e=sid and a.skinMap[sid]if not e and sid then local r=g.databaseManager.heroDressReader:getRowById(sid)if r and r.dress_type==4 then e=HeroSkinItem:new()e:setDBItem(r)a.skinMap[sid]=e end end if e then local wasAct=e.isActivate e:setActivate(true)if not wasAct then a.skinMapNew[sid]=true end if type(d)=="table"and d.num~=nil then e:setStarNum(d.num)end AudioEngine.playEffectByID(428)end end a:checkRedPoint()sendNotification(g.noteConst.NOTE_HEROSKIN_STAR_UP_SECCESS,add_level)end g.network:ins():regPushCallback(g.netConst.SC_HEROSKIN_PUSH_ADD,b,true)a.isInitPush=true end _B(_M,"_initHeroSkin",6245)function getSkinById(a,b)return a:_ensureSkinMap()[b]end function getSkins(a)return a:_ensureSkinMap()end function
getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_246}end _B(_M,"isFunctionOpen",267)function isOpen(a,b)if g.SDKUtil.
getAppleReviewState()then return false end if g.mainData.userdata.level>=g.databaseManager.heroSkinConfigReader:
getRowById(1).open_func and g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_246)then return true end if b
then g.alertSuspend:showAlert(lang("translate_4260"))end return false end function toString(a)return"HeroSkinData"end
_B(_M,"checkIsNew",3938,"clearNewSkinInfo",3108)function getSkinsNew(a)return a.skinMapNew end function checkRedPoint(a)
if g.mainData.heroFormationData and g.mainData.heroFormationData.rpNode_arm then g.mainData.heroFormationData.rpNode_arm
:clearState()end end function _calculateAttr(a)a.attrMap={}for b,c in pairs(a.skinMap or{})do if c.isActivate and c.
start_level>0 then a:_addAttrs(c.starAllAttrList[c.start_level],a.attrMap)end end end function _addAttrs(a,b,c)for d,e
in ipairs(b or{})do local f,g=e[1],e[2]a:_addAttr(f,g,c)end end _B(_M,"_addAttr",2891,"getStarAttr",1838)end)_R("game/gamedata/HeroTitleData",function(...)module(...,_SC"BindableData",_PS)AdRpNode=_RS"redPoint.AdRpNode"_B(_M,"ctor",3683)local _htdCtor=ctor function ctor(a,...)_htdCtor(a,...)a.typeMap={{},{},{}}a.titleData=setmetatable({},{__index=function(_,k)a:_ensureTitleMap()return rawget(a.titleData,k)end})a:_regTitlePush()end function _regTitlePush(a)if a._isInitPush then return end a._isInitPush=true g.network:regPushCallback(g.netConst.SC_HERO_TITLE_ACHIEVEMENT_CHG,function(b)a:onGetTitle(b)end,true)end function _ensureTitleMap(a)if getmetatable(a.titleData)~=nil or next(a.titleData)==nil or type(a.typeMap)~="table"or(#(a.typeMap[1]or{})==0 and #(a.typeMap[2]or{})==0 and #(a.typeMap[3]or{})==0)then a.titleData={}a:parseData({})end end function toString(a)return"heroTitleData"end _B(_M,"methodName",311)function parseData(a,b)if type(b)~="table"then
return end a.equipTitle={}for c,d in pairs(type(b.equipTitle)=="table"and b.equipTitle or{})do a.equipTitle[tonumber(c)]
=d end a.equipAttrTitle={}for e,f in pairs(type(b.equipAttrTitle)=="table"and b.equipAttrTitle or{})do a.equipAttrTitle[
tonumber(e)]=f end local h={}for i,j in pairs(type(b.titleData)=="table"and b.titleData or{})do h[tonumber(i)]=j end
local k=g.databaseManager.heroTitleReader local l=k:getAllIds()local m={{},{},{}}for n,o in ipairs(l)do local p=k:
getRowById(o)if h[o]then a.titleData[o]=h[o]a.titleData[o].data=1 a.titleData[o].titleSData=p a.titleData[o].attrMap=g.
attrUtil:getAttrMap(p.equip_attr)if a.titleData[o].time~=0 then g.attrUtil:addAttrs(a.attrMap,p.open_attr)end else a.
titleData[o]={time=0,data=0,titleSData=p,attrMap=g.attrUtil:getAttrMap(p.equip_attr)}end if m[p.type]==nil then m[p.type
]={}end table.insert(m[p.type],o)end for q,r in pairs(a.equipTitle)do a.titleData[r].equipTitleId=q end for s,t in
pairs(a.equipAttrTitle)do a.titleData[t].equipAttrTitleId=s end a.typeMap=m g.network:regPushCallback(g.netConst.
SC_HERO_TITLE_ACHIEVEMENT_CHG,function(b)a:onGetTitle(b)end)a:createRedPTree()end _B(_M,"createRedPTree",7244)function
getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_112}end _B(_M,"getAttr",1045,"getEquipAttrTb",3518,"getEquipAttr",
5020,"getEquipData",3137)function onGetTitle(a,b)a:_ensureTitleMap()for c,d in pairs(b)do local e=tonumber(c)local f=type(d)=="table"and(d.num or 0)or 0 local h=e and a.titleData[e]if h then if h.data~=1 then h.data=type(d)=="table"and(d.data or 1)or 1 if h.data>=1 then g.moduleManager.open(g.panelNameConst.heroTitleGetPanel,e)if a.redPoints and a.redPoints[h.titleSData.type]then a.redPoints[h.titleSData.type]:refreshState()end sendNotification(g.noteConst.PLAYER_TITLE_REDP_CHG)end end if f>0 and h.titleSData and h.titleSData.recycle and h.titleSData.recycle[1]then g.alertSuspend:showAlert(lang("translate_1813"))g.mainData.userdata:addGoldRecharge(f*h.titleSData.recycle[1][3])end end end sendNotification(g.noteConst.PLAYER_TITLE_TITLE_DATA_CHG)end _B(_M,"getFilterData",3723)end)_R(
"game/gamedata/HeroWashData",function(...)module(...,_SC"BindableData",_PS)_B(_M,"ctor",2)function methodName(a)return g
.netConst.CS_HERO_WASH_GETINFO end function parseData(a,b)if type(b)~="table"then b={}end a.luckyNums=toarray(b.va_lucky
)or{[2]=0,[3]=0}a.boxes=toarray(b.va_box)or{[2]={false,false},[3]={false,false}}a.washTimes=toarray(b.va_wash_today)or{[
2]=0,[3]=0}a:push2FixedTimeRefreshNoDelay()end function fixedTimeRefreshNoDelay(a)a.washTimes={[2]=0,[3]=0}end function
getHeroWashLuckyNum(a,b)return a.luckyNums[b-1]end function addHeroWashLuckyNum(a,b,c)a.luckyNums[b-1]=a.luckyNums[b-1]+
c end function decHeroWashLuckyNum(a,b,c)a.luckyNums[b-1]=a.luckyNums[b-1]-c end function getHeroWashBoxStatus(a,b)
return a.boxes[b-1]end function setHeroWashBoxStatus(a,b,c)a.boxes[b-1][c]=true end function checkHeroWashBoxStatus(a,b)
local c=false for d,e in ipairs(a.boxes[b-1])do if not e then return false end end return true end function
resetHeroWashBoxesStatus(a,b)a.boxes[b-1]={false,false}end function getHeroWashWashTime(a,b)return a.washTimes[b-1]end
function addHeroWashTime(a,b,c)c=c or 1 a.washTimes[b-1]=a.washTimes[b-1]+c end end)_R("game/gamedata/HerosData",
function(...)module(...,_SC"BindableData",_PS)HeroInfo=_RS"hero.HeroInfo"BagConsts=_RM"bag.BagConst.BagConsts"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"CheckDecomposeRedPointManager=_RM
"decompose.checkDecomposeRedPointManager.CheckDecomposeRedPointManager"heroInfoMap=nil majorHeroInfo=nil htidMap=nil num
=nil dataChangeFlag=nil newHeroInfoMap=nil function ctor(a)super.ctor(a)a.heroInfoMap={}a.newHeroInfoMap={}a.htidMap={}a
.num=0 end function toString(a)return"HeroData"end _B(_M,"methodName",2,"parseData",1344)function _creatHeroInfoMap(a,b)
a.heroInfoMap={}a.newHeroInfoMap={}a.htidMap={}a.num=0 if type(b)~="table"then return end for c,d in pairs(b)do local e=
HeroInfo:new()e:init(d)a.heroInfoMap[e.hid]=e if(e.isProtagonist==true)then a:setMajorHeroInfo(e)end a:updateHtidMap(e[
"htid"],1)a:updateNum(1)end end function updateHtidMap(a,b,c)local d=a.htidMap[b]or 0 a.htidMap[b]=d+c end function
updateNum(a,b)a.num=a.num or 0 a.num=a.num+b end function getHtidNum(a,b)return a.htidMap[b]or 0 end function
regPushCallback(a)local b=function(b)a:addNewHero(b)end g.network:regPushCallback(g.netConst.SC_HERO_NEW,b,true)end
function addNewHero(a,b)local tc=rawget(_G,"TMContext")if tc and tc.isActive and tc.isActive()then return tc.withMainGlobals(a.addNewHero,a,b)end for c,d in pairs(b)do local e=HeroInfo:new()e:init(d)a.heroInfoMap[e.hid]=e a:updateHtidMap(e[
"htid"],1)a:updateNum(1)if(e:getQuality()>2)then e.isNew=true a.newHeroInfoMap[e.hid]=e end end sendNotification(g.
noteConst.HERO_NEW)a:checkRedPoint()g.mainData.heroFormationData:updateState()FormationTipUtil:showFcTip()end function
checkRedPoint(a)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_WUJIANG,isNew=a:
checkIsNew()})CheckDecomposeRedPointManager:ins():regDecomposeRedPoint("hero_refinery",a:checkHeroRefinery())end
function checkIsNew(a)local b={}for c,d in pairs(a.newHeroInfoMap)do table.insert(b,d)end return#b end _B(_M,
"clearNewHeroInfoMap",3819)function clearNewHeroInfo(a,b)local c=a.newHeroInfoMap[b]if(c)then c.isNew=nil a.
newHeroInfoMap[b]=nil a:checkIsNew()end end function getProgressHeroNum(a,b)local c=0 for d,e in pairs(a.heroInfoMap)do
if(e["htid"]==b and e:isProgressCost())then c=c+1 end end return c end function delHeroInfo(a,b)for c,d in ipairs(b or{}
)do local k=a.heroInfoMap[d]and d or tonumber(d)or d local e=a.heroInfoMap[k]a.heroInfoMap[k]=nil a.newHeroInfoMap[k]=nil if e then a:updateHtidMap(e["htid"],-1)a:
updateNum(-1)end end a.dataChangeFlag=true a:checkRedPoint()sendNotification(g.noteConst.HERO_DEL)end _B(_M,
"setMajorHeroInfo",582,"getMajorHeroInfo",91)function getHeroInfo(a,b)b=tonumber(b)local c=a.heroInfoMap[b]return c end
function getMaxNum(a)local b=g.databaseManager.bagDBReader:getBagById(BagConsts.DB_BAG_HERO)local c=tonumber(g.mainData.userdata[
"hero_bag_buy_times"])or 0 local d=b.buy_storage*c+b.base_bag_storage+g.databaseManager.vipReader:getIncreaseHeroStorage(g.
mainData.userdata.vip)return math.max(d,2000+10*c)end _B(_M,"getNum",93)function isNumMax(a)return a.num>=a:getMaxNum()end _B(_M,
"getRefierySlotNum",3605)function checkHeroRefinery(a)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.
NODE_49)then return false end local b=0 local c=g.mainData.userdata.level>=50 and g.itemQualityConst.ITEN_QUALITY_PURPLE
or g.itemQualityConst.ITEN_QUALITY_BLUE for d,e in pairs(a.heroInfoMap)do if not e:isOnFormation()then if e:getQuality()
<=c then b=b+1 if b==a:getRefierySlotNum()then return true end end end end return false end function
addNewHeroAndSet2Position(a,b,c)local d=HeroInfo:new()d:init(c)a.heroInfoMap[d.hid]=d a:updateHtidMap(d["htid"],1)a:
updateNum(1)g.mainData.heroFormationData:setHero2Position(b,d.hid)end function getHeroInfoListUnPos(a)local b={}for c,d
in pairs(a.heroInfoMap)do if(d:isOnFormation()==false)then table.insert(b,d)end end return b end function
swapDelHeroInfo(a,b,c)local d=g.databaseManager.heroReader:getRowById(b)local e=g.databaseManager.heroReader:getRowById(
c)b=d["prototype"]c=e["prototype"]local f={}for h,i in pairs(a.heroInfoMap)do if(i["formationPos"]==nil and i[
"partnerPos"]==nil)then if(i["record"]["prototype"]==b or i["record"]["prototype"]==c)then table.insert(f,i["hid"])end
end end a:delHeroInfo(f)end function getHeroInfoList(a,b)local c={}for d,e in pairs(a.heroInfoMap)do if(e["formationPos"
]==nil and e["partnerPos"]==nil)then if(e["htid"]==b)then table.insert(c,e)end end end return c end function
getHeroInfoListByPrototypeId(a,b)local c={}for d,e in pairs(a.heroInfoMap)do if(e["record"]["prototype"]==b)then table.
insert(c,e)end end return c end function swapCountryModifyHeroInfo(a,b,c)local d={}local e={}for f,g in pairs(a.
heroInfoMap)do if(g["formationPos"]==nil and g["partnerPos"]==nil)then if(g["htid"]==b)then table.insert(d,g)elseif(g[
"htid"]==c)then table.insert(e,g)end end end local h=#d local i=#e for j,k in ipairs(d)do k:swapChangeHtid(c)k.
gold_status=0 k:setColorGoldGifts({})k.heroAttrInfo:updateColorGoldGiftMap()k:setTrayGoldGifts({})k.heroAttrInfo:
updateTrayGoldGiftMap()k:setGildGoldGifts({})k.heroAttrInfo:updateGildGoldGiftMap()k:setIronGoldGifts({})k.heroAttrInfo:
updateIronGoldGiftMap()k.heroAttrInfo:setCalculateFlag()end for l,m in ipairs(e)do m:swapChangeHtid(b)m.gold_status=0 m:
setColorGoldGifts({})m.heroAttrInfo:updateColorGoldGiftMap()m:setTrayGoldGifts({})m.heroAttrInfo:updateTrayGoldGiftMap()
m:setGildGoldGifts({})m.heroAttrInfo:updateGildGoldGiftMap()m:setIronGoldGifts({})m.heroAttrInfo:updateIronGoldGiftMap()
m.heroAttrInfo:setCalculateFlag()end a:updateHtidMap(b,i-h)a:updateHtidMap(c,h-i)end end)_R("game/gamedata/HuntDeerData"
,function(...)module(...,_SC"BindableData",_PS)HuntDeerOccupyItem=_RM"huntDeer.item.HuntDeerOccupyItem"_occupy_info=nil
_my_city_id=nil _my_city_position=nil _converge_city_id=nil _my_legion_citys=nil _my_pos_change=nil _trace_refresh_time=
nil _buy_trace_times=0 _cost_trace_times=0 _trace_times_change=nil _today_atk_num=0 _today_win_num=0 _fight_num_change=
nil _my_score=0 _legion_score=0 _team_id=nil _trace_city_id=nil _trace_city_position=nil _trace_pos_change=nil
_trace_enemy=nil _need_reset=nil _next_attack_time=nil function methodName(a)return g.netConst.CS_HUNTDEER_GET_INFO end
_B(_M,"methodArgs",37)function toString(a)return"HuntDeerData"end _B(_M,"ctor",1021,"regScUpdateUser",2)function
fixedTimeRefreshData(a)a._buy_trace_times=0 a._cost_trace_times=0 a._today_atk_num=0 a._today_win_num=0 a:addTimer()a:
addStopTimer()a:updateRedState()end function parseData(a,b)if not b then return end if b["attack_num"]then a:addTimer()a
:addStopTimer()a._buy_trace_times=b["buy_chase_num"]or 0 a._cost_trace_times=b["chase_num"]or 0 a._today_atk_num=b[
"attack_num"]or 0 a._next_attack_time=b["attack_time"]or 0 a._today_win_num=b["suc_num"]or 0 a._trace_refresh_time=b[
"refresh_chase_time"]or 0 g.mainData.huntDeerTaskData:parseData(b["va_task"])if a._isReg==nil then a:
push2FixedTimeRefreshData()a:regPushback()a._isReg=true end a._team_id=b["team_id"]a._need_reset=false else a._team_id=b
["team_id"]a._need_reset=true end end function initOccupyInfo(a,b)if not b then return end a._my_city_id=b["city_id"]or
0 a._my_city_position=b["position"]a._converge_city_id=b["converge_city_id"]or 0 a._my_score=b["score"]or 0 a.
_legion_score=b["score_guild"]or 0 a._occupy_info={}a._my_legion_citys={}local c=b["arr_city"]or{}for d,e in pairs(c)do
if e and e["guild_id"]then local f=tonumber(d)local g=HuntDeerOccupyItem:new()g:updateStatus(e,f)a._occupy_info[f]=g if
g.is_mylegion then a._my_legion_citys[f]=true end end end a:setTraceEnemy(b["va_enemy"])end function regPushback(a)g.
network:regPushCallback(g.netConst.CS_HUNTDEER_REFRESH_CITY,function(b,c)a:onPushOccpuInfo(b,c)end,{})end function
onPushOccpuInfo(a,b)if not b then return end if not a._occupy_info then a._occupy_info={}end local c={}local d=b for e,f
in pairs(d)do local h=tonumber(e)if f and f["guild_id"]then local i=HuntDeerOccupyItem:new()i:updateStatus(f,h)a.
_occupy_info[h]=i else a._occupy_info[h]=nil end table.insert(c,h)end a._my_legion_citys={}for j,k in pairs(a.
_occupy_info)do if k.is_mylegion then a._my_legion_citys[j]=true end end sendNotification(g.noteConst.
NOTE_HUNTDEER_UPDATE_CITY,c)end function updateSignalCityOccupy(a,b,c)if not b then return end if not a._occupy_info
then a._occupy_info={}end local d=false if a._occupy_info[b]then if c then local e=a._occupy_info[b]if e.guild_id~=c.
guild_id or e.group_id~=c.group_id then d=true end else d=true end else if c then d=true end end if not d then return
end if c and c["guild_id"]then local f=HuntDeerOccupyItem:new()f:updateStatus(c,b)a._occupy_info[b]=f if f.is_mylegion
then a._my_legion_citys[b]=true end else a._occupy_info[b]=nil a._my_legion_citys[b]=false end sendNotification(g.
noteConst.NOTE_HUNTDEER_UPDATE_CITY,{b})end function getNeedReset(a)return a._need_reset end function
getOccupyItemByCityId(a,b)if a._occupy_info then return a._occupy_info[b]end end function setMyCityId(a,b,c)a.
_my_city_id=b if not c then a._my_pos_change=true end end function getMyCityId(a)return a._my_city_id end function
setMyCityPosition(a,b,c)a._my_city_position=b if not c then a._my_pos_change=true end end function getMyCityPosition(a)
return a._my_city_position end function setConvergeCityId(a,b)a._converge_city_id=b end function getConvergeCityId(a)
return a._converge_city_id end function getNextAttackTime(a)return a._next_attack_time end function setNextAttackTime(a,
b)a._next_attack_time=b end function getTraceRefreshTime(a)return a._trace_refresh_time end function
setTraceRefreshTime(a,b)a._trace_refresh_time=b end function addBuyTraceTimes(a,b)a._buy_trace_times=a._buy_trace_times+
(b or 0)a._trace_times_change=true a:updateRedState()end function getBuyTraceTimes(a)return a._buy_trace_times end
function getCostTraceTimes(a)return a._cost_trace_times end function addCostTraceTimes(a,b)a._cost_trace_times=a.
_cost_trace_times+(b or 0)a._trace_times_change=true a:updateRedState()end function getLeftTraceTimes(a)local b=g.
databaseManager.huntDeerConfigReader:getConfig()local c=b["free_num"]local d=a:getBuyTraceTimes()local e=a:
getCostTraceTimes()return math.max(c+d-e,0)end function getTraceTimesRed(a)local b=a:checkIsInOpenTime()if not b then
return false end local c=a:checkIsInStopTime()local d=a:getLeftTraceTimes()if c then local e,f=g.databaseManager.
huntDeerConfigReader:getOpenWeekDays()local h=a:getCurTimeWeek()if h==f then return false else return d>0 end else
return d>0 end end function getTodayAtkNum(a)return a._today_atk_num end function getTodayWinNum(a)return a.
_today_win_num end function successAttack(a,b,c)a._today_atk_num=a._today_atk_num+b if c then a._today_win_num=a.
_today_win_num+b end a._fight_num_change=true a:updateRedState()end function getMyScore(a)return a._my_score end
function addMyScore(a,b)a._my_score=a._my_score+b end function getMyLegionScore(a)return a._legion_score end function
addMyLegionScore(a,b)a._legion_score=a._legion_score+b end function getMyLegionCitys(a)return a._my_legion_citys end
function setTraceCityId(a,b,c)a._trace_city_id=b if not c then a._trace_pos_change=true end end function getTraceCityId(
a)return a._trace_city_id end function setTraceCityPosition(a,b,c)a._trace_city_position=b if not c then a.
_trace_pos_change=true end end function getTraceCityPosition(a)return a._trace_city_position end function getTraceEnemy(
a)return a._trace_enemy end function setTraceEnemy(a,b)if b and b["city_id"]and b["city_id"]>0 then a._trace_city_id=b[
"city_id"]a._trace_city_position=b["position"]a._trace_enemy=b else a._trace_city_id=nil a._trace_city_position=nil a.
_trace_enemy=nil end a._trace_pos_change=true end function getCurTimeWeek(a)local b=g.timeManager:getServerTime()local c
=g.timeUtil:getDateByTime(b)if c.wday==1 then return 7 else return c.wday-1 end end function checkIsInOpenTime(a)local b
,c=g.databaseManager.huntDeerConfigReader:getOpenWeekDays()local d=a:getCurTimeWeek()if d>=b and d<=c then if d==c then
local e=g.databaseManager.huntDeerConfigReader:getOpenDayStopTime()if e[1]and e[2]then local f=g.timeManager:
getServerTime()if f<e[2]then return true end else return true end else return true end end return false end function
checkIsInStopTime(a)local b=g.databaseManager.huntDeerConfigReader:getOpenDayStopTime()local c=g.timeManager:
getServerTime()if b[1]and b[2]then if c>=b[1]and c<=b[2]then return true end end end function checkNeedStopTime(a,b)if
not b or b<=0 then return false end local c=false local d=a:getCurTimeWeek()local e=g.databaseManager.huntDeerCityReader
:getRowById(b)local f=e["city_belong_award1_day"..d]if not f or#f<=0 then c=true end local h=false local i=g.
databaseManager.huntDeerConfigReader:getNoneOccupyRewardWeek()if i then for j,k in pairs(i)do if d==k then h=true break
end end end return not(c and h)end function checkIsInDoubleTime(a)local b=g.databaseManager.huntDeerConfigReader:
getDoubleWeekDays()local c=a:getCurTimeWeek()for d,e in pairs(b)do if c==e then return true end end return false end
function getThisWeekEndTime(a)local b,c=g.databaseManager.huntDeerConfigReader:getOpenWeekDays()local d=a:
getCurTimeWeek()if d>=b and d<=c then local e=c-d local f=g.timeUtil:getToday0AmTimeStamp(g.timeManager:getServerTime())
local h=g.databaseManager.huntDeerConfigReader:getOpenDayStopTime()if h[1]and h[2]then local i=g.timeUtil:getDateByTime(
h[2])return f+e*(24*3600)+i.hour*3600+i.min*60+i.sec else return f+(e+1)*(24*3600)-1 end end return 0 end function
getNextWeekOpenTime(a)local b,c=g.databaseManager.huntDeerConfigReader:getOpenWeekDays()local d=a:getCurTimeWeek()if d>=
c then local e=0 if b>d then e=b-d else e=b+7-d end local f=g.timeUtil:getToday0AmTimeStamp(g.timeManager:getServerTime(
))return f+(e)*(24*3600)end end function addTimer(a)local b=function()if a._cd_timer then g.timerManager:removeTimer(a.
_cd_timer)a._cd_timer=nil end end local c=function()b()a:addTimer()a:updateRedState()sendNotification(g.menuConst.
NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_HUNTDEER})end b()local d=g.timeManager:getServerTime()if a:
checkIsInOpenTime()then local e=a:getThisWeekEndTime()local f=g.timeUtil:checkTimeIsToday(e)if f and e>d then a.
_cd_timer=g.timerManager:addTimer(e-d,nil,c,1)end else local h=a:getNextWeekOpenTime()local i=g.timeUtil:
checkTimeIsToday(h)if i and h>d then a._cd_timer=g.timerManager:addTimer(h-d,nil,c,1)end end end function addStopTimer(a
)local b=function()if a._stop_timer then g.timerManager:removeTimer(a._stop_timer)a._stop_timer=nil end end local c=
function()b()a:addStopTimer()sendNotification(g.noteConst.NOTE_HUNTDEER_REFRESH_STOP)end b()local d=g.timeManager:
getServerTime()if a:checkIsInOpenTime()then local e=a:getThisWeekEndTime()local f=g.timeUtil:checkTimeIsToday(e)if not f
then return end local h=g.databaseManager.huntDeerConfigReader:getOpenDayStopTime()local i=0 if h[1]and h[2]then if h[1]
>d then i=h[1]-d elseif h[2]>d then i=h[2]-d end end if i>0 then a._stop_timer=g.timerManager:addTimer(i,nil,c,1)end end
end function checkCanShow(a)if g.mainData.userdata.huntdeer_close then return false end if g.mainData.openSwitchData:
isAlreadyOpen(g.openSwitchConst.NODE_120)then if a._team_id and a._team_id>0 then return true end end return false end
function isFunctionOpen(a)return not g.mainData.userdata.huntdeer_close end _B(_M,"updateRedState",530)function
getIsOpenTag(a)return g.mainData.configData:getConfig("huntdeer_is_open")end function setIsOpenTag(a,b)local c=a:
getIsOpenTag()if(c and g.timeUtil:checkTimeIsToday(c))and(b and g.timeUtil:checkTimeIsToday(b))then return end g.
mainData.configData:setConfig("huntdeer_is_open",b)sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.
menuConst.MAIN_TIPS_MENU_HUNTDEER})end function checkShowMainQucik(a)local b=a:checkCanShow()if b then local c=a:
checkIsInOpenTime()if c then local d=a:getIsOpenTag()if d and g.timeUtil:checkTimeIsToday(d)then return false else
return true end else return false end else return false end end end)_R("game/gamedata/HuntDeerTaskData",function(...)
module(...,_SC"BindableData",_PS)HuntDeerTaskDto=_RM"huntDeer.task.HuntDeerTaskDto"HuntDeerConst=_RC"HuntDeerConst"
_task_list=nil _B(_M,"ctor",223,"methodName",2,"fixedTimeRefreshData",171)function parseData(a,b)a:
push2FixedTimeRefreshData()if b==nil then return end a:taskUpdate(b)end function taskUpdate(a,b)a._task_list={}local c=g
.databaseManager.huntDeerTaskReader:getAllIds()for d,e in ipairs(c)do local f=HuntDeerTaskDto:new(e)a._task_list[e]=f
end for h,i in pairs(b)do local j=a._task_list[i]if j then j:updateStatus(HuntDeerConst.STATUS_COMPLETE)end end a:
updateRedState()end function getTaskById(a,b)return a._task_list[b]end function getAllTask(a)if not a._task_list then a.
_task_list={}local b=g.databaseManager.huntDeerTaskReader:getAllIds()for c,d in ipairs(b)do local e=HuntDeerTaskDto:new(
d)a._task_list[d]=e end end return a._task_list end function taskCompleted(a,b)if a._task_list[b]then a._task_list[b]:
updateStatus(HuntDeerConst.STATUS_COMPLETE)a:updateRedState()sendNotification(g.noteConst.NOTE_HUNTDEER_TASK_UPDATE)end
end function tasksCompleted(a,b)for c,d in ipairs(b)do if a._task_list[d]then a._task_list[d]:updateStatus(HuntDeerConst
.STATUS_COMPLETE)end end a:updateRedState()sendNotification(g.noteConst.NOTE_HUNTDEER_TASK_UPDATE)end function
checkHasTaskReward(a)if a._task_list then for b,c in pairs(a._task_list)do if c.status~=HuntDeerConst.STATUS_COMPLETE
then local d=c:getCompleteNum()local e=c.target_num if d>=e then return true end end end end return false end function
getAllRewardDto(a)local b={}b.ids={}b.rewards={}if a._task_list then for c,d in pairs(a._task_list)do if d.status~=
HuntDeerConst.STATUS_COMPLETE then local e=d:getCompleteNum()local f=d.target_num if e>=f then table.insert(b.ids,d.id)
for g,h in ipairs(d.rewards)do table.insert(b.rewards,h)end end end end end return b end function resetData(a)if a.
_task_list then for b,c in pairs(a._task_list)do c:resetTask()end end end _B(_M,"updateRedState",530,
"getOpenSwitchEnums",37)end)_R("game/gamedata/JobData",function(...)module(...,_SC"BindableData",_PS)JobSkillItem=_RM
"job.JobSkillItem"AttrConst=_RC"AttrConst"function ctor(a,...)super.ctor(a,...)a.jobSkillMap={}end function methodName(a
)return g.netConst.CS_JOB_GETINFO end function parseData(a,b)a:initJobSkill()a.jobLevel=b.job a.jobSubLevel=b.level a.
jobName=b.name local c=toarray(b.va_skill)for d,e in pairs(c)do a.jobSkillMap[d]:setData(e)end local f=toarray(b.
va_equip)for h,i in pairs(f)do a.jobSkillMap[i].formationPos=h end a.calculateFlag=true if g.mainData.halidomData.isok
then a.isok=true g.mainData.halidomData:setCalculateFlag()end g.mainData.heroFormationData:calculateArmAttrGiftAddAll()a
:checkRedPoint(true)end function init1(a)a:parseData({job=1,level=0,name=1,va_skill={},va_equip={}})a.isok=true end
function getJobName(a)local b=g.databaseManager.jobListReader:getRowById(a.jobName or 1)return b.jobname end function
initJobSkill(a,b)a.jobSkillMap={}local c=g.databaseManager.jobSkillReader:getAllIds()for d,e in ipairs(c)do local f=
JobSkillItem:new()local h=g.databaseManager.jobSkillReader:getRowById(e)f:setDBItem(h)a.jobSkillMap[e]=f end end
function getJobSkills(a)return a.jobSkillMap end _B(_M,"getAttr",2767)function getAttrList(a)a:_calculateAttr()return g.
attrUtil:getAttrList(a.attrMap)end _B(_M,"setCalculateFlag",114)function _calculateAttr(a)if(a.calculateFlag==true)then
g.mainData.halidomData:setCalculateFlag()a.attrMap={}for b=1,(tonumber(a.jobLevel)or 0)do local c=g.databaseManager.
jobListReader:getRowById(b)local d=a.jobLevel>b and c.level or a.jobSubLevel for e,f in ipairs(c.givenattr)do local h,i=
f[1],f[2]g.attrUtil:addAttr(a.attrMap,h,i*d)end end a.calculateFlag=false end end _B(_M,"saveAsShowValue",6566,
"calculateUnionAttr",3768)function getOpenSwitchEnums(a)return{g.openSwitchConst.NODE_163}end function toString(a)return
"JobData"end function checkJobSkillRedPoint(a)for b,c in pairs(a.jobSkillMap)do if c:checkRedPoint()then return true end
end return false end function getRedPoint(a)local b=false if a:checkJobSkillRedPoint()then b=true end if require(
"game.modules.job.JobProxy"):ins():isCanUpJob()then b=true end return b end function checkRedPoint(a,b)if not b and not
a.isok then return end local c=a:getRedPoint()sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.
menuConst.NOTE_JOB_UPGRADE_STATE,isShow=c})end function getJobDes(a)local b local c=g.databaseManager.jobListReader:
getDesList()for d,e in ipairs(c)do if a.jobLevel>e[1]or a:checkSubLevel(e[1])then b=e[2]else break end end return b end
function getJobHalidomGifts(a)if not a.isok then return{}end local b=g.databaseManager.jobListReader:getHalidomGiftList(
)local c=g.mainData.jobData.jobLevel local d={}for e,f in ipairs(b)do if c>f[1]or a:checkSubLevel(f[1])then table.
insert(d,f[2])end end return d end function checkSubLevel(a,b)b=b or a.jobLevel return b==a.jobLevel and a.jobSubLevel>=
g.databaseManager.jobListReader:getRowById(b).level end end)_R("game/gamedata/JointSkillCopyData",function(...)module(
...,seeall("game.gamedata.base.BaseMultiCopyData"),_PS)JointSkillCopyChapterInfoDto=_RM
"jointSkillCopy.struct.JointSkillCopyChapterInfoDto"_chapterDtoClass=JointSkillCopyChapterInfoDto _toStringName=
"JointSkillCopyData"_csMethodConst="CS_JOINTSKILL_COPY_GET_INFO"_chapterReaderKey="jointSkillCopyChapterReader"
_freeNumKey="jointSkillCopy_freeNum"_limitNumKey="jointSkillCopy_limitNum"_openSwitchNode="NODE_130"end)_R(
"game/gamedata/JointSkillData",function(...)module(...,_SC"BindableData",_PS)JointSkillItem=_RM
"jointSkill.item.JointSkillItem"function ctor(a,...)super.ctor(a,...)a.attrAllMap={}end _B(_M,"methodName",13)function
toString(a)return"JointSkillData"end function parseData(a,b)a:_initJointSkill()if next(b)then for c,d in ipairs(b[
"skillInfo"])do a.jointSkillMap[d.skill_id]:setData(d)end a.current_skill_id=b["current"]end a.calculateFlag=true end
function _initJointSkill(a)a.jointSkillMap={}local b=g.databaseManager.jointSkillInfoReader:getAllIds()for c,d in
ipairs(b)do local e=JointSkillItem:new()local f=g.databaseManager.jointSkillInfoReader:getRowById(d)e:setDBItem(f)a.
jointSkillMap[d]=e end end function updateJointSkillState(a)for b,c in pairs(a.jointSkillMap)do c:setActivateState()end
a:checkRedPoint()end function getJointSkillItem(a,b)for c,d in pairs(a.jointSkillMap)do if d.isActivate then if d.dbItem
.hero_id[1]==b then return d end for e,f in ipairs(d.dbItem["other_ids"])do if f==b then return d end end end end return
nil end function getJointSkillItem2(a,b)for c,d in pairs(a.jointSkillMap)do if d.dbItem.hero_id[1]==b then return d end
for e,f in ipairs(d.dbItem["other_ids"])do if f==b then return d end end end return nil end _B(_M,"setCalculateFlag",114
)function getAttr(a,b)a:_calculateAttr()return a.attrAllMap[b]or 0 end function _calculateAttr(a)if(a.calculateFlag==
true)then a.attrAllMap={}for b,c in pairs(a.jointSkillMap)do if(c.isActivate)then g.attrUtil:addAttrs(a.attrAllMap,c[
"progress_attrAllMap"])end end a.calculateFlag=false end end function checkRedPoint(a)sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.NOTE_JOINTSKILL_UPGRADE_STATE,isShow=a:getRedPoint()})end function
getRedPoint(a)for b,c in pairs(a.jointSkillMap or{})do if c:checkRedPoint()then return true end end return false end end
)_R("game/gamedata/JossData",function(...)module(...,_SC"BindableData",_PS)JossInfo=_RM"joss.JossInfo"infoMap=nil attrMap_master=nil armTypeInfoMap=nil masterLevel_Max=nil function ctor(a)super.ctor(a)a.infoMap={}a.armTypeInfoMap={}end function toString(a)return"JossData"end function methodName(a)
return"joss.getJossInfo"end function parseData(a,b)a.infoMap={}a.armTypeInfoMap={}local c=toarray(b)local d=g.
databaseManager.jossLvUpReader:getAllIds()for e,f in ipairs(d)do local h=JossInfo:new()local i=g.databaseManager.
jossLvUpReader:getRowById(f)h:init(i,c[f]or 0)a.infoMap[f]=h a.armTypeInfoMap[i["arm_type"]]=h end a.masterLevel_Max=g.
databaseManager.lvUpMasterReader:getMasterLevelMaxLimit(7)a:setCalculateFlag()end function getJossInfo(a,b)return a.
infoMap[b]end function getAttr(a,b)local c=a.armTypeInfoMap and a.armTypeInfoMap[b]or nil if(c)then local d=c.record[
"attr_key"]local e=c:getAttr(d)return{d,e}end end function getAttrMasterPer(a,b,c)a:calculateMasterAttr()local d=a.
attrMap_master[b]if(d)then return(d[c]or 0)/10000 end return 0 end function calculateMasterAttr(a)if(a.attrMap_master==
nil)then a.attrMap_master={}local b=a:getMasterLevel()local c=g.databaseManager.lvUpMasterReader:getAttr(7,b)for d,e in
ipairs(c)do local f,h,i=e[1],e[2],e[3]local j={}j[h]=i a.attrMap_master[f]=j end end end function getMasterLevel(a)local
b=nil for c,d in pairs(a.infoMap)do if(b==nil)then b=d["level"]else b=math.min(b,d["level"])end end local e=g.
databaseManager.lvUpMasterReader:getMasterLevel(7,b)return e end function getAllAttrInfo(a)local b={}local c={}for d,e
in pairs(a.infoMap)do local f=e.record["arm_type"]local h=e.record["attr_key"]local i=e:getAttr(h)table.insert(b,{f,h,i}
)end local j=a:getMasterLevel()c=g.databaseManager.lvUpMasterReader:getAttr(7,j)return b,c end function
setCalculateFlag(a)a.attrMap_master=nil end function getJossAttrPercent(a,b)if(a.joss_attr_percent_map==nil)then a.
joss_attr_percent_map={}for c,d in ipairs(g.mainData.userdata.currentConfig["joss_attr_percent"])do local e,f=d[1],d[2]/
10000 a.joss_attr_percent_map[e]=f end end return a.joss_attr_percent_map[b]or 0 end end)_R("game/gamedata/KingRoadData"
,function(...)module(...,seeall("game.gamedata.base.BaseMultiCopyData"),_PS)KingRoadChapterInfoDto=_RM
"kingRoad.KingRoadChapterInfoDto"_chapterDtoClass=KingRoadChapterInfoDto _toStringName="KingRoadData"_csMethodConst=
"CS_KINGROAD_GETINFO"_chapterReaderKey="kingRoadCopyChapterReader"_autoUnlockNextChapter=false _openSwitchNode=
"NODE_105"_today_unlock_num=0 function parseData(a,b)a._copy_data={}if b then local c=b["va_copy"]or{}for d,e in pairs(c
)do d=tonumber(d)local f=a:_createChapterDto()f:setData(d,e)a._copy_data[d]=f end a:updateRedState()a._today_unlock_num=
b["pass_num"]or 0 end a:push2FixedTimeRefreshData()end function fixedTimeRefreshData(a)a._today_unlock_num=0 a:
updateRedState()end function getTodayUnlockNum(a)return a._today_unlock_num end function addTodayUnlockNum(a,b)a.
_today_unlock_num=a._today_unlock_num+b end function getRedTag(a)return g.mainData.configData:getConfig(
"kingroad_red_tag")end function setRedTag(a,b)g.mainData.configData:setConfig("kingroad_red_tag",b)a:updateRedState()end
function updateRedState(a)local b=false if g.festivalManager:isOpen(g.festivalConst.ACTIVITY_KINGROAD)then if g.mainData
.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_105)then b=a:isBoxRewardCanGet()if not b then local c=a:getRedTag()
local d=false if c==nil or type(c)=="boolean"then d=true elseif type(c)=="number"then d=not g.timeUtil:checkTimeIsToday(
c)end if d then local e=g.databaseManager.kingRoadCopyChapterReader:getAllIds()for f,h in pairs(e)do if not a:
checkChapterIsFinished(h)then b=true break end end end end end end sendNotification(g.menuConst.
NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_WANGZHEZHENGCHENG,isShow=b,isAct=true})end end)_R(
"game/gamedata/LegionBattleData",function(...)module(...,_SC"BindableData",_PS)LegionConst=_RC"LegionConst"
LegionBattleCityItem=_RM"legionBattle.map.item.LegionBattleCityItem"_attack_team_info=nil _all_war_info=nil
_all_city_map_info=nil _all_city_sign_info=nil _battle_number_info=nil _city_sign_number_info=nil _lst_war_info=nil
function methodName(a)return g.netConst.CS_LEGION_BATTLE_CITYLIST end _B(_M,"methodArgs",37)function toString(a)return
"LegionBattleData"end _B(_M,"ctor",1021)function regScUpdateUser(a)local b=function(b)a:addBattleNum(b)end g.network:
regPushCallback(g.netConst.CS_LEGION_BATTLE_ADDNUM,b)local c=function(b)a:subBattleNum(b)end g.network:regPushCallback(g
.netConst.CS_LEGION_BATTLE_SUBNUM,c)local d=function(b)a:clearCityItem(b)end g.network:regPushCallback(g.netConst.
CS_LEGION_BATTLE_CLEAR_CITY,d)end function parseData(a,b)a:createCityMapInfo(b)a:push2FixedTimeRefreshData()if a._isReg
==nil then a:regPushback()a._isReg=true end end _B(_M,"fixedTimeRefreshData",2,"updateRedState",2)function
getWarInfoByCityId(a,b)if not b or not a._all_war_info then return nil end return a._all_war_info[b]end function
AddNewWarInfo(a,b,c)if not b or not c then return end if not a._all_war_info then a._all_war_info={}end local d=g.
mainData.legionData:getGuildID()or 0 local e={}local f=0 local h=a:getSignUpListInfoByCityId(b)or{}local i=#h for j,k in
pairs(c)do local l=false local m=k["attack_guild"]local n=k["defend_guild"]local o=tonumber(j)if 2==o then if m and n
then l=true else if i==3 then l=true end end else l=true end if l and(m or n)then local p={}if k["is_over"]then p[
"is_over"]=true p["winner"]=k["winner"]else p["is_over"]=false end if m then p["attack_guild"]=m["guild_id"]p[
"attack_guildname"]=m["guild_name"]p["attack_fight_force"]=m["fight_force"]end if n then p["defend_guild"]=n["guild_id"]
p["defend_guildname"]=n["guild_name"]p["defend_fight_force"]=n["fight_force"]end p["city_id"]=b p["round"]=o a:
setAttackTeamGuildID(b,o,p["attack_guild"])local q=p["attack_guild"]or 0 local r=p["defend_guild"]or 0 local s=false if
d==q or d==r then s=true end p["is_my_fight"]=s e[o]=p end f=math.max(f,o)end if f==1 and e and i==3 then local t=f+1
local u=e[f]if h and u then for v,w in pairs(h)do if w.guild_id~=u.attack_guild and w.guild_id~=u.defend_guild then
local x={}x["defend_guild"]=w["guild_id"]x["defend_guildname"]=w["guild_name"]x["defend_fight_force"]=w["fight_force"]x[
"city_id"]=b x["round"]=t x["is_over"]=false if u["is_over"]then local y=u["winner"]x["attack_guild"]=y if y==u[
"attack_guild"]then x["attack_guildname"]=u["attack_guildname"]x["attack_fight_force"]=u["attack_fight_force"]elseif y==
u["defend_guild"]then x["attack_guildname"]=u["defend_guildname"]x["attack_fight_force"]=u["defend_fight_force"]end end
a:setAttackTeamGuildID(b,t,x["attack_guild"])local z=x["attack_guild"]or 0 local A=x["defend_guild"]or 0 local B=false
if d==z or d==A then B=true end x["is_my_fight"]=B e[t]=x end end end end a._all_war_info[b]=e end function
getLstWarInfoByCityId(a,b)if not b or not a._lst_war_info then return nil end return a._lst_war_info[b]end function
addLstNewWarInfo(a,b,c)if not b or not c then return end if not a._lst_war_info then a._lst_war_info={}end local d={}for
e,f in pairs(c)do local g=tonumber(e)local h={}local i=f["attack_guild"]if i then h["attack_guild"]=i["guild_id"]h[
"attack_guildname"]=i["guild_name"]h["attack_fight_force"]=i["fight_force"]end local j=f["defend_guild"]if j then h[
"defend_guild"]=j["guild_id"]h["defend_guildname"]=j["guild_name"]h["defend_fight_force"]=j["fight_force"]end if i or j
then h["city_id"]=b h["round"]=g d[g]=h end end a._lst_war_info[b]=d end function clearWarInfo(a)a._lst_war_info=nil a.
_all_war_info=nil end function setSignUpListInfo(a,b,c)if not b or not c then return end local d=c["selfPoint"]local e=c
["signUpGuild"]a._task_point=d or 0 if not a._all_sign_info then a._all_sign_info={}end local f={}a._all_sign_info[b]=e
if next(f)~=nil then a._all_sign_info[b][#(a._all_sign_info[b])+1]=f end end function AddMySignCity(a,b)if not a.
_all_sign_info then a._all_sign_info={}end if a._all_sign_info[b]==nil then a._all_sign_info[b]={}end for c,d in pairs(a
._all_sign_info[b])do if d.guild_id==g.mainData.legionData:getGuildID()then return end end local e={}e["guild_name"]=g.
mainData.legionData:getGuildName()e["fight_force"]=g.mainData.legionData:getGuildFightForce()e["guild_id"]=g.mainData.
legionData:getGuildID()e["guild_level"]=g.mainData.legionData:getGuildLevel()e["point"]=a._task_point a._all_sign_info[b
][#a._all_sign_info[b]+1]=e end function getSignUpListInfoByCityId(a,b)if b==nil then return nil end if not a.
_all_sign_info then a._all_sign_info={}end return a._all_sign_info[b]end function getHadSignedLegionsNum(a,b)return#a.
_all_sign_info[b]end function getIsAttackTeam(a,b,c,d)local e=a:getAttackTeamGuildID(b,c)if e and d and d==e then return
true end end function setAttackTeamGuildID(a,b,c,d)if not b or not c or not d then return end if not a._attack_team_info
then a._attack_team_info={}end if not a._attack_team_info[b]then a._attack_team_info[b]={}end a._attack_team_info[b][c]=
d end function getAttackTeamGuildID(a,b,c)if a._attack_team_info and a._attack_team_info[b]and a._attack_team_info[b][c]
then return a._attack_team_info[b][c]end end function createCityMapInfo(a,b)a._all_city_map_info={}local c=g.
databaseManager.clanBattleCityReader:getAllIds()for d,e in ipairs(c)do local f=LegionBattleCityItem:new()f:setData(g.
databaseManager.clanBattleCityReader:getClanBattleCityByID(e))a._all_city_map_info[e]=f end for h,i in pairs(type(b)==
"table"and b or{})do a._all_city_map_info[tonumber(h)]:updateStatus(i)end end function getAllCityMapInfo(a)return a.
_all_city_map_info end function getCityInfoById(a,b)if b~=nil and a._all_city_map_info~=nil and a._all_city_map_info[b]
~=nil then return a._all_city_map_info[b]end return nil end function getCityInfoByGuideId(a,b)local c={}for d,e in
pairs(a._all_city_map_info)do if e.guild_id==b then c[d]=e end end return c end function initBattleNumberInfo(a,b,c)a.
_battle_number_info={}if not b or not c then return end for d,e in pairs(b)do d=tonumber(d)if not a._battle_number_info[
d]then a._battle_number_info[d]={}end local f={}for h,i in pairs(e)do h=tonumber(h)f[h]=i end a._battle_number_info[d][c
]=f end print(g.util:tableToString(a._battle_number_info))sendNotification(g.noteConst.NOTE_LEGION_BATTLE_UPDATE_VSNUM)
end function clearBattleNumberInfo(a)a._battle_number_info={}end function getBattleNumberInfo(a)return a.
_battle_number_info end function getBattleNumberInfoByCityId(a,b,c)if not b or not c then return end if a.
_battle_number_info and a._battle_number_info[b]then return a._battle_number_info[b][c]end end function addBattleNum(a,b
)if not b then return end if not a._battle_number_info then a._battle_number_info={}end local c=b["city_id"]local d=b[
"round"]local e=b["guild_id"]if c and d and e then if not a._battle_number_info[c]then a._battle_number_info[c]={}end if
not a._battle_number_info[c][d]then a._battle_number_info[c][d]={}end local f=a._battle_number_info[c][d][e]or 0 a.
_battle_number_info[c][d][e]=f+1 print(g.util:tableToString(a._battle_number_info))local h={}h["city_id"]=c
sendNotification(g.noteConst.NOTE_LEGION_BATTLE_UPDATE_VSNUM,h)end end function subBattleNum(a,b)if not b then return
end if not a._battle_number_info then a._battle_number_info={}end local c=b["city_id"]local d=b["round"]local e=b[
"guild_id"]if c and d and e then if not a._battle_number_info[c]then a._battle_number_info[c]={}end if not a.
_battle_number_info[c][d]then a._battle_number_info[c][d]={}end local f=a._battle_number_info[c][d][e]or 0 a.
_battle_number_info[c][d][e]=math.max(f-1,0)print(g.util:tableToString(a._battle_number_info))local h={}h["city_id"]=c
sendNotification(g.noteConst.NOTE_LEGION_BATTLE_UPDATE_VSNUM,h)end end _B(_M,"getOpenSwitchEnums",690)function
regPushback(a)g.network:regPushCallback(a:pushMethodName(),function(b,c)a:onPushReceiveData(b,c)end,{})end function
onPushReceiveData(a,b,c)for d,e in pairs(b)do a._all_city_map_info[tonumber(d)]:updateStatusPush(e)end g.mainData.
legionBattleSignData:setOccupiedInfo(a:getCityInfoByGuideId(g.mainData.legionData:getGuildID()))sendNotification(g.
noteConst.NOTE_LEGION_BATTLE_PUSH_MAP)sendNotification(g.noteConst.NOTE_LEGION_BATTLE_STATE_CHANGE)end function
pushMethodName(a)return g.netConst.CS_LEGION_BATTLE_PUSH_MAP end function clearCityItem(a,b)if not b then return end
local c=b[1]if c then c=tonumber(c)if a._all_city_map_info and a._all_city_map_info[tonumber(c)]then local d=a.
_all_city_map_info[tonumber(c)]d:setData(d.dbItem)local e={}e["city_id"]=c sendNotification(g.noteConst.
NOTE_LEGION_BATTLE_PUSH_MAP,e)end end end function getCitySignNumberInfo(a)return a._city_sign_number_info end function
getSignNumberByCity(a,b)if b and a._city_sign_number_info then return a._city_sign_number_info[b]end end function
setCitySignNumberInfo(a,b)if not b then return end a._city_sign_number_info={}for c,d in pairs(b)do local e=tonumber(c)a
._city_sign_number_info[e]=tonumber(d)end sendNotification(g.noteConst.NOTE_LEGION_UPDATE_CITY_SIGN_NUMBER)end function
clearCitySignNumberInfo(a)a._city_sign_number_info=nil end function getTaskPoint(a)return a._task_point end function
getSignFailTag(a)return g.mainData.configData:getConfig("legion_battle_sign_panel_tag")end function setSignFailTag(a,b)
local c=a:getSignFailTag()if c~=b then g.mainData.configData:setConfig("legion_battle_sign_panel_tag",b)end end end)_R(
"game/gamedata/LegionBattleFightData",function(...)module(...,_SC"BindableData",_PS)LegionConst=_RC"LegionConst"
_attack_info=nil _my_team_info=nil _my_team_key=nil _enemy_team_info=nil _enemy_team_key=nil _fight_end_info=nil
_buy_info=nil _city_id=nil _round=nil _cur_fight_num=nil _streak_data=nil _kill_data=nil _hide_introduce_tag=nil
_box_reward_data=nil _is_lock=nil function methodName(a)return g.netConst.CS_LEGION_BATTLE_GET_BASEINFO end _B(_M,
"methodArgs",37)function toString(a)return"LegionBattleFightData"end _B(_M,"ctor",1021)function regScUpdateUser(a)local
b=function(b)a:addTeamInfo(b)end g.network:regPushCallback(g.netConst.CS_LEGION_BATTLE_ADD_TEAM,b)local c=function(b)a:
removeTeamInfo(b)end g.network:regPushCallback(g.netConst.CS_LEGION_BATTLE_REMOVE_TEAM,c)local d=function(b)a:
addAttackInfo(b)end g.network:regPushCallback(g.netConst.CS_LEGION_BATTLE_PUSH_FIGHT,d)local e=function(b)a:
handlerFightEnd(b)end g.network:regPushCallback(g.netConst.CS_LEGION_BATTLE_FIGHT_END,e)local f=function(b)a:
pushAllTeamInfo(b)end g.network:regPushCallback(g.netConst.CS_LEGION_BATTLE_PUSH_QUEUE,f)end function parseData(a,b)a:
push2FixedTimeRefreshData()a:updateBaseInfo(b)a:updateTimeState()a:updateRedState()end function fixedTimeRefreshData(a)a
:updateTimeState()end function updateBaseInfo(a,b)a._box_reward_data={}if type(b)~="table"then return end for c,d in
pairs(b)do c=tonumber(c)if c and type(d)=="table"then if not a._box_reward_data[c]then a._box_reward_data[c]={}end for e,f in pairs(d)do if f~=nil then a.
_box_reward_data[c][f]=true end end end end end _B(_M,"setCityId",552,"setRound",564)function pushAllTeamInfo(a,b)if not b or
not a._city_id or not a._round then return end local c=b["attack_queue"]local d=b["defend_queue"]if c and d then a:
clearTeamListByCity(a._city_id,a._round)a:initTeamByCityAndRound(a._city_id,a._round,c,d)a._is_lock=true
sendNotification(g.noteConst.NOTE_LEGION_BATTLE_RESET_TEAM)end end function addAttackInfo(a,b)if not b or not a._city_id
or not a._round then return end if not a._attack_info then a._attack_info={}end if not a._attack_info[a._city_id]then a.
_attack_info[a._city_id]={}end if not a._attack_info[a._city_id][a._round]then a._attack_info[a._city_id][a._round]={}
end if not a._streak_data then a._streak_data={}end if not a._streak_data[a._city_id]then a._streak_data[a._city_id]={}
end if not a._streak_data[a._city_id][a._round]then a._streak_data[a._city_id][a._round]={}end local c=b["num"]if not c
then return end local d={}local e={}local f=1 local h=2 local i=g.mainData.legionData:getGuildID()local j=g.mainData.
legionBattleData:getIsAttackTeam(a._city_id,a._round,i)if j then d["my_uid"]=b["attack_uid"]d["enemy_uid"]=b[
"defend_uid"]d["my_max_hp"]=b["attack_max_hp"]d["enemy_max_hp"]=b["defend_max_hp"]else d["my_uid"]=b["defend_uid"]d[
"enemy_uid"]=b["attack_uid"]d["my_max_hp"]=b["defend_max_hp"]d["enemy_max_hp"]=b["attack_max_hp"]f=2 h=1 end local k=
function(a)local b={}local c={}local d=0 for e,f in pairs(a)do local g={}g["htid"]=f["htid"]g["awake_rank"]=f[
"awake_rank"]g["awake_level"]=f["awake_level"]g["dress_id"]=f["dress_id"]c[tonumber(e)]=g local h=f["curHp"]d=d+h end b[
"hp"]=d b["pos_info"]=c return b end local l=b["va_round"]or{}for m,n in pairs(l)do local o=m-1 local p=n[f]local q=k(p)
local r=n[h]local s=k(r)local t={}t["my_hp"]=q["hp"]t["my_pos_info"]=q["pos_info"]t["enemy_hp"]=s["hp"]t[
"enemy_pos_info"]=s["pos_info"]local u=o-1 local v=e[u]if v then local w={}local x=v["my_pos_info"]local y=q["pos_info"]
for z,A in pairs(x)do if not y[z]then w[z]=A end end local B={}local C=v["enemy_pos_info"]local D=s["pos_info"]for E,F
in pairs(C)do if not D[E]then B[E]=F end end t["my_death_info"]=w t["enemy_death_info"]=B end e[o]=t end d["round_info"]
=e d["round_num"]=math.max(#l-1,0)local G=true local H=d["enemy_uid"]if b["winner"]==d["enemy_uid"]then G=false H=d[
"my_uid"]end d["loser"]=H d["is_win"]=G d["winner"]=b["winner"]local I=0 local J=d["winner"]if b["va_streak"]then I=b[
"va_streak"][tostring(J)]d["is_streak"]=true local K=a._streak_data[a._city_id][a._round][J]if K then K["streak"]=I else
local L={}local M=a:getUserInfoByUid(a._city_id,a._round,J,not G)if M then for N,O in pairs(M)do L[N]=O end end L[
"streak"]=I a._streak_data[a._city_id][a._round][J]=L end end d["streak_num"]=I if b["is_exit"]and b["is_exit"]>0 then d
["is_exit"]=true end a._attack_info[a._city_id][a._round][c]=d local P=b["hexakill"]if P then a:
initKillDataByCityAndRound(a._city_id,a._round,J,P)end local Q={}Q["num"]=c sendNotification(g.noteConst.
NOTE_LEGION_BATTLE_NEW_FIGHT,Q)end function initKillDataByCityAndRound(a,b,c,d,e)if not b or not c then return end if
not a._kill_data then a._kill_data={}end if not a._kill_data[b]then a._kill_data[b]={}end if not a._kill_data[b][c]then
a._kill_data[b][c]={}end if not d or not e then return end local f=e["totalDamage"]local g=e["arrDamage"]if g and f then
local h={}h["total_damage"]=f h["array_damage"]=g a._kill_data[b][c][d]=h end end function clearAttackInfo(a,b,c)if not
b or not c then return end if a:checkIsHaveData(a._attack_info,b,c)then a._attack_info[b][c]={}end if a:checkIsHaveData(
a._streak_data,b,c)then a._streak_data[b][c]={}end if a:checkIsHaveData(a._kill_data,b,c)then a._kill_data[b][c]={}end a
._cur_fight_num=nil end function setCurStartFightNum(a,b)a._cur_fight_num=b end function getCurFightNum(a)return a.
_cur_fight_num end _B(_M,"getAttackInfoByCity",4321,"getAttackInfoByFightNum",3967)function setStreakList(a,b,c,d)if not
a._streak_data then a._streak_data={}end if not a._streak_data[b]then a._streak_data[b]={}end a._streak_data[b][c]={}if
b and c and d then for e,f in pairs(d)do e=tonumber(e)local g=a:getUserInfoByUid(b,c,e)if not g then g=a:
getUserInfoByUid(b,c,e,true)end if g then local h={}for i,j in pairs(g)do h[i]=j end h["streak"]=tonumber(f)a.
_streak_data[b][c][e]=h end end end end _B(_M,"getStreakDataByCityAndRound",3646,"getStreakDataByUid",4141,
"getKillDataByUid",4140,"sortTeamFunc",5009)function initTeamByCityAndRound(a,b,c,d,e)if not b or not c or not d or not
e then return end local f=g.mainData.legionData:getGuildID()local h=g.mainData.legionBattleData:getIsAttackTeam(b,c,f)
local i={}local j={}if h then i=d j=e else i=e j=d end a:initTeamInfo(b,c,i)a:initTeamInfo(b,c,j,true)end function
initTeamDataByCity(a,b)local c=function(a)local c=true if a and a[b]then c=false return c else if not a then a={}end if
not a[b]then a[b]={}end return c,a end end local d,e=c(a._my_team_info)if d then a._my_team_info=e end local f,g=c(a.
_my_team_key)if f then a._my_team_key=g end local h,i=c(a._enemy_team_info)if h then a._enemy_team_info=i end local j,k=
c(a._enemy_team_key)if j then a._enemy_team_key=k end end _B(_M,"checkIsHaveData",4031,"getNeedTeamInfoByData",7947)
function initTeamInfo(a,b,c,d,e)if not b or not c or not d then return end local f=function(a)if not a then return end
local b={}for c,d in pairs(a)do b[c]=d end return b end a:initTeamDataByCity(b)local g,h=a:getNeedTeamInfoByData(d)local
i=function(b,c)local d=f(b)local e=f(c)local i=g local j=h local k=false for l,m in pairs(e)do local n=m["uid"]if not g[
n]then table.insert(j,m)k=true end end for o,p in pairs(d)do i[o]=p end if k then table.sort(j,a.sortTeamFunc)end return
i,j end if e then if a:checkIsHaveData(a._enemy_team_info,b,c)then local j,k=i(a._enemy_team_info[b][c],a.
_enemy_team_key[b][c])a._enemy_team_info[b][c]=j a._enemy_team_key[b][c]=k else a._enemy_team_info[b][c]=g a.
_enemy_team_key[b][c]=h end else if a:checkIsHaveData(a._my_team_info,b,c)then local l,m=i(a._my_team_info[b][c],a.
_my_team_key[b][c])a._my_team_info[b][c]=l a._my_team_key[b][c]=m else a._my_team_info[b][c]=g a._my_team_key[b][c]=h
end end end function addTeamInfo(a,b)if not b then return end if a._is_lock then return end local c=a._city_id local d=a
._round if not c or not d then return end local e=true local f=b["guild_id"]local h={}local i={}a:initTeamDataByCity(c)
if g.mainData.legionData:getGuildID()==tonumber(f)then e=false if not a:checkIsHaveData(a._my_team_info,c,d)then a.
_my_team_key[c][d]={}a._my_team_info[c][d]={}end h=a._my_team_info[c][d]i=a._my_team_key[c][d]else if not a:
checkIsHaveData(a._enemy_team_info,c,d)then a._enemy_team_key[c][d]={}a._enemy_team_info[c][d]={}end h=a.
_enemy_team_info[c][d]i=a._enemy_team_key[c][d]end local j=b["uid"]local k,l=a:getNeedTeamInfoByData({b})local m=k[j]
local n=l[1]local o=false if h[j]then local p=h[j]local q=p["enter_time"]h[j]=m if q~=b["enter_time"]then local r=a:
getUserRankByUid(c,d,j,e)i[r]=n table.sort(i,a.sortTeamFunc)local s=a:getUserRankByUid(c,d,j,e)o=true local t=math.min(r
,s)local u={}u["is_add"]=o u["index"]=t u["is_enemy"]=e u["need_reset"]=o sendNotification(g.noteConst.
NOTE_LEGION_BATTLE_UPDATE_TEAM,u)end else local v=#i local w=0 if v>0 then local x=i[v]local y=x["enter_time"]if y>b[
"enter_time"]then i[v+1]=n table.sort(i,a.sortTeamFunc)w=a:getUserRankByUid(c,d,j,e)o=true else w=v+1 i[w]=n end else w=
1 i[w]=n end h[j]=m local z={}z["is_add"]=true z["index"]=w z["is_enemy"]=e z["need_reset"]=o sendNotification(g.
noteConst.NOTE_LEGION_BATTLE_UPDATE_TEAM,z)end end function removeTeamInfo(a,b)if not b then return end if a._is_lock
then return end local c=a._city_id local d=a._round if not c or not d then return end local e=true local f=b["uid"]local
h=0 local i={}local j={}local k=nil a:initTeamDataByCity(c)local l=b["guild_id"]if g.mainData.legionData:getGuildID()==
tonumber(l)then e=false if a:checkIsHaveData(a._my_team_info,c,d)then k=a._my_team_info[c][d][f]end i=a._my_team_info[c]
[d]j=a._my_team_key[c][d]else if a:checkIsHaveData(a._enemy_team_info,c,d)then k=a._enemy_team_info[c][d][f]end i=a.
_enemy_team_info[c][d]j=a._enemy_team_key[c][d]end h=a:getUserRankByUid(c,d,f,e)if i and j and k then table.remove(j,h)i
[f]=nil local m={}m["is_remove"]=true m["index"]=h m["is_enemy"]=e m["need_reset"]=false sendNotification(g.noteConst.
NOTE_LEGION_BATTLE_UPDATE_TEAM,m)end end function clearTeamListByCity(a,b,c)if not b or not c then return end a._is_lock
=nil if a:checkIsHaveData(a._my_team_info,b,c)then a._my_team_info[b][c]={}a._my_team_key[b][c]={}end if a:
checkIsHaveData(a._enemy_team_info,b,c)then a._enemy_team_info[b][c]={}a._enemy_team_key[b][c]={}end end function
getUserInfoByUid(a,b,c,d,e)if e then return a:getTeamEnemyUserInfoByUid(b,c,d)else return a:getMyTeamUserInfoByUid(b,c,d
)end end function getUserInfoByIndex(a,b,c,d,e)if e then return a:getEnemyTeamUserInfoByIndex(b,c,d)else return a:
getMyTeamUserInfoByIndex(b,c,d)end end function getTeamNumber(a,b,c,d)if d then return a:getEnemyTeamNumber(b,c)else
return a:getMyTeamNumber(b,c)end end function getKeyDataByCityAndRound(a,b,c,d)if d then return a:
getEnemyTeamKeyByCityAndRound(b,c)else return a:getTeamKeyByCityAndRound(b,c)end end function getUserRankByUid(a,b,c,d,e
)if e then return a:getEnemyUserRankByUid(b,c,d)else return a:getMyUserRankByUid(b,c,d)end end function getMyTeamNumber(
a,b,c)if not b or not c then return end if a:checkIsHaveData(a._my_team_key,b,c)then return#a._my_team_key[b][c]end end
function getMyTeamUserInfoByUid(a,b,c,d)if not b or not c or not d then return end if a:checkIsHaveData(a._my_team_info,
b,c)then return a._my_team_info[b][c][d]end end function getMyTeamUserInfoByIndex(a,b,c,d)if not b or not c or not d
then return end if a:checkIsHaveData(a._my_team_key,b,c)then local e=a._my_team_key[b][c][d]if e then local f=e["uid"]
return a:getMyTeamUserInfoByUid(b,c,f)end end end function getTeamKeyByCityAndRound(a,b,c)if not b or not c then return
end if a._my_team_key and a._my_team_key[b]then return a._my_team_key[b][c]end end function getMyUserRankByUid(a,b,c,d)
if not b or not c or not d then return end if a:checkIsHaveData(a._my_team_key,b,c)then for e,f in ipairs(a._my_team_key
[b][c])do local g=f["uid"]if d==g then return e end end end end function getTeamEnemyUserInfoByUid(a,b,c,d)if not b or
not c or not d then return end if a:checkIsHaveData(a._enemy_team_info,b,c)then return a._enemy_team_info[b][c][d]end
end function getEnemyTeamUserInfoByIndex(a,b,c,d)if not b or not c or not d then return end if a:checkIsHaveData(a.
_enemy_team_key,b,c)then local e=a._enemy_team_key[b][c][d]if e then local f=e["uid"]return a:getTeamEnemyUserInfoByUid(
b,c,f)end end end function getEnemyTeamKeyByCityAndRound(a,b,c)if not b or not c then return end if a._enemy_team_key
and a._enemy_team_key[b]then return a._enemy_team_key[b][c]end end function getEnemyUserRankByUid(a,b,c,d)if not b or
not c or not d then return end if a:checkIsHaveData(a._enemy_team_key,b,c)then for e,f in ipairs(a._enemy_team_key[b][c]
)do local g=f["uid"]if d==g then return e end end end end function getEnemyTeamNumber(a,b,c)if not b or not c then
return end if a:checkIsHaveData(a._enemy_team_key,b,c)then return#a._enemy_team_key[b][c]end end function
handlerFightEnd(a,b)if not b then return end a:setFightEndByCityAndRound(a._city_id,a._round)local c=false local d=b[
"winner"]local e=g.mainData.legionData:getGuildID()if d then if e==d then c=true end local f={}local h=g.mainData.
legionBattleData:getWarInfoByCityId(a._city_id)if h and h[a._round]then local i=h[a._round]i["is_over"]=true i["winner"]
=d if a._round==1 then local j=h[2]if j then local k=i["attack_guildname"]local l=i["attack_fight_force"]if d==i[
"defend_guild"]then k=i["defend_guildname"]l=i["defend_fight_force"]end local m=false if e==d then m=true end j[
"attack_guild"]=d j["attack_guildname"]=k j["is_my_fight"]=m j["attack_fight_force"]=l g.mainData.legionBattleData:
setAttackTeamGuildID(a._city_id,2,d)end end end local n={}n["city_id"]=a._city_id n["round"]=a._round n["is_win"]=c n[
"end_data"]=a:getFightEndData(a._city_id,a._round,b)or{}sendNotification(g.noteConst.NOTE_LEGION_BATTLE_FIGHT_END,n)end
end function getFightEndData(a,b,c,d)if not b or not c or not d then return end local e=d["attackTop"]or{}local f=d[
"defendTop"]or{}local h=d["winner"]local i=g.databaseManager.clanBattleCityReader:getMaxBattlePeople(b)local j=g.
mainData.legionBattleData:getWarInfoByCityId(b)if h and j and j[c]then local k=j[c]local l=a:getTeamNumber(b,c)or 0
local m=a:getTeamNumber(b,c,true)or 0 local n=false local o=0 local p=0 if g.mainData.legionData:getGuildID()==h then n=
true o=math.min(l,i)p=math.min(m,i)else p=math.min(l,i)o=math.min(m,i)end local q=k["defend_guild"]local r=true local s=
e local t=f if h==q then r=false s=f t=e end local u=function(a)local b={}if a then b["guild_name"]=k["attack_guildname"
]b["guild_id"]=k["attack_guild"]b["fight_force"]=k["attack_fight_force"]else b["guild_name"]=k["defend_guildname"]b[
"guild_id"]=k["defend_guild"]b["fight_force"]=k["defend_fight_force"]end return b end local v=function(d,e)local f={}if
not d then return f end local h=true local i=g.mainData.legionData:getGuildID()local j=g.mainData.legionBattleData:
getIsAttackTeam(b,c,i)if e then if j then h=false end else if not j then h=false end end for k,l in pairs(d)do k=
tonumber(k)local m={}local n=a:getUserInfoByUid(b,c,k,h)or{}for o,p in pairs(n)do m[o]=p end m["damage"]=l table.insert(
f,m)end local q=function(a,b)return a["damage"]>b["damage"]end table.sort(f,q)return f end local w=u(r)w["number"]=o w[
"max_num"]=i w["damage_array"]=v(s,r)local x=u(not r)x["number"]=p x["max_num"]=i x["damage_array"]=v(t,not r)local y={}
y["win"]=w y["lose"]=x return y end end function setFightEndByCityAndRound(a,b,c)if not b or not c then return end if
not a._fight_end_info then a._fight_end_info={}end if not a._fight_end_info[b]then a._fight_end_info[b]={}end a.
_fight_end_info[b][c]=true end function setBuyInfoByIdAndRound(a,b,c,d)if not a._buy_info then a._buy_info={}end if not
b or not c or not d then return end if not a._buy_info[b]then a._buy_info[b]={}end local e={}e["inspirate"]=d[
"inspirate"]e["buyStreak"]=d["buyStreak"]e["lst_inspire_time"]=d["lst_inspire_time"]a._buy_info[b][c]=e end function
getBuyInfoByIdAndRound(a,b,c)if not b or not c then return end if a._buy_info and a._buy_info[b]then return a._buy_info[
b][c]end end function addInspirate(a,b,c,d)if not b or not c or not d then return end if not a._buy_info then a.
_buy_info={}end if not a._buy_info[b]then a._buy_info[b]={}end if not a._buy_info[b][c]then a._buy_info[b][c]={}end
local e=g.timeManager:getServerTime()local f=a._buy_info[b][c]or{}local h=f["inspirate"]or 0 f["inspirate"]=h+d f[
"lst_inspire_time"]=e a._buy_info[b][c]=f end function addBuyStreak(a,b,c,d)if not b or not c or not d then return end
if not a._buy_info then a._buy_info={}end if not a._buy_info[b]then a._buy_info[b]={}end local e=a._buy_info[b][c]or{}
local f=e["buyStreak"]or 0 e["buyStreak"]=f+d a._buy_info[b][c]=e end function initCdTimer(a)a:removeCdTimer()local b=g.
timeManager:getServerTime()local c=require("game.modules.legionBattle.LegionBattleProxy"):ins()local d,e,f,h,i=c:
getAllBattleFightTimer()local j=0 if f>b then j=f-b elseif b<h then j=h-b end local k=function()a:removeCdTimer()
sendNotification(g.noteConst.NOTE_LEGION_BATTLE_STATE_CHANGE)end if j>0 then if j<24*3600 then a._cd_timer=g.
timerManager:addTimer(1,function()end,k,j)end end end _B(_M,"removeCdTimer",2562)function clearTimeState(a)a:
removeCdTimer()end function updateTimeState(a)a:initCdTimer()a:initBoxTimer()end function setHideIntroduceTag(a,b)a.
_hide_introduce_tag=b end function getHideIntroduceTag(a)return a._hide_introduce_tag end function reGetBoxRewardInfo(a)
local b=false local c=g.mainData.userdata.guildwar_close if not c then local d=g.mainData.openSwitchData:isAlreadyOpen(g
.openSwitchConst.NODE_70)if d then b=true end end if b then g.network:sendMsg(g.netConst.CS_LEGION_BATTLE_GET_BASEINFO,
function(b,c)a:updateBaseInfo(data)a:updateTimeState()a:updateRedState()end,{})end end function initBoxTimer(a)a:
removeBoxTimer()local b=g.mainData.legionData:getGuildID()if not b then return end local c=g.timeManager:getServerTime()
local d=g.timeUtil:getToday0AmTimeStamp(c)local e=g.databaseManager.clanBattleConfigReader:getClanBattleConfig()local f=
e["reward_time"][1]local h=e["reward_time"][2]local i=d+g.timeUtil:getSecondByStr(f)local j=d+g.timeUtil:getSecondByStr(
h)local k=0 local l=false if i>c then l=true k=i-c end local m=j-c if m>0 then local n=function()if l then k=k-1 if k<=0
then l=false a:fillBoxRewardInfo(i)end end end local o=function()a:fillBoxRewardInfo(j)a:removeBoxTimer()end a.
_box_timer=g.timerManager:addTimer(1,n,o,m)end end function removeBoxTimer(a)if a._box_timer then g.timerManager:
removeTimer(a._box_timer)end a._box_timer=nil end function fillBoxRewardInfo(a,b)local c=g.mainData.legionBattleSignData
:myOccupiedInfo()if c and b then if not a._box_reward_data then a._box_reward_data={}end for d,e in pairs(c)do if not a.
_box_reward_data[e]then a._box_reward_data[e]={}end local f=b-24*3600 if a._box_reward_data[e][f]then a._box_reward_data
[e][f]=nil end a._box_reward_data[e][b]=true end a:updateRedState()end end function setCityRewardHaveGet(a,b,c)if not a.
_box_reward_data then a._box_reward_data={}end if not b or not c then return end if not a._box_reward_data[b]then a.
_box_reward_data[b]={}end a._box_reward_data[b][c]=nil a:updateRedState()end function getRewardInfoByCityId(a,b)if a.
_box_reward_data and b and a._box_reward_data[b]then return a._box_reward_data[b]end end function getCanGetRewardByCity(
a,b)if b and a._box_reward_data and a._box_reward_data[b]then local c=a._box_reward_data[b]for d,e in pairs(c)do if e
then return true end end end end function checkCanGetReward(a)if not a._box_reward_data then return end for b,c in
pairs(a._box_reward_data)do if a:getCanGetRewardByCity(b)then return true end end return false end function
updateRedState(a)local b=a:checkCanGetReward()local c=b sendNotification(g.noteConst.NOTE_LEGION_BATTLE_BOX_REWARD,{key=
"fight_data",isShow=c})end _B(_M,"getOpenSwitchEnums",690)end)_R("game/gamedata/LegionBattleReportData",function(...)
module(...,_SC"BindableData",_PS)LegionConst=_RC"LegionConst"_attack_info=nil _attack_team_info=nil _attack_team_key=nil
_defend_team_info=nil _defend_team_key=nil _fight_end_info=nil _streak_data=nil _kill_data=nil _B(_M,"methodName",2,
"methodArgs",37)function toString(a)return"LegionBattleReportData"end _B(_M,"ctor",1021,"regScUpdateUser",2,"parseData",
36,"fixedTimeRefreshData",2)function setAttackInfo(a,b,c,d)if not d or not b or not c then return end if not a.
_attack_info then a._attack_info={}end if not a._attack_info[b]then a._attack_info[b]={}end if not a._attack_info[b][c]
then a._attack_info[b][c]={}end if not a._streak_data then a._streak_data={}end if not a._streak_data[b]then a.
_streak_data[b]={}end if not a._streak_data[b][c]then a._streak_data[b][c]={}end local e=function(a)local b={}local c={}
local d=0 for e,f in pairs(a)do local g={}g["htid"]=f["htid"]g["awake_rank"]=f["awake_rank"]g["awake_level"]=f[
"awake_level"]g["dress_id"]=f["dress_id"]c[tonumber(e)]=g local h=f["curHp"]d=d+h end b["hp"]=d b["pos_info"]=c return b
end local f={}for g,h in pairs(d)do local i=h[1]local j={}local k={}j["attack_uid"]=h[2]j["defend_uid"]=h[3]j[
"attack_max_hp"]=h[4]j["defend_max_hp"]=h[5]j["is_spike"]=h[10]local l=0 local m=true local n=j["defend_uid"]local o=h[6
]if a._is_cross then if h[6]~=1 then m=false n=j["attack_uid"]o=j["defend_uid"]else o=j["attack_uid"]end else if h[6]==j
["defend_uid"]then m=false n=j["attack_uid"]end end local p=h[8]or{}for q,r in pairs(p)do local s=q-1 local t=r[1]local
u=e(t)local v=r[2]local w=e(v)local x={}x["attack_hp"]=u["hp"]x["attack_pos_info"]=u["pos_info"]x["defend_hp"]=w["hp"]x[
"defend_pos_info"]=w["pos_info"]local y=s-1 local z=k[y]if z then local A={}local B=z["attack_pos_info"]local C=u[
"pos_info"]for D,E in pairs(B)do if not C[D]then A[D]=E end end for F,G in pairs(C)do if not B[F]then Logger.showFatal(
string.format("第%d回合攻击方数据战斗数据错误",q))end end local H={}local I=z["defend_pos_info"]local J=w["pos_info"]for K,L in pairs(
I)do if not J[K]then H[K]=L end end for M,N in pairs(J)do if not I[M]then Logger.showFatal(string.format(
"第%d回合防守方数据战斗数据错误",q))end end x["attack_death_info"]=A x["defend_death_info"]=H end k[s]=x end local O=math.max(#p-1,0)
if m then l=k[0]["attack_hp"]-k[O]["attack_hp"]else l=k[0]["defend_hp"]-k[O]["defend_hp"]end j["round_info"]=k j[
"round_num"]=math.max(#p-1,0)j["loser"]=n j["is_win"]=m j["winner"]=o local P=0 if h[9]then P=h[9][tostring(o)]j[
"is_streak"]=true local Q=a._streak_data[b][c][o]if Q then Q["streak"]=P else local R={}local S=a:getUserInfoByUid(b,c,o
,not m)if S then for T,U in pairs(S)do R[T]=U end end R["streak"]=P a._streak_data[b][c][o]=R end end j["streak_num"]=P
if h[7]and h[7]>0 then j["is_exit"]=true end a._attack_info[b][c][i]=j local V=f[o]or{}V["total_damage"]=(V[
"total_damage"]or 0)+l if V["array_damage"]then local W=V["array_damage"]W[n]=l else local X={}X[n]=l V["array_damage"]=
X end f[o]=V if f[n]then f[n]=nil end end a:initKillDataByCityAndRound(b,c,f)end function initKillDataByCityAndRound(a,b
,c,d)if not b or not c or not d then return end if not a._kill_data then a._kill_data={}end if not a._kill_data[b]then a
._kill_data[b]={}end if not a._kill_data[b][c]then a._kill_data[b][c]={}end a._kill_data[b][c]=d end function
setFightEndData(a,b,c,d,e)if not b or not c or not d then return end if not a._fight_end_info then a._fight_end_info={}
end if not a._fight_end_info[b]then a._fight_end_info[b]={}end local f=d["attackTop"]or{}local h=d["defendTop"]or{}local
i=d["winner"]local j=g.databaseManager.clanBattleCityReader:getMaxBattlePeople(b)local k=nil if e then k=g.mainData.
legionBattleData:getLstWarInfoByCityId(b)else k=g.mainData.legionBattleData:getWarInfoByCityId(b)end if i and k and k[c]
then local l=k[c]local m=l["defend_guild"]local n=l["attack_guild"]local o=a:getTeamNumber(b,c)or 0 local p=a:
getTeamNumber(b,c,true)or 0 local q=0 local r=0 local s=nil local t=nil local u=false if n==i then q=math.min(o,j)r=math
.min(p,j)u=true s=f t=h else r=math.min(o,j)q=math.min(p,j)s=h t=f end local v=function(a)local b={}if a then b[
"guild_name"]=l["attack_guildname"]b["guild_id"]=l["attack_guild"]b["fight_force"]=l["attack_fight_force"]else b[
"guild_name"]=l["defend_guildname"]b["guild_id"]=l["defend_guild"]b["fight_force"]=l["defend_fight_force"]end return b
end local w=function(d,e)local f={}if not d then return f end for g,h in pairs(d)do g=tonumber(g)local i={}local j=a:
getUserInfoByUid(b,c,g,e)if j then for k,l in pairs(j)do i[k]=l end end i["damage"]=h table.insert(f,i)end local m=
function(a,b)return a["damage"]>b["damage"]end table.sort(f,m)return f end local x=v(u)x["number"]=q x["max_num"]=j
local y=v(not u)y["number"]=r y["max_num"]=j if u then x["damage_array"]=w(s,false)y["damage_array"]=w(t,true)else x[
"damage_array"]=w(s,true)y["damage_array"]=w(t,false)end local z={}z["win"]=x z["lose"]=y a._fight_end_info[b][c]=z end
end _B(_M,"getAttackInfoByCity",4321,"getAttackInfoByFightNum",3967,"getStreakDataByCityAndRound",3646,
"getStreakDataByUid",4141,"getKillDataByUid",4140,"sortTeamFunc",5009)function initTeamByCityAndRound(a,b,c,d,e)if not b
or not c or not d or not e then return end local f=d local g=e a:initTeamInfo(b,c,f)a:initTeamInfo(b,c,g,true)end
function initTeamDataByCity(a,b)local c=function(a)local c=true if a and a[b]then c=false return c else if not a then a=
{}end if not a[b]then a[b]={}end return c,a end end local d,e=c(a._attack_team_info)if d then a._attack_team_info=e end
local f,g=c(a._attack_team_key)if f then a._attack_team_key=g end local h,i=c(a._defend_team_info)if h then a.
_defend_team_info=i end local j,k=c(a._defend_team_key)if j then a._defend_team_key=k end end _B(_M,"checkIsHaveData",
4031,"getNeedTeamInfoByData",7947)function initTeamInfo(a,b,c,d,e)if not b or not c or not d then return end local f=
function(a)if not a then return end local b={}for c,d in pairs(a)do b[c]=d end return b end a:initTeamDataByCity(b)local
g,h=a:getNeedTeamInfoByData(d)if e then a._defend_team_info[b][c]=g a._defend_team_key[b][c]=h else a._attack_team_info[
b][c]=g a._attack_team_key[b][c]=h end end function getUserInfoByUid(a,b,c,d,e)if e then return a:
getTeamDefendUserInfoByUid(b,c,d)else return a:getAttackTeamUserInfoByUid(b,c,d)end end function getUserInfoByIndex(a,b,
c,d,e)if e then return a:getDefendTeamUserInfoByIndex(b,c,d)else return a:getAttackTeamUserInfoByIndex(b,c,d)end end
function getTeamNumber(a,b,c,d)if d then return a:getDefendTeamNumber(b,c)else return a:getAttackTeamNumber(b,c)end end
function getKeyDataByCityAndRound(a,b,c,d)if d then return a:getDefendTeamKeyByCityAndRound(b,c)else return a:
getTeamKeyByCityAndRound(b,c)end end function getUserRankByUid(a,b,c,d,e)if e then return a:getDefendUserRankByUid(b,c,d
)else return a:getAttackUserRankByUid(b,c,d)end end function getAttackTeamNumber(a,b,c)if not b or not c then return end
if a:checkIsHaveData(a._attack_team_key,b,c)then return#a._attack_team_key[b][c]end end function
getAttackTeamUserInfoByUid(a,b,c,d)if not b or not c or not d then return end if a:checkIsHaveData(a._attack_team_info,b
,c)then return a._attack_team_info[b][c][d]end end function getAttackTeamUserInfoByIndex(a,b,c,d)if not b or not c or
not d then return end if a:checkIsHaveData(a._attack_team_key,b,c)then local e=a._attack_team_key[b][c][d]if e then
local f=e["uid"]return a:getAttackTeamUserInfoByUid(b,c,f)end end end function getTeamKeyByCityAndRound(a,b,c)if not b
or not c then return end if a._attack_team_key and a._attack_team_key[b]then return a._attack_team_key[b][c]end end _B(
_M,"getAttackUserRankByUid",6095)function getTeamDefendUserInfoByUid(a,b,c,d)if not b or not c or not d then return end
if a:checkIsHaveData(a._defend_team_info,b,c)then return a._defend_team_info[b][c][d]end end function
getDefendTeamUserInfoByIndex(a,b,c,d)if not b or not c or not d then return end if a:checkIsHaveData(a._defend_team_key,
b,c)then local e=a._defend_team_key[b][c][d]if e then local f=e["uid"]return a:getTeamDefendUserInfoByUid(b,c,f)end end
end function getDefendTeamKeyByCityAndRound(a,b,c)if not b or not c then return end if a._defend_team_key and a.
_defend_team_key[b]then return a._defend_team_key[b][c]end end _B(_M,"getDefendUserRankByUid",6096)function
getDefendTeamNumber(a,b,c)if not b or not c then return end if a:checkIsHaveData(a._defend_team_key,b,c)then return#a.
_defend_team_key[b][c]end end function getFightEndDataByCity(a,b,c)if a._fight_end_info and b and c then return a.
_fight_end_info[b][c]end end function clearAllInfo(a)a._attack_info=nil a._attack_team_info=nil a._attack_team_key=nil a
._defend_team_info=nil a._defend_team_key=nil a._fight_end_info=nil end end)_R("game/gamedata/LegionBattleSignData",
function(...)module(...,_SC"BindableData",_PS)LegionConst=_RC"LegionConst"LegionBattleCityItem=_RM
"legionBattle.map.item.LegionBattleCityItem"_my_sign_info=nil _all_city_sign_info=nil _guide_max_sign_num=2
_is_send_sign_server=nil function methodName(a)return g.netConst.CS_LEGION_BATTLE_SIGN_INFO end function methodArgs(a)
return{g.mainData.legionData:getGuildID()}end function toString(a)return"LegionBattleSignData"end _B(_M,
"regScUpdateUser",2)function parseData(a,b)Logger.showInfo("LegionBattleSignData--%s",b)a._my_sign_info={}a:
createMySignInfo(b)end function createMySignInfo(a,b)a._my_sign_info={}if a._my_sign_info==nil then return end if type(b
)~="table"then b={}end local c=type(b.cityInfo)=="table"and b.cityInfo or{}for d,e in pairs(c)do a._my_sign_info[
tonumber(d)]=e end a._my_occupied_info={}for f,g in pairs(type(b.occupiedCity)=="table"and b.occupiedCity or{})do a.
_my_occupied_info[tonumber(f)]=g end end function getOutPos(a)return a.out_pos end function setOutPos(a,b)local c=g.
mainData.legionData:getGuildID()for d,e in pairs(b)do for f,h in pairs(e)do if h==c and(f==1 or f==2)then a.out_pos=1
return end end end if next(b)==nil then a.out_pos=1 else if a.out_pos==nil then a.out_pos=2 end end end function
resetMySignInfo(a,b)a._my_sign_info={}for c,d in pairs(b)do a._my_sign_info[c]=d end end function setMyRank(a,b)a.
my_rank=b.selfRank end function getMyRank(a)return a.my_rank end function AddMySignCity(a,b)Logger.showInfo(
"AddMySignCity- city_id --%s",b)if not a._my_sign_info then return end for c,d in pairs(a._my_sign_info)do if d==b then
return end end a._my_sign_info[#a._my_sign_info+1]=b Logger.showInfo("AddMySignCity--%s",a._my_sign_info)end function
AddMySignCityPos(a,b,c)a._my_pos_info[b]=c end function getMySignedCityId(a)if#a._my_sign_info==0 and#a.
_my_occupied_info==0 then return nil else return a._my_sign_info[1]or a._my_occupied_info[1]end end function
cityIsSignedByMyGuide(a,b)if a._my_sign_info==nil then return end for c,d in pairs(a._my_sign_info)do if d==b then
return true end end for e,f in pairs(a._my_occupied_info)do if f==b then return true end end return false end function
getMaxSignNum(a)return a._guide_max_sign_num end function getCurSignNum(a)return#a._my_sign_info or 0 end function
myOccupiedInfo(a)return a._my_occupied_info end function setOccupiedInfo(a,b)local c=1 for d,e in pairs(b)do a.
_my_occupied_info[c]=d c=c+1 end end function mySignedCitysInfo(a)return a._my_sign_info end function clearSignInfo(a)a.
_my_sign_info={}end function clearSignAndOccupiedInfo(a)a._my_sign_info={}a._my_occupied_info={}end function
updateMyOccupiedInfo(a,b,c)local d={}local e=1 for f,h in pairs(a._my_occupied_info)do if h==b and c==false then else d[
e]=b end end a._my_occupied_info=d sendNotification(g.noteConst.NOTE_LEGION_BATTLE_SIGN_SUCCESS)end function
getAllBattleFightTimer(a)local b=g.timeManager:getServerTime()local c=g.timeUtil:getDateByTime(b)local d=c.wday local e=
g.databaseManager.clanBattleConfigReader:getBattleWeek()local f=g.databaseManager.clanBattleConfigReader:
getSignUpBeginTime()local h=f+g.databaseManager.clanBattleConfigReader:getSignUpLastTime()local i=g.databaseManager.
clanBattleConfigReader:getFirstBattleBeginTime()local j=nil local k=nil local l=nil local m=#e local n={}local o,p=nil,
nil if m==1 then o=e[1]if o<d then table.insert(n,a:getOffset0Time(o-d))table.insert(n,a:getOffset0Time(o-d+7))elseif o>
d then table.insert(n,a:getOffset0Time(o-d-7))table.insert(n,a:getOffset0Time(o-d))else table.insert(n,a:getOffset0Time(
o-d-7))table.insert(n,a:getOffset0Time(0))table.insert(n,a:getOffset0Time(o-d+7))end Logger.showInfo("koooo--%s--%s--%s"
,o,d,n)else if d<e[1]then o,p=e[m],e[1]table.insert(n,a:getOffset0Time(o-d-7))table.insert(n,a:getOffset0Time(p-d))
elseif d>e[m]then o,p=e[m],e[1]table.insert(n,a:getOffset0Time(o-d))table.insert(n,a:getOffset0Time(p-d+7))elseif d==e[1
]then o,p=e[m],e[2]table.insert(n,a:getOffset0Time(o-d-7))table.insert(n,a:getOffset0Time(0))table.insert(n,a:
getOffset0Time(p-d))elseif d==e[m]then o,p=e[m-1],e[1]table.insert(n,a:getOffset0Time(o-d))table.insert(n,a:
getOffset0Time(0))table.insert(n,a:getOffset0Time(p-d+7))else for q,r in ipairs(e)do if d==r then o,p=e[q-1],e[q+1]table
.insert(n,a:getOffset0Time(o-d))table.insert(n,a:getOffset0Time(0))table.insert(n,a:getOffset0Time(p-d))break elseif d<r
then o,p=e[q-1],r table.insert(n,a:getOffset0Time(o-d))table.insert(n,a:getOffset0Time(p-d))break end end end end Logger
.showInfo("checkTmp",n)local s,t,u,v,w,x,y local z=false for A,B in ipairs(n)do s=B+f local C=g.timeUtil:getDateByTime(s
)local D=C.wday local E=D Logger.showInfo("wake--%s--%s",D,C)for F,G in pairs(e)do if G==D then x=i[F]Logger.showInfo(
"battleBeginTime_tb--%s--%s",i,F)j=i[F]l=j+g.databaseManager.clanBattleConfigReader:getSecondBattleBeginTimeOffset()k=l+
g.databaseManager.clanBattleConfigReader:getBattleLastTime()end end t=B+h u=B+j v=B+k y=B+l if s<=b and b<v then z=true
break elseif b<s then break end end local H=g.timeUtil:getDateByTime(u)local I=0 if m==1 then I=7 else if H.wday==e[m]
then I=e[1]-e[m]+7 else local J=0 for K,L in pairs(e)do if H.wday==L then J=K break end end if J>0 then I=e[J+1]-e[J]end
end end return{u,u+I*86400}end _B(_M,"getOffset0Time",4021)function getIsSendSignServer(a)return a._is_send_sign_server
end function setIsSendSignServer(a,b)a._is_send_sign_server=b end _B(_M,"getOpenSwitchEnums",690)end)_R(
"game/gamedata/LegionCopyData",function(...)module(...,_SC"BindableData",_PS)LegionConst=_RC"LegionConst"RpNode=_RS
"redPoint.RpNode"_finished_max_id=nil _have_attack_num=nil _attack_num=nil _buy_attack_times=nil _copy_is_tuji=nil
_today_box_reward=nil _yesterday_box_reward=nil _damage=nil _chapter_info=nil _reset_count=nil _rewards_chapters=nil
_reward_state_change=nil _left_box_info=nil _all_hp_info=nil _is_auto_reset=nil _lst_box_reward=nil _lst_left_box_info=
nil function methodName(a)return g.netConst.CS_LEGION_COPY_INFO end _B(_M,"methodArgs",37)function toString(a)return
"LegionCopyData"end _B(_M,"ctor",1021)function regScUpdateUser(a)local b=function(b)a:updateTodayBoxReward(b)end g.
network:regPushCallback(g.netConst.CS_LEGION_COPY_PUSH_OPEN_BOX,b)local c=function(b)a:updateYesterdayBoxReward(b)end g.
network:regPushCallback(g.netConst.CS_LEGION_COPY_PUSH_LST_BOX,c)local d=function(b)a:setCopyIsTuji(true)end g.network:
regPushCallback(g.netConst.CS_LEGOIN_COPY_PUSH_ALL_FIGHT,d)local e=function(b)a:updateChapterInfo(b)end g.network:
regPushCallback(g.netConst.CS_LEGION_COPY_PUSH_HP,e)local f=function(b)a:pushResetChapter(b)end g.network:
regPushCallback(g.netConst.CS_LEGION_COPY_PUSH_RESET,f)local h=function(b)a:pushChapterPass(b)end g.network:
regPushCallback(g.netConst.CS_LEGION_COPY_PASS,h)end function parseData(a,b)a:updateBaseData(b)a:
push2FixedTimeRefreshData()end function fixedTimeRefreshData(a)a:refreshLegionCopyBaseData()end function
refreshLegionCopyBaseData(a)g.network:sendMsg(a:methodName(),function(b,c)a:updateBaseData(b)end,a:methodArgs())end
function resetChapterData(a)a._chapter_info=nil a._pass_chapters=nil a._all_hp_info=nil a:updateRedState()end function
updateBaseData(a,b)if not b then return end if"not_In_Guild"==b then return end a._finished_max_id=tonumber(b["farthestCopy"])or 0 a.
_reset_count=tonumber(b["resetCopyCount"])or 0 a._have_attack_num=tonumber(b["atkNum"])or 0 a._buy_attack_times=tonumber(b["atkbuyNum"])or 0 a.
_copy_is_tuji=b["isAllFight"]a._rewards_chapters={}local c=b["userBoxReward"]or{}for d,e in pairs(c)do if e and e>0 then
local f=d if"string"==type(d)then f=tonumber(d)end a._rewards_chapters[f]=true end end a._pass_chapters={}local g=b[
"passInfo"]or{}for h,i in pairs(g)do if i and i>0 then local j=h if"string"==type(h)then j=tonumber(h)end a.
_pass_chapters[j]=true end end a._left_box_info={}local k=b["last_box_num"]or{}for l,m in pairs(k)do local n=l if
"string"==type(l)then n=tonumber(l)end a._left_box_info[n]=tonumber(m)end a._all_hp_info={}local o=b["stronghInfo"]or{}
for p,q in pairs(o)do local r=p if"string"==type(p)then r=tonumber(p)end local s={}s["cur_hp"]=q["cur_hp"]s["max_hp"]=q[
"max_hp"]a._all_hp_info[r]=s end a._lst_box_reward={}local t=b["userBoxOldReward"]or{}for u,v in pairs(t)do local w=u if
"string"==type(u)then w=tonumber(u)end if v and tonumber(v)==0 then a._lst_box_reward[w]=true end end a.
_lst_left_box_info={}local x=b["last_box_num_old"]or{}for y,z in pairs(x)do local A=y if"string"==type(y)then A=
tonumber(y)end a._lst_left_box_info[A]=tonumber(z)end local B=b["autoReset"]or 0 if tonumber(B)==1 then a._is_auto_reset
=true else a._is_auto_reset=false end a:updateAttackNum()a:updateRedState()end function updateChapterData(a,b,c)if not b
or not c then return end if not a._today_box_reward then a._today_box_reward={}end local d=b["boxNum"]or 0 local e=b[
"boxRewardStatus"]local f,g=a:initBoxRewardInfo(e)a._today_box_reward[c]={}a._today_box_reward[c]["info"]=f a.
_today_box_reward[c]["max_num"]=d a._today_box_reward[c]["get_num"]=g if not a._yesterday_box_reward then a.
_yesterday_box_reward={}end local h=b["boxRewardOld"]local i,j=a:initBoxRewardInfo(h)a._yesterday_box_reward[c]={}a.
_yesterday_box_reward[c]["info"]=i a._yesterday_box_reward[c]["max_num"]=d a._yesterday_box_reward[c]["get_num"]=j if
not a._chapter_info then a._chapter_info={}end local k=b["stronghInfo"]a:initChapterInfo(k)if a._chapter_info and a.
_chapter_info[c]then if b["atk_time"]and b["atk_time"]>0 then a._chapter_info[c]["atk_time"]=b["atk_time"]end end end
function initBoxRewardInfo(a,b)if not b then return{}end local c={}local d=0 for e,f in pairs(b)do local g=f[1]local h=f
[2]if h and type(h)=="string"and string.len(h)>0 then local i={}i["reward_id"]=g i["user_name"]=h i["pos"]=e c[tostring(
e)]=i d=d+1 end end return c,d end function updateTodayBoxReward(a,b)if not b then return end if not a._today_box_reward
then return end local c={}for d,e in pairs(b)do local f=tonumber(d)if a._today_box_reward[f]then for h,i in pairs(e)do
local j=i[1]local k=i[2]local l={}l["reward_id"]=j l["user_name"]=k l["pos"]=h if not a._today_box_reward[f]["info"]then
a._today_box_reward[f]["info"]={}end a._today_box_reward[f]["info"][tostring(h)]=l local m=a._today_box_reward[f][
"get_num"]a._today_box_reward[f]["get_num"]=m+1 local n={}n["copy_id"]=f n["index"]=h n["is_today"]=true local o=a.
_today_box_reward[f]["max_num"]local p=0 if a._left_box_info[f]then p=a._left_box_info[f]-1 else p=o-1 end a.
_left_box_info[f]=p sendNotification(g.noteConst.NOTE_LEGION_COPY_BOX_REWARD,n)end end end a:updateRedState()end
function updateYesterdayBoxReward(a,b)if not b then return end if not a._yesterday_box_reward then return end local c={}
for d,e in pairs(b)do local f=tonumber(d)if a._yesterday_box_reward[f]then for h,i in pairs(e)do local j=i[1]local k=i[2
]local l={}l["reward_id"]=j l["user_name"]=k l["pos"]=h if not a._yesterday_box_reward[f]["info"]then a.
_yesterday_box_reward[f]["info"]={}end a._yesterday_box_reward[f]["info"][tostring(h)]=l local m=a._yesterday_box_reward
[f]["get_num"]a._yesterday_box_reward[f]["get_num"]=m+1 local n={}n["copy_id"]=f n["index"]=h n["is_today"]=false local
o=a._yesterday_box_reward[f]["max_num"]local p=0 if a._lst_left_box_info[f]then p=a._lst_left_box_info[f]-1 else p=o-1
end a._lst_left_box_info[f]=p sendNotification(g.noteConst.NOTE_LEGION_COPY_BOX_REWARD,n)end end end a:updateRedState()
end function getBoxRewardByPos(a,b,c,d)if not b or not c then return end local e=a._today_box_reward if d then e=a.
_yesterday_box_reward end if e and e[b]and e[b]["info"]then return e[b]["info"][tostring(c)]end end function
getTodayBoxRewardInfo(a,b)if a._today_box_reward and a._today_box_reward[b]then return a._today_box_reward[b]end end
function getYesterdayBoxRewardInfo(a,b)if a._yesterday_box_reward and a._yesterday_box_reward[b]then return a.
_yesterday_box_reward[b]end end function initChapterInfo(a,b)if not b then return end if not a._all_hp_info then a.
_all_hp_info={}end for c,d in pairs(b)do local e=d["copy_id"]local f=d["strongh_info"]a._chapter_info[e]={}local h,i,j=a
:initStronghInfo(f)a._chapter_info[e]["copy_id"]=e a._chapter_info[e]["strongh_info"]=h a._chapter_info[e]["max_hp"]=i a
._chapter_info[e]["cur_hp"]=j local k={}k["cur_hp"]=j k["max_hp"]=i a._all_hp_info[e]=k local l={}l["copy_id"]=e
sendNotification(g.noteConst.NOTE_LEGION_UPDATE_STRONGH_INFO,l)end end function initStronghInfo(a,b)local c=0 local d=0
local e={}for f,g in pairs(b)do local h=g["strongh_id"]e[h]={}e[h]["id"]=h e[h]["cur_hp"]=g["cur_hp"]e[h]["max_hp"]=g[
"max_hp"]e[h]["max_damage"]=g["max_damage"]e[h]["damage_name"]=g["damage_name"]e[h]["force"]=g["force"]c=c+g["max_hp"]d=
d+g["cur_hp"]end return e,c,d end function updateChapterInfo(a,b)if not b then return end local c=b[1]local d=b[2]local
e=b[3]local f=b[4]if f and f==g.mainData.userdata.uname then a._damage=e end local h=a:getChapterInfoById(c)local i=a:
getChapterStronghInfoById(c,d)if h and i then local j=i["cur_hp"]if j<=0 then a:caculateChapterHpInfo(c)else local k=
math.max(j-e,0)i["cur_hp"]=k if k<=0 then i["damage_name"]=b[5]end local l=h["cur_hp"]l=math.max(l-e,0)h["cur_hp"]=l if
l<=0 then a:addNewPassChapter(c)end local m=a:getHpInfoById(c)if m then m["cur_hp"]=l else if not a._all_hp_info then a.
_all_hp_info={}end local n={}n["cur_hp"]=l n["max_hp"]=h["max_hp"]a._all_hp_info[c]=n end end else local o=a:
getHpInfoById(c)if o then local p=o["cur_hp"]o["cur_hp"]=math.max(p-e,0)end end local q={}q["copy_id"]=c q["strongh_id"]
=d sendNotification(g.noteConst.NOTE_LEGION_UPDATE_STRONGH_INFO,q)end function handlerStrongHavePass(a,b,c,d)local e=a:
getChapterInfoById(b)local f=a:getChapterStronghInfoById(b,c)if not e or not f then return end f["cur_hp"]=0 f[
"damage_name"]=d a:caculateChapterHpInfo(b)local h={}h["copy_id"]=b h["strongh_id"]=c sendNotification(g.noteConst.
NOTE_LEGION_UPDATE_STRONGH_INFO,h)end function caculateChapterHpInfo(a,b)local c=a:getChapterInfoById(b)local d=a:
getChapterStronghInfo(b)if not c or not d then return end local e=0 for f,g in pairs(d)do e=e+g["cur_hp"]end c["cur_hp"]
=e if e<=0 then a:addNewPassChapter(b)end local h=a:getHpInfoById(b)if h then h["cur_hp"]=e else if not a._all_hp_info
then a._all_hp_info={}end local i={}i["cur_hp"]=e i["max_hp"]=c["max_hp"]a._all_hp_info[b]=i end end function
addNewPassChapter(a,b)if not b then return end if not a._pass_chapters then a._pass_chapters={}end a._pass_chapters[b]=
true if a._finished_max_id==b then local c=g.databaseManager.clanCopyReader:getChapterById(b)local d=c["require_copy_id"
]if d then a._finished_max_id=d end end a:updateRedState()end function pushChapterPass(a,b)if not b then return end
local c=b[1]local d=b[2]if c then a:addNewPassChapter(c)local e={}e["copy_id"]=c if d then local f=a:
getTodayBoxRewardInfo(c)if f then f["max_num"]=d end if not a._left_box_info then a._left_box_info={}end a.
_left_box_info[c]=d end if a._all_hp_info and a._all_hp_info[c]then local h=a._all_hp_info[c]h["cur_hp_info"]=0 end a:
updateRedState()sendNotification(g.noteConst.NOTE_LEGION_COPY_PASS,e)end end function pushResetChapter(a,b)if not b then
return end if not a._lst_box_reward then a._lst_box_reward={}end for c,d in pairs(b)do a:addResetCount(1)a:
handlerResetChapterStrongh(d)a:handlerResetTodayReward(d)if a._pass_chapters and a._pass_chapters[d]and a.
_rewards_chapters and not a._rewards_chapters[d]then a._lst_box_reward[d]=true else a._lst_box_reward[d]=false end if a.
_pass_chapters then a._pass_chapters[d]=false end if a._rewards_chapters then a._rewards_chapters[d]=false end local e={
}e["copy_id"]=d sendNotification(g.noteConst.NOTE_LEGION_COPY_RESET,e)a:updateRedState()end end function
handlerResetChapterStrongh(a,b)local c=a:getChapterInfoById(b)if c then local d={}local e={}local f=c["strongh_info"]
local g=c["atk_time"]local h=0 local i=0 for j,k in pairs(f)do local l=k["id"]e[l]={}e[l]["id"]=l e[l]["max_hp"]=k[
"max_hp"]e[l]["cur_hp"]=k["max_hp"]e[l]["force"]=k["force"]h=h+k["max_hp"]i=i+k["max_hp"]end d["copy_id"]=b d["cur_hp"]=
i d["max_hp"]=h d["strongh_info"]=e if g and g>0 then d["atk_time"]=g end a._chapter_info[b]=d local m={}local n=a:
getHpInfoById(b)if n then m["cur_hp"]=h m["max_hp"]=h a._all_hp_info[b]=m else if not a._all_hp_info then a._all_hp_info
={}end local o={}o["max_hp"]=h o["cur_hp"]=h a._all_hp_info[b]=o end else local p=a:getHpInfoById(b)if p then local q={}
q["cur_hp"]=p["max_hp"]q["max_hp"]=p["max_hp"]a._all_hp_info[b]=q end end end function handlerResetTodayReward(a,b)if
not b then return end if not a._lst_left_box_info then a._lst_left_box_info={}end if a._today_box_reward and a.
_today_box_reward[b]then local c=a._today_box_reward[b]if c and c["info"]then local d={}d["max_num"]=c["max_num"]d[
"get_num"]=c["get_num"]d["info"]={}for e,f in pairs(c["info"])do local g={}g["reward_id"]=f["reward_id"]g["user_name"]=f
["user_name"]g["pos"]=e d["info"][tostring(e)]=g end if not a._yesterday_box_reward then a._yesterday_box_reward={}end a
._yesterday_box_reward[b]=d local h=d["max_num"]-d["get_num"]a._lst_left_box_info[b]=h a._today_box_reward[b]=nil a.
_left_box_info[b]=nil end else if a._left_box_info then a._lst_left_box_info[b]=a._left_box_info[b]a._left_box_info[b]=
nil end end end function getChapterInfoById(a,b)if b and a._chapter_info then return a._chapter_info[b]end end function
getMaxHpByCopyId(a,b)if not b or not a._chapter_info then return end if a._chapter_info[b]then return a._chapter_info[b]
["max_hp"]end end function getCurHpByCopyId(a,b)if not b or not a._chapter_info then return end if a._chapter_info[b]
then return a._chapter_info[b]["cur_hp"]end end function getChapterStronghInfo(a,b)if not b then return end local c=a:
getChapterInfoById(b)if c then return c["strongh_info"]end end function getChapterStronghInfoById(a,b,c)if not b or not
c then return end local d=a:getChapterInfoById(b)if d and d["strongh_info"]then return d["strongh_info"][c]end end
function setAtkTimeById(a,b,c)local d=a:getChapterInfoById(b)if d then d["atk_time"]=c end end function getPassChapters(
a)return a._pass_chapters or{}end function getCopyIsPassed(a,b)if not b or not a._pass_chapters then return end return a.
_pass_chapters[b]end function getHpInfoById(a,b)if not b or not a._all_hp_info then return end return a._all_hp_info[b]
end function getCopyIsGetReward(a,b)if not b then return end if a._rewards_chapters then return a._rewards_chapters[b]
end end function addRewardChaptersById(a,b)if not b then return end if not a._rewards_chapters then a._rewards_chapters=
{}end a._rewards_chapters[b]=true a:updateRedState()a._reward_state_change=true end function setLstRewardIsGetById(a,b)
if not b then return end if not a._lst_box_reward then a._lst_box_reward={}end a._lst_box_reward[b]=false if a.
_lst_left_box_info then local c=a._lst_left_box_info[b]or 0 a._lst_left_box_info[b]=math.max(c-1,0)end a:updateRedState(
)a._reward_state_change=true end function getFinishedMaxId(a)return a._finished_max_id or 0 end function getBuyAttckTimes(a)
return a._buy_attack_times or 0 end function addBuyAttackTimes(a,b)if b and b>0 then a._buy_attack_times=(a._buy_attack_times or 0)+
b a._attack_num=(a._attack_num or 0)+b a:updateRedState()end end function getResetCount(a)return a._reset_count or 0 end function
addResetCount(a,b)if b and b>0 then a._reset_count=(a._reset_count or 0)+b end
end function getDamage(a)return a._damage or 0 end function getAttackNum(a)return a._attack_num or 0 end function
addHaveAttackTimes(a,b)if b and b>0 then a._have_attack_num=a._have_attack_num+b a._attack_num=a._attack_num-b a:
updateRedState()end end function getCopyIsTuji(a)return a._copy_is_tuji end function setCopyIsTuji(a,b)a._copy_is_tuji=b
a:updateAttackNum()end function updateAttackNum(a)local b=0 if a._copy_is_tuji then b=g.databaseManager.clanReader:
getClanCopyTujiAddTimes()end local c=g.databaseManager.clanReader:getClanCopyAttackTimes()a._attack_num=c+a.
_buy_attack_times+b-a._have_attack_num a:updateRedState()sendNotification(g.noteConst.
NOTE_LEGION_COPY_UPDATE_ATTACK_TIMES)end function getIsAutoReset(a)return a._is_auto_reset==true end function setIsAutoReset(a
,b)a._is_auto_reset=b end function freshLegionCopyData(a,b)a:updateBaseData(b)sendNotification(g.noteConst.
NOTE_LEGION_COPY_FRESH)end function updateRedState(a)local b=a:checkCanGetReward()local c=a:checkCanAttackCopy()local d=
b or c sendNotification(g.noteConst.NOTE_LEGION_LEGION_COPY_RED,{key=LegionConst.LEGION_BUILD_COPY_ID,isShow=d})end
function checkCanGetBoxRewardById(a,b)if not b then return end if a:checkCanGetLstRewardById(b)then return true else
return a:checkCanGetTodayBoxRewardById(b)end end function checkCanGetTodayBoxRewardById(a,b)if not b then return end
local c=g.databaseManager.clanCopyReader:getChapterById(b)if not c then return end local d=tonumber(c["clan_level_limit"])or 0 local e=tonumber(g.mainData.legionData:
getGuildLevel())or 0 if e<d then return end local f=a:getCopyIsPassed(b)local h=a:getCopyIsGetReward(b)if f and not h then
local i=a:getTodayBoxRewardInfo(b)if i then local j=i["max_num"]local k=i["get_num"]if k and j and k<j then return true
end else if not a._left_box_info then a._left_box_info={}end local l=a._left_box_info[b]if l then if l>0 then return
true end else return true end end end end function checkCanGetLstRewardById(a,b,c)if not b then return end if not g.
mainData.legionData:getGuildID()then return end if not a._lst_box_reward or not a._lst_left_box_info then return end
local d=a._lst_box_reward[b]if c and not d then return false,lang("legion_copy_has_get_lst_reward")end local e=a.
_lst_left_box_info[b]if c and(not e or e<=0)then return false,lang("legion_box_cannot_get")end if d and e and e>0 then
return true end end function checkCanGetYesterdayReward(a)if not g.mainData.legionData:getGuildID()then return end if
not a._lst_box_reward or not a._lst_left_box_info then return end for b,c in pairs(a._lst_box_reward)do local d=a.
_lst_left_box_info[b]if c and d and d>0 then return true end end end function checkCanGetTodayReward(a)if not g.mainData
.legionData:getGuildID()then return end if not a._pass_chapters then return end for b,c in pairs(a._pass_chapters)do if
a:checkCanGetBoxRewardById(b)then return true end end end function checkCanGetReward(a)if a:checkCanGetYesterdayReward()
then return true end return a:checkCanGetTodayReward()end function checkCanAttackCopy(a)if g.mainData.legionData:
getGuildID()then local b=a:getAttackNum()if b and b>0 then local c=tonumber(a._finished_max_id)or 0 local d=false while(c and c>0 and not d)do
local e=g.databaseManager.clanCopyReader:getChapterById(c)if not e then break end if a._pass_chapters and a._pass_chapters[c]then c=tonumber(e[
"preposition_copy_id"])or 0 else local f=tonumber(e["clan_level_limit"])or 0 local h=tonumber(g.mainData.legionData:getGuildLevel())or 0 if h>=f then d=true
else c=tonumber(e["preposition_copy_id"])or 0 end end end return d end end end function onRpNodeRootChange(a,b)sendNotification(g.
menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_GONGHUI,isShow=b})end function creatRpNode(a)a.
rpNode_root=RpNode:new()a.rpNode_root:setRootChangeCallback(function(b)a:onRpNodeRootChange(b)end)a.rpNode_reward=RpNode
:new()a.rpNode_reward:setLeafCheckCallback(function()return a:checkCanGetReward()end)a.rpNode_root:addChild(a.
rpNode_reward)a.raNode_attack=RpNode:new()a.raNode_attack:setLeafCheckCallback(function()return a:checkCanAttackCopy()
end)a.rpNode_root:addChild(a.raNode_attack)a.rpNode_root:getState()end end)_R(
"game/gamedata/LegionCrossBattleReportData",function(...)module(...,seeall("game.gamedata.LegionBattleReportData"),_PS)
_is_cross=true function getNeedTeamInfoByData(a,b)local c={}local d={}for e,f in pairs(b)do local h=tonumber(e)local i={
}local j=f["uid"]i["uid"]=j i["uname"]=f["uname"]i["utid"]=f["utid"]i["pid"]=f["pid"]i["dress_id"]=f["dress_id"]i[
"guild_id"]=f["guild_id"]i["fight_force"]=f["fight_force"]i["vip"]=f["vip"]or 1 i["level"]=f["level"]i["avatar_id"]=f[
"avatar_id"]or 0 i["rank"]=h local k=g.databaseManager.heroReader:getInfoById(f["utid"])local l=k["init_quality"]i[
"quality"]=l c[j]=i local m={}m["uid"]=j d[h]=m end return c,d end end)
