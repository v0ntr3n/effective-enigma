local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/heroSoulJade/SoulStoneChoosePanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"dispose",224,"ctor",3264)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hunyu_auto_choose")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.image_attr_dian1=a.panel:getUIByName("Image_attr_dian1")
a.image_attr_dian2=a.panel:getUIByName("Image_attr_dian2")
a.selected_1=true
a.selected_2=false
a.image_attr_dian1:setVisible(a.selected_1)
a.image_attr_dian2:setVisible(a.selected_2)
end
_B(_M,"_confirmHandler",4176,"startWash",2299,"_cancelHandler",143,"_selectedHandler_1",4764,"_selectedHandler_2",4765,"createEventTable",5893,"createTabSound",5109)
function getName(a)return g.panelNameConst.soulJadeChoosePanel end end)
_R("game/modules/heroSoulJade/SoulStoneConst",function(...) module(...,const)
COLOR_STRING={
[1]=lang("translate_3678"),
[2]=lang("translate_3679"),
[3]=lang("translate_3680"),
[4]=lang("translate_3681"),
[5]=lang("translate_3682"),
[6]=lang("translate_3683"),
[7]=lang("translate_3684"),
}
QUALITY_COLOR={
[1]=lang("quality_1"),
[2]=lang("quality_2"),
[3]=lang("ui_1080"),
[4]=lang("ui_1081"),
[5]=lang("ui_2358"),
[6]=lang("ui_2359"),
[7]=lang("ui_3331"),
[8]=lang("ui_3892"),
[9]=lang("ui_4094"),
[10]=lang("translate_3686"),
}
COLOR_TAB={
[1]={0xFF,0xFF,0xFF},
[2]={0x42,0xCD,0x46},
[3]={0x25,0xa5,0xEF},
[4]={0xD7,0x38,0xEE},
[5]={0xFD,0x6C,0x1D},
[6]={0xF1,0x2f,0x0E},
[7]={0xff,0xf6,0x0c}
}
COLOR_TAB_STR={
[1]="ffffff",
[2]="42cd46",
[3]="25a5ef",
[4]="d738ee",
[5]="fd6c1d",
[6]="f12f0e",
[7]="fff60c"
} end)
_R("game/modules/heroSoulJade/SoulStoneMainPanel",function(...) module(...,_SU"BasePanel",_PS)SoulStoneInfoUIAdapter=_RM"heroSoulJade.component.SoulStoneInfoUIAdapter"SoulStoneStrengthUIAdapter=_RM"heroSoulJade.component.SoulStoneStrengthUIAdapter"SoulStoneSuccinctUIAdapter=_RM"heroSoulJade.component.SoulStoneSuccinctUIAdapter"SoulStoneNurseUIAdapter=_RM"heroSoulJade.component.SoulStoneNurseUIAdapter"SoulStoneNingUIAdapter=_RM"heroSoulJade.component.SoulStoneNingUIAdapter"SoulStoneSoulPowUIAdapter=_RM"heroSoulJade.component.SoulStoneSoulPowUIAdapter"ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"TabButtonList=require"ui.TabButtonList"CircularQueue=require"lib.CircularQueue"SoulStoneProxy=_RM"heroSoulJade.SoulStoneProxy"FormationUtil=_RM"heroFormation.FormationUtil"SoulStoneItemBigIcon=_RM"heroSoulJade.component.SoulStoneItemBigIcon"HeroConst=_RC"HeroConst"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"PAGE_INFO=1 PAGE_STRENGTH=2 PAGE_SUCCINCT=3 PAGE_SOUL=4 PAGE_NING=5 PAGE_SOULPOW=6 page=nil TYPE_DEFAULT=0 TYPE_FORMATION=1 type=nil QUALITY_NINGHUN_LIMIT=4 adapterMap={}adapterMap[PAGE_INFO]=SoulStoneInfoUIAdapter adapterMap[PAGE_STRENGTH]=SoulStoneStrengthUIAdapter adapterMap[PAGE_SUCCINCT]=SoulStoneSuccinctUIAdapter adapterMap[PAGE_SOUL]=SoulStoneNurseUIAdapter adapterMap[PAGE_NING]=SoulStoneNingUIAdapter adapterMap[PAGE_SOULPOW]=SoulStoneSoulPowUIAdapter resourcesUIMap={}resourcesUIMap[PAGE_INFO]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_STRENGTH]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_SUCCINCT]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_SOUL]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_NING]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}resourcesUIMap[PAGE_SOULPOW]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}currentAdapterClass=nil adapterInsMap=nil itemList=nil item_index=nil is_can_operate=nil is_item_levelUp=nil
_B(_M,"upToTopLayer",3699,"ctor",6455,"dataReady",3036)
function initLayout(a)a.panel=g.baseJsonUI:new"UI_hunyu_main"a:addWidget(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.label_name=a.panel:getUIByName"Label_name"a.label_owner=a.panel:getUIByName"Label_owner"a.label_type=a.panel:getUIByName"Label_type"g.util.addLabelStrokeHex(a.label_type,"000000")a.image_typeBg=a.panel:getUIByName"Image_typeBg"a.image_typeBg:setVisible(false)a.label_grade=a.panel:getUIByName"Label_gradeNum"a.label_grade:setVisible(false)a.panel_cover_tab=a.panel:getUIByName"Panel_cover_tab"a.panel_cover_tab:setVisible(false)a.button_change=a.panel:getUIByName"Button_change"a.button_discharge=a.panel:getUIByName"Button_discharge"a.panel_icon=a.panel:getUIByName"Panel_icon"a.image_red=a.panel:getUIByName"Image_red"a._btn_preview=a.panel:getUIByName"Button_49"a:initItemList()a._btn_wash=a.panel:getUIByName"Button_xilianshuxing"a._label_hunshi=a.panel:getUIByName"Label_hunshi_num"a._effect_util=ArmSucessEffectUtil:new()a._effect_util:regPanel(a.panel)local b=a.panel:getUIByName"Button_label2"a._reinforceRedPoint=a:_creatRedPoint(b)local c=a.panel:getUIByName"Button_label3"a._refineRedPoint=a:_creatRedPoint(c)local d=a.panel:getUIByName"Button_label4"a._nurseRedPoint=a:_creatRedPoint(d)local e=a.panel:getUIByName"Button_label6"a._soulPowRedPoint=a:_creatRedPoint(e)end
_B(_M,"initItemList",6239,"createTabSound",4108)
function createEventTable(a)local b={}b.Button_back=function()a:closeHandler()end b.Button_change=function()a:onButtonChange()end b.Button_discharge=function()a:onButtonDischarge()end b.Button_xilianshuxing=function()a:onButtonWash()end b.Button_explain=function()g.moduleManager.open(g.panelNameConst.introductionPanel,126)end b.Button_49=function()g.moduleManager.open(g.panelNameConst.soulJadePreviewPanel)end return b end
function addNoter(a)regNotification(g.noteConst.HERO_ADD_HUNYU_OK,a.closeHandler,a)regNotification(g.noteConst.HERO_REMOVE_HUNYU_OK,a.closeHandler,a)regNotification(g.noteConst.HERO_TRANSFER_HUNYU_OK,a.closeHandler,a)regNotification(g.noteConst.HUNYU_REINFORCE_OK,a.onReinforceOk,a)regNotification(g.noteConst.HUNYU_ADVANCED_OK,a.onAdvanceOk,a)regNotification(g.noteConst.HUNYU_WASH_UPDATE,a.checkWashPoint,a)end
_B(_M,"onReinforceOk",122)
function removeNoter(a)removeNotification(g.noteConst.HERO_ADD_HUNYU_OK,a)removeNotification(g.noteConst.HERO_REMOVE_HUNYU_OK,a)removeNotification(g.noteConst.HERO_TRANSFER_HUNYU_OK,a)removeNotification(g.noteConst.HUNYU_REINFORCE_OK,a)removeNotification(g.noteConst.HUNYU_ADVANCED_OK,a)removeNotification(g.noteConst.HUNYU_WASH_UPDATE,a)end
_B(_M,"closeHandler",143,"onAdvanceOk",2538)
function changeItem(a)local b if a.item then b=a.item.formationPos end a.item=a.queue.currentItem.value if a.item.formationPos~=b then local c=a.item:getHeroInfo()if c then g.alertSuspend:showAlert(string.format(lang"translate_4178",c:getName()))end end a:setItem()if a.currentAdapterPage==PAGE_SUCCINCT and a.item.dbItem.if_progress==0 then a:showUIAdapter(PAGE_INFO)a:addResourceUI(PAGE_INFO)a.tabButtons:setDefaultSelect(a.btnList[1])else if a.uiAdapter then a.uiAdapter:update(a.item)end end a:setTabBtnListVisible()end
function onButtonChange(a)sendNotification(g.noteConst.HUNYU_AUTOWASH_STOP)if a.type==TYPE_FORMATION then local b=a.item:getHeroInfo()if b then local c,d=FormationUtil:getToFitSoulJade(a.item.formationPos)if#c>0 or#d then local e={}e.formationPos=a.item.formationPos e.pos=1 e.bagItems=c e.heroItems=d g.moduleManager.open(g.panelNameConst.soulJadeSelectPanel,e)a:closeHandler()else g.alertSuspend:showAlert(lang"translate_3676")end end end end
function onButtonDischarge(a)if a.type==TYPE_FORMATION then sendNotification(g.noteConst.HUNYU_AUTOWASH_STOP)a.proxy:sendRemoveSoulStone(a.item.formationPos,a.item.yanWuPos)end end
function onButtonWash(a)g.moduleManager.open(g.panelNameConst.soulJadeWashPanel)end
_B(_M,"showUI",2109,"showUIAdapter",5010,"getUIAdapter",6692,"setItem",7865,"addYanWuBg",7209,"setPage",2913,"initTabButtons",8173,"_checkRedPoint",7483,"checkWashPoint",3073)
function _tabBtnsHandler(a,b)sendNotification(g.noteConst.HUNYU_AUTOWASH_STOP)a:showUIAdapter(b)a:addResourceUI(b)a._btn_wash:setVisible(b==3)end
function setTabBtnListVisible(a)a.tabButtons:resetBtnVisible()local b={}if a.type==TYPE_DEFAULT then end b[PAGE_NING]=true if a.is_other_view then b[PAGE_STRENGTH]=true b[PAGE_SUCCINCT]=true b[PAGE_SOUL]=true b[PAGE_NING]=true b[PAGE_SOULPOW]=true end if next(b)then a.tabButtons:setBtnVisible(b)end a._btn_preview:setVisible(not a.is_other_view)end
_B(_M,"addResourceUI",4511)
function getName(a)return g.panelNameConst.soulJadeMainPanel end
_B(_M,"clear",6190,"playAdvanceEffect",2050,"playAdvanceSucessEffect",3536,"createArmature",3142,"_creatRedPoint",5973) end)
_R("game/modules/heroSoulJade/SoulStoneProxy",function(...) module(...,_SC"BaseProxy",_PS)SpiritUtil=_RM"heroSpirit.SpiritUtil"AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"FormationTipUtil=_RM"heroFormation.FormationTipUtil"BagConsts=_RM"bag.BagConst.BagConsts"_ins=nil
_B(_M,"ins",951)
function ctor(a)super.ctor(a)a._isFirst=true end
_B(_M,"isEquiped",5530)
function sendAddHunShi(a,b,c,d)local e=g.mainData.heroFormationData:getSoulJadeInfo(b)local f=e:getItem(c)if f then if g.mainData.bagData:checkBagIsFullByTid(f.dbItem.id)then return end end g.network:sendMsg(g.netConst.CS_SOULJADE_ADD,function(e,f)a:onAddHunShi(e,f,b,c,d)end,{b,d.id})end
function onAddHunShi(a,b,c,d,e,f)local h=g.mainData.heroFormationData:getHeroInfo(d)local i=AttrCalculateUtil:getShowAttrMap(h)local j=g.mainData.heroFormationData:getSoulJadeInfo(d)j:addItem(f,e)local k=FormationTipUtil:getHeroAttrChange(i,h)g.tipsManager:showAttributeChangeTips{attr=k,gap=-50}FormationTipUtil:showFcTip()local l={}l[e]=f sendNotification(g.noteConst.HERO_ADD_HUNYU_OK,l)end
function sendRemoveSoulStone(a,b,c)local d=g.mainData.heroFormationData:getSoulJadeInfo(b)local e=d:getItem(c)if e and e:haveYanWuSouls()and g.mainData.bagData:bagIsFullByBagType(BagConsts.BAG_SOUL_STONE)then return end g.network:sendMsg(g.netConst.CS_SOULJADE_REMOVE,function(d,e)a:onRemoveSoulStone(d,e,b,c)end,{b})end
function onRemoveSoulStone(a,b,c,d,e)local f=g.mainData.heroFormationData:getHeroInfo(d)local h=AttrCalculateUtil:getShowAttrMap(f)local i=g.mainData.heroFormationData:getSoulJadeInfo(d)local j=i:getItem(1)i:removeItem(1)local k=FormationTipUtil:getHeroAttrChange(h,f)g.tipsManager:showAttributeChangeTips{attr=k,gap=-50}FormationTipUtil:showFcTip()sendNotification(g.noteConst.HERO_REMOVE_HUNYU_OK,d)end
function sendTransferSoulStone(a,b,c)local d=g.mainData.heroFormationData:getSoulJadeInfo(c)local e=d:getItem(1)if e then if g.mainData.bagData:checkBagIsFullByTid(e.dbItem.id)then return end end g.network:sendMsg(g.netConst.CS_SOULJADE_TRANSFER,function(d,e)a:onTransferYanWu(d,e,b,c)end,{b,c})end
function onTransferYanWu(a,b,c,d,e)local f=g.mainData.heroFormationData:getHeroInfo(e)local h=AttrCalculateUtil:getShowAttrMap(f)local i=g.mainData.heroFormationData:getSoulJadeInfo(d)local j=g.mainData.heroFormationData:getSoulJadeInfo(e)local k=i:getItem(1)i:removeItem(1)j:addItem(k,1)local l=FormationTipUtil:getHeroAttrChange(h,f)g.tipsManager:showAttributeChangeTips{attr=l,gap=-50}FormationTipUtil:showFcTip()local m={}m[1]=k sendNotification(g.noteConst.HERO_TRANSFER_HUNYU_OK,m)end
function sendReinforceYanWu(a,b,c)if not a:checkCanProgressSoulStone(b,true)then return end if b:isReinforceLimit()then g.alertSuspend:showAlert(lang"hero_spirit_12")return end g.network:sendMsg(g.netConst.CS_SOULJADE_UPGRADE,function(d,e)a:onReinforceSoulStone(d,e,b,c)end,{b.id})end
function onReinforceSoulStone(a,b,c,d,e)local f=g.databaseManager.hunyuInfoReader:getAdvanceCoin(d.templateId,d.reinforce_level)g.spendManager:spendByInfo(g.priceTypeConst.COPPER,f)local h=false local i,j=nil,nil if d.formationPos and d.formationPos~=0 then h=true end if h then i=g.mainData.heroFormationData:getHeroInfo(d.formationPos)j=AttrCalculateUtil:getShowAttrMap(i)end d:setReinforceLevel(d.reinforce_level+1)if h then local k=g.mainData.heroFormationData:getSoulJadeInfo(d.formationPos)k:setCalculateFlag()end if i then local l=FormationTipUtil:getHeroAttrChange(j,i)g.tipsManager:showAttributeChangeTips{attr=l,gap=-50}FormationTipUtil:showFcTip()end local m={}m.item=d if e then e()end sendNotification(g.noteConst.HUNYU_REINFORCE_OK,m)end
function soulStoneXiLian(a,b,c)if not a:checkWashSoulStone(b,true)then return end g.network:sendMsg(g.netConst.CS_SOULJADE_WASH,function(d,e)a:onXiLian(d,b,c)end,{b.id},c~=nil)end
function onXiLian(a,b,c,d)local e=false local f,h=nil,nil if c.formationPos and c.formationPos~=0 then e=true end if e then f=g.mainData.heroFormationData:getHeroInfo(c.formationPos)end c:setWashAttr(b.wash_attr)if e then g.mainData.heroFormationData:calSoulJadePow(c.soul_jade_qi,b.soul_jade_qi)end c.soul_jade_qi=b.soul_jade_qi local i=clone(c.halo_arr)local j=clone(b.halo_attr)a:showHaloTips(i,j)c:setHaloAttr(b.halo_attr)c:addWashNum()if e then local k=g.mainData.heroFormationData:getSoulJadeInfo(c.formationPos)k:setCalculateFlag()end if f then FormationTipUtil:showFcTip()end if type(d)=="function"then d()end sendNotification(g.noteConst.HUNYU_WASH_UPDATE)end
_B(_M,"showHaloTips",7778)
function lockXiLianField(a,b,c,d)local e=b:getWashIndex(c)g.network:sendMsg(g.netConst.CS_SOULJADE_WASH_LOCK,function(e,f)if e=="ok"then a:onLockFunc(b,c,d)end end,{b.id,e})end
function onLockFunc(a,b,c,d)b:setWashLockState(c,true)if type(d)=="function"then d()end sendNotification(g.noteConst.HUNYU_WASH_UPDATE,{curIndex=c})end
function unlockXiLianField(a,b,c,d)local e=b:getWashIndex(c)g.network:sendMsg(g.netConst.CS_SOULJADE_WASH_UNLOCK,function(e,f)if e=="ok"then a:onUnlockFunc(b,c,d)end end,{b.id,e})end
function onUnlockFunc(a,b,c,d)b:setWashLockState(c,false)if type(d)=="function"then d()end sendNotification(g.noteConst.HUNYU_WASH_UPDATE,{curIndex=c})end
function soulStoneStar(a,b,c)if not a:checkCanRefineSoulStone(b,true)then return end g.network:sendMsg(g.netConst.CS_SOULJADE_STAR,function(d,e)a:onSoulStar(d,b,c)end,{b.id})end
function onSoulStar(a,b,c,d)local e=clone(c)c:setReinforce_level(b.star)local f=c g.moduleManager.open(g.panelNameConst.soulJadeNurseSuccessPanel,{before_item=e,after_item=f})if type(d)=="function"then d()end sendNotification(g.noteConst.HUNYU_SOUL_YANGHUN)end
_B(_M,"composeArm",4820,"onComposeArm",5442)
function directWash(a,b,c,d,e,f)g.network:sendMsg(g.netConst.CS_SOULJADE_DIRECT_WASH,function(c,d)a:onXiLian(c,b,f)end,{b.id,c,d,e})end
function soulPowUp(a,b,c)g.network:sendMsg(g.netConst.CS_SOULJADE_SOULPOW_WASH,function(d,e)a:onSoulPowUp(b,c)end)end
function onSoulPowUp(a,b,c)g.mainData.heroFormationData:addSoulJadePowGift(c)g.moduleManager.open(g.panelNameConst.soulJadeSoulPowSuccessPanel,{item=b})b:setSoulPowGift(c)if b.formationPos and b.formationPos~=0 then local d=g.mainData.heroFormationData:getSoulJadeInfo(b.formationPos)d:setCalculateFlag()end sendNotification(g.noteConst.HUNYU_SOUL_SOULPOW)end
function composeArmMethodName(a)return"exchange.composeSoulJade"end
_B(_M,"resetAdvanceCostItems",208)
function getHunShiMaterialNum(a,b,c,d)if not b then return 0 end if d then a:resetAdvanceCostItems()else if not a._advance_cost_items then a:resetAdvanceCostItems()end end local e=a._advance_cost_items[b]local f=g.itemFactory:getItemTypeByTid(b)if g.itemConsts.ITEM_TYPE_NORMAL==f or g.itemConsts.ITEM_TYPE_SOUL_JADE_FRAGMENT==f then local h=g.mainData.bagData:getNumByTempId(b)if not e then e=h end a._advance_cost_items[b]=math.min(h,e)return a._advance_cost_items[b]end local i=g.mainData.bagData:getItemByTempId(b)if not i then return 0 end local j=0 for k,l in pairs(i)do local m=l.reinforce_level local n=l.progress_level local o=l.dbItem.id local p=true if c and c.id==l.id then p=false end if p then local q=l.dbItem.if_exp if 0==tonumber(q)then local r=l:isReinforced()local s=l:isProgressed()if r or s then p=false end end end if p then j=j+1 end end if not e then e=j end a._advance_cost_items[b]=math.min(e,j)return a._advance_cost_items[b]end
_B(_M,"getProgressMaxLevel",712,"getMaxLevel",711)
function checkCanProgressSoulStone(a,b,c)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_235,c)then return false end if b:getReinforceLeveMax()=="max"then return false end local d=b.templateId local e=b.reinforce_level local f=g.databaseManager.hunyuInfoReader:getAdvanceCoin(d,e)local h=g.databaseManager.hunyuInfoReader:getAdvanceItems(d,e)if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f,c)then return false end for i,j in pairs(h)do local k=a:getHunShiMaterialNum(j.id,b,true)if k<j.num then if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=j.id})end return false end end return true end
function checkWashSoulStone(a,b,c)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_235,c)then return false end local d=b.templateId local e=0 for f,h in ipairs(b.washAttr)do if h and h.attr_lock then e=e+1 end end local i,j=g.databaseManager.hunyuInfoReader:getSuccinctCost(d)for k,l in pairs(i)do local m=a:getHunShiMaterialNum(l[2],b,true)if m<l[3]then if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=l[2]})end return false end end if e>0 then for n,o in pairs(j)do local p=a:getHunShiMaterialNum(o[2],b,true)if p<o[3]*e then if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=o[2]})end return false end end end return true end
function checkCanRefineSoulStone(a,b,c)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_235,c)then return false end if b:getProgressLevelMax()=="max"then return false end local d=b.templateId local e=b.progress_level local f=g.databaseManager.hunyuInfoReader:getAdvanceProgressCoin(d,e)local h=g.databaseManager.hunyuInfoReader:getAdvanceProgressItems(d,e)if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.COPPER,f,c)then return false end for i,j in pairs(h)do local k=a:getHunShiMaterialNum(j.id,b,true)if k<j.num then if c then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=j.id})end return false end end return true end
_B(_M,"checkCanAddSoulStone",102)
function checkDirectWashSoulStone(a,b,c)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_235,c)then return false end if not a._isFirst then return false end local d=false local e=g.databaseManager.hunyuSoulPowReader:getRowById(1)local f=e.soul_quality_affix local h=f[#f]local i=b._washQualityData local j={}for k,l in ipairs(i)do if d then break end if l.isOpen then for m,n in pairs(f)do if d then break end local o=l.att_quality or 0 if o<n and not d then if not j[n]then local p=0 for q,r in pairs(i)do if r.isOpen and r.att_quality and r.att_quality>=n then p=p+1 end end j[n]=p end local s=j[n]local t=e["soul_quality_cost"..n][s+1]local u=g.mainData.bagData:getNumByTempId(t[3])if u>=t[4]then d=true break end end end end end return d end
function checkSoulPowUpSoulStone(a,b)if not g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_235,isShowTips)then return false end local c=false local d=g.mainData.heroFormationData:getSoulJadePowGift()local e=g.databaseManager.hunyuSoulGiftReader:getAllIds()local f={}for h,i in ipairs(e)do f[h]=g.databaseManager.hunyuSoulGiftReader:getRowById(i)end local j=#d local k=g.mainData.heroFormationData:getAllSoulJadeSoulPow()if#d==#f then return false end local l=j+1 local m=g.databaseManager.hunyuSoulGiftReader:getRowById(l).hunli_num if m>k then return false end local n=g.databaseManager.hunyuSoulGiftReader:getRowById(l).soulgift_costid local o=g.databaseManager.hunyuSoulGiftReader:getRowById(l).soulgift_costnum for p,q in pairs(n)do local r=g.mainData.bagData:getNumByTempId(q)if r<o[p]then return false else c=true end end return c end
function setFirstState(a,b)a._isFirst=not not b end
function openSlotByItem(a,b,c,d)g.network:sendMsg(g.netConst.CS_SOULJADE_WASH_UNLOCK_BY_ITEM,function(a,c)b.item_unlock=a.item_unlock b:setWashAttr(a.wash_attr)if type(d)=="function"then d()end sendNotification(g.noteConst.HUNYU_WASH_UPDATE)end,{b.id,c})end end)
_R("game/modules/heroSoulJade/SoulStoneSelectItem",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
SoulStoneProxy=_RM"heroSoulJade.SoulStoneProxy"
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
formationPos=nil
pos=nil
_B(_M,"ctor",4213)
function initLayout(a)
local b=g.baseJsonUI:new("UI_hunyu_chooseitem")
b:addEvent(a:createEventTable())
b:addTouchBeginSoundMap(a:createTabSound())
a:addChild(b)
a.label_name=b:getUIByName("Label_name")
a.label_level=b:getUIByName("Label_level")
a.label_hero=b:getUIByName("Label_hero")
a.label_quality=b:getUIByName("Label_pinzhi")
a.image_bg=b:getUIByName("Image_bg")
a.image_frame=b:getUIByName("Image_frame")
a.button_equip=b:getUIByName("Button_equip")
a.button_equip:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.image_frame:setTouchEnabled(true)
end
_B(_M,"createEventTable",4196,"createTabSound",1319)
function onTouchIcon(a)
g.moduleManager.open(g.panelNameConst.soulJadeMainPanel,{item=a.item,["type"]=0,["is_other_view"]=true})
end
_B(_M,"addItemHandler",5741,"addProgressLevelStar",6366,"setData",7852,"addIcon",5707,"addAttr",3627,"createAttribute",6882,"createLabel",7671,"dispose",2,"createInstance",239) end)
_R("game/modules/heroSoulJade/SoulStoneSelectPanel",function(...) module(...,_SU"BasePanel",_PS)
SoulStoneUtil=_RM"heroSoulJade.SoulStoneUtil"
SoulStoneSelectItem=_RM"heroSoulJade.SoulStoneSelectItem"
ArmSelectTitleItem=_RM"arm.ArmSelectTitleItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ListViewWithTitleLineAdapter=_RU"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"
ListViewTitleDto=_RS"ListViewTitleDto"
cellClass=nil
cellHeight=nil
titleCellHeight=30
_B(_M,"ctor",6695)
function regNote(a)
regNotification(g.noteConst.HERO_ADD_HUNYU_OK,a.close,a)
regNotification(g.noteConst.HERO_TRANSFER_HUNYU_OK,a.close,a)
end
function removeNote(a)
removeNotification(g.noteConst.HERO_ADD_HUNYU_OK,a)
removeNotification(g.noteConst.HERO_TRANSFER_HUNYU_OK,a)
end
_B(_M,"initLayout",7425,"cellCreater",6090,"getBagItems",3499,"getItems",7847,"createEventTable",2649,"createTabSound",1325,"onCheckBox",4773,"dispose",166)
function getName(a)return g.panelNameConst.soulJadeSelectPanel end end)
_R("game/modules/heroSoulJade/SoulStoneUtil",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"sortItem",7618,"sortItem2",7131,"isBrochureCanToGoldRedP",2181)
function getStateRankData(a,b)
local c={}
if b["dbItem"]["quality"]==g.itemQualityConst.ITEN_QUALITY_ORANGE then
c["rank_limit"]=g.mainData.userdata.currentConfig["brochure_red_number"]
c["cost_item"]=b["dbItem"]["red_cost"]
c["cost_num"]=b["dbItem"]["red_cost_num"]
c["cost_coin_num"]=b["dbItem"]["red_cost_coin_num"][b.red_rank+1]
c["rank"]=b.red_rank
c["rank_index"]=b.red_rank*c["rank_limit"][2]
c["level"]=b.red_level
c["flag"]=1
elseif b["dbItem"]["quality"]==g.itemQualityConst.ITEN_QUALITY_RED then
c["rank_limit"]=g.mainData.userdata.currentConfig["brochure_gold_number"]
c["cost_item"]=b["dbItem"]["gold_cost"]
c["cost_num"]=b["dbItem"]["gold_cost_num"]
c["cost_coin_num"]=b["dbItem"]["gold_cost_coin_num"][b.gold_rank+1]
c["rank"]=b.gold_rank
c["rank_index"]=b.gold_rank*c["rank_limit"][2]
c["level"]=b.gold_level
c["flag"]=2
elseif b["dbItem"]["quality"]==g.itemQualityConst.ITEN_QUALITY_GOLD then
c["level"]=0
c["rank"]=0
c["flag"]=3
elseif b["dbItem"]["quality"]==g.itemQualityConst.ITEN_QUALITY_DARK_GOLD then
c["level"]=b.darkGold_level
c["rank"]=b.darkGold_rank
c["flag"]=4
end
return c
end
_B(_M,"getIsCanUpgrade",7387,"isBrochureCanToRedGold",8320,"getAttr",8198,"getColorGoldAttr",8100,"_addValue",2891) end)
_R("game/modules/heroSoulJade/bag/BagSoulStoneCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ArmConst=_RC"ArmConst"
SoulStoneItemIcon=_RS"itemIcon.SoulStoneItemIcon"
_data=nil
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_hunyu_bag_hunshi")
a.panel_attr=a.panel:getUIByName("Panel_attribute")
a.img_icon=a.panel:getUIByName("Image_icon")
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_level=a.panel:getUIByName("Label_level")
a.lb_owner=a.panel:getUIByName("Label_tips")
a.lb_breakLevel=a.panel:getUIByName("Label_pinzhi")
a.img_icon:setVisible(false)
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"setData",7941,"addAttrPanel",3691,"addItemIcon",7350)
function iconSelected(a,b,c)
if c==TOUCH_EVENT_ENDED then
AudioEngine.playEffectByID(g.soundConst.SOUND_CHAT_SEND_BTN)
g.moduleManager.open(g.panelNameConst.soulJadeMainPanel,{item=a._data})
end
end
_B(_M,"clearAttrPanel",1548,"createAttribute",7234,"createLabel",7738,"setSelected",2,"cancelSelected",2) end)
_R("game/modules/heroSoulJade/bag/BagSoulStoneFragmentCell",function(...) module(...,_SU"BaseListViewCell",_PS)
BagCounsellorArmProxy=_RM"heroSoulJade.SoulStoneProxy"
BagConsts=_RM"bag.BagConst.BagConsts"
_data=nil
function ctor(a)
super.ctor(a)
a.proxy=BagCounsellorArmProxy:ins()
a.panel=g.baseJsonUI:new("UI_hunyu_beibao_hunjing")
a.img_icon=a.panel:getUIByName("Image_item")
a.img_icon:setTouchEnabled(true)
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_notenough=a.panel:getUIByName("Label_tips")
a.lb_num=a.panel:getUIByName("Label_num")
a.bt_show=a.panel:getUIByName("Button_show")
a.lb_count=a.panel:getUIByName("Label_count")
a.lb_tishi=a.panel:getUIByName("Label_tishi")
a.bt_show:enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
a.lb_num:setColor(ccc3(0xff,0xff,0xff))
a.lb_count:setColor(ccc3(0xbf,0xa2,0x75))
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addEvent(a:createEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",7818,"addArmature",1896,"removeArmature",2235,"createArmature",4933,"composeStatus",7796,"createEvent",5062,"createTabSound",1971,"btCallBack",5737)
function compose(a,b)
if a:checkHasSoulStone()then
g.alertSuspend:showAlert(lang("translate_4185"))
else
a.proxy:composeArm(a._data.templateId,b,a._data.dbItem.composit_id)
end
end
function checkHasSoulStone(a)
local b=a._data.dbItem.composit_id
for c,d in pairs(g.mainData.bagData.bagSoulJadeMap)do
if b==d.templateId then
return true
end
end
local e=g.mainData.heroFormationData:getAllSoulJade()
for f,h in pairs(e)do
if b==h.templateId then
return true
end
end
return false
end
_B(_M,"go",2927,"addItemIcon",7191,"setSelected",2,"cancelSelected",2) end)
_R("game/modules/heroSoulJade/bag/BagSoulStonePanel",function(...) module(...,_SM"bag.BaseBagPanel",_PS)
BagSoulStoneProxy=_RM"heroSoulJade.bag.BagSoulStoneProxy"
BagSoulStoneCell=_RM"heroSoulJade.bag.BagSoulStoneCell"
BagSoulStoneFragmentCell=_RM"heroSoulJade.bag.BagSoulStoneFragmentCell"
armFlag=nil
armFragmentFlag=nil
_B(_M,"ctor",6044)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hunyu_bag")
a:addWidget(a.panel)
a.listview=a.panel:getUIByName("ListView_hunshi")
a.listview2=a.panel:getUIByName("ListView_hunjing")
a.btnEquipment=a.panel:getUIByName("Button_hunshi")
a.btnFragment=a.panel:getUIByName("Button_hunjing")
a.bt_refinery=a.panel:getUIByName("Button_refinery")
a.bt_refinery:enableTitleStroke(ccc3(0x5c,0x33,0x22),1,true)
a.bt_refinery:setTitleOffsetPosition(ccp(20,0))
a._bt_refinery_posX=a.bt_refinery:getPositionX()
a:setBlackBg()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:panelReady()
a:change_bt()
end
_B(_M,"change_bt",798,"createTabEvent",6206,"createTabSound",3353,"initOthers",4844,"onButtonCompose",6662,"initListView",5990,"regNote",226,"removeNote",227)
function initBtnInfo(a)
a.btnEquipment:setTitleText(lang("ui_4713"))
a.btnEquipment:setTag(BagConsts.BUTTONSOULJADE)
a.btnFragment:setTitleText(lang("ui_4716"))
a.btnFragment:setTag(BagConsts.BUTTONSOULJADEFRAGMENT)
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
_B(_M,"changeSelectedBt",4165,"updateGridStatus",2)
function updateRedPoint(a)
local b=g.mainData.bagData:checkSoulJadeFragmentPoint()
if a.redIcon==nil and b then
a.redIcon=a:createRedIcon()
a.btnFragment:addChild(a.redIcon)
a.redIcon:setPositionX(a.redIcon:getPositionX()+53)
a.redIcon:setPositionY(a.redIcon:getPositionY()+15)
elseif a.redIcon and b==false then
a.redIcon:removeFromParentAndCleanup(true)
a.redIcon=nil
end
end
function onBtnCallback(a)
local b=a.tabButtons.currentBtn:getTag()
if b==BagConsts.BUTTONSOULJADEFRAGMENT then
a.bt_refinery:setVisible(false)
a.listview:setVisible(false)
a.listview2:setVisible(true)
else
a.bt_refinery:setVisible(false)
a.listview:setVisible(true)
a.listview2:setVisible(false)
end
a:updateRedPoint()
if b==BagConsts.BUTTONSOULJADE then
a._listViewAdapter:resetData(a:updateData())
a.armFlag=false
a:_startMotion()
elseif b==BagConsts.BUTTONSOULJADEFRAGMENT then
a._listViewAdapter2:resetData(a:updateData())
a.armFragmentFlag=false
a:_startMotion()
else
a:updateData()
end
end
_B(_M,"updateData",4633)
function update_Items(a)
local b=a.tabButtons.currentBtn:getTag()
if b==BagConsts.BUTTONSOULJADEFRAGMENT then
a._listViewAdapter2:resetData(a:updateData())
a._listViewAdapter:resetData(a.proxy:getItemTbByBagType("soul_jade"))
else
a._listViewAdapter:resetData(a:updateData())
a._listViewAdapter2:resetData(a.proxy:getItemTbByBagType("soul_jade_fragment"))
end
a:updateGridStatus()
end
function dispose(a)
a.proxy:clearIsNew(15)
a.armFlag=nil
a.armFragmentFlag=nil
if a._listViewAdapter2 then
a._listViewAdapter2:dispose()
a._listViewAdapter2=nil
end
super.dispose(a)
end
function getName(a)return g.panelNameConst.bagSoulJadePanel end end)
_R("game/modules/heroSoulJade/bag/BagSoulStoneProxy",function(...) module(...,_SM"bag.BaseBagProxy",_PS)
RaffleConst=_RC"RaffleConst"
currentSelectedCellId=nil
currentSelectedCell=nil
_ins=nil
_B(_M,"ins",951,"ctor",223,"composeArm",4820,"onComposeArm",5586)
function composeArmMethodName(a)return"exchange.composeSoulStoneEquip"end
_B(_M,"isOpenQuickComposeArm",6) end)
_R("game/modules/heroSoulJade/component/AdvancedCostCell",function(...) module(...,_SU"BaseListViewCell",_PS)
TemplateItem=_RS"item.TemplateItem"
SoulStoneProxy=_RM"heroSoulJade.SoulStoneProxy"
_B(_M,"createInstance",239,"_createItemIcon",6953,"setData",8118,"ctor",8188,"getIcon",53,"_clearItem",3584,"dispose",967) end)
_R("game/modules/heroSoulJade/component/SoulStoneAttCell",function(...) module(...,_SU"BaseListViewCell",_PS)
UIEffectUtil=_RU"UIEffectUtil"
_data=nil
_B(_M,"dispose",1680)
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_hunyu_shuxing_cell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a.label_att_name=a._panel:getUIByName("Label_att_name")
g.util.addLabelStroke(a.label_att_name,ccc3(0x42,0x1f,0x1b))
a.label_at_num=a._panel:getUIByName("Label_att_num")
a.label_add_att=a._panel:getUIByName("Label_add_att")
a:addNoter()
end
_B(_M,"addNoter",1425,"removeNoter",839,"onPlay",4132,"setData",3007,"updateCell",7691,"playAction",2126,"stopLabelAction",2576) end)
_R("game/modules/heroSoulJade/component/SoulStoneAttrItemGift",function(...) module(...,_SU"BaseUI",_PS)_titleLbl=nil
function ctor(a)a:initLayout()end
function ctor(a)a:initLayout()end
_B(_M,"initLayout",4916,"_getColor",4515,"_getGiftNum",713,"_creatLabelName",4894,"_creatLabelDes",6129,"_initGift",8282,"update",2,"createInstance",239) end)
_R("game/modules/heroSoulJade/component/SoulStoneDescCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_hunyu_shuoming")
a.panel_des=a.panel:getUIByName("Label_des")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel_des:setText(lang("translate_4182"))
a.panel_des:setColor(ccc3(0xff,0xf6,0x0c))
end end)
_R("game/modules/heroSoulJade/component/SoulStoneDetailCell",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=30 _titleHeight=50 _noteHeight=nil
_B(_M,"createInstance",199,"ctor",1753)
function init(a)
a.panel=g.baseJsonUI:new("UI_hunyu_shuxing")
a.panel_title=a.panel:getUIByName("Panel_title")
a.img_title=a.panel:getUIByName("Image_title")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"setData",8409,"setSuitData",8298,"createSuitNameLabel",6956,"createSuitLabel",7908,"createLabel",8299) end)
_R("game/modules/heroSoulJade/component/SoulStoneDetailInfo",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"createInstance",199,"ctor",1013)
function init(a)
a.panel=g.baseJsonUI:new("UI_Tips_yanwuDesCell")
a.lb_desc=a.panel:getUIByName("Label_des")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
_B(_M,"setData",2034) end)
_R("game/modules/heroSoulJade/component/SoulStoneInfoUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
item=nil
SoulStoneAttrItemGift=_RM"heroSoulJade.component.SoulStoneAttrItemGift"
SoulStoneDetailCell=_RM"heroSoulJade.component.SoulStoneDetailCell"
SoulStoneDetailInfo=_RM"heroSoulJade.component.SoulStoneDetailInfo"
SoulStoneDescCell=_RM"heroSoulJade.component.SoulStoneDescCell"
SoulStoneWashDetailCell=_RM"heroSoulJade.component.SoulStoneWashDetailCell"
FormationProxy=_RM"formation.FormationProxy"
SoulStoneProxy=_RM"heroSoulJade.SoulStoneProxy"
is_other_view=nil
_B(_M,"ctor",152)
function initLayout(a)
a._proxy=SoulStoneProxy:ins()
a.panel=g.baseJsonUI:new("UI_hunyu_mainItem")
a.listView=a.panel:getUIByName("ListView_info")
end
_B(_M,"dispose",1402,"setItem",1242,"update",706,"removeItem",1305,"addItem",2528)
function updateListView(a)
if not a.is_other_view then
end
a._descCell=SoulStoneDescCell:new()
a.listView:pushBackCustomItem(a._descCell)
if a.item["attrMap"]and#a.item["attrMap"]>0 then
a._baseCell=SoulStoneDetailCell:new()
local b=string.format("%s:",lang("hero_spirit_1"))
local c=nil
if(a.is_other_view)then
c=string.format("%s/%s",a.item.reinforce_level,a.item.dbItem.progress_limit or 999)
else
c=string.format("%s/%s",a.item.reinforce_level,a.item.dbItem.progress_limit)
end
a._baseCell:setData(a.item["attrMap"],b,c,nil,true)
a.listView:pushBackCustomItem(a._baseCell)
end
if a.item["washAttrMap"]and#a.item["washAttrMap"]>0 then
local d=SoulStoneWashDetailCell:new()
local e={}
for f,h in ipairs(a.item["washAttrMap"])do
if h[2]~=0 then
table.insert(e,h)
end
end
d:setData(e,lang("yanwu_3"),"","public_word_xilianshuxing",a.item)
a.listView:pushBackCustomItem(d)
end
local i=SoulStoneDetailCell:new()
i:setData({},lang("yanwu_3"),"","public_word_jlianhun",false,nil,nil,a.item.dbItem.quality)
a.listView:pushBackCustomItem(i)
if a.is_other_view then
local j=SoulStoneAttrItemGift:new()
local k=g.databaseManager.hunyuInfoReader:getSameTypeAllGiftIds(a.item.dbItem.id)
j:_initGift(k,0,a.item.dbItem.quality)
a.listView:pushBackCustomItem(j)
else
local l=SoulStoneAttrItemGift:new()
local m=g.databaseManager.hunyuInfoReader:getSameTypeAllGiftIds(a.item.dbItem.id)
l:_initGift(m,a.item.progress_level,a.item.dbItem.quality)
a.listView:pushBackCustomItem(l)
end
a._infoCell=SoulStoneDetailInfo:new()
a._infoCell:setData(a.item.dbItem.des or"")
a.listView:pushBackCustomItem(a._infoCell)
end end)
_R("game/modules/heroSoulJade/component/SoulStoneItemBigIcon",function(...) module(...,_SU"BaseUI",_PS)
TemplateItem=_RS"item.TemplateItem"
UIEffectUtil=_RU"UIEffectUtil"
PetArmatureView=_RM"pet.component.PetArmatureView"
_B(_M,"createInstance",199,"ctor",1532,"setTemplateId",2780,"setItemInfo",8336)
function getEffectPath(a)
if a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_ARM or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_FRAGMENT then
return"arms/"
elseif a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_TREASUREFRAGMENT then
return"treasure/"
elseif a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE_FRAGMENT then
return"awake/"
elseif a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_SPIRIT then
return"spirit/"
elseif a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_GOD or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_GOD_FRAGMENT then
return"godArm/"
elseif a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE or a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE_FRAGMENT then
return"Brochure/"
elseif a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_YANWU then
return"common/"
elseif a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_SOUL_STONE then
return"common/"
elseif a.itemInfo.tempItemType==g.itemConsts.ITEM_TYPE_SOUL_JADE then
return"common/"
end
end
_B(_M,"addEffect",6092,"addTreasureEffectDown",7284,"addAwakeEffectDown",8013,"addAwakeEffectUp",7801,"addBrochureEffectDown",7297,"addDarkGoldArmEffectDownDown",7296,"addGoldArmEffectDown",7570,"addBrochureEffect",6800,"addBrochureEffectUp",7298,"addGoldArmEffectUp",7571,"addTreasureEffectUp",7285,"playFloat",7470,"dispose",6721) end)
_R("game/modules/heroSoulJade/component/SoulStoneNingGiftCell",function(...) module(...,_SU"BaseUI",_PS)_titleLbl=nil
function ctor(a)a:initLayout()end
function ctor(a)a:initLayout()end
_B(_M,"initLayout",4916,"_getColor",4515,"_getGiftNum",713,"_creatLabelName",4894,"_creatLabelDes",6129,"_initAttr",7310)
function _initGift(a,b,c,d)
a._container:removeAllChildrenWithCleanup(true)
local e=#b
local f=0
local h=150
for i=e,1,-1 do
local j=b[i]
local k=j.level
local l=j.giftId
local m,n=a:_getColor(k<=c)
local o=g.databaseManager.hunyuNingReader:getRowById(l)
local p=a:_creatLabelName(n,o["name"])
a._container:addChild(p)
local q=o.des or lang("heroFormation_2")
local r=lang("translate_3752")
local s=string.format("<tp=1,c=%s,fs=22,>%s@|",m,q)
if k<=c then
s=s
else
s=string.format("<tp=1,c=ffc85c,fs=22,>"..r.."@|",k-1)..s
end
s="<>"..s
local t=a:_creatLabelDes(s)
a._container:addChild(t)
f=f+t:getTextHeight()+7
p:setPosition(ccp(25,f))
t:setPosition(ccp(h-15,f))
end
f=f+3
local u=0
a:setSize(CCSize(a.panel:getSize().width,f+u))
end
_B(_M,"update",2,"createInstance",239) end)
_R("game/modules/heroSoulJade/component/SoulStoneNingUIAdapter",function(...) module(...,seeall"lib.Class",_PS)item=nil SoulStoneNingGiftCell=_RM"heroSoulJade.component.SoulStoneNingGiftCell"SoulStoneDetailCell=_RM"heroSoulJade.component.SoulStoneDetailCell"
_B(_M,"ctor",809)
function addNoter(a)regNotification(g.noteConst.HUNYU_SOUL_YANGHUN,a.updateView,a)regNotification(g.noteConst.HUNYU_WASH_UPDATE,a.updateView,a)end
function removeNoter(a)removeNotification(g.noteConst.HUNYU_SOUL_YANGHUN,a)removeNotification(g.noteConst.HUNYU_WASH_UPDATE,a)end
function initLayout(a)a.panel=g.baseJsonUI:new"UI_hunyu_ninghun"a.listViewGift=a.panel:getUIByName"ListView_info"end
_B(_M,"dispose",2209,"setItem",1242,"update",706,"addItem",2208)
function updateView(a)if a.panel and not a.panel:isVisible()then return end a:removeItem()local b=SoulStoneDetailCell:new()b:setData({},lang"yanwu_3","","public_word_ninghunjiacheng",false,nil,nil,a.item.dbItem.quality)a.listViewGift:pushBackCustomItem(b)local c=a.item.dbItem.ninghun_affix[1]for d,e in pairs(a.item.dbItem.ninghun_affix)do if e~=0 then c=e break end end local f=g.databaseManager.hunyuXilianInfoReader local h=g.databaseManager.affixReader local i=g.databaseManager.hunyuNingReader:getRowById(c).xilian_show_id local j=g.databaseManager.hunyuNingReader:getRowById(c).add_show_id local k={}for l,m in pairs(i)do local n=(a.item.ninghunAttr[m]and a.item.ninghunAttr[m].attr_value>0)and a.item.ninghunAttr[m].attr_value or 0 local o=(f:getRowById(m).per==1 and n>0)and n/100 .."%"or n local p=lang"legion_battle_my_row"..h:getAffixNameById(f:getRowById(m).affix_id)..": "..o table.insert(k,p)for q,r in pairs(j[l])do local s=(a.item.ningAttr[m]and a.item.ningAttr[m][r])and a.item.ningAttr[m][r].addValue or 0 local t=h:getShowValue(r,s)local u=0 if s>0 then u=(a.item.ningAttr[m]and a.item.ningAttr[m][r])and a.item.ningAttr[m][r].addMaxValue t=h:getShowValue(r,s)..lang"translate_3750"..h:getShowValue(r,u)..")"end if s==0 then t=lang"translate_3751"end local v=lang"translate_1060"..h:getAffixNameById(r)..": "..t table.insert(k,v)end table.insert(k,"         ")end local w=SoulStoneNingGiftCell:new()w:_initAttr(k)a.listViewGift:pushBackCustomItem(w)local x=SoulStoneDetailCell:new()x:setData({},lang"yanwu_3","","public_word_ninghuntianfu",false,nil,nil,a.item.dbItem.quality)a.listViewGift:pushBackCustomItem(x)local y={}for z,A in pairs(a.item.dbItem.ninghun_affix)do if A~=0 then local B={level=z,giftId=A}table.insert(y,B)end end local C=SoulStoneNingGiftCell:new()C:_initGift(y,a.item.progress_level+1)a.listViewGift:pushBackCustomItem(C)end
_B(_M,"removeItem",1306,"createEventTable",533,"createTabSound",533) end)
_R("game/modules/heroSoulJade/component/SoulStoneNurseCell",function(...) module(...,_SU"BaseUI",_PS)_titleLbl=nil
function ctor(a)a:initLayout()end
function ctor(a)a:initLayout()end
_B(_M,"initLayout",4916,"_getColor",1380,"_getGiftNum",713,"_creatLabelName",4894,"_creatLabelDes",6129,"_initGift",8249)
function _initSoulPowGift(a,b,c)
a._container:removeAllChildrenWithCleanup(true)
local d=0
local e=120
local f=a:_creatLabelName(ccc3(0xec,0xd7,0xb7),lang("ui_4710")..b.id..lang("ui_67"))
a._container:addChild(f)
local g=string.format(lang("translate_4181"),b.hunli_num)
local h=string.format("<tp=1,c=%s,fs=22,>%s@|","fffffe",g)
local i=a:_creatLabelDes(h)
a._container:addChild(i)
local j=b.gift_des or lang("heroFormation_2")
local k=string.format("<tp=1,c=%s,fs=22,>%s@|","ecd7b7",j)
local l=string.format(lang("translate_4181"),b.hunli_num)
k="<>"..k
local m=a:_creatLabelDes(k)
a._container:addChild(m)
d=d+m:getTextHeight()+7
f:setPosition(ccp(0,d))
i:setPosition(ccp(e-15,d))
m:setPosition(ccp(e-15,d-i:getTextHeight()-7))
d=d+3
local n=0
a:setSize(CCSize(a.panel:getSize().width,d+n))
end
_B(_M,"update",2,"createInstance",239) end)
_R("game/modules/heroSoulJade/component/SoulStoneNurseSuccessPanel",function(...) SoulStoneProxy=_RM"heroSoulJade.SoulStoneProxy"
module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)
_B(_M,"parseArgs",3097)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hunyu_yanghun_success")
a:addWidget(a.panel)
a.labelName1=a.panel:getUIByName("Label_name1")
a.labelName2=a.panel:getUIByName("Label_name2")
a._image_point=a.panel:getUIByName("Image_point_name")
a.label_dengji=a.panel:getUIByName("Label_dengji")
a.label_lv_before=a.panel:getUIByName("Label_lvBefore")
a.label_lv_after=a.panel:getUIByName("Label_lvTored")
a.label_lv_before:setVisible(false)
a.label_lv_after:setVisible(false)
a.label_dengji:setVisible(false)
a.label_dengji:setText(lang("ui_582"))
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
for b=1,4 do
a[string.format("label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_attrName%s",b)):setVisible(false)
a[string.format("label_attrBefore%s",b)]=a.panel:getUIByName(string.format("Label_attrBefore%s",b)):setVisible(false)
a[string.format("label_attrAfter%s",b)]=a.panel:getUIByName(string.format("Label_attrAfter%s",b)):setVisible(false)
a[string.format("image_point%s",b)]=a.panel:getUIByName(string.format("Image_point%s",b)):setVisible(false)
a[string.format("label_num%s",b)]=a.panel:getUIByName(string.format("Label_num%s",b)):setVisible(false)
a[string.format("image_add%s",b)]=a.panel:getUIByName(string.format("Image_add%s",b)):setVisible(false)
end
a.panel_attr1=a.panel:getUIByName("Panel_attr1")
a.panel_attr2=a.panel:getUIByName("Panel_attr2")
a.panel_attr3=a.panel:getUIByName("Panel_attr3")
a.panel_attr4=a.panel:getUIByName("Panel_attr4")
a.panel_add=a.panel:getUIByName("Panel_add")
end
_B(_M,"updateValue",7919,"_calculateAttrBase",5084,"_creatImage",4697,"addArmatureFirst",6616,"addArmature",2,"clear",3300,"playAction",8385,"close",2268)
function getName(a)return g.panelNameConst.soulJadeNurseSuccessPanel end end)
_R("game/modules/heroSoulJade/component/SoulStoneNurseUIAdapter",function(...) module(...,seeall"lib.Class",_PS)item=nil AdvancedCostCell=_RM"heroSoulJade.component.AdvancedCostCell"SoulStoneNurseCell=_RM"heroSoulJade.component.SoulStoneNurseCell"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"FormationProxy=_RM"formation.FormationProxy"SoulStoneProxy=_RM"heroSoulJade.SoulStoneProxy"is_other_view=nil
_B(_M,"ctor",809)
function addNoter(a)regNotification(g.noteConst.HUNYU_SOUL_YANGHUN,a.updateView,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)end
function removeNoter(a)removeNotification(g.noteConst.HUNYU_SOUL_YANGHUN,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end
function initLayout(a)a._proxy=SoulStoneProxy:ins()a.panel=g.baseJsonUI:new"UI_hunyu_yanghun"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.listViewGift=a.panel:getUIByName"ListView_att"a._itemListView=ListViewWithBaseCellAdapter:new()a._itemListView:regUI(a.panel:getUIByName"ListView_item",AdvancedCostCell,215)a._label_curLevel=a.panel:getUIByName"Label_level"a._label_nextLevel=a.panel:getUIByName"Label_next_level"a._label_levelMax=a.panel:getUIByName"Label_levelMax"a._imagerPoint=a.panel:getUIByName"Image_point"a._button_yanghun=a.panel:getUIByName"Button_advance"end
_B(_M,"dispose",4337,"setItem",1235,"update",706,"addItem",2207,"updateView",4690)
function updateGift(a)a:removeItem()local b=g.databaseManager.hunyuInfoReader:getNextLevelGift(a._item.templateId,a._item.progress_level+1,true)if b then local c=g.databaseManager.herogiftReader:getRowById(b)local d=a._item.progress_level local e=a._item.dbItem.quality local f=c.color local h=c.name local i=c.des local j={}table.insert(j,{gift_id=b,id=a._item.templateId,pro_level=d,quality=e,gift_name=h,gift_des=i,color=f})local k=SoulStoneNurseCell:new()k:_initGift(j,a._item.progress_level,a._item.dbItem.quality)a.listViewGift:pushBackCustomItem(k)end end
_B(_M,"removeItem",1306,"updateLevelView",7560,"bagUpdate",4267)
function checkIsMax(a)local b=false local c=g.databaseManager.hunyuInfoReader:getMaxLevel(a._item.templateId)if a._item.progress_level==c then b=true end return b end
function setCost(a,b)b=b or false local c=a.panel:getUIByName"Image_bg2"if b then c:setVisible(false)a._button_yanghun:setVisible(false)else c:setVisible(true)a._button_yanghun:setVisible(true)end a.panel:getUIByName"Label_levelMax":setVisible(b)if b then a._itemListView:resetData{}else local d=a._item.templateId local e=a._item.progress_level+1 local f=g.databaseManager.hunyuInfoReader:getNurseCost(d,e)local h={}for i,j in ipairs(f)do h[i]={id=j.itemId,num=j.costNum,item=a._item}end a._itemListView:resetData(h)end end
_B(_M,"_lvUpHandler",1870,"createEventTable",2443,"createTabSound",1816) end)
_R("game/modules/heroSoulJade/component/SoulStonePreviewCell",function(...) module(...,_SU"BaseListViewCell",_PS)
UIEffectUtil=_RU"UIEffectUtil"
_data=nil
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_hunyu_gift_preview_cell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a.label_name=a._panel:getUIByName("Label_giftname")
a.label_act=a._panel:getUIByName("Label_giftname_des")
a.label_giftName=a._panel:getUIByName("Label_giftnum")
a.label_giftDes=a._panel:getUIByName("Label_gift_des")
a.image_suo_yes=a._panel:getUIByName("Image_suo_yes")
a.image_suo_no=a._panel:getUIByName("Image_suo_no")
end
_B(_M,"setData",3007)
function updateCell(a)
if a._data then
local b=a._data.dbData
a.label_name:setText(string.format(lang("translate_4179"),b.id))
a.label_giftName:setText(string.format(lang("translate_4180"),a._data.totalSoulPow,b.hunli_num))
a.label_giftName:setColor(ccc3(255,200,92))
a.label_giftDes:setText(b.gift_des or lang("heroFormation_2"))
if b.id<=a._data.curLevel then
a.label_act:setText(lang("translate_3872"))
a.label_act:setColor(ccc3(47,241,53))
if a._data.totalSoulPow<b.hunli_num then
a.label_act:setText(lang("translate_3873"))
a.label_act:setColor(ccc3(220,55,55))
end
a.label_name:setColor(ccc3(47,241,53))
a.label_giftDes:setColor(ccc3(47,241,53))
a.image_suo_yes:setVisible(true)
a.image_suo_no:setVisible(false)
else
a.label_act:setText(lang("ui_2028"))
a.label_name:setColor(ccc3(236,215,183))
a.label_act:setColor(ccc3(236,215,183))
a.label_giftDes:setColor(ccc3(236,215,183))
a.image_suo_yes:setVisible(false)
a.image_suo_no:setVisible(true)
end
end
end
_B(_M,"dispose",954) end)
_R("game/modules/heroSoulJade/component/SoulStonePreviewPanel",function(...) module(...,_SU"BasePanel",_PS)
item=nil
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
soulStonePreviewCell=_RM"heroSoulJade.component.SoulStonePreviewCell"
_B(_M,"ctor",3527)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hunyu_gift_preview")
a:addWidget(a.panel)
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_gift"),soulStonePreviewCell,100,4)
a:updateListView()
end
_B(_M,"dispose",2940)
function updateListView(a)
a._soulgiftAll=g.mainData.heroFormationData:getSoulJadePowGift()
local b=g.databaseManager.hunyuSoulGiftReader:getAllIds()
local c={}
for d,e in ipairs(b)do
c[d]=g.databaseManager.hunyuSoulGiftReader:getRowById(e)
end
local f=#a._soulgiftAll
local h=g.mainData.heroFormationData:getAllSoulJadeSoulPow()
local i={}
for j,k in ipairs(c)do
local l={}
l.dbData=k
l.totalSoulPow=h
l.curLevel=f
table.insert(i,l)
end
if a._listView then
a._listView:resetData(i)
end
end
function getName(a)return g.panelNameConst.soulJadePreviewPanel end end)
_R("game/modules/heroSoulJade/component/SoulStoneSoulPowSuccessPanel",function(...) SoulStoneProxy=_RM"heroSoulJade.SoulStoneProxy"
module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)
function parseArgs(a,b)
a.item=b.item
a.giftIds=g.mainData.heroFormationData:getSoulJadePowGift()
a._proxy=SoulStoneProxy:ins()
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hunyu_gift__success")
a:addWidget(a.panel)
a.labelName1=a.panel:getUIByName("Label_name1")
a.labelName2=a.panel:getUIByName("Label_name2")
a._image_point=a.panel:getUIByName("Image_point_name")
a.label_dengji=a.panel:getUIByName("Label_dengji")
a.label_lv_before=a.panel:getUIByName("Label_lvBefore")
a.label_lv_after=a.panel:getUIByName("Label_lvTored")
a.label_lv_before:setVisible(false)
a.label_lv_after:setVisible(false)
a.label_dengji:setVisible(false)
a.label_dengji:setText(lang("ui_582"))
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
for b=1,4 do
a[string.format("label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_attrName%s",b)):setVisible(false)
a[string.format("label_attrBefore%s",b)]=a.panel:getUIByName(string.format("Label_attrBefore%s",b)):setVisible(false)
a[string.format("label_attrAfter%s",b)]=a.panel:getUIByName(string.format("Label_attrAfter%s",b)):setVisible(false)
a[string.format("image_point%s",b)]=a.panel:getUIByName(string.format("Image_point%s",b)):setVisible(false)
a[string.format("label_num%s",b)]=a.panel:getUIByName(string.format("Label_num%s",b)):setVisible(false)
a[string.format("image_add%s",b)]=a.panel:getUIByName(string.format("Image_add%s",b)):setVisible(false)
end
a.panel_attr1=a.panel:getUIByName("Panel_attr1")
a.panel_attr2=a.panel:getUIByName("Panel_attr2")
a.panel_attr3=a.panel:getUIByName("Panel_attr3")
a.panel_attr4=a.panel:getUIByName("Panel_attr4")
a.panel_add=a.panel:getUIByName("Panel_add")
end
function updateValue(a)
local b=#a.giftIds-1
local c=#a.giftIds
a.labelName1:setText(lang("ui_4725")..b)
a.labelName2:setText(lang("ui_4725")..c)
local d=g.databaseManager.hunyuSoulGiftReader:getRowById(a.giftIds[#a.giftIds]).gift
local e=g.databaseManager.herogiftReader:getRowById(d)
if e then
a.haveGift=true
a.label_unlock:setText(e["name"])
a.label_des:setText(" ")
a.des=e["des"]or"des"
end
end
_B(_M,"_calculateAttrBase",5084,"_creatImage",4698,"addArmatureFirst",6617,"addArmature",2,"clear",3300,"playAction",8385,"close",2268)
function getName(a)return g.panelNameConst.soulJadeSoulPowSuccessPanel end end)
_R("game/modules/heroSoulJade/component/SoulStoneSoulPowUIAdapter",function(...) module(...,seeall"lib.Class",_PS)item=nil AdvancedCostCell=_RM"heroSoulJade.component.AdvancedCostCell"SoulStoneNurseCell=_RM"heroSoulJade.component.SoulStoneNurseCell"SoulStoneSoulPowTipsCell1=_RM"heroSoulJade.component.soulPowCompont.SoulStoneSoulPowTipsCell1"SoulStoneSoulPowTipsCell2=_RM"heroSoulJade.component.soulPowCompont.SoulStoneSoulPowTipsCell2"ListViewWithBaseCellAdapter=require"ui.ListViewWithBaseCellAdapter"FormationProxy=_RM"formation.FormationProxy"SoulStoneProxy=_RM"heroSoulJade.SoulStoneProxy"is_other_view=nil
_B(_M,"ctor",809)
function addNoter(a)regNotification(g.noteConst.HUNYU_SOUL_SOULPOW,a.updateView,a)regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)end
function removeNoter(a)removeNotification(g.noteConst.HUNYU_SOUL_SOULPOW,a)removeNotification(g.noteConst.BAG_DATA_CHANGE,a)end
function initLayout(a)a._proxy=SoulStoneProxy:ins()a.panel=g.baseJsonUI:new"UI_hunyu_soulgift_main"a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.listViewGift=a.panel:getUIByName"ListView_att"a._itemListView=ListViewWithBaseCellAdapter:new()a._itemListView:regUI(a.panel:getUIByName"ListView_item",AdvancedCostCell,215)a._label_hunli=a.panel:getUIByName"Label_hunli_num"a._label_curLevel=a.panel:getUIByName"Label_level"a._label_nextLevel=a.panel:getUIByName"Label_next_level"a._label_levelMax=a.panel:getUIByName"Label_levelMax"a._button_yanghun=a.panel:getUIByName"Button_advance"a._imagerPoint=a.panel:getUIByName"Image_point"a._image_tips=a.panel:getUIByName"Image_xialabg"a._panel_tipsTou=a.panel:getUIByName"Panel_tips_touch"a._listViewDes=a.panel:getUIByName"ListView_des"a._image_tips:setVisible(false)a._starImagePosY=a._image_tips:getPositionY()a._starListViewPosY=a._listViewDes:getPositionY()local function b(b,c)if c==TOUCH_EVENT_ENDED then a._panel_tipsTou:setVisible(false)a._image_tips:setVisible(false)end end a._panel_tipsTou:addTouchEventListener(b)a._panel_tipsTou:setVisible(false)end
_B(_M,"dispose",4337,"setItem",1235,"update",2982,"addItem",1478)
function updateData(a)a._soulgiftAll=g.mainData.heroFormationData:getSoulJadePowGift()local b=g.databaseManager.hunyuSoulGiftReader:getAllIds()local c={}for d,e in ipairs(b)do c[d]=g.databaseManager.hunyuSoulGiftReader:getRowById(e)end a._curGift=a._soulgiftAll[#a._soulgiftAll]a._isMax=#a._soulgiftAll==#c a._curLevel=#a._soulgiftAll a._nextGiftData=nil if not a._isMax then a._nextGiftData=c[a._curLevel+1]else a._nextGiftData=c[a._curLevel]end a._curSoulPow=g.mainData.heroFormationData:getAllSoulJadeSoulPow()end
_B(_M,"updateView",4266,"updateGift",4921,"removeItem",1306,"updateLevelView",5960,"bagUpdate",3320,"setCost",7584,"checkIsEnough",5058)
function _lvUpHandler(a)a._panel_tipsTou:setVisible(false)a._image_tips:setVisible(false)local b=g.mainData.heroFormationData:getAllSoulJadeSoulPow()if a._nextGiftData.hunli_num>b then g.alertSuspend:showAlert(string.format(lang"translate_4184",a._nextGiftData.hunli_num))return end if not a:checkIsEnough()then g.alertSuspend:showAlert(lang"translate_855")return end a._proxy:soulPowUp(a._item,a._nextGiftData.id)end
function _tipsHandler(a)a._panel_tipsTou:setVisible(true)a._image_tips:setVisible(true)a._image_tips:setAnchorPoint(ccp(.5,1))a._listViewDes:removeAllChildrenWithCleanup(true)local b={}local c=70 local d=g.mainData.heroFormationData:getAllSoulJade()for e,f in pairs(d)do if f then local h=SoulStoneSoulPowTipsCell1:new()h:_initGift(f)a._listViewDes:pushBackCustomItem(h)end c=c+50 end local i=SoulStoneSoulPowTipsCell2:new()a._listViewDes:pushBackCustomItem(i)a._image_tips:setPositionY(a._starImagePosY+120)a._image_tips:setSize(CCSize(454,c))a._listViewDes:setPositionY(a._starListViewPosY-160)a._listViewDes:setContentSize(CCSize(437,c))end
_B(_M,"createEventTable",3999,"createTabSound",1816) end)
_R("game/modules/heroSoulJade/component/SoulStoneStrengthUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
SoulStoneProxy=_RM"heroSoulJade.SoulStoneProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SoulStoneAttCell=_RM"heroSoulJade.component.SoulStoneAttCell"
AdvancedCostCell=_RM"heroSoulJade.component.AdvancedCostCell"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
function addNoter(a)
regNotification(g.noteConst.HUNYU_REINFORCE_OK,a.reinforceOk,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)
end
function removeNoter(a)
removeNotification(g.noteConst.HUNYU_REINFORCE_OK,a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
end
_B(_M,"bagUpdate",1034,"update",706,"reinforceOk",2770,"setItem",1234,"_refreshLayout",7436)
function setCost(a,b)
b=b or false
a.panel:getUIByName("Label_levelMax"):setVisible(b)
local c=a.panel:getUIByName("Panel_cost")
local d=a.panel:getUIByName("Image_bg2")
if b then
c:setVisible(false)
d:setVisible(false)
a._button_yanghun:setVisible(false)
else
c:setVisible(true)
d:setVisible(true)
a._button_yanghun:setVisible(true)
end
if b then
a._itemListView:resetData({})
else
local e=a._item["templateId"]
local f=a._item["reinforce_level"]
local h=g.databaseManager.hunyuInfoReader:getAdvanceCoin(e,f)
local i=a.panel:getUIByName("Label_cost")
i:setText(h)
local j=g.databaseManager.hunyuInfoReader:getAdvanceItems(e,f)
i={}
for k,l in ipairs(j)do
i[k]={id=l["id"],num=l["num"],item=a._item}
end
a._itemListView:resetData(i)
end
end
_B(_M,"setAttr",7869,"ctor",3024)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_hunyu_level")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._lvLbl_name=a.panel:getUIByName("Label_level_name")
a._lvLbl_name:setText(lang("translate_3419"))
a._lvLbl=a.panel:getUIByName("Label_level")
a._nextLvLbl=a.panel:getUIByName("Label_next_level")
a._strengthLvLimitLbl=a.panel:getUIByName("Label_levelLimit")
a.panel:getUIByName("Label_levelMax"):setText(lang("ui_4020"))
a._listView=ListViewWithBaseCellAdapter:new()
a._listView:regUI(a.panel:getUIByName("ListView_att"),SoulStoneAttCell,45,5,1,180,0)
a._itemListView=ListViewWithBaseCellAdapter:new()
a._itemListView:regUI(a.panel:getUIByName("ListView_item"),AdvancedCostCell,215)
a._button_yanghun=a.panel:getUIByName("Button_advance")
a._button_yanghun:setTitleText(lang("translate_825"))
a._button_yanghun:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
end
_B(_M,"_lvUpHandler",7813,"getShowAttrData",36,"createEventTable",2596,"createTabSound",1918,"dispose",5501,"upToTopLayer",132,"playAdvanceCostFlyEffect",7880) end)
_R("game/modules/heroSoulJade/component/SoulStoneSuccinctCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SoulStoneProxy=_RM"heroSoulJade.SoulStoneProxy"
UIEffectUtil=_RU"UIEffectUtil"
SoulStoneConst=_RM"heroSoulJade.SoulStoneConst"
data=nil
_B(_M,"dispose",1681)
function ctor(a)
super.ctor(a)
a._proxy=SoulStoneProxy:ins()
a._panel=g.baseJsonUI:new("UI_hunyu_xilian_cell")
a:setSize(a._panel:getSize())
a:addChild(a._panel)
a.label_att_name=a._panel:getUIByName("Label_att_name")
a.label_att_num=a._panel:getUIByName("Label_att_num")
a.label_att_per=a._panel:getUIByName("Label_att_per")
a.image_suo_no=a._panel:getUIByName("Image_suo_no")
a.image_suo_yes=a._panel:getUIByName("Image_suo_yes")
a.label_tishi=a._panel:getUIByName("Label_tishi")
a.label_lock6=a._panel:getUIByName("Label_tishi_lock6")
a.image_lock6=a._panel:getUIByName("Image_lock6")
a.image_bg=a._panel:getUIByName("Image_bg")
a.panel_touch=a._panel:getUIByName("Panel_touch")
local function b(b,c)
if c==TOUCH_EVENT_ENDED then
a._proxy:lockXiLianField(a.data.item,a.index)
end
end
a.image_suo_no:addTouchEventListener(b)
local function c(b,c)
if c==TOUCH_EVENT_ENDED then
a._proxy:unlockXiLianField(a.data.item,a.index)
end
end
a.image_suo_yes:addTouchEventListener(c)
local function d(b,c)
if c==TOUCH_EVENT_ENDED then
local d=a.data.itemSlotInfo
if not d then
return
end
local e=function()
a._proxy:openSlotByItem(a.data.item,d)
end
local f={
cancelCb=nil,
sureCb=e,
cost=a.data.item.dbItem.xilian_item_unlock[a.data.itemSlotInfo],
item=a.data.item,
slot=d
}
g.moduleManager.open(g.panelNameConst.soulStoneWashOpenItemSlotPanel,f)
end
end
a.image_lock6:addTouchEventListener(d)
a:addNoter()
end
_B(_M,"addNoter",1425,"removeNoter",839,"onPlay",4132,"setData",3640,"updateCell",7357)
function setDesc(a)
local b=g.databaseManager.hunyuXilianInfoReader:getRowById(a.data.attr_id)
local c=g.databaseManager.affixReader:getAffixNameById(b.affix_id)
a.label_att_name:setText(c)
a.label_att_num:setText((a.data.attr_type==1 and a.data.attr_num/10000*100 or a.data.attr_num)..(a.data.attr_type==1 and"%"or""))
local d=math.ceil(a.data.att_per)
if d==100 and a.data.att_per~=100 then
d=99
end
a.label_att_per:setText("("..d.."%)")
a.image_suo_no:setVisible(not a.data.attr_lock)
a.image_suo_yes:setVisible(a.data.attr_lock)
end
_B(_M,"setQualityColor",6367,"setTipShow",6483,"setItemSlotTipShow",2159,"setPanelClick",7158,"playAction",5694,"stopLabelAction",2576) end)
_R("game/modules/heroSoulJade/component/SoulStoneSuccinctUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
SoulStoneProxy=_RM"heroSoulJade.SoulStoneProxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
AdvancedCostCell=_RM"heroSoulJade.component.AdvancedCostCell"
SoulStoneSuccinctCell=_RM"heroSoulJade.component.SoulStoneSuccinctCell"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
UIEffectUtil=_RU"UIEffectUtil"
SoulStoneConst=_RM"heroSoulJade.SoulStoneConst"
MAX_QUALITY=4
_B(_M,"update",1347,"setItem",3390,"_refreshLayout",7565)
function getMaxQualityColor(a)
local b=g.databaseManager.hunyuInfoReader:getRowById(a._item["templateId"]).xilian_value
local c=0
for d,e in pairs(b)do
if c<e then
c=e
end
end
return c
end
function setCost(a)
local b=a.panel:getUIByName("Panel_cost")
b:setVisible(false)
local c=a._item["templateId"]
local d=a._item["reinforce_level"]-1
local e=g.databaseManager.hunyuInfoReader:getAdvanceProgressCoin(c,d)
local f=a.panel:getUIByName("Label_cost")
f:setText(e)
local h,i=g.databaseManager.hunyuInfoReader:getSuccinctCost(c)
f={}
for j,k in ipairs(h)do
f[j]={id=k[2],num=k[3],item=a._item}
end
if a.lockNum>0 then
for l,m in ipairs(i)do
f[#f+1]={id=m[2],num=m[3]*a.lockNum,item=a._item}
end
end
a._itemListView:resetData(f)
end
_B(_M,"setSuccinctAtt",1594)
function setSuperAttr(a)
local b=g.databaseManager.hunyuInfoReader:getRowById(a._item.templateId).addition_max
a._label_add:setText(string.format("%.2f",a._item.halo_arr[1][2]/100).."%")
a._label_reduce:setText(string.format("%.2f",a._item.halo_arr[2][2]/100).."%")
a._label_add:setColor(ccc3(0xFF,0xFF,0xFF))
if b[1][2]==a._item.halo_arr[1][2]then
a._label_add:setColor(ccc3(0xff,0xf6,0x0c))
end
a._label_reduce:setColor(ccc3(0xFF,0xFF,0xFF))
if b[2][2]==a._item.halo_arr[2][2]then
a._label_reduce:setColor(ccc3(0xff,0xf6,0x0c))
end
end
function addNoter(a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)
regNotification(g.noteConst.HUNYU_WASH_UPDATE,a._refreshLayout,a)
regNotification(g.noteConst.HUNYU_AUTOWASH_STOP,a.stopAutoWash,a)
end
function removeNoter(a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
removeNotification(g.noteConst.HUNYU_WASH_UPDATE,a)
removeNotification(g.noteConst.HUNYU_AUTOWASH_STOP,a)
end
_B(_M,"ctor",3024,"bagUpdate",594)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_hunyu_xilian")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._image_red=a.panel:getUIByName("Image_red")
a._attListView=ListViewWithBaseCellAdapter:new()
a._attListView:regUI(a.panel:getUIByName("ListView_att"),SoulStoneSuccinctCell,38)
a._itemListView=ListViewWithBaseCellAdapter:new()
a._itemListView:regUI(a.panel:getUIByName("ListView_item"),AdvancedCostCell,215)
a._label_add=a.panel:getUIByName("Label_jia_value")
a._label_reduce=a.panel:getUIByName("Label_jian_value")
a._label_color=a.panel:getUIByName("Label_color")
a._button_auto=a.panel:getUIByName("Button_auto")
end
_B(_M,"_initRedPoint",2587,"_lvUpHandler",7245,"_directWash",4761,"_autoWash",6818)
function startAutoWash(a)
a._autoWashCb=function()
g.util:performWithDelay(a._button_auto,function()a:_autoWashLvUpHandler(a.needQuality,a._autoWashCb)end,1)
end
local b=function(b)
a.needQuality=b
a:_autoWashLvUpHandler(-1,a._autoWashCb)
a._isAotoWash=true
a._button_auto:setTitleText(lang("translate_3909"))
end
g.moduleManager.open(g.panelNameConst.soulJadeChoosePanel,b)
end
_B(_M,"_autoWashLvUpHandler",6735,"stopAutoWash",4066,"getShowAttrData",36,"createEventTable",5214,"createTabSound",4367,"dispose",5729,"upToTopLayer",132,"removeAllItems",1300) end)
_R("game/modules/heroSoulJade/component/SoulStoneWashCell",function(...) module(...,_SU"BaseListViewCell",_PS)_data=nil
_B(_M,"ctor",5266)
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a.lb_word:setAnchorPoint(ccp(0,0.5))
a.lb_word:setText(a._data)
end
_B(_M,"setSelected",2,"cancelSelected",2,"dispose",2) end)
_R("game/modules/heroSoulJade/component/SoulStoneWashDes",function(...) module(...,_SU"BaseUI",_PS)
SoulStoneConst=_RM"heroSoulJade.SoulStoneConst"
_labelHeight=30
_titleHeight=50
_B(_M,"createInstance",199,"ctor",1890,"init",3893,"setData",8228,"createLabel",7589) end)
_R("game/modules/heroSoulJade/component/SoulStoneWashDesCellPer",function(...) module(...,_SU"BaseUI",_PS)
SoulStoneConst=_RM"heroSoulJade.SoulStoneConst"
_labelHeight=30
_titleHeight=50
_B(_M,"createInstance",199,"ctor",1753,"init",3893,"setData",8272,"createLabel",7322) end)
_R("game/modules/heroSoulJade/component/SoulStoneWashDetailCell",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=30 _titleHeight=50 _noteHeight=nil
_B(_M,"createInstance",199,"ctor",1753)
function init(a)
a.panel=g.baseJsonUI:new("UI_hunyu_xilian_shuxing")
a.panel_title=a.panel:getUIByName("Panel_title")
a.img_title=a.panel:getUIByName("Image_title")
a.label_num=a.panel:getUIByName("Label_att_num")
a.panel_hunli=a.panel:getUIByName("Panel_hunli")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
_B(_M,"setData",8140)
function getXilianNum(a,b)
local c=0
if b then
local d=g.databaseManager.hunyuInfoReader:getRowById(b["templateId"]).xilian_value
local e=g.databaseManager.hunyuInfoReader:getRowById(b["templateId"]).xilian_point
local f={}
for h,i in pairs(d)do
f[i]=e[h]
end
if b.washAttr then
local j=g.databaseManager.hunyuInfoReader:getXiLianValue(b["templateId"])
for k,l in pairs(b.washAttr)do
if l then
if not g.util:tableIsNil(l)then
local m,n=a:getItemQualityAndPer(l.attr_id,l.attr_num,j)
c=c+f[m]
end
end
end
end
end
return c
end
function getItemQualityAndPer(a,b,c,d)
local e=1
local f=1
local h=g.databaseManager.hunyuXilianInfoReader:getRowById(b)
for i,j in ipairs(d)do
local k=h["value_"..j]
if k then
if c>=k[1]and c<=k[2]then
e=i
break
end
end
end
f=c/h.max_value*100
return e,f
end
function createLabel(a,b,c,d)
local e=1
local f=CCLabelTTF:create("","",22)
f:setColor(ccc3(0xce,0xba,0xad))
f:ignoreAnchorPointForPosition(false)
f:setAnchorPoint(ccp(0,0))
f:setPositionX(0)
f:setHorizontalAlignment(kCCTextAlignmentLeft)
f:setVerticalAlignment(kCCTextAlignmentCenter)
local h=CCLabelTTF:create("","",22)
h:setColor(ccc3(0xFF,0xFF,0xFF))
h:ignoreAnchorPointForPosition(false)
h:setAnchorPoint(ccp(0,0))
h:setPositionX(0)
h:setHorizontalAlignment(kCCTextAlignmentLeft)
h:setVerticalAlignment(kCCTextAlignmentCenter)
f:setString(g.databaseManager.affixReader:getRowById(b)["display_name"]..":")
h:setString(g.databaseManager.affixReader:getShowValue(b,c))
local i=g.databaseManager.hunyuInfoReader:getXiLianValue(a.item["templateId"])
local j=a:getItemQualityAndPer(d,c,i)
f:setColor(ccc3(g.qualityColourConst.getColourByQualityId(j)))
h:setColor(ccc3(g.qualityColourConst.getColourByQualityId(j)))
local k=Layout:create()
k:setSize(CCSizeMake(200,30))
k.num=e
if is_gift then
k:setSize(CCSizeMake(f:getDimensions().width,f:getDimensions().height))
k.num=e
end
k:addNode(f)
h:setPositionX(140)
k:addNode(h)
return k
end
_B(_M,"createTabSound",1977,"createEventTable",2645,"onTishi",6192) end)
_R("game/modules/heroSoulJade/component/SoulStoneWashDirectPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
SoulStoneWashDes=_RM"heroSoulJade.component.SoulStoneWashDes"
SoulStoneWashDesCellPer=_RM"heroSoulJade.component.SoulStoneWashDesCellPer"
SoulStoneProxy=_RM"heroSoulJade.SoulStoneProxy"
SoulStoneWashDireCell1=_RM"heroSoulJade.component.washDorectionCell.SoulStoneWashDireCell1"
SoulStoneWashDireCell2=_RM"heroSoulJade.component.washDorectionCell.SoulStoneWashDireCell2"
SoulStoneWashDireCell3=_RM"heroSoulJade.component.washDorectionCell.SoulStoneWashDireCell3"
ArmWashNoteCell=_RM"heroSoulJade.component.SoulStoneWashCell"
AdvancedCostCell=_RM"heroSoulJade.component.AdvancedCostCell"
SoulStoneConst=_RM"heroSoulJade.SoulStoneConst"
_B(_M,"ctor",6811)
function addNoter(a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.setCost,a)
regNotification(g.noteConst.HUNYU_WASH_UPDATE,a.washUpdateHandler,a)
end
function removeNoter(a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
removeNotification(g.noteConst.HUNYU_WASH_UPDATE,a)
end
function initData(a,b)
a.item=b
a._washData=a.item._washQualityData
a._dbData=g.databaseManager.hunyuSoulPowReader:getRowById(1)
a._dbXilianReader=g.databaseManager.hunyuXilianInfoReader
a._qualityLock=a._dbData.soul_quality_affix[1]
a:checkCanChoose()
end
_B(_M,"updateData",6022,"checkCanChoose",8194)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_hunyu_directive")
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
_B(_M,"initBtnState",6412,"addSelectHandle",7803,"getListDataById",8295,"updateListById",6610,"hideAllList",5308,"closeListById",4997,"initChooseState",4760)
function chooseCell(a,b,c,d)
a._label_attr1=a.panel:getUIByName("Label_attr1_tips")
a._label_attr2=a.panel:getUIByName("Label_attr2_tips3")
a._label_attr3=a.panel:getUIByName("Label_attr3_tips2")
if b==1 then
a._attrLock=c
local e=a._washData[a._attrLock]
if e.att_quality then
local f=e.att_quality
local h=g.databaseManager.hunyuXilianInfoReader:getRowById(e.attr_id)
local i=g.databaseManager.affixReader:getAffixNameById(h.affix_id)
local j=(e.attr_type==1 and e.attr_num/10000*100 or e.attr_num)..(e.attr_type==1 and"%"or"")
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
local o=g.databaseManager.affixReader:getAffixNameById(d.affix_id)
local p=d["value_"..a._qualityLock]
a._label_attr3:setText(o.." "..p[1].."-"..p[2])
if d.per then
a._label_attr3:setText(o.." "..p[1]/100 .."% - "..p[2]/100 .."%")
end
end
a:closeListById(b)
a:setCost()
end
_B(_M,"setCost",7843,"getRealQualityNum",7248,"playNoChooseAction",7541)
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
if e.isOpen and e.attr_id and e.attr_id>0 then
c[e.attr_id]=true
end
end
if c[a._aimAttrLock]and b~=a._aimAttrLock then
g.alertSuspend:showAlert(lang("translate_3882"))
return
end
end
end
local f=a._washData[a._attrLock]
local h=a.item:getWashIndex(a._attrLock)
if f.attr_lock then
local i=g.databaseManager.hunyuXilianInfoReader:getRowById(f.attr_id)
local j=g.databaseManager.affixReader:getAffixNameById(i.affix_id)
local k=(f.attr_type==1 and math.ceil(f.attr_num/10000*100)or f.attr_num)..(f.attr_type==1 and"%"or"")
local l=j.." "..k.."("..string.format("%d",f.att_per).."%)"
local m=string.format(lang("translate_3883"),
SoulStoneConst.COLOR_TAB_STR[f.att_quality],l)
local n={
cancelCb=nil,
sureCb=function()
a.proxy:directWash(a.item,h,a._qualityLock,(a._aimAttrLock~=-1 and a._selectedChooseTwo)and a._aimAttrLock or 0)
end,
richText=m,
tip1=nil,
tip2=nil,
cancelBtnText=lang("friend_19"),
sureBtnText=lang("friend_18")
}
g.moduleManager.open(g.panelNameConst.spendGoldNewPanel,n)
else
a.proxy:directWash(a.item,h,a._qualityLock,(a._aimAttrLock~=-1 and a._selectedChooseTwo)and a._aimAttrLock or 0)
end
end
_B(_M,"washUpdateHandler",2165,"createEventTable",7490,"createTabSound",4386,"dispose",6145)
function getName(a)return g.panelNameConst.soulJadeWashDirectPanel end end)
_R("game/modules/heroSoulJade/component/SoulStoneWashOpenItemSlotPanel",function(...) module(...,_SU"BasePanel",_PS)
_B(_M,"ctor",8109)
function _initLayout(a)
a._layout=g.baseJsonUI:new("UI_hunyu_lockattr")
a:addWidget(a._layout)
a._layout:addEvent(a:_createEvents())
a._layout:addTouchBeginSoundMap(a:createTabSound())
a.labelCostDes=a._layout:getUIByName("Label_cost_des")
a.labelName=a._layout:getUIByName("Label_name")
a.imgIcon=a._layout:getUIByName("Image_icon")
a.labelOwnNum=a._layout:getUIByName("Label_ownNum")
a.labelCostNum=a._layout:getUIByName("Label_useNum")
a._cancelBtn=a._layout:getUIByName("Button_close")
a._sureBtn=a._layout:getUIByName("Button_use")
local b=nil
b=a._layout:getUIByName("Label_title")
g.util.addLabelStroke(b,ccc3(0x2d,0x1a,0x08))
end
_B(_M,"_createEvents",4191,"createTabSound",3347,"_cancelHandler",1769,"_sureBtnHandler",6274)
function getName(a)return g.panelNameConst.soulJadeWashOpenItemSlotPanel end end)
_R("game/modules/heroSoulJade/component/SoulStoneWashPanel",function(...) module(...,_SU"BasePanel",_PS)
SoulStoneWashDes=_RM"heroSoulJade.component.SoulStoneWashDes"
SoulStoneWashDesCellPer=_RM"heroSoulJade.component.SoulStoneWashDesCellPer"
ArmWashNoteCell=_RM"heroSoulJade.component.SoulStoneWashCell"
_B(_M,"ctor",2048,"_init",805,"_initLayout",5255,"_setLayout",5452,"createMapBg",519)
function getWashNoteData(a)
local b=g.databaseManager.hunyuXilianInfoReader:getAllIds()
local c={}
local d={}
for e=1,#b do
local f=g.databaseManager.hunyuXilianInfoReader:getRowById(b[e])
for h=1,10 do
if f["value_"..h]then
d[h]={}
d[h].quality=h
d[h].per=f["pro_"..h]/100 .."%"
end
end
table.insert(c,{des=f.des,maxValue=f.per and f.max_value/100 .."%"or f.max_value})
end
return c,d
end
_B(_M,"dispose",107)
function getName(a)return g.panelNameConst.soulJadeWashPanel end end)
_R("game/modules/heroSoulJade/component/SoulStoneWashTips",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ArmWashNoteCell=_RM"heroSoulJade.component.SoulStoneWashCell"
SoulStoneConst=_RM"heroSoulJade.SoulStoneConst"
_B(_M,"ctor",4729)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_hunyu_hunli_shuoming")
a:addWidget(a.panel)
a:setOutSideClose(true,true,true)
a.listview=a.panel:getUIByName("ListView_shuoming")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,ArmWashNoteCell,30,4,0,0,0)
local b=g.databaseManager.hunyuInfoReader:getRowById(a.item["templateId"]).xilian_value
local c=g.databaseManager.hunyuInfoReader:getRowById(a.item["templateId"]).xilian_point
local d={}
for e,f in pairs(b)do
d[e]=SoulStoneConst.QUALITY_COLOR[f]..lang("translate_4183")..c[e]..lang("ui_4710")
end
a._listViewAdapter:resetData(d)
a.panel:setAnchorPoint(ccp(0,1))
a.pos=a.panel:convertToNodeSpace(a.pos)
a.panel:setPosition(ccp(600,a.pos.y))
a.panel:setScale(0.3)
a.panel:runAction(CCScaleTo:create(0.1,1))
end
_B(_M,"createTabEvent",533,"createTabSound",533,"close",5857,"clickOutSideHandler",1533,"dispose",2941)
function getName(a)return g.panelNameConst.soulJadeWashTips end end)
_R("game/modules/heroSoulJade/component/soulPowCompont/SoulStoneSoulPowTipsCell1",function(...) module(...,_SU"BaseUI",_PS)_titleLbl=nil
function ctor(a)a:initLayout()end
function ctor(a)a:initLayout()end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hunyu_directive_cell4")
a:addChild(a.panel)
a._labelName=a.panel:getUIByName("Label_cell4")
a._labelNum=a.panel:getUIByName("Label_num4")
local b=a.panel:getSize()
print("yxw print ----11111 ",a.panel:getSize().width,a.panel:getSize().height)
a:setSize(CCSize(a.panel:getSize().width,a.panel:getSize().height))
end
function _initGift(a,b)
a._data=b
a._labelName:setText(a._data.dbItem.name..lang("ui_4715"))
a._labelNum:setText(a._data._soulPow)
end
_B(_M,"update",2,"createInstance",239) end)
_R("game/modules/heroSoulJade/component/soulPowCompont/SoulStoneSoulPowTipsCell2",function(...) module(...,_SU"BaseUI",_PS)_titleLbl=nil
function ctor(a)a:initLayout()end
function ctor(a)a:initLayout()end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_hunyu_directive_cell5")
a:addChild(a.panel)
a:setSize(CCSize(a.panel:getSize().width,a.panel:getSize().height))
end
_B(_M,"_initGift",519,"update",2,"createInstance",239) end)
_R("game/modules/heroSoulJade/component/washDorectionCell/SoulStoneWashDireCell1",function(...) module(...,_SU"BaseListViewCell",_PS)
SoulStoneConst=_RM"heroSoulJade.SoulStoneConst"
data=nil
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_hunyu_directive_cell1")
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
local c=g.databaseManager.hunyuXilianInfoReader:getRowById(a.data.attr_id)
local d=g.databaseManager.affixReader:getAffixNameById(c.affix_id)
a.label_att_name:setText(d)
a.label_att_num:setText((a.data.attr_type==1 and a.data.attr_num/10000*100 or a.data.attr_num)..(a.data.attr_type==1 and"%"or""))
local e=math.ceil(a.data.att_per)
if e==100 and a.data.att_per~=100 then
e=99
end
a.label_att_per:setText("("..e.."%)")
end
_B(_M,"setQualityColor",6061,"setTipShow",3864,"dispose",1681) end)
_R("game/modules/heroSoulJade/component/washDorectionCell/SoulStoneWashDireCell2",function(...) module(...,_SU"BaseListViewCell",_PS)
data=nil
SoulStoneConst=_RM"heroSoulJade.SoulStoneConst"
function ctor(a)
super.ctor(a)
a._panel=g.baseJsonUI:new("UI_hunyu_directive_cell2")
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
_R("game/modules/heroSoulJade/component/washDorectionCell/SoulStoneWashDireCell3",function(...) module(...,_SU"BaseListViewCell",_PS)
SoulStoneProxy=_RM"heroSoulJade.SoulStoneProxy"
UIEffectUtil=_RU"UIEffectUtil"
data=nil
function ctor(a)
super.ctor(a)
a._proxy=SoulStoneProxy:ins()
a._panel=g.baseJsonUI:new("UI_hunyu_directive_cell3")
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
_B(_M,"clickFunc",4684,"setData",4521,"updateCell",7061,"dispose",962) end)
