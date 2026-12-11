local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=
_P.rm local _RU=_P.ru _R("game/modules/actNewYear/ActCheckNewYearCell",function(...)module(...,_SU"BaseListViewCell",_PS)
ActNewYearProxy=_RM"actNewYear.ActNewYearProxy"function ctor(a)super.ctor(a)a.proxy=ActNewYearProxy:ins()a:initlayout()end
function initlayout(a)a.panel=g.baseJsonUI:new("UI_activity_newYear_check_cell")a:addChild(a.panel)a.Label_des_bless=a.panel:
getUIByName("Label_des_bless")end function setData(a,b,c)local d=string.format("%s.%s",c,b["des"])local e=a.panel:
getUIByName("Label_ques")e:setVisible(false)if not a.proxy:checkReciveRewardById(c)then d=string.format("%s.",c)e:setVisible(
true)end a.Label_des_bless:setText(d)end _B(_M,"dispose",965)end)_R("game/modules/actNewYear/ActCheckNewYearItemCell",
function(...)module(...,_SU"BaseListViewCell",_PS)function setData(a,b,c)a:initLayout()local d=g.priceIconFactory:
createIconByTable(b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true,nil,g.soundConst.
SOUND_CHAT_SEND_BTN)a:addChild(d)d:setPosition(ccp(0,10))super.setData(a,b,c)end _B(_M,"initLayout",212)end)_R(
"game/modules/actNewYear/ActCheckNewYearPanel",function(...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"ActCheckNewYearCell=_RM"actNewYear.ActCheckNewYearCell"function ctor(a)super.ctor(a)a.db=g.
festivalManager:getDb(g.festivalConst.ACTIVITY_NEWYEAR)if not a.db then a:abortCtor()return end a:initlayout()a:initList()a:setOutSideClose(true)end _B(_M,"dispose",
224)function getName(a)return g.panelNameConst.actCheckNewYearPanel end function initlayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_newYear_check")a:addWidget(a.panel)a.ListView_list=a.panel:getUIByName("ListView_word")end function initList(a)a
._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.ListView_list,ActCheckNewYearCell,50,5,1,440,0)
local b=a:getListData()a._listViewAdapter:resetData(b)end function getListData(a)local b={}local c=a.db:getAllIds()a.len=#c
for d,e in ipairs(c)do local f=a.db:getRowById(e)table.insert(b,{des=f["des"],isGet=false})end return b end end)_R(
"game/modules/actNewYear/ActNewYearPanel",function(...)module(...,_SU"BasePanel",_PS)ResourcesFreeCombineUI=_RM
"uiModule.ResourcesFreeCombineUI"ActNewYearProxy=_RM"actNewYear.ActNewYearProxy"baoxiangTX="common/baoxiangTX_jierizhufu"
UIEffectUtil=_RU"UIEffectUtil"MainTownBarrageProxy=_RM("barrage.MainTownBarrageProxy"):ins()EffectSpineSprite=require(
"game.sprite.spineSprite.EffectSpineSprite")function ctor(a)super.ctor(a)a.len=0 a.proxy=ActNewYearProxy:ins()a:loadRes()g.
assetManager:loadRes(baoxiangTX)g.mainData.activityData:checkDataAvialableByFid(g.festivalConst.ACTIVITY_NEWYEAR,function()a:
dataReady()end)end function dataReady(a)a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_NEWYEAR)a.proxy:initCurNum()a:
initDes()a:initlayout()a:initResources()a:panelReady()end function initDes(a)if not a.db then return end a.bless={}local b=a.
db:getAllIds()a.len=#b for c,d in ipairs(b)do local e=a.db:getRowById(d)local f,g,h=string.gsub(e["des"]," ","")a.bless[f]=d
end end _B(_M,"initResources",2898)function getJsonFile(a)local b=#a.db:getRowById(1)["number"]if b==5 then return
"UI_activity_newYear"elseif b==3 then return"UI_activity_newYear1"else Logger.showFatal(string.format(
"没有匹配的json 宝箱数量个数为: %s",b))end end function initlayout(a)a.panel=g.baseJsonUI:new(a:getJsonFile())a:
addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a.Image_bg=a.panel:
getUIByName("Image_bg")a.Panel_location=a.panel:getUIByName("Panel_lihui")a.Label_des_1=a.panel:getUIByName("Label_des_1")a.
Label_des_3=a.panel:getUIByName("Label_des_3")a.Label_des_2=a.panel:getUIByName("Label_des_2")a.Label_des_4=a.panel:
getUIByName("Label_des_4")a.Image_word=a.panel:getUIByName("Image_word_1")a.Image_word_2=a.panel:getUIByName("Image_word_2")a
.Button_press=a.panel:getUIByName("Button_press")a.checkBox_choose=a.panel:getUIByName("CheckBox_open")a.Label_open=a.panel:
getUIByName("Label_open")a.lb_intro=a.panel:getUIByName("Label_intro")a.inputImg=a.panel:getUIByName("Image_input")local
function b(a,b)if b==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)end if b==
CHECKBOX_STATE_EVENT_SELECTED then MainTownBarrageProxy:setStateOffTime(false)elseif b==CHECKBOX_STATE_EVENT_UNSELECTED then
MainTownBarrageProxy:setStateOffTime(true)end end a.checkBox_choose:setSelectedState(not MainTownBarrageProxy.state)a.
checkBox_choose:addEventListenerCheckBox(b)local function c(b,c,d)if c==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.
soundConst.SOUND_UI_DIANJIBAOXIANG)a["armature"..d]:setScale(1.1)end if c==TOUCH_EVENT_CANCELED then a["armature"..d]:
setScale(1)end if c~=TOUCH_EVENT_ENDED then return end a:getRewardById(d)g.guideManager:nextStep(a._guideDto)end for d=1,#a.
db:getRowById(1)["number"]do a["Button_box"..d]=a.panel:getUIByName("Button_box"..d)a["Label_box"..d]=a.panel:getUIByName(
"Label_box"..d)g.util.addLabelStroke(a["Label_box"..d],ccc3(0,0,0))a["armature"..d]=UIEffectUtil:playArmature(
"baoxiangTX_jierizhufu",nil,ccp(0,0),0,a["Button_box"..d])a["Button_box"..d]:addTouchEventListener(function(a,b)c(a,b,d)end)
end a.progressBar_progress=a.panel:getUIByName("ProgressBar_1")a.Button_10=a.panel:getUIByName("Button_10")a.Label_wish=a.
panel:getUIByName("Label_wish")g.util.addLabelStroke(a.Label_open,ccc3(0,0,0))g.util.addLabelStroke(a.lb_intro,ccc3(0,0,0))g.
util.addLabelStroke(a.Label_des_1,ccc3(0xb0,0x36,0))g.util.addLabelStroke(a.Label_des_2,ccc3(0xb0,0x36,0))g.util.
addLabelStroke(a.Label_des_3,ccc3(0xb0,0x36,0))a.Button_press:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)local e=a.db:
getRowById(1).profile_config a.armature=g.spineSpriteManager:getLihuiSprite(e[1])a.Panel_location:addChild(a.armature)a.
armature:setPosition(ccp(e[2],e[3]))if e[4]==1 then a.armature:setFlipX(true)else a.armature:setFlipX(false)end a:initInput()
a:updateUI()end _B(_M,"setTouchPriorityForSelf",3734)function _updateBoxPos(a,b)local c=#b local d=a.panel:getUIByName(
"Image_progress")local e=d:getSize().width local f=e/2 for g,h in ipairs(b)do local i=a["Button_box"..g]local j=e*g/c-f i:
setPositionX(j)end end function updateUI(a)local b=a.db:getRowById(1)local c=b.wordicon local d=b.word local e=b.bigBg local
f=b.des_word if c then local h=string.format("%sword/%s.png",g.resPathConst.PublicSource,c)a.Image_word:loadTexture(h)end if
d then a.Label_des_4:setText(d)end if e then local i=string.format("%sbig/%s.jpg",g.resPathConst.PublicSource,e)a.Image_bg:
loadTexture(i)end if f then local j=string.format("%sword/%s.png",g.resPathConst.PublicSource,f)a.Image_word_2:loadTexture(j)
end a.Label_wish:setText(string.format(lang("newYear_1"),a.proxy.curNum,a.len))a:resetProgressUI(b)end function
resetProgressUI(a,b)for c,d in ipairs(b["number"])do a["Label_box"..c]:setText(string.format(lang("newYear_2"),d))if d<=a.
proxy.curNum then if a.proxy:getBoxInfo()[tostring(c)]then a["Button_box"..c]:setBright(false)a["armature"..c]:setVisible(
false)else a["Button_box"..c]:loadTextureNormal(string.format("%sicon/%s.png",g.resPathConst.PublicSource,
"public_icon_box_empty"))a["armature"..c]:setVisible(true)end else a["Button_box"..c]:setBright(true)a["armature"..c]:
setVisible(false)a["Button_box"..c]:loadTextureNormal(string.format("%sicon/%s.png",g.resPathConst.PublicSource,
"public_icon_box_close"))end end a:_updateBoxPos(b["number"])local e=#b["number"]local f=nil local h=0 for i,j in ipairs(b[
"number"])do if a.proxy.curNum>=j then h=i end end if(h==0)then f=a.proxy.curNum/b["number"][1]/e elseif(h==e)then f=1 else f
=h/e+((a.proxy.curNum-b["number"][h])/(b["number"][h+1]-b["number"][h]))/e end a.progressBar_progress:setPercent(f*100)end
function initInput(a)local b=CCSizeMake(380,40)local c=CCSizeMake(b.width,b.height)local d=g.resPathConst.PublicSource..
"bg/public_bg_inputBg.png"a.inputBox=CCEditBox:create(c,CCScale9Sprite:create(d))a.inputBox:setAnchorPoint(CCPoint(0.5,0.5));
a.inputBox:setPlaceHolder(lang("newYear_3"))a.inputBox:setPlaceholderFontColor(ccc3(0xce,0xba,0xad))a.inputBox:setFontColor(
ccc3(0xff,0xff,0xff))a.inputBox:setMaxLength(80)a.inputBox:setFontSize(26)a.inputBox:setInputFlag(
kEditBoxInputFlagInitialCapsWord)a.inputBox:setReturnType(kKeyboardReturnTypeSend)a.inputBox:setTouchPriority(a:
getTouchPriority()-1)a.inputImg:addNode(a.inputBox)end function createTabEvent(a)local b={}b["Button_exit"]=function(...)a:
close()end b["Button_press"]=function(...)a:send()end b["Button_10"]=function(...)a:checkNewYear()end return b end function
createTabSound(a)local b={}b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_press"]=g.soundConst.
SOUND_UI_NORMAL_CLICK b["Button_10"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function checkNewYear(a)g.moduleManager.
open(g.panelNameConst.actCheckNewYearPanel)end function getRewardById(a,b)a["armature"..b]:setScale(1)local c=a.db:
getRowById(1)local d=c["box_reward"..b]local e=function()a:resetProgressUI(c)end local f={type=b,info={id=b,score=c["number"]
[b],reward=d},cb=e}g.moduleManager.open(g.panelNameConst.actNewYearRewardPanel,f)end function send(a)if a.proxy.curNum>=a.len
then g.alertSuspend:showAlert(lang("newYear_4"))return end if not g.festivalManager:isOpen(g.festivalConst.ACTIVITY_NEWYEAR)
then g.alertSuspend:showAlert(lang("newYear_5"))return end local b=a.inputBox:getText()local c,d,e=string.gsub(b," ","")if c
==nil or c==""then g.alertSuspend:showAlert(lang("newYear_3"))else local f=a:getCodeByString(c)if f then local h=a.db:
getRowById(f)if h.reward and g.util:checkBagsFullByRewards(h.reward)then return end local i=function()a.Label_wish:setText(
string.format(lang("newYear_1"),a.proxy.curNum,a.len))a:resetProgressUI(a.db:getRowById(1))a.inputBox:setText("")end a.proxy:
giftByCode(f,i)else g.alertSuspend:showAlert(lang("newYear_6"))end end end _B(_M,"removeRes",2,"loadRes",2)function
getCodeByString(a,b)return a.bless[b]end function getName(a)return g.panelNameConst.actNewYearPanel end function dispose(a)if
a.spineSprite then a.spineSprite:dispose()end if a.armature then a.armature:dispose()end a:removeRes()g.assetManager:
removeRes(baoxiangTX)a.proxy=nil if a.inputBox then a.inputBox:removeFromParentAndCleanup(true)a.inputBox=nil end super.
dispose(a)end end)_R("game/modules/actNewYear/ActNewYearProxy",function(...)module(...,_SC"BaseProxy",_PS)_B(_M,"ins",951)
function ctor(a)super.ctor(a)a.curNum=nil a.tipsTab={}a.tipsTab["0"]=lang("activity_actCode_3")a.tipsTab["1"]=lang(
"activity_actCode_4")a.tipsTab["2"]=lang("activity_actCode_5")a.tipsTab["3"]=lang("activity_actCode_6")a.tipsTab["4"]=lang(
"activity_actCode_7")a.tipsTab["5"]=lang("activity_actCode_8")end function getNewYearData(a)return g.mainData.activityData:
getNewYearData()end function initCurNum(a)a.curNum=0 for b,c in pairs(a:getReciveInfo())do a.curNum=a.curNum+1 end return a.
curNum end function getCurNum(a)if a.curNum then return a.curNum end a.curNum=0 for b,c in pairs(a:getReciveInfo())do a.
curNum=a.curNum+1 end return a.curNum end function getBoxInfo(a)local b=a:getNewYearData()if type(b)~="table"then return{}end if type(b["box_info"])~="table"then b["box_info"]={}end return b["box_info"]end function
getReciveInfo(a)local b=a:getNewYearData()if type(b)~="table"then return{}end if type(b["recive_info"])~="table"then b["recive_info"]={}end return b["recive_info"]end function checkReciveRewardById(a,b)return a:getReciveInfo()[
tostring(b)]end function giftByCode(a,b,c)local d=function(d,e)a:onGiftByCode(d,e,b,c)end g.network:sendMsg(g.netConst.
CS_NEWYEAR_NEWYEARGIFTCODE,d,{b})end function onGiftByCode(a,b,c,d,e)local f=a.tipsTab[tostring(b["ret"])]if f then g.
alertSuspend:showAlert(f)end if b["ret"]=="ok"then a:getReciveInfo()[tostring(d)]=true a.curNum=a.curNum+1 g.rewardManager:
addRewardsByFixTb(b["reward"],false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b["reward"])a:getRpState()if
e then e()end end end function getBoxReward(a,b,c)local d=function(d,e)a:onGetBoxReward(d,e,b,c)end g.network:sendMsg(
"newYearGift.getBoxReward",d,{b})end function onGetBoxReward(a,b,c,d,e)a:getBoxInfo()[tostring(d)]=true a:getRpState()if e
then e()end end function getRpState(a)sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.
MAIN_MENU_NEWYEAR,isShow=a:_checkRpShow(),isAct=true})end function _checkRpShow(a)if not g.festivalManager:isOpen(g.
festivalConst.ACTIVITY_NEWYEAR)then return false end a.db=g.festivalManager:getDb(g.festivalConst.ACTIVITY_NEWYEAR)if not a.db then return false end local b=a.
db:getRowById(1)if type(b)~="table"or type(b["number"])~="table"then return false end for c,d in ipairs(b["number"])do if d<=a:getCurNum()then if not a:getBoxInfo()[tostring(c)]then return true
end end end return false end end)_R("game/modules/actNewYear/ActNewYearRewardPanel",function(...)module(...,_SU"BasePanel",
_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ActCheckNewYearItemCell=_RM
"actNewYear.ActCheckNewYearItemCell"ActNewYearProxy=_RM"actNewYear.ActNewYearProxy"function ctor(a,b,c)super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.
proxy=ActNewYearProxy:ins()a.type=c["type"]a.info=c["info"]a.id=c["info"]["id"]a.score=c["info"]["score"]a.reward=c["info"][
"reward"]a.cbFun=c["cb"]a:initlayout()a:initList()a:setBtnState()a:setOutSideClose(true)end _B(_M,"dispose",965)function
getName(a)return g.panelNameConst.actNewYearRewardPanel end function initlayout(a)a.panel=g.baseJsonUI:new(
"UI_activity_newYear_reward")a:addWidget(a.panel)a.ListView_list=a.panel:getUIByName("ListView_show")a.Label_score=a.panel:
getUIByName("Label_score")a.Button_gain=a.panel:getUIByName("Button_gain")a.Button_gain:enableTitleStroke(ccc3(0x82,0x24,0x0f
),1,true)a.panel:addEvent(a:_createEventTab())a.panel:addTouchBeginSoundMap(a:_createTabSound())a.Label_score:setText(a.score
)end _B(_M,"_createEventTab",2623,"_createTabSound",1943,"_getReward",6570)function setBtnState(a)if a.proxy:getBoxInfo()[
tostring(a.id)]then a.Button_gain:setTouchEnabled(false)g.util:shader(a.Button_gain,1)return end if a.proxy.curNum>=a.score
then a.Button_gain:setTouchEnabled(true)g.util:shader(a.Button_gain,0)else a.Button_gain:setTouchEnabled(false)g.util:shader(
a.Button_gain,1)end end _B(_M,"initList",5726,"setListViewPos",6603)end)
