local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/jointSkillCopy/JointSkillCopyProxy",function(...) module(...,_SC"BaseProxy",_PS)
jointSkillCopyData=g.mainData.jointSkillCopyData
_ins=nil
_B(_M,"ins",951,"_moduleRequestMethodName",2,"_moduleRequestArgs",37,"parseData",36)
function essentialData(a)return{g.mainData.jointSkillCopyData}end
function getChapterIds(a)
local b=g.databaseManager.jointSkillCopyChapterReader:getAllIds()
local c={}
if not b then
return c
end
for d,e in ipairs(b)do
local f=g.databaseManager.jointSkillCopyChapterReader:getRowById(e)
table.insert(c,f)
end
return c
end
function getShowChapterData(a)
local b=g.databaseManager.jointSkillCopyChapterReader:getAllIds()
local c=3
local d={}
local e=nil
local f=nil
for h,i in ipairs(b)do
if a:checkChapterCanAttack(i)then
local j=g.databaseManager.jointSkillCopyChapterReader:getCopyChapterInfoById(i)
f=j["nextChapterId"]
e=i
table.insert(d,j)
else
break
end
end
local k=3
while(k>0 and f)do
local l=g.databaseManager.jointSkillCopyChapterReader:getCopyChapterInfoById(f)
table.insert(d,l)
k=k-1
f=l["nextChapterId"]
end
return d
end
_B(_M,"getLeftAttackTimes",511)
function getOpenTips(a,b)
local c=g.databaseManager.jointSkillCopyChapterReader:getRowById(b)
local d=g.databaseManager.jointSkillCopyChapterReader:getRowById(c.require_copy_id[1])
return d.chapter
end
_B(_M,"getChapterInfoById",768,"getStronghInfoByChapter",769,"getChapterStarNum",2872)
function checkHasBoxReward(a,b)return jointSkillCopyData:checkHasBoxReward(b)end
_B(_M,"checkCanGetBoxByIndex",1383)
function checkChapterCanAttack(a,b)
local c=g.databaseManager.jointSkillCopyChapterReader:getRowById(b)
local d=c["require_copy_id"]
local e=c["level_require"]or 0
if g.mainData.userdata.level>=e then
if(not d or#d<=0)then
return true
else
for f,h in pairs(d)do
local i=g.databaseManager.jointSkillCopyChapterReader:getCopyChapterInfoById(h)
local j=i:getProgressMaxStarNum()or 0
local k=a:getChapterStarNum(h)or 0
if(not jointSkillCopyData:checkChapterIsPassed(h))or(k<j)then
return false
end
end
return true
end
end
end
_B(_M,"checkStronghCanAttack",7371,"checkChapterDataReadyByCopyId",4233)
function checkChapterDataReady(a,b,c,d)
local e=function()
if c then
c(d)
end
end
if not a:checkChapterCanAttack(b)then
e()
return
end
if jointSkillCopyData:getStronghInfoByChapter(b)then
e()
return
end
g.network:sendMsg(
g.netConst.CS_JOINTSKILL_COPY_GET_STRONGHINFO,
function(a)
jointSkillCopyData:setStronghInfoByChapter(b,a["va_copy"])
e(c,d)
end,
{b}
)
end
function buyAttackTimes(a,b,c)
g.network:sendMsg(g.netConst.CS_JOINTSKILL_COPY_BUY_ATTACK_TIMES,function(d)a:onBuyAttackTimes(d,b,c)end,{b})
end
function onBuyAttackTimes(a,b,c,d)
if b=="ok"then
jointSkillCopyData.buy_num=jointSkillCopyData.buy_num+c
jointSkillCopyData.left_num=jointSkillCopyData.left_num+c
g.mainData.userdata:delGoldRecharge(d)
g.alertSuspend:showAlert(lang("qw_33"))
AudioEngine.playEffectByID(g.soundConst.SOUND_BUY_SUCCESS)
g.moduleManager.close(g.panelNameConst.commonQuickBuyPanel)
end
end
function buyAttackTimes_Assistant(a,b,c,d)
g.network:sendMsg(g.netConst.CS_JOINTSKILL_COPY_BUY_ATTACK_TIMES,function(e)a:onBuyAttackTimes_Assistant(e,b,c,d)end,{b})
end
function onBuyAttackTimes_Assistant(a,b,c,d,e)
if b=="ok"then
sendNotification(g.noteConst.NOTE_GAME_ASSISTANT_RESET_COST_EM)
jointSkillCopyData.buy_num=jointSkillCopyData.buy_num+c
jointSkillCopyData.left_num=jointSkillCopyData.left_num+c
g.mainData.userdata:delGoldRecharge(d)
g.alertSuspend:showAlert(lang("qw_33"))
AudioEngine.playEffectByID(g.soundConst.SOUND_BUY_SUCCESS)
g.moduleManager.close(g.panelNameConst.commonQuickBuyPanel)
end
print("cbFun ",e)
if e then
e()
end
end
function openQuickBuyPanel(a)
local b=g.databaseManager.vipReader
local c=g.mainData.userdata.vip
local d=b:getValueByVipAndKey(c,"jointSkillCopy_times_buy_max")
local e=b:getMaxVipLevel()
local f=d-jointSkillCopyData.buy_num
if f<=0 then
if c<e then
local h={
cancelCb=nil,
sureCb=function()g.moduleManager.open(g.panelNameConst.vipPanel)end,
tip1=lang("translate_2075"),
tip2=lang("translate_2076"),
cancelBtnText=lang("ui_560"),
sureBtnText=lang("ui_1880")
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,h)
else
g.alertSuspend:showAlert(lang("translate_2077"))
end
else
local i={}
local j=g.mainData.userdata.currentConfig.jointSkillCopy_limitNum-a:getLeftAttackTimes()
if j>0 then
if j>f then
j=f
end
i.maxTimes=j
i.getCostHandler=function(a)
local b=g.mainData.userdata.currentConfig.jointSkillCopy_buyCost
local c=jointSkillCopyData.buy_num
local d=0
for e=1,a do
d=d+g.util.getYByX(b,c+e)[2]
end
return d
end
i.confirmHandler=function(b,c)
a:buyAttackTimes(b,c)
end
g.moduleManager.open(g.panelNameConst.commonQuickBuyPanel,i)
else
g.alertSuspend:showAlert(lang("translate_2078"))
end
end
end
function getCanBuyTimes(a)
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_130)then
return 0
end
local b=g.databaseManager.vipReader
local c=g.mainData.userdata.vip
local d=b:getValueByVipAndKey(c,"jointSkillCopy_times_buy_max")
local e=d-jointSkillCopyData.buy_num
return e
end
function getCostByTimes(a,b)
local c=g.mainData.userdata.currentConfig.jointSkillCopy_buyCost
local d=jointSkillCopyData.buy_num
local e=0
for f=1,b do
e=e+g.util.getYByX(c,d+f)[2]
end
return e
end
function checkCanSweepByAssistant(a,b)
local c=g.databaseManager.jointSkillCopyChapterReader:getNotRequiredChapter()[1]
a:checkChapterDataReady(c,function()
local d=a:getStronghInfoByChapter(c)or{}
for e,f in pairs(d)do
if f.get_reward._bitString=="111"then
return b()
end
end
end)
end end)
_R("game/modules/jointSkillCopy/JointSkillCopyScene",function(...) module(...,_SU"BaseScene",_PS)
JointSkillCopySelectSprite=_RM"jointSkillCopy.jointSkillCopySelectPanel.JointSkillCopySelectSprite"
LINE_ARMATURE_1="copy/fbdituzoulu_1"
LINE_ARMATURE_2="copy/fbdituzoulu_2"
LINE_ARMATURE_3="copy/fbdituzoulu_3"
LINE_ARMATURE_4="copy/fbdituzoulu_4"
LINE_ARMATURE_5="copy/fbdituzoulu_5"
POINT_ARMATURE="copy/fbchengzhentubiao_xing"
CHAPTER_ARMATURE_1="copy/fubenjianzhu_huangjinjun"
CHAPTER_ARMATURE_2="copy/fubenjianzhu_hulaoguan"
CHAPTER_ARMATURE_3="copy/fubenjianzhu_huoshaoluoyang"
CHAPTER_ARMATURE_4="copy/fubenjianzhu_shuiyanxiapi"
CHAPTER_ARMATURE_5="copy/fubenjianzhu_sunjianzhisi"
CHAPTER_ARMATURE_6="copy/fubenjianzhu_taoyuancun"
CHAPTER_ARMATURE_7="copy/fubenjianzhu_yuanshuchengdi"
CHAPTER_TX_PATH="copy/"
CHAPTER_FRESHER_REWARD_UP_TX="fubensuipianTX_1"
CHAPTER_FRESHER_REWARD_DOWN_TX="fubensuipianTX_2"
COPY_SWORD_ARMATURE_URL="copy/fubenjian"
jointSkillCopyData=g.mainData.jointSkillCopyData
jointSkillCopyProxy=_RM("jointSkillCopy.JointSkillCopyProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"dispose",5791)
function removeRes(a)
g.assetManager:removeRes(LINE_ARMATURE_1)
g.assetManager:removeRes(LINE_ARMATURE_2)
g.assetManager:removeRes(LINE_ARMATURE_3)
g.assetManager:removeRes(LINE_ARMATURE_4)
g.assetManager:removeRes(LINE_ARMATURE_5)
g.assetManager:removeRes(CHAPTER_ARMATURE_1)
g.assetManager:removeRes(CHAPTER_ARMATURE_2)
g.assetManager:removeRes(CHAPTER_ARMATURE_3)
g.assetManager:removeRes(CHAPTER_ARMATURE_4)
g.assetManager:removeRes(CHAPTER_ARMATURE_5)
g.assetManager:removeRes(CHAPTER_ARMATURE_6)
g.assetManager:removeRes(CHAPTER_ARMATURE_7)
g.assetManager:removeRes(COPY_SWORD_ARMATURE_URL)
g.assetManager:removeRes(string.format("%s%s",CHAPTER_TX_PATH,CHAPTER_FRESHER_REWARD_UP_TX))
g.assetManager:removeRes(string.format("%s%s",CHAPTER_TX_PATH,CHAPTER_FRESHER_REWARD_DOWN_TX))
g.assetManager:removeRes(POINT_ARMATURE)
g.assetManager:removeRes("common/BG_emengfubenTX_1")
end
function loadRes(a)
g.assetManager:loadRes(LINE_ARMATURE_1)
g.assetManager:loadRes(LINE_ARMATURE_2)
g.assetManager:loadRes(LINE_ARMATURE_3)
g.assetManager:loadRes(LINE_ARMATURE_4)
g.assetManager:loadRes(LINE_ARMATURE_5)
g.assetManager:loadRes(CHAPTER_ARMATURE_1)
g.assetManager:loadRes(CHAPTER_ARMATURE_2)
g.assetManager:loadRes(CHAPTER_ARMATURE_3)
g.assetManager:loadRes(CHAPTER_ARMATURE_4)
g.assetManager:loadRes(CHAPTER_ARMATURE_5)
g.assetManager:loadRes(CHAPTER_ARMATURE_6)
g.assetManager:loadRes(CHAPTER_ARMATURE_7)
g.assetManager:loadRes(COPY_SWORD_ARMATURE_URL)
g.assetManager:loadRes(string.format("%s%s",CHAPTER_TX_PATH,CHAPTER_FRESHER_REWARD_UP_TX))
g.assetManager:loadRes(string.format("%s%s",CHAPTER_TX_PATH,CHAPTER_FRESHER_REWARD_DOWN_TX))
g.assetManager:loadRes(POINT_ARMATURE)
g.assetManager:loadRes("common/BG_emengfubenTX_1")
end
_B(_M,"ctor",6463)
function initlayout(a)
a._panel=g.baseJsonUI:new("UI_jointSkillCopy_choose")
a:addWidget(a._panel)
a._selectSpContainer=a._panel:getUIByName("Panel_bg")
a._btnBack=a._panel:getUIByName("Button_back")
a.attackNumLab=a._panel:getUIByName("Label_attackNum")
UIEffectUtil:playArmature("BG_emengfubenTX_1",nil,ccp(568,320),1,a._selectSpContainer,3)
a._panel:addEvent(a:createEventTab())
a._panel:addTouchBeginSoundMap(a:createSoundTab())
a._normalSp=nil
a:initNormalSelectSp({type=2})
end
function updateNum(a)
local b=jointSkillCopyProxy:getLeftAttackTimes()
a.attackNumLab:setText(b)
end
_B(_M,"addBindable",1195,"removeBindable",636)
function initNormalSelectSp(a,b)
if not a._normalSp then
a._normalSp=JointSkillCopySelectSprite:new()
a._selectSpContainer:addChild(a._normalSp)
end
a._normalSp:setData(b)
end
function createEventTab(a)
local b={}
b["Button_back"]=function()g.moduleManager.backScene()end
b["Button_shuoming"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,55)end
b["Button_add"]=function()jointSkillCopyProxy:openQuickBuyPanel()end
return b
end
_B(_M,"createSoundTab",4369,"backScene",3565) end)
_R("game/modules/jointSkillCopy/jointSkillCopySelectPanel/JointSkillCopySelectListItem",function(...) module(...,_SU"BaseListViewCell",_PS)
jointSkillCopyProxy=_RM("jointSkillCopy.JointSkillCopyProxy"):ins()
CopyConsts=_RM"copy.CopyConsts"
GuideFrameHandUI=_RM"guide.GuideFrameHandUI"
CCP_MAP={ccp(170,182+64),ccp(184,333+64),ccp(187,183+64),ccp(192,297+64),ccp(170,153+64)}
ARMATURE_MAP={}
_B(_M,"dispose",1668,"clearSwordArmature",3317,"clearBuildingArmature",3314)
function ctor(a)
super.ctor(a)
a._container=Layout:create()
a:addChild(a._container)
a._layout=g.baseJsonUI:new("UI_jointSkillCopy_chooseItem")
a._container:addChild(a._layout)
a._chapterLbl=a._layout:getUIByName("Label_chapter")
a._chapterBgImg=a._layout:getUIByName("Image_chapterBg")
a._starLbl=a._layout:getUIByName("Label_star")
a._buildingPanel=a._layout:getUIByName("Panel_building")
a._starImg=a._layout:getUIByName("Image_star")
a._starBgImg=a._layout:getUIByName("Image_starBg")
a._completeImg=a._layout:getUIByName("Image_complete")
a._hasBoxImg=a._layout:getUIByName("Image_prompt")
a._conditionLbl=a._layout:getUIByName("Label_condition")
a._conditionBgImg=a._layout:getUIByName("Image_condition")
a._openFuncPanel=a._layout:getUIByName("Panel_function")
a._openFuncNameImg=a._layout:getUIByName("Image_functionName")
a._jibanImg=a._layout:getUIByName("Image_jiban")
g.util.addLabelStroke(a._conditionLbl)
a._buildingImg=ImageView:create()
a._buildingPanel:addChild(a._buildingImg)
a._buildingImg:setAnchorPoint(ccp(0,0))
a:addEvents()
a:runHasBoxImgMotion()
end
_B(_M,"runHasBoxImgMotion",6443)
function setData(a,b,c)
super.setData(a,b,c)
local d=c%(#CCP_MAP)
if d==0 then d=5 end
a._container:setPosition(CCP_MAP[d])
local e=tonumber(b:getData().id)
a._chapterId=e
a._chapterDto=g.databaseManager.jointSkillCopyChapterReader:getCopyChapterInfoById(e)
a._chapterLbl:setText(a._chapterDto.chapterName)
a._chapterBgImg:setSize(CCSize(a._chapterLbl:getSize().width+20,a._chapterBgImg:getSize().height))
local f=a._chapterDto.iconOffset
local h=ccp(f[1]or 0,f[2]or 0)
a._buildingImg:setPosition(h)
a._buildingImg:loadTexture(string.format("%scopyBuilding/%s.png",g.resPathConst.GameImage,a._chapterDto.icon))
a._isLast=b:getData().isLast
a:updateChapter()
a:updateJiBanLayer()
end
function updateChapter(a,b)
a._openFuncPanel:setVisible(false)
a._chapterBgImg:setVisible(true)
local c=a._chapterDto.id
if b then
g.util:shader(a._container,1,true)
if a._buildingArmature then a._buildingArmature:setVisible(false)end
else
g.util:shader(a._container,0,true)
if a._buildingArmature then a._buildingArmature:setVisible(true)end
end
local d=a._chapterDto:getProgressMaxStarNum()or 0
local e=jointSkillCopyProxy:getChapterStarNum(c)or 0
a._starLbl:setText(string.format("%d/%d",e,d))
a._completeImg:setVisible(d==e)
a:checkHasBox()
a:clearBuildingArmature()
a._lastArmatureName=nil
local f=jointSkillCopyProxy:checkChapterCanAttack(c)
if f then
a._conditionLbl:setText("")
a._conditionBgImg:setVisible(false)
g.util:shader(a,0,true)
if g.mainData.jointSkillCopyData:checkChapterIsPassed(c)then
a:clearSwordArmature()
else
a:addSwordArmature()
end
if a._chapterDto.icon then
a:initBuildingArmature(g.util:split(a._chapterDto.icon,"_")[2])
end
else
a._conditionLbl:setText(string.format(lang("translate_2074"),jointSkillCopyProxy:getOpenTips(c)))
a._conditionBgImg:setVisible(true)
g.util:shader(a,1,true)
a:clearSwordArmature()
end
a._buildingImg:setTouchEnabled(f)
a._starBgImg:setVisible(f)
end
_B(_M,"updateJiBanLayer",603,"checkItemStatus",5130)
function checkHasBox(a)
local b=a._chapterId
local c=false
if jointSkillCopyProxy:checkHasBoxReward(b)then
c=true
end
a._hasBoxImg:setVisible(c)
end
_B(_M,"addSwordArmature",4078,"createSwordArmature",3994,"initBuildingArmature",7304)
function openChapter(a)
if jointSkillCopyProxy:checkChapterCanAttack(a._chapterId,true)then
local b={copyChapterId=a._chapterId,backBtnCb=function()end}
g.moduleManager.open(g.sceneNameConst.jointSkillCopyStronghScene,b,true)
end
end
function addEvents(a)
local function b(b,c)
if c==TOUCH_EVENT_BEGAN then
if jointSkillCopyProxy:checkChapterCanAttack(a._chapterId)then
local d=g.soundConst.SOUND_CLICK_BUILD
if d then
AudioEngine.playEffectByID(d)
end
a._buildingImg:setScale(1.1)
end
elseif c==TOUCH_EVENT_ENDED then
a:openChapter()
if a._buildingImg then a._buildingImg:setScale(1)end
else
if a._buildingImg then a._buildingImg:setScale(1)end
end
end
a._buildingImg:addTouchEventListener(b)
end end)
_A("game/modules/jointSkillCopy/jointSkillCopySelectPanel/JointSkillCopySelectListItem_bg","game/modules/actMonsterNian/actMonsterNianSelectPanel/ActMonsterNianSelectListItem_bg")
_R("game/modules/jointSkillCopy/jointSkillCopySelectPanel/JointSkillCopySelectListItem_line",function(...) module(...,_SU"BaseListViewCell",_PS)
JointSkillCopyProxy=_RM"jointSkillCopy.JointSkillCopyProxy"
CCP_MAP={ccp(170+75,182+20),ccp(184+70,333-30),ccp(187+75,183+51),ccp(192+75,297-70),ccp(170+55,153+10)}
_B(_M,"dispose",793)
function ctor(a)
super.ctor(a)
a._proxy=JointSkillCopyProxy:ins()
a._roadImg=ImageView:create()
a._roadImg:setAnchorPoint(ccp(0,0))
a:addChild(a._roadImg)
end
function setData(a,b,c)
super.setData(a,b,c)
a:clearOpenMotion()
local d=tonumber(b:getData().id)
a._chapterId=d
local e=c%5
if e==0 then e=5 end
if a._lineType~=e then
a._lineType=e
a._roadImg:setPosition(CCP_MAP[e])
a._roadImg:loadTexture(string.format("%scopyRoad/road_%d.png",g.resPathConst.GameImage,e))
end
a._isLast=b:getData().isLast
a._roadImg:setVisible(not a._isLast)
if not a._isLast then
a._chapterDto=g.databaseManager.jointSkillCopyChapterReader:getCopyChapterInfoById(d)
local f=a._chapterDto.nextChapterId
if f then
local h=a._proxy:checkChapterCanAttack(f)
if not h then
g.util:shader(a._roadImg,1,true)
else
g.util:shader(a._roadImg,0,true)
end
end
end
end
_B(_M,"playOpenMotion",7214,"clearOpenMotion",3984) end)
_R("game/modules/jointSkillCopy/jointSkillCopySelectPanel/JointSkillCopySelectSprite",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
JointSkillCopyProxy=_RM"jointSkillCopy.JointSkillCopyProxy"
ListViewUnfixedWidthDto=_RS"ListViewUnfixedWidthDto"
JointSkillCopySelectListItem=_RM"jointSkillCopy.jointSkillCopySelectPanel.JointSkillCopySelectListItem"
JointSkillCopySelectListItem_bg=_RM"jointSkillCopy.jointSkillCopySelectPanel.JointSkillCopySelectListItem_bg"
JointSkillCopySelectListItem_line=_RM"jointSkillCopy.jointSkillCopySelectPanel.JointSkillCopySelectListItem_line"
_B(_M,"dispose",5736)
function ctor(a)
super.ctor(a)
a.proxy=JointSkillCopyProxy:ins()
a:initlayout()
end
function initlayout(a)
a._layout=g.baseJsonUI:new("UI_cuplicate_chooseBg")
a:addChild(a._layout)
a._listView_bg=ListViewWithBaseCellAdapter:new()
a._listView_bg:regUI(a._layout:getUIByName("ListView_bg"),JointSkillCopySelectListItem_bg,341)
a._listView_line=ListViewWithBaseCellAdapter:new()
a._listView_line:regUI(a._layout:getUIByName("ListView_line"),JointSkillCopySelectListItem_line,341)
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a._layout:getUIByName("ListView_cell"),JointSkillCopySelectListItem,341)
a._listView:regScorllViewEventCb(a.scrollHandler,a)
end
function cellLineCreator(a,b,c)
local d="JointSkillCopySelectListItem_line"..(b%5)
local e=a._listView_line:getCellByCellTypeFromPool(d)
if e~=nil then
return e
end
e=JointSkillCopySelectListItem_line:new()
e:setCellType(d)
return e
end
function cellBgCreator(a,b,c)
local d="JointSkillCopySelectListItem_bg"..(b%5)
local e=a._listView_bg:getCellByCellTypeFromPool(d)
if e~=nil then
return e
end
e=JointSkillCopySelectListItem_bg:new()
e:setCellType(d)
return e
end
_B(_M,"scrollHandler",3212,"setMoveEnable",930,"setData",7609,"forceJumpIndex",3225,"upToTopLayer",5034,"recheckData",1774,"createInstance",239) end)
_R("game/modules/jointSkillCopy/star/JointSkillCopyStarInfo",function(...) module(...,seeall("lib.Class"),_PS)
jointSkillCopyProxy=_RM("jointSkillCopy.JointSkillCopyProxy"):ins()
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"dispose",1474,"clearArmatureByIndex",6547,"new",544,"regInfo",8171)
function resetData(a,b)
a._chapterDto=b
local c=a._chapterDto:getProgressMaxStarNum()
local d=jointSkillCopyProxy:getChapterStarNum(a._chapterDto.id)
a._progress_star:setPercent(d/c*100)
a._lb_total_star:setText(string.format("/%d",c))
a._lb_cur_star:setText(d)
a:updateBoxInfo()
end
function updateBoxInfo(a)
local b=a._chapterDto:getBoxNum()
local c=jointSkillCopyProxy:getChapterStarNum(a._chapterDto.id)
local d=a._chapterDto:getProgressMaxStarNum()
local e=a._progress_star:getSize().width
local f=4-b
for h=1,b do
local i=a._chapterDto:getScoreByBoxIndex(h)
a:clearArmatureByIndex(h)
local j=a["_panel_star"..h]
local k=a["_lb_star"..h]
f=f+1
if i then
j:setVisible(true)
j:setPositionX(i*e/d-j:getSize().width/2)
k:setText(tostring(i))
if c>=i then
if a:checkCanGetBoxReward(h)then
a["_armature"..h]=UIEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,0),1,a["_btn_box"..h])
a[string.format("_armature%d_down",h)]=UIEffectUtil:playArmature("baoxiangTX_A_2",nil,ccp(0,0),1,a["_btn_box"..h],-999)
a["_armature"..h]:setScale(0.7)
a[string.format("_armature%d_down",h)]:setScale(0.7)
a["_btn_box"..h]:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_full",f)))
else
a["_btn_box"..h]:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_open",f)))
end
else
local l=string.format("%sbox/%s.png",g.resPathConst.PublicSource,string.format("public_box_%d_close",f))
a["_btn_box"..h]:loadTextureNormal(l)
a:clearArmatureByIndex(h)
end
else
j:setVisible(false)
end
end
for m=b+1,3 do
local n=a["_panel_star"..m]
n:setVisible(false)
end
end
function checkCanGetBoxReward(a,b)
return jointSkillCopyProxy:checkCanGetBoxByIndex(a._chapterDto.id,b)
end
function getRewardHandler(a,b)
local c=function()a:updateBoxInfo()end
g.moduleManager.open(g.panelNameConst.jointSkillCopyStronghBoxPanel,{chapterDto=a._chapterDto,boxIndex=b,cb=c})
end end)
_R("game/modules/jointSkillCopy/star/JointSkillCopyStarInfoSprite",function(...) module(...,_SU"BaseUI",_PS)JointSkillCopyStarRewardCell=_RM"jointSkillCopy.star.JointSkillCopyStarRewardCell"DropItemCell=_RM"copy.common.DropItemCell_noName"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"jointSkillCopyStronghProxy=_RM("jointSkillCopy.strongh.JointSkillCopyStronghProxy"):ins()
_B(_M,"dispose",5446,"ctor",3302)
function initlayout(a)a.layout=g.baseJsonUI:new"UI_cuplicate_InfoPanel_elite"a:addChild(a.layout)a._lb_execution=a.layout:getUIByName"Label_executionNum"a._lb_copper=a.layout:getUIByName"Label_gainPriceNum"a._lb_exp=a.layout:getUIByName"Label_gainExpNum"a._lb_attack_times=a.layout:getUIByName"Label_lessNum"a.layout:getUIByName"Button_buyNum":setVisible(false)a._btn_sweep=a.layout:getUIByName"Button_sweep"a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(a.layout:getUIByName"ListView_reward",JointSkillCopyStarRewardCell,140,3)a._drop_adapter=ListViewWithBaseCellAdapter:new()a._drop_adapter:regUI(a.layout:getUIByName"ListView_drop",DropItemCell,90,5)a.layout:addEvent(a:createTabEvent())a.layout:addTouchBeginSoundMap(a:createTabSound())end
_B(_M,"resetData",2316,"regBtnCb",1524)
function updateLayout(a)local b=g.databaseManager.copyReader:getRowById(a._copyId)local c=g.mainData.petBookData:getOutput(1)/10000 a._lb_copper:setText((b.normal_copper_reward*g.mainData.userdata.level+b.normal_copper_base)*(1+c))a._lb_exp:setText(b.normal_player_reward*g.mainData.userdata.level)local d=b.stamina_cost_win a._lb_execution:setText(d)local e=g.mainData.userdata:getExecution()local f=b.show_loops or{}local h=a:groupDropTb(f)a._drop_adapter:resetData(h)local i=b.get_star local j={b.star_reward1,b.star_reward2,b.star_reward3}local k={}for l,m in ipairs(i)do if j[l]and j[l][1]then k[l]={starId=m,reward=j[l][1],chapter_id=a._chapter_id,copy_id=a._copyId}end end a._list_adapter:resetData(k)local n=jointSkillCopyStronghProxy:getLeftAttackTimes()a._lb_attack_times:setText(n)local o=jointSkillCopyStronghProxy:getStarNumByStronghId(a._chapter_id,a._copyId)if o>=1 then if n>0 then a._btn_sweep:setTitleText(string.format(lang"shen_49",n))a._btn_sweep:setVisible(true)else a._btn_sweep:setVisible(false)end else a._btn_sweep:setVisible(false)end end
_B(_M,"groupDropTb",4807,"createTabEvent",5964,"createTabSound",4110,"createInstance",239) end)
_R("game/modules/jointSkillCopy/star/JointSkillCopyStarRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
jointSkillCopyStronghProxy=_RM("jointSkillCopy.strongh.JointSkillCopyStronghProxy"):ins()
_B(_M,"ctor",1015,"initLayout",5532,"setData",7223)
function refreshUI(a)
local b=a._data.chapter_id
local c=a._data.copy_id
local d=jointSkillCopyStronghProxy:checkStronghStarIsReach(b,c,a._index)
local e=""
if d then
e=string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_cuplicate_icon_reach")
else
e=string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_cuplicate_icon_undone")
end
a._markImg:loadTexture(e)
end end)
_R("game/modules/jointSkillCopy/star/JointSkillCopyStarRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
jointSkillCopyProxy=_RM("jointSkillCopy.JointSkillCopyProxy"):ins()
CopyStarRewardCell=_RM"copy.copyStarReward.CopyStarRewardCell"
COPY_SUCCESS_WIN_TITLE="copy/zhandoushengliTX_hengfu_guang"
_B(_M,"clear",625,"ctor",6350,"initLayout",7135,"winTitleMotion",4395,"startMotion",3925)
function resetData(a)
a._starRewardPanel:removeAllChildrenWithCleanup(true)
local b=jointSkillCopyProxy:getChapterInfoById(a._chapter_id)
if b then
local c=g.databaseManager.copyReader:getCopyInfoById(a._copyId)
local d=b:getStronghStarChangeIndex(a._copyId)
local e=0
local f=30
local h=180
for i,j in ipairs(d)do
local k=CopyStarRewardCell:new()
a._starRewardPanel:addChild(k)
k:setPositionX(e)
k:setData(c.starConditionArr[j],i)
e=e+h+f
end
e=e-f
a._starRewardPanel:setPositionX(-e*.5)
end
end
_B(_M,"backBtnHandler",2560,"createTabEvent",2756,"createTabSound",1974)
function getName(a)return g.panelNameConst.jointSkillCopyStarRewardPanel end end)
_R("game/modules/jointSkillCopy/strongh/JointSkillCopyPassRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"dispose",954,"ctor",4663,"init",1673)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_dota_shousheng")
a:addWidget(a.panel)
a.panel_icon=a.panel:getUIByName("Panel_icon")
a.lb_note=a.panel:getUIByName("Label_6")
a._img_person=a.panel:getUIByName("Image_2")
if a._chapter_id then
local b=g.databaseManager.jointSkillCopyChapterReader:getRowById(a._chapter_id)
local c=b["copy_pic"]
if c then
local d=string.format("%sbody/body_%s.png",g.resPathConst.GameImage,c)
a._img_person:loadTexture(d)
end
end
a._img_word=a.panel:getUIByName("Image_gongxihuode")
a._img_word:loadTexture(g.resPathConst.PublicWordSource.."public_word_shoucitongguanjiangli.png")
a:setOutSideClose(true)
g.util.addLabelStroke(a.lb_note,ccc3(0,0,0))
end
_B(_M,"initData",4904,"close",1893)
function getName(a)return g.panelNameConst.jointSkillCopyPassRewardPanel end end)
_R("game/modules/jointSkillCopy/strongh/JointSkillCopyStronghAttackPanel",function(...) module(...,_SU"BasePanel",_PS)jointSkillCopyStronghProxy=_RM("jointSkillCopy.strongh.JointSkillCopyStronghProxy"):ins()JointSkillCopyStarInfoSprite=_RM"jointSkillCopy.star.JointSkillCopyStarInfoSprite"ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
_B(_M,"dispose",5689,"removeNoter",2,"addNoter",2)
function ctor(a,b,c)super.ctor(a,b,c)a._copyId=c.copyId a._chapter_id=c.chapter_id jointSkillCopyStronghProxy:setStronghId(a._copyId)a:initLayout()a:initHeadImg()a:updateStar()a:setOutSideClose(true)a:addNoter()g.mainData.userdata:bindSetter("execution",a.updateAttackTimes,a)end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_cuplicate_InfoPanel"a:addWidget(a._panel)a._lb_name=a._panel:getUIByName"Label_title"a._img_head=a._panel:getUIByName"Image_head"a._img_light=a._panel:getUIByName"Image_judianLight"a._panel_info=a._panel:getUIByName"Panel_fuben"a._info_sprite=JointSkillCopyStarInfoSprite:new()a._panel_info:addChild(a._info_sprite)local b=g.databaseManager.copyReader:getRowById(a._copyId)a._lb_name:setText(b.name)local c=function()a:fightHandler()end local d=function()a:sweepHandler()end a._info_sprite:regBtnCb(c,d)a._info_sprite:resetData(a._chapter_id,a._copyId)a:updateAttackTimes()a:initResouceUI()end
_B(_M,"initHeadImg",8088,"initResouceUI",4683)
function updateAttackTimes(a)a._can_sweep_times=jointSkillCopyStronghProxy:getLeftAttackTimes()end
_B(_M,"refreshUI",2085)
function updateStar(a)if not a._panel then return end a._star1=a._panel:getUIByName"Image_star1"a._star2=a._panel:getUIByName"Image_star2"a._star3=a._panel:getUIByName"Image_star3"a._star1:setVisible(false)a._star2:setVisible(false)a._star3:setVisible(false)local b=jointSkillCopyStronghProxy:getStarNumByStronghId(a._chapter_id,a._copyId)local c=1 while c<=b do local d=a["_star"..c]d:setVisible(true)c=c+1 end end
function fightHandler(a)local b=function()a:close()end jointSkillCopyStronghProxy:sendAttack(a._chapter_id,a._copyId,b)end
function sweepHandler(a)local b=jointSkillCopyStronghProxy:getStarNumByStronghId(a._chapter_id,a._copyId)if b<3 then g.alertSuspend:showAlert(lang"shen_50")return else local c=1 local d=a._can_sweep_times-c local e=function(b)g.moduleManager.open(g.panelNameConst.jointSkillCopySweepPanel,{data=b,needAddNum=d,copyId=a._copyId,chapter_id=a._chapter_id})a:close()end jointSkillCopyStronghProxy:sendAttackSweep(a._chapter_id,a._copyId,c,e,true)end end
function getName(a)return g.panelNameConst.jointSkillCopyStronghAttackPanel end end)
_R("game/modules/jointSkillCopy/strongh/JointSkillCopyStronghBgCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"dispose",2206,"ctor",223,"removeArmatureRes",3917,"getWidth",76,"getHeight",52,"createInstance",239)
if not _patchedRecheck4BgCell_scripts_game_modules_jointSkillCopy_strongh_JointSkillCopyStronghBgCell_lua_V1 then _patchedRecheck4BgCell_scripts_game_modules_jointSkillCopy_strongh_JointSkillCopyStronghBgCell_lua_V1=true function resetData(a,b)if a.removeArmatureRes then pcall(a.removeArmatureRes,a)end local c=g.databaseManager.backgroundReader:getInfoById(b)if not c then return end local d=ImageView:create()d:setAnchorPoint(ccp(0,0))d:loadTexture(string.format("%s%s.jpg",g.resPathConst.CopyBg,c.pic))d:setPositionY(-g.config.max_desigh_h*.5)a:addChild(d)a._width=d:getContentSize().width a._height=d:getContentSize().height a._urlMap={}for e,f in ipairs(c.effectIds or{})do local h=g.databaseManager.backgroundEffectReader:getRowById(f.id)if h and h.name then local i=string.format("common/%s",h.name)a._urlMap[#a._urlMap+1]=i g.assetManager:loadRes(i)local j=CCArmature:create(h.name)if j and not tolua.isnull(j)then j:setPosition(ccp(f.x or 0,f.y or 0))local k=j.getAnimation and j:getAnimation()if k and k.play then pcall(k.play,k,h.name,-1,-1,1)end if _G.__safeAttachNodeOrWidget then _G.__safeAttachNodeOrWidget(a,j,0)else a:addNode(j)end end end end end end end)
_R("game/modules/jointSkillCopy/strongh/JointSkillCopyStronghBgSprite",function(...) module(...,_SU"BaseUI",_PS)
JointSkillCopyStronghBgCell=_RM"jointSkillCopy.strongh.JointSkillCopyStronghBgCell"
_B(_M,"dispose",123,"ctor",129,"_initLayout",1866)
function resetData(a,b)
a._id=b
a:_clearCells()
local c=g.databaseManager.copyBgReader:getRowById(a._id)
local d=c.bg
local e=g.databaseManager.backgroundReader:getIdArrById(d)
a._cells={}
local f=0
local h=g.config.max_desigh_h
for i,j in ipairs(e)do
local k=JointSkillCopyStronghBgCell:new()
k:resetData(j)
a._cellContainer:addChild(k)
k:setPosition(ccp(f,0))
f=f+k:getWidth()
a._cells[#a._cells+1]=k
local l=k:getHeight()
if l>h then
h=l
end
end
a._width=f
a._height=h
end
_B(_M,"getWidth",76,"getHeight",52,"_clearCells",3985,"createInstance",239) end)
_R("game/modules/jointSkillCopy/strongh/JointSkillCopyStronghBoxItem",function(...) module(...,_SU"BaseUI",_PS)
jointSkillCopyStronghProxy=_RM("jointSkillCopy.strongh.JointSkillCopyStronghProxy"):ins()
_B(_M,"dispose",224,"ctor",6796,"initBoxArmature",7362,"setData",2315)
function refreshLayout(a)
a._boxArmaturePanel:setVisible(false)
a._boxBtn:setVisible(true)
a._shadowImg:setVisible(true)
if jointSkillCopyStronghProxy:getStronghBoxIsGot(a._chapter_id,a._copyId)then
a._boxBtn:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,"public_box_4_open"))
a:clearArmatureByIndex(1)
else
if jointSkillCopyStronghProxy:getStarNumByStronghId(a._chapter_id,a._copyId)>0 then
a._boxArmaturePanel:setVisible(true)
a._boxBtn:setVisible(false)
a._shadowImg:setVisible(false)
else
a._boxBtn:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,"public_box_4_close"))
a:clearArmatureByIndex(1)
end
end
end
_B(_M,"clearArmatureByIndex",4800)
function boxHandler(a)
g.moduleManager.open(g.panelNameConst.jointSkillCopyStronghBoxRewardPanel,
{chapter_id=a._chapter_id,copyId=a._copyId,cb=function()a:refreshLayout()end})
end
_B(_M,"createEvents",2603,"createTabSound",1922,"createInstance",239) end)
_R("game/modules/jointSkillCopy/strongh/JointSkillCopyStronghBoxPanel",function(...) module(...,_SU"BasePanel",_PS)
jointSkillCopyStronghProxy=_RM("jointSkillCopy.strongh.JointSkillCopyStronghProxy"):ins()
DropItemCell=_RM"copy.common.DropItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_type=nil
_B(_M,"dispose",3546,"ctor",5014)
function initLayout(a)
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
local f=jointSkillCopyStronghProxy:getChapterStarNum(a._chapterDto.id)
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
local l=jointSkillCopyStronghProxy:checkCanGetBoxByIndex(k,a._box_index)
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
_B(_M,"_initItemContainer",2289,"_setItemContainerData",7517)
function getReward(a)
jointSkillCopyStronghProxy:sendGetBoxReward(a._chapterDto.id,a._box_index,function()
local b=a._call_back
a:close()
if b then
b()
end
end)
end
_B(_M,"createEventTab",2616,"createTabSound",1933)
function getName(a)return g.panelNameConst.jointSkillCopyStronghBoxPanel end end)
_R("game/modules/jointSkillCopy/strongh/JointSkillCopyStronghBoxRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
DropItemCell=_RM"copy.common.DropItemCell"
jointSkillCopyStronghProxy=_RM("jointSkillCopy.strongh.JointSkillCopyStronghProxy"):ins()
_B(_M,"dispose",2945,"ctor",5680,"initLayout",8206)
function refreshLayout(a)
local b=a._dto.boxReward
a:initItemContainer(a._layout:getUIByName("Panel_mid"))
if#b>4 then
a._list_adapter:resetData(b)
else
a:setItemContainerData(b)
a._list_adapter:resetData({})
end
a._tipsLbl:setText(a._dto.name)
a._rewardBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)
if jointSkillCopyStronghProxy:getStronghBoxIsGot(a._chapter_id,a._dto.id)then
local c=ImageView:create()
c:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_lingqu"))
c:setScale(0.75)
a._rewardBtn:setVisible(false)
a._rewardBtn:getParent():addChild(c)
c:setPosition(ccp(a._rewardBtn:getPositionX(),a._rewardBtn:getPositionY()))
else
if jointSkillCopyStronghProxy:getStarNumByStronghId(a._chapter_id,a._dto.id)>0 then
a._rewardBtn:setTouchEnabled(true)
g.util:shader(a._rewardBtn,0)
else
a._rewardBtn:setTouchEnabled(false)
g.util:shader(a._rewardBtn,1)
end
end
end
_B(_M,"setItemContainerData",7517,"initItemContainer",2289)
function getRewardHandler(a)
jointSkillCopyStronghProxy:sendGetStronghBox(a._chapter_id,a._dto.id,function()
a:refreshLayout()
if a._gotRewardCb then a._gotRewardCb()end
a:close()
end)
end
_B(_M,"createEvents",2617,"createTabSound",1933)
function getName(a)return g.panelNameConst.jointSkillCopyStronghBoxRewardPanel end end)
_R("game/modules/jointSkillCopy/strongh/JointSkillCopyStronghBoxesSprite",function(...) module(...,_SU"BaseUI",_PS)
JointSkillCopyStronghBoxItem=_RM"jointSkillCopy.strongh.JointSkillCopyStronghBoxItem"
jointSkillCopyStronghProxy=_RM("jointSkillCopy.strongh.JointSkillCopyStronghProxy"):ins()
_boxContainer=nil
_B(_M,"dispose",140,"clearAllBox",4980,"ctor",1864,"setBgHeightGap",563)
function resetData(a,b)
a:clearAllBox()
a._chapterId=b
a._boxes={}
local c=jointSkillCopyStronghProxy:getAllBoxByChapter(a._chapterId)
local d=#c
local e=0
local f=0
for h=1,d do
local i=JointSkillCopyStronghBoxItem:new()
i:setData(a._chapterId,c[h])
a._boxContainer:addChild(i)
local j=g.databaseManager.copyReader:getCopyInfoById(c[h])
local k=j.boxPos
local l=k[2]+a._posYGap
if not k[1]then Logger.showFatal("没有设置宝箱的坐标，找@何歆。ID是："..c[h])end
if k[1]>e then e=k[1]end
if l>f then f=l end
i:setPosition(ccp(k[1],l))
table.insert(a._boxes,i)
end
a._maxSize={e,f}
end
_B(_M,"getMaxSize",61,"createInstance",239) end)
_R("game/modules/jointSkillCopy/strongh/JointSkillCopyStronghItem",function(...) module(...,_SU"BaseUI",_PS)
jointSkillCopyStronghProxy=_RM("jointSkillCopy.strongh.JointSkillCopyStronghProxy"):ins()
UIEffectUtil=_RU"UIEffectUtil"
enDialogProxy=_RM("dialog.EnDialogProxy"):ins()
GuideFrameHandUI=_RM"guide.GuideFrameHandUI"
_jsonUI=nil
_nameLbl=nil
_copyId=nil
_B(_M,"dispose",5201,"_createSwordArmature",3994,"ctor",4032)
function _initLayout(a)
a._jsonUI=g.baseJsonUI:new("UI_cuplicate_judian")
a:addChild(a._jsonUI)
a._nameLbl=a._jsonUI:getUIByName("Label_name")
g.util.addLabelStroke(a._nameLbl)
a._headPanel=a._jsonUI:getUIByName("Panel_army")
a._headImg=ImageView:create()
a._headPanel:addChild(a._headImg)
a._swordPanel=a._jsonUI:getUIByName("Panel_sword")
a._starPanel=a._jsonUI:getUIByName("Panel_star")
a._image_shadow=a._jsonUI:getUIByName("Image_shadow")
a._headImg:setTouchEnabled(true)
a._headImg:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_BEGAN then
a:_runHeadClickAction()
elseif c==TOUCH_EVENT_ENDED then
if a._dto.dialogPrefight and jointSkillCopyStronghProxy:isFirstFightByStornghId(a._chapter_id,a._copyId)then
enDialogProxy:showDialog(a._dto.dialogPrefight,function()
jointSkillCopyStronghProxy:setStronghId(a._copyId)
jointSkillCopyStronghProxy:sendAttack(a._chapter_id,a._copyId)
end)
else
AudioEngine.playEffectByID(a._dto.enterEffectId)
g.moduleManager.open(g.panelNameConst.jointSkillCopyStronghAttackPanel,{chapter_id=a._chapter_id,copyId=a._copyId})
end
elseif c==TOUCH_EVENT_CANCELED then
a:_runHeadNormalAction()
end
end)
end
_B(_M,"_runHeadClickAction",5921,"_runHeadNormalAction",5920,"setData",7777,"_refreshHead",7973)
function _headImageRunAction(a)
local b=jointSkillCopyStronghProxy:getStarNumByStronghId(a._chapter_id,a._copyId)
if(b==0)then
local c,d=a._headImg:getPosition()
local e=function()
a:_runHeadNormalAction()
a:_addSwordArmature()
a:_showNodes(true)
UIEffectUtil:playArmatureOnce("fubenrenchuxianTX",nil,ccp(0,0),1,a._image_shadow)
end
local f=CCArray:create()
if(a._dto["monster_jump_type"]==1)then
a._headImg:setPosition(ccp(c,d+300))
f:addObject(CCMoveTo:create(0.3,ccp(c,d)))
else
a._headImg:setPosition(ccp(c+300,d))
f:addObject(CCJumpTo:create(0.3,ccp(c,d),100,1))
end
local g,h=a._headImg:getScaleX(),a._headImg:getScaleY()
f:addObject(CCScaleTo:create(0.03,0.8*g,0.8*h))
f:addObject(CCScaleTo:create(0.03,g,h))
f:addObject(CCScaleTo:create(0.03,0.9*g,0.9*h))
f:addObject(CCScaleTo:create(0.03,g,h))
f:addObject(CCCallFunc:create(e))
a._headImg:runAction(CCSequence:create(f))
else
a:_runHeadNormalAction()
a:_showNodes(true)
end
end
_B(_M,"_addSwordArmature",3206,"_showNodes",3226)
function _refreshStarLbl(a)
a._star1=a._jsonUI:getUIByName("Image_star1")
a._star2=a._jsonUI:getUIByName("Image_star2")
a._star3=a._jsonUI:getUIByName("Image_star3")
a._star1:setVisible(false)
a._star2:setVisible(false)
a._star3:setVisible(false)
local b={}
local c=a._jsonUI:getUIByName("Image_starBg1")
c:setVisible(false)
b[1]=c
c=a._jsonUI:getUIByName("Image_starBg2")
c:setVisible(false)
b[2]=c
c=a._jsonUI:getUIByName("Image_starBg3")
c:setVisible(false)
b[3]=c
local d=31
local e=-d/2*(a._dto.difficulties-1)
for f=1,a._dto.maxStarNum do
b[f]:setVisible(true)
end
local g=jointSkillCopyStronghProxy:getStarNumByStronghId(a._chapter_id,a._copyId)
local h=1
while h<=g do
a["_star"..h]:setVisible(true)
h=h+1
end
if g==0 then
else
a:_clearSwordArmature()
end
end
_B(_M,"_clearSwordArmature",3317,"showLinkGuideHand",7068,"createInstance",239) end)
_R("game/modules/jointSkillCopy/strongh/JointSkillCopyStronghProxy",function(...) module(...,_SC"BaseProxy",_PS)
_ins=nil
fightProxy=require("game.battle.fight.FightProxy"):ins()
CopyAccountDto=_RS"copy.CopyAccountDto"
enDialogProxy=_RM("dialog.EnDialogProxy"):ins()
_chapter_id=nil
_strongh_id=nil
_is_first_fight=nil
_fight_is_success=nil
jointSkillCopyData=g.mainData.jointSkillCopyData
_B(_M,"ins",951)
function _moduleRequestMethodName(a)return g.netConst.CS_JOINTSKILL_COPY_GET_STRONGHINFO end
_B(_M,"_moduleRequestArgs",515)
function parseData(a,b)
for c,d in pairs(b.va_copy)do
d.va_strongh_box_reward=0
end
jointSkillCopyData:setStronghInfoByChapter(a._chapter_id,b["va_copy"])
end
_B(_M,"essentialData",37,"setChapterId",551,"getChapterId",44,"setStronghId",568,"getStronghId",73,"getChapterInfoById",768,"getStronghInfoByChapter",769,"getLeftAttackTimes",511,"getChapterStarNum",2872,"getStarNumByStronghId",3420,"getAllShowStronghIds",2677,"getAllOpenedChapters",1036,"checkHasOpenedByChapterId",4653,"saveOpenedCopyChapter",4403,"isFirstFightByStornghId",2327,"checkHasBoxByStronghId",2310)
function getAllBoxByChapter(a,b)
local c=g.databaseManager.jointSkillCopyChapterReader:getCopyChapterInfoById(b)
local d=c.copyIds
local e={}
for f=1,#d do
local h=d[f]
if a:checkHasBoxByStronghId(h)then
e[#e+1]=h
end
end
return e
end
function checkCurStronghIsFinished(a,b,c)
local d=a:getChapterInfoById(b)
if d then
return d:checkStronghIsFinished(c)
end
end
_B(_M,"getStronghBoxIsGot",3012,"checkCanGetStronghBox",3010,"checkCanGetBoxByIndex",1383)
function sendGetBoxReward(a,b,c,d)
if a:checkCanGetBoxByIndex(b,c)then
g.network:sendMsg(g.netConst.CS_JOINTSKILL_COPY_GET_STAR_REWARD,function(e)a:onGetBoxReward(e,b,c,d)end,{b,c-1})
end
end
function onGetBoxReward(a,b,c,d,e)
if b=="ok"then
local f=g.databaseManager.jointSkillCopyChapterReader:getCopyChapterInfoById(c)
local h=f.rewards[d]
g.rewardManager:addRewardsByFixTb(h,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,h)
local i=a:getChapterInfoById(c)
if i then
i.box_reward_tag:addDecimal(2^(d-1))
end
if e then
e()
end
jointSkillCopyData:updateRedState()
end
end
function sendGetStronghBox(a,b,c,d)
if a:checkCanGetStronghBox(b,c)then
g.network:sendMsg(g.netConst.CS_JOINTSKILL_COPY_GET_STRONGH_REWARD,function(e)a:onGetStronghBox(e,b,c,d)end,{c})
end
end
_B(_M,"onGetStronghBox",6633)
function checkCurStronghIsFinished(a,b,c)
local d=a:getChapterInfoById(b)
if d then
return d:checkStronghIsFinished(c)
end
end
_B(_M,"checkStronghStarIsReach",3534)
function checkIsTheLastStrongh(a,b)
local c=g.databaseManager.jointSkillCopyChapterReader:getLastStronghId()
if c and c==b then
return true
end
end
function addAttackTimes(a,b)jointSkillCopyData:addAttackTimes(b)end
_B(_M,"reduceExecution",1256,"getCopyExp",3859,"checkCanAttack",7144,"groupDrops",6479,"fightForceClose",780)
function sendAttack(a,b,c,d)
if a:checkCanAttack(c)then
g.network:sendMsg(g.netConst.CS_JOINTSKILL_COPY_ATTACK,function(e,f)a:onAttack(e,b,c,d)end,{b,c})
end
end
function onAttack(a,b,c,d,e)
if e then e()end
fightProxy:clearData()
fightProxy:setFightData(b)
local f=false
local h=nil
local i=nil
local j=a:getChapterInfoById(c)
f=j:checkStronghIsPass(d)
if not f then
local k=g.mainData.userdata.level
local l=g.mainData.userdata.vip
local m=g.databaseManager.currentConfigReader:getCopyDircetJumpVipLimit()
if l>=m[3]or k>=m[2]then
f=true
i=m[1]-1
if i and i>0 then
h=string.format(lang("translate_1185"),g.util:getChineseByNum(i))
else
i=nil
end
else
local n=g.databaseManager.currentConfigReader:getCopyJumpCondition()
if l>=n[3]or k>=n[2]then
f=true
i=n[1]-1
if i and i>0 then
h=string.format(lang("translate_1186"),m[3],g.util:getChineseByNum(i))
else
i=nil
end
else
local o=g.databaseManager.currentConfigReader:getCopyShowJumpBtnLimit()
if l>=o[3]and k>=o[2]then
f=true
i=o[1]-1
h=string.format(lang("translate_1187"),n[2],n[3],g.util:getChineseByNum(n[1]))
else
f=false
end
end
end
end
local p=g.databaseManager.copyReader:getCopyInfoById(d)
local q=p._fightInfo
local r=p.attackControls
local s={
bgPic=q.pic,
bgSound=q.music,
appearance_type=q.appearance_type,
dialog=q.dialog,
fightCondition=q.judge,
hideFightEffect=not p.isStartFightMotion,
isJump=true,
jumpRound=i,
jumpConditionStr=h,
showHero=q.fightShowHero,
isShowBarrageBtn=true
}
fightProxy:setFightBaseData(s)
fightProxy:setFightOperateType(r)
a.battleInfo=q
g.battleManager:creatFight(g.fightConst.JOINTSKILL_COPY,{id=d,chapter_id=c})
a._is_first_fight=a:isFirstFightByStornghId(c,d)
end
function sendPass(a,b,c,d)
g.network:sendMsg(g.netConst.CS_JOINTSKILL_COPY_PASS,function(b)a:onSuccessPass(b,c,d)end,{c,d,b})
end
function onSuccessPass(a,b,c,d)
local e=tonumber(b["battle_result"]or 0)
local f=tonumber(b["star_status"]or 0)
if e==0 then
a:fightFailed()
elseif e==1 then
a._fight_is_success=true
local h=a:getChapterInfoById(c)
if h then
local i=h:checkIsPassed()
local j=h:getStronghStarNumById(d)
local k=false
local l=h.star_num
h:changeStarNumByStrongh(d,f)
local m=h.star_num
if m>l then
k=true
end
local n=h:checkIsPassed()
local o=false
if not i and n then
o=true
end
local p=g.databaseManager.copyReader:getCopyInfoById(d)
a:reduceExecution(p.executionSpendSuccess)
a:addAttackTimes(1)
local q=b["drop"]
g.mainData.userdata:addCopper(q.copper)
local r=a:getCopyExp(d)
local s=function()
local c=CopyAccountDto:new()
c.type=CopyAccountDto.TYPE_COPY_ELITE
c.exp=r
c.starNum=h:getStronghStarNumById(d)
c.backCb=function()
g.moduleManager.backScene()
if not i and n then
end
end
c.drop,c.copper=a:groupDrops(b["drop"])
c.motionEndCb=function()
g.mainData.heroFormationData:addExp2MajorHero(r)
end
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=c})
end
local t=function()
if k then
jointSkillCopyData:successAttackChapter(c)
a:dealStarReward(h,d)
g.moduleManager.open(g.panelNameConst.jointSkillCopyStarRewardPanel,{chapter_id=c,id=d,
backCb=function()
s()
end})
else
s()
end
end
local u=g.databaseManager.jointSkillCopyChapterReader:getCopyChapterInfoById(c)
if o and u.first_pass_reward and#u.first_pass_reward>0 then
local v={}
v.data=u.first_pass_reward[1]
v.cb=t
v.chapter_id=c
g.rewardManager:addRewardsByFixTb(u.first_pass_reward,false)
g.moduleManager.open(g.panelNameConst.jointSkillCopyPassRewardPanel,v)
else
t()
end
end
end
end
_B(_M,"dealStarReward",5585,"fightSuccess",1861,"fightFailed",4809,"breakSweep",105)
function sendAttackSweep(a,b,c,d,e,f)
if a:checkCanAttack(c,d)then
a._breakSweepCb=false
g.network:sendMsg(g.netConst.CS_JOINTSKILL_COPY_SWEEP,function(f)a:sweepSuccess(f,b,c,d,e)end,{b,c,d,a._isMultipleNum},f)
end
end
function sweepSuccess(a,b,c,d,e,f)
local h=b[1]
local function i()
local b={}
table.insert(b,h)
if not a._breakSweepCb and f~=nil then f(b)end
end
local j=g.databaseManager.copyReader:getCopyInfoById(d)
a:reduceExecution(j.executionSpendSuccess*e)
a:addAttackTimes(e)
local k=true
if(not g.moduleManager:checkHasOpenPanel(g.panelNameConst.jointSkillCopySweepPanel))then
k=false
i()
end
local l=a:getCopyExp(d)
g.mainData.heroFormationData:addExp2MajorHero(l*e)
local m=h.copper
g.mainData.userdata:addCopper(m)
if k then
i()
end
end
_B(_M,"checkFightBackToCopyEndDialog",6989) end)
_R("game/modules/jointSkillCopy/strongh/JointSkillCopyStronghRoadSprite",function(...) module(...,_SU"BaseUI",_PS)
JointSkillCopyStronghItem=_RM"jointSkillCopy.strongh.JointSkillCopyStronghItem"
jointSkillCopyStronghProxy=_RM("jointSkillCopy.strongh.JointSkillCopyStronghProxy"):ins()
_proxy=nil
_points=nil
_pointContainer=nil
_chapterId=nil
_maxSize=nil
COPY_SWORD_ARMATURE_URL="copy/fubenjian"
_B(_M,"dispose",4048,"clearSceneArmature",5848,"clearAllPoints",4982,"ctor",6264)
function refreshData(a,b)
a:clearAllPoints()
a._chapterId=b
local c=g.databaseManager.jointSkillCopyChapterReader:getCopyChapterInfoById(b)
a:reloadSceneArmature()
a._points={}
local d=jointSkillCopyStronghProxy:getAllShowStronghIds(a._chapterId)or{}
local e=#d
local f=0
local h=0
a._hasMotionShowItem=false
for i=1,e do
local j=JointSkillCopyStronghItem:new()
a._pointContainer:addChild(j)
local k=g.databaseManager.copyReader:getCopyInfoById(d[i])
local l=k.pos
local m=l[2]+a._posYGap
if l[1]>f then f=l[1]end
if m>h then h=m end
j:setPosition(ccp(l[1],m))
j:setData(d[i],a._chapterId)
table.insert(a._points,j)
end
a._maxSize={f,h}
end
function reloadSceneArmature(a)
local b=a._chapterId
local c=g.databaseManager.jointSkillCopyChapterReader:getCopyChapterInfoById(b)
local d=c.sceneEffect
if#d%3~=0 then
Logger.showFatal(string.format("副本章节的effect填写不正确，数组长度应该是3的倍数，章节ID为:%d",a._chapterId))
return
end
if a._lastEffects~=d then
a:clearSceneArmature()
a._lastEffects=d
local e=1
local f=#d
while f>e do
a:loadSceneArmature(d[e],d[e+1],d[e+2])
e=e+3
end
end
end
_B(_M,"loadSceneArmature",6715,"setBgHeightGap",563,"getMaxSize",61,"changeHasMotionShowItem",109,"checkHasMotionItem",51,"_motion2ShowItem",36,"showLinkGuideHand",5175,"createInstance",239) end)
_R("game/modules/jointSkillCopy/strongh/JointSkillCopyStronghScene",function(...) module(...,_SU"BaseScene",_PS)JointSkillCopyStronghRoadSprite=_RM"jointSkillCopy.strongh.JointSkillCopyStronghRoadSprite"JointSkillCopyStronghBgSprite=_RM"jointSkillCopy.strongh.JointSkillCopyStronghBgSprite"JointSkillCopyStronghBoxesSprite=_RM"jointSkillCopy.strongh.JointSkillCopyStronghBoxesSprite"FormationUtil=_RM"heroFormation.FormationUtil"JointSkillCopyStarInfo=_RM"jointSkillCopy.star.JointSkillCopyStarInfo"enDialogProxy=_RM("dialog.EnDialogProxy"):ins()UIEffectUtil=require"ui.UIEffectUtil"jointSkillCopyData=g.mainData.jointSkillCopyData jointSkillCopyProxy=_RM("jointSkillCopy.JointSkillCopyProxy"):ins()jointSkillCopyStronghProxy=_RM("jointSkillCopy.strongh.JointSkillCopyStronghProxy"):ins()baoxiangTX_A="common/baoxiangTX_A"baoxiangTX="common/baoxiangTX"baoxiangTX_A_1="common/baoxiangTX_A_1"baoxiangTX_A_2="common/baoxiangTX_A_2"
_B(_M,"dispose",4687,"clear",6747)
function removeRes(a)g.assetManager:removeRes(baoxiangTX_A)g.assetManager:removeRes(baoxiangTX)g.assetManager:removeRes(baoxiangTX_A_1)g.assetManager:removeRes(baoxiangTX_A_2)g.assetManager:removeRes"common/BG_emengfubenTX_1"end
function loadRes(a)g.assetManager:loadRes(baoxiangTX_A)g.assetManager:loadRes(baoxiangTX)g.assetManager:loadRes(baoxiangTX_A_1)g.assetManager:loadRes(baoxiangTX_A_2)g.assetManager:loadRes(baoxiangTX_A_2)g.assetManager:loadRes"common/BG_emengfubenTX_1"end
_B(_M,"addBindable",1195,"removeBindable",636,"ctor",5524)
function enterShow(a)local b=a._tb.copyChapterId jointSkillCopyStronghProxy:setChapterId(b)a._openCopyId=a._tb.copyId jointSkillCopyStronghProxy:setStronghId(a._openCopyId)if jointSkillCopyStronghProxy:getStronghInfoByChapter(b)then a:dataReady()else jointSkillCopyStronghProxy:checkDataAvialable(function()a:dataReady()end)end end
function dataReady(a)a:sceneReady()local b=a._tb.copyChapterId local c=jointSkillCopyStronghProxy:getAllShowStronghIds(b)a:initLayout()a:addBindable()if a._openCopyId and a._openCopyId==a._tb.copyId and not jointSkillCopyStronghProxy:isFirstFightByStornghId(b,a._openCopyId)then g.moduleManager.open(g.panelNameConst.jointSkillCopyStronghAttackPanel,{chapter_id=b,copyId=a._openCopyId})end end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_jointSkillCopy_main"a:addWidget(a._panel)a._panel:addEvent(a:createTabEvent())a._panel:addTouchBeginSoundMap(a:createTabSound())a._bgPanel=a._panel:getUIByName"Panel_bg"a.armaBg=a._panel:getUIByName"Panel_armaBg"a._motionContainer=a._panel:getUIByName"ScrollView_Bg"a._nameLbl=a._panel:getUIByName"Label_name"a._formationTipLbl=a._panel:getUIByName"Label_tag"a.btn_formation=a._panel:getUIByName"Button_formation"a._formationTipImg=a._panel:getUIByName"Image_tag"a._lb_attack=a._panel:getUIByName"Label_attackNum"a._btn_last=a._panel:getUIByName"Button_last"a._btn_next=a._panel:getUIByName"Button_next"g.util.addLabelStroke(a._formationTipLbl,ccc3(00,00,00))a:addSubComp()a:initStarInfo()a:initRedPoint()a:normalBtnHandler()a:checkFormationStatus()UIEffectUtil:playArmature("BG_emengfubenTX_1",nil,ccp(568,320),1,a.armaBg,3)end
function initStarInfo(a)a._starInfo=JointSkillCopyStarInfo:new()a._starInfo:regInfo(a._panel)end
_B(_M,"initRedPoint",1545)
function addSubComp(a)a._bgSprite=JointSkillCopyStronghBgSprite:new()a._bgPanel:addChild(a._bgSprite)a._road=JointSkillCopyStronghRoadSprite:new()a._road:setPositionY(-g.config.fixSize.height/2)a._bgPanel:addChild(a._road)a._boxes=JointSkillCopyStronghBoxesSprite:new()a._boxes:setPositionY(-g.config.fixSize.height/2)a._bgPanel:addChild(a._boxes)end
_B(_M,"jump2DesCopy",5494,"normalBtnHandler",4599)
function refreshData(a,b)a._copyChapterDto=g.databaseManager.jointSkillCopyChapterReader:getCopyChapterInfoById(b)a._nameLbl:setText(a._copyChapterDto.name)a._bgSprite:resetData(b)a._bgHeightGap=a._bgSprite:getHeight()-768 a._road:setBgHeightGap(a._bgHeightGap)a._road:refreshData(b)a._road:showLinkGuideHand(a._openCopyId)a._starInfo:resetData(a._copyChapterDto)a._boxes:setBgHeightGap(a._bgHeightGap)a._boxes:resetData(b)a:updateNum()a:checkFormationStatus()local c=a._road:getMaxSize()local d=a._boxes:getMaxSize()local e=jointSkillCopyStronghProxy:getAllShowStronghIds(b)local f=a._copyChapterDto.copyIds if#e==#f then a._motionContainer:setInnerContainerSize(CCSize(a._bgSprite:getWidth(),a._bgSprite:getHeight()))else local h=a:_caleMaxNum(c[1]+250,d[1]+250,g.config.visibleSize.width)if h>a._bgSprite:getWidth()then h=a._bgSprite:getWidth()end local i=a:_caleMaxNum(c[2]+400,d[2]+400,g.config.visibleSize.height)if i>a._bgSprite:getHeight()then i=a._bgSprite:getHeight()end a._motionContainer:setInnerContainerSize(CCSize(h,i))end if not jointSkillCopyStronghProxy:checkHasOpenedByChapterId(b)then jointSkillCopyStronghProxy:saveOpenedCopyChapter(b)a._road:reloadSceneArmature()if a._copyChapterDto.firstDialogId then enDialogProxy:showDialog(a._copyChapterDto.firstDialogId)end end a:_playBgMusic()a:playBgEffectSound()end
function updateNum(a)local b=jointSkillCopyProxy:getLeftAttackTimes()a._lb_attack:setText(b)end
_B(_M,"checkFormationStatus",7267,"creatRedPoint",5972,"playBgEffectSound",4244,"_pauseEffect",1477,"_playBgMusic",157,"getBgMusicId",1582,"_caleMaxNum",4737,"jumpToPercentBothDirection",2046,"getMotionContainerX",1218)
function getRoadJumpPercent(a)local function b(b)local c,d=0,0 if b.pos[1]+200<g.config.visibleSize.width then c=0 else c=(b.pos[1]+200)/a._motionContainer:getInnerContainerSize().width*100 if c>100 then c=100 end end if b.pos[2]+a._bgHeightGap+300<g.config.visibleSize.height then d=0 else d=(b.pos[2]+a._bgHeightGap-200)/(a._motionContainer:getInnerContainerSize().height-640)*100 if d>100 then d=100 end end d=100-d return c,d end local c,d=0,0 if a._tb and(not a._tb.copyId)then local e=jointSkillCopyStronghProxy:getAllShowStronghIds(a._tb.copyChapterId)if e and(#e>0)then a._tb.copyId=e[#e]end end if a._tb and a._tb.copyId then local f=g.databaseManager.copyReader:getCopyInfoById(a._tb.copyId)if f.chapterId==a._tb.copyChapterId then return b(f)end else local h=jointSkillCopyStronghProxy:getAllShowStronghIds(a._copyChapterDto.id)if h and(#h>0)then local i=h[#h]local j=g.databaseManager.copyReader:getCopyInfoById(i)return b(j)end end local k=a._road:getMaxSize()[1]+200 if k<g.config.visibleSize.width then k=0 end c=k/a._motionContainer:getInnerContainerSize().width*100 k=a._road:getMaxSize()[2]+300 if k<g.config.visibleSize.height then k=0 end d=k/a._motionContainer:getInnerContainerSize().height*100 d=100-d return c,d end
function updateJumpButton(a)a._btn_last:stopAllActions()a._btn_next:stopAllActions()a._btn_last:setPosition(ccp(82,163))a._btn_next:setPosition(ccp(1029,163))if not a._copyChapterDto then return nil end local b=a._copyChapterDto.preChapterId if b then a._btn_last:setVisible(true)g.uiEffectUtil:playFloat(a._btn_last,ccp(-10,0),ccp(10,0),.5)else a._btn_last:setVisible(false)end local c=a._copyChapterDto.nextChapterId if c and jointSkillCopyProxy:checkChapterCanAttack(c)then a._btn_next:setVisible(true)g.uiEffectUtil:playFloat(a._btn_next,ccp(-10,0),ccp(10,0),.5)else a._btn_next:setVisible(false)end end
_B(_M,"backScene",1752,"backBtnHandler",531,"formationHandler",1728)
function nextChapterHandler(a)if not a._copyChapterDto then return nil end local b=a._copyChapterDto.nextChapterId if b and jointSkillCopyProxy:checkChapterCanAttack(b)then a._tb={copyChapterId=b,backBtnCb=function()end}local c=a._tb.copyChapterId jointSkillCopyStronghProxy:setChapterId(c)if jointSkillCopyStronghProxy:getStronghInfoByChapter(c)then a:jump2DesCopy()else jointSkillCopyStronghProxy:checkDataAvialable(function()a:jump2DesCopy()end)end end end
function lastChapterHandler(a)if not a._copyChapterDto then return nil end local b=a._copyChapterDto.preChapterId if b and jointSkillCopyProxy:checkChapterCanAttack(b)then a._tb={copyChapterId=b,backBtnCb=function()end}local c=a._tb.copyChapterId jointSkillCopyStronghProxy:setChapterId(c)if jointSkillCopyStronghProxy:getStronghInfoByChapter(c)then a:jump2DesCopy()else jointSkillCopyStronghProxy:checkDataAvialable(function()a:jump2DesCopy()end)end end end
function createTabEvent(a)local b={}b.Button_back=function(...)a:backBtnHandler()end b.Button_formation=function()a:formationHandler()end b.Button_next=function()a:nextChapterHandler()end b.Button_last=function()a:lastChapterHandler()end b.Button_add=function()jointSkillCopyProxy:openQuickBuyPanel()end return b end
_B(_M,"createTabSound",5385) end)
_A("game/modules/jointSkillCopy/struct/JointSkillCopyChapterDto","game/modules/darkGoldCopy/struct/DarkGoldCopyChapterDto")
_R("game/modules/jointSkillCopy/struct/JointSkillCopyChapterInfoDto",function(...) module(...,seeall("lib.Class"),_PS)BitArray=require("lib.BitArray")
_B(_M,"ctor",4417)
function setData(a,b,c)
if b then
local d={}
local e=g.databaseManager.jointSkillCopyChapterReader:getCopyChapterInfoById(b)
a.map_strongh_ids=e.copyIds
a.chapter_id=b
a.is_pass=false
a.box_num=#e.scores
a.box_reward_tag=BitArray:new()
a.star_num=0
local f=0
if c then
a.star_num=c.star or 0
f=c.prize or 0
if c.is_pass and c.is_pass==1 then
a.is_pass=true
end
end
a.box_reward_tag:setDecimal2BitArray(f)
end
end
_B(_M,"setStronghInfo",6986,"getStronghInfo",96,"checkIsPassed",89)
function checkIsFinished(a)
if a:checkIsPassed()then
local b=g.databaseManager.jointSkillCopyChapterReader:getCopyChapterInfoById(a.chapter_id)
local c=b:getMaxStarNum()
if a.star_num>=c then
return true
end
end
end
function checkHasBoxReward(a)
local b=g.databaseManager.jointSkillCopyChapterReader:getRowById(a.chapter_id)
local c=b["score_require"]
for d,e in pairs(c)do
local f=a.box_reward_tag:getBitValueByIndex(d)
if a.star_num>=e and f==0 then
return true
end
end
end
function checkCanGetBoxByIndex(a,b)
local c=g.databaseManager.jointSkillCopyChapterReader:getRowById(a.chapter_id)
local d=c["score_require"]
if b<=a.box_num then
local e=d[b]
local f=a.box_reward_tag:getBitValueByIndex(b)
if f==0 and a.star_num>=e then
return true
end
end
end
_B(_M,"getAllShowStronghIds",7213,"getStronghStarNumById",6349,"checkStronghIsFinished",4565,"checkStronghStarIsReach",4584,"checkStronghIsPass",3400,"retsetStarNum",6383,"calculateIsPass",6452,"changeStarNumByStrongh",6536,"getStronghStarChangeIndex",6533,"checkCanGetStronghBox",4721,"getStronghBoxIsGot",3254,"setStronghBoxIsGot",2882) end)
_R("game/modules/jointSkillCopy/sweep/JointSkillCopySweepItem",function(...) module(...,_SU"BaseListViewCell",_PS)jointSkillCopyStronghProxy=_RM("jointSkillCopy.strongh.JointSkillCopyStronghProxy"):ins()ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"DropItemCell_sweep=_RM"copy.common.DropItemCell_sweep"_nameLbl=nil _timesLbl=nil _expNumLbl=nil _copperNumLbl=nil _listViewAdapter=nil _noDropLbl=nil
_B(_M,"dispose",2942,"ctor",7115,"getCopyId",512,"getDropsReward",770,"setData",8016,"showMotion",558,"clearData",2337) end)
_R("game/modules/jointSkillCopy/sweep/JointSkillCopySweepItemTotal",function(...) module(...,_SU"BaseListViewCell",_PS)jointSkillCopyStronghProxy=_RM("jointSkillCopy.strongh.JointSkillCopyStronghProxy"):ins()ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"DropItemCell_sweep=_RM"copy.common.DropItemCell_sweep"_nameLbl=nil _timesLbl=nil _expNumLbl=nil _copperNumLbl=nil _listViewAdapter=nil _noDropLbl=nil
_B(_M,"dispose",2942,"ctor",7282,"getCopyId",512,"getDropsReward",770,"setData",7656,"showMotion",558,"clearData",2337) end)
_R("game/modules/jointSkillCopy/sweep/JointSkillCopySweepPanel",function()return function(...) module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"JointSkillCopySweepItem=_RM"jointSkillCopy.sweep.JointSkillCopySweepItem"JointSkillCopySweepItemTotal=_RM"jointSkillCopy.sweep.JointSkillCopySweepItemTotal"jointSkillCopyStronghProxy=_RM("jointSkillCopy.strongh.JointSkillCopyStronghProxy"):ins()TX_URL1="copy/saodangtubiaoTX"wupinhuode_huodejiangli_down1="gainItem/wupinhuode_huodejiangli_down1"TemplateItem=_RS"item.TemplateItem"
function clear(a)g.assetManager:removeRes(TX_URL1)g.assetManager:removeRes(wupinhuode_huodejiangli_down1)g.mainData.userdata:unbindSetter("level",a)a:removeNoter()jointSkillCopyStronghProxy:breakSweep()a:clearTimer()if a._list_adapter then a._list_adapter:dispose()end a._list_adapter=nil a._panel=nil super.clear(a)end
_B(_M,"clearTimer",5851,"addNoter",1442,"removeNoter",846,"ctor",6973,"showFinished",1032,"initLayout",7493,"initDropItems",2705)
function initListView(a)a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(a._panel:getUIByName"ListView_saoDang",JointSkillCopySweepItem,150,3)a._list_adapter:regCellCreater(a.createListViewCell,a)a._list_adapter:setBoundariesGap(0,50)a:addHistoryData(a._data)a._dataLen=#a._data a._list_adapter:resetData(a._data)end
_B(_M,"levelChange",110,"lvupPanelClose",787,"addData",5659,"updateDropItems",2,"startSweepingLblAction",6924,"recircleTimer",5994)
function reSweep(a)a:clearTimer()if a._pauseSweep or a._isComplete then return end local b=tonumber(jointSkillCopyStronghProxy:getLeftAttackTimes())or 0 if b<1 or(a._needAddNum or 0)<1 then a:sweepEnd()return end local c=g.databaseManager.currentConfigReader:getSweepItemId()if c then local d=g.mainData.bagData:getNumByTempId(c)if d<1 then g.alertSuspend:showAlert(lang"shen_113")a:sweepEnd()return end end if jointSkillCopyStronghProxy.checkCanAttack and not jointSkillCopyStronghProxy:checkCanAttack(a._copyId,1)then a:sweepEnd()return end local e=false if g and g.timerManager then a._sweepWatchdogTimerId=g.timerManager:addTimer(3.0,function()if e then return end e=true a:clearTimer()if not a._isComplete and a.sweepEnd then a:sweepEnd()end end,nil,1)end local function f(b)if e then return end e=true a:clearTimer()if not a.addHistoryData then return end if type(b)=="table"and b[1]then a:addHistoryData(b)a:addData(b[1])a:updateDropItems()else a:sweepEnd()return end a._needAddNum=(a._needAddNum or 1)-1 a:recircleTimer()end if jointSkillCopyStronghProxy:sendAttackSweep(a._chapter_id,a._copyId,1,f,true)==false then e=true a:clearTimer()a:sweepEnd()end end
_B(_M,"sweepEnd",5499,"overlapTotalRewards",7437)
function createListViewCell(a,b,c)local d=1 local e=JointSkillCopySweepItem if c.isTotal then e=JointSkillCopySweepItemTotal d=2 end local f=a._list_adapter:getCellByCellTypeFromPool("CopySweepCellType_"..d)if f~=nil then a:checkCellMotion(b,f)return f end f=e:new()f:setCellType("CopySweepCellType_"..d)a:checkCellMotion(b,f)return f end
_B(_M,"checkCellMotion",948,"completeHandler",2735,"createTabEvent",2592,"createTabSound",1821)
function getName(a)return g.panelNameConst.jointSkillCopySweepPanel end
if not _patchedRecheck5SubCopySweepV1 then _patchedRecheck5SubCopySweepV1=true local i=ctor function ctor(a,b,c)c=type(c)=="table"and c or{}c.data=type(c.data)=="table"and c.data or{}return i(a,b,c)end function addHistoryData(a,b)a._totalData=a._totalData or{}for c,d in ipairs(type(b)=="table"and b or{})do a._totalData[#a._totalData+1]=d end end if initDropItems and HeroLegendCopySweepItem then function initDropItems(a)local b=a._panel:getUIByName"Panel_location1"local c=a._panel:getUIByName"Panel_location2"a._dto=(a._copyId and g.databaseManager.copyReader:getCopyInfoById(a._copyId))or nil local d=(a._dto and type(a._dto.heroOrEquipDrop)=="table")and a._dto.heroOrEquipDrop or{}local e=#d if b then b:setVisible(e>0)end if c then c:setVisible(e>1)end if e==1 and b and c then b:setPositionY((b:getPositionY()+c:getPositionY())/2)end for f,h in ipairs(d)do local i={g.priceTypeConst.ITEM,h,0}local j=g.priceIconFactory:createIconByTable(i,g.priceTypeConst.TYPE_6,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)local k=a._panel:getUIByName(string.format("Panel_item%d",f))if k and j then k:addChild(j)end end end end end end end,true)
