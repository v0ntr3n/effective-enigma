local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=
_P.rm local _RU=_P.ru _R("game/modules/beauty/BeautyDetailAttrPanel",function(...)module(...,_SU"BasePanel",_PS)
DetailAttrItemCommon=_RM"beauty.component.detailAttr.DetailAttrItemCommon"_B(_M,"ctor",2694)function initLayout(a)a.panel=g.
baseJsonUI:new("UI_heroDetailAttr_panel")a:addWidget(a.panel)a.listView=a.panel:getUIByName("ListView_attr")local b=g.
mainData.beautyData:getAttrs()local c=DetailAttrItemCommon:new()c:setAttr(b)a.listView:pushBackCustomItem(c)end function
getName(a)return g.panelNameConst.beautyDetailAttrPanel end end)_R("game/modules/beauty/BeautyItem",function(...)module(...,
seeall("lib.Class"),_PS)function ctor(a,...)super.ctor(a,...)a.attrMap={}a.attr_show_map={}end _B(_M,"setDbItem",576,
"setLevel",1248)function getMaxLevel(a)return#a.dbItem["point"]end function getNextLevel(a)if a.reinforce_level>=a:
getMaxLevel()then return nil else return a.reinforce_level+1 end end function getAttrAdd(a)local b=a:getNextLevel()if not b
then return nil end return a.dbItem["attr"..b]end _B(_M,"getNextCost",2972,"isReinforceLimit",880)function _calculateAttr(a)a
.attrMap={}a.attrMapShow={}a.charm=0 for b=1,a.reinforce_level do g.attrUtil:addAttrs(a.attrMap,a.dbItem["attr"..b])a.charm=a
.charm+a.dbItem["point"][b]end a.attrMapShow=g.attrUtil:getAttrList(a.attrMap)local c=g.mainData.beautyData.sortTable table.
sort(a.attrMapShow,function(a,b)return(c[a[1]]or 100)<(c[b[1]]or 100)end)end function getCharm(a)return a.charm end function
getNextCharm(a)return a.dbItem["point"][a:getNextLevel()]end function isShowBeautyToken(a)return a.dbItem["intro_on"]==1 end
end)_R("game/modules/beauty/BeautyMainPanel",function(...)module(...,_SU"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"TabButtonList=_RU"TabButtonList"PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
BeautyMainCell=_RM"beauty.component.BeautyMainCell"BeautySkillCell=_RM"beauty.component.BeautySkillCell"BeautyProxy=_RM
"beauty.BeautyProxy"PAGE_OF_QUALITY={[6]=1,[7]=2,[8]=3,[9]=4,[10]=5,[11]=6}QUALITY_OF_PAGE={[1]=6,[2]=7,[3]=8,[4]=9,[5]=10,[6
]=11}function getName(a)return g.panelNameConst.beautyMainPanel end function dispose(a)a.proxy=nil a:unregNoter()super.
dispose(a)end function regNoter(a)regNotification(g.noteConst.NOTE_BEAUTY_REEL_UP,a.update,a)regNotification(g.noteConst.
NOTE_BEAUTY_SKILL_UP,a.update,a)end function unregNoter(a)removeNotification(g.noteConst.NOTE_BEAUTY_REEL_UP,a
)removeNotification(g.noteConst.NOTE_BEAUTY_SKILL_UP,a)end function ctor(a,b,c)super.ctor(a)a.proxy=BeautyProxy:ins()a.page=1
a.proxy:checkDataAvialable(function()a:_initLayout()a:_initListView()a:_initButtons()a:regNoter()a:update()end)end function
_initLayout(a)a.panel=g.baseJsonUI:new("UI_beauty")a:addWidget(a.panel)a.listview=a.panel:getUIByName("ListView_beauty")a.
listviewSkill=a.panel:getUIByName("ListView_skill")a.panelSkill=a.panel:getUIByName("Panel_skill")a.panelSkill:setVisible(
false)a.labelCharm=a.panel:getUIByName("Label_pointnum")a.imageCharm=a.panel:getUIByName("Image_pointnum")a.labelTitle1=a.
panel:getUIByName("Label_30")a.labelTitle2=a.panel:getUIByName("Label_31")a.labelTitle3=a.panel:getUIByName("Label_anjin")a.
labelTitle4=a.panel:getUIByName("Label_zijin")a.labelTitle5=a.panel:getUIByName("Label_caijin")a.labelTitle6=a.panel:
getUIByName("Label_panjin")a.buttonHong=a.panel:getUIByName("Button_hong")a.buttonJin=a.panel:getUIByName("Button_jin")a.
buttonAnJin=a.panel:getUIByName("Button_anjin")a.buttonZiJin=a.panel:getUIByName("Button_zijin")a.buttonCaiJin=a.panel:
getUIByName("Button_caijin")a.buttonPanJin=a.panel:getUIByName("Button_panjin")a.panel:addEvent(a:createTabEvent())a.panel:
addTouchBeginSoundMap(a:createTabSound())a:initResetPanel()end function initResetPanel(a)a.panelReset=a.panel:getUIByName(
"Panel_xz")local function b(b,c)if c==TOUCH_EVENT_ENDED then g.moduleManager.open(g.panelNameConst.beautyResetPanel,{quality=
QUALITY_OF_PAGE[a.page]})end end a.panelReset:addTouchEventListener(b)end function createTabEvent(a)local b={}b["Button_exit"
]=function()a:close()end b["Button_attribute_all"]=function()g.moduleManager.open(g.panelNameConst.beautyDetailAttrPanel)end
return b end function createTabSound(a)local b={}b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_attribute_all"]
=g.soundConst.SOUND_UI_NORMAL_CLICK return b end function _initListView(a)a._listViewAdapter=ListViewWithBaseCellAdapter:new(
)a._listViewAdapter:regUI(a.listview,BeautyMainCell,230,30,1,250,0)a._listViewAdapterSkill=ListViewWithBaseCellAdapter:new()a
._listViewAdapterSkill:regUI(a.listviewSkill,BeautySkillCell,350,30,1,100,0)end function _initButtons(a)a.tabButtonsMenu=
TabButtonList:new()local b={[a.buttonHong]=5,[a.buttonJin]=5,[a.buttonAnJin]=5,[a.buttonZiJin]=5,[a.buttonCaiJin]=5,[a.
buttonPanJin]=5}a.tabButtonsMenu:setTouchBeginSoundMap(b)local c={}c[a.buttonHong]=function()a:onPage(1)end c[a.buttonJin]=
function()a:onPage(2)end c[a.buttonAnJin]=function()a:onPage(3)end c[a.buttonZiJin]=function()a:onPage(4)end c[a.buttonCaiJin
]=function()a:onPage(5)end c[a.buttonPanJin]=function()a:onPage(6)end a.tabButtonsMenu:setButtons(c)a.tabButtonsMenu:
setDefaultSelect(a.buttonHong)g.util.addLabelStroke(a.labelTitle2,ccc3(0x9e,0x29,0x1b))g.util.addLabelStroke(a.labelTitle1,
ccc3(0x6b,0x1f,0x1f))g.util.addLabelStroke(a.labelTitle3,ccc3(0x2c,0x09,0x03))g.util.addLabelStroke(a.labelTitle4,ccc3(0x66,
0x2f,0x03))g.util.addLabelStroke(a.labelTitle5,ccc3(0xb8,0x74,0x06))g.util.addLabelStroke(a.labelTitle6,ccc3(0x5b,0x30,0x0a))
a["labelTitle2"]:setScale(0.8)a["labelTitle3"]:setScale(0.8)a["labelTitle4"]:setScale(0.8)a["labelTitle5"]:setScale(0.8)a[
"labelTitle6"]:setScale(0.8)end function onPage(a,b)a.page=b for c=1,6 do a["labelTitle"..c]:setScale(b==c and 1 or 0.8)end a
:update()end function update(a)local b=g.databaseManager.beautyReelReader:getAllIds()local c={}for d,e in ipairs(b)do local f
=g.databaseManager.beautyReelReader:getRowById(e)if PAGE_OF_QUALITY[f.quality]==a.page then table.insert(c,e)end end a.
_listViewAdapter:resetData(c)local h=g.mainData.beautyData.charm local i=g.mainData.beautyData.goldCharm local j=g.mainData.
beautyData.darkGoldCharm local k=g.mainData.beautyData.purpleGoldCharm local l=g.mainData.beautyData.colorGoldCharm local m=g
.mainData.beautyData.trayGoldCharm local n={"point","point2","point3","point4","point5","point6"}a.labelCharm:setText(({h,i,j
,k,l,m})[a.page])a.imageCharm:loadTexture(string.format("%sbeauty/%s.png",g.resPathConst.UiSource,n[a.page]))local o={}if a.
page==1 then o=g.databaseManager.beautySkillReader:getSkillTypeByQuality(6)elseif a.page==2 then o=g.databaseManager.
beautySkillReader:getSkillTypeByQuality(7)elseif a.page==3 then o=g.databaseManager.beautySkillReader:getSkillTypeByQuality(8
)elseif a.page==4 then o=g.databaseManager.beautySkillReader:getSkillTypeByQuality(9)elseif a.page==5 then o=g.
databaseManager.beautySkillReader:getSkillTypeByQuality(10)else o=g.databaseManager.beautySkillReader:getSkillTypeByQuality(
11)end a._listViewAdapterSkill:resetData(o)end end)_R("game/modules/beauty/BeautyPanel",function(...)module(...,_SU
"BasePanel",_PS)ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"BeautyReelCostSlot=_RM
"beauty.component.BeautyReelCostSlot"BeautyAttrCell=_RM"beauty.component.BeautyAttrCell"BeautyProxy=_RM"beauty.BeautyProxy"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"UIEffectUtil=require"ui.UIEffectUtil"function getName(a)return g.
panelNameConst.beautyPanel end _B(_M,"dispose",2519)function regNoter(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.
updateItem,a)regNotification(g.noteConst.BEAUTY_HERO_REDPOINT_REFRESH,a.updateRedPoint,a)end function unregNoter(a
)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.BEAUTY_HERO_REDPOINT_REFRESH,a)end function
ctor(a,b,c)super.ctor(a)a.proxy=BeautyProxy:ins()a.id=c a.proxy:checkDataAvialable(function()a:_initLayout()a:_initRight()a:
regNoter()a:loadRes()a:update()a:openEffect()end)end function loadRes(a)g.assetManager:loadRes"common/meirenhuijuanTX_dakai"
end function removeRes(a)g.assetManager:removeRes"common/meirenhuijuanTX_dakai"end function _initLayout(a)a.panel=g.
baseJsonUI:new"UI_beauty_hero"a:addWidget(a.panel)a.listview=a.panel:getUIByName"ListView_attr"a.listviewNext=a.panel:
getUIByName"ListView_next"a.panelBeauty=a.panel:getUIByName"Panel_beauty2"a.labelName=a.panel:getUIByName"Label_namein2"a.
labelCost=a.panel:getUIByName"Label_nums"a.labelLevel=a.panel:getUIByName"Label_titlein"a.imgFavorite0=a.panel:getUIByName
"Image_like1"a.imgFavorite0:setTouchEnabled(true)a.imgFavorite1=a.panel:getUIByName"Image_like2"a.imgFavorite1:
setTouchEnabled(true)a.buttonLevelUp=a.panel:getUIByName"Button_up2"a.buttonActivate=a.panel:getUIByName"Button_up"a.
labelMax1=a.panel:getUIByName"Label_next_max1"a.labelMax2=a.panel:getUIByName"Label_next_max2"a.imageReel=a.panel:getUIByName
"Image_juanzhou2"a.imageName=a.panel:getUIByName"Image_di2"a.imgAffixBg=a.panel:getUIByName"Image_affixbg"a.panelUI=a.panel:
getUIByName"Panel_ui"a.Image_redpoint=a.panel:getUIByName"Image_redpoint"a.button_keepsape=a.panel:getUIByName
"Button_keepsape"local b=g.mainData.beautyData.beautyReelMap[a.id]a.button_keepsape:setVisible(b:isShowBeautyToken())g.util.
addLabelStroke(a.panel:getUIByName"Label_title",ccc3(0x9e,0x29,0x1b))g.util.addLabelStroke(a.panel:getUIByName"Label_shengji"
,ccc3(0x9e,0x29,0x1b))g.util.addLabelStroke(a.panel:getUIByName"Label_attr",ccc3(0x42,0x1f,0x1b))g.util.addLabelStroke(a.
panel:getUIByName"Label_next",ccc3(0x42,0x1f,0x1b))a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())a:updateRedPoint()end function addEffect(a,b,c,d)local e={}e.type=g.modelConst.MT_NORMALEFFECT e.motion_id=b
e.path="common/"local f=g.actionDisplayManager:getActionSprite(e)c:addNode(f,d)f:play()return f end function openEffect(a,b)
local c=function(a,b,c,d,e)local f=60 a:setVisible(false)local g,h=a:getPosition()a:setPosition(ccp(g-d.x,h-d.y))local i=
CCArray:create()i:addObject(CCDelayTime:create(b/f))local j=function()a:setVisible(true)end i:addObject(CCCallFunc:create(j))
i:addObject(CCMoveBy:create((c-b)/f,d))if e then i:addObject(CCCallFunc:create(e))end a:runAction(CCSequence:create(i))end
local d=function()UIEffectUtil:delayDoCallback(a.panelBeauty,1,function()a.reel1=g.spineSpriteManager:getEffectSprite(
"meirenhuijuanlh","meirenhuijuanlh",1)a.reel1:setPosition(ccp(595-128,327-78))a.reel1:setZOrder(-10)a.reel1:setScaleY(.95)a.
panelBeauty:addChild(a.reel1)a.reel1:playAnimation("meirenhuijuan_dakai02",false)a.reel1:addEventListener(g.spineEventConst.
END_EVENT,function(b)a.reel1:playAnimation"meirenhuijuan_jingzhi02"end)a.reel2=g.spineSpriteManager:getEffectSprite(
"meirenhuijuanlh","meirenhuijuanlh",1)a.reel2:setPosition(ccp(595-128,327-78))a.reel2:setZOrder(10)a.reel2:setScaleY(.95)a.
panelBeauty:addChild(a.reel2)a.reel2:playAnimation("meirenhuijuan_dakai01",false)a.reel1:addEventListener(g.spineEventConst.
END_EVENT,function(b)a.reel2:playAnimation"meirenhuijuan_jingzhi01"end)AudioEngine.playEffectByID(417)end)local b=ccp(320,50)
local c=a.item.dbItem.lihui local d=g.databaseManager.spineLihuiReader:getRowById(c)local e=g.databaseManager.spineReader:
getRowById(d.spine_id)a.reelBg=ImageView:create()a.panelBeauty:addChild(a.reelBg)a.reelBg:setAnchorPoint(ccp(.5,.5))a.reelBg:
loadTexture(string.format("%s%s.png",g.resPathConst.Lihui,d.png_name))a.dituPos=ccp(0,0)if d.png_pos then a.dituPos=ccp(d.
png_pos[1],d.png_pos[2])end a.reelBg:setPosition(ccp(a.dituPos.x+b.x,a.dituPos.y+b.y))a.reelBg:setZOrder(-1)local f=string.
format("%slihui/%s.json",g.resPathConst.SpineRes,e.json)local h=string.format("%slihui/%s.atlas",g.resPathConst.SpineRes,e.
atlas)a.reel=g.spineSpriteManager:_getSpineSprite(f,h,1)a.reel:setPosition(b)a.reel:setZOrder(0)a.effect=a:addEffect(a.item.
dbItem.effect,a.panelBeauty,1)a.effect:setPosition(b)if a.item.reinforce_level<=0 then a.reel:setGray(1)g.util:shader(a.
reelBg,1,true)a.effect:setVisible(false)else a.effect:setVisible(true)end a.panelBeauty:addChild(a.reel)a.reel:setVisible(
true)a.reelBg:setVisible(true)a.reel:playAnimation"LIHUI"a.imageName:setVisible(true)a.imgAffixBg:setVisible(true)a.panelCost
:setVisible(true)local i=a.item.reinforce_level<=0 if i then a.buttonActivate:setVisible(true)elseif not a.isLevelMax then a.
buttonLevelUp:setVisible(true)end end d()a.imageReel:setVisible(false)if b then b()end end function seeDetail(a,b)a.panelUI:
setVisible(not b)local c=b and ccp(420,50)or ccp(320,50)if a.reel then a.reel:setPosition(c)end if a.reelBg then a.reelBg:
setPosition(ccp(a.dituPos.x+c.x,a.dituPos.y+c.y))end if a.effect then a.effect:setPosition(c)end end function createTabEvent(
a)local b={}b.Button_exit=function()a:close()end b.Button_up=function()a:levelUp()end b.Button_up2=function()a:levelUp()end b
.Image_like1=function()a:setFavorite()end b.Image_like2=function()a:setFavorite()end b.Image_bgmain=function()a:seeDetail(
false)end b.Button_see=function()a:seeDetail(true)end b.Panel_beauty2=function()a:speak()end b.Button_keepsape=function()a:
openBeautyToken()end return b end function createTabSound(a)local b={}b.Button_exit=g.soundConst.SOUND_UI_NORMAL_BACK b.
Button_up=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_up2=g.soundConst.SOUND_UI_NORMAL_CLICK b.Image_like1=g.soundConst.
SOUND_UI_NORMAL_CLICK b.Image_like2=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_see=g.soundConst.SOUND_UI_NORMAL_CLICK b.
Button_keepsape=g.soundConst.SOUND_UI_NORMAL_CLICK return b end _B(_M,"openBeautyToken",3722,"speak",3600)function
_initRight(a)a.slot=BeautyReelCostSlot:new()a.panelCost=a.panel:getUIByName"Panel_cost"a.slot:regUi(a.panelCost)a.
_listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listview,BeautyAttrCell,22,0,2,140,0)a.
_listViewAdapterNext=ListViewWithBaseCellAdapter:new()a._listViewAdapterNext:regUI(a.listviewNext,BeautyAttrCell,22,0,2,140,0
)end function update(a)a.item=g.mainData.beautyData.beautyReelMap[a.id]a.labelName:setText(a.item.dbItem.name)a.labelMax1:
setVisible(false)a.labelMax2:setVisible(false)if a.item.reinforce_level==0 then a.labelLevel:setText(lang"ui_3792")a.
buttonActivate:setVisible(true)a.buttonLevelUp:setVisible(false)else a.labelLevel:setText(a.item.reinforce_level-1)a.
buttonActivate:setVisible(false)a.buttonLevelUp:setVisible(true)end local b=a.item.attrMapShow local c=a.item:getAttrAdd()
local d={}for e,f in ipairs(b)do local h=g.databaseManager.affixReader:getName(f[1])local i=g.databaseManager.affixReader:
getShowValue(f[1],f[2])table.insert(d,{name=h,value=i})end if next(d)then local j=a.item.dbItem.quality==6 and lang"ui_3724"
or a.item.dbItem.quality==7 and lang"translate_3008"or a.item.dbItem.quality==8 and lang"translate_3171"or a.item.dbItem.
quality==9 and lang"translate_3503"or a.item.dbItem.quality==10 and lang"translate_3809"or lang"translate_4278"table.insert(d
,{name=j,value=a.item:getCharm()})end a._listViewAdapter:resetData(d)local k={}if c then local l=clone(c)local m=g.mainData.
beautyData.sortTable table.sort(l,function(a,b)return m[a[1]]<m[b[1]]end)for n,o in ipairs(l)do local p=g.databaseManager.
affixReader:getName(o[1])local q=g.databaseManager.affixReader:getShowValue(o[1],o[2])table.insert(k,{name=p,value="+"..q})
end local r=a.item.dbItem.quality==6 and lang"ui_3724"or a.item.dbItem.quality==7 and lang"translate_3008"or a.item.dbItem.
quality==8 and lang"translate_3171"or a.item.dbItem.quality==9 and lang"translate_3503"or a.item.dbItem.quality==10 and lang
"translate_3809"or lang"translate_4278"table.insert(k,{name=r,value="+"..a.item:getNextCharm()})else a.isLevelMax=true a.
buttonLevelUp:setVisible(false)a.labelMax1:setVisible(true)a.labelMax2:setVisible(true)end a._listViewAdapterNext:resetData(k
)a:updateFavorite()a:updateItem()end function updateFavorite(a)local b=a.item.dbItem.quality local c if b==6 then c=g.
mainData.beautyData.favorite elseif b==7 then c=g.mainData.beautyData.favoriteGold elseif b==8 then c=g.mainData.beautyData.
favoriteDarkGold elseif b==9 then c=g.mainData.beautyData.favoritePurpleGold elseif b==10 then c=g.mainData.beautyData.
favoriteColorGold else c=g.mainData.beautyData.favoriteTrayGold end if c==a.id then a.imgFavorite0:setVisible(false)a.
imgFavorite1:setVisible(true)else a.imgFavorite1:setVisible(false)a.imgFavorite0:setVisible(true)end end function updateItem(
a)local b=a.item:getNextCost()if not b then a.panelCost:setVisible(false)a.labelCost:setVisible(false)return end b=b[1]a.slot
:addContent(b[2])local c=g.mainData.bagData:getNumByTempId(b[2])a.labelCost:setText(string.format("%s/%s",c,b[3]))if c>=b[3]
then a.labelCost:setColor(ccc3(0xff,0xc8,0x5c))g.util.addLabelStroke(a.labelCost,ccc3(0x9e,0x29,0x1b))else a.labelCost:
setColor(ccc3(0xdc,0x37,0x37))g.util.addLabelStroke(a.labelCost,ccc3(0x9e,0x29,0x1b),0)end end function levelUp(a)local b=a.
item.reinforce_level<=0 a.proxy:reelLevelUp(a.id,function()sendNotification(g.noteConst.NOTE_BEAUTY_REEL_UP)FormationTipUtil:
showFcTip()a:update()if b then a.reel:setGray(0)g.util:shader(a.reelBg,0,true)a.effect:setVisible(true)end end)end function
setFavorite(a)a.proxy:setFavorite(a.id,function()a:updateFavorite()end)end function updateRedPoint(a)a.Image_redpoint:
setVisible(g.mainData.beautyTokenData:isCheckTokenEnterceRedPoint(a.id))end end)_R("game/modules/beauty/BeautyProxy",function
(...)module(...,_SC"BaseProxy",_PS)FormationTipUtil=_RM"heroFormation.FormationTipUtil"_B(_M,"ins",951,"ctor",223)function
essentialData(a)return{g.mainData.beautyData}end function reelLevelUp(a,b,c)if not a:isReelCanLevelUp(b)then return end g.
network:sendMsg(g.netConst.CS_BEAUTY_REEL_UP,function()a:onReelLevelUp(b,c)end,{b})end function onReelLevelUp(a,b,c)local d=g
.mainData.beautyData.beautyReelMap[b]local e=d:getNextLevel()if e then local f=d:getNextCharm()if d.dbItem.quality==6 then g.
mainData.beautyData.charm=g.mainData.beautyData.charm+f if g.mainData.beautyData.favorite<=0 then g.mainData.beautyData.
favorite=b end elseif d.dbItem.quality==7 then g.mainData.beautyData.goldCharm=g.mainData.beautyData.goldCharm+f if g.
mainData.beautyData.favoriteGold<=0 then g.mainData.beautyData.favoriteGold=b end elseif d.dbItem.quality==8 then g.mainData.
beautyData.darkGoldCharm=g.mainData.beautyData.darkGoldCharm+f if g.mainData.beautyData.favoriteDarkGold<=0 then g.mainData.
beautyData.favoriteDarkGold=b end elseif d.dbItem.quality==9 then g.mainData.beautyData.purpleGoldCharm=g.mainData.beautyData
.purpleGoldCharm+f if g.mainData.beautyData.favoritePurpleGold<=0 then g.mainData.beautyData.favoritePurpleGold=b end elseif
d.dbItem.quality==10 then g.mainData.beautyData.colorGoldCharm=g.mainData.beautyData.colorGoldCharm+f if g.mainData.
beautyData.favoriteColorGold<=0 then g.mainData.beautyData.favoriteColorGold=b end else g.mainData.beautyData.trayGoldCharm=g
.mainData.beautyData.trayGoldCharm+f if g.mainData.beautyData.favoriteTrayGold<=0 then g.mainData.beautyData.favoriteTrayGold
=b end end d:setLevel(e)g.mainData.beautyData:setCalculateFlag()end if c then c()end end function isReelCanLevelUp(a,b)local
c=g.mainData.beautyData.beautyReelMap[b]local d=c:getNextLevel()if not d then g.alertSuspend:showAlert(lang("translate_2940")
)return false end local e=c:getNextCost()[1]local f=g.mainData.bagData:getNumByTempId(e[2])if e[3]>f then g.moduleManager.
open(g.panelNameConst.bagGuidePanel,{type="item",data=e[2]})return false else return true end end function skillLevelUp(a,b,c
)if not a:isSkillCanLevelUp(b)then return end g.network:sendMsg(g.netConst.CS_BEAUTY_SKILL_UP,function()a:onSkillLevelUp(b,c)
end,{b})end function onSkillLevelUp(a,b,c)local d=g.mainData.beautyData.skills[b]if d>0 then nextLevelId=g.databaseManager.
beautySkillReader:getSkillRecord(b,d).levelup if not nextLevelId then return end else nextLevelId=g.databaseManager.
beautySkillReader:getBaseSkill(b)end local e=g.databaseManager.beautySkillReader:getRowById(nextLevelId)g.mainData.beautyData
.skills[b]=e.level local f=e.cost if e.quality==6 then g.mainData.beautyData.charm=g.mainData.beautyData.charm-f elseif e.
quality==7 then g.mainData.beautyData.goldCharm=g.mainData.beautyData.goldCharm-f elseif e.quality==8 then g.mainData.
beautyData.darkGoldCharm=g.mainData.beautyData.darkGoldCharm-f elseif e.quality==9 then g.mainData.beautyData.purpleGoldCharm
=g.mainData.beautyData.purpleGoldCharm-f elseif e.quality==10 then g.mainData.beautyData.colorGoldCharm=g.mainData.beautyData
.colorGoldCharm-f else g.mainData.beautyData.trayGoldCharm=g.mainData.beautyData.trayGoldCharm-f end if c then c()end end
function isSkillCanLevelUp(a,b)local c=g.mainData.beautyData.skills[b]local d if c>0 then d=g.databaseManager.
beautySkillReader:getSkillRecord(b,c).levelup if not d then g.alertSuspend:showAlert(lang("translate_2940"))return false end
else d=g.databaseManager.beautySkillReader:getBaseSkill(b)end local e=g.databaseManager.beautySkillReader:getRowById(d)local
f=e.cost local h local i=""if e.quality==6 then h=g.mainData.beautyData.charm i=lang("ui_3724")elseif e.quality==7 then h=g.
mainData.beautyData.goldCharm i=lang("translate_3008")elseif e.quality==8 then h=g.mainData.beautyData.darkGoldCharm i=lang(
"translate_3171")elseif e.quality==9 then h=g.mainData.beautyData.purpleGoldCharm i=lang("translate_3503")elseif e.quality==
10 then h=g.mainData.beautyData.colorGoldCharm i=lang("translate_3809")else h=g.mainData.beautyData.trayGoldCharm i=lang(
"translate_4278")end if f>h then g.alertSuspend:showAlert(i..lang("qw_29"))return false else return true end end function
setFavorite(a,b,c)local d=g.mainData.beautyData.beautyReelMap[b]if d.reinforce_level<=0 then g.alertSuspend:showAlert(lang(
"translate_2942"))return end if d.dbItem.quality==6 then if g.mainData.beautyData.favorite==b then g.alertSuspend:showAlert(
lang("translate_2943"))else g.network:sendMsg(g.netConst.CS_BEAUTY_SET_FAVORITE,function(a,d)g.mainData.beautyData.favorite=b
g.alertSuspend:showAlert(lang("translate_2943"))if c then c()end end,{b})end elseif d.dbItem.quality==7 then if g.mainData.
beautyData.favoriteGold==b then g.alertSuspend:showAlert(lang("translate_2943"))else g.network:sendMsg(g.netConst.
CS_BEAUTY_SET_FAVORITE,function(a,d)g.mainData.beautyData.favoriteGold=b g.alertSuspend:showAlert(lang("translate_2943"))if c
then c()end end,{b})end elseif d.dbItem.quality==8 then if g.mainData.beautyData.favoriteDarkGold==b then g.alertSuspend:
showAlert(lang("translate_2943"))else g.network:sendMsg(g.netConst.CS_BEAUTY_SET_FAVORITE,function(a,d)g.mainData.beautyData.
favoriteDarkGold=b g.alertSuspend:showAlert(lang("translate_2943"))if c then c()end end,{b})end elseif d.dbItem.quality==9
then if g.mainData.beautyData.favoritePurpleGold==b then g.alertSuspend:showAlert(lang("translate_2943"))else g.network:
sendMsg(g.netConst.CS_BEAUTY_SET_FAVORITE,function(a,d)g.mainData.beautyData.favoritePurpleGold=b g.alertSuspend:showAlert(
lang("translate_2943"))if c then c()end end,{b})end elseif d.dbItem.quality==10 then if g.mainData.beautyData.
favoriteColorGold==b then g.alertSuspend:showAlert(lang("translate_2943"))else g.network:sendMsg(g.netConst.
CS_BEAUTY_SET_FAVORITE,function(a,d)g.mainData.beautyData.favoriteColorGold=b g.alertSuspend:showAlert(lang("translate_2943")
)if c then c()end end,{b})end elseif d.dbItem.quality==11 then if g.mainData.beautyData.favoriteTrayGold==b then g.
alertSuspend:showAlert(lang("translate_2943"))else g.network:sendMsg(g.netConst.CS_BEAUTY_SET_FAVORITE,function(a,d)g.
mainData.beautyData.favoriteTrayGold=b g.alertSuspend:showAlert(lang("translate_2943"))if c then c()end end,{b})end end end
function resetSkill(a,b,c)g.network:sendMsg(g.netConst.CS_BEAUTY_RESET,function()a:onResetSkill(b,c)end,{b})end function
onResetSkill(a,b,c)g.mainData.beautyData.skills=g.mainData.beautyData.skills or{}g.mainData.beautyData.resetLeftTime=g.mainData.beautyData.resetLeftTime or{}local d=g.databaseManager.beautySkillReader:getSkillTypeByQuality(b)for e,f in pairs(d)do local h=tonumber(g.
mainData.beautyData.skills[f])or 0 local i=0 if h>0 then for j=1,h do local k=g.databaseManager.beautySkillReader:getSkillRecord(f,
j)i=i+k.cost end local l=g.databaseManager.beautySkillReader:getSkillRecord(f,h)g.mainData.beautyData.skills[f]=0 if l.
quality==6 then g.mainData.beautyData.charm=g.mainData.beautyData.charm+i elseif l.quality==7 then g.mainData.beautyData.
goldCharm=g.mainData.beautyData.goldCharm+i elseif l.quality==8 then g.mainData.beautyData.darkGoldCharm=g.mainData.
beautyData.darkGoldCharm+i elseif l.quality==9 then g.mainData.beautyData.purpleGoldCharm=g.mainData.beautyData.
purpleGoldCharm+i elseif l.quality==10 then g.mainData.beautyData.colorGoldCharm=g.mainData.beautyData.colorGoldCharm+i else
g.mainData.beautyData.trayGoldCharm=g.mainData.beautyData.trayGoldCharm+i end end end g.mainData.beautyData.resetLeftTime[b]=
g.timeManager:getServerTime()if c then c()end end function isCanResetSkill(a,b)local sk=g.mainData.beautyData.skills or{}local c=g.databaseManager.beautySkillReader:
getSkillTypeByQuality(b)local d=false for e,f in pairs(c)do local h=tonumber(sk[f])or 0 if h>=1 then d=true end
end return d end end)_R("game/modules/beauty/BeautyResetPanel",function(...)module(...,_SU"BasePanel",_PS)
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"BeautyProxy=_RM"beauty.BeautyProxy"QUALITY_NAME={[6]=lang("ui_2359"),[7]=lang(
"ui_3331"),[8]=lang("ui_3892"),[9]=lang("ui_4094"),[10]=lang("ui_4383"),[11]=lang("ui_4800")}function ctor(a,b,c)super.ctor(a
) if type(c)~="table"or not c.quality then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._quality=tonumber(c.quality)or 6 a.proxy=BeautyProxy:ins()a:initLayout()a:setOutSideClose(true)end function initLayout(a)a.panel=g.
baseJsonUI:new("UI_beauty_reset")a:addWidget(a.panel)a._labelQuality=a.panel:getUIByName("Label_miaoshupinzhi")a.
_labelQuality:setText(QUALITY_NAME[a._quality]or"")a._labelQuality:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.
_quality)))a._labelTime=a.panel:getUIByName("Label_timenum")a._labelName=a.panel:getUIByName("Label_time")a.panel:addEvent(a:
createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:initTime()end function initTime(a)local rlt=g.mainData.beautyData and g.mainData.beautyData.resetLeftTime or{}local b=tonumber(rlt[a._quality])or 0 local c=g.timeUtil:getFormatPassDay(g.timeManager:getServerTime()-b)if c>30 then a.
_labelName:setText(lang("translate_4222"))a._labelTime:setVisible(false)a._labelName:setColor(ccc3(g.qualityColourConst.
getColourByQualityId(2)))else local d=b+2592000-g.timeManager:getServerTime()a._labelName:setText(lang("ui_4782"))a.
_labelName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(1)))a._labelTime:setVisible(true)a._labelTime:setText(g.
timeUtil:getDayTimeStringBySecond(d,true))a:removeTimePeriod()a._timeLblAdapterPeriod=LessTimeLabelAdapter:new()a.
_timeLblAdapterPeriod:regInfo(a._labelTime,a._lessTimerChangeFuncStage,a,a._lessTimerCompleteStage,a)a._timeLblAdapterPeriod:
setLessTime(d)end end _B(_M,"_lessTimerChangeFuncStage",1612)function _lessTimerCompleteStage(a)a._labelName:setText(lang(
"translate_4222"))a._labelTime:setVisible(false)end _B(_M,"removeTimePeriod",2122)function resetHandle(a)local rlt=g.mainData.beautyData and g.mainData.beautyData.resetLeftTime or{}local b=tonumber(rlt[a._quality])or 0 local c=g.timeUtil:getFormatPassDay(g.timeManager:getServerTime()-b)if c<=30 then g.
alertSuspend:showAlert(lang("translate_4223"))a:close()return end if not a.proxy:isCanResetSkill(a._quality)then g.
alertSuspend:showAlert(lang("translate_4224"))a:close()return end a.proxy:resetSkill(a._quality,function()sendNotification(g.
noteConst.NOTE_BEAUTY_SKILL_UP)g.alertSuspend:showAlert(lang("dota_reset_ok"))a:close()end)end function createTabEvent(a)
local b={}b["Button_back"]=function()a:close()end b["Button_use"]=function()a:resetHandle()end return b end function
createTabSound(a)local b={}b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_use"]=g.soundConst.
SOUND_UI_NORMAL_CLICK return b end _B(_M,"dispose",999)function getName(a)return g.panelNameConst.beautyResetPanel end end
)_R("game/modules/beauty/BeautySkillPreviewPanel",function(...)module(...,_SU"BasePanel",_PS)BeautySkillPreviewItem=_RM
"beauty.component.BeautySkillPreviewItem"_B(_M,"ctor",2787,"initPanel",3805)function initComp(a)local b={}local c=g.mainData.
beautyData.skills[a.data]or 0 local d=1 local e=g.databaseManager.beautySkillReader:getAllIds()for f,h in ipairs(e)do local i
=g.databaseManager.beautySkillReader:getRowById(h)if i.type==a.data then if i.quality==6 then d=1 elseif i.quality==7 then d=
3 elseif i.quality==8 then d=9 elseif i.quality==9 then d=13 elseif i.quality==10 then d=17 else d=21 end b[i.level]={i.level
,i.skill[d],c}end end local j=a.panel:getUIByName("ListView_preview")j:setDirection(1)j:setTouchEnabled(true)j:
setBounceEnabled(true)for k,l in ipairs(b)do item=BeautySkillPreviewItem:new()item:setData(l)j:pushBackCustomItem(item)end
end function getName(a)return g.panelNameConst.beautySkillPreviewPanel end _B(_M,"clear",221)end)_R(
"game/modules/beauty/component/BeautyAttrCell",function(...)module(...,_SU"BaseListViewCell",_PS)function ctor(a)super.ctor(a
)a.panel=g.baseJsonUI:new("UI_beauty_4")a.labelName=a.panel:getUIByName("Label_attrname")a.labelNum=a.panel:getUIByName(
"Label_attrnum")g.util.addLabelStroke(a.labelName,ccc3(0x42,0x1f,0x1b))g.util.addLabelStroke(a.labelNum,ccc3(0x42,0x1f,0x1b))
a:addChild(a.panel)end function setData(a,b,c)super.setData(a,b,c)a.labelName:setText(b.name)a.labelNum:setText(b.value)end
_B(_M,"dispose",224)end)_R("game/modules/beauty/component/BeautyMainCell",function(...)module(...,_SU"BaseListViewCell",_PS)
function ctor(a)super.ctor(a)a.panel=g.baseJsonUI:new("UI_beauty_cell")a.imgBeauty=a.panel:getUIByName("Image_beauty")a.
labelName=a.panel:getUIByName("Label_namein")g.util.addLabelStroke(a.labelName,ccc3(0x9e,0x29,0x1b))a:addChild(a.panel)a.
panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())end function createTabEvent(a)local b={}b[
"Panel_intro"]=function()a:onSelected()end return b end function createTabSound(a)local b={}b["Panel_intro"]=g.soundConst.
SOUND_CHAT_SEND_BTN return b end function setData(a,b,c)super.setData(a,b,c)local bd=g.mainData.beautyData if bd and(not bd.beautyReelMap or next(bd.beautyReelMap)==nil)then bd:initReel(bd.reels or{})end a.id=bd and bd.beautyReelMap[b]and b
or 1 a.item=bd and bd.beautyReelMap[a.id]or nil if not a.item then return end a.level=a.item.reinforce_level a:setStatus()end function setStatus(a)
local b=a.item.dbItem.name local c=a.item.dbItem.intro a.labelName:setText(b)local d=string.format("%sbeauty/%s.png",g.
resPathConst.Icon,c)a.imgBeauty:loadTexture(d)if a.level<=0 then g.util:shader(a.imgBeauty,1,false)else g.util:shader(a.
imgBeauty,0,false)end end function onSelected(a)g.moduleManager.open(g.panelNameConst.beautyPanel,a.id)end _B(_M,"dispose",
954)end)_R("game/modules/beauty/component/BeautyReelCostSlot",function(...)module(...,_SU"BaseSlotAdapter",_PS)function
_createIcon(a)local b=g.priceIconFactory:createIconById(4,a._data,1,g.priceTypeConst.TYPE_4,false,2,nil,true)return b end _B(
_M,"setIconOpacity",3116)end)_R("game/modules/beauty/component/BeautySkillCell",function(...)module(...,_SU"BaseListViewCell"
,_PS)BeautyProxy=_RM"beauty.BeautyProxy"function ctor(a)super.ctor(a)a.proxy=BeautyProxy:ins()a.panel=g.baseJsonUI:new(
"UI_beauty_5")a.panel:setTouchEnabled(false)a.panelSkill=a.panel:getUIByName("Panel_skill_0")a.labelSkillLv=a.panel:
getUIByName("Label_sl_0")g.util.addLabelStroke(a.labelSkillLv,ccc3(0x9e,0x29,0x1b))a.labelSkill=a.panel:getUIByName(
"Label_levelskill")g.util.addLabelStroke(a.labelSkill,ccc3(0x9e,0x29,0x1b))a.labelDes=a.panel:getUIByName("Label_des_0")g.
util.addLabelStroke(a.labelDes,ccc3(0x9e,0x29,0x1b))a.labelSkillCost=a.panel:getUIByName("Label_nums_0")a.buttonLevelUp=a.
panel:getUIByName("Button_level_0")a.buttonActivate=a.panel:getUIByName("Button_active_0")a.imgSkillFrame=ImageView:create()a
.imgSkillFrame:ignoreAnchorPointForPosition(false)a.panelSkill:addChild(a.imgSkillFrame)a.imgSkillFrame:loadTexture(
"gameImage/frame/frame_8.png")a.imgSkill=ImageView:create()a.imgSkill:ignoreAnchorPointForPosition(false)a.imgSkillFrame:
setAnchorPoint(ccp(0,0))a.imgSkill:setAnchorPoint(ccp(0,0))a.panelSkill:addChild(a.imgSkill)a.imgSkill:setTouchEnabled(false)
a.imgSkillFrame:setTouchEnabled(false)a:addChild(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:
createTabSound())end function createTabEvent(a)local b={}b["Button_level_0"]=function()a:levelUp()end b["Button_active_0"]=
function()a:levelUp(true)end b["Panel_skill_0"]=function()g.moduleManager.open(g.panelNameConst.beautySkillPreviewPanel,a.
skill)end return b end function createTabSound(a)local b={}b["Button_level_0"]=g.soundConst.SOUND_CHAT_SEND_BTN b[
"Button_active_0"]=g.soundConst.SOUND_CHAT_SEND_BTN b["Panel_skill_0"]=g.soundConst.SOUND_CHAT_SEND_BTN return b end function
setData(a,b,c)super.setData(a,b,c)a.skill=b a:update()end function levelUp(a,b)a.proxy:skillLevelUp(a.skill,function(
)sendNotification(g.noteConst.NOTE_BEAUTY_SKILL_UP)if b then g.alertSuspend:showAlert(lang("translate_3009"))else g.
alertSuspend:showAlert(lang("translate_1445"))end AudioEngine.playEffectByID(428)end)end _B(_M,"dispose",954)function update(
a)local b=(g.mainData.beautyData and g.mainData.beautyData.skills and g.mainData.beautyData.skills[a.skill])or 0 local c=b<=0 and 1 or b local d=g.databaseManager.beautySkillReader:
getSkillRecord(a.skill,c)local e if d.quality==6 then e=g.databaseManager.skillReader:getRowById(d.skill[1])elseif d.quality
==7 then e=g.databaseManager.skillReader:getRowById(d.skill[3])elseif d.quality==8 then e=g.databaseManager.skillReader:
getRowById(d.skill[9])elseif d.quality==9 then e=g.databaseManager.skillReader:getRowById(d.skill[13])elseif d.quality==10
then e=g.databaseManager.skillReader:getRowById(d.skill[17])else e=g.databaseManager.skillReader:getRowById(d.skill[21])end a
.imgSkill:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,e["icon"]))local f=a.imgSkill:getContentSize()a.imgSkill:
setScaleX(100/f.width)a.imgSkill:setScaleY(100/f.height)local h if b>0 then a.labelSkillLv:setText("Lv"..b)a.buttonActivate:
setVisible(false)a.buttonLevelUp:setVisible(true)h=g.databaseManager.beautySkillReader:getSkillRecord(a.skill,b).levelup if
not h then a.labelDes:setText("Max")a.labelSkillCost:setText("")a.buttonLevelUp:setTouchEnabled(false)g.util:shader(a.
buttonLevelUp,1,true)g.util:shader(a.labelSkill,1,true)return end else a.labelSkillLv:setText("Lv0")h=g.databaseManager.
beautySkillReader:getBaseSkill(a.skill)a.buttonActivate:setVisible(true)a.buttonLevelUp:setVisible(false)end a.buttonLevelUp:
setTouchEnabled(true)g.util:shader(a.buttonLevelUp,0,true)g.util:shader(a.labelSkill,0,true)d=g.databaseManager.
beautySkillReader:getRowById(h)local i=d.cost local j if d.quality==6 then j=g.mainData.beautyData.charm a.labelDes:setText(
lang("ui_3724"))elseif d.quality==7 then j=g.mainData.beautyData.goldCharm a.labelDes:setText(lang("translate_3008"))elseif d
.quality==8 then j=g.mainData.beautyData.darkGoldCharm a.labelDes:setText(lang("translate_3171"))elseif d.quality==9 then j=g
.mainData.beautyData.purpleGoldCharm a.labelDes:setText(lang("translate_3503"))elseif d.quality==10 then j=g.mainData.
beautyData.colorGoldCharm a.labelDes:setText(lang("translate_3809"))else j=g.mainData.beautyData.trayGoldCharm a.labelDes:
setText(lang("translate_4278"))end j=tonumber(j)or 0 i=tonumber(i)or 0 a.labelSkillCost:setText(tostring(j).."/"..tostring(i)
)if i<=j then a.labelSkillCost:setColor(ccc3(0xff,0xc8,0x5c))g.util.addLabelStroke(a.labelSkillCost,ccc3(0x9e,0x29,0x1b))else
a.labelSkillCost:setColor(ccc3(0xdc,0x37,0x37))g.util.addLabelStroke(a.labelSkillCost,nil,0)end end end)_R(
"game/modules/beauty/component/BeautySkillPreviewItem",function(...)module(...,_SU"BaseUI",_PS)_B(_M,"ctor",152,
"createInstance",239,"initLayout",7075)function setData(a,b,c)a.record=g.databaseManager.skillReader:getRowById(b[2])a.
skillImg:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a.record["icon"]))a.skillBgImg:loadTexture(string.format(
"gameImage/frame/frame_%s.png",8))a.nameLab:setText(a.record.name)local d=a:getSkillDes(a.record)a.desLab:setText(d)a.
unlockLab:setText(string.format("Lv%d",b[1]))a.height=math.ceil(g.stringUtil.getShowStrLen(d)/(a.desLab:getSize().width/10))*
20 if g.config.currentOS~=g.config.TargetIOS then a.height=a.height*1.2 end a.height=a.height+30 if a.height<100 then a.
height=100 end a.panel:setSize(CCSize(a.panel:getSize().width,a.height))a:setSize(a.panel:getSize())local e=a.height-a.
defaultHeight a.unlockLab:setPositionY(a.unlockLab:getPositionY()+e)a.skillImg:setPositionY(a.skillImg:getPositionY()+e)a.
skillBgImg:setPositionY(a.skillBgImg:getPositionY()+e)a.nameLab:setPositionY(a.nameLab:getPositionY()+e)a.desLab:
setPositionY(a.desLab:getPositionY()+e)a:setSize(a.panel:getSize())if b[1]==b[3]then a.desLab:setColor(ccc3(0x52,0xf9,0x1e))
else a.desLab:setColor(ccc3(0xec,0xd7,0xb7))end end _B(_M,"clearData",222,"dispose",224,"getSkillDes",6081,"getSkillValue",
4585)end)_R("game/modules/beauty/component/detailAttr/DetailAttrItemCommon",function(...)module(...,_SU"BaseUI",_PS)
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"function ctor(a)a:initLayout()a:init()end function init(a)a.list=g.
mainData.beautyData.sortList end _B(_M,"initLayout",5535)function addLabel(a,b,c)local d=20 local e={b}a.index=a.index or c
and 1 or 2 for f,h in ipairs(e)do local i=h if(i~=0 and a.attrs[i])then local j=Label:create()j:setFontSize(22)j:
setAnchorPoint(ccp(0,0))j:setText(lang("translate_1060")..g.databaseManager.affixReader:getRowById(i)["display_name"])a.
_container:addChild(j)j:setPositionX(d+285*(a.index-1))j:setPositionY(a.lastY)j:setColor(ccc3(0xbf,0xa2,0x75))local k=Label:
create()k:setFontSize(22)k:setAnchorPoint(ccp(0,0))local l=a.attrs[i]or 0 k:setText(g.databaseManager.affixReader:
getShowValue(i,l))a._container:addChild(k)k:setPositionX(d+285*(a.index-1)+170)k:setPositionY(a.lastY)k:setColor(ccc3(0xec,
0xd7,0xb7))a.index=a.index+1 if a.index==2 then a.lastY=a.lastY+35 elseif a.index==3 then a.index=1 end end end end function
setAttr(a,b)a.attrs=b local c=0 for d,e in pairs(a.attrs)do c=c+1 end a.lastY=0 for f=#a.list,1,-1 do a:addLabel(a.list[f],c%
2==1)end a.titlePanel:setVisible(false)local g=10 a:setSize(CCSize(585,a.lastY+g))end _B(_M,"createInstance",239)end)
