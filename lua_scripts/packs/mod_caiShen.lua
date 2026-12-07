local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm
_R("game/modules/caiShen/CaiShenCell",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a)
super.ctor(a)
a.nameLabel=Label:create()
a.nameLabel:setAnchorPoint(ccp(0,0.5))
a.nameLabel:setFontSize(22)
a.huodeLabel=Label:create()
a.huodeLabel:setAnchorPoint(ccp(0,0.5))
a.huodeLabel:setFontSize(22)
a.huodeLabel:setColor(ccc3(0xff,0xf8,0xd0))
a.huodeLabel:setText(lang("gain"))
a.yuanbaoSprite=CCSprite:create("publicSource/icon/public_icon_gold.png")
a.yuanbaoSprite:setAnchorPoint(ccp(0,0.5))
a.numLabel=Label:create()
a.numLabel:setAnchorPoint(ccp(0,0.5))
a.numLabel:setFontSize(22)
a.numLabel:setColor(ccc3(0xff,0xf8,0xd0))
g.util.addLabelStroke(a.numLabel,ccc3(0x82,0x24,0x0f))
g.util.addLabelStroke(a.huodeLabel,ccc3(0x82,0x24,0x0f))
g.util.addLabelStroke(a.nameLabel,ccc3(0x82,0x24,0x0f))
a:addChild(a.numLabel)
a:addChild(a.nameLabel)
a:addChild(a.huodeLabel)
a:addNode(a.yuanbaoSprite)
end
function setData(a,b,c)
super.setData(a,b,c)
local d=ccc3(g.qualityColourConst.getColourByQualityId(b.quality))
a.nameLabel:setText(b.uname)
a.nameLabel:setPositionX(5)
a.nameLabel:setColor(d)
local e=a.nameLabel:getSize()
local f=a.huodeLabel:getSize()
local h=a.yuanbaoSprite:getContentSize()
a.huodeLabel:setPositionX(5+e.width)
a.yuanbaoSprite:setPositionX(10+e.width+f.width)
a.numLabel:setPositionX(15+e.width+f.width+h.width)
a.numLabel:setText(b.num)
end end)
_R("game/modules/caiShen/CaiShenPanel",function()return function(...) module(...,_SU"BasePanel",_PS)numberLabel=require"ui.BaseNumberImage"CaiShenProxy=_RM"caiShen.CaiShenProxy"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"CaiShenCell=_RM"caiShen.CaiShenCell"
function ctor(a,b)super.ctor(a,b)a:initLayout()a.rewardArray={}a.winNums={9,9,9,9,9}a.isScrolling=false a:setBlackBg(false)a.proxy=CaiShenProxy:ins()a.proxy:enter()local c=function()if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_CAISHEN)then g.backKeyManager:continue()g.alertSuspend:showAlert(lang"dzj_str_5")return end a:dataReady()end g.backKeyManager:pause()a.Button_caishen:setTouchEnabled(false)g.festivalManager:updateRemoteCsv(c)end
function dataReady(a)a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_CAISHEN)local b=a.db:getAllIds()a.maxNum=#b a.free_num=0 for c=1,a.maxNum do local d=a.db:getRowById(c)if c==1 then a.data=d end if d.recharge_num==0 then a.free_num=a.free_num+1 else break end end a.panel:getUIByName"Label_des5":setText(a.data.des)a.proxy:getAlreadyNum(function(b)a:updateCaishenLevel(nil,b)end)a.proxy:regPushCallback(function(b)a:updateReward(b)end)local e=a.db.endTime-g.timeManager:getServerTime()local f=CCRepeatForever:create(CCSequence:createWithTwoActions(CCCallFunc:create(function()a.Label_time:setText(lang"dzj_str_6"..g.timeUtil:getDayTimeStringBySecond(e))if e<=0 then a.Label_time:stopAllActions()a:close()end e=e-1 end),CCDelayTime:create(1)))a.Label_time:runAction(f)end
function updateCaishenLevel(a,b,c)if c then b=c.getCount a.extraCount=c.extraCount or 0 a.maxExtraCount=a.extraCount a.extraInfo=c.extraInfo or{}for d=1,#c.lastMsg do local e=c.lastMsg[d]a.rewardArray[d]={uname=e.va_user.uname,quality=e.va_user.quality,num=e.num}end a._listViewAdapter:resetData(a.rewardArray)a.proxy.level=b a.currentNum=b end local f a.curId=nil for h,i in pairs(a.extraInfo)do if i then a.curId=tonumber(h)f=true end end local j=0 local k=a.db:getAllIds()for l,m in ipairs(k)do local n=a.db:getRowById(m)if a.extraInfo[tostring(m)]==nil and n.recharge_num>0 then j=j+1 end end a.Button_caishen:setTouchEnabled(true)g.backKeyManager:continue()a.proxy.level=b a.currentNum=b if a.maxNum~=b then b=b+1 end if a.free_num<b and a.curId then b=a.curId else a.curId=b end local o=a.db:getRowById(b)a.cost_goldNum=o.cost_goldNum a.needRecharge=o.recharge_num if a.free_num<b and not f then a.Label_costGold:setText(0)a.Label_highestGold:setText(0)else a.Label_costGold:setText(a.cost_goldNum)a.Label_highestGold:setText(o.get_goldNum[#o.get_goldNum][2])end if j==0 then a.Label_des3:setText""end a.Label_haveGold:setText(g.mainData.userdata.gold)local p=a.free_num-a.currentNum>0 and a.free_num or a.maxExtraCount local q=a.free_num-a.currentNum>0 and a.free_num-a.currentNum or a.extraCount if q>0 or a.maxNum==a.currentNum then a.Label_num:setText(q.."/"..p)else a.Label_recharge_num:setText(a.needRecharge*10)a.Panel_recharge:setVisible(true)a.Panel_num:setVisible(false)end end
function updateReward(a,b)table.insert(a.rewardArray,1,b)if a.isScrolling then return end a._listViewAdapter:resetData(a.rewardArray)end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_giveGold_main"a:addWidget(a.panel)a.Label_time=a.panel:getUIByName"Label_time"a.Panel_crop=a.panel:getUIByName"Panel_crop"a.scrollCells={}for b=1,5 do local c=a:createCell(b)a.scrollCells[b]=c c:setPosition(ccp(104*(b-1)+28,0))a.Panel_crop:addChild(c)end a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.Button_caishen=a.panel:getUIByName"Button_caishen"a.Label_costGold=a.panel:getUIByName"Label_costGold"a.Label_haveGold=a.panel:getUIByName"Label_haveGold"a.Label_num=a.panel:getUIByName"Label_num"a.Label_highestGold=a.panel:getUIByName"Label_highestGold"a.Label_des=a.panel:getUIByName"Label_des"a.Panel_num=a.panel:getUIByName"Panel_num"a.Panel_recharge=a.panel:getUIByName"Panel_recharge"a.Panel_recharge:setVisible(false)a.Label_recharge_num=a.panel:getUIByName"Label_recharge_num"a.Label_des3=a.panel:getUIByName"Label_des3"a.Label_des3:setText(lang"translate_844")a.Image_desBg=a.panel:getUIByName"Image_desBg"a.Image_desBg:setVisible(false)a.ListView_info=a.panel:getUIByName"ListView_info"a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.ListView_info,CaiShenCell,30)a.Label_time=a.panel:getUIByName"Label_time"end
function createCell(a,b)local c=Widget:create()c.labelArray={}local d=8 for e=1,4 do local f=numberLabel:new"caishen"f:setText(d)f:setPosition(ccp(0,(e-1)*100-30))c:addChild(f)f.num=d c.labelArray[e]=f d=(d+1)%10 end c.index=b c.reload=function()for a=1,4 do local b=c.labelArray[a]local d=(b.num+1)%10 b.num=d b:setText(d)end end c.state=0 if c.setBlendFunc then local g=ccBlendFunc()g.src=GL_ONE g.dst=GL_ONE_MINUS_SRC_COLOR pcall(c.setBlendFunc,c,g)end return c end
function receiveGoldCallBack(a,b)a.isStop=true a.getGoldNum=b a.winNums[1]=math.modf(b/10000)b=b-a.winNums[1]*10000 a.winNums[2]=math.modf(b/1000)b=b-a.winNums[2]*1000 a.winNums[3]=math.modf(b/100)b=b-a.winNums[3]*100 a.winNums[4]=math.modf(b/10)a.winNums[5]=b%10 for c=1,#a.scrollCells do local d=a.scrollCells[c]d:stopAllActions()d:setPositionY(0)d.state=0 d.isStop=true for e=1,4 do local f=(a.winNums[c]+e-2)%10 d.labelArray[e].num=f d.labelArray[e]:setText(f)end end if a.scrollSoundHandle then AudioEngine.stopEffect(a.scrollSoundHandle)end a.isScrolling=false a._listViewAdapter:resetData(a.rewardArray)g.rewardManager:addRewardByFixSingleData({g.priceTypeConst.GOLD,0,a.getGoldNum},false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{{g.priceTypeConst.GOLD,0,a.getGoldNum}})a:updateCaishenLevel(a.currentNum+1)end
function createTabEvent(a)local b={}b.Button_return=function(...)a:close()end b.Button_caishen=function(...)a:buttonCaishenCallBack()end return b end
function createTabSound(a)local b={}b.Button_return=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_caishen=g.soundConst.SOUND_UI_NORMAL_BACK return b end
function getName(a)return g.panelNameConst.caishenPanel end
function dispose(a)if g and g.backKeyManager then g.backKeyManager:continue()end super.dispose(a)AudioEngine.stopEffect(a.scrollSoundHandle)a._listViewAdapter:dispose()a.proxy:leave()a.proxy:removePushCallback()a.proxy:isShowRedNode()end
if not _patchedDeepAudit3V1_scripts_game_modules_caiShen_CaiShenPanel_lua then _patchedDeepAudit3V1_scripts_game_modules_caiShen_CaiShenPanel_lua=true local i=ctor function ctor(a,b)a._backKeyPaused=true i(a,b)if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_CAISHEN)then if a._backKeyPaused then a._backKeyPaused=false pcall(function()g.backKeyManager:continue()end)end if a.Button_caishen and not tolua.isnull(a.Button_caishen)then a.Button_caishen:setTouchEnabled(true)end end end local j=updateCaishenLevel function updateCaishenLevel(a,b,c)if b==nil and type(c)~="table"then if a._backKeyPaused then a._backKeyPaused=false pcall(function()g.backKeyManager:continue()end)end if a.Button_caishen and not tolua.isnull(a.Button_caishen)then a.Button_caishen:setTouchEnabled(true)end return end a._backKeyPaused=false return j(a,b,c)end function startScroll(a)a.isStop=false a.isScrolling=true if a.Button_caishen and not tolua.isnull(a.Button_caishen)then a.Button_caishen:setTouchEnabled(false)end if not a._backKeyPaused then a._backKeyPaused=true g.backKeyManager:pause()end end function buttonCaishenCallBack(a)local b=function()if a.isScrolling then return end if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,a.cost_goldNum,true)then return end if a.currentNum==a.maxNum then g.alertSuspend:showAlert(lang"dzj_str_8")return end local b=lang"translate_845"local c=a.db:getAllIds()local d=#c local e=""local f=0 for h,i in ipairs(c)do local j=a.db:getRowById(i)if a.extraInfo[tostring(i)]==nil and j.recharge_num>0 then f=f+1 if h==d then e=e..(j.recharge_num*10)else e=e..(j.recharge_num*10).."、"end end end local k if f==0 then k=lang"translate_846"a.Label_des3:setText""else k=string.format(b,e)end if a.free_num-a.currentNum<=0 and a.extraCount<=0 then g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,{cancelCb=nil,sureCb=function()g.moduleManager.open(g.panelNameConst.vipPanel)a:close()end,tip1=nil,tip2=k,cancelBtnText=lang"to_think",sureBtnText=lang"to_charge",isOutSideClose=true,outSideNotBlack=false})return end local l=(a.free_num-a.currentNum<=0)and(a.extraCount>0)local m=a.cost_goldNum local n=a.curId a.scrollSoundHandle=AudioEngine.playEffectByID(456)a:startScroll()a.proxy:receiveGold(function(b)if type(b)~="number"then if a.scrollSoundHandle then AudioEngine.stopEffect(a.scrollSoundHandle)end a.isScrolling=false if a.Button_caishen and not tolua.isnull(a.Button_caishen)then a.Button_caishen:setTouchEnabled(true)end if a._backKeyPaused then a._backKeyPaused=false pcall(function()g.backKeyManager:continue()end)end return end if l then a.extraCount=math.max(0,a.extraCount-1)a.proxy.extraCount=a.extraCount end g.spendManager:spendByFixSingleData{g.priceTypeConst.GOLD,m}a.Label_haveGold:setText(g.mainData.userdata.gold)a.extraInfo[tostring(n)]=false a:receiveGoldCallBack(b)end,n)end g.festivalManager:updateRemoteCsv(function()if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_CAISHEN)then return end b()end)end local b=dispose function dispose(a)if a._backKeyPaused then a._backKeyPaused=false pcall(function()g.backKeyManager:continue()end)end return b(a)end end end end,true)
_R("game/modules/caiShen/CaiShenProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function enter(a)
g.network:sendMsg("activitygivegold.enter",
function(a,b)
Logger.showInfo("进入财神")
end)
end
function leave(a)
g.network:sendMsg("activitygivegold.leave",
function(a,b)
Logger.showInfo("退出财神")
end)
end
function getAlreadyNum(a,b)
g.network:sendMsg("activitygivegold.getInfo",
function(a,c)
b(a,c)
end,nil)
end
function receiveGold(a,b,c)
g.network:sendMsg("activitygivegold.receiveGold",
function(a,c)
b(a,c)
end,{c})
end
function regPushCallback(a,b)
g.network:regPushCallback("re.activity_give_gold",function(a)b(a)end)
end
function removePushCallback(a)g.network:removePushCallback("re.activity_give_gold")end
function checkRedNode(a)
local b=false
if(a.extraCount>0 or a.free_num-a.level>0)then
b=true
end
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_CAISHEN,isShow=b,isAct=true})
end
function isShowRedNode(a)
if(not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_CAISHEN))then
return
end
a.db=a.db or g.festivalManager:getDb(g.festivalConst.ACTIVITY_CAISHEN)
a.maxNum=a.maxNum or#a.db:getAllIds()
if(a.level)then
a:checkRedNode()
else
a.free_num=0
for b=1,a.maxNum do
local c=a.db:getRowById(b)
if(c.recharge_num==0)then
a.free_num=a.free_num+1
else
break
end
end
a:addOVerTimer()
regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.updataData,a)
g.mainData.userdata:bindSetter("gold_recharge_accum_all",a.updataData,a)
a:updataData()
end
end
function updataData(a)
if(not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_CAISHEN))then
return
end
a:getAlreadyNum(function(b)
a.level=b["getCount"]
a.extraCount=b["extraCount"]or 0
a:checkRedNode()
end)
end
function addOVerTimer(a)
if(not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_CAISHEN))then
return
end
a.db=a.db or g.festivalManager:getDb(g.festivalConst.ACTIVITY_CAISHEN)
if(not a.timeOverId)then
local b=a.db.endTime-g.timeManager:getServerTime()
if b>0 then
a.timeOverId=g.timerManager:addTimer(b,nil,function()
g.timerManager:removeTimer(a.timeOverId)
sendNotification(g.menuConst.NOTE_MAIN_ACTIVITY_BUTTON_RESET)
end,1,nil,a)
end
end
end end)
