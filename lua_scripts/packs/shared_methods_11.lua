local S=require("packs.init").S
S[7501]=function(a)
if hasNotification(g.superMapConst.CC_PUSH_BUILD_GUILD_CHANGE,a)then
removeNotification(g.superMapConst.CC_PUSH_BUILD_GUILD_CHANGE,a)
end
if hasNotification(g.superMapConst.CC_PUSH_USER_STATE_CHANGE,a)then
removeNotification(g.superMapConst.CC_PUSH_USER_STATE_CHANGE,a)
end
if hasNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)then
removeNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)
end
if hasNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_END,a)then
removeNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_END,a)
end
if hasNotification(g.superMapConst.CC_PUSH_ENTER_MAP,a)then
removeNotification(g.superMapConst.CC_PUSH_ENTER_MAP,a)
end
if hasNotification(g.superMapConst.CC_NOTE_GOTO_BATTLE_LIST,a)then
removeNotification(g.superMapConst.CC_NOTE_GOTO_BATTLE_LIST,a)
end
end
S[7502]=function(a,b)
a._guideDto=b
if b.subFlag==2 then
g.guideUIManager:lockScreen(ccp(0,0),0,0)
g.guideUIManager:setBlack(ccp(0,0),0,0)
local c=CCDelayTime:create(1/60)
local d=CCCallFunc:create(function()
g.guideUIManager:hideBlack()
g.guideUIManager:unlockScreen()
local b=a.listView:getCellByIndex(2)
b:regNextStep(function()a:nextGuide()end)
local c=b:getGuideEquipBtn()
a:_guideLogic(c)
end)
a:runAction(CCSequence:createWithTwoActions(c,d))
end
end
S[7503]=function(a,b)
a._iconSize=100
local c=ccc3(g.qualityColourConst.getColourByQualityId(a._data.dbItem.quality))
a.img_slot:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a._data.dbItem.list_pic))
if a._data.isActivate==true then
g.util:shader(a.img_slot,0,true)
else
g.util:shader(a.img_slot,1,true)
end
if a._data.formationPos and a._data.formationPos>0 then
a.img_equip:setVisible(true)
else
a.img_equip:setVisible(false)
end
a.img_red:setVisible(a:checkRedPoint())
end
S[7504]=function(a,b)
a.fightEndData={}
local c={}
for d,e in ipairs(b["atkRet"])do
local f=e[6]
c[f]=c[f]or 0
c[f]=c[f]+1
end
local g=b["winnerTeam"]
a.fightEndData["winNumMap"]=c
a.fightEndData["winnerTeam"]=g
if(b["attack_team"]["team_id"]==g)then
a.fightEndData["team_win"]=b["attack_team"]
a.fightEndData["team_lose"]=b["defend_team"]
else
a.fightEndData["team_win"]=b["defend_team"]
a.fightEndData["team_lose"]=b["attack_team"]
end
end
S[7505]=function(a,b)
local c,d,e,f=a:rebornUpGoldArm(b)
local g,h,i,j=a:rebornEvolveArm(b)
local k=d+h
local l={}
for m,n in pairs(e)do
l[m]=n
end
for o,p in pairs(i)do
l[o]=(l[o]or 0)+p
end
local q=b[1]
local r=q:getDecomposeId()
local s={}
s[r]=1
local t=a:itemComposeTable(s,a:armDecompose(l),k)
return t,k,l,r
end
S[7506]=function(a,b,c)
a._proxy:funcTip(string.format("删除镖车 %s %d",tostring(b or false),c))
local d
if b then
d=a.enemyCarts[c]
a._proxy:funcTip("清除别人的镖车 id="..c)
if d and d.removeFromParentAndCleanup then
a.enemyCarts[c]=nil
else
a._proxy:funcTip("目标镖车已被删除 id="..c)
end
else
d=a.othersCarts[c]
a._proxy:funcTip("清除别人的镖车 id="..c)
if d and d.removeFromParentAndCleanup then
a.othersCarts[c]=nil
else
a._proxy:funcTip("目标镖车已被删除 id="..c)
end
end
if d~=nil and d.remove then
d:remove()
end
end
S[7507]=function(a,b,c)
if a.effectSpriteDown then
a.effectSpriteDown:setPosition(ccp(a.effectSpriteDown:getPositionX()+b,a.effectSpriteDown:getPositionY()+c))
end
if a.effectSpriteUp then
a.effectSpriteUp:setPosition(ccp(a.effectSpriteUp:getPositionX()+b,a.effectSpriteUp:getPositionY()+c))
end
if a.spine_other then
a.spine_other:setPosition(ccp(a.spine_other:getPositionX()+b,a.spine_other:getPositionY()+c))
end
a.icon:setPosition(ccp(a.icon:getPositionX()+b,a.icon:getPositionY()+c))
end
S[7508]=function(a)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={[a._btnAttr]=5,[a._btnCost]=5}
a.tabButtons:setTouchBeginSoundMap(b)
local c={}
c[a._btnAttr]=function()a:_onAttr()end
c[a._btnCost]=function()a:_onCost()end
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(a._btnAttr)
a:_onAttr()
end
S[7509]=function(a)
a:_removeNoter()
a._proxy.network:close()
if a.sMap then
a.sMap:dispose()
end
if a.smView then
a.smView:dispose()
end
if a.priceItem then
a.priceItem:dispose()
end
if a.btnsItem then
a.btnsItem:dispose()
end
if a.timeItem then
a.timeItem:dispose()
end
if a.reviveItem then
a.reviveItem:dispose()
end
if a.chatItem then
a.chatItem:dispose()
end
if a.victoryTipsItem then
a.victoryTipsItem:dispose()
end
a:removePhaseTime()
a:removeResCache()
a:stopBgMusic()
super.dispose(a)
end
S[7510]=function(a)
a:addArmBg(a.arm["dbItem"]["id"],a.arm["dbItem"]["id"])
a.label_name1:setText(a.arm["dbItem"]["name"])
a.label_name1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality)))
a.label_name2:setText(a.arm["dbItem"]["name"])
a.label_name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality)))
a.label_zizhi1:setText(a.arm.dbItem["item_class"])
a.label_zizhi2:setText(a.arm.dbItem["item_class"])
a:update()
end
S[7511]=function(a)
local b=a._taskDbReader:getAllIds()
table.sort(b,function(b,c)
local d=b
local e=c
local f=a._taskRecord[tostring(d)].status
local g=a._taskRecord[tostring(e)].status
local h=a._taskDbReader:getRowById(d).order
local i=a._taskDbReader:getRowById(e).order
if f==3 then
f=10
elseif f==2 then
f=-1
end
if g==3 then
g=10
elseif g==2 then
g=-1
end
if f~=g then
return f<g
else
return h<i
end
end)
return b
end
S[7512]=function(a)
local b=a:getComposeTreasure()
local c={}
for d,e in ipairs(b)do
local f=e.dbItem.quality
if a:checkComposeQuality(f)then
if c[f]==nil then
c[f]={}
end
table.insert(c[f],e)
end
end
local g={}
for h,i in ipairsByKey(toarray(c))do
if#i>=5 then
local j={}
for k,l in ipairs(i)do
table.insert(j,l)
if#j==5 then
table.insert(g,j)
j={}
end
end
end
end
return g
end
S[7513]=function(a,b)
a.itemName:setText(b["name"])
a.itemName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b["quality"])))
a.label_hero:setText(" ")
a.label_des:setText(" ")
a.button_equip:setTitleText(lang("arm_24"))
a.button_equip:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal_press.png")
a:addIcon(b["id"])
a:addAttr(b["base_ids"])
if(b["type"]==7 or b["type"]==9)then
a.label_level:setText(lang("arm_25"))
else
a.label_level:setText("LV.1")
a.label_progress:setText(" ")
end
end
S[7514]=function(a,b)
a.panel=g.baseJsonUI:new("UI_Tips_Item")
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_own=a.panel:getUIByName("Label_own")
a.lb_num=a.panel:getUIByName("Label_ownNum")
a.lb_info=a.panel:getUIByName("Label_describe")
a.lb_title=a.panel:getUIByName("Label_title")
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:addChild(a.panel)
a.panel:setTouchEnabled(false)
a:setSize(a.panel:getSize())
a:setItemInfo(b)
end
S[7515]=function(a,b)
table.sort(b,function(a,b)
local c=a:getYanWuInfo()
local d=b:getYanWuInfo()
if c and d==nil then
return true
elseif c==nil and d then
return false
end
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality>b.dbItem.quality
end
if a.dbItem.gem_level~=b.dbItem.gem_level then
return a.dbItem.gem_level>b.dbItem.gem_level
end
if a.num~=b.num then
return a.num>b.num
end
if a.templateId~=b.templateId then
return a.templateId>b.templateId
end
end
)
end
S[7516]=function(a,b)
if b:isUpgradeMaxLv()then
return
end
local c=b.curLevel
local d=tonumber(b.curLevel)+1
local e=b.dbData["skill_prerequisites"..d]
if e[1]==0 then return{}end
local f={}
for h,i in ipairs(e)do
local j=g.mainData.hunshiTechData:getTechInfoById(i[1])
local k=true
if j.curLevel<i[2]then
k=false
end
if not k then
local l={}
l.isUnLock=k
l.unLockTechInfo=j
l.needLv=i[2]
table.insert(f,l)
end
end
return f
end
S[7517]=function(a,b)
if not b then return end
local c=100
local d=27
a._itemContainer:removeAllChildrenWithCleanup(true)
local e=0
for f,g in ipairs(b)do
f=f-1
local h=DropItemCell:new()
h:setData(g)
a._itemContainer:addChild(h)
local i=(c+d)*f
local j=0
h:setPosition(ccp(i,j))
if i>e then e=i end
end
e=e+c
local k=a._itemContainer:getParent():getContentSize()
local l=(k.width-e)*0.5
a._itemContainer:setPositionX(l)
end
S[7518]=function(a,b)
if not b then return end
local c=95
local d=27
a._itemContainer:removeAllChildrenWithCleanup(true)
local e=0
for f,g in ipairs(b)do
f=f-1
local h=ListItem:new()
h:setData(g)
a._itemContainer:addChild(h)
local i=(c+d)*f
local j=0
h:setPosition(ccp(i,j))
if i>e then e=i end
end
e=e+c
local k=a._itemContainer:getParent():getContentSize()
local l=(k.width-e)*0.5
a._itemContainer:setPositionX(l)
end
S[7519]=function(a,b,c)
if c==DecomposeConst.HERO then
a.selectedItemsTmpMap[b.hid]=nil
a.currentSelectedNum=a.currentSelectedNum-1
elseif c==DecomposeConst.ITEM then
if b.tempItemType==g.itemConsts.ITEM_TYPE_GODARM_GEM then
if a.selectedItemsTmpMap[b.id].num and a.selectedItemsTmpMap[b.id].num>1 then
a.selectedItemsTmpMap[b.id].num=a.selectedItemsTmpMap[b.id].num-1
else
a.selectedItemsTmpMap[b.id]=nil
a.currentSelectedNum=a.currentSelectedNum-1
end
else
a.selectedItemsTmpMap[b.id]=nil
a.currentSelectedNum=a.currentSelectedNum-1
end
end
end
S[7520]=function(a,b,c,d)if b.ret=="ok"then g.mainData.friendData:addFriend(d)sendNotification(g.noteConst.FRIEND_CONSENT_FRIEND,d)elseif b.ret=="user_exceed_max"then g.alertSuspend:showAlert(lang"friend_33",0,2)return elseif b.ret=="friend_exceed_max"then g.alertSuspend:showAlert(lang"friend_34",0,2)return elseif b.ret=="invalidrs"then g.alertSuspend:showAlert(lang"friend_35",0,2)return elseif b.ret=="failed"then g.alertSuspend:showAlert(lang"friend_36",0,2)return end if a.relationTipsTab[b.rs]then a.relationTipsTab[b.rs]()end end
S[7521]=function(a)
a._boxArmaturePanel:setVisible(false)
a._boxBtn:setVisible(true)
a._shadowImg:setVisible(true)
if a._proxy:getStronghBoxIsGot(a._chapter_id,a._copyId)then
a._boxBtn:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,"public_box_4_open"))
a:clearArmatureByIndex(1)
else
if a._proxy:getStarNumByStronghId(a._chapter_id,a._copyId)>0 then
a._boxArmaturePanel:setVisible(true)
a._boxBtn:setVisible(false)
a._shadowImg:setVisible(false)
else
a._boxBtn:loadTextureNormal(string.format("%sbox/%s.png",g.resPathConst.PublicSource,"public_box_4_close"))
a:clearArmatureByIndex(1)
end
end
end
S[7522]=function(a)
a.chatLV=a.panel:getUIByName("ListView_chat")
a.chatBgImg=a.panel:getUIByName("Image_chatBg")
a.touchImg=a.panel:getUIByName("Image_touch")
a.chatLV:setDirection(SCROLLVIEW_DIR_VERTICAL)
a.chatLVA=ListViewWithBaseCellAdapter:new()
a.chatLVA:regUI(a.chatLV,ChatMainItem,54,5,1,220,0)
a.chatLVA:resetData(ChatProxy._showData)
a.chatLVA:jumpToPercent(100)
a.touchImg:addTouchEventListener(
function(a,b)
if b==TOUCH_EVENT_ENDED then
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_15,true)then
end
end
end
)
a.chatBgImg:setScale(0)
end
S[7523]=function(a)
a.panel=g.baseJsonUI:new("UI_arm_colorGold_activate_cell")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.icon=a.panel:getUIByName("Image_skillicon")
a.imageIconFrame=a.panel:getUIByName("Image_purpleGoldsuit_bg")
a.imageIconFrame:ignoreContentAdaptWithSize(false)
a.name=a.panel:getUIByName("Label_skill_name")
a.des=a.panel:getUIByName("Label_skill_des")
a.imageInActivated=a.panel:getUIByName("Image_skill_dark")
a.imageActivated=a.panel:getUIByName("Image_skill_light")
a.imageIconFrame:loadTexture(string.format("gameImage/frame/frame_%s.png",9))
a.imageIconFrame:setSize(CCSize(82,82))
end
S[7524]=function(a)if a.arm:isGoldMax()then a.label_level_before:setText(lang"translate_2094")else a.label_level_before:setText(string.format(lang"translate_1772",a.arm.gold_rank,a.arm.gold_level))end a.label_level_after:setText""local b,c=a.arm:getGoldRankAndLevel()local d,e=a.arm:getNextGoldRankAndLevel()a.is_level_up=e>c for f=1,3 do if b>=f then a["image_rank"..f]:setVisible(false)else a["image_rank"..f]:setVisible(true)end end a:updateMidLayer()a:updateJieItem()a:updateMaterials()a:updateAttrValue()end
S[7525]=function(a)
local b=a:_creatImage()
b:setPosition(ccp(170,0))
a.panel_hero:addChild(b)
b:setVisible(false)
local c=function()
b:setVisible(true)
b:setScale(0.52)
end
local d=CCArray:create()
d:addObject(CCDelayTime:create(62/60))
d:addObject(CCCallFunc:create(c))
d:addObject(CCScaleTo:create(8/60,2))
d:addObject(CCScaleTo:create(33/60,2.5))
d:addObject(CCScaleTo:create(6/60,1))
b:runAction(CCSequence:create(d))
end
S[7526]=function(a,b)
table.sort(b,function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality>b.dbItem.quality
end
if a.progress_level~=b.progress_level then
return a.progress_level>b.progress_level
end
if a.star_level~=b.star_level then
return a.star_level>b.star_level
end
if a.reinforce_level~=b.reinforce_level then
return a.reinforce_level>b.reinforce_level
end
if a.dbItem.item_class~=b.dbItem.item_class then
return a.dbItem.item_class>b.dbItem.item_class
end
if a.templateId~=b.templateId then
return a.templateId<b.templateId
end
end
)
end
S[7527]=function(a,b,c)
a._container:removeAllChildrenWithCleanup(true)
local d=#b
local e=0
for f=d,1,-1 do
local g=b[f]
local h=PetGoldItemSkillItem:new()
local i=0
if(c)then
i=c[f]
end
h:setSkillId(g,i)
h:setPosition(ccp(0,e+50))
e=e+260
a._container:addChild(h)
end
a.titlePanel:setPositionY(e)
local j=10
a:setSize(CCSize(a.panel:getSize().width,e+a.titlePanel:getSize().height+j))
end
S[7528]=function(a,b,c)
local d=nil
if(b["progress_add"][c])then
d={}
d[1]=b["progress_add"][c][1]
d[2]=b["progress_add"][c][2]*a.arm["progress_level"]
if(b["base_ids"][c])then
d[2]=d[2]+b["base_ids"][c][2]
end
if(a.record["grow_ids"][c])then
d[2]=d[2]+b["grow_ids"][c][2]*(a.arm["reinforce_level"]-1)
end
end
return d
end
S[7529]=function(a,b,c,d)
for e,f in ipairs(b)do
f:setOpacity(0)
end
local h=0.2
local i=1
local j=function()
if c then c()end
end
local k=nil
k=function()
if d[i]then
AudioEngine.playEffectByID(d[i])
end
local a=b[i]
if a then
UIEffectUtil:playFadeInAndMoveToThenBack(a,0,10,1100,0,5,50,0)
g.util:performWithDelay(a,k,h-0.1)
else
j()
end
i=i+1
end
g.util:performWithDelay(b[i],k,0.1)
end
S[7530]=function(a,b,c,d)if d>0 then local e=g.itemFactory:getRecord(c)a["slot"..b]:addContent(c)a["image_item"..b]:setVisible(true)a["label_itemName"..b]:setText(e.name)a["label_itemName"..b]:setColor(ccc3(g.qualityColourConst.getColourByQualityId(e.quality)))a["label_num"..b]:setText(string.format("%s/%s",g.mainData.bagData:getNumByTempId(c),d))else a["image_item"..b]:setVisible(false)a["label_itemName"..b]:setText" "a["label_num"..b]:setText" "end end
S[7531]=function(a)
a.Label_other_left:setText(lang("translate_3629"))
local b=g.timeManager:getServerTime()
a.BaseMarch=a.userSelfInfo.BaseUserWarInfo.BaseMarch
a.totalTime=a.BaseMarch.MarchEndTime-a.BaseMarch.MarchStartTime
a.curTime=a.BaseMarch.MarchNeedSec-(b-a.BaseMarch.MarchStartTime)
a:addTime(a.curTime)
a.ProgressBar_other:setPercent(a.curTime/a.totalTime*100)
a.clickFun=function()
local b=a.proxy:getMapStartPos()
sendNotification(g.superMapConst.CC_SET_LOCALIZATION,{coor=b})
end
local c=ccc3(0xff,0xf8,0xd0)
a.Label_other_left:setColor(c)
end
S[7532]=function(a)
if a.arm:isGoldMax()then
a.panel_gold_jiban:setVisible(false)
return
end
a.panel_gold_jiban:setVisible(false)
local b,c=a.arm:getNextGoldGift()
if b then
return
end
local d=g.mainData.userdata.currentConfig["jewel_gold_number"]
if a.arm.gold_rank==(d[1]-1)and a.select_level==(d[2])then
local e=a.arm["dbItem"]["gold_union"]
a.panel_gold_jiban:setVisible(true)
local f=ArmJiBanCell:new()
f:setData(e[1][1],e[1][2])
a.panel_gold_jiban:addChild(f)
end
end
S[7533]=function(a)
if g.mainData.userdata.chat_barrage_close then
a._input_post:setVisible(false)
a._input_post:setEnabled(false)
a._input_slogan:setEnabled(false)
a._input_slogan:setVisible(false)
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2217"),lang("friend_18"),nil)
return
end
local b=a._input_post:getText()
local c=a._info_data.post
local d=true
if b==c then
d=false
end
local e=false
if d then
e=a._proxy:modifyPost(b)
end
a._cur_type=nil
a._btn_sure_post:setVisible(false)
if not e then
a._input_post:setText(c)
end
end
S[7534]=function(a)
local b=a._data.dbShopItem.ware_limit
if#b>0 then
local c
local d
c,a.canBuy,d=a._data:getRewardByTb(b)
if a.canBuy==false then
a.lb_times:setVisible(false)
a.lb_note:setVisible(true)
local e=b[1][2]
local f=b[1][3]
if d==true then
if e/10000>=1 then
e=string.format(lang("shop_item_ui_wan"),e/10000)
end
end
a.lb_note:setText(string.format(c,e,f))
end
else
a.canBuy=true
end
a:checkBuy(a._data)
end
S[7535]=function(a)
local b=nil
local c=nil
if a.rankIndex>3 then
a.rankIcon:setVisible(false)
if a.rankIndex>10 then
a.rankBgIcon:setVisible(false)
else
a.rankBgIcon:setVisible(true)
end
b=a:getTexturePath(a.proxy.rankBgArray[4])
a.rankLabel:setText(a.rankIndex)
else
b=a:getTexturePath(a.proxy.rankBgArray[a.rankIndex])
c=a:getRankIconPath(a.proxy.rankIconArray[a.rankIndex])
a.rankIcon:setVisible(true)
a.rankBgIcon:setVisible(false)
a.rankIcon:loadTexture(c)
a.rankLabel:setText(" ")
end
end
S[7536]=function(a)
local b={}
local c=g.mainData.heroFormationData
local d=g.mainData.bagData:getEquipsTemp()
for e=1,HeroConst.FORMATION_HERO_MAX do
local f=c.position[e]
local h=(f and tonumber(f)~=0)and c:getHeroInfo(e)or nil
if(h)then
b[e]=a:getPositionArmRpState(c:getArmInfo(e),h)or a:isHeroCanLevelUp(h)or a:isHeroCanProgress(h)
b[e]=b[e]or a:getFashionState(e)or a:getHeroSkinState(h)
else
b[e]=a:_getPositionHaveHeroToFit(e)
end
end
return b
end
S[7537]=function(a,b)a._guideDto=b if b.subFlag==2 then local c=a._levelupBtn local d,e=c:getPosition()local f=c:getSize()local h=c:getParent():convertToWorldSpace(ccp(d,e))h=g.util:adapterPosition(h,false)if b.isLock then g.guideUIManager:lockScreen(h,f.width/2,f.height/2)if b.isBlackBg then g.guideUIManager:setBlack(h,f.width/2,f.height/2)end end g.guideUIManager:showGuideFrame(h,f.width/2,f.height/2)end end
S[7538]=function(a,b)
a._guideDto=b
if b.subFlag==2 then
local c=a.button_progress
local d,e=c:getPosition()
local f=c:getSize()
local h=c:getParent():convertToWorldSpace(ccp(d,e))
h=g.util:adapterPosition(h,false)
if b.isLock then
g.guideUIManager:lockScreen(h,f.width/2,f.height/2)
if b.isBlackBg then
g.guideUIManager:setBlack(h,f.width/2,f.height/2)
end
end
g.guideUIManager:showGuideFrame(h,f.width/2,f.height/2)
end
end
S[7539]=function(a,b)
if a.itemIcon==nil then
local c=0
local d,e=a.img_icon:getPositionX(),a.img_icon:getPositionY()
if g.itemFactory:getItemTypeByTid(b)==g.itemConsts.ITEM_TYPE_SPIRIT then
c=g.priceTypeConst.TYPE_8
d=d-10
e=e-5
else
c=g.priceTypeConst.TYPE_5
end
a.itemIcon=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,b,1,c,false)
a.itemIcon:setPosition(ccp(d,e))
a:addChild(a.itemIcon)
else
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
a:addItemIcon(b)
end
end
S[7540]=function(a,b,c)
super.setData(a,b,c)
a._data=b
a.level_limit=a._data["level_limit"]
if b.canBuyNum==-1 then
a.lb_num:setVisible(false)
else
a.lb_num:setVisible(true)
a.lb_num:setText(string.format("%s/%s",b.canBuyNum,b.ware_buy_limit))
end
if b.item_discount then
a.lb_discount:setVisible(true)
a.img_tabBg:setVisible(true)
a.lb_discount:setText(b.item_discount)
else
a.lb_discount:setVisible(false)
a.img_tabBg:setVisible(false)
end
a:addMoneyIcon(b)
a:setListView()
a:setBtStatus()
end
S[7541]=function(a)
a._xuanzhong_tip:stopAllActions()
a._xuanzhong_tip:setVisible(true)
local b=CCArray:create()
for c=1,4 do
b:addObject(CCDelayTime:create(0.2))
if c%2==1 then
local d=CCCallFunc:create(function()
a._xuanzhong_tip:setVisible(false)
end)
b:addObject(d)
else
local e=CCCallFunc:create(function()
a._xuanzhong_tip:setVisible(true)
end)
b:addObject(e)
end
end
local f=CCCallFunc:create(function()
a._xuanzhong_tip:setVisible(false)
end)
b:addObject(f)
a._xuanzhong_tip:runAction(CCSequence:create(b))
end
S[7542]=function(a)
a.imageAdd:setVisible(false)
a.imageRed:setVisible(false)
a.buttonSwap:setVisible(false)
a.imageLock:setVisible(false)
a.imageSlot1:loadTexture(string.format("%sbg/public_jm_slot0.png",g.resPathConst.PublicSource))
a.imageSlot:setVisible(false)
a.labelTurn:setText(a.record.turn)
if g.mainData.ployData.slots[a.index]==nil then
a.imageLock:setVisible(true)
elseif g.mainData.ployData.slots[a.index]==0 then
a.imageAdd:setVisible(true)
else
a.buttonSwap:setVisible(true)
a.imageSlot:setVisible(true)
a:addIcon()
end
end
S[7543]=function(a)a.itemIcon={}a.itemSlot={}a.itemPlus={}for b=1,4 do local c="Image_exp"..b local d=a.panel:getUIByName(c)local e=a.panel:getUIByName("Image_plus"..b)local f=BaseItemIcon:new()local h=a.itemList[b]f:setTemplateId(h,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_77)local i=g.mainData.bagData:getNumByTempId(h)f:updateNums(i)d:addChild(f)e:setVisible(i<=0)a.itemIcon[h]=f a.itemSlot[h]=d a.itemPlus[h]=e end end
S[7544]=function(a)
if g.mainData.userdata.chat_barrage_close then
a._input_post:setVisible(false)
a._input_post:setEnabled(false)
a._input_slogan:setEnabled(false)
a._input_slogan:setVisible(false)
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2217"),lang("friend_18"),nil)
return
end
local b=a._input_slogan:getText()
local c=a._info_data["slogan"]
local d=true
if b==c then
d=false
end
local e=false
if d then
e=a._proxy:modifySlogan(b)
end
a._btn_sure_slogan:setVisible(false)
a._cur_type=nil
if not e then
a._input_slogan:setText(c)
end
end
S[7545]=function(a)
local b=false
for c=1,4 do
local d=a.expItemList[c]
local e=g.mainData.bagData:getNumByTempId(d)
if e~=0 then
b=true
break
end
end
if not b then
g.alertSuspend:showAlert(lang("translate_1044"))
return
end
b=false
for f,h in ipairs(a.unionDatas)do
if(h["level"]<h:levelLimit())then
b=true
break
end
end
if not b then
g.alertSuspend:showAlert(lang("translate_1045"))
return
end
g.network:sendMsg(g.netConst.CS_FORMATION_HEROENCOURAGE_QUICK_LEVELUP,function(b,c)a:onQuickLevelUp(b)end,{})
end
S[7546]=function(a)
local b=false
for c=1,4 do
local d=a.expItemList[c]
local e=g.mainData_TM.bagData:getNumByTempId(d)
if e~=0 then
b=true
break
end
end
if not b then
g.alertSuspend:showAlert(lang("translate_1044"))
return
end
b=false
for f,h in ipairs(a.unionDatas)do
if(h["level"]<h:levelLimit())then
b=true
break
end
end
if not b then
g.alertSuspend:showAlert(lang("translate_1045"))
return
end
g.network:sendMsg(g.netConst_TM.CS_FORMATION_HEROENCOURAGE_QUICK_LEVELUP,function(b,c)a:onQuickLevelUp(b)end,{})
end
S[7547]=function(a)
local b={}
for c,d in ipairs(a:mapToTable(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_SOUL_JADE)))do
if d.progress_level>0 or d.reinforce_level>1 then
table.insert(b,d)
end
end
table.sort(b,function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality>b.dbItem.quality
end
if a.progress_level~=b.progress_level then
return a.progress_level>b.progress_level
end
if a.reinforce_level~=b.reinforce_level then
return a.reinforce_level>b.reinforce_level
end
return a.templateId<b.templateId
end
)
return b
end
S[7548]=function(a)
local b={}
for c,d in ipairs(a:mapToTable(g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_SOUL_STONE)))do
if d.progress_level>0 or d.reinforce_level>1 then
table.insert(b,d)
end
end
table.sort(b,function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality>b.dbItem.quality
end
if a.progress_level~=b.progress_level then
return a.progress_level>b.progress_level
end
if a.reinforce_level~=b.reinforce_level then
return a.reinforce_level>b.reinforce_level
end
return a.templateId<b.templateId
end
)
return b
end
S[7549]=function(a)
local b={}
for c,d in ipairs({1,2,3,4,5,9,11,12,13,14,15,19,32,33,55,56,94,95,96,97,98,99,100,101,111,114,115,109})do
b[d]=true
end
for e,f in pairs(a.soulSkillDetail)do
if(f)then
for g,h in pairs(f.attrSpecial)do
if b[g]then
a:_addAttr(g,h,a.attrMapStarSpecial)
else
a:_addAttr(g,h,a.attrMapStarSpecial2)
end
end
end
end
end
S[7550]=function(a,b)
if b==1 then
a.image_zhezhao:setVisible(true)
a.image_gou:setVisible(false)
a.image_lock:setVisible(false)
elseif b==2 then
a.image_zhezhao:setVisible(false)
a.image_gou:setVisible(false)
a.image_lock:setVisible(false)
elseif b==3 then
a.image_zhezhao:setVisible(false)
a.image_gou:setVisible(true)
a.image_lock:setVisible(false)
elseif b==4 then
a.image_zhezhao:setVisible(true)
a.image_gou:setVisible(false)
a.image_lock:setVisible(true)
end
if b==2 then
a.rewardEffect:setVisible(true)
else
a.rewardEffect:setVisible(false)
end
end
S[7551]=function(a,b)
local c,d=a:getHasPrice(b)
local e=b.price1
local f=b.price2
local g=0
local h=0
if b:hasIncreaseGold()then
local i=0
local j=0
while i<c do
j=j+1
if j>b:getCanBuyNum()then return b:getCanBuyNum()end
i=i+b.basePrice+b:getCurrentIncreaseGold(b.dbShopItem.increase_array,b.buyNum+j-1)
end
return j-1
else
g=math.floor(c/e)
if d then
h=math.floor(d/f)
return g<h and g or h
else
return g
end
end
end
S[7552]=function(a,b)local c={}local d=false if a._cur_level>=a._limit_level then d=true end if b and#b>0 then for e,f in pairs(b)do if f and"table"==type(f)then local h={}h.att_name=f[1]h.att_num=g.databaseManager.affixReader:getShowValue(f[1],f[2])local i=f[3]if i and not d then local j=i-f[2]h.add_value=g.databaseManager.affixReader:getShowValue(f[1],j)end table.insert(c,h)end end end return c end
S[7553]=function(a,b,c)
if c==DecomposeConst.HERO then
a.selectedItemsTmpMap[b.hid]=b
a.currentSelectedNum=a.currentSelectedNum+1
elseif c==DecomposeConst.ITEM then
if b.tempItemType==g.itemConsts.ITEM_TYPE_GODARM_GEM then
if a.selectedItemsTmpMap[b.id]and a.selectedItemsTmpMap[b.id].num then
a.selectedItemsTmpMap[b.id].num=a.selectedItemsTmpMap[b.id].num+b.num
else
a.selectedItemsTmpMap[b.id]=b
a.currentSelectedNum=a.currentSelectedNum+1
end
else
a.selectedItemsTmpMap[b.id]=b
a.currentSelectedNum=a.currentSelectedNum+1
end
end
a.currentSelectedType=c
end
S[7554]=function(a)
a.panel=g.baseJsonUI:new("UI_activity_singleRecharge")
a:addChild(a.panel)
a.listView_reward=a.panel:getUIByName("ListView_reward")
a.Label_time=a.panel:getUIByName("Label_time")
g.util.addLabelStroke(a.Label_time,ccc3(0,0,0))
local b=a.db.endTime-g.timeManager:getServerTime()
a.Label_time:setText(string.format(lang("activity_3"),g.timeUtil:getDayTimeStringBySecond(b)))
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
a._timeLblAdapter:setLessTime(b)
end
S[7555]=function(a)a.panel_talent:setVisible(true)a.label_max:setVisible(false)a.label_next_level:setText(a.arm.progress_level+1)local b,c=a.arm:getNextUnlock()if b then if b[1]=="gift"then local d=b[2]local e=g.databaseManager.herogiftReader:getRowById(d)local f=string.format(lang"arm_8",e.name,c)a.label_talent:setText(f)else local h=b[2]local i=string.format(lang"arm_9",h/100,c)a.label_talent:setText(i)end else a.label_talent:setText" "end a:updateButtonChange()end
S[7556]=function(a)
for b,c in pairs(a.soulSkillDetail)do
if(c)then
for d,e in ipairs(c.attrMap)do
a:_addAttr(e[1],e[2],a.attrMapBase)
end
for f,g in ipairs(c.progressAttrMap)do
a:_addAttr(g[1],g[2],a.attrMapProgress)
end
for h,i in ipairs(c.awakeAttrMap)do
a:_addAttr(i[1],i[2],a.attrMapAwake)
end
for j,k in ipairs(c.awakeAttrPercentMap)do
a:_addAttr(k[1],k[2],a.attrMapAwakePercent)
end
end
end
end
S[7557]=function(a,b)
if a.itemIcon~=nil then
a._img_icon:removeChild(a.itemIcon)
end
local c
local d
a.itemIcon=ImageView:create()
a.itemIcon:loadTexture(g.resPathConst.PublicSourceIcon.."public_icon_frame5.png")
c=a.itemIcon:getContentSize()
d=100/c.width
a.itemIcon:setScale(d)
a.itemIcon:setPosition(ccp(50,50))
a._img_icon:addChild(a.itemIcon)
local e=ImageView:create()
e:loadTexture(GIFT_IMG[a._data.id])
c=e:getContentSize()
d=88/c.width
e:setScale(d)
a.itemIcon:addChild(e)
end
S[7558]=function(a,b)
if b.data.delete==1 then
a.chatLVA:removeDataAt(1)
end
if b.data.data then
a.chatLVA:addData(b.data.data)
a.chatLVA:jumpToPercent(100)
end
local c=CCArray:create()
local d,e
e=CCScaleTo:create(8/FrameRate,1.2)
c:addObject(e)
e=CCScaleTo:create(4/FrameRate,1)
c:addObject(e)
e=CCDelayTime:create(180/FrameRate)
c:addObject(e)
e=CCScaleTo:create(12/FrameRate,0)
c:addObject(e)
a.chatBgImg:runAction(CCSequence:create(c))
end
S[7559]=function(a,b)if not b or not b.data then return end local c=b.data if c.type==1 then a.dataLen=(a.dataLen or 0)+1 if a.dataLen>2 then a.mainLVA:addData(c,false)a.mainLVA:jumpToPercent(100)else a.mainLVA:addData(c)end elseif c.type==3 then a._isComplete=true a:setOutSideClose(true,true)a.confirmBtn:setTitleText(lang"ui_525")local d=function(b,c)if c==TOUCH_EVENT_ENDED then AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)a:close()end end a.confirmBtn:addTouchEventListener(d)end end
S[7560]=function(a,b)local c=a._item.dbItem.quality a._label_curLevel:setColor(ccc3(g.qualityColourConst.getColourByQualityId(c or 1)))a._label_curLevel:setText(g.qualityColourConst.colorQualityNameTable[c].."+"..a._item.progress_level)if b then a._imagerPoint:setVisible(false)a._label_nextLevel:setVisible(false)else a._label_nextLevel:setColor(ccc3(g.qualityColourConst.getColourByQualityId(c or 1)))a._label_nextLevel:setText(g.qualityColourConst.colorQualityNameTable[c].."+"..(a._item.progress_level+1))a._label_nextLevel=a.panel:getUIByName"Label_next_level"a._label_levelMax=a.panel:getUIByName"Label_levelMax"end end
S[7561]=function(a,b,c,d,e)
local f=a.monsterSp:getParent():convertToWorldSpace(ccp(a.monsterSp:getPosition()))
local g=a.monsterSp:getMonsterSize()
local h={}
h.x1=f.x-g.width/2-d/2
h.x2=f.x+g.width/2+d/2
h.y1=f.y-g.height/2-e/2
h.y2=f.y+g.height/2+e/2
local i=h.x1<b and h.x2>b and h.y1<c and h.y2>c
return i
end
S[7562]=function(a)
a.tabButtonsMenu=TabButtonList:new()
local b={[a.buttonAll]=5,[a.buttonZi]=5,[a.buttonCheng]=5,[a.buttonHong]=5}
a.tabButtonsMenu:setTouchBeginSoundMap(b)
local c={}
c[a.buttonAll]=function()a:onPage(0)end
c[a.buttonZi]=function()a:onPage(1)end
c[a.buttonCheng]=function()a:onPage(2)end
c[a.buttonHong]=function()a:onPage(3)end
a.tabButtonsMenu:setButtons(c)
a.tabButtonsMenu:setDefaultSelect(a.buttonAll)
end
S[7563]=function(a)regNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_FILTER,a.refreshCartFilter,a)regNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_STARTFREIGHT_REFRESH,a.onFreightStartCallback,a)regNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_ROB_SUCCESS,a.onRobEndCallback,a)regNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_REFRESH_DAILY_REMAINNUM,a.refreshRemainNum,a)regNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_NO_ROB_TIME,a.onDeleteCart,a)regNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_SUCCESS,a.openSuccessPanel,a)regNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_REFRESH_MYCART,a.addNewRelativeCartCallback,a)regNotification(g.noteConst.NOTE_GAME_SPEED_CHANGE,a.onGameSpeedChange,a)g.mainData.legionCrossFreightData:bindSetter("_cardDailyReward",a._cardDailyRewardChange,a)g.mainData.legionCrossFreightData:bindSetter("_cardEndTime",a._cardDailyRewardChange,a)end
S[7564]=function(a)
for b=1,(a._dataClass.CART_LEN-1)do
local c=a._dataClass:getPassengerNumByCarriageId(b)
local d=#a._tempInfo.passenger[b]
if d<c then
g.alertManager:showAlerTips(
"functionKey_legionCrossFreight_startLegionFreight_notFull",
lang("translate_3978"),
function()
a._proxy:startFreightRequest(a._type,a._tempInfo.id,function()
end)
a._dataClass._curTempNewCartType=0
a:close()
end,
function()end,
lang("friend_20"),false,true
)
return
end
end
a._proxy:startFreightRequest(a._type,a._tempInfo.id,function()
end)
a._dataClass._curTempNewCartType=0
a:close()
end
S[7565]=function(a)
local b=a._item._washQualityData
a.lockNum=0
a.haveHighQuality=false
for c,d in ipairs(b)do
if d.isOpen and d.att_quality then
if d.att_quality>=MAX_QUALITY and not d.attr_lock then
a.haveHighQuality=true
end
if d.attr_lock then
a.lockNum=a.lockNum+1
end
end
d.item=a._item
end
a:setSuccinctAtt(b)
a:setCost(type(maxLv)=="string",a.lockNum)
a:setSuperAttr()
a._label_color:setText(SoulStoneConst.COLOR_STRING[a:getMaxQualityColor()])
a._label_color:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a:getMaxQualityColor())))
end
S[7566]=function(a,b)a._is_send=false local c=b.data if not(c.type==DecomposeConst.BUTTON_COMPOSE_TREASURE)then return end local d=c.tid local e={}if type(d)=="table"then for f,h in ipairs(d)do table.insert(e,{g.priceTypeConst.ITEM,h,1})end g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)else a:composeEffect(function()table.insert(e,{g.priceTypeConst.ITEM,d,1})g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)end)end a.proxy:clearMap()a:setComposeBtStatus()end
S[7567]=function(a,b)a.isBtnAvailable=true local c=b.level-a.v1 local d=b.item local e={}local f=a.item:getReinforceExp()local g=a.item:getReinforceAdd(f)local h=a.item:getReinforceAdd(f-c)for i,j in ipairs(a.item.dbItem.base_ids)do g[i][2]=g[i][2]-h[i][2]table.insert(e,g[i])end local k=function()a.greatSealPanel:onLevelUp(c,e)end a:playEffect(k,d)a:updateValue(true)end
S[7568]=function(a,b,c)
if b then
if a._rootLayout then Logger.showTrace("这里重复添加了。。。。。。。");return end
a._rootLayout=Layout:create()
a._rootLayout:setSize(g.config.designSize);
a._rootLayout:setBackGroundColorType(LAYOUT_COLOR_SOLID)
a._rootLayout:setBackGroundColor(ccc3(0,0,0))
a._rootLayout:setTouchEnabled(true)
a._rootLayout:setBackGroundColorOpacity(0)
g.util:adapterNodePosition(a._rootLayout,false)
a._rootLayout:addTouchEventListener(function(b,d)
if d==2 then
if c then c()end
a:clearMenuRootLayout()
end
end)
a:addChild(a._rootLayout,-99)
else
a:clearMenuRootLayout()
end
end
S[7569]=function(a)
a.cur_hero_tid,a.next_hero_tid=a:getHeroIdsByPos(a.show_pos)
a.cur_hero_reader=g.databaseManager.heroReader:getInfoById(a.cur_hero_tid)
local b=g.databaseManager.heroReader:getInfoById(a.cur_hero_tid)
local c=nil
if a.next_hero_tid then
c=g.databaseManager.heroReader:getInfoById(a.next_hero_tid)
end
local d=b["init_quality"]
a.cur_color=ccc3(g.qualityColourConst.getColourByQualityId(d))
if c then
local e=c["init_quality"]
a.next_color=ccc3(g.qualityColourConst.getColourByQualityId(e))
end
local f=a._hero_list_name or""
a._tfd_cur_name:setText(f)
a._tfd_cur_name:setColor(a.cur_color)
end
S[7570]=function(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_ARM or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_FRAGMENT then
local b
local c
if a.itemInfo.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_GOLD then
b="jinzhuangTX_tongyong_down"
c=ccp(0,-140)
elseif a.itemInfo.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then
b="anjinzhuangbeiTX_tongyong2"
c=ccp(0,0)
else
return
end
local d={}
d.type=g.modelConst.MT_NORMALEFFECT
d.motion_id=b
d.path="common/"
a.effectTreasureSpriteDown=g.actionDisplayManager:getActionSprite(d)
a:addNode(a.effectTreasureSpriteDown)
a.effectTreasureSpriteDown:setPosition(c)
a.effectTreasureSpriteDown:play()
end
end
S[7571]=function(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_ARM or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_FRAGMENT then
local b
local c
if a.itemInfo.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_GOLD then
b="jinzhuangTX_tongyong_up"
c=ccp(0,-140)
elseif a.itemInfo.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then
b="anjinzhuangbeiTX_tongyong1"
c=ccp(0,0)
else
return
end
local d={}
d.type=g.modelConst.MT_NORMALEFFECT
d.motion_id=b
d.path="common/"
a.effectTreasureSpriteUp=g.actionDisplayManager:getActionSprite(d)
a:addNode(a.effectTreasureSpriteUp)
a.effectTreasureSpriteUp:setPosition(c)
a.effectTreasureSpriteUp:play()
end
end
S[7572]=function(a)
if a:getQualityState()==1 then
elseif a:getQualityState()==2 then
local b=a.dbItem.before_red
if b then
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],b,a)
a:resetDataByTid(b)
end
elseif a:getQualityState()==3 then
local c=a.dbItem.before_gold
local d=g.itemFactory:getRecord(c)["before_red"]
if d then
c=d
end
g.mainData.bagData:rebornTempNumChange(a.dbItem["id"],c,a)
a:resetDataByTid(c)
end
a:setRedRankAndLevel(0,0)
a:setGoldRankAndLevel(0,0)
a:_init()
a:_calculateAttr()
end
S[7573]=function(a)local b,c,d=g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality)a.labelName1:setColor(ccc3(b,c,d))a.labelName2:setColor(ccc3(b,c,d))a.labelName1:setText(a.arm.dbItem.name)a.labelName2:setText(a.arm.dbItem.name)if a.gift_id then local e=g.databaseManager.herogiftReader:getRowById(a.gift_id)a.label_stargift:setText(string.format("[%s]%s",e.name,e.des))end if ArmConst.isArm(a.arm.type)then a:updateValueArm()else a:updateValueDefault()end end
S[7574]=function(a)
local b={}
b["Image_head1"]=function()a.index=1 a:update()end
b["Image_head2"]=function()a.index=2 a:update()end
b["Image_head3"]=function()a.index=3 a:update()end
b["Image_head4"]=function()a.index=4 a:update()end
b["Button_left"]=function()a.index=INDEXES[(a.index-2)%#INDEXES+1]a:update()end
b["Button_right"]=function()a.index=INDEXES[a.index%#INDEXES+1]a:update()end
return b
end
S[7575]=function(a,b)
if not a._sub_panel_data then
a._sub_panel_data={}
end
local c=a._panel_data[a._type]["class_name"]
local d=a._sub_panel_data[c]
if d and not tolua.isnull(d)then
d._panel:setVisible(false)
end
a._type=b
local e=a._panel_data[b]["class_name"]
local f=a._sub_panel_data[e]
if not f then
f=e:new()
f.SwapMainPanel=a
a._layer:addChild(f._panel)
a._sub_panel_data[e]=f
end
f:setType(a._type)
f._panel:setVisible(true)
a:updateBaseLayer()
a:updateResourceUI()
end
S[7576]=function(a,b)
local c={}
local d=0
local e=b[1]
local f=g.itemFactory:getRecord(e.to_evolve_tid)
local h=f.upgrade_cost_item
local i=f.upgrade_cost_item_num
local j=f.upgrade_cost_coin
for k,l in ipairs(h[1])do
if c[l]==nil then
c[l]=i[1][k]
else
c[l]=c[l]+i[1][k]
end
end
d=d+j
local m={}
m[f["id"]]=1
local n=a:itemComposeTable(m,c,d)
return n,d,c,e["to_evolve_tid"]
end
S[7577]=function(a,b,c)
local d={}
local e={}
e.text=g.databaseManager.affixReader:getRowById(b)["display_name"]..":"
e.color=ccc3(0xff,0xc8,0x5c)
table.insert(d,e)
local f={}
f.text=string.format("  +%s",g.databaseManager.affixReader:getShowValue(b,c))
f.color=ccc3(0xff,0xff8,0xd0)
table.insert(d,f)
local h={["type"]=2,["fontSize"]=22}
local i=g.richTextUtil:createRichTextFromTable(d,nil,h)
i:setAnchorPoint(ccp(0,0))
return i
end
S[7578]=function(a,...)
super.ctor(a,...)
a.id=nil
a.name=nil
a.chapterName=nil
a.description=nil
a.icon=nil
a.background_pic=nil
a.background_music=nil
a.background_EffectSound=nil
a.level_limit=nil
a.copyIds=nil
a.rewards=nil
a.scores=nil
a.copyType=nil
a.nextChapterId=nil
a.preChapterId=nil
a.copyIdsIndex=nil
a.openChapters=nil
a.requireChapters=nil
a.isShow=nil
a.firstDialogId=nil
a.openFuncNamePic=nil
a.fightEndFragmentMotionInfo=nil
a.dropItems=nil
a.hasTransferEffect=nil
a.transferEffects=nil
a.transferDialogId=nil
a.beforeTransferEffects=nil
end
S[7579]=function(a)
g.assetManager:loadRes(LINE_ARMATURE_1)
g.assetManager:loadRes(LINE_ARMATURE_2)
g.assetManager:loadRes(LINE_ARMATURE_3)
g.assetManager:loadRes(LINE_ARMATURE_4)
g.assetManager:loadRes(LINE_ARMATURE_5)
g.assetManager:loadRes(CHAPTER_ARMATURE_1)
g.assetManager:loadRes(CHAPTER_ARMATURE_2)
g.assetManager:loadRes(CHAPTER_ARMATURE_3)
g.assetManager:loadRes(CHAPTER_ARMATURE_4)
g.assetManager:loadRes(CHAPTER_ARMATURE_5)
g.assetManager:loadRes(CHAPTER_ARMATURE_6)
g.assetManager:loadRes(CHAPTER_ARMATURE_7)
g.assetManager:loadRes(COPY_SWORD_ARMATURE_URL)
g.assetManager:loadRes(string.format("%s%s",CHAPTER_TX_PATH,CHAPTER_FRESHER_REWARD_UP_TX))
g.assetManager:loadRes(string.format("%s%s",CHAPTER_TX_PATH,CHAPTER_FRESHER_REWARD_DOWN_TX))
g.assetManager:loadRes(POINT_ARMATURE)
end
S[7580]=function(a)
g.assetManager:removeRes(LINE_ARMATURE_1)
g.assetManager:removeRes(LINE_ARMATURE_2)
g.assetManager:removeRes(LINE_ARMATURE_3)
g.assetManager:removeRes(LINE_ARMATURE_4)
g.assetManager:removeRes(LINE_ARMATURE_5)
g.assetManager:removeRes(CHAPTER_ARMATURE_1)
g.assetManager:removeRes(CHAPTER_ARMATURE_2)
g.assetManager:removeRes(CHAPTER_ARMATURE_3)
g.assetManager:removeRes(CHAPTER_ARMATURE_4)
g.assetManager:removeRes(CHAPTER_ARMATURE_5)
g.assetManager:removeRes(CHAPTER_ARMATURE_6)
g.assetManager:removeRes(CHAPTER_ARMATURE_7)
g.assetManager:removeRes(COPY_SWORD_ARMATURE_URL)
g.assetManager:removeRes(string.format("%s%s",CHAPTER_TX_PATH,CHAPTER_FRESHER_REWARD_UP_TX))
g.assetManager:removeRes(string.format("%s%s",CHAPTER_TX_PATH,CHAPTER_FRESHER_REWARD_DOWN_TX))
g.assetManager:removeRes(POINT_ARMATURE)
end
S[7581]=function(a)
super.playEffect(a)
if a.haveGift then
if a.isSkill then
UIEffectUtil:playArmature("jinengjiesuoTX","jinengjiesuoTX_dongtai",ccp(167,90),241,a.panel_gift)
local b=function()
a:playSkillAction()
AudioEngine.playEffectByID(23)
end
UIEffectUtil:delayDoCallback(a.panel,241,b)
else
local c=function()
UIEffectUtil:playArmature("tianfujiesuoTX","tianfujiesuoTX_changtai",ccp(167,90),0,a.panel_gift)
end
local d=function()
if(a.haveGift)then
AudioEngine.playEffectByID(411)
end
end
UIEffectUtil:playArmatureOnce("tianfujiesuoTX","tianfujiesuoTX_dongtai",ccp(167,90),241,a.panel_gift,nil,c,d)
end
end
end
S[7582]=function(a)
if a.item_icon1~=nil then
a.item_icon1:removeFromParentAndCleanup(true)
a.item_icon1=nil
end
if a.item_icon2~=nil then
a.item_icon2:removeFromParentAndCleanup(true)
a.item_icon2=nil
end
if a.armBg1~=nil then
a.armBg1:removeFromParentAndCleanup(true)
a.armBg1=nil
end
if a.armBg2~=nil then
a.armBg2:removeFromParentAndCleanup(true)
a.armBg2=nil
end
if a.red_gold_effect_bg1 then
a.red_gold_effect_bg1:removeFromParentAndCleanup(true)
a.red_gold_effect_bg1=nil
end
if a.red_gold_effect_bg2 then
a.red_gold_effect_bg2:removeFromParentAndCleanup(true)
a.red_gold_effect_bg2=nil
end
a:removeNote()
a.panel:removeFromParentAndCleanup(true)
a.proxy=nil
super.dispose(a)
end
S[7583]=function(a)
if a["godAnimal"]then
a.godAnimalData={}
for b,c in pairs(a["godAnimal"])do
a.godAnimalData[b]=g.itemFactory:creatItem(c)
a.godAnimalData[b].isNew=false
a["protection_unionMap"][a.godAnimalData[b]:getPrototypeTid()]=true
a.godAnimalData[b]:bindFormation(true)
a.godAnimalData[b]:unbindFormation()
a.godAnimalData[b]:bindFormation()
a.godAnimalData[b]:setIndex(b)
end
for d,e in pairs(a["godAnimal"])do
a.godAnimalData[d]:unionInfoInitState()
a.godAnimalData[d]:_calculateUnionAttr()
end
end
end
S[7584]=function(a)local b=a._isMax or false local c=a.panel:getUIByName"Image_bg2"if b then c:setVisible(false)a._button_yanghun:setVisible(false)else c:setVisible(true)a._button_yanghun:setVisible(true)end a.panel:getUIByName"Label_levelMax":setVisible(b)if b then a._itemListView:resetData{}else a.costItem={}for d,e in ipairs(a._nextGiftData.soulgift_costid)do if a._nextGiftData.soulgift_costnum[d]>0 then a.costItem[d]={id=e,num=a._nextGiftData.soulgift_costnum[d],item=a._item}end end a._itemListView:resetData(a.costItem)end end
S[7585]=function(a)
local b=g.mainData.userdata.utid
local c=g.mainData.herosData:getMajorHeroInfo():getQuality()
local d=g.mainData.userdata.dress_id
local e=g.mainData.userdata:getHeadFrameId()
a._tempWidgetTable[1]=a:createHeadIcon(100,b,c,d,e)
a.panel_headIcon:addChild(a._tempWidgetTable[1])
a._tempWidgetTable[1]:setPosition(ccp(50,50))
a.lb_legionName:setText(a._dataClass._legionName[1])
a.lb_myName:setText(g.mainData.userdata.uname)
a.lb_myScore:setText(g.util.dealNumToWanStr(a._dataClass._myScore))
end
S[7586]=function(a)local b={}for c,d in pairs(a._arm.attrMap)do if d and"table"==type(d)then local e={}e.att_name=d[1]e.att_num=g.databaseManager.affixReader:getShowValue(d[1],d[2])local f=d[3]if f then local h=f-d[2]if a._add_level and a._add_level>0 then h=a._add_level*h end e.add_value=g.databaseManager.affixReader:getShowValue(d[1],h)end table.insert(b,e)end end if a._list_adapter then a._list_adapter:resetData(b)end end
S[7587]=function(a,b)
local function c()
if a._centerStarArmature2 then a._centerStarArmature2:setVisible(false)end
a._centerStarImg:stopAllActions()
a._centerStarImg:setPositionY(a._centerStarOriPosY)
local c=a._centerStarImg:convertToWorldSpace(ccp(0,0))
local d=0
local function e()
d=d-1
if d==0 then
a:_playLightenCenterStarBoomMotion(b)
end
end
local f=#a._selectedDto.astrolabeIds-1
local g,h=1,f
AudioEngine.playEffectByID(438)
for i=g,h do
d=d+1
local j=a._astrolabeListItemAdapter:getCellByIndex(i)
j:playLightCenterStarMotion(c,e,a._layout)
end
end
c()
end
S[7588]=function(a,b,c)
if b then
if a._rootLayout then Logger.showTrace("这里重复添加了。。。。。。。");return end
a._rootLayout=Layout:create()
a._rootLayout:setSize(g.config.designSize);
a._rootLayout:setBackGroundColorType(LAYOUT_COLOR_SOLID)
a._rootLayout:setBackGroundColor(ccc3(0,0,0))
a._rootLayout:setTouchEnabled(true)
a._rootLayout:setBackGroundColorOpacity(0)
g.util:adapterNodePosition(a._rootLayout,false)
a._rootLayout:addTouchEventListener(function(b,d)
if d==2 then
if c then c()end
a:clearMenuRootLayout()
end
end)
a.panel_return:addChild(a._rootLayout,-1)
else
a:clearMenuRootLayout()
end
end
S[7589]=function(a,b,c)
local d=1
local e=CCLabelTTF:create("","",22)
e:setColor(ccc3(0xce,0xba,0xad))
e:ignoreAnchorPointForPosition(false)
e:setAnchorPoint(ccp(0,0))
e:setPositionX(0)
e:setHorizontalAlignment(kCCTextAlignmentLeft)
e:setVerticalAlignment(kCCTextAlignmentCenter)
if c%2==0 then
e:setString("  |  "..b.des..lang("translate_3691")..b.maxValue)
else
e:setString(b.des..lang("translate_3691")..b.maxValue)
end
local f=Layout:create()
f:setSize(CCSizeMake(200,30))
f.num=d
f:addNode(e)
return f
end
S[7590]=function(a,b,c,d)local e=a._main_layer:getContainer():getScale()local f=g.config.designSize local h=ccp(f.width/2-b*e,f.height/2-c*e)if d then local i=a._main_layer:minContainerOffset()local j=a._main_layer:maxContainerOffset()h.x=math.max(i.x,math.min(j.x,h.x))h.y=math.max(i.y,math.min(j.y,h.y))a._main_layer:setContentOffsetInDuration(h,.3)else a._main_layer:setContentOffset(h)end end
S[7591]=function(a,b,c,d)
local e=heroTitleData.titleData[c]
local f,h=AttrCalculateUtil:getTotalFc()
e.time=g.timeManager:getServerTime()
g.attrUtil:addAttrs(heroTitleData.attrMap,e.titleSData.open_attr)
if d then
d()
end
local i,j=AttrCalculateUtil:getTotalFc()
heroTitleData.redPoints[e.titleSData.type]:refreshState()
sendNotification(g.noteConst.PLAYER_TITLE_REDP_CHG)
sendNotification(g.noteConst.PLAYER_TITLE_ACTIVATE_ATTR_CHG)
local k=AttrCalculateUtil:getAttrMapDis(h,j,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=k,["gap"]=-50})
FormationTipUtil:showFcTip()
end
S[7592]=function(a,b,c,d,e)
if b==nil then return end
local f=a.tb[c]
if f==nil then
Logger.showFatal("找不到对应的tip类型")
end
local h=function(b,c)
if c==TOUCH_EVENT_BEGAN then
a:hide()
a.touchObj=b
if d and type(d)=="function"then d=d()end
a.tip=f:new(d,b)
g.layerManager.tipsLayer:addChild(a.tip)
if e then
AudioEngine.playEffectByID(e)
end
elseif c==TOUCH_EVENT_ENDED or c==TOUCH_EVENT_CANCELED then
if a.touchObj==b then
a:hide()
end
end
end
b:setTouchEnabled(true)
b:addTouchEventListener(h)
end
S[7593]=function(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_unionItem")
a:addChild(a.panel)
a.label_name=a.panel:getUIByName("Label_name")
a.label_des=a.panel:getUIByName("Label_attr")
a.listview=a.panel:getUIByName("ListView_show")
a.image_bg=a.panel:getUIByName("Image_bg")
a.image_bg_light=a.panel:getUIByName("Image_bg_light")
a.image_flag=a.panel:getUIByName("Image_flag")
a.image_flag_light=a.panel:getUIByName("Image_flag_light")
a.panel_attr=a.panel:getUIByName("Panel_attr")
for b=1,4 do
a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)
end
a:showPanelAttr(false)
end
S[7594]=function(a)
if(a.id==g.mainData.userdata.dress_id and a.id==g.mainData.userdata.attr_dress_id)then
a.image_shape:setVisible(true)
a.image_attr:setVisible(true)
a.image_attr:setPositionX(61)
elseif(a.id==g.mainData.userdata.dress_id)then
a.image_shape:setVisible(true)
a.image_attr:setVisible(false)
a.image_attr:setPositionX(61)
elseif(a.id==g.mainData.userdata.attr_dress_id)then
a.image_shape:setVisible(false)
a.image_attr:setVisible(true)
a.image_attr:setPositionX(91)
else
a.image_shape:setVisible(false)
a.image_attr:setVisible(false)
end
end
S[7595]=function(a)
local b=a.data
local c=g.databaseManager.heroReader:getRowById(b.utid)
local d=1
if(b.dress_id>0)then
local e=g.databaseManager.fashionReader:getRowById(b.dress_id)
d=e["lihui_id"][c.sex]
else
d=c["lh_id"]
end
if tonumber(c.lihui_background)==1 then
a.playerLihui=g.spineSpriteManager:getLihuiSprite(d)
else
a.playerLihui=g.spineSpriteManager:getLihuiSpineSprite(d)
end
a.heroPnl:addChild(a.playerLihui)
local f=c.lihui_offset
a.playerLihui:setPosition(ccp(f[1],f[2]))
a.playerLihui:setScale(0.6)
end
S[7596]=function(a)
local b=g.baseJsonUI:new("UI_heroFormation_armChooseItem")
b:addEvent(a:createEventTable())
b:addTouchBeginSoundMap(a:createTabSound())
a:addChild(b)
a.itemName=b:getUIByName("Label_name")
a.label_level=b:getUIByName("Label_level")
a.label_progress=b:getUIByName("Label_progress")
a.label_hero=b:getUIByName("Label_hero")
a.image_frame=b:getUIByName("Image_frame")
a.image_bg=b:getUIByName("Image_bg")
a.label_des=b:getUIByName("Label_union")
a.button_equip=b:getUIByName("Button_equip")
a.button_equip:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
b:getUIByName("Image_frame"):setTouchEnabled(true)
end
S[7597]=function(a)
local b=string.format("%sbg/public_bg_inputBg.png",g.resPathConst.PublicSource)
a.inputBox=EditBox:new(CCSizeMake(400,40),nil,true)
a.inputBox:setPosition(ccp(0,0))
a.inputBox:setAnchorPoint(ccp(0.5,0.5))
a.inputBox:setPlaceHolder(lang("translate_2338"))
a.inputBox:setText("")
a.inputBox:setFont("FZY4JW--GB1-0.ttf",24)
a.inputBox:setFontColor(ccc3(0xff,0xc8,0x5c))
a.inputBox:setMaxLength(16)
a.inputBox:setInputMode(kEditBoxInputModeSingleLine)
a.inputBox:setReturnType(kKeyboardReturnTypeSend)
a.inputBox:setTouchPriority(-99)
a.inputBg:addNode(a.inputBox)
end
S[7598]=function(a)
local b={}
b["Button_exit"]=function()a:close()end
b["Button_equip_looks"]=function()a:onButtonEquipLooks()end
b["Button_equip_attr"]=function()a:onButtonEquipAttr()end
b["Button_strength"]=function()a:onButtonStrength()end
b["Button_reborn"]=function()a:onButtonReborn()end
b["Button_huoqu"]=function()a:onButtonHuoqu()end
b["Button_qiehuan"]=function()a:onButtonQiehuan()end
b["Button_book"]=function()a:onButtonCard()end
b["Panel_touch"]=function()a:onPanelTouch()end
b["Button_bright_book"]=function()a:onBrightBook()end
return b
end
S[7599]=function(a,b)
a.data=b
a.curType=b.type or 0
a.Image_pro_other:setVisible(a.curType~=5)
a.ProgressBar_other:setVisible(a.curType~=5)
if a["resetUItype"..a.curType]then
a:setVisible(true)
a["resetUItype"..a.curType](a)
a.Image_other_xinxi:loadTexture(string.format("%s%s%s.png",g.resPathConst.UiSource,"clanContend/",a.iconPath[a.curType][1]))
a.Button_other:loadTextures(string.format("%s%s%s.png",g.resPathConst.UiSource,"clanContend/",a.iconPath[a.curType][2]),"","",UI_TEX_TYPE_LOCAL)
else
a:setVisible(false)
end
end
S[7600]=function(a,b)
local c=b.sData.mission_reward
local d=Layout:create()
a:addChild(d)
d:setPosition(ccp(20,30))
a.itemLayer=d
local e=0
local f=0
for h,i in ipairs(c)do
f=f+1
local j=a:getRewardIcon(i)
d:addChild(j)
local k=f*125
j:setPosition(ccp(k,0))
end
f=f+1
local l=a:getRewardIcon({g.priceTypeConst.TK_CEREMONY_EXP,0,b.sData.mission_exp})
d:addChild(l)
local m=f*125
l:setPosition(ccp(m,0))
end
S[7601]=function(a)
a.Label_other_left:setText(lang("translate_3655"))
local b=g.databaseManager.clanContendReader:getRowById(1)
local c=g.timeManager:getServerTime()
a.totalTime=b.attackBuild_time
a.curTime=a.data.BeginTime+a.totalTime-c
if a.curTime>a.totalTime then
a.curTime=a.totalTime
end
a:addTime(a.curTime)
a.ProgressBar_other:setPercent(a.curTime/a.totalTime*100)
a.clickFun=function()
local b=a.proxy:getMapStartPos()
sendNotification(g.superMapConst.CC_SET_LOCALIZATION,{coor=b})
end
local d=ccc3(0xff,0xc8,0x5c)
a.Label_other_left:setColor(d)
end
S[7602]=function(a)a.panel=g.baseJsonUI:new"UI_godarm_grow"a:addWidget(a.panel)a.pl_btn=a.panel:getUIByName"Panel_bottom"a.pl_btn:setZOrder(95)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())if a.queue==nil then a.panel:getUIByName"Button_change1":setVisible(false)a.panel:getUIByName"Button_change2":setVisible(false)end a.img_red1=a.panel:getUIByName"Image_redpoint1"a.img_red2=a.panel:getUIByName"Image_redpoint2"a.img_red3=a.panel:getUIByName"Image_redpoint3"if a.item:getSoundId()~=nil then a.sound_id_arm=AudioEngine.playEffectByID(a.item:getSoundId())end end
S[7603]=function(a)
a:clearDragSlot()
a:removeSlot()
a.slotTab={}
for b=1,6 do
a.slotTab[b]=GreatSealSlotItem:new()
a.slotTab[b]:setIndex(b)
a.slotTab[b]:setData()
a.slotTab[b]:setRefreshFun(function(b)a:refreshPagePanel(b)end)
a["panel_slot"..b]:addChild(a.slotTab[b])
a:_addSlotEventFunc(a.slotTab[b])
a.dragSlot[b]=a:creatDragSlot(a.slotTab[b],b)
end
local c=a:creatDragSlot(a.panel_bag,99999)
table.insert(a.dragSlot,c)
end
S[7604]=function(a)
local b={}
for c,d in ipairs(a:getArm())do
if d.reinforce_level>1 and d.dbItem.quality>g.itemQualityConst.ITEN_QUALITY_GREEN then
table.insert(b,d)
elseif d.star_level_index>0 then
table.insert(b,d)
elseif d.to_red_tid then
table.insert(b,d)
elseif d.to_evolve_tid then
table.insert(b,d)
elseif d["dbItem"]["progress_exp_id"]then
local e,f=d:getProgressExp()
if(e>0 or f>0)and d.dbItem.quality>g.itemQualityConst.ITEN_QUALITY_GREEN then
table.insert(b,d)
end
end
end
a:sortArmItemHeighten(b)
return b
end
S[7605]=function(a)
local b={}
local c=a._proxy:getAllDataList()
for d,e in pairs(c)do
table.insert(b,e)
end
table.sort(b,function(a,b)
if a.dbItem.quality<b.dbItem.quality then return true end
if a.dbItem.quality>b.dbItem.quality then return false end
if a.progress_level<b.progress_level then return true end
if a.progress_level>b.progress_level then return false end
if a.reinforce_level<b.reinforce_level then return true end
if a.reinforce_level>b.reinforce_level then return false end
return a.dbItem.id<b.dbItem.id
end)
a._listView:resetData(b)
end
S[7606]=function(a,b)
a.record=b
a.type=b.type
if a.type==1 then
local c=g.databaseManager.monsterReader:getRowById(b.monster)
a:addMonster(c["prototype_id"])
a:setMonsterState()
else
a:addHero()
local d=a.proxy:checkHeroIsOpenByPreId(a.record["pre_id"])
a:setGray(d)
a.Panel_fire:setVisible(d)
if d then
a.heroSprite:playArmature(g.fightConst.STAND_)
else
a.heroSprite:stop()
end
end
a.Panel_player:setScaleX(a.record["main_scale"][1])
a.Panel_player:setScaleY(a.record["main_scale"][2])
a:setHp()
end
S[7607]=function(a,b)
if a._tempNewCartInfo[b]==nil then
a._tempNewCartInfo[b]=LegionCrossFreightCartInfo:new()
local c={}
c.name=g.mainData.userdata.uname
c.server_id=g.mainData.userdata.server_id
c.level=g.mainData.userdata.level
c.utid=g.mainData.userdata.utid
c.quality=g.mainData.herosData:getMajorHeroInfo():getQuality()
c.dress_id=g.mainData.userdata.dress_id
c.avatar=g.mainData.userdata:getHeadFrameId()
a._tempNewCartInfo[b].leader=c
else
a:dataTip("已存在 前端新镖车暂存数据对象，类型："..b,a._tempNewCartInfo[b])
end
return a._tempNewCartInfo[b]
end
S[7608]=function(a,b)
if a.taskDB[b]then
return
end
a.taskDB[b]={}
local c=a:getDbData()
local d={"giftID%d","reward%d"}
local e={c.task_activity,c.accumulates}
for f,g in ipairs(e[b])do
local h={}
if b==2 then
h.num=g
h.day=0
else
h.num=g[2]
h.day=g[1]
end
h.id=f
h.kind=b
h.reward=c[string.format(d[b],f)]
a.taskDB[b][#a.taskDB[b]+1]=h
end
end
S[7609]=function(a,b,c)
a._tb=b
local d=a.proxy:getChapterIds()
local e=1
local f={}
local g=#d
for h,i in ipairs(d)do
local j=ListViewUnfixedWidthDto:new()
j:setData({id=i.id,isLast=(h==g)})
f[h]=j
if a.proxy:checkChapterCanAttack(i.id)then
e=h
end
end
a._listView:resetData(f)
a._listView_bg:resetData(f)
a._listView_line:resetData(f)
if c~=true then
a._listView:selectedIndex(e)
a._listView_bg:selectedIndex(e)
a._listView_line:selectedIndex(e)
end
end
S[7610]=function(a,b,c)
super.setData(a,b,c)
local d=b.rank[1]
if d>3 then
Logger.showTrace(string.format("\t\t（%s）",d))
a._rankWidgetTab[4]:setText(string.format("%d - %d",b.rank[1],b.rank[2]))
a._proxy.autoSetFontSize(a._rankWidgetTab[4],27,true)
d=4
end
for e=1,#a._rankWidgetTab do
a._rankWidgetTab[e]:setVisible(e==d)
end
a.lb_rankGoal:setText(b.rankDesc or lang("translate_3859"))
local f=b.reward or{}
a._listView:resetData(f)
end
S[7611]=function(a)
a.panel=g.baseJsonUI:new("UI_Tips_full")
a.lb_content=a.panel:getUIByName("Label_content1")
a.bt_open=a.panel:getUIByName("Button_sort")
a.lb_confirm=a.panel:getUIByName("Button_confirm")
a:addWidget(a.panel)
a:setOutSideClose(true)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.lb_content:setText(string.format(lang("zyl_bag_24"),BagConsts.BAGNAME[a._id]))
a.lb_confirm:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.bt_open:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
end
S[7612]=function(a)
a.panel=g.baseJsonUI:new("UI_activity_rechargeCell")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_des1=a.panel:getUIByName("Label_des1")
a.Label_des2=a.panel:getUIByName("Label_des2")
a.Label_schedule=a.panel:getUIByName("Label_schedule")
a.ListView_reward=a.panel:getUIByName("ListView_reward")
a.Button_recieve=a.panel:getUIByName("Button_get")
a.Button_recharge=a.panel:getUIByName("Button_recharge")
a.img_discount=a.panel:getUIByName("Image_discountBg")
a.lb_discount=a.panel:getUIByName("Label_discount")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
end
S[7613]=function(a)
a.panel=g.baseJsonUI:new("UI_godanimal_gold_skillItem")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.defaultHeight=a.panel:getSize().height
a.label_name=a.panel:getUIByName("Label_name")
a.label_name2=a.panel:getUIByName("Label_name2")
a.label_des=a.panel:getUIByName("Label_des")
a.panel_attr=a.panel:getUIByName("Panel_attr")
a.image_skill=a.panel:getUIByName("Image_skill")
for b=1,4 do
a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)
a["label_attr"..b]:setText(" ")
end
a.label_name2:setText("")
end
S[7614]=function(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_Guide_Cell")
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_title=a.panel:getUIByName("Label_title")
a.lb_copyName=a.panel:getUIByName("Label_battleName")
a.img_lock=a.panel:getUIByName("Image_lock")
a.img_go=a.panel:getUIByName("Image_go")
a:addChild(a.panel)
if g.guideManager:getCurStepName()=="HeroUnionPanel"then
a.panel:setTouchEnabled(false)
else
a.panel:setTouchEnabled(true)
end
a:setSize(a.panel:getSize())
a.panel:addTouchEventListener(function(b,c)a:selected(b,c)end)
end
S[7615]=function(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_explore_eliteItem")
a.img_choose=a.panel:getUIByName("Image_choose")
a.lb_name=a.panel:getUIByName("Label_name")
a.img_icon=a.panel:getUIByName("Image_frame")
a.img_lock=a.panel:getUIByName("Image_lock")
a.lb_lock=a.panel:getUIByName("Label_lock")
g.util.addLabelStroke(a.lb_lock,ccc3(0,0,0))
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.img_choose:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[7616]=function(a)
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_99,false)then
return false
end
if a.dirty then
a:refreshUnionData()
end
local b=false
local c=g.mainData.userdata.union_open_num
if#a.unionDatas~=c then
return false
elseif a.unlockLevel>=g.databaseManager.heroUnionEncourageReader.maxId then
return false
elseif a.heroUnlockLevel>a.unlockLevel then
b=true
else
return false
end
local d=g.databaseManager.heroUnionEncourageReader:getRowById(a.trueUnlockLevel+1).consume
if g.mainData.userdata.gold<d[1][3]or g.mainData.bagData:getNumByTempId(10010)<d[2][3]then
b=false
end
return b
end
S[7617]=function(a,b)
super.playArmature(a,b)
if(not IS_SERVER)then
if a.body_effect_list and#a.body_effect_list>0 then
for c,d in ipairs(a.body_effect_list)do
if(not tolua.isnull(d))then
if g.fightConst.STAND_==b then
d:setVisible(true)
d:play()
else
d:setVisible(false)
end
end
end
end
if a.motion_effect_list and#a.motion_effect_list>0 then
for e,f in ipairs(a.motion_effect_list)do
if(not tolua.isnull(f))then
if g.fightConst.STAND_==b then
f:setVisible(true)
f:play()
else
f:setVisible(false)
end
end
end
end
end
end
S[7618]=function(a,b)
if(a["dbItem"]["quality"]>b["dbItem"]["quality"])then
return true
elseif(a["dbItem"]["quality"]<b["dbItem"]["quality"])then
return false
elseif(a["progress_level"]>b["progress_level"])then
return true
elseif(a["progress_level"]<b["progress_level"])then
return false
elseif(a["reinforce_level"]>b["reinforce_level"])then
return true
elseif(a["reinforce_level"]<b["reinforce_level"])then
return false
elseif(a["dbItem"]["id"]<b["dbItem"]["id"])then
return true
elseif(a["dbItem"]["id"]>b["dbItem"]["id"])then
return false
end
return false
end
S[7619]=function(a,b,c)
super.setData(a,b,c)
a._data=b
a.lb_name:setText(b.dbItem.name)
a._type=b.tempItemType
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a.lb_level:setText(string.format("LV.%s",b.reinforce_level))
a.lb_breakLevel:setVisible(false)
local d=a._data:getHeroInfo()
if d then
a.lb_owner:setVisible(true)
a.lb_owner:setText(string.format(lang("bag_equip"),d:getName()))
else
a.lb_owner:setVisible(false)
end
a:addAttrPanel()
a:addItemIcon(b)
end
S[7620]=function(a,b,c,...)
a:initLayout(b)
local d=c:convertToWorldSpace(ccp(0,0))
local e=c:getAnchorPoint()
local f=c:getSize()
local h=g.config.visibleSize
local i=h.width-(d.x+a._ui:getSize().width)
if i>0 then i=0 end
local j=d.x+i
if j<0 then j=0 end
local k=d.y+f.height
if k+a._ui:getSize().height>h.height then
k=d.y-a._ui:getSize().height
end
a:setPosition(j,k)
end
S[7621]=function(a)
a.panel_no=a.panel:getUIByName("Panel_no")
a.panel_no:setVisible(false)
local b=a.panel:getUIByName("ListView_show")
a.showLV=b
b:setDirection(1)
b:setTouchEnabled(true)
b:setBounceEnabled(true)
a.showLVA=ListViewWithBaseCellAdapter:new()
a.showLVA:regUI(b,ShopQuickResultCell,120,5,6,90,5)
a.listView_price=a.panel:getUIByName("ListView_price")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.bt_confirm=a.panel:getUIByName("Button_confirm")
a.bt_confirm:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
end
S[7622]=function(a,b)
if a.cur_hero_tid then
a:clearArmature()
local c=g.databaseManager.heroReader:getInfoById(a.cur_hero_tid)
a._hero_motion_id=c["motion_id"]
if c["lh_id"]~=nil then
local d=g.databaseManager.redHeroOffsetReader
local e=d:getRowById(a.cur_hero_tid)
local f=e.spine_offset_id
local h=e.raffle_location
local i=string.split(h,",")
local j=e.lh_percent/100
a._hero_armature=g.spineSpriteManager:getLihuiOffsetSprite(f)
a._hero_armature:setPosition(ccp(i[1],i[2]))
a._hero_armature:setScale(j)
a._loc_hero:addChild(a._hero_armature)
else
end
a.armature_x=0
end
end
S[7623]=function(a,b)
if b==nil then return end
local c=#b
local d=#b*_labelHeight+_titleHeight
local e=0
for f=c,1,-1 do
e=e+1
local g=b[f][1]
local h=b[f][2]
local i=a:createLabel(g,h)
i:setPosition(ccp(0,_labelHeight*(e-1)))
a:addChild(i)
end
a.panel:setSize(CCSizeMake(a.panel:getSize().width,d))
a:setSize(CCSizeMake(a.panel:getSize().width,d))
a.panel_title:setPositionY(_labelHeight*#b+43)
end
S[7624]=function(a,b)
if(b==nil)then
return false
end
if(ArmConst.isAwake(b["type"]))then
return ArmProxy:ins():checkAwakeArmUpgradeRequest(b)
elseif(ArmConst.isTreasure(b["type"]))then
return ArmProxy:ins():checkTreasureAdvanceRequest(b,false,true)
elseif(ArmConst.isArm(b["type"]))then
return false
elseif(ArmConst.isPet(b["type"]))then
return PetProxy:ins():isPetCanProgress(b)
elseif(ArmConst.isGodArm(b["type"]))then
return GodArmProxy:ins():redPointWash(b)or GodArmProxy:ins():redPointUpgrade(b)or GodArmProxy:ins():redPointToRedGold(b)
end
end
S[7625]=function(a,b,c)
if type(c)~="function"or type(a)~="table"then
return a
end
if b==nil then
b=function(a,b,c)
for d,e in ipairs(c)do
if e==b then return d end
end
end
end
local d={}
for e,f in ipairs(a)do
local g=b(e,f,d)
if g then
c(f,d,g)
else
if type(f)=="table"then
local h={}
for i,j in pairs(f)do
h[i]=j
end
d[#d+1]=h
else
d[#d+1]=f
end
end
end
return d
end
S[7626]=function(a)
a._curState=1
a._button_moreup:setVisible(false)
local b=CCArray:create()
for c=1,10 do
local d=CCCallFunc:create(function()
local b=a._panel_cut:getSize()
a._panel_cut:setSize(CCSize(b.width,b.height-47))
a._panel_cut:setPositionY(a._panel_cut:getPositionY()+47)
end)
b:addObject(d)
b:addObject(CCDelayTime:create(2/60))
end
local e=CCCallFunc:create(function()
a._button_moredown:setVisible(true)
end)
b:addObject(e)
a._panel_cut:runAction(CCSequence:create(b))
a._listView_morecontent:jumpToTop()
end
S[7627]=function(a)
if a.proxy:getInfo().isEnrolled==false then
g.alertSuspend:showAlert(lang("translate_3291"))
return
end
local b=g.mainData.firstRideData:getCurPeriod()
if b<g.firstRideConst.ROUND_ENUM.first_ride_period_fight and
(a.proxy:getInfo().isEnrolled==true and a.proxy:getInfo().squadId==0)then
g.alertSuspend:showAlert(lang("translate_3274"))
return
end
local c=g.mainData.firstRideData.info.my_final
if b>=g.firstRideConst.ROUND_ENUM.first_ride_period_cheer and not c and a.proxy:getInfo().squadId==0 then
g.alertSuspend:showAlert(lang("translate_3292"))
return
end
g.moduleManager.open(g.panelNameConst.firstRideChatPanel)
end
S[7628]=function(a)
if not a:isFunctionOpen()then
return
end
local b=false
if a._remainNum.personalFreight and a._remainNum.personalFreight>0 then
b=true
elseif a._isMaster and(a._remainNum.legionFreight and a._remainNum.legionFreight>0)then
b=true
elseif a._remainNum.specialFreight and a._remainNum.specialFreight>0 then
if a._remainNum.legionSpecialFreight and a._remainNum.legionSpecialFreight>0 then
b=true
end
elseif a._isFirstLogin then
b=true
end
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_LEGION_ENTER,isShow=b,isAct=true})
sendNotification(g.menuConst.NOTE_MAIN_MENU_SHOW_RED_POINT,{key=g.menuConst.MAIN_MENU_LEGION_CROSS_SERVER,isShow=b,isAct=true})
end
S[7629]=function(a)
local b=a._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId
local c=a._proxy.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId
if b==a.itemData.BuildId and a.baseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_MARCH then
local d=g.timeManager:getServerTime()
local e=a.baseUserWarInfo.BaseMarch:getMarchResidue()
a:addTime(e)
elseif c==a.itemData.BuildId and a.baseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK then
local f,h=a._proxy:getSelfIsFight()
if f then
local i=g.timeManager:getServerTime()
local j=h+a.configReader.attackBuild_time-i
a:addTime(j)
end
end
end
S[7630]=function(a)
local b={}
a.rewardButtonList={}
a.tabRewardButtons=TabButtonList:new()
a.tabRewardButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff))
for c,d in pairs(a.tabRewardBtns)do
b[d.btn]=function()
a:showTabReward(c)
end
table.insert(a.tabRewardButtons,d.btn)
g.util.addLabelStrokeHex(d.label,"5c3320")
end
a.tabRewardButtons:setAllDefaultSound()
a.tabRewardButtons:setBtnList(a.rewardButtonList)
a.tabRewardButtons:setButtons(b)
a.tabRewardButtons:setDefaultSelect(a.tabRewardBtns[a.tabRewardEnum.OP_PRIMARY].btn)
end
S[7631]=function(a)local b={}b.Button_close=function()a:close()end b.Button_voice=function()if g.mainData.userdata.chat_barrage_close then g.alertManager:showConfirmAlert(lang"friend_20",lang"translate_2217",lang"friend_18",nil)return end a:voiceBtnHandler(true)end b.Button_expression=function()if g.mainData.userdata.chat_barrage_close then g.alertManager:showConfirmAlert(lang"friend_20",lang"translate_2217",lang"friend_18",nil)return end g.moduleManager.open(g.panelNameConst.chatFacePanel)end b.Button_send=function()if g.mainData.userdata.chat_barrage_close then g.alertManager:showConfirmAlert(lang"friend_20",lang"translate_2217",lang"friend_18",nil)return end a:sendHandler()end return b end
S[7632]=function(a,b)
if(a.recordMap==nil)then
a.recordMap={}
end
local c=a.recordMap[b]
if(c==nil)then
c=super.getRowById(a,b)
if c==nil then return nil end
local d={}
local e={}
local f={}
local g={}
for h,i in ipairs(c["base_ids"])do
d[i[1]]=i[2]
end
for j,k in ipairs(c["grow_ids"])do
e[k[1]]=k[2]
end
c["attrBaseMap"]=d
c["attrGrowMap"]=e
c["attrProgressBaseMap"]=f
c["attrProgressGrowMap"]=g
a.recordMap[b]=c
end
return c
end
S[7633]=function(a,b)local c=g.mainData.heroFormationData:getHeroInfo(a.currentPosition)if not c then return end local d=os.clock()if not a._lastBagSlotClock or(d-a._lastBagSlotClock)>=.25 then a._lastBagSlotClock=d a:checkSlots()elseif not a._bagSlotTimer and g.timerManager then a._bagSlotTimer=g.timerManager:addTimer(.25,nil,function()a._bagSlotTimer=nil a._lastBagSlotClock=os.clock()if a.jsonUI and not(tolua and tolua.isnull and tolua.isnull(a.jsonUI))then local b=g.mainData.heroFormationData:getHeroInfo(a.currentPosition)if b then a:checkSlots()end end end,1)end end
S[7634]=function(a,b)
local c=function(b,c)
local d=a:getSortWeight(b)
local e=a:getSortWeight(c)
if d==e then
local f=heroTitleData.titleData[b].titleSData.quality
local g=heroTitleData.titleData[c].titleSData.quality
if f==g then
local h=a.formationCache[heroTitleData.titleData[b].titleSData.prototype]or 0
local i=a.formationCache[heroTitleData.titleData[c].titleSData.prototype]or 0
if h==i then
return b<c
else
return h>i
end
else
return f>g
end
else
return a:getSortWeight(b)>a:getSortWeight(c)
end
end
table.sort(b,c)
end
S[7635]=function(a,b,c)
local d=a._listview:getScrollToPercentVertical()or 0
if a._list_type==a._type then
local e=a._proxy:getListOffSet()
local f=a._list_send_server[e]
if d and d>=LegionCrossServerConst.NEXT_PAGE_SERVER_PERCENT and not f then
a._list_send_server[e]=true
a._proxy:sendListServer()
end
elseif a._search_type==a._type then
local g=a._proxy:getSearchOffSet()
local h=a._search_send_server[g]
local i=a._inputBox:getText()
if i and string.len(i)>0 and d and d>=LegionCrossServerConst.NEXT_PAGE_SERVER_PERCENT and not h then
a._search_send_server[g]=true
a._proxy:newPageSearch(i)
end
end
end
S[7636]=function(a,b,c,d)
local e=a.color_graphs[b]
local f=e.vexs
local g=function(a,b)
for c,d in ipairs(a)do
if d==b then
return c
end
end
end
local h=g(f,c)
local i=g(f,d)
if not h or not i then
Logger.showFatal(string.format("工会id:%s没有建筑id1:%s or id2:%s",b,c,d))
return nil
end
if(not f[h])and(not f[h][i])then
Logger.showFatal(string.format("******请排查连通图,没有连通图数据 !!!工会id:%s没有建筑id1:%s,id2:%s ",b,c,d))
return nil
end
local j=f[h][i]
return j.info.path
end
S[7637]=function(a,b,c,...)
a:initLayout(b.id)
local d=c:convertToWorldSpace(ccp(0,0))
local e=c:getAnchorPoint()
local f=c:getSize()
local h=g.config.visibleSize
local i=h.width-(d.x+a._ui:getSize().width)
if i>0 then i=0 end
local j=d.x+i
if j<0 then j=0 end
local k=d.y+f.height
if k+a._ui:getSize().height>h.height then
k=d.y-a._ui:getSize().height
end
a:setPosition(j,k)
end
S[7638]=function(a)
a.panel=g.baseJsonUI:new("UI_Shop_Reward_tips")
a.label_tip1=a.panel:getUIByName("Label_condition")
a.label_tip2=a.panel:getUIByName("Label_des")
a.label_tip3=a.panel:getUIByName("Label_tips2")
a.img_choose=a.panel:getUIByName("Image_choose")
a.panel_reward=a.panel:getUIByName("Panel_reward")
a.panel_pic=a.panel:getUIByName("Panel_picture")
a:setOutSideClose(true)
a:addWidget(a.panel)
a.img_choose:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._isSelect=false
a:showTip(a._data.dbShopItem.ware_limit)
a:regGuide()
end
S[7639]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_click_build_duilie_cell")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Label_geren_name=a.panel:getUIByName("Label_geren_name")
a.Label_juntuan_name=a.panel:getUIByName("Label_juntuan_name")
a.Label_tili_num=a.panel:getUIByName("Label_tili_num")
a.Label_zhanli_num=a.panel:getUIByName("Label_zhanli_num")
a.Image_zhuangtai=a.panel:getUIByName("Image_zhuangtai")
a.Image_zhuangtai2=a.panel:getUIByName("Image_zhuangtai2")
a.Button_battle=a.panel:getUIByName("Button_battle")
a.Image_same=a.panel:getUIByName("Image_same")
a.Image_iconBg=a.panel:getUIByName("Image_iconBg")
end
S[7640]=function(a)a.panel=g.baseJsonUI:new"UI_Decompose_MainPanel"a.layer=a.panel:getUIByName"Panel_common"a.listview=a.panel:getUIByName"ListView_choose"a.btn_back=a.panel:getUIByName"Button_exit"a.img_word=a.panel:getUIByName"Image_word"a.panel_des=a.panel:getUIByName"Panel_des"a.buttonsCell=DecomposeButtonsCell:new{index=a._index,callBack=function()a:updateStatus()end}a.listview:pushBackCustomItem(a.buttonsCell)a.currentSelectedButton=a._index a:addWidget(a.panel)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:panelReady()g.stat.sendStat(g.pointConst.POINT_DECOMPOSE)end
S[7641]=function(a)
super.initLayout(a)
a._img_big_rank:setVisible(false)
a._img_small_rank:setVisible(false)
a._lb_my_vip:setVisible(false)
a._lb_enemy_vip:setVisible(false)
a._panel:getUIByName("Image_v1"):setVisible(false)
a._panel:getUIByName("Image_v2"):setVisible(false)
a._panel:getUIByName("Image_juntuandi1"):setVisible(false)
a._panel:getUIByName("Image_juntuandi2"):setVisible(false)
a._panel:getUIByName("Button_back"):setVisible(false)
a._panel:getUIByName("Button_danmu"):setVisible(false)
a._panel:getUIByName("ListView_my"):setPosition(ccp(6,40))
a._panel:getUIByName("ListView_enemy"):setPosition(ccp(807,40))
end
S[7642]=function(a,b)
if b==nil then return end
local c=#b+1
local d=#b*_labelHeight+_titleHeight
local e=0
for f=c-1,1,-1 do
e=e+1
local g=b[f][1]
local h=b[f][2]
local i=a:createLabel(g,h)
i:setPosition(ccp(120,_labelHeight*(e-1)))
a:addChild(i)
end
a.panel:setSize(CCSizeMake(a.panel:getSize().width,d))
a:setSize(CCSizeMake(a.panel:getSize().width,d))
a.panel_title:setPositionY(_labelHeight*#b)
end
S[7643]=function(a,b)
if b==nil then return end
local c=#b+1
local d=#b*_labelHeight+_titleHeight
local e=0
for f=c-1,1,-1 do
e=e+1
local g=b[f][1]
local h=b[f][2]
local i=a:createLabel(g,h)
i:setPosition(ccp(70,_labelHeight*(e-1)))
a:addChild(i)
end
a.panel:setSize(CCSizeMake(a.panel:getSize().width,d))
a:setSize(CCSizeMake(a.panel:getSize().width,d))
a.panel_title:setPositionY(_labelHeight*#b)
end
S[7644]=function(a,b)if not b then return end a.isModuleRequestRepeat=false a.datas=b a.isPreview=false if not a.datas["1"]then a.isPreview=true a:createData()end for c,d in pairs(a.datas)do if type(d)=="table"then d.recharge=d.recharge or{reward={},recharge_num=0}end end a:initAchievementList()a:initDatas()if not a.isRegNot and not a.isPreview then a.last_recharge_accum=g.mainData.userdata.gold_recharge_accum_all a.curRecharge=0 a.recharge_num=0 regNotification(g.noteConst.NOTE_RECHARGE_ACCUM,a.onRechargeAccum,a)g.mainData.userdata:bindSetter("gold_recharge_accum_all",a._rechargeChange,a)a.isRegNot=true end end
S[7645]=function(a,b,c)
super.setData(a,b,c)
a._data=b
a.lb_name:setText(string.format("%s%s",b.dbItem.name,(b.progress_level>0)and"+"..b.progress_level or""))
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a.lb_level:setText(string.format("LV.%s",b.reinforce_level))
local d=a._data:getIsBindFormation()or a._data.protectionPos
if d then
a.lb_owner:setVisible(true)
a.lb_owner:setText(lang("translate_637"))
else
a.lb_owner:setVisible(false)
end
a:addAttrPanel()
a:addItemIcon(b)
end
S[7646]=function(a,b,c)
local d={}
for e,f in pairs(b)do
local h
if f.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_RED then
local i
if f.to_red_tid then
i=g.itemFactory:getRecord(f.to_red_tid)
else
i=g.itemFactory:getRecord(f.dbItem.orange_arm_id)
end
h=i[c]
else
h=f.dbItem[c]
end
for j,k in ipairs(h)do
if d[k[1]]==nil then
d[k[1]]=k[3]*f.num
else
d[k[1]]=d[k[1]]+k[3]*f.num
end
end
end
return d
end
S[7647]=function(a)
a.panel=g.baseJsonUI:new("UI_ploy_progress")
a:addWidget(a.panel)
a.panel:setTouchEnabled(false)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.lbLv=a.panel:getUIByName("Label_lv_now")
a.lbLvNext=a.panel:getUIByName("Label_lv_next")
a.lbNum1=a.panel:getUIByName("Label_num1")
a.lbNum2=a.panel:getUIByName("Label_num2")
a.btnUp=a.panel:getUIByName("Button_jinjie")
a.listViewAttr=a.panel:getUIByName("ListView_att_ahow")
a.listViewSkill=a.panel:getUIByName("ListView_skill_show")
a.panelItem1=a.panel:getUIByName("Panel_item1")
a:createCellAttrs()
end
S[7648]=function(a)
local b=a:updateData()
local c={}
local d=0
for e,f in ipairs(b)do
local h=f.dbItem.frag_count
local i=f.num
if(i>=h)then
table.insert(c,f.dbItem.id)
d=d+math.floor(i/h)
end
end
if(#c>0)then
local j=a.proxy:getCurrentGridNumByBagType(BagConsts.BAG_AWAKE)
local k=a.proxy:getGridMaxNum(BagConsts.BAG_AWAKE)
local l=k-j
if l>=d then
a.proxy:quickCompose(c)
else
g.alertSuspend:showAlert(lang("translate_2186"))
end
else
g.alertSuspend:showAlert(lang("translate_1644"))
end
end
S[7649]=function(a)local b=1 local c,d=a._pageDto:getAllAttrListExceptTheLast()local e=#c local function f()if b>#d then return end local c=a["_rewardLbl"..(b+e)]c:regTyperEndCb(function()c:regTyperEndCb(nil)f()end)c:setText(a:_groupAttrInfoByArr_all(d[b]))b=b+1 end local function g()if b>e then b=1 f()return end local d=a["_rewardLbl"..b]d:regTyperEndCb(function()d:regTyperEndCb(nil)g()end)d:setText(a:_groupAttrInfoByArr(c[b]))b=b+1 end g()end
S[7650]=function(a,b,c)if not b then return b end local d=ccp(b:getPosition())local e=ccp(d.x-225,d.y)local f=ccp(d.x+20,d.y)local g=.3 local h=.05 b:setPosition(e)b:setOpacity(0)b:setVisible(true)local i=CCArray:create()i:addObject(CCMoveTo:create(g,f))i:addObject(CCFadeIn:create(.2))local j=CCArray:create()j:addObject(CCSpawn:create(i))j:addObject(CCMoveTo:create(h,d))b:runAction(CCSequence:create(j))end
S[7651]=function(a)
g.assetManager:loadRes(LINE_ARMATURE_1)
g.assetManager:loadRes(LINE_ARMATURE_2)
g.assetManager:loadRes(LINE_ARMATURE_3)
g.assetManager:loadRes(LINE_ARMATURE_4)
g.assetManager:loadRes(LINE_ARMATURE_5)
g.assetManager:loadRes(CHAPTER_ARMATURE_1)
g.assetManager:loadRes(CHAPTER_ARMATURE_2)
g.assetManager:loadRes(CHAPTER_ARMATURE_3)
g.assetManager:loadRes(CHAPTER_ARMATURE_4)
g.assetManager:loadRes(CHAPTER_ARMATURE_5)
g.assetManager:loadRes(CHAPTER_ARMATURE_6)
g.assetManager:loadRes(CHAPTER_ARMATURE_7)
g.assetManager:loadRes(COPY_SWORD_ARMATURE_URL)
g.assetManager:loadRes(string.format("%s%s",CHAPTER_TX_PATH,CHAPTER_FRESHER_REWARD_UP_TX))
g.assetManager:loadRes(string.format("%s%s",CHAPTER_TX_PATH,CHAPTER_FRESHER_REWARD_DOWN_TX))
g.assetManager:loadRes(POINT_ARMATURE)
g.assetManager:loadRes("common/BG_lianyufubenTX_2")
end
S[7652]=function(a)
g.assetManager:removeRes(LINE_ARMATURE_1)
g.assetManager:removeRes(LINE_ARMATURE_2)
g.assetManager:removeRes(LINE_ARMATURE_3)
g.assetManager:removeRes(LINE_ARMATURE_4)
g.assetManager:removeRes(LINE_ARMATURE_5)
g.assetManager:removeRes(CHAPTER_ARMATURE_1)
g.assetManager:removeRes(CHAPTER_ARMATURE_2)
g.assetManager:removeRes(CHAPTER_ARMATURE_3)
g.assetManager:removeRes(CHAPTER_ARMATURE_4)
g.assetManager:removeRes(CHAPTER_ARMATURE_5)
g.assetManager:removeRes(CHAPTER_ARMATURE_6)
g.assetManager:removeRes(CHAPTER_ARMATURE_7)
g.assetManager:removeRes(COPY_SWORD_ARMATURE_URL)
g.assetManager:removeRes(string.format("%s%s",CHAPTER_TX_PATH,CHAPTER_FRESHER_REWARD_UP_TX))
g.assetManager:removeRes(string.format("%s%s",CHAPTER_TX_PATH,CHAPTER_FRESHER_REWARD_DOWN_TX))
g.assetManager:removeRes(POINT_ARMATURE)
g.assetManager:removeRes("common/BG_lianyufubenTX_2")
end
S[7653]=function(a)regNotification(g.noteConst.HERO_ADD_ARMING_OK,a.checkHeroRedPoint,a)regNotification(g.noteConst.HERO_REMOVE_ARMING_OK,a.checkHeroRedPoint,a)regNotification(g.noteConst.HERO_TRANSFER_ARMING_OK,a.checkHeroRedPoint,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.checkHeroRedPoint,a)regNotification(g.noteConst.FORMATION_HERO_ON_OK,a.onFormationHeroOnOk,a)regNotification(g.noteConst.OPEN_PARTNER_OK,a.onOpenPartnerOk,a)regNotification(g.noteConst.FORMATION_BUDDY_OPEN_OK,a.onOpenBuddyOk,a)regNotification(g.noteConst.FORMATION_BUDDY_ON_OK,a.onBuddyOnOk,a)regNotification(g.noteConst.NOTE_HEROSKIN_UP_SECCESS,a.checkHeroRedPoint,a)regNotification(g.noteConst.NOTE_HEROSKIN_SET_SKIN,a.checkHeroRedPoint,a)regNotification(g.noteConst.NOTE_HEROSKIN_REBORN_SECCESS,a.checkHeroRedPoint,a)end
S[7654]=function(a)
local b={}
local c=0
local d=a._proxy:getDatatListByType(a._type)
if a._list_adapter then
a._list_adapter:dispose()
a._list_adapter=nil
end
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._list_view,a._list_cell[a._type],a._cell_hights[a._type],5)
if d then
a._list_adapter:resetData(d)
a._list_adapter:jumpToPercent(0)
a:updateReward()
else
a._proxy:sendGetListInfo(a._type,function()
local b=a._proxy:getDatatListByType(a._type)
a._list_adapter:resetData(b)
a._list_adapter:jumpToPercent(0)
a:updateReward()
end)
end
end
S[7655]=function(a)
local b={}
local c={}
local d={}
for e,f in pairs(a.position)do
local h=g.mainData.herosData:getHeroInfo(f)
if(h)then
d[h["htid"]]=true
c[h["htid"]]=e
end
end
for i,j in pairs(a.position)do
local k=g.mainData.herosData:getHeroInfo(j)
if(k)then
local l=k:getUnionInfo()
for m,n in ipairs(l.union_hero_list)do
local o=HeroUtil:getHeroUnionState(n["record"],d)
if(o)then
b[n["record"]["id"]]=true
end
end
end
end
return b,c
end
S[7656]=function(a,b,c)if a._lastDataRef==b and a._lastIndex==c and b~=nil then return end a._lastDataRef=b a._lastIndex=c super.setData(a,b,c)b=b.data local d=a:getCopyId()local e=g.databaseManager.copyReader:getCopyInfoById(d)local f=e.exp_1_hero*g.mainData.userdata.level*b.totalNum a._expNumLbl:setText(tostring(f))local h,i=a:getDropsReward(b)if#h==0 then a._noDropLbl:setVisible(true)else a._noDropLbl:setVisible(false)end a._listViewAdapter:resetData(h)a._copperNumLbl:setText(i)if true then return end end
S[7657]=function(a)
a.labelPoint:setText(lang("translate_3129")..(a.heroInfo._colorGoldGiftPoint-a.heroInfo._colorGoldGiftPointUsed))
for b=1,13 do
local c=g.databaseManager.heroColorGoldGiftReader:getRowById(a.indexTab[b])
a["skillIcon"..b]:loadTexture(string.format("%sheroColorGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.heroInfo.colorGoldGifts[a.indexTab[b]]or 0
a["lbSkillLv"..b]:setText(d.."/"..c.level)
g.util:shader(a["skillIcon"..b],(d>0 or a.proxy:isCanAddColorGoldGift(a.heroInfo,a.indexTab[b]))and 0 or 1,true)
end
end
S[7658]=function(a)
local b=Layout:create()
local c=20
local d=40
local e=152
local f=470
local h=g.databaseManager.godArmBookReader:getRowById(a.data.id)
local i=#h["godArm_tid"]
local j=(i-1)*c+e*i
local k=-j/2
for l,m in ipairs(h["godArm_tid"])do
local n=g.itemFactory:getRecord(m)
local o=a:createCell(l,n)
table.insert(a.bookCells,o)
o:setPositionX(k)
o:setPositionY(-50)
b:addChild(o)
k=k+e+c
o:getUIByName("Image_jihuo"):setVisible(false)
end
return b
end
S[7659]=function(a)
local b={}
b["Button_+"]=function()
a._useNum=math.min(a._useNum+1,a._curNum)
a.tfd_useNum:setText(a._useNum)
end
b["Button_-"]=function()
a._useNum=math.max(0,a._useNum-1)
a.tfd_useNum:setText(a._useNum)
end
b["Button_use"]=function()
if a.data.pack_type==1 then
g.moduleManager.open(g.panelNameConst.cleanBattleBossUseGiftPanel)
elseif a._useNum>0 then
a._proxy:funcTip("使用礼包",{a.id,a._useNum})
a._proxy:useGiftRequest(a.id,{[1]=a._useNum})
end
end
return b
end
S[7660]=function(a)
local b={}
for c,d in pairs(a.giftMap_progress1)do
table.insert(b,{type=1,gift_id=d,level=c})
end
for e,f in pairs(a.giftMap_progress2)do
table.insert(b,{type=1,gift_id=f,level=e})
end
for g,h in ipairs(a.dbItem["greatSeal_skill"])do
local i,j=h[1],h[2]
table.insert(b,{type=2,gift_id=j,level=i})
end
table.sort(b,function(a,b)
if a.level~=b.level then
return a.level<b.level
end
end
)
return b
end
S[7661]=function(a,b)
if b==nil then return end
local c=#b
local d=c*_labelHeight+_titleHeight
local e=0
for f=c,1,-1 do
e=e+1
local g=b[f][1]
local h=math.floor(b[f][2])
local i=a:createLabel(g,h)
i:setPosition(ccp(30,_labelHeight*(e-1)+5))
a:addChild(i)
end
a.panel_title:setPositionY(_labelHeight*c+5)
a.panel:setSize(CCSizeMake(a.panel:getSize().width,d))
a:setSize(CCSizeMake(a.panel:getSize().width,d))
end
S[7662]=function(a,b)
local c={}
for d,e in ipairs(b["union_arm_id"])do
local f=e[1]
for h=2,#e do
local i=e[h]
local j=g.databaseManager.heroUnionReader:getRowById(i)
table.insert(c,j)
end
end
if not g.mainData.userdata.godArm_close then
if(b["union_godarm_id"])then
for k,l in ipairs(b["union_godarm_id"])do
local m=l[1]
for n=2,#l do
local o=l[n]
local p=g.databaseManager.heroUnionReader:getRowById(o)
table.insert(c,p)
end
end
end
end
table.sort(c,a._sortUnionArm)
return c
end
S[7663]=function(a,b,c)
super.setData(a,b,c)
local d=b.userInfo.BaseUserInfo
local e=b.userInfo.BaseUserWarInfo
local f=b.guildInfo
a.Label_geren_name:setText(d.RoleName)
a.Label_juntuan_name:setText(f.GuildName)
a.Label_zhanli_num:setText(d.Power)
a.Label_tili_num:setText(e.Energy)
if e.State==g.superMapConst.EGuildWarUserState.GWUS_MARCH then
a.Label_zhuangtai:setText(lang("translate_3629"))
else
a.Label_zhuangtai:setText(lang("translate_3630"))
end
local h=g.databaseManager.superMapCityReader:getRowById(e.BaseMarch.TargetBuildId)
a.Label_mubiao:setText(h.city_name)
a.BuildId=e.BaseMarch.TargetBuildId
a:setHeadImage(d)
end
S[7664]=function(a,b,c)
if a.getStringLength==nil or a.setFontSize==nil then
return
end
local d=b
local e=a:getStringLength()
if c==true then
e=e*1.5
end
local f=d
if e<12 then
f=math.ceil(d*1)
elseif e>=12 and e<18 then
f=math.ceil(d*0.9)
elseif e>=18 and e<24 then
f=math.ceil(d*0.85)
elseif e>=24 and e<30 then
f=math.ceil(d*0.8)
elseif e>=30 then
f=math.ceil(d*0.75)
end
a:setFontSize(f)
Logger.showTrace(string.format("\t\t%d 当前字号：%d",e,f))
end
S[7665]=function(a,b,c)
local d,e=b:getRewardByTb(b.dbShopItem.ware_limit)
if e==false then
g.alertSuspend:showAlert(string.format(d..lang("shop_buy_tip2"),b.dbShopItem.ware_limit[1][2],b.dbShopItem.ware_limit[1][3]))
return
end
if not b:checkMoney(c)then return end
if b:getCanBuyNum()==-1 or b:getCanBuyNum()>0 then
if b.dbShopItem.ware_type==0 then
a.proxy:shopBuy(b.dbShopItemId,b.dbShopItemId,c,0)
else
a.proxy:shopBuy(b.gid,b.dbShopItemId,c)
end
else
g.alertSuspend:showAlert(lang("shop_buy_tip1"))
end
end
S[7666]=function(a)a.btnSoul:setTitleText(lang"bag_hero")a.btnSoul:setTag(BagConsts.BUTTONSOUL)a.btnSoulFragment:setTitleText(lang"bag_hero_fragment")a.btnSoulFragment:setTag(BagConsts.BUTTONSOULFRAGMENT)a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local b={}b[a.btnSoul]=function()a:onBtnCallback()end b[a.btnSoulFragment]=function()a:onBtnCallback()end a.tabButtons:setButtons(b)a.tabButtons:setDefaultSelect(a.btnSoul)a:updateGridStatus()end
S[7667]=function(a)
local b=string.format("%sbg/public_bg_inputBg.png",g.resPathConst.PublicSource)
a.inputBox=EditBox:new(CCSizeMake(330,120),nil,true)
a.inputBox:setPosition(ccp(4,-1))
a.inputBox:setAnchorPoint(ccp(0.5,0.5))
a.inputBox:setPlaceHolder(lang("barrage_1"))
a.inputBox:setText("")
a.inputBox:setFont("FZY4JW--GB1-0.ttf",24)
a.inputBox:setFontColor(ccc3(0xff,0xc8,0x5c))
a.inputBox:setMaxLength(MAX_LENGTH)
a.inputBox:setInputMode(kEditBoxInputModeSingleLine)
a.inputBox:setReturnType(kKeyboardReturnTypeSend)
a.inputBox:setTouchPriority(a:getTouchPriority())
a.panel:getUIByName("Image_contentBg"):addNode(a.inputBox)
end
S[7668]=function(a,b,c)
a._newCartQuality[b]=1
local d=0
local e=0
if b==CART_PERSONAL then
d=a._remainNum.personalFreight
a._remainNum.personalFreight=d-1
e=a._remainNum.personalFreight
a._myCart=c
elseif b==CART_TREASURE then
a._treasureCart=c
else
a._curTempNewCartType=0
a:clearTempNewCartInfo(b)
if b==CART_LEGION then
d=a._remainNum.legionFreight
a._remainNum.legionFreight=d-1
e=a._remainNum.legionFreight
a._legionCart=c
else
d=a._remainNum.specialFreight
a._remainNum.specialFreight=d-1
e=a._remainNum.specialFreight
local f=a._remainNum.legionSpecialFreight
a._remainNum.legionSpecialFreight=f-1
a._specialCart=c
end
end
end
S[7669]=function(a,b,c)
super.setData(a,b,c)
a._data=b
a._type=b.tempItemType
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
if b.progress_level>0 then
a.lb_name:setText(string.format("%s+%s",b.dbItem.name,b.progress_level))
else
a.lb_name:setText(b.dbItem.name)
end
local d=a._data:getHeroInfo()
if d then
a.lb_owner:setVisible(true)
a.lb_owner:setText(string.format(lang("bag_equip"),d:getName()))
else
a.lb_owner:setVisible(false)
end
a:addAttrPanel()
a:addItemIcon(b)
end
S[7670]=function(a,b,c)
if not c then
g.alertSuspend:showAlert(lang("translate_4413"))
return
end
if not a.slots[c]then
g.alertSuspend:showAlert(lang("translate_4414"))
return
end
if not b then
local d=g.mainData.ployData.ployItemMap[a.slots[c]]
d.formationPos=nil
a.slots[c]=0
else
local e=g.mainData.ployData.ployItemMap[b]
if e.formationPos then
a.slots[e.formationPos]=0
end
e.formationPos=c
if a.slots[c]~=0 then
local f=g.mainData.ployData.ployItemMap[a.slots[c]]
f.formationPos=nil
end
a.slots[c]=b
end
end
S[7671]=function(a,b,c)
local d=Label:create()
d:setFontSize(22)
d:setColor(ccc3(0xff,0xc8,0x5c))
d:setAnchorPoint(ccp(0,0))
d:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
local e=Label:create()
e:setFontSize(22)
e:setColor(ccc3(0xff,0xf8,0xd0))
e:setAnchorPoint(ccp(0,0))
e:setText(g.databaseManager.affixReader:getShowValue(b,c))
local f=Layout:create()
f:setSize(CCSizeMake(100,24))
f:addChild(d)
e:setPositionX(60)
f:addChild(e)
return f
end
S[7672]=function(a)
a.ListView_show:setVisible(true)
if a.techDto:isUpgradeMaxLv()then
a:isMaxLevel()
elseif not g.mainData.hunshiTechData:isUnLockUpgrade(a.techDto)then
a.Panel_highest:setVisible(false)
a.Panel_exp:setVisible(false)
a.Panel_open:setVisible(true)
a.ListView_show:setVisible(false)
a:updateProgress()
a:refreshOpenList()
else
a.Panel_highest:setVisible(false)
a.ProgressBar_38:setVisible(true)
a.Image_schedule_bg:setVisible(true)
a.Panel_exp:setVisible(true)
a.Panel_open:setVisible(false)
a:updateProgress()
if g.mainData.hunshiTechData:isUnLockUpgrade(a.techDto)then
a:updateItem()
a:updateUnLockUpgrade()
else
a:updateLockUpgrade()
end
end
end
S[7673]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_samll_map")
a:addChild(a.panel)
a:initWidgetVariables(a.panel)
a.zkx1,a.zky1=a.Image_zhankuang:getPosition()
a.Panel_small_map:setScaleY(0)
a.Panel_info:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.num=10
a.mapSwitch=false
a.Image_xiala:setVisible(not a.mapSwitch)
a.Image_shouqi:setVisible(a.mapSwitch)
a.infoSwitch=false
a.Image_xiala1:setVisible(not a.infoSwitch)
a.Image_shouqi1:setVisible(a.infoSwitch)
a.Panel_info:setPosition(ccp(a.zkx1,a.zky1))
end
S[7674]=function(a)
super.ctor(a)
a.proxy=BagChooseProxy:ins()
a.panel=g.baseJsonUI:new("UI_Bag_ItemChooseCell")
a.img_icon=a.panel:getUIByName("Image_icon")
a.img_sign=a.panel:getUIByName("Image_choose")
a.lb_name=a.panel:getUIByName("Label_item")
a.img_chooseBg=a.panel:getUIByName("Image_chooseBg")
a:addChild(a.panel)
a.img_icon:setVisible(false)
a:setSize(a.panel:getSize())
a._isSelect=false
g.util.addLabelStroke(a.lb_name,ccc3(0x00,0x00,0x00))
a.img_chooseBg:setTouchEnabled(true)
a.img_chooseBg:addTouchEventListener(function(b,c)a:selected(b,c)end)
end
S[7675]=function(a)
if a.arm:isDarkGoldMax()then
a._lb_gold_condition:setText(lang("translate_2396"))
a._btn_darkGold:setVisible(false)
elseif a.arm.dbItem.quality<g.itemQualityConst.ITEN_QUALITY_GOLD then
a._lb_gold_condition:setText(lang("translate_2533"))
a._btn_darkGold:setVisible(false)
else
local b=g.mainData.userdata.currentConfig["pet_darkGold_limit"]
if a.arm.reinforce_level>=b then
a.can_up_gold=true
a._btn_darkGold:setVisible(true)
a._lb_gold_condition:setText("")
else
local c=lang("translate_2534")
if a.arm.reinforce_level<b then
c=string.format(lang("translate_2535"),c,b)
end
a._lb_gold_condition:setText(c)
a._btn_darkGold:setVisible(false)
end
end
end
S[7676]=function(a)if a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_HERO then g.shopManager:openShopById(g.shopConst.SHOP_TYPE_SOUL)elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_ARM then g.shopManager:openShopById(g.shopConst.SHOP_TYPE_TOWER)elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_AWAKE then g.shopManager:openShopById(g.shopConst.SHOP_TYPE_AWAKE)elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_PET then g.shopManager:openShopById(g.shopConst.SHOP_TYPE_PET)elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_SPIRIT then elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_GOD then g.shopManager:openShopById(g.shopConst.SHOP_TYPE_GOD)elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_GOD_ANIMAL then g.shopManager:openShopById(g.shopConst.SHOP_TYPE_GOD_ANIMAL)elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_BROCHURE then g.shopManager:openShopById(g.shopConst.SHOP_TYPE_BROCHURE)end end
S[7677]=function(a)local b={}b.friend=function()g.alertSuspend:showAlert(lang"friend_26",0,2)end b.none=function()g.alertSuspend:showAlert(lang"friend_27",0,2)end b.requested=function()end b.blacked=function()end b.request=function()g.alertSuspend:showAlert(lang"friend_28",0,2)end b.black=function()g.alertSuspend:showAlert(lang"friend_29",0,2)end b.ok=function()g.alertSuspend:showAlert(lang"friend_30",0,2)end b.request_each_other=function()g.alertSuspend:showAlert(lang"friend_31",0,2)end b.black_each_other=function()end return b end
S[7678]=function(a,b,c)
a.moreDto={}
a.moreDto.uname=b.RoleName
a.moreDto.utid=b.UtID
a.moreDto.guild_name=a.guildsData:getGuildInfoById(b.GuildId).GuildName
a.moreDto.fight_force=b.Power
a.moreDto.level=b.Level or 0
a.moreDto.htid=b.UtID
a.moreDto.vip=b.Vip or 0
a.moreDto.dress_id=b.DressID
a.moreDto.quality=b.Quality
a.moreDto.avatar_id=b.AvatarID or 0
a.moreDto.title_id=b.TitleID or 0
a.moreDto.server_id=b.ServerId or 0
a.moreDto.cg_uid=b.Uid
a.moreDto.pid=b.Pid or 0
end
S[7679]=function(a,b,c)
if b and c then
local d=false
local e=function(a)
if LegionCrossServerConst.LEADER==a then
return LegionCrossServerConst.LEADER
end
end
local f=function(a)
if g.databaseManager.clanCrossServerPrivilegeReader:canAppointViceLeader(a)then
return LegionCrossServerConst.VICE_LEADER
end
end
local h=function(a)
if g.databaseManager.clanCrossServerPrivilegeReader:canAppointElders(a)then
return LegionCrossServerConst.ELDERS
end
end
local i=function(a)
if g.databaseManager.clanCrossServerPrivilegeReader:canAppointMember(a)then
return LegionCrossServerConst.ORDINARY_MEMBER
end
end
local j={e(b),f(b),h(b),i(b)}
for k,l in pairs(j)do
if l and c==l then
d=true
end
end
return d
end
end
S[7680]=function(a)
a:pauseActionByNode(a._panel)
if a._bg_heros then
for b,c in pairs(a._bg_heros)do
c:pauseSchedulerAndAction()
end
end
local d=a._effect_util:getAllCacheEffect()
for e,f in pairs(d)do
f:pauseSchedulerAndActions()
end
if a._my_team_sprite then
for g,h in pairs(a._my_team_sprite)do
if not tolua.isnull(h)then
h:pauseSchedulerAndAction()
end
end
end
if a._enemy_team_sprite then
for i,j in pairs(a._enemy_team_sprite)do
if not tolua.isnull(j)then
j:pauseSchedulerAndAction()
end
end
end
a:pauseActionByNode(a._lb_my_attack)
a:pauseActionByNode(a._lb_my_zhilian)
a:pauseActionByNode(a._lb_enemy_attack)
a:pauseActionByNode(a._lb_enemy_zhilian)
end
S[7681]=function(a)
if not a._data then
return
end
local b=a._data["rank"]
if b then
local c=b[1]
local d=b[2]
if c==d then
a._lb_rank:setText(lang("ui_71")..c..lang("ui_142"))
else
a._lb_rank:setText(lang("ui_71")..c.."-"..d..lang("ui_142"))
end
end
a._list_view:removeAllItems()
a._list_view:setItemsMargin(20)
for e,f in ipairs(a._data["reward"])do
local h=g.priceIconFactory:createIconByTable(f,g.priceTypeConst.TYPE_5,true,
g.priceTypeConst.TIPS_TYPE_CLICK,true,true,false,g.soundConst.SOUND_CHAT_SEND_BTN)
a._list_view:pushBackCustomItem(h)
end
end
S[7682]=function(a)
local b=a.heroInfo
a.label_level1:setText(b["evolve_level"])
local c=b:getShowBaseAttr()
for d=1,4 do
local e=a[string.format("label_attrName%s",d)]
local f=a[string.format("label_attr%s",d)]
local h=a[string.format("label_attrAdd%s",d)]
local i=c[d]
local j=g.databaseManager.affixReader:getName(i)
local k=AttrCalculateUtil:getAttr(b,i)
e:setText(j)
f:setText(k)
end
a.label_des:setVisible(true)
a.label_des:setText(lang("heroFormation_15"))
a.label_des:setColor(ccc3(0xce,0xba,0xad))
a:updateCopper(0)
end
S[7683]=function(a)
local b={}
if a._list_adapter then
a._list_adapter:dispose()
a._list_adapter=nil
end
if a._listview then
a._listview:removeAllItems()
end
a._list_adapter=ListViewWithBaseCellAdapter:new()
if a._member_type==a._cur_type then
a._member_list=a._proxy:getMemberList()
b=a._member_list
a._list_adapter:regUI(a._listview,LegionCrossServerMemberCell,138,5,1,780,0)
elseif a._apply_type==a._cur_type then
a._apply_list=a._proxy:getApplyList()
b=a._apply_list
a._list_adapter:regUI(a._listview,LegionCrossServerApplyCell,138,5,1,780,0)
end
a._list_adapter:resetData(b)
a:updateTypeLayer()
a:updateImpeach()
end
S[7684]=function(a,b)
a.itemDb=b
local c={}
c[1]=b.com_atk
c[2]=b.angry_atk[1]
if b.quality>=12 then
c[2]=b.gildGold_skill or c[2]
elseif b.quality>=11 then
c[2]=b.trayGold_skill or c[2]
elseif b.quality>=10 then
c[2]=b.colorGold_skill or c[2]
elseif b.quality>=9 then
c[2]=b.purpleGold_skill or c[2]
elseif b.quality>=8 then
c[2]=b.darkGold_skill or c[2]
elseif b.quality>=7 then
c[2]=b.gold_skill or c[2]
end
a:addSkillItem(c)
end
S[7685]=function(a,b)if b.IsAtkWin==nil then return end a:_removeHeadImage()if b.IsAtkWin==1 then a.winUid=b.AtkUid a.loseUid=b.DefUid else a.winUid=b.DefUid a.loseUid=b.AtkUid end a.userData=g.mainData.superMapMapData.userData local c,d=a.userData:getUserData(a.winUid),a.userData:getUserData(a.loseUid)a.headImage1=a:getHeadImageByData(c.BaseUserInfo)a.headImage2=a:getHeadImageByData(d.BaseUserInfo)a.Image_left:addChild(a.headImage1)a.Image_right:addChild(a.headImage2)a.Label_left:setText(c.BaseUserInfo.RoleName)a.Label_right:setText(d.BaseUserInfo.RoleName)end
S[7686]=function(a,b)
if not b then
return
end
local c=a._rankDataMap[a.rankTabIndex]
if not c or not c[b]then
return
end
local d=c[b]
local e={}
e.uname=d.uname
e.utid=d.utid
e.guild_name=d.guild_name
e.fight_force=d.fight_force
e.level=d.level
e.htid=d.utid
e.vip=d.vip or 0
e.dress_id=d.dress_id
e.quality=d.quality
e.avatar_id=d.avatar_id or 0
e.title_id=d.title_id or 0
e.server_id=d.server_id or 0
e.cg_uid=d.cg_uid
e.points=d.points
e.pid=d.pid
return e
end
S[7687]=function(a,b)
local c=string.format(".S%s",a.extra.server_id%10000)
a.lb_name:setText(a.extra["uname"]..c)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.extra.quality or a.heroInfo["init_quality"])))
a.lb_level:setText(a.extra["level"])
a.lb_power:setText(a.extra["fight_force"])
a.lb_team:setText(a.extra["guild_name"])
a.vipNumber:setText(a.extra["vip"])
local d=g.mainData.userdata.uid~=a.uid
a.btn_invite:setVisible(d)
a.btn_arrangement:setVisible(d)
a.btn_chat:setVisible(d)
a:setUserHead()
end
S[7688]=function(a,b,c,d)
local e=a.smTiledMapIns:getItemByCityBuildId(b)[1]
local f=e:getMapCoorDto()
local h=a.smTiledMapIns:getItemByCityBuildId(c)[1]
local i=h:getMapCoorDto()
if b==c then
if h:isBigItem()then
local j=h:getTileObjectDto()
local k=j:getSubMapCoorDto()
local l={}
for m,n in ipairs(k)do
table.insert(l,n.coor)
end
return l
end
return{f.coor}
end
local o=g.tiledUtil:createRadiumRect(f.coor,i.coor,6)
local p,q=a.smTiledMapIns:getPath(f.coor,i.coor,o,d)
return p
end
S[7689]=function(a,b,c,d,e)if a["lb_num"..b]then a["lb_num"..b]:removeFromParentAndCleanup(true)a["lb_num"..b]=nil end local f=ccc3(0xce,0xba,0xad)local h=f if c<d then h=ccc3(0xfe,0x1a,0x0e)end local i={{type=1,text=c,color=h},{type=1,text="/"..d,color=f}}local j=g.richTextUtil:createRichTextFromTable(i)j:setAnchorPoint(ccp(0,.5))j:setPosition(ccp(e:getPosition()))local k=e:getParent()k:addChild(j)a["lb_num"..b]=j end
S[7690]=function(a)
a.panel=g.baseJsonUI:new("UI_hero_colorGold_attr2")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
for b=1,12 do
a["_lblLevel"..b]=a.panel:getUIByName("Label_attr_name"..b)
a["_lblItemName"..b]=a.panel:getUIByName("Label_attr_before"..(b>6 and b+1 or b))
a["_lblNum"..b]=a.panel:getUIByName("Label_attr_after"..(b>6 and b+1 or b))
end
a._lblItemName13=a.panel:getUIByName("Label_attr_before7")
a._lblNum13=a.panel:getUIByName("Label_attr_after7")
a._lblItemName14=a.panel:getUIByName("Label_attr_before14")
a._lblNum14=a.panel:getUIByName("Label_attr_after14")
end
S[7691]=function(a)
if a._data then
local b=a._data["is_all"]
local c=a._data["att_name"]
local d=a._data["att_num"]
local e=a._data["add_value"]
if c then
local f=g.databaseManager.affixReader:getAffixNameById(c)
if(a._data["is_spirit_add"])then
f=lang("hero_spirit_19")..f
end
if b then
f=lang("translate_1060")..f
end
a.label_att_name:setText(f.."：")
else
a.label_att_name:setText(" ")
end
if d then
a.label_at_num:setText(tostring(d))
else
a.label_at_num:setText(" ")
end
if e then
a.label_add_att:setText("+"..tostring(e))
else
a.label_add_att:setText(" ")
end
end
end
S[7692]=function(a)
local b=a._data.dbItem.frag_count
local c=a._data.num
a.bt_show:setTitleFontSize(28)
if c>=b then
if math.floor(c/b)>=2 then
a.bt_show:setTitleText(lang("zyl_bag_7"))
a.bt_show:setTitleFontSize(24)
else
a.bt_show:setTitleText(lang("zyl_bag_8"))
end
a.bt_show:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal_press.png")
a.lb_notenough:setVisible(false)
a:addArmature()
else
a.bt_show:setTitleText(lang("zyl_bag_9"))
a.bt_show:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal.png")
a.lb_notenough:setVisible(true)
a:removeArmature()
end
a.lb_num:setText(string.format("%s/%s",c,b))
end
S[7693]=function(a)
local b=a._selectedDto.id
if a._lastNextId==b then return end
a._lastNextId=b
a:_clearTitleImgMap()
if b then
local c=a._selectedDto.titleImgMap
if c and#c>0 then
if a._desParent then
a._titleImgContainer=Layout:create()
local d=0
for e,f in ipairs(c)do
local g,h,i=a:_createTitleImg(f)
a._titleImgContainer:addChild(g)
g:setPositionX(d)
g:setPositionY(-i/2)
d=d+h+2
end
d=(d-2)/2
a._desParent:addChild(a._titleImgContainer)
a._titleImgContainer:setPosition(ccp(a._desLblX-d,a._desLblY))
end
end
end
end
S[7694]=function(a)local b=a.arm.progress_level+1 local c=a.arm.dbItem.progress_item_cost[b]local d=a.arm.dbItem.progress_item_cost_number[b]if d[1]<=0 then return end local e=g.itemFactory:getRecord(c[1])if e.universal_awake_id==nil then return end local f=g.itemFactory:getRecord(e.universal_awake_id)local h=g.mainData.bagData:getNumByTempId(f.id)if h<=0 then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=f.id})return end g.moduleManager.open(g.panelNameConst.awakeExchange,{record=e,num=d[1],arm=a.arm})end
S[7695]=function(a,b)
local c=g.databaseManager.awakeColorGoldGiftReader:getRowById(a.gift)
a.imageIcon:loadTexture(string.format("%sjewelColorGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.colorGoldGifts[a.gift]or 0
a.labelLevel:setText(d.."/"..c.level)
a.labelName:setText(c.name)
local e,f=a.proxy:isAwakeCanAddGift(a.arm,a.gift)
a.labelTips:setText(f~=lang("translate_3126")and f or"")
a.labelCost:setText((e or f==lang("translate_3126"))and lang("translate_3127")..c.cost[d+1]or"")
a:updateGift(b)
a:updateLimit()
end
S[7696]=function(a,b)
local c=g.databaseManager.heroColorGoldGiftReader:getRowById(a.gift)
a.imageIcon:loadTexture(string.format("%sheroColorGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.heroInfo.colorGoldGifts[a.gift]or 0
a.labelLevel:setText(d.."/"..c.level)
a.labelName:setText(c.name)
local e,f=a.proxy:isCanAddColorGoldGift(a.heroInfo,a.gift)
a.labelTips:setText(f~=lang("translate_3126")and f or"")
a.labelCost:setText((e or f==lang("translate_3126"))and lang("translate_3127")..c.cost[d+1]or"")
a:updateGift(b)
a:updateLimit()
end
S[7697]=function(a,b)
local c=g.databaseManager.treasureColorGoldGiftReader:getRowById(a.gift)
a.imageIcon:loadTexture(string.format("%streasureColorGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.colorGoldGifts[a.gift]or 0
a.labelLevel:setText(d.."/"..c.level)
a.labelName:setText(c.name)
local e,f=a.proxy:isTreasureCanAddGift(a.arm,a.gift)
a.labelTips:setText(f~=lang("translate_3126")and f or"")
a.labelCost:setText((e or f==lang("translate_3126"))and lang("translate_3127")..c.cost[d+1]or"")
a:updateGift(b)
a:updateLimit()
end
S[7698]=function(a,b)
local c={}
if b.link then
for d,e in ipairs(b.link)do
local f=LinkDto:new({linkType=g.linkGuideConst.LINK_TYPE1,id=e})
table.insert(c,f)
end
end
if b.strongh_link then
for h,i in ipairs(b.strongh_link)do
local j=LinkDto:new({linkType=g.linkGuideConst.LINK_TYPE2,id=i})
table.insert(c,j)
end
end
a:sortCopy(c)
if b.hero_legend_link then
for k,l in ipairs(b.hero_legend_link)do
local m=LinkDto:new({linkType=g.linkGuideConst.LINK_TYPE3,id=l})
table.insert(c,m)
end
end
return c
end
S[7699]=function(a,b,c)
super.setData(a,b,c)
a.nameLab:setText(string.format("%s.S%d",a.data.name,a.data.server_id%10000))
a.lvLab:setText(b.level)
if b.guild_name==""then
a.guildLab:setText(lang("ui_2017"))
else
a.guildLab:setText(b.guild_name)
end
a.fcLab:setText(g.util.dealNumToWanStr(b.fight_force))
local d=HeadIcon:new()
local e={
utid=b.utid,
size=100,
quality=b.quality,
fashionId=b.dress_id
}
d:setData(e)
a._headIcon=d
if a._headIcon then
a.profileImg:addChild(a._headIcon)
end
end
S[7700]=function(a)
a._info_data=a._proxy:getInfoData()
if not a._info_data then
return
end
local b=g.mainData.legionCrossServerData:getGuildLevel()
a._lb_level:setText(tostring(b))
local c=a._info_data["member_num"]
a._lb_member:setText(c.."/")
local d=a._info_data["member_limit"]or 0
a._lb_limit:setText(tostring(d))
local e=a._info_data["leader_name"]or""
a._lb_guild_leader:setText(e)
local f=a._info_data["post"]or" "
local h=a._info_data["slogan"]or" "
a._input_post:setText(f)
a._input_slogan:setText(h)
a:updateGuildName()
a:updateGuildQQ()
a:updateBuildNum()
a:updateGuildIcon()
end
S[7701]=function(a)
a.btnAwake:setTitleText(lang("bag_awake"))
a.btnAwake:setTag(BagConsts.BUTTONAWAKE)
a.btnAwakeFragment:setTitleText(lang("bag_awake_fragment"))
a.btnAwakeFragment:setTag(BagConsts.BUTTONAWAKEFRAGMENT)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.btnAwake]=function()a:onBtnCallback()end
b[a.btnAwakeFragment]=function()a:onBtnCallback()end
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.btnAwake)
a:updateGridStatus()
end
S[7702]=function(a)
a.btnEquipment:setTitleText(lang("bag_equipment"))
a.btnEquipment:setTag(BagConsts.BUTTONEQUIP)
a.btnFragment:setTitleText(lang("bag_equipment_fragment"))
a.btnFragment:setTag(BagConsts.BUTTONFRAGMENT)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xff,0xc8,0x5c),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.btnEquipment]=function()a:onBtnCallback()end
b[a.btnFragment]=function()a:onBtnCallback()end
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.btnEquipment)
a:updateGridStatus()
end
S[7703]=function(a)
a.btnGod:setTitleText(lang("ui_1794"))
a.btnGod:setTag(BagConsts.BUTTONGOD)
a.btnGodFragment:setTitleText(lang("ui_1795"))
a.btnGodFragment:setTag(BagConsts.BUTTONGODFRAGMENT)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.btnGod]=function()a:onBtnCallback()end
b[a.btnGodFragment]=function()a:onBtnCallback()end
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.btnGod)
a:updateGridStatus()
end
S[7704]=function(a)
a.btnPet:setTitleText(lang("bag_pet"))
a.btnPet:setTag(BagConsts.BUTTONPET)
a.btnPetFragment:setTitleText(lang("bag_pet_fragment"))
a.btnPetFragment:setTag(BagConsts.BUTTONPETFRAGMENT)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.btnPet]=function()a:onBtnCallback()end
b[a.btnPetFragment]=function()a:onBtnCallback()end
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.btnPet)
a:updateGridStatus()
end
S[7705]=function(a)
a.btnTreasure:setTitleText(lang("bag_treasure"))
a.btnTreasure:setTag(BagConsts.BUTTONTREASURE)
a.btnTreasureFragment:setTitleText(lang("bag_treasure_fragment"))
a.btnTreasureFragment:setTag(BagConsts.BUTTONTREASUREFRAGMENT)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.btnTreasure]=function()a:onBtnCallback()end
b[a.btnTreasureFragment]=function()a:onBtnCallback()end
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.btnTreasure)
a:updateGridStatus()
end
S[7706]=function(a)
a.layout=g.baseJsonUI:new("UI_collection_detail")
a:addWidget(a.layout)
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
a._button_next=a.layout:getUIByName("Button_next")
a._button_next:setVisible(false)
a._panel_lh=a.layout:getUIByName("Panel_lh")
a._panel_lh:setScale(0.75)
a.label_title=a.layout:getUIByName("Label_title")
a.label_content=a.layout:getUIByName("Label_content")
a.listView=a.layout:getUIByName("ListView_attr")
a.listView:setPositionX(a.listView:getPositionX()-45)
g.util.addLabelStrokeHex(a.label_title,"000000")
g.util.addLabelStrokeHex(a.label_content,"000000")
end
S[7707]=function(a)
a.panel=g.baseJsonUI:new("UI_Contest_scoreReport_item")
a:addChild(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())
a.Label_success_name=a.panel:getUIByName("Label_success_name")
a.Image_playerIcon1=a.panel:getUIByName("Image_playerIcon1")
a._heroIcon1=BaseHeroIcon:new()
a.Image_playerIcon1:addChild(a._heroIcon1)
a._heroIcon1:setPosition(ccp(-40,-40))
a.Label_fail_name=a.panel:getUIByName("Label_fail_name")
a.Image_playerIcon2=a.panel:getUIByName("Image_playerIcon2")
a._heroIcon2=BaseHeroIcon:new()
a.Image_playerIcon2:addChild(a._heroIcon2)
a._heroIcon2:setPosition(ccp(-40,-40))
end
S[7708]=function(a)
if a._shopType==g.shopConst.SHOP_TYPE_SOUL then
if g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_SOUL)then return true end
if g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_TREASURE)then return true end
elseif a._shopType==g.shopConst.SHOP_TYPE_AWAKE then
if g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_AWAKE)then return true end
elseif a._shopType==g.shopConst.SHOP_TYPE_PET then
if g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_PET)then return true end
elseif a._shopType==g.shopConst.SHOP_TYPE_GOD_ANIMAL then
if g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_GOD_ANIMAL)then return true end
elseif a._shopType==g.shopConst.SHOP_TYPE_GEM then
if g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_GEM)then return true end
end
return false
end
S[7709]=function(a)
if a._shopType==g.shopConst.SHOP_TYPE_SOUL then
if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_SOUL)then return true end
if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_TREASURE)then return true end
elseif a._shopType==g.shopConst.SHOP_TYPE_AWAKE then
if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_AWAKE)then return true end
elseif a._shopType==g.shopConst.SHOP_TYPE_PET then
if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_PET)then return true end
elseif a._shopType==g.shopConst.SHOP_TYPE_GOD_ANIMAL then
if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_GOD_ANIMAL)then return true end
elseif a._shopType==g.shopConst.SHOP_TYPE_GEM then
if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_GEM)then return true end
end
return false
end
S[7710]=function(a)
local b={}
b["Button_buy"]=
function()
if a.tmpData.cost>g.mainData.userdata.gold then
local b={
cancelCb=nil,
sureCb=function()g.moduleManager.open(g.panelNameConst.vipPanel)end,
tip1=lang("world_team_23"),
tip2=lang("translate_930"),
cancelBtnText=lang("ui_560"),
sureBtnText=lang("ui_1880")
}
g.moduleManager.open(g.panelNameConst.vipNotEnoughPanel,b)
else
a.confirmHandler(a.tmpData.addNum,a.tmpData.cost)
end
end
b["Button_cancel"]=
function()
a:close()
end
b["Button_add10"]=
function()
a:addTen()
end
b["Button_reduce10"]=
function()
a:reduceTen()
end
return b
end
S[7711]=function(a)local b={}local c=a._arm.progress_attrMap local d=false if a._cur_level>=a._limit_level then d=true end if c and#c>0 then for e,f in pairs(c)do if f and"table"==type(f)then local h={}h.att_name=f[1]h.att_num=g.databaseManager.affixReader:getShowValue(f[1],f[2])local i=f[3]if i and not d then local j=i-f[2]h.add_value=g.databaseManager.affixReader:getShowValue(f[1],j)end table.insert(b,h)end end end if a._list_adapter then a._list_adapter:resetData(b)end end
S[7712]=function(a,b)
a.mapObjectsDto=b
local c=a._map:getTileObjectsConfigs()
a.bigBuildDto=MapObjectsDto:new()
local d=c:count()
for e=0,c:count()-1 do
local f=c:objectAtIndex(e)
local g,h,i=a._map:parseObjectConfig(f)
local j=MapCoorDto:new(g,nil)
local k=TileObjectDto:new(j,h,i)
if k:isBigItemConfig()then
local l=MapCoorDto:new(g,nil)
local m=TileObjectDto:new(l,h,i)
a.bigBuildDto:insertTileObject(m)
end
if not k:canInterface()and not k:isServerObject()then
a.mapObjectsDto:insertTileObject(k)
end
end
end
S[7713]=function(a,b)
if not a.attr_add then return end
local c=CCArray:create()
c:addObject(CCDelayTime:create(b/60))
c:addObject(CCCallFunc:create(function()a.panel_add:setVisible(true)end))
c:addObject(CCSpawn:createWithTwoActions(CCFadeIn:create(7/60),CCMoveBy:create(7/60,ccp(0,55))))
c:addObject(CCMoveBy:create(5/60,ccp(0,-22)))
c:addObject(CCMoveBy:create(3/60,ccp(0,7)))
c:addObject(CCCallFunc:create(function()a:playLabelRoll()end))
a.panel_add:runAction(CCSequence:create(c))
end
S[7714]=function(a,b,c,d)
if(b)then
a._itemTemp[c]=(a._itemTemp[c]or 0)+1
if not a._indexTemp[c]then
a._indexTemp[c]={}
end
table.insert(a._indexTemp[c],d)
else
a._itemTemp[c]=(a._itemTemp[c]or 0)-1
if a._itemTemp[c]<=0 then
a._itemTemp[c]=nil
a._indexTemp[c]=nil
else
local e=0
for f,g in pairs(a._indexTemp[c])do
if g==d then
e=f
break
end
end
if e>0 then
table.remove(a._indexTemp[c],e)
end
end
end
end
S[7715]=function(a,b,c,d,e)
local f=g.mainData.heroFormationData.godAnimalData[d]
if f then
f:unbindFormation()
end
c:bindFormation(true)
local h=c.unionInfo:updateUnionState()
c:unbindFormation()
c:bindFormation()
c:setIndex(d)
local i=g.mainData.heroFormationData:setGodAnimalData(c,d)
g.mainData.heroFormationData.godAnimalData[d].isNew=false
if e then
e()
end
g.tipsManager:showAttributeChangeTips({["union"]=h,["gap"]=-50})
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.FORMATION_GODANIMAL_CHG_OK,b)
AudioEngine.playEffectByID(c["dbItem"].default_sound)
if i then
g.alertSuspend:showAlert(lang("translate_1249"))
end
end
S[7716]=function(a)
a._panel=g.baseJsonUI:new("UI_babelTower_buyNum")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_num=a._panel:getUIByName("Label_num")
a._lb_cost=a._panel:getUIByName("Label_cost")
a._panel:getUIByName("Label_content2"):setText(string.format(lang("world_team_15"),a._left_buy_num))
local b=a._panel:getUIByName("Label_content1")
b:setText(lang("translate_949"))
a._panel:getUIByName("Button_confirm"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a._panel:getUIByName("Button_cancel"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
end
S[7717]=function(a)
a._panel=g.baseJsonUI:new("UI_godAnimal_tower_buy")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_num=a._panel:getUIByName("Label_num")
a._lb_cost=a._panel:getUIByName("Label_cost")
a._panel:getUIByName("Label_content2"):setText(string.format(lang("world_team_15"),a._left_buy_num))
local b=a._panel:getUIByName("Label_content1")
b:setText(lang("translate_949"))
a._panel:getUIByName("Button_confirm"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a._panel:getUIByName("Button_cancel"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
end
S[7718]=function(a)
a._panel=g.baseJsonUI:new("UI_world_team_buyNum")
a:addWidget(a._panel)
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._lb_num=a._panel:getUIByName("Label_num")
a._lb_cost=a._panel:getUIByName("Label_cost")
a._panel:getUIByName("Label_content2"):setText(string.format(lang("world_team_15"),a._left_buy_num))
local b=a._panel:getUIByName("Label_content1")
b:setText(lang("translate_949"))
a._panel:getUIByName("Button_confirm"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a._panel:getUIByName("Button_cancel"):enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
end
S[7719]=function(a)local b=a._panel:getUIByName"Image_light"local c=a._panel:getUIByName"Image_light2"local d=UIEffectUtil:playArmature("baowuhecheng_fazhen_1",nil,ccp(0,0),0,b)d:setScale(.55)local e=UIEffectUtil:playArmature("baowuhecheng_languang_1",nil,ccp(0,0),0,b)e:setScale(.8)local f=UIEffectUtil:playArmature("baowuhecheng_fazhen_1",nil,ccp(0,0),0,c)f:setScale(.55)local h=UIEffectUtil:playArmature("baowuhecheng_languang_1",nil,ccp(0,0),0,c)h:setScale(.8)a._arrow_armature=UIEffectUtil:playArmature("zhihuanjiantou",nil,ccp(g.config.design_w*.5,200),0,a._panel_awake)end
S[7720]=function(a,b)
local c=function(b,c)
if b==""then
g.alertSuspend:showAlert(lang("legion_map_14"))
else
local d={}
d["fightReport"]=b
d["myInfo"]={name=a.AtkData.RoleName,
fc=a.AtkData.Power,
htid=a.AtkData.UtID,
quality=a.AtkData.Quality
}
d["oppoInfo"]={name=a.DefData.RoleName,
fc=a.DefData.Power,
htid=a.DefData.UtID,
quality=a.DefData.Quality
}
g.battleManager:creatFight(g.fightConst.COPY_FRIEND,d)
end
end
g.network:sendMsg(g.netConst.CS_BATTLE_GETRECORD,function(a)c(a,b)end,{b.fightReportId})
end
S[7721]=function(a,b,c)
a._list_Offset=a._list_Offset+a._add_one_limit
local d={}
local e={}
if b["rank"]then
for f,g in pairs(b["rank"])do
local h=tonumber(f)
local i=RanklistListItemDto:new()
i:parseData(g,h,h,a.tabIndex)
a._dataMap[a.tabType][a.tabIndex][h]=i
table.insert(d,i)
end
table.sort(a._dataMap[a.tabType][a.tabIndex],a.sortRankData)
table.sort(d,a.sortRankData)
for j,k in ipairs(d)do
table.insert(e,a:_compoundRecordData(k))
end
end
c(e)
end
S[7722]=function(a,b,c)
local d,e=b:getPosition()
local f=b:getSize()
local h=b:getParent():convertToWorldSpace(ccp(d,e))
if c then
h=b:getParent():convertToWorldSpace(ccp(d+f.width/2,e-f.height/2))
end
h=g.util:adapterPosition(h,false)
if a._guideDto.isLock then
g.guideUIManager:lockScreen(h,f.width/2,f.height/2)
if a._guideDto.isBlackBg then
g.guideUIManager:setBlack(h,f.width/2,f.height/2)
end
end
g.guideUIManager:showGuideFrame(h,f.width/2,f.height/2)
end
S[7723]=function(a,b,c)
local d=b["record"]["prototype"]
local e=b["record"]["id"]
local f,h,i=g.mainData.heroFormationData:getHtidList()
local j=nil
if(a.type==TYPE_ON_FORMATION)then
f[a.pos]=d
i[a.pos]=e
j=HeroUtil:getFormationAddUnionNum(f,h,d,i)
elseif(a.type==TYPE_PARTNER or a.type==TYPE_BUDDY)then
h[a.pos]=d
j=HeroUtil:getParinerAddUnionNum(f,h,d,i)
end
local k=nil
if(a.type==TYPE_ON_FORMATION)then
k=HeroUtil:getAuraAddNumByHtid(e)
end
local l={b,j,k}
table.insert(c,l)
end
S[7724]=function(a,b,c,d)
local e=a.titleData[c]
local f,h=AttrCalculateUtil:getTotalFc()
e.time=g.timeManager:getServerTime()
if e.titleCData.is_infinite==0 then
e.data=0
end
g.attrUtil:addAttrs(a.attrMap,e.titleCData.open_attr)
if d then
d()
end
local i,j=AttrCalculateUtil:getTotalFc()
a.redPoints[e.titleCData.type]:refreshState()
sendNotification(g.noteConst.PLAYER_TITLE_REDP_CHG)
sendNotification(g.noteConst.PLAYER_TITLE_ACTIVATE_ATTR_CHG)
local k=AttrCalculateUtil:getAttrMapDis(h,j,{1,9,4,5})
g.tipsManager:showAttributeChangeTips({["attr"]=k,["gap"]=-50})
FormationTipUtil:showFcTip()
end
S[7725]=function(a,b,c,d)
local e={}
local f=ChatUtil:t_toMultiTxtTable(b)
local h=ChatUtil:getFixedLengthTextTb(f,a.char_limit*2+30)
for i,j in ipairs(h)do
if j.type==1 then
local k={
type=RichTextConst.TYPE_ADV_TEXT,
text=j.cont
}
table.insert(e,k)
elseif j.type==2 then
local l={
type=RichTextConst.TYPE_CUSTOM,
node=g.richTextUtil:createExpressionById(j.cont,26)
}
table.insert(e,l)
end
end
local m={fontSize=26,color=c,isStroke=false,StrokeColor=d,StrokeSize=1}
local n=g.richTextUtil:createRichTextFromTable(e,nil,m)
return n
end
S[7726]=function(a,b,...)
super.ctor(a,b,...)
a.iconQuality=ImageView:create()
a.iconQuality:ignoreContentAdaptWithSize(false)
a:addChild(a.iconQuality)
a.icon=ImageView:create()
a.icon:ignoreContentAdaptWithSize(false)
a:addChild(a.icon)
a.lblIconNum=Label:create()
a.lblIconNum:setFontSize(20)
a.lblIconNum:setColor(ccc3(0xff,0xff,0xff))
a.lblIconNum:setAnchorPoint(CCPoint(1,0))
a.lblIconNum:setTextHorizontalAlignment(1)
a.lblIconNum:setText(" ")
a:addChild(a.lblIconNum)
g.util.addLabelStroke(a.lblIconNum,ccc3(0,0,0))
a._iconSize=g.itemIconSizeTypeConst.ITEM_ICON_TYPE_80
end
S[7727]=function(a)a._country_armature=a:removeCountryEffect(a._country_armature)local b=a:getEffectNameByCountry(a._data)local c=ccp(a.pl_country:getPosition())local d=ccp(0,-30)a._country_armature=UIEffectUtil:playArmature(b,nil,d,1,a.pl_country,1)a._country_armature:setScale(1)a._country_armature:setAnchorPoint(CCPoint(.5,0))a._country_armature:setPosition(d)a._guang_armature=a:removeCountryEffect(a._guang_armature)local e=a:getGuangNameByCountry(a._data)local f=ccp(d.x,-30)a._guang_armature=UIEffectUtil:playArmature(e,nil,f,0,a.pl_country,0)a._guang_armature:setScale(1)end
S[7728]=function(a)
a:updateHeadLayer()
a:upDateScore(a._roundTest)
local b=a._my_user_info["fight_force"]or 0
a._lb_my_force:setText(b)
local c=a._enemy_user_info["fight_force"]or 0
a._lb_enemy_force:setText(c)
a._lb_my_name:setText(a._my_user_info["uname"])
a._lb_enemy_name:setText(a._enemy_user_info["uname"])
a._lb_my_vip:setText(a._my_user_info["vip"])
a._lb_enemy_vip:setText(a._enemy_user_info["vip"])
a._lb_my_level:setText(string.format("%s%s",a._my_user_info["level"],lang("act_star_lv")))
a._lb_enemy_level:setText(string.format("%s%s",a._enemy_user_info["level"],lang("act_star_lv")))
a._roundTest=a._roundTest+1
end
S[7729]=function(a)
if not a._running then
return
end
if a._curIndex>a._pathSize then
a._running=false
if a.onDone then
a.onDone()
end
return
end
local b=a._curIndex
local c=a.path[b]
local d=a._worldPath[b]
if not d then
a._curIndex=b+1
a:_runNext()
return
end
local e=a:_calcDuration(d)
local function f()
if a.onStep then
a.onStep(c,b)
end
a._curIndex=b+1
a:_runNext()
end
a.playerSp:stopAllActions()
local g=cc.Sequence:create(cc.MoveTo:create(e,d),cc.CallFunc:create(f))
a.playerSp:runAction(g)
end
S[7730]=function(a)
local b=a.heroInfo:getMotionId()
a:loadHeroRes(b)
local c=a.heroInfo:getIsDress()
local d=a.heroInfo["record"]["spine_effect"]
local e=a.heroInfo:getMotionEffect()
if a.heroInfo.isProtagonist then
e=g.databaseManager.heroModelReader:getRowById(b)["motion_effect"]
end
if c then
d=nil
end
local f={type=g.modelConst.MT_NPC,motion_id=b,npcData={},is_scale=a.heroInfo["record"]["is_scale"],body_effect=d,motion_effect=e}
a.armature=g.actionDisplayManager:creatActionSprite(f)
a.armature:setPosition(ccp(165,12))
a.armature:setScale(1.25)
a.panel_hero:addNode(a.armature)
end
S[7731]=function(a,b,c)
local d=Label:create()
d:setFontSize(22)
d:setColor(ccc3(0xce,0xba,0xad))
d:setAnchorPoint(ccp(0,0))
d:setPositionX(0)
local e=Label:create()
e:setFontSize(22)
e:setColor(ccc3(0xFF,0xFF,0xFF))
e:setAnchorPoint(ccp(0,0))
d:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
e:setText(g.databaseManager.affixReader:getShowValue(b,c))
local f=Layout:create()
f:setSize(CCSizeMake(200,30))
f:addChild(d)
e:setPositionX(100)
f:addChild(e)
return f
end
S[7732]=function(a,b,c)
local d=Label:create()
d:setFontSize(22)
d:setColor(ccc3(0xce,0xba,0xad))
d:setAnchorPoint(ccp(0,0))
d:setPositionX(0)
local e=Label:create()
e:setFontSize(22)
e:setColor(ccc3(0xFF,0xFF,0xFF))
e:setAnchorPoint(ccp(0,0))
d:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
e:setText(g.databaseManager.affixReader:getShowValue(b,c))
local f=Layout:create()
f:setSize(CCSizeMake(200,30))
f:addChild(d)
e:setPositionX(140)
f:addChild(e)
return f
end
S[7733]=function(a)
a.attrMap={}
a.attrAllMap={}
a.attrMapShow={}
local b={}
for c,d in ipairs({{109},{111},{114},{115}})do
local e=d[1]
local f={e,a:_calculateAttrBase(e,a.reinforce_level,a.progress_level)}
table.insert(a.attrMap,f)
b[e]=(b[e]or 0)+f[2]
end
a.attrMapShow=g.attrUtil:getAttrList(b)
table.sort(a.attrMapShow,function(a,b)
return math.abs(a[1]-111)<math.abs(b[1]-111)
end)
a:_calculateGiftAttr()
end
S[7734]=function(a)
local b=a.cityDbReader.city_name
local c=lang("ui_4195")
a.Label_cityInfo:setColor(ccc3(255,255,255))
if a.itemData:isOccupied()then
local d=a.guildsData:getGuildInfoById(a.itemData.GuildId)
local e=d.GuildName or""
local f=d.ServerId%10000 or""
c=string.format("%s[s%s]",e,f)
if a.itemData.GuildId==a.userData.userSelfInfo.BaseUserInfo.GuildId then
a.Label_cityInfo:setColor(ccc3(255,252,0))
end
end
local g=a.itemData.BuildHP
local h=a.itemData:getDb().build_blood
local i=string.format("%s\n%s\n%s/%s",b,c,g,h)
a.Label_cityInfo:setText(i)
end
S[7735]=function(a)
local b=g.baseJsonUI:new("UI_ploy_chooseItem")
b:addEvent(a:createEventTable())
b:addTouchBeginSoundMap(a:createTabSound())
a:addChild(b)
a.label_name=b:getUIByName("Label_name")
a.label_level=b:getUIByName("Label_level")
a.label_hero=b:getUIByName("Label_hero")
a.label_skill_des=b:getUIByName("Label_skill_name")
a.image_bg=b:getUIByName("Image_bg")
a.image_frame=b:getUIByName("Image_frame")
a.button_equip=b:getUIByName("Button_equip")
a.button_equip:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.button_tihuan=b:getUIByName("Button_tihuan")
a.button_tihuan:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.image_frame:setTouchEnabled(true)
end
S[7736]=function(a)
local b={}
local c={}
local d={}
if(a.heroItems)then
for e,f in pairs(a.heroItems)do
table.insert(c,f)
end
end
if(a.bagItems)then
for g,h in pairs(a.bagItems)do
table.insert(d,h)
end
end
local i=ListViewTitleDto:new()
i:setData(lang("hero_spirit_16"))
table.insert(b,i)
for j,k in ipairs(d)do
table.insert(b,k)
end
local l=ListViewTitleDto:new()
l:setData(lang("hero_spirit_17"))
table.insert(b,l)
for m,n in ipairs(c)do
table.insert(b,n)
end
return b
end
S[7737]=function(a,b)
a._buy_num=b
if a._buy_num>a._left_buy_num then
a._buy_num=a._left_buy_num
end
if a._buy_num<0 then
a._buy_num=0
end
local c=0
local d=a._proxy:getHaveBuyTimes()
local e=d+1
local f=e+a._buy_num-1
for h=e,f do
c=c+a._proxy:getCostBuyTimes(h)
end
a._all_cost=c
local i=g.mainData.userdata:getGoldRecharge()
if a._all_cost>i then
a._lb_cost:setColor(ccc3(0xff,0x1e,0x1e))
else
a._lb_cost:setColor(ccc3(0xff,0xf8,0xd0))
end
a._lb_num:setText(a._buy_num)
a._lb_cost:setText(a._all_cost)
end
S[7738]=function(a,b,c)
local d=Label:create()
d:setFontSize(22)
d:setColor(ccc3(0xff,0xc8,0x5c))
d:setAnchorPoint(ccp(0,0))
d:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
local e=Label:create()
e:setFontSize(22)
e:setColor(ccc3(0xff,0xff8,0xd0))
e:setAnchorPoint(ccp(0,0))
e:setText(string.format("  +%s",g.databaseManager.affixReader:getShowValue(b,c)))
local f=Layout:create()
f:setSize(CCSizeMake(100,30))
f:addChild(d)
e:setPositionX(50)
f:addChild(e)
return f
end
S[7739]=function(a,b,c,d,e)
if(b=="ok")then
if ArmConst.isArm(d.type)or ArmConst.isAwake(d.type)or ArmConst.isTreasure(d.type)or ArmConst.isPet(d.type)then
local f=d["dbItem"]["colorGold_cost_coin"]
g.mainData.userdata:delCopper(f)
d:colorGoldLevelUp()
end
if(d:isColorGoldMax())then
if d.formationPos then
local h=g.mainData.heroFormationData:updateArmUnionState(d.formationPos)
g.tipsManager:showAttributeChangeTips({["union"]=h,["gap"]=-50})
end
sendNotification(g.noteConst.ARM_TO_GOLD_OK,d)
d:initSuit()
d:setColorGoldGifts(d.colorGoldGifts)
end
if(e)then
e()
end
end
end
S[7740]=function(a,b,c,d,e)
if(b=="ok")then
if ArmConst.isArm(d.type)or ArmConst.isAwake(d.type)or ArmConst.isTreasure(d.type)or ArmConst.isPet(d.type)then
local f=d["dbItem"]["trayGold_cost_coin"]
g.mainData.userdata:delCopper(f)
d:trayGoldLevelUp()
end
if(d:isTrayGoldMax())then
if d.formationPos then
local h=g.mainData.heroFormationData:updateArmUnionState(d.formationPos)
g.tipsManager:showAttributeChangeTips({["union"]=h,["gap"]=-50})
end
sendNotification(g.noteConst.ARM_TO_GOLD_OK,d)
d:initSuit()
d:setTrayGoldGifts(d.trayGoldGifts)
end
if(e)then
e()
end
end
end
S[7741]=function(a)
a._curState=2
a._button_moredown:setVisible(false)
local b=CCArray:create()
for c=1,10 do
local d=CCCallFunc:create(function()
local b=a._panel_cut:getSize()
a._panel_cut:setSize(CCSize(b.width,b.height+47))
a._panel_cut:setPositionY(a._panel_cut:getPositionY()-47)
end)
b:addObject(d)
b:addObject(CCDelayTime:create(2/60))
end
local e=CCCallFunc:create(function()
a._button_moreup:setVisible(true)
end)
b:addObject(e)
a._panel_cut:runAction(CCSequence:create(b))
local f=a._curSizeHeight/a._totalSizeHeight*100
a._listView_morecontent:jumpToPercentVertical(f)
end
S[7742]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_click_build_cell2_2")
a:addChild(a.panel)
a.Image_tishi=a.panel:getUIByName("Image_tishi")
a.Image_tx=a.panel:getUIByName("Image_tx")
a.Label_geren_name=a.panel:getUIByName("Label_geren_name")
a.Label_juntuan_name=a.panel:getUIByName("Label_juntuan_name")
a.Label_zhanli_num=a.panel:getUIByName("Label_zhanli_num")
a.Label_tili_num=a.panel:getUIByName("Label_tili_num")
a.Image_zhuangtai=a.panel:getUIByName("Image_zhuangtai")
a.Image_zhuangtai2=a.panel:getUIByName("Image_zhuangtai2")
a.Button_fight=a.panel:getUIByName("Button_fight")
a.Label_tips=a.panel:getUIByName("Label_tips")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[7743]=function(a,b)
local c=g.databaseManager.armColorGoldGiftReader:getRowById(a.gift)
a.imageIcon:loadTexture(string.format("%sarmColorGold/%s.png",g.resPathConst.Icon,c.icon))
local d=a.arm.colorGoldGifts[a.gift]or 0
a.labelLevel:setText(d.."/"..c.level)
a.labelName:setText(c.name)
local e,f=a.proxy:isArmCanAddGift(a.arm,a.gift)
a.labelTips:setText(f~=lang("translate_3126")and f or"")
a.labelCost:setText((e or f==lang("translate_3126"))and lang("translate_3127")..c.cost[d+1]or"")
a:updateGift(b)
a:updateLimit()
a:updateLimit1()
end
S[7744]=function(a,b,c)
super.ctor(a)
a._proxy=LegionCrossFreightProxy:ins()
a._dataClass=g.mainData.legionCrossFreightData
a._tempWidgetTable={}
a._carriageTable={}
a._type=c.type
a._listView=nil
a._curQuality=1
a._refreshCost=0
a._tempInfo=nil
a._resourcesUI=nil
a._tempInfo=a._dataClass:getTempNewCartInfo(a._type)
if a._tempInfo==nil then
a._tempInfo=a._dataClass:initTempNewCartInfo(a._type)
end
a._tempInfo.id=c.id
a._tempInfo.cart_tid=c.cart_tid
a._dataClass._newCartQuality[a._type]=c.cart_tid-(a._type-1)*5
a._dataClass._curTempNewCartType=a._type
a:dataReady()
end
S[7745]=function(a,b,c)
local d=Label:create()
d:setFontSize(22)
d:setColor(ccc3(0xff,0xc8,0x5c))
d:setAnchorPoint(ccp(0,0))
d:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
local e=Label:create()
e:setFontSize(22)
e:setColor(ccc3(0xff,0xf8,0xd0))
e:setAnchorPoint(ccp(0,0))
e:setText(g.databaseManager.affixReader:getShowValue(b,c))
local f=Layout:create()
f:setSize(CCSizeMake(100,24))
f:addChild(d)
e:setPositionX(d:getSize().width+5)
f:addChild(e)
return f
end
S[7746]=function(a,b,c)
local d=g.databaseManager.currentConfigReader:getBuyTokenCost()
if g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,d,true)then
local e=function(b)
local e=b["id"]
local f=b["num"]
local g=d*f
a._proxy:sendBuyToken(e,f,g,c)
end
local f=g.mainData.bagData:getNumByTempId(b)
local h={}
h[1]=g.priceTypeConst.ITEM
h[2]=b
h[3]=f
g.moduleManager.open(g.panelNameConst.batchBuyPanel,{id=b,rewardData=h,canBuyNum=-1,
priceType=g.priceTypeConst.GOLD,priceNum=d,sureCb=e,notLimit=true})
end
end
S[7747]=function(a)if g.mainData.userdata.utid==a._lastUtid then return end a._lastUtid=g.mainData.userdata.utid a:_clearHeroArmature()local b=g.mainData.herosData:getMajorHeroInfo()local c=b:getLihuiId()if c then a._heroArmature=g.spineSpriteManager:getLihuiSprite(c)a._spinePanel:addChild(a._heroArmature)a._heroArmature:setScale(1.2*1.1)else b=g.databaseManager.heroReader:getRowById(g.mainData.userdata.utid)local d={type=g.modelConst.MT_NPC,motion_id=b.motion_id,npcData={},is_scale=b.is_scale}a._heroArmature=g.actionDisplayManager:getActionSprite(d)a._spinePanel:addNode(a._heroArmature)a._heroArmature:setScale(1.5)end end
S[7748]=function(a)
local b=a:getDbData()
local c=a:getNetData()
local d=a._curDay
local e=c["level"]or g.mainData.userdata.level
local f=d%#b:getAllIds()
local h=b:getRowById(f+1)
local i=a:getGradeByLevelAndArray(h["lv_range"],e)
local j={}
if a.rechargeLV[i]then
for k,l in ipairs(a.rechargeLV[i])do
local m=string.format("recharge_reward_%s",l)
local n=h[m]
j[k]=n
end
end
local o={charge_require=h["charge_require"],reward=j,recharge_num=h["recharge_num"],ware_buy_type=h["ware_buy_type"],discount=h["discount"]}
return o
end
S[7749]=function(a,b)
if not b then
return
end
local c=a._rankDataMap[a.rankTabIndex]
if not c or not c[b]then
return
end
local d=c[b]
local e={}
e.uname=d.uname
e.utid=d.utid
e.guild_name=d.guild_name
e.fight_force=d.fight_force
e.level=d.level
e.htid=d.utid
e.vip=d.vip or 0
e.dress_id=d.dress_id
e.quality=d.quality
e.avatar_id=d.avatar_id or 0
e.title_id=d.title_id or 0
e.server_id=d.server_id or 0
e.cg_uid=d.cg_uid
e.points=d.points
e.pid=d.pid
e.duration=d.duration
return e
end
S[7750]=function(a,b)
if#b<=10 then
return b
end
local c={}
local d={}
for e,f in ipairs(b)do
if f[1]==g.priceTypeConst.ITEM then
local h=g.itemFactory:getItemTypeByTid(f[2])
local i=g.itemFactory:getRecord(f[2]).quality
if(g.itemConsts.ITEM_TYPE_ARM==h or g.itemConsts.ITEM_TYPE_PET==h)and i>=g.itemQualityConst.ITEN_QUALITY_ORANGE then
table.insert(c,f)
else
table.insert(d,f)
end
else
table.insert(d,f)
end
end
for j=1,#c do
local k=math.random(10-#c)
table.insert(d,k,c[j])
end
return d
end
S[7751]=function(a)if a._is_play_effect then return end if not a._lst_send_success or not a._bag_is_update then return end if a._arm:isReinforceLimit()then g.alertSuspend:showAlert(lang"arm_strength_limit_level_tip")return end local b=g.mainData.bagData:getNumByTempId(181001)+g.mainData.bagData:getNumByTempId(181002)if b>0 then a._proxy.baoWuMatrialMap={}a._proxy.baoWuMatrialIndex={}a:clearMaterial()a:refreshStrengthButton()g.moduleManager.open(g.panelNameConst.baoWuQuickStrengthPanel,{arm=a._arm,cb=function(...)a._lst_send_success=nil a._bag_is_update=nil a._quick_levelup=true end})else local c=181001 g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=c})end end
S[7752]=function(a)
local b={}
b["Button_sign"]=function()
a._proxy:getSignRewardRequest(a.data.sign_day)
end
b["Button_busign"]=function()
local b=function(b)
a._proxy:getSignRewardRequest(a.data.sign_day)
end
local c=a._dataClass._webConfigData.sign_spend[1]
local d={
cancelCb=nil,
sureCb=b,
tip1=string.format(lang("translate_4157"),c[3]),
spendNum=c[3],title=lang("prompt"),
cancelBtnText=lang("cancel"),
sureBtnText=lang("ok"),
typeId=1
}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,d)
end
b["Button_jxsign"]=function()
a._proxy:getSignAdvancedRewardRequest(a.data.sign_day)
end
return b
end
S[7753]=function(a)
local b={}
b["type"]=g.superMapConst.MAP_ACT_INFO.ENEMYATTACK_TYPE
local c=a.userData.userSelfInfo.BaseUserInfo.GuildId
local d=a:getItemsData()
local e=d:getCityBuildIDsByGuildId(c)
local f={}
for h,i in ipairs(e)do
f[i]=true
end
local j={}
for k,l in ipairs(a.userData:getAllUserListData())do
if l.BaseUserInfo.GuildId~=c and l.BaseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_MARCH then
if f[l.BaseUserWarInfo.BaseMarch.TargetBuildId]then
local m=a.guildsData:getGuildInfoById(l.BaseUserInfo.GuildId)
table.insert(j,{userInfo=l,guildInfo=m})
end
end
end
b["listData"]=j
return b
end
S[7754]=function(a,b)local c=g.mainData.heroFormationData:getArmInfo(a.currentPosition):getArm(b)local d,e=FormationUtil:getToFitArms(b)local f={a.currentPosition,d,e,c,type=b,source_panel="FormationDetailView"}if c==nil then if#d>0 or#e>0 then a:_nextGuideStep()g.moduleManager.open(g.panelNameConst.armSelect,f)else a:showArmGuide(b)end else a:_nextGuideStep()local h=false if a.armStateMap then h=a.armStateMap[b]end f.isShowRedPoint=h g.moduleManager.open(g.panelNameConst.armExtMain,{c,nil,bagArms=d,heroArms=e,show_change=true,show_page=true,isShowRedPoint=h})end end
S[7755]=function(a,b)
local c={}
local d,e=a:rebornPet(b)
local f={}
for h,i in pairs(e)do
if g.itemFactory:getItemTypeByTid(h)==g.itemConsts.ITEM_TYPE_PET then
f[h]=i
else
table.insert(c,{g.priceTypeConst.ITEM,h,i})
end
end
local j=a:refineryPetGetReward(f)
d=d+(j[g.priceTypeConst.COPPER]or 0)
if d>0 then
table.insert(c,{g.priceTypeConst.COPPER,0,d})
end
local k=j[g.priceTypeConst.PET_COIN]or 0
if k>0 then
table.insert(c,{g.priceTypeConst.PET_COIN,0,k})
end
return d,c
end
S[7756]=function(a,b)
local c={}
local d={}
for e,f in ipairs(b)do
if f[1]==g.priceTypeConst.ITEM and g.itemConsts.ITEM_TYPE_GODARM_GEM==g.itemFactory:getItemTypeByTid(f[2])then
local h={}
h.dbItem=g.itemFactory:getRecord(f[2])
h.num=f[3]
table.insert(c,h)
else
table.insert(d,f)
end
end
a:sortGemData(c)
local i={}
for j,k in ipairs(c)do
table.insert(i,{g.priceTypeConst.ITEM,k.dbItem.id,k.num})
end
for l,m in ipairs(d)do
table.insert(i,m)
end
return i
end
S[7757]=function(a)a:regNote()g.assetManager:loadRes"common/zhenbaoTX"g.assetManager:loadRes"formation/zhuangbeiTX_zi_tubiao"g.assetManager:loadRes"formation/zhuangbeiTX_cheng_tubiao"g.assetManager:loadRes"formation/zhuangbeiTX_zi_taozhuang"g.assetManager:loadRes"formation/zhuangbeiTX_cheng_taozhuang"g.assetManager:loadRes"formation/zhuangbeiTX_lan_taozhuang"g.assetManager:loadRes"common/zhuangbeiTX_hong_taozhuang"g.assetManager:loadRes"common/zhuangbeiTX_hong_tubiao"g.assetManager:loadRes"common/zhuangbeiTX_jinse_tubiao"g.assetManager:loadRes"common/anjinzhuangbeiTX_kuang"g.assetManager:loadRes"common/anjinzhuangbeiTX_saoguang"g.assetManager:loadRes"common/touxiangkuangTX_WJmohua"g.assetManager:loadRes"common/zhuangbeiTX_zijin_taozhuang"g.assetManager:loadRes"common/touxiangkuangTX_caijin"g.assetManager:loadRes"common/frame_9"g.assetManager:loadRes"common/frame_10"g.assetManager:loadRes"common/frame_11"g.assetManager:loadRes"common/frame_12"g.assetManager:loadRes"common/touxiangkuangTX_panjin"g.assetManager:loadRes"common/caijinzhuangbeiTX_kuang"g.assetManager:loadRes"common/caijinzhuangbeiTX_saoguang"g.assetManager:loadRes"common/panjinzhuangbeiTX_kuang"g.assetManager:loadRes"common/panjinzhuangbeiTX_saoguang"g.assetManager:loadRes"common/liujinzhuangbeiTX_kuang"g.assetManager:loadRes"common/liujinzhuangbeiTX_saoguang"g.assetManager:loadRes"common/xuanjinzhuangbeiTX_kuang"g.assetManager:loadRes"common/xuanjinzhuangbeiTX_saoguang"end
S[7758]=function(a)a:removeNote()g.assetManager:removeRes"common/zhenbaoTX"g.assetManager:removeRes"formation/zhuangbeiTX_zi_tubiao"g.assetManager:removeRes"formation/zhuangbeiTX_cheng_tubiao"g.assetManager:removeRes"formation/zhuangbeiTX_zi_taozhuang"g.assetManager:removeRes"formation/zhuangbeiTX_cheng_taozhuang"g.assetManager:removeRes"formation/zhuangbeiTX_lan_taozhuang"g.assetManager:removeRes"common/zhuangbeiTX_hong_taozhuang"g.assetManager:removeRes"common/zhuangbeiTX_hong_tubiao"g.assetManager:removeRes"common/zhuangbeiTX_jinse_tubiao"g.assetManager:removeRes"common/anjinzhuangbeiTX_kuang"g.assetManager:removeRes"common/anjinzhuangbeiTX_saoguang"g.assetManager:removeRes"common/touxiangkuangTX_WJmohua"g.assetManager:removeRes"common/zhuangbeiTX_zijin_taozhuang"g.assetManager:removeRes"common/touxiangkuangTX_caijin"g.assetManager:removeRes"common/frame_9"g.assetManager:removeRes"common/frame_10"g.assetManager:removeRes"common/frame_11"g.assetManager:removeRes"common/frame_12"g.assetManager:removeRes"common/touxiangkuangTX_panjin"g.assetManager:removeRes"common/caijinzhuangbeiTX_kuang"g.assetManager:removeRes"common/caijinzhuangbeiTX_saoguang"g.assetManager:removeRes"common/panjinzhuangbeiTX_kuang"g.assetManager:removeRes"common/panjinzhuangbeiTX_saoguang"g.assetManager:removeRes"common/liujinzhuangbeiTX_kuang"g.assetManager:removeRes"common/liujinzhuangbeiTX_saoguang"g.assetManager:removeRes"common/xuanjinzhuangbeiTX_kuang"g.assetManager:removeRes"common/xuanjinzhuangbeiTX_saoguang"end
S[7759]=function(a)
if a.data.rob_num and a.data.rob_num>0 then
if a.robSprite==nil then
local b=""
local c
local d=a._dataClass:getCartConfigDataById(a.data.cart_tid)
if d.cartType<2 then
b="robGrainCart_single"
c=CCArmature:create(b)
c:setAnchorPoint(ccp(0.5,0))
c:setPosition(ccp(-50,50))
else
b="robGrainCart_more"
c=CCArmature:create(b)
c:setAnchorPoint(ccp(0.95,0))
c:setPosition(ccp(0,40))
end
a.cartPnl:addNode(c)
c:getAnimation():play(b)
a.robSprite=c
end
a.robSprite:setVisible(true)
else
if a.robSprite then a.robSprite:setVisible(false)end
end
end
S[7760]=function(a,b,c)
local d=g.mainData.ployData.ployItemMap[b]
if not d.isActivate then
if c then
g.alertSuspend:showAlert(lang("translate_4402"))
end
return false
end
if d.progress_level>=d.dbItem.progress_level_limit then
if c then
g.alertSuspend:showAlert(lang("translate_2940"))
end
return false
end
local e=d.dbItem.progress_item_cost[d.progress_level+1]
local f=d.dbItem.progress_item_cost_number[d.progress_level+1]
for h=1,#e do
local i=g.mainData.bagData:getNumByTempId(e[h])
if f[h]>i then
if c then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=e[h]})
end
return false
end
end
return true
end
S[7761]=function(a)
local b=g.databaseManager.copyReader:getRowById(a._copyId)
a._lb_cost_engry:setText(b["stamina_cost_win"])
local c=b["recommend_fc"]
local d=b["recommend_fc"]
local e=100000
if d>=e then
c=string.format("%sW",math.floor(d/10000))
end
a._lb_power:setText(c)
local f=b.get_star
local h={b.star_reward1,b.star_reward2,b.star_reward3}
local i={}
for j,k in ipairs(f)do
if h[j]and h[j][1]then
i[j]={starId=k,reward=h[j][1],chapter_id=a._chapter_id,copy_id=a._copyId}
end
end
a._list_adapter:resetData(i)
end
S[7762]=function(a)
local b={}
for c=1,#a.charge_require do
local d=a.proxy:getSingleRechargeStateByNum(a.charge_require[c],a.recharge_num[c])
local e=function()a:resetList()end
local f=0
local g=0
if d==true then
f=0
elseif d==false then
f=1
elseif d==nil then
f=0
g=1
end
b[c]={id=c,reward=a.reward[c],
charge_require=a.charge_require[c],
recharge_num=a.recharge_num[c],
ware_buy_type=a.ware_buy_type[c],
discount=a.discount[c],
cbFn=e,
isReceive=f,status=g}
end
a:sortByGet(b)
a._listViewAdapter:resetData(b)
end
S[7763]=function(a,b)
a.acc_time=a.acc_time+1
local c=a.cityDbReader.city_name
local d=lang("ui_4195")
a.Label_cityInfo:setColor(ccc3(255,255,255))
if a.itemData:isOccupied()then
local e=a.guildsData:getGuildInfoById(a.itemData.GuildId)
local f=e.GuildName or""
local h=e.ServerId%10000 or""
d=string.format("%s[s%s]",f,h)
if a.itemData.GuildId==a.userData.userSelfInfo.BaseUserInfo.GuildId then
a.Label_cityInfo:setColor(ccc3(255,252,0))
end
end
local i=g.timeUtil:getTimeString(a.acc_time)
local j=string.format(lang("translate_3768"),c,d,i)
a.Label_cityInfo:setText(j)
end
S[7764]=function(a,b)
local c=0
local d={}
for e,f in pairs(b)do
if f.progress_level>0 then
local g=f.progress_level
local h=f.dbItem.progress_item_cost
local i=f.dbItem.progress_item_cost_number
local j=f.dbItem.progress_copper_cost
for k=1,g do
for l,m in ipairs(h[k])do
if d[m]==nil then
d[m]=i[k][l]
else
d[m]=d[m]+i[k][l]
end
end
c=c+j[k]
end
end
if d[f.templateId]==nil then
d[f.templateId]=1
else
d[f.templateId]=d[f.templateId]+1
end
end
return c,d
end
S[7765]=function(a,b,c)
super.setData(a,b,c)
a._data=b
a._type=b.tempItemType
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a.lb_name:setText(b.dbItem.name)
if b.upgrade_level>0 then
a.lb_name:setText(string.format("%s+%s",b.dbItem.name,b.upgrade_level))
else
a.lb_name:setText(b.dbItem.name)
end
local d=a._data:getHeroInfo()
if d then
a.lb_owner:setVisible(true)
a.lb_owner:setText(string.format(lang("bag_equip"),d:getName()))
else
a.lb_owner:setVisible(false)
end
a:addAttrPanel()
a:addItemIcon(b)
end
S[7766]=function(a,b,c)
local d=nil
local e=0
if c==DecomposeConst.BUTTON_REFINERY_ARM then
e,d=a:refineryArm(b)
elseif c==DecomposeConst.BUTTON_REFINERY_HERO then
e,d=a:refineryHero(b)
elseif c==DecomposeConst.BUTTON_REFINERY_AWAKE then
e,d=a:refineryAwake(b)
elseif c==DecomposeConst.BUTTON_REFINERY_PET then
e,d=a:refineryPet(b)
elseif c==DecomposeConst.BUTTON_REFINERY_SPIRIT then
e,d=a:refinerySpirit(b)
elseif c==DecomposeConst.BUTTON_REFINERY_GOD then
e,d=a:refineryGod(b)
elseif c==DecomposeConst.BUTTON_REFINERY_GOD_ANIMAL then
e,d=a:refineryGodAnimal(b)
elseif c==DecomposeConst.BUTTON_REFINERY_BROCHURE then
e,d=a:refineryBrochure(b)
elseif c==DecomposeConst.BUTTON_REFINERY_YANWU then
e,d=a:refineryYanWu(b)
end
return d
end
S[7767]=function(a)
if g.mainData.userdata.pet_close==false then
if a:bagIsFullByBagType(BagConsts.BAG_PET)then
return true
end
end
if g.mainData.userdata.godArm_close==false then
if a:bagIsFullByBagType(BagConsts.BAG_GOD)then
return true
end
end
if true then
if a:bagIsFullByBagType(BagConsts.BAG_GOD_ANIMAL)then
return true
end
end
if a:bagIsFullByBagType(BagConsts.BAG_ARM)or a:bagIsFullByBagType(BagConsts.BAG_TREASURE)
or a:bagIsFullByBagType(BagConsts.BAG_SOUL)or a:bagIsFullByBagType(BagConsts.BAG_AWAKE)
or a:bagIsFullByBagType(BagConsts.BAG_SPIRIT)then
return true
else
return false
end
if g.mainData.userdata.halidom_close==false then
if a:bagIsFullByBagType(BagConsts.BAG_GEM)then
return true
end
end
if g.mainData.userdata.yanwu_close==false then
if a:bagIsFullByBagType(BagConsts.BAG_YANWU_SOUL)then
return true
end
end
end
S[7768]=function(a,b)
if not a.armBg then
return
end
a.armBg:setPosition(ccp(0,0))
a.armBg:stopAllActions()
local c=CCArray:create()
c:addObject(CCEaseBounceOut:create(CCMoveBy:create(0.03,ccp(-20,0))))
c:addObject(CCEaseBounceOut:create(CCMoveBy:create(0.06,ccp(40,0))))
c:addObject(CCEaseBounceOut:create(CCMoveBy:create(0.03,ccp(-20,0))))
local d=CCArray:create()
d:addObject(CCRepeat:create(CCSequence:create(c),2))
d:addObject(CCCallFunc:create(function()
if b then
b()
end
end))
a.armBg:runAction(CCSequence:create(d))
end
S[7769]=function(a,b,c)
super.setData(a,b,c)
a._heroDto=b.heroDto
a._state=b.state
a._index=c
a.Label_game_name:setText(WorldChampionConst.CONTEST_STATE_TOSTRING[a._state])
local d,e,f=g.util:getPlatformNameByID_2(a._heroDto.serverId)
a.Label_rival_name:setText(a._heroDto.name..d)
local h,i=a._heroDto:isWinerByState(a._state)
if h then
a.Image_state:loadTexture(string.format("%spublic_word_legend_jinji.png",g.resPathConst.PublicWordSource))
else
if i==1 then
a.Image_state:loadTexture(string.format("%spublic_word_legend_taotai.png",g.resPathConst.PublicWordSource))
elseif i==0 then
a.Image_state:loadTexture(string.format("%spublic_word_legend_yizhuwei.png",g.resPathConst.PublicWordSource))
end
end
end
S[7770]=function(a,b,c)
local d=a.color_graphs_nodes[b]
local e=a.color_graphs[b]
if next(e.arcs)then
for f=1,e.vexnum do
local g=e.vexs[f]
if g==c then
for h=1,e.vexnum do
local i=e.vexs[h]
local j=e.arcs[f][h]
local k=d[g..i..b]or d[i..g..b]
if k then
if not j.info.path then
Logger.showTrace(string.format("移除的两个顶点的连通图渲染路径为空!!!!!!:guildId:%s,vex1:%s,vex2:%s,adj:%s",b,g,i,j.adj))
end
a:removeColorPath(j.info)
d[g..i..b]=nil
d[i..g..b]=nil
end
end
end
end
end
end
S[7771]=function(a)
a.discountData={}
local b=false
local c=a.dataInfo
for d=1,a.data["discount_num"]do
local e=a.data["discount_type_limit_"..d]
local f=a.data["discount_reward_"..d]
local g=a.data["discount_price_"..d]
local h={}
h.rewardInfo=f
h.limit=e
h.id=tostring(d)
h.price=g
h.title=a.data["discount_title"]
h.type="discount"
if(e[2]==-1)then
b=true
else
b=b or(e[2]-(c.va_discount[h.id]or 0))>0
end
table.insert(a.discountData,h)
end
table.insert(a.dataArray,a.discountData)
return b
end
S[7772]=function(a)
a.panel=g.baseJsonUI:new("UI_TKCeremony_taskCell")
a:setSize(a.panel:getSize())
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.nameLab=a.panel:getUIByName("Label_name")
a.numMaxLab=a.panel:getUIByName("Label_progress")
a.progressLab=a.panel:getUIByName("Label_progress_num")
a.iconPnl=a.panel:getUIByName("Panel_position")
a.goBtn=a.panel:getUIByName("Button_goto")
a.getBtn=a.panel:getUIByName("Button_get")
a.gottenImg=a.panel:getUIByName("Image_gotten")
g.util.addLabelStroke(a.nameLab)
g.util.addLabelStroke(a.numMaxLab)
g.util.addLabelStroke(a.progressLab)
end
S[7773]=function(a)local b=a:_creatImage()b:setPosition(ccp(170,80))a.panel_hero:addChild(b)b:setVisible(false)local c=function()b:setVisible(true)b:setScale(.52)end local d=function()b:setVisible(false)a.armature:setVisible(true)end local e=CCArray:create()e:addObject(CCDelayTime:create(.01))e:addObject(CCCallFunc:create(c))e:addObject(CCScaleTo:create(3/60,1))e:addObject(CCScaleTo:create(43/60,1.3))e:addObject(CCScaleTo:create(4/60,.52))e:addObject(CCCallFunc:create(d))b:runAction(CCSequence:create(e))end
S[7774]=function(a)
local b=nil
local c=nil
local function d(d,e)
if(a.can_touch_panle_hero==false)then
return
end
if e==TOUCH_EVENT_BEGAN then
b=TOUCH_EVENT_BEGAN
AudioEngine.playEffectByID(58)
elseif e==TOUCH_EVENT_ENDED then
if(b==TOUCH_EVENT_BEGAN)then
a:onTouchPanelHero()
elseif(b==TOUCH_EVENT_MOVED)then
a:onTouchMoveEnd()
end
b=nil
c=nil
elseif e==TOUCH_EVENT_MOVED then
b=TOUCH_EVENT_MOVED
local f=tolua.cast(d:getTouchMovePos(),"CCPoint")
local g=0
if(c)then
g=f.x-c
a:updateArmaturePos(g)
end
c=f.x
else
if(b==TOUCH_EVENT_BEGAN)then
a:onTouchPanelHero()
elseif(b==TOUCH_EVENT_MOVED)then
a:onTouchMoveEnd()
end
b=nil
c=nil
end
end
a.panel_hero:addTouchEventListener(d)
end
S[7775]=function(a)
local b={}
b["Button_get"]=function()
if g.util:checkBagsFullByRewards(a.reward)then
return
end
if a.isGet==0 then
if a.proxy:checkActTimeOver(a.day)then
g.alertSuspend:showAlert(lang("actSevenDay_1"))
return
end
g.linkTargetManager:linkById(a.dto.linkId,a.dto.linkData)
return
end
local b=function()
if a.reward then
g.rewardManager:addRewardsByFixTb(a.reward,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.reward)
end
end
a.proxy:receiveActiveReward(a.day,a.id,a.achieveId,b)end
b["Button_go"]=function()g.linkTargetManager:linkById(a.dto.linkId,a.dto.linkData)end
return b
end
S[7776]=function(a,b)
local c={}
if(b==1 or b==2 or b==5)then
for d=1,4 do
local e=slot2Arm[d]
table.insert(c,a.armInfo:getArm(e))
end
elseif(b==3 or b==4 or b==6)then
for f=5,6 do
local h=slot2Arm[f]
table.insert(c,a.armInfo:getArm(h))
end
elseif(b==8 or b==9 or b==15)then
c=g.mainData.heroFormationData:getAllArms()
elseif(b==10 or b==11 or b==14)then
c=g.mainData.heroFormationData:getAllTreasures()
elseif(b==12)then
c=g.mainData.heroFormationData:getAllAwakes()
end
return c
end
S[7777]=function(a,b,c)
a:_showNodes(false)
a._copyId=b
a._chapter_id=c
a._dto=g.databaseManager.copyReader:getCopyInfoById(b)
a._nameLbl:setText(a._dto.name)
a._headHeight=0
a._headScale=1
if a._dto.icon and a._dto.icon~=""then a:_refreshHead()end
a:_refreshStarLbl()
local d=a._headHeight+a._headImg:getPositionY()+30
a._nameLbl:setPositionY(d)
a._starPanel:setPositionY(d+15)
a._swordPanel:setPositionY(a._nameLbl:getPositionY()+80)
a:_headImageRunAction(a._headImg:getPositionY())
if a._linkGuideHand then
a._linkGuideHand:dispose()
a._linkGuideHand:removeFromParentAndCleanup(true)
end
a._linkGuideHand=nil
end
S[7778]=function(a,b,c)local d=false local e=""local f=""if b[1]and c[1]and c[1][2]-b[1][2]>0 then d=true e=string.format(lang"translate_3695",(c[1][2]-b[1][2])/100 .."%")end if b[2]and c[2]and c[2][2]-b[2][2]>0 then d=true f=string.format(lang"translate_3696",(c[2][2]-b[2][2])/100 .."%")end if d then local h=string.format(lang"translate_3697",e,f)g.alertSuspend:showRichTextAlert(h)end end
S[7779]=function(a)
a.rpNode_root=RpNode:new()
a.rpNode_root:setRootChangeCallback(function(b)a:onRpNodeRootChange(b)end)
a.rpNode_1=RpNode:new()
a.rpNode_2=RpNode:new()
a.rpNode_3=RpNode:new()
a.rpNode_4=RpNode:new()
a.rpNode_1:setLeafCheckCallback(function()
return a:checkRpNode1()end)
a.rpNode_root:addChild(a.rpNode_1)
a.rpNode_2:setLeafCheckCallback(function()
return a:checkRpNode2()end)
a.rpNode_root:addChild(a.rpNode_2)
a.rpNode_3:setLeafCheckCallback(function()
return a:checkRpNode3()end)
a.rpNode_root:addChild(a.rpNode_3)
a.rpNode_4:setLeafCheckCallback(function()
return a:checkRpNode4()end)
a.rpNode_root:addChild(a.rpNode_4)
end
S[7780]=function(a)
a:setButtonsTouchable(false)
if a.arm_baoguang~=nil then
a:_setData(a.items)
else
a.arm_baoguang=UIEffectUtil:playArmatureOnce("wupinhuode_baoguang_1",nil,ccp(g.config.fixSize.width/2,g.config.fixSize.height/2)
,4+a.delayOpen,a.bgLayer,nil,function()a:_setData(a.items)end)
UIEffectUtil:delayDoCallback(a._img_titleBg,7+a.delayOpen,function()AudioEngine.playEffectByID(200)AudioEngine.playEffectByID(g.soundConst.SOUND_TX_HUODEJIANGLI)end)
end
if a.arm_guangxian==nil then
a.arm_guangxian=UIEffectUtil:playArmature("wupinhuode_guangxian_1",nil,ccp(g.config.fixSize.width/2,g.config.fixSize.height/2),15+a.delayOpen,a.bgLayer)
end
end
S[7781]=function(a)
super.ctor(a)
a._proxy=PloyProxy:ins()
a._panel=g.baseJsonUI:new("UI_ploy_slot_cell")
a:addChild(a._panel)
a.imageSlot1=a._panel:getUIByName("Image_slot_1")
a.imageSlot=a._panel:getUIByName("Image_slot")
a.imageAdd=a._panel:getUIByName("Image_add")
a.imageSlot1:setTouchEnabled(true)
a.imageSlot:setTouchEnabled(false)
a.imageRed=a._panel:getUIByName("Image_red")
a.buttonSwap=a._panel:getUIByName("Button_swap")
a.labelTurn=a._panel:getUIByName("Label_49")
a.imageLock=a._panel:getUIByName("Image_noLock")
a.imgSelect=a._panel:getUIByName("Image_slot_xuanzhong")
a._panel:addEvent(a:_createEventTab())
a._panel:addTouchBeginSoundMap(a:_createTabSound())
end
S[7782]=function(a)if a.is_ban_button then return end local b local c=a.select_oneKeyIndex_map[a.attr_index]if c then local d=a.oneKeyIndex_quality_map[a.attr_index]b=function()local b=function()a.proxy:sendGodArmOneKeyRealWash(a.item,a.attr_index,d,function(b)a:onWashFinish()g.moduleManager.open(g.panelNameConst.godArmRealWashAutoResultPanel,b)end)end if a.proxy.is_close_heroWashAutoAlert~=false then b()else local c={}c.callback=b c.cost_type=a.useType g.moduleManager.open(g.panelNameConst.godArmRealWashAutoAlertPanel,c)end end else b=function()a.proxy:sendGodArmRealWash(a.item,a.attr_index,function()a:onWashFinish()end)end end a:checkLastWashId(b)end
S[7783]=function(a)
local b=a.proxy.heroFormationInfo.job
if not a.is_show_panel_spirit and b.level and b.level>0 and a.heroInfo and a.heroInfo["isProtagonist"]then
a.label_job:setVisible(true)
a.image_job:setVisible(true)
local c=g.databaseManager.jobListReader:getRowById(b.level).jobtier
local d=g.resPathConst.UiSource..string.format("jobrelevant/jobgrademark%s.png",c)
a.image_job:loadTexture(d)
local e=g.databaseManager.jobListReader:getRowById(b.name).jobname
a.label_job:setText(e)
local f=a.label_job:getContentSize()
a.image_job:setPositionX(-f.width/2-50)
a.image_job:setPositionY(20)
else
a.label_job:setVisible(false)
a.image_job:setVisible(false)
end
end
S[7784]=function(a)
local b=a:getDbConfigData()
local c=b["exist_time"]
local d=c[1][1]
local e=string.format("%06d",c[1][2])
local f=tonumber(string.sub(d,1,4))
local h=tonumber(string.sub(d,5,6))
local i=tonumber(string.sub(d,7,8))
local j=tonumber(string.sub(e,1,2))
local k=tonumber(string.sub(e,3,4))
local l=tonumber(string.sub(e,5,6))
return g.timeUtil:getTimeByDate({year=f,month=h,day=i,hour=j,min=k,sec=l})
end
S[7785]=function(a,b)
a.item=b
a.label_name:setText(b.dbItem.name)
a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a.label_level:setText(string.format(lang("translate_1577"),b["progress_level"]))
local c=b.formationPos
local d=nil
if(c)then
d=string.format(lang("hero_spirit_13")..lang("translate_2605"),c)
else
d=" "
end
a.label_hero:setText(d)
if(a.item["formationPos"])then
a.button_equip:setVisible(false)
a.button_tihuan:setVisible(true)
else
a.button_equip:setVisible(true)
a.button_tihuan:setVisible(false)
end
a:addIcon()
a.label_skill_des:setText(a.item.dbItem.skill_des)
end
S[7786]=function(a,b,c)
super.setData(a,b,c)
for d=1,3 do
a["img_rank"..d]:setVisible(d==c)
end
a.lb_rank:setVisible(c>3)
a.lb_rank:setText(c)
if a.data.user_info then
a.lb_name:setText(string.format("s%d.%s",b.server_id%10000,a.data.user_info.uname))
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.data.user_info.quality)))
else
local e=2
if a.data.cross_guild_id==a._dataClass._legionId[1]then
e=1
else
e=2
end
a.lb_name:setText(a._dataClass._legionName[e])
a.lb_name:setColor(ccc3(177,149,108))
end
end
S[7787]=function(a,b,c)
local d=Label:create()
d:setFontSize(22)
d:setColor(ccc3(0xff,0xc8,0x5c))
d:setAnchorPoint(ccp(0,0))
d:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
local e=Label:create()
e:setFontSize(22)
e:setColor(ccc3(0xff,0xff8,0xd0))
e:setAnchorPoint(ccp(0,0))
e:setText(string.format("  +%s",g.databaseManager.affixReader:getShowValue(b,c)))
local f=Layout:create()
f:setSize(CCSizeMake(100,30))
f:addChild(d)
e:setPositionX(d:getSize().width+10)
f:addChild(e)
return f
end
S[7788]=function(a,b,c)
local d=Label:create()
d:setFontSize(22)
d:setColor(ccc3(0xff,0xc8,0x5c))
d:setAnchorPoint(ccp(0,0))
d:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
local e=Label:create()
e:setFontSize(22)
e:setColor(ccc3(0xff,0xff8,0xd0))
e:setAnchorPoint(ccp(0,0))
e:setText(string.format("  +%s",g.databaseManager.affixReader:getShowValue(b,c)))
local f=Layout:create()
f:setSize(CCSizeMake(100,30))
f:addChild(d)
e:setPositionX(d:getSize().width+5)
f:addChild(e)
return f
end
S[7789]=function(a,b,c)
local d=Layout:create()
local e=0
if type(b)=="table"then
local f=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_6,false)
d:addChild(f)
f:setBgVisible(false)
e=b[3]
else
local h=ImageView:create()
h:ignoreAnchorPointForPosition(false)
h:setAnchorPoint(ccp(0,0))
h:loadTexture(PathMap[b])
d:addChild(h)
e=c or 0
end
local i=Label:create()
i:setAnchorPoint(CCPoint(0,0))
i:setFontSize(22)
i:setColor(ccc3(0xec,0xd7,0xb7))
i:setText(e)
i:setPosition(ccp(48,5))
d:addChild(i)
return d
end
S[7790]=function(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,nil,121,2,2,472,0)
a._listViewAdapter:regCellCreater(a.cellCreater1,a)
a._listViewAdapterReward=ListViewWithBaseCellAdapter:new()
a._listViewAdapterReward:regUI(a.listview_reward,nil,121,2,2,472,0)
a._listViewAdapterReward:regCellCreater(a.cellCreater2,a)
a._listViewAdapterArm1=ListViewWithBaseCellAdapter:new()
a._listViewAdapterArm1:regUI(a.listview_purple,nil,121,2,2,472,0)
a._listViewAdapterArm1:regCellCreater(a.cellCreater3,a)
a._listViewAdapterArm2=ListViewWithBaseCellAdapter:new()
a._listViewAdapterArm2:regUI(a.listview_orange,nil,121,2,2,472,0)
a._listViewAdapterArm2:regCellCreater(a.cellCreater4,a)
end
S[7791]=function(a)
a.panel=g.baseJsonUI:new("UI_Decompose_RefinerySelectCell")
a.img_bg=a.panel:getUIByName("Image_bg")
a.img_slot=a.panel:getUIByName("Image_item")
a.img_right=a.panel:getUIByName("Image_nike")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_level=a.panel:getUIByName("Label_levelNum")
a.lb_break=a.panel:getUIByName("Label_break")
a.lb_breakNum=a.panel:getUIByName("Label_breakNum")
a:addChild(a.panel)
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:setSize(CCSize(a.panel:getSize().width,a.panel:getSize().height))
a.panel:addTouchEventListener(function(b,c)a:selected(b,c)end)
end
S[7792]=function(a)
a.panel=g.baseJsonUI:new("UI_crossServer_robGrain_warReport_cell")
a:addChild(a.panel)
a.panel_pos=a.panel:getUIByName("Panel_pos")
a.lb_robTime=a.panel:getUIByName("Label_army_group_des")
a.lb_result=a.panel:getUIByName("Label_name")
a.lb_info=a.panel:getUIByName("Label_status")
a.lb_info:setText("")
a.btn_revenge=a.panel:getUIByName("Button_revenge")
a.btn_replay=a.panel:getUIByName("Button_playback")
a.img_cart=ImageView:create()
a.img_cart:loadTexture("gameImage/icon/crossServer_robGrain/self51.png")
a.img_cart:setScale(0.6)
a.img_cart:setAnchorPoint(ccp(0.5,0.5))
a.panel_pos:addChild(a.img_cart)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[7793]=function(a)
a.yanWu_attrList_giftAddAll={}
local function b(b)
if b==0 then
return
end
local c=g.databaseManager.herogiftReader:getRowById(b)
if(c["add_all_attri_type"]and c["add_all_attri"])then
local d={}
for e,f in ipairs(c["add_all_attri"])do
d[f[1]]=f[2]
end
local h={["type"]=c["add_all_attri_type"],["attrs"]=d}
table.insert(a.yanWu_attrList_giftAddAll,h)
end
end
local c=a:getAllYanWu()
for d,e in ipairs(c)do
local f=e.dbItem.quality_gift[e.progress_level]
if type(f)=="table"then
for h,i in ipairs(f)do
b(i)
end
else
local j=f
b(j)
end
end
end
S[7794]=function(a)
g.assetManager:addSpriteFrameByName("shop")
a.panel=g.baseJsonUI:new("UI_Shop_Unifyworld_limitshop")
a.img_mainBg=a.panel:getUIByName("Image_mainBg")
a.img_title=a.panel:getUIByName("Image_word_title")
a.lb_note=a.panel:getUIByName("Label_note")
a.lb_time=a.panel:getUIByName("Label_time")
a.listview=a.panel:getUIByName("ListView_show")
a.img_talk=a.panel:getUIByName("Image_talk")
a.lb_talk=a.panel:getUIByName("Label_talk")
a.img_pic=a.panel:getUIByName("Image_picture")
a.panel_note=a.panel:getUIByName("Panel_des")
a.button_back=a.panel:getUIByName("Button_back")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[7795]=function(a)
if not a._data then
return
end
local b=a._data["rank"]
if b then
local c=b[1]
local d=b[2]
if c==d then
a._lb_rank:setText(lang("ui_71")..c..lang("ui_142"))
else
a._lb_rank:setText(lang("ui_71")..c.."-"..d..lang("ui_142"))
end
else
a._lb_rank:setText(a._data["name"])
end
a._list_view:removeAllItems()
a._list_view:setItemsMargin(20)
for e,f in ipairs(a._data["reward"])do
local h=g.priceIconFactory:createIconByTable(f,g.priceTypeConst.TYPE_5,true,
g.priceTypeConst.TIPS_TYPE_CLICK,true,true,false,g.soundConst.SOUND_CHAT_SEND_BTN)
a._list_view:pushBackCustomItem(h)
end
end
S[7796]=function(a)
local b=a._data.dbItem.frag_count
local c=a._data.num
if not b or a._hasSoulStone then
a.bt_show:setVisible(false)
a.lb_tishi:setVisible(false)
return
end
a.bt_show:setVisible(true)
if c>=b then
a.bt_show:setTitleText(lang("zyl_bag_8"))
a.bt_show:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal_press.png")
a.lb_num:setColor(ccc3(0xa1,0x93,0x8a))
a.lb_tishi:setVisible(false)
else
a.bt_show:setTitleText(lang("zyl_bag_9"))
a.bt_show:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal.png")
a.lb_num:setColor(ccc3(0xdc,0x37,0x37))
a.lb_tishi:setVisible(true)
end
a.lb_num:setText(string.format("%s/%s",c,b))
end
S[7797]=function(a)
local b=g.baseJsonUI:new("UI_heroFormation_chooseItem")
a:addChild(b)
a.label_name=b:getUIByName("Label_name")
a.label_level=b:getUIByName("Label_level")
a.lable_des=b:getUIByName("Label_bind")
a.label_aura=b:getUIByName("Label_aura")
a.des_pos=ccp(a.lable_des:getPosition())
a.aura_pos=ccp(a.label_aura:getPosition())
a.image_frame=b:getUIByName("Image_frame")
a._inBtn=b:getUIByName("Button_in")
b:addEvent(a:createEventTable())
b:addTouchBeginSoundMap(a:createTabSound())
a.button_in=b:getUIByName("Button_in")
a.button_in:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.image_frame:setTouchEnabled(true)
a.label_upgrade_level=b:getUIByName("Label_upgrade_level")
end
S[7798]=function(a,b)
local c={}
local d={}
local e,f,h=a:rebornSpiritGetReward(b)
local i=0
for j,k in pairs(e)do
if k>0 then
local l=g.itemFactory:getRecord(j)
if l.if_exp==1 then
i=i+l.enhance_provide_exp*k
else
c[j]=k
end
end
end
i=math.max(i,h)
for m,n in pairs(c)do
table.insert(d,{g.priceTypeConst.ITEM,m,n})
end
if f>0 then
table.insert(d,{g.priceTypeConst.COPPER,0,f})
end
if i>0 then
table.insert(d,{g.priceTypeConst.SPIRIT_COIN,0,i})
end
return d,f
end
S[7799]=function(a,b,c)
local d=c.enemyDto
local e=g.mainData.worldChampionData:getMyHeroDto()
local f=CopyAccountDto:new()
f.type=CopyAccountDto.TYPE_FIGHT_REPORT
if e==nil then
local h=g.mainData.worldChampionData.power
f.myInfo={name=g.mainData.userdata.uname,fc=h}
else
f.myInfo={name=g.mainData.userdata.uname,fc=e.power}
end
f.friendInfo={name=d.name,fc=d.power}
f.backCb=c.backCb
f.fightReport=c.record
if b==1 then
g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=f})
elseif b==0 then
g.moduleManager.open(g.panelNameConst.copyFailPanel,{dto=f})
end
end
S[7800]=function(a)
a:clearArmature()
local b=g.databaseManager.heroReader:getInfoById(a.data.heroId)
a._hero_motion_id=b["motion_id"]
a._loc_hero:setSize(CCSize(a.data.wid,a.data.hei))
if b["lh_id"]~=nil then
local c=g.databaseManager.redHeroOffsetReader
local d=c:getRowById(a.data.heroId)
local e=d.spine_offset_id
local f=d.raffle_location
local h=string.split(f,",")
local i=d.lh_percent/100
a._hero_armature=g.spineSpriteManager:getLihuiOffsetSprite(e)
a._hero_armature:setPositionX(a.data.wid/2+h[1])
a._hero_armature:setPositionY(h[2])
a._hero_armature:setScale(i)
a._loc_hero:addChild(a._hero_armature)
else
end
end
S[7801]=function(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT then
local b
if a.itemInfo.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD then
b="jewel_colorgold_TX_up"
elseif a.itemInfo.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD then
b="jewel_purpleGold_thirdTX_up"
elseif a.itemInfo.purpleGold_rank and a.itemInfo.purpleGold_rank>=1 then
if a.itemInfo.purpleGold_rank==1 then
b="jewel_purpleGold_firstTX_up"
elseif a.itemInfo.purpleGold_rank==2 then
b="jewel_purpleGold_secondTX_up"
else
return
end
else
return
end
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=b
c.path="common/"
a.effectTreasureSpriteUp=g.actionDisplayManager:getActionSprite(c)
a:addNode(a.effectTreasureSpriteUp)
a.effectTreasureSpriteUp:setPosition(ccp(0,0))
a.effectTreasureSpriteUp:play()
end
end
S[7802]=function(a)local b=a:_creatImage()b:setPosition(ccp(170,80))b:setOpacity(255*.6)a.panel_hero:addChild(b)b:setVisible(false)local c=function()b:setVisible(true)b:setScale(.52)end local d=CCArray:create()d:addObject(CCDelayTime:create(.01))d:addObject(CCCallFunc:create(c))d:addObject(CCDelayTime:create(10/60))d:addObject(CCScaleTo:create(2/60,1.26))d:addObject(CCScaleTo:create(41/60,2.3))d:addObject(CCSpawn:createWithTwoActions(CCFadeOut:create(4/60),CCScaleTo:create(4/60,3)))b:runAction(CCSequence:create(d))end
S[7803]=function(a)
local function b(a,b)
if b==TOUCH_EVENT_ENDED then
g.alertSuspend:showAlert(lang("translate_3878"))
end
end
a._image_down1:addTouchEventListener(b)
local function c(b,c)
if c==TOUCH_EVENT_ENDED then
a._selectedChooseTwo=not a._selectedChooseTwo
a._image_dian2:setVisible(a._selectedChooseTwo)
a:setCost()
end
end
a._image_down2:addTouchEventListener(c)
local function d(b,c)
if c==TOUCH_EVENT_ENDED then
a:hideAllList()
a._panelTouch:setVisible(false)
end
end
a._panelTouch:addTouchEventListener(d)
a._panel_touch1:addTouchEventListener(function()
a:updateListById(1,true)
end)
a._panel_touch2:addTouchEventListener(function()
a:updateListById(2,true)
end)
a._panel_touch3:addTouchEventListener(function()
a:updateListById(3,true)
end)
end
S[7804]=function(a,b)
a.sp=b.sp
a.ep=b.ep
a.isSelf=b.isSelf
a.isSelfGuild=b.isSelfGuild
a.callback=b.callback
local c=math.pow(a.ep.x-a.sp.x,2)
local d=math.pow(a.ep.y-a.sp.y,2)
a.v=math.sqrt(c+d)/b.t
a.totalSize=a.v*b.remTime
a.angle=-math.atan2(a.ep.y-a.sp.y,a.ep.x-a.sp.x)/math.pi*180
a.arrowArry={}
a.gap=26+5
a.isForward=false
a.offest=0
a.as=80
end
S[7805]=function(a,b)
a:clearTempCartInfo()
local c=g.timeManager:getServerTime()
local d=b.end_time-c
local e=a._configDbReader:getRowById(1)
Logger.showTrace(b.rob_num.." / "..e.grainCar_loot_num)
if d<=0 then
a:_onTempCartFreightTimerEnd()
return false
elseif b.rob_num>=e.grainCar_loot_num and(not b.is_same_legion)then
g.alertSuspend:showAlert(lang("translate_3919"))
sendNotification(g.noteConst.NOTE_LEGION_CROSS_FREIGHT_NO_ROB_TIME,b.id)
return false
end
a._tempCartInfo=LegionCrossFreightCartInfo:new(b)
local f=a._tempCartInfo.cart_tid
local h=a._cartDbReader:getRowById(f)
a._tempCartType=h.cartType
a._tempCartRemainTime=d
a._tempCartTimerId=g.timerManager:addTimer(1,a._onTempCartFreightTimerChange,a._onTempCartFreightTimerEnd,d,a,a)
return true
end
S[7806]=function(a,b)
local c=g.mainData.superMapData.productData or{}
if c[tostring(b.product_id)]and c[tostring(b.product_id)][tostring(b.gift_index)]then
local d=c[tostring(b.product_id)][tostring(b.gift_index)]
if d then
d:updateData({
server_id=b.server_id,
pid=b.pid,
uname=b.uname,
can_recv=true
})
end
else
local e={}
local f=GiftDto:new({
server_id=b.server_id,
pid=b.pid,
uname=b.uname,
can_recv=true
})
e[tostring(b.gift_index)]=f
c[tostring(b.product_id)]=e
end
g.mainData.superMapData:refreshStage()
sendNotification(g.noteConst.NOTE_CLANGIFT_DIRECT_RECHARGE_REFRESH)
end
S[7807]=function(a,b,c)if a._lastDataRef==b and a._lastIndex==c and b~=nil then return end a._lastDataRef=b a._lastIndex=c super.setData(a,b,c)b=b.data local d=a:getCopyId()local e=g.databaseManager.copyReader:getCopyInfoById(d)local f=e.exp_1_hero*g.mainData.userdata.level*b.totalNum a._expNumLbl:setText(tostring(f))for h,i in pairs(b.res)do b[h]=i end local j,k=a:getDropsReward(b)if#j==0 then a._noDropLbl:setVisible(true)else a._noDropLbl:setVisible(false)end a._listViewAdapter:resetData(j)a._copperNumLbl:setText(k)if true then return end end
S[7808]=function(a,b,c)
local d=Label:create()
d:setFontSize(22)
d:setColor(ccc3(0xff,0xc8,0x5c))
d:setAnchorPoint(ccp(0,0))
d:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
local e=Label:create()
e:setFontSize(22)
e:setColor(ccc3(0xff,0xff8,0xd0))
e:setAnchorPoint(ccp(0,0))
e:setText(string.format("  +%s",g.databaseManager.affixReader:getShowValue(b,c)))
local f=Layout:create()
f:setSize(CCSizeMake(100,30))
f:addChild(d)
local h=d:getSize()
e:setPositionX(h.width)
f:addChild(e)
return f
end
S[7809]=function(a)a._starContainer:removeAllChildrenWithCleanup(true)local b=a._dto.costItem local c=g.priceIconFactory:createIconByTable({g.priceTypeConst.ITEM,b[1][1],b[1][2]},g.priceTypeConst.TYPE_5,false,g.priceTypeConst.TIPS_TYPE_NONE,false,false)c:setBgVisible(false)a._starItem=c c:setPosition(ccp(0,0))a._starContainer:addChild(c)local d=proxy:getFirstCanLightId(a._dto.page)if proxy:checkIsLightenById(a._id)then g.util:shader(a._starContainer,0,true)a:_initLightenArmature()else g.util:shader(a._starContainer,1,true)if a._id==d then a:_initLightenArmature()else a:_disposeLightenArmature()end end end
S[7810]=function(a,b)
if b.isRecive then
a._img_get:setVisible(true)
a._btn_reward:setVisible(false)
elseif b.canRecive then
a._img_get:setVisible(false)
a._btn_reward:setVisible(true)
a._btn_reward:setTouchEnabled(true)
g.util:shader(a._btn_reward,0,false)
a._lb_reward:setColor(ccc3(255,248,208))
g.util.addLabelStroke(a._lb_reward,ccc3(179,42,0))
else
a._img_get:setVisible(false)
a._btn_reward:setVisible(true)
a._btn_reward:setTouchEnabled(false)
g.util:shader(a._btn_reward,1,false)
a._lb_reward:setColor(ccc3(255,255,255))
g.util.addLabelStroke(a._lb_reward,ccc3(72,72,72))
end
end
S[7811]=function(a,b,c)if not b then return b end local d=ccp(b:getPosition())local e=ccp(d.x-225,d.y)local f=ccp(d.x+20,d.y)local g=.3 local h=.05 b:setPosition(e)b:setOpacity(0)b:setVisible(true)local i=CCArray:create()i:addObject(CCMoveTo:create(g,f))i:addObject(CCFadeIn:create(.2))local j=CCArray:create()j:addObject(CCSpawn:create(i))j:addObject(CCMoveTo:create(h,d))j:addObject(CCCallFunc:create(function()if c then c()end end))b:runAction(CCSequence:create(j))end
S[7812]=function(a)if a.arm:isProgressLimit()then a.panel_talent:setVisible(false)a.label_max:setVisible(true)else local b=a.arm.progress_level+1 local c=a.arm.dbItem.progress_item_cost[b]local d=a.arm.dbItem.progress_item_cost_number[b]local e=a.arm.dbItem.progress_copper_cost[b]local f={}a.item_cost=f a.copper_cost=e if d[1]>0 then table.insert(f,{c[1],d[1]})end if d[2]>0 then table.insert(f,{c[2],d[2]})end a:updateItemCost(1,f[1])a:updateItemCost(2,f[2])a.label_cost:setText(e)end end
S[7813]=function(a)
local b=a._item.reinforce_level
local c=function()
local c={}
local d=a._itemListView:getShowAllCell()
for e,f in ipairs(d)do
table.insert(c,f:getIcon())
end
g.loadingManager:showBlankLoading()
a:playAdvanceCostFlyEffect(c,function()
if a.soulStoneMainPanel then
local c=function()
if a.soulStoneMainPanel then
local c=a:getShowAttrData(b)
a.soulStoneMainPanel:playAdvanceSucessEffect(1,c,function()
FormationTipUtil:showFcTip()
end,nil,true)
end
end
a.soulStoneMainPanel:playAdvanceEffect(c)
AudioEngine.playEffectByID(g.soundConst.SOUND_HERO_LV_UP)
end
a:_refreshLayout()
AudioEngine.playEffectByID(g.soundConst.SOUND_HERO_LV_UP)
g.loadingManager:hideBlankLoading()
end)
end
a._proxy:sendReinforceYanWu(a._item,c)
end
S[7814]=function(a)local b=a.item and a.item.dbItem and a.item.dbItem.id or nil local c=a.item and a.item.isActivate and true or false if not tolua.isnull(a.greatSealBg)then if a._lastBgTemplateId==b and a._lastBgActivate==c then a.greatSealBg:setDbInfo(a.item.dbItem)if not c then a.greatSealBg:isNotActivate()end return end a.greatSealBg:dispose()a.greatSealBg:removeFromParentAndCleanup(true)a.greatSealBg=nil end a._lastBgTemplateId=b a._lastBgActivate=c a.greatSealBg=GreatSealIconEffect:new()a.greatSealBg:setDbInfo(a.item.dbItem)a.panel_greatSeal:addChild(a.greatSealBg)a.greatSealBg:setPosition(ccp(0,0))if not c then a.greatSealBg:isNotActivate()end end
S[7815]=function(a,b,c)
local d=g.databaseManager.affixReader
local e=ccc3(0x2f,0xf1,0x35)
local f=Layout:create()
f:setSize(CCSizeMake(100,50))
local h=Label:create()
h:setFontSize(22)
h:setColor(e)
h:setAnchorPoint(ccp(0,0))
h:setPosition(ccp(100,0))
h:setText(d:getName(b))
f:addChild(h)
local i=string.format("+%s",d:getShowValue(b,c))
local j=Label:create()
j:setFontSize(22)
j:setColor(e)
j:setAnchorPoint(ccp(0,0))
j:setPosition(ccp(380,0))
j:setText(i)
f:addChild(j)
return f
end
S[7816]=function(a,b,c)
local d=nil
if a.colorHash[b.coorId]and a.colorHash[b.coorId].guildId==c then
d=a.colorHash[b.coorId].sp
a.colorHash[b.coorId].count=a.colorHash[b.coorId].count+1
else
if a.colorHash[b.coorId]and a.colorHash[b.coorId].sp then
a.colorHash[b.coorId].sp:removeFromParentAndCleanup(true)
a.colorHash[b.coorId]=nil
end
local e=a:getSpritePath(c)
d=CCSprite:createWithSpriteFrameName(e)
d:setPosition(a:getSpritePos(b))
a.batchNode:addChild(d)
a.colorHash[b.coorId]={sp=d,count=1,guildId=c}
end
return d
end
S[7817]=function(a)
a.isSMViewHide=not a.isSMViewHide
local b="clanContend_shouqi"
if a.isSMViewHide then
b="clanContend_shouqi2"
end
a.Button_shouhui:loadTextures(string.format("%s%s%s.png",g.resPathConst.UiSource,"clanContend/",b),"","",UI_TEX_TYPE_LOCAL)
a.btnsItem:moveHide(a.isSMViewHide)
a.smView:moveHide(a.isSMViewHide)
local c=nil
if a.isSMViewHide then
c=function()
a.Panel_left_adapter:setVisible(false)
a.Panel_right_adapter:setVisible(false)
a.smView:refreshEffect(true)
end
g.uiEffectUtil:playMoveTo(a.Panel_left_adapter,1,10,ccp(-400,0),c)
else
a.Panel_left_adapter:setVisible(true)
a.Panel_right_adapter:setVisible(true)
g.uiEffectUtil:playMoveTo(a.Panel_left_adapter,1,10,ccp(a.lx,a.ly))
end
end
S[7818]=function(a,b,c)
super.setData(a,b,c)
a._data=b
a._hasSoulStone=a:checkHasSoulStone()
a.lb_name:setText(b.dbItem.name)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a.lb_notenough:setText(b.dbItem.des)
a:composeStatus()
local d=a._data.num
local e=string.format("%s",d)
if(a._data.dbItem.frag_count and a._data.dbItem.frag_count>0)and not a._hasSoulStone then
e=string.format("%s/%s",d,a._data.dbItem.frag_count)
end
a.lb_num:setText(e)
a:addItemIcon(b)
end
S[7819]=function(a,b,c)
if(g.mainData.userdata.level<a.redArm_lv_limit)then
if(c)then
g.alertSuspend:showAlert(string.format(lang("armRed_8"),a.redArm_lv_limit))
end
return false
end
if(b["dbItem"]["red_cost_coin"]>g.mainData.userdata.copper)then
if(c)then
g.alertSuspend:showAlert(lang("armRed_1"))
end
return false
end
for d,e in ipairs(b["dbItem"]["red_cost"])do
local f=g.mainData.bagData:getNumByTempId(e[1])
if(f<e[2])then
local h=g.itemFactory:getRecord(e[1])
if(c)then
g.alertSuspend:showAlert(string.format(lang("armRed_2"),h["name"]))
end
return false
end
end
return true
end
S[7820]=function(a,b,c)
if(g.mainData.userdata.level<a.redTreasure_lv_limit)then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_4321"),a.redTreasure_lv_limit))
end
return false
end
if(b["dbItem"]["red_cost_coin"]>g.mainData.userdata.copper)then
if(c)then
g.alertSuspend:showAlert(lang("armRed_1"))
end
return false
end
for d,e in ipairs(b["dbItem"]["red_cost"])do
local f=g.mainData.bagData:getNumByTempId(e[1])
if(f<e[2])then
local h=g.itemFactory:getRecord(e[1])
if(c)then
g.alertSuspend:showAlert(string.format(lang("armRed_2"),h["name"]))
end
return false
end
end
return true
end
S[7821]=function(a,b,c)
local d=nil
local e=nil
if c=="item"then
d="id"
e=function(b)a:sortArmItemLower(b)end
elseif c=="hero"then
d="hid"
e=function(b)a:sortHeroLower(b)end
elseif c=="awake"then
d="id"
e=function(b)a:sortAwakeItemLower(b)end
end
local f={}
local g={}
for h=#b,1,-1 do
if a.selectedItemsTmpMap[b[h][d]]then
table.insert(g,b[h])
table.remove(b,h)
end
end
e(g)
for i,j in ipairs(g)do
table.insert(f,j)
end
for k,l in ipairs(b)do
table.insert(f,l)
end
return f
end
S[7822]=function(a,b,c,d)
a:clearItemMap()
for e,f in ipairs(b)do
if not f["text"]["expire_time"]or(f["text"]["expire_time"]and f["text"]["expire_time"]>g.timeManager:getServerTime())then
for h,i in ipairs(c)do
if f.dbItem.quality==i and g.util:getTblLen(a.sellMap)<g.databaseManager.currentConfigReader:getSellItemLimit()then
a.sellMap[f.id]=f
a.currentSelectedNum=a.currentSelectedNum+f.num
local j=f.dbItem["refinery_reward"]or f.dbItem["hero_refinery_reward"]
local k=j[1][3]
a.currentPrice=a.currentPrice+k*f.num
a.currentType=a.currentType or j[1][1]
end
end
end
end
end
S[7823]=function(a,b,c,d,e,f,g)
if e==nil then e=false end
local h=CCArmature:create(b)
d:addNode(h)
local i=h:getAnimation()
i:setMovementEventCallFunc(function(a,b)
if tonumber(b)==1 then
if(f)then f()end
if not e then
end
end
end)
local j=function()
if e then
i:play(c,-1,-1,1)
else
i:play(c,-1,-1,0)
end
end
if g and g>0 then
local k=CCArray:create()
k:addObject(CCDelayTime:create(g/60))
k:addObject(CCCallFunc:create(j))
h:runAction(CCSequence:create(k))
else
j()
end
return h
end
S[7824]=function(a)if SwapConst.OP_TREASURE==a._type then a:playTreasureSussEffect()else local b=function()a:updateLayout()a.SwapMainPanel:setIsPlayEffect()a._lst_add_info=nil a._real_scan_info=nil a._new_item_id=nil a._new_id_table=nil a._is_update_data=nil a._is_play_effect=nil end local c if SwapConst.OP_HERO==a._type then c=g.panelNameConst.swapHeroOkPanel elseif SwapConst.OP_AWAKEARM==a._type or SwapConst.OP_GODARM==a._type or SwapConst.OP_GODANIMAL==a._type or SwapConst.OP_BROCHURE==a._type then c=g.panelNameConst.swapItemOkPanel end if a._lst_add_info and a._real_scan_info and c then local d={}d.type=a._type d.info_left=a._lst_add_info d.info_right=a._real_scan_info d.call_back=b g.moduleManager.open(c,d)end end end
S[7825]=function(a,b)
local c,d=g.spendManager:checkIsEnoughByInfo(b.priceType1,0,false)
local e,f
if b.priceType2 then
if b.priceType2==g.priceTypeConst.ITEM then
if g.itemFactory:getItemTypeByTid(b["price2Id"])==g.itemConsts.ITEM_TYPE_ARM then
f=g.mainData.bagData:getArmNumByTempId(b["price2Id"])
elseif g.itemFactory:getItemTypeByTid(b["price2Id"])==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then
f=g.mainData.bagData:getGodAnimalNumByTempId(b["price2Id"])
else
f=g.mainData.bagData:getNumByTempId(b["price2Id"])
end
elseif b.priceType2==g.priceTypeConst.HERO then
f=g.mainData.herosData:getProgressHeroNum(b["price2Id"])
else
e,f=g.spendManager:checkIsEnoughByInfo(b.priceType2,0,false)
end
end
return d,f
end
S[7826]=function(a,b,c)
if type(b)~="table"then return end
local d={}
d.ReviveReduction=b.ReviveReduction
d.Uid=c
d.RoleName=g.mainData.userdata.uname
d.ServerId=g.mainData.userdata.server_id
d.Power=b.Power
d.GuildId=g.mainData.legionCrossServerData:getGuildID()
d.DressID=g.mainData.userdata.dress_id
d.TitleID=g.mainData.playerTitleData:getMyTitle()
d.AvatarID=g.mainData.userdata.avatar_id or 0
d.Quality=g.mainData.herosData:getMajorHeroInfo():getQuality()
d.UtID=g.mainData.userdata.utid
b.UserInfo=d
a.userSelfInfo=UserSelfInfoDto:new(b)
local e=b.UserWarInfo
local f={
UserWarInfo=e,
UserInfo=d
}
a:inserUserData(f)
end
S[7827]=function(a)
a.panel=g.baseJsonUI:new("UI_Shop_shortcutBuy_choose_cell")
a.img_bg=a.panel:getUIByName("Image_bg")
a.img_slot=a.panel:getUIByName("Image_slot")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_own=a.panel:getUIByName("Label_own")
a.img_select=a.panel:getUIByName("Image_select1")
a:addChild(a.panel)
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:setSize(CCSize(a.panel:getSize().width,a.panel:getSize().height))
a.panel:addTouchEventListener(function(b,c)a:selected(b,c)end)
a.tip_bg=ImageView:create()
a:addChild(a.tip_bg)
a.tip_bg:setPosition(ccp(10,95))
end
S[7828]=function(a)
a:removeItem()
local b=Layout:create()
local c=0
a.ware_buy_type=1
if a.ware_buy_type==2 then
c=20
end
a.items={}
local d=a.data.dbData.reward
for e,f in ipairs(d)do
local h=RewardItemCell:new()
local i={reward=f,max=#d,type=a.ware_buy_type,icon_type=g.priceTypeConst.TYPE_3}
h:setData(i,e)
b:addChild(h)
local j=5+((90+c)*(e-1))
h:setPosition(ccp(j,5))
a.items[e]=h
end
b:setSize(CCSizeMake(10+((90+c)*#d)-c,90))
a.ListView_showreward:pushBackCustomItem(b)
end
S[7829]=function(a,b)
if a._icon_armature then
a._icon_armature:removeFromParentAndCleanup(true)
end
a._icon_armature=nil
if not a._data then
if b then
a._panelAttr[b]:setVisible(false)
end
return
end
local c=false
for d=1,4 do
local e=a._data[d]
local f=a._labelAttr[a.index][d]
if e then
c=true
local h=g.databaseManager.affixReader:getAffixNameById(e[1])
local i=g.databaseManager.affixReader:getShowValue(e[1],e[2])
local j=h.."  "..i
if a._is_add_all then
j=string.format("%s%s",lang("translate_1060"),j)
end
f:setText(j)
else
f:setText(" ")
end
end
a._panelAttr[a.index]:setVisible(c)
end
S[7830]=function(a,b)local c=a.select_num+b local d=a.itemMax1+a.itemMax2 if c>d then c=d elseif c<0 then c=0 end if(c-a.select_num)>0 then local e=g.itemFactory:getRecord(181001).enhance_provide_exp or 1 local f=g.itemFactory:getRecord(181002).enhance_provide_exp or 1 local h=a.onceExpLimit or 0 local i=a.itemMax1*e local j=d if h<=i then j=math.ceil(h/math.max(1,e))else local k=h-i j=a.itemMax1+math.ceil(k/math.max(1,f))end if j<a.select_num then j=a.select_num end if c>j then c=j end end a:updateMaterilaNum(c)end
S[7831]=function(a,b,c)
local d=nil
local e=0
if c==DecomposeConst.BUTTON_REFINERY_ARM then
e,d=a:refineryArm(b)
elseif c==DecomposeConst.BUTTON_REFINERY_HERO then
e,d=a:refineryHero(b)
elseif c==DecomposeConst.BUTTON_REFINERY_AWAKE then
e,d=a:refineryAwake(b)
elseif c==DecomposeConst.BUTTON_REFINERY_PET then
e,d=a:refineryPet(b)
elseif c==DecomposeConst.BUTTON_REFINERY_SPIRIT then
e,d=a:refinerySpirit(b)
elseif c==DecomposeConst.BUTTON_REFINERY_GOD then
e,d=a:refineryGod(b)
elseif c==DecomposeConst.BUTTON_REFINERY_GOD_ANIMAL then
e,d=a:refineryGodAnimal(b)
elseif c==DecomposeConst.BUTTON_REFINERY_BROCHURE then
e,d=a:refineryBrochure(b)
elseif c==DecomposeConst.BUTTON_REFINERY_YANWU then
e,d=a:refineryYanWu(b)
end
g.rewardManager:addRewardsByFixTb(d,false)
return d
end
S[7832]=function(a)
if a._icon1 then
a._icon1:removeFromParentAndCleanup(true)
a._icon1=nil
end
if a._icon2 then
a._icon2:removeFromParentAndCleanup(true)
a._icon2=nil
end
a._icon1=g.priceIconFactory:createIconById(a._data[1][1],a._data[1][2],a._data[1][3],g.priceTypeConst.TYPE_3,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a._icon2=g.priceIconFactory:createIconById(a._data[2][1],a._data[2][2],a._data[2][3],g.priceTypeConst.TYPE_3,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a._iconPanel1:addChild(a._icon1)
a._iconPanel2:addChild(a._icon2)
a:_refreshCount()
end
S[7833]=function(a,b,c)
super.setData(a,b,c)
a._data=b
a.lb_name:setText(b.dbItem.name)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a.lb_level:setText(string.format("LV.%s",b.reinforce_level))
if b.progress_level<=0 then
a.lb_breakLevel:setVisible(false)
else
a.lb_breakLevel:setVisible(true)
a.lb_breakLevel:setText(string.format(lang("bag_advance"),b.progress_level))
end
local d=a._data:getHeroInfo()
if d then
a.lb_owner:setVisible(true)
a.lb_owner:setText(string.format(lang("bag_equip"),d:getName()))
else
a.lb_owner:setVisible(false)
end
a:addAttrPanel()
a:addItemIcon(b)
end
S[7834]=function(a)
a.panel=g.baseJsonUI:new("UI_godarm_handbook_reset")
a.listview=a.panel:getUIByName("ListView_reset")
a.costLab=a.panel:getUIByName("Label_cost")
a.cancelBtn=a.panel:getUIByName("Button_cancel")
a.confirmBtn=a.panel:getUIByName("Button_confirm")
a:addWidget(a.panel)
a.cancelBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.confirmBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a:setOutSideClose(true)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a.listview:setDirection(1)
a._listViewAdapter:regUI(a.listview,DecomposeGainItemCell,130,0,4,110,20)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setDataToUI()
end
S[7835]=function(a,b,c)
local d=g.databaseManager.affixReader
local e=ccc3(0x2f,0xf1,0x35)
local f=Layout:create()
f:setSize(CCSizeMake(100,50))
local h=Label:create()
h:setFontSize(22)
h:setColor(e)
h:setAnchorPoint(ccp(0,0))
h:setPosition(ccp(100,0))
h:setText(lang("translate_1060")..d:getName(b))
f:addChild(h)
local i=string.format("+%s",d:getShowValue(b,c))
local j=Label:create()
j:setFontSize(22)
j:setColor(e)
j:setAnchorPoint(ccp(0,0))
j:setPosition(ccp(350,0))
j:setText(i)
f:addChild(j)
return f
end
S[7836]=function(a)
a.panel=g.baseJsonUI:new("UI_devilsBoss_word")
a:addChild(a.panel)
a.label_name=a.panel:getUIByName("Label_name")
a.label_word2=a.panel:getUIByName("Label_word2")
a.label_attack=a.panel:getUIByName("Label_attack")
a.label_word3=a.panel:getUIByName("Label_word3")
a.panel_pop=a.panel:getUIByName("Panel_pop")
g.util.addLabelStroke(a.label_name,ccc3(0x5c,0x33,0x20))
g.util.addLabelStroke(a.label_word2,ccc3(0x5c,0x33,0x20))
g.util.addLabelStroke(a.label_attack,ccc3(0x5c,0x33,0x20))
g.util.addLabelStroke(a.label_word3,ccc3(0x5c,0x33,0x20))
a.panel_pop:setScale(0.1)
a.panel_pop:runAction(CCSequence:create(a:actonScaleArray()))
end
S[7837]=function(a)
local b=40
if a.record["type"]==g.heroUnionConst.UNION_TYPE_HERO_CONDITION then
local c=HeroUtil:getConditionHasNum(a.record["id"])
for d,e in ipairs(a.record["condition_icon"])do
local f=a:_createConditionIcon(e,a.record["icon_quality"][d],a.record["icon_tag"][d],d)
a.listview:pushBackCustomItem(f)
a.icon_list["type4:"..a.record["id"]..d]=f
local h=false
if d==1 then
h=true
else
if d<=c+1 then
h=true
end
end
if h then
f:setOpacity(255)
else
f:setOpacity(150)
end
end
else
for i,j in ipairs(a.record["use_ids"])do
local k=a:_createIcon(j)
a.listview:pushBackCustomItem(k)
end
end
end
S[7838]=function(a,b)
if not a.isForward then
a.totalSize=a.totalSize-a.v*b
end
a.offest=a.offest+a.as*b
if a.offest>=a.gap then
a.offest=a.offest-a.gap
end
for c,d in ipairs(a.arrowArry)do
d:setPositionX(a.gap*(c-1)+a.offest)
d:setVisible(d:getPositionX()<a.totalSize-d:getContentSize().width)
end
a:setSize(CCSize(a.totalSize,15))
a.dot[2]:setPositionX(a.totalSize)
if a.totalSize<=0 then
if a._schedulerId then
CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(a._schedulerId)
a._schedulerId=nil
end
if a.callback then
a.callback()
end
end
end
S[7839]=function(a)
a.giftMap={}
local b=a:getHavePoint()
local c=g.databaseManager.fashionBookPointReader:getAllIds()
for d,e in ipairs(c)do
local f=g.databaseManager.fashionBookPointReader:getRowById(e)
if f and f.point_need and b>=f.point_need then
table.insert(a.giftMap,f.hero_gift_id)
end
end
a.attrList_giftAddAll={}
for h,i in ipairs(a.giftMap)do
local j=g.databaseManager.herogiftReader:getRowById(i)
if(j["gift_type"]and j["attri_ids"])then
local k={}
for l,m in ipairs(j["attri_ids"])do
k[m[1]]=m[2]
end
local n={["type"]=j["gift_type"],["attrs"]=k}
table.insert(a.attrList_giftAddAll,n)
end
end
end
S[7840]=function(a)if not a.proxy:chatLimit()then return end local b=a.mainInputField:getText()if g.stringUtil.utfStrLen(b)>CHAT_INPUT_LIMIT then g.alertSuspend:showAlert(string.format(lang"chat_16",CHAT_INPUT_LIMIT))return end local c=function()if a.mainInputField then a.mainInputField:setText""end end if b~=""then if a.proxy.channel==ChatConst.CHAT_TAB_WORLD then a.proxy:sendWorldMessage(ChatConst.NORMAL_MSG,b,false,c)elseif a.proxy.channel==ChatConst.CHAT_TAB_PRIVATE then if a.initData.toName then a.proxy:sendPersonMessage(a.initData.server_id,a.initData.pid,ChatConst.NORMAL_MSG,b,a.initData.toName,a.initData.quality,c)else g.alertSuspend:showAlert(lang"chat_18")end end else g.alertSuspend:showAlert(lang"chat_19")end end
S[7841]=function(a)
local b=g.timeManager:getServerTime()
if b<a.MarchStartTime then
return{currentIndex=1,segmentElapsedTime=0}
end
if a.MarchEndTime and b>=a.MarchEndTime then
return{currentIndex=#a.MarchPath,segmentElapsedTime=0}
end
if not a.marchTimes or#a.marchTimes==0 then
return{currentIndex=1,segmentElapsedTime=0}
end
local c=math.max(0,b-a.MarchStartTime)
local d=0
for e=1,#a.marchTimes do
local f=a.marchTimes[e]
if f<=0 then
d=d+f
goto continue
end
d=d+f
if d>c then
local h=d-f
local i=c-h
local j=e
return{
currentIndex=j,
segmentElapsedTime=i
}
end
::continue::
end
return{
currentIndex=#a.MarchPath,
segmentElapsedTime=0
}
end
S[7842]=function(a)
local b=""
local c=""
local d=""
local e=g.mainData.legionCrossServerMemberData:getAllMemberNum()
local f=g.mainData.legionCrossServerMemberData:getAllApplyNum()
local h=g.mainData.legionCrossServerMemberData:getMemberOnlineNum()
local i=g.mainData.legionCrossServerData:getMemberLimit()
if a._member_type==a._cur_type then
a._btn_refuse:setVisible(false)
b=lang("legion_online_number")..":"
c=string.format("%s/",h)
d=tostring(e)
elseif a._apply_type==a._cur_type then
b=lang("legion_all_number")..":"
c=string.format("%s/",e)
d=tostring(i)
if f>0 then
a._btn_refuse:setVisible(true)
else
a._btn_refuse:setVisible(false)
end
end
a._lb_num_name:setText(b)
a._lb_onlin_num:setText(c)
a._lb_num_limit:setText(d)
end
S[7843]=function(a)
local b="soul_affix_cost"
local c={}
local d=nil
local e=a:getRealQualityNum()
d=a._dbData["soul_quality_cost"..a._qualityLock][e]
c[1]={id=d[3],num=d[4],item=a.item}
local f=g.mainData.bagData:getNumByTempId(d[3])
a.costIsEnough=f>=d[4]
if a._selectedChooseTwo and a._aimAttrLock~=-1 then
d=a._dbData[b..a._qualityLock][e]
c[2]={id=d[3],num=d[4],item=a.item}
local h=g.mainData.bagData:getNumByTempId(d[3])
a.costIsEnough=(h>=d[4])and a.costIsEnough
end
a._itemCostListView:resetData(c)
end
S[7844]=function(a,b)local c=a._panel:getUIByName"Button_add"local d=a._panel:getUIByName"Button_select"local e=ccp(d:getPosition())e=d:getParent():convertToWorldSpace(e)e=a._panel:convertToNodeSpace(e)local f=ccp(c:getPosition())f=c:getParent():convertToWorldSpace(f)f=a._panel:convertToNodeSpace(f)local h=ccp(e.x-40,e.y+80)local i=ccp(f.x+40,f.y+40)local j=function()if b then b()end end local k="jsonUI/publicSource/icon/public_icon_bezier.png"g.bezierGrainUtil:startMotion(a._panel,k,5,.2,.02,e,f,h,i,1,.3,nil,j)AudioEngine.playEffectByID(g.soundConst.SOUND_SWAP_EFFECT_1)end
S[7845]=function(a)
a.giftMap={}
local b=g.databaseManager.heroDressBookPointReader:getAllIds()
for c,d in ipairs(b)do
local e=g.databaseManager.heroDressBookPointReader:getRowById(d)
if e and e.point_need and(tonumber(a.point)or 0)>=e.point_need then
table.insert(a.giftMap,e.hero_gift_id)
end
end
a.attrList_giftAddAll={}
for f,h in ipairs(a.giftMap)do
local i=g.databaseManager.herogiftReader:getRowById(h)
if(i["gift_type"]and i["attri_ids"])then
local j={}
for k,l in ipairs(i["attri_ids"])do
j[l[1]]=l[2]
end
local m={["type"]=i["gift_type"],["attrs"]=j}
table.insert(a.attrList_giftAddAll,m)
end
end
end
S[7846]=function(a)
local b=a.proxy:getSelfRankInfo(a.curPage)
a.lable_rank:setText(b.rank)
a.lable_rank:setVisible(b.rank>3)
a.image_place:setVisible(b.rank<4)
if b.rank>4 then
b.rank=4
end
local c={"public_icon_rank1","public_icon_rank2","public_icon_rank3","public_icon_rank_common"}
local d=string.format("%s%s.png",g.resPathConst.PublicSourceIcon,c[b.rank])
a.image_place:loadTexture(d)
a.lable_num:setText(g.util.dealNumToWanStr(tonumber(b.fight_force)))
local e=string.format("<tp=2,c=dc3737,>%s@|<tp=2,c=9c7d43,>[@|<tp=2,c=9c7d43,>s%d@|<tp=2,c=9c7d43,>]@|",b.guild_name,b.guild_sid%10000)
a:_createTitle(a.lable_name,e)
local f=tonumber(b.guild_icon or 0)
local h=g.databaseManager.clanIconReader:getIconPathById(f)
a.image_Icon:loadTexture(h)
end
S[7847]=function(a)
local b={}
local c={}
local d={}
if(a.heroItems)then
for e,f in pairs(a.heroItems)do
table.insert(c,f)
end
end
if(a.bagItems)then
for g,h in pairs(a.bagItems)do
table.insert(d,h)
end
end
table.sort(c,SoulStoneUtil.sortItem)
table.sort(d,SoulStoneUtil.sortItem)
local i=ListViewTitleDto:new()
i:setData(lang("hero_spirit_16"))
table.insert(b,i)
for j,k in ipairs(d)do
table.insert(b,k)
end
local l=ListViewTitleDto:new()
l:setData(lang("hero_spirit_17"))
table.insert(b,l)
for m,n in ipairs(c)do
table.insert(b,n)
end
return b
end
S[7848]=function(a)
local b={}
local c={}
local d={}
if(a.heroItems)then
for e,f in pairs(a.heroItems)do
table.insert(c,f)
end
end
if(a.bagItems)then
for g,h in pairs(a.bagItems)do
table.insert(d,h)
end
end
table.sort(c,SpiritUtil.sortItem)
table.sort(d,SpiritUtil.sortItem)
local i=ListViewTitleDto:new()
i:setData(lang("hero_spirit_16"))
table.insert(b,i)
for j,k in ipairs(d)do
table.insert(b,k)
end
local l=ListViewTitleDto:new()
l:setData(lang("hero_spirit_17"))
table.insert(b,l)
for m,n in ipairs(c)do
table.insert(b,n)
end
return b
end
S[7849]=function(a,b)
if a.buyPanel then
g.moduleManager.close(a.buyPanel)
end
if not a.currentSelect then a:_freshShopList()return end
local c=b.data.ret
if c=="auto"or c=="check"then
g.alertSuspend:showAlert(lang("shop_base_view_goods_timeout"))
return
end
local d=b.data.buyNum
local e={a.currentSelect.rewardFormat[1],a.currentSelect.rewardFormat[2],a.currentSelect.rewardFormat[3]*d}
if a.currentSelect.dbShopItem.ware_type==1 then
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
elseif a.currentSelect.dbShopItem.ware_type==0 then
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
end
g.rewardListInfoManager:showInfo({e},nil,g.rewardListInfoManager.xinxianying)
g.rewardManager:addRewardByFixSingleData(e,false)
a:_freshShopList()
a:checkRedPoint()
end
S[7850]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_click_build_cell2_2")
a:addChild(a.panel)
a.Image_tishi=a.panel:getUIByName("Image_tishi")
a.Image_tx=a.panel:getUIByName("Image_tx")
a.Label_geren_name=a.panel:getUIByName("Label_geren_name")
a.Label_juntuan_name=a.panel:getUIByName("Label_juntuan_name")
a.Label_zhanli_num=a.panel:getUIByName("Label_zhanli_num")
a.Label_tili_num=a.panel:getUIByName("Label_tili_num")
a.Image_zhuangtai=a.panel:getUIByName("Image_zhuangtai")
a.Image_zhuangtai2=a.panel:getUIByName("Image_zhuangtai2")
a.Button_fight=a.panel:getUIByName("Button_fight")
a.Label_tips=a.panel:getUIByName("Label_tips")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
g.util.addLabelStroke(a["Label_geren_name"],ccc3(0,0,0))
end
S[7851]=function(a)
if hasNotification(g.superMapConst.CC_PUSH_BUILD_GUILD_CHANGE,a)then
removeNotification(g.superMapConst.CC_PUSH_BUILD_GUILD_CHANGE,a)
end
if hasNotification(g.superMapConst.CC_PUSH_USER_STATE_CHANGE,a)then
removeNotification(g.superMapConst.CC_PUSH_USER_STATE_CHANGE,a)
end
if hasNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)then
removeNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_BEGIN,a)
end
if hasNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_END,a)then
removeNotification(g.superMapConst.CC_PUSH_BUILD_BATTLE_END,a)
end
if hasNotification(g.superMapConst.CC_PUSH_ENTER_MAP,a)then
removeNotification(g.superMapConst.CC_PUSH_ENTER_MAP,a)
end
if hasNotification(g.superMapConst.CC_PUSH_USER_POS_CHANGE,a)then
removeNotification(g.superMapConst.CC_PUSH_USER_POS_CHANGE,a)
end
if hasNotification(g.superMapConst.CC_PUSH_BUILD_HP_CHANGE,a)then
removeNotification(g.superMapConst.CC_PUSH_BUILD_HP_CHANGE,a)
end
if hasNotification(g.superMapConst.CC_NOTE_GOTO_BATTLE_LIST,a)then
removeNotification(g.superMapConst.CC_NOTE_GOTO_BATTLE_LIST,a)
end
end
S[7852]=function(a,b)
a.item=b
a.label_name:setText(b.dbItem.name)
a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a.label_level:setText(string.format("LV.%s",b["reinforce_level"]))
local c=b:getHeroInfo()
local d=nil
if(c)then
d=string.format(lang("hero_spirit_13"),c:getName())
else
d=" "
end
a.label_hero:setText(d)
if(a.item["formationPos"])then
a.button_equip:setTitleText(lang("hero_spirit_14"))
a.button_equip:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal.png")
else
a.button_equip:setTitleText(lang("hero_spirit_15"))
a.button_equip:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal_press.png")
end
a:addIcon()
a:addAttr(a.item["attrMap"])
end
S[7853]=function(a,b)
a.lb_name:setText(b.dbItem.name)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a._listViewAdapter:resetData(a:checkStronghLink(b.dbItem))
if b.tempItemType==g.itemConsts.ITEM_TYPE_FRAGMENT or b.tempItemType==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT or b.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT then
a.lb_have:setText(string.format("%s/%s",b.num+a._fixNum,b.dbItem.frag_count))
elseif b.tempItemType==g.itemConsts.ITEM_TYPE_HEROFRAGMENT then
local c=g.databaseManager.heroReader:getRowById(b.dbItem.composit_hero_id).frag_count
a.lb_have:setText(string.format("%s/%s",b.num+a._fixNum,c))
else
a.lb_have:setText(b.num)
end
a:addItemIcon(b.dbItem.id)
end
S[7854]=function(a,b)
if a.buyPanel then
g.moduleManager.close(a.buyPanel)
end
local c=b.data.buyNum
local d=b.data.ret
if d=="auto"or d=="check"then
g.alertSuspend:showAlert(lang("shop_base_view_goods_timeout"))
return
end
local e={a.currentSelect.rewardFormat[1],a.currentSelect.rewardFormat[2],a.currentSelect.rewardFormat[3]*c}
if a.currentSelect.dbShopItem.ware_type==1 then
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
elseif a.currentSelect.dbShopItem.ware_type==0 then
AudioEngine.playEffectByID(g.soundConst.SOUND_MISSION_GAIN)
end
g.rewardListInfoManager:showInfo({e},nil,g.rewardListInfoManager.xinxianying)
g.rewardManager:addRewardByFixSingleData(e,false)
a._listViewAdapter:resetData(a.proxy:getGoodItemsByType(g.shopConst.COUNTRY_1))
a:checkRedPoint()
end
S[7855]=function(a,b)
if b=="processed"then
g.alertSuspend:showAlert(lang("translate_3581"))
elseif b=="no privilege"then
g.alertSuspend:showAlert(lang("translate_3582"))
elseif b=="try again"then
g.alertSuspend:showAlert(lang("translate_3583"))
elseif b=="joined"then
g.alertSuspend:showAlert(lang("translate_3584"))
elseif b=="wrongId"then
g.alertSuspend:showAlert(lang("translate_3585"))
elseif b=="joincd"then
g.alertSuspend:showAlert(lang("translate_3586"))
elseif b=="leader"then
g.alertSuspend:showAlert(lang("translate_3587"))
elseif b=="kick leader"then
g.alertSuspend:showAlert(lang("translate_3588"))
elseif b=="vice_kick_vice"then
g.alertSuspend:showAlert(lang("translate_3589"))
elseif b=="no_guild"then
g.alertSuspend:showAlert(lang("translate_3590"))
elseif b=="rob grain"then
g.alertSuspend:showAlert(lang("translate_4041"))
else
return false
end
return true
end
S[7856]=function(a,b,c)
local d=g.itemFactory:getItemTypeByTid(b)
if(d==g.itemConsts.ITEM_TYPE_AWAKE)then
local e=0
local f=0
local h=g.mainData.bagData:getItemByTempId(b)
for i,j in ipairs(h)do
if(j~=c)then
if not j["progress_level"]or j["progress_level"]<=0 then
e=e+1
end
end
end
local k=g.itemFactory:getRecord(b)
local l=k["red_universal_awake_id"][1]
if(l)then
local m,n=l[1],l[2]
f=math.floor(g.mainData.bagData:getNumByTempId(m)/n)
Logger.showInfo("universal_awake_info--%s",f)
end
Logger.showInfo("universal_awake_info--%s",k["red_universal_awake_id"])
return e+f,e
else
return g.mainData.bagData:getNumByTempId(b)
end
end
S[7857]=function(a)a.panel=g.baseJsonUI:new"UI_Bag_hecheng"a.img_icon=a.panel:getUIByName"Image_icon"a.lb_name=a.panel:getUIByName"Label_name"a.lb_have=a.panel:getUIByName"Label_ownNum"a.lb_nums=a.panel:getUIByName"Label_num"a.bt_use=a.panel:getUIByName"Button_use"a.bt_use:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))a:addWidget(a.panel)a:setOutSideClose(true)a._pageNavigator=PageNavigator:new()a._pageNavigator:regUI(a.panel:getUIByName"Button_reduce",a.panel:getUIByName"Button_add",a.lb_nums,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:setItemInfo(a._data)end
S[7858]=function(a)
a.panel_name=g.baseJsonUI:new("UI_main_name")
a.lb_name=a.panel_name:getUIByName("Label_name")
a.img_bg=a.panel_name:getUIByName("Image_bg")
a.panel_name:setPosition(ccp(-110,100))
a.panel_name:setAnchorPoint(CCPoint(0.5,0))
a:addChild(a.panel_name,4)
a.panel_name:setVisible(false)
a.panel_name2=g.baseJsonUI:new("UI_main_name2")
a.lb_name2=a.panel_name2:getUIByName("Label_name")
g.util.addLabelStroke(a.lb_name2,ccc3(0,0,0))
a.img_bg2=a.panel_name2:getUIByName("Image_bg")
a.panel_name2:setPosition(ccp(0,150))
a.panel_name2:setAnchorPoint(CCPoint(0.5,0))
a:addChild(a.panel_name2,4)
a.panel_name2:setVisible(false)
a:setLabelStroke()
end
S[7859]=function(a,b)
a.item=b
a.label_name:setText(b.dbItem.name)
a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a.label_level:setText(string.format("LV.%s",b["reinforce_level"]))
local c=b:getHeroInfo()
local d=nil
if(c)then
d=string.format(lang("hero_spirit_13"),c:getName())
else
d=" "
end
a.label_hero:setText(d)
if(a.item["formationPos"])then
a.button_equip:setTitleText(lang("hero_spirit_14"))
a.button_equip:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal.png")
else
a.button_equip:setTitleText(lang("hero_spirit_15"))
a.button_equip:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal_press.png")
end
a:addIcon()
a.label_skill_des:setText(a:getSkillDes())
end
S[7860]=function(a,b)
local c=b[1]
local d={}
local e=0
local f=0
local g=c.gold_level_attr_index
local h=c["dbItem"]["gold_cost"]
local i=c["dbItem"]["gold_cost_num"]
local j=c["dbItem"]["gold_cost_coin_num"]
for k=1,g do
local l=h[k]
local m=i[k]
for n,o in pairs(l)do
if m[n]>0 then
d[o]=(d[o]or 0)+m[n]
end
end
e=e+j
end
local p=nil
if c.to_gold_tid then
p=c.to_gold_tid
else
p=c.dbItem.id
end
local q={}
q[p]=1
local r=a:itemComposeTable(q,a:awakeDecompose(d),e)
return r,e,d,p,f
end
S[7861]=function(a,b)
local c=b[1]
local d={}
local e=0
local f=0
local g=c.gold_level_attr_index
local h=c["dbItem"]["gold_cost"]
local i=c["dbItem"]["gold_cost_num"]
local j=c["dbItem"]["gold_cost_coin_num"]
for k=1,g do
local l=h[k]
local m=i[k]
for n,o in pairs(l)do
if m[n]>0 then
d[o]=(d[o]or 0)+m[n]
end
end
e=e+j
end
local p=nil
if c.to_gold_tid then
p=c.to_gold_tid
else
p=c.dbItem.id
end
local q={}
q[p]=1
local r=a:itemComposeTable(q,a:petDecompose(d),e)
return r,e,d,p,f
end
S[7862]=function(a,b)
local c=b[1]
local d={}
local e=0
local f=0
local g=c.gold_level_attr_index
local h=c["dbItem"]["gold_cost"]
local i=c["dbItem"]["gold_cost_num"]
local j=c["dbItem"]["gold_cost_coin_num"]
for k=1,g do
local l=h[k]
local m=i[k]
for n,o in pairs(l)do
if m[n]>0 then
d[o]=(d[o]or 0)+m[n]
end
end
e=e+j
end
local p=nil
if c.to_gold_tid then
p=c.to_gold_tid
else
p=c.dbItem.id
end
local q={}
q[p]=1
local r=a:itemComposeTable(q,a:treasureDecompose(d),e)
return r,e,d,p,f
end
S[7863]=function(a,b,c)
b=b.dbItem["union_hero"]
if b==nil then return end
local d=#b
local e=d*_cellHeight+_titleHeight
local f=0
for g=d,1,-1 do
f=f+1
local h=b[g][1]
local i=b[g][2]
local j=GodArmJiBanCell:new()
j:setData(h,i)
j:setPositionY(_cellHeight*(f-1)+5)
a.panel_info:addChild(j)
end
a.panel_title:setPositionY(_cellHeight*d+10)
a.panel_info:setSize(CCSizeMake(a.panel_info:getSize().width,e-_titleHeight))
a.panel:setSize(CCSizeMake(a.panel:getSize().width,e))
a:setSize(CCSizeMake(a.panel:getSize().width,e))
end
S[7864]=function(a)
a.listView_price:removeAllItems()
local b=a._proxy:getCommomQuickCost()
local c={}
local d=b["costItem"]
for e,f in ipairs(b["costRes"])do
for h,i in pairs(f)do
c[h]=(c[h]or 0)+i
end
end
for j,k in pairs(c)do
local l=ShopCommonQuickResultCostCell:new()
local m=g.priceIconFactory:getPriceIconPath(j)
l:setData(k,m)
a.listView_price:pushBackCustomItem(l.panel)
end
for n,o in pairs(d)do
local p=ShopCommonQuickResultCostCell:new()
local q=g.databaseManager.smallIconReader:getRowById(n)
local r=string.format("%s%s.png",g.resPathConst.GameImage,q.path)
p:setData(o,r)
a.listView_price:pushBackCustomItem(p.panel)
end
end
S[7865]=function(a)local b=a.item.dbItem if a.type==TYPE_DEFAULT then a.button_change:setVisible(false)a.button_discharge:setVisible(false)a.image_red:setVisible(false)else a.button_change:setVisible(true)a.button_discharge:setVisible(true)local c=FormationUtil:isHaveBetterYanWu(a.item.formationPos,a.item.yanWuPos)a.image_red:setVisible(c)end a.label_name:setText(b.name)local d=ccc3(g.qualityColourConst.getColourByQualityId(b.quality))a.label_name:setColor(d)if a.is_other_view then a.label_owner:setText" "else local e=a.item:getHeroInfo()if e then local f=e:getName()a.label_owner:setText(string.format(lang"arm_equiped_hero",f))else a.label_owner:setText" "end end a:addYanWuBg()a:_checkRedPoint()end
S[7866]=function(a)
local b=a.proxy:getPlayerInfoById(a.record.id)
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
local d=b["dress_id"]
local e=g.databaseManager.heroReader:getRowById(b.utid)
local f=e["motion_id"]
if(d)then
local h=(a.record["isProtagonist"]==1)
if(h)then
local i=g.databaseManager.fashionReader:getRowById(d)
f=i["model"][i.sex]
end
end
c.motion_id=f
c.path="hero/"
local j=g.actionDisplayManager:getActionSprite(c)
j:playArmature(g.fightConst.STAND_)
j:dispose()
a.Panel_player:addNode(j)
j:setScale(0.8)
a.heroSprite=j
a.Label_name:setText(string.format("S%s.%s",b["server_id"]%10000,b.uname))
end
S[7867]=function(a,b,c)
super.setData(a,b,c)
a._data=b
a._type=b.tempItemType
a.lb_name:setText(b.dbItem.name)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a.lb_level:setText(string.format("LV.%s",b.reinforce_level))
if b.progress_level<=0 then
a.lb_breakLevel:setVisible(false)
else
a.lb_breakLevel:setVisible(true)
a.lb_breakLevel:setText(string.format(lang("bag_advance"),b.progress_level))
end
local d=a._data:getHeroInfo()
if d then
a.lb_owner:setVisible(true)
a.lb_owner:setText(string.format(lang("bag_equip"),d:getName()))
else
a.lb_owner:setVisible(false)
end
a:addAttrPanel()
a:addItemIcon(b)
end
S[7868]=function(a,b,c,d,e,f,g,h)
if b and c then
d=d or ccp(0,0)
e=e or 0
h=h or 1
local i=false
local j=a._effect_cache[b]
if j then
i=true
j:setVisible(true)
j:setScale(1)
j:setZOrder(e)
else
j=CCArmature:create(b)
if f then
c:addChild(j,e)
else
c:addNode(j,e)
end
end
j:setPosition(d)
local k=j:getAnimation()
k:setSpeedScale(h)
k:playWithIndex(0)
k:setMovementEventCallFunc(function(a,b,c)
if 1==b then
if i then
j:setVisible(false)
k:setSpeedScale(1)
else
j:removeFromParentAndCleanup(true)
end
if g then
g()
end
end
end)
return j
end
end
S[7869]=function(a,b)
if a._listView then
a._listView:dispose()
a._listView=nil
end
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_att"),SoulStoneAttCell,42,1,1,200,0)
local c={}
for d,e in ipairs(a._item["attrMap"])do
local f={}
f["is_all"]=true
f["att_name"]=e[1]
f["att_num"]=g.databaseManager.affixReader:getShowValue(e[1],e[2])
local h=e[3]
if h and(not b)then
local i=h-e[2]
f["add_value"]=g.databaseManager.affixReader:getShowValue(e[1],i)
end
table.insert(c,f)
end
if a._listView then
a._listView:resetData(c)
end
end
S[7870]=function(a,b)
if not b or next(b)==nil then return end
for c,d in ipairs(b)do
local e=d.rm
local f=d.add
if e and f then
if e.guildId==a.userData.userSelfInfo.BaseUserInfo.GuildId then
local h=a.guildsData:getGuildInfoById(f.guildId)
local i=g.databaseManager.superMapCityReader:getRowById(f.buildId)
local j={40,i.city_name,h.GuildName,h.ServerId}
sendNotification(g.noteConst.PALY_MAIN_POP,j)
elseif f.guildId==a.userData.userSelfInfo.BaseUserInfo.GuildId then
local k=a.guildsData:getGuildInfoById(e.guildId)
local l=g.databaseManager.superMapCityReader:getRowById(f.buildId)
local m={39,k.GuildName,k.ServerId,l.city_name}
sendNotification(g.noteConst.PALY_MAIN_POP,m)
end
end
end
end
S[7871]=function(a,b)
local c=g.itemFactory:getRecord(b)
local d=g.itemFactory:getItemTypeByTid(b)
a.lb_name:setText(c.name)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(c.quality)))
a._listViewAdapter:resetData(a:checkStronghLink(c))
local e=g.mainData.bagData:getNumByTempId(b)+a._fixNum
if d==g.itemConsts.ITEM_TYPE_FRAGMENT or d==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT or d==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT then
a.lb_have:setText(string.format("%s/%s",e,c.frag_count))
elseif d==g.itemConsts.ITEM_TYPE_HEROFRAGMENT then
local f=g.databaseManager.heroReader:getRowById(c.composit_hero_id).frag_count
a.lb_have:setText(string.format("%s/%s",e,f))
else
a.lb_have:setText(e)
end
a:addItemIcon(b)
end
S[7872]=function(a,b)
local c={}
local d={}
for e,f in pairs(b["va_member"])do
local g=tonumber(e)
local h={}
local i=f["uid"]
h["uid"]=i
h["uname"]=f["uname"]
h["utid"]=f["utid"]
h["pid"]=f["pid"]
h["quality"]=f["quality"]or 1
h["dress_id"]=f["dress_id"]
h["guild_id"]=f["guild_id"]
h["fight_force"]=f["fight_force"]
h["vip"]=f["vip"]or 1
h["enter_time"]=f["enter_time"]
h["level"]=f["level"]
h["rank"]=g
c[i]=h
local j={}
j["uid"]=i
j["enter_time"]=f["enter_time"]
d[g]=j
end
return c,d
end
S[7873]=function(a)
local b=a.data.progress
local c=a.data.sData.num
if c~=nil then
if b>c then
b=c
end
a.progressLab:setText(string.format("(%d/",b))
a.numMaxLab:setText(string.format("%d)",c))
else
a.numMaxLab:setText(" ")
a.progressLab:setText(" ")
end
if a.data.gotten then
a.getBtn:setVisible(false)
a.goBtn:setVisible(false)
a.gottenImg:setVisible(true)
g.util:shader(a.panel,1,true)
else
a.gottenImg:setVisible(false)
g.util:shader(a.panel,0,true)
if b>=c then
a.getBtn:setVisible(true)
a.goBtn:setVisible(false)
else
a.getBtn:setVisible(false)
a.goBtn:setVisible(true)
end
end
end
S[7874]=function(a,b,c)
super.setData(a,b,c)
if a._icon then
a._icon:dispose()
a._icon=nil
end
if a.data.utid==nil then
a.panel_empty:setVisible(true)
return
else
a.panel_empty:setVisible(false)
end
a._icon=HeadIcon:new()
local d={
utid=b.utid,
size=SIZE[a._sizeType],
quality=b.quality,
fashionId=b.dress_id,
frameId=b.avatar,
}
a._icon:setData(d)
a._icon.playerTitle:setVisible(false)
a:addChild(a._icon)
a._icon:setPosition(a._iconPos)
local e,f=a:getPosition()
Logger.showTrace("cell位置："..e.." "..f)
e,f=a._icon:getPosition()
Logger.showTrace("icon位置："..e.." "..f)
end
S[7875]=function(a,b,c)
super.setData(a,b,c)
local d=a.data.rank
if#d==1 then
a.lb_rank:setVisible(true)
if a._cellType=="3"then
if d[1]==1 then
a.lb_rank:setText(lang("translate_4138"))
else
a.lb_rank:setText(lang("translate_4139"))
end
else
a.lb_rank:setText(string.format(lang("translate_2113"),d[1]))
end
for e=1,3 do
a["img_rank"..e]:setVisible(false)
end
else
a.lb_rank:setVisible(true)
for f=1,3 do
a["img_rank"..f]:setVisible(false)
end
a.lb_rank:setText(string.format(lang("translate_2114"),d[1],d[2]))
end
local g=a.data.reward
a._listView:resetData(g)
end
S[7876]=function(a)
local b=function()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a._data.dbItem["reward"])
a:button_status()
end
if not a.proxy:checkIsAct()then
g.alertSuspend:showAlert(lang("solo_not_begin"))
return
end
if a._data.dbItem.reward_type==1 then
a.proxy:recieveReward(a._data,0,b)
elseif a._data.dbItem.reward_type==2 then
g.moduleManager.open(g.panelNameConst.bagItemChoosePanel,{data=a._data.dbItem.reward,
id=a._data.id,
sureCb=function(b)
local c=function()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{a._data.dbItem["reward"][b.index]})
a:button_status()
end
a.proxy:recieveReward(a._data,b.index,c)
end})
end
end
S[7877]=function(a,b)
super.ctor(a,b)
a.proxy=GreatSealProxy:ins()
a.qualityEffectList={}
a.qualityEffectList[5]="bright_book_cheng"
a.qualityEffectList[6]="bright_book_hong"
a.qualityEffectList[7]="bright_book_jin"
a.qualityEffectList[8]="bright_book_anjin"
a.qualityEffectList[9]="bright_book_zijin"
a.qualityEffectList[10]="bright_book_caijin_down"
a.qualityEffectList[11]="bright_book_panjin"
a.qualityEffectList[12]="bright_book_liujin"
for c,d in pairs(a.qualityEffectList)do
g.assetManager:loadRes("common/"..d)
end
g.assetManager:loadRes("common/shuaiyinTX_zbbg")
g.assetManager:loadRes("common/halidom_idle_slot_effect")
g.assetManager:loadRes("common/frame_9")
g.assetManager:loadRes("common/frame_10")
g.assetManager:loadRes("common/frame_11")
g.assetManager:loadRes("common/frame_12")
g.assetManager:loadRes("common/frame_13")
local e=1
a.proxy:checkDataAvialable(function()a:run(e)end)
end
S[7878]=function(a,b)
local c=b[1]
local d={}
local e=c.reinforce_level
local f=c.advance_level
for h=1,e do
local i=g.databaseManager.counsellorArmLevelCostReader:getRowById(h)
local j=i["cost_"..c.dbItem.lv_up_cost][1]
d[j[1]]=(d[j[1]]or 0)+j[2]
end
for k=1,f do
local l=c.dbItem.star_cost[k]
d[l[1]]=(d[l[1]]or 0)+l[2]
end
local m=a:itemComposeTable({},d,0)
local n={[c.dbItem.id]=1}
for o,p in pairs(n)do
table.insert(m,{g.priceTypeConst.ITEM,o,p})
end
return m
end
S[7879]=function(a,b)
local c=g.mainData.superMapMapData:getUserData()
local d=c.userSelfInfo
local e=g.databaseManager.clanContendReader:getRowById(1)
local f=g.timeManager:getServerTime()
local h=d.ReviveReduction or 0
local i=d.LastDeadTime+e["reborn_CD"]-h-f
i=((i>0)and{i}or{0})[1]
local j=e["free_life"]-d.FreeReviveNum
a.reviveItem=e["free_life_item"]
local k=c:getSelfBaseUserWarInfo()
local l=k.State
a.maskFun(l==g.superMapConst.EGuildWarUserState.GWUS_DEAD)
a:setVisible(l==g.superMapConst.EGuildWarUserState.GWUS_DEAD)
if i>0 then
a:addTime(i)
end
local m=a.reviveItem[1][3]
a.Label_fuhuo_num:setText(m)
a.Image_di2:setVisible(j>0)
end
S[7880]=function(a,b,c)
if not b then
return
end
AudioEngine.playEffectByID(g.soundConst.SOUND_MATERIAL_COST_ICON)
for d,e in pairs(b)do
if e and not tolua.isnull(e)then
local f=ccp(e:getPosition())
f=e:getParent():convertToWorldSpace(f)
f=a.panel:convertToNodeSpace(f)
f.x=f.x+50
f.y=f.y+50
g.uiEffectUtil:playArmatureOnce("baowujinglian_ui_1",nil,ccp(40,40),1,e,2)
local h="jsonUI/publicSource/icon/public_icon_bezier.png"
g.bezierGrainUtil:startMotion(a.panel,h,10,0.5,0.01,f,ccp(324,300),
ccp(f.x-30,f.y+150),ccp(f.x-100,f.y+75),
0.7,0.1,nil,c)
c=nil
end
end
end
S[7881]=function(a)
local b=a._panel:getUIByName("Button_label1")
local c=a._panel:getUIByName("Button_label2")
a._tabButtons=TabButtonList:new()
a._btn_list={b,c}
local d={}
d[b]=function()a:tabBtnsHandler(1)end
d[c]=function()a:tabBtnsHandler(2)end
a._tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),
ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local e=nil
local f=pageMap[a._cur_build_id]
for g,h in pairs(f)do
if not e then
if a._cur_page==h then
e=g
end
end
end
a._tabButtons:setButtons(d)
a._tabButtons:setDefaultSelect(a._btn_list[e])
a._tabButtons:setAllDefaultSound()
a:setTabBtnInfo()
end
S[7882]=function(a,b)a:addItemIcon(b)a.lb_name:setText(a._composeData.name)local c=0 if a._type then a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._composeData.init_quality)))c=math.floor(a._data.num/a._data.frag_count)else if a._data.type==g.itemConsts.NORMAL_FRAGMENT then c=math.floor(a._data.num/a._data.dbItem.composite_number)else c=math.floor(a._data.num/a._data.dbItem.frag_count)end a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._composeData.quality)))end a.lb_have:setText(c)local d=c>USEMAX and USEMAX or c a._pageNavigator:regPageInfo(d,1)if d>1 then a._pageNavigator:setCurrentPage(d)end end
S[7883]=function(a,b)
if not b then
return
end
a:clearData()
local c=b["pid"]
local d=b["utid"]
local e=b["quality"]
local f=b["dress_id"]
local h=b["avatar_id"]or 0
local i="note_ranklist_user_head"
local j="note_ranklist_head_icon"
a._note_head_icon=string.format("%s_%s_%s",j,c,d)
if not hasNotification(a._note_head_icon,a)then
regNotification(a._note_head_icon,a.addHeadHandler,a)
end
a._img_head=g.userHeadManager:getUserHead(c,nil,80,80,d,a._note_head_icon,e,f)
a:addHeadImage()
a._head_frame=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,h,
nil,g.priceTypeConst.TYPE_2)
a._head_frame:setHeadFrameId(h,80)
a._head_frame:setAnchorPoint(ccp(0.5,0.5))
a._img_bg_icon:addChild(a._head_frame)
end
S[7884]=function(a,b,c)
local d=#b["dbItem"]["star_cost"]
if(b["star_level"]>=d)then
return false
end
local e=b["star_level"]+1
local f=b["dbItem"]["star_cost"][e]
local h=b["dbItem"]["star_cost_num"][e]
local i=b["dbItem"]["star_cost_coin"][e]
f={f}
h={h}
if(i>g.mainData.userdata.copper)then
if(c)then
g.alertSuspend:showAlert(lang("armRed_1"))
end
return false
end
for j,k in ipairs(f)do
local l=g.itemFactory:getRecord(k)
if g.mainData.bagData:getNumByTempId(k)<h[j]then
if(c)then
g.alertSuspend:showAlert(string.format(lang("armRed_2"),l["name"]))
end
return false
end
end
return true
end
S[7885]=function(a)local b={}b.Button_wash=function()a:onButtonWash()end b.Button_cancel=function()a:onButtonCancel()end b.Button_replace=function()a:onButtonReplace()end b.Button_herochange=function()a:onButtonHeroChange()end b.Button_lock=function()a:onButtonLock()end b.Button_attrshow=function()a:onButtonAttrShow()end b.Image_autowash_bg1=function()a:onAutoWashBg(1)end b.Image_autowash_bg2=function()a:onAutoWashBg(2)end b.Panel_choose1=function()a:onButtonSelectWashCost(1)end b.Panel_choose2=function()a:onButtonSelectWashCost(2)end b.Button_luckyReward1=function()a:onBox(1)end b.Button_luckyReward2=function()a:onBox(2)end b.Button_introduction=function()g.moduleManager.open(g.panelNameConst.introductionPanel,80)end return b end
S[7886]=function(a,b)
if(b==nil)then
return false
end
if(g.mainData.userdata.red_arm_close)then
return false
end
if(ArmConst.isArm(b["type"]))then
if(b["dbItem"]["if_red"]==1)then
if(ArmRedProxy:ins():isCanToRed(b))then
return true
end
end
elseif(ArmConst.isTreasure(b["type"]))then
if(b["dbItem"]["if_red"]==1)then
if(ArmRedProxy:ins():isTreasureCanToRed(b))then
return true
end
end
elseif(ArmConst.isAwake(b["type"]))then
if(b["dbItem"]["if_red"]==1)then
if(ArmRedProxy:ins():isAwakeCanToRed(b))then
return true
end
end
elseif(ArmConst.isPet(b["type"]))then
if(PetProxy:ins():isPetCanBreak(b))then
return true
end
end
return false
end
S[7887]=function(a,b)
local c=function(b)
return a.proxy:getTaskDataByTaskId(b)
end
local d=function(a,b)
return b[2]~=0
end
local e=function(a,b)
return b[1]>=a["num"]and b[2]==0
end
table.sort(b,function(a,b)
local f=c(a["id"])
local g=c(b["id"])
local h,i=d(a,f),d(b,g)
local j,k=e(a,f),e(b,g)
if j~=k then
if j then
return true
end
if k then
return false
end
end
if h~=i then
if i then
return true
end
if h then
return false
end
end
if a["id"]~=b["id"]then
return a["id"]<b["id"]
end
end)
end
S[7888]=function(a)a._lb_name:setText(a.arm.dbItem.name)local b=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))a._lb_name:setColor(b)a._lb_class:setText(string.format("%s",a.arm.dbItem.item_class))a._lb_quality:setText(string.format(lang"translate_2096",g.qualityColourConst.getQualityNameById(a.arm.dbItem.quality)))a._lb_quality:setColor(b)local c=a.arm:getHeroInfo()if c then local d=c:getName()local e=string.format(lang"arm_equiped_hero",d)a._lb_owner:setText(e)else a._lb_owner:setText" "end if ArmConst.isArm(a.arm.type)then a._star:setStarNum(a.arm.star_rank)else a._star:setStarNum(a.arm.star_level)end a:updateCondition()end
S[7889]=function(a)a.img_guang=a.panel:getUIByName"Image_guang"a.panel_over=a.panel:getUIByName"Panel_over"a.panel_cut=a.panel:getUIByName"Panel_cut"local b=CCArray:create()b:addObject(CCDelayTime:create(1/60))local c=CCCallFunc:create(function()AudioEngine.playEffectByID(80)end)b:addObject(c)a:runAction(CCSequence:create(b))g.uiEffectUtil:playArmature("juntuanzhandouTX_jiesuan","juntuanzhandouTX_jiesuan",ccp(0,0),1,a.panel_over)local d=ccp(a.img_guang:getPositionX(),a.img_guang:getPositionY())a.img_guang:setPositionX(1136)g.uiEffectUtil:playMoveTo(a.img_guang,1,11,d)g.uiEffectUtil:playArmature("zhandoushengliTX_hengfu_guang","zhandoushengliTX_hengfu_guang",ccp(a.panel_cut:getSize().width*.5,0),11,a.panel_cut)a:_panelMove()end
S[7890]=function(a)
a.panel=g.baseJsonUI:new("UI_Decompose_RebornSelectCell")
a.img_slot=a.panel:getUIByName("Image_item")
a.lb_name=a.panel:getUIByName("Label_name")
a.bt_choose=a.panel:getUIByName("Button_choose")
a.lb_level=a.panel:getUIByName("Label_levelNum")
a.lb_break=a.panel:getUIByName("Label_break")
a.lb_breakNum=a.panel:getUIByName("Label_breakNum")
a.bt_choose:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:addChild(a.panel)
a.bt_choose:setTitleText(lang("decompose_bt_select_tip"))
a:setSize(CCSize(a.panel:getSize().width,a.panel:getSize().height))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[7891]=function(a)if a.is_ban_button then return end local b=true if b then local c local d=a.select_oneKeyIndex_map[a.select_attr_index]if d then local e=a.oneKeyIndex_quality_map[a.select_attr_index][d]c=function()local b=function()a.proxy:sendOneKeyWash(a.heroInfo,a.select_attr_index,e,a._select_cost_type,function(b)a:onWashFinish()g.moduleManager.open(g.panelNameConst.heroWashAutoResultPanel,b)end)end if a.proxy.is_close_heroWashAutoAlert then b()else local c={}c.callback=b c.cost_type=a._select_cost_type g.moduleManager.open(g.panelNameConst.heroWashAutoAlertPanel,c)end end else c=function()a.proxy:sendDoWash(a.heroInfo,a.select_attr_index,a._select_cost_type,function()a:onWashFinish()end)end end a:checkLastWashId(a.select_attr_index,c)end end
S[7892]=function(a)local b,c=a._pageDto:getAllAttrListExceptTheLast()for d=1,#b do local e=a["_rewardLbl"..d]if e then local f=a:_groupAttrInfoByArr(b[d])e:setText(f)e:quickShowEnd()else end end local h=#b for i=1,#c do local j=a["_rewardLbl"..(i+h)]if j then local k=a:_groupAttrInfoByArr_all(c[i])j:setText(k)j:quickShowEnd()else end end local l=a["_rewardLbl"..MAX_STAR_NUM]local m=g.databaseManager.astrolabeReader:getAstrolabeDto(a._pageDto.astrolabeIds[#a._pageDto.astrolabeIds])l:setText(m.description)l:quickShowEnd()a:_initStarMotion()a._rewardIcon:resetData(m)a._titleLbl:setText(a._pageDto.name)a._titleLbl:quickShowEnd()end
S[7893]=function(a,b)
a.reward=b["reward"]
a.login_num=b["days"]
a.ware_buy_type=b["ware_buy_type"]
a.dayImg:setText(a.login_num)
local c=a.proxy:getMonthSignNum()
if c>a.login_num then
c=a.login_num
end
a.Label_progress:setText(string.format("%s/%s",c,a.login_num))
if a.ware_buy_type==2 then
a._listViewAdapter:regUI(a._list_view,ActivityItemCell,125,5,1,105,0)
else
a._listViewAdapter:regUI(a._list_view,ActivityItemCell,100,5,1,105,0)
end
local d={}
for e=1,#a.reward do
d[e]={reward=a.reward[e],max=#a.reward,type=a.ware_buy_type,isShowName=false}
end
a._listViewAdapter:resetData(d)
a:setBtnState()
end
S[7894]=function(a,b)
local c=b.data
local d=c.carriageIndex
if c.inviteType==a._dataClass.INVITE_DEF then
a._tempInfo.defender[d]={}
a._tempWidgetTable[d]:setData({},d)
a._proxy:funcTip("取消押镖邀请 当前defender",a._dataClass:getTempNewCartInfo(a._type).defender)
elseif c.inviteType==a._dataClass.INVITE_PASSENGER then
local e=a._tempInfo.passenger[d]
local f=-1
for g,h in ipairs(e)do
if h.cross_guild_uid==c.playerData.cross_guild_uid then
f=g
break
end
end
if f>0 then
table.remove(a._tempInfo.passenger[d],f)
a._proxy:funcTip("踢出乘客 当前Passenger",a._tempInfo.passenger)
a._carriageTable[5-d]:setData(d)
else
a._proxy:funcTip(string.format("无法踢出该车厢玩家 %s",d),e)
end
end
end
S[7895]=function(a,b)
local c={}
local d,e,f=a:rebornAwake(b)
local h={}
for i,j in pairs(e)do
if g.itemFactory:getItemTypeByTid(i)==g.itemConsts.ITEM_TYPE_AWAKE then
h[i]=j
else
table.insert(c,{g.priceTypeConst.ITEM,i,j})
end
end
local k=a:refineryAwakeGetReward(h)
d=d+(k[g.priceTypeConst.COPPER]or 0)
if d>0 then
table.insert(c,{g.priceTypeConst.COPPER,0,d})
end
if f>0 then
table.insert(c,{g.priceTypeConst.GOLD,0,f})
end
local l=k[g.priceTypeConst.REBEL_COIN]or 0
if l>0 then
table.insert(c,{g.priceTypeConst.REBEL_COIN,0,l})
end
return d,c
end
S[7896]=function(a,b)
local c={}
local d,e=a:rebornArm(b)
local f=0
for h,i in pairs(e)do
local j=g.itemFactory:getRecord(h)
if g.itemFactory:getItemTypeByTid(h)==g.itemConsts.ITEM_TYPE_ARM then
f=f+j["refinery_reward"][1][3]*i
else
table.insert(c,{g.priceTypeConst.ITEM,h,i})
end
end
local k=a:refineryGetReward(b,"refinery_reward")
d=d+(k[g.priceTypeConst.COPPER]or 0)
if d>0 then
table.insert(c,{g.priceTypeConst.COPPER,0,d})
end
local l=(k[g.priceTypeConst.TOWER_COIN]or 0)+f
if l>0 then
table.insert(c,{g.priceTypeConst.TOWER_COIN,0,l})
end
return d,c
end
S[7897]=function(a,b,c)
local d=a.color_graphs[b].vexs
local e=c
local f=#c
local g=a.color_graphs[b].arcs
local h=function(a,b)
local c={}
for d,e in ipairs(b)do
for f,g in ipairs(a)do
if e==g then
table.insert(c,f)
end
end
end
return c
end
local i=h(d,e)
for j=#d,1,-1 do
local k=g[j]
for l,m in ipairs(i)do
table.remove(k,m)
end
end
for n,o in ipairs(i)do
table.remove(g,o)
end
for p,q in ipairs(i)do
a.color_graphs[b].vexnum=a.color_graphs[b].vexnum-1
table.remove(d,q)
end
end
S[7898]=function(a)a.datas["1"]={}a.datas["1"].active_one={}a.datas["1"].active_two={}a.datas["1"].active_three={}a.datas["1"].daily_reward=1 a.datas["1"].discount=1 a.datas["1"].recharge={reward={},recharge_num=0}for b,c in ipairs(a.listData[1][2].active_ids)do local d={achieveId=c,isGet=0,isReceive=0,number=0}table.insert(a.datas["1"].active_one,d)end for e,f in ipairs(a.listData[1][1].active_ids)do local g={achieveId=f,isGet=0,isReceive=0,number=0}table.insert(a.datas["1"].active_three,g)end end
S[7899]=function(a)
a.layout=g.baseJsonUI:new("UI_clanContend_main_liucheng_cell")
a:addWidget(a.layout)
local b=a.proxy:getPageData()
a.timeLabel=a.layout:getUIByName("Label_time")
a.timeLabel:setText(string.format(lang("translate_3627"),b[SuperMapTimeUtil:getTotalSession()]))
for c=1,4 do
for d=1,5 do
local e=a.layout:getUIByName(string.format("Label_opponent_%d_%d",c,d))
local f=lang("translate_3628")
local h=a.data[tostring(c)]
if h and h[d]then
f=string.format("<tp=1,c=813d25,>%s@|<tp=2,c=9c7d43,>[@|<tp=2,c=9c7d43,>s%d@|<tp=2,c=9c7d43,>]@|",h[d].guild_name,h[d].guild_sid%10000)
end
e:setText("")
a:_createTitle(e,f)
end
end
a.layout:addEvent(a:createEventTable())
a.layout:addTouchBeginSoundMap(a:createTabSound())
end
S[7900]=function(a)
local b=function(b)
a:showMask(b)
end
a.btnsItem=SuperMapBtnsItem:new()
a.priceItem=SuperMapPriceItem:new()
a.reviveItem=SuperMapReviveItem:new(b)
a.chatItem=SuperMapChatItem:new()
a.timeItem=SuperMapTimeItem:new()
a.victoryTipsItem=SuperMapVictoryTipsItem:new()
a:addWidget(a.reviveItem)
a:addWidget(a.timeItem)
a:addWidget(a.priceItem)
a:addWidget(a.victoryTipsItem)
a.Panel_left_adapter:addChild(a.chatItem)
a.Panel_right_adapter:addChild(a.btnsItem)
g.util:adapterNodePosition(a.Panel_right_adapter,false)
g.util:adapterNodePosition2(a.priceItem,false)
g.util:adapterNodePosition(a.timeItem,true)
g.util:adapterNodePosition(a.priceItem,true)
g.util:adapterNodePosition(a.btnsItem,true)
g.util:adapterNodePosition(a.chatItem,false)
end
S[7901]=function(a,b)
local c,d,e
local f=b[1][1]
local h=b[1][2]
if f==g.shopConst.SHOP_REWARD_PLAYER_LEVEL then
elseif f==g.shopConst.SHOP_REWARD_ARENA_RANKING then
d,c,e=lang("shop_reward_tip1_1"),h,lang("shop_reward_tip1_2")
elseif f==g.shopConst.SHOP_REWARD_LEGION_LEVEL then
d,c,e=lang("shop_reward_tip2_1"),h-g.mainData.legionData:getGuildLevel(),lang("shop_reward_tip2_2")
elseif f==g.shopConst.SHOP_REWARD_ITEM_USE_NUM then
elseif f==g.shopConst.SHOP_REWARD_REBEL_SINGLE_DAMAGE then
elseif f==g.shopConst.SHOP_REWARD_TOWER_LEVEL then
d,c,e=lang("shop_reward_tip3_1"),h-(g.mainData.dotaData.normal_max_layer or 0),lang("shop_reward_tip3_2")
elseif f==g.shopConst.SHOP_REWARD_VIP_LEVEL then
end
a.label_tip1:setText("")
a:createTipText(d,c,e)
a:addIcon()
a:_initPic()
end
S[7902]=function(a,b)
local c=0
local d={}
for e,f in ipairs(b)do
if f.reinforce_exp>0 then
c=c+f.reinforce_cost
d=a:getTreasureExpReward(f.reinforce_exp)
end
if f.progress_level>0 then
local g=f.progress_level
local h=f.dbItem.progress_item_cost
local i=f.dbItem.progress_item_cost_number
local j=f.dbItem.progress_copper_cost
for k=1,g do
for l,m in ipairs(h[k])do
if d[m]==nil then
d[m]=i[k][l]
else
d[m]=d[m]+i[k][l]
end
end
c=c+j[k]
end
end
if d[f.templateId]==nil then
d[f.templateId]=1
else
d[f.templateId]=d[f.templateId]+1
end
end
return c,d
end
S[7903]=function(a,b,c)
a.Button_battle:setVisible(false)
a.Image_same:setVisible(false)
local d=a.userSelfInfo.BaseUserInfo.Uid
local e=b.Uid
if a.userSelfInfo.BaseUserInfo.Uid==b.Uid then
return
end
if a.userSelfInfo.BaseUserInfo.GuildId==b.GuildId then
a.Image_same:setVisible(true)
else
a.Button_battle:setVisible(true)
if a.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId==a.buildInfo.BuildId and
not a.buildInfo:checkUserIsFight(e)
and not a.buildInfo:checkUserIsFight(d)
and c.State==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK
and a.userSelfInfo.BaseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK then
a.Button_battle:setTouchEnabled(true)
g.util:shader(a.Button_battle,0,true)
else
a.Button_battle:setTouchEnabled(false)
g.util:shader(a.Button_battle,1,true)
end
end
end
S[7904]=function(a,b,c)
a.Button_fight:setVisible(false)
a.Label_tips:setVisible(false)
local d=a.selfInfo.BaseUserInfo.Uid
local e=b.Uid
if a.selfInfo.BaseUserInfo.Uid==b.Uid then
return
end
if a.selfInfo.BaseUserInfo.GuildId==b.GuildId then
a.Label_tips:setVisible(true)
else
a.Button_fight:setVisible(true)
if a.selfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId==a.buildInfo.BuildId and
not a.buildInfo:checkUserIsFight(e)
and not a.buildInfo:checkUserIsFight(d)
and c.State==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK
and a.selfInfo.BaseUserWarInfo.State==g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK then
a.Button_fight:setTouchEnabled(true)
g.util:shader(a.Button_fight,0,true)
else
a.Button_fight:setTouchEnabled(false)
g.util:shader(a.Button_fight,1,true)
end
end
end
S[7905]=function(a)
local b=nil
local c=nil
if a.is_monster then
local d=g.databaseManager.monsterReader:getRowById(a.htid)
b=d["motion_id"]
else
local e=g.databaseManager.heroReader:getInfoById(a.htid)
if e["lh_id"]then
c=e["lh_id"]
end
b=e.motion_id
end
if c then
a.armature=g.spineSpriteManager:getLihuiSprite(c)
a.armature:setScale(0.8)
a.armature:setPosition(ccp(0,0))
a.shadowImg:addChild(a.armature,1)
else
local f={type=g.modelConst.MT_NPC,motion_id=b,npcData={}}
a.armature=g.actionDisplayManager:getActionSprite(f)
a.armature:setScaleX(-2)
a.armature:setScaleY(2)
a.armature:setPosition(ccp(0,0))
a.shadowImg:addNode(a.armature,1)
end
end
S[7906]=function(a)
local b={}
b["Button_receive"]=function()
local b=g.timeManager:getServerTime()
a.limitReciveTime=a.beginAccTime+a.minAccTime
if b<a.limitReciveTime then
local c=string.format(lang("translate_3759"),g.timeUtil:getTimeString(a.limitReciveTime-b))
g.alertSuspend:showAlert(c)
return
end
local d=function(b)
a.beginAccTime=b.start_time
a.buildInfo=b.build_info
local c=b.reward
if not next(c)then
local d=string.format(lang("translate_3760"))
g.alertSuspend:showAlert(d)
return
end
g.rewardManager:addRewardsByFixTb(c,false)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c)
a:refreshRewardListView(b)
sendNotification(g.superMapConst.CC_NOTE_REFRESH_ONHOOK_RED,b)
a:updateTimer()
a:close()
end
a.proxy:sendReceiveOnHook(d)
end
return b
end
S[7907]=function(a,b)local c=a.panel:getUIByName"Button_realwash_attr1"local d=a.panel:getUIByName"Button_realwash_attr2"local e=a.panel:getUIByName"Button_realwash_attr3"local f=a.panel:getUIByName"Button_realwash_attr4"a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local g={c,d,e,f}a.btnList=g local h={}h[c]=function()a:_tabBtnsHandler(1)end h[d]=function()a:_tabBtnsHandler(2)end h[e]=function()a:_tabBtnsHandler(3)end h[f]=function()a:_tabBtnsHandler(4)end a.tabButtons:setButtons(h)a.tabButtons:setBtnList(g)end
S[7908]=function(a,b,c,d)
local e=Label:create()
e:setFontSize(22)
e:setColor(ccc3(0xce,0xba,0xad))
e:setAnchorPoint(ccp(0,0))
e:setPositionX(0)
local f=Label:create()
f:setFontSize(22)
f:setColor(ccc3(0xce,0xba,0xad))
f:setAnchorPoint(ccp(0,0))
if d then
e:setColor(ccc3(0x52,0xf9,0x1e))
f:setColor(ccc3(0x52,0xf9,0x1e))
end
e:setText(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
f:setText(g.databaseManager.affixReader:getShowValue(b,c))
local h=Layout:create()
h:setSize(CCSizeMake(200,30))
h:addChild(e)
f:setPositionX(140)
h:addChild(f)
return h
end
S[7909]=function(a)local b=a._panel:getSize()local c=10/FrameRate a.bgImg:setVisible(true)a.bgImg:setScale(0)a.bgImg:setOpacity(0)local d=CCArray:create()d:addObject(CCScaleTo:create(c,1.2))d:addObject(CCFadeIn:create(c))local e=4/FrameRate local f=CCArray:create()f:addObject(CCSpawn:create(d))f:addObject(CCScaleTo:create(e,1))f:addObject(CCCallFunc:create(function()local b=ccp(a.bgImg:getPosition())b.y=b.y+a.bgImg:getSize().height*.5 UIEffectUtil:playArmature("zhandoushengliTX_hengfu_guang",nil,b,-1,a._panel)AudioEngine.playEffectByID(g.soundConst.SOUND_LEGION_BUILD_SUCCESS)end))a.bgImg:runAction(CCSequence:create(f))end
S[7910]=function(a,b)
a._attrPanel=Layout:create()
a._attrPanel:setSize(a.panel_attr:getSize())
for c,d in ipairs(b)do
local e=a:createLabel(d[1],d[2])
a._attrPanel:addChild(e)
if c==1 then
e:setPosition(ccp(10,a.panel_attr:getSize().height-30))
elseif c==2 then
e:setPosition(ccp(60+e:getSize().width,a.panel_attr:getSize().height-30))
elseif c==3 then
e:setPosition(ccp(10,a.panel_attr:getSize().height-30*2))
elseif c==4 then
e:setPosition(ccp(60+e:getSize().width,a.panel_attr:getSize().height-30*2))
end
end
a.panel_attr:addChild(a._attrPanel)
end
S[7911]=function(a,b)
a._iconSize=100
local c=ccc3(g.qualityColourConst.getColourByQualityId(a._data.dbItem.quality))
a.lb_name:setText(a._data.dbItem.name)
a.lb_name:setColor(c)
a.frame:loadTexture(ColorMap[a._data.dbItem.quality])
a.icon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a._data.dbItem.small_pic))
a.frame:setSize(CCSize(a._iconSize,a._iconSize))
a.icon:setScale(0.8)
if a._data.isActivate==true then
g.util:shader(a.img_slot,0,true)
else
g.util:shader(a.img_slot,1,true)
end
if a._data:getHeroInfo()then
a.img_equip:setVisible(true)
else
a.img_equip:setVisible(false)
end
a.img_red:setVisible(a:checkRedPoint())
end
S[7912]=function(a,b)
local c=b[1]
local d={}
local e=0
local f=nil
local h=nil
local i=c:getGoldRank()
local j=c:getRedRank()
if i>0 then
d,e,f=a:godGoldRank(c)
if f.godArm_red_rank>0 then
local k={}
local l=0
k,l,h=a:godRedRank(f)
d=a:combineMap(k,d)
e=e+l
end
else
d,e,h=a:godRedRank(c)
end
local m=a:itemComposeTable({},d,e)
local n={}
if h then
n[h.dbItem["id"]]=1
elseif f then
n[f.dbItem["id"]]=1
end
for o,p in pairs(n)do
table.insert(m,{g.priceTypeConst.ITEM,o,p})
end
return m
end
S[7913]=function(a,b,c)
super.setData(a,b,c)
a.id=b
a.data=a._dataClass._rechargeDbReader:getRowById(a.id)
for d=1,3 do
a["img_icon"..d]:setVisible(a.id==d)
end
a.lb_desc:setText(a.data.name_des)
a.lb_desc:setSize(CCSizeMake(330,88))
if a.data.pack_type==1 then
a.lb_desc:setPositionY(-10)
else
a.lb_desc:setPositionY(5)
end
a.lb_desc:ignoreContentAdaptWithSize(false)
a.lb_num:setText(a._dataClass._myGift[a.data]or 0)
a.lb_name:setText(a.data.name or lang("ui_4169"))
Logger.showTrace("\t礼包类型 = "..a.data.pack_type)
a.panel:getUIByName("Label_tips"):setVisible(a.data.pack_type==2)
a._useNum=0
a:refreshUseBtn()
end
S[7914]=function(a,b)
a.currentSelect=b
a.proxy.currentItem=a.currentSelect
if a.currentSelect.dbShopItem.ware_type==0 then
a.proxy:shopBuy(a.currentSelect.dbShopItemId,a.currentSelect.dbShopItemId,1,0)
else
if a.proxy.select==true then
local c=function()
a.proxy:shopBuy(a.currentSelect.gid,a.currentSelect.dbShopItemId,a:getBuyTimes(a.currentSelect))
end
a:checkGoldMoney(a.currentSelect,a:getBuyTimes(a.currentSelect),c)
else
if a.currentSelect:getCanBuyNum()==1 then
local d=function()
a.proxy:shopBuy(a.currentSelect.gid,a.currentSelect.dbShopItemId,1)
end
a:checkGoldMoney(a.currentSelect,1,d)
else
a.buyPanel=g.shopManager.shopBuyPanel[a.proxy.shopType]
g.moduleManager.open(a.buyPanel,a.currentSelect)
end
end
end
end
S[7915]=function(a,b,c)
local d,e=b:getPosition()
local f=b:getSize()
local h=b:getParent():convertToWorldSpace(ccp(d,e))
if c==true then
h=b:getParent():convertToWorldSpace(ccp(d+f.width/2,e-f.height/2))
elseif c==false then
h=b:getParent():convertToWorldSpace(ccp(d+f.width/2,e+f.height/2))
end
h=g.util:adapterPosition(h,false)
if a._guideDto.isLock then
g.guideUIManager:lockScreen(h,f.width/2,f.height/2)
if a._guideDto.isBlackBg then
g.guideUIManager:setBlack(h,f.width/2,f.height/2)
end
end
g.guideUIManager:showGuideFrame(h,f.width/2,f.height/2)
end
S[7916]=function(a,b,c,d)
a:setWatchFightStateShow()
a.Panel_tishi:setVisible(false)
a.Panel_start:setVisible(false)
a.Panel_end:setVisible(false)
a.Panel_moshi:setVisible(false)
a.phase=b
if b==SuperMapConst.COMPETITION_PHASE.COMPETITION_PREPARE then
a.Panel_start:setVisible(true)
a.timeLabel=a.Label_start_time
a.moshiFlag=true
elseif b==SuperMapConst.COMPETITION_PHASE.PROTECT_PHASE then
a.Label_tishi:setText(lang("translate_3656"))
a.Panel_tishi:setVisible(true)
a.timeLabel=a.Label_tishi_time
a.moshiFlag=true
elseif b==SuperMapConst.COMPETITION_PHASE.CONFUSED_PHASE then
a.Panel_tishi:setVisible(true)
a.Label_tishi:setText(lang("translate_3657"))
a.timeLabel=a.Label_tishi_time
a.moshiFlag=false
else
a.timeLabel=a.Label_tishi_time
a.moshiFlag=false
end
local e=g.timeManager:getServerTime()
if d-e>0 then
a:addTime(d-e)
end
end
S[7917]=function(a)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_ENTER_MAP,function(b)a:onPushEnterMap(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_CHANGE_POS,function(b)a:onPushChangePos(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_STATE_CHANGE,function(b)a:onPushStateChange(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_REVIVE,function(b)a:onPushRevive(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_MARCH,function(b)a:onPushMarch(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_ENERGY_CHANGE,function(b)a:onPushEnergyChange(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_POINTS_CHANGE,function(b)a:onPushPointChange(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_USER_POWER_CHANGE,function(b)a:onPushPowerChange(b)end)
SuperMapNetwork:regPushCallback(g.netConst.SC_CC_BATTLE_RESULT,function(b)a:onPushBattleResult(b)end)
end
S[7918]=function(a)
a.img_guang=a.panel:getUIByName("Image_guang")
a.panel_over=a.panel:getUIByName("Panel_over")
a.panel_cut=a.panel:getUIByName("Panel_cut")
local b=CCArray:create()
b:addObject(CCDelayTime:create(1/60))
local c=CCCallFunc:create(function()
AudioEngine.playEffectByID(80)
end)
b:addObject(c)
a:runAction(CCSequence:create(b))
g.uiEffectUtil:playArmature("juntuanzhandouTX_jiesuan","juntuanzhandouTX_jiesuan",ccp(0,0),1,a.panel_over)
local d=ccp(a.img_guang:getPositionX(),a.img_guang:getPositionY())
a.img_guang:setPositionX(1136)
g.uiEffectUtil:playMoveTo(a.img_guang,1,11,d)
g.uiEffectUtil:playArmature("zhandoushengliTX_hengfu_guang","zhandoushengliTX_hengfu_guang",ccp(a.panel_cut:getSize().width*.5,0),11,a.panel_cut)
a:_panelMove()
end
S[7919]=function(a)
a.labelName1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.before_item.dbItem.quality)))
a.labelName2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.after_item.dbItem.quality)))
local b=string.format("%s+%s",a.before_item.dbItem.color,a.before_item.progress_level)
if a.before_item.progress_level==0 then
b=string.format("%s",a.before_item.dbItem.color)
end
a.labelName1:setText(b)
a.labelName2:setText(string.format("%s+%s",a.after_item.dbItem.color,a.after_item.progress_level))
local c=g.databaseManager.herogiftReader:getRowById(a.after_item.dbItem.yanghun_affix[a.after_item.progress_level+1])
if c then
a.haveGift=true
a.label_unlock:setText(c["name"])
a.label_des:setText(" ")
a.des=c["des"]or"des"
end
end
S[7920]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_fight_main")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
a.Button_start:setVisible(false)
a.Button_juntuan:setVisible(false)
a.Button_chongsheng:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
g.util:adapterNodePosition(a.Button_shouhui,false)
g.util:adapterNodePosition2(a.Button_shouhui,false)
local function b(b,c)
if c==TOUCH_EVENT_BEGAN then
a.sMap:setClickSwitch(true)
elseif c==TOUCH_EVENT_ENDED then
local d=function()
a.sMap:setClickSwitch(false)
end
g.uiEffectUtil:delayDoCallback(a.Panel_mengban,1,d)
elseif c==TOUCH_EVENT_MOVED then
elseif c==TOUCH_EVENT_CANCELED then
a.sMap:setClickSwitch(false)
end
end
a.Panel_click:addTouchEventListener(b)
a.lx,a.ly=a.Panel_left_adapter:getPosition()
end
S[7921]=function(a)if hasNotification(g.noteConst.NOTE_STAR_SOUL_CLOSE,a)then removeNotification(g.noteConst.NOTE_STAR_SOUL_CLOSE,a)end g.mainData.userdata:updateFc()g.assetManager:removeRes(ASTROLABE_EFFECT_URL_1)g.assetManager:removeRes(ASTROLABE_EFFECT_URL_2)g.assetManager:removeRes(ASTROLABE_EFFECT_URL_3)g.assetManager:removeRes(ASTROLABE_EFFECT_URL_4)g.assetManager:removeRes(ASTROLABE_EFFECT_URL_5)g.assetManager:removeRes(ASTROLABE_EFFECT_URL_7)g.assetManager:removeRes(ASTROLABE_EFFECT_URL_8)g.assetManager:removeRes(ASTROLABE_EFFECT_URL_9)g.assetManager:removeRes(ASTROLABE_EFFECT_URL_10)g.assetManager:removeRes(ASTROLABE_EFFECT_URL_11)g.assetManager:removeRes(ASTROLABE_EFFECT_URL_12)g.assetManager:removeRes(tianmingjiesuoTX)a:_clearTitleImgMap()if a._allStarLightenPage then a._astrolabeListItemAdapter:dispose()a._astrolabeListItemAdapter=nil end if a._astrolabeListItemAdapter then a._astrolabeListItemAdapter:dispose()a._astrolabeListItemAdapter=nil end if a._listViewAdapter then a._listViewAdapter:dispose()a._listViewAdapter=nil end a:unregGuide()super.dispose(a)end
S[7922]=function(a)
local b=a._data.pid
local c=a._data.server_id
local d=a._data.utid
if a and b and d then
local e=a._data["quality"]
a._note_head_icon=string.format("%s_%s_%s",
g.noteConst.NOTE_LEGION_CROSS_SERVER_MEMBER_ICON,b,d)
if not hasNotification(a._note_head_icon,a)then
regNotification(a._note_head_icon,a.addHeadHandler,a,e)
end
local f=a._data["dress_id"]
local h=g.userHeadManager:getUserHead(b,c,100,100,d,a._note_head_icon,e,f)
a:addUserHead(h)
local i=a._data.avatar_id or 0
a._head_frame=g.priceIconFactory:createIconById(g.priceTypeConst.HEAD_FRAME,i,
nil,g.priceTypeConst.TYPE_2)
a._head_frame:setHeadFrameId(i,100)
a._head_frame:setAnchorPoint(ccp(0.5,0.5))
a._img_icon_bg:addChild(a._head_frame)
end
end
S[7923]=function(a,b)
a.item=b
local c=b["dbItem"]
a.itemDb=c
local d={}
d[1]=c.com_atk
d[2]=c.angry_atk[b.star_level+1]
if b.dbItem.quality>=12 then
d[2]=b.dbItem.gildGold_skill or d[2]
elseif b.dbItem.quality>=11 then
d[2]=b.dbItem.trayGold_skill or d[2]
elseif b.dbItem.quality>=10 then
d[2]=b.dbItem.colorGold_skill or d[2]
elseif b.dbItem.quality>=9 then
d[2]=b.dbItem.purpleGold_skill or d[2]
elseif b.dbItem.quality>=8 then
d[2]=b.dbItem.darkGold_skill or d[2]
elseif b.dbItem.quality>=7 then
d[2]=b.dbItem.gold_skill or d[2]
end
a:addSkillItem(d)
end
S[7924]=function(a)
a.Label_other_left:setText(lang("ui_4250"))
local b=a.data["listData"][1]
local c=g.timeManager:getServerTime()
a.BaseMarch=b.userInfo.BaseUserWarInfo.BaseMarch
a.totalTime=a.BaseMarch.MarchEndTime-a.BaseMarch.MarchStartTime
a.curTime=a.BaseMarch.MarchNeedSec-(c-a.BaseMarch.MarchStartTime)
a:addTime(a.curTime)
a.clickFun=function()
if#a.data["listData"]==1 then
a.builderData=g.mainData.superMapMapData.builderData
local c=b.userInfo.BaseUserWarInfo.BaseMarch.TargetBuildId
local d=a.builderData:getItemTableByBuildId(c)
local e=d.coor
sendNotification(g.superMapConst.CC_SET_LOCALIZATION,{coor=e})
else
g.moduleManager.open(g.panelNameConst.superMapEnemyAttackPanel,a.data["listData"])
end
end
local d=ccc3(0xdc,0x37,0x37)
a.Label_other_left:setColor(d)
end
S[7925]=function(a)local b=a._totalData local c={}local d=0 for e,f in ipairs(b)do d=d+(f.copper or 0)f.item=f.item or{}for g,h in pairs(f.item)do local i=true for j,k in pairs(c)do if tonumber(g)==tonumber(j)then i=false c[g]=k+h end end if i then c[g]=h end end end local l={}for m,n in ipairs(b)do for o,p in pairs(n)do if o~="copper"and o~="item"and o~="hero"and type(p)=="number"then l[o]=(l[o]or 0)+p end end end local q={}q.copper=d q.totalNum=#b q.item=c q.res=l return q end
S[7926]=function(a,b)
if not b then return nil end
local c=g.tiledUtil:simplreKeyToCoor(b)
if not a.mapIns then
return ccp(c.x,c.y)
end
if a.mapIns:getMap()and a.mapIns:getMap().convertCoorGToP then
return a.mapIns:getMap():convertCoorGToP(c,ccp(0,0),true)
end
local d=a.mapIns.getTilePos and a.mapIns:getTilePos(b)
if not d then
return nil
end
local e=(a.mapIns.getFixedOffset and a.mapIns:getFixedOffset())or ccp(0,0)
local f=a.mapIns.getTilePSize and a.mapIns:getTilePSize()
if f then
return ccp(d.x+e.x+f.width*0.5,d.y+e.y+f.height*0.5)
end
return ccp(d.x+e.x,d.y+e.y)
end
S[7927]=function(a,b)
local c=a.titleType
if c<=3 then
local d=playerTitleData.typeMap[c]
local e={}
for f,g in ipairs(d)do
if b[playerTitleData.titleData[g].titleCData.quality]then
table.insert(e,g)
end
end
a.filterData=e
a:refreshPanel()
elseif c==7 then
local h=playerTitleData.typeMap[4]
local i={}
for j,k in ipairs(h)do
if b[playerTitleData.titleData[k].titleCData.quality]then
table.insert(i,k)
end
end
a.filterData=i
a:refreshPanel()
else
local l=heroTitleData.typeMap[c-3]
local m={}
for n,o in ipairs(l)do
if b[heroTitleData.titleData[o].titleSData.country]then
table.insert(m,o)
end
end
a.filterData=m
a:refreshPanel()
end
end
S[7928]=function(a,b)
local c={}
local d,e=a:rebornBrochure(b)
local f={}
for h,i in pairs(e)do
local j=g.itemFactory:getRecord(h)["if_exp"]and g.itemFactory:getRecord(h)["if_exp"]>0
if g.itemFactory:getItemTypeByTid(h)==g.itemConsts.ITEM_TYPE_BROCHURE and(not j)then
f[h]=i
else
table.insert(c,{g.priceTypeConst.ITEM,h,i})
end
end
local k=a:refineryBrochureGetReward(f)
d=d+(k[g.priceTypeConst.COPPER]or 0)
if d>0 then
table.insert(c,{g.priceTypeConst.COPPER,0,d})
end
local l=k[g.priceTypeConst.BROCHURE_COIN]or 0
if l>0 then
table.insert(c,{g.priceTypeConst.BROCHURE_COIN,0,l})
end
return d,c
end
S[7929]=function(a,b,c)
super.setData(a,b)
a.data=b
a.image_choose:setVisible(c%2==0)
a.lable_rank:setText(c)
a.lable_rank:setVisible(c>3)
a.image_place:setVisible(c<4)
local d=c
if d>4 then
d=4
end
local e={"public_icon_rank1","public_icon_rank2","public_icon_rank3","public_icon_rank_common"}
local f=string.format("%s%s.png",g.resPathConst.PublicSourceIcon,e[d])
a.image_place:loadTexture(f)
a.lable_num:setText(g.util.dealNumToWanStr(tonumber(a.data.fight_force)))
local h=string.format("<tp=2,c=dc3737,>%s@|<tp=2,c=9c7d43,>[@|<tp=2,c=9c7d43,>s%d@|<tp=2,c=9c7d43,>]@|",a.data.guild_name,a.data.guild_sid%10000)
a:_createTitle(a.lable_name,h)
local i=tonumber(a.data.guild_icon or 0)
local j=g.databaseManager.clanIconReader:getIconPathById(i)
a.image_Icon:loadTexture(j)
end
S[7930]=function(a,b,c)
super.setData(a,b,c)
a.buildInfo=b.buildInfo
a.userOtherDto=b.user
a.userData=g.mainData.superMapBrawlMapData.userData
a.guildsData=g.mainData.superMapBrawlMapData.guildsData
a.userSelfInfo=a.userData:getSelfInfo()
local d=a.userOtherDto.BaseUserInfo
local e=a.userOtherDto.BaseUserWarInfo
local f=string.format("%s.s%s",d.RoleName,d.ServerId%10000)
a.Label_geren_name:setText(f)
local h=a.guildsData:getGuildInfoById(d.GuildId).GuildName
a.Label_juntuan_name:setText(h)
a.Label_zhanli_num:setText(g.util.dealNumToWanStr(d.Power))
a.Label_tili_num:setText(e.Energy)
a.Label_geren_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d.Quality)))
a:setUserState()
a:setBtnState(d,e)
a:setHeadImage(d)
a:setMoreData(d)
end
S[7931]=function(a,b,c)
super.setData(a,b,c)
a.buildInfo=b.buildInfo
a.userOtherDto=b.user
a.userData=g.mainData.superMapMapData.userData
a.guildsData=g.mainData.superMapMapData.guildsData
a.userSelfInfo=a.userData:getSelfInfo()
local d=a.userOtherDto.BaseUserInfo
local e=a.userOtherDto.BaseUserWarInfo
local f=string.format("%s.s%s",d.RoleName,d.ServerId%10000)
a.Label_geren_name:setText(f)
local h=a.guildsData:getGuildInfoById(d.GuildId).GuildName
a.Label_juntuan_name:setText(h)
a.Label_zhanli_num:setText(g.util.dealNumToWanStr(d.Power))
a.Label_tili_num:setText(e.Energy)
a.Label_geren_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d.Quality)))
a:setUserState()
a:setBtnState(d,e)
a:setHeadImage(d)
a:setMoreData(d)
end
S[7932]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_click_build_duilie_jiaozhan")
a:addChild(a.panel)
a.Label_right_name=a.panel:getUIByName("Label_right_name")
a.Label_right_tili_num=a.panel:getUIByName("Label_right_tili_num")
a.Label_right_zhanli_num=a.panel:getUIByName("Label_right_zhanli_num")
a.Label_juntuan_right_name=a.panel:getUIByName("Label_juntuan_right_name")
a.Label_right_tili=a.panel:getUIByName("Label_right_tili")
a.Label_right_zhanli=a.panel:getUIByName("Label_right_zhanli")
a.Label_left_name=a.panel:getUIByName("Label_left_name")
a.Label_juntuan_left_name=a.panel:getUIByName("Label_juntuan_left_name")
a.Label_left_zhanli_num=a.panel:getUIByName("Label_left_zhanli_num")
a.Label_left_tili_num=a.panel:getUIByName("Label_left_tili_num")
a.Image_icon_left=a.panel:getUIByName("Image_icon_left")
a.Image_icon_right=a.panel:getUIByName("Image_icon_right")
a.Label_32=a.panel:getUIByName("Label_32")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[7933]=function(a)removeNotification(g.noteConst.HERO_ADD_ARMING_OK,a)removeNotification(g.noteConst.HERO_REMOVE_ARMING_OK,a)removeNotification(g.noteConst.HERO_TRANSFER_ARMING_OK,a)removeNotification(g.noteConst.ARM_REINFORCE_OK,a)removeNotification(g.noteConst.NOTE_RUNE_ARM_CHANGE,a)removeNotification(g.noteConst.ARM_ADVANCE_OK,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)removeNotification(g.noteConst.FORMATION_HERO_ON_OK,a)removeNotification(g.noteConst.AWAKE_ARM_ADVANCE_OK,a)removeNotification(g.noteConst.PET_PROGRESS_OK,a)removeNotification(g.noteConst.PET_REINFORCE_OK,a)removeNotification(g.noteConst.ARM_TO_RED_OK,a)removeNotification(g.noteConst.ARM_UPGRADE_STAR_OK,a)removeNotification(g.noteConst.GODARM_ATTR_UPDATE,a)removeNotification(g.noteConst.ARM_EVOLVE_OK,a)removeNotification(g.noteConst.PET_BREAK_OK,a)removeNotification(g.noteConst.ARM_TO_GOLD_OK,a)removeNotification(g.noteConst.GODARM_TO_RED,a)removeNotification(g.noteConst.GODARM_TO_GOLD,a)removeNotification(g.noteConst.GODARM_TO_DARK_GOLD,a)end
S[7934]=function(a)
local b=a.panel:convertToWorldSpace(ccp(0,0))
a.isOffset=b.x>0
local c=a.sMap:getPositionX()+g.layerManager.stage_layer_posX*g.layerManager.selfAdaptation_scaleX
local d=a.sMap:getPositionY()
if a.isOffset then
c=a.sMap:getPositionX()*g.layerManager.selfAdaptation_scaleX
d=a.sMap:getPositionY()*g.layerManager.selfAdaptation_scaleX
end
local function e(b,c)
if c==TOUCH_EVENT_BEGAN then
a.fix=b:convertToNodeSpace(tolua.cast(b:getTouchStartPos(),"CCPoint"))
elseif c==TOUCH_EVENT_ENDED then
elseif c==TOUCH_EVENT_MOVED then
local d=tolua.cast(b:getTouchMovePos(),"CCPoint")
local e=ccp(d.x-a.fix.x,d.y-a.fix.y)
a.Panel_map:setPosition(e)
elseif c==TOUCH_EVENT_CANCELED then
end
end
a.Panel_map:addTouchEventListener(e)
end
S[7935]=function(a,b)
a:_removeHeroSpine()
if not b or next(b)==nil then
a.Panel_hero:setVisible(false)
a.Label_empty:setVisible(true)
return
end
a.Panel_hero:setVisible(true)
a.Label_empty:setVisible(false)
a._heroDto=b
local c,d,e=g.util:getPlatformNameByID_2(a._heroDto.serverId)
a.Image_channel:loadTexture(d)
a.Label_name:setText(a._heroDto.name..e)
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._heroDto.record.init_quality)))
a.Label_power:setText(a._heroDto.power)
local f=a._heroDto:getLiHuiId()
a.spine=g.spineSpriteManager:getLihuiSprite(f)
a.Panel_hero:addChild(a.spine)
a.spine:setBgVisible(true)
a.spine:setScale(0.8)
a.spine:getSprite():playAnimation(g.spineConst.LIHUI,true)
end
S[7936]=function(a)
a.intro1Lab=a.panel:getUIByName("Label_intro1")
a.intro2Pnl=a.panel:getUIByName("Panel_intro2")
a.intro22Lab=a.panel:getUIByName("Label_intro22")
a.itemBtn=a.panel:getUIByName("Button_item")
a.itemNameLab=a.panel:getUIByName("Label_itemName")
a.jinduLab=a.panel:getUIByName("Label_jindu")
a.jinduProg=a.panel:getUIByName("ProgressBar_jindu")
a.copyNumImg=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,-2)
a.copyNumImg:setAnchorPoint(ccp(0.5,0.5))
a.copyNumImg:setPosition(ccp(0,4))
a.copyNumImg:setScale(1.4)
a.intro2Pnl:addChild(a.copyNumImg)
a.panel:addEvent(a:_createEventTab())
a.panel:addTouchBeginSoundMap(a:_createSoundTab())
UIEffectUtil:playFloat(a.itemBtn,ccp(0,8),ccp(0,-8),time)
a:onFetchFresherReward()
end
S[7937]=function(a)
local b=a.initData
local c=g.databaseManager.godArmBookReader:getRowById(b.id)
local d=g.databaseManager.godArmBookStarReader:getRowById(c.godArm_star_consume[b.star+1])
local e=d.star_cost
for f=1,4 do
local h=a.costUI[f]
if e[f]then
h.frame:setVisible(true)
h.icon:setTemplateId(e[f][1],g.itemIconSizeTypeConst.ITEM_ICON_TYPE_77)
local i=GodArmBookData:getAvailableNum(e[f][1])
local j
if i<e[f][2]then
j=ccc3(0xff,0x00,0x00)
else
j=ccc3(0xff,0xff,0xff)
end
h.num:setText(string.format("%d/%d",i,e[f][2]))
h.num:setColor(j)
h.plus:setVisible(i<1)
else
h.frame:setVisible(false)
end
end
end
S[7938]=function(a)local b=5/60 local c=CCArray:create()c:addObject(CCScaleTo:create(b,3.5))c:addObject(CCRotateTo:create(b,-90))local d=4/60 local e=CCArray:create()e:addObject(CCScaleTo:create(d,.6))e:addObject(CCRotateTo:create(d,0))local f=4/60 local g=CCScaleTo:create(f,1)local h=CCArray:create()h:addObject(CCSpawn:create(c))h:addObject(CCSpawn:create(e))h:addObject(g)h:addObject(CCCallFunc:create(function()local b=function()AudioEngine.playEffectByID(492)end UIEffectUtil:playArmatureOnce("Bossxz_jinengming","Bossxz_jinengming",ccp(0,0),9,a.iconQuality,1,nil,b)end))a.iconQuality:runAction(CCSequence:create(h))end
S[7939]=function(a)
local b=5/60
local c=CCArray:create()
c:addObject(CCScaleTo:create(b,3.5))
c:addObject(CCRotateTo:create(b,-90))
local d=4/60
local e=CCArray:create()
e:addObject(CCScaleTo:create(d,0.6))
e:addObject(CCRotateTo:create(d,0))
local f=4/60
local g=CCScaleTo:create(f,1)
local h=CCArray:create()
h:addObject(CCSpawn:create(c))
h:addObject(CCSpawn:create(e))
h:addObject(g)
h:addObject(CCCallFunc:create(function()
local b=function()AudioEngine.playEffectByID(492)end
UIEffectUtil:playArmatureOnce("Bossxz_jinengming","Bossxz_jinengming",ccp(0,0),9,a.iconQuality,1,nil,b)
end))
a.iconQuality:runAction(CCSequence:create(h))
end
S[7940]=function(a,b)
if next(b["union_hero"])==nil then
a.panel:setVisible(false)
end
data=b["union_hero"]
if data==nil then return end
local c=#data
local d=c*_cellHeight+_titleHeight
local e=0
for f=c,1,-1 do
e=e+1
local g=data[f][1]
local h=data[f][2]
local i=GodArmJiBanCell:new()
i:setData(g,h)
i:setPositionY(_cellHeight*(e-1)+5)
a.panel_info:addChild(i)
end
a.panel_title:setPositionY(_cellHeight*c+10)
a.panel_info:setSize(CCSizeMake(a.panel_info:getSize().width,d-_titleHeight))
a.panel:setSize(CCSizeMake(a.panel:getSize().width,d))
a:setSize(CCSizeMake(a.panel:getSize().width,d))
end
S[7941]=function(a,b,c)
super.setData(a,b,c)
a._data=b
a.lb_name:setText(b.dbItem.name)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a.lb_level:setText(string.format("LV.%s",b.reinforce_level))
a.lb_breakLevel:setVisible(true)
a.lb_breakLevel:setText(string.format("%s",b.dbItem.color)..(b.progress_level>0 and("+"..b.progress_level)or""))
a.lb_breakLevel:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
local d=a._data:getHeroInfo()
if d then
a.lb_owner:setVisible(true)
a.lb_owner:setText(string.format(lang("bag_equip"),d:getName()))
else
a.lb_owner:setVisible(false)
end
a:addAttrPanel()
a:addItemIcon(b)
end
S[7942]=function(a,b,c)if not b then return end local d=false AudioEngine.playEffectByID(g.soundConst.SOUND_MATERIAL_COST_ICON)for e,f in pairs(b)do if f and not tolua.isnull(f)then local h if not d then h=c d=true end local i=ccp(f:getPosition())i=f:getParent():convertToWorldSpace(i)i=a.panel:convertToNodeSpace(i)i.x=i.x+50 i.y=i.y+50 UIEffectUtil:playArmatureOnce("baowujinglian_ui_1",nil,ccp(40,40),1,f,2)local j="jsonUI/publicSource/icon/public_icon_bezier.png"g.bezierGrainUtil:startMotion(a.panel,j,10,.5,.01,i,ccp(324,300),ccp(i.x-30,i.y+150),ccp(i.x-100,i.y+75),.7,.1,nil,h)end end end
S[7943]=function(a)if a._is_play_effect then return end if not a._lst_send_success or not a._bag_is_update then return end if a._arm:isReinforceLimit()then g.alertSuspend:showAlert(lang"arm_strength_limit_level_tip")return end local b=a._proxy:getTreasureStrengthMatrialsItems(a._arm,true)if b and#b>0 then a:clearMaterial()a._proxy.baoWuMatrialMap={}a._proxy.baoWuMatrialIndex={}for c=1,a._max_matrial_num do local d=b[c]if d then a._proxy.baoWuMatrialMap[d]=(a._proxy.baoWuMatrialMap[d]or 0)+1 if not a._proxy.baoWuMatrialIndex[d]then a._proxy.baoWuMatrialIndex[d]={}end table.insert(a._proxy.baoWuMatrialIndex[d],c)end end a:addMateril(b,true)else local e=181001 g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=e})end end
S[7944]=function(a)
if(a.label_giftName==nil)then
a.label_giftName=Label:create()
a.label_giftName:setFontSize(22)
a.label_giftName:setAnchorPoint(ccp(0,0))
a.label_giftName:setPosition(ccp(75,-12))
a.image_gift:addChild(a.label_giftName)
end
if(a.heroInfo:isProgressMax())then
a.label_giftName:setText(" ")
a.panel_herogift:setVisible(false)
return
end
local b=a.heroInfo.evolve_level+1
local c=a.heroInfo:getNextGift()
local d=""
local e=""
if(c)then
local f=g.databaseManager.herogiftReader:getRowById(c)
e=string.format(lang("heroFormation_13"),f["name"],b)
a.label_giftName:setText(e)
a.panel_herogift:setVisible(true)
a.label_herogift:setText(f["des"])
else
a.label_giftName:setText(" ")
a.panel_herogift:setVisible(false)
end
end
S[7945]=function(a)
local b={lang("ui_4657"),lang("translate_4144"),lang("ui_4996")}
a.lb_listName:setText(b[a._curPage])
local c=a._dataClass._rankListData[a._curPage]
a._proxy:funcTip("排行榜数据",c)
a._listView:resetData(c)
if a._curPage==a._dataClass.LEGION_VS then
a.panel_myRank:setVisible(false)
else
a.panel_myRank:setVisible(true)
local d
if a._curPage==a._dataClass.PERSONAL then
d=tonumber(a._dataClass._myRank)
else
d=tonumber(a._dataClass._myRankInLegion)
end
a.lb_myRank:setVisible(false)
for e=1,3 do
a["img_rank"..e]:setVisible(e==d)
end
if d==0 then
a.lb_myRank:setVisible(true)
a.lb_myRank:setText(lang("armRecuit_9"))
elseif d>3 then
a.lb_myRank:setVisible(true)
a.lb_myRank:setText(d)
end
end
end
S[7946]=function(a)
local b={}
b["Button_back"]=
function()
a:close()
end
b["Button_unlock"]=
function()
local b=function()
a.heroUnionEncourageInfo:unlockNextGrade()
end
local c=a.tmpCost
local d={
cancelCb=nil,
sureCb=b,
richText=string.format(lang("translate_1048"),c[1][3],g.priceIconFactory:getNameByTable(c[1]),c[2][3],g.priceIconFactory:getNameByTable(c[2])),
tip1=nil,
tip2=nil,
spendNum=0,title=lang("friend_20"),
cancelBtnText=lang("friend_19"),
sureBtnText=lang("friend_18")}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,d)
end
b["Button_quickUpgrade"]=
function()
a.heroUnionEncourageInfo:quickLevelUp()
end
for c=1,4 do
b["Image_exp"..c]=function()a:onTouchExpSlot(c)end
end
return b
end
S[7947]=function(a,b)
if not b then
return{},{}
end
local c={}
local d={}
for e,f in pairs(b)do
local g=tonumber(e)
local h={}
local i=f["uid"]
h["uid"]=i
h["uname"]=f["uname"]
h["utid"]=f["utid"]
h["pid"]=f["pid"]
h["quality"]=f["quality"]
h["dress_id"]=f["dress_id"]
h["guild_id"]=f["guild_id"]
h["fight_force"]=f["fight_force"]
h["vip"]=f["vip"]
h["enter_time"]=f["enter_time"]
h["level"]=f["level"]
h["avatar_id"]=f["avatar_id"]or 0
h["rank"]=g
c[i]=h
local j={}
j["uid"]=i
j["enter_time"]=f["enter_time"]
d[g]=j
end
return c,d
end
S[7948]=function(a)
a.tabSelectButtons=TabButtonList:new()
a.tabSelectButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={}
b[a.button_select_one]=function()a:selectTabsHandler(TYPE_SELECT_ONE)end
b[a.button_select_two]=function()a:selectTabsHandler(TYPE_SELECT_TWO)end
b[a.button_select_three]=function()a:selectTabsHandler(TYPE_SELECT_THREE)end
b[a.button_select_four]=function()a:selectTabsHandler(TYPE_SELECT_FOUR)end
local c={}
c[a.button_select_one]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a.button_select_two]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a.button_select_three]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a.button_select_four]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
a.tabSelectButtons:setTouchBeginSoundMap(c)
a.tabSelectButtons:setButtons(b)
a.tabSelectButtons:setDefaultSelect(a.button_select_one)
end
S[7949]=function(a,b)
local c={}
local d=b[1]
if d.colorGold_level_index>0 then
for e=1,d.colorGold_level_index do
local f=e
local h=g.databaseManager.heroColorGoldUpReader:getRowById(f)
local i=h["cost1"]
local j=h["cost2"]
if i then
for k,l in pairs(i)do
if l[1]==g.priceTypeConst.ITEM then
if c[l[2]]==nil then c[l[2]]=0 end
c[l[2]]=c[l[2]]+l[3]
end
end
end
if j then
for m,n in pairs(j)do
if n[1]==g.priceTypeConst.ITEM then
if c[n[2]]==nil then c[n[2]]=0 end
c[n[2]]=c[n[2]]+n[3]
end
end
end
end
end
return c
end
S[7950]=function(a,b)
local c={}
local d=b[1]
if d.gildGold_level_index>0 then
for e=1,d.gildGold_level_index do
local f=e
local h=g.databaseManager.heroGildGoldUpReader:getRowById(f)
local i=h["cost1"]
local j=h["cost2"]
if i then
for k,l in pairs(i)do
if l[1]==g.priceTypeConst.ITEM then
if c[l[2]]==nil then c[l[2]]=0 end
c[l[2]]=c[l[2]]+l[3]
end
end
end
if j then
for m,n in pairs(j)do
if n[1]==g.priceTypeConst.ITEM then
if c[n[2]]==nil then c[n[2]]=0 end
c[n[2]]=c[n[2]]+n[3]
end
end
end
end
end
return c
end
S[7951]=function(a,b)
local c={}
local d=b[1]
if d.purpleGold_level_index>0 then
for e=1,d.purpleGold_level_index do
local f=e
local h=g.databaseManager.heroPurpleGoldUpReader:getRowById(f)
local i=h["cost1"]
local j=h["cost2"]
if i then
for k,l in pairs(i)do
if l[1]==g.priceTypeConst.ITEM then
if c[l[2]]==nil then c[l[2]]=0 end
c[l[2]]=c[l[2]]+l[3]
end
end
end
if j then
for m,n in pairs(j)do
if n[1]==g.priceTypeConst.ITEM then
if c[n[2]]==nil then c[n[2]]=0 end
c[n[2]]=c[n[2]]+n[3]
end
end
end
end
end
return c
end
S[7952]=function(a,b)
local c={}
local d=b[1]
if d.trayGold_level_index>0 then
for e=1,d.trayGold_level_index do
local f=e
local h=g.databaseManager.heroTrayGoldUpReader:getRowById(f)
local i=h["cost1"]
local j=h["cost2"]
if i then
for k,l in pairs(i)do
if l[1]==g.priceTypeConst.ITEM then
if c[l[2]]==nil then c[l[2]]=0 end
c[l[2]]=c[l[2]]+l[3]
end
end
end
if j then
for m,n in pairs(j)do
if n[1]==g.priceTypeConst.ITEM then
if c[n[2]]==nil then c[n[2]]=0 end
c[n[2]]=c[n[2]]+n[3]
end
end
end
end
end
return c
end
S[7953]=function(a)local b=a.item:getRealWashId(a.attr_index)local c=a.item:getLastRealWashId(a.attr_index)local d=a.proxy.realwash_map[a.item.origin_quality][a.attr_index]local e=a.item:isOpenRealWashAttr(a.attr_index)a.attr_item1:setVisible(b~=nil)a.attr_item1:setWashId(b,e)if not e and not b then a.label_condition:setVisible(true)a.label_condition:setText(string.format(lang"ui_2075",d))else a.label_condition:setVisible(false)end if c then a.attr_item2:setVisible(true)a.label_explain:setVisible(false)a.attr_item2:setWashId(c,true)else a.attr_item2:setVisible(false)a.label_explain:setVisible(true)end if c then a.button_cancel:setVisible(true)a.button_replace:setVisible(true)else a.button_cancel:setVisible(false)a.button_replace:setVisible(false)end end
S[7954]=function(a,b)
if a.Panel_moshi:isVisible()==false then
a.Panel_moshi:setVisible(true)
local c=" "
local d=55
if a.phase==SuperMapConst.COMPETITION_PHASE.COMPETITION_PREPARE then
a.Label_moshi:setText(lang("translate_3658"))
c=lang("translate_3659")
d=125
elseif a.phase==SuperMapConst.COMPETITION_PHASE.PROTECT_PHASE then
a.Label_moshi:setText(lang("translate_3660"))
c=lang("translate_3661")
else
end
if a.label then
a.label:removeFromParentAndCleanup(true)
a.label=nil
end
local e,f=g.richTextUtil:hypertextToTable(c)
a.label=g.richTextUtil:createRichTextFromTable(e,CCSize(600,35),f)
a.label:setAnchorPoint(CCPoint(0.5,0.5))
a.Panel_jianyi:addChild(a.label)
a.label:setPosition(ccp(d,0))
end
a.Panel_start:setVisible(false)
a.Panel_end:setVisible(false)
a.timeNumber:setText(b)
end
S[7955]=function(a)AudioEngine.playEffectByID(g.soundConst.SOUND_COPY_NEW_CHAPTER)local b=g.databaseManager.astrolabeReader:getAstrolabeDto(a._pageDto.astrolabeIds[#a._pageDto.astrolabeIds])a._rewardIcon:resetData(b)a._rewardIcon:setVisible(true)a._rewardIcon:setRotation(-142)a._rewardIcon:setScale(4)local c=CCArray:create()c:addObject(CCSpawn:createWithTwoActions(CCRotateBy:create(4/60,252),CCScaleTo:create(4/60,2.5)))c:addObject(CCSpawn:createWithTwoActions(CCRotateBy:create(4/60,-110),CCScaleTo:create(4/60,1)))a._rewardIcon:runAction(CCSequence:create(c))local d="Bossxz_jinengming"g.uiEffectUtil:playArmatureOnce(d,d,ccp(0,0),7,a._rewardIcon)d="tianmingshuxingTX_saoguang"g.uiEffectUtil:playArmatureOnce(d,d,ccp(0,0),15,a._rewardIcon)end
S[7956]=function(a)if a.arm:isGoldMax()then a.panel_jie:setVisible(false)return end local b=a:getGoldUpReader()local c,d=a:getGoldRankMax()local e=a.arm.dbItem.gold_attr local f=(a.arm.gold_rank)*d for h=1,d do local i=a["item_jie"..h]local j=e[f+h]local k=b:getRowById(j)if h<=a.arm.gold_level then i:setImageBallGray(false)i:setData({},h)else if h==a.select_level then local l=k.attr local m=false if#l<=0 then l=k.attrs_all m=true end i:setData(l,h,m)i:setImageBallGray(true)else i:setData({},h)i:setImageBallGray(true)end end end local n=g.resPathConst.PublicSource.."bg/".."public_bg_chongwu_stone.png"a.image_five:loadTexture(n)end
S[7957]=function(a)
local b=a:_creatImage()
b:setPosition(ccp(170,80))
a.panel_hero:addChild(b)
b:setVisible(false)
local c=function()
b:setVisible(true)
b:setScale(0.52)
end
local d=function()
b:setVisible(false)
local c=BaseItemBigIcon:new()
c:setItemInfo(a.arm)
c:setScale(1.15)
c:setPosition(ccp(160,100))
a.panel_hero:addChild(c)
end
local e=CCArray:create()
e:addObject(CCDelayTime:create(62/60))
e:addObject(CCCallFunc:create(c))
e:addObject(CCScaleTo:create(8/60,2))
e:addObject(CCScaleTo:create(33/60,2.5))
e:addObject(CCScaleTo:create(6/60,1))
e:addObject(CCCallFunc:create(d))
b:runAction(CCSequence:create(e))
end
S[7958]=function(a,b)
if(a.progress_level>=a:getProgressMax())then
if(b)then g.alertSuspend:showAlert(lang("translate_748"))end
return false
end
local c=a.progress_level+1
local d=a.dbItem
if d.progress_need_lv[c]and a.reinforce_level<d.progress_need_lv[c]then
if(b)then g.alertSuspend:showAlert(lang("pet_10"))end
return false
end
if d["greatSeal_progress_cost"][c]>g.mainData.userdata.copper then
if(b)then g.alertSuspend:showAlert(lang("pet_11"))end
return false
end
local e=a.dbItem.progress_item_cost[c]
local f=a.dbItem.progress_item_cost_number[c]
for h,i in ipairs(e)do
local j,k=i,f[h]
if k>g.mainData.bagData:getNumByTempId(j)then
if(b)then g.alertSuspend:showAlert(lang("translate_749"))end
return false
end
end
return true
end
S[7959]=function(a,b)
local c=0
local d=150
local e=#b
for f=e,1,-1 do
local h=b[f]
local i,j="ecd7b7",ccc3(0xec,0xd7,0xb7)
local k=g.databaseManager.herogiftReader:getRowById(h)
local l=a:_creatLabelName(j,k["name"])
a._container:addChild(l)
local m=k.des or lang("heroFormation_2")
local n=string.format("<tp=1,c=%s,fs=22,>%s@|",i,m)
local o=a:_creatLabelDes(n)
a._container:addChild(o)
c=c+o:getTextHeight()+7
l:setPosition(ccp(35,c))
o:setPosition(ccp(d,c))
end
c=c+3
a.titlePanel:setPositionY(c)
local p=10
a:setSize(CCSize(a.panel:getSize().width,c+a.titlePanel:getSize().height+p))
end
S[7960]=function(a,b)
local c={}
local d=a:getGreatSealExpReward(b)
c=a:combineMap(d,c)
local e={}
local f=0
local h=b.progress_level
for i=1,h do
local j=b.dbItem
local k=j.progress_item_cost[i]
local l=j.progress_item_cost_number[i]
for m,n in ipairs(k)do
if l[m]>0 then
if e[n]==nil then
e[n]=l[m]
else
e[n]=e[n]+l[m]
end
end
end
f=f+j.greatSeal_progress_cost[i]
end
c=a:combineMap(e,c)
local o={}
for p,q in pairs(c)do
table.insert(o,{g.priceTypeConst.ITEM,p,q})
end
if f>0 then
table.insert(o,{g.priceTypeConst.COPPER,0,f})
end
return o
end
S[7961]=function(a,b)
local c=a:getCartConfigDataById(b)
local d=c.reward
local e=c.drop_id or{}
local f={}
for g,h in ipairs(d)do
f[g]={}
f[g][1]=h[1]
f[g][2]=h[2]
f[g][3]=h[3]
end
for i,j in ipairs(e)do
local k=-1
for l,m in ipairs(f)do
if m[2]==j[2]then
k=l
break
end
end
if k>0 then
f[k][3]=f[k][3]+j[3]
else
local n=#f+1
f[n]={}
f[n][1]=j[1]
f[n][2]=j[2]
f[n][3]=j[3]
end
end
return f
end
S[7962]=function(a,b)
local c=g.mainData.legionCrossServerData:getGuildID()
if c then
g.alertSuspend:showAlert(lang("legion_have_legion"))
return
end
local d=g.mainData.legionCrossServerData:getGuildJoinCD()
local e=g.timeManager:getServerTime()
if e<d then
local f=d-e
local h=math.ceil(f/3600)
g.tipsManager:showTextTips(string.format(lang("legion_quit_cdtime_tips"),h))
return
end
local i=b
if not i or string.len(i)<=0 then
g.alertSuspend:showAlert(lang("legion_input_name"))
return
end
if i and g.stringUtil.utfStrLen(i)>LegionCrossServerConst.LEGION_CROSS_SERVER_NAME_LENGTH then
g.alertSuspend:showAlert(string.format(lang("legion_name_max_legngth"),LegionCrossServerConst.LEGION_CROSS_SERVER_NAME_LENGTH))
return
end
local j=g.mainData.userdata:getCopper()
local k=g.databaseManager.clanCrossServerReader:getBuildCost()
local l=g.spendManager:checkIsEnoughByFixTb(k,true)
if not l then
return
end
return true
end
S[7963]=function(a,b)
local c={}
local d,e=a:rebornHeroGetReward(b)
for f,g in pairs(e)do
if g>0 then
c[f]=g
end
end
local h,i,j=a:heroProgressReborn(b)
d=d+h
for k,l in pairs(i)do
if c[k]==nil then
c[k]=l
else
c[k]=c[k]+l
end
end
local m=a:heroDestiny(b)
for n,o in pairs(m)do
if c[n]==nil then
c[n]=o
else
c[n]=c[n]+o
end
end
for p,q in ipairs(b)do
if j[q.record["id"]]==nil then j[q.record["id"]]=0 end
j[q.record["id"]]=j[q.record["id"]]+1
end
return d,c,j
end
S[7964]=function(a,b,c)
if not b then
return;
end
if not a then
return;
end
local d=ccp(a:getPositionX(),a:getPositionY());
local e=a:getContentSize();
if not b:containsPoint(d)then
local f=clampf(d.x,b.origin.x+1,b.origin.x+b.size.width);
local g=clampf(d.y,b.origin.y+1,b.origin.y+b.size.height);
a:setPosition(ccp(f,g));
end
if c then
if not b:containsPoint(c)then
local h=clampf(c.x,b.origin.x,b.origin.x+b.size.width);
local i=clampf(c.y,b.origin.y,b.origin.y+b.size.height);
return ccp(h,i)
else
return c
end
end
end
S[7965]=function(a,b,c)local d=a["image_frame"..b]local e=a["label_name"..b]local f=a["label_num"..b]local h=a["slot"..b]local i=c~=nil d:setVisible(i)e:setVisible(i)f:setVisible(false)if c then local j,k=c[1],c[2]local l=g.itemFactory:getRecord(j)local m=ccc3(g.qualityColourConst.getColourByQualityId(l.quality))e:setColor(m)e:setText(l.name)h:addContent(j)f:setText(string.format("%s/%s",g.mainData.bagData:getNumByTempId(j),k))a:updateLabelNum(b,a.proxy:getAwakeArmUpgradeMaterialNum(j,a.arm.dbItem),k,f)else if a["lb_num"..b]then a["lb_num"..b]:removeFromParentAndCleanup(true)a["lb_num"..b]=nil end end end
S[7966]=function(a)
local b=a:getMapScaRatio()or 1
local c=g.config.designSize
local d=g.config.fixSize
local e=-(c.width-d.width)/2
local f=d.width-a._map:getMapWidth()*b
if c.width>a._map:getMapWidth()*b then
e=(d.width-a._map:getMapWidth()*b)
f=0
end
local h=-(c.height-d.height)/2-a._map:getTilePSize().height*b/2
local i=d.height+(c.height-d.height)/2-a._map:getMapHeight()*b
if c.height>a._map:getMapHeight()*b then
h=(d.height-a._map:getMapHeight()*b)
i=0
end
local j={
maxBound_x=e,
minBound_x=f,
maxBound_y=h,
minBound_y=i
}
return j
end
S[7967]=function(a,b,c)
super.ctor(a)
a._can_send=true
a._motion_tags={}
a.proxy=SuperMapProxy:ins()
c=c or{}
a.proxy.rankTabIndex=c[1]or 1
a._selected_index=1
a._lst_tab_index=1
a._self_hero_data={}
a._self_hero_data["uname"]=g.mainData.userdata.uname
a._self_hero_data["level"]=g.mainData.userdata.level
a._self_hero_data["pid"]=g.mainData.userdata.pid
a._self_hero_data["utid"]=g.mainData.userdata.utid
a._self_hero_data["htid"]=g.mainData.herosData:getMajorHeroInfo()["htid"]
a._self_hero_data["fight_force_max"]=g.mainData.userdata.fc
a._self_hero_data["dress_id"]=g.mainData.userdata.dress_id
local d=g.mainData.herosData:getMajorHeroInfo()
a._self_hero_data["quality"]=d["quality"]
a.proxy:checkDataAvialable(function(...)a:_dataReady()end);
end
S[7968]=function(a,b,c,d)
local e=g.richTextConst
local f={}
local h={}
h.text=b
table.insert(f,h)
local i={}
local j=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,0)
j:setText(c)
j:setPosition(ccp(0,2))
j:setScale(1.3)
local k=Layout:create()
k:setSize(CCSizeMake(j:getWidth()*1.3,30))
k:addChild(j)
i={
type=e.TYPE_CUSTOM,
node=k
}
table.insert(f,i)
local l={}
l.text=d
table.insert(f,l)
local m={fontSize=26,color=ccc3(0xff,0xf8,0xd0)}
a.tipText=g.richTextUtil:createRichTextFromTable(f,nil,m)
a.tipText:setAnchorPoint(ccp(0,0.5))
a.label_tip1:addChild(a.tipText)
end
S[7969]=function(a)
a.panel=g.baseJsonUI:new("UI_Shop_Tips")
a.label_title=a.panel:getUIByName("Label_tGmdj")
a.label_tip1=a.panel:getUIByName("Label_tips1")
a.label_tip2=a.panel:getUIByName("Label_tips1")
a.label_tip3=a.panel:getUIByName("Label_tips3")
a.label_ownTip=a.panel:getUIByName("Label_tips_goods")
a.img_choose=a.panel:getUIByName("Image_choose")
a.bt_cancle=a.panel:getUIByName("Button_back")
a.bt_confirm=a.panel:getUIByName("Button_use")
a.bt_confirm:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.bt_cancle:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a:setOutSideClose(true)
a:addWidget(a.panel)
a.img_choose:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.label_ownTip:setText(a:getTip())
a._isSelect=false
end
S[7970]=function(a)
for b,c in pairs(a.itemIcon)do
local d=g.mainData.bagData:getNumByTempId(b)
c:updateNums(d)
local e=a.itemPlus[b]
e:setVisible(d<=0)
end
if a.tmpCost then
local f,h=a.tmpCost[1][3],g.mainData.userdata.gold
a.goldLab:setText(string.format("%s/%s",f,h))
if h>=f then
a.goldLab:setColor(ccc3(0xFF,0xF8,0xD0))
else
a.goldLab:setColor(ccc3(0xFF,0x1E,0x1E))
end
f,h=a.tmpCost[2][3],g.mainData.bagData:getNumByTempId(10010)
a.jinjieLab:setText(string.format("%s/%s",f,h))
if h>=f then
a.jinjieLab:setColor(ccc3(0xFF,0xF8,0xD0))
else
a.jinjieLab:setColor(ccc3(0xFF,0x1E,0x1E))
end
end
end
S[7971]=function(a,b)
local c=b[1]
local d={}
local e=0
local f=0
local g=c.purpleGold_level_attr_index
local h=c.dbItem.purpleGold_cost_item1
local i=c.dbItem.purpleGold_cost_num1
local j=c.dbItem.purpleGold_cost_item2
local k=c.dbItem.purpleGold_cost_num2
for l=1,g do
if i[l]>0 then
d[h]=(d[h]or 0)+i[l]
end
if l%8==0 and k[l/8]>0 then
d[j]=(d[j]or 0)+k[l/8]
end
e=e+c.dbItem.purpleGold_cost_coin
end
local m=nil
if c.to_purpleGold_tid then
m=c.to_purpleGold_tid
else
m=c.dbItem.before_purpleGold or c.dbItem.id
end
local n={}
n[m]=1
local o=a:itemComposeTable(n,a:brochureDecompose(d),e)
return o,e,d,m,f
end
S[7972]=function(a)
a.panel=g.baseJsonUI:new("UI_sevendayActivityItem")
a:addChild(a.panel)
a.label_condition=a.panel:getUIByName("Label_condition")
a.label_num=a.panel:getUIByName("Label_num")
a.button_get=a.panel:getUIByName("Button_get")
a.button_go=a.panel:getUIByName("Button_go")
a.image_over=a.panel:getUIByName("Image_over")
a.image_over:setVisible(false)
a.img_conditionBg=a.panel:getUIByName("Image_bg_condition")
a.img_conditionBg:setVisible(false)
a.button_go:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5));
a.icon:loadTexture(b)
a.icon:setPosition(ccp(550,70))
a:addChild(a.icon)
a.icon:setVisible(false)
end
S[7973]=function(a)
local b=a._headImg:getContentSize()
local c=g.databaseManager.pictureOffsetReader:getPictureInfoById(a._dto.icon)
a._headImg:setTextureRect(CCRect(0,0,b.width,b.height))
a._headImg:loadTexture(c.url)
local d=a._headImg:getContentSize()
if c.anchorOffset then
a._headImg:setAnchorPoint(ccp(c.anchorOffset[1]/d.width,c.anchorOffset[2]/d.height))
else
a._headImg:setAnchorPoint(ccp(0.5,0))
end
a._headHeight=(d.height-c.y)*c.scaleY
a._headImg:setTextureRect(CCRect(c.x,0,d.width-c.x,d.height-c.y))
a._headImg:setScaleX(c.scaleX)
a._headImg:setScaleY(c.scaleY)
local e=false
if c.flip==2 then
e=true
end
a._headImg:setFlipX(e)
end
S[7974]=function(a)local b=a.proxy.dress_info[a.current_id]local c for d,e in ipairs(a.record.strength_gift)do if b<=e[1]then c=e break end end if not c then a.image_talent:setVisible(false)elseif b<c[1]then local f=g.databaseManager.herogiftReader:getRowById(c[2])local h=string.format(lang"arm_gift_lock_level",c[1])local i=string.format("【%s】%s (%s)",f.name,f.des,h)a.label_talent:setText(i)a.label_talent:setColor(ccc3(0xff,0xc8,0x5c))a.image_talent:setVisible(true)else local j=g.databaseManager.herogiftReader:getRowById(c[2])local k=string.format("【%s】%s",j.name,j.des)a.label_talent:setText(k)a.label_talent:setColor(ccc3(0x2f,0xf1,0x35))a.image_talent:setVisible(true)end end
S[7975]=function(a,b)local c=a.panel:getUIByName"Button_information"local d=a.panel:getUIByName"Button_levelUp"local e=a.panel:getUIByName"Button_jinJie"local f=a.panel:getUIByName"Button_huoqutujing"a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local g={c,d,e,f}a.btnList=g local h={}h[c]=function()a:_tabBtnsHandler(1)end h[d]=function()a:_tabBtnsHandler(2)end h[e]=function()a:_tabBtnsHandler(3)end h[f]=function()a:_tabBtnsHandler(4)end a.tabButtons:setButtons(h)a.tabButtons:setDefaultSelect(g[b])a.tabButtons:setBtnList(g)a:setTabBtnListVisible()end
S[7976]=function(a,b,c)
super.setData(a,b,c)
a._data=b
a._index=c
local d,e
if a._data.result.isWin then
d=a.data.atk
e=a.data.def
else
d=a.data.def
e=a.data.atk
end
a.Label_success_name:setText(d.name)
local f=g.databaseManager.heroReader:getInfoById(d.utid)
a.Label_success_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(f.init_quality)))
a.Label_fail_name:setText(e.name)
f=g.databaseManager.heroReader:getInfoById(e.utid)
a.Label_fail_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(f.init_quality)))
a._heroIcon1:setHtid(d.utid,80,a:_getHeadPicByHtid(d.utid,nil,d.dressId))
a._heroIcon2:setHtid(e.utid,80,a:_getHeadPicByHtid(e.utid,nil,e.dressId))
end
S[7977]=function(a,b,c,d,e,f)local h=g.richTextConst local i={}local j={}j.text=b table.insert(i,j)if c then local k={}k.text=c k.color=ccc3(0xff,0xff,0xff)table.insert(i,k)end if d then local l={}l.text=d table.insert(i,l)end if e then local m={}m.text=e m.color=ccc3(0xff,0xff,0xff)table.insert(i,m)end if f then local n={}n.text=f table.insert(i,n)end local o={type=2,fontSize=22,color=ccc3(0xff,0xc8,0x5c),isStroke=true,StrokeSize=1,StrokeColor=ccc3(0,0,0)}local p=g.richTextUtil:createRichTextFromTable(i,nil,o)return p end
S[7978]=function(a)
a.panel=g.baseJsonUI:new("UI_jewel_purpleGold_data")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_tupodesc")
a._btnAttr=a.panel:getUIByName("Button_shuxing")
a._btnCost=a.panel:getUIByName("Button_xiaohao")
local b=a.panel:getUIByName("Label_title")
local c=a.args.arm
a.title=lang("ui_226")
if ArmConst.isTreasure(c.type)then
b:setText(lang("ui_2942"))
a.title=lang("translate_642")
elseif ArmConst.isAwake(c.type)then
b:setText(lang("ui_2737"))
a.title=lang("arm_17")
elseif ArmConst.isGodArm(c.type)then
b:setText(lang("translate_2499"))
a.title=lang("translate_2498")
elseif ArmConst.isPet(c.type)then
b:setText(lang("translate_2090"))
a.title=lang("translate_2540")
elseif ArmConst.isArm(c.type)then
b:setText(lang("translate_2041"))
end
end
S[7979]=function(a)
local b=#(a.taskData or{})>0 and a.taskData[1].close
a.taskData={}
local c=false
local d=a.dataInfo
for e=1,a.data["task_num"]do
local f=a.data.task_condition[e]
local g=a.data["task_reward_"..e]
local h={}
h.rewardInfo=g
h.id=tostring(e)
h.condition=f
h.title=a.data["task_title"..e]
h.jump_id=a.data["jump_id"][e]
h.type="task"
h.close=b
c=c or((d.va_task.num[tostring(f[1])]or 0)>=f[2]and not a.dataInfo.va_task[h.id])
table.insert(a.taskData,h)
end
table.insert(a.dataArray,a.taskData)
sendNotification("show_festival_redPoint",{index=2,isShowRedPoint=c})
return c
end
S[7980]=function(a,b)
a.id=b["id"]
a.title=b["title"]
a.condition=b["condition"]
a.reward=b["reward"]
a.linkId=b["link_target_id"]
a.linkData=b["link_target_data"]
a.cbFn=b["cbFn"]
a.numImg:setText(a.condition)
a.curNum=a.proxy:getCurNum()
if a.condition<a.curNum then
a.curNum=a.condition
end
a.lb_now:setText(string.format("%s/%s",a.curNum,a.condition))
a:setBtnState()
a:closeItems()
for c=1,#a.reward do
local d=g.priceIconFactory:createIconByTable(a.reward[c],g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(d)
local e=15+(110*(c-1))
d:setPosition(ccp(e,10))
a.items[c]=d
end
end
S[7981]=function(a,b,c)
super.setData(a,b,c)
a.buildInfo=b.buildInfo
a.doBattleBeginArmyDto=b.doBattleBeginArmyDto
a.userData=g.mainData.superMapMapData.userData
a.selfInfo=a.userData:getSelfInfo()
a.userData=g.mainData.superMapMapData.userData
a.leftUserData=a.userData:getUserData(a.doBattleBeginArmyDto.AtkUid)
a:setHeadImageLeft()
a.Image_tishi_left:setVisible(a.doBattleBeginArmyDto.AtkUid==a.selfInfo.BaseUserInfo.Uid)
if not a.doBattleBeginArmyDto:isPvE()then
a.rightUserData=a.userData:getUserData(a.doBattleBeginArmyDto.DefUid)
a:setHeadImageRight()
a.Image_tishi_right:setVisible(a.doBattleBeginArmyDto.DefUid==a.selfInfo.BaseUserInfo.Uid)
else
a:setCityHead()
a.Image_tishi_right:setVisible(false)
end
if not a._timeLblAdapter then
a._timeLblAdapter=LessTimeLabelAdapter:new()
a._timeLblAdapter:regInfo(a.Label_time,a._lessTimerChangeFunc,a,a._lessTimerComplete,a)
end
a:addTime()
end
S[7982]=function(a,b,c)
super.setData(a,b,c)
a.lb_rank:setVisible(true)
a.lb_rank:setText(c)
if a._headIcon then
a._headIcon:dispose()
end
local d=a.data.user_info
a._headIcon=a:createHeadIcon(100,d.utid,nil,d.dress_id,d.avatar_id)
a.panel_headIcon:addChild(a._headIcon)
a._headIcon:setPosition(ccp(50,50))
a.lb_legionName:setText(string.format("[%s]",b.cross_guild_name))
a.lb_playerName:setText(string.format("s%d.%s",b.server_id%10000,a.data.user_info.uname))
a.lb_score:setText(g.util.dealNumToWanStr(a.data.change_integral))
a.lb_fc:setText(g.util.dealNumToWanStr(a.data.user_info.fight_force))
local e=(a.data.is_victory==1)
a.lb_success:setVisible(e)
a.lb_fail:setVisible(not e)
end
S[7983]=function(a,b)
local c=b[1]
local d={}
local e=0
local f=nil
local h=nil
local i,j=c:getDarkGoldRankAndLevel()
local k=g.mainData.userdata.currentConfig["god_arm_darkGold_number"][2]
local l=i*k+j
local m=c.dbItem.darkGold_cost1_id
local n=c.dbItem.darkGold_cost1_num
local o=c.dbItem.darkGold_cost2_id
local p=c.dbItem.darkGold_cost2_num
for q=1,l do
d[m]=(d[m]or 0)+n[q]
end
for r=1,i do
d[o]=(d[o]or 0)+p[r]
end
e=c.dbItem.darkGold_cost_coin*l
local s=a:itemComposeTable({},d,e)
local t={[c.dbItem.before_darkGold]=1}
for u,v in pairs(t)do
table.insert(s,{g.priceTypeConst.ITEM,u,v})
end
return s
end
S[7984]=function(a,b)
local c=b[1]
local d={}
local e=0
local f=nil
local h=nil
local i,j=c:getPurpleGoldRankAndLevel()
local k=g.mainData.userdata.currentConfig["godarm_purpleGold_number"][2]
local l=i*k+j
local m=c.dbItem.purpleGold_cost1_id
local n=c.dbItem.purpleGold_cost1_num
local o=c.dbItem.purpleGold_cost2_id
local p=c.dbItem.purpleGold_cost2_num
for q=1,l do
d[m]=(d[m]or 0)+n[q]
end
for r=1,l do
d[o]=(d[o]or 0)+p[r]
end
e=c.dbItem.purpleGold_cost_coin*l
local s=a:itemComposeTable({},d,e)
local t={[c.dbItem.before_purpleGold]=1}
for u,v in pairs(t)do
table.insert(s,{g.priceTypeConst.ITEM,u,v})
end
return s
end
S[7985]=function(a,b)
local c={}
local d=b[1]
if d.gold_level_index>0 then
for e=1,d.gold_level_index do
local f=d["record"]["gold_data_id"][e]
local h=g.databaseManager.heroGoldUpReader:getRowById(f)
local i=h["cost1"]
local j=h["cost2"]
if i then
for k,l in pairs(i)do
if l[1]==g.priceTypeConst.ITEM then
if c[l[2]]==nil then c[l[2]]=0 end
c[l[2]]=c[l[2]]+l[3]
end
end
end
if j then
for m,n in pairs(j)do
if n[1]==g.priceTypeConst.ITEM then
if c[n[2]]==nil then c[n[2]]=0 end
c[n[2]]=c[n[2]]+n[3]
end
end
end
end
end
return c
end
S[7986]=function(a,b,c)
if"not_In_Guild"==b then
g.mainData.legionCrossServerData:quitLegion()
return
end
local d=c.pid
local e=c.server_id
local f=true
if"userHaveJoined"==b then
local h=g.mainData.legionCrossServerMemberData:removeApplyList(e,d)
a._removeIndex=h
g.alertSuspend:showAlert(lang("legion_user_have_legion"))
elseif"exceed"==b then
f=false
g.alertSuspend:showAlert(lang("legion_member_limit"))
elseif"guildWarTime"==b then
f=false
g.alertSuspend:showAlert(lang("legion_cannot_add_while_battle"))
elseif"ok"==b then
local i=g.mainData.legionCrossServerMemberData:addMemberList(e,d)
a._all_member_num=a._all_member_num+1
a._removeIndex=i
elseif"try again"==b then
f=false
g.alertSuspend:showAlert(lang("translate_3583"))
else
a:showReturnMessage(b)
local j=g.mainData.legionCrossServerMemberData:removeApplyList(e,d)
a._removeIndex=j
end
if f then
a._all_apply_num=a._all_apply_num-1
sendNotification(g.netConst.CS_LEGION_CROSS_SERVER_AGREEAPPLY)
end
end
S[7987]=function(a,b,c)
local d=8-b
a:csCheckPromotionReport(d,c,function(a)
local b={name=a.def.name,serverId=a.def.server_id,pid=a.def.pid,power=a.def.fight_force,utid=a.def.utid,dressId=a.def.dress_id}
local c={name=a.atk.name,serverId=a.atk.server_id,pid=a.atk.pid,power=a.atk.fight_force,utid=a.atk.utid,dressId=a.atk.dress_id}
local d={}
for e,f in pairs(a.reports)do
local h={atk=c,def=b,result={isWin=(f.res==1),recordId=f.replyId}}
table.insert(d,h)
end
g.moduleManager.open(g.panelNameConst.contestReportPanel,{reports=d,atk=c,def=b})
end)
end
S[7988]=function(a)
local b=a.tabButtons.currentBtn:getTag()
if b==BagConsts.BUTTONPETFRAGMENT then
a.panel_openGrid:setVisible(false)
a.bt_refinery:setVisible(false)
a.bt_sell:setVisible(true)
a.bt_add:setVisible(false)
a.listview:setVisible(false)
a.listview2:setVisible(true)
else
a.panel_openGrid:setVisible(true)
a.bt_refinery:setVisible(true)
a.bt_sell:setVisible(false)
a.bt_add:setVisible(true)
a.listview:setVisible(true)
a.listview2:setVisible(false)
a:updateGridStatus()
end
a.proxy.currentSelectedCellId=nil
a.proxy.currentSelectedCell=nil
a:updateData()
a:updateRedPoint()
if b==BagConsts.BUTTONPET and a.petFlag then
a._listViewAdapter:resetData(a:updateData())
a.petFlag=false
a:_startMotion()
elseif b==BagConsts.BUTTONPETFRAGMENT and a.petFragmentFlag then
a._listViewAdapter2:resetData(a:updateData())
a.petFragmentFlag=false
a:_startMotion()
end
end
S[7989]=function(a,b)
local c=0
local d={}
for e,f in pairs(b)do
for g,h in pairs(f:getWashConsumeItem())do
local i=tonumber(g)
if d[i]==nil then
d[i]=h
else
d[i]=h+d[i]
end
end
if f.upgrade_level>0 then
local j=f.dbItem.upgrade_item_cost
local k=f.dbItem.upgrade_item_cost_num
local l=f.dbItem.upgrade_copper_cost
for m=1,f.upgrade_level do
for n,o in ipairs(j[m])do
if d[o]==nil then
d[o]=k[m][n]
else
d[o]=d[o]+k[m][n]
end
end
c=c+l[m]
end
end
if d[f.templateId]==nil then
d[f.templateId]=1
else
d[f.templateId]=d[f.templateId]+1
end
end
return d,c
end
S[7990]=function(a)a._layout=g.baseJsonUI:new"UI_destiny_zhanshi"a:addChild(a._layout)a._spinePanel=a._layout:getUIByName"Panel_spine"a._container=a._layout:getUIByName"Panel_6"a._attrImg=a._layout:getUIByName"Image_tianmingshuxing"a._unlockImg=a._layout:getUIByName"Image_tianmingjiesuo"a._starImg=a._layout:getUIByName"Image_star"a._starImg:setVisible(false)local b=a._layout:getUIByName"Label_title"a._titleLbl=LabelTyperDecorate:new()a._titleLbl:regLabel(b)b=a._layout:getUIByName"Panel_frame"a._rewardIcon=AstrolabeRewardIcon:new()a._rewardIcon:setWidth(80,g.priceTypeConst.TYPE_4)a._rewardIcon:setPosition(ccp(40,40))b:addChild(a._rewardIcon)for c=1,MAX_STAR_NUM do b=a._layout:getUIByName(string.format("Label_reward%d",c))b:setText""local d=LabelTyperDecorate:new()d:regLabel(b,nil,2)a[string.format("_rewardLbl%d",c)]=d end end
S[7991]=function(a)
a.panel=g.baseJsonUI:new("UI_brochure_colorGold_tianfu_cell")
a:addChild(a.panel)
a.img_gem=a.panel:getUIByName("Image_gem")
a.panel_attrs=a.panel:getUIByName("Panel_attrs")
a.Label_att_name=a.panel:getUIByName("Label_att_name")
a.Label_att_name:setVisible(false)
a.lbName=Label:create()
a.lbName:setFontSize(18)
a.lbName:setColor(ccc3(0xff,0xff,0xff))
a.lbName:setAnchorPoint(CCPoint(0.5,0))
a.lbName:setText(" ")
a.lbName:setPosition(ccp(0,-60))
a.img_gem:addChild(a.lbName)
g.util.addLabelStrokeHex(a.lbName,"000000")
a.img_gem:setPositionX(a.img_gem:getPositionX()+10)
a.panel_attrs:setPositionX(a.panel_attrs:getPositionX()+10)
a:setSize(CCSize(a.panel:getSize().width,a.panel:getSize().height+10))
end
S[7992]=function(a)
a.panel=g.baseJsonUI:new("UI_brochure_traygold_tianfu_cell")
a:addChild(a.panel)
a.img_gem=a.panel:getUIByName("Image_gem")
a.panel_attrs=a.panel:getUIByName("Panel_attrs")
a.Label_att_name=a.panel:getUIByName("Label_att_name")
a.Label_att_name:setVisible(false)
a.lbName=Label:create()
a.lbName:setFontSize(18)
a.lbName:setColor(ccc3(0xff,0xff,0xff))
a.lbName:setAnchorPoint(CCPoint(0.5,0))
a.lbName:setText(" ")
a.lbName:setPosition(ccp(0,-60))
a.img_gem:addChild(a.lbName)
g.util.addLabelStrokeHex(a.lbName,"000000")
a.img_gem:setPositionX(a.img_gem:getPositionX()+10)
a.panel_attrs:setPositionX(a.panel_attrs:getPositionX()+10)
a:setSize(CCSize(a.panel:getSize().width,a.panel:getSize().height+10))
end
S[7993]=function(a)
local b=a.item:getNextLevel()
a.lbLvNext:setText(b or"")
a.lbLv:setText(a.item.progress_level)
if not b then
a.panelItem1:setVisible(false)
else
if a.icon1 then
a.icon1:removeFromParentAndCleanup(true)
end
local c=a.item.dbItem.progress_item_cost
local d=a.item.dbItem.progress_item_cost_number
local e=c[b][1]
local f=d[b][1]
local h=g.mainData.bagData:getNumByTempId(e)
a.icon1=g.priceIconFactory:createIconByTable({4,e,1},g.priceTypeConst.TYPE_4,true)
a.panelItem1:addChild(a.icon1)
a.lbNum1:setText(h)
a.lbNum2:setText("/"..f)
if h<f then
a.lbNum1:setColor(ccc3(255,0,4))
else
a.lbNum1:setColor(ccc3(255,255,255))
end
end
a:updateAttr()
a:updateSkill()
end
S[7994]=function(a)
local b=a.item:getNextLevel()
local c=a.item:getAttrAdd()
for d,e in ipairs(a.item.dbItem.base_ids)do
local f=a.cell_attrs["cell"..d]["lb_attrName"]
local h=a.cell_attrs["cell"..d]["lb_attr"]
local i=a.cell_attrs["cell"..d]["lb_attrAdd"]
local j=g.databaseManager.affixReader:getName(e[1])
f:setText(string.format(lang("translate_4395"),j))
local k=0
for l,m in pairs(a.item.attrMapShow)do
if m[1]==e[1]then
h:setText(g.databaseManager.affixReader:getShowValue(e[1],m[2]))
k=m[2]
end
end
if b then
i:setText(g.databaseManager.affixReader:getShowValue(e[1],(c[e[1]]or 0)+k))
else
i:setText(" ")
end
end
end
S[7995]=function(a,b,c,d)
if"not_In_Guild"==b then
g.mainData.legionCrossServerData:quitLegion()
return
end
local e=true
local f={}
local h=c.pid
local i=c.server_id
if"ok"==b then
f=g.mainData.legionCrossServerMemberData:appointMemberType(d,i,h)
elseif"type_same"==b then
f=g.mainData.legionCrossServerMemberData:appointMemberType(d,i,h)
elseif"type_max"==b then
g.alertSuspend:showAlert(lang("legion_member_type_is_max"))
e=false
elseif"other_not_In_Guild"==b then
g.alertSuspend:showAlert(lang("legion_user_exit_legion"))
a:handleRemoveMember(i,h)
e=false
elseif"guildWarTime"==b then
g.alertSuspend:showAlert(lang("legion_cannot_appoint_while_battle"))
e=false
else
a:showReturnMessage(b)
e=false
end
if e then
g.alertSuspend:showAlert(lang("legion_appoint_success"))
g.moduleManager.close(g.panelNameConst.legionCrossServerAppointPanel)
g.moduleManager.close(g.panelNameConst.legionCrossServerCheckMemberPanel)
sendNotification(g.netConst.CS_LEGION_CROSS_SERVER_SET_MEMBERTYPE,{f,c})
end
end
S[7996]=function(a)super.playAction(a)a.pl_star2:setVisible(false)a.img_pointBig:setVisible(false)a.pl_star1_out:setVisible(false)UIEffectUtil:delayDoCallback(a.pl_star2,1,function()a.pl_star2:setVisible(true)local b=function()UIEffectUtil:playArmatureOnce("chongwushengxingTX_bomb",nil,ccp(0,-10),23,a.pl_star1_out)UIEffectUtil:playScaleTo2(a.pl_star1_out,.1,2.7,1,0,12,24)AudioEngine.playEffectByID(488)end a.star1:playScaleTo(function()UIEffectUtil:playFadeIn(a.img_pointBig,1,5,b)end)AudioEngine.playEffectByID(487)end)a.image_giftUnlock2:setVisible(false)a.label_stargift:setVisible(false)a.image_line:setVisible(false)a.label_xingji:setVisible(false)if a.gift_id then a.image_giftUnlock2:setVisible(true)a.label_stargift:setVisible(true)a.image_line:setVisible(true)AudioEngine.playEffectByID(23)end a.label_xingji:setVisible(true)end
S[7997]=function(a)if a.itemIcon and next(a.itemIcon)~=nil then for b,c in pairs(a.itemIcon)do local d=g.mainData.bagData:getNumByTempId(b)c:updateNums(d)local e=a.itemPlus and a.itemPlus[b]if e then e:setVisible(d<=0)end end return end a.itemIcon={}a.itemSlot={}a.itemPlus={}for f=1,4 do local h="Image_exp"..f local i=a.panel:getUIByName(h)local j=a.panel:getUIByName("Image_plus"..f)local k=BaseItemIcon:new()local l=a.itemList[f]k:setTemplateId(l,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_77)local m=g.mainData.bagData:getNumByTempId(l)k:updateNums(m)i:addChild(k)j:setVisible(m<=0)a.itemIcon[l]=k a.itemSlot[l]=i a.itemPlus[l]=j end end
S[7998]=function(a)
local b=a._data.dbShopItem.sale_array
if b and#b>0 then
local c=a:getDiscountNum(b,a._data.buyNum)
if c>0 then
return g.iconTipTypeConst.IconType_1,c
end
elseif a._data.dbShopItem.is_recommend then
return g.iconTipTypeConst.IconType_2
else
if not a:checkShopType()then return end
if a:checkOnFormation()then
if a._data.item_type==g.priceTypeConst.ITEM then
if g.itemFactory:getItemTypeByTid(a._data.rewardFormat[2])==g.itemConsts.ITEM_TYPE_BROCHURE or
g.itemFactory:getItemTypeByTid(a._data.rewardFormat[2])==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then
return g.iconTipTypeConst.IconType_7
else
return g.iconTipTypeConst.IconType_3
end
else
return g.iconTipTypeConst.IconType_3
end
elseif a:checkAwake()then
return g.iconTipTypeConst.IconType_4
elseif a:checkJiBan()then
return g.iconTipTypeConst.IconType_5
elseif a:checkNeed()then
return g.iconTipTypeConst.IconType_6
elseif a:checkProtected()then
return g.iconTipTypeConst.IconType_8
end
end
return nil
end
S[7999]=function(a,b)
local c=a:getInfo().likedRewardStatus
local d={}
local e={}
if b==0 then
for f=1,#a:getCollectionConfigStaticData()do
local h=a:getCollectionConfigStaticData()[f]
local i=h.likes_attrall
local j=h.likes_gift
for k,l in pairs(c)do
local m=tonumber(k)
if l then
table.insert(d,i[m])
table.insert(e,j[m])
end
end
end
else
local n=a:getCollectionConfigStaticData()[b or 1]
local o=n.likes_attrall
local p=n.likes_gift
for q,r in pairs(c)do
local s=tonumber(q)
if r then
table.insert(d,o[s])
table.insert(e,p[s])
end
end
end
a:addCollectionAttr(d)
for t,u in ipairs(e)do
local v=g.databaseManager.herogiftReader:getRowById(u).attri_ids
a:addCollectionAttr(v)
end
end
S[8000]=function(a,b)
local c=b[1]
local d={}
local e=0
local f=c.gold_level_attr_index
local g=c["dbItem"]["gold_cost"]
local h=c["dbItem"]["gold_cost_num"]
local i=c["dbItem"]["gold_cost_coin_num"]
for j=1,f do
local k=g[j]
local l=h[j]
for m,n in pairs(k)do
if l[m]>0 then
d[n]=(d[n]or 0)+l[m]
end
end
e=e+i
end
local o=nil
if c.to_darkGold_tid then
o=c.to_darkGold_tid
else
o=c.dbItem.before_darkGold
end
local p=a:rebornArmRuneBeyond(c,o)
for q,r in pairs(p)do
d[q]=(d[q]or 0)+r
end
local s={}
s[o]=1
local t=a:itemComposeTable(s,a:armDecompose(d),e)
return t,e,d,o
end
S[8001]=function(a,b)
local c=b[1]
local d={}
local e=0
local f=c.gold_level_attr_index
local g=c["dbItem"]["gold_cost"]
local h=c["dbItem"]["gold_cost_num"]
local i=c["dbItem"]["gold_cost_coin_num"]
for j=1,f do
local k=g[j]
local l=h[j]
for m,n in pairs(k)do
if l[m]>0 then
d[n]=(d[n]or 0)+l[m]
end
end
e=e+i
end
local o=nil
if c.to_gold_tid then
o=c.to_gold_tid
else
o=c.dbItem.id
end
local p=a:rebornArmRuneBeyond(c,o)
for q,r in pairs(p)do
d[q]=(d[q]or 0)+r
end
local s={}
s[o]=1
local t=a:itemComposeTable(s,a:armDecompose(d),e)
return t,e,d,o
end
S[8002]=function(a,b)
a._attrPanel=Layout:create()
a._attrPanel:setSize(a.panel_attr:getSize())
local c=1
for d,e in ipairs(b)do
if not(e[1]==5)then
local f=a:createLabel(e[1],e[2])
a._attrPanel:addChild(f)
if c==1 then
f:setPosition(ccp(10,a.panel_attr:getSize().height-30))
elseif c==2 then
f:setPosition(ccp(60+f:getSize().width,a.panel_attr:getSize().height-30))
elseif c==3 then
f:setPosition(ccp(10,a.panel_attr:getSize().height-30*2))
elseif c==4 then
f:setPosition(ccp(60+f:getSize().width,a.panel_attr:getSize().height-30*2))
end
c=c+1
end
end
a.panel_attr:addChild(a._attrPanel)
end
S[8003]=function(a,b)
local c=a.panel:getUIByName("Button_information")
local d=a.panel:getUIByName("Button_levelUp")
local e=a.panel:getUIByName("Button_jinJie")
local f=a.panel:getUIByName("Button_huoqutujing")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local g={c,d,e,f}
a.btnList=g
local h={}
h[c]=function()a:_tabBtnsHandler(1)end
h[d]=function()a:_tabBtnsHandler(2)end
h[e]=function()a:_tabBtnsHandler(3)end
h[f]=function()a:_tabBtnsHandler(4)end
a.tabButtons:setButtons(h)
a.tabButtons:setDefaultSelect(g[b])
a.tabButtons:setBtnList(g)
a:setTabBtnListVisible()
end
S[8004]=function(a,b)
local c=a:getSlot(b)
if(c:isOpen()==false)then
return
end
local d=g.mainData.heroFormationData["position"][a.currentPosition]
if(d==nil)then
g.alertSuspend:showAlert(lang("hero_formation_alert_1"))
return
end
local e=g.mainData.heroFormationData:getYanWuInfo(a.currentPosition)
local f=g.mainData.heroFormationData:getYanWuInfo(a.currentPosition):getItem(b)
g.util.dump(b,"indexindexindexindex")
g.util.dump(e,"yanWuInfoyanWuInfoyanWuInfo")
g.util.dump(f,"itemitemitemitemitemitem")
if(f)then
g.moduleManager.open(g.panelNameConst.yanWuMainPanel,{["item"]=f,["type"]=1})
else
local h,i=FormationUtil:getToFitYanWu(a.currentPosition,b)
local j={}
j["formationPos"]=a.currentPosition
j["yanWuPos"]=b
j["bagItems"]=h
j["heroItems"]=i
g.moduleManager.open(g.panelNameConst.yanWuSelectPanel,j)
end
end
S[8005]=function(a,b)
local c={}
local d,e=a:rebornGodAnimal(b)
local f={}
local h={}
for i,j in pairs(e)do
if g.itemFactory:getItemTypeByTid(i)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then
f[i]=j
elseif g.itemFactory:getItemTypeByTid(i)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT then
h[i]=j
else
table.insert(c,{g.priceTypeConst.ITEM,i,j})
end
end
local k=a:refineryGodAnimalFragmentGetReward(h)
local l=k[g.priceTypeConst.GODANIMAL_COIN]or 0
local m=a:refineryGodAnimalGetReward(f)
d=d+(m[g.priceTypeConst.COPPER]or 0)
if d>0 then
table.insert(c,{g.priceTypeConst.COPPER,0,d})
end
l=l+(m[g.priceTypeConst.GODANIMAL_COIN]or 0)
if l>0 then
table.insert(c,{g.priceTypeConst.GODANIMAL_COIN,0,l})
end
return d,c
end
S[8006]=function(a)
a._layout=g.baseJsonUI:new("UI_current_buy")
a:addWidget(a._layout)
a._layout:addEvent(a:_createEvents())
a._layout:addTouchBeginSoundMap(a:createTabSound())
a._tips1=a._layout:getUIByName("Label_content1")
a._tips2=a._layout:getUIByName("Label_content2")
a._cancelBtn=a._layout:getUIByName("Button_cancel")
a._cancelBtn:setTitleText(lang("friend_19"))
a._sureBtn=a._layout:getUIByName("Button_confirm")
a._sureBtn:setTitleText(lang("friend_18"))
a._sureBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a._cancelBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
local b=nil
b=a._layout:getUIByName("Label_title")
g.util.addLabelStroke(b,ccc3(0x2d,0x1a,0x08))
a.pl_box=a._layout:getUIByName("Panel_check_0")
a.ck_box=a._layout:getUIByName("CheckBox_8")
a._boxTips=a._layout:getUIByName("Label_word")
end
S[8007]=function(a)
a.panel=g.baseJsonUI:new("UI_arm_colorgold_gift")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_85")
a.labelPoint=a.panel:getUIByName("Label_giftpoint")
a.panel:getUIByName("Panel_top"):setTouchEnabled(false)
a.panelGift=g.baseJsonUI:new("UI_treasure_colorgold_gift_cell")
a.listView:pushBackCustomItem(a.panelGift)
g.util.addLabelStroke(a.labelPoint,ccc3(0x9e,0x29,0x1b))
for b=1,17 do
a["skillIcon"..b]=a.panelGift:getUIByName("Image_skill"..b.."icon")
a["skillIcon"..b]:setTouchEnabled(true)
a["lbSkillLv"..b]=a.panelGift:getUIByName("Label_skill"..b)
g.util.addLabelStroke(a["lbSkillLv"..b])
end
a.panel:addEvent(a:createEventTable1())
a.panel:addTouchBeginSoundMap(a:createTabSound1())
a.panelGift:addEvent(a:createEventTable2())
a.panelGift:addTouchBeginSoundMap(a:createTabSound2())
a:updateUI()
end
S[8008]=function(a)
a.panel=g.baseJsonUI:new("UI_hero_colorgold_gift")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_85")
a.labelPoint=a.panel:getUIByName("Label_giftpoint")
a.panel:getUIByName("Panel_top"):setTouchEnabled(false)
a.panelGift=g.baseJsonUI:new("UI_hero_colorgold_gift_cell")
a.listView:pushBackCustomItem(a.panelGift)
g.util.addLabelStroke(a.labelPoint,ccc3(0x9e,0x29,0x1b))
for b=1,13 do
a["skillIcon"..b]=a.panelGift:getUIByName("Image_skill"..b.."icon")
a["skillIcon"..b]:setTouchEnabled(true)
a["lbSkillLv"..b]=a.panelGift:getUIByName("Label_skill"..b)
g.util.addLabelStroke(a["lbSkillLv"..b])
end
a.panel:addEvent(a:createEventTable1())
a.panel:addTouchBeginSoundMap(a:createTabSound1())
a.panelGift:addEvent(a:createEventTable2())
a.panelGift:addTouchBeginSoundMap(a:createTabSound2())
a:updateUI()
end
S[8009]=function(a,b)
if a.richText~=nil then
a.richText:removeFromParentAndCleanup(true)
a.richText=nil
end
a.richText=RichText:create()
local c={}
local d=ChatProxy:t_toMultiTxtTable(b)
local e=ChatProxy:getFixedLengthTextTb(d,MSGLENGTH)
for f,h in ipairs(e)do
if h.type==1 then
local i={
type=RichTextConst.TYPE_NORMAL_TEXT,
text=h.cont
}
table.insert(c,i)
elseif h.type==2 then
local j={
type=RichTextConst.TYPE_CUSTOM,
node=g.richTextUtil:createExpressionById(h.cont,22)
}
table.insert(c,j)
end
end
local k={fontSize=20}
a.richText=g.richTextUtil:createRichTextFromTable(c,CCSize(_SIZECONST.w,_SIZECONST.h/2),k)
a.richText:setPosition(ccp(0,0))
a.richText:setAnchorPoint(ccp(0,0))
a.richText:setTouchEnabled(false)
a.Panel_chat:addChild(a.richText)
end
S[8010]=function(a,b,c)
local d=ccp(115,-77)
if next(c.dbItem.spine)then
b.panel:getUIByName("Image_icon"):setVisible(false)
else
return
end
local e=c.dbItem.spine
for f,h in ipairs(e)do
local i=h[1]
local j=h[2]
local k=g.databaseManager.spineReader:getRowById(i)
local l=string.format("%slihui/%s.json",g.resPathConst.SpineRes,k.json)
local m=string.format("%slihui/%s.atlas",g.resPathConst.SpineRes,k.atlas)
local n=g.spineSpriteManager:_getSpineSprite(l,m,1)
n:setPosition(d)
n:setZOrder(j)
b:addChild(n)
local o="LIHUI"
n:playAnimation(o)
end
local p=c.dbItem.lh_effect
for q,r in ipairs(p)do
local s=a:addEffect(r[1],b,1,1)
s:setPosition(d)
s:setZOrder(r[2])
end
end
S[8011]=function(a,b,c,d)
if(b==1 or b==2 or b==3 or b==4)then
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_3)==false)then
return false
end
elseif(b==5 or b==6)then
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_56)==false)then
return false
end
elseif(b==7)then
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_55)==false)then
return false
end
elseif(b==8)then
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_74)==false)then
return false
end
elseif(b==9)then
if(g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_94)==false)then
return false
end
end
local e=a:getEquipsByType(b)
if(c==nil)then
return#e>0
else
if(#e>0)then
return a:_compareOldArmWithNewArms(c,e,d)
else
return false
end
end
end
S[8012]=function(a)
a.attrMap={}
a.outputMap={}
a.dressStoryMap={}
local b
local c={}
for d,e in ipairs(a._suitData)do
local f=e.is_story
local h=f and g.databaseManager.heroStoryDressBookReader or g.databaseManager.heroDressBookReader
local i=h:getRowById(e.id)
local j=f and i["heroStory_dress_tid"]or i["heroDress_tid"]
local k=0
for l,m in ipairs(j)do
local n=a._heroDressData[m].isHave
if(n)then
table.insert(c,m)
k=k+1
if not f then
a:_addAttrs(i["attr"..l],a.attrMap)
end
end
end
if(k==#j)then
if f then
a:_addAttrs(i["book_attr"],a.dressStoryMap)
else
a:_addAttrs(i["suit_attr"],a.attrMap)
end
if not f then
local o=g.databaseManager.heroDressBookReader:getOutputData(e.id)
a:_addOutputs(o,a.outputMap)
end
end
end
end
S[8013]=function(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT then
local b
local c=ccp(0,-130)
if a.itemInfo.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD then
b="jewel_colorgold_TX_down"
c=ccp(0,0)
elseif a.itemInfo.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_PURPLE_GOLD then
b="jewel_purpleGold_thirdTX_down"
c=ccp(0,0)
elseif a.itemInfo.purpleGold_rank and a.itemInfo.purpleGold_rank>=1 then
c=ccp(0,0)
if a.itemInfo.purpleGold_rank==1 then
b="jewel_purpleGold_firstTX_down"
elseif a.itemInfo.purpleGold_rank==2 then
b="jewel_purpleGold_secondTX_down"
else
return
end
elseif a.itemInfo.dbItem.quality>=g.itemQualityConst.ITEN_QUALITY_RED then
b="baowuTX_shenghong"
else
return
end
local d={}
d.type=g.modelConst.MT_NORMALEFFECT
d.motion_id=b
d.path="common/"
a.effectTreasureSpriteDown=g.actionDisplayManager:getActionSprite(d)
a:addNode(a.effectTreasureSpriteDown)
a.effectTreasureSpriteDown:setPosition(c)
a.effectTreasureSpriteDown:play()
end
end
S[8014]=function(a)
local b=ccp(215,-77)
if next(a.item.dbItem.spine)then
a.panel_ploy:setVisible(false)
else
return
end
local c=a.item.dbItem.spine
for d,e in ipairs(c)do
local f=e[1]
local h=e[2]
local i=g.databaseManager.spineReader:getRowById(f)
local j=string.format("%slihui/%s.json",g.resPathConst.SpineRes,i.json)
local k=string.format("%slihui/%s.atlas",g.resPathConst.SpineRes,i.atlas)
local l=g.spineSpriteManager:_getSpineSprite(j,k,1)
l:setPosition(b)
l:setZOrder(h)
a.panelEffect:addChild(l)
local m="LIHUI"
l:playAnimation(m)
end
local n=a.item.dbItem.lh_effect
for o,p in ipairs(n)do
local q=a:addEffect(p[1],a.panelEffect,1,1)
q:setPosition(b)
q:setZOrder(p[2])
end
end
S[8015]=function(a,b)
local c=b[1]
local d={}
local e=0
local f,h=c:getDarkGoldRankAndLevel()
local i=g.mainData.userdata.currentConfig["godAnimal_darkGold_number"][2]
local j=f*i+h
local k=c.dbItem["darkGold_cost"]
local l=c.dbItem["darkGold_cost_num"]
for m=1,j do
local n=k[m][1]
d[n]=(d[n]or 0)+l[m][1]
local o=k[m][2]
if o>0 then
d[o]=(d[o]or 0)+l[m][2]
end
end
e=c.dbItem.darkGold_cost_coin_num*j
local p=a:itemComposeTable({},d,e)
local q={[c.dbItem.before_darkGold or c.dbItem.id]=1}
for r,s in pairs(q)do
table.insert(p,{g.priceTypeConst.ITEM,r,s})
end
return p
end
S[8016]=function(a,b,c)if a._lastDataRef==b and a._lastIndex==c and b~=nil then return end a._lastDataRef=b a._lastIndex=c super.setData(a,b,c)a._curIndex=c local d=a:getCopyId()local e=g.databaseManager.copyReader:getCopyInfoById(d)local f=e.exp_1_hero*g.mainData.userdata.level a._expNumLbl:setText(tostring(f))a._timesLbl:setText(string.format(lang"shen_63",tostring(c)))local h,i=a:getDropsReward(b)if#h==0 then a._noDropLbl:setVisible(true)else a._noDropLbl:setVisible(false)end a._listViewAdapter:resetData(h)a._copperNumLbl:setText(i)local j=a._listViewAdapter:getShowAllCell()local k={}for l,m in ipairs(j)do local n=m:getItemContainer()n:setVisible(true)n:stopAllActions()k[l]=n end if true then return end end
S[8017]=function(a,b)
local c=b[1]
local d={}
local e=0
local f,h=c:getDarkGoldRankAndLevel()
local i=g.mainData.userdata.currentConfig["pet_darkGold_number"][2]
local j=f*i+h
local k=c.dbItem.darkGold_cost_item1
local l=c.dbItem.darkGold_cost_num1
local m=c.dbItem.darkGold_cost_item2
local n=c.dbItem.darkGold_cost_num2
for o=1,j do
d[k]=(d[k]or 0)+l[o]
end
for p=1,f do
d[m[p]]=(d[m[p]]or 0)+n[p]
end
e=c.dbItem.darkGold_cost_coin*j
local q=a:itemComposeTable({},a:petDecompose(d),e)
local r={[c.dbItem.before_darkGold or c.dbItem.id]=1}
for s,t in pairs(r)do
table.insert(q,{g.priceTypeConst.ITEM,s,t})
end
return q
end
S[8018]=function(a)
a.panel=g.baseJsonUI:new("UI_activity_singleRechargeCell")
a:addChild(a.panel)
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:addEvent(a:createTabEvent())
a.listView_Item=a.panel:getUIByName("ListView_2")
a.Label_des=a.panel:getUIByName("Label_des")
a.Label_num=a.panel:getUIByName("Label_num")
a.Label_des2=a.panel:getUIByName("Label_des2")
a.Label_rechargeNum=a.panel:getUIByName("Label_rechargeNum")
a.button_get=a.panel:getUIByName("Button_get")
a.button_recharge=a.panel:getUIByName("Button_recharge")
a.img_discount=a.panel:getUIByName("Image_discountBg")
a.lb_discount=a.panel:getUIByName("Label_discount")
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5));
a.icon:loadTexture(b)
a.icon:setPosition(ccp(796,60))
a:addChild(a.icon)
a.icon:setVisible(false)
end
S[8019]=function(a)
local b=g.mainData.herosData:getMajorHeroInfo()
local c={utid=g.mainData.userdata.utid,quality=b:getQuality(),dress_id=g.mainData.userdata.dress_id,avatar=g.mainData.userdata.avatar}
a.chetou=a:createHeadIcon(c)
a.Panel_chetou:addChild(a.chetou)
a.defenderItem={}
for d=1,4 do
local e=a.ready_treasure_cart["defender_info"][d]or{}
local f=TreasureCartHeadIconItem:new()
f:setData({head=e,index=d,cart_id=a.ready_treasure_cart.cart_id})
a.defenderItem[d]=f
a["Panel_chexiang"..d]:addChild(f)
end
a:setReward()
local h=g.timeManager:getServerTime()
local i=a.ready_treasure_cart.create_time+a._configDb.treasureGrain_exist-h
if i<1 then
a:freightTimeEndCallback()
return
end
a.freightTimerAdapter:setLessTime(i)
local j=g.timeUtil:getTimeString(i)
a.Label_time:setText(j)
end
S[8020]=function(a,b)local c=slot2Arm[b]if c==1 or c==2 or c==3 or c==4 then if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_3,true)==false then return end elseif c==5 or c==6 then if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_56,true)==false then return end elseif c==7 then if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_55,true)==false then return end elseif c==8 then if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_74,true)==false then return end elseif c==9 then if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_94,true)==false then return end end local d=g.mainData.heroFormationData.position[a.currentPosition]if d==nil then g.alertSuspend:showAlert(lang"hero_formation_alert_1")return end if c==9 then a:showGodArmView(c)elseif c==8 then a:showPetView(c)else a:showArmView(c)end end
S[8021]=function(a,b,c,d)
local e=function(b,c)
if not c then c=1 end
a.buyNum=a.buyNum+b
g.spendManager:spendByInfo(a._data.item_price[1][1],a._data.item_price[1][3]*b)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,{{a._data.item_id_num[c][1],a._data.item_id_num[c][2],a._data.item_id_num[c][3]*b}})
g.rewardManager:addRewardsByFixTb({{a._data.item_id_num[c][1],a._data.item_id_num[c][2],a._data.item_id_num[c][3]*b}},false)
a:resetBuyNum()
a:setBtnState()
end
if d then
a.proxy:buyDiscount(a.day,b,c,d-1,e)
else
a.proxy:buyDiscount(a.day,b,c,nil,e)
end
end
S[8022]=function(a,b,c,d,e)
if a.mConn==nil then
a.msgs_unused=a.msgs_unused or{}
local f={b,c,d,e}
table.insert(a.msgs_unused,f)
g.loadingManager:hideSwitchLoading()
g.loadingManager:hideDataLoading()
if(#a.msgs_unused>1)then
return
end
return
end
a.mId=a.mId+1
local h=b..'_'..a.mId
if e~=true then
g.loadingManager:showDataLoading(h)
print("Loading+=========1",h)
end
local i={
method=b,
args=d or{},
token=a.mToken,
callback={callbackName=h}
}
a.mContext[h]={c,d,nil,i}
a._timestamp_map[h]=os.time()
a._timestamp_last_send=os.time()
local j=amf3 .encode(i)
a.mConn:send(j,true)
if(g.isDebug)then
print("clint =======SuperMapNetwork=========> server",h,g.util:tableToString(d))
end
end
S[8023]=function(a)
a.panel=g.baseJsonUI:new("UI_guide_panel")
a.listview=a.panel:getUIByName("ListView_show")
a.lb_name=a.panel:getUIByName("Label_name")
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_have=a.panel:getUIByName("Label_ownNum")
a._oneKeySweepBtn=a.panel:getUIByName("Button_yijian")
a._oneKeySweepBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a._oneKeyResetBtn=a.panel:getUIByName("Button_reset")
a._oneKeyResetBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:addWidget(a.panel)
a.img_icon:setVisible(false)
a:setOutSideClose(true)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,BagGuideCell,116,2,1,549,0)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:_initData()
end
S[8024]=function(a)
a.rechargeData={}
local b=false
local c=a.dataInfo
if(a.dayIndex<=a.data.login_reward_num)then
a.rechargeData[1]={rechargeInfo=a.data["login_reward"..a.dayIndex],title=a.data.login_title[a.dayIndex],type="login"}
b=b or(not c.va_login)
end
for d=1,a.data.recharge_num do
local e=a.data.recharge_reward_num[d]
local f={}
f.rechargeInfo=a.data["recharge_reward_"..d]
f.id=tostring(d)
f.level=e
f.title=a.data["recharge_title"..d]
f.type="recharge"
b=b or(c.va_recharge[f.id].received_num<math.min(c.va_recharge[f.id].recharged_num,e[2]))
table.insert(a.rechargeData,f)
end
table.insert(a.dataArray,a.rechargeData)
sendNotification("show_festival_redPoint",{index=1,isShowRedPoint=b})
return b
end
S[8025]=function(a,b)a.jsonUI=b a:initLayout()a:fixLayout()for c=1,SLOT_NUM do local d=string.format("armSlot%s",c)local e=HeroArmSlot if c==7 then e=HeroAwakeArmSlot elseif c==8 then e=HeroPetArmSlot elseif c==9 then e=HeroGodArmSlot end a[d]=a:_creatArmSlot(string.format("Image_slot%s",c),string.format("Image_slot_red%s",c),e)end a.armSlot9:regLableDes(a.jsonUI:getUIByName"Label_slot9")a.armSlot9:regBg(a.jsonUI:getUIByName"Image_slot9_bg")for f=1,4 do local g=string.format("armSlot%s",f)local h=a[g]local i=a.jsonUI:getUIByName(string.format("Image_slot_arrow%s",f))UIEffectUtil:playFloat(i,ccp(0,-6),ccp(0,6),.35)i:setVisible(false)h:regUiArrow(i)end a.jsonUI:addEvent(a:createEventTable())a.jsonUI:addTouchBeginSoundMap(a:createTabSound())end
S[8026]=function(a,b)
local c=b[1]
local d=c.dbItem.orange_arm_id
local e=g.itemFactory:getRecord(d)
local f=e.red_cost_coin
local h={}
local i=0
for j,k in ipairs(e.red_cost_item[1])do
local l=g.itemFactory:getRecord(k)
if l.if_exp and l.if_exp==1 then
i=i+l.enhance_provide_exp*e.red_cost_item_num[1][j]
else
if h[k]==nil then
h[k]=e.red_cost_item_num[1][j]
else
h[k]=h[k]+e.red_cost_item_num[1][j]
end
end
end
local m={}
m[d]=1
local n=a:itemComposeTable(m,h,0)
if f>0 then
table.insert(n,{g.priceTypeConst.GOLD,0,f})
end
if i>0 then
table.insert(n,{g.priceTypeConst.SPIRIT_COIN,0,i})
end
return n,h,d,f
end
S[8027]=function(a,b)
local c={}
local d=b[1]
if d.darkGold_level_index>0 then
for e=1,d.darkGold_level_index do
local f=e
local h
if d.isProtagonist then
h=g.databaseManager.protagonistDarkGoldUpReader:getRowById(f)
else
h=g.databaseManager.heroDarkGoldUpReader:getRowById(f)
end
local i=h["cost1"]
local j=h["cost2"]
if i then
for k,l in pairs(i)do
if l[1]==g.priceTypeConst.ITEM then
if c[l[2]]==nil then c[l[2]]=0 end
c[l[2]]=c[l[2]]+l[3]
end
end
end
if j then
for m,n in pairs(j)do
if n[1]==g.priceTypeConst.ITEM then
if c[n[2]]==nil then c[n[2]]=0 end
c[n[2]]=c[n[2]]+n[3]
end
end
end
end
end
return c
end
S[8028]=function(a)
a._proxy:funcTip("添加拖拽")
local function b(b,c)
if c==TOUCH_EVENT_BEGAN then
a.fix=b:convertToNodeSpace(tolua.cast(b:getTouchStartPos(),"CCPoint"))
a._proxy:funcTip("开始拖拽")
a:showProgress()
elseif c==TOUCH_EVENT_MOVED then
local d=tolua.cast(b:getTouchMovePos(),"CCPoint")
local e=ccp(d.x-a.fix.x,d.y-a.fix.y)
local f=b:getParent()
a:setPosition(f:convertToNodeSpace(e))
elseif c==TOUCH_EVENT_ENDED then
a._proxy:funcTip("停止拖拽")
local g,h=a:getPosition()
a:setZOrder(500-h)
a:showProgress()
elseif c==TOUCH_EVENT_CANCELED then
a._proxy:funcTip("停止拖拽")
local i,j=a:getPosition()
a:setZOrder(500-j)
a:showProgress()
end
end
local c=a.panel:getUIByName("Panel_2")
c:setTouchEnabled(true)
a.touchPnl:setTouchEnabled(false)
c:addTouchEventListener(b)
end
S[8029]=function(a)if not a.item.isActivate then g.alertSuspend:showAlert(lang"translate_1740")return end if not(a.item.reinforce_exp>0 or a.item.progress_level>0)then g.alertSuspend:showAlert(lang"translate_1741")return end if a.item.formationPos and a.item.formationPos>0 then g.alertSuspend:showAlert(lang"translate_4541")return end local b=a.proxy:getRebornReward(a.item)local c=a.item.dbItem.greatSeal_renascence_cost[1][1]local d=a.item.dbItem.greatSeal_renascence_cost[1][3]local e=function()local e=function()a:showUIAdapter(a.page)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b)end if not g.spendManager:checkIsEnoughByInfo(c,d,true)then return end a.proxy:reborn(a.item,e,b)end local f={hasMoney={type=c,price=d}}g.moduleManager.open(g.panelNameConst.greatSealRebornRewardPanel,{b,e,f})end
S[8030]=function(a)
local b=a:getBagDBById(a._id)
local c=a:getCurrentOpenGridGold(a.currentBagOpenTimes,b.buy_storage_price)
local d=string.format(lang("zyl_bag_25"),c,b.buy_storage)
local e=a.proxy
local f=a.currentBagOpenTimes
local h=a._id
if b.buy_storage_limit<=f then
g.alertSuspend:showAlert(lang("zyl_bag_5"))
return true
end
local i=function()
if b.buy_storage_limit<f then
g.alertSuspend:showAlert(lang("zyl_bag_5"))
return
elseif g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,c,true)then
if h==BagConsts.DB_BAG_HERO then
e:openHeroGrid(c)
else
e:openGrid(BagConsts.BAG[h],b.buy_storage,c)
end
end
end
local j={
cancelCb=nil,
sureCb=i,
tip1=d,
tip2="",
spendNum=c,title=lang("bag_tip"),
cancelBtnText=lang("bag_cancel"),
sureBtnText=lang("bag_confirm")}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,j)
a:close()
end
S[8031]=function(a,b,c)
if not a["protection_godanimal"]then
a["protection_godanimal"]={}
end
local d=a["protection_godanimal"][b]
if d then
local e=false
d:setProtectionPos(nil)
local f=d:getPrototypeTid()
for h,i in ipairs(a.godAnimalData)do
local j=i:getPrototypeTid()
if f==j then
e=true
end
end
for k,l in pairs(a["protection_godanimal"])do
if k~=b then
if l:getPrototypeTid()==f then
e=true
end
end
end
if not e then
a["protection_unionMap"][f]=false
end
end
a["protection_godanimal"][b]=c
local m={}
if c then
a["protection_unionMap"][c:getPrototypeTid()]=true
c:setProtectionPos(b)
for n,o in ipairs(a.godAnimalData)do
local p=o.unionInfo:updateUnionState()
g.util:mergeTable(m,p)
end
else
end
for q,r in ipairs(a.godAnimalData)do
r:_calculateUnionAttr()
end
a:setAttrProtectionCalculateFlag()
return m
end
S[8032]=function(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_ploy_book_icon")
a.imgBeauty=a.panel:getUIByName("Image_bg")
a.labelName=a.panel:getUIByName("Label_name")
a.labelDes=a.panel:getUIByName("Label_skill_des")
a.labelLv=a.panel:getUIByName("Label_lv")
a.imgLvBg=a.panel:getUIByName("Image_lv_bg")
a.labelSlot=a.panel:getUIByName("Label_slot")
a.imgSlotBg=a.panel:getUIByName("Image_slot_bg")
a.imgLock=a.panel:getUIByName("Image_nolock")
a.imageSlotIcon=a.panel:getUIByName("Image_slot_icon")
a.imgFrame=a.panel:getUIByName("Image_frame")
a.imgFrameBg=a.panel:getUIByName("Image_frame_bg")
a.imgRed=a.panel:getUIByName("Image_red")
a.listView=a.panel:getUIByName("ListView_skill_show")
g.util.addLabelStroke(a.labelName,ccc3(0x9e,0x29,0x1b))
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[8033]=function(a,b,c)
local d=g.mainData.userdata.hero_spirit_map[c]
if(g.mainData.userdata.level<d)then
return false
end
local e={}
local f=g.mainData.heroFormationData:getSpiritInfo(b)
local h=f:getItem(c)
local i=g.mainData.userdata.slot2Spirit
local j=i[c]
local k=f:getItem(c)
local l=nil
if(k)then
l=k["type"]
end
for m,n in pairs(g.mainData.bagData.bagSpiritMap)do
if(n["dbItem"]["if_exp"]~=1)then
if(j[n["affix_type"]])then
if(f:isHaveType(n["dbItem"]["type"])==false)then
table.insert(e,n)
elseif(n["type"]==l)then
table.insert(e,n)
end
end
end
end
if(k==nil)then
return#e>0
else
if(#e>0)then
return a:_compareOldSpiritWithNewSpirits(k,e)
else
return false
end
end
end
S[8034]=function(a)
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
local b=function()
a:updateValue()
a:updateArmBg()
if a.arm:isDarkGoldMax()then
a._btn_darkGold:setVisible(false)
a._lb_name:setText(a.arm["dbItem"]["name"])
local b=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))
a._lb_name:setColor(b)
local c=g.qualityColourConst.getQualityNameById(a.arm.dbItem.quality)
a._lb_class:setText(string.format("%s",a.arm["dbItem"]["item_class"]))
end
end
local c=nil
if(a.is_level_up)then
c=function()
a.select_level=a.arm["darkGold_level"]+1
a:playUpLevelEffect(b)
end
else
c=function()
a.select_level=a.arm["darkGold_level"]+1
a:playUpRankEffect(function()
a:showUpDarkGoldOkPanel()
b()
end)
end
end
if a._proxy:sendPetToDarkGold(a.arm,c)then
a:setCanOperate(false)
end
end
S[8035]=function(a,b,c)
super.setData(a,b,c)
a.sound_id=b.sound_id
local d=b.name
local e=b.function_icon
local f=b.title_icon
a.function_id=b.function_id
local h=b.id
a.effect_name=b.effect_name
a.spine_name=b.spine_name
a.spine_offset=b.spine_offset
a.effect_offset=b.effect_offset
a.order=b.order
a:setIcon(e)
a:setTitleIcon(f)
if a.btn and a.effectBtn then
a.effectBtn:dispose()
a.btn:removeFromParentAndCleanup(true)
a.btn=nil
end
if a.sprite then
a.sprite:dispose()
a.sprite:removeFromParentAndCleanup(true)
a.sprite=nil
end
a:initTxBtn()
a.Label_intro:setText(b.intro)
a.function_node_id=b.require_function_node_id
if a.function_node_id~=nil and not g.mainData.openSwitchData:isAlreadyOpen(a.function_node_id)then
local i=g.databaseManager.openSwitchReader:preOpenDes(a.function_node_id)
a:_notOpen(i)
else
a:_open()
end
end
S[8036]=function(a)
a.item_list={}
local b={}
local c=g.databaseManager.fashionReader:getRowById(g.mainData.userdata.default_fashion_id)
table.insert(b,{g.mainData.userdata.default_fashion_id,999999})
for d,e in ipairs(a.proxy.ids)do
local f=a.proxy.dress_info[e]
local h=g.databaseManager.fashionReader:getRowById(e)
if f then
table.insert(b,{e,h.quality*10})
else
table.insert(b,{e,h.quality})
end
end
table.sort(b,function(a,b)
return a[2]>b[2]
end)
for i,j in ipairs(b)do
local k=FashionItem:new()
local l=g.databaseManager.fashionReader:getRowById(j[1])
k:setRecord(l)
k:setEquip()
k.callback=function(b)a:onSelectItem(j[1])end
a.listView:pushBackCustomItem(k)
table.insert(a.item_list,k)
end
end
S[8037]=function(a,b)
local c=b[1]
local d={}
local e=0
local f,h=c:getColorGoldRankAndLevel()
local i=g.mainData.userdata.currentConfig["brochure_colorGold_number"][2]
local j=f*i+h
local k=c.dbItem["colorGold_cost_item"]
local l=c.dbItem["colorGold_cost_num"]
local m=c.dbItem["colorGold_cost_item2"]
local n=c.dbItem["colorGold_cost_num2"]
for o=1,j do
d[k]=(d[k]or 0)+l[o]
end
for p=1,j do
if n[p]>0 then
d[m]=(d[m]or 0)+n[p]
end
end
e=c.dbItem.colorGold_cost_coin*j
local q=a:itemComposeTable({},a:brochureDecompose(d),e)
local r={[c.dbItem.before_colorGold or c.dbItem.id]=1}
for s,t in pairs(r)do
table.insert(q,{g.priceTypeConst.ITEM,s,t})
end
return q
end
S[8038]=function(a,b)
local c=b[1]
local d={}
local e=0
local f,h=c:getColorGoldRankAndLevel()
local i=g.mainData.userdata.currentConfig["godAnimal_colorGold_number"][2]
local j=f*i+h
local k=c.dbItem["colorGold_cost_item"]
local l=c.dbItem["colorGold_cost_num"]
local m=c.dbItem["colorGold_cost_item2"]
local n=c.dbItem["colorGold_cost_num2"]
for o=1,j do
d[k]=(d[k]or 0)+l[o]
end
for p=1,j do
if n[p]>0 then
d[m]=(d[m]or 0)+n[p]
end
end
e=c.dbItem.colorGold_cost_coin*j
local q=a:itemComposeTable({},a:godAnimalDecompose(d),e)
local r={[c.dbItem.before_colorGold or c.dbItem.id]=1}
for s,t in pairs(r)do
table.insert(q,{g.priceTypeConst.ITEM,s,t})
end
return q
end
S[8039]=function(a,b)
local c=b[1]
local d={}
local e=0
local f,h=c:getTrayGoldRankAndLevel()
local i=g.mainData.userdata.currentConfig["brochure_trayGold_number"][2]
local j=f*i+h
local k=c.dbItem["trayGold_cost_item"]
local l=c.dbItem["trayGold_cost_num"]
local m=c.dbItem["trayGold_cost_item2"]
local n=c.dbItem["trayGold_cost_num2"]
for o=1,j do
d[k]=(d[k]or 0)+l[o]
end
for p=1,j do
if n[p]>0 then
d[m]=(d[m]or 0)+n[p]
end
end
e=c.dbItem.trayGold_cost_coin*j
local q=a:itemComposeTable({},a:brochureDecompose(d),e)
local r={[c.dbItem.before_trayGold or c.dbItem.id]=1}
for s,t in pairs(r)do
table.insert(q,{g.priceTypeConst.ITEM,s,t})
end
return q
end
S[8040]=function(a,b)
local c=b[1]
local d={}
local e=0
local f,h=c:getTrayGoldRankAndLevel()
local i=g.mainData.userdata.currentConfig["godAnimal_trayGold_number"][2]
local j=f*i+h
local k=c.dbItem["trayGold_cost_item"]
local l=c.dbItem["trayGold_cost_num"]
local m=c.dbItem["trayGold_cost_item2"]
local n=c.dbItem["trayGold_cost_num2"]
for o=1,j do
d[k]=(d[k]or 0)+l[o]
end
for p=1,j do
if n[p]>0 then
d[m]=(d[m]or 0)+n[p]
end
end
e=c.dbItem.trayGold_cost_coin*j
local q=a:itemComposeTable({},a:godAnimalDecompose(d),e)
local r={[c.dbItem.before_trayGold or c.dbItem.id]=1}
for s,t in pairs(r)do
table.insert(q,{g.priceTypeConst.ITEM,s,t})
end
return q
end
S[8041]=function(a,b,c,d)
local e=g.databaseManager.armColorGoldGiftReader:getRowById(c)
if b.colorGoldGifts[c]and b.colorGoldGifts[c]>=e.level then
return false,lang("translate_3140")
end
if b.colorGold_rank<e.limit then
return false,lang("translate_3141")..e.limit
end
local f=false
for h,i in ipairs(e.gift_limit)do
if b.colorGoldGifts[i]and b.colorGoldGifts[i]>0 then
f=true
end
end
if not f and next(e.gift_limit)then
return false,lang("translate_3142")
end
if b._colorGoldGiftPointUsed<(e.gift_point_limit or 0)then
return false,lang("translate_3143")..e.gift_point_limit
end
for j,k in ipairs(e.limitgift)do
if b.colorGoldGifts[k]and b.colorGoldGifts[k]>0 then
return false,lang("translate_3144")
end
end
local l=e.cost[(b.colorGoldGifts[c]or 0)+1]
if l+b._colorGoldGiftPointUsed>b._colorGoldGiftPoint then
return false,lang("translate_3126")
end
return true
end
S[8042]=function(a,b,c,d)
local e=g.databaseManager.armTrayGoldGiftReader:getRowById(c)
if b.trayGoldGifts[c]and b.trayGoldGifts[c]>=e.level then
return false,lang("translate_3140")
end
if b.trayGold_rank<e.limit then
return false,lang("translate_3749")..e.limit
end
local f=false
for h,i in ipairs(e.gift_limit)do
if b.trayGoldGifts[i]and b.trayGoldGifts[i]>0 then
f=true
end
end
if not f and next(e.gift_limit)then
return false,lang("translate_3142")
end
if b._trayGoldGiftPointUsed<(e.gift_point_limit or 0)then
return false,lang("translate_3143")..e.gift_point_limit
end
for j,k in ipairs(e.limitgift)do
if b.trayGoldGifts[k]and b.trayGoldGifts[k]>0 then
return false,lang("translate_3144")
end
end
local l=e.cost[(b.trayGoldGifts[c]or 0)+1]
if l+b._trayGoldGiftPointUsed>b._trayGoldGiftPoint then
return false,lang("translate_3126")
end
return true
end
S[8043]=function(a,b,c,d)
local e=g.databaseManager.awakeColorGoldGiftReader:getRowById(c)
if b.colorGoldGifts[c]and b.colorGoldGifts[c]>=e.level then
return false,lang("translate_3140")
end
if b.colorGold_rank<e.limit then
return false,lang("translate_3141")..e.limit
end
local f=false
for h,i in ipairs(e.gift_limit)do
if b.colorGoldGifts[i]and b.colorGoldGifts[i]>0 then
f=true
end
end
if not f and next(e.gift_limit)then
return false,lang("translate_3142")
end
if b._colorGoldGiftPointUsed<(e.gift_point_limit or 0)then
return false,lang("translate_3143")..e.gift_point_limit
end
for j,k in ipairs(e.limitgift)do
if b.colorGoldGifts[k]and b.colorGoldGifts[k]>0 then
return false,lang("translate_3144")
end
end
local l=e.cost[(b.colorGoldGifts[c]or 0)+1]
if l+b._colorGoldGiftPointUsed>b._colorGoldGiftPoint then
return false,lang("translate_3126")
end
return true
end
S[8044]=function(a,b,c,d)
local e=g.databaseManager.awakeTrayGoldGiftReader:getRowById(c)
if b.trayGoldGifts[c]and b.trayGoldGifts[c]>=e.level then
return false,lang("translate_3140")
end
if b.trayGold_rank<e.limit then
return false,lang("translate_3749")..e.limit
end
local f=false
for h,i in ipairs(e.gift_limit)do
if b.trayGoldGifts[i]and b.trayGoldGifts[i]>0 then
f=true
end
end
if not f and next(e.gift_limit)then
return false,lang("translate_3142")
end
if b._trayGoldGiftPointUsed<(e.gift_point_limit or 0)then
return false,lang("translate_3143")..e.gift_point_limit
end
for j,k in ipairs(e.limitgift)do
if b.trayGoldGifts[k]and b.trayGoldGifts[k]>0 then
return false,lang("translate_3144")
end
end
local l=e.cost[(b.trayGoldGifts[c]or 0)+1]
if l+b._trayGoldGiftPointUsed>b._trayGoldGiftPoint then
return false,lang("translate_3126")
end
return true
end
S[8045]=function(a,b,c,d)
local e=g.databaseManager.petColorGoldGiftReader:getRowById(c)
if b.colorGoldGifts[c]and b.colorGoldGifts[c]>=e.level then
return false,lang("translate_3140")
end
if b.colorGold_rank<e.limit then
return false,lang("translate_3141")..e.limit
end
local f=false
for h,i in ipairs(e.gift_limit)do
if b.colorGoldGifts[i]and b.colorGoldGifts[i]>0 then
f=true
end
end
if not f and next(e.gift_limit)then
return false,lang("translate_3142")
end
if b._colorGoldGiftPointUsed<(e.gift_point_limit or 0)then
return false,lang("translate_3143")..e.gift_point_limit
end
for j,k in ipairs(e.limitgift)do
if b.colorGoldGifts[k]and b.colorGoldGifts[k]>0 then
return false,lang("translate_3144")
end
end
local l=e.cost[(b.colorGoldGifts[c]or 0)+1]
if l+b._colorGoldGiftPointUsed>b._colorGoldGiftPoint then
return false,lang("translate_3126")
end
return true
end
S[8046]=function(a,b,c,d)
local e=g.databaseManager.petTrayGoldGiftReader:getRowById(c)
if b.trayGoldGifts[c]and b.trayGoldGifts[c]>=e.level then
return false,lang("translate_3140")
end
if b.trayGold_rank<e.limit then
return false,lang("translate_3749")..e.limit
end
local f=false
for h,i in ipairs(e.gift_limit)do
if b.trayGoldGifts[i]and b.trayGoldGifts[i]>0 then
f=true
end
end
if not f and next(e.gift_limit)then
return false,lang("translate_3142")
end
if b._trayGoldGiftPointUsed<(e.gift_point_limit or 0)then
return false,lang("translate_3143")..e.gift_point_limit
end
for j,k in ipairs(e.limitgift)do
if b.trayGoldGifts[k]and b.trayGoldGifts[k]>0 then
return false,lang("translate_3144")
end
end
local l=e.cost[(b.trayGoldGifts[c]or 0)+1]
if l+b._trayGoldGiftPointUsed>b._trayGoldGiftPoint then
return false,lang("translate_3126")
end
return true
end
S[8047]=function(a,b,c,d)
local e=g.databaseManager.treasureColorGoldGiftReader:getRowById(c)
if b.colorGoldGifts[c]and b.colorGoldGifts[c]>=e.level then
return false,lang("translate_3140")
end
if b.colorGold_rank<e.limit then
return false,lang("translate_3141")..e.limit
end
local f=false
for h,i in ipairs(e.gift_limit)do
if b.colorGoldGifts[i]and b.colorGoldGifts[i]>0 then
f=true
end
end
if not f and next(e.gift_limit)then
return false,lang("translate_3142")
end
if b._colorGoldGiftPointUsed<(e.gift_point_limit or 0)then
return false,lang("translate_3143")..e.gift_point_limit
end
for j,k in ipairs(e.limitgift)do
if b.colorGoldGifts[k]and b.colorGoldGifts[k]>0 then
return false,lang("translate_3144")
end
end
local l=e.cost[(b.colorGoldGifts[c]or 0)+1]
if l+b._colorGoldGiftPointUsed>b._colorGoldGiftPoint then
return false,lang("translate_3126")
end
return true
end
S[8048]=function(a,b,c,d)
local e=g.databaseManager.treasureTrayGoldGiftReader:getRowById(c)
if b.trayGoldGifts[c]and b.trayGoldGifts[c]>=e.level then
return false,lang("translate_3140")
end
if b.trayGold_rank<e.limit then
return false,lang("translate_3749")..e.limit
end
local f=false
for h,i in ipairs(e.gift_limit)do
if b.trayGoldGifts[i]and b.trayGoldGifts[i]>0 then
f=true
end
end
if not f and next(e.gift_limit)then
return false,lang("translate_3142")
end
if b._trayGoldGiftPointUsed<(e.gift_point_limit or 0)then
return false,lang("translate_3143")..e.gift_point_limit
end
for j,k in ipairs(e.limitgift)do
if b.trayGoldGifts[k]and b.trayGoldGifts[k]>0 then
return false,lang("translate_3144")
end
end
local l=e.cost[(b.trayGoldGifts[c]or 0)+1]
if l+b._trayGoldGiftPointUsed>b._trayGoldGiftPoint then
return false,lang("translate_3126")
end
return true
end
S[8049]=function(a)
a._star1=a._jsonUI:getUIByName("Image_star1")
a._star2=a._jsonUI:getUIByName("Image_star2")
a._star3=a._jsonUI:getUIByName("Image_star3")
a._star1:setVisible(false)
a._star2:setVisible(false)
a._star3:setVisible(false)
local b={}
local c=a._jsonUI:getUIByName("Image_starBg1")
c:setVisible(false)
b[1]=c
c=a._jsonUI:getUIByName("Image_starBg2")
c:setVisible(false)
b[2]=c
c=a._jsonUI:getUIByName("Image_starBg3")
c:setVisible(false)
b[3]=c
local d=31
local e=-d/2*(a._dto.difficulties-1)
for f=1,a._dto.maxStarNum do
b[f]:setVisible(true)
end
local g=a._proxy:getStarNumByStronghId(a._chapter_id,a._copyId)
local h=1
while h<=g do
a["_star"..h]:setVisible(true)
h=h+1
end
if g==0 then
else
a:_clearSwordArmature()
end
end
S[8050]=function(a)if a.isBtnClickValid==false then return end if a.proxy:checkAwakeArmUpgradeRequest(a.arm,true)==false then return end if a.proxy.hide_awakeAdvanceTip==false then local b=a.arm.progress_level+1 local c=a.arm.dbItem.progress_item_cost[b]local d=a.arm.dbItem.progress_item_cost_number[b]if d[1]>0 then local e=c[1]local f=g.itemFactory:getRecord(e)local h,i=a.proxy:getAwakeArmUpgradeMaterialNum(e,a.arm.dbItem)if i<d[1]then local j=(d[1]-i)*a.arm.dbItem.universal_awake_id[1][2]g.moduleManager.open(g.panelNameConst.awakeAdvanceTip,{awake=a.arm.dbItem,item=f,num=j,callback=function()a.isBtnClickValid=false a.proxy:sendAwakeArmUpgradeRequest(a.arm,a.copper_cost)end})return end end end a.isBtnClickValid=false a.proxy:sendAwakeArmUpgradeRequest(a.arm,a.copper_cost)end
S[8051]=function(a)
local b=a._dto.boxReward
a:_initItemContainer(a._layout:getUIByName("Panel_mid"))
if#b>4 then
a._listViewWithBaseCellAdapter:resetData(b)
else
a:_setItemContainerData(b)
a._listViewWithBaseCellAdapter:resetData({})
end
a._tipsLbl:setText(a._dto.name)
a._rewardBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)
if proxy:getCopyPointBoxRewardIsGot(a._dto.id)then
local c=ImageView:create()
c:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_lingqu"))
c:setScale(0.75)
a._rewardBtn:setVisible(false)
a._rewardBtn:getParent():addChild(c)
c:setPosition(ccp(a._rewardBtn:getPositionX(),a._rewardBtn:getPositionY()))
else
if proxy:getCopyStarNum(a._dto.id)>0 then
a._rewardBtn:setTouchEnabled(true)
g.util:shader(a._rewardBtn,0)
else
a._rewardBtn:setTouchEnabled(false)
g.util:shader(a._rewardBtn,1)
end
end
end
S[8052]=function(a,b)
a._bgImg:stopAllActions()
a.image_titleBg:stopAllActions()
local c=CCArray:create()
local d=function()
a.button_in:setVisible(b)
a.button_out:setVisible(not b)
end
if(b)then
d()
c:addObject(CCMoveTo:create(0.1,ccp(a.image_x,a.image_y)))
local e=function()
a._bgImg:runAction(CCScaleBy:create(0.2,1,200))
end
c:addObject(CCCallFunc:create(e))
a.image_titleBg:runAction(CCSequence:create(c))
else
c:addObject(CCScaleBy:create(0.2,1,0.005))
local f=function()
local b=CCArray:create()
b:addObject(CCMoveTo:create(0.1,ccp(a.image_x-250,a.image_y)))
b:addObject(CCCallFunc:create(d))
a.image_titleBg:runAction(CCSequence:create(b))
end
c:addObject(CCCallFunc:create(f))
a._bgImg:runAction(CCSequence:create(c))
end
end
S[8053]=function(a,b)
local c=b[1]
local d={}
local e=0
local f,h=c:getPurpleGoldRankAndLevel()
local i=g.mainData.userdata.currentConfig["godanimal_purpleGold_number"][2]
local j=f*i+h
local k=c.dbItem["purpleGold_cost_item"]
local l=c.dbItem["purpleGold_cost_num"]
for m=1,j do
local n=k[m][1]
d[n]=(d[n]or 0)+l[m][1]
local o=k[m][2]
if o>0 and l[m][2]>0 then
d[o]=(d[o]or 0)+l[m][2]
end
end
e=c.dbItem.purpleGold_cost_coin*j
local p=a:itemComposeTable({},d,e)
local q={[c.dbItem.before_purpleGold or c.dbItem.id]=1}
for r,s in pairs(q)do
table.insert(p,{g.priceTypeConst.ITEM,r,s})
end
return p
end
S[8054]=function(a,b)
local c=b[1]
local d={}
local e=0
local f=nil
local h=nil
local i,j=c:getColorGoldRankAndLevel()
local k=g.mainData.userdata.currentConfig["godarm_colorGold_number"][2]
local l=i*k+j
local m=c.dbItem.colorGold_cost_item[1][1]
local n=c.dbItem.colorGold_cost_num
local o=c.dbItem.colorGold_cost_item[1][2]
local p=c.dbItem.colorGold_cost_num
for q=1,l do
d[m]=(d[m]or 0)+n[q][1]
end
for r=1,l do
d[o]=(d[o]or 0)+p[r][2]
end
e=c.dbItem.colorGold_cost_coin*l
local s=a:itemComposeTable({},d,e)
local t={[c.dbItem.before_colorGold]=1}
for u,v in pairs(t)do
table.insert(s,{g.priceTypeConst.ITEM,u,v})
end
return s
end
S[8055]=function(a,b)
local c=b[1]
local d={}
local e=0
local f=nil
local h=nil
local i,j=c:getTrayGoldRankAndLevel()
local k=g.mainData.userdata.currentConfig["godarm_trayGold_number"][2]
local l=i*k+j
local m=c.dbItem.trayGold_cost_item[1][1]
local n=c.dbItem.trayGold_cost_num
local o=c.dbItem.trayGold_cost_item[1][2]
local p=c.dbItem.trayGold_cost_num
for q=1,l do
d[m]=(d[m]or 0)+n[q][1]
end
for r=1,l do
d[o]=(d[o]or 0)+p[r][2]
end
e=c.dbItem.trayGold_cost_coin*l
local s=a:itemComposeTable({},d,e)
local t={[c.dbItem.before_trayGold]=1}
for u,v in pairs(t)do
table.insert(s,{g.priceTypeConst.ITEM,u,v})
end
return s
end
S[8056]=function(a)
a:removeArm()
if(a._arm==nil)then return end
local b=tonumber(a._arm["reinforce_level"])
local c=a._arm:getReinforceMax()
local d=b+1
local e=b.."/"..c
a._lb_level:setText(e)
local f=d.."/"..c
a._lb_next_level:setText(f)
if b>=c then
a._lb_next_level:setColor(ccc3(255,0,0))
else
a._lb_next_level:setColor(ccc3(0x42,0xcd,0x46))
end
local h=a._proxy:getReinforceCost(a._arm)
a._lb_cost:setText(tostring(h))
local i,j=a._arm:getNextStrengthGift()
if i then
a._img_gift:setVisible(true)
local k=g.databaseManager.herogiftReader:getRowById(i)
local l=string.format(lang("arm_gift_lock_level"),j)
local m=string.format("【%s】%s (%s)",k["name"],k["des"],l)
a._lb_arm_gift:setText(m)
else
a._img_gift:setVisible(false)
end
a:setAttr()
end
S[8057]=function(a,b)
local c=g.databaseManager.playerTitleReader:getRowById(b)
if c.show_type==1 then
a.profileLab:setVisible(true)
a.profileImg:setVisible(false)
a.profileLab:setText(c.name)
a.profileLab:setColor(g.util.getColorByString(c.colour))
elseif c.show_type==2 then
a.profileLab:setVisible(false)
a.profileImg:setVisible(true)
a.profileImg:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,c.large_pic))
elseif c.show_type==3 then
a.profileLab:setVisible(false)
a.profileImg:setVisible(false)
local d={}
d.type=g.modelConst.MT_NORMALEFFECT
d.motion_id=c.arma_file
d.path="common/"
if a.armature then
a.armature:dispose()
a.armature:removeFromParentAndCleanup(true)
a.armature=nil
end
a.armature=g.actionDisplayManager:getActionSprite(d)
a.armature:setScale(c.scale or 1)
a.armaturePnl:addNode(a.armature)
a.armature:playArmature(c.large_pic)
end
end
S[8058]=function(a)AudioEngine.playEffectByID(10)UIEffectUtil:playArmatureOnce("chongwushengxingTX_juanzhou",nil,ccp(g.config.fixSize.width/2,768/2),1,a.panel,1)UIEffectUtil:playArmatureOnce("jinjiechenggong_xuanwoTX_2",nil,ccp(g.config.fixSize.width/2-402,768/2-356),1,a.panel_hero,-1)UIEffectUtil:playArmatureOnce("hongzhuangTX_xishou",nil,ccp(g.config.fixSize.width/2-402,768/2-356),1,a.panel_hero,-2)UIEffectUtil:playArmatureOnce("baowuhuodeTX_up",nil,ccp(160,20),62,a.panel_up)UIEffectUtil:playArmatureOnce("hongzhuangTX_fire",nil,ccp(160,150),106,a.panel_up)UIEffectUtil:playArmature("jinjiechenggong_guangTX",nil,ccp(160,100),113,a.panel_hero)UIEffectUtil:playArmatureOnce("jinjiechenggong_hengfuguangTX_1",nil,ccp(0,0),140,a.title)local b=UIEffectUtil:playArmatureOnce("jinjiechenggong_hengfuguangTX_2",nil,ccp(0,0),140,a.title,-100)b:setScale(1.4)end
S[8059]=function(a)
a.panel=g.baseJsonUI:new("UI_activity_loginCell")
a:addChild(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Panel_num=a.panel:getUIByName("Panel_num")
a.Button_get=a.panel:getUIByName("Button_get")
a.Image_itemBg=a.panel:getUIByName("Image_itemBg")
a.Label_progress=a.panel:getUIByName("Label_progress")
local b=g.resPathConst.PublicSource.."icon/public_icon_lingqu.png"
a.icon=ImageView:create()
a.icon:setAnchorPoint(CCPoint(0.5,0.5));
a.icon:loadTexture(b)
a.icon:setPosition(ccp(789,66))
a:addChild(a.icon)
a.icon:setVisible(false)
a.dayImg=g.baseNumberImage:new(g.numberImageConst.BIG_VIP,0)
a.dayImg:setPosition(ccp(0,0))
a.dayImg:setScale(0.8)
a.Panel_num:addChild(a.dayImg)
a._list_view=a.panel:getUIByName("ListView_reward")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
end
S[8060]=function(a)
if type(a.shopData)~="table"then return end
a.shopItemsGroupMap={}
a.rewardItemsMap=a.rewardItemsMap or{}
local b=tonumber(a.goods_key)or 0
local c=a.shopData
local d,e=next(c)
if e~=nil and(type(e)~="table"or e["id"]~=nil or e["idx"]~=nil)then
c={[b+1]=a.shopData}
end
for f,g in pairs(c)do
if type(g)=="table"then
for h,i in pairs(g)do
local j=ShopItem:new()
if j:initShopData(a:getShopType(),i)~=false and j.dbShopItem then
if a.shopItemsGroupMap[f]==nil then
a.shopItemsGroupMap[f]={}
end
if j.dbShopItem.ware_type==0 then
a.rewardItemsMap[j.dbShopItemId]=j
else
j.is_multi=a.is_multi
a.shopItemsGroupMap[f][j.dbShopItemId]=j
end
end
end
end
end
a.shopItemsMap=a.shopItemsGroupMap[b+1]or{}
end
S[8061]=function(a,b,c)
super.setData(a,b,c)
a.index=c
local d=a.proxy:getNetData()
a.reward=b["reward"]
a.charge_require=b["charge_require"]
a.recharge_num=b["recharge_num"]
a.ware_buy_type=b["ware_buy_type"]
a.discount=b["discount"]
a.cbFn=b["cbFn"]
a.Label_num:setText(a.charge_require)
local e=d[tostring(a.charge_require)]["now_num"]
a.Label_rechargeNum:setText(string.format("%s/%s",a.recharge_num-e,a.recharge_num))
a.items={}
for f,g in ipairs(a.reward)do
local h={reward=g,max=#a.reward,type=a.ware_buy_type}
a.items[f]=h
end
a._listViewAdapter:resetData(a.items)
a.lb_discount:setText(string.format(lang("activity_actVIP_3"),a.discount))
a:setBtnState()
local i=a.discount>0
a.img_discount:setVisible(i)
a.lb_discount:setVisible(i)
end
S[8062]=function(a)
a.panel=g.baseJsonUI:new("UI_greatSeal_equip")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.ListView_bag_show=a.panel:getUIByName("ListView_bag_show")
a.checkBox_btn=a.panel:getUIByName("CheckBox_tips_btn")
a.checkBox_btn:setSelectedState(a.proxy.isHideEquip)
a.panel_bag=a.panel:getUIByName("Panel_bag_touch")
a.panel_page=a.panel:getUIByName("Panel_page")
for b=1,6 do
a["panel_slot"..b]=a.panel:getUIByName("Panel_slot"..b)
end
a.panel_bg_effect=a.panel:getUIByName("Panel_bg_effect")
a.bgEffect=UIEffectUtil:playArmature("shuaiyinTX_zbbg",nil,ccp(-20,75),0,a.panel_bg_effect)
a.bgEffect:setAnchorPoint(ccp(0.5,0.5))
a.bag_listViewAdapter=ListViewWithBaseCellAdapter:new()
a.bag_listViewAdapter:regUI(a.ListView_bag_show,GreatSealBagCell,95,10,2,95,10)
a.bag_listViewAdapter:regCellTouchCallBack(function(b,c)a:bagCellTouchCallBack(b,c)end)
end
S[8063]=function(a)
local b=g.databaseManager.superMapOnHookReader:getRowById(a.data.buildtID)
a.Label_name:setText(b.build_name)
local c=math.min(b.build_num,a.data.num)
a.Label_num:setText(string.format("x%s",c))
local d=string.format("%s.png",b.build_res)
a.Image_build:loadTexture(d)
a.Image_build:setScale(b.build_scale)
local e=b.onHook[1][3]
a.Label_reward1:setText(string.format(lang("translate_3762"),e))
if b.onHook[1]then
if b.onHook[1][1]==g.priceTypeConst.ITEM or b.onHook[1][1]==g.priceTypeConst.ITEM_11 then
local f=TemplateItem:new(b.onHook[1][2])
a.Image_reward1:loadTexture(f.small_pic)
a.Image_reward1:setScale(0.35)
else
local h=g.priceIconFactory:getPriceIconPath(b.onHook[1][1])
a.Image_reward1:loadTexture(h)
a.Image_reward1:setScale(1)
end
end
end
S[8064]=function(a,b)
local c={}
local d=nil
local e=nil
d=function(a)
local b={}
b[1]=a[1]
b[2]=a[2]
for d,e in ipairs(c)do
if e[1]==a[1]then
e[3]=e[3]+a[3]
return
end
end
b[3]=a[3]
table.insert(c,b)
end
e=function(a)
local b={}
b[1]=a[1]
b[2]=a[2]
for d,e in ipairs(c)do
if e[2]==a[2]then
e[3]=e[3]+a[3]
return
end
end
b[3]=a[3]
table.insert(c,b)
end
for f,h in ipairs(b)do
local i=g.databaseManager.priceIconReader:getRowById(h[1])
if i and i["merge"]==1 then
d(h)
else
e(h)
end
end
return c
end
S[8065]=function(a)
a.ui=g.baseJsonUI:new("UI_heroFormation_union")
a.listView=ListViewWithTitleLineAdapter:new()
a.listView:regUI(a.ui:getUIByName("ListView_1"),nil,cellHeight,HeroUnionTitleItem,titleCellHeight,0,1,490)
a.listView:regCellCreater(a.cellCreater,a)
a.listView_left=a.ui:getUIByName("ListView_left")
a.listView_right=a.ui:getUIByName("ListView_right")
a.button_union=a.ui:getUIByName("Button_union")
a.Button_encourage=a.ui:getUIByName("Button_encourage")
a.encourageRedP=a.ui:getUIByName("Image_encourageRedP")
a.button_union:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.Button_encourage:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.ui:addEvent(a:createEventTable())
a.ui:addTouchBeginSoundMap(a:createTabSound())
a:initHeroSlot()
a:updateListView()
a:updateHero()
a:refreshEncourageRedP()
a._btn_auto_down=a.ui:getUIByName("Button_down")
a._btn_auto_down:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
end
S[8066]=function(a,b,c)
super.setData(a,b,c)
a.buildInfo=b.buildInfo
a.userInfo=b.user
a.userData=g.mainData.superMapBrawlMapData.userData
a.selfInfo=a.userData:getSelfInfo()
a.guildsData=g.mainData.superMapBrawlMapData.guildsData
a.Image_tishi:setVisible(a.userInfo.BaseUserInfo.Uid==a.selfInfo.BaseUserInfo.Uid)
a:setHeadImage(a.userInfo.BaseUserInfo)
local d=string.format("%s.s%s",a.userInfo.BaseUserInfo.RoleName,a.userInfo.BaseUserInfo.ServerId%10000)
a.Label_geren_name:setText(d)
local e=a.guildsData:getGuildInfoById(a.userInfo.BaseUserInfo.GuildId).GuildName
a.Label_juntuan_name:setText(e)
a.Label_zhanli_num:setText(g.util.dealNumToWanStr(a.userInfo.BaseUserInfo.Power))
a.Label_tili_num:setText(a.userInfo.BaseUserWarInfo.Energy)
a.Label_geren_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.userInfo.BaseUserInfo.Quality)))
a:setBtnState(a.userInfo.BaseUserInfo,a.userInfo.BaseUserWarInfo)
a:setUserState()
end
S[8067]=function(a,b,c)
super.setData(a,b,c)
a.buildInfo=b.buildInfo
a.userInfo=b.user
a.userData=g.mainData.superMapMapData.userData
a.selfInfo=a.userData:getSelfInfo()
a.guildsData=g.mainData.superMapMapData.guildsData
a.Image_tishi:setVisible(a.userInfo.BaseUserInfo.Uid==a.selfInfo.BaseUserInfo.Uid)
a:setHeadImage(a.userInfo.BaseUserInfo)
local d=string.format("%s.s%s",a.userInfo.BaseUserInfo.RoleName,a.userInfo.BaseUserInfo.ServerId%10000)
a.Label_geren_name:setText(d)
local e=a.guildsData:getGuildInfoById(a.userInfo.BaseUserInfo.GuildId).GuildName
a.Label_juntuan_name:setText(e)
a.Label_zhanli_num:setText(g.util.dealNumToWanStr(a.userInfo.BaseUserInfo.Power))
a.Label_tili_num:setText(a.userInfo.BaseUserWarInfo.Energy)
a.Label_geren_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.userInfo.BaseUserInfo.Quality)))
a:setBtnState(a.userInfo.BaseUserInfo,a.userInfo.BaseUserWarInfo)
a:setUserState()
end
S[8068]=function(a,b)local c=a.panel:getUIByName"Button_info"local d=a.panel:getUIByName"Button_wash"local e=a.panel:getUIByName"Button_upgrade"local f=a.panel:getUIByName"Button_realwash"local g=a.panel:getUIByName"Button_gold"a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local h={c,d,e,f,g}a.btnList=h local i={}i[c]=function()a:_tabBtnsHandler(1)end i[d]=function()a:_tabBtnsHandler(2)end i[e]=function()a:_tabBtnsHandler(3)end i[f]=function()a:_tabBtnsHandler(4)end i[g]=function()a:_tabBtnsHandler(5)end a.tabButtons:setButtons(i)a.tabButtons:setDefaultSelect(h[b])a.tabButtons:setBtnList(h)a:setTabBtnListVisible()end
S[8069]=function(a,b)
local c=b[1]
local d=c.dbItem.before_darkgold or c.dbItem.id
local e=g.itemFactory:getRecord(d)
local f=e.darkgold_cost_coin*c.darkGold_rank
local h={}
local i=0
for j=1,c.darkGold_rank do
local k=e.darkgold_cost_item[j]
if type(k)=="number"then
if h[k]==nil then
h[k]=e.darkgold_cost_num[j]
else
h[k]=h[k]+e.darkgold_cost_num[j]
end
elseif type(k)=="table"then
for l,m in ipairs(k)do
if h[m]==nil then
h[m]=e.darkgold_cost_num[j][l]
else
h[m]=h[m]+e.darkgold_cost_num[j][l]
end
end
end
end
local n={}
n[d]=1
local o=a:itemComposeTable(n,h,0)
if f>0 then
table.insert(o,{g.priceTypeConst.COPPER,0,f})
end
return o,h,orange_arm_id,gold
end
S[8070]=function(a,b)
local c=b[1]
local d=c.dbItem.before_gold or c.dbItem.id
local e=g.itemFactory:getRecord(d)
local f=e.gold_cost_coin*c.gold_rank
local h={}
local i=0
for j=1,c.gold_rank do
local k=e.gold_cost_item[j]
if type(k)=="number"then
if h[k]==nil then
h[k]=e.gold_cost_num[j]
else
h[k]=h[k]+e.gold_cost_num[j]
end
elseif type(k)=="table"then
for l,m in ipairs(k)do
if h[m]==nil then
h[m]=e.gold_cost_num[j][l]
else
h[m]=h[m]+e.gold_cost_num[j][l]
end
end
end
end
local n={}
n[d]=1
local o=a:itemComposeTable(n,h,0)
if f>0 then
table.insert(o,{g.priceTypeConst.COPPER,0,f})
end
return o,h,orange_arm_id,gold
end
S[8071]=function(a)local b=g.mainData.userdata.currentConfig if a.arm:isGoldMax()then a._lb_gold_condition:setText(lang"translate_2091")a._btn_gold:setVisible(false)else local c=b.pet_gold_limit if a.arm.dbItem.quality>=c[2]then local d=b.pet_gold_limit2 local e if a.arm.gold_level==b.pet_gold_number[2]-1 then e=d[a.arm.gold_rank+1]else if a.arm.gold_rank==0 then e=0 else e=d[a.arm.gold_rank]end end if a.arm.break_level>=e then a.can_up_gold=true a._btn_gold:setVisible(true)a._lb_gold_condition:setText""else local f=string.format(lang"translate_2092",e)a._lb_gold_condition:setText(f)a._btn_gold:setVisible(false)end else local h=lang"translate_2093"if c[1]>0 then h=string.format(lang"translate_1870",h,c[1])end h=string.format(lang"translate_1873",h)a._lb_gold_condition:setText(h)a._btn_gold:setVisible(false)end end end
S[8072]=function(a,b)
if ArmConst.isArm(b.type)then
if b.colorGoldRoute==0 then
return b:isUpColorGold()
end
for c,d in ipairs(b.dbItem.colorgift[b.colorGoldRoute])do
if a:isArmCanAddGift(b,d)then
return true
end
end
return false
elseif ArmConst.isAwake(b.type)then
if b.colorGoldRoute==0 then
return b:isUpColorGold()
end
for e,f in ipairs(b.dbItem.colorgift[b.colorGoldRoute])do
if a:isAwakeCanAddGift(b,f)then
return true
end
end
return false
elseif ArmConst.isTreasure(b.type)then
if b.colorGoldRoute==0 then
return b:isUpColorGold()
end
for g,h in ipairs(b.dbItem.colorgift[b.colorGoldRoute])do
if a:isTreasureCanAddGift(b,h)then
return true
end
end
return false
elseif ArmConst.isPet(b.type)then
if b.colorGoldRoute==0 then
return b:isUpColorGold()
end
for i,j in ipairs(b.dbItem.colorgift[b.colorGoldRoute])do
if a:isPetCanAddGift(b,j)then
return true
end
end
return false
end
end
S[8073]=function(a,b)
if ArmConst.isArm(b.type)then
if b.trayGoldRoute==0 then
return b:isUpTrayGold()
end
for c,d in ipairs(b.dbItem.trayGoldgift[b.trayGoldRoute])do
if a:isArmCanAddGift(b,d)then
return true
end
end
return false
elseif ArmConst.isAwake(b.type)then
if b.trayGoldRoute==0 then
return b:isUpTrayGold()
end
for e,f in ipairs(b.dbItem.trayGoldgift[b.trayGoldRoute])do
if a:isAwakeCanAddGift(b,f)then
return true
end
end
return false
elseif ArmConst.isTreasure(b.type)then
if b.trayGoldRoute==0 then
return b:isUpTrayGold()
end
for g,h in ipairs(b.dbItem.traygift[b.trayGoldRoute])do
if a:isTreasureCanAddGift(b,h)then
return true
end
end
return false
elseif ArmConst.isPet(b.type)then
if b.trayGoldRoute==0 then
return b:isUpTrayGold()
end
for i,j in ipairs(b.dbItem.trayGoldgift[b.trayGoldRoute])do
if a:isPetCanAddGift(b,j)then
return true
end
end
return false
end
end
S[8074]=function(a,b)
local c=g.databaseManager.playerTitleReader:getRowById(b)
if c.show_type==1 then
a.profileLab:setVisible(true)
a.profileImg:setVisible(false)
a.profileLab:setText(c.name)
a.profileLab:setColor(g.util.getColorByString(c.colour))
elseif c.show_type==2 then
a.profileLab:setVisible(false)
a.profileImg:setVisible(true)
a.profileImg:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,c.large_pic))
elseif c.show_type==3 then
a.profileLab:setVisible(false)
a.profileImg:setVisible(false)
local d={}
d.type=g.modelConst.MT_NORMALEFFECT
d.motion_id=c.arma_file
d.path="common/"
if a.armature then
a.armature:dispose()
a.armature:removeFromParentAndCleanup(true)
a.armature=nil
end
a.armature=g.actionDisplayManager:getActionSprite(d)
a.armature:setScale(c.scale or 1)
a.armaturePnl:addNode(a.armature)
a.armature:playArmature(c.large_pic)
a.armaturePnl:setScale(.7)
end
end
S[8075]=function(a)if a.red_gold_effect_bg then a.red_gold_effect_bg:removeFromParentAndCleanup(true)a.red_gold_effect_bg=nil end local b=a.item.dbItem.red_gold_effect if b then a.red_gold_effect_bg=UIEffectUtil:playArmature(b,nil,ccp(0,0),0,a.panel_red_gold_effect)end if a.armBg then a.armBg:removeFromParentAndCleanup(true)a.armBg=nil end a.armBg=BaseItemBigIcon:new()a.armBg:setPosition(ccp(100,100))a.armBg:setItemInfo(a.item)a.armBg:playFloat()a.panel_shenbing_xianshi:addChild(a.armBg)a.label_name:setText(a.item:getNameWithUpgradeLevel())a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem.quality)))local c=a.item:getHeroInfo()if c then a.label_equip:setText(string.format(lang"pet_8",c:getName()))else a.label_equip:setText" "end a.label_class:setText(a.item.dbItem.item_class)a.label_type:setText(g.armConst.getGodArmNameByType(a.item.dbItem.godarm_class))end
S[8076]=function(a,b)
local c=0
local d={}
local e=0
for f,g in pairs(b)do
if g.reinforce_exp>0 then
e=e+g.reinforce_exp
for h,i in pairs(a:getSpiritExpReward(g.reinforce_exp))do
if i>0 then
if d[h]==nil then
d[h]=i
else
d[h]=d[h]+i
end
end
end
end
if g.progress_level>0 then
local j=g.progress_level
local k=g.dbItem.progress_item_cost
local l=g.dbItem.progress_item_cost_number
local m=g.dbItem.progress_copper_cost
for n=1,j do
for o,p in ipairs(k[n])do
if d[p]==nil then
d[p]=l[n][o]
else
d[p]=d[p]+l[n][o]
end
end
c=c+m[n]
end
end
if d[g.templateId]==nil then
d[g.templateId]=1
else
d[g.templateId]=d[g.templateId]+1
end
end
return d,c,e
end
S[8077]=function(a)
a.panel=g.baseJsonUI:new("UI_hero_colorgold_gift_skill")
a:addWidget(a.panel)
a.labelName=a.panel:getUIByName("Label_skillname")
a.labelTips=a.panel:getUIByName("Label_tips")
a.labelLevel=a.panel:getUIByName("Label_skill")
a.listView=a.panel:getUIByName("ListView_des")
a.imageIcon=a.panel:getUIByName("Image_skillicon")
a.labelCost=a.panel:getUIByName("Label_cost")
a.labelLimit=a.panel:getUIByName("Label_active_limit")
a.labelLimitNum=a.panel:getUIByName("Label_limitnum")
g.util.addLabelStroke(a.labelName,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelTips,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelLevel,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelCost,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelLimit,ccc3(0x9e,0x29,0x1b))
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:updateUI(true)
end
S[8078]=function(a)
a.panel=g.baseJsonUI:new("UI_jewel_colorgold_gift_skill")
a:addWidget(a.panel)
a.labelName=a.panel:getUIByName("Label_skillname")
a.labelTips=a.panel:getUIByName("Label_tips")
a.labelLevel=a.panel:getUIByName("Label_skill")
a.listView=a.panel:getUIByName("ListView_des")
a.imageIcon=a.panel:getUIByName("Image_skillicon")
a.labelCost=a.panel:getUIByName("Label_cost")
a.labelLimit=a.panel:getUIByName("Label_active_limit")
a.labelLimitNum=a.panel:getUIByName("Label_limitnum")
g.util.addLabelStroke(a.labelName,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelTips,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelLevel,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelCost,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelLimit,ccc3(0x9e,0x29,0x1b))
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:updateUI(true)
end
S[8079]=function(a)
a.panel=g.baseJsonUI:new("UI_jewel_gildGold_gift_skill")
a:addWidget(a.panel)
a.labelName=a.panel:getUIByName("Label_skillname")
a.labelTips=a.panel:getUIByName("Label_tips")
a.labelLevel=a.panel:getUIByName("Label_skill")
a.listView=a.panel:getUIByName("ListView_des")
a.imageIcon=a.panel:getUIByName("Image_skillicon")
a.labelCost=a.panel:getUIByName("Label_cost")
a.labelLimit=a.panel:getUIByName("Label_active_limit")
a.labelLimitNum=a.panel:getUIByName("Label_limitnum")
g.util.addLabelStroke(a.labelName,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelTips,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelLevel,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelCost,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelLimit,ccc3(0x9e,0x29,0x1b))
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:updateUI(true)
end
S[8080]=function(a)
a.panel=g.baseJsonUI:new("UI_treasure_colorgold_gift_skill")
a:addWidget(a.panel)
a.labelName=a.panel:getUIByName("Label_skillname")
a.labelTips=a.panel:getUIByName("Label_tips")
a.labelLevel=a.panel:getUIByName("Label_skill")
a.listView=a.panel:getUIByName("ListView_des")
a.imageIcon=a.panel:getUIByName("Image_skillicon")
a.labelCost=a.panel:getUIByName("Label_cost")
a.labelLimit=a.panel:getUIByName("Label_active_limit")
a.labelLimitNum=a.panel:getUIByName("Label_limitnum")
g.util.addLabelStroke(a.labelName,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelTips,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelLevel,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelCost,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelLimit,ccc3(0x9e,0x29,0x1b))
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:updateUI(true)
end
S[8081]=function(a)
local b=a._dto.boxReward
a:initItemContainer(a._layout:getUIByName("Panel_mid"))
if#b>4 then
a._list_adapter:resetData(b)
else
a:setItemContainerData(b)
a._list_adapter:resetData({})
end
a._tipsLbl:setText(a._dto.name)
a._rewardBtn:enableTitleStroke(ccc3(0x5c,0x33,0x20),2,true)
if a._proxy:getStronghBoxIsGot(a._chapter_id,a._dto.id)then
local c=ImageView:create()
c:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_lingqu"))
c:setScale(0.75)
a._rewardBtn:setVisible(false)
a._rewardBtn:getParent():addChild(c)
c:setPosition(ccp(a._rewardBtn:getPositionX(),a._rewardBtn:getPositionY()))
else
if a._proxy:getStarNumByStronghId(a._chapter_id,a._dto.id)>0 then
a._rewardBtn:setTouchEnabled(true)
g.util:shader(a._rewardBtn,0)
else
a._rewardBtn:setTouchEnabled(false)
g.util:shader(a._rewardBtn,1)
end
end
end
S[8082]=function(a)local b=a._proxy:getSelctId()if not b then return end if a._type==SwapConst.OP_GODANIMAL then a._select_arm_icon=GodAnimalArmatureView:new()local c=g.itemFactory:getRecord(b)if c.lh_id then a._select_arm_icon:addLihui(c.lh_id)else a._select_arm_icon:addArmature(c.motion_id)end a._select_arm_icon:setScale(.6)local d=a._panel_select_icon:getSize()a._select_arm_icon:setPosition(ccp(d.width*.5,0))a._panel_select_icon:addChild(a._select_arm_icon,0)else a._select_arm_icon=BaseItemBigIcon:new()a._select_arm_icon:setTemplateId(b)local e=a._panel_select_icon:getSize()local f=a._select_arm_icon:getSize()local h=.95 local i=20 if SwapConst.OP_TREASURE==a._type then h=.95 i=50 elseif SwapConst.OP_BROCHURE==a._type then h=.8 end local j=ccp(e.width*.5,f.height*.5*h-i)a._select_arm_icon:setScale(h)a._select_arm_icon:setPosition(j)a._panel_select_icon:addChild(a._select_arm_icon)end end
S[8083]=function(a,b)a:hideIcons()a.bt_add:setTitleText(lang"ui_702")local c=a.proxy.currentSelectItemTid local d=g.mainData.bagData:getNumByTempId(c)local e=g.itemFactory:getRecord(c).after if not e then g.alertSuspend:showAlert(lang"translate_1690")return end if d>0 then local f=(d>COMPOSE_NEED_NUM)and COMPOSE_NEED_NUM or d for h=1,f do a["icon_before"..h]:setTemplateId(c,80,1)a["icon_before"..h]:setVisible(true)g.floatTipsManager:regNode(a["icon_before"..h],g.floatTipsTypeConst.GEM_TYPE,{tid=c})end if e then a.icon_after:setTemplateId(e,80,1)a.icon_after:setVisible(true)g.floatTipsManager:regNode(a.icon_after,g.floatTipsTypeConst.GEM_TYPE,{tid=e})if d>=COMPOSE_NEED_NUM then g.util:shader(a.icon_after,0,true)a.bt_add:setTitleText(lang"ui_218")else g.util:shader(a.icon_after,1,true)a.bt_add:setTitleText(lang"ui_702")end end end end
S[8084]=function(a,b,c,d,e)
if(b=="ok")then
if(ArmConst.isArm(d.type))then
local f=d["dbItem"]["gold_cost_coin_num"]
g.mainData.userdata:delCopper(f)
d:goldLevelUp()
elseif(ArmConst.isAwake(d.type))then
local h=d["dbItem"]["gold_cost_coin_num"]
g.mainData.userdata:delCopper(h)
d:goldLevelUp()
elseif(ArmConst.isTreasure(d.type))then
local i=d["dbItem"]["gold_cost_coin_num"]
g.mainData.userdata:delCopper(i)
d:goldLevelUp()
elseif(ArmConst.isPet(d.type))then
local j=d["dbItem"]["gold_cost_coin_num"]
g.mainData.userdata:delCopper(j)
d:goldLevelUp()
end
if(d:isGoldMax())then
if d.formationPos then
local k=g.mainData.heroFormationData:updateArmUnionState(d.formationPos)
g.tipsManager:showAttributeChangeTips({["union"]=k,["gap"]=-50})
end
sendNotification(g.noteConst.ARM_TO_GOLD_OK,d)
d:initSuit()
end
if(e)then
e()
end
end
end
S[8085]=function(a,b)
local c=a.acc_time/a.maxAccTime*100
a.ProgressBar_time:setPercent(c)
a.acc_time=a.acc_time+1
local d=g.timeManager:getServerTime()
a.limitReciveTime=a.beginAccTime+a.minAccTime
if d<a.limitReciveTime then
if a.stageChange~=1 then
a.Label_tip:setVisible(true)
a.ListView_reward:setVisible(false)
g.util:shader(a.Button_receive,1,true)
end
a.stageChange=1
else
if a.stageChange~=2 then
a.Label_tip:setVisible(false)
a.ListView_reward:setVisible(true)
g.util:shader(a.Button_receive,0,true)
end
a.stageChange=2
end
local e,f=SuperMapTimeUtil:getRoundAndBeiginTime()
local h=SuperMapTimeUtil:getCurPhases()
local i=SuperMapTimeUtil:getCurSessionPhases(h[4])
local j=g.superMapConst.COMPETITION_PHASE
if not SuperMapTimeUtil:getIsMonthly(h[4])then
local k=i[j.CONFUSED_PHASE][2]+f
if d>=k then
a:removeTime()
end
end
sendNotification(g.superMapConst.CC_NOTE_REFRESH_ONHOOK_REWARD)
return g.timeUtil:getTimeString(a.acc_time)
end
S[8086]=function(a,b,c)
super.setData(a,b,c)
a._heroDto=b
a._index=c
if a._index>3 then
a.Label_rank_number:setVisible(true)
a.Image_lvBg:setVisible(true)
a.Image_ranking:setVisible(false)
a.Label_ranking:setVisible(false)
else
a.Label_rank_number:setVisible(false)
a.Image_lvBg:setVisible(false)
a.Image_ranking:setVisible(true)
a.Image_ranking:loadTexture(string.format("%spublic_icon_rank%s.png",g.resPathConst.PublicSourceIcon,a._index))
end
a.Label_ranking:setText(a._index)
local d,e,f=g.util:getPlatformNameByID_2(a._heroDto.serverId)
a.Image_channel:loadTexture(e)
a.Label_name:setText(a._heroDto.name..f)
a.Label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._heroDto.record.init_quality)))
a.Label_rank_number:setText(a._index)
a.Label_power:setText(a._heroDto.power)
a._heroIcon:setHtid(a._heroDto.utid,80,a:_getHeadPicByHtid(a._heroDto.utid,nil,a._heroDto.dressId))
end
S[8087]=function(a,b,c,d,e,f,h)local i=g.richTextConst local j={}local k={}k.text=b table.insert(j,k)local l={}l.text=c l.color=ccc3(0x2f,0xf1,0x35)table.insert(j,l)if d then local m={}m.text=d m.color=ccc3(0xff,0xff,0xff)table.insert(j,m)end if e then local n={}n.text=e table.insert(j,n)end if f then local o={}o.text=f o.color=ccc3(0xff,0xff,0xff)table.insert(j,o)end if h then local p={}p.text=h table.insert(j,p)end local q={type=2,fontSize=22,color=ccc3(0xff,0xc8,0x5c),isStroke=true,StrokeSize=1,StrokeColor=ccc3(0,0,0)}local r=g.richTextUtil:createRichTextFromTable(j,nil,q)return r end
S[8088]=function(a)local b=g.databaseManager.copyReader:getRowById(a._copyId)if b.half_length then a._img_light:setVisible(true)a._img_head:setVisible(true)local c=a._img_head:getContentSize()local d=g.databaseManager.pictureOffsetReader:getPictureInfoById(b.half_length)a._img_head:setTextureRect(CCRect(0,0,c.width,c.height))a._img_head:loadTexture(d.url)local e=a._img_head:getContentSize()if d.anchorOffset then a._img_head:setAnchorPoint(ccp(d.anchorOffset[1]/e.width,d.anchorOffset[2]/e.height))else a._img_head:setAnchorPoint(ccp(.5,0))end a._headHeight=(e.height-d.y)*d.scaleY a._img_head:setTextureRect(CCRect(d.x,0,e.width-d.x,e.height-d.y))a._img_head:setScaleX(d.scaleX)a._img_head:setScaleY(d.scaleY)else a._headHeight=100 a._img_light:setVisible(false)a._img_head:setVisible(false)end end
S[8089]=function(a)
local b=g.databaseManager.copyReader:getRowById(a._copyId)
if b.half_length then
a._img_light:setVisible(true)
a._img_head:setVisible(true)
local c=a._img_head:getContentSize()
local d=g.databaseManager.pictureOffsetReader:getPictureInfoById(b.half_length)
a._img_head:setTextureRect(CCRect(0,0,c.width,c.height))
a._img_head:loadTexture(d.url)
local e=a._img_head:getContentSize()
if d.anchorOffset then
a._img_head:setAnchorPoint(ccp(d.anchorOffset[1]/e.width,d.anchorOffset[2]/e.height))
else
a._img_head:setAnchorPoint(ccp(0.5,0))
end
a._headHeight=(e.height-d.y)*d.scaleY
a._img_head:setTextureRect(CCRect(d.x,0,e.width-d.x,e.height-d.y))
a._img_head:setScaleX(d.scaleX)
a._img_head:setScaleY(d.scaleY)
else
a._headHeight=100
a._img_light:setVisible(false)
a._img_head:setVisible(false)
end
end
S[8090]=function(a,b)
local c=b[1]
local d={}
local e=0
local f,h=c:getColorGoldRankAndLevel()
local i=g.mainData.userdata.currentConfig["arm_colorGold_number"][2]
local j=f*i+h
local k=c.dbItem["colorGold_cost_item"][1][1]
local l=c.dbItem["colorGold_cost_num"]
local m=c.dbItem["colorGold_cost_item"][1][2]
local n=c.dbItem["colorGold_cost_num"]
for o=1,j do
d[k]=(d[k]or 0)+l[o][1]
end
for p=1,j do
if n[p][2]>0 then
d[m]=(d[m]or 0)+n[p][2]
end
end
e=c.dbItem.colorGold_cost_coin*j
local q=a:itemComposeTable({},d,e)
local r={[c.dbItem.before_colorGold or c.dbItem.id]=1}
for s,t in pairs(r)do
table.insert(q,{g.priceTypeConst.ITEM,s,t})
end
return q
end
S[8091]=function(a,b)
local c=b[1]
local d={}
local e=0
local f,h=c:getColorGoldRankAndLevel()
local i=g.mainData.userdata.currentConfig["jewel_colorGold_number"][2]
local j=f*i+h
local k=c.dbItem["colorGold_cost_item"][1][1]
local l=c.dbItem["colorGold_cost_num"]
local m=c.dbItem["colorGold_cost_item"][1][2]
local n=c.dbItem["colorGold_cost_num"]
for o=1,j do
d[k]=(d[k]or 0)+l[o][1]
end
for p=1,j do
if n[p][2]>0 then
d[m]=(d[m]or 0)+n[p][2]
end
end
e=c.dbItem.colorGold_cost_coin*j
local q=a:itemComposeTable({},d,e)
local r={[c.dbItem.before_colorGold or c.dbItem.id]=1}
for s,t in pairs(r)do
table.insert(q,{g.priceTypeConst.ITEM,s,t})
end
return q
end
S[8092]=function(a,b)
local c=b[1]
local d={}
local e=0
local f,h=c:getColorGoldRankAndLevel()
local i=g.mainData.userdata.currentConfig["treasure_colorGold_number"][2]
local j=f*i+h
local k=c.dbItem["colorGold_cost_item"][1][1]
local l=c.dbItem["colorGold_cost_num"]
local m=c.dbItem["colorGold_cost_item"][1][2]
local n=c.dbItem["colorGold_cost_num"]
for o=1,j do
d[k]=(d[k]or 0)+l[o][1]
end
for p=1,j do
if n[p][2]>0 then
d[m]=(d[m]or 0)+n[p][2]
end
end
e=c.dbItem.colorGold_cost_coin*j
local q=a:itemComposeTable({},d,e)
local r={[c.dbItem.before_colorGold or c.dbItem.id]=1}
for s,t in pairs(r)do
table.insert(q,{g.priceTypeConst.ITEM,s,t})
end
return q
end
S[8093]=function(a,b)
local c=b[1]
local d={}
local e=0
local f,h=c:getDarkGoldRankAndLevel()
local i=g.mainData.userdata.currentConfig["arm_dark_gold_num"][2]
local j=f*i+h
local k=c.dbItem["darkGold_cost_item"][1][1]
local l=c.dbItem["darkGold_cost_num"]
local m=c.dbItem["darkGold_cost_item"][1][2]
local n=c.dbItem["darkGold_cost_num"]
for o=1,j do
d[k]=(d[k]or 0)+l[o][1]
end
for p=1,j do
if n[p][2]>0 then
d[m]=(d[m]or 0)+n[p][2]
end
end
e=c.dbItem.darkGold_cost_coin*j
local q=a:itemComposeTable({},d,e)
local r={[c.dbItem.before_darkGold or c.dbItem.id]=1}
for s,t in pairs(r)do
table.insert(q,{g.priceTypeConst.ITEM,s,t})
end
return q
end
S[8094]=function(a,b)
local c=b[1]
local d={}
local e=0
local f,h=c:getGildGoldRankAndLevel()
local i=g.mainData.userdata.currentConfig["arm_gildGold_number"][2]
local j=f*i+h
local k=c.dbItem["gildGold_cost_item"][1][1]
local l=c.dbItem["gildGold_cost_num"]
local m=c.dbItem["gildGold_cost_item"][1][2]
local n=c.dbItem["gildGold_cost_num"]
for o=1,j do
d[k]=(d[k]or 0)+l[o][1]
end
for p=1,j do
if n[p][2]>0 then
d[m]=(d[m]or 0)+n[p][2]
end
end
e=c.dbItem.gildGold_cost_coin*j
local q=a:itemComposeTable({},d,e)
local r={[c.dbItem.before_gildGold or c.dbItem.id]=1}
for s,t in pairs(r)do
table.insert(q,{g.priceTypeConst.ITEM,s,t})
end
return q
end
S[8095]=function(a,b)
local c=b[1]
local d={}
local e=0
local f,h=c:getGildGoldRankAndLevel()
local i=g.mainData.userdata.currentConfig["jewel_gildGold_number"][2]
local j=f*i+h
local k=c.dbItem["gildGold_cost_item"][1][1]
local l=c.dbItem["gildGold_cost_num"]
local m=c.dbItem["gildGold_cost_item"][1][2]
local n=c.dbItem["gildGold_cost_num"]
for o=1,j do
d[k]=(d[k]or 0)+l[o][1]
end
for p=1,j do
if n[p][2]>0 then
d[m]=(d[m]or 0)+n[p][2]
end
end
e=c.dbItem.gildGold_cost_coin*j
local q=a:itemComposeTable({},d,e)
local r={[c.dbItem.before_gildGold or c.dbItem.id]=1}
for s,t in pairs(r)do
table.insert(q,{g.priceTypeConst.ITEM,s,t})
end
return q
end
S[8096]=function(a,b)
local c=b[1]
local d={}
local e=0
local f,h=c:getPurpleGoldRankAndLevel()
local i=g.mainData.userdata.currentConfig["arm_purpleGold_number"][2]
local j=f*i+h
local k=c.dbItem["purpleGold_cost_item"][1][1]
local l=c.dbItem["purpleGold_cost_num"]
local m=c.dbItem["purpleGold_cost_item"][1][2]
local n=c.dbItem["purpleGold_cost_num"]
for o=1,j do
d[k]=(d[k]or 0)+l[o][1]
end
for p=1,j do
if n[p][2]>0 then
d[m]=(d[m]or 0)+n[p][2]
end
end
e=c.dbItem.purpleGold_cost_coin*j
local q=a:itemComposeTable({},d,e)
local r={[c.dbItem.before_purpleGold or c.dbItem.id]=1}
for s,t in pairs(r)do
table.insert(q,{g.priceTypeConst.ITEM,s,t})
end
return q
end
S[8097]=function(a,b)
local c=b[1]
local d={}
local e=0
local f,h=c:getTrayGoldRankAndLevel()
local i=g.mainData.userdata.currentConfig["arm_trayGold_number"][2]
local j=f*i+h
local k=c.dbItem["trayGold_cost_item"][1][1]
local l=c.dbItem["trayGold_cost_num"]
local m=c.dbItem["trayGold_cost_item"][1][2]
local n=c.dbItem["trayGold_cost_num"]
for o=1,j do
d[k]=(d[k]or 0)+l[o][1]
end
for p=1,j do
if n[p][2]>0 then
d[m]=(d[m]or 0)+n[p][2]
end
end
e=c.dbItem.trayGold_cost_coin*j
local q=a:itemComposeTable({},d,e)
local r={[c.dbItem.before_trayGold or c.dbItem.id]=1}
for s,t in pairs(r)do
table.insert(q,{g.priceTypeConst.ITEM,s,t})
end
return q
end
S[8098]=function(a,b)
local c=b[1]
local d={}
local e=0
local f,h=c:getTrayGoldRankAndLevel()
local i=g.mainData.userdata.currentConfig["jewel_trayGold_number"][2]
local j=f*i+h
local k=c.dbItem["trayGold_cost_item"][1][1]
local l=c.dbItem["trayGold_cost_num"]
local m=c.dbItem["trayGold_cost_item"][1][2]
local n=c.dbItem["trayGold_cost_num"]
for o=1,j do
d[k]=(d[k]or 0)+l[o][1]
end
for p=1,j do
if n[p][2]>0 then
d[m]=(d[m]or 0)+n[p][2]
end
end
e=c.dbItem.trayGold_cost_coin*j
local q=a:itemComposeTable({},d,e)
local r={[c.dbItem.before_trayGold or c.dbItem.id]=1}
for s,t in pairs(r)do
table.insert(q,{g.priceTypeConst.ITEM,s,t})
end
return q
end
S[8099]=function(a,b)
local c=b[1]
local d={}
local e=0
local f,h=c:getTrayGoldRankAndLevel()
local i=g.mainData.userdata.currentConfig["treasure_trayGold_number"][2]
local j=f*i+h
local k=c.dbItem["trayGold_cost_item"][1][1]
local l=c.dbItem["trayGold_cost_num"]
local m=c.dbItem["trayGold_cost_item"][1][2]
local n=c.dbItem["trayGold_cost_num"]
for o=1,j do
d[k]=(d[k]or 0)+l[o][1]
end
for p=1,j do
if n[p][2]>0 then
d[m]=(d[m]or 0)+n[p][2]
end
end
e=c.dbItem.trayGold_cost_coin*j
local q=a:itemComposeTable({},d,e)
local r={[c.dbItem.before_trayGold or c.dbItem.id]=1}
for s,t in pairs(r)do
table.insert(q,{g.priceTypeConst.ITEM,s,t})
end
return q
end
S[8100]=function(a,b,c,d)
local e=b["dbItem"]
local f={}
local h=g.mainData.userdata.currentConfig["brochure_colorGold_number"]
if c==h[1]then
d=0
end
local i=c*(h[2])+d
for j=1,i do
local k=j
local l=g.databaseManager.brochureColorGoldUpReader:getRowById(k)
local m=l["colorGold_atts"]or{}
for n,o in pairs(m)do
a:_addValue(o[1],o[2],f)
end
local p=l["colorGold_all_atts"]or{}
for q,r in pairs(p)do
a:_addValue(r[1],r[2],f)
end
end
local s={}
for t,u in pairs(f)do
f[t]=math.floor(u)
local v={}
v[1]=t
v[2]=math.floor(u)
table.insert(s,v)
end
local w=function(a,b)
return a[1]<b[1]
end
table.sort(s,w)
return s,f
end
S[8101]=function(a)a.attrMap_before_temp=a.attrMap_before a.attrMap_after_temp=a.attrMap_after local b=function()a:updateValue()a:updateArmBg()a:updateCondition()if a.arm:isGoldMax()then a._btn_gold:setVisible(false)a._lb_name:setText(a.arm.dbItem.name)local b=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem.quality))a._lb_name:setColor(b)local c=g.qualityColourConst.getQualityNameById(a.arm.dbItem.quality)a._lb_class:setText(string.format("%s",a.arm.dbItem.item_class))a._lb_quality:setText(string.format(lang"translate_2096",c))a._lb_quality:setColor(b)end end local c if a.is_level_up then c=function()a.select_level=a.arm.gold_level+1 a:playUpLevelEffect(b)end else c=function()a.select_level=a.arm.gold_level+1 a:playUpRankEffect(function()a:showUpGoldOkPanel()b()end)end end if a._proxy:sendToGoldPet(a.arm,c)then a:setCanOperate(false)end end
S[8102]=function(a)local b=a._arm.progress_level local c=a._arm:getProgressMax()local d=b+1 a._cur_level=b a._limit_level=c local e=b.."/"..c a._lb_level:setText(e)local f=a.panel:getUIByName"Panel_cost"local h=a.panel:getUIByName"Label_levelMax"local i=a.panel:getUIByName"Image_bg2"if b>=c then a._lb_next_level:setText(lang"arm_limit_level")a._lb_next_level:setColor(ccc3(255,0,0))f:setVisible(false)h:setVisible(true)i:setVisible(false)else local j=d.."/"..c a._lb_next_level:setText(j)f:setVisible(true)h:setVisible(false)i:setVisible(true)end local k,l=a._arm:getNextAdvancedGift()if k then a._img_gift:setVisible(true)local m=g.databaseManager.herogiftReader:getRowById(k)local n=string.format(lang"arm_gift_lock_upgrade",l)local o=string.format("【%s】%s (%s)",m.name,m.des,n)a._lb_arm_gift:setText(o)else a._img_gift:setVisible(false)end end
S[8103]=function(a)
a.panel=g.baseJsonUI:new("UI_crossServer_robGrain_weekCrad")
a:addWidget(a.panel)
a.panel:addEvent(a:_creatEventTb())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._listView_buyGet=ListViewWithBaseCellAdapter:new()
a._listView_buyGet:regUI(a.panel:getUIByName("ListView_buyGet"),LegionCrossFreightWeeklyCardCell,70,10,1,70)
a._listView_dailyGet=ListViewWithBaseCellAdapter:new()
a._listView_dailyGet:regUI(a.panel:getUIByName("ListView_dailyGet"),LegionCrossFreightWeeklyCardCell,70,10,1,70)
a.Label_con2_1=a.panel:getUIByName("Label_con2_1")
a.Label_con3_1=a.panel:getUIByName("Label_con3_1")
a.Button_confirm=a.panel:getUIByName("Button_confirm")
a.Panel_noOpen=a.panel:getUIByName("Panel_noOpen")
a.Panel_open=a.panel:getUIByName("Panel_open")
a.Label_time=a.panel:getUIByName("Label_time")
a.Image_yilingqu=a.panel:getUIByName("Image_yilingqu")
a.Button_confirm:enableTitleStroke(ccc3(0x9a,0x32,0x1e),1,true)
a.weekCardTimerAdapter=LessTimeLabelAdapter:new()
a.weekCardTimerAdapter:regInfo(a.Label_time,a.timerChangeFunc,a,a.weekCardTimeEndCallback,a)
end
S[8104]=function(a)
a.tabEnum={
OP_RANK_USER=1,
OP_RANK_RESULT=2,
OP_RANK_REWARD=3
}
a.tabBtns={
[a.tabEnum.OP_RANK_USER]={
btn=a.Button_groupRank,
panel=a.Panel_groupRank,
listView=a.ListView_rank,
label=a.Label_groupRank,
listObj=a._listViewUserAdapter,
},
[a.tabEnum.OP_RANK_RESULT]={
btn=a.Button_result,
panel=a.Panel_result,
listView=a.ListView_result,
label=a.Label_result,
listObj=a._listViewResultAdapter,
},
[a.tabEnum.OP_RANK_REWARD]={
btn=a.Button_reward,
panel=a.Panel_rewardReview,
listView=a.ListView_rewardReview,
label=a.Label_reward,
listObj=a._listViewRewardAdapter,
}
}
a.tabRewardEnum={
OP_PRIMARY=1,
OP_MIDDLE=2,
OP_SENIOR=3,
}
a.tabRewardBtns={
[a.tabRewardEnum.OP_PRIMARY]={
btn=a.Button_group1,
label=a.Label_group1,
},
[a.tabRewardEnum.OP_MIDDLE]={
btn=a.Button_group2,
label=a.Label_group2,
},
[a.tabRewardEnum.OP_SENIOR]={
btn=a.Button_group3,
label=a.Label_group3,
}
}
a.curRewardType=a.tabRewardEnum.OP_PRIMARY
end
S[8105]=function(a,b)
AudioEngine.playEffectByID(g.soundConst.SOUND_RAFFLE_GAOJI_JUANZHOU)
local c=function()
b()
end
a.arm_juanzhou=CCArmature:create("redianchoujiangTX")
local d=a.arm_juanzhou:getAnimation()
d:setMovementEventCallFunc(
function(c,d)
if tonumber(d)==1 then
a.arm_juanzhou:setVisible(false)
a.arm_juanzhou:removeFromParentAndCleanup(true)
a.arm_juanzhou=nil
if b then
a.panel_hide:setVisible(true)
b()
end
a.arm_juanzhou_baiping=CCArmature:create("redianchoujiangTX_baiping")
a.arm_juanzhou_baiping:setZOrder(10)
local e=a.arm_juanzhou_baiping:getAnimation()
e:setMovementEventCallFunc(
function(a,b)
if tonumber(b)==1 then
end
end
)
e:playWithIndex(0)
a._ui:addNode(a.arm_juanzhou_baiping)
a.arm_juanzhou_baiping:setPosition(ccp(g.config.visibleSize.width/2,g.config.visibleSize.height/2))
end
end
)
d:playWithIndex(0)
a._ui:addNode(a.arm_juanzhou)
a.arm_juanzhou:setZOrder(10)
a.arm_juanzhou:setPosition(ccp(g.config.visibleSize.width/2,g.config.visibleSize.height/2))
end
S[8106]=function(a,b)
local c,d={},{}
local e=b[1]
if e.awake_level_index>0 then
for f=1,e.awake_level_index do
local g=e.record["awake_item_cost"][f]
if c[g[1]]==nil then c[g[1]]=0 end
c[g[1]]=c[g[1]]+g[2]
local h=e.record["awake_hero_cost"][f]
if h then
if d[h[1]]==nil then d[h[1]]=0 end
d[h[1]]=d[h[1]]+h[2]
end
if e.record["awake_new_item_id"]and#e.record["awake_new_item_id"]>0 then
local i=e.record["awake_new_item_id"][f]
if c[i[1]]==nil then c[i[1]]=0 end
c[i[1]]=c[i[1]]+i[2]
end
end
end
for j,k in pairs(d)do
if k==0 then
d[j]=nil
end
end
return c,d
end
S[8107]=function(a,b)
local c=b[1]
local d={}
local e=0
local f=0
local h=c.darkGold_level_attr_index
local i=g.databaseManager.awakeDarkGoldUpReader
local j=c["dbItem"]["gold_cost"]
local k=c["dbItem"]["gold_cost_num"]
local l=c["dbItem"]["gold_cost_coin_num"]
for m=1,h do
local n=i:getRowById(m).cost1[1]
local o=i:getRowById(m).cost2[1]
if n and n[3]>0 then
d[n[2]]=(d[n[2]]or 0)+n[3]
end
if o and o[3]>0 then
d[o[2]]=(d[o[2]]or 0)+o[3]
end
e=e+i:getRowById(m).coin
end
local p=nil
if c.to_darkGold_tid then
p=c.to_darkGold_tid
else
p=c.dbItem.before_darkGold
end
local q={}
q[p]=1
local r=a:itemComposeTable(q,a:awakeDecompose(d),e)
return r,e,d,p,f
end
S[8108]=function(a,b)
local c=b[1]
local d={}
local e=0
local f=0
local h=c.purpleGold_level_attr_index
local i=g.databaseManager.awakePurpleGoldUpReader
local j=c["dbItem"]["gold_cost"]
local k=c["dbItem"]["gold_cost_num"]
local l=c["dbItem"]["gold_cost_coin_num"]
for m=1,h do
local n=i:getRowById(m).cost1[1]
local o=i:getRowById(m).cost2[1]
if n and n[3]>0 then
d[n[2]]=(d[n[2]]or 0)+n[3]
end
if o and o[3]>0 then
d[o[2]]=(d[o[2]]or 0)+o[3]
end
e=e+i:getRowById(m).coin
end
local p=nil
if c.to_purpleGold_tid then
p=c.to_purpleGold_tid
else
p=c.dbItem.before_purpleGold
end
local q={}
q[p]=1
local r=a:itemComposeTable(q,a:awakeDecompose(d),e)
return r,e,d,p,f
end
S[8109]=function(a,b,c)
super.ctor(a,b)
a:_initLayout()
a._cancleCb=c.cancelCb
a._sureCb=c.sureCb
a.cost=c.cost
a.item=c.item
a.slot=c.slot+#a.item.dbItem.xilian_num_unlock
local d=g.priceIconFactory:createIconByTable(a.cost,5)
a.imgIcon:addChild(d)
local e=g.mainData.bagData:getNumByTempId(a.cost[2])
a.labelOwnNum:setText(e)
a.labelCostNum:setText("|"..a.cost[3])
if e<a.cost[3]then
a.labelOwnNum:setColor(ccc3(0xdc,0x37,0x37))
end
local f=g.itemFactory:getRecord(a.cost[2])
local h=string.format(lang("translate_3877"),a.cost[3],f.name,a.item.dbItem.name,a.slot)
a.labelCostDes:setText(h)
a.labelName:setText(f.name)
a.labelName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(f.quality)))
a:setOutSideClose(true)
end
S[8110]=function(a,b,c)
if not a.isGoOnWalk then
a.isGoOnWalk=true
a._hero_sprite:playArmature(g.fightConst.MOVE_)
end
if a.isRun then
a:stopActionByTag(723)
end
local d=ccp(a:getPositionX(),a:getPositionY());
local e=a:checkHeroPos(a.m_checkRect,b);
local f=ccpSub(e,d);
local h=ccpDistance(e,d);
local i=math.abs(h)/a.m_speed;
local function j(b)
a.isGoOnWalk=false;
a.isRun=false;
if c then
c()
end
a._hero_sprite:playArmature(g.fightConst.STAND_)
end
local k=CCCallFuncN:create(j);
local l=CCMoveBy:create(i,f);
local m=CCSequence:createWithTwoActions(l,k);
m:setTag(723)
a:runAction(m)
a.isRun=true
if f.x>0 then
a:setScaleX(1)
if a.panel then a.panel:setScaleX(1)end
else
a:setScaleX(-1)
if a.panel then a.panel:setScaleX(-1)end
end
end
S[8111]=function(a,b,c)
local d=a:getStreakData()
b=b or 0
c=c or 0
local e=nil
if a._lst_fight then
e=g.mainData.legionBattleData:getLstWarInfoByCityId(a._city_id)
else
e=g.mainData.legionBattleData:getWarInfoByCityId(a._city_id)
end
local f=e[a._round]
if d then
local h={}
for i,j in pairs(d)do
local k=j["guild_id"]
local l=false
if k==f["attack_guild"]then
if j["rank"]<b then
l=true
end
else
if j["rank"]<c then
l=true
end
end
if l then
table.insert(h,j)
end
end
local m=function(a,b)
if a["streak"]==b["streak"]then
local c=a["rank"]
local d=b["rank"]
return c>d
else
return a["streak"]>b["streak"]
end
end
table.sort(h,m)
local n=10
if#h>n then
local o={}
for p=1,n do
o[p]=h[p]
end
return o
else
return h
end
return h
end
end
S[8112]=function(a)
local b=g.mainData.superMapMapData:getUserData()
local c=b.userSelfInfo
local d=g.databaseManager.clanContendReader:getRowById(1)
local e=g.timeManager:getServerTime()
local f=c.ReviveReduction or 0
a.curTime=c.LastDeadTime+d["reborn_CD"]-f-e
a.curTime=((a.curTime>0)and{a.curTime}or{0})[1]
a.totalTime=a.configData["reborn_CD"]-f
local h=a.configData["free_life"]-a.userSelfInfo.FreeReviveNum
if h>0 then
a.Label_other_left:setText(string.format(lang("translate_3652"),h,a.configData["free_life"]))
a:addTime(a.curTime)
else
a.Label_other_left:setText(lang("translate_3653"))
a.Label_other_right:setText(lang("translate_3654"))
end
a.ProgressBar_other:setPercent(a.curTime/a.totalTime*100)
a.clickFun=function()
local b=a.proxy:getMapStartPos()
sendNotification(g.superMapConst.CC_SET_LOCALIZATION,{coor=b})
end
local i=ccc3(0x42,0xcd,0x46)
a.Label_other_left:setColor(i)
end
S[8113]=function(a,b,c)
a.index=c
a.id=b.id
a.cbFn=b.fn
a.reward=b.items
a.ware_buy_type=b.recivetype
a.recharge_type=b.recharge_type
a._lb_day:setText(string.format(lang("ui_4345"),a.id))
g.util.addLabelStroke(a._lb_day,ccc3(150,56,0))
local d=Layout:create()
local e=0
if a.ware_buy_type==2 then
e=20
end
for f,h in ipairs(a.reward)do
local i=ActivityItemCell:new()
local j={reward=h,max=#a.reward,type=a.ware_buy_type,icon_type=g.priceTypeConst.TYPE_4}
i:setData(j,f)
d:addChild(i)
local k=5+((110+e)*(f-1))
i:setPosition(ccp(k,5))
a.items[f]=i
end
d:setSize(CCSizeMake(10+((110+e)*#a.reward)-e,110))
a.rewardLV:pushBackCustomItem(d)
a:setBtnState(b)
end
S[8114]=function(a)
a:addIcon()
if a._data.dbShopItem.ware_type==1 then
a.bt_buy:setVisible(true)
a.bt_exchange:setVisible(false)
elseif a._data.dbShopItem.ware_type==0 then
a.bt_buy:setVisible(false)
a.bt_exchange:setVisible(true)
end
a.lb_own:setVisible(false)
a:_updateHasNum()
a.lb_coinNum:setText(a._data.price1)
a.img_coin:loadTexture(a._data.goldTypeIconPath1)
if a._data.price2 then
a.panel_coin2:setVisible(true)
a.lb_coinNum2:setText(a._data.price2)
a.img_coin2:loadTexture(a._data.goldTypeIconPath2)
a.panel_coin:setPosition(ccp(a._panel1_posX,a._panel1_posY))
a.panel_coin2:setPosition(ccp(a._panel2_posX,a._panel2_posY))
else
a.panel_coin2:setVisible(false)
a.panel_coin:setPosition(ccp(a._panel1_posX,a._panel1_posY-12))
end
if a._data.price1>0 then
a.panel_coin:setVisible(true)
else
a.panel_coin:setVisible(false)
a.panel_coin2:setPositionY(a._panel2_posY+24)
end
a:setBuyTimesStatus()
a:setBuyLimitStatus()
end
S[8115]=function(a)
if not a._attack_info then
return
end
local b,c,d,e=a:getHpInfoByRound(a._cur_round_num)
if b and c then
local f=b*100/c
a._lb_my_hp:setText(string.format("%s/%s",b,c))
a._progress_red_my:_removeTimer()
if a._cur_round_num==0 then
a._progress_red_my:setPercent(f-2)
else
local g=a._progress_my:getPercent()
a._progress_red_my:motionProgress(1,g-2,f-10)
end
a._progress_my:setPercent(f)
end
if d and e then
local h=math.floor(d*100/e)
a._progress_red_enemy:_removeTimer()
if a._cur_round_num==0 then
a._progress_red_enemy:setPercent(h-2)
else
local i=a._progress_enemy:getPercent()
a._progress_red_enemy:motionProgress(1,i-2,h-10)
end
a._progress_enemy:setPercent(h)
a._lb_enemy_hp:setText(string.format("%s/%s",d,e))
end
local j=a._attack_info["round_num"]
local k=3
local l=math.min(a._cur_round_num+1,j)
a:upDateRound(a._roundTest)
end
S[8116]=function(a,b)
a.all_effect_cb=b
local c=a.itemsData:getCityHomeInfoByGuildId(a.userSelfInfo.BaseUserInfo.GuildId)
if c then
local d=a.mapInstance:getMap():getTilePos(c.coorId)
local e=ccp(d.x/a.scaFactor,d.y/a.scaFactor)
local f=function()
if a.convergeEffect then
a.convergeEffect:removeFromParentAndCleanup(true)
a.convergeEffect=nil
end
local b=ccp(e.x+8,e.y+3)
local c=0
a.cb1=function()
if a.warnEffect then
a.warnEffect:removeFromParentAndCleanup(true)
a.warnEffect=nil
end
c=c+1
if c==3 then
if a.all_effect_cb then
a.all_effect_cb()
end
else
a.warnEffect=g.uiEffectUtil:playArmature("clanContend_warn_ditushanguang","clanContend_warn_ditushanguang",b,0,a.Panel_9,0,a.cb1)
end
end
a.warnEffect=g.uiEffectUtil:playArmature("clanContend_warn_ditushanguang","clanContend_warn_ditushanguang",b,0,a.Panel_9,0,a.cb1)
end
a.convergeEffect=g.uiEffectUtil:playArmature("clanContend_warn_fangkuanghuiju","clanContend_warn_fangkuanghuiju",ccp(0,0),0,a.Panel_effect,0,f)
end
end
S[8117]=function(a,b)
if(b["dbItem"]==nil)then
a.arm=b
a:setLinkData(b)
return
end
a.itemName:setText(b["dbItem"]["name"])
a.itemName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b["dbItem"]["quality"])))
a:setArmLabelLevel(b)
a:addIcon(b["dbItem"]["id"])
local c=b:getHeroInfo()
local d=nil
if(c)then
d=string.format(lang("arm_28"),c:getName())
else
d=" "
end
a.label_hero:setText(d)
a.arm=b
a:addAttr(a.arm["attrMap"])
local e=a.arm["toAddUnionNum"]
if(e>0)then
a.label_des:setText(string.format(lang("arm_29"),e))
else
a.label_des:setText(" ")
end
if(a.arm["formationPos"])then
a.button_equip:setTitleText(lang("arm_30"))
a.button_equip:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal.png")
else
a.button_equip:setTitleText(lang("arm_31"))
a.button_equip:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal_press.png")
end
end
S[8118]=function(a,b,c)
a._id=b.id
a._needNum=b.num
a._item=TemplateItem:new()
a._advanceItem=b.item
a._item:initData(a._id)
local d=SoulStoneProxy:ins():getHunShiMaterialNum(a._id,a._advanceItem,true)
a:_createItemIcon(b.id,b.num)
local e=ccc3(g.qualityColourConst.getColourByQualityId(a._item.dbItem.quality))
a._nameLbl:setColor(e)
a._nameLbl:setPosition(ccp(a._icon:getSize().width+10,a._icon:getSize().height-25))
a._nameLbl:setText(a._item.dbItem.name)
a._numLbl:setText(d)
local f=a._nameLbl:getPositionX()
a._numLbl:setPositionX(f)
a._needNumLbl:setText(string.format("/%d",a._needNum))
a._needNumLbl:setPositionX(f+a._numLbl:getSize().width)
local h=ccc3(0xce,0xba,0xad)
if d<a._needNum then
h=ccc3(0xfe,0x1a,0x0e)
end
a._numLbl:setColor(h)
end
S[8119]=function(a,b,c)
a.index=c
a.id=b.id
a.reward=b.items
a.ware_buy_type=b.recivetype
a.recharge_type=b.recharge_type
a._lb_day:setText(string.format(lang("ui_4345"),a.id))
g.util.addLabelStroke(a._lb_day,ccc3(150,56,0))
local d=Layout:create()
local e=0
if a.ware_buy_type==2 then
e=20
end
for f,h in ipairs(a.reward)do
local i=ActivityItemCell:new()
local j={reward=h,max=#a.reward,type=a.ware_buy_type,icon_type=g.priceTypeConst.TYPE_4}
i:setData(j,f)
d:addChild(i)
local k=5+((110+e)*(f-1))
i:setPosition(ccp(k,5))
a.items[f]=i
end
d:setSize(CCSizeMake(10+((110+e)*#a.reward)-e,110))
a.rewardLV:pushBackCustomItem(d)
a._img_get:setVisible(false)
a._btn_reward:setVisible(false)
end
S[8120]=function(a,b)
local c=b
a.master_id=b
a.label_title:setText(title_str[b])
a.label_tip:setText(tip_str[b])
local d=a:getMasterLevel(c)
local e=g.databaseManager.lvUpMasterReader:getMasterLevelMaxLimit(c)
a.next_minLevel=g.databaseManager.lvUpMasterReader:getMinLevel(c,d+1)
a.label_levelBefore:setText(string.format(level_str[b],d))
a.label_level:setText(string.format(level_str[b],d))
if(d==0)then
a.label_notice:setVisible(true)
a.label_notice:setText(notice_str[b])
else
a.label_notice:setVisible(false)
end
if(d<e)then
a.label_levelAfter:setText(string.format(level_str[b],d+1))
a.label_levelRequire:setText(string.format(levelRequire_str[b],a.next_minLevel))
else
a.label_levelAfter:setText(" ")
a.label_levelRequire:setText(" ")
end
a:setAttr(c,d)
local f=a:getArmsByMasterId(c)
local h,i=a.armInfo:getMasterAlert(b)
a.arm_alert=i
a:setArms(f)
end
S[8121]=function(a,b)
for c=1,6 do
a["label_attr"..c]:setVisible(false)
end
local d={}
local e=b.heroInfo
local f=e.dress_per_attr
local h=e.dress_anger_init
local i=e.dress_attack_init
table.insert(d,h)
table.insert(d,i)
for j,k in ipairs(f)do
local l=g.databaseManager.affixReader:getAffixNameById(k[1])
a["label_attr"..j]:setText(l.."+"..(k[2]/100).."%")
a["label_attr"..j]:setVisible(true)
end
if g.util:getTblLen(i)>0 then
local m=lang("translate_2810")
a["label_attr5"]:setVisible(i[1][2]>0)
a["label_attr5"]:setText(m.."+"..(i[1][2]/100).."%")
end
if g.util:getTblLen(h)>0 then
local n=lang("translate_2811")
a["label_attr6"]:setVisible(h[1][2]>0)
a["label_attr6"]:setText(n.."+"..(h[1][2]/100).."%")
end
end
S[8122]=function(a,b,c,d,e,f,h)local i=c local j=d or{}if e~=true then a:funcTip("镖车信息",i)a._dataClass:changeRobTime(-1,b.result)local k=i.leader local l=g.mainData.userdata j.myInfo={name=l.uname,quality=g.mainData.herosData:getMajorHeroInfo():getQuality(),fc=g.mainData.heroFormationData:getFc(),htid=l.utid}j.oppoInfo={name=k.name,quality=k.quality,fc=k.fight_force,htid=k.utid}a:funcTip("个人劫镖 creatFight 战斗数据 ",j)g.moduleManager.close(g.panelNameConst.legionCrossFreightCartDetailPanel)end a.tBattleCB=function(c)a:funcTip("战斗结果：",{c,b.result})local d if c==1 then d=true else d=false end a:fightEndCallback(b,d,j,e,f)end a._dataClass:leaveScene()FightProxy:decodeFightReport(b.battle_record)FightProxy._fightBaseData.isTimeMachineAtt=true g.battleManager:creatFight(g.fightConst.LEGION_CROSS_FREIGHT_ROB,{["startData"]=j})end
S[8123]=function(a)
a._panel=g.baseJsonUI:new("UI_repalce_SelectCell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._img_slot=a._panel:getUIByName("Image_item")
a._img_select=a._panel:getUIByName("Image_nike")
a._lb_name=a._panel:getUIByName("Label_name")
a._lb_level=a._panel:getUIByName("Label_levelNum")
a._lb_att1_name=a._panel:getUIByName("Label_attr1")
a._lb_att1=a._panel:getUIByName("Label_attrNum1")
a._lb_att2_name=a._panel:getUIByName("Label_attr2")
a._lb_att2=a._panel:getUIByName("Label_attrNum2")
a._lb_att3_name=a._panel:getUIByName("Label_attr3")
a._lb_att3=a._panel:getUIByName("Label_attrNum3")
a._lb_att4=a._panel:getUIByName("Label_attrNum")
local b=a._img_slot:getSize()
local c=ccp(a._img_slot:getPosition())
a._img_jiban=ImageView:create()
a._img_jiban:setPosition(ccp(c.x+20,c.y+b.height-20))
a:addChild(a._img_jiban,2)
a._panel:addTouchEventListener(function(b,c)a:selected(b,c)end)
end
S[8124]=function(a,b)
local c=a[string.format("slot_%s",b)]
if(c:isOpen())then
a.currentPosition=b
local d=g.mainData.heroFormationData:getPartnerHeroInfo(b)
if(d)then
g.moduleManager.open(g.panelNameConst.formationHeroDetail,{d["hid"],1,nil,nil,b})
else
g.moduleManager.open(g.panelNameConst.formationHeroChoose,{2,b})
end
else
local e=g.mainData.userdata.hero_partner_gold[b]
if(e)then
local f=g.mainData.userdata.hero_partner_map[b]
if(g.mainData.userdata.level>=f)then
local h=function()a:onOpenPartnerOk(b)end
local i={sureCb=function()a.proxy:sendOpenPartner(b,h)end,tip1="",
title=lang("heroUnion_6"),cancelBtnText=lang("heroUnion_7"),sureBtnText=lang("heroUnion_8"),isBlackBg=false,richText=string.format(lang("heroUnion_9"),e)}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,i)
else
g.alertSuspend:showAlert(string.format(lang("heroUnion_10"),f))
end
end
end
end
S[8125]=function(a,b)
local c=b[1]
local d={}
local e=0
local f=0
local h=c.purpleGold_level_attr_index
local i=g.databaseManager.petPurpleGoldUpReader
local j=c.dbItem.purpleGold_cost_item1
local k=c.dbItem.purpleGold_cost_num1
local l=c.dbItem.purpleGold_cost_item2
local m=c.dbItem.purpleGold_cost_num2
local n,o=c:getPurpleGoldRankAndLevel()
for p=1,h do
d[j]=(d[j]or 0)+k[p]
end
for q=1,n do
d[l[q]]=(d[l[q]]or 0)+m[q]
end
e=c.dbItem.purpleGold_cost_coin*h
local r=a:itemComposeTable({},a:petDecompose(d),e)
local s=nil
if c.to_purpleGold_tid then
s=c.to_purpleGold_tid
else
s=c.dbItem.before_purpleGold or c.dbItem.id
end
local t={[s]=1}
local u=a:itemComposeTable({},a:petDecompose(d),e)
for v,w in pairs(t)do
table.insert(u,{g.priceTypeConst.ITEM,v,w})
end
return u
end
S[8126]=function(a,b,c)a.proxy.isAction=true if a.img_name then a.img_name:setOpacity(255)end if a.lb_num then a.lb_num:setOpacity(255)end if true then a:setPosition(b)if c then a:addSwordArmature()a:_showDotaDialog()a:_addEffect()end return end a.img_name:setOpacity(0)a.lb_num:setOpacity(0)a:setPosition(ccp(b.x,640))local d=CCMoveTo:create(.3,b)local e=CCEaseIn:create(d,10)local f=CCCallFunc:create(function()if a._guideMotionEndCb then a._guideMotionEndCb()a._guideMotionEndCb=nil end a.proxy.isAction=true a.img_name:runAction(CCFadeIn:create(3/60))a.lb_num:runAction(CCFadeIn:create(3/60))local b=CCDelayTime:create(10/60)local d=CCCallFunc:create(function()if c then a:addSwordArmature()a:_showDotaDialog()a:_addEffect()end end)a:runAction(CCSequence:createWithTwoActions(b,d))end)a:runAction(CCSequence:createWithTwoActions(e,f))end
S[8127]=function(a)local b=a.arm.star_level a.star1:setStarNum(b-1)a.star2:setStarNum(b)a.attr_add={}for c=1,4 do local d=a[string.format("label_attrName%s",c)]local e=a[string.format("label_attrBefore%s",c)]local f=a[string.format("label_attrAfter%s",c)]local h=a[string.format("label_num%s",c)]local i=a[string.format("image_point%s",c)]local j=a[string.format("image_add%s",c)]local k=a.arm.dbItem.star_add[c]if k then local l=k[1]local m,n=k[2]*(b-1),k[2]*b local o=g.databaseManager.affixReader:getName(l)d:setText(o)e:setText(m)f:setText(n)h:setText(0)a.attr_add[c]=n-m else d:setVisible(false)e:setVisible(false)f:setVisible(false)h:setVisible(false)i:setVisible(false)j:setVisible(false)end end end
S[8128]=function(a,b,c)
if not a:checkArmFitEvolveCondition(b,c)then
return
end
if(b["dbItem"]["upgrade_cost_coin"]>g.mainData.userdata.copper)then
if(c)then
g.alertSuspend:showAlert(lang("armRed_1"))
end
return false
end
local d=nil
local e=b["dbItem"]["upgrade_cost_item"]
local f=b["dbItem"]["upgrade_cost_item_num"]
for h,i in ipairs(e)do
for j,k in ipairs(i)do
local l=g.mainData.bagData:getNumByTempId(k)
local m=f[h][j]
if g.itemFactory:getItemTypeByTid(k)==g.itemConsts.ITEM_TYPE_ARM then
local n=g.mainData.bagData:getItemByTempId(k)
local o=0
for p,q in pairs(n)do
local r=q:isReinforced()
local s=q:isProgressed()
if not r and not s then
o=o+1
end
end
l=o
end
if(l<m)then
local t=g.itemFactory:getRecord(k)
if(c)then
g.alertSuspend:showAlert(string.format(lang("armRed_2"),t["name"]))
end
return false
end
end
end
return true,d
end
S[8129]=function(a)
for b=1,2 do
local c=a._dataClass:getBuffInfoByType(b)
a["img_buff"..b]:setVisible(c>0)
end
a._proxy:funcTip("敌我信息",{a._myInfo,a._enemyInfo})
a.lb_myLegionName:setText(a._myInfo.legionName)
a.lb_myName:setText(a._myInfo.playerName)
a.lb_enemyLegionName:setText(a._enemyInfo.legionName)
a.lb_enemyName:setText(a._enemyInfo.playerName)
a.lb_myScore:setText(g.util.dealNumToWanStr(a._myInfo.score))
a.lb_enemyScore:setText(g.util.dealNumToWanStr(a._enemyInfo.score))
a.lb_myScoreChange:setText("+"..g.util.dealNumToWanStr(a._myInfo.scoreChange))
a.lb_enemyScoreChange:setText("-"..g.util.dealNumToWanStr(a._enemyInfo.scoreChange))
a.img_win:setVisible(a._myInfo.isWinner)
a.img_lose:setVisible(not a._myInfo.isWinner)
a:_heroIconMotion(a.panel_myHero,a._myInfo.htid,a._myInfo.dressId,a._myInfo.isWinner)
a:_heroIconMotion(a.panel_enemyHero,a._enemyInfo.htid,a._enemyInfo.dressId,a._enemyInfo.isWinner)
end
S[8130]=function(a,b)
if a.currentClass==BagConsts.BUTTONFRAGMENT then
a:filterQualityData(a:getArmFragment(),b)
elseif a.currentClass==BagConsts.BUTTONSOULFRAGMENT then
a:filterQualityData(a:getHeroFragment(),b)
elseif a.currentClass==BagConsts.BUTTONAWAKEFRAGMENT then
a:filterQualityData(a:getAwakeFragment(),b)
elseif a.currentClass==BagConsts.BUTTONTREASUREFRAGMENT then
a:filterQualityData(a:getTreasureFragment(),b)
elseif a.currentClass==BagConsts.BUTTONPETFRAGMENT then
a:filterQualityData(a:getPetFragment(),b)
elseif a.currentClass==BagConsts.BUTTONITEM then
a:filterQualityData(a:getItem(),b)
elseif a.currentClass==BagConsts.BUTTONGODFRAGMENT then
a:filterQualityData(a:getGodFragment(),b)
elseif a.currentClass==BagConsts.BUTTONGODANIMALFRAGMENT then
a:filterQualityData(a:getGodAnimalFragment(),b)
elseif a.currentClass==BagConsts.BUTTONHEROLEGEND then
a:filterQualityData(a:getHeroLegendItem(),b)
elseif a.currentClass==BagConsts.BUTTONHEROLEGENDFRAGMENT then
a:filterQualityData(a:getHeroLegendFragment(),b)
elseif a.currentClass==BagConsts.BUTTONBROCHUREFRAGMENT then
a:filterQualityData(a:getBrochureFragment(),b)
elseif a.currentClass==BagConsts.BUTTONBINGFURAGMENT then
a:filterQualityData(a:getBingFuFragment(),b)
end
end
S[8131]=function(a,b,c,d)
local e=a.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId
local f=a.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId
local h=a:getSelfIsFight()
local i=true
if b.BuildHP<=0 then
if d then g.alertSuspend:showAlert(lang("translate_3641"))end
i=false
else
if e==b.BuildId then
local j=a.userData.userSelfInfo.BaseUserInfo.GuildId
if j~=b.GuildId then
if a.userData.userSelfInfo.BaseUserWarInfo.State~=g.superMapConst.EGuildWarUserState.GWUS_DEF_ATK then
i=false
end
if h then
if d then g.alertSuspend:showAlert(lang("translate_3648"))end
i=false
end
if not b:isOccupied()then
if not a:isSameGuildForAttackQuene(j,c)then
if d then g.alertSuspend:showAlert(lang("translate_3640"))end
i=false
end
else
local k=b.BuildId
local l=b.GuildId
local m=a.userData:isEmptyForDefendQuene(k,l)
if not m then
if d then g.alertSuspend:showAlert(lang("translate_3649"))end
i=false
end
end
else
if d then g.alertSuspend:showAlert(lang("translate_3650"))end
i=false
end
end
end
return i
end
S[8132]=function(a)
local b=g.mainData.userdata.hero_partner_num_max
local c={}
local d={}
for e=1,b do
local f=a:getPartnerHeroInfo(e)
table.insert(d,f)
end
table.sort(d,function(a,b)
if a.level~=b.level then
return a.level>b.level
end
end)
local h=g.mainData.userdata.union_open_num
for i=1,h do
local j=d[i]
table.insert(c,j)
end
a.unionDatas=c
local k=99999
for l,m in ipairs(a.unionDatas)do
if m.level<k then
k=m.level
end
end
a.minLevel=k
local n=0
for o,p in ipairs(a.gradeLevels)do
if k>=p then
n=o
end
end
a.heroUnlockLevel=n
local q
if#a.unionDatas~=b then
q=0
elseif a.heroUnlockLevel<a.unlockLevel then
q=a.heroUnlockLevel
else
q=a.unlockLevel
end
a.trueUnlockLevel=q
if q==0 then
a:refreshAttrs({})
else
a:refreshAttrs(g.databaseManager.heroUnionEncourageReader:getRowById(q).property)
end
a.dirty=false
end
S[8133]=function(a)
local b=g.mainData.userdata.hero_partner_num_max
local c={}
local d={}
for e=1,b do
local f=a:getPartnerHeroInfo(e)
table.insert(d,f)
end
table.sort(d,function(a,b)
if a.level~=b.level then
return a.level>b.level
end
end)
local h=g.mainData.userdata.union_open_num
for i=1,h do
local j=d[i]
table.insert(c,j)
end
a.unionDatas=c
local k=99999
for l,m in ipairs(a.unionDatas)do
if m.level<k then
k=m.level
end
end
a.minLevel=k
local n=0
for o,p in ipairs(a.gradeLevels)do
if k>=p then
n=o
end
end
a.heroUnlockLevel=n
local q
if#a.unionDatas~=h then
q=0
elseif a.heroUnlockLevel<a.unlockLevel then
q=a.heroUnlockLevel
else
q=a.unlockLevel
end
a.trueUnlockLevel=q
if q==0 then
a:refreshAttrs({})
else
a:refreshAttrs(g.databaseManager.heroUnionEncourageReader:getRowById(q).property)
end
a.dirty=false
end
S[8134]=function(a,b)
a._data=b
a:addHeroIcon()
local c=0
if a._data["allDamage"]>0 then
c=tonumber(string.format("%.4f",a._data["damage"]/a._data["allDamage"]))
end
if a._data["damage"]==0 or c==0 then
a.lb_attack:setText(a._data["damage"])
a.progress_bar:setPercent(0)
a.lb_pre:setText("(0%)")
else
a.lb_pre:setVisible(false)
local d=c
if c>0 and c<0.03 then
d=0.03
end
local e=tonumber(string.format("%.3f",1.5*d))
a.progress_bar:motionProgress(e,0,math.floor(d*100))
local f={["label"]=a.lb_attack,["startNumber"]=0,["endNumber"]=a._data["damage"],["motionTime"]=e
,["motionSection"]=10,["maxScale"]=1.3,callback=function()
if not tolua.isnull(a.lb_pre)then
a.lb_pre:setVisible(true)
a.lb_pre:setText(string.format("(%s%%)",c*100))
end
end}
g.numberUtil:numberMotion(f)
end
end
S[8135]=function(a,b)
local c=b.data.send_data
if a._data.itemData==nil then return end
local d=c["modfiy"][a._data.itemData.tempItemType]
local e=c["add"][a._data.itemData.tempItemType]
if e then
if e[a._data.itemData.templateId]==nil then
return
end
elseif d then
if d[a._data.itemData.templateId]==nil then
return
end
else
return
end
if a.icon then
a.icon:setIconInfoByTb(a._data.rewardFormat,a:getTip())
end
a:setBuyTimesStatus()
a:setBuyLimitStatus()
if a._data.item_type==g.priceTypeConst.ITEM then
if a._data.itemData.tempItemType==g.itemConsts.ITEM_TYPE_FRAGMENT or a._data.itemData.tempItemType==g.itemConsts.ITEM_TYPE_HEROFRAGMENT
or a._data.itemData.tempItemType==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT or a._data.itemData.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT then
a.lb_own:setVisible(true)
a.lb_own:setText(string.format("(%s/%s)",g.mainData.bagData:getNumByTempId(a._data.itemData.templateId),a._data.fragmentCount))
end
end
a.lb_coinNum:setText(a._data.price1)
end
S[8136]=function(a,b)
local c={}
if b and next(b)~=nil then
for d,e in pairs(b)do
local f=g.databaseManager.superMapOnHookReader:getRowById(tonumber(d))
local h=math.min(f.build_num,e)
for i,j in ipairs(f.onHook)do
local k=j[2]
local l={j[1],j[2],j[3]*h}
if c[k]and c[k][2]==j[2]and j[1]==c[k][1]then
c[k][3]=c[k][3]+j[3]*h
l[3]=c[k][3]+j[3]*h
else
c[k]={j[1],j[2],j[3]*h}
end
end
end
end
local m={}
for n,o in pairs(c)do
local p={o[1],o[2],o[3]}
table.insert(m,p)
end
local q=g.util:mergeRewards(m)or{}
return q
end
S[8137]=function(a)
local b=a.arm["dbItem"]["red_cost"]
for c,d in ipairs(b)do
local e=g.itemFactory:getRecord(d[1])
a["slot"..c]:addContent(d[1])
a[string.format("label_icon%s_name",c)]:setText(e["name"])
a[string.format("label_icon%s_num",c)]:setText(string.format("%s/%s",g.mainData.bagData:getNumByTempId(d[1]),d[2]))
local f=g.mainData.bagData:getNumByTempId(d[1])<d[2]
if(f)then
a[string.format("label_icon%s_num",c)]:setColor(ccc3(0xdc,0x37,0x37))
else
a[string.format("label_icon%s_num",c)]:setColor(ccc3(0xff,0xf8,0xd0))
end
end
a.label_cost_num:setText(a.arm["dbItem"]["red_cost_coin"])
local h=g.mainData.userdata.copper<a.arm["dbItem"]["red_cost_coin"]
if(h)then
a.label_cost_num:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_cost_num:setColor(ccc3(0xff,0xf8,0xd0))
end
end
S[8138]=function(a)
a.npcData={}
local b={}
for c,d in ipairs(a.teamInfo["monsters"])do
if d[1]~=a.record.monster then
table.insert(b,d)
end
end
for e=1,5 do
local f=a["image_hero"..e]
local h=a["lb_heroName"..e]
if(b[e])then
local i=g.priceIconFactory:createIconById(g.priceTypeConst.MONSTER,b[e][1],nil,g.priceTypeConst.TYPE_4)
f:addChild(i)
local j=g.databaseManager.monsterReader:getRowById(b[e][1])
local k=g.databaseManager.monsterTmplReader:getRowById(j["prototype_id"])
h:setText(j.name)
if k["init_quality"]then
local l=g.qualityColourConst.getColourByQualityId(k["init_quality"])
h:setColor(ccc3(l))
end
a.npcData[e]={record=j,icon=i,heroName=h,monster=b[e],image_zhenwang=a["image_zhenwang"..e]}
else
f:setVisible(false)
h:setVisible(false)
a["image_zhenwang"..e]:setVisible(false)
end
end
a:updateNpcState()
end
S[8139]=function(a,b)
a.items={}
local c=0
local d=0
for e,f in ipairs(GodArmBookData._suitData)do
d=d+f.star
end
local h=g.databaseManager.godArmBookGiftReader:getRowById(1)
local i=0
for j=1,#h.star_num do
if d<h.star_num[j]then
break
end
i=j
end
local k={}
for l=1,#h.star_gift do
if l<=i then
k[l]={h.star_gift[l],h.star_num[l],true}
else
k[l]={h.star_gift[l],h.star_num[l],false}
end
end
for m,n in pairs(k)do
c=c+1
local o=a:createItem(m,n)
a.panel:addChild(o)
a.items[c]=o
end
local p=c
a:setSize(CCSize(a.panel:getSize().width,100*p+50))
for q,r in ipairs(a.items)do
r:setPosition(ccp(0,-100*q))
end
a.panel:setPosition(ccp(0,100*p))
end
S[8140]=function(a,b,c,d,e,f)
if b==nil then return end
if e then
a.img_title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,e))
end
a.item=f
a.label_num:setText(a:getXilianNum(f))
local h=0
for i,j in ipairs(b)do
if j[1]~=0 then
h=h+1
end
end
local k=h+1
local l=0
for m=#b,1,-1 do
local n=b[m][1]
if n~=0 then
l=l+1
local o=b[m][2]
local p=a:createLabel(n,o,b[m][3])
p:setPosition(ccp(30,_labelHeight*(l-1)+5+a._noteHeight))
a:addChild(p)
end
end
local q=k*_labelHeight+_titleHeight+a._noteHeight
a.panel_title:setPositionY(_labelHeight*k+5+a._noteHeight)
a.panel:setSize(CCSizeMake(a.panel:getSize().width,q))
a:setSize(CCSizeMake(a.panel:getSize().width,q))
end
S[8141]=function(a)
local b=nil
a:addTouchEventListener(
function(c,d)
if(a.status)then
return
end
if d==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(60)
b=c:convertToNodeSpace(tolua.cast(c:getTouchStartPos(),"CCPoint"))
local e=a:creatDragTemp()
DragManager:ins():setSourceUI(a._sourceUI)
DragManager:ins():addItem(e)
DragManager:ins():moveItem(c:convertToWorldSpace(ccp(0,0)))
DragManager:ins():checkTouchOverSlot()
a:hide(true)
elseif d==TOUCH_EVENT_MOVED then
local f=c:getParent()
local g=tolua.cast(c:getTouchMovePos(),"CCPoint")
local h=ccp(g.x-b.x,g.y-b.y)
DragManager:ins():moveItem(h)
DragManager:ins():checkTouchOverSlot()
elseif d==TOUCH_EVENT_CANCELED then
AudioEngine.playEffectByID(61)
DragManager:ins():checkTouchOverSlotEnd()
DragManager:ins():removeItem()
a:hide(false)
elseif d==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(61)
DragManager:ins():checkTouchOverSlotEnd()
DragManager:ins():removeItem()
a:hide(false)
end
end
)
end
S[8142]=function(a)
a._panel=g.baseJsonUI:new("UI_trade_mainItem")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._con_size=a._panel:getSize()
a:setSize(a._con_size)
a:addChild(a._panel)
a._btn_build=a._panel:getUIByName("Button_building")
a._img_title=a._panel:getUIByName("Image_titleBg")
a._img_red=a._panel:getUIByName("Image_tips")
a._img_red_icon=a._panel:getUIByName("Image_icon")
a._img_red:setVisible(false)
a._img_red2=a._panel:getUIByName("Image_tips2")
a._img_red_icon2=a._panel:getUIByName("Image_icon2")
a._img_red2:setVisible(false)
local function b(b,c)
if c==TOUCH_EVENT_BEGAN then
a._btn_build:setScale(0.9)
g.util:shader(a._btn_build,1,true,true)
AudioEngine.playEffectByID(g.soundConst.SOUND_CLICK_BUILD)
else
local d=false
if c==TOUCH_EVENT_ENDED then
a:buildHandler()
d=true
elseif c==TOUCH_EVENT_CANCELED then
d=true
end
if d then
a._btn_build:setScale(1)
g.util:shader(a._btn_build,0,true)
end
end
end
a._btn_build:addTouchEventListener(b)
end
S[8143]=function(a,b)
local c=a.panel:getSize()
a.data=b
a.rank=b.rank-1
a.arm=b.arm
local d=a.arm.dbItem["colorGold_cost_item"][1][1]
local e=a.arm.dbItem["colorGold_cost_num"]
local f=a.arm.dbItem["colorGold_cost_item"][1][2]
local h=a.arm.dbItem["colorGold_cost_num"]
for i=1,8 do
local j=a.rank
if i==8 then
j=j+1
end
a["_lblLevel"..i]:setText(string.format(lang("translate_2457"),j,i%8))
local k=i+(i-1-(i-1)%4)/4
a["_lblItemName"..k]:setText(g.itemFactory:getRecord(d).name)
a["_lblNum"..k]:setText("×"..e[a.rank*8+i][1])
if i%4==0 then
a["_lblItemName"..k+1]:setText(g.itemFactory:getRecord(f).name)
a["_lblNum"..k+1]:setText("×"..h[a.rank*8+i][2])
end
end
end
S[8144]=function(a,b)
local c=a.panel:getSize()
a.data=b
a.rank=b.rank-1
a.arm=b.arm
local d=a.arm.dbItem["gildGold_cost_item"][1][1]
local e=a.arm.dbItem["gildGold_cost_num"]
local f=a.arm.dbItem["gildGold_cost_item"][1][2]
local h=a.arm.dbItem["gildGold_cost_num"]
for i=1,8 do
local j=a.rank
if i==8 then
j=j+1
end
a["_lblLevel"..i]:setText(string.format(lang("translate_2457"),j,i%8))
local k=i+(i-1-(i-1)%4)/4
a["_lblItemName"..k]:setText(g.itemFactory:getRecord(d).name)
a["_lblNum"..k]:setText("×"..e[a.rank*8+i][1])
if i%4==0 then
a["_lblItemName"..k+1]:setText(g.itemFactory:getRecord(f).name)
a["_lblNum"..k+1]:setText("×"..h[a.rank*8+i][2])
end
end
end
S[8145]=function(a,b)
local c=a.panel:getSize()
a.data=b
a.rank=b.rank-1
a.arm=b.arm
local d=a.arm.dbItem["ironGold_cost_item"][1][1]
local e=a.arm.dbItem["ironGold_cost_num"]
local f=a.arm.dbItem["ironGold_cost_item"][1][2]
local h=a.arm.dbItem["ironGold_cost_num"]
for i=1,8 do
local j=a.rank
if i==8 then
j=j+1
end
a["_lblLevel"..i]:setText(string.format(lang("translate_2457"),j,i%8))
local k=i+(i-1-(i-1)%4)/4
a["_lblItemName"..k]:setText(g.itemFactory:getRecord(d).name)
a["_lblNum"..k]:setText("×"..e[a.rank*8+i][1])
if i%4==0 then
a["_lblItemName"..k+1]:setText(g.itemFactory:getRecord(f).name)
a["_lblNum"..k+1]:setText("×"..h[a.rank*8+i][2])
end
end
end
S[8146]=function(a,b)
local c=a.panel:getSize()
a.data=b
a.rank=b.rank-1
a.arm=b.arm
local d=a.arm.dbItem["trayGold_cost_item"][1][1]
local e=a.arm.dbItem["trayGold_cost_num"]
local f=a.arm.dbItem["trayGold_cost_item"][1][2]
local h=a.arm.dbItem["trayGold_cost_num"]
for i=1,8 do
local j=a.rank
if i==8 then
j=j+1
end
a["_lblLevel"..i]:setText(string.format(lang("translate_2457"),j,i%8))
local k=i+(i-1-(i-1)%4)/4
a["_lblItemName"..k]:setText(g.itemFactory:getRecord(d).name)
a["_lblNum"..k]:setText("×"..e[a.rank*8+i][1])
if i%4==0 then
a["_lblItemName"..k+1]:setText(g.itemFactory:getRecord(f).name)
a["_lblNum"..k+1]:setText("×"..h[a.rank*8+i][2])
end
end
end
S[8147]=function(a,b,c)super.ctor(a)a._proxy=RobGrainProxy:ins()a._dataClass=g.mainData.legionCrossFreightData a._redPointTable={}if b~=nil then a._nextStr=b.next a._nextData=b.nextData or{}end a.myCarts={}a.othersCarts={}a.enemyCarts={}a._showMyCart=false a._showEnemyCart=false a.extendInfo=true a.refreshTimerLab=nil a._isRefreshCd=false a._gameSpeed=1 a._proxy:funcTip("当前游戏速度 = "..a._gameSpeed)a._lastOthersCartOnRail={-200,-200,-200,-500}a._lastEnemyCartOnRail={-200,-200,-200,-500}a._othersCartNumOnRail={0,0,0,0}a._enemyCartNumOnRail={0,0,0,0}a._dataClass.isok=false a._proxy:checkDataAvialable(function()a._proxy:funcTip("当前时间："..g.timeManager:getServerTime())a:dataReady()if#a._dataClass._tempFreightReward>0 then local b=a._dataClass._tempFreightReward g.moduleManager.open(g.panelNameConst.legionCrossFreightSuccessPanel,{reward=b})a._dataClass._tempFreightReward={}end end)end
S[8148]=function(a,b)
a.day=b.day
a.number=b["number"]
a.isGet=b["isGet"]
a.achieveId=b["achieveId"]
a.isReceive=b["isReceive"]
a.dto=ActSevenDayDTO:new(a.achieveId)
a.reward=a.dto["rewards"]
a.label_condition:setText(a.dto["name"])
if a.number>-1 then
if a.dto["targetNum"]<a.number then a.number=a.dto["targetNum"]end
a.label_num:setText(string.format("(%s/%s)",a.number,a.dto["targetNum"]))
else
a.label_num:setText("")
end
local c=a.label_condition:getSize()
a.label_num:setPosition(ccp(c.width+44,15))
a:closeItems()
for d=1,#a.reward do
local e=g.priceIconFactory:createIconByTable(a.reward[d],g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(e)
local f=20+(105*(d-1))
e:setPosition(ccp(f,15))
a.items[d]=e
end
a:setBtnState()
end
S[8149]=function(a)
if a._carriageIndex==0 then
a._isLeader=true
else
a._isLeader=false
end
a.btn_carriage:setVisible(not a._isLeader)
a.lb_passengerNum:setVisible(not a._isLeader)
if a._isLeader then
local b=a.data
a._listViewPassenger:resetData(b)
else
local c=a.data
a._listViewPassenger:resetData(c)
local d=#a.data
local e=a._dataClass:getPassengerNumByCarriageId(a._index)
a.lb_passengerNum:setText(string.format("%d/%d",d,e))
end
a.lv_rewardViewLeader:setVisible(a._isLeader)
a.lv_rewardViewPassenger:setVisible(not a._isLeader)
local f=a._dataClass:getTempNewCartInfo(a._dataClass._curTempNewCartType)
local g=f.cart_tid
local h=a._dataClass:getCartConfigDataById(g)
a.img_leaderRewardBg:setVisible(a._isLeader)
a.img_carriageRewardBg:setVisible(not a._isLeader)
local i={}
if a._isLeader then
i=h.reward
a._listViewRewardTab[LEADER]:resetData(i)
a.img_carriage:loadTexture("gameImage/icon/"..h.icon_image..".png")
else
i=h["drop_id"..a._carriageIndex]
a._listViewRewardTab[PASSENGER]:resetData(i)
a.img_carriage:loadTexture("gameImage/icon/"..h.icon_image_chexiang..".png")
end
end
S[8150]=function(a)
if a.armBg1~=nil then
a.armBg1:removeFromParentAndCleanup(true)
a.armBg1=nil
end
if a.armBg2~=nil then
a.armBg2:removeFromParentAndCleanup(true)
a.armBg2=nil
end
a.tfd_quality1:setText(string.format("%s",a.item["dbItem"]["item_class"]))
a.tfd_quality2:setText(string.format("%s",a.item["dbItem"]["item_class"]))
a.armBg1=BaseItemBigIcon:new()
a.armBg1:setItemInfo(a.item)
a.armBg1:playFloat()
a.pl_arm1:addChild(a.armBg1)
a.armBg2=BaseItemBigIcon:new()
a.armBg2:setItemInfo(a.item)
a.armBg2:playFloat()
a.pl_arm2:addChild(a.armBg2)
if a.red_gold_effect_bg1 then
a.red_gold_effect_bg1:removeFromParentAndCleanup(true)
a.red_gold_effect_bg1=nil
end
if a.red_gold_effect_bg2 then
a.red_gold_effect_bg2:removeFromParentAndCleanup(true)
a.red_gold_effect_bg2=nil
end
local b=a.item["dbItem"]["red_gold_effect"]
if b then
a.red_gold_effect_bg1=UIEffectUtil:playArmature(b,nil,ccp(0,0),0,a.panel_red_gold_effect1)
a.red_gold_effect_bg2=UIEffectUtil:playArmature(b,nil,ccp(0,0),0,a.panel_red_gold_effect2)
end
end
S[8151]=function(a)
if a.equipShowTimer then
a.equipShowTimer=g.timerManager:removeTimer(a.equipShowTimer)
a.equipShowTimer=nil
end
if a.equipAttrTimer then
a.equipAttrTimer=g.timerManager:removeTimer(a.equipAttrTimer)
a.equipAttrTimer=nil
end
if a.equipShow~=0 then
local b=a.titleData[a.equipShow]
if b.titleCData.is_infinite==0 then
local c=function(...)
a:setShowTitle(0)
a.equipShowTimer=nil
sendNotification(g.noteConst.PLAYER_TITLE_EQUIP_CHG)
end
local d=b.time+b.titleCData.time-g.timeManager:getServerTime()
if d>=0 then
a.equipShowTimer=g.timerManager:addTimer(d,nil,c,1,nil,nil,0)
else
end
end
end
if a.equipAttr~=0 then
local e=a.titleData[a.equipAttr]
if e.titleCData.is_infinite==0 then
local f=function(...)
a:setAttrTitle(0)
a.equipAttrTimer=nil
sendNotification(g.noteConst.PLAYER_TITLE_EQUIP_CHG)
end
local h=e.time+e.titleCData.time-g.timeManager:getServerTime()
if h>=0 then
a.equipAttrTimer=g.timerManager:addTimer(h,nil,f,1,nil,nil,0)
else
end
end
end
end
S[8152]=function(a)
local b
if a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_ARM then
b=g.mainData.bagData:checkArmRefineryPoint()
elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_HERO then
b=g.mainData.herosData:checkHeroRefinery()
elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_AWAKE then
b=g.mainData.bagData:checkAwakeRefineryPoint()
elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_PET then
b=g.mainData.bagData:checkPetRefineryPoint()
elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_SPIRIT then
b=false
elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_GOD then
b=g.mainData.bagData:checkGodRefineryPoint()
elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_GOD_ANIMAL then
b=g.mainData.bagData:checkGodAnimalRefineryPoint()
elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_BROCHURE then
b=g.mainData.bagData:checkBrochureRefineryPoint()
elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_YANWU then
b=false
end
if a.redIcon==nil and b then
a.redIcon=a:createRedIcon()
a.bt_autoAdd:addChild(a.redIcon)
a.redIcon:setPositionX(a.redIcon:getPositionX()+47)
a.redIcon:setPositionY(a.redIcon:getPositionY()-30)
elseif a.redIcon and b==false then
a.redIcon:removeFromParentAndCleanup(true)
a.redIcon=nil
end
a.redImage:setVisible(a.proxy:getCollectRed())
end
S[8153]=function(a,b)
local c=b[1]
local d={}
local e=0
local f=0
local h=c.darkGold_level_attr_index
local i=g.databaseManager.treasureDarkGoldUpReader
local j=c["dbItem"]["gold_cost"]
local k=c["dbItem"]["gold_cost_num"]
local l=c["dbItem"]["gold_cost_coin_num"]
local m
if b[1].type==5 then
m="_ma"
else
m="_yin"
end
for n=1,h do
local o=i:getRowById(n)["cost1"..m][1]
local p=i:getRowById(n).cost2[1]
if o and o[3]>0 then
d[o[2]]=(d[o[2]]or 0)+o[3]
end
if p and p[3]>0 then
d[p[2]]=(d[p[2]]or 0)+p[3]
end
e=e+i:getRowById(n).coin
end
local q=nil
if c.to_darkGold_tid then
q=c.to_darkGold_tid
else
q=c.dbItem.before_darkGold
end
local r={}
r[q]=1
local s=a:itemComposeTable(r,d,e)
return s,e,d,q,f
end
S[8154]=function(a,b)
local c=b[1]
local d={}
local e=0
local f=0
local h=c.purpleGold_level_attr_index
local i=g.databaseManager.treasurePurpleGoldUpReader
local j=c["dbItem"]["gold_cost"]
local k=c["dbItem"]["gold_cost_num"]
local l=c["dbItem"]["gold_cost_coin_num"]
local m
if b[1].type==5 then
m="_ma"
else
m="_yin"
end
for n=1,h do
local o=i:getRowById(n)["cost1"..m][1]
local p=i:getRowById(n).cost2[1]
if o and o[3]>0 then
d[o[2]]=(d[o[2]]or 0)+o[3]
end
if p and p[3]>0 then
d[p[2]]=(d[p[2]]or 0)+p[3]
end
e=e+i:getRowById(n).coin
end
local q=nil
if c.to_purpleGold_tid then
q=c.to_purpleGold_tid
else
q=c.dbItem.before_purpleGold
end
local r={}
r[q]=1
local s=a:itemComposeTable(r,d,e)
return s,e,d,q,f
end
S[8155]=function(a,b)
local c=g.mainData.jointSkillData:getJointSkillItem2(a.heroInfo.htid)
if c and c.isActivate and c.progress_rank then
local d,e=c:getAngryAtkUp()
local f=b.attribute_init
local h
for i,j in ipairs(f)do
if j[1]==e then h=j[2]break end
end
if not h then Logger.showFatal(string.format("未找到伤害类型%s",e))end
h=h+d
local k=b["desc"]
k=string.gsub(k,"%[data1%]",h/100+a:getHeroDressStoryValue(b)+a:getBrightBookValue(b))
local l=c:getPercentageUp()
local m=b["des_replace2"][1]
local n="local data2;%s;return data2"
if m then
n=string.format(n,m)
local o=loadstring(n)()
if l and l>0 then
o=o+l/100
end
k=string.gsub(k,"%[data2%]",o)
end
for p,q in ipairs(b["des_replace"])do
local r=a:getSkillValue(q,b["id"])
local s="%[data"..p.."%]"
k=string.gsub(k,s,r)
end
return k
else
return a:getSkillDes(b)
end
end
S[8156]=function(a)
a._proxy=nil
a._attack_info=nil
a._cur_fight_num=nil
a._lst_attack_is_end=nil
a._cur_round_num=nil
a._cur_my_team=nil
a._cur_enemy_team=nil
a._my_user_info=nil
a._enemy_user_info=nil
a._my_lst_num=nil
a._enemy_lst_num=nil
a._my_lst_id=nil
a._enemy_lst_id=nil
a._is_all_finished=nil
a._hero_armature=nil
a._kill_rank_items=nil
a:removeRes()
if a._effect_util then
a._effect_util:dispose()
end
a._effect_util=nil
a._my_team_sprite=a:removeSpriteArray(a._my_team_sprite)
a._enemy_team_sprite=a:removeSpriteArray(a._enemy_team_sprite)
if a._list_adapter_my then
a._list_adapter_my:dispose()
end
a._list_adapter_my=nil
if a._list_adapter_enemy then
a._list_adapter_enemy:dispose()
end
a._list_adapter_enemy=nil
if a._list_adapter_rank then
a._list_adapter_rank:dispose()
end
a._list_adapter_rank=nil
a._per_team_num=nil
a:removeNoter()
if a._bgSound then
AudioEngine.stopEffect(a._bgSound)
a._bgSound=nil
end
fightResManager:clearData()
fightResManager=nil
if a._progress_red_my then
a._progress_red_my:dispose()
end
a._progress_red_my=nil
if a._progress_red_enemy then
a._progress_red_enemy:dispose()
end
a._progress_red_enemy=nil
a:removeBgHero()
super.dispose(a)
end
S[8157]=function(a)local b=a.proxy.dress_info[a.current_id]if b>=g.mainData.userdata.reinforceMax_fashion then g.alertSuspend:showAlert(lang"hero_fashion_6")return end if a.copper>g.mainData.userdata.copper then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="res",data=g.priceTypeConst.COPPER})return end for c=1,2 do local d,e=a.item_use[c],a.item_num[c]if g.mainData.bagData:getNumByTempId(d)<e then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=d})return end end local f=function()local b=function()a:playLvUpEffect()end local c={}if a.item_num[1]>0 then table.insert(c,a.image_item1)end if a.item_num[2]>0 then table.insert(c,a.image_item2)end a:playEffect(b,c)local d=a:getUnlockGift()if d then g.moduleManager.open(g.panelNameConst.fashionUnlockGiftOkPanel,{id=a.current_id,gift_id=d})end end a.proxy:sendReinforce(a.current_id,a.copper,f)end
S[8158]=function(a,b,c,d,e)
if(b=="ok")then
if(ArmConst.isArm(d.type))then
local f=d["dbItem"]["darkGold_cost_coin"]
g.mainData.userdata:delCopper(f)
d:darkGoldLevelUp()
elseif(ArmConst.isAwake(d.type))then
local h=d.darkGold_level_attr_index+1
local i=g.databaseManager.awakeDarkGoldUpReader:getRowById(h).coin
g.mainData.userdata:delCopper(i)
d:darkGoldLevelUp()
elseif(ArmConst.isTreasure(d.type))then
local j=d.darkGold_level_attr_index+1
local k=g.databaseManager.treasureDarkGoldUpReader:getRowById(j).coin
g.mainData.userdata:delCopper(k)
d:darkGoldLevelUp()
elseif(ArmConst.isPet(d.type))then
local l=d["dbItem"]["darkGold_cost_coin"]
g.mainData.userdata:delCopper(l)
d:darkGoldLevelUp()
end
if(d:isDarkGoldMax())then
if d.formationPos then
local m=g.mainData.heroFormationData:updateArmUnionState(d.formationPos)
g.tipsManager:showAttributeChangeTips({["union"]=m,["gap"]=-50})
end
sendNotification(g.noteConst.ARM_TO_GOLD_OK,d)
d:initSuit()
end
if(e)then
e()
end
end
end
S[8159]=function(a)
a.titleLab=a.panel:getUIByName("Label_title")
a.numLab=a.panel:getUIByName("Label_num")
a.reduceBtn=a.panel:getUIByName("Button_reduce")
a.reduceBtn10=a.panel:getUIByName("Button_reduce10")
a.addBtn=a.panel:getUIByName("Button_add")
a.addBtn10=a.panel:getUIByName("Button_add10")
a.costLab=a.panel:getUIByName("Label_cost")
a.buyBtn=a.panel:getUIByName("Button_buy")
a.cancelBtn=a.panel:getUIByName("Button_cancel")
a.costPnl=a.panel:getUIByName("Panel_cost")
a.costLab=a.panel:getUIByName("Label_cost")
g.util.addLabelStroke(a.titleLab,ccc3(0x12,0x0b,0x06))
a.cancelBtn:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
a.buyBtn:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.pageNavigator=PageNavigator:new()
a.pageNavigator:regUI(a.reduceBtn,a.addBtn,nil,true,g.soundConst.SOUND_BAG_OPEN_GRID_BTN)
local b=function(b)
a:setBuyNum(b)
end
a.pageNavigator:addPageChangeCb(b)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[8160]=function(a,b)
local c=b[1]
local d={}
local e=0
local f=0
local h=c.colorGold_level_attr_index
local i=g.databaseManager.petColorGoldUpReader
local j=c.dbItem.colorGold_cost_item
local k=c.dbItem.colorGold_cost_num
local l=c.dbItem.colorGold_cost_item2
local m=c.dbItem.colorGold_cost_item2
local n,o=c:getColorGoldRankAndLevel()
for p=1,h do
d[j]=(d[j]or 0)+k[p]
end
for q=1,h do
d[l[q][1]]=(d[l[q][1]]or 0)+m[q][2]
end
d[0]=nil
e=c.dbItem.colorGold_cost_coin*h
local r=a:itemComposeTable({},a:petDecompose(d),e)
local s=nil
if c.to_colorGold_tid then
s=c.to_colorGold_tid
else
s=c.dbItem.before_colorGold or c.dbItem.id
end
local t={[s]=1}
local u=a:itemComposeTable({},a:petDecompose(d),e)
for v,w in pairs(t)do
table.insert(u,{g.priceTypeConst.ITEM,v,w})
end
return u
end
S[8161]=function(a,b)
local c=b[1]
local d={}
local e=0
local f=0
local h=c.trayGold_level_attr_index
local i=g.databaseManager.petTrayGoldUpReader
local j=c.dbItem.trayGold_cost_item
local k=c.dbItem.trayGold_cost_num
local l=c.dbItem.trayGold_cost_item2
local m=c.dbItem.trayGold_cost_item2
local n,o=c:getTrayGoldRankAndLevel()
for p=1,h do
d[j]=(d[j]or 0)+k[p]
end
for q=1,h do
d[l[q][1]]=(d[l[q][1]]or 0)+m[q][2]
end
d[0]=nil
e=c.dbItem.trayGold_cost_coin*h
local r=a:itemComposeTable({},a:petDecompose(d),e)
local s=nil
if c.to_trayGold_tid then
s=c.to_trayGold_tid
else
s=c.dbItem.before_trayGold or c.dbItem.id
end
local t={[s]=1}
local u=a:itemComposeTable({},a:petDecompose(d),e)
for v,w in pairs(t)do
table.insert(u,{g.priceTypeConst.ITEM,v,w})
end
return u
end
S[8162]=function(a,b)
a.rechargeNum=b[1]
a.rewardId=b[2]
a.dbData=g.databaseManager.actRechargeRewardPanel:getRowById(a.rewardId)
a.reward=a.dbData["reward"]
a.day=b.day
a.isGet=b["isGet"]
a.isReceive=b["isReceive"]
a.label_condition:setText(a.dbData["name"])
a.number=b["number"]
if a.number>-1 then
if a.rechargeNum<a.number then a.number=a.rechargeNum end
a.label_num:setText(string.format("(%s/%s)",a.number*10,a.rechargeNum*10))
else
a.label_num:setText("")
end
local c=a.label_condition:getSize()
a.label_num:setPosition(ccp(c.width+44,15))
a:closeItems()
for d=1,#a.reward do
local e=g.priceIconFactory:createIconByTable(a.reward[d],g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(e)
local f=20+(105*(d-1))
e:setPosition(ccp(f,15))
a.items[d]=e
end
a:setBtnState()
end
S[8163]=function(a,b,c)
if(b:isStarMax())then
return false
end
local d=b["star_level_index"]+1
local e=b["dbItem"]["star_cost"][1]
local f=b["dbItem"]["star_cost_num"][d]
local h=b["dbItem"]["star_cost_coin"][d]
local i=g.mainData.userdata.currentConfig["star_rank_level"]
local j=d%i[2]
if(j==0)then
local k=(d-j)/i[2]
local l=g.mainData.userdata.currentConfig["arm_star_user_lv_limit"][k]
if(g.mainData.userdata.level<l)then
if(c)then
g.alertSuspend:showAlert(string.format(lang("translate_1036"),k,l))
end
return false
end
end
if(h>g.mainData.userdata.copper)then
if(c)then
g.alertSuspend:showAlert(lang("armRed_1"))
end
return false
end
for m,n in ipairs(e)do
local o=g.itemFactory:getRecord(n)
if g.mainData.bagData:getNumByTempId(n)<f[m]then
if(c)then
g.alertSuspend:showAlert(string.format(lang("armRed_2"),o["name"]))
end
return false
end
end
return true
end
S[8164]=function(a)
local b
if a._is_have then
if a._type==1 then
b=g.iconTipTypeConst.IconType_3
elseif a._type==2 then
if g.itemFactory:getItemTypeByTid(a._data.id)==g.itemConsts.ITEM_TYPE_HEROFRAGMENT then
b=g.iconTipTypeConst.IconType_3
elseif g.itemFactory:getItemTypeByTid(a._data.id)==g.itemConsts.ITEM_TYPE_AWAKE or
g.itemFactory:getItemTypeByTid(a._data.id)==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT then
b=g.iconTipTypeConst.IconType_4
elseif g.itemFactory:getItemTypeByTid(a._data.id)==g.itemConsts.ITEM_TYPE_PET or
g.itemFactory:getItemTypeByTid(a._data.id)==g.itemConsts.ITEM_TYPE_PET_FRAGMENT then
b=g.iconTipTypeConst.IconType_3
elseif g.itemFactory:getItemTypeByTid(a._data.id)==g.itemConsts.GOD_ANIMAL or
g.itemFactory:getItemTypeByTid(a._data.id)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL_FRAGMENT then
b=g.iconTipTypeConst.IconType_3
elseif g.itemFactory:getItemTypeByTid(a._data.id)==g.itemConsts.ITEM_TYPE_BROCHURE or
g.itemFactory:getItemTypeByTid(a._data.id)==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then
b=g.iconTipTypeConst.IconType_7
end
end
a.tip_bg:loadTexture(TipIconPathMap[b])
a.tip_bg:setVisible(true)
else
a.tip_bg:setVisible(false)
end
end
S[8165]=function(a)
local b=a.arm["star_level"]+1
local c=a.arm["dbItem"]["star_cost"][b]
local d=a.arm["dbItem"]["star_cost_num"][b]
local e=a.arm["dbItem"]["star_cost_coin"][b]
for f,h in ipairs(c)do
local i=g.itemFactory:getRecord(h)
a["slot"..f]:addContent(h)
local j=a.proxy:getAwakeToRedMaterialNum(h,a.arm)
local k=d[f]
a[string.format("label_icon%s_name",f)]:setText(i["name"])
a[string.format("label_icon%s_num",f)]:setText(string.format("%s/%s",j,k))
local l=j<k
if(l)then
a[string.format("label_icon%s_num",f)]:setColor(ccc3(0xdc,0x37,0x37))
else
a[string.format("label_icon%s_num",f)]:setColor(ccc3(0xff,0xf8,0xd0))
end
end
a.label_cost_num:setText(e)
local m=g.mainData.userdata.copper<e
if(m)then
a.label_cost_num:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_cost_num:setColor(ccc3(0xff,0xf8,0xd0))
end
end
S[8166]=function(a,b)local c=135 local d=135 local e=5 local f=5 local g=0 local h=0 local i=0 a.items_fore={}for j,k in ipairs(b)do j=j-1 local l=j%f local m=math.floor(j/f)local n=OpenBoxItemCell:new()n:setData(k)a._itemContainer:addChild(n)local o=(c+e)*l local p=-m*(d+e)-d n:setPosition(ccp(o,p))table.insert(a.items_fore,n)if o>g then g=o end if p<h then h=p end end g=g+c i=math.abs(h)local q=a._itemContainerParent:getSize()local r=(q.width-g)*.5 local s=(q.height+i)*.5 a._itemContainer:setPosition(ccp(r-20,s))local t=CCDirector:sharedDirector():getRunningScene():convertToNodeSpace(ccp(561,367))local u=a._itemContainer:convertToNodeSpace(t)a:moveMotion(a.items_fore,ccp(u.x-80,u.y-10))end
S[8167]=function(a,b)
local c=135
local d=135
local e=5
local f=5
local g=0
local h=0
local i=0
a.items_fore={}
for j,k in ipairs(b)do
j=j-1
local l=j%f
local m=math.floor(j/f)
local n=OpenBoxItemCell:new()
n:setData(k)
a._itemContainer:addChild(n)
local o=(c+e)*l
local p=-m*(d+e)-d
n:setPosition(ccp(o,p))
table.insert(a.items_fore,n)
if o>g then g=o end
if p<h then h=p end
end
g=g+c
i=math.abs(h)
local q=a._itemContainerParent:getSize()
local r=(q.width-g)*0.5
local s=(q.height+i)*0.5
a._itemContainer:setPosition(ccp(r-20,s))
local t=CCDirector:sharedDirector():getRunningScene():convertToNodeSpace(ccp(561,367))
local u=a._itemContainer:convertToNodeSpace(t)
a:moveMotion(a.items_fore,ccp(u.x-80,u.y-10))
end
S[8168]=function(a,b)
local c=""
if b==g.superMapConst.CC_ERR_CODE.ErrGuildWarSelfInBattle then
c=lang("translate_3635")
elseif b==g.superMapConst.CC_ERR_CODE.ErrGuildWarTargetInBattle then
c=lang("translate_3636")
elseif b==g.superMapConst.CC_ERR_CODE.ErrGuildWarInProtectTime then
c=lang("translate_3637")
elseif b==g.superMapConst.CC_ERR_CODE.ErrGuildWarCanNotFindPath then
c=lang("translate_3638")
elseif b==g.superMapConst.CC_ERR_CODE.ErrGuildWarSameGuild then
c=lang("translate_3639")
elseif b==g.superMapConst.CC_ERR_CODE.ErrGuildWarCanPVP then
c=lang("translate_3640")
elseif b==g.superMapConst.CC_ERR_CODE.ErrGuildWarBuildHPLimit then
c=lang("translate_3641")
elseif b==g.superMapConst.CC_ERR_CODE.ErrGuildWarMarchSpeedUpCD then
c=lang("translate_3642")
elseif b==g.superMapConst.CC_ERR_CODE.ErrGuildWarMarchMinWalkLimit then
local d=g.databaseManager.clanContendReader:getRowById(1).minTime_walk
c=string.format(lang("translate_3643"),d)
elseif b==g.superMapConst.CC_ERR_CODE.ErrGuildWarTargetInMarch then
c=lang("translate_3644")
elseif b==g.superMapConst.CC_ERR_CODE.ErrGuildWarTargetGameOver then
c=lang("translate_3645")
elseif b==g.superMapConst.CC_ERR_CODE.ErrGuildWarSelfGameOver then
c=lang("translate_3646")
elseif b==g.superMapConst.CC_ERR_CODE.ErrGuildWarTargetChgPos then
c=lang("translate_3647")
else
c=lang("activity_actCode_3")
end
if b~=0 then
g.alertSuspend:showAlert(c)
end
end
S[8169]=function(a)local b=a._arm.progress_level local c=a._arm:getProgressMax()local d=b+1 a._cur_level=b a._limit_level=c local e=b.."/"..c a._lb_level:setText(e)if b>=c then a._lb_next_level:setColor(ccc3(255,0,0))a._lb_next_level:setText(lang"arm_limit_level")else local f=d.."/"..c a._lb_next_level:setText(f)end local h,i,j=a._arm:getProgressExp()a._lst_exp_info={}a._lst_exp_info[1]=h a._lst_exp_info[2]=i a._lst_exp_info[3]=j a._cur_exp=i a._max_exp=j local k=a._cur_exp.."/"..a._max_exp a._progress_bar:setPercent(a._cur_exp/a._max_exp*100)a._lb_exp:setText(k)local l,m=a._arm:getNextAdvancedGift()if l then a._img_gift:setVisible(true)local n=g.databaseManager.herogiftReader:getRowById(l)local o=string.format(lang"arm_gift_lock_upgrade",m)local p=string.format("【%s】%s (%s)",n.name,n.des,o)a._lb_arm_gift:setText(p)else a._img_gift:setVisible(false)end end
S[8170]=function(a)local b=a.proxy.dress_info[a.current_id]local c=b if b>=g.mainData.userdata.reinforceMax_fashion then g.alertSuspend:showAlert(lang"hero_fashion_6")return end if a.copper>g.mainData.userdata.copper then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="res",data=g.priceTypeConst.COPPER})return end for d=1,2 do local e,f=a.item_use[d],a.item_num[d]if g.mainData.bagData:getNumByTempId(e)<f then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=e})return end end local h=function(b)local d=function()a:playLvUpEffect(b)end local e={}if a.item_num[1]>0 then table.insert(e,a.image_item1)end if a.item_num[2]>0 then table.insert(e,a.image_item2)end a:playEffect(d,e)local f=a:getUnlockGift()if f then g.moduleManager.open(g.panelNameConst.fashionUnlockGiftOkPanel,{id=a.current_id,gift_id=f,last_level=c})end end a.proxy:sendReinforceAuto(a.current_id,h)end
S[8171]=function(a,b)
a._template=b
a._lb_cur_star=b:getUIByName("Label_starNow")
a._lb_total_star=b:getUIByName("Label_starTotal")
a._panel_star1=b:getUIByName("Panel_star1")
a._panel_star2=b:getUIByName("Panel_star2")
a._panel_star3=b:getUIByName("Panel_star3")
a._lb_star1=b:getUIByName("Label_star1")
a._lb_star2=b:getUIByName("Label_star2")
a._lb_star3=b:getUIByName("Label_star3")
a._btn_box1=b:getUIByName("Button_box1")
a._btn_box2=b:getUIByName("Button_box2")
a._btn_box3=b:getUIByName("Button_box3")
a._progress_star=ProgressBarWithUI:new(b:getUIByName("ProgressBar_bar"))
g.util.addLabelStroke(a._lb_cur_star)
g.util.addLabelStroke(a._lb_total_star)
g.util.addLabelStroke(a._lb_star1)
g.util.addLabelStroke(a._lb_star2)
g.util.addLabelStroke(a._lb_star3)
local function c(b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_DIANJIBAOXIANG)
end
if c~=TOUCH_EVENT_ENDED then return end
if b==a._btn_box1 then
a:getRewardHandler(1)
elseif b==a._btn_box2 then
a:getRewardHandler(2)
else
a:getRewardHandler(3)
end
end
a._btn_box1:addTouchEventListener(c)
a._btn_box2:addTouchEventListener(c)
a._btn_box3:addTouchEventListener(c)
end
S[8172]=function(a,b)local c=a.panel:getUIByName"Button_info"local d=a.panel:getUIByName"Button_lv"local e=a.panel:getUIByName"Button_star"local f=a.panel:getUIByName"Button_get"local g=a.panel:getUIByName"Label_info"local h=a.panel:getUIByName"Label_lv"local i=a.panel:getUIByName"Label_star"local j=a.panel:getUIByName"Label_get"g:setColor(ccc3(0xA1,0x1A,0x06))a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local k={c,d,e,f}a.btnList=k a.btnLabelList={g,h,i,j}local l={}l[c]=function()a:_tabBtnsHandler(1)end l[d]=function()a:_tabBtnsHandler(2)end l[e]=function()a:_tabBtnsHandler(3)end l[f]=function()a:_tabBtnsHandler(4)end a.tabButtons:setButtons(l)a.tabButtons:setDefaultSelect(k[b])a.tabButtons:setBtnList(k)a:setTabBtnListVisible()end
S[8173]=function(a,b)local c=a.panel:getUIByName"Button_label1"local d=a.panel:getUIByName"Button_label2"local e=a.panel:getUIByName"Button_label3"local f=a.panel:getUIByName"Button_label4"local g=a.panel:getUIByName"Button_label5"local h=a.panel:getUIByName"Button_label6"a.tabButtons=TabButtonList:new()a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))a.tabButtons:setAllDefaultSound()local i={c,d,e,f,g,h}a.btnList=i local j={}j[c]=function()a:_tabBtnsHandler(1)end j[d]=function()a:_tabBtnsHandler(2)end j[e]=function()a:_tabBtnsHandler(3)end j[f]=function()a:_tabBtnsHandler(4)end j[g]=function()a:_tabBtnsHandler(5)end j[h]=function()a:_tabBtnsHandler(6)end a.tabButtons:setButtons(j)a.tabButtons:setDefaultSelect(i[b])a._btn_wash:setVisible(b==3)a.tabButtons:setBtnList(i)a:setTabBtnListVisible()end
S[8174]=function(a,b,c)
super.setData(a,b,c)
a._index=c
a.lb_rank:setVisible(true)
a.lb_rank:setText(c)
local d=b.user_info
if a._headIcon then
a._headIcon:dispose()
end
a._headIcon=a:createHeadIcon(100,d.utid,nil,d.dress_id,d.avatar_id)
a.panel_headIcon:addChild(a._headIcon)
a._headIcon:setPosition(ccp(50,50))
a.lb_legionName:setText(string.format("[%s]",b.cross_guild_name))
a.lb_playerName:setText(string.format("s%d.%s",b.server_id%10000,d.uname))
a.lb_score:setText(g.util.dealNumToWanStr(b.personal_integral))
a.lb_fc:setText(g.util.dealNumToWanStr(d.fight_force))
if a._cellType=="Rob"then
a.lb_attack:setText(lang("ui_4666"))
elseif a._cellType=="Revenge"then
a.lb_attack:setText(lang("ui_4627"))
end
a.btn_attack:setVisible(b.is_attacked==0)
a.lb_attack:setVisible(b.is_attacked==0)
a.img_cantAttack:setVisible(b.is_attacked>0 and a._cellType=="Rob")
a.img_cantRevenge:setVisible(b.is_attacked>0 and a._cellType=="Revenge")
end
S[8175]=function(a)
a.panel=g.baseJsonUI:new("UI_Decompose_ConfirmPanel")
a.listview=a.panel:getUIByName("ListView_item")
a.lb_title=a.panel:getUIByName("Label_title")
a.lb_tips2=a.panel:getUIByName("Label_tips2")
a.lb_des=a.panel:getUIByName("Label_des")
a.panel_show=a.panel:getUIByName("Panel_show")
a.img_gold=a.panel:getUIByName("Image_gold")
a.lb_gold=a.panel:getUIByName("Label_goldNum")
a.bt_cancel=a.panel:getUIByName("Button_cancel")
a.bt_confirm=a.panel:getUIByName("Button_confirm")
a:addWidget(a.panel)
a.bt_cancel:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.bt_confirm:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a:setOutSideClose(true)
a.bt_confirm:setTitleText(lang("decompose_sure"))
a.bt_cancel:setTitleText(lang("decompose_cancel"))
a.lb_des:setText(lang("decompose_spend_tip"))
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a.listview:setDirection(1)
a._listViewAdapter:regUI(a.listview,DecomposeGainItemCell,130,0,4,110,20)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setPanelData()
end
S[8176]=function(a)
a:removeJiBanItems()
a._jiban_items={}
local b=a._chapterDto.dropItems
local c=#b
local d=a._jibanItemContainer:getSize()
local e=CCSize(60,60)
local f=0
a._have_jiban=false
local h={}
for i,j in pairs(b)do
if a:checkItemStatus(j)~=0 then
table.insert(h,j)
end
end
for k,l in pairs(h)do
local m={g.priceTypeConst.ITEM,l,0}
local n=g.priceIconFactory:createIconByTable(m,g.priceTypeConst.TYPE_2,
false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)
n:setPosition(ccp(f,0))
a._jibanItemContainer:addChild(n)
local o=a:checkItemStatus(l)
if o~=0 then
local p=ImageView:create()
p:loadTexture(string.format("gameImage/icon/shop/shop_tips%d.png",o))
p:setPosition(ccp(0,e.height))
n:addChild(p)
a._have_jiban=true
end
table.insert(a._jiban_items,n)
f=f+e.width+20
end
f=f-20
a._jibanItemContainer:setPositionX(-f/2)
a._jibanImg:setVisible(a._have_jiban)
end
S[8177]=function(a)
local b=a.arm["star_level_index"]+1
local c=a.arm["dbItem"]["star_cost"][1]
local d=a.arm["dbItem"]["star_cost_num"][b]
local e=a.arm["dbItem"]["star_cost_coin"][b]
for f,h in ipairs(c)do
local i=g.itemFactory:getRecord(h)
a["slot"..f]:addContent(h)
a[string.format("label_icon%s_name",f)]:setText(i["name"])
a[string.format("label_icon%s_num",f)]:setText(string.format("%s/%s",g.mainData.bagData:getNumByTempId(h),d[f]))
local j=g.mainData.bagData:getNumByTempId(h)<d[f]
if(j)then
a[string.format("label_icon%s_num",f)]:setColor(ccc3(0xdc,0x37,0x37))
else
a[string.format("label_icon%s_num",f)]:setColor(ccc3(0xff,0xf8,0xd0))
end
end
a.label_cost_num:setText(e)
local k=g.mainData.userdata.copper<e
if(k)then
a.label_cost_num:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_cost_num:setColor(ccc3(0xff,0xf8,0xd0))
end
end
S[8178]=function(a,b)
local c=0
local d={}
local e={}
for f,g in pairs(b)do
if g.progress_level>0 then
local h=g.progress_level
local i=g.dbItem.progress_item_cost
local j=g.dbItem.progress_item_cost_number
local k=g.dbItem.progress_copper_cost
for l=1,h do
for m,n in ipairs(i[l])do
if j[l][m]>0 then
if d[n]==nil then
d[n]=j[l][m]
else
d[n]=d[n]+j[l][m]
end
end
end
c=c+k[l]
end
end
for o,p in pairs(a:getBrochureExpReward(g.reinforce_exp))do
if p>0 then
if d[o]==nil then
d[o]=p
else
d[o]=d[o]+p
end
end
end
if d[g.templateId]==nil then
d[g.templateId]=1
else
d[g.templateId]=d[g.templateId]+1
end
if e[g.templateId]==nil then
e[g.templateId]=1
else
e[g.templateId]=e[g.templateId]+1
end
end
return c,d,e
end
S[8179]=function(a)
a.attr_protection_addall={}
if not a["protection_godanimal"]then
return
end
for b,c in pairs(a.protection_godanimal)do
local d=g.databaseManager.godAnimalProtectionReader:getRowById(b)
local e=d["attr_plus_pencent"]
local f=d["grow_star"]
local h=d["gold_add"]
local i=d["darkGold_add"]
local j=d["purpleGold_add"]
local k=d["colorGold_add"]
local l=d["trayGold_add"]
for m,n in pairs(e)do
local o=n[1]
local p=f[c["star_level"]]or 0
local q=n[2]+p
local r=c.attrGetMap[o]or 0
local s=r*q/10000
local t=a.attr_protection_addall[o]or 0
local u=a:getGoldAttrProtectionAddall(c,o)
local v=u*h/10000
local w=a:getDarkGoldAttrProtectionAddAll(c,o)
local x=w*i/10000
local y=a:getPurpleGoldAttrProtectionAddAll(c,o)
local z=y*j/10000
local A=a:getColorGoldAttrProtectionAddAll(c,o)
local B=A*k/10000
local C=a:getTrayGoldAttrProtectionAddAll(c,o)
local D=C*l/10000
a.attr_protection_addall[o]=t+s+v+x+z+B+D
end
end
end
S[8180]=function(a,b)
local c
if b.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_GOLD then
c=b.dbItem.before_gold
elseif b.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_RED then
c=b.dbItem.id
end
local d=b.godArm_gold_rank
local e=g.itemFactory:getRecord(c)
e.dbItem=e
e.godArm_red_rank=b.godArm_red_rank or 0
local f=e.dbItem.gem_cost_gold
local h=e.dbItem.gold_cost
local i=e.dbItem.gold_cost_num
local j=e.dbItem.gold_cost_coin_num
local k={}
local l=0
for m,n in pairs(b.godArm_va_gem)do
if(n["id"])then
if k[n["db_id"]]==nil then
k[n["db_id"]]=1
else
k[n["db_id"]]=k[n["db_id"]]+1
end
end
end
for o=1,d do
for p,q in ipairs(f[o])do
if k[q]==nil then
k[q]=1
else
k[q]=k[q]+1
end
end
if k[h]==nil then
k[h]=i[o]
else
k[h]=k[h]+i[o]
end
l=l+j[o]
end
return k,l,e
end
S[8181]=function(a,b)
local c
if b.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_RED then
c=b.dbItem.before_red or b.dbItem.id
elseif b.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_ORANGE then
c=b.dbItem.id
end
local d=b.godArm_red_rank
local e=g.itemFactory:getRecord(c)
e.dbItem=e
local f=e.dbItem.gem_cost_red
local h=e.dbItem.red_cost
local i=e.dbItem.red_cost_num
local j=e.dbItem.red_cost_coin_num
local k={}
local l=0
for m,n in pairs(b.godArm_va_gem or{})do
if(n["id"])then
if k[n["db_id"]]==nil then
k[n["db_id"]]=1
else
k[n["db_id"]]=k[n["db_id"]]+1
end
end
end
for o=1,d do
for p,q in ipairs(f[o])do
if k[q]==nil then
k[q]=1
else
k[q]=k[q]+1
end
end
if k[h]==nil then
k[h]=i[o]
else
k[h]=k[h]+i[o]
end
l=l+j[o]
end
return k,l,e
end
S[8182]=function(a)
a.panel=g.baseJsonUI:new("UI_Bag_petPanel")
a.listview=a.panel:getUIByName("ListView_show")
a.listview2=a.panel:getUIByName("ListView_show1")
a.btnPet=a.panel:getUIByName("Button_pet")
a.btnPetFragment=a.panel:getUIByName("Button_petFragment")
a.panel_openGrid=a.panel:getUIByName("Panel_openGrid")
a.lb_limit=a.panel:getUIByName("Label_limit")
a.lb_limit_has=a.panel:getUIByName("Label_limitNum1")
a.lb_limit_max=a.panel:getUIByName("Label_limitNum2")
a.bt_refinery=a.panel:getUIByName("Button_refinery")
a.bt_sell=a.panel:getUIByName("Button_sell")
a.bt_add=a.panel:getUIByName("Button_addLimit")
g.util.addLabelStroke(a.lb_limit,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_limit_has,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_limit_max,ccc3(0,0,0))
a.bt_refinery:enableTitleStroke(ccc3(0x5c,0x33,0x22),1,true)
a:addWidget(a.panel)
a:setBlackBg()
a.bt_refinery:setTitleOffsetPosition(ccp(20,0))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:panelReady()
end
S[8183]=function(a)
local b={}
a.npcData={}
for c,d in ipairs(a.copyData["arrHero"])do
local e=HeroIconInfo:new()
e:init(d)
if not e.isProtagonist then
table.insert(b,d)
end
end
for f=1,5 do
local h=a.panel:getUIByName("Image_hero"..f)
local i=a.panel:getUIByName("Label_heroName"..f)
local j=a.panel:getUIByName("Image_zhenwang"..f)
if(b[f])then
local k=HeroIconInfo:new()
k:init(b[f])
local l=BaseHeroIcon:new()
l:setHeroInfo(k,80)
h:addChild(l)
l:refreshPlayerTitle()
local m=b[f].evolve_level>1 and"+"..b[f].evolve_level or""
i:setText(l.record.name..m)
i:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(g.priceTypeConst.HERO,b[f].htid))))
a.npcData[f]={heroIconInfo=b[f],heroIcon=l,heroName=i,image_zhenwang=j}
else
h:setVisible(false)
i:setVisible(false)
j:setVisible(false)
end
end
a:updateNpcState()
end
S[8184]=function(a,b,c)
a.index=c
a.recharge=b["recharge"]
a.reward=b["reward"]
a.Label_des1:setText(b["des"])
a.discount=b["discount"]
a.ware_buy_type=b["ware_buy_type"]
a.fn=b["fn"]
local d=a.proxy:getRechargeNumGold()
if a.proxy:getRechargeNumGold()>a.recharge then
d=a.recharge
end
a.Label_schedule:setText(string.format("%s/%s",d*10,a.recharge*10))
a:closeItems()
if a.ware_buy_type==2 then
a._listViewAdapter:regUI(a.ListView_reward,ActivityItemCell,125,5,1,105,0)
else
a._listViewAdapter:regUI(a.ListView_reward,ActivityItemCell,100,5,1,105,0)
end
local e={}
for f=1,#a.reward do
e[f]={reward=a.reward[f],max=#a.reward,type=a.ware_buy_type,isShowName=true}
end
a._listViewAdapter:resetData(e)
a:setBtnState()
a.lb_discount:setText(string.format(lang("activity_actVIP_3"),a.discount))
local g=a.discount>0
a.img_discount:setVisible(g)
a.lb_discount:setVisible(g)
end
S[8185]=function(a,b,c)if type(b)~="table"then return end if not next(b)then if c then c()end return end local d=g.databaseManager.randArmyConfigReader:getRowById(1).win_point local e=g.databaseManager.randArmyConfigReader:getRowById(1).battle_cd local f=g.mainData.mapManData.manInfoSimpleMap local h={}local i={}for j,k in pairs(b)do for l,m in pairs(k)do local n=j.."&"..l local o=f[n]if o then local p=g.databaseManager.randArmyRewardReader:getRowById(o.rewardId).reward if m.battle_result==1 then table.insert(a.sweep_man_keys,o.key)a:clearManMapByKey(o.key)g.mainData.mapManData:addScore(d)g.rewardManager:addRewardsByFixTb(p,false)for q,r in ipairs(p)do table.insert(i,r)end h.point=(h.point or 0)+d h.win=(h.win or 0)+1 else h.lose=(h.lose or 0)+1 a:insertCDTimer(o.key,e)end end end end h.rewards=g.util:mergeRewards(i)if c then c(h)end end
S[8186]=function(a)
a.changeData={}
local b=false
local c=a.dataInfo
for d=1,a.data["exchange_num"]do
local e=a.data["exchange_reward_"..d]
local f=a.data["exchange_price_"..d]
local h=a.data["exchange_times_"..d]
local i=a.data["exchange_reward_type"..d]
local j={}
j.rewardInfo=e
j.limit=h
j.exchangeType=i
j.id=tostring(d)
j.price=f
j.title=a.data["exchange_title"]
j.type="exchange"
local k=false
if(f[1][1]==4)then
k=g.mainData.bagData:getNumByTempId(f[1][2])>=f[1][3]
else
k=g.spendManager:checkIsEnoughByInfo(f[1][1],f[1][3],false)
end
local l=false
if(h==-1)then
l=true
else
l=(h-(c.va_exchange[j.id]or 0))>0
end
b=b or(k and l)
table.insert(a.changeData,j)
end
table.insert(a.dataArray,a.changeData)
sendNotification("show_festival_redPoint",{index=4,isShowRedPoint=b})
return b
end
S[8187]=function(a)a.panel=g.baseJsonUI:new"UI_greatSeal_levelUp"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_level=a.panel:getUIByName"Label_level"a.label_exp=a.panel:getUIByName"Label_exp"g.util.addLabelStroke(a.label_exp,ccc3(0x65,0x29,0x06))a.bar=a.panel:getUIByName"ProgressBar_7"a.panel_attrs=a.panel:getUIByName"Panel_attrs"a.imgBarEdge=a.panel:getUIByName"Image_lv_arrow"a.panel:getUIByName"Button_levelUpFive":enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.panel:getUIByName"Button_levelUp":enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.panel:getUIByName"Button_levelUpFive":setTitleOffsetPosition(ccp(0,2))a.panel:getUIByName"Button_levelUp":setTitleOffsetPosition(ccp(0,2))a.progressBarAdapter=ProgressBarAdapter:new()a.progressBarAdapter:regUI{label_level=a.label_level,bar=a.bar,label_per=a.label_exp}local b=function(b)local c,d,e=a.item:getReinforceExp()a.imgBarEdge:setPositionX(d/e*254+2)if b and a.item:isReinforceLimit()then a.label_exp:setText(lang"ui_4147")end end a.progressBarAdapter.callback=b end
S[8188]=function(a)
local function b(b,c)
if c==TOUCH_EVENT_ENDED then
local d=a._id
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=d})
end
end
a._container=Layout:create()
a:addChild(a._container)
a._container:setPositionY(10)
a._icon=Layout:create()
a._icon:setSize(CCSize(80,80))
a._icon:setTouchEnabled(true)
a._icon:addTouchEventListener(b)
a._container:addChild(a._icon)
a._nameLbl=Label:create()
a._nameLbl:setFontSize(20)
a._nameLbl:setAnchorPoint(ccp(0,0.5))
a._container:addChild(a._nameLbl)
a._numLbl=Label:create()
a._numLbl:setFontSize(20)
a._numLbl:setAnchorPoint(ccp(0,0.5))
a._container:addChild(a._numLbl)
a._numLbl:setPositionY(25)
a._needNumLbl=Label:create()
a._needNumLbl:setFontSize(20)
a._needNumLbl:setAnchorPoint(ccp(0,0.5))
a._container:addChild(a._needNumLbl)
a._needNumLbl:setColor(ccc3(0xce,0xba,0xad))
a._needNumLbl:setPositionY(25)
end
S[8189]=function(a)
local b={}
b["Button_arrangement"]=function(...)a:_openFormation()end
b["Button_mail"]=function(...)
if g.mainData.userdata.chat_barrage_close then
g.alertManager:showConfirmAlert(lang("friend_20"),lang("translate_2217"),lang("friend_18"),nil)
return
end
if g.mainData.userdata.vip>=a.proxy.chatMailVIP or g.mainData.userdata.level>=a.proxy.chatMailLV then
g.moduleManager.open(g.panelNameConst.mailSendPanel,{name=a.friendData["uname"],uid=a.friendData["uid"],quality=a.friendData["quality"]})
else
g.tipsManager:showAlertSuspend(a.proxy.chatMailTips)
end
end
b["Button_chat"]=function(...)
g.moduleManager.open(g.panelNameConst.chatPanel,{channel=g.chatConst.CHAT_TAB_PRIVATE,toName=a.friendData.uname,quality=a.friendData.quality})a:close()
end
b["Button_delete"]=function(...)a:breakOff()end
b["Button_blacklist"]=function(...)a:addBlackList()end
b["Button_pk"]=function(...)a:friendAtk()end
b["Button_add"]=function(...)a:breakOff()end
b["Button_collection"]=function(...)a:collection()end
return b
end
S[8190]=function(a,b,c)
local d=a.color_graphs[b].vexs
local e=#d
local f=c
local g=#c
for h,i in ipairs(c)do
a.color_graphs[b].vexnum=a.color_graphs[b].vexnum+1
table.insert(a.color_graphs[b].vexs,i)
end
local j=d
local k=g+e
local l=a.color_graphs[b].arcs
for m=1,g+e do
if m<=e then
local n=l[m]
for o=1,g do
local p=nil
if l[e+o]and l[e+o][m]then
p=l[e+o][m].info.path
end
local q=a:createArc(j[m],f[o],b,p)
table.insert(n,q)
end
else
local r={}
for s=1,g+e do
local t=nil
if l[s]and l[s][m]then
t=l[s][m].info.path
end
local u=a:createArc(j[m],j[s],b,t)
table.insert(r,u)
end
table.insert(l,r)
end
end
end
S[8191]=function(a,b)
local c=a.panel:getSize()
a.data=b
a.panel:getUIByName("Label_layer_before"):setText(string.format(lang("translate_1776"),b["rank"]-1))
a.panel:getUIByName("Label_layer_after"):setText(string.format(lang("translate_1776"),b["rank"]))
local d,e=BrochureDarkGoldUtil:getAttr(b.arm,b["rank"]-1,0)
local f=BrochureDarkGoldUtil:getAttr(b.arm,b["rank"],0)
for h=1,5 do
local i=f[h]
local j=a.panel:getUIByName("Image_jiantou"..h+2)
local k=a.panel:getUIByName("Label_attr_name"..h)
local l=a.panel:getUIByName("Label_attr_before"..h)
local m=a.panel:getUIByName("Label_attr_after"..h)
if i then
local n=i[1]
local o=i[2]
local p
if n==9999999 then
p=lang("translate_2327")
else
p=g.databaseManager.affixReader:getName(n)
end
k:setText(p)
l:setText(e[n]or 0)
m:setText(o)
j:setVisible(true)
else
k:setText("")
l:setText("")
m:setText("")
j:setVisible(false)
end
end
end
S[8192]=function(a)regNotification(g.noteConst.HERO_ADD_ARMING_OK,a.onAddArming,a)regNotification(g.noteConst.HERO_REMOVE_ARMING_OK,a.onRemoveArming,a)regNotification(g.noteConst.HERO_TRANSFER_ARMING_OK,a.onTransferArming,a)regNotification(g.noteConst.ARM_REINFORCE_OK,a.update,a)regNotification(g.noteConst.NOTE_RUNE_ARM_CHANGE,a.onRuneChangeOk,a)regNotification(g.noteConst.ARM_ADVANCE_OK,a.update,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)regNotification(g.noteConst.FORMATION_HERO_ON_OK,a.onHeroOnOK,a)regNotification(g.noteConst.AWAKE_ARM_ADVANCE_OK,a.update,a)regNotification(g.noteConst.PET_PROGRESS_OK,a.update,a)regNotification(g.noteConst.PET_REINFORCE_OK,a.update,a)regNotification(g.noteConst.ARM_TO_RED_OK,a.onArmToRedOk,a)regNotification(g.noteConst.ARM_UPGRADE_STAR_OK,a.update,a)regNotification(g.noteConst.GODARM_ATTR_UPDATE,a.update,a)regNotification(g.noteConst.ARM_EVOLVE_OK,a.onArmEvolveOk,a)regNotification(g.noteConst.PET_BREAK_OK,a.onPetBreakOk,a)regNotification(g.noteConst.ARM_TO_GOLD_OK,a.onArmToGoldOk,a)regNotification(g.noteConst.GODARM_TO_RED,a.onGodArmToRedOk,a)regNotification(g.noteConst.GODARM_TO_GOLD,a.onGodArmToGoldOk,a)regNotification(g.noteConst.GODARM_TO_DARK_GOLD,a.onGodArmToDarkGoldOk,a)end
S[8193]=function(a,b,c)
super.setData(a,b,c)
a._index=b
a.data=a._dataClass._robReportData[a._index]
if a.data.type==nil then return end
if a.data.type==ROB_SUC or a.data.type==DEF_SUC then
a.data.result=true
else
a.data.result=false
end
local d=a._dataClass:getCartConfigDataById(a.data.cart_tid)
local e="gameImage/icon/"..d.icon_image..".png"
a.img_cart:loadTexture(e)
local f=g.timeUtil:getDateByTime(a.data.rob_time)
for h,i in pairs(f)do
if type(i)=="number"and i<10 then
f[h]=tostring("0"..i)
else
f[h]=tostring(i)
end
end
a.lb_robTime:setText(string.format("%s.%s.%s %s:%s:%s",
f.year,f.month,f.day,
f.hour,f.min,f.sec
))
a.lb_result:setText(RESULT_STR[a.data.type])
if a.data.result then
a.lb_result:setColor(ccc3(50,205,50))
else
a.lb_result:setColor(ccc3(0xd3,0x37,0x37))
end
a:initRobInfo()
a.btn_revenge:setVisible(a.data.type==DEF_FAIL)
end
S[8194]=function(a)
local b=false
local c=a._dbData.soul_quality_affix
local d=c[#c]
local e=a._washData
local f={}
for h,i in ipairs(e)do
if b then
break
end
if i.isOpen then
for j=#c,1,-1 do
local k=c[j]
if b then
break
end
local l=i.att_quality or 0
if a._qualityLock==k then
if not f[k]then
local m=0
for n,o in pairs(e)do
if o.isOpen and o.att_quality and o.att_quality>=k then
m=m+1
end
end
f[k]=m
end
local p=f[k]
a._curQualityHasNum=p
end
if l<k and not b then
if not f[k]then
local q=0
for r,s in pairs(e)do
if s.isOpen and s.att_quality and s.att_quality>=k then
q=q+1
end
end
f[k]=q
end
local t=f[k]
local u=a._dbData["soul_quality_cost"..k][t+1]
local v=g.mainData.bagData:getNumByTempId(u[3])
if v>=u[4]then
b=true
a._attrLock=h
a._qualityLock=k
a._curQualityHasNum=t
break
end
end
end
end
end
end
S[8195]=function(a,b,c)
local d=#b["dbItem"]["star_cost"]
if(b["star_level"]>=d)then
return false
end
local e=b["star_level"]+1
local f=b["dbItem"]["star_cost"][e]
local h=b["dbItem"]["star_cost_num"][e]
local i=b["dbItem"]["star_cost_coin"][e]
if(i>g.mainData.userdata.copper)then
if(c)then
g.alertSuspend:showAlert(lang("armRed_1"))
end
return false
end
for j,k in ipairs(f)do
if j==2 then
local l=g.itemFactory:getRecord(k)
if a:getAwakeToRedMaterialNum(k)<h[j]then
if(c)then
g.alertSuspend:showAlert(string.format(lang("armRed_2"),l["name"]))
end
return false
end
end
end
local m=false
if(f[1]>0)then
local n=f[1]
local o=g.itemFactory:getRecord(n)
local p,q=a:getAwakeToRedMaterialNum(n,b)
if p>=h[1]then
if q<h[1]then
m=true
end
return true
else
if(c)then
g.alertSuspend:showAlert(string.format(lang("armRed_2"),o["name"]))
end
return false
end
end
return true
end
S[8196]=function(a)a.panel=g.baseJsonUI:new"UI_greatSeal_train_main"a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_name=a.panel:getUIByName"Label_name"a.panel_greatSeal=a.panel:getUIByName"Panel_lh"a.image_level_redpoint=a.panel:getUIByName"Image_level_redpoint"a.image_jinjie_redpoint=a.panel:getUIByName"Image_jinjie_redpoint"a.image_red=a.panel:getUIByName"Button_awake"a.image_list_redpoint=a.panel:getUIByName"Image_list_red"a.bt_left=a.panel:getUIByName"Button_left"a.bt_right=a.panel:getUIByName"Button_right"a.panel_compose=a.panel:getUIByName"Panel_progress"a.panel_strength=a.panel:getUIByName"Panel_peiyang"a.lb_bar=a.panel:getUIByName"Label_fragmentNum"a.bar=a.panel:getUIByName"ProgressBar_fragment"a.lb_fragment=a.panel:getUIByName"Label_allNum"a.lb_suiPian=a.panel:getUIByName"Label_suipian"g.util.addLabelStroke(a.lb_suiPian,ccc3(0x7a,0x48,0x00))g.util.addLabelStroke(a.lb_bar,ccc3(0,0,0))a.lb_equipDes=a.panel:getUIByName"Label_equipDes"a.listViewShow=a.panel:getUIByName"ListView_list_show"a.quickUI=a.panel:getUIByName"Panel_list"a.quickUI:setVisible(false)a._effect_util=ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel)a:initQuickUI()end
S[8197]=function(a)
local b=g.mainData.collectionData:getMainBoxList(a._curIndex)
local c=g.mainData.collectionData:getAllScore(a._curIndex or 1)
local d=g.mainData.collectionData:getInfo().scoreRewardStatus["page_"..a._curIndex]
for e,f in ipairs(b)do
local h=e>=4 and 4 or e
if c<f.score_limit then
a["box"..e]:loadTextureNormal(string.format("%sbox/public_collection_box_%s_close.png",g.resPathConst.PublicSource,h))
a["box"..e]:setTouchEnabled(true)
g.util:shader(a["box"..e],1,true)
a["box"..e].detail=true
else
if d[tostring(f.index)]then
a["box"..e]:loadTextureNormal(string.format("%sbox/public_collection_box_%s_open.png",g.resPathConst.PublicSource,h))
a["box"..e]:setTouchEnabled(true)
g.util:shader(a["box"..e],0,true)
a["box"..e].detail=true
else
a["box"..e]:loadTextureNormal(string.format("%sbox/public_collection_box_%s_full.png",g.resPathConst.PublicSource,h))
a["box"..e]:setTouchEnabled(true)
g.util:shader(a["box"..e],0,true)
a["box"..e].detail=false
end
end
end
end
S[8198]=function(a,b,c,d,e)
local f=b["dbItem"]
local h={}
local i=b["type"]
local j,k
if e==1 then
j=g.mainData.userdata.currentConfig["brochure_red_number"]
k=f["red_attr"]
else
j=g.mainData.userdata.currentConfig["brochure_gold_number"]
k=f["gold_attr"]
end
local l=c*(j[2])+d
local m=g.databaseManager.brochureGoldUpReader
for n=1,l do
local o=k[n]
local p=m:getRowById(o)
local q=p["attr"]or{}
for r,s in pairs(q)do
a:_addValue(s[1],s[2],h)
end
local t=p["attrs_all"]or{}
for u,v in pairs(t)do
a:_addValue(v[1],v[2],h)
end
end
local w={}
for x,y in pairs(h)do
h[x]=math.floor(y)
local z={}
z[1]=x
z[2]=math.floor(y)
table.insert(w,z)
end
local A=function(a,b)
return a[1]<=b[1]
end
table.sort(w,A)
return w,h
end
S[8199]=function(a)a.panel=g.baseJsonUI:new"UI_Bag_heroPanel"a.listview=a.panel:getUIByName"ListView_show"a.listview2=a.panel:getUIByName"ListView_show2"a.btnSoul=a.panel:getUIByName"Button_hero"a.btnSoulFragment=a.panel:getUIByName"Button_heroFragment"a.panel_openGrid=a.panel:getUIByName"Panel_openGrid"a.lb_limit_has=a.panel:getUIByName"Label_limitNum1"a.lb_limit_max=a.panel:getUIByName"Label_limitNum2"a.bt_refinery=a.panel:getUIByName"Button_refinery"a.bt_back=a.panel:getUIByName"Button_back"a.lb_limit=a.panel:getUIByName"Label_limit"a.bt_cell=a.panel:getUIByName"Button_sell"a.bt_add=a.panel:getUIByName"Button_addLimit"a.bt_sweep=a.panel:getUIByName"Button_sweep"a:addWidget(a.panel)a.bt_refinery:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)g.util.addLabelStroke(a.lb_limit,ccc3(0,0,0))g.util.addLabelStroke(a.lb_limit_has,ccc3(0,0,0))g.util.addLabelStroke(a.lb_limit_max,ccc3(0,0,0))a:setBlackBg()a.bt_refinery:setTitleOffsetPosition(ccp(20,0))a.panel:addEvent(a:createTabEvent())a.panel:addTouchBeginSoundMap(a:createTabSound())a:panelReady()g.stat.sendStat(g.pointConst.POINT_BAG_HERO)end
S[8200]=function(a)
local b=a.arm["star_level"]+1
local c=a.arm["dbItem"]["star_cost"][b]
local d=a.arm["dbItem"]["star_cost_num"][b]
local e=a.arm["dbItem"]["star_cost_coin"][b]
c={c}
d={d}
for f,h in ipairs(c)do
local i=g.itemFactory:getRecord(h)
a["slot"..f]:addContent(h)
a[string.format("label_icon%s_name",f)]:setText(i["name"])
a[string.format("label_icon%s_num",f)]:setText(string.format("%s/%s",g.mainData.bagData:getNumByTempId(h),d[f]))
local j=g.mainData.bagData:getNumByTempId(h)<d[f]
if(j)then
a[string.format("label_icon%s_num",f)]:setColor(ccc3(0xdc,0x37,0x37))
else
a[string.format("label_icon%s_num",f)]:setColor(ccc3(0xff,0xf8,0xd0))
end
end
a.label_cost_num:setText(e)
local k=g.mainData.userdata.copper<e
if(k)then
a.label_cost_num:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_cost_num:setColor(ccc3(0xff,0xf8,0xd0))
end
end
S[8201]=function(a)
a.panel=g.baseJsonUI:new("UI_arm_colorgold_gift_skill")
a:addWidget(a.panel)
a.labelName=a.panel:getUIByName("Label_skillname")
a.labelTips=a.panel:getUIByName("Label_tips")
a.labelLevel=a.panel:getUIByName("Label_skill")
a.listView=a.panel:getUIByName("ListView_des")
a.imageIcon=a.panel:getUIByName("Image_skillicon")
a.labelCost=a.panel:getUIByName("Label_cost")
a.labelLimit=a.panel:getUIByName("Label_active_limit")
a.labelLimitNum=a.panel:getUIByName("Label_limitnum")
a.labelLimit1=a.panel:getUIByName("Label_active_limit_one")
a.labelLimit1Num=a.panel:getUIByName("Label_limitnum_one")
g.util.addLabelStroke(a.labelName,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelTips,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelLevel,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelCost,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelLimit,ccc3(0x9e,0x29,0x1b))
g.util.addLabelStroke(a.labelLimit1,ccc3(0x9e,0x29,0x1b))
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:updateUI(true)
end
S[8202]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_reward")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0x65,0x46,0x16),nil,ccc3(0xff,0xff,0xff),nil)
local b={}
b[a.Button_week]=function()a:tabsHandler(WEEK_REWARD_TYPE)end
b[a.Button_month]=function()a:tabsHandler(MONTH_REWARD_TYPE)end
b[a.Button_week_geren]=function()a:tabsHandler(WEEK_GEREN_REWARD_TYPE)end
b[a.Button_month_geren]=function()a:tabsHandler(MONTH_GEREN_REWARD_TYPE)end
local c={}
c[a.Button_week]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a.Button_month]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a.Button_week_geren]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a.Button_month_geren]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
a.tabButtons:setTouchBeginSoundMap(c)
a.Button_week:setTitleOffsetPosition(ccp(0,-10))
a.Button_month:setTitleOffsetPosition(ccp(0,-10))
a.Button_week_geren:setTitleOffsetPosition(ccp(0,-10))
a.Button_month_geren:setTitleOffsetPosition(ccp(0,-10))
a:initList()
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.Button_week)
a:tabsHandler(WEEK_REWARD_TYPE)
end
S[8203]=function(a)
if a.spine_name then
a.sprite=g.spineSpriteManager:getEffectSprite(a.spine_name,a.spine_name,a.spine_offset[3])
a.Image_bg2:addChild(a.sprite,a.order[1])
a.sprite:setPosition(ccp(a.spine_offset[1],a.spine_offset[2]))
a.sprite:playAnimation("NORMAL",true)
end
a.btn=createLayer()
a.btn:setSize(CCSize(88,88))
a.btn:setBackGroundColorType(LAYOUT_COLOR_SOLID)
a.btn:setBackGroundColor(ccc3(9,9,9))
a.btn:setTouchEnabled(false)
a.btn:setBackGroundColorOpacity(0)
a.btn:setAnchorPoint(ccp(0,0))
a.btn:setPosition(ccp(a.effect_offset[1],a.effect_offset[2]))
a.Image_bg2:addChild(a.btn,a.order[2])
a.btn:setScale(a.effect_offset[3]or 1)
if not a.effect_name then return end
local b={}
b.type=g.modelConst.MT_NORMALEFFECT
b.motion_id=a.effect_name
b.path="common/"
a.effectBtn=g.actionDisplayManager:getActionSprite(b)
a.effectBtn:setAnchorPoint(ccp(0,0))
a.btn:addNode(a.effectBtn)
a.effectBtn:play()
end
S[8204]=function(a)
if(a.heroInfo:isAwakeMax())then
a.panel_levelup:setVisible(false)
a.image_levelup_bg:setVisible(false)
return
end
a.image_rank_ball:loadTexture(string.format("jsonUI/publicSource/button/public_button_awake_ball%s.png",a.heroInfo["awake_rank"]+1))
g.util:shader(a.image_rank_ball,1,true)
for b=1,4 do
a["image_level_staron"..b]:setVisible(a.heroInfo["awake_level"]>=b)
a["label_star_"..b]:setVisible(a.heroInfo["awake_level"]==b-1)
a["tishidianliang"..b]:setVisible(a.heroInfo["awake_level"]==b-1)
local c=a.heroInfo["awake_rank"]*4+b
local d=a.heroInfo["record"]["awake_level_up"][c]
local e,f=d[1],d[2]
a["label_star_"..b]:setText(string.format("%s+%s",g.databaseManager.affixReader:getName(e),f))
end
if(a.heroInfo["awake_level"]==4)then
local h,i=a.heroInfo:getNextAwakeGift()
a.label_star_5:setVisible(true)
if(h)then
local j=g.databaseManager.herogiftReader:getRowById(h)
a.label_star_5:setText(string.format(lang("translate_985"),j["name"]))
end
else
a.label_star_5:setVisible(false)
end
end
S[8205]=function(a)
a._layout=g.baseJsonUI:new("UI_cuplicateBoxReward")
a:addWidget(a._layout)
a._listViewWithBaseCellAdapter=ListViewWithBaseCellAdapter:new()
a._listViewWithBaseCellAdapter:regUI(a._layout:getUIByName("ListView_item"),DropItemCell,100,27)
a._titleLbl=a._layout:getUIByName("Label_title")
a._titleLbl:setText(lang("shen_59"))
g.util.addLabelStroke(a._titleLbl,ccc3(0x2d,0x1a,0x08))
a._rewardBtn=a._layout:getUIByName("Button_confirm")
local b=ImageView:create()
b:setAnchorPoint(ccp(0,0))
b:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_star"))
b:setPosition(ccp((34-b:getContentSize().width)/2,(34-b:getContentSize().height)/2))
local c=a._layout:getUIByName("Panel_icon")
c:addChild(b)
a._starNumLbl=a._layout:getUIByName("Label_num")
a._layout:addEvent(a:_createEvents())
a._layout:addTouchBeginSoundMap(a:_createTabSound())
c=a._layout:getUIByName("Panel_strongh")
c:setVisible(true)
c=a._layout:getUIByName("Panel_strongh2")
c:setVisible(false)
a._tipsLbl=a._layout:getUIByName("Label_strongh")
a._getRewardBtn=a._layout:getUIByName("Button_confirm")
end
S[8206]=function(a)
a._layout=g.baseJsonUI:new("UI_cuplicateBoxReward")
a:addWidget(a._layout)
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(a._layout:getUIByName("ListView_item"),DropItemCell,100,27)
a._titleLbl=a._layout:getUIByName("Label_title")
a._titleLbl:setText(lang("shen_59"))
g.util.addLabelStroke(a._titleLbl,ccc3(0x2d,0x1a,0x08))
a._rewardBtn=a._layout:getUIByName("Button_confirm")
local b=ImageView:create()
b:setAnchorPoint(ccp(0,0))
b:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_star"))
b:setPosition(ccp((34-b:getContentSize().width)/2,(34-b:getContentSize().height)/2))
local c=a._layout:getUIByName("Panel_icon")
c:addChild(b)
a._starNumLbl=a._layout:getUIByName("Label_num")
a._layout:addEvent(a:createEvents())
a._layout:addTouchBeginSoundMap(a:createTabSound())
c=a._layout:getUIByName("Panel_strongh")
c:setVisible(true)
c=a._layout:getUIByName("Panel_strongh2")
c:setVisible(false)
a._tipsLbl=a._layout:getUIByName("Label_strongh")
a._getRewardBtn=a._layout:getUIByName("Button_confirm")
end
S[8207]=function(a)
a.panel=g.baseJsonUI:new("UI_royalCity_playerInfo")
a:addWidget(a.panel)
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_level=a.panel:getUIByName("Label_level")
a.lb_power=a.panel:getUIByName("Label_zhanDouLi")
a.lb_team=a.panel:getUIByName("Label_gongHui")
a.Image_icon=a.panel:getUIByName("Image_icon")
a.btn_invite=a.panel:getUIByName("Button_invite")
a.btn_invite:setTitleText(lang("ui_304"))
a.btn_arrangement=a.panel:getUIByName("Button_arrangement")
a.btn_chat=a.panel:getUIByName("Button_chat")
a.pl_num=a.panel:getUIByName("Panel_num")
a.btn_invite:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.btn_arrangement:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.btn_chat:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
g.util.addLabelStroke(a.panel:getUIByName("Label_title"),ccc3(0x2d,0x1a,0x08))
a.vipNumber=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE,-3)
a.pl_num:addChild(a.vipNumber)
a.vipNumber:setPosition(ccp(1,0))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[8208]=function(a,b)
local c=b or 1
if a["priceType2"]and a["priceType2"]==g.priceTypeConst.ITEM then
local d=0
if g.itemFactory:getItemTypeByTid(a["price2Id"])==g.itemConsts.ITEM_TYPE_ARM then
d=g.mainData.bagData:getArmNumByTempId(a["price2Id"])
elseif g.itemFactory:getItemTypeByTid(a["price2Id"])==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then
d=g.mainData.bagData:getGodAnimalNumByTempId(a["price2Id"])
else
d=g.mainData.bagData:getNumByTempId(a["price2Id"])
end
if d<c*a["price2"]then
return false
end
elseif a["priceType2"]and a["priceType2"]==g.priceTypeConst.HERO then
local e=g.mainData.herosData:getProgressHeroNum(a["price2Id"])
if e<c*a["price2"]then
return false end
end
if a:hasIncreaseGold()then
local f=0
for h=a.buyNum,a.buyNum+c-1 do
f=f+a:getCurrentIncreaseGold(a.dbShopItem.increase_array,h)+a.basePrice
end
if not g.spendManager:checkIsEnoughByInfo(a.priceType1,f,false)then
return false
end
else
for i,j in ipairs(a.dbShopItem.item_price)do
if not g.spendManager:checkIsEnoughByInfo(j[1],c*j[2],false)then
return false
end
end
end
return true
end
S[8209]=function(a,b,c)
local d=0
local e=150
c=c or 0
local f=nil
local h=nil
for i=#b,1,-1 do
local j=b[i]
local k,l=j[1],j[2]
if c>=k then
f=ccc3(g.colorConst.getRGB(g.colorConst.color_42cd46))
h="42cd46"
else
f=ccc3(g.colorConst.getRGB(g.colorConst.color_bebebe))
h="bebebe"
end
local m=g.databaseManager.herogiftReader:getRowById(l)
local n=a:_creatLabelName(f,m["name"])
a._container:addChild(n)
local o=m.des or lang("heroFormation_2")
local p
if c>=k then
p=string.format("<tp=1,c=%s,fs=22,>%s@|",h,o)
else
p=string.format(lang("translate_2707"),k,h,o)
end
local q=a:_creatLabelDes(p)
a._container:addChild(q)
d=d+q:getTextHeight()+7
n:setPosition(ccp(35,d))
q:setPosition(ccp(e,d))
end
d=d+3
a.titlePanel:setPositionY(d)
local r=10
a:setSize(CCSize(a.panel:getSize().width,d+a.titlePanel:getSize().height+r))
end
S[8210]=function(a)a._add_level=0 local b=0 local c=0 for d,e in pairs(a._proxy.baoWuMatrialMap)do for f=1,e do local h=d.dbItem.enhance_provide_cost_copper b=b+h or 0 local i=d.dbItem.enhance_provide_exp local j=d.reinforce_exp or 0 local k=i+j c=c+k or 0 end end a._lb_cost:setText(tostring(b))local l,m,n=a._arm:getReinforceExp()local o=(m+c).."/"..n a._progress_add_bar:setPercent((m+c)/n*100)a._lb_exp:setText(o)if c>0 then local p=a._arm:getReinforceMax()local q=a._arm.dbItem.en_id local r=l while c>0 do local s=g.databaseManager.levelUpExpReader:getNextLevelNeedExpById(q,r)if m+c>=s then c=c+m-s if r>=p then r=p c=0 else r=r+1 end m=0 else c=0 end end a._add_level=r-l a._lb_level:setText(string.format("%d",r))if a._add_level>0 then a:startAnimation()end else a._lb_level:setText(string.format("%d",l))a:stopAnimation()end end
S[8211]=function(a,b)
local c=b.reward or{}
a:setItem(c)
local d=g.shopManager:findDBShopConfigById(b.shop)
a.labelTitle:setText(d.name)
if b.refreshNum then
a.labelTopRight:setText(string.format(lang("translate_3368"),b.refreshNum))
end
local e=b.costTb
a.resCells={}
for f,h in ipairs(e)do
local i=h
local j=ShopCommonQuickResultCostCell:new()
if i[1]==g.priceTypeConst.ITEM then
local k=TemplateItem:new(i[2])
local l=g.databaseManager.smallIconReader:getRowById(k.templateId)
local m=string.format("%s%s.png",g.resPathConst.GameImage,l.path)
j:setData(i[3],m)
a.panelXiaohao:addChild(j.panel)
table.insert(a.resCells,j)
else
local n=g.priceIconFactory:getPriceIconPath(i[1])
j:setData(i[3],n)
a.panelXiaohao:addChild(j.panel)
table.insert(a.resCells,j)
end
end
local o=100
for p,q in ipairs(a.resCells)do
q.panel:setPositionX(o)
q.panel:setPositionY(-23)
o=o+q.panel:getSize().width*1+30
end
end
S[8212]=function(a,b,c)
if not g.mainData.legionCrossServerData:getGuildID()then
g.alertSuspend:showAlert(lang("legion_have_quit_legion"))
return
end
if a:checkIsBattleTime()then
g.alertSuspend:showAlert(lang("legion_cannot_appoint_while_battle"))
return
end
if a:checkIsCrossBattleTime()then
if c.member_type==LegionCrossServerConst.VICE_LEADER then
g.alertSuspend:showAlert(lang("translate_1556"))
return
end
end
local d=g.mainData.legionCrossServerData:getGuildMemberType()
local e=tonumber(c.member_type or 0)
if e==b then
g.alertSuspend:showAlert(lang("legion_the_same_post"))
return
end
if LegionCrossServerConst.LEADER==b then
if LegionCrossServerConst.LEADER==d then
if a:checkIsCrossBattleTime()then
g.alertSuspend:showAlert(lang("translate_1557"))
return
end
return true
else
g.alertSuspend:showAlert(lang("legion_reset_leader_tips"))
return
end
elseif LegionCrossServerConst.VICE_LEADER==b then
local f=g.databaseManager.clanCrossServerPrivilegeReader:canAppointViceLeader(d)
if f then
return true
else
g.alertSuspend:showAlert(lang("legion_appoint_vice_leader_tips"))
return
end
elseif LegionCrossServerConst.ELDERS==b then
local h=g.databaseManager.clanCrossServerPrivilegeReader:canAppointElders(d)
if h then
return true
else
g.alertSuspend:showAlert(lang("legion_appoint_elders_tips"))
return
end
elseif LegionCrossServerConst.ORDINARY_MEMBER==b then
local i=g.databaseManager.clanCrossServerPrivilegeReader:canAppointViceLeader(d)
if i then
return true
else
g.alertSuspend:showAlert(lang("legion_demote_member_tips"))
return
end
end
end
S[8213]=function(a,b,c)
local d=g.databaseManager.lvUpMasterReader:getMasterLevelMaxLimit(b)
local e=g.databaseManager.lvUpMasterReader:getAttr(b,c)
local f=g.databaseManager.lvUpMasterReader:getAttr(b,c+1)
a.label_attrBefore1:setText(" ")
a.label_attrBefore2:setText(" ")
a.label_attrBefore3:setText(" ")
a.label_attrBefore4:setText(" ")
a.label_attrAfter1:setText(" ")
a.label_attrAfter2:setText(" ")
a.label_attrAfter3:setText(" ")
a.label_attrAfter4:setText(" ")
if(#e==0)then
a.lable_level0_des:setText(des[b])
else
a.lable_level0_des:setText(" ")
end
for h,i in ipairs(e)do
local j=string.format("%s +%s",g.databaseManager.affixReader:getName(i[1]),g.databaseManager.affixReader:getShowValue(i[1],i[2]))
a[string.format("label_attrBefore%s",h)]:setText(j)
end
if(c<d)then
for k,l in ipairs(f)do
local m=string.format("%s +%s",g.databaseManager.affixReader:getName(l[1]),g.databaseManager.affixReader:getShowValue(l[1],l[2]))
a[string.format("label_attrAfter%s",k)]:setText(m)
end
end
end
S[8214]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_click_build_duilie")
a:addWidget(a.panel)
a:initWidgetVariables(a.panel)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0x65,0x46,0x16),nil,ccc3(0xff,0xff,0xff),nil)
local b={}
b[a.Button_attack]=function()a:tabsHandler(1)end
b[a.Button_defense]=function()a:tabsHandler(2)end
b[a.Button_battle]=function()a:tabsHandler(3)end
local c={}
c[a.Button_attack]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a.Button_defense]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
c[a.Button_battle]=g.soundConst.SOUND_UI_NORMAL_TABBUTTON
a.tabButtons:setTouchBeginSoundMap(c)
local d={a.Button_attack,a.Button_defense,a.Button_battle}
a.Button_attack:setTitleOffsetPosition(ccp(0,-10))
a.Button_defense:setTitleOffsetPosition(ccp(0,-10))
a.Button_battle:setTitleOffsetPosition(ccp(0,-10))
a:initList()
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(d[a.tabIndex])
a:tabsHandler(a.tabIndex)
local e=g.databaseManager.superMapCityReader:getRowById(a.itemData.BuildId)
a.Label_weizhi_title:setText(e.city_name)
end
S[8215]=function(a)
if not(a._proxy.bindableData.free_num+a._proxy:getRefreshNum()>0)then
g.alertSuspend:showAlert(lang("translate_1624"))
return
end
if a:checkBagIsFull()then return end
local b=false
if next(a._proxy.selectedItemsMap)or next(a._proxy.selectedHerosMap)then
b=true
else
b=false
end
if a._isSelect1 or a._isSelect2 or a._isSelect3 then
if b then
local c=3
local d=a._pageNavigator:getCurrentPage()
if a._isSelect3 and not a._isSelect1 and not a._isSelect2 then
c=1
elseif(a._isSelect1 or a._isSelect2)and not a._isSelect3 then
c=2
d=0
end
local e={}
local f={a._isSelect1,a._isSelect2}
if c>1 then
for h,i in ipairs(f)do
if i then
e[#e+1]=a._consumeList[h]
end
end
end
if g.shopManager.isQuickBuyConfirm then
g.moduleManager.open(g.panelNameConst.shopQuickConfirmPanel,{consume=e,cost=d,coin_type=c,proxy=a._proxy})
else
g.moduleManager.open(g.panelNameConst.shopQuickResultPanel)
a._proxy:quickBuy(c,d,e)
end
else
g.alertSuspend:showAlert(lang("ui_2664"))
end
else
g.alertSuspend:showAlert(lang("translate_1626"))
end
end
S[8216]=function(a)local b=""local c=""local d=""local e=""local f=a._names_table[a._type]local h=ccp(g.config.design_w*.5+150,38)local i=true if SwapConst.OP_HERO==a._type then b=string.format("%s",lang"level")c=string.format("%s",lang"talent")e=lang"ui_1889"elseif SwapConst.OP_TREASURE==a._type then b=string.format("%s",lang"strength")c=string.format("%s",lang"advance")h.x=g.config.design_w*.5 i=false elseif SwapConst.OP_AWAKEARM==a._type then d=string.format("%s",lang"hero_jinjie")elseif SwapConst.OP_GODARM==a._type then d=lang"ui_1763"elseif SwapConst.OP_GODANIMAL==a._type then b=lang"ui_21"c=lang"ui_2946"elseif SwapConst.OP_BROCHURE==a._type then b=lang"ui_21"c=lang"ui_2946"end a._btn_swap:setPosition(h)a._panel_awake:setVisible(i)a._img_point:setVisible(not i)a._item_name=f a._lb_add_att1_name:setText(b)a._lb_add_att2_name:setText(c)a._lb_add_att3_name:setText(d)a._lb_add_att4_name:setText(e)a._lb_select_att1_name:setText(b)a._lb_select_att2_name:setText(c)a._lb_select_att3_name:setText(d)a._lb_select_att4_name:setText(e)end
S[8217]=function(a)
if not a._build_id then
return
end
a._is_valied=a:checkIDIsValid(a._build_id)
local b=g.databaseManager.clanCrossServerBuildReader:getClanBuildById(a._build_id)
local c=string.format("%s%s",g.resPathConst.GameImage,b["pic"])
if c then
a._btn_build:loadTextures(c,c,c)
end
a._btn_build:setPosition(ccp(a._con_size.width*0.5,a._con_size.height*0.5))
local d=b["title_path"]
if d then
local e=string.format("%s%s",g.resPathConst.GameImage,d)
a._img_title:loadTexture(e)
end
local f=b["pic_position"]
local h=ccp(f[1],f[2])
a._img_title:setPosition(h)
local i=b["tips_icon"]
if i then
local j=string.format("%s%s",g.resPathConst.GameImage,i)
a._img_red_icon:loadTexture(j)
end
local k=b["tips_icon2"]
if k then
local l=string.format("%s%s",g.resPathConst.GameImage,k)
a._img_red_icon2:loadTexture(l)
end
local m=b["tips_position"]
if m and m[1]then
a._red_pos=ccp(m[1],m[2])
a._img_red:setPosition(a._red_pos)
end
if not a._is_valied then
a._img_title:setVisible(false)
end
end
S[8218]=function(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_Shop_ItemCell")
a.img_slot=a.panel:getUIByName("Image_slot")
a.lb_name=a.panel:getUIByName("Label_name")
a.img_coin=a.panel:getUIByName("Image_coin")
a.lb_coinNum=a.panel:getUIByName("Label_coin_num")
a.lb_note=a.panel:getUIByName("Label_note")
a.lb_times=a.panel:getUIByName("Label_times")
a.lb_own=a.panel:getUIByName("Label_own")
a.bt_buy=a.panel:getUIByName("Button_buy")
a.bt_exchange=a.panel:getUIByName("Button_duihuan")
a.img_line1=a.panel:getUIByName("Image_line")
a.img_line2=a.panel:getUIByName("Image_line2")
a.img_coin2=a.panel:getUIByName("Image_coin2")
a.lb_coinNum2=a.panel:getUIByName("Label_coin_num2")
a.panel_coin=a.panel:getUIByName("Panel_coin")
a.panel_coin2=a.panel:getUIByName("Panel_coin2")
a.panel_noMore=a.panel:getUIByName("Panel_noMore")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.img_line2:setVisible(false)
a._panel1_posX,a._panel1_posY=a.panel_coin:getPosition()
a._panel2_posX,a._panel2_posY=a.panel_coin2:getPosition()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
S[8219]=function(a,b)
if a.shopFlag==true and b==g.shopConst.BT_SHOP then
a.shopFlag=false
a._listViewAdapter:resetData(a.proxy:getGoodItemsByType(g.shopConst.GOODSITEM))
a:_startMotion(a._listViewAdapter)
elseif a.rewardFlag==true and b==g.shopConst.BT_REWARD then
a.rewardFlag=false
a._listViewAdapterReward:resetData(a.proxy:getRewardData())
a:_startMotion(a._listViewAdapterReward)
a:openRewardTip()
elseif a.armFlag1==true and b==g.shopConst.BT_ARM1 then
a.armFlag1=false
a._listViewAdapterArm1:resetData(a.proxy:getGoodItemsByType(g.shopConst.PURPLEITEM))
a:_startMotion(a._listViewAdapterArm1)
elseif a.armFlag2==true and b==g.shopConst.BT_ARM2 then
a.armFlag2=false
a._listViewAdapterArm2:resetData(a.proxy:getGoodItemsByType(g.shopConst.ORANGEITEM))
a:_startMotion(a._listViewAdapterArm2)
end
a.listview:setVisible(false)
a.listview_reward:setVisible(false)
a.listview_purple:setVisible(false)
a.listview_orange:setVisible(false)
if b==g.shopConst.BT_SHOP then
a.listview:setVisible(true)
elseif b==g.shopConst.BT_REWARD then
a.listview_reward:setVisible(true)
elseif b==g.shopConst.BT_ARM1 then
a.listview_purple:setVisible(true)
elseif b==g.shopConst.BT_ARM2 then
a.listview_orange:setVisible(true)
end
end
S[8220]=function(a,b)if false and b then local c,d,e=a.heroInfo:getHistoryExpInfo()local f,h,i=a.heroInfo:getExpInfo()local j=a:getProgressExpMap(c,f)local k={lv=c,exp=d,total_exp=e}local l={lv=f,exp=h,total_exp=i}a.progressBarAdapter:play(k,l,j)a.label_exp:setText(string.format("%s/%s",h,i))else a.label_level:setText(a.heroInfo.level)local m,n,o=a.heroInfo:getExpInfo()a.label_exp:setText(string.format("%s/%s",n,o))a.bar:setPercent(n/o*100)end local p=a.heroInfo local q=p:getShowBaseAttr()for r=1,4 do local s=a[string.format("label_attrName%s",r)]local t=a[string.format("label_attr%s",r)]local u=a[string.format("label_attrAdd%s",r)]local v=q[r]local w=g.databaseManager.affixReader:getName(v)local x=AttrCalculateUtil:getAttr(p,v)s:setText(w)t:setText(x)u:setText(string.format("+%s",p.record.grow_attrs_map[v]or 0))end end
S[8221]=function(a)
a.tfd_class:setText(string.format("%s",a.item["dbItem"]["item_class"]))
a._lb_quality:setText(g.armConst.getGodArmNameByType(a.item.dbItem.godarm_class))
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem.quality)))
a.lb_name:setText(string.format("%s",a.item["dbItem"]["name"]))
a.tfd_upgrade_lv:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.item.dbItem.quality)))
if a.item.upgrade_level<=0 then
a.tfd_upgrade_lv:setVisible(false)
else
a.tfd_upgrade_lv:setVisible(true)
a.tfd_upgrade_lv:setText("+"..a.item["upgrade_level"])
end
if a.armBg==nil then
a.armBg=BaseItemBigIcon:new()
a.armBg:setPosition(ccp(100,100))
a.armBg:setItemInfo(a.item)
a.armBg:playFloat()
a.panel_bigIcon:addChild(a.armBg)
else
a.panel_bigIcon:removeChild(a.armBg)
a.armBg=nil
a:_addArmBg()
end
if a.red_gold_effect_bg then
a.red_gold_effect_bg:removeFromParentAndCleanup(true)
a.red_gold_effect_bg=nil
end
local b=a.item["dbItem"]["red_gold_effect"]
if b then
a.red_gold_effect_bg=UIEffectUtil:playArmature(b,nil,ccp(0,0),0,a.panel_red_gold_effect)
end
end
S[8222]=function(a)
a._panel=g.baseJsonUI:new("UI_rankList_normal")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._img_icon=a._panel:getUIByName("Image_icon")
a._lb_name=a._panel:getUIByName("Label_name")
a._panel_rank=a._panel:getUIByName("Panel_rankNumber")
a._lb_my_rank=g.baseNumberImage:new(g.numberImageConst.LV_BIG_TYPE,-2)
a._lb_my_rank:setScale(0.6)
a._lb_my_rank:setAnchorPoint(0.5,0)
a._lb_my_rank:setPosition(ccp(50,4))
a._panel_rank:addChild(a._lb_my_rank)
a._img_ming=a._panel:getUIByName("Image_word_ming")
a._img_no_rank=a._panel:getUIByName("Image_weishangbang")
a._lb_des=a._panel:getUIByName("Label_rankName")
a._img_force=a._panel:getUIByName("Image_zhanli")
a._img_legion_head=a._panel:getUIByName("Image_clan")
a._img_star=a._panel:getUIByName("Image_star")
a._lb_star=a._panel:getUIByName("Label_starNumber")
a._lb_battle_name=a._panel:getUIByName("Label_battle_name")
a._lb_power=a._panel:getUIByName("Label_number")
a._lb_copy_number=a._panel:getUIByName("Label_copyNumber")
a._lb_copy_name=a._panel:getUIByName("Label_copy_name")
a._panel_copy=a._panel:getUIByName("Panel_fuben")
a._panel_legion_copy=a._panel:getUIByName("Panel_fuben_clan")
a._lb_praise=a._panel:getUIByName("Label_praise_number")
end
S[8223]=function(a)
a.panel=g.baseJsonUI:new("UI_ploy_details")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel_ploy=a.panel:getUIByName("Panel_ploy_icon")
a.listView=a.panel:getUIByName("ListView_bgRight")
a.button_change=a.panel:getUIByName("Button_genghuan")
a.button_takeOff=a.panel:getUIByName("Button_xiexia")
a.panelNotGet=a.panel:getUIByName("Panel_notGet")
a.imageLv=a.panel:getUIByName("Image_lv_bg")
a.labelLv=a.panel:getUIByName("Label_lv")
a.labelSuiPian=a.panel:getUIByName("Label_suipianDes")
a.labelSuiPianNum=a.panel:getUIByName("Label_allNum")
a.labelFragmentNum=a.panel:getUIByName("Label_fragmentNum")
a.labelFragment=a.panel:getUIByName("Label_5")
a.progressBarFragment=a.panel:getUIByName("ProgressBar_fragment")
a.progressRed=a.panel:getUIByName("Image_jinjie_red")
a.buttonCompose=a.panel:getUIByName("Button_awake")
a.buttonGet=a.panel:getUIByName("Button_get")
a.buttonProgress=a.panel:getUIByName("Button_jinjie")
a.image_jinjie_redpoint=a.panel:getUIByName("Image_jinjie_red")
a.imgLvMax=a.panel:getUIByName("Image_lv_max")
a.panelEffect=a.panel:getUIByName("Panel_effect")
a.panelEffectDown=a.panel:getUIByName("Panel_effect_down")
a.panelEffectUp=a.panel:getUIByName("Panel_effect_up")
end
S[8224]=function(a,b)
local c=b[1]
local d={}
local e=0
local f=0
local h=c.darkGold_level_attr_index
local i=g.databaseManager.brochureDarkGoldUpReader
local j=c["dbItem"]["gold_cost"]
local k=c["dbItem"]["gold_cost_num"]
local l=c["dbItem"]["gold_cost_coin_num"]
for m=1,h do
local n=i:getRowById(m).cost1[1]
local o=i:getRowById(m).cost2[1]
if n and n[3]>0 then
d[n[2]]=(d[n[2]]or 0)+n[3]
end
if o and o[3]>0 then
d[o[2]]=(d[o[2]]or 0)+o[3]
end
e=e+i:getRowById(m).coin
end
for p=1,c.darkGold_rank do
local q=c.dbItem.darkGold_cost_id
if q then
d[q]=(d[q]or 0)+c.dbItem.darkGold_cost_num[p]
end
end
local r=nil
if c.to_darkGold_tid then
r=c.to_darkGold_tid
else
r=c.dbItem.before_darkGold or c.dbItem.id
end
local s={}
s[r]=1
local t=a:itemComposeTable(s,a:brochureDecompose(d),e)
return t,e,d,r,f
end
S[8225]=function(a)a.panel=g.baseJsonUI:new"UI_mythicalAnimal_levelUp"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_level=a.panel:getUIByName"Label_level"a.label_exp=a.panel:getUIByName"Label_exp"a.bar=a.panel:getUIByName"ProgressBar_7"for b=1,4 do a[string.format("label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_attrName%s",b))a[string.format("label_attr%s",b)]=a.panel:getUIByName(string.format("Label_attr%s",b))a[string.format("label_attrAdd%s",b)]=a.panel:getUIByName(string.format("Label_attrAdd%s",b))end for c=1,4 do a[string.format("image_plus%s",c)]=a.panel:getUIByName(string.format("Image_plus%s",c))end a.panel:getUIByName"Button_levelUpFive":enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.panel:getUIByName"Button_levelUp":enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.panel:getUIByName"Button_levelUpFive":setTitleOffsetPosition(ccp(0,2))a.panel:getUIByName"Button_levelUp":setTitleOffsetPosition(ccp(0,2))a.progressBarAdapter=ProgressBarAdapter:new()a.progressBarAdapter:regUI{label_level=a.label_level,bar=a.bar,label_per=a.label_exp}end
S[8226]=function(a)
if(a.current_id==g.mainData.userdata.dress_id)then
g.alertSuspend:showAlert(lang("hero_fashion_1"))
return
end
if(a.current_id==g.mainData.userdata.attr_dress_id)then
g.alertSuspend:showAlert(lang("hero_fashion_1"))
return
end
local b=a.proxy.dress_info[a.current_id]
if(b<=1)then
g.alertSuspend:showAlert(lang("hero_fashion_2"))
return
end
local c=g.databaseManager.fashionReader:getRowById(a.current_id)
local d={}
local e={}
local f=0
for h=1,b-1 do
local i=c["strength_item_use"][h][1]
local j=c["strength_item_num"][h][1]
a:addItemNum(d,i,j)
f=f+c["strength_copper_num"][h]
end
for k,l in pairs(d)do
local m={4,k,l}
table.insert(e,m)
end
table.insert(e,{1,0,f})
local n={type=99,hasMoney={type=a.proxy.fashion_reborn_use[1][1],price=a.proxy.fashion_reborn_use[1][2]}}
local o=function()a.proxy:sendRebornDress(a.current_id,e)end
g.moduleManager.open(g.panelNameConst.getRewardTip,{e,o,n})
end
S[8227]=function(a)
local b=a._proxy:getStarNumByStronghId(a._chapter_id,a._copyId)
if(b==0)then
local c,d=a._headImg:getPosition()
local e=function()
a:_runHeadNormalAction()
a:_addSwordArmature()
a:_showNodes(true)
UIEffectUtil:playArmatureOnce("fubenrenchuxianTX",nil,ccp(0,0),1,a._image_shadow)
end
local f=CCArray:create()
if(a._dto["monster_jump_type"]==1)then
a._headImg:setPosition(ccp(c,d+300))
f:addObject(CCMoveTo:create(0.3,ccp(c,d)))
else
a._headImg:setPosition(ccp(c+300,d))
f:addObject(CCJumpTo:create(0.3,ccp(c,d),100,1))
end
local g,h=a._headImg:getScaleX(),a._headImg:getScaleY()
f:addObject(CCScaleTo:create(0.03,0.8*g,0.8*h))
f:addObject(CCScaleTo:create(0.03,g,h))
f:addObject(CCScaleTo:create(0.03,0.9*g,0.9*h))
f:addObject(CCScaleTo:create(0.03,g,h))
f:addObject(CCCallFunc:create(e))
a._headImg:runAction(CCSequence:create(f))
else
a:_runHeadNormalAction()
a:_showNodes(true)
end
end
S[8228]=function(a,b)
if b==nil then return end
local c=math.ceil(#b/2)+1
local d=c
local e=0
local f,g=300,30
for h=#b,1,-1 do
e=e+1
local i=b[h][2]
local j=a:createLabel(b[h],e)
j:setPosition(ccp((e%2==0 and f or 30),g*(math.floor(e/2))))
a:addChild(j)
end
local k=CCLabelTTF:create("","",22)
k:setColor(ccc3(0xce,0xba,0xad))
k:ignoreAnchorPointForPosition(false)
k:setAnchorPoint(ccp(0,0))
k:setPositionX(0)
k:setHorizontalAlignment(kCCTextAlignmentLeft)
k:setVerticalAlignment(kCCTextAlignmentCenter)
k:setString(lang("translate_3690"))
local l=Layout:create()
l:setSize(CCSizeMake(200,30))
l.num=1
l:addNode(k)
l:setPosition(ccp(20,_labelHeight*(d)+5+a._noteHeight))
a:addChild(l)
local m=d*_labelHeight+_titleHeight+a._noteHeight
a.panel:setSize(CCSizeMake(a.panel:getSize().width,m))
a:setSize(CCSizeMake(a.panel:getSize().width,m))
end
S[8229]=function(a)
a.panel=g.baseJsonUI:new("UI_clanContend_click_build2")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.Panel_touch=a.panel:getUIByName("Panel_touch")
a.Panel_attack=a.panel:getUIByName("Panel_attack")
a.Panel_defense=a.panel:getUIByName("Panel_defense")
a.Panel_fight=a.panel:getUIByName("Panel_fight")
a.Label_time=a.panel:getUIByName("Label_time")
a.Label_xue=a.panel:getUIByName("Label_xue")
a.ProgressBar_xue=a.panel:getUIByName("ProgressBar_xue")
a.Label_fen=a.panel:getUIByName("Label_fen")
a.Image_tipsBg=a.panel:getUIByName("Image_tipsBg")
a.Image_open=a.panel:getUIByName("Image_open")
a.Button_jiasu=a.panel:getUIByName("Button_jiasu")
a.Button_attack=a.panel:getUIByName("Button_attack")
a.Button_cd=a.panel:getUIByName("Button_cd")
a.Button_xingjun=a.panel:getUIByName("Button_xingjun")
a.ListView_attack=a.panel:getUIByName("ListView_attack")
a.ListView_defense=a.panel:getUIByName("ListView_defense")
a.ListView_fight=a.panel:getUIByName("ListView_fight")
a:initTime()
a:updateTime()
a:updateScore()
a:updateBlood()
a:attackList()
a:defenseList()
a:fightList()
a:setListData()
a:setButtonState()
a:setSelectBtnState()
end
S[8230]=function(a,b)
if(b)then
local c=a.proxy.heroFormationInfo:getHeroInfo(b)
a.heroInfo=c
a.heroInfo.unionInfo:initState(a.heroInfo.formationPos)
local d=""
if(a.heroInfo["evolve_level"]>0)then
d=string.format("+%s",a.heroInfo["evolve_level"])
end
a.label_name:setText(a.heroInfo:getName()..d)
a.label_level:setText(a.heroInfo["level"])
a.label_ziZhi:setText(a.heroInfo["record"]["qualification"])
local e,f,h=g.qualityColourConst.getColourByQualityId(a.heroInfo:getQuality())
a.label_name:setColor(ccc3(e,f,h))
a:addSkillIcon()
a:updateValue()
a:updateUnion()
a:updateAura()
a:removeHeroSound()
a:playHeroSound()
a:refreshPlayerTitle()
if#a.heroInfo["record"]["aura_id"]>0 then
if not a.auraItem then
a.auraItem=HeroFormationDetailAuraItem:new()
a.listView_right:pushBackCustomItem(a.auraItem)
end
a.auraItem:setHeroInfo(a.heroInfo)
else
if a.auraItem then
a.listView_right:removeItem(1)
a.auraItem=nil
end
end
else
a:clearHero()
a:updatePetView()
end
a:addHeroView()
a.button_hero:setVisible(false)
a:addCareerIcon()
a:setCountryIcon()
a:updateLabelJob()
end
S[8231]=function(a)
a.panel=g.baseJsonUI:new("UI_privateTreasure_pannel")
a.listview=a.panel:getUIByName("ListView_show")
a.listview2=a.panel:getUIByName("ListView_show1")
a.btnAwake=a.panel:getUIByName("Button_privateTreasure")
a.btnAwakeFragment=a.panel:getUIByName("Button_privateTreasureFragment")
a.panel_openGrid=a.panel:getUIByName("Panel_openGrid")
a.lb_limit=a.panel:getUIByName("Label_limit")
a.lb_limit_has=a.panel:getUIByName("Label_limitNum1")
a.lb_limit_max=a.panel:getUIByName("Label_limitNum2")
a.bt_refinery=a.panel:getUIByName("Button_refinery")
a.bt_cell=a.panel:getUIByName("Button_sell")
a.bt_add=a.panel:getUIByName("Button_addLimit")
a.bt_compose=a.panel:getUIByName("Button_compose")
g.util.addLabelStroke(a.lb_limit,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_limit_has,ccc3(0,0,0))
g.util.addLabelStroke(a.lb_limit_max,ccc3(0,0,0))
a.bt_refinery:enableTitleStroke(ccc3(0x5c,0x33,0x22),1,true)
a:addWidget(a.panel)
a:setBlackBg()
a.bt_refinery:setTitleOffsetPosition(ccp(20,0))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:panelReady()
g.stat.sendStat(g.pointConst.POINT_BAG_AWAKE)
end
S[8232]=function(a)a.panel=g.baseJsonUI:new("UI_world_champion_end_tm")a:addWidget(a.panel)a.panel:addEvent(a:_creatEventTb())a.panel:addTouchBeginSoundMap(a:_creatEventSoundTb())a.Label_time=a.panel:getUIByName("Label_time")a.Label_timeDes=a.panel:getUIByName("Label_timeDes")a.Panel_champion=a.panel:getUIByName("Panel_champion")a.Label_praise_number=a.panel:getUIByName("Label_praise_number")a.Button_praise=a.panel:getUIByName("Button_praise")a.Label_praise_des=a.panel:getUIByName("Label_praise_des")a.Button_praise:setVisible(false)a.Label_praise_des:setVisible(false)a.Label_rank_name=a.panel:getUIByName("Label_rank_name")a.Button_rank_list=a.panel:getUIByName("Button_rank_list")a.Button_rank_listup=a.panel:getUIByName("Button_rank_listup")a.Button_rank_listup:setVisible(false)a.panel_seat=a.panel:getUIByName("Panel_seat")a.panel_seat_init_pos_y=a.panel_seat:getPositionY()a.profileImg=a.panel:getUIByName("Image_profile")a.profileLab=a.panel:getUIByName("Label_title")a.armaturePnl=a.panel:getUIByName("Panel_armature")a.panel_return=a.panel:getUIByName("Panel_return")a.Button_treasure_shop=a.panel:getUIByName("Button_treasure_shop")a.Button_juncang=a.panel:getUIByName("Button_juncang")local b=g.mainData.worldChampionData:getShowStage()a.Button_treasure_shop:setVisible(b)a.Button_juncang:setVisible(b)end
S[8233]=function(a)
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_tupochenggong"))
local b,c,d=g.qualityColourConst.getColourByQualityId(a.quality)
a.labelName1:setColor(ccc3(b,c,d))
a.labelName2:setColor(ccc3(b,c,d))
local e=nil
if(a.quality==5)then
e=lang("translate_863")
elseif(a.quality>=6)then
e=lang("translate_864")
end
a.labelName1:setText(string.format(e,a.level))
a.labelName2:setText(string.format(e,a.level+1))
a.panel_gift:setVisible(false)
local f=a.heroInfo:getShowBaseAttr()
a.attr_add={}
for h=1,4 do
local i=a[string.format("label_attrName%s",h)]
local j=a[string.format("label_attrBefore%s",h)]
local k=a[string.format("label_attrAfter%s",h)]
local l=a[string.format("label_num%s",h)]
local m=f[h]
local n=g.databaseManager.affixReader:getName(m)
local o=a.attr_before[m]
local p=a.attr_after[m]
i:setText(n)
j:setText(o)
k:setText(p)
l:setText(0)
a.attr_add[h]=p-o
end
end
S[8234]=function(a)
a:removeAllBox()
local b,c=g.mainData.collectionData:getMainBoxList(a._curIndex)
local d=b[#b].score_limit
for e,f in ipairs(b)do
local h=e>=4 and 4 or e
a["box"..e]=UIButton:new{
bgs={string.format("%sbox/public_box_%s_close.png",g.resPathConst.PublicSource,h)},
onClick=function()
AudioEngine.playEffectByID(g.soundConst.SOUND_UI_NORMAL_CLICK)
if a["box"..e].detail then
g.moduleManager.open(g.panelNameConst.collectionAttrDetailPanel,f)
return
end
a:boxClick(a._curIndex or 1,f.index)
end
}
a["box"..e]:setAnchorPoint(ccp(0.5,0))
a["box"..e]:setPosition(ccp(620*((f.score_limit-c)/(d-c)),-10))
a["box_label"..e]=Label:create()
a["box_label"..e]:setFontSize(20)
a["box_label"..e]:setAnchorPoint(ccp(0.5,0))
a["box"..e]:addChild(a["box_label"..e])
a["box_label"..e]:setText(string.format("%s",f.score_limit))
g.util.addLabelStroke(a["box_label"..e],ccc3(00,00,00))
a._panel_boxlocation:addChild(a["box"..e])
end
end
S[8235]=function(a,b)
local c=b.data
if not c then
a._have_played_sound=true
return
end
a:removeHeroArmature()
local d=c["uname"]
local e=c["level"]
local f=c["dress_id"]
local h=c["server_id"]
if h then
local i=string.format(".s%s",h%10000)
d=d..i
end
a._lb_hero_level:setText(string.format("LV.%d",e))
a._lb_hero_name:setText(d)
local j=c["quality"]
if not j or j==0 then
j=1
end
local k=ccc3(g.qualityColourConst.getColourByQualityId(j))
a._lb_hero_name:setColor(k)
a._lb_force:setText(g.util.dealNumToWanStr(c["fight_force_max"]))
local l=c["utid"]
if l then
local m=g.databaseManager.heroReader:getInfoById(l)
local n=nil
local o=m["sex"]
if f then
local p=g.databaseManager.fashionReader:getRowById(f)
n=p["lihui_id"][o]
else
n=m["lh_id"]
end
if n then
a._lihui_sprite=g.spineSpriteManager:getLihuiSprite(n)
a._lihui_sprite:setScale(0.9)
a._panel_hero:addChild(a._lihui_sprite)
end
if not a._have_played_sound then
local q=1008
if o==2 then
q=1010
end
a._soundId=AudioEngine.playEffectByID(q)
a._have_played_sound=true
end
end
a:setHeadImage(c)
end
S[8236]=function(a,b)
local c=b[1]
local d=g.databaseManager.currentConfigReader:getConfig()
local e=d["redJewel_progress_lv_init"]
local f={}
local h=0
for i=e+1,c["progress_level"]do
local j=c["dbItem"]["progress_item_cost"][i]
local k=c["dbItem"]["progress_item_cost_number"][i]
local l,m=j[1],j[2]
local n,o=k[1],k[2]
f[l]=(f[l]or 0)+n
f[m]=(f[m]or 0)+o
local p=c["dbItem"]["progress_copper_cost"][i]
h=h+p
end
if c.star_level>0 then
local q=c.star_level
local r=c.dbItem.star_cost
local s=c.dbItem.star_cost_num
local t=c.dbItem.star_cost_coin
for u=1,q do
for v,w in ipairs(r[u])do
if f[w]==nil then
f[w]=s[u][v]
else
f[w]=f[w]+s[u][v]
end
end
h=h+t[u]
end
end
local x={}
x[c.dbItem["id"]]=1
local y=a:itemComposeTable(x,a:awakeDecompose(f),h)
return y,h,f
end
S[8237]=function(a)
local b=ccp(710,550)
local c=ccp(870,550)
if a._inputBox then
a._inputBox:removeFromParentAndCleanup(true)
a._inputBox=nil
end
local d=nil
local e=nil
if g.mainData.legionCrossServerData:getGuildID()then
a._img_bg:setVisible(false)
a._btn_found:setVisible(false)
a._btn_found:setTouchEnabled(false)
a._btn_search:setPosition(c)
d=CCSize(640,55)
e=ccp(470,555)
else
a._img_bg:setVisible(true)
a._btn_search:setPosition(b)
a._btn_found:setPosition(c)
a._btn_found:setVisible(true)
a._btn_found:setTouchEnabled(true)
d=CCSize(480,55)
e=ccp(382,555)
end
local f=g.resPathConst.PublicSource.."bg/public_bg_number2.png"
a._inputBox=CCEditBox:create(d,CCScale9Sprite:create(f))
a._inputBox:setPosition(e)
a._inputBox:setFont("FZY4JW--GB1-0.ttf",22)
a._inputBox:setPlaceHolder(lang("legion_list_search_tips"))
a._inputBox:setPlaceholderFontColor(ccc3(0xa1,0x93,0x8a))
a._inputBox:setFontColor(ccc3(0xa1,0x93,0x8a))
a._inputBox:setMaxLength(LegionCrossServerConst.LEGION_CROSS_SERVER_SEARCH_LENGTH)
a._inputBox:setInputMode(kEditBoxInputModeSingleLine)
a._inputBox:setReturnType(kKeyboardReturnTypeSend)
a._inputBox:setTouchPriority(a:getTouchPriority()-1)
a._panel:addNode(a._inputBox,1)
end
S[8238]=function(a,b)
local c=b.reward or{}
a:setItem(c)
local d=g.shopManager:findDBShopConfigById(b.shop)
a.labelTitle:setText(d.name)
local e={}
local f=b.costItem
a.resCells={}
local h=b["costItem"]
for i,j in ipairs(b["costRes"])do
for k,l in pairs(j)do
e[k]=(e[k]or 0)+l
end
end
for m,n in pairs(e)do
local o=ShopCommonQuickResultCostCell:new()
local p=g.priceIconFactory:getPriceIconPath(m)
o:setData(n,p)
a.panelXiaohao:addChild(o.panel)
table.insert(a.resCells,o)
end
for q,r in pairs(h)do
local s=ShopCommonQuickResultCostCell:new()
local t=g.databaseManager.smallIconReader:getRowById(q)
local u=string.format("%s%s.png",g.resPathConst.GameImage,t.path)
s:setData(r,u)
a.panelXiaohao:addChild(s.panel)
table.insert(a.resCells,s)
end
local v=100
for w,x in ipairs(a.resCells)do
x.panel:setPositionX(v)
x.panel:setPositionY(-8)
x.panel:setScale(1.2)
v=v+x.panel:getSize().width*1+10
end
end
S[8239]=function(a,b,c,d,e,f)
local h=g.mainData.heroFormationData:getArmInfo(d)
local i=g.mainData.heroFormationData:getArmInfo(e)
local j=g.mainData.heroFormationData:getHeroInfo(e)
local k=AttrCalculateUtil:getShowAttrMap(j)
local l=h["armingDetail"][tostring(f)]
h:removeArm(f)
i:addArm(l)
g.mainData.heroFormationData:updateArmUnionState(d)
local m={}
local n,o=i:checkEnableArmMaster(l.type)
local p,q=i:checkEnableTreasureMaster(l.type)
if(n)then
table.insert(m,{1,n})
table.insert(m,{2,o})
end
if(p)then
table.insert(m,{3,p})
table.insert(m,{4,q})
end
local r=nil
local s=l["dbItem"]["suit_id"]
if(s)then
local t,u=l:getCurSuit()
r={s,u}
end
local v=g.mainData.heroFormationData:updateArmUnionState(e)
local w=FormationTipUtil:getHeroAttrChange(k,j)
g.tipsManager:showAttributeChangeTips({["union"]=v,["attr"]=w,["armMaster"]=m,["suit"]=r,["gap"]=-50})
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.HERO_TRANSFER_ARMING_OK,{l})
end
S[8240]=function(a)
a.Image_yiguoqi:setVisible(false)
a.Button_recharge:setVisible(false)
a.Button_reward:setVisible(false)
if a.proxy:getActOpenDay()>a.day then
a.Image_yiguoqi:setVisible(true)
a.btnType=4
return
end
local b=a.netData[tostring(a.day)]
if b and b["isMake"]~=nil then
if b["isMake"]then
a.btnType=1
a.Button_recharge:setVisible(true)
a.Button_recharge:setTitleText(lang("activity_7"))
g.util:shader(a.Button_recharge,1)
a.Button_recharge:setTouchEnabled(false)
elseif b["isMake"]==false then
if b["recharge_gold"]>=a.charge_require then
a.btnType=2
a.Button_reward:setVisible(true)
else
a.Button_recharge:setVisible(true)
a.btnType=3
a.Button_recharge:setTitleText(lang("activity_8"))
g.util:shader(a.Button_recharge,0)
a.Button_recharge:setTouchEnabled(true)
end
end
else
a.Button_recharge:setVisible(true)
if a.proxy:getActOpenDay()<a.day then
a.btnType=5
a.Button_recharge:setTitleText(lang("activity_9"))
g.util:shader(a.Button_recharge,1)
a.Button_recharge:setTouchEnabled(false)
return
else
a.btnType=3
a.Button_recharge:setTitleText(lang("activity_8"))
g.util:shader(a.Button_recharge,0)
a.Button_recharge:setTouchEnabled(true)
end
end
end
S[8241]=function(a)
if(a.arm:isDarkGoldMax())then
if a._amature then
a._amature:getAnimation():stop()
a._amature:removeFromParentAndCleanup(true)
end
return
end
local b=a:getDarkGoldUpReader()
local c,d=a:getDarkGoldRankMax()
local e=(a.arm["darkGold_rank"])*d
for f=1,d do
local g=a["item_jie"..a.arm["darkGold_rank"]+1]
local h=a.arm.dbItem.darkGold_attrs[e+f]
local i=b:getRowById(h)
if f<=a.arm["darkGold_level"]then
g:setImageBallGray(false,f)
g:setData({},f)
else
if f==a.select_level then
local j=i["darkGold_attrs"]
local k=false
if#j<=0 then
j=i["darkGold_attrs_all"]
k=true
end
g:setData(j,f,k)
g:setImageBallGray(true,f)
if a._amature then
a._amature:getAnimation():stop()
a._amature:removeFromParentAndCleanup(true)
end
a._amature=UIEffectUtil:playArmature("anjinTX_dianliangtishi",nil,POSITION8[f],1,a["panel_rank"..a.arm["darkGold_rank"]+1],5)
a._amature:setAnchorPoint(ccp(1,1))
a._amature:setRotation(f*45+90)
else
g:setData({},f)
g:setImageBallGray(true,f)
end
end
end
end
S[8242]=function(a,b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(60)
a.isTips=false
if b.data.formationPos and b.data.formationPos>0 then
a.isTips=true
g.alertSuspend:showAlert(lang("translate_4545"))
return
end
a.fix=b:convertToNodeSpace(tolua.cast(b:getTouchStartPos(),"CCPoint"))
local d=a:creatDragTemp(b.data)
DragManager:ins():setSourceUI(b)
DragManager:ins():addItem(d)
DragManager:ins():moveItem(b:convertToWorldSpace(ccp(0,0)))
DragManager:ins():checkTouchOverSlot()
a.bag_listViewAdapter:setTouchMovedEnabled(false)
elseif c==TOUCH_EVENT_ENDED then
if a.isTips then return end
AudioEngine.playEffectByID(61)
DragManager:ins():checkTouchOverSlotEnd()
DragManager:ins():removeItem()
a.bag_listViewAdapter:setTouchMovedEnabled(true)
elseif c==TOUCH_EVENT_MOVED then
if a.isTips then return end
local e=tolua.cast(b:getTouchMovePos(),"CCPoint")
local f=ccp(e.x-a.fix.x,e.y-a.fix.y)
DragManager:ins():moveItem(f)
DragManager:ins():checkTouchOverSlot()
elseif c==TOUCH_EVENT_CANCELED then
if a.isTips then return end
AudioEngine.playEffectByID(61)
DragManager:ins():checkTouchOverSlotEnd()
DragManager:ins():removeItem()
a.bag_listViewAdapter:setTouchMovedEnabled(true)
end
end
S[8243]=function(a)a.bt_shop:setVisible(true)a.bt_sell:setVisible(true)if a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_ARM then a.panel_show:setVisible(true)a.bt_shop:loadTextureNormal(string.format("%sbutton/public_button_shop_shiLian.png",g.resPathConst.PublicSource))elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_HERO then a.panel_show:setVisible(false)a.bt_shop:loadTextureNormal(string.format("%sbutton/public_button_shop_hunYu.png",g.resPathConst.PublicSource))elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_AWAKE then a.bt_shop:loadTextureNormal(string.format("%sbutton/public_button_gongxunshangdian.png",g.resPathConst.PublicSource))elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_PET then a.bt_shop:loadTextureNormal(string.format("%sbutton/public_button_chongwushangdian.png",g.resPathConst.PublicSource))elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_SPIRIT then a.bt_shop:setVisible(false)a.bt_sell:setVisible(false)elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_GOD then a.panel_show:setVisible(true)a.bt_shop:loadTextureNormal(string.format("%sbutton/public_button_godarmshop.png",g.resPathConst.PublicSource))elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_GOD_ANIMAL then a.panel_show:setVisible(true)a.bt_shop:loadTextureNormal(string.format("%sbutton/public_button_shop_shenshou.png",g.resPathConst.PublicSource))elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_BROCHURE then a.panel_show:setVisible(true)a.bt_shop:loadTextureNormal(string.format("%sbutton/public_button_jinnangshangdian.png",g.resPathConst.PublicSource))elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_YANWU then a.bt_shop:setVisible(false)a.bt_sell:setVisible(false)end end
S[8244]=function(a)if a._data.item_type==g.priceTypeConst.ITEM then a.lb_name:setText(a._data.itemData.dbItem.name)a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._data.itemData.dbItem.quality)))a.lb_own:setText(g.mainData.bagData:getNumByTempId(a._data.itemData.templateId))if a._data.itemData.tempItemType==g.itemConsts.ITEM_TYPE_FRAGMENT or a._data.itemData.tempItemType==g.itemConsts.ITEM_TYPE_HEROFRAGMENT or a._data.itemData.tempItemType==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT or a._data.itemData.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT or a._data.itemData.tempItemType==g.itemConsts.ITEM_TYPE_HERO_LEGEND_FRAGMENT then a.lb_own:setText(string.format("(%s/%s)",g.mainData.bagData:getNumByTempId(a._data.itemData.templateId),a._data.fragmentCount))end elseif a._data.item_type==g.priceTypeConst.FASHION then a.lb_name:setText(a._data.itemData.name)a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a._data.itemData.quality)))a.lb_own:setText" "else a.lb_name:setText(g.priceIconFactory:getPriceNameByTypeAndID(a._data.item_type,0))a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(1)))a.lb_own:setText(g.costManager:getNumByType(a._data.item_type))end end
S[8245]=function(a)
if a._shopType==g.shopConst.SHOP_TYPE_SOUL then
a.bt_tag1:setTitleText(lang("ui_768"))
a.bt_tag2:setTitleText(lang("ui_769"))
a.bt_tag3:setTitleText(lang("ui_239"))
elseif a._shopType==g.shopConst.SHOP_TYPE_AWAKE then
a.bt_tag1:setTitleText(lang("ui_244"))
a.bt_tag2:setTitleText(lang("ui_983"))
a.bt_tag3:setTitleText(lang("ui_239"))
elseif a._shopType==g.shopConst.SHOP_TYPE_PET then
a.bt_tag1:setTitleText(lang("ui_1281"))
a.bt_tag2:setTitleText(lang("ui_1282"))
a.bt_tag3:setTitleText(lang("ui_239"))
elseif a._shopType==g.shopConst.SHOP_TYPE_GOD_ANIMAL then
a.bt_tag1:setTitleText(lang("ui_2059"))
a.bt_tag2:setTitleText(lang("ui_239"))
a.bt_tag3:setVisible(false)
elseif a._shopType==g.shopConst.SHOP_TYPE_BROCHURE then
a.bt_tag1:setTitleText(lang("ui_2492"))
a.bt_tag2:setTitleText(lang("ui_2540"))
a.bt_tag3:setTitleText(lang("ui_239"))
elseif a._shopType==g.shopConst.SHOP_TYPE_GEM then
a.bt_tag1:setTitleText(lang("ui_2601"))
a.bt_tag2:setTitleText(lang("translate_1566"))
a.bt_tag3:setTitleText(lang("ui_239"))
elseif a._shopType==g.shopConst.SHOP_TYPE_BINGFU then
a.bt_tag1:setTitleText(lang("translate_2101"))
a.bt_tag2:setTitleText(lang("ui_239"))
a.bt_tag3:setVisible(false)
end
end
S[8246]=function(a)
local b=g.mainData.collectionData:getAllScore(a._curIndex or 1)
a._label_collection_score:setText(b)
local c=g.mainData.collectionData:getBoxRewardRep(a:getNextIndex()or 1,a._curIndex)
local d=b%c/c*100
if g.mainData.collectionData:canGetBoxReward(a._curIndex)then
d=100
end
if math.floor(b/c)>a:getNextIndex()then
d=100
end
if d>0 then
a._progress:setVisible(true)
local e=""
if d<=50 then
e=PROGRESS_BG[a._curIndex][1]
elseif d<100 and d>50 then
e=PROGRESS_BG[a._curIndex][2]
else
e=PROGRESS_BG[a._curIndex][3]
end
local f=g.resPathConst.PublicSource.."bg/"..e
a._progress:loadTexture(f)
else
a._progress:setVisible(false)
end
if a._rece_effectSprite then
a._rece_effectSprite:removeFromParentAndCleanup(true)
a._rece_effectSprite=nil
end
if d>=100 then
local h={}
h.type=g.modelConst.MT_NORMALEFFECT
h.motion_id="collection_TX_receive"
h.path="MagicEffect/"
a._rece_effectSprite=g.actionDisplayManager:getActionSprite(h)
a._rece_effectSprite:play()
a._rece_effectSprite:setPosition(ccp(a._panel_receive:getContentSize().width/2,a._panel_receive:getContentSize().height/2))
a._panel_receive:addNode(a._rece_effectSprite)
end
end
S[8247]=function(a)a.panel=g.baseJsonUI:new"UI_heroDetail_levelUpBg"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a:initItem()a.label_level=a.panel:getUIByName"Label_level"a.label_exp=a.panel:getUIByName"Label_exp"a.bar=a.panel:getUIByName"ProgressBar_7"for b=1,4 do a[string.format("label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_attrName%s",b))a[string.format("label_attr%s",b)]=a.panel:getUIByName(string.format("Label_attr%s",b))a[string.format("label_attrAdd%s",b)]=a.panel:getUIByName(string.format("Label_attrAdd%s",b))a[string.format("image_plus%s",b)]=a.panel:getUIByName(string.format("Image_plus%s",b))end a._levelupBtn=a.panel:getUIByName"Button_levelUp"a.panel:getUIByName"Button_levelUpFive":enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.panel:getUIByName"Button_levelUp":enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.panel:getUIByName"Button_levelUpFive":setTitleOffsetPosition(ccp(0,2))a.panel:getUIByName"Button_levelUp":setTitleOffsetPosition(ccp(0,2))a.progressBarAdapter=ProgressBarAdapter:new()a.progressBarAdapter:regUI{label_level=a.label_level,bar=a.bar,label_per=a.label_exp}end
S[8248]=function(a,b,c)
local d=g.databaseManager.affixReader
local e=g.databaseManager.herogiftReader:getRowById(c[1])
local f
if c[3]then
f=ccc3(0x2f,0xf1,0x35)
else
f=ccc3(0xff,0xc8,0x5c)
end
local h=Layout:create()
h:setSize(CCSizeMake(100,100))
local i=Label:create()
i:setFontSize(22)
i:setColor(f)
i:setAnchorPoint(ccp(0,0))
i:setPosition(ccp(50,50))
i:setText(string.format(lang("translate_1119"),c[2]))
h:addChild(i)
local j=string.format("+%s",d:getShowValue(b,c))
local k=Label:create()
k:setFontSize(22)
k:setColor(f)
k:setAnchorPoint(ccp(0,0))
k:setPosition(ccp(300,50))
k:setText(string.format(lang("translate_1120"),e.name))
h:addChild(k)
local l=string.format("+%s",d:getShowValue(b,c))
local m=Label:create()
m:setFontSize(22)
m:setColor(f)
m:setAnchorPoint(ccp(0,0))
m:setPosition(ccp(50,0))
m:setText(e.des)
h:addChild(m)
return h
end
S[8249]=function(a,b,c,d)
a._container:removeAllChildrenWithCleanup(true)
local e=#b
local f=0
local h=150
for i=e,1,-1 do
local j=b[i]
local k=j.pro_level
local l=j.color
local m=j.gift_id
local n=j.quality
local o,p=a:_getColor(n<d or(n<=d and k<=c))
local q=g.databaseManager.herogiftReader:getRowById(m)
local r=a:_creatLabelName(p,q["name"])
a._container:addChild(r)
local s=nil
if(q["special_gift"]==1)then
s=ImageView:create()
s:loadTexture("jsonUI/publicSource/bg/public_bg_tianfudi.png")
a._container:addChild(s)
s:setAnchorPoint(ccp(0,1))
end
local t=q.des or lang("heroFormation_2")
local u=string.format("<tp=1,c=%s,fs=22,>%s@|",o,t)
u="<>"..u
local v=a:_creatLabelDes(u)
a._container:addChild(v)
f=f+v:getTextHeight()+7
r:setPosition(ccp(25,f))
v:setPosition(ccp(h-15,f))
if(s)then
s:setPosition(ccp(-7,f+5))
end
end
f=f+3
local w=0
a:setSize(CCSize(a.panel:getSize().width,f+w))
end
S[8250]=function(a)
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_juexingchenggong"))
local b=a.heroInfo["awake_rank"]
a.labelName1:setColor(ccc3(0xff,0x8a,0x00))
a.labelName2:setColor(ccc3(0xff,0x8a,0x00))
local c=lang("translate_979")
a.labelName1:setText(string.format(c,b-1))
a.labelName2:setText(string.format(c,b))
local d=a.heroInfo:getAwakeGift()
a.haveGift=true
local e=g.databaseManager.herogiftReader:getRowById(d)
a.label_unlock:setText(e["name"])
a.label_des:setText(" ")
a.des=e["des"]
local f=a.heroInfo:getShowBaseAttr()
a.attr_add={}
for h=1,4 do
local i=a[string.format("label_attrName%s",h)]
local j=a[string.format("label_attrBefore%s",h)]
local k=a[string.format("label_attrAfter%s",h)]
local l=a[string.format("label_num%s",h)]
local m=f[h]
local n=g.databaseManager.affixReader:getName(m)
local o=a.attr_before[m]
local p=a.attr_after[m]
i:setText(n)
j:setText(o)
k:setText(p)
l:setText(0)
a.attr_add[h]=p-o
end
end
