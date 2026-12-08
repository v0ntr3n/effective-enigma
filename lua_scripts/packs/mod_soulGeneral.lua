local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=
_P.rm local _RS=_P.rs local _RU=_P.ru _R("game/modules/soulGeneral/SoulGeneralAttackBuyPanel",function(...)module(...,_SU
"BasePanel",_PS)function ctor(a,b,c)super.ctor(a)c=c or{}a._sure_back=c["sureCb"]a._left_buy_num=g.databaseManager.vipReader:
getValueByVipAndKey(g.mainData.userdata.vip,"soul_generals_challenge_times")-g.mainData.soulGeneralData.buy_attack_num a:
initLayout()a:updateBuyNum(1)a:setOutSideClose(true)end _B(_M,"initLayout",7717)function updateBuyNum(a,b)a._buy_num=b if a.
_buy_num>a._left_buy_num then a._buy_num=a._left_buy_num end if a._buy_num<0 then a._buy_num=0 end local c=0 local d=g.
mainData.soulGeneralData.buy_attack_num local e=d+1 local f=e+a._buy_num-1 for h=e,f do local i=h i=math.min(i,#g.mainData.
soulGeneralData.config["fight_cost"])c=c+g.mainData.soulGeneralData.config["fight_cost"][i]end a._all_cost=c local j=g.
mainData.userdata:getGoldRecharge()if a._all_cost>j then a._lb_cost:setColor(ccc3(0xff,0x1e,0x1e))else a._lb_cost:setColor(
ccc3(0xff,0xf8,0xd0))end a._lb_num:setText(a._buy_num)a._lb_cost:setText(a._all_cost)end function onButtonConfirm(a)if a.
_buy_num>0 then if a._sure_back then a._sure_back(a._buy_num)end end a:close()end _B(_M,"onButtonChangeNum",1250,
"onButtonCancel",143,"createEventTable",6019,"createTabSound",3834)function getName(a)return g.panelNameConst.
soulGeneralAttackBuyPanel end end)_R("game/modules/soulGeneral/SoulGeneralPanel",function(...)module(...,_SU"BasePanel",_PS)
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"LihuiSprite=_RU"lihui.LihuiSprite"SoulGeneralProxy=_RM
"soulGeneral.SoulGeneralProxy"function ctor(a,b,c)super.ctor(a,b,c)g.assetManager:loadRes("common/liehunshuaxinTX_effect")a.
proxy=SoulGeneralProxy:ins()a.proxy:checkDataAvialable(function()a:initLayout()end)end function initLayout(a)a.panel=g.
baseJsonUI:new("UI_get_spirit_soul_generals")a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.panel:
addTouchBeginSoundMap(a:createTabSound())a.panel_lh=a.panel:getUIByName("Panel_lh")a.label_name=a.panel:getUIByName(
"Label_name")a.listView_reward=a.panel:getUIByName("ListView_reward")a.label_refresh=a.panel:getUIByName("Label_refresh")a.
label_fight=a.panel:getUIByName("Label_fight")a.panel_free=a.panel:getUIByName("Panel_free")a.panel_refresh_cost=a.panel:
getUIByName("Panel_refresh_cost")a.label_refresh_cost=a.panel:getUIByName("Label_refresh_cost")a.label_redRank=a.panel:
getUIByName("Label_redRank")a.image_redRank=a.panel:getUIByName("Image_redRank")a.button_add=a.panel:getUIByName("Button_add"
)a.button_add:setVisible(false)a.panel_effect=a.panel:getUIByName("Panel_effect")a:initCheckBox()a:addResourceUI()a:
updateCurrentId()a:updateRefreshNum()a:updateAttackNum()end function addResourceUI(a,b)a._resourcesUI=ResourcesUI:new()a:
addChild(a._resourcesUI)a._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})end function initCheckBox(a)a.
checkBox_tiaoguo=a.panel:getUIByName("CheckBox_tiaoguo")local function b(b,c)AudioEngine.playEffectByID(g.soundConst.
SOUND_SELECTED)local d=a.checkBox_tiaoguo:getSelectedState()local e=nil if(d==true)then e=1 else e=0 end a.proxy:
sendSetIsSkip(e,function()a:updateCheckBox()end)end a.checkBox_tiaoguo:addEventListenerCheckBox(b)a:updateCheckBox()end
function updateCheckBox(a)a.checkBox_tiaoguo:setSelectedState(g.mainData.soulGeneralData["skip"]==1)end function
updateCurrentId(a)local cid=tonumber(g.mainData.soulGeneralData.current_id)a.record=(cid and g.databaseManager.soulGeneralReader:getRowById(cid))or g.databaseManager.soulGeneralReader:getRowById(g.databaseManager.soulGeneralReader:getAllIds()[1])if not a.record then return end a.label_name:
setText(a.record["name"])local b,c,d=g.qualityColourConst.getColourByQualityId(a.record["quality"])a.label_name:setColor(
ccc3(b,c,d))a:addLihui()a:updateReward()end function updateRefreshNum(a)a.label_refresh:setText(g.mainData.soulGeneralData:
getLastRefreshNum())if(g.mainData.soulGeneralData:isHaveFreeRefreshNum())then a.panel_free:setVisible(true)a.
panel_refresh_cost:setVisible(false)elseif g.mainData.soulGeneralData:isHaveBuyRefreshNum()then a.panel_free:setVisible(false
)a.panel_refresh_cost:setVisible(true)local b=g.mainData.soulGeneralData.buy_refresh_num+1 b=math.min(b,#g.mainData.
soulGeneralData.config["refresh_cost"])a.label_refresh_cost:setText(g.mainData.soulGeneralData.config["refresh_cost"][b])else
a.panel_free:setVisible(false)a.panel_refresh_cost:setVisible(false)end a:updateLabelRedRank()end function
updateLabelRedRank(a)local b=g.mainData.soulGeneralData.free_refresh_num+g.mainData.soulGeneralData.buy_refresh_num local c=g
.mainData.soulGeneralData.config["refresh_count"]local d=nil for e,f in ipairs(c)do if(b<f)then d=f break end end if(d)then a
.image_redRank:setVisible(true)a.label_redRank:setText(string.format(lang("translate_1652"),d-b))else a.image_redRank:
setVisible(false)end end function updateAttackNum(a)a.label_fight:setText(g.mainData.soulGeneralData:getLastfreeAttackNum())
end function addLihui(a)a:removeLihui()a.armature=LihuiSprite:new()a.armature:setId(a.record["spine_id"])a.armature:setScale(
a.record["size"])a.panel_lh:addChild(a.armature)end function removeLihui(a)if(a.armature)then a.armature:dispose()if a.
armature:getParent()then a.armature:removeFromParentAndCleanup(true)end end a.armature=nil end function updateReward(a)a.
listView_reward:removeAllItems()local b=g.mainData.userdata.currentConfig["soul_generals_level"]local c={}for d,e in ipairs(b
)do if g.mainData.userdata.level>=e[1]and g.mainData.userdata.level<=e[2]then c=a.record["show_drops"..d]break end end for f,
h in ipairs(c)do local i=g.priceIconFactory:createIconByTable(h,g.priceTypeConst.TYPE_4,false,g.priceTypeConst.
TIPS_TYPE_CLICK,false,true,nil,g.soundConst.SOUND_CHAT_SEND_BTN)i:setAnchorPoint(CCPoint(0.5,0.5))a.listView_reward:
pushBackCustomItem(i)end end function createTabSound(a)local b={}b["Button_return"]=g.soundConst.SOUND_UI_NORMAL_BACK b[
"Button_refresh"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_add"]=g.soundConst.SOUND_UI_NORMAL_BACK b["Button_fight"]=50
return b end function createEventTable(a)local b={}b["Button_return"]=function()a:close()end b["Button_refresh"]=function()a:
onButtonRefresh()end b["Button_add"]=function()a:onButtonAdd()end b["Button_fight"]=function()a:onButtonFight()end return b
end function onButtonFight(a)local b=function()a:updateCurrentId()a:updateAttackNum()end a.proxy:sendAttack(b)end function
onButtonAdd(a)local b=function()a:updateAttackNum()end g.moduleManager.open(g.panelNameConst.soulGeneralAttackBuyPanel,{
sureCb=function(c)a.proxy:sendBuyAttackNum(c,b)end})end function checkRefresh(a)local b=function()a:updateCurrentId()a:
updateRefreshNum()g.uiEffectUtil:playArmature("liehunshuaxinTX_effect","liehunshuaxinTX_effect",ccp(0,0),0,a.panel_effect)
AudioEngine.playEffectByID(437)end if(g.mainData.soulGeneralData:isHaveFreeRefreshNum())then a.proxy:sendRefresh(true,b)
elseif(g.mainData.soulGeneralData:isHaveBuyRefreshNum())then local c=g.mainData.soulGeneralData.buy_refresh_num+1 c=math.min(
c,#g.mainData.soulGeneralData.config["refresh_cost"])local d={g.priceTypeConst.GOLD,0,g.mainData.soulGeneralData.config[
"refresh_cost"][c]}if g.costManager:isCostEnough(d,true)then if(a.proxy.isQuickRefresh)then a.proxy:sendRefresh(false,b,d)
else local e={sureCb=function()a.proxy:sendRefresh(false,b,d)end,tip1=string.format(lang("translate_1653"),d[3]),spendNum=d[3
],bCheck=false,checkCb=function(b)a.proxy.isQuickRefresh=b end,checkStr=lang("ui_190")}g.moduleManager.open(g.panelNameConst.
spendGoldNewPanel,e)end end else g.alertSuspend:showAlert(lang("translate_1654"))end end function checkQuality(a,b)if a.
record["quality"]>=g.mainData.soulGeneralData.config["refresh_alert_quality"]then local c={cancelCb=nil,sureCb=b,tip1=lang(
"translate_1706"),tip2=nil,spendNum=0,title=lang("friend_20"),cancelBtnText=lang("friend_19"),sureBtnText=lang("ui_167")}g.
moduleManager.open(g.panelNameConst.spendGoldPanel,c)else b()end end function onButtonRefresh(a)a:checkQuality(function()a:
checkRefresh()end)end function clear(a)g.assetManager:removeRes("common/liehunshuaxinTX_effect")a:removeLihui()if(a.
_resourcesUI)then a._resourcesUI:dispose()a._resourcesUI=nil end end function getName(a)return g.panelNameConst.
soulGeneralPanel end end)_R("game/modules/soulGeneral/SoulGeneralProxy",function(...)module(...,_SC"BaseProxy",_PS)
CopyAccountDto=_RS"copy.CopyAccountDto"FightProxy=require"game.battle.fight.FightProxy"_B(_M,"ins",951,"ctor",223)function
sendRefresh(a,b,c,d)local e=function(e,f)a:onRefresh(e,f,b,c,d)end g.network:sendMsg("soulGeneral.refresh",e)end function
onRefresh(a,b,c,d,e,f)g.mainData.soulGeneralData.current_id=b.newId if d then g.mainData.soulGeneralData.free_refresh_num=g.
mainData.soulGeneralData.free_refresh_num+1 else g.mainData.soulGeneralData.buy_refresh_num=g.mainData.soulGeneralData.
buy_refresh_num+1 g.costManager:spend(f)end if e then e()end end function sendAttack(a,b)if g.mainData.soulGeneralData:
getLastfreeAttackNum()<=0 then g.alertSuspend:showAlert(lang"translate_1651")return end local c=g.mainData.soulGeneralData.
current_id local d=function(c,d)a:onAttack(c,d,b)end g.network:sendMsg("soulGeneral.attack",d,{c})end function onAttack(a,b,c
,d)FightProxy:ins():clearData()FightProxy:ins():decodeFightReport(b.record)if g.mainData.soulGeneralData.skip==1 then if b.
state==1 then a:onAttackSuccess(b.drop,true)else a:onAttackFail(true)end else g.battleManager:creatFight(g.fightConst.
SOUL_GENERAL_FIGHT,{successCb=function()a:onAttackSuccess(b.drop)end,failCb=function()a:onAttackFail()end})end if b.state==1
then g.mainData.soulGeneralData.attack_num=g.mainData.soulGeneralData.attack_num+1 g.mainData.soulGeneralData.current_id=b.
curId if d then d()end end end function sendBuyAttackNum(a,b,c)if g.mainData.soulGeneralData.buy_attack_num+b>g.
databaseManager.vipReader:getValueByVipAndKey(g.mainData.userdata.vip,"soul_generals_challenge_times")then g.alertSuspend:
showAlert(lang"qw_18")return end local d=0 for e=1,b do local f=g.mainData.soulGeneralData.buy_attack_num+e f=math.min(f,#g.
mainData.soulGeneralData.config.fight_cost)d=d+g.mainData.soulGeneralData.config.fight_cost[f]end local h={g.priceTypeConst.
GOLD,0,d}if g.costManager:isCostEnough(h,true)==false then return end local i=function(b,d)a:onBuyAttackNum(b,d,h,c)end g.
network:sendMsg("soulGeneral.buyAttackNum",i,{b})end function onBuyAttackNum(a,b,c,d,e)if b=="ok"then g.mainData.
soulGeneralData.buy_attack_num=g.mainData.soulGeneralData.buy_attack_num+c[1]g.costManager:spend(d)if e then e()end end end
function sendSetIsSkip(a,b,c)local d=g.mainData.soulGeneralData.config.soul_generals_jump_vip if false and d>g.mainData.
userdata.vip then g.alertSuspend:showAlert(string.format(lang"translate_1571",d))if c then c()end return end g.network:
sendMsg("soulGeneral.setIsSkip",function(d,e)a:onSetIsSkip(d,e,b,c)end,{b})end function onSetIsSkip(a,b,c,d,e)if b=="ok"then
g.mainData.soulGeneralData.skip=d if e then e()end end end function onAttackSuccess(a,b,c)local d=FightProxy:ins():
getUserInfo()local e=CopyAccountDto:new()e.type=CopyAccountDto.TYPE_SOUL_GENERAL local f={}if b.item then for h,i in pairs(b.
item)do table.insert(f,{4,tonumber(h),i})end end e.drop=f e.myInfo={name=d["1"].uname,fc=d["1"].fight_force}e.isHideShowData=
true if c then e.backCb=function()g.moduleManager.close(g.panelNameConst.copySuccessPanel)end else e.backCb=function()g.
moduleManager.backScene()end end g.moduleManager.open(g.panelNameConst.copySuccessPanel,{dto=e})end function onAttackFail(a,b
)local c=FightProxy:ins():getUserInfo()local d=CopyAccountDto:new()d.type=CopyAccountDto.TYPE_COPY d.isHideShowData=true d.
isHideReplay=true d.isHideLinkListMotion=true if b then d.backCb=function()g.moduleManager.close(g.panelNameConst.
copyFailPanel)end else d.backCb=function()g.moduleManager.backScene()end end g.moduleManager.open(g.panelNameConst.
copyFailPanel,{dto=d})end function essentialData(a)return{g.mainData.soulGeneralData}end end)
