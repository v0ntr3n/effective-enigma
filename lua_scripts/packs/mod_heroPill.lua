local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/heroPill/main/HeroPillOkPanel",function(...) module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)
HeroPillUtil=_RM"heroPill.main.HeroPillUtil"
function parseArgs(a,b)
a.heroInfo=b["heroInfo"]
a._closeCb=b["cb"]
local c=g.mainData.userdata.currentConfig["pill_number"][2]
a.attr_before=HeroPillUtil:getAttr(a.heroInfo,a.heroInfo.pill_rank-1,c-1)
a.attr_after=HeroPillUtil:getAttr(a.heroInfo)
end
function getPillName(a,b)
local c=a.heroInfo["record"]["pill_cost_id"][b]
local d=g.databaseManager.heroPillUpReader:getRowById(c)
return d["name"]
end
function updateValue(a)
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_tupochenggong"))
local b=a.heroInfo["pill_rank"]
a.labelName1:setColor(ccc3(0xff,0x8a,0x00))
a.labelName2:setColor(ccc3(0xff,0x8a,0x00))
a.labelName1:setText(a:getPillName(a.heroInfo.pill_level_index-1))
a.labelName2:setText(a:getPillName(a.heroInfo.pill_level_index))
local c=a.heroInfo:getPillGift()
a.haveGift=true
local d=g.databaseManager.herogiftReader:getRowById(c)
a.label_unlock:setText(d["name"])
a.label_des:setText(" ")
a.des=d["des"]
a.attr_add={}
local e=a.heroInfo:getShowBaseAttr()
for f=1,4 do
local h=a[string.format("label_attrName%s",f)]
local i=a[string.format("label_attrBefore%s",f)]
local j=a[string.format("label_attrAfter%s",f)]
local k=a[string.format("label_num%s",f)]
local l=a[string.format("image_point%s",f)]
local m=a[string.format("image_add%s",f)]
local n=e[f]
local o=g.databaseManager.affixReader:getName(n)
local p=HeroPillUtil:getFinalAttrByKey(a.attr_before,n)
local q=HeroPillUtil:getFinalAttrByKey(a.attr_after,n)
if p then
local r=p
local s=q
h:setText(o)
i:setText(r)
j:setText(s)
k:setText(0)
a.attr_add[f]=s-r
l:setVisible(true)
m:setVisible(true)
else
h:setText("")
i:setText("")
j:setText("")
k:setText("")
l:setVisible(false)
m:setVisible(false)
end
end
end
function close(a)a._closeCb()super.close(a)end
function getName(a)return g.panelNameConst.heroPillOkPanel end end)
_R("game/modules/heroPill/main/HeroPillPanel",function(...) module(...,_SU"BasePanel",_PS)HeroPillProxy=_RM"heroPill.main.HeroPillProxy"PillSlotCell=_RM"heroPill.main.component.PillSlotCell"HeroPillUtil=_RM"heroPill.main.HeroPillUtil"PillLevelItem=_RM"heroPill.main.component.PillLevelItem"HeroPillRotateItem=_RM"heroPill.main.HeroPillRotateItem"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"LihuiSprite=require"ui.lihui.LihuiSprite"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"FormationTipUtil=_RM"heroFormation.FormationTipUtil"UIEffectUtil=require"ui.UIEffectUtil"BaseRotateList=require"ui.rotateList.BaseRotateList"
function dispose(a)a:removeNote()a:removeRes()if a._effect_util then a._effect_util:dispose()a._effect_util=nil end if a._listViewAdapter then a._listViewAdapter:dispose()a._listViewAdapter=nil end if a._astrolabeListItemAdapter then a._astrolabeListItemAdapter:dispose()a._astrolabeListItemAdapter=nil end a:removeLihuiSprite()a:removePillArmature()a.select_level=nil super.dispose(a)sendNotification(g.noteConst.HERO_PILL_CLOSE)end
_B(_M,"regNote",1430,"removeNote",841)
function loadRes(a)g.assetManager:loadRes"common/UI_shenqibaoshixiangqianiTX_baodian"g.assetManager:loadRes"common/UI_shenqibaoshixiangqianiTX_xunhuan"g.assetManager:loadRes"common/UI_renwushengjinTX_xingxing"g.assetManager:loadRes"common/liantiTX_dazuo"g.assetManager:loadRes"heroStar/tishidianliang"end
function removeRes(a)g.assetManager:removeRes"common/UI_shenqibaoshixiangqianiTX_baodian"g.assetManager:removeRes"common/UI_shenqibaoshixiangqianiTX_xunhuan"g.assetManager:removeRes"common/UI_renwushengjinTX_xingxing"g.assetManager:removeRes"common/liantiTX_dazuo"g.assetManager:removeRes"heroStar/tishidianliang"end
function ctor(a,b,c)super.ctor(a,b,c)a.heroInfo=c a.select_level=a.heroInfo.pill_level+1 a._proxy=HeroPillProxy:ins()a._proxy:checkDataAvialable(function(...)a:dataReady()end)end
function dataReady(a)a:regNote()a:loadRes()a:initLayout()a:addResourceUI()a:updateLevelItem()a:updateListView()a:updateValue()a:updatePillMaxShow()end
function initLayout(a)a._panel=g.baseJsonUI:new"UI_pill_main"a:addWidget(a._panel)a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:createTabSound())a._panel_hero=a._panel:getUIByName"Panel_wujianglihui"a._lb_heroname=a._panel:getUIByName"Label_heroname"a.label_level_before=a._panel:getUIByName"Label_level_before"a.label_condition=a._panel:getUIByName"Label_upgrade_condition"a.label_gift_name=a._panel:getUIByName"Label_gift_name"a.label_gift_des=a._panel:getUIByName"Label_gift_des"a.panel_breach_gift=a._panel:getUIByName"Panel_breach_gift"a.panel_attr_after=a._panel:getUIByName"Panel_attr_after"a.panel_cost1=a._panel:getUIByName"Panel_cost_1"a.img_item1=a._panel:getUIByName"Image_hero1"a.lb_item_have1=a._panel:getUIByName"Label_hero_have1"a.lb_item_need1=a._panel:getUIByName"Label_hero_need1"a.panel_cost2=a._panel:getUIByName"Panel_cost_2"a.img_hero2=a._panel:getUIByName"Image_hero2"a.lb_hero_have2=a._panel:getUIByName"Label_hero_have2"a.lb_hero_need2=a._panel:getUIByName"Label_hero_need2"a.img_item2=a._panel:getUIByName"Image_item2"a.lb_item_have2=a._panel:getUIByName"Label_item_have2"a.lb_item_need2=a._panel:getUIByName"Label_item_need2"a.img_red=a._panel:getUIByName"Image_red"a.bt_breach=a._panel:getUIByName"Button_breach"a.img_red_add=a._panel:getUIByName"Image_add_red"a.bt_add=a._panel:getUIByName"Button_add"a.listview=a._panel:getUIByName"ListView_item"a.panel_level=a._panel:getUIByName"Panel_eight"for b=1,5 do a["panel_up_level"..b]=a._panel:getUIByName("Panel_eight"..b)end a.image_eight=a._panel:getUIByName"Image_eight"for c=1,4 do a["label_attr_name"..c]=a._panel:getUIByName("Label_attr_name"..c)a["label_attr_before"..c]=a._panel:getUIByName("Label_attr_before"..c)a["label_attr_after"..c]=a._panel:getUIByName("Label_attr_after"..c)end for d=1,5 do a["image_rank"..d]=a._panel:getUIByName("Image_stone"..d)a["panel_rank"..d]=a._panel:getUIByName("Panel_effect"..d)a["image_rank"..d]:setVisible(false)a["panel_rank"..d]:setVisible(false)end for e=1,5 do local f=PillLevelItem:new()a["panel_up_level"..e]:addChild(f,0)a["item_level"..e]=f end a.img_pill=a._panel:getUIByName"Image_pill"a.panel_slide=a._panel:getUIByName"Panel_slide"a._effect_util=ArmSucessEffectUtil:new()a._effect_util:regPanel(a._panel)a.listview_x=a.listview:getPositionX()a.listview_y=a.listview:getPositionY()a._listViewAdapter=ListViewWithBaseCellAdapter:new()a._listViewAdapter:regUI(a.listview,PillSlotCell,85,15,1,0,0)a.img_red:setVisible(a._proxy:isCanPillLevelUp(a.heroInfo))a.img_red_add:setVisible(a._proxy:isCanAddPillOneKey(a.heroInfo)==true)end
function showFinished(a)super.showFinished(a)a:initRotateList()a:addPillArmature()a:updatePill()end
function initRotateList(a)local b=g.mainData.userdata.currentConfig.pill_number local c=b[1]a._astrolabeListItemAdapter=BaseRotateList:new(a:getTouchPriority()-1,{240,125,350,350})a.panel_slide:addChild(a._astrolabeListItemAdapter)a._astrolabeListItemAdapter:setScrollingScale(.6,1)a._astrolabeListItemAdapter:setScrollingReSpeed(10)a._astrolabeListItemAdapter:setScrollingMoveMultipleAngle(true)a._astrolabeListItemAdapter:setIsCirculation(true)a._astrolabeListItemAdapter:regUI(HeroPillRotateItem,360/c,220,80)local d={}for e=1,c do table.insert(d,{rank=e,heroInfo=a.heroInfo})end a._astrolabeListItemAdapter:resetData(d)a._astrolabeListItemAdapter:jumpToIndex(math.min(a.heroInfo.pill_rank+1,c))end
function addPillArmature(a)if a.pillArmature==nil then a.pillArmature=CCArmature:create"liantiTX_dazuo"local b=Layout:create()a.pillArmature:setPositionY(a.pillArmature:getPositionY()+160)b:addNode(a.pillArmature)UIEffectUtil:playFloat(a.pillArmature,ccp(0,-10),ccp(0,10),1)a._astrolabeListItemAdapter:insertFixedCell(b)end end
function removePillArmature(a)if a.pillArmature then a.pillArmature:removeFromParentAndCleanup(true)a.pillArmature=nil end end
function updatePill(a)local b=a.heroInfo.pill_rank if b>0 then a.img_pill:setVisible(true)local c=g.resPathConst.Icon..a.heroInfo:getCurrentPillImagePath()a.img_pill:loadTexture(c)else a.img_pill:setVisible(false)end if b>5 then b=5 end a.pillArmature:getAnimation():playWithIndex(b)end
function addResourceUI(a,b)if a._resourcesUI==nil then a._resourcesUI=ResourcesUI:new()a:addChild(a._resourcesUI)a._resourcesUI:regInfo{g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,{g.priceTypeConst.ITEM,10029}}end end
function addLihuiSprite(a)a.armature=LihuiSprite:new()a.armature:addFazhen()a.armature.fazhen:setPosition(ccp(0,29))a.armature:setId(a.heroInfo:getLihuiId())a.armature:setPositionY(-20)a.armature:setScale(.8)a._panel_hero:addChild(a.armature)end
_B(_M,"removeLihuiSprite",4263)
function playUpLevelEffect(a,b)FormationTipUtil:showFcTip()a:setCanOperate(true)if b then b()end if true then return end end
function showRotateItemOK(a,b,c)local d=g.resPathConst.PublicSource.."bg/".."public_bg_lianti_ball2.png"a.image_eight:loadTexture(d)local e=g.mainData.userdata.currentConfig.pill_number for f=1,e[1]do local h=a._astrolabeListItemAdapter:getCellByIndex(f)if h then h:updateState(b>=f)end end a._astrolabeListItemAdapter:jumpToIndex(math.min(b+1,e[1]))a:setCanOperate(true)if c then c()end end
function onScrollFinish(a,b,c)local d=a._astrolabeListItemAdapter:getCellByIndex(b)local e=g.mainData.userdata.currentConfig.pill_number local f=function()for f=1,e[1]do local g=a._astrolabeListItemAdapter:getCellByIndex(f)g:updateState(b>=f)end AudioEngine.playEffectByID(507)UIEffectUtil:delayDoCallback(d,6,function()if c then c()end end)end local h="UI_shenqibaoshixiangqianiTX_baodian"AudioEngine.playEffectByID(541)UIEffectUtil:playArmatureOnce(h,h,ccp(0,0),1,d,nil,f)end
function playUpRankEffect(a,b)a:showRotateItemOK(a.heroInfo.pill_rank,b)end
function updateListView(a)local b=a:getPillData()a._listViewAdapter:resetData(b)a:setListViewPos(b)end
function getPillData(a)local b={}if a.heroInfo:isPillMax()then return b end local c=g.mainData.userdata.currentConfig.pill_number local d=a.heroInfo.pill_rank*c[2]+a.select_level local e=a.heroInfo.record.pill_cost_id[d]local f=g.databaseManager.heroPillUpReader:getRowById(e)for h,i in ipairs(f.cost_item)do table.insert(b,{cost_item=i,heroInfo=a.heroInfo,isShow=not(a.select_level==a.heroInfo.pill_level+1)})end return b end
function setListViewPos(a,b)if#b<5 then a.listview:setPositionX(a.listview_x+(a.listview:getSize().width-(85+20)*#b)/2)a.listview:setPositionY(a.listview_y-(a.listview:getSize().height-85)/2)else a.listview:setPosition(ccp(a.listview_x,a.listview_y))end end
function updateLevelItem(a)if a.heroInfo:isPillMax()then a.panel_level:setVisible(false)return else a.panel_level:setVisible(true)end local b=g.mainData.userdata.currentConfig.pill_number local c=a.heroInfo.record.pill_cost_id local d=(a.heroInfo.pill_rank)*b[2]for e=1,5 do local f=a["item_level"..e]local h=c[d+e]local i=g.databaseManager.heroPillUpReader:getRowById(h)if e<=a.heroInfo.pill_level then f:setImageBallGray(false)f:setData({},e)else if e==a.select_level then local j=i.level_attr f:setData(j,e)f:setImageBallGray(true)else f:setData({},e)f:setImageBallGray(true)end end end local k=g.resPathConst.PublicSource.."bg/".."public_bg_lianti_ball.png"a.image_eight:loadTexture(k)end
function updateValue(a)a._lb_heroname:setText(a.heroInfo:getName())local b=ccc3(g.qualityColourConst.getColourByQualityId(a.heroInfo.record.init_quality))a._lb_heroname:setColor(b)a.label_level_before:setText(a.heroInfo:getPillNameByIndex(a.select_level))a:updateHeroHeadIcon()a:updateAttrValue()a:updateDes()a:updateGift()end
function updateAttrValue(a)local b=HeroPillUtil:getAttr(a.heroInfo)local c local d=(a.select_level==a.heroInfo.pill_level+1)if d then c=HeroPillUtil:getPillItemAttr(a.heroInfo)else c=HeroPillUtil:getAttr(a.heroInfo,a.heroInfo.pill_rank,a.select_level)end local e=a.heroInfo:getShowBaseAttr()for f=1,4 do local h=a._panel:getUIByName("Image_jiantou2_"..f)local i=e[f]local j=g.databaseManager.affixReader:getName(i)local k=HeroPillUtil:getFinalAttrByKey(b,i)local l=HeroPillUtil:getFinalAttrByKey(c,i)if k then a["label_attr_name"..f]:setText(j)a["label_attr_before"..f]:setText(k)if l>0 then if d then a["label_attr_after"..f]:setText(l)else a["label_attr_after"..f]:setText(l-k)end h:setVisible(true)else a["label_attr_after"..f]:setText""h:setVisible(false)end else a["label_attr_name"..f]:setText""a["label_attr_before"..f]:setText""a["label_attr_after"..f]:setText""h:setVisible(false)end end end
function updateHeroHeadIcon(a)a.panel_cost1:setVisible(false)a.panel_cost2:setVisible(false)if a.heroInfo:isPillMax()then return end local b=g.mainData.userdata.currentConfig.pill_number local c=a.heroInfo.pill_rank*b[2]+a.select_level local d=a.heroInfo.record.pill_cost_id[c]local e=g.databaseManager.heroPillUpReader:getRowById(d)local f=e.level_cost[1]local h=a.heroInfo.record.pill_cost_hero_number[a.heroInfo.pill_rank+1]if a.select_level==b[2]then local i=a.heroInfo.record.pill_cost_hero_id local j=g.mainData.herosData:getProgressHeroNum(i)if f and h>0 then a.panel_cost2:setVisible(true)a:addHeroHeadIcon(i,a.img_hero2)a.lb_hero_have2:setText(j)a.lb_hero_need2:setText(string.format("/%s",h))a:addItemIcon(f[2],a.img_item2)a.lb_item_have2:setText(g.mainData.bagData:getNumByTempId(f[2]))a.lb_item_need2:setText(string.format("/%s",f[3]))elseif a.heroInfo.isProtagonist then a.panel_cost2:setVisible(true)local k=a.heroInfo.record.pill_cost_item_number[a.heroInfo.pill_rank+1]local l=a.heroInfo.record.pill_cost_item_id a:addHeroHeadIcon(l[1],a.img_hero2,true)a.lb_hero_have2:setText(g.mainData.bagData:getNumByTempId(l[1]))a.lb_hero_need2:setText(string.format("/%s",k[1]))a:addItemIcon(l[2],a.img_item2)a.lb_item_have2:setText(g.mainData.bagData:getNumByTempId(l[2]))a.lb_item_need2:setText(string.format("/%s",k[2]))else if i then a.panel_cost1:setVisible(true)a:addHeroHeadIcon(i,a.img_item1)a.lb_item_have1:setText(j)a.lb_item_need1:setText(string.format("/%s",h))end end if a.heroInfo.record.pill_cost_new_item_number and#a.heroInfo.record.pill_cost_new_item_number>0 then local m=a.heroInfo.record.pill_cost_new_item_number[a.heroInfo.pill_rank+1]if f and h>0 then a.panel_cost2:setVisible(true)a.panel_cost1:setVisible(false)a:addHeroHeadIcon(f[2],a.img_hero2,true)a.lb_hero_have2:setText(g.mainData.bagData:getNumByTempId(itemIds[2]))a.lb_hero_need2:setText(string.format("/%s",itemNums[3]))a:addItemIcon(m[1],a.img_hero2)a.lb_hero_have2:setText(g.mainData.bagData:getNumByTempId(m[1]))a.lb_hero_need2:setText(string.format("/%s",m[2]))else a.panel_cost1:setVisible(true)a.panel_cost2:setVisible(false)a:addItemIcon(m[1],a.img_item1)a.lb_item_have1:setText(g.mainData.bagData:getNumByTempId(m[1]))a.lb_item_need1:setText(string.format("/%s",m[2]))end end else a.panel_cost1:setVisible(true)a:addItemIcon(f[2],a.img_item1)a.lb_item_have1:setText(g.mainData.bagData:getNumByTempId(f[2]))a.lb_item_need1:setText(string.format("/%s",f[3]))end end
function addHeroHeadIcon(a,b,c,d)if a.heroIcon then a.heroIcon:removeFromParentAndCleanup(true)a.heroIcon=nil end if d then a.heroIcon=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,b,1,g.priceTypeConst.TYPE_4,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)else a.heroIcon=g.priceIconFactory:createIconById(g.priceTypeConst.HERO,b,1,g.priceTypeConst.TYPE_4,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)end c:addChild(a.heroIcon)end
function addItemIcon(a,b,c)if a.itemIcon then a.itemIcon:removeFromParentAndCleanup(true)a.itemIcon=nil end a.itemIcon=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,b,1,g.priceTypeConst.TYPE_4,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)c:addChild(a.itemIcon)end
_B(_M,"updateDes",2)
function updateGift(a)if a.heroInfo:isPillMax()then a.panel_breach_gift:setVisible(false)return end local b,c=a.heroInfo:getNextPillGift()if b then local d=g.databaseManager.herogiftReader:getRowById(b)a.panel_breach_gift:setVisible(true)a.label_gift_name:setText(string.format(lang"translate_2070",d.name,c))a.label_gift_des:setText(d.des)else a.panel_breach_gift:setVisible(false)end end
function onBagChange(a)a:updateListView()a:updateValue()a:updatePillMaxShow()end
function updatePillMaxShow(a)if a.heroInfo:isPillMax()then a._panel:getUIByName"Label_2":setVisible(false)a._panel:getUIByName"Label_2_0":setVisible(false)a.img_red:setVisible(false)a.img_red_add:setVisible(false)a.bt_breach:setVisible(false)a.bt_add:setVisible(false)return else a._panel:getUIByName"Label_2":setVisible(true)a._panel:getUIByName"Label_2_0":setVisible(true)a.img_red:setVisible(true)a.bt_breach:setVisible(not a._proxy:isCanAddPillOneKey(a.heroInfo))a.bt_add:setVisible((a._proxy:isCanAddPillOneKey(a.heroInfo)))end a.img_red:setVisible(a._proxy:isCanPillLevelUp(a.heroInfo))a.img_red_add:setVisible((a._proxy:isCanAddPillOneKey(a.heroInfo)))end
function onBreach(a)if a.heroInfo:isPillMax()then return end local b=g.mainData.userdata.currentConfig.pill_number local c=function(c)a:setCanOperate(true)if c then a.select_level=a.heroInfo.pill_level+1 a:playUpRankEffect(function()local c=function()a:updatePill()a:updateListView()a:updateValue()a:updateLevelItem()a:updatePillMaxShow()FormationTipUtil:showFcTip()a._astrolabeListItemAdapter:jumpToIndex(math.min(a.heroInfo.pill_rank+1,b[1]))end g.moduleManager.open(g.panelNameConst.heroPillOkPanel,{heroInfo=a.heroInfo,cb=c})end)else a.select_level=a.heroInfo.pill_level+1 g.alertSuspend:showAlert(lang"translate_1445")a:playUpLevelEffect(function()a:updateListView()a:updateValue()a:updateLevelItem()FormationTipUtil:showFcTip()end)end end if a._proxy:pillLevelUp(a.heroInfo,c)then a:setCanOperate(false)end end
function onPillOneKey(a)local b=function()a:updatePill()a:updateListView()a:updateValue()a:updateLevelItem()a:updatePillMaxShow()FormationTipUtil:showFcTip()end a._proxy:addPillOneKey(a.heroInfo,b)end
function setCanOperate(a,b)b=true a.bt_breach:setTouchEnabled(b)a.bt_add:setTouchEnabled(b)a._astrolabeListItemAdapter:setTouchEnabled(b)for c=1,5 do a["panel_touch"..c]=a._panel:getUIByName("Panel_touch"..c)a["panel_touch"..c]:setTouchEnabled(b)end end
function _freshDataView(a)a.select_level=a.heroInfo.pill_level+1 a:updatePill()a:updateListView()a:updateValue()a:updateLevelItem()a:updatePillMaxShow()FormationTipUtil:showFcTip()local b=g.mainData.userdata.currentConfig.pill_number for c=1,b[1]do local d=a._astrolabeListItemAdapter:getCellByIndex(c)d:updateState()end a._astrolabeListItemAdapter:jumpToIndex(1)a:updateButton()end
function _resetBtnHandler(a)a._proxy:heroPillReset(a.heroInfo,function()a:_freshDataView()end)end
function createEventTable(a)local b={}b.Button_back=function()a:close()end b.Button_breach=function()a:onBreach()end b.Button_add=function()a:onPillOneKey()end for c=1,5 do b["Panel_touch"..c]=function()a:onPanelLevel(c)end end b.Button_reset=function()a:_resetBtnHandler()end return b end
function createTabSound(a)local b={}b.Button_back=g.soundConst.SOUND_UI_NORMAL_BACK b.Button_breach=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_add=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function onPanelLevel(a,b)if a.heroInfo.pill_level>=b then return end a.select_level=b a:updateValue()a:updateLevelItem()a:updateListView()a:updateButton()end
function updateButton(a)a.bt_breach:setVisible(not a._proxy:isCanAddPillOneKey(a.heroInfo))a.bt_add:setVisible((a._proxy:isCanAddPillOneKey(a.heroInfo)))if a.select_level==a.heroInfo.pill_level+1 then a.bt_breach:setTouchEnabled(true)g.util:shader(a.bt_breach,0,true)a.bt_add:setTouchEnabled(true)g.util:shader(a.bt_add,0,true)else a.bt_breach:setTouchEnabled(false)g.util:shader(a.bt_breach,1,true)a.bt_add:setTouchEnabled(false)g.util:shader(a.bt_add,1,true)end end
function getName(a)return g.panelNameConst.heroPillPanel end end)
_R("game/modules/heroPill/main/HeroPillProxy",function(...) module(...,_SC"BaseProxy",_PS)
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_ins=nil
_B(_M,"ins",951,"ctor",223,"essentialData",37)
function checkRedPoint(a,b)
if(#b.record["pill_cost_id"]==0)then
return false
end
if(b:isPillMax())then
return false
end
local c=b.record["pill_cost_id"][b["pill_level_index"]+1]
local d=g.databaseManager.heroPillUpReader:getRowById(c)
local e=d["cost_item"]
for f,h in ipairs(e)do
if not b:checkPillByPos(f)then
if a:isCanAddPillByPos(b,f)then
return true
end
if a:isCanComposPillByTid(b,h[1])then
return true
end
end
end
if a:isCanPillLevelUp(b)then
return true
end
return false
end
function checkCanAddPillOneKey(a,b)
local c=b.record["pill_cost_id"][b["pill_level_index"]+1]
local d=g.databaseManager.heroPillUpReader:getRowById(c)
local e=d["cost_item"]
if(#b.addPills==#e)then
return false
end
return true
end
function isCanPillLevelUp(a,b,c)
if(b:isPillMax())then
return false
end
local d=b.record["pill_cost_id"][b["pill_level_index"]+1]
local e=g.databaseManager.heroPillUpReader:getRowById(d)
local f=e["cost_item"]
if not(#b.addPills==#f)then
if c then
g.alertSuspend:showAlert(lang("translate_2068"))
end
return false
end
local h=e["level_cost"][1]
if h and h[3]>g.mainData.bagData:getNumByTempId(h[2])then
if c then
local i=g.itemFactory:getRecord(h[2])["name"]
g.alertSuspend:showAlert(string.format(lang("translate_1347"),i))
end
return false
end
local j=b:isPillRankUpState()
if j then
if b.isProtagonist then
local k=b.record["pill_cost_item_id"]
local l=b.record["pill_cost_item_number"][b.pill_rank+1]
if l[1]and l[1]>g.mainData.bagData:getNumByTempId(k[1])then
if c then
local m=g.itemFactory:getRecord(k[1])["name"]
g.alertSuspend:showAlert(string.format(lang("translate_1347"),m))
end
return false
end
if l[2]and l[2]>g.mainData.bagData:getNumByTempId(k[2])then
if c then
local n=g.itemFactory:getRecord(k[2])["name"]
g.alertSuspend:showAlert(string.format(lang("translate_1347"),n))
end
return false
end
end
local o=b.record["pill_cost_hero_id"]
local p=b.record["pill_cost_hero_number"][b.pill_rank+1]
if o and p then
local q=g.mainData.herosData:getProgressHeroNum(o)
if q and q<p then
if c then
g.alertSuspend:showAlert(lang("translate_2069"))
end
return false
end
end
if b.record["pill_cost_new_item_number"]and#b.record["pill_cost_new_item_number"]>0 then
local r=b.record["pill_cost_new_item_number"][b.pill_rank+1]
if r[2]>g.mainData.bagData:getNumByTempId(r[1])then
if c then
local s=g.itemFactory:getRecord(r[1])["name"]
g.alertSuspend:showAlert(string.format(lang("translate_1347"),s))
end
return false
end
end
end
return true
end
function pillLevelUp(a,b,c)
if a:isCanPillLevelUp(b,true)then
g.network:sendMsg("heroPill.promote",function(d,e)a:onPillLevelUp(d,b,c)end,{b.hid})
return true
end
end
function onPillLevelUp(a,b,c,d)
if next(b)then
local e=c:isPillRankUpState()
c:heroPillUp(e)
g.mainData.herosData:delHeroInfo(b)
if d then
d(e)
end
else
local f=c:isPillRankUpState()
c:heroPillUp(f)
if d then
d(f)
end
end
end
function isCanAddPillByPos(a,b,c,d)
if(b:isPillMax())then
return false
end
local e=b.record["pill_cost_id"][b["pill_level_index"]+1]
local f=g.databaseManager.heroPillUpReader:getRowById(e)
local h=f["cost_item"][c]
local i=g.mainData.bagData:getNumByTempId(h[1])
if h[2]>i then
if d then
local j=g.itemFactory:getRecord(h[1])["name"]
g.alertSuspend:showAlert(string.format(lang("translate_1347"),j))
end
return false
end
return true
end
function isCanAddPillMultiByPos(a,b,c,d)
local e=b.record["pill_cost_id"][b["pill_level_index"]+1]
local f=g.databaseManager.heroPillUpReader:getRowById(e)
local h=f["cost_item"][c]
local i=h[1]
local j=h[2]+(d[i]or 0)
local k=g.mainData.bagData:getNumByTempId(i)
if j>k then
return false
end
d[i]=j
return true
end
function isCanAddPillOneKey(a,b)
if(#b.record["pill_cost_id"]==0)then
return false
end
if(b:isPillMax())then
return false
end
local c=b.record["pill_cost_id"][b["pill_level_index"]+1]
local d=g.databaseManager.heroPillUpReader:getRowById(c)
local e=d["cost_item"]
local f=false
local h={}
local i={}
for j,k in ipairs(e)do
if not b:checkPillByPos(j)then
if a:isCanAddPillMultiByPos(b,j,i)then
f=true
table.insert(h,j)
end
end
end
return f,h
end
function addPill(a,b,c,d)
local e=b.hid
local f=c.pos
if a:isCanAddPillByPos(b,f,true)then
g.network:sendMsg("heroPill.inlay",function(c,e)a:onAddPill(c,e,b,d)end,{e,f})
end
end
function addPillOneKey(a,b,c)
local d=b.hid
local e,f=a:isCanAddPillOneKey(b)
if e then
g.network:sendMsg("heroPill.inlayOnekey",function(d)a:onAddPillOneKey(d,b,f,c)end,{d})
end
end
function onAddPill(a,b,c,d,e)
if b=="ok"then
d:addPill(c[2])
FormationTipUtil:showFcTip()
if e then
e()
end
end
end
function onAddPillOneKey(a,b,c,d,e)
if b=="ok"then
for f,g in ipairs(d)do
c:addPill(g)
end
FormationTipUtil:showFcTip()
if e then
e()
end
end
end
function getComposeItems(a,b)
local c={}
if b then
local d=g.itemFactory:getRecord(b)
local e=d["compose_count"]
table.insert(c,{b,e})
local f=d["require_item_number"]
for h,i in ipairs(f)do
table.insert(c,i)
end
end
return c
end
function checkCanCompose(a,b)
local c=a:getComposeItems(b)
local d={}
for e,f in ipairs(c)do
local h=f[1]
local i=f[2]
local j=g.mainData.bagData:getNumByTempId(h)
local k=g.itemFactory:getItemTypeByTid(h)
if i>j then
if k~=g.itemConsts.ITEM_TYPE_PILL then
local l,m=g.databaseManager.currentConfigReader:getReplacePillNumByTid(h)
if l then
local n=g.mainData.bagData:getNumByTempId(l)
local o=i-j
if n<o*m then
return false,h
else
table.insert(d,{replace_id=l,replace_num=m,tid=h,num=o})
end
else
return false,h
end
else
return false,h
end
end
end
return true,d
end
function checkCanComposeOneKey(a,b)
local c=g.itemFactory:getRecord(b)
local d={}
local e=a:checkCanHaveSpecifiedNumberPill(b,nil,d)
if not e then
return false
end
local f={}
for h,i in pairs(d)do
local j=g.mainData.bagData:getNumByTempId(h)
d[h]=i-j
if d[h]<=0 then
d[h]=nil
else
local k,l=g.databaseManager.currentConfigReader:getReplacePillNumByTid(h)
if k then
local m=d[h]*l
f[k]=(f[k]or 0)+m
else
return false,h
end
end
end
for n,o in pairs(f)do
local p=g.mainData.bagData:getNumByTempId(n)
local q=o
if p<q then
return false,n
end
end
return true,f,d
end
function checkCanHaveSpecifiedNumberPill(a,b,c,d)
local e=g.mainData.bagData:getNumByTempId(b)
if c and e>=c then
return true
end
local f=c and(c-e)or 1
local h=g.itemFactory:getRecord(b)
local i=h.before_id
if not i then
return false
else
local j=g.itemFactory:getRecord(i)
if j.require_item_number then
for k,l in ipairs(j.require_item_number)do
d[l[1]]=(d[l[1]]or 0)+f*l[2]
end
end
return a:checkCanHaveSpecifiedNumberPill(i,h.compose_count*f,d)
end
end
function isCanComposPillByTid(a,b,c)
local d=c
local e=g.itemFactory:getRecord(c)["before_id"]
if e then
local f=a:checkCanCompose(e)
return f
else
return false
end
end
function composePill(a,b,c,d)
g.network:sendMsg("heroPill.compose",function(b,c)a:onComposePill(b,c,d)end,{b,c})
end
_B(_M,"onComposePill",2330)
function composePillOneKey(a,b,c,d)
g.network:sendMsg("heroPill.composeOnekey",function(b,c)a:onComposePillOneKey(b,c,d)end,{b,c})
end
_B(_M,"onComposePillOneKey",2330)
function heroPillReset(a,b,c)
if not b:isUpPill()then
g.alertSuspend:showAlert(lang("translate_2212"))
return
end
local d={g.priceTypeConst.GOLD,0,g.mainData.userdata.currentConfig.pill_reset_cost}
local e,f=a:_getRebornUpPillItem(b)
local h=a:_heroDecompose(f)
local i=a:_itemComposeTable(e,h,0)
local j=function()
if not g.costManager:isCostEnough(d,true)then return end
g.network:sendMsg(g.netConst.CS_PILL_REBORN,function(a,e)
Logger.showTrace("---------炼体重生 = %s",a)
b:resetHeroPill()
FormationTipUtil:showFcTip()
g.spendManager:spendByInfo(d[1],d[3])
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,i)
if c then c()end
end,{b.hid})
end
local k={type=3,quality=nil,hasMoney={type=g.priceTypeConst.GOLD,price=d[3]}}
g.moduleManager.open(g.panelNameConst.getRewardTip,{i,j,k})
end
function _itemComposeTable(a,b,c,d)
local e={}
local f={}
for h,i in pairs(b)do
f[h]=i
end
for j,k in pairs(c)do
if f[j]==nil then
f[j]=k
else
f[j]=f[j]+k
end
end
for l,m in pairs(f)do
table.insert(e,{g.priceTypeConst.ITEM,l,m})
end
if d>0 then
table.insert(e,{g.priceTypeConst.COPPER,0,d})
end
return e
end
_B(_M,"_heroDecompose",6873)
function _getRebornUpPillItem(a,b)
local c={}
local d=b
if d.pill_level_index>0 then
for e=1,d.pill_level_index do
local f=d["record"]["pill_cost_id"][e]
local h=g.databaseManager.heroPillUpReader:getRowById(f)
local i=h["cost_item"]
local j=h["level_cost"]
if i then
for k,l in pairs(i)do
if c[l[1]]==nil then c[l[1]]=0 end
c[l[1]]=c[l[1]]+l[2]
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
if#d.addPills>0 then
local o=d.record["pill_cost_id"][d["pill_level_index"]+1]
local p=g.databaseManager.heroPillUpReader:getRowById(o)
for q,r in ipairs(d.addPills)do
local s=p["cost_item"][r]
if c[s[1]]then
c[s[1]]=c[s[1]]+s[2]
else
c[s[1]]=s[2]
end
end
end
local t={}
if d.pill_rank>0 then
if d.isProtagonist then
local u=d.record["pill_cost_item_id"]
local v=d.record["pill_cost_item_number"]
for w=1,d.pill_rank do
if c[u[1]]then
c[u[1]]=c[u[1]]+v[w][1]
else
c[u[1]]=v[w][1]
end
if c[u[2]]then
c[u[2]]=c[u[2]]+v[w][2]
else
c[u[2]]=v[w][2]
end
end
else
local x=d.record["pill_cost_hero_id"]
local y=d.record["pill_cost_hero_number"]
if x then
for z=1,d.pill_rank do
if t[x]then
t[x]=t[x]+y[z]
else
t[x]=y[z]
end
end
end
end
if b.record["pill_cost_new_item_number"]and#b.record["pill_cost_new_item_number"]>0 then
local A=d.record["pill_cost_new_item_number"]
for B=1,d.pill_rank do
local C=A[B]
if c[C[1]]then
c[C[1]]=c[C[1]]+C[2]
else
c[C[1]]=C[2]
end
end
end
end
return c,t
end end)
_R("game/modules/heroPill/main/HeroPillRotateItem",function(...) module(...,_SU"BaseListViewCell",_PS)UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"ctor",1015)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_pill_ball")
a:addChild(a.panel)
a.label_des=a.panel:getUIByName("Label_des")
a.image_ball=a.panel:getUIByName("Image_ball")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
g.util.addLabelStrokeHex(a.label_des,"11223b")
end
_B(_M,"createTabSound",1982,"createEventTable",2650)
function onImage(a)
g.moduleManager.open(g.panelNameConst.pillRankShowPanel,{rank=a.rank,heroInfo=a.heroInfo})
end
function getShowNameByRank(a,b)
local c=g.mainData.userdata.currentConfig["pill_number"]
local d=b*c[2]
if d==0 then d=1 end
local e=a.heroInfo.record["pill_cost_id"][d-1]
local f=g.databaseManager.heroPillUpReader:getRowById(e)
return f["name"]
end
function setData(a,b,c)
super.setData(a,b,c)
a.heroInfo=b["heroInfo"]
a.rank=b["rank"]
a.label_des:setText(a:getShowNameByRank(a.rank))
a:updateState()
end
function updateState(a)
local b=g.resPathConst.PublicSource.."bg/".."public_bg_lianti_ball.png"
local c=g.resPathConst.PublicSource.."bg/".."public_bg_lianti_ball2.png"
if(a.heroInfo["pill_rank"]<a.rank)then
a.image_ball:loadTexture(b)
else
a.image_ball:loadTexture(c)
end
end end)
_R("game/modules/heroPill/main/HeroPillUtil",function(...) module(...,seeall("lib.Class"),_PS)
AttrConst=_RC"AttrConst"
HeroGoldUtil=_RM"heroGold.HeroGoldUtil"
function getAttr(a,b,c,d)
local e=d or b.pill_level
local f=c or b.pill_rank
local h=b["record"]
local i={}
local j=b["starInfo"]
for k,l in pairs(h["base_attrs_map"])do
a:_addValue(k,l*(1+j:getBasicPerAdd(k)),i)
end
for m,n in pairs(h["grow_attrs_map"])do
n=n*(b["level"]-1)
a:_addValue(m,n*(1+j:getBasicPerAdd(m)),i)
end
for o,p in pairs(h["progress_attrs_map"])do
p=p*b["evolve_level"]
a:_addValue(o,p*(1+j:getBasicPerAdd(o)),i)
end
local q=f*g.mainData.userdata.currentConfig["pill_number"][2]+e
for r=1,q do
local s=b.record["pill_cost_id"][r]
local t=g.databaseManager.heroPillUpReader:getRowById(s)
for u,v in ipairs(t["cost_item"])do
local w=v[1]
local x=v[2]
local y=g.itemFactory:getRecord(w)
for z,A in ipairs(y["attr"])do
local B=A[1]
local C=A[2]*x
a:_addValue(B,C,i)
end
end
for D,E in ipairs(t["level_attr"])do
local F=E[1]
local G=E[2]
a:_addValue(F,G,i)
end
end
for H,I in pairs(i)do
i[H]=math.floor(I)
end
return i
end
function getFinalAttrByKey(a,b,c)
local d=b[c]or 0
local e=1
local f=0
local g=AttrConst.per_add_map[c]
local h=AttrConst.per_final_map[c]
if(g)then
e=e+(b[g]or 0)/10000
end
if(h)then
f=f+(b[h]or 0)
end
return d*e+f
end
_B(_M,"_addValue",2891)
function getPillItemAttr(a,b)
local c={}
for d,e in ipairs(b.addPills)do
local f=b.record["pill_cost_id"][b["pill_level_index"]+1]
local h=g.databaseManager.heroPillUpReader:getRowById(f)
local i=h["cost_item"][e]
local j=i[1]
local k=i[2]
local l=g.itemFactory:getRecord(j)
for m,n in ipairs(l["attr"])do
local o=n[1]
local p=n[2]*k
a:_addValue(o,p,c)
end
end
return c
end end)
_R("game/modules/heroPill/main/component/PillAddPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroPillProxy=_RM"heroPill.main.HeroPillProxy"
function dispose(a)
a._proxy=nil
a.pillSlotItem=nil
a.heroInfo=nil
a.pillItem=nil
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a,b,c)
a._proxy=HeroPillProxy:ins()
a.pillSlotItem=c["pillSlotItem"]
a.heroInfo=c["heroInfo"]
a.isShow=c["isShow"]
a.pillItem=a.pillSlotItem.pillInfo
a:initLayout()
a:setLayoutData()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_pill_item")
a:addWidget(a._panel)
a.lb_attr=a._panel:getUIByName("Label_attr")
a.lb_des=a._panel:getUIByName("Label_des")
a.lb_name=a._panel:getUIByName("Label_name")
a.lb_num=a._panel:getUIByName("Label_number")
a.img_icon=a._panel:getUIByName("Image_cion")
a.lb_limit=a._panel:getUIByName("Label_limit")
a.bt_use=a._panel:getUIByName("Button_use")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:setOutSideClose(true)
a.lb_limit:setVisible(false)
end
function setLayoutData(a)
a.lb_attr:setText(a.pillItem.dbItem.function_des)
a.lb_des:setText(a.pillItem.dbItem.des)
a.lb_name:setText(a.pillItem.dbItem.name)
a.lb_num:setText(g.mainData.bagData:getNumByTempId(a.pillItem.dbItem.id))
a:addItemIcon()
if a.isShow then
a.bt_use:setTouchEnabled(false)
g.util:shader(a.bt_use,1,true)
end
end
_B(_M,"addItemIcon",5796,"createEventTable",2647,"createTabSound",1980,"onAdd",3491)
function getName(a)return g.panelNameConst.pillAddPanel end end)
_R("game/modules/heroPill/main/component/PillAttrItemAttr",function(...) module(...,_SU"BaseUI",_PS)
HeroPillUtil=_RM"heroPill.main.HeroPillUtil"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_pill_check_attr")
a:addChild(a.panel)
a.lb_before_name=a.panel:getUIByName("Label_level_before")
a.lb_after_name=a.panel:getUIByName("Label_level_after")
a:setSize(a.panel:getSize())
end
function getShowNameByRank(a,b)
local c=g.mainData.userdata.currentConfig["pill_number"]
local d=b*c[2]
if d==0 then d=1 end
local e=a.heroInfo.record["pill_cost_id"][d]
local f=g.databaseManager.heroPillUpReader:getRowById(e)
return f["name"]
end
function setData(a,b,c)
a.heroInfo=b
a.rank=c
a.lb_before_name:setText(a:getShowNameByRank(c-1))
a.lb_after_name:setText(a:getShowNameByRank(c))
local d=HeroPillUtil:getAttr(a.heroInfo,a.rank-1,0)
local e=HeroPillUtil:getAttr(a.heroInfo,a.rank,0)
local f=a.heroInfo:getShowBaseAttr()
for h=1,4 do
local i=a.panel:getUIByName("Image_jiantou"..h+2)
local j=a.panel:getUIByName("Label_attr_name"..h)
local k=a.panel:getUIByName("Label_attr_before"..h)
local l=a.panel:getUIByName("Label_attr_after"..h)
local m=f[h]
local n=g.databaseManager.affixReader:getName(m)
local o=HeroPillUtil:getFinalAttrByKey(d,m)
local p=HeroPillUtil:getFinalAttrByKey(e,m)
if o then
j:setText(n)
k:setText(o)
if p>0 then
l:setText(p)
i:setVisible(true)
else
l:setText("")
i:setVisible(false)
end
else
j:setText("")
k:setText("")
l:setText("")
i:setVisible(false)
end
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/heroPill/main/component/PillAttrItemGift",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_pill_check_gift")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a._container=a.panel:getUIByName("Panel_container")
end
_B(_M,"setData",7959,"_creatLabelName",4894,"_creatLabelDes",6129,"createInstance",239) end)
_R("game/modules/heroPill/main/component/PillComposeUI",function(...) module(...,_SU"BaseUI",_PS)
HeroPillProxy=_RM"heroPill.main.HeroPillProxy"
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"createInstance",199)
function dispose(a)
a.proxy=nil
a.iconTb=nil
g.assetManager:removeRes("common/zhanhunxiangqianTX")
super.dispose(a)
end
function ctor(a)
super.ctor(a)
g.assetManager:loadRes("common/zhanhunxiangqianTX")
a.proxy=HeroPillProxy:ins()
a.iconTb={}
a:init()
end
function init(a)
a.panel=g.baseJsonUI:new("UI_pill_item_big_compound")
a.panel_two=a.panel:getUIByName("Panel_compound_two")
for b=1,2 do
a["img_item_two_"..b]=a.panel:getUIByName("Image_item_two"..b)
end
a.panel_three=a.panel:getUIByName("Panel_compound_three")
for c=1,3 do
a["img_item_three_"..c]=a.panel:getUIByName("Image_item_three"..c)
end
a.btn_compound=a.panel:getUIByName("Button_compound")
a.btn_compoundOneKey=a.panel:getUIByName("Button_compound_one")
a.btn_compound_posX=a.btn_compound:getPositionX()
a.btn_compound_posX_mid=(a.btn_compound_posX+a.btn_compoundOneKey:getPositionX())/2
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:addEvent(a:createTabEvent())
end
function setData(a,b,c)
a.pillItem=b
a.isShowOneKey=c
a:setState()
end
function setState(a)
a.panel_two:setVisible(false)
a.panel_three:setVisible(false)
a:clearIcons()
local b=a.proxy:getComposeItems(a.pillItem.dbItem["before_id"])
if#b==1 then
a.panel_two:setVisible(true)
a:addIcon(a["img_item_two_1"],a.pillItem.dbItem.id)
for c,d in ipairs(b)do
a:addMaterialIcon(a["img_item_two_"..(c+1)],d)
end
elseif#b==2 then
a.panel_three:setVisible(true)
a:addIcon(a["img_item_three_1"],a.pillItem.dbItem.id)
for e,f in ipairs(b)do
a:addMaterialIcon(a["img_item_three_"..(e+1)],f)
end
end
if a.isShowOneKey then
a.btn_compoundOneKey:setVisible(true)
a.btn_compound:setPositionX(a.btn_compound_posX)
local h=(a.proxy:checkCanComposeOneKey(a.pillItem.dbItem["id"]))
a.btn_compoundOneKey:setTouchEnabled(h)
g.util:shader(a.btn_compoundOneKey,h and 0 or 1,true)
else
a.btn_compoundOneKey:setVisible(false)
a.btn_compound:setPositionX(a.btn_compound_posX_mid)
end
end
function addMaterialIcon(a,b,c)
local d=c[1]
local e=c[2]
local f=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,d,1,g.priceTypeConst.TYPE_4,true)
local h=g.mainData.bagData:getNumByTempId(d)
f.lblIconNum:setText(string.format("%s/%s",h,e))
b:addChild(f)
table.insert(a.iconTb,f)
f:setTouchEnabled(true)
f:addTouchEventListener(function(b,d)a:icon_selected(b,d,c)end)
end
function icon_selected(a,b,c,d)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(58)
sendNotification(g.noteConst.NOTE_PILL_MATERIAL_SELECT,{d[1]})
end
end
function addIcon(a,b,c)
local d=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,c,1,g.priceTypeConst.TYPE_5)
b:addChild(d)
table.insert(a.iconTb,d)
end
function clearIcons(a)
for b,c in ipairs(a.iconTb)do
c:removeFromParentAndCleanup(true)
c=nil
end
a.iconTb={}
end
function createTabEvent(a)
local b={}
b["Button_compound"]=function()a:normalCompose()end
b["Button_compound_one"]=function()a:oneKeyCompose()end
b["Image_get"]=function()g.moduleManager.open(g.panelNameConst.pillGuildPanel,{pillItem=a.pillItem})end
return b
end
function createTabSound(a)
local b={}
b["Button_compound"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_compound_one"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_get"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function normalCompose(a)
local b,c=a.proxy:checkCanCompose(a.pillItem.dbItem["before_id"])
if b then
local d=function()
UIEffectUtil:playArmature("zhanhunxiangqianTX",nil,ccp(185,310),0,a.panel)
g.alertSuspend:showAlert(lang("translate_2103"))
end
if next(c)then
local e=function()
a.proxy:composePill(a.pillItem.dbItem.id,1,d)
end
local f=c[1]
local h=string.format(lang("translate_2067"),f.replace_num*f.num,
g.itemFactory:getRecord(f.replace_id).name,f.num,g.itemFactory:getRecord(f.tid).name)
local i={
cancelCb=nil,
sureCb=e,
tip1="",
tip2=h,
spendNum=0,title=lang("friend_20"),
cancelBtnText=lang("friend_19"),
sureBtnText=lang("friend_18")}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,i)
else
a.proxy:composePill(a.pillItem.dbItem.id,0,d)
end
else
local j=g.itemFactory:getRecord(c)["name"]
g.alertSuspend:showAlert(string.format(lang("translate_1347"),j))
end
end
function oneKeyCompose(a)
if not a.isShowOneKey then return end
local b,c,d=a.proxy:checkCanComposeOneKey(a.pillItem.dbItem["id"])
if b then
local e=function()
UIEffectUtil:playArmature("zhanhunxiangqianTX",nil,ccp(185,310),0,a.panel)
g.alertSuspend:showAlert(lang("translate_2103"))
end
if next(c)then
local f=function()
a.proxy:composePillOneKey(a.pillItem.dbItem.id,1,e)
end
local h=lang("ui_157")
local i=false
for j,k in pairs(c)do
if i then h=h..lang("ui_595")end
local l=g.itemFactory:getRecord(j).name
h=h..k..lang("ui_960")..l
i=true
end
h=h..lang("translate_2674")
i=false
for m,n in pairs(d)do
if i then h=h..lang("ui_595")end
local o=g.itemFactory:getRecord(m).name
h=h..n..lang("ui_960")..o
i=true
end
local p=h
local q={
cancelCb=nil,
sureCb=f,
tip1="",
tip2=p,
spendNum=0,title=lang("friend_20"),
cancelBtnText=lang("friend_19"),
sureBtnText=lang("friend_18")}
g.moduleManager.open(g.panelNameConst.spendGoldPanel,q)
else
a.proxy:composePillOneKey(a.pillItem.dbItem.id,0,e)
end
end
end end)
_R("game/modules/heroPill/main/component/PillExtPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroPillConst=_RC"HeroPillConst"
PillComposeUI=_RM"heroPill.main.component.PillComposeUI"
PillGuildUI=_RM"heroPill.main.component.PillGuildUI"
HeroPillProxy=_RM"heroPill.main.HeroPillProxy"
PillGuildButtonCell=_RM"heroPill.main.component.PillGuildButtonCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
guildButtonTb=nil
function dispose(a)
a:removeNote()
a.guildButtonTb=nil
super.dispose(a)
end
function regNote(a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)
regNotification(g.noteConst.NOTE_PILL_MATERIAL_SELECT,a.onMaterialSelect,a)
regNotification(g.noteConst.BAG_GUIDE_CLOSE,a.close,a)
end
function removeNote(a)
removeNotification(g.noteConst.NOTE_PILL_MATERIAL_SELECT,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
removeNotification(g.noteConst.BAG_GUIDE_CLOSE,a)
end
function ctor(a,b,c)
super.ctor(a,b,c)
a._proxy=HeroPillProxy:ins()
c=type(c)=="table"and c or{}
a.pillSlotItem=c["pillSlotItem"]
a.heroInfo=c["heroInfo"]
a.pillItem=c["pillItem"]or(a.pillSlotItem and a.pillSlotItem.pillInfo)
a.state=c["state"]
a:initGuildButtons()
a:regNote()
a:initLayout()
a:initListView()
a:setLayoutData()
a:setState(a.pillItem,a.state)
a:setAddButtonState()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_pill_item_big")
a:addWidget(a._panel)
a.lb_attr=a._panel:getUIByName("Label_attr")
a.lb_des=a._panel:getUIByName("Label_des")
a.lb_name=a._panel:getUIByName("Label_name")
a.lb_pill_name=a._panel:getUIByName("Label_pill_name")
a.lb_num=a._panel:getUIByName("Label_number")
a.img_icon=a._panel:getUIByName("Image_icon")
a.panel_change=a._panel:getUIByName("Panel_change")
a.bt_use=a._panel:getUIByName("Button_use")
a.listview=a._panel:getUIByName("ListView_item_0")
a.lb_limit=a._panel:getUIByName("Label_limit")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:setOutSideClose(true)
a.lb_limit:setVisible(false)
end
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,nil,85,5,1,0,0)
a._listViewAdapter:regCellCreater(a.cellCreater,a)
end
function cellCreater(a,b,c)
local d=a._listViewAdapter:getCellByCellTypeFromPool("PillGuildButtonCell")
if d~=nil then
return d
end
d=PillGuildButtonCell:new()
d:setCellType("PillGuildButtonCell")
d:setCb(function()return#a.guildButtonTb end)
return d
end
function setLayoutData(a)
local b=ccc3(g.qualityColourConst.getColourByQualityId(a.pillItem.dbItem.quality))
a.lb_attr:setText(a.pillItem.dbItem.function_des)
a.lb_des:setText(a.pillItem.dbItem.des)
a.lb_name:setText(a.pillItem.dbItem.name)
a.lb_name:setColor(b)
a.lb_num:setText(g.mainData.bagData:getNumByTempId(a.pillItem.dbItem.id))
a:addItemIcon()
a._listViewAdapter:resetData(a.guildButtonTb)
end
_B(_M,"addItemIcon",5796)
function setState(a,b,c)
if a.change_ui then
a.change_ui:dispose()
a.change_ui:removeFromParentAndCleanup(true)
a.change_ui=nil
end
local d=ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality))
a.lb_pill_name:setText(b.dbItem.name)
a.lb_pill_name:setColor(d)
if c==HeroPillConst.STATE_2 then
a.change_ui=PillComposeUI:new()
local e=a.pillItem.dbItem.id==b.dbItem.id
a.change_ui:setData(b,e)
elseif c==HeroPillConst.STATE_3 then
a.change_ui=PillGuildUI:new()
a.change_ui:setData(b)
a.change_ui:setCallBack(function()a:guildClose()end)
end
a.panel_change:addChild(a.change_ui)
end
function setAddButtonState(a)
local b=g.mainData.bagData:getNumByTempId(a.pillItem.dbItem.id)
if b>=a.pillSlotItem.pillInfo.num then
g.util:shader(a.bt_use,0,true)
a.bt_use:setTouchEnabled(true)
else
g.util:shader(a.bt_use,1,true)
a.bt_use:setTouchEnabled(false)
end
end
_B(_M,"createEventTable",2647,"createTabSound",1980)
function onMaterialSelect(a,b)
local c=b.data[1]
if a.guildButtonTb[#a.guildButtonTb].dbItem.id==c then
return
end
local d=g.itemFactory:getRecord(c)
local e={}
e.dbItem=d
local f
if e.dbItem.before_id then
f=HeroPillConst.STATE_2
else
f=HeroPillConst.STATE_3
end
a:setState(e,f)
a:updateGuildButton(e)
end
function onBagChange(a,b)
a:setLayoutData()
a:setAddButtonState()
a.change_ui:setState()
end
_B(_M,"onAdd",3491)
function updateGuildButton(a,b)
a.guildButtonTb=a:updateGuildButtonData(b)
a._listViewAdapter:resetData(a.guildButtonTb)
end
function updateGuildButtonData(a,b)
local c={}
for d,e in ipairs(a.guildButtonTb)do
table.insert(c,e)
if e.dbItem.id==b.dbItem.id then
return c
end
end
table.insert(c,b)
return c
end
function initGuildButtons(a)a.guildButtonTb={}table.insert(a.guildButtonTb,a.pillItem)end
function addGuildButton(a,b)table.insert(a.guildButtonTb,a.pillItem)end
_B(_M,"delGuildButton",36)
function guildClose(a)
local b=#a.guildButtonTb
local c=a.guildButtonTb[b-1]
if b>1 then
local d
if g.itemConsts.ITEM_TYPE_PILL==g.itemFactory:getItemTypeByTid(c.dbItem.id)then
d=HeroPillConst.STATE_2
else
d=HeroPillConst.STATE_3
end
a:setState(c,d)
a:updateGuildButton(c)
else
a:close()
end
end
function getName(a)return g.panelNameConst.pillExtPanel end end)
_R("game/modules/heroPill/main/component/PillGuildButtonCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1015)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_pill_item_list_cell")
a:addChild(a.panel)
a.img_choice=a.panel:getUIByName("Image_choice")
a.img_frame=a.panel:getUIByName("Image_frame")
a.img_right=a.panel:getUIByName("Image_right")
a:setSize(a.panel:getSize())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:addEvent(a:createTabEvent())
end
function setData(a,b,c)
a._data=b
a.index=c
a:addItemIcon()
a:setState()
end
function setCb(a,b)a.getTotalLenFun=b end
function addItemIcon(a)
if not tolua.isnull(a.itemIcon)then
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
end
a.itemIcon=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,a._data.dbItem["id"],1,g.priceTypeConst.TYPE_2,true)
a.img_frame:addChild(a.itemIcon)
end
function setState(a)
if a.index==a.getTotalLenFun()then
a.img_choice:setVisible(true)
a.img_right:setVisible(false)
else
a.img_choice:setVisible(false)
a.img_right:setVisible(true)
end
end
_B(_M,"createTabEvent",2660,"createTabSound",1991)
function selected(a)
sendNotification(g.noteConst.NOTE_PILL_MATERIAL_SELECT,{a._data.dbItem["id"]})
end
function dispose(a)
a._data=nil
a.index=nil
super.dispose(a)
end end)
_R("game/modules/heroPill/main/component/PillGuildCell",function(...) module(...,_SU"BaseGuideCell",_PS)
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_pill_item_big_get_cell")
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_title=a.panel:getUIByName("Label_title")
a.lb_copyName=a.panel:getUIByName("Label_battleName")
a.img_lock=a.panel:getUIByName("Image_lock")
a.img_go=a.panel:getUIByName("Image_go")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addTouchEventListener(function(b,c)a:selected(b,c)end)
end
function setIcon(a)super.setIcon(a)a.icon:setSize(CCSize(60,60))end end)
_R("game/modules/heroPill/main/component/PillGuildPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LinkDto=_RS"link.LinkDto"
BagGuideCell=_RM"bag.components.bagGuide.BagGuideCell"
PillCopyProxy=_RM("pillCopy.PillCopyProxy"):ins()
function ctor(a,b,c)
super.ctor(a,b,c)
a.pillItem=c.pillItem
a:regNote()
a:_initLayout()
end
_B(_M,"regNote",3482,"removeNote",2825)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_guide_panel")
a.listview=a.panel:getUIByName("ListView_show")
a.lb_name=a.panel:getUIByName("Label_name")
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_have=a.panel:getUIByName("Label_ownNum")
a._oneKeySweepBtn=a.panel:getUIByName("Button_yijian")
a._oneKeyResetBtn=a.panel:getUIByName("Button_reset")
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:addWidget(a.panel)
a._oneKeySweepBtn:setVisible(false)
a._oneKeyResetBtn:setVisible(false)
a.img_icon:setVisible(false)
a:setOutSideClose(true)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,BagGuideCell,116,2,1,549,0)
a:_initData()
end
_B(_M,"_initData",4868,"checkCopyHeroPillData",6457)
function setItemInfo(a,b)
a.lb_name:setText(b.dbItem.name)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a._listViewAdapter:resetData(a:checkStronghLink(b.dbItem))
a.lb_have:setText(g.mainData.bagData:getNumByTempId(b.dbItem.id))
a:addItemIcon(b.dbItem.id)
end
function addItemIcon(a,b)
if a.itemIcon then
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
end
local c,d=a.img_icon:getPositionX(),a.img_icon:getPositionY()
a.itemIcon=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,b,1,g.priceTypeConst.TYPE_5,false)
a:addChild(a.itemIcon)
a.itemIcon:setPosition(ccp(c,d))
end
_B(_M,"checkStronghLink",7091)
function dispose(a)
a:removeNote()
a.pillItem=nil
a.panel=nil
if not tolua.isnull(a.itemIcon)then
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
end
super.dispose(a)
end
function getName(a)return g.panelNameConst.pillGuildPanel end end)
_R("game/modules/heroPill/main/component/PillGuildUI",function(...) module(...,_SU"BaseUI",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LinkDto=_RS"link.LinkDto"
PillGuildCell=_RM"heroPill.main.component.PillGuildCell"
PillCopyProxy=_RM("pillCopy.PillCopyProxy"):ins()
_B(_M,"createInstance",199)
function dispose(a)
a.pillItem=nil
a._cb=nil
super.dispose(a)
end
_B(_M,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_pill_item_big_get")
a.listview=a.panel:getUIByName("ListView_get_list")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:addEvent(a:createTabEvent())
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,PillGuildCell,80,0,1,280,0)
end
function createTabEvent(a)
local b={}
b["Button_back"]=function()a:selected()end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function setCallBack(a,b)a._cb=b end
function selected(a)a._cb()end
function setData(a,b)a.pillItem=b a:_initData()end
_B(_M,"_initData",4868,"checkCopyHeroPillData",6457)
function setItemInfo(a,b)a._listViewAdapter:resetData(a:checkStronghLink(b.dbItem))end
_B(_M,"checkStronghLink",7091) end)
_R("game/modules/heroPill/main/component/PillLevelItem",function(...) module(...,_SU"BaseUI",_PS)
UIEffectUtil=_RU"UIEffectUtil"
_icon_armature=nil
_B(_M,"dispose",224,"ctor",2323)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_pill_line_cell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a._img_ball=a._panel:getUIByName("Image_ball")
for b=1,4 do
a["_lb_att"..b]=a._panel:getUIByName("Label_attr"..b)
end
a._img_line=a._panel:getUIByName("Image_11")
end
_B(_M,"setData",3283)
function updateLayout(a)
if a._icon_armature then
a._icon_armature:removeFromParentAndCleanup(true)
end
a._icon_armature=nil
local b=false
local c=false
for d=1,4 do
local e=a._data[d]
local f=a["_lb_att"..d]
if e then
c=true
local h=g.databaseManager.affixReader:getAffixNameById(e[1])
local i=g.databaseManager.affixReader:getShowValue(e[1],e[2])
local j=h.."  "..i
f:setText(j)
else
f:setText(" ")
end
end
b=c
if a.index==5 then
a._img_ball:setVisible(false)
b=nil
else
a._img_ball:setVisible(true)
end
a._img_line:setVisible(c)
if b then
local k=ccp(a._img_ball:getPosition())
a._icon_armature=CCArmature:create("tishidianliang")
a._icon_armature:setPosition(k)
a._panel:addNode(a._icon_armature)
local l=a._icon_armature:getAnimation()
l:setSpeedScale(0.5)
l:playWithIndex(0,-1,-1,1)
end
end
_B(_M,"setImageBallGray",4218,"createInstance",239) end)
_R("game/modules/heroPill/main/component/PillRankShowPanel",function(...) module(...,_SU"BasePanel",_PS)
PillAttrItemAttr=_RM"heroPill.main.component.PillAttrItemAttr"
PillAttrItemGift=_RM"heroPill.main.component.PillAttrItemGift"
_B(_M,"dispose",224)
function ctor(a,b,c)
super.ctor(a,b,c)
a.rank=c.rank
a.heroInfo=c.heroInfo
a:_initLayout()
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_pill_check")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_tupodesc")
a.lb_title=a.panel:getUIByName("Label_title")
a:setOutSideClose(true)
a.lb_title:setText(lang("translate_2066"))
local b=PillAttrItemAttr:new()
b:setData(a.heroInfo,a.rank)
a.listView:pushBackCustomItem(b)
local c=a.heroInfo.heroAttrInfo.pill_giftMap[a.rank]
local d=PillAttrItemGift:new()
d:setData({c})
a.listView:pushBackCustomItem(d)
end
function getName(a)return g.panelNameConst.pillRankShowPanel end end)
_R("game/modules/heroPill/main/component/PillSlotCell",function(...) module(...,_SU"BaseListViewCell",_PS)
PillSlotItem=_RM"heroPill.main.item.PillSlotItem"
HeroPillConst=_RC"HeroPillConst"
HeroPillProxy=_RM("heroPill.main.HeroPillProxy"):ins()
function ctor(a)
super.ctor(a)
a.pillSlotItem=PillSlotItem:new()
a:initLayout()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_pill_item_cell")
a:addChild(a.panel)
a.img_plus=a.panel:getUIByName("Image_plus")
a.img_icon=a.panel:getUIByName("Image_frame")
a.img_state=a.panel:getUIByName("Image_state")
a.img_red=a.panel:getUIByName("Image_red")
a:setSize(a.panel:getSize())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:addEvent(a:createTabEvent())
end
function setData(a,b,c)
a._data=b
a.index=c
a.cost_item=b["cost_item"]
a.heroInfo=b["heroInfo"]
a.isShow=b["isShow"]
a:addItemIcon()
a:setState()
end
function addItemIcon(a)
if not tolua.isnull(a.itemIcon)then
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
end
a.itemIcon=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,a.cost_item[1],a.cost_item[2],g.priceTypeConst.TYPE_4,true)
a.img_icon:addChild(a.itemIcon)
a.pillSlotItem:setData(a.itemIcon:getItemInfo(),a.index)
end
function setState(a)
if a.isShow then
a.img_plus:setVisible(false)
a.img_red:setVisible(false)
a.img_state:setVisible(false)
g.util:shader(a.itemIcon,1,true)
return
end
local b
local c=a.pillSlotItem:getState(a.heroInfo)
g.util:shader(a.itemIcon,1,true)
a.img_plus:setVisible(true)
a.img_red:setVisible(false)
if c==HeroPillConst.STATE_1 then
g.util:shader(a.itemIcon,0,true)
a.img_plus:setVisible(false)
elseif c==HeroPillConst.STATE_2 then
b="public_word_kehecheng.png"
a.img_red:setVisible(HeroPillProxy:isCanComposPillByTid(a.heroInfo,a.cost_item[1]))
elseif c==HeroPillConst.STATE_3 then
b="public_word_quhuoqu.png"
elseif c==HeroPillConst.STATE_4 then
b="public_word_keshiyong.png"
a.img_red:setVisible(true)
end
if b then
local d=g.resPathConst.PublicSource.."word/"..b
a.img_state:loadTexture(d)
a.img_state:setVisible(true)
else
a.img_state:setVisible(false)
end
end
_B(_M,"createTabEvent",2660,"createTabSound",1991)
function selected(a)
if a.isShow then
g.moduleManager.open(g.panelNameConst.pillAddPanel,{pillSlotItem=a.pillSlotItem,heroInfo=a.heroInfo,isShow=a.isShow})
return
end
local b=a.pillSlotItem:getState(a.heroInfo)
if b==HeroPillConst.STATE_2 or b==HeroPillConst.STATE_3 then
g.moduleManager.open(g.panelNameConst.pillExtPanel,{pillSlotItem=a.pillSlotItem,heroInfo=a.heroInfo,state=b})
elseif b==HeroPillConst.STATE_4 then
g.moduleManager.open(g.panelNameConst.pillAddPanel,{pillSlotItem=a.pillSlotItem,heroInfo=a.heroInfo})
end
end
function dispose(a)
a._data=nil
a.index=nil
a.cost_item=nil
a.heroInfo=nil
a.pillSlotItem=nil
super.dispose(a)
end end)
_R("game/modules/heroPill/main/item/PillSlotItem",function(...) module(...,seeall("lib.Class"),_PS)
HeroPillConst=_RC"HeroPillConst"
status=nil
pillInfo=nil
_B(_M,"ctor",950)
function setData(a,b,c)a.pillInfo=b a.pos=c end
function getState(a,b)
if b:checkPillByPos(a.pos)then
return HeroPillConst.STATE_1
else
local c=g.mainData.bagData:getNumByTempId(a.pillInfo.dbItem.id)
if c>=a.pillInfo.num then
return HeroPillConst.STATE_4
end
if a.pillInfo.dbItem.before_id then
return HeroPillConst.STATE_2
else
return HeroPillConst.STATE_3
end
end
end end)
