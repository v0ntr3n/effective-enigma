module(...,package.seeall)
TargetIOS="ios"
TargetAndroid="android"
local ANDROID_GAME_CLASS="com/babeltime/GameTemplate/GameTemplate"
local callStaticMethod=nil
local platform=CCApplication:sharedApplication():getTargetPlatform()
if platform==kTargetIphone or platform==kTargetIpad or platform==kTargetMacOS then
platform=TargetIOS
callStaticMethod=CCLuaObjcBridge.callStaticMethod
elseif platform==kTargetAndroid then
platform=TargetAndroid
callStaticMethod=CCLuaJavaBridge.callStaticMethod
end
local function createSig(a,b)
if type(a)~="table"then a={}end
local c={"("}
for d=1,#a do
local e=type(a[d])
if e=="number"then
c[#c+1]="F"
elseif e=="boolean"then
c[#c+1]="Z"
elseif e=="function"then
c[#c+1]="I"
else
c[#c+1]="Ljava/lang/String;"
end
end
c[#c+1]=")"..(b or"V")
return table.concat(c)
end
function _callPlatformStatic(a,b,c,d,e)
if platform==TargetIOS then
if a and b then
local f,g=callStaticMethod(a,b,c or{})
return g
end
elseif platform==TargetAndroid then
if d then
local h=e or{}
local i=createSig(h)
local j,k=callStaticMethod(ANDROID_GAME_CLASS,d,h,i)
return k
end
end
end
function showImagePicker(a,b)
local c=g.resourcePath.."/tempPath/"
return _callPlatformStatic("ImagePickerIOS","showImagePicker",{func=b,savePath=c},"GetImageFromCamera",{b,c})
end
function showImageSource(a,b)
local c=g.resourcePath.."/tempPath/"
return _callPlatformStatic("ImagePickerIOS","showImageSource",{func=b,savePath=c},"GetImageFromGallery",{b,c})
end
function addLocalNotification(a,b,c,d,e)
local f=b
if platform==TargetAndroid and d then
f=g.util:getDelayTimeFromNowToTime(b)
end
return _callPlatformStatic(
"iOSUtils",
"addLocalNotification",
{format=b,isFormat=d,text=c,key=e},
"addLocalNotification",
{f,d,c,e}
)
end
function removeLocalNotification(a,b)
return _callPlatformStatic("iOSUtils","removeLocalNotification",{key=b})
end
function showMemoryLabel(a,b)
return _callPlatformStatic("iOSUtils","showMemoryLabel",{isVisible=b})
end
function tryOC(a)
local b,c=callStaticMethod("ImagePickerIOS","tryOC",{})
return c
end
