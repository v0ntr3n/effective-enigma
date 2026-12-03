local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _RM=_P.rm local _RU=_P.ru
_R("game/modules/levelReward/LevelRewardItem",function(...) module(...,_SU"BaseUI",_PS)UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_levelUp_level")
a:addChild(a.panel)
a.label_name=a.panel:getUIByName("Label_message")
a.label_last=a.panel:getUIByName("Label_last")
a.label_cur=a.panel:getUIByName("Label_cur")
a.Image_arrow=a.panel:getUIByName("Image_arrow")
a.Image_up=a.panel:getUIByName("Image_up")
a.Image_up:setVisible(false)
end
function setData(a,b)
a.label_name:setText(b["name"])
a.label_last:setText(b["last"])
a.label_cur:setText(b["cur"])
a:startMotion()
end
function startMotion(a)
local b=0
UIEffectUtil:playFadeInAndMoveTo(a.label_name,1,14+b,-200,0)
UIEffectUtil:playFadeIn(a.Image_arrow,14,21+b)
UIEffectUtil:playScaleToAndFadeIn(a.label_cur,18,29+b,0.1,1)
end
function playFloat(a)
a.Image_up:setVisible(true)
UIEffectUtil:playFloat(a.Image_up,ccp(0,10),ccp(0,-10),1)
end
_B(_M,"dispose",118) end)
_R("game/modules/levelReward/LevelRewardPanel",function(...) module(...,_SU"BasePanel",_PS)LevelRewardItem=_RM"levelReward.LevelRewardItem"UIEffectUtil=require"ui.UIEffectUtil"jueseshengjiTX_up="common/jueseshengjiTX_up"jueseshengjiTX_down="common/jueseshengjiTX_down"
function ctor(a,b,c)a.curlv=c local d=g.databaseManager.levelRewardReader:getRowById(a.curlv)a.reward=d.reward a.rewardBrief=d.reward_brief a.man_offset=d.man_offset a.woman_offset=d.woman_offset a:loadRes()g.assetManager:addSpriteFrameByName"levelup"super.ctor(a,b)a:addTransparentBlock()a:setBlackBg(false)a.isSelfOpen=true a:initLayout()g.SDKUtil.sendInformationToPlatform"2"g.SDKUtil.userDismiss()end
function loadRes(a)g.assetManager:loadRes(jueseshengjiTX_up)g.assetManager:loadRes(jueseshengjiTX_down)end
function removeRes(a)g.assetManager:removeRes(jueseshengjiTX_up)g.assetManager:removeRes(jueseshengjiTX_down)end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_levelUp_main"a:addWidget(a.panel)a.panel_light=a.panel:getUIByName"Panel_light"a.panel_title=a.panel:getUIByName"Panel_title"a.img_bg=a.panel:getUIByName"Image_levelBg"a.pl_title=a.panel:getUIByName"Panel_title"a.pl_lh=a.panel:getUIByName"Panel_cut"local b=g.mainData.userdata.dress_id local c=g.databaseManager.fashionReader:getRowById(b)local d=c.lihui_id[g.mainData.userdata.sex]local e=a.woman_offset if g.mainData.userdata.sex==1 then e=a.man_offset end a.armature=g.spineSpriteManager:getLihuiSprite(d)a.pl_lh:addChild(a.armature)a.armature:setPosition(ccp(e[1],e[2]))a.armature:setScale(1.2)a:setData()a:startMotion()g.guideManager:register(a)AudioEngine.playEffectByID(g.soundConst.SOUND_USER_LV_UP)g.guideUIManager:hideLockAndFrame(false)end
_B(_M,"setData",2)
function setRewardList(a)a.items={}local b=a.rewardBrief local c=4 local d=#b local e=0 local f f=function()e=e+1 if d<e then for h,i in ipairs(a.items)do i:playFloat()end a:setReward()a:setOutSideClose(true,true)return end local j=LevelRewardItem:new()a:addChild(j)a.items[e]=j local k if e<3 then k={name=b[e][1],last=b[e][2],cur=b[e][3]}else local l=e-2 local m=g.priceIconFactory:getValueByType(a.reward[l][1])local n=m+a.reward[l][3]k={name=b[e],last=m,cur=n}end j:setData(k)local o=45*(c-(e-1))+40 j:setPosition(ccp(330,o))g.util:performWithDelay(a.img_bg,f,.01)end f()end
function setReward(a)g.rewardManager:addRewardsByFixTb(a.reward,false)end
function startMotion(a)local b={}b.type=g.modelConst.MT_NORMALEFFECT b.motion_id="jueseshengjiTX_up"b.path="common/"a.effect=g.actionDisplayManager:getActionSprite(b)a.pl_title:addNode(a.effect)a.effect:play()UIEffectUtil:playArmature("jueseshengjiTX_down",nil,ccp(0,0),10,a.panel_light)UIEffectUtil:playFadeIn(a.pl_lh,10,12)UIEffectUtil:playScaleToAndFadeIn(a.img_bg,39-15,53-15,.1,1)local c=function()AudioEngine.playEffectByID(414)a:setRewardList()end g.util:performWithDelay(a.img_bg,c,.01)end
function close(a)g.guideUIManager:hideLockAndFrame(true)g.guideManager:nextStep(a._guideDto)g.levelRewardManager:functionOpenPanel()sendNotification(g.noteConst.LEVEL_UP_PANEL_CLOSE)super.close(a)end
function getName(a)return g.panelNameConst.levelRewardPanel end
function dispose(a)if a.effect then a.effect:dispose()a.effect=nil end if a.armature then a.armature:dispose()a.armature=nil end g.assetManager:removeSpriteFrameByName"levelup"a:removeRes()g.guideManager:unregister(a)a.panel=nil super.dispose(a)end
function getGuideName(a)return"LevelRewardPanel"end
_B(_M,"guideProcess",556,"guideClear",108) end)
