local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/armMaster/ArmMasterOkPanel",function(...) module(...,_SU"BasePanel",_PS)
UIEffectUtil=_RU"UIEffectUtil"
FrameRate=60
xingxing="armMaster/qianghuadashidacheng_xingxing"
caidaiguang="armMaster/qianghuadashidacheng_caidaiguang"
guang="armMaster/qianghuadashidacheng_guang1"
jiantou="armMaster/qianghuadashidacheng_jiantou"
bao="armMaster/qianghuadashidacheng_bao"
condition={lang("armMaster_1"),lang("armMaster_2"),lang("armMaster_3"),lang("armMaster_4"),"",""}
des={lang("armMaster_5"),lang("armMaster_6"),lang("armMaster_7"),lang("armMaster_8"),lang("armMaster_44"),lang("armMaster_57")}
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
id=nil
level=nil
function ctor(a,b,c)
if(c)then
a.id=c["id"]or 1
a.level=c["level"]or 1
else
a.id=1
a.level=1
end
super.ctor(a)
a:loadRes()
a:initLayout()
a:updateValue()
a:playAction12()
a:playEffect()
a:playAction()
end
_B(_M,"loadRes",4604,"removeRes",4607,"dispose",996)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_strengthenMaster_done")
a:addWidget(a.panel)
a:setBlackBg()
a.image_titleBg=a.panel:getUIByName("Image_titileBg")
a.image_bg_attr=a.panel:getUIByName("Image_bg_attr")
a.image_hammer1=a.panel:getUIByName("Image_hammer1")
a.image_hammer2=a.panel:getUIByName("Image_hammer2")
a.image_pointBig=a.panel:getUIByName("Image_pointBig")
a.label_condition=a.panel:getUIByName("Label_condition")
a.label_beforeName=a.panel:getUIByName("Label_beforeName")
a.label_afterName=a.panel:getUIByName("Label_afterName")
a.image_beforeName=a.panel:getUIByName("Image_beforeName")
a.image_afterName=a.panel:getUIByName("Image_afterName")
a.panel_light=a.panel:getUIByName("Panel_light")
for b=1,4 do
a[string.format("label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_attrName%s",b))
a[string.format("label_attrName%s",b)]:setAnchorPoint(ccp(1,0.5))
a[string.format("label_attrBefore%s",b)]=a.panel:getUIByName(string.format("Label_attrBefore%s",b))
a[string.format("label_attrAfter%s",b)]=a.panel:getUIByName(string.format("Label_attrAfter%s",b))
a[string.format("image_point%s",b)]=a.panel:getUIByName(string.format("Image_point%s",b))
a[string.format("label_num%s",b)]=a.panel:getUIByName(string.format("Label_num%s",b))
a[string.format("image_add%s",b)]=a.panel:getUIByName(string.format("Image_add%s",b))
end
a.panel_add=a.panel:getUIByName("Panel_add")
end
_B(_M,"playEffect",7200)
function updateValue(a)
a.label_condition:setText(string.format(condition[a.id],g.databaseManager.lvUpMasterReader:getMinLevel(a.id,a.level+1)))
a.label_beforeName:setText(string.format(des[a.id],a.level))
a.label_afterName:setText(string.format(des[a.id],a.level+1))
local b=nil
if(a.level>0)then
b=g.databaseManager.lvUpMasterReader:getAttr(a.id,a.level)
else
b={{0,0},{0,0},{0,0},{0,0}}
end
local c=g.databaseManager.lvUpMasterReader:getAttr(a.id,a.level+1)
a.attr_length=#c
for d=1,4 do
local e=b[d]
local f=c[d]
if(f)then
a[string.format("label_attrName%s",d)]:setText(g.databaseManager.affixReader:getName(f[1]))
a[string.format("label_attrBefore%s",d)]:setText(g.databaseManager.affixReader:getShowValue(f[1],e[2]))
a[string.format("label_attrAfter%s",d)]:setText(g.databaseManager.affixReader:getShowValue(f[1],f[2]))
a[string.format("label_num%s",d)]:setText(g.databaseManager.affixReader:getShowValue(f[1],f[2]-e[2]))
else
a[string.format("label_attrName%s",d)]:setVisible(false)
a[string.format("label_attrBefore%s",d)]:setVisible(false)
a[string.format("label_attrAfter%s",d)]:setVisible(false)
a[string.format("image_point%s",d)]:setVisible(false)
a[string.format("label_num%s",d)]:setVisible(false)
a[string.format("image_add%s",d)]:setVisible(false)
end
end
end
function playAction(a)
UIEffectUtil:playScaleToAndFadeIn(a.image_titleBg,9,16,3.2,1,function()AudioEngine.playEffectByID(8)end)
UIEffectUtil:playFadeIn(a.image_hammer1,27,36)
UIEffectUtil:playMoveToThenBack(a.image_pointBig,33,41,-60,0,5,-15,0)
UIEffectUtil:playScaleToAndFadeInThenScaleTo(a.image_hammer2,48,55,3.9,0.85,57,1,function()AudioEngine.playEffectByID(9)end)
UIEffectUtil:playFadeIn(a.image_beforeName,27,36)
UIEffectUtil:playFadeIn(a.image_afterName,55,60)
UIEffectUtil:playFadeIn(a.label_condition,55,60)
UIEffectUtil:playFadeIn(a.image_bg_attr,55,60)
UIEffectUtil:playFadeInAndMoveTo(a.label_attrName1,91,98,-40,0,function()AudioEngine.playEffectByID(413)end)
UIEffectUtil:playFadeInAndMoveTo(a.label_attrBefore1,91,98,-40)
UIEffectUtil:playFadeInAndMoveTo(a.image_point1,91,98,-40)
UIEffectUtil:playFadeIn(a.label_attrAfter1,91,98)
UIEffectUtil:playFadeInAndMoveTo(a.label_attrName2,96,103,-40)
UIEffectUtil:playFadeInAndMoveTo(a.label_attrBefore2,96,103,-40)
UIEffectUtil:playFadeInAndMoveTo(a.image_point2,96,103,-40)
UIEffectUtil:playFadeIn(a.label_attrAfter2,96,103)
if(a.attr_length>=3)then
UIEffectUtil:playFadeInAndMoveTo(a.label_attrName3,101,108,-40)
UIEffectUtil:playFadeInAndMoveTo(a.label_attrBefore3,101,108,-40)
UIEffectUtil:playFadeInAndMoveTo(a.image_point3,101,108,-40)
UIEffectUtil:playFadeIn(a.label_attrAfter3,101,108)
end
if(a.attr_length>=4)then
UIEffectUtil:playFadeInAndMoveTo(a.label_attrName4,106,113,-40)
UIEffectUtil:playFadeInAndMoveTo(a.label_attrBefore4,106,113,-40)
UIEffectUtil:playFadeInAndMoveTo(a.image_point4,106,113,-40)
UIEffectUtil:playFadeIn(a.label_attrAfter4,106,113)
end
a.panel_add:setVisible(false)
local b,c=a.panel_add:getPosition()
a.panel_add:setPosition(ccp(b,c-40))
local d=function()
a.panel_add:setVisible(true)
end
local e=CCArray:create()
e:addObject(CCDelayTime:create(122/60))
e:addObject(CCCallFunc:create(d))
e:addObject(CCSpawn:createWithTwoActions(CCFadeIn:create(7/60),CCMoveBy:create(7/60,ccp(0,55))))
e:addObject(CCMoveBy:create(5/60,ccp(0,-22)))
e:addObject(CCMoveBy:create(3/60,ccp(0,7)))
a.panel_add:runAction(CCSequence:create(e))
end
_B(_M,"playAction12",5886)
function getName(a)return g.panelNameConst.armMasterOk end end)
_R("game/modules/armMaster/ArmMasterPanel",function(...) module(...,_SU"BasePanel",_PS)
ArmItem=_RM"armMaster.component.ArmItem"
ArmConst=_RC"ArmConst"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TabButtonList=_RU"TabButtonList"
slot2Arm=_RC"HeroConst".slot2Arm
heroInfo=nil
master_id=nil
next_minLevel=nil
des={lang("armMaster_9"),
lang("armMaster_10"),
lang("armMaster_11"),
lang("armMaster_12")}
_B(_M,"ctor",4959,"regNote",3450,"removeNote",2373,"update",1903,"initLayout",8283,"updateRp",6097,"_creatRedPoint",6027,"clear",166,"cellCreater",5682,"_getMasterId",661)
function _onTouch(a,b)
local c=nil
if(a.master_id==5)then
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_89))then
if(ArmConst.isArm(b["type"])and b["dbItem"]["quality"]==6)then
local d=function()a:update()end
end
end
return
elseif(a.master_id==1 or a.master_id==3)then
c=ArmConst.OP_STRENGTH
g.moduleManager.open(g.panelNameConst.armExtMain,{b,c,["show_page_armMaster"]=true})
elseif(a.master_id==2 or a.master_id==4 or a.master_id==8 or a.master_id==11)then
c=ArmConst.OP_PROGRESS
g.moduleManager.open(g.panelNameConst.armExtMain,{b,c,["show_page_armMaster"]=true})
end
end
_B(_M,"initTabButtons",8420,"isAllArmFull",5094,"isAllStarAllFull",5598,"isAllTreasureFull",5095,"isAllStarTreasureFull",5599,"isAllAwakeFull",4542,"setTabBtnListVisible",2306,"onButtonBan",2)
title_str={lang("armMaster_30"),lang("armMaster_31"),lang("armMaster_32"),lang("armMaster_33"),lang("armMaster_34"),lang("armMaster_55"),
nil,lang("armMaster_33"),lang("translate_1099"),lang("translate_1099"),lang("armMaster_33"),lang("translate_1099"),nil,lang("translate_1823"),lang("translate_1823")}
tip_str={lang("armMaster_35"),lang("armMaster_36"),lang("armMaster_37"),lang("armMaster_38"),lang("armMaster_39"),lang("armMaster_56"),
nil,lang("armMaster_36"),nil,nil,lang("armMaster_38")}
level_str={lang("armMaster_40"),lang("armMaster_41"),lang("armMaster_42"),lang("armMaster_43"),lang("armMaster_44"),lang("armMaster_57"),
nil,lang("translate_1100"),lang("translate_1101"),lang("translate_1102"),lang("translate_1103"),lang("translate_1104"),nil,lang("translate_1824"),lang("translate_2020")}
notice_str={lang("armMaster_45"),lang("armMaster_46"),lang("armMaster_47"),lang("armMaster_48"),lang("armMaster_49"),lang("armMaster_58")}
levelRequire_str={lang("armMaster_50"),lang("armMaster_51"),lang("armMaster_52"),lang("armMaster_53"),lang("armMaster_54"),lang("armMaster_59"),
nil,lang("translate_1105"),lang("translate_1106"),lang("translate_1108"),lang("translate_1107"),lang("translate_1109"),nil,lang("translate_1825"),lang("translate_2021")}
_B(_M,"onButtonHandler",8120,"getArmsByMasterId",7776,"getMasterLevel",7132,"createEventTable",533)
function setArms(a,b)a.listView:resetData(b)end
_B(_M,"setAttr",8213)
function getName(a)return g.panelNameConst.armMaster end end)
_R("game/modules/armMaster/component/ArmItem",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
UIEffectUtil=_RU"UIEffectUtil"
getMasterIdCallback=nil
onTouchCallback=nil
function ctor(a,b)
super.ctor(a,b)
a:setSize(CCSize(378,115))
a:init()
end
function init(a)
local b=g.baseJsonUI:new("UI_strengthenMaster_item")
a:addChild(b)
a.labelName=b:getUIByName("Label_name")
g.util.addLabelStrokeHex(a.labelName,"11223b")
a.labelPer=b:getUIByName("Label_exp")
a.progressBar=b:getUIByName("ProgressBar_6")
a.image_frame=b:getUIByName("Image_frame")
a.label_equip_with=b:getUIByName("Label_equip_with")
a.label_equip_with:setColor(ccc3(0x42,0xCD,0x46))
b:addTouchEventListener(function(b,c)
if(c==TOUCH_EVENT_ENDED)then
a:onTouch()
end
end)
end
function setData(a,b)
a:clearData()
a.arm=b
a.icon=BaseItemIcon:new()
a.icon:setItemInfo(a.arm,100)
a.image_frame:addChild(a.icon)
local c=a.arm:getHeroInfo()
if(c)then
a.label_equip_with:setText(c:getName())
end
a.labelName:setText(a.arm["dbItem"]["name"])
a.labelName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality)))
local d,e=a.getMasterIdCallback()
local f=0
if(d==1 or d==3)then
e=e or a.arm["reinforce_level"]
a.labelPer:setText(string.format("%s/%s",a.arm["reinforce_level"],e))
f=a.arm["reinforce_level"]/e*100
elseif(d==5 or d==9)then
e=e or a.arm["star_rank"]
a.labelPer:setText(string.format("%s/%s",a.arm["star_rank"],e))
f=a.arm["star_rank"]/e*100
elseif(d==6 or d==10 or d==12)then
e=e or a.arm["star_level"]
a.labelPer:setText(string.format("%s/%s",a.arm["star_level"],e))
f=a.arm["star_level"]/e*100
elseif(d==2 or d==4 or d==8 or d==11)then
e=e or a.arm["progress_level"]
a.labelPer:setText(string.format("%s/%s",a.arm["progress_level"],e))
f=a.arm["progress_level"]/e*100
elseif(d==14 or d==15)then
e=e or a.arm["gold_rank"]
a.labelPer:setText(string.format("%s/%s",a.arm["gold_rank"],e))
f=a.arm["gold_rank"]/e*100
end
a:setPer(f)
if(a.show_arrow)then
a:addArrow()
end
end
function addArrow(a)
local b=ImageView:create()
b:setAnchorPoint(ccp(0,0))
b:setPosition(ccp(70,10))
b:loadTexture("jsonUI/publicSource/icon/public_icon_pointUp2.png")
b:setScale(0.8)
a.icon:addChild(b,10)
a.arrow=b
UIEffectUtil:playFloat(a.arrow,ccp(0,-6),ccp(0,6),0.35)
end
function setPer(a,b)a.progressBar:setPercent(b)end
function clearData(a)
if(a.icon)then
a.icon:removeFromParentAndCleanup(true)
a.icon=nil
end
end
function onTouch(a)AudioEngine.playEffectByID(58)a.onTouchCallback(a.arm)end
_B(_M,"createInstance",239,"dispose",2) end)
