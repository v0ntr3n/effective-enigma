local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/swap/SwapPanel",function(...) module(...,_SU"BasePanel",_PS)
SwapProxy=_RM"swap.SwapProxy"
SwapNormalUIAdapter=_RM"swap.component.SwapNormalUIAdapter"
ResourcesFreeCombineUI=_RM"uiModule.ResourcesFreeCombineUI"
TabButtonList=_RU"TabButtonList"
SwapConst=_RC"SwapConst"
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
a:removeRes()
super.dispose(a)
g.util:reload_scripts_dir(g.scriptPath,"/game/modules/swap")
end
_B(_M,"removeRes",4608,"loadRes",4605,"removeSubPanel",4077)
function ctor(a,b,c)
super.ctor(a)
a._type=c or SwapConst.OP_TREASURE
a._proxy=SwapProxy:ins()
a:initDatas()
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
_B(_M,"dataReady",5146,"initResouceUI",4325)
function initDatas(a)
a._panel_data={}
local b=SwapNormalUIAdapter
for c=SwapConst.OP_TREASURE,SwapConst.OP_BROCHURE do
a._panel_data[c]={}
a._panel_data[c]["class_name"]=b
end
a._node_array={
g.openSwitchConst.NODE_63,
g.openSwitchConst.NODE_65,
g.openSwitchConst.NODE_64,
g.openSwitchConst.NODE_94,
g.openSwitchConst.NODE_114,
g.openSwitchConst.NODE_118
}
a._name_array={lang("treasure"),lang("item_jewel"),lang("hero"),lang("ui_1794"),lang("ui_2058"),lang("ui_2492")}
a._path_array={"public_word_replacepeishi","public_word_replacebaowu","public_word_replacewujiang","public_word_shenbing",
"public_word_replaceshenshou","public_word_jinnangzhihuan"}
a._introduce_array={15,17,18,21,35,41}
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_replace_MainPanel")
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
a._btn_treasure=a._panel:getUIByName("Button_treasure")
a._btn_awake=a._panel:getUIByName("Button_jewellery")
a._btn_hero=a._panel:getUIByName("Button_hero")
a._btn_godarm=a._panel:getUIByName("Button_godarm")
a._btn_godanimal=a._panel:getUIByName("Button_godanimal")
a._btn_brochure=a._panel:getUIByName("Button_brochure")
a._btn_treasure:setTitleText(lang("treasure"))
a._btn_awake:setTitleText(lang("item_jewel"))
a._btn_hero:setTitleText(lang("hero"))
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),
ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={a._btn_treasure,a._btn_awake,a._btn_hero,a._btn_godarm,a._btn_godanimal,a._btn_brochure}
local c={}
c[a._btn_treasure]=function()a:showSubPanel(SwapConst.OP_TREASURE)end
c[a._btn_awake]=function()a:showSubPanel(SwapConst.OP_AWAKEARM)end
c[a._btn_hero]=function()a:showSubPanel(SwapConst.OP_HERO)end
c[a._btn_godarm]=function()a:showSubPanel(SwapConst.OP_GODARM)end
c[a._btn_godanimal]=function()a:showSubPanel(SwapConst.OP_GODANIMAL)end
c[a._btn_brochure]=function()a:showSubPanel(SwapConst.OP_BROCHURE)end
a.tabButtons:setBtnList(b)
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(b[a._type])
a.tabButtons:setAllDefaultSound()
end
function initPanelData(a)
local b={}
if not a:checkIsOpenByType(SwapConst.OP_TREASURE)then
b[SwapConst.OP_TREASURE]=true
end
if not a:checkIsOpenByType(SwapConst.OP_AWAKEARM)or g.mainData.userdata.swap_close then
b[SwapConst.OP_AWAKEARM]=true
end
if not a:checkIsOpenByType(SwapConst.OP_HERO)or g.mainData.userdata.swap_close then
b[SwapConst.OP_HERO]=true
end
if not a:checkIsOpenByType(SwapConst.OP_GODARM)then
b[SwapConst.OP_GODARM]=true
end
if not a:checkIsOpenByType(SwapConst.OP_GODANIMAL)then
b[SwapConst.OP_GODANIMAL]=true
end
if not a:checkIsOpenByType(SwapConst.OP_BROCHURE)then
b[SwapConst.OP_BROCHURE]=true
end
a.tabButtons:resetBtnVisible()
if next(b)then
a.tabButtons:setBtnVisible(b)
end
end
function initRichTextTable(a)
a._rich_table={}
local b=ccc3(0xff,0xc8,0x5c)
local c=ccc3(255,255,255)
local d=ccc3(0x2f,0xf1,0x35)
local e=22
local f=string.format(lang("swap_swap_treasure_tip1"),lang("treasure"))
local g={}
g[1]={["txt"]=f,["color"]=b,["isStroke"]=true}
g[2]={["txt"]="100%",["color"]=d,["isStroke"]=true}
g[3]={["txt"]=lang("swap_swap_treasure_tip2"),["color"]=b,["isStroke"]=true}
a._rich_table[SwapConst.OP_TREASURE]=a:getRichTable(g,e)
local h={["txt"]=lang("swap_swap_awake_tip1"),["color"]=b,["isStroke"]=true}
local i={["txt"]=lang("swap_swap_awake_tip3"),["color"]=b,["isStroke"]=true}
local j={["txt"]=lang("swap_swap_awake_tip5"),["color"]=b,["isStroke"]=true}
local k={["txt"]=lang("swap_swap_awake_tip7"),["color"]=b,["isStroke"]=true}
local l={}
l[1]=h
l[2]={["txt"]=lang("swap_swap_awake_tip2"),["color"]=c,["isStroke"]=true}
l[3]=i
l[4]={["txt"]=lang("swap_swap_awake_tip4"),["color"]=c,["isStroke"]=true}
l[5]=j
l[6]={["txt"]=lang("swap_swap_awake_tip6"),["color"]=c,["isStroke"]=true}
l[7]=k
a._rich_table[SwapConst.OP_AWAKEARM]=a:getRichTable(l,e)
local m={}
m[1]={["txt"]=lang("swap_swap_hero_tip1"),["color"]=b,["isStroke"]=true}
m[2]={["txt"]=lang("swap_swap_hero_tip2"),["color"]=c,["isStroke"]=true}
m[3]={["txt"]=lang("swap_swap_hero_tip3"),["color"]=b,["isStroke"]=true}
m[4]={["txt"]=lang("swap_swap_hero_tip4"),["color"]=c,["isStroke"]=true}
m[5]={["txt"]=lang("swap_swap_hero_tip5"),["color"]=b,["isStroke"]=true}
m[6]={["txt"]=lang("swap_swap_hero_tip6"),["color"]=c,["isStroke"]=true}
m[7]={["txt"]=lang("swap_swap_hero_tip7"),["color"]=b,["isStroke"]=true}
a._rich_table[SwapConst.OP_HERO]=a:getRichTable(m,e)
local n={}
n[1]=h
n[2]={["txt"]=lang("translate_944"),["color"]=c,["isStroke"]=true}
n[3]=i
n[4]={["txt"]=lang("ui_1794"),["color"]=c,["isStroke"]=true}
n[5]=j
n[6]={["txt"]=lang("ui_1795"),["color"]=c,["isStroke"]=true}
n[7]=k
a._rich_table[SwapConst.OP_GODARM]=a:getRichTable(n,e)
local o={}
o[1]=h
o[2]={["txt"]=lang("translate_1309"),["color"]=c,["isStroke"]=true}
o[3]=i
o[4]={["txt"]=lang("ui_2058"),["color"]=c,["isStroke"]=true}
o[5]=j
o[6]={["txt"]=lang("ui_2059"),["color"]=c,["isStroke"]=true}
o[7]=k
a._rich_table[SwapConst.OP_GODANIMAL]=a:getRichTable(o,e)
local p={}
p[1]=h
p[2]={["txt"]=lang("translate_1432"),["color"]=c,["isStroke"]=true}
p[3]=i
p[4]={["txt"]=lang("ui_2492"),["color"]=c,["isStroke"]=true}
p[5]=j
p[6]={["txt"]=lang("ui_2540"),["color"]=c,["isStroke"]=true}
p[7]=k
a._rich_table[SwapConst.OP_BROCHURE]=a:getRichTable(p,e)
end
_B(_M,"getRichTable",6992)
function checkIsOpenByType(a,b)
local c=a._node_array[b]
if c and c>0 then
local d=g.mainData.openSwitchData:isAlreadyOpen(c)
return d
end
end
function updateBaseLayer(a)
local b=a._name_array[a._type]
local c=a._path_array[a._type]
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
if not a._resourcesUI or tolua.isnull(a._resourcesUI)then
return
end
local b=g.databaseManager.swapReader:getSwapCostTypeByType(a._type)
if b and b~=g.priceTypeConst.COPPER and b~=g.priceTypeConst.GOLD then
a._resourcesUI:regInfo({b,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
else
a._resourcesUI:regInfo({g.priceTypeConst.COPPER,g.priceTypeConst.GOLD})
end
end
_B(_M,"playSwapSuccessEffect",2797,"setIsPlayEffect",5007,"playShakeAction",2479,"formationHandler",1728)
function explainHandler(a)
g.moduleManager.open(g.panelNameConst.introductionPanel,a._introduce_array[a._type])
end
_B(_M,"closeHandler",1066,"createTabEvent",5215,"createTabSound",4377)
function getName(a)return g.panelNameConst.swapPanel end
_B(_M,"backPanel",5161) end)
_R("game/modules/swap/SwapProxy",function(...) module(...,_SC"BaseProxy",_PS)SwapConst=_RC"SwapConst"ArmConst=_RC"ArmConst"BagConsts=_RM"bag.BagConst.BagConsts"_ins=nil _add_info=nil _select_id=nil _can_swap_data=nil _cur_swap_indexes=nil _swap_to_data=nil _multi_swap_to_data=nil _swap_to_cost=nil _multiTreasureOp=nil
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a._add_info={}a._cur_swap_indexes={}a._multiTreasureOp=false a._multiTreasureButton=false end
_B(_M,"_moduleRequestMethodName",2,"_moduleRequestArgs",37,"essentialData",1491,"parseData",36)
function clearData(a)a._can_swap_data=nil a._add_info={}a._select_id=nil a._cur_swap_indexes={}a._multiTreasureButton=false end
function insertInAddInfo(a,b)table.insert(a._add_info,b)end
function removeFromAddInfo(a,b)for c,d in ipairs(a._add_info)do if d.id==b.id then table.remove(a._add_info,c)break end end end
function setAddInfo(a,b)if not next(b)then a._multiTreasureButton=false end a._add_info=b end
function getAddInfo(a)return a._add_info end
_B(_M,"setSelctId",565,"getSelctId",71)
function insertInSwapIndexes(a,b)table.insert(a._cur_swap_indexes,b)end
function removeFromSwapIndexes(a,b)for c,d in ipairs(a._cur_swap_indexes)do if d==b then table.remove(a._cur_swap_indexes,c)break end end end
function setCurSwapIndexes(a,b)a._cur_swap_indexes=b end
function getCurSwapIndexes(a)return a._cur_swap_indexes end
function sortSwapHero(a,b)local c=a.info local d=b.info local e=c.record.qualification local f=d.record.qualification local g=c.record.country local h=d.record.country if g==h then if e==f then local i=c.evolve_level local j=d.evolve_level if i==j then local k=c.level local l=d.level if k==l then return c.htid<d.htid else return k>l end else return i>j end else return e>f end else return g<h end end
function sortSwapArm(a,b)local c=a.info local d=b.info local e=c.dbItem.quality local f=d.dbItem.quality local g=c.type local h=c.dbItem.country local i=d.dbItem.country if h==i then if e==f then local j=c.progress_level or 0 local k=d.progress_level or 0 if j==k then local l=0 local m=0 if ArmConst.isTreasure(g)then l=c.reinforce_level or 0 m=d.reinforce_level or 0 elseif ArmConst.isGodArm(g)then l=c.upgrade_level or 0 m=d.upgrade_level or 0 end if l==m then return c.templateId<d.templateId else return l>m end else return j>k end else return e>f end else return h<i end end
function getAllCanSwapHero(a,b)local c=g.mainData.herosData:getHeroInfoListUnPos()local d=g.databaseManager.swapReader:getAllCanSwapHero(b)if not c or not d then return end local e=g.databaseManager.currentConfigReader:getConfig()local f=e.hero_replace_condition local h={}for i,j in pairs(c)do local k=j.htid local l=j.evolve_level or 0 if d[k]and l>=f then local m={}m.tempItemType=g.priceTypeConst.HERO m.info=j table.insert(h,m)end end table.sort(h,a.sortSwapHero)return h end
function getAllCanSwapItem(a,b,c)if not b then return end local d local e local f=0 local h=0 local i=g.databaseManager.currentConfigReader:getConfig()if SwapConst.OP_TREASURE==b then e=g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_TREASURE)d=g.databaseManager.swapReader:getAllCanSwapTreasure()elseif SwapConst.OP_AWAKEARM==b then e=g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_AWAKE)d=g.databaseManager.swapReader:getAllCanSwapAwake(c)f=i.treasure_replace_condition elseif SwapConst.OP_GODARM==b then e=g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_GOD)d=g.databaseManager.swapReader:getAllCanSwapGodArm()elseif SwapConst.OP_GODANIMAL==b then e=g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_GOD_ANIMAL)d=g.databaseManager.swapReader:getAllCanSwapGodAnimal()h=i.godAnimal_replace_condition elseif SwapConst.OP_BROCHURE==b then e=g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_BROCHURE)d=g.databaseManager.swapReader:getAllCanSwapBrochure()f=i.brochure_replace_condition end if e and d then local j={}for k,l in pairs(e)do local m=l.templateId local n=l.progress_level or 0 local o=l.star_level or 0 if d[m]and n>=f and o>=h then local p={}p.tempItemType=g.priceTypeConst.ITEM p.info=l table.insert(j,p)end end table.sort(j,a.sortSwapArm)return j end end
function getCanSwapDataByType(a,b)if not b then return end if a._can_swap_data and a._can_swap_data[b]then return a._can_swap_data[b]end if not a._can_swap_data then a._can_swap_data={}end if SwapConst.OP_HERO==b then a._can_swap_data[b]=a:getAllCanSwapHero()elseif SwapConst.OP_TREASURE==b or SwapConst.OP_AWAKEARM==b or SwapConst.OP_GODARM==b or SwapConst.OP_GODANIMAL==b or SwapConst.OP_BROCHURE==b then a._can_swap_data[b]=a:getAllCanSwapItem(b)end return a._can_swap_data[b]end
_B(_M,"resetCanSwapDataByType",3626)
function changeToSwapNewData(a,b,c)if not b or not c then return end local d=true local e local f={}local h=g.priceTypeConst.ITEM if SwapConst.OP_HERO==c then d=false h=g.priceTypeConst.HERO e=g.mainData.herosData:getHeroInfo(b)elseif SwapConst.OP_TREASURE==c then f=g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_TREASURE)elseif SwapConst.OP_AWAKEARM==c then f=g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_AWAKE)elseif SwapConst.OP_GODARM==c then f=g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_GOD)elseif SwapConst.OP_GODANIMAL==c then f=g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_GOD_ANIMAL)elseif SwapConst.OP_BROCHURE==c then f=g.mainData.bagData:getBagByItemType(g.itemConsts.ITEM_TYPE_BROCHURE)end if d then if not f then return end for i,j in pairs(f)do if b==j.id then e=j break end end end local k=a:getCanSwapDataByType(c)a._cur_swap_indexes={a._cur_swap_indexes[1]}if k and a._cur_swap_indexes[1]and e then if k[a._cur_swap_indexes[1]]then local l={}l.tempItemType=h l.info=e k[a._cur_swap_indexes[1]]=l end a:setAddInfo{e}return true end end
function getSwapToDataByType(a,b)if not b then return end local c=false if a._swap_to_data and a._swap_to_data[b]then local d if SwapConst.OP_HERO==b then d=a._add_info[1].htid else d=a._add_info[1].templateId end if not d then return end if a._swap_to_data[b][d]then return a._swap_to_data[b][d]end end if not a._swap_to_data then a._swap_to_data={}end if not a._swap_to_data[b]then a._swap_to_data[b]={}end if not a._swap_to_cost then a._swap_to_cost={}end if not a._swap_to_cost[b]then a._swap_to_cost[b]={}end local e local f if SwapConst.OP_HERO==b then local g,h,i=a:getSwapToHeroByData(a._add_info[1],c)a._swap_to_data[b][g]=h e=g f=i else local j,k,l=a:getSwapToItemByData(b,a._add_info[1],c,false)a._swap_to_data[b][j]=k e=j f=l end if SwapConst.OP_GODANIMAL~=b then a._swap_to_cost[b][e]=f end return a._swap_to_data[b][e]end
function getMultiSwapToDataByType(a,b)if not b then return end local c=false if a._multi_swap_to_data and a._multi_swap_to_data[b]then local d if SwapConst.OP_HERO==b then d=a._add_info[1].htid else d=a._add_info[1].templateId end if not d then return end if a._multi_swap_to_data[b][d]then return a._multi_swap_to_data[b][d]end end if not a._multi_swap_to_data then a._multi_swap_to_data={}end if not a._multi_swap_to_data[b]then a._multi_swap_to_data[b]={}end if not a._swap_to_cost then a._swap_to_cost={}end if not a._swap_to_cost[b]then a._swap_to_cost[b]={}end local e local f if SwapConst.OP_HERO==b then local g,h,i=a:getSwapToHeroByData(a._add_info[1],c)a._multi_swap_to_data[b][g]=h e=g f=i else local j,k,l=a:getSwapToItemByData(b,a._add_info[1],c,true)a._multi_swap_to_data[b][j]=k e=j f=l end a._swap_to_cost[b][e]=f return a._multi_swap_to_data[b][e]end
function getSwapToHeroByData(a,b,c)if not b then return end local d=b.htid local e=b.record.qualification local f=b.record.country local h=b.record.is_hot local i,j=g.databaseManager.swapReader:getSwapToHeroByQuali(e,f,h,c,d)if not i then return end local k={}for l,m in pairs(i)do if l and l~=d then local n={}n.info=l n.tempItemType=g.priceTypeConst.HERO table.insert(k,n)end end local o=function(a,b)local c=a.info local d=b.info local e=g.mainData.herosData:getHtidNum(c)local f=g.mainData.herosData:getHtidNum(d)if e==f then local h=g.databaseManager.heroReader:getRowById(c)local i=h.country local j=g.databaseManager.heroReader:getRowById(d)local k=j.country if i==k then return c<d else return i<k end else return e>f end end table.sort(k,o)return d,k,j end
function getSwapToItemByData(a,b,c,d,e)if not c or not b then return end local f=c.templateId local h=c.dbItem.quality local i local j if SwapConst.OP_TREASURE==b then i,j=g.databaseManager.swapReader:getSwapToTreasureByQuali(h)elseif SwapConst.OP_AWAKEARM==b then local k=c.dbItem.item_class local l=c.dbItem.country i,j=g.databaseManager.swapReader:getSwapToAwakeByQuali(k,l,d,f)elseif SwapConst.OP_GODARM==b then local m=c.dbItem.item_class i,j=g.databaseManager.swapReader:getSwapToGodArmByQuali(m,0)elseif SwapConst.OP_GODANIMAL==b then local n=c.dbItem.item_class local o=g.itemFactory:getRecord(c.dbItem.prototype)i,j=g.databaseManager.swapReader:getSwapToGodAnimalByQuali(n,0,o.quality)elseif SwapConst.OP_BROCHURE==b then local p=c.dbItem.item_class i,j=g.databaseManager.swapReader:getSwapToBrochureByQuali(p,0)end if not i then return end local q={}for r,s in pairs(i)do if r then if r~=f or e then local t={}t.info=r t.tempItemType=g.priceTypeConst.ITEM table.insert(q,t)end end end local u=function(a,b)local c=a.info local d=b.info local e=g.mainData.bagData:getNumByTempId(c)local f=g.mainData.bagData:getNumByTempId(d)if e==f then local h=g.itemFactory:getRecord(c)local i=h.country local j=g.itemFactory:getRecord(d)local k=j.country if i==k then return c<d else return i<k end else return e>f end end table.sort(q,u)return f,q,j end
function getGodAnimalRealCost(a)if not a._add_info[1]then return end local b=a._add_info[1].dbItem.id local c=a._select_id local d=a:getAllGodAnimalIds(b)local e={}if c then e=a:getAllGodAnimalIds(c)end local f=0 for h,i in ipairs(d)do local j=g.mainData.bagData:getNumByTempId(i)if j>0 then local k=g.databaseManager.godAnimalInfoReader:getRowById(i)local l=k.item_class if f<l then f=l end end end for m,n in ipairs(e)do local o=g.mainData.bagData:getNumByTempId(n)if o>0 then local p=g.databaseManager.godAnimalInfoReader:getRowById(n)local q=p.item_class if f<q then f=q end end end local r=g.itemFactory:getRecord(a._add_info[1].dbItem.prototype)local s,t=g.databaseManager.swapReader:getSwapToGodAnimalByQuali(f,0,r.quality)if not a._swap_to_cost then a._swap_to_cost={}end if not a._swap_to_cost[SwapConst.OP_GODANIMAL]then a._swap_to_cost[SwapConst.OP_GODANIMAL]={}end a._swap_to_cost[SwapConst.OP_GODANIMAL][b]=t end
function getBrochureRealCost(a)if not a._add_info[1]then return end local b=a._add_info[1].dbItem.id local c=a._select_id local d=a:getAllBrochureIds(b)local e={}if c then e=a:getAllBrochureIds(c)end local f=0 for h,i in ipairs(d)do local j=g.mainData.bagData:getNumByTempId(i)if j>0 then local k=g.databaseManager.brochureInfoReader:getRowById(i)local l=k.item_class if f<l then f=l end end end for m,n in ipairs(e)do local o=g.mainData.bagData:getNumByTempId(n)if o>0 then local p=g.databaseManager.brochureInfoReader:getRowById(n)local q=p.item_class if f<q then f=q end end end local r,s=g.databaseManager.swapReader:getSwapToBrochureByQuali(f,0)if not a._swap_to_cost then a._swap_to_cost={}end if not a._swap_to_cost[SwapConst.OP_BROCHURE]then a._swap_to_cost[SwapConst.OP_BROCHURE]={}end a._swap_to_cost[SwapConst.OP_BROCHURE][b]=s end
function getSwapCost(a,b)if not b then return end local c if SwapConst.OP_HERO==b then c=a._add_info[1].htid else c=a._add_info[1].templateId end return a._swap_to_cost[b][c]end
function getTreasureMaxSwapCost(a)local b=g.databaseManager.currentConfigReader:getConfig()local c=b.displace_expend_limit return c end
function getTreasureCostTimes(a,b)if not b then return end local c=1 local d=b.templateId local e=b.progress_level local f=g.databaseManager.treasureInfoReader:getTreasureAdvanceTotalCostItem(d,e)local h=0 for i,j in pairs(f)do if i==d then h=j else local k=g.itemFactory:getRecord(d)local l=k.orange_arm_id if l and l==i then h=j end end end return c+h end
function getAwakeCostTimes(a,b,c)if not b then return end local d=function(a)local b=1 local c=g.itemFactory:getRecord(a)local d=c.orange_arm_id if false and d then b=b+1 else local e=c.gold_id local f=c.red_arm_id local h=c.darkGold_id local i=c.after_purpleGold local j=c.after_colorGold local k=c.after_trayGold local l=c.after_gildGold local m=c.after_ironGold if not e then local n=g.itemFactory:getRecord(f)e=n.gold_id end if not h then local o=g.itemFactory:getRecord(e)h=o.darkGold_id end local p=false local q=false if m then local r=g.mainData.bagData:getNumByTempId(m)if r and r>0 then return 9 end end if l then local s=g.mainData.bagData:getNumByTempId(l)if s and s>0 then return 8 end end if k then local t=g.mainData.bagData:getNumByTempId(k)if t and t>0 then return 7 end end if j then local u=g.mainData.bagData:getNumByTempId(j)if u and u>0 then return 6 end end if i then local v=g.mainData.bagData:getNumByTempId(i)if v and v>0 then return 5 end end if h then local w=g.mainData.bagData:getNumByTempId(h)if w and w>0 then b=b+3 q=true end end if e and not q then local x=g.mainData.bagData:getNumByTempId(e)if x and x>0 then b=b+2 p=true end end if not q and not p then local y=g.itemFactory:getRecord(c.prototype)local z=g.mainData.bagData:getNumByTempId(y.red_arm_id)if z and z>0 then b=b+1 end end end return b end local e=d(b.templateId)local f=d(c)if e>=f then return e else return f end end
_B(_M,"getGodArmCostTimes",518)
function getHeroCostTimes(a,b,c)if not b then return end local d=function(a)local b=1 return b end local e=d(b.htid)local f=d(c)if e>=f then return e else return f end end
_B(_M,"getGodAnimalCostTimes",518,"getBrochureCostTimes",518)
function checkCanSwap(a,b)local c=1 local d if SwapConst.OP_HERO==b then c=a:getHeroCostTimes(a._add_info[1],a._select_id)d=BagConsts.BAG_SOUL elseif SwapConst.OP_TREASURE==b then c=a:getTreasureCostTimes(a._add_info[1])d=BagConsts.BAG_TREASURE elseif SwapConst.OP_AWAKEARM==b then c=a:getAwakeCostTimes(a._add_info[1],a._select_id)d=BagConsts.BAG_AWAKE elseif SwapConst.OP_GODARM==b then c=a:getGodArmCostTimes(a._add_info[1],a._select_id)d=BagConsts.BAG_GOD elseif SwapConst.OP_GODANIMAL==b then c=a:getGodAnimalCostTimes(a._add_info[1],a._select_id)elseif SwapConst.OP_BROCHURE==b then c=a:getBrochureCostTimes(a._add_info[1],a._select_id)end if d then local e=g.mainData.bagData:bagIsFullByBagType(d)if e then return end end local f=a:getSwapCost(b)local h=true for i,j in pairs(f)do local k=j[1]local l=j[2]*c if SwapConst.OP_TREASURE==b then local m=a:getTreasureMaxSwapCost()l=math.min(l,m)end local n=g.spendManager:checkIsEnoughByInfo(k,l,true)if not n then return end h=h and n end return h end
function sendSwap(a,b,c)if not b then return end local d local e={}local f=""local h=a._select_id if SwapConst.OP_HERO==b then d=g.netConst.CS_SWAP_HERO if a._add_info[1]then e={a._add_info[1].htid}local i=g.databaseManager.heroReader:getRowById(e[1])if a._select_id then if i.unupgrade_hero_id then e={i.unupgrade_hero_id}local j=g.databaseManager.heroReader:getRowById(a._select_id)h=j.unupgrade_hero_id elseif i.awake_id then local k=i.awake_id local l=g.databaseManager.heroReader:getRowById(k)e={l.unupgrade_hero_id or k}local m=g.databaseManager.heroReader:getRowById(a._select_id)local n=g.databaseManager.heroReader:getRowById(m.awake_id)h=n.unupgrade_hero_id or m.awake_id end end end f=lang"hero"elseif SwapConst.OP_TREASURE==b then if a._add_info[2]then a._multiTreasureOp=true end if a._multiTreasureOp then d=g.netConst.CS_SWAP_MULTI_TREASURE else d=g.netConst.CS_SWAP_TREASURE end for o,p in ipairs(a._add_info)do table.insert(e,p.id)end f=lang"treasure"tip_str=lang"swap_cannot_swap_treasure_tip"elseif SwapConst.OP_AWAKEARM==b then d=g.netConst.CS_SWAP_AWAKEITEM if a._add_info[1]then e={a._add_info[1].dbItem.prototype}local q=g.itemFactory:getRecord(e[1])local r=g.itemFactory:getRecord(a._select_id)h=r.prototype end f=lang"item_jewel"elseif SwapConst.OP_GODARM==b then d=g.netConst.CS_SWAP_GODARM if a._add_info[1]then e={a._add_info[1].templateId}end f=lang"ui_1794"elseif SwapConst.OP_GODANIMAL==b then d=g.netConst.CS_SWAP_GODANIMAL if a._add_info[1]then e={a._add_info[1].dbItem.prototype}end f=lang"ui_2058"if h then local s=g.itemFactory:getRecord(h)h=s.prototype end elseif SwapConst.OP_BROCHURE==b then d=g.netConst.CS_SWAP_BROCHURE if a._add_info[1]then e={a._add_info[1].templateId}end f=lang"ui_2492"end if not a._select_id then g.alertSuspend:showAlert(string.format(lang"swap_select_tip",f))return end if not a:checkCanSwap(b)then return end if e[1]and d then local t local u=g.databaseManager.currentConfigReader:getRowById(1)local v=(u and u.peishi_swap_limit)or 85 if a._multiTreasureOp and tonumber(g.mainData.userdata.level or 0)<v then if#e>1 then local w=1 local function x()if w>#e then return end local d=e[w]w=w+1 g.network:sendMsg(g.netConst.CS_SWAP_TREASURE,function(d,e)a:onSwapSucess(d,b,e,c)x()end,{d,h})end x()return true else a._multiTreasureOp=false d=g.netConst.CS_SWAP_TREASURE t=e[1]end elseif a._multiTreasureOp then t=e else t=e[1]end g.network:sendMsg(d,function(d,e)a:onSwapSucess(d,b,e,c)end,{t,h})end return true end
function calculateTreasureCost(a)local b=a:getSwapCost(SwapConst.OP_TREASURE)local c=a:getTreasureMaxSwapCost()local d={0,0,0}for e,f in ipairs(a._add_info)do local g=a:getTreasureCostTimes(f)for h,i in ipairs(b)do d[1]=i[1]local j=i[2]*g j=math.min(j,c)d[3]=d[3]+j end end return d end
function onSwapSucess(a,b,c,d,e)local f=b.ret if"ok"==f then local h=a:getSwapCost(c)local i=a._cur_swap_indexes[1]local j=a:getCanSwapDataByType(c)local k={}local l=1 local m=a._add_info[1].id if SwapConst.OP_HERO==c then l=a:getHeroCostTimes(a._add_info[1],a._select_id)g.mainData.herosData:swapDelHeroInfo(d[1],d[2])elseif SwapConst.OP_TREASURE==c then k=g.databaseManager.swapReader:getAllCanSwapTreasure()local n=false for o,p in pairs(k)do if o and a._select_id==o then n=true break end end l=a:getTreasureCostTimes(a._add_info[1])if not n then table.remove(j,i)a._add_info={}a._cur_swap_indexes={}a._multiTreasureButton=false end if a._multiTreasureOp then for q,r in pairs(a._add_info)do r:swapToAnotherTreasure(a._select_id)end end elseif SwapConst.OP_AWAKEARM==c then l=a:getAwakeCostTimes(a._add_info[1],a._select_id)elseif SwapConst.OP_GODARM==c then l=a:getGodArmCostTimes(a._add_info[1],a._select_id)elseif SwapConst.OP_GODANIMAL==c then l=a:getGodAnimalCostTimes(a._add_info[1],a._select_id)elseif SwapConst.OP_BROCHURE==c then l=a:getBrochureCostTimes(a._add_info[1],a._select_id)end for s,t in pairs(h)do local u=t[1]local v=t[2]*l if a._multiTreasureOp then v=e[3]else if SwapConst.OP_TREASURE==c then local w=a:getTreasureMaxSwapCost()v=math.min(v,w)end end g.spendManager:spendByInfo(u,v)end a._select_id=nil local x=b.newId local y local z if not a._multiTreasureOp then if _G.type(x)=="number"then y=x elseif _G.type(x)=="table"then z=x end else y=m end local A={}A.new_item_id=y A.item_table=z sendNotification(g.noteConst.NOTE_SWAP_SUCCESS,A)end end
function getIsUnionData(a,b,c)if not b or not c then return end local d="gameImage/icon/shop/"if b==g.priceTypeConst.ITEM then local e=c.templateId local f=g.itemFactory:getItemTypeByTid(e)if f==g.itemConsts.ITEM_TYPE_TREASURE or f==g.itemConsts.ITEM_TYPE_GOD then d=string.format("%s%s.png",d,"shop_tips5")return g.mainData.heroFormationData:isUnionNeedArm(e),d elseif f==g.itemConsts.ITEM_TYPE_AWAKE then d=string.format("%s%s.png",d,"shop_tips4")return g.mainData.heroFormationData:isNeedAwake(e),d end elseif b==g.priceTypeConst.HERO then local h=c.htid local i=g.mainData.heroFormationData:isHaveHero(h)if not i then d=string.format("%s%s.png",d,"shop_tips5")return g.mainData.heroFormationData:isUnionNeedHero(h),d else d=string.format("%s%s.png",d,"shop_tips3")return i,d end end end
function getShowAttrList(a,b,c,d,e)if not b or not c or not d then return end local f={}local h={}local i={}local j={}local k={}if SwapConst.OP_HERO==b then local l=function(a)local b=a.level local c=string.format(lang"hero_star_level",a.star_level or 0,a.star_pos or 0)local d=g.mainData.herosData:getHtidNum(a.htid)local f=g.databaseManager.heroReader:getInfoById(a.htid)local h=f.hero_fragment local i=g.mainData.bagData:getNumByTempId(h)local j=a.evolve_level local k=string.format("+%s",j)local l,m=a:getAwakeRankAndLevel()local n=string.format(lang"translate_1037",l,m)if e then return{k,tostring(b),c,n,tostring(d),tostring(i)}else return{tostring(b),c,n,tostring(d),tostring(i)}end end i=l(c)j=l(d)local m=string.format("%s%s:",lang"hero_jinjie",lang"level")local n=string.format("%s%s:",lang"hero",lang"level")local o=string.format("%s%s:",lang"hero_star",lang"level")local p=lang"translate_1115"local q=string.format("%s%s:",lang"hero",lang"num")local r=string.format("%s%s:",lang"hero",lang"bag_button_fragment")if e then k={m,n,o,p,q,r}else k={n,o,p,q,r}end elseif SwapConst.OP_AWAKEARM==b or SwapConst.OP_GODARM==b or SwapConst.OP_GODANIMAL==b or SwapConst.OP_BROCHURE==b then local s=function(c)local d=c.templateId local f=g.mainData.bagData:getNumByTempId(d)local h=g.itemFactory:getRecord(d)local i local j=""local k local l if SwapConst.OP_GODARM==b then local m=c.upgrade_level j=string.format("+%s",m)i=h.fragment_id f=0 local n=a:getAllGodArmIds(d)for o=1,#n do local p=n[o]f=f+g.mainData.bagData:getNumByTempId(p)end elseif SwapConst.OP_GODANIMAL==b then j=string.format("+%s",c.progress_level)i=h.fragment_id k=c.reinforce_level or 1 l=c.star_level f=0 local q=a:getAllGodAnimalIds(d)for r=1,#q do local s=q[r]f=f+g.mainData.bagData:getNumByTempId(s)end elseif SwapConst.OP_BROCHURE==b then j=""i=h.composit_id k=c.reinforce_level or 1 l=c.progress_level or 0 f=0 local t=a:getAllBrochureIds(d)for u=1,#t do local v=t[u]f=f+g.mainData.bagData:getNumByTempId(v)end else local w=c.progress_level j=string.format("+%s",w)i=h.jewel_fragment end local x=0 if i then x=g.mainData.bagData:getNumByTempId(i)end if e then local y={j}if k then table.insert(y,k)end if l then table.insert(y,l)end table.insert(y,tostring(f))table.insert(y,tostring(x))return y else local z={}if k then table.insert(z,k)end if l then table.insert(z,l)end table.insert(z,tostring(f))table.insert(z,tostring(x))return z end end i=s(c)j=s(d)local t=string.format("%s%s:",lang"hero_jinjie",lang"level")local u=string.format("%s%s",lang"item_jewel",lang"num")local v=string.format("%s%s",lang"item_jewel",lang"bag_button_fragment")local w local x if SwapConst.OP_GODARM==b then t=lang"translate_940"u=lang"translate_945"v=lang"ui_1795"elseif SwapConst.OP_GODANIMAL==b then w=lang"translate_1310"x=lang"translate_1311"u=lang"translate_1312"v=lang"ui_2059"elseif SwapConst.OP_BROCHURE==b then w=lang"translate_1433"x=lang"translate_1434"u=lang"translate_1435"v=lang"ui_2540"end if e then k={t}if w then table.insert(k,w)end if x then table.insert(k,x)end table.insert(k,u)table.insert(k,v)else k={}if w then table.insert(k,w)end if x then table.insert(k,x)end table.insert(k,u)table.insert(k,v)end end for y,z in ipairs(k)do local A=i[y]local B=j[y]local C={}C.name=z C.att_before=A C.att_after=B local D={}D.name=z D.att_before=B D.att_after=A table.insert(f,C)table.insert(h,D)end return f,h end
function checkHeroInFormation(a,b)local c={b}local d=g.databaseManager.heroReader:getRowById(b)local e=d.awake_id local f=d.upgrade_new_hero_id local h=d.unupgrade_hero_id if e then local i=e table.insert(c,i)local j=g.databaseManager.heroReader:getRowById(i)local k=j.unupgrade_hero_id if k then table.insert(c,k)end elseif h then local l=h table.insert(c,l)local m=d.gold_id if m then table.insert(c,m)end elseif f then local n=f table.insert(c,n)local o=g.databaseManager.heroReader:getRowById(n)local p=o.gold_id if p then table.insert(c,p)end end local q=false local r=1 local s=c[r]while not q and s do q=g.mainData.heroFormationData:isHtidOnFormation(s)r=r+1 s=c[r]end return q end
function checkHeroInParter(a,b)local c={b}local d=g.databaseManager.heroReader:getRowById(b)local e=d.awake_id local f=d.upgrade_new_hero_id local h=d.unupgrade_hero_id if e then local i=e table.insert(c,i)local j=g.databaseManager.heroReader:getRowById(i)local k=j.unupgrade_hero_id if k then table.insert(c,k)end elseif h then local l=h table.insert(c,l)local m=d.gold_id if m then table.insert(c,m)end elseif f then local n=f table.insert(c,n)local o=g.databaseManager.heroReader:getRowById(n)local p=o.gold_id if p then table.insert(c,p)end end local q=false local r=1 local s=c[r]while not q and s do q=g.mainData.heroFormationData:isHtidOnPartner(s)r=r+1 s=c[r]end return q end
function checkHeroInBuddy(a,b)local c={b}local d=g.databaseManager.heroReader:getRowById(b)local e=d.awake_id local f=d.upgrade_new_hero_id local h=d.unupgrade_hero_id if e then local i=e table.insert(c,i)local j=g.databaseManager.heroReader:getRowById(i)local k=j.unupgrade_hero_id if k then table.insert(c,k)end elseif h then local l=h table.insert(c,l)local m=d.gold_id if m then table.insert(c,m)end elseif f then local n=f table.insert(c,n)local o=g.databaseManager.heroReader:getRowById(n)local p=o.gold_id if p then table.insert(c,p)end end local q=false local r=1 local s=c[r]while not q and s do q=g.mainData.heroFormationData:isHtidOnBuddy(s)r=r+1 s=c[r]end return q end
function checkItemInFormation(a,b)local c=g.itemFactory:getRecord(g.itemFactory:getRecord(b).prototype)local d={c.id,c.red_arm_id,c.gold_id,c.darkGold_id,c.after_purpleGold,c.after_colorGold,c.after_trayGold,c.after_gildGold,c.after_ironGold}local e=false local f=1 local h=d[f]while not e and h do e=g.mainData.heroFormationData:isHaveItem(h)f=f+1 h=d[f]end return e end
function getAllGodArmIds(a,b)local c={b}local d=g.itemFactory:getRecord(b)if d.quality==8 then local e=d.after_purpleGold local f=d.after_colorGold local h=d.after_trayGold table.insert(c,h)table.insert(c,e)table.insert(c,f)local i=d.before_darkGold table.insert(c,i)d=g.itemFactory:getRecord(i)elseif d.quality==9 then table.insert(c,d.before_darkGold)table.insert(c,d.before_purpleGold)table.insert(c,d.after_colorGold)table.insert(c,d.after_trayGold)d=g.itemFactory:getRecord(d.before_darkGold)elseif d.quality==10 then table.insert(c,d.before_darkGold)table.insert(c,d.before_purpleGold)table.insert(c,d.before_colorGold)table.insert(c,d.after_trayGold)d=g.itemFactory:getRecord(d.before_darkGold)elseif d.quality==11 then table.insert(c,d.before_darkGold)table.insert(c,d.before_purpleGold)table.insert(c,d.before_colorGold)table.insert(c,d.before_trayGold)d=g.itemFactory:getRecord(d.before_darkGold)else table.insert(c,d.darkGold_id)local j=g.itemFactory:getRecord(d.darkGold_id)table.insert(c,j.after_purpleGold)table.insert(c,j.after_colorGold)table.insert(c,j.after_trayGold)end local k=d.before_gold if k then local l=k table.insert(c,l)local m=g.itemFactory:getRecord(l)local n=m.before_red if n then table.insert(c,n)end end local o=d.red_id if o then table.insert(c,o)local p=d.gold_id if p then table.insert(c,p)else local q=g.itemFactory:getRecord(o)if q.gold_id then table.insert(c,q.gold_id)end end end local r=d.before_red if r then table.insert(c,r)end local s=d.gold_id if s then table.insert(c,s)end return c end
function getAllBrochureIds(a,b)local c={b}local d=g.itemFactory:getRecord(b)if d.quality==9 then local e=d.before_purpleGold table.insert(c,e)d=g.itemFactory:getRecord(e)else table.insert(c,d.after_purpleGold)end if d.quality==8 then local f=d.before_darkGold table.insert(c,f)d=g.itemFactory:getRecord(f)else table.insert(c,d.darkGold_id)end local h=d.before_gold if h then local i=h table.insert(c,i)local j=g.itemFactory:getRecord(i)local k=j.before_red if k then table.insert(c,k)end end local l=d.after_red if l then table.insert(c,l)local m=d.gold_id if m then table.insert(c,m)else local n=g.itemFactory:getRecord(l)if n.gold_id then table.insert(c,n.gold_id)end end end local o=d.before_red if o then table.insert(c,o)end local p=d.gold_id if p then table.insert(c,p)end return c end
function getAllGodAnimalIds(a,b)local c=g.itemFactory:getRecord(b)c=g.itemFactory:getRecord(c.prototype)local d={}if c.quality==5 then table.insert(d,c.id)if c.after_red then c=g.itemFactory:getRecord(c.after_red)end end if c.quality==6 then table.insert(d,c.id)if c.gold_id then c=g.itemFactory:getRecord(c.gold_id)end end if c.quality==7 then table.insert(d,c.id)if c.darkGold_id then c=g.itemFactory:getRecord(c.darkGold_id)end end if c.quality==8 then table.insert(d,c.id)if c.after_purpleGold then c=g.itemFactory:getRecord(c.after_purpleGold)end end if c.quality==9 then table.insert(d,c.id)if c.after_colorGold then c=g.itemFactory:getRecord(c.after_colorGold)end end if c.quality==10 then table.insert(d,c.id)if c.after_trayGold then c=g.itemFactory:getRecord(c.after_trayGold)end end if c.quality==11 then table.insert(d,c.id)end return d end
function checkGodArmInFormation(a,b)local c=a:getAllGodArmIds(b)local d=false local e=1 local f=c[e]while not d and f do d=g.mainData.heroFormationData:isHaveItem(f)e=e+1 f=c[e]end return d end
function checkGodAnimalInFormation(a,b)local c=a:getAllGodAnimalIds(b)local d=false local e=1 local f=c[e]while not d and f do d=g.mainData.heroFormationData:isHaveGodAnimal(f)e=e+1 f=c[e]end return d end
function checkBrochureInFormation(a,b)local c=a:getAllBrochureIds(b)local d=false local e=1 local f=c[e]while not d and f do d=g.mainData.heroFormationData:isHaveBrochure(f)e=e+1 f=c[e]end return d end
function checkHeroHaveNum(a,b)local c=false local d={b}local e=g.databaseManager.heroReader:getRowById(b)local f=e.awake_id local h=e.upgrade_new_hero_id local i=e.unupgrade_hero_id if f then local j=f table.insert(d,j)local k=g.databaseManager.heroReader:getRowById(j)local l=k.unupgrade_hero_id if l then table.insert(d,l)end elseif i then local m=i table.insert(d,m)local n=e.gold_id if n then table.insert(d,n)end elseif h then local o=h table.insert(d,o)local p=g.databaseManager.heroReader:getRowById(o)local q=p.gold_id if q then table.insert(d,q)end end local r=e.hero_ids if r then for s,t in ipairs(r)do table.insert(d,t)end end local u=1 local v=d[u]while not c and v do local w=g.mainData.herosData:getHtidNum(v)if w>0 then c=true end u=u+1 v=d[u]end return c end
function checkItemHaveNum(a,b)local c={b}local d=g.itemFactory:getRecord(b)local e=d.red_arm_id if e then table.insert(c,e)end local f=d.orange_arm_id if f then table.insert(c,f)end local h=false local i=1 local j=c[i]while not h and j do local k=g.mainData.bagData:getNumByTempId(j)if k>0 then h=true end i=i+1 j=c[i]end return h end
function checkItemHaveRedOrGold(a,b)local c=g.mainData.bagData:getItemByTempId(b)if not c then return true end for d,e in pairs(c)do if e:isRedOrGold()then return true end end return false end
function checkHeroIsAwake(a,b,c)local d=function(a)local b=g.mainData.herosData:getHeroInfoList(a)for c,d in pairs(b)do if d:isAwaked()then return true end end end if b then if b:isAwaked()then return true end local e=b.htid local f=g.databaseManager.heroReader:getRowById(e)local h=f.upgrade_new_hero_id local i=f.unupgrade_hero_id local j=f.awake_id if h then local k=h local l=d(k)if l then return true end local m=g.databaseManager.heroReader:getRowById(k).gold_id if m then return d(m)end elseif i then local n=d(e)if n then return true end local o=f.gold_id if o then return d(o)end end else local p=g.databaseManager.heroReader:getRowById(c)if d(c)then return true else local q=p.upgrade_new_hero_id local r=p.unupgrade_hero_id local s=p.awake_id if q then local t=q local u=d(t)if u then return true end local v=g.databaseManager.heroReader:getRowById(t).gold_id if v then return d(v)end elseif r then local w=p.gold_id if w then return d(w)end elseif s then local x=s if x then return d(x)end end end end end
function checkHeroIsUpGold(a,b,c)local d=function(a)local b=g.mainData.herosData:getHeroInfoList(a)for c,d in pairs(b)do if d:isUpGold()then return true end end end if b then if b:isUpGold()then return true end local e=b.htid local f=g.databaseManager.heroReader:getRowById(e)local h=f.upgrade_new_hero_id local i=f.unupgrade_hero_id local j=f.awake_id local k=f.gold_id if h then local l=h local m=d(l)if m then return true end local n=g.databaseManager.heroReader:getRowById(l).gold_id if n then return d(n)end elseif i then local o=d(e)if o then return true end local p=f.gold_id if p then return d(p)end elseif k then return d(k)end else local q=g.databaseManager.heroReader:getRowById(c)if d(c)then return true else local r=q.upgrade_new_hero_id local s=q.unupgrade_hero_id local t=q.awake_id local u=q.gold_id if r then local v=r local w=d(v)if w then return true end local x=g.databaseManager.heroReader:getRowById(v).gold_id if x then return d(x)end elseif s then local y=q.gold_id if y then return d(y)end elseif t then local z=t if z then return d(z)end elseif u then return d(u)end end end end
function checkHeroIsUpDarkGold(a,b,c)local d=function(a)local b=g.mainData.herosData:getHeroInfoList(a)for c,d in pairs(b)do if d:isUpDarkGold()then return true end end end if b then if b:isUpDarkGold()then return true end local e=b.htid local f=g.databaseManager.heroReader:getRowById(e)local h=f.upgrade_new_hero_id local i=f.unupgrade_hero_id local j=f.awake_id local k=f.gold_id local l=f.darkGold_id if k and d(k)then return true end if l and d(l)then return true end return false else local m=g.databaseManager.heroReader:getRowById(c)if d(c)then return true else local n=m.upgrade_new_hero_id local o=m.unupgrade_hero_id local p=m.awake_id local q=m.gold_id local r=m.darkGold_id if q and d(q)then return true end if r and d(r)then return true end return false end end end
function checkHeroIsUpPurpleGold(a,b,c)local d=function(a)local b=g.mainData.herosData:getHeroInfoList(a)for c,d in pairs(b)do if d:isUpPurpleGold()then return true end end end if b then if b:isUpPurpleGold()then return true end local e=b.htid local f=g.databaseManager.heroReader:getRowById(e)local h=f.hero_ids for i,j in ipairs(h)do if d(j)then return true end end return false else local k=g.databaseManager.heroReader:getRowById(c)local l=k.hero_ids for m,n in ipairs(l)do if d(n)then return true end end return false end end
function checkHeroIsUpColorGold(a,b,c)local d=function(a)local b=g.mainData.herosData:getHeroInfoList(a)for c,d in pairs(b)do if d:isUpColorGold()then return true end end end if b then if b:isUpColorGold()then return true end local e=b.htid local f=g.databaseManager.heroReader:getRowById(e)local h=f.hero_ids for i,j in ipairs(h)do if d(j)then return true end end return false else local k=g.databaseManager.heroReader:getRowById(c)local l=k.hero_ids for m,n in ipairs(l)do if d(n)then return true end end return false end end
function checkHeroIsUpTrayGold(a,b,c)local d=function(a)local b=g.mainData.herosData:getHeroInfoList(a)for c,d in pairs(b)do if d:isUpTrayGold()then return true end end end if b then if b:isUpTrayGold()then return true end local e=b.htid local f=g.databaseManager.heroReader:getRowById(e)local h=f.hero_ids for i,j in ipairs(h)do if d(j)then return true end end return false else local k=g.databaseManager.heroReader:getRowById(c)local l=k.hero_ids for m,n in ipairs(l)do if d(n)then return true end end return false end end
function checkHeroIsUpGildGold(a,b,c)local d=function(a)local b=g.mainData.herosData:getHeroInfoList(a)for c,d in pairs(b)do if d:isUpGildGold()then return true end end end if b then if b:isUpGildGold()then return true end local e=b.htid local f=g.databaseManager.heroReader:getRowById(e)local h=f.hero_ids for i,j in ipairs(h)do if d(j)then return true end end return false else local k=g.databaseManager.heroReader:getRowById(c)local l=k.hero_ids for m,n in ipairs(l)do if d(n)then return true end end return false end end
function checkHeroIsUpIronGold(a,b,c)local d=function(a)local b=g.mainData.herosData:getHeroInfoList(a)for c,d in pairs(b)do if d:isUpIronGold()then return true end end end if b then if b:isUpIronGold()then return true end local e=b.htid local f=g.databaseManager.heroReader:getRowById(e)local h=f.hero_ids for i,j in ipairs(h)do if d(j)then return true end end return false else local k=g.databaseManager.heroReader:getRowById(c)local l=k.hero_ids for m,n in ipairs(l)do if d(n)then return true end end return false end end
function checkArmIsUpGold(a,b,c)local d={}if b then if b:isUpGold()then return true end c=b.dbItem.id end table.insert(d,c)local e=g.itemFactory:getRecord(c)if e.before_gold then return true end local f=e.red_arm_id if f then table.insert(d,f)end local h=e.orange_arm_id if h then table.insert(d,h)end local i=e.gold_id if i then table.insert(d,i)end local j=false local k=1 local l=d[k]while not j and l do local m=g.mainData.bagData:getItemByTempId(l)for n,o in pairs(m)do j=o:isUpGold()end k=k+1 l=d[k]end return j end end)
_R("game/modules/swap/component/SwapHeroOkPanel",function(...) module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
SwapConst=_RC"SwapConst"
SwapProxy=_RM"swap.SwapProxy"
_left_info=nil
_right_info=nil
_type=nil
_proxy=nil
_call_back=nil
function dispose(a)
a._proxy=nil
a._left_info=nil
a._right_info=nil
a._type=nil
a._call_back=nil
super.dispose(a)
end
_B(_M,"addArmatureShadow",2)
function parseArgs(a,b)
a._left_info=b["info_left"]
a._right_info=b["info_right"]
a._type=b["type"]
a._call_back=b["call_back"]
a._proxy=SwapProxy:ins()
a.haveGift=nil
a.heroInfo=a._right_info
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_progressItem2")
a:addWidget(a.panel)
a.labelName1=a.panel:getUIByName("Label_name1")
a.labelName2=a.panel:getUIByName("Label_name2")
g.util.addLabelStrokeHex(a.labelName1,"000000")
g.util.addLabelStrokeHex(a.labelName2,"000000")
a.title=a.panel:getUIByName("Image_title")
a.image_bg_attr=a.panel:getUIByName("Image_bg_attr")
a.image_shadow=a.panel:getUIByName("Image_shadow")
a.label_unlock=a.panel:getUIByName("Label_unlock")
a.image_bg_des=a.panel:getUIByName("Image_bg_des")
a.label_des=a.panel:getUIByName("Label_des")
a.panel_hero=a.panel:getUIByName("Panel_hero")
a.panel_up=a.panel:getUIByName("Panel_up")
a.panel_gift=a.panel:getUIByName("Panel_gift")
g.util.addLabelStrokeHex(a.label_unlock,"5c3320")
a._dialogLbl=DialogTyper:new()
a._dialogLbl:regLabel(a.label_des)
for b=1,5 do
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
a.panel_attr5=a.panel:getUIByName("Panel_attr5")
a.panel_add=a.panel:getUIByName("Panel_add")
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
if SwapConst.OP_HERO==a._type then
local m=a._right_info:getName()
c=string.format("%s+%d",m,a._right_info["evolve_level"])
d=string.format("%s+%d",m,a._left_info["evolve_level"])
f=ccc3(g.qualityColourConst.getColourByQualityId(a._right_info.record.init_quality))
h=f
i=-50
j=0
l=3
elseif SwapConst.OP_AWAKEARM==a._type or SwapConst.OP_GODARM==a._type or SwapConst.OP_GODANIMAL==a._type or
SwapConst.OP_BROCHURE==a._type then
local n=a._right_info["templateId"]
local o=g.itemFactory:getRecord(n)
local p=o["name"]
f=ccc3(g.qualityColourConst.getColourByQualityId(o.quality))
h=f
if SwapConst.OP_GODARM==a._type then
c=string.format("%s+%d",p,a._right_info["upgrade_level"])
d=string.format("%s+%d",p,a._left_info["upgrade_level"])
elseif SwapConst.OP_BROCHURE==a._type then
c=p
d=p
else
c=string.format("%s+%d",p,a._right_info["progress_level"])
d=string.format("%s+%d",p,a._left_info["progress_level"])
end
if SwapConst.OP_GODANIMAL==a._type or SwapConst.OP_BROCHURE==a._type then
l=2
end
end
local q="public_word_zhihuanchenggong"
a.title:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,q))
a.labelName1:setColor(f)
a.labelName2:setColor(h)
a.label_unlock:setText(" ")
a.label_des:setText(" ")
a.labelName1:setText(c)
a.labelName2:setText(d)
local r=a[string.format("label_attrName%s",1)]
local s=a[string.format("label_attrBefore%s",1)]
local t=a[string.format("label_attrAfter%s",1)]
local u=ccp(r:getPosition())
local v=ccp(s:getPosition())
local w=ccp(t:getPosition())
local x,y=a._proxy:getShowAttrList(a._type,a._left_info,a._right_info,false)
y=y or{}
for z=1,5 do
local A=a[string.format("label_attrName%s",z)]
local B=a[string.format("label_attrBefore%s",z)]
local C=a[string.format("label_attrAfter%s",z)]
local D=a[string.format("label_num%s",z)]
local E=a[string.format("image_point%s",z)]
local F=a[string.format("image_add%s",z)]
local G=y[z]
if(G)then
A:setText(G["name"])
if z>l then
B:setText(G["att_after"])
C:setText(G["att_before"])
else
B:setText(G["att_before"])
C:setText(G["att_after"])
end
D:setText("")
A:setPositionX(u.x+i)
B:setPositionX(v.x+j)
C:setPositionX(w.x+k)
else
A:setVisible(false)
B:setVisible(false)
C:setVisible(false)
D:setVisible(false)
E:setVisible(false)
end
F:setVisible(false)
end
end
function playAction(a)
super.playAction(a)
UIEffectUtil:playFadeInAndMoveTo(a.panel_attr5,195,202,-40)
end
function playEffect(a)
AudioEngine.playEffectByID(10)
UIEffectUtil:playArmatureOnce("jinjiechenggong_xuanwoTX_1",nil,ccp(g.config.fixSize.width/2,768/2),1,a.panel,1)
UIEffectUtil:playArmatureOnce("jinjiechenggong_xuanwoTX_2",nil,ccp(g.config.fixSize.width/2-402,768/2-356),1,a.panel_hero,-1)
UIEffectUtil:playArmatureOnce("baowuhuodeTX_up",nil,ccp(160,20),62,a.panel_up)
UIEffectUtil:playArmatureOnce("baowuhuodeTX_down",nil,ccp(160,50),126,a.panel_up)
UIEffectUtil:playArmature("jinjiechenggong_guangTX",nil,ccp(160,100),113,a.panel_hero)
UIEffectUtil:playArmatureOnce("jinjiechenggong_hengfuguangTX_1",nil,ccp(0,0),140,a.title)
local b=UIEffectUtil:playArmatureOnce("jinjiechenggong_hengfuguangTX_2",nil,ccp(0,0),140,a.title,-100)
b:setScale(1.4)
end
_B(_M,"close",2269)
function getName(a)return g.panelNameConst.swapHeroOkPanel end end)
_R("game/modules/swap/component/SwapItemOkPanel",function()return function(...) module(...,_SM"swap.component.SwapHeroOkPanel",_PS)
local BaseUpgradeOkPanel=_RM"uiModule.BaseUpgradeOkPanel"
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
SwapConst=_RC"SwapConst"
SwapProxy=_RM"swap.SwapProxy"
GodAnimalArmatureView=_RM"godAnimal.component.GodAnimalArmatureView"
_left_info=nil
_right_info=nil
_type=nil
_proxy=nil
_creatArmture=BaseUpgradeOkPanel._creatArmture
function dispose(a)
a._proxy=nil
a._left_info=nil
a._right_info=nil
a._type=nil
super.dispose(a)
end
function parseArgs(a,b)
a._left_info=b["info_left"]
a._right_info=b["info_right"]
a._type=b["type"]
a._call_back=b["call_back"]
a._proxy=SwapProxy:ins()
end
function addArmature(a)
local b=(SwapConst.OP_GODANIMAL==a._type)and ccp(160,0)or ccp(160,120)
BaseUpgradeOkPanel.runSwapSecondArmature(a,b)
end
function addArmatureFirst(a)
local b=(SwapConst.OP_GODANIMAL==a._type)
local c=b and ccp(160,0)or ccp(160,120)
local d=b and 0.8 or 1.15
BaseUpgradeOkPanel.runDelayedFirstArmature(a,a:_creatArmture(),c,d)
end
function _creatImage(a)
if SwapConst.OP_GODANIMAL==a._type then
local b=GodAnimalArmatureView:new()
local c=g.itemFactory:getRecord(a._right_info["templateId"])
if c["lh_id"]then
b:addLihui(c["lh_id"])
else
b:addArmature(c["motion_id"])
end
b:setScale(0.5)
return b
end
return BaseUpgradeOkPanel.createSwapTemplateBigIcon(a.BaseItemBigIcon,a._right_info["templateId"])
end
function getName(a)return g.panelNameConst.swapItemOkPanel end end end,true)
_R("game/modules/swap/component/SwapMultiListItem",function(...) module(...,_SU"BaseListViewCell",_PS)
SwapProxy=_RM("swap.SwapProxy"):ins()
function ctor(a,b)
super.ctor(a,b)
a.panel=g.baseJsonUI:new("UI_replace_preview_cell")
a:addChild(a.panel)
a.beforeName=a.panel:getUIByName("Label_beforeName")
a.beforeNum=a.panel:getUIByName("Label_beforeNum")
a.afterName=a.panel:getUIByName("Label_afterName")
a.afterNum=a.panel:getUIByName("Label_afterNum")
end
function setData(a,b,c)
super.setData(a,b,c)
a.beforeName:setText(string.format("%s+%d",b.dbItem.name,b.progress_level))
a.beforeNum:setText("X"..b.num)
local d=g.itemFactory:getRecord(SwapProxy:getSelctId())
a.afterName:setText(string.format("%s+%d",d.name,b.progress_level))
a.afterNum:setText("X"..b.num)
a.beforeName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a.afterName:setColor(ccc3(g.qualityColourConst.getColourByQualityId(d.quality)))
end
_B(_M,"dispose",224) end)
_R("game/modules/swap/component/SwapMultiListPanel",function()return function(...)
module(...,seeall("ui.BasePanel"),package.seeall)SwapProxy=require("game.modules.swap.SwapProxy"):ins()
ListViewWithBaseCellAdapter=require("ui.ListViewWithBaseCellAdapter")SwapMultiListItem=require("game.modules.swap.component.SwapMultiListItem")
function ctor(self,options,data)super.ctor(self,options)self.parent=data.parent self:initPanel()end
function initPanel(self)self:setBlackBg()self.panel=g.baseJsonUI:new("UI_replace_preview")self:addWidget(self.panel)
self:initComp()self:setDataToUI()end
function initComp(self)self.costLab=self.panel:getUIByName("Label_goldNum")local confirmBtn=self.panel:getUIByName("Button_confirm")
local showLV=self.panel:getUIByName("ListView_show")showLV:setDirection(1)showLV:setTouchEnabled(true)
showLV:setBounceEnabled(true)self.showLVA=ListViewWithBaseCellAdapter:new()self.showLVA:regUI(showLV,SwapMultiListItem,55,10,1,770,0)
self.panel:addEvent(self:createTabEvent())self.panel:addTouchBeginSoundMap(self:createTabSound())end
function setDataToUI(self)local add_info=SwapProxy:getAddInfo()local showData={}local baseCost=SwapProxy:getSwapCost(self.parent._type)
local max_num=SwapProxy:getTreasureMaxSwapCost()local toId=SwapProxy:getSelctId()local totalCost={0,0,0}
for k,item in ipairs(add_info)do local tid=item.dbItem.id if not showData[tid]then showData[tid]={}end
local progress_level=item.progress_level if showData[tid][progress_level]then showData[tid][progress_level].num=showData[tid][progress_level].num+1
else showData[tid][progress_level]={dbItem=item.dbItem,num=1}end if tid~=toId then local times=SwapProxy:getTreasureCostTimes(item)
for _,data in ipairs(baseCost)do totalCost[1]=data[1]local num=data[2]*times num=math.min(num,max_num)
totalCost[3]=totalCost[3]+num end end end local costLimit=g.mainData.userdata.currentConfig["swap_limit_cost"]
if totalCost[3]>=costLimit then totalCost[3]=costLimit end self.cost=totalCost self.costLab:setText(totalCost[3])
local showList={}for k,v in pairs(showData)do for k1,v1 in pairs(v)do v1 .progress_level=k1 table.insert(showList,v1)
end end local sortFunc=function(a,b)if a.dbItem.id<a.dbItem.id then return true elseif a.dbItem.id>a.dbItem.id then
return false else if a.progress_level<b.progress_level then return true else return false end end end
table.sort(showList,sortFunc)self.showLVA:resetData(showList)end
function createTabEvent(self)local tab={}tab["Button_exit"]=
function()self:close()end tab["Button_confirm"]=
function()if self.cost[1]~=0 then if g.costManager:isCostEnoughByList({self.cost})then local parent=self.parent
local is_success=SwapProxy:sendSwap(parent._type,self.cost)if is_success then self:close()local add_info=SwapProxy:getAddInfo()[1]
local select_id=SwapProxy:getSelctId()parent._lst_add_info=add_info parent._real_scan_info=parent:getRealScanInfo(add_info,select_id)
parent._is_update_data=nil parent._lst_send_success=nil end else g.alertSuspend:showAlert(lang("world_team_23"))
end else g.alertSuspend:showAlert(lang("translate_1628"))end end return tab end
function createTabSound(self)local tab={}tab["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK tab["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_BACK
return tab end function getName(self)return g.panelNameConst.swapMultiListPanel end
function clear(self)if self.showLVA then self.showLVA:dispose()end super.clear(self)end
end end,true)
_R("game/modules/swap/component/SwapMultiSelectAddCell",function(...) module(...,_SU"BaseListViewCell",_PS)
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
if not a._data then
return
end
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
local k=a._proxy:getAddInfo()
local l=k[1]
local m=g.mainData.userdata.currentConfig["swap_limit_num"]
if not a._data.is_select and l then
if#k>=m then
g.alertSuspend:showAlert(string.format(lang("translate_1629"),m))
return
end
if l.dbItem.quality>=6 then
g.alertSuspend:showAlert(string.format(lang("translate_2184")))
return
end
if d.dbItem.quality~=l.dbItem.quality then
g.alertSuspend:showAlert(lang("translate_1631"))
return
end
end
local n=d["templateId"]
local o=g.itemFactory:getItemTypeByTid(n)
if g.itemConsts.ITEM_TYPE_AWAKE==o or g.itemConsts.ITEM_TYPE_GOD==o or g.itemConsts.ITEM_TYPE_GOD_ANIMAL==o or
g.itemConsts.ITEM_TYPE_BROCHURE==o then
local p=g.itemFactory:getRecord(n)
name=p["name"]
local q=false
if g.itemConsts.ITEM_TYPE_GOD_ANIMAL==o then
q=a._proxy:checkGodAnimalInFormation(n)
elseif g.itemConsts.ITEM_TYPE_BROCHURE==o then
q=a._proxy:checkBrochureInFormation(n)
else
q=a._proxy:checkItemInFormation(n)
end
if q then
if g.itemConsts.ITEM_TYPE_GOD==o then
g.alertSuspend:showAlert(string.format(lang("translate_942"),name))
elseif g.itemConsts.ITEM_TYPE_GOD_ANIMAL==o then
g.alertSuspend:showAlert(string.format(lang("translate_1306"),name))
elseif g.itemConsts.ITEM_TYPE_BROCHURE==o then
g.alertSuspend:showAlert(string.format(lang("translate_1428"),name))
else
g.alertSuspend:showAlert(string.format(lang("swap_select_formation_awake_tip"),name))
end
return
end
end
end
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
a:updateSelect(not a._data.is_select)
local r={}
r["select"]=a._data.is_select
r["info"]=a._data["info"]
r["index"]=a._index
sendNotification(g.noteConst.NOTE_SWAP_SELECT,r)
end
end
function setData(a,b,c)
super.setData(a,b,c)
a:clearData()
a._data=b
a._index=c
a._icon_type=nil
a:updateCell()
a:updateSelect(a._data.is_select)
end
_B(_M,"updateAttrByInfo",8431)
function updateCell(a)
a:udpateIcon()
local b=a._data["info"]
local c=a._data["tempItemType"]
a._icon_type=c
a:updateAttrByInfo(b)
local d,e=a._proxy:getIsUnionData(c,b)
a._img_jiban:setVisible(d)
if d then
a._img_jiban:loadTexture(e)
end
end
_B(_M,"udpateIcon",4494,"addItemIcon",6573,"addHeroIcon",6476)
function updateSelect(a,b)a._data.is_select=b a._img_select:setVisible(b)end end)
_R("game/modules/swap/component/SwapMultiSelectPanel",function(...) module(...,_SU"BasePanel",_PS)
SwapProxy=_RM"swap.SwapProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SwapMultiSelectAddCell=_RM"swap.component.SwapMultiSelectAddCell"
SwapConst=_RC"SwapConst"
_proxy=nil
_list_adapter=nil
_type=nil
_use_type=nil
_lst_select_index=nil
_call_back=nil
_lst_add_info=nil
_cur_select_index=nil
function dispose(a)
a._proxy=nil
a._type=nil
a._use_type=nil
if a._list_adapter then
a._list_adapter:dispose()
end
a._list_adapter=nil
a._lst_select_index=nil
a._cur_select_index=nil
a._lst_add_info=nil
a.is_change=nil
a:removeNoter()
super.dispose(a)
end
_B(_M,"removeNoter",864)
function ctor(a,b,c)
super.ctor(a)
c=c or{}
a._type=c["type"]or SwapConst.OP_HERO
a._use_type=c["use"]or SwapConst.USE_ADD
a._call_back=c["call_back"]
a._proxy=SwapProxy:ins()
a._lst_add_info=a._proxy:getAddInfo()
a._quickChoose=a._proxy._multiTreasureButton
a.is_change=false
a:dataReady()
end
_B(_M,"addNoter",1459,"dataReady",2522)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_replace_SelectPanel")
a:addWidget(a._panel)
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._panel:addEvent(a:createEventTable())
a.quickChooseImg=a._panel:getUIByName("Image_quickChoose")
a.tickImg=a._panel:getUIByName("Image_nike")
a.tickImg:setVisible(a._quickChoose)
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
local b,c
if SwapConst.USE_ADD==a._use_type then
c=a._proxy:getCanSwapDataByType(a._type)
for d,e in ipairs(c)do
e.is_select=false
end
end
for f,g in ipairs(a._proxy:getCurSwapIndexes())do
c[g].is_select=true
end
a._list_adapter:resetData(c)
a._lb_tips:setVisible(#c<=0)
end
function cellCreater(a,b,c)
local d="item"
local e=a._list_adapter:getCellByCellTypeFromPool(d)
if e then
return e
end
local f=nil
if SwapConst.USE_ADD==a._use_type then
f=SwapMultiSelectAddCell:new()
end
f:setCellType(d)
return f
end
function updateSelect(a,b)
a.is_change=true
local c=b["data"]
if c then
local d=c["select"]
local e=c["info"]
local f=c["index"]
if d then
if SwapConst.USE_ADD==a._use_type then
a._proxy:insertInAddInfo(e)
if not e then
a._cur_select_index=nil
else
a._cur_select_index=f
end
a._proxy:insertInSwapIndexes(a._cur_select_index)
end
a._lst_select_index=f
else
if SwapConst.USE_ADD==a._use_type then
a._proxy:removeFromAddInfo(e)
if not e then
a._cur_select_index=nil
else
a._cur_select_index=f
end
a._proxy:removeFromSwapIndexes(a._cur_select_index)
end
end
end
end
_B(_M,"clickOutSideHandler",144)
function closeHandler(a)
if a.is_change then
a._proxy:setSelctId(nil)
end
a._proxy._multiTreasureButton=a._quickChoose
if a._call_back then
a._call_back()
end
a:close()
end
function quickChooseHandler(a)
a.is_change=true
local b=a._proxy:getAddInfo()
local c=b[1]
local d=a._proxy:getCanSwapDataByType(a._type)
if c and 5~=c.dbItem.quality then
g.alertSuspend:showAlert(lang("translate_1631"))
return
end
a._quickChoose=not a._quickChoose
a.tickImg:setVisible(a._quickChoose)
if a._quickChoose then
local e=g.mainData.userdata.currentConfig["swap_limit_num"]
local f=a:listToMap(a._proxy:getCurSwapIndexes())
local h={}
for i,j in ipairs(d)do
if#b>=e then
break
end
if not j.info:isReinforced()and not j.info:isProgressed(a)and j.info.dbItem.quality==5 and not f[i]then
a._proxy:insertInAddInfo(j.info)
a._proxy:insertInSwapIndexes(i)
j.is_select=true
local k=a._list_adapter:getCellByIndex(i)
if k then
k:updateSelect(true)
end
end
end
else
local l=clone(a._proxy:getCurSwapIndexes(),true)
for m,n in ipairs(l)do
local o=d[n]
if not o.info:isReinforced()and not o.info:isProgressed(a)then
a._proxy:removeFromAddInfo(o.info)
a._proxy:removeFromSwapIndexes(n)
o.is_select=false
local p=a._list_adapter:getCellByIndex(n)
if p then
p:updateSelect(false)
end
end
end
end
end
function listToMap(a,b)
local c={}
for d,e in ipairs(b)do
c[e]=true
end
return c
end
function createEventTable(a)
local b={}
b["Button_confirm"]=function()a:closeHandler()end
b["Image_quickChoose"]=function()a:quickChooseHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_confirm"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_quickChoose"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst.swapMultiSelectPanel end end)
_R("game/modules/swap/component/SwapNormalUIAdapter",function(...) module(...,seeall"lib.Class",_PS)SwapProxy=_RM"swap.SwapProxy"SwapConst=_RC"SwapConst"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"UIEffectUtil=require"ui.UIEffectUtil"HeroInfo=_RS"hero.HeroInfo"GodAnimalArmatureView=_RM"godAnimal.component.GodAnimalArmatureView"_proxy=nil _type=nil _info_panel_tab=nil _item_name=nil _lst_send_success=nil _is_play_effect=nil _is_update_data=nil _new_item_id=nil _new_id_table=nil _lst_add_info=nil _real_scan_info=nil
_B(_M,"dispose",6326,"removeNoter",3678,"addNoter",4752,"clearPanel",5628,"clearHeroArmature",2032,"clearArmIcon",2032,"ctor",3569,"dataReady",1559,"initLayout",8435,"playNormalEffect",7719)
function setType(a,b)a._type=b a._proxy:setAddInfo{}a._proxy:setSelctId(nil)a._proxy:setCurSwapIndexes{}a:updateInfoDes()a:updateLayout()end
_B(_M,"updateLayout",3037,"updateInfoDes",8216)
function updateShowLayer(a)local b=a._names_table[a._type]local c=""local d=a._proxy:getAddInfo()[1]if d then a._btn_add:setVisible(false)a._panel_add_info:setVisible(true)else a._panel_add_info:setVisible(false)a._btn_add:setVisible(true)c=string.format("%s%s",lang"swap_add",b)end a._lb_add:setText(c)local e=""local f=a._proxy:getSelctId()if f then a._btn_select:setVisible(false)a._panel_select_info:setVisible(true)else a._panel_select_info:setVisible(false)a._btn_select:setVisible(true)e=string.format("%s%s",lang"swap_select",b)end if d and f then a._panel_cost:setVisible(true)else a._panel_cost:setVisible(false)end a._lb_select:setText(e)end
_B(_M,"updateAddLayer",2557,"updateSelectLayer",2558)
function updateInfo(a)local b=a._proxy:getAddInfo()[1]if not b then return end local c=""local d=""local e=""local f=""local h=""local i=""local j=""local k=""local l local m=a._proxy:getSelctId()local n=""local o=1 if SwapConst.OP_HERO==a._type then c=string.format("%s",b.level)i="0"d=b.record.qualification h=string.format("%s+%s",b:getName(),b.evolve_level)l=ccc3(g.qualityColourConst.getColourByQualityId(b.record.init_quality))if m then local p=g.databaseManager.heroReader:getRowById(m)n=string.format("%s+%s",p.name,0)o=a._proxy:getHeroCostTimes(b,m)end local q,r=b:getAwakeRankAndLevel()f=string.format(lang"translate_1037",q,r)j=d elseif SwapConst.OP_TREASURE==a._type then c=b.reinforce_level d=b.progress_level h=b.dbItem.name i=b.reinforce_level l=ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality))if m then local s=g.itemFactory:getRecord(m)n=s.name o=a._proxy:getTreasureCostTimes(b)end j=d elseif SwapConst.OP_AWAKEARM==a._type then e=string.format("+%s",b.progress_level)k="+0"h=b.dbItem.name l=ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality))if m then local t=g.itemFactory:getRecord(m)n=t.name o=a._proxy:getAwakeCostTimes(b,m)end elseif SwapConst.OP_GODARM==a._type then e=string.format("+%s",b.upgrade_level)k="+0"h=b.dbItem.name l=ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality))if m then local u=g.itemFactory:getRecord(m)n=u.name o=a._proxy:getGodArmCostTimes(b,m)end elseif SwapConst.OP_GODANIMAL==a._type then c=string.format("%s",b.reinforce_level)i="0"h=string.format("%s+%s",b.dbItem.name,b.progress_level)l=ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality))if m then local v=g.itemFactory:getRecord(m)n=string.format("%s+%s",v.name,0)o=a._proxy:getGodAnimalCostTimes(b,m)end local w=b.star_level d=string.format(lang"translate_980",w)j=lang"translate_1430"elseif SwapConst.OP_BROCHURE==a._type then c=string.format("%s",b.reinforce_level)i="0"h=b.dbItem.name l=ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality))if m then local x=g.itemFactory:getRecord(m)n=string.format("%s",x.name)o=a._proxy:getBrochureCostTimes(b,m)end local y=b.progress_level d=string.format(lang"translate_980",y)j=lang"translate_1430"end a._lb_add_att1:setText(c)a._lb_add_att2:setText(d)a._lb_add_att3:setText(e)a._lb_add_name:setText(h)a._lb_add_name:setColor(l)a._lb_add_att4:setText(f)if m then a._lb_select_att1:setText(i)a._lb_select_att2:setText(j)a._lb_select_att3:setText(k)a._lb_select_name:setText(n)a._lb_select_name:setColor(l)a._lb_select_att4:setText(f)local z=a._proxy:getSwapCost(a._type)if z then if a._proxy:getAddInfo()[2]then a._panel_cost:setVisible(false)else a._panel_cost:setVisible(true)local A=z[1][1]local B=z[1][2]*o if SwapConst.OP_TREASURE==a._type then local C=a._proxy:getTreasureMaxSwapCost()B=math.min(B,C)end local D=g.priceIconFactory:getPriceIconPath(A)a._img_cost:loadTexture(D)a._lb_cost:setText(B)end end end local E=a._lb_add_att1_name:getSize()local F,G=a._lb_add_att1_name:getPosition()local H,I=a._lb_add_att1:getPosition()a._lb_add_att1:setPosition(ccp(F+E.width/2+2,G))E=a._lb_add_att2_name:getSize()F,G=a._lb_add_att2_name:getPosition()a._lb_add_att2:setPosition(ccp(F+E.width/2+2,G))E=a._lb_add_att3_name:getSize()F,G=a._lb_add_att3_name:getPosition()a._lb_add_att3:setPosition(ccp(F+E.width/2+2,G))E=a._lb_select_att1_name:getSize()F,G=a._lb_select_att1_name:getPosition()a._lb_select_att1:setPosition(ccp(F+E.width/2+2,G))E=a._lb_select_att2_name:getSize()F,G=a._lb_select_att2_name:getPosition()a._lb_select_att2:setPosition(ccp(F+E.width/2+2,G))E=a._lb_select_att3_name:getSize()F,G=a._lb_select_att3_name:getPosition()a._lb_select_att3:setPosition(ccp(F+E.width/2+2,G))end
function updateAddHero(a)local b=a._proxy:getAddInfo()[1]if not b then return end local c=g.databaseManager.heroReader:getInfoById(b.htid)local d=b:getLihuiId()if d then a._add_hero=g.spineSpriteManager:getLihuiSprite(d)local e=a._panel_add_icon:getSize()a._add_hero:setPosition(ccp(e.width*.5,0))a._add_hero:setScale(.55)a._panel_add_icon:addChild(a._add_hero)end end
_B(_M,"updateSelectdHero",6879)
function updateAddArmIcon(a)local b=a._proxy:getAddInfo()[1]if not b then return end if a._type==SwapConst.OP_GODANIMAL then a._add_arm_icon=GodAnimalArmatureView:new()if b.dbItem.lh_id then a._add_arm_icon:addLihui(b.dbItem.lh_id)else a._add_arm_icon:addArmature(b.dbItem.motion_id)end a._add_arm_icon:setScale(.6)local c=a._panel_add_icon:getSize()a._add_arm_icon:setPosition(ccp(c.width*.5,0))a._panel_add_icon:addChild(a._add_arm_icon,0)else a._add_arm_icon=BaseItemBigIcon:new()a._add_arm_icon:setItemInfo(b)local d=a._panel_add_icon:getSize()local e=a._add_arm_icon:getSize()local f=.95 local g=20 if SwapConst.OP_TREASURE==a._type then f=.95 g=50 elseif SwapConst.OP_BROCHURE==a._type then f=.8 end local h=ccp(d.width*.5,e.height*.5*f-g)a._add_arm_icon:setScale(f)a._add_arm_icon:setPosition(h)a._panel_add_icon:addChild(a._add_arm_icon)end end
_B(_M,"updateSelectArmIcon",8082)
function getRealScanInfo(a,b,c)if not b or not c then return end local d local e={}local f if SwapConst.OP_HERO==a._type then e=g.mainData.herosData:getHeroInfoList(c)or{}d=function(a,b)return a.evolve_level>b.evolve_level end if#e<1 then local h={hid=b.hid,htid=c,level=0,exp=0,evolve_level=0,va_fail_reward=b.va_fail_reward,upgrade_level=0,hero_star_pos=0,hero_star_level=1,awake_rank=b.awake_rank,awake_level=b.awake_level,is_awakeMax=b.is_awakeMax,gold_rank=b.gold_rank,gold_level=b.gold_level}f=HeroInfo:new()f:init(h)end elseif SwapConst.OP_AWAKEARM==a._type or SwapConst.OP_GODARM==a._type or SwapConst.OP_GODANIMAL==a._type or SwapConst.OP_BROCHURE==a._type then e=g.mainData.bagData:getItemByTempId(c)or{}d=function(a,b)local c=a.progress_level or 0 local d=b.progress_level or 0 local e=a.upgrade_level or 0 local f=b.upgrade_level or 0 local g=a.star_level or 0 local h=b.star_level or 0 if c==d then if g==h then return e>f else return g>h end else return c>d end end if#e<1 then f={}local i=g.itemFactory:getRecord(c)f.dbItem=i f.progress_level=0 f.upgrade_level=0 f.star_level=0 f.templateId=c end end if e[1]and d then table.sort(e,d)return e[1]elseif f then return f end end
function updateNewAddInfo(a)if a._new_item_id then local b=a._proxy:changeToSwapNewData(a._new_item_id,a._type)if b then a._new_item_id=nil a._is_update_data=true end elseif a._new_id_table then for c,d in pairs(a._new_id_table)do if SwapConst.OP_HERO==a._type then local e=g.mainData.herosData:getHeroInfo(d)if not e then return end elseif SwapConst.OP_AWAKEARM==a._type or SwapConst.OP_GODARM==a._type or SwapConst.OP_GODANIMAL==a._type or SwapConst.OP_BROCHURE==a._type then local f=g.itemConsts.ITEM_TYPE_AWAKE if SwapConst.OP_GODARM==a._type then f=g.itemConsts.ITEM_TYPE_GOD elseif SwapConst.OP_GODANIMAL==a._type then f=g.itemConsts.ITEM_TYPE_GOD_ANIMAL elseif SwapConst.OP_BROCHURE==a._type then f=g.itemConsts.ITEM_TYPE_BROCHURE end local h=false local i=g.mainData.bagData:getBagByItemType(f)for j,k in pairs(i)do if d==k.id then h=true end if h then break end end if not h then return end end end a._proxy:setAddInfo{}a._proxy:resetCanSwapDataByType(a._type)a._proxy:setCurSwapIndexes{}a._is_update_data=true end end
function checkAddInfo(a)local b=a._proxy:getAddInfo()[1]if not b then return end local c=false if SwapConst.OP_TREASURE==a._type or SwapConst.OP_AWAKEARM==a._type or SwapConst.OP_GODARM==a._type or SwapConst.OP_GODANIMAL==a._type or SwapConst.OP_BROCHURE==a._type then local d=b.templateId if SwapConst.OP_TREASURE~=a._type then if SwapConst.OP_GODANIMAL==a._type then if a._proxy:checkGodAnimalInFormation(d)then c=false end elseif SwapConst.OP_BROCHURE==a._type then if a._proxy:checkBrochureInFormation(d)then c=false end else if a._proxy:checkItemInFormation(d)then c=false end end else local e=g.mainData.bagData:getItemByTempId(d)or{}for f,h in pairs(e)do if h.id==b.id then c=true break end end end elseif SwapConst.OP_HERO==a._type then local i=b.htid if a._proxy:checkHeroInFormation(i)or a._proxy:checkHeroInParter(i)then c=false else local j=b.hid local k=g.mainData.herosData:getHeroInfo(j)if k then c=true end end end if not c then a._proxy:setAddInfo{}a._proxy:setSelctId(nil)a._proxy:setCurSwapIndexes{}a:updateLayout()end end
_B(_M,"bagUpdate",5310,"heroUpdate",5309)
function onSwapSuccess(a,b)a._lst_send_success=true local c=b.data a._new_item_id=c.new_item_id a._new_id_table=c.item_table a:updateNewAddInfo()a._proxy._multiTreasureOp=false if a._is_update_data then a._is_play_effect=true a:playSwapSuccessEffect()end end
_B(_M,"playSwapSuccessEffect",7824,"playTreasureSussEffect",4339,"playSelectEffect",7449,"playAddEffect",6888,"playFlyEffect",7844)
function addHandler(a)if a._is_play_effect then return end local b=a._proxy:getCanSwapDataByType(a._type)if b and#b>0 then local c={}c.type=a._type c.use=SwapConst.USE_ADD c.call_back=function()a:updateLayout()end if SwapConst.OP_TREASURE==a._type and g.mainData.userdata.level>=g.mainData.userdata.currentConfig.peishi_swap_limit then g.moduleManager.open(g.panelNameConst.swapMultiSelectPanel,c)else g.moduleManager.open(g.panelNameConst.swapSelectPanel,c)end else local d=g.databaseManager.currentConfigReader:getConfig()local e=""if SwapConst.OP_HERO==a._type then local f=g.databaseManager.currentConfigReader:getConfig()local h=f.hero_replace_condition e=string.format(lang"swap_cannot_swap_hero_tip",h)elseif SwapConst.OP_TREASURE==a._type then e=lang"swap_cannot_swap_treasure_tip"elseif SwapConst.OP_AWAKEARM==a._type then local i=d.treasure_replace_condition e=string.format(lang"swap_cannot_swap_awake_tip",i)elseif SwapConst.OP_GODARM==a._type then e=lang"translate_943"elseif SwapConst.OP_GODANIMAL==a._type then local j=d.godAnimal_replace_condition e=string.format(lang"translate_1308",j)elseif SwapConst.OP_BROCHURE==a._type then local k=d.brochure_replace_condition e=string.format(lang"translate_2233",k)end g.alertSuspend:showAlert(e)end end
function selectHandler(a)if a._is_play_effect then return end local b=a._proxy:getAddInfo()[1]if not b then g.alertSuspend:showAlert(string.format("%s%s",lang"swap_first_add_swap_data",a._item_name))return end local c={}c.type=a._type c.use=SwapConst.USE_SELECT c.call_back=function()a:updateLayout()end g.moduleManager.open(g.panelNameConst.swapSelectPanel,c)end
function swapHandler(a)if a._is_play_effect then return end local function b(...)if a._lst_send_success then local b=a._proxy:getAddInfo()if b[2]then if not a._proxy:getSelctId()then g.alertSuspend:showAlert(string.format(lang"swap_select_tip",lang"treasure"))else g.moduleManager.open(g.panelNameConst.swapMultiListPanel,{parent=a})end else local c=a._proxy:sendSwap(a._type)if c then local d=a._proxy:getAddInfo()[1]local e=a._proxy:getSelctId()a._lst_add_info=d a._real_scan_info=a:getRealScanInfo(d,e)a._is_update_data=nil a._lst_send_success=nil end end end end local c=false for d,e in pairs(a._proxy:getAddInfo())do if e.record and g.famousHeroBookManager:hasFamousHeroBookByPrototypeId(e.record.prototype)then c=true g.alertManager:showAlert(lang"translate_2869",function(...)b()end,lang"friend_18")break end end if not c then b()end end
function scanHandler(a)local b=a._proxy:getAddInfo()[1]local c=a._proxy:getSelctId()if not b or not c then local d=a._names_table[a._type]g.alertSuspend:showAlert(string.format(lang"swap_select_tip",d))return end local e=a:getRealScanInfo(b,c)if e then local f={}f.type=a._type f.info_left=b f.info_right=e g.moduleManager.open(g.panelNameConst.swapPreviewPanel,f)end end
_B(_M,"createEventTable",6619,"createTabSound",5803) end)
_R("game/modules/swap/component/SwapPreviewPanel",function(...) module(...,_SU"BasePanel",_PS)
SwapProxy=_RM"swap.SwapProxy"
BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"
GodAnimalArmatureView=_RM"godAnimal.component.GodAnimalArmatureView"
SwapConst=_RC"SwapConst"
_type=nil
_proxy=nil
function dispose(a)
a._type=nil
a._right_info=nil
a._left_info=nil
a._proxy=nil
super.dispose(a)
end
function ctor(a,b,c)
super.ctor(a)
c=c or{}
a._type=c["type"]
a._left_info=c["info_left"]
a._right_info=c["info_right"]
a._proxy=SwapProxy:ins()
if a._left_sprite then
a._left_sprite:dispose()
end
a._left_sprite=nil
if a._right_sprite then
a._right_sprite:dispose()
end
a._right_sprite=nil
a:dataReady()
end
function dataReady(a)
a:initLayout()
a:updateIconLayer()
a:updateAttrLayer()
a:setBlackBg()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_replace_scan")
a:addWidget(a._panel)
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._panel:addEvent(a:createEventTable())
a._panel_hero1=a._panel:getUIByName("Panel_hero1")
a._panel_hero2=a._panel:getUIByName("Panel_hero2")
a._panel_item1=a._panel:getUIByName("Panel_item1")
a._panel_item2=a._panel:getUIByName("Panel_item2")
a._lb_name_left=a._panel:getUIByName("Label_name1")
a._lb_name_right=a._panel:getUIByName("Label_name2")
a._lb_left_jie_name=a._panel:getUIByName("Label_jinjie1")
a._lb_right_jie_name=a._panel:getUIByName("Label_jinjie2")
end
function updateIconLayer(a)
if SwapConst.OP_HERO==a._type then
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
elseif SwapConst.OP_AWAKEARM==a._type or SwapConst.OP_GODARM==a._type or SwapConst.OP_GODANIMAL==a._type or
SwapConst.OP_BROCHURE==a._type then
local i=a._left_info["templateId"]
local j=a:createBigItemIcon(i)
if j then
a._left_sprite=j
local k=a._left_sprite:getSize()
a._panel_item1:addChild(a._left_sprite)
if SwapConst.OP_GODANIMAL==a._type then
a._left_sprite:setPositionY(-100)
end
end
local l=a._right_info["templateId"]
local m=a:createBigItemIcon(l)
if m then
a._right_sprite=m
local n=a._right_sprite:getSize()
a._panel_item2:addChild(a._right_sprite)
if SwapConst.OP_GODANIMAL==a._type then
a._right_sprite:setPositionY(-100)
end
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
local i=string.format("%s%s:",lang("hero_jinjie"),lang("level"))
if SwapConst.OP_HERO==a._type then
local j=function(a)
local b=a:getName()
local c=ccc3(g.qualityColourConst.getColourByQualityId(a.record.init_quality))
local d=a["evolve_level"]
return string.format("%s+%s",b,d),c,d
end
b,c,f=j(a._left_info)
d,e,h=j(a._right_info)
elseif SwapConst.OP_AWAKEARM==a._type or SwapConst.OP_GODARM==a._type or SwapConst.OP_GODANIMAL==a._type or
SwapConst.OP_BROCHURE==a._type then
local k=function(b)
local c=b["templateId"]
local d=g.itemFactory:getRecord(c)
local e=0
if SwapConst.OP_GODARM==a._type then
e=b["upgrade_level"]
elseif SwapConst.OP_BROCHURE==a._type then
e=""
else
e=b["progress_level"]
end
local f=string.format("%s+%s",d["name"],e)
if SwapConst.OP_BROCHURE==a._type then
f=d["name"]
end
local h=ccc3(g.qualityColourConst.getColourByQualityId(d.quality))
return f,h,e
end
b,c,f=k(a._left_info)
d,e,h=k(a._right_info)
if SwapConst.OP_GODARM==a._type then
i=lang("translate_940")
elseif SwapConst.OP_BROCHURE==a._type then
i=""
end
end
a._lb_name_left:setText(b)
a._lb_name_left:setColor(c)
a._lb_name_right:setText(d)
a._lb_name_right:setColor(e)
local l=a._panel:getUIByName("Label_jinjieLevelBefore1")
local m=a._panel:getUIByName("Label_jinjieLevelAfter1")
l:setText(f)
m:setText(h)
local n=a._panel:getUIByName("Label_jinjieLevelBefore2")
local o=a._panel:getUIByName("Label_jinjieLevelAfter2")
n:setText(h)
o:setText(f)
a._lb_left_jie_name:setText(i)
a._lb_right_jie_name:setText(i)
local p=a._panel:getUIByName("Image_pointBig1")
local q=a._panel:getUIByName("Image_pointBig22")
if SwapConst.OP_BROCHURE==a._type then
p:setVisible(false)
q:setVisible(false)
else
p:setVisible(true)
q:setVisible(true)
end
local r,s=a._proxy:getShowAttrList(a._type,a._left_info,a._right_info)
if not r or not s then
return
end
local t=5
for u=1,t do
local v=r[u]
local w=true
if not v then
w=false
v={}
end
local x=a._panel:getUIByName("Label_intro"..u)
local y=a._panel:getUIByName("Image_pointSmall"..u)
local z=a._panel:getUIByName("Label_LevelBefore"..u)
local A=a._panel:getUIByName("Label_levelAfter"..u)
y:setVisible(w)
x:setText(v["name"]or"")
z:setText(v["att_before"]or"")
A:setText(v["att_after"]or"")
local B=s[u]
local C=a._panel:getUIByName("Label_word"..u)
local D=a._panel:getUIByName("Image_smallPoint"..u)
local E=a._panel:getUIByName("Label_beforeLevel"..u)
local F=a._panel:getUIByName("Label_afterLevel"..u)
local G=true
if not B then
G=false
B={}
end
D:setVisible(G)
C:setText(B["name"]or"")
E:setText(B["att_before"]or"")
F:setText(B["att_after"]or"")
end
end
function createHeroSprite(a,b,c)
if not b then
return
end
c=c or 1
local d=g.databaseManager.heroReader:getInfoById(b)
local e=d["lh_id"]
if e then
local f=g.spineSpriteManager:getLihuiSprite(e)
f:setScale(c)
return f
end
end
function createBigItemIcon(a,b)
if not b then
return
end
if a._type==SwapConst.OP_GODANIMAL then
local c=GodAnimalArmatureView:new()
local d=g.itemFactory:getRecord(b)
if(d["lh_id"])then
c:addLihui(d["lh_id"])
else
c:addArmature(d["motion_id"])
end
c:setScale(0.6)
return c
else
local e=BaseItemBigIcon:new()
e:setTemplateId(b)
local f=1
if a._type==SwapConst.OP_BROCHURE then
f=0.8
end
e:setScale(f)
return e
end
end
_B(_M,"closeHandler",143)
function createEventTable(a)
local b={}
b["Button_exit"]=function()a:closeHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function getName(a)return g.panelNameConst.swapPreviewPanel end end)
_R("game/modules/swap/component/SwapSelectAddCell",function(...) module(...,_SU"BaseListViewCell",_PS)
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
elseif g.itemConsts.ITEM_TYPE_GOD==l then
n=a._proxy:checkGodArmInFormation(k)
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
local e=a._proxy:getAddInfo()[1]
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
_R("game/modules/swap/component/SwapSelectPanel",function(...) module(...,_SU"BasePanel",_PS)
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
a._lst_add_info=a._proxy:getAddInfo()[1]
a:dataReady()
end
_B(_M,"addNoter",1459,"dataReady",2522)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_replace_SelectPanel")
a:addWidget(a._panel)
a._panel:addTouchBeginSoundMap(a:createTabSound())
a._panel:addEvent(a:createEventTable())
a.quickChooseImg=a._panel:getUIByName("Image_quickChoose")
a.tickImg=a._panel:getUIByName("Image_nike")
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
if a._proxy:getAddInfo()[2]then
b=a._proxy:getMultiSwapToDataByType(a._type)
else
b=a._proxy:getSwapToDataByType(a._type)
end
end
a._lb_tips:setVisible(#b<=0)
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
a._proxy:setAddInfo({g})
if not g then
a._proxy:setSelctId(nil)
a._cur_select_index=nil
else
a._cur_select_index=f
end
a._proxy:setCurSwapIndexes({a._cur_select_index})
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
local b=a._proxy:getAddInfo()[1]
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
if a._type==SwapConst.OP_GODANIMAL then
a._proxy:getGodAnimalRealCost()
end
if a._type==SwapConst.OP_BROCHURE then
a._proxy:getBrochureRealCost()
end
if a._call_back then
a._call_back()
end
a:close()
end
_B(_M,"createEventTable",2614,"createTabSound",1933,"getName",490) end)
_R("game/modules/swap/component/SwapSelectToCell",function(...) module(...,_SM"swap.component.SwapSelectAddCell",_PS)
SwapProxy=require("scripts.game.modules.swap.SwapProxy")
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
_callback=nil
_proxy=nil
_img_jiban=nil
_icon_type=nil
_is_jiban=nil
function dispose(a)
a._callback=nil
a._proxy=nil
a._icon_type=nil
super.dispose(a)
end
_B(_M,"ctor",944)
function updateCell(a)
a:udpateIcon()
local b=a._data["tempItemType"]
a._icon_type=b
local c=a._data["info"]
local d=a._proxy:getAddInfo()[1]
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
if g.priceTypeConst.HERO==a._icon_type then
local d=g.databaseManager.heroReader:getRowById(a._data["info"])
local e=d["name"]
local f=a._proxy:checkHeroHaveNum(a._data["info"])
if not f then
g.alertSuspend:showAlert(string.format(lang("swap_bag_not_have_hero"),e))
return
end
local h=a._proxy:checkHeroInFormation(a._data["info"])
if h then
g.alertSuspend:showAlert(string.format(lang("swap_select_formation_hero_tip"),e))
return
end
local i=a._proxy:checkHeroInParter(a._data["info"])
if i then
g.alertSuspend:showAlert(string.format(lang("swap_select_partner_hero_tip"),e))
return
end
local j=a._proxy:checkHeroInBuddy(a._data["info"])
if j then
g.alertSuspend:showAlert(string.format(lang("translate_1028"),e))
return
end
local k=a._proxy:getAddInfo()[1]
if a._proxy:checkHeroIsAwake(nil,a._data["info"])then
local l=k["htid"]
local m=g.databaseManager.heroReader:getRowById(l)
local n=m["hero_awake_open"]or 0
if n~=1 then
g.alertSuspend:showAlert(string.format(lang("translate_1112"),k:getName(),e))
return
end
end
if a._proxy:checkHeroIsAwake(k)then
local o=d["hero_awake_open"]or 0
if o~=1 then
g.alertSuspend:showAlert(string.format(lang("translate_1113"),k:getName()))
return
end
end
if a._proxy:checkHeroIsUpGold(nil,a._data["info"])then
local p=k["htid"]
local q=g.databaseManager.heroReader:getRowById(p)
local r=q["hero_gold_open"]or 0
if r~=1 then
g.alertSuspend:showAlert(string.format(lang("translate_1729"),k:getName(),e))
return
end
end
if a._proxy:checkHeroIsUpGold(k)then
local s=d["hero_gold_open"]or 0
if s~=1 then
g.alertSuspend:showAlert(string.format(lang("translate_1730"),k:getName()))
return
end
end
if a._proxy:checkHeroIsUpDarkGold(nil,a._data["info"])then
local t=k["htid"]
local u=g.databaseManager.heroReader:getRowById(t)
local v=u["hero_darkGold_open"]or 0
if v~=1 then
g.alertSuspend:showAlert(string.format(lang("translate_2357"),k:getName(),e))
return
end
end
if a._proxy:checkHeroIsUpDarkGold(k)then
local w=d["hero_darkGold_open"]or 0
if w~=1 then
g.alertSuspend:showAlert(string.format(lang("translate_2358"),k:getName()))
return
end
end
if a._proxy:checkHeroIsUpPurpleGold(nil,a._data["info"])then
local x=k["htid"]
local y=g.databaseManager.heroReader:getRowById(x)
local z=0
for A,B in ipairs(y.hero_ids)do
local C=g.databaseManager.heroReader:getRowById(B)
if C["hero_purpleGold_open"]==1 then
z=1
end
end
if z~=1 then
g.alertSuspend:showAlert(string.format(lang("translate_2692"),k:getName(),e))
return
end
end
if a._proxy:checkHeroIsUpPurpleGold(k)then
local D=0
for E,F in ipairs(d.hero_ids)do
local G=g.databaseManager.heroReader:getRowById(F)
if G["hero_purpleGold_open"]==1 then
D=1
end
end
if D~=1 then
g.alertSuspend:showAlert(string.format(lang("translate_2693"),k:getName()))
return
end
end
if a._proxy:checkHeroIsUpColorGold(nil,a._data["info"])then
local H=k["htid"]
local I=g.databaseManager.heroReader:getRowById(H)
local J=0
for K,L in ipairs(I.hero_ids)do
local M=g.databaseManager.heroReader:getRowById(L)
if M["hero_colorGold_open"]==1 and M["hero_colorGold_open2"]~=1 then
J=1
end
end
if J~=1 then
g.alertSuspend:showAlert(string.format(lang("translate_3359"),k:getName(),e))
return
end
end
if a._proxy:checkHeroIsUpColorGold(k)then
local N=0
for O,P in ipairs(d.hero_ids)do
local Q=g.databaseManager.heroReader:getRowById(P)
if Q["hero_colorGold_open"]==1 and Q["hero_colorGold_open2"]~=1 then
N=1
end
end
if N~=1 then
g.alertSuspend:showAlert(string.format(lang("translate_3360"),k:getName()))
return
end
end
if a._proxy:checkHeroIsUpTrayGold(nil,a._data["info"])then
local R=k["htid"]
local S=g.databaseManager.heroReader:getRowById(R)
local T=0
for U,V in ipairs(S.hero_ids)do
local W=g.databaseManager.heroReader:getRowById(V)
if W["hero_trayGold_open"]==1 and W["hero_trayGold_open2"]~=1 then
T=1
end
end
if T~=1 then
g.alertSuspend:showAlert(string.format(lang("translate_3736"),k:getName(),e))
return
end
end
if a._proxy:checkHeroIsUpTrayGold(k)then
local X=0
for Y,Z in ipairs(d.hero_ids)do
local aa=g.databaseManager.heroReader:getRowById(Z)
if aa["hero_trayGold_open"]==1 and aa["hero_trayGold_open2"]~=1 then
X=1
end
end
if X~=1 then
g.alertSuspend:showAlert(string.format(lang("translate_3737"),k:getName()))
return
end
end
if a._proxy:checkHeroIsUpGildGold(nil,a._data["info"])then
local ab=k["htid"]
local ac=g.databaseManager.heroReader:getRowById(ab)
local ad=0
for ae,af in ipairs(ac.hero_ids)do
local ag=g.databaseManager.heroReader:getRowById(af)
if ag["hero_gildGold_open"]==1 and ag["hero_gildGold_open2"]~=1 then
ad=1
end
end
if ad~=1 then
g.alertSuspend:showAlert(string.format(lang("translate_4248"),k:getName(),e))
return
end
end
if a._proxy:checkHeroIsUpGildGold(k)then
local ah=0
for ai,aj in ipairs(d.hero_ids)do
local ak=g.databaseManager.heroReader:getRowById(aj)
if ak["hero_gildGold_open"]==1 and ak["hero_gildGold_open2"]~=1 then
ah=1
end
end
if ah~=1 then
g.alertSuspend:showAlert(string.format(lang("translate_4249"),k:getName()))
return
end
end
if a._proxy:checkHeroIsUpIronGold(nil,a._data["info"])then
local al=k["htid"]
local am=g.databaseManager.heroReader:getRowById(al)
local an=0
for ao,ap in ipairs(am.hero_ids)do
local aq=g.databaseManager.heroReader:getRowById(ap)
if aq["hero_ironGold_open"]==1 and aq["hero_ironGold_open2"]~=1 then
an=1
end
end
if an~=1 then
g.alertSuspend:showAlert(string.format(lang("translate_4662"),k:getName(),e))
return
end
end
if a._proxy:checkHeroIsUpIronGold(k)then
local ar=0
for as,at in ipairs(d.hero_ids)do
local au=g.databaseManager.heroReader:getRowById(at)
if au["hero_ironGold_open"]==1 and au["hero_ironGold_open2"]~=1 then
ar=1
end
end
if ar~=1 then
g.alertSuspend:showAlert(string.format(lang("translate_4663"),k:getName()))
return
end
end
elseif g.priceTypeConst.ITEM==a._icon_type then
local av=g.itemFactory:getItemTypeByTid(a._data["info"])
if g.itemConsts.ITEM_TYPE_AWAKE==av or g.itemConsts.ITEM_TYPE_GOD==av or g.itemConsts.ITEM_TYPE_GOD_ANIMAL==av or
g.itemConsts.ITEM_TYPE_BROCHURE==av then
local aw=g.itemFactory:getRecord(a._data["info"])
name=aw["name"]
if g.itemConsts.ITEM_TYPE_AWAKE==av then
local ax=a._proxy:checkItemHaveNum(a._data["info"])
if not ax then
g.alertSuspend:showAlert(lang("swap_bag_not_have_awake"))
return
end
elseif g.itemConsts.ITEM_TYPE_BROCHURE==av then
local ay=a._proxy:getAllBrochureIds(a._data["info"])
local az=0
for aA=1,#ay do
local aB=ay[aA]
az=az+g.mainData.bagData:getNumByTempId(aB)
end
if az<=0 then
g.alertSuspend:showAlert(lang("translate_1427"))
return
end
elseif g.itemConsts.ITEM_TYPE_GOD_ANIMAL==av then
local aC=a._proxy:getAllGodArmIds(a._data["info"])
local aD=0
for aE=1,#aC do
local aF=aC[aE]
aD=aD+g.mainData.bagData:getNumByTempId(aF)
end
if aD<=0 then
g.alertSuspend:showAlert(lang("translate_1305"))
return
end
end
if g.itemConsts.ITEM_TYPE_AWAKE==av then
local aG=a._proxy:getAddInfo()[1]
if a._proxy:checkArmIsUpGold(nil,a._data["info"])then
local aH=aG["dbItem"]["id"]
local aI=aG["dbItem"]["gold_open"]or 0
if aI~=1 then
g.alertSuspend:showAlert(string.format(lang("translate_1729"),aG["dbItem"]["name"],name))
return
end
end
if a._proxy:checkArmIsUpGold(aG)then
local aJ=g.itemFactory:getRecord(a._data["info"])
local aK=aJ["gold_open"]or 0
if aK~=1 then
g.alertSuspend:showAlert(string.format(lang("translate_1781"),aJ["name"]))
return
end
end
end
local aL=false
if g.itemConsts.ITEM_TYPE_GOD_ANIMAL==av then
aL=a._proxy:checkGodAnimalInFormation(a._data["info"])
elseif g.itemConsts.ITEM_TYPE_BROCHURE==av then
aL=a._proxy:checkBrochureInFormation(a._data["info"])
elseif g.itemConsts.ITEM_TYPE_GOD==av then
aL=a._proxy:checkGodArmInFormation(a._data["info"])
else
aL=a._proxy:checkItemInFormation(a._data["info"])
end
if aL then
if g.itemConsts.ITEM_TYPE_GOD==av then
g.alertSuspend:showAlert(string.format(lang("translate_942"),name))
elseif g.itemConsts.ITEM_TYPE_GOD_ANIMAL==av then
g.alertSuspend:showAlert(string.format(lang("translate_1306"),name))
elseif g.itemConsts.ITEM_TYPE_BROCHURE==av then
g.alertSuspend:showAlert(string.format(lang("translate_1428"),name))
else
g.alertSuspend:showAlert(string.format(lang("swap_select_formation_awake_tip"),name))
end
return
end
end
end
AudioEngine.playEffectByID(g.soundConst.SOUND_SELECTED)
local aM=nil
if not a._isSelect then
aM=true
end
a:updateSelect(aM)
local aN={}
aN["select"]=a._isSelect
aN["info"]=a._data["info"]
aN["index"]=a._index
sendNotification(g.noteConst.NOTE_SWAP_SELECT,aN)
end
end end)
