local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/discover/DiscoverBoxRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
DropItemCell=_RM"copy.common.DropItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
DiscoverAttackProxy=_RM"discover.attack.DiscoverAttackProxy"
_proxy=nil
_discover_id=nil
function dispose(a)
a._proxy=nil
a._discover_id=nil
a:removeNoter()
super.dispose(a)
end
_B(_M,"removeNoter",855)
function addNoter(a)
regNotification(g.noteConst.NOTE_DISCOVER_FIRST_REWARD,a.getRewardNoter,a)
end
function ctor(a,b,c)
super.ctor(a)
a._proxy=DiscoverAttackProxy:ins()
a._discover_id=c
a:initLayout()
a:setOutSideClose(true)
a:addNoter()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_cuplicateBoxReward")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTab())
a._panel:addTouchBeginSoundMap(a:createTabSound())
local b=a._panel:getUIByName("Label_title")
b:setText(lang("discover_first_pass_reward"))
a._btn_reward=a._panel:getUIByName("Button_confirm")
a._btn_reward:enableTitleStroke(ccc3(0,0,0),1,true)
local c=a._panel:getUIByName("ListView_item")
a._listViewWithBaseCellAdapter=ListViewWithBaseCellAdapter:new()
local d=g.databaseManager.discoverChooseReader:getChooseDisoverByID(a._discover_id)
local e=d["pass_reward_scan"]
local f=20
local h=#e
local i=ccp(c:getPosition())
if h>3 then
a._giftview:setPosition(i)
else
f=30
local j=CCSize(100,100)
local k=i.x
local l=c:getContentSize().width
local m=j.width*h+f*(h-1)
k=k+(l-m)*0.5
c:setPositionX(k)
end
a._listViewWithBaseCellAdapter:regUI(c,DropItemCell,100,f)
a._listViewWithBaseCellAdapter:resetData(e)
local n=a._proxy:getEnemyInfo()
local o=d["name"]
local p=g.mainData.discoverData:getCanGetRewardById(a._discover_id)
local q=g.mainData.discoverData:getIsPassById(a._discover_id)
local r=a._panel:getUIByName("Label_information")
local s=a._panel:getUIByName("Label_num")
local t=a._panel:getUIByName("Label_information2")
r:setText(lang("discover_pass_copy"))
s:setText(o)
t:setText(lang("can_get_reward"))
g.util.addLabelStroke(r)
g.util.addLabelStroke(s)
g.util.addLabelStroke(t)
local u=n["have_first_reward"]
if u and u>0 then
a._btn_reward:setTitleText(lang("have_get_reward"))
a._btn_reward:setTouchEnabled(false)
g.util:shader(a._btn_reward,1)
s:setColor(ccc3(0,255,0))
elseif q and p then
a._btn_reward:setTitleText(lang("get_reward"))
a._btn_reward:setTouchEnabled(true)
g.util:shader(a._btn_reward,0)
s:setColor(ccc3(0,255,0))
else
a._btn_reward:setTitleText(lang("get_reward"))
a._btn_reward:setTouchEnabled(false)
g.util:shader(a._btn_reward,1)
s:setColor(ccc3(255,0,0))
end
r:setAnchorPoint(ccp(1,0.5))
s:setAnchorPoint(ccp(0.5,0.5))
t:setAnchorPoint(ccp(0,0.5))
local v,w=s:getPosition()
local x=s:getContentSize()
r:setPosition(ccp(v-x.width*0.5,w))
t:setPosition(ccp(v+x.width*0.5,w))
end
_B(_M,"clickOutSideHandler",143)
function getRewardNoter(a,b)a:clickOutSideHandler()end
function getReward(a)a._proxy:onGetFirstReward(a._discover_id)end
_B(_M,"createEventTab",2616,"createTabSound",1933)
function getName(a)return g.panelNameConst.discoverBoxRewardPanel end end)
_R("game/modules/discover/DiscoverChooseBgItem",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a)super.ctor(a)a._img_road=ImageView:create()a._img_road:setAnchorPoint(ccp(0,.5))a._img_road:setPositionY(384)a:addChild(a._img_road)end
function setData(a,b,c)super.setData(a,b,c)local d=c%5 if d==0 then d=5 end a._img_road:loadTexture(string.format("%sexplore_building/explore_bg_%d.jpg",g.resPathConst.GameImage,d))end end)
_R("game/modules/discover/DiscoverChooseChapterItem",function(...) module(...,_SU"BaseListViewCell",_PS)
DiscoverProxy=_RM"discover.DiscoverProxy"
CCP_MAP={ccp(170,182),ccp(184,333),ccp(187,183),ccp(192,297),ccp(170,153)}
_discover_id=nil
_is_finished=nil
_copy_id=nil
_proxy=nil
_index=nil
_jiban_items=nil
_have_jiban=nil
function dispose(a)
a._discover_id=nil
a._is_finished=nil
a._copy_id=nil
a._proxy=nil
a._jiban_items=nil
a._have_jiban=nil
a:removeRes()
a:removeNoter()
a:removeBindable()
super.dispose(a)
end
_B(_M,"removeNoter",855)
function removeBindable(a)g.mainData.discoverData:unbindSetter("_schedule_change",a)end
function addNoter(a)
regNotification(g.noteConst.NOTE_DISCOVER_FIRST_REWARD,a.updateRedState,a)
end
function addBindable(a)
g.mainData.discoverData:bindSetter("_schedule_change",a.updateScheduleInfo,a)
end
function removeRes(a)g.assetManager:removeRes("copy/fubenjian")end
function loadRes(a)g.assetManager:loadRes("copy/fubenjian")end
function ctor(a)
super.ctor(a)
a._proxy=DiscoverProxy:ins()
a:loadRes()
a:initLayout()
a:addNoter()
a:addBindable()
end
function initLayout(a)
a._container=Layout:create()
a:addChild(a._container)
a._panel=g.baseJsonUI:new("UI_explore_mapItem")
a._container:addChild(a._panel)
a:setSize(a._panel:getSize())
a._panel:addEvent(a:createTabEvent())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_chapter=a._panel:getUIByName("Label_chapter")
a._img_name=a._panel:getUIByName("Image_titleBg")
a._img_chapter=a._panel:getUIByName("Image_chapter")
a._img_chapter_name=a._panel:getUIByName("Image_copy_name")
a._btn_city=a._panel:getUIByName("Button_city")
local b=a._panel:getUIByName("Label_noOpen")
b:setText(lang("discover_not_open"))
a._img_on_open=a._panel:getUIByName("Image_noOpen")
a._img_red=a._panel:getUIByName("Image_redPoint")
a._img_red:setVisible(false)
a._img_pass=a._panel:getUIByName("Image_pass")
a._img_pass:setVisible(false)
a._lb_schedule_name=a._panel:getUIByName("Label_jindu")
a._lb_schedule_name:setText(lang("progress"))
a._lb_schedule=a._panel:getUIByName("Label_huihe")
a._img_jiban=a._panel:getUIByName("Image_jiban")
a._img_jiban:setVisible(false)
a._img_box_tip=a._panel:getUIByName("Image_box")
a._img_box_tip:setVisible(false)
end
function setData(a,b,c)
super.setData(a,b,c)
local d=tonumber(b:getData().id)
a._discover_id=d
a._index=c
a._have_jiban=false
a:updateLayout()
a:updateJiBanLayer()
a:updateRedState()
a:updateScheduleInfo()
end
function updateLayout(a)
if not a._discover_id then
return
end
local b=a._index%(#CCP_MAP)
if b==0 then b=#CCP_MAP end
a._container:setPosition(CCP_MAP[b])
local c=g.databaseManager.discoverChooseReader:getChooseDisoverByID(a._discover_id)
local d=c["name"]
local e=c["path"]
local f=c["coordinate"]
local h=string.format("%scopy_word/%s.png",g.resPathConst.PublicSource,c["name_image"])
a._img_chapter_name:loadTexture(h)
local i=string.format("%s%s.png",g.resPathConst.GameImage,e)
a._btn_city:loadTextureNormal(i)
a._lb_chapter:setText(c["chapter"])
a._is_finished=a._proxy:checkCanAttackById(a._discover_id)
a._copy_id=c["copy_id"]
if a._is_finished then
g.util:shader(a._panel,0,true)
a._img_on_open:setVisible(false)
else
g.util:shader(a._panel,1,true)
a._img_on_open:setVisible(true)
end
local j=g.mainData.discoverData:getIsPassById(a._discover_id)
if j and a._is_finished then
a._img_pass:setVisible(true)
else
a._img_pass:setVisible(false)
end
local k=a._btn_city:getSize()
a._img_red:setPosition(ccp(k.width*0.5*0.3,k.height*0.4))
local l=a._img_box_tip:getSize()
local m=ccp(k.width*0.3+l.width*0.5,
a._btn_city:getPositionY()+k.height*0.4+l.height*0.5)
a._img_box_tip:setPosition(m)
local n=a._img_jiban:getSize()
local o=ccp(k.width*0.3+n.width*0.5*0.5,
a._btn_city:getPositionY()+k.height*0.4+n.height*0.5)
a._img_jiban:setPosition(o)
end
_B(_M,"removeJiBanItems",3922)
function updateJiBanLayer(a)
a:removeJiBanItems()
if not a._is_finished then
a._img_jiban:setVisible(false)
return
end
a._jiban_items={}
local b=g.databaseManager.discoverChooseReader:getChooseDisoverByID(a._discover_id)
local c=b["reward_scan"]
local d={}
local e=0
for f,h in pairs(c)do
local i=h[1]
local j=h[2]
if i==g.priceTypeConst.ITEM then
if g.mainData.heroFormationData:isUnionNeedArm(j)then
table.insert(d,h)
e=e+1
end
end
end
local k=a._img_jiban:getSize()
local l=CCSize(60,60)
local m=0
local n=-l.height*0.5+5
if e>1 then
m=-k.width*0.5+5
else
m=-l.width*0.5
end
for o,p in pairs(d)do
local q=g.priceIconFactory:createIconByTable(p,g.priceTypeConst.TYPE_3,
false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
q:setPosition(ccp(m,n))
a._img_jiban:addChild(q)
local r=ImageView:create()
r:loadTexture("gameImage/icon/shop/shop_tips5.png")
r:setPosition(ccp(0,l.height))
q:addChild(r)
table.insert(a._jiban_items,q)
m=m+l.width+20
end
if e>0 then
a._have_jiban=true
end
a._img_jiban:setVisible(a._have_jiban)
end
function updateRedState(a)
local b=g.mainData.discoverData:getCanGetRewardById(a._discover_id)
a._img_box_tip:setVisible(b)
a._img_box_tip:stopAllActions()
if b and a._is_finished then
a:playBoxRewardTip()
a._img_jiban:setVisible(false)
else
if a._is_finished then
a._img_jiban:setVisible(a._have_jiban)
end
end
a:updateAttackArmature()
end
function updateScheduleInfo(a)
local b=g.mainData.discoverData:getScheduleInfoById(a._discover_id)
local c=""
if b then
local d=b["kill_num"]
local e=b["max_num"]
c=string.format("%d/%d",d+1,e)
else
local f=g.mainData.discoverData:getMaxMonsterNumById(a._discover_id)
local h=1
c=string.format("%d/%d",h,f)
end
a._lb_schedule:setText(c)
end
_B(_M,"playBoxRewardTip",6444)
function updateAttackArmature(a)
if a._attack_armature then
a._attack_armature:removeFromParentAndCleanup(true)
a._attack_armature=nil
end
local b=false
if a._is_finished then
local c=g.databaseManager.discoverChooseReader:getChooseDisoverByID(a._discover_id)
local d=c["next_id"]
if d then
local e=a._proxy:checkCanAttackById(d)
if not e then
b=true
end
else
b=true
end
end
if b then
a._attack_armature=a:createAttackArmature()
a._attack_armature:setPosition(ccp(0,215))
a._panel:addNode(a._attack_armature)
end
end
_B(_M,"createAttackArmature",4932)
function cityCallBack(a)
if a._is_finished then
a._proxy:setDiscoverId(a._discover_id)
g.moduleManager.open(g.panelNameConst.discoverEnterAttackPanel,a._discover_id)
else
a._proxy:checkCanAttackById(a._discover_id,true)
end
end
function createTabEvent(a)
local b={}
b["Button_city"]=function(...)
if a._guideCb then
local b=a._guideCb
a._guideCb=nil
b()
end
a:cityCallBack()
end
return b
end
function createTabSound(a)
local b={}
b["Button_city"]=g.soundConst.SOUND_CLICK_BUILD
return b
end
_B(_M,"createInstance",239)
function getGuideBtn(a)return a._btn_city end
_B(_M,"regClickGuideCb",555) end)
_R("game/modules/discover/DiscoverChooseRoadItem",function(...) module(...,_SU"BaseListViewCell",_PS)
DiscoverProxy=_RM"discover.DiscoverProxy"
CCP_MAP={ccp(170+75,182+20),ccp(184+70,333-30),ccp(187+75,183+51),ccp(192+75,297-70),ccp(170+55,153+10)}
_discover_id=nil
_proxy=nil
_index=nil
_data=nil
function dispose(a)
a._discover_id=nil
a._proxy=nil
a._index=nil
a._data=nil
super.dispose(a)
end
function ctor(a)
super.ctor(a)
a._proxy=DiscoverProxy:ins()
a._img_road=ImageView:create()
a._img_road:setAnchorPoint(ccp(0,0))
a:addChild(a._img_road)
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b:getData()
local d=tonumber(a._data.id)
a._discover_id=d
a._index=c
a:updateLayout()
end
function updateLayout(a)
local b=a._index%5
if b==0 then b=5 end
a._img_road:loadTexture(string.format("%scopyRoad/road_%d.png",g.resPathConst.GameImage,b))
a._img_road:setPosition(CCP_MAP[b])
a._isLast=a._data.isLast
a._img_road:setVisible(not a._isLast)
local c=g.databaseManager.discoverChooseReader:getChooseDisoverByID(a._discover_id)
local d=c["next_id"]
if not a._isLast then
local e=a._proxy:checkCanAttackById(d)
if not e then
g.util:shader(a._img_road,1,true)
end
end
end end)
_R("game/modules/discover/DiscoverChooseSprite",function(...) module(...,_SU"BaseUI",_PS)DiscoverProxy=_RM"discover.DiscoverProxy"DiscoverChooseChapterItem=_RM"discover.DiscoverChooseChapterItem"DiscoverChooseBgItem=_RM"discover.DiscoverChooseBgItem"DiscoverChooseRoadItem=_RM"discover.DiscoverChooseRoadItem"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"ListViewUnfixedWidthDto=_RS"ListViewUnfixedWidthDto"_proxy=nil
function dispose(a)a._proxy=nil if a._list_bg_adapter then a._list_bg_adapter:dispose()end if a._list_line_adapter then a._list_line_adapter:dispose()end if a._list_item_adapter then a._list_item_adapter:dispose()end a._list_bg_adapter=nil a._list_line_adapter=nil a._list_item_adapter=nil super.dispose(a)end
function ctor(a)super.ctor(a)a._proxy=DiscoverProxy:ins()a:initLayout()end
function initLayout(a)a._layout=g.baseJsonUI:new"UI_explore_map_bg"a:addChild(a._layout)local b=a._layout:getUIByName"ListView_bg"local c=a._layout:getUIByName"ListView_line"local d=a._layout:getUIByName"ListView_item"if g.layerManager.is_need_selfAdaptation_bg then local e=g.config.designSize local f=e.width*g.layerManager.selfAdaptation_scaleX local h=b:getSize()b:setSize(CCSize(f,h.height))b:setPositionX((e.width-f)/2)local i=c:getSize()c:setSize(CCSize(f,i.height))c:setPositionX((e.width-f)/2)local j=d:getSize()d:setSize(CCSize(f,j.height))d:setPositionX((e.width-f)/2)end a._list_bg_adapter=ListViewWithBaseCellAdapter:new()a._list_bg_adapter:regUI(b,DiscoverChooseBgItem,341)a._list_line_adapter=ListViewWithBaseCellAdapter:new()a._list_line_adapter:regUI(c,DiscoverChooseRoadItem,341)a._list_item_adapter=ListViewWithBaseCellAdapter:new()a._list_item_adapter:regUI(d,DiscoverChooseChapterItem,341)a._list_item_adapter:regScorllViewEventCb(a.scrollHandler,a)end
function scrollHandler(a)local b=a._list_item_adapter:getCurrentScrollPercent()if b and tonumber(b)>=0 then a._list_bg_adapter:jumpToPercent(b)a._list_line_adapter:jumpToPercent(b)end end
function updateLayout(a)local b=a._proxy:getCanDiscoverId()local c={}local d={}local e=#b local f=1 for g,h in ipairs(b)do local i=ListViewUnfixedWidthDto:new()i:setData{id=h,isLast=(g==e)}c[g]=i table.insert(d,g)local j=a._proxy:checkCanAttackById(h)if j then f=g end end local k=a._proxy:getDiscoverId()if k then for l,m in ipairs(b)do if m==k and a._proxy:checkCanAttackById(m)then f=l break end end elseif b[f]then a._proxy:setDiscoverId(b[f])end if e<4 then for n=e+1,4 do table.insert(d,n)end end a._list_bg_adapter:resetData(d)a._list_line_adapter:resetData(c)a._list_item_adapter:resetData(c)a._list_bg_adapter:selectedIndex(f)a._list_line_adapter:selectedIndex(f)a._list_item_adapter:selectedIndex(f)end
_B(_M,"createInstance",239)
function setMoveEnabled(a,b)a._list_item_adapter:setTouchMovedEnabled(b)end
function getGuideItemBySubFlag(a,b)if b==2 then a:setMoveEnabled(false)return a._list_item_adapter:getCellByIndex(1)end end end)
_R("game/modules/discover/DiscoverEnterAttackPanel",function(...) module(...,_SU"BasePanel",_PS)DropItemCell=_RM"copy.common.DropItemCell"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"DiscoverAttackProxy=_RM"discover.attack.DiscoverAttackProxy"DiscoverProxy=_RM"discover.DiscoverProxy"_discover_id=nil _is_finished=nil _proxy=nil _attack_proxy=nil _copy_id=nil
function dispose(a)a:unregGuide()a._discover_id=nil a._is_finished=nil a._proxy=nil a._attack_proxy=nil if a._list_adapter then a._list_adapter:dispose()end a._list_adapter=nil a._copy_id=nil a:removeNoter()super.dispose(a)end
_B(_M,"removeNoter",855)
function ctor(a,b,c)super.ctor(a,b,c)a._discover_id=c a._proxy=DiscoverProxy:ins()a._attack_proxy=DiscoverAttackProxy:ins()a._attack_proxy:setDiscoverId(a._discover_id)local d=a._attack_proxy:getEnemyInfo()if not d then a._attack_proxy:checkDataAvialable(function(...)a:dataReady()end)else a:dataReady()end end
function addNoter(a)regNotification(g.noteConst.NOTE_DISCOVER_FIRST_REWARD,a.updateRewardBox,a)end
function dataReady(a)a:initLayout()a:updateRewardBox()a:addNoter()a:regGuide()end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_explore_enter"a:addWidget(a._panel)a._panel:addEvent(a:createTabEvent())a._panel:addTouchBeginSoundMap(a:createTabSound())local b=g.databaseManager.discoverChooseReader:getChooseDisoverByID(a._discover_id)local c=string.format("%scopy_word/%s.png",g.resPathConst.PublicSource,b.name_image)local d=a._panel:getUIByName"Image_copy_name"d:loadTexture(c)local e=a._panel:getUIByName"Label_name"e:setText(lang"discover_scan")local f=a._panel:getUIByName"Label_jindu"f:setText(lang"progress")a._is_finished=a._proxy:checkCanAttackById(a._discover_id)local h=b.copy_id a._copy_id=h local i=""local j=" "local k=" "if h then local l=g.databaseManager.copyChapterReader:getCopyChapterInfoById(a._copy_id)k=l.name i=lang"discover_pass_copy"j=lang"discover_can_enter"end local m=a._panel:getUIByName"Label_word1"m:setText(i)local n=a._panel:getUIByName"Label_word2"n:setText(j)local o=a._panel:getUIByName"Label_condition"o:setText(k)g.util.addLabelStroke(m)g.util.addLabelStroke(n)g.util.addLabelStroke(o)m:setAnchorPoint(ccp(1,.5))o:setAnchorPoint(ccp(.5,.5))n:setAnchorPoint(ccp(0,.5))local p,q=o:getPosition()local r=o:getContentSize()m:setPosition(ccp(p-r.width*.5,q))n:setPosition(ccp(p+r.width*.5,q))local s=a._panel:getUIByName"Label_progress"g.util.addLabelStroke(s)local t=a._panel:getUIByName"ProgressBar_19"local u=a._attack_proxy:getEnemyInfo()local v=u.kill_num local w=a._attack_proxy:getMonsterNumber()local x=string.format("%d/%d",v+1,w)s:setText(x)local y=v*100/w t:setPercent(y)a._btn_enter=a._panel:getUIByName"Button_enter"a._btn_enter:setTitleText(lang"discover_enter")a._btn_enter:enableTitleStroke(ccc3(0,0,0),1,true)a._list_view=a._panel:getUIByName"ListView_4"a._list_adapter=ListViewWithBaseCellAdapter:new()a._list_adapter:regUI(a._list_view,DropItemCell,130,10,4,150,12)local z=b.reward_scan a._list_adapter:resetData(z)a._img_box=a._panel:getUIByName"Image_shouling"a._img_box_red=a._panel:getUIByName"Image_redPoint"end
function updateRewardBox(a)local b=a._attack_proxy:getEnemyInfo()local c=g.mainData.discoverData:getIsPassById(a._discover_id)local d=g.mainData.discoverData:getCanGetRewardById(a._discover_id)local e=b.have_first_reward local f="public_box_3_close.png"local h=false if e and e>0 then f="public_box_3_open.png"elseif c and d then f="public_box_3_full.png"h=true else f="public_box_3_close.png"end local i=string.format("%s%s",g.resPathConst.PublicSourceBox,f)a._img_box:loadTexture(i)a._img_box_red:setVisible(h)end
function enterCallBack(a)if a._is_finished then a._proxy:setDiscoverId(a._discover_id)a._attack_proxy:setDiscoverId(a._discover_id)g.moduleManager.open(g.sceneNameConst.discoverAttackScene,a._discover_id,true)a:close()else a._proxy:checkCanAttackById(a._discover_id)end end
function boxHandler(a)g.moduleManager.open(g.panelNameConst.discoverBoxRewardPanel,a._discover_id)end
_B(_M,"closeHandler",143)
function createTabEvent(a)local b={}b.Button_enter=function(...)a:nextGuide()a:enterCallBack()end b.Image_shouling=function(...)a:boxHandler()end b.Button_back=function(...)a:closeHandler()end return b end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_enter=g.soundConst.SOUND_UI_NORMAL_CLICK b.Image_shouling=g.soundConst.SOUND_UI_DIANJIBAOXIANG return b end
function getName(a)return g.panelNameConst.discoverEnterAttackPanel end
function getGuideName(a)return"DiscoverEnterAttackPanel"end
_B(_M,"unregGuide",635,"nextGuide",833,"regGuide",634)
function guideProcess(a,b)a._guideDto=b if b.subFlag==2 then local c=a._btn_enter a:_guideLogic(c)end end
_B(_M,"_guideLogic",7382,"guideClear",108) end)
_R("game/modules/discover/DiscoverProxy",function(...) module(...,_SC"BaseProxy",_PS)FightProxy=require"game.battle.fight.FightProxy":ins()_ins=nil Can_Add_Not_Finish=1 _scroll_percent=nil _discover_id=nil
_B(_M,"ins",951,"ctor",223,"_moduleRequestMethodName",2,"_moduleRequestArgs",37)
function essentialData(a)return{g.mainData.openSwitchData,g.mainData.copyData}end
_B(_M,"parseData",36)
function getCanDiscoverId(a)local b=g.databaseManager.discoverChooseReader:getAllCanChooseDiscover()local c={}if not b then return c end local d=0 local e=1 local f=b[e]while d<a.Can_Add_Not_Finish and f do local h=g.databaseManager.discoverChooseReader:getChooseDisoverByID(f)local i=a:checkCanAttackById(f)if i then table.insert(c,f)else table.insert(c,f)d=d+1 end f=h.next_id end return c end
function checkCanAttackById(a,b,c)if not b then return end local d=g.databaseManager.discoverChooseReader:getChooseDisoverByID(b)local e=d.copy_id local f=d.discover_id local h=false if e then h=g.mainData.copyData:checkCopyChapterIsFinished(e)else h=true end if not h and c then local i=g.databaseManager.copyChapterReader:getCopyChapterInfoById(e)local j=i.name local k=string.format("%s%s",lang"discover_pass_tip",j)g.alertSuspend:showAlert(k)return end local l=false if not f then l=true else l=g.mainData.discoverData:getIsPassById(f)if not l and c then local m=g.databaseManager.discoverChooseReader:getChooseDisoverByID(f)local n=m.name local o=string.format("%s%s",lang"discover_pass_tip",n)g.alertSuspend:showAlert(o)return end end return h and l end
function setScrollViewPercent(a,b)a._scroll_percent=b end
function getScrollViewPercent(a)return a._scroll_percent end
function setDiscoverId(a,b)a._discover_id=b end
function getDiscoverId(a)return a._discover_id end
function getEliteData(a)local b={}for c,d in pairs(g.mainData.discoverData.eliteData)do if not(d==-1)then table.insert(b,d)end end return b end
function getEliteCurrentData(a)local b=a:getEliteCurrent()local c=g.mainData.discoverData.eliteData return c[b]end
function getSelectEliteData(a)return g.mainData.discoverData.eliteData[a.index]end
function getEliteCurrent(a)return g.mainData.discoverData.elite_cur_layer end
function getEliteAttackTimes(a)return g.mainData.discoverData:getEliteAttackTimes()end
function getEliteMaxLayer(a)return g.mainData.discoverData.elite_max_layer+1 end
function getCanBuyTimes(a)return g.mainData.discoverData:getCanBuyTimes()end
function getCurrentBuyPrice(a,b)return a:getPriceByTimes(g.mainData.discoverData.elite_buy_attack_num,b)end
function getPriceByTimes(a,b,c)local d=g.databaseManager.discoverConfigReader:getEliteTimesPrice()local e=a:getCurrentTowerGold(b,d,c)return e end
_B(_M,"getCurrentTowerGold",5783)
function buyDiscoverTimes(a,b,c,d)g.network:sendMsg(a:buyDiscoverTimesMethodName(),function(d,e)a:onBuyDiscoverTimes(d,b,c)end,{b})end
function onBuyDiscoverTimes(a,b,c,d)if b=="ok"then g.spendManager:spendByInfo(g.priceTypeConst.GOLD,d)g.mainData.discoverData:addEliteAttackBuyTimes(c)sendNotification(g.noteConst.NOTE_DISCOVER_ELITE_ATTACK_TIMES_CHG)g.moduleManager.close(g.panelNameConst.discoverEliteQuickBuyPanel)g.tipsManager:showTextTips(lang"arenaCs_41")AudioEngine.playEffectByID(428)else g.tipsManager:showTextTips(lang"translate_893")end end
function buyDiscoverTimes_Assistant(a,b,c,d)g.network:sendMsg(a:buyDiscoverTimesMethodName(),function(e,f)a:onBuyDiscoverTimes_Assistant(e,b,c,d)end,{b})end
function onBuyDiscoverTimes_Assistant(a,b,c,d,e)if b=="ok"then sendNotification(g.noteConst.NOTE_GAME_ASSISTANT_RESET_COST_JF)g.spendManager:spendByInfo(g.priceTypeConst.GOLD,d)g.mainData.discoverData:addEliteAttackBuyTimes(c)sendNotification(g.noteConst.NOTE_DISCOVER_ELITE_ATTACK_TIMES_CHG)g.moduleManager.close(g.panelNameConst.discoverEliteQuickBuyPanel)g.tipsManager:showTextTips(lang"arenaCs_41")AudioEngine.playEffectByID(428)else g.tipsManager:showTextTips(lang"translate_893")end if e then e()end end
_B(_M,"eliteAttack",4712)
function onEliteAttack(a,b,c)local d=g.mainData.discoverData.eliteData[a.index]local e=g.databaseManager.copyReader:getCopyInfoById(d.dbItem.strongh_id)FightProxy:clearData()local f=e._fightInfo local h=true FightProxy:setFightBaseData{bgPic=e.pic,isShowBarrage=true,isJump=h,fightCondition=f.judge}b.isJump=h local i=require"game.modules.discover.attack.DiscoverAttackProxy":ins()if i:getSkipFightState()and type(b)=="table"then local j,k,l=i:_simulateBattleReportInPlace(b,e.pic,f.judge)if j and k and l and k.appraisal==50 then a:eliteAttackSuccess(function(b)if b=="ok"then local c=d.dbItem.reward a:eliteDiscoverStatusUpdate()pcall(function()g.rewardListInfoManager:showInfo(c)end)pcall(function()local a=g.moduleManager and g.moduleManager.moduleManagerController and g.moduleManager.moduleManagerController.panelManager local b=a and a.panelMap and a.panelMap[g.panelNameConst.discoverElitePanel]if b and b.panel and b.panel._update then b.panel:_update()end end)else g.alertSuspend:showAlert(string.format(lang"translate_1818",d.condition_str))end end,l)return end end g.battleManager:creatFight(g.fightConst.COPY_DISCOVER_ELITE,b)end
function eliteAttackMethodName(a)return"discover.attackEliteNPC"end
_B(_M,"eliteAttackSuccess",4810,"onEliteAttackSuccess",1530)
function eliteAttackResultMethodName(a)return"discover.passEliteNPC"end
function eliteDiscoverStatusUpdate(a)local b=a:getSelectEliteData()local c=b.dbItem.reward g.rewardManager:addRewardsByFixTb(c,false)if b.isPass==false then b:setPass()g.mainData.discoverData:eliteDiscoverUp()local d=a:getEliteNextData()if d and not(d==-1)then d:setCurrent()end end g.mainData.discoverData:addEliteAttackNum()g.mainData.discoverData:setEliteLayer(a.index)end
function getEliteNextData(a)local b=a:getEliteMaxLayer()local c=g.mainData.discoverData.eliteData return c[b]end
function buyAndSweepElite(a,b,c,d,e)a.tmpData={eliteData=b}if d==0 then a:initEliteSweep(c)else g.network:sendMsg(a:buyDiscoverTimesMethodName(),function(b,f)a:onSweepBuyDiscoverTimes(b,c,d,e)end,{d})end end
function buyDiscoverTimesMethodName(a)return"discover.buyEliteAttackNum"end
function onSweepBuyDiscoverTimes(a,b,c,d,e)if b=="ok"then g.spendManager:spendByInfo(g.priceTypeConst.GOLD,e)g.mainData.discoverData:addEliteAttackBuyTimes(d)sendNotification(g.noteConst.NOTE_DISCOVER_ELITE_ATTACK_TIMES_CHG)a:initEliteSweep(c)else g.tipsManager:showTextTips(lang"translate_893")end end
function initEliteSweep(a,b)g.moduleManager.close(g.panelNameConst.discoverEliteSweepChooseNumPanel)g.moduleManager.open(g.panelNameConst.discoverEliteSweepPanel)a.tmpData.allNum=b a.tmpData.index=1 a.tmpData.canEliteSweep=true a:eliteSweep(a)end
function eliteSweep(a)g.network:sendMsg("discover.sweepEliteNPC",function(b,c)a:onEliteSweep(b)end,{a.tmpData.eliteData.dbItem.id,1},true)end
function onEliteSweep(a,b)local c=a.tmpData if not c or not c.eliteData or b=="err"or b=="fail"or b==false then sendNotification(g.noteConst.NOTE_DISCOVER_ELITE_SWEEP_STATE,{type=3})return end local d={}local e=c.eliteData local f=e.dbItem.reward g.rewardManager:addRewardsByFixTb(f,false)g.mainData.discoverData:addEliteAttackNum()g.mainData.discoverData:setEliteLayer(e.dbItem.id)d.id=c.index d.type=1 d.reward=f sendNotification(g.noteConst.NOTE_DISCOVER_ELITE_SWEEP_STATE,d)sendNotification(g.noteConst.NOTE_DISCOVER_ELITE_ATTACK_TIMES_CHG)c.index=c.index+1 if not c.canEliteSweep or c.index>c.allNum then sendNotification(g.noteConst.NOTE_DISCOVER_ELITE_SWEEP_STATE,{type=3})else g.timerManager:addTimer(.02,nil,function()if not a.tmpData or not a.tmpData.canEliteSweep then sendNotification(g.noteConst.NOTE_DISCOVER_ELITE_SWEEP_STATE,{type=3})return end a:eliteSweep()end,1)end end
_B(_M,"stopSweep",1309) end)
_R("game/modules/discover/DiscoverScene",function(...) module(...,_SU"BaseScene",_PS)DiscoverProxy=_RM"discover.DiscoverProxy"ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"DiscoverChooseSprite=_RM"discover.DiscoverChooseSprite"CopyConsts=_RM"copy.CopyConsts"_proxy=nil _resourcesUI=nil
function dispose(a)a:unregGuide()a._proxy=nil a:removeAllSprite()a:removeNoter()super.dispose(a)end
function addNoter(a)if not hasNotification(g.noteConst.NOTE_DISCOVER_ELITE_RED_POINT,a)then regNotification(g.noteConst.NOTE_DISCOVER_ELITE_RED_POINT,a.checkRedPoint,a)end end
function removeNoter(a)if hasNotification(g.noteConst.NOTE_DISCOVER_ELITE_RED_POINT,a)then removeNotification(g.noteConst.NOTE_DISCOVER_ELITE_RED_POINT,a)end end
function ctor(a)super.ctor(a)a._proxy=DiscoverProxy:ins()a._proxy:checkDataAvialable(function(...)a:dataReady()end)end
function dataReady(a)g.stat.sendStat(g.pointConst.POINT_DISCOVER)a:initLayout()a:addNoter()a:sceneReady()a:initResouceUI()a:regGuide()a:checkRedPoint()end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_explore_map"a:addWidget(a._panel)a._panel:addTouchBeginSoundMap(a:createTabSound())a._panel:addEvent(a:createTabEvent())a.img_red=a._panel:getUIByName"Image_redPoint"a._panel_bg=a._panel:getUIByName"Panel_bg"a:initChooseSprite()end
_B(_M,"initResouceUI",2)
function enterShow(a)g.moduleManager.open(g.panelNameConst.copyEnterPanel,{kind=CopyConsts.COPY_KIND_DISCOVER})super.enterShow(a)end
function removeAllSprite(a)if a._choose_sprite then a._choose_sprite:dispose()a._choose_sprite:removeFromParentAndCleanup(true)end a._choose_sprite=nil end
function initChooseSprite(a)if not a._choose_sprite then a._choose_sprite=DiscoverChooseSprite:new()a._panel_bg:addChild(a._choose_sprite)end a._choose_sprite:updateLayout()end
function closeHandler(a)a._proxy:setScrollViewPercent(nil)g.moduleManager.backScene()end
function createTabEvent(a)local b={}b.Button_back=function(...)a:closeHandler()end b.Button_elite=function(...)a:elite_open()end return b end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_elite=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function checkRedPoint(a)a.img_red:setVisible(g.mainData.discoverData:checkEliteAttackTimes())end
function elite_open(a)if g.mainData.discoverData:isOpen()then g.moduleManager.open(g.panelNameConst.discoverElitePanel)else local b=g.databaseManager.discoverConfigReader:getEliteOpenLv()g.alertSuspend:showAlert(string.format(lang"translate_357",b))end end
function backScene(a)super.backScene(a)a:initChooseSprite()end
function getName(a)return g.sceneNameConst.discoverScene end
function getGuideName(a)return"DiscoverScene"end
_B(_M,"unregGuide",635,"nextGuide",833,"regGuide",634)
function guideProcess(a,b)a._guideDto=b if b.subFlag==2 then if g.mainData.userdata.energy<=0 then g.guideManager:jump(a._guideDto)return end g.guideUIManager:lockScreen(ccp(0,0),0,0)g.guideUIManager:setBlack(ccp(0,0),0,0)local c=CCDelayTime:create(1/60)local d=CCCallFunc:create(function()g.guideUIManager:hideBlack()g.guideUIManager:unlockScreen()local c=a._choose_sprite:getGuideItemBySubFlag(b.subFlag)c:regClickGuideCb(function()a._choose_sprite:setMoveEnabled(true)a:nextGuide()end)c=c:getGuideBtn()a:_guideLogic(c)end)a:runAction(CCSequence:createWithTwoActions(c,d))end end
_B(_M,"_guideLogic",7382,"guideClear",108) end)
_R("game/modules/discover/attack/DiscoverAttackProxy",function(...) module(...,_SC"BaseProxy",_PS)TemplateItem=_RS"item.TemplateItem"BagConsts=_RM"bag.BagConst.BagConsts"_ins=nil _discover_id=nil _enemy_info=nil _cost_items=nil _auto_discover_state=false _one_tap_kill_state=true _skip_fight_state=true _is_chaining_one_tap=false _in_flight_attacks=0 _pipeline_gen=0 _is_fighting_boss=false _add_exp=nil _add_tap_reward=nil
_B(_M,"ins",951,"ctor",223)
function _moduleRequestMethodName(a)return g.netConst.CS_DISCOVER_GETDISCOVER end
function _moduleRequestArgs(a)return{a._discover_id}end
function essentialData(a)return{g.mainData.bagData,g.mainData.aventureData,g.mainData.discoverData}end
function parseData(a,b)a._add_exp=0 a._add_tap_reward={}g.mainData.discoverData:setEnemyInfoById(a._discover_id,b)a._enemy_info=g.mainData.discoverData:getEnemyInfoById(a._discover_id)end
function setDiscoverId(a,b)if a._discover_id~=b then a._is_chaining_one_tap=false a._in_flight_attacks=0 a._pipeline_gen=(a._pipeline_gen or 0)+1 end a._discover_id=b end
function setAutoDiscoverState(a,b)a._auto_discover_state=(b==true)if not a._auto_discover_state and not a:getOneTapKillState()then a._is_chaining_one_tap=false a._in_flight_attacks=0 a._pipeline_gen=(a._pipeline_gen or 0)+1 end end
function getAutoDiscoverState(a)return a._auto_discover_state==true end
function setOneTapKillState(a,b)a._one_tap_kill_state=(b~=false)if not a._one_tap_kill_state and not a:getAutoDiscoverState()then a._is_chaining_one_tap=false a._in_flight_attacks=0 a._pipeline_gen=(a._pipeline_gen or 0)+1 end end
function getOneTapKillState(a)return a._one_tap_kill_state~=false end
function setSkipFightState(a,b)a._skip_fight_state=(b~=false)end
function getSkipFightState(a)return a._skip_fight_state~=false end
function isBusyAttacking(a)return a._is_chaining_one_tap==true or a._is_fighting_boss==true end
function getStepEnergy(a)if a._cached_step_energy then return a._cached_step_energy end local b=g.databaseManager.discoverConfigReader:getDiscoverConfig()local c=b and b.use_energy if type(c)=="table"then for d,e in pairs(c)do if type(e)=="table"and e[1]==g.priceTypeConst.ENERGY and tonumber(e[2])then a._cached_step_energy=tonumber(e[2])return a._cached_step_energy end end end a._cached_step_energy=1 return 1 end
function isRawQuickAttackUnlocked(a)local b=g.databaseManager.discoverConfigReader:getDiscoverConfig()if not b then return false end local c=tonumber(g.mainData.userdata.level)or 0 local d=tonumber(g.mainData.userdata.vip)or 0 local e=tonumber(b.quick_attack_lv)or 0 local f=tonumber(b.quick_attack_vip)or 0 return(c>=e or d>=f)end
function canServerSweepCurrentMonster(a)if a._server_sweep_unsupported or not a._discover_id then return false end if not g.mainData.discoverData:getIsPassById(a._discover_id)then return false end if not a:isRawQuickAttackUnlocked()then return false end local b=g.databaseManager.discoverConfigReader:getMinEnergy()if(tonumber(g.mainData.userdata:getEnergy())or 0)<b then return false end local c=a:getEnemyInfo()if not c or not c.monster_id then return false end local d=g.databaseManager.discoverEnemyReader:getDiscoverEnemyById(c.monster_id)if d and d.type==2 then return false end return true end
function setAddExp(a,b)a._add_exp=b end
function getAddExp(a)return a._add_exp end
function resetAddTapReward(a)a._add_tap_reward={}end
function getAddTapReward(a)return a._add_tap_reward end
function getEnemyInfo(a)return g.mainData.discoverData:getEnemyInfoById(a._discover_id)end
function getCurrentDialogByEnemyId(a,b)if true then return nil end end
function getMonsterNumber(a)local b=g.databaseManager.discoverChooseReader:getMonsterNumberById(a._discover_id)return b+1 end
function getMonsterBoss(a)return g.databaseManager.discoverChooseReader:getMonsteBossById(a._discover_id)end
function checkCanAutoDiscover(a)if not g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_TREASURE)then return true end local b=g.databaseManager.discoverConfigReader:getDiscoverConfig()local c=b.one_button_level local d=false local e=g.mainData.userdata.level if e>=c then d=true end local f=false local h=g.mainData.userdata.vip local i=g.databaseManager.vipReader:getExploreSweep(h)if i and 1==i then f=true end local j=false if not d and not f then local k=g.databaseManager.vipReader:getExploreSweepLv()local l=string.format(lang"discover_auto_attack_need",k,c)g.alertSuspend:showAlert(l)else j=g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_TREASURE)end return(d or f)and not j end
function checkCanDiscover(a,b)if not b then local c=g.databaseManager.discoverConfigReader:getDiscoverConfig()local d=c.use_energy local e=g.spendManager:checkIsEnoughByFixTb(d)if not e then local f=c.use_item_id g.moduleManager.open(g.panelNameConst.buyItemUsePanel,{id=f})return false end end local h=g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_TREASURE)if h then return end local i=g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_AWAKE)if i then return end local j=g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_ARM)if j then return end return true end
function onSendDiscover(a)a.curtime=a.curtime or CCDirector:getCurrentTime()local b=a:getEnemyInfo()if b and b.monster_id then local c=g.databaseManager.discoverEnemyReader:getDiscoverEnemyById(b.monster_id)if c and c.type==2 then a._is_chaining_one_tap=false a._in_flight_attacks=0 if a:getAutoDiscoverState()or a:getOneTapKillState()or a:getSkipFightState()then a:sendDiscoverBossFight(b.monster_id)return true end return false end end if not a:checkCanDiscover()then a._is_chaining_one_tap=false a._in_flight_attacks=0 return false end if a:getOneTapKillState()or a:getAutoDiscoverState()then if a._is_chaining_one_tap then return true end if a:canServerSweepCurrentMonster()then a._is_chaining_one_tap=true a._in_flight_attacks=1 g.network:sendMsg(g.netConst.CS_DISCOVER_SWEEP,function(b,c)a._in_flight_attacks=0 a._is_chaining_one_tap=false if type(b)=="table"and b.damage and not b.energy then a:sucessDiscover(b,false)return end if type(b)=="table"and b.energy then a:sucessDiscover(b,false)return end a._server_sweep_unsupported=true a:onSendDiscover()end,{a._discover_id},true)return true end a._is_chaining_one_tap=true a._in_flight_attacks=0 a._pipeline_gen=(a._pipeline_gen or 0)+1 local d=a._pipeline_gen local e=a:getStepEnergy()local function f()if a._pipeline_gen~=d or not a._is_chaining_one_tap then return end if not(a:getOneTapKillState()or a:getAutoDiscoverState())then a._is_chaining_one_tap=false a._in_flight_attacks=0 return end local b=a:getEnemyInfo()if not b or not b.monster_id then a._is_chaining_one_tap=false a._in_flight_attacks=0 return end local c=g.databaseManager.discoverEnemyReader:getDiscoverEnemyById(b.monster_id)if c and c.type==2 then a._is_chaining_one_tap=false a._in_flight_attacks=0 if a:getAutoDiscoverState()or a:getSkipFightState()then a:sendDiscoverBossFight(b.monster_id)end return end local h=tonumber(b.cur_hp)or 0 if h<=0 then a._is_chaining_one_tap=false a._in_flight_attacks=0 return end local i=(tonumber(g.mainData.userdata:getEnergy())or 0)-(a._in_flight_attacks*e)if i<e and a._in_flight_attacks<=0 then a._is_chaining_one_tap=false a:checkCanDiscover()return end if a._is_chaining_one_tap and a._pipeline_gen==d and a._in_flight_attacks<1 and i>=e then local j=a._discover_id a._in_flight_attacks=a._in_flight_attacks+1 g.network:sendMsg(g.netConst.CS_DISCOVER_ATTACK,function(b,c)a._in_flight_attacks=math.max((a._in_flight_attacks or 1)-1,0)if a._discover_id~=j then return end if type(b)~="table"or b.energy or not b.damage then a._is_chaining_one_tap=false a._in_flight_attacks=0 a._pipeline_gen=a._pipeline_gen+1 if type(b)=="table"then a:sucessDiscover(b,false)end return end if b.new then a._is_chaining_one_tap=false a._in_flight_attacks=0 a._pipeline_gen=a._pipeline_gen+1 a:sucessDiscover(b,false)return end a:sucessDiscover(b,false)local e=a:getEnemyInfo()local g=e and tonumber(e.cur_hp)or 0 if g<=0 and a._in_flight_attacks<=0 then if e then e.cur_hp=1 end end if a._pipeline_gen==d and a._is_chaining_one_tap then f()end end,{j},true)end end f()return true end g.network:sendMsg(g.netConst.CS_DISCOVER_ATTACK,function(b,c)a:sucessDiscover(b,false)end,{a._discover_id},true)return true end
function sucessDiscover(a,b,c)local d=b.energy if d then g.mainData.userdata:setEnergy(d)local e={}e.fail=true sendNotification(g.noteConst.NOTE_DISCOVER_ATTACK,e)return end local f=b.damage g.mainData.discoverData:attackMonster(a._discover_id,b)local h local i if b.kill_reward then local j,k,l,m=g.util:parseDrops(b.kill_reward)local n=g.util:mergeTable(j,k)local o=g.util:mergeTable(l,m)i=g.util:mergeTable(n,o)g.rewardManager:addRewardsByFixTb(k,false)if#i>0 then h=true end end if b.aventure then g.mainData.aventureData:addAventureByInfo(b.aventure)if a:getAutoDiscoverState()or c then a:autoHandleAventure(b.aventure)end end local p=g.databaseManager.discoverConfigReader:getDiscoverConfig()local q=p.use_energy if b.sub_energy then g.spendManager:spendByInfo(g.priceTypeConst.ENERGY,b.sub_energy)elseif not c then g.spendManager:spendByFixTb(q)end local r=g.mainData.userdata.level local s=p.tap_reward_before if s then for t,u in pairs(s)do local v=u[1]local w=u[2]local x=u[3]local y=(w+x*r)*f local z={}z[1]=v z[2]=0 z[3]=y g.rewardManager:addRewardByFixSingleData(z,false)a._add_tap_reward[v]=(a._add_tap_reward[v]or 0)+y end end local A=p.tap_exp_level local B=p.tap_exp local C=(B+A*r)*f g.mainData.heroFormationData:addExp2MajorHero(C)a._add_exp=(a._add_exp or 0)+C if not c then local D={}D.new=b.new D.damage=f D.aventure=b.aventure D.have_drop=h D.exp=C D.items=i sendNotification(g.noteConst.NOTE_DISCOVER_ATTACK,D)end if a._saveGuideId then g.guideManager:saveGuideId(a._saveGuideId)a._saveGuideId=nil end end
function setSaveGuideId(a,b)a._saveGuideId=b end
_B(_M,"getCanJumpDiscoverBoss",8)
function _simulateBattleReportInPlace(a,b,c,cond)local d=require"game.battle.fight.FightProxy":ins()local e local f local g=_G.sendNotification local h=pcall(function()_G.__script_args=_G.__script_args or{}require"game.battle.fight.FightConfig"local a=require"game.battle.fight.FightOperateLogic"_G.FightReportCreater=_G.FightReportCreater or require"game.battle.fight.FightReportCreater":ins()_G.FightUtils=_G.FightUtils or require"game.battle.fight.FightUtils":ins()_G.FightTargetsSelecter=_G.FightTargetsSelecter or require"game.battle.fight.FightTargetsSelecter":ins()d:clearData()d:setFightData(b)d:setFightBaseData{bgPic=c,isJump=true,fightCondition=cond}FightUtils:clearData()if type(b)=="table"and b.brid then FightUtils:setFightLogKeyById(b.brid)end FightReportCreater:clearData()FightReportCreater:insertServerData(b)FightReportCreater:insertFightBaseData(d._fightBaseData)FightReportCreater:insertRageQueue{attackRoundNum=0,skillIndex=0,fireRageType=0,isUserJump=true}local h=FightReportCreater:getReport()h.isUserJump=true _G.IS_SERVER=true _G.IS_CLIENTTEST=true _G.sendNotification=function()end d:clearData()d:decodeFightReport(h,true)local i=FightUtils.FightLogInfo local j=a:new()FightUtils.FightLogInfo=i _G._FIGHTLOGIC=j collectgarbage"stop"j:start()collectgarbage"restart"collectgarbage"collect"e=FightReportCreater:getReport()e.isUserJump=true j:stop()_G._FIGHTLOGIC=nil _G.IS_SERVER=false _G.IS_CLIENTTEST=false _G.sendNotification=g f=GameUtil:zipData(amf3 .encode(e))end)_G._FIGHTLOGIC=nil _G.IS_SERVER=false _G.IS_CLIENTTEST=false _G.sendNotification=g return h,e,f end
function autoHandleAventure(a,b)pcall(function()local c=require"game.consts.AventureConst"local d=require"game.modules.aventure.AventureProxy":ins()local e={}if b and b.id then local f=g.mainData.aventureData:getAventureById(b.id)or b table.insert(e,f)elseif g.mainData.aventureData and g.mainData.aventureData:getAventureList()then for h,i in pairs(g.mainData.aventureData:getAventureList())do table.insert(e,i)end end local j=g.timeManager:getServerTime()a._handlingAventureMap=a._handlingAventureMap or{}local function k(b)if b>#e then return end local f=e[b]local h=f and f.id if not(h and not f.finish and(not f.end_time or f.end_time>j)and not a._handlingAventureMap[h])then k(b+1)return end local i=f.aventure_id local l=i and g.databaseManager.discoverAventureReader:getDiscoverAventureById(i)local m=l and l.type if m==c.Aventure_Question then a._handlingAventureMap[h]=true local n=l.answer_right or 1 d:setAnswerIndex(n)local o=false local p=g.timerManager and g.timerManager:addTimer(3.0,function()if o then return end o=true a._handlingAventureMap[h]=nil k(b+1)end,nil,1)g.network:sendMsg(g.netConst.CS_AVENTRUE_FINISH,function(c)if p and g.timerManager then pcall(function()g.timerManager:removeTimer(p)end)end if o then return end o=true a._handlingAventureMap[h]=nil if type(c)=="table"then g.mainData.aventureData:finishAventureById(h)local d=l.question_reward local e=d and d[1]if e then g.rewardManager:addRewardsByFixTb({e},false)pcall(function()g.rewardListInfoManager:showInfo{e}end)end sendNotification(g.noteConst.NOTE_AVENTURE_FINISH,{})end k(b+1)end,{h,{answer=n}},true)elseif m==c.Aventure_Box then local q=f.buy_times or 0 local r=l.reward_price if q==0 and r and r[1]and(tonumber(r[1][2])or 0)==0 then a._handlingAventureMap[h]=true local s=false local t=g.timerManager and g.timerManager:addTimer(3.0,function()if s then return end s=true a._handlingAventureMap[h]=nil k(b+1)end,nil,1)g.network:sendMsg(g.netConst.CS_AVENTRUE_FINISH,function(c)if t and g.timerManager then pcall(function()g.timerManager:removeTimer(t)end)end if s then return end s=true a._handlingAventureMap[h]=nil if type(c)=="table"then if c.drop_reward then local d,e,f,i=g.util:parseDrops(c.drop_reward)local j=g.util:mergeTable(d,e)local l=g.util:mergeTable(f,i)local m=g.util:mergeTable(j,l)g.rewardManager:addRewardsByFixTb(e,false)if m and#m>0 then pcall(function()g.rewardListInfoManager:showInfo(m)end)end end g.mainData.aventureData:updateBoxAventureInfo(h,1,1)sendNotification(g.noteConst.NOTE_AVENTURE_FINISH,{})end k(b+1)end,{h,{position=1,times=1}},true)else k(b+1)end elseif m==c.Aventure_Attack and a:getSkipFightState()then local u=l.fight_num or 1 local v=f.va_fight_num or 0 if v<u then a._handlingAventureMap[h]=true local w=false local x=g.timerManager and g.timerManager:addTimer(3.0,function()if w then return end w=true a._handlingAventureMap[h]=nil k(b+1)end,nil,1)g.network:sendMsg(g.netConst.CS_AVENTRUE_ATTACK,function(c)if type(c)=="table"and c.battle_info then local e,i,j=a:_simulateBattleReportInPlace(c.battle_info,l.battle_bg)if e and j then d:aventureFightEnd(f,j,function(c)if x and g.timerManager then pcall(function()g.timerManager:removeTimer(x)end)end if w then return end w=true a._handlingAventureMap[h]=nil if c and not c.fail then if c.motionEndCb then c.motionEndCb()end if c.drop and#c.drop>0 then pcall(function()g.rewardListInfoManager:showInfo(c.drop)end)end end sendNotification(g.noteConst.NOTE_AVENTURE_FINISH,{})k(b+1)end)return end end if x and g.timerManager then pcall(function()g.timerManager:removeTimer(x)end)end if w then return end w=true a._handlingAventureMap[h]=nil k(b+1)end,{h},true)else k(b+1)end else k(b+1)end end k(1)end)end
function _sendAttackBossPacket(a,b)g.network:sendMsg(g.netConst.CS_DISCOVER_ATTACK_BOSS,function(c,d)a._is_fighting_boss=false a:onDiscoverBossFight(c,b)end,{a._discover_id},true)end
function sendDiscoverBossFight(a,b,c)if a._is_fighting_boss then return end if not a:checkCanDiscover(true)then return end if not b then local d=a:getEnemyInfo()b=d and d.monster_id end a._is_fighting_boss=true a._boss_fight_done_cb=c if a:getSkipFightState()and not a._server_boss_sweep_unsupported and a._discover_id and g.mainData.discoverData:getIsPassById(a._discover_id)and a:isRawQuickAttackUnlocked()then g.network:sendMsg(g.netConst.CS_DISCOVER_BOSS_SWEEP,function(c,d)if type(c)=="table"and(c.new or c.kill_reward)then a._is_fighting_boss=false local e=a._boss_fight_done_cb a._boss_fight_done_cb=nil a:onDiscoverBossFightEnd(c,nil,function(a)if a and a.drop and#a.drop>0 then pcall(function()g.rewardListInfoManager:showInfo(a.drop)end)end if e then e(a)end end,false)return end a._server_boss_sweep_unsupported=true a:_sendAttackBossPacket(b)end,{a._discover_id},true)return end a:_sendAttackBossPacket(b)end
function sweepBossInPlaceForSweepProxy(a,b,c,d)a:setDiscoverId(b)if not c then local e=a:getEnemyInfo()c=e and e.monster_id end local f=c and g.databaseManager.discoverEnemyReader:getDiscoverEnemyById(c)or nil local h=f and f.bg_challenge or nil g.network:sendMsg(g.netConst.CS_DISCOVER_ATTACK_BOSS,function(c)if type(c)~="table"then if d then d"fail"end return end if(c.new or c.kill_reward)and not c.brid and not c.battleInfo then if d then d(c)end return end local e,f,i=a:_simulateBattleReportInPlace(c,h)if e and f and i and f.appraisal==50 then g.network:sendMsg(g.netConst.CS_DISCOVER_PASS_BOSS,function(a)if d then d(a)end end,{b,i},true)else if d then d"fail"end end end,{b},true)end
function onDiscoverFight(a,b,c)return a:onDiscoverBossFight(b,c)end
function onDiscoverBossFight(a,b,c)if not c then local d=a:getEnemyInfo()c=d and d.monster_id end local e=c and g.databaseManager.discoverEnemyReader:getDiscoverEnemyById(c)or nil local f,h=a:getCanJumpDiscoverBoss()local i={}i.ret=b i.battle_bg=e and e.bg_challenge or nil i.discover_id=a._discover_id i.isJump=f if not a:getSkipFightState()then g.battleManager:creatFight(g.fightConst.COPY_DISCOVER,i)return end local j=a._boss_fight_done_cb a._boss_fight_done_cb=nil local function k(b)if b and b.fail then a:setAutoDiscoverState(false)g.alertSuspend:showAlert(lang"translate_1372"or"Khiêu chiến Thủ Lĩnh thất bại!")elseif b and b.drop and#b.drop>0 then pcall(function()g.rewardListInfoManager:showInfo(b.drop)end)end if j then j(b)end end if type(b)~="table"then k{fail=true}return end if(b.new or b.kill_reward)and not b.brid and not b.battleInfo then a:onDiscoverBossFightEnd(b,i,k)return end local l,m,n=a:_simulateBattleReportInPlace(b,i.battle_bg)if l and m and n then if m.appraisal==50 then a:sendDiscoverBossFightEnd(i,n,k)else k{fail=true}end return end g.battleManager:creatFight(g.fightConst.COPY_DISCOVER,i)end
function sendDiscoverBossFightEnd(a,b,c,d)local e=function(c,e)a:onDiscoverBossFightEnd(c,b,d)end g.network:sendMsg(g.netConst.CS_DISCOVER_PASS_BOSS,e,{b.discover_id,c},a:getSkipFightState())end
function onDiscoverBossFightEnd(a,b,c,d,e)local f={}if"fail"==b or type(b)~="table"then f.fail=true if d then d(f)end else local wasPass=g.mainData.discoverData:getIsPassById(a._discover_id)g.mainData.discoverData:attackBoss(a._discover_id,b)local h={}if b.kill_reward then local i,j,k,l=g.util:parseDrops(b.kill_reward)local m=g.util:mergeTable(i,j)local n=g.util:mergeTable(k,l)local o=g.util:mergeTable(m,n)g.rewardManager:addRewardsByFixTb(j,false)h=o end if b.aventure then g.mainData.aventureData:addAventureByInfo(b.aventure)if a:getAutoDiscoverState()or e then a:autoHandleAventure(b.aventure)end end sendNotification(g.noteConst.NOTE_DISCOVER_FIRST_REWARD,a._discover_id)if(a:getAutoDiscoverState()or e)and a:checkCanGetFirstReward(a._discover_id,true)then a:onGetFirstReward(a._discover_id)end if a:getAutoDiscoverState()and(not wasPass)then a:setAutoDiscoverState(false)g.alertSuspend:showAlert("Đã diệt xong Thủ Lĩnh! Dừng Tự đánh.")end if d then f.drop=h d(f)end if not e then local p={}p.new=b.new p.damage=0 p.aventure=b.aventure p.have_drop=(h and#h>0)or false p.items=h sendNotification(g.noteConst.NOTE_DISCOVER_ATTACK,p)end end end
function checkCanGetFirstReward(a,b,quiet)local c=g.mainData.discoverData:getEnemyInfoById(b)local d=c.is_pass if d and d<=0 then if not quiet then g.alertSuspend:showAlert(lang"discover_first_reward_tip")end return end local e=g.mainData.discoverData:getCanGetRewardChapter(b)if not e then if not quiet then g.alertSuspend:showAlert(lang"have_get_reward")end return end local f=g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_TREASURE)if f then return end return true end
function onGetFirstReward(a,b)if a:checkCanGetFirstReward(b)then g.network:sendMsg(g.netConst.CS_DISCOVER_GET_FIRST_REWARD,function(c,d)a:sucessGetFirstReward(c,b)end,{b},true)return true end end
function sucessGetFirstReward(a,b,c)if"ok"==b then g.mainData.discoverData:getFirstReward(c)local d=g.databaseManager.discoverChooseReader:getChooseDisoverByID(c)local e=d.first_reward g.rewardManager:addRewardsByFixTb(e,false)if a:getAutoDiscoverState()or a:getSkipFightState()then pcall(function()g.rewardListInfoManager:showInfo(e)end)else g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)end sendNotification(g.noteConst.NOTE_DISCOVER_FIRST_REWARD,c)end end end)
_R("game/modules/discover/attack/DiscoverAttackScene",function(...) module(...,_SU"BaseScene",_PS)
DiscoverAttackProxy=_RM"discover.attack.DiscoverAttackProxy"
DiscoverEffectUtil=_RM"discover.attack.DiscoverEffectUtil"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
GuideFrameHandUI=_RM"guide.GuideFrameHandUI"
OpenBoxProxy=_RM"openBox.OpenBoxProxy"
UIEffectUtil=_RU"UIEffectUtil"
BagConsts=_RM"bag.BagConst.BagConsts"
_open_box_proxy=nil
_proxy=nil
_back_move_panel=nil
_enemy_panel=nil
_enemy_id=nil
_lst_enemy_id=nil
_enemy_sprite_tab=nil
_send_timer=nil
_is_auto_discover=nil
_hero_sprite=nil
_effect_util=nil
_is_play_attack=nil
_is_shake=nil
_hero_zorder=nil
_attack_effect_zorder=nil
_per_send_time=nil
_is_boss=nil
_cur_hero_attack_index=nil
_lst_hero_attack_index=nil
_cur_attack_tag=nil
_attack_delay_time=nil
_drop_timer=nil
_drop_remove_time=nil
_drop_node_array=nil
_drop_pos_array=nil
_is_new_effect=nil
_lst_send_sucess=nil
_back_is_move=nil
_is_show_reward=nil
_is_level_up=nil
_is_open_otherpanel=nil
_attack_noter=nil
_has_aventure=nil
_is_play_aventure=nil
_drop_batch_node=nil
_aventure_data=nil
_note_head_icon=nil
BarrageProxy=_RM("barrage.BarrageProxy"):ins()
function dispose(a)
BarrageProxy:leaveRoom(function()end)
if a._effect_util then
a._effect_util:dispose()
end
if a._guideFrameHandUISprite~=nil then
a._guideFrameHandUISprite:dispose()
end
a:unregGuide()
a._resourcesUI:dispose()
a:removeNoter()
a:removeBindable()
a:removeEffect()
a:removeSendTimer()
a:removeDropTimer()
a:removeGuildGetReward()
a:removeDropResource()
a:clearHeadData()
a._lst_enemy_id=nil
a._enemy_id=nil
a._is_boss=nil
a._drop_node_array=nil
a._aventure_data=nil
g.assetManager:removeSpriteFrameByName("UI_discover_drop")
super.dispose(a)
end
function removeNoter(a)
removeNotification(g.noteConst.NOTE_DISCOVER_ATTACK,a)
removeNotification(g.noteConst.NOTE_DISCOVER_PAUSE_MOVE,a)
removeNotification(g.noteConst.NOTE_DISCOVER_START_MOVE,a)
removeNotification(g.noteConst.NOTE_DISCOVER_FIRST_REWARD,a)
removeNotification(g.noteConst.LEVEL_UP_PANEL_CLOSE,a)
removeNotification(g.noteConst.LEVELREWARD_CLOSE_PANEL,a)
removeNotification(g.noteConst.NOTE_AVENTURE_OPEN,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
removeNotification(g.noteConst.NOTE_OPEN_BOX_RED_STATE,a)
removeNotification(g.noteConst.NOTE_DISCOVER_STOP_SWEEP,a)
end
function addNoter(a)
regNotification(g.noteConst.NOTE_DISCOVER_ATTACK,a.receiveAttackNoter,a)
regNotification(g.noteConst.NOTE_DISCOVER_PAUSE_MOVE,a.pauseBackMove,a)
regNotification(g.noteConst.NOTE_DISCOVER_START_MOVE,a.startBackMove,a)
regNotification(g.noteConst.NOTE_DISCOVER_FIRST_REWARD,a.updateRewardBox,a)
regNotification(g.noteConst.LEVEL_UP_PANEL_CLOSE,a.receiveCloseLevelupPanel,a)
regNotification(g.noteConst.LEVELREWARD_CLOSE_PANEL,a.handlerOpenPanelOrder,a)
regNotification(g.noteConst.NOTE_AVENTURE_OPEN,a.receiveGotoAventurePanel,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)
regNotification(g.noteConst.NOTE_OPEN_BOX_RED_STATE,a.updateLuckBoxRed,a)
regNotification(g.noteConst.NOTE_DISCOVER_STOP_SWEEP,a.receiveStopSweep,a)
end
function removeBindable(a)
g.mainData.userdata:unbindSetter("level",a)
g.mainData.userdata:unbindSetter("uname",a)
g.mainData.userdata:unbindSetter("exp",a)
g.mainData.aventureData:unbindSetter("_aventure_num",a)
end
function addBindable(a)
g.mainData.userdata:bindSetter("level",a.levelChange,a)
g.mainData.userdata:bindSetter("uname",a.unameChange,a)
g.mainData.userdata:bindSetter("exp",a.expChange,a)
g.mainData.aventureData:bindSetter("_aventure_num",a.freshAventure,a)
end
function removeEffect(a)
if a._hero_sprite then
a._hero_sprite:dispose()
a._hero_sprite:removeFromParentAndCleanup(true)
a._hero_sprite=nil
end
a:removeEnemySprite()
a._enemy_sprite_tab=nil
end
function removeEnemySprite(a)
if a._enemy_sprite_tab then
for b,c in pairs(a._enemy_sprite_tab)do
c:dispose()
c:removeFromParentAndCleanup(true)
end
end
a._enemy_sprite_tab={}
end
function removeSendTimer(a)
if a._send_timer then
g.timerManager:removeMsTimer(a._send_timer)
a._send_timer=nil
end
end
function removeDropTimer(a)
if a._drop_timer then
g.timerManager:removeTimer(a._drop_timer)
a._drop_timer=nil
end
end
function removeDropResource(a)
for b,c in pairs(a._drop_node_array)do
for d,e in pairs(c)do
if d and not tolua.isnull(d)and d:getParent()then
d:removeFromParentAndCleanup(true)
end
end
end
end
function removeHeadImage(a)
if a._img_my_head and not tolua.isnull(a._img_my_head)then
a._img_my_head:removeFromParentAndCleanup(true)
a._img_my_head=nil
end
end
_B(_M,"clearHeadData",3975)
function ctor(a,b,c)
super.ctor(a,b,c)
g.assetManager:addSpriteFrameByName("UI_discover_drop")
a._discover_id=b
a._proxy=DiscoverAttackProxy:ins()
a._proxy:setDiscoverId(a._discover_id)
a._hero_zorder=2
a._attack_effect_zorder=4
a._per_send_time=300
a._attack_delay_time=0.5
a._drop_remove_time=5
a._lst_send_sucess=true
a._back_is_move=true
a._enemy_scale=1.2
a:initLayout()
a:initDropArray()
a:addNoter()
a:addBindable()
a._effect_util=DiscoverEffectUtil:new()
a:initEffectCache()
a:initBackGround()
BarrageProxy:enterRoom(1,function()end)
end
function enterShow(a)
super.enterShow(a)
local b=a._proxy:getEnemyInfo()
if not b then
a._proxy:checkDataAvialable(function()a:dataReady()end)
else
a:dataReady()
end
end
function dataReady(a)
a:sceneReady()
sendNotification(g.noteConst.NOTE_DISCOVER_OPEN_ATTACK)
a:updateIsBoss()
a:createHeroSprite()
a:unameChange()
a:expChange()
a:resetDropResouce()
a:updateRewardBox()
a:freshAventure()
a:initResouceUI()
a:setHeadImage()
g.mainData.aventureData:freshAventureList()
a:updateLuckBoxRed()
end
function initEffectCache(a)
local b={"guaiwuqiehuanTX","yaoqianshuTX","baojiTX"}
a._effect_util:initEffectCache(a._panel,b)
a._effect_util:initEffectCache(a._imge_exp,{"jiaofeiTX_jingyan"})
a._effect_util:initEffectCache(a._imge_copper,{"jiaofeiTX_yinbi"})
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_explore_main")
a:addWidget(a._panel)
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._panel:addEvent(a:createTabEvent())
a:setLoadingVisible(true)
local b=a._panel:getUIByName("Label_jindu")
b:setText(lang("progress"))
g.util.addLabelStroke(b)
a._lb_schedule=a._panel:getUIByName("Label_huihe")
a._lb_schedule:setText(" ")
g.util.addLabelStroke(a._lb_schedule)
a._img_box=a._panel:getUIByName("Image_shouling")
a._img_reward_red=a._panel:getUIByName("Image_redPoint2")
a._img_user_head=a._panel:getUIByName("Image_frame")
a._lb_user_name=a._panel:getUIByName("Label_name")
a._progress_exp=a._panel:getUIByName("ProgressBar_exp")
a._lb_user_exp=a._panel:getUIByName("Label_exp_num")
a._lb_level=a._panel:getUIByName("Label_level")
g.util.addLabelStroke(a._lb_user_name)
g.util.addLabelStroke(a._lb_user_exp)
g.util.addLabelStroke(a._lb_level)
a._lb_level:setText(string.format("%s%s",g.mainData.userdata.level,lang("discover_level")))
a._img_hp=a._panel:getUIByName("Image_hpBg")
a._progress_hp=a._panel:getUIByName("ProgressBar_hp")
a._lb_hp=a._panel:getUIByName("Label_hp")
g.util.addLabelStroke(a._lb_hp,ccc3(0x1f,0x22,0x22))
a._img_hp:setVisible(false)
a._panel_resource=a._panel:getUIByName("Panel_resource")
a._panel_resource:setVisible(false)
a._lb_exp=a._panel:getUIByName("Label_exp")
a._lb_copper=a._panel:getUIByName("Label_copper")
a._imge_exp=a._panel:getUIByName("Image_exp")
a._imge_copper=a._panel:getUIByName("Image_copper")
g.util.addLabelStroke(a._lb_exp)
g.util.addLabelStroke(a._lb_copper)
a._btn_attack=a._panel:getUIByName("Button_attack")
a._btn_attack:setTitleText(lang("challenge"))
a._btn_attack:enableTitleStroke(ccc3(0,0,0),1,true)
a._btn_attack:setTouchEnabled(false)
a._btn_attack:setVisible(false)
a._btn_attack:setTitleOffsetPosition(ccp(0,3))
a._btn_auto=a._panel:getUIByName("Button_zidong")
a._btn_cancel_auto=a._panel:getUIByName("Button_quxiaozidong")
a._btn_cancel_auto:setVisible(false)
a._btn_auto:setVisible(true)
a._btn_aventure=a._panel:getUIByName("Button_qiyu")
a._img_aventure_red=a._panel:getUIByName("Image_redPoint_qiyu")
a._lb_aventure_number=a._panel:getUIByName("Label_number_qiyu")
a._aventure_pos=ccp(a._btn_aventure:getPosition())
a._img_red_treasure=a._panel:getUIByName("Image_red_hecheng")
a:updateTreasureRed()
a._btn_luck_box=a._panel:getUIByName("Button_baowubaoxiang")
a._img_red_luck=a._panel:getUIByName("Image_red_baoxiang")
local c=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_54)
a._btn_luck_box:setVisible(c)
if not c then
a._btn_aventure:setPosition(ccp(a._btn_luck_box:getPosition()))
end
a._drop_batch_node=CCSpriteBatchNode:create(string.format("%s%s","jsonUI/uiSourcePkg/","UI_discover_drop.pvr.ccz"))
a._panel:addNode(a._drop_batch_node,3)
a.btn_back=a._panel:getUIByName("Button_back")
local d=0
a._back_move_panel=Layout:create()
a._back_move_panel:setSize(a._panel:getSize())
a._panel:addChild(a._back_move_panel,d)
a._enemy_panel=Layout:create()
a._enemy_panel:setSize(a._panel:getSize())
a._panel:addChild(a._enemy_panel,a._hero_zorder)
a._panel_touch=a._panel:getUIByName("Panel_touch")
a._panel_touch:setTouchEnabled(false)
end
function initResouceUI(a)
a._resourcesUI=ResourcesFreeCombineUI:new()
a._resourcesUI:regInfo({g.priceTypeConst.ENERGY,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
a:addChild(a._resourcesUI)
end
function initDropArray(a)
a._drop_node_array={}
a._drop_pos_array={}
local b=ccp(a._imge_exp:getPosition())
b=a._imge_exp:getParent():convertToWorldSpace(b)
b=a._panel:convertToNodeSpace(b)
local c={}
c["pos"]=b
c["effect_name"]="jiaofeiTX_jingyan"
c["parent"]=a._imge_exp
c["label"]=a._lb_exp
a._drop_pos_array["exp"]=c
local d=ccp(a._imge_copper:getPosition())
d=a._imge_copper:getParent():convertToWorldSpace(d)
d=a._panel:convertToNodeSpace(d)
local e={}
e["pos"]=d
e["effect_name"]="jiaofeiTX_yinbi"
e["parent"]=a._imge_copper
e["label"]=a._lb_copper
a._drop_pos_array[g.priceTypeConst.COPPER]=e
end
function setHeadImage(a)
a:clearHeadData()
local b=g.mainData.herosData:getMajorHeroInfo()
local c=g.pid
local d=g.pid,utid
local e=b:getQuality()
local f=g.mainData.userdata.dress_id
local h="note_user_head_icon"
a._note_head_icon=string.format("%s_%s_%s",h,g.pid,d)
if not hasNotification(a._note_head_icon,a)then
regNotification(a._note_head_icon,a.receiveHead,a)
end
a._img_my_head=g.userHeadManager:getUserHead(g.pid,nil,60,60,g.mainData.userdata.utid,a._note_head_icon,
e,f)
a:addHeadImage()
end
function receiveHead(a,b)a._img_my_head=b.data a:addHeadImage()end
function addHeadImage(a)
a._img_my_head:ignoreAnchorPointForPosition(false)
a._img_my_head:setAnchorPoint(ccp(0.5,0.5))
a._img_user_head:addNode(a._img_my_head)
end
function initBackGround(a)
local b=g.databaseManager.discoverChooseReader:getChooseDisoverByID(a._discover_id)
local c=b["bg_discover"]
a._effect_util:initMovedBackGround(a._back_move_panel,a._back_is_move,c)
end
function playBackGroundMoveAction(a,b)
if a._is_boss then
a._effect_util:playBackGroundMoveAction(a._back_move_panel)
else
a._effect_util:playBackGroundMoveAction(a._back_move_panel,b)
end
end
function createHeroSprite(a)
local b=g.mainData.herosData:getMajorHeroInfo()
local c=b:getMotionId()
local d={type=g.modelConst.MT_DISCOVER,motion_id=c,npcData={},
is_scale=b["record"]["is_scale"]}
a._hero_sprite=g.actionDisplayManager:getActionSprite(d)
local e=ccp(300,700)
local f=ccp(300,200)
a._hero_sprite:setPosition(e)
a._hero_sprite:normal()
a._panel:addNode(a._hero_sprite,a._hero_zorder)
local h=nil
local i=0.3
local j=CCArray:create()
j:addObject(CCMoveTo:create(i,f))
j:addObject(CCCallFunc:create(function()
a._effect_util:createArmature("baoxiangzadiTX_down",a._panel,f,0)
a._effect_util:createArmature("baoxiangzadiTX_up",a._panel,f,0)
a:playBackGroundMoveAction(a._back_is_move)
a._panel_touch:setTouchEnabled(true)
if a._is_boss then
a:updateEnemyInfo()
else
a:setLoadingVisible()
end
a:showSpriteNormal(a._hero_sprite)
if h then
a:showSpriteNormal(h)
a:regGuide()
end
end))
if not a._is_boss then
a:updateEnemyInfo()
h=a:getEnemySprite()
h:normal()
else
a:regGuide()
end
a:setSpriteScale(a._hero_sprite)
a._hero_sprite:runAction(CCSequence:create(j))
a._hero_sprite:bindingFrameEvent()
end
function initEnemySprite(a,b)
a:removeEnemySprite()
if not b then
return
end
local c=g.databaseManager.discoverEnemyReader:getDiscoverEnemyById(b)
local d=c["hero_id"]
local e=c["monster_prototype_id"]
local f=0
local h={}
if a._is_boss then
f=1
h={ccp(815,200)}
else
f=1
h={ccp(815,200),ccp(765,260),ccp(830,230),ccp(720,220),ccp(800,200)}
end
local i="huangjinbing"
local j=g.priceTypeConst.TYPE_3
local k=nil
if d then
local l=g.databaseManager.heroReader:getInfoById(d)
i=l["motion_id"]
k=l["is_scale"]
elseif e then
local m=g.databaseManager.monsterTmplReader:getRowById(e)
i=m["motion_id"]
k=m["is_scale"]
end
for n=1,f do
local o={type=g.modelConst.MT_DISCOVER,motion_id=i,npcData={},is_scale=k}
local p=g.actionDisplayManager:getActionSprite(o)
local q=h[n]
p:setPosition(q)
a:setSpriteScale(p,true)
a:showSpriteNormal(p)
a._enemy_panel:addNode(p,0)
table.insert(a._enemy_sprite_tab,p)
end
end
function showSpriteNormal(a,b)
if not b then
return
end
if a._back_is_move then
if a._is_boss then
b:normal()
else
b:playMove()
end
else
b:normal()
end
end
function setSpriteScale(a,b,c)
if not b then
return
end
if c then
if a._is_boss then
b:setScaleX(-1.3)
b:setScaleY(1.3)
else
if a._back_is_move then
b:setScaleX(a._enemy_scale)
else
b:setScaleX(-a._enemy_scale)
end
b:setScaleY(1.2)
end
else
b:setScale(1.2)
end
end
function getEnemySprite(a)
if not a._enemy_sprite_tab then
return
end
local b=1
local c=a._enemy_sprite_tab[b]
return c
end
function updateIsBoss(a)
local b=a._proxy:getEnemyInfo()
if not b then
return
end
a._is_boss=false
local c=b["monster_id"]
a._enemy_id=c
local d=g.databaseManager.discoverEnemyReader:getDiscoverEnemyById(c)
local e=d["type"]
if e and e==2 then
a._is_boss=true
end
end
function updateEnemyInfo(a,b)
local c=function()
if not a._enemy_id then
return
end
local c=g.databaseManager.discoverEnemyReader:getDiscoverEnemyById(a._enemy_id)
local d=c["hero_id"]
local e=false
if a._is_boss or not a._lst_enemy_id or a._lst_enemy_id~=a._enemy_id then
e=true
end
if e then
a:initEnemySprite(a._enemy_id)
a:updateEnemyDialog()
local f=a:getEnemySprite()
local h=f:getconvertPosition("mode_head",true)
local i=h.y+40
a._img_hp:setPositionY(i)
else
for j,k in pairs(a._enemy_sprite_tab)do
k:setOpacity(255)
end
end
a._lst_enemy_id=a._enemy_id
if a._is_boss then
a._lb_hp:setText(" ")
a._progress_hp:setPercent(100)
else
local l=a._proxy:getEnemyInfo()
local m=c["hp"]
local n=l["cur_hp"]
a._lb_hp:setText(string.format("%d/%d",n,m))
a._progress_hp:setPercent(n/m*100)
end
a._img_hp:setVisible(true)
a:updateScheduleInfo()
if b then
b()
end
end
a:updateBossInfo(c)
end
function updateBossInfo(a,b)
local c=false
if a._is_boss then
a:removeSendTimer()
c=true
local d=function()
if not a or tolua.isnull(a)then
return
end
a._btn_attack:setTouchEnabled(c)
a._btn_attack:setVisible(c)
if b then
b()
end
a._panel_resource:setVisible(false)
a:setLoadingVisible()
end
if a._lst_enemy_id and a._lst_enemy_id==a._enemy_id then
d()
else
a:playBossEffect(d)
end
else
if b then
b()
end
a._btn_attack:setTouchEnabled(c)
a._btn_attack:setVisible(c)
end
end
function updateScheduleInfo(a)
local b=a._proxy:getEnemyInfo()
if not b then
return
end
local c=b["kill_num"]
local d=a._proxy:getMonsterNumber()
local e=string.format("%d/%d",c+1,d)
a._lb_schedule:setText(e)
end
function updateEnemyDialog(a,b)
local c=a._proxy:getCurrentDialogByEnemyId(a._enemy_id)
if not c then
return
end
local d=g.databaseManager.popDialogReader:getRowById(c)
local e=d["pop_dialog_1_text"]
local f=a:getEnemySprite()
f:showDeclareCharacter(e)
f:setDialogVisible(true)
if b then
f:playDialogOnce()
else
f:playDialogForever()
end
end
function updateRewardBox(a)
local b="public_box_3_close.png"
local c=false
local d=g.mainData.discoverData:getIsPassById(a._discover_id)
local e=g.mainData.discoverData:getCanGetRewardById(a._discover_id)
local f=a._proxy:getEnemyInfo()
local h=f["have_first_reward"]
local i="public_box_3_close.png"
local j=false
if h and h>0 then
i="public_box_3_open.png"
elseif d and e then
i="public_box_3_full.png"
j=true
end
local k=string.format("%s%s",g.resPathConst.PublicSourceBox,i)
a._img_box:loadTexture(k)
a._img_reward_red:setVisible(j)
if not j then
a:removeGuildGetReward()
end
if e then
a:playGuildGetRewardEffect()
end
end
function bagUpdate(a)a:updateTreasureRed()end
function levelChange(a)
a._lb_level:setText(string.format("%s%s",g.mainData.userdata.level,lang("discover_level")))
a._is_level_up=true
a:expChange()
a:cancelAutoDiscover()
local b=a._btn_luck_box:isVisible()
local c=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_54)
if not b and c then
a._btn_luck_box:setVisible(c)
a._btn_aventure:setPosition(a._aventure_pos)
end
end
function unameChange(a)local b=g.mainData.userdata.uname a._lb_user_name:setText(b)end
function expChange(a)
local b=g.mainData.herosData:getMajorHeroInfo()
local c,d,e=b:getExpInfo()
local f=d/e*100
a._lb_user_exp:setText(math.floor(f).."%")
a._progress_exp:setPercent(f)
end
function updateTreasureRed(a)
local b=g.mainData.bagData:checkTreasureComposePoint()
a._img_red_treasure:setVisible(b)
end
function updateLuckBoxRed(a)
local b=require("game.modules.openBox.OpenBoxProxy"):ins()
b:initBagItemNum()
local c=b:checkShowRedPoint()
a._img_red_luck:setVisible(c)
end
function freshAventure(a)
local b=g.mainData.aventureData:getAventrueNum()
local c=false
if b>0 then
c=true
end
a._btn_aventure:setVisible(c)
a._img_aventure_red:setVisible(c)
a._lb_aventure_number:setText(tostring(b))
end
function receiveStopSweep(a,b)
a:updateIsBoss()
a:resetDropResouce()
a:updateRewardBox()
a:freshAventure()
a:updateScheduleInfo()
if a._is_boss then
a._hero_sprite:normal()
a:pauseBackMove()
a:removeEnemySprite()
a._img_hp:setVisible(false)
a:updateEnemyInfo()
else
a:updateEnemyInfo()
a:showSpriteNormal(a._hero_sprite)
end
a:startBackMove()
end
function resetDropResouce(a)a._lb_copper:setText("0")a._lb_exp:setText("0")end
function cancelAutoDiscover(a)a._is_auto_discover=nil a._proxy:setAutoDiscoverState(false)a:freshAutoAttackBtn()end
function continueAutoDiscover(a)
if not a._proxy:getAutoDiscoverState()then
a:cancelAutoDiscover()
return
end
if not a._is_auto_discover then
local b=a._btn_auto:isVisible()
if not b then
local c=a._proxy:checkCanDiscover()
if c and not a._is_boss then
a._is_auto_discover=true
else
a._is_auto_discover=nil
end
a:freshAutoAttackBtn()
end
end
end
function setLoadingVisible(a,b)
local c=a._panel:getUIByName("Panel_lock")
c:setTouchEnabled(b)
c:setVisible(b)
end
function freshAutoAttackBtn(a)
local b=true
if a._is_auto_discover then
if not a._send_timer then
a._send_timer=g.timerManager:addMsTimer(function()a:sendTimeUpdate()end,a._per_send_time)
end
b=false
else
a:removeSendTimer()
end
a._btn_auto:setVisible(b)
a._btn_cancel_auto:setVisible(not b)
end
function handlerPauseAutoDiscover(a)
a._btn_auto:setVisible(false)
a._btn_cancel_auto:setVisible(true)
end
function receiveAttackNoter(a,b)
a._lst_send_sucess=true
local c=b.data
if c["fail"]then
return
end
if c["aventure"]then
a._aventure_data=c["aventure"]
end
a._attack_noter=c
a._attack_noter["aventure"]=nil
local d=c["new"]
local e=c["damage"]
a:playDamageEffect(e,d)
a._lst_enemy_id=a._enemy_id
a:updateIsBoss()
if d then
a:nextGuide()
if a._guideDto~=nil and a._guideDto.type==2 then
a._proxy:setSaveGuideId(a._guideDto.id)
end
a:playHeroBackEffect(d)
a._attack_noter["aventure"]=a._aventure_data
else
if not a._is_new_effect then
a:updateEnemyInfo()
end
end
end
function handlerOpenPanelOrder(a)
if not a._attack_noter then
return
end
if a._is_open_otherpanel then
return
end
if a._is_level_up then
return
end
local b=g.panelNameConst.functionOpenPanel
local c=g.moduleManager:checkHasOpenPanel(b)
if a.is_open_switch then
return
end
local d=a._attack_noter["have_drop"]
local e=a._attack_noter["items"]
local f=g.panelNameConst.aventureAppearPanel
local h=g.moduleManager:checkHasOpenPanel(f)
local i=a._attack_noter["aventure"]
if d then
local j={}
for k,l in pairs(e)do
j[k]=l
end
a:setLoadingVisible(true)
a:playBoxEffect(j)
a._attack_noter["items"]=nil
a._attack_noter["have_drop"]=nil
else
local m=false
if i then
local n=g.mainData.aventureData:getAventureById(i["id"])
if n and not n["finish"]then
m=true
end
end
if m then
if a._is_show_reward then
return
end
local o={}
for p,q in pairs(i)do
o[p]=q
end
a:setLoadingVisible(true)
a:playAventureEffect(o)
a._attack_noter["aventure"]=nil
a._has_aventure=nil
else
a._attack_noter["aventure"]=nil
a:setLoadingVisible()
if a._is_boss then
local r=function()
a:handlerBossEffectCallBack()
end
a:updateEnemyInfo(r)
a:cancelAutoDiscover()
a:pauseBackMove()
else
if not a._is_new_effect and not a._is_show_reward and not a._is_play_aventure then
a:startBackMove()
a:showSpriteNormal(a._hero_sprite)
local s=a:getEnemySprite()
a:setSpriteScale(s,true)
a:showSpriteNormal(s)
a:continueAutoDiscover()
end
end
end
end
end
function sendTimeUpdate(a)
local b=false
if a._is_auto_discover then
if not a._proxy:getAutoDiscoverState()then
a:cancelAutoDiscover()
return
end
local c=a._proxy:checkCanDiscover()
if c then
a:playAttackEffect()
else
a:cancelAutoDiscover()
end
end
end
function receiveCloseGainPanel(a,b)
if not a._is_show_reward then
return
end
a._is_show_reward=nil
a:handlerOpenPanelOrder()
end
function receiveCloseLevelupPanel(a,b)a._is_level_up=nil a:handlerOpenPanelOrder()end
function receiveGotoAventurePanel(a,b)a._is_play_aventure=nil a:cancelAutoDiscover()end
function pauseBackMove(a)
if a._back_move_panel then
a._back_move_panel:pauseSchedulerAndActions()
end
end
function startBackMove(a)
if a._back_move_panel and not a._is_boss then
local b=true
if a._is_play_aventure or a._is_show_reward then
b=false
end
if b then
a._back_move_panel:resumeSchedulerAndActions()
end
a._is_open_otherpanel=nil
end
end
function imageHandler(a)
if a._is_auto_discover or a._is_boss or a._is_new_effect then
return
end
local b=a._proxy:checkCanDiscover()
if b then
local c=a._guideDto
a:playAttackEffect()
end
end
function closeHandler(a)
a:nextGuide()
g.moduleManager.backScene()
g.mainData.aventureData:removeCdTimer()
sendNotification(g.noteConst.NOTE_DISCOVER_CLOSE_ATTACK)
end
function openAwakeShopPanel(a)
local b=g.shopManager:openShopById(g.shopConst.SHOP_TYPE_AWAKE)
if b then
a:cancelAutoDiscover()
a:pauseBackMove()
a._is_open_otherpanel=true
end
end
function bossAttack(a)a._proxy:sendDiscoverBossFight(a._enemy_id)end
function firstRewradHandler(a)
a:cancelAutoDiscover()
g.moduleManager.open(g.panelNameConst.discoverBoxRewardPanel,a._discover_id)
end
function sweepHandler(a)
a:cancelAutoDiscover()
DiscoverSweepProxy=require("game.modules.discover.sweep.DiscoverSweepProxy")
DiscoverSweepProxy:ins():sweep(a._discover_id,a._enemy_id)
end
function composeHandler(a)
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_51)then
a:cancelAutoDiscover()
a:pauseBackMove()
a._is_open_otherpanel=true
end
local b=g.linkTargetTypeConst.TARGET_TYPE_TREASURE_COMPOSE
g.linkTargetManager:link(b)
a:nextGuide()
end
function aventureHandler(a)
if g.mainData.aventureData:getAventrueNum()>0 then
a:cancelAutoDiscover()
a:pauseBackMove()
a._is_open_otherpanel=true
g.moduleManager.open(g.panelNameConst.aventurePanel)
end
end
function startAutoDiscover(a)
local b=false
local c=a._proxy:checkCanAutoDiscover()
if not a._is_boss and c then
local d=a._proxy:checkCanDiscover()
if c and d then
a._proxy:setAutoDiscoverState(true)
a._is_auto_discover=true
a:freshAutoAttackBtn()
a:sendTimeUpdate()
end
end
end
function stopAutoDiscover(a)a._is_auto_discover=nil a:cancelAutoDiscover()end
_B(_M,"lockHandler",3)
function luckBoxHandler(a)
a:cancelAutoDiscover()
a:pauseBackMove()
g.moduleManager.open(g.panelNameConst.openBoxPanel)
end
_B(_M,"barrageHandler",1123)
function createTabEvent(a)
local b={}
b["Button_back"]=function()a:closeHandler()Logger.showInfo("下一步")if a and type(a.nextGuide)=="function"then a:nextGuide()end end
b["Panel_touch"]=function()a:imageHandler()end
b["Button_attack"]=function()a:bossAttack()end
b["Image_shouling"]=function()a:firstRewradHandler()Logger.showInfo("下一步")a:nextGuide()end
b["Button_5"]=function()a:composeHandler()Logger.showInfo("下一步")a:nextGuide()end
b["Button_qiyu"]=function()a:aventureHandler()Logger.showInfo("下一步")a:nextGuide()end
b["Button_zidong"]=function()a:startAutoDiscover()Logger.showInfo("下一步")a:nextGuide()end
b["Button_quxiaozidong"]=function()a:stopAutoDiscover()end
b["Panel_lock"]=function()a:lockHandler()end
b["Button_baowubaoxiang"]=function()a:luckBoxHandler()end
b["Button_barrage"]=function()a:barrageHandler()end
b["Button_quickAttack"]=function()a:sweepHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_attack"]=g.soundConst.SOUND_DAILY_COPY_FIGHT_BTN
b["Image_shouling"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Button_5"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_qiyu"]=g.soundConst.SOUND_TASK
b["Button_zidong"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_quxiaozidong"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_baowubaoxiang"]=g.soundConst.SOUND_UI_DIANJIBAOXIANG
b["Button_barrage"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_quickAttack"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function playDamageEffect(a,b,c,d)
local e=a:getEnemySprite()
if e then
local f=false
if b>1 then
f=true
end
e:showDeleteBleedAndPowerAction(b,f)
a:updateEnemyDialog(true)
if c then
a._lb_hp:setText(string.format("%d/%d",0,0))
a._progress_hp:setPercent(0)
end
end
if d then
d()
end
if b and b>1 then
a:playShakeAction()
end
end
function calculateEffectIndex(a)
if not a._cur_hero_attack_index then
a._cur_hero_attack_index=1
else
a._cur_hero_attack_index=a._cur_hero_attack_index+1
if a._cur_hero_attack_index>3 then
a._cur_hero_attack_index=2
end
end
if not a._cur_attack_tag then
a._cur_attack_tag=1
else
a._cur_attack_tag=a._cur_attack_tag+1
end
end
function playAttackEffect(a)
if a._cur_hero_attack_index then
a:playHurtGuangEffect()
end
if a._is_play_attack or a._is_new_effect then
return
end
a:pauseBackMove()
a:calculateEffectIndex()
a._is_play_attack=true
local b=function(b)
a._is_play_attack=nil
if a._is_boss then
a._cur_hero_attack_index=nil
if not a._is_new_effect then
a:showSpriteNormal(a._hero_sprite)
end
else
if not a._is_new_effect then
if a._lst_send_sucess then
local c=a._proxy:onSendDiscover()
if c then
a._lst_send_sucess=false
end
end
local d=CCDelayTime:create(a._attack_delay_time)
local e=CCCallFunc:create(function()
if b and b==a._cur_attack_tag then
if not a._is_play_attack then
a:playHeroBackEffect()
end
end
end)
local f=CCArray:create()
f:addObject(d)
f:addObject(e)
a:runAction(CCSequence:create(f))
end
end
end
local c=function()
if a._is_new_effect then
return
end
if not a._drop_timer then
a._drop_timer=g.timerManager:addTimer(a._drop_remove_time,function()a:dropTimeUpdate()end)
end
local b=a:getEnemySprite()
local c=b.motionArmature:convertToWorldSpace(ccp(0,0))
c=b:getParent():convertToNodeSpace(c)
local d=b:getconvertPosition("mode_head",true)
a._panel_resource:setVisible(true)
a._effect_util:playDropExpAndCopperEffect(a._drop_batch_node,d,c,a._drop_node_array)
local e=function()
end
a._effect_util:playEnemyHurtEffect(b,-a._enemy_scale,e)
end
a._effect_util:playMajorHeroAttackEffect(a._hero_sprite,a._cur_hero_attack_index,
a._cur_attack_tag,b,c)
a._lst_hero_attack_index=a._cur_hero_attack_index
end
function playHurtGuangEffect(a)
local b=a:getEnemySprite()
local c=a._attack_effect_zorder+1
local d=b:getconvertPosition("mode_body",true)
local e={}
e["panel"]=a._panel
e["pos"]=d
e["zorder"]=c
a._effect_util:playHurtGuangEffect(e)
end
function dropTimeUpdate(a)a:playDropResouceFlyEffect()a:removeDropTimer()end
function playHeroToFaceEffect(a)a._hero_sprite:playEffectByName("SKILL_BANDIT1")end
function playHeroBackEffect(a,b)
a._is_play_attack=true
if b and a._is_auto_discover then
a:cancelAutoDiscover()
a:handlerPauseAutoDiscover()
end
local c=function()
a._cur_hero_attack_index=nil
a._is_play_attack=nil
if not b then
local c=a:getEnemySprite()
a:setSpriteScale(c,true)
a:showSpriteNormal(c)
if not a._is_boss then
a:startBackMove()
end
a:playHeroToFaceEffect()
a:showSpriteNormal(a._hero_sprite)
else
a:playHeroToFaceEffect()
a._hero_sprite:normal()
a:handlerOpenPanelOrder()
end
a:dropTimeUpdate()
a:regGuide()
end
if b then
local d=function()
a._img_hp:setVisible(false)
local b=a:getEnemySprite()
b:setDialogVisible(false)
a._effect_util:playMajorHeroBackEffect(a._hero_sprite,c)
end
a:playNewBossEffect(d)
else
a._effect_util:playMajorHeroBackEffect(a._hero_sprite,c)
end
end
function handlerBossEffectCallBack(a)
a._is_new_effect=false
local b=a:getEnemySprite()
if a._is_boss then
a:cancelAutoDiscover()
a:pauseBackMove()
else
if not a._is_show_reward and not a._is_play_aventure then
a:showSpriteNormal(a._hero_sprite)
a:setSpriteScale(b,true)
a:showSpriteNormal(b)
else
b:normal()
end
end
end
function playNewBossEffect(a,b)
a._is_new_effect=true
local c=function()
local b=false
if not a._is_boss then
b=true
else
if not a._is_show_reward and not a._is_play_aventure then
b=true
end
end
if b then
local c=function()
a:handlerBossEffectCallBack()
a:handlerOpenPanelOrder()
local b=g.databaseManager.discoverEnemyReader:getDiscoverEnemyById(a._enemy_id)
local c=b["sound_id"]
if c then
AudioEngine.playEffectByID(c)
end
end
a:updateEnemyInfo(c)
a:playNewFlashEffect(1)
end
end
local d=1000020
AudioEngine.playEffectByID(d)
a._effect_util:playEnemyDeathEffect(a._enemy_sprite_tab,b,c)
end
function playBossEffect(a,b)
local c=g.databaseManager.discoverEnemyReader:getDiscoverEnemyById(a._enemy_id)
local d=c["hero_id"]
local e=c["monster_prototype_id"]
local f={}
f["auto_close"]=true
f["call_back"]=b
if d then
f["tid"]=d
elseif e then
f["tid"]=e
f["is_monster"]=true
end
local h=c["sound_id"]
f["sound_id"]=h
g.moduleManager.open(g.panelNameConst.discoverBossAppearPanel,f)
end
function playNewFlashEffect(a,b,c)
local d=ccp(800,300)
local e=a._effect_util:createArmature("guaiwuqiehuanTX",a._panel,d,
a._attack_effect_zorder,nil,c)
if b and b>0 then
e:setScale(b)
end
end
function playDropResouceFlyEffect(a)
local b={}
for c,d in pairs(a._drop_node_array)do
b[c]={}
for e,f in pairs(d)do
if f then
b[c][e]=f
end
end
end
a._panel_resource:setVisible(true)
local h=function()
local b=false
local c=function()
if b then return end
b=true
local c=function()
local b=0
for c,d in pairs(a._drop_node_array)do
for e,f in pairs(d)do
b=b+1
if b>=1 then
break
end
end
end
if b<=0 then
a._panel_resource:setVisible(false)
a:resetDropResouce()
end
end
g.util:performWithDelay(a,c,1)
end
local d=a._proxy:getAddExp()
local e=a._proxy:getAddTapReward()
local f=1
for h,i in pairs(e)do
f=f+1
end
local j=0
for k,l in pairs(a._drop_pos_array)do
local m=l["label"]
if k=="exp"then
a._effect_util:playResouceRollEffect(m,d,function()
a._proxy:setAddExp(0)
if j>=f then
c()
end
end)
else
if e[k]then
a._effect_util:playResouceRollEffect(m,e[k],function()
if j>=f then
a._proxy:resetAddTapReward()
c()
end
end)
end
end
j=j+1
end
end
local i=function()
for c,d in pairs(b)do
for e,f in pairs(d)do
a._drop_node_array[c][e]=nil
if e and not tolua.isnull(e)then
e:removeFromParentAndCleanup(true)
end
end
end
b=nil
h()
end
a._effect_util:playDropExpAndCopperFlyEffect(a._panel,b,a._drop_pos_array,i)
end
function playShakeAction(a)
if a._is_shake then
return
end
a._is_shake=true
local b=function()
a._is_shake=false
end
local c=a._effect_util:getShakeAction(b)
a._panel:runAction(c)
local d=ccp(800,300)
local e=a._effect_util:createArmature("baojiTX",a._panel,d,
a._attack_effect_zorder,nil,b)
local f=5001033
AudioEngine.playEffectByID(f)
end
function playBoxEffect(a,b)
if not b then
return
end
a._is_show_reward=true
local c=false
local d=g.databaseManager.specialReader:getRowById(3)
for e,f in pairs(b)do
local h=f[2]
for i,j in ipairs(d["id_array"])do
if h==j then
c=true
break
end
end
end
local k=2
if c then
k=3.5
end
local l=function()
if a and not tolua.isnull(a)then
a:receiveCloseGainPanel()
end
end
local m=a._btn_auto:isVisible()
local n=false
if not m then
n=true
end
g.moduleManager.open(g.panelNameConst.gainItemListInfoSpecialPanel,{id=3,
items=b,closeCb=l,isNotClick=n})
local o=function()
g.moduleManager.close(g.panelNameConst.gainSignalItemShowPanel)
g.moduleManager.close(g.panelNameConst.gainItemListInfoSpecialPanel)
if a and not tolua.isnull(a)then
a:receiveCloseGainPanel()
end
end
if not m then
g.util:performWithDelay(a,o,k)
end
a._is_auto_discover=nil
a:pauseBackMove()
end
function playAventureEffect(a,b)
if not b then
return
end
a._is_play_aventure=true
if a._is_auto_discover then
a:pauseBackMove()
a:cancelAutoDiscover()
a:handlerPauseAutoDiscover()
a._has_aventure=true
end
local c=function()
local a=g.panelNameConst.aventureAppearPanel
local b=g.moduleManager:checkHasOpenPanel(a)
if b then
sendNotification(g.noteConst.NOTE_CLOSE_AVENTURE_APPEAR)
end
end
local d=function()
a._is_play_aventure=nil
a._aventure_data=nil
a:handlerOpenPanelOrder()
end
local e=function()
if a and not tolua.isnull(a)then
a._effect_util:createArmature("qiyuTX_bao2",a._btn_aventure)
local b=a._effect_util:getAventureBtnAction(d)
a._btn_aventure:runAction(b)
AudioEngine.playEffectByID(g.soundConst.SOUND_COPY_NEW_CHAPTER)
end
end
local f={}
f["play_action"]=true
f["close_call_back"]=e
f["icon_to_pos"]=ccp(a._btn_aventure:getPosition())
f["aventure_data"]=b
g.moduleManager.open(g.panelNameConst.aventureAppearPanel,f)
local h=a._btn_auto:isVisible()
if not h then
g.util:performWithDelay(a,c,2)
end
end
function playGuildGetRewardEffect(a)
local b=a._img_box:getSize()
if not a._guideFrameHandUI then
a._guideFrameHandUI=GuideFrameHandUI:new()
a._guideFrameHandUI:setPosition(ccp(0,b.height*0.5-10))
a._img_box:addChild(a._guideFrameHandUI)
end
end
function removeGuildGetReward(a)
if a._guideFrameHandUI then
a._guideFrameHandUI:dispose()
a._guideFrameHandUI:removeFromParentAndCleanup(true)
end
a._guideFrameHandUI=nil
end
function backScene(a)
super.backScene(a)
a._resourcesUI:backShow()
a:updateIsBoss()
a:updateEnemyInfo()
a:updateRewardBox()
a:showSpriteNormal(a._hero_sprite)
a:playBackGroundMoveAction(a._back_is_move)
g.mainData.aventureData:freshAventureList()
end
function getBgMusicId(a)
if a._discover_id then
local b=g.databaseManager.discoverChooseReader:getChooseDisoverByID(a._discover_id)
local c=b["bg_discover"]
local d=g.databaseManager.battleBackgroundReader:getRowById(c)
if d then
return d["music"]
end
end
end
function getName(a)return g.sceneNameConst.discoverAttackScene end
function getGuideName(a)
print("DiscoverAttackPanel_"..a._discover_id)
return"DiscoverAttackPanel_"..a._discover_id
end
_B(_M,"unregGuide",635,"nextGuide",833)
function regGuide(a)
if a._guideDto==nil then
g.guideManager:register(a)
end
end
function guideProcess(a,b)
a._guideDto=b
if b.subFlag==2 then
local c=a._proxy:getEnemyInfo()
local d=c["cur_hp"]
if g.mainData.discoverData:getFisrtChapterFirstPass()==true or g.mainData.userdata:getEnergy()<=d or a._is_boss==true
or g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_TREASURE)or g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_AWAKE)
or g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_ARM)then
Logger.showInfo("打死了第一个小兵---")
g.guideManager:jump(a._guideDto)
return
end
a:_guideLogicSprite()
elseif b.subFlag==14 then
a:_guideLogicSprite()
elseif b.subFlag==12 then
local e=a._proxy:getEnemyInfo()
local f=e["cur_hp"]
if g.mainData.userdata:getEnergy()<=f or g.mainData.discoverData:getSecondChapterFirstPass()==true then
g.guideManager:jump(a._guideDto)
return
end
a:_guideLogicSprite()
elseif b.subFlag==13 then
a:playGuildSpriteEffect()
elseif b.subFlag==3 then
a:nextGuide()
elseif b.subFlag==4 then
local h=a._panel:getUIByName("Button_5")
a:_guideLogic(h)
elseif b.subFlag==5 then
a:nextGuide()
elseif b.subFlag==6 then
g.alertSuspend:showAlert(lang("guide_1"))
a:nextGuide()
elseif b.subFlag==1 then
local i=a.btn_back
a:_guideLogic(i)
elseif b.subFlag==11 then
local j=a.btn_back
end
end
function _guideLogicSprite(a)
local b=a:getEnemySprite()
local c,d=b:getPosition()
local e=CCSize(250,250)
local f=b:getParent():convertToWorldSpace(ccp(c,d+75))
f=g.util:adapterPosition(f,false)
if a._guideDto.isLock then
g.guideUIManager:lockScreen(f,e.width/2,e.height/2)
if a._guideDto.isBlackBg then
g.guideUIManager:setBlack(f,e.width/2,e.height/2)
end
end
g.guideUIManager:showGuideFrame(f,e.width/2,e.height/2)
end
function playGuildSpriteEffect(a)
local b=a:getEnemySprite()
local c=CCSize(250,250)
if not a._guideFrameHandUISprite then
a._guideFrameHandUISprite=GuideFrameHandUI:new()
a._guideFrameHandUISprite:setPosition(ccp(0,c.height*0.5))
b:addChild(a._guideFrameHandUISprite)
end
end
function _guideLogic(a,b)
Logger:showInfo("_guideLogic")
local c,d=b:getPosition()
local e=b:getSize()
local f=b:getParent():convertToWorldSpace(ccp(c,d))
f=g.util:adapterPosition(f,false)
if a._guideDto.isLock then
g.guideUIManager:lockScreen(f,e.width/2,e.height/2)
if a._guideDto.isBlackBg then
g.guideUIManager:setBlack(f,e.width/2,e.height/2)
end
end
g.guideUIManager:showGuideFrame(f,e.width/2,e.height/2)
end
_B(_M,"guideClear",108) end)
_R("game/modules/discover/attack/DiscoverBossAppearPanel",function(...) module(...,_SU"BossAppearPanel",_PS)
_B(_M,"_getWordResConst",926,"addArmature",7905)
function getName(a)return g.panelNameConst.discoverBossAppearPanel end end)
_R("game/modules/discover/attack/DiscoverEffectUtil",function(...) module(...,seeall"lib.Class",_PS)_per_move_speed=260 _hero_move_distance=280 _hero_is_move=nil _effect_cache=nil _roll_timer_table=nil _hero_armature_mode={"SKILL_BANDIT1","SKILL_BANDIT2","SKILL_BANDIT3"}
function dispose(a)a._per_move_speed=nil a._hero_move_distance=nil a._hero_is_move=nil a._hero_armature_mode=nil a:removeRollTimer()g.numberUtil:killAllMotions()g.bezierGrainUtil:clearAll()a:removeEffectCache()a:removeRes()super.dispose(a)end
function removeRes(a)g.assetManager:removeRes"discover/baoxiangzadiTX_up"g.assetManager:removeRes"discover/baoxiangzadiTX_down"g.assetManager:removeRes"discover/guaiwuqiehuanTX"g.assetManager:removeRes"discover/yaoqianshuTX"g.assetManager:removeRes"discover/baojiTX"g.assetManager:removeRes"discover/jiaofeiTX_yinbi"g.assetManager:removeRes"discover/jiaofeiTX_jingyan"g.assetManager:removeRes"discover/jiaofeiTX_baoshi"g.assetManager:removeRes"discover/qiyuTX_bao"g.assetManager:removeRes"discover/qiyuTX_bao2"g.assetManager:removeRes"discover/qiyuTX_qiyu"end
function ctor(a)super.ctor(a)a:loadRes()a._effect_cache={}a._roll_timer_table={}end
function loadRes(a)g.assetManager:loadRes"discover/baoxiangzadiTX_up"g.assetManager:loadRes"discover/baoxiangzadiTX_down"g.assetManager:loadRes"discover/guaiwuqiehuanTX"g.assetManager:loadRes"discover/yaoqianshuTX"g.assetManager:loadRes"discover/baojiTX"g.assetManager:loadRes"discover/jiaofeiTX_yinbi"g.assetManager:loadRes"discover/jiaofeiTX_jingyan"g.assetManager:loadRes"discover/jiaofeiTX_baoshi"g.assetManager:loadRes"discover/qiyuTX_bao"g.assetManager:loadRes"discover/qiyuTX_bao2"g.assetManager:loadRes"discover/qiyuTX_qiyu"end
_B(_M,"removeEffectCache",3693,"initEffectCache",5438,"getShakeAction",7472)
function initMovedBackGround(a,b,c,d)if not b or not d then return end c=false local e=1 local f=1 local h=b:getSize()local i=0 local j=1 local k=-a._per_move_speed*j b:stopAllActions()local l=ccp(0,0)local m=0 if g.layerManager.is_need_selfAdaptation_bg then local n=g.config.designSize local o=n.width*g.layerManager.selfAdaptation_scaleX m=(n.width-o)/2 l.x=l.x+m end local p=function(c)local e=a:initBackGroundLayout(d)local f=e:getSize()b:addChild(e,i)e:setPosition(l)l.x=l.x+f.width return e end local q={}local r local s local t if c then s=function(c)if not c then return end local d=c:getSize()local e=c:getPositionX()+d.width*2-math.abs(b:getPositionX())if e>0 then local f=e/a._per_move_speed local g=CCDelayTime:create(f)local h=CCCallFunc:create(function()s(c)end)local i=CCArray:create()i:addObject(g)i:addObject(h)c:runAction(CCSequence:create(i))else c:removeFromParentAndCleanup(true)end end t=function(c)if not c then return end local d=c:getSize()local e=d.width if g.layerManager.is_need_selfAdaptation_bg then e=e+m*2 end local f=c:getPositionX()+e-math.abs(b:getPositionX())if f<=0 then local h=p()r(h)else local i=f/a._per_move_speed local j=CCDelayTime:create(i)local k=CCCallFunc:create(function()t(c)end)local l=CCArray:create()l:addObject(j)l:addObject(k)c:runAction(CCSequence:create(l))end end r=function(c)if not c then return end local d=c:getSize()local e=d.width if g.layerManager.is_need_selfAdaptation_bg then e=e+m*2 end local f=c:getPositionX()+e-math.abs(b:getPositionX())local h=f/a._per_move_speed local i=CCDelayTime:create(h)local j=CCCallFunc:create(function()t(c)end)local k=CCArray:create()k:addObject(i)k:addObject(j)local l=(f+d.width)/a._per_move_speed local n=CCDelayTime:create(l)local o=CCCallFunc:create(function()s(c)end)local p=CCArray:create()p:addObject(n)p:addObject(o)local q=CCArray:create()q:addObject(CCSequence:create(k))q:addObject(CCSequence:create(p))c:runAction(CCSpawn:create(q))end end for u=1,f do local v=p()if r then r(v)end end end
function playBackGroundMoveAction(a,b,c)if not b then return end b:stopAllActions()end
function initBackGroundLayout(a,b)if not b then return end local c=Layout:create()local d=CCSize(g.config.fixSize.width,g.config.fixSize.height)local e=g.databaseManager.battleBackgroundReader:getRowById(b)local f="gameImage/sceneBg/"local h=e.pic h=h..".jpg"local i=CCSprite:create(f..h)d.width=i:getContentSize().width local j=g.config.fixSize.width*.5 local k=640*.5 local l=ccp(j,k)if#e.pic_location>0 then l.x=l.x+e.pic_location[1]l.y=l.y+e.pic_location[2]end c:addNode(i)i:setPosition(l)if false then for m=1,2 do local n="layer_"..m if e[n]then h=e[n]..".png"i=CCSprite:create(f..h)d.width=math.max(d.width,i:getContentSize().width)l=ccp(j,k)if#e[n.."_location"]>0 then l.x=l.x+e[n.."_location"][1]l.y=l.y+e[n.."_location"][2]end local o=e[n.."_factor"]or 1 c:addNode(i)i:setPosition(l)i:setZOrder(m)end end end c:setSize(d)return c end
function getTipFlyPanel(a,b,c)if b and b>0 and c then local d=g.baseJsonUI:new"UI_explore_flow"local e=d:getUIByName"Label_word1"local f=d:getUIByName"Label_exp"e:setText(string.format("%s+",lang"exp"))f:setText(tostring(b))local h=d:getUIByName"Label_word2"local i=d:getUIByName"Label_copper"local j=""local k local l=1 for m,n in pairs(c)do local o=g.priceIconFactory:getPriceNameByTypeAndID(m)local p=string.format("%s+ %s",o,n)if l>1 then if k then k=string.format("%s    %s",k,p)else k=string.format("%s",p)end else j=string.format("%s",p)end l=l+1 end h:setText(j)i:setText((k or""))local q=d:getSize()local r=d:getUIByName"Panel_get"local s=d:getUIByName"Image_bg"local t=5 local u=5 local v=CCSize(0,q.height)local w=e:getContentSize()local x=w.width*.5 local y=v.height*.5 e:setPosition(ccp(x,y))x=x+w.width*.5+t f:setPosition(ccp(x,y))w=h:getContentSize()x=x+f:getContentSize().width+u+w.width*.5+t h:setPosition(ccp(x,y))x=x+w.width*.5+t+u i:setPosition(ccp(x,y))v.width=x+i:getContentSize().width r:setContentSize(v)local z=CCSize(v.width+100,q.height)r:setPosition(ccp((z.width-v.width)*.5,0))s:setSize(z)d:setPosition(ccp(568-z.width*.5,400+q.height*.5))return d end end
function getGetValueFlyEffect(a,b)local c=CCArray:create()local d=.8 local e=.4 local f=100 local g=CCArray:create()g:addObject(CCDelayTime:create(e))g:addObject(CCMoveBy:create(d/2,ccp(0,f)))local h=CCSpawn:createWithTwoActions(CCSequence:create(g),CCSequence:createWithTwoActions(CCDelayTime:create(d/2+e/2),CCFadeOut:create(d/2)))c:addObject(h)c:addObject(CCCallFunc:create(function()if b then b()end end))local i=CCSpeed:create(CCSequence:create(c),1)return i end
_B(_M,"createArmature",7868)
function playDropExpAndCopperEffect(a,b,c,d,e)if true then return end end
function playDropExpAndCopperFlyEffect(a,b,c,d,e)if e then e()end if true then return end end
function playResouceRollEffect(a,b,c,d)if not b then if d then d()end return end c=c or 0 local e=tonumber(b:getStringValue())or 0 local f=e+c if not tolua.isnull(b)then b:setText(tostring(f))end if d then d()end if true then return end end
function removeRollTimer(a)if a._roll_timer_table then for b,c in pairs(a._roll_timer_table)do g.timerManager:removeTimer(b)end end a._roll_timer_table=nil end
function playHurtGuangEffect(a,b)if not b then return end math.randomseed(os.clock())local c=math.random(-20,20)local d=math.random(-45,45)local e=b.panel local f=b.pos or ccp(0,0)local g=b.call_back local h=b.zorder f=ccp(f.x,f.y+c)if e then local i=a:createArmature("yaoqianshuTX",e,f,h,nil,g,.5)i:setScale(1.8)i:setRotation(d)end end
function playMajorHeroAttackEffect(a,b,c,d,e,f)a._hero_is_move=false if e then e(d)end if f then f()end if true then return end end
function playMajorHeroBackEffect(a,b,c)a._hero_is_move=false if c then c()end if true then return end end
function playEnemyHurtEffect(a,b,c,d)if d then d()end if true then return end end
function playNewBossEffect(a,b,c,d,e,f)a:playMajorHeroMoveEffect(b,d,e)a:playEnemyDeathEffect(c,nil,f)end
function playMajorHeroMoveEffect(a,b,c,d)if not b then return end b:playMove()local e=3000 local f=ccp(b:getPosition())local h=ccp(-50,f.y)local i=g.config.fixSize.width-f.x local j=f.x-h.x local k=CCMoveTo:create(i/e,ccp(g.config.fixSize.width,f.y))local l=CCCallFunc:create(function()b:setPosition(h)end)local m=j/e local n=CCArray:create()n:addObject(CCMoveTo:create(m,f))local o=CCArray:create()o:addObject(CCDelayTime:create(m*.3))o:addObject(CCCallFunc:create(function()if d then d()end end))n:addObject(CCSequence:create(o))local p=CCSpawn:create(n)local q=CCCallFunc:create(function()b:normal()if c then c()end end)local r=CCArray:create()r:addObject(k)r:addObject(l)r:addObject(p)r:addObject(q)b:runAction(CCSequence:create(r))end
function playEnemyDeathEffect(a,b,c,d)if c then c()end if d then d()end if true then return end end
function getAventureBtnAction(a,b)local c=CCArray:create()c:addObject(CCScaleTo:create(.08,1.5))c:addObject(CCScaleTo:create(.08,.9))c:addObject(CCScaleTo:create(.02,1))c:addObject(CCCallFunc:create(function()if b then b()end end))return CCSequence:create(c)end end)
_R("game/modules/discover/elite/DiscoverEliteHeroCell",function(...) module(...,_SU"BaseListViewCell",_PS)_index=nil _data=nil
_B(_M,"ctor",7615,"createTabEvent",2663,"createTabSound",1996,"setData",3635)
function setStatus(a)
a.lb_name:setText(a._data.name)
a.lb_name:setColor(ccc3(0xfe,0xe5,0xb7))
a:addItemIcon(a._data.dbItem.hero_id)
g.util:shader(a.img_icon,0,true)
a.img_lock:setVisible(true)
if a._data.isActivate==true then
if a._data.isOpen==true then
if a._data.openLevel<=g.mainData.userdata.level then
if a._data.isPass==true then
a.img_lock:setVisible(false)
elseif a._data.isCurrent==true then
a.img_lock:setVisible(false)
end
else
a.lb_lock:setText(string.format(lang("translate_714"),a._data.openLevel))
a.lb_name:setColor(ccc3(0xbe,0xbe,0xbe))
g.util:shader(a.img_icon,1,true)
end
else
local b=g.databaseManager.discoverEliteReader:getRowById(a._data.dbItem.pre_elite_id)
local c=g.databaseManager.heroReader:getRowById(b.hero_id).name
a.lb_lock:setText(string.format(lang("dota_tip_1"),c))
a.lb_name:setColor(ccc3(0xbe,0xbe,0xbe))
g.util:shader(a.img_icon,1,true)
end
else
a.lb_lock:setText(string.format(lang("translate_1822"),a._data.dbItem.pre_id))
a.lb_name:setColor(ccc3(0xbe,0xbe,0xbe))
g.util:shader(a.img_icon,1,true)
end
end
_B(_M,"addItemIcon",6025)
function setSelected(a)
a.img_choose:setVisible(true)
sendNotification(g.noteConst.NOTE_DISCOVER_ELITE_SELECTED,a._data)
end
_B(_M,"cancelSelected",611,"dispose",224) end)
_R("game/modules/discover/elite/DiscoverEliteItem",function(...) module(...,seeall("lib.Class"),_PS)
isPass=nil
isCurrent=nil
isOpen=nil
isActivate=nil
name=nil
all_pic=nil
heroDb=nil
_B(_M,"ctor",950)
function initData(a,b,c,d,e,f)
a.dbItem=b
a.isPass=c
a.isCurrent=d
a.isOpen=e
a.isActivate=f
a.openLevel=b.open_level
a.heroDb=g.databaseManager.heroReader:getRowById(b.hero_id)
a.name=a.heroDb.name
a.all_pic=a.heroDb.all_pic
a.condition_str=a:getConditionStr()
end
_B(_M,"getConditionStr",7119,"setPass",802,"setCurrent",2515) end)
_R("game/modules/discover/elite/DiscoverElitePanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
DiscoverEliteHeroCell=_RM"discover.elite.DiscoverEliteHeroCell"
DiscoverEliteRewardCell=_RM"discover.elite.DiscoverEliteRewardCell"
DiscoverProxy=_RM"discover.DiscoverProxy"
discoverEliteData=nil
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=DiscoverProxy:ins()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
_B(_M,"dataReady",2353)
function addNoter(a)
if not hasNotification(g.noteConst.NOTE_DISCOVER_ELITE_SELECTED,a)then
regNotification(g.noteConst.NOTE_DISCOVER_ELITE_SELECTED,a.onSelected,a)
end
if not hasNotification(g.noteConst.NOTE_DISCOVER_ELITE_ATTACK_TIMES_CHG,a)then
regNotification(g.noteConst.NOTE_DISCOVER_ELITE_ATTACK_TIMES_CHG,a.setAttackTimes,a)
end
end
function removeNoter(a)
if hasNotification(g.noteConst.NOTE_DISCOVER_ELITE_SELECTED,a)then
removeNotification(g.noteConst.NOTE_DISCOVER_ELITE_SELECTED,a)
end
if hasNotification(g.noteConst.NOTE_DISCOVER_ELITE_ATTACK_TIMES_CHG,a)then
removeNotification(g.noteConst.NOTE_DISCOVER_ELITE_ATTACK_TIMES_CHG,a)
end
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_explore_elite")
a.lb_title=a.panel:getUIByName("Label_title")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_condition=a.panel:getUIByName("Label_reward1")
a.lb_times=a.panel:getUIByName("Label_leftTimes")
a.bt_addition=a.panel:getUIByName("Button_plus")
a.listview_reward=a.panel:getUIByName("ListView_reward2")
a.bt_battle=a.panel:getUIByName("Button_battle")
a.pn_sweep=a.panel:getUIByName("Panel_sweep")
a.bt_battle2=a.panel:getUIByName("Button_battle2")
a.bt_sweep=a.panel:getUIByName("Button_sweep")
a.listview=a.panel:getUIByName("ListView_3")
a.img_down=a.panel:getUIByName("Image_down")
a.img_up=a.panel:getUIByName("Image_up")
a.panel_locatin=a.panel:getUIByName("Panel_locatin")
a.bt_battle:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.bt_battle2:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.bt_sweep:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
g.util.addLabelStroke(a.lb_title,ccc3(0x2d,0x1a,0x08))
a:addWidget(a.panel)
a:setOutSideClose(true)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Button_plus"]=function()a:buyTimes()end
b["Button_battle"]=function()a:battle()end
b["Button_battle2"]=function()a:battle()end
b["Button_sweep"]=function()
if a.proxy:getEliteAttackTimes()+a.proxy:getCanBuyTimes()>0 then
g.moduleManager.open(g.panelNameConst.discoverEliteSweepChooseNumPanel,a.discoverEliteData)
else
g.alertSuspend:showAlert(lang("translate_1189"))
end
end
return b
end
_B(_M,"createTabSound",5103)
function _init(a)
a._listViewHeroAdapter=ListViewWithBaseCellAdapter:new()
a._listViewHeroAdapter:regUI(a.listview,DiscoverEliteHeroCell,150,0,0,135,0)
a._listViewHeroAdapter:regScorllViewEventCb(a.heroCellArrow,a)
a._listViewRewardAdapter=ListViewWithBaseCellAdapter:new()
a._listViewRewardAdapter:regUI(a.listview_reward,DiscoverEliteRewardCell,70,0,0,70,0)
end
function _update(a)
a:setAttackTimes()
a._listViewHeroAdapter:resetData(a.proxy:getEliteData())
a:selectedCurrent()
end
_B(_M,"fixedTimeRefreshView",177,"selectedCurrent",6391)
function onSelected(a,b)
local c=b.data
a:battleButtonStatus(c)
if a.discoverEliteData then
if a.discoverEliteData.dbItem.id==c.dbItem.id then return end
end
a.discoverEliteData=c
a:setHeroBg(c.dbItem.hero_id)
a.lb_name:setText(c.name)
a._listViewRewardAdapter:resetData(c.dbItem.reward)
a.lb_condition:setText(c.condition_str)
a:removeHeroSound()
a:playHeroSound(c.dbItem.hero_id)
end
_B(_M,"getDefaultSound",5428,"playHeroSound",3407,"removeHeroSound",2585)
function setHeroBg(a,b)
if a.heroArmature==nil then
local c=g.databaseManager.heroReader:getRowById(b)
if a.discoverEliteData.dbItem.spine_offset_id then
a.heroArmature=g.spineSpriteManager:getLihuiOffsetSprite(a.discoverEliteData.dbItem.spine_offset_id)
a.panel_locatin:addChild(a.heroArmature)
else
local d={type=g.modelConst.MT_NPC,motion_id=c.motion_id,npcData={},is_scale=c.is_scale}
a.heroArmature=g.actionDisplayManager:getActionSprite(d)
a.panel_locatin:addNode(a.heroArmature)
a.heroArmature:setScale(1.5)
end
else
a.heroArmature:dispose()
a.heroArmature:removeFromParentAndCleanup(true)
a.heroArmature=nil
a:setHeroBg(b)
end
end
_B(_M,"setAttackTimes",1401)
function battleButtonStatus(a,b)
if b.isOpen and b.openLevel<=g.mainData.userdata.level then
if b.isPass then
a.pn_sweep:setVisible(true)
a.bt_battle:setVisible(false)
else
a.pn_sweep:setVisible(false)
a.bt_battle:setVisible(true)
a.bt_battle:setTouchEnabled(true)
g.util:shader(a.bt_battle,0,false)
end
else
a.pn_sweep:setVisible(false)
a.bt_battle:setVisible(true)
a.bt_battle:setTouchEnabled(false)
g.util:shader(a.bt_battle,1,false)
end
end
_B(_M,"heroCellArrow",5556)
function battle(a)
if a.proxy:getEliteAttackTimes()>0 then
a:removeHeroSound()
a.proxy:eliteAttack(a.discoverEliteData.dbItem.id)
else
g.alertSuspend:showAlert(lang("dota_strongh_cell_no_attack_times"))
end
end
function buyTimes(a)
local b=a.proxy:getCanBuyTimes()
if b>0 then
g.moduleManager.open(g.panelNameConst.discoverEliteQuickBuyPanel,b)
else
if g.mainData.userdata.vip==g.databaseManager.vipReader:getMaxVipLevel()then
g.alertSuspend:showAlert(lang("dota_tip_4"))
return
end
local c=function()g.moduleManager.open(g.panelNameConst.vipPanel)end
local d={
cancelCb=nil,
sureCb=c,
tip1=lang("dota_buy_attack_tip4"),
tip2=string.format(lang("dota_buy_vip")),
cancelBtnText=lang("dota_buy_vip_think"),
sureBtnText=lang("dota_buy_vip_recharge")
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,d)
end
end
_B(_M,"backPanel",1006)
function dispose(a)
super.dispose(a)
a:removeNoter()
a:removeHeroSound()
a.discoverEliteData=nil
a.panel=nil
a._listViewHeroAdapter:dispose()
a._listViewRewardAdapter:dispose()
a.proxy=nil
if a.heroArmature then
a.heroArmature:dispose()
a.heroArmature:removeFromParentAndCleanup(true)
a.heroArmature=nil
end
sendNotification(g.noteConst.NOTE_DISCOVER_ELITE_RED_POINT)
sendNotification(g.menuConst.NOTE_CAMPAIGN_CLEAR_STATE,{key=g.menuConst.MAIN_TIPS_MENU_DISCOVER_ELITE})
end
function getName(a)return g.panelNameConst.discoverElitePanel end end)
_R("game/modules/discover/elite/DiscoverEliteQuickBuyPanel",function(...) module(...,_SU"BasePanel",_PS)
PageNavigator=_RU"PageNavigatorUI"
DiscoverProxy=_RM("discover.DiscoverProxy"):ins()
_B(_M,"ctor",3263,"init",4330,"initPanel",8159,"initPanelData",2467)
function setBuyNum(a,b)
a.numLab:setText(b)
a.tmpData.addNum=b
a.tmpData.cost=DiscoverProxy:getCurrentBuyPrice(b)
a.costLab:setText(a.tmpData.cost)
if a.tmpData.cost>g.mainData.userdata.gold then
a.costLab:setColor(ccc3(0xfe,0x1a,0x0e))
else
a.costLab:setColor(ccc3(0xff,0xff,0xff))
end
end
function createTabEvent(a)
local b={}
b["Button_buy"]=
function()
if a.tmpData.cost>g.mainData.userdata.gold then
local b={
cancelCb=nil,
sureCb=function()g.moduleManager.open(g.panelNameConst.vipPanel)end,
tip1=lang("world_team_23"),
tip2=lang("translate_930"),
cancelBtnText=lang("ui_560"),
sureBtnText=lang("ui_1880")
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,b)
else
DiscoverProxy:buyDiscoverTimes(a.tmpData.addNum,a.tmpData.cost)
end
end
b["Button_cancel"]=
function()
a:close()
end
b["Button_add10"]=
function()
a:addTen()
end
b["Button_reduce10"]=
function()
a:reduceTen()
end
return b
end
_B(_M,"createTabSound",5112,"addTen",3436,"reduceTen",3437)
function getName(a)return g.panelNameConst.discoverEliteQuickBuyPanel end
_B(_M,"clear",221) end)
_R("game/modules/discover/elite/DiscoverEliteRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",223,"setData",2506)
function createIcon(a,b)
if a.icon==nil then
a.icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_3,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a.icon)
a:setSize(a.icon:getSize())
else
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
a:createIcon(b)
end
end
_B(_M,"dispose",224) end)
_R("game/modules/discover/elite/DiscoverEliteSweepChooseNumPanel",function(...) module(...,_SU"baseSweep.BaseSweepChooseNumPanel",_PS)
PageNavigator=_RU"PageNavigatorUI"
DiscoverProxy=_RM("discover.DiscoverProxy"):ins()
function initData(a,b)
a.initData=b
a.tmpData={}
a.isIgnoreGold=g.mainData.configData:getConfig("discoverEliteSweepGoldIgnore")
a.restNum=DiscoverProxy:getEliteAttackTimes()
end
_B(_M,"addNoter",2,"removeNoter",2,"getJsonName",29,"initExtendUI",5023)
function initPanelData(a)
local b=DiscoverProxy:getCanBuyTimes()+a.restNum
a.pageNavigator:regPageInfo(b,1)
a:setChooseNum(1)
end
function setChooseNum(a,b)
a.numLab:setText(b)
a.allNum=b
local c=0
if b>a.restNum then
c=b-a.restNum
end
a.tmpData.cost=DiscoverProxy:getCurrentBuyPrice(c)
a.costLab:setText(a.tmpData.cost)
if c>0 then
a.numLab:setColor(ccc3(0xfe,0x1a,0x0e))
else
a.numLab:setColor(ccc3(0xff,0xff,0xff))
end
end
_B(_M,"createTabEvent",3089)
function createTabSound(a)
local b=super.createTabSound(a)
b["Button_check"]=g.soundConst.SOUND_SELECTED
return b
end
_B(_M,"checkHandler",2075)
function confirmHandler(a)
if a.tmpData.cost>g.mainData.userdata.gold then
local b={
cancelCb=nil,
sureCb=function()g.moduleManager.open(g.panelNameConst.vipPanel)end,
tip1=lang("world_team_23"),
tip2=lang("translate_930"),
cancelBtnText=lang("ui_560"),
sureBtnText=lang("ui_1880")
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,b)
else
local c=0
if a.allNum>a.restNum then
c=a.allNum-a.restNum
end
if not a.isIgnoreGold and c>0 then
local d=
function()
DiscoverProxy:buyAndSweepElite(a.initData,a.allNum,c,a.tmpData.cost)
end
local e={sureCb=d,tip1=string.format(lang("translate_1193"),a.tmpData.cost),spendNum=a.tmpData.cost}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,e)
else
DiscoverProxy:buyAndSweepElite(a.initData,a.allNum,c,a.tmpData.cost)
end
end
end
function getName(a)return g.panelNameConst.discoverEliteSweepChooseNumPanel end
function clear(a)
g.mainData.configData:setConfig("discoverEliteSweepGoldIgnore",a.isIgnoreGold)
a:removeNoter()
super.clear(a)
end end)
_R("game/modules/discover/elite/DiscoverEliteSweepItem",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
DropItemCell_sweep=_RM"copy.common.DropItemCell_sweep"
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_explore_elite_sweep_item")
a:addChild(a.panel)
a.orderLab=a.panel:getUIByName("Label_order")
a.itemLVA=ListViewWithBaseCellAdapter:new()
a.itemLVA:regUI(a.panel:getUIByName("ListView_item"),DropItemCell_sweep,80,20)
g.util.addLabelStrokeHex(a.orderLab,"7a0700",1)
end
_B(_M,"setData",5404,"clearData",222,"dispose",2249) end)
_R("game/modules/discover/elite/DiscoverEliteSweepPanel",function(...) module(...,_SU"baseSweep.BaseSweepPanel",_PS)DiscoverProxy=_RM("discover.DiscoverProxy"):ins()
function initData(a)a.proxy=DiscoverProxy:ins()a.mainData={}a.dataLen=0 a._isComplete=false end
function initConst(a)local b={}b.LISTVIEW_LEN=150 b.LISTVIEW_GAP=3 b.BaseSweepItem=require"game.modules.discover.elite.DiscoverEliteSweepItem"b.BaseSweepTotleItem=require"game.modules.discover.elite.DiscoverEliteSweepItem"a.const=b end
function addNoter(a)regNotification(g.noteConst.NOTE_DISCOVER_ELITE_SWEEP_STATE,a.onSweepStateChg,a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_DISCOVER_ELITE_SWEEP_STATE,a)end
_B(_M,"initExtendUI",2,"getJsonName",28,"onSweepStateChg",7559,"clear",4054)
function getName(a)return g.panelNameConst.discoverEliteSweepPanel end end)
_R("game/modules/discover/elite/fight/DiscoverCopyFightSceneTips",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",130)
function getTipsTypeAndValue(a)
local b=a._eliteDto.dbItem.fight_tips_type
local c=0
if b==1 then
elseif b==2 then
c=a:_getLessBleedPercent()
elseif b==3 then
c=a:_getCurRound()
elseif b==4 then
c=a:_getLessHeroNum()
else
Logger.showFatal("没有识别的副本的奖励条件类型")
end
return{type=b,value=c}
end
function _initlayout(a)
a._layout=g.baseJsonUI:new("UI_cuplicate_battle")
a:addChild(a._layout)
a._layout:addEvent(a:_createTabEvent())
a._wordLblUI=a._layout:getUIByName("Label_word")
a._bgImg=a._layout:getUIByName("Image_bg")
a._bgTitle=a._layout:getUIByName("Image_title")
a._wordLblUI:setText("")
a._lblContainer=Layout:create()
a._bgImg:addChild(a._lblContainer)
a._lblContainer:setPosition(ccp(a._wordLblUI:getPositionX(),-10))
a.button_out=a._layout:getUIByName("Button_out")
a.button_in=a._layout:getUIByName("Button_in")
a.image_titleBg=a._layout:getUIByName("Image_titleBg")
a.image_x,a.image_y=a.image_titleBg:getPosition()
a._bgTitle:loadTexture("jsonUI/publicSource/word/public_word_buddy_tongguantiaojian.png")
end
function setData(a,b,c)
a._fightScene=c
a._eliteDto=b.elite_data
a:_refreshLbl()
local d=a._lines*20+20+(a._lines-1)*5
a._bgImg:setSize(CCSize(a._bgImg:getSize().width,d))
a.button_out:setVisible(false)
end
_B(_M,"_createTabEvent",4384,"showView",8052,"refreshLayout",133,"_refreshLbl",8304)
function _groupLine1Tips(a)
local b=a._eliteDto.dbItem.fight_tips_type
local c=""
if b==1 then
c=lang("translate_1819")
elseif b==2 then
c=string.format("%s%d%%",lang("shen_18"),a:_getLessBleedPercent())
elseif b==3 then
if a:_getMaxRound()then
c=string.format("%s%d/%d",lang("shen_20"),a:_getCurRound(),a:_getMaxRound())
else
c=string.format(lang("shen_20"))
end
elseif b==4 then
c=string.format("%s%d",lang("translate_1820"),a:_getLessHeroNum())
else
Logger.showFatal("没有识别日常副本的类型")
end
a._lines=a._lines+1
return c or""
end
function _groupLine2Tips(a)
local b=""
b=b or""
if b~=""then
a._lines=a._lines+1
end
return b
end
function _groupLine3Tips(a)
local b=""
local c=a._eliteDto.dbItem
local d=c.fight_tips_type or 0
if d==1 then
elseif d==2 then
local e=math.floor(c.data_1/10000*100)
local f=a:_getLessBleedPercent()
local g=""
if f>=e then
g=string.format("%d%%",e)
else
g=string.format("<tp=1,c=ff0000,fs=20>%d%%@|",e)
end
b=string.format(c.reward_word,g)
elseif d==3 then
local h=c.data_2
local i=tonumber(a:_getCurRound())
local j=""
if i<=h then
j=tostring(h)
else
j=string.format("<tp=1,c=ff0000,fs=20>%d@|",h)
end
b=string.format(c.reward_word,j)
elseif d==4 then
local k=c.data_2
local l=tonumber(a:_getLessHeroNum())
local m=""
if l<=k then
m=tostring(k)
else
m=string.format("<tp=1,c=ff0000,fs=20>%d@|",k)
end
b=string.format(c.reward_word,m)
else
Logger.showFatal("没有识别的副本的通关条件类型"..d)
end
b=b or""
if b~=""then
a._lines=a._lines+1
end
return b
end
_B(_M,"_getDemagePercent",653)
function _getLessHeroNum(a)return a._fightScene:getLessHeroNum_daily()end
_B(_M,"_getLessBleedPercent",1340,"_getEnemyLessBleedPercent",3402,"_getCurRound",652,"_getMaxRound",654,"createInstance",239,"dispose",224) end)
_R("game/modules/discover/sweep/DiscoverSweepDto",function(...) module(...,seeall("lib.Class"),_PS)
function ctor(a)
a.drops={}
a.copper=0
a.costEnergy=0
a.exp=0
a.progress=0
local b=getmetatable(a)or{}
b.__add=union
setmetatable(a,b)
end
function parseData(a,b,c,d)
a.progress=c
a.drops=a:groupDrops(b.kill_reward)
a.fail=false
a.is_boss=d
if d then
a.costEnergy=0
a.exp=0
a.copper=0
if not b.new then
a.fail=true
end
else
a.costEnergy=-tonumber(b.sub_energy)
local e=g.databaseManager.discoverConfigReader:getDiscoverConfig()
local f=e["tap_exp_level"]
local h=e["tap_exp"]
local i=g.mainData.userdata.level
a.exp=(h+f*i)*b.damage
local j=g.mainData.userdata.level
local k=e["tap_reward_before"]
if k then
for l,m in pairs(k)do
local n=m[1]
if n==g.priceTypeConst.COPPER then
local o=m[2]
local p=m[3]
local q=(o+p*j)*b.damage
a.copper=q
break
end
end
end
end
end
_B(_M,"groupDrops",6073)
function union(a,b)
print("llll-=---0-0-0setmatetable success")
a.copper=a.copper+b.copper
a.costEnergy=a.costEnergy+b.costEnergy
a.exp=a.exp+b.exp
local c=a.drops
for d,e in ipairs(b.drops)do
c[#c+1]=e
end
a.drops=mergeRewards(c)
return a
end
_B(_M,"mergeRewards",7072) end)
_R("game/modules/discover/sweep/DiscoverSweepItem",function(...) module(...,_SU"BaseListViewCell",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"DropItemCell_sweep=_RM"copy.common.DropItemCell_sweep"DiscoverSweepProxy=_RM"discover.sweep.DiscoverSweepProxy"_nameLbl=nil _timesLbl=nil _expNumLbl=nil _copperNumLbl=nil _energyNumLbl=nil _listViewAdapter=nil _noDropLbl=nil
function ctor(a)super.ctor(a)a._proxy=DiscoverSweepProxy:ins()a._item=g.baseJsonUI:new"UI_explore_saoDangItem"a:addChild(a._item)a._timesLbl=a._item:getUIByName"Label_saoDangItemCiShu"a._expNumLbl=a._item:getUIByName"Label_saoDangItemExpValue"a._copperNumLbl=a._item:getUIByName"Label_saoDangItemGold"a._energyNumLbl=a._item:getUIByName"Label_saoDangItemNaili"a._noDropLbl=a._item:getUIByName"Label_noItem"a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._item:getUIByName"ListView_saoDangItemItem",DropItemCell_sweep,80,20)a._copperNumLbl:setText"0"a._noDropLbl:setText(lang"shen_62")end
function setData(a,b,c)if a._lastDataRef==b and a._lastIndex==c and b~=nil then return end a._lastDataRef=b a._lastIndex=c super.setData(a,b,c)a._curIndex=c local d=b.exp a._expNumLbl:setText(tostring(d))a._timesLbl:setText(string.format(lang"shen_147",b.progress))local e=b.drops or{}local f=b.copper if#e==0 then if b.fail then a._noDropLbl:setText(lang"translate_1372")else a._noDropLbl:setText(lang"ui_526")end a._noDropLbl:setVisible(true)else a._noDropLbl:setVisible(false)end a._listViewAdapter:resetData(e)a._copperNumLbl:setText(f)a._energyNumLbl:setText(b.costEnergy)local g=a._listViewAdapter:getShowAllCell()local h={}for i,j in ipairs(g)do local k=j:getItemContainer()k:setVisible(true)k:stopAllActions()h[i]=k end if true then return end end
_B(_M,"showMotion",558,"clearData",2337) end)
_R("game/modules/discover/sweep/DiscoverSweepItem_total",function(...) module(...,_SU"BaseListViewCell",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"DropItemCell_sweep=_RM"copy.common.DropItemCell_sweep"DiscoverSweepProxy=_RM"discover.sweep.DiscoverSweepProxy"_nameLbl=nil _timesLbl=nil _expNumLbl=nil _copperNumLbl=nil _listViewAdapter=nil _noDropLbl=nil
function ctor(a)super.ctor(a)a._proxy=DiscoverSweepProxy:ins()a._item=g.baseJsonUI:new"UI_explore_saoDangTotal"a:addChild(a._item)a._expNumLbl=a._item:getUIByName"Label_exp"a._copperNumLbl=a._item:getUIByName"Label_copper"a._noDropLbl=a._item:getUIByName"Label_noItem"a._titleMotionContainer=a._item:getUIByName"Image_title"a._energyNumLbl=a._item:getUIByName"Label_naili"a._bgImg=a._item:getUIByName"Image_bg"a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._item:getUIByName"ListView_21",DropItemCell_sweep,80,20)a._copperNumLbl:setText"0"a._noDropLbl:setText(lang"shen_62")end
function setData(a,b,c)if a._lastDataRef==b and a._lastIndex==c and b~=nil then return end a._lastDataRef=b a._lastIndex=c super.setData(a,b,c)b=b.data local d=b.exp a._expNumLbl:setText(tostring(d))local e=b.drops or{}local f=b.copper if#e==0 then a._noDropLbl:setVisible(true)else a._noDropLbl:setVisible(false)end a._listViewAdapter:resetData(e)a._copperNumLbl:setText(f)a._energyNumLbl:setText(b.costEnergy)if true then return end end
_B(_M,"showMotion",558,"clearData",2337) end)
_R("game/modules/discover/sweep/DiscoverSweepPanel",function()return function(...) module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"DiscoverSweepItem=_RM"discover.sweep.DiscoverSweepItem"DiscoverSweepItem_total=_RM"discover.sweep.DiscoverSweepItem_total"DiscoverSweepProxy=_RM"discover.sweep.DiscoverSweepProxy"TX_URL1="copy/saodangtubiaoTX"wupinhuode_huodejiangli_down1="gainItem/wupinhuode_huodejiangli_down1"TemplateItem=_RS"item.TemplateItem"DiscoverSweepDto=_RM"discover.sweep.DiscoverSweepDto"_panel=nil _data=nil _listViewAdapter=nil _needAddNum=nil _send_success=nil _bag_update=nil
function ctor(a,b,c)g.assetManager:loadRes(TX_URL1)g.assetManager:loadRes(wupinhuode_huodejiangli_down1)a._proxy=DiscoverSweepProxy:ins()super.ctor(a,b)a._panel=nil a._data=c.data a._totalData={}a:_initLayout()a:setBlackBg()g.mainData.userdata:bindSetter("level",a._levelChange,a)a:addNoter()end
_B(_M,"_levelChange",110,"_lvupPanelClose",786)
function addNoter(a)regNotification(g.noteConst.LEVELREWARD_CLOSE_PANEL,a._lvupPanelClose,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)end
function removeNoter(a)removeNotification(g.noteConst.LEVELREWARD_CLOSE_PANEL,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end
function _initLayout(a)a._panel=g.baseJsonUI:new"UI_explore_saoDang"a:addWidget(a._panel)a._panel:addEvent(a:_createTabEvent())a._panel:addTouchBeginSoundMap(a:_createTabSound())a._completeBtn=a._panel:getUIByName"Button_done"a._completeBtn:enableTitleStroke(ccc3(0,0,0),1,true)a._completeBtn:setTitleText(lang"shen_148")a._isComplete=false a._titleLbl=a._panel:getUIByName"Label_title"a._titleLbl:setText(lang"shen_65")g.util.addLabelStroke(a._titleLbl,ccc3(0x2d,0x1a,0x08))a:_initListView()end
function _recircleTimer(a)a:_clearTimer()if a._pauseSweep or a._isComplete then return end if a._proxy:checkCanSweep(false)then if a._send_success then a:_reSweep()end else a:_sweepEnd()end end
function _sweepEnd(a)a:_clearTimer()if a._isComplete then return end a._isComplete=true a._bag_update=nil a._send_success=nil a._completeBtn:setTitleText(lang"shen_149")a:_addData{isTotal=true,data=a:_overlapTotalRewards()}a:setOutSideClose(true,true)end
_B(_M,"_overlapTotalRewards",4133,"_clearTimer",5851)
function _reSweep(a)a:_clearTimer()if a._pauseSweep or a._isComplete then return end local b=false if g and g.timerManager then a._sweepWatchdogTimerId=g.timerManager:addTimer(3.0,function()if b then return end b=true a:_clearTimer()if not a._isComplete and a._sweepEnd then a:_sweepEnd()end end,nil,1)end local function c(c,d)if b then return end b=true a:_clearTimer()if not a or tolua.isnull(a)then return end if not c then a:_sweepEnd()return end if not a._addHistoryData then return end a._send_success=true a._bag_update=true a:_addHistoryData(c)a:_addData(c)if d then a:_sweepEnd()else a:_recircleTimer()end end a._send_success=nil a._bag_update=nil if a._proxy:nextSweep(c,true)==false then b=true a:_clearTimer()a:_sweepEnd()end end
function bagUpdate(a)a._bag_update=true end
_B(_M,"_addData",5571)
function _createListViewCell(a,b,c)local d=1 local e=DiscoverSweepItem if c.isTotal then e=DiscoverSweepItem_total d=2 end local f=a._listViewAdapter:getCellByCellTypeFromPool("DiscoverSweepCellType_"..d)if f~=nil then a:checkCellMotion(b,f)return f end f=e:new()f:setCellType("DiscoverSweepCellType_"..d)a:checkCellMotion(b,f)return f end
_B(_M,"checkCellMotion",948,"_createTabEvent",2591,"_completeHandler",2734,"_createTabSound",1821)
function clear(a)a._bag_update=nil a._send_success=nil g.assetManager:removeRes(TX_URL1)g.assetManager:removeRes(wupinhuode_huodejiangli_down1)g.mainData.userdata:unbindSetter("level",a)a:removeNoter()a._proxy:breakSweepCb()a:_clearTimer()if a._listViewAdapter then a._listViewAdapter:dispose()end a._listViewAdapter=nil a._panel=nil super.clear(a)end
function getName(a)return g.panelNameConst.discoverSweepPanel end
if not _patchedRecheck5DiscoverSweepV1 then _patchedRecheck5DiscoverSweepV1=true local c=ctor function ctor(a,b,d)d=type(d)=="table"and d or{}return c(a,b,d)end function _addHistoryData(a,b)a._totalData=a._totalData or{}if type(b)=="table"then a._totalData[#a._totalData+1]=b end end function _initListView(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._panel:getUIByName"ListView_saoDang",DiscoverSweepItem,150,3)a._listViewAdapter:regCellCreater(a._createListViewCell,a)a._listViewAdapter:setBoundariesGap(0,50)if type(a._data)=="table"then a:_addHistoryData(a._data)a._dataLen=1 a._listViewAdapter:resetData{a._data}else a._dataLen=0 a._listViewAdapter:resetData{}end end function showFinished(a)super.showFinished(a)a._send_success=true a._bag_update=true if not a._data or a._data.is_boss then a:_sweepEnd()else a:_recircleTimer()end end end end end,true)
_R("game/modules/discover/sweep/DiscoverSweepProxy",function(...) module(...,_SC"BaseProxy",_PS)DiscoverAttackProxy=_RM"discover.attack.DiscoverAttackProxy"DiscoverSweepDto=_RM"discover.sweep.DiscoverSweepDto"BagConsts=_RM"bag.BagConst.BagConsts"
_B(_M,"ins",951)
function checkCanSweep(a,b)local c=g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_TREASURE)if c then return false end local d=g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_AWAKE)if d then return false end local e=g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_ARM)if e then return false end if a:_checkIsBoss()then return true else local f=g.databaseManager.discoverConfigReader:getMinEnergy()if f>g.mainData.userdata:getEnergy()then if b then g.alertSuspend:showAlert(lang"shen_150")local h=g.databaseManager.discoverConfigReader:getDiscoverConfig()local i=h.use_item_id g.moduleManager.open(g.panelNameConst.buyItemUsePanel,{id=i})end return false end end return true end
function _checkIsBoss(a)local b=g.databaseManager.discoverEnemyReader:getDiscoverEnemyById(a._enemyId)local c=b.type if c and c==2 then return true end return false end
function _isRawQuickAttackUnlocked(a)local b=g.databaseManager.discoverConfigReader:getDiscoverConfig()local c=tonumber(g.mainData.userdata.level)or 0 local d=tonumber(g.mainData.userdata.vip)or 0 local e=tonumber(b and b.quick_attack_lv)or 35 local f=tonumber(b and b.quick_attack_vip)or 3 return(c>=e or d>=f)and(g.mainData.discoverData:getIsPassById(a._cityId)==true)end
function sweep(a,b,c)a._cityId=b a._enemyId=c DiscoverAttackProxy:ins():setDiscoverId(b)pcall(function()require"game.modules.discover.DiscoverProxy":ins():setDiscoverId(b)end)a:nextSweep(function(a)if a then g.moduleManager.open(g.panelNameConst.discoverSweepPanel,{data=a})end end,true)end
function _seqAttackOneMonster(a,b)local c=DiscoverAttackProxy:ins()c:setDiscoverId(a._cityId)local d=c:getStepEnergy()local e=c:getEnemyInfo()local f=(e and tonumber(e.cur_hp))or 1 local h=0 local i=0 local j local k=0 local l=false local function m(c)if l then return end l=true if c then a:_sweepCb(c,b)else a._isSweeping=false a:_sendNoter()if b then b(nil,false)end end end local function n()if l then return end if a._breakSweepCb then if k<=0 then m(nil)end return end local b=(tonumber(g.mainData.userdata:getEnergy())or 0)-(k*d)if b<d and k<=0 then m(nil)return end if not l and not a._breakSweepCb and k<1 and b>=d then k=k+1 g.network:sendMsg(g.netConst.CS_DISCOVER_ATTACK,function(a)k=math.max(k-1,0)if l then return end if type(a)~="table"or a.energy or not a.damage then if type(a)=="table"and a.energy then g.mainData.userdata:setEnergy(a.energy)end m(nil)return end local b=tonumber(a.damage)or 1 h=h+b i=i+d f=math.max(f-b,0)if a.aventure then j=a.aventure end if a.new then local c={damage=h,sub_energy=i,new=a.new,kill_reward=a.kill_reward,aventure=j}m(c)return end if f<=0 and k<=0 then f=1 end n()end,{a._cityId},true)end end n()end
function nextSweep(a,b,c)if not a:checkCanSweep(true)then return false end a._isSweeping=true a._breakSweepCb=false if a:_checkIsBoss()then if not a:_isRawQuickAttackUnlocked()then DiscoverAttackProxy:ins():sweepBossInPlaceForSweepProxy(a._cityId,a._enemyId,function(c)if type(c)=="table"and(c.new or c.kill_reward)then a:_sweepCb(c,b)else a._isSweeping=false a:_sendNoter()if b then b(nil,true)end end end)return true end g.network:sendMsg(g.netConst.CS_DISCOVER_BOSS_SWEEP,function(c)if type(c)=="table"and(c.new or c.kill_reward)then a:_sweepCb(c,b)else DiscoverAttackProxy:ins():sweepBossInPlaceForSweepProxy(a._cityId,a._enemyId,function(c)if type(c)=="table"and(c.new or c.kill_reward)then a:_sweepCb(c,b)else a._isSweeping=false a:_sendNoter()if b then b(nil,true)end end end)end end,{a._cityId},true)else if not a:_isRawQuickAttackUnlocked()then a:_seqAttackOneMonster(b)return true end g.network:sendMsg(g.netConst.CS_DISCOVER_SWEEP,function(c)if type(c)=="table"and c.damage and not c.energy then a:_sweepCb(c,b)else a:_seqAttackOneMonster(b)end end,{a._cityId},true)end return true end
function _sweepCb(a,b,c)DiscoverAttackProxy:ins():setDiscoverId(a._cityId)local d=a:_checkIsBoss()if d then DiscoverAttackProxy:ins():onDiscoverBossFightEnd(b,nil,nil,true)else DiscoverAttackProxy:ins():sucessDiscover(b,true)end if not d then if not b.damage then return end end if b.new then a._enemyId=b.new.monster_id end local e=DiscoverSweepDto:new()local f=g.mainData.discoverData:getScheduleInfoById(a._cityId)local h=f.kill_num if d then h=f.max_num end e:parseData(b,h,d)a._isSweeping=false if not a._breakSweepCb then if c then c(e,d)end if a:checkCanSweep()then end else a:_sendNoter()end end
function _sendNoter(a)sendNotification(g.noteConst.NOTE_DISCOVER_STOP_SWEEP)end
_B(_M,"breakSweepCb",1865) end)
