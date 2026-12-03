local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RB=_P.rb
_R("game/dbReader/HuntDeerConfigReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)_id=1
function getDBNameConfig(a)return{databaseName="huntDeer",tableName="huntDeer_config"}end
_B(_M,"getConfig",729)
function getOpenWeekDays(a)
local b=a:getConfig()
local c=b["start_end_time"]
return c[1],c[2]
end
function getDoubleWeekDays(a)local b=a:getConfig()return b["double_time"]end
function getOpenDaysEndTime(a)
local b=a:getConfig()
local c=b["award_time"]
local d=g.timeManager:getServerTime()
local e=g.timeUtil:getDateByTime(d)
local f=tonumber(string.sub(c,1,2))
local h=tonumber(string.sub(c,3,4))
local i=tonumber(string.sub(c,5,6))
return g.timeUtil:getTimeByDate({year=e.year,month=e.month,day=e.day,hour=f,min=h,sec=i})
end
function getOpenDayStopTime(a)
local b=a:getConfig()
local c=b["stop_time"]
local d=g.timeManager:getServerTime()
local e=g.timeUtil:getDateByTime(d)
local f={}
for h,i in pairs(c)do
local j=tonumber(string.sub(i,1,2))
local k=tonumber(string.sub(i,3,4))
local l=tonumber(string.sub(i,5,6))
local m=g.timeUtil:getTimeByDate({year=e.year,month=e.month,day=e.day,hour=j,min=k,sec=l})
table.insert(f,m)
end
return f
end
function getFailAcitiveTime(a)
local b=a:getConfig()
local c=b["fail_acitive_time"]
local d=g.timeManager:getServerTime()
local e=g.timeUtil:getDateByTime(d)
local f={}
for h,i in pairs(c)do
local j=tonumber(string.sub(i,1,2))
local k=tonumber(string.sub(i,3,4))
local l=tonumber(string.sub(i,5,6))
local m=g.timeUtil:getTimeByDate({year=e.year,month=e.month,day=e.day,hour=j,min=k,sec=l})
table.insert(f,m)
end
return f
end
function getNoneOccupyRewardWeek(a)local b=a:getConfig()return b["blank_position_award"]end
function getPassFightVipLimit(a)local b=a:getConfig()return b["pass_fight_vip_limit"]end end)
_R("game/dbReader/HuntDeerPositionReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="huntDeer",tableName="huntDeer_position"}end
function getInfoByPosAndQuality(a,b,c)
local d=a:getIdsByConditionStr(string.format('city_quality = "%d"',c))
if not d then
return
end
for e,f in ipairs(d)do
local g=a:getRowById(f)
local h=g["position_section"]
if b>=h[1]and b<=h[2]then
return g
end
end
end end)
_R("game/dbReader/JobListReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="job",tableName="job_list"}end
function getRowById(a,b)return super.getRowById(a,b)end
function getAllJobRanks(a)if not a.jobRankList then a:_init()end return a.jobRankList end
function getAllRecordsByRank(a,b)
if not a.jobRankRecords then a:_init()end
return a.jobRankRecords[b]or{}
end
function _init(a)
a.jobRankList={}
a.jobRankRecords={}
a.jobFirstLevelPerRank={}
local b=a:getAllIds()
for c,d in ipairs(b)do
local e=a:getRowById(d)
local f=e.jobtier
if a.jobRankRecords[f]then
table.insert(a.jobRankRecords[f],e)
else
table.insert(a.jobRankList,f)
a.jobRankRecords[f]={e}
a.jobFirstLevelPerRank[f]=d
end
end
end
function getLevelById(a,b)
if not a.jobFirstLevelPerRank then a:_init()end
local c=a:getRowById(b)
local d=c.jobtier
return b-a.jobFirstLevelPerRank[d]+1
end
function getDesList(a)
if a.des then return a.des end
a.des={}
local b=a:getAllIds()
for c,d in ipairs(b)do
local e=a:getRowById(d)
if e.gift_des2 then
local f=string.gsub(e.gift_des2,"\\n","\n")
table.insert(a.des,{d,f})
end
end
return a.des
end
function getHalidomGiftList(a)
if a.halidomGiftList then return a.halidomGiftList end
a.halidomGiftList={}
local b=a:getAllIds()
for c,d in ipairs(b)do
local e=a:getRowById(d)
if e.HalidomEffect then
table.insert(a.halidomGiftList,{d,e.HalidomEffect})
end
end
return a.halidomGiftList
end end)
_R("game/dbReader/LevelUpCostReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="level_up_cost",tableName="level_up_cost"}end
function getDataByIdAndLevel(a,b,c)
if b and c then
local d=a:getRowById(b)
if d then
local e="exp_"..c
return d[e]
end
end
return{}
end
function getAllCostByIdAndLevel(a,b,c)
if b and c then
local d=a:getRowById(b)
if d then
local e=c
local f={}
while(e>=0)do
local g=a:getDataByIdAndLevel(b,e)
if g then
for h,i in pairs(g)do
local j=i[1]
local k=i[2]
local l=i[3]
if j and k and l then
local m=0
if not f[j]then
f[j]={}
end
if f[j][k]then
m=f[j][k]
end
f[j][k]=m+l
end
end
end
e=e-1
end
local n={}
for o,p in pairs(f)do
local q={}
q[1]=o
for r,s in pairs(p)do
local t=0
if not q[2]then
q[2]=r
end
if q[2]==r and q[3]then
t=q[3]
end
q[3]=s+t
end
table.insert(n,q)
end
return n
end
end
end end)
_R("game/dbReader/LevelUpExpReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
HERO_CONFIG_ID=1
PLAYER_CONFIG_ID=2
_B(_M,"_getConfigById",4013)
function getTotalExpByIdAndLevel(a,b,c)
c=tonumber(c)
local d=c-1
local e=0
while(d>=0)do
local f="exp_"..d
local g=tonumber(a:_getConfigById(b)[f])or 0
e=e+g
d=d-1
end
return e
end
_B(_M,"getNextLevelNeedExpById",4569)
function getLevelByTotalExp(a,b,c,d)
c=tonumber(c)
c=c or 1
local e=c+1
local f=c
while(b>=a:getTotalExpByIdAndLevel(d,e))do
if(a:checkLevelCanUp(d,f)==false)then
break
end
f=f+1
e=e+1
end
return f
end
function checkLevelCanUp(a,b,c)
c=tonumber(c)
local d=c
local e="exp_"..d
local f=tonumber(a:_getConfigById(b)[e])
if(f==nil)then
return false
end
return true
end
function getDBNameConfig(a)return{databaseName="level_up_exp",tableName="level_up_exp"}end end)
_R("game/dbReader/LevelUpProbabilityReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)
return{databaseName="level_up_probability",tableName="level_up_probability"}
end
function getRateByIdAndLevel(a,b,c)
if b and c then
local d=a:getRowById(b)
if d then
local e="pro_"..c
return d[e]
end
end
return{}
end end)
_R("game/dbReader/LvUpMasterReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getAttr(a,b,c)
local d=a:getRowById(b)
if(c>0)then
local e="attr_"..c
return d[e]
else
return{}
end
end
function getMasterLevel(a,b,c)
local d=a:getRowById(b)
local e=0
for f,g in ipairs(d["open_lv"])do
if(c>=g)then
e=f
end
end
return e
end
function getMinLevel(a,b,c)
c=math.min(a:getMasterLevelMaxLimit(b),c)
local d=a:getRowById(b)
return d["open_lv"][c]
end
function getMasterLevelMaxLimit(a,b)local c=a:getRowById(b)return#c["open_lv"]end
function getDBNameConfig(a)return{databaseName="lv_up_master",tableName="lv_up_master"}end end)
_R("game/dbReader/MaxFloorBaseReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function _getDataByMaxNum(a,b)
local c={}
for d=1,b do
if a:checkHasId(d)then
c[d]=a:getRowById(d)
else
c[d]=-1
end
end
return c
end end)
_R("game/dbReader/MonsterReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="monster",tableName="monster"}end
function getRowById(a,b)
if(a.recordMap==nil)then
a.recordMap={}
end
local c=a.recordMap[b]
if(c==nil)then
local d=super.getRowById(a,b)
local e=g.databaseManager.monsterTmplReader:getRowById(d["prototype_id"])
c={}
for f,h in pairs(g.databaseManager.monsterTmplReader.columnNames)do
c[h]=e[h]
end
for i,j in pairs(a.columnNames)do
local k=d[j]
if(type(k)=="array")then
if(#k>0)then c[j]=k end
elseif(k)then
c[j]=k
end
end
a.recordMap[b]=c
end
return c
end end)
_R("game/dbReader/NewDialogReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
subDialogReader=subDialogReader or require("game.dbReader.CommonDbReader"):new("dialog","dialog",true)
DialogDataDto=_RM"dialog.DialogDataDto"
DialogConst=_RM"dialog.DialogConst"
_B(_M,"isCacheData",6)
function getDBNameConfig(a)return{databaseName="dialog",tableName="dialog_group"}end
function getDialogInfoById(a,b)
local c=a:getRowById(b)
local d={}
local e=1
local f=nil
local g=c.dialog_group
local h=c.canSkip
while(true)do
if(e>#g)then
if f then
f.buttons={{btnCmdType=DialogConst.m_nCloseCmd,linkData="",text=""}}
end
break
end
local i=g[e]
local j=a:getDialogDataDtoById(i,e)
j.canskip=h
f=j
table.insert(d,e,j)
e=e+1
end
return d
end
function getDialogDataDtoById(a,b,c,d)
local e=subDialogReader:getRowById(b)
local f=DialogDataDto:new()
f.dialogType=1
f.id=c or 1
f.msg=e["dialog"]
f.talkName=e["dialog_name"]
if string.upper(f.talkName)=="[HERO]"then
f.talkName=g.mainData.userdata.uname
end
if d then
f.buttons={{btnCmdType=DialogConst.m_nCloseCmd,linkData="",text=""}}
else
f.buttons={{btnCmdType=DialogConst.m_nNext,linkData=c+1,text=""}}
end
local h=e["talker"]
f.leftHeaderId=h[1]
f.rightHeaderId=h[2]
f.dirType=e["direction"]
f.rowNum=e["row_num"]or 1
f.soundId=e["sound"]
f.solicitation_animation=e["solicitation_animation"]
f.statId=e["point_id"]
return f
end
function _groupDialogDto(a)
a.id=nil
a.msg=nil
a.dialogType=1
a.leftHeaderId=1
a.rightHeaderId=2
a.dirType=1
a.talkName=""
a.buttons=nil
a.soundId=nil
a.isMotionScreen=false
a.dialogEndPauseTime=5
end end)
_R("game/dbReader/NormalInfoReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getNormalInfoById",764)
function getDBNameConfig(a)return{databaseName="item_normal",tableName="item_normal"}end
_B(_M,"getIdsByType",2992)
function getProgressExpById(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["progress_exp"]
end
end
end end)
_R("game/dbReader/OpenSwitchReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="function_node",tableName="function_node"}end
_B(_M,"getInfoById",1351)
function getAllDataIdsByCurLevel(a,b)
return a:getIdsByConditionStr(string.format('require_lv == "%d"',b))
end
function getAllDataIdsByCopyId(a,b)
return a:getIdsByConditionStr(string.format('require_strongh_id == "%d"',b))
end
function getAllDataIdsByTaskId(a,b)
return a:getIdsByConditionStr(string.format('require_mission_id == "%d"',b))
end
function isTurnMainById(a,b)
local c=a:getRowById(b)
if c==nil then Logger.showFatal("功能节点function_node表找不到id:%d,找策划",b)end
return c.is_turn_main==1
end
function isHintById(a,b)
local c=a:getRowById(b)
if c==nil then Logger.showFatal("功能节点function_node表找不到id:%d,先看代码，再找策划",b)end
return c.is_hint==1
end
function openDesById(a,b)
local c=a:getRowById(b)
if c==nil then Logger.showFatal("功能节点function_node表找不到id:%d,先看代码，再找策划",b)end
return c.open_des
end
function preOpenDes(a,b)
local c=a:getRowById(b)
if c==nil then Logger.showFatal("功能节点function_node表找不到id:%d,先看代码，再找策划",b)end
return c.function_pre_open_des
end
function functionPreOpenTips(a,b)
local c=a:getRowById(b)
if c==nil then Logger.showFatal("功能节点function_node表找不到id:%d,先看代码，再找策划",b)end
if c.function_pre_open_tips==nil then c.function_pre_open_tips=lang("translate_54")..b end
return c.function_pre_open_tips
end
_B(_M,"isCacheData",6)
function getAllDataIdsByLevelGap(a,b,c)
local d={}
for e=b,c do
local f=a:getAllDataIdsByCurLevel(e)
for g,h in ipairs(f)do
table.insert(d,h)
end
end
return d
end end)
_R("game/dbReader/PassCityReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="passCity",tableName="pass_city"}end
_B(_M,"getInfoById",1351)
function getTotalPointsNum(a)local b=a:getAllIds()return#b end
function getStartPointById(a,b)local c=a:getInfoById(b)return c.start_id end end)
_R("game/dbReader/PictureOffsetReader",function()return function(...)
module(...,seeall("game.dbReader.BaseDBReader"),package.seeall)
function isCacheData(self)return true end
function getPictureInfoById(self,id)if not id or tonumber(id)==0 then return nil end local dbTable=self:getRowById(id)
if not dbTable then return nil end local url=string.format("%s%s%s",g.resPathConst.GameImage,dbTable.pic_id,g.fileTypeConst.PNG)
local flip=dbTable.pic_flip local offset=dbTable.pic_offset if offset[1]==nil or offset[2]==nil then
Logger.showFatal("picture_offset表配置错误，pic_offset没有填对, id："..id)end local scale=dbTable.scale if#scale==0 then
scale={1,1}end local anchorOffset=dbTable.centre_offset if#anchorOffset==0 then anchorOffset=nil end
return{id=id,url=url,flip=flip,x=offset[1],y=offset[2],scaleX=scale[1],scaleY=scale[2],anchorOffset=anchorOffset}
end function getDBNameConfig(self)return{databaseName="picture_offset",tableName="picture_offset"}end
end end,true)
_R("game/dbReader/PlayerTitleReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"isCacheData",8)
function getDBNameConfig(a)return{databaseName="player_title",tableName="player_title"}end
function createAchievementToTitleTb(a)
local b={}
for c,d in ipairs(a:getAllIds())do
local e=a:getRowById(d)
b[e.achievement_id]=d
end
return b
end end)
_R("game/dbReader/PopularityReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getInfoById",1351)
function getAllPopularityByType(a,b)
return a:getIdsByConditionStr(string.format('is_add_minus == "%d"',b))
end
_B(_M,"isCacheData",6)
function getDBNameConfig(a)return{databaseName="popularity",tableName="popularity"}end end)
_R("game/dbReader/PostReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getTaskInfoById",1351,"isCacheData",8)
function getDBNameConfig(a)return{databaseName="post",tableName="post"}end
function getFreeDrinkByPost(a,b)return a:getRowById(b).free_drink end
function getTowerLimitByPost(a,b)return a:getRowById(b).tower_limit end
function getCelebrityChallengeLimitByPost(a,b)
return a:getRowById(b).celebrity_challenge_limit
end
function getImposeLimitByPost(a,b)return a:getRowById(b).impose_limit end
function getRobLimitByPost(a,b)return a:getRowById(b).rob_limit end
function getTradeLimitByPost(a,b)return a:getRowById(b).trade_limit end
function getGrabLimitByPost(a,b)return a:getRowById(b).grab_limit end
function getChatLimitByPost(a,b)return a:getRowById(b).chat_limit end end)
_R("game/dbReader/PreySpiritReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
PreySpiritDto=_RS"preySpirit.PreySpiritDto"
function getAllDtos(a)
if a._allDtos then return a._allDtos end
a._allDtos={}
local b=a:getAllIds()
for c,d in ipairs(b)do
a._allDtos[c]=a:getPreySpiritDto(d)
end
return a._allDtos
end
function getPreySpiritDto(a,b)
local c=a:getRowById(b)
local d=PreySpiritDto:new()
d:parseDbTable(c)
return d
end
_B(_M,"isCacheData",8)
function getDBNameConfig(a)return{databaseName="preySpirit",tableName="get_spirit"}end end)
_R("game/dbReader/PriceIconReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getName(a,b)return a:getValueByIdAndKey(tonumber(b),"name")end
function getQualityById(a,b)return a:getValueByIdAndKey(tonumber(b),"quality")or 1 end
function getDes(a,b)return a:getValueByIdAndKey(tonumber(b),"des")end
_B(_M,"isCacheData",8)
function getDBNameConfig(a)return{databaseName="priceicon",tableName="resource_des"}end end)
_R("game/dbReader/RaffleHotHeroReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="hot",tableName="hot"}end
_B(_M,"getNameByID",2993)
function getObserverIDByID(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["observer_id"]
end
end
end
function getObserverTypeByID(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["type"]
end
end
end end)
_R("game/dbReader/RaffleHotReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="raffle_hot",tableName="raffle_hot"}end
_B(_M,"getNameByID",2993)
function getHotIdByID(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["hot_id"]
end
end
end
function getOtherHotIdByPos(a,b,c,d)
if c and d then
local e=a:getRowById(b)
if e then
local f=e["other_hot_ids_"..c]
return f[d][1]
end
end
end
function getRewardsIdByHotId(a,b,c)
if b and c then
local d=a:getRowById(b)
if d then
local e=d["raffle_box_reward"..c]
return e
end
end
end end)
_R("game/dbReader/RaffleReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="raffle",tableName="raffle"}end
_B(_M,"getNameByID",2993)
function getLuckyHeroHeads(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["luck_hero_head"]
end
end
end
function getDesByID(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["des"]
end
end
end
function getBackImageByID(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["pic"]
end
end
end
function getFreeRaffleRecovery(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["free_raffle_recovery"]
end
end
end
function getFreeRaffleCD(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["free_raffle_cd"]
end
end
end
function getRaffleCostItem(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["raffle_item"]
end
end
end
function getRaffleCost(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["raffle_cost"]
end
end
end
function getRaffleSpecailItem(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["raffle_cost_token"]
end
end
end
function getRecoveryType(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["recovery_type"]
end
end
end
function getMultiRaffleNumber(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["multi_raffle_number"]
end
end
end
function getMultiRaffleCostItem(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["multi_raffle_item"]
end
end
end
function getMultiRaffleCostSpecialItem(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["multi_raffle_cost_token"]
end
end
end
function getMultiRaffleCost(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["multi_raffle_cost"]
end
end
end
function getFirstMultiRaffleCost(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["first_ten"]
end
end
end
function getFirstMultiRaffleSpecialItem(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["first_ten_token"]
end
end
end
function getBaseCount(a,b)
if b then
local c=a:getRowById(b)
if c then
return tonumber(c["base_count"])
end
end
end
_B(_M,"getCountdrop",6648)
function getAllReviewHero(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["show_heroes"]
end
end
end
function getMaxLuckNum(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["luck_top"]
end
end
end
function getLuckHeroGift(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["luck_hero_gift"]
end
end
end
function getLuckHeroLuck(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["limit_luck_gift"]
end
end
end
function getLuckHeroGiftLimit(a,b,c)
if b then
local d=a:getRowById(b)
if d then
return d["raffle_box_reward"..c]
end
end
end
function getHotArrytb(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["hot"]
end
end
end
function getHotRreshTime(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["refresh_time"]
end
end
end
function getHotRreshPrice(a,b)
if b then
local c=a:getRowById(b)
if c then
return c["refresh_price"]
end
end
end end)
_R("game/dbReader/RandArmyConditionRewardReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)
return{databaseName="randArmy",tableName="randArmy_condition_reward"}
end
function getScoreAndRewardByLevel(a,b)
local c=a:getAllIds()
for d,e in ipairs(c)do
local f=a:getRowById(e)
if f["lv_range"][1]<=b and f["lv_range"][2]>=b then
return f["condition_number"],f["reward"]
end
end
end end)
_R("game/dbReader/RebelConfigReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"isCacheData",8)
function getMaxRewardID(a,b)
local c=a:getRowById(1).damage_reward_limit
return g.util.getYByX(c,b)[2]
end
function getDBNameConfig(a)return{databaseName="rebel",tableName="rebel_config"}end end)
_R("game/dbReader/RebelRewardReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)_rewardList=nil
_B(_M,"isCacheData",8)
function initRewardData(a)a._rewardList=a:getAllIds()end
function getList(a)return a._rewardList end
function getDBNameConfig(a)return{databaseName="rebel",tableName="rebel_reward"}end end)
_R("game/dbReader/ShopConfigReader",function(...) return _RB"DbSchemaRegistry".get("game.dbReader.ShopConfigReader") end)
_R("game/dbReader/ShopWareGoldReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getShopItemById",764)
function getBuyNumByTid(a,b)
local c=a:getIdsByConditionStr(string.format('item_id_num like "%%%d%%"',b))
if#c>0 then
local d=a:getShopItemById(c[1])
return d.item_id_num[1][3]
else
Logger.showFatal("钻石商店没有此物品 id为%s",b)
end
end
function getDBNameConfig(a)return{databaseName="shop",tableName="gold_ware"}end end)
_R("game/dbReader/SingletonConfigBaseReader",function()return function(...)
module(...,seeall("game.dbReader.BaseDBReader"),package.seeall)
function getConfig(self)if self._config==nil then self._config=self:getRowById(1)end return self._config
end function _getDbByKeyImpl(self,name)local config=self:getConfig()return config and config[name]or nil
end
end end,true)
_R("game/dbReader/SkillReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getRecord",764)
function getDBNameConfig(a)return{databaseName="skill",tableName="skill"}end
function script(a,b)
if not a or a==""then return nil end
local c="function fun(speller,causer,trigattacker,trigdefender,killer,victim,info,godAnimal_angry_probability) local data = 0 %s return data end return fun"
c=string.format(c,a)
local d=loadstring(c)
LuaAssert(d,"lua技能表填写错误:",b,a)
return d()
end end)
_R("game/dbReader/SoloConfigReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="solo",tableName="legend_config"}end
_B(_M,"getConfig",539)
function getSignLastTime(a)return a:getConfig()["applyTime"]end
function getStatusTimeMap(a)
local b={}
local c=a:getConfig()
local d=c["time_offset_standard"]
local e=c["lastTimeArr"]
local f=tonumber(string.sub(d,1,4))
local h=tonumber(string.sub(d,5,6))
local i=tonumber(string.sub(d,7,8))
local j=g.timeUtil:getTimeByDate({year=f,month=h,day=i,hour=0,min=0,sec=0})
for k,l in ipairs(e)do
local m=j+l[2]*3600*24+g.timeUtil:getSecondByStr(l[3])
b[l[1]]=m
end
return b
end
function getExistTb(a)
local b={}
local c=a:getConfig()
local d=c["exist_time"]
for e,f in ipairs(d)do
local h=f[1]
local i=f[2]
local j=tonumber(string.sub(h,1,4))
local k=tonumber(string.sub(h,5,6))
local l=tonumber(string.sub(h,7,8))
local m=tonumber(string.sub(i,1,2))
local n=tonumber(string.sub(i,3,4))
local o=tonumber(string.sub(i,5,6))
local p=g.timeUtil:getTimeByDate({year=j,month=k,day=l,hour=m,min=n,sec=o})
table.insert(b,p)
end
return b
end end)
_R("game/dbReader/SoloRankRewardReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="solo",tableName="legend_reward"}end
function getAllInfo(a)
local b=a:getAllIds()
local c={}
for d,e in ipairs(b)do
local f=a:getRowById(e)
table.insert(c,f)
end
return c
end end)
_R("game/dbReader/SoulSkillInfoReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="item",tableName="item_soulSkill"}end
function getRowById(a,b)
if(a.recordMap==nil)then
a.recordMap={}
end
local c=a.recordMap[b]
if(c==nil)then
c=super.getRowById(a,b)
local d={}
local e={}
for f,g in ipairs(c["base_ids"])do
d[g[1]]=g[2]
end
for h,i in ipairs(c["grow_ids"])do
e[i[1]]=i[2]
end
c["attrBaseMap"]=d
c["attrGrowMap"]=e
c["attrStarBaseMap"],c["attrStarGrowMap"],c["attrStarBaseMapPerStar"],c["attrStarGrowMapPerStar"]=a:calculateStar(c)
c["attrAwakeBaseMap"],c["attrAwakePercentMap"]=a:calculateAwake(c)
c["realSuitId"],c["compatibleSuitIds"]=a:getSuitId(c)
a.recordMap[b]=c
end
return c
end
function calculateStar(a,b)
local c=b.star_limit
local d={}
for e,f in pairs(b.star_attrs or{})do
d[f[1]]=f[2]
end
local h={[0]={}}
local i={[0]={}}
local j={[0]={}}
local k={[0]={}}
for l=1,c do
local m=g.databaseManager.soulSkillStarReader:getRowById(d[l])
h[l]=a:addAttrMap(h[l-1],m.base_attrs)
j[l]=a:addAttrMap(j[l-1],m.grow_attrs)
i[l]=m.base_attrs
k[l]=m.grow_attrs
end
return h,j,i,k
end
function calculateAwake(a,b)
local c=b.awake_limit
local d={}
for e,f in pairs(b.awake_attrs or{})do
d[f[1]]=f[2]
end
local h={[0]={}}
local i={[0]={}}
for j=1,c do
local k=g.databaseManager.soulSkillAwakeReader:getRowById(d[j])
h[j]=a:addAttrMap(h[j-1],k.base_attrs)
i[j]=a:addAttrMap(i[j-1],k.awake_attrs)
end
return h,i
end
_B(_M,"addAttrMap",5344)
function getSuitId(a,b)
local c={}
local d=nil
local e=b.quality
local f=b.suit_id
local h=g.databaseManager.soulSkillSuitBaseReader:getRowById(f)
for i,j in ipairs(h.quality)do
if j[1]==e then
d=j[2]
end
if j[1]<=e then
table.insert(c,j[2])
end
end
return d,c
end end)
_R("game/dbReader/SoundReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getRecord",764)
function getDBNameConfig(a)return{databaseName="sound",tableName="sound"}end
function getEffectLimitTime(a,b)
local c=a:getRecord(b).repeat_limit_time
if not c then c=0 end
return c
end end)
_R("game/dbReader/SpiritBookGiftReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"isCacheData",8)
function getDBNameConfig(a)
return{databaseName="spirit_book",tableName="spirit_book_talentGift"}
end
function getLvLimitMap(a)
local b=a:getRowById(1)
local c={}
for d,e in ipairs(b.spirit_book_lv_limit)do
c[e[1]]=e[2]
end
return c
end end)
_R("game/dbReader/SpiritInfoReader",function(...) module(...,seeall("game.dbReader.AttrMapBaseReader"),_PS)
_attrMaps={
{"attrBaseMap","base_ids",false},
{"attrGrowMap","grow_ids",false},
}
_spiritExpPositiveOnly=true
getSpiritExpGoodsTb=_getSpiritExpGoodsTbImpl
function getAdvanceItems(a,b,c)
if b and c then
c=c+1
local d=a:getRowById(b)
local e=d["progress_item_cost"]
local f=d["progress_item_cost_number"]
if e and f and e[c]and f[c]then
local g=e[c]
local h=f[c]
local i={}
for j,k in ipairs(g)do
local l=h[j]
if l and l>0 then
table.insert(i,{id=k,num=l})
end
end
return i
end
end
return{}
end
function getAdvanceCoin(a,b,c)
if b and c then
local d=a:getRowById(b)
local e=d["progress_copper_cost"]
c=c+1
if e and e[c]then
return e[c]
end
end
return 0
end
function getAdvanceNeedStrengthLv(a,b,c)
if b and c then
local d=a:getRowById(b)
local e=d["progress_need_lv"]
c=c+1
if e and e[c]then
return e[c]
end
end
return 0
end
function getDBNameConfig(a)return{databaseName="item",tableName="item_spirit"}end end)
_R("game/dbReader/SuitReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getAttr(a,b,c)
local d={}
local e=a:getRowById(b)
for f,g in ipairs(e["lock_num"])do
if(g==c)then
for h=1,f do
local i="astAttr"..h
local j=e[i]
for k,l in ipairs(j)do
table.insert(d,l)
end
end
end
end
return d
end
function getAttrPurpleGoldSuit(a,b,c)
local d={}
local e=a:getRowById(b)
for f,g in ipairs(e["lock_num"])do
if(g==c)then
local h=f
local i="astAttr"..h
local j=e[i]
for k,l in ipairs(j)do
table.insert(d,l)
end
end
end
return d
end
function getAttrPurpleGoldSuitAddAll(a,b,c)
local d={}
local e=a:getRowById(b)
for f,g in ipairs(e["lock_num"])do
if(g==c)then
local h=f
local i="super_astAttr"..h
local j=e[i]
for k,l in ipairs(j)do
table.insert(d,l)
end
end
end
return d
end
function getAttrByNum(a,b,c)
local d={}
local e=a:getRowById(b)
for f,g in ipairs(e["lock_num"])do
if(g==c)then
local h="astAttr"..f
local i=e[h]
for j,k in ipairs(i)do
table.insert(d,k)
end
end
end
return d
end
function getDBNameConfig(a)return{databaseName="suit",tableName="suit"}end end)
_R("game/dbReader/SuperMapBuilderReader",function(...) module(...,seeall("game.dbReader.CommonDbNewReader"),_PS)
function new(a,b,c,d)
if b~=nil and c~=nil then
return super.new(a,b,c,d)
end
return require("game.dbReader.BaseDBReader").new(a)
end
_B(_M,"ctor",1617)
function getDBNameConfig(a)
return a._dBNameConfig or a._dbConfig or{databaseName="clanContend",tableName="clanContend_build"}
end
_B(_M,"initData",148,"initAllDbData",4845,"getAllDbData",1785) end)
_R("game/dbReader/SwapCountryReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="swap",tableName="swap_country"}end
function getAllCanSwapData(a,b,c,d)
if not b or not c then
return
end
local e=a:getAllIds()
local f={}
local h=nil
local i={"country_wei","country_shu","country_wu","country_qun"}
for j,k in pairs(e)do
local l=a:getRowById(k)
if not h then
for m,n in pairs(i)do
local o=l[n]
local p=o[1][1]
if p==b then
h=n
break
end
end
end
local q=l[h]
local r=q[1][2]
local s=q[1][3]
if r==c then
if g.priceTypeConst.ITEM==c then
local t=g.itemFactory:getItemTypeByTid(s)
if t==d then
f[s]=true
end
else
f[s]=true
end
end
end
return f
end
function getAllCanSwapHeroByCountry(a,b)return a:getAllCanSwapData(b,g.priceTypeConst.HERO)end
function getAllCanSwapItemByCountry(a,b,c)
return a:getAllCanSwapData(b,g.priceTypeConst.ITEM,c)
end
function getSwapDataByID(a,b,c)
if not b then
return
end
local d=a:getAllIds()
local e=nil
local f={}
local g={"country_wei","country_shu","country_wu","country_qun"}
for h,i in pairs(d)do
local j=a:getRowById(i)
if not e then
for k,l in pairs(g)do
local m=j[l]
local n=m[1][1]
if n==c then
e=l
break
end
end
end
local o=j[e]
local p=o[1][3]
if b==p then
for q,r in pairs(g)do
if r~=e then
local s=j[r]
local t=s[1][1]
local u=s[1][3]
f[t]=u
end
end
break
end
end
return f
end end)
_R("game/dbReader/SwapReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
HERO=1
TREASURE=2
AWAKE=3
GODARM=4
GODANIMAL=5
BROCHURE=6
function getDBNameConfig(a)return{databaseName="swap",tableName="swap_new"}end
function getAllCanSwapData(a,b,c)
if not b then
return
end
local d=a:getAllIds()
local e={}
for f,g in pairs(d)do
local h=a:getRowById(g)
local i=h["type"]
local j=i[1][1]
local k=i[1][3]
if j and b==j then
local l=false
if b==a.TREASURE or b==a.GODARM or b==a.GODANIMAL or b==a.BROCHURE then
l=true
else
if c then
if k==0 then
l=true
end
else
if k>0 then
l=true
end
end
end
if l then
local m=h["swap"]
for n,o in pairs(m)do
e[o]=true
end
end
end
end
return e
end
function getAllCanSwapHero(a,b)return a:getAllCanSwapData(a.HERO,b)end
function getAllCanSwapTreasure(a)return a:getAllCanSwapData(a.TREASURE)end
function getAllCanSwapAwake(a,b)return a:getAllCanSwapData(a.AWAKE,b)end
_B(_M,"getAllCanSwapGodArm",727)
function getAllCanSwapGodAnimal(a)return a:getAllCanSwapData(a.GODANIMAL)end
function getAllCanSwapBrochure(a)return a:getAllCanSwapData(a.BROCHURE)end
function getSwapToData(a,b,c,d,e,f,g,h)
if not b or not c or not d then
return
end
e=e or 0
h=h or 0
local i=a:getAllIds()
local j={}
local k={}
for l,m in pairs(i)do
local n=a:getRowById(m)
local o=n["type"]
local p=o[1][1]
local q=o[1][2]
local r=o[1][3]
local s=o[1][4]
local t=o[1][5]
local u=false
if f then
if b==p and c==q and s==e and h==t
and r==0 then
local v=n["swap"]
for w,x in pairs(v)do
if g and x==g then
u=true
end
end
end
else
if b==p and c==q and r==d
and s==e and h==t then
u=true
end
end
if u then
local y=n["preview"]
for z,A in pairs(y)do
j[A]=true
end
k=n["spend_hero_jewel"]
if p==a.TREASURE then
k=n["spend"]
end
break
end
end
return j,k
end
function getSwapToHeroByQuali(a,b,c,d,e,f)
local h=nil
local i=g.databaseManager.heroReader:getRowById(f)
local j;
if i["awake_id"]then
local k=g.databaseManager.heroReader:getRowById(i["awake_id"])
if k["unupgrade_hero_id"]then
j=k["unupgrade_hero_id"]
else
j=i["awake_id"];
end
elseif i["unupgrade_hero_id"]then
j=i["unupgrade_hero_id"];
end
if j then
local l=g.databaseManager.heroReader:getRowById(j)
h=l["qualification"]
end
return a:getSwapToData(a.HERO,b,c,d,e,f,h)
end
function getSwapToTreasureByQuali(a,b)return a:getSwapToData(a.TREASURE,b,0)end
function getSwapToAwakeByQuali(a,b,c,d,e)
local f=g.itemFactory:getRecord(e)
local h=nil
if f["orange_arm_id"]then
local i=g.itemFactory:getRecord(f["orange_arm_id"])
h=i["item_class"]
end
return a:getSwapToData(a.AWAKE,b,c,0,d,e,h)
end
_B(_M,"getSwapToGodArmByQuali",2052)
function getSwapToGodAnimalByQuali(a,b,c,d)
return a:getSwapToData(a.GODANIMAL,b,c,0,nil,nil,d)
end
function getSwapToBrochureByQuali(a,b,c)return a:getSwapToData(a.BROCHURE,b,c)end
function getSwapCostTypeByType(a,b,c)
if not b then
return
end
local d=a:getAllIds()
local e={}
local f={}
for g,h in pairs(d)do
local i=a:getRowById(h)
local j=i["type"]
local k=j[1][1]
local l=j[1][2]
if b and b==k then
local m=false
if c then
if l==0 then
m=true
end
else
m=true
end
if m then
local n=i["spend_hero_jewel"]
if a.TREASURE==b then
n=i["spend"]
end
return n[1][1]
end
end
end
end end)
_R("game/dbReader/SwapRedReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)HERO=1 AWAKE=2 GODARM=3
function getDBNameConfig(a)return{databaseName="swap",tableName="swap_red"}end
function getAllCanSwapData(a,b)
if not b then
return
end
local c=a:getAllIds()
local d={}
for e,f in pairs(c)do
local g=a:getRowById(f)
local h=g["type"]
local i=h[1][1]
local j=h[1][3]
if i and b==i then
local k=false
if b==a.GODARM then
k=true
else
if j>0 then
k=true
end
end
if k then
local l=g["swap"]
for m,n in pairs(l)do
d[n]=true
end
end
end
end
return d
end
function getAllCanSwapHero(a)return a:getAllCanSwapData(a.HERO)end
function getAllCanSwapAwake(a)return a:getAllCanSwapData(a.AWAKE)end
_B(_M,"getAllCanSwapGodArm",727)
function getSwapToData(a,b,c,d,e)
if not b or not c or not d then
return
end
e=e or 0
local f=a:getAllIds()
local g={}
local h={}
for i,j in pairs(f)do
local k=a:getRowById(j)
local l=k["type"]
local m=l[1][1]
local n=l[1][2]
local o=l[1][3]
local p=l[1][4]
local q=false
if b==m and c==n and o==d and
e==p then
q=true
end
if q then
local r=k["preview"]
for s,t in pairs(r)do
g[t]=true
end
h=k["spend"]
break
end
end
return g,h
end
function getSwapToHeroByQuali(a,b,c,d)return a:getSwapToData(a.HERO,b,c,d)end
function getSwapToAwakeByQuali(a,b,c)return a:getSwapToData(a.AWAKE,b,c)end
_B(_M,"getSwapToGodArmByQuali",2052)
function getSwapCostTypeByType(a,b)
if not b then
return
end
local c=a:getAllIds()
local d={}
local e={}
for f,g in pairs(c)do
local h=a:getRowById(g)
local i=h["type"]
local j=i[1][1]
local k=i[1][2]
if b and b==j then
local l=h["spend"]
return l[1][1]
end
end
end
function getSwapHeroCostType(a)return a:getSwapCostTypeByType(a.HERO)end
function getAwakeCostTypeByType(a)return a:getSwapCostTypeByType(a.AWAKE)end
function getGodArmCostTypeByType(a)return a:getSwapCostTypeByType(a.GODARM)end end)
_R("game/dbReader/TopkingConfigReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="topKing",tableName="topKing_config"}end
_B(_M,"getConfig",539)
function getAllLastTime(a)return a:getConfig()["continue_time"]end
function getMatchCd(a)return a:getConfig()["matching_cd"]end
function getMatchTime(a)
local b=a:getConfig()
local c=b["activity_matching_time"]
local d=function(a)
local b=g.timeManager:getServerTime()
local c=g.timeUtil:getDateByTime(b)
local d=tonumber(string.sub(a,1,2))
local e=tonumber(string.sub(a,3,4))
local f=tonumber(string.sub(a,5,6))
local h=g.timeUtil:getTimeByDate({year=c.year,month=c.month,day=c.day,
hour=d,min=e,sec=f})
return h
end
local e={}
for f,h in pairs(c)do
local i=d(h[1])
local j=d(h[2])
local k={}
k["start_time"]=i
k["end_time"]=j
table.insert(e,k)
end
return e
end
function getOpenTime(a)
local b=a:getConfig()
local c=b["open_time"]
local d=nil
local e=nil
local f=g.timeManager:getServerTime()
local h=0
for i,j in ipairs(c)do
local k=tonumber(string.sub(j,1,4))
local l=tonumber(string.sub(j,5,6))
local m=tonumber(string.sub(j,7,8))
local n=g.timeUtil:getTimeByDate({year=k,month=l,day=m,hour=0,min=0,sec=0})
if f>n then
d=n
else
if not d then
return n,i
else
return d,h
end
end
e=n
h=i
end
return e,h
end
function getEndTime(a)local b=a:getOpenTime()return b+a:getAllLastTime()end
function getLstOpenTime(a)
local b,c=a:getOpenTime()
if(c-1)>0 then
local d=a:getConfig()
local e=d["open_time"]
local f=e[c-1]
local h=tonumber(string.sub(f,1,4))
local i=tonumber(string.sub(f,5,6))
local j=tonumber(string.sub(f,7,8))
local k=g.timeUtil:getTimeByDate({year=h,month=i,day=j,hour=0,min=0,sec=0})
return k
else
local l=a:getAllLastTime()
local m=g.timeManager:getServerTime()
if m>(b+l)then
return b
end
end
end
function getRecentlyOpenTime(a)
local b=g.timeManager:getServerTime()
local c=a:getConfig()
local d=c["open_time"]
local e,f=a:getOpenTime()
local h=a:getEndTime()
local i=f
if b<e then
i=f-1
elseif b<h then
i=f-1
else
i=f
end
local j=3
local k=#d
local l={}
local m=math.max(1,i-2)
for n=m,i do
local o=d[n]
local p=tonumber(string.sub(o,1,4))
local q=tonumber(string.sub(o,5,6))
local r=tonumber(string.sub(o,7,8))
local s=g.timeUtil:getTimeByDate({year=p,month=q,day=r,hour=0,min=0,sec=0})
local t=s+a:getAllLastTime()
local u={}
u["start_time"]=s
u["end_time"]=t
table.insert(l,u)
end
return l
end
function getExpByNeedGold(a)local b=a:getConfig()return b["gold_exp"]end
function getExpByNeedPoint(a)local b=a:getConfig()return b["huoyuedian_exp"]end
function getJumpFightVipLevel(a)local b=a:getConfig()return b["vip_limit"]end end)
_R("game/dbReader/TopkingIntegralReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="topKing",tableName="topKing_integral"}end
function getIdByIntegral(a,b)
local c=a:getAllIds()
local d=nil
for e,f in ipairs(c)do
local g=a:getRowById(f)
local h=g["integral"]
if b>=h then
d=f
else
return d
end
end
return d
end
function getNeedIntegralById(a,b)local c=a:getRowById(b)return c["integral"]end
function getRewardScanData(a)
local b={}
local c={}
local d=a:getAllIds()
local e=#d
local f={}
for g=1,e do
local h=d[g]
local i=a:getRowById(h)
local j=i["preview_class"]
if i.show_class==0 then
if not f["limit_star_start"..j]then
f["limit_star_start"..j]=i.star_num
end
end
end
for k=e,1,-1 do
local l=d[k]
local m=a:getRowById(l)
local n=m["type"]
local o=m["preview_class"]
local p=m["show_class"]
local q=m["star_num"]
local r=false
if c[n]then
if not c[n][o]then
r=true
c[n][o]=true
end
else
c[n]={}
c[n][o]=true
r=true
end
if r then
local s={}
s["reward"]=m["reward"]
if p>0 then
s["name"]=a:getNameNotStarById(l)
else
s["name"]=m["dan_grading"]..f["limit_star_start"..o].."-"..q..lang("translate_990")
end
table.insert(b,s)
end
end
return b
end
function getIdByScore(a,b)return a:getIdByIntegral(b)end
function getNameByScore(a,b)local c=a:getIdByScore(b)return a:getNameById(c)end
function getNameById(a,b)
local c=a:getRowById(b)
local d=c["dan_grading"]
local e=c["star_num"]
local f=c["show_class"]
if f and f>0 then
local h=c["class"]
return d..g.util:getRomeNumberByNumber(h)..lang("arm_26")..e..lang("translate_990")
else
return d..e..lang("translate_990")
end
end
function getNameNotStarById(a,b)
local c=a:getRowById(b)
local d=c["dan_grading"]
local e=c["show_class"]
if e and e>0 then
local f=c["class"]
return d..g.util:getRomeNumberByNumber(f)..lang("arm_26")
else
return d
end
end
function getDiPathByScore(a,b)local c=a:getIdByScore(b)return a:getDiPathById(c)end
function getDiPathById(a,b)
local c=a:getRowById(b)
local d=string.format("%s%s%s.png",g.resPathConst.GameImage,"topKing/",c["resource_di"])
return d
end
function getLength(a)local b=a:getAllIds()return#b end
function getTheSameTypeById(a,b)
local c={}
if b then
local d=a:getRowById(b)
local e=d["type"]
local f=a:getAllIds()
for g,h in ipairs(f)do
local i=a:getRowById(h)
if i["type"]==e then
table.insert(c,h)
end
end
end
return c
end end)
_R("game/dbReader/TownPlunderReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"isCacheData",8)
function getDBNameConfig(a)return{databaseName="rob",tableName="rob"}end
function getPlunderMainbaseLvMulti(a)return a:getRowById(1).rob_hall_lv end
function getRobMarketMulti(a)return a:getRowById(1).rob_market_store/10000 end
function getRobWorkshopMulti(a)return a:getRowById(1).rob_workshop_store/10000 end
function getRobMainbaseMulti(a)return a:getRowById(1).rob_hall_store/10000 end end)
_R("game/dbReader/TreasureInfoReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getFragmentInfoById",764,"getRowById",7632)
function getDBNameConfig(a)return{databaseName="item",tableName="item_treasure"}end
_B(_M,"getTreasureAdvanceItems",7386,"getTreasureAdvanceCoin",5019,"getTreasureExpGoodsTb",6310,"getTreasureAdvanceTotalCostItem",7372) end)
_R("game/dbReader/TrialRoadConfigReader",function(...) module(...,seeall("game.dbReader.SingletonConfigBaseReader"),_PS)
getDbByKey=_getDbByKeyImpl
function getDBNameConfig(a)return{databaseName="TrialRoad",tableName="TrialRoad_config"}end
function getFightScene(a)
local b=g.databaseManager.trialRoadConfigReader:getDbByKey("battle_background")
return{b}
end end)
_R("game/dbReader/TrialRoadIntegralReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)return{databaseName="TrialRoad",tableName="TrialRoad_integral"}end
function getRowByIntegral(a,b)
local c=a:getAllIds()
local d=nil
for e,f in pairs(c)do
local g=a:getRowById(f)
if b<g.integral then
d=f-1
break
end
end
if d==nil then d=c[#c]end
return a:getRowById(d)
end
function isMaxDanById(a,b)
local c=a:getAllIds()
if b==c[#c]then return true end
return false
end end)
_R("game/dbReader/VipReader",function()return function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
RaffleConst=_RC"RaffleConst"
_B(_M,"isCacheData",8)
function getDBNameConfig(a)return{databaseName="vip",tableName="vip"}end
function getMultiSweepVipLevel(a)
local b=a:getAllIds()
local c=0
for d,e in ipairs(b)do
local f=a:getRowById(e)
local g=f.is_multi_sweep
if g==1 then
return f.vip_level
end
c=f.vip_level
end
Logger.showFatal("vip表中的is_multi_sweep没有一个是1，获取多次扫荡需求的vip等级全部都是0")
return c+1
end
function _getIdByVipLevel(a,b)
b=tonumber(b)or 0
local c=a:getIdsByConditionStr(string.format('vip_level = "%d"',b))
return c and c[1]or 1
end
function getTrainingPosLimit(a)
local b=a:getAllIds()
local c=0
local d={}
for e,f in ipairs(b)do
local g=a:getRowById(f)
local h=g.vip_level
local i=g.buyable_seat_limit
if i>c then
for j=c+1,i do
d[j]=h
end
c=i
end
end
return d
end
function getVipDes(a,b)
local c=a:_getIdByVipLevel(b)
local d=a:getRowById(c)
return d["des"],d["des_add"]
end
function getIsShowInPanel(a,b)
local c=a:_getIdByVipLevel(b)
local d=a:getRowById(c)
return d["is_show"]
end
function getRaffleFreeLimitById(a,b,c)
local d="raffle_free_limit"
local e=a:getValueByVipAndKey(b,d)
if e then
for f,g in pairs(e)do
if g and"table"==type(g)then
if c==tonumber(g[1])then
return tonumber(g[2])
end
end
end
end
end
function getTreasureStorage(a,b)
local c="increase_treasure_storage"
return a:getValueByVipAndKey(b,c)
end
function getAwakeStorage(a,b)
local c="increase_jewel_storage"
return a:getValueByVipAndKey(b,c)
end
function getSpiritStorage(a,b)
local c="increase_spirit_storage"
return a:getValueByVipAndKey(b,c)
end
function getPetStorage(a,b)local c="increase_pet_storage"return a:getValueByVipAndKey(b,c)end
function getGodStorage(a,b)
local c="increase_god_arm_storage"
return a:getValueByVipAndKey(b,c)
end
function getGodAnimalStorage(a,b)
local c="increase_god_animal_storage"
return a:getValueByVipAndKey(b,c)
end
function getTopAnimalStorage(a,b)local c="increase_top_animal_storage"return 0 end
function getTowerSweepLv(a)
local b=a:getAllIds()
for c,d in ipairs(b)do
local e=a:getRowById(d)
if e["tower_sweep"]==1 then
return e["vip_level"]
end
end
end
function getValueByVipAndKey(a,b,c)
local d=a:_getIdByVipLevel(b)
return a:getValueByIdAndKey(d,c)
end
function getMaxVipLevel(a)local b=a:getAllIds()return table.getn(b)-1 end
function getExploreSweepLv(a)
local b=a:getAllIds()
for c,d in ipairs(b)do
local e=a:getRowById(d)
if e["is_explore_sweep"]==1 then
return e["vip_level"]
end
end
end
function getOpenFirstTenGodDiscount(a,b)
local c="open_first_pick"
local d=a:getValueByVipAndKey(b,c)
if d and 1==tonumber(d)then
return true
end
end
function getDotaSweepLv(a)
local b=a:getAllIds()
for c,d in ipairs(b)do
local e=a:getRowById(d)
if e["tower_sweep_open"]==1 then
return e["vip_level"]
end
end
end
function getVipLevelByExp(a,b)
local c=a:getAllIds()
local d=nil
local e="recharge_require"
local f=0
for g,h in ipairs(c)do
local i=a:getRowById(h)
local j=i[e]
if j>b then
d=i["vip_level"]-1
break
elseif j==b then
d=i["vip_level"]
break
else
f=math.max(f,j)
end
end
if not d and b>=f then
d=a:getMaxVipLevel()
end
return d
end
function getLeftExpByAllExp(a,b)
local c="recharge_require"
local d=a:getVipLevelByExp(b)
if d and d<a:getMaxVipLevel()then
local e=a:getValueByVipAndKey(d,c)
return b-e
end
return 0
end
function getNeedExpByLevel(a,b)
local c="recharge_require"
local d=a:getValueByVipAndKey(b,c)
if d and d>0 then
local e=b-1
local f=a:getValueByVipAndKey(e,c)or 0
return d-f
end
return 0
end
function isDailyCopySweepOpen(a,b)
return a:getValueByVipAndKey(b,"daily_copy_sweep_open")==1
end
function getArmAdvacneMutiTimesLv(a)
local b=a:getAllIds()
for c,d in ipairs(b)do
local e=a:getRowById(d)
if e["open_refine_five"]==1 then
return e["vip_level"]
end
end
end
function getLimitRaffleNum(a,b,c)
local d="limit_raffle_times"
local e=a:getValueByVipAndKey(b,d)
for f,g in pairs(e)do
if g[1]==c then
return g[2]
end
end
end
function getDailyCopyAddPercent(a,b)
local c="copydaily_percent"
return a:getValueByVipAndKey(b,c)or 0
end
function getNextDailyCopyAddPercent(a,b)
local c="copydaily_percent"
local d=a:getValueByVipAndKey(b,c)
local e=a:getMaxVipLevel()
local f=0
local g=0
if b<e then
for h=b+1,e do
local i=a:getValueByVipAndKey(h,c)
if i~=d then
g=h
f=i
break
end
end
end
return g,f
end
local _VIP_CLS=getfenv(1)
local VIP_KEY_GETTERS={
getMaxForceLevyNum="force_impose_limit",
getCopyResetNumLimit="copy_reset_limit",
getBuildingQueueMaxNum="worker_limit",
getChargeRequire="recharge_require",
getGiftOriginPrice="gift_origin_price",
getGiftCurrentPrice="gift_current_price",
getVipGif="vip_gift",
getTarvernPrimaryRefreshLimitByVipLv="tarvern_primary_refresh_limit",
getTarvernSeniorRefreshLimitByVipLv="tarvern_senior_refresh_limit",
getIsOpenTarvernShow="is_open_tarvern_show",
getCelebrityRefreshLimit="buy_celebrity_challenge_limit",
getFreeRaffleCdRelease="free_raffle_cd_release",
getFreeRaffleRecoveryRelease="free_raffle_recovery_release",
getRaffleRefreshLimit="raffle_refresh_times",
getIncreaseHeroStorage="increase_hero_storage",
getArmStorage="increase_arm_storage",
getGemStorage="increase_gem_storage",
getYanWuSoulStorage="increase_yanwu_soul_storage",
getCounsellorArmStorage="increase_counsellor_equip_storage",
getTowerBuyLimit="buy_tower_limit",
getTowerSweep="tower_sweep",
getWorldBossEliteLimitByVipLv="world_boss_elite_limit",
getExploreSweep="is_explore_sweep",
getBuyClanCopyAttackLimit="buy_clan_limit",
getDotaResetTimes="tower_reset_times",
getDotaSweepOpen="tower_sweep_open",
getDotaBuyLimit="buy_elite_tower",
getDotaNormalBuyLimit="dota_fight_num_limit",
getBuyCoinLimit="buy_coin_limit",
getFiendBuyLimit="fiend_num_buy_limit",
getDotaBoxOpenTimes="dota_box_open_times",
getMysteryShopOpen="open_mystery_ware",
getPreySpiritGoldBuyNum="spirit_buy_gold_num",
getPassCityMaxNum="pass_city_fight_num",
getPassCityRecoverBuyNum="pass_city_supply_limit",
getPassCityCanPass="pass_city_skip",
getBossBuyLifeNum="boss_buy_life",
getRecuitArmBuyLifeNum="arm_recuit_times",
getGodArmCanBuyAttackNum="goldarm_attack_times_buy_max",
getGodArmAttackNum="goldarm_attack_times",
getGodArmRecuitLimit="goldarm_recruit_times",
getBuyAwakeCopyTimes="buy_awakeCopy_time",
getWorldTeamOffrewardTime="world_team_offreward_time",
getGodAnimalAttackTimes="godanimal_attack_times",
getBabelTowerAttackTimes="babel_tower_buy",
getDiscoverBuyLimit="buy_elite_discover",
getPurgatoryBuyLimit="buy_purgatory_dota",
getChickenCityBuyLimit="chicken_city_buy",
getPassCityEliteBuyLimit="buy_elite_pass_city",
getTrialRoadFreshTims="trialRoad_refresh_num",
getClassicsWarBuyTimes="classics_war_buy_num",
getClassicsWarNoRewardFightTimes="classics_war_offreward_time",
getDevilCopyTimesBuyMax="devilCopy_times_buy_max",
getSoaringCopyTimesBuyMax="soaringCopy_times_buy_max",
getGodAnimalExploreBuyMax="explore_times_buy_max",
getHeroHighWashGoldTimes="hero_highWash_gold_times",
}
for fnName,colKey in pairs(VIP_KEY_GETTERS)do
_VIP_CLS[fnName]=function(a,b)
return a:getValueByVipAndKey(b,colKey)
end
end end end,true)
_R("game/dbReader/WorldChampionConfigReader",function(...) return _RB"DbSchemaRegistry".get("game.dbReader.WorldChampionConfigReader") end)
_R("game/dbReader/YanWuInfoReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getRowById(a,b)
if(a.recordMap==nil)then
a.recordMap={}
end
local c=a.recordMap[b]
if(c==nil)then
c=super.getRowById(a,b)
local d={}
local e={}
local f={}
local h={}
for i,j in ipairs(c["base_ids"])do
d[j[1]]=j[2]
end
for k,l in ipairs(c["grow_ids"])do
e[l[1]]=l[2]
end
for m,n in ipairs(c["quality_affix"])do
if not f[m]then
f[m]={}
end
if(type(n)=="table")then
for o,p in ipairs(n)do
if p~=0 then
table.insert(f[m],{p,c["quality_affix_num"][m][o]})
end
end
else
if b~=0 then
table.insert(f[m],{n,c["quality_affix_num"][m]})
end
end
end
for q,r in ipairs(c["quality_gift"])do
if not h[q]then
h[q]={}
end
if(type(r)=="table")then
for s,t in ipairs(r)do
if t~=0 then
local u=g.databaseManager.herogiftReader:getRowById(t).attri_ids
for v,w in ipairs(u)do
table.insert(h[q],{w[1],w[2]})
end
end
end
else
if r~=0 then
local x=g.databaseManager.herogiftReader:getRowById(r).attri_ids
for y,z in ipairs(x)do
table.insert(h[q],{z[1],z[2]})
end
end
end
end
c["attrBaseMap"]=d
c["attrGrowMap"]=e
c["attrProgressMap"]=f
c["attrProgressGiftMap"]=h
a.recordMap[b]=c
end
return c
end
function getAdvanceProgressItems(a,b,c)
if b and c then
c=c+1
local d=a:getRowById(b)
local e=d["quality_cost"]
local f=d["quality_costnum"]
if e and f and e[c]and f[c]then
local g=e[c]
local h=f[c]
local i={}
if(type(g)=="table")then
for j,k in ipairs(g)do
local l=h[j]
if l and l>0 then
local m={}
m["id"]=k
m["num"]=l
table.insert(i,m)
end
end
else
local n=h
if n and n>0 then
local o={}
o["id"]=g
o["num"]=n
table.insert(i,o)
end
end
return i
end
end
return{}
end
function getAdvanceProgressCoin(a,b,c)return 0 end
function getAdvanceCoin(a,b,c)
if b and c then
local d=a:getRowById(b)
local e=d["progress_copper_cost"]
c=c+1
if e and e[c]then
return e[c]
end
return 0
end
return 0
end
function getAdvanceItems(a,b,c)
if b and c then
c=c+1
local d=a:getRowById(b)
local e=d["progress_item_cost"]
local f=d["progress_item_cost_number"]
if e and f and e[c]and f[c]then
local g=e[c]
local h=f[c]
local i={}
if(type(g)=="table")then
for j,k in ipairs(g)do
local l=h[j]
if l and l>0 then
local m={}
m["id"]=k
m["num"]=l
table.insert(i,m)
end
end
else
local n=h
if n and n>0 then
local o={}
o["id"]=g
o["num"]=n
table.insert(i,o)
end
end
return i
end
end
return{}
end
function getSameTypeAllGiftIds(a,b)
local c={}
local d=a:getAllIds()
local e=a:getRowById(b).base_yanwuid
for f,h in ipairs(d)do
local i=a:getRowById(h)
if e==i.base_yanwuid then
for j,k in ipairs(i["quality_gift"])do
if(type(k)=="table")then
for l,m in ipairs(k)do
if m~=0 then
local n=g.databaseManager.herogiftReader:getRowById(m)
local o=j
local p=i.quality
local q=i.color
local r=n.name
local s=n.des
local t=false
for u,v in ipairs(c)do
if v.gift_id==m then
t=true
end
end
if not t then
table.insert(c,{gift_id=m,id=h,pro_level=o,quality=p,gift_name=r,gift_des=s,color=q})
end
end
end
else
if k~=0 then
local w=g.databaseManager.herogiftReader:getRowById(k)
local x=k
local y=j
local z=i.quality
local A=i.color
local B=w.name
local C=w.des
local D=false
for E,F in ipairs(c)do
if F.gift_id==x then
D=true
end
end
if not D then
table.insert(c,{gift_id=x,id=h,pro_level=y,quality=z,gift_name=B,gift_des=C,color=A})
end
end
end
end
end
end
return c
end
function getDBNameConfig(a)return{databaseName="item",tableName="item_yanwu"}end end)
_R("game/dbReader/activityFamousRaffleReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"ctor",950)
function getDBNameConfig(a)
return{databaseName="activity",tableName="activity_Famousraffle_insidereward"}
end
function getInfoById(a,b)
if not b then
b=1
end
local c=a:getRowById(b)
return c
end
function getDataByString(a,b,c)local d=a:getInfoById(c)return d[b]end
function getAllType(a)
local b={}
local c=a:getAllIds()
for d=1,#c do
local e=a:getInfoById(c[d])
if not b[e.type]then
b[e.type]={}
end
table.insert(b[e.type],e)
end
return b
end end)
_R("game/game_TM/dbReader_TM/ArmInfoReader",function(...) module(...,seeall("game.dbReader.ArmInfoReader"),_PS)
function getDBNameConfig(a)
return{databaseName="timeMachine_item_arm",tableName="timeMachine_item_arm"}
end end)
_R("game/game_TM/dbReader_TM/AstrolabePageReader",function(...) module(...,seeall("game.dbReader.AstrolabePageReader"),_PS)
function getDBNameConfig(a)
return{databaseName="timeMachine_destiny",tableName="timeMachine_destiny_page"}
end end)
_R("game/game_TM/dbReader_TM/AstrolabeReader",function(...) module(...,seeall("game.dbReader.AstrolabeReader"),_PS)
function getDBNameConfig(a)
return{databaseName="timeMachine_destiny",tableName="timeMachine_destiny"}
end end)
_R("game/game_TM/dbReader_TM/AwakeFragmentInfoReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)
return{databaseName="timeMachine_item_arm",tableName="timeMachine_item_jewel_fragment"}
end
_B(_M,"getIdsByCompositId",2486) end)
_R("game/game_TM/dbReader_TM/AwakeInfoReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)
return{databaseName="timeMachine_item_arm",tableName="timeMachine_item_jewel"}
end
_B(_M,"getRowById",7632,"getAwakeAdvanceTotalCostItem",7372) end)
_R("game/game_TM/dbReader_TM/BagDBReader",function(...) module(...,seeall("game.dbReader.BagDBReader"),_PS)
function getDBNameConfig(a)
return{databaseName="timeMachine_bag",tableName="timeMachine_bag"}
end end)
_R("game/game_TM/dbReader_TM/ClanCrossServerBuildReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)
return{databaseName="timeMachine_clanCrossServer",tableName="timeMachine_cross_server_clan_build"}
end
_B(_M,"getClanBuildById",1350,"getNameById",2492,"getOpenLevel",2874,"getMaxLevel",2873,"getUpScore",4896,"getAddEffect",2491) end)
_R("game/game_TM/dbReader_TM/ClanCrossServerPrivilegeReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)
return{databaseName="timeMachine_clanCrossServer",tableName="timeMachine_cross_server_clan_privilege"}
end
_B(_M,"getAllPostID",265,"getInfoByPost",1350,"getNameByPost",2493)
function canAddmember(a,b)
local c=a:getRowById(b)
if c then
if tonumber(c["clan_addmember"]or 0)>0 then
return true
else
return false
end
end
end
function canSubmember(a,b)
local c=a:getRowById(b)
if c then
if tonumber(c["clan_submember"]or 0)>0 then
return true
else
return false
end
end
end
function refuseMember(a,b)
local c=a:getRowById(b)
if c then
if tonumber(c["reject"]or 0)>0 then
return true
else
return false
end
end
end
function canAppointViceLeader(a,b)
local c=a:getRowById(b)
if c then
if tonumber(c["appointerpost_2"]or 0)>0 then
return true
else
return false
end
end
end
function canAppointElders(a,b)
local c=a:getRowById(b)
if c then
if tonumber(c["appointerpost_4"]or 0)>0 then
return true
else
return false
end
end
end
function canAppointMember(a,b)
local c=a:getRowById(b)
if c then
if tonumber(c["appointerpost_3"]or 0)>0 then
return true
else
return false
end
end
end
function canEditSlogan(a,b)
local c=a:getRowById(b)
if c then
if tonumber(c["compile_manifesto"]or 0)>0 then
return true
else
return false
end
end
end
function canEditPost(a,b)
local c=a:getRowById(b)
if c then
if tonumber(c["compile_announcement"]or 0)>0 then
return true
else
return false
end
end
end
function canBuildingUp(a,b)
local c=a:getRowById(b)
if c then
if tonumber(c["building_up"]or 0)>0 then
return true
else
return false
end
end
end
function canResetCopy(a,b)
local c=a:getRowById(b)
if c then
if tonumber(c["clan_copy"]or 0)>0 then
return true
else
return false
end
end
end
function canLegionTuji(a,b)
local c=a:getRowById(b)
if c then
if tonumber(c["assault"]or 0)>0 then
return true
else
return false
end
end
end
function canRename(a,b)
local c=a:getRowById(b)
if c then
if tonumber(c["change_name"]or 0)>0 then
return true
else
return false
end
end
end
function canChangeIcon(a,b)
local c=a:getRowById(b)
if c then
if tonumber(c["change_icon"]or 0)>0 then
return true
else
return false
end
end
end
function canChangePassword(a,b)
local c=a:getRowById(b)
if c then
if tonumber(c["password"]or 0)>0 then
return true
else
return false
end
end
end
function canSetQQ(a,b)
local c=a:getRowById(b)
if c then
if tonumber(c["set_qq"]or 0)>0 then
return true
else
return false
end
end
end
function canClanBattle(a,b)
local c=a:getRowById(b)
if c then
if tonumber(c["is_clan_battle"]or 0)>0 then
return true
else
return false
end
end
end
_B(_M,"getConvokeNumber",3120,"canChooseCity",3119) end)
_R("game/game_TM/dbReader_TM/ClanCrossServerReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)_id=1
function getDBNameConfig(a)
return{databaseName="timeMachine_clanCrossServer",tableName="timeMachine_cross_server_clan"}
end
function getBuildLevel(a)
local b=a:getRowById(a._id)
if b then
return b["build_lv"]
end
end
function getJoinLevel(a)
local b=a:getRowById(a._id)
if b then
return b["add_lv"]
end
end
function getBuildCost(a)
local b=a:getRowById(a._id)
if b then
return b["build_cost"]
end
end
function getCD(a)
local b=a:getRowById(a._id)
if b then
return b["caln_cd"]
end
end
function getAllBuildCost(a)
if type then
local b=a:getRowById(a._id)
if b then
return b["donate_reward"]
end
end
end
function getGainAllBuild(a)
local b=a:getRowById(a._id)
if b then
return b["donate_calnreward"]
end
end
function getAllGainContribute(a)
local b=a:getRowById(a._id)
if b then
return b["personal_reward"]
end
end
function getAllGainSchedule(a)
if type then
local b=a:getRowById(a._id)
if b then
return b["donate_schedule"]
end
end
end
function getBuildCostByType(a,b)
if b then
local c=a:getAllBuildCost()
if c then
return c[b]
end
end
end
function getClanBuildByBuildType(a,b)
if b then
local c=a:getGainAllBuild()
if c then
return c[b]
end
end
end
function getContributeByBuildType(a,b)
if b then
local c=a:getAllGainContribute()
if c then
return c[b]
end
end
end
function getProgressByBuildType(a,b)
if b then
local c=a:getAllGainSchedule()
if c then
return c[b]
end
end
end
function getAllSchedule(a)
local b=a:getRowById(a._id)
if b then
return b["schedule"]
end
end
function getRewardBySchedule(a,b,c)
if b and c then
local d=a:getRowById(a._id)
if d then
local e=function(a)
local b=nil
local c=d["schedule_level"]
if c and#c>0 then
for e,f in ipairs(c)do
if a<f then
b=e
break
end
end
if not b then
b=#c+1
end
else
b=1
end
return"schedule"..b
end
local f=e(c)
local g=string.format("%s_reward_%d",f,b)
return d[g]
end
end
end
function getClanCopyTujiCost(a)
local b=a:getRowById(a._id)
if b then
local c="assault_cost"
return b[c]
end
end
function getClanCopyTujiAddTimes(a)
local b=a:getRowById(a._id)
if b then
local c="assault_addnum"
return b[c]
end
end
function getClanCopyAttackTimes(a)
local b=a:getRowById(a._id)
if b then
local c="clan_copy_fight_num"
return b[c]
end
end
function getBuyTimesCost(a)
local b=a:getRowById(a._id)
if b then
local c="buy_num_cost"
return b[c]
end
end
function getRenameCost(a)
local b=a:getRowById(a._id)
if b then
local c="rename_cost"
return b[c]
end
end
function getMaxResetNumber(a)
local b=a:getRowById(a._id)
if b then
local c="reset_num"
return b[c]
end
end
function getMaxClanMember(a)
local b=a:getRowById(a._id)
if b then
local c="num_limit"
return b[c]
end
end
function getMaxRemoveMember(a)
local b=a:getRowById(a._id)
if b then
local c="remove_num_limit"
return b[c]
end
end
function getFightCd(a)
local b=a:getRowById(a._id)
if b then
local c="fight_cd"
return b[c]
end
end
function getImpeachLimit(a)
local b=a:getRowById(a._id)
if b then
local c="impeach"
return b[c]
end
end
function getSweepLevel(a)
local b=a:getRowById(a._id)
if b then
local c="sweep_level"
return b[c]
end
end end)
_R("game/game_TM/dbReader_TM/CopyChapterReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
CopyChapterDto=_RS"copy.CopyChapterDto"
CommonDbReader=_RB"CommonDbReader"
_B(_M,"ctor",7226)
function getCopyChapterInfoById(a,b)
if a._dtoTb[b]then return a._dtoTb[b]end
local c=nil
if a._normalChapterTb[b]then
c=a:getRowById(b)
if c.copy_type~=1 then
Logger.showWarning("普通副本表copy中含有非普通副本的数据，ID是"..b)
end
else
c=a._eliteDbReader:getRowById(b)
if c.copy_type~=2 then
Logger.showWarning("精英副本表copy_elite中含有非普通副本的数据，ID是"..b)
end
end
local d=CopyChapterDto:new()
d:parseDB2Dto(c)
a._dtoTb[b]=d
return d
end
_B(_M,"getAllChaptersByType",3110,"isCacheData",8)
function getDBNameConfig(a)
return{databaseName="timeMachine_copy",tableName="timeMachine_copy"}
end end)
_R("game/game_TM/dbReader_TM/CopyDefeatLinkReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getInfoById",4404,"isCacheData",8)
function getDBNameConfig(a)
return{databaseName="timeMachine_copy_small",tableName="timeMachine_defeat"}
end end)
_R("game/game_TM/dbReader_TM/CopyReader",function(...) module(...,seeall("game.dbReader.CopyReader"),_PS)
CopyDto=require("game.game_TM.struct_TM.copy.CopyDto")
_B(_M,"getCopyInfoById",5330)
function getDBNameConfig(a)
return{databaseName="timeMachine_copy",tableName="timeMachine_strongh"}
end end)
_R("game/game_TM/dbReader_TM/CopyStarConditionReader",function()return function(...)
module(...,seeall("game.dbReader.BaseDBReader"),package.seeall)
function getConditionDesById(self,id)local t=self:getRowById(id)return t.des end
function getConditionInfoById(self,id)local t=self:getRowById(id)return{id=t.id,type=t.type,data1=t.data_1,data2=t.data_2,rewardTips=t.reward_word}
end function isCacheData(self)return true end
function getDBNameConfig(self)return{databaseName="copy_small",tableName="get_star"}end
end end,true)
_R("game/game_TM/dbReader_TM/CurrentConfigReader",function(...) module(...,seeall("game.dbReader.CurrentConfigReader"),_PS)
function getDBNameConfig(a)
return{databaseName="timeMachine_current_config",tableName="timeMachine_current_config"}
end
function getOneKeyPassPer(a,b)local c=a:getConfig()return c.match_up[b]end end)
_R("game/game_TM/dbReader_TM/DailyCopyReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
dailyCopyPointReader=require("game.dbReader.CommonDbReader"):new("timeMachine_copy_small","timeMachine_daily_strongh",true)
DailyCopyDto=_RS"copy.DailyCopyDto"
DailyCopyPointDto=_RS"copy.DailyCopyPointDto"
_B(_M,"getDailyCopyDto",3408,"getDailyCopyPointDto",3410,"getAllCopyIDs",873,"isCacheData",8)
function getDBNameConfig(a)
return{databaseName="timeMachine_copy_small",tableName="timeMachine_daily_copy"}
end end)
_R("game/game_TM/dbReader_TM/DirectInfoReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getDirectInfoById",764)
function getDBNameConfig(a)
return{databaseName="timeMachine_item",tableName="timeMachine_item_direct"}
end end)
_R("game/game_TM/dbReader_TM/DotaConfigReader",function(...) module(...,seeall("game.dbReader.DotaConfigReader"),_PS)
function getDBNameConfig(a)
return{databaseName="timeMachine_dota",tableName="timeMachine_dota_config"}
end end)
_R("game/game_TM/dbReader_TM/DotaEliteReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)
return{databaseName="timeMachine_dota",tableName="timeMachine_dota_elite"}
end
_B(_M,"getDotaEliteDataByMaxNum",5241) end)
_R("game/game_TM/dbReader_TM/DotaMonsterReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)
return{databaseName="timeMachine_dota",tableName="timeMachine_dota_monster"}
end
_B(_M,"getChapterById",5393)
function checkNextChapter(a,b)return a:checkHasId(b)end end)
_R("game/game_TM/dbReader_TM/DotaPurgatoryReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getDBNameConfig(a)
return{databaseName="timeMachine_dota",tableName="timeMachine_dota_purgatory"}
end
_B(_M,"getDotaPurgatoryDataByMaxNum",5241) end)
_R("game/game_TM/dbReader_TM/FragmentInfoReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getFragmentInfoById",764)
function getDBNameConfig(a)
return{databaseName="timeMachine_item_arm",tableName="timeMachine_item_fragment"}
end
_B(_M,"getIdsByCompositId",2486,"getIdsByType",2992) end)
_R("game/game_TM/dbReader_TM/GodFragmentInfoReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
_B(_M,"getFragmentInfoById",764)
function getDBNameConfig(a)
return{databaseName="timeMachine_item_arm",tableName="timeMachine_item_godarm_fragment"}
end
_B(_M,"getIdsByCompositId",2486) end)
_R("game/game_TM/dbReader_TM/GodInfoReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getRowById(a,b)
if(a.recordMap==nil)then
a.recordMap={}
end
local c=a.recordMap[b]
if(c==nil)then
c=super.getRowById(a,b)
local d={}
local e={}
local f={}
local g={}
for h,i in ipairs(c["base_ids"])do
d[i[1]]=i[2]
end
c["attrBaseMap"]=d
c["attrGrowMap"]=e
c["attrProgressBaseMap"]=f
c["attrProgressGrowMap"]=g
a.recordMap[b]=c
end
return c
end
function getDBNameConfig(a)
return{databaseName="timeMachine_item_arm",tableName="timeMachine_item_godarm"}
end end)
_R("game/game_TM/dbReader_TM/GreatSealInfoReader",function(...) module(...,seeall("game.dbReader.BaseDBReader"),_PS)
function getRowById(a,b)
if(a.recordMap==nil)then
a.recordMap={}
end
local c=a.recordMap[b]
if(c==nil)then
c=super.getRowById(a,b)
local d={}
local e={}
local f={}
local g={}
for h,i in ipairs(c["base_ids"])do
d[i[1]]=i[2]
end
for j,k in ipairs(c["grow_ids"])do
e[k[1]]=k[2]
end
for l,m in ipairs(c["progress_add"])do
f[m[1]]=m[2]
end
c["attrBaseMap"]=d
c["attrGrowMap"]=e
c["attrProgressAddMap"]=f
a.recordMap[b]=c
end
return c
end
_B(_M,"addAttrMap",5344)
function getDBNameConfig(a)
return{databaseName="timeMachine_great_seal",tableName="timeMachine_great_seal"}
end end)
_R("game/game_TM/dbReader_TM/HeroEquipLinkReader",function(...) module(...,seeall"game.dbReader.BaseDBReader",_PS)
function getDBNameConfig(a)return{databaseName="timeMachine_hero_equip_link",tableName="timeMachine_hero_equip_link"}end
function getRecordByLevel(a,b)if a._recordByLevelCache==nil then a._recordByLevelCache={}end local c=a._recordByLevelCache[b]if c~=nil then return c~=false and c or nil end local d=a:getAllIds()local e for f,g in ipairs(d)do local h=a:getRowById(g)if b>=h.level_limit then e=h g=g+1 else break end end a._recordByLevelCache[b]=e or false return e end end)
