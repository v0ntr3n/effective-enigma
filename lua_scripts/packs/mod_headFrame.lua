local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/headFrame/ChangeHeadFramePanel",function(...) module(...,_SU"BasePanel",_PS)
HeadFrameProxy=_RM"headFrame.HeadFrameProxy"
HeadFrameCell=_RM"headFrame.item.HeadFrameCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TabButtonList=_RU"TabButtonList"
headFrameInfoList=nil
function ctor(a,b)
super.ctor(a,b)
a.proxy=HeadFrameProxy:ins()
a.headFrameInfoList={}
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)
a:initlayout()
a:setOutSideClose(true)
a:showPanel()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_head_avatarBox")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.button_get=a.panel:getUIByName("Button_get")
a.button_use=a.panel:getUIByName("Button_use")
a.button_get:enableTitleStroke(ccc3(130,36,15),1,true)
a.button_use:enableTitleStroke(ccc3(130,36,15),1,true)
a.image_userhead=a.panel:getUIByName("Image_gamer_head")
a.image_useravatarbox=a.panel:getUIByName("Image_gamer_avatarBox")
a.label_username=a.panel:getUIByName("Label_gamer_name")
a.label_avatarboxname=a.panel:getUIByName("Label_avatarbox_name")
a.label_introduced=a.panel:getUIByName("Label_avatarbox_des")
a.label_des=a.panel:getUIByName("Label_des")
a.listview=a.panel:getUIByName("ListView_avatar_box")
local b=a.panel:getUIByName("Label_title")
g.util.addLabelStroke(b,ccc3(79,32,0))
a.listViewAdapter=ListViewWithBaseCellAdapter:new()
a.listViewAdapter:regUI(a.listview,HeadFrameCell,140,-5,4,160,0)
a.curtabIndex=g.headFrameConst.HEADFRAME_TYPE_VIP
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local c={}
local d={}
local e=nil
for f,h in ipairs(a.proxy.headFrameTablist)do
local i=a.panel:getUIByName(h)
c[i]=function()a:tabClickHandler(f)end
i:setTitleOffsetPosition(ccp(2,5))
d[i]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
i:enableTitleStroke(ccc3(38,23,23),1,true)
end
a.tabButtons:setButtons(c)
a.tabButtons:setTouchBeginSoundMap(d)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function tabClickHandler(a,b)
a.curtabIndex=b
a.proxy:setNowFrameId()
a:refreshList()
a:refreshInfo()
local c=false
for d,e in ipairs(a.headFrameInfoList)do
if e["id"]==a.proxy:getNowFrameId()then
c=true
a.listViewAdapter:selectedIndex(d)
end
end
if not c then
a.proxy:setNowFrameId(0)
a.listViewAdapter:selectedIndex(1)
end
for f,g in ipairs(a.proxy.headFrameTablist)do
local h=a.panel:getUIByName(g)
if a.curtabIndex==f then
h:enableTitleStroke(ccc3(92,51,32),1,true)
else
h:enableTitleStroke(ccc3(38,23,23),1,true)
end
end
end
function createTabEvent(a)
local b={}
b["Button_get"]=function()a:toGetTouchEvent()end
b["Button_use"]=function()a:useTouchEvent()end
return b
end
function createTabSound(a)
local b={}
b["Button_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_use"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function toGetTouchEvent(a)
local b=function(...)
g.moduleManager.close(g.panelNameConst.changeHeadFramePanel)
g.moduleManager.close(g.panelNameConst.userInfoPanel)
end
a.proxy:linkPanel(a.proxy:getNowFrameId(),b)
end
function useTouchEvent(a)
local b=function()
a:refreshInfo()
a:refreshList()
for b,c in ipairs(a.headFrameInfoList)do
if c["id"]==a.proxy:getNowFrameId()then
a.listViewAdapter:selectedIndex(b)
end
end
end
a.proxy:setUserHeadFrameId(a.proxy:getNowFrameId(),b)
end
function showPanel(a)
a.image_useravatarbox:setVisible(false)
a.label_username:setZOrder(2)
a.useravatarbox=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,0,nil,g.priceTypeConst.TYPE_5)
a.image_userhead:addChild(a.useravatarbox)
a.useravatarbox:setZOrder(1)
if not a.userImage then
local b=g.mainData.herosData:getMajorHeroInfo()
local c=b:getQuality()
a.userImage=g.userHeadManager:getUserHead(g.pid,nil,100,100,g.mainData.userdata.utid,NOTE_USERHEAD,b:getQuality(),g.mainData.userdata.dress_id)
a.userImage:setAnchorPoint(CCPoint(0.5,0.5))
a.image_userhead:addNode(a.userImage)
end
a.label_username:setText(a.proxy:getPlayerName())
local d=a.proxy:getFrameTypeById(a.proxy:getNowFrameId())
a.curtabIndex=d or g.headFrameConst.HEADFRAME_TYPE_VIP
local e=a.panel:getUIByName(a.proxy.headFrameTablist[a.curtabIndex])
e:enableTitleStroke(ccc3(92,51,32),1,true)
a.tabButtons:setDefaultSelect(e)
a:refreshInfo()
a:refreshList()
for f,h in ipairs(a.headFrameInfoList)do
if h["id"]==a.proxy:getNowFrameId()then
a.listViewAdapter:selectedIndex(f)
end
end
end
function refreshInfo(a,b)
a.useravatarbox:setHeadFrameId(a.proxy:getNowFrameId(),100)
local c=a.proxy:getFrameInfoById(a.proxy:getNowFrameId())
a.label_avatarboxname:setText(c["frameName"])
a.label_introduced:setText(c["introduction"])
if a.curtabIndex==g.headFrameConst.HEADFRAME_TYPE_KING then
a.label_des:setVisible(true)
else
a.label_des:setVisible(false)
end
if c["isHave"]then
a.button_get:setVisible(false)
a.button_use:setVisible(not c["isUse"])
else
a.button_get:setVisible(true)
a.button_use:setVisible(false)
end
end
_B(_M,"refreshList",1806)
function getListData(a)
a.headFrameInfoList={}
local b=a.proxy:getHeadFrameList(a.curtabIndex)
for c,d in ipairs(b)do
a.headFrameInfoList[c]=a.proxy:getFrameInfoById(nil,d)
a.headFrameInfoList[c].showFn=function(...)a:refreshInfo()end
end
local e=a.proxy:getFrameInfoById(0)
e.showFn=function(...)a:refreshInfo()end
table.insert(a.headFrameInfoList,1,e)
return a.headFrameInfoList
end
function dispose(a)
a.proxy:setNowFrameId(nil)
a.useravatarbox:dispose(true)
a.proxy=nil
super.dispose(a)
end
function getName(a)return g.panelNameConst.changeHeadFramePanel end end)
_R("game/modules/headFrame/HeadFrameProxy",function(...) module(...,_SC"BaseProxy",_PS)
headFrameTablist={"Button_avatarbox_vip","Button_avatarbox_topking","Button_avatarbox_topking_0"}
_ins=nil
_B(_M,"ins",951)
function ctor(a)
super.ctor(a)
a.headFrameList=nil
a.headDb=nil
a.nowFrameId=nil
end
function getPlayerName(a)return g.mainData.userdata.uname end
function getPlayerHead(a)return g.mainData.userdata.uname end
function _moduleRequestMethodName(a)
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_100)then
return g.netConst.CS_TOPKING_GET_INFO
end
end
_B(_M,"parseData",1255,"_isModuleRequestRepeat",6)
function getFrameInfoById(a,b,c)
if not c then
local d=a:getHeadFrameDbData()
for e,f in ipairs(d)do
if f["id"]==b then
c=f
end
end
end
local g={
id=0,
introduction=lang("translate_1054"),
resType=0,
resName="",
frameType=0,
frameName=lang("translate_1055"),
isHave=true,
isUse=0==a:getUserHeadFrameId(),
}
if b~=0 and c then
g.id=c["id"]
g.introduction=c["avatar_box_des"]
g.resName=c["avatar_box_source"]
g.frameType=c["avatar_box_class"]
g.resType=c["avatar_box_type"]
g.frameName=c["avatar_box_name"]
g.isHave=a:getIsCanUseFrame(c["id"])
g.isUse=c["id"]==a:getUserHeadFrameId()
end
return g
end
function getFrameTypeById(a,b)
local c=a:getHeadFrameDbData()
for d,e in ipairs(c)do
if e["id"]==b then
return e["avatar_box_class"]
end
end
end
function getHeadFrameList(a,b)
if not a.headFrameList then
a.headFrameList={}
local c=a:getHeadFrameDbData()
for d,e in ipairs(c)do
local f=e["avatar_box_class"]
if not a.headFrameList[f]then a.headFrameList[f]={}end
table.insert(a.headFrameList[f],e)
end
end
return a.headFrameList[b]or{}
end
function getHeadFrameDbData(a)
if a.headDb then return a.headDb end
local b=g.databaseManager.headFrameReader:getAllIds()
a.headDb={}
for c,d in ipairs(b)do
local e=g.databaseManager.headFrameReader:getRowById(d)
table.insert(a.headDb,e)
end
return a.headDb
end
function getUserHeadFrameId(a)return g.mainData.userdata:getHeadFrameId()end
function setNowFrameId(a,b)a.nowFrameId=b end
function getNowFrameId(a)
if not a.nowFrameId then
a.nowFrameId=a:getUserHeadFrameId()or 0
end
return a.nowFrameId
end
function setUserHeadFrameId(a,b,c)
if b then
local d=function(d,e)a:onsetUserHeadFrameId(d,e,b,c)end
g.network:sendMsg(g.netConst.CS_HEADFRAME_CHANGE,d,{b})
end
end
function onsetUserHeadFrameId(a,b,c,d,e)
g.mainData.userdata:setHeadFrameId(d)
sendNotification(g.noteConst.USER_HEADFRAME_CHANGE)
if e then e()end
end
function linkPanel(a,b,c)
local d=a:getHeadFrameDbData()
for e,f in ipairs(d)do
if f["id"]==b then
local h=f["avatar_box_class"]
if g.headFrameConst.HEADFRAME_TYPE_VIP==h then
if c then c()end
elseif g.headFrameConst.HEADFRAME_TYPE_KING==h then
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_100)then
if c then c()end
end
end
g.linkTargetManager:linkById(f["avatar_box_link"])
return
end
end
end
function getIsCanUseFrame(a,b)
local c=a:getHeadFrameDbData()
local d=nil
for e,f in ipairs(c)do
if f["id"]==b then
d=f
break
end
end
if not d then return false end
local h=d["avatar_box_class"]
if g.headFrameConst.HEADFRAME_TYPE_VIP==h then
return g.mainData.userdata.vip>=d["avatar_box_limit"][1]
elseif g.headFrameConst.HEADFRAME_TYPE_KING==h then
local i=g.mainData.topKingData:getUnlockHeadId()
if d["id"]==i then return true end
elseif g.headFrameConst.HEADFRAME_TYPE_ACTIVITY==h then
local j=g.mainData.userdata["va_avatar"]
if j then
for k,l in pairs(j)do
if l==b then
return true
end
end
end
end
return false
end
_B(_M,"essentialData",685) end)
_R("game/modules/headFrame/item/HeadFrameCell",function(...) module(...,_SU"BaseListViewCell",_PS)
HeadFrameProxy=_RM"headFrame.HeadFrameProxy"
UIEffectUtil=_RU"UIEffectUtil"
imageHeadFrame=nil
effectHeadFrame=nil
effectRes=nil
function ctor(a)
super.ctor(a)
a.proxy=HeadFrameProxy:ins()
a.imageHeadFrame=nil
a.effectHeadFrame=nil
a.effectRes=nil
a:initlayout()
a:addImageTouchEvent()
end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_head_avatarBox_item")
a:addChild(a.panel)
a.Image_bg=a.panel:getUIByName("Image_avatarBox_bg")
a.Image_frame=a.panel:getUIByName("Image_avatarBox")
a.Image_select=a.panel:getUIByName("Image_avatarBox_choose")
a.Image_lock=a.panel:getUIByName("Image_lock")
a.Label_nothing=a.panel:getUIByName("Label_nothing")
a.Label_inuse=a.panel:getUIByName("Label_inuse")
end
function setData(a,b,c)
super.setData(a,b,c)
a.showFn=b.showFn
a.data=b
a.Image_lock:setVisible(not b["isHave"])
a.Label_inuse:setVisible(b["isUse"])
a.Image_select:setVisible(false)
a.Image_select:setZOrder(1)
if b["resType"]==g.headFrameConst.HEADFRAME_RES_TYPE_IMAGE then
if a.effectHeadFrame then a.effectHeadFrame:setVisible(false)end
if b["resName"]and b["resName"]~=""then
local d=g.resPathConst.PublicSource.."avatar_box/"..b["resName"]..".png"
a.Image_frame:loadTexture(d)
end
a.Image_frame:setScale(100/120)
a.Image_frame:setVisible(true)
elseif b["resType"]==g.headFrameConst.HEADFRAME_RES_TYPE_EFFECT then
if a.Image_frame then a.Image_frame:setVisible(false)end
local e="common/"..b["resName"]
if e==a.effectRes and a.effectHeadFrame then
a.effectHeadFrame:setVisible(true)
return
end
a:clearEffectRes()
a:removeEffect()
g.assetManager:loadRes(e)
a.effectRes=e
a.effectHeadFrame=UIEffectUtil:playArmature(b["resName"],nil,ccp(0,0),0,a.Image_bg,0,nil,nil,100/120)
end
if b["id"]==0 and a.proxy:getUserHeadFrameId()~=0 then
a.Label_nothing:setVisible(true)
else
a.Label_nothing:setVisible(false)
end
if b["id"]==0 then
a.Image_frame:setVisible(false)
end
end
function addImageTouchEvent(a)
local b=function(b,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
a:cellSelectedBySelf()
end
end
a.Image_bg:setTouchEnabled(true)
a.Image_bg:addTouchEventListener(b)
end
function setSelected(a,b)
a.Image_select:setVisible(true)
a.proxy:setNowFrameId(a.data["id"])
if a.showFn then
a.showFn(a.index)
end
end
function cancelSelected(a)a.Image_select:setVisible(false)end
_B(_M,"clearEffectRes",2574)
function removeEffect(a)
if a.effectHeadFrame then
a.effectHeadFrame:removeFromParentAndCleanup()
a.effectHeadFrame=nil
end
end
function dispose(a)
a:clearEffectRes()
a:removeEffect()
super.dispose(a)
end end)
_R("game/modules/headFrame/item/HeadFrameNode",function(...) module(...,_SU"BaseUI",_PS)
HeadFrameProxy=_RM"headFrame.HeadFrameProxy"
UIEffectUtil=_RU"UIEffectUtil"
imageHeadFrame=nil
effectHeadFrame=nil
effectRes=nil
maxFrameSize=120
_B(_M,"createInstance",239)
function ctor(a)
super.ctor(a)
a.proxy=HeadFrameProxy:ins()
a.imageHeadFrame=nil
a.resSize=nil
a.effectHeadFrame=nil
a.effectRes=nil
a.headFrameInfo=nil
a.isNeedPos=nil
a:initlayout()
end
function initlayout(a)a:addLabelName()end
_B(_M,"addLabelName",6142)
function setData(a,b,c,d)
local e=nil
if c then
e=g.priceTypeConst.getIconWidthByType(c)
end
a:setHeadFrameId(b,e,d)
end
function setHeadFrameId(a,b,c,d)
if not b then return end
a.isNeedPos=d
a.resSize=c or maxFrameSize
a.headFrameInfo=nil
if b==0 then
a.headFrameInfo={}
if a.imageHeadFrame then a.imageHeadFrame:setVisible(false)end
if a.effectHeadFrame then a.effectHeadFrame:setVisible(false)end
end
if not a.headFrameInfo then
local e=a.proxy:getHeadFrameDbData()
for f,h in ipairs(e)do
if h["id"]==b then
a.headFrameInfo=h
end
end
end
if a.headFrameInfo==nil then
Logger.showWarning(string.format("headframe id=%d no data",b))
a.headFrameInfo={}
end
if a.headFrameInfo["avatar_box_type"]==g.headFrameConst.HEADFRAME_RES_TYPE_IMAGE then
if a.effectHeadFrame then a.effectHeadFrame:setVisible(false)end
local i=g.resPathConst.PublicSource.."avatar_box/"..a.headFrameInfo["avatar_box_source"]..".png"
if not a.imageHeadFrame then
a.imageHeadFrame=ImageView:create()
a.imageHeadFrame:setAnchorPoint(CCPoint(0.5,0.5))
a:addChild(a.imageHeadFrame)
end
a.imageHeadFrame:setScale(a.resSize/maxFrameSize)
a.imageHeadFrame:loadTexture(i)
a.imageHeadFrame:setVisible(true)
if a.isNeedPos then
a.imageHeadFrame:setPosition(ccp(a.resSize/2,a.resSize/2))
a.imageHeadFrame:setScale((a.resSize-15)/maxFrameSize)
end
elseif a.headFrameInfo["avatar_box_type"]==g.headFrameConst.HEADFRAME_RES_TYPE_EFFECT then
if a.imageHeadFrame then a.imageHeadFrame:setVisible(false)end
a:clearEffectRes()
a:removeEffect()
a.effectRes=effectPath
a:addEffect(a.headFrameInfo["avatar_box_source"],a:getEffectPath(),a.resSize)
end
end
function addEffect(a,b,c,d)
local e={}
e.type=g.modelConst.MT_NORMALEFFECT
e.motion_id=b
e.path=c
a.effectHeadFrame=g.actionDisplayManager:getActionSprite(e)
a:addNode(a.effectHeadFrame)
a.effectHeadFrame:play()
a.effectHeadFrame:setScale(d/maxFrameSize)
if a.isNeedPos then
a.effectHeadFrame:setPosition(ccp(d/2,d/2))
a.effectHeadFrame:setScale((a.resSize-15)/maxFrameSize)
end
end
function getEffectPath(a)return"common/"end
_B(_M,"clearEffectRes",2574)
function showName(a,b)
a.labelName:setVisible(b)
a.labelName:setText(a.headFrameInfo["avatar_box_name"])
if(b)then
g.util.addLabelStrokeHex(a.labelName,"000000",1)
a.labelName:setPositionY(0)
local c=a.labelName:getSize().height
a.imageHeadFrame:setPositionY(a.imageHeadFrame:getPositionY()+c)
a.labelName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.headFrameInfo["avatar_box_quality"]or 1)))
end
local d=a.resSize/100
local e=a.labelName:getStringLength()
if e<15 then
a.labelName:setFontSize(20*d)
elseif e>=15 and e<18 then
a.labelName:setFontSize(18*d)
elseif e>=18 and e<21 then
a.labelName:setFontSize(16*d)
elseif e>=21 then
a.labelName:setFontSize(14*d)
end
a.labelName:setPosition(ccp(a.resSize/2,0))
end
function removeEffect(a)
if a.effectHeadFrame then
a.effectHeadFrame:dispose()
a.effectHeadFrame:removeFromParentAndCleanup(true)
a.effectHeadFrame=nil
end
end
function removeImage(a)
if a.imageHeadFrame then
a.imageHeadFrame:removeFromParentAndCleanup(true)
a.imageHeadFrame=nil
end
end
function dispose(a)
a.proxy=nil
a.headFrameInfo=nil
a.resSize=nil
a:clearEffectRes()
a:removeEffect()
a:removeImage()
super.dispose(a)
end end)
