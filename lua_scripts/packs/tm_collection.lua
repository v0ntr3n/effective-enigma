local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RT=_P.rt local _RS=_P.rs local _RU=_P.ru
_R("game/game_TM/modules_TM/collection/CollectionContentUnit",function(...) module(...,_SM"collection.CollectionContentUnit",_PS)
_M=getfenv(1)
CollectionProxy=_RT"collection.CollectionProxy"
_B(_M,"refreshUI",7160)
function refreshPierreUI(a)
local b=g.databaseManager_TM.heroDressReader:getRowById(a.data.dressHero_id)
a._label_name:setText(b.name)
local c=g.mainData_TM.collectionData:unlockPierreById(a.data.id)
if c then
a._panel_shadow:setVisible(false)
a._image_rp:setVisible(false)
a._panel_effect:setVisible(true)
return
end
a._panel_effect:setVisible(false)
a._panel_shadow:setVisible(true)
a._image_rp:setVisible(g.mainData_TM.collectionData:hasPierreById(a.data.dressHero_id))
end
_B(_M,"onClick",6614)
function onClickPierreUI(a)
local b=g.mainData_TM.collectionData:unlockPierreById(a.data.id)
if b then
g.moduleManager.open(g.panelNameConst_TM.collectionDetailPanel,a.data)
return
end
if g.mainData_TM.collectionData:hasPierreById(a.data.dressHero_id)then
a._panel_shadow:setVisible(false)
g.uiEffectUtil:playArmature("collection_unlockeffect","collection_unlockeffect",ccp(0,0),1,a._panel_effect_unlock,nil,function(...)
a.proxy:csUnlockFashion(6,a.data.id,function(...)
g.rewardManager_TM:addRewardsByFixTb(a.data.active_reward,false)
g.moduleManager.open(g.panelNameConst_TM.gainItemListInfoPanel,a.data.active_reward)
end)
end)
else
g.alertSuspend:showAlert(lang("translate_4281"))
end
end end)
_R("game/game_TM/modules_TM/collection/CollectionDetail2",function(...) module(...,_SU"BasePanel",_PS)
GodAnimalArmatureView=_RM"godAnimal.component.GodAnimalArmatureView"
function ctor(a,b,c)
super.ctor(a)
a.data=c
a:initlayout()
a:setBlackBg(false)
a:updateGodAnimalInfo()
a:refreshGodAnimalUI()
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_collection_detail2")
a:addWidget(a.layout)
a._panel_lh=a.layout:getUIByName("Panel_lh")
a._panel_lh:setScale(0.75)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
a._label_content=a.layout:getUIByName("Label_content")
g.util.addLabelStrokeHex(a._label_content,"000000")
end
_BT(_M,"refreshGodAnimalUI",6307)
_B(_M,"removeGodArmArmatrueView",3077)
_BT(_M,"updateGodAnimalInfo",4171)
_B(_M,"createTabSound",3338,"createEventTable",4184)
_BT(_M,"getName",383,"goBack",2545)
_B(_M,"dispose",985) end)
_R("game/game_TM/modules_TM/collection/CollectionDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
CollectionProxy=_RT"collection.CollectionProxy"
LihuiSprite=_RU"lihui.LihuiSprite"
GodAnimalArmatureView=_RM"godAnimal.component.GodAnimalArmatureView"
CollectionAttrDetailItemAttr=_RT"collection.collectionAttrDetail.CollectionAttrDetailItemAttr"
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
HalidomIconEffect=_RM"halidom.main.component.HalidomIconEffect"
PloyIconEffect=_RM"ploy.component.PloyIconEffect"
PloyItem=_RM"ploy.PloyItem"
_B(_M,"ctor",5525,"initlayout",7706)
function refreshUI(a)
if a.data.fashion_id then
a:refreshFashionUI()
elseif a.data.godanimal_id then
a._button_next:setVisible(true)
a:refreshGodAnimalUI()
elseif a.data.godarm_id then
a:refreshGodArmUI()
elseif a.data.dress_id then
a:refreshDressUI()
elseif a.data.halidom_id then
a:refreshHalidomUI()
elseif a.data.dressHero_id then
a:refreshPierreUI()
elseif a.data.ploy_id then
a:refreshPloyUI()
end
end
_B(_M,"refreshAttr",4049,"removeItem",1305)
_BT(_M,"refreshFashionUI",6783,"refreshGodAnimalUI",6911,"refreshGodArmUI",7212,"refreshDressUI",6913,"refreshHalidomUI",6200,"refreshPierreUI",6912,"refreshPloyUI",6830)
_B(_M,"addEffect",5724,"removeGodArmArmatrueView",5313,"removeHeroArmature",5156,"loadRes",2,"removeRes",2,"addNoter",2,"removeNoter",2,"createTabSound",1920,"createEventTable",4185) _BT(_M,"addPloySpine",8010)
_BT(_M,"godAnimalInfoPanel",2544,"getName",384)
_B(_M,"removeEffect",2,"dispose",3799) end)
_R("game/game_TM/modules_TM/collection/CollectionHalidomPanel",function(...) module(...,_SU"BasePanel",_PS)
CollectionProxy=_RM"collection.CollectionProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
UIButton=_RU"Button"
CollectionComponentInfo=_RM"collection.collectionComponent.CollectionComponentInfo"
CollectionComponentBottom=_RM"collection.collectionComponent.CollectionComponentBottom"
CollectionComponentCollection=_RM"collection.collectionComponent.CollectionComponentCollection"
CollectionComponentTitle=_RM"collection.collectionComponent.CollectionComponentTitle"
CollectionComponentAttr=_RM"collection.collectionComponent.CollectionComponentAttr"
PANEL_NODE={
[1]="_panel_shizhuangcollection",
[2]="_panel_godanimalcollection",
[3]="_panel_dress",
[4]="_panel_godarm",
[5]="_panel_pierre"
}
IMAGE_NODE={
[1]="_image_shizhuangBg",
[2]="_image_godAnimalBg",
[3]="_image_dressbgBg",
[4]="_image_godArmBg",
[5]="_image_peirreBg"
}
PAGE_INDEX={
[1]={1,2,3,4},
[2]={5}
}
PROGRESS_BG={
[1]={
[1]="public_bg_sphere25.png",
[2]="public_bg_sphere50.png",
[3]="public_bg_sphere100.png"
},
[2]={
[1]="public_bg_heroSkin_sphere25.png",
[2]="public_bg_heroSkin_sphere50.png",
[3]="public_bg_heroSkin_sphere100.png"
}
}
_B(_M,"dataReady",3667) _BT(_M,"ctor",6454)
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_collection_main")
a:addWidget(a.layout)
a._image_bg1=a.layout:getUIByName("Image_bg")
a._image_bg2=a.layout:getUIByName("Image_page2Bg")
a._image_godanimalcollection=a.layout:getUIByName("Image_godanimalcollection")
a._image_shizhuang=a.layout:getUIByName("Image_shizhuang")
a._image_godArm=a.layout:getUIByName("Image_godarm")
a._image_dress=a.layout:getUIByName("Image_dress")
a._image_pierre=a.layout:getUIByName("Image_heroSkin")
a._image_godAnimalBg=a.layout:getUIByName("Image_godanimalBg")
a._image_shizhuangBg=a.layout:getUIByName("Image_shizhuangBg")
a._image_godArmBg=a.layout:getUIByName("Image_godarmbg")
a._image_dressbgBg=a.layout:getUIByName("Image_dressbg")
a._image_peirreBg=a.layout:getUIByName("Image_heroSkinBg")
a._panel_godanimalcollection=a.layout:getUIByName("Panel_effect1")
a._panel_shizhuangcollection=a.layout:getUIByName("Panel_effect2")
a._panel_dress=a.layout:getUIByName("Panel_effect4")
a._panel_godarm=a.layout:getUIByName("Panel_effect5")
a._panel_pierre=a.layout:getUIByName("Panel_effect6")
a._panel_jiantou=a.layout:getUIByName("Panel_list")
a._panel_receive=a.layout:getUIByName("Panel_effect3")
a._image_red_godanimal=a.layout:getUIByName("Image_red_godanimal")
a._image_red_shizhuang=a.layout:getUIByName("Image_red_shizhuang")
a._image_godArmRed=a.layout:getUIByName("Image_red_godarm")
a._image_dressRed=a.layout:getUIByName("Image_red_dress")
a._image_pierreRed=a.layout:getUIByName("Image_red_heroSkin")
a._image_leftRed=a.layout:getUIByName("Image_pageRed_left")
a._image_rightRed=a.layout:getUIByName("Image_pageRed_right")
a._progressBar_main=a.layout:getUIByName("ProgressBar_main")
a._progress=a.layout:getUIByName("Image_prograss1")
a._label_others=a.layout:getUIByName("Label_others")
a._label_others:setVisible(false)
a._label_collection_score=a.layout:getUIByName("Label_collectionscore")
g.util.addLabelStrokeHex(a._label_collection_score,"421f1b")
a._button_thumbsup=a.layout:getUIByName("Button_thumbsup")
a._button_thumbsup:setVisible(false)
a._button_like_reward=a.layout:getUIByName("Button_thumbsupreceive")
a._label_likestimes=a.layout:getUIByName("Label_likestimes")
a._rp_like_reward=a.layout:getUIByName("Image_reddot_receive2")
a._panel_boxlocation=a.layout:getUIByName("Panel_boxlocation")
a._button_moreup=a.layout:getUIByName("Button_moreup")
a._button_moredown=a.layout:getUIByName("Button_moredown")
a._panel_overview=a.layout:getUIByName("Panel_overview")
a._button_receive2=a.layout:getUIByName("Button_receive2")
a._button_right=a.layout:getUIByName("Button_pageRight")
a._button_left=a.layout:getUIByName("Button_pageLeft")
a._listView_morecontent=a.layout:getUIByName("ListView_morecontent")
a._listView_morecontent2=a.layout:getUIByName("ListView_morecontent2")
a._panel_cut=a.layout:getUIByName("Panel_cut")
a._panel_pos=ccp(a._panel_overview:getPosition())
a._panel_godanimalcollection:setTag(1)
a._panel_shizhuangcollection:setTag(2)
a._panel_godarm:setTag(3)
a._panel_dress:setTag(4)
a._panel_pierre:setTag(5)
a._image_progressbg=a.layout:getUIByName("Image_prograssbg")
a._image_progressbg:setVisible(false)
a._label_others_0=a.layout:getUIByName("Label_others_0")
a._label_others_0:setColor(ccc3(249,240,209))
g.util.addLabelStrokeHex(a._label_others_0,"421f1b")
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
local b={
function()a:godAnimalCollectionHandler()end,
function()a:shiZhuangHandler()end,
function()a:halidomHandler()end,
function()a:dressHandler()end,
function()a:pierreHandler()end,
}
local c={529,530,532,531,529}
local function d(a,d)
local e=a:getTag()
if d==TOUCH_EVENT_BEGAN then
a:setScale(1.02)
AudioEngine.playEffectByID(c[e])
else
local f=false
if d==TOUCH_EVENT_ENDED then
f=true
if b[e]then
b[e]()
end
elseif d==TOUCH_EVENT_CANCELED then
f=true
end
if f then
a:setScale(1)
end
end
end
a._panel_godanimalcollection:addTouchEventListener(d)
a._panel_shizhuangcollection:addTouchEventListener(d)
a._panel_dress:addTouchEventListener(d)
a._panel_godarm:addTouchEventListener(d)
a._panel_pierre:addTouchEventListener(d)
a:addNodeEffect()
end
_BT(_M,"removeAllBox",4758,"initBox",8234,"initNewBox",8246,"refreshBox",8197,"refreshLike",5055,"refreshUI",6313)
function initAllCollection(a,b)
a._listView_morecontent:setVisible(false)
a._listView_morecontent2:setVisible(false)
if a.historicalListTab[a._curIndex]and not b then
a.historicalListTab[a._curIndex]:setVisible(true)
return
end
if a._curIndex==1 then
a.historicalListTab[a._curIndex]=a._listView_morecontent
elseif a._curIndex==2 then
a.historicalListTab[a._curIndex]=a._listView_morecontent2
end
a.historicalListTab[a._curIndex]:setVisible(true)
a.collectionComponentTitleAllAttr=CollectionComponentTitle:new()
a.collectionComponentTitleAllAttr:setTitle(lang("translate_2929"))
a.historicalListTab[a._curIndex]:pushBackCustomItem(a.collectionComponentTitleAllAttr)
a._curSizeHeight=a.collectionComponentTitleAllAttr:getSize().height
local c=g.mainData.collectionData:getCollectionAttrMap(a._curIndex or 1)
for d,e in ipairs(g.mainData.collectionData:getCollectionAttrMapForThreeByData(c))do
a.collectionComponentAttr=CollectionComponentAttr:new()
a.collectionComponentAttr:setData(e)
a.historicalListTab[a._curIndex]:pushBackCustomItem(a.collectionComponentAttr)
a._curSizeHeight=a._curSizeHeight+a.collectionComponentAttr:getSize().height
end
a.collectionComponentInfo=CollectionComponentInfo:new({curIndex=a._curIndex})
a.historicalListTab[a._curIndex]:pushBackCustomItem(a.collectionComponentInfo)
a._curSizeHeight=a._curSizeHeight+a.collectionComponentInfo:getSize().height
local f=g.mainData.collectionData:getCollectionConfigStaticData()[a._curIndex or 1]
local h=f.collection_score
local i=g.mainData.collectionData:getInfo().scoreRewardStatus["page_"..a._curIndex]
local j=false
a._totalSizeHeight=a._curSizeHeight
for k,l in ipairs(h)do
j=i[tostring(k)]
a.collectionComponentCollection=CollectionComponentCollection:new({curIndex=a._curIndex})
a.collectionComponentCollection:setNum(l)
a.historicalListTab[a._curIndex]:pushBackCustomItem(a.collectionComponentCollection)
a._totalSizeHeight=a._totalSizeHeight+a.collectionComponentCollection:getSize().height
if j then
a._curSizeHeight=a._curSizeHeight+a.collectionComponentCollection:getSize().height
end
local m=g.mainData.collectionData:getStaticSingleAttrMap(k,a._curIndex)
for n,o in ipairs(g.mainData.collectionData:getCollectionAttrMapForThreeByData(m))do
a.collectionComponentAttr=CollectionComponentAttr:new()
a.collectionComponentAttr:setData(o,j)
a.historicalListTab[a._curIndex]:pushBackCustomItem(a.collectionComponentAttr)
if j then
a._curSizeHeight=a._curSizeHeight+a.collectionComponentAttr:getSize().height
end
a._totalSizeHeight=a._totalSizeHeight+a.collectionComponentAttr:getSize().height
end
a.collectionComponentBottom=CollectionComponentBottom:new()
a.historicalListTab[a._curIndex]:pushBackCustomItem(a.collectionComponentBottom)
if j then
a._curSizeHeight=a._curSizeHeight+a.collectionComponentBottom:getSize().height
end
a._totalSizeHeight=a._totalSizeHeight+a.collectionComponentBottom:getSize().height
end
end
_B(_M,"removeItem",3791)
function updateRdAll(a)
a._leftRed=false
a._rightRed=false
a:refreshFashionRp()
a:refreshGodAnimalRp()
a:refreshGodArmRp()
a:refreshDressRp()
a:refreshPierreRp()
a._image_leftRed:setVisible(a._leftRed)
a._image_rightRed:setVisible(a._rightRed)
end
_B(_M,"initTimer",2,"_lessTimerChangeFunc",2311,"_lessTimerComplete",168,"removeTime",2120,"loadRes",2,"removeRes",2,"createTabSound",6664,"createEventTable",7478) _BT(_M,"refreshFashionRp",3928,"refreshGodAnimalRp",3929,"refreshGodArmRp",3930,"refreshDressRp",4635,"refreshPierreRp",4636,"godAnimalCollectionHandler",1131,"shiZhuangHandler",1130,"godArmHandler",1132,"dressHandler",1129,"halidomHandler",1133,"pierreHandler",1134,"addNoter",4251,"removeNoter",2925)
function getAllReward(a)
local b=g.mainData.collectionData:getCollectionConfigStaticData()[a._curIndex or 1]
local c=b.collection_score
local d=g.mainData.collectionData:getAllScore(a._curIndex or 1)
local e=g.mainData.collectionData:getInfo().scoreRewardStatus["page_"..a._curIndex]
local f=true
for h,i in ipairs(c)do
if d>=i and(not e[tostring(h)])and f then
a:boxClick(a._curIndex or 1,h)
f=false
end
end
if f then
local j=lang("translate_2930")
if(a._curIndex or 1)==2 then
j=lang("translate_4514")
end
g.alertSuspend:showAlert(j)
end
end
_B(_M,"btnUp",7626,"btnDown",7741,"jiantouClick",3068,"pageChange",6887,"updatePageBtn",5419,"reciveLikeReward",1660,"boxClick",2502) _BT(_M,"getNextIndex",6969,"shuoming",1418)
function checkIsCanShowEff(a,b,c)
local d=false
local e=g.mainData.collectionData:getInfo()
if b and b~=""and c then
if c>2 then
c=c+1
end
local f=e[tostring(c)]
if f and g.util:getTblLen(f)>1 then
d=true
end
end
return d
end
function addNodeEffect(a)
local b=g.mainData.collectionData:getCollectionConfigStaticData()[a._curIndex or 1]
local c=b.entrance_effect
if not c or#c==0 then
return
end
local d={
[1]="_image_shizhuang",
[2]="_image_godanimalcollection",
[3]="_image_dress",
[4]="_image_godArm",
[5]="_image_pierre"
}
for e,f in pairs(c)do
if a:checkIsCanShowEff(f,e)and not a["IsShowEff_"..f]then
a["IsShowEff_"..f]=true
local h={}
h.type=g.modelConst.MT_NORMALEFFECT
h.motion_id=f
h.path="MagicEffect/"
local i=g.actionDisplayManager:getActionSprite(h)
i:play()
i:setPosition(ccp(a[PANEL_NODE[e]]:getContentSize().width/2,a[PANEL_NODE[e]]:getContentSize().height/2))
a[PANEL_NODE[e]]:addNode(i)
a[d[e]]:setVisible(false)
end
end
end
_B(_M,"updateCurIndex",7031,"removeEffect",2,"dispose",3800) _BT(_M,"getName",386) end)
_R("game/game_TM/modules_TM/collection/CollectionMainPanel",function(...) module(...,_SU"BasePanel",_PS)
CollectionProxy=_RT"collection.CollectionProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
UIButton=_RU"Button"
CollectionComponentInfo=_RT"collection.collectionComponent.CollectionComponentInfo"
CollectionComponentBottom=_RT"collection.collectionComponent.CollectionComponentBottom"
CollectionComponentCollection=_RT"collection.collectionComponent.CollectionComponentCollection"
CollectionComponentTitle=_RT"collection.collectionComponent.CollectionComponentTitle"
CollectionComponentAttr=_RT"collection.collectionComponent.CollectionComponentAttr"
PANEL_NODE={
[1]="_panel_shizhuangcollection",
[2]="_panel_godanimalcollection",
[3]="_panel_dress",
[4]="_panel_godarm",
[5]="_panel_pierre",
[6]="_panel_ploy"
}
IMAGE_NODE={
[1]="_image_shizhuangBg",
[2]="_image_godAnimalBg",
[3]="_image_dressbgBg",
[4]="_image_godArmBg",
[5]="_image_peirreBg",
[6]="_image_ployBg"
}
PAGE_INDEX={
[1]={1,2,3,4},
[2]={6}
}
PROGRESS_BG={
[1]={
[1]="public_bg_sphere25.png",
[2]="public_bg_sphere50.png",
[3]="public_bg_sphere100.png"
},
[2]={
[1]="public_bg_heroSkin_sphere25.png",
[2]="public_bg_heroSkin_sphere50.png",
[3]="public_bg_heroSkin_sphere100.png"
}
}
EFFECTINDEXCHANGE={
[1]=1,
[2]=2,
[3]=4,
[4]=5,
[5]=7,
}
IMGINDEXCHANGE={
[1]=1,
[2]=2,
[3]=3,
[4]=4,
[5]=6,
}
function ctor(a,b,c)
super.ctor(a)
a._curState=1
a._curIndex=1
a.data=c
for d=1,g.mainData_TM.collectionData.box_diff do
a["box"..d]=nil
end
a.proxy=CollectionProxy:ins()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
function dataReady(a)
a:loadRes()
a:initlayout()
a:addNoter()
a:updateCurIndex()
a:refreshUI()
a:panelReady()
a:visiblePanel()
end
function visiblePanel(a)
a._panel_godanimalcollection:setVisible(false)
a._panel_godarm:setVisible(false)
a._panel_pierre:setVisible(false)
a._image_godanimalcollection:setVisible(false)
a._image_godArm:setVisible(false)
a._image_pierre:setVisible(false)
a._image_godAnimalBg:setVisible(false)
a._image_godArmBg:setVisible(false)
a._image_peirreBg:setVisible(false)
a._listView_morecontent2:setVisible(false)
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_timeMachine_collection_main")
a:addWidget(a.layout)
a._image_bg1=a.layout:getUIByName("Image_bg")
a._image_bg2=a.layout:getUIByName("Image_page2Bg")
a._image_godanimalcollection=a.layout:getUIByName("Image_godanimalcollection")
a._image_shizhuang=a.layout:getUIByName("Image_shizhuang")
a._image_godArm=a.layout:getUIByName("Image_godarm")
a._image_dress=a.layout:getUIByName("Image_dress")
a._image_pierre=a.layout:getUIByName("Image_heroSkin")
a._image_ploy=a.layout:getUIByName("Image_ploy")
a._image_godAnimalBg=a.layout:getUIByName("Image_godanimalBg")
a._image_shizhuangBg=a.layout:getUIByName("Image_shizhuangBg")
a._image_godArmBg=a.layout:getUIByName("Image_godarmbg")
a._image_dressbgBg=a.layout:getUIByName("Image_dressbg")
a._image_peirreBg=a.layout:getUIByName("Image_heroSkinBg")
a._image_ployBg=a.layout:getUIByName("Image_ployBg")
a._panel_godanimalcollection=a.layout:getUIByName("Panel_effect1")
a._panel_shizhuangcollection=a.layout:getUIByName("Panel_effect2")
a._panel_dress=a.layout:getUIByName("Panel_effect4")
a._panel_godarm=a.layout:getUIByName("Panel_effect5")
a._panel_pierre=a.layout:getUIByName("Panel_effect6")
a._panel_ploy=a.layout:getUIByName("Panel_effect7")
a._panel_jiantou=a.layout:getUIByName("Panel_list")
a._panel_receive=a.layout:getUIByName("Panel_effect3")
a._image_red_godanimal=a.layout:getUIByName("Image_red_godanimal")
a._image_red_shizhuang=a.layout:getUIByName("Image_red_shizhuang")
a._image_godArmRed=a.layout:getUIByName("Image_red_godarm")
a._image_dressRed=a.layout:getUIByName("Image_red_dress")
a._image_pierreRed=a.layout:getUIByName("Image_red_heroSkin")
a._image_ployRed=a.layout:getUIByName("Image_red_ploy")
a._image_leftRed=a.layout:getUIByName("Image_pageRed_left")
a._image_rightRed=a.layout:getUIByName("Image_pageRed_right")
a._progressBar_main=a.layout:getUIByName("ProgressBar_main")
a._progress=a.layout:getUIByName("Image_prograss1")
a._label_others=a.layout:getUIByName("Label_others")
a._label_others:setVisible(false)
a._label_collection_score=a.layout:getUIByName("Label_collectionscore")
g.util.addLabelStrokeHex(a._label_collection_score,"421f1b")
a._button_thumbsup=a.layout:getUIByName("Button_thumbsup")
a._button_thumbsup:setVisible(false)
a._button_like_reward=a.layout:getUIByName("Button_thumbsupreceive")
a._label_likestimes=a.layout:getUIByName("Label_likestimes")
a._rp_like_reward=a.layout:getUIByName("Image_reddot_receive2")
a._panel_boxlocation=a.layout:getUIByName("Panel_boxlocation")
a._button_moreup=a.layout:getUIByName("Button_moreup")
a._button_moredown=a.layout:getUIByName("Button_moredown")
a._panel_overview=a.layout:getUIByName("Panel_overview")
a._button_receive2=a.layout:getUIByName("Button_receive2")
a._button_right=a.layout:getUIByName("Button_pageRight")
a._button_left=a.layout:getUIByName("Button_pageLeft")
a._listView_morecontent=a.layout:getUIByName("ListView_morecontent")
a._listView_morecontent2=a.layout:getUIByName("ListView_morecontent2")
a._panel_cut=a.layout:getUIByName("Panel_cut")
a._panel_pos=ccp(a._panel_overview:getPosition())
a._panel_godanimalcollection:setTag(1)
a._panel_shizhuangcollection:setTag(2)
a._panel_godarm:setTag(3)
a._panel_dress:setTag(4)
a._panel_pierre:setTag(5)
a._panel_ploy:setTag(6)
a._image_progressbg=a.layout:getUIByName("Image_prograssbg")
a._image_progressbg:setVisible(false)
a._label_others_0=a.layout:getUIByName("Label_others_0")
a._label_others_0:setColor(ccc3(249,240,209))
g.util.addLabelStrokeHex(a._label_others_0,"421f1b")
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
local b={
function()a:godAnimalCollectionHandler()end,
function()a:shiZhuangHandler()end,
function()a:halidomHandler()end,
function()a:dressHandler()end,
function()a:pierreHandler()end,
function()a:ployHandler()end
}
local c={529,530,532,531,529,529}
local function d(a,d)
local e=a:getTag()
if d==TOUCH_EVENT_BEGAN then
a:setScale(1.02)
AudioEngine.playEffectByID(c[e])
else
local f=false
if d==TOUCH_EVENT_ENDED then
f=true
if b[e]then
b[e]()
end
elseif d==TOUCH_EVENT_CANCELED then
f=true
end
if f then
a:setScale(1)
end
end
end
a._panel_godanimalcollection:addTouchEventListener(d)
a._panel_shizhuangcollection:addTouchEventListener(d)
a._panel_dress:addTouchEventListener(d)
a._panel_godarm:addTouchEventListener(d)
a._panel_pierre:addTouchEventListener(d)
a._panel_ploy:addTouchEventListener(d)
a:addNodeEffect()
end
_BT(_M,"removeAllBox",4758,"initBox",8234,"initNewBox",8246)
function refreshBox(a)
local b=g.mainData_TM.collectionData:getMainBoxList(a._curIndex)
local c=g.mainData_TM.collectionData:getAllScore(a._curIndex or 1)
local d=g.mainData_TM.collectionData:getInfo().scoreRewardStatus["page_"..a._curIndex]or{}
for e,f in ipairs(b)do
local h=e>=4 and 4 or e
if c<f.score_limit then
a["box"..e]:loadTextureNormal(string.format("%sbox/public_collection_box_%s_close.png",g.resPathConst.PublicSource,h))
a["box"..e]:setTouchEnabled(true)
g.util:shader(a["box"..e],1,true)
a["box"..e].detail=true
else
if d[tostring(f.index)]then
a["box"..e]:loadTextureNormal(string.format("%sbox/public_collection_box_%s_open.png",g.resPathConst.PublicSource,h))
a["box"..e]:setTouchEnabled(true)
g.util:shader(a["box"..e],0,true)
a["box"..e].detail=true
else
a["box"..e]:loadTextureNormal(string.format("%sbox/public_collection_box_%s_full.png",g.resPathConst.PublicSource,h))
a["box"..e]:setTouchEnabled(true)
g.util:shader(a["box"..e],0,true)
a["box"..e].detail=false
end
end
end
end
_BT(_M,"refreshLike",5055)
function refreshUI(a)
a:updatePageBtn()
a:updateRdAll()
a._progressBar_main:setPercent(g.mainData_TM.collectionData:getAllCollectionProgress(a._curIndex))
a:initNewBox()
a:addNodeEffect()
a:refreshLike()
local b=function()
a:initAllCollection()
end
g.util:performWithDelay(a,b,1/60)
end
function initAllCollection(a)
a:removeItem()
a.collectionComponentTitleAllAttr=CollectionComponentTitle:new()
a.collectionComponentTitleAllAttr:setTitle(lang("translate_2929"))
a._listView_morecontent:pushBackCustomItem(a.collectionComponentTitleAllAttr)
a._curSizeHeight=a.collectionComponentTitleAllAttr:getSize().height
local b=g.mainData_TM.collectionData:getCollectionAttrMap(a._curIndex or 1)
for c,d in ipairs(g.mainData_TM.collectionData:getCollectionAttrMapForThreeByData(b))do
a.collectionComponentAttr=CollectionComponentAttr:new()
a.collectionComponentAttr:setData(d)
a._listView_morecontent:pushBackCustomItem(a.collectionComponentAttr)
a._curSizeHeight=a._curSizeHeight+a.collectionComponentAttr:getSize().height
end
a.collectionComponentInfo=CollectionComponentInfo:new({curIndex=a._curIndex})
a._listView_morecontent:pushBackCustomItem(a.collectionComponentInfo)
a._curSizeHeight=a._curSizeHeight+a.collectionComponentInfo:getSize().height
local e=g.mainData_TM.collectionData:getCollectionConfigStaticData()[a._curIndex or 1]
local f=e.collection_score
local h=g.mainData_TM.collectionData:getInfo().scoreRewardStatus["page_"..a._curIndex]or{}
local i=false
a._totalSizeHeight=a._curSizeHeight
for j,k in ipairs(f)do
i=h[tostring(j)]
a.collectionComponentCollection=CollectionComponentCollection:new({curIndex=a._curIndex})
a.collectionComponentCollection:setNum(k)
a._listView_morecontent:pushBackCustomItem(a.collectionComponentCollection)
a._totalSizeHeight=a._totalSizeHeight+a.collectionComponentCollection:getSize().height
if i then
a._curSizeHeight=a._curSizeHeight+a.collectionComponentCollection:getSize().height
end
local l=g.mainData_TM.collectionData:getStaticSingleAttrMap(j,a._curIndex)
for m,n in ipairs(g.mainData_TM.collectionData:getCollectionAttrMapForThreeByData(l))do
a.collectionComponentAttr=CollectionComponentAttr:new()
a.collectionComponentAttr:setData(n,i)
a._listView_morecontent:pushBackCustomItem(a.collectionComponentAttr)
if i then
a._curSizeHeight=a._curSizeHeight+a.collectionComponentAttr:getSize().height
end
a._totalSizeHeight=a._totalSizeHeight+a.collectionComponentAttr:getSize().height
end
a.collectionComponentBottom=CollectionComponentBottom:new()
a._listView_morecontent:pushBackCustomItem(a.collectionComponentBottom)
if i then
a._curSizeHeight=a._curSizeHeight+a.collectionComponentBottom:getSize().height
end
a._totalSizeHeight=a._totalSizeHeight+a.collectionComponentBottom:getSize().height
end
end
function removeItem(a)
if a._listView_morecontent then
a._listView_morecontent:removeAllItems()
end
end
function updateRdAll(a)
a._leftRed=false
a._rightRed=false
a:refreshFashionRp()
a:refreshDressRp()
a:refreshPloyRp()
a._image_leftRed:setVisible(a._leftRed)
a._image_rightRed:setVisible(a._rightRed)
end
_BT(_M,"refreshFashionRp",3928,"refreshGodAnimalRp",3929,"refreshGodArmRp",3930,"refreshDressRp",4635,"refreshPierreRp",4636,"refreshPloyRp",4637,"godAnimalCollectionHandler",1131,"shiZhuangHandler",1130,"godArmHandler",1132,"dressHandler",1129,"halidomHandler",1133,"pierreHandler",1134,"ployHandler",1135)
_B(_M,"initTimer",2,"_lessTimerChangeFunc",2311,"_lessTimerComplete",168,"removeTime",2120,"loadRes",2,"removeRes",2)
_BT(_M,"addNoter",3905,"removeNoter",2925)
_B(_M,"createTabSound",6664,"createEventTable",7478)
function getAllReward(a)
local b=g.mainData_TM.collectionData:getCollectionConfigStaticData()[a._curIndex or 1]
local c=b.collection_score
local d=g.mainData_TM.collectionData:getAllScore(a._curIndex or 1)
local e=g.mainData_TM.collectionData:getInfo().scoreRewardStatus["page_"..a._curIndex]or{}
local f=true
for h,i in ipairs(c)do
if d>=i and(not e[tostring(h)])and f then
a:boxClick(a._curIndex or 1,h)
f=false
end
end
if f then
local j=lang("translate_2930")
if a._curIndex==2 then
j=lang("translate_4514")
end
g.alertSuspend:showAlert(j)
end
end
function getNextIndex(a)
local b=g.mainData_TM.collectionData:getCollectionConfigStaticData()[a._curIndex or 1]
local c=b.collection_score
local d=g.mainData_TM.collectionData:getAllScore(a._curIndex or 1)
local e=g.mainData_TM.collectionData:getInfo().scoreRewardStatus["page_"..a._curIndex]or{}
local f=1
for h,i in ipairs(c)do
if d>=i and e[tostring(h)]then
f=h
else
break
end
end
return f
end
_B(_M,"btnUp",7626,"btnDown",7741,"jiantouClick",3068)
function pageChange(a,b)
local c=a._curIndex+b
if c>#PAGE_INDEX then
c=#PAGE_INDEX
end
if c<1 then
c=1
end
if c~=a._curIndex then
a._curIndex=c
a:updatePageBtn()
a:updateCurIndex()
a:initAllCollection()
a:initNewBox()
a:addNodeEffect()
a:visiblePanel()
if a._curState==2 then
local d=a._curSizeHeight/a._totalSizeHeight*100
a._listView_morecontent:jumpToPercentVertical(d)
end
end
end
_B(_M,"updatePageBtn",5419)
function shuoming(a)g.moduleManager.open(g.panelNameConst.introductionPanel,141)end
_B(_M,"reciveLikeReward",1660,"boxClick",2502)
_BT(_M,"checkIsCanShowEff",6046)
function addNodeEffect(a)
local b=g.mainData_TM.collectionData:getCollectionConfigStaticData()[a._curIndex or 1]
local c=b.entrance_effect
if not c or#c==0 then
return
end
local d={
[1]="_image_shizhuang",
[2]="_image_godanimalcollection",
[3]="_image_dress",
[4]="_image_godArm",
[5]="_image_pierre",
[6]="_image_ploy"
}
for e,f in pairs(c)do
if a:checkIsCanShowEff(f,e)and not a["IsShowEff_"..f]then
a["IsShowEff_"..f]=true
local h={}
h.type=g.modelConst.MT_NORMALEFFECT
h.motion_id=f
h.path="MagicEffect/"
local i=g.actionDisplayManager:getActionSprite(h)
i:play()
i:setPosition(ccp(a[PANEL_NODE[IMGINDEXCHANGE[e]]]:getContentSize().width/2,a[PANEL_NODE[IMGINDEXCHANGE[e]]]:getContentSize().height/2))
a[PANEL_NODE[IMGINDEXCHANGE[e]]]:addNode(i)
a[d[IMGINDEXCHANGE[e]]]:setVisible(false)
end
end
end
_B(_M,"updateCurIndex",7031)
_BT(_M,"getName",386)
_B(_M,"removeEffect",2,"dispose",3800) end)
_R("game/game_TM/modules_TM/collection/CollectionProxy",function(...) module(...,_SC"BaseProxy",_PS)
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
AttrCalculateUtil=_RT"heroFormation.AttrCalculateUtil"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData_TM.collectionData}end
_BT(_M,"_moduleRequestMethodName",294,"parseData",1252)
_B(_M,"getPageViewListData",6173)
_BT(_M,"getInfo",891,"setInfo",1253)
function csUnlockFashion(a,b,c,d,e)
g.network:sendMsg(g.netConst_TM.CS_COLLECTION_UNLOCK,function(f,h)
if f=="type error"then
g.alertSuspend:showAlert(lang("translate_2889"))
return
end
if f=="can not unlock"then
g.alertSuspend:showAlert(lang("translate_2890"))
return
end
if f=="already unlocked"then
g.alertSuspend:showAlert(lang("translate_2891"))
return
end
if f=="ok"then
if d then
d()
end
local i,j=AttrCalculateUtil:getTotalFc()
local k=a:getInfo()
local l={}
for m,n in pairs(k[tostring(b)])do
l[m]=n
end
l[tostring(c)]=true
k[tostring(b)]=l
k.flag_for_client=(not k.flag_for_client)and true or false
a:setInfo(k)
if e then
e()
end
local o,p=AttrCalculateUtil:getTotalFc()
local q=AttrCalculateUtil:getAttrMapDis(j,p,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=q,["gap"]=-50})
g.mainData_TM.heroFormationData:updateState()
FormationTipUtil:showFcTip()
end
end,{b,c})
end
function csGetScoreReward(a,b,c,d)
g.network:sendMsg(g.netConst_TM.CS_COLLECTION_GET_SCORE_REWARD,function(e,f)
if e=="index error"then
g.alertSuspend:showAlert(lang("translate_2892"))
return
end
if e=="already got"then
g.alertSuspend:showAlert(lang("translate_2893"))
return
end
if e=="ok"then
if d then
d()
end
local h,i=AttrCalculateUtil:getTotalFc()
local j=a:getInfo()
local k=j.scoreRewardStatus["page_"..b]or{}
k[tostring(c)]=true
j.flag_for_client=(not j.flag_for_client)and true or false
a:setInfo(j)
local l=g.mainData_TM.collectionData:getCollectionConfigStaticData()[b or 1]
local m=l.main_prograss_reward
local n={}
table.insert(n,m[c])
g.rewardManager_TM:addRewardsByFixTb(n,false)
g.moduleManager.open(g.panelNameConst_TM.gainItemListInfoPanel,n)
local o,p=AttrCalculateUtil:getTotalFc()
local q=AttrCalculateUtil:getAttrMapDis(i,p,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=q,["gap"]=-50})
g.mainData_TM.heroFormationData:updateState()
FormationTipUtil:showFcTip()
end
end,{b,c})
end
function csReciveLikeReward(a,b,c)
g.network:sendMsg(g.netConst_TM.CS_COLLECTION_GET_LIKE_REWARD,function(d,e)
if d=="already got"then
g.alertSuspend:showAlert(lang("translate_2893"))
return
end
if d=="ok"then
if c then
c()
end
local f,h=AttrCalculateUtil:getTotalFc()
local i=a:getInfo()
local j=i.likedRewardStatus
local k=g.mainData_TM.collectionData:getLikeNum()
local l=g.mainData_TM.collectionData:getCollectionConfigStaticData()[b or 1]
local m=l.likes_reward_score
local n=l.likes_reward
local o={}
for p,q in ipairs(m)do
local r=a:getInfo().likedRewardStatus
if k>=q and(not r[tostring(p)])then
j[tostring(p)]=true
table.insert(o,n[p])
end
end
i.flag_for_client=(not i.flag_for_client)and true or false
a:setInfo(i)
g.rewardManager_TM:addRewardsByFixTb(o,false)
g.moduleManager.open(g.panelNameConst_TM.gainItemListInfoPanel,o)
local s,t=AttrCalculateUtil:getTotalFc()
local u=AttrCalculateUtil:getAttrMapDis(h,t,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=u,["gap"]=-50})
g.mainData_TM.heroFormationData:updateState()
FormationTipUtil:showFcTip()
end
end,{b,index})
end
function csLike(a,b,c)
g.network:sendMsg(g.netConst_TM.CS_COLLECTION_LIKE,function(b,d)
if b=="uid error"then
g.alertSuspend:showAlert(lang("translate_2894"))
return
end
if b=="times limit"then
g.alertSuspend:showAlert(lang("translate_2895"))
return
end
if b=="ok"then
if c then
c()
end
local e=a:getInfo()
e.todayLikeNum=e.todayLikeNum+1
e.flag_for_client=(not e.flag_for_client)and true or false
a:setInfo(e)
g.alertSuspend:showAlert(lang("translate_2896"))
end
end,{b})
end end)
_R("game/game_TM/modules_TM/collection/collectionAttrDetail/CollectionAttrDetailItemAttr",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152,"initLayout",6359,"createInstance",239)
_BT(_M,"setData",8406)
_BT(_M,"createItemGift",7835,"createItem",7835) end)
_R("game/game_TM/modules_TM/collection/collectionAttrDetail/CollectionAttrDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
CollectionAttrDetailItemAttr=_RT"collection.collectionAttrDetail.CollectionAttrDetailItemAttr"
_B(_M,"ctor",3865,"initLayout",3886,"addDataToUI",4049,"removeItem",1305)
function getName(a)return panelNameConst_TMcollectionAttrDetailPanel end end)
_R("game/game_TM/modules_TM/collection/collectionOther/CollectionContentOtherUnit",function(...) module(...,_SM"collection.collectionOther.CollectionContentOtherUnit",_PS)
CollectionProxy=_RT"collection.CollectionProxy"
_B(_M,"refreshUI",7160)
function refreshPierreUI(a)
local b=g.databaseManager_TM.heroDressReader:getRowById(a.data.dressHero_id)
a._label_name:setText(b.name)
local c=g.mainData_TM.collectionData:unlockOtherPierreById(a.data.id)
if c then
a._panel_shadow:setVisible(false)
a._panel_effect:setVisible(true)
return
end
a._panel_effect:setVisible(false)
a._panel_shadow:setVisible(true)
end
_B(_M,"onClick",6614) end)
_R("game/game_TM/modules_TM/collection/collectionOther/CollectionMainOtherPanel",function(...) module(...,_SU"BasePanel",_PS)
CollectionProxy=_RT"collection.CollectionProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
UIButton=_RU"Button"
PANEL_NODE={
[1]="_panel_shizhuangcollection",
[2]="_panel_godanimalcollection",
[3]="_panel_dress",
[4]="_panel_godarm",
[5]="_panel_pierre",
[6]="_panel_ploy"
}
IMAGE_NODE={
[1]="_image_shizhuangBg",
[2]="_image_godAnimalBg",
[3]="_image_dressbgBg",
[4]="_image_godArmBg",
[5]="_image_peirreBg",
[6]="_image_ployBg"
}
PAGE_INDEX={
[1]={1,2,3,4},
[2]={6}
}
EFFECTINDEXCHANGE={
[1]=1,
[2]=2,
[3]=4,
[4]=5,
[5]=7,
}
IMGINDEXCHANGE={
[1]=1,
[2]=2,
[3]=3,
[4]=4,
[5]=6,
}
_B(_M,"ctor",5978)
function dataReady(a)
a:loadRes()
a:initlayout()
a:addOtherData()
a:addNoter()
a:refreshUI()
a:updatePageBtn()
a:updateCurIndex()
a:panelReady()
a:visiblePanel()
end
function visiblePanel(a)
a._panel_godanimalcollection:setVisible(false)
a._panel_godarm:setVisible(false)
a._panel_pierre:setVisible(false)
a._image_godanimalcollection:setVisible(false)
a._image_godArm:setVisible(false)
a._image_pierre:setVisible(false)
a._image_godAnimalBg:setVisible(false)
a._image_godArmBg:setVisible(false)
a._image_peirreBg:setVisible(false)
a.layout:getUIByName("ListView_morecontent2"):setVisible(false)
end
function initlayout(a)
a.layout=g.baseJsonUI:new("UI_timeMachine_collection_main")
a:addWidget(a.layout)
a._image_bg1=a.layout:getUIByName("Image_bg")
a._image_bg2=a.layout:getUIByName("Image_page2Bg")
a._image_godanimalcollection=a.layout:getUIByName("Image_godanimalcollection")
a._image_shizhuang=a.layout:getUIByName("Image_shizhuang")
a._image_godArm=a.layout:getUIByName("Image_godarm")
a._image_dress=a.layout:getUIByName("Image_dress")
a._image_pierre=a.layout:getUIByName("Image_heroSkin")
a._image_ploy=a.layout:getUIByName("Image_ploy")
a._panel_godanimalcollection=a.layout:getUIByName("Panel_effect1")
a._panel_shizhuangcollection=a.layout:getUIByName("Panel_effect2")
a._panel_dress=a.layout:getUIByName("Panel_effect4")
a._panel_godarm=a.layout:getUIByName("Panel_effect5")
a._panel_pierre=a.layout:getUIByName("Panel_effect6")
a._panel_ploy=a.layout:getUIByName("Panel_effect7")
a._image_godAnimalBg=a.layout:getUIByName("Image_godanimalBg")
a._image_shizhuangBg=a.layout:getUIByName("Image_shizhuangBg")
a._image_godArmBg=a.layout:getUIByName("Image_godarmbg")
a._image_dressbgBg=a.layout:getUIByName("Image_dressbg")
a._image_peirreBg=a.layout:getUIByName("Image_heroSkinBg")
a._image_ployBg=a.layout:getUIByName("Image_ployBg")
a._panel_receive=a.layout:getUIByName("Panel_effect3")
a._label_others=a.layout:getUIByName("Label_others")
a._label_others:setText(string.format(lang("translate_2900"),a.name))
g.util.addLabelStroke(a._label_others,ccc3(0,0,0))
a._image_red_godanimal=a.layout:getUIByName("Image_red_godanimal")
a._image_red_shizhuang=a.layout:getUIByName("Image_red_shizhuang")
a._image_godArmRed=a.layout:getUIByName("Image_red_godarm")
a._image_dressRed=a.layout:getUIByName("Image_red_dress")
a._image_pierreRed=a.layout:getUIByName("Image_red_heroSkin")
a._image_ployRed=a.layout:getUIByName("Image_red_ploy")
a._image_red_godanimal:setVisible(false)
a._image_red_shizhuang:setVisible(false)
a._image_godArmRed:setVisible(false)
a._image_dressRed:setVisible(false)
a._image_pierreRed:setVisible(false)
a._image_ployRed:setVisible(false)
a._image_leftRed=a.layout:getUIByName("Image_pageRed_left")
a._image_rightRed=a.layout:getUIByName("Image_pageRed_right")
a._image_leftRed:setVisible(false)
a._image_rightRed:setVisible(false)
a._button_right=a.layout:getUIByName("Button_pageRight")
a._button_left=a.layout:getUIByName("Button_pageLeft")
a._image_progressbg=a.layout:getUIByName("Image_prograssbg")
a._image_progressbg:setVisible(false)
a._button_thumbsup=a.layout:getUIByName("Button_thumbsup")
a._button_thumbsup:setVisible(false)
a._progress=a.layout:getUIByName("Image_prograss1")
a._progress:setVisible(false)
a._label_collection_score=a.layout:getUIByName("Label_collectionscore")
a._label_collection_score:setVisible(false)
a._button_shuoming=a.layout:getUIByName("Button_shuoming")
a._button_like_reward=a.layout:getUIByName("Button_thumbsupreceive")
a._label_likestimes=a.layout:getUIByName("Label_likestimes")
a._rp_like_reward=a.layout:getUIByName("Image_reddot_receive2")
a.layout:getUIByName("Label_others_0"):setVisible(false)
a._button_moreup=a.layout:getUIByName("Button_moreup")
a._button_moredown=a.layout:getUIByName("Button_moredown")
a._panel_overview=a.layout:getUIByName("Panel_overview")
a._button_receive2=a.layout:getUIByName("Button_receive2")
a._button_moreup:setVisible(false)
a._button_moredown:setVisible(false)
a._panel_overview:setVisible(false)
a._button_receive2:setVisible(false)
a._button_shuoming:setVisible(false)
a._button_like_reward:setVisible(false)
a._label_likestimes:setVisible(false)
a._rp_like_reward:setVisible(false)
a._panel_boxlocation=a.layout:getUIByName("Panel_boxlocation")
a._panel_boxlocation:setVisible(false)
a._panel_godanimalcollection:setTag(1)
a._panel_shizhuangcollection:setTag(2)
a._panel_godarm:setTag(3)
a._panel_dress:setTag(4)
a._panel_pierre:setTag(5)
a._panel_ploy:setTag(6)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
local b={
function()a:godAnimalCollectionHandler()end,
function()a:shiZhuangHandler()end,
function()a:halidomHandler()end,
function()a:dressHandler()end,
function()a:pierreHandler()end,
function()a:ployHandler()end
}
local c={529,530,532,531,529,529}
local function d(a,d)
local e=a:getTag()
if d==TOUCH_EVENT_BEGAN then
a:setScale(1.02)
AudioEngine.playEffectByID(c[e])
else
local f=false
if d==TOUCH_EVENT_ENDED then
f=true
if b[e]then
b[e]()
end
elseif d==TOUCH_EVENT_CANCELED then
f=true
end
if f then
a:setScale(1)
end
end
end
a._panel_godanimalcollection:addTouchEventListener(d)
a._panel_shizhuangcollection:addTouchEventListener(d)
a._panel_dress:addTouchEventListener(d)
a._panel_godarm:addTouchEventListener(d)
a._panel_pierre:addTouchEventListener(d)
a._panel_ploy:addTouchEventListener(d)
a:addNodeEffect()
end
_BT(_M,"addOtherData",1089,"removeOtherData",834)
_B(_M,"refreshUI",2)
_BT(_M,"godAnimalCollectionHandler",2213,"shiZhuangHandler",2212,"godArmHandler",2214,"dressHandler",2211,"halidomHandler",2215,"pierreHandler",2216,"ployHandler",2217)
_B(_M,"initTimer",2,"_lessTimerChangeFunc",2311,"_lessTimerComplete",168,"removeTime",2120,"loadRes",2,"removeRes",2,"addNoter",2,"removeNoter",2,"createTabSound",5102,"createEventTable",6017)
function pageChange(a,b)
local c=a._curIndex+b
if c>#PAGE_INDEX then
c=#PAGE_INDEX
end
if c<1 then
c=1
end
if c~=a._curIndex then
a._curIndex=c
a:updatePageBtn()
a:updateCurIndex()
a:visiblePanel()
end
end
_B(_M,"updatePageBtn",5419,"updateCurIndex",5959)
_BT(_M,"like",5889)
_B(_M,"checkIsCanShowEff",5778)
function addNodeEffect(a)
local b=g.mainData_TM.collectionData:getCollectionConfigStaticData()[1]
local c=b.entrance_effect
if not c or#c==0 then
return
end
local d={
[1]="_image_shizhuang",
[2]="_image_godanimalcollection",
[3]="_image_dress",
[4]="_image_godArm",
[5]="_image_pierre",
[6]="_image_ploy"
}
for e,f in pairs(c)do
if a:checkIsCanShowEff(f,e)then
local h={}
h.type=g.modelConst.MT_NORMALEFFECT
h.motion_id=f
h.path="MagicEffect/"
local i=g.actionDisplayManager:getActionSprite(h)
i:play()
i:setPosition(ccp(a[PANEL_NODE[IMGINDEXCHANGE[e]]]:getContentSize().width/2,a[PANEL_NODE[IMGINDEXCHANGE[e]]]:getContentSize().height/2))
a[PANEL_NODE[IMGINDEXCHANGE[e]]]:addNode(i)
a[d[IMGINDEXCHANGE[e]]]:setVisible(false)
end
end
end
_BT(_M,"getName",385)
_B(_M,"removeEffect",2,"dispose",3802) end)
