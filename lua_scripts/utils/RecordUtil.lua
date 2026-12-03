module(...,package.seeall)
moduleConfig=require("config.ModuleConfig")
local RECORDER_URL="https://audiochat.zuiyouxi.com:9003"
local kFlagAudio=1
local kFlagText=2
local kFlagBoth=3
local AudioAndTextCache={}
local AudioAndTextCacheIdArray={}
local maxCacheNum=30
local isHavePression=false
TargetIOS="ios"
TargetAndroid="android"
local platform=CCApplication:sharedApplication():getTargetPlatform()
if platform==kTargetIphone or platform==kTargetIpad or platform==kTargetMacOS then
platform=TargetIOS
elseif platform==kTargetAndroid then
platform=TargetAndroid
end
function initRecord()
if(isRecordOpen()==false)then
return
end
isHavePression=CAudioRecordAndPlay:getInstance():init(false)
checkRecordPermission()
if isHavePression~=0 then
print('RecordUtil:init failed');
end
CAudioRecordAndPlay:getInstance():setAudioCodec(2,12000)
return isHavePression
end
function addToAudioAndTextCache(a,b,c)
if(not AudioAndTextCache[a])then
table.insert(AudioAndTextCacheIdArray,a)
end
AudioAndTextCache[a]=AudioAndTextCache[a]or{}
AudioAndTextCache[a][b]=c
if(#AudioAndTextCacheIdArray>maxCacheNum)then
AudioAndTextCache[table.remove(AudioAndTextCacheIdArray,1)]=nil
end
end
function startRecord()
if(isRecordOpen()==false)then
return
end
print('start recording')
local a=CAudioRecordAndPlay:getInstance():startRecording();
if a~=0 then
Logger.showWarning('startRecording failed:%d',a);
else
end
return a
end
function stopRecord(a,b)
if(isRecordOpen()==false)then
return
end
local c=0
local d,e=CAudioRecordAndPlay:getInstance():stopRecording(c)
print(string.format("stop recording. len:%d, ms:%d",string.len(d),e))
if e<=0 then
print('empty recorded data')
return
end
if(a)then
sendRecorder(d,e,b)
end
return d,e
end
function sendRecorder(a,b,c)
local d={
ms=b,
len=string.len(a),
pid=g.pid,
time=os.time(),
project="sanguo2"
}
local e=string.format("pid%sms%slen%stime%sdfae8d317f6536",d.pid,d.ms,d.len,d.time)
d.hash=CCCrypto:md5(e,string.len(e),false);
local f=cjson.encode(d)
local h=string.len(f)
local i=string.char(h%256);
h=math.floor(h/256);
local j=string.char(h%256);
h=math.floor(h/256);
local k=string.char(h%256);
h=math.floor(h/256);
local l=string.char(h%256);
local m=l..k..j..i..f..a
local n=RECORDER_URL..'?method=audio.send'
local o=LuaHttpRequest:newRequest()
o:setRequestType(CCHttpRequest.kHttpPost)
o:setUrl(n)
o:setRequestData(m,string.len(m))
local p=CCArray:create()
p:addObject(CCString:create("Expect:"))
o:setHeaders(p)
o:setResponseScriptFunc(function(a,d)
local e=d:getResponseCode()
if(e==200)then
local f=d:getResponseData()
c(0,cjson.decode(f),b)
else
c(-1)
end
end)
CCHttpClient:getInstance():send(o)
o:release()
end
function getCurVoiceLevel()
local a=0
local b=CAudioRecordAndPlay:getInstance():getCurRecordDbLevel()
a=math.floor(b+100)
return a
end
function playRecordBy(a,b)
if(isRecordOpen()==false)then
return
end
local c=AudioAndTextCache[a]and AudioAndTextCache[a].audio
if(c)then
CAudioRecordAndPlay:getInstance():startPlayout(c,b,1)
else
local d=function(a,c,d)
if a==0 then
CAudioRecordAndPlay:getInstance():startPlayout(d,b,1)
else
b(a)
end
end
getSvrRecordOrTextById(a,kFlagAudio,d)
end
end
function stopPlayRecord()
if(isRecordOpen()==false)then
return
end
CAudioRecordAndPlay:getInstance():stopPlayout()
end
function getSvrRecordOrTextById(a,b,c,d)
local e=_M
if a==_M then
a,b,c=b,c,d
end
if b==kFlagAudio then
getSvrRecordOrTextFromWeb(a,kFlagAudio,function(b,d,e)
if(b~=0)then
c(-1)
else
local f
if(d.ret=="0")then
addToAudioAndTextCache(a,"audio",e)
c(0,d,e)
else
if(d.ret=="4")then
str=lang("RecUtil_1")
else
str=str..d.ret
end
c(-1)
end
end
end)
elseif b==kFlagText then
return e:getSvrRecordTextById(a,c)
else
end
end
function getSvrRecordTextById(a,b,c)
if a==_M then
a,b=b,c
end
local d=AudioAndTextCache[a]and AudioAndTextCache[a].text
if(d)then
b(d)
else
getSvrRecordOrTextFromWeb(a,kFlagText,function(c,d,e)
if(c~=0)then
b(lang("RecUtil_2"))
else
local f=lang("RecUtil_3")
if(d.ret=="0")then
f=d.asr
addToAudioAndTextCache(a,"text",d.asr)
elseif(d.ret=="16")then
f=lang("RecUtil_4")
else
f=f..d.ret
end
b(f)
end
end)
end
end
function getSvrRecordOrTextFromWeb(a,b,c)
local d=RECORDER_URL.."?method=audio.get&id="..a.."&flag="..b
local e=LuaHttpRequest:newRequest()
e:setRequestType(CCHttpRequest.kHttpGet)
e:setUrl(d)
e:setResponseScriptFunc(
function(a,b)
local d=b:getResponseCode()
if(d==200)then
local e=b:getResponseData()
local f=string.byte(e,1)
f=f*256+string.byte(e,2)
f=f*256+string.byte(e,3)
f=f*256+string.byte(e,4)
if f>string.len(e)-4 then
return
end
local g=string.sub(e,5,f+4)
print(g)
local h=string.sub(e,f+5,string.len(e))
local i=cjson.decode(g)
c(0,i,h)
else
c(-1)
end
end
)
CCHttpClient:getInstance():send(e)
e:release()
end
function checkRecordPermission(...)
if CCUserDefault:sharedUserDefault():getStringForKey("check_record_permisson")==""then
CCUserDefault:sharedUserDefault():setStringForKey("check_record_permisson","true")
else
GameUtil:checkRecordPermission()
end
local a=CCUserDefault:sharedUserDefault():getStringForKey("check_record_permisson")
local b=(a=="true")
if(platform==TargetAndroid)then
b=isHavePression
end
if(not b)then
if(not g.localDataManager:getNumber(g.localDataConst.fCheckMCPermisson))then
if(platform==TargetAndroid)then
CCMessageBox(lang("RecUtil_5"),lang("RecUtil_6"))
end
if(platform==TargetIOS)then
CCMessageBox(lang("RecUtil_7"),lang("RecUtil_8"))
end
end
g.localDataManager:setNumber(g.localDataConst.fCheckMCPermisson,1)
end
return b
end
function isRecordOpen()
return moduleConfig.recordUtil
end
