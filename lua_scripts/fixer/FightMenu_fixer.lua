module(...,package.seeall)
function addFun_pauseHandler(a,b,c)
b.pauseHandler=function(a)
if(not _FIGHTLOGIC or _FIGHTLOGIC.allfight_over)then
return
end
sendNotification("showFightPauseView")
AudioEngine.playEffectByID(2)
local b=CCDirector:sharedDirector():getRunningScene()
local d=CCRenderTexture:create(b:getContentSize().width,b:getContentSize().height);
d:begin();
b:visit();
d:endToLua();
local e=CCDirector:sharedDirector():getRunningScene():getContentSize()
sendNotification(g.noteConst.TOP_VIEW_VISIBLE)
local f=g.util:screenShot(b,e.width,e.height)
f:setColor(ccc3(200,200,200))
local h=CCScene:create()
h:setPosition(CCDirector:sharedDirector():getRunningScene():getPosition())
local i=c:new(f)
h:addChild(i)
CCDirector:sharedDirector():pushScene(h)
end
end
