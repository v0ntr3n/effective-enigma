module(...,seeall("core.BaseProxy"),package.seeall)
RaffleConst=require("game.consts.RaffleConst")
TemplateItem=require("game.struct.item.TemplateItem")
BagConsts=require("game.modules.bag.BagConst.BagConsts")
_ins=nil
_raffle_info=nil
_raffle_data=nil
_cost_items=nil
_cost_tips=nil
function ins(a)
_ins=_ins or a:new()
return _ins
end
function ctor(a)
super.ctor(a)
a._raffle_info={}
a._cost_items={}
a._cost_tips={}
end
function _moduleRequestMethodName(a)
return g.netConst.CS_RAFFLE_GET_INFO
end
function _moduleRequestArgs(a)
return{}
end
function essentialData(a)
return{g.mainData.bagData}
end
function parseData(a,b)
a._raffle_info={}
a._cost_items={}
a._cost_tips={}
if b then
g.mainData.raffleData:setRaffleInfo(b)
a._raffle_info=g.mainData.raffleData:getRaffleInfo()
end
end
function getRaffleInfo(a)
return a._raffle_info
end
function getRaffleData(a)
return a._raffle_data
end
function setCostItemsByType(a,b,c)
if a._cost_items then
a._cost_items[b]=c
end
end
function getCostItems(a)
return a._cost_items
end
function setRaffleData(a,b)
a._raffle_data=b
end
function getFreeTimes(a,b)
return g.mainData.raffleData:getFreeTimes(b)
end
function getFreeLimitTimesById(a,b)
return g.mainData.raffleData:getFreeLimitTimesById(b)
end
function isRaffleHotOpen(a)
return g.mainData.raffleData:isRaffleHotOpen()
end
function getRaffleFreeTimeCD(a,b)
return g.mainData.raffleData:getRaffleFreeTimeCD(b)
end
function getRaffleFreeRecoveryTime(a,b)
return g.mainData.raffleData:getRaffleFreeRecoveryTime(b)
end
function getIsFree(a,b)
return g.mainData.raffleData:getIsFree(b)
end
function getIsRecovery(a,b)
return g.mainData.raffleData:getIsRecovery(b)
end
function getRunHeros(a,b)
return g.mainData.raffleData:getRunHeros(b)
end
function recoveryTimeIsFinished(a,b)
g.mainData.raffleData:recoveryTimeIsFinished(b)
end
function resetAllCostTips(a)
local b={RaffleConst.RAFFLE_TROOPERS_ID,RaffleConst.RAFFLE_GOD_ID,RaffleConst.RAFFLE_VIP_ID,RaffleConst.RAFFLE_RED_ID}
for c,d in pairs(b)do
a:initCostTipsById(d)
end
end
function initCostTipsById(a,b)
a._cost_tips=a._cost_tips or{}
local c=a:resetCostTipsById(b)
if not a._cost_tips[RaffleConst.RAFFLE_SIGNAL]then
a._cost_tips[RaffleConst.RAFFLE_SIGNAL]={}
end
a._cost_tips[RaffleConst.RAFFLE_SIGNAL][b]=c[RaffleConst.RAFFLE_SIGNAL]
if not a._cost_tips[RaffleConst.RAFFLE_MULTILE]then
a._cost_tips[RaffleConst.RAFFLE_MULTILE]={}
end
a._cost_tips[RaffleConst.RAFFLE_MULTILE][b]=c[RaffleConst.RAFFLE_MULTILE]
end
function clearAllCost(a)
a._cost_tips={}
a._cost_items={}
end
function getCostTipsByIdAndType(a,b,c)
a._cost_tips=a._cost_tips or{}
if b and c then
if not a._cost_tips[c]or not a._cost_tips[c][b]then
a:initCostTipsById(b)
end
return a._cost_tips[c][b]
end
end
function resetCostTipsByIdAndType(a,b,c)
if b and c then
a:initCostTipsById(b)
end
end
function getRewardCopperByIdAndType(a,b,c)
return g.mainData.raffleData:getRewardCopperByIdAndType(b,c)
end
function getRaffleCostCoinSingle(a,b)
local c=g.databaseManager.raffleReader:getRaffleCost(b)
local d=tonumber(c[1][1])
local e=tonumber(c[1][2])
local f=g.priceIconFactory:getPriceIconPath(d,g.priceTypeConst.TYPE_1)
local h={}
h["pic"]=f
h["scale"]=0.4
h["cost"]=e
h["cost_itemtype"]=d
return h
end
function getRaffleSpecialCoinSingle(a,b)
local c=g.databaseManager.raffleReader:getRaffleSpecailItem(b)
local d=c[1][2]
local e=tonumber(c[1][3])
local f=TemplateItem:new(d)
local h=f:getDBTable()
local i={}
i["pic"]=f.small_pic
i["scale"]=0.4
i["cost"]=e
return i
end
function resetCostTipsById(a,b)
local c=g.databaseManager.raffleReader:getRaffleCostItem(b)
local d=g.databaseManager.raffleReader:getRaffleSpecailItem(b)
local e=g.databaseManager.raffleReader:getMultiRaffleCostItem(b)
local f=g.databaseManager.raffleReader:getFirstMultiRaffleSpecialItem(b)
local h=g.databaseManager.raffleReader:getMultiRaffleCostSpecialItem(b)
local i={}
i[RaffleConst.RAFFLE_SIGNAL]=c
i[RaffleConst.RAFFLE_MULTILE]=e
local j={}
j[RaffleConst.RAFFLE_SIGNAL]=d
j[RaffleConst.RAFFLE_MULTILE]=h
local k=function(b)
if not b then
return
end
local c=0
local d=false
local e={}
local f=b[1]
local h=tonumber(f[1])
local i=tonumber(f[2])
if#f==3 then
h=tonumber(f[2])
i=tonumber(f[3])
end
local j=g.mainData.bagData:getNumByTempId(h)
local k=j
if not a._cost_items[h]then
a._cost_items[h]=j
else
local l=a._cost_items[h]
k=math.min(l,j)
end
c=k
if k and k>=i then
d=true
e["less_item"]=false
else
e["less_item"]=true
end
local m=TemplateItem:new(h)
local n=m:getDBTable()
e["pic"]=m.small_pic
e["scale"]=0.4
e["cost"]=i
e["cost_itemtype"]=h
e["name"]=n["name"]
e["have_num"]=c
return e,d
end
local l={}
for m,n in pairs(i)do
local o={}
o["less_item"]=false
o["less_coin"]=false
o["less_token"]=false
local p=false
if n and type(n)=="table"and n[1]then
local q,r=k(n)
for s,t in pairs(q)do
o[s]=t
end
p=r
end
local u=j[m]
if not p and u and u[1]then
if RaffleConst.RAFFLE_MULTILE==m then
local v=g.mainData.raffleData:getFirstTenRaffle(b)
local w=g.mainData.userdata.vip
local x=g.databaseManager.vipReader:getOpenFirstTenGodDiscount(w)
if v and x then
u=f
end
end
local y,z=k(u)
for A,B in pairs(y)do
o[A]=B
end
o["scale"]=0.4
if not z then
o["less_token"]=true
end
o["less_item"]=false
end
l[m]=o
end
return l
end
function updateCostTokenCostTips(a)
local b={RaffleConst.RAFFLE_TROOPERS_ID,RaffleConst.RAFFLE_GOD_ID,
RaffleConst.RAFFLE_VIP_ID,RaffleConst.RAFFLE_RED_ID}
for c,d in pairs(b)do
local e={RaffleConst.RAFFLE_SIGNAL,RaffleConst.RAFFLE_MULTILE}
local f={}
f[RaffleConst.RAFFLE_SIGNAL]=g.databaseManager.raffleReader:getRaffleSpecailItem(d)
f[RaffleConst.RAFFLE_MULTILE]=g.databaseManager.raffleReader:getMultiRaffleCostSpecialItem(d)
for h,i in pairs(e)do
local j=a:getCostTipsByIdAndType(d,i)
local k=f[i]
if j and k and#k>0 then
local l=j["cost_itemtype"]
local m=k[1][1]
if#k[1]==3 then
m=k[1][2]
end
if l==m then
local n=g.mainData.bagData:getNumByTempId(m)
j["have_num"]=a._cost_items[m]or n
if j["have_num"]>=j["cost"]then
j["less_token"]=false
else
j["less_token"]=true
end
end
end
end
end
end
function getLeftHighTimes(a,b)
local c=0
if RaffleConst.RAFFLE_TROOPERS_ID==b then
c=a._raffle_info["primary_raffle_num"]
elseif RaffleConst.RAFFLE_GOD_ID==b then
c=a._raffle_info["senior_raffle_num"]
end
local d=g.databaseManager.raffleReader:getCountdrop(b)
c=c+1
local e=nil
local f=nil
local h=0
local i=nil
for j,k in pairs(d)do
local l=c%k
local m=nil
if 0==l then
m=0
else
m=k-l
end
if not e then
e=m
i=j
else
if e>m then
i=j
end
e=math.min(e,m)
end
if k>h then
f=j
h=k
end
end
local n=""
local o=nil
if f==i then
n=lang("orange")
o=ccc3(g.qualityColourConst.getColourByQualityId(5))
else
n=lang("purple")
o=ccc3(g.qualityColourConst.getColourByQualityId(4))
end
return e,n,o
end
function updateRaffleCost(a,b,c)
if b and c then
local d=a:getCostTipsByIdAndType(b,c)
if d then
local e=d["cost_type"]
local f=d["cost"]
local h=d["cost_itemtype"]
if e and f and f>0 then
local i={}
i[1]=e
i[2]=f
g.spendManager:spendByFixSingleData(i)
elseif h and f and f>0 then
local j=a:getCostItems()
if j then
local k=j[h]
if k and k>0 then
local l=k-f
a:setCostItemsByType(h,l)
end
end
end
end
end
end
function checkRaffleServer(a,b,c,d,e)
if b and c then
local f=a:getCostTipsByIdAndType(b,c)
local h=false
if RaffleConst.RAFFLE_SIGNAL==c then
h=a:getIsFree(b)
end
if h then
return h
end
if f then
local i=true
if f["less_token"]then
i=false
a:openSureBuyTokenPanel(f,d,e)
return
end
if f["less_item"]then
i=false
local j=f["name"]or""
j=j..lang("raffle_less")
g.alertSuspend:showAlert(j)
end
if f["less_coin"]then
local k=f["cost"]
i=false
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("less_gold_tips"),tip2=" "})
end
return i
end
end
end
function openSureBuyTokenPanel(a,b,c,d)
local e=b["cost_itemtype"]
local f=a._cost_items[e]
local h=b.cost
local i=g.databaseManager.currentConfigReader:getBuyTokenCost()
local j=h-f
local k=j*i
local l=function()
if g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,k,true)then
g.network:sendMsg(g.netConst.CS_RAFFLE_BUY_TOKEN,function(b,f)
a._cost_items[e]=(a._cost_items[e]or 0)+j
g.spendManager:spendByFixSingleData({g.priceTypeConst.GOLD,k})
if c then
c(d)
end
end,{j})
end
end
local m=function(a)
g.mainData.raffleData:setShowBuyFlag(a)
end
local n=g.mainData.raffleData:getShowBuyFlag()
if n then
l()
else
local o={
cancelCb=nil,
sureCb=l,
tip1=string.format(lang("translate_1141"),k,j),
tip2="",
spendNum=0,title=lang("prompt"),
cancelBtnText=lang("cancel"),
sureBtnText=lang("ok"),
alertType=1,
selecteCb=m}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,o)
end
end
function openBuyTokenPanel(a,b,c)
local d=g.databaseManager.currentConfigReader:getBuyTokenCost()
if g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d,true)then
local e=function(b)
local e=b["id"]
local f=b["num"]
local g=d*f
a:sendBuyToken(e,f,g,c)
end
local f=g.mainData.bagData:getNumByTempId(b)
local h={}
h[1]=g.priceTypeConst.ITEM
h[2]=b
h[3]=f
g.moduleManager.open(g.panelNameConst.batchBuyPanel,{id=b,rewardData=h,canBuyNum=-1,
priceType=g.priceTypeConst.GOLD,priceNum=d,sureCb=e,notLimit=true})
end
end
function sendBuyToken(a,b,c,d,e)
if not b or not c then
return
end
g.network:sendMsg(g.netConst.CS_RAFFLE_BUY_TOKEN,function(f,h)
a._cost_items[b]=(a._cost_items[b]or 0)+c
a:updateCostTokenCostTips()
g.spendManager:spendByFixSingleData({g.priceTypeConst.GOLD,d})
local i={}
i[1]=g.priceTypeConst.ITEM
i[2]=b
i[3]=c
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{i})
if e then
e()
end
end,
{c})
end
function checkRaffleRefreshServer(a)
end
function sendOneRaffleServer(a,b)
if not b then
return
end
local c=function()
g.network:sendMsg(g.netConst.CS_RAFFLE_SIGNAL,function(b,c)
a:onResponseOneRaffle(b,c,c[1])
end,
{b})
end
if not a:checkRaffleServer(b,RaffleConst.RAFFLE_SIGNAL,c)then
return
end
c()
end
function onResponseOneRaffle(a,b,c,d)
g.guideManager:register(a)
local e=a:getIsFree(d)
if e then
g.mainData.raffleData:freshInfoAfterRaffle(d)
g.mainData.raffleData:onServerResponse(d)
sendNotification(g.noteConst.NOTE_RAFFLE_FREE_SUCESS,d)
else
a:updateRaffleCost(d,RaffleConst.RAFFLE_SIGNAL)
g.mainData.raffleData:addRaffleNumber(d,1)
end
a:setRaffleData(b.reward)
a:resetAllCostTips()
local f,h=a:getRewardCopperByIdAndType(d,RaffleConst.RAFFLE_SIGNAL)
g.mainData.userdata:addCopper(h)
g.mainData.raffleData:setCurLuckNumOfGod(b.senior_luck_num,d)
g.mainData.raffleData:setCurBoomNumOfGod(b.luck_boom,d)
local i={}
i["id"]=d
i["type"]=RaffleConst.RAFFLE_SIGNAL
g.mainData.raffleData:updateRedState()
sendNotification(g.noteConst.NOTE_RAFFLE_SUCESS,i)
end
function quickBuy(a,b)
g.network:sendMsg(
g.netConst.CS_RAFFLE_FREE_AUTO,
function(c,d)
a:onQuickBuy(c,b)
end,
{b}
)
end
function onQuickBuy(a,b,c)
local d=#b.reward
g.mainData.raffleData:freshInfoAfterRaffle(c,d)
g.mainData.raffleData:onServerResponse(c)
local e={}
for f,h in ipairs(b.reward)do
local i=next(h)
table.insert(e,{g.priceTypeConst.HERO,tonumber(i),1})
end
local j,k=a:getRewardCopperByIdAndType(c,RaffleConst.RAFFLE_SIGNAL)
k=d*k
g.mainData.userdata:addCopper(k)
table.insert(e,{j,0,k})
g.mainData.raffleData:updateRedState()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)
sendNotification(g.noteConst.NOTE_RAFFLE_FREE_SUCESS,c)
local l={}
l["id"]=c
l["type"]=RaffleConst.RAFFLE_SIGNAL
sendNotification(g.noteConst.NOTE_RAFFLE_REFRESH_PANEL,l)
sendNotification(g.noteConst.NOTE_REFRESH_RAFFLE_MAIN_PANEL)
end
function sendMultiRaffleServer(a,b,c)
if not b then
return
end
local d=function(c)
g.network:sendMsg(g.netConst.CS_RAFFLE_MULTI,function(b,d)
a:onResponseMultiRaffle(b,d,d[1],c)
end,{b})
end
if not a:checkRaffleServer(b,RaffleConst.RAFFLE_MULTILE,d,c)then
return
end
d()
end
function onResponseMultiRaffle(a,b,c,d,e)
a:updateRaffleCost(d,RaffleConst.RAFFLE_MULTILE)
local f=g.databaseManager.raffleReader:getMultiRaffleNumber(d)
g.mainData.raffleData:addRaffleNumber(d,f)
local h,i=g.databaseManager.currentConfigReader:getBuyTokenCost()
if e==i then
g.mainData.raffleData:setFirstTenRaffle(d,false)
end
a:setRaffleData(b.reward)
g.mainData.raffleData:setCurLuckNumOfGod(b.senior_luck_num,d)
g.mainData.raffleData:setCurBoomNumOfGod(b.luck_boom_num,d)
a:resetAllCostTips()
local j,k=a:getRewardCopperByIdAndType(d,RaffleConst.RAFFLE_MULTILE)
g.mainData.userdata:addCopper(k)
local l={}
l["id"]=d
l["type"]=RaffleConst.RAFFLE_MULTILE
g.mainData.raffleData:updateRedState()
sendNotification(g.noteConst.NOTE_RAFFLE_SUCESS,l)
end
function sendLimitRaffleServer(a,b)
local c=function()
g.network:sendMsg(g.netConst.CS_RAFFLE_LIMIT,function(b,c)
a:onResponseLimitRaffle(b,c)
end,{b})
end
if not a:checkRaffleServer(RaffleConst.RAFFLE_VIP_ID,RaffleConst.RAFFLE_SIGNAL,c)then
return
end
c()
end
function onResponseLimitRaffle(a,b,c)
local d={}
d.reward={}
d.reward[1]=b.reward
d.luck_num=b.luck_num
local e=a:getIsFree(RaffleConst.RAFFLE_VIP_ID)
if e then
g.mainData.raffleData:freshInfoAfterRaffle(RaffleConst.RAFFLE_VIP_ID)
g.mainData.raffleData:onServerResponse(RaffleConst.RAFFLE_VIP_ID)
sendNotification(g.noteConst.NOTE_RAFFLE_FREE_SUCESS,id)
else
g.mainData.raffleData:addCurBuyTimesLimit()
a:updateRaffleCost(RaffleConst.RAFFLE_VIP_ID,RaffleConst.RAFFLE_SIGNAL)
end
local f,h=a:getRewardCopperByIdAndType(RaffleConst.RAFFLE_VIP_ID,RaffleConst.RAFFLE_SIGNAL)
g.mainData.userdata:addCopper(h)
a:resetAllCostTips()
a:setCurLuckNum(tonumber(b.hot_luck_num))
g.mainData.raffleData:setCurLuckBoom(tonumber(b.luck_boom))
sendNotification(g.noteConst.NOTE_LIMIT_RAFFLE_SUCESS,d)
end
function sendLimitRefreshRaffleServer(a,b)
local c=function(b)
g.network:sendMsg(g.netConst.CS_RAFFLE_LIMIT_REFRESH,function(c,d)
a:onResponseLimitRaffleServer(c,d,b)
end)
end
if not a:checkRaffleServer(RaffleConst.RAFFLE_VIP_ID,RaffleConst.RAFFLE_SIGNAL,b)then
return
end
c()
end
function onResponseLimitRaffleServer(a,b,c,d)
g.mainData.raffleData:freshInfoAfterRefreshLimit(b)
a:updateRaffleCost(RaffleConst.RAFFLE_VIP_ID,RaffleConst.RAFFLE_SIGNAL)
sendNotification(g.noteConst.NOTE_LIMIT_REFRESF_HOT,nil)
end
function onResponseLimitTenRaffle(a,b,c)
local d={}
d=b
a:updateRaffleCost(RaffleConst.RAFFLE_VIP_ID,RaffleConst.RAFFLE_MULTILE)
a:resetAllCostTips()
a:setCurLuckNum(tonumber(b.luck_num))
sendNotification(g.noteConst.NOTE_LIMIT_RAFFLE_SUCESS,d)
end
function sendReceiveLuckHero(a,b,c)
g.network:sendMsg(g.netConst.CS_RAFFLE_RECEIVE_LUCK_HERO,function(d,e)
a:onResponseReceiveLuckHero(d,e,b,c)
end,{b,c})
end
function onResponseReceiveLuckHero(a,b,c)
g.mainData.raffleData:setCurLuckNumOfGod(b,RaffleConst.RAFFLE_GOD_ID)
g.mainData.raffleData:setLuckHeroState(c[1])
g.mainData.raffleData:updateRedState()
sendNotification(g.noteConst.NOTE_RAFFLE_LUCK_SUCESS,c)
end
function sendReceiveLuckHeroLimit(a,b,c,d)
g.network:sendMsg(g.netConst.CS_RAFFLE_RECEIVE_LUCK_HERO_HOT,function(d,e)
a:onResponseReceiveLuckHeroLimit(d,e,b,c)
end,{b,d})
end
function onResponseReceiveLuckHeroLimit(a,b,c,d,e)
g.mainData.raffleData:setCurLuckNum(b)
g.mainData.raffleData:setLuckHeroStateLimit(c[1])
g.mainData.raffleData:updateRedState()
sendNotification(g.noteConst.NOTE_RAFFLE_LUCK_SUCESS,c)
if e~=nil then
e()
end
end
function sendReceiveLuckHeroRed(a,b,c,d)
g.network:sendMsg(g.netConst.CS_RAFFLE_RECEIVE_LUCK_HERO_RED,function(d,e)
a:onResponseReceiveLuckHeroRed(d,e,b,c)
end,{b,d})
end
function onResponseReceiveLuckHeroRed(a,b,c,d,e)
g.mainData.raffleData:setCurLuckNumRed(b)
g.mainData.raffleData:setLuckHeroStateRed(c[1])
sendNotification(g.noteConst.NOTE_RAFFLE_LUCK_SUCESS,c)
if e~=nil then
e()
end
end
function sendRedRaffleServer(a,b)
local c=function()
g.network:sendMsg(g.netConst.CS_RAFFLE_RED,function(b,c)
a:onResponseRedRaffle(b,c)
end,{b})
end
if not a:checkRaffleServer(RaffleConst.RAFFLE_RED_ID,RaffleConst.RAFFLE_SIGNAL,c)then
return
end
c()
end
function onResponseRedRaffle(a,b,c)
local d={}
d.reward={}
d.reward[1]=b.reward
d.luck_num=b.luck_num
local e=a:getIsFree(RaffleConst.RAFFLE_RED_ID)
if e then
g.mainData.raffleData:freshInfoAfterRaffle(RaffleConst.RAFFLE_RED_ID)
g.mainData.raffleData:onServerResponse(RaffleConst.RAFFLE_RED_ID)
else
g.mainData.raffleData:addCurBuyTimesRed()
a:updateRaffleCost(RaffleConst.RAFFLE_RED_ID,RaffleConst.RAFFLE_SIGNAL)
end
local f,h=a:getRewardCopperByIdAndType(RaffleConst.RAFFLE_RED_ID,RaffleConst.RAFFLE_SIGNAL)
g.mainData.userdata:addCopper(h)
a:resetAllCostTips()
a:setCurLuckNumRed(tonumber(b.red_luck_num))
g.mainData.raffleData:setCurLuckBoomRed(tonumber(b.luck_boom))
sendNotification(g.noteConst.NOTE_RED_RAFFLE_SUCESS,d)
end
function checkGoldNumFull(a,b)
return g.mainData.userdata.gold>=b
end
function formatLimitCbData(a,b)
local c=b
local d={}
for e,f in pairs(c)do
for h=1,#(f)do
if type(f[h].item)=="table"then
for i,j in pairs(f[h].item)do
table.insert(d,{g.priceTypeConst.ITEM,tonumber(i),tonumber(j)})
end
end
if type(f[h].hero)=="table"then
for k,l in pairs(f[h].hero)do
table.insert(d,{g.priceTypeConst.HERO,tonumber(k),1,tonumber(l)})
end
end
end
end
return d
end
function resetHotData(a)
g.network:sendMsg(g.netConst.CS_RAFFLE_GET_INFO,function(b,c)
a:onResponseRefreshHotDataRaffle(b,c)
end)
end
function onResponseRefreshHotDataRaffle(a,b,c)
g.mainData.raffleData:setRaffleInfo(b)
a._raffle_info=g.mainData.raffleData:getRaffleInfo()
sendNotification(g.noteConst.NOTE_LIMIT_REFRESF_HOT,nil)
end
function getRedStateById(a,b)
return g.mainData.raffleData:getRedStateById(b)
end
function getRedStateByIdOfHot(a,b)
return g.mainData.raffleData:getRedStateByIdOfHot(b)
end
function getGuideName(a)
return"RaffleProxy"
end
function guideProcess(a,b)
a._guideDto=b
g.guideManager:nextStep(b)
end
function guideClear(a)
if a._guideDto then
a._guideDto=nil
g.guideManager:unregister(a)
end
end
function getMaxLuckNum(a,b)
return g.databaseManager.raffleReader:getMaxLuckNum(b)
end
function getLuckInfo(a,b)
return g.mainData.raffleData:getLuckInfo(b)
end
function getLuckInfoOfLimit(a,b,c)
return g.mainData.raffleData:getLuckInfoOfLimit(b,c)
end
function getLuckInfoOfRed(a,b,c)
return g.mainData.raffleData:getLuckInfoOfRed(b,c)
end
function getCurLuckNumOfGod(a,b)
return g.mainData.raffleData:getCurLuckNumOfGod(b)
end
function getMaxLuckNumOfGod(a,b)
return g.mainData.raffleData:getMaxLuckNumOfGod(b)
end
function getCurLuckNum(a)
return a._limit_raffle_data.luck_num
end
function setCurLuckNum(a,b)
g.mainData.raffleData:setCurLuckNum(b)
end
function getCurLuckNumRed(a)
return a._limit_raffle_data.red_luck_num
end
function setCurLuckNumRed(a,b)
g.mainData.raffleData:setCurLuckNumRed(b)
end
function isBagFull(a)
if
g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_ARM)==true or
g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_SOUL)==true
then
return true
end
if g.mainData.herosData:isNumMax()then
return true
end
return false
end
function isHotShow(a)
local b=g.databaseManager.currentConfigReader:getRaffleLimitShow()
if g.mainData.userdata.level>=b then
return true
else
return false
end
end
