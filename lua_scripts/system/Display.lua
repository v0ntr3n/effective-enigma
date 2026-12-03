module(...,package.seeall)
winsize=CCDirector:sharedDirector():getVisibleSize()
width=winsize.width
height=winsize.height
function getRunningScene(a)
return CCDirector:sharedDirector():getRunningScene()
end
