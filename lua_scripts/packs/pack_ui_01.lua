local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _RM=_P.rm local
_RT=_P.rt local _RS=_P.rs local _RU=_P.ru _R("game/game_TM/ui_TM/PlayerTitleIcon",function(...)module(...,_SU
"PlayerTitleIcon",_PS)_isTM=true end)_R("game/game_TM/ui_TM/PriceIcon",function(...)module(...,_SU"PriceIcon",_PS)_isTM=
true _numLabelRightOffset=4 function _applyActivityBadge(a,b)if b>=50 then a:addActivity()end if a.imageAct then a.imageAct:setScale(
b/80)a.imageAct:setPosition(ccp(b,b))end end _B(_M,"addActivity",5880)end)_R("game/game_TM/ui_TM/PriceIconFactory",
function(...)module(...,_SU"PriceIconFactory",_PS)_isTM=true _ins=nil BaseItemIcon=require(
"game.game_TM.struct_TM.itemIcon.BaseItemIcon")BaseItemWithNameIcon=require(
"game.game_TM.struct_TM.itemIcon.BaseItemWithNameIcon")FragmentItemWithNameIcon=require(
"game.game_TM.struct_TM.itemIcon.FragmentItemWithNameIcon")FragmentItemIcon=require(
"game.game_TM.struct_TM.itemIcon.FragmentItemIcon")TemplateItem=require("game.game_TM.struct_TM.item.TemplateItem")
BaseHeroIcon=require("game.game_TM.struct_TM.heroIcon.BaseHeroWithNameIcon")BaseMonsterIcon=require(
"game.game_TM.struct_TM.monsterIcon.BaseMonsterWithNameIcon")PriceIcon=require("game.game_TM.ui_TM.PriceIcon")
FashionIcon=require("game.game_TM.struct_TM.fashionIcon.FashionIcon")HeroDressIcon=require(
"game.game_TM.struct_TM.fashionIcon.HeroDressIcon")HeroTitleIcon=require("game.game_TM.struct_TM.icon.HeroTitleIcon")_M=
getfenv(1)_B(_M,"ins",4937)function _populateExtraIconNames(a,b)b[g.priceTypeConst.TIME_MACHINE_TREASURE_COIN]=
"jinshawen"end end)_R("game/game_TM/ui_TM/itemsTipsUI/hero/HeroInfoTips",function(...)module(...,_SU
"itemsTipsUI.hero.HeroInfoTips",_PS)_isTM=true _panelJsonName="UI_timeMachine_Bag_heroFragmentInfoPanel"HeroGuidePanel=
require("game.game_TM.ui_TM.itemsTipsUI.hero.components.HeroGuidePanel")HeroFragmentJiBanPanel=require(
"game.game_TM.ui_TM.itemsTipsUI.soul.components.HeroFragmentJiBanPanel")HeroAttrUIAdapter=_RT
"heroFormation.component.attr.HeroAttrUIAdapter"end)_R("game/game_TM/ui_TM/itemsTipsUI/soul/HeroFragmentTips",function(
...)module(...,_SU"itemsTipsUI.soul.HeroFragmentTips",_PS)_isTM=true HeroFragmentGuidePanel=require(
"game.game_TM.ui_TM.itemsTipsUI.soul.components.HeroFragmentGuidePanel")HeroFragmentJiBanPanel=require(
"game.game_TM.ui_TM.itemsTipsUI.soul.components.HeroFragmentJiBanPanel")HeroAttrUIAdapter=_RT
"heroFormation.component.attr.HeroAttrUIAdapter"function _initOwnProgress(a)a.panel:getUIByName("Panel_own"):setVisible(
false)end end)_R("ui/Alert",function(...)module(...,_PS)function showAlert(a,b,c,d,e,f)local h=CCLayerColor:create(ccc4(
0x00,0x00,0x00,100),400,251)h:ignoreAnchorPointForPosition(false)h:setTouchEnabled(true)h:registerScriptTouchHandler(
function(...)return true end,false,-999999998,true)local i=CCDirector:sharedDirector():getRunningScene()i:addChild(h,
999999998)h:setAnchorPoint(0.5,0.5)h:setPosition(g.display.width/2,g.display.height/2)local j=CCLabelTTF:create(b,"",30)
j:setAnchorPoint(0.5,1)j:setPosition(200,230)h:addChild(j)local k=CCLabelTTF:create(c,"",25)k:setAnchorPoint(0,1)k:setPosition(
30,170)h:addChild(k)local l=CCMenu:create()l:setTouchPriority(-999999999)h:addChild(l)local function m(a)h:removeFromParentAndCleanup(
true)if f~=nil then f(a)end end if d~=nil then local n=CCMenuItemFont:create(d)n:registerScriptTapHandler(function(...)m(
true)end)l:addChild(n)end if e~=nil then local o=CCMenuItemFont:create(e)o:registerScriptTapHandler(function(...)m(false)
end)l:addChild(o)end l:alignItemsHorizontallyWithPadding(50)l:setAnchorPoint(0.5,0)l:setPosition(200,50)end function
showConfirm(a,b)a:showAlert(lang("friend_20"),b,lang("friend_18"))end function showPrompt(a,b,c)a:showAlert(lang(
"ui_577"),b,lang("friend_18"),lang("friend_19"),c)end end)_R("ui/AlertSuspend",function(...)module(...,_SU"BaseUI",_PS)
SOUND_CONST={g.soundConst.SOUND_MISSION_GAIN,g.soundConst.SOUND_BUY_SUCCESS,}local function _disableTouchTree(n)if not n or(tolua and tolua.isnull and tolua.isnull(n))then return end local w=(tolua and tolua.cast and(tolua.cast(n,"Widget")or tolua.cast(n,"CCNode")))or n if w.setTouchEnabled then pcall(w.setTouchEnabled,w,false)end if w.getChildren then local ch=w:getChildren()if ch and ch.count then for idx=0,ch:count()-1 do local sub=ch:objectAtIndex(idx)if sub then _disableTouchTree(sub)end end end end end function _openSuspendPanel(a,b,c,d)if d~=
nil then AudioEngine.playEffectByID(SOUND_CONST[d])end c=c or 0 if a.panel then return false end a.vWidth=g.display.width
a.vHeight=g.display.height a.panel=g.baseJsonUI:new(b)_disableTouchTree(a.panel)a.bg=a.panel:getUIByName("Image_bg")a.panel:setPosition(ccp(a.vWidth
/2,a.vHeight/2+100+c))a.panel:setAnchorPoint(CCPoint(0.5,0.5))g.layerManager.alertLayer:addChild(a.panel,99)return true
end function _playBubbleScale(a,b)if b then local c=a.label:getSize()if c.width+120<348 then c.width=348-120 end a.bg:setSize(
CCSizeMake(c.width+120,59))end a.panel:setScale(0.1)a.panel:runAction(CCSequence:create(a:actonScaleArray()))end
function _autoRemoveNodeAfter(a,b)if b~=0 then local c=CCCallFunc:create(function()a:removeFromParentAndCleanup(true)end)
local d=CCArray:create()d:addObject(CCDelayTime:create(b))d:addObject(c)a:runAction(CCSequence:create(d))end end
function showAlert(a,b,c,d)if b==nil or b==""then return end if not a:_openSuspendPanel("UI_alertSuspend",c,d)then return end a.label=Label:create()a.label:setAnchorPoint(
CCPoint(0.5,0.5))a.label:setFontSize(24)a.bg:addChild(a.label)a.label:setText(b)g.util.addLabelStroke(a.label,ccc3(0x5c,
0x33,0x20))a:_playBubbleScale(true)end function showRichTextAlert(a,b,c,d)if not a:_openSuspendPanel("UI_alertSuspend",c,
d)then return end local e,f=g.richTextUtil:hypertextToTable(b)a.label=g.richTextUtil:createRichTextFromTable(e,nil,f)a.label:setAnchorPoint(
CCPoint(0.5,0.5))a.bg:addChild(a.label)a:_playBubbleScale(true)end function showWidgetAlert(a,b,c)g.layerManager.alertLayer:addChild(
b,99)_autoRemoveNodeAfter(b,c)end function showTouchWidgetAlert(a,b,c,d)local e=TouchGroup:create()g.layerManager.alertLayer:addChild(
e,99)e:setTouchPriority(g.touchPriorityManager:getPriorityByType(g.touchPriorityManager.ALERTLAYER))e:setTouchEnabled(
true)e:addWidget(b)if d then b:setPosition(d)end _autoRemoveNodeAfter(e,c)return e end function showFightForce(a,b,c,d)
if not a:_openSuspendPanel("UI_crossClanBattle_update_tips",c,d)then return end a._lb_fc=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,
0)a._lb_fc:setPosition(ccp(-10,2))a._lb_fc:setText(b or g.mainData.userdata.fc)a.panel:getUIByName("Panel_fighting"):addChild(
a._lb_fc)a:_playBubbleScale(false)end function actonScaleArray(a)local b=CCCallFunc:create(function()a:dispose()end)
local c=CCArray:create()c:addObject(CCScaleTo:create(0.1,1.1))c:addObject(CCScaleTo:create(0.1,1))c:addObject(
CCDelayTime:create(1))c:addObject(b)return c end _B(_M,"dispose",2252)end)_R("ui/AlertTitleRichTextPanel",function(...)
module(...,_SU"BaseUI",_PS)AlertSuspend=_RU"AlertSuspend"actonScaleArray=AlertSuspend.actonScaleArray _panel=nil
function dispose(a)if a._panel then a._panel:removeFromParentAndCleanup(true)end a._panel=nil super.dispose(a)end _B(_M,
"ctor",223)function showAlert(a,b,c)if a._panel then return end a._panel=Layout:create()a._panel:setTouchEnabled(false)a.vWidth=g.display.width a.vHeight
=g.display.height a._panel:setAnchorPoint(CCPoint(0.5,0.5))a._panel:setPosition(ccp(a.vWidth/2,a.vHeight/2))g.layerManager.alertLayer:addChild(
a._panel,99)a._img_bg=ImageView:create()a._img_bg:loadTexture(string.format("%s%s",g.resPathConst.PublicSource,
"title/public_title_black_di.png"))a._img_bg:setScale9Enabled(true)a._img_bg:ignoreContentAdaptWithSize(false)a._img_bg:setAnchorPoint(
ccp(0.5,0.5))a._img_bg:setCapInsets(CCRect(78,14,2,2))local d,e,f,h=240,0,5,50 local i,j={},0 if c then for k,l in pairs(
c)do local m=g.richTextUtil:createRichTextFromTable(l)local n=m:getSize()d=math.max(d,n.width+h)m:setAnchorPoint(ccp(0.5,
0.5))a._img_bg:addChild(m)e=e+n.height+f table.insert(i,m)j=j+1 end end if b then local o=10 local p=Label:create()p:setAnchorPoint(
ccp(0.5,0.5))p:setFontSize(26)p:setColor(ccc3(0xff,0xc8,0x5c))p:setText(b)a._img_bg:addChild(p)local q=p:getSize()e=e+o+
q.height+o p:setPosition(ccp(0,e*0.5-q.height*0.5-o))end local r=-e*0.5+f for s=j,1,-1 do local t=i[s]local u=t:getSize()
t:setPosition(ccp(0,r+u.height*0.5))r=r+u.height+f end a._img_bg:setSize(CCSize(d,e))local v=a._panel:getSize()a._img_bg:setPosition(
ccp(v.width*0.5,v.height*0.5))a._panel:addChild(a._img_bg)a._panel:setScale(0.1)a._panel:runAction(CCSequence:create(a:actonScaleArray()))
end end)_R("ui/AttributeChangeTips",function()return function(...)module(...,_SU"BaseUI",_PS)_M=getfenv(1)local
RICH_STROKE_STYLE=nil local function _getRichStrokeStyle()if not RICH_STROKE_STYLE then RICH_STROKE_STYLE={["fontSize"]=
26,["isStroke"]=true,["StrokeSize"]=1,["StrokeColor"]=ccc3(0x26,0x17,0x17),}end return RICH_STROKE_STYLE end local
function _getTipsData(a)return a.tipsData or rawget(_G,"tipsData")end local function _createStrokedLabel(a,b,c,d)local e
=Label:create()e:setFontSize(26)e:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b)))e:setText(a)e:setPosition(
ccp(0,c or 0))e:setAnchorPoint(CCPoint(d or 0.5,0))g.util.addLabelStroke(e,ccc3(0x26,0x17,0x17))return e end local
function _sortAffixPairs(a)if#a>1 then table.sort(a,function(a,b)local c=g.databaseManager.affixReader:getRowById(a[1])[
"sort_id"]local d=g.databaseManager.affixReader:getRowById(b[1])["sort_id"]if c~=d then return c<d end end)end end _B(_M,
"ctor",223)function showTips(a,b)a.armTab={lang("translate_786"),lang("translate_787"),lang("translate_1213"),lang(
"translate_1214"),lang("translate_790"),lang("translate_791"),}a.tipsData=b a:dispose()a:initLayout()end function play(a)
g.util:performWithDelay(a.panel,function()a:dispose()end,2.5)end _B(_M,"removeTips",146)function initLayout(a)a.pw=500 a.ph
=0 a.panel=a:getBg(true)if a.panel and a.panel.setTouchEnabled then a.panel:setTouchEnabled(false)end local b=false local c=a.tipsData local d={{c.bookList,a.showBookItem},{c.petBook,a.showPetBookItem},{
c.godAnimalBook,a.showGodAnimalBookItem},{c.godArmBook,a.showGodArmBookItem},{c.fashionBook,a.showFashionBookItem},{c.brochureBook,
a.showBrochureBookItem},{c.attr,a.showAttributeItem},}for e,f in ipairs(d)do if f[1]and#f[1]>0 then f[2](a)b=true end
end a.armMaster={}if c.armMaster and#c.armMaster>0 then for h,i in ipairs(c.armMaster)do if i[2]>0 then table.insert(a.armMaster,
i)end end end if#a.armMaster>0 then a:showArmItem()b=true end if c.suit and#c.suit>0 then a:showSuitItem()b=true end if(
c.union and#c.union>0)or(c.add_aura and#c.add_aura>0)then a:showHeroUnionAuraItem()a.pw=800 b=true end if b then g.layerManager.alertLayer:addChild(
a.panel)a.panel:setSize(CCSizeMake(a.pw,a.ph))local j=g.config.fixSize.width/2+(c.gap or 0)local k=g.config.fixSize.height
/2-a.ph/2 a.panel:setPosition(ccp(j,k))end end _B(_M,"createLayer",1857)function _buildBookNameLayer(a,b)local c=
_getTipsData(a)local d=a:createLayer()d:addChild(_createStrokedLabel((c and c[b])or"",2,0,0.5))return d end function
_buildAffixListLayer(a,b,c,d)local e=a:createLayer()_sortAffixPairs(b)local f=0 for h,i in ipairs(b)do f=h local j=g.databaseManager.affixReader:getAffixNameById(
i[1])local k=g.databaseManager.affixReader:getShowValue(i[1],i[2])local l=(i[2]<0)local m=string.format(l and"%s: %s"or
"%s: +%s",j,k)e:addChild(_createStrokedLabel(m,l and 6 or 2,-((h-1)*30),d or 0.5))end if c then for n,o in ipairs(c)do e:addChild(
_createStrokedLabel(o,2,-((f+n-1)*30),d or 0.5))end end return e end function _mountSectionBg(a,b,c,d,e)a.ph=a.ph+c+(d
or 0)local f=a:getBg()f:setSize(CCSizeMake(a.pw,c))if e then local g=a:getTitleByName(e)g:setPosition(ccp(0,-10))f:addChild(
g)end f:setPosition(ccp(0,a.ph))a.panel:addChild(f)a[b]=f return f end function _showStandardBookSection(a,b,c,d,e,f)
local g=a:_mountSectionBg(b,c,0,d)local h=e(a)h:setPosition(ccp(0,-65))g:addChild(h)local i=f(a)i:setPosition(ccp(0,-95))
g:addChild(i)return g end function showPetBookItem(a)local b=_getTipsData(a)local c=(#b.petBook+#b.extraList)*30+80 a:_showStandardBookSection(
"petBookBg",c,"public_word_chongwutijianjihuo",a.getPetBookNameText,a.getPetBookText)end function getPetBookNameText(a)
return a:_buildBookNameLayer("petBookName")end function getPetBookText(a)local b=_getTipsData(a)return a:_buildAffixListLayer(
b.petBook,b.extraList,0.5)end function showGodAnimalBookItem(a)local b=_getTipsData(a)local c=(#b.godAnimalBook+#b.extraList)
*30+80 a:_showStandardBookSection("godAnimalBookBg",c,"public_word_shenshoutujianjihuo",a.getGodAnimalBookNameText,a.getGodAnimalBookText)
end function getGodAnimalBookNameText(a)return a:_buildBookNameLayer("godAnimalBookName")end function
getGodAnimalBookText(a)local b=_getTipsData(a)return a:_buildAffixListLayer(b.godAnimalBook,b.extraList,0.5)end function
showBookItem(a)local b=_getTipsData(a)local c=(#b.bookList+#b.extraList)*30+80 local d=b.bookList2 and(#b.bookList2*30+
80)or 0 local e=a:_showStandardBookSection("bookBg",c+d,b.title,a.getBookNameText,a.getBookText)if b.bookList2 then
local f=a:getBookName2Text()f:setPosition(ccp(0,-c-40))e:addChild(f)local g=a:getBook2Text()g:setPosition(ccp(0,-c-80))e:addChild(
g)end end function getBookNameText(a)return a:_buildBookNameLayer("bookName")end function getBookName2Text(a)return a:_buildBookNameLayer(
"bookName2")end function getBookText(a)local b=_getTipsData(a)return a:_buildAffixListLayer(b.bookList,b.extraList,0.5)
end function getBook2Text(a)local b=_getTipsData(a)return a:_buildAffixListLayer(b.bookList2,b.extraList,0.5)end
function showGodArmBookItem(a)local b=_getTipsData(a)local c=(#b.godArmBook+#b.extraList)*30+80 a:_showStandardBookSection(
"godArmBookBg",c,"public_word_shenbingtujianjihuo",a.getGodArmBookNameText,a.getGodArmBookText)end function
getGodArmBookNameText(a)return a:_buildBookNameLayer("godArmBookName")end function getGodArmBookText(a)local b=
_getTipsData(a)return a:_buildAffixListLayer(b.godArmBook,b.extraList,0.5)end function showFashionBookItem(a)local b=
_getTipsData(a)local c=#b.fashionBook*30+200 local d=a:_showStandardBookSection("fashionBookBg",c,
"public_word_jihuotujian",a.getFashionBookNameText,a.getFashionBookText)if b.bookList2 then local e=a:getBookName2Text()
e:setPosition(ccp(0,-c+80))d:addChild(e)local f=a:getBook2Text()f:setPosition(ccp(0,-c+40))d:addChild(f)end end function
showBrochureBookItem(a)local b=_getTipsData(a)local c=#b.brochureBook*30+80 a:_showStandardBookSection("brochureBookBg",
c,"public_word_jinnangtijianjihuo",a.getBookNameText,a.getBrochureBookText)end function getFashionBookNameText(a)return
a:_buildBookNameLayer("fashionBookName")end function getFashionBookText(a)return a:_buildAffixListLayer(a.tipsData.fashionBook,
nil,0.5)end function getBrochureBookText(a)local b=a:createLayer()for c,d in ipairs(a.tipsData.brochureBook)do b:addChild(
_createStrokedLabel(d,2,-((c-1)*30),0.5))end return b end function showAttributeItem(a)local b=#a.tipsData.attr*30+20
local c=a:_mountSectionBg("attrBg",b,0,nil)local d=a:getHeroAttrText()d:setPosition(ccp(-50,-40))c:addChild(d)end
function getHeroAttrText(a)return a:_buildAffixListLayer(a.tipsData.attr,nil,0)end function _addBottomDivider(a,b,c)
local d=a:getline()d:setPosition(ccp(0,-c))d:setSize(CCSizeMake(a.pw-60,0))b:addChild(d)end function showArmItem(a)local
b=#a.armMaster*30+10 local c=a:_mountSectionBg("armBg",b,1,nil)a:_addBottomDivider(c,b)local d=a:getHeroArmText()d:setPosition(
ccp(-80,-30))c:addChild(d)end function getHeroArmText(a)local b=a:createLayer()local c=_getRichStrokeStyle()for d,e in
ipairs(a.armMaster)do local f={{["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=a.armTab[e[1]],["color"]=ccc3(0xce,0xba,
0xad)},{["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=string.format(lang("translate_792"),e[2]),["color"]=ccc3(0x42,
0xcd,0x46)},}local h=g.richTextUtil:createRichTextFromTable(f,nil,c)h:setPosition(ccp(0,-((d-1)*30)))h:setAnchorPoint(
CCPoint(0,0))b:addChild(h)end return b end function showSuitItem(a)local b=a:_mountSectionBg("suitBg",40,1,nil)local c=a:getSuitText()
c:setPosition(ccp(-80,-40))b:addChild(c)end function getSuitText(a)local b=a:createLayer()local c=g.databaseManager.suitReader:getRowById(
a.tipsData.suit[1])local d={{["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=string.format("[%s]",c["name"]),["color"]=
ccc3(g.qualityColourConst.getColourByQualityId(c["quality"]))},{["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=lang(
"translate_793"),["color"]=ccc3(0xce,0xba,0xad)},{["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=a.tipsData.suit[2],[
"color"]=ccc3(0x42,0xcd,0x46)},{["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=lang("translate_794"),["color"]=ccc3(
0xce,0xba,0xad)},}local e=g.richTextUtil:createRichTextFromTable(d,nil,_getRichStrokeStyle())e:setPosition(ccp(0,0))e:setAnchorPoint(
CCPoint(0,0))b:addChild(e)return b end function showHeroUnionAuraItem(a)local b=(a.tipsData.union and#a.tipsData.union)
or 0 local c=(a.tipsData.add_aura and#a.tipsData.add_aura)or 0 local d=(b+c)*30+50 local e=a:_mountSectionBg("unionBg",d,
1,"public_word_jibanjihuo")a:_addBottomDivider(e,d)local f=a:getHeroUnionAuraText()f:setPosition(ccp(0,-70))e:addChild(f)
end local function _appendUnionOrAuraRows(a,b,c,d)if not b or#b==0 then return d end local e=_getRichStrokeStyle()local
f=ccc3(0xce,0xba,0xad)local h=ccc3(0x42,0xcd,0x46)for i,j in ipairs(b)do local k={{["type"]=g.richTextConst.TYPE_ADV_TEXT,[
"text"]=j[1],["color"]=f},{["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=lang(c),["color"]=f},{["type"]=g.richTextConst.TYPE_ADV_TEXT,[
"text"]=string.format("【%s】",j[2]),["color"]=h},{["type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=",",["color"]=f},{[
"type"]=g.richTextConst.TYPE_ADV_TEXT,["text"]=j[3]or"",["color"]=h},}local l=g.richTextUtil:createRichTextFromTable(k,
nil,e)l:setPosition(ccp(0,-((d+i-1)*30)))l:setAnchorPoint(CCPoint(0.5,0))a:addChild(l)end return d+#b end function
getHeroUnionAuraText(a)local b=a:createLayer()local c=_appendUnionOrAuraRows(b,a.tipsData.union,"translate_795",0)
_appendUnionOrAuraRows(b,a.tipsData.add_aura,"translate_2852",c)return b end function getBg(a,b)if not b then return a:createLayer()
end local c=ImageView:create()c:setAnchorPoint(CCPoint(0.5,0))c:loadTexture(g.resPathConst.PublicSource..
"title/public_title_black_di.png")c:setScale9Enabled(true)c:setCapInsets(CCRect(83,12,2,2))return c end function
getTitleByName(a,b)local c=ImageView:create()c:setAnchorPoint(CCPoint(0.5,1))c:loadTexture(string.format("%sword/%s.png",
g.resPathConst.PublicSource,b))return c end function getline(a,b)local c=ImageView:create()c:setAnchorPoint(CCPoint(0.5,
1))c:loadTexture(string.format("%sline/public_line_horizon_1.png",g.resPathConst.PublicSource))c:setScale9Enabled(true)c:setCapInsets(
CCRect(9,2,2,1))return c end _B(_M,"dispose",2252,"createInstance",239)end end,true)_R("ui/BaseGuideCell",function(...)
module(...,_SU"BaseListViewCell",_PS)CopyConsts=_RM"copy.CopyConsts"_linkData=nil _B(_M,"ctor",223)function setTouch(a,b)
a._isNotOpenOtherModule=b if not a._isNotOpenOtherModule then a.panel:addTouchEventListener(function(b,c)a:selected(b,c)
end)end end function selected(a,b,c)if c==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
if a._linkData.isOpen==true then if a._linkData.linkDb.link_type==g.linkGuideConst.LINK_COPY then g.moduleManager.open(g.panelNameConst.copyPanel,{
copyId=a._linkData.id})elseif a._linkData.linkDb.link_type==g.linkGuideConst.LINK_SHOP then g.shopManager:openShopById(a._linkData.linkDb.link_id[
1])elseif a._linkData.linkDb.link_type==g.linkGuideConst.LINK_FUNCTION then if a._linkData.linkDb.link_id[1]>0 then g.linkTargetManager:linkById(
a._linkData.linkDb.link_id[1],a._linkData.linkDb.link_id[2])else g.alertSuspend:showAlert(lang("zyl_bag_62"))return end
elseif a._linkData.linkDb.link_type==g.linkGuideConst.LINK_NOT_OPEN then g.alertSuspend:showAlert(lang("zyl_bag_62"))
return elseif a._linkData.linkDb.link_type==g.linkGuideConst.LINK_NOT_JUMP then return elseif a._linkData.linkDb.link_type
==g.linkGuideConst.LINK_HERO_LEGEND then local d=a._linkData.copyHeroLegendData.pageInfo local e={copyChapterId=d.id,
copyId=a._linkData.id,backBtnCb=function()end}g.moduleManager.open(g.sceneNameConst.heroLegendStronghScene,e,true)elseif
a._linkData.linkDb.link_type==g.linkGuideConst.LINK_HERO_PILL then local f=a._linkData.copyHeroPillData.pageInfo local h
=a._linkData.id local i={copyChapterId=f.id,copyId=h,backBtnCb=function()end}g.moduleManager.open(g.sceneNameConst.pillCopyStronghScene,
i,true)end sendNotification(g.noteConst.BAG_GUIDE_CLOSE)else g.alertSuspend:showAlert(lang("zyl_bag_63"))end end end
function setData(a,b,c)super.setData(a,b,c)a._linkData=b a:setGuideInfo()if a._isNotOpenOtherModule then a.img_lock:setVisible(
false)a.img_go:setVisible(false)end end function setGuideInfo(a)if a._linkData.linkType==g.linkGuideConst.LINK_TYPE2
then a:setCopy()elseif a._linkData.linkType==g.linkGuideConst.LINK_TYPE3 then a:setHeroLegendCopy()elseif a._linkData.linkType
==g.linkGuideConst.LINK_TYPE4 then a:setHeroPillCopy()else a:setFunction()end a:setIcon()end function setHeroLegendCopy(
a)local b=a._linkData.copyHeroLegendData.pageInfo local c=a._linkData.copyHeroLegendData.copyInfo a.lb_copyName:setText(
lang("translate_1296"))a.lb_title:setText(string.format("%s -- %s",b.name,c.name))if a._linkData.isOpen then a.img_lock:setVisible(
false)a.img_go:setVisible(true)else a.img_lock:setVisible(true)a.img_go:setVisible(false)end end function
setHeroPillCopy(a)local b=a._linkData.copyHeroPillData.pageInfo local c=a._linkData.copyHeroPillData.copyInfo a.lb_copyName:setText(
lang("translate_2062"))a.lb_title:setText(string.format("%s -- %s",b.name,c.name))if a._linkData.isOpen then a.img_lock:setVisible(
false)a.img_go:setVisible(true)else a.img_lock:setVisible(true)a.img_go:setVisible(false)end end function setCopy(a)
local b=a._linkData.copyData.pageInfo local c=a._linkData.copyData.copyInfo local d=a._linkData.copyData.current local e
=a._linkData.copyData.max if b.copyType==CopyConsts.COPY_TYPE_1 then a.lb_copyName:setText(string.format(lang(
"zyl_bag_64"),d,e))elseif b.copyType==CopyConsts.COPY_TYPE_2 then a.lb_copyName:setText(string.format(lang("zyl_bag_65"),
d,e))end a.lb_title:setText(string.format("%s -- %s",b.name,c.name))if a._linkData.isOpen then a.img_lock:setVisible(
false)a.img_go:setVisible(true)else a.img_lock:setVisible(true)a.img_go:setVisible(false)if b.copyType==CopyConsts.COPY_TYPE_1
then a.lb_copyName:setText(lang("zyl_bag_66"))elseif b.copyType==CopyConsts.COPY_TYPE_2 then a.lb_copyName:setText(lang(
"zyl_bag_67"))end end end function setFunction(a)a.lb_copyName:setText(a._linkData.linkDb.name)a.lb_title:setText(a._linkData.linkDb.link_des)
if a._linkData.linkDb.link_type==g.linkGuideConst.LINK_NOT_JUMP then a.img_lock:setVisible(false)a.img_go:setVisible(
false)else if a._linkData.isOpen==false then a.img_lock:setVisible(true)a.img_go:setVisible(false)else a.img_lock:setVisible(
false)a.img_go:setVisible(true)end end end function setIcon(a)local b if a.icon==nil then a.icon=ImageView:create()a.icon:ignoreContentAdaptWithSize(
false)a.icon:setSize(CCSize(80,80))a.icon:setAnchorPoint(ccp(0,0))a.img_icon:addChild(a.icon)end if a._linkData.linkDb.link_type
==g.linkGuideConst.LINK_COPY then b=string.format("%s%s.png",g.resPathConst.Icon,a._linkData.copyData.copyInfo[
"stronghHead"])elseif a._linkData.linkDb.link_type==g.linkGuideConst.LINK_SHOP then b=string.format("%s%s.png",g.resPathConst.Icon,
a._linkData.linkDb.icon)elseif a._linkData.linkDb.link_type==g.linkGuideConst.LINK_FUNCTION then b=string.format(
"%s%s.png",g.resPathConst.Icon,a._linkData.linkDb.icon)elseif a._linkData.linkDb.link_type==g.linkGuideConst.LINK_NOT_OPEN
then b=string.format("%s%s.png",g.resPathConst.Icon,a._linkData.linkDb.icon)elseif a._linkData.linkDb.link_type==g.linkGuideConst.LINK_NOT_JUMP
then b=string.format("%s%s.png",g.resPathConst.Icon,a._linkData.linkDb.icon)elseif a._linkData.linkDb.link_type==g.linkGuideConst.LINK_HERO_LEGEND
then b=string.format("%s%s.png",g.resPathConst.Icon,a._linkData.copyHeroLegendData.copyInfo["stronghHead"])elseif a._linkData.linkDb.link_type
==g.linkGuideConst.LINK_HERO_PILL then b=string.format("%s%s.png",g.resPathConst.Icon,a._linkData.copyHeroPillData.copyInfo[
"stronghHead"])end a.icon:loadTexture(b)end function dispose(a)super.dispose(a)if a.icon then a.icon:removeFromParentAndCleanup(
true)a.icon=nil end a._isNotOpenOtherModule=nil a._cellType=nil a._isSclected=nil end end)_R("ui/BaseItemBatchUsePanel",
function(...)module(...,_SU"BasePanel",_PS)_M=getfenv(1)PageNavigator=_RU"PageNavigatorUI"TemplateItem=_RS
"item.TemplateItem"BaseItemIcon=_RS"itemIcon.BaseItemIcon"_uiJsonName="UI_Bag_ItemUsePanel"function ctor(a,b,...)super.ctor(
a,b,...)local c={...}local d=c[1]if type(d)~="table"or not d.data then if a.abortCtor then a:abortCtor()else a._closedDuringCtor
=true end return end a._data=d.data a._callBack=d.cb a._calcuUseMax=d.calcuUseMax a._initNum=d.initNum a.use_max=d.use_max
or 100000 a:_parseExtraData(d)if a._calcuUseMax then a.use_max=a._calcuUseMax()end a:init()end _B(_M,"_parseExtraData",36,
"_initExtraWidgets",2,"_updateExtraWidgets",2)function init(a)a.panel=g.baseJsonUI:new(a._uiJsonName)a.img_icon=a.panel:getUIByName(
"Image_icon")a.lb_name=a.panel:getUIByName("Label_name")a.lb_have=a.panel:getUIByName("Label_ownNum")a.lb_nums=a.panel:getUIByName(
"Label_num")a.bt_use=a.panel:getUIByName("Button_use")a:_initExtraWidgets()a.bt_use:enableTitleStroke(ccc3(0x5c,0x33,
0x20),1,true)g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))a:addWidget(a.panel)a:setOutSideClose(true)a._pageNavigator=a.PageNavigator:new()
a._pageNavigator:regUI(a.panel:getUIByName("Button_reduce"),a.panel:getUIByName("Button_add"),a.lb_nums,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)
g.util:performWithDelay(a.panel,function()if not a.panel or tolua.isnull(a.panel)then return end local r10=a.panel:getUIByName("Button_reduce10")local a10=a.panel:getUIByName("Button_add10")local tex="jsonUI/publicSource/button/public_button_anniu5.png"if r10 then local rx,ry=r10:getPosition()local r1k=Button:create()r1k:loadTextures(tex,tex,tex)r1k:setScale(0.75)r1k:setName("Button_reduce1000")r1k:setPosition(ccp(rx,ry-56))r1k:setTitleText("-1000")r1k:setTitleFontSize(24)r1k:enableTitleStroke(ccc3(0x5c,0x26,0x0a),2,true)r1k:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED and a._pageNavigator then a._pageNavigator:setCurrentPage(math.max(1,(a._pageNavigator:getCurrentPage()or 1)-1000))end end)r10:getParent():addChild(r1k,10)end if a10 then local ax,ay=a10:getPosition()local a1k=Button:create()a1k:loadTextures(tex,tex,tex)a1k:setScale(0.75)a1k:setName("Button_add1000")a1k:setPosition(ccp(ax,ay-56))a1k:setTitleText("+1000")a1k:setTitleFontSize(24)a1k:enableTitleStroke(ccc3(0x5c,0x26,0x0a),2,true)a1k:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED and a._pageNavigator then a._pageNavigator:setCurrentPage(math.min(a._max_num or a.use_max or 100000,(a._pageNavigator:getCurrentPage()or 1)+1000))end end)a10:getParent():addChild(a1k,10)end end,0)
a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())if type(a._data)=="table"then a:setItemInfo(
a._data)else local b=a.TemplateItem:new()b:initData(a._data,g.mainData.bagData:getNumByTempId(a._data))a:setItemInfo(b)
end end function setItemInfo(a,b)a:addItemIcon(b)a.lb_name:setText(b.dbItem.name)a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
b.dbItem.quality)))a.lb_have:setText(b.num)a:_updateExtraWidgets()local c=a.use_max if b.tempItemType==g.itemConsts.ITEM_TYPE_RANDGIFT
then c=a:getRequireIdsNum(b.dbItem.require_ids)end a._max_num=math.min(a.use_max,b.num,c)a._pageNavigator:regPageInfo(a._max_num,
1)a._pageNavigator:setCurrentPage(a._initNum or 1)end function getRequireIdsNum(a,b)if#b<=0 then return a.use_max end
for c,d in ipairs(b)do return math.floor(g.mainData.bagData:getNumByTempId(d[1])/d[2])end end function addItemIcon(a,b)
if a.itemIcon~=nil then a.img_icon:removeChild(a.itemIcon)a.itemIcon=nil end a.itemIcon=a.BaseItemIcon:new()a.itemIcon:setItemInfo(
b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)a.img_icon:addChild(a.itemIcon)end _B(_M,"addTen",1645,"reduceTen",1646,
"min",606,"max",785)function createTabEvent(a)return{Button_use=function()a:useItem()end,Button_add10=function(...)a:addTen()
end,Button_reduce10=function(...)a:reduceTen()end,Button_add50=function(...)a:max()end,Button_reduce50=function(...)a:min()
end,}end function createTabSound(a)local b=g.soundConst.SOUND_BAG_OPEN_GRID_BTN return{Button_use=g.soundConst.SOUND_UI_NORMAL_CLICK,
Button_add10=b,Button_reduce10=b,Button_add50=b,Button_reduce50=b,}end function useItem(a)local b=a._pageNavigator:getCurrentPage()
if b<=a.use_max then a._callBack(b)else Logger.showFatal("超出最大使用量")end end function dispose(a)a._pageNavigator=nil end
function getName(a)return g.panelNameConst.baseItemBatchUsePanel end end)_R("ui/BaseItemBatchUsePanel2",function(...)
module(...,_SU"BaseItemBatchUsePanel",_PS)_M=getfenv(1)_uiJsonName="UI_Bag_ItemUsePanel_1"function _parseExtraData(a,b)a._btnText
=b.btnText a.desc=b.desc or""a.titleText=b.title end function _initExtraWidgets(a)a.lb_desc=a.panel:getUIByName(
"Label_tishi")a.lb_title=a.panel:getUIByName("Label_title")end function _updateExtraWidgets(a)a.lb_desc:setText(a.desc)
if a.titleText then a.lb_title:setText(a.titleText)end end function getName(a)return g.panelNameConst.baseItemBatchUsePanel2
end end)_R("ui/BaseJsonScene",function(...)module(...,_SU"BaseUI",_PS)_sceneJsonUI=nil function new(a,b)local c={b}
return super.new(a,c)end function ctor(a,b)super.ctor(a,b)a._sceneJsonUI=nil local c=string.format("jsonUI/%s.json",b[1])
a._sceneJsonUI=SceneReader:sharedSceneReader():createNodeWithSceneFile(c)a:addChild(a._sceneJsonUI)end _B(_M,
"createInstance",237)function getUIByName(a,b)local c=g.util:getNodeFromParentInSceneReader(a._sceneJsonUI,b);if c then
return tolua.cast(c,"CCComponent")end Logger.showWarning("没有找到可以匹配的cocostudio组件"..b)Logger.showFatal(
"没有找到可以匹配的cocostudio组件"..b)return nil end end)_R("ui/BaseJsonUI",function()return function(...)module(...,seeall(
"lib.Class"),package.seeall)JsonUiCache=require("ui.JsonUiCache")classNameMap=nil function new(self,name)local path=
string.format("jsonUI/%s.json",name)local ins=super.new(self,{uiJsonPath=path,isCache=true,name=name})g.selfAdaptationJsonUIUtil.fixJsonUI(
name,ins)if name=="UI_cuplicate_JieSuan"then local rightRibbon=ins:getUIByName("Image_title2")if rightRibbon then local
ap=rightRibbon:getAnchorPoint()local sz=rightRibbon:getContentSize()local px=rightRibbon:getPositionX()rightRibbon:setAnchorPoint(
ccp(0.5,ap.y))rightRibbon:setPositionX(px+(0.5-ap.x)*sz.width)rightRibbon:setScaleX(-math.abs(rightRibbon:getScaleX()))
end end return ins end function ctor(self,option)self._beginCbMap={}self._endedCbMap={}self._movedCbMap={}self._canceledCbMap
={}self._touchBeginSoundMap={}self._widgetGetHistoryMap={}self._fileName=option.name if rawget(_G,
"__KESTREL_UI_AUTOTEST_ENABLED__")then local pf=rawget(_G,"__GCLIENT_OBJ_PTR__")if type(pf)=="function"then local ph=pf(
self)if ph then local jm=rawget(_G,"__KESTREL_JSON_UI_BY_PTR__")or{};rawset(_G,"__KESTREL_JSON_UI_BY_PTR__",jm);jm[ph]={
box=setmetatable({w=self},{__mode="v"}),fileName=option.name}end end end self:_dealUILang()self:_adapterNodePosition()
end function _dealUILang(self)local name=self._fileName local func=g.uiLang[name]if func then local tb=func()for key,var
in pairs(tb)do local cn=self:getClassNameByKey(key)if cn=="Button"then local b=self:getUIByName(key)b:setTitleText(var)
elseif cn=="Label"then local l=self:getUIByName(key)l:setText(var)end end end end function _adapterNodePosition(self)
local name="Panel_top"local temp=self:getWidgetByName(name)if temp then g.util:adapterNodePosition(self:getUIByName(name),
true)end name="Panel_bottom"temp=self:getWidgetByName(name)if temp then g.util:adapterNodePosition(self:getUIByName(name),
false)end name="Panel_left_adapter"temp=self:getWidgetByName(name)if temp then g.util:adapterNodePosition2(self:getUIByName(
name),true)end name="Panel_right_adapter"temp=self:getWidgetByName(name)if temp then g.util:adapterNodePosition2(self:getUIByName(
name),false)end end function getData(self)if classNameMap then return classNameMap end classNameMap={}classNameMap[
"Button"]="Button"classNameMap["CheckBox"]="CheckBox"classNameMap["Image"]="ImageView"classNameMap["AtlasLabel"]=
"LabelAtlas"classNameMap["BitmapLabel"]="LabelBMFont"classNameMap["ProgressBar"]="LoadingBar"classNameMap["Slider"]=
"Slider"classNameMap["Label"]="Label"classNameMap["TextField"]="TextField"classNameMap["Panel"]="Layout"classNameMap[
"ScrollView"]="ScrollView"classNameMap["ListView"]="ListView"classNameMap["PageView"]="PageView"classNameMap["PagetView"]
="PageView"return classNameMap end function getUIByName(self,name)local history=self._widgetGetHistoryMap[name]if
history and not(tolua and tolua.isnull and tolua.isnull(history))then return history end local temp=self:getWidgetByName(
name)if temp then local clName=self:getClassNameByKey(name)if clName==nil then Logger.showWarning(
"没有找到可以匹配的cocostudio组件类型"..name)Logger.showFatal("没有找到可以匹配的cocostudio组件类型"..name)return temp end local tempWidget=tolua.cast(
temp,clName)self._widgetGetHistoryMap[name]=tempWidget return tempWidget end Logger.showWarning("没有找到可以匹配的cocostudio组件"
..name)Logger.showFatal("没有找到可以匹配的cocostudio组件"..name)return nil end function getClassNameByKey(self,key)local name=
string.gmatch(key,"(%a*)_*")()return self:getData()[name]end function createInstance(options)return JsonUiCache:ins():createJsonFile(
options.uiJsonPath,options.isCache)end function getJsonFile(filePath)local temp=GUIReader:shareReader():widgetFromJsonFile(
filePath);if temp==nil then Logger.showFatal(string.format("没有找到对应的Json文件%s",filePath))end return temp end function
addEvent(self,tab,isMoveCancleEvent)for name,fun in pairs(tab)do self._endedCbMap[name]=fun self:_addEventFunc(name,
isMoveCancleEvent)end end function addTouchBeginEvent(self,tab,isMoveCancleEvent)for name,fun in pairs(tab)do self._beginCbMap[
name]=fun self:_addEventFunc(name,isMoveCancleEvent)end end function addTouchMovedEvent(self,tab,isMoveCancleEvent)for
name,fun in pairs(tab)do self._movedCbMap[name]=fun self:_addEventFunc(name,isMoveCancleEvent)end end function
addTouchCanceledEvent(self,tab,isMoveCancleEvent)for name,fun in pairs(tab)do self._canceledCbMap[name]=fun self:_addEventFunc(
name,isMoveCancleEvent)end end function addTouchBeginSoundMap(self,tab)self._touchBeginSoundMap=self._touchBeginSoundMap
or{}for name,id in pairs(tab)do self._touchBeginSoundMap[name]=id self:_addEventFunc(name)end end function _addEventFunc(
self,name,isMoveCancleEvent)self._eventMap=self._eventMap or{}if self._eventMap[name]then return end isMoveCancleEvent=
isMoveCancleEvent or false local isSelected=false local function callback(sender,eventType)if eventType==
TOUCH_EVENT_BEGAN then isSelected=true local beginSoundId=self._touchBeginSoundMap[name]if beginSoundId then AudioEngine.playEffectByID(
beginSoundId)end if self._beginCbMap[name]then self._beginCbMap[name](sender)end elseif eventType==TOUCH_EVENT_ENDED
then if isSelected or isMoveCancleEvent==false then if self._endedCbMap and self._endedCbMap[name]then self._endedCbMap[
name](sender)end end elseif eventType==TOUCH_EVENT_MOVED then isSelected=false if self._movedCbMap and self._movedCbMap[
name]then self._movedCbMap[name](sender)end elseif eventType==TOUCH_EVENT_CANCELED then isSelected=false if self._canceledCbMap
and self._canceledCbMap[name]then self._canceledCbMap[name](sender)end end end local widget=self:getWidgetByName(name);
if(widget~=nil)then self._eventMap[name]=true if rawget(_G,"__KESTREL_UI_AUTOTEST_ENABLED__")then self._boundWidgets=
self._boundWidgets or{}self._boundWidgets[name]={widget=widget,cb=callback}end widget:addTouchEventListener(callback)
else Logger.showFatal("没有找到可以匹配的cocostudio组件"..name)end end function getWidgetByName(self,name)return UIHelper:seekWidgetByName(
self,name)end end end,true)_R("ui/BaseListViewCell",function(...)module(...,_SU"BaseUI",_PS)IsListViewCell=true data=nil
_cellType=nil _B(_M,"startMove_RotateList",2,"moveEnd_RotateList",2)function regSelectedCb(a,b)a._selectedCb=b end
function cellSelectedBySelf(a)if a._selectedCb then a._selectedCb()end end function getCellType(a)return a._cellType end
function setCellType(a,b)a._cellType=b end function ctor(a)super.ctor(a)a._isSclected=false a._selectedCb=nil a.data=nil
a._cellType="ç√ß√©∑©∫∑∫∫˙"end _B(_M,"createInstance",199)function setData(a,b,c)a.data=b end function clearData(a)a.data
=nil end _B(_M,"setSelected",36,"cancelSelected",2)function resetCellMessage(a,b)a.pos=b end function dispose(a)a._cellType
=nil a.data=nil super.dispose(a)end end)_R("ui/BaseNumberImage",function(...)module(...,seeall("lib.Class"),_PS)
_basePath=nil _url_map=nil _gap=nil _text=nil _container=nil local _loadedNumPlists={}function new(a,b,c)if b==nil then Logger.showFatal(
"BaseNumberImage中接收的type是nil，请确认")return end local d=super.new(a)d:setGap(c)d._basePath=b local sfc=CCSpriteFrameCache:sharedSpriteFrameCache()if not _loadedNumPlists[b]or not sfc:spriteFrameByName(b.."0.png")then sfc:addSpriteFramesWithFile(
string.format("%s%s.plist","gameImage/number/",b))_loadedNumPlists[b]=true end d._container=CCSpriteBatchNode:create(string.format("%s%s.pvr.ccz",
"gameImage/number/",b))d:addNode(d._container)d:_initMap()return d end function _initMap(a)a._url_map={}a._url_map["0"]=
"0"a._url_map["1"]="1"a._url_map["2"]="2"a._url_map["3"]="3"a._url_map["4"]="4"a._url_map["5"]="5"a._url_map["6"]="6"a._url_map[
"7"]="7"a._url_map["8"]="8"a._url_map["9"]="9"a._url_map[":"]="Colon"a._url_map["/"]="Div"a._url_map["%"]="Per"a._url_map[
"+"]="Plus"a._url_map["-"]="Sub"a._url_map["."]="Point"a._url_map["x"]="Mul"a._url_map["X"]="Mul"a._url_map[lang(
"ui_3210")]="Wan"a._url_map[lang("translate_2886")]="Yi"end function setGap(a,b)a._gap=b or 0 a._gap=tonumber(a._gap)a:setText(
a._text)end function setText(a,b)a._text=tostring(b)if b==nil then return end a:_clearAllImage()local c=nil local d=nil local sfc=CCSpriteFrameCache:sharedSpriteFrameCache()
local e=0 local f=g.stringUtil.utfStrToTable(b)local h=#f local i=0 local j=""for k=1,h do d=f[k]local l=true if not a._url_map[
d]then l=false j=j..d if k==h then d=j l=true end end if a._url_map[j]then d=j j=""l=true end if l then c=a:_getImagePath(
d)if c and not sfc:spriteFrameByName(c)then sfc:addSpriteFramesWithFile(string.format("%s%s.plist","gameImage/number/",a._basePath))end local m=CCSprite:createWithSpriteFrameName(c)m:setScale(1)a._container:addChild(m)m:setPosition(ccp(e,0))m:setAnchorPoint(
ccp(0,0))e=m:getPositionX()+a._gap+m:getContentSize().width if i<m:getContentSize().height then i=m:getContentSize().height
end end end a:setSize(CCSize(e,i))end function getWidth(a)return a:getSize().width end function _clearAllImage(a)a._container:removeAllChildrenWithCleanup(
true)end function _getImagePath(a,b)local c=a._url_map[b]if c==nil then Logger.showFatal(string.format("没有找到对应的图片名称%s",b))
return nil end return string.format("%s%s.png",a._basePath,c)end _B(_M,"createInstance",239)function dispose(a)a:_clearAllImage()
super.dispose(a)end end)_R("ui/BasePanel",function()return function(...)module(...,seeall("ui.BaseUI"),package.seeall)
function validateOpenArgs(self,arg,options)return true end function new(self,options,arg,shownCb)if type(self.validateOpenArgs)
=="function"and self:validateOpenArgs(arg,options)==false then return nil end self._shownCb=shownCb return super.new(
self,options,arg,shownCb)end function panelReady(self)if self._shownCb then self._shownCb()end end actionType=nil
function ctor(self,options,...)self._rootLayout=nil self._priority=0 super.ctor(self,options,...)self:setTouchEnabled(
true)self:addTransparentBlock()end function upToTopLayer(self)end function downToSecondLayer(self)end function reOpen(
self,arg)Logger.showTrace("已经存在该面板: %s",self:getName())end function fixedTimeRefreshView(self)Logger.showTrace(
"BasePanel.fixedTimeRefreshView")end function onExit(self)end function getName(self)return self._panelName or self.__cname
or""end function createInstance(options)return TouchGroup:create()end function setOutSideClose(self,isClose,notBlack,
notShowTipImg)if isClose then if self._rootLayout then Logger.showTrace("这里重复添加了。。。。。。。");return end self._rootLayout=
Layout:create()self._rootLayout:setSize(g.config.designSize)g.selfAdaptationBgUtil.setLayoutScaleX(self._rootLayout)if
not notBlack then self._rootLayout:setBackGroundColorType(LAYOUT_COLOR_SOLID)self._rootLayout:setBackGroundColor(ccc3(0,
0,0))self._rootLayout:setBackGroundColorOpacity(180)end self._rootLayout:setTouchEnabled(true)self._rootLayout:addTouchEventListener(
function(sender,eventType)if eventType==0 then local id=self:getClickOutSideBegainEffectId()if id then AudioEngine.playEffectByID(
id)end elseif eventType==2 then self:clickOutSideHandler()end end)if type(self.addWidget)=="function"then self:addWidget(
self._rootLayout)elseif type(self.addChild)=="function"then self:addChild(self._rootLayout)end;self._rootLayout:setZOrder(
-1);if not notShowTipImg then local tipImg=ImageView:create()tipImg:setAnchorPoint(ccp(0.5,0))tipImg:loadTexture(string.format(
"%s%s.png",g.resPathConst.PublicSource,"word/public_word_kongbai"))tipImg:setPosition(ccp(g.config.designSize.width*.5,5))
self:addChild(tipImg)g.util:adapterNodePosition(tipImg,false)local action1=CCFadeOut:create(1.5)local action2=CCFadeIn:create(
1.5)local array=CCArray:create()array:addObject(action1)array:addObject(action2)tipImg:runAction(CCRepeatForever:create(
CCSequence:create(array)))self._tipImg=tipImg end g.util:adapterNodePosition(self._rootLayout,false)local pm=g and g.moduleManager and g.moduleManager.moduleManagerController and g.moduleManager.moduleManagerController.panelManager if pm and pm._syncSceneVisibility then pcall(pm._syncSceneVisibility,pm)end else self:clearRootLayout()
end end function resetVisibleStatus(self,b)end function clickOutSideHandler(self)self:close()end function
clearRootLayout(self)if self._tipImg then if not tolua.isnull(self._tipImg)then if self._tipImg:getParent()then self._tipImg:removeFromParentAndCleanup(
true);end end self._tipImg=nil end if self._rootLayout then if not tolua.isnull(self._rootLayout)then self._rootLayout:setTouchEnabled(
false)if self._rootLayout:getParent()then self._rootLayout:removeFromParentAndCleanup(true)end end self._rootLayout=nil
end end function addTransparentBlock(self)self._basePanelLayoutBg=Layout:create()self._basePanelLayoutBg:setSize(g.config.designSize);
g.selfAdaptationBgUtil.setLayoutScaleX(self._basePanelLayoutBg)self._basePanelLayoutBg:setBackGroundColorType(
LAYOUT_COLOR_SOLID)self._basePanelLayoutBg:setBackGroundColor(ccc3(0,0,0))self._basePanelLayoutBg:setBackGroundColorOpacity(
0)self._basePanelLayoutBg:setTouchEnabled(true)g.selfAdaptationBgUtil.setLayoutScaleX(self._basePanelLayoutBg)self:addWidget(
self._basePanelLayoutBg);self._basePanelLayoutBg:setZOrder(-2);g.util:adapterNodePosition(self._basePanelLayoutBg,false)
end function clear(self)end function setBlackBg(self,isWhite,alpha)if isWhite then self._basePanelLayoutBg:setBackGroundColorOpacity(
alpha or 0)else self._basePanelLayoutBg:setBackGroundColorOpacity(alpha or 180)end end function dispose(self)self._isBasePanelClosed
=true self:clearRootLayout()self:clear()self._basePanelLayoutBg=nil super.dispose(self)end function abortCtor(self)self._closedDuringCtor
=true self._isBasePanelClosed=true end function close(self)if not self or(tolua and tolua.isnull and tolua.isnull(self))
then return end if not self._ctorCompleted then self._closedDuringCtor=true self._isBasePanelClosed=true return end if
self._isBasePanelClosed then return end self._isBasePanelClosed=true local name=self:getName()local pm=g.moduleManager and g.moduleManager.moduleManagerController and g.moduleManager.moduleManagerController.panelManager local tpm=g.topPanelManager if tpm and tpm.panels then if self._NAME and tpm.panels[self._NAME]then tpm:close(self._NAME)return elseif name and name~=""and tpm.panels[name]then tpm:close(name)return end end if pm and pm.panelMap then if self._NAME and pm.panelMap[self._NAME]then g.moduleManager.close(self._NAME)elseif name and name~=""and pm.panelMap[name]then g.moduleManager.close(name)elseif name and name~=""then g.moduleManager.close(name)end elseif name and name~=""then g.moduleManager.close(
name)end end _priority=nil function setTouchPriorityForSelf(self,priority)self._priority=priority self:setTouchPriority(
priority)end function getTouchPriority(self)return self._priority end function showFinished(self)end function addNoter(
self)end function removeNoter(self)end function hidePanel(self)self:removeNoter()end function backPanel(self)self:addNoter()
end function playBgMusic(self)self:playBgMusicById(self:getBgMusicId())end function playBgMusicById(self,id)if id then
AudioEngine.playMusicByID(id,true)end end function getBgMusicId(self)return nil end function
getClickOutSideBegainEffectId(self)return nil end end end,true)_R("ui/BaseScene",function(...)module(...,seeall(
"lib.Class"),_PS)Image18=_RU"Image18"function new(a,b,c)local d=a.createInstance local e if d~=nil and type(d)==
'function'then e=a.createInstance(b)end e=e or{}e._sceneShownCb=c if type(e)=='userdata'then for f,g in pairs(a)do e[f]=
g end e.__type="object"e:ctor(b)return e else Logger.showFatal("继承自BaseScene的createInstance不是userdata")end end _B(_M,
"resetVisibleStatus",36,"upToTop",2)function sceneReady(a)if a._sceneShownCb then a._sceneShownCb()end g.loadingManager:hideSwitchLoading()
g.loadingManager:hideDataLoading()if g.isGreenPack then a:initImage18()end end function initImage18(a)if not g.layerManager.touchEffectLayer.image18
then g.layerManager.touchEffectLayer:addChild(Image18:createWindow())Image18:addTouchEvent(g.layerManager.touchEffectLayer)
Image18:show()end end _B(_M,"enterShow",36,"reOpen",36)function _addTransparentBlock(a)a:_removeTransparentBlock()a._layoutBaseScene
=CCLayer:create()a._layoutBaseScene:setContentSize(g.config.designSize);a._layoutBaseScene:setTouchEnabled(true)g.util:adapterNodePosition(
a._layoutBaseScene,false)local b=a:getTouchPriority()-3 local function c()return true end a:setTouchEnabled(true)a._layoutBaseScene:registerScriptTouchHandler(
c,false,b,true)a:addChild(a._layoutBaseScene);end _B(_M,"setTouchPriorityForSelf",1342)function getTouchPriority(a)
return a._priority end function _removeTransparentBlock(a)if a._layoutBaseScene then if a._layoutBaseScene:getParent()
then a._layoutBaseScene:removeFromParentAndCleanup(true)end a._layoutBaseScene=nil end end function createInstance(a)
return TouchGroup:create()end function fixedTimeRefreshView(a)Logger.showTrace("BaseScene.fixedTimeRefreshView")end
function dispose(a)a:clear()end _B(_M,"clear",2,"playBgMusic",817,"playBgMusicById",1513,"getBgMusicId",7,"stopBgMusic",
2,"addNoter",2,"removeNoter",2)function hideScene(a)a:_addTransparentBlock()a:removeNoter()end function backScene(a)a:_removeTransparentBlock()
a:addNoter()end function initWidgetVariables(a,b)a.rootPanel=b local c=g.util:getNodeChildren(b)for d,e in pairs(c)do a[
d]=b:getUIByName(d)end end end)_R("ui/BaseSlotAdapter",function(...)module(...,seeall("lib.Class"),_PS)_ui=nil _icon=nil
_data=nil _createIcon_callback=nil _B(_M,"regUi",569)function regCreatIconCallback(a,b)a._createIcon_callback=b end
function _createIcon(a)if(a._createIcon_callback)then return a._createIcon_callback(a._data)end return nil end function
addContent(a,b)a:removeContent()a._data=b a._icon=a:_createIcon()a._ui:addChild(a._icon)end function removeContent(a)a._data
=nil if(a._icon)then a._icon:removeFromParentAndCleanup(true)a._icon=nil end end function dispose(a)a:removeContent()a._ui
=nil a._createIcon_callback=nil end end)_R("ui/BatchBuyPanel",function()return function(...)module(...,seeall(
"ui.BasePanel"),package.seeall)PageNavigator=require("ui.PageNavigatorUI")_jsonName="UI_Shop_Buy"
_hasMinMaxAndPriceWidgets=true function ctor(self,options,args)super.ctor(self)if type(args)~="table"or type(args.rewardData)
~="table"then if self.abortCtor then self:abortCtor()else self._closedDuringCtor=true end return end self._id=args.id
self._canBuyNum=args.canBuyNum self._priceType=args.priceType self._priceNum=args.priceNum self._priceId=args.priceId or
0 self._rewardData=args.rewardData self._sureCb=args.sureCb self._notLimit=args.notLimit self._itemType=self._rewardData[
1]self._itemTid=self._rewardData[2]self._itemNum=self._rewardData[3]self.flag=args.flag self:init()end function init(
self)self:initLayout()self:initPanelData()end function initLayout(self)self.panel=g.baseJsonUI:new(self._jsonName)self.label_title
=self.panel:getUIByName("Label_title")self.label_name=self.panel:getUIByName("Label_name")self.label_ownNum=self.panel:getUIByName(
"Label_ownNum")self.label_num=self.panel:getUIByName("Label_num")self.image_icon=self.panel:getUIByName("Image_icon")
self.label_today=self.panel:getUIByName("Label_todayNum")self.Button_reduce=self.panel:getUIByName("Button_reduce")self.Button_reduce10
=self.panel:getUIByName("Button_reduce10")self.Button_add=self.panel:getUIByName("Button_add")self.Button_add10=self.panel:getUIByName(
"Button_add10")self.bt_confirm=self.panel:getUIByName("Button_confirm")self.bt_cancel=self.panel:getUIByName(
"Button_cancel")g.util.addLabelStroke(self.label_name,ccc3(0,0,0))if self._hasMinMaxAndPriceWidgets then self.img_gold=
self.panel:getUIByName("Image_gold")self.label_costNum=self.panel:getUIByName("Label_costNum")self.bt_min=self.panel:getUIByName(
"Button_min")self.bt_max=self.panel:getUIByName("Button_max")self.bt_min:enableTitleStroke(ccc3(0x8e,0x40,0x1a),1,true)
self.bt_max:enableTitleStroke(ccc3(0x8e,0x40,0x1a),1,true)end g.util.addLabelStroke(self.label_title,ccc3(0x12,0x0b,0x06))
self._pageNavigator=self.PageNavigator:new()self._pageNavigator:regUI(self.Button_reduce,self.Button_add,nil,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)
self._pageNavigator:addPageChangeCb(function(currentnum)self:setPriceStatus(currentnum)end)self:setOutSideClose(true)
self:addWidget(self.panel)self.panel:addEvent(self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())
end function initPanelData(self)if self.icon==nil then self.icon=g.priceIconFactory:createIconByTable(self._rewardData,g.priceTypeConst.TYPE_5,
true)self.image_icon:addChild(self.icon)else self.icon:removeFromParentAndCleanup(true)self.icon=nil self:initPanelData()
return end self:_updateHasNum()self._pageNavigator:regPageInfo(self:getBuyTimes(),1)if self._hasMinMaxAndPriceWidgets
then self._pageNavigator:setCurrentPage(1)end self:setPriceStatus(1)self:setTodayBuyLabel()self.label_num:setText(self._pageNavigator:getCurrentPage())
end function _updateHasNum(self)if self._itemType==g.priceTypeConst.ITEM then local dbItem=g.itemFactory:getRecord(self._itemTid)
self.label_name:setText(dbItem.name)self.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(dbItem.quality)))
self.label_ownNum:setText(g.mainData.bagData:getNumByTempId(self._itemTid))elseif self._itemType==g.priceTypeConst.HERO
then local heroDbItem=g.databaseManager.heroReader:getRowById(self._itemTid)self.label_name:setText(heroDbItem.name)self.label_name:setColor(
ccc3(g.qualityColourConst.getColourByQualityId(heroDbItem.init_quality)))self.label_ownNum:setText(g.mainData.herosData:getHtidNum(
self._itemTid))else self.label_name:setText(g.priceIconFactory:getPriceNameByTypeAndID(self._itemType,0))local _,curNum=
g.spendManager:checkIsEnoughByInfo(self._itemType,0,false)self.label_ownNum:setText(curNum)end end function
setTodayBuyLabel(self)if self._canBuyNum==-1 then self.label_today:setVisible(false)else self.label_today:setVisible(
true)self.label_today:setText(string.format(lang("zyl_18"),self._canBuyNum))end end function createTabEvent(self)local
tab={["Button_confirm"]=function()self:buy()end,["Button_cancel"]=function()self:close()end,["Button_add10"]=function(
...)self:addTen()end,["Button_reduce10"]=function(...)self:reduceTen()end,}if self._hasMinMaxAndPriceWidgets then tab[
"Button_min"]=function(...)self:min()end tab["Button_max"]=function(...)self:max()end end return tab end function
createTabSound(self)local tab={["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK,["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK,[
"Button_add10"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN,["Button_reduce10"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN,}if self._hasMinMaxAndPriceWidgets
then tab["Button_min"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN tab["Button_max"]=g.soundConst.SOUND_BAG_OPEN_GRID_BTN end
return tab end function min(self)self._pageNavigator:setCurrentPage(1)self:setPriceStatus(self._pageNavigator:getCurrentPage())
end function max(self)self._pageNavigator:setCurrentPage(self:getBuyTimes())self:setPriceStatus(self._pageNavigator:getCurrentPage())
end function addTen(self)self._pageNavigator:setCurrentPage(self._pageNavigator:getCurrentPage()+10)self:setPriceStatus(
self._pageNavigator:getCurrentPage())end function reduceTen(self)self._pageNavigator:setCurrentPage(self._pageNavigator:getCurrentPage()
-10)self:setPriceStatus(self._pageNavigator:getCurrentPage())end function setPriceStatus(self,currentnum)self.label_num:setText(
currentnum)if not self._hasMinMaxAndPriceWidgets then return end if self._priceType==g.priceTypeConst.ITEM then local
path=require("game.struct.itemIcon.BaseItemIcon").resolveSmallIconPath(self._priceId)if path then self.img_gold:loadTexture(
path)end else self.img_gold:loadTexture(g.priceIconFactory:getPriceIconPath(self._priceType))end self.label_costNum:setText(
self._priceNum*currentnum)end function buy(self)local _data={id=self._id,flag=self.flag,num=self._pageNavigator:getCurrentPage()}
sendNotification(g.noteConst.BATCH_BUY,_data)if self._sureCb then self._sureCb(_data)end self:close()end function
getBuyTimes(self)local nums=self:getBuyNums()local buyMax=self._notLimit and nums or g.databaseManager.currentConfigReader:getShopBuyLimit()
local buyLimit=self._canBuyNum if buyLimit==-1 then return math.min(nums,buyMax)end return math.min(nums,math.min(
buyLimit,buyMax))end function getBuyNums(self)local price=self._priceNum if self._priceType==g.priceTypeConst.ITEM then
return math.floor(g.mainData.bagData:getNumByTempId(self._priceId)/price)end local _,money=g.spendManager:checkIsEnoughByInfo(
self._priceType,0,false)return math.floor(money/price)end function dispose(self)super.dispose(self)self.panel=nil end
function getName(self)return g.panelNameConst.batchBuyPanel end end end,true)_R("ui/BatchBuyPanel2",function(...)module(
...,_SU"BatchBuyPanel",_PS)_jsonName="UI_activity_yuanxiao_buy2"_hasMinMaxAndPriceWidgets=false function ctor(a,b,c)
super.super.ctor(a)if type(c)~="table"or type(c.rewardData)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor
=true end return end a._id=c.id a._tips=c.tips a._maxNum=c.maxNum a._rewardData=c.rewardData a._title=c.title or lang(
"translate_797")a._sureCb=c.sureCb a._itemType=a._rewardData[1]a._itemTid=a._rewardData[2]a._itemNum=a._rewardData[3]a:init()
end function init(a)super.init(a)a.label_title:setText(a._title)end function setTodayBuyLabel(a)a.label_today:setText(a._tips)
end function buy(a)local b={id=a._id,num=a._pageNavigator:getCurrentPage()}if b.num==0 then return end if a._sureCb then
a._sureCb(b)end a:close()end function getBuyTimes(a)return a._maxNum end function getName(a)return g.panelNameConst.batchBuyPanel2
end end)_R("ui/BossAppearPanel",function(...)module(...,_SU"BasePanel",_PS)UIEffectUtil=_RU"UIEffectUtil"RES_PATH=
"rebel/"REBEL_SHOW_DOWN_ARMA="bosschuxianTX_down"REBEL_SHOW_UP_ARMA="bosschuxianTX_up"WARNING_ARMA=
"panjunbossTX_weixian"FRAMERATE=UIEffectUtil.FrameRate function onMotionEnd(a)if a.auto_close then a:close()end if a.call_back
then a.call_back()end end function setData(a,b)a.htid=b["tid"]a.auto_close=b["auto_close"]a.call_back=b["call_back"]a.is_monster
=b["is_monster"]a._sound_id=b["sound_id"]end _B(_M,"createTabEvent",533,"_getWordResConst",926)function ctor(a,b,c)super.ctor(
a,b)if type(c)~="table"or not c.tid then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a:setData(
c)a:run()end _B(_M,"run",1560)function initPanel(a)a.panel=g.baseJsonUI:new("UI_current_appear_panel")a:addWidget(a.panel)
a:initComp()end function initComp(a)a.waitBtn=a.panel:getUIByName("Button_wait")a.goBtn=a.panel:getUIByName("Button_go")
a.shadowImg=a.panel:getUIByName("Image_shadow")a.blackBg=a.panel:getUIByName("Image_blackBarBg")a.waitBtn:enableTitleStroke(
ccc3(0x82,0x3d,0x0f),1,true)a.goBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a:addArmature()a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())end _B(_M,"addArmature",7905)function createTabSound(a)local b={}b[
"Button_wait"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_go"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function getName(a)return g.panelNameConst.BossAppearPanel end function clear(a)a.armature:dispose()a:removeRes()super.clear(
a)end _B(_M,"loadRes",6492,"removeRes",6493,"initStartMotion",4333)function runStartMotion(a)UIEffectUtil:playArmatureOnce(
WARNING_ARMA,nil,ccp(568,320),1,a.panel)UIEffectUtil:playArmatureOnce(REBEL_SHOW_UP_ARMA,nil,ccp(0,0),68,a.shadowImg,2)
UIEffectUtil:playArmatureOnce(REBEL_SHOW_DOWN_ARMA,nil,ccp(0,0),68,a.shadowImg,0)local b=function()g.motionManager:shakeScreen(
a,5)end UIEffectUtil:delayDoCallback(a.panel,72,b)AudioEngine.playEffectByID(g.soundConst.SOUND_BOSS_WARNING)local c=
CCArray:create()local d,e e=CCDelayTime:create(72/FRAMERATE)c:addObject(e)d=function()AudioEngine.playEffectByID(g.soundConst.SOUND_BOSS_BOSS_SHOW)
if a._sound_id then AudioEngine.playEffectByID(a._sound_id)end a.shadowImg:setVisible(true)end e=CCCallFunc:create(d)c:addObject(
e)e=CCDelayTime:create(40/FRAMERATE)c:addObject(e)d=function()a.blackBg:setVisible(true)end e=CCCallFunc:create(d)c:addObject(
e)e=CCDelayTime:create(4/FRAMERATE)c:addObject(e)d=function()AudioEngine.playEffectByID(g.soundConst.SOUND_BOSS_WORD_SHOW)
a:addWordArma()end e=CCCallFunc:create(d)c:addObject(e)e=CCDelayTime:create(120/FRAMERATE)c:addObject(e)d=function()a:onMotionEnd()
end e=CCCallFunc:create(d)c:addObject(e)a:runAction(CCSequence:create(c))end function addWordArma(a)local b=a:_getWordResConst()
a.wordArma=CCArmature:create(b.name)local c=a.wordArma:getAnimation()c:setSpeedScale(2)c:setMovementEventCallFunc(
function(a,d)if tonumber(d)==1 then c:play(string.format("%s_changtai",b.name))end end)c:play(string.format("%s_dongtai",
b.name))a.panel:addNode(a.wordArma)a.wordArma:setPosition(ccp(618,320))end function getName(a)return g.panelNameConst.bossAppearPanel
end end)_R("ui/Button",function(...)module(...,seeall("lib.Class"),_PS)function ctor(a,b)super.ctor(a,b)a:setTitleText(b.title)
a:setTitleFontSize(30)a:setTitleFontName("FZYHK--GBK1-0.ttf")a:loadTextures(b.bgs[1],b.bgs[2],b.bgs[3],UI_TEX_TYPE_LOCAL)
if b.onClick~=nil then a:addTouchEventListener(function(c,d)if d==TOUCH_EVENT_BEGAN then local e=b.beginSoundId if e
then AudioEngine.playEffectByID(e)end elseif d==TOUCH_EVENT_ENDED then b.onClick(a)end end)end end function
createInstance(a)return Button:create()end end)_R("ui/CommonQuickBuy",function(...)module(...,_SU"BasePanel",_PS)
PageNavigator=_RU"PageNavigatorUI"_B(_M,"ctor",4811,"init",4329,"initPanel",8159,"initPanelData",2467)function setBuyNum(
a,b)a.numLab:setText(b)a.tmpData.addNum=b a.tmpData.cost=a.getCostHandler(b)a.costLab:setText(a.tmpData.cost)if a.tmpData.cost
>g.mainData.userdata.gold then a.costLab:setColor(ccc3(0xfe,0x1a,0x0e))else a.costLab:setColor(ccc3(0xff,0xff,0xff))end
end _B(_M,"createTabEvent",7710,"createTabSound",5112,"addTen",3436,"reduceTen",3437)function getName(a)return g.panelNameConst.commonQuickBuyPanel
end _B(_M,"clear",221)end)_R("ui/CommonQuickBuyPanel",function(...)module(...,_SU"CommonQuickBuy",_PS)end)_R(
"ui/DragSlot",function(...)module(...,seeall("lib.Class"),_PS)DragManager=require("game.manager.DragManager")rect=nil
callback=nil ui=nil function regUI(a,b)local c=b:convertToWorldSpace(ccp(0,0))local d=b:getSize()local e=c.x+g.layerManager.stage_layer_posX
*g.layerManager.selfAdaptation_scaleX local f=c.y if a.isOffset then e=c.x*g.layerManager.selfAdaptation_scaleX f=c.y*g.layerManager.selfAdaptation_scaleX
end a.rect={e,f,e+d.width,f+d.height}a.ui=b DragManager:ins():regSlot(a)end function setOffset(a,b)a.isOffset=b end _B(
_M,"onTouchOver",103)function dispose(a)a.rect=nil a.callback=nil end end)_R("ui/DropRewardItem",function(...)module(...,
_SU"BaseListViewCell",_PS)function ctor(a)super.ctor(a)a._itemContainer=Layout:create()a:addChild(a._itemContainer)a._itemContainer:setPosition(
ccp(50,50))end function setData(a,b,c)a:initLayout()local d=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,
true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)a._itemContainer:addChild(d)d:setAnchorPoint(
ccp(0.5,0.5))super.setData(a,b,c)end _B(_M,"initLayout",602)function getItemContainer(a)return a._itemContainer end end)
_R("ui/EditBox",function(...)module(...,seeall("lib.Class"),_PS)function ctor(a,b,c,d,e,f)end function createInstance(a,
b,c,d,e)local f=CCScale9Sprite:create(b or g.resPathConst.PublicSource.."bg/public_bg_inputBg.png")local h=CCEditBox:create(
a,f)h:setInputFlag(kEditBoxInputFlagInitialCapsWord)h:setTouchPriority(-128)if(not e)then h:registerScriptEditBoxHandler(
editboxCommonHandler)end if(h:getChildByTag(1001))then local i=tolua.cast(h:getChildByTag(1001),"CCLabelTTF")i:setHorizontalAlignment(
kCCTextAlignmentLeft)if(c)then local j=CCSize(a.width-10,a.height-10)i:setDimensions(j)end if(d)then i:setVerticalAlignment(
d)else i:setVerticalAlignment(kCCVerticalTextAlignmentTop)end end return h end function editboxCommonHandler(a,b)local c,
d=a,b if type(a)=="string"then d,c=a,b end if d=="began"then local e,f=c:getPosition()c:setPosition(ccp(e,f))elseif d==
"ended"then elseif d=="changed"then elseif d=="return"then Logger.showDebug("return, text = %s",c:getText())end end
function clearTouchStat(...)local a=LayerManager.getCurrentPopLayer()if(a)then a:clearTouchStat()end end end)_R(
"ui/FcChangeMotionItem",function(...)module(...,_SU"BaseUI",_PS)local function _disableTouchTree(n)if not n or(tolua and tolua.isnull and tolua.isnull(n))then return end local w=(tolua and tolua.cast and(tolua.cast(n,"Widget")or tolua.cast(n,"CCNode")))or n if w.setTouchEnabled then pcall(w.setTouchEnabled,w,false)end if w.getChildren then local ch=w:getChildren()if ch and ch.count then for idx=0,ch:count()-1 do local sub=ch:objectAtIndex(idx)if sub then _disableTouchTree(sub)end end end end end function showFcByValue(a,b,c,d)a.oldFc=b a.fc=c a.pos=d
a:showTips()end function show(a,b)a.oldFc=g.mainData.userdata.oldFc or g.mainData.userdata.fc a.fc=g.mainData.userdata.fc
a.pos=b a:showTips()end function remove(a)if a.panel then a:dispose()end end function showTips(a)if a.oldFc==a.fc then
return end if a.panel then a:dispose()end a.timerId=-1 a.numArray={3,6,9,3,6,9,3,6,9,3,6,9,1,3,2,4,5,0}a.vWidth=g.display.width
a.vHeight=g.display.height a.panel=g.baseJsonUI:new("UI_current_battle")_disableTouchTree(a.panel)a.bg=a.panel:getUIByName("Image_bg")a.img_fc=a.panel:getUIByName(
"Image_zhandouli")a.pl_num=a.panel:getUIByName("Panel_num")a.img_up=a.panel:getUIByName("Image_up")a.pl_up=a.panel:getUIByName(
"Panel_up")a.img_down=a.panel:getUIByName("Image_down")a.pl_down=a.panel:getUIByName("Panel_down")local b=0 a.imgNum_up=
g.baseNumberImage:new(g.numberImageConst.FIGHT_ZHILIAO,b)a.imgNum_up:setPosition(ccp(145,0))a.imgNum_up:setAnchorPoint(
CCPoint(1,0))a.imgNum_up:setScale(0.8)a.pl_up:addChild(a.imgNum_up)a.imgNum_down=g.baseNumberImage:new(g.numberImageConst.FIGHT_PUGONG,
b)a.imgNum_down:setPosition(ccp(145,8))a.imgNum_down:setAnchorPoint(CCPoint(1,0))a.imgNum_down:setScale(0.8)a.pl_down:addChild(
a.imgNum_down)local c=a.oldFc<a.fc if c then a.imgNum_up:setText(a.fc-a.oldFc)AudioEngine.playEffectByID(419)else a.imgNum_down:setText(
a.oldFc-a.fc)AudioEngine.playEffectByID(420)end a:setFcUpStart(c)if a.pos then a.panel:setPosition(a.pos)else a.panel:setPosition(
ccp(a.vWidth/2,120))end a.panel:setAnchorPoint(CCPoint(.5,.5))g.layerManager.alertLayer:addChild(a.panel,98)a.zhandouliNumber
=g.baseNumberImage:new(g.numberImageConst.BATTLE_BIG_TYPE,b)a.pl_num:addChild(a.zhandouliNumber)a.zhandouliNumber:setText(
a.oldFc)a.panel:runAction(CCSequence:create(a:actionFadeArray()))a.pl_num:runAction(CCSequence:createWithTwoActions(
CCMoveBy:create(0.15,ccp(0,15)),CCMoveBy:create(0.15,ccp(0,-15))))a.img_fc:runAction(CCSequence:createWithTwoActions(
CCMoveBy:create(0.15,ccp(0,15)),CCMoveBy:create(0.15,ccp(0,-15))))a.pl_num:runAction(CCSequence:createWithTwoActions(
CCScaleBy:create(0.15,1,1.4),CCScaleBy:create(0.15,1,1/1.4)))a.img_fc:runAction(CCSequence:createWithTwoActions(
CCScaleBy:create(0.15,1,1.4),CCScaleBy:create(0.15,1,1/1.4)))a:addTimer()g.util:adapterNodePosition(a.panel,false)end
function setFcUpStart(a,b)a.pl_up:setVisible(b)a.pl_down:setVisible(not b)local c,d=nil,nil local e=nil if b then e=a.pl_up
c,d=a.pl_down:getPositionX(),a.pl_up:getPositionY()e:setPosition(ccp(c,d-20))else e=a.pl_down c,d=a.pl_down:getPositionX(),
a.pl_down:getPositionY()e:setPosition(ccp(c,d+20))end local f=CCMoveTo:create(1.5,ccp(c,d))local g=CCArray:create()g:addObject(
f)e:runAction(CCSequence:create(g))local h=CCDelayTime:create(1)local i=CCFadeOut:create(.5)local j=CCArray:create()j:addObject(
h)j:addObject(i)e:runAction(CCSequence:create(j))end function actionFadeArray(a)local b=CCCallFunc:create(function()a:dispose()
end)local c=CCFadeIn:create(.1)local d=CCDelayTime:create(2)local e=CCFadeOut:create(.2)local f=CCArray:create()f:addObject(
c)f:addObject(d)f:addObject(e)f:addObject(b)return f end function addTimer(a)local b=a.fc-a.oldFc if b<0 then b=a.oldFc-
a.fc end local c=string.len(tostring(b))local d=10 a.timerId=g.timerManager:addTimer(0.03,function()a:_lessTimerChangeFunc(
c)end,function()a:_lessTimerComplete()end,d)end function _lessTimerChangeFunc(a,b)local c=string.len(tostring(a.fc))
local d=c-b local e=""if d>0 then e=string.sub(tostring(a.fc),1,d)end for f=1,b do a.numArray[f]=a.numArray[f]+1 if a.numArray[
f]>=10 then a.numArray[f]=0 end e=string.format("%s%s",e,a.numArray[f])end a.zhandouliNumber:setText(e)end function
_lessTimerComplete(a)a.zhandouliNumber:setText(a.fc)a:removeTimer()local b=function()a.pl_up:setVisible(false)a.pl_down:setVisible(
false)end g.util:performWithDelay(a.pl_up,b,1)end function removeTimer(a)if a.timerId~=-1 then a.timerId=g.timerManager:removeTimer(
a.timerId)end end _B(_M,"numChange",2)function dispose(a)g.guideManager:register(a)g.guideManager:unregister(a)g.guideManager:unregister(
a)a:removeTimer()a.zhandouliNumber:dispose()a.imgNum_up:dispose()a.imgNum_down:dispose()if a.panel then a.panel:removeFromParentAndCleanup(
true)a.panel=nil end end function getGuideName(a)return"FcChangeMotionItem"end _B(_M,"guideProcess",1592,"guideClear",
2226)end)_R("ui/IconOuterNum",function(...)module(...,_SU"BaseUI",_PS)function regInfo(a,b,c,d,e)a.m_factorIcon=b;a:addChild(
a.m_factorIcon);if not c then return end d=d or ccc3(70,22,1)e=e or 30 local f=string.format("x%s",c);local g=a.m_factorIcon:getSize().width
+10;a.m_numLab=Label:create()a.m_numLab:setFontSize(e)a.m_numLab:setColor(d)a.m_numLab:setAnchorPoint(CCPoint(0,0))a.m_numLab:setTextHorizontalAlignment(
0)a.m_numLab:setPosition(ccp(g,0))a:addChild(a.m_numLab)a.m_numLab:setText(f)a:updateSize()end function setNum(a,b)if 0
==b then a.m_numLab:setVisible(false);return end a.m_numLab:setVisible(true)local c=string.format("x%s",b);a.m_numLab:setText(
c)a:updateSize()end function updateSize(a)local b=0;if a.m_numLab:isVisible()then b=a.m_numLab:getContentSize().width
end local c=a.m_factorIcon:getSize().width+b;local d=a.m_factorIcon:getSize().height;a:setSize(CCSizeMake(c,d));end _B(
_M,"createInstance",239,"dispose",224)end)_R("ui/IconTipFactory",function(...)module(...,seeall("lib.Class"),_PS)_ins=
nil _B(_M,"ins",951)function createIconTipByType(a,b,c)if b==g.iconTipTypeConst.IconType_1 then if c==nil then Logger.showFatal(
"打折数没有传入")return end return a:createTip(1,string.format(lang("zyl_19"),c),ccc3(0x84,0x04,0x04))elseif b==g.iconTipTypeConst.IconType_2
then return a:createTip(2,lang("zyl_20"),ccc3(0x85,0x2c,0x00))elseif b==g.iconTipTypeConst.IconType_3 then return a:createTip(
3,lang("zyl_21"),ccc3(0xa2,0x4f,0x19))elseif b==g.iconTipTypeConst.IconType_4 then return a:createTip(4,lang("zyl_22"),
ccc3(0x02,0x46,0x6d))elseif b==g.iconTipTypeConst.IconType_5 then return a:createTip(4,lang("zyl_23"),ccc3(0x02,0x46,
0x6d))end end function createTip(a,b,c,d)local e=Layout:create()local f=ImageView:create()f:loadTexture(string.format(
"%s%s.png",g.resPathConst.IconTip,b))e:addChild(f)local h=Label:create()h:setFontSize(22)h:setColor(ccc3(0xff,0xff,0xff))
h:setText(c)e:addChild(h)h:setRotation(-25)g.util.addLabelStroke(h,d)e:setSize(f:getSize())return e end end)_R(
"ui/Image",function(...)module(...,seeall("lib.Class"),_PS)function createInstance(a)return CCSprite:create(a.sprite)end
end)_R("ui/Image18",function(...)module(...,seeall("lib.Class"),_PS)WINSIZE=CCDirector:sharedDirector():getWinSize()
function createWindow(a)local b="gameImage/icon/18+.png"a.new_more_icon=CCSprite:create(b)g.layerManager.touchEffectLayer.image18
=a.new_more_icon a.new_more_icon:setAnchorPoint(CCPoint(0.5,0.5))a.new_more_icon:setVisible(false)a.new_more_icon:setOpacity(
255*0.8)a.new_more_icon:setPosition(ccp(g.config.designSize.width*.5-300,WINSIZE.height-180))return a.new_more_icon end
function addTouchEvent(a,b)local c=g.touchPriorityManager:getPriorityByType(g.touchPriorityManager.TIPSLAYER)a._rootLayout
=CCLayerColor:create(ccc4(0,0,0,0))a._rootLayout:setTouchEnabled(true)local function d(b,c,d)if b=="began"then a.began_point
={_x=c,_y=d}local e=a.new_more_icon:getParent():convertToNodeSpace(ccp(c,d))local f=a.new_more_icon:boundingBox()if f:containsPoint(
e)and g.layerManager.touchEffectLayer.image18:isVisible()then a.new_more_icon.isContainsPoint=false a.new_more_icon.move
=false local h=a.new_more_icon:getParent():convertToNodeSpace(ccp(c,d))local i=a.new_more_icon:boundingBox()a.new_more_icon.isContainsPoint
=true return true end return false elseif b=="moved"then a.move_point={_x=c,_y=d}if a.new_more_icon.isContainsPoint and
a:getDistance(a.began_point,a.move_point)>=20 then a.new_more_icon:stopAllActions()a.new_more_icon:setPosition(ccp(c,d))
a.new_more_icon.move=true a.new_more_icon:setOpacity(255)end elseif b=="ended"then if a.new_more_icon.move then if a.timeId
~=-1 then a.timeId=g.timerManager:removeTimer(a.timeId)a.timeId=-1 end local j=function()local b=CCArray:create()b:addObject(
CCMoveTo:create(0.1,ccp(g.config.designSize.width*.5-100,WINSIZE.height-100)))b:addObject(CCCallFunc:create(function()a.new_more_icon:setOpacity(
255*0.8)end))a.new_more_icon:runAction(CCSequence:create(b))end else end a.new_more_icon.isContainsPoint=false a.new_more_icon.move
=false end end a._rootLayout:registerScriptTouchHandler(d,false,c,true)a._rootLayout:setTouchMode(kCCTouchesOneByOne)a._rootLayout:setTouchPriority(
c)b:addChild(a._rootLayout)end _B(_M,"getDistance",5248,"isShow",8)function show(a)if g.layerManager.touchEffectLayer.image18
then g.layerManager.touchEffectLayer.image18:setVisible(a:isShow())end end _B(_M,"dispose",224)end)_R(
"ui/LessTimeLabelAdapter",function(...)module(...,seeall("lib.Class"),_PS)_lbl=nil _timerId=nil _timerChangeFunc=nil
_timerChangeFuncParam=nil _onTimerCompleteFunc=nil _completeFuncParam=nil function ctor(a)a._lbl=nil a._timerId=nil a._lessSec
=nil a._timerChangeFunc=nil a._timerChangeFuncParam=nil a._onTimerCompleteFunc=nil a._completeFuncParam=nil end function
regInfo(a,b,c,d,e,f)if tolua.type(b)~="Label"then Logger.showFatal("LessTimeLabelAdapter中只能注册Label")return end a._lbl=b
a._timerChangeFunc=c a._timerChangeFuncParam=d a._onTimerCompleteFunc=e a._completeFuncParam=f end function setLessTime(
a,b)if a._lbl==nil then Logger.showTrace("LessTimeLabelAdapter:setLessTime之前需要先regInfo");return end if b<=0 then a:_clearTimer()
a._lessSec=0 a:_onTimer()else a:_startTimer(b)end end function _startTimer(a,b)a:_clearTimer()b=math.floor(b)a._lessSec=
b a:_onTimer()a._timerId=g.timerManager:addTimer(1,a._onTimerHandler,a._onTimerComplete,b,a,a)end function
_onTimerHandler(a)a._lessSec=a._lessSec-1 a:_onTimer()end function _onTimer(a)if a._timerChangeFunc~=nil then if a._timerChangeFuncParam
then if a._lbl and a._lbl.setText and not tolua.isnull(a._lbl)then a._lbl:setText(string.format("%s",a._timerChangeFunc(
a._timerChangeFuncParam,a._lessSec)))end else if a._lbl and a._lbl.setText and not tolua.isnull(a._lbl)then a._lbl:setText(
string.format("%s",a._timerChangeFunc(a._lessSec)))end end else if a._lbl and a._lbl.setText then a._lbl:setText(g.timeUtil:getTimeString(
a._lessSec))end end end function _onTimerComplete(a)if a._onTimerCompleteFunc~=nil then a._onTimerCompleteFunc(a._completeFuncParam)
end end function _clearTimer(a)if a._timerId~=-1 then g.timerManager:removeTimer(a._timerId)end a._lessSec=0 a._timerId=
-1 end function dispose(a)a:_clearTimer()a._lbl=nil a._timerId=nil a._lessSec=nil a._timerChangeFunc=nil a._timerChangeFuncParam
=nil a._onTimerCompleteFunc=nil a._completeFuncParam=nil end end)_R("ui/LessTimeLabelAdapter2",function(...)module(...,
_SU"LessTimeLabelAdapter",_PS)function _onTimer(a)if a._timerChangeFunc~=nil then if a._timerChangeFuncParam then if a._lbl
and a._lbl.setText then a._timerChangeFunc(a._timerChangeFuncParam,a._lessSec)end else if a._lbl and a._lbl.setText then
a._timerChangeFunc(a._lessSec)end end else if a._lbl and a._lbl.setText then a._lbl:setText(g.timeUtil:getTimeString(a._lessSec))
end end end end)_R("ui/ListViewScrollByGapAdapter",function(...)module(...,seeall("lib.Class"),_PS)_M=getfenv(1)
HORIZONTAL=2 VERTICAL=1 ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"ListViewWithBaseCellAdapter._bindDelegatedMethods(
_M,"_listViewAdapter",{"getShowAllCell","getCellByIndex","unabledTouchMovedAndEndMovedDist","setTouchMovedEnabled",
"addData","scrollToPercent","jumpToPercent",})function ctor(a,...)a._list=nil a._dir=nil a._moveEndCb=nil a._perPageShowNum
=nil a._scrollingCb=nil a._data=nil end function setTouchEndSmoothMove(a,b)a._isTouchEndSmoothMove=b end function
regListInfo(a,b,c,d,e,f,g,h,i)a._list=b a._perPageShowNum=c a._dir=d a._moveEndCb=e a._scrollingCb=f local j=false local
k=0 local function l(b,c)if c==LISTVIEW_ONSELECTEDITEM_START then j=false k=a:getCurrentPercent()elseif c==
LISTVIEW_ONSELECTEDITEM_END then j=true if a._isTouchEndSmoothMove then local d=(k>a:getCurrentPercent())and 0 or 0.95 a._listViewAdapter:scrollToPercent(
a:_getNeedScrollToPercent(d),0.5,false)if a._moveEndCb~=nil then a._moveEndCb()end end end end local function m(b,c)if c
==SCROLLVIEW_EVENT_SCROLL_END then if a._isTouchEndSmoothMove then return end if j==true then j=false a._listViewAdapter:scrollToPercent(
a:_getNeedScrollToPercent(),0.3,false)end if a._moveEndCb~=nil then a._moveEndCb()end elseif c>=
SCROLLVIEW_EVENT_BOUNCE_TOP and c<=SCROLLVIEW_EVENT_BOUNCE_RIGHT then if j==true and a._moveEndCb~=nil then a._moveEndCb()
end elseif c==SCROLLVIEW_EVENT_SCROLLING then if a._scrollingCb~=nil then a._scrollingCb()end end end a._list:addEventListenerListView(
l)a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a._list,g,h,i)a._listViewAdapter:regScorllViewEventCb(
m)end function getListViewWithBaseCellAdapter(a)return a._listViewAdapter end function refreshData(a,b)a._data=b or{}a._listViewAdapter:resetData(
b)end function _getNeedScrollToPercent(a,b)local c=#a._data-a._perPageShowNum if c==0 then return 0 end return a:getListCurrentScrollToIndex(
b)/c*100 end function getCurrentPercent(a)local b=0 if a._dir==HORIZONTAL then b=a._list:getScrollToPercentHorizontal()
elseif a._dir==VERTICAL then b=a._list:getScrollToPercentVertical()end if b>100 then return 100 elseif b>=0 and b<=100
then return b end return 0 end function getListCurrentScrollToIndex(a,b)b=b or 0.5 local c=math.max(0,#a._data-a._perPageShowNum)
return math.floor(a:getCurrentPercent()*c/100+b)end function setDataAndJumpToPercent(a,b,c,d)a._data=b or{}a._listViewAdapter:setDataAndJumpToPercent(
b,c,d)end function dispose(a)a._listViewAdapter:dispose()a._list=nil a._dir=nil a._moveEndCb=nil a._perPageShowNum=nil a._scrollingCb
=nil a._data=nil end end)_R("ui/ListViewWithBaseCellAdapter",function(...)module(...,seeall("lib.Class"),_PS)_M=getfenv(
1)SCROLL_DIR_HORIZONTAL=0 SCROLL_DIR_VERTICAL=1 _adapterName="ListViewWithBaseCellAdapter"_hasBoundaries=true
_notifyResetCellMessage=true _useLastScrollPercentOnStop=true _jumpWhenReselected=true function _bindDelegatedMethods(a,
b,c)for d,e in ipairs(c)do a[e]=function(a,...)local c=a[b]return c[e](c,...)end end end _B(_M,"new",544)function ctor(a)
a._scorllDir=nil a._cellContainer=nil a._cells=nil a._cellPool=nil a._gap=nil a._listView=nil a._cellWorH=nil a._cellFile
=nil a._datas=nil a._indexTb=nil a._fixNum=nil a._fixWorH=nil a._fixGap=nil a._cellTouchCb=nil a._cellTouchCbInstance=
nil a._cellSelectedCb=nil a._cellSelectedCbInstance=nil a._curSelectCellIndex=nil a._createrFunc=nil a._createrInstance=
nil a._scorllViewEventCb=nil a._scorllViewEventInstance=nil a._cellNeedAddTouchEvent=true if a._hasBoundaries then a:setBoundariesGap(
0,0,0,0)a:setCellExtraRect(0,0,0,0)end end function regCellCreater(a,b,c)if type(b)~="function"then Logger.showFatal(
"regCellCreater中只能注册方法")return end a._createrFunc=b a._createrInstance=c end function getCellByCellTypeFromPool(a,b)if a._cellPool
==nil then return nil end for c=1,#a._cellPool do local d=a._cellPool[c]if d:getCellType()==b then table.remove(a._cellPool,
c)d:setVisible(true)return d end end return nil end function _validateListViewAndCell(a,b,c)if b==nil then Logger.showFatal(
a._adapterName.."中不能注册为nil的listView")return false end local d=tolua.type(b)if d~="ListView"and d~="ScrollView"then
Logger.showFatal(a._adapterName.."中只能注册ListView or ScrollView")return false end if c~=nil and c.IsListViewCell~=true
then Logger.showFatal(a._adapterName.."中注册的cellFile必须继承自BaseListViewCell")return false end return true end function
_bindListViewCore(a,b,c,d,e,f,g,h,i)a:_clearAll()if d~=nil then a._cellWorH=tonumber(d)or 1 end a._fixNum=math.max(1,
math.floor(tonumber(f)or 1))if g~=nil then a._fixWorH=tonumber(g)or 0 end a._fixGap=tonumber(h)or 0 a._gap=tonumber(e)or
0 if tolua.type(b)=="ListView"then b:removeAllItems()else b:removeAllChildren()end a._listView=b a._scorllDir=(a._listView:getDirection()
==2)and SCROLL_DIR_HORIZONTAL or SCROLL_DIR_VERTICAL a._cells={}a._cellPool={}a._indexTb={}a._cellContainer=Layout:create()
a._cellFile=c a._titleCellFile=i if tolua.type(a._listView)=="ListView"then a._listView:pushBackCustomItem(a._cellContainer)
else a._listView:addChild(a._cellContainer)end if a._hasBoundaries then a:setBoundariesGap(a._listViewTopGap,a._listViewBottomGap,
a._listViewLeftGap,a._listViewRightGap)end a:_initListView()end function regUI(a,b,c,d,e,f,g,h)if not a:_validateListViewAndCell(
b,c)then return end a:_bindListViewCore(b,c,d or 1,e,f,g or 0,h)end function setCellExtraRect(a,b,c,d,e)a._cellExtraUp=b
or 0 a._cellExtraDown=c or 0 a._cellExtraLeft=d or 0 a._cellExtraRight=e or 0 if a._datas then a:resetData(a._datas)end
end function setBoundariesGap(a,b,c,d,e)a:clearBoundaries()a._listViewTopGap=b or 0 a._listViewBottomGap=c or 0 a._listViewLeftGap
=d or 0 a._listViewRightGap=e or 0 if a._listView and tolua.type(a._listView)=="ListView"then if a._scorllDir==
SCROLL_DIR_VERTICAL then if a._listViewTopGap~=0 then a._topLayout=Layout:create()a._topLayout:setSize(CCSize(a._listViewLeftGap
or 1,a._listViewTopGap))a._listView:insertCustomItem(a._topLayout,0)end if a._listViewBottomGap~=0 then a._bottomLayout=
Layout:create()a._bottomLayout:setSize(CCSize(a._listViewLeftGap or 1,a._listViewBottomGap))a._listView:pushBackCustomItem(
a._bottomLayout)end elseif a._scorllDir==SCROLL_DIR_HORIZONTAL then if a._listViewLeftGap~=0 then a._leftLayout=Layout:create()
a._leftLayout:setSize(CCSize(a._listViewLeftGap,a._listViewTopGap or 1))a._listView:insertCustomItem(a._leftLayout,0)end
if a._listViewRightGap~=0 then a._rightLayout=Layout:create()a._rightLayout:setSize(CCSize(a._listViewRightGap,a._listViewTopGap
or 1))a._listView:pushBackCustomItem(a._rightLayout)end end end if a._datas then a:resetData(a._datas)end end function
clearBoundaries(a)a:_removeBoundariesItem(a._topLayout)a._topLayout=nil a:_removeBoundariesItem(a._bottomLayout)a._bottomLayout
=nil a:_removeBoundariesItem(a._leftLayout)a._leftLayout=nil a:_removeBoundariesItem(a._rightLayout)a._rightLayout=nil a._listViewTopGap
=0 a._listViewBottomGap=0 a._listViewLeftGap=0 a._listViewRightGap=0 end function _removeBoundariesItem(a,b)if a._listView
and b and tolua.type(a._listView)=="ListView"then a._listView:removeItem(a._listView:getIndex(b))end end function
setCellNeedAddTouchEvent(a,b)a._cellNeedAddTouchEvent=b end function regCellTouchCallBack(a,b,c)if type(b)~="function"
then return end a._cellTouchCb=b a._cellTouchCbInstance=c end function regCellSelectedCallBack(a,b,c)if type(b)~=
"function"then return end a._cellSelectedCb=b a._cellSelectedCbInstance=c end function getCurShowIndex(a)return a:_getCurShowIndex()
end function resetData(a,b,c)if b==nil then b={}end if type(b)~="table"then Logger.showFatal(a._adapterName..
"中的resetData只支持table")return end a._stopRefreshCell=true local d=a:_findCellByIndex(a._curSelectCellIndex)if d then d:cancelSelected()
d:clearData()end a._curSelectCellIndex=nil a._datas=a:_cloneDatas(b)if a._listView==nil then return end a:_updateContainerSize()
a._stopRefreshCell=false a:_caleCells(c)end function _stepByStepMotion(a,b)local function c(c)if#b==0 then return end
local function d()local d=table.remove(b,1)a:addData(d)c(c)end g.util:performWithDelay(a._listView,d,0.03)end c(c)end
function stopScroll(a)local b=(a._useLastScrollPercentOnStop and a._lastScrollPercent)or a:getCurrentScrollPercent()a:jumpToPercent(
b)end _B(_M,"_cloneDatas",3260)function changeDataAtIndex(a,b,c)if c==nil then return false end b=tonumber(b)if b==nil
then return false end b=math.floor(b)local d=#a._datas if b<1 or b>d then return a:addDataAt(c,b)end a._datas[b]=c local
e=a:_findCellByIndex(b)if e then local f=#a._cells local g=f for h=f,1,-1 do if e==a._cells[h]then g=h a:_pushCell2Pool(
e)table.remove(a._cells,h)break end end local i=a:_createCell(b)if i:getParent()==nil then a._cellContainer:addChild(i)
end a:_setCellIndexAndData(i,b,true)table.insert(a._cells,g,i)end return true end function getDataLength(a)return a._datas
and#a._datas or 0 end function addData(a,b)return a:addDataAt(b,-1)end function addDataAt(a,b,c)if b==nil then Logger.showFatal(
a._adapterName..".addData不能添加空data")return false end if type(c)~="number"then Logger.showFatal("addItemAt非法的index类型")end
if a._datas==nil then a._datas={}end local d=#a._datas if c<1 or c>d then c=d+1 end table.insert(a._datas,c,b)if a._listView
==nil then return end a:_updateContainerSize()a:_caleCells()return true end function selectedData(a,b,c)if a._datas==nil
then return false end for d=1,#a._datas do if a._datas[d]==b then return a:selectedIndex(d,c)end end return false end
function _calcSelectedJumpTarget(a,b,c,d)local e=b*a._cellWorH+(b-1)*a._gap return e-(d+a._cellWorH)/2 end function
_jumpToTargetOffset(a,b)local c=(a._listView:getDirection()==2)local d=c and a._cellContainer:getSize().width or a._cellContainer:getSize().height
local e=c and a._listView:getSize().width or a._listView:getSize().height d=d-e if d<=0 then a:jumpToPercent(0)return
end local f=b(c,e)local g=f/d*100 if g~=g or g<0 then g=0 elseif g>100 then g=100 end a:jumpToPercent(g)end function
selectedIndex(a,b,c,d)if b==nil or a._datas==nil or a._datas[b]==nil then return false end if a._curSelectCellIndex==b
and not a._jumpWhenReselected then return true end if a._curSelectCellIndex~=b then local e=a:_findCellByIndex(a._curSelectCellIndex)
if e then e:cancelSelected()end a._curSelectCellIndex=b local f=a:_findCellByIndex(a._curSelectCellIndex)if f then f:setSelected(
d)a:_selectedCb(f.data)end end if c~=true then a:_jumpToTargetOffset(function(c,d)return a:_calcSelectedJumpTarget(b,c,d)
end)end return true end function jumpToIndex(a,b)a:_jumpToTargetOffset(function(c,d)local e=math.floor((b-1)/a._fixNum)+
1 local f=e*a._cellWorH+(e-1)*a._gap return f-(d+a._cellWorH)/2 end)end function getSelectedIndex(a)return a._curSelectCellIndex
end function removeData(a,b)if a._datas==nil then return false end for c=1,#a._datas do if a._datas[c]==b then return a:removeDataAt(
c)end end return false end function removeDataAt(a,b)if b==nil or a._datas==nil or a._datas[b]==nil then return false
end table.remove(a._datas,b)if a._listView==nil then return end a:_updateContainerSize()a:_caleCells()return true end
function jumpToPercent(a,b)if a._listView==nil then return end a:_resetLastScrollPercent(b)if a._scorllDir==
SCROLL_DIR_HORIZONTAL then a._listView:jumpToPercentHorizontal(b)else a._listView:jumpToPercentVertical(b)end a:_refreshCells()
end function setDataAndJumpToPercent(a,b,c,d)if c<0 then c=0 end if c>100 then c=100 end if a._listView==nil then return
end a:_resetLastScrollPercent(c)local function e()if not a._listView or(tolua and tolua.isnull and tolua.isnull(a._listView))
then return end a:resetData(b,false)if a._scorllDir==SCROLL_DIR_HORIZONTAL then a._listView:jumpToPercentHorizontal(c)
else a._listView:jumpToPercentVertical(c)end a:_refreshCells()if d then d()end end a._listView:runAction(CCSequence:createWithTwoActions(
CCDelayTime:create(0.0),CCCallFunc:create(e)))end function _resetLastScrollPercent(a,b)a._lastScrollPercent=b if a._lastScrollPercent
>100 then a._lastScrollPercent=100 elseif a._lastScrollPercent<0 then a._lastScrollPercent=0 end end function
scrollToPercent(a,b,c,d)if a._listView==nil then return end c=c or 1 d=d or false a:_resetLastScrollPercent(b)if a._scorllDir
==SCROLL_DIR_HORIZONTAL then a._listView:scrollToPercentHorizontal(b,c,d)else a._listView:scrollToPercentVertical(b,c,d)
end end function regScorllViewEventCb(a,b,c)if b==nil or type(b)~="function"then Logger.showFatal(
"regScorllViewEventCb中cb只能注册回调方法")return end a._scorllViewEventCb=b a._scorllViewEventInstance=c end function
setTouchEndSmoothMove(a,b)a._listView:setTouchEndSmoothMove(b)end function getCurrentScrollPercent(a)if a._scorllDir==
SCROLL_DIR_HORIZONTAL then return a._listView:getScrollToPercentHorizontal()end return a._listView:getScrollToPercentVertical()
end function unabledTouchMovedAndEndMovedDist(a,b,c)a:unabledTouchMoved()if b==nil then Logger.showFatal(a._adapterName
..".unabledTouchMovedAndEndMovedDist中注册的eachMoveDist为nil")end local d=false local function e(e,f)if f==
SCROLLVIEW_TOUCH_EVENT_BEGAN then if a._isScrolling==true then return end d=true elseif f==SCROLLVIEW_TOUCH_EVENT_ENDED
then if d~=true then return end d=false local g=a._listView:getScrollViewTouchStartPos()local h=a._listView:getScrollViewTouchEndPos()
local i=20 local j=(a._scorllDir==SCROLL_DIR_HORIZONTAL)local k=j and(h.x-g.x)or(h.y-g.y)local l=a:getCurrentScrollPercent()
local m=a._lastScrollPercent or l local n=(j and a._listView:getInnerContainerSize().width or a._listView:getInnerContainerSize().height)
-b if k>i then m=(n==0)and 0 or(m-b/n*100)a:scrollToPercent(m,c)elseif k<-i then m=(n==0)and 0 or(m+b/n*100)a:scrollToPercent(
m,c)elseif l~=m then if not(m==m)then m=0 end a:scrollToPercent(m,c)end end end a._listView:addTouchEventListenerScrollView(
e)end function unabledTouchMoved(a)if a._listView==nil then Logger.showFatal("暂未注册listView。调用"..a._adapterName..
".unabledTouchMoved方法前，请先regUI")return end a:setTouchMovedEnabled(false)end function setTouchMovedEnabled(a,b)if a._listView
==nil then Logger.showFatal("暂未注册listView。调用"..a._adapterName..".unabledTouchMoved方法前，请先regUI")return end a._listView:setTouchMovedEnabled(
b)end function getCellByIndex(a,b)return a:_findCellByIndex(b)end function getShowAllCell(a)local b,c=a:_getCurShowIndex()
local d={}for e=b,c do table.insert(d,a:getCellByIndex(e))end return d end function _getCurShowIndex(a)if a._cells==nil
or#a._cells==0 then return 0,0 end return a._indexTb[a._cells[1]],a._indexTb[a._cells[#a._cells]]end function
_initListView(a)local function b(b,c)if a._stopRefreshCell==true or not a._listView or(tolua and tolua.isnull and tolua.isnull(a._listView))then return end a:_refreshCells()a._isScrolling=(c==SCROLLVIEW_EVENT_SCROLLING)if a._scorllViewEventCb
then if a._scorllViewEventInstance then a._scorllViewEventCb(a._scorllViewEventInstance,b,c)else a._scorllViewEventCb(b,
c)end end end a._listView:addEventListenerScrollView(b)end function _mountVisibleCell(a,b,c)local d=a:_createCell(b)if d:getParent()
==nil then a._cellContainer:addChild(d)end a:_setCellIndexAndData(d,b,true)if c then table.insert(a._cells,c,d)else
table.insert(a._cells,d)end end function _refreshCells(a)if a._stopRefreshCell==true then return end if a._datas==nil or
#a._datas==0 or a._cells==nil or a._listView==nil or a._cellContainer==nil or(tolua and tolua.isnull and(tolua.isnull(a._listView)or tolua.isnull(a._cellContainer)))then return end local b,c=a:_caleCanShowIndex()if b==0 then return end local d,e=a:_getCurShowIndex()if d==
b and e==c then return end local f=#a._cells if f>0 then d=a._indexTb[a._cells[1]]local g=b while g>d do local h=a._cells[
g-d]a:_pushCell2Pool(h)table.remove(a._cells,g-d)g=g-1 end f=#a._cells if f>0 then e=a._indexTb[a._cells[#a._cells]]g=e
local i=0 while g>c and f-i>0 do local j=a._cells[f-i]a:_pushCell2Pool(j)table.remove(a._cells,f-i)i=i+1 g=g-1 end end
end if#a._cells>0 then d=a._indexTb[a._cells[1]]for k=b,d-1 do a:_mountVisibleCell(k,k-b+1)end e=a._indexTb[a._cells[#a._cells]]
for l=e+1,c do a:_mountVisibleCell(l)end else for m=b,c do a:_mountVisibleCell(m)end end end function _createCell(a,b)
local c=nil if a._createrFunc then if a._createrInstance then c=a._createrFunc(a._createrInstance,b,a._datas[b])else c=a._createrFunc(
b,a._datas[b])end else local d=#a._cellPool if d>0 then c=table.remove(a._cellPool,d)c:setVisible(true)return c end if a._cellFile
==nil then Logger.showFatal("创建的Cell是nil，即没有注册createrFunc，也没有注册cellFile")return nil end c=a._cellFile:new()end if c==nil
then Logger.showFatal("创建的Cell是nil")return nil end local function e(b,c)if a._cellTouchCb then if a._cellTouchCbInstance
then a._cellTouchCb(a._cellTouchCbInstance,b,c)else a._cellTouchCb(b,c)end end if c==TOUCH_EVENT_ENDED then if a._curSelectCellIndex
~=a._indexTb[b]then local d=a:_findCellByIndex(a._curSelectCellIndex)if d then d:cancelSelected()end end a._curSelectCellIndex
=a._indexTb[b]b:setSelected()a:_selectedCb(b.data)end end if a._cellNeedAddTouchEvent then c:setTouchEnabled(true)c:addTouchEventListener(
e)end c:regSelectedCb(function()a:selectedData(c.data,true)end)return c end function _findCellByIndex(a,b)if b==nil then
return nil end for c,d in pairs(a._indexTb)do if d==b then return c end end return nil end function _setCellIndexAndData(
a,b,c,d)d=d or false if b==nil then return end b:setZOrder(c)if d~=true and a._indexTb[b]~=c then return end a._indexTb[
b]=c b:setData(a._datas[c],c)if c==a._curSelectCellIndex then b:setSelected()end b:setPosition(a:_createPosByIndex(c))if
a._notifyResetCellMessage then b:resetCellMessage(a:_createPosByIndex(c))end end function _clearTitleCell(a,b)if b then
b:dispose()if b:getParent()then b:removeFromParentAndCleanup(true)end end end function _pushCell2Pool(a,b)if b==nil then
return end if b.IsListViewTitleCell then a:_clearTitleCell(b)return end table.insert(a._cellPool,b)if a._indexTb[b]==a._curSelectCellIndex
then b:cancelSelected()end b:clearData()a._indexTb[b]=nil b:setVisible(false)b:setPosition(ccp(-2000,-2000))end function
_caleCells(a,b)if b==nil then b=true end for c=#a._cells,1,-1 do a:_pushCell2Pool(a._cells[c])table.remove(a._cells,c)
end if b then a:_refreshCells()end end function _getVisibleRangeBounds(a,b)if not a._listView or not a._cellContainer or(tolua and tolua.isnull and(tolua.isnull(a._listView)or tolua.isnull(a._cellContainer)))then return nil,nil end local okIc,c=pcall(a._listView.getInnerContainer,a._listView)if not okIc or not c or(tolua and tolua.isnull and tolua.isnull(c))then return nil,nil end if a._scorllDir
==SCROLL_DIR_HORIZONTAL then local d=b and math.ceil(-c:getPositionX())or(-c:getPositionX())local e=d+a._listView:getSize().width
+(b and(a._cellExtraLeft or 0)or 0)if b then d=d-(a._cellExtraRight or 0)end return d,e end local f=a._cellContainer:getSize().height
+c:getPositionY()local g=f-a._listView:getSize().height-(b and(a._cellExtraDown or 0)or 0)if b then f=f+(a._cellExtraUp
or 0)end return g,f end function _clampVisibleIndices(a,b,c)local d=#a._datas if b<1 then b=1 end if b>d then b=d end if
c<1 then c=1 end if c>d then c=d end return b,c end function _scanUnfixedVisibleIndices(a,b)local c,d=a:_getVisibleRangeBounds(
false)if c==nil or d==nil then return 0,0 end local e=0 local f=#a._datas local g=0 local h=0 for i,j in ipairs(a._datas)do if g==0 then h=h+b(j)+a._gap end g=g
+1 if g==a._fixNum then g=0 end if h>=c and e==0 then e=i end if h>=d then f=i break end end return a:_clampVisibleIndices(
e,f)end function _caleCanShowIndex(a)local b,c=a:_getVisibleRangeBounds(true)if b==nil or c==nil then return 0,0 end local d=(a._cellWorH or 1)+(a._gap or 0)if d<=0 then return 0,0 end b=math.floor(b/d)
*(a._fixNum or 1)+1 c=math.ceil(c/d)*(a._fixNum or 1)return a:_clampVisibleIndices(b,c)end function _createPosByIndex(a,b)local c,d=0,
0 local e=a._cellContainer:getSize()if a._scorllDir==SCROLL_DIR_HORIZONTAL then c=(math.ceil(b/a._fixNum)-1)*(a._cellWorH
+a._gap)if a._fixNum~=1 then local f=(b-1)%a._fixNum d=e.height-f*(a._fixWorH+a._fixGap)-a._fixWorH end else d=e.height-
math.ceil(b/a._fixNum)*(a._cellWorH+a._gap)+a._gap local g=(b-1)%a._fixNum c=g*(a._fixWorH+a._fixGap)end return ccp(c,d)
end function _applyContainerSize(a,b)local lv=a._listView local okIc,ic=pcall(lv.getInnerContainer,lv)local vs=lv:getSize()local oldScroll=nil if okIc and ic and not(tolua and tolua.isnull and tolua.isnull(ic))then local oi=ic:getSize()if a._scorllDir==SCROLL_DIR_HORIZONTAL then if(vs.width or 0)>0 then oldScroll=math.max(0,-ic:getPositionX())end elseif(vs.height or 0)>0 then local om=math.max(0,(oi.height or 0)-(vs.height or 0))oldScroll=om>0 and math.max(0,math.min(om,om+ic:getPositionY()))or 0 end end a._cellContainer:setSize(b)if tolua.type(lv)=="ListView"then lv:refreshView()
else lv:setInnerContainerSize(b)end if oldScroll~=nil then local okIc2,ic2=pcall(lv.getInnerContainer,lv)if okIc2 and ic2 and not(tolua and tolua.isnull and tolua.isnull(ic2))then local ni=ic2:getSize()if a._scorllDir==SCROLL_DIR_HORIZONTAL then local nm=math.max(0,(ni.width or 0)-(vs.width or 0))ic2:setPositionX(-math.max(0,math.min(oldScroll,nm)))else local nm=math.max(0,(ni.height or 0)-(vs.height or 0))ic2:setPositionY(math.max(0,math.min(oldScroll,nm))-nm)end end end end function _updateContainerSize(a)if a._datas then local b=math.ceil(#a._datas
/a._fixNum)local c=a._listView:getSize()local d=b*a._cellWorH+(b-1)*a._gap if a._scorllDir==SCROLL_DIR_HORIZONTAL then a._realContainerSizeW
=d c=CCSize(math.max(d,c.width),c.height)else a._realContainerSizeH=d c=CCSize(c.width,math.max(d,c.height))end a:_applyContainerSize(
c)elseif a._listView.refreshView then a._listView:refreshView()end end function _clearAll(a)a._stopRefreshCell=true a._datas=nil a._scorllDir=nil if a._cells
then for b=1,#a._cells do a._cells[b]:dispose()end end a._cells=nil if a._cellPool then for c=1,#a._cellPool do a._cellPool[
c]:dispose()end end a._cellPool=nil if a._cellContainer and not(tolua and tolua.isnull and tolua.isnull(a._cellContainer))then a._cellContainer:removeAllChildren()if a._cellContainer:getParent()
then a._cellContainer:removeFromParentAndCleanup(true)end end local lv=a._listView a._listView=nil a._cellContainer=nil if lv and not(tolua and tolua.isnull and tolua.isnull(lv))then if tolua.type(lv)=="ListView"
then lv:removeAllItems()else lv:removeAllNodes()end end a._gap=nil a._cellWorH=nil a._cellFile
=nil a._indexTb=nil a._fixNum=nil a._fixWorH=nil a._fixGap=nil a._curSelectCellIndex=
nil a._stopRefreshCell=false end function _selectedCb(a,b)if a._cellSelectedCb then if a._cellSelectedCbInstance then a._cellSelectedCb(a._cellSelectedCbInstance,
b)else a._cellSelectedCb(b)end end end function dispose(a)if a._hasBoundaries then a:clearBoundaries()end a:_clearAll()a._cellTouchCb
=nil a._cellTouchCbInstance=nil a._cellSelectedCb=nil a._cellSelectedCbInstance=nil a._createrFunc=nil a._createrInstance
=nil a._scorllViewEventCb=nil a._scorllViewEventInstance=nil super.dispose(a)end function picker(a,b)a._delta=a._delta
or 0 a._movingPos=a._movingPos or ccp(0,0)a._pickerSelectIndex=a._pickerSelectIndex or a:getPickerIndex()a:resetData(g.util.tableTopExchangeButton(
a._datas,a._pickerSelectIndex))a:selectedIndex(a._pickerSelectIndex)for c in pairs(a._cells)do a._cells[c]:setTouchEnabled(
false)end function handler(b,c)if 0==c then _movingPos=b:getScrollViewTouchStartPos()_delta=0 elseif 1==c then local d=b:getScrollViewTouchMovePos()
_delta=_delta+(d.y-_movingPos.y)_movingPos.y=d.y if math.abs(_delta)>a._cellWorH then local e=(_delta>0)and 1 or-1
_delta=_delta-e*a._cellWorH a:resetData(g.util.tableTopExchangeButton(a._datas,e))end else _movingPos=ccp(0,0)_delta=0 a:selectedIndex(
a._pickerSelectIndex)end end a._listView:addTouchEventListenerScrollView(handler)end function getPickerIndex(a)if not
next(a._datas)then return 0 end return math.floor((#a._datas+1)/2)end function centeringContents(a)local b=(a._scorllDir
==SCROLL_DIR_HORIZONTAL)local c=b and a._realContainerSizeW or a._realContainerSizeH local d=b and a._listView:getContentSize().width
or a._listView:getContentSize().height if c>=d then a._listView:setTouchEnabled(true)a:setTouchMovedEnabled(true)a:clearBoundaries()
return false end local e=(d-c)/2 if b then a:setBoundariesGap(nil,nil,e)else a:setBoundariesGap(e)end a._listView:setTouchEnabled(
false)a:setTouchMovedEnabled(false)return true end function getTotalLength(a)return(a._scorllDir==SCROLL_DIR_HORIZONTAL)
and a._realContainerSizeW or a._realContainerSizeH end end)_R("ui/PageNavigatorUI",function(...)module(...,seeall(
"lib.Class"),_PS)_preBtn=nil _nextBtn=nil _pageLbl=nil _totalNum=0 _numberGap=0 _curPage=0 _oldPage=0 _enabled=nil
_pageChangeCb=nil function ctor(a,...)super.ctor(a,...)a._preBtn=nil a._nextBtn=nil a._totalNum=1 a._numberGap=1 a._pageLbl
=nil a._curPage=1 a._oldPage=0 a._enabled=true a._pageChangeCb=nil a._formatStr="%d/%d"end function regBaseInfo(a,b,c,d,
e,f)a:regUI(b,c,f)a:regPageInfo(d,e)end function addPageChangeCb(a,b)a._pageChangeCb=b end function regUI(a,b,c,d,e,f)a._isShowBtns
=e or false a._preBtn=b a._nextBtn=c a._pageLbl=d if(a._preBtn~=nil)then local g=function(b,c)if c==2 then a._curPage=a._curPage
-a._numberGap a:_currentPageChange(true)if f then AudioEngine.playEffectByID(f)end end end a._preBtn:addTouchEventListener(
g)end if(a._nextBtn~=nil)then local h=function(b,c)if c==2 then a._curPage=a._curPage+a._numberGap a:_currentPageChange(
true)if f then AudioEngine.playEffectByID(f)end end end a._nextBtn:addTouchEventListener(h)end a:_currentPageChange(
false)end function _currentPageChange(a,b)if a._curPage<=1 then a._curPage=1 elseif a._curPage>=a._totalNum then a._curPage
=a._totalNum end if not a._isShowBtns then a:_setBtns()end a:_setPageLbl()if b then if a._pageChangeCb~=nil then a._pageChangeCb(
a._curPage)end end end function _setPageLbl(a)if a._pageLbl then a._pageLbl:setText(string.format(a._formatStr,a._curPage,
a._totalNum))end end function _setBtns(a)if a._preBtn then if a._curPage==1 then a._preBtn:setBright(false)a._preBtn:setTouchEnabled(
false)else a._preBtn:setBright(true)a._preBtn:setTouchEnabled(true)end end if a._nextBtn then if a._curPage==a._totalNum
then a._nextBtn:setBright(false)a._nextBtn:setTouchEnabled(false)else a._nextBtn:setBright(true)a._nextBtn:setTouchEnabled(
true)end end end function setCurrentPage(a,b,c)a._curPage=b a:_currentPageChange(c and c or false)end function
getCurrentPage(a)return a._curPage end function regPageInfo(a,b,c,d)b=tonumber(b)or 1 if c==nil then c=1 end if d==nil
then d=1 end if b<=1 then b=1 end a._formatStr=" %d/%d "if d==2 then a._formatStr=" %d "end a._totalNum=b a._numberGap=c
a:_currentPageChange(false)end function setEnabled(a,b)if a._enabled==b then return end a._enabled=b end end)_R(
"ui/PriceIcon",function(...)module(...,_SU"BaseUI",_PS)function setBgVisible(a,b)b=b or false if a.frameImg then a.frameImg:setVisible(
b)end end _numLabelRightOffset=10 _B(_M,"_applyActivityBadge",36)function regInfo(a,b,c,d,e,f,h)local i=a:getPriceIconFactory()
a.frameImg=ImageView:create()local j=i:getPriceQualityByTypeAndID(b,0)or 1 a.frameImg:loadTexture(string.format(
"%sframe_%d.png",g.resPathConst.Frame,j))a.frameImg:setAnchorPoint(ccp(0,0))a:addChild(a.frameImg)local k=i:getPriceIconPath(
b,d)local l=ImageView:create()l:loadTexture(k)l:setAnchorPoint(ccp(0,0))a:addChild(l)local m=0 local n=0 m,n=g.priceTypeConst.getIconWidthByType(
d)if d~=g.priceTypeConst.TYPE_6 then if l:getContentSize().width>l:getContentSize().height then l:setScale(m/l:getContentSize().width)
else l:setScale(m/l:getContentSize().height)end a.frameImg:setScale(n/a.frameImg:getContentSize().width)local o=(n-m)/2
l:setPosition(ccp(o,o))else local p=l:getSize()l:setPosition(ccp((m-p.width)/2,(m-p.height)/2))a.frameImg:setScale(n/a.frameImg:getContentSize().width)
end a:_applyActivityBadge(m)local q=nil if e then q=Label:create()q:setFontSize(20)q:setColor(ccc3(0xff,0xff,0xff))q:setAnchorPoint(
CCPoint(1,0))q:setTextHorizontalAlignment(1)if h then q:setText(g.util.dealNumToQianStr(c))else q:setText(g.util.dealNumToWanStr(
c))end if(c<0)then q:setText("")end a:addChild(q)q:setPosition(ccp(n-a._numLabelRightOffset,5))g.util.addLabelStroke(q,
ccc3(0x26,0x17,0x17),1)a.lblIconNum=q end local r=nil if f then r=Label:create()r:setText(i:getPriceNameByTypeAndID(b,0))
r:setAnchorPoint(ccp(0.5,0))r:setFontSize(20)local s=r:getSize().height r:setPosition(ccp(l:getSize().width*l:getScale()
/2,-3))r:setColor(ccc3(g.qualityColourConst.getColourByQualityId(j)))a:addChild(r)g.util.addLabelStrokeHex(r,"000000")l:setPosition(
ccp(0,s-1))if q then q:setPositionY(s+5)end a.frameImg:setPosition(ccp(0,s-1))a:setSize(CCSize(l:getSize().width*l:getScale(),
l:getSize().height*l:getScale()+l:getPositionY()))else a:setSize(CCSize(l:getSize().width*l:getScale(),l:getSize().height
*l:getScale()))end end function setNumFontSize(a,b)a.lblIconNum:setFontSize(b)end _B(_M,"createInstance",239,"dispose",
224)end)_R("ui/PriceIconFactory",function()return function(...)module(...,seeall("lib.Class"),package.seeall)
BaseItemIcon=require("game.struct.itemIcon.BaseItemIcon")TwinsBattleItemIcon=require(
"game.struct.itemIcon.TwinsBattleItemIcon")TwinsBattleItemWithNameIcon=require(
"game.struct.itemIcon.TwinsBattleItemWithNameIcon")BaseItemWithNameIcon=require(
"game.struct.itemIcon.BaseItemWithNameIcon")FragmentItemWithNameIcon=require(
"game.struct.itemIcon.FragmentItemWithNameIcon")FragmentItemIcon=require("game.struct.itemIcon.FragmentItemIcon")
TemplateItem=require("game.struct.item.TemplateItem")BaseHeroIcon=require("game.struct.heroIcon.BaseHeroWithNameIcon")
BaseMonsterIcon=require("game.struct.monsterIcon.BaseMonsterWithNameIcon")PriceIcon=require("ui.PriceIcon")
SpiritItemWithNameIcon=require("game.struct.itemIcon.SpiritItemWithNameIcon")SoulSkillItemIcon=require(
"game.struct.itemIcon.SoulSkillItemIcon")SoulSkillItemWithNameIcon=require(
"game.struct.itemIcon.SoulSkillItemWithNameIcon")SpiritItemIcon=require("game.struct.itemIcon.SpiritItemIcon")
FashionIcon=require("game.struct.fashionIcon.FashionIcon")HeroDressIcon=require("game.struct.fashionIcon.HeroDressIcon")
HeadFrameNode=require("game.modules.headFrame.item.HeadFrameNode")HeroLegendIcon=require(
"game.struct.itemIcon.HeroLegendIcon")HeroLegendFragmentIcon=require("game.struct.itemIcon.HeroLegendFragmentIcon")
HeroLegendIconWithNameIcon=require("game.struct.itemIcon.HeroLegendIconWithNameIcon")HeroLegendFragmentWithNameIcon=
require("game.struct.itemIcon.HeroLegendFragmentWithNameIcon")BabelTowerItemIcon=require(
"game.modules.babelTower.item.BabelTowerItemIcon")BabelTowerItemWithNameIcon=require(
"game.modules.babelTower.item.BabelTowerItemWithNameIcon")HeroTitleIcon=require("game.struct.icon.HeroTitleIcon")_isTM=
false _ins=nil local function _dbMgr(self)return(self._isTM and g.databaseManager_TM)or g.databaseManager end local
function _mainData(self)return(self._isTM and g.mainData_TM)or g.mainData end local function _fullTipsMgr(self)return(
self._isTM and g.fullScreenTipsManager_TM)or g.fullScreenTipsManager end local function _floatTipsMgr(self)return(self._isTM
and g.floatTipsManager_TM)or g.floatTipsManager end local function _itemFactory(self)return(self._isTM and g.itemFactory_TM)
or g.itemFactory end _M=getfenv(1)function ins(self)local cls=(type(self)=="table"and self)or _M if not rawget(cls,
"_ins")then rawset(cls,"_ins",cls:new())end return rawget(cls,"_ins")end function createIconByTable(self,tb,iconType,
isShowNumLbl,tipsType,isShowNameLbl,isShowInfoTips,isNotOpenOtherModule,clickBeginEffectId,clickEndCb,isOpenflag,
dealNumToQian)if tb==nil then return nil end return self:createIconById(tb[1],tb[2],tb[3],iconType,isShowNumLbl,tipsType,
isShowNameLbl,isShowInfoTips,isNotOpenOtherModule,clickBeginEffectId,clickEndCb,isOpenflag,dealNumToQian)end local
function _wrapNamedIcon(builder)return function(rewardType,id,num,iconType,isShowNumLbl,tipsType,isShowNameLbl,
isShowInfoTips,isNotOpenOtherModule,clickBeginEffectId,clickEndCb,isOpenflag)local icon=builder(id,num,iconType,
isShowNumLbl,tipsType,isShowInfoTips,isShowNameLbl,isNotOpenOtherModule,clickBeginEffectId,clickEndCb,isOpenflag)if
isShowNameLbl then icon:showName(isShowNameLbl)end return icon end end function createIconById(self,rewardType,id,num,
iconType,isShowNumLbl,tipsType,isShowNameLbl,isShowInfoTips,isNotOpenOtherModule,clickBeginEffectId,clickEndCb,
isOpenflag,dealNumToQian)if rewardType==nil or id==nil then return nil end num=num or 1 iconType=iconType or g.priceTypeConst.TYPE_1
isShowNumLbl=isShowNumLbl or false tipsType=tipsType or g.priceTypeConst.TIPS_TYPE_NONE isShowInfoTips=isShowInfoTips or
false clickBeginEffectId=clickBeginEffectId or g.soundConst.SOUND_CHAT_SEND_BTN if not self._createIconByIdFuncMap then
local pt=g.priceTypeConst local funcItem=function(_,iId,iNum,iType,showNum,tType,showName,showInfo,notOpen,snd,endCb,
openFlag)return self:_createItem(iId,iNum,iType,showNum,tType,showInfo,showName,notOpen,snd,endCb,openFlag)end local m={[
pt.ITEM]=funcItem,[pt.ITEM_11]=funcItem,[pt.HERO]=_wrapNamedIcon(function(iId,_,iType,_,tType,showInfo,_,notOpen,snd,
endCb)return self:_createHero(iId,tType,iType,showInfo,notOpen,snd,endCb)end),[pt.MONSTER]=_wrapNamedIcon(function(iId,_,
iType,_,tType,_,_,_,snd,endCb)return self:_createMonster(iId,tType,iType,snd,endCb)end),[pt.MONSTER_TMP]=_wrapNamedIcon(
function(iId,_,iType,_,tType,_,_,_,snd,endCb)return self:_createMonsterTmp(iId,tType,iType,snd,endCb)end),[pt.FASHION]=
_wrapNamedIcon(function(iId,iNum,iType,_,tType,_,_,_,snd,endCb)return self:_createFashionIcon(iId,iNum,tType,iType,snd,
endCb)end),[pt.HEAD_FRAME]=_wrapNamedIcon(function(iId,_,iType)return self:_createHeadFrame(iId,iType)end),[pt.ITWM_HEAD_FRAME]
=_wrapNamedIcon(function(iId,_,iType)return self:_createItemHeadFrame(iId,iType)end),[pt.HERO_DRESS]=_wrapNamedIcon(
function(iId,iNum,iType,_,tType,_,_,_,snd,endCb)return self:createHeroDressIcon(iId,iNum,tType,iType,snd,endCb)end),[pt.HERO_TITLE]
=_wrapNamedIcon(function(iId,iNum,iType,_,tType,_,_,_,snd,endCb)return self:createHeroTitleIcon(iId,iNum,tType,iType,snd,
endCb)end),[pt.TWINS_BATTLE_ITEM]=function(_,iId,iNum,iType,showNum,tType,showName,showInfo,notOpen,snd,endCb,openFlag)
return self:createTwinsBattleItemIcon(iId,iNum,iType,showNum,tType,showInfo,showName,notOpen,snd,endCb,openFlag)end,[pt.BABEL_TOWER_ITEM]
=function(_,iId,iNum,iType,showNum,tType,showName,showInfo,notOpen,snd,endCb)return self:createBabelTowerItemIcon(iId,
iNum,iType,showNum,tType,showInfo,showName,notOpen,snd,endCb)end,}m[pt.SKIN]=function(_,iId,iNum,iType,showNum,tType,showName,_,_,snd,endCb)local icon=self:createHeroSkinIcon(iId,iNum,tType,iType,snd,endCb)if showName then icon:showName(showName)end if showNum and icon.showNum then icon:showNum(showNum,iNum)end return icon end self._createIconByIdFuncMap
=m end local func=self._createIconByIdFuncMap[rewardType]if func then return func(rewardType,id,num,iconType,
isShowNumLbl,tipsType,isShowNameLbl,isShowInfoTips,isNotOpenOtherModule,clickBeginEffectId,clickEndCb,isOpenflag)end
return self:_createPriceIcon(rewardType,num,iconType,isShowNumLbl,tipsType,isShowNameLbl,clickBeginEffectId,clickEndCb,
dealNumToQian)end local function _regItemClickTip(self,icon,payload,tipsType,clickBeginEffectId,clickEndCb,isOpenflag)if
tipsType==g.priceTypeConst.TIPS_TYPE_CLICK then local fullTips=_fullTipsMgr(self)fullTips:regNode(icon,fullTips.ITEM_TYPE,
payload,clickBeginEffectId,clickEndCb,isOpenflag)end end function createHeroSkinIcon(self,id,num,tipsType,iconType,
clickBeginEffectId,clickEndCb)local icon=self.HeroDressIcon:new()icon:setData(id,self:_getCommonItemIconType(iconType),
num)_regItemClickTip(self,icon,{heroSkinId=id},tipsType,clickBeginEffectId,clickEndCb)return icon end function
createHeroDressIcon(self,id,num,tipsType,iconType,clickBeginEffectId,clickEndCb)local icon=self.HeroDressIcon:new()icon:setData(
id,self:_getCommonItemIconType(iconType))_regItemClickTip(self,icon,{heroDressId=id},tipsType,clickBeginEffectId,
clickEndCb)return icon end function createTwinsBattleItemIcon(self,id,num,iconType,isShowNumLbl,tipsType,isShowInfoTips,
isShowNameLbl,isNotOpenOtherModule,clickBeginEffectId,clickEndCb,isOpenflag)local item=self.TemplateItem:new()item:initData(
id,num)local Class=isShowNameLbl and self.TwinsBattleItemWithNameIcon or self.BaseItemIcon local itemIcon=Class:new()
itemIcon:setItemInfo(item,self:_getCommonItemIconType(iconType))if itemIcon.lblIconNum then itemIcon.lblIconNum:setVisible(
isShowNumLbl)end _regItemClickTip(self,itemIcon,{twinsBattleItem=item,isShowInfoTips=isShowInfoTips,isNotOpenOtherModule
=isNotOpenOtherModule},tipsType,clickBeginEffectId,clickEndCb,isOpenflag)return itemIcon end function
createHeroTitleIcon(self,id,num,tipsType,iconType,clickBeginEffectId,clickEndCb)local icon=self.HeroTitleIcon:new()icon:setData(
id,self:_getCommonItemIconType(iconType))_regItemClickTip(self,icon,{heroTitleId=id},tipsType,clickBeginEffectId,
clickEndCb)return icon end function createBabelTowerItemIcon(self,id,num,iconType,isShowNumLbl,tipsType,isShowInfoTips,
isShowNameLbl,isNotOpenOtherModule,clickBeginEffectId,clickEndCb)local Class=isShowNameLbl and self.BabelTowerItemWithNameIcon
or self.BabelTowerItemIcon local icon=Class:new()icon:setTemplateId(id,num,self:_getCommonItemIconType(iconType))
_regItemClickTip(self,icon,{babelTowerItemId=id},tipsType,clickBeginEffectId,clickEndCb,isOpenflag)return icon end
function _createPriceIcon(self,rewardType,num,iconType,isShowNumLbl,tipsType,isShowNameLbl,clickBeginEffectId,clickEndCb,
dealNumToQian)local priceIcon=self.PriceIcon:new()num=self:getIconNumByType(rewardType,num)priceIcon:regInfo(rewardType,
num,iconType,isShowNumLbl,isShowNameLbl,dealNumToQian)if rewardType==g.priceTypeConst.EXP or rewardType==g.priceTypeConst.HEAD_FRAME
then return priceIcon end if tipsType==g.priceTypeConst.TIPS_TYPE_FLOAT and not isShowNameLbl then _floatTipsMgr(self):regNode(
priceIcon,g.floatTipsTypeConst.NORMAL_TYPE,{label=self:getPriceNameByTypeAndID(rewardType,0)},clickBeginEffectId)elseif
tipsType==g.priceTypeConst.TIPS_TYPE_CLICK then local fullTips=_fullTipsMgr(self)fullTips:regNode(priceIcon,fullTips.NORMAL_TYPE,{
rewardType=rewardType,num=num},clickBeginEffectId,clickEndCb)end return priceIcon end function getIconNumByType(self,
type,num)if type==g.priceTypeConst.COPPER_LEVEL or type==g.priceTypeConst.PRESTIGE_LEVEL then return num*_mainData(self).userdata.level
end return num end function getPriceIconPath(self,rewardType,iconType)local name=self:_getIconNameById(rewardType)if
name==nil then name=self:_getIconNameById(g.priceTypeConst.GOLD)or"gold"end if iconType and iconType~=g.priceTypeConst.TYPE_6
then return string.format("gameImage/priceIcon/%s.png",name)end return string.format("gameImage/priceIcon/%s_%d.png",
name,g.priceTypeConst.TYPE_6)end local FRAGMENT_ITEM_CONST_KEYS={"ITEM_TYPE_FRAGMENT","ITEM_TYPE_HEROFRAGMENT",
"ITEM_TYPE_TREASUREFRAGMENT","ITEM_TYPE_AWAKE_FRAGMENT","ITEM_TYPE_PET_FRAGMENT","ITEM_TYPE_GOD_FRAGMENT",
"ITEM_TYPE_GOD_ANIMAL_FRAGMENT","ITEM_TYPE_BROCHURE_FRAGMENT","ITEM_TYPE_HALIDOM_FRAGMENT","ITEM_TYPE_BINGFU_FRAGMENT",
"ITEM_TYPE_STATUE_FRAGMENT","ITEM_TYPE_BINGSHU_FRAGMENT","ITEM_TYPE_JOB_SKILL_FRAGMENT","ITEM_TYPE_YANWU_FRAGMENT",
"ITEM_TYPE_COUNSELLOR_FRAGMENT","ITEM_TYPE_COUNSELLOR_ARM_FRAGMENT","ITEM_TYPE_PLOY_FRAGMENT",
"ITEM_TYPE_GREAT_SEAL_FRAGMENT",}local function _isFragmentItemType(self,itemType)local ic=g.itemConsts for _,k in
ipairs(FRAGMENT_ITEM_CONST_KEYS)do if itemType==ic[k]then return true end end return(not self._isTM)and(itemType==ic.ITEM_TYPE_TOP_ANIMAL_FRAGMENT)
end function _createItem(self,id,num,iconType,isShowNumLbl,tipsType,isShowInfoTips,isShowNameLbl,isNotOpenOtherModule,
clickBeginEffectId,clickEndCb,isOpenflag)local item=self.TemplateItem:new()item:initData(id,num)iconType=self:_getCommonItemIconType(
iconType)local ic=g.itemConsts local t=item.tempItemType local Class if _isFragmentItemType(self,t)then Class=
isShowNameLbl and self.FragmentItemWithNameIcon or self.FragmentItemIcon elseif t==ic.ITEM_TYPE_SPIRIT then Class=
isShowNameLbl and self.SpiritItemWithNameIcon or self.SpiritItemIcon elseif t==ic.ITEM_TYPE_HERO_LEGEND then Class=
isShowNameLbl and self.HeroLegendIconWithNameIcon or self.HeroLegendIcon elseif t==ic.ITEM_TYPE_HERO_LEGEND_FRAGMENT
then Class=isShowNameLbl and self.HeroLegendFragmentWithNameIcon or self.HeroLegendFragmentIcon elseif t==ic.ITEM_TYPE_SOUL_SKILL
then Class=isShowNameLbl and self.SoulSkillItemWithNameIcon or self.SoulSkillItemIcon else Class=isShowNameLbl and self.BaseItemWithNameIcon
or self.BaseItemIcon end local itemIcon=Class:new()itemIcon:setItemInfo(item,iconType)if itemIcon.lblIconNum then
itemIcon.lblIconNum:setVisible(isShowNumLbl)end if tipsType==g.priceTypeConst.TIPS_TYPE_CLICK then local fullTips=
_fullTipsMgr(self)fullTips:regNode(itemIcon,fullTips.ITEM_TYPE,{item=item,isShowInfoTips=isShowInfoTips,
isNotOpenOtherModule=isNotOpenOtherModule},clickBeginEffectId,clickEndCb,isOpenflag)elseif tipsType==g.priceTypeConst.TIPS_TYPE_FLOAT
then _floatTipsMgr(self):regNode(itemIcon,g.floatTipsTypeConst.ITEM_TYPE,{item=item,isShowInfoTips=isShowInfoTips},
clickBeginEffectId)end return itemIcon end function _createHero(self,id,tipsType,iconType,isShowInfoTips,
isNotOpenOtherModule,clickBeginEffectId,clickEndCb)local heroIcon=self.BaseHeroIcon:new()heroIcon:setHtid(id,self:_getCommonItemIconType(
iconType))if tipsType==g.priceTypeConst.TIPS_TYPE_CLICK then local fullTips=_fullTipsMgr(self)fullTips:regNode(heroIcon,
fullTips.HERO_TYPE,{hid=id,isShowInfoTips=isShowInfoTips,isNotOpenOtherModule=isNotOpenOtherModule},clickBeginEffectId,
clickEndCb)elseif tipsType==g.priceTypeConst.TIPS_TYPE_FLOAT then _floatTipsMgr(self):regNode(heroIcon,g.floatTipsTypeConst.HERO_TYPE,{
hid=id,isShowInfoTips=isShowInfoTips},clickBeginEffectId)end return heroIcon end function _createFashionIcon(self,id,num,
tipsType,iconType,clickBeginEffectId,clickEndCb)local fashionIcon=self.FashionIcon:new()fashionIcon:setData(id,self:_getCommonItemIconType(
iconType))_regItemClickTip(self,fashionIcon,{fashionId=id,num=num},tipsType,clickBeginEffectId,clickEndCb)return
fashionIcon end function _createHeadFrame(self,id,iconType)local node=self.HeadFrameNode:new()node:setData(id,iconType)
return node end function _createItemHeadFrame(self,id,iconType)local node=self.HeadFrameNode:new()node:setData(id,
iconType,true)return node end function _getCommonItemIconType(self,iconType)if not self._commonItemIconTypeMap then
local pt,sz=g.priceTypeConst,g.itemIconSizeTypeConst self._commonItemIconTypeMap={[pt.TYPE_1]=sz.ITEM_ICON_TYPE_50,[pt.TYPE_2]
=sz.ITEM_ICON_TYPE_60,[pt.TYPE_3]=sz.ITEM_ICON_TYPE_70,[pt.TYPE_4]=sz.ITEM_ICON_TYPE_80,[pt.TYPE_6]=sz.SMALL_ICON,[pt.TYPE_7]
=sz.ITEM_ICON_TYPE_90,[pt.TYPE_8]=sz.ITEM_ICON_SPIRIT_TYPE_120,[pt.TYPE_9]=sz.ITEM_ICON_SPIRIT_TYPE_110,}end return self._commonItemIconTypeMap[
iconType]or g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100 end local function _createMonsterCore(self,id,isTmp,tipsType,
iconType,clickBeginEffectId,clickEndCb)local monsterIcon=self.BaseMonsterIcon:new()local sz=self:_getCommonItemIconType(
iconType)if isTmp then monsterIcon:setTmpTid(id,sz)else monsterIcon:setTid(id,sz)end if tipsType==g.priceTypeConst.TIPS_TYPE_CLICK
then local fullTips=_fullTipsMgr(self)fullTips:regNode(monsterIcon,fullTips.MONSTER_TYPE,{id=id},clickBeginEffectId,
clickEndCb)elseif tipsType==g.priceTypeConst.TIPS_TYPE_FLOAT then _floatTipsMgr(self):regNode(monsterIcon,g.floatTipsTypeConst.MONSTER_TYPE,{
id=id},clickBeginEffectId)end return monsterIcon end function _createMonster(self,id,tipsType,iconType,
clickBeginEffectId,clickEndCb)return _createMonsterCore(self,id,false,tipsType,iconType,clickBeginEffectId,clickEndCb)
end function _createMonsterTmp(self,id,tipsType,iconType,clickBeginEffectId,clickEndCb)return _createMonsterCore(self,id,
true,tipsType,iconType,clickBeginEffectId,clickEndCb)end local ICON_NAME_PAIRS={"COPPER","coppericon","COPPER_LEVEL",
"coppericon","GOLD","goldicon","GOLD_BIND","rmbicon","ACTION","executionicon","ARENA_COIN","arenacoinicon","STONE",
"stoneicon","DESTINY_STAR","destinystaricon","TOWER_COIN","towercoinicon","EXECUTION","execution","HERO_SOUL",
"herosoulicon","PRESTIGE","arenacoinicon","PRESTIGE_LEVEL","arenacoinicon","TRADE_COIN","tradecoinicon","AWAKEARM_COIN",
"awakearmicon","GUILD_CONTRIBUTION","guildcontributionicon","ENERGY","energy","WORLDBOSS","worldboss","FC","zhandouli",
"REBEL_COIN","rebelcoin","VIP_EXP","vipexpicon","RECHARGE_ACCUM","rechargeAccum","ACHIEVEMENT","achievement","INTEGRAL",
"integral","EXP","exp","FAME","renown","PET_COIN","pet","TEAM_COIN","teamcoin","CROSS_COIN","rongyao","LORDWAR_COIN",
"lordwarcoin","GODARM_COIN","shenbingjingshi","GODANIMAL_COIN","godAnimalcoin","STAR_SOUL_COIN","xinghunshi","GRAIN",
"liangcao","HERO_LEGEND_COIN","zhujian","LEGEND_BOOK_COIN","xunshubi","LUCKY_COIN","dahuanlebi","HAPPY_LOTTERY_COIN",
"dachoujiangquan","GOLDEN_CUP","dajinzhan","COPPER_COIN","dayinzun","POTTERY_COIN","datongbei","BROCHURE_COIN",
"jinnanglingjing","BROCHURE_SCORE","integral","BROCHURE_STAR","destinystaricon","BROCHURE_POINT","jicedian",
"HUNT_DEER_COIN","weiming","SUPER_CHECK_IN_SCORE","active","BINGFU_COIN","jianghun","TK_CEREMONY_EXP","sanguojingyan",
"SPIRIT_COIN","spiritexp","DARK_GOLD_COIN","anjin","SAVE_GOLD_COIN","daijin","SAVE_GOLD_TICKET","duihuanquan",
"CLASSICWAR_COIN","zhanji","CLASSICWAR_POINT","zhanji","BINGSHU_YANBINGYU","yanbingyu","DEVIL_COIN","devil_coin",
"SOARING_COIN","soaring_coin","GOD_ANIMAL_EXPLORE_COIN","godanimal_tanxianbi","NATIONALWAR_COIN","nationalwar_coin",
"UNIFY_WORLD_COIN","unifyworld_coin","FIRST_RIDE_COIN","firstride_coin","SKINCOIN_PURPLE","skincoin_purple",
"SKINCOIN_ORANGE","skincoin_orange","SKINCOIN_RED","skincoin_red","SKINCOIN_GOLD","skincoin_gold","SKINCOIN_DARKGOLD",
"skincoin_darkgold","WEELY_COIN","weekly_gold","MONTHLY_COIN","monthly_gold","BINGO_STAR","star1","BINGO_DOUBLESTAR",
"star2","RARE_TREASURE_COIN","mibaobi_coin","KING_CONTEND_SCORE","csrank","QUSHUIYAN_SCORE","qushuiyan_score",
"CROSS_GUILD_COIN","zhangongling_coin","VOUCHER_COIN","zhigouquan","HUNSHIXILIAN_COIN","xilianjifen","BEAUTY_COIN",
"beauty_coin","CLEANBATTLE_COIN","cleanbattle_coin","CROSSTECH_COIN","rongyaoxunzhang","SECRETPASS_SCORE","mizhaojifen",
"EIGHT_YEARS_SCORE","zhanlingjifen","LUCKY_EGG_TICKET","choujiangquan","EIGHT_YEARS_TICKET","tejiangquan",
"EIGHT_YEARS_EXCHANGE","duihuanquan","TIME_MACHINE_VOUCHER_COIN","shiguangbi",}function _getIconNameById(self,id)if self._iconNameTb
then return self._iconNameTb[id]end local nameTb={}local pt=g.priceTypeConst for i=1,#ICON_NAME_PAIRS,2 do local k=pt[
ICON_NAME_PAIRS[i]]if k~=nil then nameTb[k]=ICON_NAME_PAIRS[i+1]end end self:_populateExtraIconNames(nameTb)self._iconNameTb
=nameTb return nameTb[id]end function _populateExtraIconNames(self,nameTb)local pt=g.priceTypeConst nameTb[pt.NINE_LUCKY_EGG_TICKET]
="niudanbi"nameTb[pt.NINE_YEARS_COIN1]="qingdianbi"nameTb[pt.NINE_YEARS_COIN2]="qingdianquan"nameTb[pt.NINE_EDICT_COIN]=
"qingdianzhanling"nameTb[pt.NINE_CAKE_COIN]="cakejifen"nameTb[pt.IRON_GOLD_COIN]="xuanjinfu"end function
formatHeroDressName(self,dressId,baseName)if type(baseName)~="string"or baseName==""or not dressId then return baseName or""end local cache=self._dressOwnerCache if cache==nil then cache={}local function scan(hr)if not(hr and hr.getAllIds)then return end for _,hid in ipairs(hr:getAllIds())do local row=hr:getRowById(hid)if row and not row.isProtagonist and hid~=1 and hid~=2 and row.name and row.name~=""then if type(row.dress_id)=="table"then for _,did in ipairs(row.dress_id)do if not cache[did]then cache[did]=row.name end end end if type(row.heroStory_dress_id)=="table"then for _,did in ipairs(row.heroStory_dress_id)do if not cache[did]then cache[did]=row.name end end end if type(row.heroSkin_dress_id)=="table"then for _,sid in ipairs(row.heroSkin_dress_id)do if not cache[sid]then cache[sid]=row.name end end end end end end local dbMgr=_dbMgr(self)scan(dbMgr and dbMgr.heroReader)if dbMgr~=g.databaseManager and g and g.databaseManager then scan(g.databaseManager.heroReader)end self._dressOwnerCache=cache end local owner=cache[tonumber(dressId)or dressId]if owner and owner~=""and not string.find(baseName,owner,1,true)then return baseName.." ("..owner..")"end return baseName end function getPriceDesByType(self,type)return _dbMgr(self).priceIconReader:getDes(type)end function getPriceNameByTypeAndID(self,type,id)local dbMgr=_dbMgr(self)local pt=g.priceTypeConst if type==pt.ITEM then local item=self.TemplateItem:new()item:initData(id,1)return item.dbItem and item.dbItem.name or""elseif type==pt.HERO then local r=dbMgr.heroReader:getRowById(id)return r and r["name"]or""elseif type==pt.FASHION then local r=dbMgr.fashionReader:getRowById(id)return r and r["name"]or""elseif type==pt.HERO_DRESS or type==pt.SKIN then local r=dbMgr.heroDressReader:getRowById(id)return r and self:formatHeroDressName(id,r["name"])or""elseif type==pt.HERO_TITLE then local r=dbMgr.heroTitleReader:getRowById(id)return r and r["name"]or""elseif type==pt.PLAYER_TITLE then local r=dbMgr.playerTitleReader:getRowById(id)return r and r["name"]or""elseif type==pt.ITWM_HEAD_FRAME then local r=g.databaseManager.headFrameReader:getRowById(id)return r and r["avatar_box_name"]or""end return dbMgr.priceIconReader:getName(type)or lang("translate_799")end function getPriceQualityByTypeAndID(self,type,id)local dbMgr=_dbMgr(self)local pt=g.priceTypeConst if type==pt.ITEM then local item=self.TemplateItem:new()item:initData(id,1)return item.dbItem and item.dbItem.quality or 1 elseif type==pt.HERO then local r=dbMgr.heroReader:getRowById(id)return r and r.init_quality or 1 elseif type==pt.FASHION then local r=dbMgr.fashionReader:getRowById(id)return r and r.quality or 1 elseif type==pt.HERO_DRESS or type==pt.SKIN then local r=dbMgr.heroDressReader:getRowById(id)return r and r.quality or 1 elseif type==pt.HERO_TITLE then local r=dbMgr.heroTitleReader:getRowById(id)return r and r.quality or 1 elseif type==pt.PLAYER_TITLE then local r=dbMgr.playerTitleReader:getRowById(id)return r and r.quality or 1 elseif type==pt.ITWM_HEAD_FRAME then local r=g.databaseManager.headFrameReader:getRowById(id)return r and r.avatar_box_quality or 1 elseif type==pt.FC then return 1 end return dbMgr.priceIconReader:getQualityById(type)or 1 end function
getNameByTable(self,tb)if not tb then return""end return self:getPriceNameByTypeAndID(tb[1],tb[2])end function
getNumByTable(self,tb)if not tb then return 0 end return self:getIconNumByType(tb[1],tb[3])end local
USERDATA_GETTER_PAIRS={"ARENA_COIN","getArenaCoin","HERO_SOUL","getHeroSoul","TOWER_COIN","getTowerCoin","GOLD",
"getGoldRecharge","COPPER","getCopper","WORLDBOSS","getBossCoin","EXECUTION","getExecution","ENERGY","getEnergy",
"AWAKEARM_COIN","getAwakeArmCoin","REBEL_COIN","getRebelCoin","VIP_EXP","getVipExp","FAME","getFame","PET_COIN",
"getPetCoin","TEAM_COIN","getWroldTeamCoin","CROSS_COIN","getCrossBattleCoin","LORDWAR_COIN","getLordwarCoin",
"GODARM_COIN","getGodArmCoin","GODANIMAL_COIN","getGodAnimalCoin","STAR_SOUL_COIN","getStarSoulCoin","GRAIN","getGrain",
"HERO_LEGEND_COIN","getHeroLegendCoin","LEGEND_BOOK_COIN","getLegendBookCoin","HUNT_DEER_COIN","getHuntDeerCoin",
"BINGFU_COIN","getBingFuCoin","DEVIL_COIN","getDevilCoin","SOARING_COIN","getSoaringCoin","SKINCOIN_PURPLE",
"getSkincoin_purplen","SKINCOIN_ORANGE","getSkincoin_orange","SKINCOIN_RED","getSkincoin_red","SKINCOIN_GOLD",
"getSkincoin_gold","SKINCOIN_DARKGOLD","getSkincoin_darkgold","HUNSHIXILIAN_COIN","getHunshixilian_coin",
"EIGHT_YEARS_SCORE","getActivity_8years_score","EIGHT_YEARS_EXCHANGE","getActivity_8years_exchange",}function
getValueByType(self,type)local mainData=_mainData(self)local pt=g.priceTypeConst if not self._userdataGetterMap then
local map={}for i=1,#USERDATA_GETTER_PAIRS,2 do local k=pt[USERDATA_GETTER_PAIRS[i]]if k~=nil then map[k]=
USERDATA_GETTER_PAIRS[i+1]end end self._userdataGetterMap=map end local udMethod=self._userdataGetterMap[type]if
udMethod then return mainData.userdata[udMethod](mainData.userdata)elseif type==pt.GUILD_CONTRIBUTION then return
mainData.legionData:getGuildContribute()elseif type==pt.RECHARGE_ACCUM then return mainData.userdata.gold_recharge_accum_all
elseif type==pt.SUPER_CHECK_IN_SCORE then return mainData.dayTaskData:getSuperCheckInScore()elseif type==pt.BINGO_STAR
then return mainData.actBingoData:getStarNum()elseif type==pt.BINGO_DOUBLESTAR then return mainData.actBingoData:getDoubleStarNum()
elseif not self._isTM then if type==pt.NINE_LUCKY_EGG_TICKET then return mainData.actNineYearsData.lucky_ticket elseif
type==pt.NINE_YEARS_COIN1 then return mainData.actNineYearsData.year_coin elseif type==pt.NINE_YEARS_COIN2 then return
mainData.actNineYearsData.year_ticket elseif type==pt.NINE_EDICT_COIN then return mainData.actNineYearsData.edict_score
elseif type==pt.NINE_CAKE_COIN then return mainData.actNineYearsData.personal_score elseif type==pt.IRON_GOLD_COIN then
return mainData.userdata:getIronGoldCoin()end end Logger.showFatal("没当前资源返回"..type)end function createIconById_revert(
self,rewardType,id,num,iconType,isShowNumLbl,tipsType,isShowNameLbl,isShowInfoTips,isNotOpenOtherModule,
clickBeginEffectId,clickEndCb)local sizeType=iconType if rewardType==g.priceTypeConst.ITEM and _itemFactory(self):getItemTypeByTid(
id)==g.itemConsts.ITEM_TYPE_SPIRIT then if iconType==g.priceTypeConst.TYPE_4 then sizeType=g.priceTypeConst.TYPE_5
elseif iconType==g.priceTypeConst.TYPE_5 then sizeType=g.priceTypeConst.TYPE_8 end end local temp=self:createIconById(
rewardType,id,num,sizeType,isShowNumLbl,tipsType,isShowNameLbl,isShowInfoTips,isNotOpenOtherModule,clickBeginEffectId,
clickEndCb)if iconType==g.priceTypeConst.TYPE_4 and temp.setIconOffsetPosY then temp:setIconOffsetPosY(10)end return
temp end function createIconByTable_revert(self,tb,iconType,isShowNumLbl,tipsType,isShowNameLbl,isShowInfoTips,
isNotOpenOtherModule,clickBeginEffectId,clickEndCb)if tb==nil then return nil end return self:createIconById_revert(tb[1],
tb[2],tb[3],iconType,isShowNumLbl,tipsType,isShowNameLbl,isShowInfoTips,isNotOpenOtherModule,clickBeginEffectId,
clickEndCb)end end end,true)_R("ui/QuickOpenBoxBuyPanel",function(...)module(...,_SU"BasePanel",_PS)function ctor(a,b,c)
super.ctor(a)if type(c)~="table"or c["totle_num"]==nil then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=
true end return end a._cost_arr=c["cost_arr"]a._sure_back=c["sureCb"]a._use_buy_num=tonumber(c["use_buy_num"])or 0 a._totle_num
=tonumber(c["totle_num"])or 0 a._can_buy_num=a._totle_num-a._use_buy_num a._title=c["title"]a._content=c["content"]a._content_limit
=c["num_str"]a:initLayout()a:updateBuyNum(1)a:setOutSideClose(true)end function initLayout(a)a._panel=g.baseJsonUI:new(
"UI_brochureCopy_buy")a:addWidget(a._panel)a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_title=a._panel:getUIByName("Label_title")a._lb_num=a._panel:getUIByName("Label_num")a._lb_cost=a._panel:getUIByName(
"Label_cost")a._lb_content=a._panel:getUIByName("Label_content1")a._lb_content2=a._panel:getUIByName("Label_content2")a._bt_confirm
=a._panel:getUIByName("Button_confirm")a._bt_cancel=a._panel:getUIByName("Button_cancel")a._lb_title:setText(a._title or
lang("friend_20"))a._lb_content2:setText(string.format(a._content_limit or lang("world_team_15"),a._can_buy_num))a._lb_content:setText(
a._content or lang("translate_1336"))a._bt_confirm:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a._bt_cancel:enableTitleStroke(
ccc3(0x82,0x24,0x0f),1,true)end function updateBuyNum(a,b)a._buy_num=b if a._buy_num>a._can_buy_num then a._buy_num=a._can_buy_num
end if a._buy_num<0 then a._buy_num=0 end local c=0 local d=a._use_buy_num+1 local e=d+a._buy_num-1 for f=d,e do c=c+a:getCostBuyTimes(
f)end a._all_cost=c local h=g.mainData.userdata:getGoldRecharge()if a._all_cost>h then a._lb_cost:setColor(ccc3(0xff,
0x1e,0x1e))else a._lb_cost:setColor(ccc3(0xff,0xf8,0xd0))end a._lb_num:setText(a._buy_num)a._lb_cost:setText(a._all_cost)
end function getCostBuyTimes(a,b)local c=a._cost_arr for d,e in ipairs(c)do if b<=e[1]then return e[2]end end end
function onButtonConfirm(a)if a._buy_num>0 then if a._sure_back then a._sure_back(a._buy_num,a._all_cost)end if a and
not tolua.isnull(a)then a:close()end end end _B(_M,"onButtonChangeNum",1250,"onButtonCancel",143)function
createEventTable(a)local b={}b["Button_confirm"]=function()a:onButtonConfirm()end b["Button_cancel"]=function()a:onButtonCancel()
end b["Button_reduce"]=function()a:onButtonChangeNum(-1)end b["Button_add"]=function()a:onButtonChangeNum(1)end b[
"Button_add_ten"]=function()a:onButtonChangeNum(10)end b["Button_reduce_ten"]=function()a:onButtonChangeNum(-10)end
return b end function createTabSound(a)local b={}b["Button_confirm"]=2 b["Button_cancel"]=2 b["Button_reduce"]=64 b[
"Button_add"]=64 b["Button_add_ten"]=64 b["Button_reduce_ten"]=64 return b end function getName(a)return g.panelNameConst.quickOpenBoxBuyPanel
end end)_R("ui/ScrollViewAdapter",function(...)module(...,seeall("lib.Class"),_PS)_B(_M,"createInstance",237)function
ctor(a)a._scale_min=nil a._scale_max=nil a._closeTouchs={}a._priority=nil end function _initLayer(a,b,c,d)b:setTouchPriority(
a._priority)a._scrollLayer=CCScrollView:create()a._scrollLayer:setTouchEnabled(true)a:addChild(a._scrollLayer,1)a._scrollLayer:setTouchPriority(
a._priority-1)g.util:adapterNodePosition(a._scrollLayer,false)a._scrollLayer:setMinAndMaxScale(a._scale_min,a._scale_max)
a._scrollLayer:setViewSize(CCSize(c,d))a._scrollLayer:setContainer(b)a._scrollLayer:setBounceable(false)a._scrollLayer:setContentOffset(
ccp(0,0))end function _initBlankLayer(a)a._clickEventControllerLayer=CCLayer:create()a:addChild(a._clickEventControllerLayer,
2)a._clickEventControllerLayer:setTouchEnabled(true)a._clickEventControllerLayer:setContentSize(g.config.designSize)a._touchPointsMap
={}local function b(b,c)local d=a._scrollLayer:getContainer()if b=="began"then return true elseif b=="moved"then a:closeTouch()
for e=1,#c/3 do a._touchPointsMap[c[e*3]]={c[e*3-2],c[e*3-1]}end if a:getMapNum(a._touchPointsMap)==2 then a._scrollLayer:setTouchEnabled(
false)if not(a._touchPointsMap[0]and a._touchPointsMap[1])then return end local f,g,h,i=a._touchPointsMap[0][1],a._touchPointsMap[
0][2],a._touchPointsMap[1][1],a._touchPointsMap[1][2]_global_layer_p1=d:convertToNodeSpace(ccp(f,g))_global_layer_p2=d:convertToNodeSpace(
ccp(h,i))_global_mlayer_p1=a._scrollLayer:convertToNodeSpace(ccp(f,g))_global_mlayer_p2=a._scrollLayer:convertToNodeSpace(
ccp(h,i))if not a.firsttouch then a.firsttouch=true a.distance=ccpDistance(_global_layer_p1,_global_layer_p2)end local j
=ccpMidpoint(_global_mlayer_p1,_global_mlayer_p2)local k=ccpDistance(_global_layer_p1,_global_layer_p2)a:setZoomScale(d:getScale()
*k/a.distance,j)end elseif b=="ended"or b=="cancelled"then for l=1,#c/3 do if a._touchPointsMap[c[l*3]]then if c[l*3]==0
or c[l*3]==1 then a.firsttouch=false a.distance=0 end a._touchPointsMap[c[l*3]]=nil end end if next(a._touchPointsMap)==
nil then a:openTouch()a._scrollLayer:setTouchEnabled(true)a.firsttouch=false a.distance=0 end end end local c=a._priority
-2 a._clickEventControllerLayer:registerScriptTouchHandler(b,true,c,false)a._clickEventControllerLayer:setTouchPriority(
c)end function openTouch(a)for b,c in ipairs(a._closeTouchs)do c:setTouchEnabled(true)end end function closeTouch(a)for
b,c in ipairs(a._closeTouchs)do c:setTouchEnabled(false)end end function setZoomScale(a,b,c)local d,e=a._scale_min,a._scale_max
local f=a._scrollLayer:getContainer()if not(f:getScale()==b)then local g,h,i i=c g=f:convertToNodeSpace(i)if b>=d and b
<=e then f:setScale(b)end h=f:convertToWorldSpace(g);local j=ccpSub(i,h);local k=ccpAdd(ccp(f:getPositionX(),f:getPositionY()),
j)a._scrollLayer:setContentOffset(ccpAdd(ccp(f:getPositionX(),f:getPositionY()),j))end end function regInfo(a,b,c,d,e,f,
g,h)a._scale_min=f a._scale_max=g a._closeTouchs=h or{}a._priority=e a:_initLayer(b,c,d)a:_initBlankLayer()end _B(_M,
"getMapNum",3631)function getScrollLayer(a,b)return a._scrollLayer end function dispose(a)a._scale_min=nil a._scale_max=
nil a._closeTouchs=nil a._scrollLayer=nil if a._clickEventControllerLayer then a._clickEventControllerLayer:unregisterScriptTouchHandler()
a._clickEventControllerLayer=nil end end end)_R("ui/ShadeAdapter",function(...)module(...,_SU"BaseUI",_PS)_rootLayout=
nil _centerPosition=nil _onTouchOutside=nil function regUI(a,b,c)a:setTouchEnabled(true)a._centerPosition=ccp(0,0)for d,
e in ipairs(b)do e:removeFromParent()a:addChild(e)e:setZOrder(999)e:setTouchEnabled(true)end a._onTouchOutside=c end
function creatShade(a)a:setZOrder(999)if a._rootLayout then Logger.showTrace("这里重复添加了。。。。。。。")return end a._rootLayout=
Layout:create()a._rootLayout:setSize(g.config.designSize);a._rootLayout:setBackGroundColorType(LAYOUT_COLOR_SOLID)a._rootLayout:setBackGroundColor(
ccc3(0,0,0))a._rootLayout:setPosition(a._centerPosition)a._rootLayout:setTouchEnabled(true)a._rootLayout:setBackGroundColorOpacity(
192)a._rootLayout:addTouchEventListener(function(b,c)if c==2 then a:clearShade()end end)a:addChild(a._rootLayout);a._rootLayout:setZOrder(
-1);g.util:adapterNodePosition(a._rootLayout,false)end function clearShade(a)a:clearRootLayout()if(a._onTouchOutside)
then a._onTouchOutside()end end function clearRootLayout(a)if a._rootLayout then local b=0.1 local c=function(...)if a._rootLayout
then a._rootLayout:removeFromParentAndCleanup(true)a._rootLayout=nil end end local d=CCSequence:createWithTwoActions(
CCDelayTime:create(b),CCCallFunc:create(c))a._rootLayout:runAction(d)end end function dispose(a)a._onTouchOutside=nil
end _B(_M,"createInstance",239)end)_R("ui/SpecialLayer",function(...)module(...,_SU"BaseUI",_PS)DZJShader=require(
"game.battle.fight.shaders")_B(_M,"createInstance",198,"dispose",224)function ctor(a,b,c)super.ctor(a,b)a._effectLayer=
CCLayer:create()a:addChild(a._effectLayer,1)a._bathDown=CCBatchNode:create()a:addChild(a._bathDown,2)if b and b.spritePath
then a._bathSprite=CCSpriteBatchNode:create(b.spritePath,b.spriteNum)a:addChild(a._bathSprite,3)end a._bath=CCBatchNode:create()
a._bath:setShaderWithVertexShaderByteArray(DZJShader.DZJ_Shader_vert,DZJShader.DZJ_AddBrightShader_frag)a._layer=CCLayer:create()
a:addChild(a._bath,4)a:addChild(a._layer,5)end end)_R("ui/TabButtonList",function(...)module(...,seeall("lib.Class"),_PS)
banBtns=nil currentBtn=nil function setTouchBeginSoundMap(a,b)a._touchBeginSoundMap=b end function setAllDefaultSound(a,
b)a._defalutSoundId=b or g.soundConst.SOUND_UI_NORMAL_TABBUTTON end function _playTouchBeginSound(a,b)if a._touchBeginSoundMap
and a._touchBeginSoundMap[b]then AudioEngine.playEffectByID(a._touchBeginSoundMap[b])elseif a._defalutSoundId then
AudioEngine.playEffectByID(a._defalutSoundId)end end function setButtons(a,b)for c,d in pairs(b)do local e=function(e,f)
if f==TOUCH_EVENT_BEGAN then a:_playTouchBeginSound(e)elseif f==2 then if(a.banBtns and a.banBtns[c])then a.banBtns[c]()
return end a:btnsHandler(c,b)if(d)then d(e)end end end if c.setTitleOffsetPosition then c:setTitleOffsetPosition(ccp(0,5))
end c:addTouchEventListener(e)if a._defaultColor then c:setTitleColor(a._defaultColor)end if a._defaultStroke then c:enableTitleStroke(
a._defaultStroke,1,true)end end end function setDefaultSelect(a,b)if a.currentBtn then a.currentBtn:setBright(true)a.currentBtn:setTouchEnabled(
true)if a._defaultColor then a.currentBtn:setTitleColor(a._defaultColor)end if a._defaultStroke then a.currentBtn:enableTitleStroke(
a._defaultStroke,1,true)end end if not b then return end b:setBright(false)b:setTouchEnabled(false)a.currentBtn=b if a._selectColor
then a.currentBtn:setTitleColor(a._selectColor)end if a._selectStroke then a.currentBtn:enableTitleStroke(a._selectStroke,
1,true)end end function setButtonTitleColor(a,b,c)a._defaultColor=b a._selectColor=c end function
setButtonTitleColorAndStroke(a,b,c,d,e)a._defaultColor=b a._defaultStroke=c a._selectColor=d a._selectStroke=e end
function setDefaultBan(a,b)a.banBtns=b end function setBtnList(a,b)a.btnList=b a.coord={}for c,d in ipairs(b)do local e,
f=d:getPosition()a.coord[c]=ccp(e,f)end end function setBtnVisible(a,b)local c=1 for d,e in ipairs(a.btnList)do if(b[d]
==true)then e:setVisible(false)else e:setPosition(a.coord[c])c=c+1 end end end function resetBtnVisible(a)for b,c in
ipairs(a.btnList)do c:setVisible(true)c:setPosition(a.coord[b])end end function btnsHandler(a,b,c)for d in pairs(c)do if(
d==b)then d:setBright(false)d:setTouchEnabled(false)if a._selectColor then d:setTitleColor(a._selectColor)end if a._selectStroke
then d:enableTitleStroke(a._selectStroke,1,true)end else d:setBright(true)d:setTouchEnabled(true)if a._defaultColor then
d:setTitleColor(a._defaultColor)end if a._defaultStroke then d:enableTitleStroke(a._defaultStroke,1,true)end end a.currentBtn
=b end if(a.banBtns)then a:setDefaultBan(a.banBtns)end end function dispose(a)a.currentBtn=nil end end)_R("ui/TextTip",
function(...)module(...,seeall("lib.Class"),_PS)layerManager=require("game.manager.LayerManager")label=nil function ctor(
a,b)b.timeSec=1.5 a.label=Label:create()a.label:setAnchorPoint(ccp(0.5,0.5))a.label:setFontSize(30)if b.ccc3 then a.label:setColor(
b.ccc3)else if b.isPrice then a.label:setColor(ccc3(g.qualityColourConst.getColourByQualityId(7)))else a.label:setColor(
ccc3(g.qualityColourConst.getColourByQualityId(2)))end end a.label:setText(b.txtStr)g.util.addLabelStrokeHex(a.label,
"000000")if b.fontSize then a.label:setFontSize(b.fontSize)end local c=0 local d=0 if b.pos then c=b.pos.x d=b.pos.y
else c=g.config.fixSize.width/2 d=g.config.fixSize.height/2 end a.label:setPosition(ccp(c,d))layerManager:ins().tipsLayer:addChild(
a.label)local e=CCMoveTo:create(b.timeSec,ccp(c,d+200))local f=CCCallFunc:create(function(...)a:actionEnd()end)a.label:runAction(
CCSequence:createWithTwoActions(e,f))a.label:runAction(CCSequence:create(a:actionFadeArray(b)))end function
actionFadeArray(a,b)local c=CCDelayTime:create(b.timeSec-1)local d=CCFadeOut:create(1)local e=CCArray:create()e:addObject(
c)e:addObject(d)return e end function actionEnd(a)a.label:removeFromParentAndCleanup(true)end end)_R(
"ui/UserPriceDataInfoItem",function()return function(...)module(...,seeall("lib.Class"),_PS)_M=getfenv(1)local
BIND_SPECS={{uiKey="copper",tableKey="useruitable",prop="copper",method="_copperChange",inUp=true},{uiKey="gold",
tableKey="useruitable",prop="gold",method="_goldChange",inUp=true},{uiKey="execution",tableKey="useruitable",prop=
"execution",method="_executionChange",inUp=true},{uiKey="arena_coin",tableKey="useruitable",prop="arena_coin",method=
"_arena_coinChange",inUp=true},{uiKey="building_queue",tableKey="townuitable",prop="buildingQueueNum",method=
"_buildingQueueNumChange",inUp=true,isQueue=true},{uiKey="town_stone",tableKey="useruitable",prop="stone",method=
"_townStoneNumChange",inUp=true},{uiKey="tower_coin",tableKey="useruitable",prop="tower_coin",method=
"_towerCoinNumChange",inUp=true},{uiKey="prestige",tableKey="useruitable",prop="prestige",method="_prestigeNumChange",
inUp=false},{uiKey="hero_soul",tableKey="useruitable",prop="hero_soul",method="_heroSoulNumChange",inUp=false},{uiKey=
"energy",tableKey="useruitable",prop="energy",method="_energyNumChange",inUp=true},}for _,spec in ipairs(BIND_SPECS)do
if spec.isQueue then _M[spec.method]=function(a)if a.uitable["building_queue"]==nil then return end local b=g.mainuitable.townuitable
a.uitable["building_queue"]:setText(string.format("%d/%d",b.buildingQueueNum,b.maxBuildingQueueNum))end else local uiKey,
prop=spec.uiKey,spec.prop _M[spec.method]=function(a)if a.uitable[uiKey]==nil then return end a.uitable[uiKey]:setText(a:stringSplit(
g.mainuitable.useruitable[prop]))end end end _B(_M,"ctor",223)function regUI(a,b)a.uitable=b a:addBindable()a:upuitable()
end function regBtn(a,b)local c=a:createHeadEvent()for d,e in pairs(b)do if c[d]~=nil then e:addTouchEventListener(
function(a,b)if b==2 then c[d](a)end end)else Logger.showWarning("没有找到可以匹配的事件"..d)end end end function createHeadEvent(a)
return{copper=function()sendNotification(g.menuConst.NOTE_MAIN_MENU_HIDE_LIST,true)end,gold=function()sendNotification(g.menuConst.NOTE_MAIN_MENU_HIDE_LIST,
nil)end,execution=function()end,arena_coin=function()end,building_queue=function()a:_addBuildingQueueNum()end,town_stone
=function()sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_3,isShow=nil,isAct=true})
end,prestige=function()sendNotification(g.menuConst.NOTE_MAIN_MENU_HIDE_LIST)end,hero_soul=function()print("hero_soul")
end,energy=function()print("精力")end,}end function _addBuildingQueueNum(a)g.mainuitable.townuitable:buyBuildingQueueNum()
end function addBindable(a)if a.uitable==nil then return end for b,c in ipairs(BIND_SPECS)do if a.uitable[c.uiKey]~=nil
then g.mainuitable[c.tableKey]:bindSetter(c.prop,a[c.method],a)end end end function stringSplit(a,b)if b==0 then return
b end b=tostring(b)local c=string.len(b)if c>6 then return string.sub(b,1,c-4)..lang("ui_3210")end return b end function
upuitable(a)for b,c in ipairs(BIND_SPECS)do if c.inUp then a[c.method](a)end end end function removeBindable(a)if a.uitable
==nil then return end for b,c in ipairs(BIND_SPECS)do if a.uitable[c.uiKey]~=nil then g.mainuitable[c.tableKey]:unbindSetter(
c.prop,a)end end end function dispose(a)a:removeBindable()a.uitable=nil end end end,true)_R("ui/WaitLayer",function(...)
module(...,_SU"BaseUI",_PS)function showWaitLayer(a,b,c,d)a:addTouchLayer()if a.panel then a.panel:removeFromParentAndCleanup(
true)a.panel=nil end a.panel=g.baseJsonUI:new("UI_chess_wait")a.lbl_text=a.panel:getUIByName("Label_3")a.panel_effect=a.panel:getUIByName(
"Panel_wait")g.layerManager.tipsLayer:addChild(a.panel)if b then a.lbl_text:setText(b)end a.effect_path=d or
"copy/fubenjian"a.name=c or"fubenjian"g.assetManager:loadRes(a.effect_path)local e=CCArmature:create(a.name)local f=e:getAnimation()
f:play(a.name,-1,-1,1)a.panel_effect:addNode(e)end function hideWaitLayer(a)if a.touchGroup then a.touchGroup:removeFromParentAndCleanup(
true)a.touchGroup=nil end if a.effect_path then g.assetManager:removeRes(a.effect_path)end if a.panel then a.panel:removeFromParentAndCleanup(
true)a.panel=nil end end function addTouchLayer(a)a.touchGroup=TouchGroup:create()a.touchGroup:addWidget(a:createLayer())
g.layerManager.tipsLayer:addChild(a.touchGroup)a.touchGroup:setTouchPriority(-99999)end _B(_M,"createLayer",5378)end)_R(
"ui/alertPanel/AlertBuyPointPanel",function(...)module(...,_SU"alertPanel.BaseAlertDialogPanel",_PS)title=nil pointDesc=
nil price=nil priceFun=nil limitMax=nil cancelBtnCb=nil sureBtnCb=nil _buyNum=1 _jsonName="UI_chicken_city_buy"
_clampStepBounds=false _hasStep10Btns=false function getName(a)return g.panelNameConst.alertBuyPointPanel end _B(_M,
"dispose",224)function ctor(a,b,c)super.ctor(a)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor
=true end return end a.title=c.title or lang("friend_20")a.pointDesc=c.pointDesc or lang("translate_2236")a.limitMax=c.limitMax
a.price=c.price a.priceFun=c.priceFun a.cancelBtnCb=c.cancelBtnCb a.sureBtnCb=c.sureBtnCb a._buyNum=1 if a.limitMax then
a._buyNum=math.min(a._buyNum,a.limitMax)end a:_initLayout()a:setOutSideClose(true)end function _initLayout(a)local b=a:_mountAlertJson(
a._jsonName,true,a._createEventTable,a._createTabSound)a.Label_num=b:getUIByName("Label_num")a.Label_cost=b:getUIByName(
"Label_cost")a.Label_downDesc=b:getUIByName("Label_content1")a.Label_upDesc=b:getUIByName("Label_content2")b:getUIByName(
"Button_confirm"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)b:getUIByName("Button_cancel"):enableTitleStroke(ccc3(
0x82,0x24,0x0f),1,true)if a.pointDesc then a.Label_downDesc:setText(a.pointDesc)end if a.limitMax then a.Label_upDesc:setText(
string.format(lang("world_team_15"),a.limitMax))else a.Label_upDesc:setVisible(false)end a:_freshDataView()end function
_freshDataView(a)a.Label_num:setText(a._buyNum)if a.price then a._costTb={a.price[1],a.price[2],a.price[3]*a._buyNum}
elseif a.priceFun then a._costTb=a.priceFun(a._buyNum)end a.Label_cost:setText(a._costTb[3])end function
_onButtonConfirm(a)if not g.spendManager:checkIsEnoughByFixSingleData({a._costTb[1],a._costTb[3]},true)then return end
if a.sureBtnCb then a.sureBtnCb(a._buyNum)end a:close()end function _onButtonCancel(a)if a.cancelBtnCb then a.cancelBtnCb()
end a:close()end function clickOutSideHandler(a)a:_onButtonCancel()end function _onButtonChangeNum(a,b)if b>0 then if a.limitMax
and a._buyNum>=a.limitMax then g.alertSuspend:showAlert(lang("translate_2237"))return end a._buyNum=a._buyNum+b if a._clampStepBounds
and a.limitMax then a._buyNum=math.min(a._buyNum,a.limitMax)end else if a._buyNum<=1 then g.alertSuspend:showAlert(lang(
"translate_2238"))return end a._buyNum=a._buyNum+b if a._clampStepBounds and a.limitMax then a._buyNum=math.max(a._buyNum,
1)end end a:_freshDataView()end function _createEventTable(a)local b={["Button_confirm"]=function()a:_onButtonConfirm()
end,["Button_cancel"]=function()a:_onButtonCancel()end,["Button_reduce"]=function()a:_onButtonChangeNum(-1)end,[
"Button_add"]=function()a:_onButtonChangeNum(1)end,}if a._hasStep10Btns then b["Button_reduce10"]=function()a:_onButtonChangeNum(
-10)end b["Button_add10"]=function()a:_onButtonChangeNum(10)end end return b end function _createTabSound(a)local b={[
"Button_confirm"]=2,["Button_cancel"]=2,["Button_reduce"]=64,["Button_add"]=64,}if a._hasStep10Btns then b[
"Button_reduce10"]=64 b["Button_add10"]=64 end return b end end)_R("ui/alertPanel/AlertBuyPointPanelNew",function(...)
module(...,_SU"alertPanel.AlertBuyPointPanel",_PS)_jsonName="UI_classics_war_buy"_clampStepBounds=true _hasStep10Btns=
true function getName(a)return g.panelNameConst.alertBuyPointPanelNew end end)_R("ui/alertPanel/AlertCommonPanel",
function(...)module(...,_SU"alertPanel.BaseAlertDialogPanel",_PS)function ctor(a,b)super.ctor(a,b)a.confirmCallback=nil
a.closeCallback=nil a:initLayout()end function initLayout(a)local b=a:_mountAlertJson("UI_current_buy",false,a.createTabEvent,
a.createTabSound)a._imageBg=b:getUIByName("Image_bg")a._labelContent1=b:getUIByName("Label_content1")a._labelContent2=b:getUIByName(
"Label_content2")a._labelContent2:setVisible(false)a._imageBg2=b:getUIByName("Image_bg2")a._button_confirm=b:getUIByName(
"Button_confirm")a.Button_cancel=b:getUIByName("Button_cancel")a._button_confirm:enableTitleStroke(ccc3(0,0,0),1,true)a.Button_cancel:enableTitleStroke(
ccc3(0,0,0),1,true)end _B(_M,"createTabEvent",4007,"createTabSound",2856,"confirmHandler",1778,"closeHandler",1777)
function setData(a,b,c,d,e,f,g,h)a.text=b a.confirmName=d or lang("friend_18")a.confirmCallback=c a.closeCallback=e a.cancelName
=f or lang("friend_19")a.titleName=g or lang("translate_796")a._button_confirm:setTitleText(a.confirmName)a.Button_cancel:setTitleText(
a.cancelName)a._labelContent1:setText(a.text)if not h then a:setOutSideClose(true)end end _B(_M,"close",144,"dispose",
125)end)_R("ui/alertPanel/AlertConfirmPanel",function(...)module(...,_SU"alertPanel.BaseAlertDialogPanel",_PS)function
ctor(a,b)super.ctor(a,b)a.confirmCallback=nil a:initLayout()end function initLayout(a)local b=a:_mountAlertJson(
"UI_current_alert",false,a.createTabEvent,a.createTabSound)a.titleLab=b:getUIByName("Label_title")a.contentLab=b:getUIByName(
"Label_content")a.confirmBtn=b:getUIByName("Button_confirm")a.confirmBtn:enableTitleStroke(ccc3(0,0,0),1,true)end
function createTabEvent(a)return{["Button_confirm"]=function(...)a:confirmHandler()end}end function createTabSound(a)
return{["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK}end _B(_M,"confirmHandler",1778)function setData(a,b,c,d,e)
a.text=c a.confirmName=d or lang("friend_18")a.confirmCallback=e a.titleName=b or lang("friend_20")a.titleLab:setText(a.titleName)
a.confirmBtn:setTitleText(a.confirmName)a:_applyBodyText(a.text)end function _applyBodyText(a,b)a.contentLab:setText(b)
end _B(_M,"close",146,"dispose",125)end)_R("ui/alertPanel/AlertRichTextConfirmPanel",function(...)module(...,_SU
"alertPanel.AlertConfirmPanel",_PS)function initLayout(a)super.initLayout(a)a._imageBg2=a.panel:getUIByName("Image_bg2")
a.contentLab:setVisible(false)end function _applyBodyText(a,b)a:setLabel(b)end function setLabel(a,b)a.label=a:_addHyperRichLabel(
a._imageBg2,b,20,10,360,140)end end)_R("ui/alertPanel/AlertRichTextPanel",function(...)module(...,_SU
"alertPanel.BaseAlertDialogPanel",_PS)function ctor(a,b)super.ctor(a,b)a.confirmCallback=nil a.closeCallback=nil a:initLayout()
a:setOutSideClose(true)end function initLayout(a)local b=a:_mountAlertJson("UI_current_confirm",false,a.createTabEvent,a.createTabSound)
a._imageBg=b:getUIByName("Image_bg")g.util.addLabelStroke(b:getUIByName("Label_title"),ccc3(0x2d,0x1a,0x08))a._imageBg2=
b:getUIByName("Image_bg2")a._button_confirm=b:getUIByName("Button_confirm")a._button_cancel=b:getUIByName(
"Button_cancel")a._button_confirm:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a._button_cancel:enableTitleStroke(ccc3(
0x5c,0x33,0x20),1,true)end _B(_M,"createTabEvent",4007,"createTabSound",2856,"confirmHandler",1778,"closeHandler",1777)
function setData(a,b,c,d,e,f,g,h)a.text=b a.text2=h a.confirmName=d or lang("friend_18")a.confirmCallback=c a.closeCallback
=e a.cancelName=f or lang("friend_19")a.titleName=g or lang("translate_796")a._button_confirm:setTitleText(a.confirmName)
a._button_cancel:setTitleText(a.cancelName)a:setLabel(a.text)a:setLabel2(a.text2)end function setLabel(a,b)a.label=a:_addHyperRichLabel(
a._imageBg2,b,20,5,360,140)end function setLabel2(a,b)if b==nil then return end a.label2=a:_addHyperRichLabel(a._imageBg2,
b,20,-50,360,140)end _B(_M,"close",146,"dispose",125)end)_R("ui/alertPanel/AlertTimeTipsPanel",function(...)module(...,
_SU"alertPanel.BaseAlertDialogPanel",_PS)LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"functionKey=""_B(_M,"dispose",998)
function ctor(a,b,c)super.ctor(a)if type(c)~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true
end return end a.tipDesc=c.tipDesc a.timeDes=c.timeDes a.functionKey=c.functionKey a.confirmCallback=c.confirmCallback a.cancleCallBack
=c.cancleCallBack a.loginIsSelect=c.loginIsSelect a.titleTxt=c.titleTxt a.time=c.time local d=c.isOutSideColse or true a:initLayout()
a:setOutSideClose(d,false,true)a:addTime(c.time)end function initLayout(a)local b=a:_mountAlertJson(
"UI_current_timealert",true,a._createEventTable,a._createTabSound)a.Label_tishi=b:getUIByName("Label_tishi")a.Label_xingjun
=b:getUIByName("Label_xingjun")a.Label_time=b:getUIByName("Label_time")a.Label_checkWord=b:getUIByName("Label_checkWord")
a.Image_check=b:getUIByName("Image_check")a.Image_checkBg=b:getUIByName("Image_checkBg")a.Button_cancel=b:getUIByName(
"Button_cancel")a.Button_confirm=b:getUIByName("Button_confirm")if a.functionKey==nil then a.Image_check:setVisible(
false)a.Image_checkBg:setVisible(false)a.Label_checkWord:setVisible(false)end a.Label_tishi:setText(a.tipDesc)a.Label_xingjun:setText(
a.timeDes)a.Image_check:setVisible(not not a.loginIsSelect)if a.titleTxt then a.Label_title:setText(a.titleTxt)end end
function addTime(a,b)if not b or b<0 then return end a:removeTime()a.Label_time:setText(g.timeUtil:getTimeString(b))a._timeLblAdapter
=a.LessTimeLabelAdapter:new()a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)a._timeLblAdapter:setLessTime(
b)end _B(_M,"_lessTimerChangeFunc",1051,"_lessTimerComplete",168,"removeTime",2120)function _createEventTable(a)return{
Button_cancel=function()a:_btnCancleHandler()end,Image_checkBg=function()a:_btnCheckBoxHandler()end,Button_confirm=
function()a:_btnCofimHandler()end,}end function _btnCancleHandler(a)a:_closeThenCall(a.cancleCallBack)end function
_btnCheckBoxHandler(a)a:_toggleCheckWidget(a.Image_check)end function _btnCofimHandler(a)a:_closeThenCall(a.confirmCallback,
a.Image_check:isVisible())end function clickOutSideHandler(a)a:_btnCancleHandler()end function _createTabSound(a)return{
Button_cancel=2,Button_confirm=2,Image_checkBg=65}end function getName(a)return g.panelNameConst.alertTimeTipsPanel end
end)_R("ui/alertPanel/AlertTipsPanel",function(...)module(...,_SU"alertPanel.BaseAlertDialogPanel",_PS)functionKey=""
titleTxt=nil tipDesc=nil confirmCallback=nil cancleCallBack=nil loginIsSelect=nil isNotTwoBtn=nil function getName(a)
return g.panelNameConst.alertTipsPanel end _B(_M,"dispose",224)function ctor(a,b,c)super.ctor(a,b)if type(c)~="table"
then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a.tipDesc=c.tipDesc a.confirmCallback
=c.confirmCallback a.cancleCallBack=c.cancleCallBack a.functionKey=c.functionKey a.loginIsSelect=c.loginIsSelect a.titleTxt
=c.titleTxt a.isNotTwoBtn=c.isNotTwoBtn a:_initLayout()a:_initPanel()a:setOutSideClose(c.isOutSideColse,false,true)end
function _initLayout(a)local b=a:_mountAlertJson("UI_TrialRoad_tips",true,a._createEventTable,a._createTabSound)a.Label_desc
=b:getUIByName("Label_tips1")a.Image_choose=b:getUIByName("Image_choose")a.Label_tips2=b:getUIByName("Label_tips2")a.Label_tGmdj
=b:getUIByName("Label_tGmdj")a.Button_use=b:getUIByName("Button_use")a.Button_back=b:getUIByName("Button_back")a.Button_fixed
=b:getUIByName("Button_fixed")a.Image_bg_choose=b:getUIByName("Image_bg_choose")if a.functionKey==nil then a.Image_bg_choose:setVisible(
false)a.Label_tips2:setVisible(false)end local c=not not a.isNotTwoBtn a.Button_fixed:setVisible(c)a.Button_back:setVisible(
not c)a.Button_use:setVisible(not c)end function _initPanel(a)if a.tipDesc then a.Label_desc:setText(a.tipDesc)end a.Image_choose:setVisible(
not not a.loginIsSelect)if a.titleTxt then a.Label_tGmdj:setText(a.titleTxt)end end function clickOutSideHandler(a)a:_btnCancleHandler()
end function _btnCofimHandler(a)a:_closeThenCall(a.confirmCallback,a.Image_choose:isVisible())end function
_btnCancleHandler(a)a:_closeThenCall(a.cancleCallBack)end function _btnCheckBoxHandler(a)a:_toggleCheckWidget(a.Image_choose)
end function _createEventTable(a)return{Button_use=function()a:_btnCofimHandler()end,Button_back=function()a:_btnCancleHandler()
end,Image_bg_choose=function()a:_btnCheckBoxHandler()end,Button_fixed=function()a:_btnCofimHandler()end,}end function
_createTabSound(a)return{Button_use=2,Button_back=2,Button_fixed=2,Image_bg_choose=65}end end)_R(
"ui/alertPanel/AlertWithChoosePanel",function(...)module(...,_SU"alertPanel.BaseAlertDialogPanel",_PS)function ctor(a,b,
c)super.ctor(a,b)a.confirmFunc=nil a.cancelFunc=nil a.choose=nil a:loadRes()a:initPanel()a:regNote()a:setOutSideClose(
true)end function initPanel(a)local b=a:_mountAlertJson("UI_heroGoldTask_tips",false,a.createEventTable,a.createTabSound)
a.titleLab=b:getUIByName("Label_title")a.desLab=b:getUIByName("Label_des")a.tipsLab=b:getUIByName("Label_tips")a.chooseImg
=b:getUIByName("Image_choose")end function setDataToUI(a,b)a.titleLab:setText(b.title or lang("friend_20"))a.desLab:setText(
b.des or lang("translate_1703"))a.tipsLab:setText(b.tips or lang("ui_190"))a:setChoose(b.choose or false)a.confirmFunc=b.confirmFunc
a.cancelFunc=b.cancelFunc end function setChoose(a,b)a.choose=b a.chooseImg:setVisible(b)end function createTabSound(a)
return{["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK,["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK,[
"Image_bg_choose"]=g.soundConst.SOUND_SELECTED,}end function createEventTable(a)return{["Button_confirm"]=function()if a.confirmFunc
then a.confirmFunc(a.choose)end a:close()end,["Button_cancel"]=function()if a.cancelFunc then a.cancelFunc(a.choose)end
a:close()end,["Image_bg_choose"]=function()a:setChoose(not a.choose)end,}end function getName(a)return g.panelNameConst.alertWithChoosePanel
end _B(_M,"regNote",2,"removeNote",2,"loadRes",2,"removeRes",2,"clear",1687)function close(a)a:dispose()a:removeFromParentAndCleanup(
true)end end)_R("ui/alertPanel/BaseAlertDialogPanel",function(...)module(...,_SU"BasePanel",_PS)function _mountAlertJson(
a,b,c,d,e)local f=g.baseJsonUI:new(b)if c then a._panel=f else a.panel=f end a:addWidget(f)if d then f:addEvent(d(a))end
if e then f:addTouchBeginSoundMap(e(a))end return f end function _addHyperRichLabel(a,b,c,d,e,f,h)local i,j=g.richTextUtil:hypertextToTable(
c)local k=g.richTextUtil:createRichTextFromTable(i,CCSize(f or 360,h or 140),j)k:setAnchorPoint(CCPoint(0,0))b:addChild(
k)k:setPosition(ccp(d,e))return k end function _toggleCheckWidget(a,b)b:setVisible(not b:isVisible())end function
_closeThenCall(a,b,...)a:close()if b then b(...)end end function _disposeModalSelf(a)super.dispose(a)a.confirmCallback=
nil a.closeCallback=nil a:removeFromParentAndCleanup(true)end end)_R("ui/baseSweep/BaseSweepChooseNumPanel",function(...)
module(...,_SU"BasePanel",_PS)PageNavigator=_RU"PageNavigatorUI"function ctor(a,b,c)super.ctor(a)a:initData(c)a:addNoter()
a:initUI()a:initPanelData()end function initData(a,b)a.tmpData={}end _B(_M,"addNoter",2,"removeNoter",2)function initUI(
a)a.panel=g.baseJsonUI:new(a:getJsonName())a:addWidget(a.panel)a:initPanel()a:setOutSideClose(true)end function
getJsonName(a)return"UI_current_sweep_start_panel"end function initPanel(a)a.titleLab=a.panel:getUIByName("Label_title")
a.numLab=a.panel:getUIByName("Label_num")a.reduceBtn=a.panel:getUIByName("Button_reduce")a.reduceBtn10=a.panel:getUIByName(
"Button_reduce10")a.addBtn=a.panel:getUIByName("Button_add")a.addBtn10=a.panel:getUIByName("Button_add10")a.confirmBtn=a.panel:getUIByName(
"Button_confirm")a.cancelBtn=a.panel:getUIByName("Button_cancel")a:initExtendUI()g.util.addLabelStroke(a.titleLab,ccc3(
0x12,0x0b,0x06))a.cancelBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)a.confirmBtn:enableTitleStroke(ccc3(0x82,0x3d,
0x0f),1,true)a.pageNavigator=PageNavigator:new()a.pageNavigator:regUI(a.reduceBtn,a.addBtn,nil,true,g.soundConst.SOUND_UI_NORMAL_CLICK)
local b=function(b)a:setChooseNum(b)end a.pageNavigator:addPageChangeCb(b)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(
a:createTabSound())end _B(_M,"initExtendUI",2)function initPanelData(a)local b=10 a.pageNavigator:regPageInfo(b,1)a:setChooseNum(
1)end function setChooseNum(a,b)a.numLab:setText(b)a.tmpData.allNum=b a.tmpData.cost=123 end function createTabEvent(a)
local b={}b["Button_confirm"]=function()a:confirmHandler()end b["Button_cancel"]=function()a:close()end b["Button_add10"]
=function()a:addTen()end b["Button_reduce10"]=function()a:reduceTen()end return b end function createTabSound(a)local b={}
b["Button_reduce10"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_add10"]=g.soundConst.SOUND_UI_NORMAL_CLICK b[
"Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_cancel"]=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
_B(_M,"confirmHandler",2)function addTen(a)a.pageNavigator:setCurrentPage(a.pageNavigator:getCurrentPage()+10)a:setChooseNum(
a.pageNavigator:getCurrentPage())end function reduceTen(a)a.pageNavigator:setCurrentPage(a.pageNavigator:getCurrentPage()
-10)a:setChooseNum(a.pageNavigator:getCurrentPage())end function getName(a)return g.panelNameConst.baseSweepChooseNumPanel
end function clear(a)a:removeNoter()super.clear(a)end end)_R("ui/baseSweep/BaseSweepPanel",function(...)module(...,_SU
"BasePanel",_PS)ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"SweepProxy=_RM"copy.CopyProxy"panel=nil
mainData=nil mainLVA=nil function ctor(a,b,c)super.ctor(a,b)a:initConst()a:initData()a:initLayout()a:setBlackBg()a:addNoter()
end function initConst(a)local b={}b.LISTVIEW_LEN=150 b.LISTVIEW_GAP=3 b.BaseSweepItem=require(
"game.modules.copy.copySweep.BaseSweepItem")b.BaseSweepTotleItem=require(
"game.modules.copy.copySweep.BaseSweepTotleItem")a.const=b end function initData(a)a.proxy=SweepProxy:ins()a.mainData={}
a.dataLen=0 end _B(_M,"addNoter",2,"removeNoter",2)function initLayout(a)a.panel=g.baseJsonUI:new(a:getJsonName())a:addWidget(
a.panel)a.confirmBtn=a.panel:getUIByName("Button_confirm")a.confirmBtn:enableTitleStroke(ccc3(0,0,0),1,true)a.titleLab=a.panel:getUIByName(
"Label_title")g.util.addLabelStroke(a.titleLab,ccc3(0x2d,0x1a,0x08))a:initExtendUI()a:initListView()a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())end _B(_M,"initExtendUI",2)function getJsonName(a)return
"UI_current_sweep_panel"end function initListView(a)local b=a.const a.mainLVA=ListViewWithBaseCellAdapter:new()a.mainLVA:regUI(
a.panel:getUIByName("ListView_main"),b.BaseSweepItem,b.LISTVIEW_LEN,b.LISTVIEW_GAP)a.mainLVA:regCellCreater(a.createListViewCell,
a)a.mainLVA:resetData(a.mainData)end function createListViewCell(a,b,c)local d=a.const local e=c.type if e==1 then
cellClass=d.BaseSweepItem else cellClass=d.BaseSweepTotleItem end local f=a.mainLVA:getCellByCellTypeFromPool(
"CopySweepCellType_"..e)if f~=nil then return f else f=cellClass:new()f:setCellType("CopySweepCellType_"..e)return f end
end function onSweepStateChg(a,b)local c=b.data a.dataLen=a.dataLen+1 a.mainLVA:addData(b.data.cellData)a.mainLVA:scrollToPercent(
100,0.2,false)a.confirmBtn:setTitleText(lang("ui_525"))local d=function(b,c)if c==TOUCH_EVENT_ENDED then a:close()end
end a.confirmBtn:addTouchEventListener(d)end function createTabEvent(a)local b={}b["Button_confirm"]=function(...)a:completeHandler()
end return b end function completeHandler(a)a.proxy:stopSweep()end _B(_M,"createTabSound",1933,"clear",4054)function
getName(a)return g.panelNameConst.baseSweepPanel end end)_R("ui/commonTipsUI/BaseTemplateEquipTipsUI",function(...)
module(...,_SU"BaseUI",_PS)_M=getfenv(1)_B(_M,"createInstance",239)function close(a)a.closeCb(a.closeCbParam)end
function _mountJsonUI(a,b,c)local d=g.baseJsonUI:new(b)a[c or"panel"]=d a:addChild(d)a:setSize(d:getSize())return d end
function _creatLabelName(a,b,c,d,e)local f=Label:create()f:setColor(b)f:setFontSize(d or 22)f:setAnchorPoint(e or ccp(0,
1))f:setText(c)return f end function _creatLabelDes(a,b,c)local d,e=g.richTextUtil:hypertextToTable(b)local f=g.richTextUtil:createRichTextFromTable(
d,CCSize(c or 300,0),e)f:setAnchorPoint(ccp(0,0))return f end function _populateEntityPopCard(a,b)local c=a:_mountJsonUI(
b.jsonName,"_ui")local d=c:getUIByName(b.bgName)local e=g.priceIconFactory:createIconById(b.priceType,b.entityId,1,g.priceTypeConst.TYPE_2,
false,g.priceTypeConst.TIPS_TYPE_NONE)d:addChild(e)e:setPosition(ccp(15,b.iconY))for f,h in pairs(b.labels)do c:getUIByName(
f):setText(h)end end function _replaceSkillDescPlaceholders(a,b,c,d)local e=b["desc"]for f,g in ipairs(b["des_replace"])
do local h=a:getSkillValue(g,b["id"])+(d or 0)if f==1 and c then h=h+c end e=string.gsub(e,"%[data"..f.."%]",h)end
return e end end)_R("ui/commonTipsUI/TemplateAwakeTipsUI",function(...)module(...,_SU
"commonTipsUI.BaseTemplateEquipTipsUI",_PS)_M=getfenv(1)function ctor(a,b)a.heroInfo=b[1]a:initLayout()end function
initLayout(a)a:_mountJsonUI("UI_heroFormation_tips","ui")a.bg=a.ui:getUIByName("Image_bg")local b=10 local c=a.heroInfo.record
local d=c["awake_gift"]local e=g.databaseManager.herogiftReader:getRowById(d[1])local f=string.format(lang(
"hero_attr_content_awake_1"),e["name"],d[2],e["des"])local h=a.heroInfo:isEnableAwakeArm()and"fee5b7"or"cebaad"a.label_des
=a:_creatLabelDes(string.format("<><tp=1,c=%s,fs=22,>%s@|",h,f),300)a:addChild(a.label_des)b=b+a.label_des:getTextHeight()
a.label_des:setPosition(ccp(10,b))local i=g.itemFactory:getRecord(c["awake_arm"][1])a.label_name=a:_creatLabelName(ccc3(
g.qualityColourConst.getColourByQualityId(i["quality"])),i["name"])a:addChild(a.label_name)b=b+30 a.label_name:setPosition(
ccp(10,b))local j=CCSize(a:getSize().width,b+17)a:setSize(j)a.bg:setSize(j)end end)_R(
"ui/commonTipsUI/TemplateGemItemTipsUI",function(...)module(...,_SU"commonTipsUI.BaseTemplateEquipTipsUI",_PS)_M=getfenv(
1)function ctor(a,b,...)super.ctor(a,b)a:_initLayout()a:_setData(b.tid)end function _initLayout(a)a:_mountJsonUI(
"UI_halidom_check_gem","panel")a.img_icon=a.panel:getUIByName("Image_icon")a.lb_name=a.panel:getUIByName("Label_name")a.panel_attr
=a.panel:getUIByName("Panel_attr")end function _setData(a,b)local c=g.itemFactory:getRecord(b)a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
c.quality)))a.lb_name:setText(c.name)a:addItemIcon(c)a:addAttrPanel(c["attr"])end function addItemIcon(a,b)if a.itemIcon
then a.itemIcon:removeFromParentAndCleanup(true)a.itemIcon=nil end a.itemIcon=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,
b.id,1,g.priceTypeConst.TYPE_5,false)a.img_icon:addChild(a.itemIcon)end function addAttrPanel(a,b)if a._attrPanel~=nil
then a:clearAttrPanel()end if b then a:createAttribute(b)end end _B(_M,"clearAttrPanel",1548)function createAttribute(a,
b)a._attrPanel=Layout:create()local c=a.panel_attr:getSize()a._attrPanel:setSize(c)for d,e in ipairs(b)do local f=a:createLabel(
e[1],e[2])f:setPosition(ccp(10,c.height-30*d))a._attrPanel:addChild(f)end a.panel_attr:addChild(a._attrPanel)end
function createLabel(a,b,c)local d=g.databaseManager.affixReader local e=a:_creatLabelName(ccc3(0xff,0xc8,0x5c),d:getRowById(
b)["display_name"]..":",22,ccp(0,0))local f=a:_creatLabelName(ccc3(0xff,0xff8,0xd0),string.format("  +%s",d:getShowValue(
b,c)),22,ccp(0,0))f:setPositionX(e:getSize().width+10)local h=Layout:create()h:setSize(CCSizeMake(100,30))h:addChild(e)h:addChild(
f)return h end _B(_M,"dispose",2)end)_R("ui/commonTipsUI/TemplateGodAnimalSkillTipsUI",function()return function(...)
module(...,seeall("ui.commonTipsUI.BaseTemplateEquipTipsUI"),package.seeall)_M=getfenv(1)function ctor(self,data)self.skillId
=data[1]self.item=data[2]self:initLayout()end function initLayout(self)self:_mountJsonUI(
"UI_heroFormation_godAnimalSkill_tips","panel")self.name=self.panel:getUIByName("Label_name")self.des=self.panel:getUIByName(
"Label_des")self.bgImg=self.panel:getUIByName("Image_bg")local record=g.databaseManager.skillReader:getRowById(self.skillId)
self.name:setText(record.name)self.des:ignoreContentAdaptWithSize(true)self.des:setText(self:getSkillDes(record))local
lines=math.max(3,math.ceil(self.des:getSize().width/520))self.des:ignoreContentAdaptWithSize(false)local diff=(lines-3)*
21 self.des:setSize(CCSizeMake(520,100+diff))self.bgImg:setSize(CCSizeMake(550,120+diff))self.bgImg:setPosition(ccp(0,
120+diff))end function getSkillDes(self,record)return self:_replaceSkillDescPlaceholders(record,0,self:getDarkGoldValue()
/100)end function getSkillValue(self,str,skill_id)if str==0 then return 0 end return loadstring(string.format(
"local data;%s;return data",str))()or 0 end function getDarkGoldValue(self)if self.item and self.item.formationBind and
self.item:isUpDarkGold()then return(self.item.darkGoldGiftAttrMap and self.item.darkGoldGiftAttrMap[146])or 0 end return
0 end end end,true)_R("ui/commonTipsUI/TemplateHeroLegendTipsUI",function()return function(...)module(...,seeall(
"ui.commonTipsUI.BaseTemplateEquipTipsUI"),package.seeall)_M=getfenv(1)HeroLegendIcon=require(
"game.struct.itemIcon.HeroLegendIcon")HeroLegendFragmentIcon=require("game.struct.itemIcon.HeroLegendFragmentIcon")
function ctor(self,options,...)super.ctor(self,options)self.item=options.item self.is_tempalte_item=options.is_tempalte_item
self:initLayout(self.item)end function initLayout(self,item)self:_mountJsonUI("UI_heroLegend_tip","panel")self.panel:addEvent(
self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())self.label_name=self.panel:getUIByName(
"Label_name")self.label_name:setText(item.dbItem.name)self.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
item.dbItem.quality)))self.listView=self.panel:getUIByName("ListView_show")self.label_groupNum=self.panel:getUIByName(
"Label_groupNum")self.label_title=self.panel:getUIByName("Label_title")self.button_acquire=self.panel:getUIByName(
"Button_acquire")self.label_num=self.panel:getUIByName("Label_num")self.button_acquire:enableTitleStroke(ccc3(0x5c,0x33,
0x20),1,true)g.util.addLabelStroke(self.label_name,ccc3(0,0,0))g.util.addLabelStroke(self.label_title,ccc3(0,0,0))local
record if item["tempItemType"]==g.itemConsts.ITEM_TYPE_HERO_LEGEND then record=self.item["dbItem"]self.itemIcon=self.HeroLegendIcon:new()
else record=g.databaseManager.heroLegendInfoReader:getRowById(self.item["dbItem"]["composit_id"])self.itemIcon=self.HeroLegendFragmentIcon:new()
end self.itemIcon:setItemInfo(item,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)self.itemIcon.lblIconNum:setVisible(false)
self.panel:getUIByName("Panel_location"):addChild(self.itemIcon)self:createLayer(record["activate_heroLegend"])local
bagData=g and g.mainData and g.mainData.bagData local count=self.is_tempalte_item and((type(bagData)=="table"and type(
bagData.getNumByTempId)=="function"and bagData:getNumByTempId(self.item["templateId"]))or 0)or(self.item["num"]or 0)self.label_num:setText(
count)end function createTabEvent(self)return{Button_acquire=function()local target=self.is_tempalte_item and self.item[
"templateId"]or self.item g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=target})self:close()end,}
end function createTabSound(self)return{Button_acquire=g.soundConst.SOUND_UI_NORMAL_BACK}end function createLayer(self,
data)local num_per_line,gap_x,gap_y=3,180,60 local len=#data local line_num=math.ceil(len/num_per_line)local panel=
Layout:create()panel:setSize(CCSize(550,gap_y*line_num))self.listView:pushBackCustomItem(panel)local bookData=g and g.mainData
and g.mainData.heroLegendBookData local canCheckBook=type(bookData)=="table"and type(bookData.isBookOpen)=="function"
local book_open_num=0 for index,id in ipairs(data)do local isOpen=canCheckBook and(bookData:isBookOpen(id)==true)or
false if isOpen then book_open_num=book_open_num+1 end local label=self:createLabel(id,isOpen)local col=(index-1)%
num_per_line local row=line_num-math.floor((index-1)/num_per_line)-1 label:setPosition(ccp(col*gap_x+30,row*gap_y+20))
panel:addChild(label)end self.label_groupNum:setText(string.format("%s/%s",book_open_num,len))end function createLabel(
self,value,is_open)local record=g.databaseManager.heroLegendBookReader:getRowById(value)local color=is_open and ccc3(
0x2f,0xf1,0x35)or ccc3(0xff,0xc8,0x5c)return self:_creatLabelName(color,record["title"],22,ccp(0,0))end end end,true)_R(
"ui/commonTipsUI/TemplateHeroTipsUI",function(...)module(...,_SU"commonTipsUI.BaseTemplateEquipTipsUI",_PS)_M=getfenv(1)
function ctor(a,b,...)super.ctor(a,b)a:_initLayout(b.hid,b.isShowInfoTips)end function _initLayout(a,b,c)a:defaultShow(b)
end function defaultShow(a,b)local c=g.databaseManager.heroReader:getRowById(b)a:_populateEntityPopCard({jsonName=
"UI_heroPop",bgName="Image_bg",priceType=g.priceTypeConst.HERO,entityId=b,iconY=65,labels={Label_name=c.name,Label_level
=string.format(lang("zyl_17"),1),Label_levelValue=" ",Label_intro=c.des,},})end end)_R(
"ui/commonTipsUI/TemplateItemTipsUI",function()return function(...)module(...,seeall(
"ui.commonTipsUI.BaseTemplateEquipTipsUI"),package.seeall)_M=getfenv(1)ItemTips=require("ui.itemsTipsUI.item.ItemTips")
ItemViewTips=require("ui.itemsTipsUI.item.ItemViewTips")ItemChooseTips=require("ui.itemsTipsUI.item.ItemChooseTips")
ArmFragmentTips=require("ui.itemsTipsUI.armFragment.ArmFragmentTips")HeroFragmentTips=require(
"ui.itemsTipsUI.soul.HeroFragmentTips")ArmInfoTips=require("ui.itemsTipsUI.arm.ArmInfoTips")AwakeFragmentPanel=require(
"ui.itemsTipsUI.awakeFragment.AwakeFragmentPanel")AwakeInfoTips=require("ui.itemsTipsUI.awake.AwakeInfoTips")
GodFragmentPanel=require("ui.itemsTipsUI.godFragment.GodFragmentPanel")function ctor(self,options,...)super.ctor(self,
options)self:_initLayout(options.item,options.isShowInfoTips,options.isNotOpenOtherModule)end local function _isTMMode(
self)if self._isTM~=nil then return self._isTM==true end local ok,tmCtx=pcall(require,"core.TMContext")if ok and type(
tmCtx)=="table"and type(tmCtx.isActive)=="function"then return tmCtx.isActive()end local gTbl=rawget(_G,"g")return(type(
gTbl)=="table"and gTbl.isTM==true)or rawget(_G,"IS_IN_TM")==true end local function _resolveTipClassKey(self,item)local
ic=g.itemConsts local t=item.tempItemType if t==ic.ITEM_TYPE_DIRECT then return(item.dbItem.is_able_preview==1)and
"ItemViewTips"or"ItemTips",false elseif t==ic.ITEM_TYPE_NORMAL or t==ic.ITEM_TYPE_RANDGIFT or t==ic.ITEM_TYPE_YANWU_FRAGMENT
or t==ic.ITEM_TYPE_VIRTUAL or t==ic.ITEM_TYPE_SOUL_STONE_FRAGMENT or t==ic.ITEM_TYPE_SOUL_JADE_FRAGMENT or(_isTMMode(
self)and t==ic.ITEM_TYPE_TIME_MACHINE_WARE_HOUSE)then return"ItemTips",false elseif t==ic.ITEM_TYPE_ARM or t==ic.ITEM_TYPE_TREASURE
then if item.dbItem.if_exp==1 then return"ItemTips",false end return"ArmInfoTips",true elseif t==ic.ITEM_TYPE_FRAGMENT
or t==ic.ITEM_TYPE_TREASUREFRAGMENT then return"ArmFragmentTips",true elseif t==ic.ITEM_TYPE_AWAKE_FRAGMENT then return
"AwakeFragmentPanel",true elseif t==ic.ITEM_TYPE_AWAKE then return"AwakeInfoTips",true elseif t==ic.ITEM_TYPE_GOD_FRAGMENT
then return"GodFragmentPanel",true end return nil,false end function _initLayout(self,item,isShowInfoTips,
isNotOpenOtherModule)self.tip=nil if isShowInfoTips==false then self:defaultShow(item)return end local clsKey,
passNotOpen=_resolveTipClassKey(self,item)if clsKey then local opts={item=item,closeCb=self.close,closeCbParam=self}if
passNotOpen then opts.isNotOpenOtherModule=isNotOpenOtherModule end self.tip=self[clsKey]:new(opts)else Logger.showWarning(
"item.tempItemType有错了，没有找到")end if self.tip then self:addChild(self.tip)self:setSize(self.tip:getSize())end end function
defaultShow(self,item)self._ui=g.baseJsonUI:new("UI_itemPop")self:addChild(self._ui)local _container=self._ui:getUIByName(
"Image_itemPopBg")local lastY=0 local temp=self._ui:getUIByName("Label_intro")if item.dbItem.des~=nil and item.dbItem.des
~=""then local width=_container:getSize().width-temp:getPositionX()*2 temp:setText(item.dbItem.des)local fontSize=temp:getFontSize()
width=math.floor(width/fontSize)*fontSize local size=temp:getContentSize()local height=math.ceil(size.width/width)*size.height
temp:setSize(CCSize(width,height))temp:ignoreContentAdaptWithSize(false)lastY=temp:getPositionY()+temp:getSize().height+
10 else temp:setText(" ")lastY=temp:getPositionY()end temp=self._ui:getUIByName("Label_shuXing")if item.dbItem.base_ids
and#item.dbItem.base_ids>0 then temp:setText(self:_groupAttrDes(item.dbItem.base_ids))temp:setPosition(ccp(temp:getPositionX(),
lastY))lastY=lastY+temp:getSize().height else temp:setText(" ")end local _icon=self:getPriceIconFactory():createIconById(
g.priceTypeConst.ITEM,item.templateId,1,g.priceTypeConst.TYPE_3,false,g.priceTypeConst.TIPS_TYPE_NONE)_container:addChild(
_icon)_icon:setPosition(ccp(30,lastY))temp=self._ui:getUIByName("Label_level")if item.dbItem.require_level then temp:setText(
string.format(lang("zyl_16"),item.dbItem.require_level))temp:setPosition(ccp(temp:getPositionX(),lastY+10))else temp:setText(
" ")end lastY=lastY+20+temp:getSize().height temp=self._ui:getUIByName("Label_name")temp:setText(item.dbItem.name)temp:setPosition(
ccp(temp:getPositionX(),lastY))_container:setSize(CCSize(_container:getSize().width,_icon:getPositionY()+_icon:getSize().height
+20))self:setSize(_container:getSize())end function _groupAttrDes(self,tb)if tb==nil then return" "end local parts={}for
_,temp in ipairs(tb)do local name=g.databaseManager.affixReader:getAffixNameById(temp[1])table.insert(parts,string.format(
"%s %d",name,temp[2]))end return table.concat(parts,"\n")end function dispose(self)if self.tip then self.tip:dispose()
self.tip=nil end end end end,true)_R("ui/commonTipsUI/TemplateMonsterTipsUI",function(...)module(...,_SU
"commonTipsUI.BaseTemplateEquipTipsUI",_PS)_M=getfenv(1)function ctor(a,b,...)super.ctor(a,b)a:_initLayout(b.id)end
function _initLayout(a,b)local c=g.databaseManager.monsterReader:getRowById(b)a:_populateEntityPopCard({jsonName=
"UI_fuben2_enemyIntro",bgName="Image_enemy",priceType=g.priceTypeConst.MONSTER,entityId=b,iconY=62,labels={
Label_enemyName=c.name,Label_enemyLevel=string.format("LV.%d",c.lv),Label_enemyIntro=c.show_brief,},})end end)_R(
"ui/commonTipsUI/TemplateNormalTipsUI",function(...)module(...,_SU"commonTipsUI.BaseTemplateEquipTipsUI",_PS)_M=getfenv(
1)function ctor(a,b)super.ctor(a)a._priceType=b.rewardType a:_initLayout(b.rewardType,b.num)end function _initLayout(a,b,
c)local d=a:_mountJsonUI("UI_Tips_Item","_layout")a._img_icon=d:getUIByName("Image_icon")a._lb_name=d:getUIByName(
"Label_name")a._lb_own=d:getUIByName("Label_own")a._lb_num=d:getUIByName("Label_ownNum")a._lb_info=d:getUIByName(
"Label_describe")a._lb_title=d:getUIByName("Label_title")a._lb_title:setText(lang("zyl_15"))d:setTouchEnabled(false)a:_setItemInfo()
end function _createTabEvent(a)return{Button_close=function()a:close()end}end function _setItemInfo(a)local b=g.priceIconFactory
a._lb_name:setText(b:getPriceNameByTypeAndID(a._priceType,0))a._lb_info:setText(b:getPriceDesByType(a._priceType))local
c,d=g.spendManager:checkIsEnoughByInfo(a._priceType,0,false)a._lb_num:setText(d)a._lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(
b:getPriceQualityByTypeAndID(a._priceType,0))))a:_addItemIcon()end function _addItemIcon(a)if a._itemIcon~=nil then a._img_icon:removeChild(
a._itemIcon)a._itemIcon=nil end a._itemIcon=g.priceIconFactory:createIconById(a._priceType,0,1,g.priceTypeConst.TYPE_5,
false)a._img_icon:addChild(a._itemIcon)end end)_R("ui/commonTipsUI/TemplateSkillTipsUI",function()return function(...)
module(...,seeall("ui.commonTipsUI.BaseTemplateEquipTipsUI"),package.seeall)_M=getfenv(1)function ctor(self,data)self.record
=data[1]self.heroInfo=data[2]self:initLayout()end function initLayout(self)self:_mountJsonUI("UI_heroFormation_tips",
"ui")self.bg=self.ui:getUIByName("Image_bg")local NAMEX,FONT_SIZE=50,22 local record=self.record local iconSuffix=(
record["type"]==1 and"public_icon_nu.png")or(record["type"]==2 and"public_icon_pu.png")or nil local img=ImageView:create()
img:loadTexture(iconSuffix and(g.resPathConst.PublicSourceIcon..iconSuffix)or nil)self:addChild(img)img:setAnchorPoint(
ccp(0,0.5))local label=self:_creatLabelName(ccc3(0xff,0xea,0),record.name,FONT_SIZE,ccp(0,1))self:addChild(label)local
desc=(self.heroInfo and self.heroInfo:isDarkGoldMax()and record.type==1)and self:getDarkGoldHeroJointSkillDes(record)or
self:getSkillDes(record)self._desclabel=self:_creatLabelDes(string.format("<tp=1,c=fee5b7,fs=22,><>%s@|",desc),self:getSize().width
-NAMEX-15)self:addChild(self._desclabel)local lastY=self._desclabel:getTextHeight()+5 self._desclabel:setPosition(ccp(
NAMEX,lastY))lastY=lastY+label:getSize().height+5 label:setPosition(ccp(NAMEX,lastY))img:setPositionX(7)img:setPositionY(
lastY-FONT_SIZE/2)local finalSize=CCSize(self:getSize().width,lastY+17)self:setSize(finalSize)self.bg:setSize(finalSize)
end function getSkillValue(self,str,skill_id)local fun=loadstring(string.format(
"function fun(level,hero_level,hero_progress_level) local data %s return data end return fun",str))()if self.heroInfo
then return fun(self.heroInfo:getSkillLevel(skill_id),self.heroInfo["level"],self.heroInfo["evolve_level"])end return
fun(1,1,0)end local function _isTMMode(self)if self._isTM~=nil then return self._isTM==true end local ok,tmCtx=pcall(
require,"core.TMContext")if ok and type(tmCtx)=="table"and type(tmCtx.isActive)=="function"then return tmCtx.isActive()
end local gTbl=rawget(_G,"g")return(type(gTbl)=="table"and gTbl.isTM==true)or rawget(_G,"IS_IN_TM")==true end local
function _isOtherHero(heroInfo)if not heroInfo then return false end if type(heroInfo._NAME)=="string"and string.find(
heroInfo._NAME,"heroOther",1,true)then return true end return heroInfo.userInfo~=nil end local function _isOwnHero(self,
mainData)if not self.heroInfo or _isOtherHero(self.heroInfo)then return false end local herosData=mainData and mainData.herosData
if not(herosData and type(herosData.getHeroInfo)=="function")then return false end local ownHero=herosData:getHeroInfo(
self.heroInfo.hid)if ownHero==nil then return false end if ownHero~=self.heroInfo and type(ownHero)=="table"and ownHero.hid
~=nil then return false end return true end function getHeroDressStoryValue(self,record)local mainData=self:getMainData()
if not _isOwnHero(self,mainData)then return 0 end local gTbl=rawget(_G,"g")local dressStoryMgr=nil if _isTMMode(self)
then dressStoryMgr=gTbl and gTbl.heroDressStoryManager_TM or nil else dressStoryMgr=gTbl and gTbl.heroDressStoryManager
or nil end local dressId=self.heroInfo.record and self.heroInfo.record.heroStory_dress_id if not(dressStoryMgr and
dressId and record)then return 0 end if record.type==1 then return dressStoryMgr:getDressAngerBuff(dressId)elseif record.type
==2 then return dressStoryMgr:getDressAttackBuff(dressId)end return 0 end function getBrightBookValue(self,record)if
_isTMMode(self)then return 0 end local mainData=self:getMainData()local brightBookData=mainData and mainData.fashionBrightBookData
if not brightBookData or not _isOwnHero(self,mainData)or not self.heroInfo.isProtagonist or not record then return 0 end
if record.type==1 then return brightBookData:getBrightBookAngerBuff()elseif record.type==2 then return brightBookData:getBrightBookAttackBuff()
end return 0 end function getSkillDes(self,record)local firstBonus=self:getHeroDressStoryValue(record)+self:getBrightBookValue(
record)return self:_replaceSkillDescPlaceholders(record,firstBonus,0)end function getDarkGoldHeroJointSkillDes(self,
record)local mainData=self:getMainData()local jointSkillData=(not _isTMMode(self))and _isOwnHero(self,mainData)and
mainData and mainData.jointSkillData or nil local jointSkillItem=jointSkillData and self.heroInfo and jointSkillData:getJointSkillItem2(
self.heroInfo.htid)or nil if not(jointSkillItem and jointSkillItem.isActivate and jointSkillItem.progress_rank)then
return self:getSkillDes(record)end local increment,dmgType=jointSkillItem:getAngryAtkUp()local angryAtk for _,v in
ipairs(record.attribute_init)do if v[1]==dmgType then angryAtk=v[2]break end end if not angryAtk then Logger.showFatal(
string.format("未找到伤害类型%s",dmgType))end angryAtk=angryAtk+increment local des=string.gsub(record["desc"],"%[data1%]",
angryAtk/100+self:getHeroDressStoryValue(record)+self:getBrightBookValue(record))local perStr=record["des_replace2"][1]
if perStr then local per=loadstring(string.format("local data2;%s;return data2",perStr))()local perUp=jointSkillItem:getPercentageUp()
if perUp and perUp>0 then per=per+perUp/100 end des=string.gsub(des,"%[data2%]",per)end for index,str in ipairs(record[
"des_replace"])do des=string.gsub(des,"%[data"..index.."%]",self:getSkillValue(str,record["id"]))end return des end end
end,true)_R("ui/directRecharge/BaseDirectRechargePanel",function(...)module(...,_SU"BasePanel",_PS)_M=getfenv(1)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"DirectRechargeCell=_RU"directRecharge.DirectRechargeCell"
_closeOnVoucherCb=false function _mountRechargeJson(a,b)a._panel=g.baseJsonUI:new(b)a:addWidget(a._panel)a:initWidgetVariables(
a._panel)a._panel:addEvent(a:createTabEvent())a._panel:addTouchBeginSoundMap(a:createTabSound())end function
_createBenefitAdapter(a,b)local c=a.ListViewWithBaseCellAdapter:new()c:regUI(b,nil,100,5,1,100,0)c:regCellCreater(a._cellBenefitCreater,
a)return c end function _cellBenefitCreater(a)local b=a._isTM and"DirectRechargeCell_TM"or"DirectRechargeCell"local c=a._listViewAdapter:getCellByCellTypeFromPool(
b)if c~=nil then return c end c=a.DirectRechargeCell:new()if a._isTM~=nil then c._isTM=a._isTM end c:setCellType(b)
return c end function _refreshRechargeSlot(a,b,c,d,e,f,h,i)f:setTitleText(string.format(lang("translate_331"),b[
"displayprice"]))if b["limitisnum"]==0 then d:setVisible(false)else e:setText(string.format("%s/%s",c,b["limitisnum"]))
local j=(c>=b["limitisnum"])if i~=nil then f:setVisible(not j)i:setVisible(j)elseif j then f:setTouchEnabled(false)g.util:shader(
f,1,true)f:setTitleText(lang("ui_3772"))else f:setTouchEnabled(true)g.util:shader(f,0,true)end end h:resetData(b[
"reward"])end function setPyOffSet(a,b,c)c=c or a.ListView_show if b>0 and b<4 then c:setPositionX(-(b*105/2))end end
function _removeNoteSafe(a,b)if hasNotification(b,a)then removeNotification(b,a)end end function _executeRechargeBuy(a,b,
c,d)local e=b[g.SDKUtil.getPL()]local f if a._isTM then local h=(g._baseServices and g._baseServices.databaseManager)or
rawget(g,"databaseManager")or g.databaseManager f=(h and h.payReader)or a:getDbManager().payReader else f=g.databaseManager.payReader
end local i=f:getRowById(e)if not a._isTM then local j=a:getMainData().bagData if j:getNumByTempId(i.moneytransferticket)
>0 then if a.method then a:useVoucher(a.method,d)end return end if a.clickBuyBtn then return end a.clickBuyBtn=true end
g.SDKUtil.pay(tostring(i.id),tostring(i.consume_money),"04",i.title,i.currency_name,i.des,{a.buy_type,c,e})a.clickBuyBtn=false end function
useVoucher(a,b,c)local function d(b,c)if a.methodFun then a.methodFun(b,c)if a._closeOnVoucherCb then a:close()end end
end g.network:sendMsg(b,d,c)end end)_R("ui/directRecharge/DirectRechargeCell",function(...)module(...,_SU
"BaseListViewCell",_PS)_B(_M,"ctor",223,"setData",2506)function createIcon(a,b)if a._icon==nil then local c=g.priceTypeConst.TYPE_5
a._icon=a:getPriceIconFactory():createIconByTable(b,c,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a:addChild(a._icon)
a._icon:setPosition(ccp(0,0))else a._icon:removeFromParentAndCleanup(true)a._icon=nil a:createIcon(b,false)end end _B(_M,
"dispose",3070)end)_R("ui/directRecharge/SuperMapBrawlDirectRechargePanel",function(...)module(...,_SU
"directRecharge.SuperMapDirectRechargePanel",_PS)function getName(a)return g.panelNameConst.superMapBrawlDirectRechargePanel
end end)_R("ui/directRecharge/SuperMapDirectRecharge2Panel",function(...)module(...,_SU
"directRecharge.BaseDirectRechargePanel",_PS)_M=getfenv(1)TabButtonList=_RU"TabButtonList"SuperMapMapProxy=_RM
"superMap.mapView.mapProxy.SuperMapMapProxy"function dispose(a)a:_removeNoter()if a._icon then a._icon:removeFromParentAndCleanup(
true)a._icon=nil end super.dispose(a)end function ctor(a,b,c)super.ctor(a,b,c)a._isTM=(g.isTM==true)or(rawget(_G,
"IS_IN_TM")==true)local d=a._isTM and"game.game_TM.modules_TM.superMap.mapView.mapProxy.SuperMapMapProxy"or
"game.modules.superMap.mapView.mapProxy.SuperMapMapProxy"a._proxy=require(d):ins()a.id=1 a.id2=2 a.id3="3"local e=(a._isTM
and g.netConst_TM)or g.netConst a.method=e.CS_CROSSGUILDWAR_USEVOUCHER a.methodFun=function()print("使用代金券回调")end a.buy_type
=a._isTM and 27 or 10 a:initLayout()a:onRefreshView()a:_addNoter()a:setOutSideClose(true)end function onRefreshView(a)a.clickBuyBtn=false a:initData()
a:initData2()a:initClanData()end function onRefreshClanView(a)a.clickBuyBtn=false a:initClanData()end function _addNoter(a)local b=a:getNoteConst()
regNotification(b.NOTE_DIRECT_RECHARGE_REFRESH,a.onRefreshView,a)regNotification(b.NOTE_CLANGIFT_DIRECT_RECHARGE_REFRESH,
a.onRefreshClanView,a)end function _removeNoter(a)local b=a:getNoteConst()a:_removeNoteSafe(b.NOTE_DIRECT_RECHARGE_REFRESH)
a:_removeNoteSafe(b.NOTE_CLANGIFT_DIRECT_RECHARGE_REFRESH)end function initLayout(a)a:_mountRechargeJson(a._isTM and
"UI_current_recharge2_tm"or"UI_current_recharge2")a.tabButtons=a.TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(
ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()a.showPanel
={a.Panel_more,a.Panel_person}a.tabButtons:setButtons({[a.Button_clan]=function()a:listButtonCallback(1)end,[a.Button_person]
=function()a:listButtonCallback(2)end,})a.tabButtons:setDefaultSelect(a.Button_clan)a:listButtonCallback(1)a:addFreeReward()
a._listViewAdapterMore=a:_createBenefitAdapter(a.ListView_showMore)a._listViewAdapter=a:_createBenefitAdapter(a.ListView_show)
a._listViewAdapter2=a:_createBenefitAdapter(a.ListView_show2)local f1=a._panel and a._panel:getUIByName("Label_freeDes")local f2=a._panel and a._panel:getUIByName("Label_freeDes_2")local f3=a._panel and a._panel:getUIByName("Label_freeDes_3")local cx=(f1 and f1:getPositionX())or 579 if f1 then f1:setFontSize(18)f1:setAnchorPoint(ccp(0.5,0.5))f1:setPosition(ccp(cx,66))end if f2 then f2:setFontSize(18)f2:setAnchorPoint(ccp(0.5,0.5))f2:setPosition(ccp(cx,42))end if f3 then f3:setFontSize(18)f3:setAnchorPoint(ccp(0.5,0.5))f3:setPosition(ccp(cx,18))end end function listButtonCallback(a,b)for c,d in ipairs(a.showPanel)
do d:setVisible(b==c)end end function addFreeReward(a)local b=a:getDbManager().directRechargReader:getRowById(a.id3).free_reward
if a._icon then a._icon:removeFromParentAndCleanup(true)a._icon=nil end if b and next(b)then a._icon=a:getPriceIconFactory():createIconByTable(
b[1],g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)a.Panel_pos:addChild(a._icon)local c=a._icon:getContentSize()
a._icon:setPosition(ccp(-c.width/2,-c.height/2))end end function initData(a)local ibm=a:getMainData().superMapData and a:getMainData().superMapData.itemBuyNum
or{}a.buyNum=ibm[tostring(a.id)]or 0 local b=a:getDbManager().directRechargReader:getRowById(a.id)a.Label_des:setText(b[
"name_des"])a:_refreshRechargeSlot(b,a.buyNum,a.Panel_limit,a.Label_limit,a.Button_buy,a._listViewAdapter,a.Image_buy_1)
end function initData2(a)local ibm=a:getMainData().superMapData and a:getMainData().superMapData.itemBuyNum or{}a.buyNum2
=ibm[tostring(a.id2)]or 0 local b=a:getDbManager().directRechargReader:getRowById(a.id2)a:_refreshRechargeSlot(b,a.buyNum2,
a.Panel_limit2,a.Label_limit2,a.Button_buy2,a._listViewAdapter2,a.Image_buy_2)end function initClanData(a)local b=a:getMainData().superMapData
local c=b:getTotalGainNum(a.id3)local d=b:getGainedNum(a.id3)local e=b:getGiftDto(a.id3,"1")local f=a:getDbManager().directRechargReader:getRowById(
a.id3)a:_refreshRechargeSlot(f,c,a.Panel_more,a.Label_limitMore,a.Button_buyMore,a._listViewAdapterMore,a.Image_buy)a.Label_name:setText(
"")a.Label_name_des:setVisible(false)if e and e.uname then a.Label_name_des:setVisible(true)a.Label_name:setText(string.format(
"%s.s%d",e.uname,e.server_id%10000))g.util.addLabelStroke(a.Label_name,ccc3(0x82,0x3d,0x0f))end local h=(d<c)if h or c<f[
"limitisnum"]then a.Button_get:setVisible(true)a.Image_gain:setVisible(false)a.Button_get:setTouchEnabled(h)g.util:shader(
a.Button_get,h and 0 or 1,true)else a.Button_get:setVisible(false)a.Image_gain:setVisible(true)end end function
createTabEvent(a)return{Button_buyMore=function(...)a:onBuyClanGift(a.id3)end,Button_get=function(...)a:onGet()end,
Button_buy=function(...)a:onBuy(a.id)end,Button_buy2=function(...)a:onBuy(a.id2)end,}end _B(_M,"createTabSound",2287)
function onGet(a)local b=a:getMainData().superMapData if b:getGainedNum(a.id3)<b:getTotalGainNum(a.id3)then a._proxy:sendReceiveGuildGift(
a.id3,"1")end end function onBuy(a,b)b=tonumber(b)local c=a:getDbManager().directRechargReader:getRowById(b)a:_executeRechargeBuy(
c,b,{b})end function onBuyClanGift(a,b)a._proxy:sendTryBuyGuildGift(b,function()a:onBuy(b)end)end function getName(a)
return a:getPanelNameConst().superMapDirectRechargePanel end end)_R("ui/directRecharge/SuperMapDirectRechargePanel",
function(...)module(...,_SU"directRecharge.BaseDirectRechargePanel",_PS)_M=getfenv(1)_B(_M,"dispose",973)function ctor(a,
b,c)super.ctor(a,b,c)a.id=1 a.id2=2 local d=g.mainData.superMapData and g.mainData.superMapData.itemBuyNum or{}a.buyNum=
d[tostring(a.id)]or 0 a.buyNum2=d[tostring(a.id2)]or 0 a.method=g.netConst.CS_CROSSGUILDWAR_USEVOUCHER a.methodFun=
function()print("使用代金券回调")end a.buy_type=10 a:initLayout()a:initData()a:initData2()a:_addNoter()a:setOutSideClose(true)
end function _addNoter(a)regNotification(g.noteConst.NOTE_DIRECT_RECHARGE_REFRESH,a.buySuccessHandler,a)end function
_removeNoter(a)a:_removeNoteSafe(g.noteConst.NOTE_DIRECT_RECHARGE_REFRESH)end function initLayout(a)a:_mountRechargeJson(
"UI_current_recharge")a._listViewAdapter=a:_createBenefitAdapter(a.ListView_show)a._listViewAdapter2=a:_createBenefitAdapter(
a.ListView_show2)end function initData(a)local b=g.databaseManager.directRechargReader:getRowById(a.id)a.Label_des:setText(
b["name_des"])a:_refreshRechargeSlot(b,a.buyNum,a.Panel_limit,a.Label_limit,a.Button_buy,a._listViewAdapter,nil)end
function initData2(a)local b=g.databaseManager.directRechargReader:getRowById(a.id2)a:_refreshRechargeSlot(b,a.buyNum2,a.Panel_limit2,
a.Label_limit2,a.Button_buy2,a._listViewAdapter2,nil)end function createTabEvent(a)return{Button_buy=function(...)a:onBuy(
a.id)end,Button_buy2=function(...)a:onBuy(a.id2)end,}end _B(_M,"createTabSound",2287)function onBuy(a,b)local c=g.databaseManager.directRechargReader:getRowById(
b)a:_executeRechargeBuy(c,b,{b})end _B(_M,"buySuccessHandler",143)function getName(a)return g.panelNameConst.superMapDirectRechargePanel
end end)
