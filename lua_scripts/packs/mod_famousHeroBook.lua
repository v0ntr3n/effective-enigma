local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _RM=_P.rm local _RU=_P.ru
_R("game/modules/famousHeroBook/FamousHeroBookAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
FamousHeroBookItemAttr=_RM"famousHeroBook.FamousHeroBookItemAttr"
_B(_M,"ctor",3268,"initLayout",3884)
function addDataToUI(a)
a:removeItem()
a.famousHeroBookItemAttr=FamousHeroBookItemAttr:new()
a.famousHeroBookItemAttr:setData()
a.listView:pushBackCustomItem(a.famousHeroBookItemAttr)
end
_B(_M,"removeItem",1305)
function getName(a)return g.panelNameConst.famousHeroBookAttrPanel end end)
_R("game/modules/famousHeroBook/FamousHeroBookIcon",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",3468,"initlayout",6514)
function setData(a,b)
super.setData(a,b)
if not b then
return
end
a.data=b
if a._icon==nil then
a._icon=g.priceIconFactory:createIconById(g.priceTypeConst.HERO,b.prototype_id,1,g.priceTypeConst.TYPE_5,false,
g.priceTypeConst.TIPS_TYPE_NONE,true,false,false,g.soundConst.SOUND_CHAT_SEND_BTN)
local c=g.databaseManager.heroReader:getInfoById(b.prototype_id)
local d=ccc3(g.qualityColourConst.getColourByQualityId(c.init_quality))
if a._icon.labelName then
a._icon.labelName:setColor(d)
end
a:addChild(a._icon)
if not g.famousHeroBookManager:hadHeroByPrototypeId(b.prototype_id)then
g.util:shader(a._icon,1,true)
a._icon.labelName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(0)))
end
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:setData(b)
end
end
function setSelected(a)
if not a.data then
return
end
if a.isSelect then return end
a.isSelect=true
a.image_hero:setVisible(true)
sendNotification(g.noteConst.NOTE_FAMOUS_HERO_BOOK_HERO_CHANGE,{book_id=a.data.id,htid=a.data.prototype_id})
end
_B(_M,"cancelSelected",1278,"dispose",224) end)
_R("game/modules/famousHeroBook/FamousHeroBookItemAttr",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152,"initLayout",6056,"createInstance",239)
function setData(a,b)
a.items={}
local c=0
local d=g.famousHeroBookManager:getAllFamousHeroAttrMap()
for e,f in pairs(d)do
c=c+1
local h=a:createItem(e,f)
a.panel:addChild(h)
a.items[c]=h
end
local i=c
a:setSize(CCSize(a.panel:getSize().width,50*(i+1)))
for j,k in ipairs(a.items)do
k:setPosition(ccp(0,-50*j))
end
a.panel:setPosition(ccp(0,50*i))
end
function createItem(a,b,c)
local d=g.databaseManager.affixReader
local e=ccc3(0x2f,0xf1,0x35)
local f=Layout:create()
f:setSize(CCSizeMake(100,50))
local h=Label:create()
h:setFontSize(22)
h:setColor(e)
h:setAnchorPoint(ccp(0,0))
h:setPosition(ccp(100,0))
h:setText(lang("translate_1060")..d:getName(b))
f:addChild(h)
local i=string.format("+%s",d:getShowValue(b,c))
local j=Label:create()
j:setFontSize(22)
j:setColor(e)
j:setAnchorPoint(ccp(0,0))
j:setPosition(ccp(380,0))
j:setText(i)
f:addChild(j)
return f
end end)
_R("game/modules/famousHeroBook/FamousHeroBookPanel",function(...) module(...,_SU"BaseUI",_PS)
FamousHeroBookIcon=_RM"famousHeroBook.FamousHeroBookIcon"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LihuiSprite=_RU"lihui.LihuiSprite"
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"ctor",5015)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_famousHero_book_comp")
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.listView_hero=a.panel:getUIByName("ListView_hero")
a.listView_hero_init_pos=ccp(a.listView_hero:getPosition())
a.listView_attr=a.panel:getUIByName("ListView_attr")
a.panel_hero=a.panel:getUIByName("Panel_hero")
a.label_name=a.panel:getUIByName("Label_name")
a.image_country=a.panel:getUIByName("Image_country")
a.image_career=a.panel:getUIByName("Image_career")
a.panel_career=a.panel:getUIByName("Panel_career")
a.button_qiehuan=a.panel:getUIByName("Button_hero")
a.button_attr=a.panel:getUIByName("Button_attr")
end
function refreshUI(a)
local b=g.famousHeroBookManager:getHeroDBData()
local c=100
local d=20
local e=#b
local f=a.listView_hero_init_pos.x+(850*0.5)-(c*e+d*(e-1))*0.5
a.listView_hero:setPositionX(math.max(f,a.listView_hero_init_pos.x))
a._listViewAdapter:resetData(b)
a._listViewAdapter:setCellNeedAddTouchEvent(true)
g.util:performWithDelay(a,function(...)
a._listViewAdapter:selectedIndex(1,false)
end,0)
end
function refreshAttr(a)
a.listView_attr:removeAllItems()
local b=g.famousHeroBookManager:getHeroDBData()[a.book_id]
if b.attr_base and(#b.attr_base>0)then
local c=lang("translate_2855")
for d,e in ipairs(b.attr_base)do
local f=e[1]
local h=e[2]
local i=g.databaseManager.affixReader:getAffixNameById(f)
local j=g.databaseManager.affixReader:getShowValue(f,h)
c=c..string.format("<tp=1,c=00ff00,fs=22,>%s@|"," "..i.."+"..j)
end
c="<>"..c
local k=a:_creatLabelDes(c)
a.listView_attr:pushBackCustomItem(k)
end
local l=b.attr_num
for m=1,l do
local n=b["condition_type"..m]
local o=b["condition_num"..m]
local p=b["attr"..m]
local q=a:getAttrAddStr(n,o,p)
local r=a:_creatLabelDes(q)
a.listView_attr:pushBackCustomItem(r)
end
end
function getAttrAddStr(a,b,c,d)
local e=""
if b==1 then
e=string.format(lang("translate_1403"),c)
elseif b==2 then
e=string.format(lang("translate_2856"),c)
elseif b==3 then
local f=""
local h=c
f=string.format(lang("translate_864"),h)
e=string.format(lang("translate_2857"),f)
elseif b==4 then
local i=""
local j=c
local k=math.floor(j/5)
local l=j%5
i=string.format(lang("translate_1037"),k,l)
e=string.format(lang("translate_2858"),i)
elseif b==5 then
local m=""
local n=c
local o=math.floor(n/8)
local p=n%8
m=string.format(lang("translate_2457"),o,p)
e=string.format(lang("translate_2859"),m)
elseif b==6 then
local q=""
local r=c
local s=math.floor(r/8)
local t=r%8
q=string.format(lang("translate_2457"),s,t)
e=string.format(lang("translate_2860"),q)
elseif b==7 then
local u=""
local v=c
local w=math.floor(v/8)
local x=v%8
u=string.format(lang("translate_2457"),w,x)
e=string.format(lang("translate_2861"),u)
end
local y=a:unlockAttr(b,c)
local z=y and"42cd46"or"bfa275"
e=y and""or e
e=e..string.format(lang("translate_2862"),z)
for A,B in ipairs(d)do
local C=B[1]
local D=B[2]
local E=g.databaseManager.affixReader:getAffixNameById(C)
local F=g.databaseManager.affixReader:getShowValue(C,D)
e=e..string.format("<tp=1,c=%s,fs=22,>%s@|",z,(A>1 and"，"or"")..E.."+"..F)
end
return"<>"..e
end
function unlockAttr(a,b,c)
if b==1 then
local d=0
for e,f in ipairs(a.hero_list)do
d=math.max(d,f.level)
end
if d>=c then
return true
end
elseif b==2 then
local g=0
for h,i in ipairs(a.hero_list)do
g=math.max(g,i.evolve_level)
end
if g>=c then
return true
end
elseif b==3 then
local j=0
for k,l in ipairs(a.hero_list)do
j=math.max(j,l.upgrade_level)
end
if j>=c then
return true
end
elseif b==4 then
local m=0
for n,o in ipairs(a.hero_list)do
m=math.max(m,o.awake_rank*5+o.awake_level)
end
if m>=c then
return true
end
elseif b==5 then
local p=0
for q,r in ipairs(a.hero_list)do
p=math.max(p,r.gold_rank*8+r.gold_level)
end
if p>=c then
return true
end
elseif b==6 then
local s=0
for t,u in ipairs(a.hero_list)do
s=math.max(s,u.darkGold_rank*8+u.darkGold_level)
end
if s>=c then
return true
end
elseif b==7 then
local v=0
for w,x in ipairs(a.hero_list)do
v=math.max(v,x.purpleGold_rank*8+x.purpleGold_level)
end
if v>=c then
return true
end
end
return false
end
function heroChange(a,b)
a.htid=b.data.htid
a.book_id=b.data.book_id
a.record=g.databaseManager.heroReader:getRowById(a.htid)
a.hero_list=g.mainData.herosData:getHeroInfoListByPrototypeId(a.htid)
if not g.famousHeroBookManager:hadHeroByPrototypeId(a.htid)then
a.button_qiehuan:loadTextureNormal("jsonUI/publicSource/button/public_button_lihui.png")
a.hero_isLihui=false
end
a:refreshHeroView()
end
function refreshName(a)
local b=ccc3(g.qualityColourConst.getColourByQualityId(a.record.init_quality))
a.label_name:setText(a.record.name)
a.label_name:setColor(b)
end
function refreshHeroView(a)
a:refreshName()
a:setCareerIcon()
a:setCountryIcon()
a:removeHeroArmature()
if a.hero_isLihui then
a:addLihuiSprite()
else
a:addArmature()
end
a:refreshAttr()
end
function setCareerIcon(a)
if(a.record["career"])then
local b=string.format("%scareer/career_%s.png",g.resPathConst.GameImage,a.record["career"])
a.image_career:loadTexture(b)
a.image_career:setVisible(true)
else
a.image_career:setVisible(false)
end
end
function setCountryIcon(a)
if(a.record["country"])then
local b=string.format("%scountry/country_%s.png",g.resPathConst.GameImage,a.record["country"])
a.image_country:loadTexture(b)
a.image_country:setVisible(true)
else
a.image_country:setVisible(false)
end
end
function addLihuiSprite(a)
a.armature=LihuiSprite:new()
a.armature:setId(a.record.lh_id)
a.panel_hero:addChild(a.armature)
local b=g.famousHeroBookManager:getHeroDBData()[a.book_id]
if g.famousHeroBookManager:hadHeroByPrototypeId(b.prototype_id)then
a.armature:setGray(0)
else
a.armature:setGray(1)
end
a.armature:setPosition(ccp(165,12-50))
a.armature:setScale(0.75)
end
function addArmature(a)
local b=a.record
local c=g.databaseManager.heroModelReader:checkHasId(b["motion_id"])
local d=nil
if c then
d=g.databaseManager.heroModelReader:getRowById(b["motion_id"])["motion_effect"]
end
local e={type=g.modelConst.MT_NPC,id=id,npcData={},name=b["name"],lh_id=b["lh_id"],motion_id=b["motion_id"],is_scale=b["is_scale"],quality=b["quality"],heroInfo=b,motion_effect=d}
g.assetManager:loadRoleRes(b["motion_id"])
a.armature=g.actionDisplayManager:creatActionSprite(e)
a.armature:setPosition(ccp(165,12))
a.armature:setScale(1)
a.panel_hero:addNode(a.armature)
local f=g.famousHeroBookManager:getHeroDBData()[a.book_id]
if g.famousHeroBookManager:hadHeroByPrototypeId(f.prototype_id)then
a.armature:setGray(true)
else
a.armature:setGray(false)
end
end
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_hero,FamousHeroBookIcon,120,1,1,120,0)
end
function createEventTable(a)
local b={}
b["Button_attr"]=function()a:onButtonAttr()end
b["Button_hero"]=function()a:onButtonQieHuan()end
b["Button_hero_info"]=function()g.moduleManager.open(g.panelNameConst.heroInfoTips,{hid=a.htid})end
return b
end
function onButtonAttr(a)g.moduleManager.open(g.panelNameConst.famousHeroBookAttrPanel)end
function onButtonQieHuan(a)
if not g.famousHeroBookManager:hadHeroByPrototypeId(a.htid)then
g.alertSuspend:showAlert(lang("translate_2863"))
return
end
a.hero_isLihui=not a.hero_isLihui
if(a.hero_isLihui)then
a.button_qiehuan:loadTextureNormal("jsonUI/publicSource/button/public_button_xiaoren.png")
else
a.button_qiehuan:loadTextureNormal("jsonUI/publicSource/button/public_button_lihui.png")
end
a:refreshHeroView()
end
function createTabSound(a)
local b={}
b["Button_attr"]=2
b["Button_hero"]=2
b["Button_hero_info"]=2
return b
end
_B(_M,"initButtonQiehuan",4766,"createInstance",239)
function _creatLabelDes(a,b)
local c,d=g.richTextUtil:hypertextToTable(b)
local e=""
for f,h in ipairs(c)do
e=e..h.text
end
local i=Label:create()
i:setVisible(false)
i:setText(e)
i:setFontSize(22)
i:setFontName("FZDHTJW--GB1-0")
local j=i:getSize()
local k=math.ceil(j.width/410)
local l=k*22+5
a:addChild(i)
local m=g.richTextUtil:createRichTextFromTable(c,CCSize(410,l),d)
m:setAnchorPoint(ccp(0,0))
i:removeFromParentAndCleanup(true)
return m
end
function addNote(a)
if not hasNotification(g.noteConst.NOTE_FAMOUS_HERO_BOOK_HERO_CHANGE,a)then
regNotification(g.noteConst.NOTE_FAMOUS_HERO_BOOK_HERO_CHANGE,a.heroChange,a)
end
end
function removeNote(a)
if hasNotification(g.noteConst.NOTE_FAMOUS_HERO_BOOK_HERO_CHANGE,a)then
removeNotification(g.noteConst.NOTE_FAMOUS_HERO_BOOK_HERO_CHANGE,a)
end
end
_B(_M,"removeHeroArmature",5156,"dispose",4051) end)
