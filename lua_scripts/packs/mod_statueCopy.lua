local _P=require("packs.init")local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P
.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru _R("game/modules/statueCopy/StatueCopyProxy",function(...)module(...,_SC
"BaseProxy",_PS)_B(_M,"ins",951)function essentialData(a)return{g.mainData.statueCopyData}end function getChapterIds(a)local
b=g.databaseManager.statueCopyReader:getAllIds()local c={}if not b then return c end for d,e in ipairs(b)do local f=g.
databaseManager.statueCopyReader:getRowById(e)table.insert(c,f)end return c end function getShowChapterData(a)local b=g.
databaseManager.statueCopyReader:getAllIds()local c=3 local d={}local e=nil local f=nil for h,i in ipairs(b)do if a:
checkChapterCanAttack(i)then local j=g.databaseManager.statueCopyReader:getCopyChapterInfoById(i)f=j["nextChapterId"]e=i
table.insert(d,j)else break end end local k=3 while(k>0 and f)do local l=g.databaseManager.statueCopyReader:
getCopyChapterInfoById(f)table.insert(d,l)k=k-1 f=l["nextChapterId"]end return d end _B(_M,"getLeftAttackTimes",914)function
getOpenTips(a,b)local c=g.databaseManager.statueCopyReader:getRowById(b)local d=g.databaseManager.statueCopyReader:
getRowById(c.require_copy_id[1])return d.chapter end _B(_M,"getChapterInfoById",1375,"getStronghInfoByChapter",1376,
"getChapterStarNum",2872)function checkHasBoxReward(a,b)return g.mainData.statueCopyData:checkHasBoxReward(b)end _B(_M,
"checkCanGetBoxByIndex",2054)function checkChapterCanAttack(a,b)local c=g.databaseManager.statueCopyReader:getRowById(b)local
d=c["require_copy_id"]local e=c["level_require"]or 0 if g.mainData.userdata.level>=e then if(not d or#d<=0)then return true
else for f,h in pairs(d)do local i=g.databaseManager.statueCopyReader:getCopyChapterInfoById(h)local j=i:
getProgressMaxStarNum()or 0 local k=a:getChapterStarNum(h)or 0 if(not g.mainData.statueCopyData:checkChapterIsPassed(h))or(k<
j)then return false end end return true end end end _B(_M,"checkStronghCanAttack",7371,"checkChapterDataReadyByCopyId",4233)
function checkChapterDataReady(a,b,c,d)local e=function()if c then c(d)end end if not a:checkChapterCanAttack(b)then e()
return end if g.mainData.statueCopyData:getStronghInfoByChapter(b)then e()return end g.network:sendMsg(g.netConst.
CS_STATUECOPY_GETCOPY,function(a)g.mainData.statueCopyData:setStronghInfoByChapter(b,a["va_copy"])e(c,d)end,{b})end function
buyAttackTimes(a,b,c)g.network:sendMsg(g.netConst.CS_STATUECOPY_BUY_ATTACK_TIMES,function(d)a:onBuyAttackTimes(d,b,c)end,{b})
end function onBuyAttackTimes(a,b,c,d)if b=="ok"then g.mainData.statueCopyData.buy_num=g.mainData.statueCopyData.buy_num+c g.
mainData.statueCopyData.left_num=g.mainData.statueCopyData.left_num+c g.mainData.userdata:delGoldRecharge(d)g.alertSuspend:
showAlert(lang("qw_33"))AudioEngine.playEffectByID(g.soundConst.SOUND_BUY_SUCCESS)g.moduleManager.close(g.panelNameConst.
commonQuickBuyPanel)end end function buyAttackTimes_Assistant(a,b,c,d)g.network:sendMsg(g.netConst.
CS_STATUECOPY_BUY_ATTACK_TIMES,function(e)a:onBuyAttackTimes_Assistant(e,b,c,d)end,{b})end function
onBuyAttackTimes_Assistant(a,b,c,d,e)if b=="ok"then sendNotification(g.noteConst.NOTE_GAME_ASSISTANT_RESET_COST_LY)g.mainData
.statueCopyData.buy_num=g.mainData.statueCopyData.buy_num+c g.mainData.statueCopyData.left_num=g.mainData.statueCopyData.
left_num+c g.mainData.userdata:delGoldRecharge(d)g.alertSuspend:showAlert(lang("qw_33"))AudioEngine.playEffectByID(g.
soundConst.SOUND_BUY_SUCCESS)g.moduleManager.close(g.panelNameConst.commonQuickBuyPanel)end if e then e()end end function
openQuickBuyPanel(a)local b=g.databaseManager.vipReader local c=g.mainData.userdata.vip local d=b:getValueByVipAndKey(c,
"statueCopy_times_buy_max")local e=b:getMaxVipLevel()local f=d-g.mainData.statueCopyData.buy_num if f<=0 then if c<e then
local h={cancelCb=nil,sureCb=function()g.moduleManager.open(g.panelNameConst.vipPanel)end,tip1=lang("translate_2075"),tip2=
lang("translate_2076"),cancelBtnText=lang("ui_560"),sureBtnText=lang("ui_1880")}g.moduleManager.open(g.panelNameConst.
vipNotEnoughPanel,h)else g.alertSuspend:showAlert(lang("translate_2077"))end else local i={}local j=g.mainData.userdata.
currentConfig.statueCopy_limitNum-a:getLeftAttackTimes()if j>0 then if j>f then j=f end i.maxTimes=j i.getCostHandler=
function(a)local b=g.mainData.userdata.currentConfig.statueCopy_buyCost local c=g.mainData.statueCopyData.buy_num local d=0
for e=1,a do d=d+g.util.getYByX(b,c+e)[2]end return d end i.confirmHandler=function(b,c)a:buyAttackTimes(b,c)end g.
moduleManager.open(g.panelNameConst.commonQuickBuyPanel,i)else g.alertSuspend:showAlert(lang("translate_2078"))end end end
function getCanBuyTimes(a)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_154)then return 0 end local b
=g.databaseManager.vipReader local c=g.mainData.userdata.vip local d=b:getValueByVipAndKey(c,"statueCopy_times_buy_max")local
e=d-g.mainData.statueCopyData.buy_num return e end function getCostByTimes(a,b)local c=g.mainData.userdata.currentConfig.
statueCopy_buyCost local d=g.mainData.statueCopyData.buy_num local e=0 for f=1,b do e=e+g.util.getYByX(c,d+f)[2]end return e
end function checkCanSweepByAssistant(a,b)local c=g.databaseManager.statueCopyReader:getNotRequiredChapter()[1]a:
checkChapterDataReady(c,function()local d=a:getStronghInfoByChapter(c)or{}for e,f in pairs(d)do if f.get_reward._bitString==
"111"then return b()end end end)end end)_R("game/modules/statueCopy/StatueCopyScene",function(...)module(...,_SU"BaseScene",
_PS)StatueCopySelectSprite=_RM"statueCopy.mapCompnent.StatueCopySelectSprite"StatueCopyProxy=_RM"statueCopy.StatueCopyProxy"
LINE_ARMATURE_1="copy/fbdituzoulu_1"LINE_ARMATURE_2="copy/fbdituzoulu_2"LINE_ARMATURE_3="copy/fbdituzoulu_3"LINE_ARMATURE_4=
"copy/fbdituzoulu_4"LINE_ARMATURE_5="copy/fbdituzoulu_5"POINT_ARMATURE="copy/fbchengzhentubiao_xing"CHAPTER_ARMATURE_1=
"copy/fubenjianzhu_huangjinjun"CHAPTER_ARMATURE_2="copy/fubenjianzhu_hulaoguan"CHAPTER_ARMATURE_3=
"copy/fubenjianzhu_huoshaoluoyang"CHAPTER_ARMATURE_4="copy/fubenjianzhu_shuiyanxiapi"CHAPTER_ARMATURE_5=
"copy/fubenjianzhu_sunjianzhisi"CHAPTER_ARMATURE_6="copy/fubenjianzhu_taoyuancun"CHAPTER_ARMATURE_7=
"copy/fubenjianzhu_yuanshuchengdi"CHAPTER_TX_PATH="copy/"CHAPTER_FRESHER_REWARD_UP_TX="fubensuipianTX_1"
CHAPTER_FRESHER_REWARD_DOWN_TX="fubensuipianTX_2"COPY_SWORD_ARMATURE_URL="copy/fubenjian"UIEffectUtil=_RU"UIEffectUtil"
function getName(a)return g.sceneNameConst.statueCopyScene end _B(_M,"dispose",5791,"removeRes",7652,"loadRes",7651,
"addBindable",1715,"removeBindable",1095)function ctor(a)super.ctor(a)a._proxy=StatueCopyProxy:ins()g.assetManager:
addSpriteFrameByName("UI_cuplicate")a._normalSp=nil a._selectSpContainer=nil a:loadRes()a:addBindable()a:initlayout()a:
updateNum()a:sceneReady()a._bgSound=AudioEngine.playEffectByID(100)end function initlayout(a)a._panel=g.baseJsonUI:new(
"UI_statueCopy_choose")a:addWidget(a._panel)a._panel:addEvent(a:createEventTab())a._panel:addTouchBeginSoundMap(a:
createSoundTab())a._selectSpContainer=a._panel:getUIByName("Panel_bg")a._btnBack=a._panel:getUIByName("Button_back")a.
attackNumLab=a._panel:getUIByName("Label_attackNum")UIEffectUtil:playArmature("BG_lianyufubenTX_2",nil,ccp(568,320),1,a.
_selectSpContainer,3)a:initNormalSelectSp({type=2})a:_initMapAutoCopyBtn()end function _findBestAutoChapter(a)local allIds=g.databaseManager.statueCopyReader:getAllIds()or{}local best=allIds[1]for _,chid in ipairs(allIds)do if a._proxy:checkChapterCanAttack(chid)then best=chid if(not g.mainData.statueCopyData:checkChapterIsPassed(chid))or a._proxy:checkHasBoxReward(chid)then break end else break end end return best end function _initMapAutoCopyBtn(a)local adh=require("core.AutoDungeonHelper")a._mapAutoBtn,a._mapAutoLbl,a._refreshMapAutoBtn=adh.createToggleButton(a._panel,{name="Button_autoCopyMap",x=430,y=598,width=156,height=34,zOrder=120,labelOn="Auto PB: BẬT",labelOff="Auto PB: TẮT",getState=function()return g._autoStatueCopyEnabled==true end,onToggle=function(nv)g._autoStatueCopyEnabled=nv if nv then local chid=a:_findBestAutoChapter()g.alertSuspend:showAlert("Đã BẬT Auto PB Thần Tượng — Tự mở chương & đánh tiếp!")g.moduleManager.open(g.sceneNameConst.statueCopyStronghScene,{copyChapterId=chid,backBtnCb=function()end},true)else g.alertSuspend:showAlert("Đã TẮT Auto PB Thần Tượng")end end})end  function updateNum(a)local b=a._proxy:getLeftAttackTimes()a.
attackNumLab:setText(b)end function initNormalSelectSp(a,b)if not a._normalSp then a._normalSp=StatueCopySelectSprite:new()a.
_selectSpContainer:addChild(a._normalSp)end a._normalSp:setData(b)end _B(_M,"backScene",3565)function createEventTab(a)local
b={}b["Button_back"]=function()g.moduleManager.backScene()end b["Button_shuoming"]=function()g.moduleManager.open(g.
panelNameConst.introductionPanel,61)end b["Button_add"]=function()a._proxy:openQuickBuyPanel()end return b end _B(_M,
"createSoundTab",4369)end)_R("game/modules/statueCopy/mapCompnent/StatueCopySelectListItem",function(...)module(...,_SU
"BaseListViewCell",_PS)StatueCopyProxy=_RM"statueCopy.StatueCopyProxy"CopyConsts=_RM"copy.CopyConsts"GuideFrameHandUI=_RM
"guide.GuideFrameHandUI"CCP_MAP={ccp(170,182+64),ccp(184,333+64),ccp(187,183+64),ccp(192,297+64),ccp(170,153+64)}ARMATURE_MAP
={}_B(_M,"dispose",1668,"clearSwordArmature",3317,"clearBuildingArmature",3314)function ctor(a)super.ctor(a)a._proxy=
StatueCopyProxy:ins()a._container=Layout:create()a:addChild(a._container)a._layout=g.baseJsonUI:new(
"UI_darkGoldCopy_chooseItem")a._container:addChild(a._layout)a._chapterLbl=a._layout:getUIByName("Label_chapter")a.
_chapterBgImg=a._layout:getUIByName("Image_chapterBg")a._starLbl=a._layout:getUIByName("Label_star")a._buildingPanel=a.
_layout:getUIByName("Panel_building")a._starImg=a._layout:getUIByName("Image_star")a._starBgImg=a._layout:getUIByName(
"Image_starBg")a._completeImg=a._layout:getUIByName("Image_complete")a._hasBoxImg=a._layout:getUIByName("Image_prompt")a.
_conditionLbl=a._layout:getUIByName("Label_condition")a._conditionBgImg=a._layout:getUIByName("Image_condition")a.
_openFuncPanel=a._layout:getUIByName("Panel_function")a._openFuncNameImg=a._layout:getUIByName("Image_functionName")a.
_jibanImg=a._layout:getUIByName("Image_jiban")g.util.addLabelStroke(a._conditionLbl)a._buildingImg=ImageView:create()a.
_buildingPanel:addChild(a._buildingImg)a._buildingImg:setAnchorPoint(ccp(0,0))a:addEvents()a:runHasBoxImgMotion()end _B(_M,
"runHasBoxImgMotion",6443)function setData(a,b,c)super.setData(a,b,c)local d=c%(#CCP_MAP)if d==0 then d=5 end a._container:
setPosition(CCP_MAP[d])local e=tonumber(b:getData().id)a._chapterId=e a._chapterDto=g.databaseManager.statueCopyReader:
getCopyChapterInfoById(e)a._chapterLbl:setText(a._chapterDto.chapterName)a._chapterBgImg:setSize(CCSize(a._chapterLbl:
getSize().width+20,a._chapterBgImg:getSize().height))local f=a._chapterDto.iconOffset local h=ccp(f[1]or 0,f[2]or 0)a.
_buildingImg:setPosition(h)a._buildingImg:loadTexture(string.format("%scopyBuilding/%s.png",g.resPathConst.GameImage,a.
_chapterDto.icon))a._isLast=b:getData().isLast a:updateChapter()a:updateJiBanLayer()end function updateChapter(a,b)a.
_openFuncPanel:setVisible(false)a._chapterBgImg:setVisible(true)local c=a._chapterDto.id if b then g.util:shader(a._container
,1,true)if a._buildingArmature then a._buildingArmature:setVisible(false)end else g.util:shader(a._container,0,true)if a.
_buildingArmature then a._buildingArmature:setVisible(true)end end local d=a._chapterDto:getProgressMaxStarNum()or 0 local e=
a._proxy:getChapterStarNum(c)or 0 a._starLbl:setText(string.format("%d/%d",e,d))a._completeImg:setVisible(d==e)a:checkHasBox(
)a:clearBuildingArmature()a._lastArmatureName=nil local f=a._proxy:checkChapterCanAttack(c)if f then a._conditionLbl:setText(
"")a._conditionBgImg:setVisible(false)g.util:shader(a,0,true)if g.mainData.statueCopyData:checkChapterIsPassed(c)then a:
clearSwordArmature()else a:addSwordArmature()end if a._chapterDto.icon then a:initBuildingArmature(g.util:split(a._chapterDto
.icon,"_")[2])end else a._conditionLbl:setText(string.format(lang("translate_2074"),a._proxy:getOpenTips(c)))a.
_conditionBgImg:setVisible(true)g.util:shader(a,1,true)a:clearSwordArmature()end a._buildingImg:setTouchEnabled(f)a.
_starBgImg:setVisible(f)end _B(_M,"updateJiBanLayer",603,"checkItemStatus",5130)function checkHasBox(a)local b=a._chapterId
local c=false if a._proxy:checkHasBoxReward(b)then c=true end a._hasBoxImg:setVisible(c)end _B(_M,"addSwordArmature",4078,
"createSwordArmature",3994,"initBuildingArmature",7304)function openChapter(a)if a._proxy:checkChapterCanAttack(a._chapterId,
true)then local b={copyChapterId=a._chapterId,backBtnCb=function()end}g.moduleManager.open(g.sceneNameConst.
statueCopyStronghScene,b,true)end end function addEvents(a)local function b(b,c)if c==TOUCH_EVENT_BEGAN then if a._proxy:
checkChapterCanAttack(a._chapterId)then local d=g.soundConst.SOUND_CLICK_BUILD if d then AudioEngine.playEffectByID(d)end a.
_buildingImg:setScale(1.1)end elseif c==TOUCH_EVENT_ENDED then a:openChapter()if a._buildingImg then a._buildingImg:setScale(
1)end else if a._buildingImg then a._buildingImg:setScale(1)end end end a._buildingImg:addTouchEventListener(b)end end)_A(
"game/modules/statueCopy/mapCompnent/StatueCopySelectListItem_bg",
"game/modules/actMonsterNian/actMonsterNianSelectPanel/ActMonsterNianSelectListItem_bg")_R(
"game/modules/statueCopy/mapCompnent/StatueCopySelectListItem_line",function(...)module(...,_SU"BaseListViewCell",_PS)
StatueCopyProxy=_RM"statueCopy.StatueCopyProxy"CCP_MAP={ccp(170+75,182+20),ccp(184+70,333-30),ccp(187+75,183+51),ccp(192+75,
297-70),ccp(170+55,153+10)}_B(_M,"dispose",793)function ctor(a)super.ctor(a)a._proxy=StatueCopyProxy:ins()a._roadImg=
ImageView:create()a._roadImg:setAnchorPoint(ccp(0,0))a:addChild(a._roadImg)end function setData(a,b,c)super.setData(a,b,c)a:
clearOpenMotion()local d=tonumber(b:getData().id)a._chapterId=d local e=c%5 if e==0 then e=5 end if a._lineType~=e then a.
_lineType=e a._roadImg:setPosition(CCP_MAP[e])a._roadImg:loadTexture(string.format("%scopyRoad/road_%d.png",g.resPathConst.
GameImage,e))end a._isLast=b:getData().isLast a._roadImg:setVisible(not a._isLast)if not a._isLast then a._chapterDto=g.
databaseManager.statueCopyReader:getCopyChapterInfoById(d)local f=a._chapterDto.nextChapterId if f then local h=a._proxy:
checkChapterCanAttack(f)if not h then g.util:shader(a._roadImg,1,true)else g.util:shader(a._roadImg,0,true)end end end end
_B(_M,"playOpenMotion",7214,"clearOpenMotion",3984)end)_R("game/modules/statueCopy/mapCompnent/StatueCopySelectSprite",
function(...)module(...,_SU"BaseUI",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"StatueCopyProxy=_RM
"statueCopy.StatueCopyProxy"ListViewUnfixedWidthDto=_RS"ListViewUnfixedWidthDto"StatueCopySelectListItem=_RM
"statueCopy.mapCompnent.StatueCopySelectListItem"StatueCopySelectListItem_bg=_RM
"statueCopy.mapCompnent.StatueCopySelectListItem_bg"StatueCopySelectListItem_line=_RM
"statueCopy.mapCompnent.StatueCopySelectListItem_line"_B(_M,"createInstance",239,"dispose",5736)function ctor(a)super.ctor(a)
a.proxy=StatueCopyProxy:ins()a:initlayout()end function initlayout(a)a._layout=g.baseJsonUI:new("UI_cuplicate_chooseBg")a:
addChild(a._layout)a._listView_bg=ListViewWithBaseCellAdapter:new()a._listView_bg:regUI(a._layout:getUIByName("ListView_bg"),
StatueCopySelectListItem_bg,341)a._listView_line=ListViewWithBaseCellAdapter:new()a._listView_line:regUI(a._layout:
getUIByName("ListView_line"),StatueCopySelectListItem_line,341)a._listView=ListViewWithBaseCellAdapter:new()a._listView:
regUI(a._layout:getUIByName("ListView_cell"),StatueCopySelectListItem,341)a._listView:regScorllViewEventCb(a.scrollHandler,a)
end _B(_M,"setData",7609)function cellLineCreator(a,b,c)local d="StatueCopySelectListItem_line"..(b%5)local e=a.
_listView_line:getCellByCellTypeFromPool(d)if e~=nil then return e end e=StatueCopySelectListItem_line:new()e:setCellType(d)
return e end function cellBgCreator(a,b,c)local d="StatueCopySelectListItem_bg"..(b%5)local e=a._listView_bg:
getCellByCellTypeFromPool(d)if e~=nil then return e end e=StatueCopySelectListItem_bg:new()e:setCellType(d)return e end _B(_M
,"scrollHandler",3212,"setMoveEnable",930,"forceJumpIndex",3225,"upToTopLayer",5034,"recheckData",1774)end)_R(
"game/modules/statueCopy/star/StatueCopyStarInfo",function(...)module(...,seeall("lib.Class"),_PS)StatueCopyProxy=_RM(
"statueCopy.StatueCopyProxy"):ins()ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"UIEffectUtil=_RU"UIEffectUtil"_B(_M,
"dispose",1474,"clearArmatureByIndex",6547,"new",544,"regInfo",8171)function resetData(a,b)a._chapterDto=b local c=a.
_chapterDto:getProgressMaxStarNum()local d=StatueCopyProxy:getChapterStarNum(a._chapterDto.id)a._progress_star:setPercent(d/c
*100)a._lb_total_star:setText(string.format("/%d",c))a._lb_cur_star:setText(d)a:updateBoxInfo()end function updateBoxInfo(a)
local b=a._chapterDto:getBoxNum()local c=StatueCopyProxy:getChapterStarNum(a._chapterDto.id)local d=a._chapterDto:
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
end end function checkCanGetBoxReward(a,b)return StatueCopyProxy:checkCanGetBoxByIndex(a._chapterDto.id,b)end function
getRewardHandler(a,b)local c=function()a:updateBoxInfo()end g.moduleManager.open(g.panelNameConst.statueCopyStronghBoxPanel,{
chapterDto=a._chapterDto,boxIndex=b,cb=c})end end)_R("game/modules/statueCopy/star/StatueCopyStarInfoSprite",function(...
)module(...,_SU"BaseUI",_PS)StatueCopyStarRewardCell=_RM"statueCopy.star.StatueCopyStarRewardCell"DropItemCell=_RM
"copy.common.DropItemCell_noName"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"StatueCopyStronghProxy=
_RM"statueCopy.strongh.StatueCopyStronghProxy"_B(_M,"dispose",5446)function ctor(a)super.ctor(a)a._proxy=
StatueCopyStronghProxy:ins()a:initlayout()g.mainData.userdata:bindSetter("execution",a.updateLayout,a)end function
initlayout(a)a.layout=g.baseJsonUI:new"UI_cuplicate_InfoPanel_elite"a:addChild(a.layout)a._lb_execution=a.layout:getUIByName
"Label_executionNum"a._lb_copper=a.layout:getUIByName"Label_gainPriceNum"a._lb_exp=a.layout:getUIByName"Label_gainExpNum"a.
_lb_attack_times=a.layout:getUIByName"Label_lessNum"a.layout:getUIByName"Button_buyNum":setVisible(false)a._btn_sweep=a.
layout:getUIByName"Button_sweep"a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(a.layout:getUIByName
"ListView_reward",StatueCopyStarRewardCell,140,3)a._drop_adapter=ListViewWithBaseCellAdapter:new()a._drop_adapter:regUI(a.
layout:getUIByName"ListView_drop",DropItemCell,90,5)a.layout:addEvent(a:createTabEvent())a.layout:addTouchBeginSoundMap(a:
createTabSound())end _B(_M,"resetData",2316,"regBtnCb",1524)function updateLayout(a)local b=g.databaseManager.copyReader:
getRowById(a._copyId)local c=g.mainData.petBookData:getOutput(1)/10000 a._lb_copper:setText((b.normal_copper_reward*g.
mainData.userdata.level+b.normal_copper_base)*(1+c))a._lb_exp:setText(b.normal_player_reward*g.mainData.userdata.level)local
d=b.stamina_cost_win a._lb_execution:setText(d)local e=g.mainData.userdata:getExecution()local f=b.show_loops or{}local h=a:
groupDropTb(f)a._drop_adapter:resetData(h)local i=b.get_star local j={b.star_reward1,b.star_reward2,b.star_reward3}local k={}
for l,m in ipairs(i)do if j[l]and j[l][1]then k[l]={starId=m,reward=j[l][1],chapter_id=a._chapter_id,copy_id=a._copyId}end
end a._list_adapter:resetData(k)local n=a._proxy:getLeftAttackTimes()a._lb_attack_times:setText(n)local o=a._proxy:
getStarNumByStronghId(a._chapter_id,a._copyId)if o>=1 then if n>0 then a._btn_sweep:setTitleText(string.format(lang"shen_49",
n))a._btn_sweep:setVisible(true)else a._btn_sweep:setVisible(false)end else a._btn_sweep:setVisible(false)end end _B(_M,
"groupDropTb",6033,"createTabEvent",5964,"createTabSound",4110,"createInstance",239)end)_R(
"game/modules/statueCopy/star/StatueCopyStarRewardCell",function(...)module(...,_SU"BaseListViewCell",_PS)
StatueCopyStronghProxy=_RM"statueCopy.strongh.StatueCopyStronghProxy"function ctor(a)super.ctor(a)a._proxy=
StatueCopyStronghProxy:ins()a:initLayout()end _B(_M,"initLayout",5532,"setData",7223,"refreshUI",6544)end)_R(
"game/modules/statueCopy/star/StatueCopyStarRewardPanel",function(...)module(...,_SU"BasePanel",_PS)StatueCopyProxy=_RM
"statueCopy.StatueCopyProxy"CopyStarRewardCell=_RM"copy.copyStarReward.CopyStarRewardCell"COPY_SUCCESS_WIN_TITLE=
"copy/zhandoushengliTX_hengfu_guang"_B(_M,"clear",625)function ctor(a,b,c)super.ctor(a) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._proxy=StatueCopyProxy:ins()g.
assetManager:loadRes(COPY_SUCCESS_WIN_TITLE)a._chapter_id=c.chapter_id a._copyId=c.id a._backCb=c.backCb a:setBlackBg()a:
initLayout()a:resetData()a:winTitleMotion()a:startMotion()AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_TEN)end _B(_M,
"initLayout",7135,"winTitleMotion",4395,"startMotion",3925,"resetData",7442,"backBtnHandler",2560,"createTabEvent",2756,
"createTabSound",1974)function getName(a)return g.panelNameConst.statueCopyStarRewardPanel end end)_R(
"game/modules/statueCopy/strongh/StatueCopyPassRewardPanel",function(...)module(...,_SU"BasePanel",_PS)_B(_M,"dispose",954,
"ctor",4663,"init",1673)function initLayout(a)a.panel=g.baseJsonUI:new("UI_dota_shousheng")a:addWidget(a.panel)a.panel_icon=a
.panel:getUIByName("Panel_icon")a.lb_note=a.panel:getUIByName("Label_6")a._img_person=a.panel:getUIByName("Image_2")if a.
_chapter_id then local b=g.databaseManager.statueCopyReader:getRowById(a._chapter_id)local c=b["copy_pic"]if c then local d=
string.format("%sbody/body_%s.png",g.resPathConst.GameImage,c)a._img_person:loadTexture(d)end end a._img_word=a.panel:
getUIByName("Image_gongxihuode")a._img_word:loadTexture(g.resPathConst.PublicWordSource..
"public_word_shoucitongguanjiangli.png")a:setOutSideClose(true)g.util.addLabelStroke(a.lb_note,ccc3(0,0,0))end _B(_M,
"initData",4904,"close",1893)function getName(a)return g.panelNameConst.statueCopyPassRewardPanel end end)_R(
"game/modules/statueCopy/strongh/StatueCopyStronghAttackPanel",function(...)module(...,_SU"BasePanel",_PS)
StatueCopyStronghProxy=_RM"statueCopy.strongh.StatueCopyStronghProxy"StatueCopyStarInfoSprite=_RM
"statueCopy.star.StatueCopyStarInfoSprite"ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"_B(_M,"dispose",6303,
"removeNoter",2,"addNoter",2)function ctor(a,b,c)super.ctor(a,b,c) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._proxy=StatueCopyStronghProxy:ins()a._copyId=c.copyId a.
_chapter_id=c.chapter_id a._effectSoundId=c.enterEffectId if a._effectSoundId then AudioEngine.playEffectByID(a.
_effectSoundId)end a._proxy:setStronghId(a._copyId)a:initLayout()a:initHeadImg()a:updateStar()a:setOutSideClose(true)a:
addNoter()g.mainData.userdata:bindSetter("execution",a.updateAttackTimes,a)end function initLayout(a)a._panel=g.baseJsonUI:
new"UI_cuplicate_InfoPanel"a:addWidget(a._panel)a._lb_name=a._panel:getUIByName"Label_title"a._img_head=a._panel:getUIByName
"Image_head"a._img_light=a._panel:getUIByName"Image_judianLight"a._panel_info=a._panel:getUIByName"Panel_fuben"a._info_sprite
=StatueCopyStarInfoSprite:new()a._panel_info:addChild(a._info_sprite)local b=g.databaseManager.copyReader:getRowById(a.
_copyId)a._lb_name:setText(b.name)local c=function()a:fightHandler()end local d=function()a:sweepHandler()end a._info_sprite:
regBtnCb(c,d)a._info_sprite:resetData(a._chapter_id,a._copyId)a:updateAttackTimes()a:initResouceUI()end _B(_M,"initHeadImg",
8088,"initResouceUI",4683,"updateAttackTimes",953,"refreshUI",2085,"updateStar",7148,"fightHandler",3492)function
sweepHandler(a)local b=a._proxy:getStarNumByStronghId(a._chapter_id,a._copyId)if b<3 then g.alertSuspend:showAlert(lang
"shen_50")return else local c=1 local d=a._can_sweep_times-c local e=function(b)g.moduleManager.open(g.panelNameConst.
statueCopySweepPanel,{data=b,needAddNum=d,copyId=a._copyId,chapter_id=a._chapter_id})a:close()end a._proxy:sendAttackSweep(a.
_chapter_id,a._copyId,c,e,true)end end function getName(a)return g.panelNameConst.statueCopyStronghAttackPanel end end)_R(
"game/modules/statueCopy/strongh/StatueCopyStronghBgCell",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"dispose",2206,"ctor"
,223,"removeArmatureRes",3917,"getWidth",76,"getHeight",52,"createInstance",239)if not
_patchedRecheck4BgCell_scripts_game_modules_statueCopy_strongh_StatueCopyStronghBgCell_lua_V1 then
_patchedRecheck4BgCell_scripts_game_modules_statueCopy_strongh_StatueCopyStronghBgCell_lua_V1=true function resetData(a,b)if
a.removeArmatureRes then pcall(a.removeArmatureRes,a)end local c=g.databaseManager.backgroundReader:getInfoById(b)if not c
then return end local d=ImageView:create()d:setAnchorPoint(ccp(0,0))d:loadTexture(string.format("%s%s.jpg",g.resPathConst.
CopyBg,c.pic))d:setPositionY(-g.config.max_desigh_h*.5)a:addChild(d)a._width=d:getContentSize().width a._height=d:
getContentSize().height a._urlMap={}for e,f in ipairs(c.effectIds or{})do local h=g.databaseManager.backgroundEffectReader:
getRowById(f.id)if h and h.name then local i=string.format("common/%s",h.name)a._urlMap[#a._urlMap+1]=i g.assetManager:
loadRes(i)local j=CCArmature:create(h.name)if j and not tolua.isnull(j)then j:setPosition(ccp(f.x or 0,f.y or 0))local k=j.
getAnimation and j:getAnimation()if k and k.play then pcall(k.play,k,h.name,-1,-1,1)end if _G.__safeAttachNodeOrWidget then
_G.__safeAttachNodeOrWidget(a,j,0)else a:addNode(j)end end end end end end end)_R(
"game/modules/statueCopy/strongh/StatueCopyStronghBgSprite",function(...)module(...,_SU"BaseUI",_PS)StatueCopyStronghBgCell=
_RM"statueCopy.strongh.StatueCopyStronghBgCell"_B(_M,"dispose",123,"ctor",129,"_initLayout",1866)function resetData(a,b)a._id
=b a:_clearCells()local c=g.databaseManager.copyBgReader:getRowById(a._id)local d=c.bg local e=g.databaseManager.
backgroundReader:getIdArrById(d)a._cells={}local f=0 local h=g.config.max_desigh_h for i,j in ipairs(e)do local k=
StatueCopyStronghBgCell:new()k:resetData(j)a._cellContainer:addChild(k)k:setPosition(ccp(f,0))f=f+k:getWidth()a._cells[#a.
_cells+1]=k local l=k:getHeight()if l>h then h=l end end a._width=f a._height=h end _B(_M,"getWidth",76,"getHeight",52,
"_clearCells",3985,"createInstance",239)end)_R("game/modules/statueCopy/strongh/StatueCopyStronghBoxItem",function(...
)module(...,_SU"BaseUI",_PS)StatueCopyStronghProxy=_RM"statueCopy.strongh.StatueCopyStronghProxy"_B(_M,"dispose",224)function
ctor(a)a._proxy=StatueCopyStronghProxy:ins()a._template=g.baseJsonUI:new("UI_cuplicateBox")a:addChild(a._template)a._template
:setScale(0.8)a._boxBtn=a._template:getUIByName("Button_box")a._boxArmaturePanel=a._template:getUIByName("Panel_position")a.
_shadowImg=a._template:getUIByName("Image_shadow")a._template:addEvent(a:createEvents())a._template:addTouchBeginSoundMap(a:
createTabSound())a:initBoxArmature()end _B(_M,"initBoxArmature",7362,"setData",2315,"refreshLayout",7521,
"clearArmatureByIndex",4800)function boxHandler(a)g.moduleManager.open(g.panelNameConst.statueCopyStronghBoxRewardPanel,{
chapter_id=a._chapter_id,copyId=a._copyId,cb=function()a:refreshLayout()end})end _B(_M,"createEvents",2603,"createTabSound",
1922,"createInstance",239)end)_R("game/modules/statueCopy/strongh/StatueCopyStronghBoxPanel",function(...)module(...,_SU
"BasePanel",_PS)StatueCopyStronghProxy=_RM"statueCopy.strongh.StatueCopyStronghProxy"DropItemCell=_RM
"copy.common.DropItemCell"ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"_B(_M,"dispose",3546)function ctor(a,b,
c)super.ctor(a) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._proxy=StatueCopyStronghProxy:ins()a._chapterDto=c["chapterDto"]a._box_index=c["boxIndex"]a._call_back=c[
"cb"]a:initLayout()a:setOutSideClose(true)end _B(_M,"initLayout",8419,"_initItemContainer",2289,"_setItemContainerData",7517,
"getReward",4538,"createEventTab",2616,"createTabSound",1933)function getName(a)return g.panelNameConst.
statueCopyStronghBoxPanel end end)_R("game/modules/statueCopy/strongh/StatueCopyStronghBoxRewardPanel",function(...)module(
...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"DropItemCell=_RM"copy.common.DropItemCell"
StatueCopyStronghProxy=_RM"statueCopy.strongh.StatueCopyStronghProxy"_B(_M,"dispose",2945)function ctor(a,b,c)super.ctor(a,b) if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end 
a._proxy=StatueCopyStronghProxy:ins()a:initLayout()a._chapter_id=c.chapter_id a._dto=g.databaseManager.copyReader:
getCopyInfoById(c.copyId)a._gotRewardCb=c.cb a:refreshLayout()a:setOutSideClose(true)end _B(_M,"initLayout",8206,
"refreshLayout",8081,"setItemContainerData",7517,"initItemContainer",2289,"getRewardHandler",4740,"createEvents",2617,
"createTabSound",1933)function getName(a)return g.panelNameConst.statueCopyStronghBoxRewardPanel end end)_R(
"game/modules/statueCopy/strongh/StatueCopyStronghBoxesSprite",function(...)module(...,_SU"BaseUI",_PS)
StatueCopyStronghBoxItem=_RM"statueCopy.strongh.StatueCopyStronghBoxItem"StatueCopyStronghProxy=_RM
"statueCopy.strongh.StatueCopyStronghProxy"_B(_M,"dispose",140,"clearAllBox",4980)function ctor(a)a._proxy=
StatueCopyStronghProxy:ins()a._boxContainer=Layout:create()a:addChild(a._boxContainer)end _B(_M,"setBgHeightGap",563)function
resetData(a,b)a:clearAllBox()a._chapterId=b a._boxes={}local c=a._proxy:getAllBoxByChapter(a._chapterId)local d=#c local e=0
local f=0 for h=1,d do local i=StatueCopyStronghBoxItem:new()i:setData(a._chapterId,c[h])a._boxContainer:addChild(i)local j=g
.databaseManager.copyReader:getCopyInfoById(c[h])local k=j.boxPos local l=k[2]+a._posYGap if not k[1]then Logger.showFatal(
"没有设置宝箱的坐标，找@何歆。ID是："..c[h])end if k[1]>e then e=k[1]end if l>f then f=l end i:setPosition(
ccp(k[1],l))table.insert(a._boxes,i)end a._maxSize={e,f}end _B(_M,"getMaxSize",61,"createInstance",239)end)_R(
"game/modules/statueCopy/strongh/StatueCopyStronghItem",function(...)module(...,_SU"BaseUI",_PS)StatueCopyStronghProxy=_RM
"statueCopy.strongh.StatueCopyStronghProxy"UIEffectUtil=_RU"UIEffectUtil"enDialogProxy=_RM("dialog.EnDialogProxy"):ins()
GuideFrameHandUI=_RM"guide.GuideFrameHandUI"_B(_M,"dispose",5201,"_createSwordArmature",3994)function ctor(a,...)super.ctor(a
,...)a._proxy=StatueCopyStronghProxy:ins()a._jsonUI=nil a._copyId=nil g.assetManager:loadRes("common/fubenrenchuxianTX")a:
_initLayout()end function _initLayout(a)a._jsonUI=g.baseJsonUI:new("UI_cuplicate_judian")a:addChild(a._jsonUI)a._nameLbl=a.
_jsonUI:getUIByName("Label_name")g.util.addLabelStroke(a._nameLbl)a._headPanel=a._jsonUI:getUIByName("Panel_army")a._headImg=
ImageView:create()a._headPanel:addChild(a._headImg)a._swordPanel=a._jsonUI:getUIByName("Panel_sword")a._starPanel=a._jsonUI:
getUIByName("Panel_star")a._image_shadow=a._jsonUI:getUIByName("Image_shadow")a._headImg:setTouchEnabled(true)a._headImg:
addTouchEventListener(function(b,c)if c==TOUCH_EVENT_BEGAN then a:_runHeadClickAction()elseif c==TOUCH_EVENT_ENDED then if a.
_dto.dialogPrefight and a._proxy:isFirstFightByStornghId(a._chapter_id,a._copyId)then enDialogProxy:showDialog(a._dto.
dialogPrefight,function()a._proxy:setStronghId(a._copyId)a._proxy:sendAttack(a._chapter_id,a._copyId)end)else g.moduleManager
.open(g.panelNameConst.statueCopyStronghAttackPanel,{chapter_id=a._chapter_id,copyId=a._copyId,enterEffectId=a._dto.
enterEffectId})end elseif c==TOUCH_EVENT_CANCELED then a:_runHeadNormalAction()end end)end _B(_M,"_runHeadClickAction",5921,
"_runHeadNormalAction",5920,"setData",7777,"_refreshHead",7973,"_headImageRunAction",8227,"_addSwordArmature",3206,
"_showNodes",3226,"_refreshStarLbl",8049,"_clearSwordArmature",3317,"showLinkGuideHand",7068,"createInstance",239)end)_R(
"game/modules/statueCopy/strongh/StatueCopyStronghProxy",function(...)module(...,_SC"BaseProxy",_PS)fightProxy=require
"game.battle.fight.FightProxy":ins()CopyAccountDto=_RS"copy.CopyAccountDto"enDialogProxy=_RM("dialog.EnDialogProxy"):ins()_B(
_M,"ins",951)function _moduleRequestMethodName(a)return g.netConst.CS_STATUECOPY_GETCOPY end _B(_M,"_moduleRequestArgs",515)
function parseData(a,b)for c,d in pairs(b.va_copy)do d.va_strongh_box_reward=tonumber(d.va_strongh_box_reward)or 0 end g.mainData.statueCopyData:
setStronghInfoByChapter(a._chapter_id,b.va_copy)end _B(_M,"essentialData",37,"setChapterId",551,"getChapterId",44,
"setStronghId",568,"getStronghId",73,"getChapterInfoById",1375,"getStronghInfoByChapter",1376,"getLeftAttackTimes",914,
"getChapterStarNum",2782,"getStarNumByStronghId",3420,"getAllShowStronghIds",2677,"getAllOpenedChapters",738,
"checkHasOpenedByChapterId",4653,"saveOpenedCopyChapter",4403,"isFirstFightByStornghId",2327,"checkHasBoxByStronghId",2310)
function getAllBoxByChapter(a,b)local c=g.databaseManager.statueCopyReader:getCopyChapterInfoById(b)local d=c.copyIds local e
={}for f=1,#d do local h=d[f]if a:checkHasBoxByStronghId(h)then e[#e+1]=h end end return e end _B(_M,"getStronghBoxIsGot",
3012,"checkCanGetStronghBox",3010,"checkCanGetBoxByIndex",2054)function sendGetBoxReward(a,b,c,d)if a:checkCanGetBoxByIndex(b
,c)then g.network:sendMsg(g.netConst.CS_STATUECOPY_GET_STAR_REWARD,function(e)a:onGetBoxReward(e,b,c,d)end,{b,c-1})end end
function onGetBoxReward(a,b,c,d,e)if b=="ok"then local f=g.databaseManager.statueCopyReader:getCopyChapterInfoById(c)local h=
f.rewards[d]g.rewardManager:addRewardsByFixTb(h,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,h)local i=a
:getChapterInfoById(c)if i then i.box_reward_tag:addDecimal(2^(d-1))end if e then e()end g.mainData.statueCopyData:
updateRedState()end end _B(_M,"sendGetStronghBox",519,"onGetStronghBox",6633,"checkCurStronghIsFinished",3011,
"checkStronghStarIsReach",3534)function checkIsTheLastStrongh(a,b)local c=g.databaseManager.statueCopyReader:
getLastStronghId()if c and c==b then return true end end function addAttackTimes(a,b)g.mainData.statueCopyData:
addAttackTimes(b)end _B(_M,"reduceExecution",1256)function getCopyExp(a,b)local c=g.databaseManager.copyReader:
getCopyInfoById(b)return c.exp_1_hero*tonumber(g.mainData.userdata.level)end function checkCanAttack(a,b,c)local d=a:
getLeftAttackTimes()if d<=0 then g.alertSuspend:showAlert(lang"arena_15")return end local e=g.databaseManager.copyReader:
getCopyInfoById(b)local f=e.dropItems for h,i in ipairs(f)do if g.mainData.bagData:checkBagIsFullByTid(i)then return end end
c=c or 1 local j=e.executionSpendSuccess*c if g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.ACTION,j,true)then return
true end end _B(_M,"checkFormationId",8,"groupDrops",6168,"fightForceClose",780)function sendAttack(a,b,c,d)if a:
checkCanAttack(c)then if a:checkFormationId()then g.network:sendMsg(g.netConst.CS_STATUECOPY_ATTACK,function(e,f)a:onAttack(e
,b,c,d)end,{b,c})end end end function onAttack(a,b,c,d,e)if e then e()end fightProxy:clearData()fightProxy:setFightData(b)
local f=false local h local i local j=a:getChapterInfoById(c)f=j:checkStronghIsPass(d)if not f then local k=g.mainData.
userdata.level local l=g.mainData.userdata.vip local m=g.databaseManager.currentConfigReader:getCopyDircetJumpVipLimit()if l
>=m[3]or k>=m[2]then f=true i=m[1]-1 if i and i>0 then h=string.format(lang"translate_1185",g.util:getChineseByNum(i))else i=
nil end else local n=g.databaseManager.currentConfigReader:getCopyJumpCondition()if l>=n[3]or k>=n[2]then f=true i=n[1]-1 if
i and i>0 then h=string.format(lang"translate_1186",m[3],g.util:getChineseByNum(i))else i=nil end else local o=g.
databaseManager.currentConfigReader:getCopyShowJumpBtnLimit()if l>=o[3]and k>=o[2]then f=true i=o[1]-1 h=string.format(lang
"translate_1187",n[2],n[3],g.util:getChineseByNum(n[1]))else f=false end end end end local p=g.databaseManager.copyReader:
getCopyInfoById(d)local q=p._fightInfo local r=p.attackControls local s={bgPic=q.pic,bgSound=q.music,appearance_type=q.
appearance_type,dialog=q.dialog,fightCondition=q.judge,hideFightEffect=not p.isStartFightMotion,isJump=true,jumpRound=nil,
jumpConditionStr=nil,showHero=q.fightShowHero,isShowBarrageBtn=true}fightProxy:setFightBaseData(s)fightProxy:
setFightOperateType(r)a.battleInfo=q a._is_first_fight=a:isFirstFightByStornghId(c,d)if g._autoStatueCopyEnabled then local adh=require("core.AutoDungeonHelper")local simOk,simRep,simZip=adh.simulateBattleInPlace(fightProxy,b,s,r)g.moduleManager.close(g.panelNameConst.statueCopyStronghAttackPanel)if simOk and simRep and simZip then a:sendPass(simZip,c,d)return end end g.battleManager:creatFight(g.fightConst.STATUE_COPY_FIGHT,{id=d,chapter_id=c})end function sendPass(a,b,c,d)g.network:sendMsg(g.netConst.CS_STATUECOPY_PASS,
function(b)a:onSuccessPass(b,c,d)end,{c,d,b})end function onSuccessPass(a,b,c,d)local e=tonumber(b.battle_result or 0)local f
=tonumber(b.star_status or 0)if e==0 then if g._autoStatueCopyEnabled then sendNotification("AUTO_STATUECOPY_SKIP_DONE",{success=false,chapterId=c,copyId=d})return end a:fightFailed()elseif e==1 then a._fight_is_success=true local h=a:
getChapterInfoById(c)if h then local i=h:checkIsPassed()local j=h:getStronghStarNumById(d)local k=false local l=h.star_num h:
changeStarNumByStrongh(d,f)local m=h.star_num if m>l then k=true end local n=h:checkIsPassed()local o=false if not i and n
then o=true end local p=g.databaseManager.copyReader:getCopyInfoById(d)a:reduceExecution(p.executionSpendSuccess)a:
addAttackTimes(1)local q=b.drop g.rewardManager:addRewardsByFixTb(g.util:parseDropsToTable(q),false)local r=a:getCopyExp(d)
if g._autoStatueCopyEnabled then g.mainData.heroFormationData:addExp2MajorHero(r)if k then g.mainData.statueCopyData:successAttackChapter(c)a:dealStarReward(h,d)end local uAuto=g.databaseManager.statueCopyReader:getCopyChapterInfoById(c)if o and uAuto and uAuto.first_pass_reward and#uAuto.first_pass_reward>0 then g.rewardManager:addRewardsByFixTb(uAuto.first_pass_reward,false)end local dropItems=a:groupDrops(b.drop)if dropItems and#dropItems>0 and g.rewardListInfoManager then pcall(function()g.rewardListInfoManager:showInfo(dropItems)end)end sendNotification("AUTO_STATUECOPY_SKIP_DONE",{success=true,chapterId=c,copyId=d})return end local s=function()local c=CopyAccountDto:new()c.type=CopyAccountDto.TYPE_COPY_ELITE c.exp=r c.starNum=h:
getStronghStarNumById(d)c.backCb=function()g.moduleManager.backScene()if not i and n then end end c.drop,c.copper=a:
groupDrops(b.drop)c.motionEndCb=function()g.mainData.heroFormationData:addExp2MajorHero(r)end g.moduleManager.open(g.
panelNameConst.copySuccessPanel,{dto=c})end local t=function()if k then g.mainData.statueCopyData:successAttackChapter(c)a:
dealStarReward(h,d)g.moduleManager.open(g.panelNameConst.statueCopyStarRewardPanel,{chapter_id=c,id=d,backCb=function()s()end
})else s()end end local u=g.databaseManager.statueCopyReader:getCopyChapterInfoById(c)if o and u.first_pass_reward and#u.
first_pass_reward>0 then local v={}v.data=u.first_pass_reward[1]v.cb=t v.chapter_id=c g.rewardManager:addRewardsByFixTb(u.
first_pass_reward,false)g.moduleManager.open(g.panelNameConst.statueCopyPassRewardPanel,v)else t()end end end end _B(_M,
"dealStarReward",5585,"fightSuccess",1861,"fightFailed",4809,"breakSweep",105)function sendAttackSweep(a,b,c,d,e,f)if a:
checkCanAttack(c,d)then a._breakSweepCb=false g.network:sendMsg(g.netConst.CS_STATUECOPY_SWEEP,function(f)a:sweepSuccess(f,b,
c,d,e)end,{b,c,d,a._isMultipleNum},f)return true end return false end function sweepSuccess(a,b,c,d,e,f)local h=b[1]local
function i()local b={}table.insert(b,h)if not a._breakSweepCb and f~=nil then f(b)end end local j=g.databaseManager.
copyReader:getCopyInfoById(d)a:reduceExecution(j.executionSpendSuccess*e)a:addAttackTimes(e)local k=true if not g.
moduleManager:checkHasOpenPanel(g.panelNameConst.statueCopySweepPanel)then k=false i()end local l=a:getCopyExp(d)g.mainData.
heroFormationData:addExp2MajorHero(l*e)g.rewardManager:addRewardsByFixTb(g.util:parseDropsToTable(h),false)if k then i()end
end _B(_M,"checkFightBackToCopyEndDialog",6989)end)_R("game/modules/statueCopy/strongh/StatueCopyStronghRoadSprite",function(
...)module(...,_SU"BaseUI",_PS)StatueCopyStronghItem=_RM"statueCopy.strongh.StatueCopyStronghItem"StatueCopyStronghProxy=_RM
"statueCopy.strongh.StatueCopyStronghProxy"COPY_SWORD_ARMATURE_URL="copy/fubenjian"_B(_M,"dispose",4048,"clearSceneArmature",
5848,"clearAllPoints",4982)function ctor(a,...)super.ctor(a,...)a._proxy=StatueCopyStronghProxy:ins()a._points=nil a.
_chapterId=nil a._maxSize={0,0}a._sceneArmatureContainer=Layout:create()a:addChild(a._sceneArmatureContainer)a.
_pointContainer=Layout:create()a:addChild(a._pointContainer)g.assetManager:loadRes(COPY_SWORD_ARMATURE_URL)end function
refreshData(a,b)a:clearAllPoints()a._chapterId=b local c=g.databaseManager.statueCopyReader:getCopyChapterInfoById(b)a:
reloadSceneArmature()a._points={}local d=a._proxy:getAllShowStronghIds(a._chapterId)or{}local e=#d local f=0 local h=0 a.
_hasMotionShowItem=false for i=1,e do local j=StatueCopyStronghItem:new()a._pointContainer:addChild(j)local k=g.
databaseManager.copyReader:getCopyInfoById(d[i])local l=k.pos local m=l[2]+a._posYGap if l[1]>f then f=l[1]end if m>h then h=
m end j:setPosition(ccp(l[1],m))j:setData(d[i],a._chapterId)table.insert(a._points,j)end a._maxSize={f,h}end function
reloadSceneArmature(a)local b=a._chapterId local c=g.databaseManager.statueCopyReader:getCopyChapterInfoById(b)local d=c.
sceneEffect if#d%3~=0 then Logger.showFatal(string.format(
"副本章节的effect填写不正确，数组长度应该是3的倍数，章节ID为:%d",a._chapterId))return end if a.
_lastEffects~=d then a:clearSceneArmature()a._lastEffects=d local e=1 local f=#d while f>e do a:loadSceneArmature(d[e],d[e+1]
,d[e+2])e=e+3 end end end _B(_M,"loadSceneArmature",6715,"setBgHeightGap",563,"getMaxSize",61,"changeHasMotionShowItem",109,
"checkHasMotionItem",51,"_motion2ShowItem",36,"showLinkGuideHand",5175,"createInstance",239)end)_R(
"game/modules/statueCopy/strongh/StatueCopyStronghScene",function(...)module(...,_SU"BaseScene",_PS)
StatueCopyStronghRoadSprite=_RM"statueCopy.strongh.StatueCopyStronghRoadSprite"StatueCopyStronghBgSprite=_RM
"statueCopy.strongh.StatueCopyStronghBgSprite"StatueCopyStronghBoxesSprite=_RM
"statueCopy.strongh.StatueCopyStronghBoxesSprite"FormationUtil=_RM"heroFormation.FormationUtil"StatueCopyStarInfo=_RM
"statueCopy.star.StatueCopyStarInfo"StatueCopyProxy=_RM"statueCopy.StatueCopyProxy"StatueCopyStronghProxy=_RM
"statueCopy.strongh.StatueCopyStronghProxy"enDialogProxy=_RM("dialog.EnDialogProxy"):ins()UIEffectUtil=require
"ui.UIEffectUtil"baoxiangTX_A="common/baoxiangTX_A"baoxiangTX="common/baoxiangTX"baoxiangTX_A_1="common/baoxiangTX_A_1"
baoxiangTX_A_2="common/baoxiangTX_A_2"_B(_M,"dispose",4687,"clear",6747,"removeRes",4434,"loadRes",5028,"addBindable",1715,
"removeBindable",1095)function ctor(a,b,c)a._copyProxy=StatueCopyProxy:ins()a._proxy=StatueCopyStronghProxy:ins()g.
assetManager:addSpriteFrameByName"UI_cuplicate"a._tb=b a._panel=nil a._road=nil a._priceInfoItem=nil a._bg=nil a.
_motionContainer=nil a._pageNavigator=nil a._chapters=nil a:loadRes()end _B(_M,"enterShow",6107)function dataReady(a)a:
sceneReady()local b=a._tb.copyChapterId local c=a._proxy:getAllShowStronghIds(b)a:initLayout()a:addBindable()if a._openCopyId
and a._openCopyId==a._tb.copyId and not a._proxy:isFirstFightByStornghId(b,a._openCopyId)then g.moduleManager.open(g.
panelNameConst.statueCopyStronghAttackPanel,{chapter_id=b,copyId=a._openCopyId})end end function initLayout(a)a._panel=g.
baseJsonUI:new"UI_statueCopy_main"a:addWidget(a._panel)a._panel:addEvent(a:createTabEvent())a._panel:addTouchBeginSoundMap(a:
createTabSound())a._bgPanel=a._panel:getUIByName"Panel_bg"a.armaBg=a._panel:getUIByName"Panel_armaBg"a._motionContainer=a.
_panel:getUIByName"ScrollView_Bg"a._nameLbl=a._panel:getUIByName"Label_name"a._formationTipLbl=a._panel:getUIByName
"Label_tag"a.btn_formation=a._panel:getUIByName"Button_formation"a._formationTipImg=a._panel:getUIByName"Image_tag"a.
_lb_attack=a._panel:getUIByName"Label_attackNum"a._btn_last=a._panel:getUIByName"Button_last"a._btn_next=a._panel:getUIByName
"Button_next"g.util.addLabelStroke(a._formationTipLbl,ccc3(00,00,00))a:addSubComp()a:initStarInfo()a:initRedPoint()a:_initAutoCopyBtn()regNotification("AUTO_STATUECOPY_SKIP_DONE",a._onAutoCopySkipDone,a)a:
normalBtnHandler()a:checkFormationStatus()end function initStarInfo(a)a._starInfo=StatueCopyStarInfo:new()a._starInfo:
regInfo(a._panel)end _B(_M,"initRedPoint",1545)function addSubComp(a)a._bgSprite=StatueCopyStronghBgSprite:new()a._bgPanel:
addChild(a._bgSprite)a._road=StatueCopyStronghRoadSprite:new()a._road:setPositionY(-g.config.fixSize.height/2)a._bgPanel:
addChild(a._road)a._boxes=StatueCopyStronghBoxesSprite:new()a._boxes:setPositionY(-g.config.fixSize.height/2)a._bgPanel:
addChild(a._boxes)end _B(_M,"jump2DesCopy",5494,"normalBtnHandler",4599)function refreshData(a,b)a._copyChapterDto=g.
databaseManager.statueCopyReader:getCopyChapterInfoById(b)a._nameLbl:setText(a._copyChapterDto.name)a._bgSprite:resetData(b)a
._bgHeightGap=a._bgSprite:getHeight()-768 a._road:setBgHeightGap(a._bgHeightGap)a._road:refreshData(b)a._road:
showLinkGuideHand(a._openCopyId)a._starInfo:resetData(a._copyChapterDto)a._boxes:setBgHeightGap(a._bgHeightGap)a._boxes:
resetData(b)a:updateNum()a:checkFormationStatus()local c=a._road:getMaxSize()local d=a._boxes:getMaxSize()local e=a._proxy:
getAllShowStronghIds(b)local f=a._copyChapterDto.copyIds if#e==#f then a._motionContainer:setInnerContainerSize(CCSize(a.
_bgSprite:getWidth(),a._bgSprite:getHeight()))else local h=a:_caleMaxNum(c[1]+250,d[1]+250,g.config.visibleSize.width)if h>a.
_bgSprite:getWidth()then h=a._bgSprite:getWidth()end local i=a:_caleMaxNum(c[2]+400,d[2]+400,g.config.visibleSize.height)if i
>a._bgSprite:getHeight()then i=a._bgSprite:getHeight()end a._motionContainer:setInnerContainerSize(CCSize(h,i))end if not a.
_proxy:checkHasOpenedByChapterId(b)then a._proxy:saveOpenedCopyChapter(b)a._road:reloadSceneArmature()if a._copyChapterDto.
firstDialogId and not g._autoStatueCopyEnabled then enDialogProxy:showDialog(a._copyChapterDto.firstDialogId)end end a:_refreshAutoCopyBtn()a:_scheduleAutoCopy(0.2)a:_playBgMusic()a:playBgEffectSound()end
function updateNum(a)local b=a._copyProxy:getLeftAttackTimes()a._lb_attack:setText(b)end _B(_M,"checkFormationStatus",7267,
"creatRedPoint",5972,"playBgEffectSound",4244,"_pauseEffect",1477,"_playBgMusic",157,"getBgMusicId",1582,"_caleMaxNum",4737,
"jumpToPercentBothDirection",2046,"getMotionContainerX",1218,"getRoadJumpPercent",8340)function updateJumpButton(a)a.
_btn_last:stopAllActions()a._btn_next:stopAllActions()a._btn_last:setPosition(ccp(82,163))a._btn_next:setPosition(ccp(1029,
163))if not a._copyChapterDto then return nil end local b=a._copyChapterDto.preChapterId if b then a._btn_last:setVisible(
true)g.uiEffectUtil:playFloat(a._btn_last,ccp(-10,0),ccp(10,0),.5)else a._btn_last:setVisible(false)end local c=a.
_copyChapterDto.nextChapterId if c and a._copyProxy:checkChapterCanAttack(c)then a._btn_next:setVisible(true)g.uiEffectUtil:
playFloat(a._btn_next,ccp(-10,0),ccp(10,0),.5)else a._btn_next:setVisible(false)end end _B(_M,"backScene",1752,
"backBtnHandler",531,"formationHandler",1728)function nextChapterHandler(a)if not a._copyChapterDto then return nil end local
b=a._copyChapterDto.nextChapterId if b and a._copyProxy:checkChapterCanAttack(b)then a._tb={copyChapterId=b,backBtnCb=
function()end}local c=a._tb.copyChapterId a._proxy:setChapterId(c)if a._proxy:getStronghInfoByChapter(c)then a:jump2DesCopy()
else a._proxy:checkDataAvialable(function()a:jump2DesCopy()end)end end end function lastChapterHandler(a)if not a.
_copyChapterDto then return nil end local b=a._copyChapterDto.preChapterId if b and a._copyProxy:checkChapterCanAttack(b)then
a._tb={copyChapterId=b,backBtnCb=function()end}local c=a._tb.copyChapterId a._proxy:setChapterId(c)if a._proxy:
getStronghInfoByChapter(c)then a:jump2DesCopy()else a._proxy:checkDataAvialable(function()a:jump2DesCopy()end)end end end
function _initAutoCopyBtn(a)if a._autoCopyBtn and not(tolua and tolua.isnull and tolua.isnull(a._autoCopyBtn))then a:_refreshAutoCopyBtn()return end local adh=require("core.AutoDungeonHelper")a._autoCopyBtn,a._autoCopyLbl,a._autoCopyRefreshFn=adh.createToggleButton(a._panel,{name="Button_autoCopy",x=368,y=598,width=148,height=32,zOrder=99,labelOn="Auto PB: BẬT",labelOff="Auto PB: TẮT",getState=function()return g._autoStatueCopyEnabled==true end,onToggle=function(nv)g._autoStatueCopyEnabled=nv a._autoCopyInFlight=false if nv then g.alertSuspend:showAlert("Đã BẬT Auto PB Thần Tượng (Tự mở chương & đánh tiếp)")a:_scheduleAutoCopy(0.15)else g.alertSuspend:showAlert("Đã TẮT Auto PB Thần Tượng")end end})end function _refreshAutoCopyBtn(a)if a._autoCopyRefreshFn then a._autoCopyRefreshFn()end end function _onAutoCopySkipDone(a,note)a._autoCopyInFlight=false if not a or(tolua and tolua.isnull and tolua.isnull(a))or not a._panel or(tolua and tolua.isnull and tolua.isnull(a._panel))then return end local d=note and note.data or{}if not d.success then g._autoStatueCopyEnabled=false a:_refreshAutoCopyBtn()g.alertSuspend:showAlert("Auto PB Thần Tượng dừng: Khiêu chiến thất bại!")return end if a._copyChapterDto then a:refreshData(a._copyChapterDto.id)a:updateJumpButton()end a:_scheduleAutoCopy(0.18)end function _scheduleAutoCopy(a,delay)if not g._autoStatueCopyEnabled or a._autoCopyInFlight then return end if not a._panel or(tolua and tolua.isnull and tolua.isnull(a._panel))then return end if a._autoCopyScheduled then return end a._autoCopyScheduled=true g.util:performWithDelay(a._panel,function()a._autoCopyScheduled=false if not g._autoStatueCopyEnabled or a._autoCopyInFlight then return end if not a._panel or(tolua and tolua.isnull and tolua.isnull(a._panel))then return end a:_runAutoCopyStep()end,delay or 0.22)end function _runAutoCopyStep(a)if not g._autoStatueCopyEnabled or a._autoCopyInFlight or not a._copyChapterDto then return end local chapterId=a._copyChapterDto.id for bIdx=1,3 do if a._proxy:checkCanGetBoxByIndex(chapterId,bIdx)then a._autoCopyInFlight=true a._proxy:sendGetBoxReward(chapterId,bIdx,function()if a and not(tolua and tolua.isnull and tolua.isnull(a))then a._autoCopyInFlight=false g.moduleManager.close(g.panelNameConst.gainItemListInfoPanel)if a._starInfo then a._starInfo:resetData(a._copyChapterDto)end a:_scheduleAutoCopy(0.15)end end)return end end local showIds=a._proxy:getAllShowStronghIds(chapterId)or{}local targetSid=nil for _,sid in ipairs(showIds)do if(tonumber(a._proxy:getStarNumByStronghId(chapterId,sid))or 0)==0 then targetSid=sid break end end if not targetSid then local nxt=a._copyChapterDto.nextChapterId if nxt and a._copyProxy:checkChapterCanAttack(nxt)then a._autoCopyInFlight=true a._tb={copyChapterId=nxt,backBtnCb=function()end}a._proxy:setChapterId(nxt)local function onNextReady()if not a or(tolua and tolua.isnull and tolua.isnull(a))or not a._panel or(tolua and tolua.isnull and tolua.isnull(a._panel))then return end a._autoCopyInFlight=false a:jump2DesCopy()a:_scheduleAutoCopy(0.2)end if a._proxy:getStronghInfoByChapter(nxt)then onNextReady()else a._proxy:checkDataAvialable(onNextReady)end return end g._autoStatueCopyEnabled=false a:_refreshAutoCopyBtn()local nxtRow=nxt and g.databaseManager.statueCopyReader:getRowById(nxt)or nil if nxtRow and nxtRow.level_require and nxtRow.level_require>(tonumber(g.mainData.userdata.level)or 0)then g.alertSuspend:showAlert(string.format("Auto PB Thần Tượng dừng: Chương kế cần cấp %d!",nxtRow.level_require))else g.alertSuspend:showAlert("Auto PB Thần Tượng: Đã hoàn thành toàn bộ chương hiện mở!")end return end if(tonumber(a._proxy:getLeftAttackTimes())or 0)<=0 then g._autoStatueCopyEnabled=false a:_refreshAutoCopyBtn()g.alertSuspend:showAlert("Auto PB Thần Tượng dừng: Đã hết lượt khiêu chiến!")return end local cDto=g.databaseManager.copyReader:getCopyInfoById(targetSid)local needExec=(cDto and tonumber(cDto.executionSpendSuccess))or 10 if(tonumber(g.mainData.userdata.execution)or 0)<needExec then g._autoStatueCopyEnabled=false a:_refreshAutoCopyBtn()g.alertSuspend:showAlert("Auto PB Thần Tượng dừng: Hết thể lực!")return end if a._proxy.checkFormationId and not a._proxy:checkFormationId()then g._autoStatueCopyEnabled=false a:_refreshAutoCopyBtn()return end if not a._proxy:checkCanAttack(targetSid)then g._autoStatueCopyEnabled=false a:_refreshAutoCopyBtn()return end a._autoCopyInFlight=true a._proxy:setStronghId(targetSid)a._proxy:sendAttack(chapterId,targetSid)end function clear(a)removeNotification("AUTO_STATUECOPY_SKIP_DONE",a)a._autoCopyInFlight=false g._autoStatueCopyEnabled=false if a._starInfo then a._starInfo:dispose()end a._starInfo=nil if a._bgSprite~=nil then a._bgSprite:dispose()end a._bgSprite=nil if a._boxes~=nil then a._boxes:dispose()end a._boxes=nil if a._panel and a._panel:getParent()then a._panel:removeFromParentAndCleanup(true)end a._panel=nil super.clear(a)end function createTabEvent(a)local b={}b.Button_back=function(...)g._autoStatueCopyEnabled=false a._autoCopyInFlight=false a:backBtnHandler()end b.Button_formation=function()a:
formationHandler()end b.Button_next=function()a:nextChapterHandler()end b.Button_last=function()a:lastChapterHandler()end b.
Button_add=function()a._copyProxy:openQuickBuyPanel()end return b end _B(_M,"createTabSound",5385)end)_A(
"game/modules/statueCopy/struct/StatueCopyChapterDto","game/modules/darkGoldCopy/struct/DarkGoldCopyChapterDto")_R(
"game/modules/statueCopy/struct/StatueCopyChapterInfoDto",function(...)module(...,seeall("lib.Class"),_PS)BitArray=require(
"lib.BitArray")_B(_M,"ctor",4417)function setData(a,b,c)if b then local d={}local e=g.databaseManager.statueCopyReader:
getCopyChapterInfoById(b)a.map_strongh_ids=e.copyIds a.chapter_id=b a.is_pass=false a.box_num=#e.scores a.box_reward_tag=
BitArray:new()a.star_num=0 local f=0 if c then a.star_num=c.star or 0 f=c.prize or 0 if c.is_pass and c.is_pass==1 then a.
is_pass=true end end a.box_reward_tag:setDecimal2BitArray(f)end end _B(_M,"setStronghInfo",6986,"getStronghInfo",96,
"checkIsPassed",89)function checkIsFinished(a)if a:checkIsPassed()then local b=g.databaseManager.statueCopyReader:
getCopyChapterInfoById(a.chapter_id)local c=b:getMaxStarNum()if a.star_num>=c then return true end end end function
checkHasBoxReward(a)local b=g.databaseManager.statueCopyReader:getRowById(a.chapter_id)local c=b["score_require"]for d,e in
pairs(c)do local f=a.box_reward_tag:getBitValueByIndex(d)if a.star_num>=e and f==0 then return true end end end function
checkCanGetBoxByIndex(a,b)local c=g.databaseManager.statueCopyReader:getRowById(a.chapter_id)local d=c["score_require"]if b<=
a.box_num then local e=d[b]local f=a.box_reward_tag:getBitValueByIndex(b)if f==0 and a.star_num>=e then return true end end
end _B(_M,"getAllShowStronghIds",7213,"getStronghStarNumById",6349,"checkStronghIsFinished",4565,"checkStronghStarIsReach",
4584,"checkStronghIsPass",3400,"retsetStarNum",6383,"calculateIsPass",6452,"changeStarNumByStrongh",6536,
"getStronghStarChangeIndex",6533,"checkCanGetStronghBox",4721,"getStronghBoxIsGot",3254,"setStronghBoxIsGot",2882)end)_R(
"game/modules/statueCopy/sweep/StatueCopySweepItem",function(...)module(...,_SU"BaseListViewCell",_PS)StatueCopyStronghProxy=
_RM"statueCopy.strongh.StatueCopyStronghProxy"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"
DropItemCell_sweep=_RM"copy.common.DropItemCell_sweep"_B(_M,"dispose",2942)function ctor(a)super.ctor(a)a._proxy=
StatueCopyStronghProxy:ins()a._item=g.baseJsonUI:new"UI_cuplicate_saoDangItem"a:addChild(a._item)a._timesLbl=a._item:
getUIByName"Label_saoDangItemCiShu"a._expNumLbl=a._item:getUIByName"Label_saoDangItemExpValue"a._copperNumLbl=a._item:
getUIByName"Label_saoDangItemGold"a._noDropLbl=a._item:getUIByName"Label_noItem"a._listViewAdapter=
ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._item:getUIByName"ListView_saoDangItemItem",DropItemCell_sweep,80
,20)a._copperNumLbl:setText"0"a._noDropLbl:setText(lang"shen_62")end function getCopyId(a)return a._proxy:getStronghId()end
function getDropsReward(a,b)return a._proxy:groupDrops(b)end _B(_M,"setData",8016,"showMotion",558,"clearData",2337)end)_R(
"game/modules/statueCopy/sweep/StatueCopySweepItemTotal",function(...)module(...,_SU"BaseListViewCell",_PS)
StatueCopyStronghProxy=_RM"statueCopy.strongh.StatueCopyStronghProxy"ListViewWithBaseCellAdapter=require
"ui.ListViewWithBaseCellAdapter"DropItemCell_sweep=_RM"copy.common.DropItemCell_sweep"_B(_M,"dispose",2942)function ctor(a)
super.ctor(a)a._proxy=StatueCopyStronghProxy:ins()a._item=g.baseJsonUI:new"UI_cuplicate_saoDangTotal"a:addChild(a._item)a.
_expNumLbl=a._item:getUIByName"Label_exp"a._copperNumLbl=a._item:getUIByName"Label_copper"a._noDropLbl=a._item:getUIByName
"Label_noItem"a._titleMotionContainer=a._item:getUIByName"Image_title"a._bgImg=a._item:getUIByName"Image_bg"a.
_listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._item:getUIByName"ListView_21",
DropItemCell_sweep,80,20)a._copperNumLbl:setText"0"a._noDropLbl:setText(lang"shen_62")end function getCopyId(a)return a.
_proxy:getStronghId()end function getDropsReward(a,b)return a._proxy:groupDrops(b)end _B(_M,"setData",7807,"showMotion",558,
"clearData",2337)end)_R("game/modules/statueCopy/sweep/StatueCopySweepPanel",function()return function(...)module(...,_SU
"BasePanel",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"StatueCopySweepItem=_RM
"statueCopy.sweep.StatueCopySweepItem"StatueCopySweepItemTotal=_RM"statueCopy.sweep.StatueCopySweepItemTotal"
StatueCopyStronghProxy=_RM"statueCopy.strongh.StatueCopyStronghProxy"TX_URL1="copy/saodangtubiaoTX"
wupinhuode_huodejiangli_down1="gainItem/wupinhuode_huodejiangli_down1"TemplateItem=_RS"item.TemplateItem"_B(_M,"clear",6334,
"clearTimer",5851,"addNoter",1442,"removeNoter",846)function ctor(a,b,c)super.ctor(a,b)if type(c)~="table"or not c.copyId then a:abortCtor()return end a._proxy=StatueCopyStronghProxy:ins()g
.assetManager:loadRes(TX_URL1)g.assetManager:loadRes(wupinhuode_huodejiangli_down1)a._panel=nil a._needAddNum=c.needAddNum a.
_isSweepAll=c.isSweepAll a._data=c.data a._chapter_id=c.chapter_id a._copyId=c.copyId a:initLayout()g.mainData.userdata:
bindSetter("level",a.levelChange,a)a:setBlackBg()a:addNoter()end _B(_M,"showFinished",1032,"initLayout",7493,"initDropItems",
2705)function initListView(a)a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(a._panel:getUIByName
"ListView_saoDang",StatueCopySweepItem,150,3)a._list_adapter:regCellCreater(a.createListViewCell,a)a._list_adapter:
setBoundariesGap(0,50)a:addHistoryData(a._data)a._dataLen=#a._data a._list_adapter:resetData(a._data)end _B(_M,"levelChange",
110,"lvupPanelClose",787,"addData",5659,"updateDropItems",2,"startSweepingLblAction",6923,"recircleTimer",5994,"reSweep",8260
,"sweepEnd",5499,"overlapTotalRewards",7925)function createListViewCell(a,b,c)local d=1 local e=StatueCopySweepItem if c.
isTotal then e=StatueCopySweepItemTotal d=2 end local f=a._list_adapter:getCellByCellTypeFromPool("CopySweepCellType_"..d)if
f~=nil then a:checkCellMotion(b,f)return f end f=e:new()f:setCellType("CopySweepCellType_"..d)a:checkCellMotion(b,f)return f
end _B(_M,"checkCellMotion",948,"completeHandler",2735,"createTabEvent",2592,"createTabSound",1821)function getName(a)return
g.panelNameConst.statueCopySweepPanel end if not _patchedRecheck5SubCopySweepV1 then _patchedRecheck5SubCopySweepV1=true
local i=ctor function ctor(a,b,c)c=type(c)=="table"and c or{}c.data=type(c.data)=="table"and c.data or{}return i(a,b,c)end
function addHistoryData(a,b)a._totalData=a._totalData or{}for c,d in ipairs(type(b)=="table"and b or{})do a._totalData[#a.
_totalData+1]=d end end if initDropItems and HeroLegendCopySweepItem then function initDropItems(a)local b=a._panel:
getUIByName"Panel_location1"local c=a._panel:getUIByName"Panel_location2"a._dto=(a._copyId and g.databaseManager.copyReader:
getCopyInfoById(a._copyId))or nil local d=(a._dto and type(a._dto.heroOrEquipDrop)=="table")and a._dto.heroOrEquipDrop or{}
local e=#d if b then b:setVisible(e>0)end if c then c:setVisible(e>1)end if e==1 and b and c then b:setPositionY((b:
getPositionY()+c:getPositionY())/2)end for f,h in ipairs(d)do local i={g.priceTypeConst.ITEM,h,0}local j=g.priceIconFactory:
createIconByTable(i,g.priceTypeConst.TYPE_6,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.
SOUND_CHAT_SEND_BTN)local k=a._panel:getUIByName(string.format("Panel_item%d",f))if k and j then k:addChild(j)end end end end
end end end,true)
