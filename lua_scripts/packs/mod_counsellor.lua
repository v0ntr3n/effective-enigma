local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/counsellor/CounsellorArmatureView",function(...) module(...,_SM"godAnimal.component.GodAnimalArmatureView",_PS)
function loadRes(a,b)
if(a.motion_id_map[b]==nil)then
g.assetManager:loadRes("hero/"..b)
a.motion_id_map[b]=true
end
end
function clearRes(a)
for b,c in pairs(a.motion_id_map)do
g.assetManager:removeRes("hero/"..b)
end
end
function addArmature(a,b,c)
a:removePetView()
if(b)then
a:loadRes(b)
local d={type=g.modelConst.MT_NPC,npcData={},motion_id=b,path="hero/",body_effect=c}
a.armature=g.actionDisplayManager:creatActionSprite(d)
a.armature:play()
a:addNode(a.armature)
end
end end)
_R("game/modules/counsellor/CounsellorBookComp",function(...) module(...,_SU"BaseUI",_PS)
CounsellorBookItem=_RM"counsellor.CounsellorBookItem"
CounsellorItem=_RS("item.CounsellorItem"):new()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CounsellorInfoIntroItem=_RM"counsellor.component.CounsellorInfoIntroItem"
CounsellorInfoSkillItem=_RM"counsellor.component.CounsellorInfoSkillItem"
CounsellorInfoAttrItem=_RM"counsellor.component.CounsellorInfoAttrItem"
LihuiSprite=_RU"lihui.LihuiSprite"
UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"ctor",5015)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_counsellorHero_book_comp")
a:addChild(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.listView_hero=a.panel:getUIByName("ListView_hero")
a.listView_hero_init_pos=ccp(a.listView_hero:getPosition())
a.listViewInfo=a.panel:getUIByName("ListView_attr")
a.panel_hero=a.panel:getUIByName("Panel_hero")
a.label_name=a.panel:getUIByName("Label_name")
a.panel_career=a.panel:getUIByName("Panel_career")
a.button_qiehuan=a.panel:getUIByName("Button_hero")
a.button_attr=a.panel:getUIByName("Button_attr")
end
function getCounsellorData(a)
if a.list_data then
return a.list_data
end
local b={}
local c={}
local d=g.databaseManager.counsellorInfoReader:getAllIds()
for e,f in ipairs(d)do
local h=g.databaseManager.counsellorInfoReader:getRowById(f)
if h.book_show==1 then
local i=h.quality
if not c[i]then
c[i]={}
end
local j=g.itemFactory:getRecord(f)
table.insert(c[i],j)
end
end
local k={}
for l,m in ipairsByKey(c)do
table.insert(k,1,l)
end
for n,o in ipairs(k)do
local p=c[o]
for q,r in pairs(p)do
table.insert(b,r)
end
end
a.list_data=b
return a.list_data
end
function refreshUI(a)
local b=a:getCounsellorData()
local c=100
local d=20
local e=#b
local f=a.listView_hero_init_pos.x+(850*0.5)-(c*e+d*(e-1))*0.5
a.listView_hero:setPositionX(math.max(f,a.listView_hero_init_pos.x))
a._listViewAdapter:resetData(b)
a._listViewAdapter:setCellNeedAddTouchEvent(true)
a.label_name:setText("")
g.util:performWithDelay(a,function(...)
a._listViewAdapter:selectedIndex(1,false)
end,0)
end
function refreshAttr(a)
a.listViewInfo:removeAllItems()
local b=CounsellorInfoAttrItem:new()
b:setItem(a.heroInfo)
a.listViewInfo:pushBackCustomItem(b)
b=CounsellorInfoSkillItem:new()
b:setItem(a.heroInfo)
a.listViewInfo:pushBackCustomItem(b)
b=CounsellorInfoIntroItem:new()
b:setItem(a.heroInfo)
a.listViewInfo:pushBackCustomItem(b)
end
function isHaveCounsellor(a,b)
local c=g.mainData.bagData:getNumByTempId(b)
local d=false
local e=g.mainData.heroFormationData.counsellor
for f,h in pairs(e)do
if h:getCounsellorItem()and h:getCounsellorItem().dbItem.id==b then
d=true
end
end
return d or c>0
end
function heroChange(a,b)
a.heroInfo=CounsellorItem:new()
a.heroInfo:initDataByTid(b.data.dbItem.id)
a.htid=b.data.dbItem.id
a.record=b.data.dbItem
a:refreshHeroView()
end
function refreshName(a)
local b=ccc3(g.qualityColourConst.getColourByQualityId(a.record.quality))
a.label_name:setText(a.record.name)
a.label_name:setColor(b)
end
function refreshHeroView(a)
a:refreshName()
a:removeHeroArmature()
if a.hero_isLihui then
a:addLihuiSprite()
else
a:addArmature()
end
a:refreshAttr()
end
function addLihuiSprite(a)
a.armature=LihuiSprite:new()
a.armature:setId(a.record.lh_id)
a.panel_hero:addChild(a.armature)
if a:isHaveCounsellor(a.htid)then
a.armature:setGray(0)
else
a.armature:setGray(1)
end
a.armature:setPosition(ccp(180,12))
a.armature:setScale(0.75*0.7)
end
function addArmature(a)
local b=a.record
local c=g.databaseManager.heroModelReader:checkHasId(b["motion_id"])
local d=nil
if c then
d=g.databaseManager.heroModelReader:getRowById(b["motion_id"])["motion_effect"]
end
local e={type=g.modelConst.MT_NPC,id=id,npcData={},name=b["name"],lh_id=b["lh_id"],motion_id=b["motion_id"],is_scale=b["is_scale"],quality=b["quality"],heroInfo=b,motion_effect=d}
g.assetManager:loadRoleRes(b["motion_id"])
a.armature=g.actionDisplayManager:creatActionSprite(e)
a.armature:setPosition(ccp(165,12))
a.armature:setScale(0.7)
a.panel_hero:addNode(a.armature)
if a:isHaveCounsellor(a.htid)then
a.armature:setGray(true)
else
a.armature:setGray(false)
end
end
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listView_hero,CounsellorBookItem,120,1,1,120,0)
end
function createEventTable(a)
local b={}
b["Button_hero"]=function()a:onButtonQieHuan()end
b["Button_hero_info"]=function()g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a.htid})end
return b
end
function onButtonQieHuan(a)
a.hero_isLihui=not a.hero_isLihui
if(a.hero_isLihui)then
a.button_qiehuan:loadTextureNormal("jsonUI/publicSource/button/public_button_xiaoren.png")
else
a.button_qiehuan:loadTextureNormal("jsonUI/publicSource/button/public_button_lihui.png")
end
a:refreshHeroView()
end
function createTabSound(a)
local b={}
b["Button_hero"]=2
b["Button_hero_info"]=2
return b
end
_B(_M,"initButtonQiehuan",4766,"createInstance",239)
function addNote(a)
if not hasNotification(g.noteConst.NOTE_COUNSELLOR_BOOK_HERO_CHANGE,a)then
regNotification(g.noteConst.NOTE_COUNSELLOR_BOOK_HERO_CHANGE,a.heroChange,a)
end
end
function removeNote(a)
if hasNotification(g.noteConst.NOTE_COUNSELLOR_BOOK_HERO_CHANGE,a)then
removeNotification(g.noteConst.NOTE_COUNSELLOR_BOOK_HERO_CHANGE,a)
end
end
_B(_M,"removeHeroArmature",5156,"dispose",4051) end)
_R("game/modules/counsellor/CounsellorBookItem",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"dispose",224,"ctor",3468,"initlayout",6514)
function setData(a,b)
super.setData(a,b)
if b then
a._dbItem=b
a:updateCell()
end
end
function updateCell(a)
if a._dbItem then
if a._item then
a._item:removeFromParentAndCleanup(true)
a._item=nil
end
a._item=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,a._dbItem.id,1,g.priceTypeConst.TYPE_5,false,
g.priceTypeConst.TIPS_TYPE_NONE,true,false,false,g.soundConst.SOUND_CHAT_SEND_BTN)
a._item:setTouchEnabled(false)
local b=ccc3(g.qualityColourConst.getColourByQualityId(a._dbItem.quality))
if a._item.labelName then
a._item.labelName:setColor(b)
end
a:addChild(a._item)
local c=g.mainData.bagData:getNumByTempId(a._dbItem.id)
local d=false
local e=g.mainData.heroFormationData.counsellor
for f,h in pairs(e)do
if h:getCounsellorItem()and h:getCounsellorItem().dbItem.id==a._dbItem.id then
d=true
end
end
if c>0 or d then
g.util:shader(a._item,0,true)
g.util:shader(a._item.labelName,0,true)
else
g.util:shader(a._item,1,true)
g.util:shader(a._item.labelName,1,true)
end
end
end
function setSelected(a)
if not a._dbItem then return end
if a.isSelect then return end
a.isSelect=true
a.image_hero:setVisible(true)
sendNotification(g.noteConst.NOTE_COUNSELLOR_BOOK_HERO_CHANGE,{dbItem=a._dbItem})
end
_B(_M,"cancelSelected",1278) end)
_R("game/modules/counsellor/CounsellorChoosePanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithTitleLineAdapter=_RU"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"
CounsellorChooseItem=_RM"counsellor.component.CounsellorChooseItem"
ArmSelectTitleItem=_RM"arm.ArmSelectTitleItem"
ListViewTitleDto=_RS"ListViewTitleDto"
CounsellorProxy=_RM"counsellor.CounsellorProxy"
TYPE_ON_FORMATION=1
TYPE_PARTNER=2
TYPE_BUDDY=3
type=nil
pos=nil
heroInfo_source=nil
titleCellHeight=30
function ctor(a,b,c)
super.ctor(a)
a.index=c.index or 1
a.proxy=CounsellorProxy:ins()
a:dataReady()
end
function dataReady(a)
a:regNote()
a:initLayout()
a:setBlackBg()
local b=CCDelayTime:create(1/60)
local c=CCCallFunc:create(
function()
a:setOutSideClose(true)
end
)
a:runAction(CCSequence:createWithTwoActions(b,c))
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_counsellor_hero_choose")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a.panel)
a.listView=ListViewWithTitleLineAdapter:new()
a.listView:regUI(a.panel:getUIByName("ListView_14"),a.cellClass,140,ArmSelectTitleItem,titleCellHeight,0,2,465)
a.listView:regCellCreater(a.cellCreater,a)
a.labelInfo=a.panel:getUIByName("Label_24")
local b=a:getHeroList()
if not next(b)then
a.labelInfo:setVisible(true)
else
a.labelInfo:setVisible(false)
end
a.listView:resetData(b)
end
function cellCreater(a,b,c)
local d=a.listView:getCellByCellTypeFromPool("CounsellorChooseItem")
if d==nil then
d=CounsellorChooseItem:new()
d:setCellType("CounsellorChooseItem")
end
d.onButtonCallback=function()a:onItemButtonTouch(c)end
return d
end
function onUpdate(a)
local b=a:getHeroList()
if not next(b)then
a.labelInfo:setVisible(true)
else
a.labelInfo:setVisible(false)
end
a.listView:resetData(b)
end
function onItemButtonTouch(a,b,c)a.proxy:sendAddCounsellor(b,a.index)end
function regNote(a)
regNotification(g.noteConst.FORMATION_COUNSELLOR_ON_OK,a.onHeroOnOK,a)
regNotification(g.noteConst.FORMATION_PARTNER_ON_OK,a.onHeroOnOK,a)
regNotification(g.noteConst.FORMATION_BUDDY_ON_OK,a.onHeroOnOK,a)
regNotification(g.noteConst.HERO_LV_UP_OK,a.onUpdate,a)
regNotification(g.noteConst.HERO_PROGRESS_OK,a.onUpdate,a)
end
function removeNote(a)
removeNotification(g.noteConst.FORMATION_COUNSELLOR_ON_OK,a)
removeNotification(g.noteConst.FORMATION_PARTNER_ON_OK,a)
removeNotification(g.noteConst.FORMATION_BUDDY_ON_OK,a)
removeNotification(g.noteConst.HERO_LV_UP_OK,a)
removeNotification(g.noteConst.HERO_PROGRESS_OK,a)
end
_B(_M,"onHeroOnOK",143)
function getHeroList(a)return a:formationData()end
function formationData(a)
local b={}
local c=g.mainData.bagData.bagItemsData[g.bagConsts.BAG_COUNSELLOR]
for d,e in pairs(c)do
table.insert(b,e)
end
table.sort(b,function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality>b.dbItem.quality
elseif a.advance_level~=b.advance_level then
return a.advance_level>b.advance_level
elseif a.reinforce_level~=b.reinforce_level then
return a.reinforce_level<b.reinforce_level
else
return a.id<b.id
end
end)
return b
end
_B(_M,"addHeroListItem",7723,"createEventTable",533,"createTabSound",533,"clear",166)
function getName(a)return g.panelNameConst.counsellorChoosePanel end end)
_R("game/modules/counsellor/CounsellorDetailPanel",function(...) module(...,_SU"BasePanel",_PS)
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
HeroProxy=_RM"hero.HeroProxy"
FormationProxy=_RM"formation.FormationProxy"
UIEffectUtil=_RU"UIEffectUtil"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
BagConsts=_RM"bag.BagConst.BagConsts"
LihuiSprite=_RU"lihui.LihuiSprite"
HeroProgressItemSlot=_RM"godAnimal.component.GodAnimalProgressItemSlot"
TabButtonList=_RU"TabButtonList"
ProgressBarAdapter=_RU"progressBar.ProgressBarAdapter"
CounsellorAdvanceStarView=_RM"counsellor.component.CounsellorAdvanceStarView"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CounsellorFragmentGuideCell=_RM"counsellor.component.CounsellorFragmentGuideCell"
CounsellorInfoIntroItem=_RM"counsellor.component.CounsellorInfoIntroItem"
CounsellorInfoSkillItem=_RM"counsellor.component.CounsellorInfoSkillItem"
CounsellorInfoAttrItem=_RM"counsellor.component.CounsellorInfoAttrItem"
CounsellorWashAttrTipsItem=_RM"counsellor.wash.component.CounsellorWashAttrTipsItem"
CounsellorSkillIconCell=_RM"counsellor.component.CounsellorSkillIconCell"
copyInfoDataController=_RM("copy.copyPanel.CopyInfoDataController"):ins()
LinkDto=_RS"link.LinkDto"
CounsellorProxy=_RM"counsellor.CounsellorProxy"
HeroProgressItemSlot=_RM"heroFormation.component.HeroProgressItemSlot"
HeroProgressHeroSlot=_RM"heroFormation.component.HeroProgressHeroSlot"
BaseRotateList=_RU"rotateList.RotateListNoOpa"
HeroAwakeRotateItem=_RM"counsellor.awake.CounsellorAwakeRotateItem"
CounsellorWashUIAdapter=_RM"counsellor.wash.CounsellorWashUIAdapter"
PAGE_INFO=1
PAGE_LEVELUP=2
PAGE_ADVANCE=3
PAGE_GUIDE=4
PAGE_AWAKE=5
PAGE_WASH=6
TYPE_DEFAULT=0
TYPE_PREVIEW1=1
TYPE_FORMATION=2
TYPE_PREVIEW2=3
TYPE_PREVIEW3=4
page=nil
MAX_AWAKE_NUM=6
MAX_AWAKE_ATT=4
MAX_AWAKE_LEVEL=5
adapterMap={}
adapterMap[PAGE_WASH]=CounsellorWashUIAdapter
resourcesUIMap={}
resourcesUIMap[PAGE_INFO]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
resourcesUIMap[PAGE_LEVELUP]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
resourcesUIMap[PAGE_ADVANCE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
resourcesUIMap[PAGE_GUIDE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
resourcesUIMap[PAGE_AWAKE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
resourcesUIMap[PAGE_WASH]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
adapterInsMap=nil
partnerPos=nil
motion_id_map=nil
is_show_only_page_info=nil
bg_path=nil
function ctor(a,b,c)
super.ctor(a)
a.proxy=CounsellorProxy:ins()
g.bezierGrainUtil:clearAll()
a.adapterInsMap={}
local d=c[1]
if type(c[1])=="number"then
d=require("game.struct.item.CounsellorItem"):new()
d:initDataByTid(c[1])
end
a.type=c[2]or TYPE_DEFAULT
a.page=c[3]or PAGE_INFO
a.is_show_only_page_info=c["is_show_only_page_info"]or false
a.bg_path=c["bg_path"]
a.motion_id_map={}
a:loadRes()
a:regNote()
a:initLayout()
a:setItem(d)
a:setPage()
a:playHeroSound()
a:panelReady()
end
function loadRes(a)
g.assetManager:loadRes("common/wujiangshengji_shengji_down")
g.assetManager:loadRes("common/wujiangshengji_shengji_up")
g.assetManager:loadRes("common/wjlihuisjTX_renwu")
g.assetManager:loadRes("common/wujiangshengji_bao")
g.assetManager:loadRes("common/counsellorXilian_bai")
g.assetManager:loadRes("common/counsellorXilian_lv")
g.assetManager:loadRes("common/counsellorXilian_lan")
g.assetManager:loadRes("common/counsellorXilian_zi")
g.assetManager:loadRes("common/counsellorXilian_cheng")
g.assetManager:loadRes("common/counsellorXilian_hong")
g.assetManager:loadRes("common/counsellorXilian_jin")
g.assetManager:loadRes("common/counsellorXilian_levelUp")
g.assetManager:loadRes("common/counsellorXilian_equip")
g.assetManager:loadRes("common/counsellorXilian_equip_1")
g.assetManager:loadRes("common/counsellorXilian_equip_2")
g.assetManager:loadRes("common/counsellorXilian_equip_3")
g.assetManager:loadRes("common/counsellorXilian_equip_4")
g.assetManager:loadRes("common/counsellorXilian_equip_5")
g.assetManager:loadRes("common/counsellorXilian_equip_6")
end
function removeRes(a)
g.assetManager:removeRes("common/wujiangshengji_shengji_down")
g.assetManager:removeRes("common/wujiangshengji_shengji_up")
g.assetManager:removeRes("common/wjlihuisjTX_renwu")
g.assetManager:removeRes("common/wujiangshengji_bao")
g.assetManager:removeRes("common/counsellorXilian_bai")
g.assetManager:removeRes("common/counsellorXilian_lv")
g.assetManager:removeRes("common/counsellorXilian_lan")
g.assetManager:removeRes("common/counsellorXilian_zi")
g.assetManager:removeRes("common/counsellorXilian_cheng")
g.assetManager:removeRes("common/counsellorXilian_hong")
g.assetManager:removeRes("common/counsellorXilian_jin")
g.assetManager:removeRes("common/counsellorXilian_levelUp")
g.assetManager:removeRes("common/counsellorXilian_equip")
g.assetManager:removeRes("common/counsellorXilian_equip_1")
g.assetManager:removeRes("common/counsellorXilian_equip_2")
g.assetManager:removeRes("common/counsellorXilian_equip_3")
g.assetManager:removeRes("common/counsellorXilian_equip_4")
g.assetManager:removeRes("common/counsellorXilian_equip_5")
g.assetManager:removeRes("common/counsellorXilian_equip_6")
end
_B(_M,"loadHeroRes",3854,"clearHeroRes",2556,"initQueue",3648,"setPage",2913)
function setHid(a,b)
local c=a:_getHeroInfo(b)
if(c==nil)then return end
a.heroInfo=a:_getHeroInfo(b)
if(a.type==TYPE_DEFAULT)then
a.button_change:setVisible(false)
a.button_takeOff:setVisible(false)
else
a.button_change:setVisible(true)
a.button_takeOff:setVisible(true)
end
a.label_name:setText(a.heroInfo:getNameWitheEvolveLevel())
a.label_ziZhi:setText(a.heroInfo["dbItem"]["item_class"])
a.label_level:setText(a.heroInfo["reinforce_level"])
local d,e,f=g.qualityColourConst.getColourByQualityId(a.heroInfo:getQuality())
a.label_name:setColor(ccc3(d,e,f))
a:addHeroView()
end
function setItem(a,b)
local c=b
if(c==nil)then return end
a.heroInfo=c
if(a.type~=TYPE_FORMATION)then
a.button_change:setVisible(false)
a.button_takeOff:setVisible(false)
else
a.button_change:setVisible(true)
a.button_takeOff:setVisible(true)
end
if(a.type==TYPE_PREVIEW2)then
if require("game.modules.counsellor.bag.BagCounsellorProxy"):ins():canCompose(a.heroInfo.dbItem.id)then
a.labelFragmentTitle:setVisible(true)
a.imageFragment:setVisible(true)
local d=a.heroInfo.dbItem.fragment_id
local e=g.mainData.bagData:getNumByTempId(d)
local f=g.databaseManager.counsellorFragmentInfoReader:getRowById(d)
a.barFragment:setPercent(100*e/f.frag_count)
a.labelFragment:setText(e.."/"..f.frag_count)
else
a.labelFragmentTitle:setVisible(false)
a.imageFragment:setVisible(false)
end
else
a.labelFragmentTitle:setVisible(false)
a.imageFragment:setVisible(false)
end
a.label_name:setText(a.heroInfo:getName())
a.label_ziZhi:setText(a.heroInfo["dbItem"]["item_class"])
a.label_level:setText(a.heroInfo["reinforce_level"])
local h,i,j=g.qualityColourConst.getColourByQualityId(a.heroInfo:getQuality())
a.label_name:setColor(ccc3(h,i,j))
a._star1:setStarNumShort(a.heroInfo.advance_level)
a:addHeroView()
end
_B(_M,"_getHeroInfo",1372)
function setTabBtnListVisible(a)
a.tabButtons:resetBtnVisible()
local b={}
if(a.type==TYPE_PREVIEW2 or a.type==TYPE_PREVIEW1)then
b[PAGE_LEVELUP]=true
b[PAGE_ADVANCE]=true
b[PAGE_AWAKE]=true
b[PAGE_WASH]=true
elseif a.type==TYPE_PREVIEW3 then
b[PAGE_LEVELUP]=true
b[PAGE_ADVANCE]=true
b[PAGE_AWAKE]=true
b[PAGE_WASH]=true
b[PAGE_GUIDE]=true
end
if(next(b))then
a.tabButtons:setBtnVisible(b)
end
end
_B(_M,"bagUpdate",179)
function setRedPoint(a)
do return end
a.image_level_redpoint:setVisible(false)
a.image_star_redpoint:setVisible(false)
if(a.heroInfo["isProtagonist"]==false)then
local b=HeroProxy:ins():isHeroCanLevelUp(a.heroInfo)
a.image_level_redpoint:setVisible(b)
end
if(a.heroInfo:isCanProgress())then
local c=HeroProxy:ins():isHeroCanProgress(a.heroInfo)
end
local d=g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_29)
if(d and a.heroInfo["record"]["hero_destiny_ids"])then
local e=HeroProxy:ins():isHeroCanUpStar(a.heroInfo)
a.image_star_redpoint:setVisible(e)
end
a.image_awakeRed:setVisible(false)
if(g.mainData.userdata:isOpenHeroAwake()and a.heroInfo["record"]["hero_awake_open"]==1)then
local f=HeroProxy:ins():isCanAwake(a.heroInfo)
a.image_awakeRed:setVisible(f)
end
a.image_goldRed:setVisible(false)
if a.heroInfo:isCanUpGold()then
local h=HeroProxy:ins():isCanUpGold(a.heroInfo)
a.image_goldRed:setVisible(h)
end
a.image_pillRed:setVisible(false)
if a.heroInfo:isCanUpPill()then
local i=HeroPillProxy:ins():checkRedPoint(a.heroInfo)
a.image_pillRed:setVisible(i)
end
a:updateButtonBreach()
a:updateButtonPill()
a:updateButtonJointSkill()
a:updateButtonDarkGold()
a:updateButtonPurpleGold()
a:updateButtonColorGold()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_counsellor_hero_main")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.label_name=a.panel:getUIByName("Label_name")
a.label_ziZhi=a.panel:getUIByName("Label_zizhi")
a.label_level=a.panel:getUIByName("Label_level")
a.button_change=a.panel:getUIByName("Button_change")
a.imageChangeRed=a.panel:getUIByName("Image_change_redpoint")
a.button_takeOff=a.panel:getUIByName("Button_takeOff")
a.panel_hero=a.panel:getUIByName("Panel_counsellor_hero")
a.button_back=a.panel:getUIByName("Button_back")
a.imageLevelRed=a.panel:getUIByName("Image_level_redpoint")
a.imageStarRed=a.panel:getUIByName("Image_shengxing_redpoint")
a.imageWashRed=a.panel:getUIByName("Image_xilian_redpoint")
a.listViewInfo=a.panel:getUIByName("ListView_info_show")
a.panelLevelUp=a.panel:getUIByName("Panel_level_up_bg")
a.panelStar=a.panel:getUIByName("Panel_star_up_bg")
a.panelGuide=a.panel:getUIByName("Panel_get_way")
a.panelGuide:setVisible(false)
a.panelAwake=a.panel:getUIByName("Panel_juexing")
for b=1,4 do
a["lbLvAttrName"..b]=a.panel:getUIByName("Label_attrName"..b)
a["lbLvAttr"..b]=a.panel:getUIByName("Label_attr"..b)
a["lbLvAttrAdd"..b]=a.panel:getUIByName("Label_attrAdd"..b)
a["lbStarAttrName"..b]=a.panel:getUIByName("Label_att_name"..b)
a["lbStarAttr"..b]=a.panel:getUIByName("Label_att_old"..b)
a["lbStarAttrNew"..b]=a.panel:getUIByName("Label_att_new"..b)
end
a.imageLevelUpItem=a.panel:getUIByName("Image_exp1")
a.imageLevelUpItemPlus=a.panel:getUIByName("Image_plus1")
a.imageStarItem=a.panel:getUIByName("Image_star_frame1")
a.labelStarMax=a.panel:getUIByName("Label_max")
a.labelStarLimit=a.panel:getUIByName("Label_levelRequire")
a.labelStarLimit:setText(lang("ui_4151"))
a.labelStarLimitNum=a.panel:getUIByName("Label_level_num")
a.panelShowStar=a.panel:getUIByName("Panel_star_bg")
a.panelShowStar1=a.panel:getUIByName("Panel_star_bg1")
a.imageStarBg2=a.panel:getUIByName("Image_star_bg2")
a._star=CounsellorAdvanceStarView:new()
a._star:regUI(a.panelShowStar,a.panelShowStar:getSize().width,1)
a._star1=CounsellorAdvanceStarView:new()
a._star1:regUI(a.panelShowStar1,a.panelShowStar1:getSize().width,1)
a.labelFragmentTitle=a.panel:getUIByName("Label_12")
a.imageFragment=a.panel:getUIByName("Image_own")
a.barFragment=a.panel:getUIByName("ProgressBar_own")
a.labelFragment=a.panel:getUIByName("Label_own")
a.listViewSkill=a.panel:getUIByName("ListView_star_skill")
a.labelStarItemNum=a.panel:getUIByName("Label_num1")
a.labelLevel=a.panel:getUIByName("Label_level")
a.labelExp=a.panel:getUIByName("Label_exp")
a.labelLevelMax=a.panel:getUIByName("Label_level_max")
a.bar=a.panel:getUIByName("ProgressBar_7")
a.progressBarAdapter=ProgressBarAdapter:new()
a.progressBarAdapter:regUI({["label_level"]=a.labelLevel,["bar"]=a.bar,["label_per"]=a.labelExp})
local c=function(b)
if b and a.item:isReinforceLimit()then
a.label_exp:setText(lang("ui_4147"))
end
end
a.progressBarAdapter.callback=c
a.levelUpItem=HeroProgressItemSlot:new()
a.starUpItem=HeroProgressItemSlot:new()
a.levelUpItem:regUi(a["imageLevelUpItem"])
a.starUpItem:regUi(a["imageStarItem"])
a.listViewGuide=a.panel:getUIByName("ListView_get_show")
a.listViewAdapterGuide=ListViewWithBaseCellAdapter:new()
a.listViewAdapterGuide:regUI(a.listViewGuide,CounsellorFragmentGuideCell,107,2,1,367,2)
a.listViewSkill:setPositionX(a.listViewSkill:getPositionX()+30)
a.listViewAdapterSkill=ListViewWithBaseCellAdapter:new()
a.listViewAdapterSkill:regUI(a.listViewSkill,CounsellorSkillIconCell,85,5,3,85,20)
a._awakeItems={}
for d=1,MAX_AWAKE_NUM do
a._awakeItems[d]=a.panel:getUIByName("Panel_lv"..d)
end
a._awake_att_name={}
a._awake_att_bef={}
a._awake_att_aft={}
for e=1,MAX_AWAKE_ATT do
a._awake_att_name[e]=a.panel:getUIByName("Label_attr_name"..e)
a._awake_att_bef[e]=a.panel:getUIByName("Label_attr_before"..e)
a._awake_att_aft[e]=a.panel:getUIByName("Label_attr_after"..e)
end
a._label_awake_bef=a.panel:getUIByName("Label_level_before")
a._label_awake_aft=a.panel:getUIByName("Label_level_after")
a._label_awake_gift=a.panel:getUIByName("Label_gift_name")
a._label_awake_giftdes=a.panel:getUIByName("Label_gift_des")
a.panel_item1=a.panel:getUIByName("Panel_item1")
a.panel_item2=a.panel:getUIByName("Panel_item2")
a._btn_awake=a.panel:getUIByName("Button_awake")
a._panel_after=a.panel:getUIByName("Panel_attr_after")
a.label_num1=a.panel:getUIByName("Label_num11")
a.label_num2=a.panel:getUIByName("Label_num21")
a.button_awake=a.panel:getUIByName("Button_awake")
a.awake_red=a.panel:getUIByName("Image_juexing_redpoint")
a.label_awake_max=a.panel:getUIByName("Label_juexing_max")
a.image_unlock=a.panel:getUIByName("Image_giftUnlock")
g.util.addLabelStroke(a.label_num1,ccc3(0,0,0))
g.util.addLabelStroke(a.label_num2,ccc3(0,0,0))
a.image_juexing_bg=a.panel:getUIByName("Image_juexing_bg")
if(a.type==TYPE_DEFAULT)then
end
a:setStroke()
a._effect_util=ArmSucessEffectUtil:new()
a._effect_util:regPanel(a.panel)
a.adapterInsMap[PAGE_INFO]=a.listViewInfo
a.adapterInsMap[PAGE_LEVELUP]=a.panelLevelUp
a.adapterInsMap[PAGE_ADVANCE]=a.panelStar
a.adapterInsMap[PAGE_GUIDE]=a.panelGuide
a.adapterInsMap[PAGE_AWAKE]=a.panelAwake
end
_B(_M,"addResourceUI",4650)
function setStroke(a)
g.util.addLabelStrokeHex(a.label_name,"000000")
g.util.addLabelStrokeHex(a.label_level,"000000")
g.util.addLabelStrokeHex(a.label_ziZhi,"000000")
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_level"),"000000")
g.util.addLabelStrokeHex(a.panel:getUIByName("Label_zizhi"),"000000")
g.util.addLabelStrokeHex(a.labelStarItemNum,"000000")
g.util.addLabelStrokeHex(a.labelLevelMax,"191919",2)
a.panel:getUIByName("Button_change"):enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.panel:getUIByName("Button_takeOff"):enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.panel:getUIByName("Button_change"):setTitleOffsetPosition(ccp(15,0))
a.panel:getUIByName("Button_takeOff"):setTitleOffsetPosition(ccp(15,0))
a.panel:getUIByName("Button_levelUp1"):enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)
a.panel:getUIByName("Button_levelUpFive"):enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)
a.panel:getUIByName("Button_starUp"):enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)
end
function regNote(a)
regNotification(g.noteConst.FORMATION_COUNSELLOR_ON_OK,a.close,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)
regNotification(g.noteConst.COUNSELLOR_UPDATE,a.update,a)
end
function removeNote(a)
removeNotification(g.noteConst.FORMATION_COUNSELLOR_ON_OK,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
removeNotification(g.noteConst.COUNSELLOR_UPDATE,a)
end
function onHeroOnOk(a)a.is_not_send_attr=true a:close()end
function addHeroView(a)
a:removeHeroView()
if(a.heroInfo:getLihuiId()and g.mainData.configData:getConfig("hero_show_lihui"))then
a:addLihuiSprite()
else
a:addArmature()
end
end
function addLihuiSprite(a)
a.armature=LihuiSprite:new()
a.armature:setId(a.heroInfo:getLihuiId())
a.panel_hero:addChild(a.armature)
a.armature:setPosition(ccp(145,12-40))
a.armature:setScale(0.85)
end
function addArmature(a)
local b=a.heroInfo:getMotionId()
a:loadHeroRes(b)
local c=a.heroInfo["dbItem"]["spine_effect"]
local d=a.heroInfo:getMotionEffect()
local e={type=g.modelConst.MT_NPC,motion_id=b,npcData={},is_scale=a.heroInfo["record"]["is_scale"],body_effect=c,motion_effect=d}
a.armature=g.actionDisplayManager:creatActionSprite(e)
a.armature:setPosition(ccp(145,12))
a.armature:setScale(1.25)
a.panel_hero:addNode(a.armature)
end
function onProgressOk(a)a.label_name:setText(a.heroInfo:getName())end
function playEffect(a,b,c)
local d=a.panel_hero
local e=a.imageLevelUpItem
UIEffectUtil:playArmatureOnce("wujiangshengji_bao",nil,ccp(40,40),1,e,2)
local f,h=e:getPositionX()+40,e:getPositionY()+40
local i=a.panel:getUIByName("Image_consume_bg")
g.bezierGrainUtil:startMotion(i,"jsonUI/publicSource/icon/public_icon_bezier.png",10,0.5,0.01,ccp(f,h),ccp(-255,80),ccp(f-40,h+150),ccp(f-130,h+75),
0.7,0.1,nil,callback)
AudioEngine.playEffectByID(404)
if b then
b()
end
end
function levelUp(a,b)
if a.heroInfo:isCanUpLevel(true)then
a.proxy:levelUp(a.heroInfo,b,function(b)
a:playEffect()
if b>0 then
a:playLvUpEffect(b,a.heroInfo:getReinforceAdd(b))
a:addLvUpSound()
end
end)
end
end
function starUp(a)
if a.heroInfo:isCanUpStar(true)then
a.proxy:starUp(a.heroInfo,function(b)
g.moduleManager.open(g.panelNameConst.counsellorStarOkPanel,{item=a.heroInfo})
end)
end
end
_B(_M,"addLvUpSound",776)
function playLvUpEffect(a,b,c)
local d=function()
if a._effect_util then
local d=function()FormationTipUtil:showFcTip()end
local e=nil
a._effect_util:playSucessEffect("shengji",b,c,d,nil,nil,e)
if(a.armature.class_name~="LihuiSprite")then
a.armature:setCallBack(function()a:onPlayVictoryFinish()end)
a.armature:playArmature(g.fightConst.VICTORY_)
end
end
end
if(a.armature.class_name~="LihuiSprite")then
UIEffectUtil:playArmatureOnce("wujiangshengji_shengji_up",nil,ccp(140,0),1,a.panel_hero)
UIEffectUtil:playArmatureOnce("wujiangshengji_shengji_down",nil,ccp(140,30),1,a.panel_hero,-1,d)
else
UIEffectUtil:playArmatureOnce("wjlihuisjTX_renwu",nil,ccp(170,90),1,a.panel_hero,1,d)
end
end
_B(_M,"onPlayVictoryFinish",2341,"playStarUpEffect",5443)
function removeHeroView(a)
if(a.armature)then
if a.armature.class_name=="LihuiSprite"then
a.armature:dispose()
end
if a.armature:getParent()then
a.armature:removeFromParentAndCleanup(true)
end
a.armature=nil
end
if a.armatureRotate then
if a.armatureRotate.class_name=="LihuiSprite"then
a.armatureRotate:dispose()
end
if a.armatureRotate:getParent()then
a.armatureRotate:removeFromParentAndCleanup(true)
end
a.armatureRotate=nil
end
end
function createEventTable(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_change"]=function()a:onButtonChange()end
b["Button_takeOff"]=function()a:onButtonTakeOff()end
b["Button_levelUpFive"]=function()a:levelUp(5)end
b["Button_levelUp1"]=function()a:levelUp(1)end
b["Button_starUp"]=function()a:starUp()end
b["Button_preview"]=function()g.moduleManager.open(g.panelNameConst.counsellorStarPreviewPanel,a.heroInfo)end
b["Image_exp1"]=function()a:onTouchLevelItem()end
b["Image_star_frame1"]=function()a:onTouchStarItem()end
b["Button_awake"]=function()a:onButtonAwake()end
b["Button_yulan"]=function()a:onButtonYulan()end
b["Panel_item1"]=function()a:onPanelItem1()end
b["Panel_item2"]=function()a:onPanelItem2()end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_change"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_takeOff"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_levelUpFive"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_levelUp1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_starUp"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_exp1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_star_frame1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_preview"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_awake"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_yulan"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function onTouchLevelItem(a)
local b=a.heroInfo.dbItem.exp_cost
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=b})
end
function onTouchStarItem(a)
local b=a.heroInfo.advance_level
local c=b+1
if b>=a.heroInfo:starLimit()then
c=b
end
local d=a.heroInfo.dbItem.star_cost[c]
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=d[1]})
end
_B(_M,"removeHeroSound",2585,"playHeroSound",3213)
function touchChangeHero(a)
a.uiAdapter:_update(a.heroInfo)
a:removeHeroSound()
a:playHeroSound()
a:setTabBtnListVisible()
end
function onButtonChange(a)
g.moduleManager.open(g.panelNameConst.counsellorChoosePanel,{index=a.heroInfo.formationPos})
end
function onButtonTakeOff(a)
a:removeHeroSound()
a.proxy:sendRemoveCounsellor(a.heroInfo.formationPos)
end
function initTabButtons(a,b)
local c=a.panel:getUIByName("Button_information")
local d=a.panel:getUIByName("Button_levelUp")
local e=a.panel:getUIByName("Button_shengxing")
local f=a.panel:getUIByName("Button_huoqutujing")
local g=a.panel:getUIByName("Button_juexing")
local h=a.panel:getUIByName("Button_xilian")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local i={}
i[c]=5
i[d]=5
i[e]=5
i[f]=5
i[g]=5
i[h]=5
a.tabButtons:setTouchBeginSoundMap(i)
local j={c,d,e,f,g,h}
a.btnList=j
for k,l in ipairs(j)do
end
local m={}
m[c]=function()a:_tabBtnsHandler(1)end
m[d]=function()a:_tabBtnsHandler(2)end
m[e]=function()a:_tabBtnsHandler(3)end
m[f]=function()a:_tabBtnsHandler(4)end
m[g]=function()a:_tabBtnsHandler(5)end
m[h]=function()a:_tabBtnsHandler(6)end
a.tabButtons:setButtons(m)
a.tabButtons:setDefaultSelect(j[b])
a.tabButtons:setBtnList(j)
a:setTabBtnListVisible()
end
_B(_M,"changeTabButtonsDefaultSelect",1597,"_tabBtnsHandler",1503)
function showUIAdapter(a,b)
if(a.uiAdapter)then
if a.uiAdapter.panel then
a.uiAdapter.panel:setVisible(false)
else
a.uiAdapter:setVisible(false)
end
end
a.page=b
a.uiAdapter=a:getUIAdapter(b)
a:update()
end
function getUIAdapter(a,b)
local c=a.adapterInsMap[b]
if(c==nil)then
local d=a.adapterMap[b]
c=d:new()
a.adapterInsMap[b]=c
a.panel:addChild(c.panel)
c:setHeroInfo(a.heroInfo)
elseif c._update then
c:_update(a.heroInfo)
c.panel:setVisible(true)
else
a:update()
c:setVisible(true)
end
return c
end
function update(a)
a._star:setStarNum(a.heroInfo.advance_level)
a:updateRed()
if a.page==PAGE_INFO then
a:updateInfoPage()
elseif a.page==PAGE_LEVELUP then
a:updateLevelPage()
elseif a.page==PAGE_ADVANCE then
a:updateAdvancePage()
elseif a.page==PAGE_GUIDE then
a:updateGuidePage()
elseif a.page==PAGE_AWAKE then
a:updateAwakePage()
elseif a.page==PAGE_WASH then
a.adapterInsMap[a.page]:showCostNum()
end
a:updateLihuiSprite()
a:updateBtnState()
end
function updateBtnState(a)
if a.type==TYPE_FORMATION then
a.button_change:setVisible(a.page~=PAGE_AWAKE)
a.button_takeOff:setVisible(a.page~=PAGE_AWAKE)
else
a.button_change:setVisible(false)
a.button_takeOff:setVisible(false)
end
end
function updateRed(a)
a.imageChangeRed:setVisible(false)
a.imageLevelRed:setVisible((a.proxy:isCounsellorCanLevelUp(a.heroInfo)))
a.imageStarRed:setVisible(a.heroInfo:isCanUpStar())
a.awake_red:setVisible(a:checkIsEnough())
a.imageWashRed:setVisible(a:checkWashRed())
end
function clear(a)
a.progressBarAdapter:removeTimer()
if a.listViewAdapterGuide then
a.listViewAdapterGuide:dispose()
a.listViewAdapterGuide=nil
end
sendNotification(g.noteConst.HERO_DETAIL_CLOSE)
sendNotification(g.noteConst.COUNSELLOR_PANEL_CLOSE)
g.mainData.herosData.dataChangeFlag=true
a:removeRes()
a:clearHeroRes()
if(a._resourcesUI)then
a._resourcesUI:dispose()
a._resourcesUI=nil
end
a:removeNote()
a:removeHeroView()
a.uiAdapter=nil
for b,c in pairs(a.adapterInsMap)do
if c.dispose then c:dispose()end
end
a.adapterInsMap=nil
if a._effect_util then
a._effect_util:dispose()
a._effect_util=nil
end
if a.slotItem then
a.slotItem:dispose()
end
if a.slotHero then
a.slotHero:dispose()
end
a:removeRotateItem()
if(a.is_not_send_attr)then
return
end
end
function getName(a)return g.panelNameConst.counsellorDetailPanel end
function updateInfoPage(a)
a.listViewInfo:removeAllItems()
local b=CounsellorInfoAttrItem:new()
b:setItem(a.heroInfo)
a.listViewInfo:pushBackCustomItem(b)
b=CounsellorWashAttrTipsItem:new()
b:setItem(a.heroInfo)
a.listViewInfo:pushBackCustomItem(b)
b=CounsellorInfoSkillItem:new()
b:setItem(a.heroInfo)
a.listViewInfo:pushBackCustomItem(b)
b=CounsellorInfoIntroItem:new()
b:setItem(a.heroInfo)
a.listViewInfo:pushBackCustomItem(b)
end
function updateLevelPage(a,b)
a.progressBarAdapter:removeTimer()
local c=a.heroInfo.dbItem.exp_cost
a.levelUpItem:addContent(c)
local d=g.mainData.bagData:getNumByTempId(c)
a.levelUpItem._icon.lblIconNum:setText(d)
a.levelUpItem._icon.lblIconNum:setVisible(true)
if d>0 then
a.imageLevelUpItemPlus:setVisible(false)
a.levelUpItem:setIconOpacity(false)
else
a.imageLevelUpItemPlus:setVisible(true)
a.levelUpItem:setIconOpacity(true)
end
if(b)then
local e,f,h=a:getHistoryExpInfo()
local i,j,k=a.heroInfo:getReinforceExp()
local l=a:getProgressExpMap(e,i)
local m={["lv"]=e,["exp"]=f,["total_exp"]=h}
local n={["lv"]=i,["exp"]=j,["total_exp"]=k}
a.progressBarAdapter:play(m,n,l)
a.label_exp:setText(string.format("%s/%s",j,k))
a:setHistoryExpInfo()
else
local o,p,q=a.heroInfo:getReinforceExp()
a.labelLevel:setText(o)
a.labelExp:setText(string.format("%s/%s",p,q))
a.bar:setPercent(p/q*100)
end
local r=a.heroInfo
a.labelLevelMax:setVisible(r:levelLimit()<=r.reinforce_level)
a.labelExp:setVisible(r:levelLimit()>r.reinforce_level)
local s=r.attrList
for t=1,4 do
local u=a[string.format("lbLvAttrName%s",t)]
local v=a[string.format("lbLvAttr%s",t)]
local w=a[string.format("lbLvAttrAdd%s",t)]
local x=s[t][1]
local y=lang("translate_1060")..g.databaseManager.affixReader:getName(x)
local z=g.databaseManager.affixReader:getShowValue(x,s[t][2])
local A=g.databaseManager.affixReader:getShowValue(x,a.heroInfo:getNextLevelAttr(x))
u:setText(y)
v:setText(z)
w:setText(A and string.format("+%s",A)or"")
end
end
function setHistoryExpInfo(a)a.v1,a.v2,a.v3=a.heroInfo:getReinforceExp()end
_B(_M,"getHistoryExpInfo",1221,"getProgressExpMap",3965)
function updateAdvancePage(a)
local b=a.heroInfo.advance_level
a._star1:setStarNumShort(b)
local c=b+1
if b>=a.heroInfo:starLimit()then
c=b
a.labelStarMax:setVisible(true)
a.labelStarLimit:setVisible(false)
a.imageStarBg2:setVisible(false)
else
a.labelStarMax:setVisible(false)
a.imageStarBg2:setVisible(true)
local d=a.heroInfo.dbItem.star_need_level[c]
if a.heroInfo.reinforce_level>=d then
a.labelStarLimit:setVisible(false)
else
a.labelStarLimitNum:setText(d)
a.labelStarLimit:setVisible(true)
end
end
local e=a.heroInfo.dbItem.star_cost[c]
local f=a.proxy:getCounsellorItemMaterialNum(e[1],a.heroInfo)
local h
if(f<e[2])then
h=ccc3(0xdc,0x37,0x37)
else
h=ccc3(0xff,0xff,0xff)
end
a.starUpItem:addContent(e[1])
a.starUpItem:setIconOpacity(f==0)
a.labelStarItemNum:setText(string.format("%s/%s",f,e[2]))
a.labelStarItemNum:setColor(h)
local i=a.heroInfo
local j=i.attrList
for k=1,4 do
local l=a[string.format("lbStarAttrName%s",k)]
local m=a[string.format("lbStarAttr%s",k)]
local n=a[string.format("lbStarAttrNew%s",k)]
local o=j[k][1]
local p=g.databaseManager.affixReader:getName(o)
local q=g.databaseManager.affixReader:getShowValue(o,j[k][2])
local r=g.databaseManager.affixReader:getShowValue(o,a.heroInfo:getNextStarAttr(o))
l:setText(lang("translate_1060")..p)
m:setText(q)
local s
if r then
s=g.databaseManager.affixReader:getShowValue(o,j[k][2]+a.heroInfo:getNextStarAttr(o))
end
n:setText(r and s or"")
end
local t={{item=a.heroInfo,level=0},{item=a.heroInfo,level=0}}
for u=1,a.heroInfo:starLimit()do
local v=a.heroInfo.dbItem.star_gift[u]
local w=v~=0 and g.databaseManager.herogiftReader:getRowById(v)
if v~=0 and(not w.replace_common_skill)and(not w.replace_anger_skill)then
table.insert(t,{item=a.heroInfo,isTrigger=true,level=u})
end
if a.heroInfo.dbItem.star_gift_new[u]~=0 then
table.insert(t,{item=a.heroInfo,level=u})
end
end
a.listViewAdapterSkill:resetData(t)
end
function updateGuidePage(a)
a.listViewAdapterGuide:resetData(a:checkStronghLink(a.heroInfo.dbItem))
end
_B(_M,"checkStronghLink",7198,"sortCopy",7014)
function updateAwakePage(a)
a:updateAwakeAttr()
a:updateAwakeGift()
a:updateAwakeeffect()
a:updateAwakeCost()
a:initRotateList()
end
function updateAwakeGift(a)
local b=a.heroInfo:isMaxAwake()
if b then
a._label_awake_gift:setVisible(false)
a._label_awake_giftdes:setVisible(false)
else
local c=g.databaseManager.counsellorInfoReader:getNextGift(a.heroInfo.dbItem.id,a.heroInfo.counsellor_awake+1)
local d=g.databaseManager.counsellorAwakeReader:getRowById(c["id"]).name
local e=g.databaseManager.herogiftReader:getRowById(c["giftId"])
a._label_awake_gift:setVisible(true)
a._label_awake_giftdes:setVisible(true)
a._label_awake_gift:setText(string.format(lang("translate_4225"),e["name"],d))
a._label_awake_giftdes:setText(e["des"])
end
end
function updateAwakeAttr(a)
a.attrMap_before={}
a.attrMap_after={}
local b=a.heroInfo.counsellor_awake
local c=g.databaseManager.counsellorAwakeReader
local d=c:getRowById(1).level_att
local e=a.heroInfo:isMaxAwake()
if b==0 then
a._label_awake_bef:setText(lang("ui_2113"))
a._label_awake_aft:setText(c:getRowById(1).name)
a.attrMap_after=g.databaseManager.counsellorInfoReader:getAwakeAttr(a.heroInfo.dbItem.id,a.heroInfo.dbItem.awake_level_up[1])
else
a.attrMap_before=g.databaseManager.counsellorInfoReader:getAwakeAttr(a.heroInfo.dbItem.id,a.heroInfo.counsellor_awake)
a._label_awake_bef:setText(c:getRowById(b).name)
if e then
a._panel_after:setVisible(false)
else
a.attrMap_after=g.databaseManager.counsellorInfoReader:getAwakeAttr(a.heroInfo.dbItem.id,a.heroInfo.counsellor_awake+1)
a._label_awake_aft:setText(c:getRowById(b+1).name)
end
end
for f=1,4 do
local h=d[f][1]
local i=g.databaseManager.affixReader:getName(h)
a._awake_att_name[f]:setText(i)
if b==0 then
a._awake_att_bef[f]:setText(0)
else
a._awake_att_bef[f]:setText(a.attrMap_before[h])
end
if not e then
local j=d[f][1]
a._awake_att_aft[f]:setText(a.attrMap_after[j])
if((a.attrMap_after[j]or 0)>(a.attrMap_before[j]or 0))then
a._awake_att_aft[f]:setColor(ccc3(0x2f,0xf1,0x35))
else
a._awake_att_aft[f]:setColor(ccc3(0xff,0xf8,0xd0))
end
end
end
end
_B(_M,"updateAwakeeffect",2)
function updateAwakeCost(a)
if(not a._hasInitAwakeCost)or(not a["slot_item"])then
a.slotItem=HeroProgressItemSlot:new()
a.slotItem:regUi(a.panel_item1)
a.slotHero=HeroProgressItemSlot:new()
a.slotHero:regUi(a.panel_item2)
a._hasInitAwakeCost=true
end
if(a.heroInfo:isMaxAwake())then
a.panel_item1:setVisible(false)
a.label_num1:setVisible(false)
a.panel_item2:setVisible(false)
a.label_num2:setVisible(false)
a.button_awake:setVisible(false)
a.label_awake_max:setVisible(true)
a.image_unlock:setVisible(false)
return
end
a.button_awake:setVisible(true)
a.label_awake_max:setVisible(false)
a.image_unlock:setVisible(true)
local b=a.heroInfo.counsellor_awake+1
local c=g.databaseManager.counsellorAwakeReader:getRowById(b)
local d=c["cost"][1]
local e=c["cost"][2]
if(d and d[3]>0)then
a.panel_item1:setVisible(true)
a.label_num1:setVisible(true)
local f,h=d[2],d[3]
a.slotItem:addContent(f)
a.label_num1:setText(string.format("%s/%s",g.mainData.bagData:getNumByTempId(f),h))
if(g.mainData.bagData:getNumByTempId(f)<h)then
a.label_num1:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_num1:setColor(ccc3(0xFF,0xFF,0xFF))
end
else
a.panel_item1:setVisible(false)
a.label_num1:setVisible(false)
end
if(e and e[2]>0)then
a.panel_item2:setVisible(true)
a.label_num2:setVisible(true)
local i,j=e[2],e[3]
a.slotHero:addContent(i)
a.label_num2:setText(string.format("%s/%s",g.mainData.bagData:getNumByTempId(i),j))
if(g.mainData.bagData:getNumByTempId(i)<j)then
a.label_num2:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_num2:setColor(ccc3(0xFF,0xFF,0xFF))
end
else
a.panel_item2:setVisible(false)
a.label_num2:setVisible(false)
end
end
function getCurRankAndLevel(a,b)
if b==0 then
return 0,0
else
local c=g.databaseManager.counsellorAwakeReader:getRowById(b).star_show[1]
return c[2]==0 and c[1]-1 or c[1],c[2]==0 and MAX_AWAKE_LEVEL or c[2]
end
end
function onPanelItem1(a)
local b=a.heroInfo.counsellor_awake+1
local c=g.databaseManager.counsellorAwakeReader:getRowById(b)
local d=c["cost"][1]
local e=c["cost"][2]
if(d)then
local f,h=d[2],d[3]
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=f})
end
end
function onPanelItem2(a)
local b=a.heroInfo.counsellor_awake+1
local c=g.databaseManager.counsellorAwakeReader:getRowById(b)
local d=c["cost"][2]
if(d)then
local e,f=d[2],d[3]
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=e})
end
end
function initRotateList(a)
local b=a.heroInfo.dbItem.awake_lv_limit
local c=a.heroInfo.dbItem.awake_limit
if c>b then
a._rotateType=1
else
a._rotateType=2
end
if not a._hasInitRotate or(a._rotateType==1 and(not a._astrolabeListItemAdapter))or(a._rotateType==2 and(not a._itemsArray))then
for d=1,MAX_AWAKE_NUM do
a._awakeItems[d]:setVisible(false)
end
if c>b then
a.image_juexing_bg:setVisible(false)
local e=a.heroInfo.dbItem.awake_level_up
local f=c
a._astrolabeListItemAdapter=BaseRotateList:new(a:getTouchPriority()-100,{240,200,350,350})
a.panel_hero:addChild(a._astrolabeListItemAdapter)
a._astrolabeListItemAdapter:setPositionX(85)
a._astrolabeListItemAdapter:setScrollingScale(0.8,1)
a._astrolabeListItemAdapter:setScrollingReSpeed(10)
a._astrolabeListItemAdapter:setScrollingMoveMultipleAngle(true)
a._astrolabeListItemAdapter:setIsCirculation(true)
a._astrolabeListItemAdapter:regCb(a._moveCb,a,a._moveEndCb,a)
a._astrolabeListItemAdapter:regUI(HeroAwakeRotateItem,360/f,260,80)
local g={}
for h=1,f do
table.insert(g,{level=h,heroInfo=a.heroInfo})
end
a._astrolabeListItemAdapter:resetData(g)
local i,j=a:getCurRankAndLevel(a.heroInfo.counsellor_awake)
a._astrolabeListItemAdapter:jumpToIndex(math.min(i==0 and 1 or i,f))
else
a.image_juexing_bg:setVisible(true)
a._rotateType=2
b=6
a._itemsArray={}
for k=1,b do
a._itemsArray[k]=HeroAwakeRotateItem:new({level=k,heroInfo=a.heroInfo})
a._awakeItems[k]:setVisible(true)
a._awakeItems[k]:addChild(a._itemsArray[k])
a._itemsArray[k]:setData({level=k,heroInfo=a.heroInfo})
end
end
a._hasInitRotate=true
end
end
_B(_M,"setCanOperate",2150)
function showItemOK(a)
local b,c=a:getCurRankAndLevel(a.heroInfo.counsellor_awake)
a:showAwakeOkPanel()
a._itemsArray[b]:updateState(c>=MAX_AWAKE_LEVEL,c)
end
function showRotateItemOK(a,b)
local c,d=a:getCurRankAndLevel(a.heroInfo.counsellor_awake)
local e=a._astrolabeListItemAdapter:getCellByIndex(a._astrolabeListItemAdapter:getSelectedIndex())
if e.rank==c then
a._astrolabeListItemAdapter:scorllToIndex(c,function()a:onScrollFinish(c,d,false)end)
else
a._astrolabeListItemAdapter:scorllToIndex(c,function()a:onScrollFinish(c,d,true)end)
end
end
function showAwakeOkPanel(a)
local b=g.databaseManager.counsellorAwakeReader:getRowById(a.heroInfo.counsellor_awake)
if b["level_gift1"]or b["level_gift2"]then
local c={}
c["heroInfo"]=a.heroInfo
c["attr_before"]=a.attrMap_before_temp
c["attr_after"]=a.attrMap_after_temp
c["attr_gift"]=b["level_gift1"]or b["level_gift2"]
g.moduleManager.open(g.panelNameConst.counsellorAwakeOkPanel,c)
end
end
function onScrollFinish(a,b,c,d)
if d then
a._astrolabeListItemAdapter:jumpToIndex(math.min(b==0 and 1 or b,a.heroInfo.counsellor_awake))
end
a:showAwakeOkPanel()
a:setCanOperate(true)
local e=a._astrolabeListItemAdapter:getCellByIndex(b)
e:updateState(c>=MAX_AWAKE_LEVEL,c)
end
function onButtonAwake(a)
if(a.proxy:isAwakeOpen(a.heroInfo)==false)then
return
end
if not a:checkIsEnough()then
g.alertSuspend:showAlert(lang("translate_855"))
return
end
a.attrMap_before_temp=a.attrMap_before
a.attrMap_after_temp=a.attrMap_after
local b=nil
if a._rotateType==1 then
b=function()a:playLvUpEffect(1,a.heroInfo:getAwakeAdd())
a:showRotateItemOK(a.heroInfo.counsellor_awake)
end
else
b=function()a:playLvUpEffect(1,a.heroInfo:getAwakeAdd())
a:showItemOK(a.heroInfo.counsellor_awake)
end
end
local c=function()
AudioEngine.playEffectByID(437)
a:updateAwakeAttr()
a:updateAwakeGift()
a:updateAwakeCost()
b()
end
if a._rotateType==1 then
a:setCanOperate(false)
end
a.proxy:sendAwake(a.heroInfo,c)
end
function onButtonYulan(a)
g.moduleManager.open(g.panelNameConst.counsellorAwakeNewHeroPanel,a.heroInfo)
end
function updateLihuiSprite(a)
if(a.page==PAGE_AWAKE)then
a.armature:setVisible(false)
if a.armatureRotate then
a.armatureRotate:setVisible(true)
end
if a._rotateType==2 and a.armatureRotateLayout then
a.armatureRotateLayout:setVisible(true)
end
local b=1
if(not a._hasInitRotateLiHui)or(not a.armatureRotate)then
if(a.heroInfo:getLihuiId()and g.mainData.configData:getConfig("hero_show_lihui"))then
a.armatureRotate=LihuiSprite:new()
a.armatureRotate:setId(a.heroInfo:getLihuiId())
a.armatureRotate:setPosition(ccp(145,12-40))
a.armatureRotate:setScale(0.85)
else
b=2
local c=a.heroInfo:getMotionId()
a:loadHeroRes(c)
local d=a.heroInfo["dbItem"]["spine_effect"]
local e=a.heroInfo:getMotionEffect()
local f={type=g.modelConst.MT_NPC,motion_id=c,npcData={},is_scale=a.heroInfo["record"]["is_scale"],body_effect=d,motion_effect=e}
a.armatureRotate=g.actionDisplayManager:creatActionSprite(f)
a.armatureRotate:setScale(1.2)
a.armatureRotate:setPosition(ccp(140,30))
a.panel_hero:addNode(a.armatureRotate)
a.armatureRotateLayout=Layout:create()
a.armatureRotateLayout:setPosition(ccp(60,12))
end
if a._rotateType==1 and a._astrolabeListItemAdapter then
if b==1 then
a._astrolabeListItemAdapter:insertFixedCell(a.armatureRotate)
else
a._astrolabeListItemAdapter:insertFixedCell(a.armatureRotateLayout)
end
elseif a._rotateType==2 then
if b==1 then
a.panel_hero:addChild(a.armatureRotate)
else
a.panel_hero:addChild(a.armatureRotateLayout)
end
end
a._hasInitRotateLiHui=true
end
if a._astrolabeListItemAdapter then
a._astrolabeListItemAdapter:setVisible(true)
end
else
a.armature:setVisible(true)
if a.armatureRotate then
a.armatureRotate:setVisible(false)
end
if a._rotateType==2 and a.armatureRotateLayout then
a.armatureRotateLayout:setVisible(false)
end
if a._rotateType==1 and a._astrolabeListItemAdapter then
a._astrolabeListItemAdapter:setVisible(false)
end
end
end
_B(_M,"updateStar",8204)
function checkWashRed(a)return next(a.heroInfo.washReturn)~=nil end
function checkIsEnough(a)
if a.heroInfo:isMaxAwake()then
return false
end
local b=true
local c=a.heroInfo.counsellor_awake+1
local d=g.databaseManager.counsellorAwakeReader:getRowById(c)
local e=d["cost"][1]
local f=d["cost"][2]
if(e and e[3]>0)then
local h,i=e[2],e[3]
if(g.mainData.bagData:getNumByTempId(h)<i)then
b=false
end
end
if(f and f[2]>0)then
local j,k=f[2],f[3]
if(g.mainData.bagData:getNumByTempId(j)<k)then
b=false
end
end
return b
end
function removeRotateItem(a)
if a._itemsArray and#a._itemsArray>0 then
for b,c in pairs(a._itemsArray)do
c:dispose()
end
end
for d=1,MAX_AWAKE_NUM do
a._awakeItems[d]:removeAllChildrenWithCleanup(true)
end
a._itemsArray=nil
end end)
_R("game/modules/counsellor/CounsellorProxy",function(...) module(...,_SC"BaseProxy",_PS)
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function toString()return"CounsellorProxy"end
_B(_M,"essentialData",37)
function levelUp(a,b,c,d)
if b:isCanUpLevel(true)then
local e=b.reinforce_level
g.network:sendMsg("forge.upgradeCounsellor",function(a)
local c=a[2]["exp"]
local f=a[2]["level"]
b:setReinforceLevel(f,c)
if b.formationPos then
local h=g.mainData.heroFormationData:getCounsellorInfo(b.formationPos)
h:setCalculateFlag()
h:_calculateAttr()
end
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.COUNSELLOR_UPDATE)
if d then d(f-e)end
end,{b.id,c})
return true
end
end
function starUp(a,b,c)
if b:isCanUpStar(true)then
g.network:sendMsg("forge.upgradeCounsellorStar",function(a)
b:setAdvanceLevel(b.advance_level+1)
if b.formationPos then
local d=g.mainData.heroFormationData:getCounsellorInfo(b.formationPos)
d:setCalculateFlag()
d:_calculateAttr()
end
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.COUNSELLOR_UPDATE)
if c then c()end
end,{b.id})
return true
end
end
function getCounsellorItemMaterialNum(a,b,c)
if g.itemFactory:getItemTypeByTid(b)~=g.itemConsts.ITEM_TYPE_COUNSELLOR then
return g.mainData.bagData:getNumByTempId(b)
end
local d=g.mainData.bagData:getItemByTempId(b)
if not d then
return 0
end
local e=0
for f,h in pairs(d)do
local i=true
if c and c["id"]==h["id"]then
i=false
end
if i then
local j=h:isReinforced()
local k=h:isAdvanced()
if j or k then
i=false
end
end
if i then
e=e+1
end
end
return e
end
function sendAddCounsellor(a,b,c)
g.network:sendMsg("counsellor.add",function(a,d)
g.mainData.heroFormationData:setCounsellor(b,c)
sendNotification(g.noteConst.FORMATION_COUNSELLOR_ON_OK)
sendNotification(g.noteConst.FORMATION_COUNSELLOR_CHG_OK)
FormationTipUtil:showFcTip()
end,{c,b["id"]})
end
function sendRemoveCounsellor(a,b)
local c=g.mainData.heroFormationData.counsellor[b]
if not c then
return
end
local d,e=next(c.arms)
if e and(g.mainData.bagData:checkBagIsFullByTid(e["dbItem"]["id"]))then
return
end
g.network:sendMsg("counsellor.remove",function(a,d)
c:removeAllArms()
g.mainData.heroFormationData:setCounsellor(nil,b)
sendNotification(g.noteConst.FORMATION_COUNSELLOR_ON_OK)
sendNotification(g.noteConst.FORMATION_COUNSELLOR_CHG_OK)
FormationTipUtil:showFcTip()
end,{b})
end
function isCounsellorCanLevelUp(a,b)
if(b["reinforce_level"]>=b:levelLimit())then
return false,"level_limit"
end
local c,d,e=b:getReinforceExp()
local f=e-d
local h=b.dbItem.exp_cost
local i=g.mainData.bagData:getNumByTempId(h)
local j=g.itemFactory:getRecord(h)
local k=j["hero_provide_exp"]*i
if(f>k)then
return false,"item_limit"
end
return true
end
function isAwakeOpen(a,b)
if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_242)then
return false
end
return b.dbItem.hero_awake_open==1
end
function sendAwake(a,b,c)
g.network:sendMsg("forge.awakeCounsellor",
function(a,d)
local e=0
if b.counsellor_awake==0 then
e=b.dbItem.awake_level_up[1]
else
e=b.counsellor_awake+1
end
b:awakeLevelUp(e)
if b.formationPos then
local f=g.mainData.heroFormationData:getCounsellorInfo(b.formationPos)
f:setCalculateFlag()
f:_calculateAttr()
FormationTipUtil:showFcTip()
sendNotification(g.noteConst.COUNSELLOR_UPDATE)
end
if(c)then
c()
end
end,
{b.id})
end
function receiveReturn(a,b,c)
local d=function(d,e)a:onReceiveReturn(d,b,c)end
g.network:sendMsg(g.netConst.CS_COUNSELLOR_RECEIVERETURN,d,{b.id})
end
function onReceiveReturn(a,b,c,d)
if b=="ok"then
if d then d()end
c.washReturn={}
end
end
function unlockCounsellorWashPos(a,b,c,d)
if b.washMap[c].is_lock==false then
g.alertSuspend:showAlert(lang("translate_4339"))
return
else
cost=b.dbItem.xilian_item_unlock
for e,f in ipairs(cost)do
local h
if f[1]==g.priceTypeConst.ITEM then
h=g.spendManager:checkItemIsEnoughByInfo(f[2],f[3])
else
h=g.spendManager:checkIsEnoughByInfo(f[1],f[3])
end
if not h then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=f[2]})
return
end
end
end
local i=function(e,f)a:onUnlockCounsellorWashPos(e,b,c,d)end
g.network:sendMsg(g.netConst.CS_FORGE_UNLOCKCOUNSELLORWASHPOS,i,{b.id,c})
end
function onUnlockCounsellorWashPos(a,b,c,d,e)
if b=="ok"then
c.washMap[d].is_lock=false
sendNotification(g.noteConst.NOTE_COUNSELLOR_WASH_UNLOCK,{pos=d})
if e then e()end
end
end
function equipAttrToCounsellor(a,b,c,d)
if not(b.washTmp and next(b.washTmp))then
g.alertSuspend:showAlert(lang("translate_4340"))
return
end
local e=function(e,f)a:onEquipAttrToCounsellor(e,b,c,d)end
g.network:sendMsg(g.netConst.CS_FORGE_EQUIPATTRTOCOUNSELLOR,e,{b.id})
end
function onEquipAttrToCounsellor(a,b,c,d,e)
local f=c.washMap
c.washMap=toarray(b["wash"])
c:_calculateAttrWash()
if next(b.addReturn)then
local h=0
for i,j in pairs(b.addReturn)do
table.insert(c.washReturn,j)
h=h+j[3]
end
g.alertSuspend:showAlert(string.format(lang("translate_4341"),h))
end
if c.formationPos then
local k=g.mainData.heroFormationData:getCounsellorInfo(c.formationPos)
k:setCalculateFlag()
k:_calculateAttr()
end
for l,m in pairs(c.washMap)do
if m.attr_id and(m.attr_id~=f[l].attr_id or m.attr_num~=f[l].attr_num)then
c.washTmp={}
sendNotification(g.noteConst.NOTE_COUNSELLOR_WASH_EQUIP,{pos=l,isLvUp=e})
break
end
end
sendNotification(g.noteConst.COUNSELLOR_UPDATE)
if d then d()end
end
function washCounsellor(a,b,c)
cost=b.dbItem.xilian_cost
for d,e in ipairs(cost)do
local f
if e[1]==g.priceTypeConst.ITEM then
f=g.spendManager:checkItemIsEnoughByInfo(e[2],e[3])
else
f=g.spendManager:checkIsEnoughByInfo(e[1],e[3])
end
if not f then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=e[2]})
return
end
end
local h=function(d,e)a:onWashCounsellor(d,b,c)end
g.network:sendMsg(g.netConst.CS_FORGE_WASHCOUNSELLOR,h,{b.id})
end
function onWashCounsellor(a,b,c,d)
c.washTmp=b.washTmp
if next(b.addReturn)then
local e=0
for f,h in pairs(b.addReturn)do
table.insert(c.washReturn,h)
e=e+h[3]
end
g.alertSuspend:showAlert(string.format(lang("translate_4341"),e))
end
if d then d()end
end
function directWash(a,b,c,d,e,f)
g.network:sendMsg(g.netConst.CS_COUNSELLOR_DIRECT_WASH,function(c,d)
a:onDirectWash(c,b,f)
end,
{b.id,c,d,e})
end
function onDirectWash(a,b,c,d,e)
local f=c.washMap
c.washMap=toarray(b["wash"])
c:_calculateAttrWash()
if next(b.addReturn or{})then
local h=0
for i,j in pairs(b.addReturn)do
table.insert(c.washReturn,j)
h=h+j[3]
end
g.alertSuspend:showAlert(string.format(lang("translate_4341"),h))
end
if c.formationPos then
local k=g.mainData.heroFormationData:getCounsellorInfo(c.formationPos)
k:setCalculateFlag()
k:_calculateAttr()
end
for l,m in pairs(c.washMap)do
if m.attr_id and(m.attr_id~=f[l].attr_id or m.attr_num~=f[l].attr_num)then
sendNotification(g.noteConst.NOTE_COUNSELLOR_WASH_EQUIP,{pos=l,isLvUp=true or e})
break
end
end
if d then d()end
end end)
_R("game/modules/counsellor/CounsellorResonDonePanel",function(...) module(...,_SU"BasePanel",_PS)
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
super.ctor(a)
a.info=c.info
a:loadRes()
a:initLayout()
a:updateValue()
a:playAction12()
a:playEffect()
end
_B(_M,"loadRes",4604,"removeRes",4607,"dispose",996)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_counsellor_hero_starMaster_done")
a:addWidget(a.panel)
a:setBlackBg()
a.image_titleBg=a.panel:getUIByName("Image_titileBg")
a.image_bg_attr=a.panel:getUIByName("Image_bg_attr")
a.image_hammer1=a.panel:getUIByName("Image_hammer1")
a.image_pointBig=a.panel:getUIByName("Image_pointBig")
a.label_condition=a.panel:getUIByName("Label_condition")
a.label_beforeName=a.panel:getUIByName("Label_beforeName")
a.label_afterName=a.panel:getUIByName("Label_afterName")
a.image_beforeName=a.panel:getUIByName("Image_beforeName")
a.image_afterName=a.panel:getUIByName("Image_afterName")
a.panel_light=a.panel:getUIByName("Panel_light")
a.Label_before_attr1=a.panel:getUIByName("Label_before_attr1")
end
_B(_M,"playEffect",7200)
function updateValue(a)
a.label_condition:setText(string.format(lang("translate_4214"),a.info.unLockArmLv))
local b=g.databaseManager.herogiftReader:getRowById(a.info.unLockGiftId)
local c=b.des
a.Label_before_attr1:setText(c)
a.label_beforeName:setText(string.format(lang("translate_4211"),a.info.oldLv))
a.label_afterName:setText(string.format(lang("translate_4211"),a.info.newLv))
end
_B(_M,"playAction",2,"playAction12",5886)
function getName(a)return g.panelNameConst.counsellorResonDonePanel end end)
_R("game/modules/counsellor/CounsellorResonancePanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CounsellorProxy=_RM"counsellor.CounsellorProxy"
ArmConst=_RC"ArmConst"
CounsellorResonceCell=_RM"counsellor.component.CounsellorResonceCell"
PetItemIcon=_RS"itemIcon.CounsellorArmItemIcon"
INDEXES={2,1,4,3}
function getName(a)return g.panelNameConst.counsellorResonancePanel end
function ctor(a,b,c)
super.ctor(a)
a.index=c.index
a.proxy=CounsellorProxy:ins()
a.counsellorInfo=g.mainData.heroFormationData.counsellor[a.index]
a:dataReady()
end
function dataReady(a)
a:loadRes()
a:_initLayout()
a:setOutSideClose(true)
a:addNoter()
a:panelReady()
end
_B(_M,"loadRes",2,"removeRes",2)
function addNoter(a)regNotification(g.noteConst.COUNSELLOR_ARM_UPDATE,a.update,a)end
function removeNoter(a)
if hasNotification(g.noteConst.COUNSELLOR_ARM_UPDATE,a)then
removeNotification(g.noteConst.COUNSELLOR_ARM_UPDATE,a)
end
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_counsellor_hero_starMaster")
a:initWidgetVariables(a.panel)
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.image_head2=a.panel:getUIByName("Image_helmet1")
a.image_head1=a.panel:getUIByName("Image_helmet2")
a.image_head4=a.panel:getUIByName("Image_helmet3")
a.image_head3=a.panel:getUIByName("Image_helmet4")
for b=1,#INDEXES do
a["imgSlot"..b]=a.panel:getUIByName("Image_slot"..INDEXES[b])
a["arrow"..b]=a.panel:getUIByName("Image_slot_arrow"..INDEXES[b])
a["pro_starLv"..b]=a.panel:getUIByName("ProgressBar_lvnow"..INDEXES[b])
a["lab_starLv"..b]=a.panel:getUIByName("Label_lv_num"..INDEXES[b])
a["lab_slotName"..b]=a.panel:getUIByName("Label_slotName"..INDEXES[b])
a["lab_heroName"..b]=a.panel:getUIByName("Label_heroName"..INDEXES[b])
if a["icon_head"..b]then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
a["icon_head"..b]=PetItemIcon:new()
a["image_head"..b]:addChild(a["icon_head"..b],1)
local c=a["image_head"..b]:getContentSize()
a["icon_head"..b]:setPosition(ccp(-c.width/2,-c.height/2))
end
a.Label_counsellor_title=a.panel:getUIByName("Label_counsellor_title")
a.Label_before_lv=a.panel:getUIByName("Label_before_lv")
a.Label_after_lv=a.panel:getUIByName("Label_after_lv")
a.Label_lvup_need=a.panel:getUIByName("Label_lvup_need")
a.Label_after_need=a.panel:getUIByName("Label_after_need")
a.Label_before_need=a.panel:getUIByName("Label_before_need")
a.ListView_before_attr1=a.panel:getUIByName("ListView_before_attr1")
a.ListView_after_attr1=a.panel:getUIByName("ListView_after_attr1")
a:initPanel()
end
function createTabEvent(a)
local b={}
b["Image_slot1"]=function()a:onSlot(2)end
b["Image_slot2"]=function()a:onSlot(1)end
b["Image_slot3"]=function()a:onSlot(4)end
b["Image_slot4"]=function()a:onSlot(3)end
return b
end
function createTabSound(a)
local b={}
b["Image_slot1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_slot2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_slot3"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_slot4"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function initPanel(a)
a:refreshIcon()
a:refreshLeftInfo()
a:refreshRightInfo()
end
_B(_M,"refreshPanel",2)
function refreshIcon(a)
local b=a.counsellorInfo and a.counsellorInfo:getCounsellorItem()
local c=g.databaseManager.counsellorArmInfoReader:getMaxStar()
local d=a.counsellorInfo:getMinStarOfArms()
local e=c
if d<c then
local f=g.databaseManager.counsellorArmResonReader:getCurLv(d)
local h=g.databaseManager.counsellorArmResonReader:getGiftIdByLevel(f+1)
e=h[1]
end
for i=1,#INDEXES do
local j=a.counsellorInfo and a.counsellorInfo:getArm(i)
if j then
a["icon_head"..i]:setItemInfo(j,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
a["icon_head"..i]:showStar()
a["icon_head"..i]:showEffect()
a["icon_head"..i]:showLevel(j.reinforce_level)
a["icon_head"..i]:setVisible(true)
local k=j.advance_level
local l=(((k/e)>1)and{1}or{(k/e)})[1]
a["pro_starLv"..i]:setPercent((k/e)*100)
a["lab_starLv"..i]:setText(string.format("%s/%s",k,e))
a["lab_slotName"..i]:setText(b.dbItem.name)
a["lab_heroName"..i]:setText(j.dbItem.name)
a["lab_slotName"..i]:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a["lab_heroName"..i]:setColor(ccc3(g.qualityColourConst.getColourByQualityId(j.dbItem.quality)))
else
a["icon_head"..i]:setVisible(false)
end
end
end
function refreshLeftInfo(a)
local b=a.counsellorInfo:getMinStarOfArms()
local c=g.databaseManager.counsellorArmResonReader:getCurLv(b)
a.Label_counsellor_title:setText(string.format(lang("translate_4211"),c));
a.Label_before_lv:setText(string.format(lang("translate_4211"),c));
a.Label_before_need:setVisible(c==0)
local d=g.databaseManager.counsellorArmResonReader:getGiftByLevel(c,c)
local e=CounsellorResonceCell:new()
e:setData(d)
a.ListView_before_attr1:pushBackCustomItem(e)
end
function refreshRightInfo(a)
local b=a.counsellorInfo:getMinStarOfArms()
local c=g.databaseManager.counsellorArmResonReader:getCurLv(b)
local d=g.databaseManager.counsellorArmInfoReader:getMaxStar()
if b>=d then
a.Label_after_need:setVisible(true)
a.Label_after_lv:setVisible(false)
a.Label_lvup_need:setVisible(false)
a.ListView_after_attr1:setVisible(false)
else
a.Label_after_need:setVisible(false)
local e=g.databaseManager.counsellorArmResonReader:getGiftIdByLevel(c+1)
local f=e[1]
a.Label_after_lv:setText(string.format(lang("translate_4211"),c+1))
a.Label_lvup_need:setText(string.format(lang("translate_4212"),f))
local h=g.databaseManager.counsellorArmResonReader:getGiftByLevel(c,c+1)
local i=CounsellorResonceCell:new()
i:setData(h)
a.ListView_after_attr1:pushBackCustomItem(i)
end
end
function onSlot(a,b)
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_207,true)==false then
return
end
local c=a.counsellorInfo and a.counsellorInfo:getArm(b)
if c then
g.moduleManager.open(g.panelNameConst.counsellorArmMainPanel,{c,ArmConst.OP_PROGRESS})
else
end
end
function update(a)a:refreshIcon()end
_B(_M,"dispose",1684) end)
_R("game/modules/counsellor/CounsellorSkillInfoPanel",function(...) module(...,_SU"BasePanel",_PS)
function ctor(a,b,c)
super.ctor(a,b,c)
a.pos=c[2]or ccp(800,200)
a.counsellorItem=c[1]
if not a.counsellorItem then
local d=require("game.struct.item.CounsellorItem"):new()
d:initDataByTid(4300001)
a.counsellorItem=d
end
a.index=c[3]or 1
a.isTrigger=c[4]
a:initLayout()
a:setOutSideClose(true,true,true)
end
function initLayout(a)
local b=a.counsellorItem
local c=false
local d=false
local e=b.advance_level
local f=a.counsellorItem:starLimit()
for h,i in ipairs(a.counsellorItem.dbItem.star_gift)do
if i~=0 then
local j=g.databaseManager.herogiftReader:getRowById(i)
if j.replace_common_skill then
c=true
elseif j.replace_anger_skill then
d=true
end
end
end
local k=(a.index==1)and c
k=k or((a.index==2)and d)
a.panel=g.baseJsonUI:new("UI_counsellor_hero_skill_tips")
a.panel:setTouchEnabled(false)
a:addWidget(a.panel)
a.panel:setAnchorPoint(ccp(1,0.5))
a.panel:setPosition(a.pos)
a.imageBg=a.panel:getUIByName("Image_bg")
a.imageBg:setOpacity(255)
a.imageFrame=a.panel:getUIByName("Image_skill_frame")
a.imageIcon=a.panel:getUIByName("Image_skill_icon")
a.labelName=a.panel:getUIByName("Label_skill_name")
a.labelLevel=a.panel:getUIByName("Label_skill_level")
a.labelType=a.panel:getUIByName("Label_skill_type")
a.imageLine=a.panel:getUIByName("Image_line")
a.listView1=a.panel:getUIByName("ListView_des_show")
a.listView2=a.panel:getUIByName("ListView_star_show")
a.panel1=a.panel:getUIByName("Panel_star_title_bg")
if not k then
local l=a.panel:getSize()
a.imageBg:setSize(CCSize(l.width,l.height-220))
a.imageFrame:setPositionY(a.imageFrame:getPositionY()-220/2)
a.imageIcon:setPositionY(a.imageIcon:getPositionY()-220/2)
a.labelName:setPositionY(a.labelName:getPositionY()-220/2)
a.labelLevel:setVisible(false)
a.labelType:setPositionY(a.labelType:getPositionY()-220/2)
a.imageLine:setPositionY(a.imageLine:getPositionY()-220/2)
a.listView1:setPositionY(a.listView1:getPositionY()-220/2)
a.listView2:setVisible(false)
a.panel1:setVisible(false)
a.panel:setSize(CCSize(l.width,l.height-220))
a.panel:setPositionY(a.panel:getPositionY()-110)
else
local m=0
local n={}
for o,p in ipairs(a.counsellorItem.dbItem.star_gift)do
if p~=0 then
local q=g.databaseManager.herogiftReader:getRowById(p)
local r=(a.index==1 and q.replace_common_skill)
r=r or(a.index==2 and q.replace_anger_skill)
if r then
local s=a.index==1 and q.replace_common_skill
s=s or(a.index==2 and q.replace_anger_skill)
table.insert(n,{o,s})
if o<=e then
m=o
end
end
end
end
local t=0
local u=50
local v=a.index==1
for w,x in ipairs(n)do
local y=x[2]
local z=a:getColor(e>=x[1])
if e>=x[1]then
t=w
end
local A=g.databaseManager.skillReader:getRowById(y)
local B=A.desc
local C=a:createCell2(B,x[1],z,v)
u=C:getSize().height
a.listView2:pushBackCustomItem(C)
end
local D=a.listView2:getSize().height
print(u,t,#n,D,u*t/(u*#n-D)*100)
a.listView2:setOpacity(0)
g.uiEffectUtil:delayDoCallback(a.listView2,0,function()
a.listView2:setOpacity(255)
local b=u*t/(u*#n-D)*100
a.listView2:jumpToPercentVertical(b>100 and 100 or b)
end)
end
local E
local F
local G
if a.index==1 then
a.labelType:setText(lang("translate_3537"))
local H=1
local I=g.databaseManager.skillReader:getRowById(b.dbItem.com_atk)
local J
for K=1,e do
if a.counsellorItem.dbItem.star_gift[K]~=0 then
local L=g.databaseManager.herogiftReader:getRowById(a.counsellorItem.dbItem.star_gift[K])
if L.replace_common_skill then
H=H+1
J=a.counsellorItem.dbItem.star_gift[K]
end
end
end
if J then
local M=g.databaseManager.herogiftReader:getRowById(J)
I=g.databaseManager.skillReader:getRowById(M.replace_common_skill)
end
a.labelName:setText(I.name)
E=I.desc
F=a:getColor(not b.isFake)
G=I.icon
a.labelLevel:setText(string.format(lang("translate_3552"),H))
elseif a.index==2 then
a.labelType:setText(lang("ui_4136"))
local N=1
F=a:getColor(not b.isFake)
local O=g.databaseManager.skillReader:getRowById(b.dbItem.angry_atk)
local P
for Q=1,e do
if a.counsellorItem.dbItem.star_gift[Q]~=0 then
local R=g.databaseManager.herogiftReader:getRowById(a.counsellorItem.dbItem.star_gift[Q])
if R.replace_anger_skill then
N=N+1
P=a.counsellorItem.dbItem.star_gift[Q]
end
end
end
if P then
local S=g.databaseManager.herogiftReader:getRowById(P)
O=g.databaseManager.skillReader:getRowById(S.replace_anger_skill)
end
E=O.desc
a.labelName:setText(O.name)
G=O.icon
a.labelLevel:setText(string.format(lang("translate_3552"),N))
else
local T
if a.isTrigger then
T=g.databaseManager.herogiftReader:getRowById(b.dbItem.star_gift[a.index-2])
else
T=g.databaseManager.herogiftReader:getRowById(b.dbItem.star_gift_new[a.index-2])
end
E=T.des
G=T.icon
a.labelName:setText(T.name)
a.labelType:setText("")
F=a:getColor(a.index<=e+2)
end
a.imageIcon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,G))
local U=a:createCell(E,F)
a.listView1:pushBackCustomItem(U)
local V=a.panel:getSize().height
local W=g.config.design_h
local X=a.panel:getPositionY()
if not k then
V=V+220
end
if X+V/2>W then
a.panel:setPositionY(W-V/2)
else
if not k then
V=V-440
end
if X-V/2<0 then
a.panel:setPositionY(V/2)
end
end
end
function getColor(a,b)
local c
if b then
c=ccc3(0x52,0xf9,0x1e)
else
c=ccc3(0xec,0xd7,0xb7)
end
return c
end
function createCell(a,b,c)
local d=g.baseJsonUI:new("UI_counsellor_hero_skill_tips_des")
local e=d:getUIByName("Label_skill_des")
e:setText(b)
if c then
e:setColor(c)
end
return d
end
function createCell2(a,b,c,d,e)
local f=g.baseJsonUI:new("UI_counsellor_hero_skill_tips_star")
local h=f:getSize().height
local i=f:getUIByName("Label_skill_des")
i:setText(b)
if d then
i:setColor(d)
end
local j=f:getUIByName("Label_star_level")
j:setText(string.format(lang("translate_3538"),c))
if e then
f:setSize(CCSize(f:getSize().width,h-100))
i:setPositionY(i:getPositionY()-100)
j:setPositionY(j:getPositionY()-100)
end
return f
end
function getName(a)return g.panelNameConst.counsellorSkillInfoPanel end
_B(_M,"dispose",224) end)
_R("game/modules/counsellor/CounsellorStarOkPanel",function(...) module(...,_SM"pet.component.PetAdvanceOkPanel",_PS)
CounsellorAdvanceStarView=_RM"counsellor.component.CounsellorAdvanceStarView"
_B(_M,"parseArgs",936)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_counsellor_hero_progressSuccessPanel")
a:addWidget(a.panel)
a.labelName1=a.panel:getUIByName("Label_name1")
a.Image_xuhua=a.panel:getUIByName("Image_xuhua")
a.pl_star2=a.panel:getUIByName("Panel_star2")
a.pl_star1=a.panel:getUIByName("Panel_star1")
a.img_pointBig=a.panel:getUIByName("Image_pointBig")
a.pl_star1_out=a.panel:getUIByName("Panel_panelStar1_out")
g.util.addLabelStrokeHex(a.labelName1,"000000")
a.title=a.panel:getUIByName("Image_title")
a.image_bg_attr=a.panel:getUIByName("Image_bg_attr")
a.image_shadow=a.panel:getUIByName("Image_shadow")
a.label_unlock=a.panel:getUIByName("Label_unlock")
a.image_bg_des=a.panel:getUIByName("Image_bg_des")
a.label_des=a.panel:getUIByName("Label_des")
a.panel_hero=a.panel:getUIByName("Panel_hero")
a.panel_up=a.panel:getUIByName("Panel_up")
a.panel_gift=a.panel:getUIByName("Panel_gift")
a.panel_skill=a.panel:getUIByName("Panel_skill")
g.util.addLabelStrokeHex(a.label_unlock,"5c3320")
a._dialogLbl=DialogTyper:new()
a._dialogLbl:regLabel(a.label_des)
for b=1,4 do
a[string.format("label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_attrName%s",b))
a[string.format("label_attrBefore%s",b)]=a.panel:getUIByName(string.format("Label_attrBefore%s",b))
a[string.format("label_attrAfter%s",b)]=a.panel:getUIByName(string.format("Label_attrAfter%s",b))
a[string.format("image_point%s",b)]=a.panel:getUIByName(string.format("Image_point%s",b))
a[string.format("label_num%s",b)]=a.panel:getUIByName(string.format("Label_num%s",b))
a[string.format("image_add%s",b)]=a.panel:getUIByName(string.format("Image_add%s",b))
end
a.panel_attr1=a.panel:getUIByName("Panel_attr1")
a.panel_attr2=a.panel:getUIByName("Panel_attr2")
a.panel_attr3=a.panel:getUIByName("Panel_attr3")
a.panel_attr4=a.panel:getUIByName("Panel_attr4")
a.panel_add=a.panel:getUIByName("Panel_add")
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSource,"word/public_word_shengxingchenggong"))
a.star1=CounsellorAdvanceStarView:new()
a.star2=CounsellorAdvanceStarView:new()
a.star1:regUI(a.pl_star2,180)
a.star2:regUI(a.pl_star1,200)
end
function updateValue(a)
local b=a.item.advance_level
local c=a.item.dbItem
local d=g.databaseManager.affixReader
a.star1:setStarNumShort(b-1)
a.star2:setStarNumShort(b)
local e
local f=c.star_gift[b]
if f and f~=0 then
e={}
e.type=2
local h=g.databaseManager.herogiftReader:getRowById(f)
e.gift_id=h.replace_common_skill or h.replace_anger_skill
if h.add_trigger_skill then
e={type=1}
e.gift_id=f
end
else
f=c.star_gift_new[b]
if f and f~=0 then
e={type=1}
e.gift_id=f
end
end
if(e)then
a.haveGift=true
local i
if e.type==1 then
i=g.databaseManager.herogiftReader:getRowById(e.gift_id)
a.des=i["des"]
else
i=g.databaseManager.skillReader:getRowById(e.gift_id)
a.des=i["desc"]
end
a.iconQuality=ImageView:create()
a.iconQuality:ignoreContentAdaptWithSize(false)
a.panel_skill:addChild(a.iconQuality)
a._frame=g.util:getColorBgPathByQuality(5)
a.iconQuality:loadTexture(a._frame)
a.iconQuality:setSize(CCSize(80,80))
a.iconQuality:setAnchorPoint(ccp(0.5,0.5))
a.iconQuality:setScale(0)
a.imgSkill=ImageView:create()
a.imgSkill:ignoreContentAdaptWithSize(false)
a.imgSkill:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,i["icon"]))
a.imgSkill:setSize(CCSize(80,80))
a.iconQuality:addChild(a.imgSkill)
a.imgSkill:setAnchorPoint(ccp(0.5,0.5))
a.label_unlock:setText(i["name"])
a.label_des:setText(" ")
else
a.panel_gift:setVisible(false)
end
local j=c.star_grow_type
local k=g.databaseManager.counsellorInfoReader:getStarAttr(j,b)
local l=g.databaseManager.counsellorInfoReader:getStarAttr(j,b-1)
local m=a.item.attrList
a.attr_add={}
for n=1,4 do
local o=a[string.format("label_attrName%s",n)]
local p=a[string.format("label_attrBefore%s",n)]
local q=a[string.format("label_attrAfter%s",n)]
local r=a[string.format("label_num%s",n)]
local s=a[string.format("image_point%s",n)]
local t=a[string.format("image_add%s",n)]
local u=m[n]
if(u)then
local v=u[1]
local w=(k[v]or 0)-(l[v]or 0)
local x=u[2]
local y=x-w
local z=lang("translate_1060")..d:getName(v)
o:setText(z)
p:setText(y)
q:setText(x)
r:setText(0)
a.attr_add[n]=w
else
o:setVisible(false)
p:setVisible(false)
q:setVisible(false)
r:setVisible(false)
s:setVisible(false)
t:setVisible(false)
end
end
end
function getName(a)return g.panelNameConst.counsellorStarOkPanel end end)
_R("game/modules/counsellor/CounsellorStarPreviewPanel",function(...) module(...,_SU"BasePanel",_PS)
CounsellorStarPreviewItem=_RM"counsellor.component.CounsellorStarPreviewItem"
function ctor(a,b,c)
super.ctor(a,b)
a.item=c
a:initPanel()
end
function initPanel(a)
a:setOutSideClose(true)
a.panel=g.baseJsonUI:new("UI_counsellor_hero_star_preview")
a.listView=a.panel:getUIByName("ListView_starPreview")
a:addWidget(a.panel)
a:initComp()
end
function initComp(a)
local b={}
local c=1
local d=1
table.insert(b,{level=0,skill={a.item.dbItem.com_atk,a.item.dbItem.angry_atk},skillLv={d,c},counsellor=a.item})
for e=1,a.item:starLimit()do
local f={}
local h={}
if a.item.dbItem.star_gift[e]~=0 then
table.insert(f,a.item.dbItem.star_gift[e])
local i=g.databaseManager.herogiftReader:getRowById(a.item.dbItem.star_gift[e])
if i.replace_common_skill then
d=d+1
h[1]=d
elseif i.replace_anger_skill then
c=c+1
h[1]=c
end
end
if a.item.dbItem.star_gift_new[e]~=0 then
table.insert(f,a.item.dbItem.star_gift_new[e])
end
if next(f)then
table.insert(b,{level=e,skill=f,skillLv=h,counsellor=a.item})
end
end
for j,k in ipairs(b)do
item=CounsellorStarPreviewItem:new()
item:setData(k)
a.listView:pushBackCustomItem(item)
end
end
function getName(a)return g.panelNameConst.counsellorStarPreviewPanel end
_B(_M,"clear",221) end)
_R("game/modules/counsellor/CounsellorView",function(...) module(...,seeall("lib.Class"),_PS)
CounsellorProxy=_RM"counsellor.CounsellorProxy"
GodAnimalArmatureView=_RM"godAnimal.component.GodAnimalArmatureView"
GodAnimalAdvanceStarView=_RM"godAnimal.component.GodAnimalAdvanceStarView"
CounsellorViewItem=_RM"counsellor.CounsellorViewItem"
GodAnimalItemIcon=_RS"itemIcon.GodAnimalItemIcon"
PetItemIcon=_RS"itemIcon.CounsellorArmItemIcon"
UIEffectUtil=_RU"UIEffectUtil"
INDEXES={2,1,4,3}
function ctor(a)
a.index=1
a.proxy=CounsellorProxy:ins()
a:loadEffect()
a:initLayout()
a:regNote()
a:update()
end
_B(_M,"loadEffect",2,"removeEffect",2)
function regNote(a)regNotification(g.noteConst.FORMATION_COUNSELLOR_CHG_OK,a.updateRed,a)end
function removeNote(a)removeNotification(g.noteConst.FORMATION_COUNSELLOR_CHG_OK,a)end
function initLayout(a)
a.ui=g.baseJsonUI:new("UI_heroFormation_counsellor_hero_Base")
a.ui:setTouchEnabled(false)
a.listView=a.ui:getUIByName("Panel_hero_show")
a.buttonHero=a.ui:getUIByName("Button_hero")
a.Button_starMaster=a.ui:getUIByName("Button_hero")
a.red=a.ui:getUIByName("Image_red")
a.ui:addEvent(a:createEventTable())
a.ui:addTouchBeginSoundMap(a:createTabSound())
for b=1,g.mainData.userdata.currentConfig.counsellor_hero_limit do
a["counsellorViewItem"..b]=CounsellorViewItem:new(b)
a.listView:addChild(a["counsellorViewItem"..b])
a["counsellorViewItem"..b].panel:setPositionX(305)
a["counsellorViewItem"..b]:setVisible(b==a.index)
end
a:updateButtonHero()
a:updateRed()
end
function updateRed(a)
local b=false
local c=g.mainData.heroFormationData.counsellor
local d=g.mainData.userdata.currentConfig.counsellor_hero_limit
for e=1,d do
if not c[e]or not c[e]:getCounsellorItem()then
if e~=a.index and next(g.mainData.bagData.bagItemsData[g.bagConsts.BAG_COUNSELLOR])then
b=true
break
end
end
end
a.red:setVisible(b)
end
function delayUpdate(a)a:update(true)end
function update(a,b)
a:updateButtonHero()
for c=1,g.mainData.userdata.currentConfig.counsellor_hero_limit do
a["counsellorViewItem"..c]:setVisible(c==a.index)
a["counsellorViewItem"..c]:update(b)
end
a:updateRed()
end
function onButtonHero(a)
g.mainData.configData:setConfig("hero_show_lihui",not g.mainData.configData:getConfig("hero_show_lihui"))
a:update()
end
function updateButtonHero(a)
if(g.mainData.configData:getConfig("hero_show_lihui"))then
a.buttonHero:loadTextureNormal("jsonUI/publicSource/button/public_button_xiaoren.png")
else
a.buttonHero:loadTextureNormal("jsonUI/publicSource/button/public_button_lihui.png")
end
end
function createEventTable(a)
local b={}
b["Button_hero"]=function()a:onButtonHero()end
b["Button_left"]=function()a:onButtonLeft()end
b["Button_right"]=function()a:onButtonRight()end
b["Button_starMaster"]=function()a:onResonance()end
return b
end
function createTabSound(a)
local b={}
b["Button_hero"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_starMaster"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_left"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_right"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function playChooseSound(a)a["counsellorViewItem"..a.index]:playChooseSound()end
function onResonance(a)
a:getItemData()
local b=a.counsellorInfo and a.counsellorInfo:getArmNum()or 0
if b<4 then
g.alertSuspend:showAlert(lang("translate_4213"))
return
end
g.moduleManager.open(g.panelNameConst.counsellorResonancePanel,{index=a.index})
end
_B(_M,"getItemData",3435)
function dispose(a)
for b=1,g.mainData.userdata.currentConfig.counsellor_hero_limit do
a["counsellorViewItem"..b]:dispose()
a["counsellorViewItem"..b]:removeFromParentAndCleanup(true)
end
a:removeNote()
a:removeEffect()
a.ui:removeFromParentAndCleanup(true)
end
function onButtonLeft(a)
local b=g.mainData.userdata.currentConfig.counsellor_hero_limit
a.index=(a.index+1)%b+1
a:update(true)
end
function onButtonRight(a)
local b=g.mainData.userdata.currentConfig.counsellor_hero_limit
a.index=(a.index)%b+1
a:update(true)
end end)
_R("game/modules/counsellor/CounsellorViewItem",function(...) module(...,_SU"BaseUI",_PS)
CounsellorProxy=_RM"counsellor.CounsellorProxy"
CounsellorArmatureView=_RM"counsellor.CounsellorArmatureView"
CounsellorAdvanceStarView=_RM"counsellor.component.CounsellorAdvanceStarView"
GodAnimalItemIcon=_RS"itemIcon.GodAnimalItemIcon"
PetItemIcon=_RS"itemIcon.CounsellorArmItemIcon"
UIEffectUtil=_RU"UIEffectUtil"
INDEXES={2,1,4,3}
function ctor(a,b)
a.index=b
a.proxy=CounsellorProxy:ins()
a:regNote()
a:loadEffect()
a:initLayout()
a:update()
end
_B(_M,"createInstance",239,"loadEffect",2,"removeEffect",2)
function regNote(a)
regNotification(g.noteConst.FORMATION_COUNSELLOR_CHG_OK,a.delayUpdate,a)
regNotification(g.noteConst.COUNSELLOR_PANEL_CLOSE,a.update,a)
regNotification(g.noteConst.COUNSELLOR_UPDATE,a.update,a)
regNotification(g.noteConst.COUNSELLOR_ARM_UPDATE,a.update,a)
end
function removeNote(a)
removeNotification(g.noteConst.FORMATION_COUNSELLOR_CHG_OK,a)
removeNotification(g.noteConst.COUNSELLOR_PANEL_CLOSE,a)
removeNotification(g.noteConst.COUNSELLOR_UPDATE,a)
removeNotification(g.noteConst.COUNSELLOR_ARM_UPDATE,a)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_counsellor_hero_Base_cell")
a.panel:setTouchEnabled(false)
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.nameLab=a.panel:getUIByName("Label_name")
a.pinjiLab=a.panel:getUIByName("Label_zizhi")
a.changeBtn=a.panel:getUIByName("Button_change")
a.lhPnl=a.panel:getUIByName("Panel_lh")
a.levelLab=a.panel:getUIByName("Label_level")
a.starPnl=a.panel:getUIByName("Panel_star")
a.existPnl=a.panel:getUIByName("Panel_exist")
a.emptyPnl=a.panel:getUIByName("Panel_empty")
a.changeRedP=a.panel:getUIByName("Image_change_red")
a.emptyImg=a.panel:getUIByName("Image_empty")
a.starComp=CounsellorAdvanceStarView:new()
a.starComp:regUI(a.starPnl,200)
a.CounsellorArmatureView=CounsellorArmatureView:new()
a.lhPnl:addChild(a.CounsellorArmatureView)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.image_head2=a.panel:getUIByName("Image_helmet")
a.image_head1=a.panel:getUIByName("Image_weapon")
a.image_head4=a.panel:getUIByName("Image_necklace")
a.image_head3=a.panel:getUIByName("Image_armor")
for b=1,#INDEXES do
a["imgSlot"..b]=a.panel:getUIByName("Image_slot"..INDEXES[b])
a["red"..b]=a.panel:getUIByName("Image_slot_red"..INDEXES[b])
a["arrow"..b]=a.panel:getUIByName("Image_slot_arrow"..INDEXES[b])
if a["icon_head"..b]then
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
end
a["icon_head"..b]=PetItemIcon:new()
a["image_head"..b]:addChild(a["icon_head"..b],1)
end
end
function updateIcon(a)
for b=1,#INDEXES do
local c=a.counsellorInfo and a.counsellorInfo:getArm(b)
if c then
a["icon_head"..b]:setItemInfo(c,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
a["icon_head"..b]:showStar()
a["icon_head"..b]:showEffect()
a["icon_head"..b]:showLevel(c.reinforce_level)
a["icon_head"..b]:setVisible(true)
else
a["icon_head"..b]:setVisible(false)
end
end
end
function delayUpdate(a)a:update(true)end
function update(a,b)
local c=a:getItemData()
a.item=c
a.changeRedP:setVisible(false)
if c then
a.existPnl:setVisible(true)
a:showSlot(true)
a.emptyPnl:setVisible(false)
a.levelLab:setText(string.format("LV.%d",c.reinforce_level))
a.starComp:setStarNum(c.advance_level)
local d=c.dbItem
a.nameLab:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d.quality)))
a.nameLab:setText(d.name)
a.pinjiLab:setText(d.item_class)
if(g.mainData.configData:getConfig("hero_show_lihui"))then
a.CounsellorArmatureView:addLihui(c["dbItem"]["lh_id"])
else
a.CounsellorArmatureView:addArmature(c["dbItem"]["motion_id"],c["dbItem"]["spine_effect"])
end
else
a.existPnl:setVisible(false)
a:showSlot(false)
a.emptyPnl:setVisible(true)
end
a:updateIcon()
if b then
g.uiEffectUtil:delayDoCallback(a.panel,5,function()
a:updateRed()
end)
else
a:updateRed()
end
end
_B(_M,"showSlot",2772)
function updateRed(a)
local b=a.counsellorInfo and a.counsellorInfo:getCounsellorItem()
if not b then
return
end
local c=require("game.modules.counsellorArm.CounsellorArmProxy"):ins()
for d=1,#INDEXES do
local e=a.counsellorInfo.arms[d]
if not e then
local f=next(g.mainData.bagData:getCounsellorArmsByType(d))~=nil
a["red"..d]:setVisible(f)
else
local h=e:isCanUpLevel()or e:isCanUpStar()
a["red"..d]:setVisible(h)
end
end
end
function onSlot(a,b)
if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_207,true)==false then
return
end
local c=a.counsellorInfo and a.counsellorInfo:getArm(b)
if c then
g.moduleManager.open(g.panelNameConst.counsellorArmMainPanel,{c,show_change=true})
else
local d=g.mainData.bagData:getCounsellorArmsByType(b)
local e={}
for f,h in pairs(g.mainData.heroFormationData.counsellor)do
table.insert(e,h:getArm(b))
end
g.moduleManager.open(g.panelNameConst.counsellorArmSelectPanel,{a.index,d,e})
end
end
function playChooseSound(a)
if a.item then
return AudioEngine.playEffectByID(a.item:getDefaultSound())
end
end
_B(_M,"getItemData",3435)
function createEventTable(a)
local b={}
b["Panel_heroTouch"]=function()g.moduleManager.open(g.panelNameConst.counsellorDetailPanel,{a.item,2})end
b["Image_empty"]=function()
g.moduleManager.open(g.panelNameConst.counsellorChoosePanel,{index=a.index})
end
b["Button_change"]=function()g.moduleManager.open(g.panelNameConst.counsellorChoosePanel,{index=a.index})end
b["Image_slot1"]=function()a:onSlot(2)end
b["Image_slot2"]=function()a:onSlot(1)end
b["Image_slot3"]=function()a:onSlot(4)end
b["Image_slot4"]=function()a:onSlot(3)end
return b
end
function createTabSound(a)
local b={}
b["Panel_heroTouch"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_empty"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_change"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_slot1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_slot2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_slot3"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_slot4"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function dispose(a)
a:removeNote()
a:removeEffect()
a.panel:removeFromParentAndCleanup(true)
super.dispose(a)
end end)
_R("game/modules/counsellor/CounsellorViewOther",function(...) module(...,_SM"counsellor.CounsellorView",_PS)
CounsellorViewOtherItem=_RM"counsellor.CounsellorViewOtherItem"
function initLayout(a)
a.ui=g.baseJsonUI:new("UI_heroFormation_counsellor_hero_Base")
a.ui:setTouchEnabled(false)
a.listView=a.ui:getUIByName("Panel_hero_show")
a.buttonHero=a.ui:getUIByName("Button_hero")
a.buttonHero:setVisible(false)
a.ui:addEvent(a:createEventTable())
a.ui:addTouchBeginSoundMap(a:createTabSound())
for b=1,g.mainData.userdata.currentConfig.counsellor_hero_limit do
a["counsellorViewItem"..b]=CounsellorViewOtherItem:new(b)
a.listView:addChild(a["counsellorViewItem"..b])
a["counsellorViewItem"..b].panel:setPositionX(305)
a["counsellorViewItem"..b]:setVisible(b==a.index)
end
a:updateButtonHero()
end
function createEventTable(a)
local b={}
b["Button_left"]=function()a:onButtonRight()end
b["Button_right"]=function()a:onButtonRight()end
return b
end
_B(_M,"onButtonHero",2,"updateRed",2) end)
_R("game/modules/counsellor/CounsellorViewOtherItem",function()return function(...)
module(...,seeall("game.modules.counsellor.CounsellorViewItem"),package.seeall)INDEXES={2,1,4,3}
function regNote(self)end function removeNote(self)end
function initLayout(self)super.initLayout(self)self.buttonChange=self.panel:getUIByName("Button_change")
self.buttonChange:setVisible(false)end
function showSlot(self,flag)for i=1,#INDEXES do self["imgSlot"..i]:setVisible(flag)end end
function updateRed(self)for i=1,#INDEXES do self["red"..i]:setVisible(false)end end
function getItemData(self)local ok,TMContext=pcall(require,"core.TMContext")local proxyMod=(ok and type(TMContext)=="table"and type(TMContext.isActive)=="function"and TMContext.isActive())
and"game.game_TM.modules_TM.formation.FormationProxy"or"game.modules.formation.FormationProxy"local proxy=require(proxyMod):ins()
local info=proxy and proxy.heroFormationInfo self.counsellorInfo=info and info.counsellor and info.counsellor[self.index]or nil
return self.counsellorInfo and self.counsellorInfo:getCounsellorItem()end
function createEventTable(self)local t={}t["Panel_heroTouch"]=function()g.moduleManager.open(g.panelNameConst.counsellorDetailPanel,{self.item,4})end
return t end function createTabSound(self)local t={}return t end
end end,true)
_R("game/modules/counsellor/awake/CounsellorAwakeAttrPanel",function(...) module(...,_SU"BasePanel",_PS)
CounsellorAwakeAttrItemGift=_RM"counsellor.awake.component.CounsellorAwakeAttrItemGift"
CounsellorAwakeAttrItemAttr=_RM"counsellor.awake.component.CounsellorAwakeAttrItemAttr"
_B(_M,"ctor",3757)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_awake_des")
a:addWidget(a.panel)
a.listView=a.panel:getUIByName("ListView_tupodesc")
local b=CounsellorAwakeAttrItemAttr:new()
b:setData(a.args)
a.listView:pushBackCustomItem(b)
local c=CounsellorAwakeAttrItemGift:new()
c:setData({a.args["gift_id"]})
a.listView:pushBackCustomItem(c)
end
function getName(a)return g.panelNameConst.counsellorAwakeAttrPanel end end)
_R("game/modules/counsellor/awake/CounsellorAwakeNewHeroPanel",function(...) module(...,_SU"BasePanel",_PS)
CounsellorAwakeAttrItemGift=_RM"counsellor.awake.component.CounsellorAwakeAttrItemGift"
CounsellorAwakeAttrItemSkill=_RM"counsellor.awake.component.CounsellorAwakeAttrItemSkill"
LihuiSprite=_RU"lihui.LihuiSprite"
_B(_M,"ctor",3759)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_counsellor_hero_awake_newhero_panel")
a.panel:getUIByName("Panel_2"):setTouchEnabled(false)
a.panel:getUIByName("Image_bg2"):setTouchEnabled(true)
a:addWidget(a.panel)
a.label_heroname=a.panel:getUIByName("Label_heroname")
a.listView=a.panel:getUIByName("ListView_newhero_des")
a.panel_hero=a.panel:getUIByName("Panel_hero")
local b={}
local c=a.heroInfo.dbItem["awake_level_up"]
local d,e=c[1],c[#c]
for f=d,e do
local h=g.databaseManager.counsellorAwakeReader:getRowById(f)
if h.level_gift1 or h.level_gift2 then
table.insert(b,h.level_gift1 or h.level_gift2)
end
end
local i=CounsellorAwakeAttrItemGift:new()
i:setData(b)
a.listView:pushBackCustomItem(i)
a.label_heroname:setText(a.heroInfo.dbItem.name)
local j,k,l=g.qualityColourConst.getColourByQualityId(a.heroInfo:getQuality())
a.label_heroname:setColor(ccc3(j,k,l))
a:addLihuiSprite()
end
_B(_M,"addLihuiSprite",6327)
function getName(a)return g.panelNameConst.counsellorAwakeNewHeroPanel end end)
_R("game/modules/counsellor/awake/CounsellorAwakeOkPanel",function(...) module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)
function parseArgs(a,b)
a.heroInfo=b["heroInfo"]
a.attr_before=b["attr_before"]
a.attr_after=b["attr_after"]
a.attr_gift=b["attr_gift"]
end
function updateValue(a)
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_juexingchenggong"))
local b=a.heroInfo["counsellor_awake"]
a.labelName1:setColor(ccc3(0xff,0x8a,0x00))
a.labelName2:setColor(ccc3(0xff,0x8a,0x00))
local c=g.databaseManager.counsellorAwakeReader:getRowById(a.heroInfo["counsellor_awake"]-1).name
local d=g.databaseManager.counsellorAwakeReader:getRowById(a.heroInfo["counsellor_awake"]).name
a.labelName1:setText(c)
a.labelName2:setText(d)
local e=a.attr_gift
a.haveGift=true
local f=g.databaseManager.herogiftReader:getRowById(e)
a.label_unlock:setText(f["name"])
a.label_des:setText(" ")
a.des=f["des"]
local h=g.databaseManager.counsellorAwakeReader:getRowById(1).level_att
a.attr_add={}
for i=1,4 do
local j=a[string.format("label_attrName%s",i)]
local k=a[string.format("label_attrBefore%s",i)]
local l=a[string.format("label_attrAfter%s",i)]
local m=a[string.format("label_num%s",i)]
local n=h[i][1]
local o=g.databaseManager.affixReader:getName(n)
local p=a.attr_before[n]
local q=a.attr_after[n]
j:setText(o)
k:setText(p)
l:setText(q)
m:setText(0)
a.attr_add[i]=q-p
end
end
function getName(a)return g.panelNameConst.counsellorAwakeOkPanel end end)
_R("game/modules/counsellor/awake/CounsellorAwakeRotateItem",function(...) module(...,_SU"BaseListViewCell",_PS)
UIEffectUtil=_RU"UIEffectUtil"
MAX_STAR=5
_B(_M,"ctor",1015)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_counsellor_hero_awake_rotate_item")
a:addChild(a.panel)
a.label_des=a.panel:getUIByName("Label_des")
a.image_ballArr={}
for b=1,5 do
a.image_ballArr[b]=a.panel:getUIByName("Image_lv"..b)
end
a.quality_img0=a.panel:getUIByName("Image_ball0")
a.quality_img1=a.panel:getUIByName("Image_ball1")
a.quality_img1:setVisible(true)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
g.util.addLabelStrokeHex(a.label_des,"11223b")
UIEffectUtil:playFloat(a.panel,ccp(0,-5),ccp(0,5),0.85)
end
function createTabSound(a)
local b={}
b["Image_ball0"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end
function createEventTable(a)
local b={}
b["Image_ball0"]=function()a:onImage()end
return b
end
function onImage(a)
local b=a.heroInfo.dbItem.awake_level_up
local c=0
for d=b[1],b[#b]do
local e=g.databaseManager.counsellorAwakeReader:getRowById(d)
if e.star_show[1][1]==a.data.level and e.star_show[1][2]~=0 then
c=e.id
break
end
end
local f=g.databaseManager.counsellorInfoReader:getNextGift(a.heroInfo.dbItem.id,c)
g.moduleManager.open(g.panelNameConst.counsellorAwakeAttrPanel,{rank=a.data.level,heroInfo=a.heroInfo,gift_id=f.giftId})
end
function setData(a,b,c)
super.setData(a,b,c)
a.heroInfo=b["heroInfo"]
a.quality_img0:loadTexture(g.resPathConst.PublicSource.."button/public_junshi_awake_ball"..b["level"]..".png")
a.quality_img1:loadTexture(g.resPathConst.PublicSource.."button/public_junshi_awake_ball"..b["level"]..".png")
g.util:shader(a.quality_img0,1,true)
local d=lang("translate_979")
a.label_des:setText(string.format(d,b["level"]))
local e=g.databaseManager.counsellorAwakeReader:getRowById(1)
if a.heroInfo.counsellor_awake==0 then
else
e=g.databaseManager.counsellorAwakeReader:getRowById(a.heroInfo.counsellor_awake)
end
a.rank=e.star_show[1][1]
a.star=e.star_show[1][2]
if a.rank>b["level"]then
a.quality_img1:setOpacity(255)
elseif a.rank==b["level"]then
a.quality_img1:setOpacity(255*a.star/MAX_STAR)
else
a.quality_img1:setOpacity(0)
end
for f=1,5 do
if a.rank==b["level"]then
local h=false
if a.heroInfo.counsellor_awake==0 then
h=false
elseif f<=a.star then
h=true
end
a.image_ballArr[f]:setVisible(h)
elseif a.rank>b["level"]then
a.image_ballArr[f]:setVisible(true)
else
a.image_ballArr[f]:setVisible(false)
end
end
end
function updateState(a,b,c)
for d=1,5 do
a.image_ballArr[d]:setVisible(d<=c)
end
a.quality_img1:setOpacity(255*c/MAX_STAR)
end end)
_R("game/modules/counsellor/awake/component/CounsellorAwakeAttrItemAttr",function(...) module(...,_SU"BaseUI",_PS)
HeroAwakeUtil=_RM"heroAwake.HeroAwakeUtil"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_counsellor_hero_awake_des_attr")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
function setData(a,b)
a.data=b
a.panel:getUIByName("Label_level_before"):setText(string.format(lang("translate_980"),b["rank"]-1))
a.panel:getUIByName("Label_level_after"):setText(string.format(lang("translate_980"),b["rank"]))
local c={}
local d=b.heroInfo.dbItem.awake_level_up
for e=d[1],d[#d]do
local f=g.databaseManager.counsellorAwakeReader:getRowById(e)
if f.star_show[1][1]==b["rank"]and f.star_show[1][2]~=0 then
table.insert(c,f.id)
elseif f.star_show[1][1]==b["rank"]+1 and f.star_show[1][2]==0 then
table.insert(c,f.id)
end
end
local h=b["rank"]==1 and g.databaseManager.counsellorInfoReader:getAwakeAttr(b.heroInfo.dbItem.id,0)
or g.databaseManager.counsellorInfoReader:getAwakeAttr(b.heroInfo.dbItem.id,c[1]-1,0)
local i=g.databaseManager.counsellorInfoReader:getAwakeAttr(b.heroInfo.dbItem.id,c[#c])
local j=g.databaseManager.counsellorAwakeReader:getRowById(1).level_att
for k=1,4 do
local l=j[k][1]
local m=g.databaseManager.affixReader:getName(l)
a.panel:getUIByName("Label_attr_name"..k):setText(m)
a.panel:getUIByName("Label_attr_before"..k):setText(h[l]or 0)
a.panel:getUIByName("Label_attr_after"..k):setText(i[l])
end
end
_B(_M,"createInstance",239) end)
_R("game/modules/counsellor/awake/component/CounsellorAwakeAttrItemGift",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_counsellor_hero_awake_des_tianfu")
a:addChild(a.panel)
a.titlePanel=a.panel:getUIByName("Panel_4")
a._container=a.panel:getUIByName("Panel_container")
end
_B(_M,"setData",7959,"_creatLabelName",4894,"_creatLabelDes",6129,"createInstance",239) end)
_R("game/modules/counsellor/awake/component/CounsellorAwakeAttrItemSkill",function(...) module(...,_SM"heroFormation.component.attr.AttrItemSkill",_PS)
function setData(a,b)
local c=b
local d={com_atk=c["record"]["awake_com_atk"],angry_atk=c["record"]["awake_angry_atk"]}
a:_initSkill(d)
end end)
_R("game/modules/counsellor/bag/BagCounsellorCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ArmConst=_RC"ArmConst"
CounsellorItemIcon=_RS"itemIcon.CounsellorItemIcon"
BagCounsellorProxy=_RM"counsellor.bag.BagCounsellorProxy"
_data=nil
function ctor(a)
super.ctor(a)
a.proxy=BagCounsellorProxy:ins()
a.panel=g.baseJsonUI:new("UI_counsellor_hero_item")
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_level=a.panel:getUIByName("Label_level_num")
a.lb_class=a.panel:getUIByName("Label_zizhi_num")
a.img_status=a.panel:getUIByName("Image_shangzhen")
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addTouchEventListener(function(b,c)a:iconSelected(b,c)end)
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a:update()
end
function update(a)
local b=a._data
a.lb_name:setText(b.dbItem.name)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a.lb_level:setText(b.reinforce_level)
a.lb_class:setText(b.dbItem.item_class)
if b.formationPos then
a.img_status:setVisible(true)
else
a.img_status:setVisible(false)
end
a:addItemIcon(b)
end
function addItemIcon(a,b)
if a.itemIcon==nil then
a.itemIcon=CounsellorItemIcon:new()
a.itemIcon:setItem(b,g.itemIconSizeTypeConst.ITEM_ICON_TYPE_100)
a.itemIcon:showNewTip()
a.itemIcon:showStar()
a.img_icon:addChild(a.itemIcon)
a.itemIcon:setTouchEnabled(true)
a.itemIcon:addTouchEventListener(function(b,c)a:iconSelected(b,c)end)
else
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
a:addItemIcon(b)
end
end
function iconSelected(a,b,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
g.moduleManager.open(g.panelNameConst.counsellorDetailPanel,{a._data,0})
end
end
_B(_M,"setSelected",2,"cancelSelected",2) end)
_R("game/modules/counsellor/bag/BagCounsellorFragmentCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BagCounsellorProxy=_RM"counsellor.bag.BagCounsellorProxy"
function ctor(a)
super.ctor(a)
a.proxy=BagCounsellorProxy:ins()
a.panel=g.baseJsonUI:new("UI_counsellor_hero_item_get")
a.img_icon=a.panel:getUIByName("Image_item")
a.img_icon:setTouchEnabled(true)
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_notenough=a.panel:getUIByName("Label_tips")
a.lb_num=a.panel:getUIByName("Label_num")
a.lb_count=a.panel:getUIByName("Label_count")
a.bt_use=a.panel:getUIByName("Button_show")
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a.bt_use:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.lb_num:setColor(ccc3(0xff,0xff,0xff))
a.lb_count:setColor(ccc3(0xbf,0xa2,0x75))
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addEvent(a:createEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.bt_use:setTitleOffsetY(1)
end
_B(_M,"dispose",224)
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a.lb_name:setText(b.dbItem.name)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a:composeStatus()
a:addItemIcon(b)
end
function addArmature(a)
if a.armature==nil then
a.armature=a:createArmature()
a.bt_use:addNode(a.armature)
end
end
_B(_M,"removeArmature",2235,"createArmature",4933)
function composeStatus(a)
local b=a._data.dbItem.frag_count
local c=a._data.num
if b==nil then
Logger.showFatal("没有配置合成数量")
end
a.bt_use:setTitleFontSize(28)
if c>=b then
a.bt_use:setTitleText(lang("zyl_bag_8"))
a.bt_use:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal_press.png")
a.lb_notenough:setVisible(false)
a:addArmature()
else
a.bt_use:setTitleText(lang("zyl_bag_9"))
a.bt_use:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal.png")
a.lb_notenough:setVisible(true)
a:removeArmature()
end
a.lb_num:setText(string.format("%s/%s",c,b))
end
function createEvent(a)
local b={}
b["Button_show"]=function()
if a.bt_use:getTitleText()==lang("zyl_bag_8")then
a:compose(1)
elseif a.bt_use:getTitleText()==lang("zyl_bag_7")then
g.moduleManager.open(g.panelNameConst.bagFragmentCompose,{data=a._data,composeData=a._data.counsellorDbItem,cb=function(b)a:compose(b)end})
else
a:go()
end
end
b["Image_item"]=function()
g.moduleManager.open(g.panelNameConst.counsellorDetailPanel,{a._data.counsellorDbItem.id,3})
end
return b
end
_B(_M,"createTabSound",1971)
function compose(a,b)
if g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_COUNSELLOR)==false then
a.proxy:composeCounsellor(a._data.templateId,b,a._data.counsellorDbItem.id)
end
end
_B(_M,"go",2927)
function addItemIcon(a,b)
if a.itemIcon==nil then
a.itemIcon=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,b.templateId,1,g.priceTypeConst.TYPE_5,false,g.priceTypeConst.TIPS_TYPE_NONE,false,true,false,g.soundConst.SOUND_CHAT_SEND_BTN)
a.img_icon:addChild(a.itemIcon)
else
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
a:addItemIcon(b)
end
end
_B(_M,"setSelected",2,"cancelSelected",2) end)
_R("game/modules/counsellor/bag/BagCounsellorPanel",function(...) module(...,_SM"bag.BaseBagPanel",_PS)
BagCounsellorProxy=_RM"counsellor.bag.BagCounsellorProxy"
BagCounsellorCell=_RM"counsellor.bag.BagCounsellorCell"
BagCounsellorFragmentCell=_RM"counsellor.bag.BagCounsellorFragmentCell"
counsellorFlag=nil
counsellorFragmentFlag=nil
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=BagCounsellorProxy:ins()
a._index=c and c.index or 1
a:initLayout()
a.counsellorFlag=true
a.counsellorFragmentFlag=true
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_counsellor_hero_bag")
a.listview=a.panel:getUIByName("ListView_show")
a.listview2=a.panel:getUIByName("ListView_show1")
a.btnEquipment=a.panel:getUIByName("Button_counsellor_hero")
a.btnFragment=a.panel:getUIByName("Button_counsellor_hero_Fragment")
a.bt_refinery=a.panel:getUIByName("Button_refinery")
a.bt_cell=a.panel:getUIByName("Button_sell")
a.bt_refinery:enableTitleStroke(ccc3(0x5c,0x33,0x22),1,true)
a:addWidget(a.panel)
a:setBlackBg()
a.bt_refinery:setTitleOffsetPosition(ccp(20,0))
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:panelReady()
end
_B(_M,"createTabEvent",5896)
function createTabSound(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_refinery"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_addLimit"]=g.soundConst.SOUND_REFINERY_BTN
b["Button_sell"]=g.soundConst.SOUND_REFINERY_BTN
return b
end
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,BagCounsellorCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
a._listViewAdapter2=ListViewWithBaseCellAdapter:new()
a._listViewAdapter2:regUI(a.listview2,BagCounsellorFragmentCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
end
_B(_M,"regNote",2421,"removeNote",1767)
function initBtnInfo(a)
a.btnEquipment:setTitleText(lang("ui_4142"))
a.btnEquipment:setTag(BagConsts.BUTTONCOUNSELLOR)
a.btnFragment:setTitleText(lang("ui_4143"))
a.btnFragment:setTag(BagConsts.BUTTONCOUNSELLORFRAGMENT)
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
_B(_M,"changeSelectedBt",4165)
function updateRedPoint(a)
local b=g.mainData.bagData:checkCounsellorFragmentPoint()
if a.redIcon==nil and b then
a.redIcon=a:createRedIcon()
a.btnFragment:addChild(a.redIcon)
a.redIcon:setPositionX(a.redIcon:getPositionX()+47)
a.redIcon:setPositionY(a.redIcon:getPositionY()-25)
elseif a.redIcon and b==false then
a.redIcon:removeFromParentAndCleanup(true)
a.redIcon=nil
end
end
function onBtnCallback(a)
local b=a.tabButtons.currentBtn:getTag()
if b==BagConsts.BUTTONCOUNSELLORFRAGMENT then
a.listview:setVisible(false)
a.listview2:setVisible(true)
else
a.listview:setVisible(true)
a.listview2:setVisible(false)
end
a:updateRedPoint()
if b==BagConsts.BUTTONCOUNSELLOR and a.counsellorFlag then
a._listViewAdapter:resetData(a:updateData())
a.counsellorFlag=false
a:_startMotion()
elseif b==BagConsts.BUTTONCOUNSELLORFRAGMENT and a.counsellorFragmentFlag then
a._listViewAdapter2:resetData(a:updateData())
a.counsellorFragmentFlag=false
a:_startMotion()
else
a:updateData()
end
end
function initOthers(a)
a._resourcesUI=ResourcesFreeCombineUI:new()
a:addChild(a._resourcesUI)
a._resourcesUI:regInfo({g.priceTypeConst.Counsellor_COIN,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
end
function update_Items(a)
local b=a.tabButtons.currentBtn:getTag()
if b==BagConsts.BUTTONCOUNSELLORFRAGMENT then
a._listViewAdapter2:resetData(a:updateData())
a._listViewAdapter:resetData(a.proxy:getItemTbByBagType("counsellor"))
else
a._listViewAdapter:resetData(a:updateData())
a._listViewAdapter2:resetData(a.proxy:getItemTbByBagType("counsellor_fragment"))
end
a:updateGridStatus()
end
function dispose(a)
a.proxy:clearIsNew(12)
a.counsellorFlag=nil
a.counsellorFragmentFlag=nil
if a._listViewAdapter2 then
a._listViewAdapter2:dispose()
a._listViewAdapter2=nil
end
super.dispose(a)
end
function getName(a)return g.panelNameConst.bagCounsellorPanel end end)
_R("game/modules/counsellor/bag/BagCounsellorProxy",function(...) module(...,_SM"bag.BaseBagProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223)
function composeCounsellor(a,b,c,d)
if a:canCompose(d,c,true)then
g.network:sendMsg(a:composeCounsellorMethodName(),function(b,c)a:onComposeCounsellor(b,c,d)end,{b,c})
end
end
function canCompose(a,b,c,d)
if(c or 1)>1 then return end
for e,f in pairs(g.mainData.heroFormationData.counsellor)do
local h=f:getCounsellorItem()
if h and h.dbItem.id==b then
if d then
g.alertSuspend:showAlert(lang("translate_3556"))
end
return false
end
end
if g.mainData.bagData:getNumByTempId(b)>0 then
if d then
g.alertSuspend:showAlert(lang("translate_3556"))
end
return false
end
return true
end
_B(_M,"onComposeCounsellor",5586)
function composeCounsellorMethodName(a)return"exchange.composeCounsellor"end end)
_R("game/modules/counsellor/component/CounsellorAdvanceStarView",function(...) module(...,_SM"pet.component.PetAdvanceStarView",_PS)
_B(_M,"regUI",6613)
function setStarNum(a,b,c)c=c or 6 if not a.panel then return end if not b or type(b)~="number"then return end local d=b local e=0 if b>=c then e=math.floor(b/c)d=e+b%c end a:_clearStar()local f=a.pw/2-((d-1)*a.icongap+d*a.iconW)/2 for g=1,d do local h if g<=e then h=a:_createStar6()else h=a:_createStar()end a.starTab[g]=h h:setPosition(ccp(f+(a.iconW+a.icongap)*(g-1),a.gap_y))a.panel:addChild(h)end end
function setStarNumShort(a,b,c)c=c or 6 if not a.panel then return end if not b or type(b)~="number"then return end local d=b local e=0 if b>=c then e=math.floor(b/c)d=e+b%c end if d<=8 then a.panel:setScale(1)return a:setStarNum(b,c)else a.panel:setScale(.85)end a:_clearStar()local f=a.pw/2-((math.ceil(d/2)-1)*a.icongap+math.ceil(d/2)*a.iconW)/2 for g=1,d do local h if g<=e then h=a:_createStar6()else h=a:_createStar()end a.starTab[g]=h h:setPosition(ccp(f+(a.iconW+a.icongap)*((g-1)%(math.ceil(d/2))),a.gap_y+(g>math.ceil(d/2)and-a.iconW/2+5 or a.iconW/2-5)))a.panel:addChild(h)end end
_B(_M,"_createStar",6308)
function _createStar6(a)local b=string.format("%s%s%s.png",g.resPathConst.PublicSource,"icon/public_icon_wuxing_",(a.type==1 and"big"or"small"))local c=ImageView:create()c:setAnchorPoint(CCPoint(0,0))c:loadTexture(b)if a.iconW and a.iconH then c:setSize(CCSizeMake(a.iconW,a.iconH))end return c end
_B(_M,"playScaleTo",1514,"_clearStar",3573)
function dispose(a)a:_clearStar()end end)
_R("game/modules/counsellor/component/CounsellorChooseItem",function(...) module(...,_SU"BaseListViewCell",_PS)
CounsellorItemIcon=_RS"itemIcon.CounsellorItemIcon"
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
heroInfo=nil
onButtonCallback=nil
type=nil
pos=nil
_B(_M,"ctor",3231)
function init(a)
local b=g.baseJsonUI:new("UI_heroFormation_counsellor_hero_chooseItem")
a:addChild(b)
a.label_name=b:getUIByName("Label_name")
a.label_level=b:getUIByName("Label_level")
a.image_frame=b:getUIByName("Image_frame")
a._inBtn=b:getUIByName("Button_in")
b:addEvent(a:createEventTable())
b:addTouchBeginSoundMap(a:createTabSound())
a.button_in=b:getUIByName("Button_in")
a.button_in:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.image_frame:setTouchEnabled(true)
end
_B(_M,"createEventTable",4199,"createTabSound",2276)
function onTouchIcon(a)
g.moduleManager.open(g.panelNameConst.counsellorDetailPanel,{a.heroInfo,1})
end
function setData(a,b)
a:clearData()
a.heroInfo=b
a.item=CounsellorItemIcon:new()
a.item:setItem(b)
a.item:showStar()
a.item:showNewTip()
a.image_frame:addChild(a.item)
a.label_name:setText(a.heroInfo:getName())
a.label_level:setText("LV."..a.heroInfo["reinforce_level"])
local c,d,e=g.qualityColourConst.getColourByQualityId(a.heroInfo:getQuality())
a.label_name:setColor(ccc3(c,d,e))
end
_B(_M,"clearData",2584,"createInstance",239,"dispose",1275,"getInBtn",54) end)
_R("game/modules/counsellor/component/CounsellorFragmentGuideCell",function(...) module(...,_SU"BaseGuideCell",_PS)
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_counsellor_hero_getway_cell")
a.panel:getUIByName("Panel_bg_0"):setTouchEnabled(false)
a.img_icon=a.panel:getUIByName("Image_19")
a.img_icon:setAnchorPoint(ccp(0,0))
a.img_icon:setPositionX(a.img_icon:getPositionX()-40)
a.img_icon:setPositionY(a.img_icon:getPositionY()-40)
a.lb_copyName=a.panel:getUIByName("Label_title")
a.lb_title=a.panel:getUIByName("Label_battleName")
a.img_lock=a.panel:getUIByName("Image_lock")
a.img_go=a.panel:getUIByName("Image_go")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
function setData(a,b,c)super.setData(a,b,c)a:setTouch()end end)
_R("game/modules/counsellor/component/CounsellorInfoAttrItem",function(...) module(...,_SU"BaseUI",_PS)
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_counsellor_hero_info_attr")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
function setItem(a,b)
local c=b.attrList
for d,e in ipairs({1,3,2,4})do
local f=c[d][1]
local h=g.databaseManager.affixReader:getName(f)
local i=g.databaseManager.affixReader:getShowValue(f,c[d][2])
a:setLabel(e,lang("translate_1060")..h,i)
end
end
_B(_M,"setLabel",5490,"update",2,"createInstance",239) end)
_R("game/modules/counsellor/component/CounsellorInfoIntroItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_counsellor_hero_info_des")
a:addChild(a.panel)
a.des=a.panel:getUIByName("Label_des")
a:setSize(a.panel:getSize())
end
function setItem(a,b)a.des:setText(b.dbItem.des)end
_B(_M,"update",2,"createInstance",239) end)
_R("game/modules/counsellor/component/CounsellorInfoSkillItem",function(...) module(...,_SU"BaseUI",_PS)
CounsellorSkillIconCell=_RM"counsellor.component.CounsellorSkillIconCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_counsellor_hero_info_skill")
a.listView=a.panel:getUIByName("ListView_skill_show")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.listView:setPositionX(a.listView:getPositionX()+30)
a.listViewAdapterSkill=ListViewWithBaseCellAdapter:new()
a.listViewAdapterSkill:regUI(a.listView,CounsellorSkillIconCell,85,5,3,85,20)
end
function setItem(a,b)
a.heroInfo=b
local c={{item=a.heroInfo,level=0},{item=a.heroInfo,level=0}}
for d=1,a.heroInfo:starLimit()do
local e=a.heroInfo.dbItem.star_gift[d]
local f=e~=0 and g.databaseManager.herogiftReader:getRowById(e)
if e~=0 and(not f.replace_common_skill)and(not f.replace_anger_skill)then
table.insert(c,{item=a.heroInfo,isTrigger=true,level=d})
end
if a.heroInfo.dbItem.star_gift_new[d]~=0 then
table.insert(c,{item=a.heroInfo,level=d})
end
end
a.listViewAdapterSkill:resetData(c)
end
_B(_M,"update",2,"createInstance",239) end)
_R("game/modules/counsellor/component/CounsellorResonceCell",function(...) module(...,_SU"BaseUI",_PS)
BaseAttrItemCell=_RM"beautyToken.cell.BaseAttrItemCell"
_B(_M,"createInstance",239,"ctor",722)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_counsellor_hero_skill_tips_des_0")
a:initWidgetVariables(a.panel)
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"setData",696)
function _creatLabelDes(a,b)
local c=0
local d=15
local e,f=g.richTextUtil:hypertextToTable(b)
local h=g.richTextUtil:createRichTextFromTable(e,CCSize(a.Panel_3:getSize().width-c-d,0),f)
h:setAnchorPoint(ccp(0,0))
return h
end
_B(_M,"_getColor",4515)
function _initGift(a,b)
a.Panel_3:removeAllChildrenWithCleanup(true)
local c=#b
local d=0
local e=150
for f=c,1,-1 do
local h=b[f]
local i,j=h.isUnlock,h.giftId
local k=g.databaseManager.herogiftReader:getRowById(j)
local l=k.des or lang("heroFormation_2")
local m=string.format("<tp=1,c=52f91e,fs=22,>%s@|",l)
if(not i)then
m=string.format("<tp=1,c=ffffff,fs=22,>%s@|",l)
end
m="<>"..m
local n=a:_creatLabelDes(m)
a.Panel_3:addChild(n)
d=d+n:getTextHeight()+7
n:setPosition(ccp(3,d))
end
local o=10
a:setSize(CCSize(a.panel:getSize().width,d+o))
end
_B(_M,"dispose",224) end)
_R("game/modules/counsellor/component/CounsellorSkillIconCell",function(...) module(...,_SU"BaseListViewCell",_PS)
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_counsellor_hero_info_skill_cell")
a.imageType=a.panel:getUIByName("Image_skill_type")
a.imageIcon=a.panel:getUIByName("Image_skill_icon")
a.labelLevelNum=a.panel:getUIByName("Label_level_num")
a.imageLevelBg=a.panel:getUIByName("Image_level_bg")
a.imageLock=a.panel:getUIByName("Image_no_lock_mask")
a.labelLock=a.panel:getUIByName("Label_7")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addTouchEventListener(function(b,c)
if c==TOUCH_EVENT_BEGAN then
AudioEngine.playEffectByID(2)
elseif c==TOUCH_EVENT_ENDED then
local d=tolua.cast(b:getTouchStartPos(),"CCPoint")
if a.counsellorItem and a.index then
g.moduleManager.open(g.panelNameConst.counsellorSkillInfoPanel,{a.counsellorItem,d,(a.index<=2 and a.index or(a.star+2)),a.isTrigger})
end
end
end)
end
function setData(a,b,c)
super.setData(a,b,c)
a.counsellorItem=b.item
a.index=c
a.star=b.level
a.isTrigger=b.isTrigger
a:_update()
end
function _update(a)
local b=a.counsellorItem
local c=b.advance_level
local d=b:starLimit()
local e
local f
a.labelLevelNum:setVisible(false)
a.imageLevelBg:setVisible(false)
if a.index==1 then
a.imageType:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_pugong"))
local h=1
local i=g.databaseManager.skillReader:getRowById(b.dbItem.com_atk)
local j
for k=1,d do
if a.counsellorItem.dbItem.star_gift[k]~=0 then
local l=g.databaseManager.herogiftReader:getRowById(a.counsellorItem.dbItem.star_gift[k])
if l.replace_common_skill then
if k<=c then
h=h+1
j=a.counsellorItem.dbItem.star_gift[k]
end
a.labelLevelNum:setVisible(true)
a.imageLevelBg:setVisible(true)
end
end
end
if j then
local m=g.databaseManager.herogiftReader:getRowById(j)
i=g.databaseManager.skillReader:getRowById(m.replace_common_skill)
end
a.labelLevelNum:setText(h)
f=i.icon
a.imageLock:setVisible(false)
a.imageType:setVisible(true)
elseif a.index==2 then
a.imageType:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_nugong"))
local n=1
local o=g.databaseManager.skillReader:getRowById(b.dbItem.angry_atk)
local p
for q=1,d do
if a.counsellorItem.dbItem.star_gift[q]~=0 then
local r=g.databaseManager.herogiftReader:getRowById(a.counsellorItem.dbItem.star_gift[q])
if r.replace_anger_skill then
if q<=c then
n=n+1
p=a.counsellorItem.dbItem.star_gift[q]
end
a.labelLevelNum:setVisible(true)
a.imageLevelBg:setVisible(true)
end
end
end
if p then
local s=g.databaseManager.herogiftReader:getRowById(p)
o=g.databaseManager.skillReader:getRowById(s.replace_anger_skill)
end
a.labelLevelNum:setText(n)
e=o.des
f=o.icon
a.imageLock:setVisible(false)
a.imageType:setVisible(true)
else
local t
if a.isTrigger then
t=g.databaseManager.herogiftReader:getRowById(b.dbItem.star_gift[a.star])
else
t=g.databaseManager.herogiftReader:getRowById(b.dbItem.star_gift_new[a.star])
end
e=t.des
f=t.icon
a.imageType:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_beidong"))
a.imageLock:setVisible(c<a.star)
a.imageType:setVisible(c>=a.star)
a.labelLock:setText(a.star..lang("translate_3539"))
end
a.imageIcon:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,f))
end end)
_R("game/modules/counsellor/component/CounsellorStarPreviewItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152,"createInstance",239)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_counsellor_hero_star_preview_cell")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.defaultHeight=a.panel:getSize().height
a.labelLevel=a.panel:getUIByName("Label_star_level")
a.imageTitle=a.panel:getUIByName("Image_line")
for b=1,2 do
local c=(b==2 and"_1"or"")
a["panelSkill"..b]=a.panel:getUIByName("Panel_skill_bg"..c)
a["labelName"..b]=a.panel:getUIByName("Label_skill_name"..c)
a["labelSkillLv"..b]=a.panel:getUIByName("Label_skill_level"..c)
a["labelDes"..b]=a.panel:getUIByName("Label_skill_des"..c)
a["imageIcon"..b]=a.panel:getUIByName("Image_skill_icon"..c)
a["imageType"..b]=a.panel:getUIByName("Image_skill_type"..c)
end
end
function setData(a,b,c)
a.data=b
if b.level==0 then
a.labelLevel:setText("【"..b.level..lang("translate_3553"))
else
a.labelLevel:setText(lang("translate_3554")..b.level..lang("translate_3553"))
end
local d=#b.skill
if d<=1 then
a.panelSkill2:setVisible(false)
end
local e
if b.level<=b.counsellor.advance_level then
e=ccc3(0x52,0xf9,0x1e)
else
e=ccc3(0xec,0xd7,0xb7)
end
local f=0
for h=d,1,-1 do
local i
if b.level==0 then
if h==1 then
i={replace_common_skill=b.skill[h]}
else
i={replace_anger_skill=b.skill[h]}
end
else
i=g.databaseManager.herogiftReader:getRowById(b.skill[h])
end
if i.replace_common_skill then
f=f+100
a["panelSkill"..h]:setPositionY(f-90)
a["imageType"..h]:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_pugong"))
a["labelSkillLv"..h]:setText("("..b.skillLv[h]..lang("translate_3555"))
local j=g.databaseManager.skillReader:getRowById(i.replace_common_skill)
a["labelName"..h]:setText(j.name)
a["labelDes"..h]:setText(j.desc)
a["imageIcon"..h]:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,j.icon))
elseif i.replace_anger_skill then
f=f+180
a["panelSkill"..h]:setPositionY(f-90)
a["imageType"..h]:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_nugong"))
a["labelSkillLv"..h]:setText("("..b.skillLv[h]..lang("translate_3555"))
local k=g.databaseManager.skillReader:getRowById(i.replace_anger_skill)
a["labelName"..h]:setText(k.name)
a["labelDes"..h]:setText(k.desc)
a["imageIcon"..h]:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,k.icon))
else
f=f+100
a["panelSkill"..h]:setPositionY(f-90)
a["imageType"..h]:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_beidong"))
a["labelSkillLv"..h]:setText("")
a["labelName"..h]:setText(i.name)
a["labelDes"..h]:setText(i.des)
a["imageIcon"..h]:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,i.icon))
end
a["labelDes"..h]:setColor(e)
end
f=f+20
a.labelLevel:setPositionY(f)
a.imageTitle:setPositionY(f)
f=f+20
a.panel:setSize(CCSize(580,f))
a:setSize(CCSize(580,f))
end
_B(_M,"clearData",222,"dispose",224,"getSkillDes",6081,"getSkillValue",4585) end)
_R("game/modules/counsellor/wash/CounsellorWashDirectPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CounsellorProxy=_RM"counsellor.CounsellorProxy"
SoulStoneWashDireCell1=_RM"counsellor.wash.component.washDorectionCell.SoulStoneWashDireCell1"
SoulStoneWashDireCell2=_RM"counsellor.wash.component.washDorectionCell.SoulStoneWashDireCell2"
SoulStoneWashDireCell3=_RM"counsellor.wash.component.washDorectionCell.SoulStoneWashDireCell3"
AdvancedCostCell=_RM"heroSoulJade.component.AdvancedCostCell"
SoulStoneConst=_RM"heroSoulJade.SoulStoneConst"
function ctor(a,b,c)
super.ctor(a,b)
a._selectedChooseOne=true
a._selectedChooseTwo=false
a._attrLock=-1
a._qualityLock=-1
a._aimAttrLock=-1
a._curQualityHasNum=0
a._qualityHasNum=0
a.costIsEnough=false
a.proxy=CounsellorProxy:ins()
a:addNoter()
a:initData(c)
a:_initLayout()
a:initChooseState()
end
function addNoter(a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.washUpdateHandler,a)end
_B(_M,"removeNoter",841)
function initData(a,b)
a.item=b
a._washData=a.item.washMap
a._dbData=g.databaseManager.counsellorConfigReader:getRowById(1)
a._dbXilianReader=g.databaseManager.counsellorWashReader
a._qualityLock=a._dbData.soul_quality_affix[1]
a:checkCanChoose()
end
function updateData(a,b)
a._washData=a.item.washMap
if a._qualityLock then
local c=a._washData
local d=0
for e,f in pairs(c)do
if f.attr_id and f.attr_quality and f.attr_quality>=a._qualityLock then
d=d+1
end
end
a._curQualityHasNum=d
end
end
function checkCanChoose(a)
local b=false
local c=a._dbData.soul_quality_affix
local d=c[#c]
local e=a._washData
local f={}
for h,i in ipairs(e)do
if b then
break
end
if i.attr_id then
for j=#c,1,-1 do
local k=c[j]
if b then
break
end
local l=i.attr_quality or 0
if a._qualityLock==k then
if not f[k]then
local m=0
for n,o in pairs(e)do
if o.attr_id and o.attr_quality and o.attr_quality>=k then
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
if s.attr_id and s.attr_quality and s.attr_quality>=k then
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
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_counsellor_hero_xilian_directive")
a:addWidget(a.panel)
a:setOutSideClose(true)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._listview={}
a._panelList={}
a._listViewAdapter={}
for b=1,3 do
a._listview[b]=a.panel:getUIByName("ListView_cell"..b)
a._panelList[b]=a.panel:getUIByName("Panel_attr"..b)
a._listViewAdapter[b]=ListViewWithBaseCellAdapter:new()
a._listViewAdapter[b]:regUI(a._listview[b],a["SoulStoneWashDireCell"..b],50,4,0,0,0)
end
a._image_down1=a.panel:getUIByName("Image_attr_down1")
a._image_dian1=a.panel:getUIByName("Image_attr_dian1")
a._image_down2=a.panel:getUIByName("Image_attr_down2")
a._image_dian2=a.panel:getUIByName("Image_attr_dian2")
a._panelTouch=a.panel:getUIByName("Panel_touch")
a._panelTouchClose=a.panel:getUIByName("Panel_touch_1")
a._panelTouchClose:setVisible(false)
a._btnPull1=a.panel:getUIByName("Button_pull1")
a._btnPull1_1=a.panel:getUIByName("Button_pull1_1")
a._btnPull2=a.panel:getUIByName("Button_pull2")
a._btnPull2_1=a.panel:getUIByName("Button_pull2_1")
a._btnPull3=a.panel:getUIByName("Button_pull3")
a._btnPull3_1=a.panel:getUIByName("Button_pull3_1")
a._label_attr1=a.panel:getUIByName("Label_attr1_tips")
a._label_attr2=a.panel:getUIByName("Label_attr2_tips3")
a._label_attr2_1=a.panel:getUIByName("Label_attr2_tips3_1"):setVisible(false)
a._label_attr3=a.panel:getUIByName("Label_attr3_tips2")
a._panel_touch1=a.panel:getUIByName("Panel_attr1_touch")
a._panel_touch2=a.panel:getUIByName("Panel_attr2_touch")
a._panel_touch3=a.panel:getUIByName("Panel_attr3_touch")
a._xuanzhong_tip=a.panel:getUIByName("Image_xuanzhong_tips")
a._xuanzhong_tip:setVisible(false)
a._itemCostListView=ListViewWithBaseCellAdapter:new()
a._itemCostListView:regUI(a.panel:getUIByName("ListView_item_cost"),AdvancedCostCell,180)
a:initBtnState()
a:addSelectHandle()
end
_B(_M,"initBtnState",6412,"addSelectHandle",7803)
function getListDataById(a,b)
local c={}
if b==1 then
for d,e in pairs(a._washData)do
local f={}
if e.attr_id then
f.data=e
f.pos=d
f.callBack=function(c)a:chooseCell(b,c)end
table.insert(c,f)
end
end
elseif b==2 then
local g=a._dbData.soul_quality_affix
for h,i in pairs(g)do
local j={}
j.curQuality=i
j.callBack=function(c,d)
a:chooseCell(b,c,d)
end
local k=0
for l,m in pairs(a._washData)do
if m.attr_id and m.attr_quality>=i then
k=k+1
end
end
j.hasNum=k
table.insert(c,j)
end
elseif b==3 then
local n={}
for o,p in pairs(a._washData)do
if p.attr_id and p.attr_id>0 then
n[p.attr_id]=true
end
end
local q=a._dbXilianReader:getAllIds()
local r=-1
if a._attrLock~=-1 and a._washData[a._attrLock]["attr_id"]then
r=a._washData[a._attrLock]["attr_id"]
end
for s,t in ipairs(q)do
if not n[t]or(r~=-1 and r==t)then
local u={}
u.dbData=a._dbXilianReader:getRowById(t)
u.quality=a._qualityLock
u.callBack=function(c,d)
a:chooseCell(b,c,d)
end
table.insert(c,u)
end
end
end
return c
end
_B(_M,"updateListById",6610,"hideAllList",5308,"closeListById",4997,"initChooseState",4760)
function chooseCell(a,b,c,d)
a._label_attr1=a.panel:getUIByName("Label_attr1_tips")
a._label_attr2=a.panel:getUIByName("Label_attr2_tips3")
a._label_attr3=a.panel:getUIByName("Label_attr3_tips2")
if b==1 then
a._attrLock=c
local e=a._washData[a._attrLock]
if e.attr_quality then
local f=e.attr_quality
local h=g.databaseManager.counsellorWashReader:getRowById(e.attr_id)
local i=h.des
local j=(h.per==1 and e.attr_num/10000*100 or e.attr_num)..(h.per==1 and"%"or"")
a._label_attr1:setText(i.." "..j)
local k=ccc3(SoulStoneConst.COLOR_TAB[f][1],SoulStoneConst.COLOR_TAB[f][2],SoulStoneConst.COLOR_TAB[f][3])
a._label_attr1:setColor(k)
else
a._label_attr1:setText(lang("ui_4468"))
local l=ccc3(SoulStoneConst.COLOR_TAB[1][1],SoulStoneConst.COLOR_TAB[1][2],SoulStoneConst.COLOR_TAB[1][3])
a._label_attr1:setColor(l)
end
elseif b==2 then
a._qualityLock=c
a._curQualityHasNum=d
a._label_attr2:setText(SoulStoneConst.QUALITY_COLOR[a._qualityLock]..lang("translate_3879")..(a._curQualityHasNum or 0)..")")
local m=a._qualityLock
local n=ccc3(SoulStoneConst.COLOR_TAB[m][1],SoulStoneConst.COLOR_TAB[m][2],SoulStoneConst.COLOR_TAB[m][3])
a._label_attr2:setColor(n)
if a._aimAttrLock~=-1 then
a:chooseCell(3,a._aimAttrLock,a._aimLockData)
end
elseif b==3 then
a._aimLockData=d
a._aimAttrLock=d.id
local o=g.databaseManager.counsellorWashReader:getRowById(d.id)
local p=o.des
local q=d["value_"..a._qualityLock]
a._label_attr3:setText(p.." "..q[1].."-"..q[2])
if d.per==1 then
a._label_attr3:setText(p.." "..q[1]/100 .."% - "..q[2]/100 .."%")
end
end
a:closeListById(b)
a:setCost()
end
_B(_M,"setCost",7843)
function getRealQualityNum(a)
local b=a._curQualityHasNum+1
if a._attrLock~=-1 then
local c=a._washData[a._attrLock]
if c.attr_quality and c.attr_quality>=a._qualityLock then
b=b-1
end
else
local d=false
local e=false
for f,g in pairs(a._washData)do
if g.attr_id then
if g.attr_quality then
if g.attr_quality<a._qualityLock then
d=true
break
end
else
e=true
end
end
end
if not d and not e then
b=b-1
end
end
b=b>0 and b or 1
return b
end
_B(_M,"playNoChooseAction",7541)
function _directWash(a)
if a._attrLock==-1 then
a:playNoChooseAction()
g.alertSuspend:showAlert(lang("translate_3880"))
return
end
if not a.costIsEnough then
g.alertSuspend:showAlert(lang("translate_855"))
return
end
if a._selectedChooseTwo and a._aimAttrLock==-1 then
g.alertSuspend:showAlert(lang("translate_3881"))
return
end
if a._aimAttrLock~=-1 then
local b=a._washData[a._attrLock].attr_id
if a._washData[a._attrLock].attr_id then
local c={}
for d,e in pairs(a._washData)do
if e.attr_id and e.attr_id>0 then
c[e.attr_id]=true
end
end
if a._selectedChooseTwo and c[a._aimAttrLock]and b~=a._aimAttrLock then
g.alertSuspend:showAlert(lang("translate_4374"))
return
end
end
end
local f=g.databaseManager.counsellorWashReader:getRowById(a._washData[a._attrLock].attr_id)
if a._washData[a._attrLock].attr_quality>a._qualityLock and not(a._selectedChooseTwo and a._aimAttrLock==a._washData[a._attrLock].attr_id)then
local h=a._washData[a._attrLock]
local i=f.des
local j=(f.per==1 and math.ceil(h.attr_num/10000*100)or h.attr_num)..(f.per==1 and"%"or"")
local k=string.format(lang("translate_4375"),
SoulStoneConst.COLOR_TAB_STR[h.attr_quality],i)
local l={
cancelCb=nil,
sureCb=function()
a.proxy:directWash(a.item,a._attrLock,a._qualityLock,(a._aimAttrLock~=-1 and a._selectedChooseTwo)and a._aimAttrLock or 0)
end,
richText=k,
tip1=nil,
tip2=nil,
cancelBtnText=lang("friend_19"),
sureBtnText=lang("friend_18")
}
g.moduleManager.open(g.panelNameConst.spendGoldNewPanel,l)
return
end
if a._washData[a._attrLock].attr_num>=f["value_"..a._qualityLock][2]then
if a._selectedChooseTwo and a._aimAttrLock==a._washData[a._attrLock].attr_id then
g.alertSuspend:showAlert(lang("translate_4376"))
return
else
local m=a._washData[a._attrLock]
local n=f.des
local o=(f.per==1 and math.ceil(m.attr_num/10000*100)or m.attr_num)..(f.per==1 and"%"or"")
local p=string.format(lang("translate_4377"),
SoulStoneConst.COLOR_TAB_STR[m.attr_quality],n)
local q={
cancelCb=nil,
sureCb=function()
a.proxy:directWash(a.item,a._attrLock,a._qualityLock,(a._aimAttrLock~=-1 and a._selectedChooseTwo)and a._aimAttrLock or 0)
end,
richText=p,
tip1=nil,
tip2=nil,
cancelBtnText=lang("friend_19"),
sureBtnText=lang("friend_18")
}
g.moduleManager.open(g.panelNameConst.spendGoldNewPanel,q)
return
end
end
local r=a._washData[a._attrLock]
local s=a._attrLock
if r.attr_lock then
local t=g.databaseManager.counsellorWashReader:getRowById(r.attr_id)
local u=t.des
local v=(t.per==1 and math.ceil(r.attr_num/10000*100)or r.attr_num)..(t.per==1 and"%"or"")
local w=u.." "..v.."("..string.format("%d",r.att_per).."%)"
local x=string.format(lang("translate_3883"),
SoulStoneConst.COLOR_TAB_STR[r.attr_quality],w)
local y={
cancelCb=nil,
sureCb=function()
a.proxy:directWash(a.item,s,a._qualityLock,(a._aimAttrLock~=-1 and a._selectedChooseTwo)and a._aimAttrLock or 0)
end,
richText=x,
tip1=nil,
tip2=nil,
cancelBtnText=lang("friend_19"),
sureBtnText=lang("friend_18")
}
g.moduleManager.open(g.panelNameConst.spendGoldNewPanel,y)
else
a.proxy:directWash(a.item,s,a._qualityLock,(a._aimAttrLock~=-1 and a._selectedChooseTwo)and a._aimAttrLock or 0)
end
end
function washUpdateHandler(a,b)
a:updateData(b)
a:chooseCell(1,a._attrLock)
a:chooseCell(2,a._qualityLock,a._curQualityHasNum)
a:setCost()
end
_B(_M,"createEventTable",7490,"createTabSound",4386,"dispose",6145)
function getName(a)return g.panelNameConst.counsellorWashDirectPanel end end)
_R("game/modules/counsellor/wash/CounsellorWashEquipPanel",function(...) module(...,_SU"BasePanel",_PS)
CounsellorProxy=_RM"counsellor.CounsellorProxy"
CounsellorWashAttrCell=_RM"counsellor.wash.component.CounsellorWashAttrCell"
_B(_M,"dispose",1664)
function ctor(a,b,c)
super.ctor(a,b)
a.heroInfo=c
a.proxy=CounsellorProxy:ins()
a:initLayout()
a:setData()
a:setBlackBg()
a:addNoter()
end
function addNoter(a)
regNotification(g.noteConst.NOTE_COUNSELLOR_WASH_UNLOCK,a.onWashUnLockPos,a)
end
function removeNoter(a)removeNotification(g.noteConst.NOTE_COUNSELLOR_WASH_UNLOCK,a)end
_B(_M,"onWashUnLockPos",3122)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_counsellor_hero_xilian_equip")
a:addWidget(a.panel)
for b=0,6 do
a["Panel_pos"..b]=a.panel:getUIByName("Panel_pos"..b)
a["cell_"..b]=CounsellorWashAttrCell:new()
a["Panel_pos"..b]:addChild(a["cell_"..b])
end
a.panel:getUIByName("Button_equip"):enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.panel:getUIByName("Button_fanhui"):enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a)
for b=0,6 do
a["cell_"..b]:setData(a.heroInfo,b)
end
end
function equipAttr(a)
local b=function()a:close()end
a.proxy:equipAttrToCounsellor(a.heroInfo,b)
end
function createEventTable(a)
local b={}
b["Button_equip"]=function()a:equipAttr()end
b["Button_fanhui"]=function()a:close()end
return b
end
function createTabSound(a)
local b={}
b["Button_fanhui"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_equip"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst.counsellorWashEquipPanel end end)
_R("game/modules/counsellor/wash/CounsellorWashRewardPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CounsellorProxy=_RM"counsellor.CounsellorProxy"
CounsellorWashRewardCell=_RM"counsellor.wash.component.CounsellorWashRewardCell"
_B(_M,"dispose",2078)
function ctor(a,b,c)
super.ctor(a,b)
a.heroInfo=c
a.proxy=CounsellorProxy:ins()
a:initLayout()
a:refreshListView()
a:setOutSideClose(true)
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_counsellor_hero_xilian_reward")
a:addWidget(a.panel)
a.ListView_tupodesc=a.panel:getUIByName("ListView_tupodesc")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.ListView_tupodesc,CounsellorWashRewardCell,100,10,8,100,10)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:getUIByName("Button_get"):enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
end
function refreshListView(a)
local b=a.heroInfo.washReturn
a._listViewAdapter:resetData(b)
a.list_data=b
end
function createEventTable(a)
local b={}
b["Button_get"]=function()a:receiveReturn()end
return b
end
function receiveReturn(a)
local b=function()
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,a.list_data)
g.rewardManager:addRewardsByFixTb(a.list_data,false)
a:close()
end
a.proxy:receiveReturn(a.heroInfo,b)
end
_B(_M,"createTabSound",1945)
function getName(a)return g.panelNameConst.counsellorWashRewardPanel end end)
_R("game/modules/counsellor/wash/CounsellorWashUIAdapter",function(...) module(...,seeall"lib.Class",_PS)UIEffectUtil=require"ui.UIEffectUtil"CounsellorProxy=_RM"counsellor.CounsellorProxy"FormationTipUtil=_RM"heroFormation.FormationTipUtil"CounsellorWashAttrCell=_RM"counsellor.wash.component.CounsellorWashAttrCell"
_B(_M,"dispose",1664)
function ctor(a)super.ctor(a)a.proxy=CounsellorProxy:ins()a:initLayout()a:addNoter()end
function addNoter(a)regNotification(g.noteConst.NOTE_COUNSELLOR_WASH_EQUIP,a.onWashEquipPos,a)regNotification(g.noteConst.NOTE_COUNSELLOR_WASH_UNLOCK,a.onWashUnLockPos,a)end
function removeNoter(a)removeNotification(g.noteConst.NOTE_COUNSELLOR_WASH_EQUIP,a)removeNotification(g.noteConst.NOTE_COUNSELLOR_WASH_UNLOCK,a)end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_counsellor_hero_xilian"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.Label_num=a.panel:getUIByName"Label_num"a.Label_consumeNum=a.panel:getUIByName"Label_consumeNum"a.Button_awake=a.panel:getUIByName"Button_awake"a.Button_equip=a.panel:getUIByName"Button_equip"a.Button_direct=a.panel:getUIByName"Button_directive"a.Image_rewardRed=a.panel:getUIByName"Image_rewardRed"a.Image_cellFloor=a.panel:getUIByName"Image_25"a.panel:getUIByName"Button_awake":enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.panel:getUIByName"Button_equip":enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.panel:getUIByName"Button_directive":enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)for b=0,6 do a["Panel_pos"..b]=a.panel:getUIByName("Panel_pos"..b)a["cell_"..b]=CounsellorWashAttrCell:new()a["Panel_pos"..b]:addChild(a["cell_"..b])end end
function onWashEquipPos(a,b)local c=b.data.pos a.cell_0:setData(a.heroInfo,0)a["cell_"..c]:setData(a.heroInfo,c)a.isNotClick=false FormationTipUtil:showFcTip()a:setBtnState(a.cell_0 .isLevelup,a.cell_0 .isIDSame)a.Image_cellFloor:setVisible(not a.cell_0 .isLevelup)if true then return end end
_B(_M,"onWashUnLockPos",3122)
function palyEquipEffect(a,b)local c=function()a["cell_"..b]:setData(a.heroInfo,b)a.isNotClick=false FormationTipUtil:showFcTip()a:setBtnState(a.cell_0 .isLevelup,a.cell_0 .isIDSame)a.Image_cellFloor:setVisible(not a.cell_0 .isLevelup)end UIEffectUtil:playArmatureOnce("counsellorXilian_equip_"..b,nil,ccp(56,56),1,a.cell_0,2,c)end
_B(_M,"_update",705)
function showCostNum(a)local b=a.heroInfo.dbItem.xilian_cost local c=g.mainData.bagData:getNumByTempId(b[1][2])a.Label_num:setText(c)a.Label_consumeNum:setText(string.format("/%s",b[1][3]))local d=a.Label_num:getSize()local e=a.Label_num:getPositionX()+d.width a.Label_consumeNum:setPositionX(e+2)if b[1][3]>c then a.Label_num:setColor(ccc3(255,0,0))else a.Label_num:setColor(ccc3(0,255,0))end a.Image_rewardRed:setVisible(next(a.heroInfo.washReturn)~=nil)end
function setHeroInfo(a,b)a.isNotClick=false a.heroInfo=b a:showCostNum()for c=0,6 do a["cell_"..c]:setData(a.heroInfo,c)end a:setBtnState(a.cell_0 .isLevelup,a.cell_0 .isIDSame)a.Image_cellFloor:setVisible(not a.cell_0 .isLevelup)end
function createEventTable(a)local b={}b.Button_awake=function()a:onWashCounsellor()end b.Button_equip=function()if a.isNotClick then return end g.moduleManager.open(g.panelNameConst.counsellorWashEquipPanel,a.heroInfo)end b.Button_directive=function()g.moduleManager.open(g.panelNameConst.counsellorWashDirectPanel,a.heroInfo)end b.Button_shuoming=function()g.moduleManager.open(g.panelNameConst.introductionPanel,145)end b.Button_reward=function()a:getReward()end return b end
function createTabSound(a)local b={}b.Button_awake=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_equip=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_directive=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_shuoming=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_reward=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
function getReward(a)if a.isNotClick then return end if next(a.heroInfo.washReturn)then g.moduleManager.open(g.panelNameConst.counsellorWashRewardPanel,a.heroInfo)else g.alertSuspend:showAlert(lang"translate_4336")end end
function onWashCounsellor(a)if a.isNotClick then return end if a.heroInfo.washTmp and a.heroInfo.washTmp.attr_quality and a.heroInfo.washTmp.attr_quality>=5 then local b=function()a:washCounsellor()end local c=function()end g.alertManager:showAlert(lang"translate_4337",b,lang"friend_18",c,lang"friend_19",lang"app_6",true)else a:washCounsellor()end end
function washCounsellor(a)local b=function()a:showCostNum()a.cell_0:setData(a.heroInfo,0)a.cell_0:palyEquipEffect()a:setBtnState(a.cell_0 .isLevelup,a.cell_0 .isIDSame)a.Image_cellFloor:setVisible(not a.cell_0 .isLevelup)for b=1,6 do a["cell_"..b]:setState()end a.Image_rewardRed:setVisible(next(a.heroInfo.washReturn)~=nil)end a.proxy:washCounsellor(a.heroInfo,b)end
function setBtnState(a,b,c)if b then a.Button_awake:setTouchEnabled(false)g.util:shader(a.Button_awake,1,true)a.Button_direct:setTouchEnabled(false)g.util:shader(a.Button_direct,1,true)else a.Button_awake:setTouchEnabled(true)g.util:shader(a.Button_awake,0,true)a.Button_direct:setTouchEnabled(true)g.util:shader(a.Button_direct,0,true)end if c then a.Button_equip:setTouchEnabled(false)g.util:shader(a.Button_equip,1,true)else a.Button_equip:setTouchEnabled(true)g.util:shader(a.Button_equip,0,true)end end end)
_R("game/modules/counsellor/wash/CounsellorWashUnlockPanel",function(...) module(...,_SU"BasePanel",_PS)
CounsellorProxy=_RM"counsellor.CounsellorProxy"
function ctor(a,b,c)
super.ctor(a,b)
a.index=c.index
a.heroInfo=c.heroInfo
a:initLayout()
a.proxy=CounsellorProxy:ins()
a:setBlackBg()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_counsellor_hero_xilian_unlock")
a:addWidget(a.panel)
a["Label_name"]=a.panel:getUIByName("Label_name")
a["Label_ownNum"]=a.panel:getUIByName("Label_ownNum")
a["Label_useNum"]=a.panel:getUIByName("Label_useNum")
a["Label_cost_des"]=a.panel:getUIByName("Label_cost_des")
a["Image_icon"]=a.panel:getUIByName("Image_icon")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
local b=a.heroInfo.dbItem.xilian_item_unlock
local c=g.mainData.bagData:getNumByTempId(b[1][2])
a.Label_ownNum:setText(c)
a.Label_useNum:setText(string.format("|%s",b[1][3]))
a._icon=g.priceIconFactory:createIconByTable(b[1],g.priceTypeConst.TYPE_5,false,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a.Image_icon:addChild(a._icon)
local d=g.itemFactory:getRecord(b[1][2])
a["Label_name"]:setText(d.name)
if b[1][3]>c then
a.Label_ownNum:setColor(ccc3(255,0,0))
else
a.Label_ownNum:setColor(ccc3(0,255,0))
end
end
function unlockCounsellorWashPos(a)
local b=function()a:close()g.alertSuspend:showAlert(lang("zyl_4"))end
a.proxy:unlockCounsellorWashPos(a.heroInfo,a.index,b)
end
function createEventTable(a)
local b={}
b["Button_use"]=function()a:unlockCounsellorWashPos()end
b["Button_close"]=function()a:close()end
return b
end
function createTabSound(a)
local b={}
b["Button_use"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_close"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst.counsellorWashUnlockPanel end end)
_R("game/modules/counsellor/wash/component/CounsellorWashAttrCell",function(...) module(...,_SU"BaseUI",_PS)
CounsellorProxy=_RM"counsellor.CounsellorProxy"
UIEffectUtil=_RU"UIEffectUtil"
function ctor(a)
super.ctor(a)
a:initLayout()
a.equipEffectName="counsellorXilian_equip"
a.qualityEffectTab={}
a.qualityEffectTab[1]="counsellorXilian_bai"
a.qualityEffectTab[2]="counsellorXilian_lv"
a.qualityEffectTab[3]="counsellorXilian_lan"
a.qualityEffectTab[4]="counsellorXilian_zi"
a.qualityEffectTab[5]="counsellorXilian_cheng"
a.qualityEffectTab[6]="counsellorXilian_hong"
a.qualityEffectTab[7]="counsellorXilian_jin"
a.qualityTab={}
a.qualityTab[1]="counsellor_bai"
a.qualityTab[2]="counsellor_lv"
a.qualityTab[3]="counsellor_lan"
a.qualityTab[4]="counsellor_zi"
a.qualityTab[5]="counsellor_cheng"
a.qualityTab[6]="counsellor_hong"
a.qualityTab[7]="counsellor_jin"
a.proxy=CounsellorProxy:ins()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_counsellor_hero_xilian_cell")
a:addChild(a.panel)
a.Label_des=a.panel:getUIByName("Label_des")
a.Label_attr=a.panel:getUIByName("Label_attr")
a.Image_attr=a.panel:getUIByName("Image_attr")
a.Panel_attr2=a.panel:getUIByName("Panel_attr2")
a.Image_up=a.panel:getUIByName("Image_up")
UIEffectUtil:playFloat(a.Image_up,ccp(0,-5),ccp(0,5),0.85)
a.Label_des:setText(" ")
a.Label_attr:setText(" ")
a.Image_lock=a.panel:getUIByName("Image_lock")
g.util.addLabelStrokeHex(a.Label_des,"432e27")
g.util.addLabelStrokeHex(a.Label_attr,"432e27")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function setData(a,b,c)
a.heroInfo=b
a.index=c
local d=nil
if c<=0 then
d=b.washTmp
else
d=b.washMap[c]
end
a.is_lock=d.is_lock
a.is_lock_attr=d.is_lock_attr
a.attr_id=d.attr_id
a.attr_num=d.attr_num
a.attr_type=d.attr_type
a.attr_quality=d.attr_quality
a:setAttrShow()
a:setState()
end
function setAttrShow(a)
if a.attr_id then
a.Image_attr:setVisible(true)
local b=g.databaseManager.counsellorWashReader:getRowById(a.attr_id)
local c=b.affix_id
a.Label_des:setText(b.des)
a.Label_attr:setText("+"..g.databaseManager.affixReader:getShowValue(c,a.attr_num))
local d=string.format("%scounsellor_hero/%s.png",g.resPathConst.UiSource,a.qualityTab[a.attr_quality])
a.Image_attr:loadTexture(d)
else
a.Image_attr:setVisible(false)
a.Label_des:setText(" ")
a.Label_attr:setText(" ")
end
end
function setState(a)
a.Image_lock:setVisible(a.is_lock)
a.isIDSame,a.isLevelup=a:chackLevelUp()
a.Image_up:setVisible(a.isLevelup)
a:stopLvUpEffect()
if a.isLevelup and a.index==0 then
a:palyLvUpEffect()
end
end
function palyEquipEffect(a,b)
UIEffectUtil:playArmatureOnce(a.qualityEffectTab[a.attr_quality],nil,ccp(0,0),1,a.Image_attr,2,b)
end
function palyEquipEffect2(a,b)
if not a.is_lock then
UIEffectUtil:playArmatureOnce(a.equipEffectName,nil,ccp(0,0),1,a.Panel_attr2,2,b)
end
end
function palyLvUpEffect(a)
a._amature=UIEffectUtil:playArmature("counsellorXilian_levelUp",nil,ccp(0,0),1,a.Image_attr,2)
end
function stopLvUpEffect(a)
if a._amature then
a._amature:getAnimation():stop()
a._amature:removeFromParentAndCleanup(true)
a._amature=nil
end
end
function onClock(a)
if a.is_lock then
local b={heroInfo=a.heroInfo,index=a.index}
g.moduleManager.open(g.panelNameConst.counsellorWashUnlockPanel,b)
elseif a.attr_id then
a.isIDSame,a.isLevelup=a:chackLevelUp()
if a.isLevelup then
local c=function()a.Image_up:setVisible(false)end
a.proxy:equipAttrToCounsellor(a.heroInfo,c,true)
end
end
end
function chackLevelUp(a)
if a.index~=0 and a.attr_id and a.heroInfo.washTmp and a.heroInfo.washTmp.attr_id then
if a.attr_id==a.heroInfo.washTmp.attr_id then
return true,a.attr_num<a.heroInfo.washTmp.attr_num or a.attr_quality<a.heroInfo.washTmp.attr_quality
end
elseif a.index==0 and a.heroInfo.washTmp and a.heroInfo.washTmp.attr_id then
for b,c in ipairs(a.heroInfo.washMap)do
if c.attr_id then
if c.attr_id==a.heroInfo.washTmp.attr_id then
return true,c.attr_num<a.heroInfo.washTmp.attr_num or c.attr_quality<a.heroInfo.washTmp.attr_quality
end
end
end
end
return false,false
end
function createEventTable(a)
local b={}
b["Panel_click"]=function()a:onClock()end
return b
end
_B(_M,"createTabSound",1999,"createInstance",239) end)
_R("game/modules/counsellor/wash/component/CounsellorWashAttrTipsItem",function(...) module(...,_SU"BaseUI",_PS)
function ctor(a)
a:initLayout()
a:initHelp()
a.isHelp=false
a.panel:addEvent(a:createEventTable())
end
function setItem(a,b)a.heroInfo=b a:updateGift(b.washMap)end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_counsellor_hero_xilian_attr")
a:addChild(a.panel)
a.listViewHelp=a.panel:getUIByName("ListView_shuoming")
a.listView=a.panel:getUIByName("ListView_content")
a.imageHelp=a.panel:getUIByName("Image_bg_0")
a:setSize(a.panel:getSize())
end
function initHelp(a)
local b=g.databaseManager.counsellorConfigReader:getRowById(1)
local c=b.taoluezhi
for d,e in ipairs(c)do
if d>1 then
local f=a:createCell2()
a.listViewHelp:pushBackCustomItem(f)
local h=f:getUIByName("Label_des1")
local i=f:getUIByName("Label_taoluezhi")
i:setText(e)
h:setText(lang("quality_"..d)..lang("translate_4338"))
end
end
a.imageHelp:setVisible(false)
end
_B(_M,"createInstance",239)
function createCell(a)
local b=g.baseJsonUI:new("UI_counsellor_hero_xilian_attr_cell")
b:setTouchEnabled(false)
return b
end
function createCell2(a)
local b=g.baseJsonUI:new("UI_counsellor_hero_xilian_attr_shuomingCell")
return b
end
function dispose(a)
a.listview:removeAllItems()
a.listview=nil
a.washItem=nil
super.dispose(a)
end
function updateGift(a,b)
local c=g.databaseManager.counsellorWashReader
if not a.washItem then
a.washItem={}
local d=a:createCell()
a.washItem[0]=d
a.listView:pushBackCustomItem(d)
for e=1,a.heroInfo.dbItem.xilian_num do
local f=a:createCell()
table.insert(a.washItem,f)
a.listView:pushBackCustomItem(f)
end
end
local h=1
local i=0
local j=g.databaseManager.counsellorConfigReader:getRowById(1)
for k=1,a.heroInfo.dbItem.xilian_num do
if b[k].attr_id then
local l=a.washItem[h]:getUIByName("Label_att_name")
local m=a.washItem[h]:getUIByName("Label_att_num")
local n=g.databaseManager.counsellorWashReader:getRowById(b[k].attr_id).affix_id
l:setText(g.databaseManager.counsellorWashReader:getRowById(b[k].attr_id).des)
m:setText(g.databaseManager.affixReader:getShowValue(n,b[k].attr_num))
local o=ccc3(g.qualityColourConst.getColourByQualityId(b[k].attr_quality))
l:setColor(o)
m:setColor(o)
i=i+j.taoluezhi[b[k].attr_quality]
h=h+1
end
end
for p=h,a.heroInfo.dbItem.xilian_num do
local q=a.washItem[p]:getUIByName("Label_att_name")
local r=a.washItem[p]:getUIByName("Label_att_num")
q:setText("")
r:setText("")
end
a.washItem[0]:getUIByName("Label_att_num"):setText(i)
end
function createEventTable(a)
local b={}
b["Button_tishi"]=function()
a.isHelp=not a.isHelp
a.imageHelp:setVisible(a.isHelp)
end
return b
end end)
_R("game/modules/counsellor/wash/component/CounsellorWashRewardCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",223)
function setData(a,b,c)
super.setData(a,b,c)
if a._icon==nil then
a._icon=g.priceIconFactory:createIconByTable(b,g.priceTypeConst.TYPE_5,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a:addChild(a._icon)
if a._icon.setNumFontSize then
a._icon:setNumFontSize(18)
end
else
a._icon:removeFromParentAndCleanup(true)
a._icon=nil
a:setData(b,c)
end
end end)
_R("game/modules/counsellor/wash/component/washDorectionCell/SoulStoneWashDireCell1",function(...) module(...,_SU"BaseListViewCell",_PS)
SoulStoneConst=_RM"heroSoulStone.SoulStoneConst"
data=nil
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_counsellor_hero_xilian_directive_cell1")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a.label_att_name=a._panel:getUIByName("Label_att_name_1")
a.label_att_num=a._panel:getUIByName("Label_att_num_1")
a.label_att_per=a._panel:getUIByName("Label_att_per_1")
a.label_none=a._panel:getUIByName("Label_att_name_none")
a.image_xuanzhong=a._panel:getUIByName("Image_xuanzhong1")
a.panelCell1=a._panel:getUIByName("Panel_click1")
local function b(b,c)
if c==TOUCH_EVENT_ENDED then
a:clickFunc()
end
end
a.panelCell1:addTouchEventListener(b)
end
_B(_M,"clickFunc",3793,"addNoter",2,"removeNoter",2,"setData",5018,"updateCell",3986)
function setDesc(a,b)
if b then
a.label_att_name:setVisible(false)
a.label_att_num:setVisible(false)
a.label_att_per:setVisible(false)
a.label_none:setVisible(true)
a.label_none:setText(lang("translate_3875"))
return
end
a.label_att_name:setVisible(true)
a.label_att_num:setVisible(true)
a.label_att_per:setVisible(true)
a.label_none:setVisible(false)
local c=g.databaseManager.counsellorWashReader:getRowById(a.data.attr_id)
local d=c.des
a.label_att_name:setText(d)
a.label_att_num:setText((c.per==1 and a.data.attr_num/10000*100 or a.data.attr_num)..(c.per==1 and"%"or""))
local e=c["value_"..a.data.attr_quality]
local f=a.data.attr_num*100/e[2]
local h=math.ceil(f)
if h==100 and f~=100 then
h=99
end
a.label_att_per:setText("("..h.."%)")
end
function setQualityColor(a)
local b=a.data.attr_quality
local c=ccc3(SoulStoneConst.COLOR_TAB[b][1],SoulStoneConst.COLOR_TAB[b][2],SoulStoneConst.COLOR_TAB[b][3])
a.label_att_name:setColor(c)
a.label_att_num:setColor(c)
a.label_att_per:setColor(c)
end
_B(_M,"setTipShow",3864,"dispose",1681) end)
_R("game/modules/counsellor/wash/component/washDorectionCell/SoulStoneWashDireCell2",function(...) module(...,_SU"BaseListViewCell",_PS)
data=nil
SoulStoneConst=_RM"heroSoulStone.SoulStoneConst"
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_hunshi_directive_cell2")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a.label_att_name=a._panel:getUIByName("Label_cell2")
a.label_att_num=a._panel:getUIByName("Label_num2")
a.image_xuanzhong=a._panel:getUIByName("Image_xuanzhong2")
a.panelCell1=a._panel:getUIByName("Panel_click2")
local function b(b,c)
if c==TOUCH_EVENT_ENDED then
a:clickFunc()
end
end
a.panelCell1:addTouchEventListener(b)
end
_B(_M,"clickFunc",4539,"setData",4521,"updateCell",7023,"dispose",962) end)
_R("game/modules/counsellor/wash/component/washDorectionCell/SoulStoneWashDireCell3",function(...) module(...,_SU"BaseListViewCell",_PS)
UIEffectUtil=_RU"UIEffectUtil"
data=nil
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_counsellor_hero_xilian_directive_cell3")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a.label_att_name=a._panel:getUIByName("Label_cell3")
a.label_att_num=a._panel:getUIByName("Label_num3")
a.image_xuanzhong=a._panel:getUIByName("Image_xuanzhong3")
a.panelCell1=a._panel:getUIByName("Panel_click3")
local function b(b,c)
if c==TOUCH_EVENT_ENDED then
a:clickFunc()
end
end
a.panelCell1:addTouchEventListener(b)
end
_B(_M,"clickFunc",4684,"setData",4521)
function updateCell(a)
a.image_xuanzhong:setVisible(false)
local b=a.data.dbData.des
a.label_att_name:setText(b)
local c=a.data.dbData["value_"..a.data.quality]
a.label_att_num:setText(c[1].."-"..c[2])
if a.data.dbData.per==1 then
a.label_att_num:setText(c[1]/100 .."% - "..c[2]/100 .."%")
end
end
_B(_M,"dispose",962) end)
