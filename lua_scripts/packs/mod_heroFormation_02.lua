local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/heroFormation/component/attr/AttrItemAwakeGift",function(...) module(...,_SM"heroFormation.component.attr.AttrItemGift",_PS)
function initLayout(a)
super.initLayout(a)
a.image_title:loadTexture(g.resPathConst.PublicWordSource.."public_word_awaketianfu.png")
end
function setHeroInfo(a,b)a:_initGift(b.record,b["awake_rank"])end
function _initGift(a,b,c)
a._container:removeAllChildrenWithCleanup(true)
local d=#b["awake_gift_ids"]
if(d==0)then
a:setSize(CCSize(0,0))
a:setVisible(false)
return
end
a:setVisible(true)
local e=0
local f=150
local h=a:_getGiftNum(b)
if(h==0)then
local i=Label:create()
i:setColor(ccc3(0xec,0xd7,0xb7))
i:setFontSize(22)
i:setAnchorPoint(ccp(0.5,1))
a._container:addChild(i)
i:setText(lang("heroFormation_4"))
e=e+35
i:setPosition(ccp(225,e))
e=e+20
a.titlePanel:setPositionY(e)
local j=10
local k,l=a.panel:getSize().width,e+a.titlePanel:getSize().height
a:setSize(CCSize(k,l+j))
return
end
for m=d,1,-1 do
local n=b["awake_gift_ids"][m]
local o,p=n[1],n[2]
local q,r=a:_getColor(o<=c)
local s=g.databaseManager.herogiftReader:getRowById(p)
local t=a:_creatLabelName(r,s["name"])
a._container:addChild(t)
local u=nil
if(s["special_gift"]==1)then
u=ImageView:create()
u:loadTexture("jsonUI/publicSource/bg/public_bg_tianfudi.png")
a._container:addChild(u)
u:setAnchorPoint(ccp(0,1))
end
local v=s.des or lang("heroFormation_2")
local w=string.format("<tp=1,c=%s,fs=22,>%s@|",q,v)
if(o>c)then
w=string.format("<tp=1,c=ffc85c,fs=22,>"..lang("translate_939").."@|",o)..w
end
w="<>"..w
local x=a:_creatLabelDes(w)
a._container:addChild(x)
e=e+x:getTextHeight()+7
t:setPosition(ccp(35,e))
x:setPosition(ccp(f,e))
if(u)then
u:setPosition(ccp(-7,e+5))
end
end
e=e+3
a.titlePanel:setPositionY(e)
local y=10
a:setSize(CCSize(a.panel:getSize().width,e+a.titlePanel:getSize().height+y))
end end)
_R("game/modules/heroFormation/component/attr/AttrItemDarkGoldGift",function(...) module(...,_SM"heroFormation.component.attr.AttrItemGift",_PS)
function initLayout(a)
super.initLayout(a)
a.image_title:loadTexture(g.resPathConst.PublicWordSource.."public_word_anjin.png")
end
function setHeroInfo(a,b)a:_initGift(b.record,b["darkGold_rank"])end
function _initGift(a,b,c)
a._container:removeAllChildrenWithCleanup(true)
local d=#b["darkGold_gift"]
if(d==0)then
a:setSize(CCSize(0,0))
a:setVisible(false)
return
end
a:setVisible(true)
local e=0
local f=150
local h=a:_getGiftNum(b)
if(h==0)then
local i=Label:create()
i:setColor(ccc3(0xec,0xd7,0xb7))
i:setFontSize(22)
i:setAnchorPoint(ccp(0.5,1))
a._container:addChild(i)
i:setText(lang("heroFormation_4"))
e=e+35
i:setPosition(ccp(225,e))
e=e+20
a.titlePanel:setPositionY(e)
local j=10
local k,l=a.panel:getSize().width,e+a.titlePanel:getSize().height
a:setSize(CCSize(k,l+j))
return
end
for m=d,1,-1 do
local n=b["darkGold_gift"][m]
local o,p=n[1],n[2]
local q,r=a:_getColor(o<=c)
local s=g.databaseManager.herogiftReader:getRowById(p)
local t=a:_creatLabelName(r,s["name"])
a._container:addChild(t)
local u=nil
if(s["special_gift"]==1)then
u=ImageView:create()
u:loadTexture("jsonUI/publicSource/bg/public_bg_tianfudi.png")
a._container:addChild(u)
u:setAnchorPoint(ccp(0,1))
end
local v=s.des or lang("heroFormation_2")
local w=string.format("<tp=1,c=%s,fs=22,>%s@|",q,v)
if(o>c)then
w=string.format("<tp=1,c=ffc85c,fs=22,>"..lang("translate_2306").."@|",o)..w
end
w="<>"..w
local x=a:_creatLabelDes(w)
a._container:addChild(x)
e=e+x:getTextHeight()+7
t:setPosition(ccp(35,e))
x:setPosition(ccp(f,e))
if(u)then
u:setPosition(ccp(-7,e+5))
end
end
e=e+3
a.titlePanel:setPositionY(e)
local y=10
a:setSize(CCSize(a.panel:getSize().width,e+a.titlePanel:getSize().height+y))
end end)
_R("game/modules/heroFormation/component/attr/AttrItemDes",function(...) module(...,_SU"BaseUI",_PS)_titleLbl=nil
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_skill")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a._titleLbl=a.panel:getUIByName("Label_title")
a._titleLbl:setText(lang("hero_attr_title_des"))
a._container=a.panel:getUIByName("Panel_container")
a.image_title=a.panel:getUIByName("Image_title")
a.image_title:loadTexture(g.resPathConst.PublicWordSource.."public_word_jianjie2.png")
end
function setHtid(a,b)local c=g.databaseManager.heroReader:getRowById(b)a:_initDes(c)end
function setHeroInfo(a,b)a:_initDes(b.record)end
function _initDes(a,b)
a._container:removeAllChildrenWithCleanup(true)
local c=b["birth"]or lang("hero_attr_content_des_none")
local d=string.format("<tp=1,c=fee5b7,fs=22,><>%s@|",c)
local e,f=g.richTextUtil:hypertextToTable(d)
a._descLbl=g.richTextUtil:createRichTextFromTable(e,CCSize(a._container:getSize().width-30,0),f)
a._container:addChild(a._descLbl)
a._descLbl:setAnchorPoint(ccp(0,0))
a._descLbl:setPositionX(15)
a._descLbl:setPositionY(a._descLbl:getTextHeight()+5)
local h=a._descLbl:getTextHeight()+10
a.titlePanel:setPositionY(h)
local i=10
a:setSize(CCSize(a.panel:getSize().width,h+a.titlePanel:getSize().height+i))
end
_B(_M,"update",2,"createInstance",239) end)
_R("game/modules/heroFormation/component/attr/AttrItemDestinyDes",function(...) module(...,_SU"BaseUI",_PS)_titleLbl=nil
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_skill")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a._titleLbl=a.panel:getUIByName("Label_title")
a._titleLbl:setText(lang("hero_attr_title_destiny"))
a._container=a.panel:getUIByName("Panel_container")
a.image_title=a.panel:getUIByName("Image_title")
a.image_title:loadTexture(g.resPathConst.PublicWordSource.."public_word_jiangxing.png")
end
_B(_M,"setHtid",36)
function setHeroInfo(a,b)
a._container:removeAllChildrenWithCleanup(true)
local c=0
if(b["record"]["hero_destiny_ids"])then
local d=Label:create()
d:setColor(ccc3(0xbf,0xa2,0x75))
d:setFontSize(20)
d:setAnchorPoint(ccp(0,1))
d:setText(lang("hero_attr_content_destiny_2"))
c=c+20
d:setPosition(ccp(75,c))
a._container:addChild(d)
local e=Label:create()
e:setColor(ccc3(0xff,0xc8,0x5c))
e:setFontSize(22)
e:setAnchorPoint(ccp(0,1))
e:setText(string.format(lang("hero_attr_content_destiny_1"),math.max(b["star_level"],0),b["star_pos"]))
c=c+35
e:setPosition(ccp(75,c))
a._container:addChild(e)
else
local f=Label:create()
f:setColor(ccc3(0xec,0xd7,0xb7))
f:setFontSize(22)
f:setAnchorPoint(ccp(0.5,1))
a._container:addChild(f)
f:setText(lang("hero_attr_content_destiny_none"))
c=c+35
f:setPosition(ccp(225,c))
c=c+20
a.titlePanel:setPositionY(c)
local g=0
local h,i=a.panel:getSize().width,c+a.titlePanel:getSize().height
a:setSize(CCSize(h,i+g))
return
end
c=c+10
a.titlePanel:setPositionY(c)
local j=0
local k,l=a.panel:getSize().width,c+a.titlePanel:getSize().height
a:setSize(CCSize(k,l+j))
end
_B(_M,"update",2,"createInstance",239) end)
_R("game/modules/heroFormation/component/attr/AttrItemDestinyGift",function(...) module(...,_SU"BaseUI",_PS)_titleLbl=nil
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_skill")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a._titleLbl=a.panel:getUIByName("Label_title")
a._titleLbl:setText(lang("heroFormation_1"))
a._container=a.panel:getUIByName("Panel_container")
end
_B(_M,"setHtid",2875)
function setHeroInfo(a,b)a:_initGift(b.record,math.max(b["star_level"],0))end
function _initGift(a,b,c)
a._container:removeAllChildrenWithCleanup(true)
local d=0
local e=90
for f=#b["hero_destiny_gift"],1,-1 do
local h=b["hero_destiny_gift"][f]
local i,j=h[1],h[2]
local k=nil
local l=nil
if(i<=c)then
k=ccc3(g.colorConst.getRGB(g.colorConst.color_52f91e))
l="52f91e"
else
k=ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe))
l="bebebe"
end
local m=g.databaseManager.herogiftReader:getRowById(j)
local n=Label:create()
n:setColor(k)
n:setFontSize(22)
n:setAnchorPoint(ccp(0,1))
n:setPositionX(15)
a._container:addChild(n)
n:setText(m.name)
local o=m.des or lang("heroFormation_2")
local p=string.format("<tp=1,c=%s,fs=22,>%s@|",l,o)
if(i>c)then
p=string.format(lang("heroFormation_3"),i)..p
end
p="<>"..p
local q,r=g.richTextUtil:hypertextToTable(p)
a._descLbl=g.richTextUtil:createRichTextFromTable(q,CCSize(a._container:getSize().width-e,0),r)
a._descLbl:setAnchorPoint(ccp(0,0))
a._container:addChild(a._descLbl)
d=d+a._descLbl:getTextHeight()+5
n:setPositionY(d)
a._descLbl:setPosition(ccp(e,d))
end
d=d+3
a.titlePanel:setPositionY(d)
local s=10
a:setSize(CCSize(a.panel:getSize().width,d+a.titlePanel:getSize().height+s))
end
_B(_M,"update",2,"createInstance",239) end)
_R("game/modules/heroFormation/component/attr/AttrItemExp",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_exp")
a:addChild(a.panel)
a.label_level=a.panel:getUIByName("Label_level")
a.label_exp=a.panel:getUIByName("Label_exp")
a.bar=a.panel:getUIByName("ProgressBar_7")
end
function setHeroInfo(a,b)
a:setSize(a.panel:getSize())
local c,d,e=b:getExpInfo()
a.label_level:setText(b["level"])
a.label_exp:setText(string.format("%s/%s",d,e))
a.bar:setPercent(d/e*100)
end
_B(_M,"update",2,"createInstance",239) end)
_R("game/modules/heroFormation/component/attr/AttrItemGift",function(...) module(...,_SU"BaseUI",_PS)_titleLbl=nil
function ctor(a)a:initLayout()end
function ctor(a)a:initLayout()end
_B(_M,"initLayout",6798,"setHtid",2875,"setHeroInfo",1598,"_getColor",4515,"_getGiftNum",713,"_creatLabelName",4894,"_creatLabelDes",6129,"_initGift",8377,"update",2,"createInstance",239) end)
_R("game/modules/heroFormation/component/attr/AttrItemGoldGift",function(...) module(...,_SM"heroFormation.component.attr.AttrItemGift",_PS)
function initLayout(a)
super.initLayout(a)
a.image_title:loadTexture(g.resPathConst.PublicWordSource.."public_word_jinjiangtianfu.png")
end
function setHeroInfo(a,b)a:_initGift(b.record,b["gold_rank"])end
function _initGift(a,b,c)
a._container:removeAllChildrenWithCleanup(true)
local d=#b["gold_gift"]
if(d==0)then
a:setSize(CCSize(0,0))
a:setVisible(false)
return
end
a:setVisible(true)
local e=0
local f=150
local h=a:_getGiftNum(b)
if(h==0)then
local i=Label:create()
i:setColor(ccc3(0xec,0xd7,0xb7))
i:setFontSize(22)
i:setAnchorPoint(ccp(0.5,1))
a._container:addChild(i)
i:setText(lang("heroFormation_4"))
e=e+35
i:setPosition(ccp(225,e))
e=e+20
a.titlePanel:setPositionY(e)
local j=10
local k,l=a.panel:getSize().width,e+a.titlePanel:getSize().height
a:setSize(CCSize(k,l+j))
return
end
for m=d,1,-1 do
local n=b["gold_gift"][m]
local o,p=n[1],n[2]
local q,r=a:_getColor(o<=c)
local s=g.databaseManager.herogiftReader:getRowById(p)
local t=a:_creatLabelName(r,s["name"])
a._container:addChild(t)
local u=nil
if(s["special_gift"]==1)then
u=ImageView:create()
u:loadTexture("jsonUI/publicSource/bg/public_bg_tianfudi.png")
a._container:addChild(u)
u:setAnchorPoint(ccp(0,1))
end
local v=s.des or lang("heroFormation_2")
local w=string.format("<tp=1,c=%s,fs=22,>%s@|",q,v)
if(o>c)then
w=string.format("<tp=1,c=ffc85c,fs=22,>"..lang("translate_1727").."@|",o)..w
end
w="<>"..w
local x=a:_creatLabelDes(w)
a._container:addChild(x)
e=e+x:getTextHeight()+7
t:setPosition(ccp(35,e))
x:setPosition(ccp(f,e))
if(u)then
u:setPosition(ccp(-7,e+5))
end
end
e=e+3
a.titlePanel:setPositionY(e)
local y=10
a:setSize(CCSize(a.panel:getSize().width,e+a.titlePanel:getSize().height+y))
end end)
_R("game/modules/heroFormation/component/attr/AttrItemMoraleGift",function(...) module(...,_SM"heroFormation.component.attr.AttrItemGift",_PS)
moraleCalculateData=g.mainData.heroFormationData:getMoraleCalculateData()
_B(_M,"initLayout",2419,"setHeroInfo",696,"_initGift",8372) end)
_R("game/modules/heroFormation/component/attr/AttrItemPurpleGoldGift",function(...) module(...,_SM"heroFormation.component.attr.AttrItemGift",_PS)
function initLayout(a)
super.initLayout(a)
a.image_title:loadTexture(g.resPathConst.PublicWordSource.."public_word_zijin1.png")
end
function setHeroInfo(a,b)a:_initGift(b.record,b["purpleGold_rank"])end
function _initGift(a,b,c)
a._container:removeAllChildrenWithCleanup(true)
local d=#b["purpleGold_gift"]
if(d==0)then
a:setSize(CCSize(0,0))
a:setVisible(false)
return
end
a:setVisible(true)
local e=0
local f=150
local h=a:_getGiftNum(b)
if(h==0)then
local i=Label:create()
i:setColor(ccc3(0xec,0xd7,0xb7))
i:setFontSize(22)
i:setAnchorPoint(ccp(0.5,1))
a._container:addChild(i)
i:setText(lang("heroFormation_4"))
e=e+35
i:setPosition(ccp(225,e))
e=e+20
a.titlePanel:setPositionY(e)
local j=10
local k,l=a.panel:getSize().width,e+a.titlePanel:getSize().height
a:setSize(CCSize(k,l+j))
return
end
for m=d,1,-1 do
local n=b["purpleGold_gift"][m]
local o,p=n[1],n[2]
local q,r=a:_getColor(o<=c)
local s=g.databaseManager.herogiftReader:getRowById(p)
local t=a:_creatLabelName(r,s["name"])
a._container:addChild(t)
local u=nil
if(s["special_gift"]==1)then
u=ImageView:create()
u:loadTexture("jsonUI/publicSource/bg/public_bg_tianfudi.png")
a._container:addChild(u)
u:setAnchorPoint(ccp(0,1))
end
local v=s.des or lang("heroFormation_2")
local w=string.format("<tp=1,c=%s,fs=22,>%s@|",q,v)
local x=g.stringUtil.getShowStrLen(v)
local y=150
if x>y then
local z=string.sub(v,1,g.stringUtil.getLenByShowLen2(v,y))
local A=string.sub(v,g.stringUtil.getLenByShowLen2(v,y)+1)
w=string.format("<tp=1,c=%s,fs=22,>%s@|<tp=1,c=%s,fs=22,>%s@|",q,z,q,A)
end
if(o>c)then
w=string.format("<tp=1,c=ffc85c,fs=22,>"..lang("translate_2691").."@|",o)..w
end
w="<>"..w
local B=a:_creatLabelDes(w)
a._container:addChild(B)
e=e+B:getTextHeight()+7
t:setPosition(ccp(35,e))
B:setPosition(ccp(f,e))
if(u)then
u:setPosition(ccp(-7,e+5))
end
end
e=e+3
a.titlePanel:setPositionY(e)
local C=10
a:setSize(CCSize(a.panel:getSize().width,e+a.titlePanel:getSize().height+C))
end end)
_R("game/modules/heroFormation/component/attr/AttrItemSkill",function()return function(...)
module(...,seeall("ui.BaseUI"),package.seeall)_titlelabel=nil lastY_init=0 gapY_titlePanel=10
function ctor(self)self:initLayout()end
function initLayout(self)self.panel=g.baseJsonUI:new("UI_heroDetail_skill")self:addChild(self.panel)self.titlePanel=self.panel:getUIByName("Panel_4")
self._titlelabel=self.panel:getUIByName("Label_title")self._container=self.panel:getUIByName("Panel_container")
end function setHtid(self,htid)local dbMgr=(type(self.getDbManager)=="function"and self:getDbManager())or g.databaseManager
local record=dbMgr.heroReader:getRowById(htid)self:_initSkill(record)end
function setHeroInfo(self,heroInfo)self.heroInfo=heroInfo self:_initSkill(heroInfo["record"])end local function _isTMMode(self)
if type(self)=="table"or type(self)=="userdata"then if self._isTM~=nil then return self._isTM==true end
end local ok,tmCtx=pcall(require,"core.TMContext")if ok and type(tmCtx)=="table"and type(tmCtx.isActive)=="function"then
return tmCtx.isActive()end local gTbl=rawget(_G,"g")return(type(gTbl)=="table"and gTbl.isTM==true)or rawget(_G,"IS_IN_TM")==true
end local function _getMainData(self)if type(self)=="table"or type(self)=="userdata"then if type(self.getMainData)=="function"then
return self:getMainData()end end local gTbl=rawget(_G,"g")if type(gTbl)~="table"then return nil end if _isTMMode(self)and gTbl.mainData_TM~=nil then
return gTbl.mainData_TM end return gTbl.mainData end local function _isOtherHero(heroInfo)if not heroInfo then
return false end if type(heroInfo._NAME)=="string"and string.find(heroInfo._NAME,"heroOther",1,true)then
return true end return heroInfo.userInfo~=nil end local function _isOwnHero(self,mainData)if not self or not self.heroInfo or _isOtherHero(self.heroInfo)then
return false end local herosData=mainData and mainData.herosData if not(herosData and type(herosData.getHeroInfo)=="function")then
return false end local ownHero=herosData:getHeroInfo(self.heroInfo.hid)if ownHero==nil then return false
end if ownHero~=self.heroInfo and type(ownHero)=="table"and ownHero.hid~=nil then return false end return true
end function getHeroDressStoryValue(self,record)local mainData=_getMainData(self)if not _isOwnHero(self,mainData)then
return 0 end local gTbl=rawget(_G,"g")local dressStoryMgr=nil if _isTMMode(self)then dressStoryMgr=gTbl and gTbl.heroDressStoryManager_TM or nil
else dressStoryMgr=gTbl and gTbl.heroDressStoryManager or nil end local dressId=self.heroInfo.record and self.heroInfo.record.heroStory_dress_id
if not(dressStoryMgr and dressId and record)then return 0 end if record.type==1 then return dressStoryMgr:getDressAngerBuff(dressId)
end if record.type==2 then return dressStoryMgr:getDressAttackBuff(dressId)end return 0 end
function getBrightBookValue(self,record)if _isTMMode(self)then return 0 end local mainData=_getMainData(self)
local brightBookData=mainData and mainData.fashionBrightBookData if not brightBookData or not _isOwnHero(self,mainData)or not self.heroInfo.isProtagonist then
return 0 end if record and record.type==1 then return brightBookData:getBrightBookAngerBuff()end if record and record.type==2 then
return brightBookData:getBrightBookAttackBuff()end return 0 end
function getSkillValue(self,str,skill_id)local s="function fun(level,hero_level,hero_progress_level) local data %s return data end return fun"
s=string.format(s,str)local fun=loadstring(s)()if(self.heroInfo)then return fun(self.heroInfo:getSkillLevel(skill_id),self.heroInfo["level"],self.heroInfo["evolve_level"])
else return fun(1,1,0)end end
function getSkillDes(self,record)local lenth=#record["des_replace"]local des=record["desc"]for index,str in ipairs(record["des_replace"])do
local value=self:getSkillValue(str,record["id"])if index==1 then value=value+self:getHeroDressStoryValue(record)+self:getBrightBookValue(record)
end local pattern="%[data"..index.."%]"des=string.gsub(des,pattern,value)end return des end
function getDarkGoldHeroJointSkillDes(self,record)local mainData=_getMainData(self)local jointSkillData=(not _isTMMode(self))and _isOwnHero(self,mainData)and mainData and mainData.jointSkillData or nil
local jointSkillItem=jointSkillData and self.heroInfo and jointSkillData:getJointSkillItem2(self.heroInfo.htid)or nil
if jointSkillItem and jointSkillItem.isActivate and jointSkillItem.progress_rank then local increment,type=jointSkillItem:getAngryAtkUp()
local angryAtks=record.attribute_init local angryAtk for _,v in ipairs(angryAtks)do if v[1]==type then angryAtk=v[2]break end
end if not angryAtk then Logger.showFatal(string.format("未找到伤害类型%s",type))end angryAtk=angryAtk+increment
local des=record["desc"]des=string.gsub(des,"%[data1%]",angryAtk/100+self:getHeroDressStoryValue(record)+self:getBrightBookValue(record))
local perUp=jointSkillItem:getPercentageUp()local perStr=record["des_replace2"][1]local s="local data2;%s;return data2"
if perStr then s=string.format(s,perStr)local per=loadstring(s)()if perUp and perUp>0 then per=per+perUp/100
end des=string.gsub(des,"%[data2%]",per)end for index,str in ipairs(record["des_replace"])do local value=self:getSkillValue(str,record["id"])
local pattern="%[data"..index.."%]"des=string.gsub(des,pattern,value)end return des else return self:getSkillDes(record)
end end function _initSkill(self,data)self._container:removeAllChildrenWithCleanup(true)local lastY=self.lastY_init
local DESCX=105 local NAMEX=50 local FONT_SIZE=22 local gap_right=15 local common_skill=data["com_atk"]
local angry_skill=data["angry_atk"]if(self.heroInfo)then common_skill=self.heroInfo:getCommonSkill()
angry_skill=self.heroInfo:getAngrySkill()end local img=ImageView:create()img:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_nu"))
self._container:addChild(img)img:setAnchorPoint(ccp(0,0.5))local dbMgr=(type(self.getDbManager)=="function"and self:getDbManager())or g.databaseManager
local record=dbMgr.skillReader:getRowById(angry_skill)local name=string.format("[%s]",record.name)local desc
if self.heroInfo and self.heroInfo:isDarkGoldMax()then desc=self:getDarkGoldHeroJointSkillDes(record)else
desc=self:getSkillDes(record)end local str1=string.format("<tp=1,c=bfa275,fs=22,><>%s %s@|",name,desc)
local tRich,defProp=g.richTextUtil:hypertextToTable(str1)self._desclabel=g.richTextUtil:createRichTextFromTable(tRich,CCSize(self._container:getSize().width-NAMEX-gap_right,0),defProp)
self._desclabel:setAnchorPoint(ccp(0,0))self._container:addChild(self._desclabel)lastY=lastY+self._desclabel:getTextHeight()+10
self._desclabel:setPosition(ccp(NAMEX,lastY))img:setPositionY(lastY-FONT_SIZE/2)img=ImageView:create()img:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_pu"))
self._container:addChild(img)img:setAnchorPoint(ccp(0,0.5))lastY=lastY+5 if lastY<50 then lastY=50 end
record=dbMgr.skillReader:getRowById(common_skill)desc=self:getSkillDes(record)str1=string.format("<tp=1,c=bfa275,fs=22,><>[%s] %s@|",record["name"],desc)
tRich,defProp=g.richTextUtil:hypertextToTable(str1)self._desclabel=g.richTextUtil:createRichTextFromTable(tRich,CCSize(self._container:getSize().width-NAMEX-gap_right,0),defProp)
self._desclabel:setAnchorPoint(ccp(0,0))self._container:addChild(self._desclabel)lastY=lastY+self._desclabel:getTextHeight()+5
self._desclabel:setPosition(ccp(NAMEX,lastY))img:setPositionY(lastY-FONT_SIZE/2)lastY=lastY+self.gapY_titlePanel
self.titlePanel:setPositionY(lastY)local dis=10 self:setSize(CCSize(self.panel:getSize().width,lastY+self.titlePanel:getSize().height+dis))
end function update(self)end function createInstance(options)return Layout:create()end
end end,true)
_R("game/modules/heroFormation/component/attr/AttrItemUnion",function(...) module(...,_SU"BaseUI",_PS)
AttrItemUnionItem=_RM"heroFormation.component.attr.AttrItemUnionItem"
HeroUtil=_RM"hero.HeroUtil"
_titleLbl=nil
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_skill")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a._titleLbl=a.panel:getUIByName("Label_title")
a._titleLbl:setText(lang("hero_attr_title_union"))
a._container=a.panel:getUIByName("Panel_container")
a.image_title=a.panel:getUIByName("Image_title")
a.image_title:loadTexture(g.resPathConst.PublicWordSource.."public_word_jiban.png")
end
function setRecord(a,b)a.record=b a:_setUnionUseLabel(false)end
function setHeroInfo(a,b)
a.heroInfo=b
a.record=b["record"]
a:_setUnionUseLabel(true)
end
function _creatAttrItemUnionItem(a)return AttrItemUnionItem:new()end
_B(_M,"_addAttrItemUnionItem",2185,"_getColor",4515,"_creatLabelName",4894,"_creatLabelDes",7389)
function _setUnionUseLabel(a,b)
a._container:removeAllChildrenWithCleanup(true)
local c=0
local d=a:_getUnionArmList(a.record)
local e=a.record["union_hero_id"]
if(#d+#e==0)then
local f=Label:create()
f:setColor(ccc3(0xec,0xd7,0xb7))
f:setFontSize(22)
f:setAnchorPoint(ccp(0.5,1))
a._container:addChild(f)
f:setText(lang("hero_attr_content_union_none"))
c=c+35
f:setPosition(ccp(225,c))
c=c+20
a.titlePanel:setPositionY(c)
local h=10
local i,j=a.panel:getSize().width,c+a.titlePanel:getSize().height
a:setSize(CCSize(i,j+h))
return
end
for k=1,#d do
local l=d[k]
local m=false
if(b)then
m=a:_getArmUnionState(l,a.heroInfo.formationPos)
end
local n,o=a:_getColor(m)
local p=a:_creatLabelName(o,l["name"])
a._container:addChild(p)
local q=a:_creatLabelDes(n,l["des"],l["des_name"])
a._container:addChild(q)
c=c+q:getTextHeight()+10
p:setPosition(ccp(15,c))
q:setPosition(ccp(135,c))
end
for r=#e,1,-1 do
local s=e[r]
local t=g.databaseManager.heroUnionReader:getRowById(s)
local u=false
if(b)then
u=a:_getHeroUnionState(t)
end
local v,w=a:_getColor(u)
local x=a:_creatLabelName(w,t["name"])
a._container:addChild(x)
local y=a:_creatLabelDes(v,t["des"],t["des_name"])
a._container:addChild(y)
c=c+y:getTextHeight()+5
x:setPosition(ccp(15,c))
y:setPosition(ccp(135,c))
end
c=c+3
a.titlePanel:setPositionY(c)
local z=10
local A,B=a.panel:getSize().width,c+a.titlePanel:getSize().height
a:setSize(CCSize(A,B+z))
end
function _setUnion(a)
a._container:removeAllChildrenWithCleanup(true)
local b=0
local c=40
local d=180
local e=nil
local f=nil
local g=a.heroInfo:getUnionInfo()
local h=a:_getUnionArmList(a.heroInfo.record)
for i=1,#h do
local j=a:_creatAttrItemUnionItem()
j.formationPos=a.heroInfo.formationPos
local k=h[i]
j:setRecord(k)
j:setState(a:_getArmUnionState(k,a.heroInfo.formationPos))
a:_addAttrItemUnionItem(j,b)
b=b+d
end
e=g["union_hero_list"]
f=#e
for l=f,1,-1 do
local m=a:_creatAttrItemUnionItem()
local n=e[l]["record"]
m:setRecord(n)
m:setState(a:_getHeroUnionState(n))
a:_addAttrItemUnionItem(m,b)
b=b+d
end
b=b+3
a.titlePanel:setPositionY(b)
local o=10
local p,q=a.panel:getSize().width,b+a.titlePanel:getSize().height
a:setSize(CCSize(p,q+o))
end
_B(_M,"_getArmUnionState",1381,"_getHeroUnionState",748,"_getUnionArmList",7662,"_sortUnionArm",5971,"createInstance",239) end)
_R("game/modules/heroFormation/component/attr/AttrItemUnionItem",function(...) module(...,_SU"BaseUI",_PS)
HeroIcon=_RM"heroUnion.component.HeroIcon"
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
HeroUtil=_RM"hero.HeroUtil"
icon_list=nil
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_unionItem")
a:addChild(a.panel)
a.label_name=a.panel:getUIByName("Label_name")
a.label_des=a.panel:getUIByName("Label_attr")
a.listview=a.panel:getUIByName("ListView_show")
a.image_bg=a.panel:getUIByName("Image_bg")
a.image_bg_light=a.panel:getUIByName("Image_bg_light")
a.image_flag=a.panel:getUIByName("Image_flag")
a.image_flag_light=a.panel:getUIByName("Image_flag_light")
a.panle_attr=a.panel:getUIByName("Panel_attr")
a.panle_attr:setVisible(false)
a:setSize(CCSize(490,180))
end
function setId(a,b)local c=g.databaseManager.heroUnionReader:getRowById(b)a:setRecord(c)end
function setRecord(a,b)
a.record=b
a.label_name:setText(a.record["name"])
a:addIcon()
local c=a.record["des"]or""
if(a.record["des_name"])then
c=string.gsub(c,"%[name%]",a.record["des_name"])
end
a.label_des:setText(c)
end
_B(_M,"setState",6732)
function _createItemIcon(a,b)
local c=BaseItemIcon:new()
c:setTemplateId(b,80)
a:addIconEvnet(c,b,"item")
return c
end
function _createHeroIcon(a,b)
local c=HeroIcon:new()
c:setHtid(b,80)
a:addIconEvnet(c,b,"hero")
return c
end
function _createConditionIcon(a,b,c,d,e,f)
local g=HeroIcon:new()
g:setIconHeadPic("hero/"..c)
g:setIconQuality(d)
g:addIconTag(e)
g:setType(80)
a:addIconEvnet(g,b,"condition",f)
return g
end
function addIconEvnet(a,b,c,d,e)
local function f(b,f)
if f==TOUCH_EVENT_ENDED then
if d=="condition"then
if e==1 then
local h=g.databaseManager.heroReader:getRowById(a.record["group_user_id"])
if(h["is_show"]==0)then
g.alertSuspend:showAlert(lang("heroFormation_5"))
return
end
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="hero",data=a.record["group_user_id"]})
return
else
g.moduleManager.open(g.panelNameConst.heroConditionUnionPanel,c)
return
end
end
if(d=="hero")then
local i=g.databaseManager.heroReader:getRowById(c)
if(i["is_show"]==0)then
g.alertSuspend:showAlert(lang("heroFormation_5"))
return
end
end
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type=d,data=c})
end
end
b:setTouchEnabled(true)
b:addTouchEventListener(f)
end
function addIcon(a)
a.icon_list={}
local b=40
local c=nil
if a.record["type"]==g.heroUnionConst.UNION_TYPE_HERO_CONDITION then
local d=HeroUtil:getConditionHasNum(a.record["id"])
for e,f in ipairs(a.record["condition_icon"])do
c=a:_createConditionIcon(a.record["id"],f,a.record["icon_quality"][e],a.record["icon_tag"][e],e)
local h=false
if e==1 then
h=true
else
if e<=d+1 then
h=true
end
end
if h then
c:setOpacity(255)
else
c:setOpacity(150)
end
a.listview:pushBackCustomItem(c)
end
else
for i,j in ipairs(a.record["use_ids"])do
local k=nil
if(a.record["type"]==1)then
k=a:_getHeroIconState(j)
c=a:_createHeroIcon(j)
elseif(a.record["type"]==2 or a.record["type"]==3)then
c=a:_createItemIcon(j)
if(a.formationPos)then
k=a:_getArmIconState(j)
else
k=false
end
else
return
end
if(k==false)then c:setOpacity(150)end
a.icon_list[j]=c
a.listview:pushBackCustomItem(c)
end
end
end
_B(_M,"_getHeroIconState",747)
function _getArmIconState(a,b)
if(g.mainData.heroFormationData:isHaveItem(b))then
return true
end
return g.mainData.bagData:getNumByTempId(b)>0
end
function dispose(a)a.icon_list=nil end
_B(_M,"createInstance",239) end)
_R("game/modules/heroFormation/component/attr/AttrItemUpgradeGift",function(...) module(...,_SM"heroFormation.component.attr.AttrItemGift",_PS)
function initLayout(a)
super.initLayout(a)
a.image_title:loadTexture(g.resPathConst.PublicWordSource.."public_word_tupotianfu.png")
end
function setHeroInfo(a,b)a:_initGift(b.record,b["upgrade_level"])end
function _initGift(a,b,c)
a._container:removeAllChildrenWithCleanup(true)
local d=#b["upgrade_gift"]
if(d==0)then
a:setSize(CCSize(0,0))
a:setVisible(false)
return
end
a:setVisible(true)
local e=0
local f=150
local h=a:_getGiftNum(b)
if(h==0)then
local i=Label:create()
i:setColor(ccc3(0xec,0xd7,0xb7))
i:setFontSize(22)
i:setAnchorPoint(ccp(0.5,1))
a._container:addChild(i)
i:setText(lang("heroFormation_4"))
e=e+35
i:setPosition(ccp(225,e))
e=e+20
a.titlePanel:setPositionY(e)
local j=10
local k,l=a.panel:getSize().width,e+a.titlePanel:getSize().height
a:setSize(CCSize(k,l+j))
return
end
for m=d,1,-1 do
local n=b["upgrade_gift"][m]
local o,p=n[1],n[2]
local q,r=a:_getColor(o<=c)
local s=g.databaseManager.herogiftReader:getRowById(p)
local t=a:_creatLabelName(r,s["name"])
a._container:addChild(t)
local u=nil
if(s["special_gift"]==1)then
u=ImageView:create()
u:loadTexture("jsonUI/publicSource/bg/public_bg_tianfudi.png")
a._container:addChild(u)
u:setAnchorPoint(ccp(0,1))
end
local v=s.des or lang("heroFormation_2")
local w=string.format("<tp=1,c=%s,fs=22,>%s@|",q,v)
if(o>c)then
local x=nil
if(b["init_quality"]==5)then
x=lang("translate_1779")
elseif(b["init_quality"]>=6)then
x=lang("translate_1780")
end
w=string.format("<tp=1,c=ffc85c,fs=22,>"..x.."@|",o)..w
end
w="<>"..w
local y=a:_creatLabelDes(w)
a._container:addChild(y)
e=e+y:getTextHeight()+7
t:setPosition(ccp(35,e))
y:setPosition(ccp(f,e))
if(u)then
u:setPosition(ccp(-7,e+5))
end
end
e=e+3
a.titlePanel:setPositionY(e)
local z=10
a:setSize(CCSize(a.panel:getSize().width,e+a.titlePanel:getSize().height+z))
end end)
_R("game/modules/heroFormation/component/attr/AttrItemWash",function(...) module(...,_SU"BaseUI",_PS)HeroProxy=_RM"hero.HeroProxy"
_B(_M,"createInstance",239)
function ctor(a)a.proxy=HeroProxy:ins()a:initlayout()end
function initlayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_herowash_item")
a.panel_title=a.panel:getUIByName("Panel_title")
for b=1,4 do
a["lb_name"..b]=a.panel:getUIByName("Label_name"..b)
a["lb_value"..b]=a.panel:getUIByName("Label_value"..b)
a["lb_star"..b]=a.panel:getUIByName("Label_star"..b)
a["image_star"..b]=a.panel:getUIByName("Image_star"..b)
end
a:addChild(a.panel)
end
_B(_M,"setHtid",36)
function setHeroInfo(a,b)
local c=0
local d=70
a.panel_title:setVisible(false)
local e=1
for f=1,4 do
a["lb_name"..f]:setText("")
a["lb_value"..f]:setText("")
a["lb_star"..f]:setText("")
a["image_star"..f]:setVisible(false)
if f<=2 then
a.is_open=b["upgrade_level"]>=a.proxy.hero_wash_open[f]and b:getQuality()>=6
elseif f==3 then
a.is_open=b:isDarkGoldMax()
elseif f==4 then
a.is_open=b:isPurpleGoldMax()
end
a.wash_id=b:getWashId(f)
if(a.wash_id)then
if c==0 then
c=d
a.panel_title:setVisible(true)
a.panel:setPositionY(-20)
else
c=c+40
a.panel:setPositionY(10+(c-d-40))
end
local h=g.databaseManager.heroWashReader:getRowById(a.wash_id)
a["lb_name"..e]:setText(h["name"])
a["lb_value"..e]:setText(string.format("+%s",a:getAttrValue(h)))
a["lb_star"..e]:setText(h["star"])
local i=ccc3(g.qualityColourConst.getColourByQualityId(h["quality"]))
if a.is_open then
g.util:shader(a["image_star"..e],0,true)
else
g.util:shader(a["image_star"..e],1,true)
i=ccc3(g.colorConst.getRGB(g.colorConst.color_a1938a))
end
a["lb_name"..e]:setColor(i)
a["lb_value"..e]:setColor(i)
a["lb_star"..e]:setColor(i)
a["image_star"..e]:setVisible(true)
e=e+1
end
end
a.lastY=c
a:setSize(CCSize(a.panel:getSize().width,c))
end
_B(_M,"getAttrValue",6315,"update",2) end)
_R("game/modules/heroFormation/component/attr/HeroAngrySkill",function(...) module(...,_SU"BaseUI",_PS)
_titlelabel=nil
BaseSkillIcon=_RS"icon.BaseSkillIcon"
_B(_M,"ctor",152,"initLayout",5536,"setHtid",2684,"setHeroInfo",1834,"getSkillValue",6263,"getSkillDes",6081,"_initSkill",8306,"update",2,"createInstance",239) end)
_R("game/modules/heroFormation/component/attr/HeroAttrUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
AttrItemExp=_RM"heroFormation.component.attr.AttrItemExp"
AttrItemAttr=_RM"heroFormation.component.attr.AttrItemAttr"
AttrItemSkill=_RM"heroFormation.component.attr.AttrItemSkill"
AttrItemGift=_RM"heroFormation.component.attr.AttrItemGift"
AttrItemDes=_RM"heroFormation.component.attr.AttrItemDes"
AttrItemUnion=_RM"heroFormation.component.attr.AttrItemUnion"
AttrItemAura=_RM"heroFormation.component.attr.AttrItemAura"
AttrItemAwake=_RM"heroFormation.component.attr.AttrItemAwake"
AttrItemDestinyGift=_RM"heroFormation.component.attr.AttrItemDestinyGift"
AttrItemDestinyDes=_RM"heroFormation.component.attr.AttrItemDestinyDes"
AttrItemWash=_RM"heroFormation.component.attr.AttrItemWash"
AttrItemAwakeGift=_RM"heroFormation.component.attr.AttrItemAwakeGift"
AttrItemUpgradeGift=_RM"heroFormation.component.attr.AttrItemUpgradeGift"
AttrItemGoldGift=_RM"heroFormation.component.attr.AttrItemGoldGift"
AttrItemDarkGoldGift=_RM"heroFormation.component.attr.AttrItemDarkGoldGift"
AttrItemPurpleGoldGift=_RM"heroFormation.component.attr.AttrItemPurpleGoldGift"
HeroColorGoldAttrItemGift=_RM"heroColorGold.component.HeroColorGoldAttrItemGift"
HeroTrayGoldAttrItemGift=_RM"heroTrayGold.component.HeroTrayGoldAttrItemGift"
HeroGildGoldAttrItemGift=_RM"heroGildGold.component.HeroGildGoldAttrItemGift"
HeroIronGoldAttrItemGift=_RM"heroIronGold.component.HeroIronGoldAttrItemGift"
AttrItemMoraleGift=_RM"heroFormation.component.attr.AttrItemMoraleGift"
UIEffectUtil=_RU"UIEffectUtil"
shouzhizhiyinTX="heroDetail/shouzhizhiyinTX"
HeroProxy=_RM"hero.HeroProxy"
height=nil
height_union=nil
item_list=nil
_B(_M,"ctor",152,"initLayout",5844,"parseEffectConfig",6968,"playEffect",5788)
function getClassList(a)
local b={}
if a.heroInfo:isCanUpIronGold()and a.heroInfo:isGildGoldMax()then
b={AttrItemAttr,AttrItemSkill,AttrItemAwake,AttrItemUnion,AttrItemGift,AttrItemAwakeGift,AttrItemGoldGift,AttrItemDarkGoldGift,AttrItemPurpleGoldGift,HeroColorGoldAttrItemGift,HeroTrayGoldAttrItemGift,HeroGildGoldAttrItemGift,HeroIronGoldAttrItemGift}
elseif a.heroInfo:isCanUpGildGold()and a.heroInfo:isTrayGoldMax()then
b={AttrItemAttr,AttrItemSkill,AttrItemAwake,AttrItemUnion,AttrItemGift,AttrItemAwakeGift,AttrItemGoldGift,AttrItemDarkGoldGift,AttrItemPurpleGoldGift,HeroColorGoldAttrItemGift,HeroTrayGoldAttrItemGift,HeroGildGoldAttrItemGift}
elseif a.heroInfo:isCanUpTrayGold()and a.heroInfo:isColorGoldMax()then
b={AttrItemAttr,AttrItemSkill,AttrItemAwake,AttrItemUnion,AttrItemGift,AttrItemAwakeGift,AttrItemGoldGift,AttrItemDarkGoldGift,AttrItemPurpleGoldGift,HeroColorGoldAttrItemGift,HeroTrayGoldAttrItemGift}
elseif a.heroInfo:isCanUpColorGold()and a.heroInfo:isPurpleGoldMax()and a.heroInfo.record.hero_colorGold_open2~=1 then
b={AttrItemAttr,AttrItemSkill,AttrItemAwake,AttrItemUnion,AttrItemGift,AttrItemAwakeGift,AttrItemGoldGift,AttrItemDarkGoldGift,AttrItemPurpleGoldGift,HeroColorGoldAttrItemGift}
elseif a.heroInfo:isCanUpPurpleGold()then
b={AttrItemAttr,AttrItemSkill,AttrItemAwake,AttrItemUnion,AttrItemGift,AttrItemAwakeGift,AttrItemGoldGift,AttrItemDarkGoldGift,AttrItemPurpleGoldGift}
elseif a.heroInfo:isCanUpDarkGold()then
b={AttrItemAttr,AttrItemSkill,AttrItemAwake,AttrItemUnion,AttrItemGift,AttrItemAwakeGift,AttrItemGoldGift,AttrItemDarkGoldGift}
elseif a.heroInfo:isCanUpGold()then
b={AttrItemAttr,AttrItemSkill,AttrItemAwake,AttrItemUnion,AttrItemGift,AttrItemAwakeGift,AttrItemGoldGift}
elseif(g.mainData.userdata:isOpenHeroAwake()and a.heroInfo["record"]["hero_awake_open"]==1)then
b={AttrItemAttr,AttrItemSkill,AttrItemAwake,AttrItemUnion,AttrItemGift,AttrItemAwakeGift}
else
b={AttrItemAttr,AttrItemSkill,AttrItemAwake,AttrItemUnion,AttrItemGift}
end
if#a.heroInfo["record"]["aura_id"]>0 then
table.insert(b,AttrItemAura)
end
if(#a.heroInfo.record["upgrade_gift"]>0)then
table.insert(b,AttrItemUpgradeGift)
end
local c={AttrItemDestinyDes,AttrItemWash,AttrItemDes}
for d,e in ipairs(c)do
table.insert(b,e)
end
return b
end
_B(_M,"setHeroInfo",4293,"pushBackItem",3503)
function setHtid(a,b,c)
local d=g.databaseManager.heroReader:getRowById(b)
local e=AttrItemAttr:new()
e:setHtid(b)
a.listView:pushBackCustomItem(e)
local f=AttrItemSkill:new()
f:setHtid(b)
a.listView:pushBackCustomItem(f)
if(d["awake_arm"][1])then
local h=AttrItemAwake:new()
h:setRecord(d)
a.listView:pushBackCustomItem(h)
a.height=a.height+h:getSize().height
end
local i=#d["union_hero_id"]
+#d["union_arm_id"]
if(i>0)then
local j=AttrItemUnion:new()
j:setRecord(d)
a.listView:pushBackCustomItem(j)
end
if#d["aura_id"]>0 then
local k=AttrItemAura:new()
k:setRecord(d)
a.listView:pushBackCustomItem(k)
end
if(a:isHaveGift(d))then
local l=AttrItemGift:new()
l:setHtid(b)
a.listView:pushBackCustomItem(l)
end
if(g.mainData.userdata:isOpenHeroAwake()and d["hero_awake_open"]==1)then
local m=AttrItemAwakeGift:new()
m:setHtid(b)
a.listView:pushBackCustomItem(m)
end
if(g.mainData.userdata:isOpenHeroGold()and d["hero_gold_open"]==1)then
local n=AttrItemGoldGift:new()
n:setHtid(b)
a.listView:pushBackCustomItem(n)
end
if(g.mainData.userdata:isOpenHeroGold()and d["hero_darkGold_open"]==1 and c and c>=8)then
local o=AttrItemDarkGoldGift:new()
o:setHtid(b)
a.listView:pushBackCustomItem(o)
end
if(g.mainData.userdata:isOpenHeroGold()and d["hero_purpleGold_open"]==1 and c and c>=9)then
local p=AttrItemPurpleGoldGift:new()
p:setHtid(b)
a.listView:pushBackCustomItem(p)
end
if(g.mainData.userdata:isOpenHeroGold()and d["hero_colorGold_open"]==1 and c and c>=10)then
local q=HeroColorGoldAttrItemGift:new()
q:setHeroInfo({record=d,colorGoldGifts={}})
a.listView:pushBackCustomItem(q)
end
if(g.mainData.userdata:isOpenHeroGold()and d["hero_trayGold_open"]==1 and c and c>=11)then
local r=HeroTrayGoldAttrItemGift:new()
r:setHeroInfo({record=d,trayGoldGifts={}})
a.listView:pushBackCustomItem(r)
end
if(g.mainData.userdata:isOpenHeroGold()and d["hero_gildGold_open"]==1 and c and c>=12)then
local s=HeroGildGoldAttrItemGift:new()
s:setHeroInfo({record=d,gildGoldGifts={}})
a.listView:pushBackCustomItem(s)
end
if(g.mainData.userdata:isOpenHeroGold()and d["hero_ironGold_open"]==1 and c and c>=13)then
local t=HeroIronGoldAttrItemGift:new()
t:setHeroInfo({record=d,ironGoldGifts={}})
a.listView:pushBackCustomItem(t)
end
local u=AttrItemDes:new()
u:setHtid(b)
a.listView:pushBackCustomItem(u)
end
_B(_M,"isHaveGift",3509,"update",4644,"checkHeroAvailable",102,"dispose",2517)
function getGuideBtn(a)return a.listView end end)
_R("game/modules/heroFormation/component/attr/HeroStarAttr",function(...) module(...,seeall("lib.Class"),_PS)_hero_info=nil _att_labels=nil _width=nil
function dispose(a)
a._hero_info=nil
a._att_labels=nil
a._width=nil
super.dispose(a)
end
function ctor(a)
super.ctor(a)
a._att_labels={}
a:initLayout()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_heroDetail_star_talent")
a:addChild(a._panel)
a._width=a._panel:getSize().width
a._panel_title=a._panel:getUIByName("Panel_4")
a._container=a._panel:getUIByName("Panel_container")
a:setPositionY(50)
end
function setHeroInfo(a,b)a._hero_info=b a:updateAllStarAtt()end
function removeAttLabel(a)
if a._att_labels then
for b,c in pairs(a._att_labels)do
local d=c[1]
local e=c[2]
if d then
d:removeFromParentAndCleanup(true)
end
if e then
e:removeFromParentAndCleanup(true)
end
end
end
a._att_labels={}
end
function addLabel(a)
local b=Label:create()
b:setFontSize(22)
b:setAnchorPoint(ccp(0,0))
a._container:addChild(b)
b:setColor(ccc3(0xff,0xec,0xd0))
local c=Label:create()
c:setFontSize(22)
c:setAnchorPoint(ccp(0,0))
c:setColor(ccc3(0x2f,0xf1,0x35))
a._container:addChild(c)
return b,c
end
function updateAllStarAtt(a)
if not a._hero_info then
return
end
a:removeAttLabel()
local b=a._hero_info.starInfo
local c=b:getAttrList()
a.lastY=0
local d={}
local e=0
local f=0
local h={}
for i,j in pairs(c)do
for k,l in pairs(j)do
for m,n in pairs(l)do
local o=string.format("%s",g.databaseManager.affixReader:getName(m))
if not a._att_labels[m]then
local p,q=a:addLabel()
a._att_labels[m]={}
a._att_labels[m][1]=p
a._att_labels[m][2]=q
a._att_labels[m]["value"]=n
p:setText(o)
local r=g.databaseManager.affixReader:getShowValue(m,n)
q:setText(string.format("+%s",r))
table.insert(d,m)
e=e+1
f=math.max(f,p:getSize().height)
h[m]={o,r}
else
local s=a._att_labels[m][2]
local t=a._att_labels[m]["value"]
local u=t+n
a._att_labels[m]["value"]=u
local v=g.databaseManager.affixReader:getShowValue(m,u)
s:setText(string.format("+%s",v))
h[m][2]=v
end
end
end
end
local w=12
local x=math.ceil((e)*0.5)
a.lastY=a.lastY+x*f+x*w
local y=1
local z=a.lastY-f*0.5-w
local A=40
local B=170
for C,D in pairs(d)do
if a._att_labels[D]then
local E=a._att_labels[D][1]
local F=a._att_labels[D][2]
local G=0
G=A
if y>1 then
z=z-f-w
end
E:setPosition(ccp(G,z))
local H=ccp(E:getPositionX()+E:getContentSize().width+10,E:getPositionY())
F:setPosition(H)
y=y+1
h[D][3]=z
end
end
local I=5
a:setSize(CCSize(a._width,a.lastY+a._panel_title:getSize().height+I))
a._panel_title:setPositionY(a.lastY+I)
end
_B(_M,"createInstance",239) end)
_R("game/modules/heroFormation/component/attr/HeroStarGift",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"dispose",224,"ctor",1015,"initLayout",6051,"setHtid",2876,"setHeroInfo",2769,"initGift",8312,"createInstance",239) end)
_R("game/modules/heroFormation/component/attrTranslate/HeroAttrTranslateChoosePanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HeroChooseItem=_RM"heroFormation.component.attrTranslate.HeroChooseItem"
HeroUtil=_RM"hero.HeroUtil"
HeroProxy=_RM"hero.HeroProxy"
cell_list=nil
callback=nil
function ctor(a,b,c)
super.ctor(a)
a.callback=c["callback"]
a.heroInfo=c["heroInfo"]
a:initLayout()
a.proxy=HeroProxy:ins()
a.proxy.wash_toHeroInfo_temp=a.proxy.wash_toHeroInfo
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_herochangebg")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.cell_list={}
a.listView=ListViewWithBaseCellAdapter:new()
a.listView:regUI(a.panel:getUIByName("ListView_show"),nil,195,0,2,535)
a.listView:regCellCreater(a.cellCreater,a)
a.listView:resetData(a:getHeroList())
end
function cellCreater(a,b,c)
local d=a.listView:getCellByCellTypeFromPool("HeroChooseItem")
if d==nil then
d=HeroChooseItem:new()
d:setCellType("HeroChooseItem")
end
d.onButtonCallback=function(b)a:onItemButtonTouch(b)end
table.insert(a.cell_list,d)
return d
end
_B(_M,"createEventTable",2618)
function onButtonConfirm(a)
if(a.proxy:checkWashToHeroInfo(a.proxy.wash_toHeroInfo_temp,true)==false)then
return
end
local b=false
for c,d in ipairs({1,2})do
if(a.heroInfo:getWashId(d))then
b=true
break
end
if(a.proxy.wash_toHeroInfo_temp:getWashId(d))then
b=true
break
end
end
if(b==false)then
g.alertSuspend:showAlert(lang("translate_1111"))
return
end
a.proxy.wash_toHeroInfo=a.proxy.wash_toHeroInfo_temp
if(a.callback)then
a.callback()
end
a:close()
end
function onItemButtonTouch(a,b)
for c,d in ipairs(a.cell_list)do
d:setSelect(d==b)
end
a.proxy.wash_toHeroInfo_temp=b.heroInfo
end
function getHeroList(a)
local b={}
for c,d in pairs(g.mainData.herosData.heroInfoMap)do
if(d["quality"]>=5 and(d~=a.heroInfo))then
table.insert(b,{d,0})
end
end
table.sort(b,HeroUtil.sortHeroInfo)
return b
end
function getName(a)return g.panelNameConst.heroAttrTranslateChoosePanel end end)
_R("game/modules/heroFormation/component/attrTranslate/HeroAttrTranslatePanel",function(...) module(...,_SU"BasePanel",_PS)
LihuiSprite=_RU"lihui.LihuiSprite"
HeroProxy=_RM"hero.HeroProxy"
HeroWashAttrItem=_RM"heroFormation.component.HeroWashNowAttrItem"
ARROWEFFECT="common/xilianzhuanhuanTX_jiantou"
BAOEFFECT="common/xilianzhuanhuanTX_bao"
is_ban_button=nil
function ctor(a,b,c)
super.ctor(a)
a.heroInfo=c
a.proxy=HeroProxy:ins()
a.proxy.wash_toHeroInfo_temp=nil
a.proxy.wash_toHeroInfo=nil
a.select_attr1=false
a.select_attr2=false
a.is_ban_button=nil
a:initLayout()
a:setBlackBg(false,255)
a:loadEffect()
end
function dispose(a)a:unloadEffect()super.dispose(a)end
_B(_M,"loadEffect",1695,"unloadEffect",1702)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_attrchange")
a:addWidget(a.panel)
a.panel_hero1=a.panel:getUIByName("Panel_hero1")
a.panel_hero2=a.panel:getUIByName("Panel_hero2")
a.label_name1=a.panel:getUIByName("Label_name1")
a.label_name2=a.panel:getUIByName("Label_name2")
a.image_plus=a.panel:getUIByName("Image_plus")
a.image_attr1_gou=a.panel:getUIByName("Image_attr1_gou")
a.image_attr2_gou=a.panel:getUIByName("Image_attr2_gou")
a.image_attr3_gou=a.panel:getUIByName("Image_attr3_gou")
a.image_attr4_gou=a.panel:getUIByName("Image_attr4_gou")
a.label_gold=a.panel:getUIByName("Label_gold")
a.image_point1=a.panel:getUIByName("Image_point1")
a.image_point2=a.panel:getUIByName("Image_point2")
a.panel_texiao=a.panel:getUIByName("Panel_texiao")
a.image_fazhen=a.panel:getUIByName("Image_fazhen")
a.image_fazhen2=a.panel:getUIByName("Image_fazhen2")
a.image_bg2=a.panel:getUIByName("Image_bg2")
a.image_attr1_xuanding=a.panel:getUIByName("Image_attr1_xuanding")
a.image_attr2_xuanding=a.panel:getUIByName("Image_attr2_xuanding")
a.image_attr3_xuanding=a.panel:getUIByName("Image_attr3_xuanding")
a.image_attr4_xuanding=a.panel:getUIByName("Image_attr4_xuanding")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:initAttrItem()
a.label_name2:setText(" ")
a:addHeroView()
a:addRightHeroView()
a:setSelectAttr2(false)
a:setSelectAttr1(false)
a:setSelectAttr3(false)
a:setSelectAttr4(false)
end
function initAttrItem(a)
a.hero1_attrItem1=HeroWashAttrItem:new()
a.panel:getUIByName("Panel_hero1_attr1"):addChild(a.hero1_attrItem1)
a.hero1_attrItem2=HeroWashAttrItem:new()
a.panel:getUIByName("Panel_hero1_attr2"):addChild(a.hero1_attrItem2)
a.hero1_attrItem3=HeroWashAttrItem:new()
a.panel:getUIByName("Panel_hero1_attr3"):addChild(a.hero1_attrItem3)
a.hero1_attrItem4=HeroWashAttrItem:new()
a.panel:getUIByName("Panel_hero1_attr4"):addChild(a.hero1_attrItem4)
a.hero2_attrItem1=HeroWashAttrItem:new()
a.panel:getUIByName("Panel_hero2_attr1"):addChild(a.hero2_attrItem1)
a.hero2_attrItem2=HeroWashAttrItem:new()
a.panel:getUIByName("Panel_hero2_attr2"):addChild(a.hero2_attrItem2)
a.hero2_attrItem3=HeroWashAttrItem:new()
a.panel:getUIByName("Panel_hero2_attr3"):addChild(a.hero2_attrItem3)
a.hero2_attrItem4=HeroWashAttrItem:new()
a.panel:getUIByName("Panel_hero2_attr4"):addChild(a.hero2_attrItem4)
a.hero1_attrItem1:hideSelectUI()
a.hero1_attrItem2:hideSelectUI()
a.hero1_attrItem3:hideSelectUI()
a.hero1_attrItem4:hideSelectUI()
a.hero2_attrItem1:hideSelectUI()
a.hero2_attrItem2:hideSelectUI()
a.hero2_attrItem3:hideSelectUI()
a.hero2_attrItem4:hideSelectUI()
end
function createEventTable(a)
local b={}
b["Button_back"]=function()a:close()end
b["Panel_plus"]=function()g.moduleManager.open(g.panelNameConst.heroAttrTranslateChoosePanel,{callback=function()a:onSelectHero()end,heroInfo=a.heroInfo})end
b["Image_attr1_goubg"]=function()a:setSelectAttr1(not a.select_attr1)end
b["Image_attr2_goubg"]=function()a:setSelectAttr2(not a.select_attr2)end
b["Image_attr3_goubg"]=function()a:setSelectAttr3(not a.select_attr3)end
b["Image_attr4_goubg"]=function()a:setSelectAttr4(not a.select_attr4)end
b["Button_translate"]=function()a:onButtonTranslate()end
return b
end
function onButtonTranslate(a)
if(a.is_ban_button)then
return
end
local b={}
if(a.select_attr1)then
table.insert(b,1)
end
if(a.select_attr2)then
table.insert(b,2)
end
if(a.select_attr3)then
table.insert(b,3)
end
if(a.select_attr4)then
table.insert(b,4)
end
a.proxy:sendTransferWash(a.heroInfo,a.proxy.wash_toHeroInfo,b,function()a:onTranslateOk(b)end)
end
function onTranslateOk(a,b)
a.is_ban_button=true
a.hero1_attrItem1:setData(a.heroInfo,1)
a.hero1_attrItem2:setData(a.heroInfo,2)
a.hero1_attrItem3:setData(a.heroInfo,3)
a.hero1_attrItem4:setData(a.heroInfo,4)
a.hero2_attrItem1:setData(a.proxy.wash_toHeroInfo,1)
a.hero2_attrItem2:setData(a.proxy.wash_toHeroInfo,2)
a.hero2_attrItem3:setData(a.proxy.wash_toHeroInfo,3)
a.hero2_attrItem4:setData(a.proxy.wash_toHeroInfo,4)
a:playEffect(b)
end
function setSelectAttr1(a,b)
if(b)then
if not a.heroInfo:getWashId(1)and not a.proxy.wash_toHeroInfo:getWashId(1)then
g.alertSuspend:showAlert(string.format(lang("translate_865"),1))
return
end
end
a.select_attr1=b
a.image_attr1_gou:setVisible(b)
a.image_attr1_xuanding:setVisible(b)
a:updateUseGold()
a.image_attr1_xuanding:stopAllActions()
if(b)then
a:playSelectImage(a.image_attr1_xuanding)
end
end
function setSelectAttr2(a,b)
if(b)then
if not a.heroInfo:getWashId(2)and not a.proxy.wash_toHeroInfo:getWashId(2)then
g.alertSuspend:showAlert(string.format(lang("translate_865"),2))
return
end
end
a.select_attr2=b
a.image_attr2_gou:setVisible(b)
a.image_attr2_xuanding:setVisible(b)
a:updateUseGold()
a.image_attr2_xuanding:stopAllActions()
if(b)then
a:playSelectImage(a.image_attr2_xuanding)
end
end
function setSelectAttr3(a,b)
if(b)then
if not a.heroInfo:getWashId(3)and not a.proxy.wash_toHeroInfo:getWashId(3)then
g.alertSuspend:showAlert(string.format(lang("translate_865"),3))
return
end
end
a.select_attr3=b
a.image_attr3_gou:setVisible(b)
a.image_attr3_xuanding:setVisible(b)
a:updateUseGold()
a.image_attr3_xuanding:stopAllActions()
if(b)then
a:playSelectImage(a.image_attr3_xuanding)
end
end
function setSelectAttr4(a,b)
if(b)then
if not a.heroInfo:getWashId(4)and not a.proxy.wash_toHeroInfo:getWashId(4)then
g.alertSuspend:showAlert(string.format(lang("translate_865"),4))
return
end
end
a.select_attr4=b
a.image_attr4_gou:setVisible(b)
a.image_attr4_xuanding:setVisible(b)
a:updateUseGold()
a.image_attr4_xuanding:stopAllActions()
if(b)then
a:playSelectImage(a.image_attr4_xuanding)
end
end
_B(_M,"playSelectImage",5761)
function updateUseGold(a)
local b=0
if(a.select_attr1)then
b=b+a.proxy.heroWashConfig["translate_use"][1][3]
end
if(a.select_attr2)then
b=b+a.proxy.heroWashConfig["translate_use"][1][3]
end
if(a.select_attr3)then
b=b+a.proxy.heroWashConfig["translate_use"][1][3]
end
if(a.select_attr4)then
b=b+a.proxy.heroWashConfig["translate_use"][1][3]
end
a.label_gold:setText(b)
end
function onSelectHero(a)a:addRightHeroView()end
_B(_M,"createTabSound",533)
function addRightHeroView(a)
a.panel_hero2:removeAllChildren()
if(a.proxy.wash_toHeroInfo)then
a.label_name2:setText(a.proxy.wash_toHeroInfo["record"]["name"])
local b=ccc3(g.qualityColourConst.getColourByQualityId(a.proxy.wash_toHeroInfo["quality"]))
a.label_name2:setColor(b)
local c=LihuiSprite:new()
c:setId(a.proxy.wash_toHeroInfo:getLihuiId())
c:setScale(0.5)
a.panel_hero2:addChild(c)
a.image_plus:setVisible(false)
a.hero2_attrItem1:setData(a.proxy.wash_toHeroInfo,1)
a.hero2_attrItem2:setData(a.proxy.wash_toHeroInfo,2)
a.hero2_attrItem3:setData(a.proxy.wash_toHeroInfo,3)
a.hero2_attrItem4:setData(a.proxy.wash_toHeroInfo,4)
a.panel:getUIByName("Panel_hero2_attr1"):setVisible(true)
a.panel:getUIByName("Panel_hero2_attr2"):setVisible(true)
a.panel:getUIByName("Panel_hero2_attr3"):setVisible(true)
a.panel:getUIByName("Panel_hero2_attr4"):setVisible(true)
else
a.label_name2:setText(" ")
a.image_plus:setVisible(true)
a.panel:getUIByName("Panel_hero2_attr1"):setVisible(false)
a.panel:getUIByName("Panel_hero2_attr2"):setVisible(false)
a.panel:getUIByName("Panel_hero2_attr3"):setVisible(false)
a.panel:getUIByName("Panel_hero2_attr4"):setVisible(false)
end
end
function addHeroView(a)
a.label_name1:setText(a.heroInfo["record"]["name"])
local b=ccc3(g.qualityColourConst.getColourByQualityId(a.heroInfo["quality"]))
a.label_name1:setColor(b)
a.armature=LihuiSprite:new()
a.armature:setId(a.heroInfo:getLihuiId())
a.armature:setScale(0.5)
a.panel_hero1:addChild(a.armature)
a.hero1_attrItem1:setData(a.heroInfo,1)
a.hero1_attrItem2:setData(a.heroInfo,2)
a.hero1_attrItem3:setData(a.heroInfo,3)
a.hero1_attrItem4:setData(a.heroInfo,4)
end
function playEffect(a,b)
a.image_point1:setVisible(false)
a.image_point2:setVisible(false)
AudioEngine.playEffectByID(509)
g.uiEffectUtil:playArmature("xilianzhuanhuanTX_jiantou",nil,ccp(0,0),2,a.panel_texiao)
g.uiEffectUtil:playArmature("xilianzhuanhuanTX_bao",nil,ccp(0,0),36,a.image_fazhen)
g.uiEffectUtil:playArmature("xilianzhuanhuanTX_bao",nil,ccp(0,0),36,a.image_fazhen2)
local c=function()
AudioEngine.playEffectByID(g.soundConst.SOUND_LEVELUP_EFFECT)
g.uiEffectUtil:playArmature("qianghuajinglianTX","zhuanyi",ccp(0,0),0,a.image_bg2,nil,function()
a.is_ban_button=nil
a.image_point1:setVisible(true)
a.image_point2:setVisible(true)
end)
end
for d,e in ipairs(b)do
if(e==1)then
g.uiEffectUtil:playFadeIn(a.hero1_attrItem1,47,53)
g.uiEffectUtil:playFadeIn(a.hero2_attrItem1,54,60)
elseif(e==2)then
g.uiEffectUtil:playFadeIn(a.hero1_attrItem2,47,53)
g.uiEffectUtil:playFadeIn(a.hero2_attrItem2,54,60)
elseif(e==3)then
g.uiEffectUtil:playFadeIn(a.hero1_attrItem3,47,53)
g.uiEffectUtil:playFadeIn(a.hero2_attrItem3,54,60)
elseif(e==4)then
g.uiEffectUtil:playFadeIn(a.hero1_attrItem4,47,53)
g.uiEffectUtil:playFadeIn(a.hero2_attrItem4,54,60)
end
end
g.uiEffectUtil:delayDoCallback(a,60,c)
end
function getName(a)return g.panelNameConst.heroAttrTranslatePanel end end)
_R("game/modules/heroFormation/component/attrTranslate/HeroChooseItem",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
HeroProxy=_RM"hero.HeroProxy"
HeroWashAttrItem=_RM"heroFormation.component.HeroWashNowAttrItem"
heroInfo=nil
onButtonCallback=nil
type=nil
pos=nil
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSize(530,140))
a.proxy=HeroProxy:ins()
a:init()
end
function init(a)
local b=g.baseJsonUI:new("UI_heroDetail_herochange_item")
a:addChild(b)
b:addEvent(a:createEventTable())
a.label_name=b:getUIByName("Label_name")
a.label_level=b:getUIByName("Label_level")
a.label_upgrade_level=b:getUIByName("Label_upgrade_level")
a.image_item=b:getUIByName("Image_item")
a.image_gou=b:getUIByName("Image_gou")
a.panel_attr1=b:getUIByName("Panel_attr1")
a.panel_attr2=b:getUIByName("Panel_attr2")
a.panel_attr3=b:getUIByName("Panel_attr3")
a.panel_attr4=b:getUIByName("Panel_attr4")
a.attr_item1=HeroWashAttrItem:new()
a.attr_item2=HeroWashAttrItem:new()
a.attr_item3=HeroWashAttrItem:new()
a.attr_item4=HeroWashAttrItem:new()
a.panel_attr1:addChild(a.attr_item1)
a.panel_attr2:addChild(a.attr_item2)
a.panel_attr3:addChild(a.attr_item3)
a.panel_attr4:addChild(a.attr_item4)
a.attr_item1:hideSelectUI()
a.attr_item2:hideSelectUI()
a.attr_item3:hideSelectUI()
a.attr_item4:hideSelectUI()
a:setSelect(false)
end
_B(_M,"createEventTable",2656,"createTabSound",533,"onTouch",1483)
function setSelect(a,b)a.image_gou:setVisible(b)end
function setData(a,b)
a:clearData()
a.heroInfo=b[1]
a.attr_item1:setData(a.heroInfo,1)
a.attr_item2:setData(a.heroInfo,2)
a.attr_item3:setData(a.heroInfo,3)
a.attr_item4:setData(a.heroInfo,4)
a.item=BaseHeroIcon:new()
a.item:setHeroInfo(b[1])
a.image_item:addChild(a.item)
a.label_name:setText(a.heroInfo:getNameWitheEvolveLevel())
a.label_level:setText("LV."..a.heroInfo["level"])
local c,d,e=g.qualityColourConst.getColourByQualityId(a.heroInfo:getQuality())
a.label_name:setColor(ccc3(c,d,e))
if(a.heroInfo["quality"]>=5)then
a.label_upgrade_level:setVisible(true)
if a.heroInfo:isUpGildGold()then
a.label_upgrade_level:setText(string.format(lang("translate_4246"),a.heroInfo["gildGold_rank"]))
elseif a.heroInfo:isUpTrayGold()then
a.label_upgrade_level:setText(string.format(lang("translate_3726"),a.heroInfo["trayGold_rank"]))
elseif a.heroInfo:isUpColorGold()then
a.label_upgrade_level:setText(string.format(lang("translate_3131"),a.heroInfo["colorGold_rank"]))
elseif a.heroInfo:isUpPurpleGold()then
a.label_upgrade_level:setText(string.format(lang("translate_2702"),a.heroInfo["purpleGold_rank"]))
elseif a.heroInfo:isUpDarkGold()then
a.label_upgrade_level:setText(string.format(lang("translate_2303"),a.heroInfo["darkGold_rank"]))
elseif a.heroInfo:isUpGold()then
a.label_upgrade_level:setText(string.format(lang("translate_1726"),a.heroInfo["gold_rank"]))
else
local f=lang("translate_1577")
if(a.heroInfo["quality"]==5)then
f=lang("translate_863")
elseif(a.heroInfo["quality"]==6)then
f=lang("translate_864")
end
a.label_upgrade_level:setText(string.format(f,a.heroInfo["upgrade_level"]))
end
else
a.label_upgrade_level:setVisible(false)
end
a:setSelect(a.proxy.wash_toHeroInfo_temp==a.heroInfo)
end
_B(_M,"clearData",2584,"createInstance",239) end)
_R("game/modules/heroFormation/component/detailAttr/DetailAttrItemCommon",function(...) module(...,_SU"BaseUI",_PS)
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
titlelabel=nil
function ctor(a)a:initLayout()a:init()end
function init(a)a.list=g.databaseManager.heroInterfaceReader:getRowById(1)["attr_common"]end
_B(_M,"initLayout",5535)
function addLabel(a,b)
local c=50
for d,e in ipairs(b)do
if(e~=0)then
local f=Label:create()
f:setFontSize(22)
f:setAnchorPoint(ccp(0,0))
f:setText(g.databaseManager.affixReader:getRowById(e)["detail_name"])
a._container:addChild(f)
f:setPositionX(c+285*(d-1))
f:setPositionY(a.lastY)
f:setColor(ccc3(0xbf,0xa2,0x75))
local h=Label:create()
h:setFontSize(22)
h:setAnchorPoint(ccp(0,0))
local i=AttrCalculateUtil:getPureAttr(a.heroInfo,e)
i=math.floor(i)
h:setText(g.databaseManager.affixReader:getShowValue(e,i))
a._container:addChild(h)
h:setPositionX(c+285*(d-1)+140)
h:setPositionY(a.lastY)
h:setColor(ccc3(0xec,0xd7,0xb7))
end
end
a.lastY=a.lastY+35
end
function setHeroInfo(a,b)
a.heroInfo=b
a.lastY=0
for c=#a.list,1,-1 do
a:addLabel(a.list[c])
end
a.titlePanel:setPositionY(a.lastY)
local d=10
a:setSize(CCSize(585,a.lastY+a.titlePanel:getSize().height+d))
end
_B(_M,"createInstance",239) end)
_R("game/modules/heroFormation/component/detailAttr/DetailAttrItemSenior",function(...) module(...,_SM"heroFormation.component.detailAttr.DetailAttrItemCommon",_PS)
function init(a)
a.list=g.databaseManager.heroInterfaceReader:getRowById(1)["attr_senior"]
a._titlelabel:setText(lang("hero_detailAttr_title_2"))
end end)
_R("game/modules/heroFormation/component/detailAttr/DetailAttrItemSuper",function(...) module(...,_SM"heroFormation.component.detailAttr.DetailAttrItemCommon",_PS)
function init(a)
a.list=g.databaseManager.heroInterfaceReader:getRowById(1)["attr_super"]
a._titlelabel:setText(lang("hero_detailAttr_title_3"))
end end)
