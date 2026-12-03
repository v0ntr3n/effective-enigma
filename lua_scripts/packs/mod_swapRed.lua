local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/swapRed/SwapRedPanel",function(...) module(...,_SU"BasePanel",_PS)
SwapRedProxy=_RM"swapRed.SwapRedProxy"
SwapRedUIAdapter=_RM"swapRed.component.SwapRedUIAdapter"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
TabButtonList=_RU"TabButtonList"
SwapRedConst=_RC"SwapRedConst"
UIEffectUtil=_RU"UIEffectUtil"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
_proxy=nil
_type=nil
_panel_data=nil
_sub_panel_data=nil
function dispose(a)
a._proxy=nil
a._type=nil
a:removeSubPanel()
if a._resourcesUI then
a._resourcesUI:dispose()
end
a._resourcesUI=nil
if a._effect_util then
a._effect_util:dispose()
end
a._effect_util=nil
a._btn_list=nil
a:removeRes()
super.dispose(a)
end
_B(_M,"removeRes",4608,"loadRes",4605,"removeSubPanel",4077)
function ctor(a,b,c)
super.ctor(a)
a._type=c or SwapRedConst.OP_AWAKEARM
a._proxy=SwapRedProxy:ins()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
_B(_M,"dataReady",5146,"initResouceUI",4325)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_replaceRed_main")
a:addWidget(a._panel)
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._panel:addEvent(a:createTabEvent())
a._lb_des=a._panel:getUIByName("Label_des1")
g.util.addLabelStroke(a._lb_des,ccc3(0,0,0))
a._layer=a._panel:getUIByName("Panel_common")
a._img_title=a._panel:getUIByName("Image_title2")
a._panel_cover=a._panel:getUIByName("Panel_touch")
a:setIsPlayEffect()
a._effect_util=ArmSucessEffectUtil:new()
a._effect_util:regPanel(a._panel)
end
function initButtons(a)
a._btn_awake=a._panel:getUIByName("Button_treasure")
a._btn_hero=a._panel:getUIByName("Button_jewellery")
a._btn_godarm=a._panel:getUIByName("Button_godarm")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),
ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={a._btn_awake,a._btn_hero,a._btn_godarm}
local c={}
c[a._btn_awake]=function()a:showSubPanel(SwapRedConst.OP_AWAKEARM)end
c[a._btn_hero]=function()a:showSubPanel(SwapRedConst.OP_HERO)end
c[a._btn_godarm]=function()a:showSubPanel(SwapRedConst.OP_GODARM)end
a.tabButtons:setBtnList(b)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(b[a._type])
a.tabButtons:setAllDefaultSound()
a._btn_list=b
end
function initPanelData(a)
a._panel_data={}
a._panel_data[SwapRedConst.OP_AWAKEARM]={}
a._panel_data[SwapRedConst.OP_HERO]={}
a._panel_data[SwapRedConst.OP_GODARM]={}
local b=SwapRedUIAdapter
a._panel_data[SwapRedConst.OP_AWAKEARM]["class_name"]=b
a._panel_data[SwapRedConst.OP_HERO]["class_name"]=b
a._panel_data[SwapRedConst.OP_GODARM]["class_name"]=b
local c={}
if not a:checkIsOpenByType(SwapRedConst.OP_AWAKEARM)then
c[SwapRedConst.OP_AWAKEARM]=true
end
if not a:checkIsOpenByType(SwapRedConst.OP_HERO)then
c[SwapRedConst.OP_HERO]=true
end
if not a:checkIsOpenByType(SwapRedConst.OP_GODARM)then
c[SwapRedConst.OP_GODARM]=true
end
if c[a._type]then
local d={SwapRedConst.OP_AWAKEARM,SwapRedConst.OP_HERO,SwapRedConst.OP_GODARM}
for e,f in pairs(d)do
if not c[f]then
a._type=f
break
end
end
a.tabButtons:setDefaultSelect(a._btn_list[a._type])
end
a.tabButtons:resetBtnVisible()
if next(c)then
a.tabButtons:setBtnVisible(c)
end
end
function initRichTextTable(a)
a._rich_table={}
local b=ccc3(0xff,0xc8,0x5c)
local c=ccc3(255,255,255)
local d=ccc3(0x2f,0xf1,0x35)
local e=22
local f={}
local g=string.format(lang("translate_903"),lang("item_jewel"))
f[1]={["txt"]=g,["color"]=b,["isStroke"]=true}
f[2]={["txt"]="100%",["color"]=d,["isStroke"]=true}
f[3]={["txt"]=lang("swap_swap_treasure_tip2"),["color"]=b,["isStroke"]=true}
a._rich_table[SwapRedConst.OP_AWAKEARM]=a:getRichTable(f,e)
local h={}
local i=string.format(lang("translate_903"),lang("hero"))
h[1]={["txt"]=i,["color"]=b,["isStroke"]=true}
h[2]={["txt"]="100%",["color"]=d,["isStroke"]=true}
h[3]={["txt"]=lang("swap_swap_treasure_tip2"),["color"]=b,["isStroke"]=true}
a._rich_table[SwapRedConst.OP_HERO]=a:getRichTable(h,e)
local j={}
local k=lang("translate_966")
j[1]={["txt"]=k,["color"]=b,["isStroke"]=true}
j[2]={["txt"]="100%",["color"]=d,["isStroke"]=true}
j[3]={["txt"]=lang("swap_swap_treasure_tip2"),["color"]=b,["isStroke"]=true}
a._rich_table[SwapRedConst.OP_GODARM]=a:getRichTable(j,e)
end
_B(_M,"getRichTable",6992)
function checkIsOpenByType(a,b)
local c=nil
if SwapRedConst.OP_HERO==b then
c=g.openSwitchConst.NODE_97
elseif SwapRedConst.OP_AWAKEARM==b then
c=g.openSwitchConst.NODE_98
elseif SwapRedConst.OP_GODARM==b then
c=g.openSwitchConst.NODE_94
end
if c then
local d=g.mainData.openSwitchData:isAlreadyOpen(c)
return d
end
end
function updateBaseLayer(a)
local b=""
local c=nil
if SwapRedConst.OP_HERO==a._type then
b=lang("hero")
c="public_word_wujiangzhuanhuan"
elseif SwapRedConst.OP_AWAKEARM==a._type then
b=lang("item_jewel")
c="public_word_baowuzhuanhuan"
elseif SwapRedConst.OP_GODARM==a._type then
b=lang("ui_1794")
c="public_word_shenbingzhuanhuan"
end
if c then
c=string.format("%s%s.png",g.resPathConst.PublicWordSource,c)
a._img_title:loadTexture(c)
end
local d=string.format(lang("swap_swap_tips"),b)
a._lb_des:setText("")
if a._lb_rich_des then
a._lb_rich_des:removeFromParentAndCleanup(true)
end
a._lb_rich_des=nil
a._lb_rich_des=g.richTextUtil:createRichTextFromTable(a._rich_table[a._type])
a._lb_rich_des:setPosition(ccp(568,490))
a._panel:addChild(a._lb_rich_des)
end
_B(_M,"showSubPanel",7575)
function updateResourceUI(a)
if not a._resourcesUI then
return
end
local b=nil
if SwapRedConst.OP_HERO==a._type then
b=g.databaseManager.swapRedReader:getSwapHeroCostType()
elseif SwapRedConst.OP_AWAKEARM==a._type then
b=g.databaseManager.swapRedReader:getAwakeCostTypeByType()
elseif SwapRedConst.OP_GODARM==a._type then
b=g.databaseManager.swapRedReader:getGodArmCostTypeByType()
end
if b and b~=g.priceTypeConst.COPPER and b~=g.priceTypeConst.GOLD then
a._resourcesUI:regInfo({b,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
else
a._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
end
end
_B(_M,"playSwapSuccessEffect",2797,"setIsPlayEffect",5007,"playShakeAction",2479,"formationHandler",1728)
function explainHandler(a)
if SwapRedConst.OP_HERO==a._type then
g.moduleManager.open(g.panelNameConst.introductionPanel,20)
elseif SwapRedConst.OP_AWAKEARM==a._type then
g.moduleManager.open(g.panelNameConst.introductionPanel,19)
elseif SwapRedConst.OP_GODARM==a._type then
g.moduleManager.open(g.panelNameConst.introductionPanel,22)
end
end
_B(_M,"closeHandler",1066,"createTabEvent",5215,"createTabSound",4377)
function getName(a)return g.panelNameConst.swapRedPanel end
_B(_M,"backPanel",5161) end)
_R("game/modules/swapRed/SwapRedProxy",function(...) module(...,_SC"BaseProxy",_PS)
SwapRedConst=_RC"SwapRedConst"
ArmConst=_RC"ArmConst"
BagConsts=_RM"bag.BagConst.BagConsts"
_ins=nil
_add_info=nil
_select_id=nil
_can_swap_data=nil
_cur_swap_index=nil
_swap_to_data=nil
_swap_to_cost=nil
_B(_M,"ins",951,"ctor",223,"_moduleRequestMethodName",2,"_moduleRequestArgs",37,"essentialData",1491,"parseData",36)
function clearData(a)
a._can_swap_data=nil
a._add_info=nil
a._select_id=nil
a._cur_swap_index=nil
a._swap_to_cost=nil
a._swap_to_data=nil
end
function setAddInfo(a,b)a._add_info=b end
function getAddInfo(a)return a._add_info end
_B(_M,"setSelctId",565,"getSelctId",71)
function setCurSwapIndex(a,b)a._cur_swap_index=b end
function getCurSwapIndex(a)return a._cur_swap_index end
function sortSwapHero(a,b)
local c=a["info"]
local d=b["info"]
local e=c["record"]["qualification"]
local f=d["record"]["qualification"]
local g=c["record"]["country"]
local h=d["record"]["country"]
if g==h then
if e==f then
local i=c["evolve_level"]
local j=d["evolve_level"]
if i==j then
local k=c["level"]
local l=d["level"]
if k==l then
return c["htid"]<d["htid"]
else
return k>l
end
else
return i>j
end
else
return e>f
end
else
return g<h
end
end
function sortSwapArm(a,b)
local c=a["info"]
local d=b["info"]
local e=c["dbItem"]["quality"]
local f=d["dbItem"]["quality"]
local g=c["dbItem"]["country"]
local h=d["dbItem"]["country"]
if g==h then
if e==f then
local i=c["progress_level"]or 0
local j=d["progress_level"]or 0
local k=c["upgrade_level"]or 0
local l=d["upgrade_level"]or 0
if i==j then
if k==l then
return c["templateId"]<d["templateId"]
else
return k>l
end
else
return i>j
end
else
return e>f
end
else
return g<h
end
end
function getAllCanSwapHero(a)
local b=g.mainData.herosData:getHeroInfoListUnPos()
local c=g.databaseManager.swapRedReader:getAllCanSwapHero()
if not b or not c then
return
end
local d=g.databaseManager.currentConfigReader:getConfig()
local e=d["redHero_swap_limit"]
local f={}
for h,i in pairs(b)do
local j=i["htid"]
local k=i["evolve_level"]or 0
local l=g.databaseManager.heroReader:getRowById(j)
local m=false
if c[j]then
local n=false
if k>=e then
n=true
end
m=n
end
if m then
local o={}
o["tempItemType"]=g.priceTypeConst.HERO
o["info"]=i
table.insert(f,o)
end
end
table.sort(f,a.sortSwapHero)
return f
end
function getAllCanSwapItem(a,b)
if not b then return end
local c=nil
local d=nil
local e=0
if SwapRedConst.OP_AWAKEARM==b then
d=g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_AWAKE)
c=g.databaseManager.swapRedReader:getAllCanSwapAwake()
elseif SwapRedConst.OP_GODARM==b then
d=g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_GOD)
c=g.databaseManager.swapRedReader:getAllCanSwapGodArm()
local f=g.databaseManager.currentConfigReader:getConfig()
e=f["godarm_replace_upgrade_limit"]
end
if d and c then
local h={}
for i,j in pairs(d)do
local k=j["templateId"]
if c[k]then
local l=false
if SwapRedConst.OP_GODARM==b then
local m=j["upgrade_level"]
if m and e<=m then
l=true
end
else
l=true
end
if l then
local n={}
n["tempItemType"]=g.priceTypeConst.ITEM
n["info"]=j
table.insert(h,n)
end
end
end
table.sort(h,a.sortSwapArm)
return h
end
end
function getCanSwapDataByType(a,b)
if not b then
return
end
if a._can_swap_data and a._can_swap_data[b]then
return a._can_swap_data[b]
end
if not a._can_swap_data then
a._can_swap_data={}
end
if SwapRedConst.OP_HERO==b then
a._can_swap_data[b]=a:getAllCanSwapHero(b)
elseif SwapRedConst.OP_AWAKEARM==b then
a._can_swap_data[b]=a:getAllCanSwapItem(b)
elseif SwapRedConst.OP_GODARM==b then
a._can_swap_data[b]=a:getAllCanSwapItem(b)
end
return a._can_swap_data[b]
end
_B(_M,"resetCanSwapDataByType",3626)
function changeToSwapNewData(a,b,c)
if not b or not c then
return
end
if not a._cur_swap_index then
return
end
local d=true
local e=nil
local f={}
local h=g.priceTypeConst.ITEM
if SwapRedConst.OP_HERO==c then
d=false
h=g.priceTypeConst.HERO
e=g.mainData.herosData:getHeroInfo(b)
elseif SwapRedConst.OP_AWAKEARM==c then
f=g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_AWAKE)
elseif SwapRedConst.OP_GODARM==c then
f=g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_GOD)
end
if d then
if not f then
return
end
for i,j in pairs(f)do
if b==j["id"]then
e=j
break
end
end
end
local k=a:getCanSwapDataByType(c)
if k and e then
if k[a._cur_swap_index]then
local l={}
l["tempItemType"]=h
l["info"]=e
k[a._cur_swap_index]=l
end
a:setAddInfo(e)
return true
end
end
function getSwapToDataByType(a,b)
if not b then
return
end
if a._swap_to_data and a._swap_to_data[b]then
local c=nil
if SwapRedConst.OP_HERO==b then
c=a._add_info["hid"]
else
c=a._add_info["templateId"]
end
if not c then return end
if a._swap_to_data[b][c]then
return a._swap_to_data[b][c]
end
end
if not a._swap_to_data then
a._swap_to_data={}
end
if not a._swap_to_data[b]then
a._swap_to_data[b]={}
end
if not a._swap_to_cost then
a._swap_to_cost={}
end
if not a._swap_to_cost[b]then
a._swap_to_cost[b]={}
end
local d=nil
local e=nil
if SwapRedConst.OP_HERO==b then
local f,g,h=a:getSwapToHeroByData(a._add_info)
a._swap_to_data[b][f]=g
d=f
e=h
else
local i,j,k=a:getSwapToItemByData(b,a._add_info)
a._swap_to_data[b][i]=j
d=i
e=k
end
a._swap_to_cost[b][d]=e
return a._swap_to_data[b][d]
end
function getSwapToHeroByData(a,b)
if not b then
return
end
local c=b["hid"]
local d=b["htid"]
local e=b["record"]["qualification"]
local f=b["record"]["country"]
local h=b["record"]["is_hot"]
local i,j=g.databaseManager.swapRedReader:getSwapToHeroByQuali(e,f,h)
if not i then
return
end
i=a:getPillHeroToData(b,i)
if not i then
return
end
local k={}
for l,m in pairs(i)do
if l and l~=d then
local n={}
n["info"]=l
n["tempItemType"]=g.priceTypeConst.HERO
table.insert(k,n)
end
end
local o=function(a,b)
local c=a["info"]
local d=b["info"]
local e=g.mainData.herosData:getHtidNum(c)
local f=g.mainData.herosData:getHtidNum(d)
if e==f then
local h=g.databaseManager.heroReader:getRowById(c)
local i=h["country"]
local j=g.databaseManager.heroReader:getRowById(d)
local k=j["country"]
if i==k then
return c<d
else
return i<k
end
else
return e>f
end
end
table.sort(k,o)
return c,k,j
end
function getPillHeroToData(a,b,c)
if(b:isUpPill())then
local d=b.record["prototype"]
local e=g.databaseManager.heroReader:getRowById(d)
local f=e["qualification"]
local h={}
for i,j in pairs(c)do
local k=g.databaseManager.heroReader:getRowById(i)
local l=k["prototype"]
local m=g.databaseManager.heroReader:getRowById(l)
local n=m["qualification"]
if f==n then
h[i]=true
end
end
return h
end
return c
end
function getSwapToItemByData(a,b,c,d)
if not c or not b then
return
end
local e=c["templateId"]
local f=c["dbItem"]["quality"]
local h=nil
local i=nil
if SwapRedConst.OP_AWAKEARM==b then
local j=c["dbItem"]["item_class"]
local k=c["dbItem"]["country"]
h,i=g.databaseManager.swapRedReader:getSwapToAwakeByQuali(j,k)
elseif SwapRedConst.OP_GODARM==b then
local l=c["dbItem"]["item_class"]
h,i=g.databaseManager.swapRedReader:getSwapToGodArmByQuali(l,0)
end
if not h then
return
end
local m={}
for n,o in pairs(h)do
if n and n~=e then
local p={}
p["info"]=n
p["tempItemType"]=g.priceTypeConst.ITEM
table.insert(m,p)
end
end
local q=function(a,b)
local c=a["info"]
local d=b["info"]
local e=g.mainData.bagData:getNumByTempId(c)
local f=g.mainData.bagData:getNumByTempId(d)
if e==f then
local h=g.itemFactory:getRecord(c)
local i=h["country"]
local j=g.itemFactory:getRecord(d)
local k=j["country"]
if i==k then
return c<d
else
return i<k
end
else
return e>f
end
end
table.sort(m,q)
return e,m,i
end
function getSwapCost(a,b)
if not b then
return
end
local c=nil
if SwapRedConst.OP_HERO==b then
c=a._add_info["hid"]
else
c=a._add_info["templateId"]
end
return a._swap_to_cost[b][c]
end
function getGodArmMaxSwapCost(a)
local b=g.databaseManager.currentConfigReader:getConfig()
local c=b["godarm_cost_limit"]
return c
end
function getGodArmCostTimes(a,b)return 1 end
_B(_M,"getAwakeCostTimes",518,"getHeroCostTimes",518)
function checkCanSwap(a,b)
local c=1
local d=nil
if SwapRedConst.OP_HERO==b then
c=a:getHeroCostTimes(a._add_info,a._select_id)
d=BagConsts.BAG_SOUL
elseif SwapRedConst.OP_AWAKEARM==b then
c=a:getAwakeCostTimes(a._add_info,a._select_id)
d=BagConsts.BAG_AWAKE
elseif SwapRedConst.OP_GODARM==b then
c=a:getGodArmCostTimes(a._add_info,a._select_id)
d=BagConsts.BAG_GOD
end
if d then
local e=g.mainData.bagData:bagIsFullByBagType(d)
if e then
return
end
end
local f=a:getSwapCost(b)
local h=true
for i,j in pairs(f)do
local k=j[1]
local l=j[2]*c
local m=g.spendManager:checkIsEnoughByInfo(k,l,true)
if not m then
return
end
h=h and m
end
return h
end
function sendSwap(a,b)
if not b then
return
end
local c=nil
local d=nil
local e=""
local f=""
if SwapRedConst.OP_HERO==b then
c=g.netConst.CS_SWAPRED_HERO
f=lang("hero")
if a._add_info then
d=a._add_info["hid"]
end
elseif SwapRedConst.OP_AWAKEARM==b then
c=g.netConst.CS_SWAPRED_AWAKE
f=lang("item_jewel")
if a._add_info then
d=a._add_info["id"]
end
elseif SwapRedConst.OP_GODARM==b then
c=g.netConst.CS_SWAPRED_GODARM
f=lang("ui_1794")
if a._add_info then
d=a._add_info["id"]
end
end
if not a._select_id then
g.alertSuspend:showAlert(string.format(lang("swap_select_tip"),f))
return
end
if not a:checkCanSwap(b)then
return
end
if d and c then
g.network:sendMsg(c,
function(c,d)
a:onSwapSucess(c,b,d)
end,
{d,a._select_id})
end
return true
end
function onSwapSucess(a,b,c,d)
local e=b
local f=a:getSwapCost(c)
local h=a._cur_swap_index
local i=a:getCanSwapDataByType(c)
local j={}
local k=1
if SwapRedConst.OP_HERO==c then
g.mainData.herosData:delHeroInfo({a._add_info["hid"]})
k=a:getHeroCostTimes(a._add_info,a._select_id)
j=g.databaseManager.swapRedReader:getAllCanSwapHero()
elseif SwapRedConst.OP_AWAKEARM==c then
k=a:getAwakeCostTimes(a._add_info,a._select_id)
j=g.databaseManager.swapRedReader:getAllCanSwapAwake()
elseif SwapRedConst.OP_GODARM==c then
k=a:getGodArmCostTimes(a._add_info,a._select_id)
j=g.databaseManager.swapRedReader:getAllCanSwapGodArm()
end
local l=false
for m,n in pairs(j)do
if m and a._select_id==m then
l=true
break
end
end
if not l then
table.remove(i,h)
a._add_info=nil
a._cur_swap_index=nil
end
for o,p in pairs(f)do
local q=p[1]
local r=p[2]*k
g.spendManager:spendByInfo(q,r)
end
a._select_id=nil
local s=nil
local t=nil
if _G.type(e)=="number"then
s=e
elseif _G.type(e)=="table"then
t=e
end
local u={}
u["new_item_id"]=s
u["item_table"]=t
sendNotification(g.noteConst.NOTE_SWAP_SUCCESS,u)
end
function getIsUnionData(a,b,c)
if not b or not c then
return
end
local d="gameImage/icon/shop/"
if b==g.priceTypeConst.ITEM then
local e=c["templateId"]
if g.itemFactory:getItemTypeByTid(e)==g.itemConsts.ITEM_TYPE_AWAKE then
d=string.format("%s%s.png",d,"shop_tips4")
return g.mainData.heroFormationData:isNeedAwake(e),d
end
elseif b==g.priceTypeConst.HERO then
local f=c["htid"]
local h=g.mainData.heroFormationData:isHaveHero(f)
if not h then
d=string.format("%s%s.png",d,"shop_tips5")
return g.mainData.heroFormationData:isUnionNeedHero(f),d
else
d=string.format("%s%s.png",d,"shop_tips3")
return h,d
end
end
end
function getShowAttrList(a,b,c,d,e)
if not b or not c or not d then
return
end
local f={}
local h={}
local i={}
local j={}
local k={}
if SwapRedConst.OP_HERO==b then
local l=function(a)
local b=a["level"]
local c=string.format(lang("hero_star_level"),a["star_level"]or 0,a["star_pos"]or 0)
local d=g.mainData.herosData:getHtidNum(a["htid"])
local f=g.databaseManager.heroReader:getInfoById(a["htid"])
local h=f["hero_fragment"]
local i=g.mainData.bagData:getNumByTempId(h)
local j=a["evolve_level"]
local k=string.format("+%s",j)
local l,m=a:getAwakeRankAndLevel()
local n=string.format(lang("translate_1037"),l,m)
if e then
return{k,tostring(b),c,n,tostring(d),tostring(i)}
else
return{tostring(b),c,n,tostring(d),tostring(i)}
end
end
i=l(c)
j=l(d)
local m=string.format("%s%s:",lang("hero_jinjie"),lang("level"))
local n=string.format("%s%s:",lang("hero"),lang("level"))
local o=string.format("%s%s:",lang("hero_star"),lang("level"))
local p=lang("translate_1115")
if e then
k={m,n,o,p}
else
k={n,o,p}
end
elseif SwapRedConst.OP_AWAKEARM==b or SwapRedConst.OP_GODARM==b then
local q=function(a)
local c=a["templateId"]
local d=g.mainData.bagData:getNumByTempId(c)
local f=g.itemFactory:getRecord(c)
local h=f["jewel_fragment"]
local i=g.mainData.bagData:getNumByTempId(h)
local j=""
if SwapRedConst.OP_AWAKEARM==b then
local k=a["progress_level"]
j=string.format("+%s",k)
else
local l=a["upgrade_level"]
j=string.format("+%s",l)
end
if e then
return{j,tostring(d),tostring(i)}
else
return{tostring(d),tostring(i)}
end
end
i=q(c)
j=q(d)
local r=string.format("%s%s:",lang("hero_jinjie"),lang("level"))
if SwapRedConst.OP_GODARM==b then
r=lang("translate_940")
end
if e then
k={r}
else
k={}
end
end
for s,t in ipairs(k)do
local u=i[s]
local v=j[s]
local w={}
w["name"]=t
w["att_before"]=u
w["att_after"]=v
local x={}
x["name"]=t
x["att_before"]=v
x["att_after"]=u
table.insert(f,w)
table.insert(h,x)
end
return f,h
end
function checkHeroIsAwake(a,b)return b:isAwaked()end
function checkHeroIsUpGold(a,b)return b:isUpGold()end
function checkArmIsUpGold(a,b)return b:isUpGold()end end)
_R("game/modules/swapRed/component/SwapNormalUIAdapter",function(...) module(...,seeall"lib.Class",_PS)SwapProxy=_RM"swap.SwapProxy"SwapConst=_RC"SwapConst"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"UIEffectUtil=require"ui.UIEffectUtil"HeroInfo=_RS"hero.HeroInfo"GodAnimalArmatureView=_RM"godAnimal.component.GodAnimalArmatureView"_proxy=nil _type=nil _info_panel_tab=nil _item_name=nil _lst_send_success=nil _is_play_effect=nil _is_update_data=nil _new_item_id=nil _new_id_table=nil _lst_add_info=nil _real_scan_info=nil
_B(_M,"dispose",6326,"removeNoter",3678,"addNoter",4752,"clearPanel",5628,"clearHeroArmature",2032,"clearArmIcon",2032,"ctor",3569,"dataReady",1559,"initLayout",8435,"playNormalEffect",7719)
function setType(a,b)a._type=b a._proxy:setAddInfo(nil)a._proxy:setSelctId(nil)a:updateInfoDes()a:updateLayout()end
_B(_M,"updateLayout",3037,"updateInfoDes",8216)
function updateShowLayer(a)local b=a._names_table[a._type]local c=""local d=a._proxy:getAddInfo()if d then a._btn_add:setVisible(false)a._panel_add_info:setVisible(true)else a._panel_add_info:setVisible(false)a._btn_add:setVisible(true)c=string.format("%s%s",lang"swap_add",b)end a._lb_add:setText(c)local e=""local f=a._proxy:getSelctId()if f then a._btn_select:setVisible(false)a._panel_select_info:setVisible(true)else a._panel_select_info:setVisible(false)a._btn_select:setVisible(true)e=string.format("%s%s",lang"swap_select",b)end if d and f then a._panel_cost:setVisible(true)else a._panel_cost:setVisible(false)end a._lb_select:setText(e)end
_B(_M,"updateAddLayer",2557,"updateSelectLayer",2558)
function updateInfo(a)local b=a._proxy:getAddInfo()if not b then return end local c=""local d=""local e=""local f=""local h=""local i=""local j=""local k=""local l local m=a._proxy:getSelctId()local n=""local o=1 if SwapConst.OP_HERO==a._type then c=string.format("%s",b.level)i="0"d=b.record.qualification h=string.format("%s+%s",b:getName(),b.evolve_level)l=ccc3(g.qualityColourConst.getColourByQualityId(b.record.init_quality))if m then local p=g.databaseManager.heroReader:getRowById(m)n=string.format("%s+%s",p.name,0)o=a._proxy:getHeroCostTimes(b,m)end local q,r=b:getAwakeRankAndLevel()f=string.format(lang"translate_1037",q,r)j=d elseif SwapConst.OP_TREASURE==a._type then c=b.reinforce_level d=b.progress_level h=b.dbItem.name i=b.reinforce_level l=ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality))if m then local s=g.itemFactory:getRecord(m)n=s.name o=a._proxy:getTreasureCostTimes(b)end j=d elseif SwapConst.OP_AWAKEARM==a._type then e=string.format("+%s",b.progress_level)k="+0"h=b.dbItem.name l=ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality))if m then local t=g.itemFactory:getRecord(m)n=t.name o=a._proxy:getAwakeCostTimes(b,m)end elseif SwapConst.OP_GODARM==a._type then e=string.format("+%s",b.upgrade_level)k="+0"h=b.dbItem.name l=ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality))if m then local u=g.itemFactory:getRecord(m)n=u.name o=a._proxy:getGodArmCostTimes(b,m)end elseif SwapConst.OP_GODANIMAL==a._type then c=string.format("%s",b.reinforce_level)i="0"h=string.format("%s+%s",b.dbItem.name,b.progress_level)l=ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality))if m then local v=g.itemFactory:getRecord(m)n=string.format("%s+%s",v.name,0)o=a._proxy:getGodAnimalCostTimes(b,m)end local w=b.star_level d=string.format(lang"translate_980",w)j=lang"translate_1430"elseif SwapConst.OP_BROCHURE==a._type then c=string.format("%s",b.reinforce_level)i="0"h=b.dbItem.name l=ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality))if m then local x=g.itemFactory:getRecord(m)n=string.format("%s",x.name)o=a._proxy:getBrochureCostTimes(b,m)end local y=b.progress_level d=string.format(lang"translate_980",y)j=lang"translate_1430"end a._lb_add_att1:setText(c)a._lb_add_att2:setText(d)a._lb_add_att3:setText(e)a._lb_add_name:setText(h)a._lb_add_name:setColor(l)a._lb_add_att4:setText(f)if m then a._lb_select_att1:setText(i)a._lb_select_att2:setText(j)a._lb_select_att3:setText(k)a._lb_select_name:setText(n)a._lb_select_name:setColor(l)a._lb_select_att4:setText(f)local z=a._proxy:getSwapCost(a._type)if z then local A=z[1][1]local B=z[1][2]*o if SwapConst.OP_TREASURE==a._type then local C=a._proxy:getTreasureMaxSwapCost()B=math.min(B,C)end local D=g.priceIconFactory:getPriceIconPath(A)a._img_cost:loadTexture(D)a._lb_cost:setText(B)end end end
function updateAddHero(a)local b=a._proxy:getAddInfo()if not b then return end local c=g.databaseManager.heroReader:getInfoById(b.htid)local d=b:getLihuiId()if d then a._add_hero=g.spineSpriteManager:getLihuiSprite(d)local e=a._panel_add_icon:getSize()a._add_hero:setPosition(ccp(e.width*.5,0))a._add_hero:setScale(.55)a._panel_add_icon:addChild(a._add_hero)end end
_B(_M,"updateSelectdHero",6879)
function updateAddArmIcon(a)local b=a._proxy:getAddInfo()if not b then return end if a._type==SwapConst.OP_GODANIMAL then a._add_arm_icon=GodAnimalArmatureView:new()if b.dbItem.lh_id then a._add_arm_icon:addLihui(b.dbItem.lh_id)else a._add_arm_icon:addArmature(b.dbItem.motion_id)end a._add_arm_icon:setScale(.6)local c=a._panel_add_icon:getSize()a._add_arm_icon:setPosition(ccp(c.width*.5,0))a._panel_add_icon:addChild(a._add_arm_icon,0)else a._add_arm_icon=BaseItemBigIcon:new()a._add_arm_icon:setItemInfo(b)local d=a._panel_add_icon:getSize()local e=a._add_arm_icon:getSize()local f=.95 local g=20 if SwapConst.OP_TREASURE==a._type then f=.95 g=50 elseif SwapConst.OP_BROCHURE==a._type then f=.8 end local h=ccp(d.width*.5,e.height*.5*f-g)a._add_arm_icon:setScale(f)a._add_arm_icon:setPosition(h)a._panel_add_icon:addChild(a._add_arm_icon)end end
_B(_M,"updateSelectArmIcon",8082)
function getRealScanInfo(a,b,c)if not b or not c then return end local d local e={}local f if SwapConst.OP_HERO==a._type then e=g.mainData.herosData:getHeroInfoList(c)or{}d=function(a,b)return a.evolve_level>b.evolve_level end if#e<1 then local h={hid=b.hid,htid=c,level=0,exp=0,evolve_level=0,va_fail_reward=b.va_fail_reward,upgrade_level=0,hero_star_pos=0,hero_star_level=1,awake_rank=b.awake_rank,awake_level=b.awake_level,is_awakeMax=b.is_awakeMax}f=HeroInfo:new()f:init(h)end elseif SwapConst.OP_AWAKEARM==a._type or SwapConst.OP_GODARM==a._type or SwapConst.OP_GODANIMAL==a._type or SwapConst.OP_BROCHURE==a._type then e=g.mainData.bagData:getItemByTempId(c)or{}d=function(a,b)local c=a.progress_level or 0 local d=b.progress_level or 0 local e=a.upgrade_level or 0 local f=b.upgrade_level or 0 local g=a.star_level or 0 local h=b.star_level or 0 if c==d then if g==h then return e>f else return g>h end else return c>d end end if#e<1 then f={}local i=g.itemFactory:getRecord(c)f.dbItem=i f.progress_level=0 f.upgrade_level=0 f.star_level=0 f.templateId=c end end if e[1]and d then table.sort(e,d)return e[1]elseif f then return f end end
function updateNewAddInfo(a)if a._new_item_id then local b=a._proxy:changeToSwapNewData(a._new_item_id,a._type)if b then a._new_item_id=nil a._is_update_data=true end elseif a._new_id_table then for c,d in pairs(a._new_id_table)do if SwapConst.OP_HERO==a._type then local e=g.mainData.herosData:getHeroInfo(d)if not e then return end elseif SwapConst.OP_AWAKEARM==a._type or SwapConst.OP_GODARM==a._type or SwapConst.OP_GODANIMAL==a._type or SwapConst.OP_BROCHURE==a._type then local f=g.itemConsts.ITEM_TYPE_AWAKE if SwapConst.OP_GODARM==a._type then f=g.itemConsts.ITEM_TYPE_GOD elseif SwapConst.OP_GODANIMAL==a._type then f=g.itemConsts.ITEM_TYPE_GOD_ANIMAL elseif SwapConst.OP_BROCHURE==a._type then f=g.itemConsts.ITEM_TYPE_BROCHURE end local h=false local i=g.mainData.bagData:getBagByItemType(f)for j,k in pairs(i)do if d==k.id then h=true end if h then break end end if not h then return end end end a._proxy:setAddInfo(nil)a._proxy:resetCanSwapDataByType(a._type)a._proxy:setCurSwapIndex(nil)a._is_update_data=true end end
function checkAddInfo(a)local b=a._proxy:getAddInfo()if not b then return end local c=false if SwapConst.OP_TREASURE==a._type or SwapConst.OP_AWAKEARM==a._type or SwapConst.OP_GODARM==a._type or SwapConst.OP_GODANIMAL==a._type or SwapConst.OP_BROCHURE==a._type then local d=b.templateId if SwapConst.OP_TREASURE~=a._type then if SwapConst.OP_GODANIMAL==a._type then if a._proxy:checkGodAnimalInFormation(d)then c=false end elseif SwapConst.OP_BROCHURE==a._type then if a._proxy:checkBrochureInFormation(d)then c=false end else if a._proxy:checkItemInFormation(d)then c=false end end else local e=g.mainData.bagData:getItemByTempId(d)or{}for f,h in pairs(e)do if h.id==b.id then c=true break end end end elseif SwapConst.OP_HERO==a._type then local i=b.htid if a._proxy:checkHeroInFormation(i)or a._proxy:checkHeroInParter(i)then c=false else local j=b.hid local k=g.mainData.herosData:getHeroInfo(j)if k then c=true end end end if not c then a._proxy:setAddInfo(nil)a._proxy:setSelctId(nil)a:updateLayout()end end
_B(_M,"bagUpdate",5310,"heroUpdate",5309)
function onSwapSuccess(a,b)a._lst_send_success=true local c=b.data a._new_item_id=c.new_item_id a._new_id_table=c.item_table a:updateNewAddInfo()if a._is_update_data then a._is_play_effect=true a:playSwapSuccessEffect()end end
_B(_M,"playSwapSuccessEffect",7824,"playTreasureSussEffect",4339,"playSelectEffect",7449,"playAddEffect",6888,"playFlyEffect",7844)
function addHandler(a)if a._is_play_effect then return end local b=a._proxy:getCanSwapDataByType(a._type)if b and#b>0 then local c={}c.type=a._type c.use=SwapConst.USE_ADD c.call_back=function()a:updateLayout()end g.moduleManager.open(g.panelNameConst.swapSelectPanel,c)else local d=g.databaseManager.currentConfigReader:getConfig()local e=""if SwapConst.OP_HERO==a._type then local f=g.databaseManager.currentConfigReader:getConfig()local h=f.hero_replace_condition e=string.format(lang"swap_cannot_swap_hero_tip",h)elseif SwapConst.OP_TREASURE==a._type then e=lang"swap_cannot_swap_treasure_tip"elseif SwapConst.OP_AWAKEARM==a._type then local i=d.treasure_replace_condition e=string.format(lang"swap_cannot_swap_awake_tip",i)elseif SwapConst.OP_GODARM==a._type then e=lang"translate_943"elseif SwapConst.OP_GODANIMAL==a._type then local j=d.godAnimal_replace_condition e=string.format(lang"translate_1308",j)elseif SwapConst.OP_BROCHURE==a._type then local k=d.brochure_replace_condition e=string.format(lang"translate_1431",k)end g.alertSuspend:showAlert(e)end end
function selectHandler(a)if a._is_play_effect then return end local b=a._proxy:getAddInfo()if not b then g.alertSuspend:showAlert(string.format("%s%s",lang"swap_first_add_swap_data",a._item_name))return end local c={}c.type=a._type c.use=SwapConst.USE_SELECT c.call_back=function()a:updateLayout()end g.moduleManager.open(g.panelNameConst.swapSelectPanel,c)end
function swapHandler(a)if a._is_play_effect then return end if a._lst_send_success then local b=a._proxy:sendSwap(a._type)if b then local c=a._proxy:getAddInfo()local d=a._proxy:getSelctId()a._lst_add_info=c a._real_scan_info=a:getRealScanInfo(c,d)a._is_update_data=nil a._lst_send_success=nil end end end
function scanHandler(a)local b=a._proxy:getAddInfo()local c=a._proxy:getSelctId()if not b or not c then local d=a._names_table[a._type]g.alertSuspend:showAlert(string.format(lang"swap_select_tip",d))return end local e=a:getRealScanInfo(b,c)if e then local f={}f.type=a._type f.info_left=b f.info_right=e g.moduleManager.open(g.panelNameConst.swapPreviewPanel,f)end end
_B(_M,"createEventTable",6619,"createTabSound",5803) end)
_R("game/modules/swapRed/component/SwapRedHeroOkPanel",function(...) module(...,_SM"swap.component.SwapHeroOkPanel",_PS)
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
SwapRedConst=_RC"SwapRedConst"
SwapRedProxy=_RM"swapRed.SwapRedProxy"
_B(_M,"dispose",224)
function parseArgs(a,b)
a._left_info=b["info_left"]
a._right_info=b["info_right"]
a._type=b["type"]
a._call_back=b["call_back"]
a._proxy=SwapRedProxy:ins()
a.haveGift=nil
a.heroInfo=a._right_info
end
function updateValue(a)
a.panel_gift:setVisible(false)
local b=0
local c=""
local d=""
local e=""
local f=nil
local h=nil
local i=0
local j=50
local k=50
local l=1
local m=0
if SwapRedConst.OP_HERO==a._type then
local n=a._right_info:getName()
c=string.format("%s+%d",n,a._right_info["evolve_level"])
d=string.format("%s+%d",n,a._left_info["evolve_level"])
f=ccc3(g.qualityColourConst.getColourByQualityId(a._right_info.record.init_quality))
h=f
i=-50
j=0
l=3
m=3
elseif SwapRedConst.OP_AWAKEARM==a._type or SwapRedConst.OP_GODARM==a._type then
local o=a._right_info["templateId"]
local p=g.itemFactory:getRecord(o)
local q=p["name"]
f=ccc3(g.qualityColourConst.getColourByQualityId(p.quality))
h=f
if SwapRedConst.OP_GODARM==a._type then
c=string.format("%s+%s",q,a._right_info["upgrade_level"])
d=string.format("%s+%s",q,a._left_info["upgrade_level"])
else
c=string.format("%s+%s",q,a._right_info["progress_level"])
d=string.format("%s+%s",q,a._left_info["progress_level"])
end
m=2
end
local r="public_word_zhuanhuan"
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,r))
a.labelName1:setColor(f)
a.labelName2:setColor(h)
a.label_unlock:setText(" ")
a.label_des:setText(" ")
a.labelName1:setText(c)
a.labelName2:setText(d)
local s=a[string.format("label_attrName%s",1)]
local t=a[string.format("label_attrBefore%s",1)]
local u=a[string.format("label_attrAfter%s",1)]
local v=ccp(s:getPosition())
local w=ccp(t:getPosition())
local x=ccp(u:getPosition())
local y,z=a._proxy:getShowAttrList(a._type,a._left_info,a._right_info,false)
z=z or{}
for A=1,5 do
local B=a[string.format("label_attrName%s",A)]
local C=a[string.format("label_attrBefore%s",A)]
local D=a[string.format("label_attrAfter%s",A)]
local E=a[string.format("label_num%s",A)]
local F=a[string.format("image_point%s",A)]
local G=a[string.format("image_add%s",A)]
local H=z[A]
if(H)then
B:setText(H["name"])
if A>l then
C:setText(H["att_after"])
D:setText(H["att_before"])
else
C:setText(H["att_before"])
D:setText(H["att_after"])
end
E:setText("")
B:setPositionX(v.x+i)
C:setPositionX(w.x+j)
D:setPositionX(x.x+k)
else
B:setVisible(false)
C:setVisible(false)
D:setVisible(false)
E:setVisible(false)
F:setVisible(false)
end
G:setVisible(false)
end
end
function getName(a)return g.panelNameConst.swapRedHeroOkPanel end end)
_R("game/modules/swapRed/component/SwapRedItemOkPanel",function()return function(...) module(...,_SM"swapRed.component.SwapRedHeroOkPanel",_PS)
local BaseUpgradeOkPanel=_RM"uiModule.BaseUpgradeOkPanel"
SwapRedProxy=_RM"swapRed.SwapRedProxy"
_creatArmture=BaseUpgradeOkPanel._creatArmture
_B(_M,"dispose",224)
function parseArgs(a,b)
a._left_info=b["info_left"]
a._right_info=b["info_right"]
a._type=b["type"]
a._call_back=b["call_back"]
a._proxy=SwapRedProxy:ins()
end
function addArmature(a)BaseUpgradeOkPanel.runSwapSecondArmature(a,ccp(160,120))end
function addArmatureFirst(a)
BaseUpgradeOkPanel.runDelayedFirstArmature(a,a:_creatArmture(),ccp(160,120),1.15)
end
function _creatImage(a)
return BaseUpgradeOkPanel.createSwapTemplateBigIcon(a.BaseItemBigIcon,a._right_info["templateId"])
end
function getName(a)return g.panelNameConst.swapRedItemOkPanel end end end,true)
_R("game/modules/swapRed/component/SwapRedPreviewPanel",function(...) module(...,_SM"swap.component.SwapPreviewPanel",_PS)
SwapRedProxy=_RM"swapRed.SwapRedProxy"
SwapRedConst=_RC"SwapRedConst"
_B(_M,"dispose",224,"dataReady",1544)
function updateIconLayer(a)
if SwapRedConst.OP_HERO==a._type then
local b=0.5
local c=a._left_info["htid"]
local d=g.databaseManager.heroReader:getInfoById(c)
local e=a:createHeroSprite(c,b)
if e then
a._left_sprite=e
a._panel_hero1:addChild(a._left_sprite)
end
local f=a._right_info["htid"]
local h=a:createHeroSprite(f,b)
if h then
a._right_sprite=h
a._panel_hero2:addChild(a._right_sprite)
end
elseif SwapRedConst.OP_AWAKEARM==a._type then
local i=a._left_info["templateId"]
local j=a:createBigItemIcon(i)
if j then
a._left_sprite=j
local k=a._left_sprite:getSize()
a._panel_item1:addChild(a._left_sprite)
end
local l=a._right_info["templateId"]
local m=a:createBigItemIcon(l)
if m then
a._right_sprite=m
local n=a._right_sprite:getSize()
a._panel_item2:addChild(a._right_sprite)
end
end
end
function updateAttrLayer(a)
local b=""
local c=nil
local d=""
local e=nil
local f=0
local h=0
if SwapRedConst.OP_HERO==a._type then
local i=function(a)
local b=a:getName()
local c=ccc3(g.qualityColourConst.getColourByQualityId(a.record.init_quality))
local d=a["evolve_level"]
return string.format("%s+%s",b,d),c,d
end
b,c,f=i(a._left_info)
d,e,h=i(a._right_info)
elseif SwapRedConst.OP_AWAKEARM==a._type then
local j=function(a)
local b=a["templateId"]
local c=g.itemFactory:getRecord(b)
local d=a["progress_level"]
local e=c["name"]
local f=ccc3(g.qualityColourConst.getColourByQualityId(c.quality))
return string.format("%s+%s",e,d),f,d
end
b,c,f=j(a._left_info)
d,e,h=j(a._right_info)
end
a._lb_name_left:setText(b)
a._lb_name_left:setColor(c)
a._lb_name_right:setText(d)
a._lb_name_right:setColor(e)
local k=a._panel:getUIByName("Label_jinjieLevelBefore1")
local l=a._panel:getUIByName("Label_jinjieLevelAfter1")
k:setText(f)
l:setText(h)
local m=a._panel:getUIByName("Label_jinjieLevelBefore2")
local n=a._panel:getUIByName("Label_jinjieLevelAfter2")
m:setText(h)
n:setText(f)
local o,p=a._proxy:getShowAttrList(a._type,a._left_info,a._right_info)
if not o or not p then
return
end
local q=4
for r=1,q do
local s=o[r]
local t=true
if not s then
t=false
s={}
end
local u=a._panel:getUIByName("Label_intro"..r)
local v=a._panel:getUIByName("Image_pointSmall"..r)
local w=a._panel:getUIByName("Label_LevelBefore"..r)
local x=a._panel:getUIByName("Label_levelAfter"..r)
v:setVisible(t)
u:setText(s["name"]or"")
w:setText(s["att_before"]or"")
x:setText(s["att_after"]or"")
local y=p[r]
local z=a._panel:getUIByName("Label_word"..r)
local A=a._panel:getUIByName("Image_smallPoint"..r)
local B=a._panel:getUIByName("Label_beforeLevel"..r)
local C=a._panel:getUIByName("Label_afterLevel"..r)
local D=true
if not y then
D=false
y={}
end
A:setVisible(D)
z:setText(y["name"]or"")
B:setText(y["att_before"]or"")
C:setText(y["att_after"]or"")
end
end
function getName(a)return g.panelNameConst.swapRedPreviewPanel end end)
_R("game/modules/swapRed/component/SwapRedSelectAddCell",function(...) module(...,_SM"swapRed.component.SwapSelectAddCell",_PS)
SwapRedProxy=_RM"swapRed.SwapRedProxy"
_B(_M,"dispose",224)
function ctor(a,b)a._proxy=SwapRedProxy:ins()a:initLayout()end
function selected(a,b,c)
if c==TOUCH_EVENT_ENDED then
local d=a._data["info"]
if g.priceTypeConst.HERO==a._icon_type then
if a._proxy:checkHeroIsAwake(d)then
local e=false
local f,h=d:getAwakeRankAndLevel()
local i,j=g.databaseManager.currentConfigReader:getSwapRedHeroAwakeLimit()
if f>i then
e=true
elseif f==i and h>=j then
e=true
end
if not e then
g.alertSuspend:showAlert(string.format(lang("translate_1121"),i))
return
end
end
if d:isUpDarkGold()then
local k=false
local l,m=d:getDarkGoldRankAndLevel()
local n=g.mainData.userdata.currentConfig["darkGoldHero_swap"]
local o=n[1]
local p=n[2]
if l>o then
k=true
elseif l==o and m>=p then
k=true
end
if not k then
g.alertSuspend:showAlert(string.format(lang("translate_2497"),o))
return
end
end
if d:isUpPurpleGold()then
local q=false
local r,s=d:getPurpleGoldRankAndLevel()
local t=g.mainData.userdata.currentConfig["purpleGoldHero_swap"]
local u=t[1]
local v=t[2]
if r>u then
q=true
elseif r==u and s>=v then
q=true
end
if not q then
g.alertSuspend:showAlert(string.format(lang("translate_2695"),u))
return
end
end
if a._proxy:checkHeroIsUpGold(d)then
local w=false
local x,y=d:getGoldRankAndLevel()
local z=g.mainData.userdata.currentConfig["goldHero_swap"]
local A=z[1]
local B=z[2]
if x>A then
w=true
elseif x==A and y>=B then
w=true
end
if not w then
g.alertSuspend:showAlert(string.format(lang("translate_1738"),A))
return
end
end
elseif g.priceTypeConst.ITEM==a._icon_type then
local C=d["type"]
if C and g.itemConsts.ITEM_TYPE_AWAKE==C then
end
end
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
local D=nil
if not a._isSelect then
D=true
end
a:updateSelect(D)
local E={}
E["select"]=a._isSelect
E["info"]=a._data["info"]
E["index"]=a._index
sendNotification(g.noteConst.NOTE_SWAP_SELECT,E)
end
end end)
_R("game/modules/swapRed/component/SwapRedSelectPanel",function(...) module(...,_SM"swapRed.component.SwapSelectPanel",_PS)
SwapRedProxy=_RM"swapRed.SwapRedProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SwapRedSelectAddCell=_RM"swapRed.component.SwapRedSelectAddCell"
SwapRedSelectToCell=_RM"swapRed.component.SwapRedSelectToCell"
SwapRedConst=_RC"SwapRedConst"
_B(_M,"dispose",224)
function dataReady(a)
a._proxy=SwapRedProxy:ins()
a._lst_add_info=a._proxy:getAddInfo()
a:initLayout()
a:addNoter()
a:refreshItems()
a:setOutSideClose(true)
end
function refreshItems(a)
local b={}
if SwapRedConst.USE_ADD==a._use_type then
b=a._proxy:getCanSwapDataByType(a._type)
elseif SwapRedConst.USE_SELECT==a._use_type then
b=a._proxy:getSwapToDataByType(a._type)
end
a._lb_tips:setVisible(#b<=0)
a._list_adapter:resetData(b)
end
function cellCreater(a,b,c)
local d="item"
local e=a._list_adapter:getCellByCellTypeFromPool(d)
if e then
return e
end
local f=nil
if SwapRedConst.USE_ADD==a._use_type then
f=SwapRedSelectAddCell:new()
elseif SwapRedConst.USE_SELECT==a._use_type then
f=SwapRedSelectToCell:new()
end
f:setCellType(d)
return f
end
function updateSelect(a,b)
local c=b["data"]
if c then
local d=c["select"]
local e=c["info"]
local f=c["index"]
local g=nil
if d then
g=e
end
if SwapRedConst.USE_ADD==a._use_type then
a._proxy:setAddInfo(g)
if not g then
a._proxy:setSelctId(nil)
a._cur_select_index=nil
else
a._cur_select_index=f
end
a._proxy:setCurSwapIndex(a._cur_select_index)
elseif SwapRedConst.USE_SELECT==a._use_type then
a._proxy:setSelctId(g)
end
if a._lst_select_index and a._lst_select_index~=f then
local h=a._list_adapter:getCellByIndex(a._lst_select_index)
if h then
h:updateSelect(false)
end
end
a._lst_select_index=f
end
end
function closeHandler(a)
local b=a._proxy:getAddInfo()
if b and a._lst_add_info then
local c=nil
if SwapRedConst.OP_HERO==a._type or SwapRedConst.OP_ACROSS_HERO==a._type then
if b["hid"]~=a._lst_add_info["hid"]then
c=true
end
else
if b["id"]~=a._lst_add_info["id"]then
c=true
end
end
if c then
a._proxy:setSelctId(nil)
end
end
if a._call_back then
a._call_back()
end
a:close()
end
function getName(a)return g.panelNameConst.swapRedSelectPanel end end)
_R("game/modules/swapRed/component/SwapRedSelectToCell",function(...) module(...,_SM"swapRed.component.SwapRedSelectAddCell",_PS)
_B(_M,"dispose",224,"ctor",944)
function updateCell(a)
a:udpateIcon()
local b=a._data["tempItemType"]
a._icon_type=b
local c=a._data["info"]
local d=a._proxy:getAddInfo()
a:updateAttrByInfo(d)
local e=a._proxy:getSelctId()
if e and c==e then
a._isSelect=true
else
a._isSelect=false
end
if a._isSelect then
local f={}
f["select"]=a._isSelect
f["info"]=a._data["info"]
f["index"]=a._index
sendNotification(g.noteConst.NOTE_SWAP_SELECT,f)
end
a._img_select:setVisible(a._isSelect)
local h={}
local i=""
local j=nil
if g.priceTypeConst.HERO==b then
h["htid"]=c
local k=g.databaseManager.heroReader:getRowById(c)
i=k["name"]
j=ccc3(g.qualityColourConst.getColourByQualityId(k.init_quality))
elseif g.priceTypeConst.ITEM==b then
h["templateId"]=c
local l=g.itemFactory:getRecord(c)
i=l["name"]
j=ccc3(g.qualityColourConst.getColourByQualityId(l.quality))
end
a._lb_name:setText(i)
a._lb_name:setColor(j)
local m,n=a._proxy:getIsUnionData(b,h)
a._img_jiban:setVisible(m)
if m then
a._img_jiban:loadTexture(n)
end
end
_B(_M,"addItemIcon",6574,"addHeroIcon",6477)
function selected(a,b,c)
if c==TOUCH_EVENT_ENDED then
local d=a._proxy:getAddInfo()
if g.priceTypeConst.HERO==a._icon_type then
if a._proxy:checkHeroIsAwake(d)then
local e=a._data["info"]
local f=g.databaseManager.heroReader:getRowById(e)
local h=f["hero_awake_open"]or 0
if h~=1 then
g.alertSuspend:showAlert(string.format(lang("translate_1122"),d:getName()))
return
end
end
if a._proxy:checkHeroIsUpGold(d)then
local i=a._data["info"]
local j=g.databaseManager.heroReader:getRowById(i)
local k=j["hero_gold_open"]or 0
if k~=1 then
g.alertSuspend:showAlert(string.format(lang("translate_1739"),d:getName()))
return
end
end
elseif g.priceTypeConst.ITEM==a._icon_type then
local l=g.itemFactory:getItemTypeByTid(a._data["info"])
if l and g.itemConsts.ITEM_TYPE_AWAKE==l then
if a._proxy:checkArmIsUpGold(d)then
local m=g.itemFactory:getRecord(a._data["info"])
local n=m["gold_open"]or 0
if n~=1 then
g.alertSuspend:showAlert(string.format(lang("translate_1782"),d["dbItem"]["name"]))
return
end
end
end
end
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
local o=nil
if not a._isSelect then
o=true
end
a:updateSelect(o)
local p={}
p["select"]=a._isSelect
p["info"]=a._data["info"]
p["index"]=a._index
sendNotification(g.noteConst.NOTE_SWAP_SELECT,p)
end
end end)
_R("game/modules/swapRed/component/SwapRedUIAdapter",function(...) module(...,_SM"swapRed.component.SwapNormalUIAdapter",_PS)
SwapRedProxy=_RM"swapRed.SwapRedProxy"
SwapRedConst=_RC"SwapRedConst"
_B(_M,"dispose",224,"dataReady",1544)
function updateInfoDes(a)
local b=""
local c=""
local d=""
local e=""
local f=""
local h=ccp(g.config.design_w*0.5,38)
local i=false
if SwapRedConst.OP_HERO==a._type then
b=string.format("%s",lang("level"))
c=string.format("%s",lang("talent"))
f=lang("hero")
e=lang("ui_1889")
elseif SwapRedConst.OP_AWAKEARM==a._type then
d=string.format("%s",lang("hero_jinjie"))
f=lang("item_jewel")
elseif SwapRedConst.OP_GODARM==a._type then
d=lang("ui_1763")
f=lang("ui_1794")
end
a._btn_swap:setPosition(h)
a._btn_swap:setTitleText(lang("ui_1698"))
a._panel_awake:setVisible(i)
a._img_point:setVisible(not i)
a._item_name=f
a._lb_add_att1_name:setText(b)
a._lb_add_att2_name:setText(c)
a._lb_add_att3_name:setText(d)
a._lb_add_att4_name:setText(e)
a._lb_select_att1_name:setText(b)
a._lb_select_att2_name:setText(c)
a._lb_select_att3_name:setText(d)
a._lb_select_att4_name:setText(e)
end
function updateShowLayer(a)
local b=""
if SwapRedConst.OP_HERO==a._type then
b=lang("hero")
elseif SwapRedConst.OP_AWAKEARM==a._type then
b=lang("item_jewel")
elseif SwapRedConst.OP_GODARM==a._type then
b=lang("ui_1794")
end
local c=""
local d=a._proxy:getAddInfo()
if d then
a._btn_add:setVisible(false)
a._panel_add_info:setVisible(true)
else
a._panel_add_info:setVisible(false)
a._btn_add:setVisible(true)
c=string.format("%s%s",lang("swap_add"),b)
end
a._lb_add:setText(c)
local e=""
local f=a._proxy:getSelctId()
if f then
a._btn_select:setVisible(false)
a._panel_select_info:setVisible(true)
else
a._panel_select_info:setVisible(false)
a._btn_select:setVisible(true)
e=string.format("%s%s",lang("swap_select"),b)
end
if d and f then
a._panel_cost:setVisible(true)
else
a._panel_cost:setVisible(false)
end
a._lb_select:setText(e)
end
function updateAddLayer(a)
if SwapRedConst.OP_HERO==a._type then
a:updateAddHero()
else
a:updateAddArmIcon()
end
end
function updateSelectLayer(a)
if SwapRedConst.OP_HERO==a._type or SwapRedConst.OP_ACROSS_HERO==a._type then
a:updateSelectdHero()
else
a:updateSelectArmIcon()
end
end
function updateInfo(a)
local b=a._proxy:getAddInfo()
if not b then
return
end
local c=""
local d=""
local e=""
local f=""
local h=""
local i=""
local j=""
local k=""
local l=nil
local m=a._proxy:getSelctId()
local n=""
local o=1
if SwapRedConst.OP_HERO==a._type then
c=string.format("%s",b.level)
i="0"
d=b.record["qualification"]
h=string.format("%s+%s",b:getName(),b["evolve_level"])
l=ccc3(g.qualityColourConst.getColourByQualityId(b.record.init_quality))
if m then
local p=g.databaseManager.heroReader:getRowById(m)
n=string.format("%s+%s",p["name"],0)
o=a._proxy:getHeroCostTimes(b,m)
end
local q,r=b:getAwakeRankAndLevel()
f=string.format(lang("translate_1037"),q,r)
k=lang("ui_2113")
elseif SwapRedConst.OP_AWAKEARM==a._type or SwapRedConst.OP_GODARM==a._type then
e=string.format("+%s",b["progress_level"])
if SwapRedConst.OP_GODARM==a._type then
e=string.format("+%s",b["upgrade_level"])
end
j="+0"
h=b["dbItem"]["name"]
l=ccc3(g.qualityColourConst.getColourByQualityId(b["dbItem"]["quality"]))
if m then
local s=g.itemFactory:getRecord(m)
n=s["name"]
if SwapRedConst.OP_AWAKEARM==a._type then
o=a._proxy:getAwakeCostTimes(b,m)
else
o=a._proxy:getGodArmCostTimes(b,m)
end
end
end
a._lb_add_att1:setText(c)
a._lb_add_att2:setText(d)
a._lb_add_att3:setText(e)
a._lb_add_att4:setText(f)
a._lb_add_name:setText(h)
a._lb_add_name:setColor(l)
if m then
a._lb_select_att1:setText(i)
a._lb_select_att2:setText(d)
a._lb_select_att3:setText(j)
a._lb_select_att4:setText(k)
a._lb_select_name:setText(n)
a._lb_select_name:setColor(l)
local t=a._proxy:getSwapCost(a._type)
if t then
local u=t[1][1]
local v=t[1][2]*o
local w=g.priceIconFactory:getPriceIconPath(u)
a._img_cost:loadTexture(w)
a._lb_cost:setText(v)
end
end
end
function updateAddArmIcon(a)
local b=a._proxy:getAddInfo()
if not b then
return
end
a._add_arm_icon=BaseItemBigIcon:new()
a._add_arm_icon:setItemInfo(b)
local c=a._panel_add_icon:getSize()
local d=a._add_arm_icon:getSize()
local e=0.95
local f=ccp(c.width*0.5,d.height*0.5*e+20)
if SwapRedConst.OP_GODARM then
f.y=d.height*0.5*e-20
end
a._add_arm_icon:setScale(e)
a._add_arm_icon:setPosition(f)
a._panel_add_icon:addChild(a._add_arm_icon)
end
function updateSelectArmIcon(a)
local b=a._proxy:getSelctId()
if not b then
return
end
a._select_arm_icon=BaseItemBigIcon:new()
a._select_arm_icon:setTemplateId(b)
local c=a._panel_select_icon:getSize()
local d=a._select_arm_icon:getSize()
local e=0.95
local f=ccp(c.width*0.5,d.height*0.5*e+20)
if SwapRedConst.OP_GODARM then
f.y=d.height*0.5*e-20
end
a._select_arm_icon:setScale(e)
a._select_arm_icon:setPosition(f)
a._panel_select_icon:addChild(a._select_arm_icon)
end
function getRealScanInfo(a,b,c)
if not b or not c then
return
end
local d=nil
local e={}
local f=nil
if SwapRedConst.OP_HERO==a._type then
local h={
["hid"]=b["hid"],["htid"]=c,["level"]=0,["exp"]=0,
["evolve_level"]=0,["va_fail_reward"]=b["va_fail_reward"],["upgrade_level"]=0,
["hero_star_pos"]=0,["hero_star_level"]=1,["awake_rank"]=b["awake_rank"],["awake_level"]=
b["awake_level"],["is_awakeMax"]=b["is_awakeMax"],["gold_rank"]=b["gold_rank"],
["gold_level"]=b["gold_level"],["is_awakeChange"]=b["is_awakeChange"]}
f=HeroInfo:new()
f:init(h)
elseif SwapRedConst.OP_AWAKEARM==a._type or SwapRedConst.OP_GODARM==a._type then
f={}
local i=g.itemFactory:getRecord(c)
f.dbItem=i
f.progress_level=0
f.upgrade_level=0
f.templateId=c
end
if f then
return f
end
end
function updateNewAddInfo(a)
if a._new_item_id then
local b=a._proxy:changeToSwapNewData(a._new_item_id,a._type)
if b then
a._new_item_id=nil
a._is_update_data=true
end
end
end
function checkAddInfo(a)
local b=a._proxy:getAddInfo()
if not b then
return
end
local c=false
if SwapRedConst.OP_AWAKEARM==a._type or SwapRedConst.OP_GODARM==a._type then
local d=b["templateId"]
local e=g.mainData.bagData:getItemByTempId(d)or{}
for f,h in pairs(e)do
if h["id"]==b["id"]then
c=true
break
end
end
elseif SwapRedConst.OP_HERO==a._type then
if b["formationPos"]or b["partnerPos"]or b["buddyPos"]then
c=false
else
local i=b["hid"]
local j=g.mainData.herosData:getHeroInfo(i)
if j then
c=true
end
end
end
if not c then
a._proxy:setAddInfo(nil)
a._proxy:setSelctId(nil)
a:updateLayout()
end
end
function bagUpdate(a)
if SwapRedConst.OP_HERO~=a._type then
a:updateNewAddInfo()
if not a._is_play_effect and a._lst_send_success and a._is_update_data then
a:playSwapSuccessEffect()
else
a:checkAddInfo()
a._proxy:resetCanSwapDataByType(a._type)
end
end
end
function heroUpdate(a)
if SwapRedConst.OP_HERO==a._type then
a:updateNewAddInfo()
if not a._is_play_effect and a._lst_send_success and a._is_update_data then
a:playSwapSuccessEffect()
else
a:checkAddInfo()
a._proxy:resetCanSwapDataByType(a._type)
end
end
end
function playSwapSuccessEffect(a)
local b=function()
a:updateLayout()
a.SwapMainPanel:setIsPlayEffect()
a._lst_add_info=nil
a._real_scan_info=nil
a._new_item_id=nil
a._new_id_table=nil
a._is_update_data=nil
a._is_play_effect=nil
end
local c=nil
if SwapRedConst.OP_HERO==a._type then
c=g.panelNameConst.swapRedHeroOkPanel
elseif SwapRedConst.OP_AWAKEARM==a._type or SwapRedConst.OP_GODARM==a._type then
c=g.panelNameConst.swapRedItemOkPanel
end
if a._lst_add_info and a._real_scan_info and c then
local d={}
d["type"]=a._type
d["info_left"]=a._lst_add_info
d["info_right"]=a._real_scan_info
d["call_back"]=b
g.moduleManager.open(c,d)
end
end
function addHandler(a)
if a._is_play_effect then
return
end
local b=a._proxy:getCanSwapDataByType(a._type)
if b and#b>0 then
local c={}
c["type"]=a._type
c["use"]=SwapRedConst.USE_ADD
c["call_back"]=function()
a:updateLayout()
end
g.moduleManager.open(g.panelNameConst.swapRedSelectPanel,c)
else
local d=g.databaseManager.currentConfigReader:getConfig()
local e=""
local f=""
if SwapRedConst.OP_HERO==a._type then
local h=d["redHero_swap_limit"]
local i=g.databaseManager.currentConfigReader:getSwapRedHeroAwakeLimit()
f=string.format(lang("translate_1633"),h,
i,lang("hero"))
elseif SwapRedConst.OP_AWAKEARM==a._type then
f=string.format(lang("translate_902"),lang("item_jewel"))
elseif SwapRedConst.OP_GODARM==a._type then
local j=d["godarm_replace_upgrade_limit"]
f=string.format(lang("translate_964"),j)
end
g.alertSuspend:showAlert(f)
end
end
function selectHandler(a)
if a._is_play_effect then
return
end
local b=a._proxy:getAddInfo()
if not b then
g.alertSuspend:showAlert(string.format("%s%s",lang(lang("translate_965")),a._item_name))
return
end
local c={}
c["type"]=a._type
c["use"]=SwapRedConst.USE_SELECT
c["call_back"]=function()
a:updateLayout()
end
g.moduleManager.open(g.panelNameConst.swapRedSelectPanel,c)
end
function scanHandler(a)
local b=a._proxy:getAddInfo()
local c=a._proxy:getSelctId()
if not b or not c then
local d=""
if SwapRedConst.OP_HERO==a._type then
d=lang("hero")
elseif SwapRedConst.OP_AWAKEARM==a._type then
d=lang("item_jewel")
elseif SwapRedConst.OP_GODARM==a._type then
d=lang("ui_1794")
end
g.alertSuspend:showAlert(string.format(lang("swap_select_tip"),d))
return
end
local e=a:getRealScanInfo(b,c)
if e then
local f={}
f["type"]=a._type
f["info_left"]=b
f["info_right"]=e
g.moduleManager.open(g.panelNameConst.swapRedPreviewPanel,f)
end
end
function onSwapSuccess(a,b)
a._lst_send_success=true
local c=b["data"]
a._new_item_id=c["new_item_id"]
a._new_id_table=c["item_table"]
if a._is_update_data then
a._is_play_effect=true
a:playSwapSuccessEffect()
end
end end)
_R("game/modules/swapRed/component/SwapSelectAddCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SwapProxy=_RM"swap.SwapProxy"
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
_item=nil
_callback=nil
_proxy=nil
_img_jiban=nil
_B(_M,"dispose",5919,"ctor",2987,"regCallback",550,"initLayout",8123,"clearData",2895)
function selected(a,b,c)
if c==TOUCH_EVENT_ENDED then
local d=a._data["info"]
if g.priceTypeConst.HERO==a._icon_type then
local e=d["htid"]
local f=d:getName()
local h=a._proxy:checkHeroInFormation(e)
if h then
g.alertSuspend:showAlert(string.format(lang("swap_select_formation_hero_tip"),f))
return
end
local i=a._proxy:checkHeroInParter(e)
if i then
g.alertSuspend:showAlert(string.format(lang("swap_select_partner_hero_tip"),f))
return
end
local j=a._proxy:checkHeroInBuddy(e)
if j then
g.alertSuspend:showAlert(string.format(lang("translate_1028"),f))
return
end
elseif g.priceTypeConst.ITEM==a._icon_type then
local k=d["templateId"]
local l=g.itemFactory:getItemTypeByTid(k)
if g.itemConsts.ITEM_TYPE_AWAKE==l or g.itemConsts.ITEM_TYPE_GOD==l or g.itemConsts.ITEM_TYPE_GOD_ANIMAL==l or
g.itemConsts.ITEM_TYPE_BROCHURE==l then
local m=g.itemFactory:getRecord(k)
name=m["name"]
local n=false
if g.itemConsts.ITEM_TYPE_GOD_ANIMAL==l then
n=a._proxy:checkGodAnimalInFormation(k)
elseif g.itemConsts.ITEM_TYPE_BROCHURE==l then
n=a._proxy:checkBrochureInFormation(k)
else
n=a._proxy:checkItemInFormation(k)
end
if n then
if g.itemConsts.ITEM_TYPE_GOD==l then
g.alertSuspend:showAlert(string.format(lang("translate_942"),name))
elseif g.itemConsts.ITEM_TYPE_GOD_ANIMAL==l then
g.alertSuspend:showAlert(string.format(lang("translate_1306"),name))
elseif g.itemConsts.ITEM_TYPE_BROCHURE==l then
g.alertSuspend:showAlert(string.format(lang("translate_1428"),name))
else
g.alertSuspend:showAlert(string.format(lang("swap_select_formation_awake_tip"),name))
end
return
end
end
end
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
local o=nil
if not a._isSelect then
o=true
end
a:updateSelect(o)
local p={}
p["select"]=a._isSelect
p["info"]=a._data["info"]
p["index"]=a._index
sendNotification(g.noteConst.NOTE_SWAP_SELECT,p)
end
end
_B(_M,"setData",4581,"updateAttrByInfo",8431)
function updateCell(a)
a:udpateIcon()
local b=a._data["info"]
local c=a._data["tempItemType"]
a._icon_type=c
a:updateAttrByInfo(b)
local d=false
local e=a._proxy:getAddInfo()
if g.priceTypeConst.HERO==c then
if e and e["hid"]==b["hid"]then
d=true
end
elseif g.priceTypeConst.ITEM==c then
if e and e["id"]==b["id"]then
d=true
end
end
a._isSelect=d
if a._isSelect then
local f={}
f["select"]=a._isSelect
f["info"]=b
f["index"]=a._index
sendNotification(g.noteConst.NOTE_SWAP_SELECT,f)
end
a._img_select:setVisible(a._isSelect)
local h,i=a._proxy:getIsUnionData(c,b)
a._img_jiban:setVisible(h)
if h then
a._img_jiban:loadTexture(i)
end
end
_B(_M,"udpateIcon",4494,"addItemIcon",6573,"addHeroIcon",6476,"updateSelect",2015) end)
_R("game/modules/swapRed/component/SwapSelectPanel",function(...) module(...,_SU"BasePanel",_PS)
SwapProxy=_RM"swap.SwapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SwapSelectAddCell=_RM"swap.component.SwapSelectAddCell"
SwapSelectToCell=_RM"swap.component.SwapSelectToCell"
SwapConst=_RC"SwapConst"
_proxy=nil
_list_adapter=nil
_type=nil
_use_type=nil
_lst_select_index=nil
_call_back=nil
_lst_add_info=nil
_cur_select_index=nil
_B(_M,"dispose",5685,"removeNoter",864)
function ctor(a,b,c)
super.ctor(a)
c=c or{}
a._type=c["type"]or SwapConst.OP_HERO
a._use_type=c["use"]or SwapConst.USE_ADD
a._call_back=c["call_back"]
a._proxy=SwapProxy:ins()
a._lst_add_info=a._proxy:getAddInfo()
a:dataReady()
end
_B(_M,"addNoter",1459,"dataReady",2522)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_replace_SelectPanel")
a:addWidget(a._panel)
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._panel:addEvent(a:createEventTable())
a.quickChooseImg=a._panel:getUIByName("Image_quickChoose")
a.quickChooseImg:setVisible(false)
local b=a._panel:getUIByName("ListView_show")
a._list_adapter=ListViewWithBaseCellAdapter:new()
a._list_adapter:regUI(b,nil,140,5,2,460,5)
a._list_adapter:regCellCreater(a.cellCreater,a)
local c=a._panel:getUIByName("Button_confirm")
c:setTitleText(lang("ok"))
c:enableTitleStroke(ccc3(0x82,0x3d,0x0f),2,true)
a._lb_tips=a._panel:getUIByName("Label_tips")
end
function refreshItems(a)
local b={}
if SwapConst.USE_ADD==a._use_type then
b=a._proxy:getCanSwapDataByType(a._type)
elseif SwapConst.USE_SELECT==a._use_type then
b=a._proxy:getSwapToDataByType(a._type)
end
a._list_adapter:resetData(b)
end
_B(_M,"cellCreater",6229)
function updateSelect(a,b)
local c=b["data"]
if c then
local d=c["select"]
local e=c["info"]
local f=c["index"]
local g=nil
if d then
g=e
end
if SwapConst.USE_ADD==a._use_type then
a._proxy:setAddInfo(g)
if not g then
a._proxy:setSelctId(nil)
a._cur_select_index=nil
else
a._cur_select_index=f
end
a._proxy:setCurSwapIndex(a._cur_select_index)
elseif SwapConst.USE_SELECT==a._use_type then
a._proxy:setSelctId(g)
end
if a._lst_select_index and a._lst_select_index~=f then
local h=a._list_adapter:getCellByIndex(a._lst_select_index)
if h then
h:updateSelect(false)
end
end
a._lst_select_index=f
end
end
_B(_M,"clickOutSideHandler",144)
function closeHandler(a)
local b=a._proxy:getAddInfo()
if b and a._lst_add_info then
local c=nil
if SwapConst.OP_HERO==a._type then
if b["hid"]~=a._lst_add_info["hid"]then
c=true
end
else
if b["id"]~=a._lst_add_info["id"]then
c=true
end
end
if c then
a._proxy:setSelctId(nil)
end
end
if a._call_back then
a._call_back()
end
a:close()
end
_B(_M,"createEventTable",2614,"createTabSound",1933,"getName",490) end)
