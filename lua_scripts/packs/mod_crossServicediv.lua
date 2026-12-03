local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RU=_P.ru
_R("game/modules/crossServicediv/CrossServicedivButtonCell",function(...) module(...,_SU"BaseListViewCell",_PS)
MainMenuBtn=_RM"main.menu.MainMenuBtn"
MenuButtonDto=_RM"main.menu.MenuButtonDto"
_B(_M,"ctor",223)
function setData(a,b,c)super.setData(a,b,c)a:setButton()end
function setButton(a)
local b=MainMenuBtn:new(a.data)
local c=MenuButtonDto:new()
c:setData(a.data)
b:setPositionY(12)
a:addChild(b)
end end)
_R("game/modules/crossServicediv/CrossServicedivLevelPanel",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",1891)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_cross_servicediv_level")
a:addChild(a.panel)
a.panel:setPosition(ccp(300,420))
a.lb_worddes=a.panel:getUIByName("Label_worddes")
a.lb_worddes_level=a.panel:getUIByName("Label_worddes_level")
a.lb_wordname=a.panel:getUIByName("Label_wordname")
a.lb_worddes_now=a.panel:getUIByName("Label_worddes_now")
g.util.addLabelStroke(a.lb_worddes,ccc3(0x2b,0x18,0x10))
g.util.addLabelStroke(a.lb_wordname,ccc3(0x2b,0x18,0x10))
g.util.addLabelStroke(a.lb_worddes_level,ccc3(0x2b,0x18,0x10))
g.util.addLabelStroke(a.lb_worddes_now,ccc3(0x2b,0x18,0x10))
end
function setData(a,b)a.lb_worddes:setText(b["des"])a.lb_worddes_level:setText(b["level"])end
_B(_M,"setPosition",937,"setMenuOutSideClose",7458,"clearMenuRootLayout",1580,"clickOutSideHandler",1580,"createInstance",199) end)
_R("game/modules/crossServicediv/CrossServicedivPanel",function(...) module(...,_SU"BasePanel",_PS)
CrossServicedivButtonCell=_RM"crossServicediv.CrossServicedivButtonCell"
CrossServicedivServerCell=_RM"crossServicediv.CrossServicedivServerCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LessTimeLabelAdapter=_RU"LessTimeLabelAdapter"
CrossServicedivLevelPanel=_RM"crossServicediv.CrossServicedivLevelPanel"
CrossServicedivProxy=_RM"crossServicediv.CrossServicedivProxy"
function ctor(a,b,c)
super.ctor(a)
a.id=c or 1
a.crossServicedivReader=g.databaseManager.crossServicedivReader:getRowById(a.id)
a.proxy=CrossServicedivProxy:ins()
a.proxy:getServerInfo(function(b)a:initLayout()end,a.id)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_cross_servicediv")
a:addWidget(a.panel)
a._image_title=a.panel:getUIByName("Image_title")
a._lb_stopTimeDes=a.panel:getUIByName("Label_stopTimedes")
a._lb_stopTime=a.panel:getUIByName("Label_stopTime")
a._listView_serverlist=a.panel:getUIByName("ListView_serverlist")
a._listView_page=a.panel:getUIByName("ListView_page")
g.util.addLabelStroke(a._lb_stopTimeDes,ccc3(0x2b,0x18,0x10))
g.util.addLabelStroke(a._lb_stopTime,ccc3(0x2b,0x18,0x10))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._list_server_adapter=ListViewWithBaseCellAdapter:new()
a._list_server_adapter:regUI(a._listView_serverlist,CrossServicedivServerCell,155,50,2,110,100)
a._list_page_adapter=ListViewWithBaseCellAdapter:new()
a._list_page_adapter:regUI(a._listView_page,CrossServicedivButtonCell,90,10)
a._list_page_adapter:setBoundariesGap(0,0,50,0)
if next(a.proxy.serverInfoData["info"])==nil then
g.alertSuspend:showAlert(lang("translate_2806"))
end
a._list_server_adapter:resetData(a.proxy.serverInfoData["info"])
local b=a:getFunButton()
a._list_page_adapter:resetData(b)
a.listviewPosX=a._listView_page:getPositionX()
a:setListViewPos(b)
local c=g.timeUtil:getSecondByString2(a.crossServicedivReader["start_time"])
local d=a.crossServicedivReader["during_start"]
local e=g.timeManager:getServerTime()
local f=d-(e-c)%d
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a._lb_stopTimeDes,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(f)
iconTexturePath=string.format("%s%s.png",g.resPathConst.PublicWordSource,a.crossServicedivReader["pic_resource"])
a._image_title:loadTexture(iconTexturePath)
end
function setListViewPos(a,b)
if#b<4 then
local c=g.config.designSize
local d=c.width*g.layerManager.selfAdaptation_scaleX
a._listView_page:setPositionX((1136-100*#b)/2-30)
else
a._listView_page:setPositionX(a.listviewPosX)
end
end
_B(_M,"_lessTimerChangeFunc",1049,"_lessTimerComplete",2)
function getFunButton(a)
local b={}
for c=1,a.crossServicedivReader["button_number"]do
table.insert(b,a.crossServicedivReader["button_"..c])
end
return b
end
function createTabEvent(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_word_level"]=function()a:wordLevel()end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_word_level"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function wordLevel(a)
a.wpanel=CrossServicedivLevelPanel:new()
a.panel:addChild(a.wpanel)
local b={}
b["des"]=a.crossServicedivReader["servicediv_des"]
b["level"]=g.util.convertNumToShortStr_2(a.proxy.serverInfoData["myInfo"]["average_fight_force"])
a.wpanel:setData(b)
end
function getName(a)return g.panelNameConst.crossServicedivPanel end
_B(_M,"dispose",2950) end)
_R("game/modules/crossServicediv/CrossServicedivProxy",function(...) module(...,_SC"BaseProxy",_PS)_ins=nil
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a.serverInfoData=nil end
function getServerInfo(a,b,c)
local d=function(c,d)a:onServerInfo(c,b)end
g.network:sendMsg("seperateTeam.getServerInfo",d,{c})
end
function onServerInfo(a,b,c)a.serverInfoData=b c(b)end end)
_R("game/modules/crossServicediv/CrossServicedivServerCell",function(...) module(...,_SU"BaseListViewCell",_PS)
CrossServicedivProxy=_RM"crossServicediv.CrossServicedivProxy"
function ctor(a)
super.ctor(a)
a.proxy=CrossServicedivProxy:ins()
a.myserverId=a.proxy.serverInfoData["myInfo"]["server_id"]
a:initLayout()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_cross_servicediv_cell")
a:addChild(a._panel)
a.Label_serverName=a._panel:getUIByName("Label_serverName")
a.Image_myself=a._panel:getUIByName("Image_myself")
a.Label_wordlv=a._panel:getUIByName("Label_wordlv")
a.Image_channel=a._panel:getUIByName("Image_channel")
g.util.addLabelStroke(a.Label_wordlv,ccc3(0,0,0))
end
function setData(a,b,c)
a.Label_serverName:setText("s"..b["server_id"]%10000)
a.Label_wordlv:setText(string.format(lang("translate_3148"),g.util.convertNumToShortStr_2(b["average_fight_force"])))
a.Image_myself:setVisible(a.myserverId==b["server_id"])
local d,e,f=g.util:getPlatformNameByID_2(b["server_id"])
a.Image_channel:loadTexture(e)
end
_B(_M,"dispose",965) end)
