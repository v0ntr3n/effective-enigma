local _P=require("packs.init")local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SU=_P.su local _SC=
_P.sc local _RT=_P.rt _R("game/game_TM/modules_TM/treasureBox/TreasureBoxPanel",function(...)module(...,_SU"BasePanel",_PS)
TreasureBoxProxy=_RT"treasureBox.TreasureBoxProxy"treasureBoxData=g.mainData_TM.treasureBoxData function dispose(a)super.
dispose(a)removeNotification(g.noteConst_TM.BAG_DATA_CHANGE,a)end function ctor(a,b)super.ctor(a,b)a.proxy=TreasureBoxProxy:
ins()a:initLayout()regNotification(g.noteConst_TM.BAG_DATA_CHANGE,a.resetTboxByIndex,a)end function initLayout(a)a.panel=g.
baseJsonUI:new"UI_treasure_main"a:addWidget(a.panel)a:initWidgetVariables(a.panel)a.panel:addEvent(a:createHeadEvent())a.
panel:addTouchBeginSoundMap(a:createTabSound())a.Image_red:setVisible(false)a:initTBox()g.util.addLabelStroke(a.Label_box1,
ccc3(0x3b,0x18,0x18))g.util.addLabelStroke(a.Label_box2,ccc3(0x3b,0x18,0x18))g.util.addLabelStroke(a.Label_box3,ccc3(0x3b,
0x18,0x18))g.util.addLabelStroke(a.Label_box4,ccc3(0x3b,0x18,0x18))g.util.addLabelStroke(a.Label_boxNum,ccc3(0x3b,0x18,0x18))
g.util.addLabelStroke(a.Label_tips,ccc3(0x9e,0x29,0x1b))g.util.addLabelStroke(a.Label_tips_level,ccc3(0x9e,0x29,0x1b))g.util.
addLabelStroke(a.Label_tips_2,ccc3(0x9e,0x29,0x1b))g.util.addLabelStroke(a.Label_des,ccc3(0x9e,0x29,0x1b))g.util.
addLabelStroke(a.Label_level,ccc3(0x9e,0x29,0x1b))g.util.addLabelStroke(a.Label_exp,ccc3(0x9e,0x29,0x1b))g.util.
addLabelStroke(a.Label_boxLv,ccc3(0x9e,0x29,0x1b))g.util.addLabelStroke(a.Label_boxLvDes,ccc3(0x9e,0x29,0x1b))g.util.
addLabelStroke(a.Label_lvMax,ccc3(0x9e,0x29,0x1b))a.Button_lv:enableTitleStroke(ccc3(0x9e,0x29,0x1b),1,true)end function
setNextLevelExpShow(a)a.nextLevel=treasureBoxData.data[a.boxIndex].level+1 if a.nextLevel>a.maxLevel then a.nextLevel=a.
maxLevel end if treasureBoxData.data[a.boxIndex].level>=a.maxLevel then a.Label_lvMax:setVisible(true)a.Label_tips:
setVisible(false)a.Label_tips_level:setVisible(false)a.Label_tips_2:setVisible(false)a.Label_exp:setText(string.format(
"%s/%s","MAX","MAX"))a.ProgressBar_exp:setPercent(100)a.Button_lv:setTouchEnabled(false)g.util:shader(a.Button_lv,1,true)a.
nextLvExp=nil else a.Label_lvMax:setVisible(false)a.Label_tips:setVisible(true)a.Label_tips_level:setVisible(true)a.
Label_tips_2:setVisible(true)a.curExp=treasureBoxData.data[a.boxIndex].exp a.nextLvExp=a.dbLevelData[a.nextLevel][
"BoxLevelExp"..a.boxIndex]local b=a.nextLvExp-a.curExp local c=b if b<0 then c=0 end a.Label_tips_level:setText(c)a.Label_exp
:setText(string.format("%s/%s",a.curExp,a.nextLvExp))a:setProgressbar()if a.curExp>=a.nextLvExp then a.Button_lv:
setTouchEnabled(true)g.util:shader(a.Button_lv,0,true)else a.Button_lv:setTouchEnabled(false)g.util:shader(a.Button_lv,1,true
)end end a.Label_level:setText(treasureBoxData.data[a.boxIndex].level)end function setProgressbar(a)a.curLvExp=a.dbLevelData[
treasureBoxData.data[a.boxIndex].level]["BoxLevelExp"..a.boxIndex]a.ProgressBar_exp:setPercent((a.curExp-a.curLvExp)/(a.
nextLvExp-a.curLvExp)*100)end function initTBox(a)a.dbLevelData=a.proxy:getTBoxDBLevelData()a.dbBoxtab=a.proxy:getTBoxDBData(
)a.maxLevel=#a.dbLevelData a.boxIndex=1 a.boxNums={}for b,c in ipairs(a.dbBoxtab)do local d=g.mainData_TM.bagData:
getNumByTempId(c.itemCost[1][2])a["Label_box"..b]:setText("x"..d)a.boxNums[b]=d a["Image_red"..b]:setVisible(d>0)end a:
setBoxByIndex(a.boxIndex)end function resetTboxByIndex(a)a.isResetTbox=false if not a.dbBoxtab then return end for b,c in
ipairs(a.dbBoxtab)do local d=g.mainData_TM.bagData:getNumByTempId(c.itemCost[1][2])a["Label_box"..b]:setText("x"..d)a.boxNums
[b]=d a["Image_red"..b]:setVisible(d>0)end a:setBoxByIndex(a.boxIndex)end function createHeadEvent(a)local b={}b.Button_back=
function()a:close()end b.Button_left=function()a:leftBtnHandler()end b.Button_right=function()a:rightBtnHandler()end b.
Button_lv=function()a:boxLevelUp()end b.Button_box1=function()a:setBoxByIndex(1)end b.Button_box2=function()a:setBoxByIndex(2
)end b.Button_box3=function()a:setBoxByIndex(3)end b.Button_box4=function()a:setBoxByIndex(4)end b.Button_shuoming=function()
g.moduleManager.open(g.panelNameConst.introductionPanel,140)end b.Button_open=function()a:clickOpenBtn()end return b end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_left=g.soundConst.
SOUND_UI_NORMAL_CLICK b.Button_right=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_lv=g.soundConst.SOUND_UI_NORMAL_CLICK b.
Button_box1=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_box2=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_box3=g.soundConst.
SOUND_UI_NORMAL_CLICK b.Button_box4=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_shuoming=g.soundConst.SOUND_UI_NORMAL_CLICK b
.Button_open=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function clickOpenBtn(a)if a.nextLvExp and a.curExp>=a.nextLvExp
then a:boxLevelUp()else a:openBox()end end function openBox(a)if not g.festivalManager:isOpen(g.festivalConst.
ACTIVITY_TIME_MACHINE)then g.alertSuspend:showAlert(lang"newYear_5")return end a.isResetTbox=true local b=function()a.
isResetTbox=true a:resetTboxByIndex()end a.proxy:openBox(a.boxIndex,a.openBoxNum,b)end function boxLevelUp(a)if not g.
festivalManager:isOpen(g.festivalConst.ACTIVITY_TIME_MACHINE)then g.alertSuspend:showAlert(lang"newYear_5")return end local b
=function()a:setNextLevelExpShow()a:setBoxByIndex(a.boxIndex)g.alertSuspend:showAlert(string.format(lang"translate_4294",
treasureBoxData.data[a.boxIndex].level))end a.proxy:boxLevelUp(a.boxIndex,b)end function leftBtnHandler(a)a.boxIndex=a.
boxIndex-1 if a.boxIndex<=0 then a.boxIndex=1 end a:setBoxByIndex(a.boxIndex)end function rightBtnHandler(a)a.boxIndex=a.
boxIndex+1 if a.boxIndex>=#a.dbBoxtab then a.boxIndex=#a.dbBoxtab end a:setBoxByIndex(a.boxIndex)end function setBoxByIndex(a
,b)a.boxIndex=b a:setNextLevelExpShow()for c=1,4 do a["Image_choose"..c]:setVisible(false)end a["Image_choose"..b]:
setVisible(true)local d=a.dbBoxtab[b].name a.Label_boxName:setText(d)a.Label_boxNum:setText("x"..a.boxNums[b])a.openBoxNum=a.
boxNums[b]local e=a.dbLevelData[treasureBoxData.data[a.boxIndex].level].openNum[b]if a.openBoxNum>e then a.openBoxNum=e end a
.openBoxNum=a:getOpenBoxNum(a.openBoxNum)if a.openBoxNum==0 then a.Label_openNum:setText(lang"translate_4295")a.Button_open:
setTouchEnabled(false)g.util:shader(a.Button_open,1,true)else a.Label_openNum:setText(string.format(lang"translate_4296",a.
openBoxNum))a.Button_open:setTouchEnabled(true)g.util:shader(a.Button_open,0,true)end a.Label_des:setText(string.format(
"%s LV:",d))a.Label_boxLv:setText(a.dbBoxtab[b].boxExp)a.Label_boxLvDes:setText(string.format(lang"translate_4297",d))a.
Image_box:loadTexture(string.format("jsonUI/%s.png",a.dbBoxtab[b].title_icon))end function getOpenBoxNum(a,b)local c=b if not
a.nextLvExp then return b end local d=a.nextLvExp-a.curExp local e=b*a.dbBoxtab[a.boxIndex].boxExp if d>0 and a.curExp+e>a.
nextLvExp then c=math.ceil(d/a.dbBoxtab[a.boxIndex].boxExp)end return c end function getName(a)return g.panelNameConst_TM.
treasureBoxPanel end end)_R("game/game_TM/modules_TM/treasureBox/TreasureBoxProxy",function(...)module(...,_SC"BaseProxy",_PS
)treasureBoxData=g.mainData_TM.treasureBoxData _B(_M,"ins",951,"ctor",223)_BT(_M,"getTBoxDBLevelData",5637,"getTBoxDBData",
5636)function boxLevelUp(a,b,c)local d=function(d,e)a:onBoxLevelUp(d,e,b,c)end g.network:sendMsg(g.netConst_TM.
CS_TIME_MACHINE_TREASUREBOX_BOXLEVELUP,d,{b})end function onBoxLevelUp(a,b,c,d,e)if b=="ok"then local f=a:getTBoxDBLevelData(
)local g=0 for h,i in ipairs(f)do if i["BoxLevelExp"..d]<=treasureBoxData.data[d].exp then g=i.id end end treasureBoxData.
data[d].level=g if e then e()end end end function openBox(a,b,c,d)local e=function(e,f)a:onOpenBox(e,f,b,c,d)end g.network:
sendMsg(g.netConst_TM.CS_TIME_MACHINE_TREASUREBOX_OPENBOX,e,{b})end function onOpenBox(a,b,c,d,e,f)local h=a:getTBoxDBData()
treasureBoxData.data[d].exp=treasureBoxData.data[d].exp+h[d].boxExp*e local i=g.util:parseDropsToTable(b)g.rewardManager_TM:
addRewardsByFixTb(i,false)if g.rewardListInfoManager_TM then pcall(function()g.rewardListInfoManager_TM:showInfo(i)end)else g
.moduleManager.open(g.panelNameConst_TM.gainItemListInfoPanel,i)end if f then f()end end end)
