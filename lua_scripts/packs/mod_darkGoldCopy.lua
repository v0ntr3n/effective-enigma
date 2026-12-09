local _P=require("packs.init")local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P
.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru _R("game/modules/darkGoldCopy/DarkGoldCopyProxy",function(...)module(...,
_SC"BaseProxy",_PS)darkGoldCopyData=g.mainData.darkGoldCopyData _B(_M,"ins",951,"_moduleRequestMethodName",2,
"_moduleRequestArgs",37,"parseData",36)function essentialData(a)return{g.mainData.darkGoldCopyData}end function
getChapterIds(a)local b=g.databaseManager.darkGoldCopyChapterReader:getAllIds()local c={}if not b then return c end for d,e
in ipairs(b)do local f=g.databaseManager.darkGoldCopyChapterReader:getRowById(e)table.insert(c,f)end return c end function
getShowChapterData(a)local b=g.databaseManager.darkGoldCopyChapterReader:getAllIds()local c=3 local d={}local e=nil local f=
nil for h,i in ipairs(b)do if a:checkChapterCanAttack(i)then local j=g.databaseManager.darkGoldCopyChapterReader:
getCopyChapterInfoById(i)f=j["nextChapterId"]e=i table.insert(d,j)else break end end local k=3 while(k>0 and f)do local l=g.
databaseManager.darkGoldCopyChapterReader:getCopyChapterInfoById(f)table.insert(d,l)k=k-1 f=l["nextChapterId"]end return d
end _B(_M,"getLeftAttackTimes",268)function getOpenTips(a,b)local c=g.databaseManager.darkGoldCopyChapterReader:getRowById(b)
local d=g.databaseManager.darkGoldCopyChapterReader:getRowById(c.require_copy_id[1])return d.chapter end _B(_M,
"getChapterInfoById",765,"getStronghInfoByChapter",766,"getChapterStarNum",2872)function checkHasBoxReward(a,b)return
darkGoldCopyData:checkHasBoxReward(b)end _B(_M,"checkCanGetBoxByIndex",1382)function checkChapterCanAttack(a,b)local c=g.
databaseManager.darkGoldCopyChapterReader:getRowById(b)local d=c["require_copy_id"]local e=c["level_require"]or 0 if g.
mainData.userdata.level>=e then if(not d or#d<=0)then return true else for f,h in pairs(d)do local i=g.databaseManager.
darkGoldCopyChapterReader:getCopyChapterInfoById(h)local j=i:getProgressMaxStarNum()or 0 local k=a:getChapterStarNum(h)or 0
if(not darkGoldCopyData:checkChapterIsPassed(h))or(k<j)then return false end end return true end end end _B(_M,
"checkStronghCanAttack",7371,"checkChapterDataReadyByCopyId",4233)function checkChapterDataReady(a,b,c,d)local e=function()if
c then c(d)end end if not a:checkChapterCanAttack(b)then e()return end if darkGoldCopyData:getStronghInfoByChapter(b)then e()
return end g.network:sendMsg(g.netConst.CS_DARKGOLDCOPY_GET_STRONGHINFO,function(a)darkGoldCopyData:setStronghInfoByChapter(b
,a["va_copy"])e(c,d)end,{b})end function buyAttackTimes(a,b,c)g.network:sendMsg(g.netConst.CS_DARKGOLDCOPY_BUY_ATTACK_TIMES,
function(d)a:onBuyAttackTimes(d,b,c)end,{b})end function onBuyAttackTimes(a,b,c,d)if b=="ok"then darkGoldCopyData.buy_num=
darkGoldCopyData.buy_num+c darkGoldCopyData.left_num=darkGoldCopyData.left_num+c g.mainData.userdata:delGoldRecharge(d)g.
alertSuspend:showAlert(lang("qw_33"))AudioEngine.playEffectByID(g.soundConst.SOUND_BUY_SUCCESS)g.moduleManager.close(g.
panelNameConst.commonQuickBuyPanel)end end function buyAttackTimes_Assistant(a,b,c,d)g.network:sendMsg(g.netConst.
CS_DARKGOLDCOPY_BUY_ATTACK_TIMES,function(e)a:onBuyAttackTimes_Assistant(e,b,c,d)end,{b})end function
onBuyAttackTimes_Assistant(a,b,c,d,e)if b=="ok"then sendNotification(g.noteConst.NOTE_GAME_ASSISTANT_RESET_COST_LY)
darkGoldCopyData.buy_num=darkGoldCopyData.buy_num+c darkGoldCopyData.left_num=darkGoldCopyData.left_num+c g.mainData.userdata
:delGoldRecharge(d)g.alertSuspend:showAlert(lang("qw_33"))AudioEngine.playEffectByID(g.soundConst.SOUND_BUY_SUCCESS)g.
moduleManager.close(g.panelNameConst.commonQuickBuyPanel)end if e then e()end end function openQuickBuyPanel(a)local b=g.
databaseManager.vipReader local c=g.mainData.userdata.vip local d=b:getValueByVipAndKey(c,"darkGoldCopy_times_buy_max")local
e=b:getMaxVipLevel()local f=d-darkGoldCopyData.buy_num if f<=0 then if c<e then local h={cancelCb=nil,sureCb=function()g.
moduleManager.open(g.panelNameConst.vipPanel)end,tip1=lang("translate_2075"),tip2=lang("translate_2076"),cancelBtnText=lang(
"ui_560"),sureBtnText=lang("ui_1880")}g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,h)else g.alertSuspend:
showAlert(lang("translate_2077"))end else local i={}local j=g.mainData.userdata.currentConfig.darkGoldCopy_limitNum-a:
getLeftAttackTimes()if j>0 then if j>f then j=f end i.maxTimes=j i.getCostHandler=function(a)local b=g.mainData.userdata.
currentConfig.darkGoldCopy_buyCost local c=darkGoldCopyData.buy_num local d=0 for e=1,a do d=d+g.util.getYByX(b,c+e)[2]end
return d end i.confirmHandler=function(b,c)a:buyAttackTimes(b,c)end g.moduleManager.open(g.panelNameConst.commonQuickBuyPanel
,i)else g.alertSuspend:showAlert(lang("translate_2078"))end end end function getCanBuyTimes(a)if not g.mainData.
openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_136)then return 0 end local b=g.databaseManager.vipReader local c=g.
mainData.userdata.vip local d=b:getValueByVipAndKey(c,"darkGoldCopy_times_buy_max")local e=d-darkGoldCopyData.buy_num return
e end function getCostByTimes(a,b)local c=g.mainData.userdata.currentConfig.darkGoldCopy_buyCost local d=darkGoldCopyData.
buy_num local e=0 for f=1,b do e=e+g.util.getYByX(c,d+f)[2]end return e end function checkCanSweepByAssistant(a,b)local c=g.
databaseManager.darkGoldCopyChapterReader:getNotRequiredChapter()[1]a:checkChapterDataReady(c,function()local d=a:
getStronghInfoByChapter(c)or{}for e,f in pairs(d)do if f.get_reward._bitString=="111"then return b()end end end)end end)_R(
"game/modules/darkGoldCopy/DarkGoldCopyScene",function(...)module(...,_SU"BaseScene",_PS)DarkGoldCopySelectSprite=_RM
"darkGoldCopy.darkGoldCopySelectPanel.DarkGoldCopySelectSprite"LINE_ARMATURE_1="copy/fbdituzoulu_1"LINE_ARMATURE_2=
"copy/fbdituzoulu_2"LINE_ARMATURE_3="copy/fbdituzoulu_3"LINE_ARMATURE_4="copy/fbdituzoulu_4"LINE_ARMATURE_5=
"copy/fbdituzoulu_5"POINT_ARMATURE="copy/fbchengzhentubiao_xing"CHAPTER_ARMATURE_1="copy/fubenjianzhu_huangjinjun"
CHAPTER_ARMATURE_2="copy/fubenjianzhu_hulaoguan"CHAPTER_ARMATURE_3="copy/fubenjianzhu_huoshaoluoyang"CHAPTER_ARMATURE_4=
"copy/fubenjianzhu_shuiyanxiapi"CHAPTER_ARMATURE_5="copy/fubenjianzhu_sunjianzhisi"CHAPTER_ARMATURE_6=
"copy/fubenjianzhu_taoyuancun"CHAPTER_ARMATURE_7="copy/fubenjianzhu_yuanshuchengdi"CHAPTER_TX_PATH="copy/"
CHAPTER_FRESHER_REWARD_UP_TX="fubensuipianTX_1"CHAPTER_FRESHER_REWARD_DOWN_TX="fubensuipianTX_2"COPY_SWORD_ARMATURE_URL=
"copy/fubenjian"darkGoldCopyData=g.mainData.darkGoldCopyData darkGoldCopyProxy=_RM("darkGoldCopy.DarkGoldCopyProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"_B(_M,"dispose",5791,"removeRes",7652,"loadRes",7651,"ctor",6463)function initlayout(a)a._panel
=g.baseJsonUI:new("UI_darkGoldCopy_choose")a:addWidget(a._panel)a._selectSpContainer=a._panel:getUIByName("Panel_bg")a.
_btnBack=a._panel:getUIByName("Button_back")a.attackNumLab=a._panel:getUIByName("Label_attackNum")UIEffectUtil:playArmature(
"BG_lianyufubenTX_2",nil,ccp(568,320),1,a._selectSpContainer,3)a._panel:addEvent(a:createEventTab())a._panel:
addTouchBeginSoundMap(a:createSoundTab())a._normalSp=nil a:initNormalSelectSp({type=2})a:_initMapAutoCopyBtn()end function _findBestAutoChapter(a)local allIds=g.databaseManager.darkGoldCopyChapterReader:getAllIds()or{}local best=allIds[1]for _,chid in ipairs(allIds)do if darkGoldCopyProxy:checkChapterCanAttack(chid)then best=chid if(not darkGoldCopyData:checkChapterIsPassed(chid))or darkGoldCopyProxy:checkHasBoxReward(chid)then break end else break end end return best end function _initMapAutoCopyBtn(a)local adh=require("core.AutoDungeonHelper")a._mapAutoBtn,a._mapAutoLbl,a._refreshMapAutoBtn=adh.createToggleButton(a._panel,{name="Button_autoCopyMap",x=430,y=598,width=156,height=34,zOrder=120,labelOn="Auto PB: BẬT",labelOff="Auto PB: TẮT",getState=function()return g._autoDarkGoldCopyEnabled==true end,onToggle=function(nv)g._autoDarkGoldCopyEnabled=nv if nv then local chid=a:_findBestAutoChapter()g.alertSuspend:showAlert("Đã BẬT Auto PB Ám Kim — Tự mở chương & đánh tiếp!")g.moduleManager.open(g.sceneNameConst.darkGoldCopyStronghScene,{copyChapterId=chid,backBtnCb=function()end},true)else g.alertSuspend:showAlert("Đã TẮT Auto PB Ám Kim")end end})end  function updateNum(a)local b=
darkGoldCopyProxy:getLeftAttackTimes()a.attackNumLab:setText(b)end _B(_M,"addBindable",1080,"removeBindable",616)function
initNormalSelectSp(a,b)if not a._normalSp then a._normalSp=DarkGoldCopySelectSprite:new()a._selectSpContainer:addChild(a.
_normalSp)end a._normalSp:setData(b)end function createEventTab(a)local b={}b["Button_back"]=function()g.moduleManager.
backScene()end b["Button_shuoming"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,61)end b["Button_add"]=
function()darkGoldCopyProxy:openQuickBuyPanel()end return b end _B(_M,"createSoundTab",4369,"backScene",3565)end)_R(
"game/modules/darkGoldCopy/darkGoldCopySelectPanel/DarkGoldCopySelectListItem",function(...)module(...,_SU"BaseListViewCell",
_PS)darkGoldCopyProxy=_RM("darkGoldCopy.DarkGoldCopyProxy"):ins()CopyConsts=_RM"copy.CopyConsts"GuideFrameHandUI=_RM
"guide.GuideFrameHandUI"CCP_MAP={ccp(170,182+64),ccp(184,333+64),ccp(187,183+64),ccp(192,297+64),ccp(170,153+64)}ARMATURE_MAP
={}_B(_M,"dispose",1668,"clearSwordArmature",3317,"clearBuildingArmature",3314)function ctor(a)super.ctor(a)a._container=
Layout:create()a:addChild(a._container)a._layout=g.baseJsonUI:new("UI_darkGoldCopy_chooseItem")a._container:addChild(a.
_layout)a._chapterLbl=a._layout:getUIByName("Label_chapter")a._chapterBgImg=a._layout:getUIByName("Image_chapterBg")a.
_starLbl=a._layout:getUIByName("Label_star")a._buildingPanel=a._layout:getUIByName("Panel_building")a._starImg=a._layout:
getUIByName("Image_star")a._starBgImg=a._layout:getUIByName("Image_starBg")a._completeImg=a._layout:getUIByName(
"Image_complete")a._hasBoxImg=a._layout:getUIByName("Image_prompt")a._conditionLbl=a._layout:getUIByName("Label_condition")a.
_conditionBgImg=a._layout:getUIByName("Image_condition")a._openFuncPanel=a._layout:getUIByName("Panel_function")a.
_openFuncNameImg=a._layout:getUIByName("Image_functionName")a._jibanImg=a._layout:getUIByName("Image_jiban")g.util.
addLabelStroke(a._conditionLbl)a._buildingImg=ImageView:create()a._buildingPanel:addChild(a._buildingImg)a._buildingImg:
setAnchorPoint(ccp(0,0))a:addEvents()a:runHasBoxImgMotion()end _B(_M,"runHasBoxImgMotion",6443)function setData(a,b,c)super.
setData(a,b,c)local d=c%(#CCP_MAP)if d==0 then d=5 end a._container:setPosition(CCP_MAP[d])local e=tonumber(b:getData().id)a.
_chapterId=e a._chapterDto=g.databaseManager.darkGoldCopyChapterReader:getCopyChapterInfoById(e)a._chapterLbl:setText(a.
_chapterDto.chapterName)a._chapterBgImg:setSize(CCSize(a._chapterLbl:getSize().width+20,a._chapterBgImg:getSize().height))
local f=a._chapterDto.iconOffset local h=ccp(f[1]or 0,f[2]or 0)a._buildingImg:setPosition(h)a._buildingImg:loadTexture(string
.format("%scopyBuilding/%s.png",g.resPathConst.GameImage,a._chapterDto.icon))a._isLast=b:getData().isLast a:updateChapter()a:
updateJiBanLayer()end function updateChapter(a,b)a._openFuncPanel:setVisible(false)a._chapterBgImg:setVisible(true)local c=a.
_chapterDto.id if b then g.util:shader(a._container,1,true)if a._buildingArmature then a._buildingArmature:setVisible(false)
end else g.util:shader(a._container,0,true)if a._buildingArmature then a._buildingArmature:setVisible(true)end end local d=a.
_chapterDto:getProgressMaxStarNum()or 0 local e=darkGoldCopyProxy:getChapterStarNum(c)or 0 a._starLbl:setText(string.format(
"%d/%d",e,d))a._completeImg:setVisible(d==e)a:checkHasBox()a:clearBuildingArmature()a._lastArmatureName=nil local f=
darkGoldCopyProxy:checkChapterCanAttack(c)if f then a._conditionLbl:setText("")a._conditionBgImg:setVisible(false)g.util:
shader(a,0,true)if g.mainData.darkGoldCopyData:checkChapterIsPassed(c)then a:clearSwordArmature()else a:addSwordArmature()end
if a._chapterDto.icon then a:initBuildingArmature(g.util:split(a._chapterDto.icon,"_")[2])end else a._conditionLbl:setText(
string.format(lang("translate_2074"),darkGoldCopyProxy:getOpenTips(c)))a._conditionBgImg:setVisible(true)g.util:shader(a,1,
true)a:clearSwordArmature()end a._buildingImg:setTouchEnabled(f)a._starBgImg:setVisible(f)end _B(_M,"updateJiBanLayer",603,
"checkItemStatus",5130)function checkHasBox(a)local b=a._chapterId local c=false if darkGoldCopyProxy:checkHasBoxReward(b)
then c=true end a._hasBoxImg:setVisible(c)end _B(_M,"addSwordArmature",4078,"createSwordArmature",3994,"initBuildingArmature"
,7304)function openChapter(a)if darkGoldCopyProxy:checkChapterCanAttack(a._chapterId,true)then local b={copyChapterId=a.
_chapterId,backBtnCb=function()end}g.moduleManager.open(g.sceneNameConst.darkGoldCopyStronghScene,b,true)end end function
addEvents(a)local function b(b,c)if c==TOUCH_EVENT_BEGAN then if darkGoldCopyProxy:checkChapterCanAttack(a._chapterId)then
local d=g.soundConst.SOUND_CLICK_BUILD if d then AudioEngine.playEffectByID(d)end a._buildingImg:setScale(1.1)end elseif c==
TOUCH_EVENT_ENDED then a:openChapter()if a._buildingImg then a._buildingImg:setScale(1)end else if a._buildingImg then a.
_buildingImg:setScale(1)end end end a._buildingImg:addTouchEventListener(b)end end)_A(
"game/modules/darkGoldCopy/darkGoldCopySelectPanel/DarkGoldCopySelectListItem_bg",
"game/modules/actMonsterNian/actMonsterNianSelectPanel/ActMonsterNianSelectListItem_bg")_R(
"game/modules/darkGoldCopy/darkGoldCopySelectPanel/DarkGoldCopySelectListItem_line",function(...)module(...,_SU
"BaseListViewCell",_PS)DarkGoldCopyProxy=_RM"darkGoldCopy.DarkGoldCopyProxy"CCP_MAP={ccp(170+75,182+20),ccp(184+70,333-30),
ccp(187+75,183+51),ccp(192+75,297-70),ccp(170+55,153+10)}_B(_M,"dispose",793)function ctor(a)super.ctor(a)a._proxy=
DarkGoldCopyProxy:ins()a._roadImg=ImageView:create()a._roadImg:setAnchorPoint(ccp(0,0))a:addChild(a._roadImg)end function
setData(a,b,c)super.setData(a,b,c)a:clearOpenMotion()local d=tonumber(b:getData().id)a._chapterId=d local e=c%5 if e==0 then
e=5 end if a._lineType~=e then a._lineType=e a._roadImg:setPosition(CCP_MAP[e])a._roadImg:loadTexture(string.format(
"%scopyRoad/road_%d.png",g.resPathConst.GameImage,e))end a._isLast=b:getData().isLast a._roadImg:setVisible(not a._isLast)if
not a._isLast then a._chapterDto=g.databaseManager.darkGoldCopyChapterReader:getCopyChapterInfoById(d)local f=a._chapterDto.
nextChapterId if f then local h=a._proxy:checkChapterCanAttack(f)if not h then g.util:shader(a._roadImg,1,true)else g.util:
shader(a._roadImg,0,true)end end end end _B(_M,"playOpenMotion",7214,"clearOpenMotion",3984)end)_R(
"game/modules/darkGoldCopy/darkGoldCopySelectPanel/DarkGoldCopySelectSprite",function(...)module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"DarkGoldCopyProxy=_RM"darkGoldCopy.DarkGoldCopyProxy"
ListViewUnfixedWidthDto=_RS"ListViewUnfixedWidthDto"DarkGoldCopySelectListItem=_RM
"darkGoldCopy.darkGoldCopySelectPanel.DarkGoldCopySelectListItem"DarkGoldCopySelectListItem_bg=_RM
"darkGoldCopy.darkGoldCopySelectPanel.DarkGoldCopySelectListItem_bg"DarkGoldCopySelectListItem_line=_RM
"darkGoldCopy.darkGoldCopySelectPanel.DarkGoldCopySelectListItem_line"_B(_M,"dispose",5736)function ctor(a)super.ctor(a)a.
proxy=DarkGoldCopyProxy:ins()a:initlayout()end function initlayout(a)a._layout=g.baseJsonUI:new("UI_cuplicate_chooseBg")a:
addChild(a._layout)a._listView_bg=ListViewWithBaseCellAdapter:new()a._listView_bg:regUI(a._layout:getUIByName("ListView_bg"),
DarkGoldCopySelectListItem_bg,341)a._listView_line=ListViewWithBaseCellAdapter:new()a._listView_line:regUI(a._layout:
getUIByName("ListView_line"),DarkGoldCopySelectListItem_line,341)a._listView=ListViewWithBaseCellAdapter:new()a._listView:
regUI(a._layout:getUIByName("ListView_cell"),DarkGoldCopySelectListItem,341)a._listView:regScorllViewEventCb(a.scrollHandler,
a)end function cellLineCreator(a,b,c)local d="DarkGoldCopySelectListItem_line"..(b%5)local e=a._listView_line:
getCellByCellTypeFromPool(d)if e~=nil then return e end e=DarkGoldCopySelectListItem_line:new()e:setCellType(d)return e end
function cellBgCreator(a,b,c)local d="DarkGoldCopySelectListItem_bg"..(b%5)local e=a._listView_bg:getCellByCellTypeFromPool(d
)if e~=nil then return e end e=DarkGoldCopySelectListItem_bg:new()e:setCellType(d)return e end _B(_M,"scrollHandler",3212,
"setMoveEnable",930,"setData",7609,"forceJumpIndex",3225,"upToTopLayer",5034,"recheckData",1774,"createInstance",239)end)_R(
"game/modules/darkGoldCopy/star/DarkGoldCopyStarInfo",function(...)module(...,seeall("lib.Class"),_PS)darkGoldCopyProxy=_RM(
"darkGoldCopy.DarkGoldCopyProxy"):ins()ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"UIEffectUtil=_RU"UIEffectUtil"_B(
_M,"dispose",1474,"clearArmatureByIndex",6547,"new",544,"regInfo",8171)function resetData(a,b)a._chapterDto=b local c=a.
_chapterDto:getProgressMaxStarNum()local d=darkGoldCopyProxy:getChapterStarNum(a._chapterDto.id)a._progress_star:setPercent(d
/c*100)a._lb_total_star:setText(string.format("/%d",c))a._lb_cur_star:setText(d)a:updateBoxInfo()end function updateBoxInfo(a
)local b=a._chapterDto:getBoxNum()local c=darkGoldCopyProxy:getChapterStarNum(a._chapterDto.id)local d=a._chapterDto:
getProgressMaxStarNum()local e=a._progress_star:getSize().width local f=4-b for h=1,b do local i=a._chapterDto:
getScoreByBoxIndex(h)a:clearArmatureByIndex(h)local j=a["_panel_star"..h]local k=a["_lb_star"..h]f=f+1 if i then j:
setVisible(true)j:setPositionX(i*e/d-j:getSize().width/2)k:setText(tostring(i))if c>=i then if a:checkCanGetBoxReward(h)then
a["_armature"..h]=UIEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,0),1,a["_btn_box"..h])a[string.format(
"_armature%d_down",h)]=UIEffectUtil:playArmature("baoxiangTX_A_2",nil,ccp(0,0),1,a["_btn_box"..h],-999)a["_armature"..h]:
setScale(0.7)a[string.format("_armature%d_down",h)]:setScale(0.7)a["_btn_box"..h]:loadTextureNormal(string.format(
"%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_full",f)))else a["_btn_box"..h]:loadTextureNormal(
string.format("%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_open",f)))end else local l=string.
format("%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_close",f))a["_btn_box"..h]:loadTextureNormal(l
)a:clearArmatureByIndex(h)end else j:setVisible(false)end end for m=b+1,3 do local n=a["_panel_star"..m]n:setVisible(false)
end end function checkCanGetBoxReward(a,b)return darkGoldCopyProxy:checkCanGetBoxByIndex(a._chapterDto.id,b)end function
getRewardHandler(a,b)local c=function()a:updateBoxInfo()end g.moduleManager.open(g.panelNameConst.darkGoldCopyStronghBoxPanel
,{chapterDto=a._chapterDto,boxIndex=b,cb=c})end end)_R("game/modules/darkGoldCopy/star/DarkGoldCopyStarInfoSprite",function(
...)module(...,_SU"BaseUI",_PS)DarkGoldCopyStarRewardCell=_RM"darkGoldCopy.star.DarkGoldCopyStarRewardCell"DropItemCell=_RM
"copy.common.DropItemCell_noName"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"darkGoldCopyStronghProxy=
_RM("darkGoldCopy.strongh.DarkGoldCopyStronghProxy"):ins()_B(_M,"dispose",5446,"ctor",3302)function initlayout(a)a.layout=g.
baseJsonUI:new"UI_cuplicate_InfoPanel_elite"a:addChild(a.layout)a._lb_execution=a.layout:getUIByName"Label_executionNum"a.
_lb_copper=a.layout:getUIByName"Label_gainPriceNum"a._lb_exp=a.layout:getUIByName"Label_gainExpNum"a._lb_attack_times=a.
layout:getUIByName"Label_lessNum"a.layout:getUIByName"Button_buyNum":setVisible(false)a._btn_sweep=a.layout:getUIByName
"Button_sweep"a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(a.layout:getUIByName"ListView_reward",
DarkGoldCopyStarRewardCell,140,3)a._drop_adapter=ListViewWithBaseCellAdapter:new()a._drop_adapter:regUI(a.layout:getUIByName
"ListView_drop",DropItemCell,90,5)a.layout:addEvent(a:createTabEvent())a.layout:addTouchBeginSoundMap(a:createTabSound())end
_B(_M,"resetData",2316,"regBtnCb",1524)function updateLayout(a)local b=g.databaseManager.copyReader:getRowById(a._copyId)
local c=g.mainData.petBookData:getOutput(1)/10000 a._lb_copper:setText((b.normal_copper_reward*g.mainData.userdata.level+b.
normal_copper_base)*(1+c))a._lb_exp:setText(b.normal_player_reward*g.mainData.userdata.level)local d=b.stamina_cost_win a.
_lb_execution:setText(d)local e=g.mainData.userdata:getExecution()local f=b.show_loops or{}local h=a:groupDropTb(f)a.
_drop_adapter:resetData(h)local i=b.get_star local j={b.star_reward1,b.star_reward2,b.star_reward3}local k={}for l,m in
ipairs(i)do if j[l]and j[l][1]then k[l]={starId=m,reward=j[l][1],chapter_id=a._chapter_id,copy_id=a._copyId}end end a.
_list_adapter:resetData(k)local n=darkGoldCopyStronghProxy:getLeftAttackTimes()a._lb_attack_times:setText(n)local o=
darkGoldCopyStronghProxy:getStarNumByStronghId(a._chapter_id,a._copyId)if o>=1 then if n>0 then a._btn_sweep:setTitleText(
string.format(lang"shen_49",n))a._btn_sweep:setVisible(true)else a._btn_sweep:setVisible(false)end else a._btn_sweep:
setVisible(false)end end _B(_M,"groupDropTb",6033,"createTabEvent",5964,"createTabSound",4110,"createInstance",239)end)_R(
"game/modules/darkGoldCopy/star/DarkGoldCopyStarRewardCell",function(...)module(...,_SU"BaseListViewCell",_PS)
darkGoldCopyStronghProxy=_RM("darkGoldCopy.strongh.DarkGoldCopyStronghProxy"):ins()_B(_M,"ctor",1015,"initLayout",5532,
"setData",7223)function refreshUI(a)local b=a._data.chapter_id local c=a._data.copy_id local d=darkGoldCopyStronghProxy:
checkStronghStarIsReach(b,c,a._index)local e=""if d then e=string.format("%s%s.png",g.resPathConst.PublicWordSource,
"public_word_cuplicate_icon_reach")else e=string.format("%s%s.png",g.resPathConst.PublicWordSource,
"public_word_cuplicate_icon_undone")end a._markImg:loadTexture(e)end end)_R(
"game/modules/darkGoldCopy/star/DarkGoldCopyStarRewardPanel",function(...)module(...,_SU"BasePanel",_PS)darkGoldCopyProxy=
_RM("darkGoldCopy.DarkGoldCopyProxy"):ins()CopyStarRewardCell=_RM"copy.copyStarReward.CopyStarRewardCell"
COPY_SUCCESS_WIN_TITLE="copy/zhandoushengliTX_hengfu_guang"_B(_M,"clear",625,"ctor",6350,"initLayout",7135,"winTitleMotion",
4395,"startMotion",3925)function resetData(a)a._starRewardPanel:removeAllChildrenWithCleanup(true)local b=darkGoldCopyProxy:
getChapterInfoById(a._chapter_id)if b then local c=g.databaseManager.copyReader:getCopyInfoById(a._copyId)local d=b:
getStronghStarChangeIndex(a._copyId)local e=0 local f=30 local h=180 for i,j in ipairs(d)do local k=CopyStarRewardCell:new()a
._starRewardPanel:addChild(k)k:setPositionX(e)k:setData(c.starConditionArr[j],i)e=e+h+f end e=e-f a._starRewardPanel:
setPositionX(-e*.5)end end _B(_M,"backBtnHandler",2560,"createTabEvent",2756,"createTabSound",1974)function getName(a)return
g.panelNameConst.darkGoldCopyStarRewardPanel end end)_R("game/modules/darkGoldCopy/strongh/DarkGoldCopyPassRewardPanel",
function(...)module(...,_SU"BasePanel",_PS)_B(_M,"dispose",954,"ctor",4663,"init",1673)function initLayout(a)a.panel=g.
baseJsonUI:new("UI_dota_shousheng")a:addWidget(a.panel)a.panel_icon=a.panel:getUIByName("Panel_icon")a.lb_note=a.panel:
getUIByName("Label_6")a._img_person=a.panel:getUIByName("Image_2")if a._chapter_id then local b=g.databaseManager.
darkGoldCopyChapterReader:getRowById(a._chapter_id)local c=b["copy_pic"]if c then local d=string.format("%sbody/body_%s.png",
g.resPathConst.GameImage,c)a._img_person:loadTexture(d)end end a._img_word=a.panel:getUIByName("Image_gongxihuode")a.
_img_word:loadTexture(g.resPathConst.PublicWordSource.."public_word_shoucitongguanjiangli.png")a:setOutSideClose(true)g.util.
addLabelStroke(a.lb_note,ccc3(0,0,0))end _B(_M,"initData",4904,"close",1893)function getName(a)return g.panelNameConst.
darkGoldCopyPassRewardPanel end end)_R("game/modules/darkGoldCopy/strongh/DarkGoldCopyStronghAttackPanel",function(...
)module(...,_SU"BasePanel",_PS)darkGoldCopyStronghProxy=_RM("darkGoldCopy.strongh.DarkGoldCopyStronghProxy"):ins()
DarkGoldCopyStarInfoSprite=_RM"darkGoldCopy.star.DarkGoldCopyStarInfoSprite"ResourcesFreeCombineUI=_RM
"uiModule.ResourcesFreeCombineUI"_B(_M,"dispose",6303,"removeNoter",2,"addNoter",2)function ctor(a,b,c)super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.
_copyId=c.copyId a._chapter_id=c.chapter_id a._effectSoundId=c.enterEffectId if a._effectSoundId then AudioEngine.
playEffectByID(a._effectSoundId)end darkGoldCopyStronghProxy:setStronghId(a._copyId)a:initLayout()a:initHeadImg()a:
updateStar()a:setOutSideClose(true)a:addNoter()g.mainData.userdata:bindSetter("execution",a.updateAttackTimes,a)end function
initLayout(a)a._panel=g.baseJsonUI:new"UI_cuplicate_InfoPanel"a:addWidget(a._panel)a._lb_name=a._panel:getUIByName
"Label_title"a._img_head=a._panel:getUIByName"Image_head"a._img_light=a._panel:getUIByName"Image_judianLight"a._panel_info=a.
_panel:getUIByName"Panel_fuben"a._info_sprite=DarkGoldCopyStarInfoSprite:new()a._panel_info:addChild(a._info_sprite)local b=g
.databaseManager.copyReader:getRowById(a._copyId)a._lb_name:setText(b.name)local c=function()a:fightHandler()end local d=
function()a:sweepHandler()end a._info_sprite:regBtnCb(c,d)a._info_sprite:resetData(a._chapter_id,a._copyId)a:
updateAttackTimes()a:initResouceUI()end _B(_M,"initHeadImg",8088)function initResouceUI(a)a._resourcesUI=
ResourcesFreeCombineUI:new()a._resourcesUI:regInfo{g.priceTypeConst.EXECUTION,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g
.priceTypeConst.DARK_GOLD_COIN}a:addChild(a._resourcesUI)end function updateAttackTimes(a)a._can_sweep_times=
darkGoldCopyStronghProxy:getLeftAttackTimes()end _B(_M,"refreshUI",2085)function updateStar(a)if not a._panel then return end
a._star1=a._panel:getUIByName"Image_star1"a._star2=a._panel:getUIByName"Image_star2"a._star3=a._panel:getUIByName
"Image_star3"a._star1:setVisible(false)a._star2:setVisible(false)a._star3:setVisible(false)local b=darkGoldCopyStronghProxy:
getStarNumByStronghId(a._chapter_id,a._copyId)local c=1 while c<=b do local d=a["_star"..c]d:setVisible(true)c=c+1 end end
function fightHandler(a)local b=function()a:close()end darkGoldCopyStronghProxy:sendAttack(a._chapter_id,a._copyId,b)end
function sweepHandler(a)local b=darkGoldCopyStronghProxy:getStarNumByStronghId(a._chapter_id,a._copyId)if b<3 then g.
alertSuspend:showAlert(lang"shen_50")return else local c=1 local d=a._can_sweep_times-c local e=function(b)g.moduleManager.
open(g.panelNameConst.darkGoldCopySweepPanel,{data=b,needAddNum=d,copyId=a._copyId,chapter_id=a._chapter_id})a:close()end
darkGoldCopyStronghProxy:sendAttackSweep(a._chapter_id,a._copyId,c,e,true)end end function getName(a)return g.panelNameConst.
darkGoldCopyStronghAttackPanel end end)_R("game/modules/darkGoldCopy/strongh/DarkGoldCopyStronghBgCell",function(...)module(
...,_SU"BaseUI",_PS)_B(_M,"dispose",2206,"ctor",223,"removeArmatureRes",3917,"getWidth",76,"getHeight",52,"createInstance",
239)if not _patchedRecheck4BgCell_scripts_game_modules_darkGoldCopy_strongh_DarkGoldCopyStronghBgCell_lua_V1 then
_patchedRecheck4BgCell_scripts_game_modules_darkGoldCopy_strongh_DarkGoldCopyStronghBgCell_lua_V1=true function resetData(a,b
)if a.removeArmatureRes then pcall(a.removeArmatureRes,a)end local c=g.databaseManager.backgroundReader:getInfoById(b)if not
c then return end local d=ImageView:create()d:setAnchorPoint(ccp(0,0))d:loadTexture(string.format("%s%s.jpg",g.resPathConst.
CopyBg,c.pic))d:setPositionY(-g.config.max_desigh_h*.5)a:addChild(d)a._width=d:getContentSize().width a._height=d:
getContentSize().height a._urlMap={}for e,f in ipairs(c.effectIds or{})do local h=g.databaseManager.backgroundEffectReader:
getRowById(f.id)if h and h.name then local i=string.format("common/%s",h.name)a._urlMap[#a._urlMap+1]=i g.assetManager:
loadRes(i)local j=CCArmature:create(h.name)if j and not tolua.isnull(j)then j:setPosition(ccp(f.x or 0,f.y or 0))local k=j.
getAnimation and j:getAnimation()if k and k.play then pcall(k.play,k,h.name,-1,-1,1)end if _G.__safeAttachNodeOrWidget then
_G.__safeAttachNodeOrWidget(a,j,0)else a:addNode(j)end end end end end end end)_R(
"game/modules/darkGoldCopy/strongh/DarkGoldCopyStronghBgSprite",function(...)module(...,_SU"BaseUI",_PS)
DarkGoldCopyStronghBgCell=_RM"darkGoldCopy.strongh.DarkGoldCopyStronghBgCell"_B(_M,"dispose",123,"ctor",129,"_initLayout",
1866)function resetData(a,b)a._id=b a:_clearCells()local c=g.databaseManager.copyBgReader:getRowById(a._id)local d=c.bg local
e=g.databaseManager.backgroundReader:getIdArrById(d)a._cells={}local f=0 local h=g.config.max_desigh_h for i,j in ipairs(e)do
local k=DarkGoldCopyStronghBgCell:new()k:resetData(j)a._cellContainer:addChild(k)k:setPosition(ccp(f,0))f=f+k:getWidth()a.
_cells[#a._cells+1]=k local l=k:getHeight()if l>h then h=l end end a._width=f a._height=h end _B(_M,"getWidth",76,"getHeight"
,52,"_clearCells",3985,"createInstance",239)end)_R("game/modules/darkGoldCopy/strongh/DarkGoldCopyStronghBoxItem",function(
...)module(...,_SU"BaseUI",_PS)darkGoldCopyStronghProxy=_RM("darkGoldCopy.strongh.DarkGoldCopyStronghProxy"):ins()_B(_M,
"dispose",224,"ctor",6796,"initBoxArmature",7362,"setData",2315)function refreshLayout(a)a._boxArmaturePanel:setVisible(false
)a._boxBtn:setVisible(true)a._shadowImg:setVisible(true)if darkGoldCopyStronghProxy:getStronghBoxIsGot(a._chapter_id,a.
_copyId)then a._boxBtn:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,"public_box_4_open"))a:
clearArmatureByIndex(1)else if darkGoldCopyStronghProxy:getStarNumByStronghId(a._chapter_id,a._copyId)>0 then a.
_boxArmaturePanel:setVisible(true)a._boxBtn:setVisible(false)a._shadowImg:setVisible(false)else a._boxBtn:loadTextureNormal(
string.format("%sbox/%s.png",g.resPathConst.PublicSource,"public_box_4_close"))a:clearArmatureByIndex(1)end end end _B(_M,
"clearArmatureByIndex",4800)function boxHandler(a)g.moduleManager.open(g.panelNameConst.darkGoldCopyStronghBoxRewardPanel,{
chapter_id=a._chapter_id,copyId=a._copyId,cb=function()a:refreshLayout()end})end _B(_M,"createEvents",2603,"createTabSound",
1922,"createInstance",239)end)_R("game/modules/darkGoldCopy/strongh/DarkGoldCopyStronghBoxPanel",function(...)module(...,_SU
"BasePanel",_PS)darkGoldCopyStronghProxy=_RM("darkGoldCopy.strongh.DarkGoldCopyStronghProxy"):ins()DropItemCell=_RM
"copy.common.DropItemCell"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"_B(_M,"dispose",3546,"ctor",5014)
function initLayout(a)a._panel=g.baseJsonUI:new("UI_cuplicateBoxReward")a:addWidget(a._panel)a._panel:addEvent(a:
createEventTab())a._panel:addTouchBeginSoundMap(a:createTabSound())a:_initItemContainer(a._panel:getUIByName("Panel_mid"))
local b=a._panel:getUIByName("Label_title")b:setText(lang("legion_box_reward"))a._btn_reward=a._panel:getUIByName(
"Button_confirm")local c=ImageView:create()c:setAnchorPoint(ccp(0,0))c:loadTexture(string.format("%s%s.png",g.resPathConst.
PublicSourceIcon,"public_icon_star"))c:setPosition(ccp((34-c:getContentSize().width)/2,(34-c:getContentSize().height)/2))a.
_panel:addChild(c)a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(a._panel:getUIByName("ListView_item"
),DropItemCell,100)local d=a._chapterDto.rewards[a._box_index]if#d>4 then a._list_adapter:resetData(d)else a:
_setItemContainerData(d)a._list_adapter:resetData({})end local e=a._chapterDto:getScoreByBoxIndex(a._box_index)local f=
darkGoldCopyStronghProxy:getChapterStarNum(a._chapterDto.id)local h=a._panel:getUIByName("Label_information")local i=a._panel
:getUIByName("Label_num")local j=a._panel:getUIByName("Label_information2")h:setText(lang("ui_538"))i:setText(tostring(e))j:
setText(lang("armRecuit_3"))h:setAnchorPoint(ccp(1,0.5))i:setAnchorPoint(ccp(0.5,0.5))j:setAnchorPoint(ccp(0,0.5))local k=a.
_chapterDto.id local l=darkGoldCopyStronghProxy:checkCanGetBoxByIndex(k,a._box_index)if f>=e then if l then a._btn_reward:
setTitleText(lang("get_reward"))a._btn_reward:setTouchEnabled(true)g.util:shader(a._btn_reward,0)i:setColor(ccc3(0,255,0))
else a._btn_reward:setTitleText(lang("have_get_reward"))a._btn_reward:setTouchEnabled(false)g.util:shader(a._btn_reward,1)i:
setColor(ccc3(0,255,0))end else a._btn_reward:setTitleText(lang("get_reward"))a._btn_reward:setTouchEnabled(false)g.util:
shader(a._btn_reward,1)i:setColor(ccc3(255,0,0))end a._btn_reward:enableTitleStroke(ccc3(0,0,0),1,true)local m,n=i:
getPosition()local o=i:getContentSize()h:setPosition(ccp(m-o.width*0.5,n))local p=c:getSize()c:setPosition(ccp(m+o.width*0.5,
n-p.height*0.5))local q=c:getPositionX()j:setPosition(ccp(q+p.width,n))end _B(_M,"_initItemContainer",2289,
"_setItemContainerData",7517)function getReward(a)darkGoldCopyStronghProxy:sendGetBoxReward(a._chapterDto.id,a._box_index,
function()local b=a._call_back a:close()if b then b()end end)end _B(_M,"createEventTab",2616,"createTabSound",1933)function
getName(a)return g.panelNameConst.darkGoldCopyStronghBoxPanel end end)_R(
"game/modules/darkGoldCopy/strongh/DarkGoldCopyStronghBoxRewardPanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"DropItemCell=_RM"copy.common.DropItemCell"
darkGoldCopyStronghProxy=_RM("darkGoldCopy.strongh.DarkGoldCopyStronghProxy"):ins()_B(_M,"dispose",2945,"ctor",5680,
"initLayout",8206)function refreshLayout(a)local b=a._dto.boxReward a:initItemContainer(a._layout:getUIByName("Panel_mid"))if
#b>4 then a._list_adapter:resetData(b)else a:setItemContainerData(b)a._list_adapter:resetData({})end a._tipsLbl:setText(a.
_dto.name)a._rewardBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)if darkGoldCopyStronghProxy:getStronghBoxIsGot(a.
_chapter_id,a._dto.id)then local c=ImageView:create()c:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,
"public_icon_lingqu"))c:setScale(0.75)a._rewardBtn:setVisible(false)a._rewardBtn:getParent():addChild(c)c:setPosition(ccp(a.
_rewardBtn:getPositionX(),a._rewardBtn:getPositionY()))else if darkGoldCopyStronghProxy:getStarNumByStronghId(a._chapter_id,a
._dto.id)>0 then a._rewardBtn:setTouchEnabled(true)g.util:shader(a._rewardBtn,0)else a._rewardBtn:setTouchEnabled(false)g.
util:shader(a._rewardBtn,1)end end end _B(_M,"setItemContainerData",7517,"initItemContainer",2289)function getRewardHandler(a
)darkGoldCopyStronghProxy:sendGetStronghBox(a._chapter_id,a._dto.id,function()a:refreshLayout()if a._gotRewardCb then a.
_gotRewardCb()end a:close()end)end _B(_M,"createEvents",2617,"createTabSound",1933)function getName(a)return g.panelNameConst
.darkGoldCopyStronghBoxRewardPanel end end)_R("game/modules/darkGoldCopy/strongh/DarkGoldCopyStronghBoxesSprite",function(...
)module(...,_SU"BaseUI",_PS)DarkGoldCopyStronghBoxItem=_RM"darkGoldCopy.strongh.DarkGoldCopyStronghBoxItem"
darkGoldCopyStronghProxy=_RM("darkGoldCopy.strongh.DarkGoldCopyStronghProxy"):ins()_B(_M,"dispose",140,"clearAllBox",4980,
"ctor",1864,"setBgHeightGap",563)function resetData(a,b)a:clearAllBox()a._chapterId=b a._boxes={}local c=
darkGoldCopyStronghProxy:getAllBoxByChapter(a._chapterId)local d=#c local e=0 local f=0 for h=1,d do local i=
DarkGoldCopyStronghBoxItem:new()i:setData(a._chapterId,c[h])a._boxContainer:addChild(i)local j=g.databaseManager.copyReader:
getCopyInfoById(c[h])local k=j.boxPos local l=k[2]+a._posYGap if not k[1]then Logger.showFatal(
"没有设置宝箱的坐标，找@何歆。ID是："..c[h])end if k[1]>e then e=k[1]end if l>f then f=l end i:setPosition(
ccp(k[1],l))table.insert(a._boxes,i)end a._maxSize={e,f}end _B(_M,"getMaxSize",61,"createInstance",239)end)_R(
"game/modules/darkGoldCopy/strongh/DarkGoldCopyStronghItem",function(...)module(...,_SU"BaseUI",_PS)darkGoldCopyStronghProxy=
_RM("darkGoldCopy.strongh.DarkGoldCopyStronghProxy"):ins()UIEffectUtil=_RU"UIEffectUtil"enDialogProxy=_RM(
"dialog.EnDialogProxy"):ins()GuideFrameHandUI=_RM"guide.GuideFrameHandUI"_B(_M,"dispose",5201,"_createSwordArmature",3994,
"ctor",4032)function _initLayout(a)a._jsonUI=g.baseJsonUI:new("UI_cuplicate_judian")a:addChild(a._jsonUI)a._nameLbl=a._jsonUI
:getUIByName("Label_name")g.util.addLabelStroke(a._nameLbl)a._headPanel=a._jsonUI:getUIByName("Panel_army")a._headImg=
ImageView:create()a._headPanel:addChild(a._headImg)a._swordPanel=a._jsonUI:getUIByName("Panel_sword")a._starPanel=a._jsonUI:
getUIByName("Panel_star")a._image_shadow=a._jsonUI:getUIByName("Image_shadow")a._headImg:setTouchEnabled(true)a._headImg:
addTouchEventListener(function(b,c)if c==TOUCH_EVENT_BEGAN then a:_runHeadClickAction()elseif c==TOUCH_EVENT_ENDED then if a.
_dto.dialogPrefight and darkGoldCopyStronghProxy:isFirstFightByStornghId(a._chapter_id,a._copyId)then enDialogProxy:
showDialog(a._dto.dialogPrefight,function()darkGoldCopyStronghProxy:setStronghId(a._copyId)darkGoldCopyStronghProxy:
sendAttack(a._chapter_id,a._copyId)end)else g.moduleManager.open(g.panelNameConst.darkGoldCopyStronghAttackPanel,{chapter_id=
a._chapter_id,copyId=a._copyId,enterEffectId=a._dto.enterEffectId})end elseif c==TOUCH_EVENT_CANCELED then a:
_runHeadNormalAction()end end)end _B(_M,"_runHeadClickAction",5921,"_runHeadNormalAction",5920,"setData",7777,"_refreshHead",
7973)function _headImageRunAction(a)local b=darkGoldCopyStronghProxy:getStarNumByStronghId(a._chapter_id,a._copyId)if(b==0)
then local c,d=a._headImg:getPosition()local e=function()a:_runHeadNormalAction()a:_addSwordArmature()a:_showNodes(true)
UIEffectUtil:playArmatureOnce("fubenrenchuxianTX",nil,ccp(0,0),1,a._image_shadow)end local f=CCArray:create()if(a._dto[
"monster_jump_type"]==1)then a._headImg:setPosition(ccp(c,d+300))f:addObject(CCMoveTo:create(0.3,ccp(c,d)))else a._headImg:
setPosition(ccp(c+300,d))f:addObject(CCJumpTo:create(0.3,ccp(c,d),100,1))end local g,h=a._headImg:getScaleX(),a._headImg:
getScaleY()f:addObject(CCScaleTo:create(0.03,0.8*g,0.8*h))f:addObject(CCScaleTo:create(0.03,g,h))f:addObject(CCScaleTo:
create(0.03,0.9*g,0.9*h))f:addObject(CCScaleTo:create(0.03,g,h))f:addObject(CCCallFunc:create(e))a._headImg:runAction(
CCSequence:create(f))else a:_runHeadNormalAction()a:_showNodes(true)end end _B(_M,"_addSwordArmature",3206,"_showNodes",3226)
function _refreshStarLbl(a)a._star1=a._jsonUI:getUIByName("Image_star1")a._star2=a._jsonUI:getUIByName("Image_star2")a._star3
=a._jsonUI:getUIByName("Image_star3")a._star1:setVisible(false)a._star2:setVisible(false)a._star3:setVisible(false)local b={}
local c=a._jsonUI:getUIByName("Image_starBg1")c:setVisible(false)b[1]=c c=a._jsonUI:getUIByName("Image_starBg2")c:setVisible(
false)b[2]=c c=a._jsonUI:getUIByName("Image_starBg3")c:setVisible(false)b[3]=c local d=31 local e=-d/2*(a._dto.difficulties-1
)for f=1,a._dto.maxStarNum do b[f]:setVisible(true)end local g=darkGoldCopyStronghProxy:getStarNumByStronghId(a._chapter_id,a
._copyId)local h=1 while h<=g do a["_star"..h]:setVisible(true)h=h+1 end if g==0 then else a:_clearSwordArmature()end end _B(
_M,"_clearSwordArmature",3317,"showLinkGuideHand",7068,"createInstance",239)end)_R(
"game/modules/darkGoldCopy/strongh/DarkGoldCopyStronghProxy",function(...)module(...,_SC"BaseProxy",_PS)fightProxy=require(
"game.battle.fight.FightProxy"):ins()CopyAccountDto=_RS"copy.CopyAccountDto"enDialogProxy=_RM("dialog.EnDialogProxy"):ins()
darkGoldCopyData=g.mainData.darkGoldCopyData _B(_M,"ins",951)function _moduleRequestMethodName(a)return g.netConst.
CS_DARKGOLDCOPY_GET_STRONGHINFO end _B(_M,"_moduleRequestArgs",515)function parseData(a,b)for c,d in pairs(b.va_copy)do d.
va_strongh_box_reward=tonumber(d.va_strongh_box_reward)or 0 end darkGoldCopyData:setStronghInfoByChapter(a._chapter_id,b["va_copy"])end _B(_M,"essentialData",37,
"setChapterId",551,"getChapterId",44,"setStronghId",568,"getStronghId",73,"getChapterInfoById",765,"getStronghInfoByChapter",
766,"getLeftAttackTimes",268,"getChapterStarNum",2872,"getStarNumByStronghId",3420,"getAllShowStronghIds",2677,
"getAllOpenedChapters",1036,"checkHasOpenedByChapterId",4653,"saveOpenedCopyChapter",4403,"isFirstFightByStornghId",2327,
"checkHasBoxByStronghId",2310)function getAllBoxByChapter(a,b)local c=g.databaseManager.darkGoldCopyChapterReader:
getCopyChapterInfoById(b)local d=c.copyIds local e={}for f=1,#d do local h=d[f]if a:checkHasBoxByStronghId(h)then e[#e+1]=h
end end return e end function checkCurStronghIsFinished(a,b,c)local d=a:getChapterInfoById(b)if d then return d:
checkStronghIsFinished(c)end end _B(_M,"getStronghBoxIsGot",3012,"checkCanGetStronghBox",3010,"checkCanGetBoxByIndex",1382)
function sendGetBoxReward(a,b,c,d)if a:checkCanGetBoxByIndex(b,c)then g.network:sendMsg(g.netConst.
CS_DARKGOLDCOPY_GET_STAR_REWARD,function(e)a:onGetBoxReward(e,b,c,d)end,{b,c-1})end end function onGetBoxReward(a,b,c,d,e)if
b=="ok"then local f=g.databaseManager.darkGoldCopyChapterReader:getCopyChapterInfoById(c)local h=f.rewards[d]g.rewardManager:
addRewardsByFixTb(h,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,h)local i=a:getChapterInfoById(c)if i
then i.box_reward_tag:addDecimal(2^(d-1))end if e then e()end darkGoldCopyData:updateRedState()end end function
sendGetStronghBox(a,b,c,d)if a:checkCanGetStronghBox(b,c)then g.network:sendMsg(g.netConst.CS_DARKGOLDCOPY_GET_STRONGH_REWARD
,function(e)a:onGetStronghBox(e,b,c,d)end,{c})end end _B(_M,"onGetStronghBox",6633)function checkCurStronghIsFinished(a,b,c)
local d=a:getChapterInfoById(b)if d then return d:checkStronghIsFinished(c)end end _B(_M,"checkStronghStarIsReach",3534)
function checkIsTheLastStrongh(a,b)local c=g.databaseManager.darkGoldCopyChapterReader:getLastStronghId()if c and c==b then
return true end end function addAttackTimes(a,b)darkGoldCopyData:addAttackTimes(b)end _B(_M,"reduceExecution",1256,
"getCopyExp",3859,"checkCanAttack",7144)function checkFormationId(a)local b=g.mainData.heroFormationData:getPrototypeMap()for
c,d in ipairs(g.mainData.userdata.currentConfig["darkGoldCopy_limitHeroId"])do if b[d]then return true end end g.alertSuspend
:showAlert(lang("translate_2318"))return false end _B(_M,"groupDrops",6168,"fightForceClose",780)function sendAttack(a,b,c,d)
if a:checkCanAttack(c)then if a:checkFormationId()then g.network:sendMsg(g.netConst.CS_DARKGOLDCOPY_ATTACK,function(e,f)a:
onAttack(e,b,c,d)end,{b,c})end end end function onAttack(a,b,c,d,e)if e then e()end fightProxy:clearData()fightProxy:
setFightData(b)local f=false local h=nil local i=nil local j=a:getChapterInfoById(c)f=j:checkStronghIsPass(d)if not f then
local k=g.mainData.userdata.level local l=g.mainData.userdata.vip local m=g.databaseManager.currentConfigReader:
getCopyDircetJumpVipLimit()if l>=m[3]or k>=m[2]then f=true i=m[1]-1 if i and i>0 then h=string.format(lang("translate_1185"),
g.util:getChineseByNum(i))else i=nil end else local n=g.databaseManager.currentConfigReader:getCopyJumpCondition()if l>=n[3]
or k>=n[2]then f=true i=n[1]-1 if i and i>0 then h=string.format(lang("translate_1186"),m[3],g.util:getChineseByNum(i))else i
=nil end else local o=g.databaseManager.currentConfigReader:getCopyShowJumpBtnLimit()if l>=o[3]and k>=o[2]then f=true i=o[1]-
1 h=string.format(lang("translate_1187"),n[2],n[3],g.util:getChineseByNum(n[1]))else f=false end end end end local p=g.
databaseManager.copyReader:getCopyInfoById(d)local q=p._fightInfo local r=p.attackControls local s={bgPic=q.pic,bgSound=q.
music,appearance_type=q.appearance_type,dialog=q.dialog,fightCondition=q.judge,hideFightEffect=not p.isStartFightMotion,
isJump=true,jumpRound=i,jumpConditionStr=h,showHero=q.fightShowHero,isShowBarrageBtn=true}fightProxy:setFightBaseData(s)
fightProxy:setFightOperateType(r)a.battleInfo=q a._is_first_fight=a:isFirstFightByStornghId(c,d)if g._autoDarkGoldCopyEnabled then local adh=require("core.AutoDungeonHelper")local simOk,simRep,simZip=adh.simulateBattleInPlace(fightProxy,b,s,r)g.moduleManager.close(g.panelNameConst.darkGoldCopyStronghAttackPanel)if simOk and simRep and simZip then a:sendPass(simZip,c,d)return end end g.battleManager:creatFight(g.fightConst.DARKGOLD_COPY,{id=d,chapter_id=c})end function sendPass(a,b,c,d)g.network:sendMsg(g.netConst.CS_DARKGOLDCOPY_PASS
,function(b)a:onSuccessPass(b,c,d)end,{c,d,b})end function onSuccessPass(a,b,c,d)local e=tonumber(b["battle_result"]or 0)
local f=tonumber(b["star_status"]or 0)if e==0 then if g._autoDarkGoldCopyEnabled then sendNotification("AUTO_DARKGOLDCOPY_SKIP_DONE",{success=false,chapterId=c,copyId=d})return end a:fightFailed()elseif e==1 then a._fight_is_success=true local h=a:
getChapterInfoById(c)if h then local i=h:checkIsPassed()local j=h:getStronghStarNumById(d)local k=false local l=h.star_num h:
changeStarNumByStrongh(d,f)local m=h.star_num if m>l then k=true end local n=h:checkIsPassed()local o=false if not i and n
then o=true end local p=g.databaseManager.copyReader:getCopyInfoById(d)a:reduceExecution(p.executionSpendSuccess)a:
addAttackTimes(1)local q=b["drop"]g.rewardManager:addRewardsByFixTb(g.util:parseDropsToTable(q),false)local r=a:getCopyExp(d)
if g._autoDarkGoldCopyEnabled then g.mainData.heroFormationData:addExp2MajorHero(r)if k then darkGoldCopyData:successAttackChapter(c)a:dealStarReward(h,d)end local uAuto=g.databaseManager.darkGoldCopyChapterReader:getCopyChapterInfoById(c)if o and uAuto and uAuto.first_pass_reward and#uAuto.first_pass_reward>0 then g.rewardManager:addRewardsByFixTb(uAuto.first_pass_reward,false)end local dropItems=a:groupDrops(b["drop"])if dropItems and#dropItems>0 and g.rewardListInfoManager then pcall(function()g.rewardListInfoManager:showInfo(dropItems)end)end sendNotification("AUTO_DARKGOLDCOPY_SKIP_DONE",{success=true,chapterId=c,copyId=d})return end local s=function()local c=CopyAccountDto:new()c.type=CopyAccountDto.TYPE_COPY_ELITE c.exp=r c.starNum=h:
getStronghStarNumById(d)c.backCb=function()g.moduleManager.backScene()if not i and n then end end c.drop,c.copper=a:
groupDrops(b["drop"])c.motionEndCb=function()g.mainData.heroFormationData:addExp2MajorHero(r)end g.moduleManager.open(g.
panelNameConst.copySuccessPanel,{dto=c})end local t=function()if k then darkGoldCopyData:successAttackChapter(c)a:
dealStarReward(h,d)g.moduleManager.open(g.panelNameConst.darkGoldCopyStarRewardPanel,{chapter_id=c,id=d,backCb=function()s()
end})else s()end end local u=g.databaseManager.darkGoldCopyChapterReader:getCopyChapterInfoById(c)if o and u.
first_pass_reward and#u.first_pass_reward>0 then local v={}v.data=u.first_pass_reward[1]v.cb=t v.chapter_id=c g.rewardManager
:addRewardsByFixTb(u.first_pass_reward,false)g.moduleManager.open(g.panelNameConst.darkGoldCopyPassRewardPanel,v)else t()end
end end end _B(_M,"dealStarReward",5585,"fightSuccess",1861,"fightFailed",4809,"breakSweep",105)function sendAttackSweep(a,b,
c,d,e,f)if a:checkCanAttack(c,d)then a._breakSweepCb=false g.network:sendMsg(g.netConst.CS_DARKGOLDCOPY_SWEEP,function(f)a:
sweepSuccess(f,b,c,d,e)end,{b,c,d,a._isMultipleNum},f)end end function sweepSuccess(a,b,c,d,e,f)local h=b[1]local function i(
)local b={}table.insert(b,h)if not a._breakSweepCb and f~=nil then f(b)end end local j=g.databaseManager.copyReader:
getCopyInfoById(d)a:reduceExecution(j.executionSpendSuccess*e)a:addAttackTimes(e)local k=true if(not g.moduleManager:
checkHasOpenPanel(g.panelNameConst.darkGoldCopySweepPanel))then k=false i()end local l=a:getCopyExp(d)g.mainData.
heroFormationData:addExp2MajorHero(l*e)g.rewardManager:addRewardsByFixTb(g.util:parseDropsToTable(h),false)if k then i()end
end _B(_M,"checkFightBackToCopyEndDialog",6989)end)_R("game/modules/darkGoldCopy/strongh/DarkGoldCopyStronghRoadSprite",
function(...)module(...,_SU"BaseUI",_PS)DarkGoldCopyStronghItem=_RM"darkGoldCopy.strongh.DarkGoldCopyStronghItem"
darkGoldCopyStronghProxy=_RM("darkGoldCopy.strongh.DarkGoldCopyStronghProxy"):ins()COPY_SWORD_ARMATURE_URL="copy/fubenjian"
_B(_M,"dispose",4048,"clearSceneArmature",5848,"clearAllPoints",4982,"ctor",6264)function refreshData(a,b)a:clearAllPoints()a
._chapterId=b local c=g.databaseManager.darkGoldCopyChapterReader:getCopyChapterInfoById(b)a:reloadSceneArmature()a._points={
}local d=darkGoldCopyStronghProxy:getAllShowStronghIds(a._chapterId)or{}local e=#d local f=0 local h=0 a._hasMotionShowItem=
false for i=1,e do local j=DarkGoldCopyStronghItem:new()a._pointContainer:addChild(j)local k=g.databaseManager.copyReader:
getCopyInfoById(d[i])local l=k.pos local m=l[2]+a._posYGap if l[1]>f then f=l[1]end if m>h then h=m end j:setPosition(ccp(l[1
],m))j:setData(d[i],a._chapterId)table.insert(a._points,j)end a._maxSize={f,h}end function reloadSceneArmature(a)local b=a.
_chapterId local c=g.databaseManager.darkGoldCopyChapterReader:getCopyChapterInfoById(b)local d=c.sceneEffect if#d%3~=0 then
Logger.showFatal(string.format("副本章节的effect填写不正确，数组长度应该是3的倍数，章节ID为:%d",a.
_chapterId))return end if a._lastEffects~=d then a:clearSceneArmature()a._lastEffects=d local e=1 local f=#d while f>e do a:
loadSceneArmature(d[e],d[e+1],d[e+2])e=e+3 end end end _B(_M,"loadSceneArmature",6715,"setBgHeightGap",563,"getMaxSize",61,
"changeHasMotionShowItem",109,"checkHasMotionItem",51,"_motion2ShowItem",36,"showLinkGuideHand",5175,"createInstance",239)end
)_R("game/modules/darkGoldCopy/strongh/DarkGoldCopyStronghScene",function(...)module(...,_SU"BaseScene",_PS)
DarkGoldCopyStronghRoadSprite=_RM"darkGoldCopy.strongh.DarkGoldCopyStronghRoadSprite"DarkGoldCopyStronghBgSprite=_RM
"darkGoldCopy.strongh.DarkGoldCopyStronghBgSprite"DarkGoldCopyStronghBoxesSprite=_RM
"darkGoldCopy.strongh.DarkGoldCopyStronghBoxesSprite"FormationUtil=_RM"heroFormation.FormationUtil"DarkGoldCopyStarInfo=_RM
"darkGoldCopy.star.DarkGoldCopyStarInfo"enDialogProxy=_RM("dialog.EnDialogProxy"):ins()UIEffectUtil=require"ui.UIEffectUtil"
darkGoldCopyData=g.mainData.darkGoldCopyData darkGoldCopyProxy=_RM("darkGoldCopy.DarkGoldCopyProxy"):ins()
darkGoldCopyStronghProxy=_RM("darkGoldCopy.strongh.DarkGoldCopyStronghProxy"):ins()baoxiangTX_A="common/baoxiangTX_A"
baoxiangTX="common/baoxiangTX"baoxiangTX_A_1="common/baoxiangTX_A_1"baoxiangTX_A_2="common/baoxiangTX_A_2"_B(_M,"dispose",
4687,"clear",6747,"removeRes",4434,"loadRes",5028,"addBindable",1080,"removeBindable",616,"ctor",5524)function enterShow(a)
local b=a._tb.copyChapterId darkGoldCopyStronghProxy:setChapterId(b)a._openCopyId=a._tb.copyId darkGoldCopyStronghProxy:
setStronghId(a._openCopyId)if darkGoldCopyStronghProxy:getStronghInfoByChapter(b)then a:dataReady()else
darkGoldCopyStronghProxy:checkDataAvialable(function()a:dataReady()end)end end function dataReady(a)a:sceneReady()local b=a.
_tb.copyChapterId local c=darkGoldCopyStronghProxy:getAllShowStronghIds(b)a:initLayout()a:addBindable()if a._openCopyId and a
._openCopyId==a._tb.copyId and not darkGoldCopyStronghProxy:isFirstFightByStornghId(b,a._openCopyId)then g.moduleManager.
open(g.panelNameConst.darkGoldCopyStronghAttackPanel,{chapter_id=b,copyId=a._openCopyId})end end function initLayout(a)a.
_panel=g.baseJsonUI:new"UI_darkGoldCopy_main"a:addWidget(a._panel)a._panel:addEvent(a:createTabEvent())a._panel:
addTouchBeginSoundMap(a:createTabSound())a._bgPanel=a._panel:getUIByName"Panel_bg"a.armaBg=a._panel:getUIByName"Panel_armaBg"
a._motionContainer=a._panel:getUIByName"ScrollView_Bg"a._nameLbl=a._panel:getUIByName"Label_name"a._formationTipLbl=a._panel:
getUIByName"Label_tag"a.btn_formation=a._panel:getUIByName"Button_formation"a._formationTipImg=a._panel:getUIByName
"Image_tag"a._lb_attack=a._panel:getUIByName"Label_attackNum"a._btn_last=a._panel:getUIByName"Button_last"a._btn_next=a.
_panel:getUIByName"Button_next"g.util.addLabelStroke(a._formationTipLbl,ccc3(00,00,00))a:addSubComp()a:initStarInfo()a:
initRedPoint()a:_initAutoCopyBtn()regNotification("AUTO_DARKGOLDCOPY_SKIP_DONE",a._onAutoCopySkipDone,a)a:normalBtnHandler()a:checkFormationStatus()end function initStarInfo(a)a._starInfo=DarkGoldCopyStarInfo:new()a
._starInfo:regInfo(a._panel)end _B(_M,"initRedPoint",1545)function addSubComp(a)a._bgSprite=DarkGoldCopyStronghBgSprite:new()
a._bgPanel:addChild(a._bgSprite)a._road=DarkGoldCopyStronghRoadSprite:new()a._road:setPositionY(-g.config.fixSize.height/2)a.
_bgPanel:addChild(a._road)a._boxes=DarkGoldCopyStronghBoxesSprite:new()a._boxes:setPositionY(-g.config.fixSize.height/2)a.
_bgPanel:addChild(a._boxes)end _B(_M,"jump2DesCopy",5494,"normalBtnHandler",4599)function refreshData(a,b)a._copyChapterDto=g
.databaseManager.darkGoldCopyChapterReader:getCopyChapterInfoById(b)a._nameLbl:setText(a._copyChapterDto.name)a._bgSprite:
resetData(b)a._bgHeightGap=a._bgSprite:getHeight()-768 a._road:setBgHeightGap(a._bgHeightGap)a._road:refreshData(b)a._road:
showLinkGuideHand(a._openCopyId)a._starInfo:resetData(a._copyChapterDto)a._boxes:setBgHeightGap(a._bgHeightGap)a._boxes:
resetData(b)a:updateNum()a:checkFormationStatus()local c=a._road:getMaxSize()local d=a._boxes:getMaxSize()local e=
darkGoldCopyStronghProxy:getAllShowStronghIds(b)local f=a._copyChapterDto.copyIds if#e==#f then a._motionContainer:
setInnerContainerSize(CCSize(a._bgSprite:getWidth(),a._bgSprite:getHeight()))else local h=a:_caleMaxNum(c[1]+250,d[1]+250,g.
config.visibleSize.width)if h>a._bgSprite:getWidth()then h=a._bgSprite:getWidth()end local i=a:_caleMaxNum(c[2]+400,d[2]+400,
g.config.visibleSize.height)if i>a._bgSprite:getHeight()then i=a._bgSprite:getHeight()end a._motionContainer:
setInnerContainerSize(CCSize(h,i))end if not darkGoldCopyStronghProxy:checkHasOpenedByChapterId(b)then
darkGoldCopyStronghProxy:saveOpenedCopyChapter(b)a._road:reloadSceneArmature()if a._copyChapterDto.firstDialogId and not g._autoDarkGoldCopyEnabled then
enDialogProxy:showDialog(a._copyChapterDto.firstDialogId)end end a:_refreshAutoCopyBtn()a:_scheduleAutoCopy(0.2)a:_playBgMusic()a:playBgEffectSound()end function updateNum(
a)local b=darkGoldCopyProxy:getLeftAttackTimes()a._lb_attack:setText(b)end _B(_M,"checkFormationStatus",7267,"creatRedPoint",
5972,"playBgEffectSound",4244,"_pauseEffect",1477,"_playBgMusic",157,"getBgMusicId",1582,"_caleMaxNum",4737,
"jumpToPercentBothDirection",2046,"getMotionContainerX",1218)function getRoadJumpPercent(a)local function b(b)local c,d=0,0
if b.pos[1]+200<g.config.visibleSize.width then c=0 else c=(b.pos[1]+200)/a._motionContainer:getInnerContainerSize().width*
100 if c>100 then c=100 end end if b.pos[2]+a._bgHeightGap+300<g.config.visibleSize.height then d=0 else d=(b.pos[2]+a.
_bgHeightGap-200)/(a._motionContainer:getInnerContainerSize().height-640)*100 if d>100 then d=100 end end d=100-d return c,d
end local c,d=0,0 if a._tb and(not a._tb.copyId)then local e=darkGoldCopyStronghProxy:getAllShowStronghIds(a._tb.
copyChapterId)if e and(#e>0)then a._tb.copyId=e[#e]end end if a._tb and a._tb.copyId then local f=g.databaseManager.
copyReader:getCopyInfoById(a._tb.copyId)if f.chapterId==a._tb.copyChapterId then return b(f)end else local h=
darkGoldCopyStronghProxy:getAllShowStronghIds(a._copyChapterDto.id)if h and(#h>0)then local i=h[#h]local j=g.databaseManager.
copyReader:getCopyInfoById(i)return b(j)end end local k=a._road:getMaxSize()[1]+200 if k<g.config.visibleSize.width then k=0
end c=k/a._motionContainer:getInnerContainerSize().width*100 k=a._road:getMaxSize()[2]+300 if k<g.config.visibleSize.height
then k=0 end d=k/a._motionContainer:getInnerContainerSize().height*100 d=100-d return c,d end function updateJumpButton(a)a.
_btn_last:stopAllActions()a._btn_next:stopAllActions()a._btn_last:setPosition(ccp(82,163))a._btn_next:setPosition(ccp(1029,
163))if not a._copyChapterDto then return nil end local b=a._copyChapterDto.preChapterId if b then a._btn_last:setVisible(
true)g.uiEffectUtil:playFloat(a._btn_last,ccp(-10,0),ccp(10,0),.5)else a._btn_last:setVisible(false)end local c=a.
_copyChapterDto.nextChapterId if c and darkGoldCopyProxy:checkChapterCanAttack(c)then a._btn_next:setVisible(true)g.
uiEffectUtil:playFloat(a._btn_next,ccp(-10,0),ccp(10,0),.5)else a._btn_next:setVisible(false)end end _B(_M,"backScene",1752,
"backBtnHandler",531,"formationHandler",1728)function nextChapterHandler(a)if not a._copyChapterDto then return nil end local
b=a._copyChapterDto.nextChapterId if b and darkGoldCopyProxy:checkChapterCanAttack(b)then a._tb={copyChapterId=b,backBtnCb=
function()end}local c=a._tb.copyChapterId darkGoldCopyStronghProxy:setChapterId(c)if darkGoldCopyStronghProxy:
getStronghInfoByChapter(c)then a:jump2DesCopy()else darkGoldCopyStronghProxy:checkDataAvialable(function()a:jump2DesCopy()end
)end end end function lastChapterHandler(a)if not a._copyChapterDto then return nil end local b=a._copyChapterDto.
preChapterId if b and darkGoldCopyProxy:checkChapterCanAttack(b)then a._tb={copyChapterId=b,backBtnCb=function()end}local c=a
._tb.copyChapterId darkGoldCopyStronghProxy:setChapterId(c)if darkGoldCopyStronghProxy:getStronghInfoByChapter(c)then a:
jump2DesCopy()else darkGoldCopyStronghProxy:checkDataAvialable(function()a:jump2DesCopy()end)end end end function _initAutoCopyBtn(a)if a._autoCopyBtn and not(tolua and tolua.isnull and tolua.isnull(a._autoCopyBtn))then a:_refreshAutoCopyBtn()return end local adh=require("core.AutoDungeonHelper")a._autoCopyBtn,a._autoCopyLbl,a._autoCopyRefreshFn=adh.createToggleButton(a._panel,{name="Button_autoCopy",x=368,y=598,width=148,height=32,zOrder=99,labelOn="Auto PB: BẬT",labelOff="Auto PB: TẮT",getState=function()return g._autoDarkGoldCopyEnabled==true end,onToggle=function(nv)g._autoDarkGoldCopyEnabled=nv a._autoCopyInFlight=false if nv then g.alertSuspend:showAlert("Đã BẬT Auto PB Ám Kim (Tự mở chương & đánh tiếp)")a:_scheduleAutoCopy(0.15)else g.alertSuspend:showAlert("Đã TẮT Auto PB Ám Kim")end end})end function _refreshAutoCopyBtn(a)if a._autoCopyRefreshFn then a._autoCopyRefreshFn()end end function _onAutoCopySkipDone(a,note)a._autoCopyInFlight=false if not a or(tolua and tolua.isnull and tolua.isnull(a))or not a._panel or(tolua and tolua.isnull and tolua.isnull(a._panel))then return end local d=note and note.data or{}if not d.success then g._autoDarkGoldCopyEnabled=false a:_refreshAutoCopyBtn()g.alertSuspend:showAlert("Auto PB Ám Kim dừng: Khiêu chiến thất bại!")return end if a._copyChapterDto then a:refreshData(a._copyChapterDto.id)a:updateJumpButton()end a:_scheduleAutoCopy(0.18)end function _scheduleAutoCopy(a,delay)if not g._autoDarkGoldCopyEnabled or a._autoCopyInFlight then return end if not a._panel or(tolua and tolua.isnull and tolua.isnull(a._panel))then return end if a._autoCopyScheduled then return end a._autoCopyScheduled=true g.util:performWithDelay(a._panel,function()a._autoCopyScheduled=false if not g._autoDarkGoldCopyEnabled or a._autoCopyInFlight then return end if not a._panel or(tolua and tolua.isnull and tolua.isnull(a._panel))then return end a:_runAutoCopyStep()end,delay or 0.22)end function _runAutoCopyStep(a)if not g._autoDarkGoldCopyEnabled or a._autoCopyInFlight or not a._copyChapterDto then return end local chapterId=a._copyChapterDto.id local boxIds=darkGoldCopyStronghProxy:getAllBoxByChapter(chapterId)or{}for _,bsid in ipairs(boxIds)do if darkGoldCopyStronghProxy:checkCanGetStronghBox(chapterId,bsid)and(not darkGoldCopyStronghProxy:getStronghBoxIsGot(chapterId,bsid))then a._autoCopyInFlight=true darkGoldCopyStronghProxy:sendGetStronghBox(chapterId,bsid,function()if a and not(tolua and tolua.isnull and tolua.isnull(a))then a._autoCopyInFlight=false g.moduleManager.close(g.panelNameConst.gainItemListInfoPanel)if a._boxes then a._boxes:resetData(chapterId)end a:_scheduleAutoCopy(0.15)end end)return end end for bIdx=1,3 do if darkGoldCopyStronghProxy:checkCanGetBoxByIndex(chapterId,bIdx)then a._autoCopyInFlight=true darkGoldCopyStronghProxy:sendGetBoxReward(chapterId,bIdx,function()if a and not(tolua and tolua.isnull and tolua.isnull(a))then a._autoCopyInFlight=false g.moduleManager.close(g.panelNameConst.gainItemListInfoPanel)if a._starInfo then a._starInfo:resetData(a._copyChapterDto)end a:_scheduleAutoCopy(0.15)end end)return end end local showIds=darkGoldCopyStronghProxy:getAllShowStronghIds(chapterId)or{}local targetSid=nil for _,sid in ipairs(showIds)do if(tonumber(darkGoldCopyStronghProxy:getStarNumByStronghId(chapterId,sid))or 0)==0 then targetSid=sid break end end if not targetSid then local nxt=a._copyChapterDto.nextChapterId if nxt and darkGoldCopyProxy:checkChapterCanAttack(nxt)then a._autoCopyInFlight=true a._tb={copyChapterId=nxt,backBtnCb=function()end}darkGoldCopyStronghProxy:setChapterId(nxt)local function onNextReady()if not a or(tolua and tolua.isnull and tolua.isnull(a))or not a._panel or(tolua and tolua.isnull and tolua.isnull(a._panel))then return end a._autoCopyInFlight=false a:jump2DesCopy()a:_scheduleAutoCopy(0.2)end if darkGoldCopyStronghProxy:getStronghInfoByChapter(nxt)then onNextReady()else darkGoldCopyStronghProxy:checkDataAvialable(onNextReady)end return end g._autoDarkGoldCopyEnabled=false a:_refreshAutoCopyBtn()local nxtRow=nxt and g.databaseManager.darkGoldCopyChapterReader:getRowById(nxt)or nil if nxtRow and nxtRow.level_require and nxtRow.level_require>(tonumber(g.mainData.userdata.level)or 0)then g.alertSuspend:showAlert(string.format("Auto PB Ám Kim dừng: Chương kế cần cấp %d!",nxtRow.level_require))else g.alertSuspend:showAlert("Auto PB Ám Kim: Đã hoàn thành toàn bộ chương hiện mở!")end return end if(tonumber(darkGoldCopyStronghProxy:getLeftAttackTimes())or 0)<=0 then g._autoDarkGoldCopyEnabled=false a:_refreshAutoCopyBtn()g.alertSuspend:showAlert("Auto PB Ám Kim dừng: Đã hết lượt khiêu chiến!")return end local cDto=g.databaseManager.copyReader:getCopyInfoById(targetSid)local needExec=(cDto and tonumber(cDto.executionSpendSuccess))or 10 if(tonumber(g.mainData.userdata.execution)or 0)<needExec then g._autoDarkGoldCopyEnabled=false a:_refreshAutoCopyBtn()g.alertSuspend:showAlert("Auto PB Ám Kim dừng: Hết thể lực!")return end if darkGoldCopyStronghProxy.checkFormationId and not darkGoldCopyStronghProxy:checkFormationId()then g._autoDarkGoldCopyEnabled=false a:_refreshAutoCopyBtn()return end if not darkGoldCopyStronghProxy:checkCanAttack(targetSid)then g._autoDarkGoldCopyEnabled=false a:_refreshAutoCopyBtn()return end a._autoCopyInFlight=true darkGoldCopyStronghProxy:setStronghId(targetSid)darkGoldCopyStronghProxy:sendAttack(chapterId,targetSid)end function clear(a)removeNotification("AUTO_DARKGOLDCOPY_SKIP_DONE",a)a._autoCopyInFlight=false g._autoDarkGoldCopyEnabled=false if a._starInfo then a._starInfo:dispose()end a._starInfo=nil if a._bgSprite~=nil then a._bgSprite:dispose()end a._bgSprite=nil if a._boxes~=nil then a._boxes:dispose()end a._boxes=nil if a._panel and a._panel:getParent()then a._panel:removeFromParentAndCleanup(true)end a._panel=nil super.clear(a)end function
createTabEvent(a)local b={}b.Button_back=function(...)g._autoDarkGoldCopyEnabled=false a._autoCopyInFlight=false a:backBtnHandler()end b.Button_formation=function()a:formationHandler()
end b.Button_next=function()a:nextChapterHandler()end b.Button_last=function()a:lastChapterHandler()end b.Button_add=function
()darkGoldCopyProxy:openQuickBuyPanel()end return b end _B(_M,"createTabSound",5385)end)_R(
"game/modules/darkGoldCopy/struct/DarkGoldCopyChapterDto",function(...)module(...,seeall("lib.Class"),_PS)function ctor(a,...
)super.ctor(a,...)a.id=nil a.name=nil a.chapterName=nil a.description=nil a.icon=nil a.background_pic=nil a.background_music=
nil a.background_EffectSound=nil a.level_limit=nil a.copyIds=nil a.rewards=nil a.scores=nil a.copyType=nil a.nextChapterId=
nil a.preChapterId=nil a.copyIdsIndex=nil a.openChapters=nil a.requireChapters=nil a.isShow=nil a.firstDialogId=nil a.
openFuncNamePic=nil a.dropItems=nil a.hasTransferEffect=nil a.transferEffects=nil a.transferDialogId=nil a.
beforeTransferEffects=nil end function parseDB2Dto(a,b)if b==nil then return end a.id=b.id a.name=b.name a.chapterName=b.
chapter a.description=b.description a.icon=b.icon a.iconOffset=b.icon_offset a.isShow=b.is_show a.firstDialogId=b.
copy_first_dialog_id a.nameWordImage=b.image_name_word local c=g.databaseManager.copyBgReader:getAllIds()local d=false for e,
f in ipairs(c)do if a.id==f then d=true break end end if d then a.background_pic=g.databaseManager.copyBgReader:getRowById(a.
id).bg else a.background_pic="sceneBg1.jpg"end a.background_music=b.background_music a.background_EffectSound=b.
background_sound a.level_limit=b.level_require a.nextChapterId=b.next_copy a.preChapterId=b.pre_copy a.openChapters=b.
open_copy_id a.requireChapters=b.require_copy_id or{}a.sceneEffect=b.effect or{}a.hasTransferEffect=b.if_effect or 0 a.
transferEffects=b.transEffect a.transferDialogId=b.trans_dialoggroup or 0 a.beforeTransferEffects=b.trans_backEffect a.
copyIds={}local h=1 while true do local i=b["strongh_"..h]if i==nil then break end table.insert(a.copyIds,i)h=h+1 end if#a.
copyIds~=b.strongh_number then Logger.showFatal(string.format("副本章节的据点数量填写不匹配，章节ID为:%d",a
.id))end a.copyIdsIndex={}for j=1,999 do local k=b["strongh_"..j]if k~=nil and k~=0 and k~=""then a.copyIdsIndex[k]=j else
break end end a.rewards={}if b.reward_1~=nil and#b.reward_1>0 then table.insert(a.rewards,b.reward_1)if b.reward_2~=nil and#b
.reward_2>0 then table.insert(a.rewards,b.reward_2)if b.reward_3~=nil and#b.reward_3>0 then table.insert(a.rewards,b.reward_3
)end end end a.scores=b.score_require or{}if#a.rewards~=#a.scores then Logger.showFatal(string.format(
"副本章节的奖励数量填写不匹配，字段名称为score_require和reward_x，章节ID为:%d",a.id))end end _B(_M,
"getBoxNum",194,"getMaxStarNum",881,"getProgressMaxStarNum",881,"getRewardByBoxIndex",762,"getScoreByBoxIndex",763)end)_R(
"game/modules/darkGoldCopy/struct/DarkGoldCopyChapterInfoDto",function(...)module(...,seeall("lib.Class"),_PS)BitArray=
require("lib.BitArray")_B(_M,"ctor",4417)function setData(a,b,c)if b then local d={}local e=g.databaseManager.
darkGoldCopyChapterReader:getCopyChapterInfoById(b)a.map_strongh_ids=e.copyIds a.chapter_id=b a.is_pass=false a.box_num=#e.
scores a.box_reward_tag=BitArray:new()a.star_num=0 local f=0 if c then a.star_num=c.star or 0 f=c.prize or 0 if c.is_pass and
c.is_pass==1 then a.is_pass=true end end a.box_reward_tag:setDecimal2BitArray(f)end end _B(_M,"setStronghInfo",6986,
"getStronghInfo",96,"checkIsPassed",89)function checkIsFinished(a)if a:checkIsPassed()then local b=g.databaseManager.
darkGoldCopyChapterReader:getCopyChapterInfoById(a.chapter_id)local c=b:getMaxStarNum()if a.star_num>=c then return true end
end end function checkHasBoxReward(a)local b=g.databaseManager.darkGoldCopyChapterReader:getRowById(a.chapter_id)local c=b[
"score_require"]for d,e in pairs(c)do local f=a.box_reward_tag:getBitValueByIndex(d)if a.star_num>=e and f==0 then return
true end end end function checkCanGetBoxByIndex(a,b)local c=g.databaseManager.darkGoldCopyChapterReader:getRowById(a.
chapter_id)local d=c["score_require"]if b<=a.box_num then local e=d[b]local f=a.box_reward_tag:getBitValueByIndex(b)if f==0
and a.star_num>=e then return true end end end _B(_M,"getAllShowStronghIds",7213,"getStronghStarNumById",6349,
"checkStronghIsFinished",4565,"checkStronghStarIsReach",4584,"checkStronghIsPass",3400,"retsetStarNum",6383,"calculateIsPass"
,6452,"changeStarNumByStrongh",6536,"getStronghStarChangeIndex",6533,"checkCanGetStronghBox",4721,"getStronghBoxIsGot",3254,
"setStronghBoxIsGot",2882)end)_R("game/modules/darkGoldCopy/sweep/DarkGoldCopySweepItem",function(...)module(...,_SU
"BaseListViewCell",_PS)darkGoldCopyStronghProxy=_RM("darkGoldCopy.strongh.DarkGoldCopyStronghProxy"):ins()
ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"DropItemCell_sweep=_RM"copy.common.DropItemCell_sweep"_B(
_M,"dispose",2942,"ctor",7115,"getCopyId",269,"getDropsReward",767,"setData",8016,"showMotion",558,"clearData",2337)end)_R(
"game/modules/darkGoldCopy/sweep/DarkGoldCopySweepItemTotal",function(...)module(...,_SU"BaseListViewCell",_PS)
darkGoldCopyStronghProxy=_RM("darkGoldCopy.strongh.DarkGoldCopyStronghProxy"):ins()ListViewWithBaseCellAdapter=require
"ui.ListViewWithBaseCellAdapter"DropItemCell_sweep=_RM"copy.common.DropItemCell_sweep"_B(_M,"dispose",2942,"ctor",7282,
"getCopyId",269,"getDropsReward",767,"setData",7807,"showMotion",558,"clearData",2337)end)_R(
"game/modules/darkGoldCopy/sweep/DarkGoldCopySweepPanel",function()return function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"DarkGoldCopySweepItem=_RM
"darkGoldCopy.sweep.DarkGoldCopySweepItem"DarkGoldCopySweepItemTotal=_RM"darkGoldCopy.sweep.DarkGoldCopySweepItemTotal"
darkGoldCopyStronghProxy=_RM("darkGoldCopy.strongh.DarkGoldCopyStronghProxy"):ins()TX_URL1="copy/saodangtubiaoTX"
wupinhuode_huodejiangli_down1="gainItem/wupinhuode_huodejiangli_down1"TemplateItem=_RS"item.TemplateItem"function clear(a)g.
assetManager:removeRes(TX_URL1)g.assetManager:removeRes(wupinhuode_huodejiangli_down1)g.mainData.userdata:unbindSetter(
"level",a)a:removeNoter()darkGoldCopyStronghProxy:breakSweep()a:clearTimer()if a._list_adapter then a._list_adapter:dispose()
end a._list_adapter=nil a._panel=nil super.clear(a)end _B(_M,"clearTimer",5851,"addNoter",1442,"removeNoter",846,"ctor",6973,
"showFinished",1032,"initLayout",7493,"initDropItems",2705)function initListView(a)a._list_adapter=
ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(a._panel:getUIByName"ListView_saoDang",DarkGoldCopySweepItem,150,3)a.
_list_adapter:regCellCreater(a.createListViewCell,a)a._list_adapter:setBoundariesGap(0,50)a:addHistoryData(a._data)a._dataLen
=#a._data a._list_adapter:resetData(a._data)end _B(_M,"levelChange",110,"lvupPanelClose",787,"addData",5659,"updateDropItems"
,2,"startSweepingLblAction",6924,"recircleTimer",5994)function reSweep(a)a:clearTimer()if a._pauseSweep or a._isComplete then
return end local b=tonumber(darkGoldCopyStronghProxy:getLeftAttackTimes())or 0 if b<1 or(a._needAddNum or 0)<1 then a:
sweepEnd()return end local c=g.databaseManager.currentConfigReader:getSweepItemId()if c then local d=g.mainData.bagData:
getNumByTempId(c)if d<1 then g.alertSuspend:showAlert(lang"shen_113")a:sweepEnd()return end end if darkGoldCopyStronghProxy.
checkCanAttack and not darkGoldCopyStronghProxy:checkCanAttack(a._copyId,1)then a:sweepEnd()return end local e=false if g and
g.timerManager then a._sweepWatchdogTimerId=g.timerManager:addTimer(3.0,function()if e then return end e=true a:clearTimer()
if not a._isComplete and a.sweepEnd then a:sweepEnd()end end,nil,1)end local function f(b)if e then return end e=true a:
clearTimer()if not a.addHistoryData then return end if type(b)=="table"and b[1]then a:addHistoryData(b)a:addData(b[1])a:
updateDropItems()else a:sweepEnd()return end a._needAddNum=(a._needAddNum or 1)-1 a:recircleTimer()end if
darkGoldCopyStronghProxy:sendAttackSweep(a._chapter_id,a._copyId,1,f,true)==false then e=true a:clearTimer()a:sweepEnd()end
end _B(_M,"sweepEnd",5499,"overlapTotalRewards",7925)function createListViewCell(a,b,c)local d=1 local e=
DarkGoldCopySweepItem if c.isTotal then e=DarkGoldCopySweepItemTotal d=2 end local f=a._list_adapter:
getCellByCellTypeFromPool("CopySweepCellType_"..d)if f~=nil then a:checkCellMotion(b,f)return f end f=e:new()f:setCellType(
"CopySweepCellType_"..d)a:checkCellMotion(b,f)return f end _B(_M,"checkCellMotion",948,"completeHandler",2735,
"createTabEvent",2592,"createTabSound",1821)function getName(a)return g.panelNameConst.darkGoldCopySweepPanel end if not
_patchedRecheck5SubCopySweepV1 then _patchedRecheck5SubCopySweepV1=true local i=ctor function ctor(a,b,c)c=type(c)=="table"
and c or{}c.data=type(c.data)=="table"and c.data or{}return i(a,b,c)end function addHistoryData(a,b)a._totalData=a._totalData
or{}for c,d in ipairs(type(b)=="table"and b or{})do a._totalData[#a._totalData+1]=d end end if initDropItems and
HeroLegendCopySweepItem then function initDropItems(a)local b=a._panel:getUIByName"Panel_location1"local c=a._panel:
getUIByName"Panel_location2"a._dto=(a._copyId and g.databaseManager.copyReader:getCopyInfoById(a._copyId))or nil local d=(a.
_dto and type(a._dto.heroOrEquipDrop)=="table")and a._dto.heroOrEquipDrop or{}local e=#d if b then b:setVisible(e>0)end if c
then c:setVisible(e>1)end if e==1 and b and c then b:setPositionY((b:getPositionY()+c:getPositionY())/2)end for f,h in
ipairs(d)do local i={g.priceTypeConst.ITEM,h,0}local j=g.priceIconFactory:createIconByTable(i,g.priceTypeConst.TYPE_6,false,g
.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)local k=a._panel:getUIByName(string.format(
"Panel_item%d",f))if k and j then k:addChild(j)end end end end end end end,true)
