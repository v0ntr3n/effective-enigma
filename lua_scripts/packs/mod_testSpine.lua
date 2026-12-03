local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _RU=_P.ru
_R("game/modules/testSpine/TestSpineScene",function(...) module(...,_SU"BaseScene",_PS)
Btn=_RU"Button"
SpineSprite=require("game.sprite.SpineSprite")
btnBg={"jsonUI/publicSource/button/public_button_xuanqu.png","",""}
function ctor(a,b,c)
super.ctor(a,b)
a:sceneReady()
a:_testLihui()
end
function _testLihuiOffsetSprite(a)
LihuiOffsetSprite=require("ui.lihui.LihuiOffsetSprite")
local b=LihuiOffsetSprite:new()
a:addChild(b)
b:setId(22)
end
function _testSpine(a)
a._spine=g.spineSpriteManager:getUserRoleSpineSprite(116)
a:addChild(a._spine)
a._spine:setPositionX(568)
end
function _testLihui(a)
local b=1
a._bgSpine=g.spineSpriteManager:getLihuiSprite(1138)
a:addChild(a._bgSpine)
a._bgSpine:setPositionX(568)
a._bgSpine:setScale(b)
a._bgSpine:setAnchorPoint(ccp(0.5,0.5))
end
function addSpineSprite(a)
a.pos=ccp(250,0)
a.sp=SpineSprite:new("spineRes/test/nvzhu.json","spineRes/test/nvzhu.atlas",0.5)
a:addChild(a.sp)
a.sp:setPosition(a.pos)
a.sp:playAnimation("STAND")
a.sp:addEventListener(1,function(a)print("in start",a)end)
a.sp:addEventListener(2,function(a)print("in end",a)end)
a.sp:getAnimationSize()
end
_B(_M,"testHandler",2)
function eventHandler(a,b,c)
local d=c.eventData
local e=d.name
if e=="play_effect"then
COPY_SUCCESS_WIN_STAR="copy/zhandoushengliTX_xingluo"
g.assetManager:loadRes(COPY_SUCCESS_WIN_STAR)
g.uiEffectUtil:playArmatureOnce("zhandoushengliTX_xingluo","zhandoushengliTX_xingluo",ccp(0,0),0,a.sp)
end
end
function addActionButton(a)
local b=a.sp:getAnimationSize()
for c=1,a.sp.animationNum do
local d=a.sp.animationArr[c]
local e=Btn:new{title=d,onClick=function()a:playAction(d)end,bgs=btnBg,}
local f=a.pos.x+b.width+300
local g=a.pos.y+(c-1)*60
a:_showBtn(e,ccp(f,g))
end
local h=Btn:new{title="加速",onClick=function()a:setTimeScale(0.5)end,bgs=btnBg,}
local i=Btn:new{title="减速",onClick=function()a:setTimeScale(-0.5)end,bgs=btnBg,}
local j=Btn:new{title="1倍速",onClick=function()a:setTimeScale(0)end,bgs=btnBg,}
a.psBtn=Btn:new{title="停止",onClick=function()a:_psHandler()end,bgs=btnBg,}
a.shaderBtn=Btn:new{title="石化",onClick=function()a:_shanderHandler()end,bgs=btnBg,}
a:_showBtn(h,ccp(a.pos.x-100,a.pos.y+400))
a:_showBtn(i,ccp(a.pos.x+20,a.pos.y+400))
a:_showBtn(j,ccp(a.pos.x+140,a.pos.y+400))
a:_showBtn(a.psBtn,ccp(a.pos.x+260,a.pos.y+400))
a:_showBtn(a.shaderBtn,ccp(a.pos.x+380,a.pos.y+400))
end
function playAction(a,b)a.sp:playAnimation(b,true)end
function setTimeScale(a,b)
a.timeScale=a.timeScale or 1
if b==0 then a.timeScale=1
else a.timeScale=a.timeScale+b end
a.sp:setTimeScale(a.timeScale)
end
_B(_M,"_showBtn",3415)
_isStop=false
function _psHandler(a)
if a._isStop then
a._isStop=false
a.psBtn:setTitleText("停止")
a.sp:resume()
else
a._isStop=true
a.psBtn:setTitleText("播放")
a.sp:pause()
end
end
_isShader=false
function _shanderHandler(a)
if a._isShader then
a._isShader=false
a.shaderBtn:setTitleText("石化")
a.sp:setGray(0)
else
a._isShader=true
a.shaderBtn:setTitleText("恢复")
a.sp:setGray(1)
end
end end)
