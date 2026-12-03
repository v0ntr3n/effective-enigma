module("AudioEngine",package.seeall)
local sharedEngine=SimpleAudioEngine:sharedEngine()
local backgroundMusic="backgroundMusic"
local effect="effect"
if(not CCUserDefault:sharedUserDefault():getBoolForKey("isNotFirstTime"))then
CCUserDefault:sharedUserDefault():setBoolForKey("isNotFirstTime",true)
CCUserDefault:sharedUserDefault():setBoolForKey(backgroundMusic,true)
CCUserDefault:sharedUserDefault():setBoolForKey(effect,true)
end
currentMusic=nil
lastMusic=nil
local _mainEffectId=nil
local isMusic=CCUserDefault:sharedUserDefault():getBoolForKey(backgroundMusic)
local isEffect=CCUserDefault:sharedUserDefault():getBoolForKey(effect)
local _effectMap=nil
local _timerId=nil
local _time_delay=50
local _vol_time_id=-1
local _isVolDucked=false
local _savedMusicVol=1
local _effectHandleMap={}
local _delayEffectTimers={}
local _delaySceneTags={}
local function _clearDelayedEffects()
if g and g.timerManager and next(_delayEffectTimers)~=nil then
for a,b in pairs(_delayEffectTimers)do
if b and b>0 then
g.timerManager:removeMsTimer(b)
end
_delayEffectTimers[a]=nil
end
else
_delayEffectTimers={}
end
if next(_delaySceneTags)~=nil then
local c=CCDirector and CCDirector:sharedDirector():getRunningScene()or nil
for d,e in pairs(_delaySceneTags)do
if c and c.stopActionByTag then
c:stopActionByTag(d)
end
_delaySceneTags[d]=nil
end
end
end
local function _clearDelayedEffectByID(a)
if a==nil then
return
end
local b=_delayEffectTimers[a]
if b~=nil then
_delayEffectTimers[a]=nil
if g and g.timerManager and b>0 then
g.timerManager:removeMsTimer(b)
end
end
if _delaySceneTags[a]then
_delaySceneTags[a]=nil
local c=CCDirector and CCDirector:sharedDirector():getRunningScene()or nil
if c and c.stopActionByTag then
c:stopActionByTag(a)
end
end
end
function kill()
_removeVolDownTimer(true)
stopAllEffects()
stopMusic(true)
_effectMap=nil
_effectHandleMap={}
currentMusic=nil
lastMusic=nil
_mainEffectId=nil
removeTimer()
end
function getAudioPath(a)
return"sound/"..a..".mp3"
end
function isBackgroundMusicOpen()
return isMusic
end
function isEffectOpen()
return isEffect
end
function setBackgroundMusicSwitch(a,b)
isMusic=a
CCUserDefault:sharedUserDefault():setBoolForKey(backgroundMusic,a)
if b==true then return end
if(a)then
if(isMusicPlaying())then
resumeMusic()
elseif(lastMusic)then
playMusic(lastMusic)
end
else
stopMusic()
end
end
function setEffectsSwitch(a)
isEffect=a
CCUserDefault:sharedUserDefault():setBoolForKey(effect,a)
if(a)then
resumeAllEffects()
if _mainEffectId then playEffectByID(_mainEffectId,true)end
else
stopAllEffects()
end
end
function getMusicVolume()
if not sharedEngine then return 1 end
return sharedEngine:getBackgroundMusicVolume()
end
function setMusicVolume(a)
if not sharedEngine then return end
sharedEngine:setBackgroundMusicVolume(a)
end
function isMusicPlaying()
if not sharedEngine then return false end
return sharedEngine:isBackgroundMusicPlaying()
end
function playMusic(a,b)
if(not a)then
return
end
_volDownTimerHandler()
if currentMusic==a then return end
currentMusic=a
lastMusic=a
if(not isMusic)then
return
end
local c=true
if nil~=b then
c=b
end
if sharedEngine then
sharedEngine:playBackgroundMusic(getAudioPath(a),c)
end
end
function stopMusic(a)
local b=false
if nil~=a then
b=a
end
currentMusic=nil
if sharedEngine then
sharedEngine:stopBackgroundMusic(b)
end
end
function preloadMusic(a)
if(not isMusic)then
return
end
if sharedEngine then
sharedEngine:preloadBackgroundMusic(getAudioPath(a))
end
end
function pauseMusic()
if sharedEngine then sharedEngine:pauseBackgroundMusic()end
end
function resumeMusic()
if sharedEngine then sharedEngine:resumeBackgroundMusic()end
end
function rewindMusic()
if sharedEngine then sharedEngine:rewindBackgroundMusic()end
end
function willPlayMusic()
if not sharedEngine then return false end
return sharedEngine:willPlayBackgroundMusic()
end
function pauseAllAudio()
if isBackgroundMusicOpen()then
pauseMusic()
end
if isEffectOpen()then
pauseAllEffects()
end
end
function resumeAllAudio()
if isBackgroundMusicOpen()then
resumeMusic()
end
if isEffectOpen()then
resumeAllEffects()
end
end
function getEffectsVolume()
if not sharedEngine then return 1 end
return sharedEngine:getEffectsVolume()
end
function setEffectsVolume(a)
if sharedEngine then sharedEngine:setEffectsVolume(a)end
end
function playEffectByID(a,b,c)
if b then _mainEffectId=a end
if(not isEffect)then return nil end
if not(g and g.databaseManager and g.databaseManager.soundReader)then return nil end
local d=g.databaseManager.soundReader:getRecord(a)
if not d then return nil end
if(d.delay_time and not c)then
_clearDelayedEffectByID(a)
if g and g.timerManager then
local e=g.timerManager:addMsTimer(function()
_delayEffectTimers[a]=nil
playEffectByID(a,b,true)
end,d.delay_time,nil,1)
if e and e>0 then
_delayEffectTimers[a]=e
end
else
local f=CCDirector:sharedDirector():getRunningScene()
if f and g and g.util then
_delaySceneTags[a]=true
g.util:performWithDelay(f,function()
_delaySceneTags[a]=nil
playEffectByID(a,b,true)
end,d.delay_time/1000):setTag(a)
end
end
return nil
end
if not _filterEffect(a,d)then return nil end
local h=d.resource
if(h=="empty")then
return nil
end
local i=(d.is_loop==1)
if(g and g.config and not g.config.currentOS and rawget(_G,"winDebugPrint"))then
winDebugPrint("**********播放音效************")
winDebugPrint("音效ID:"..tostring(a).."音效名字:"..tostring(h))
winDebugPrint("*****************************")
end
if i==false then
local j=d.lower_sound_percent
if j and j~=""then
local k=d.sound_time
if not _isVolDucked then
_savedMusicVol=getMusicVolume()
_isVolDucked=true
end
setMusicVolume(j)
_addVolDownTimer(k)
end
end
local l=string.format("Effect_%s",a)
local m=_playEffect(h,i)
if _effectMap and _effectMap[l]then
_effectMap[l].t=_effectMap[l].t or{}
table.insert(_effectMap[l].t,m)
end
_effectHandleMap[a]=m
return m
end
function playMusicByID(a,b,c,d)
if not(g and g.databaseManager and g.databaseManager.musicReader)then return end
c=c or 1
local e=g.databaseManager.musicReader:getRowById(a)
if not e or not e.resource then return end
local f=e.resource[c]
if not d then
b=(e.is_loop==1)
end
if(g and g.config and not g.config.currentOS and rawget(_G,"winDebugPrint"))then
winDebugPrint("**********播放背景音乐************")
winDebugPrint("背景音乐ID:"..tostring(a).."背景音乐名字:"..tostring(f))
winDebugPrint("********************************")
end
playMusic(f,b)
end
function _playEffect(a,b)
local c=false
if nil~=b then
c=b
end
if not sharedEngine then return nil end
return sharedEngine:playEffect(getAudioPath(a),c)
end
function stopAllEffects()
if sharedEngine then
sharedEngine:stopAllEffects()
end
_clearDelayedEffects()
_removeVolDownTimer(true)
_effectMap={}
_effectHandleMap={}
removeTimer()
end
function stopEffectByID(a)
stopEffect(_effectHandleMap[a])
_effectHandleMap[a]=nil
_clearDelayedEffectByID(a)
end
function stopEffect(a)
if not a then return end
if sharedEngine then
sharedEngine:stopEffect(a)
end
if not _effectMap or not next(_effectMap)then
removeTimer()
return
end
for b,c in pairs(_effectMap)do
local d=nil
if c and c.t then
for e,f in ipairs(c.t)do
if f==a then
d=b
break
end
end
if d==b then
_effectMap[d]=nil
break
end
end
end
if not next(_effectMap)then removeTimer()end
end
function unloadEffect(a)
if sharedEngine then
sharedEngine:unloadEffect(getAudioPath(a))
end
end
function preloadEffect(a)
if(not isEffect)then
return
end
if sharedEngine then
sharedEngine:preloadEffect(getAudioPath(a))
end
end
function pauseEffect(a)
if sharedEngine and a then sharedEngine:pauseEffect(a)end
end
function resumeEffect(a)
if sharedEngine and a then sharedEngine:resumeEffect(a)end
end
function pauseAllEffects()
if sharedEngine then sharedEngine:pauseAllEffects()end
end
function resumeAllEffects(a)
if sharedEngine then sharedEngine:resumeAllEffects()end
end
function _addVolDownTimer(a)
_removeVolDownTimer(false)
if g and g.timerManager and a and tonumber(a)and tonumber(a)>0 then
_vol_time_id=g.timerManager:addMsTimer(_volDownTimerHandler,tonumber(a),nil,1)
end
end
function _removeVolDownTimer(a)
if _vol_time_id and _vol_time_id>0 and g and g.timerManager then
g.timerManager:removeMsTimer(_vol_time_id)
end
_vol_time_id=-1
if a and _isVolDucked then
setMusicVolume(_savedMusicVol or 1)
_isVolDucked=false
end
end
function _volDownTimerHandler()
if _isVolDucked then
setMusicVolume(_savedMusicVol or 1)
_isVolDucked=false
else
setMusicVolume(1)
end
_removeVolDownTimer(false)
end
function _getEffectDelayByID(a)
local b=g.databaseManager.soundReader:getEffectLimitTime(a)
return math.ceil((b or 0)/_time_delay)
end
function _filterEffect(a,b)
_effectMap=_effectMap or{}
local c=string.format("Effect_%s",a)
if _effectMap[c]then return false end
for d,e in ipairs(b["repeat_limit_ids"]or{})do
if(e~=a)then
local f=string.format("Effect_%s",e)
if _effectMap[f]then
return false
end
end
end
local h=_getEffectDelayByID(a)
if h<=0 then
return true
else
_effectMap[c]=_effectMap[c]or{}
_effectMap[c].n=h
if g and g.timerManager then
_timerId=_timerId or g.timerManager:addMsTimer(_timerHandler,_time_delay,nil,0)
end
return true
end
end
function _timerHandler()
if not _effectMap or not next(_effectMap)then
removeTimer()
else
for a,b in pairs(_effectMap)do
_effectMap[a].n=b.n-1
if _effectMap[a].n<=0 then
_effectMap[a]=nil
end
end
if not next(_effectMap)then
removeTimer()
end
end
end
function removeTimer()
if _timerId and g and g.timerManager then
g.timerManager:removeMsTimer(_timerId)
end
_timerId=nil
end
