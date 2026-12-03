local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/beautyToken/BeautyTokenListPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ListViewWithPageNavigatorAdapter=_RU"listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"
PageNavigator=_RU"PageNavigatorUI"
UIEffectUtil=_RU"UIEffectUtil"
BeautyTokenProxy=_RM"beautyToken.BeautyTokenProxy"
BeautyTokenCell=_RM"beautyToken.cell.BeautyTokenCell"
function getName(a)return g.panelNameConst.beautyTokenListPanel end
function dispose(a)
a:removeNoter()
a:removeRes()
if a._listViewAdapter then a._listViewAdapter:dispose()end
if a.effectSprite then
a.effectSprite:dispose()
a.effectSprite=nil
end
super.dispose(a)
end
function addNoter(a)
regNotification(g.noteConst.BEAUTY_TOKEN_FORGE_REFRESH,a.refreshPanel,a)
regNotification(g.noteConst.BEAUTY_TOKEN_UPGRADE_REFRESH,a.refreshPanel,a)
regNotification(g.noteConst.BEAUTY_TOKEN_STAR_REFRESH,a.refreshPanel,a)
end
function removeNoter(a)
if hasNotification(g.noteConst.BEAUTY_TOKEN_FORGE_REFRESH,a)then
removeNotification(g.noteConst.BEAUTY_TOKEN_FORGE_REFRESH,a)
end
if hasNotification(g.noteConst.BEAUTY_TOKEN_UPGRADE_REFRESH,a)then
removeNotification(g.noteConst.BEAUTY_TOKEN_UPGRADE_REFRESH,a)
end
if hasNotification(g.noteConst.BEAUTY_TOKEN_STAR_REFRESH,a)then
removeNotification(g.noteConst.BEAUTY_TOKEN_STAR_REFRESH,a)
end
end
function ctor(a,b,c)
super.ctor(a)
a.arg=c
a.proxy=BeautyTokenProxy:ins()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
_B(_M,"dataReady",2358,"loadRes",2,"removeRes",2)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_beauty_keepsake_list")
a:initWidgetVariables(a.panel)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:addEffect()
a:initPanel()
a:refreshPanel()
end
_B(_M,"createTabEvent",2599,"createTabSound",1920,"addEffect",36)
function initPanel(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_keepsake,nil,380,0,1)
a._listViewAdapter:regCellCreater(a.cellCreaterFunc,a)
end
function cellCreaterFunc(a)
local b=BeautyTokenCell:new()
b:setCellType("BeautyTokenCell")
return b
end
_B(_M,"refreshPanel",159)
function refreshListView(a)
local b={}
if a.arg.showAll then
local c=g.mainData.beautyTokenData:getAllTokenData()
for d,e in ipairs(c)do
local f={}
f.isShowAll=true
f.list_data=e
table.insert(b,f)
end
else
local h=g.mainData.beautyTokenData:getTokenListByBeautyId(a.arg.beauty_id)
for i,j in ipairs(h)do
local k={}
k.isShowAll=false
k.list_data=j
table.insert(b,k)
end
end
a._listViewAdapter:resetData(b)
end end)
_R("game/modules/beautyToken/BeautyTokenProxy",function(...) module(...,_SC"BaseProxy",_PS)
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.beautyTokenData}end
function sendForge(a,b)
g.network:sendMsg(
g.netConst.CS_BEAUTY_FORGE,
function(a,c)
b.forge=b.forge+1
if b:isForgeComplete()then
g.moduleManager.open(g.panelNameConst.beautyTokenForgeOkPanel,{data=b})
end
sendNotification(g.noteConst.BEAUTY_TOKEN_FORGE_REFRESH)
g.mainData.beautyTokenData:setCalculateFlag()
FormationTipUtil:showFcTip()
end,
{b.token_id}
)
end
function sendUpgrade(a,b)
g.network:sendMsg(
g.netConst.CS_BEAUTY_UPGRADE,
function(a,c)
b.upgrade=b.upgrade+1
sendNotification(g.noteConst.BEAUTY_TOKEN_UPGRADE_REFRESH)
g.mainData.beautyTokenData:setCalculateFlag()
FormationTipUtil:showFcTip()
end,
{b.token_id}
)
end
function sendStar(a,b)
g.network:sendMsg(
g.netConst.CS_BEAUTY_STAR,
function(a,c)
b.star=b.star+1
g.moduleManager.open(g.panelNameConst.beautyTokenStarOkPanel,{data=b})
sendNotification(g.noteConst.BEAUTY_TOKEN_STAR_REFRESH)
g.mainData.beautyTokenData:setCalculateFlag()
FormationTipUtil:showFcTip()
end,
{b.token_id}
)
end
function sendUpQuality(a,b)
g.network:sendMsg(
g.netConst.CS_BEAUTY_QUALITY,
function(a,c)
local d=b:getCurQuality()
b.up_quality_num=b.up_quality_num+1
local e=b:getCurQuality()
if e>d then
g.moduleManager.open(g.panelNameConst.beautyTokenQualityOkPanel,{data=b})
end
sendNotification(g.noteConst.BEAUTY_TOKEN_QUALITY_REFRESH)
g.mainData.beautyTokenData:setCalculateFlag()
FormationTipUtil:showFcTip()
end,
{b.token_id}
)
end
_B(_M,"getTokenListData",37,"getAttrValue",4230)
function getForgeChangeListData(a,b,c)
local d=(c and{c}or{tonumber(b.forge)})[1]
local e=d+1
local f=b.attrDto:getForgeAttrData(d)
local g=b.token_lvDb["make_attr"..e]
local h={}
local i={}
for j,k in ipairs(f)do
i[k.id]=k.value
end
local l={}
for m,n in ipairs(g)do
l[n[1]]=n[2]
end
for o,p in ipairs(g)do
local q={}
if i[p[1]]then
q.id=p[1]
q.curValue=i[p[1]]
q.nextValue=i[p[1]]+a:getAttrValue(p[1],p[2])
q.addValue=a:getAttrValue(p[1],p[2])
else
q.id=p[1]
q.curValue=0
q.nextValue=0+a:getAttrValue(p[1],p[2])
q.addValue=a:getAttrValue(p[1],p[2])
end
table.insert(h,q)
end
for r,s in pairs(i)do
if not l[r]then
local t={}
t.id=r
t.curValue=s
t.nextValue=s
t.addValue=0
table.insert(h,t)
end
end
table.sort(h,function(a,b)
return a.id<b.id
end)
return h
end
function getUpgradeChangeListData(a,b,c)
local d=(c and{c}or{tonumber(b.upgrade)})[1]
local e=d+1
local f=b.attrDto:getUpgradeAttrData(d)
local g=b.token_lvDb["upgrade_attr"..e]
local h={}
local i={}
for j,k in ipairs(f)do
i[k.id]=k.value
end
local l={}
for m,n in ipairs(g)do
l[n[1]]=n[2]
end
for o,p in ipairs(g)do
local q={}
if i[p[1]]then
q.id=p[1]
q.curValue=i[p[1]]
q.nextValue=i[p[1]]+a:getAttrValue(p[1],p[2])
q.addValue=a:getAttrValue(p[1],p[2])
else
q.id=p[1]
q.curValue=0
q.nextValue=0+a:getAttrValue(p[1],p[2])
q.addValue=a:getAttrValue(p[1],p[2])
end
table.insert(h,q)
end
for r,s in pairs(i)do
if not l[r]then
local t={}
t.id=r
t.curValue=s
t.nextValue=s
t.addValue=0
table.insert(h,t)
end
end
table.sort(h,function(a,b)
return a.id<b.id
end)
return h
end
function getMaxUpgradeChangeListData(a,b)
local c=b.upgrade
local d=b.attrDto:getUpgradeAttrData(c)
local e={}
for f,g in ipairs(d)do
local h={}
h.id=g.id
h.curValue=g.value
h.addValue=nil
table.insert(e,h)
end
table.sort(e,function(a,b)
return a.id<b.id
end)
return e
end
function getStarChangeListData(a,b,c)
local d=(c and{c}or{tonumber(b.star)})[1]
local e=d+1
local f=b.attrDto:getStarAttrData(d)
local g=b.token_lvDb["star_attr"..e]
local h={}
local i={}
for j,k in ipairs(f)do
i[k.id]=k.value
end
local l={}
for m,n in ipairs(g)do
l[n[1]]=n[2]
end
for o,p in ipairs(g)do
local q={}
if i[p[1]]then
q.id=p[1]
q.curValue=i[p[1]]
q.nextValue=i[p[1]]+a:getAttrValue(p[1],p[2])
q.addValue=a:getAttrValue(p[1],p[2])
else
q.id=p[1]
q.curValue=0
q.nextValue=0+a:getAttrValue(p[1],p[2])
q.addValue=a:getAttrValue(p[1],p[2])
end
table.insert(h,q)
end
for r,s in pairs(i)do
if not l[r]then
local t={}
t.id=r
t.curValue=s
t.nextValue=s
t.addValue=0
table.insert(h,t)
end
end
table.sort(h,function(a,b)
return a.id<b.id
end)
return h
end
function getMaxStarChangeListData(a,b)
local c=b.star
local d=b.attrDto:getStarAttrData(c)
local e={}
for f,g in ipairs(d)do
local h={}
h.id=g.id
h.curValue=g.value
h.nextValue=nil
table.insert(e,h)
end
table.sort(e,function(a,b)
return a.id<b.id
end)
return e
end
function getQualityChangeListData(a,b,c)
local d=(c and{c}or{tonumber(b.up_quality_num)})[1]
local e=d+1
local f=b.attrDto:getQualityAttrData(d)
local g=b.attrDto:getQualityAttrByTimes(e)
local h={}
local i={}
for j,k in ipairs(f)do
i[k.id]=k.value
end
local l={}
for m,n in ipairs(g)do
l[n[1]]=n[2]
end
for o,p in ipairs(g)do
local q={}
if i[p[1]]then
q.id=p[1]
q.curValue=i[p[1]]
q.nextValue=i[p[1]]+l[p[1]]
q.addValue=l[p[1]]
else
q.id=p[1]
q.curValue=0
q.nextValue=l[p[1]]
q.addValue=l[p[1]]
end
table.insert(h,q)
end
for r,s in pairs(i)do
if not l[r]then
local t={}
t.id=r
t.curValue=s
t.nextValue=s
t.addValue=0
table.insert(h,t)
end
end
table.sort(h,function(a,b)
return a.id<b.id
end)
return h
end
function getMaxQualityChangeListData(a,b)
local c=tonumber(b.up_quality_num)
local d=b.attrDto:getQualityAttrData(c)
local e={}
for f,g in ipairs(d)do
local h={}
h.id=g.id
h.curValue=g.value
h.nextValue=nil
table.insert(e,h)
end
table.sort(e,function(a,b)
return a.id<b.id
end)
return e
end
function getAllTokenAllAttr(a,b)
local c=g.mainData.beautyTokenData:getAllTokenData()
local d={}
for e,f in ipairs(c)do
local h=f.attrDto:getBaseAttrData()
for i,j in ipairs(h)do
if d[j.id]then
d[j.id]=d[j.id]+j.value
else
d[j.id]=j.value
end
end
end
local k={}
for l,m in pairs(d)do
table.insert(k,{id=l,value=m})
end
table.sort(k,function(a,b)
return a.id<b.id
end)
return k or{}
end
function getAllStarAttrData(a)
local b=g.mainData.beautyTokenData:getAllTokenData()
local c={}
for d,e in ipairs(b)do
local f=e.attrDto:getStarAttrData()
for h,i in ipairs(f)do
if c[i.id]then
c[i.id]=c[i.id]+i.value
else
c[i.id]=i.value
end
end
end
local j={}
for k,l in pairs(c)do
table.insert(j,{id=k,value=l})
end
table.sort(j,function(a,b)
return a.id<b.id
end)
return j or{}
end
function getAllQualityAttrData(a)
local b=g.mainData.beautyTokenData:getAllTokenData()
local c={}
for d,e in ipairs(b)do
local f=e.attrDto:getQualityAttrData()
for h,i in ipairs(f)do
if c[i.id]then
c[i.id]=c[i.id]+i.value
else
c[i.id]=i.value
end
end
end
local j={}
for k,l in pairs(c)do
table.insert(j,{id=k,value=l})
end
table.sort(j,function(a,b)
return a.id<b.id
end)
return j or{}
end
function getSuitDataByBeautyId(a,b,c)
local d={}
local e=g.databaseManager.beautyReelReader:getRowById(b)
for f,h in ipairs(e.suit)do
local i={}
i.num=h
i.suit_attr={}
if c then
if g.mainData.beautyTokenData:getSuitNumByBeautyId(b)<i.num then
break
end
end
local j=e["suitattr"..h]
for k,l in ipairs(j)do
local m={}
m.id=l[1]
m.value=a:getAttrValue(l[1],l[2])
table.insert(i.suit_attr,m)
end
table.insert(d,i)
end
return d
end
function getQualitySuitDataByBeautyId(a,b,c)
return g.mainData.beautyTokenData:getQualitySuitDataByBeautyId(b,c)
end
function getAllSuitAttrData(a)
local b=g.databaseManager.beautyReelReader
local c=b:getAllIds()
local d={}
for e,f in ipairs(c)do
local h=g.mainData.beautyTokenData:getSuitDataByBeautyId(f,true)
for i,j in ipairs(h)do
table.insert(d,j)
end
end
return d
end
function getAllQualitySuitAttrData(a)
local b=g.databaseManager.beautyReelReader
local c=b:getAllIds()
local d={}
for e,f in ipairs(c)do
local h=g.mainData.beautyTokenData:getQualitySuitDataByBeautyId(f,true)
for i,j in ipairs(h)do
table.insert(d,j)
end
end
return d
end end)
_R("game/modules/beautyToken/cell/BaseAttrItemCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",1015)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_beauty_keepsake_informationcell")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
function setData(a,b)
local c=g.databaseManager.affixReader:getName(b.id)
local d=b.value
if(g.databaseManager.affixReader:getRowById(b.id)["type"]==2)then
d=b.value.."%"
c=lang("translate_1060")..c
end
a.Label_name:setText(c)
a.Label_num:setText(d)
end
_B(_M,"createInstance",239) end)
_R("game/modules/beautyToken/cell/BeautyTokenCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
BeautyTokenProxy=_RM"beautyToken.BeautyTokenProxy"
StarComponent=_RM"counsellor.component.CounsellorAdvanceStarView"
_B(_M,"ctor",2417)
function getProxy(a)return BeautyTokenProxy:ins()end
function createEventTable(a)
local b={}
b["Panel_4"]=function()
local b={}
b.token_data=a.data
b.isShowAll=a.isShowAll
if g.moduleManager:checkHasOpenPanel(g.panelNameConst.beautyTokenMainPanel)then
g.moduleManager.close(g.panelNameConst.beautyTokenMainPanel)
end
g.moduleManager.open(g.panelNameConst.beautyTokenMainPanel,b)
g.moduleManager.close(g.panelNameConst.beautyTokenListPanel)
end
return b
end
_B(_M,"createTabSound",1994)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_beauty_keepsake_listcell")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b)
a.data=b.list_data
a.isShowAll=b.isShowAll
a:updateCell()
a:setReNodeState()
end
function updateCell(a)
if a.data:isForgeComplete()then
a.Panel_star:setVisible(true)
a.starCompt=StarComponent:new()
a.starCompt:regUI(a.Panel_star,360,1,5,0,25,25)
a.starCompt:setStarNum(a.data.star)
a.Label_jindu:setText(string.format("Lv:%s",a.data.upgrade))
else
a.Panel_star:setVisible(false)
a.Label_jindu:setText(string.format(lang("translate_3389"),a.data.forge,a.data:getForgeMaxLv()))
end
local b=a.data:getCurQuality()
local c=ccc3(g.qualityColourConst.getColourByQualityId(b))
a.Label_name:setColor(c)
a.Label_name:setText(a.data.token_Db.name)
local d=g.databaseManager.beautyReelReader:getRowById(a.data:getBeautyId())
a.Label_owner:setText(string.format(lang("translate_3382"),d.name))
a.Image_beauty_icon:loadTexture(string.format("res/gameImage/icon/beauty/%s.png",a.data.token_Db.headicon))
a:createLH()
g.util.addLabelStrokeHex(a.Label_name,"9e291b")
g.util.addLabelStrokeHex(a.Label_owner,"9e291b")
g.util.addLabelStrokeHex(a.Label_jindu,"9e291b")
end
function createLH(a)
if a.zhu_img then
a.zhu_img:removeFromParentAndCleanup(true)
a.zhu_img=nil
end
if a.chooseTag==nil then
a.zhu_img=ImageView:create()
a.zhu_img:loadTexture(string.format("res/gameImage/icon/beauty/%s.png",a.data.token_Db.lihui))
a.zhu_img:setAnchorPoint(ccp(0.5,0.5))
a.zhu_img:setScale(0.8)
a.Panel_lihui:addChild(a.zhu_img)
end
end
function setReNodeState(a)a.Image_red:setVisible(a.data:getTotalRedPointSt())end
function dispose(a)
if a.starCompt then
a.starCompt:dispose()
end
super.dispose(a)
end end)
_R("game/modules/beautyToken/cell/ChangeAttrCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BeautyTokenProxy=_RM"beautyToken.BeautyTokenProxy"
_B(_M,"ctor",2417)
function getProxy(a)return BeautyTokenProxy:ins()end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_beauty_keepsakeAtt_cell")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
end
function setData(a,b)
super.setData(a,b)
a.data=b
local c=g.databaseManager.affixReader:getName(b.id)
local d=b.curValue
if(g.databaseManager.affixReader:getRowById(b.id)["type"]==2)then
d=d.."%"
c=lang("translate_1060")..c
end
a.Label_att_name:setText(c)
a.Label_att_num:setText(d)
local e=b.addValue
if e and(g.databaseManager.affixReader:getRowById(b.id)["type"]==2)then
e=e.."%"
end
if b.addValue then
if b.addValue==0 then
a.Label_add_att:setColor(g.util.getColorByString("FFF8D0"))
else
a.Label_add_att:setColor(g.util.getColorByString("2FF135"))
end
a.Label_add_att:setText("+"..e)
else
a.Label_add_att:setVisible(false)
end
end
_B(_M,"dispose",224) end)
_R("game/modules/beautyToken/cell/MateriaCell",function(...) module(...,_SU"BaseListViewCell",_PS)
beautyTokenProxy=_RM"beautyToken.BeautyTokenProxy"
_B(_M,"ctor",1757)
function _initProxy(a)a.proxy=beautyTokenProxy:ins()end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_beauty_keepsake_item")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
end
function createEventTable(a)
local b={}
b["Panel_11"]=function()
a:onTouchSlot()
end
return b
end
function createTabSound(a)
local b={}
b["Image_cost"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function setData(a,b,c)
super.setData(a,b)
a._data=b
a:initCell()
end
function initCell(a)
if a.itemIcon then
if a.itemIcon["dispose"]then a.itemIcon:dispose()end
a.Image_cost:removeAllChildren()
a.itemIcon=nil
end
a.itemIcon=g.priceIconFactory:createIconById(a._data[1],a._data[2],a._data[3],g.priceTypeConst.TYPE_4,false,0,false,false)
a.Image_cost:addChild(a.itemIcon)
a.itemIcon:setAnchorPoint(ccp(0.5,0.5))
local b=g.priceIconFactory:getNameByTable(a._data)
local c=g.priceIconFactory:getPriceQualityByTypeAndID(a._data[1],a._data[2])
local d=ccc3(g.qualityColourConst.getColourByQualityId(c))
a.Label_name:setColor(d)
a.Label_name:setText(b)
local e=g.mainData.bagData:getNumByTempId(a._data[2])
a.Label_num:setText(string.format("%s/%s",e,a._data[3]))
if e>=a._data[3]then
a.Label_num:setColor(ccc3(0xff,0xc8,0x5c))
g.util.addLabelStroke(a.Label_num,ccc3(0x9e,0x29,0x1b))
else
a.Label_num:setColor(ccc3(0xdc,0x37,0x37))
g.util.addLabelStroke(a.Label_num,ccc3(0x9e,0x29,0x1b),0)
end
end
_B(_M,"onTouchSlot",3298)
function dispose(a)
a.panel=nil
if a.itemIcon then
if a.itemIcon["dispose"]then a.itemIcon:dispose()end
a.Image_cost:removeAllChildren()
a.itemIcon=nil
end
super.dispose(a)
end end)
_R("game/modules/beautyToken/cell/QualitySuitAttrItemCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",1015,"initLayout",4595)
function setData(a,b)
local c=b.beauty_id
local d=g.databaseManager.beautyReelReader:getRowById(c)
local e=g.qualityColourConst.getQualityNameById(b.quality)
if b.times==0 then
a.Label_name:setText(string.format(lang("translate_3465"),e,d.name,b.num))
else
a.Label_name:setText(string.format(lang("translate_3466"),e,b.times,d.name,b.num))
end
local f=""
for h,i in ipairs(b.suit_attr)do
local j=g.databaseManager.affixReader:getName(i.id)
local k=i.value
if(g.databaseManager.affixReader:getRowById(i.id)["type"]==2)then
k=i.value.."%"
j=lang("translate_1060")..j
end
if f==""then
f=string.format("%s%s",j,k)
else
f=string.format("%s,%s%s",f,j,k)
end
end
a.Label_num:setText(f)
if b.isActivate then
a.Label_num:setColor(g.util.getColorByString("2FF135"))
else
a.Label_num:setColor(g.util.getColorByString("FFF8D0"))
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/beautyToken/cell/SuitAttrItemCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",1015,"initLayout",4595)
function setData(a,b)
local c=b.beauty_id
local d=g.databaseManager.beautyReelReader:getRowById(c)
a.Label_name:setText(string.format(lang("translate_3390"),d.name,b.num))
local e=""
for f,h in ipairs(b.suit_attr)do
local i=g.databaseManager.affixReader:getName(h.id)
local j=h.value
if(g.databaseManager.affixReader:getRowById(h.id)["type"]==2)then
j=h.value.."%"
i=lang("translate_1060")..i
end
if e==""then
e=string.format("%s%s",i,j)
else
e=string.format("%s,%s%s",e,i,j)
end
end
a.Label_num:setText(e)
if g.mainData.beautyTokenData:getSuitNumByBeautyId(c)>=b.num then
a.Label_num:setColor(g.util.getColorByString("2FF135"))
else
a.Label_num:setColor(g.util.getColorByString("FFF8D0"))
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/beautyToken/component/AllInfoUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
beautyTokenProxy=_RM"beautyToken.BeautyTokenProxy"
BaseAttrItem=_RM"beautyToken.component.BaseAttrItem"
StarAttrItem=_RM"beautyToken.component.StarAttrItem"
QualityAttrItem=_RM"beautyToken.component.QualityAttrItem"
SuitAttrItem=_RM"beautyToken.component.SuitAttrItem"
QualitySuitAttrItem=_RM"beautyToken.component.QualitySuitAttrItem"
DetailItem=_RM"beautyToken.component.DetailItem"
_bToken=nil
_proxy=nil
_B(_M,"ctor",1395,"initLayout",2904)
function setData(a)a.item_list={}a:updateListView()end
function removeNode(a)
if a.listView then
a.listView:removeAllChildren()
end
end
function updateListView(a)
local b=BaseAttrItem:new()
local c=a._proxy:getAllTokenAllAttr()
b:setData(c)
a:pushBackItem(b)
local d=a._proxy:getAllStarAttrData()
if next(d)then
local e=StarAttrItem:new()
e:setData(d)
a:pushBackItem(e)
end
local f=a._proxy:getAllQualityAttrData()
if next(f)then
local g=QualityAttrItem:new()
g:setData(f)
a:pushBackItem(g)
end
local h=SuitAttrItem:new()
h:setData(a._proxy:getAllSuitAttrData())
a:pushBackItem(h)
local i=QualitySuitAttrItem:new()
i:setData(a._proxy:getAllQualitySuitAttrData())
a:pushBackItem(i)
end
_B(_M,"pushBackItem",2465,"dispose",4757) end)
_R("game/modules/beautyToken/component/BaseAttrItem",function(...) module(...,_SU"BaseUI",_PS)
BaseAttrItemCell=_RM"beautyToken.cell.BaseAttrItemCell"
_B(_M,"createInstance",239,"ctor",722)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_beauty_keepsake_information1")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"setData",7464,"dispose",224) end)
_R("game/modules/beautyToken/component/DetailItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",239,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_beauty_keepsake_information4")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
function setData(a,b)
a.bToken=b
local c=a.panel:getSize().height
local d=a.bToken.attrDto:getBaseAttrData()
a.Label_des:setText(a.bToken.token_Db.itemdes)
a.height=math.ceil(a:getWidthSingle(a.bToken.token_Db.itemdes)*a.Label_des:getFontSize()/(a.Label_des:getSize().width))*a.Label_des:getFontSize()
c=c+a.height+50
a.panel:setPosition(ccp(0,c-a.panel:getSize().height))
a:setSize(CCSize(a.panel:getSize().width,c))
end
function getWidthSingle(a,b)
local c=#b
local d=0
local e=1
while(e<=c)
do
local f=string.byte(b,e)
local g=1;
if f>0 and f<=127 then
g=1
elseif f>=192 and f<223 then
g=2
elseif f>=224 and f<239 then
g=3
elseif f>=240 and f<=247 then
g=4
end
e=e+g
d=d+1
end
return d
end
_B(_M,"dispose",224) end)
_R("game/modules/beautyToken/component/ForgeUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
beautyTokenProxy=_RM"beautyToken.BeautyTokenProxy"
ChangeAttrCell=_RM"beautyToken.cell.ChangeAttrCell"
MateriaCell=_RM"beautyToken.cell.MateriaCell"
_bToken=nil
_proxy=nil
_B(_M,"ctor",2192)
function createEventTable(a)
local b={}
b["Button_upgrade"]=function()
if not a._bToken:getForgeRedPointSt()then
g.alertSuspend:showAlert(lang("translate_3384"))
return
end
a._proxy:sendForge(a._bToken)
end
return b
end
_B(_M,"createTabSound",1979,"addNoter",1433,"removeNoter",2824)
function regBagDataChange(a)
if a._bToken:isForgeComplete()then
return
end
local b,c=a._bToken.forge,tonumber(a._bToken.forge)+1
local d=a._bToken.token_lvDb["make"..c]
a._listViewItem:resetData(d)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_beauty_keepsake_strength")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.ListView_att=a.panel:getUIByName("ListView_att")
a.ListView_item=a.panel:getUIByName("ListView_item")
a.Label_level_name=a.panel:getUIByName("Label_level_name")
a.Label_level=a.panel:getUIByName("Label_level")
a.Label_next_level=a.panel:getUIByName("Label_next_level")
a.Label_button=a.panel:getUIByName("Label_button")
end
function setData(a,b)
a._bToken=b
if(a._bToken==nil)then return end
a:initView()
end
function initView(a)
a.Label_button:setText(lang("ui_3966"))
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_att,nil,45,0,1)
a._listViewAdapter:regCellCreater(a.cellCreaterFunc,a)
a._listViewItem=ListViewWithBaseCellAdapter:new()
a._listViewItem:regUI(a.ListView_item,nil,145,0,1)
a._listViewItem:regCellCreater(a.cellItemFunc,a)
g.util.addLabelStrokeHex(a.Label_button,"9e291b")
a:updateView()
end
function update(a,b)
a._bToken=b or a._bToken
if(a._bToken==nil)then return end
a:updateView()
end
function updateView(a)
a.Label_level_name:setText(lang("ui_3965"))
local b,c=a._bToken.forge,tonumber(a._bToken.forge)+1
if a._bToken:isForgeComplete()then
return
end
a.Label_level:setText(b)
a.Label_next_level:setText(c)
local d=a._proxy:getForgeChangeListData(a._bToken)
a._listViewAdapter:resetData(d)
local e=a._bToken.token_lvDb["make"..c]
a._listViewItem:resetData(e)
end
_B(_M,"cellCreaterFunc",1790,"cellItemFunc",1792,"dispose",5728) end)
_R("game/modules/beautyToken/component/InfoUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
beautyTokenProxy=_RM"beautyToken.BeautyTokenProxy"
BaseAttrItem=_RM"beautyToken.component.BaseAttrItem"
StarAttrItem=_RM"beautyToken.component.StarAttrItem"
QualityAttrItem=_RM"beautyToken.component.QualityAttrItem"
SuitAttrItem=_RM"beautyToken.component.SuitAttrItem"
QualitySuitAttrItem=_RM"beautyToken.component.QualitySuitAttrItem"
DetailItem=_RM"beautyToken.component.DetailItem"
_bToken=nil
_proxy=nil
_B(_M,"ctor",1395,"initLayout",2904)
function setData(a,b)
a._bToken=b
a.item_list={}
if(a._bToken==nil)then return end
a:updateListView()
end
function update(a,b)
a:removeNode()
if(a._bToken==nil)then return end
a:setData(b)
a.listView:refreshView()
a.listView:jumpToTop()
end
_B(_M,"removeNode",1305)
function updateListView(a)
local b=BaseAttrItem:new()
local c=a._bToken.attrDto:getBaseAttrData()
b:setData(c)
a:pushBackItem(b)
local d=a._bToken.attrDto:getStarAttrData()
if next(d)then
local e=StarAttrItem:new()
e:setData(d)
a:pushBackItem(e)
end
local f=a._bToken.attrDto:getQualityAttrData()
if next(f)then
local h=QualityAttrItem:new()
h:setData(f)
a:pushBackItem(h)
end
local i=SuitAttrItem:new()
local j=g.mainData.beautyTokenData:getSuitDataByBeautyId(a._bToken:getBeautyId())
i:setData(j)
a:pushBackItem(i)
local k=QualitySuitAttrItem:new()
local l=g.mainData.beautyTokenData:getQualitySuitDataByBeautyId(a._bToken:getBeautyId())
k:setData(l)
a:pushBackItem(k)
local m=DetailItem:new()
m:setData(a._bToken)
a:pushBackItem(m)
end
_B(_M,"pushBackItem",2465,"dispose",4757) end)
_R("game/modules/beautyToken/component/ProgressUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
beautyTokenProxy=_RM"beautyToken.BeautyTokenProxy"
ChangeAttrCell=_RM"beautyToken.cell.ChangeAttrCell"
MateriaCell=_RM"beautyToken.cell.MateriaCell"
StarComponent=_RM"counsellor.component.CounsellorAdvanceStarView"
_bToken=nil
_proxy=nil
_B(_M,"ctor",2192)
function createEventTable(a)
local b={}
b["Button_upgrade"]=function()
if a._bToken.star>=a._bToken:getStarMaxLv()then
return
end
if a._bToken.upgrade<a._bToken:getNextStarUpLv()then
g.alertSuspend:showAlert(lang("translate_3385"))
return
end
if not a._bToken:getStarRedPointSt()then
g.alertSuspend:showAlert(lang("translate_3384"))
return
end
if a._bToken:getNextStarUpLv()then
if a._bToken.upgrade<a._bToken:getNextStarUpLv()then
g.alertSuspend:showAlert(string.format(lang("translate_3386"),a._bToken:getNextStarUpLv()))
return
end
end
a._proxy:sendStar(a._bToken)
end
return b
end
_B(_M,"createTabSound",1979,"addNoter",1433,"removeNoter",2824)
function regBagDataChange(a)
if a._bToken:isStarMaxLv()then
return
end
local b,c=a._bToken.star,tonumber(a._bToken.star)+1
local d=a._bToken.token_lvDb["star"..c]
a._listViewItem:resetData(d)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_beauty_keepsake_strength")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.ListView_att=a.panel:getUIByName("ListView_att")
a.ListView_item=a.panel:getUIByName("ListView_item")
a.Label_level_name=a.panel:getUIByName("Label_level_name")
a.Label_level=a.panel:getUIByName("Label_level")
a.Label_next_level=a.panel:getUIByName("Label_next_level")
a.Button_upgrade=a.panel:getUIByName("Button_upgrade")
a.Label_max=a.panel:getUIByName("Label_max")
a.Panel_star=a.panel:getUIByName("Panel_star")
a.Panel_star1=a.panel:getUIByName("Panel_star1")
a.Panel_star2=a.panel:getUIByName("Panel_star2")
a.Label_button=a.panel:getUIByName("Label_button")
a.Image_dazaodi=a.panel:getUIByName("Image_dazaodi")
end
function setData(a,b)
a._bToken=b
if(a._bToken==nil)then return end
a:initView()
if a._bToken:isStarMaxLv()then
a:maxFresh()
else
a:updateView()
end
end
function update(a,b)
a._bToken=b or a._bToken
if(a._bToken==nil)then return end
if a._bToken:isStarMaxLv()then
a:maxFresh()
else
a:updateView()
end
end
function initView(a)
a.Label_level_name:setText(lang("translate_3387"))
a.Label_button:setText(lang("ui_1341"))
a.Label_level:setVisible(false)
a.Label_next_level:setVisible(false)
a.Panel_star:setVisible(true)
a.starCompt=StarComponent:new()
a.starCompt:regUI(a.Panel_star1,70,1,-7,0,15,15)
a.starCompt_next=StarComponent:new()
a.starCompt_next:regUI(a.Panel_star2,70,1,-7,0,15,15)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_att,nil,45,0,1)
a._listViewAdapter:regCellCreater(a.cellCreaterFunc,a)
a._listViewItem=ListViewWithBaseCellAdapter:new()
a._listViewItem:regUI(a.ListView_item,nil,145,0,1)
a._listViewItem:regCellCreater(a.cellItemFunc,a)
g.util.addLabelStrokeHex(a.Label_button,"9e291b")
end
function updateView(a)
a.ListView_item:setVisible(true)
a.Button_upgrade:setVisible(true)
a.Image_dazaodi:setVisible(true)
a.Label_max:setVisible(false)
local b,c=a._bToken.star,tonumber(a._bToken.star)+1
if a._bToken.upgrade<a._bToken:getNextStarUpLv()then
a.Button_upgrade:setVisible(false)
a.Image_dazaodi:setVisible(false)
a.Label_max:setVisible(true)
a.Label_max:setText(string.format(lang("translate_3388"),a._bToken:getNextStarUpLv()))
else
a.Label_max:setVisible(false)
a.Button_upgrade:setVisible(true)
a.Image_dazaodi:setVisible(true)
end
a.starCompt:setStarNum(b)
a.starCompt_next:setStarNum(c)
local d=a._proxy:getStarChangeListData(a._bToken)
a._listViewAdapter:resetData(d)
local e=a._bToken.token_lvDb["star"..c]
a._listViewItem:resetData(e)
end
function maxFresh(a)
local b,c=a._bToken.star,tonumber(a._bToken.star)+1
if a._bToken:isStarMaxLv()then
a.starCompt:setStarNum(b)
a.starCompt_next:setStarNum(b)
a.ListView_item:setVisible(false)
a.Button_upgrade:setVisible(false)
a.Image_dazaodi:setVisible(false)
local d=a._proxy:getMaxStarChangeListData(a._bToken)
a._listViewAdapter:resetData(d)
a.Label_max:setVisible(true)
a.Label_max:setText(lang("ui_1343"))
a.Panel_star2:setVisible(false)
a.Label_next_level:setVisible(true)
a.Label_next_level:setText(lang("ui_1343"))
end
end
_B(_M,"cellCreaterFunc",1790,"cellItemFunc",1792,"dispose",5728) end)
_R("game/modules/beautyToken/component/QualityAttrItem",function(...) module(...,_SU"BaseUI",_PS)
BaseAttrItemCell=_RM"beautyToken.cell.BaseAttrItemCell"
_B(_M,"createInstance",239,"ctor",722)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_beauty_keepsake_information5")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"setData",7464,"dispose",224) end)
_R("game/modules/beautyToken/component/QualitySuitAttrItem",function(...) module(...,_SU"BaseUI",_PS)
QualitySuitAttrItemCell=_RM"beautyToken.cell.QualitySuitAttrItemCell"
_B(_M,"createInstance",239,"ctor",722,"initLayout",4594)
function setData(a,b)
a.Image_title:setVisible(false)
local c=a.panel:getSize().height
for d,e in ipairs(b)do
local f=0
local g=QualitySuitAttrItemCell:new()
g:setData(e)
g:setPosition(ccp(0,-(d*g.panel:getSize().height+f)))
a.Panel_attr1:addChild(g)
c=c+g.panel:getSize().height+f
end
a.panel:setPosition(ccp(0,c))
a:setSize(CCSize(a.panel:getSize().width,c))
end
_B(_M,"dispose",224) end)
_R("game/modules/beautyToken/component/QualityUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
beautyTokenProxy=_RM"beautyToken.BeautyTokenProxy"
ChangeAttrCell=_RM"beautyToken.cell.ChangeAttrCell"
MateriaCell=_RM"beautyToken.cell.MateriaCell"
_bToken=nil
_proxy=nil
_B(_M,"ctor",2192)
function createEventTable(a)
local b={}
b["Button_upgrade"]=function()
if a._bToken:isQualityMaxLv()then
return
end
if not a._bToken:getQualityRedPointSt()then
g.alertSuspend:showAlert(lang("translate_3384"))
return
end
a._proxy:sendUpQuality(a._bToken)
end
return b
end
_B(_M,"createTabSound",1979,"addNoter",1433,"removeNoter",2824)
function regBagDataChange(a)
if a._bToken:isQualityMaxLv()then
return
end
local b,c=a._bToken.up_quality_num,tonumber(a._bToken.up_quality_num)+1
local d=a._bToken:getUpQualityCost(c)
a._listViewItem:resetData(d)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_beauty_keepsake_strength")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.ListView_att=a.panel:getUIByName("ListView_att")
a.ListView_item=a.panel:getUIByName("ListView_item")
a.Label_level_name=a.panel:getUIByName("Label_level_name")
a.Label_level=a.panel:getUIByName("Label_level")
a.Label_next_level=a.panel:getUIByName("Label_next_level")
a.Label_button=a.panel:getUIByName("Label_button")
a.Button_upgrade=a.panel:getUIByName("Button_upgrade")
a.Label_max=a.panel:getUIByName("Label_max")
a.Panel_star=a.panel:getUIByName("Panel_star")
a.Panel_star:setVisible(false)
a.Image_dazaodi=a.panel:getUIByName("Image_dazaodi")
end
function setData(a,b)
a._bToken=b
if(a._bToken==nil)then return end
a:initView()
if a._bToken:isQualityMaxLv()then
a:maxFresh()
else
a:updateView()
end
end
function update(a,b)
a._bToken=b or a._bToken
if(a._bToken==nil)then return end
if a._bToken:isQualityMaxLv()then
a:maxFresh()
else
a:updateView()
end
end
function initView(a)
a.Label_button:setText(lang("ui_4015"))
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_att,nil,45,0,1)
a._listViewAdapter:regCellCreater(a.cellCreaterFunc,a)
a._listViewItem=ListViewWithBaseCellAdapter:new()
a._listViewItem:regUI(a.ListView_item,nil,145,0,1)
a._listViewItem:regCellCreater(a.cellItemFunc,a)
g.util.addLabelStrokeHex(a.Label_button,"9e291b")
a:updateView()
end
function maxFresh(a)
local b,c=a._bToken:getCurQuality()
if a._bToken:isQualityMaxLv()then
local d,e=a._bToken:getCurQuality()
local f=a._bToken:getCurQualityUpNum(d)
a.Label_level:setText(lang("ui_1343"))
a.ListView_item:setVisible(false)
a.Button_upgrade:setVisible(false)
a.Image_dazaodi:setVisible(false)
local g=a._proxy:getMaxQualityChangeListData(a._bToken)
a._listViewAdapter:resetData(g)
a.Label_max:setVisible(true)
a.Label_max:setText(lang("ui_1343"))
a.Panel_star:setVisible(false)
a.Label_next_level:setVisible(true)
a.Label_next_level:setText(lang("ui_1343"))
end
end
function updateView(a)
a.ListView_item:setVisible(true)
a.Button_upgrade:setVisible(true)
a.Image_dazaodi:setVisible(true)
a.Label_max:setVisible(false)
a.Label_level_name:setText(lang("translate_3463"))
local b,c=a._bToken:getCurQuality()
local d=tonumber(c)+1
local e=a._bToken:getCurQualityUpNum(b)
a.Label_level:setText(string.format("%s/%s",c,e))
local f=string.format("%s/%s",d,e)
if d==e then
f=lang("translate_3464")
end
a.Label_next_level:setText(f)
local g,h=a._bToken.up_quality_num,tonumber(a._bToken.up_quality_num)+1
local i=a._proxy:getQualityChangeListData(a._bToken)
a._listViewAdapter:resetData(i)
local j=a._bToken:getUpQualityCost(h)
a._listViewItem:resetData(j)
end
_B(_M,"cellCreaterFunc",1790,"cellItemFunc",1792,"dispose",5728) end)
_R("game/modules/beautyToken/component/StarAttrItem",function(...) module(...,_SU"BaseUI",_PS)
BaseAttrItemCell=_RM"beautyToken.cell.BaseAttrItemCell"
_B(_M,"createInstance",239,"ctor",722)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_beauty_keepsake_information2")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"setData",7464,"dispose",224) end)
_R("game/modules/beautyToken/component/SuitAttrItem",function(...) module(...,_SU"BaseUI",_PS)
SuitAttrItemCell=_RM"beautyToken.cell.SuitAttrItemCell"
_B(_M,"createInstance",239,"ctor",722,"initLayout",4594)
function setData(a,b)
local c=a.panel:getSize().height
for d,e in ipairs(b)do
local f=0
local g=SuitAttrItemCell:new()
g:setData(e)
g:setPosition(ccp(0,-(d*g.panel:getSize().height+f)))
a.Panel_attr1:addChild(g)
c=c+g.panel:getSize().height+f
end
a.panel:setPosition(ccp(0,c-a.panel:getSize().height))
a:setSize(CCSize(a.panel:getSize().width,c))
end
_B(_M,"dispose",224) end)
_R("game/modules/beautyToken/component/UpgradeUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
beautyTokenProxy=_RM"beautyToken.BeautyTokenProxy"
ChangeAttrCell=_RM"beautyToken.cell.ChangeAttrCell"
MateriaCell=_RM"beautyToken.cell.MateriaCell"
_bToken=nil
_proxy=nil
_B(_M,"ctor",2192)
function createEventTable(a)
local b={}
b["Button_upgrade"]=function()
if not a._bToken:getUpgradeRedPointSt()then
g.alertSuspend:showAlert(lang("translate_3384"))
return
end
a._proxy:sendUpgrade(a._bToken)
end
return b
end
_B(_M,"createTabSound",1979,"addNoter",1433,"removeNoter",2824)
function regBagDataChange(a)
if a._bToken:isUpgradeMaxLv()then
return
end
local b,c=a._bToken.upgrade,tonumber(a._bToken.upgrade)+1
local d=a._bToken.token_lvDb["upgrade"..c]
a._listViewItem:resetData(d)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_beauty_keepsake_strength")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.ListView_att=a.panel:getUIByName("ListView_att")
a.ListView_item=a.panel:getUIByName("ListView_item")
a.Label_level_name=a.panel:getUIByName("Label_level_name")
a.Label_level=a.panel:getUIByName("Label_level")
a.Label_next_level=a.panel:getUIByName("Label_next_level")
a.Button_upgrade=a.panel:getUIByName("Button_upgrade")
a.Label_max=a.panel:getUIByName("Label_max")
a.Label_button=a.panel:getUIByName("Label_button")
a.Image_dazaodi=a.panel:getUIByName("Image_dazaodi")
end
function setData(a,b)
a._bToken=b
if(a._bToken==nil)then return end
a:initView()
if a._bToken:isUpgradeMaxLv()then
a:maxFresh()
else
a:updateView()
end
end
function update(a,b)
a._bToken=b or a._bToken
if(a._bToken==nil)then return end
if a._bToken:isUpgradeMaxLv()then
a:maxFresh()
else
a:updateView()
end
end
function initView(a)
a.Label_level_name:setText(lang("ui_181"))
a.Label_button:setText(lang("ui_177"))
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_att,nil,45,0,1)
a._listViewAdapter:regCellCreater(a.cellCreaterFunc,a)
a._listViewItem=ListViewWithBaseCellAdapter:new()
a._listViewItem:regUI(a.ListView_item,nil,145,0,1)
a._listViewItem:regCellCreater(a.cellItemFunc,a)
g.util.addLabelStrokeHex(a.Label_button,"9e291b")
end
function updateView(a)
a.ListView_item:setVisible(true)
a.Button_upgrade:setVisible(true)
a.Image_dazaodi:setVisible(true)
a.Label_max:setVisible(false)
local b,c=a._bToken.upgrade,tonumber(a._bToken.upgrade)+1
a.Label_level:setText(b)
a.Label_next_level:setText(c)
local d=a._proxy:getUpgradeChangeListData(a._bToken)
a._listViewAdapter:resetData(d)
local e=a._bToken.token_lvDb["upgrade"..c]
a._listViewItem:resetData(e)
end
function maxFresh(a)
local b,c=a._bToken.upgrade,tonumber(a._bToken.upgrade)+1
if a._bToken:isUpgradeMaxLv()then
a.Label_level:setText(b)
a.Label_next_level:setText(lang("ui_1343"))
a.ListView_item:setVisible(false)
a.Button_upgrade:setVisible(false)
a.Image_dazaodi:setVisible(false)
local d=a._proxy:getMaxUpgradeChangeListData(a._bToken)
a._listViewAdapter:resetData(d)
a.Label_max:setVisible(true)
a.Label_max:setText(lang("ui_1343"))
end
end
_B(_M,"cellCreaterFunc",1790,"cellItemFunc",1792,"dispose",5728) end)
_R("game/modules/beautyToken/dto/BeautyTokenAttrDto",function(...) module(...,seeall("lib.Class"),_PS)attrDbMap={}
_B(_M,"ctor",950)
function initData(a,b)a.token_dto=b end
_B(_M,"getAttrValue",4230,"getValueByAttrId",5683)
function getForgeAttrByAttrId(a,b)
local c=0
for d=1,a.token_dto.forge do
local e=a.token_dto.token_lvDb["make_attr"..d]
if e and next(e)then
c=c+a:getValueByAttrId()
end
end
return c
end
function getUpgradeAttrByAttrId(a,b)
local c=0
for d=1,a.token_dto.upgrade do
local e=a.token_dto.token_lvDb["upgrade"..d]
if e and next(e)then
c=c+a:getValueByAttrId()
end
end
return c
end
function getStarAttrByAttrId(a,b)
local c=0
for d=1,a.token_dto.star do
local e=a.token_dto.token_lvDb["star_attr"..d]
if e and next(e)then
c=c+a:getValueByAttrId()
end
end
return c
end
_B(_M,"isInArr",4677)
function getForgeAttrData(a,b)
b=b or a.token_dto.forge
local c={}
if b==0 then
local d=a.token_dto.token_lvDb["make_attr".. 1]
if d and next(d)then
for e,f in ipairs(d)do
c[f[1]]=0
end
end
end
for g=1,b do
local h=a.token_dto.token_lvDb["make_attr"..g]
if h and next(h)then
for i,j in ipairs(h)do
if not c[j[1]]then
c[j[1]]=a:getAttrValue(j[1],j[2])
else
c[j[1]]=c[j[1]]+a:getAttrValue(j[1],j[2])
end
end
end
end
local k={}
for l,m in pairs(c)do
table.insert(k,{id=l,value=m})
end
table.sort(k,function(a,b)
return a.id<b.id
end)
return k or{}
end
function getUpgradeAttrData(a,b)
b=b or a.token_dto.upgrade
local c={}
if b==0 then
local d=a.token_dto.token_lvDb["upgrade_attr".. 1]
if d and next(d)then
for e,f in ipairs(d)do
c[f[1]]=0
end
end
end
for g=1,b do
local h=a.token_dto.token_lvDb["upgrade_attr"..g]
if h and next(h)then
for i,j in ipairs(h)do
if not c[j[1]]then
c[j[1]]=a:getAttrValue(j[1],j[2])
else
c[j[1]]=c[j[1]]+a:getAttrValue(j[1],j[2])
end
end
end
end
local k={}
for l,m in pairs(c)do
table.insert(k,{id=l,value=m})
end
table.sort(k,function(a,b)
return a.id<b.id
end)
return k or{}
end
function getBaseAttrData(a)
local b={}
if a.token_dto.forge==0 then
local c=a.token_dto.token_lvDb["make_attr".. 1]
if c and next(c)then
for d,e in ipairs(c)do
b[e[1]]=0
end
end
end
for f=1,a.token_dto.forge do
local g=a.token_dto.token_lvDb["make_attr"..f]
if g and next(g)then
for h,i in ipairs(g)do
if not b[i[1]]then
b[i[1]]=a:getAttrValue(i[1],i[2])
else
b[i[1]]=b[i[1]]+a:getAttrValue(i[1],i[2])
end
end
end
end
for j=1,a.token_dto.upgrade do
local k=a.token_dto.token_lvDb["upgrade_attr"..j]
if k and next(k)then
for l,m in ipairs(k)do
if not b[m[1]]then
b[m[1]]=a:getAttrValue(m[1],m[2])
else
b[m[1]]=b[m[1]]+a:getAttrValue(m[1],m[2])
end
end
end
end
local n={}
for o,p in pairs(b)do
table.insert(n,{id=o,value=p})
end
table.sort(n,function(a,b)
return a.id<b.id
end)
return n or{}
end
function getStarAttrData(a,b)
b=b or a.token_dto.star
local c={}
for d=1,b do
local e=a.token_dto.token_lvDb["star_attr"..d]
if e and next(e)then
for f,g in ipairs(e)do
if not c[g[1]]then
c[g[1]]=a:getAttrValue(g[1],g[2])
else
c[g[1]]=c[g[1]]+a:getAttrValue(g[1],g[2])
end
end
end
end
local h={}
for i,j in pairs(c)do
table.insert(h,{id=i,value=j})
end
table.sort(h,function(a,b)
return a.id<b.id
end)
return h or{}
end
function getQualityAttrByTimes(a,b)
b=b or a.token_dto.up_quality_num
local c={}
local d=a.token_dto.token_Db["shengpin_attr_num"]
local e=a.token_dto.token_Db["shengpin_attr"]
for f,g in ipairs(d)do
if f==b then
if type(g)~="table"then
g={g}
end
for h,i in ipairs(g)do
local j=e[h]
if j then
if not c[j]then
c[j]=a:getAttrValue(j,i)
else
c[j]=c[j]+a:getAttrValue(j,i)
end
end
end
end
end
local k={}
for l,m in pairs(c)do
table.insert(k,{l,m})
end
return k or{}
end
function getQualityAttrData(a,b,c)
b=b or a.token_dto.up_quality_num
local d={}
local e=a.token_dto.token_Db["shengpin_attr_num"]
local f=a.token_dto.token_Db["shengpin_attr"]
for g,h in ipairs(e)do
if type(h)~="table"then
h={h}
end
if g<=b then
for i,j in ipairs(h)do
local k=f[i]
if k then
if c then
if not d[k]then
d[k]=j
else
d[k]=d[k]+j
end
else
if not d[k]then
d[k]=a:getAttrValue(k,j)
else
d[k]=d[k]+a:getAttrValue(k,j)
end
end
end
end
end
end
local l={}
for m,n in pairs(d)do
table.insert(l,{id=m,value=n})
end
table.sort(l,function(a,b)
return a.id<b.id
end)
return l or{}
end
function getAllAttrData(a)
local b={}
if a.token_dto.forge==0 then
local c=a.token_dto.token_lvDb["make_attr".. 1]
if c and next(c)then
for d,e in ipairs(c)do
b[e[1]]=0
end
end
end
for f=1,a.token_dto.forge do
local g=a.token_dto.token_lvDb["make_attr"..f]
if g and next(g)then
for h,i in ipairs(g)do
if a:isInArr(b,i[1])==false then
b[i[1]]=a:getAttrValue(i[1],i[2])
else
b[i[1]]=b[i[1]]+a:getAttrValue(i[1],i[2])
end
end
end
end
for j=1,a.token_dto.upgrade do
local k=a.token_dto.token_lvDb["upgrade"..j]
if k and next(k)then
for l,m in ipairs(k)do
if not b[m[1]]then
b[m[1]]=a:getAttrValue(m[1],m[2])
else
b[m[1]]=b[m[1]]+a:getAttrValue(m[1],m[2])
end
end
end
end
for n=1,a.token_dto.star do
local o=a.token_dto.token_lvDb["star_attr"..n]
if o and next(o)then
for p,q in ipairs(o)do
if not b[q[1]]then
b[q[1]]=a:getAttrValue(q[1],q[2])
else
b[q[1]]=b[q[1]]+a:getAttrValue(q[1],q[2])
end
end
end
end
local r=a.token_dto.token_Db["shengpin_attr_num"]
local s=a.token_dto.token_Db["shengpin_attr"]
for t,u in ipairs(r)do
if type(u)~="table"then
u={u}
end
if t<=a.token_dto.up_quality_num then
for v,w in ipairs(u)do
local x=s[v]
if x then
if not b[x]then
b[x]=a:getAttrValue(x,w)
else
b[x]=b[x]+a:getAttrValue(x,w)
end
end
end
end
end
local y={}
for z,A in pairs(b)do
table.insert(y,{id=z,value=A})
end
table.sort(y,function(a,b)
return a.id<b.id
end)
return y or{}
end
function getAttrIdsByLevel(a,b)
local c={}
local d=a.token_dto.token_lvDb["make_attr"..b]
for e,f in ipairs(d)do
table.insert(c,f[1])
end
return c
end end)
_R("game/modules/beautyToken/dto/BeautyTokenDto",function(...) module(...,seeall("lib.Class"),_PS)
BeautyTokenAttrDto=_RM"beautyToken.dto.BeautyTokenAttrDto"
_B(_M,"ctor",950)
function initData(a,b)
a.token_id=b.token_id
a.forge=b.forge or 0
a.upgrade=b.upgrade or 0
a.star=b.star or 0
a.up_quality_num=b.up_quality_num or 0
a.init_quality=g.itemQualityConst.ITEN_QUALITY_PURPLE
a.token_Db=b.token_Db
a.token_lvDb=b.token_lvDb
a:initMaxUpQualityNum()
a:initAttrDto()
end
function initAttrDto(a)a.attrDto=BeautyTokenAttrDto:new()a.attrDto:initData(a)end
function initMaxUpQualityNum(a)
a.max_quality_times=0
for b,c in ipairs((a.token_Db and type(a.token_Db.shengpin_time)=="table")and a.token_Db.shengpin_time or{})do
a.max_quality_times=a.max_quality_times+(tonumber(c)or 0)
end
end
function getBeautyId(a)return a.token_Db.beauty end
function getForgeMaxLv(a)return a.token_Db.need_time end
_B(_M,"isCanForge",2)
function isForgeComplete(a)return a.forge>=a:getForgeMaxLv()end
function getUpgradeMaxLv(a)return a.token_Db.max_lv end
function isUpgradeMaxLv(a)return a.upgrade>=a.token_Db.max_lv end
function getStarMaxLv(a)return a.token_Db.max_up end
function isStarMaxLv(a)return a.star>=a.token_Db.max_up end
_B(_M,"getNextStarUpLv",1828,"checkBagItems",6368)
function getForgeRedPointSt(a)
if a.forge>=a:getForgeMaxLv()then
return false
end
local b,c=a.forge,tonumber(a.forge)+1
local d=a.token_lvDb["make"..c]
for e,f in ipairs(d)do
local h=g.mainData.bagData:getNumByTempId(f[2])
if f[3]>h then
return false
end
end
return true
end
function getUpgradeRedPointSt(a)
if a.forge<a:getForgeMaxLv()then
return false
end
if a.upgrade>=a:getUpgradeMaxLv()then
return false
end
local b,c=a.upgrade,tonumber(a.upgrade)+1
local d=a.token_lvDb["upgrade"..c]
for e,f in ipairs(d)do
local h=g.mainData.bagData:getNumByTempId(f[2])
if f[3]>h then
return false
end
end
return true
end
function getStarRedPointSt(a)
if a.forge<a:getForgeMaxLv()then
return false
end
if a.star>=a:getStarMaxLv()then
return false
end
if a.upgrade<a:getNextStarUpLv()then
return false
end
local b,c=a.star,tonumber(a.star)+1
local d=a.token_lvDb["star"..c]
for e,f in ipairs(d)do
local h=g.mainData.bagData:getNumByTempId(f[2])
if f[3]>h then
return false
end
end
return true
end
function getQualityRedPointSt(a)
if a.forge<a:getForgeMaxLv()then
return false
end
if a:isQualityMaxLv()then
return false
end
local b,c=a.up_quality_num,tonumber(a.up_quality_num)+1
local d=a:getUpQualityCost(c)
for e,f in ipairs(d)do
local h=g.mainData.bagData:getNumByTempId(f[2])
if f[3]>h then
return false
end
end
return true
end
function getTotalRedPointSt(a)
return a:getForgeRedPointSt()or a:getUpgradeRedPointSt()or a:getStarRedPointSt()or a:getQualityRedPointSt()
end
function _calculateAttr(a)
a.attrMap={}
for b=1,a.forge do
g.attrUtil:addAttrs(a.attrMap,a.token_lvDb["make_attr"..b])
end
for c=1,a.upgrade do
g.attrUtil:addAttrs(a.attrMap,a.token_lvDb["upgrade_attr"..c])
end
for d=1,a.star do
g.attrUtil:addAttrs(a.attrMap,a.token_lvDb["star_attr"..d])
end
local e=a.attrDto:getQualityAttrData(a.up_quality_num,true)
local f={}
for h,i in pairs(e)do
local j={i.id,i.value}
table.insert(f,j)
end
g.attrUtil:addAttrs(a.attrMap,f)
end
_B(_M,"getAllAttrMap",718)
function isQualityMaxLv(a)return a.up_quality_num>=a.max_quality_times end
function getCurQuality(a)
local b=g.itemQualityConst.ITEN_QUALITY_PURPLE
local c=0
local d=0
for e,f in ipairs(a.token_Db.shengpin_time)do
d=d+f
if a.up_quality_num<d then
b=b+(e-1)
c=a.up_quality_num-(d-f)
break
end
end
if a.up_quality_num==d then
b=b+(#a.token_Db.shengpin_time-1)
end
return b,c
end
function getCurQualityUpNum(a,b)
local c=b-a.init_quality+1
return a.token_Db.shengpin_time[c]
end
function getUpQualityCost(a,b)
local c={}
local d=a.token_Db["shengpin_cost_num"]
local e=a.token_Db["shengpin_cost"]
for f,g in ipairs(d)do
if f==b then
if type(g)~="table"then
g={g}
end
for h,i in ipairs(g)do
local j=e[h]
if j then
if not c[j]then
c[j]=i
else
c[j]=c[j]+i
end
end
end
end
end
local k={}
for l,m in pairs(c)do
table.insert(k,{4,l,m})
end
return k or{}
end end)
_R("game/modules/beautyToken/panel/BeautyTokenAllAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ListViewWithPageNavigatorAdapter=_RU"listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"
BeautyTokenProxy=_RM"beautyToken.BeautyTokenProxy"
AllInfoUIAdapter=_RM"beautyToken.component.AllInfoUIAdapter"
function getName(a)return g.panelNameConst.beautyTokenAllAttrPanel end
function dispose(a)
a:removeNoter()
a:removeRes()
if a.panelAdapter then
a.panelAdapter:dispose()
end
super.dispose(a)
end
_B(_M,"addNoter",2,"removeNoter",2)
function ctor(a,b,c)
super.ctor(a)
a.arg=c
a.proxy=BeautyTokenProxy:ins()
a:dataReady()
end
_B(_M,"dataReady",2358,"loadRes",2,"removeRes",2)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_beauty_keepsake_allattr")
a:initWidgetVariables(a.panel)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setOutSideClose(true)
a:initPanel()
end
_B(_M,"createTabEvent",533,"createTabSound",533)
function initPanel(a)
a.panelAdapter=AllInfoUIAdapter:new()
a.Panel_attr:addChild(a.panelAdapter.panel)
a.panelAdapter.panel:setPositionX(a.Panel_attr:getSize().width/2-a.panelAdapter.panel:getSize().width/2)
a.panelAdapter:setData()
end end)
_R("game/modules/beautyToken/panel/BeautyTokenForgeOkPanel",function(...) module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)
BeautyTokenProxy=_RM"beautyToken.BeautyTokenProxy"
_B(_M,"parseArgs",2153)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_progressItem2")
a:addWidget(a.panel)
a.labelName1=a.panel:getUIByName("Label_name1")
a.labelName2=a.panel:getUIByName("Label_name2")
g.util.addLabelStrokeHex(a.labelName1,"000000")
g.util.addLabelStrokeHex(a.labelName2,"000000")
a.title=a.panel:getUIByName("Image_title")
a.image_bg_attr=a.panel:getUIByName("Image_bg_attr")
a.image_shadow=a.panel:getUIByName("Image_shadow")
a.label_unlock=a.panel:getUIByName("Label_unlock")
a.image_bg_des=a.panel:getUIByName("Image_bg_des")
a.label_des=a.panel:getUIByName("Label_des")
a.panel_hero=a.panel:getUIByName("Panel_hero")
a.panel_up=a.panel:getUIByName("Panel_up")
a.panel_gift=a.panel:getUIByName("Panel_gift")
g.util.addLabelStrokeHex(a.label_unlock,"5c3320")
a._dialogLbl=DialogTyper:new()
a._dialogLbl:regLabel(a.label_des)
for b=1,5 do
a[string.format("label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_attrName%s",b))
a[string.format("label_attrBefore%s",b)]=a.panel:getUIByName(string.format("Label_attrBefore%s",b))
a[string.format("label_attrAfter%s",b)]=a.panel:getUIByName(string.format("Label_attrAfter%s",b))
a[string.format("image_point%s",b)]=a.panel:getUIByName(string.format("Image_point%s",b))
a[string.format("label_num%s",b)]=a.panel:getUIByName(string.format("Label_num%s",b))
a[string.format("image_add%s",b)]=a.panel:getUIByName(string.format("Image_add%s",b))
end
a.panel_attr1=a.panel:getUIByName("Panel_attr1")
a.panel_attr2=a.panel:getUIByName("Panel_attr2")
a.panel_attr3=a.panel:getUIByName("Panel_attr3")
a.panel_attr4=a.panel:getUIByName("Panel_attr4")
a.panel_attr5=a.panel:getUIByName("Panel_attr5")
a.panel_add=a.panel:getUIByName("Panel_add")
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_dazao"))
end
function updateValue(a)
local b,c,d=g.qualityColourConst.getColourByQualityId(6)
a.labelName1:setColor(ccc3(b,c,d))
a.labelName2:setColor(ccc3(b,c,d))
local e=a.data.forge
a.labelName1:setText(string.format(lang("translate_3380"),e-1))
a.labelName2:setText(string.format(lang("translate_3380"),e))
a.panel_gift:setVisible(false)
a.attr_add={}
local f=a._proxy:getForgeChangeListData(a.data,a.data.forge-1)
for h,i in ipairs(f)do
local j=i.addValue
table.insert(a.attr_add,j)
end
for k=1,5 do
local l=a[string.format("label_attrName%s",k)]
local m=a[string.format("label_attrBefore%s",k)]
local n=a[string.format("label_attrAfter%s",k)]
local o=a[string.format("label_num%s",k)]
local p=a[string.format("image_point%s",k)]
local q=a[string.format("image_add%s",k)]
if k<=#f then
l:setVisible(true)
m:setVisible(true)
n:setVisible(true)
o:setVisible(true)
p:setVisible(true)
q:setVisible(true)
local r=g.databaseManager.affixReader:getName(f[k].id)
local s,t,u=f[k].curValue,f[k].nextValue,f[k].addValue
if(g.databaseManager.affixReader:getRowById(f[k].id)["type"]==2)then
s,t,u=s.."%",t.."%",u.."%"
end
l:setText(r)
m:setText(s)
n:setText(t)
o:setText(u)
else
l:setVisible(false)
m:setVisible(false)
n:setVisible(false)
o:setVisible(false)
p:setVisible(false)
q:setVisible(false)
end
end
end
_B(_M,"addArmatureFirst",6576,"addArmatureShadow",2,"addArmature",2,"clear",3300,"close",2268)
function getName(a)return g.panelNameConst.beautyTokenForgeOkPanel end end)
_R("game/modules/beautyToken/panel/BeautyTokenMainPanel",function(...) module(...,_SU"BasePanel",_PS)
BeautyTokenProxy=_RM"beautyToken.BeautyTokenProxy"
TabButtonList=_RU"TabButtonList"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ListViewWithPageNavigatorAdapter=_RU"listViewAdapter.listViewWithPageNavigatorAdapter.ListViewWithPageNavigatorAdapter"
PageNavigator=_RU"PageNavigatorUI"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
UIEffectUtil=_RU"UIEffectUtil"
StarComponent=_RM"counsellor.component.CounsellorAdvanceStarView"
InfoUIAdapter=_RM"beautyToken.component.InfoUIAdapter"
UpgradeUIAdapter=_RM"beautyToken.component.UpgradeUIAdapter"
ProgressUIAdapter=_RM"beautyToken.component.ProgressUIAdapter"
ForgeUIAdapter=_RM"beautyToken.component.ForgeUIAdapter"
QualityUIAdapter=_RM"beautyToken.component.QualityUIAdapter"
_type=nil
_panel_data=nil
_sub_panel_data=nil
_open_data=nil
panelAdapter=nil
_list_data=nil
_list_index=nil
_list_max_num=nil
_is_play_effect=nil
function getName(a)return g.panelNameConst.beautyTokenMainPanel end
function onExit(a)
g.mainData.beautyTokenData:refreshStage()
sendNotification(g.noteConst.BEAUTY_HERO_REDPOINT_REFRESH)
end
function dispose(a)
a:removeNoter()
a:removeRes()
if a.tabButtons then a.tabButtons:dispose()a.tabButtons=nil end
a:removeSubPanel()
super.dispose(a)
end
function addNoter(a)
regNotification(g.noteConst.BEAUTY_TOKEN_FORGE_REFRESH,a.forgeRefresh,a)
regNotification(g.noteConst.BEAUTY_TOKEN_UPGRADE_REFRESH,a.upgradeRefresh,a)
regNotification(g.noteConst.BEAUTY_TOKEN_STAR_REFRESH,a.starRefresh,a)
regNotification(g.noteConst.BEAUTY_TOKEN_QUALITY_REFRESH,a.qualityRefresh,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.regBagDataChange,a)
end
function removeNoter(a)
if hasNotification(g.noteConst.BEAUTY_TOKEN_FORGE_REFRESH,a)then
removeNotification(g.noteConst.BEAUTY_TOKEN_FORGE_REFRESH,a)
end
if hasNotification(g.noteConst.BEAUTY_TOKEN_UPGRADE_REFRESH,a)then
removeNotification(g.noteConst.BEAUTY_TOKEN_UPGRADE_REFRESH,a)
end
if hasNotification(g.noteConst.BEAUTY_TOKEN_STAR_REFRESH,a)then
removeNotification(g.noteConst.BEAUTY_TOKEN_STAR_REFRESH,a)
end
if hasNotification(g.noteConst.BEAUTY_TOKEN_QUALITY_REFRESH,a)then
removeNotification(g.noteConst.BEAUTY_TOKEN_QUALITY_REFRESH,a)
end
if hasNotification(g.noteConst.BAG_DATA_CHANGE,a)then
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
end
function ctor(a,b,c)
super.ctor(a)
a.arg=c
a.data=c.token_data
a._type=c.type or g.beautyTokenConst.OP_INFO
a.isShowAll=c.isShowAll
a.proxy=BeautyTokenProxy:ins()
a.proxy:checkDataAvialable(function()
a:dataReady()
end)
end
_B(_M,"dataReady",2358)
function loadRes(a)g.assetManager:loadRes("common/beauty_keepshake")end
function removeRes(a)g.assetManager:removeRes("common/beauty_keepshake")end
function createTabEvent(a)
local b={}
b["Button_back"]=function()
if a._is_play_effect then
return
end
a:close()
end
b["Image_left"]=function()a:leftHandler()end
b["Image_right"]=function()a:rightHandler()end
b["Button_all"]=function()a:onTokenList()end
b["Button_affix"]=function()a:onTotalAttr()end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Image_left"]=g.soundConst.SOUND_CHANGE_PAGE_BTN
b["Image_right"]=g.soundConst.SOUND_CHANGE_PAGE_BTN
b["Button_all"]=g.soundConst.SOUND_CHANGE_PAGE_BTN
b["Button_affix"]=g.soundConst.SOUND_CHANGE_PAGE_BTN
return b
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_beauty_keepsake_main")
a:initWidgetVariables(a.panel)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initData()
a:initPanel()
end
function initData(a)
a:initListData()
a:initPanelData()
a._sub_panel_data={}
end
function initListData(a)
local b={}
if a.isShowAll then
b=g.mainData.beautyTokenData:getAllTokenData()
else
b=g.mainData.beautyTokenData:getTokenListByBeautyId(a.data:getBeautyId())
end
a._list_data=g.mainData.beautyTokenData:tokenMainSortData(b)
local c=function(a,b)
if a and b then
for c,d in pairs(a)do
if d==b then
return c
end
end
end
end
a._list_max_num=#a._list_data
a._list_index=c(a._list_data,a.data)
end
function initPanelData(a)
a._panel_data={}
a._panel_data[g.beautyTokenConst.OP_INFO]={}
a._panel_data[g.beautyTokenConst.OP_INFO]["class_name"]=InfoUIAdapter
a._panel_data[g.beautyTokenConst.OP_UPGRADE]={}
a._panel_data[g.beautyTokenConst.OP_UPGRADE]["class_name"]=UpgradeUIAdapter
a._panel_data[g.beautyTokenConst.OP_FORGE]={}
a._panel_data[g.beautyTokenConst.OP_FORGE]["class_name"]=ForgeUIAdapter
a._panel_data[g.beautyTokenConst.OP_PROGRESS]={}
a._panel_data[g.beautyTokenConst.OP_PROGRESS]["class_name"]=ProgressUIAdapter
a._panel_data[g.beautyTokenConst.OP_QUALITY]={}
a._panel_data[g.beautyTokenConst.OP_QUALITY]["class_name"]=QualityUIAdapter
a._open_data={}
a._open_data[g.beautyTokenConst.OP_INFO]=true
a._open_data[g.beautyTokenConst.OP_UPGRADE]=a.data:isForgeComplete()
a._open_data[g.beautyTokenConst.OP_FORGE]=not a.data:isForgeComplete()
a._open_data[g.beautyTokenConst.OP_PROGRESS]=true
a._open_data[g.beautyTokenConst.OP_QUALITY]=true
end
function initPanel(a)
a:initResouceUI()
a:initTabBtns()
a:initBaseInfo()
a:refresSelectPanel()
end
function initBaseInfo(a)
if not a.starCompt then
a.starCompt=StarComponent:new()
a.starCompt:regUI(a.Panel_star,360,1,5,0,25,25)
end
if a.data:isForgeComplete()then
a.Panel_star:setVisible(true)
a.starCompt:setStarNum(a.data.star)
a.Label_name_0:setText(string.format("Lv:%s",a.data.upgrade))
else
a.Panel_star:setVisible(false)
a.Label_name_0:setText(string.format(lang("translate_3381"),a.data.forge,a.data:getForgeMaxLv()))
end
a.Label_name:setText(a.data.token_Db.name)
local b=a.data:getCurQuality()
local c=ccc3(g.qualityColourConst.getColourByQualityId(b))
a.Label_name:setColor(c)
local d=g.databaseManager.beautyReelReader:getRowById(a.data:getBeautyId())
a.Label_owner:setText(string.format(lang("translate_3382"),d.name))
a.Image_beauty_icon:loadTexture(string.format("res/gameImage/icon/beauty/%s.png",a.data.token_Db.headicon))
a:createLH()
g.util.addLabelStrokeHex(a.Label_name,"9e291b")
g.util.addLabelStrokeHex(a.Label_owner,"9e291b")
g.util.addLabelStrokeHex(a.Label_name_0,"9e291b")
end
function createLH(a)
if a.zhu_img==nil then
a.zhu_img=ImageView:create()
a.zhu_img:loadTexture(string.format("res/gameImage/icon/beauty/%s.png",a.data.token_Db.lihui))
a.zhu_img:setAnchorPoint(ccp(0.5,0.5))
a.Panel_icon:addChild(a.zhu_img)
else
a.zhu_img:loadTexture(string.format("res/gameImage/icon/beauty/%s.png",a.data.token_Db.lihui))
end
if a.chooseTag~=nil then
a.chooseTag:removeFromParentAndCleanup(true)
a.chooseTag=nil
end
if a.data:isForgeComplete()then
if a.chooseTag==nil then
a.chooseTag=g.uiEffectUtil:playArmature("beauty_keepshake",nil,ccp(0,0),0,a.Panel_icon)
end
g.util:shader(a.zhu_img,0)
else
g.util:shader(a.zhu_img,1)
end
end
function initResouceUI(a)
a._resourcesUI=ResourcesFreeCombineUI:new()
a._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
a:addChild(a._resourcesUI)
end
function initTabBtns(a)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20),ccc3(0x5c,0x33,0x20))
local b={}
b[a.Button_label1]=function()
a:showSubPanel(g.beautyTokenConst.OP_INFO)
end
b[a.Button_label2]=function()
if a.data:isForgeComplete()then
a:showSubPanel(g.beautyTokenConst.OP_UPGRADE)
else
g.alertSuspend:showAlert(lang("translate_3383"))
a.tabButtons:setDefaultSelect(a.buttonList[a._type])
end
end
b[a.Button_label3]=function()
a:showSubPanel(g.beautyTokenConst.OP_FORGE)
end
b[a.Button_label4]=function()
if a.data:isForgeComplete()then
a:showSubPanel(g.beautyTokenConst.OP_PROGRESS)
else
g.alertSuspend:showAlert(lang("translate_3383"))
a.tabButtons:setDefaultSelect(a.buttonList[a._type])
end
end
b[a.Button_label5]=function()
if a.data:isForgeComplete()then
a:showSubPanel(g.beautyTokenConst.OP_QUALITY)
else
g.alertSuspend:showAlert(lang("translate_3462"))
a.tabButtons:setDefaultSelect(a.buttonList[a._type])
end
end
a.buttonList={a.Button_label1,a.Button_label2,a.Button_label3,a.Button_label4,a.Button_label5}
a.tabButtons:setAllDefaultSound()
a.tabButtons:setBtnList(a.buttonList)
a.tabButtons:setButtons(b)
a:refreshTabsState()
a.tabButtons:setDefaultSelect(a.Button_label1)
g.util.addLabelStrokeHex(a.Label_button1,"5c3320")
g.util.addLabelStrokeHex(a.Label_button2,"5c3320")
g.util.addLabelStrokeHex(a.Label_button3,"5c3320")
g.util.addLabelStrokeHex(a.Label_button4,"5c3320")
g.util.addLabelStrokeHex(a.Label_button5,"5c3320")
end
function forgeRefresh(a)
if a.data:isForgeComplete()then
a:initPanelData()
a:refreshTabsState()
a.tabButtons:setDefaultSelect(a.Button_label2)
a:showSubPanel(g.beautyTokenConst.OP_UPGRADE)
a.Panel_star:setVisible(true)
a.starCompt:setStarNum(a.data.star)
a.Label_name_0:setText(string.format("Lv:%s",a.data.upgrade))
a:createLH()
else
a:showSubPanel(g.beautyTokenConst.OP_FORGE)
a.Panel_star:setVisible(false)
a.Label_name_0:setText(string.format(lang("translate_3381"),a.data.forge,a.data:getForgeMaxLv()))
end
end
function upgradeRefresh(a)
a:showSubPanel(g.beautyTokenConst.OP_UPGRADE)
a.Label_name_0:setText(string.format("Lv:%s",a.data.upgrade))
end
function starRefresh(a)
a:showSubPanel(g.beautyTokenConst.OP_PROGRESS)
a.starCompt:setStarNum(a.data.star)
end
function qualityRefresh(a)
a:showSubPanel(g.beautyTokenConst.OP_QUALITY)
local b=a.data:getCurQuality()
local c=ccc3(g.qualityColourConst.getColourByQualityId(b))
a.Label_name:setColor(c)
end
function refreshBaseInfo(a)a:initBaseInfo()end
function showSubPanel(a,b)
if not a._sub_panel_data then
a._sub_panel_data={}
end
local c=a._panel_data[a._type]["class_name"]
local d=a._sub_panel_data[c]
if d then
d.panel:setVisible(false)
end
a._type=b
local e=a._panel_data[b]["class_name"]
local f=a._sub_panel_data[e]
if not f then
f=e:new()
a.Panel_information:addChild(f.panel)
a._sub_panel_data[e]=f
f.beautyTokenMainPanel=a
f:setData(a.data)
else
f.panel:setVisible(true)
f:update(a.data)
end
a:setReNodeState()
end
function removeSubPanel(a)
if not a._sub_panel_data then
return
end
for b,c in pairs(a._sub_panel_data)do
if c then
c:dispose()
c=nil
end
end
a._sub_panel_data=nil
end
_B(_M,"leftHandler",2564,"rightHandler",2563)
function updateSelectIndex(a,b)
a._list_index=b
if a._list_index>a._list_max_num then
a._list_index=1
elseif a._list_index<1 then
a._list_index=a._list_max_num
end
a.data=a._list_data[a._list_index]
a:refresSelectPanel()
end
function refresSelectPanel(a)
a:initPanelData()
a:refreshTabsState()
a:refreshBaseInfo()
local b=a._type
if a._type==g.beautyTokenConst.OP_UPGRADE and not a.data:isForgeComplete()then
b=g.beautyTokenConst.OP_FORGE
end
if a._type==g.beautyTokenConst.OP_PROGRESS and not a.data:isForgeComplete()then
b=g.beautyTokenConst.OP_FORGE
end
if a._type==g.beautyTokenConst.OP_FORGE and a.data:isForgeComplete()then
b=g.beautyTokenConst.OP_UPGRADE
end
if a._type==g.beautyTokenConst.OP_QUALITY and not a.data:isForgeComplete()then
b=g.beautyTokenConst.OP_FORGE
end
if a._panel_data[b]then
a.tabButtons:setDefaultSelect(a.buttonList[b])
a:showSubPanel(b)
else
a.tabButtons:setDefaultSelect(a.Button_label1)
a:showSubPanel(g.beautyTokenConst.OP_INFO)
end
end
function refreshTabsState(a)
local b={}
for c,d in ipairs(a._open_data)do
a.buttonList[c]:setVisible(d)
end
end
function setIsPlayEffect(a,b)
if a and not tolua.isnull(a)then
a._is_play_effect=b
a.panel_cover:setVisible(b)
end
end
function onTokenList(a)
local b={}
b.showAll=true
g.moduleManager.open(g.panelNameConst.beautyTokenListPanel,b)
end
function onTotalAttr(a)g.moduleManager.open(g.panelNameConst.beautyTokenAllAttrPanel)end
function regBagDataChange(a)a:setReNodeState()end
function setReNodeState(a)
a.Image_label2Red:setVisible(a.data:getUpgradeRedPointSt())
a.Image_label3Red:setVisible(a.data:getForgeRedPointSt())
a.Image_label4Red:setVisible(a.data:getStarRedPointSt())
a.Image_label5Red:setVisible(a.data:getQualityRedPointSt())
end end)
_R("game/modules/beautyToken/panel/BeautyTokenQualityOkPanel",function(...) module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)
BeautyTokenProxy=_RM"beautyToken.BeautyTokenProxy"
_B(_M,"parseArgs",2153)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_progressItem2")
a:addWidget(a.panel)
a.labelName1=a.panel:getUIByName("Label_name1")
a.labelName2=a.panel:getUIByName("Label_name2")
g.util.addLabelStrokeHex(a.labelName1,"000000")
g.util.addLabelStrokeHex(a.labelName2,"000000")
a.title=a.panel:getUIByName("Image_title")
a.image_bg_attr=a.panel:getUIByName("Image_bg_attr")
a.image_shadow=a.panel:getUIByName("Image_shadow")
a.label_unlock=a.panel:getUIByName("Label_unlock")
a.image_bg_des=a.panel:getUIByName("Image_bg_des")
a.label_des=a.panel:getUIByName("Label_des")
a.panel_hero=a.panel:getUIByName("Panel_hero")
a.panel_up=a.panel:getUIByName("Panel_up")
a.panel_gift=a.panel:getUIByName("Panel_gift")
g.util.addLabelStrokeHex(a.label_unlock,"5c3320")
a._dialogLbl=DialogTyper:new()
a._dialogLbl:regLabel(a.label_des)
for b=1,5 do
a[string.format("label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_attrName%s",b))
a[string.format("label_attrBefore%s",b)]=a.panel:getUIByName(string.format("Label_attrBefore%s",b))
a[string.format("label_attrAfter%s",b)]=a.panel:getUIByName(string.format("Label_attrAfter%s",b))
a[string.format("image_point%s",b)]=a.panel:getUIByName(string.format("Image_point%s",b))
a[string.format("label_num%s",b)]=a.panel:getUIByName(string.format("Label_num%s",b))
a[string.format("image_add%s",b)]=a.panel:getUIByName(string.format("Image_add%s",b))
end
a.panel_attr1=a.panel:getUIByName("Panel_attr1")
a.panel_attr2=a.panel:getUIByName("Panel_attr2")
a.panel_attr3=a.panel:getUIByName("Panel_attr3")
a.panel_attr4=a.panel:getUIByName("Panel_attr4")
a.panel_attr5=a.panel:getUIByName("Panel_attr5")
a.panel_add=a.panel:getUIByName("Panel_add")
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_shengpin"))
end
function updateValue(a)
local b,c,d=g.qualityColourConst.getColourByQualityId(6)
a.labelName1:setColor(ccc3(b,c,d))
a.labelName2:setColor(ccc3(b,c,d))
local e,f=a.data:getCurQuality()
local h=tonumber(e)-1
local i=a.data:getCurQuality()
local j=ccc3(g.qualityColourConst.getColourByQualityId(h))
local k=ccc3(g.qualityColourConst.getColourByQualityId(i))
a.labelName1:setText(string.format("%s",a.data.token_Db.name))
a.labelName1:setColor(j)
a.labelName2:setText(string.format("%s",a.data.token_Db.name))
a.labelName2:setColor(k)
a.panel_gift:setVisible(false)
a.attr_add={}
local l=a._proxy:getQualityChangeListData(a.data,a.data.up_quality_num-1)
for m,n in ipairs(l)do
local o=n.addValue
table.insert(a.attr_add,o)
end
for p=1,5 do
local q=a[string.format("label_attrName%s",p)]
local r=a[string.format("label_attrBefore%s",p)]
local s=a[string.format("label_attrAfter%s",p)]
local t=a[string.format("label_num%s",p)]
local u=a[string.format("image_point%s",p)]
local v=a[string.format("image_add%s",p)]
if p<=#l then
q:setVisible(true)
r:setVisible(true)
s:setVisible(true)
t:setVisible(true)
u:setVisible(true)
v:setVisible(true)
local w=g.databaseManager.affixReader:getName(l[p].id)
local x,y,z=l[p].curValue,l[p].nextValue,l[p].addValue
if(g.databaseManager.affixReader:getRowById(l[p].id)["type"]==2)then
x,y,z=x.."%",y.."%",z.."%"
end
q:setText(w)
r:setText(x)
s:setText(y)
t:setText(z)
else
q:setVisible(false)
r:setVisible(false)
s:setVisible(false)
t:setVisible(false)
u:setVisible(false)
v:setVisible(false)
end
end
end
_B(_M,"addArmatureFirst",6576,"addArmatureShadow",2,"addArmature",2,"clear",3300,"close",2268)
function getName(a)return g.panelNameConst.beautyTokenQualityOkPanel end end)
_R("game/modules/beautyToken/panel/BeautyTokenStarOkPanel",function(...) module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)
BeautyTokenProxy=_RM"beautyToken.BeautyTokenProxy"
StarComponent=_RM"counsellor.component.CounsellorAdvanceStarView"
_B(_M,"parseArgs",2153)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_progressItem2")
a:addWidget(a.panel)
a.labelName1=a.panel:getUIByName("Label_name1")
a.labelName2=a.panel:getUIByName("Label_name2")
g.util.addLabelStrokeHex(a.labelName1,"000000")
g.util.addLabelStrokeHex(a.labelName2,"000000")
a.title=a.panel:getUIByName("Image_title")
a.image_bg_attr=a.panel:getUIByName("Image_bg_attr")
a.image_shadow=a.panel:getUIByName("Image_shadow")
a.label_unlock=a.panel:getUIByName("Label_unlock")
a.image_bg_des=a.panel:getUIByName("Image_bg_des")
a.label_des=a.panel:getUIByName("Label_des")
a.panel_hero=a.panel:getUIByName("Panel_hero")
a.panel_up=a.panel:getUIByName("Panel_up")
a.panel_gift=a.panel:getUIByName("Panel_gift")
g.util.addLabelStrokeHex(a.label_unlock,"5c3320")
a._dialogLbl=DialogTyper:new()
a._dialogLbl:regLabel(a.label_des)
for b=1,5 do
a[string.format("label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_attrName%s",b))
a[string.format("label_attrBefore%s",b)]=a.panel:getUIByName(string.format("Label_attrBefore%s",b))
a[string.format("label_attrAfter%s",b)]=a.panel:getUIByName(string.format("Label_attrAfter%s",b))
a[string.format("image_point%s",b)]=a.panel:getUIByName(string.format("Image_point%s",b))
a[string.format("label_num%s",b)]=a.panel:getUIByName(string.format("Label_num%s",b))
a[string.format("image_add%s",b)]=a.panel:getUIByName(string.format("Image_add%s",b))
end
a.panel_attr1=a.panel:getUIByName("Panel_attr1")
a.panel_attr2=a.panel:getUIByName("Panel_attr2")
a.panel_attr3=a.panel:getUIByName("Panel_attr3")
a.panel_attr4=a.panel:getUIByName("Panel_attr4")
a.panel_attr5=a.panel:getUIByName("Panel_attr5")
a.panel_add=a.panel:getUIByName("Panel_add")
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_dengjitisheng"))
end
function updateValue(a)
local b,c,d=g.qualityColourConst.getColourByQualityId(6)
a.labelName1:setColor(ccc3(b,c,d))
a.labelName2:setColor(ccc3(b,c,d))
local e=a.data.star
a.labelName1:setText("")
a.labelName2:setText("")
a.labelName1:setPositionX(a.labelName1:getPositionX()-60)
a.labelName2:setPositionX(a.labelName2:getPositionX()-60)
a.starCompt=StarComponent:new()
a.starCompt:regUI(a.labelName1,120,1,5,-15,15,15)
a.starCompt_next=StarComponent:new()
a.starCompt_next:regUI(a.labelName2,120,1,5,-15,15,15)
a.starCompt:setStarNum(e-1)
a.starCompt_next:setStarNum(e)
a.panel_gift:setVisible(false)
a.attr_add={}
local f=a._proxy:getStarChangeListData(a.data,a.data.star-1)
for h,i in ipairs(f)do
local j=i.addValue
table.insert(a.attr_add,j)
end
for k=1,5 do
local l=a[string.format("label_attrName%s",k)]
local m=a[string.format("label_attrBefore%s",k)]
local n=a[string.format("label_attrAfter%s",k)]
local o=a[string.format("label_num%s",k)]
local p=a[string.format("image_point%s",k)]
local q=a[string.format("image_add%s",k)]
if k<=#f then
l:setVisible(true)
m:setVisible(true)
n:setVisible(true)
o:setVisible(true)
p:setVisible(true)
q:setVisible(true)
local r=g.databaseManager.affixReader:getName(f[k].id)
local s,t,u=f[k].curValue,f[k].nextValue,f[k].addValue
if(g.databaseManager.affixReader:getRowById(f[k].id)["type"]==2)then
s,t,u=s.."%",t.."%",u.."%"
end
l:setText(r)
m:setText(s)
n:setText(t)
o:setText(u)
else
l:setVisible(false)
m:setVisible(false)
n:setVisible(false)
o:setVisible(false)
p:setVisible(false)
q:setVisible(false)
end
end
end
_B(_M,"addArmatureFirst",6576,"addArmatureShadow",2,"addArmature",2,"clear",3300,"close",2268)
function getName(a)return g.panelNameConst.beautyTokenStarOkPanel end end)
