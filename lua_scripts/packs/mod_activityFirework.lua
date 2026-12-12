local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local
_RM=_P.rm local _RU=_P.ru _R("game/modules/activityFirework/ActivityFireworkCell",function(...)module(...,_SU
"BaseListViewCell",_PS)FireworkProxy=_RM"activityFirework.ActivityFireworkProxy"function ctor(a)super.ctor(a)a._proxy=
FireworkProxy:ins()a._panel=g.baseJsonUI:new("UI_activity_festival_fireworks_mainCell")a:addChild(a._panel)a._iconPanel1
=a._panel:getUIByName("Panel_icon")a._iconPanel2=a._panel:getUIByName("Panel_icon2")a._buttonGet=a._panel:getUIByName(
"Button_get")a._labelNum=a._panel:getUIByName("Label_number")a._panel:addEvent(a:_createEventTab())a._panel:addTouchBeginSoundMap(
a:_createTabSound())a._buttonGet:enableTitleStroke(ccc3(0x9e,0x29,0x1b),10,true);end function setData(a,b,c)super.setData(
a,b,c)a._data={b.item_num[1],b.fireworks_num[1]}a._data.exchange_num=b.exchange_num a._id=b.id a:_addIcon()end function
_createEventTab(a)local b={}b["Button_get"]=function()a:_reward()end return b end _B(_M,"_createTabSound",1945,
"_addIcon",7832)function _reward(a)if a._data[1][1]==g.priceTypeConst.ITEM then if not g.spendManager:checkItemIsEnoughByInfo(
a._data[1][2],a._data[1][3],true)then return else local b=a._data.exchange_num-a._proxy:getExchangeCountById(a._id)local
c=math.floor(g.mainData.bagData:getNumByTempId(a._data[1][2])/a._data[1][3])g.moduleManager.open(g.panelNameConst.batchBuyPanel2,{
id=a._data[2][2],rewardData=a._data[2],maxNum=math.min(c,b),title=lang("translate_1232"),tips=string.format(lang(
"translate_2261"),b),sureCb=function(b)a._proxy:exchangeFireworkById(a._id,b.num,function()g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{{
a._data[2][1],a._data[2][2],a._data[2][3]*b.num}})a:_refreshCount()end)end})end elseif not g.spendManager:checkIsEnoughByInfo(
a._data[1][1],a._data[1][3],true)then return else g.moduleManager.open(g.panelNameConst.batchBuyPanel2,{id=a._data[2][2],
rewardData=a._data[2],canBuyNum=a._proxy:getExchangeCountById(a._id),priceType=a._data[1][1],priceId=a._data[1][2],
priceNum=a._data[1][3],sureCb=function(b)a._proxy:exchangeFireworkById(a._id,b.num,function()g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{{
a._data[2][1],a._data[2][2],a._data[2][3]*b.num}})a:_refreshCount()end)end})end end function _refreshCount(a)local b=a._data.exchange_num
local c=a._proxy:getExchangeCountById(a._id)c=c or 0 a._labelNum:setText(b-c..'/'..b)if b-c<=0 then a._buttonGet:setTouchEnabled(
false)g.util:shader(a._buttonGet,1,true)else a._buttonGet:setTouchEnabled(true)g.util:shader(a._buttonGet,0,true)end if
g.mainData.activityFireworkData:getEndTime()-g.timeManager:getServerTime()<=g.mainData.activityFireworkData:getFireTime()
then a._buttonGet:setTouchEnabled(false)g.util:shader(a._buttonGet,1,true)end local d=g.mainData.bagData:getNumByTempId(
a._data[1][2])>=a._data[1][3]if d then a._icon1:changeLabelNumColorAndStroke(ccc3(0xff,0xff,0xff),ccc3(0,0,0))else a._icon1:changeLabelNumColorAndStroke(
ccc3(0xdc,0x37,0x37),ccc3(0,0,0))end end end)_R("game/modules/activityFirework/ActivityFireworkChooseCell",function(...)
module(...,_SU"BaseListViewCell",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"FireworkRewardItemCell=
_RM"activityFirework.ActivityFireworkRewardItemCell"function ctor(a)super.ctor(a)a._panel=g.baseJsonUI:new(
"UI_activity_festival_fireworks_chooseCell")a:addChild(a._panel)a:setSize(a._panel:getSize())a._panel:setTouchEnabled(
false)a._labelItem=a._panel:getUIByName("Label_item")a._labelNum=a._panel:getUIByName("Label_num")a._icon=a._panel:getUIByName(
"Image_icon")a._imageChoose=a._panel:getUIByName("Image_choose")a._labelItem:setText("")g.util.addLabelStroke(a._labelItem,
ccc3(0,0,0))end function setData(a,b,c)super.setData(a,b,c)a.data=b a._tid=b.tid a:_update()end function _update(a)a._labelNum:setText(
g.mainData.bagData:getNumByTempId(a._tid))local b=g.priceIconFactory:createIconByTable({4,a._tid,1},g.priceTypeConst.TYPE_5,
false,2,true,true)b:setPositionY(-20)a._icon:addChild(b)a._imageChoose:setVisible(false)end _B(_M,"setChosen",929)end)_R(
"game/modules/activityFirework/ActivityFireworkChoosePanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"FireworkChooseCell=_RM
"activityFirework.ActivityFireworkChooseCell"FireworkProxy=_RM"activityFirework.ActivityFireworkProxy"function ctor(a,b,
c)super.ctor(a,b)a._proxy=FireworkProxy:ins()a._db=g.mainData.activityFireworkData:getDbReader()a._cb=c a._num=0 a:initLayout()
a:setOutSideClose(true)end function getName(a)return g.panelNameConst.activityFireworkChoosePanel end function
initLayout(a)a._panel=g.baseJsonUI:new"UI_activity_festival_fireworks_choose"a._panel:setTouchEnabled(false)a:addWidget(
a._panel)a._labelTitle=a._panel:getUIByName"Label_title"a._labelNum=a._panel:getUIByName"Label_num"a._listViewShow=a._panel:getUIByName
"ListView_show"a._listViewAdapter=ListViewWithBaseCellAdapter:new()local b=#(g.mainData.activityFireworkData:getFireworkTidTab())
local c=math.floor((560-b*105)/(b-1))a._listViewAdapter:regUI(a._listViewShow,nil,105,c,1,204,0)a._listViewAdapter:regCellCreater(
a._cellCreater,a)a._listViewAdapter:regCellSelectedCallBack(a._onCellSelected,a)a._panel:addEvent(a:_createEventTab())a._panel:addTouchBeginSoundMap(
a:_createTabSound())a._labelNum:setText(a._num)a:_initData()end function _onCellSelected(a,b)local c=a._listViewAdapter:getShowAllCell()
if a._chosenId then a._listViewAdapter:getCellByIndex(a._chosenId):setChosen(false)end a._listViewAdapter:getCellByIndex(
b.id):setChosen(true)a._chosenId=b.id a._chosenTid=b.tid local d=g.mainData.bagData:getNumByTempId(a._chosenTid)a._num=d
a._labelNum:setText(a._num)end function _createEventTab(a)local b={}b.Button_reduce50=function()if a._num>50 then a._num
=a._num-50 else a._num=0 end a._labelNum:setText(a._num)end b.Button_reduce10=function()if a._num>10 then a._num=a._num-
10 else a._num=0 end a._labelNum:setText(a._num)end b.Button_add10=function()local b=0 if a._chosenTid then b=g.mainData.bagData:getNumByTempId(
a._chosenTid)end a._num=a._num+10 if a._num>b then a._num=b end a._labelNum:setText(a._num)end b.Button_add50=function()
local b=0 if a._chosenTid then b=g.mainData.bagData:getNumByTempId(a._chosenTid)end a._num=a._num+50 if a._num>b then a._num
=b end a._labelNum:setText(a._num)end b.Button_confirm=function()if not g.mainData.activityFireworkData:checkIsOpen()
then g.alertSuspend:showAlert(lang"ui_1718")return end local b=g.timeUtil:getDateByTime(g.timeManager:getServerTime())
local c=b.hour*10000+b.min*100+b.sec local d=a._db:getRowById(1).setOff_time[1]local e=a._db:getRowById(1).setOff_time[2]
if not(d<=c and c<e)then local f=math.floor(d/10000)local h=math.floor(d%10000/100)local i=math.floor(e/10000)local j=
math.floor(e%10000/100)g.alertSuspend:showAlert(string.format(lang"translate_2258",f,h,i,j))return end if a._num==0 then
a:close()else a._proxy:setFirework(a._chosenTid,a._chosenId,a._num,function()if a._cb then a._cb()end a:close()end)end
end return b end function _createTabSound(a)local b={}b.Button_reduce50=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_reduce10
=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_add10=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_add50=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_confirm=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function _cellCreater(a,b,c)local d=a._listViewAdapter:getCellByCellTypeFromPool
"FireworkChooseCell"if d~=nil then return d end d=FireworkChooseCell:new()d:setCellType"FireworkChooseCell"return d end
function _initData(a)tab={}local b for c,d in ipairs(g.mainData.activityFireworkData:getFireworkTidTab())do tab[c]={id=c,
tid=d}if not b and g.mainData.bagData:getNumByTempId(d)>0 then b=tab[c]end end a._listViewAdapter:resetData(tab)if b
then a:_onCellSelected(b)end end _B(_M,"onColorChosen",36,"dispose",224)end)_R(
"game/modules/activityFirework/ActivityFireworkPanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"FireworkMainCell=_RM"activityFirework.ActivityFireworkCell"
FireworkProxy=_RM"activityFirework.ActivityFireworkProxy"LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"function ctor(a,b)super.ctor(a)a._proxy=FireworkProxy:ins()a._activityKey
=g.festivalConst.ACTIVITY_FESTIVAL_FIREWORK a._db=g.festivalManager:getDb(a._activityKey)if not a._db or not a._db:getRowById(1)then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a:initLayout()a:_addNotification()
a:_dataReady()end function initLayout(a)a._panel=g.baseJsonUI:new("UI_activity_festival_fireworks_main")a:addWidget(a._panel)
a._listView=a._panel:getUIByName("ListView_reward")a._labelTime=a._panel:getUIByName("Label_time_ranfang")a._labelTime2=
a._panel:getUIByName("Label_time")a._labelNum=a._panel:getUIByName("Label_num")a._labelNumLeft=a._panel:getUIByName(
"Label_des2")a._labelHint=a._panel:getUIByName("Label_des3")g.util.addLabelStrokeHex(a._labelHint,"3b0b0c",1)g.util.addLabelStrokeHex(
a._labelNumLeft,"3b0b0c",1)g.util.addLabelStrokeHex(a._labelNum,"3b0b0c",1)a._panelLihui=a._panel:getUIByName(
"Panel_lihui")a._buttonRanfang=a._panel:getUIByName("Button_ranfang")a._ImageRanfangRed=a._panel:getUIByName(
"Image_ranfangRed")a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._listView,nil,76,8,1,
358,0)a._listViewAdapter:regCellCreater(a._cellCreater,a)a._panel:addEvent(a:_createEventTab())a._panel:addTouchBeginSoundMap(
a:_createTabSound())local b=0 for c,d in ipairs(g.mainData.activityFireworkData:getFireworkTidTab())do b=b+g.mainData.bagData:getNumByTempId(
d)end a._labelNum:setText(b)a._ImageRanfangRed:setVisible(b>0)local e=a._db:getRowById(1).lihuiPic local f,h,i=e[1],e[2],
e[3]a._heroLihui=g.spineSpriteManager:getLihuiSprite(f)a._panelLihui:addChild(a._heroLihui)a._heroLihui:setPosition(ccp(
h,i))a._buttonRanfang:enableTitleStroke(ccc3(0x3b,0x0b,0x0c),1,true);a._time1=a._db:getRowById(1).setOff_time[1]a._time2
=a._db:getRowById(1).setOff_time[2]a._h1=math.floor(a._time1/10000)a._m1=math.floor(a._time1%10000/100)a._h2=math.floor(
a._time2/10000)a._m2=math.floor(a._time2%10000/100)local j=a._db:getRowById(1).des a._labelHint:setText(string.format(j,
a._h1,a._m1,a._h2,a._m2))a._resourcesUI=ResourcesFreeCombineUI:new()a:addChild(a._resourcesUI)a._resourcesUI:regInfo({{g.priceTypeConst.ITEM,
14188},g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})g.mainData.activityFireworkData:updateRed()end function
onBagDataChange(a)local b=0 for c,d in pairs(g.mainData.activityFireworkData:getFireworkTidTab())do b=b+g.mainData.bagData:getNumByTempId(
d)end a._labelNum:setText(b)a._ImageRanfangRed:setVisible(b>0)a:refreshShowAllCell()end function refreshShowAllCell(a,b,
...)local c=a._listViewAdapter:getShowAllCell()for d,e in ipairs(c)do e:_refreshCount()end end function getName(a)return
g.panelNameConst.activityFireworkPanel end function _createEventTab(a)local b={}b["Button_explain"]=function()g.moduleManager.open(
g.panelNameConst.introductionPanel,58)end b["Button_record"]=function()local b={}for c,d in ipairs(a._db:getAllIds())do
table.insert(b,a._db:getRowById(d))end g.moduleManager.open(g.panelNameConst.activityRewardPreviewPanel,{title=lang(
"ui_9"),data=b,rewardFunc=function(a)return a.review end,desFunc=function(a)local b=g.itemFactory:getRecord(a.fireworks_num[
1][2]).name return string.format(a.reward_preview,b)end})end b["Button_return"]=function()a:close()end b[
"Button_ranfang"]=function()local b=g.timeUtil:getDateByTime(g.timeManager:getServerTime())local c=b.hour*10000+b.min*
100+b.sec if not(a._time1<=c and c<a._time2)then g.alertSuspend:showAlert(string.format(lang("translate_2258"),a._h1,a._m1,
a._h2,a._m2))else local d=0 for e,f in ipairs(g.mainData.activityFireworkData:getFireworkTidTab())do d=d+g.mainData.bagData:getNumByTempId(
f)end if d<=0 then g.alertSuspend:showAlert(lang("translate_2259"))else a:close()g.moduleManager.open(g.panelNameConst.activityFireworkChoosePanel)
end end end return b end function _createTabSound(a)local b={}b["Button_explain"]=g.soundConst.SOUND_UI_NORMAL_CLICK b[
"Button_record"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_ranfang"]=g.soundConst.SOUND_UI_NORMAL_CLICK b[
"Button_return"]=g.soundConst.SOUND_UI_NORMAL_BACK return b end function _cellCreater(a)local b=a._listViewAdapter:getCellByCellTypeFromPool(
"FireworkMainCell")if b~=nil then return b end b=FireworkMainCell:new()b:setCellType("FireworkMainCell")return b end
function _initTimer(a)if not a._sec then a._sec=g.mainData.activityFireworkData:getEndTime()-g.timeManager:getServerTime()
end a._fireTime=g.mainData.activityFireworkData:getFireTime()a._timeLblAdapter=LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(
a._labelTime,a._cdTimeUpdate,a,a._cdTimerClose,a)a._timeLblAdapter:setLessTime(a._sec)end function dispose(a)g.mainData.activityFireworkData:updateRed()
a:_deleteNotification()if a._timeLblAdapter then a._timeLblAdapter:dispose()a._timeLblAdapter=nil end if a._resourcesUI
then a._resourcesUI:dispose()a._resourcesUI=nil end super.dispose(a)end function _cdTimeUpdate(a,b)if b>a._fireTime then
a._labelTime2:setText(g.timeUtil:getDayTimeStringBySecond(b-a._fireTime))elseif b<a._fireTime then a._labelTime2:setText(
g.timeUtil:getDayTimeStringBySecond(0))else a:refreshShowAllCell()a._labelTime2:setText(g.timeUtil:getDayTimeStringBySecond(
0))end return string.format("%s",g.timeUtil:getDayTimeStringBySecond(b))end _B(_M,"_cdTimerClose",143)function
_dataReady(a)if not g.mainData.activityFireworkData:checkIsOpen()then a:close()end a:_initTimer()a._db=g.festivalManager:getDb(
a._activityKey)if a._db then local b={}for c,d in ipairs(a._db:getAllIds())do table.insert(b,a._db:getRowById(d))end a._listViewAdapter:resetData(
b)end end _B(_M,"_addNotification",1431,"_deleteNotification",841)end)_R(
"game/modules/activityFirework/ActivityFireworkProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951)
function ctor(a)super.ctor(a)a:regNote()a._db=g.mainData.activityFireworkData:getDbReader()end function regNote(a)g.network:regPushCallback(
g.netConst.SC_ACTIVITY_FIREWORK_ONLOOK,function(a)if a.uid==g.mainData.userdata.uid then return end g.mainData.activityFireworkData:changeFireworkNumToPlay(
a.setNum)if g.moduleManager.getTopPanelOrSceneName()==g.sceneNameConst.mainScene then sendNotification(g.noteConst.NOTE_FIREWORK_PLAY_FIREWORK,{
num=a.setNum})end end)end function toString()return"ActivityFireworkProxy"end function essentialData(a)return{g.mainData.activityFireworkData}
end function exchangeFireworkById(a,b,c,d)c=c or 1 g.network:sendMsg(g.netConst.CS_ACTIVITY_FIREWORK_EXCHANGE,function(a)
g.mainData.activityFireworkData:modifyExchangeCountById(b,c)if d then d()end end,{b,c},true)end function getGivenRewards(
a)if g.mainData.activityFireworkData:getEndTime()-g.timeManager:getServerTime()<=0 then g.alertSuspend:showAlert(lang
"finished")return end g.network:sendMsg(g.netConst.CS_ACTIVITY_FIREWORK_RECEIVE,function(b)local c=g.mainData.activityFireworkData:getRecvTab()
local d={}local e=a._db:getRowById(1).drop_reward[1]for f,h in pairs(c)do table.insert(d,e)end g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,
d)g.mainData.activityFireworkData:clearRecvTab()sendNotification(g.noteConst.NOTE_FIREWORK_DISPLAY_CHICK)end,nil,true)
end function setFirework(a,b,c,d,e)g.network:sendMsg(g.netConst.CS_ACTIVITY_FIREWORK_SET,function(a)sendNotification(g.noteConst.NOTE_FIREWORK_PLAY_FIREWORK,{
id=c,target="self",reward=a.reward,num=d})if e then e()end end,{b,d},true)end function getExchangeCountById(a,b)return g.mainData.activityFireworkData:getExchangeCountById(
b)end end)_R("game/modules/activityFirework/ActivityFireworkRewardItemCell",function(...)module(...,_SU
"BaseListViewCell",_PS)function ctor(a)super.ctor(a)a:setSize(CCSize(90,90))end _B(_M,"setData",2792)function createIcon(
a,b)if a._icon then a._icon:removeFromParentAndCleanup(true)a._icon=nil end a._icon=g.priceIconFactory:createIconByTable(
b,g.priceTypeConst.TYPE_3,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true)a._icon:setPosition(ccp(a._icon:getPositionX()
+5,a._icon:getPositionY()+2))a:addChild(a._icon)end end)_R("game/modules/activityFirework/ActivityFireworkRewardPanel",
function(...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
FireworkRewardItemCell=_RM"activityFirework.ActivityFireworkRewardItemCell"FireworkProxy=_RM
"activityFirework.ActivityFireworkProxy"function ctor(a,b,c)super.ctor(a,b)a._proxy=FireworkProxy:ins()a._data=c a:initLayout()
a:setOutSideClose(true)end function getName(a)return g.panelNameConst.activityFireworkRewardPanel end function
initLayout(a)a._panel=g.baseJsonUI:new("UI_activity_festival_fireworks_reward")a:addWidget(a._panel)a._buttonConfirm=a._panel:getUIByName(
"Button_confirm")a._listViewReward=a._panel:getUIByName("ListView_rewards")a._listViewAdapter=
ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._listViewReward,nil,90,0,1,560,0)a._listViewAdapter:regCellCreater(
a._cellCreater,a)a._panel:addEvent(a:_createEventTab())a._panel:addTouchBeginSoundMap(a:_createTabSound())a:_initData()
end _B(_M,"_createEventTab",2613,"_createTabSound",1933)function _cellCreater(a,b,c)local d=a._listViewAdapter:getCellByCellTypeFromPool(
"FireworkRewardItemCell")if d~=nil then return d end d=FireworkRewardItemCell:new()d:setCellType(
"FireworkRewardItemCell")return d end _B(_M,"_initData",781)function reOpen(a,b)a._data=b a._listViewAdapter:resetData(a._data)
end _B(_M,"dispose",224)end)_R("game/modules/activityFirework/buttons/FireworkButton",function(...)module(...,_SU
"BaseUI",_PS)FireworkProxy=_RM"activityFirework.ActivityFireworkProxy"EffectSpineSprite=require
"game.sprite.spineSprite.EffectSpineSprite"UIEffectUtil=require"ui.UIEffectUtil"COLOR_NAME_LIST={
"zhounianqing_yanhuaTX_hong","zhounianqing_yanhuaTX_huang","zhounianqing_yanhuaTX_lan","zhounianqing_yanhuaTX_zi"}
POS_LIST={}function ctor(a,b)super.ctor(a)a.bgLayer=b a._proxy=FireworkProxy:ins()a._db=g.mainData.activityFireworkData:getDbReader()
a:_initPoints()g.assetManager:loadRes"common/zhounianqing_yanhuaTX_cuanhua"g.assetManager:loadRes
"common/zhounianqing_yanhuaTX_cuanhua_huang"g.assetManager:loadRes"common/zhounianqing_yanhuaTX_cuanhua_zi"g.assetManager:loadRes
"common/zhounianqing_yanhuaTX_cuanhua_lan"g.assetManager:loadRes"common/zhounianqing_yanhuaTX_hong"g.assetManager:loadRes
"common/zhounianqing_yanhuaTX_huang"g.assetManager:loadRes"common/zhounianqing_yanhuaTX_lan"g.assetManager:loadRes
"common/zhounianqing_yanhuaTX_zi"g.assetManager:loadRes"common/zhounianqingTX_yanhuatong"a:initLayout()a:regNoter()end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_main_fireworks"a._screenMidPoint,a._scale=a:_getScale()a._btn=a._panel:getUIByName
"Panel_fireworks"a._subPanel=a._panel:getUIByName"Panel_position"a._chick=EffectSpineSprite:new("haiwai_xiaoji",
"haiwai_xiaoji")a._chick:setScale(a._db:getRowById(1).zoom)a._subPanel:addChild(a._chick)a._subPanel:setSize(a._chick:getSize())
a._chick:setAnchorPoint(ccp(0,0))a._chick:playAnimation("STAND",true)local b=a._btn:getSize()a.bucket=UIEffectUtil:playArmature(
"zhounianqingTX_yanhuatong",nil,ccp(b.width/2,b.height/2),0,a._btn)a:_initButton()a:updateChick()a:addChild(a._panel)end
function _initButton(a)local b=function()if not g.mainData.activityFireworkData:checkIsOpen()then g.alertSuspend:showAlert(
lang"ui_1718")return end local b=g.timeUtil:getDateByTime(g.timeManager:getServerTime())local c=b.hour*10000+b.min*100+b.sec
local d=a._db:getRowById(1).setOff_time[1]local e=a._db:getRowById(1).setOff_time[2]if not(d<=c and c<e)then local f=
math.floor(d/10000)local h=math.floor(d%10000/100)local i=math.floor(e/10000)local j=math.floor(e%10000/100)g.alertSuspend:showAlert(
string.format(lang"translate_2258",f,h,i,j))else local k=0 for l,m in ipairs(g.mainData.activityFireworkData:getFireworkTidTab())
do k=k+g.mainData.bagData:getNumByTempId(m)end if k<=0 then g.alertSuspend:showAlert(lang"translate_2259")else g.moduleManager.open(
g.panelNameConst.activityFireworkChoosePanel)end end end a._btn:addTouchEventListener(function(c,d)if d==
TOUCH_EVENT_BEGAN then a.bucket:setScale(1.1)AudioEngine.playEffectByID(2)elseif d==TOUCH_EVENT_ENDED then a.bucket:setScale(
1.0)b()elseif d==TOUCH_EVENT_CANCELED then a.bucket:setScale(1.0)elseif d==TOUCH_EVENT_MOVED then local e=tolua.cast(c:getTouchMovePos(),
"CCPoint")if c:hitTest(e)then a.bucket:setScale(1.1)else a.bucket:setScale(1.0)end end end)end _B(_M,"createInstance",
239)function updateChick(a)if#g.mainData.activityFireworkData:getRecvTab()>0 then a._subPanel:setVisible(true)else a._subPanel:setVisible(
false)end end function regNoter(a)regNotification(g.noteConst.NOTE_FIREWORK_DISPLAY_CHICK,function()a:updateChick()end,a)
regNotification(g.noteConst.NOTE_FIREWORK_PLAY_FIREWORK,a.playFirework,a)end function unregNoter(a)removeNotification(g.noteConst.NOTE_FIREWORK_DISPLAY_CHICK,
a)removeNotification(g.noteConst.NOTE_FIREWORK_PLAY_FIREWORK,a)end function playFirework(a,b)if b.data.target=="self"
then local c=g.util:parseDropsToTable(b.data.reward)g.rewardManager:addRewardsByFixTb(c,false)g.moduleManager.open(g.panelNameConst.activityFireworkRewardPanel,
c)AudioEngine.playEffectByID(200)if true then return end else if g.moduleManager.getTopPanelOrSceneName()~=g.sceneNameConst.mainScene
and g.moduleManager.getTopPanelOrSceneName()~=g.panelNameConst.advConsolePanel then if a.audioid then AudioEngine.stopEffectByID(
546)a.audioid=nil end return end if a._pointAvailable<=0 or g.mainData.activityFireworkData:getFireworkNumToPlay()<=0
then if a.audioid and g.mainData.activityFireworkData:getFireworkNumToPlay()<=0 and a._pointAvailable==20 then
AudioEngine.stopEffectByID(546)a.audioid=nil end return end if not a.audioid and not a.isHide then a.audioid=AudioEngine.playEffectByID(
546)end local d=function()g.mainData.activityFireworkData:changeFireworkNumToPlay(-1)a:_watchFirework()a:playFirework{
data={}}end d()end end function backScene(a)a.isHide=false end function hideScene(a)a.isHide=true AudioEngine.stopEffectByID(
546)a.audioid=nil AudioEngine.stopEffectByID(545)a.foreAudioid=nil end function _initPoints(a)for b,c in ipairs(a._db:getRowById(
1).point)do POS_LIST[b]=ccp(c[1]-568,c[2]-320)end a._pointStatusTab={}for d=1,#POS_LIST do a._pointStatusTab[d]=true end
a._pointAvailable=#POS_LIST end function _watchFirework(a)local b local c=math.random(a._pointAvailable)for d=1,#
POS_LIST do if a._pointStatusTab[d]then c=c-1 if c==0 then b=d break end end end if not b then return end a._pointAvailable
=a._pointAvailable-1 a._pointStatusTab[b]=false a:_watchFireworkAtPos(POS_LIST[b],function()a._pointStatusTab[b]=true a._pointAvailable
=a._pointAvailable+1 if g.mainData.activityFireworkData:getFireworkNumToPlay()>0 then a:playFirework{data={}}else if a.audioid
and a._pointAvailable==20 then AudioEngine.stopEffectByID(546)a.audioid=nil end end end)end function setbgLayer(a,b)a.bgLayer
=b end function _watchFireworkAtPos(a,b,c)local d=math.random(4)local e=COLOR_NAME_LIST[d]local f=math.random(120)local
g=math.random(2)*.5 UIEffectUtil:playArmatureOnce(e,nil,b,f,a.bgLayer,nil,c,nil,g)end function _getScale(a,b)local c=(a._panel
and not tolua.isnull(a._panel)and a._panel:getContentSize())or CCSize(1136,640)local d,e=1136,640 pcall(function()local
a=CCArmature:create"zhounianqing_yanhuaTX_cuanhua"if a and not tolua.isnull(a)then local b=a:getContentSize()if b and b.width
>0 and b.height>0 then d,e=b.width,b.height end end end)return ccp(c.width/2,c.height/2),ccp(c.width/d,c.height/e)end
function dispose(a)if a._disposedFireworkV12 then return end a._disposedFireworkV12=true AudioEngine.stopEffectByID(546)
a.audioid=nil AudioEngine.stopEffectByID(545)a.foreAudioid=nil a:unregNoter()if a._chick and a._chick.dispose then pcall(
a._chick.dispose,a._chick)a._chick=nil end if a.bucket and not tolua.isnull(a.bucket)and a.bucket.getParent and a.bucket:getParent()
then a.bucket:removeFromParentAndCleanup(true)end a.bucket=nil if a._panel and not tolua.isnull(a._panel)and a._panel.getParent
and a._panel:getParent()then a._panel:removeFromParentAndCleanup(true)end a._panel=nil local b={
"common/zhounianqing_yanhuaTX_cuanhua","common/zhounianqing_yanhuaTX_cuanhua_huang",
"common/zhounianqing_yanhuaTX_cuanhua_lan","common/zhounianqing_yanhuaTX_cuanhua_zi","common/zhounianqing_yanhuaTX_hong",
"common/zhounianqing_yanhuaTX_huang","common/zhounianqing_yanhuaTX_lan","common/zhounianqing_yanhuaTX_zi",
"common/zhounianqingTX_yanhuatong"}for c=1,#b do pcall(g.assetManager.removeRes,g.assetManager,b[c])end if not tolua.isnull(
a)and super and super.dispose then super.dispose(a)end end end)_R(
"game/modules/activityFirework/ActivityFireworkPreviewPanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"FireworkPreviewCell=_RM
"activityFirework.ActivityFireworkPreviewCell"FireworkProxy=_RM"activityFirework.ActivityFireworkProxy"function ctor(a)
super.ctor(a)local db=g.mainData.activityFireworkData:getDbReader()if not db then if a.abortCtor then a:abortCtor()else
a._closedDuringCtor=true end return end a._proxy=FireworkProxy:ins()a:initLayout()a:_initData()a:setOutSideClose(true)
end function getName(a)return g.panelNameConst.activityFireworkPreviewPanel end function initLayout(a)a._panel=g.baseJsonUI:new(
"UI_activity_festival_fireworks_record")a:addWidget(a._panel)a._title=a._panel:getUIByName("Label_title")a._title:setText(
lang("ui_9"))a._listView=a._panel:getUIByName("ListView_rewards")a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(
a._listView,nil,120,5,1,570,0)a._listViewAdapter:regCellCreater(a._cellCreater,a)end function _cellCreater(a)local b=a._listViewAdapter:getCellByCellTypeFromPool(
"FireworkPreviewCell")if b~=nil then return b end b=FireworkPreviewCell:new()b:setCellType("FireworkPreviewCell")return
b end function _initData(a)local b=g.mainData.activityFireworkData:getDbReader()if not b then return end local c={}for _,
d in ipairs(b:getAllIds())do table.insert(c,b:getRowById(d))end a._listViewAdapter:resetData(c)end end)_R(
"game/modules/activityFirework/ActivityFireworkRewardGivenPanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"FireworkRewardCell=_RM
"activityFirework.ActivityFireworkRecordReceivedCell"FireworkProxy=_RM"activityFirework.ActivityFireworkProxy"function
ctor(a)super.ctor(a)local db=g.mainData.activityFireworkData:getDbReader()if not db then if a.abortCtor then a:abortCtor()
else a._closedDuringCtor=true end return end a._proxy=FireworkProxy:ins()a:initLayout()a:setOutSideClose(true)end
function getName(a)return g.panelNameConst.activityFireworkRewardGivenPanel end function initLayout(a)a._panel=g.baseJsonUI:new(
"UI_activity_festival_fireworks_rewardGiven")a:addWidget(a._panel)a._buttonConfirm=a._panel:getUIByName("Button_confirm")
a._listViewReward=a._panel:getUIByName("ListView_show")a._labelNum=a._panel:getUIByName("Label_num")a._listViewAdapterReceived
=ListViewWithBaseCellAdapter:new()a._listViewAdapterReceived:regUI(a._listViewReward,nil,200,0,1,580,0)a._listViewAdapterReceived:regCellCreater(
a._cellCreaterReceived,a)a._panel:addEvent({Button_confirm=function()a:close()a._proxy:getGivenRewards()end})a._panel:addTouchBeginSoundMap({
Button_confirm=g.soundConst.SOUND_UI_NORMAL_CLICK})a:_initData()end function _cellCreaterReceived(a)local b=a._listViewAdapterReceived:getCellByCellTypeFromPool(
"FireworkRewardCell")if b~=nil then return b end b=FireworkRewardCell:new()b:setCellType("FireworkRewardCell")return b
end function _initData(a)a._listViewAdapterReceived:resetData(g.mainData.activityFireworkData:getRecvTab())local b=g.mainData.activityFireworkData:getDbReader()
local c=(b and b:getRowById(1).giveReward_num)or 0 a._labelNum:setText(g.mainData.activityFireworkData:getRecvTimes()..
"/"..c)end end)
