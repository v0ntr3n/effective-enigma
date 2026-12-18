local _P=require("packs.init")local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SU=_P.su local
_SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru _R(
"game/modules/heroLegend/HeroLegendItemPanel",function(...)module(...,_SU"BasePanel",_PS)TemplateHeroLegendTipsUI=_RU
"commonTipsUI.TemplateHeroLegendTipsUI"function ctor(a,b,c)super.ctor(a)if type(c)~="table"then if a.abortCtor then a:abortCtor()
else a._closedDuringCtor=true end return end a:setOutSideClose(true)a.item=c["item"]a.is_tempalte_item=c[
"is_tempalte_item"]or false a:initLayout()end function initLayout(a)a._ui=TemplateHeroLegendTipsUI:new({item=a.item,
is_tempalte_item=a.is_tempalte_item})a._ui.closeCb=a.close a._ui.closeCbParam=a a:addWidget(a._ui)local b=a._ui:getSize()
a._ui:setPosition(ccp((g.config.fixSize.width-b.width)*0.5,(g.config.fixSize.height-b.height)*0.5))end function getName(
a)return g.panelNameConst.heroLegendItemPanel end end)_R("game/modules/heroLegend/HeroLegendRedManager",function(...)
module(...,seeall("lib.Class"),_PS)_B(_M,"ins",951,"dispose",167,"removeNoter",3677,"ctor",960)function addNoter(a)
regNotification(g.noteConst.NOTE_HEROLEGEND_COPY_RED,a.updateRedState,a)regNotification(g.noteConst.NOTE_HEROLEGEND_BOOK_RED_POINT,
a.updateRedState,a)regNotification(g.noteConst.NOTE_HEROLEGEND_RAFFLE_RED_POINT,a.updateRedState,a)end function
updateRedState(a,b)if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_113)then local c=g.mainData.heroLegendCopyData:getShowRed()
local d=g.mainData.heroLegendBookData:getRedState()local e=g.mainData.heroLegendRaffleData:getRedState()local f=c or d
or e sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_HEROLEGEND,isShow=f})end end
end)_R("game/modules/heroLegend/HeroLegendScene",function(...)module(...,_SU"BaseScene",_PS)UIEffectUtil=_RU
"UIEffectUtil"EffectSpineSprite=require("game.sprite.spineSprite.EffectSpineSprite")function dispose(a)a.spineSprite:dispose()
a:removeRes()a:removeNoter()super.dispose(a)end _B(_M,"removeNoter",3677)function addNoter(a)regNotification(g.noteConst.NOTE_HEROLEGEND_COPY_RED,
a.updateCopyRed,a)regNotification(g.noteConst.NOTE_HEROLEGEND_BOOK_RED_POINT,a.updateBookRed,a)regNotification(g.noteConst.NOTE_HEROLEGEND_RAFFLE_RED_POINT,
a.updateRaffleRed,a)end function removeRes(a)g.assetManager:removeRes("common/wujiangliezhuanTX_cj")g.assetManager:removeRes(
"common/wujiangliezhuanTX_sanguoce")g.assetManager:removeRes("common/wujiangliezhuanTX_wujiang")g.assetManager:removeRes(
"common/wujiangliezhuanTX_shangdian")end function loadRes(a)g.assetManager:loadRes("common/wujiangliezhuanTX_cj")g.assetManager:loadRes(
"common/wujiangliezhuanTX_sanguoce")g.assetManager:loadRes("common/wujiangliezhuanTX_wujiang")g.assetManager:loadRes(
"common/wujiangliezhuanTX_shangdian")end function ctor(a,b)super.ctor(a,b)a:loadRes()a:dataReady()end function dataReady(
a)a:initLayout()a:addNoter()a:sceneReady()end function sceneReady(a)super.sceneReady(a)a:updateRed()end function
initLayout(a)a._panel=g.baseJsonUI:new("UI_heroLegend_main_interface")a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(
a:createTabSound())a:addWidget(a._panel)a._img_shop_red=a._panel:getUIByName("Image_red_shop")a._img_book_red=a._panel:getUIByName(
"Image_red_sanguoce")a._img_raffle_red=a._panel:getUIByName("Image_red_cangshuge")a._img_copy_red=a._panel:getUIByName(
"Image_red_wujiangliezhuan")local b=a._panel:getUIByName("Image_zhuanjishangdian")local c=a._panel:getUIByName(
"Image_sanguoce")local d=a._panel:getUIByName("Image_cangshuge")local e=a._panel:getUIByName("Image_wujiangliezhuan")b:setTag(
1)c:setTag(2)d:setTag(3)e:setTag(4)UIEffectUtil:playArmature("wujiangliezhuanTX_cj",nil,ccp(600,320),1,a._panel)a._book_armature
=UIEffectUtil:playArmature("wujiangliezhuanTX_sanguoce",nil,ccp(0,0),1,c)UIEffectUtil:playArmature(
"wujiangliezhuanTX_wujiang",nil,ccp(0,0),1,e)UIEffectUtil:playArmature("wujiangliezhuanTX_shangdian",nil,ccp(0,0),1,b)
local f={a._panel:getUIByName("Image_shopLight"),a._panel:getUIByName("Image_sanguoceLight"),a._panel:getUIByName(
"Image_cangshugeLight"),a._panel:getUIByName("Image_copyLight")}for h,i in pairs(f)do i:setVisible(false)end local j={
function()a:shopHandler()end,function()a:bookHandler()end,function()a:raffleHandler()end,function()a:copyHandler()end}
local k={529,530,532,531}local function l(b,c)local d=b:getTag()if c==TOUCH_EVENT_BEGAN then b:setScale(1.02)AudioEngine.playEffectByID(
k[d])if f[d]then f[d]:setVisible(true)end if d==2 then a._book_armature:setScale(1.02)end else local e=false if c==
TOUCH_EVENT_ENDED then e=true if j[d]then j[d]()end elseif c==TOUCH_EVENT_CANCELED then e=true end if e then b:setScale(
1)if f[d]then f[d]:setVisible(false)end if d==2 then a._book_armature:setScale(1)end end end end b:addTouchEventListener(
l)c:addTouchEventListener(l)d:addTouchEventListener(l)e:addTouchEventListener(l)local m=EffectSpineSprite:new("dayan",
"dayan")m:setPosition(ccp(568,320))a._panel:addChild(m)m:playAnimation("dayan",true)a.spineSprite=m end function
updateRed(a)a:updateCopyRed()a:updateBookRed()a:updateRaffleRed()a._img_shop_red:setVisible(false)end function
updateCopyRed(a)local b=g.mainData.heroLegendCopyData:getShowRed()a._img_copy_red:setVisible(b)end function
updateBookRed(a)local b=g.mainData.heroLegendBookData:getRedState()a._img_book_red:setVisible(b)end function
updateRaffleRed(a)local b=g.mainData.heroLegendRaffleData:getRedState()a._img_raffle_red:setVisible(b)end _B(_M,
"shopHandler",1192)function raffleHandler(a)g.moduleManager.open(g.panelNameConst.heroLegendRafflePanel)end _B(_M,
"copyHandler",1731)function bookHandler(a)g.moduleManager.open(g.panelNameConst.heroLegendBookChapterPanel)end _B(_M,
"closeHandler",531,"createEventTable",2600,"createTabSound",1920)function backScene(a)super.backScene(a)a:updateRed()end
end)_R("game/modules/heroLegend/copy/HeroLegendCopyCell",function(...)module(...,_SU"BaseListViewCell",_PS)
HeroLegendCopyProxy=_RM"heroLegend.copy.HeroLegendCopyProxy"BaseCountryIcon=_RS"icon.BaseCountryIcon"function dispose(a)
a._chapter_dto=nil a._proxy=nil a:removeBindable()a:removeNoter()a:removeLihui()super.dispose(a)end _B(_M,
"removeBindable",2,"addBindable",2,"removeNoter",2,"addNoter",2,"removeLihui",3191)function ctor(a)super.ctor(a)a._proxy
=HeroLegendCopyProxy:ins()a:initLayout()a:addBindable()a:addNoter()end function initLayout(a)a._panel=g.baseJsonUI:new(
"UI_heroLegend_copy_cell")a:addChild(a._panel)a:setSize(a._panel:getSize())a._img_bg=a._panel:getUIByName("Image_bg")a._panel:addEvent(
a:createTabEvent())a._panel:addTouchBeginSoundMap(a:createTabSound())a._lb_name=a._panel:getUIByName("Label_name")a._lb_condition
=a._panel:getUIByName("Label_condition")a._img_red=a._panel:getUIByName("Image_redPoint")a._lb_star=a._panel:getUIByName(
"Label_star")a._img_star=a._panel:getUIByName("Image_starBg")a._panel_lock=a._panel:getUIByName("Panel_shadow")a._country_icon
=BaseCountryIcon:new()a._country_icon:setPosition(ccp(20,20))a._country_icon:setScale(0.8)a._panel:getUIByName(
"Panel_country"):addChild(a._country_icon)g.util.addLabelStroke(a._lb_name)g.util.addLabelStroke(a._lb_condition)end
function setData(a,b,c)super.setData(a,b,c)a._chapter_dto=b a._index=c a:updateLayout()end function updateLayout(a)a:removeLihui()
local b=a._chapter_dto["name"]a._lb_name:setText(b)local c=a._panel:getSize()local d=a._chapter_dto["strong_pic"]a._lihui_sprite
=g.spineSpriteManager:getLihuiSprite(d)a._lihui_sprite:setPosition(ccp(c.width*0.5-20,0))local e=a._panel:getUIByName(
"Panel_hero")e:addChild(a._lihui_sprite)a._country_icon:setId(a._chapter_dto["country"])local f=a._panel:getUIByName(
"Image_bg")local h=a._proxy:checkChapterCanAttack(a._chapter_dto.id)if h then g.util:shader(f,0,true)a._lihui_sprite:setGray(
0)a._lb_condition:setText("")g.util:shader(a._lb_name,0,true)g.util:shader(a._lb_condition,0,true)a._panel_lock:setVisible(
false)a._img_star:setVisible(true)else g.util:shader(f,1,true)g.util:shader(a._lb_name,1,true)g.util:shader(a._lb_condition,
1,true)a._lihui_sprite:setGray(1)local i=a._chapter_dto["level_limit"]local j=""if a._chapter_dto.requireChapters and#a._chapter_dto.requireChapters
>0 then local k=a._chapter_dto.requireChapters[1]local l=g.databaseManager.heroLegendCopyChapterReader:getRowById(k)
local m=l["name"]j=string.format(lang("translate_1326"),m,i)else j=string.format(lang("translate_927"),i)end a._lb_condition:setText(
j)a._panel_lock:setVisible(true)a._img_star:setVisible(false)end local n=a._proxy:getChapterStarNum(a._chapter_dto.id)
local o=a._chapter_dto:getMaxStarNum()a._lb_star:setText(n.."/"..o)local p=a._proxy:checkHasBoxReward(a._chapter_dto.id)
a._img_red:setVisible(p)end function copyHandler(a)if a._proxy:checkChapterCanAttack(a._chapter_dto.id,true)then local b
={copyChapterId=a._chapter_dto.id,backBtnCb=function()end}g.moduleManager.open(g.sceneNameConst.heroLegendStronghScene,b,
true)end end function createTabEvent(a)local b={}b["Image_bg"]=function()a:copyHandler()end return b end _B(_M,
"createTabSound",1984)end)_R("game/modules/heroLegend/copy/HeroLegendCopyProxy",function(...)module(...,_SC"BaseProxy",
_PS)_B(_M,"ins",951,"_moduleRequestMethodName",2,"_moduleRequestArgs",37,"parseData",36)function essentialData(a)return{
g.mainData.heroLegendCopyData}end function getShowChapterData(a)local b=g.databaseManager.heroLegendCopyChapterReader:getAllIds()
local c=3 local d={}local e=nil local f=nil for h,i in ipairs(b)do if a:checkChapterCanAttack(i)then local j=g.databaseManager.heroLegendCopyChapterReader:getCopyChapterInfoById(
i)f=j["nextChapterId"]e=i table.insert(d,j)else break end end local k=3 while(k>0 and f)do local l=g.databaseManager.heroLegendCopyChapterReader:getCopyChapterInfoById(
f)table.insert(d,l)k=k-1 f=l["nextChapterId"]end return d end _B(_M,"getLeftAttackTimes",894,"getChapterInfoById",1370,
"getStronghInfoByChapter",1371,"getChapterStarNum",2872)function checkHasBoxReward(a,b)return g.mainData.heroLegendCopyData:checkHasBoxReward(
b)end _B(_M,"checkCanGetBoxByIndex",2053)function checkChapterCanAttack(a,b)local c=g.databaseManager.heroLegendCopyChapterReader:getRowById(
b)local d=c["require_copy_id"]local e=c["level_require"]or 0 if g.mainData.userdata.level>=e then if(not d or#d<=0)then
return true else for f,h in pairs(d)do if not g.mainData.heroLegendCopyData:checkChapterIsPassed(h)then return end end
return true end end end _B(_M,"checkStronghCanAttack",7371,"checkChapterDataReadyByCopyId",4233)function
checkChapterDataReady(a,b,c,d)local e=function()if c then c(d)end end if not a:checkChapterCanAttack(b)then e()return
end if g.mainData.heroLegendCopyData:getStronghInfoByChapter(b)then e()return end g.network:sendMsg(g.netConst.CS_HEROLEGENDCOPY_GET_STRONGHINFO,
function(a)g.mainData.heroLegendCopyData:setStronghInfoByChapter(b,a["va_copy"])e(c,d)end,{b})end end)_R(
"game/modules/heroLegend/copy/HeroLegendCopyScene",function(...)module(...,_SU"BaseScene",_PS)HeroLegendCopyProxy=_RM
"heroLegend.copy.HeroLegendCopyProxy"ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"HeroLegendCopyCell=_RM"heroLegend.copy.HeroLegendCopyCell"_B(
_M,"dispose",5374,"removeNoter",2,"addNoter",2,"addBindable",2,"removeBindable",2)function ctor(a,b)super.ctor(a,b)a._proxy
=HeroLegendCopyProxy:ins()a._proxy:checkDataAvialable(function()a:dataReady()end)end function dataReady(a)a._list_adapter
=nil a:initLayout()a:initResouceUI()a:addNoter()a:addBindable()a:sceneReady()end function sceneReady(a)super.sceneReady(
a)a:updateList()a:updateTimes()end function initLayout(a)a._panel=g.baseJsonUI:new("UI_heroLegend_copy_main")a._panel:addEvent(
a:createEventTable())a._panel:addTouchBeginSoundMap(a:createTabSound())a:addWidget(a._panel)local b=a._panel:getUIByName(
"ListView_show")a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(b,HeroLegendCopyCell,250,5)a._lb_attack_num
=a._panel:getUIByName("Label_attackNum")local c=a._panel:getUIByName("Label_attack")g.util.addLabelStroke(a._lb_attack_num)
g.util.addLabelStroke(c)end function initResouceUI(a)a._resourcesUI=ResourcesFreeCombineUI:new()a._resourcesUI:regInfo({
g.priceTypeConst.EXECUTION,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,})a:addChild(a._resourcesUI)end function
updateList(a)local b=a._proxy:getShowChapterData()or{}a._list_adapter:resetData(b)local c=0 for d,e in pairs(b)do if a._proxy:checkChapterCanAttack(
e.id)then c=d end end a._list_adapter:jumpToIndex(c)end function updateTimes(a)local b=g.databaseManager.currentConfigReader:getHeroLegendCopyAttackTimes()
local c=a._proxy:getLeftAttackTimes()a._lb_attack_num:setText(c.."/"..b)end _B(_M,"buyHandler",2,"closeHandler",531,
"createEventTable",2637,"createTabSound",1966)function backScene(a)super.backScene(a)a:updateList()a:updateTimes()end _B(
_M,"textCopy",2)end)_R("game/modules/heroLegend/copy/star/HeroLegendStarInfo",function(...)module(...,seeall("lib.Class"),
_PS)HeroLegendCopyProxy=_RM"heroLegend.copy.HeroLegendCopyProxy"ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
UIEffectUtil=_RU"UIEffectUtil"_B(_M,"dispose",2223,"clearArmatureByIndex",6547,"new",544)function regInfo(a,b)a._proxy=
HeroLegendCopyProxy:ins()a._template=b a._lb_cur_star=b:getUIByName("Label_starNow")a._lb_total_star=b:getUIByName(
"Label_starTotal")a._panel_star1=b:getUIByName("Panel_star1")a._panel_star2=b:getUIByName("Panel_star2")a._panel_star3=b:getUIByName(
"Panel_star3")a._lb_star1=b:getUIByName("Label_star1")a._lb_star2=b:getUIByName("Label_star2")a._lb_star3=b:getUIByName(
"Label_star3")a._btn_box1=b:getUIByName("Button_box1")a._btn_box2=b:getUIByName("Button_box2")a._btn_box3=b:getUIByName(
"Button_box3")a._progress_star=ProgressBarWithUI:new(b:getUIByName("ProgressBar_bar"))g.util.addLabelStroke(a._lb_cur_star)
g.util.addLabelStroke(a._lb_total_star)g.util.addLabelStroke(a._lb_star1)g.util.addLabelStroke(a._lb_star2)g.util.addLabelStroke(
a._lb_star3)local function c(b,c)if c==TOUCH_EVENT_BEGAN then AudioEngine.playEffectByID(g.soundConst.SOUND_UI_DIANJIBAOXIANG)
end if c~=TOUCH_EVENT_ENDED then return end if b==a._btn_box1 then a:getRewardHandler(1)elseif b==a._btn_box2 then a:getRewardHandler(
2)else a:getRewardHandler(3)end end a._btn_box1:addTouchEventListener(c)a._btn_box2:addTouchEventListener(c)a._btn_box3:addTouchEventListener(
c)end function resetData(a,b)a._chapterDto=b local c=a._chapterDto:getProgressMaxStarNum()local d=a._proxy:getChapterStarNum(
a._chapterDto.id)a._progress_star:setPercent(d/c*100)a._lb_total_star:setText(string.format("/%d",c))a._lb_cur_star:setText(
d)a:updateBoxInfo()end function updateBoxInfo(a)local b=a._chapterDto:getBoxNum()local c=a._proxy:getChapterStarNum(a._chapterDto.id)
local d=a._chapterDto:getProgressMaxStarNum()local e=a._progress_star:getSize().width local f=4-b for h=1,b do local i=a._chapterDto:getScoreByBoxIndex(
h)a:clearArmatureByIndex(h)local j=a["_panel_star"..h]local k=a["_lb_star"..h]f=f+1 if i then j:setVisible(true)j:setPositionX(
i*e/d-j:getSize().width/2)k:setText(tostring(i))if c>=i then if a:checkCanGetBoxReward(h)then a["_armature"..h]=
UIEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,0),1,a["_btn_box"..h])a[string.format("_armature%d_down",h)]=
UIEffectUtil:playArmature("baoxiangTX_A_2",nil,ccp(0,0),1,a["_btn_box"..h],-999)a["_armature"..h]:setScale(0.7)a[string.format(
"_armature%d_down",h)]:setScale(0.7)a["_btn_box"..h]:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,
string.format("public_box_%d_full",f)))else a["_btn_box"..h]:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,
string.format("public_box_%d_open",f)))end else local l=string.format("%sbox/%s.png",g.resPathConst.PublicSource,string.format(
"public_box_%d_close",f))a["_btn_box"..h]:loadTextureNormal(l)a:clearArmatureByIndex(h)end else j:setVisible(false)end
end for m=b+1,3 do local n=a["_panel_star"..m]n:setVisible(false)end end _B(_M,"checkCanGetBoxReward",2040)function
getRewardHandler(a,b)local c=function()a:updateBoxInfo()end g.moduleManager.open(g.panelNameConst.heroLegenStronghBoxPanel,{
chapterDto=a._chapterDto,boxIndex=b,cb=c})end end)_R("game/modules/heroLegend/copy/star/HeroLegendStarInfoSprite",
function(...)module(...,_SU"BaseUI",_PS)HeroLegendStarRewardCell=_RM"heroLegend.copy.star.HeroLegendStarRewardCell"
DropItemCell=_RM"copy.common.DropItemCell_noName"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"
HeroLegendStronghProxy=_RM"heroLegend.copy.strongh.HeroLegendStronghProxy"function dispose(a)g.mainData.userdata:unbindSetter(
"execution",a)if a._list_adapter then a._list_adapter:dispose()end a._list_adapter=nil if a._drop_adapter then a._drop_adapter:dispose()
end a._drop_adapter=nil a._proxy=nil super.dispose(a)end function ctor(a)super.ctor(a)a._proxy=HeroLegendStronghProxy:ins()
a:initlayout()g.mainData.userdata:bindSetter("execution",a.updateLayout,a)end function initlayout(a)a.layout=g.baseJsonUI:new
"UI_cuplicate_InfoPanel_elite"a:addChild(a.layout)a._lb_execution=a.layout:getUIByName"Label_executionNum"a._lb_copper=a.layout:getUIByName
"Label_gainPriceNum"a._lb_exp=a.layout:getUIByName"Label_gainExpNum"a._lb_attack_times=a.layout:getUIByName
"Label_lessNum"a.layout:getUIByName"Button_buyNum":setVisible(false)a.layout:getUIByName"Image_zhujian":setVisible(true)
a._lb_legend_coin=a.layout:getUIByName"Label_zhujianNum"a._lb_legend_coin:setVisible(true)a._btn_sweep=a.layout:getUIByName
"Button_sweep"a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(a.layout:getUIByName
"ListView_reward",HeroLegendStarRewardCell,140,3)a._drop_adapter=ListViewWithBaseCellAdapter:new()a._drop_adapter:regUI(
a.layout:getUIByName"ListView_drop",DropItemCell,90,5)a.layout:addEvent(a:createTabEvent())a.layout:addTouchBeginSoundMap(
a:createTabSound())a.layout:getUIByName"Label_spendExecution":setVisible(false)a.layout:getUIByName"Image_tili":setVisible(
false)a._lb_execution:setVisible(false)a.layout:getUIByName"Image_37":setVisible(false)a._lb_copper:setVisible(false)a.layout:getUIByName
"Image_38":setVisible(false)a._lb_exp:setVisible(false)end _B(_M,"resetData",2316,"regBtnCb",1524)function updateLayout(
a)local b=g.databaseManager.copyReader:getRowById(a._copyId)a._lb_legend_coin:setText(b.legendCoin_base)local c=b.show_loops
or{}local d=a:groupDropTb(c)a._drop_adapter:resetData(d)local e=b.get_star local f={b.star_reward1,b.star_reward2,b.star_reward3}
local h={}for i,j in ipairs(e)do if f[i]and f[i][1]then h[i]={starId=j,reward=f[i][1],chapter_id=a._chapter_id,copy_id=a._copyId}
end end a._list_adapter:resetData(h)local k=a._proxy:getLeftAttackTimes()local l=g.databaseManager.currentConfigReader:getHeroLegendCopyAttackTimes()
a._lb_attack_times:setText(k.."/"..l)local m=a._proxy:getStarNumByStronghId(a._chapter_id,a._copyId)if m>=1 then if k>0
then a._btn_sweep:setTitleText(string.format(lang"shen_49",k))a._btn_sweep:setVisible(true)else a._btn_sweep:setVisible(
false)end else a._btn_sweep:setVisible(false)end end _B(_M,"groupDropTb",4807,"createTabEvent",5964)function
createTabSound(a)local b={}b.Button_fight=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_sweep1=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_sweep=g.soundConst.SOUND_UI_NORMAL_CLICK return b end _B(_M,"createInstance",239)end)_R(
"game/modules/heroLegend/copy/star/HeroLegendStarRewardCell",function(...)module(...,_SU"BaseListViewCell",_PS)
HeroLegendStronghProxy=_RM"heroLegend.copy.strongh.HeroLegendStronghProxy"function ctor(a)super.ctor(a)a._proxy=
HeroLegendStronghProxy:ins()a:initLayout()end _B(_M,"initLayout",5532,"setData",7223,"refreshUI",6544)end)_R(
"game/modules/heroLegend/copy/star/HeroLegendStarRewardPanel",function(...)module(...,_SU"BasePanel",_PS)
HeroLegendCopyProxy=_RM"heroLegend.copy.HeroLegendCopyProxy"CopyStarRewardCell=_RM
"copy.copyStarReward.CopyStarRewardCell"COPY_SUCCESS_WIN_TITLE="copy/zhandoushengliTX_hengfu_guang"_B(_M,"clear",625)
function ctor(a,b,c)super.ctor(a)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true
end return end g.assetManager:loadRes(COPY_SUCCESS_WIN_TITLE)a._chapter_id=c.chapter_id a._copyId=c.id a._backCb=c.backCb
a._proxy=HeroLegendCopyProxy:ins()a:setBlackBg()a:initLayout()a:resetData()a:winTitleMotion()a:startMotion()AudioEngine.playEffectByID(
g.soundConst.SOUND_RAFFLE_TEN)end _B(_M,"initLayout",7135,"winTitleMotion",4395,"startMotion",3925,"resetData",7442,
"backBtnHandler",2560,"createTabEvent",2756,"createTabSound",1974)function getName(a)return g.panelNameConst.heroLegendStarRewardPanel
end end)_R("game/modules/heroLegend/copy/strongh/HeroLegenCopyPassRewardPanel",function(...)module(...,_SU"BasePanel",
_PS)_B(_M,"dispose",954,"ctor",4663,"init",1673)function initLayout(a)a.panel=g.baseJsonUI:new("UI_dota_shousheng")a:addWidget(
a.panel)a.panel_icon=a.panel:getUIByName("Panel_icon")a.lb_note=a.panel:getUIByName("Label_6")a._img_person=a.panel:getUIByName(
"Image_2")if a._chapter_id then local b=g.databaseManager.heroLegendCopyChapterReader:getRowById(a._chapter_id)local c=b[
"copy_pic"]if c then local d=string.format("%sbody/body_%s.png",g.resPathConst.GameImage,c)a._img_person:loadTexture(d)
end end a._img_word=a.panel:getUIByName("Image_gongxihuode")a._img_word:loadTexture(g.resPathConst.PublicWordSource..
"public_word_shoucitongguanjiangli.png")a:setOutSideClose(true)g.util.addLabelStroke(a.lb_note,ccc3(0,0,0))end _B(_M,
"initData",4904,"close",1893)function getName(a)return g.panelNameConst.heroLegenCopyPassRewardPanel end end)_R(
"game/modules/heroLegend/copy/strongh/HeroLegenStronghBoxPanel",function(...)module(...,_SU"BasePanel",_PS)
HeroLegendStronghProxy=_RM"heroLegend.copy.strongh.HeroLegendStronghProxy"DropItemCell=_RM"copy.common.DropItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"_B(_M,"dispose",4036)function ctor(a,b,c)super.ctor(a)if
type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._proxy=
HeroLegendStronghProxy:ins()a._chapterDto=c["chapterDto"]a._box_index=c["boxIndex"]a._call_back=c["cb"]a:initLayout()a:setOutSideClose(
true)end _B(_M,"initLayout",8419,"_initItemContainer",2289,"_setItemContainerData",7517,"getReward",4538,
"createEventTab",2616,"createTabSound",1933)function getName(a)return g.panelNameConst.heroLegenStronghBoxPanel end end)
_R("game/modules/heroLegend/copy/strongh/HeroLegendStronghAttackPanel",function(...)module(...,_SU"BasePanel",_PS)
HeroLegendStronghProxy=_RM"heroLegend.copy.strongh.HeroLegendStronghProxy"HeroLegendStarInfoSprite=_RM
"heroLegend.copy.star.HeroLegendStarInfoSprite"ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"function
dispose(a)g.mainData.userdata:unbindSetter("execution",a)if a._info_sprite then a._info_sprite:dispose()end a._info_sprite
=nil if a._resourcesUI then a._resourcesUI:dispose()end a._resourcesUI=nil a._proxy=nil a:removeNoter()super.dispose(a)
end _B(_M,"removeNoter",2,"addNoter",2)function ctor(a,b,c)super.ctor(a,b,c)if type(c)~="table"then if a.abortCtor then
a:abortCtor()else a._closedDuringCtor=true end return end a._copyId=c.copyId a._chapter_id=c.chapter_id a._proxy=
HeroLegendStronghProxy:ins()a._proxy:setStronghId(a._copyId)a:initLayout()a:initHeadImg()a:updateStar()a:setOutSideClose(
true)a:addNoter()g.mainData.userdata:bindSetter("execution",a.updateAttackTimes,a)end function initLayout(a)a._panel=g.baseJsonUI:new
"UI_cuplicate_InfoPanel"a:addWidget(a._panel)a._lb_name=a._panel:getUIByName"Label_title"a._img_head=a._panel:getUIByName
"Image_head"a._img_light=a._panel:getUIByName"Image_judianLight"a._panel_info=a._panel:getUIByName"Panel_fuben"a._info_sprite
=HeroLegendStarInfoSprite:new()a._panel_info:addChild(a._info_sprite)local b=g.databaseManager.copyReader:getRowById(a._copyId)
a._lb_name:setText(b.name)local c=function()a:fightHandler()end local d=function()a:sweepHandler()end a._info_sprite:regBtnCb(
c,d)a._info_sprite:resetData(a._chapter_id,a._copyId)a:updateAttackTimes()a:initResouceUI()end _B(_M,"initHeadImg",8088,
"initResouceUI",4683,"updateAttackTimes",953,"refreshUI",2085,"updateStar",7148,"fightHandler",3492)function
sweepHandler(a)local b=a._proxy:getStarNumByStronghId(a._chapter_id,a._copyId)if b<3 then g.alertSuspend:showAlert(lang
"shen_50")return else local c=1 local d=a._can_sweep_times-c local e=function(b)g.moduleManager.open(g.panelNameConst.heroLegendCopySweepPanel,{
data=b,needAddNum=d,copyId=a._copyId,chapter_id=a._chapter_id})a:close()end a._proxy:sendAttackSweep(a._chapter_id,a._copyId,
c,e,true)end end function getName(a)return g.panelNameConst.heroLegendStronghAttackPanel end end)_R(
"game/modules/heroLegend/copy/strongh/HeroLegendStronghBgCell",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"dispose",
2206,"ctor",223,"removeArmatureRes",3917,"getWidth",76,"getHeight",52,"createInstance",239)function resetData(a,b)if a.removeArmatureRes
then pcall(a.removeArmatureRes,a)end local c=g.databaseManager.backgroundReader:getInfoById(b)if not c then return end
local d=ImageView:create()d:setAnchorPoint(ccp(0,0))d:loadTexture(string.format("%s%s.jpg",g.resPathConst.CopyBg,c.pic))
d:setPositionY(-g.config.max_desigh_h*.5)a:addChild(d)a._width=d:getContentSize().width a._height=d:getContentSize().height
a._urlMap={}for e,f in ipairs(c.effectIds or{})do local h=g.databaseManager.backgroundEffectReader:getRowById(f.id)if h
and h.name then local i=string.format("common/%s",h.name)a._urlMap[#a._urlMap+1]=i g.assetManager:loadRes(i)local j=
CCArmature:create(h.name)if j and not tolua.isnull(j)then j:setPosition(ccp(f.x or 0,f.y or 0))local k=j.getAnimation
and j:getAnimation()if k and k.play then pcall(k.play,k,h.name,-1,-1,1)end if _G.__safeAttachNodeOrWidget then _G.__safeAttachNodeOrWidget(
a,j,0)else a:addNode(j)end end end end end end)_R("game/modules/heroLegend/copy/strongh/HeroLegendStronghBgSprite",
function(...)module(...,_SU"BaseUI",_PS)HeroLegendStronghBgCell=_RM"heroLegend.copy.strongh.HeroLegendStronghBgCell"_B(
_M,"dispose",123,"ctor",129,"_initLayout",1866)function resetData(a,b)a._id=b a:_clearCells()local c=g.databaseManager.copyBgReader:getRowById(
a._id)local d=c.bg local e=g.databaseManager.backgroundReader:getIdArrById(d)a._cells={}local f=0 local h=g.config.max_desigh_h
for i,j in ipairs(e)do local k=HeroLegendStronghBgCell:new()k:resetData(j)a._cellContainer:addChild(k)k:setPosition(ccp(
f,0))f=f+k:getWidth()a._cells[#a._cells+1]=k local l=k:getHeight()if l>h then h=l end end a._width=f a._height=h end _B(
_M,"getWidth",76,"getHeight",52,"_clearCells",3985,"createInstance",239)end)_R(
"game/modules/heroLegend/copy/strongh/HeroLegendStronghBoxItem",function(...)module(...,_SU"BaseUI",_PS)
HeroLegendStronghProxy=_RM"heroLegend.copy.strongh.HeroLegendStronghProxy"_B(_M,"dispose",959)function ctor(a)a._template
=g.baseJsonUI:new("UI_cuplicateBox")a:addChild(a._template)a._template:setScale(0.8)a._boxBtn=a._template:getUIByName(
"Button_box")a._boxArmaturePanel=a._template:getUIByName("Panel_position")a._shadowImg=a._template:getUIByName(
"Image_shadow")a._template:addEvent(a:createEvents())a._template:addTouchBeginSoundMap(a:createTabSound())a._proxy=
HeroLegendStronghProxy:ins()a:initBoxArmature()end _B(_M,"initBoxArmature",7362,"setData",2315,"refreshLayout",7521,
"clearArmatureByIndex",4800)function boxHandler(a)g.moduleManager.open(g.panelNameConst.heroLegendStronghBoxRewardPanel,{
chapter_id=a._chapter_id,copyId=a._copyId,cb=function()a:refreshLayout()end})end _B(_M,"createEvents",2603,
"createTabSound",1922,"createInstance",239)end)_R("game/modules/heroLegend/copy/strongh/HeroLegendStronghBoxRewardPanel",
function(...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"DropItemCell=_RM
"copy.common.DropItemCell"HeroLegendStronghProxy=_RM"heroLegend.copy.strongh.HeroLegendStronghProxy"function dispose(a)
if a._list_adapter then a._list_adapter:dispose()end a._list_adapter=nil a._proxy=nil super.dispose(a)end function ctor(
a,b,c)super.ctor(a,b)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return
end a._proxy=HeroLegendStronghProxy:ins()a:initLayout()a._chapter_id=c.chapter_id a._dto=g.databaseManager.copyReader:getCopyInfoById(
c.copyId)a._gotRewardCb=c.cb a:refreshLayout()a:setOutSideClose(true)end _B(_M,"initLayout",8206,"refreshLayout",8081,
"setItemContainerData",7517,"initItemContainer",2289,"getRewardHandler",4740,"createEvents",2617,"createTabSound",1933)
function getName(a)return g.panelNameConst.heroLegendStronghBoxRewardPanel end end)_R(
"game/modules/heroLegend/copy/strongh/HeroLegendStronghBoxesSprite",function(...)module(...,_SU"BaseUI",_PS)
HeroLegendStronghBoxItem=_RM"heroLegend.copy.strongh.HeroLegendStronghBoxItem"HeroLegendStronghProxy=_RM
"heroLegend.copy.strongh.HeroLegendStronghProxy"function dispose(a)a._proxy=nil a:clearAllBox()end _B(_M,"clearAllBox",
4980)function ctor(a)a._boxContainer=Layout:create()a:addChild(a._boxContainer)a._proxy=HeroLegendStronghProxy:ins()end
_B(_M,"setBgHeightGap",563)function resetData(a,b)a:clearAllBox()a._chapterId=b a._boxes={}local c=a._proxy:getAllBoxByChapter(
a._chapterId)local d=#c local e=0 local f=0 for h=1,d do local i=HeroLegendStronghBoxItem:new()i:setData(a._chapterId,c[
h])a._boxContainer:addChild(i)local j=g.databaseManager.copyReader:getCopyInfoById(c[h])local k=j.boxPos local l=k[2]+a._posYGap
if not k[1]then Logger.showFatal("没有设置宝箱的坐标，找@何歆。ID是："..c[h])end if k[1]>e then e=k[1]end if l>f then f=l end i:setPosition(
ccp(k[1],l))table.insert(a._boxes,i)end a._maxSize={e,f}end _B(_M,"getMaxSize",61,"createInstance",239)end)_R(
"game/modules/heroLegend/copy/strongh/HeroLegendStronghItem",function(...)module(...,_SU"BaseUI",_PS)
HeroLegendStronghProxy=_RM"heroLegend.copy.strongh.HeroLegendStronghProxy"UIEffectUtil=_RU"UIEffectUtil"enDialogProxy=
_RM("dialog.EnDialogProxy"):ins()GuideFrameHandUI=_RM"guide.GuideFrameHandUI"_B(_M,"dispose",5201,"_createSwordArmature",
3994)function ctor(a,...)super.ctor(a,...)a._jsonUI=nil a._copyId=nil g.assetManager:loadRes("common/fubenrenchuxianTX")
a._proxy=HeroLegendStronghProxy:ins()a:_initLayout()end function _initLayout(a)a._jsonUI=g.baseJsonUI:new(
"UI_cuplicate_judian")a:addChild(a._jsonUI)a._nameLbl=a._jsonUI:getUIByName("Label_name")g.util.addLabelStroke(a._nameLbl)
a._headPanel=a._jsonUI:getUIByName("Panel_army")a._headImg=ImageView:create()a._headPanel:addChild(a._headImg)a._swordPanel
=a._jsonUI:getUIByName("Panel_sword")a._starPanel=a._jsonUI:getUIByName("Panel_star")a._image_shadow=a._jsonUI:getUIByName(
"Image_shadow")a._headImg:setTouchEnabled(true)a._headImg:addTouchEventListener(function(b,c)if c==TOUCH_EVENT_BEGAN
then a:_runHeadClickAction()elseif c==TOUCH_EVENT_ENDED then if a._dto.dialogPrefight and a._proxy:isFirstFightByStornghId(
a._chapter_id,a._copyId)then enDialogProxy:showDialog(a._dto.dialogPrefight,function()a._proxy:setStronghId(a._copyId)a._proxy:sendAttack(
a._chapter_id,a._copyId)end)else AudioEngine.playEffectByID(a._dto.enterEffectId)g.moduleManager.open(g.panelNameConst.heroLegendStronghAttackPanel,{
chapter_id=a._chapter_id,copyId=a._copyId})end elseif c==TOUCH_EVENT_CANCELED then a:_runHeadNormalAction()end end)end
_B(_M,"_runHeadClickAction",5921,"_runHeadNormalAction",5920,"setData",7777,"_refreshHead",7973,"_headImageRunAction",
8227,"_addSwordArmature",3206,"_showNodes",3226,"_refreshStarLbl",8049,"_clearSwordArmature",3317,"showLinkGuideHand",
7068,"createInstance",239)end)_R("game/modules/heroLegend/copy/strongh/HeroLegendStronghProxy",function(...)module(...,
_SC"BaseProxy",_PS)fightProxy=require"game.battle.fight.FightProxy":ins()CopyAccountDto=_RS"copy.CopyAccountDto"
enDialogProxy=_RM("dialog.EnDialogProxy"):ins()_B(_M,"ins",951)function _moduleRequestMethodName(a)return g.netConst.CS_HEROLEGENDCOPY_GET_STRONGHINFO
end _B(_M,"_moduleRequestArgs",515)function parseData(a,b)g.mainData.heroLegendCopyData:setStronghInfoByChapter(a._chapter_id,
b.va_copy)end _B(_M,"essentialData",37,"setChapterId",551,"getChapterId",44,"setStronghId",568,"getStronghId",73,
"getChapterInfoById",1370,"getStronghInfoByChapter",1371,"getLeftAttackTimes",894,"getChapterStarNum",2782,
"getStarNumByStronghId",3420,"getAllShowStronghIds",2677,"getAllOpenedChapters",738,"checkHasOpenedByChapterId",4653,
"saveOpenedCopyChapter",4403,"isFirstFightByStornghId",2327,"checkHasBoxByStronghId",2310)function getAllBoxByChapter(a,
b)local c=g.databaseManager.heroLegendCopyChapterReader:getCopyChapterInfoById(b)local d=c.copyIds local e={}for f=1,#d
do local h=d[f]if a:checkHasBoxByStronghId(h)then e[#e+1]=h end end return e end _B(_M,"getStronghBoxIsGot",3012,
"checkCanGetStronghBox",3010,"checkCanGetBoxByIndex",2053)function sendGetBoxReward(a,b,c,d)if a:checkCanGetBoxByIndex(b,
c)then g.network:sendMsg(g.netConst.CS_HEROLEGENDCOPY_GET_REWARD,function(e)a:onGetBoxReward(e,b,c,d)end,{b,c-1})end end
function onGetBoxReward(a,b,c,d,e)if b=="ok"then local f=g.databaseManager.heroLegendCopyChapterReader:getCopyChapterInfoById(
c)local h=f.rewards[d]g.rewardManager:addRewardsByFixTb(h,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,
h)local i=a:getChapterInfoById(c)if i then i.box_reward_tag:addDecimal(2^(d-1))end if e then e()end g.mainData.heroLegendCopyData:updateRedState()
end end function sendGetStronghBox(a,b,c,d)if a:checkCanGetStronghBox(b,c)then g.network:sendMsg(g.netConst.CS_HEROLEGENDCOPY_GET_STRONGH_REWARD,
function(e)a:onGetStronghBox(e,b,c,d)end,{c})end end _B(_M,"onGetStronghBox",6633,"checkCurStronghIsFinished",3011,
"checkStronghStarIsReach",3534)function checkIsTheLastStrongh(a,b)local c=g.databaseManager.heroLegendCopyChapterReader:getLastStronghId()
if c and c==b then return true end end function addAttackTimes(a,b)g.mainData.heroLegendCopyData:addAttackTimes(b)end _B(
_M,"reduceExecution",1256)function getCopyExp(a,b)return 0 end function getCopyLegendCoin(a,b)local c=g.databaseManager.copyReader:getCopyInfoById(
b)return c.legend_coin end function checkCanAttack(a,b,c)local d=a:getLeftAttackTimes()if d<=0 then g.alertSuspend:showAlert(
lang"arena_15")return end local e=g.databaseManager.copyReader:getCopyInfoById(b)local f=e.dropItems for h,i in ipairs(f)
do if g.mainData.bagData:checkBagIsFullByTid(i)then return end end return true end _B(_M,"groupDrops",6479,
"fightForceClose",780)function sendAttack(a,b,c,d)if a:checkCanAttack(c)then local e=function(e,f)a:onAttack(e,b,c,d)end
g.network:sendMsg(g.netConst.CS_HEROLEGENDCOPY_ATTACK,e,{b,c})end end function onAttack(a,b,c,d,e)if e then e()end
fightProxy:clearData()fightProxy:setFightData(b)local f=false local h local i local j=a:getChapterInfoById(c)f=j:checkStronghIsPass(
d)if not f then local k=g.mainData.userdata.level local l=g.mainData.userdata.vip local m=g.databaseManager.currentConfigReader:getCopyDircetJumpVipLimit()
if l>=m[3]or k>=m[2]then f=true i=m[1]-1 if i and i>0 then h=string.format(lang"translate_1185",g.util:getChineseByNum(i))
else i=nil end else local n=g.databaseManager.currentConfigReader:getCopyJumpCondition()if l>=n[3]or k>=n[2]then f=true
i=n[1]-1 if i and i>0 then h=string.format(lang"translate_1186",m[3],g.util:getChineseByNum(i))else i=nil end else local
o=g.databaseManager.currentConfigReader:getCopyShowJumpBtnLimit()if l>=o[3]and k>=o[2]then f=true i=o[1]-1 h=string.format(
lang"translate_1187",n[2],n[3],g.util:getChineseByNum(n[1]))else f=false end end end end local p=g.databaseManager.copyReader:getCopyInfoById(
d)local q=p._fightInfo local r=p.attackControls local s={bgPic=q.pic,bgSound=q.music,appearance_type=q.appearance_type,
dialog=q.dialog,fightCondition=q.judge,hideFightEffect=not p.isStartFightMotion,isJump=true,jumpRound=nil,
jumpConditionStr=nil,showHero=q.fightShowHero,isShowBarrageBtn=true}fightProxy:setFightBaseData(s)fightProxy:setFightOperateType(
r)a.battleInfo=q g.battleManager:creatFight(g.fightConst.COPY_HERO_LEGEND,{id=d,chapter_id=c})a._is_first_fight=a:isFirstFightByStornghId(
c,d)end function sendPass(a,b,c,d)g.network:sendMsg(g.netConst.CS_HEROLEGENDCOPY_PASS,function(b)a:onSuccessPass(b,c,d)
end,{c,d,b})end function onSuccessPass(a,b,c,d)local e=tonumber(b.battle_result or 0)local f=tonumber(b.star_status or 0)
if e==0 then a:fightFailed()elseif e==1 then a._fight_is_success=true local h=a:getChapterInfoById(c)if h then local i=h:checkIsPassed()
local j=h:getStronghStarNumById(d)local k=false local l=h.star_num h:changeStarNumByStrongh(d,f)local m=h.star_num if m>
l then k=true end local n=h:checkIsPassed()local o=false if not i and n then o=true end a:addAttackTimes(1)local p=b.drop
local q=a:getCopyLegendCoin(d)g.mainData.userdata:addHeroLegendCoin(q)local r=function()local c=CopyAccountDto:new()c.type
=CopyAccountDto.TYPE_COPY_ELITE c.exp=0 c.starNum=h:getStronghStarNumById(d)c.legend_coin=q c.backCb=function()g.moduleManager.backScene()
if not i and n then end end c.drop,c.copper=a:groupDrops(b.drop)c.is_legendCopy=true c.motionEndCb=function()end g.moduleManager.open(
g.panelNameConst.copySuccessPanel,{dto=c})end local s=function()if k then g.mainData.heroLegendCopyData:successAttackChapter(
c)a:dealStarReward(h,d)g.moduleManager.open(g.panelNameConst.heroLegendStarRewardPanel,{chapter_id=c,id=d,backCb=
function()r()end})else r()end end local t=g.databaseManager.heroLegendCopyChapterReader:getCopyChapterInfoById(c)if o
and t.first_pass_reward and#t.first_pass_reward>0 then local u={}u.data=t.first_pass_reward[1]u.cb=s u.chapter_id=c g.rewardManager:addRewardsByFixTb(
t.first_pass_reward,false)g.moduleManager.open(g.panelNameConst.heroLegenCopyPassRewardPanel,u)else s()end end end end
_B(_M,"dealStarReward",5585,"fightSuccess",1861,"fightFailed",4809,"breakSweep",105)function sendAttackSweep(a,b,c,d,e,f)
if a:checkCanAttack(c,d)then a._breakSweepCb=false g.network:sendMsg(g.netConst.CS_HEROLEGENDCOPY_SWEEP,function(f)a:sweepSuccess(
f,b,c,d,e)end,{b,c,d,a._isMultipleNum},f)return true end return false end function sweepSuccess(a,b,c,d,e,f)local
function h()local c={}table.insert(c,b)if not a._breakSweepCb and f~=nil then f(c)end end a:addAttackTimes(e)local i=a:getCopyLegendCoin(
d)g.mainData.userdata:addHeroLegendCoin(i*e)local j=true if not g.moduleManager:checkHasOpenPanel(g.panelNameConst.heroLegendCopySweepPanel)
then j=false h()end if j then h()end end _B(_M,"checkFightBackToCopyEndDialog",6989)end)_R(
"game/modules/heroLegend/copy/strongh/HeroLegendStronghRoadSprite",function(...)module(...,_SU"BaseUI",_PS)
HeroLegendStronghItem=_RM"heroLegend.copy.strongh.HeroLegendStronghItem"HeroLegendStronghProxy=_RM
"heroLegend.copy.strongh.HeroLegendStronghProxy"COPY_SWORD_ARMATURE_URL="copy/fubenjian"_B(_M,"dispose",4048,
"clearSceneArmature",5848,"clearAllPoints",4982)function ctor(a,...)super.ctor(a,...)a._proxy=HeroLegendStronghProxy:ins()
a._points=nil a._chapterId=nil a._maxSize={0,0}a._sceneArmatureContainer=Layout:create()a:addChild(a._sceneArmatureContainer)
a._pointContainer=Layout:create()a:addChild(a._pointContainer)g.assetManager:loadRes(COPY_SWORD_ARMATURE_URL)end
function refreshData(a,b)a:clearAllPoints()a._chapterId=b local c=g.databaseManager.heroLegendCopyChapterReader:getCopyChapterInfoById(
b)a:reloadSceneArmature()a._points={}local d=a._proxy:getAllShowStronghIds(a._chapterId)or{}local e=#d local f=0 local h
=0 a._hasMotionShowItem=false for i=1,e do local j=HeroLegendStronghItem:new()a._pointContainer:addChild(j)local k=g.databaseManager.copyReader:getCopyInfoById(
d[i])local l=k.pos local m=l[2]+a._posYGap if l[1]>f then f=l[1]end if m>h then h=m end j:setPosition(ccp(l[1],m))j:setData(
d[i],a._chapterId)table.insert(a._points,j)end a._maxSize={f,h}end function reloadSceneArmature(a)local b=a._chapterId
local c=g.databaseManager.heroLegendCopyChapterReader:getCopyChapterInfoById(b)local d=c.sceneEffect if#d%3~=0 then
Logger.showFatal(string.format("副本章节的effect填写不正确，数组长度应该是3的倍数，章节ID为:%d",a._chapterId))return end if a._lastEffects~=d
then a:clearSceneArmature()a._lastEffects=d local e=1 local f=#d while f>e do a:loadSceneArmature(d[e],d[e+1],d[e+2])e=e
+3 end end end _B(_M,"loadSceneArmature",6715,"setBgHeightGap",563,"getMaxSize",61,"changeHasMotionShowItem",109,
"checkHasMotionItem",51,"_motion2ShowItem",36,"showLinkGuideHand",5175,"createInstance",239)end)_R(
"game/modules/heroLegend/copy/strongh/HeroLegendStronghScene",function(...)module(...,_SU"BaseScene",_PS)
HeroLegendStronghRoadSprite=_RM"heroLegend.copy.strongh.HeroLegendStronghRoadSprite"HeroLegendStronghBgSprite=_RM
"heroLegend.copy.strongh.HeroLegendStronghBgSprite"HeroLegendStronghBoxesSprite=_RM
"heroLegend.copy.strongh.HeroLegendStronghBoxesSprite"FormationUtil=_RM"heroFormation.FormationUtil"BarrageProxy=_RM
"barrage.BarrageProxy"HeroLegendStronghProxy=_RM"heroLegend.copy.strongh.HeroLegendStronghProxy"HeroLegendStarInfo=_RM
"heroLegend.copy.star.HeroLegendStarInfo"enDialogProxy=_RM("dialog.EnDialogProxy"):ins()UIEffectUtil=require
"ui.UIEffectUtil"HeroLegendCopyProxy=_RM"heroLegend.copy.HeroLegendCopyProxy"baoxiangTX_A="common/baoxiangTX_A"
baoxiangTX="common/baoxiangTX"baoxiangTX_A_1="common/baoxiangTX_A_1"baoxiangTX_A_2="common/baoxiangTX_A_2"function
dispose(a)g.assetManager:removeSpriteFrameByName"UI_cuplicate"a._proxy=nil a:removeBindable()if a._effectSoundId then
AudioEngine.stopEffect(a._effectSoundId)a._effectSoundId=nil end a:removeRes()a:leaveBarrageRoom()super.dispose(a)end _B(
_M,"clear",6747)function removeRes(a)g.assetManager:removeRes(baoxiangTX_A)g.assetManager:removeRes(baoxiangTX)g.assetManager:removeRes(
baoxiangTX_A_1)g.assetManager:removeRes(baoxiangTX_A_2)g.assetManager:removeRes"common/liezhuan_zhutaiTX"end function
loadRes(a)g.assetManager:loadRes(baoxiangTX_A)g.assetManager:loadRes(baoxiangTX)g.assetManager:loadRes(baoxiangTX_A_1)g.assetManager:loadRes(
baoxiangTX_A_2)g.assetManager:loadRes(baoxiangTX_A_2)g.assetManager:loadRes"common/liezhuan_zhutaiTX"end function
addBindable(a)g.mainData.heroLegendCopyData:bindSetter("_attack_times",a.updateNum,a)end function removeBindable(a)g.mainData.heroLegendCopyData:unbindSetter(
"_attack_times",a)end function ctor(a,b,c)g.assetManager:addSpriteFrameByName"UI_cuplicate"a._tb=b a._panel=nil a._road=
nil a._priceInfoItem=nil a._bg=nil a._motionContainer=nil a._pageNavigator=nil a._chapters=nil a._barrageProxy=
BarrageProxy:ins()a._proxy=HeroLegendStronghProxy:ins()a:loadRes()end _B(_M,"enterShow",6107)function dataReady(a)a:sceneReady()
local b=a._tb.copyChapterId local c=a._proxy:getAllShowStronghIds(b)a:initLayout()a:enterBarrageRoom()a:addBindable()if
a._openCopyId and a._openCopyId==a._tb.copyId and not a._proxy:isFirstFightByStornghId(b,a._openCopyId)then g.moduleManager.open(
g.panelNameConst.heroLegendStronghAttackPanel,{chapter_id=b,copyId=a._openCopyId})end end function initLayout(a)a._panel
=g.baseJsonUI:new"UI_heroLegend_copy_choose"a:addWidget(a._panel)a._panel:addEvent(a:createTabEvent())a._panel:addTouchBeginSoundMap(
a:createTabSound())a._bgPanel=a._panel:getUIByName"Panel_bg"a._motionContainer=a._panel:getUIByName"ScrollView_Bg"a._nameLbl
=a._panel:getUIByName"Label_name"a._formationTipLbl=a._panel:getUIByName"Label_tag"a.btn_formation=a._panel:getUIByName
"Button_formation"a._formationTipImg=a._panel:getUIByName"Image_tag"a._lb_attack=a._panel:getUIByName"Label_attackNum"g.util.addLabelStroke(
a._formationTipLbl,ccc3(00,00,00))a._bgSprite=HeroLegendStronghBgSprite:new()a._bgPanel:addChild(a._bgSprite)a._road=
HeroLegendStronghRoadSprite:new()a._road:setPositionY(-g.config.fixSize.height/2)a._bgPanel:addChild(a._road)a._boxes=
HeroLegendStronghBoxesSprite:new()a._boxes:setPositionY(-g.config.fixSize.height/2)a._bgPanel:addChild(a._boxes)a:initStarInfo()
a:initRedPoint()a:jump2DesCopy()a:checkFormationStatus()end function initStarInfo(a)a._starInfo=HeroLegendStarInfo:new()
a._starInfo:regInfo(a._panel)end _B(_M,"initRedPoint",1545)function jump2DesCopy(a)a:nomalBtnHandler()a._tb.copyId=nil
end function nomalBtnHandler(a)a:refreshData(a._tb.copyChapterId)local b,c=a:getRoadJumpPercent()a:jumpToPercentBothDirection(
b,c)a:updateNextButton()end function refreshData(a,b)a._copyChapterDto=g.databaseManager.heroLegendCopyChapterReader:getCopyChapterInfoById(
b)a._nameLbl:setText(a._copyChapterDto.name)a._bgSprite:resetData(b)a._bgHeightGap=a._bgSprite:getHeight()-768 a._road:setBgHeightGap(
a._bgHeightGap)a._road:refreshData(b)a._road:showLinkGuideHand(a._openCopyId)a._starInfo:resetData(a._copyChapterDto)a._boxes:setBgHeightGap(
a._bgHeightGap)a._boxes:resetData(b)a:updateNum()a:checkFormationStatus()local c=a._road:getMaxSize()local d=a._boxes:getMaxSize()
local e=a._proxy:getAllShowStronghIds(b)local f=a._copyChapterDto.copyIds if#e==#f then a._motionContainer:setInnerContainerSize(
CCSize(a._bgSprite:getWidth(),a._bgSprite:getHeight()))else local h=a:_caleMaxNum(c[1]+250,d[1]+250,g.config.visibleSize.width)
if h>a._bgSprite:getWidth()then h=a._bgSprite:getWidth()end local i=a:_caleMaxNum(c[2]+400,d[2]+400,g.config.visibleSize.height)
if i>a._bgSprite:getHeight()then i=a._bgSprite:getHeight()end a._motionContainer:setInnerContainerSize(CCSize(h,i))end
if not a._proxy:checkHasOpenedByChapterId(b)then a._proxy:saveOpenedCopyChapter(b)a._road:reloadSceneArmature()if a._copyChapterDto.firstDialogId
then enDialogProxy:showDialog(a._copyChapterDto.firstDialogId)end end a:_playBgMusic()a:playBgEffectSound()end function
updateNum(a)local b=g.databaseManager.currentConfigReader:getHeroLegendCopyAttackTimes()local c=a._proxy:getLeftAttackTimes()
a._lb_attack:setText(c.."/"..b)end _B(_M,"checkFormationStatus",7267,"creatRedPoint",5972,"playBgEffectSound",4244,
"_pauseEffect",1477,"_playBgMusic",157,"getBgMusicId",1582,"_caleMaxNum",4737,"jumpToPercentBothDirection",2046,
"getMotionContainerX",1218,"getRoadJumpPercent",8340)function updateNextButton(a)a._btn_next=a._panel:getUIByName
"Button_next"a._btn_next:stopAllActions()if not a._copyChapterDto then return nil end local b=a._copyChapterDto.nextChapterId
local c=HeroLegendCopyProxy:ins()if b and c:checkChapterCanAttack(b)then a._btn_next:setVisible(true)g.uiEffectUtil:playFloat(
a._btn_next,ccp(-10,0),ccp(10,0),.5)else a._btn_next:setVisible(false)end end function enterBarrageRoom(a)a._barrageProxy:enterRoom(
1,function()g.loadingManager:hideDataLoading()end,true)end _B(_M,"leaveBarrageRoom",520)function backScene(a)super.backScene(
a)a:checkFormationStatus()a:jump2DesCopy()end _B(_M,"backBtnHandler",531,"formationHandler",1728)function
nextChapterHandler(a)if not a._copyChapterDto then return nil end local b=a._copyChapterDto.nextChapterId local c=
HeroLegendCopyProxy:ins()if b and c:checkChapterCanAttack(b)then a._tb={copyChapterId=b,backBtnCb=function()end}local d=
a._tb.copyChapterId a._proxy:setChapterId(d)if a._proxy:getStronghInfoByChapter(d)then a:jump2DesCopy()else a._proxy:checkDataAvialable(
function()a:jump2DesCopy()end)end end end function createTabEvent(a)local b={}b.Button_back=function(...)a:backBtnHandler()
end b.Button_formation=function()a:formationHandler()end b.Button_danmu=function()g.moduleManager.open(g.panelNameConst.barragePanel)
end b.Button_shuoming=function()g.moduleManager.open(g.panelNameConst.introductionPanel,37)end b.Button_next=function()a:nextChapterHandler()
end return b end function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_formation=
g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_danmu=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_shuoming=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_next=g.soundConst.SOUND_UI_NORMAL_CLICK return b end end)_R(
"game/modules/heroLegend/copy/sweep/HeroLegendCopySweepItem",function(...)module(...,_SU"BaseListViewCell",_PS)
HeroLegendStronghProxy=_RM"heroLegend.copy.strongh.HeroLegendStronghProxy"ListViewWithBaseCellAdapter=require
"ui.ListViewWithBaseCellAdapter"DropItemCell_sweep=_RM"copy.common.DropItemCell_sweep"_B(_M,"dispose",2942)function ctor(
a)super.ctor(a)a._item=g.baseJsonUI:new"UI_cuplicate_saoDangItem"a:addChild(a._item)a._timesLbl=a._item:getUIByName
"Label_saoDangItemCiShu"a._expNumLbl=a._item:getUIByName"Label_saoDangItemExpValue"a._copperNumLbl=a._item:getUIByName
"Label_saoDangItemGold"a._lb_legend_coin=a._item:getUIByName"Label_zhujianNum"a._noDropLbl=a._item:getUIByName
"Label_noItem"a._item:getUIByName"Image_zhujian":setVisible(true)a._lb_legend_coin:setVisible(true)a._listViewAdapter=
ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._item:getUIByName"ListView_saoDangItemItem",
DropItemCell_sweep,80,20)a._copperNumLbl:setText"0"a._noDropLbl:setText(lang"shen_62")a._item:getUIByName
"Image_saoDangItemGold":setVisible(false)a._item:getUIByName"Image_exp":setVisible(false)a._expNumLbl:setVisible(false)a._copperNumLbl:setVisible(
false)end _B(_M,"getCopyId",1484,"getDropsReward",2035)function setData(a,b,c)if a._lastDataRef==b and a._lastIndex==c
and b~=nil then return end a._lastDataRef=b a._lastIndex=c super.setData(a,b,c)a._curIndex=c local d=a:getCopyId()local
e=g.databaseManager.copyReader:getCopyInfoById(d)local f=e.legend_coin a._lb_legend_coin:setText(f)a._timesLbl:setText(
string.format(lang"shen_63",tostring(c)))local h,i=a:getDropsReward(b)if#h==0 then a._noDropLbl:setVisible(true)else a._noDropLbl:setVisible(
false)end a._listViewAdapter:resetData(h)local j=a._listViewAdapter:getShowAllCell()local k={}for l,m in ipairs(j)do
local n=m:getItemContainer()n:setVisible(true)n:stopAllActions()k[l]=n end if true then return end end _B(_M,
"showMotion",558,"clearData",2337)end)_R("game/modules/heroLegend/copy/sweep/HeroLegendCopySweepItemTotal",function(...)
module(...,_SU"BaseListViewCell",_PS)HeroLegendStronghProxy=_RM"heroLegend.copy.strongh.HeroLegendStronghProxy"
ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"DropItemCell_sweep=_RM
"copy.common.DropItemCell_sweep"_B(_M,"dispose",2942)function ctor(a)super.ctor(a)a._item=g.baseJsonUI:new
"UI_cuplicate_saoDangTotal"a:addChild(a._item)a._expNumLbl=a._item:getUIByName"Label_exp"a._copperNumLbl=a._item:getUIByName
"Label_copper"a._noDropLbl=a._item:getUIByName"Label_noItem"a._titleMotionContainer=a._item:getUIByName"Image_title"a._bgImg
=a._item:getUIByName"Image_bg"a._lb_legend_coin=a._item:getUIByName"Label_zhujianNum"a._item:getUIByName"Image_zhujian":setVisible(
true)a._lb_legend_coin:setVisible(true)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._item:getUIByName
"ListView_21",DropItemCell_sweep,80,20)a._copperNumLbl:setText"0"a._noDropLbl:setText(lang"shen_62")a._item:getUIByName
"Image_copperIcon":setVisible(false)a._item:getUIByName"Image_expIcon":setVisible(false)a._expNumLbl:setVisible(false)a._copperNumLbl:setVisible(
false)end _B(_M,"getCopyId",1484,"getDropsReward",2035)function setData(a,b,c)if a._lastDataRef==b and a._lastIndex==c
and b~=nil then return end a._lastDataRef=b a._lastIndex=c super.setData(a,b,c)b=b.data local d=a:getCopyId()local e=g.databaseManager.copyReader:getCopyInfoById(
d)a._lb_legend_coin:setText(e.legend_coin*b.totalNum)local f,h=a:getDropsReward(b)if#f==0 then a._noDropLbl:setVisible(
true)else a._noDropLbl:setVisible(false)end a._listViewAdapter:resetData(f)if true then return end end _B(_M,
"showMotion",558,"clearData",2337)end)_R("game/modules/heroLegend/copy/sweep/HeroLegendCopySweepPanel",function()return
function(...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"
HeroLegendCopySweepItem=_RM"heroLegend.copy.sweep.HeroLegendCopySweepItem"HeroLegendCopySweepItemTotal=_RM
"heroLegend.copy.sweep.HeroLegendCopySweepItemTotal"HeroLegendStronghProxy=_RM
"heroLegend.copy.strongh.HeroLegendStronghProxy"TX_URL1="copy/saodangtubiaoTX"wupinhuode_huodejiangli_down1=
"gainItem/wupinhuode_huodejiangli_down1"TemplateItem=_RS"item.TemplateItem"_B(_M,"clear",6334,"clearTimer",5851,
"addNoter",1442,"removeNoter",846)function ctor(a,b,c)super.ctor(a,b)if type(c)~="table"or not c.copyId then a:abortCtor()
return end g.assetManager:loadRes(TX_URL1)g.assetManager:loadRes(wupinhuode_huodejiangli_down1)a._proxy=
HeroLegendStronghProxy:ins()a._panel=nil a._needAddNum=c.needAddNum a._isSweepAll=c.isSweepAll a._data=c.data a._chapter_id
=c.chapter_id a._copyId=c.copyId a:initLayout()g.mainData.userdata:bindSetter("level",a.levelChange,a)a:setBlackBg()a:addNoter()
end _B(_M,"showFinished",1032,"initLayout",7493)function initDropItems(a)local b=a._panel:getUIByName"Panel_location1"
local c=a._panel:getUIByName"Panel_location2"a._dto=g.databaseManager.copyReader:getCopyInfoById(a._copyId)local d=a._dto.heroOrEquipDrop
local e=#d b:setVisible(e>0)c:setVisible(e>1)if e==1 then b:setPositionY((b:getPositionY()+c:getPositionY())/2)end for f,
h in ipairs(d)do local i={g.priceTypeConst.ITEM,h,0}local j=g.priceIconFactory:createIconByTable(i,g.priceTypeConst.TYPE_6,
false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)local k=a._panel:getUIByName(
string.format("Panel_item%d",f))k:addChild(j)end end function initListView(a)a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._panel:getUIByName"ListView_saoDang",HeroLegendCopySweepItem,150,3)a._list_adapter:regCellCreater(
a.createListViewCell,a)a._list_adapter:setBoundariesGap(0,50)a:addHistoryData(a._data)a._dataLen=#a._data a._list_adapter:resetData(
a._data)end _B(_M,"levelChange",110,"lvupPanelClose",787,"addData",5659)function updateDropItems(a)if not a._dto or not
a._dto.heroOrEquipDrop then return end a._dropMaxNumCache=a._dropMaxNumCache or{}local b=a._dto.heroOrEquipDrop for c,d
in ipairs(b)do local e=a._panel:getUIByName(string.format("Label_item%d",c))if e then local f=g.mainData.bagData:getNumByTempId(
d)or 0 local h=a._dropMaxNumCache[d]if h==nil then local i=TemplateItem:new(d)if i.tempItemType==g.itemConsts.ITEM_TYPE_HEROFRAGMENT
then local j=g.databaseManager.heroReader:getRowById(i.dbItem.composit_hero_id)h=j and j.frag_count or 0 else h=(i.dbItem
and i.dbItem.frag_count)or 0 end a._dropMaxNumCache[d]=h end e:setText(string.format("%d/%d",f,h))if f>=h then e:setColor(
ccc3(0xFF,0xC8,0x5C))else e:setColor(ccc3(0xFF,0,0))end end end end _B(_M,"startSweepingLblAction",6923,"recircleTimer",
5994,"reSweep",8260,"sweepEnd",5499,"overlapTotalRewards",7437)function createListViewCell(a,b,c)local d=1 local e=
HeroLegendCopySweepItem if c.isTotal then e=HeroLegendCopySweepItemTotal d=2 end local f=a._list_adapter:getCellByCellTypeFromPool(
"CopySweepCellType_"..d)if f~=nil then a:checkCellMotion(b,f)return f end f=e:new()f:setCellType("CopySweepCellType_"..d)
a:checkCellMotion(b,f)return f end _B(_M,"checkCellMotion",948,"completeHandler",2735,"createTabEvent",2592,
"createTabSound",1821)function getName(a)return g.panelNameConst.heroLegendCopySweepPanel end do local i=ctor function
ctor(a,b,c)c=type(c)=="table"and c or{}c.data=type(c.data)=="table"and c.data or{}return i(a,b,c)end function
addHistoryData(a,b)a._totalData=a._totalData or{}for c,d in ipairs(type(b)=="table"and b or{})do a._totalData[#a._totalData
+1]=d end end if initDropItems and HeroLegendCopySweepItem then function initDropItems(a)local b=a._panel:getUIByName
"Panel_location1"local c=a._panel:getUIByName"Panel_location2"a._dto=(a._copyId and g.databaseManager.copyReader:getCopyInfoById(
a._copyId))or nil local d=(a._dto and type(a._dto.heroOrEquipDrop)=="table")and a._dto.heroOrEquipDrop or{}local e=#d if
b then b:setVisible(e>0)end if c then c:setVisible(e>1)end if e==1 and b and c then b:setPositionY((b:getPositionY()+c:getPositionY())
/2)end for f,h in ipairs(d)do local i={g.priceTypeConst.ITEM,h,0}local j=g.priceIconFactory:createIconByTable(i,g.priceTypeConst.TYPE_6,
false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)local k=a._panel:getUIByName(
string.format("Panel_item%d",f))if k and j then k:addChild(j)end end end end end end end,true)_R(
"game/modules/heroLegend/handbook/HeroLegendBookChapterItem",function(...)module(...,_SU"BaseListViewCell",_PS)
heroLegendBookData=g.mainData.heroLegendBookData UIEffectUtil=_RU"UIEffectUtil"function ctor(a,b)super.ctor(a,b)a.panel=
g.baseJsonUI:new("UI_heroLegend_main_cell")a:addChild(a.panel)a.openPnl=a.panel:getUIByName("Panel_open")a.nOpenPnl=a.panel:getUIByName(
"Panel_notOpen")a.chapterName=a.panel:getUIByName("Label_chapterName")a.chapterLab=a.panel:getUIByName("Label_chapter")a.tips1
=a.panel:getUIByName("Label_tips1")a.tips2=a.panel:getUIByName("Label_tips2")a.progressBar=a.panel:getUIByName(
"ProgressBar_progress")a.progressLab1=a.panel:getUIByName("Label_progress1")a.progressLab2=a.panel:getUIByName(
"Label_progress2")a.bgImg=a.panel:getUIByName("Image_bg")a.grayImg=a.panel:getUIByName("Image_zhihui")a.redP=a.panel:getUIByName(
"Image_redP")g.util.addLabelStroke(a.tips1,ccc3(0x26,0x17,0x17))g.util.addLabelStroke(a.tips2,ccc3(0x26,0x17,0x17))g.util.addLabelStroke(
a.progressLab1,ccc3(0x1f,0x22,0x22))g.util.addLabelStroke(a.progressLab2,ccc3(0x1f,0x22,0x22))end function setData(a,b,c)
super.setData(a,b,c)local d=g.databaseManager.heroLegendChapterReader:getRowById(b.id)a.chapterName:setText(d.name)a.chapterLab:setText(
string.format(lang("translate_1322"),g.util:getChineseByNum(b.id)))a.bgImg:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,
d.interface_pic))if heroLegendBookData:bChapterOpen(b.id)then a.openPnl:setVisible(true)a.nOpenPnl:setVisible(false)a.grayImg:setVisible(
false)a.progressBar:setPercent(b.haveNum/#(b.bookIds)*100)a.progressLab1:setText(b.haveNum)a.progressLab2:setText(string.format(
"/%d",#(b.bookIds)))a.bgImg:setTouchEnabled(true)a.armature=UIEffectUtil:playArmature(heroLegendBookData.chapterRes[b.id],
nil,ccp(0,0),0,a.bgImg)else a.openPnl:setVisible(false)a.nOpenPnl:setVisible(true)a.grayImg:setVisible(true)a.tips1:setText(
string.format(lang("translate_1323"),d.open_condition_lv))a.tips2:setText(string.format(lang("translate_1324"),d.open_condition_num))
a.bgImg:setTouchEnabled(false)a.grayImg:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,d.masking_pic))end a.redP:setVisible(
b.redPoint:getState())a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end function
clearData(a)if a.armature then a.armature:removeFromParentAndCleanup(true)a.armature=nil end super.clearData(a)end
function createTabEvent(a)local b={}b["Image_bg"]=function()g.moduleManager.open(g.panelNameConst.heroLegendBookPanel,{
chapterData=a.data})end return b end _B(_M,"createTabSound",1984)function dispose(a)if a.armature then a.armature:removeFromParentAndCleanup(
true)a.armature=nil end super.dispose(a)end end)_R("game/modules/heroLegend/handbook/HeroLegendBookChapterPanel",
function(...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"
HeroLegendBookChapterItem=_RM"heroLegend.handbook.HeroLegendBookChapterItem"heroLegendBookData=g.mainData.heroLegendBookData
UIEffectUtil=require"ui.UIEffectUtil"FrameRate=UIEffectUtil.FrameRate _B(_M,"ctor",2049,"initPanel",4855)function
initComp(a)local b=a.panel:getUIByName"ListView_show"a.bagRedP=a.panel:getUIByName"Image_bagRedP"a.expandBtn=a.panel:getUIByName
"Button_expand"g.util.addLabelStroke(a.panel:getUIByName"Label_title",ccc3(0x4f,0x24,0x00))b:setTouchEnabled(true)a.chapterLVA
=ListViewWithBaseCellAdapter:new()a.chapterLVA:regUI(b,HeroLegendBookChapterItem,348,10,1,404,0)a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())a:createAttrPanel()end function setDataToUI(a)a.chapterLVA:resetData(
heroLegendBookData.chapterTable)local b=g.databaseManager.affixReader local c=g.attrUtil:getAttrList(heroLegendBookData.attrMap)
local d=g.attrUtil:getAttrList(heroLegendBookData.bonusAttrMap)local e=#c for f=1,17 do if f<=e then local h=c[f]if h
then a.attrComp[f].attr:setVisible(true)a.attrComp[f].attr:setText(b:getShowValue(h[1],math.ceil(h[2]*(1+(
heroLegendBookData:getPercentAttr(h[1])+heroLegendBookData:getMasterAttr(h[1])+heroLegendBookData:getHalidomAddPer(h[1]))
/10000))))a.attrComp[f].attrName:setText(b:getAffixNameById(h[1]))else a.attrComp[f].attr:setVisible(false)end else a.attrComp[
f].attr:setVisible(false)end end a.bagRedP:setVisible(g.mainData.bagData:checkHeroLegendFragmentPoint())end _B(_M,
"loadRes",2814,"removeRes",2815,"regNote",4751,"removeNote",3676,"createTabEvent",6865,"createTabSound",5384)function
expandInfoHandler(a)if a.expandFlag then a.expandFlag=false a.attrImg:runAction(CCMoveBy:create(20/FrameRate,ccp(0,-297)))
a.expandBtn:setFlipY(true)else a.expandFlag=true a.attrImg:runAction(CCMoveBy:create(20/FrameRate,ccp(0,297)))a.expandBtn:setFlipY(
false)local b=Layout:create()b:setSize(CCSize(1136,768))b:setTouchEnabled(true)local c=g.alertSuspend:showTouchWidgetAlert(
b,0,ccp(0,-64))local d=function(...)local function d(b,d)if d==TOUCH_EVENT_ENDED then a:expandInfoHandler()if _G.__deferRemoveNodeSafe
then _G.__deferRemoveNodeSafe(c)end end end b:addTouchEventListener(d)end d()end end function createAttrPanel(a)local b=
a.panel:getUIByName"Image_attr"a.attrImg=b a.attrComp={}for c=1,17 do local d if c%2==0 then d=1 else d=-1 end local e=
Label:create()e:setFontSize(22)e:setColor(ccc3(0xbf,0xa2,0x75))e:setPosition(ccp(-170,0))local f=Label:create()f:setFontSize(
22)f:setColor(ccc3(0xff,0xf8,0xd0))f:setPosition(ccp(d*241+90,392-math.ceil(c/2)*44+44))f:addChild(e)b:addChild(f)a.attrComp[
c]={}a.attrComp[c].attrName=e a.attrComp[c].attr=f end end function onBagRedChg(a,b)if b.data.key=="hero_legend"then a.bagRedP:setVisible(
b.data.isShow)end end _B(_M,"getName",425,"clear",2952)end)_R(
"game/modules/heroLegend/handbook/HeroLegendBookFilterItem",function(...)module(...,_SU"BaseListViewCell",_PS)
heroLegendBookData=g.mainData.heroLegendBookData _B(_M,"ctor",6730,"setData",4318,"selectHandle",4544,"createTabEvent",
2653,"createTabSound",1984,"dispose",224)end)_R("game/modules/heroLegend/handbook/HeroLegendBookFilterPanel",function(
...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"heroLegendBookFilterItem=
_RM"heroLegend.handbook.HeroLegendBookFilterItem"heroLegendBookData=g.mainData.heroLegendBookData UIEffectUtil=_RU
"UIEffectUtil"_B(_M,"ctor",2791)function initPanel(a)a.panel=g.baseJsonUI:new("UI_heroLegend_filtrate")a:addWidget(a.panel)
g.util.addLabelStroke(a.panel:getUIByName("Label_title"),ccc3(0x4f,0x20,0x00))a.panel:getUIByName("Button_select"):enableTitleStroke(
ccc3(0x82,0x24,0x0f),1,true)a:initComp()a:regNote()a:setDataToUI()a:setOutSideClose(true)end function initComp(a)local b
=a.panel:getUIByName("ListView_show")b:setTouchEnabled(true)a.chapterLVA=ListViewWithBaseCellAdapter:new()a.chapterLVA:regUI(
b,heroLegendBookFilterItem,75,6,1,368,0)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())
end function setDataToUI(a)local b={}local c=g.databaseManager.heroLegendRaffleReader:getRowById(1).handbook_types for d,
e in ipairs(c)do local f={}f.bSelect=false f.name=e b[d]=f end a.chapterLVA:resetData(b)a.typeData=b end _B(_M,"regNote",
2,"removeNote",2)function createTabEvent(a)local b={}b["Button_select"]=function()local b={}for c,d in ipairs(a.typeData)
do if d.bSelect then table.insert(b,c)end end if next(b)~=nil then a.parent:resetFilterData(b)end a:close()end return b
end _B(_M,"createTabSound",1968)function getName(a)return g.panelNameConst.heroLegendBookFilterPanel end _B(_M,"clear",
2952)end)_R("game/modules/heroLegend/handbook/HeroLegendBookItem",function(...)module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"heroLegendBookData=g.mainData.heroLegendBookData
UIEffectUtil=_RU"UIEffectUtil"function ctor(a,b)super.ctor(a,b)a.panel=g.baseJsonUI:new("UI_heroLegend_group_cell")a:addChild(
a.panel)a.title=a.panel:getUIByName("Label_title")a.mainLV=a.panel:getUIByName("ListView_show")a.actBtn=a.panel:getUIByName(
"Button_activate")a.actedImg=a.panel:getUIByName("Image_activated")g.util.addLabelStroke(a.title,ccc3(0x96,0x38,0x00))
local c={}for d=1,3 do c[d]={}c[d].attr=a.panel:getUIByName("Label_att"..d)c[d].attrName=a.panel:getUIByName(
"Label_attName"..d)end a.attrLabs=c a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())
end function setData(a,b,c)super.setData(a,b,c)local d=heroLegendBookData.bookData[b]local e=d.cData if d.isHave then a.actBtn:setVisible(
false)a.actedImg:setVisible(true)else a.actBtn:setVisible(true)a.actedImg:setVisible(false)end local f=g.databaseManager.affixReader
local h=e.activate_attribute_base local i=e.activate_attribute_pencent local j=#h for k=1,3 do if k<=j then local l=h[k]
if l then a.attrLabs[k].attr:setVisible(true)a.attrLabs[k].attr:setText("+"..f:getShowValue(l[1],l[2]))a.attrLabs[k].attrName:setText(
f:getAffixNameById(l[1]))else a.attrLabs[k].attr:setVisible(false)end else local m=i[k-j]if m then a.attrLabs[k].attr:setVisible(
true)a.attrLabs[k].attr:setText(string.format("+%s%%",m[2]/100))a.attrLabs[k].attrName:setText(lang("translate_1325")..f:getAffixNameById(
m[1]))else a.attrLabs[k].attr:setVisible(false)end end end a.title:setText(e.title)a:setLVData(e.item_ids)end function
setLVData(a,b)a.mainLV:removeAllItems()local c=true local d=g.mainData.bagData for e,f in ipairs(b)do local h=g.priceIconFactory:createIconById(
g.priceTypeConst.ITEM,f,1,g.priceTypeConst.TYPE_4,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,false,g.soundConst.SOUND_CHAT_SEND_BTN)
local i=g.itemFactory:getRecord(f)local j=ccc3(g.qualityColourConst.getColourByQualityId(i.quality))if d:getNumByTempId(
f)==0 then c=false g.util:shader(h,1,true)end local k=g.baseJsonUI:new("UI_heroLegend_group_cell2")local l=k:getUIByName(
"Label_name")l:setText(i.name)l:setColor(j)k:addChild(h)h:setPosition(ccp(5,22))a.mainLV:pushBackCustomItem(k)end if not
c then g.util:shader(a.actBtn,1,true)a.actBtn:setTouchEnabled(false)else g.util:shader(a.actBtn,0,true)a.actBtn:setTouchEnabled(
true)end end function createTabEvent(a)local b={}b["Button_activate"]=function()function cb()a.actBtn:setVisible(false)a.actedImg:setVisible(
true)local b=Layout:create()UIEffectUtil:playArmatureOnce("qianghuajinglianTX","jihuo",ccp(568,320),0,b)g.alertSuspend:showWidgetAlert(
b,1)end heroLegendBookData:openBook(a.data,cb)end return b end function createTabSound(a)local b={}b["Button_activate"]=
g.soundConst.SOUND_UI_NORMAL_BACK return b end _B(_M,"dispose",224)end)_R(
"game/modules/heroLegend/handbook/HeroLegendBookMasterItem",function(...)module(...,_SU"BaseListViewCell",_PS)
heroLegendBookData=g.mainData.heroLegendBookData function ctor(a,b)super.ctor(a,b)a.panel=g.baseJsonUI:new(
"UI_heroLegend_master_cell")a:addChild(a.panel)a.desLab=a.panel:getUIByName("Label_des")end function setData(a,b,c)super.setData(
a,b,c)local d=g.databaseManager.affixReader local e=b.attr[1]a.desLab:setText(string.format(lang("translate_1321"),b.num,
d:getAffixNameById(e[1]),e[2]/100))local f if b.isOpen then f=ccc3(0x31,0xf2,0x37)else f=ccc3(0xd8,0xad,0x5d)end a.desLab:setColor(
f)end _B(_M,"createTabEvent",533,"createTabSound",533,"dispose",224)end)_R(
"game/modules/heroLegend/handbook/HeroLegendBookMasterPanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"heroLegendBookMasterItem=_RM
"heroLegend.handbook.HeroLegendBookMasterItem"heroLegendBookData=g.mainData.heroLegendBookData UIEffectUtil=_RU
"UIEffectUtil"_B(_M,"ctor",2791)function initPanel(a)a.panel=g.baseJsonUI:new("UI_heroLegend_master")a:addWidget(a.panel)
a:initComp()a:regNote()a:setDataToUI()a:setOutSideClose(true)end function initComp(a)local b=a.panel:getUIByName(
"ListView_main")g.util.addLabelStroke(a.panel:getUIByName("Label_title"),ccc3(0x4f,0x20,0x00))b:setTouchEnabled(true)a.mainLVA
=ListViewWithBaseCellAdapter:new()a.mainLVA:regUI(b,heroLegendBookMasterItem,30,15,1,550,0)a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())end function setDataToUI(a)local b=g.databaseManager.heroLegendMasterReader:getRowById(
1)local c=heroLegendBookData.masterLv local d={}for e=1,#(b.open_lv)do local f if e<=c then f=true else f=false end d[e]
={num=b.open_lv[e],attr=b["attr_"..e],isOpen=f}end a.mainLVA:resetData(d)end _B(_M,"regNote",2,"removeNote",2,
"createTabEvent",533,"createTabSound",533)function getName(a)return g.panelNameConst.heroLegendBookMasterPanel end _B(_M,
"clear",2954)end)_R("game/modules/heroLegend/handbook/HeroLegendBookPanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"HeroLegendBookItem=_RM
"heroLegend.handbook.HeroLegendBookItem"heroLegendBookData=g.mainData.heroLegendBookData function ctor(a,b,c)super.ctor(
a,b)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.chapterData=
c.chapterData a:initPanel()end function initPanel(a)a.panel=g.baseJsonUI:new("UI_heroLegend_group")a:addWidget(a.panel)a.showIds
=clone(a.chapterData.bookIds,true)a:loadRes()a:initComp()a:sortIds()a:regNote()a:setDataToUI()end function initComp(a)
local b=a.panel:getUIByName("ListView_show")b:setTouchEnabled(true)a.mainLVA=ListViewWithBaseCellAdapter:new()a.mainLVA:regUI(
b,HeroLegendBookItem,219,10,2,476,27)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())
local backBtn=a.panel:getUIByName("Button_back")local tmp=g.baseJsonUI:new("UI_heroLegend_group_cell")local src=tmp and tmp:getUIByName("Button_activate")if backBtn and src and src.clone then local btn=src:clone()local bx,by=backBtn:getPosition()btn:setName("Button_activateAll")btn:setPosition(ccp(bx+320,by))btn:setTitleText("Kích hoạt hết")btn:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)btn:setTouchEnabled(true)btn:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED then a:activateAll()end end)backBtn:getParent():addChild(btn,20)a.btn_activateAll=btn end
end function activateAll(a)if a._activatingAll then return end local ids={}for _,id in ipairs(a.showIds or{})do local bd=heroLegendBookData.bookData and heroLegendBookData.bookData[id]if bd and not bd.isHave and heroLegendBookData:bCanOpen(id)then ids[#ids+1]=id end end if#ids==0 then g.alertSuspend:showAlert("Không có sách nào đủ điều kiện kích hoạt")return end a._activatingAll=true local done=0 local function step(i)if i>#ids then a._activatingAll=false if not tolua.isnull(a.panel)then a:sortIds()a:setDataToUI()end g.alertSuspend:showAlert("Đã kích hoạt "..done.." Tam Quốc Sách!")return end local id=ids[i]if heroLegendBookData:bCanOpen(id)then heroLegendBookData:openBook(id,function()done=done+1 step(i+1)end)else step(i+1)end end step(1)end function sortIds(a)local b=function(a,b)local c=heroLegendBookData.bookData local d,e=0,0 if c[a].isHave then d=3
elseif heroLegendBookData:bCanOpen(a)then d=1 else d=2 end if c[b].isHave then e=3 elseif heroLegendBookData:bCanOpen(b)
then e=1 else e=2 end if d==e then local f for g=6,4,-1 do local h=heroLegendBookData:getResNumByQuality(a,g)local i=
heroLegendBookData:getResNumByQuality(b,g)if h~=i then return h>i end end return a<b else return d<e end end table.sort(
a.showIds,b)end function setDataToUI(a)a.mainLVA:resetData(a.showIds)end function onUpdateBag(a)a:setDataToUI()g.loadingManager:hideDataLoading(
"heroLegendOpen")end function regNote(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onUpdateBag,a)end _B(_M,
"removeNote",841)function loadRes(a)g.assetManager:loadRes("common/qianghuajinglianTX")end function removeRes(a)g.assetManager:removeRes(
"common/qianghuajinglianTX")end function createTabEvent(a)local b={}b["Button_back"]=function()a:close()end b[
"Button_filtrate"]=function()g.moduleManager.open(g.panelNameConst.heroLegendBookFilterPanel,a)end return b end function
resetFilterData(a,b)local c={}for d,e in ipairs(a.chapterData.bookIds)do local f=heroLegendBookData.bookData[e].cData.type
local g=false for h,i in ipairs(b)do for j,k in ipairs(f)do if i==k then g=true break end end if g then table.insert(c,e)
break end end end a.showIds=c a:sortIds()a:setDataToUI()a.mainLVA:jumpToPercent(0)end function createTabSound(a)local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_filtrate"]=g.soundConst.SOUND_UI_NORMAL_BACK return b end
function getName(a)return g.panelNameConst.heroLegendBookPanel end function clear(a)if a.mainLVA then a.mainLVA:dispose()
end a:removeNote()a:removeRes()heroLegendBookData:clearAllRedP()sendNotification(g.noteConst.HEROLEGEND_CLOSE_BOOK_PANEL)
super.clear(a)end end)_R("game/modules/heroLegend/raffle/HeroLegendChooseCell",function(...)module(...,_SU
"BaseListViewCell",_PS)BaseItemIcon=_RS"itemIcon.BaseItemIcon"heroLegendRaffleData=g.mainData.heroLegendRaffleData
function dispose(a)a._isSelect=nil end function ctor(a)super.ctor(a)a._panel=g.baseJsonUI:new(
"UI_heroLegend_recruit_chooseBagItem")a:setSize(a._panel:getSize())a:addChild(a._panel)a.iconPnl=a._panel:getUIByName(
"Panel_icon")a._lb_name=a._panel:getUIByName("Label_2")a._btn_select=a._panel:getUIByName("CheckBox_5")g.util.addLabelStroke(
a._lb_name,ccc3(0x00,0x00,0x00))a._panel:addTouchEventListener(function(b,c)a:selected(b,c)end)end function setData(a,b,
c)super.setData(a,b,c)a._data=b a._index=c a:addItemIcon(b.icon_info)a._isSelect=false local d=heroLegendRaffleData.tmpData.selectId
if d and d==c then a._isSelect=true end a:updateSelect(a._isSelect)end function addItemIcon(a,b)if a.itemIcon==nil then
a.itemIcon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_FLOAT,false,
true)a.itemIcon:setAnchorPoint(CCPoint(0.5,0.5))a.itemIcon:setTouchEnabled(false)a.iconPnl:addChild(a.itemIcon)a._lb_name:setText(
a._data.name)a._lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._data.quality)))else a:removeChild(a.itemIcon)
a.itemIcon=nil a:addItemIcon(b)end end function selected(a,b,c)if c==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
local d=nil if not a._isSelect then d=true end a:updateSelect(d)local e={}e["select"]=a._isSelect e["index"]=a._index e[
"number"]=a._data.number sendNotification(g.noteConst.NOTE_HEROLEGEND_RAFFLE_SELECT,e)end end _B(_M,"updateSelect",2014,
"setSelected",2,"cancelSelected",2)end)_R("game/modules/heroLegend/raffle/HeroLegendChoosePanel",function(...)module(...,
_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"HeroLegendChooseCell=_RM
"heroLegend.raffle.HeroLegendChooseCell"heroLegendRaffleData=g.mainData.heroLegendRaffleData TabButtonList=_RU
"TabButtonList"function dispose(a)heroLegendRaffleData.tmpData.selectId=nil if a._call_back~=nil then a._call_back()end
if a._list_adapter then a._list_adapter:dispose()end a._list_adapter=nil a._list_datas=nil a:removeNoter()a.rewardId=nil
a.itemId=nil a._lst_select_index=nil a._cur_index=nil a._is_open=nil end function addNoter(a)regNotification(g.noteConst.NOTE_HEROLEGEND_RAFFLE_SELECT,
a.updateSelect,a)end function removeNoter(a)removeNotification(g.noteConst.NOTE_HEROLEGEND_RAFFLE_SELECT,a)end function
ctor(a,b,c)super.ctor(a,b,c)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end
return end a.rewardId=c["rewardId"]a.itemId=c["itemId"]a._call_back=c.call a._list_datas={}a:initLayout()a:setOutSideClose(
true)a:addNoter()end function initLayout(a)local b=g.databaseManager.heroLegendRaffleReader:getRowById(1)a._panel=g.baseJsonUI:new(
"UI_heroLegend_recruit_chooseBag")a._panel:setTouchEnabled(false)a._panel:addEvent(a:createTabEvent())a._panel:addTouchBeginSoundMap(
a:createTabSound())a:addWidget(a._panel)local c=a._panel:getUIByName("Button_confirm")c:enableTitleStroke(ccc3(0x5c,0x33,
0x20),2,true)local d=b.luck_heroLegend_gift[a.rewardId][1]if heroLegendRaffleData.lucky_num>=d then a._is_open=true end
if not a._is_open then c:setTouchEnabled(false)g.util:shader(c,1,true)end a.tabBtns={}local e={}for f=1,4 do local h=a._panel:getUIByName(
"Button_country"..f)a._panel:getUIByName("Image_country"..f):loadTexture(g.resPathConst.CountryIcon..string.format(
"country_%d.png",f))e[h]=function()a:tabButtonHandler(f)end a.tabBtns[f]=h end a.tabButtonList=TabButtonList:new()a.tabButtonList:setButtons(
e)a.tabButtonList:setAllDefaultSound(g.soundConst.SOUND_UI_NORMAL_TABBUTTON)a._list_view=a._panel:getUIByName(
"ListView_7")a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(a._list_view,HeroLegendChooseCell,
155,10,4,154,0)a.tabButtonList:setDefaultSelect(a.tabBtns[1])a:tabButtonHandler(1)end function tabButtonHandler(a,b)if
not a._list_datas[b]then a:initListData()end local c=a._list_datas[b]or{}heroLegendRaffleData.tmpData.selectId=nil a.country
=b a._list_adapter:resetData(c)a._list_adapter:jumpToPercent(0)end function initListData(a)if not a.itemId then return
end local b={}for c=1,4 do b[c]={}end local d=g.databaseManager.directInfoReader:getRowById(a.itemId)local e=d["choose"]
for f,h in pairs(e)do local i=h[2]local j=h[1]local k=h[3]if i then local l=g.itemFactory:getRecord(i)local m={}m.id=i m.quality
=l.quality m.item_class=l.item_class m.name=l.name m.number=k m.originId=f local n={}n[1]=j n[2]=i n[3]=k m.icon_info=n
table.insert(b[l.country],m)end end a._list_datas=b end _B(_M,"sortFunc",7193)function updateSelect(a,b)local c=b["data"]
if not c then return end local d=c["select"]local e=c["index"]local f=c["number"]local g=nil local h=nil if d then g=e h
=f end a._cur_index=g heroLegendRaffleData.tmpData.selectId=g if a._lst_select_index and a._lst_select_index~=e then
local i=a._list_adapter:getCellByIndex(a._lst_select_index)if i then i:updateSelect(false)end end a._lst_select_index=e
end function confirmHandler(a)if a._cur_index then heroLegendRaffleData:receiveLuckReward(a.rewardId,a._list_datas[a.country][
a._cur_index].originId)else a:close()end end _B(_M,"clickOutSideHandler",143,"createTabEvent",2615,"createTabSound",1933)
function getName(a)return g.panelNameConst.heroLegendChoosePanel end end)_R(
"game/modules/heroLegend/raffle/HeroLegendRafflePanel",function(...)module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"TemplateItem=_RS"item.TemplateItem"BaseItemIcon=_RS
"itemIcon.MaterialIcon"ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"UIEffectUtil=_RU"UIEffectUtil"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"FrameRate=60 heroLegendRaffleData=g.mainData.heroLegendRaffleData function
addNoter(a)regNotification(g.noteConst.NOTE_HEROLEGEND_ON_RECEIVE_REWARD,a.refreshLuckyNum,a)regNotification(g.noteConst.HEROLEGEND_RAFFLE_DALIY_REFRESH,
a.refreshPrice,a)end function removeNoter(a)removeNotification(g.noteConst.NOTE_HEROLEGEND_ON_RECEIVE_REWARD,a)
removeNotification(g.noteConst.HEROLEGEND_RAFFLE_DALIY_REFRESH,a)end function loadRes(a)g.assetManager:loadRes(
"raffle/choujiangTX_juanzhou")g.assetManager:loadRes("common/lizhuanTX_baiping")g.assetManager:loadRes(
"common/lizhuanTX_guang1")g.assetManager:loadRes("common/lizhuanTX_guang2")g.assetManager:loadRes(
"common/lizhuanTX_guang3")g.assetManager:loadRes("common/lizhuanTX_juanzhou")g.assetManager:loadRes(
"common/BG_chouliezhuanTX")g.assetManager:loadRes("gainItem/wupinhuode_wupindonghua_1")g.assetManager:loadRes(
"gainItem/wupinhuode_uibao_1")g.assetManager:loadRes("gainItem/wupinhuode_uihuang_1")end function removeRes(a)g.assetManager:removeRes(
"raffle/choujiangTX_juanzhou")g.assetManager:removeRes("common/lizhuanTX_baiping")g.assetManager:removeRes(
"common/lizhuanTX_guang1")g.assetManager:removeRes("common/lizhuanTX_guang2")g.assetManager:removeRes(
"common/lizhuanTX_guang3")g.assetManager:removeRes("common/lizhuanTX_juanzhou")g.assetManager:removeRes(
"common/BG_chouliezhuanTX")g.assetManager:removeRes("gainItem/wupinhuode_wupindonghua_1")g.assetManager:removeRes(
"gainItem/wupinhuode_uibao_1")g.assetManager:removeRes("gainItem/wupinhuode_uihuang_1")end function ctor(a,b,c)super.ctor(
a,b)g.assetManager:addSpriteFrame("jsonUI/uiSourcePkg/recuit")a.luckPanelComp={}a:dataReady()end function dataReady(a)a:loadRes()
a:initLayout()a:addNoter()a:initResources()a:setDataToUI()end function initLayout(a)a.panel=g.baseJsonUI:new(
"UI_heroLegend_recruit_get")a:addWidget(a.panel)a.luckNum=a.panel:getUIByName("Label_luckNum")a.bgImg=a.panel:getUIByName(
"Image_bg")a.multiBuyBtn=a.panel:getUIByName("Button_multiBuy")a.singleBuyBtn=a.panel:getUIByName("Button_singleBuy")a.backBtn
=a.panel:getUIByName("Button_back")a.free1Lab=a.panel:getUIByName("Label_free1")a.price1Lab=a.panel:getUIByName(
"Label_price1")a.price2Lab=a.panel:getUIByName("Label_price2")a.luckyNowPnl=a.panel:getUIByName("Panel_luckyNow")a.luckyRestPnl
=a.panel:getUIByName("Panel_luckyRest")a.restTimes=a.panel:getUIByName("Label_luckyRestTimes")a.restNumLab=a.panel:getUIByName(
"Label_restNum")a.progressImg=a.panel:getUIByName("Image_luckProgress")a.progressBar=a.panel:getUIByName(
"ProgressBar_luckProgress")a.progressLab=a.panel:getUIByName("Label_luckProgress")a.freeRestTime=a.panel:getUIByName(
"Label_restTime")a.freeRestTimer=LessTimeLabelAdapter:new()a.freeRestTimer:regInfo(a.freeRestTime,nil,nil,nil)a.multiBuyBtn:enableTitleStroke(
ccc3(0x82,0x3d,0x0f),1,true)a.singleBuyBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)g.util.addLabelStroke(a.panel:getUIByName(
"Label_word3"),ccc3(0x00,0x00,0x00))g.util.addLabelStroke(a.restTimes,ccc3(0x00,0x00,0x00))g.util.addLabelStroke(a.panel:getUIByName(
"Label_word4"),ccc3(0x00,0x00,0x00))g.util.addLabelStroke(a.panel:getUIByName("Label_pinzhi"),ccc3(0x00,0x00,0x00))g.util.addLabelStroke(
a.panel:getUIByName("Label_word5"),ccc3(0x00,0x00,0x00))g.util.addLabelStroke(a.panel:getUIByName("Label_luckName"),ccc3(
0x00,0x00,0x00))g.util.addLabelStroke(a.progressLab,ccc3(0x00,0x00,0x00))a:initLuckPanel()local b=g.databaseManager.heroLegendRaffleReader:getRowById(
1)a.price2Lab:setText(b.multi_raffle_item)a.price1Lab:setText(b.raffle_item)UIEffectUtil:playArmature(
"BG_chouliezhuanTX",nil,ccp(0,0),0,a.bgImg,0)local c=CCArmature:create("lizhuanTX_juanzhou")c:setPosition(ccp(568,320))a.panel:addNode(
c)local d=c:getAnimation()d:play("lizhuanTX_juanzhou_1")d:pause()a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(
a:createTabSound())end function initResources(a)a.resourcesUI=ResourcesFreeCombineUI:new()a.resourcesUI:regInfo({g.priceTypeConst.LEGEND_BOOK_COIN,
g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})a:addChild(a.resourcesUI)end function initLuckPanel(a)local b=g.databaseManager.heroLegendRaffleReader:getRowById(
1)local c=b.luck_heroLegend_gift local d=b.luck_heroLegend_head for e=1,3 do local f={}f.gottenImg=a.panel:getUIByName(
"Image_yilingqu"..e)f.luckLab=a.panel:getUIByName("Label_luck"..e)f.headBg=a.panel:getUIByName("Panel_headBg"..e)local h
=UIEffectUtil:playArmature("wupinhuode_uihuang_1",nil,ccp(0,0),0,f.headBg,1)f.bgArm=h local i=c[e]local j=i[1]local k=i[
2]local l=d[e]f.luckyNum=j f.luckLab:setText(j)local function m(a,b)if b==TOUCH_EVENT_ENDED then local c={}c.rewardId=e
c.itemId=k AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)g.moduleManager.open(g.panelNameConst.heroLegendChoosePanel,
c)end end local n=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,l,1,g.priceTypeConst.TYPE_4,false,nil,false,
true,false,g.soundConst.SOUND_CHAT_SEND_BTN)n:setAnchorPoint(ccp(0.5,0.5))n:addTouchEventListener(m)f.headBg:addChild(n,
2)f.itemIcon=n a.luckPanelComp[e]=f end end function setDataToUI(a)a:refreshPrice()a:refreshLuckyNum()a:refreshIdx()end
function refreshPrice(a)local b=g.databaseManager.heroLegendRaffleReader:getRowById(1)if heroLegendRaffleData.free_num>0
then a.free1Lab:setVisible(true)a.price1Lab:setVisible(false)a.freeRestTime:setVisible(false)else a.free1Lab:setVisible(
false)a.price1Lab:setVisible(true)a.freeRestTime:setVisible(true)local c=g.timeManager:getServerTime()local d=g.timeUtil:getToday0AmTimeStamp(
c)+24*3600-c a.freeRestTimer:setLessTime(d)end end function refreshLuckyNum(a)local b=g.databaseManager.heroLegendRaffleReader:getRowById(
1)local c=b.luck_top local d=heroLegendRaffleData.lucky_num a.progressBar:setPercent(d/c*100)a.progressLab:setText(d..
"/"..c)a.luckNum:setText(d)for e=1,3 do local f=a.luckPanelComp[e]if heroLegendRaffleData.lucky_box[e]then f.gottenImg:setVisible(
true)g.util:shader(f.itemIcon,0,true)f.itemIcon:setTouchEnabled(false)f.bgArm:setVisible(false)elseif
heroLegendRaffleData.lucky_num>=f.luckyNum then f.gottenImg:setVisible(false)g.util:shader(f.itemIcon,0,true)f.itemIcon:setTouchEnabled(
true)f.bgArm:setVisible(true)else f.gottenImg:setVisible(false)g.util:shader(f.itemIcon,1,true)f.itemIcon:setTouchEnabled(
true)f.bgArm:setVisible(false)end local h=heroLegendRaffleData.lucky_num end end function refreshIdx(a)local b=g.databaseManager.vipReader:getValueByVipAndKey(
g.mainData.userdata.vip,"heroLegend_recruit_times")a.restNumLab:setText(b-heroLegendRaffleData.today_num)if
heroLegendRaffleData.idx==0 then a.luckyNowPnl:setVisible(true)a.luckyRestPnl:setVisible(false)else a.luckyNowPnl:setVisible(
false)a.luckyRestPnl:setVisible(true)a.restTimes:setText(heroLegendRaffleData.idx)end end function raffleHandler(a,b)
local c=0 if b==1 then c=1 else c=g.databaseManager.heroLegendRaffleReader:getRowById(1).multi_raffle_number end local d
=function(b)g.moduleManager.open(g.panelNameConst.heroLegendRaffleSuccessPanel,{times=c,ret=b,parent=a})end
heroLegendRaffleData:raffle(c,d)end _B(_M,"dailyRefresh",2)function scanHandler(a)g.moduleManager.open(g.panelNameConst.heroLegendRaffleScanPanel)
end _B(_M,"backHandler",143)function createEventTable(a)local b={}b["Button_yulan"]=function()a:scanHandler()end b[
"Button_back"]=function()a:backHandler()end b["Button_singleBuy"]=function()a:raffleHandler(1)end b["Button_multiBuy"]=
function()a:raffleHandler(2)end return b end function createTabSound(a)local b={}b["Button_yulan"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_singleBuy"]=g.soundConst.SOUND_UI_NORMAL_CLICK b[
"Button_multiBuy"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function dispose(a)sendNotification(g.noteConst.NOTE_HEROLEGEND_RAFFLE_RED_POINT)
if a.freeRestTimer then a.freeRestTimer:dispose()a.freeRestTimer=nil end a:removeNoter()a:removeRes()super.dispose(a)end
function getName(a)return g.panelNameConst.heroLegendRafflePanel end end)_A(
"game/modules/heroLegend/raffle/HeroLegendRaffleScanCell","game/modules/godArmRaffle/scan/GodArmRaffleScanCell")_R(
"game/modules/heroLegend/raffle/HeroLegendRaffleScanPanel",function(...)module(...,_SU"BasePanel",_PS)RaffleConst=_RC
"RaffleConst"TabButtonList=_RU"TabButtonList"ListViewWithTitleLineAdapter=_RU
"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"HeroLegendRaffleScanTitleCell=_RM
"heroLegend.raffle.HeroLegendRaffleScanTitleCell"ListViewTitleDto=_RS"ListViewTitleDto"HeroLegendRaffleScanCell=_RM
"heroLegend.raffle.HeroLegendRaffleScanCell"_B(_M,"dispose",4034)function ctor(a,b,c)super.ctor(a,b)a._cur_raffle_id=c
or 1 a._list_datas={}a:initLayout()a:setOutSideClose(true)end function initLayout(a)a._panel=g.baseJsonUI:new(
"UI_heroLegend_preview")a:addWidget(a._panel)g.util.addLabelStroke(a._panel:getUIByName("Label_title"),ccc3(0x4f,0x20,
0x00))a._panel:addEvent(a:createEventTable())a.tabBtns={}local b={}for c=1,4 do local d=a._panel:getUIByName(
"Button_country"..c)b[d]=function()a:tabButtonHandler(c)end a.tabBtns[c]=d end a.tabButtonList=TabButtonList:new()a.tabButtonList:setButtons(
b)a.tabButtonList:setAllDefaultSound(g.soundConst.SOUND_UI_NORMAL_TABBUTTON)local e=a._panel:getUIByName("ListView_7")a._list_adapter
=ListViewWithTitleLineAdapter:new()a._list_adapter:regUI(e,HeroLegendRaffleScanCell,110,HeroLegendRaffleScanTitleCell,30,
15,6,5,125)a.tabButtonList:setDefaultSelect(a.tabBtns[1])a:tabButtonHandler(1)end function sortFunc(a,b)local c=a local
d=b local e=tonumber(c["quality"])local f=tonumber(d["quality"])if e>f then return true elseif e<f then return false
else if tonumber(a.id)<tonumber(b.id)then return true else return false end end end function initListData(a,b)local c=g.databaseManager.heroLegendRaffleReader:getRowById(
1)["illustrated_handbook_"..b]if not c then return end local d={}for e,f in pairs(c)do local h=f if h then local i=g.itemFactory:getRecord(
h)local j={}j.id=h j.quality=i.quality table.insert(d,j)end end table.sort(d,a.sortFunc)local k={}local l=nil for m,n in
ipairs(d)do local o=tonumber(n["quality"]or 0)if o>0 then if not l or l~=o then local p=ListViewTitleDto:new()p:setData(
o)table.insert(k,p)end table.insert(k,n)l=o end end a._list_datas[b]=k end function tabButtonHandler(a,b)if not a._list_datas[
b]then a:initListData(b)end a._list_adapter:resetData(a._list_datas[b])end _B(_M,"createEventTable",533)function getName(
a)return g.panelNameConst.heroLegendRaffleScanPanel end end)_R(
"game/modules/heroLegend/raffle/HeroLegendRaffleScanTitleCell",function(...)module(...,_SU
"listViewAdapter.listViewWithTitleLineAdapter.BaseListViewTitleCell",_PS)_data=nil _label=nil _B(_M,"dispose",1633)
function ctor(a)super.ctor(a)a._panel=g.baseJsonUI:new("UI_heroLegend_preview_cell")a:addChild(a._panel)a._label=a._panel:getUIByName(
"Label_quality")end _B(_M,"setData",1849)function updateCell(a)if a._data then local b=a._data:getData()or 1 local c=
lang("quality_"..b)..lang("translate_1315")a._label:setText(c)local d=ccc3(g.qualityColourConst.getColourByQualityId(b))
a._label:setColor(d)end end end)_R("game/modules/heroLegend/raffle/HeroLegendRaffleSuccessPanel",function(...)module(...,
_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"UIEffectUtil=require
"ui.UIEffectUtil"FrameRate=60 heroLegendRaffleData=g.mainData.heroLegendRaffleData ICON_VISIBLE_FRAME={63,76,89,103,119}
QUALITY_TO_ARM_ID={}QUALITY_TO_ARM_ID[4]=3 QUALITY_TO_ARM_ID[5]=2 QUALITY_TO_ARM_ID[6]=1 _B(_M,"addNoter",2,
"removeNoter",2,"loadRes",2,"removeRes",2)function ctor(a,b,c)super.ctor(a,b)if type(c)~="table"then if a.abortCtor then
a:abortCtor()else a._closedDuringCtor=true end return end a.itemIcons={}a.times=c.times a.ret=c.ret a.parent=c.parent g.assetManager:addSpriteFrame
"jsonUI/uiSourcePkg/recuit"a:dataReady()end function dataReady(a)a:loadRes()a:initLayout()a:addNoter()a:setDataToUI()a:playOpenAction()
end function initLayout(a)a.panel=g.baseJsonUI:new"UI_heroLegend_acquire"a:addWidget(a.panel)a.multiBuyBtn=a.panel:getUIByName
"Button_multiBuy"a.singleBuyBtn=a.panel:getUIByName"Button_singleBuy"a.free1Lab=a.panel:getUIByName"Label_free1"a.price1Lab
=a.panel:getUIByName"Label_price1"a.price2Lab=a.panel:getUIByName"Label_price2"a.luckyNowPnl=a.panel:getUIByName
"Panel_luckyNow"a.luckyRestPnl=a.panel:getUIByName"Panel_luckyRest"a.restTimes=a.panel:getUIByName"Label_luckyRestTimes"
a.progressImg=a.panel:getUIByName"Image_luckProgress"a.progressBar=a.panel:getUIByName"ProgressBar_luckProgress"a.progressLab
=a.panel:getUIByName"Label_luckProgress"a.rewardDesLab=a.panel:getUIByName"Label_rewardDes"a.armUpPnl=a.panel:getUIByName
"Panel_armUp"a.iconPnl=a.panel:getUIByName"Panel_icon"a.interactivePnl=a.panel:getUIByName"Panel_interactive"a.multiBuyBtn:enableTitleStroke(
ccc3(0x82,0x3d,0x0f),1,true)a.singleBuyBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)g.util.addLabelStroke(a.panel:getUIByName
"Label_word3",ccc3(0x00,0x00,0x00))g.util.addLabelStroke(a.restTimes,ccc3(0x00,0x00,0x00))g.util.addLabelStroke(a.panel:getUIByName
"Label_word4",ccc3(0x00,0x00,0x00))g.util.addLabelStroke(a.panel:getUIByName"Label_pinzhi",ccc3(0x00,0x00,0x00))g.util.addLabelStroke(
a.panel:getUIByName"Label_word5",ccc3(0x00,0x00,0x00))g.util.addLabelStroke(a.panel:getUIByName"Label_luckName",ccc3(
0x00,0x00,0x00))g.util.addLabelStroke(a.progressLab,ccc3(0x00,0x00,0x00))local b=g.databaseManager.heroLegendRaffleReader:getRowById(
1)a.price2Lab:setText(b.multi_raffle_item)a.price1Lab:setText(b.raffle_item)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(
a:createTabSound())end function setDataToUI(a)a:refreshOtherReward()a:refreshPrice()a:refreshLuckyNum()a:refreshIdx()end
function refreshOtherReward(a)local b=g.databaseManager.heroLegendRaffleReader:getRowById(1)local c if a.times==1 then c
=b.copper_one else c=b.copper_ten end a.rewardDesLab:setText(string.format(lang"translate_1327",c[1][3]))end function
playOpenAction(a)local b=a:parseItemsData()a:createItems(b)a.interactivePnl:setVisible(true)a.multiBuyBtn:setTouchEnabled(
true)a.singleBuyBtn:setTouchEnabled(true)a:setOutSideClose(true,nil,true)if true then return end end function
clearItemIcons(a)for b,c in ipairs(a.itemIcons)do c:removeFromParentAndCleanup(true)end a.itemIcons={}end function
playNormalAction(a)local b=a:parseItemsData()a:createItems(b)a.multiBuyBtn:setTouchEnabled(true)a.singleBuyBtn:setTouchEnabled(
true)a:setOutSideClose(true,nil,true)if true then return end end function parseItemsData(a)local b={}for c,d in ipairs(a.ret.reward)
do table.insert(b,g.util:parseDropsToTable(d)[1])end return b end function createItems(a,b)local c={}if#b==1 then c={0}
else c={-320,-160,0,160,320}end for d,e in ipairs(b)do local f=Layout:create()local h=g.itemFactory:getRecord(e[2])local
i=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,e[2],e[3],g.priceTypeConst.TYPE_5,false,g.priceTypeConst.TIPS_TYPE_CLICK,
false,true,false,g.soundConst.SOUND_CHAT_SEND_BTN)i:setPosition(ccp(-50,-50))f:addChild(i)f:setPosition(ccp(c[d],0))a.iconPnl:addChild(
f)table.insert(a.itemIcons,f)end end function refreshPrice(a)local b=g.databaseManager.heroLegendRaffleReader:getRowById(
1)if heroLegendRaffleData.free_num>0 then a.free1Lab:setVisible(true)a.price1Lab:setVisible(false)else a.free1Lab:setVisible(
false)a.price1Lab:setVisible(true)local c=g.timeManager:getServerTime()local d=g.timeUtil:getToday0AmTimeStamp(c)+24*
3600-c end end function refreshLuckyNum(a)local b=g.databaseManager.heroLegendRaffleReader:getRowById(1)local c=b.luck_top
local d=heroLegendRaffleData.lucky_num a.progressBar:setPercent(d/c*100)a.progressLab:setText(d.."/"..c)end function
refreshIdx(a)if heroLegendRaffleData.idx==0 then a.luckyNowPnl:setVisible(true)a.luckyRestPnl:setVisible(false)else a.luckyNowPnl:setVisible(
false)a.luckyRestPnl:setVisible(true)a.restTimes:setText(heroLegendRaffleData.idx)end end function raffleHandler(a,b)
local c=0 if b==1 then c=1 else c=g.databaseManager.heroLegendRaffleReader:getRowById(1).multi_raffle_number end local d
=function(b)a.times=c a.ret=b a:setDataToUI()a:clearItemIcons()a:playNormalAction()end heroLegendRaffleData:raffle(c,d)
end _B(_M,"dailyRefresh",2)function createEventTable(a)local b={}b.Button_singleBuy=function()a:raffleHandler(1)end b.Button_multiBuy
=function()a:raffleHandler(2)end return b end function createTabSound(a)local b={}b.Button_singleBuy=g.soundConst.SOUND_UI_NORMAL_CLICK
b.Button_multiBuy=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function dispose(a)AudioEngine.playEffectByID(458)a:removeNoter()
a:removeRes()a.parent:setDataToUI()super.dispose(a)end function getName(a)return g.panelNameConst.heroLegendRaffleSuccessPanel
end end)
