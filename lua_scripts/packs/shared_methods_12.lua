local S=require("packs.init").S
S[8251]=function(a,b)
local c={}
local d=0
local e=b[1]
if e.star_level_index>0 then
local f=e.star_level_index
local h=e.dbItem.star_cost
local i=e.dbItem.star_cost_num
local j=e.dbItem.star_cost_coin
for k=1,f do
for l,m in ipairs(h[1])do
if c[m]==nil then
c[m]=i[k][l]
else
c[m]=c[m]+i[k][l]
end
end
d=d+j[k]
end
end
local n
if e.to_red_tid then
n=g.itemFactory:getRecord(e.to_red_tid)
else
n=g.itemFactory:getRecord(e.dbItem.orange_arm_id)
end
for o,p in ipairs(n["red_cost"])do
if c[p[1]]==nil then
c[p[1]]=p[2]
else
c[p[1]]=c[p[1]]+p[2]
end
end
d=d+n.red_cost_coin
local q=a:rebornArmRuneBeyond(e,n["id"])
for r,s in pairs(q)do
c[r]=(c[r]or 0)+s
end
local t={}
t[n["id"]]=1
local u=a:itemComposeTable(t,a:armDecompose(c),d)
return u,d,c,n["id"]
end
S[8252]=function(a)
local b={}
if a._cur_raffle_id==19 then
b=a.heroIds
else
b=g.databaseManager.raffleReader:getAllReviewHero(a._cur_raffle_id)or{}
end
a._all_heros={}
a._list_datas={}
if not b then
return
end
for c,d in pairs(b)do
local e=d
if e then
local f=g.databaseManager.heroReader:getInfoById(e)
local h={}
h.id=e
h.country=f.country
h.init_quality=f.init_quality
h.init_star=f.init_star
local i=tonumber(f["country"])
if i then
if not a._all_heros[i]then
a._all_heros[i]={}
end
table.insert(a._all_heros[i],h)
end
end
end
for j,k in pairs(a._all_heros)do
table.sort(k,a.sortHeroInfo)
end
local l=nil
for m,n in ipairs(a._all_heros)do
l=nil
a._list_datas[m]={}
for o,p in ipairs(n)do
local q=tonumber(p["init_quality"]or 0)
if q>0 then
if not l or l~=q then
local r=ListViewTitleDto:new()
local s=lang("quality_"..q)..lang("raffle_hero")
r:setData(q)
table.insert(a._list_datas[m],r)
end
table.insert(a._list_datas[m],p)
l=q
end
end
end
end
S[8253]=function(a,b)
if not a.proxy:chatLimit()then
return
end
if g.recordUtil.isRecordOpen()==false then
return
end
if a.voiceMode==b then
return
end
local c={}
local d={}
c.x,c.y=a.inputPnl:getPosition()
d.x,d.y=a.voicePnl:getPosition()
if b==true then
g.util:shader(a.expressionBtn,1)
g.util:shader(a.sendBtn,1)
if a.mainInputField then
a.mainInputField:removeFromParentAndCleanup(true)
a.mainInputField=nil
end
a.inputPnl:setPosition(ccp(c.x-g.config.fixSize.width,c.y))
a.voicePnl:setPosition(ccp(d.x+g.config.fixSize.width,d.y))
local e={
Button_voice=
function()
a:voiceBtnHandler(false)
end
}
a.panel:addEvent(e)
else
g.util:shader(a.expressionBtn,0)
g.util:shader(a.sendBtn,0)
a:refreshInputComp()
a.inputPnl:setPosition(ccp(c.x+g.config.fixSize.width,c.y))
a.voicePnl:setPosition(ccp(d.x-g.config.fixSize.width,d.y))
local f={
Button_voice=
function()
a:voiceBtnHandler(true)
end
}
a.panel:addEvent(f)
end
a.voiceMode=b
end
S[8254]=function(a,b)
local c=0
local d={}
local e={}
for f,g in pairs(b)do
if g.star_level>0 then
local h=g.star_level
local i=g.dbItem.star_cost
local j=g.dbItem.star_cost_num
local k=g.dbItem.star_cost_coin
for l=1,h do
for m,n in ipairs(i[l])do
if d[n]==nil then
d[n]=j[l][m]
else
d[n]=d[n]+j[l][m]
end
end
c=c+k[l]
end
end
for o,p in pairs(a:getGodAnimalLevelExpReward(g.reinforce_exp))do
if p>0 then
if d[o]==nil then
d[o]=p
else
d[o]=d[o]+p
end
end
end
for q,r in pairs(a:getGodAnimalProgressExpReward(g.progress_exp))do
if r>0 then
if d[q]==nil then
d[q]=r
else
d[q]=d[q]+r
end
end
end
if d[g.templateId]==nil then
d[g.templateId]=1
else
d[g.templateId]=d[g.templateId]+1
end
if e[g.templateId]==nil then
e[g.templateId]=1
else
e[g.templateId]=e[g.templateId]+1
end
end
return c,d,e
end
S[8255]=function(a,b)
local function c(c,d)
if d==TOUCH_EVENT_BEGAN then
a.slotTip=false
if b.data["slot_id"]==0 and not a.slotTip then
a.slotTip=true
return
end
a.fix=c:convertToNodeSpace(tolua.cast(c:getTouchStartPos(),"CCPoint"))
local e=a:creatDragTemp(b.data)
DragManager:ins():setSourceUI(b)
DragManager:ins():addItem(e)
DragManager:ins():moveItem(c:convertToWorldSpace(ccp(0,0)))
DragManager:ins():checkTouchOverSlot()
elseif d==TOUCH_EVENT_ENDED then
a:showAttrTips(b.data,b:convertToWorldSpace(ccp(0,0)))
if a.slotTip then return end
AudioEngine.playEffectByID(61)
DragManager:ins():checkTouchOverSlotEnd()
DragManager:ins():removeItem()
a.bag_listViewAdapter:setTouchMovedEnabled(true)
elseif d==TOUCH_EVENT_MOVED then
if a.slotTip then return end
local f=c:getParent()
local g=tolua.cast(c:getTouchMovePos(),"CCPoint")
local h=ccp(g.x-a.fix.x,g.y-a.fix.y)
DragManager:ins():moveItem(h)
DragManager:ins():checkTouchOverSlot()
elseif d==TOUCH_EVENT_CANCELED then
if a.slotTip then return end
AudioEngine.playEffectByID(61)
DragManager:ins():checkTouchOverSlotEnd()
DragManager:ins():removeItem()
end
end
b.panel_touch:addTouchEventListener(c)
end
S[8256]=function(a,b)a._cur_click_tag=a._cur_click_tag+1 a._is_play_effect=true local c=b.data local d=c.arm local e=tonumber(c.up_level)or 0 a._arm=d local f={}for h,i in pairs(a._lst_exp_info)do f[h]=i end local j=function()local b=function(b)if a.armExtMainPanel then local c local g=true if e>0 then g=false c=d:getReinforceAdd(e)else if f then local h=f[2]local i,j,k=a._arm:getReinforceExp()local l=j-h local m=string.format("%s + %d",lang"exp",l)c={}c[1]=m end end local n=function()local c=function()a.armExtMainPanel:setIsPlayEffect()end a.armExtMainPanel:playShowGiftAndMaster(e,b,a._cur_click_tag,c)end a.armExtMainPanel:playStrengthSucessEffect(e,c,n,g)end end local c=a._cur_click_tag a.armExtMainPanel:playStrengthEffect(b,c)AudioEngine.playEffectByID(g.soundConst.SOUND_TX_BAOWU_STRENGTH)a._proxy:setIsTreasureUpdate(true)a:addArm()a._is_play_effect=nil end if a.armExtMainPanel then a.armExtMainPanel:setIsPlayEffect(true)end a._quick_levelup=nil j()if a.armExtMainPanel then a.armExtMainPanel:setIsPlayEffect(false)end a._is_play_effect=nil a._lst_send_success=true a._bag_is_update=true a:refreshStrengthButton()end
S[8257]=function(a)local b=a.proxy:getPeriod()if b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_STOPPED then a._lb_period_title:setText(lang"translate_2751")a.state_str=lang"translate_2756"elseif b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_NORMAL then a._lb_period_title:setText(lang"translate_2995")a._lb_period_title:setColor(ccc3(0x25,0xa5,0xef))g.util.addLabelStroke(a._lb_period_title,ccc3(0x08,0x04,0x5d))a.state_str=lang"translate_2962"elseif b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_FIGHT then a._lb_period_title:setText(lang"translate_2997")a._lb_period_title:setColor(ccc3(0xff,0x0c,0x00))g.util.addLabelStroke(a._lb_period_title,ccc3(0x46,0x01,0x01))a.state_str=lang"translate_2964"elseif b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_CLOSE then a._lb_period_title:setText(lang"mineCs_29")a._lb_period_title:setColor(ccc3(0x1f,0xff,0x0e))g.util.addLabelStroke(a._lb_period_title,ccc3(0x08,0x42,0x03))a.state_str=lang"translate_2759"elseif b.period==g.unifyWorldConst.UNIFY_WORLD_PERIOD_LIKE then a._lb_period_title:setText(lang"translate_2965")a.state_str=lang"translate_2966"end local c=b.left_time or 0 a._lb_period_time:setText(a.state_str..g.timeUtil:getDayTimeStringBySecond(c,true))a:removeTimePeriod()a._timeLblAdapterPeriod=LessTimeLabelAdapter:new()a._timeLblAdapterPeriod:regInfo(a._lb_period_time,a._lessTimerChangeFuncPeriod,a,a._lessTimerCompletePeriod,a)a._timeLblAdapterPeriod:setLessTime(c)end
S[8258]=function(a)
a.lb_score:setText(g.util.dealNumToWanStr(a._dataClass._myScore))
a.lb_descRob:setVisible(a._curPage==a._dataClass.ROB)
a.lb_descRevenge:setVisible(a._curPage==a._dataClass.REVENGE)
local b=a._dataClass._challengeDbReader:getRowById(a._curPage+1)
local c=b.countdown
local d=g.timeManager:getServerTime()-a._dataClass:getLastRefreshTimeByType(a._curPage)
if d>=c then
a.lb_refreshCd:setVisible(false)
a._isInCd=false
else
a.lb_refreshCd:setVisible(true)
a._timeAdapter:setLessTime(c-d)
a._isInCd=true
end
local e
if a._curPage==a._dataClass.ROB then
a.lb_title:setText(lang("ui_4662"))
local f=a._dataClass._robNumInfo
local h=f.all-f.used
a.lb_remainNumName:setText(lang("translate_4148"))
a.lb_remainNum:setText(h)
e=a._dataClass._robListData
else
a.lb_title:setText(lang("ui_4689"))
local i=a._dataClass._revengeNumInfo
local j=i.all-i.used
a.lb_remainNumName:setText(lang("translate_4149"))
a.lb_remainNum:setText(j)
e=a._dataClass._revengeListData
end
a._proxy:funcTip("刷新掠夺/复仇列表 "..a._curPage,e)
a._listView:resetData(e)
a.btn_robRecord:setVisible(a._curPage==a._dataClass.ROB)
a.btn_revengeRecord:setVisible(a._curPage==a._dataClass.REVENGE)
end
S[8259]=function(a,b)
if a.buyPanel then
g.moduleManager.close(a.buyPanel)
end
local c=b.data.buyNum
local d=b.data.ret
if d=="auto"or d=="check"then
g.alertSuspend:showAlert(lang("shop_base_view_goods_timeout"))
return
end
local e={a.currentSelect.rewardFormat[1],a.currentSelect.rewardFormat[2],a.currentSelect.rewardFormat[3]*c}
if a.currentSelect.dbShopItem.ware_type==1 then
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
elseif a.currentSelect.dbShopItem.ware_type==0 then
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
end
g.rewardListInfoManager:showInfo({e},nil,g.rewardListInfoManager.xinxianying)
g.rewardManager:addRewardByFixSingleData(e,false)
if a.currentSelect.rewardFormat[1]~=g.priceTypeConst.ITEM and a.currentSelect.rewardFormat[1]~=g.priceTypeConst.HERO then
local f=a.tabButtons.currentBtn:getTag()
if f==g.shopConst.BT_SHOP then
a._listViewAdapter:resetData(a.proxy:getGoodItemsByType(g.shopConst.GOODSITEM))
elseif f==g.shopConst.BT_REWARD then
a._listViewAdapterReward:resetData(a.proxy:getRewardData())
elseif f==g.shopConst.BT_ARM1 then
a._listViewAdapterArm1:resetData(a.proxy:getGoodItemsByType(g.shopConst.PURPLEITEM))
elseif f==g.shopConst.BT_ARM2 then
a._listViewAdapterArm2:resetData(a.proxy:getGoodItemsByType(g.shopConst.ORANGEITEM))
end
end
a:checkRedPoint()
end
S[8260]=function(a)a:clearTimer()if a._pauseSweep or a._isComplete then return end local b=tonumber(a._proxy:getLeftAttackTimes())or 0 if b<1 or(a._needAddNum or 0)<1 then a:sweepEnd()return end local c=g.databaseManager.currentConfigReader:getSweepItemId()if c then local d=g.mainData.bagData:getNumByTempId(c)if d<1 then g.alertSuspend:showAlert(lang"shen_113")a:sweepEnd()return end end if a._proxy.checkCanAttack and not a._proxy:checkCanAttack(a._copyId,1)then a:sweepEnd()return end local e=false if g and g.timerManager then a._sweepWatchdogTimerId=g.timerManager:addTimer(3.0,function()if e then return end e=true a:clearTimer()if not a._isComplete and a.sweepEnd then a:sweepEnd()end end,nil,1)end local function f(b)if e then return end e=true a:clearTimer()if not a.addHistoryData then return end if type(b)=="table"and b[1]then a:addHistoryData(b)a:addData(b[1])a:updateDropItems()else a:sweepEnd()return end a._needAddNum=(a._needAddNum or 1)-1 a:recircleTimer()end if a._proxy:sendAttackSweep(a._chapter_id,a._copyId,1,f,true)==false then e=true a:clearTimer()a:sweepEnd()end end
S[8261]=function(a)
a.panel=g.baseJsonUI:new("UI_godarm_grow_wash_vip")
a:addWidget(a.panel)
a.tfd_title=a.panel:getUIByName("Label_4")
local b={}
for c,d in ipairs(a.item.dbItem["wash_base"])do
if(type(d)=="number")then
table.insert(b,d)
elseif(type(d)=="table")then
for e,f in ipairs(d)do
table.insert(b,f)
end
end
end
for h,i in ipairs(b)do
a["label_attr"..h]=a.panel:getUIByName("Label_attrAfter_num"..h)
a["label_name"..h]=a.panel:getUIByName("Label_name_attrAfter"..h)
local j=g.databaseManager.affixReader:getName(i)
local k=0
if a.attr_add~=nil then
k=a.attr_add[i]
if k>=0 then
a["label_attr"..h]:setColor(ccc3(0x2f,0xf1,0x35))
a["label_attr"..h]:setText("+"..string.format("%s",k))
else
a["label_attr"..h]:setColor(ccc3(0xff,0x1e,0x1e))
a["label_attr"..h]:setText(string.format("%s",k))
end
else
a.tfd_title:setText(lang("ui_1954"))
k=a.item:getTotalWashAttrByKey(i)
a["label_attr"..h]:setText(string.format("%s",k))
end
a["label_name"..h]:setText(j)
end
a:setOutSideClose(true)
end
S[8262]=function(a)local b=a.item.progress_level if a.item:getProgressMax()==b then a.lb_num1:setVisible(false)a.lb_num2:setVisible(false)a.slot_1 ._ui:setVisible(false)a.slot_2 ._ui:setVisible(false)end a.panel_level2:setVisible(false)a.star1:setStarNum(a.item.progress_level)a.lb_name1:setText" "a.lb_name2:setText" "a.lb_full:setVisible(a.isProgressMax)a.bt_progress:setVisible(not a.isProgressMax)a:updateCopper(0)a.img_point:setVisible(true)local c=a.item:getProgressAdd(1)for d=1,#a.item.dbItem.base_ids do local e=a.cell_attrs["cell"..d].lb_attrName local f=a.cell_attrs["cell"..d].lb_attr local h=a.cell_attrs["cell"..d].lb_attrAfter local i=a.cell_attrs["cell"..d].img_point local j=a.item:getProgressMax()>b h:setVisible(j)i:setVisible(j)local k=a.item.attrMap[d]local l=0 if k then local m=g.databaseManager.affixReader:getName(k[1])local n=k[2]+l e:setText(m)f:setText(k[2]or 0)h:setText(n or 0)else e:setText" "f:setText" "h:setText" "i:setVisible(false)end end a.lb_require:setText""end
S[8263]=function(a)
local b=g.baseJsonUI:new("UI_armAndTreasure_choose")
b:addEvent(a:createEventTable())
b:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(b)
local c=b:getUIByName("Label_exp_name")
c:setText(lang("baowu_can_get_exp")..":")
local d=b:getUIByName("Label_cost_name")
d:setText(lang("baowu_level_up_exp")..":")
g.util.addLabelStroke(c,ccc3(0,0,0))
g.util.addLabelStroke(d,ccc3(0,0,0))
local e=b:getUIByName("Button_confirm")
e:setTitleText(lang("ok"))
e:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)
a._lb_need_exp=b:getUIByName("Label_cost")
g.util.addLabelStroke(a._lb_need_exp,ccc3(0,0,0))
local f,h,i=a._arm:getReinforceExp()
a._lb_need_exp:setText(tostring(i-h))
a._lb_add_exp=b:getUIByName("Label_exp")
g.util.addLabelStroke(a._lb_add_exp,ccc3(0,0,0))
a._selectCellNum=0
for j,k in pairs(a._proxy.baoWuMatrialMap)do
a._selectCellNum=a._selectCellNum+k
end
local l=b:getUIByName("ListView_1")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(l,nil,140,5,2,460,10)
a._list_adapter:regCellCreater(a.cellCreater,a)
a:refreshItems()
a:updateExp()
end
S[8264]=function(a,b,c)
local d=b["dbItem"]["colorGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_3326"))
end
return false
end
if b:isColorGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_3327"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3328")))
end
return false
end
local e=b.colorGold_level_attr_index+1
local f=b.dbItem.colorGold_cost_coin
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f or 0,c)then
return false
end
local h=b.dbItem
local i=h.colorGold_cost_item[1][1]
local j=h.colorGold_cost_num
local k=h.colorGold_cost_item[1][2]
local l=h.colorGold_cost_num
if i then
local m=i
local n=j[e][1]
if n>0 and n>g.mainData.bagData:getNumByTempId(m)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=m})
end
return false
end
end
if k then
local o=k
local p=l[e][2]
if p>0 and p>g.mainData.bagData:getNumByTempId(o)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=o})
end
return false
end
end
return true
end
S[8265]=function(a,b,c)
local d=b["dbItem"]["colorGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_3395"))
end
return false
end
if b:isColorGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_3396"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3397")))
end
return false
end
local e=b.colorGold_level_attr_index+1
local f=b.dbItem.colorGold_cost_coin
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f or 0,c)then
return false
end
local h=b.dbItem
local i=h.colorGold_cost_item[1][1]
local j=h.colorGold_cost_num
local k=h.colorGold_cost_item[1][2]
local l=h.colorGold_cost_num
if i then
local m=i
local n=j[e][1]
if n>0 and n>g.mainData.bagData:getNumByTempId(m)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=m})
end
return false
end
end
if k then
local o=k
local p=l[e][2]
if p>0 and p>g.mainData.bagData:getNumByTempId(o)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=o})
end
return false
end
end
return true
end
S[8266]=function(a,b,c)
local d=b["dbItem"]["purpleGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_2848"))
end
return false
end
if b:isPurpleGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_2829"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2849")))
end
return false
end
local e=b.purpleGold_level_attr_index+1
local f=b.dbItem.purpleGold_cost_coin
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f or 0,c)then
return false
end
local h=b.dbItem
local i=h.purpleGold_cost_item[1][1]
local j=h.purpleGold_cost_num
local k=h.purpleGold_cost_item[1][2]
local l=h.purpleGold_cost_num
if i then
local m=i
local n=j[e][1]
if n>0 and n>g.mainData.bagData:getNumByTempId(m)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=m})
end
return false
end
end
if k then
local o=k
local p=l[e][2]
if p>0 and p>g.mainData.bagData:getNumByTempId(o)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=o})
end
return false
end
end
return true
end
S[8267]=function(a,b,c)
local d=b["dbItem"]["trayGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_3779"))
end
return false
end
if b:isTrayGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_3780"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3781")))
end
return false
end
local e=b.trayGold_level_attr_index+1
local f=b.dbItem.trayGold_cost_coin
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f or 0,c)then
return false
end
local h=b.dbItem
local i=h.trayGold_cost_item[1][1]
local j=h.trayGold_cost_num
local k=h.trayGold_cost_item[1][2]
local l=h.trayGold_cost_num
if i then
local m=i
local n=j[e][1]
if n>0 and n>g.mainData.bagData:getNumByTempId(m)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=m})
end
return false
end
end
if k then
local o=k
local p=l[e][2]
if p>0 and p>g.mainData.bagData:getNumByTempId(o)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=o})
end
return false
end
end
return true
end
S[8268]=function(a,b,c)
local d=b["dbItem"]["trayGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_3782"))
end
return false
end
if b:isTrayGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_3783"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3784")))
end
return false
end
local e=b.trayGold_level_attr_index+1
local f=b.dbItem.trayGold_cost_coin
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f or 0,c)then
return false
end
local h=b.dbItem
local i=h.trayGold_cost_item[1][1]
local j=h.trayGold_cost_num
local k=h.trayGold_cost_item[1][2]
local l=h.trayGold_cost_num
if i then
local m=i
local n=j[e][1]
if n>0 and n>g.mainData.bagData:getNumByTempId(m)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=m})
end
return false
end
end
if k then
local o=k
local p=l[e][2]
if p>0 and p>g.mainData.bagData:getNumByTempId(o)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=o})
end
return false
end
end
return true
end
S[8269]=function(a)
if a._data.item_type==g.priceTypeConst.ITEM then
a.lb_name:setText(a._data.itemData.dbItem.name)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._data.itemData.dbItem.quality)))
if a._data.itemData.tempItemType==g.itemConsts.ITEM_TYPE_FRAGMENT or a._data.itemData.tempItemType==g.itemConsts.ITEM_TYPE_HEROFRAGMENT
or a._data.itemData.tempItemType==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT or a._data.itemData.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT
or a._data.itemData.tempItemType==g.itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT then
a.lb_own:setVisible(true)
a.lb_own:setText(string.format("(%s/%s)",g.mainData.bagData:getNumByTempId(a._data.itemData.templateId),a._data.fragmentCount))
end
elseif a._data.item_type==g.priceTypeConst.HERO then
a.lb_name:setText(a._data.itemData.name)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._data.itemData.init_quality)))
elseif a._data.item_type==g.priceTypeConst.FASHION then
a.lb_name:setText(a._data.itemData.name)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._data.itemData.quality)))
else
a.lb_name:setText(g.priceIconFactory:getPriceNameByTypeAndID(a._data.item_type,0))
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(1)))
end
a.lb_coinNum:setText(a._data.price1)
end
S[8270]=function(a,b)a:createCellAttrs()if false and b then local c,d,e=a:getHistoryExpInfo()local f,h,i=a.item:getReinforceExp()local j=a:getProgressExpMap(c,f)local k={lv=c,exp=d,total_exp=e}local l={lv=f,exp=h,total_exp=i}a.progressBarAdapter:play(k,l,j)a.label_exp:setText(string.format("%s/%s",h,i))a:setHistoryExpInfo()else local m,n,o=a.item:getReinforceExp()a:setHistoryExpInfo()a.label_level:setText(m)a.label_exp:setText(string.format("%s/%s",n,o))a.bar:setPercent(n/o*100)end local p if not a.item:isReinforceLimit()then p=a.item:getReinforceAdd(1)else a.label_exp:setText(lang"ui_4147")end for q,r in ipairs(a.item.attrMap)do local s=a.cell_attrs["cell"..q].lb_attrName local t=a.cell_attrs["cell"..q].lb_attr local u=a.cell_attrs["cell"..q].lb_attrAdd local v=g.databaseManager.affixReader:getName(r[1])s:setText(string.format("%s:",v))t:setText(r[2])if p then u:setText(string.format("+%s",p[q][2]))else u:setText" "end end end
S[8271]=function(a)if a.arm:isGoldMax()then a:updateAttrLayer()a.label_attr_all:setText""else local b,c=a.arm:getNextGoldRankAndLevel()local d=a:getGoldUpReader()local e,f=a:getGoldRankMax()if b>=e then a.label_level_after:setText(lang"translate_2095")elseif a.select_level==f then a.label_level_after:setText(string.format(lang"translate_1772",a.arm.gold_rank+1,0))else a.label_level_after:setText(string.format(lang"translate_1772",b,a.select_level))end local h=a.arm.gold_rank*f+a.select_level local i=a.arm.dbItem.gold_attr[h]local j=d:getRowById(i)local k=j.attrs_all or{}if#k>0 then a.panel_attr_before:setVisible(false)a.panel_attr_after:setVisible(false)local l=lang"translate_1773"local m=#k for n,o in pairs(k)do local p=g.databaseManager.affixReader:getName(o[1])l=l..p..": "..o[2]if n<m then l=l.."\n"end end a.label_attr_all:setText(l)local q,r=a.arm:getGoldRankAndLevel()local s,t=ArmGoldUtil:getAttr(a.arm,q,r)a.attrMap_before=t local u,v=a.arm:getNextGoldRankAndLevel()local w=ArmGoldUtil:getAttr(a.arm,u,v)a.attrMap_after=w else a:updateAttrLayer()end end end
S[8272]=function(a,b)
if b==nil then return end
local c=math.ceil(#b/3)+1
local d=c
local e=0
d=d+e
local f,g=150,30
local h=c*g-40
for i=1,#b do
e=e+1
local j=a:createLabel(b[i],e)
print("yxw print ---- index%3",e%3)
j:setPosition(ccp((e%3==0 and(30+f*2)or 30+f*(e%3-1)),(h-(math.ceil(e/3)-1)*g)))
a:addChild(j)
end
local k=CCLabelTTF:create("","",22)
k:setColor(ccc3(0xce,0xba,0xad))
k:ignoreAnchorPointForPosition(false)
k:setAnchorPoint(ccp(0,0))
k:setPositionX(0)
k:setHorizontalAlignment(kCCTextAlignmentLeft)
k:setVerticalAlignment(kCCTextAlignmentCenter)
k:setString(lang("translate_3687"))
local l=Layout:create()
l:setSize(CCSizeMake(200,30))
l.num=1
l:addNode(k)
l:setPosition(ccp(20,_labelHeight*(d-1)+20+a._noteHeight))
a:addChild(l)
local m=d*_labelHeight+_titleHeight+a._noteHeight
a.panel:setSize(CCSizeMake(a.panel:getSize().width,m))
a:setSize(CCSizeMake(a.panel:getSize().width,m))
end
S[8273]=function(a,b)
local c=g.databaseManager.heroColorGoldGiftReader:getRowById(a.gift)
local d=a.heroInfo.colorGoldGifts[a.gift]or 0
if not a.giftItem then
a.giftItem={}
for e,f in ipairs(c.giftid)do
local h=g.baseJsonUI:new("UI_hero_colorgold_gift_skill_cell")
table.insert(a.giftItem,h)
a.listView:pushBackCustomItem(h)
end
end
local i=#c.giftid
for j,k in ipairs(c.giftid)do
local l=a.giftItem[j]:getUIByName("Label_des")
local m=g.databaseManager.herogiftReader:getRowById(k)
l:setText(m.des..(i>1 and lang("translate_3128")..lang("number_"..j)..")"or""))
if a.gift==a.heroInfo.record.colorGold_gift[#a.heroInfo.record.colorGold_gift]then
l:setFontSize(21)
else
l:setFontSize(24)
end
if j==d then
l:setColor(ccc3(0x42,0xcd,0x46))
else
l:setColor(ccc3(0x64,0x3d,0x27))
end
end
local n=a.giftItem[1]:getSize().height
local o=a.listView:getSize().height
local p=0
p=(d-1)*n/(n*i-o)*100
if p>100 then
p=100
end
if b then
g.uiEffectUtil:delayDoCallback(a.listView,0,function()
a.listView:jumpToPercentVertical(p)
end)
else
a.listView:jumpToPercentVertical(p)
end
end
S[8274]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_task")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Image_bg=a.panel:getUIByName("Image_bg")
a.Image_personRed=a.panel:getUIByName("Image_personRed")
a.Button_person=a.panel:getUIByName("Button_person")
a.Image_teamRed=a.panel:getUIByName("Image_teamRed")
a.Button_team=a.panel:getUIByName("Button_team")
a.ListView_show=a.panel:getUIByName("ListView_show")
a.Button_all=a.panel:getUIByName("Button_all")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0x65,0x46,0x16),nil,ccc3(0xff,0xff,0xff),nil)
local b={}
b[a.Button_person]=function()a:tabsHandler(1)end
b[a.Button_team]=function()a:tabsHandler(2)end
local c={}
c[a.Button_person]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a.Button_team]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
a.tabButtons:setTouchBeginSoundMap(c)
a.Button_person:setTitleOffsetPosition(ccp(0,-10))
a.Button_team:setTitleOffsetPosition(ccp(0,-10))
a:initList()
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.Button_person)
a:tabsHandler(1)
local d,e=a:canGetReward()
if d[1]then
a.Image_bg:setTouchEnabled(true)
else
a.Image_bg:setTouchEnabled(false)
end
end
S[8275]=function(a)a.panel=g.baseJsonUI:new"UI_godarm_grow_realwash"a.panel_attr1=a.panel:getUIByName"Panel_attr1"a.panel_attr3=a.panel:getUIByName"Panel_attr3"a.label_condition=a.panel:getUIByName"Label_condition"a.label_explain=a.panel:getUIByName"Label_explain"a.button_cancel=a.panel:getUIByName"Button_cancel"a.button_wash=a.panel:getUIByName"Button_wash"a.button_replace=a.panel:getUIByName"Button_replace"a.button_lock=a.panel:getUIByName"Button_lock"a.panel_shenbing_xianshi=a.panel:getUIByName"Panel_shenbing_xianshi"a.label_name=a.panel:getUIByName"Label_name"a.label_equip=a.panel:getUIByName"Label_equip"a.label_class=a.panel:getUIByName"Label_class"a.label_type=a.panel:getUIByName"Label_type"a.label_class_name=a.panel:getUIByName"Label_class_name"a.image_bg_attrwash=a.panel:getUIByName"Image_bg_attrwash"a.label_cost=a.panel:getUIByName"Label_cost1"a.image_cost=a.panel:getUIByName"Image_cost1"a.label_desc1=a.panel:getUIByName"Label_desc1"a.panel_red_gold_effect=a.panel:getUIByName"Panel_red_gold_effect"g.util.addLabelStroke(a.label_name,ccc3(0,0,0))g.util.addLabelStroke(a.label_equip,ccc3(0,0,0))g.util.addLabelStroke(a.label_class,ccc3(0,0,0))g.util.addLabelStroke(a.label_type,ccc3(0,0,0))g.util.addLabelStroke(a.label_class_name,ccc3(0,0,0))a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a:initTabButtons(1)a:initAttrItem()a:initOneKeyIndex()end
S[8276]=function(a)
a.isWarnEnd=false
local b=CCEGLView:sharedOpenGLView():getFrameSize()
local c=CCEGLView:sharedOpenGLView():getDesignResolutionSize()
local d=CCEGLView:sharedOpenGLView():getScaleX()
local e=d
local f=1
if(c.height<g.config.design_h)then
f=c.height/g.config.design_h
end
local h=g.config.design_w*f*e
local i=g.config.design_h*f*e
local j=b.width/h
local k=b.height/i
local l=a.panel:getContentSize()
local m=ccp(l.width/2,l.height/2)
local n=function()
a.isWarnEnd=true
end
local o=function()
if a.splashScreenEffect then
a.splashScreenEffect:removeFromParentAndCleanup(true)
a.splashScreenEffect=nil
end
end
a.splashScreenEffect=g.uiEffectUtil:playArmature("clanContend_warn_shanping","clanContend_warn_shanping",m,0,a.panel,0,o,nil,1,j,k)
AudioEngine.playEffectByID(793)
local p=function()
if a.warnEffect then
a.warnEffect:removeFromParentAndCleanup(true)
a.warnEffect=nil
end
end
local q=ccp(m.x,m.y+180)
a.warnEffect=g.uiEffectUtil:playArmature("clanContend_warn_gongjiwenzi","clanContend_warn_gongjiwenzi",q,0,a.panel,0,p)
AudioEngine.playEffectByID(792)
Logger.showTrace("")
local r=a.smView:isVisible()and a.Panel_left_adapter:isVisible()
if r then
a.smView:playEffect(n)
else
if n then n()end
end
end
S[8277]=function(a)
a:createRewardIcon(a._dataClass:getBossReward(),4)
for b=1,4 do
local c=a._tempWidgetTable[b]
if c then
a._rewardPosPanelTab[b]:addChild(c)
end
end
local d=a._dataClass._myLegionScore
local e=a._dataClass._enemyLegionScore or 0
local f=d+e
local h=0
if f==0 then
h=50
a.progressBar_score:setPercent(h)
a.img_light:setPositionX(0)
a.lb_percentMy:setText("50%")
a.lb_percentEnemy:setText("50%")
else
h=math.min(100,math.ceil(100*d/f))
a.progressBar_score:setPercent(math.max(h,2))
local i=math.min(-255+(h/100)*510,255)
a.img_light:setPositionX(i)
a.lb_percentMy:setText(h.."%")
a.lb_percentEnemy:setText((100-h).."%")
Logger.showTrace("\t"..h.."-->"..i)
end
a.lb_legionScoreMy:setText(g.util.dealNumToWanStr(d))
a.lb_legionScoreEnemy:setText(g.util.dealNumToWanStr(e))
a.lb_legionNameMy:setText(a._dataClass._legionName[1])
a.lb_legionNameEnemy:setText(a._dataClass._legionName[2])
local j=a._dataClass._legionIconId
a.img_legionIconMy:loadTexture(g.databaseManager.clanIconReader:getIconPathById(j[1]or 1))
a.img_legionIconEnemy:loadTexture(g.databaseManager.clanIconReader:getIconPathById(j[2]or 2))
a:refreshChallengeNum()
a:refreshBuffInfo()
end
S[8278]=function(a)
a.tabButtons=TabButtonList:new()
local b={}
b[a.bt_shop]=function()a:onBtnCallback(g.shopConst.BT_SHOP)end
b[a.Button_week_reward]=function()a:onBtnCallback(g.shopConst.BT_WEEK)end
b[a.bt_reward]=function()
a:onBtnCallback(g.shopConst.BT_REWARD)
if a.redRewardIcon then
a.redRewardIcon:removeFromParentAndCleanup(true)
a.redRewardIcon=nil
end
a.proxy.bindableData:ignoreRewardRed()
a.proxy.bindableData:checkRedPoint()
if a.nextGuide then a:nextGuide()end
end
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtons(b)
local c=a.proxy:getItemsData()
local d=a.proxy:getRewardData()
if#c>0 then
if#d>0 then
a.bt_reward:setVisible(true)
a.bt_reward:setTouchEnabled(true)
else
a.bt_reward:setVisible(false)
a.bt_reward:setTouchEnabled(false)
end
a.tabButtons:setDefaultSelect(a.bt_shop)
a.listview:setVisible(true)
a.listview_reward:setVisible(false)
elseif#d>0 then
a.bt_shop:setVisible(false)
a.bt_shop:setTouchEnabled(false)
a.bt_reward:setPositionX(a.bt_shop:getPositionX())
a.tabButtons:setDefaultSelect(a.bt_reward)
a.listview:setVisible(false)
a.listview_reward:setVisible(true)
end
end
S[8279]=function(a,b)
local c={}
local d=#b
local e=1
local f,h
local i
if string.sub(b,1,1)==string.char(2)then
local j=string.sub(b,2)
f=string.find(j,string.char(2))
i={type=3,time=tonumber(string.sub(j,1,f-1)),cont=string.sub(j,f+1)}
table.insert(c,i)
else
while e<=d do
f=string.find(b,"#",e)
if f then
if f<=d-3 then
local k=string.sub(b,f+1,f+3)
local l=g.expressionConst.getIdByName(k)
if l then
if e<f then
i={type=1,cont=string.sub(b,e,f-1)}
table.insert(c,i)
end
i={type=2,cont=l}
table.insert(c,i)
e=f+4
else
i={type=1,cont=string.sub(b,e,f)}
table.insert(c,i)
e=f+1
end
else
i={type=1,cont=string.sub(b,e,f)}
table.insert(c,i)
e=f+1
end
else
i={type=1,cont=string.sub(b,e,d)}
table.insert(c,i)
break
end
end
end
return c
end
S[8280]=function(a)
if a.arm:isDarkGoldMax()then
a:updateAttrLayer()
a.label_attr_all:setText("")
else
local b,c=a.arm:getNextDarkGoldRankAndLevel()
local d=a:getDarkGoldUpReader()
local e,f=a:getDarkGoldRankMax()
if b>=e then
a.label_level_after:setText(lang("ui_3892"))
elseif a.select_level==f then
a.label_level_after:setText(string.format(lang("translate_2307"),a.arm["darkGold_rank"]+1,0))
else
a.label_level_after:setText(string.format(lang("translate_2307"),b,a.select_level))
end
local h=a.arm.darkGold_rank*f+a.select_level
local i=a.arm.dbItem.darkGold_attrs[h]
local j=d:getRowById(i)
local k=j["darkGold_attrs_all"]or{}
if#k>0 then
a.panel_attr_before:setVisible(false)
a.panel_attr_after:setVisible(false)
local l=lang("translate_1773")
local m=#k
for n,o in pairs(k)do
local p=g.databaseManager.affixReader:getName(o[1])
l=l..p..": "..o[2]
if n<m then
l=l.."\n"
end
end
a.label_attr_all:setText(l)
local q,r=a.arm:getDarkGoldRankAndLevel()
local s,t=ArmDarkGoldUtil:getAttr(a.arm,q,r)
a.attrMap_before=t
local u,v=a.arm:getNextDarkGoldRankAndLevel()
local w=ArmDarkGoldUtil:getAttr(a.arm,u,v)
a.attrMap_after=w
else
a:updateAttrLayer()
end
end
end
S[8281]=function(a)
local b=g.timeManager:getServerTime()
a._isMaster=true
a._newCartQuality={2,1,3}
a._myCart={
["id"]=1,
["cart_tid"]=a._newCartQuality[1],
["end_time"]=b+30,
["name"]=lang("translate_3914"),
["server_id"]="100003",
["quality"]=3
}
a._legionCart={
["id"]=2,
["cart_tid"]=a._newCartQuality[2]+5,
["status"]=3,
["end_time"]=b+60,
["name"]=lang("translate_3915"),
["server_id"]="100005",
["quality"]=5
}
a._specialCart={
["id"]=3,
["cart_tid"]=a._newCartQuality[3]+10,
["status"]=2,
["end_time"]=b+90,
["name"]=lang("translate_3916"),
["server_id"]="100010",
["quality"]=9
}
a._lastRefreshTime=b-5
a._lastRobTime=b-5
a._rechargeNum=1
a._refreshNum[1]=3
a._refreshNum[2]=1
a._refreshNum[3]=6
a._remainNum.personalFreight=1
a._remainNum.legionFreight=1
a._remainNum.specialFreight=1
a._remainNum.legionSpecialFreight=1
a._remainNum.helpDef=2
a._remainNum.passenger=2
a._remainNum.rob=2
a._remainNum.helpRob=2
a._cartFilter={}
local c=g.mainData.configData:getConfig("legionCrossFreightFilter_new")
for d,e in ipairs(c)do
a._cartFilter[d]=e
end
a:initDataDBReader()
a:initConfigDBReader()
end
S[8282]=function(a,b,c,d)
a._container:removeAllChildrenWithCleanup(true)
local e=#b
local f=0
local h=150
for i=e,1,-1 do
local j=b[i]
local k=j.pro_level-1
local l=j.color
local m=j.gift_id
local n=j.quality
local o,p=a:_getColor(n<d or(n<=d and k<=c))
local q=g.databaseManager.herogiftReader:getRowById(m)
local r=a:_creatLabelName(p,q["name"])
a._container:addChild(r)
local s=nil
if(q["special_gift"]==1)then
s=ImageView:create()
s:loadTexture("jsonUI/publicSource/bg/public_bg_tianfudi.png")
a._container:addChild(s)
s:setAnchorPoint(ccp(0,1))
end
local t=q.des or lang("heroFormation_2")
local u=lang("translate_3694")
local v=string.format("<tp=1,c=%s,fs=22,>%s@|",o,t)
if k<=c then
v=v
else
v=string.format("<tp=1,c=ffc85c,fs=22,>"..u.."@|",l,k)..v
end
v="<>"..v
local w=a:_creatLabelDes(v)
a._container:addChild(w)
f=f+w:getTextHeight()+7
r:setPosition(ccp(25,f))
w:setPosition(ccp(h-15,f))
if(s)then
s:setPosition(ccp(-7,f+5))
end
end
f=f+3
local x=0
a:setSize(CCSize(a.panel:getSize().width,f+x))
end
S[8283]=function(a)
local b=g.baseJsonUI:new("UI_strengthenMaster_main")
b:addEvent(a:createEventTable())
a:addWidget(b)
a.panel=b
a.listView=ListViewWithBaseCellAdapter:new()
a.listView:regUI(a.panel:getUIByName("ListView_9"),nil,115,0,2,392)
a.listView:regCellCreater(a.cellCreater,a)
a.label_title=a.panel:getUIByName("Label_title")
a.label_tip=a.panel:getUIByName("Label_tips")
a.label_level=a.panel:getUIByName("Label_level")
a.label_levelBefore=a.panel:getUIByName("Label_levelBefore")
a.label_levelAfter=a.panel:getUIByName("Label_levelAfter")
a.label_levelRequire=a.panel:getUIByName("Label_levelRequire")
a.label_notice=a.panel:getUIByName("Label_notice")
a.button_panel=g.baseJsonUI:new("UI_strengthenMaster_main_cell")
a.listView_cell=a.panel:getUIByName("ListView_cell")
a.listView_cell:pushBackCustomItem(a.button_panel)
for c=1,4 do
a["label_attrBefore"..c]=a.panel:getUIByName("Label_attrBefore"..c)
a["label_attrAfter"..c]=a.panel:getUIByName("Label_attrAfter"..c)
end
a.lable_level0_des=a.panel:getUIByName("Label_level0")
a:initTabButtons()
g.motionManager:popupItem(a.panel:getUIByName("Image_bg"))
a.image_red1=a:_creatRedPoint(a.button_panel:getUIByName("Button_label1"))
a.image_red2=a:_creatRedPoint(a.button_panel:getUIByName("Button_label2"))
a.image_red3=a:_creatRedPoint(a.button_panel:getUIByName("Button_label3"))
a.image_red4=a:_creatRedPoint(a.button_panel:getUIByName("Button_label4"))
a:updateRp()
end
S[8284]=function(a)
a.quickUpgradePnl=a.panel:getUIByName("Panel_quickUpgrade")
a.quickUpgradeBtn=a.panel:getUIByName("Button_quickUpgrade")
a.title=a.panel:getUIByName("Label_title")
a.unlockPnl=a.panel:getUIByName("Panel_unlock")
a.unlockBtn=a.panel:getUIByName("Button_unlock")
a.goldLab=a.panel:getUIByName("Label_goldCost")
a.jinjieLab=a.panel:getUIByName("Label_jinjieCost")
a.unlockLevel=a.panel:getUIByName("Label_unlockLevel")
a.unlockImg=a.panel:getUIByName("Image_unlock")
a.leftImg=a.panel:getUIByName("Image_left")
a.attrs={}
a.nextAttrs={}
a.leftTitle=a.panel:getUIByName("Label_leftTitle")
a.rightTitle=a.panel:getUIByName("Label_rightTitle")
for b=1,5 do
a.attrs[b]=a.panel:getUIByName("Label_left"..b)
a.nextAttrs[b]=a.panel:getUIByName("Label_right"..b)
end
g.util.addLabelStrokeHex(a.title,"000000",1)
a:initItem()
a.expBook={}
a.expBook[1]=a.panel:getUIByName("Image_exp1")
a.plus={}
a.plus[1]=a.panel:getUIByName("Image_plus1")
local c=a.panel:getUIByName("ListView_unions")
c:setDirection(SCROLLVIEW_DIR_HORIZONTAL)
c:setTouchEnabled(true)
c:setBounceEnabled(true)
a.unionLVA=ListViewWithBaseCellAdapter:new()
a.unionLVA:regUI(c,HeroUnionEncourageItem,180,0,1,200,0)
a:setDataToUI()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[8285]=function(a,b,c,d)
if not d or d<=0 then
return
end
local e=ImageView:create()
local f=string.format("%s%s",g.resPathConst.UiSource,"armAndTreasure/armAndTreasure_chuizi.png")
e:loadTexture(f)
e:setPosition(ccp(496,278))
e:setRotation(70)
a.panel:addChild(e,3)
local h=0.025
local i=0.2
if a._chui_zi_is_speed and d<=3 then
h=h*0.5
i=i*0.5
end
local j=CCMoveTo:create(h,ccp(355,346))
local k=CCRotateTo:create(h,0)
local l=CCArray:create()
l:addObject(j)
l:addObject(k)
local m=CCSpawn:create(l)
local n=CCArray:create()
n:addObject(m)
n:addObject(CCCallFunc:create(function()
if b then
b(c,d)
end
end))
local o=CCSequence:create(n)
local p=CCMoveTo:create(i,ccp(395,307))
local q=CCRotateTo:create(i,15)
local r=CCArray:create()
r:addObject(p)
r:addObject(q)
local s=CCSpawn:create(r)
d=d-1
local t=CCFadeOut:create(0.1)
local u=function()
e:removeFromParentAndCleanup(true)
a:playChuiZiEffect(b,c,d)
end
local v=CCArray:create()
v:addObject(o)
v:addObject(s)
v:addObject(t)
v:addObject(CCCallFunc:create(u))
e:runAction(CCSequence:create(v))
end
S[8286]=function(a)
a.unionMap={}
a.htidMap_pos={}
a.htidMap_partner={}
a.htidMap_buddy={}
a.union_need_hero_map={}
a.union_need_arm_map={}
a.need_awake_map={}
local b=nil
for c,d in pairs(a.position)do
b=g.mainData.herosData:getHeroInfo(d)
if(b)then
a.unionMap[b["htid"]]=true
a.unionMap[b["record"]["prototype"]]=true
a.htidMap_pos[b["htid"]]=true
a.htidMap_pos[b["record"]["prototype"]]=true
for e,f in pairs(b["unionInfo"]["union_hero_map"])do
if(e~=b["htid"])then
a.union_need_hero_map[e]=true
end
end
for h,i in pairs(b["unionInfo"]["union_arm_map"])do
a.union_need_arm_map[h]=true
end
for j,k in pairs(b["record"]["awake_arm"])do
a.need_awake_map[k]=true
end
end
end
for l,m in pairs(a.partner)do
b=g.mainData.herosData:getHeroInfo(m)
if(b)then
a.unionMap[b["htid"]]=true
a.unionMap[b["record"]["prototype"]]=true
a.htidMap_partner[b["htid"]]=true
end
end
for n,o in pairs(a.buddy)do
b=g.mainData.herosData:getHeroInfo(o)
if(b)then
a.unionMap[b["htid"]]=true
a.unionMap[b["record"]["prototype"]]=true
a.htidMap_buddy[b["htid"]]=true
end
end
end
S[8287]=function(a)
local b=a._dataClass._newCartQuality[a._type]
local c=a._dataClass:getCartConfigDataByType(a._type)
a._tempInfo.cart_tid=c[b].id
Logger.showTrace(string.format("%d --> tid=%s",b,tostring(a._tempInfo.cart_tid)))
a._proxy:funcTip("当前多人镖车具体数据 当前type="..a._type,a._dataClass._tempNewCartInfo)
local d=a._dataClass:getCartConfigDataById(a._tempInfo.cart_tid)
for e=1,4 do
a._carriageTable[e]:setData(5-e)
end
a._carriageTable[5]:setData(0)
local f=a._tempInfo.defender
for h=1,3 do
a._tempWidgetTable[h]:setData(f[h],h)
end
local i=a._dataClass._configDbReader:getRowById(1)
local j=a._dataClass._configDbReader:getRowById(1).team_free_refresh
local k=a._dataClass._refreshNum[a._type]
Logger.showTrace(string.format("刷新次数/免费次数：%d/%d",k,j))
local l=i.team_item_refresh[1]
a._refreshCost=l[3]
a.img_refreshItem:setVisible(j<=k)
a.lb_refreshCost:setVisible(j<=k)
a.lb_refreshCost:setText(a._refreshCost)
a.lb_quality:setText(d.cart_quality)
local m=d.cart_color[1]
a.lb_des:setColor(ccc3(m[1],m[2],m[3]))
a.lb_quality:setColor(ccc3(m[1],m[2],m[3]))
Logger.showTrace("\n\n当前刷新道具数量："..g.mainData.bagData:getNumByTempId(l[2]))
end
S[8288]=function(a)
a._panel=g.baseJsonUI:new("UI_redArm_evolve_1")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
for b=1,2 do
a["_panel_arm"..b]=a._panel:getUIByName("Panel_arm"..b)
a["_lb_name"..b]=a._panel:getUIByName("Label_name"..b)
a["_lb_class"..b]=a._panel:getUIByName("Label_zizhi"..b)
end
for c=1,4 do
a["_lb_attr_name"..c]=a._panel:getUIByName("Label_name_attr"..c)
a["_lb_attr"..c]=a._panel:getUIByName("Label_attr_num"..c)
a["_lb_after_attr_name"..c]=a._panel:getUIByName("Label_name_attrAfter"..c)
a["_lb_after_attr"..c]=a._panel:getUIByName("Label_attrAfter_num"..c)
end
for d=1,3 do
a["_lb_cost_name"..d]=a._panel:getUIByName("Label_icon"..d.."_name")
a["_lb_cost_num"..d]=a._panel:getUIByName("Label_icon"..d.."_num")
a["_panel_icon"..d]=a._panel:getUIByName("Panel_icon"..d)
end
a._lb_cost_num=a._panel:getUIByName("Label_cost_num")
a._panel_cost=a._panel:getUIByName("Panel_cost")
a._btn_evolve=a._panel:getUIByName("Button_toRed")
a._btn_evolve:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
UIEffectUtil:playArmature("shenghongTX_bg_down",nil,ccp(0,0),0,a._panel:getUIByName("Panel_effect"))
UIEffectUtil:playArmature("shenghongTX_bg_up",nil,ccp(0,0),0,a._panel:getUIByName("Panel_effect"))
end
S[8289]=function(a)a.panel=g.baseJsonUI:new"UI_armAndTreasure_treasureStrength"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a:initMaterialSlot()a.btn_strength=a.panel:getUIByName"Button_strength"a.btn_strength:setTitleText(lang"strength")a.btn_strength:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.btn_autoAdd=a.panel:getUIByName"Button_autoAdd"a.btn_autoAdd:setTitleText(lang"auto_add")a.btn_autoAdd:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.btn_levelUp=a.panel:getUIByName"Button_quickLevelup"a.btn_levelUp:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.panel:getUIByName"Label_cost_name":setText(lang"consume")a._lb_lv_name=a.panel:getUIByName"Label_lv"a._lb_level=a.panel:getUIByName"Label_level"a._lb_cost=a.panel:getUIByName"Label_cost"a._img_cost_icon=a.panel:getUIByName"Image_cost"a._progress_bar=a.panel:getUIByName"ProgressBar_exp"a._lb_exp=a.panel:getUIByName"Label_exp"g.util.addLabelStroke(a._lb_exp,ccc3(0,0,0))a._progress_adapter=ProgressBarAdapter:new()local b={}b.label_level=a._lb_level b.bar=a._progress_bar b.label_per=a._lb_exp a._progress_adapter:regUI(b)a._progress_add_bar=a.panel:getUIByName"ProgressBar_addexp"a._list_view=a.panel:getUIByName"ListView_att"a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(a._list_view,ArmAttCell,45,5,1,200,0)a._img_gift=a.panel:getUIByName"Image_talent"a._lb_arm_gift=a.panel:getUIByName"Label_talent"end
S[8290]=function(a,b,c)
local d=b["dbItem"]["darkGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_2553"))
end
return false
end
if b:isDarkGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_2554"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2555")))
end
return false
end
if b.dbItem["gold_id_upgread"]then
if(c)then
g.alertSuspend:showAlert(lang("translate_2556"))
end
return false
end
local e=b.darkGold_level_attr_index+1
local f=b.dbItem.darkGold_cost_coin
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f or 0,c)then
return false
end
local h=b.dbItem
local i=h.darkGold_cost_item[1][1]
local j=h.darkGold_cost_num
local k=h.darkGold_cost_item[1][2]
local l=h.darkGold_cost_num
if i then
local m=i
local n=j[e][1]
if n>0 and n>g.mainData.bagData:getNumByTempId(m)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=m})
end
return false
end
end
if k then
local o=k
local p=l[e][2]
if p>0 and p>g.mainData.bagData:getNumByTempId(o)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=o})
end
return false
end
end
return true
end
S[8291]=function(a,b,c)
local d=(c and{c}or{tonumber(b.curLevel)})[1]
local e=d+1
local f=b.attrDto:getUpgradeAttrData(d)
local g=b.dbData["skill_attributes"..e]
local h={}
local i={}
for j,k in ipairs(f)do
if k~=0 then
i[k.id]=k.value
end
end
local l={}
for m,n in ipairs(g)do
if n~=0 then
l[n[1]]=n[2]
end
end
for o,p in ipairs(g)do
local q={}
if p~=0 then
if i[p[1]]then
q.id=p[1]
q.curValue=i[p[1]]
q.nextValue=i[p[1]]+a:getAttrValue(p[1],p[2])
q.addValue=a:getAttrValue(p[1],p[2])
else
q.id=p[1]
q.curValue=0
q.nextValue=0+a:getAttrValue(p[1],p[2])
q.addValue=a:getAttrValue(p[1],p[2])
end
table.insert(h,q)
end
end
for r,s in pairs(i)do
if not l[r]then
local t={}
t.id=r
t.curValue=s
t.nextValue=s
t.addValue=0
table.insert(h,t)
end
end
table.sort(h,function(a,b)
return a.id<b.id
end)
return h
end
S[8292]=function(a)
a.panel=g.baseJsonUI:new("UI_crossServer_robGrain_detail2_cell1")
a:addChild(a.panel)
a.img_carriage=a.panel:getUIByName("Image_carriage")
a.img_num=a.panel:getUIByName("Image_39")
a.img_bgLeader=a.panel:getUIByName("Image_bg_chetou")
a._listViewLeaderHeadIcon=ListViewWithBaseCellAdapter:new()
a._listViewLeaderHeadIcon:regUI(a.panel:getUIByName("ListView_chetou"),HeadIconCell,SIZE[CELL_SIZE_HEADICON],0,1,SIZE[CELL_SIZE_HEADICON])
a._listViewLeaderReward=ListViewWithBaseCellAdapter:new()
a._listViewLeaderReward:regUI(a.panel:getUIByName("ListView_chetou_reward"),nil,SIZE[CELL_SIZE_REWARD],6,1,SIZE[CELL_SIZE_REWARD])
a._listViewLeaderReward:regCellCreater(function()
local b=a:createRewardCell(LEADER)
return b
end,a)
a.img_bgPassenger=a.panel:getUIByName("Image_bg_chexiang")
for b=1,3 do
a["img_bgCarriage"..b]=a.panel:getUIByName("Image_"..b)
if b>1 then
a._listViewPassengerHeadIconTab[b]=ListViewWithBaseCellAdapter:new()
local c=0
if b==2 then
c=10
else
c=5
end
a._listViewPassengerHeadIconTab[b]:regUI(a.panel:getUIByName("ListView_finalAvatar"..b),HeadIconCell,SIZE[CELL_SIZE_HEADICON],c,1,SIZE[CELL_SIZE_HEADICON])
end
a._listViewPassengerRewardTab[b]=ListViewWithBaseCellAdapter:new()
a._listViewPassengerRewardTab[b]:regUI(a.panel:getUIByName("ListView_rewardShow"..b),nil,SIZE[CELL_SIZE_REWARD_PASSENGER],5,1,SIZE[CELL_SIZE_REWARD_PASSENGER])
a._listViewPassengerRewardTab[b]:regCellCreater(function()
local c=a:createRewardCell(PASSENGER,b)
return c
end,a)
end
a.lb_passengerNum=a.panel:getUIByName("Label_rob_des")
end
S[8293]=function(a)
local b=g.itemFactory:getRecord(a._arm.dbItem.after_purpleGold or a._arm.dbItem.id)
local c={}
if a._arm.formationPos then
local d=g.mainData.heroFormationData:getArmInfo(a._arm.formationPos)
for e=1,4 do
local f=d:getArm(e)
if f then
table.insert(c,{dbItem=f.dbItem})
end
end
end
local h=b.purpleGoldsuit_skill_id
local i=b.purpleGoldsuit_base_id
local j=0
local k=0
for l,m in ipairs(c)do
if m.dbItem.purpleGoldsuit_skill_id==h and m.dbItem.quality>=9 then
j=j+1
end
if m.dbItem.purpleGoldsuit_base_id==i and m.dbItem.quality>=9 then
k=k+1
end
end
local n=g.databaseManager.suitReader:getRowById(h)
local o=n.lock_num
local p=g.baseJsonUI:new("UI_arm_purpleGold_skill")
a._list_view:pushBackCustomItem(p)
for q,r in ipairs(o)do
for s,t in ipairs(n["super_herogift"..q])do
local u=ArmPurpleGoldSuitTipsSkillItem:new()
u:setData({record=g.databaseManager.herogiftReader:getRowById(t),suitNum=r,isActivated=j>=r})
a._list_view:pushBackCustomItem(u)
end
end
local v=g.databaseManager.suitReader:getRowById(i)
local w=v.lock_num
local x={}
for y,z in ipairs(w)do
x[z]={v["astAttr"..y],v["super_astAttr"..y]}
end
p=ArmPurpleGoldSuitTipsAttrItem:new()
p:setDataInfo(x,k,i)
a._list_view:pushBackCustomItem(p)
end
S[8294]=function(a,b)a._guideDto=b local c=function()g.guideManager:nextStep(b)end if b.subFlag==2 or b.subFlag==4 then local d=a._listViewAdapter if b.subFlag==2 then local e=d:getCellByIndex(1):getHeroInfo()if e.evolve_level and e.evolve_level>0 then g.guideManager:jump(a._guideDto)return end else d=a._listViewAdapter2 end g.guideUIManager:lockScreen(ccp(0,0),0,0)g.guideUIManager:setBlack(ccp(0,0),0,0)local f=CCDelayTime:create(1/60)local h=CCCallFunc:create(function()a.listview:setTouchMovedEnabled(false)local e=d:getCellByIndex(1)local f=e:getGuideBtn()e:regGuideNextStepCb(c)local h,i=f:getPosition()local j=f:getSize()local k=f:getParent():convertToWorldSpace(ccp(h,i))k=g.util:adapterPosition(k,false)if b.isLock then g.guideUIManager:lockScreen(k,j.width/2,j.height/2)if b.isBlackBg then g.guideUIManager:setBlack(k,j.width/2,j.height/2)else g.guideUIManager:hideBlack()end else g.guideUIManager:unlockScreen()end g.guideUIManager:showGuideFrame(k,j.width/2,j.height/2)end)a:runAction(CCSequence:createWithTwoActions(f,h))elseif b.subFlag==3 then a:_guideLogic(a.btnSoulFragment)elseif b.subFlag==1 then a:_guideLogic(a.bt_back)end end
S[8295]=function(a,b)
local c={}
if b==1 then
for d,e in pairs(a._washData)do
local f={}
if e.isOpen then
f.data=e
f.pos=d
f.callBack=function(c)a:chooseCell(b,c)end
table.insert(c,f)
end
end
elseif b==2 then
local g=a._dbData.soul_quality_affix
for h,i in pairs(g)do
local j={}
j.curQuality=i
j.callBack=function(c,d)
a:chooseCell(b,c,d)
end
local k=0
for l,m in pairs(a._washData)do
if m.isOpen and m.att_quality and m.att_quality>=i then
k=k+1
end
end
j.hasNum=k
table.insert(c,j)
end
elseif b==3 then
local n={}
for o,p in pairs(a._washData)do
if p.isOpen and p.attr_id and p.attr_id>0 then
n[p.attr_id]=true
end
end
local q=a._dbXilianReader:getAllIds()
local r=-1
if a._attrLock~=-1 and a._washData[a._attrLock]["attr_id"]then
r=a._washData[a._attrLock]["attr_id"]
end
for s,t in ipairs(q)do
if not n[t]or(r~=-1 and r==t)then
local u={}
u.dbData=a._dbXilianReader:getRowById(t)
u.quality=a._qualityLock
u.callBack=function(c,d)
a:chooseCell(b,c,d)
end
table.insert(c,u)
end
end
end
return c
end
S[8296]=function(a)
a.panel=g.baseJsonUI:new("UI_Bag_ArmPanel")
a.listview=a.panel:getUIByName("ListView_show")
a.listview2=a.panel:getUIByName("ListView_show1")
a.btnEquipment=a.panel:getUIByName("Button_arm")
a.btnFragment=a.panel:getUIByName("Button_armFragment")
a.panel_openGrid=a.panel:getUIByName("Panel_openGrid")
a.lb_limit=a.panel:getUIByName("Label_limit")
a.lb_limit_has=a.panel:getUIByName("Label_limitNum1")
a.lb_limit_max=a.panel:getUIByName("Label_limitNum2")
a.bt_refinery=a.panel:getUIByName("Button_refinery")
a.bt_cell=a.panel:getUIByName("Button_sell")
a.bt_add=a.panel:getUIByName("Button_addLimit")
a.bt_joss=a.panel:getUIByName("Button_joss")
a.bt_compose=a.panel:getUIByName("Button_compose")
g.util.addLabelStroke(a.lb_limit,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_limit_has,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_limit_max,ccc3(0,0,0))
a.bt_refinery:enableTitleStroke(ccc3(0x5c,0x33,0x22),1,true)
a:addWidget(a.panel)
a:setBlackBg()
a.bt_refinery:setTitleOffsetPosition(ccp(20,0))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:panelReady()
g.stat.sendStat(g.pointConst.POINT_BAG_ARM)
a._bt_refinery_posX=a.bt_refinery:getPositionX()
a._bt_add_posX=a.bt_add:getPositionX()
a._bt_cell_posX=a.bt_cell:getPositionX()
a._bt_compose_posX=a.bt_compose:getPositionX()
a:change_bt()
end
S[8297]=function(a)a.panel=g.baseJsonUI:new"UI_greatSeal_progress"a.panel_level1=a.panel:getUIByName"Panel_pos1"a.panel_level2=a.panel:getUIByName"Panel_pos2"a.panel_attrs=a.panel:getUIByName"Panel_10"a.lb_name1=a.panel:getUIByName"Label_name1"a.lb_name2=a.panel:getUIByName"Label_name2"a.lb_num1=a.panel:getUIByName"Label_num1"a.lb_num2=a.panel:getUIByName"Label_num2"a.lb_full=a.panel:getUIByName"Image_lv_limit"a.img_gift=a.panel:getUIByName"Image_giftUnlock"a.img_gift2=a.panel:getUIByName"Image_giftUnlock2"a.lb_cost=a.panel:getUIByName"Label_wasteValue"a.lb_waste=a.panel:getUIByName"Label_waste"a.img_silver=a.panel:getUIByName"Image_silver"a.img_point=a.panel:getUIByName"Image_point"a.lb_require=a.panel:getUIByName"Label_condition"a.lb_skill_name=a.panel:getUIByName"Label_skill_name"a.lb_unlock_des=a.panel:getUIByName"Label_unlock_des"a.listViewSkill=a.panel:getUIByName"ListView_skill_show"a.lb_name1:setText" "a.lb_num1:setText" "a.lb_name2:setText" "a.lb_num2:setText" "g.util.addLabelStrokeHex(a.lb_waste,"5c3320")g.util.addLabelStrokeHex(a.lb_cost,"5c3320")a.bt_progress=a.panel:getUIByName"Button_progress"a.panel_herogift=a.panel:getUIByName"Panel_herogift"a.lb_herogift=a.panel:getUIByName"Label_herogift"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.star1=PetAdvanceStarView:new()a.star2=PetAdvanceStarView:new()a.star1:regUI(a.panel_level1,100,nil,-12,nil,30,30)a.star2:regUI(a.panel_level2,100,nil,-12,nil,30,30)a:initSlot()end
S[8298]=function(a,b,c)
if b then
a.img_title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,b))
end
local d=nil
local e=nil
if c.formationPos then
e=g.mainData.heroFormationData:getYanWuInfo(c.formationPos)
if e then
d=e:getYanWuSuitIds()
end
end
local f=g.databaseManager.yanWuSuitReader:getAllIds()
local h=0
for i=#f,1,-1 do
local j=g.databaseManager.yanWuSuitReader:getRowById(i)
local k=j.id
local l=j.affix
local m=j.affix_num
local n=false
if d and d[k]and d[k]>=g.mainData.userdata.currentConfig["yanwu_num"]then
n=true
end
for o,p in ipairs(l)do
for q,r in ipairs(p)do
if r~=0 then
h=h+1
local s=m[o][q]
local t=a:createSuitLabel(r,s,n)
t:setPosition(ccp(60,_labelHeight*(h-1)+5+a._noteHeight))
a:addChild(t)
end
end
end
h=h+1
local u=a:createSuitNameLabel(j.des,n)
u:setPosition(ccp(30,_labelHeight*(h-1)+5+a._noteHeight))
a:addChild(u)
end
local v=h
local w=v*_labelHeight+_titleHeight+a._noteHeight
a.panel_title:setPositionY(_labelHeight*v+5+a._noteHeight)
a.panel:setSize(CCSizeMake(a.panel:getSize().width,w))
a:setSize(CCSizeMake(a.panel:getSize().width,w))
end
S[8299]=function(a,b,c,d,e,f,h)
local i=1
local j=CCLabelTTF:create("","",22)
j:setColor(ccc3(0xce,0xba,0xad))
j:ignoreAnchorPointForPosition(false)
j:setAnchorPoint(ccp(0,0))
j:setPositionX(0)
j:setHorizontalAlignment(kCCTextAlignmentLeft)
j:setVerticalAlignment(kCCTextAlignmentCenter)
local k=CCLabelTTF:create("","",22)
k:setColor(ccc3(0xFF,0xFF,0xFF))
k:ignoreAnchorPointForPosition(false)
k:setAnchorPoint(ccp(0,0))
k:setPositionX(0)
k:setHorizontalAlignment(kCCTextAlignmentLeft)
k:setVerticalAlignment(kCCTextAlignmentCenter)
if d then
j:setString(b)
k:setString(c)
elseif e then
j:setString(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
k:setString(g.databaseManager.affixReader:getShowValue(b,c))
elseif f then
j:setString(b)
local l=j:getContentSize().width
local m=400
i=math.ceil(l/m)
j:setDimensions(CCSizeMake(m,_labelHeight*i))
k:setVisible(false)
else
j:setString(lang("translate_1060")..g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
k:setString(g.databaseManager.affixReader:getShowValue(b,c))
end
local n=Layout:create()
n:setSize(CCSizeMake(200,30))
n.num=i
if f then
n:setSize(CCSizeMake(j:getDimensions().width,j:getDimensions().height))
n.num=i
end
n:addNode(j)
k:setPositionX(140)
n:addNode(k)
return n
end
S[8300]=function(a,b,c)
local d=b.red_get_attr_Map
local e=b.red_get_attr_allMap
local f=b.gold_get_attr_Map
local g=b.gold_get_attr_allMap
local h=b.darkGold_get_attr_Map or{}
local i=b.darkGold_get_attr_allMap or{}
local j=b.purpleGold_get_attr_Map or{}
local k=b.purpleGold_get_attr_allMap or{}
local l=b.colorGold_get_attr_Map or{}
local m=b.colorGold_get_attr_allMap or{}
local n=b.trayGold_get_attr_Map or{}
local o=b.trayGold_get_attr_allMap or{}
local p=b.redGiftAttrMap
local q=b.goldGiftAttrMap
local r=b.darkGoldGiftAttrMap or{}
local s=b.purpleGoldGiftAttrMap or{}
local t=b.purpleGoldGiftAllAttrMap or{}
local u=b.colorGoldGiftAttrMap or{}
local v=b.colorGoldGiftAllAttrMap or{}
local w=b.trayGoldGiftAttrMap or{}
local x=b.trayGoldGiftAllAttrMap or{}
local y=(d[c]or 0)+(e[c]or 0)+(f[c]or 0)
+(g[c]or 0)+(p[c]or 0)+(q[c]or 0)
+(h[c]or 0)+(i[c]or 0)+(r[c]or 0)
+(j[c]or 0)+(k[c]or 0)+(s[c]or 0)+(t[c]or 0)
+(l[c]or 0)+(m[c]or 0)+(u[c]or 0)+(v[c]or 0)
+(n[c]or 0)+(o[c]or 0)+(w[c]or 0)+(x[c]or 0)
return y
end
S[8301]=function(a,b,c)
local d,e,f=b:getProgressExp()
local h=f-e
local i=0
local j=0
local k={}
for l=1,3 do
local m=a.progressItemList[l]
local n=g.mainData.bagData:getNumByTempId(m)
local o=ItemFactory:getRecord(m)
local p=o["enhance_provide_exp"]*n
k[l]=p
j=j+p
if j>=h then
i=l
break
end
end
local q=h
local r=0
if i~=0 then
for s=1,i-1 do
q=q-k[s]
end
r=math.ceil(q/(ItemFactory:getRecord(a.progressItemList[i])["enhance_provide_exp"]))
else
i=3
r=g.mainData.bagData:getNumByTempId(a.progressItemList[3])
end
local t={}
for u=1,i-1 do
local v=a.progressItemList[u]
local w=g.mainData.bagData:getItemByTempId(v)
for x,y in ipairs(w)do
table.insert(t,{y.id,y.num})
end
end
local z=a.progressItemList[i]
local A=g.mainData.bagData:getItemByTempId(z)
local B=r
for C,D in ipairs(A)do
B=B-D.num
if B<=0 then
table.insert(t,{D.id,B+D.num})
break
end
table.insert(t,{D.id,D.num})
end
g.network:sendMsg(g.netConst.CS_GOD_ANIMAL_PROGRESS,function(c,d)a:onProgress(c,d,b)end,{b.id,t})
end
S[8302]=function(a)
a.ranklistPanel=g.baseJsonUI:new("UI_rankList")
a:addWidget(a.ranklistPanel)
a.ranklistPanel:addEvent(a:_createTabEvent())
a.ranklistPanel:addTouchBeginSoundMap(a:_createTabSound())
a._panel_normal_row=a.ranklistPanel:getUIByName("Panel_normal")
a._panel_rebelreward_row=a.ranklistPanel:getUIByName("Panel_reward")
a._panel_normal_row:setVisible(false)
a._panel_rebelreward_row:setVisible(false)
local b=a.ranklistPanel:getUIByName("ListView_leftMeau")
a.tabList=ListViewWithBaseCellAdapter:new()
a.tabList:regUI(b,SuperMapRanklistTabCell,160)
a.tabList:resetData({1,2})
local c=a.ranklistPanel:getUIByName("ListView_rankList")
a.contentList=ListViewWithBaseCellAdapter:new()
a.contentList:regUI(c,SuperMapRankCell,110,10)
a._panel_myrank=a.ranklistPanel:getUIByName("Panel_myRank")
if g.ranklistConst.TOP_KING==a.proxy.tabType then
a._panel_myrank=a.ranklistPanel:getUIByName("Panel_topKing")
end
a._img_bg_icon=a.ranklistPanel:getUIByName("Image_icon")
a._lb_hero_level=a.ranklistPanel:getUIByName("Label_level")
a._lb_hero_name=a.ranklistPanel:getUIByName("Label_name")
a._panel_hero=a.ranklistPanel:getUIByName("Panel_hero")
local d=a.ranklistPanel:getUIByName("Panel_fightNum")
local e=0
a._lb_force=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,e)
d:addChild(a._lb_force)
a._lb_force:setPosition(ccp(0,0))
a._img_bg_icon:setVisible(false)
g.util.addLabelStroke(a._lb_hero_level)
g.util.addLabelStroke(a._lb_hero_name)
a._lb_left_praise=a.ranklistPanel:getUIByName("Label_limit_number")
a._lb_left_praise:setText("")
a._listview=c
a._list_send_server={}
a:refreshrankTabIndex()
a:updateContent()
end
S[8303]=function(a)if a.arm:isGoldMax()then a.panel_item1:setVisible(false)a.panel_item2:setVisible(false)a._lb_copper:setVisible(false)a._img_copper:setVisible(false)return end local b=a.arm.dbItem.gold_cost local c,d=a:getGoldRankMax()local e=a.arm.gold_rank*d+a.select_level if b and b[e]then local f=a.arm.dbItem.gold_cost_num local h=1 for i,j in ipairs(b[e])do local k=f[e][i]if k>0 then a["panel_item"..h]:setVisible(true)a["slot_item"..h]:addContent(j)local l=g.mainData.bagData:getMetiralNumByTempId(j)local m=ccc3(0xce,0xba,0xad)if l<k then m=ccc3(0xdc,0x37,0x37)end a["label_num"..h]:setText(string.format("%s/%s",l,k))a["label_num"..h]:setColor(m)a["panel_item"..h]:setVisible(true)h=h+1 end end for n=h,2 do a["panel_item"..n]:setVisible(false)end else a.panel_item1:setVisible(false)a.panel_item2:setVisible(false)end local o=a.arm.dbItem.gold_cost_coin_num if o and o>0 then a._img_copper:setVisible(true)a._lb_copper:setVisible(true)a._lb_copper:setText(o)else a._img_copper:setVisible(false)a._lb_copper:setVisible(false)end if a.can_up_gold then if a.select_level>a.arm.gold_level+1 then a._btn_gold:setVisible(false)else a._btn_gold:setVisible(true)end end end
S[8304]=function(a)
a._lines=0
local b=a:_groupLine1Tips()
local c=a:_groupLine2Tips()
local d=a:_groupLine3Tips()
local e=function(b,c)
if c then
local d=a._lblContainer
local e=g.richTextUtil
local f,h=e:hypertextToTable(b)
h=h or{}
if h.fontSize==nil then h.fontSize=20 end
if h.color==nil then h.color=ccc3(0xff,0xff,0xff)end
local i=e:createRichTextFromTable(f,CCSize(300,20),h)
i:setAnchorPoint(ccp(0,1))
d:addChild(i)
return i
end
local j=Label:create()
j:setText(b)
j:setFontSize(20)
j:setAnchorPoint(ccp(0,1))
j:setColor(ccc3(0xff,0xff,0xff))
a._lblContainer:addChild(j)
return j
end
local function f(a)
if a and a:getParent()then
a:removeFromParentAndCleanup(true)
end
a=nil
end
if a._lastStr1~=b then
if not a._item1 then
a._item1=e(b)
end
a._item1:setText(b)
a._lastStr1=b
end
if c~=""then
if a._lastStr2~=c then
if not a._item2 then
a._item2=e(c)
a._item2:setPositionY(-25)
end
a._item2:setText(c)
a._lastStr2=c
end
else
f(a._item2)
end
if d~=""then
if a._lastStr3~=d then
f(a._item3)
a._item3=e(d,true)
a._lastStr3=d
a._item3:setPositionY(-(a._lines-1)*25)
end
else
f(a._item3)
end
end
S[8305]=function(a,b)a._cur_click_tag=a._cur_click_tag+1 local c=b.data local d=c.arm local e={}for f,h in pairs(a._lst_exp_info)do e[f]=h end local i=0 local j local k=true if a._add_level then i=a._add_level else local l=a._cur_level i=c.level-l end local m=true if i and i>0 then j=a._arm:getProgressAdd(i)m=false else if e then local n=e[2]local o,p,q=d:getProgressExp()local r=p-n local s=string.format("%s + %d",lang"exp",r)j={}j[1]=s end end if k then a._is_play_effect=true if a.armExtMainPanel then local t=a._cur_click_tag local u=function(b)local c=function()a.armExtMainPanel:setIsPlayEffect()end a.armExtMainPanel:playShowGiftAndMaster(i,b,a._cur_click_tag,c)end local v=function(b)a.armExtMainPanel:playAdvanceSucessEffect(i,j,u,b,m)end local w=function()a.armExtMainPanel:playAdvanceEffect(v,t)AudioEngine.playEffectByID(g.soundConst.SOUND_HERO_LV_UP)a._is_play_effect=nil end a.armExtMainPanel:setIsPlayEffect(true)local x=c.consume if x and not a._add_level then a:playAdvanceCostFlyEffect(x,w)else w()end a.armExtMainPanel:setIsPlayEffect(false)end end a:setArm(d)if not a._add_level and i>0 then a:playProgressEffect(e)end a._is_play_effect=nil a._lst_send_success=true a._bag_is_update=true a:showMultiClickTip()a:playMaterialEffect()a._proxy:setIsArmUpdate(true)end
S[8306]=function(a,b)
a._container:removeAllChildrenWithCleanup(true)
local c=0
local d=105
local e=100
local f=22
local h=15
local i=b["com_atk"]
local j=b["angry_atk"]
if(a.heroInfo)then
i=a.heroInfo:getCommonSkill()
j=a.heroInfo:getAngrySkill()
end
local k=0.6
local l=ImageView:create()
l:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_frame"))
a._container:addChild(l)
l:setScale(k)
local m=l:getSize()
skill_icon=BaseSkillIcon:new()
skill_icon:setSkillId(j)
l:addChild(skill_icon)
local n=g.databaseManager.skillReader:getRowById(j)
local o=n.name
if(a.heroInfo)then
o=string.format("[%s] LV.%s",o,a.heroInfo:getSkillLevel(n["id"]))
end
local p=a:getSkillDes(n)
local q=string.format("<tp=1,c=bfa275,fs=22,><>%s %s@|",o,p)
local r,s=g.richTextUtil:hypertextToTable(q)
a._desclabel=g.richTextUtil:createRichTextFromTable(r,CCSize(a._container:getSize().width-e-h,0),s)
a._desclabel:setAnchorPoint(ccp(0,0))
a._container:addChild(a._desclabel)
c=c+a._desclabel:getTextHeight()+10
a._desclabel:setPosition(ccp(e,c))
l:setPositionX(50)
l:setPositionY(c-m.height*k*0.5)
c=c+10
a.titlePanel:setPositionY(c)
local t=10
a:setSize(CCSize(a.panel:getSize().width,c+a.titlePanel:getSize().height+t))
end
S[8307]=function(a,b)
local c={}
local d=0
local e={}
for f,h in pairs(b)do
local i=h.reinforce_level-1
local j=h.dbItem.progress_copper_cost
for k,l in ipairs(j)do
if i>=k then
d=d+l
end
end
local m=h.dbItem.progress_item_cost
local n=h.dbItem.progress_item_cost_number
for o,p in ipairs(m)do
if i>=o then
if type(p)=="table"then
for q,r in ipairs(p)do
if e[r]then
e[r]=e[r]+n[o][q]
else
e[r]=n[o][q]
end
end
else
if e[p]then
e[p]=e[p]+n[o]
else
e[p]=n[o]
end
end
end
end
local s=h.progress_level
local t=s
local u=h.dbItem.yanghun_cost
local v=h.dbItem.yanghun_costnum
for w,x in ipairs(u)do
if t>=w then
if type(x)=="table"then
for y,z in ipairs(x)do
if e[z]then
e[z]=e[z]+v[w][y]
else
e[z]=v[w][y]
end
end
else
if e[x]then
e[x]=e[x]+v[w]
else
e[x]=v[w]
end
end
end
end
end
for A,B in pairs(e)do
table.insert(c,{g.priceTypeConst.ITEM,A,B})
end
if d>0 then
table.insert(c,{g.priceTypeConst.COPPER,0,d})
end
return d,c
end
S[8308]=function(a,b,c)
local d=a.godAnimalData
if not b then
if not a["protection"]then
a["protection"]={}
end
if a["protection_godanimal"]then
for e,f in pairs(a["protection_godanimal"])do
a["protection"][e]=0
end
end
if c==1 then
a["protection_godanimal"]={}
a["protection_unionMap"]={}
else
if d and d[c]then
local h=d[c]:getPrototypeTid()
local i=false
for j,k in pairs(a["protection_godanimal"])do
if h==k:getPrototypeTid()then
i=true
break
end
end
if not i then
a["protection_unionMap"][h]=false
end
end
end
a:setAttrProtectionCalculateFlag()
else
if d and d[c]then
local l=d[c]:getPrototypeTid()
local m=false
for n,o in pairs(a["protection_godanimal"])do
if l==o:getPrototypeTid()then
m=true
break
end
end
if not m then
a["protection_unionMap"][l]=false
end
end
a["protection_unionMap"][b:getPrototypeTid()]=true
end
a.godAnimalData[c]=b
local p,q=a:getHaveDownProtecionChange(d,b,c)
if p then
for r,s in pairs(q)do
local t=a["protection_godanimal"][s]
a["protection_unionMap"][t:getPrototypeTid()]=false
a["protection"][s]=0
a["protection_godanimal"][s]=nil
end
for u,v in pairs(a.godAnimalData)do
v.unionInfo:updateUnionState()
v:_calculateUnionAttr()
end
a:setAttrProtectionCalculateFlag()
end
a.rpNode_godAnimal:clearState()
g.mainData.heroFormationData:getMoraleCalculateData():setDirty()
g.mainData.heroFormationData:getMoraleCalculateData():setRedDirty()
return p
end
S[8309]=function(a)
local function b(a,b)
a:setPosition(ccp(POS_CONST.x-POS_CONST.diff*b,POS_CONST.y))
end
local c=1
local d=a._growUpBtn
local e=nil
local f=1
if d then
if d:isBtnShow()then
b(d,c)
c=c+1
if copyProxy:getCopyPanelBtnStatus(f)==false then
a:_flyToFixPos(d)
end
copyProxy:setCopyPanelBtnStatus(f,true)
else
d:stopAllActions()
copyProxy:setCopyPanelBtnStatus(f,false)
end
end
d=a._panjunBgImg
f=2
if d:isVisible()then
b(d,c)
c=c+1
if copyProxy:getCopyPanelBtnStatus(f)==false then
a:_flyToFixPos(d)
end
copyProxy:setCopyPanelBtnStatus(f,true)
else
d:stopAllActions()
copyProxy:setCopyPanelBtnStatus(f,false)
end
d=a._jiaofeiBgImg
f=3
if d:isVisible()then
b(d,c)
c=c+1
if copyProxy:getCopyPanelBtnStatus(f)==false then
a:_flyToFixPos(d)
end
copyProxy:setCopyPanelBtnStatus(f,true)
else
d:stopAllActions()
copyProxy:setCopyPanelBtnStatus(f,false)
end
d=a._bossBgImg
f=4
if d:isVisible()then
b(d,c)
c=c+1
if copyProxy:getCopyPanelBtnStatus(f)==false then
a:_flyToFixPos(d)
end
copyProxy:setCopyPanelBtnStatus(f,true)
else
d:stopAllActions()
copyProxy:setCopyPanelBtnStatus(f,false)
end
d=a._steryShopBtn
f=5
if d then
if d:isBtnShow()then
b(d,c)
c=c+1
if copyProxy:getCopyPanelBtnStatus(f)==false then
a:_flyToFixPos(d)
end
copyProxy:setCopyPanelBtnStatus(f,true)
else
d:stopAllActions()
copyProxy:setCopyPanelBtnStatus(f,false)
end
end
end
S[8310]=function(a,b)
local c=0
local d={}
local e={}
for f,h in pairs(b)do
local i=h.evolve_level
local j=h.record.progress_id
for k=1,i do
local l=g.databaseManager.heroProgressReader:getRowById(j[k])
local m=l.progress_item_cost
local n=l.progress_copper_cost
if d[m[1][1]]==nil then
d[m[1][1]]=m[1][2]
else
d[m[1][1]]=d[m[1][1]]+m[1][2]
end
if m[2]then
if d[m[2][1]]==nil then
d[m[2][1]]=m[2][2]
else
d[m[2][1]]=d[m[2][1]]+m[2][2]
end
end
c=c+n
local o=l.progress_hero_cost
if#o>0 then
if e[o[1][1]]==nil then
e[o[1][1]]=o[1][2]
else
e[o[1][1]]=e[o[1][1]]+o[1][2]
end
end
if l.progress_new_item_id and#l.progress_new_item_id>0 then
local p=l.progress_new_item_id
if d[p[1][1]]==nil then
d[p[1][1]]=p[1][2]
else
d[p[1][1]]=d[p[1][1]]+p[1][2]
end
end
end
end
return c,d,e
end
S[8311]=function(a,b)
a.AtkData=a.proxy:getBattleLogUserDataByUid(b.AtkUid)
a.DefData=a.proxy:getBattleLogUserDataByUid(b.DefUid)
local c=string.format(".s%s",a.AtkData.ServerId%10000)
local d=string.format(".s%s",a.DefData.ServerId%10000)
a.Label_name1:setText(string.format("%s%s",a.AtkData.RoleName,c))
a.Label_name2:setText(string.format("%s%s",a.DefData.RoleName,d))
a.Label_type1:setText(a:getAttackerOrDefenderByType(1))
a.Label_type2:setText(a:getAttackerOrDefenderByType(0))
a.Label_num1:setText(g.util.dealNumToWanStr(a.AtkData.Power))
a.Label_num2:setText(g.util.dealNumToWanStr(a.DefData.Power))
local e,f=1,0
if b.IsAtkWin==0 then
e,f=0,1
end
a.Image_type1:loadTexture(a:getVictoryOrDefeatByType(e))
a.Image_type2:loadTexture(a:getVictoryOrDefeatByType(f))
a.Label_name1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.AtkData.Quality)))
a.Label_name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.DefData.Quality)))
local h={}
h["utid"]=a.AtkData.UtID
h["quality"]=a.AtkData.Quality
h["dress_id"]=a.AtkData.DressID
h["title_id"]=a.AtkData.TitleID
a:setHeadImage(a.headImage1,a.Image_iconBg1,h)
local i={}
i["utid"]=a.DefData.UtID
i["quality"]=a.DefData.Quality
i["dress_id"]=a.DefData.DressID
i["title_id"]=a.DefData.TitleID
a:setHeadImage(a.headImage2,a.Image_iconBg2,i)
end
S[8312]=function(a,b,c)
a._container:removeAllChildrenWithCleanup(true)
local d=0
local e=90
for f=#b["hero_destiny_gift"],1,-1 do
local h=b["hero_destiny_gift"][f]
local i,j=h[1],h[2]
local k=nil
local l=nil
if i<=c then
k=ccc3(g.colorConst.getRGB(g.colorConst.color_52f91e))
l="52f91e"
else
k=ccc3(0xec,0xd7,0xb7)
l="ecd7b7"
end
local m=g.databaseManager.herogiftReader:getRowById(j)
local n=Label:create()
n:setColor(k)
n:setFontSize(22)
n:setAnchorPoint(ccp(0,1))
n:setPositionX(15)
a._container:addChild(n)
n:setText(m.name)
local o=m.des or lang("no_introduction")
local p=string.format("<tp=1,c=%s,fs=22,>%s@|",l,o)
if i>c then
local q=string.format(lang("hero_star_gift_open_tip"),i)
p=string.format("<tp=1,c=ffc85c,fs=22,>(%s)@|",q)..p
end
p="<>"..p
local r,s=g.richTextUtil:hypertextToTable(p)
a._descLbl=g.richTextUtil:createRichTextFromTable(r,CCSize(a._container:getSize().width-e,0),s)
a._descLbl:setAnchorPoint(ccp(0,0))
a._container:addChild(a._descLbl)
d=d+a._descLbl:getTextHeight()+5
n:setPositionY(d)
a._descLbl:setPosition(ccp(e,d))
end
d=d+3
a._panel_title:setPositionY(d)
local t=10
a:setSize(CCSize(a._panel:getSize().width,d+a._panel_title:getSize().height+t))
end
S[8313]=function(a,b)
a.select_index=b
local c=a.dress_data_list[a.select_index]
a.image_name_bg:setVisible(false)
a.image_name:setVisible(false)
a.panel_name:setVisible(false)
if(c["id"]==nil)then
a.label_name:setText(" ")
a.button_huoqu:setVisible(false)
a.panel_info:setVisible(false)
return
else
a.button_huoqu:setVisible(true)
end
a.label_name:setText(c["name"])
local d,e,f=g.qualityColourConst.getColourByQualityId(c["quality"])
a.label_name:setColor(ccc3(d,e,f))
a.image_name_bg:setVisible(true)
if c["id"]~=0 then
if(c.heroInfo["dress_name_art"])then
a.image_name_bg:setVisible(false)
a.image_name:setVisible(true)
a.image_name:loadTexture(string.format("gameImage/icon/%s.png",c.heroInfo["dress_name_art"]))
end
local h=c.heroInfo["dress_name_effect"]
if(h)then
a.image_name_bg:setVisible(false)
a.image_name:setVisible(false)
a.panel_name:setVisible(true)
g.assetManager:loadRes("common/"..h)
if a.armature_name~=nil then
a.armature_name:removeFromParentAndCleanup(true)
a.armature_name=nil
end
a.armature_name=UIEffectUtil:playArmature(h,nil,ccp(0,0),0,a.panel_name)
end
end
local i=""
if(not c["is_have"])then
i=lang("ui_675")
elseif(a.heroInfo["dress_id"]==c["id"])then
i=lang("arm_34")
else
i=lang("ui_205")
end
a.button_huoqu:setTitleText(i)
if c.id==0 then
a.panel_info:setVisible(false)
return
end
a.panel_info:setVisible(true)
a:setIntroduction(c)
a:setAttr(c)
end
S[8314]=function(a)
a.panel=g.baseJsonUI:new("UI_crossServer_robGrain_group_cell1")
a:addChild(a.panel)
a.lb_passengerNum=a.panel:getUIByName("Label_rob_des")
a.btn_carriage=a.panel:getUIByName("Button_carriage")
a.img_carriage=a.panel:getUIByName("Image_carriage")
a.lv_passenger=a.panel:getUIByName("ListView_avatarShow")
a._listViewPassenger=ListViewWithBaseCellAdapter:new()
a._listViewPassenger:regUI(a.lv_passenger,nil,SIZE[CELL_SIZE_HEAD_PASSENGER],5,2,SIZE[CELL_SIZE_HEAD_PASSENGER])
a._listViewPassenger:regCellCreater(function()
local b=a:createHeadIconCell(false)
return b
end,a)
a.img_leaderRewardBg=a.panel:getUIByName("Image_chetouBg")
a.lv_rewardViewLeader=a.panel:getUIByName("ListView_chetou")
a._listViewRewardTab[LEADER]=ListViewWithBaseCellAdapter:new()
a._listViewRewardTab[LEADER]:regUI(a.lv_rewardViewLeader,nil,SIZE[CELL_SIZE_REWARD],5,3,SIZE[CELL_SIZE_REWARD],5)
a._listViewRewardTab[LEADER]:regCellCreater(function()
local b=a:createRewardCell(LEADER)
return b
end,a)
a.img_carriageRewardBg=a.panel:getUIByName("Image_chexiangBg")
a.lv_rewardViewPassenger=a.panel:getUIByName("ListView_rewardShow")
a._listViewRewardTab[PASSENGER]=ListViewWithBaseCellAdapter:new()
a._listViewRewardTab[PASSENGER]:regUI(a.lv_rewardViewPassenger,nil,SIZE[CELL_SIZE_REWARD],5,2,SIZE[CELL_SIZE_REWARD],5)
a._listViewRewardTab[PASSENGER]:regCellCreater(function()
local b=a:createRewardCell(PASSENGER)
return b
end,a)
a:regBtnTouchEvent("Button_carriage",function()
if not a._isLeader then
local b=a._dataClass._curTempNewCartType
local c=a._dataClass._tempNewCartInfo[b]
a._proxy:getInviteListRequest(2,c.id,c.cart_tid,a._carriageIndex)
else
g.alertSuspend:showAlert(lang("translate_3938"))
end
end)
end
S[8315]=function(a,b)
local c={}
local d={}
local e,f={},{}
for h,i in pairs(b)do
if i.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_RED then
e[h]=i
else
f[h]=i
end
end
local j,k=a:rebornTreasureGetReward(f)
for l,m in pairs(k)do
if m>0 then
c[l]=m
end
end
if true then
for n,o in pairs(e)do
if o.star_level>0 then
local p=o.star_level
local q=o.dbItem.star_cost
local r=o.dbItem.star_cost_num
local s=o.dbItem.star_cost_coin
for t=1,p do
local u=q[t]
if c[u]==nil then
c[u]=r[t]
else
c[u]=c[u]+r[t]
end
j=j+s[t]
end
end
if o.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_RED then
local v
if o.to_red_tid then
v=g.itemFactory:getRecord(o.to_red_tid)
else
v=g.itemFactory:getRecord(o.dbItem.orange_arm_id)
end
for w,x in ipairs(v["red_cost"])do
if c[x[1]]==nil then
c[x[1]]=x[2]
else
c[x[1]]=c[x[1]]+x[2]
end
end
j=j+v.red_cost_coin
c[v["id"]]=1
end
end
end
for y,z in pairs(c)do
table.insert(d,{g.priceTypeConst.ITEM,y,z})
end
if j>0 then
table.insert(d,{g.priceTypeConst.COPPER,0,j})
end
return d,j
end
S[8316]=function(a)
a.ranklistPanel=g.baseJsonUI:new("UI_clanContend_rankList")
a:addWidget(a.ranklistPanel)
a.ranklistPanel:addEvent(a:_createTabEvent())
a.ranklistPanel:addTouchBeginSoundMap(a:_createTabSound())
a._panel_normal_row=a.ranklistPanel:getUIByName("Panel_normal")
a._panel_rebelreward_row=a.ranklistPanel:getUIByName("Panel_reward")
a._panel_normal_row:setVisible(false)
a._panel_rebelreward_row:setVisible(false)
local b=a.ranklistPanel:getUIByName("ListView_leftMeau")
a.tabList=ListViewWithBaseCellAdapter:new()
a.tabList:regUI(b,SuperMapRanklistTabCell,160)
a.tabList:resetData({1,2,3})
local c=a.ranklistPanel:getUIByName("ListView_rankList")
a.contentList=ListViewWithBaseCellAdapter:new()
a.contentList:regUI(c,SuperMapRankCell,110,10)
a._panel_myrank=a.ranklistPanel:getUIByName("Panel_myRank")
if g.ranklistConst.TOP_KING==a.proxy.tabType then
a._panel_myrank=a.ranklistPanel:getUIByName("Panel_topKing")
end
a._img_bg_icon=a.ranklistPanel:getUIByName("Image_icon")
a._lb_hero_level=a.ranklistPanel:getUIByName("Label_level")
a._lb_hero_name=a.ranklistPanel:getUIByName("Label_name")
a._panel_hero=a.ranklistPanel:getUIByName("Panel_hero")
a._lb_des=a.ranklistPanel:getUIByName("Label_des")
local d=a.ranklistPanel:getUIByName("Panel_fightNum")
local e=0
a._lb_force=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,e)
d:addChild(a._lb_force)
a._lb_force:setPosition(ccp(0,0))
a._img_bg_icon:setVisible(false)
g.util.addLabelStroke(a._lb_hero_level)
g.util.addLabelStroke(a._lb_hero_name)
a._lb_left_praise=a.ranklistPanel:getUIByName("Label_limit_number")
a._lb_left_praise:setText("")
a._listview=c
a._list_send_server={}
a:refreshrankTabIndex()
a:updateContent()
end
S[8317]=function(a,b)a:createCellAttrs()if false and b then local c,d,e=a:getHistoryExpInfo()local f,h,i=a.item:getReinforceExp()local j=a:getProgressExpMap(c,f)local k={lv=c,exp=d,total_exp=e}local l={lv=f,exp=h,total_exp=i}a.progressBarAdapter:play(k,l,j)a.label_exp:setText(string.format("%s/%s",h,i))a:setHistoryExpInfo()else local m,n,o=a.item:getReinforceExp()a:setHistoryExpInfo()a.label_level:setText(m)a.label_exp:setText(string.format("%s/%s",n,o))a.bar:setPercent(n/o*100)a.imgBarEdge:setPositionX(n/o*256)end local p if not a.item:isReinforceLimit()then p=a.item:getReinforceAdd(1)else a.label_exp:setText(lang"ui_4147")end for q,r in ipairs(a.item.dbItem.base_ids)do local s=a.cell_attrs["cell"..q].lb_attrName local t=a.cell_attrs["cell"..q].lb_attr local u=a.cell_attrs["cell"..q].lb_attrAdd a.cell_attrs["cell"..q].img_point:setVisible(false)local v=g.databaseManager.affixReader:getName(r[1])s:setText(string.format("%s:",lang"translate_1060"..v))for w,x in pairs(a.item.attrMapShow)do if x[1]==r[1]then t:setText(x[2])end end if p then u:setText(string.format("+%s",p[q][2]))else u:setText" "end end end
S[8318]=function(a,b,c)
local d=b["dbItem"]["darkGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_2536"))
end
return false
end
if b:isDarkGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_2537"))
end
return false
end
local e=g.mainData.userdata.currentConfig["pet_darkGold_limit"]
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2538")))
end
return false
end
if(b.reinforce_level<e)then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2539"),e))
end
return false
end
local f=b.darkGold_level_attr_index+1
local h=b.dbItem.darkGold_cost_coin
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,h or 0,c)then
return false
end
local i=b.dbItem
local j=i.darkGold_cost_item1
local k=i.darkGold_cost_num1
local l=i.darkGold_cost_item2
local m=i.darkGold_cost_num2
if j then
local n=j
local o=k[f]
if o>g.mainData.bagData:getNumByTempId(n)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=n})
end
return false
end
end
local p=g.mainData.userdata.currentConfig["pet_darkGold_number"][2]
if next(l)and f%p==0 then
local q=l[b.darkGold_rank+1]
local r=m[b.darkGold_rank+1]
if r>require("game.modules.pet.PetProxy"):ins():getPetItemMaterialNum(q,b)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=q})
end
return false
end
end
return true
end
S[8319]=function(a)
a.panel=g.baseJsonUI:new("UI_Shop_Buy")
a.label_title=a.panel:getUIByName("Label_title")
a.label_name=a.panel:getUIByName("Label_name")
a.label_ownNum=a.panel:getUIByName("Label_ownNum")
a.label_num=a.panel:getUIByName("Label_num")
a.image_icon=a.panel:getUIByName("Image_icon")
a.label_today=a.panel:getUIByName("Label_todayNum")
a.Button_reduce=a.panel:getUIByName("Button_reduce")
a.Button_reduce10=a.panel:getUIByName("Button_reduce10")
a.Button_add=a.panel:getUIByName("Button_add")
a.Button_add10=a.panel:getUIByName("Button_add10")
a.img_gold=a.panel:getUIByName("Image_gold")
a.label_costNum=a.panel:getUIByName("Label_costNum")
a.bt_confirm=a.panel:getUIByName("Button_confirm")
a.bt_cancel=a.panel:getUIByName("Button_cancel")
a.bt_min=a.panel:getUIByName("Button_min")
a.bt_max=a.panel:getUIByName("Button_max")
a.bt_min:enableTitleStroke(ccc3(0x8e,0x40,0x1a),1,true)
a.bt_max:enableTitleStroke(ccc3(0x8e,0x40,0x1a),1,true)
g.util.addLabelStroke(a.label_name,ccc3(0,0,0))
g.util.addLabelStroke(a.label_title,ccc3(0x12,0x0b,0x06))
a._pageNavigator=PageNavigator:new()
a._pageNavigator:regUI(a.panel:getUIByName("Button_reduce"),a.panel:getUIByName("Button_add"),nil,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)
local b=function(b)
a:setPriceStatus(a.currentItem,b)
end
a._pageNavigator:addPageChangeCb(b)
a:setOutSideClose(true)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[8320]=function(a,b,c,d)
local e=c.flag
local f=g.mainData.userdata.currentConfig["brochure_gold_open"]
if(g.mainData.userdata.level<f)then
if(d)then
g.alertSuspend:showAlert(string.format(lang("translate_2220"),f[1]))
end
return false
end
local h,i=a:getIsCanUpgrade(b,e)
if h==false then
if(d)then
g.alertSuspend:showAlert(i)
end
return false
end
if e==1 then
local j=b["dbItem"]["red_open"]
if not j or j~=1 then
if(d)then
g.alertSuspend:showAlert(lang("translate_2221"))
end
return false
end
if b:isRedMax()then
if(d)then
g.alertSuspend:showAlert(lang("translate_2222"))
end
return false
end
else
local k=b["dbItem"]["gold_open"]
if not k or k~=1 then
if(d)then
g.alertSuspend:showAlert(lang("translate_2223"))
end
return false
end
if b:isGoldMax()then
if(d)then
g.alertSuspend:showAlert(lang("translate_2224"))
end
return false
end
end
if e<3 then
local l=c.cost_coin_num
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,l or 0,d)then
return false
end
local m=c.rank_index+c.level+1
local n=c.cost_item
if n and n[m]then
local o=c.cost_num
for p,q in ipairs(n[m])do
local r=o[m][p]
if r>0 then
if r>g.mainData.bagData:getNumByTempId(q)then
if d then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=q})
end
return false
end
end
end
end
return true
else
return false
end
end
S[8321]=function(a)a.panel=g.baseJsonUI:new"UI_heroDetail_herowash"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_cost=a.panel:getUIByName"Label_cost1"a.image_cost=a.panel:getUIByName"Image_cost1"a.image_attr1=a.panel:getUIByName"Image_attr1_name"a.image_attr2=a.panel:getUIByName"Image_attr2_name"a.panel_attr1=a.panel:getUIByName"Panel_attr1"a.panel_attr2=a.panel:getUIByName"Panel_attr2"a.panel_attr3=a.panel:getUIByName"Panel_attr3"a.label_explain=a.panel:getUIByName"Label_explain"a.button_cancel=a.panel:getUIByName"Button_cancel"a.button_wash=a.panel:getUIByName"Button_wash"a.button_replace=a.panel:getUIByName"Button_replace"a.image_bg_attrwash=a.panel:getUIByName"Image_bg_attrwash"a.button_lock=a.panel:getUIByName"Button_lock"a.label_desc1=a.panel:getUIByName"Label_desc1"a.img_cost2=a.panel:getUIByName"Image_cost2"a.label_cost2=a.panel:getUIByName"Label_cost2"a.btnWashNormal=a.panel:getUIByName"Button_hero_wash1"a.btnWashPro=a.panel:getUIByName"Button_hero_wash2"a.proWashItems=a.panel:getUIByName"Image_luckyReward_bg"a.label_goldTip=a.panel:getUIByName"Label_useGold_tips"a.img_cost_on1=a.panel:getUIByName"Image_attr_dian1"a.img_cost_on2=a.panel:getUIByName"Image_attr_dian2"a.box1=a.panel:getUIByName"Button_luckyReward1"a.box2=a.panel:getUIByName"Button_luckyReward2"a.lb_box1=a.panel:getUIByName"Label_luckyReward1"a.lb_box2=a.panel:getUIByName"Label_luckyReward2"a.bar=a.panel:getUIByName"ProgressBar_luckyValue"a.label_lucky=a.panel:getUIByName"Label_luckyValue_num"a.img_cost_on1:setVisible(true)a.img_cost_on2:setVisible(false)a._select_cost_type=COST_ITEM a.boxEffect1=Layout:create()a.box1:addChild(a.boxEffect1)a.boxEffect2=Layout:create()a.box2:addChild(a.boxEffect2)a:_initButtons()a:initAttrItem()a:initOneKeyIndex()end
S[8322]=function(a)
a.starPnl=a.panel:getUIByName("Panel_star")
a.starNextPnl=a.panel:getUIByName("Panel_starNext")
a.allFormationStarNum=a.panel:getUIByName("Label_formationStarNum")
a.starUpBtn=a.panel:getUIByName("Button_starUp")
a.suitNameLab=a.panel:getUIByName("Label_suit_name")
a.giftImg=a.panel:getUIByName("Image_giftUnlock")
a.giftName=a.panel:getUIByName("Label_giftName")
a.giftDes=a.panel:getUIByName("Label_giftDes")
a.starUpBtn:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.attrUI={}
a.costUI={}
for b=1,4 do
local c={}
c.bg=a.panel:getUIByName(string.format("Image_attr%d_bg",b))
c.attr=a.panel:getUIByName("Label_attr"..b)
c.attrNext=a.panel:getUIByName("Label_attrNext"..b)
c.name=a.panel:getUIByName("Label_attrName"..b)
table.insert(a.attrUI,c)
local d={}
d.frame=a.panel:getUIByName("Image_frame"..b)
d.plus=a.panel:getUIByName("Image_plus"..b)
d.num=a.panel:getUIByName("Label_num"..b)
icon=BaseItemIcon:new()
icon.lblIconNum:setVisible(false)
d.frame:addChild(icon)
d.icon=icon
table.insert(a.costUI,d)
end
a.star1=PetAdvanceStarView:new()
a.star2=PetAdvanceStarView:new()
a.star1:regUI(a.starPnl,-15,nil,-12,-15,30,30)
a.star2:regUI(a.starNextPnl,-15,nil,-12,-15,30,30)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[8323]=function(a)
if a._is_send then
return
end
local b=a.arm.formationPos
local c=nil
local d=nil
local e=nil
if b then
e=g.mainData.heroFormationData:getHeroInfo(b)
d=AttrCalculateUtil:getShowAttrMap(e)
end
local f=function()
a._is_send=false
local c=function()
if not a or tolua.isnull(a)then
return
end
if not b then
return
end
local c=g.mainData.heroFormationData:updateArmUnionState(b)
local f=FormationTipUtil:getHeroAttrChange(d,e)
local h=g.mainData.heroFormationData:getArmInfo(b)
local i,j,k=h:checkEnableArmMaster(a.arm.type)
local l,m,n=h:checkEnableTreasureMaster(a.arm.type)
local o={}
if i then
table.insert(o,{1,i})
table.insert(o,{2,j})
table.insert(o,{5,k})
end
if l then
table.insert(o,{3,l})
table.insert(o,{4,m})
table.insert(o,{6,n})
end
local p=nil
local q=a.arm["dbItem"]["suit_id"]
if q then
local r,s=a.arm:getCurSuit()
p={q,s}
end
g.tipsManager:showAttributeChangeTips({["union"]=c,["attr"]=f,["armMaster"]=o,
["suit"]=p,["gap"]=-50})
FormationTipUtil:showFcTip()
end
g.moduleManager.open(g.panelNameConst.armEvolveOkPanel,{arm=a.arm,id_before=a.id_before,callback=c})
end
if a.proxy:sendArmEvolve(a.arm,function()f()a:closeHandler()end)then
a._is_send=true
end
end
S[8324]=function(a)
if not a.arm["dbItem"]["upgrade_arm_id"]then
a._panel_cost:setVisible(false)
return
end
a._panel_cost:setVisible(true)
local b=a.arm["dbItem"]["upgrade_cost_item"]
local c=a.arm["dbItem"]["upgrade_cost_item_num"]
for d,e in ipairs(b)do
for f,h in ipairs(e)do
local i=c[d][f]
local j=g.itemFactory:getRecord(h)
local k=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,h,1,g.priceTypeConst.TYPE_4,false)
a["_lb_cost_name"..f]:setText(j["name"])
a["_panel_icon"..f]:addChild(k)
a["_icon_slot"..f]=k
local l=g.mainData.bagData:getNumByTempId(h)
if g.itemFactory:getItemTypeByTid(h)==g.itemConsts.ITEM_TYPE_ARM then
local m=g.mainData.bagData:getItemByTempId(h)
local n=0
for o,p in pairs(m)do
local q=p:isReinforced()
local r=p:isProgressed()
if not q and not r then
n=n+1
end
end
l=n
end
local s=l<i
a["_lb_cost_num"..f]:setText(string.format("%s/%s",l,i))
if(s)then
a["_lb_cost_num"..f]:setColor(ccc3(0xdc,0x37,0x37))
else
a["_lb_cost_num"..f]:setColor(ccc3(0xff,0xf8,0xd0))
end
end
end
a._lb_cost_num:setText(a.arm["dbItem"]["upgrade_cost_coin"])
local t=g.mainData.userdata.copper<a.arm["dbItem"]["upgrade_cost_coin"]
if(t)then
a._lb_cost_num:setColor(ccc3(0xdc,0x37,0x37))
else
a._lb_cost_num:setColor(ccc3(0xff,0xf8,0xd0))
end
end
S[8325]=function(a,b)
local c={}
local d={}
local e={}
for f,h in pairs(b)do
if h.tempItemType==g.itemConsts.ITEM_TYPE_GODARM_GEM then
table.insert(e,h)
else
table.insert(d,h)
end
end
local i,j,k=a:rebornGod(d)
local l={}
for m,n in ipairs(e)do
for o,p in ipairs(n.dbItem.refinery_reward)do
if p[1]==g.priceTypeConst.ITEM then
j[p[2]]=(j[p[2]]or 0)+p[3]*n.num
else
l[p[1]]=(l[p[1]]or 0)+p[3]*n.num
end
end
end
local q={}
for r,s in pairs(j)do
if g.itemFactory:getItemTypeByTid(r)==g.itemConsts.ITEM_TYPE_GOD then
q[r]=s
else
table.insert(c,{g.priceTypeConst.ITEM,r,s})
end
end
local t=a:refineryGodGetReward(q)
k=k+(t[g.priceTypeConst.COPPER]or 0)+(l[g.priceTypeConst.COPPER]or 0)
if k>0 then
table.insert(c,{g.priceTypeConst.COPPER,0,k})
end
local u=(t[g.priceTypeConst.GODARM_COIN]or 0)+(l[g.priceTypeConst.GODARM_COIN]or 0)
if u>0 then
table.insert(c,{g.priceTypeConst.GODARM_COIN,0,u})
end
for v,w in pairs(l)do
if v~=g.priceTypeConst.COPPER and v~=g.priceTypeConst.GODARM_COIN then
table.insert(c,{v,0,w})
end
end
return k,c
end
S[8326]=function(a,b,c)
local d=g.mainData.userdata.currentConfig
local e=d["pet_gold_limit"]
local f=d["pet_gold_limit2"]
if(g.mainData.userdata.level<e[1])then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2097"),e[1]))
end
return false
end
local h=b["dbItem"]["gold_open"]
if not h or h~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_2098"))
end
return false
end
if b:isGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_2099"))
end
return false
end
if b.reinforce_level<d["pet_gold_limit"][3]then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2100"),d["pet_gold_limit"][3]))
end
return false
end
local i
if b.gold_level==d["pet_gold_number"][2]-1 then
i=f[b.gold_rank+1]
else
if b.gold_rank==0 then
i=0
else
i=f[b.gold_rank]
end
end
if b.break_level<i then
return false
end
local j=b["dbItem"]["gold_cost_coin_num"]
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,j or 0,c)then
return false
end
local k=b.gold_level_attr_index+1
local l=b["dbItem"]["gold_cost"]
if l and l[k]then
local m=b["dbItem"]["gold_cost_num"]
for n,o in ipairs(l[k])do
local p=m[k][n]
if p>0 then
if p>g.mainData.bagData:getMetiralNumByTempId(o)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=o})
end
return false
end
end
end
end
return true
end
S[8327]=function(a,b)
local c=0
local d={}
local e={}
for f,g in pairs(b)do
if g.break_level>0 then
local h=g.dbItem.break_cost1
local i=g.dbItem.break_cost2
for j=1,g.break_level do
local k=h[j][1]
local l=h[j][2]
local m=i[j][1]
local n=i[j][2]
if d[k]==nil then
d[k]=l
else
d[k]=d[k]+l
end
if d[m]==nil then
d[m]=n
else
d[m]=d[m]+n
end
end
end
if g.progress_level>1 then
local o=g.progress_level
local p=g.dbItem.progress_use_item
local q=g.dbItem.progress_use_item_num
local r=g.dbItem.progress_use_copper
for s=1,o-1 do
for t,u in ipairs(p[s])do
if d[u]==nil then
d[u]=q[s][t]
else
d[u]=d[u]+q[s][t]
end
end
c=c+r[s]
end
end
for v,w in pairs(a:getPetExpReward(g.reinforce_exp))do
if w>0 then
if d[v]==nil then
d[v]=w
else
d[v]=d[v]+w
end
end
end
if d[g.templateId]==nil then
d[g.templateId]=1
else
d[g.templateId]=d[g.templateId]+1
end
if e[g.templateId]==nil then
e[g.templateId]=1
else
e[g.templateId]=e[g.templateId]+1
end
end
return c,d,e
end
S[8328]=function(a)
a.panel=g.baseJsonUI:new("UI_playerTitle_heroItem")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.profilePnl=a.panel:getUIByName("Panel_profile")
a.profileImg=a.panel:getUIByName("Image_profile")
a.profileLab=a.panel:getUIByName("Label_specialProfile")
a.armaturePnl=a.panel:getUIByName("Panel_armature")
a.nameLab=a.panel:getUIByName("Label_nameInfo")
a.equipAttrLab=a.panel:getUIByName("Label_equipAttr")
a.openAttrLab=a.panel:getUIByName("Label_openAttr")
a.equipShowBtn=a.panel:getUIByName("Button_equip_show")
a.equipAttrBtn=a.panel:getUIByName("Button_equip_attr")
g.util.addLabelStrokeHex(a.profileLab,"000000",1)
a.funcBtn={}
a.funcBtn[1]=a.panel:getUIByName("Button_goto")
a.funcBtn[2]=a.panel:getUIByName("Button_activate")
a.funcBtn[3]=a.panel:getUIByName("Panel_equip")
local b=UIEffectUtil:playArmature("chenghaojihuoTX",nil,ccp(0,0),0,a.funcBtn[2])
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
local function c(c,d)
if d==TOUCH_EVENT_BEGAN then
b:setScale(1.1)
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
elseif d==TOUCH_EVENT_ENDED then
b:setScale(1)
local e=function(...)
a:resetUI()
a:setData(a.data,a.index)
local b=Layout:create()
UIEffectUtil:playArmatureOnce("qianghuajinglianTX","jihuo",ccp(568,320),0,b)
g.alertSuspend:showWidgetAlert(b,1)
end
heroTitleProxy:activateTitle(a.data,e)
elseif d==TOUCH_EVENT_CANCELED then
b:setScale(1)
end
end
a.funcBtn[2]:addTouchEventListener(c)
end
S[8329]=function(a,b)
a.point=0
local c={}
for d,e in ipairs(b)do
table.insert(c,tonumber(e))
end
local f={}
local h={}
local i=g.databaseManager.heroDressBookReader
local j=i:getAllIds()
local k=g.databaseManager.heroStoryDressBookReader
local l=k:getAllIds()
local m
for n,o in ipairs(j)do
m=i:getRowById(o)
h[n]={id=o,isAct=false}
h[n].heroDress_tid=m.heroDress_tid
h[n].heroDress_multiple_id=m.heroDress_multiple_id
for p,q in ipairs(m.heroDress_tid)do
f[q]={bookId=o,isHave=false}
end
end
for r,s in ipairs(l)do
m=k:getRowById(s)
h[#j+r]={id=s,isAct=false}
h[#j+r].heroDress_tid=m.heroStory_dress_tid
h[#j+r].heroDress_multiple_id=m.heroStory_dress_group
h[#j+r].is_story=true
for t,u in ipairs(m.heroStory_dress_tid)do
f[u]={bookId=s,isHave=false}
end
end
for v,w in ipairs(c)do
if f[w]then
f[w].isHave=true
if g.databaseManager.heroDressBookReader:checkHasId(w)then
local x=g.databaseManager.heroDressBookReader:getRowById(w)
a.point=a.point+x.point
end
end
end
local y
for z,A in ipairs(h)do
y=true
for B,C in ipairs(A.heroDress_tid)do
if not f[C].isHave then
y=false
break
end
end
if y then
A.isAct=true
end
end
a._heroDressData=f
a._suitData=h
a:_calculateAttr()
a:updateGiftMap()
end
S[8330]=function(a,b,c)
a.record=g.databaseManager.skillPetReader:getRowById(b)
local d=ImageView:create()
d:ignoreContentAdaptWithSize(false)
d:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a.record["icon"]))
d:setSize(CCSize(80,80))
a.image_skill:addChild(d)
a.image_skill:loadTexture(string.format("gameImage/frame/frame_%s.png",a.record["quality"]))
d:setAnchorPoint(ccp(0.5,0.5))
local e=nil
if(c>0)then
e=ccc3(0x2f,0xf1,0x35)
else
e=ccc3(0xff,0xf8,0xd0)
d:setOpacity(150)
end
a.label_name:setColor(e)
a.label_des:setColor(e)
a.label_name2:setColor(e)
for f=1,4 do
a["label_attr"..f]:setColor(e)
end
a.label_name:setText(string.format("%s",a.record["name"]))
a.panel_attr:setVisible(#a.record["attri_ids"]>0)
a.label_des:setVisible(a.record["add_trigger_skill"]~=nil)
if(c==0)then
c=1
end
for h,i in ipairs(a.record["attri_ids"])do
local j=g.databaseManager.affixReader:getName(i[1])
local k=i[2]+a.record["level_attri_ids"][h][2]*(c-1)
k=g.databaseManager.affixReader:getShowValue(i[1],k)
a["label_attr"..h]:setText(string.format("%s:+%s",j,k))
end
if(a.record["add_trigger_skill"])then
local l=g.databaseManager.skillReader:getRowById(a.record["add_trigger_skill"])
local m=a:getSkillDes(l,c)
a.label_des:setText(m)
end
end
S[8331]=function(a)
a.panel=g.baseJsonUI:new("UI_godarm_grow_info")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.listView=a.panel:getUIByName("ListView_8")
a.panel_bigIcon=a.panel:getUIByName("Panel_shenbing_xianshi")
a.lb_name=a.panel:getUIByName("Label_7")
a._lb_quality=a.panel:getUIByName("Label_10")
a.tfd_upgrade_lv=a.panel:getUIByName("Label_23")
a.tfd_class=a.panel:getUIByName("Label_11")
a.tfd_pinzhi=a.panel:getUIByName("Label_12")
a.label_equip=a.panel:getUIByName("Label_9")
a.panel_red_gold_effect=a.panel:getUIByName("Panel_red_gold_effect")
a.darkGoldIcon=a.panel:getUIByName("Button_dark_gold")
a.darkGoldRed=a.panel:getUIByName("Image_dark_gold_red")
a.purpleGoldIcon=a.panel:getUIByName("Button_purple_gold")
a.purpleGoldRed=a.panel:getUIByName("Image_purple_gold_red")
a.colorGoldIcon=a.panel:getUIByName("Button_color_gold")
a.colorGoldRed=a.panel:getUIByName("Image_color_gold_red")
a.trayGoldIcon=a.panel:getUIByName("Button_tray_gold")
a.trayGoldRed=a.panel:getUIByName("Image_tray_gold_red")
a.gildGoldIcon=a.panel:getUIByName("Button_gildGold_gold")
a.gildGoldRed=a.panel:getUIByName("Image_gild_gold_red")
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
g.util.addLabelStroke(a.tfd_upgrade_lv,ccc3(0,0,0))
g.util.addLabelStroke(a._lb_quality,ccc3(0,0,0))
g.util.addLabelStroke(a.tfd_class,ccc3(0,0,0))
g.util.addLabelStroke(a.tfd_pinzhi,ccc3(0,0,0))
a.btn_change=a.panel:getUIByName("Button_genghuan")
a.btn_xiexia=a.panel:getUIByName("Button_xiexia")
a.red_change=a.panel:getUIByName("Image_redpoint1")
end
S[8332]=function(a)
local b=g.itemFactory:getRecord(a.arm.dbItem.after_purpleGold or a.arm.dbItem.id)
local c=b.purpleGoldsuit_skill_id
local d=b.purpleGoldsuit_base_id
local e=4
local f=g.databaseManager.suitReader:getRowById(c)
local h=f.lock_num
local i=g.baseJsonUI:new("UI_arm_purpleGold_skill")
a.listView:pushBackCustomItem(i)
for j,k in ipairs(h)do
for l,m in ipairs(f["super_herogift"..j])do
local n=ArmPurpleGoldSuitTipsSkillItem:new()
n:setData({record=g.databaseManager.herogiftReader:getRowById(m),suitNum=k,isActivated=false})
a.listView:pushBackCustomItem(n)
end
end
c=b.colorGoldsuit_skill_id
f=g.databaseManager.suitReader:getRowById(c)
h=f.lock_num
for o,p in ipairs(h)do
for q,r in ipairs(f["super_herogift"..o])do
local s=ArmColorGoldSuitTipsSkillItem:new()
s:setData({record=g.databaseManager.herogiftReader:getRowById(r),suitNum=p})
a.listView:pushBackCustomItem(s)
end
end
local t=g.databaseManager.suitReader:getRowById(d)
local u=t.lock_num
local v={}
for w,x in ipairs(u)do
v[x]={t["astAttr"..w],t["super_astAttr"..w]}
end
i=ArmPurpleGoldSuitTipsAttrItem:new()
i:setDataInfo(v,0,d)
a.listView:pushBackCustomItem(i)
d=b.colorGoldsuit_base_id
t=g.databaseManager.suitReader:getRowById(d)
u=t.lock_num
local y={}
for z,A in ipairs(u)do
y[A]={t["astAttr"..z],t["super_astAttr"..z]}
end
i=ArmColorGoldSuitTipsAttrItem:new()
i:setDataInfo(y,e,d)
a.listView:pushBackCustomItem(i)
end
S[8333]=function(a)
local b=g.itemFactory:getRecord(a.arm.dbItem.after_purpleGold or a.arm.dbItem.id)
local c=b.purpleGoldsuit_skill_id
local d=b.purpleGoldsuit_base_id
local e=4
local f=g.databaseManager.suitReader:getRowById(c)
local h=f.lock_num
local i=g.baseJsonUI:new("UI_arm_purpleGold_skill")
a.listView:pushBackCustomItem(i)
for j,k in ipairs(h)do
for l,m in ipairs(f["super_herogift"..j])do
local n=ArmPurpleGoldSuitTipsSkillItem:new()
n:setData({record=g.databaseManager.herogiftReader:getRowById(m),suitNum=k,isActivated=false})
a.listView:pushBackCustomItem(n)
end
end
c=b.trayGoldsuit_skill_id
f=g.databaseManager.suitReader:getRowById(c)
h=f.lock_num
for o,p in ipairs(h)do
for q,r in ipairs(f["super_herogift"..o])do
local s=ArmTrayGoldSuitTipsSkillItem:new()
s:setData({record=g.databaseManager.herogiftReader:getRowById(r),suitNum=p})
a.listView:pushBackCustomItem(s)
end
end
local t=g.databaseManager.suitReader:getRowById(d)
local u=t.lock_num
local v={}
for w,x in ipairs(u)do
v[x]={t["astAttr"..w],t["super_astAttr"..w]}
end
i=ArmPurpleGoldSuitTipsAttrItem:new()
i:setDataInfo(v,0,d)
a.listView:pushBackCustomItem(i)
d=b.trayGoldsuit_base_id
t=g.databaseManager.suitReader:getRowById(d)
u=t.lock_num
local y={}
for z,A in ipairs(u)do
y[A]={t["astAttr"..z],t["super_astAttr"..z]}
end
i=ArmTrayGoldSuitTipsAttrItem:new()
i:setDataInfo(y,e,d)
a.listView:pushBackCustomItem(i)
end
S[8334]=function(a,b,c)
local d=b["dbItem"]["gold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_1800"))
end
return false
end
if b:isGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_1801"))
end
return false
end
local e=g.mainData.userdata.currentConfig["jewel_gold_limit"]
if(g.mainData.userdata.level<e[1])then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_1802"),e[1]))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_RED then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_1803")))
end
return false
end
if(b.star_level and b.star_level<e[2])then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_1804"),e[2]))
end
return false
end
if(b.progress_level<e[3])then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_1881"),e[3]))
end
return false
end
local f=b["dbItem"]["gold_cost_coin_num"]
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f or 0,c)then
return false
end
local h=b.gold_level_attr_index+1
local i=b["dbItem"]["gold_cost"]
if i and i[h]then
local j=b["dbItem"]["gold_cost_num"]
for k,l in ipairs(i[h])do
local m=j[h][k]
if m>0 then
if m>g.mainData.bagData:getNumByTempId(l)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=l})
end
return false
end
end
end
end
return true
end
S[8335]=function(a)a.panel=g.baseJsonUI:new"UI_armAndTreasure_quickLevelupPanel"a:addWidget(a.panel)a.image_icon=a.panel:getUIByName"Image_icon"a.label_level1=a.panel:getUIByName"Label_level1"a.label_level2=a.panel:getUIByName"Label_level2"a.label_num1=a.panel:getUIByName"Label_num1"a.label_num2=a.panel:getUIByName"Label_num2"a.materialBg1=a.panel:getUIByName"Image_materialBg1"a.materialBg2=a.panel:getUIByName"Image_materialBg2"a.label_name=a.panel:getUIByName"Label_name"a.label_cost=a.panel:getUIByName"Label_cost"a.label_exp=a.panel:getUIByName"Label_exp"a.label_num=a.panel:getUIByName"Label_num"a.label_name:setText(a._arm.dbItem.name)local b=ccc3(g.qualityColourConst.getColourByQualityId(a._arm.dbItem.quality))a.label_name:setColor(b)a.label_level1:setText(a._arm.reinforce_level)a.label_level2:setText(a._arm.reinforce_level)a.label_cost:setText(0)a.label_exp:setText(0)a.label_num:setText(0)a.label_num1:setText(string.format("%s/%s",0,a.itemMax1))a.label_num2:setText(string.format("%s/%s",0,a.itemMax2))local c=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,a._arm.templateId,1,g.priceTypeConst.TYPE_5,false,nil,false)a.image_icon:addChild(c)local d=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,181001,1,g.priceTypeConst.TYPE_2,false,nil,false)a.materialBg1:addChild(d)local e=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,181002,1,g.priceTypeConst.TYPE_2,false,nil,false)a.materialBg2:addChild(e)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())end
S[8336]=function(a,b)
a.itemInfo=b
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_PET or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then
a.pet_view=PetArmatureView:new()
a:addChild(a.pet_view)
if(a.itemInfo["dbItem"]["lh_id"])then
a.pet_view:addLihui(a.itemInfo["dbItem"]["lh_id"])
else
a.pet_view:addArmature(a.itemInfo["dbItem"]["motion_id"])
end
a.pet_view:setPosition(ccp(0,-130))
return
end
local c=0.9
a:addDarkGoldArmEffectDownDown()
a:addTreasureEffectDown()
a:addAwakeEffectDown()
a:addBrochureEffectDown()
a:addGoldArmEffectDown()
if a.icon==nil then
a.icon=ImageView:create()
a.icon:loadTexture(a.itemInfo.large_pic)
a:addChild(a.icon)
a.icon:setScale(c)
end
if b.dbItem.offset and#b.dbItem.offset>0 then
a.icon:setPosition(ccp(b.dbItem.offset[1],b.dbItem.offset[2]))
end
a:setSize(a.icon:getSize())
if b.dbItem.effect_name or b.dbItem.big_effect_name then
if a.effectSprite==nil then
if b.dbItem.big_effect_name then
a:addEffect(b.dbItem.big_effect_name,a:getEffectPath())
else
a:addEffect(b.dbItem.effect_name[1],a:getEffectPath())
end
a.effectSprite:setPositionX(a.effectSprite:getPositionX()+5)
a.effectSprite:setScale(c)
if b.dbItem.offset and#b.dbItem.offset>0 then
a.effectSprite:setPosition(ccp(b.dbItem.offset[1],b.dbItem.offset[2]))
end
end
end
a:addBrochureEffect()
a:addTreasureEffectUp()
a:addBrochureEffectUp()
a:addAwakeEffectUp()
a:addGoldArmEffectUp()
end
S[8337]=function(a)a.panel=g.baseJsonUI:new"UI_armAndTreasure_strength_0"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())local b=a.panel:getUIByName"Label_level_name"b:setText(lang"advance_level"..":")local c=a.panel:getUIByName"Label_exp_name"c:setText(lang"exp"..":")a.panel:getUIByName"Label_cost_name":setText(lang"arm_cost_item_tip")a.panel:getUIByName"Label_jingyan1":setText(lang"exp")a.panel:getUIByName"Label_jingyan2":setText(lang"exp")a.panel:getUIByName"Label_jingyan3":setText(lang"exp")a.panel:getUIByName"Label_jingyan4":setText(lang"exp")local d=a.panel:getUIByName"Button_refine_one"d:setTitleText(string.format(lang"advance_multile_times",1))d:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)local e=a.panel:getUIByName"Button_refine_five"e:setTitleText(string.format(lang"advance_multile_times",a._multimes_times))e:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a._lb_level=a.panel:getUIByName"Label_level"a._lb_next_level=a.panel:getUIByName"Label_next_level"a._progress_bar=a.panel:getUIByName"ProgressBar_exp"a._lb_exp=a.panel:getUIByName"Label_exp"g.util.addLabelStroke(a._lb_exp,ccc3(0,0,0))a._progress_adapter=ProgressBarAdapter:new()local f={}f.label_level=a._lb_level f.bar=a._progress_bar f.label_per=a._lb_exp a._progress_adapter:regUI(f)a._img_blight=a.panel:getUIByName"Image_shanGuang"a._img_blight:setVisible(false)a._img_arrow=a.panel:getUIByName"Image_point"a._list_att_view=a.panel:getUIByName"ListView_att"a._list_att_adapter=ListViewWithBaseCellAdapter:new()a._list_att_adapter:regUI(a._list_att_view,ArmAttCell,45,5,1,200,0)a._img_gift=a.panel:getUIByName"Image_talent"a._lb_arm_gift=a.panel:getUIByName"Label_talent"end
S[8338]=function(a)
a.lb_myScore:setText(g.util.dealNumToWanStr(a._dataClass._myScore))
local b
if a._curPage==1 then
b=a._dataClass._myRank
elseif a._curPage==2 then
b=a._dataClass._myRankInLegion
else
b=a._dataClass._myLegionRank
end
if tonumber(b)<1 then
a.lb_myRank:setText(lang("armRecuit_9"))
a.lb_myLegionRank:setText(lang("armRecuit_9"))
else
a.lb_myRank:setText(b)
a.lb_myLegionRank:setText(b)
end
a.lb_myRankTitle:setVisible(a._curPage~=3)
a.lb_myRank:setVisible(a._curPage~=3)
a.lb_myLegionRankTitle:setVisible(a._curPage==3)
a.lb_myLegionRank:setVisible(a._curPage==3)
local c=a._dataClass._myLegionScore
local d=a._dataClass._enemyLegionScore or 0
local e=c+d
local f=0
if e==0 or c==d then
f=50
a.progressBar_score:setPercent(f)
a.img_light:setPositionX(0)
a.lb_percentMy:setText("50%")
a.lb_percentEnemy:setText("50%")
else
if c>d then
f=math.min(100,math.ceil(100*c/e))
else
f=math.min(100,math.floor(100*c/e))
end
a.progressBar_score:setPercent(math.max(f,2))
local h=math.min(-255+(f/100)*510,255)
a.img_light:setPositionX(h)
a.lb_percentMy:setText(f.."%")
a.lb_percentEnemy:setText((100-f).."%")
Logger.showTrace("\t"..f.."-->"..h)
end
a.lb_legionScoreMy:setText(g.util.dealNumToWanStr(c))
a.lb_legionScoreEnemy:setText(g.util.dealNumToWanStr(d))
a._proxy:funcTip("刷新主界面积分、排名 "..a._curPage,{a._dataClass._myScore,b})
end
S[8339]=function(a)
a.panel=g.baseJsonUI:new("UI_Shop_shortcutBuy_choose")
a.bt_tag1=a.panel:getUIByName("Button_tag1")
a.bt_tag2=a.panel:getUIByName("Button_tag2")
a.bt_tag3=a.panel:getUIByName("Button_tag3")
a.listview=a.panel:getUIByName("ListView_show")
a.img_select1=a.panel:getUIByName("Image_select1")
a.img_select2=a.panel:getUIByName("Image_select2")
a.img_select3=a.panel:getUIByName("Image_select3")
a.resImg1=a.panel:getUIByName("Image_resourceIcon")
a.resImg2=a.panel:getUIByName("Image_resourceIcon2")
a.lb_cost=a.panel:getUIByName("Label_costNum")
a.img_bg=a.panel:getUIByName("Image_bg3")
a.lb_resourceName1=a.panel:getUIByName("Label_resourceName")
a.lb_resourceName2=a.panel:getUIByName("Label_resourceName2")
a:setOutSideClose(true)
a:addWidget(a.panel)
a.bt_buy=a.panel:getUIByName("Button_buy")
a.bt_buy:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.img_select1:setVisible(true)
a.img_select2:setVisible(false)
a.img_select3:setVisible(false)
a.img_bg:setVisible(false)
a:setButtonNames()
for b,c in ipairs(a._consumeList)do
local d=g.priceIconFactory:getPriceNameByTypeAndID(c)
a[string.format("lb_resourceName%d",b)]:setText(d)
a[string.format("resImg%d",b)]:loadTexture(g.priceIconFactory:getPriceIconPath(c,6))
end
a.selectBg2=a.panel:getUIByName("Image_selectBg2")
a.goldPanel=a.panel:getUIByName("Panel_pos3")
local e,f=a.selectBg2:getPosition()
if#a._consumeList==1 then
a.selectBg2:setVisible(false)
a.goldPanel:setPosition(ccp(e,f))
end
end
S[8340]=function(a)local function b(b)local c,d=0,0 if b.pos[1]+200<g.config.visibleSize.width then c=0 else c=(b.pos[1]+200)/a._motionContainer:getInnerContainerSize().width*100 if c>100 then c=100 end end if b.pos[2]+a._bgHeightGap+300<g.config.visibleSize.height then d=0 else d=(b.pos[2]+a._bgHeightGap-200)/(a._motionContainer:getInnerContainerSize().height-640)*100 if d>100 then d=100 end end d=100-d return c,d end local c,d=0,0 if a._tb and(not a._tb.copyId)then local e=a._proxy:getAllShowStronghIds(a._tb.copyChapterId)if e and(#e>0)then a._tb.copyId=e[#e]end end if a._tb and a._tb.copyId then local f=g.databaseManager.copyReader:getCopyInfoById(a._tb.copyId)if f.chapterId==a._tb.copyChapterId then return b(f)end else local h=a._proxy:getAllShowStronghIds(a._copyChapterDto.id)if h and(#h>0)then local i=h[#h]local j=g.databaseManager.copyReader:getCopyInfoById(i)return b(j)end end local k=a._road:getMaxSize()[1]+200 if k<g.config.visibleSize.width then k=0 end c=k/a._motionContainer:getInnerContainerSize().width*100 k=a._road:getMaxSize()[2]+300 if k<g.config.visibleSize.height then k=0 end d=k/a._motionContainer:getInnerContainerSize().height*100 d=100-d return c,d end
S[8341]=function(a)
local b={}
local c={}
for d=2,#a.dress_data_list do
local e=a.dress_data_list[d].heroInfo
local f=a.dress_data_list[d].is_have
if e then
local h=e.dress_per_attr
local i=e.dress_anger_init
local j=e.dress_attack_init
local k=4
if f then
for l,m in ipairs(h)do
if not c[m[1]]then
c[m[1]]=m[2]
else
c[m[1]]=c[m[1]]+m[2]
end
end
end
if not b[k+1]then
b[k+1]={name="",num=0}
end
b[k+1].name=lang("translate_2810")
b[k+1].num=f and(b[k+1].num+j[1][2])or(b[k+1].num+0)
if not b[k+2]then
b[k+2]={name="",num=0}
end
b[k+2].name=lang("translate_2811")
b[k+2].num=f and(b[k+2].num+i[1][2])or(b[k+2].num+0)
end
end
local n=0
for o,p in pairs(c)do
n=n+1
a["label_all_attr"..n]:setVisible(true)
a["label_all_attr"..n]:setText(g.databaseManager.affixReader:getAffixNameById(o).."+"..(p/100).."%")
end
for q,r in pairs(b)do
if r.num>0 then
a["label_all_attr"..q]:setVisible(true)
a["label_all_attr"..q]:setText(r.name.."+"..(r.num/100).."%")
end
end
end
S[8342]=function(a)
a.panel=g.baseJsonUI:new("UI_Shop_Buy3")
a.label_title=a.panel:getUIByName("Label_title")
a.label_name=a.panel:getUIByName("Label_name")
a.label_ownNum=a.panel:getUIByName("Label_ownNum")
a.label_num=a.panel:getUIByName("Label_num")
a.image_icon=a.panel:getUIByName("Image_icon")
a.label_today=a.panel:getUIByName("Label_todayNum")
a.Button_reduce=a.panel:getUIByName("Button_reduce")
a.Button_reduce10=a.panel:getUIByName("Button_reduce10")
a.Button_add=a.panel:getUIByName("Button_add")
a.Button_add10=a.panel:getUIByName("Button_add10")
a.img_gold=a.panel:getUIByName("Image_gold")
a.label_costNum=a.panel:getUIByName("Label_costNum")
a.bt_confirm=a.panel:getUIByName("Button_confirm")
a.bt_cancel=a.panel:getUIByName("Button_cancel")
a.img_gou=a.panel:getUIByName("Image_gou")
a.bt_min=a.panel:getUIByName("Button_min")
a.bt_max=a.panel:getUIByName("Button_max")
a.bt_min:enableTitleStroke(ccc3(0x8e,0x40,0x1a),1,true)
a.bt_max:enableTitleStroke(ccc3(0x8e,0x40,0x1a),1,true)
g.util.addLabelStroke(a.label_name,ccc3(0,0,0))
g.util.addLabelStroke(a.label_title,ccc3(0x12,0x0b,0x06))
a._pageNavigator=PageNavigator:new()
a._pageNavigator:regUI(a.panel:getUIByName("Button_reduce"),a.panel:getUIByName("Button_add"),nil,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)
local b=function(b)
a:setPriceStatus(a.currentItem,b)
end
a._pageNavigator:addPageChangeCb(b)
a:setOutSideClose(true)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.img_gou:setVisible(false)
end
S[8343]=function(a)if type(a.datas)~="table"or type(a.listData)~="table"then return end for b,c in pairs(a.datas)do local dayNum=tonumber(b)if dayNum and type(c)=="table"and type(a.listData[dayNum])=="table"then local d=type(c.active_one)=="table"and c.active_one or{}for e,f in ipairs(d)do if type(f)=="table"then f.day=dayNum f.index=a:getActiveIndexByDayAndAid(f.day,2,f.achieveId)end end local row3=a.listData[dayNum][3]local g=(type(row3)=="table"and type(row3.active_ids)=="table")and row3.active_ids or{}local h=type(c.active_two)=="table"and c.active_two or{}c.active_two_data={}for i,j in ipairs(g)do local k={day=dayNum,disId=j,buyNum=h[tostring(j)]or 0,index=i}table.insert(c.active_two_data,k)end local l=c.active_three local m=a.listData[dayNum][1]if type(m)=="table"then local rechList=type(m.recharge)=="table"and m.recharge or{}if type(l)=="table"then for n,o in ipairs(l)do if type(o)=="table"then o.day=dayNum o.index=a:getActiveIndexByDayAndAid(o.day,1,o.achieveId)+#rechList+1 end end else c.active_three={}end if type(m.dayReward)=="table"then m.dayReward.isReceive=c.daily_reward or 0 m.dayReward.isGet=1 m.dayReward.index=1 m.dayReward.cbfn=1 m.dayReward.daily=true table.insert(c.active_three,1,m.dayReward)end local rechInfo=type(c.recharge)=="table"and c.recharge or{reward={},recharge_num=0}for p=1,#rechList do rechList[p].index=p+1 rechList[p].type="recharge"rechList[p].isReceive=a:checkRechargeIsReceive(rechInfo.reward or{},rechList[p][1])rechList[p].isGet=a:checkRechargeIsGet(rechInfo.recharge_num or 0,rechList[p][1])rechList[p].day=dayNum rechList[p].number=rechInfo.recharge_num or 0 table.insert(c.active_three,rechList[p])end end end end end
S[8344]=function(a)
a._panel=g.baseJsonUI:new("UI_cuplicateBoxReward")
a:addWidget(a._panel)
a._panel:addEvent(a:_createEventTab())
a._panel:addTouchBeginSoundMap(a:_createTabSound())
a._listViewWithBaseCellAdapter=ListViewWithBaseCellAdapter:new()
a._listViewWithBaseCellAdapter:regUI(a._panel:getUIByName("ListView_item"),DropItemCell,100,27)
local b=a._data.rewards
a:_initItemContainer(a._panel:getUIByName("Panel_mid"))
if#b>4 then
a._listViewWithBaseCellAdapter:resetData(b)
else
a:_setItemContainerData(b)
a._listViewWithBaseCellAdapter:resetData({})
end
local c=a._data.needScore
a._numLbl=a._panel:getUIByName("Label_choujiangNum")
a._numLbl:setText(c)
local d=a._panel:getUIByName("Label_title")
d:setText(lang("vip_raffle_box"))
g.util.addLabelStroke(d,ccc3(0x2d,0x1a,0x08))
a._panel:getUIByName("Panel_strongh2"):setVisible(false)
a._panel:getUIByName("Panel_choujiang"):setVisible(true)
local e=a._panel:getUIByName("Button_confirm")
e:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)
if a._data.state==-1 then
local f=ImageView:create()
f:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_lingqu"))
f:setScale(0.75)
e:setVisible(false)
e:getParent():addChild(f)
f:setPosition(ccp(e:getPositionX(),e:getPositionY()))
a._numLbl:setColor(ccc3(0,255,0))
else
if a._data.state==1 then
e:setTouchEnabled(true)
a._numLbl:setColor(ccc3(0,255,0))
g.util:shader(e,0)
else
e:setTouchEnabled(false)
a._numLbl:setColor(ccc3(255,0,0))
g.util:shader(e,1)
end
end
end
S[8345]=function(a,b)
local c=b[1]
local d=0
local e={}
if c.break_level>0 then
local f=c.dbItem.break_cost1
local h=c.dbItem.break_cost2
for i=1,c.break_level do
local j=f[i][1]
local k=f[i][2]
local l=h[i][1]
local m=h[i][2]
if e[j]==nil then
e[j]=k
else
e[j]=e[j]+k
end
if e[l]==nil then
e[l]=m
else
e[l]=e[l]+m
end
end
end
if c.dbItem.befor_id then
local n=g.databaseManager.currentConfigReader:getConfig()
local o=n["pet_upgrade_limit1"][3][1]
local p=n["pet_upgrade_limit1"][3][2]
if c.reinforce_level>o then
local q=g.databaseManager.levelUpExpReader:getTotalExpByIdAndLevel(c["dbItem"]["en_id"],o)
for r,s in pairs(a:getPetExpReward(c.reinforce_exp-q))do
if s>0 then
if e[r]==nil then
e[r]=s
else
e[r]=e[r]+s
end
end
end
end
if c.progress_level>p then
local t=c.dbItem.progress_use_item
local u=c.dbItem.progress_use_item_num
local v=c.dbItem.progress_use_copper
for w=p,c.progress_level-1 do
for x,y in ipairs(t[w])do
if e[y]==nil then
e[y]=u[w][x]
else
e[y]=e[y]+u[w][x]
end
end
d=d+v[w]
end
end
end
local z={}
z[c.dbItem["id"]]=1
local A=a:itemComposeTable(z,a:petDecompose(e),d)
return A
end
S[8346]=function(a,b,c)
local d=b["dbItem"]["colorGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_3137"))
end
return false
end
if b:isColorGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_3138"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3139")))
end
return false
end
local e=g.mainData.userdata.currentConfig.arm_colorGold_limit
if(b.reinforce_level<e)then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_4192"),e))
end
return false
end
local f=g.mainData.userdata.currentConfig.arm_colorGold_limit2
if(b.progress_level<f)then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_4189"),f))
end
return false
end
local h=b.colorGold_level_attr_index+1
local i=b.dbItem.colorGold_cost_coin
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,i or 0,c)then
return false
end
local j=b.dbItem
local k=j.colorGold_cost_item[1][1]
local l=j.colorGold_cost_num
local m=j.colorGold_cost_item[1][2]
local n=j.colorGold_cost_num
if k then
local o=k
local p=l[h][1]
if p>0 and p>g.mainData.bagData:getNumByTempId(o)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=o})
end
return false
end
end
if m then
local q=m
local r=n[h][2]
if r>0 and r>g.mainData.bagData:getNumByTempId(q)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=q})
end
return false
end
end
return true
end
S[8347]=function(a,b,c)
local d=b["dbItem"]["trayGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_3776"))
end
return false
end
if b:isTrayGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_3777"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3778")))
end
return false
end
local e=g.mainData.userdata.currentConfig.arm_trayGold_limit
if(b.reinforce_level<e)then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_4188"),e))
end
return false
end
local f=g.mainData.userdata.currentConfig.arm_trayGold_limit2
if(b.progress_level<f)then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_4189"),f))
end
return false
end
local h=b.trayGold_level_attr_index+1
local i=b.dbItem.trayGold_cost_coin
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,i or 0,c)then
return false
end
local j=b.dbItem
local k=j.trayGold_cost_item[1][1]
local l=j.trayGold_cost_num
local m=j.trayGold_cost_item[1][2]
local n=j.trayGold_cost_num
if k then
local o=k
local p=l[h][1]
if p>0 and p>g.mainData.bagData:getNumByTempId(o)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=o})
end
return false
end
end
if m then
local q=m
local r=n[h][2]
if r>0 and r>g.mainData.bagData:getNumByTempId(q)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=q})
end
return false
end
end
return true
end
S[8348]=function(a,b,c,d,e,f)
local g={}
local h={}
a.baseReward=a._configDbReader:getRowById(1).random_baseReward
a.randomReward=a._configDbReader:getRowById(1)["random_reward"..d]
local i={}
for j,k in ipairs(a.baseReward)do
local l=k[2]
if i[l]then
i[l][3]=i[l][3]+k[3]
else
i[l]={}
i[l][1]=k[1]
i[l][2]=k[2]
i[l][3]=k[3]
end
end
for m,n in ipairs(a.randomReward)do
local o=n[2]
if i[o]then
i[o][3]=i[o][3]+n[3]
else
i[o]={}
i[o][1]=n[1]
i[o][2]=n[2]
i[o][3]=n[3]
end
end
for p,q in pairs(i)do
local r=q[3]*e
local s=r
local t={q[1],q[2],0}
if c>0 then
for u=1,c do
if((s/e)*f)>=1 then
s=math.ceil(s*(1-f))
else
break
end
end
end
t[3]=math.floor(s*f)
if t[3]>0 then
local v=t[2]
if v==0 then v=t[1]end
if h[v]then
h[v][3]=h[v][3]+t[3]
else
h[v]=t
end
end
end
for w,x in pairs(h)do
table.insert(g,x)
end
return g
end
S[8349]=function(a,b)
local c={}
local d=0
local e={}
for f,h in pairs(b)do
local i=h.reinforce_level-1
local j=h.dbItem.progress_copper_cost
for k,l in ipairs(j)do
if i>=k then
d=d+l
end
end
local m=h.dbItem.progress_item_cost
local n=h.dbItem.progress_item_cost_number
for o,p in ipairs(m)do
if i>=o then
if type(p)=="table"then
for q,r in ipairs(p)do
if e[r]then
e[r]=e[r]+n[o][q]
else
e[r]=n[o][q]
end
end
else
if e[p]then
e[p]=e[p]+n[o]
else
e[p]=n[o]
end
end
end
end
local s=h.progress_level
local t=s
local u=h.dbItem.yanghun_cost
local v=h.dbItem.yanghun_costnum
for w,x in ipairs(u)do
if t>=w then
if type(x)=="table"then
for y,z in ipairs(x)do
if e[z]then
e[z]=e[z]+v[w][y]
else
e[z]=v[w][y]
end
end
else
if e[x]then
e[x]=e[x]+v[w]
else
e[x]=v[w]
end
end
end
end
end
for A,B in pairs(e)do
table.insert(c,{g.priceTypeConst.ITEM,A,B})
end
if d>0 then
table.insert(c,{g.priceTypeConst.COPPER,0,d})
end
local C={[b[1].dbItem.id]=1}
for D,E in pairs(C)do
table.insert(c,{g.priceTypeConst.ITEM,D,E})
end
return c
end
S[8350]=function(a,b,c)
local d=b["dbItem"]["darkGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_2389"))
end
return false
end
if b:isDarkGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_2390"))
end
return false
end
local e=g.mainData.userdata.currentConfig["jewel_darkGold_limit"]
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2391")))
end
return false
end
if(b.progress_level<e)then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2392"),e))
end
return false
end
local f=b.darkGold_level_attr_index+1
local h=g.databaseManager.awakeDarkGoldUpReader:getRowById(f).coin
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,h or 0,c)then
return false
end
local i=g.databaseManager.awakeDarkGoldUpReader:getRowById(f)
local j=i.progress_level
if(b.progress_level<j)then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2393"),j))
end
return false
end
if i.cost1 and i.cost1[1]then
local k=i.cost1[1][2]
local l=i.cost1[1][3]
if l>g.mainData.bagData:getNumByTempId(k)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=k})
end
return false
end
end
if i.cost2 and i.cost2[1]then
local m=i.cost2[1][2]
local n=i.cost2[1][3]
if n>g.mainData.bagData:getNumByTempId(m)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=m})
end
return false
end
end
return true
end
S[8351]=function(a,b,c,d,e)
local f={}
local g={}
if c>=a._configDbReader:getRowById(1).grainCar_loot_num then
return f
end
local h=a:getCartConfigDataById(b)
local i=h.rob_reward/10000
if h.cartType==CART_TREASURE then
return a:getRobTreasureRewardByIdAndNum(b,c,d,e,i)
end
for j,k in ipairs(h.reward)do
local l=k[3]
local m=l
local n={k[1],k[2],0}
if c>0 then
for o=1,c do
if(m*i)>=1 then
m=math.ceil(m*(1-i))
else
break
end
end
end
n[3]=math.floor(m*i)
if n[3]>0 then
local p=n[2]
if p==0 then p=n[1]end
if g[p]then
g[p][3]=g[p][3]+n[3]
else
g[p]=n
end
end
end
for q=1,(CART_LEN-1)do
for r,s in ipairs(h["drop_id"..q])do
local t=s[3]
local u=t
local v={s[1],s[2],0}
if c>0 then
for w=1,c do
if(u*i)>=1 then
u=math.ceil(u*(1-i))
else
break
end
end
end
v[3]=math.floor(u*i)
if v[3]>0 then
local x=v[2]
if x==0 then x=v[1]end
if g[x]then
g[x][3]=g[x][3]+v[3]
else
g[x]=v
end
end
end
end
for y,z in pairs(g)do
table.insert(f,z)
end
return f
end
S[8352]=function(a,b,c)
local d=b
local e,f=string.byte(c,6,7);
if e~=0 then
d=GameUtil:unzipData(b)
end
d=amf3 .decode(d)
local h={}
if f~=0 then
for i=1,#d.ret do
if(type(d.ret[i])=="table")then
h[i]=d.ret[i]
else
h[i]=amf3 .decode(d.ret[i])
end
end
else
h[1]=d
end
if(d.token~=nil)then
a.mToken=d.token
end
if(#h==0)then
Logger.showFatal("onBodyData rets 不合法")
end
for j=1,#h do
Logger.showTrace("this is ret:")
local k=h[j]
if g.isDebug then
g.util.dump(k)
end
if k.err~="ping"then
a._timestamp_last_send=nil
local l=k.callback.callbackName
local m=a.mContext[l]
if k.err=="ok"and m~=nil then
if g.isQASimulation then
table.insert(a.log_print,{callbackName=k})
end
local n=m[1]
local o=m[2]
if m and m[3]==nil then
a.mContext[l]=nil
a._timestamp_map[l]=nil
if g.isDebug then print("server =======SuperMapNetwork=========> clint",l)end
end
n(k.ret,o)
g.loadingManager:hideDataLoading(l)
print("Loading+=========2",l)
else
print(string.format("callbackName:%s, err:%s",l,k.err))
if(k.err~="ok")then
g.loadingManager:hideDataLoading(l)
local p=string.format("SuperMapNetwork==callbackName: %s\nhost:%s\npid:%s\ntoken:%s\nerr: %s",l,a.host,g.pid,a.mToken,k.err)
CCMessageBox(p,lang("translate_1295")..k.err)
if m and m[3]==nil then
a.mContext[l]=nil
a._timestamp_map[l]=nil
end
end
end
end
end
end
S[8353]=function(a,b)
local c=b[1]
local d={}
local e=0
local f=0
local h=c.gold_level_attr_index
local i=c.red_level_attr_index
local j,k
if c:getQualityState()>1 then
if c:getQualityState()==3 then
j=g.itemFactory:getRecord(c["dbItem"]["before_gold"])
elseif c:getQualityState()==2 then
j=c["dbItem"]
end
local l=j["gold_cost"]
local m=j["gold_cost_num"]
local n=j["gold_cost_coin_num"]
for o=1,h do
local p=l[o]or{}
local q=m[o]or 0
for r,s in pairs(p)do
if q[r]>0 then
d[s]=(d[s]or 0)+q[r]
end
end
e=e+n
end
if j["before_red"]then
local t=g.itemFactory:getRecord(j["before_red"])
local u=t["red_cost"]
local v=t["red_cost_num"]
local w=t["red_cost_coin_num"]
for x=1,i do
local y=u[x]
local z=v[x]
for A,B in pairs(y)do
if z[A]>0 then
d[B]=(d[B]or 0)+z[A]
end
end
e=e+w
end
k=t.id
else
k=j.id
end
else
j=c["dbItem"]
local C=j["red_cost"]
local D=j["red_cost_num"]
local E=j["red_cost_coin_num"]
for F=1,i do
local G=C[F]
local H=D[F]
for I,J in pairs(G)do
if H[I]>0 then
d[J]=(d[J]or 0)+H[I]
end
end
e=e+E
end
k=j.id
end
local K={}
K[k]=1
local L=a:itemComposeTable(K,a:godAnimalDecompose(d),e)
return L
end
S[8354]=function(a,b,c,d,e)
local f=function()
if a._effect_util then
local f=function()FormationTipUtil:showFcTip()end
local h,i=nil,nil
a._effect_util:setSpeedScale(0.5)
local j=ccc3(g.qualityColourConst.getColourByQualityId(0))
h={
{["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=string.format("[%s]%s",a.techDto.dbData.skill_name,a.techDto.curLevel-1),
["color"]=j,["fontSize"]=28,["isStroke"]=true},
{["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=lang("translate_4088"),
["color"]=ccc3(0xec,0xd7,0xb7),["fontSize"]=28,["isStroke"]=true},
{["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=string.format("+%d",tonumber(a.techDto.curLevel)),
["color"]=ccc3(0x42,0xcd,0x46),["fontSize"]=28,["isStroke"]=true},
}
i={
{["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=string.format("[%s]",a.techDto.dbData.skill_name),
["color"]=j,["fontSize"]=28,["isStroke"]=true},
{["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=lang("translate_4089"),
["color"]=ccc3(0xec,0xd7,0xb7),["fontSize"]=28,["isStroke"]=true},
{["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=string.format("+%d",tonumber(e)),
["color"]=ccc3(0x42,0xcd,0x46),["fontSize"]=28,["isStroke"]=true},
}
if d then
a._effect_util:playSucessEffect("shengji",0,c,f,nil,nil,i)
else
a._effect_util:playSucessEffect("shengji",b,c,f,nil,nil,h)
end
end
end
f()
end
S[8355]=function(a,b)
local c={}
local d={}
local e={}
local f=0
local h=0
local i=0
for j,k in pairs(b)do
local l=k
if k.dbItem.orange_arm_id then
local m,n,o,p=a:rebornNewRedSpirit({k})
local q=g.itemFactory:getRecord(o)
q.dbItem=q
q.reinforce_exp=k.reinforce_exp
q.reinforce_level=k.reinforce_level
q.progress_level=k.progress_level
q.templateId=o
l=q
h=h+p
e=a:combineMap(n,e)
end
local r,s=a:rebornSpiritGetReward({l})
f=s+f
e=a:combineMap(r,e)
end
for t,u in pairs(e)do
if u<=0 then
e[t]=nil
end
end
for v,w in pairs(e)do
local x=g.itemFactory:getRecord(v)
local y=(x.if_exp==1)
if g.itemFactory:getItemTypeByTid(v)==g.itemConsts.ITEM_TYPE_SPIRIT and y==false then
d[v]=w
e[v]=nil
elseif g.itemFactory:getItemTypeByTid(v)==g.itemConsts.ITEM_TYPE_SPIRIT and y then
i=i+x.enhance_provide_exp*w
e[v]=nil
end
end
local z=a:refinerySpiritGetReward(d)
for A,B in pairs(z)do
if e[A]then
e[A]=e[A]+B
else
e[A]=B
end
end
for C,D in pairs(e)do
table.insert(c,{g.priceTypeConst.ITEM,C,D})
end
if f>0 then
table.insert(c,{g.priceTypeConst.COPPER,0,f})
end
if h>0 then
table.insert(c,{g.priceTypeConst.GOLD,0,h})
end
if i>0 then
table.insert(c,{g.priceTypeConst.SPIRIT_COIN,0,i})
end
return f,c
end
S[8356]=function(a,b)
local c=b[1]
local d={}
local e=c["record"]["awake_id"]or c.record["id"]
if c:isUpGold()then
local f=a:getRebornUpGoldItem({c})
d=a:combineMap(f,d)
end
local h={}
local i=0
local j=c.record.progress_id
local k
for l=c.evolve_level,1,-1 do
local m=g.databaseManager.heroProgressReader:getRowById(j[l])
if not m["require_gold_rank"]then
break
end
local n=m.progress_item_cost
local o=m.progress_copper_cost or 0
if d[n[1][1]]==nil then
d[n[1][1]]=n[1][2]
else
d[n[1][1]]=d[n[1][1]]+n[1][2]
end
if m.progress_new_item_id and#m.progress_new_item_id>0 then
local p=m.progress_new_item_id
if d[p[1][1]]==nil then
d[p[1][1]]=p[1][2]
else
d[p[1][1]]=d[p[1][1]]+p[1][2]
end
end
local q=m.progress_hero_cost
if#q>0 then
if h[q[1][1]]==nil then
h[q[1][1]]=q[1][2]
else
h[q[1][1]]=h[q[1][1]]+q[1][2]
end
end
i=i+o
k=l
end
local r=a:itemComposeTable(d,a:heroDecompose(h),0)
if i>0 then
table.insert(r,{g.priceTypeConst.COPPER,0,i})
end
table.insert(r,{g.priceTypeConst.HERO,e,1,["is_awake_hero"]=true})
return r,k
end
S[8357]=function(a)
a.panel=g.baseJsonUI:new("UI_Shop_Buy2")
a.label_title=a.panel:getUIByName("Label_title")
a.label_name=a.panel:getUIByName("Label_name")
a.label_cost=a.panel:getUIByName("Label_cost")
a.label_ownNum=a.panel:getUIByName("Label_ownNum")
a.label_num=a.panel:getUIByName("Label_num")
a.image_icon=a.panel:getUIByName("Image_icon")
a.label_today=a.panel:getUIByName("Label_todayNum")
a.Button_reduce=a.panel:getUIByName("Button_reduce")
a.Button_reduce10=a.panel:getUIByName("Button_reduce10")
a.Button_add=a.panel:getUIByName("Button_add")
a.Button_add10=a.panel:getUIByName("Button_add10")
a.panel_price2=a.panel:getUIByName("Panel_price2")
a.img_smallIcon1=a.panel:getUIByName("Image_smallIcon1")
a.img_smallIcon2=a.panel:getUIByName("Image_smallIcon2")
a.label_costNum1=a.panel:getUIByName("Label_costNum")
a.label_costNum2=a.panel:getUIByName("Label_costNum2")
a.bt_confirm=a.panel:getUIByName("Button_confirm")
a.bt_cancel=a.panel:getUIByName("Button_cancel")
a.bt_min=a.panel:getUIByName("Button_min")
a.bt_max=a.panel:getUIByName("Button_max")
a.bt_min:enableTitleStroke(ccc3(0x8e,0x40,0x1a),1,true)
a.bt_max:enableTitleStroke(ccc3(0x8e,0x40,0x1a),1,true)
g.util.addLabelStroke(a.label_name,ccc3(0,0,0))
g.util.addLabelStroke(a.label_title,ccc3(0x12,0x0b,0x06))
a._pageNavigator=PageNavigator:new()
a._pageNavigator:regUI(a.panel:getUIByName("Button_reduce"),a.panel:getUIByName("Button_add"),nil,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)
a:setOutSideClose(true)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._labelposY=a.label_costNum1:getPositionY()
a._labelposY2=a.label_costNum2:getPositionY()
end
S[8358]=function(a)
a.panel=g.baseJsonUI:new("UI_godarm_grow_upgrade")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.btn_yulan=a.panel:getUIByName("Image_yulan")
a.btn_yulan:setTouchEnabled(true)
a.pl_icon1=a.panel:getUIByName("Panel_icon1")
a.tfd_icon1_name=a.panel:getUIByName("Label_icon1_name")
a.tfd_icon1_num=a.panel:getUIByName("Label_icon1_num")
a.pl_icon2=a.panel:getUIByName("Panel_icon2")
a.tfd_icon2_name=a.panel:getUIByName("Label_icon2_name")
a.tfd_icon2_num=a.panel:getUIByName("Label_icon2_num")
a.pos_X1=a.pl_icon1:getPositionX()
a.pos_X2=a.pl_icon2:getPositionX()
a.tfd_copper_cost=a.panel:getUIByName("Label_cost_num")
a.pl_gift=a.panel:getUIByName("Panel_stargift")
a.tfd_gift=a.panel:getUIByName("Label_stargift")
g.util.addLabelStroke(a.tfd_gift,ccc3(0x9d,0x42,0x0))
a.btn_upgrade=a.panel:getUIByName("Button_toRed")
a.btn_upgrade:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)
a.tfd_quality1=a.panel:getUIByName("Label_zizhi1")
a.tfd_quality2=a.panel:getUIByName("Label_zizhi2")
a.pl_arm1=a.panel:getUIByName("Panel_arm1")
a.pl_arm2=a.panel:getUIByName("Panel_arm2")
a.tfd_name1=a.panel:getUIByName("Label_name1")
a.tfd_name2=a.panel:getUIByName("Label_name2")
a.tfd_lv1=a.panel:getUIByName("Label_lv")
a.tfd_lv2=a.panel:getUIByName("Label_lvAfter2")
a.panel_red_gold_effect1=a.panel:getUIByName("Panel_red_gold_effect1")
a.panel_red_gold_effect2=a.panel:getUIByName("Panel_red_gold_effect2")
for b=1,5 do
a["label_attr"..b]=a.panel:getUIByName("Label_attr_num"..b)
a["label_name"..b]=a.panel:getUIByName("Label_name_attr"..b)
a["label_attrAF"..b]=a.panel:getUIByName("Label_attrAfter_num"..b)
a["label_nameAF"..b]=a.panel:getUIByName("Label_name_attrAfter"..b)
end
end
S[8359]=function(a)
super.ctor(a)
a.proxy=SuperMapProxy:ins()
a.enterProxy=SuperMapEnterProxy:ins()
a.contentPanel=a:getContentPanel()
a:setSize(a.contentPanel:getSize())
a:addChild(a.contentPanel)
a.contentBg=a.contentPanel:getUIByName("Image_bg")
a.rankIcon=a.contentPanel:getUIByName("Image_ranking")
a._lb_rank=a.contentPanel:getUIByName("Label_rank_number")
a._lb_rank:setVisible(false)
a.rankBgIcon=a.contentPanel:getUIByName("Image_lvBg")
a.rankLabel=a.contentPanel:getUIByName("Label_ranking")
a._img_choose=a.contentPanel:getUIByName("Image_choose")
a._img_choose:setVisible(false)
a._img_bg=a.contentPanel:getUIByName("Image_bg")
a.headIcon=a.contentPanel:getUIByName("Image_iconBg")
a.nameLabel=a.contentPanel:getUIByName("Label_name")
a.numLabel=a.contentPanel:getUIByName("Label_number")
a._lb_des=a.contentPanel:getUIByName("Label_rankName")
a.zhanLiImg=a.contentPanel:getUIByName("Image_word_zhanli")
a.zhanLiPnl=a.contentPanel:getUIByName("Panel_zhanli")
a.ZDLLab=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a.zhanLiPnl:addChild(a.ZDLLab)
a.panel_copy=a.contentPanel:getUIByName("Panel_fuben")
a.starIcon=a.contentPanel:getUIByName("Image_star")
a.starLabel=a.contentPanel:getUIByName("Label_starNumber")
a.copyLabel=a.contentPanel:getUIByName("Label_battle_name")
a.panel_legion_copy=a.contentPanel:getUIByName("Panel_fuben_clan")
a.lb_copy_number=a.contentPanel:getUIByName("Label_copyNumber")
a.lb_copy_name=a.contentPanel:getUIByName("Label_copy_name")
a._img_legion_head=a.contentPanel:getUIByName("Image_clan")
a.Label_total=a.contentPanel:getUIByName("Label_total")
a.Label_totalNum=a.contentPanel:getUIByName("Label_totalNum")
a.Label_zhengduozhan_des=a.contentPanel:getUIByName("Label_zhengduozhan_des")
a.Label_zhengduozhan=a.contentPanel:getUIByName("Label_zhengduozhan")
a.contentPanel:addEvent(a:createEventTable())
a.contentPanel:addTouchBeginSoundMap(a:createTabSound())
g.util.addLabelStroke(a.nameLabel)
end
S[8360]=function(a,b,c)
if not b then
return
end
a.data=b
local d=g.databaseManager.playerTitleReader:getRowById(b)
a.nameLab:setText(d.des)
local e=ccc3(g.qualityColourConst.getColourByQualityId(d.quality))
a.nameLab:setColor(e)
if d.show_type==1 then
a.profileLab:setVisible(true)
a.profileImg:setVisible(false)
a.profileLab:setText(d.name)
a.profileLab:setColor(g.util.getColorByString(d.colour))
elseif d.show_type==2 then
a.profileLab:setVisible(false)
a.profileImg:setVisible(true)
a.profileImg:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,d.large_pic))
elseif d.show_type==3 then
a.profileLab:setVisible(false)
a.profileImg:setVisible(false)
local f={}
f.type=g.modelConst.MT_NORMALEFFECT
f.motion_id=d.arma_file
f.path="common/"
if a.armature then
a.armature:dispose()
a.armature:removeFromParentAndCleanup(true)
a.armature=nil
end
a.armature=g.actionDisplayManager:getActionSprite(f)
a.armature:setScale(d.scale or 1)
a.armaturePnl:addNode(a.armature)
a.armature:playArmature(d.large_pic)
end
if d.is_infinite==1 then
a.restLab:setVisible(false)
a.infiniteLab:setText(lang("translate_1196"))
else
a.restLab:setVisible(true)
a.infiniteLab:setText(lang("ui_2189"))
end
a.infiniteLab:setColor(e)
local h=""
if d.equip_all==1 then
h=lang("translate_1251")
else
h=lang("translate_1252")
end
a.equipAttrLab:setText(string.format("%s %s",a:getStrByAttrList(d.equip_attr),h))
a.openAttrLab:setText(a:getStrByAttrList(d.open_attr))
if d.is_infinite==0 then
a.restTimeLab:setText(g.timeUtil:getTimeStringLongTime(d.time))
else
a.restTimeLab:setText(lang("translate_1197"))
end
end
S[8361]=function(a)
super.ctor(a)
a.proxy=SuperMapProxy:ins()
a.enterProxy=SuperMapEnterProxy:ins()
a.contentPanel=a:getContentPanel()
a:setSize(a.contentPanel:getSize())
a:addChild(a.contentPanel)
a.contentBg=a.contentPanel:getUIByName("Image_bg")
a.rankIcon=a.contentPanel:getUIByName("Image_ranking")
a._lb_rank=a.contentPanel:getUIByName("Label_rank_number")
a._lb_rank:setVisible(false)
a.rankBgIcon=a.contentPanel:getUIByName("Image_lvBg")
a.rankLabel=a.contentPanel:getUIByName("Label_ranking")
a._img_choose=a.contentPanel:getUIByName("Image_choose")
a._img_choose:setVisible(false)
a._img_bg=a.contentPanel:getUIByName("Image_bg")
a.headIcon=a.contentPanel:getUIByName("Image_iconBg")
a.nameLabel=a.contentPanel:getUIByName("Label_name")
a.name2Label=a.contentPanel:getUIByName("Label_gangName")
a.numLabel=a.contentPanel:getUIByName("Label_number")
a._lb_des=a.contentPanel:getUIByName("Label_rankName")
a.zhanLiImg=a.contentPanel:getUIByName("Image_word_zhanli")
a.zhanLiPnl=a.contentPanel:getUIByName("Panel_zhanli")
a.ZDLLab=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,-2)
a.zhanLiPnl:addChild(a.ZDLLab)
a.panel_copy=a.contentPanel:getUIByName("Panel_fuben")
a.starIcon=a.contentPanel:getUIByName("Image_star")
a.starLabel=a.contentPanel:getUIByName("Label_starNumber")
a.copyLabel=a.contentPanel:getUIByName("Label_battle_name")
a.panel_legion_copy=a.contentPanel:getUIByName("Panel_fuben_clan")
a.lb_copy_number=a.contentPanel:getUIByName("Label_copyNumber")
a.lb_copy_name=a.contentPanel:getUIByName("Label_copy_name")
a._img_legion_head=a.contentPanel:getUIByName("Image_clan")
a._btn_praise=a.contentPanel:getUIByName("Button_praise")
a._lb_praise=a.contentPanel:getUIByName("Label_praise_number")
a._btn_praise:setVisible(false)
a._lb_praise:setVisible(false)
a.contentPanel:addEvent(a:createEventTable())
a.contentPanel:addTouchBeginSoundMap(a:createTabSound())
g.util.addLabelStroke(a.nameLabel)
end
S[8362]=function(a)
local b=a._item["num"]
if a._map_item and a._map_item[a._item]then
if b>1 then
local c=false
if a._index_map and a._index_map[a._item]then
for d,e in pairs(a._index_map[a._item])do
if a._index==e then
c=true
break
end
end
end
a._check_box:setSelectedState(c)
else
a._check_box:setSelectedState(true)
end
else
a._check_box:setSelectedState(false)
end
a.icon=BaseItemIcon:new()
a.icon:setItemInfo(a._item,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
a.icon:updateNums(0)
a._panel:addChild(a.icon)
local f=a.icon:getSize()
a.icon:setPosition(ccp(10,29))
a._lb_name:setText(a._item["dbItem"]["name"])
local h=a._item.dbItem.quality
local i=ccc3(g.qualityColourConst.getColourByQualityId(h))
a._lb_name:setColor(i)
local j=a._item["dbItem"]["enhance_provide_exp"]
local k=a._item["reinforce_exp"]or 0
local l=j+k
a._lb_exp:setText(lang("exp").."+"..l)
local m=a._item["reinforce_level"]
a._lb_level:setText(string.format("LV.%d",m))
local n=1
for o,p in pairs(a._item["attrMap"])do
if p and"table"==type(p)and n<=a._att_num then
local q=a._panel:getUIByName("Label_att_name_"..n)
local r=a._panel:getUIByName("Label_att_"..n)
q:setText(g.databaseManager.affixReader:getAffixNameById(p[1])..":")
local s=g.databaseManager.affixReader:getShowValue(p[1],p[2])
r:setText(tostring(s))
local t,u=q:getPosition()
t=t+q:getContentSize().width+10
r:setPosition(ccp(t,u))
n=n+1
end
end
end
S[8363]=function(a)a._attrImg:setVisible(false)a._unlockImg:setVisible(false)a._rewardIcon:setVisible(false)a._lineUp=a._layout:getUIByName"Image_lineUp"a._lineUp:setVisible(false)a._lineDown=a._layout:getUIByName"Image_lineDown"a._lineDown:setVisible(false)a._titleLbl:setText(a._pageDto.name)local b=CCArray:create()b:addObject(CCDelayTime:create(2/60))local c=function()AudioEngine.playEffectByID(g.soundConst.SOUND_TX_COPY_END_GET_STAR)a:_addStarAnimation(a._container,"fubentongguanTX","fubentongguanTX_dongtai","fubentongguanTX_changtai",function()end)end b:addObject(CCCallFunc:create(c))b:addObject(CCDelayTime:create(14/60))local d=function()a._lineUp:setOpacity(25)g.uiEffectUtil:playFadeIn(a._lineUp,1,15)a._lineDown:setOpacity(25)g.uiEffectUtil:playFadeIn(a._lineDown,1,15)end b:addObject(CCCallFunc:create(d))b:addObject(CCDelayTime:create(11/60))local e=function()a._attrImg:setOpacity(25)g.uiEffectUtil:playFadeIn(a._attrImg,1,10)end b:addObject(CCCallFunc:create(e))b:addObject(CCDelayTime:create(10/60))local f=function()a:_startAttrDesMotion()end b:addObject(CCCallFunc:create(f))b:addObject(CCDelayTime:create(54/60))local h=function()a:_starRewardIconMotion()end b:addObject(CCCallFunc:create(h))b:addObject(CCDelayTime:create(20/60))local i=function()a._unlockImg:setOpacity(50)g.uiEffectUtil:playFadeIn(a._unlockImg,1,4)end b:addObject(CCCallFunc:create(i))b:addObject(CCDelayTime:create(10/60))local j=function()a:_startAttrLastDesMotion()end b:addObject(CCCallFunc:create(j))a:runAction(CCSequence:create(b))end
S[8364]=function(a)
a.panel=g.baseJsonUI:new("UI_playerTitle_item")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.profilePnl=a.panel:getUIByName("Panel_profile")
a.profileImg=a.panel:getUIByName("Image_profile")
a.profileLab=a.panel:getUIByName("Label_specialProfile")
a.armaturePnl=a.panel:getUIByName("Panel_armature")
a.nameLab=a.panel:getUIByName("Label_name")
a.infiniteLab=a.panel:getUIByName("Label_isInfinite")
a.equipAttrLab=a.panel:getUIByName("Label_equipAttr")
a.openAttrLab=a.panel:getUIByName("Label_openAttr")
a.equipShowBtn=a.panel:getUIByName("Button_equip_show")
a.equipAttrBtn=a.panel:getUIByName("Button_equip_attr")
a.restLab=a.panel:getUIByName("Label_rest")
a.restTimeLab=a.panel:getUIByName("Label_restTime")
a.progressLab=a.panel:getUIByName("Label_progress")
g.util.addLabelStrokeHex(a.profileLab,"000000",1)
a.funcBtn={}
a.funcBtn[1]=a.panel:getUIByName("Button_goto")
a.funcBtn[2]=a.panel:getUIByName("Button_activate")
a.funcBtn[3]=a.panel:getUIByName("Panel_equip")
local b=UIEffectUtil:playArmature("chenghaojihuoTX",nil,ccp(0,0),0,a.funcBtn[2])
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
local function c(c,d)
if d==TOUCH_EVENT_BEGAN then
b:setScale(1.1)
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
elseif d==TOUCH_EVENT_ENDED then
b:setScale(1)
local e=function(...)
a:resetUI()
a:setData(a.data,a.index)
local b=Layout:create()
UIEffectUtil:playArmatureOnce("qianghuajinglianTX","jihuo",ccp(568,320),0,b)
g.alertSuspend:showWidgetAlert(b,1)
end
playerTitleData:activateTitle(a.data,e)
elseif d==TOUCH_EVENT_CANCELED then
b:setScale(1)
end
end
a.funcBtn[2]:addTouchEventListener(c)
end
S[8365]=function(a,b,c)
super.setData(a,b,c)
if type(b)~="table"then
return
end
if a._headIcon then
a._headIcon:dispose()
a._headIcon=nil
end
if a._legionIcon then
a._legionIcon:removeFromParentAndCleanup(true)
a._legionIcon=nil
end
local d=c
for e=1,3 do
a["img_rank"..e]:setVisible(e==d)
end
if d>3 then
a.lb_rank:setVisible(true)
a.lb_rank:setText(d)
else
a.lb_rank:setVisible(false)
end
if a.data.guild_info then
for f=1,2 do
if a.data.cross_guild_id==a._dataClass._legionId[f]then
a._legionIndex=f
break
end
end
end
if a.data.user_info then
local h=b.user_info
a._headIcon=a:createHeadIcon(100,h.utid,nil,h.dress_id,h.avatar_id)
a.panel_headIcon:addChild(a._headIcon)
a._headIcon:setPosition(ccp(50,50))
else
a._legionIcon=ImageView:create()
a.panel_headIcon:addChild(a._legionIcon)
a._legionIcon:loadTexture(g.databaseManager.clanIconReader:getIconPathById(a._dataClass._legionIconId[a._legionIndex])or 1)
a._legionIcon:setPosition(ccp(50,50))
end
if a.data.cross_guild_uid then
a.lb_legionName:setText(string.format("[%s]",b.cross_guild_name))
a.lb_playerName:setVisible(true)
a.lb_playerName:setText(string.format("s%d.%s",b.server_id%10000,b.user_info.uname))
a.lb_playerName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.user_info.quality)))
else
a.lb_legionName:setText(string.format("[%s]",a._dataClass._legionName[a._legionIndex]))
a.lb_playerName:setVisible(false)
end
local i
if a.data.personal_integral then
i=a.data.personal_integral
elseif a.data.guild_integral then
i=a.data.guild_integral
end
a.lb_score:setText(g.util.dealNumToWanStr(i or-1))
end
S[8366]=function(a)if a._is_play_effect then return nil end local b=a._arm:getProgressMax()if a._cur_level>=b then a:timeFinished()g.tipsManager:showTextTips(lang"arm_advance_limit_level_tip")return end local c=1 if a._time_last>=1000 then c=math.floor(a._time_last/1000)end local d=a._marterial_nums[a._cur_material_id]c=math.min(c,d)if d>0 then local e=g.databaseManager.normalInfoReader:getProgressExpById(a._cur_material_id)local f=e*c local h=0 local i=a._cur_exp local j={}local k=0 local l=a._arm.dbItem.progress_exp_id while f>0 do h=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(l,a._cur_level)if i+f>=h then local m=h-i f=f-m i=0 if a._cur_level>=b then a._cur_level=b a._max_exp=h f=0 else k=k+1 a._cur_exp=0 a._cur_level=a._cur_level+1 if 0==f then a._max_exp=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(l,a._cur_level)end end else a._cur_exp=a._cur_exp+f a._max_exp=h f=0 end end if not a._used_num or a._used_num<=0 then a._used_num=c else a._used_num=a._used_num+c end local n=a._marterial_items[a._cur_material_id]a._marterial_nums[a._cur_material_id]=d-c a:updateMaterialItems(a._cur_material_id)a:updateExp()if k>0 then a:updateAttr()end AudioEngine.playEffectByID(g.soundConst.SOUND_TX_ARM_ADVANCE_ICON)local o=a._arm.progress_level a._add_level=a._cur_level-o a._time_last=a._time_last+300 a:playBlightAction(true)a:playMaterialIconEffect(n)if a.armExtMainPanel then a.armExtMainPanel:playArmAdvanceClickEffect()end a:playFlyExpEffect(e)else g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a._cur_material_id})a:timeFinished()end end
S[8367]=function(a,b,c)
local d=b["dbItem"]["trayGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_3785"))
end
return false
end
if b:isTrayGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_3786"))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3787")))
end
return false
end
local e=g.mainData.userdata.currentConfig.pet_trayGold_limit
if(b.reinforce_level<e)then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_3788"),e))
end
return false
end
local f=b.trayGold_level_attr_index+1
local h=b.dbItem.trayGold_cost_coin
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,h or 0,c)then
return false
end
local i=b.dbItem
local j=i.trayGold_cost_item
local k=i.trayGold_cost_num
local l=i.trayGold_cost_item2
local m=i.trayGold_cost_item2
if j then
local n=j
local o=k[f]
if o>0 and o>g.mainData.bagData:getNumByTempId(n)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=n})
end
return false
end
end
if l then
local p=l[f][1]
local q=m[f][2]
if q>0 and g.itemFactory:getItemTypeByTid(p)~=g.itemConsts.ITEM_TYPE_PET and
q>g.mainData.bagData:getNumByTempId(p)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=p})
end
return false
elseif q>0 and g.itemFactory:getItemTypeByTid(p)==g.itemConsts.ITEM_TYPE_PET and
q>require("game.modules.pet.PetProxy"):ins():getPetItemMaterialNum(p,b)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=p})
end
return false
end
end
return true
end
S[8368]=function(a,b,c)
local d=b["dbItem"]["gold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_1874"))
end
return false
end
if b:isGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_1875"))
end
return false
end
local e=g.mainData.userdata.currentConfig["treasure_gold_limit"]
if(g.mainData.userdata.level<e[1])then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_1876"),e[1]))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_RED then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2049")))
end
return false
end
if(b.star_level and b.star_level<e[2])then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_1878"),e[2]))
end
return false
end
if(b.progress_level<e[3])then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_1879"),e[3]))
end
return false
end
if(b.reinforce_level<e[4])then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_1880"),e[4]))
end
return false
end
local f=b["dbItem"]["gold_cost_coin_num"]
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f or 0,c)then
return false
end
local h=b.gold_level_attr_index+1
local i=b["dbItem"]["gold_cost"]
if i and i[h]then
local j=b["dbItem"]["gold_cost_num"]
for k,l in ipairs(i[h])do
local m=j[h][k]
if m>0 then
if m>g.mainData.bagData:getNumByTempId(l)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=l})
end
return false
end
end
end
end
return true
end
S[8369]=function(a,b,c)
local d=b["dbItem"]["gold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_2042"))
end
return false
end
if b:isGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_2043"))
end
return false
end
local e=g.mainData.userdata.currentConfig["arm_gold_limit"]
if(g.mainData.userdata.level<e[1])then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2044"),e[1]))
end
return false
end
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_RED then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2045")))
end
return false
end
if(b.reinforce_level<e[2])then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2046"),e[2]))
end
return false
end
if(b.progress_level<e[3])then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2047"),e[3]))
end
return false
end
if(b.star_rank and b.star_rank<e[4])then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2048"),e[4]))
end
return false
end
local f=b["dbItem"]["gold_cost_coin_num"]
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f or 0,c)then
return false
end
local h=b.gold_level_attr_index+1
local i=b["dbItem"]["gold_cost"]
if i and i[h]then
local j=b["dbItem"]["gold_cost_num"]
for k,l in ipairs(i[h])do
local m=j[h][k]
if m>0 then
if m>g.mainData.bagData:getNumByTempId(l)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=l})
end
return false
end
end
end
end
return true
end
S[8370]=function(a)
if a.richText then
a.richText:removeFromParentAndCleanup(true)
a.richText=nil
end
local b={}
local c={fontSize=22}
local d={
type=g.richTextConst.TYPE_NORMAL_TEXT,
text=string.format("%s.S%d",a.data.uname,a.data.server_id%10000),
color=ccc3(g.qualityColourConst.getColourByQualityId(a.data.quality))
}
local e=g.databaseManager.legionCrossFreightCartReader:getRowById(tonumber(a.data.cart_tid))
local f=lang("ui_4607")
if e.cartType==2 then
f=lang("ui_4608")
elseif e.cartType==3 then
f=lang("ui_4609")
elseif e.cartType==4 then
f=lang("ui_4927")
end
local h=e.cart_color[1]or{}
local i={
type=g.richTextConst.TYPE_NORMAL_TEXT,
text=f,
color=ccc3(h[1]or 0,h[2]or 0,h[3]or 0)
}
if a.data.type==ROB_SUC then
local j={
type=g.richTextConst.TYPE_NORMAL_TEXT,
text=lang("translate_4074")
}
local k={
type=g.richTextConst.TYPE_NORMAL_TEXT,
text=lang("translate_584")
}
b={j,d,k,i}
elseif a.data.type==ROB_FAIL then
local l={
type=g.richTextConst.TYPE_NORMAL_TEXT,
text=lang("translate_4075")
}
local m={
type=g.richTextConst.TYPE_NORMAL_TEXT,
text=lang("translate_584")
}
local n={
type=g.richTextConst.TYPE_NORMAL_TEXT,
text=lang("translate_4076")
}
b={l,d,m,i,n}
else
local o={
type=g.richTextConst.TYPE_NORMAL_TEXT,
text=lang("translate_4077")
}
local p={
type=g.richTextConst.TYPE_NORMAL_TEXT,
text=lang("translate_4078")
}
if a.data.type==DEF_SUC then
b={d,o,i,p}
else
b={d,o,i}
end
end
a.richText=g.richTextUtil:createRichTextFromTable(b,CCSize(333,72),c)
a.richText:setAnchorPoint(ccp(0,1))
a.lb_info:addChild(a.richText)
end
S[8371]=function(a,b)
local c=b["sender_uname"]
local d=b["sender_uid"]
local e=b["sender_utid"]
local f=b["server_id"]
local h=b["group_id"]
local i=b["dress_id"]
local j=nil
local k=nil
local l=g.mainData.legionData:getGuildID()
if(d==g.mainData.userdata.uid)then
j=ccc3(0x58,0xc1,0xf8)
elseif(g.mainData.friendData:checkFriendByUid(d))then
j=ccc3(0x58,0xf2,0xd3)
elseif(l and(l==b["guild_id"]))then
j=ccc3(0x58,0xf2,0xd3)
else
j=ccc3(0xff,0xc8,0x5c)
end
if(f~=g.mainData.userdata.server_id)then
c=string.format("%s.s%s",c,f%10000)
end
local m=a:getRichText(string.format("%s:%s",c,b["message"]),j,k)
m:setAnchorPoint(CCPoint(0,0))
if(e)then
local n=g.databaseManager.heroReader:getRowById(e)
local o=ImageView:create()
local p=nil
if(i)then
local q=g.databaseManager.fashionReader:getRowById(i)
p=string.format("%sbarrage/%s.png",g.resPathConst.Icon,q["barrage_head"][n["sex"]])
else
if(n["sex"]==1)then
p=string.format("%s%s.png",g.resPathConst.Icon,"barrage/barrage_1")
else
p=string.format("%s%s.png",g.resPathConst.Icon,"barrage/barrage_2")
end
end
o:loadTexture(p)
o:setScale(0.4)
o:setPosition(ccp(-23,28))
m:addChild(o)
end
local r,s=m:getSize().width,m:getSize().height
local t=ImageView:create()
t:setAnchorPoint(CCPoint(0,0))
t:setPosition(CCPoint(-10,0))
t:loadTexture("jsonUI/publicSource/bg/public_bg_barrage.png")
t:setScale9Enabled(true)
t:setCapInsets(CCRect(73,6,2,2))
t:setSize(CCSize(r+20,s))
m:addChild(t,-1)
return m
end
S[8372]=function(a,b)
local c=moraleCalculateData:getGiftTb()
local d=moraleCalculateData.allGiftTb
local e=moraleCalculateData._morale
a._container:removeAllChildrenWithCleanup(true)
local f=#d
if(f==0)then
a:setSize(CCSize(0,0))
a:setVisible(false)
return
end
a:setVisible(true)
local h=0
local i=150
for j=f,1,-1 do
local k=d[j]
local l,m=k[1],k[2]
local n,o=a:_getColor(c[j])
local p=g.databaseManager.herogiftReader:getRowById(d[j].gift)
local q=a:_creatLabelName(o,p["name"])
a._container:addChild(q)
local r=nil
if(d[j].type==1)then
r=ImageView:create()
r:loadTexture("jsonUI/publicSource/word/public_word_yazhi.png")
a._container:addChild(r)
r:setAnchorPoint(ccp(0,1))
end
local s=p.des or lang("heroFormation_2")
local t=string.format("<tp=1,c=%s,fs=22,>%s@|",n,s)
t="<>"..t
local u=a:_creatLabelDes(t)
a._container:addChild(u)
h=h+u:getTextHeight()+7
q:setPosition(ccp(35,h))
u:setPosition(ccp(i,h))
if(r)then
r:setPosition(ccp(-7,h+5))
end
end
h=h+3
local v=a:_creatLabelName(ccc3(0xff,0xc8,0x5c),string.format(lang("translate_2304")))
a._container:addChild(v)
v:setPosition(ccp(32,h+30))
h=h+30
local w=a:_creatLabelName(ccc3(0xff,0xc8,0x5c),string.format(lang("translate_2305"),e))
a._container:addChild(w)
w:setPosition(ccp(32,h+30))
h=h+30
a.titlePanel:setPositionY(h)
local x=10
a:setSize(CCSize(a.panel:getSize().width,h+a.titlePanel:getSize().height+x))
end
S[8373]=function(a)
a:clearData()
local b=ccc3(0x1d,0xd7,0xfd)
a.nameLabel:setColor(b)
local c=a.data.quality
if c==0 then
c=1
end
local d=ccc3(g.qualityColourConst.getColourByQualityId(c))
a.panel_copy:setVisible(false)
a.panel_legion_copy:setVisible(false)
local e=true
local f=false
local h=false
local i=false
local j=""
if a.data["guild_name"]and string.len(a.data["guild_name"])>0 then
j=string.format("[%s]",a.data["guild_name"])
end
local k=""
if a.proxy.rankTabIndex==1 then
a.zhanLiImg:setVisible(false)
a.numLabel:setVisible(true)
a.nameLabel:setText(j)
a.name2Label:setText(" ")
k=lang("translate_3631")
a.numLabel:setText(a.data.points)
e=false
f=true
elseif a.proxy.rankTabIndex==2 then
local l=g.util:getPlatformNameByID_2(a.data["server_id"])
a.nameLabel:setText(string.format("%s%s",a.data["uname"],l))
k=lang("translate_3632")
a.name2Label:setText(" ")
a.numLabel:setText(a.data.points)
a.zhanLiImg:setVisible(false)
a.numLabel:setVisible(true)
a.nameLabel:setColor(d)
else
a.zhanLiImg:setVisible(false)
a.numLabel:setVisible(true)
a.nameLabel:setText(j)
a.name2Label:setText(lang("translate_3811"))
k=lang("translate_3812")
a.numLabel:setText(a.data.points)
e=false
f=true
end
a._lb_des:setText(k)
a._lb_des:setPositionX(198)
a.numLabel:setPositionX(250)
if e then
a:setHeadImage()
else
a:_removeHeadImage()
end
a._img_legion_head:setVisible(f)
if f then
local m=g.databaseManager.clanIconReader:getIconPathById(a.data["guild_icon"])
if m then
a._img_legion_head:setScale(0.55)
a._img_legion_head:loadTexture(m)
end
end
local n=e or f
a.headIcon:setVisible(n)
a._lst_is_send=true
end
S[8374]=function(a,b)
local c=0
local d={}
for e,f in pairs(b)do
if f["to_evolve_tid"]then
local h,i,j,k=a:rebornEvolveArm({f})
c=c+i
d=a:combineMap(j,d)
local l=g.itemFactory:getRecord(k)
l.dbItem=l
l.reinforce_level=f.reinforce_level
l.progress_exp=f.progress_exp
l.reinforce_cost=f.reinforce_cost
l.star_level_index=f.star_level_index
l.to_red_tid=f.to_red_tid
l.runeId=f.runeId
f=l
end
if f.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_RED then
local m,n,o,p=a:rebornRedArm({f})
c=c+n
d=a:combineMap(o,d)
local q=g.itemFactory:getRecord(p)
q.dbItem=q
q.reinforce_level=f.reinforce_level
q.progress_exp=f.progress_exp
q.reinforce_cost=f.reinforce_cost
q.runeId=math.min(f.runeId,a:getRuneIdMaxByQuality(q.dbItem.quality))
local r,s=a:rebornArmGetReward({q})
c=c+r
for t,u in ipairs(s)do
if u[2]>0 then
if d[u[1]]then
d[u[1]]=d[u[1]]+u[2]
else
d[u[1]]=u[2]
end
end
end
local v=a:rebornArmRuneBeyond(q)
for w,x in pairs(v)do
d[w]=(d[w]or 0)+x
end
else
local y,z=a:rebornArmGetReward({f})
c=c+y
for A,B in ipairs(z)do
if B[2]>0 then
if d[B[1]]then
d[B[1]]=d[B[1]]+B[2]
else
d[B[1]]=B[2]
end
end
end
local C=a:rebornArmRuneBeyond(f)
for D,E in pairs(C)do
d[D]=(d[D]or 0)+E
end
end
end
return c,d
end
S[8375]=function(a)
if not a._data then
return
end
local b=a._data.legion_id
local c=ccc3(0x1d,0xd7,0xfd)
local d=a._data.quality
if d==0 then
d=1
end
local e=ccc3(g.qualityColourConst.getColourByQualityId(d))
a._lb_name:setColor(c)
local f=true
local h=false
local i=false
a._panel_copy:setVisible(false)
a._panel_legion_copy:setVisible(false)
if a._data["rank"]>0 then
a._panel_rank:setVisible(true)
a._lb_my_rank:setText(a._data["rank"])
a._img_no_rank:setVisible(false)
else
a._panel_rank:setVisible(false)
a._img_no_rank:setVisible(true)
end
local j=" "
local k=""
if a._data["guild_name"]and string.len(a._data["guild_name"])>0 then
k=string.format("[%s]",a._data["guild_name"])
end
local l=lang("translate_3631")
if a.proxy.rankTabIndex==1 then
a._lb_name:setText(k)
i=true
f=false
else
l=lang("translate_3632")
a._lb_name:setText(a._data["uname"])
a._lb_name:setColor(e)
end
if not a._data["points"]then
a._lb_power:setText(" ")
l=""
else
a._lb_power:setText(tostring(a._data["points"]))
end
h=false
a._lb_des:setText(l)
a._lb_des:setPositionX(285)
a._lb_power:setPositionX(337)
a._lb_praise:setText(j)
a._img_force:setVisible(h)
if h then
local m="public_word_duel_zhanli"
if g.ranklistConst.LEGION_BATTLE_GONGXIAN==a._type then
m="public_word_zhougongxian"
end
local n=string.format("%s%s.png",g.resPathConst.PublicWordSource,m)
a._img_force:loadTexture(n)
end
if f then
a:setHeadImage()
else
a:removeHeadImage()
end
a._img_legion_head:setVisible(i)
if i then
local o=g.databaseManager.clanIconReader:getIconPathById(a._data["guild_icon"]or 1)
if o then
a._img_legion_head:setScale(0.55)
a._img_legion_head:loadTexture(o)
end
end
local p=f or i
a._img_icon:setVisible(p)
end
S[8376]=function(a)if a.panel and not a.panel:isVisible()then return end local b=a.item.progress_level+1 if a.item:getProgressMax()==a.item.progress_level then a.lb_num1:setVisible(false)a.slot_1 ._ui:setVisible(false)a.lb_num2:setVisible(false)a.slot_2 ._ui:setVisible(false)return end a.item_id_1,a.item_id_2=a.record.progress_item_cost[b][1],a.record.progress_item_cost[b][2]local c,d=a.record.progress_item_cost_number[b][1],a.record.progress_item_cost_number[b][2]a.slot_1:addContent(a.item_id_1)a.lb_name1:setText(g.priceIconFactory:getPriceNameByTypeAndID(4,a.item_id_1))a.lb_name1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(4,a.item_id_1))))local e=g.mainData.bagData:getNumByTempId(a.item_id_1)a.lb_num1:setText(string.format("%s/%s",e,c))local f=e<c a.slot_1:setIconOpacity(f)if f then a.lb_num1:setColor(ccc3(0xdc,0x37,0x37))else a.lb_num1:setColor(ccc3(0xce,0xba,0xad))end if d>0 then a.slot_2:addContent(a.item_id_2)a.lb_name2:setText(g.priceIconFactory:getPriceNameByTypeAndID(4,a.item_id_2))a.lb_name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(4,a.item_id_2))))a.slot_2 ._ui:setVisible(true)local h=g.mainData.bagData:getNumByTempId(a.item_id_2)a.lb_num2:setText(string.format("%s/%s",h,d))local i=h<d a.lb_num2:setVisible(true)a.slot_2:setIconOpacity(i)a.slot_2 ._ui:setVisible(true)if i then a.lb_num2:setColor(ccc3(0xdc,0x37,0x37))else a.lb_num2:setColor(ccc3(0xce,0xba,0xad))end else a.slot_2 ._ui:setVisible(false)a.lb_num2:setVisible(false)end end
S[8377]=function(a,b,c)
a._container:removeAllChildrenWithCleanup(true)
local d=#b.gift_ids
local e=0
local f=150
local h=a:_getGiftNum(b)
if(h==0)then
local i=Label:create()
i:setColor(ccc3(0xec,0xd7,0xb7))
i:setFontSize(22)
i:setAnchorPoint(ccp(0.5,1))
a._container:addChild(i)
i:setText(lang("heroFormation_4"))
e=e+35
i:setPosition(ccp(225,e))
e=e+20
a.titlePanel:setPositionY(e)
local j=10
local k,l=a.panel:getSize().width,e+a.titlePanel:getSize().height
a:setSize(CCSize(k,l+j))
return
end
for m=d,1,-1 do
local n=b.gift_ids[m]
local o,p=n[1],n[2]
local q,r=a:_getColor(o<=c)
local s=g.databaseManager.herogiftReader:getRowById(p)
local t=a:_creatLabelName(r,s["name"])
a._container:addChild(t)
local u=nil
if(s["special_gift"]==1)then
u=ImageView:create()
u:loadTexture("jsonUI/publicSource/bg/public_bg_tianfudi.png")
a._container:addChild(u)
u:setAnchorPoint(ccp(0,1))
end
local v=s.des or lang("heroFormation_2")
local w=string.format("<tp=1,c=%s,fs=22,>%s@|",q,v)
if(o>c)then
w=string.format("<tp=1,c=ffc85c,fs=22,>"..lang("hero_attr_content_gift_1").."@|",o)..w
end
w="<>"..w
local x=a:_creatLabelDes(w)
a._container:addChild(x)
e=e+x:getTextHeight()+7
t:setPosition(ccp(35,e))
x:setPosition(ccp(f,e))
if(u)then
u:setPosition(ccp(-7,e+5))
end
end
e=e+3
a.titlePanel:setPositionY(e)
local y=10
a:setSize(CCSize(a.panel:getSize().width,e+a.titlePanel:getSize().height+y))
end
S[8378]=function(a)
a.panel=g.baseJsonUI:new("UI_crossServer_robGrain_group_cell1")
a:addChild(a.panel)
a.lb_passengerNum=a.panel:getUIByName("Label_rob_des")
a.btn_carriage=a.panel:getUIByName("Button_carriage")
a.img_carriage=a.panel:getUIByName("Image_carriage")
a.img_leaderHeadIconBg=a.panel:getUIByName("Image_17")
a._listViewLeaderHeadIcon=ListViewWithBaseCellAdapter:new()
a._listViewLeaderHeadIcon:regUI(a.panel:getUIByName("ListView_avatarShow"),nil,SIZE[CELL_SIZE_HEAD_LEADER],0,1,SIZE[CELL_SIZE_HEAD_LEADER])
a._listViewLeaderHeadIcon:regCellCreater(function()
local b=a:createHeadIconCell(true)
return b
end,a)
a.img_leaderRewardBg=a.panel:getUIByName("Image_chetouBg")
a._listViewLeaderReward=ListViewWithBaseCellAdapter:new()
a._listViewLeaderReward:regUI(a.panel:getUIByName("ListView_chetou"),nil,SIZE[CELL_SIZE_REWARD],6,1,SIZE[CELL_SIZE_REWARD])
a._listViewLeaderReward:regCellCreater(function()
local b=a:createRewardCell(LEADER)
return b
end,a)
for b=1,3 do
a["img_carriageHeadIconBg"..b]=a.panel:getUIByName("Image_avatar"..b)
a._listViewPassengerHeadIconTab[b]=ListViewWithBaseCellAdapter:new()
a._listViewPassengerHeadIconTab[b]:regUI(a.panel:getUIByName("ListView_avatarShow"..b),nil,SIZE[CELL_SIZE_HEAD_PASSENGER],10,1,SIZE[CELL_SIZE_HEAD_PASSENGER])
a._listViewPassengerHeadIconTab[b]:regCellCreater(function()
local c=a:createHeadIconCell(false,b)
return c
end,a)
if b<3 then
a["img_carriageRewardBg"..b]=a.panel:getUIByName("Image_chexiangBg"..b)
a._listViewPassengerRewardTab[b]=ListViewWithBaseCellAdapter:new()
a._listViewPassengerRewardTab[b]:regUI(a.panel:getUIByName("ListView_rewardShow"..b),nil,SIZE[CELL_SIZE_REWARD],6,1,SIZE[CELL_SIZE_REWARD])
a._listViewPassengerRewardTab[b]:regCellCreater(function()
local c=a:createRewardCell(PASSENGER,b)
return c
end,a)
end
end
a:regBtnTouchEvent("Button_carriage",function()
if not a._isLeader then
local b=a._dataClass._curTempNewCartType
local c=a._dataClass._tempNewCartInfo[b]
a._proxy:getInviteListRequest(2,c.id,c.cart_tid,a._carriageIndex)
else
g.alertSuspend:showAlert(lang("translate_3938"))
end
end)
end
S[8379]=function(a,b)
local c=0
for d,e in pairs(b)do
for f,h in pairs(e)do
local i=0
for j,k in pairs(h[1])do
i=i+1
end
for l,m in pairs(h[2])do
i=i+1
end
c=c+math.ceil((i)/2)+1
end
end
local n=c*_labelHeight+_titleHeight+_bottomHeight
local o=n-a.panel_title:getSize().height+10
a.panel_title:setPositionY(o)
a:setSize(CCSizeMake(a.panel:getSize().width,n))
a.panel:setSize(CCSizeMake(a.panel:getSize().width,n))
local p=o
for q,r in pairs(b)do
for s,t in ipairsByKey(r)do
local u=g.databaseManager.suitReader:getRowById(q)
local v=u.name..s..lang("zyl_bag_49")
local w=1
local x=Label:create()
x:setFontSize(22)
x:setColor(ccc3(0x2f,0xf1,0x35))
x:setAnchorPoint(ccp(0,0))
x:setSize(CCSizeMake(390,30))
x:setPosition(ccp(0,p-_labelHeight*w))
x:setText(v)
a:addChild(x)
for y=1,2 do
for z,A in ipairs(t[y])do
local B=Label:create()
B:setFontSize(22)
B:setColor(ccc3(0x2f,0xf1,0x35))
B:setAnchorPoint(ccp(0,0))
B:setSize(CCSizeMake(390,30))
v=(y==2 and lang("translate_1060")or"")..g.databaseManager.affixReader:getRowById(A[1])["display_name"]..": +"..g.databaseManager.affixReader:getShowValue(A[1],A[2]).."   "
B:setPosition(ccp((w+1)%2*200+30,p-_labelHeight*math.ceil((w)/2+1)))
B:setText(v)
a:addChild(B)
w=w+1
end
end
p=p-_labelHeight*math.ceil((w+1)/2)
end
end
end
S[8380]=function(a,b)
local c=g.itemFactory:getRecord(b)
local d=ArmFragmentDetailCell:new()
d:setData(c["base_ids"])
a.listView:pushBackCustomItem(d)
local e=ArmFragmentDetailCell:new()
e:setData(c["grow_ids"],lang("zyl_bag_33"))
a.listView:pushBackCustomItem(e)
if c.suit_id then
local f=c["suit_id"]
local h=g.databaseManager.suitReader:getRowById(f)
local i=ArmDetailSuitCell:new()
local j,k=a:getSuitAttr(b)
i:setData(j,h.suit_items,k,4)
a.listView:pushBackCustomItem(i)
end
if#c.strength_gift>0 then
local l=TreasureGiftPanel:new()
local m=c.strength_gift[#c.strength_gift][1]
l:setData(c.strength_gift,lang("zyl_bag_34"),m,lang("zyl_bag_40"))
a.listView:pushBackCustomItem(l)
end
if#c.advanced_gift>0 then
local n=TreasureGiftPanel:new()
local o=c.advanced_gift[#c.advanced_gift][1]
n:setData(c.advanced_gift,lang("zyl_bag_35"),o,lang("zyl_bag_38"))
a.listView:pushBackCustomItem(n)
end
if(ArmConst.isArm(c["type"])and c["quality"]>=6)then
local p=c.star_gift[#c.star_gift][1]
local q=ArmStarGiftCell:new()
q:setData(c,p)
a.listView:pushBackCustomItem(q)
end
local r=c.gold_gift
if(r and#r>0)then
local s=r[#r][1]
local t=ArmGoldAttrItemGift:new()
t:setData(r,s)
a.listView:pushBackCustomItem(t)
end
local u=c.darkGold_gift
if(u and#u>0)then
local v=u[#u][1]
local w=ArmDarkGoldAttrItemGift:new()
w:setData(u,v)
a.listView:pushBackCustomItem(w)
end
if(ArmConst.isArm(c["type"])and c["quality"]>=6)then
local x=ArmStarMasterCell:new()
x:setData(nil,5)
a.listView:pushBackCustomItem(x)
end
local y=ArmDetailInfoCell:new()
y:setData(c.des or"")
a.listView:pushBackCustomItem(y)
end
S[8381]=function(a)
a.panel_cost:setVisible(false)
a.panel_stargift:setVisible(false)
if(ArmConst.isArm(a.arm.type))then
local b={1,4,5,9}
local c,d=a.arm["star_rank"],a.arm["star_level"]
local e=a.arm:getStarAttrMapTemp(a.arm["star_rank"],a.arm["star_level_index"])
for f=1,4 do
a["label_name_attr"..f]:setVisible(false)
a["label_attr_num"..f]:setVisible(false)
a["label_name_attrAfter"..f]:setVisible(false)
a["label_attrAfter_num"..f]:setVisible(false)
end
local h=0
for i,j in ipairs(b)do
local k=e[j]
if(k>0)then
h=h+1
a["label_name_attr"..h]:setVisible(true)
a["label_attr_num"..h]:setVisible(true)
a["label_name_attr"..h]:setText(g.databaseManager.affixReader:getRowById(j)["display_name"]..":")
a["label_attr_num"..h]:setText(k)
end
end
a.label_lv:setText(string.format(lang("translate_1037"),a.arm["star_rank"],a.arm["star_level"]))
a.label_lvAfter2:setText(lang("armRed_4"))
a._star1:setStarNum(a.arm["star_rank"])
a._star2:setStarNum(a.arm["star_rank"])
else
a.label_lv:setText(a.arm["star_level"])
a.label_lvAfter2:setText(lang("armRed_4"))
a._star1:setStarNum(a.arm["star_level"])
a._star2:setStarNum(a.arm["star_level"])
for l=1,4 do
local m=a.arm["dbItem"]["star_add"][l]
if(m)then
a["label_name_attr"..l]:setVisible(true)
a["label_attr_num"..l]:setVisible(true)
a["label_name_attr"..l]:setText(g.databaseManager.affixReader:getRowById(m[1])["display_name"]..":")
a["label_attr_num"..l]:setText(m[2]*a.arm["star_level"])
else
a["label_name_attr"..l]:setVisible(false)
a["label_attr_num"..l]:setVisible(false)
end
a["label_name_attrAfter"..l]:setVisible(false)
a["label_attrAfter_num"..l]:setVisible(false)
end
end
end
S[8382]=function(a,b,c,d)
local e=g.databaseManager.suitReader:getRowById(d).name
local f=0
for h,i in pairs(b)do
local j=1
for k,l in pairs(i)do
j=j+1
end
f=f+j
end
local m=f*_labelHeight+_titleHeight+_bottomHeight
local n=m-a.panel_title:getSize().height+10
a.panel_title:setPositionY(n)
a:setSize(CCSizeMake(a.panel:getSize().width,m))
a.panel:setSize(CCSizeMake(a.panel:getSize().width,m))
local o=n
for p,q in ipairsByKey(b)do
local r=e..p..lang("zyl_bag_49")
local s=1
local t=Label:create()
t:setFontSize(22)
t:setColor(ccc3(0xce,0xba,0xad))
t:setAnchorPoint(ccp(0,0))
t:setSize(CCSizeMake(390,30))
t:setPosition(ccp(20,o-_labelHeight*1))
t:setText(r)
a:addChild(t)
local u
if type(c)=="number"then
u=c>=p
else
u=c[p]
end
if u then
t:setColor(ccc3(0x42,0xcd,0x46))
else
t:setColor(ccc3(0xce,0xba,0xad))
end
for v=1,2 do
for w,x in ipairs(q[v])do
s=s+1
local y=Label:create()
y:setFontSize(22)
y:setColor(ccc3(0xce,0xba,0xad))
y:setAnchorPoint(ccp(0,0))
y:setSize(CCSizeMake(390,30))
r=(v==2 and lang("translate_1060")or"")..g.databaseManager.affixReader:getRowById(x[1])["display_name"]..": +"..g.databaseManager.affixReader:getShowValue(x[1],x[2]).."   "
y:setPosition(ccp(70,o-_labelHeight*(s)))
y:setText(r)
a:addChild(y)
if u then
y:setColor(ccc3(0x42,0xcd,0x46))
else
y:setColor(ccc3(0xce,0xba,0xad))
end
end
end
o=o-_labelHeight*s
end
end
S[8383]=function(a)local b=g.databaseManager.normalInfoReader:getIdsByType(g.itemConsts.NORMAL_ARM_EXP)local function c(b,c)local d=b:getTag()a._cur_material_id=d if c==TOUCH_EVENT_BEGAN then a._used_num=nil if(a._arm.dbItem.if_progress or 0)==1 then if not a._is_touched then if not a._timer then a:timeUpdate()a._timer=g.timerManager:addMsTimer(function()a:timeUpdate()end,300)end end a._is_touched=true else g.alertSuspend:showAlert(lang"cannot_advance")end elseif c==TOUCH_EVENT_ENDED then a:endTimeUpdate()elseif c==TOUCH_EVENT_CANCELED then a:endTimeUpdate()end end local d=b or{}local e=10 local f=77 local h=#b local i=ccp(190-f*h*.5-e*1.5,10)local j=false for k,l in pairs(b)do local m=a._marterial_items[l]local n=a._marterial_nums[l]if not m then local o=TemplateItem:new()o:initData(l)m=BaseItemIcon:new()m:setItemInfo(o,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_77)a._marterial_items[l]=m i.x=i.x+e+f m:setTag(l)m:addTouchEventListener(c)local p=a.panel:getUIByName("Image_cost"..k)local q=m:getSize()m:setPosition(ccp(-q.width*.5,-q.height*.5))p:addChild(m,1)local r=a.panel:getUIByName("Label_add"..k)local s=g.databaseManager.normalInfoReader:getProgressExpById(l)r:setText("+"..s)end local t=g.mainData.bagData:getNumByTempId(l)if not n then n=t a._marterial_nums[l]=n else n=math.min(n,t)a._marterial_nums[l]=n end local u=m.lblIconNum if n>0 then g.util:shader(m,0,true)u:setColor(ccc3(255,255,255))else g.util:shader(m,1,true)u:setColor(ccc3(0xfe,0x1a,0x0e))end m:setTouchEnabled(true)m:setLabel(tostring(n))end end
S[8384]=function(a,b)
a._container:removeAllChildrenWithCleanup(true)
local c=a.lastY_init
local d=105
local e=50
local f=22
local h=15
local i=b["com_atk"]
local j=b["angry_atk"]
if(a.heroInfo)then
i=a.heroInfo:getCommonSkill()
j=a.heroInfo:getAngrySkill()
end
local k=ImageView:create()
k:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_nu"))
a._container:addChild(k)
k:setAnchorPoint(ccp(0,0.5))
local l=g.databaseManager.skillReader:getRowById(j)
local m=string.format("[%s]",l.name)
local n
if a.heroInfo and a.heroInfo:isDarkGoldMax()then
n=a:getDarkGoldHeroJointSkillDes(l)
else
n=a:getSkillDes(l)
end
local o=string.format("<tp=1,c=bfa275,fs=22,><>%s %s@|",m,n)
local p,q=g.richTextUtil:hypertextToTable(o)
a._desclabel=g.richTextUtil:createRichTextFromTable(p,CCSize(a._container:getSize().width-e-h,0),q)
a._desclabel:setAnchorPoint(ccp(0,0))
a._container:addChild(a._desclabel)
c=c+a._desclabel:getTextHeight()+10
a._desclabel:setPosition(ccp(e,c))
k:setPositionY(c-f/2)
k=ImageView:create()
k:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_pu"))
a._container:addChild(k)
k:setAnchorPoint(ccp(0,0.5))
c=c+5
if c<50 then
c=50
end
l=g.databaseManager.skillReader:getRowById(i)
n=a:getSkillDes(l)
o=string.format("<tp=1,c=bfa275,fs=22,><>[%s] %s@|",l["name"],n)
p,q=g.richTextUtil:hypertextToTable(o)
a._desclabel=g.richTextUtil:createRichTextFromTable(p,CCSize(a._container:getSize().width-e-h,0),q)
a._desclabel:setAnchorPoint(ccp(0,0))
a._container:addChild(a._desclabel)
c=c+a._desclabel:getTextHeight()+5
a._desclabel:setPosition(ccp(e,c))
k:setPositionY(c-f/2)
end
S[8385]=function(a)
UIEffectUtil:playScaleToAndFadeIn(a.title,134,143,2.7)
UIEffectUtil:playFadeIn(a.image_shadow,122,125)
if(a.haveGift)then
UIEffectUtil:playFadeIn(a.image_bg_des,316,321)
UIEffectUtil:playFadeIn(a.label_unlock,316,321)
local b=function()
a._dialogLbl:setText(a.des)
end
UIEffectUtil:delayDoCallback(a.label_des,321,b)
end
UIEffectUtil:playFadeIn(a.image_bg_attr,146,175,nil)
UIEffectUtil:playFadeIn(a.labelName1,160,166)
UIEffectUtil:playFadeIn(a.labelName2,160,166)
UIEffectUtil:playFadeIn(a._image_point,160,166)
UIEffectUtil:playFadeInAndMoveTo(a.panel_attr1,175,182,-40,nil,function()AudioEngine.playEffectByID(413)end)
UIEffectUtil:playFadeInAndMoveTo(a.panel_attr2,180,187,-40)
UIEffectUtil:playFadeInAndMoveTo(a.panel_attr3,185,192,-40)
UIEffectUtil:playFadeInAndMoveTo(a.panel_attr4,190,197,-40)
a.panel_add:setVisible(false)
local c,d=a.panel_add:getPosition()
a.panel_add:setPosition(ccp(c,d-40))
if a.attr_add then
local e=function()
a.panel_add:setVisible(true)
if not a.label_dengji.no then
a.label_dengji:setVisible(true)
end
if not a.label_lv_before.no then
a.label_lv_before:setVisible(true)
end
if not a.label_lv_after.no then
a.label_lv_after:setVisible(true)
end
end
local f=CCArray:create()
f:addObject(CCDelayTime:create(206/60))
f:addObject(CCCallFunc:create(e))
f:addObject(CCSpawn:createWithTwoActions(CCFadeIn:create(7/60),CCMoveBy:create(7/60,ccp(0,55))))
f:addObject(CCMoveBy:create(5/60,ccp(0,-22)))
f:addObject(CCMoveBy:create(3/60,ccp(0,7)))
f:addObject(CCCallFunc:create(function()a:playLabelRoll()end))
a.panel_add:runAction(CCSequence:create(f))
end
UIEffectUtil:delayDoCallback(a.panel,112,function()g.motionManager:shakeScreen(a.panel:getParent(),2,1,2/60,1,nil)end)
end
S[8386]=function(a)
a.panel=g.baseJsonUI:new("UI_jewel_gold_preview")
a.panel:getUIByName("Panel_2"):setTouchEnabled(false)
a.panel:getUIByName("Image_bg2"):setTouchEnabled(true)
a:addWidget(a.panel)
a._lb_name=a.panel:getUIByName("Label_jewelname")
a.listView=a.panel:getUIByName("ListView_newjewel_des")
a._panel_arm=a.panel:getUIByName("Panel_jewel")
local b=lang("translate_1901")
local c=a.panel:getUIByName("Label_title")
c:setText(b)
local d=""
local e=nil
if a.arm:isGoldMax()then
d=a.arm["dbItem"]["name"]
e=a.arm["dbItem"]["id"]
else
local f=a.arm["dbItem"]["gold_id"]
local h=g.itemFactory:getRecord(f)
d=h["name"]
e=h["id"]
end
a._lb_name:setText(d)
local i=ccc3(g.qualityColourConst.getColourByQualityId(7))
a._lb_name:setColor(i)
a:addArmIcon(e)
if ArmConst.isArm(a.arm.type)then
a:initArmAttr(e)
else
if a.arm["dbItem"]["gold_gift"]and#a.arm["dbItem"]["gold_gift"]>0 then
local j=ArmGoldAttrItemGift:new()
j:setData(a.arm["dbItem"]["gold_gift"])
a.listView:pushBackCustomItem(j)
end
if(ArmConst.isPet(a.arm.type))then
local k=a.arm.dbItem.gold_skill
if k then
local l=PetGoldItemSkill:new()
l:setData({k})
a.listView:pushBackCustomItem(l)
end
end
local m=ArmJiBanPanel:new()
local n=lang("ui_226")
if(ArmConst.isAwake(a.arm.type))then
n=lang("arm_17")
local o=a.arm["dbItem"]["gold_union"]
m:setData(o,n)
a.listView:pushBackCustomItem(m)
elseif(ArmConst.isTreasure(a.arm.type))then
n=lang("translate_642")
local p={}
if a.arm:isGoldMax()then
p=a.arm["dbItem"]["union_hero"]
else
local q=g.itemFactory:getRecord(a.arm["dbItem"]["gold_id"])
p=q["union_hero"]
end
m:setData(p,n)
a.listView:pushBackCustomItem(m)
end
end
end
S[8387]=function(a,b)
local c=b[1]
local d={}
local e=c["record"]["hero_colorGold_beforeId"]
if c:isUpColorGold()then
local f=a:getRebornUpColorGoldItem({c})
d=a:combineMap(f,d)
end
local h={}
local i=0
local j=c.record.progress_id
local k
local l=g.databaseManager.heroColorGoldUpReader:getRowById(1).progress_level
for m=c.evolve_level,l,-1 do
local n=g.databaseManager.heroProgressReader:getRowById(j[m])
local o=n.progress_item_cost
local p=n.progress_copper_cost or 0
if d[o[1][1]]==nil then
d[o[1][1]]=o[1][2]
else
d[o[1][1]]=d[o[1][1]]+o[1][2]
end
if o[2]then
if d[o[2][1]]==nil then
d[o[2][1]]=o[2][2]
else
d[o[2][1]]=d[o[2][1]]+o[2][2]
end
end
if n.progress_new_item_id and#n.progress_new_item_id>0 then
local q=n.progress_new_item_id
if d[q[1][1]]==nil then
d[q[1][1]]=q[1][2]
else
d[q[1][1]]=d[q[1][1]]+q[1][2]
end
end
local r=n.progress_hero_cost
if#r>0 then
if h[r[1][1]]==nil then
h[r[1][1]]=r[1][2]
else
h[r[1][1]]=h[r[1][1]]+r[1][2]
end
end
i=i+p
k=m
end
local s=a:itemComposeTable(d,a:heroDecompose(h),0)
if i>0 then
table.insert(s,{g.priceTypeConst.COPPER,0,i})
end
table.insert(s,{g.priceTypeConst.HERO,e,1,["is_awake_hero"]=false})
return s,k
end
S[8388]=function(a)
if not a._data then
return
end
local b=a._data.legion_id
local c=ccc3(0x1d,0xd7,0xfd)
local d=a._data.quality
if d==0 then
d=1
end
local e=ccc3(g.qualityColourConst.getColourByQualityId(d))
a._lb_name:setColor(c)
local f=true
local h=false
local i=false
a._panel_copy:setVisible(false)
a._panel_legion_copy:setVisible(false)
if a._data["rank"]>0 then
a._panel_rank:setVisible(true)
a._lb_my_rank:setText(a._data["rank"])
a._img_no_rank:setVisible(false)
else
a._panel_rank:setVisible(false)
a._img_no_rank:setVisible(true)
end
local j=" "
local k=""
if a._data["guild_name"]and string.len(a._data["guild_name"])>0 then
k=string.format("[%s]",a._data["guild_name"])
end
local l=lang("translate_457")
if a.proxy.rankTabIndex==1 then
a._lb_name:setText(k)
i=true
f=false
a._lb_power:setText(a._data["total_points"]or 0)
elseif a.proxy.rankTabIndex==2 then
l=lang("translate_3769")
a._lb_name:setText(a._data["uname"])
a._lb_power:setText(a._data["points"]or 0)
else
l=lang("translate_3770")
a._lb_name:setText(k)
i=true
f=false
a._lb_power:setText(g.timeUtil:getTimeString(a._data.duration or 0))
end
h=false
a._lb_des:setText(l)
a._lb_des:setPositionX(285)
a._lb_power:setPositionX(337)
a._lb_praise:setText(j)
a._img_force:setVisible(h)
if h then
local m="public_word_duel_zhanli"
if g.ranklistConst.LEGION_BATTLE_GONGXIAN==a._type then
m="public_word_zhougongxian"
end
local n=string.format("%s%s.png",g.resPathConst.PublicWordSource,m)
a._img_force:loadTexture(n)
end
if f then
a:setHeadImage()
else
a:removeHeadImage()
end
a._img_legion_head:setVisible(i)
if i then
local o=g.databaseManager.clanIconReader:getIconPathById(a._data["guild_icon"]or 1)
if o then
a._img_legion_head:setScale(0.55)
a._img_legion_head:loadTexture(o)
end
end
local p=f or i
a._img_icon:setVisible(p)
end
S[8389]=function(a,b)
local c=b[1]
local d={}
local e=c["record"]["hero_gildGold_beforeId"]
if c:isUpGildGold()then
local f=a:getRebornUpGildGoldItem({c})
d=a:combineMap(f,d)
end
local h={}
local i=0
local j=c.record.progress_id
local k
local l=g.databaseManager.heroGildGoldUpReader:getRowById(1).progress_level
for m=c.evolve_level,l+1,-1 do
local n=g.databaseManager.heroProgressReader:getRowById(j[m])
local o=n.progress_item_cost
local p=n.progress_copper_cost or 0
if d[o[1][1]]==nil then
d[o[1][1]]=o[1][2]
else
d[o[1][1]]=d[o[1][1]]+o[1][2]
end
if o[2]then
if d[o[2][1]]==nil then
d[o[2][1]]=o[2][2]
else
d[o[2][1]]=d[o[2][1]]+o[2][2]
end
end
if n.progress_new_item_id and#n.progress_new_item_id>0 then
local q=n.progress_new_item_id
if d[q[1][1]]==nil then
d[q[1][1]]=q[1][2]
else
d[q[1][1]]=d[q[1][1]]+q[1][2]
end
end
local r=n.progress_hero_cost
if#r>0 then
if h[r[1][1]]==nil then
h[r[1][1]]=r[1][2]
else
h[r[1][1]]=h[r[1][1]]+r[1][2]
end
end
i=i+p
k=m
end
local s=a:itemComposeTable(d,a:heroDecompose(h),0)
if i>0 then
table.insert(s,{g.priceTypeConst.COPPER,0,i})
end
table.insert(s,{g.priceTypeConst.HERO,e,1,["is_awake_hero"]=false})
return s,k
end
S[8390]=function(a,b)
local c=b[1]
local d={}
local e=c["record"]["hero_trayGold_beforeId"]
if c:isUpTrayGold()then
local f=a:getRebornUpTrayGoldItem({c})
d=a:combineMap(f,d)
end
local h={}
local i=0
local j=c.record.progress_id
local k
local l=g.databaseManager.heroTrayGoldUpReader:getRowById(1).progress_level
for m=c.evolve_level,l+1,-1 do
local n=g.databaseManager.heroProgressReader:getRowById(j[m])
local o=n.progress_item_cost
local p=n.progress_copper_cost or 0
if d[o[1][1]]==nil then
d[o[1][1]]=o[1][2]
else
d[o[1][1]]=d[o[1][1]]+o[1][2]
end
if o[2]then
if d[o[2][1]]==nil then
d[o[2][1]]=o[2][2]
else
d[o[2][1]]=d[o[2][1]]+o[2][2]
end
end
if n.progress_new_item_id and#n.progress_new_item_id>0 then
local q=n.progress_new_item_id
if d[q[1][1]]==nil then
d[q[1][1]]=q[1][2]
else
d[q[1][1]]=d[q[1][1]]+q[1][2]
end
end
local r=n.progress_hero_cost
if#r>0 then
if h[r[1][1]]==nil then
h[r[1][1]]=r[1][2]
else
h[r[1][1]]=h[r[1][1]]+r[1][2]
end
end
i=i+p
k=m
end
local s=a:itemComposeTable(d,a:heroDecompose(h),0)
if i>0 then
table.insert(s,{g.priceTypeConst.COPPER,0,i})
end
table.insert(s,{g.priceTypeConst.HERO,e,1,["is_awake_hero"]=false})
return s,k
end
S[8391]=function(a)
if(a.arm:isDarkGoldMax())then
a.panel_item1:setVisible(false)
a.panel_item2:setVisible(false)
a._lb_copper:setVisible(false)
a._img_copper:setVisible(false)
return
end
local b=a.arm["dbItem"]["darkGold_cost"]
local c,d=a:getDarkGoldRankMax()
local e=a.arm.darkGold_rank*d+a.select_level
local f=a:getDarkGoldUpReader():getRowById(e)
local h
if a.arm.type==5 then
h=f["cost1_ma"]
else
h=f["cost1_yin"]
end
local i=false
if h and h[1]then
local j=ccc3(0xce,0xba,0xad)
if h[1][1]==g.priceTypeConst.ITEM then
local k,l=h[1][2],h[1][3]
a["slot_item1"]:addContent(k)
local m=g.mainData.bagData:getNumByTempId(k)
if(m<l)then
j=ccc3(0xdc,0x37,0x37)
i=true
end
a.label_num1:setText(string.format("%s/%s",m,l))
a["panel_item1"]:setVisible(true)
a.label_num1:setVisible(true)
end
a.label_num1:setColor(j)
else
a.panel_item1:setVisible(false)
a.label_num1:setVisible(false)
end
local n=f["cost2"]
if n and n[1]then
local o=ccc3(0xce,0xba,0xad)
local p,q=n[1][2],n[1][3]
a["slot_item2"]:addContent(p)
local r=g.mainData.bagData:getNumByTempId(p)
if(r<q)then
o=ccc3(0xdc,0x37,0x37)
i=true
end
a.label_num2:setText(string.format("%s/%s",r,q))
a["panel_item2"]:setVisible(true)
a.label_num2:setVisible(true)
a.label_num2:setColor(o)
else
a.panel_item2:setVisible(false)
a.label_num2:setVisible(false)
end
local s=f["coin"]
if s and s>0 then
a._img_copper:setVisible(true)
a._lb_copper:setVisible(true)
a._lb_copper:setText(s)
else
a._img_copper:setVisible(false)
a._lb_copper:setVisible(false)
end
if i then
a._btn_darkGold:setTitleText(lang("ui_203"))
else
a._btn_darkGold:setTitleText(lang("ui_1763"))
end
end
S[8392]=function(a,b,c)
super.setData(a,b,c)
a.index=c
local d=g.databaseManager.heroTitleReader:getRowById(b)
local e=heroTitleData.titleData[b]
local f=ccc3(g.qualityColourConst.getColourByQualityId(d.quality))
a.nameLab:setColor(f)
a.nameLab:setText(string.format(lang("translate_1833"),d.hero_name,d.name))
if d.show_type==1 then
a.profileLab:setVisible(true)
a.profileImg:setVisible(false)
a.profileLab:setText(d.name)
a.profileLab:setColor(g.util.getColorByString(d.colour))
elseif d.show_type==2 then
a.profileLab:setVisible(false)
a.profileImg:setVisible(true)
a.profileImg:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,d.large_pic))
elseif d.show_type==3 then
a.profileLab:setVisible(false)
a.profileImg:setVisible(false)
local h={}
h.type=g.modelConst.MT_NORMALEFFECT
h.motion_id=d.arma_file
h.path="common/"
a.armature=g.actionDisplayManager:getActionSprite(h)
a.armaturePnl:addNode(a.armature)
a.armature:playArmature(d.large_pic)
end
a.equipAttrLab:setText(string.format("%s",a:getStrByAttrList(d.equip_attr)))
a.openAttrLab:setText(a:getStrByAttrList(d.open_attr))
if e.time~=0 then
a:setFunctionBtn(3)
if e.equipTitleId then
a.equipShowBtn:setTouchEnabled(false)
g.util:shader(a.equipShowBtn,1,true)
else
a.equipShowBtn:setTouchEnabled(true)
g.util:shader(a.equipShowBtn,0,true)
end
if e.equipAttrTitleId then
a.equipAttrBtn:setTouchEnabled(false)
g.util:shader(a.equipAttrBtn,1,true)
a.equipAttrLab:setColor(ccc3(0xff,0xc8,0x5c))
else
a.equipAttrBtn:setTouchEnabled(true)
g.util:shader(a.equipAttrBtn,0,true)
a.equipAttrLab:setColor(ccc3(0xff,0xf8,0xd0))
end
a.openAttrLab:setColor(ccc3(0xff,0xc8,0x5c))
else
if e.data>=1 then
a:setFunctionBtn(2)
else
a:setFunctionBtn(1)
end
a.equipAttrLab:setColor(ccc3(0xff,0xf8,0xd0))
a.openAttrLab:setColor(ccc3(0xff,0xf8,0xd0))
end
end
S[8393]=function(a)
if a._carriageIndex==0 then
a._isLeader=true
else
a._isLeader=false
end
a.btn_carriage:setVisible(not a._isLeader)
a.lb_passengerNum:setVisible(not a._isLeader)
a.panel:getUIByName("Image_18"):setVisible(not a._isLeader)
a.img_leaderHeadIconBg:setVisible(false)
a.img_leaderRewardBg:setVisible(false)
for b=1,3 do
a["img_carriageHeadIconBg"..b]:setVisible(false)
if b<3 then
a["img_carriageRewardBg"..b]:setVisible(false)
end
end
local c=a._dataClass:getTempNewCartInfo(a._dataClass._curTempNewCartType)
local d=c.cart_tid
local e=a._dataClass:getCartConfigDataById(d)
local f
local g
local h
local i
local j
if a._isLeader then
if a._leaderHeadIcon~=nil then
a._leaderHeadIcon:removeFromParentAndCleanup(true)
a._leaderHeadIcon=nil
end
a._leaderHeadIcon=HeadIcon:new()
local k={
utid=a.data[1].utid,
size=SIZE[CELL_SIZE_HEAD_LEADER],
quality=a.data[1].quality,
fashionId=a.data[1].dress_id,
frameId=a.data[1].avatar,
}
a._leaderHeadIcon:setData(k)
a._leaderHeadIcon:setAnchorPoint(ccp(0.5,0.5))
a.img_carriage:loadTexture("gameImage/icon/"..e.icon_image..".png")
f=a.img_leaderHeadIconBg
f:addChild(a._leaderHeadIcon)
local l,m=a.panel:getUIByName("ListView_avatarShow"):getPosition()
a._leaderHeadIcon:setPosition(ccp(l,m))
h=a.img_leaderRewardBg
i=e.reward
j=a._listViewLeaderReward
else
local n=#a.data
local o=a._dataClass:getPassengerNumByCarriageId(a._carriageIndex)
a.lb_passengerNum:setText(string.format("%d/%d",n,o))
a.img_carriage:loadTexture("gameImage/icon/"..e.icon_image_chexiang..".png")
i=e["drop_id"..a._carriageIndex]
a._proxy:funcTip("乘客和奖励数据 "..a._carriageIndex,{n,i})
if n>0 then
f=a["img_carriageHeadIconBg"..n]
g=a._listViewPassengerHeadIconTab[n]
end
if#i==1 then
h=a["img_carriageRewardBg1"]
j=a._listViewPassengerRewardTab[1]
else
h=a["img_carriageRewardBg2"]
j=a._listViewPassengerRewardTab[2]
end
end
if f and#a.data>0 then
f:setVisible(true)
if g then
g:resetData(a.data)
end
end
if h then
h:setVisible(true)
j:resetData(i)
end
end
S[8394]=function(a)
if(a.arm:isDarkGoldMax())then
a.panel_item1:setVisible(false)
a.panel_item2:setVisible(false)
a._lb_copper:setVisible(false)
a._img_copper:setVisible(false)
return
end
local b,c=a:getDarkGoldRankMax()
local d=a.arm.darkGold_rank*c+a.select_level
local e=a.arm.dbItem
local f=e["darkGold_cost_item1"]
local h=e["darkGold_cost_num1"]
local i=false
if f then
local j=ccc3(0xce,0xba,0xad)
if true then
local k,l=f,h[d]
a["slot_item1"]:addContent(k)
local m=g.mainData.bagData:getNumByTempId(k)
if(m<l)then
j=ccc3(0xdc,0x37,0x37)
i=true
end
a.label_num1:setText(string.format("%s/%s",m,l))
a["panel_item1"]:setVisible(true)
a.label_num1:setVisible(true)
end
a.label_num1:setColor(j)
else
a.panel_item1:setVisible(false)
a.label_num1:setVisible(false)
end
local n=e["darkGold_cost_item2"]
local o=e["darkGold_cost_num2"]
if next(n)and c==a.select_level then
local p=ccc3(0xce,0xba,0xad)
local q,r=n[a.arm.darkGold_rank+1],o[a.arm.darkGold_rank+1]
a["slot_item2"]:addContent(q)
local s=require("game.modules.pet.PetProxy"):ins():getPetItemMaterialNum(q,a.arm)
if(s<r)then
p=ccc3(0xdc,0x37,0x37)
i=true
end
a.label_num2:setText(string.format("%s/%s",s,r))
a["panel_item2"]:setVisible(true)
a.label_num2:setVisible(true)
a.label_num2:setColor(p)
else
a.panel_item2:setVisible(false)
a.label_num2:setVisible(false)
end
local t=e["darkGold_cost_coin"]
if t and t>0 then
a._img_copper:setVisible(true)
a._lb_copper:setVisible(true)
a._lb_copper:setText(t)
else
a._img_copper:setVisible(false)
a._lb_copper:setVisible(false)
end
if a.can_up_darkGold then
if a.select_level>a.arm["darkGold_level"]+1 then
a._btn_darkGold:setVisible(false)
else
a._btn_darkGold:setVisible(true)
end
end
if i then
a._btn_darkGold:setTitleText(lang("ui_203"))
else
a._btn_darkGold:setTitleText(lang("ui_1763"))
end
end
S[8395]=function(a)
local b=a.item.star_level
local c=a.item.dbItem
local d=g.databaseManager.affixReader
a.star1:setStarNum(b-1)
a.star2:setStarNum(b)
local e
local f=c.angry_atk[b]
local h=c.angry_atk[b+1]
if h~=f then
e=h
end
if e then
a.haveGift=true
local i=g.databaseManager.skillReader:getRowById(e)
a.iconQuality=ImageView:create()
a.iconQuality:ignoreContentAdaptWithSize(false)
a.panel_skill:addChild(a.iconQuality)
a._frame=g.util:getColorBgPathByQuality(5)
a.iconQuality:loadTexture(a._frame)
a.iconQuality:setSize(CCSize(80,80))
a.iconQuality:setAnchorPoint(ccp(0.5,0.5))
a.iconQuality:setScale(0)
a.imgSkill=ImageView:create()
a.imgSkill:ignoreContentAdaptWithSize(false)
a.imgSkill:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,i["icon"]))
a.imgSkill:setSize(CCSize(80,80))
a.iconQuality:addChild(a.imgSkill)
a.imgSkill:setAnchorPoint(ccp(0.5,0.5))
a.label_unlock:setText(i["name"])
a.label_des:setText(" ")
a.des=a:getSkillDes(i,1)
else
a.panel_gift:setVisible(false)
end
local j=c.star_ids
a.attr_add={}
for k=1,4 do
local l=a[string.format("label_attrName%s",k)]
local m=a[string.format("label_attrBefore%s",k)]
local n=a[string.format("label_attrAfter%s",k)]
local o=a[string.format("label_num%s",k)]
local p=a[string.format("image_point%s",k)]
local q=a[string.format("image_add%s",k)]
local r=j[k]
if(r)then
local s=r[1]
local t=r[2]*(b-1)
local u=r[2]*b
local v=d:getName(s)..lang("translate_1153")
l:setText(v)
m:setText(t)
n:setText(u)
o:setText(0)
a.attr_add[k]=u-t
else
l:setVisible(false)
m:setVisible(false)
n:setVisible(false)
o:setVisible(false)
p:setVisible(false)
q:setVisible(false)
end
end
end
S[8396]=function(a,b,c)
super.setData(a,b,c)
a.buildInfo=b.buildInfo
a.doBattleBeginArmyDto=b.doBattleBeginArmyDto
a.guildsData=g.mainData.superMapMapData.guildsData
a.userData=g.mainData.superMapMapData.userData
a.userSelfInfo=a.userData:getSelfInfo()
a.leftUserData=a.userData:getUserData(a.doBattleBeginArmyDto.AtkUid)
a:setHeadImageLeft()
local d,e
if not a.doBattleBeginArmyDto:isPvE()then
a.rightUserData=a.userData:getUserData(a.doBattleBeginArmyDto.DefUid)
a:setHeadImageRight()
e=a.rightUserData.BaseUserInfo
local f=a.guildsData:getGuildInfoById(a.rightUserData.BaseUserInfo.GuildId).GuildName
local h=string.format("%s.s%s",a.rightUserData.BaseUserInfo.RoleName,a.rightUserData.BaseUserInfo.ServerId%10000)
a.Label_right_name:setText(h)
a.Label_right_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.rightUserData.BaseUserInfo.Quality)))
a.Label_right_tili_num:setText(a.rightUserData.BaseUserWarInfo.Energy)
a.Label_right_zhanli_num:setText(g.util.dealNumToWanStr(a.rightUserData.BaseUserInfo.Power))
a.Label_juntuan_right_name:setText(f)
a.Label_right_tili:setVisible(true)
a.Label_right_zhanli:setVisible(true)
else
local i=g.databaseManager.superMapCityReader:getRowById(a.buildInfo.BuildId)
local j=i.defendName
a.Label_right_name:setText(j)
a.Label_juntuan_right_name:setText(i.city_name)
a.Label_right_tili_num:setText(" ")
a.Label_right_zhanli_num:setText(" ")
a.Label_right_tili:setVisible(false)
a.Label_right_zhanli:setVisible(false)
a:setCityHead(i)
end
if not a._timeLblAdapter then
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_32,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
end
a:addTime()
local k=a.leftUserData.BaseUserInfo
local l=a.guildsData:getGuildInfoById(k.GuildId).GuildName
local m=string.format("%s.s%s",k.RoleName,k.ServerId%10000)
a.Label_left_name:setText(m)
a.Label_left_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(k.Quality)))
a.Label_juntuan_left_name:setText(l)
a.Label_left_zhanli_num:setText(g.util.dealNumToWanStr(k.Power))
a.Label_left_tili_num:setText(a.leftUserData.BaseUserWarInfo.Energy)
a.Label_left_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(k.Quality)))
d=a.leftUserData.BaseUserInfo
a:setMoreData(d,e)
end
S[8397]=function(a,b,c)
local d=b["dbItem"]["darkGold_open"]
if not d or d~=1 then
if(c)then
g.alertSuspend:showAlert(lang("translate_2471"))
end
return false
end
if b:isDarkGoldMax()then
if(c)then
g.alertSuspend:showAlert(lang("translate_2472"))
end
return false
end
local e=g.mainData.userdata.currentConfig["treasure_darkGold_limit"]
if b.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_GOLD then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2473")))
end
return false
end
if(b.progress_level<e[2]or b.reinforce_level<e[1])then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2474"),e[1],e[2]))
end
return false
end
local f=b.darkGold_level_attr_index+1
local h=g.databaseManager.treasureDarkGoldUpReader:getRowById(f).coin
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,h or 0,c)then
return false
end
local i=g.databaseManager.treasureDarkGoldUpReader:getRowById(f)
local j=i.progress_level
if(b.progress_level<j)then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_2475"),j))
end
return false
end
if b.type==5 then
if i.cost1_ma and i.cost1_ma[1]then
local k=i.cost1_ma[1][2]
local l=i.cost1_ma[1][3]
if l>g.mainData.bagData:getNumByTempId(k)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=k})
end
return false
end
end
else
if i.cost1_yin and i.cost1_yin[1]then
local m=i.cost1_yin[1][2]
local n=i.cost1_yin[1][3]
if n>g.mainData.bagData:getNumByTempId(m)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=m})
end
return false
end
end
end
if i.cost2 and i.cost2[1]then
local o=i.cost2[1][2]
local p=i.cost2[1][3]
if p>g.mainData.bagData:getNumByTempId(o)then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=o})
end
return false
end
end
return true
end
S[8398]=function(a)a.panel=g.baseJsonUI:new"UI_redArm_progress"a:addWidget(a.panel)a.labelName1=a.panel:getUIByName"Label_name1"a.labelName2=a.panel:getUIByName"Label_name2"g.util.addLabelStrokeHex(a.labelName1,"000000")g.util.addLabelStrokeHex(a.labelName2,"000000")a.title=a.panel:getUIByName"Image_title"a.image_bg_attr=a.panel:getUIByName"Image_bg_attr"a.image_shadow=a.panel:getUIByName"Image_shadow"a.label_unlock=a.panel:getUIByName"Label_unlock"a.image_bg_des=a.panel:getUIByName"Image_bg_des"a.label_des=a.panel:getUIByName"Label_des"a.panel_hero=a.panel:getUIByName"Panel_hero"a.panel_up=a.panel:getUIByName"Panel_up"a.panel_gift=a.panel:getUIByName"Panel_gift"g.util.addLabelStrokeHex(a.label_unlock,"5c3320")a._dialogLbl=DialogTyper:new()a._dialogLbl:regLabel(a.label_des)for b=1,4 do a[string.format("label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_attrName%s",b))a[string.format("label_attrBefore%s",b)]=a.panel:getUIByName(string.format("Label_attrBefore%s",b))a[string.format("label_attrAfter%s",b)]=a.panel:getUIByName(string.format("Label_attrAfter%s",b))a[string.format("image_point%s",b)]=a.panel:getUIByName(string.format("Image_point%s",b))a[string.format("label_num%s",b)]=a.panel:getUIByName(string.format("Label_num%s",b))a[string.format("image_add%s",b)]=a.panel:getUIByName(string.format("Image_add%s",b))end a.panel_attr1=a.panel:getUIByName"Panel_attr1"a.panel_attr2=a.panel:getUIByName"Panel_attr2"a.panel_attr3=a.panel:getUIByName"Panel_attr3"a.panel_attr4=a.panel:getUIByName"Panel_attr4"a.panel_add=a.panel:getUIByName"Panel_add"a.pl_star2=a.panel:getUIByName"Panel_star2"a.pl_star1=a.panel:getUIByName"Panel_star1"a.img_pointBig=a.panel:getUIByName"Image_pointBig"a.pl_star1_out=a.panel:getUIByName"Panel_panelStar1_out"a.star1=ArmRedStarView:new()a.star2=ArmRedStarView:new()a.star1:regUI(a.pl_star2,200,nil,0)a.star2:regUI(a.pl_star1,200,nil,0)a.image_giftUnlock2=a.panel:getUIByName"Image_giftUnlock2"a.label_stargift=a.panel:getUIByName"Label_stargift"a.image_line=a.panel:getUIByName"Image_line"a.label_xingji=a.panel:getUIByName"Label_xingji"end
S[8399]=function(a,b,c,d)
local e=g.databaseManager.suitReader:getRowById(d).name
local f=0
for h,i in pairs(b)do
local j=0
for k,l in pairs(i[1])do
j=j+1
end
for m,n in pairs(i[2])do
j=j+1
end
f=f+math.ceil((j)/2)+1
end
local o=f*_labelHeight+_titleHeight+_bottomHeight
local p=o-a.panel_title:getSize().height+10
a.panel_title:setPositionY(p)
a:setSize(CCSizeMake(a.panel:getSize().width,o))
a.panel:setSize(CCSizeMake(a.panel:getSize().width,o))
local q=p
for r,s in ipairsByKey(b)do
local t=e..r..lang("zyl_bag_49")
local u=1
local v=Label:create()
v:setFontSize(22)
v:setColor(ccc3(0xce,0xba,0xad))
v:setAnchorPoint(ccp(0,0))
v:setSize(CCSizeMake(390,30))
v:setPosition(ccp(0,q-_labelHeight*u))
v:setText(t)
a:addChild(v)
if c>=r then
v:setColor(ccc3(0x42,0xcd,0x46))
else
v:setColor(ccc3(0xce,0xba,0xad))
end
for w=1,2 do
for x,y in ipairs(s[w])do
local z=Label:create()
z:setFontSize(22)
z:setColor(ccc3(0xce,0xba,0xad))
z:setAnchorPoint(ccp(0,0))
z:setSize(CCSizeMake(390,30))
t=(w==2 and lang("translate_1060")or"")..g.databaseManager.affixReader:getRowById(y[1])["display_name"]..": +"..g.databaseManager.affixReader:getShowValue(y[1],y[2]).."   "
z:setPosition(ccp((u+1)%2*200+30,q-_labelHeight*math.ceil((u)/2+1)))
z:setText(t)
a:addChild(z)
if c>=r then
z:setColor(ccc3(0x42,0xcd,0x46))
else
z:setColor(ccc3(0xce,0xba,0xad))
end
u=u+1
end
end
q=q-_labelHeight*math.ceil((u+1)/2)
end
end
S[8400]=function(a,b)
a._container:removeAllChildrenWithCleanup(true)
local c=a.lastY_init
local d=105
local e=50
local f=22
local h=15
local i=b["com_atk"]
local j=b["angry_atk"]
if(a.heroInfo)then
i=a.heroInfo:getCommonSkill()
j=a.heroInfo:getAngrySkill()
end
local k=ImageView:create()
k:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_nu"))
a._container:addChild(k)
k:setAnchorPoint(ccp(0,0.5))
local l=g.databaseManager.skillReader:getRowById(j)
local m=string.format("[%s]",l.name)
local n
if a.heroInfo and a.heroInfo:isDarkGoldMax()then
n=a:getDarkGoldHeroJointSkillDes(l)
else
n=a:getSkillDes(l)
end
local o=string.format("<tp=1,c=bfa275,fs=22,><>%s %s@|",m,n)
local p,q=g.richTextUtil:hypertextToTable(o)
a._desclabel=g.richTextUtil:createRichTextFromTable(p,CCSize(a._container:getSize().width-e-h,0),q)
a._desclabel:setAnchorPoint(ccp(0,0))
a._container:addChild(a._desclabel)
c=c+a._desclabel:getTextHeight()+10
a._desclabel:setPosition(ccp(e,c))
k:setPositionY(c-f/2)
k=ImageView:create()
k:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_pu"))
a._container:addChild(k)
k:setAnchorPoint(ccp(0,0.5))
c=c+5
if c<50 then
c=50
end
l=g.databaseManager.skillReader:getRowById(i)
n=a:getSkillDes(l)
o=string.format("<tp=1,c=bfa275,fs=22,><>[%s] %s@|",l["name"],n)
p,q=g.richTextUtil:hypertextToTable(o)
a._desclabel=g.richTextUtil:createRichTextFromTable(p,CCSize(a._container:getSize().width-e-h,0),q)
a._desclabel:setAnchorPoint(ccp(0,0))
a._container:addChild(a._desclabel)
c=c+a._desclabel:getTextHeight()+5
a._desclabel:setPosition(ccp(e,c))
k:setPositionY(c-f/2)
c=c+a.gapY_titlePanel
a.titlePanel:setPositionY(c)
local r=10
a:setSize(CCSize(a.panel:getSize().width,c+a.titlePanel:getSize().height+r))
end
S[8401]=function(a)
a._panel=g.baseJsonUI:new("UI_cuplicateBoxReward")
a:addWidget(a._panel)
a._panel:addEvent(a:_createEventTab())
a._panel:addTouchBeginSoundMap(a:_createTabSound())
local b=g.databaseManager.copyChapterReader:getCopyChapterInfoById(a._data.chapterDto.id)
a._listViewWithBaseCellAdapter=ListViewWithBaseCellAdapter:new()
a._listViewWithBaseCellAdapter:regUI(a._panel:getUIByName("ListView_item"),DropItemCell,100,27)
local c=b:getRewardByBoxIndex(a._data.boxIndex)
a:_initItemContainer(a._panel:getUIByName("Panel_mid"))
if#c>4 then
a._listViewWithBaseCellAdapter:resetData(c)
else
a:_setItemContainerData(c)
a._listViewWithBaseCellAdapter:resetData({})
end
local d=a._data.chapterDto:getScoreByBoxIndex(a._data.boxIndex)
a._numLbl=a._panel:getUIByName("Label_num")
a._numLbl:setText(d)
local e=a._panel:getUIByName("Label_title")
e:setText(lang("shen_54"))
g.util.addLabelStroke(e,ccc3(0x2d,0x1a,0x08))
local f=ImageView:create()
f:setAnchorPoint(ccp(0,0))
f:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_star"))
f:setPosition(ccp((34-f:getContentSize().width)/2,(34-f:getContentSize().height)/2))
e=a._panel:getUIByName("Panel_icon")
e:addChild(f)
local h=a._panel:getUIByName("Button_confirm")
h:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)
local i=proxy:getChapterGotRewards(a._data.chapterDto.id)
if i:getBitValueByIndex(a._data.boxIndex)==1 then
local j=ImageView:create()
j:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_lingqu"))
j:setScale(0.75)
h:setVisible(false)
h:getParent():addChild(j)
j:setPosition(ccp(h:getPositionX(),h:getPositionY()))
a._numLbl:setColor(ccc3(0,255,0))
else
if proxy:getChapterStarNum(a._data.chapterDto.id)>=d then
h:setTouchEnabled(true)
a._numLbl:setColor(ccc3(0,255,0))
g.util:shader(h,0)
else
h:setTouchEnabled(false)
a._numLbl:setColor(ccc3(255,0,0))
g.util:shader(h,1)
end
end
a._getRewardBtn=a._panel:getUIByName("Button_confirm")
end
S[8402]=function(a,b)
local c=g.itemFactory:getRecord(b)
local d=ArmFragmentDetailCell:new()
d:setData(c["base_ids"])
a.listView:pushBackCustomItem(d)
local e=ArmFragmentDetailCell:new()
e:setData(c["grow_ids"],lang("zyl_bag_33"))
a.listView:pushBackCustomItem(e)
if c.suit_id then
local f=c["suit_id"]
local h=g.databaseManager.suitReader:getRowById(f)
local i=ArmDetailSuitCell:new()
local j,k=a:getSuitAttr(b)
i:setData(j,h.suit_items,k,4)
a.listView:pushBackCustomItem(i)
end
if#c.strength_gift>0 then
local l=TreasureGiftPanel:new()
local m=c.strength_gift[#c.strength_gift][1]
l:setData(c.strength_gift,lang("zyl_bag_34"),m,lang("zyl_bag_40"))
a.listView:pushBackCustomItem(l)
end
if#c.advanced_gift>0 then
local n=TreasureGiftPanel:new()
local o=c.advanced_gift[#c.advanced_gift][1]
n:setData(c.advanced_gift,lang("zyl_bag_35"),o,lang("zyl_bag_38"))
a.listView:pushBackCustomItem(n)
end
if(ArmConst.isArm(c["type"])and c["quality"]>=6)then
local p=c.star_gift[#c.star_gift][1]
local q=ArmStarGiftCell:new()
q:setData(c,p)
a.listView:pushBackCustomItem(q)
end
local r=c.gold_gift
if(r and#r>0)then
local s=r[#r][1]
local t=ArmGoldAttrItemGift:new()
t:setData(r,s)
a.listView:pushBackCustomItem(t)
end
local u=c.darkGold_gift
if(u and#u>0)then
local v=u[#u][1]
local w=ArmDarkGoldAttrItemGift:new()
w:setData(u,v)
a.listView:pushBackCustomItem(w)
end
local x=c.purpleGold_gift
if(x and#x>0)then
local y=x[#x][1]
local z=ArmPurpleGoldAttrItemGift:new()
z:setData(x,y)
a.listView:pushBackCustomItem(z)
end
a:addPurpleGoldSuit()
if(ArmConst.isArm(c["type"])and c["quality"]>=6)then
local A=ArmStarMasterCell:new()
A:setData(nil,5)
a.listView:pushBackCustomItem(A)
end
local B=ArmDetailInfoCell:new()
B:setData(c.des or"")
a.listView:pushBackCustomItem(B)
end
S[8403]=function(a,b)
local c=g.itemFactory_TM:getRecord(b)
local d=ArmFragmentDetailCell:new()
d:setData(c["base_ids"])
a.listView:pushBackCustomItem(d)
local e=ArmFragmentDetailCell:new()
e:setData(c["grow_ids"],lang("zyl_bag_33"))
a.listView:pushBackCustomItem(e)
if c.suit_id then
local f=c["suit_id"]
local h=g.databaseManager.suitReader:getRowById(f)
local i=ArmDetailSuitCell:new()
local j,k=a:getSuitAttr(b)
i:setData(j,h.suit_items,k,4)
a.listView:pushBackCustomItem(i)
end
if#c.strength_gift>0 then
local l=TreasureGiftPanel:new()
local m=c.strength_gift[#c.strength_gift][1]
l:setData(c.strength_gift,lang("zyl_bag_34"),m,lang("zyl_bag_40"))
a.listView:pushBackCustomItem(l)
end
if#c.advanced_gift>0 then
local n=TreasureGiftPanel:new()
local o=c.advanced_gift[#c.advanced_gift][1]
n:setData(c.advanced_gift,lang("zyl_bag_35"),o,lang("zyl_bag_38"))
a.listView:pushBackCustomItem(n)
end
if(ArmConst.isArm(c["type"])and c["quality"]>=6)then
local p=c.star_gift[#c.star_gift][1]
local q=ArmStarGiftCell:new()
q:setData(c,p)
a.listView:pushBackCustomItem(q)
end
local r=c.gold_gift
if(r and#r>0)then
local s=r[#r][1]
local t=ArmGoldAttrItemGift:new()
t:setData(r,s)
a.listView:pushBackCustomItem(t)
end
local u=c.darkGold_gift
if(u and#u>0)then
local v=u[#u][1]
local w=ArmDarkGoldAttrItemGift:new()
w:setData(u,v)
a.listView:pushBackCustomItem(w)
end
local x=c.purpleGold_gift
if(x and#x>0)then
local y=x[#x][1]
local z=ArmPurpleGoldAttrItemGift:new()
z:setData(x,y)
a.listView:pushBackCustomItem(z)
end
a:addPurpleGoldSuit()
if(ArmConst.isArm(c["type"])and c["quality"]>=6)then
local A=ArmStarMasterCell:new()
A:setData(nil,5)
a.listView:pushBackCustomItem(A)
end
local B=ArmDetailInfoCell:new()
B:setData(c.des or"")
a.listView:pushBackCustomItem(B)
end
S[8404]=function(a)if a.mainInputField then a.mainInputField:removeFromParentAndCleanup(true)a.mainInputField=nil end a.t_text=""if a.channel==ChatConst.CHAT_TAB_PRIVATE then a.inputBgImg:setPosition(ccp(INPUTBGCONST2 .x,INPUTBGCONST2 .y))a.inputBgImg:setSize(CCSize(INPUTBGCONST2 .w,INPUTBGCONST2 .h))local b=CCSizeMake(INPUTBOXCONST2 .w,INPUTBOXCONST2 .h)local c=string.format("%sbg/public_bg_inputBg.png",g.resPathConst.PublicSource)a.mainInputField=CCEditBox:create(b,CCScale9Sprite:create(c,CCRect(0,0,4,4),CCRect(1,1,2,2)))a.mainInputField:setPlaceHolder(lang"chat_13")a.mainInputField:setText""a.mainInputField:setFont("FZY4JW--GB1-0.ttf",22)a.mainInputField:setMaxLength(CHAT_INPUT_LIMIT)a.mainInputField:setInputMode(kEditBoxInputModeSingleLine)a.mainInputField:setReturnType(kKeyboardReturnTypeSend)a.inputBgImg:addNode(a.mainInputField)a.mainInputField:setTouchPriority(a:getTouchPriority()-1)a.mainInputField:setAnchorPoint(ccp(0,0))a.mainInputField:setPosition(ccp(INPUTBOXCONST2 .x,INPUTBOXCONST2 .y))local function d(b,c)if c=="ended"then if not a.initData.toName then g.alertSuspend:showAlert(lang"chat_14")end end end a.mainInputField:registerScriptEditBoxHandler(d)a.privateNameLab:setVisible(true)if a.initData.toName then a.privateNameLab:setText(a.initData.toName)a.privateNameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.initData.quality)))else a.privateNameLab:setText(lang"chat_14")a.privateNameLab:setColor(g.util.getColorByString"ffffff")end else a.inputBgImg:setPosition(ccp(INPUTBGCONST1 .x,INPUTBGCONST1 .y))a.inputBgImg:setSize(CCSize(INPUTBGCONST1 .w,INPUTBGCONST1 .h))local e=CCSizeMake(INPUTBOXCONST1 .w,INPUTBOXCONST1 .h)local f=string.format("%sbg/public_bg_inputBg.png",g.resPathConst.PublicSource)a.mainInputField=CCEditBox:create(e,CCScale9Sprite:create(f,CCRect(0,0,4,4),CCRect(1,1,2,2)))a.mainInputField:setPlaceHolder(lang"chat_13")a.mainInputField:setText""a.mainInputField:setFont("FZY4JW--GB1-0.ttf",22)a.mainInputField:setMaxLength(CHAT_INPUT_LIMIT)a.mainInputField:setInputMode(kEditBoxInputModeSingleLine)a.mainInputField:setReturnType(kKeyboardReturnTypeSend)a.inputBgImg:addNode(a.mainInputField)a.mainInputField:setTouchPriority(a:getTouchPriority()-1)a.mainInputField:setAnchorPoint(ccp(0,0))a.mainInputField:setPosition(ccp(INPUTBOXCONST1 .x,INPUTBOXCONST1 .y))a.privateNameLab:setVisible(false)end end
S[8405]=function(a)if a._cur_level>=a._limit_level then a._lb_cost:setText"0"return end local b=g.databaseManager.treasureInfoReader:getTreasureAdvanceCoin(a._arm.templateId,a._cur_level)a._lb_cost:setText(tostring(b))local c=g.databaseManager.treasureInfoReader:getTreasureAdvanceItems(a._arm.templateId,a._cur_level)local d=#c local e=a.panel:getUIByName"Image_bg2"local f=-200 local h=20 local function i(b,c)if c==TOUCH_EVENT_ENDED then if a._is_play_effect then return end local d=b:getTag()local e=a._arm.formationPos local f=-1 if e then f=0 end AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=d,fixNum=f})end end for j,k in pairs(c)do local l=k.id local m=k.num local n=TemplateItem:new()n:initData(l)local o=BaseItemIcon:new()o:setItemInfo(n,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_77)o:setTouchEnabled(true)o:setTag(l)o:addTouchEventListener(i)local p=o:getSize()o:setPosition(ccp(f,-p.height*.5))e:addChild(o)local q=Label:create()q:setFontSize(20)q:setFontName"FZY4JW--GB1-0"local r=ccc3(g.qualityColourConst.getColourByQualityId(n.dbItem.quality))q:setColor(r)q:setAnchorPoint(ccp(0,.5))q:setPosition(ccp(p.width+10,p.height-25))q:setText(n.dbItem.name)o:addChild(q)local s=a._proxy:getTreasureMaterialNum(l,a._arm)local t=a._forhead_item_nums[l]if not t then t=s a._forhead_item_nums[l]=s else t=math.min(t,s)a._forhead_item_nums[l]=t end local u=ccc3(0xce,0xba,0xad)local v=u if t<m then v=ccc3(0xfe,0x1a,0x0e)end local w={{type=1,text=t,color=v},{type=1,text="/"..m,color=u}}local x=g.richTextUtil:createRichTextFromTable(w)x:setAnchorPoint(ccp(0,.5))x:setPosition(ccp(p.width+10,25))o:addChild(x)a._cost_icons[l]=o a._cost_icon_labels[l]=x a._cost_item_nums[l]=m f=10 end end
S[8406]=function(a,b)
a.items={}
local c=0
local d=b.active_attr_all
if d then
for e,f in pairs(d)do
c=c+1
local h=a:createItem(f[1],f[2])
a.panel:addChild(h)
a.items[c]=h
end
end
local i=b.main_prograss_attrall1
if i and i~=0 then
c=c+1
local j=a:createItem(i[1],i[2])
a.panel:addChild(j)
a.items[c]=j
end
local k=b.main_prograss_attrall2
if k and k~=0 then
c=c+1
local l=a:createItem(k[1],k[2])
a.panel:addChild(l)
a.items[c]=l
end
local m=b.main_prograss_gift
if m and type(m)=="table"then
for n,o in pairs(m)do
local p=g.databaseManager.herogiftReader:getRowById(o).attri_ids
for q,r in pairs(p)do
c=c+1
local s=a:createItemGift(r[1],r[2])
a.panel:addChild(s)
a.items[c]=s
end
end
else
if m then
local t=g.databaseManager.herogiftReader:getRowById(m).attri_ids
for u,v in pairs(t)do
c=c+1
local w=a:createItemGift(v[1],v[2])
a.panel:addChild(w)
a.items[c]=w
end
end
end
local x=b.active_gift
if x and type(x)=="table"then
for y,z in pairs(x)do
local A=g.databaseManager.herogiftReader:getRowById(z).attri_ids
for B,C in pairs(A)do
c=c+1
local D=a:createItemGift(C[1],C[2])
a.panel:addChild(D)
a.items[c]=D
end
end
else
if x then
local E=g.databaseManager.herogiftReader:getRowById(x).attri_ids
for F,G in pairs(E)do
c=c+1
local H=a:createItemGift(G[1],G[2])
a.panel:addChild(H)
a.items[c]=H
end
end
end
local I=c
a:setSize(CCSize(a.panel:getSize().width,50*(I)))
for J,K in ipairs(a.items)do
K:setPosition(ccp(0,-50*J))
end
a.panel:setPosition(ccp(0,50*I))
end
S[8407]=function(a)
a:clearData()
local b=ccc3(0x1d,0xd7,0xfd)
a.nameLabel:setColor(b)
local c=a.data.quality
if c==0 then
c=1
end
local d=ccc3(g.qualityColourConst.getColourByQualityId(c))
a.panel_copy:setVisible(false)
a.panel_legion_copy:setVisible(false)
local e=true
local f=false
local h=false
local i=false
local j=""
if a.data["guild_name"]and string.len(a.data["guild_name"])>0 then
j=string.format("[%s]",a.data["guild_name"])
end
local k=""
if a.proxy.rankTabIndex==1 then
a.zhanLiImg:setVisible(false)
a.numLabel:setVisible(true)
a.nameLabel:setText(j)
k=lang("ui_4355")
a.numLabel:setText(a.data.points)
e=false
f=true
a.Label_total:setVisible(true)
a.Label_zhengduozhan_des:setVisible(true)
a.Label_totalNum:setVisible(true)
a.Label_zhengduozhan:setVisible(true)
a.Label_totalNum:setText(a.data.total_points)
a.Label_zhengduozhan:setText(a.data.smash_points)
elseif a.proxy.rankTabIndex==2 then
local l=g.util:getPlatformNameByID_2(a.data["server_id"])
a.nameLabel:setText(string.format("%s%s",a.data["uname"],l))
k=lang("translate_3769")
a.numLabel:setText(a.data.points)
a.zhanLiImg:setVisible(false)
a.numLabel:setVisible(true)
a.nameLabel:setColor(d)
a.Label_total:setVisible(false)
a.Label_zhengduozhan_des:setVisible(false)
a.Label_totalNum:setVisible(false)
a.Label_zhengduozhan:setVisible(false)
else
a.zhanLiImg:setVisible(false)
a.numLabel:setVisible(true)
a.nameLabel:setText(j)
a.Label_zhengduozhan:setText(a.data.points)
k=lang("translate_3770")
a.numLabel:setText(g.timeUtil:getTimeString(a.data.duration))
e=false
f=true
a.Label_total:setVisible(false)
a.Label_totalNum:setVisible(false)
a.Label_zhengduozhan_des:setVisible(true)
a.Label_zhengduozhan:setVisible(true)
end
a._lb_des:setText(k)
a.numLabel:setPositionX(250)
if e then
a:setHeadImage()
else
a:_removeHeadImage()
end
a._img_legion_head:setVisible(f)
if f then
local m=g.databaseManager.clanIconReader:getIconPathById(a.data["guild_icon"])
if m then
a._img_legion_head:setScale(0.55)
a._img_legion_head:loadTexture(m)
end
end
local n=e or f
a.headIcon:setVisible(n)
a._lst_is_send=true
end
S[8408]=function(a)
a.Button_xingjun:setVisible(false)
a.Button_jiasu:setVisible(false)
a.Button_attack:setVisible(false)
a.Button_cd:setVisible(false)
a.Image_tipsBg:setVisible(false)
local b=a._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId
local c=a._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId
if a.isConnect==0 then
a.Image_tipsBg:setVisible(true)
a.Button_xingjun:setVisible(true)
g.util:shader(a.Button_xingjun,1,true)
else
local d=a._proxy:getSelfIsFight()
if a.baseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_MARCH then
if c==a.itemData.BuildId then
if not a.baseUserWarInfo.BaseMarch:isMarchCD()and not a.baseUserWarInfo.BaseMarch:isLimitMarch()then
a.Button_jiasu:setVisible(true)
a.Button_jiasu:setTouchEnabled(true)
g.util:shader(a.Button_jiasu,0,true)
else
a.Button_jiasu:setVisible(true)
g.util:shader(a.Button_jiasu,1,true)
end
else
a.Button_xingjun:setVisible(true)
g.util:shader(a.Button_xingjun,1,true)
end
elseif b==a.itemData.BuildId then
local e=a.userData.userSelfInfo.BaseUserInfo.GuildId
if e~=a.itemData.GuildId then
if not a.itemData:isOccupied()then
if not a._proxy:getAutoCombat()and not d and a:isSameGuildForAttackQuene(e)and a.baseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK then
a.Button_attack:setVisible(true)
a.Button_attack:setTouchEnabled(true)
g.util:shader(a.Button_attack,0,true)
else
a.Button_attack:setVisible(true)
g.util:shader(a.Button_attack,1,true)
end
else
local f=a.itemData.BuildId
local h=a.itemData.GuildId
local i=a.userData:isEmptyForDefendQuene(f,h)
if i and not d and not a._proxy:getAutoCombat()then
a.Button_attack:setVisible(true)
a.Button_attack:setTouchEnabled(true)
g.util:shader(a.Button_attack,0,true)
else
a.Button_attack:setVisible(true)
g.util:shader(a.Button_attack,1,true)
end
end
else
a.Button_attack:setVisible(true)
g.util:shader(a.Button_attack,1,true)
end
else
if a.baseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK and not d then
a.Button_xingjun:setVisible(true)
a.Button_xingjun:setTouchEnabled(true)
g.util:shader(a.Button_xingjun,0,true)
else
a.Button_xingjun:setVisible(true)
g.util:shader(a.Button_xingjun,1,true)
end
end
end
end
S[8409]=function(a,b,c,d,e,f,h,i,j)
if b==nil then return end
if e then
a.img_title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,e))
end
local k=0
for l,m in ipairs(b)do
if m[1]~=0 then
k=k+1
end
end
local n=k
if f then
n=k+1
end
local o=0
g.util.dump(i,"gift_datagift_datagift_data")
if i and i[h]then
if(type(i[h])=="table")then
for p=#(i[h]),1,-1 do
if i[h][p]~=0 then
local q=g.databaseManager.herogiftReader:getRowById(i[h][p])
local r=a:createLabel(q.des,nil,false,false,true)
o=o+r.num
r:setPosition(ccp(30,_labelHeight*(o-1*r.num)+5+a._noteHeight))
a:addChild(r)
end
end
else
if i[h]~=0 then
local s=g.databaseManager.herogiftReader:getRowById(i[h])
local t=a:createLabel(s.des,nil,false,false,true)
o=o+t.num
t:setPosition(ccp(30,_labelHeight*(o-1*t.num)+5+a._noteHeight))
a:addChild(t)
end
end
end
n=n+o
for u=#b,1,-1 do
local v=b[u][1]
if v~=0 then
o=o+1
local w=b[u][2]
local x=a:createLabel(v,w)
x:setPosition(ccp(30,_labelHeight*(o-1)+5+a._noteHeight))
a:addChild(x)
end
end
if f then
local y=a:createLabel(c,d,true)
y:setPosition(ccp(30,_labelHeight*(n-1)+5+a._noteHeight))
a:addChild(y)
end
if h then
local z=a:createLabel(c,d,false,h,nil,j)
z:setPosition(ccp(30,_labelHeight*(n-1)+5+a._noteHeight))
a:addChild(z)
end
local A=n*_labelHeight+_titleHeight+a._noteHeight
a.panel_title:setPositionY(_labelHeight*n+5+a._noteHeight)
a.panel:setSize(CCSizeMake(a.panel:getSize().width,A))
a:setSize(CCSizeMake(a.panel:getSize().width,A))
end
S[8410]=function(a)
if a.item_icon1~=nil then
a.item_icon1:removeFromParentAndCleanup(true)
a.item_icon1=nil
end
if a.item_icon2~=nil then
a.item_icon2:removeFromParentAndCleanup(true)
a.item_icon2=nil
end
local b,c,d=a.proxy:getUpCost(a.item)
Logger.showInfo("updateCost--%s",b)
if b==-1 then
a.tfd_copper_cost:setText("0")
g.util:shader(a.btn_upgrade,1)
a.btn_upgrade:setTouchEnabled(false)
a.pl_icon1:setVisible(false)
a.pl_icon2:setVisible(false)
return
else
a.pl_icon1:setVisible(true)
a.pl_icon2:setVisible(true)
end
if#(c)==1 then
a.pl_icon1:setPosition(ccp((a.pos_X1+a.pos_X2)/2,a.pl_icon1:getPositionY()))
a.pl_icon2:setVisible(false)
else
a.pl_icon1:setPosition(ccp(a.pos_X1,a.pl_icon1:getPositionY()))
a.pl_icon2:setVisible(true)
a.item_icon2=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,c[2].item_id,1,g.priceTypeConst.TYPE_3,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.pl_icon2:addChild(a.item_icon2)
a.tfd_icon2_name:setText(c[2]["item_name"])
a.tfd_icon2_num:setText(c[2]["have_num"].."/"..c[2]["need_num"])
if c[2]["enough"]==true then
a.tfd_icon2_num:setColor(ccc3(0xff,0xe7,0x9d))
else
a.tfd_icon2_num:setColor(ccc3(0xff,0x1e,0x1e))
end
end
a.item_icon1=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,c[1].item_id,1,g.priceTypeConst.TYPE_3,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.pl_icon1:addChild(a.item_icon1)
a.tfd_icon1_name:setText(c[1]["item_name"])
a.tfd_icon1_num:setText(c[1]["have_num"].."/"..c[1]["need_num"])
if c[1]["enough"]==true then
a.tfd_icon1_num:setColor(ccc3(0xff,0xe7,0x9d))
else
a.tfd_icon1_num:setColor(ccc3(0xff,0x1e,0x1e))
end
a.tfd_copper_cost:setText(d["need_num"])
if d["enough"]==true then
a.tfd_copper_cost:setColor(ccc3(0xff,0xe7,0x9d))
else
a.tfd_copper_cost:setColor(ccc3(0xff,0x1e,0x1e))
end
if b==true then
a.btn_upgrade:setTouchEnabled(true)
g.util:shader(a.btn_upgrade,0)
else
a.btn_upgrade:setTouchEnabled(false)
g.util:shader(a.btn_upgrade,1)
end
end
S[8411]=function(a,b,c)
local d,e,f=0,{},{}
local h=b[1]
local i=h.record["id"]
if not c then
local j=a:heroDestiny(b)
for k,l in pairs(j)do
if e[k]==nil then
e[k]=l
else
e[k]=e[k]+l
end
end
end
if h.upgrade_level>0 then
local m,n,o,p=a:rebornUpgradeHero({h})
e=a:combineMap(n,e)
if o then
f=a:combineMap(o,f)
end
i=p
end
if h:isAwaked()then
local q,r=a:rebornAwakeHero({h})
e=a:combineMap(q,e)
if r then
f=a:combineMap(r,f)
end
end
if h:isUpPill()then
local s,t=a:getRebornUpPillItem({h})
e=a:combineMap(s,e)
if t then
f=a:combineMap(t,f)
end
end
local u=h.record.progress_id
local v
for w=h.evolve_level,1,-1 do
local x=g.databaseManager.heroProgressReader:getRowById(u[w])
if not x["require_red_upgrade_level"]then
break
end
local y=x.progress_item_cost
local z=x.progress_copper_cost or 0
if e[y[1][1]]==nil then
e[y[1][1]]=y[1][2]
else
e[y[1][1]]=e[y[1][1]]+y[1][2]
end
if x.progress_new_item_id and#x.progress_new_item_id>0 then
local A=x.progress_new_item_id
if e[A[1][1]]==nil then
e[A[1][1]]=A[1][2]
else
e[A[1][1]]=e[A[1][1]]+A[1][2]
end
end
local B=x.progress_hero_cost
if#B>0 then
if f[B[1][1]]==nil then
f[B[1][1]]=B[1][2]
else
f[B[1][1]]=f[B[1][1]]+B[1][2]
end
end
d=d+z
v=w
end
local C=a:itemComposeTable(e,a:heroDecompose(f),0)
if d>0 then
table.insert(C,{g.priceTypeConst.COPPER,0,d})
end
table.insert(C,{g.priceTypeConst.HERO,i,1})
return C,e,f,v
end
S[8412]=function(a)
local b=a._other.type
local c=a._other.quality
local d=a._other.change
local e=a._other.hasMoney or{}
a.lb_tips2:setVisible(false)
a.panel_show:setVisible(false)
local f,h="",""
local i=false
if b==DecomposeConst.BUTTON_REFINERY_ARM then
a.lb_title:setText(lang("decompose_refinery"))
h=lang("decompose_arm")
i=true
elseif b==DecomposeConst.BUTTON_REFINERY_HERO then
a.lb_title:setText(lang("decompose_refinery"))
h=lang("decompose_hero")
i=true
elseif b==DecomposeConst.BUTTON_REBORN_ARM then
a.lb_title:setText(lang("decompose_reborn"))
elseif b==DecomposeConst.BUTTON_REBORN_COUNSELLOR_ARM then
a.lb_title:setText(lang("decompose_reborn"))
elseif b==DecomposeConst.BUTTON_REBORN_HERO then
a.lb_title:setText(lang("decompose_reborn"))
elseif b==DecomposeConst.BUTTON_REBORN_TREASURE then
a.lb_title:setText(lang("decompose_reborn"))
elseif b==DecomposeConst.BUTTON_REBORN_SPIRIT then
a.lb_title:setText(lang("decompose_reborn"))
elseif b==DecomposeConst.BUTTON_REFINERY_SPIRIT then
a.lb_title:setText(lang("decompose_refinery"))
h=lang("decompose_spirit")
elseif b==DecomposeConst.BUTTON_REBORN_PET then
a.lb_title:setText(lang("decompose_reborn"))
elseif b==DecomposeConst.BUTTON_REFINERY_PET then
a.lb_title:setText(lang("decompose_refinery"))
h=lang("decompose_pet")
i=true
elseif b==DecomposeConst.BUTTON_REBORN_BROCHURE then
a.lb_title:setText(lang("decompose_reborn"))
elseif b==DecomposeConst.BUTTON_REFINERY_BROCHURE then
a.lb_title:setText(lang("decompose_refinery"))
h=lang("ui_2492")
i=true
elseif b==DecomposeConst.BUTTON_REFINERY_FASHION then
a.lb_title:setText(lang("decompose_reborn"))
elseif b==DecomposeConst.BUTTON_REFINERY_AWAKE then
a.lb_title:setText(lang("decompose_refinery"))
h=lang("decompose_awake")
i=true
elseif b==DecomposeConst.BUTTON_REFINERY_GOD_ANIMAL then
a.lb_title:setText(lang("decompose_refinery"))
h=lang("ui_2058")
i=true
elseif b==DecomposeConst.BUTTON_REBORN_GOD then
a.lb_title:setText(lang("decompose_reborn"))
elseif b==DecomposeConst.BUTTON_REFINERY_SOULSKILL then
a.lb_title:setText(lang("translate_2621"))
elseif b==DecomposeConst.BUTTON_REBORN_SOULSKILL then
a.lb_title:setText(lang("translate_2635"))
elseif b==DecomposeConst.BUTTON_REFINERY_YANWU then
a.lb_title:setText(lang("translate_3430"))
end
if d then
a.lb_tips2:setText(string.format(lang("decompose_has_develop"),h))
a.lb_tips2:setVisible(true)
else
a.lb_tips2:setText(string.format(lang("decompose_has_high_quality"),h))
if c and i then a.lb_tips2:setVisible(true)end
end
if next(e)then
local j=e.type
local k=e.price
a.panel_show:setVisible(true)
a.img_gold:loadTexture(g.priceIconFactory:getPriceIconPath(j))
a.lb_gold:setText(k)
end
a:setListViewPos(a._data)
a._listViewAdapter:resetData(a._data)
end
S[8413]=function(a,b)
local c={}
local d=b[1]
if d.pill_level_index>0 then
for e=1,d.pill_level_index do
local f=d["record"]["pill_cost_id"][e]
local h=g.databaseManager.heroPillUpReader:getRowById(f)
local i=h["cost_item"]
local j=h["level_cost"]
if i then
for k,l in pairs(i)do
if c[l[1]]==nil then c[l[1]]=0 end
c[l[1]]=c[l[1]]+l[2]
end
end
if j then
for m,n in pairs(j)do
if n[1]==g.priceTypeConst.ITEM then
if c[n[2]]==nil then c[n[2]]=0 end
c[n[2]]=c[n[2]]+n[3]
end
end
end
end
end
if#d.addPills>0 then
local o=d.record["pill_cost_id"][d["pill_level_index"]+1]
local p=g.databaseManager.heroPillUpReader:getRowById(o)
for q,r in ipairs(d.addPills)do
local s=p["cost_item"][r]
if c[s[1]]then
c[s[1]]=c[s[1]]+s[2]
else
c[s[1]]=s[2]
end
end
end
local t={}
if d.pill_rank>0 then
if d.isProtagonist then
local u=d.record["pill_cost_item_id"]
local v=d.record["pill_cost_item_number"]
for w=1,d.pill_rank do
if c[u[1]]then
c[u[1]]=c[u[1]]+v[w][1]
else
c[u[1]]=v[w][1]
end
if c[u[2]]then
c[u[2]]=c[u[2]]+v[w][2]
else
c[u[2]]=v[w][2]
end
end
else
local x=d.record["pill_cost_hero_id"]
local y=d.record["pill_cost_hero_number"]
if x then
for z=1,d.pill_rank do
if t[x]then
t[x]=t[x]+y[z]
else
t[x]=y[z]
end
end
end
end
if d.record["pill_cost_new_item_number"]and#d.record["pill_cost_new_item_number"]>0 then
for A=1,d.pill_rank do
local B=d.record["pill_cost_new_item_number"][A]
if c[B[1]]then
c[B[1]]=c[B[1]]+B[2]
else
c[B[1]]=B[2]
end
end
end
end
return c,t
end
S[8414]=function(a,b)
local c={}
local d={}
local e=a.dataInfo
for f=#a.rechargeData,1,-1 do
local g=a.rechargeData[f]
if(g.id)then
if(e.va_recharge[g.id].received_num==g.level[2])then
table.insert(c,table.remove(a.rechargeData,f))
elseif(e.va_recharge[g.id].received_num<e.va_recharge[g.id].recharged_num)then
table.insert(d,table.remove(a.rechargeData,f))
end
elseif(e.va_login)then
table.insert(c,table.remove(a.rechargeData,f))
else
table.insert(d,table.remove(a.rechargeData,f))
end
end
for h=1,#c do
table.insert(a.rechargeData,c[h])
end
for i=1,#d do
table.insert(a.rechargeData,1,d[i])
end
c={}
d={}
for j=#a.taskData,1,-1 do
local k=a.taskData[j]
k.close=b
if(a.dataInfo.va_task[k.id])then
table.insert(c,table.remove(a.taskData,j))
end
if(((e.va_task.num[tostring(k.condition[1])]or 0)>=k.condition[2]and not a.dataInfo.va_task[k.id]))then
table.insert(d,table.remove(a.taskData,j))
end
end
for l=1,#c do
table.insert(a.taskData,c[l])
end
for m=1,#d do
table.insert(a.taskData,1,d[m])
end
c={}
for n=#a.discountData,1,-1 do
local o=a.discountData[n]
if(o.limit[2]-(e.va_discount[o.id]or 0)==0)then
table.insert(c,table.remove(a.discountData,n))
end
end
for p=1,#c do
table.insert(a.discountData,c[p])
end
c={}
for q=#a.changeData,1,-1 do
local r=a.changeData[q]
local s=false
if(r.limit==-1)then
s=true
else
s=(r.limit-(e.va_exchange[r.id]or 0))>0
end
if(not s)then
table.insert(c,table.remove(a.changeData,q))
end
end
for t=1,#c do
table.insert(a.changeData,c[t])
end
end
S[8415]=function(a,b)
local c={}
local d=0
local e={}
for f,h in pairs(b)do
local i=g.databaseManager.yanWuInfoReader:getRowById(h.dbItem.base_yanwuid)
local j=i.composit_id_num
if not e[j[1][1]]then
e[j[1][1]]=j[1][2]
else
e[j[1][1]]=e[j[1][1]]+j[1][2]
end
local k=h.reinforce_level
local l=h.dbItem.progress_copper_cost
for m,n in ipairs(l)do
if k>=m then
d=d+n
end
end
local o=h.dbItem.progress_item_cost
local p=h.dbItem.progress_item_cost_number
for q,r in ipairs(o)do
if k>=q then
if type(r)=="table"then
for s,t in ipairs(r)do
if e[t]then
e[t]=e[t]+p[q][s]
else
e[t]=p[q][s]
end
end
else
if e[r]then
e[r]=e[r]+p[q]
else
e[r]=p[q]
end
end
end
end
local u=h.progress_level
local v=u-1
local w=h.dbItem.quality_cost
local x=h.dbItem.quality_costnum
for y,z in ipairs(w)do
if v>=y then
if type(z)=="table"then
for A,B in ipairs(z)do
if e[B]then
e[B]=e[B]+x[y][A]
else
e[B]=x[y][A]
end
end
else
if e[z]then
e[z]=e[z]+x[y]
else
e[z]=x[y]
end
end
end
end
if h.dbItem.before_ids and next(h.dbItem.before_ids)then
for C,D in ipairs(h.dbItem.before_ids)do
local E=g.databaseManager.yanWuInfoReader:getRowById(D)
local F=E.quality_cost
local G=E.quality_costnum
for H,I in ipairs(F)do
if type(I)=="table"then
for J,K in ipairs(I)do
if e[K]then
e[K]=e[K]+G[H][J]
else
e[K]=G[H][J]
end
end
else
if e[I]then
e[I]=e[I]+G[H]
else
e[I]=G[H]
end
end
end
end
end
end
for L,M in pairs(e)do
table.insert(c,{g.priceTypeConst.ITEM,L,M})
end
if d>0 then
table.insert(c,{g.priceTypeConst.COPPER,0,d})
end
return d,c
end
S[8416]=function(a)
a.panel=g.baseJsonUI:new("UI_crossServer_robGrain_group")
a:addWidget(a.panel)
a.img_title=a.panel:getUIByName("Image_title")
if a._type==a._dataClass.CART_LEGION then
a.img_title:loadTexture("jsonUI/uiSource/crossServer_robGrain/crossServer_robGrain_wenzi6.png")
else
a.img_title:loadTexture("jsonUI/uiSource/crossServer_robGrain/crossServer_robGrain_wenzi11.png")
end
a.img_refreshItem=a.panel:getUIByName("Image_refreshItem")
a.lb_refreshCost=a.panel:getUIByName("Label_refreshCost")
a.lb_des=a.panel:getUIByName("Label_des")
a.lb_quality=a.panel:getUIByName("Label_quality")
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_des"),"000000",1)
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_quality"),"000000",1)
a.mapView=a.panel:getUIByName("ScrollView_map")
a.mapView:setInnerContainerSize(CCSize(1600,470))
a.sceneBg=g.baseJsonUI:new("UI_crossServer_robGrain_group_bg")
a.mapView:addChild(a.sceneBg)
for b=1,5 do
local c=LegionCartCarriageItem:new()
c.panel:setAnchorPoint(ccp(0.5,0.5))
local d=a.sceneBg:getUIByName("Panel_chexiang"..b)
d:addChild(c)
a._carriageTable[b]=c
end
a._resourcesUI=ResourcesFreeCombineUI:new()
a.panel:addChild(a._resourcesUI)
local e=a._dataClass._configDbReader:getRowById(1).team_item_refresh[1]
a._resourcesUI:regInfo({{e[1],e[2]}},nil,false)
for f=1,3 do
local h=LegionCartDefenderItem:new()
h.panel:setAnchorPoint(ccp(0.5,0.5))
local i=a.sceneBg:getUIByName("Panel_"..f)
i:addChild(h)
a._tempWidgetTable[f]=h
local j={}
j.panelPos={i:getPosition()}
j.itemPos={h:getPosition()}
a._proxy:funcTip("押镖人员信息位置检查",j)
end
a:regBtnTouchEvent("Button_back",function()
local b=a._type
local c=a._tempInfo.id
a._proxy:clearCartInfo(b,c,function()
a:close()
end)
end)
a:regBtnTouchEvent("Button_refresh",function()
for b=1,3 do
a._tempWidgetTable[b]:closeMenu()
end
a:refreshQualityCallback()
end)
a:regBtnTouchEvent("Button_confirm",function()
a._proxy:funcTip("当前镖车情况",a._dataClass._tempNewCartInfo[a._type])
for b=1,3 do
local c=a._tempInfo.defender[b]
if c==nil or c.name==nil then
g.alertSuspend:showAlert(lang("translate_3977"))
return
end
end
local d=a._dataClass._newCartQuality[a._type]
if d<5 then
local e=function()a:startFreightRequest()end
g.alertManager:showAlert(lang("translate_4439"),e,lang("app_4"),cancelFunc,lang("app_5"),lang("app_6"),true)
else
a:startFreightRequest()
end
end)
a:refreshUI()
end
S[8417]=function(a,b,c)
local d={}
local e={}
local f={}
local h={}
local i={}
local j={}
local k={}
local l={}
for m=1,4 do
if b[m]then
local n=b[m].dbItem
if n.purpleGoldsuit_base_id then
e[n.purpleGoldsuit_base_id]=(e[n.purpleGoldsuit_base_id]or 0)+1
end
if n.purpleGoldsuit_skill_id then
h[n.purpleGoldsuit_skill_id]=(h[n.purpleGoldsuit_skill_id]or 0)+1
end
end
if c[m]then
local o=c[m].dbItem
if o.purpleGoldsuit_base_id then
j[o.purpleGoldsuit_base_id]=(j[o.purpleGoldsuit_base_id]or 0)+1
end
if o.purpleGoldsuit_skill_id then
l[o.purpleGoldsuit_skill_id]=(l[o.purpleGoldsuit_skill_id]or 0)+1
end
end
end
for p,q in pairs(e)do
local r=g.databaseManager.suitReader:getRowById(p)
for s,t in ipairs(r.lock_num)do
if q>=t then
d[p]=d[p]or{}
d[p][t]={r["astAttr"..s],r["super_astAttr"..s]}
end
end
end
for u,v in pairs(j)do
local w=g.databaseManager.suitReader:getRowById(u)
for x,y in ipairs(w.lock_num)do
if v>=y then
i[u]=i[u]or{}
i[u][y]={w["astAttr"..x],w["super_astAttr"..x]}
end
end
end
for z,A in pairs(h)do
local B=g.databaseManager.suitReader:getRowById(z)
for C,D in ipairs(B.lock_num)do
if A>=D then
f[z]=f[z]or{}
f[z][D]=B["super_herogift"..C]
end
end
end
for E,F in pairs(l)do
local G=g.databaseManager.suitReader:getRowById(E)
for H,I in ipairs(G.lock_num)do
if F>=I then
k[E]=k[E]or{}
k[E][I]=G["super_herogift"..H]
end
end
end
local J={}
for K,L in pairs(i)do
if not d[K]then
J[K]=L
else
for M,N in ipairsByKey(L)do
J[K]=J[K]or{}
if not d[K][M]then
J[K][M]=N
end
end
end
end
local O={}
for P,Q in pairs(k)do
if not f[P]then
O[P]=Q
else
for R,S in ipairsByKey(Q)do
O[P]=O[P]or{}
if not f[P][R]then
O[P][R]=S
end
end
end
end
return J,O
end
S[8418]=function(a)
if a._index and a._index%2==0 then
a._img_bg:setVisible(false)
else
a._img_bg:setVisible(true)
end
if a._label~=nil then
a._label:removeFromParentAndCleanup(true)
end
a._label=RichText:create()
if a._data then
local b="FZYHK--GBK1-0.ttf"
local c=a._data["user"]
local d=a._data["info"]
local e=ccc3(0xff,0xec,0xd0)
if d and"table"==type(d)then
local f=d["time"]
local h=g.timeUtil:getDateByTime(tonumber(f))
local i=h.month
local j=h.day
local k=h.hour
local l=h.min
local m=""
if l<10 then
m=string.format("%d%d",0,l)
else
m=string.format("%d",l)
end
local n=string.format("[%d-%d %d:%s]",i,j,k,m)
local o=RichElementText:create(1,e,255,n,b,22)
a._label:pushBackElement(o)
end
local p=d["type"]
local q=lang("leion_member")
local r=lang(lang("legion_trends_"..p))
if p==3 then
r=lang("translate_3592")
end
if tonumber(p)==LegionCrossServerConst.LEGION_CROSS_SERVER_JOIN_TYPE then
q=lang("legion_congratulations")..q
end
local s=ccc3(0xff,0xec,0xd0)
local t=RichElementText:create(1,s,255,q,b,22)
a._label:pushBackElement(t)
local u=nil
if LegionCrossServerConst.LEGION_CROSS_SERVER_APPOINT_TYPE==tonumber(p)or LegionCrossServerConst.LEGION_CROSS_SERVER_KICK_TYPE==tonumber(p)then
u=d["uname"]or" "
else
if c and"table"==type(c)then
u=c["uname"]
end
end
if u then
local v=ccc3(0x25,0xa5,0xef)
u=" "..u.." "
local w=RichElementText:create(1,v,255,u,b,22)
a._label:pushBackElement(w)
end
local x=ccc3(0xff,0xec,0xd0)
local y=RichElementText:create(1,x,255,r,b,22)
a._label:pushBackElement(y)
local z=ccc3(0xff,0xec,0xd0)
local A=ccc3(0xff,0xec,0xd0)
if tonumber(p)<=LegionCrossServerConst.LEGION_CROSS_SERVER_SIGN then
local B=lang(lang("ui_185"))
local C=RichElementText:create(1,z,255,B,b,22)
a._label:pushBackElement(C)
elseif LegionCrossServerConst.LEGION_CROSS_SERVER_APPOINT_TYPE==tonumber(p)then
local D=d["setMember"].type["newType"]
local E=g.databaseManager.clanCrossServerPrivilegeReader:getNameByPost(D)
local F=RichElementText:create(1,A,255,E,b,22)
a._label:pushBackElement(F)
end
a._label:setAnchorPoint(ccp(0,0.5))
a._label:setPosition(ccp(10,a._size.height*0.5))
a:addChild(a._label)
end
end
S[8419]=function(a)
a._panel=g.baseJsonUI:new("UI_cuplicateBoxReward")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTab())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:_initItemContainer(a._panel:getUIByName("Panel_mid"))
local b=a._panel:getUIByName("Label_title")
b:setText(lang("legion_box_reward"))
a._btn_reward=a._panel:getUIByName("Button_confirm")
local c=ImageView:create()
c:setAnchorPoint(ccp(0,0))
c:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_star"))
c:setPosition(ccp((34-c:getContentSize().width)/2,(34-c:getContentSize().height)/2))
a._panel:addChild(c)
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._panel:getUIByName("ListView_item"),DropItemCell,100)
local d=a._chapterDto.rewards[a._box_index]
if#d>4 then
a._list_adapter:resetData(d)
else
a:_setItemContainerData(d)
a._list_adapter:resetData({})
end
local e=a._chapterDto:getScoreByBoxIndex(a._box_index)
local f=a._proxy:getChapterStarNum(a._chapterDto.id)
local h=a._panel:getUIByName("Label_information")
local i=a._panel:getUIByName("Label_num")
local j=a._panel:getUIByName("Label_information2")
h:setText(lang("ui_538"))
i:setText(tostring(e))
j:setText(lang("armRecuit_3"))
h:setAnchorPoint(ccp(1,0.5))
i:setAnchorPoint(ccp(0.5,0.5))
j:setAnchorPoint(ccp(0,0.5))
local k=a._chapterDto.id
local l=a._proxy:checkCanGetBoxByIndex(k,a._box_index)
if f>=e then
if l then
a._btn_reward:setTitleText(lang("get_reward"))
a._btn_reward:setTouchEnabled(true)
g.util:shader(a._btn_reward,0)
i:setColor(ccc3(0,255,0))
else
a._btn_reward:setTitleText(lang("have_get_reward"))
a._btn_reward:setTouchEnabled(false)
g.util:shader(a._btn_reward,1)
i:setColor(ccc3(0,255,0))
end
else
a._btn_reward:setTitleText(lang("get_reward"))
a._btn_reward:setTouchEnabled(false)
g.util:shader(a._btn_reward,1)
i:setColor(ccc3(255,0,0))
end
a._btn_reward:enableTitleStroke(ccc3(0,0,0),1,true)
local m,n=i:getPosition()
local o=i:getContentSize()
h:setPosition(ccp(m-o.width*0.5,n))
local p=c:getSize()
c:setPosition(ccp(m+o.width*0.5,n-p.height*0.5))
local q=c:getPositionX()
j:setPosition(ccp(q+p.width,n))
end
S[8420]=function(a)
local b=a.button_panel:getUIByName("Button_label1")
local c=a.button_panel:getUIByName("Button_label2")
local d=a.button_panel:getUIByName("Button_label3")
local e=a.button_panel:getUIByName("Button_label4")
local f=a.button_panel:getUIByName("Button_label5")
local g=a.button_panel:getUIByName("Button_label6")
local h=a.button_panel:getUIByName("Button_label7")
local i=a.button_panel:getUIByName("Button_label8")
local j=a.button_panel:getUIByName("Button_label9")
local k=a.button_panel:getUIByName("Button_label10")
local l=a.button_panel:getUIByName("Button_label11")
local m=a.button_panel:getUIByName("Button_label12")
local n=a.button_panel:getUIByName("Button_label13")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local o={}
o[b]=function()a:onButtonHandler(1)end
o[c]=function()a:onButtonHandler(2)end
o[d]=function()a:onButtonHandler(3)end
o[e]=function()a:onButtonHandler(4)end
o[f]=function()a:onButtonHandler(5)end
o[g]=function()a:onButtonHandler(6)end
o[h]=function()a:onButtonHandler(8)end
o[i]=function()a:onButtonHandler(9)end
o[j]=function()a:onButtonHandler(11)end
o[k]=function()a:onButtonHandler(10)end
o[l]=function()a:onButtonHandler(12)end
o[m]=function()a:onButtonHandler(14)end
o[n]=function()a:onButtonHandler(15)end
local p={}
a.tabButtons:setButtons(o)
if(a.armInfo:isArmFull()==false)then
p[1]=true
p[2]=true
p[5]=true
a.tabButtons:setDefaultSelect(d)
a:onButtonHandler(3)
elseif(a.armInfo:isTreasureFull()==false)then
p[3]=true
p[4]=true
p[6]=true
a.tabButtons:setDefaultSelect(b)
a:onButtonHandler(1)
else
a.tabButtons:setDefaultSelect(b)
a:onButtonHandler(1)
end
if(a:isAllArmFull()==false)then
p[7]=true
p[8]=true
p[13]=true
end
if(a:isAllTreasureFull()==false)then
p[9]=true
p[10]=true
p[12]=true
end
if(a:isAllAwakeFull()==false)then
p[11]=true
end
local q={b,c,d,e,f,g,h,i,j,k,l,m,n}
a.tabButtons:setBtnList(q)
a:setTabBtnListVisible(p)
end
S[8421]=function(a,b,c)c=tonumber(c)or c local d=g.mainData.copyData local e=d:getChapterInfoDtoById(c)if not e then a._chapterIdMap[c]=true return end e.copyIds=e.copyIds or{}e.copyIdMap=e.copyIdMap or{}local f=(b and b.va_copy)or{}local h=g.databaseManager.copyChapterReader:getCopyChapterInfoById(c)local i=(h and h.copyIds)or e.copyIds or{}local function j(a)a=tonumber(a)if not a then return end local b=d:getCopyInfoDto(a)local c=g.databaseManager.copyReader:getCopyInfoById(a)local e=(c and tonumber(c.chanllengeTimesLimit)and tonumber(c.chanllengeTimesLimit)>0)and tonumber(c.chanllengeTimesLimit)or 99 local h=f[tostring(a)]or f[a]if h then b.resetNum=tonumber(h.reset)or 0 b.starNum=tonumber(h.normal_star)or 0 local i=tonumber(h.star_status)or 0 if i>0 then b:resetStarNumByBitDecimal(i)end local j=tonumber(h.pass)or 0 b.canDefeatNum=(b.resetNum+1)*e-j if(tonumber(b.starNum)or 0)==0 and(tonumber(b.canDefeatNum)or 0)<1 then b.canDefeatNum=e end b.boxRewardIsGot=(1==tonumber(h.box_reward))else b.resetNum=0 b.starNum=0 b.canDefeatNum=e b.boxRewardIsGot=false end end local k={}for l,m in ipairs(i)do local n=tonumber(m)if n then k[n]=true j(n)end end for o,p in pairs(e.copyIds)do local q=tonumber(p)if q and not k[q]then k[q]=true j(q)end end for r,s in pairs(f)do local t=tonumber(r)if t and not k[t]then local u=g.databaseManager.copyReader:getCopyInfoById(t)if u and tonumber(u.chapterId)==tonumber(c)then k[t]=true j(t)end end end e._hasServerChapterInfo=true if d.rebuildChapterCopyIds then d:rebuildChapterCopyIds(c)else local v={}local w={}local x=0 local y=0 local z=false for A,B in ipairs(i)do local C=tonumber(B)local D=d:getCopyInfoDto(C)local E=(D and tonumber(D.starNum))or 0 if E>0 then x=x+E y=y+1 table.insert(v,C)w[C]=true elseif not z then z=true table.insert(v,C)w[C]=true end end e.copyIds=v e.copyIdMap=w e.starNum=x e.passStronghNum=y end a._chapterIdMap[c]=true end
S[8422]=function(a,b,c)
local d={}
local e={}
local f={}
local h={}
local i={}
local j={}
local k={}
local l={}
for m=1,4 do
if b[m]then
local n=b[m].dbItem
if n.quality>=10 and n.colorGoldsuit_base_id then
e[n.colorGoldsuit_base_id]=(e[n.colorGoldsuit_base_id]or 0)+1
end
if n.quality>=10 and n.colorGoldsuit_skill_id then
h[n.colorGoldsuit_skill_id]=(h[n.colorGoldsuit_skill_id]or 0)+1
end
end
if c[m]then
local o=c[m].dbItem
if o.quality>=10 and o.colorGoldsuit_base_id then
j[o.colorGoldsuit_base_id]=(j[o.colorGoldsuit_base_id]or 0)+1
end
if o.quality>=10 and o.colorGoldsuit_skill_id then
l[o.colorGoldsuit_skill_id]=(l[o.colorGoldsuit_skill_id]or 0)+1
end
end
end
for p,q in pairs(e)do
local r=g.databaseManager.suitReader:getRowById(p)
for s,t in ipairs(r.lock_num)do
if q>=t then
d[p]=d[p]or{}
d[p][t]={r["astAttr"..s],r["super_astAttr"..s]}
end
end
end
for u,v in pairs(j)do
local w=g.databaseManager.suitReader:getRowById(u)
for x,y in ipairs(w.lock_num)do
if v>=y then
i[u]=i[u]or{}
i[u][y]={w["astAttr"..x],w["super_astAttr"..x]}
end
end
end
for z,A in pairs(h)do
local B=g.databaseManager.suitReader:getRowById(z)
for C,D in ipairs(B.lock_num)do
if A>=D then
f[z]=f[z]or{}
f[z][D]=B["super_herogift"..C]
end
end
end
for E,F in pairs(l)do
local G=g.databaseManager.suitReader:getRowById(E)
for H,I in ipairs(G.lock_num)do
if F>=I then
k[E]=k[E]or{}
k[E][I]=G["super_herogift"..H]
end
end
end
local J={}
for K,L in pairs(i)do
if not d[K]then
J[K]=L
else
for M,N in ipairsByKey(L)do
J[K]=J[K]or{}
if not d[K][M]then
J[K][M]=N
end
end
end
end
local O={}
for P,Q in pairs(k)do
if not f[P]then
O[P]=Q
else
for R,S in ipairsByKey(Q)do
O[P]=O[P]or{}
if not f[P][R]then
O[P][R]=S
end
end
end
end
return J,O
end
S[8423]=function(a)
if(a.progress_record==nil)then
return
end
local b,c=a.progress_record["progress_item_cost"][1][1],a.progress_record["progress_item_cost"][1][2]
local d=a.progress_record["progress_hero_cost"][1]
if(a.label_num1)then
local e=g.mainData.bagData:getNumByTempId(b)
a.label_num1:setText(string.format("%s/%s",e,c))
local f=e<c
a["slot_1"]:setIconOpacity(f)
a.image_plus1:setVisible(f)
if(f)then
a.label_num1:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_num1:setColor(ccc3(0xce,0xba,0xad))
end
end
if(a.label_name2)then
if(d)then
local h=g.mainData.herosData:getProgressHeroNum(d[1])
a.label_num2:setText(string.format("%s/%s",h,d[2]))
local i=h<d[2]
a["slot_2"]._ui:setVisible(true)
a["slot_2"]:setIconOpacity(i)
a.image_plus2:setVisible(i)
a.label_num2:setVisible(true)
if(i)then
a.label_num2:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_num2:setColor(ccc3(0xce,0xba,0xad))
end
else
a["slot_2"]._ui:setVisible(false)
a.image_plus2:setVisible(false)
a.label_num2:setVisible(false)
end
end
if(a.isProtagonist and a.progress_record["progress_item_cost"][2])then
local j,k=a.progress_record["progress_item_cost"][2][1],a.progress_record["progress_item_cost"][2][2]
a["slot_3"]._ui:setVisible(true)
a.image_plus3:setVisible(true)
a.label_num3:setVisible(true)
local l=g.mainData.bagData:getNumByTempId(j)
a.label_num3:setText(string.format("%s/%s",l,k))
local m=l<k
a["slot_3"]:setIconOpacity(m)
a.image_plus3:setVisible(m)
if(m)then
a.label_num3:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_num3:setColor(ccc3(0xce,0xba,0xad))
end
elseif a.progress_record["progress_new_item_id"]and#a.progress_record["progress_new_item_id"]>0 then
local n,o=a.progress_record["progress_new_item_id"][1][1],a.progress_record["progress_new_item_id"][1][2]
a["slot_3"]._ui:setVisible(true)
a.image_plus3:setVisible(true)
a.label_num3:setVisible(true)
local p=g.mainData.bagData:getNumByTempId(n)
a.label_num3:setText(string.format("%s/%s",p,o))
local q=p<o
a["slot_3"]:setIconOpacity(q)
a.image_plus3:setVisible(q)
if(q)then
a.label_num3:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_num3:setColor(ccc3(0xce,0xba,0xad))
end
else
a["slot_3"]._ui:setVisible(false)
a.image_plus3:setVisible(false)
a.label_num3:setVisible(false)
end
end
S[8424]=function(a)
local b=a.titleType
local c
if b<=3 or b==7 then
local d=playerTitleData:getEquipData(1)
local e=playerTitleData:getEquipData(2)
if d then
local f=d.titleCData
a.showName:setText(f.name)
a.showName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(f.quality)))
else
a.showName:setText(lang("ui_822"))
a.showName:setColor(ccc3(0xff,0xc8,0x5c))
end
if e then
local h=e.titleCData
a.attrName:setText(h.name)
a.attrName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(h.quality)))
a.equipAttrLab:setText(a:getStrByAttrList(h.equip_attr))
else
a.attrName:setText(lang("ui_822"))
a.attrName:setColor(ccc3(0xff,0xc8,0x5c))
a.equipAttrLab:setText(lang("ui_2017"))
end
c=a.filterData or playerTitleData.typeMap[b==7 and 4 or b]
playerTitleData:sortTitleList(c)
a.mainLVA:resetData(c)
a.profile:setVisible(true)
a.heroProfile:setVisible(false)
if not a.profileData then
local i=g.mainData.userdata
local j={
utid=i.utid,
size=80,
quality=g.mainData.herosData:getMajorHeroInfo():getQuality(),
fashionId=i.dress_id,
frameId=i.avatar_id,
}
a.profileData=j
end
if playerTitleData.equipShow==0 then
a.profileData.title_id=nil
else
a.profileData.title_id=playerTitleData.equipShow
end
a.profile:setData(a.profileData)
else
c=a.filterData or heroTitleData.typeMap[b-3]
heroTitleProxy:sortTitleList(c)
a.mainLVA:resetData(c)
a.profile:setVisible(false)
a.heroProfile:setVisible(true)
local k=heroTitleData.showId or heroTitleData.typeMap[b-3][1]
local l=heroTitleData.titleData[k]
local m=g.mainData.heroFormationData:getHeroInfoByPrototype(l.titleSData.prototype)
local n=heroTitleData.equipTitle[l.titleSData.prototype]
local o=heroTitleData.equipAttrTitle[l.titleSData.prototype]
if m then
a.heroProfile:setHeroInfo(m,80)
else
local p=l.titleSData.default_profile_htid
a.heroProfile:setHtid(p,80)
end
if n then
local q=heroTitleData.titleData[n].titleSData
a.heroProfile:setTitleId(n)
a.showName:setText(q.name)
a.showName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(q.quality)))
else
a.heroProfile:setTitleId()
a.showName:setText(lang("ui_822"))
a.showName:setColor(ccc3(0xff,0xc8,0x5c))
end
if o then
local r=heroTitleData.titleData[o].titleSData
a.attrName:setText(r.name)
a.attrName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(r.quality)))
a.equipAttrLab:setText(a:getStrByAttrList(r.equip_attr))
else
a.attrName:setText(lang("ui_822"))
a.attrName:setColor(ccc3(0xff,0xc8,0x5c))
a.equipAttrLab:setText(lang("ui_2017"))
end
a.heroProfile:refreshPlayerTitle()
end
end
S[8425]=function(a)
if(ArmConst.isArm(a.arm.type))then
local b={1,4,5,9}
local c,d=a.arm["star_rank"],a.arm["star_level"]
local e,f=a.arm:getStarRankAndLevelWithLevelIndex(a.arm["star_level_index"]+1)
local h=a.arm:getStarAttrMapTemp(a.arm["star_rank"],a.arm["star_level_index"])
local i=a.arm:getStarAttrMapTemp(e,a.arm["star_level_index"]+1)
a.value_add={}
local j=0
for k,l in ipairs(b)do
local m=h[l]
local n=i[l]
if(n>0)then
j=j+1
a["label_name_attr"..j]:setVisible(true)
a["label_attr_num"..j]:setVisible(true)
a["label_name_attrAfter"..j]:setVisible(true)
a["label_attrAfter_num"..j]:setVisible(true)
a["label_name_attr"..j]:setText(g.databaseManager.affixReader:getRowById(l)["display_name"]..":")
a["label_attr_num"..j]:setText(m)
a["label_name_attrAfter"..j]:setText(g.databaseManager.affixReader:getRowById(l)["display_name"]..":")
a["label_attrAfter_num"..j]:setText(n)
if(n>m)then
table.insert(a.value_add,{l,n-m})
end
end
end
for o=j+1,4 do
a["label_name_attr"..o]:setVisible(false)
a["label_attr_num"..o]:setVisible(false)
a["label_name_attrAfter"..o]:setVisible(false)
a["label_attrAfter_num"..o]:setVisible(false)
end
a.label_lv:setText(string.format(lang("translate_1037"),c,d))
a.label_lvAfter2:setText(string.format(lang("translate_1037"),e,f))
a._star1:setStarNum(c)
a._star2:setStarNum(e)
else
for p=1,4 do
local q=a.arm["dbItem"]["star_add"][p]
if(q)then
a["label_name_attr"..p]:setVisible(true)
a["label_attr_num"..p]:setVisible(true)
a["label_name_attrAfter"..p]:setVisible(true)
a["label_attrAfter_num"..p]:setVisible(true)
a["label_name_attr"..p]:setText(g.databaseManager.affixReader:getRowById(q[1])["display_name"]..":")
a["label_attr_num"..p]:setText(q[2]*a.arm["star_level"])
a["label_name_attrAfter"..p]:setText(g.databaseManager.affixReader:getRowById(q[1])["display_name"]..":")
a["label_attrAfter_num"..p]:setText(q[2]*(a.arm["star_level"]+1))
else
a["label_name_attr"..p]:setVisible(false)
a["label_attr_num"..p]:setVisible(false)
a["label_name_attrAfter"..p]:setVisible(false)
a["label_attrAfter_num"..p]:setVisible(false)
end
end
a.label_lv:setText(a.arm["star_level"])
a.label_lvAfter2:setText(a.arm["star_level"]+1)
a._star1:setStarNum(a.arm["star_level"])
a._star2:setStarNum(a.arm["star_level"]+1)
end
end
S[8426]=function(a)
a.panel=g.baseJsonUI:new("UI_jewel_darkGold_preview")
a.panel:getUIByName("Panel_2"):setTouchEnabled(false)
a.panel:getUIByName("Image_bg2"):setTouchEnabled(true)
a:addWidget(a.panel)
a._lb_name=a.panel:getUIByName("Label_heroname")
a._lb_pinji=a.panel:getUIByName("Label_pinji")
a.listView=a.panel:getUIByName("ListView_newhero_des")
a._panel_arm=a.panel:getUIByName("Panel_hero")
local b=lang("ui_3059")
local c=a.panel:getUIByName("Label_title")
c:setText(b)
local d=""
local e=0
local f=nil
if a.arm:isDarkGoldMax()then
d=a.arm["dbItem"]["name"]
f=a.arm["dbItem"]["id"]
e=a.arm["dbItem"].item_class
else
local h=a.arm["dbItem"]["darkGold_id"]
local i=g.itemFactory:getRecord(h)
d=i["name"]
f=i["id"]
e=i.item_class
end
a._lb_name:setText(d)
a._lb_pinji:setText(e)
local j=ccc3(g.qualityColourConst.getColourByQualityId(8))
a._lb_name:setColor(j)
a:addArmIcon(f)
if ArmConst.isArm(a.arm.type)then
a:initArmAttr(f)
else
if a.arm["dbItem"]["darkGold_gift"]and#a.arm["dbItem"]["darkGold_gift"]>0 then
local k=ArmDarkGoldAttrItemGift:new()
k:setData(a.arm["dbItem"]["darkGold_gift"])
a.listView:pushBackCustomItem(k)
end
if(ArmConst.isPet(a.arm.type))then
local l=a.arm.dbItem.darkGold_skill
if l then
local m=PetGoldItemSkill:new()
m:setData({l})
a.listView:pushBackCustomItem(m)
end
end
local n=ArmJiBanPanel:new()
local o=lang("ui_226")
if(ArmConst.isAwake(a.arm.type))then
o=lang("arm_17")
local p=a.arm["dbItem"]["darkGold_union"]
n:setData(p,o)
a.listView:pushBackCustomItem(n)
elseif(ArmConst.isTreasure(a.arm.type))then
o=lang("translate_642")
local q={}
if a.arm:isDarkGoldMax()then
gold_union=a.arm["dbItem"]["darkGold_union"]
else
local r=g.itemFactory:getRecord(a.arm["dbItem"]["darkGold_id"])
gold_union=r["darkGold_union"]
end
n:setData(gold_union,o)
a.listView:pushBackCustomItem(n)
elseif ArmConst.isGodArm(a.arm.type)then
local s=a.arm.dbItem
if not a.arm:isDarkGoldMax()then
s=g.itemFactory:getRecord(a.arm["dbItem"]["darkGold_id"])
end
n=GodArmInfoItemUnion:new()
n:setDbItem(s)
a.listView:pushBackCustomItem(n)
elseif ArmConst.isArm(a.arm.type)then
o=lang("translate_643")
local t={}
if a.arm:isDarkGoldMax()then
gold_union=a.arm["dbItem"]["union_hero"]
else
local u=g.itemFactory:getRecord(a.arm["dbItem"]["darkGold_id"])
gold_union=u["union_hero"]
end
n:setData(gold_union,o)
a.listView:pushBackCustomItem(n)
end
end
end
S[8427]=function(a)
a:setAllBtnNotEnabled()
if not a._data then
return
end
local b=a._data["uname"]or" "
local c=a._data.server_id
local d=string.format(".s%s",c%10000)
a._lb_name:setText(b..d)
local e=a._data["level"]or" "
a._lb_level:setText(tostring(e))
local f=a._data["fight_force"]or 0
a._lb_ability:setText(tostring(f))
local h=a._data["sign_num"]or 0
a._lb_his_contri:setText(h)
local i=a._data["contri_type"]or 0
local j=not a._data["can_sign"]
local k=41
local l=340
if j then
a._lb_contri_1:setVisible(true)
else
a._lb_contri_1:setVisible(false)
end
local m=tonumber(a._data["status"]or 0)
local n=" "
if LegionCrossServerConst.ON_LINE==m then
n=lang("legion_online")
a._lb_line:setColor(ccc3(30,249,82))
elseif LegionCrossServerConst.OFF_LINE==m then
local o=a._data["logoff_time"]
local p=g.timeManager:getServerTime()
n=g.timeUtil:getFormatPassTime(p-o)
a._lb_line:setColor(ccc3(0xbe,0xbe,0xbe))
end
a._lb_line:setText(n)
local q=a._data["member_type"]
local r=g.databaseManager.clanCrossServerPrivilegeReader:getInfoByPost(q)
local s={}
s[LegionCrossServerConst.LEADER]=string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_juexingjin")
s[LegionCrossServerConst.VICE_LEADER]=string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_juexingyin")
if LegionCrossServerConst.LEADER==tonumber(q)or LegionCrossServerConst.VICE_LEADER==tonumber(q)then
local t=s[tonumber(q)]
a._img_gold_icon:loadTexture(t)
a._img_gold_icon:setVisible(true)
else
a._img_gold_icon:setVisible(false)
end
local u=r["position_icon"]
if u then
local v=string.format("%s%s",g.resPathConst.GameImage,u)
a._img_post_position:loadTexture(v)
end
local w=false
local x=a._data["pid"]
local y=a._data["server_id"]
local z=ccp(680,70)
local A=ccp(680,95)
local B=ccp(680,40)
if g.mainData.userdata.pid==x and y==g.mainData.userdata.server_id then
w=true
a._btn_quit:setTouchEnabled(true)
a._btn_quit:setVisible(true)
a._btn_quit:setPosition(z)
end
local C=g.mainData.legionCrossServerData:getGuildMemberType()
if not w then
if LegionCrossServerConst.LEADER==tonumber(q)then
a._btn_check:setTouchEnabled(true)
a._btn_check:setVisible(true)
a._btn_check:setPosition(A)
a._btn_impeach:setTouchEnabled(true)
a._btn_impeach:setVisible(true)
a._btn_impeach:setPosition(B)
else
local D=g.databaseManager.clanCrossServerPrivilegeReader:canSubmember(C)
if D then
a._btn_check:setTouchEnabled(true)
a._btn_check:setVisible(true)
a._btn_check:setPosition(A)
a._btn_remove:setTouchEnabled(true)
a._btn_remove:setVisible(true)
a._btn_remove:setPosition(B)
else
a._btn_check:setTouchEnabled(true)
a._btn_check:setVisible(true)
a._btn_check:setPosition(z)
end
end
end
end
S[8428]=function(a)
a.panel=g.baseJsonUI:new("UI_redArm_main")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a.panel)
a.panel_arm1=a.panel:getUIByName("Panel_arm1")
a.panel_arm2=a.panel:getUIByName("Panel_arm2")
a.label_name1=a.panel:getUIByName("Label_name1")
a.label_name2=a.panel:getUIByName("Label_name2")
a.label_zizhi1=a.panel:getUIByName("Label_zizhi1")
a.label_zizhi2=a.panel:getUIByName("Label_zizhi2")
a.panel_icon1=a.panel:getUIByName("Panel_icon1")
a.panel_icon2=a.panel:getUIByName("Panel_icon2")
a.label_icon1_name=a.panel:getUIByName("Label_icon1_name")
a.label_icon2_name=a.panel:getUIByName("Label_icon2_name")
a.label_icon1_num=a.panel:getUIByName("Label_icon1_num")
a.label_icon2_num=a.panel:getUIByName("Label_icon2_num")
a.label_lv=a.panel:getUIByName("Label_lv")
a.label_lvAfter2=a.panel:getUIByName("Label_lvAfter2")
a.label_name_lv=a.panel:getUIByName("Label_name_lv")
a.label_name_lvAfter=a.panel:getUIByName("Label_name_lvAfter")
a.label_name_attr1=a.panel:getUIByName("Label_name_attr1")
a.label_attr_num1=a.panel:getUIByName("Label_attr_num1")
a.label_name_attr2=a.panel:getUIByName("Label_name_attr2")
a.label_attr_num2=a.panel:getUIByName("Label_attr_num2")
a.label_name_attr3=a.panel:getUIByName("Label_name_attr3")
a.label_attr_num3=a.panel:getUIByName("Label_attr_num3")
a.label_name_attr4=a.panel:getUIByName("Label_name_attr4")
a.label_attr_num4=a.panel:getUIByName("Label_attr_num4")
a.label_name_attrAfter1=a.panel:getUIByName("Label_name_attrAfter1")
a.label_attrAfter_num1=a.panel:getUIByName("Label_attrAfter_num1")
a.label_name_attrAfter2=a.panel:getUIByName("Label_name_attrAfter2")
a.label_attrAfter_num2=a.panel:getUIByName("Label_attrAfter_num2")
a.label_name_attrAfter3=a.panel:getUIByName("Label_name_attrAfter3")
a.label_attrAfter_num3=a.panel:getUIByName("Label_attrAfter_num3")
a.label_name_attrAfter4=a.panel:getUIByName("Label_name_attrAfter4")
a.label_attrAfter_num4=a.panel:getUIByName("Label_attrAfter_num4")
a.label_cost_num=a.panel:getUIByName("Label_cost_num")
a.panel_stargift=a.panel:getUIByName("Panel_stargift")
a.label_stargift=a.panel:getUIByName("Label_stargift")
g.util.addLabelStroke(a.label_stargift,ccc3(0,0,0))
a.panel_stargift:setVisible(false)
a.panel_cost=a.panel:getUIByName("Panel_cost")
a.button_toRed=a.panel:getUIByName("Button_toRed")
a.button_toRed:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.image_yulan=a.panel:getUIByName("Image_yulan")
a.label_des_1=a.panel:getUIByName("Label_des_1")
a.label_des_1:setText(lang("armRed_9"))
a.image_title=a.panel:getUIByName("Image_title")
a.label_awake=a.panel:getUIByName("Label_jewel")
a.label_awake:setVisible(false)
a.slot1=BaseItemSlot:new()
a.slot1:regUi(a.panel_icon1)
a.slot2=BaseItemSlot:new()
a.slot2:regUi(a.panel_icon2)
UIEffectUtil:playArmature("shenghongTX_bg_down",nil,ccp(0,0),0,a.panel:getUIByName("Panel_effect"))
UIEffectUtil:playArmature("shenghongTX_bg_up",nil,ccp(0,0),0,a.panel:getUIByName("Panel_effect"))
a.label_name_attr4:setVisible(false)
a.label_attr_num4:setVisible(false)
a.label_name_attrAfter4:setVisible(false)
a.label_attrAfter_num4:setVisible(false)
end
S[8429]=function(a)
a.button_change:setVisible(false)
a.button_takeOff:setVisible(false)
a.panelNotGet:setVisible(false)
a.imageLv:setVisible(false)
a.labelLv:setVisible(false)
a.labelSuiPian:setVisible(false)
a.labelSuiPianNum:setVisible(false)
a.progressRed:setVisible(false)
a.buttonCompose:setVisible(false)
a.buttonGet:setVisible(false)
a.buttonProgress:setVisible(false)
a.imgLvMax:setVisible(false)
local b,c=a.item.dbItem.fragment_id[1][1],a.item.dbItem.fragment_id[1][2]
local d=g.mainData.bagData:getNumByTempId(b)
if(a.type==TYPE_DEFAULT)then
if not a.item.isActivate then
if a.effect then
a.effect:setVisible(false)
a.effectDown:setVisible(false)
a.effectUp:setVisible(false)
end
a.panelNotGet:setVisible(true)
local e=d>c and 100 or d/c*100
a.progressBarFragment:setPercent(e)
a.labelFragmentNum:setText(string.format("%s/%s",d,c))
if d>=c then
a.buttonCompose:setVisible(true)
a.buttonGet:setVisible(false)
else
a.buttonCompose:setVisible(false)
a.buttonGet:setVisible(true)
end
else
a.imageLv:setVisible(true)
a.labelLv:setVisible(true)
a.labelLv:setText(a.item.progress_level..lang("arm_26"))
a.labelSuiPian:setVisible(true)
a.labelSuiPianNum:setVisible(true)
a.labelSuiPianNum:setText(d)
if a.item:getNextLevel()then
a.buttonProgress:setVisible(true)
a.imgLvMax:setVisible(false)
else
a.buttonProgress:setVisible(false)
a.imgLvMax:setVisible(true)
end
if not next(a.item.dbItem.spine)then
if not a.effect then
a.effect=UIEffectUtil:playArmature("jm_effect_fazhen",nil,ccp(220,155),1,a.panelEffect)
a.effectDown=UIEffectUtil:playArmature("jm_effect_down",nil,ccp(220,65),1,a.panelEffectDown)
a.effectUp=UIEffectUtil:playArmature("jm_effect_up",nil,ccp(220,65),1,a.panelEffectUp)
end
a.effect:setVisible(true)
a.effectDown:setVisible(true)
a.effectUp:setVisible(true)
end
end
a.button_change:setVisible(false)
a.button_takeOff:setVisible(false)
elseif a.type==TYPE_FORMATION then
a.button_change:setVisible(true)
a.button_takeOff:setVisible(true)
a.imageLv:setVisible(true)
a.labelLv:setVisible(true)
if a.item:getNextLevel()then
a.buttonProgress:setVisible(true)
a.imgLvMax:setVisible(false)
else
a.buttonProgress:setVisible(false)
a.imgLvMax:setVisible(true)
end
a.labelLv:setText(a.item.progress_level..lang("arm_26"))
if not next(a.item.dbItem.spine)then
if not a.effect then
a.effect=UIEffectUtil:playArmature("jm_effect_fazhen",nil,ccp(220,155),1,a.panelEffect)
a.effectDown=UIEffectUtil:playArmature("jm_effect_down",nil,ccp(220,65),1,a.panelEffectDown)
a.effectUp=UIEffectUtil:playArmature("jm_effect_up",nil,ccp(220,65),1,a.panelEffectUp)
end
a.effect:setVisible(true)
a.effectDown:setVisible(true)
a.effectUp:setVisible(true)
end
elseif a.type==TYPE_PREVIEW then
end
end
S[8430]=function(a)
a.panel=g.baseJsonUI:new("UI_arm_colorGold_preview")
a.panel:getUIByName("Panel_2"):setTouchEnabled(false)
a.panel:getUIByName("Image_bg2"):setTouchEnabled(true)
a:addWidget(a.panel)
a._lb_name=a.panel:getUIByName("Label_heroname")
a.listView=a.panel:getUIByName("ListView_newhero_des")
a._panel_arm=a.panel:getUIByName("Panel_hero")
local b=lang("ui_3858")
local c=a.panel:getUIByName("Label_title")
c:setText(b)
local d=""
local e=0
local f=nil
if a.arm:isColorGoldMax()then
d=a.arm["dbItem"]["name"]
f=a.arm["dbItem"]["id"]
e=a.arm["dbItem"].item_class
else
local h=a.arm["dbItem"]["after_colorGold"]
local i=g.itemFactory:getRecord(h)
d=i["name"]
f=i["id"]
e=i.item_class
end
a._lb_name:setText(d)
local j=ccc3(g.qualityColourConst.getColourByQualityId(10))
a._lb_name:setColor(j)
a:addArmIcon(f)
if ArmConst.isArm(a.arm.type)then
a:initArmAttr(f)
else
if(ArmConst.isPet(a.arm.type))then
local k=a.arm.dbItem.colorGold_skill
if k then
local l=PetGoldItemSkill:new()
l:setData({k})
a.listView:pushBackCustomItem(l)
end
end
local m=ArmJiBanPanel:new()
local n=lang("ui_226")
if(ArmConst.isAwake(a.arm.type))then
n=lang("arm_17")
local o=a.arm["dbItem"]["colorGold_union1"]
m:setData(o,n)
a.listView:pushBackCustomItem(m)
elseif(ArmConst.isTreasure(a.arm.type))then
n=lang("translate_642")
local p={}
if a.arm:isColorGoldMax()then
gold_union=a.arm["dbItem"]["colorGold_union1"]
else
local q=g.itemFactory:getRecord(a.arm["dbItem"]["after_colorGold"])
gold_union=q["colorGold_union1"]
end
m:setData(gold_union,n)
a.listView:pushBackCustomItem(m)
elseif ArmConst.isGodArm(a.arm.type)then
local r=a.arm.dbItem
if not a.arm:isColorGoldMax()then
r=g.itemFactory:getRecord(a.arm["dbItem"]["after_colorGold"])
end
m=GodArmInfoItemUnion:new()
m:setDbItem(r)
a.listView:pushBackCustomItem(m)
elseif ArmConst.isArm(a.arm.type)then
n=lang("translate_643")
local s={}
if a.arm:isPurpleGoldMax()then
gold_union=a.arm["dbItem"]["union_hero"]
else
local t=g.itemFactory:getRecord(a.arm["dbItem"]["after_purpleGold"])
gold_union=t["union_hero"]
end
m:setData(gold_union,n)
a.listView:pushBackCustomItem(m)
else
local u=g.itemFactory:getItemTypeByTid(a.arm.dbItem.id)
if g.itemConsts.ITEM_TYPE_BROCHURE==u then
if a.arm["dbItem"]["purpleGold_gift"..a.arm.route]and#a.arm["dbItem"]["purpleGold_gift"..a.arm.route]>0 then
local v=ArmPurpleGoldAttrItemGift:new()
v:setData(a.arm["dbItem"]["purpleGold_gift"..a.arm.route])
a.listView:pushBackCustomItem(v)
end
local w=a.arm.dbItem.colorGold_skill
if w then
local x=PetGoldItemSkill:new()
x:setData({w})
a.listView:pushBackCustomItem(x)
end
end
end
end
end
S[8431]=function(a,b)
if not b then
return
end
local c=a._data["tempItemType"]
local d=""
local e=nil
if g.priceTypeConst.HERO==c then
a._lb_att1_name:setText(string.format("%s:",lang("talent")))
a._lb_att2_name:setText(string.format("%s:",lang("hero_star")))
a._lb_att3_name:setText(lang("ui_2062"))
a._lb_att1:setText(b.record["qualification"])
a._lb_att4:setText("+ "..b["evolve_level"])
local f=b["star_pos"]or 0
local h=b["star_level"]or 0
local i=string.format(lang("hero_star_level"),h,f)
a._lb_att2:setText(i)
a._lb_level:setText(string.format("LV.%s",b.level))
d=b:getName()
e=ccc3(g.qualityColourConst.getColourByQualityId(b.record.init_quality))
local j,k=b:getAwakeRankAndLevel()
a._lb_att3:setText(string.format(lang("translate_1037"),j,k))
elseif g.priceTypeConst.ITEM==c then
local l=b["templateId"]
local m=g.itemFactory:getItemTypeByTid(l)
local n=g.itemFactory:getRecord(l)
d=n["name"]
e=ccc3(g.qualityColourConst.getColourByQualityId(n.quality))
if g.itemConsts.ITEM_TYPE_TREASURE==b.tempItemType then
a._lb_level:setText(" ")
a._lb_att3_name:setText(" ")
a._lb_att3:setText(" ")
a._lb_att4:setText(" ")
a._lb_att1_name:setText(string.format("%s:",lang("strength")))
a._lb_att2_name:setText(string.format("%s:",lang("advance")))
a._lb_att1:setText(b["reinforce_level"])
a._lb_att2:setText(b["progress_level"])
elseif g.itemConsts.ITEM_TYPE_AWAKE==b.tempItemType then
a._lb_level:setText(" ")
a._lb_att2_name:setText(" ")
a._lb_att2:setText(" ")
a._lb_att3_name:setText(" ")
a._lb_att3:setText(" ")
a._lb_att4:setText(" ")
a._lb_att1_name:setText(string.format("%s:",lang("hero_jinjie")))
a._lb_att1:setText(b["progress_level"])
elseif g.itemConsts.ITEM_TYPE_GOD==b.tempItemType then
a._lb_level:setText(" ")
a._lb_att2_name:setText(" ")
a._lb_att2:setText(" ")
a._lb_att3_name:setText(" ")
a._lb_att3:setText(" ")
a._lb_att4:setText(" ")
a._lb_att1_name:setText(lang("ui_579"))
a._lb_att1:setText(b["upgrade_level"])
elseif g.itemConsts.ITEM_TYPE_GOD_ANIMAL==b.tempItemType then
a._lb_level:setText(string.format("LV.%s",b.reinforce_level))
a._lb_att4:setText("+ "..b["progress_level"])
a._lb_att1_name:setText(lang("ui_2944"))
a._lb_att1:setText(b["star_level"])
a._lb_att2_name:setText(" ")
a._lb_att2:setText(" ")
a._lb_att3_name:setText(" ")
a._lb_att3:setText(" ")
elseif g.itemConsts.ITEM_TYPE_BROCHURE==b.tempItemType then
a._lb_level:setText(string.format("LV.%s",b.reinforce_level))
a._lb_att4:setText("")
a._lb_att1_name:setText(lang("ui_4539"))
a._lb_att1:setText(n["quality"])
a._lb_att2_name:setText(lang("ui_2944"))
a._lb_att2:setText(b["progress_level"])
a._lb_att3_name:setText(" ")
a._lb_att3:setText(" ")
end
end
a._lb_name:setText(d)
a._lb_name:setColor(e)
end
S[8432]=function(a,b,c)
super.setData(a,b,c)
a.index=c
local d=g.databaseManager.playerTitleReader:getRowById(b)
local e=g.timeManager:getServerTime()
local f=playerTitleData.titleData[b]
local h=f.achieveCData
a.nameLab:setText(d.des)
local i=ccc3(g.qualityColourConst.getColourByQualityId(d.quality))
a.nameLab:setColor(i)
if d.quality==11 then
g.util.addLabelStroke(a.nameLab,ccc3(0x5b,0x30,0x0a))
end
if d.show_type==1 then
a.profileLab:setVisible(true)
a.profileImg:setVisible(false)
a.profileLab:setText(d.name)
a.profileLab:setColor(g.util.getColorByString(d.colour))
elseif d.show_type==2 then
a.profileLab:setVisible(false)
a.profileImg:setVisible(true)
a.profileImg:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,d.large_pic))
elseif d.show_type==3 then
a.profileLab:setVisible(false)
a.profileImg:setVisible(false)
local j={}
j.type=g.modelConst.MT_NORMALEFFECT
j.motion_id=d.arma_file
j.path="common/"
a.armature=g.actionDisplayManager:getActionSprite(j)
a.armature:setScale(d.scale or 1)
a.armaturePnl:addNode(a.armature)
a.armature:playArmature(d.large_pic)
end
if d.is_infinite==1 then
a.restLab:setVisible(false)
a.infiniteLab:setText(lang("translate_1196"))
else
a.restLab:setVisible(true)
a.infiniteLab:setText(lang("ui_2189"))
end
a.infiniteLab:setColor(i)
if d.quality==11 then
g.util.addLabelStroke(a.infiniteLab,ccc3(0x5b,0x30,0x0a))
end
local k=""
if d.equip_all==1 then
k=lang("translate_1251")
else
k=lang("translate_1252")
end
a.equipAttrLab:setText(string.format("%s %s",a:getStrByAttrList(d.equip_attr),k))
a.openAttrLab:setText(a:getStrByAttrList(d.open_attr))
if h.display_type==1 then
a.progressLab:setVisible(true)
a.progressLab:setText(string.format("(%d/%d)",f.data,f.target_num))
else
a.progressLab:setVisible(false)
end
if playerTitleData:checkTitleAct(f)then
if d.is_infinite==1 then
a.restTimeLab:setText(lang("translate_1197"))
else
a.conuntTime=f.time+f.titleCData.time-e
a.restTimeLab:setText(g.timeUtil:getTimeStringLongTime(a.conuntTime))
a.conuntTimer=g.timerManager:addTimer(1,a.countDownCB,a.countDownCBFinish,a.conuntTime,a,a,0)
end
a:setFunctionBtn(3)
if b==playerTitleData.equipShow then
a.equipShowBtn:setTouchEnabled(false)
g.util:shader(a.equipShowBtn,1,true)
else
a.equipShowBtn:setTouchEnabled(true)
g.util:shader(a.equipShowBtn,0,true)
end
if b==playerTitleData.equipAttr then
a.equipAttrBtn:setTouchEnabled(false)
g.util:shader(a.equipAttrBtn,1,true)
a.equipAttrLab:setColor(ccc3(0xff,0xc8,0x5c))
else
a.equipAttrBtn:setTouchEnabled(true)
g.util:shader(a.equipAttrBtn,0,true)
a.equipAttrLab:setColor(ccc3(0xff,0xf8,0xd0))
end
a.openAttrLab:setColor(ccc3(0xff,0xc8,0x5c))
else
if d.is_infinite==0 then
a.restTimeLab:setText(g.timeUtil:getTimeStringLongTime(f.titleCData.time))
else
a.restTimeLab:setText(lang("translate_1198"))
end
if f.data>=f.target_num then
a:setFunctionBtn(2)
else
a:setFunctionBtn(1)
end
a.equipAttrLab:setColor(ccc3(0xff,0xf8,0xd0))
a.openAttrLab:setColor(ccc3(0xff,0xf8,0xd0))
end
end
S[8433]=function(a)
a.bgPnl=a.panel:getUIByName("Panel_bg")
a.timeLab=a.panel:getUIByName("Label_time")
a.timeDesLab=a.panel:getUIByName("Label_timeDes")
a.fightDesLab=a.panel:getUIByName("Label_fightDes")
a.zhuweiBtn=a.panel:getUIByName("Button_zhuwei")
a.zhuweiRedP=a.panel:getUIByName("Image_zhuweiRedP")
a.groupPnl=a.panel:getUIByName("Panel_group")
a.groupBtn1=a.panel:getUIByName("Button_group1")
a.groupBtn2=a.panel:getUIByName("Button_group2")
a.groupBtn3=a.panel:getUIByName("Button_group3")
a.groupBtn4=a.panel:getUIByName("Button_group4")
a.showBtn=a.panel:getUIByName("Button_huigu")
a.sessLab=a.panel:getUIByName("Label_order")
a.textBgImg=a.panel:getUIByName("Image_smallBg")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.matchComp1=g.baseJsonUI:new("UI_CSTeamBattle_promotion32qiang_cell")
a.bgPnl:addChild(a.matchComp1)
a.matchComp2=g.baseJsonUI:new("UI_CSTeamBattle_promotion4qiang_cell")
a.bgPnl:addChild(a.matchComp2)
a.playerUIList={{},{}}
a.reportUIList={{},{}}
a.lineUIList={{},{}}
for b=1,7 do
a.reportUIList[1][b]=a.matchComp1:getUIByName("Button_zhankuang"..b)
end
for c=1,3 do
a.reportUIList[2][c]=a.matchComp2:getUIByName("Button_zhankuang"..c)
end
for d=1,11 do
a.playerUIList[1][d]=TeamBattleCSPromotionItem:new(1)
a.matchComp1:getUIByName("Image_photo_frame"..d):addChild(a.playerUIList[1][d],1)
end
for e=1,5 do
a.playerUIList[2][e]=TeamBattleCSPromotionItem:new(2)
a.matchComp2:getUIByName("Image_photo_frame"..e):addChild(a.playerUIList[2][e],1)
end
for f=1,14 do
a.lineUIList[1][f]=a.matchComp1:getUIByName("Image_line"..f)
end
for h=1,6 do
a.lineUIList[2][h]=a.matchComp2:getUIByName("Image_line"..h)
end
UIEffectUtil:playArmature("qunxiongzhengbaTX_guanjun_1",nil,ccp(0,0),0,a.matchComp1:getUIByName("Image_photo_frame11"))
UIEffectUtil:playArmature("qunxiongzhengbaTX_guanjun_2",nil,ccp(0,0),0,a.matchComp2:getUIByName("Image_photo_frame5"))
g.util.addLabelStroke(a.sessLab,ccc3(0x61,0x1b,0x02))
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local i={}
i[a.groupBtn1]=function()a:tabsBtnHandler(1)end
i[a.groupBtn2]=function()a:tabsBtnHandler(2)end
i[a.groupBtn3]=function()a:tabsBtnHandler(3)end
i[a.groupBtn4]=function()a:tabsBtnHandler(4)end
a.tabButtons:setAllDefaultSound()
a.tabButtons:setButtons(i)
a.tabButtons:setDefaultSelect(a.groupBtn1)
a:tabsBtnHandler(1)
local j={}
for k=1,7 do
j["Button_zhankuang"..k]=
function()
a:checkReportHandler(1,k)
end
end
a.matchComp1:addEvent(j)
local l={}
for m=1,7 do
l["Button_zhankuang"..m]=g.soundConst.SOUND_UI_NORMAL_CLICK
end
a.matchComp1:addTouchBeginSoundMap(l)
local n={}
for o=1,3 do
n["Button_zhankuang"..o]=
function()
a:checkReportHandler(2,o)
end
end
a.matchComp2:addEvent(n)
local p={}
for q=1,3 do
p["Button_zhankuang"..q]=g.soundConst.SOUND_UI_NORMAL_CLICK
end
a.matchComp2:addTouchBeginSoundMap(p)
a.sessLab:setText(teamBattleCSProxy.sess)
end
S[8434]=function(a,b)
a._chapterDto=b
local c=a._chapterDto:getProgressMaxStarNum()
local d=proxy:getChapterStarNum(a._chapterDto.id)
a._scorePro:setPercent(d/c*100)
a._totalStarNumLbl:setText(string.format("/%d",c))
a._gotStarNumLbl:setText(d)
local e=a._scorePro:getSize().width
local f=0
local h=1
local i=a._chapterDto:getScoreByBoxIndex(2)
if i then
h=h+1
i=a._chapterDto:getScoreByBoxIndex(3)
if i then
h=h+1
end
end
local j=3-h
i=a._chapterDto:getScoreByBoxIndex(1)
if i then
a._panel1:setVisible(true)
a._starNumLbl1:setText(tostring(i))
a._panel1:setPositionX(i*e/c-f-a._panel1:getSize().width/2)
if d>=i then
a._boxBtn1:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_full",2+j)))
if not a._armature1 then
a._armature1=UIEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,0),1,a._boxBtn1)
a._armature1_down=UIEffectUtil:playArmature("baoxiangTX_A_2",nil,ccp(0,0),1,a._boxBtn1,-999)
a._armature1:setScale(0.7)
a._armature1_down:setScale(0.7)
end
else
a._boxBtn1:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_close",2+j)))
a:_clearArmatureByIndex(1)
end
a._boxBtn1:loadTextureDisabled(string.format("%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_open",2+j)))
else
a._panel1:setVisible(false)
a:_clearArmatureByIndex(1)
end
i=a._chapterDto:getScoreByBoxIndex(2)
if i then
a._panel2:setVisible(true)
a._starNumLbl2:setText(tostring(i))
a._panel2:setPositionX(i*e/c-f-a._panel2:getSize().width/2)
if d>=i then
a._boxBtn2:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_full",3+j)))
if not a._armature2 then
a._armature2=UIEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,0),1,a._boxBtn2)
a._armature2_down=UIEffectUtil:playArmature("baoxiangTX_A_2",nil,ccp(0,0),1,a._boxBtn2,-999)
a._armature2:setScale(0.7)
a._armature2_down:setScale(0.7)
end
else
a._boxBtn2:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_close",3+j)))
a:_clearArmatureByIndex(2)
end
a._boxBtn2:loadTextureDisabled(string.format("%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_open",3+j)))
else
a._panel2:setVisible(false)
a:_clearArmatureByIndex(2)
end
i=a._chapterDto:getScoreByBoxIndex(3)
if i then
a._panel3:setVisible(true)
a._starNumLbl3:setText(tostring(i))
a._panel3:setPositionX(i*e/c-f-a._panel3:getSize().width/2)
if d>=i then
a._boxBtn3:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_full",4+j)))
if not a._armature3 then
a._armature3=UIEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,0),1,a._boxBtn3)
a._armature3_down=UIEffectUtil:playArmature("baoxiangTX_A_2",nil,ccp(0,0),1,a._boxBtn3,-999)
a._armature3:setScale(0.7)
a._armature3_down:setScale(0.7)
end
else
a._boxBtn3:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_close",4+j)))
a:_clearArmatureByIndex(3)
end
a._boxBtn3:loadTextureDisabled(string.format("%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_open",4+j)))
else
a._panel3:setVisible(false)
a:_clearArmatureByIndex(3)
end
a:refreshDynamicData()
end
S[8435]=function(a)a._panel=g.baseJsonUI:new"UI_replace_heroPanel"a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:createTabSound())local b=a._panel:getUIByName"Label_des"b:setText(lang"consume"..":")a._btn_add=a._panel:getUIByName"Button_add"a._btn_select=a._panel:getUIByName"Button_select"a._btn_swap=a._panel:getUIByName"Button_replace"a._btn_swap:setTitleText(lang"swap_name")a._btn_swap:enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)a._btn_swap:setTitleOffsetPosition(ccp(0,2))local c=a._panel:getUIByName"Button_scan"c:setTitleText(lang"swap_scan")c:enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)c:setTitleOffsetPosition(ccp(0,2))a._lb_add=a._panel:getUIByName"Label_add"a._lb_select=a._panel:getUIByName"Label_select"g.util.addLabelStroke(a._lb_add,ccc3(0,0,0))g.util.addLabelStroke(a._lb_select,ccc3(0,0,0))a._lb_cost=a._panel:getUIByName"Label_goldNum"a._img_cost=a._panel:getUIByName"Image_gold"a._panel_cost=a._panel:getUIByName"Panel_des"g.util.addLabelStroke(b,ccc3(0,0,0))g.util.addLabelStroke(a._lb_cost,ccc3(0,0,0))a._panel_add_icon=a._panel:getUIByName"Panel_beforeClick"a._panel_select_icon=a._panel:getUIByName"Panel_afterClick"a._panel_add_info=a._panel:getUIByName"Panel_before_info"a._panel_select_info=a._panel:getUIByName"Panel_after_info"a._lb_add_att1_name=a._panel:getUIByName"Label_before_attr1"a._lb_add_att1=a._panel:getUIByName"Label_before_attrNum1"a._lb_add_att2_name=a._panel:getUIByName"Label_before_attr2"a._lb_add_att2=a._panel:getUIByName"Label_before_attrNum2"a._lb_add_att3_name=a._panel:getUIByName"Label_before_attr3"a._lb_add_att3=a._panel:getUIByName"Label_before_attrNum3"a._lb_add_name=a._panel:getUIByName"Label_name1"a._lb_add_att4_name=a._panel:getUIByName"Label_before_attr4"a._lb_add_att4=a._panel:getUIByName"Label_before_attrNum4"a._lb_select_att1_name=a._panel:getUIByName"Label_after_attr1"a._lb_select_att1=a._panel:getUIByName"Label_after_attrNum1"a._lb_select_att2_name=a._panel:getUIByName"Label_after_attr2"a._lb_select_att2=a._panel:getUIByName"Label_after_attrNum2"a._lb_select_att3_name=a._panel:getUIByName"Label_after_attr3"a._lb_select_att3=a._panel:getUIByName"Label_after_attrNum3"a._lb_select_name=a._panel:getUIByName"Label_name2"a._lb_select_att4_name=a._panel:getUIByName"Label_after_attr4"a._lb_select_att4=a._panel:getUIByName"Label_after_attrNum4"g.util.addLabelStroke(a._lb_add_att1_name,ccc3(0,0,0))g.util.addLabelStroke(a._lb_add_att2_name,ccc3(0,0,0))g.util.addLabelStroke(a._lb_add_att3_name,ccc3(0,0,0))g.util.addLabelStroke(a._lb_add_att4_name,ccc3(0,0,0))g.util.addLabelStroke(a._lb_add_att1,ccc3(0,0,0))g.util.addLabelStroke(a._lb_add_att2,ccc3(0,0,0))g.util.addLabelStroke(a._lb_add_att3,ccc3(0,0,0))g.util.addLabelStroke(a._lb_add_att4,ccc3(0,0,0))g.util.addLabelStroke(a._lb_add_name,ccc3(0,0,0))g.util.addLabelStroke(a._lb_select_att1_name,ccc3(0,0,0))g.util.addLabelStroke(a._lb_select_att2_name,ccc3(0,0,0))g.util.addLabelStroke(a._lb_select_att3_name,ccc3(0,0,0))g.util.addLabelStroke(a._lb_select_att4_name,ccc3(0,0,0))g.util.addLabelStroke(a._lb_select_att1,ccc3(0,0,0))g.util.addLabelStroke(a._lb_select_att2,ccc3(0,0,0))g.util.addLabelStroke(a._lb_select_att3,ccc3(0,0,0))g.util.addLabelStroke(a._lb_select_att4,ccc3(0,0,0))g.util.addLabelStroke(a._lb_select_name,ccc3(0,0,0))a._panel_awake=a._panel:getUIByName"Panel_button"a._img_point=a._panel:getUIByName"Image_point"a._names_table={lang"treasure",lang"item_jewel",lang"hero",lang"ui_1794",lang"ui_2058",lang"ui_2492"}end
S[8436]=function(a)
a.panel=g.baseJsonUI:new("UI_jewel_purpleGold_preview")
a.panel:getUIByName("Panel_2"):setTouchEnabled(false)
a.panel:getUIByName("Image_bg2"):setTouchEnabled(true)
a:addWidget(a.panel)
a._lb_name=a.panel:getUIByName("Label_heroname")
a._lb_pinji=a.panel:getUIByName("Label_pinji")
a.listView=a.panel:getUIByName("ListView_newhero_des")
a._panel_arm=a.panel:getUIByName("Panel_hero")
local b=lang("ui_3400")
local c=a.panel:getUIByName("Label_title")
c:setText(b)
local d=""
local e=0
local f=nil
if a.arm:isPurpleGoldMax()then
d=a.arm["dbItem"]["name"]
f=a.arm["dbItem"]["id"]
e=a.arm["dbItem"].item_class
else
local h=a.arm["dbItem"]["after_purpleGold"]
local i=g.itemFactory:getRecord(h)
d=i["name"]
f=i["id"]
e=i.item_class
end
a._lb_name:setText(d)
a._lb_pinji:setText(e)
local j=ccc3(g.qualityColourConst.getColourByQualityId(9))
a._lb_name:setColor(j)
a:addArmIcon(f)
if ArmConst.isArm(a.arm.type)then
a:initArmAttr(f)
else
if(ArmConst.isPet(a.arm.type))then
if a.arm["dbItem"]["purpleGold_gift"..a.arm.route]and#a.arm["dbItem"]["purpleGold_gift"..a.arm.route]>0 then
local k=ArmPurpleGoldAttrItemGift:new()
k:setData(a.arm["dbItem"]["purpleGold_gift"..a.arm.route])
a.listView:pushBackCustomItem(k)
end
local l=a.arm.dbItem.purpleGold_skill
if l then
local m=PetGoldItemSkill:new()
m:setData({l})
a.listView:pushBackCustomItem(m)
end
end
local n=ArmJiBanPanel:new()
local o=lang("ui_226")
if(ArmConst.isAwake(a.arm.type))then
if a.arm["dbItem"]["purpleGold_gift"..a.arm.route]and#a.arm["dbItem"]["purpleGold_gift"..a.arm.route]>0 then
local p=ArmPurpleGoldAttrItemGift:new()
p:setData(a.arm["dbItem"]["purpleGold_gift"..a.arm.route])
a.listView:pushBackCustomItem(p)
end
o=lang("arm_17")
local q=a.arm["dbItem"]["purpleGold_union1"]
n:setData(q,o)
a.listView:pushBackCustomItem(n)
elseif(ArmConst.isTreasure(a.arm.type))then
if a.arm["dbItem"]["purpleGold_gift"..a.arm.route]and#a.arm["dbItem"]["purpleGold_gift"..a.arm.route]>0 then
local r=ArmPurpleGoldAttrItemGift:new()
r:setData(a.arm["dbItem"]["purpleGold_gift"..a.arm.route])
a.listView:pushBackCustomItem(r)
end
o=lang("translate_642")
local s={}
if a.arm:isPurpleGoldMax()then
gold_union=a.arm["dbItem"]["purpleGold_union1"]
else
local t=g.itemFactory:getRecord(a.arm["dbItem"]["after_purpleGold"])
gold_union=t["purpleGold_union1"]
end
n:setData(gold_union,o)
a.listView:pushBackCustomItem(n)
elseif ArmConst.isGodArm(a.arm.type)then
if a.arm["dbItem"]["purpleGold_gift"]and#a.arm["dbItem"]["purpleGold_gift"]>0 then
local u=ArmPurpleGoldAttrItemGift:new()
u:setData(a.arm["dbItem"]["purpleGold_gift"])
a.listView:pushBackCustomItem(u)
end
local v=a.arm.dbItem
if not a.arm:isPurpleGoldMax()then
v=g.itemFactory:getRecord(a.arm["dbItem"]["after_purpleGold"])
end
n=GodArmInfoItemUnion:new()
n:setDbItem(v)
a.listView:pushBackCustomItem(n)
elseif ArmConst.isArm(a.arm.type)then
o=lang("translate_643")
local w={}
if a.arm:isPurpleGoldMax()then
gold_union=a.arm["dbItem"]["union_hero"]
else
local x=g.itemFactory:getRecord(a.arm["dbItem"]["after_purpleGold"])
gold_union=x["union_hero"]
end
n:setData(gold_union,o)
a.listView:pushBackCustomItem(n)
else
local y=g.itemFactory:getItemTypeByTid(a.arm.dbItem.id)
if g.itemConsts.ITEM_TYPE_BROCHURE==y then
if a.arm["dbItem"]["purpleGold_gift"..a.arm.route]and#a.arm["dbItem"]["purpleGold_gift"..a.arm.route]>0 then
local z=ArmPurpleGoldAttrItemGift:new()
z:setData(a.arm["dbItem"]["purpleGold_gift"..a.arm.route])
a.listView:pushBackCustomItem(z)
end
local A=a.arm.dbItem.purpleGold_skill
if A then
local B=PetGoldItemSkill:new()
B:setData({A})
a.listView:pushBackCustomItem(B)
end
end
end
end
end
