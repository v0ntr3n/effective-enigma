local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/buyCoin/BuyCoinCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BuyCoinProxy=_RM"buyCoin.BuyCoinProxy"
UIEffectUtil=_RU"UIEffectUtil"
function ctor(a)
super.ctor(a)
a.proxy=BuyCoinProxy:ins()
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_buyCoin_item")
a.lb_word=a.panel:getUIByName("Label_word")
a.img_gold=a.panel:getUIByName("Image_gold")
a.img_copper=a.panel:getUIByName("Image_copper")
a.lb_word2=a.panel:getUIByName("Label_word2")
a.lb_gold=a.panel:getUIByName("Label_goldNum")
a.lb_copper=a.panel:getUIByName("Label_copperNum")
a.img_hit=a.panel:getUIByName("Image_hit")
a:addChild(a.panel)
a:moveCell()
g.util.addLabelStrokeHex(a.lb_gold,"000000")
g.util.addLabelStrokeHex(a.lb_copper,"000000")
g.util.addLabelStrokeHex(a.lb_gold_2,"000000")
g.util.addLabelStrokeHex(a.lb_copper_2,"000000")
end
function moveCell(a)
a.panel_2=g.baseJsonUI:new("UI_buyCoin_item")
a.lb_word_2=a.panel_2:getUIByName("Label_word")
a.img_gold_2=a.panel_2:getUIByName("Image_gold")
a.img_copper_2=a.panel_2:getUIByName("Image_copper")
a.lb_word2_2=a.panel_2:getUIByName("Label_word2")
a.lb_gold_2=a.panel_2:getUIByName("Label_goldNum")
a.lb_copper_2=a.panel_2:getUIByName("Label_copperNum")
a.img_hit_2=a.panel_2:getUIByName("Image_hit")
a:addChild(a.panel_2)
a.panel_2:setOpacity(200)
a.img_hit_2:setVisible(false)
a.panel_2:setVisible(false)
end
function setMoveData(a)a.lb_gold_2:setText(a.last_gold)a.lb_copper_2:setText(a.last_copper)end
function moveTo(a,b,c,d)
b:setVisible(true)
local e,f=b:getPosition()
local g=CCArray:create()
g:addObject(CCMoveTo:create((3+d%2)/60,ccp(e+6,f)))
g:addObject(CCMoveTo:create((3+d%2)/60,ccp(e,f)))
g:addObject(CCCallFunc:create(function()
a.last_gold=c["gold"]
a.last_copper=c["copper"]
b:setVisible(false)
end))
b:runAction(CCSequence:create(g))
end
function setData(a,b,c)
super.setData(a,b,c)
a.lb_gold:setText(b["gold"])
a.lb_copper:setText(b["copper"])
if a.last_gold then
a:setMoveData()
a:moveTo(a.panel_2,b,c)
else
a.last_gold=b["gold"]
a.last_copper=b["copper"]
end
if a.proxy.iconNames[b["hit"]]then
local d=a:getTexturePath(a.proxy.iconNames[b["hit"]])
a.img_hit:loadTexture(d)
a.img_hit:setVisible(true)
else
a.img_hit:setVisible(false)
end
end
function getTexturePath(a,b)
return string.format("%sbuyCoin/%s.png",g.resPathConst.UiSource,b)
end
_B(_M,"dispose",965) end)
_R("game/modules/buyCoin/BuyCoinPanel",function(...) module(...,_SU"BasePanel",_PS)
BuyCoinProxy=_RM"buyCoin.BuyCoinProxy"
BuyCoinCell=_RM"buyCoin.BuyCoinCell"
BuyCoinTips=_RM"buyCoin.BuyCoinTips"
UIEffectUtil=_RU"UIEffectUtil"
maxCellNum=4
function ctor(a,b)
super.ctor(a,b)
a.listData={}
a.cells={}
a.isOne=true
a.cellDatas={}
a.proxy=BuyCoinProxy:ins()
a.proxy:checkDataAvialable(function(...)a:initlayout()end)
a:setOutSideClose(true)
end
function initlayout(a)
g.assetManager:addSpriteFrameByName("UI_buyCoin")
a.limit=a.proxy:getBuyCoinLimit()
a.panel=g.baseJsonUI:new("UI_buyCoin_panel")
a:addWidget(a.panel)
a.lb_copper=a.panel:getUIByName("Label_copper")
a.lb_gold=a.panel:getUIByName("Label_gold")
a.lb_today=a.panel:getUIByName("Label_today")
a.img_bg1=a.panel:getUIByName("Image_bg1")
a.img_bg1:setPosition(ccp(568,320))
a.img_bg2=a.panel:getUIByName("Image_bg2")
a.btn_10=a.panel:getUIByName("Button_10times")
a.btn_1=a.panel:getUIByName("Button_dianJin")
a.btn_1:setTitleOffsetPosition(ccp(0,2))
a.btn_10:setTitleOffsetPosition(ccp(0,2))
a.btn_10:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.btn_1:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.img_bg2:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initList()
a:setLabel()
end
_B(_M,"initList",2)
function setLabel(a)
local b=g.mainData.userdata.buy_copper_accum
a.lb_today:setText(string.format(lang("buyCoin_1"),b,a.limit))
a.goldNum=a.proxy:getBuyCoinPriceByTimes(b)
a.lb_copper:setText(a.proxy:getBuyCoinBasenumberByTimes(b))
a.lb_gold:setText(a.proxy:getBuyCoinPriceByTimes(b))
end
function checkBuyNumFull(a)local b=g.mainData.userdata.buy_copper_accum return a.limit>b end
function cellCreater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("BuyCoinCell")
if d~=nil then
return d
end
d=BuyCoinCell:new()
d:setCellType("BuyCoinCell")
return d
end
function createTabEvent(a)
local b={}
b["Button_10times"]=function()a:tips(10)end
b["Button_dianJin"]=function()a:tips(1)end
return b
end
function tips(a,b)
if not a:checkBuyNumFull()then
if g.mainData.userdata.vip==g.databaseManager.vipReader:getMaxVipLevel()then
g.tipsManager:showAlertSuspend(lang("buyCoin_2"))
else
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("buyCoin_2"),tip2=lang("buyCoin_3")})
end
return
end
a.gold=0
a.golds={}
local c=g.mainData.userdata.buy_copper_accum
if b>1 then
local d=a.limit-c
if b>d then b=d end
for e=c,c+b-1 do
local f=a.proxy:getBuyCoinPriceByTimes(e)
a.gold=a.gold+f
table.insert(a.golds,f)
end
if not a:checkGoldNumFull(a.gold)then
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("buyCoin_4"),tip2=lang("buyCoin_5")})
return
end
local h=function()a:buyCopperByNum(b)end
local i=string.format(lang("buyCoin_6"),a.gold,b)
g.alertManager:showAlerTips("functionKey_dianjian",i,h,nil,lang("buyCoin_9"),false,true)
else
a.gold=a.proxy:getBuyCoinPriceByTimes(c)
table.insert(a.golds,a.gold)
if not a:checkGoldNumFull(a.gold)then
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{tip1=lang("buyCoin_4"),tip2=lang("buyCoin_5")})
return
end
local j=string.format(lang("buyCoin_6"),a.gold,1)
local k=function()a:buyCopperByNum(b)end
g.alertManager:showAlerTips("functionKey_dianjian",j,k,nil,lang("buyCoin_9"),false,true)
end
end
_B(_M,"checkGoldNumFull",1263)
function buyCopperByNum(a,b)
local c=function(b)
a.listData={}
for c,d in ipairs(b)do
g.mainData.userdata:addCopper(d[2])
g.mainData.userdata:delGoldRecharge(a.golds[c])
local e={gold=a.golds[c],copper=d[2],hit=d[1]}
table.insert(a.listData,e)
end
a.limit=a.proxy:getBuyCoinLimit()
if a.isOne then
a.isOne=false
local f=CCCallFunc:create(function()a:showTips()end)
local h=CCMoveTo:create(0.15,ccp(568,246))
local i=CCArray:create()
i:addObject(h)
i:addObject(f)
a.img_bg1:runAction(CCSequence:create(i))
UIEffectUtil:playFadeIn(a.img_bg2,0,9,function()end)
else
a:showTips()
end
a:setLabel()
end
a.proxy:buyCopper(b,c,a.gold)
end
function showTips(a)
a.btn_10:setTouchEnabled(false)
a.btn_1:setTouchEnabled(false)
a.idx=1
local b=nil
b=function()
local c=a.listData[a.idx]
a:newTips(c)
if#a.listData<=a.idx then
a.btn_10:setTouchEnabled(true)
a.btn_1:setTouchEnabled(true)
return
end
a.idx=a.idx+1
g.util:performWithDelay(a.panel,b,23/60)
end
b()
end
function addCellByData(a,b)
table.insert(a.cellDatas,b)
if maxCellNum>#a.cells then
local c=BuyCoinCell:new()
a.img_bg2:addChild(c)
c:setPosition(ccp(6,(35*(maxCellNum-#a.cells))-20))
c:setData(b,#a.cells)
table.insert(a.cells,c)
else
table.remove(a.cellDatas,1)
for d=1,maxCellNum do
a.cells[d]:setData(a.cellDatas[d],d)
end
end
end
function newTips(a,b)
local c=function()
a:addCellByData(b)
AudioEngine.playEffectByID(490)
end
local d=ccp(380,451)
if maxCellNum>#a.cells then
local e=(35*(maxCellNum-#a.cells))-33
d=ccp(380,451+e)
end
local f=BuyCoinTips:new(b,c,d)
a:addChild(f)
end
function createTabSound(a)
local b={}
b["Button_10times"]=43
b["Button_dianJin"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst.buyCoinPanel end
function dispose(a)
g.assetManager:removeSpriteFrameByName("UI_buyCoin")
if a.panel then a.panel:removeFromParentAndCleanup(true)end
a.panel=nil
a.proxy=nil
super.dispose(a)
end end)
_R("game/modules/buyCoin/BuyCoinProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.dbData=g.databaseManager.goldHandReader:getRowById(1)
a.iconNames={}
a.iconNames[2]="buyCoin_twice"
a.iconNames[3]="buyCoin_third"
a.iconNames[5]="buyCoin_fifth"
a.iconNames[10]="buyCoin_tenth"
end
function buyCopper(a,b,c)
local d=function(d,e)a:onBuyCopper(d,e,b,c)end
g.network:sendMsg(g.netConst.CS_USER_BUYCOPPER,d,{b})
end
function onBuyCopper(a,b,c,d,e)
if g.mainData.userdata.buy_copper_accum==nil then g.mainData.userdata.buy_copper_accum=0 end
g.mainData.userdata.buy_copper_accum=g.mainData.userdata.buy_copper_accum+d
g.mainData.userdata.buy_copper_time=g.timeManager:getServerTime()
if e then e(b)end
end
function getBuyCoinPriceByTimes(a,b)return g.util.getCostByTimes(a:buyCoinPrice(),b)end
function getBuyCoinBasenumberByTimes(a,b)
return g.util.getCostByTimes(a:buyCoinBasenumber(),b)
end
function buyCoinPrice(a)return a.dbData["buy_coin_price"]end
function buyCoinBasenumber(a)return a.dbData["buy_coin_basenumber"]end
function getBuyCoinLimit(a)
local b=g.mainData.userdata.vip
return g.databaseManager.vipReader:getBuyCoinLimit(b)
end end)
_R("game/modules/buyCoin/BuyCoinTips",function(...) module(...,_SU"BaseUI",_PS)
UIEffectUtil=_RU"UIEffectUtil"
dianjinshou_xing="common/dianjinshou_xing"
BuyCoinProxy=_RM"buyCoin.BuyCoinProxy"
function ctor(a,b,c,d)
super.ctor(a)
g.assetManager:loadRes(dianjinshou_xing)
a.proxy=BuyCoinProxy:ins()
a.cbfun=c
a.ccp=d
a:initLayout(b)
end
function initLayout(a,b)
a.tipsPanel=g.baseJsonUI:new("UI_buyCoin_fly")
a:addChild(a.tipsPanel)
a.tipsPanel:setPosition(ccp(440,209))
a.lb_copperNum=a.tipsPanel:getUIByName("Label_copperNum")
a.lb_goldNum=a.tipsPanel:getUIByName("Label_goldNum")
a.lb_goldNum:setText(b["gold"])
a.lb_copperNum:setText(b["copper"])
local c=CCMoveTo:create(20/60,a.ccp)
local d=CCArray:create()
d:addObject(c)
local e=function()
UIEffectUtil:playArmatureOnce("dianjinshou_xing",nil,ccp(125,0),0,a.tipsPanel,0,function()a:dispose()end)
end
d:addObject(CCCallFunc:create(e))
a.tipsPanel:runAction(CCRepeatForever:create(CCSequence:create(d)))
a.tipsPanel:runAction(CCSequence:create(a:actonScaleArray()))
end
function actonScaleArray(a,b)
local c=CCCallFunc:create(function()if a.cbfun then a.cbfun()end end)
local d=CCScaleTo:create(10/60,1.5)
local e=CCScaleTo:create(10/60,1)
local f=CCArray:create()
f:addObject(d)
f:addObject(e)
f:addObject(c)
return f
end
_B(_M,"createInstance",239)
function dispose(a)
g.assetManager:removeRes(dianjinshou_xing)
a.proxy=nil
if a.tipsPanel then a.tipsPanel:removeFromParentAndCleanup(true)end
super.dispose(a)
end end)
