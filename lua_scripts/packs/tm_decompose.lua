local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RT=_P.rt local _RS=_P.rs local _RU=_P.ru
_R("game/game_TM/modules_TM/decompose/DecomposePanel",function(...) module(...,_SU"BasePanel",_PS)DecomposeProxy=_RT"decompose.DecomposeProxy"RefineryItemPanel=_RT"decompose.refinery.RefineryItemPanel"RebornItemPanel=_RT"decompose.reborn.RebornItemPanel"DecomposeConst=_RT"decompose.decomposeConst.DecomposeConst"ComposeItemPanel=_RT"decompose.compose.ComposeItemPanel"ResourcesFreeCombineUI=_RT"uiModule.ResourcesFreeCombineUI"DecomposeButtonsCell=_RT"decompose.buttonCell.DecomposeButtonsCell"UIEffectUtil=require"ui.UIEffectUtil"RED_ICON_X=35 RED_ICON_Y=25 REFINERY_DOWN_EFFECT="common/wujianglianhua_down"REFINERY_UP_EFFECT="common/wujianglianhua_up"COMPOSE_LANGUANG="decompose/baowuhecheng_languang_1"COMPOSE_FAZHEN="decompose/baowuhecheng_fazhen_1"COMPOSE_BAOGUANG_DOWN="decompose/baowuhecheng_baoguang_down"COMPOSE_BAOGUANG_UP="decompose/baowuhecheng_baoguang_up"COMPOSE_ITEM="decompose/baowuhecheng_ui_1"COMPOSE_GUANGQIU="decompose/baowuhecheng_guangqiu_1"NEWEFFECT="common/newziUI"
function ctor(a,b,c)super.ctor(a,b)a.proxy=DecomposeProxy:ins()if c then a._index=c.index or 3 else a._index=3 end a.proxy:checkDataAvialable(function(...)a:dataReady()end)end
_B(_M,"dataReady",4749,"initLayout",7640)
_BT(_M,"regNote",5546,"removeNote",4609)
_B(_M,"updateRedPoint",4597)
_BT(_M,"addHeroRedIcon",6921,"addArmRedIcon",6914,"addGodRedIcon",6918,"addAwakeRedIcon",6915,"addPetRedIcon",6919,"addBrochureRedIcon",6916,"addGodAnimalRedIcon",6917,"addComposeRedIcon",6920)
_B(_M,"createRedIcon",5213,"createTabEvent",2446,"createTabSound",1822)
function clearVisible(a)if a.refinery_hero_tip then a.refinery_hero_tip:setVisible(false)end if a.refinery_arm_tip then a.refinery_arm_tip:setVisible(false)end if a.reborn_hero_tip then a.reborn_hero_tip:setVisible(false)end if a.refinery_awake_tip then a.refinery_awake_tip:setVisible(false)end if a.reborn_arm_tip then a.reborn_arm_tip:setVisible(false)end if a.reborn_arm_tip2 then a.reborn_arm_tip2:setVisible(false)end if a.reborn_arm_tip3 then a.reborn_arm_tip3:setVisible(false)end if a.reborn_treasure_tip then a.reborn_treasure_tip:setVisible(false)end if a.reborn_treasure_tip2 then a.reborn_treasure_tip2:setVisible(false)end if a.compose_treasure_tip then a.compose_treasure_tip:setVisible(false)end if a.reborn_awake_tip then a.reborn_awake_tip:setVisible(false)end if a.reborn_awake_tip2 then a.reborn_awake_tip2:setVisible(false)end if a.reborn_spirit_tip then a.reborn_spirit_tip:setVisible(false)end if a.reborn_spirit_tip2 then a.reborn_spirit_tip2:setVisible(false)end if a.refinery_pet_tip then a.refinery_pet_tip:setVisible(false)end if a.reborn_pet_tip then a.reborn_pet_tip:setVisible(false)end if a.refinery_spirit_tip then a.refinery_spirit_tip:setVisible(false)end if a.reborn_god_tip then a.reborn_god_tip:setVisible(false)end if a.refinery_god_tip then a.refinery_god_tip:setVisible(false)end if a.reborn_god_animal_tip then a.reborn_god_animal_tip:setVisible(false)end if a.refinery_god_animal_tip then a.refinery_god_animal_tip:setVisible(false)end if a.reborn_brochure_tip then a.reborn_brochure_tip:setVisible(false)end if a.refinery_brochure_tip then a.refinery_brochure_tip:setVisible(false)end if a.reborn_player_tip then a.reborn_player_tip:setVisible(false)end if a.refinery_yanWu_tip then a.refinery_yanWu_tip:setVisible(false)end if a.reborn_counsellorArm_tip then a.reborn_counsellorArm_tip:setVisible(false)end if a.reborn_soulStone_tip then a.reborn_soulStone_tip:setVisible(false)end if a.reborn_soulJade_tip then a.reborn_soulJade_tip:setVisible(false)end end
function updateStatus(a,b)local c=a.buttonsCell.tabButtons.currentBtn:getTag()if b and b.data.tag then c=b.data.tag a.buttonsCell:setDefault(b.data.name)end a.currentSelectedButton=c a._resourcesUI:regInfo()a:clearVisible()local d=""if c==DecomposeConst.BUTTON_REFINERY_HERO then d=string.format("%spublic_word_wujianghuishou.png",g.resPathConst.PublicWordSource)if a.refinery_hero_tip==nil then a.refinery_hero_tip=a:createTipText(lang"decompose_refinery_hero_tip",lang"decompose_refinery_soul",lang"decompose_tip_note",lang"decompose_tip_res")a.panel_des:addChild(a.refinery_hero_tip)end a.refinery_hero_tip:setVisible(true)a:initRefineryItem()a._resourcesUI:regInfo{g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.HERO_SOUL}g.util:performWithDelay(a,function()a.listview:jumpToLeft()end,1/60)elseif c==DecomposeConst.BUTTON_REFINERY_ARM then d=string.format("%spublic_word_zhuangbeihuishou.png",g.resPathConst.PublicWordSource)if a.refinery_arm_tip==nil then a.refinery_arm_tip=a:createTipText2(lang"decompose_refinery_arm_tip",lang"decompose_refinery_arm_pre",lang"decompose_refinery_tower",lang"decompose_tip_note",lang"decompose_tip_res")a.panel_des:addChild(a.refinery_arm_tip)end a.refinery_arm_tip:setVisible(true)a:initRefineryItem()a._resourcesUI:regInfo{g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.TOWER_COIN}g.util:performWithDelay(a,function()a.listview:jumpToLeft()end,1/60)elseif c==DecomposeConst.BUTTON_REBORN_HERO then d=string.format("%spublic_word_wujiangchongsheng.png",g.resPathConst.PublicWordSource)if a.reborn_hero_tip==nil then a.reborn_hero_tip=a:createTipText(lang"decompose_reborn_hero_tip",lang"decompose_reborn_hero_fragment",lang"decompose_tip_note",lang"decompose_tip_res")a.panel_des:addChild(a.reborn_hero_tip)end a.reborn_hero_tip:setVisible(true)a:initRebornItem()a._resourcesUI:regInfo{g.priceTypeConst.COPPER}g.util:performWithDelay(a,function()a.listview:jumpToLeft()end,1/60)elseif c==DecomposeConst.BUTTON_REBORN_ARM then d=string.format("%spublic_word_zhuangbeichongsheng.png",g.resPathConst.PublicWordSource)if a.reborn_arm_tip==nil then a.reborn_arm_tip=a:createTipText(lang"decompose_reborn_arm_tip",lang"decompose_reborn_arm_fragment",lang"decompose_tip_note",lang"decompose_tip_res")a.panel_des:addChild(a.reborn_arm_tip)end if a.reborn_arm_tip2==nil then a.reborn_arm_tip2=a:createTipText(lang"translate_909")a.reborn_arm_tip2:setPositionY(-30)a.panel_des:addChild(a.reborn_arm_tip2)end if a.reborn_arm_tip3==nil then a.reborn_arm_tip3=a:createTipText(lang"translate_1616")a.reborn_arm_tip3:setPositionY(-60)a.panel_des:addChild(a.reborn_arm_tip3)end a.reborn_arm_tip:setVisible(true)a.reborn_arm_tip2:setVisible(true)a.reborn_arm_tip3:setVisible(true)a:initRebornItem()a._resourcesUI:regInfo{g.priceTypeConst.COPPER}g.util:performWithDelay(a,function()a.listview:jumpToLeft()end,1/60)elseif c==DecomposeConst.BUTTON_REBORN_TREASURE then d=string.format("%spublic_word_peishichongshen.png",g.resPathConst.PublicWordSource)if a.reborn_treasure_tip==nil then a.reborn_treasure_tip=a:createTipText(lang"decompose_reborn_treasure_tip",lang"decompose_reborn_treasure",lang"decompose_tip_note",lang"decompose_tip_res")a.panel_des:addChild(a.reborn_treasure_tip)end if a.reborn_treasure_tip2==nil then a.reborn_treasure_tip2=a:createTipText(lang"decompose_reborn_treasure_tip2")a.reborn_treasure_tip2:setPositionY(-30)a.panel_des:addChild(a.reborn_treasure_tip2)end a.reborn_treasure_tip:setVisible(true)a.reborn_treasure_tip2:setVisible(true)a:initRebornItem()a._resourcesUI:regInfo{g.priceTypeConst.COPPER}g.util:performWithDelay(a,function()a.listview:jumpToLeft()end,1/60)elseif c==DecomposeConst.BUTTON_COMPOSE_TREASURE then d=string.format("%spublic_word_peishihecheng.png",g.resPathConst.PublicWordSource)if a.compose_treasure_tip==nil then a.compose_treasure_tip=a:createTipText(lang"decompose_compose_treasure_tip1",lang"decompose_compose_treasure_tip2",lang"decompose_compose_treasure_tip3",lang"decompose_compose_treasure_tip4",lang"decompose_compose_treasure_tip5")a.panel_des:addChild(a.compose_treasure_tip)end a.compose_treasure_tip:setVisible(true)a:initComposeItem()g.util:performWithDelay(a,function()a.listview:jumpToLeft()end,1/60)elseif c==DecomposeConst.BUTTON_REFINERY_AWAKE then d=string.format("%spublic_word_baowuhuishou.png",g.resPathConst.PublicWordSource)if a.refinery_awake_tip==nil then a.refinery_awake_tip=a:createTipText(lang"decompose_refinery_awake_tip",lang"decompose_refinery_awake",lang"decompose_tip_note",lang"decompose_tip_res")a.panel_des:addChild(a.refinery_awake_tip)end a.refinery_awake_tip:setVisible(true)a:initRefineryItem()a._resourcesUI:regInfo{g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.REBEL_COIN}g.util:performWithDelay(a,function()a.listview:jumpToLeft()end,1/60)elseif c==DecomposeConst.BUTTON_REBORN_AWAKE then d=string.format("%spublic_word_baowuchongsheng.png",g.resPathConst.PublicWordSource)if a.reborn_awake_tip==nil then a.reborn_awake_tip=a:createTipText(lang"decompose_reborn_awake_tip",lang"decompose_reborn_awake",lang"decompose_tip_note",lang"decompose_tip_res")a.panel_des:addChild(a.reborn_awake_tip)end if a.reborn_awake_tip2==nil then a.reborn_awake_tip2=a:createTipText(lang"decompose_reborn_awake_tip2")a.reborn_awake_tip2:setPositionY(-30)a.panel_des:addChild(a.reborn_awake_tip2)end a.reborn_awake_tip:setVisible(true)a.reborn_awake_tip2:setVisible(true)a:initRebornItem()a._resourcesUI:regInfo{g.priceTypeConst.COPPER}g.util:performWithDelay(a,function()a.listview:jumpToLeft()end,1/60)elseif c==DecomposeConst.BUTTON_REBORN_SPIRIT then d=string.format("%spublic_word_zhanhunchongsheng.png",g.resPathConst.PublicWordSource)if a.reborn_spirit_tip==nil then a.reborn_spirit_tip=a:createTipText(lang"decompose_reborn_spirit_tip",lang"decompose_reborn_spirit",lang"decompose_tip_note",lang"decompose_tip_res")a.panel_des:addChild(a.reborn_spirit_tip)end if a.reborn_spirit_tip2==nil then a.reborn_spirit_tip2=a:createTipText(lang"translate_1649")a.reborn_spirit_tip2:setPositionY(-30)a.panel_des:addChild(a.reborn_spirit_tip2)end a.reborn_spirit_tip:setVisible(true)a.reborn_spirit_tip2:setVisible(true)a:initRebornItem()a._resourcesUI:regInfo{g.priceTypeConst.SPIRIT_COIN,g.priceTypeConst.EXECUTION,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}g.util:performWithDelay(a,function()a.listview:jumpToRight()end,1/60)elseif c==DecomposeConst.BUTTON_REFINERY_PET then d=string.format("%spublic_word_chongwuhuishou.png",g.resPathConst.PublicWordSource)if a.refinery_pet_tip==nil then a.refinery_pet_tip=a:createTipText(lang"decompose_refinery_pet_tip",lang"decompose_refinery_pet",lang"decompose_tip_note",lang"decompose_tip_res")a.panel_des:addChild(a.refinery_pet_tip)end a.refinery_pet_tip:setVisible(true)a:initRefineryItem()a._resourcesUI:regInfo{g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.PET_COIN}local e=100*(a.buttonsCell.bt_refinery_pet:getPositionX()/a.buttonsCell:getSize().width)g.util:performWithDelay(a,function()a.listview:jumpToPercentHorizontal(e)end,1/60)elseif c==DecomposeConst.BUTTON_REBORN_PET then d=string.format("%spublic_word_chongwuchongsheng.png",g.resPathConst.PublicWordSource)if a.reborn_pet_tip==nil then a.reborn_pet_tip=a:createTipText(lang"decompose_reborn_pet_tip",lang"decompose_reborn_pet",lang"decompose_tip_note",lang"decompose_tip_res")a.panel_des:addChild(a.reborn_pet_tip)end a.reborn_pet_tip:setVisible(true)a:initRebornItem()a._resourcesUI:regInfo{g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.PET_COIN}local f=100*(a.buttonsCell.bt_refinery_pet:getPositionX()/a.buttonsCell:getSize().width)g.util:performWithDelay(a,function()a.listview:jumpToPercentHorizontal(f)end,1/60)elseif c==DecomposeConst.BUTTON_REFINERY_SPIRIT then d=string.format("%spublic_word_zhanhunhuishou.png",g.resPathConst.PublicWordSource)if a.refinery_spirit_tip==nil then a.refinery_spirit_tip=a:createTipText(lang"decompose_refinery_spirit_tip",lang"decompose_refinery_spirit",lang"decompose_tip_note",lang"decompose_tip_res")a.panel_des:addChild(a.refinery_spirit_tip)end a.refinery_spirit_tip:setVisible(true)a:initRefineryItem()a._resourcesUI:regInfo{g.priceTypeConst.SPIRIT_COIN,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,{g.priceTypeConst.ITEM,19005}}local h=100*(a.buttonsCell.bt_refinery_pet:getPositionX()/a.buttonsCell:getSize().width)g.util:performWithDelay(a,function()a.listview:jumpToPercentHorizontal(h)end,1/60)elseif c==DecomposeConst.BUTTON_REFINERY_GOD then d=string.format("%spublic_word_godarmhuishou.png",g.resPathConst.PublicWordSource)if a.refinery_god_tip==nil then a.refinery_god_tip=a:createTipText(lang"translate_910",lang"translate_911",lang"translate_3814",lang"decompose_tip_res")a.panel_des:addChild(a.refinery_god_tip)end a.refinery_god_tip:setVisible(true)a:initRefineryItem()a._resourcesUI:regInfo{g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.GODARM_COIN}g.util:performWithDelay(a,function()a.listview:jumpToRight()end,1/60)elseif c==DecomposeConst.BUTTON_REBORN_GOD then d=string.format("%spublic_word_godarmchongsheng.png",g.resPathConst.PublicWordSource)if a.reborn_god_tip==nil then a.reborn_god_tip=a:createTipText(lang"translate_912",lang"translate_913",lang"translate_3814",lang"decompose_tip_res")a.panel_des:addChild(a.reborn_god_tip)end a.reborn_god_tip:setVisible(true)a:initRebornItem()a._resourcesUI:regInfo{g.priceTypeConst.COPPER}g.util:performWithDelay(a,function()a.listview:jumpToRight()end,1/60)elseif c==DecomposeConst.BUTTON_REFINERY_GOD_ANIMAL then d=string.format("%spublic_word_shenshouhuishou.png",g.resPathConst.PublicWordSource)if a.refinery_god_animal_tip==nil then a.refinery_god_animal_tip=a:createTipText(lang"translate_1160",lang"ui_3726",lang"translate_3814",lang"decompose_tip_res")a.panel_des:addChild(a.refinery_god_animal_tip)end a.refinery_god_animal_tip:setVisible(true)a:initRefineryItem()a._resourcesUI:regInfo{g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.GODANIMAL_COIN}g.util:performWithDelay(a,function()a.listview:jumpToRight()end,1/60)elseif c==DecomposeConst.BUTTON_REBORN_GOD_ANIMAL then d=string.format("%spublic_word_shenshouchongsheng.png",g.resPathConst.PublicWordSource)if a.reborn_god_animal_tip==nil then a.reborn_god_animal_tip=a:createTipText(lang"translate_1162",lang"translate_1163",lang"translate_3814",lang"decompose_tip_res")a.panel_des:addChild(a.reborn_god_animal_tip)end a.reborn_god_animal_tip:setVisible(true)a:initRebornItem()a._resourcesUI:regInfo{g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.GODANIMAL_COIN}g.util:performWithDelay(a,function()a.listview:jumpToRight()end,1/60)elseif c==DecomposeConst.BUTTON_REFINERY_BROCHURE then d=string.format("%spublic_word_jinnanghuishou.png",g.resPathConst.PublicWordSource)if a.refinery_brochure_tip==nil then a.refinery_brochure_tip=a:createTipText(lang"translate_1549",lang"translate_1550",lang"translate_3814",lang"decompose_tip_res")a.panel_des:addChild(a.refinery_brochure_tip)end a.refinery_brochure_tip:setVisible(true)a:initRefineryItem()a._resourcesUI:regInfo{g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.BROCHURE_COIN}g.util:performWithDelay(a,function()a.listview:jumpToRight()end,1/60)elseif c==DecomposeConst.BUTTON_REBORN_BROCHURE then d=string.format("%spublic_word_jinnangchongsheng.png",g.resPathConst.PublicWordSource)if a.reborn_brochure_tip==nil then a.reborn_brochure_tip=a:createTipText(lang"translate_1551",lang"translate_1552",lang"translate_3814",lang"decompose_tip_res")a.panel_des:addChild(a.reborn_brochure_tip)end a.reborn_brochure_tip:setVisible(true)a:initRebornItem()a._resourcesUI:regInfo{g.priceTypeConst.COPPER,g.priceTypeConst.GOLD,g.priceTypeConst.BROCHURE_COIN}g.util:performWithDelay(a,function()a.listview:jumpToRight()end,1/60)elseif c==DecomposeConst.BUTTON_REFINERY_YANWU then d=string.format("%spublic_word_yanwuhuishou.png",g.resPathConst.PublicWordSource)if a.refinery_yanWu_tip==nil then a.refinery_yanWu_tip=a:createTipText(lang"translate_3431",lang"ui_4019",lang"translate_3814",lang"decompose_tip_res")a.panel_des:addChild(a.refinery_yanWu_tip)end a.refinery_yanWu_tip:setVisible(true)a:initRefineryItem()a._resourcesUI:regInfo{g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}g.util:performWithDelay(a,function()a.listview:jumpToRight()end,1/60)elseif c==DecomposeConst.BUTTON_REBORN_COUNSELLOR_ARM then d=string.format("%spublic_word_junshichongsheng1.png",g.resPathConst.PublicWordSource)if a.reborn_counsellorArm_tip==nil then a.reborn_counsellorArm_tip=a:createTipText(lang"translate_3574",lang"translate_3575",lang"translate_3814",lang"decompose_tip_res")a.panel_des:addChild(a.reborn_counsellorArm_tip)end a.reborn_counsellorArm_tip:setVisible(true)a:initRebornItem()a._resourcesUI:regInfo{g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}g.util:performWithDelay(a,function()a.listview:jumpToRight()end,1/60)elseif c==DecomposeConst.BUTTON_REBORN_SOUL_STONE then d=string.format("%spublic_word_hunshichongsheng.png",g.resPathConst.PublicWordSource)if a.reborn_soulStone_tip==nil then a.reborn_soulStone_tip=a:createTipText(lang"translate_3702",lang"ui_4213",lang"translate_3814",lang"decompose_tip_res")a.panel_des:addChild(a.reborn_soulStone_tip)end a.reborn_soulStone_tip:setVisible(true)a:initRebornItem()a._resourcesUI:regInfo{g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}g.util:performWithDelay(a,function()a.listview:jumpToRight()end,1/60)elseif c==DecomposeConst.BUTTON_REBORN_SOUL_JADE then d=string.format("%shunyuchongsheng.png",g.resPathConst.PublicWordSource)if a.reborn_soulJade_tip==nil then a.reborn_soulJade_tip=a:createTipText(lang"translate_4186",lang"ui_4713",lang"translate_3814",lang"decompose_tip_res")a.panel_des:addChild(a.reborn_soulJade_tip)end a.reborn_soulJade_tip:setVisible(true)a:initRebornItem()a._resourcesUI:regInfo{g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}g.util:performWithDelay(a,function()a.listview:jumpToRight()end,1/60)end a.img_word:loadTexture(d)end
_B(_M,"createTipText2",8087,"createTipText",7977,"initRefineryItem",6268,"initRebornItem",5954,"initComposeItem",5256,"clearItem",5884,"disposeItem",5450,"backPanel",1293,"shakeScreen",192)
function dispose(a)sendNotification(g.noteConst_TM.NOTE_DISCOVER_START_MOVE)a:unloadEffect()a:disposeItem()a:removeNote()if a._resourcesUI then a._resourcesUI:dispose()a._resourcesUI=nil end if a.awakeRedIcon then a.awakeRedIcon:removeFromParentAndCleanup(true)a.awakeRedIcon=nil end if a.heroRedIcon then a.heroRedIcon:removeFromParentAndCleanup(true)a.heroRedIcon=nil end if a.armRedIcon then a.armRedIcon:removeFromParentAndCleanup(true)a.armRedIcon=nil end if a.godRedIcon then a.godRedIcon:removeFromParentAndCleanup(true)a.godRedIcon=nil end if a.composeRedIcon then a.composeRedIcon:removeFromParentAndCleanup(true)a.composeRedIcon=nil end if a.petRedIcon then a.petRedIcon:removeFromParentAndCleanup(true)a.petRedIcon=nil end if a.godAnimalRedIcon then a.godAnimalRedIcon:removeFromParentAndCleanup(true)a.godAnimalRedIcon=nil end if a.brochureRedIcon then a.brochureRedIcon:removeFromParentAndCleanup(true)a.brochureRedIcon=nil end a.panel=nil a.layer=nil a.proxy=nil end
_BT(_M,"getName",392)
if not _patchedRecheck4LoadRes_scripts_game_game_TM_modules_TM_decompose_DecomposePanel_lua_V1 then _patchedRecheck4LoadRes_scripts_game_game_TM_modules_TM_decompose_DecomposePanel_lua_V1=true function loadEffect(a)g.assetManager:loadRes"common/wujianglianhua_down"g.assetManager:loadRes"common/wujianglianhua_up"g.assetManager:loadRes"decompose/baowuhecheng_languang_1"g.assetManager:loadRes"decompose/baowuhecheng_fazhen_1"g.assetManager:loadRes"decompose/baowuhecheng_baoguang_down"g.assetManager:loadRes"decompose/baowuhecheng_baoguang_up"g.assetManager:loadRes"decompose/baowuhecheng_ui_1"g.assetManager:loadRes"decompose/baowuhecheng_guangqiu_1"g.assetManager:loadRes"common/newziUI"end function unloadEffect(a)g.assetManager:removeRes"common/wujianglianhua_down"g.assetManager:removeRes"common/wujianglianhua_up"g.assetManager:removeRes"decompose/baowuhecheng_languang_1"g.assetManager:removeRes"decompose/baowuhecheng_fazhen_1"g.assetManager:removeRes"decompose/baowuhecheng_baoguang_down"g.assetManager:removeRes"decompose/baowuhecheng_baoguang_up"g.assetManager:removeRes"decompose/baowuhecheng_ui_1"g.assetManager:removeRes"decompose/baowuhecheng_guangqiu_1"g.assetManager:removeRes"common/newziUI"end end end)
_R("game/game_TM/modules_TM/decompose/DecomposeProxy",function(...) module(...,_SC"BaseProxy",_PS)
BagConsts=_RM"bag.BagConst.BagConsts"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
DecomposeConst=_RT"decompose.decomposeConst.DecomposeConst"
HeroInfo=require("game.game_TM.struct_TM.hero.HeroInfo")
currentSelectedNum=nil
selectedItemsMap=nil
selectedItemsTmpMap=nil
currentSelectedType=nil
ONE_BTN_REFINERY_MAX_NUM=100
_ins=nil
_B(_M,"ins",951,"ctor",2813)
_BT(_M,"essentialData",2456)
_B(_M,"mapToTable",3524,"selectedDataByType",7821)
_BT(_M,"getHero",5170,"getPet",4996,"getRefineryPet",5966)
_B(_M,"getSelectedHero",1331)
_BT(_M,"getHeroAutoMode",6505,"getArm",3706)
_B(_M,"getSelectedAwake",1332,"getSelectedArm",1329,"getSelectedComposeTreasure",1330,"getSelectedSpirit",1336,"getSelectedYanWu",1337,"getSelectedBrochure",1333,"getSelectedPet",1335,"getSelectedGod",6725,"getSelectedGodAnimal",1334)
_BT(_M,"getAwakeAutoMode",6108)
_B(_M,"getPetAutoMode",5163)
_BT(_M,"getRefineryBrochureAutoMode",6706)
_B(_M,"getArmAutoMode",5162,"getComposeTreasureAutoMode",7301)
_BT(_M,"checkComposeQuality",4221,"getAwake",5455,"getRefineryAwake",6241,"getSpirit",2973)
_B(_M,"getRefinerySpirit",5064)
function getRefinerySpiritAutoMode(a)return a:getRefinerySpirit()end
_BT(_M,"getYanWu",2974)
_B(_M,"getRefineryYanWu",4292,"getRefineryYanWuAutoMode",5704,"getRefineryGodAutoMode",6752,"getRefineryGodAnimalAutoMode",5558)
_BT(_M,"getTreasure",2455,"getArmFragment",2453,"getHeroFragment",2454)
function checkHasData(a,b)
if b==DecomposeConst.BUTTON_REFINERY_HERO then
return#a:getHero()>0
elseif b==DecomposeConst.BUTTON_REFINERY_ARM then
return#a:getArm()>0
elseif b==DecomposeConst.BUTTON_REBORN_HERO then
return#a:getRebornHero()>0
elseif b==DecomposeConst.BUTTON_REBORN_ARM then
return#a:getRebornArm()>0
elseif b==DecomposeConst.BUTTON_REBORN_TREASURE then
return#a:getRebornTreasure()>0
elseif b==DecomposeConst.BUTTON_COMPOSE_TREASURE then
return#a:getComposeTreasure()>0
elseif b==DecomposeConst.BUTTON_REFINERY_AWAKE then
return#a:getRefineryAwake()>0
elseif b==DecomposeConst.BUTTON_REBORN_AWAKE then
return#a:getRebornAwake()>0
elseif b==DecomposeConst.BUTTON_REBORN_SPIRIT then
return#a:getRebornSpirit()>0
elseif b==DecomposeConst.BUTTON_REFINERY_PET then
return#a:getRefineryPet()>0
elseif b==DecomposeConst.BUTTON_REBORN_PET then
return#a:getRebornPet()>0
elseif b==DecomposeConst.BUTTON_REFINERY_SPIRIT then
return#a:getRefinerySpirit()>0
elseif b==DecomposeConst.BUTTON_REFINERY_GOD then
return#a:getGod(true)>0
elseif b==DecomposeConst.BUTTON_REBORN_GOD then
return#a:getRebornGod()>0
elseif b==DecomposeConst.BUTTON_REFINERY_GOD_ANIMAL then
return#a:getRefineryGodAnimal()>0
elseif b==DecomposeConst.BUTTON_REBORN_GOD_ANIMAL then
return#a:getRebornGodAnimal()>0
elseif b==DecomposeConst.BUTTON_REBORN_BROCHURE then
return#a:getRebornBrochure()>0
elseif b==DecomposeConst.BUTTON_REFINERY_BROCHURE then
return#a:getRefineryBrochure()>0
elseif b==DecomposeConst.BUTTON_REFINERY_YANWU then
return#a:getRefineryYanWu()>0
elseif b==DecomposeConst.BUTTON_REBORN_COUNSELLOR_ARM then
return#a:getRebornCounsellorArm()>0
elseif b==DecomposeConst.BUTTON_REBORN_SOUL_STONE then
return#a:getRebornSoulStone()>0
elseif b==DecomposeConst.BUTTON_REBORN_SOUL_JADE then
return#a:getRebornSoulJade()>0
end
end
_B(_M,"pushItemInMap",7553,"popItemFromMap",7519,"saveSelectedMap",3899,"clearTmpItemMap",966,"readMapToTmp",5847)
function clearMap(a)a.selectedItemsMap={}end
_B(_M,"getSelectedItemsTb",3500,"autoSelected",6527,"autoSelectedForOneBtn",6429)
_BT(_M,"getRefineryMaxNum",3605,"checkIsTen",2148)
_B(_M,"rebornArmInterFace",4118)
_BT(_M,"onRebornArmInterFace",2187,"rebornArmMethodName",296)
_B(_M,"rebornTreasureInterFace",4123)
_BT(_M,"onRebornTreasureInterFace",2187,"rebornTreasueMethodName",303)
function getRebornCheck(a,b,c,d)
local e=nil
local f=0
local h={}
if c==DecomposeConst.BUTTON_REBORN_ARM then
if b[1]:isUpTrayGold()then
e=a:rebornTrayGoldArm(b)
elseif b[1]:isUpColorGold()then
e=a:rebornColorGoldArm(b)
elseif b[1]:isUpPurpleGold()then
e=a:rebornPurpleGoldArm(b)
elseif b[1]:isUpDarkGold()then
e=a:rebornDarkGoldArm(b)
elseif b[1].to_evolve_tid and b[1]:isGoldMax()then
e=a:rebornGoldAndEvolveArm(b)
elseif b[1]:isUpGold()then
e=a:rebornUpGoldArm(b)
elseif b[1].to_evolve_tid then
e=a:rebornEvolveArm(b)
else
if b[1].dbItem.quality==g.itemQualityConst.ITEN_QUALITY_RED then
e=a:rebornRedArm(b)
else
f,h=a:rebornArm(b)
e=a:itemComposeTable(a:armDecompose({[b[1].dbItem.id]=1}),a:armDecompose(h),f)
end
end
elseif c==DecomposeConst.BUTTON_REBORN_TREASURE then
if b[1]:isUpTrayGold()then
e=a:rebornUpTrayGoldTreasure(b)
elseif b[1]:isUpColorGold()then
e=a:rebornUpColorGoldTreasure(b)
elseif b[1]:isUpPurpleGold()then
e=a:rebornUpPurpleGoldTreasure(b)
elseif b[1]:isUpDarkGold()then
e=a:rebornUpDarkGoldTreasure(b)
elseif b[1]:isUpGold()then
e=a:rebornUpGoldTreasure(b)
else
e=a:rebornTreasure(b)
end
elseif c==DecomposeConst.BUTTON_REBORN_HERO then
if b[1]:isUpGildGold()then
e=a:rebornUpGildGoldHero(b)
elseif b[1]:isUpTrayGold()then
e=a:rebornUpTrayGoldHero(b)
elseif b[1]:isUpColorGold()then
e=a:rebornUpColorGoldHero(b)
elseif b[1]:isUpPurpleGold()then
e=a:rebornUpPurpleGoldHero(b)
elseif b[1]:isUpDarkGold()then
e=a:rebornUpDarkGoldHero(b)
elseif b[1]:isUpGold()then
e=a:rebornUpGoldHero(b)
elseif b[1].isProtagonist or b[1].upgrade_level>0 or b[1]:isAwaked()or b[1]:isUpPill()then
e=a:rebornSpecialHero(b,d)
else
local i={}
f,h,i=a:rebornHero(b)
for j,k in pairs(i)do
if j==b[1]:getUnUpgradeHtid()or b[1].record.id then
i[j]=k>1 and k-1 or nil
e=a:itemComposeTable(h,a:heroDecompose(i),f)
table.insert(e,{g.priceTypeConst.HERO,j,1})
return e
end
end
e=a:itemComposeTable(h,a:heroDecompose(i),f)
end
elseif c==DecomposeConst.BUTTON_REBORN_AWAKE then
if b[1]:isUpGildGold()then
e=a:rebornUpGildGoldAwake(b)
elseif b[1]:isUpTrayGold()then
e=a:rebornUpTrayGoldAwake(b)
elseif b[1]:isUpColorGold()then
e=a:rebornUpColorGoldAwake(b)
elseif b[1]:isUpPurpleGold()then
e=a:rebornUpPurpleGoldAwake(b)
elseif b[1]:isUpDarkGold()then
e=a:rebornUpDarkGoldAwake(b)
elseif b[1]:isUpGold()then
e=a:rebornUpGoldAwake(b)
else
if b[1].dbItem.quality==g.itemQualityConst.ITEN_QUALITY_RED then
e=a:rebornNewRedAwake(b)
else
f,h=a:rebornAwake(b)
e=a:itemComposeTable({},a:awakeDecompose(h),f)
end
end
elseif c==DecomposeConst.BUTTON_REBORN_SPIRIT then
if b[1].darkGold_rank>0 then
e=a:rebornDarkGoldSpirit(b)
elseif b[1].gold_rank>0 then
e=a:rebornGoldSpirit(b)
elseif b[1].dbItem.orange_arm_id then
e=a:rebornNewRedSpirit(b)
else
e=a:rebornSpirit(b)
end
elseif c==DecomposeConst.BUTTON_REBORN_GOD then
if b[1]:isUpTrayGold()then
e=a:rebornTrayGoldGod(b)
elseif b[1]:isUpColorGold()then
e=a:rebornColorGoldGod(b)
elseif b[1]:isUpPurpleGold()then
e=a:rebornPurpleGoldGod(b)
elseif b[1]:isUpDarkGold()then
e=a:rebornDarkGoldGod(b)
elseif b[1]:isUpRedGold()then
e=a:rebornOpGod(b)
else
e=a:rebornGod(b)
end
elseif c==DecomposeConst.BUTTON_REBORN_GOD_ANIMAL then
if b[1]:isUpTrayGold()then
e=a:rebornUpTrayGoldGodAnimal(b)
elseif b[1]:isUpColorGold()then
e=a:rebornUpColorGoldGodAnimal(b)
elseif b[1]:isUpPurpleGold()then
e=a:rebornPurpleGoldGodAnimal(b)
elseif b[1]:isUpDarkGold()then
e=a:rebornDarkGoldGodAnimal(b)
elseif b[1]:isRedOrGold()then
e=a:rebornUpRedGoldGodAnimal(b)
else
f,h=a:rebornGodAnimal(b)
e=a:itemComposeTable({},a:godAnimalDecompose(h),f)
end
elseif c==DecomposeConst.BUTTON_REBORN_PET then
if b[1]:isUpTrayGold()then
e=a:rebornUpTrayGoldPet(b)
elseif b[1]:isUpColorGold()then
e=a:rebornUpColorGoldPet(b)
elseif b[1]:isUpPurpleGold()then
e=a:rebornUpPurpleGoldPet(b)
elseif b[1]:isUpDarkGold()then
e=a:rebornUpDarkGoldPet(b)
elseif b[1]:isUpGold()then
e=a:rebornUpGoldPet(b)
elseif(b[1].break_level>0 and b[1].dbItem.quality==g.itemQualityConst.ITEN_QUALITY_RED)then
e=a:rebornSpecialPet(b)
elseif b[1].dbItem.befor_id then
f,h=a:rebornRedPet(b)
e=a:itemComposeTable({},a:petDecompose(h),f)
else
f,h=a:rebornPet(b)
e=a:itemComposeTable({},a:petDecompose(h),f)
end
elseif c==DecomposeConst.BUTTON_REBORN_BROCHURE then
if b[1]:isUpTrayGold()then
e=a:rebornUpTrayGoldBrochure(b)
elseif b[1]:isUpColorGold()then
e=a:rebornUpColorGoldBrochure(b)
elseif b[1]:isUpPurpleGold()then
e=a:rebornPurpleGoldBrochure(b)
elseif b[1]:isUpDarkGold()then
e=a:rebornDarkGoldBrochure(b)
elseif b[1]:isRedOrGold()then
e=a:rebornRedGoldBrochure(b)
else
f,h=a:rebornBrochure(b)
e=a:itemComposeTable({},a:brochureDecompose(h),f)
end
elseif c==DecomposeConst.BUTTON_REBORN_COUNSELLOR_ARM then
if b[1]:isReinforced()or b[1]:isAdvanced()then
e=a:rebornReinforcedCounsellorArm(b)
else
e=a:itemComposeTable({},a:counsellorArmDecompose({[b[1].dbItem.id]=1}),f)
end
elseif c==DecomposeConst.BUTTON_REBORN_SOUL_STONE then
if b[1].reinforce_level>1 or b[1].progress_level>0 then
e=a:rebornSoulStone(b)
end
elseif c==DecomposeConst.BUTTON_REBORN_SOUL_JADE then
if b[1].reinforce_level>1 or b[1].progress_level>0 then
e=a:rebornSoulJade(b)
end
end
return e
end
function rebornCheck(a,b,c,d)
local e=nil
local f=0
local h={}
if c==DecomposeConst.BUTTON_REBORN_ARM then
if b[1]:isUpTrayGold()then
e=a:rebornTrayGoldArm(b)
for i,j in pairs(b)do
j:trayGoldReborn()
end
elseif b[1]:isUpColorGold()then
e=a:rebornColorGoldArm(b)
for k,l in pairs(b)do
l:colorGoldReborn()
end
elseif b[1]:isUpPurpleGold()then
e=a:rebornPurpleGoldArm(b)
for m,n in pairs(b)do
n:purpleGoldReborn()
end
elseif b[1]:isUpDarkGold()then
e=a:rebornDarkGoldArm(b)
for o,p in pairs(b)do
p:darkGoldReborn()
end
elseif b[1].to_evolve_tid and b[1]:isGoldMax()then
e=a:rebornGoldAndEvolveArm(b)
for q,r in pairs(b)do
r:rebornGoldAndEvolve()
end
elseif b[1]:isUpGold()then
e=a:rebornUpGoldArm(b)
for s,t in pairs(b)do
t:goldReborn()
end
elseif b[1].to_evolve_tid then
e=a:rebornEvolveArm(b)
for u,v in pairs(b)do
v:rebornEvolve()
end
else
if b[1].dbItem.quality==g.itemQualityConst.ITEN_QUALITY_RED then
e=a:rebornRedArm(b)
for w,x in pairs(b)do
x:reborn()
end
else
f,h=a:rebornArm(b)
e=a:itemComposeTable(a:armDecompose({[b[1].dbItem.id]=1}),a:armDecompose(h),f)
end
end
elseif c==DecomposeConst.BUTTON_REBORN_TREASURE then
if b[1]:isUpTrayGold()then
e=a:rebornUpTrayGoldTreasure(b)
b[1]:trayGoldReborn()
elseif b[1]:isUpColorGold()then
e=a:rebornUpColorGoldTreasure(b)
b[1]:colorGoldReborn()
elseif b[1]:isUpPurpleGold()then
e=a:rebornUpPurpleGoldTreasure(b)
b[1]:purpleGoldReborn()
elseif b[1]:isUpDarkGold()then
e=a:rebornUpDarkGoldTreasure(b)
b[1]:darkGoldReborn()
elseif b[1]:isUpGold()then
e=a:rebornUpGoldTreasure(b)
for y,z in pairs(b)do
z:goldReborn()
end
else
e,f=a:rebornTreasure(b)
for A,B in pairs(b)do
B:reborn()
end
end
elseif c==DecomposeConst.BUTTON_REBORN_HERO then
if b[1]:isUpGildGold()then
local C,D=a:rebornUpGildGoldHero(b)
e=C
b[1]:gildGoldReborn(D and D-1 or nil)
elseif b[1]:isUpTrayGold()then
local E,F=a:rebornUpTrayGoldHero(b)
e=E
b[1]:trayGoldReborn(F and F-1 or nil)
elseif b[1]:isUpColorGold()then
local G,H=a:rebornUpColorGoldHero(b)
e=G
b[1]:colorGoldReborn(H and H-1 or nil)
elseif b[1]:isUpPurpleGold()then
local I,J=a:rebornUpPurpleGoldHero(b)
e=I
b[1]:purpleGoldReborn(J and J-1 or nil)
elseif b[1]:isUpDarkGold()then
local K,L=a:rebornUpDarkGoldHero(b)
e=K
b[1]:darkGoldReborn(L and L-1 or nil)
elseif b[1]:isUpGold()then
local M,N=a:rebornUpGoldHero(b)
e=M
b[1]:goldReborn(N and N-1 or nil)
elseif b[1].isProtagonist or b[1].upgrade_level>0 or b[1]:isAwaked()or b[1]:isUpPill()then
local O,P,Q,R=a:rebornSpecialHero(b,d)
e=O
b[1]:upgradeReborn(d,R and R-1 or nil)
else
local S={}
f,h,S=a:rebornHero(b)
local T=false
for U,V in pairs(S)do
if U==b[1]:getUnUpgradeHtid()or b[1].record.id then
T=true
S[U]=V>1 and V-1 or nil
end
end
e=a:itemComposeTable(h,a:heroDecompose(S),f)
if T then
table.insert(e,{g.priceTypeConst.HERO,b[1]:getUnUpgradeHtid()or b[1].record.id,1})
end
g.mainData_TM.herosData:delHeroInfo({b[1].hid})
end
elseif c==DecomposeConst.BUTTON_REBORN_AWAKE then
if b[1]:isUpGildGold()then
e=a:rebornUpGildGoldAwake(b)
b[1]:gildGoldReborn()
elseif b[1]:isUpTrayGold()then
e=a:rebornUpTrayGoldAwake(b)
b[1]:trayGoldReborn()
elseif b[1]:isUpColorGold()then
e=a:rebornUpColorGoldAwake(b)
b[1]:colorGoldReborn()
elseif b[1]:isUpPurpleGold()then
e=a:rebornUpPurpleGoldAwake(b)
b[1]:purpleGoldReborn()
elseif b[1]:isUpDarkGold()then
e=a:rebornUpDarkGoldAwake(b)
b[1]:darkGoldReborn()
elseif b[1]:isUpGold()then
e=a:rebornUpGoldAwake(b)
b[1]:goldReborn()
else
if b[1].dbItem.quality==g.itemQualityConst.ITEN_QUALITY_RED then
e=a:rebornNewRedAwake(b)
for W,X in pairs(b)do
X:reborn()
X:setProgressLevel(g.databaseManager_TM.currentConfigReader:getConfig()["redJewel_progress_lv_init"])
end
else
f,h=a:rebornAwake(b)
e=a:itemComposeTable({},a:awakeDecompose(h),f)
end
end
elseif c==DecomposeConst.BUTTON_REBORN_SPIRIT then
if b[1].darkGold_rank>0 then
e=a:rebornDarkGoldSpirit(b)
b[1]:rebornDarkGoldSpirit()
elseif b[1].gold_rank>0 then
e=a:rebornGoldSpirit(b)
b[1]:rebornGoldSpirit()
elseif b[1].dbItem.orange_arm_id then
e=a:rebornNewRedSpirit(b)
b[1]:rebornRedSpirit()
else
e=a:rebornSpirit(b)
for Y,Z in pairs(b)do
Z:reborn()
end
end
elseif c==DecomposeConst.BUTTON_REBORN_GOD then
if b[1]:isUpTrayGold()then
e=a:rebornTrayGoldGod(b)
b[1]:trayGoldReborn()
elseif b[1]:isUpColorGold()then
e=a:rebornColorGoldGod(b)
b[1]:colorGoldReborn()
elseif b[1]:isUpPurpleGold()then
e=a:rebornPurpleGoldGod(b)
b[1]:purpleGoldReborn()
elseif b[1]:isUpDarkGold()then
e=a:rebornDarkGoldGod(b)
b[1]:darkGoldReborn()
elseif b[1]:isUpRedGold()then
e=a:rebornOpGod(b)
b[1]:rebornRedGold()
else
e=a:rebornGod(b)
end
elseif c==DecomposeConst.BUTTON_REBORN_GOD_ANIMAL then
if b[1]:isUpTrayGold()then
e=a:rebornUpTrayGoldGodAnimal(b)
b[1]:trayGoldReborn()
elseif b[1]:isUpColorGold()then
e=a:rebornUpColorGoldGodAnimal(b)
b[1]:colorGoldReborn()
elseif b[1]:isUpPurpleGold()then
e=a:rebornPurpleGoldGodAnimal(b)
b[1]:rebornPurpleGold()
elseif b[1]:isUpDarkGold()then
e=a:rebornDarkGoldGodAnimal(b)
b[1]:rebornDarkGold()
elseif b[1]:isRedOrGold()then
e=a:rebornUpRedGoldGodAnimal(b)
b[1]:rebornRedGold()
else
f,h=a:rebornGodAnimal(b)
e=a:itemComposeTable({},a:godAnimalDecompose(h),f)
end
elseif c==DecomposeConst.BUTTON_REBORN_PET then
if b[1]:isUpTrayGold()then
e=a:rebornUpTrayGoldPet(b)
b[1]:trayGoldReborn()
elseif b[1]:isUpColorGold()then
e=a:rebornUpColorGoldPet(b)
b[1]:colorGoldReborn()
elseif b[1]:isUpPurpleGold()then
e=a:rebornUpPurpleGoldPet(b)
b[1]:purpleGoldReborn()
elseif b[1]:isUpDarkGold()then
e=a:rebornUpDarkGoldPet(b)
b[1]:darkGoldReborn()
elseif b[1]:isUpGold()then
e=a:rebornUpGoldPet(b)
b[1]:goldReborn()
elseif(b[1].break_level>0 and b[1].dbItem.quality==g.itemQualityConst.ITEN_QUALITY_RED)then
e=a:rebornSpecialPet(b)
for aa,ab in pairs(b)do
ab:reborn()
end
elseif b[1].dbItem.befor_id then
f,h=a:rebornRedPet(b)
e=a:itemComposeTable({},a:petDecompose(h),f)
else
f,h=a:rebornPet(b)
e=a:itemComposeTable({},a:petDecompose(h),f)
end
elseif c==DecomposeConst.BUTTON_REBORN_BROCHURE then
if b[1]:isUpTrayGold()then
e=a:rebornUpTrayGoldBrochure(b)
b[1]:trayGoldReborn()
elseif b[1]:isUpColorGold()then
e=a:rebornUpColorGoldBrochure(b)
b[1]:colorGoldReborn()
elseif b[1]:isUpPurpleGold()then
e=a:rebornPurpleGoldBrochure(b)
b[1]:rebornPurpleGold()
elseif b[1]:isUpDarkGold()then
e=a:rebornDarkGoldBrochure(b)
b[1]:rebornDarkGold()
elseif b[1]:isRedOrGold()then
e=a:rebornRedGoldBrochure(b)
b[1]:rebornRedGold()
else
f,h=a:rebornBrochure(b)
e=a:itemComposeTable({},a:brochureDecompose(h),f)
end
elseif c==DecomposeConst.BUTTON_REBORN_COUNSELLOR_ARM then
if b[1]:isReinforced()or b[1]:isAdvanced()then
e=a:rebornReinforcedCounsellorArm(b)
b[1]:reinforceReborn()
else
e=a:itemComposeTable({},a:counsellorArmDecompose({[b[1].dbItem.id]=1}),f)
end
elseif c==DecomposeConst.BUTTON_REBORN_SOUL_STONE then
if b[1].reinforce_level>1 or b[1].progress_level>0 then
e=a:rebornSoulStone(b)
b[1]:reborn()
end
elseif c==DecomposeConst.BUTTON_REBORN_SOUL_JADE then
if b[1].reinforce_level>1 or b[1].progress_level>0 then
e=a:rebornSoulJade(b)
b[1]:reborn()
end
end
g.rewardManager_TM:addRewardsByFixTb(e,false)
return e
end
_B(_M,"itemComposeTable",7390)
function awakeDecompose(a,b)
local c={}
for d,e in pairs(b)do
if g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_AWAKE then
local f=g.databaseManager_TM.awakeFragmentInfoReader:getIdsByCompositId(d)[1]
local h=g.databaseManager_TM.awakeFragmentInfoReader:getRowById(f)
local i=h.frag_count
if c[f]then
c[f]=c[f]+i*e
else
c[f]=i*e
end
else
if c[d]then
c[d]=e+c[d]
else
c[d]=e
end
end
end
return c
end
function armDecompose(a,b)
local c={}
for d,e in pairs(b)do
if g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_ARM then
local f=g.databaseManager_TM.fragmentInfoReader:getIdsByCompositId(d)[1]
local h=g.databaseManager_TM.fragmentInfoReader:getRowById(f)
local i=h.frag_count
if c[f]then
c[f]=c[f]+i*e
else
c[f]=i*e
end
else
if c[d]then
c[d]=e+c[d]
else
c[d]=e
end
end
end
return c
end
_B(_M,"rebornArmGetReward",6128,"getRebornArmWashRes",4725)
function getArmExpGoods(a)
local b={}
local c=g.databaseManager_TM.normalInfoReader:getIdsByType(g.itemConsts.NORMAL_ARM_EXP)
for d,e in ipairs(c)do
local f=g.itemFactory:getRecord(e)
table.insert(b,f)
end
table.sort(b,function(a,b)
return a.progress_exp>b.progress_exp
end
)
return b
end
_B(_M,"getArmExpReward",6028)
_BT(_M,"rebornUpDarkGoldTreasure",8153,"rebornUpPurpleGoldTreasure",8154,"rebornUpTrayGoldTreasure",8099,"rebornUpColorGoldTreasure",8092)
_B(_M,"rebornUpGoldTreasure",7862)
function treasureDecompose(a,b)
local c={}
for d,e in pairs(b)do
if g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_TREASURE then
local f=g.databaseManager_TM.treasureFragmentInfoReader:getIdsByCompositId(d)[1]
local h=g.databaseManager_TM.treasureFragmentInfoReader:getRowById(f)
local i=h.frag_count
if c[f]then
c[f]=c[f]+i*e
else
c[f]=i*e
end
else
if c[d]then
c[d]=e+c[d]
else
c[d]=e
end
end
end
return c
end
_B(_M,"rebornTreasure",8315,"rebornTreasureGetReward",7902)
_BT(_M,"getTreasureExpGoods",886)
_B(_M,"getTreasureExpReward",5769,"rebornAwakeInterFace",4119)
_BT(_M,"onRebornAwakeInterFace",2187,"rebornAwakeMethodName",297)
function rebornArmRuneBeyond(a,b,c)
local d={}
local e
if not c then
e=0
else
local f=g.itemFactory:getRecord(c)
local h=g.mainData_TM.userdata.currentConfig.rune_arm_limit
local i={}
for j,k in ipairs(h)do
i[k[1]]=k[2]
end
e=i[f.quality]or 0
end
if b.runeId>e then
for l=e+1,b.runeId do
local m=g.databaseManager_TM.runeArmReader:getRowById(l)
local n=m.rune_cost_item
for o=1,#n do
d[n[o]]=(d[n[o]]or 0)+m.rune_cost_num[o]
end
end
end
return d
end
_B(_M,"rebornGoldAndEvolveArm",7505,"rebornUpGoldArm",8001,"rebornUpDarkGoldArm",8000,"rebornEvolveArm",7576,"rebornRedArm",8251)
_BT(_M,"getRuneIdMaxByQuality",5239)
_B(_M,"rebornArm",8374)
function rebornRedAwake(a,b)
local c=b[1]
local d=g.databaseManager_TM.currentConfigReader:getConfig()
local e=d["redJewel_progress_lv_init"]
local f={}
local h=0
local i=0
for j=e+1,c["progress_level"]do
local k=c["dbItem"]["progress_item_cost"][j]
local l=c["dbItem"]["progress_item_cost_number"][j]
local m,n=k[1],k[2]
local o,p=l[1],l[2]
f[m]=(f[m]or 0)+o
f[n]=(f[n]or 0)+p
local q=c["dbItem"]["progress_copper_cost"][j]
h=h+q
end
if c.star_level>0 then
local r=c.star_level
local s=c.dbItem.star_cost
local t=c.dbItem.star_cost_num
local u=c.dbItem.star_cost_coin
for v=1,r do
for w,x in ipairs(s[v])do
if f[x]==nil then
f[x]=t[v][w]
else
f[x]=f[x]+t[v][w]
end
end
h=h+u[v]
end
end
local y
if c.to_red_tid then
y=g.itemFactory:getRecord(c.to_red_tid)
else
y=g.itemFactory:getRecord(c.dbItem.orange_arm_id)
end
for z,A in ipairs(y["red_cost"])do
if f[A[1]]==nil then
f[A[1]]=A[2]
else
f[A[1]]=f[A[1]]+A[2]
end
end
i=i+y.red_cost_coin
local B={}
B[y["id"]]=1
local C=a:itemComposeTable(B,a:awakeDecompose(f),h)
if i>0 then
table.insert(C,{g.priceTypeConst.GOLD,0,i})
end
return C,h,f,y["id"],i
end
_B(_M,"rebornUpGoldAwake",7860)
_BT(_M,"rebornUpGildGoldAwake",8095,"rebornUpTrayGoldAwake",8098,"rebornUpColorGoldAwake",8091,"rebornUpPurpleGoldAwake",8108,"rebornUpDarkGoldAwake",8107,"rebornNewRedAwake",8236)
function rebornAwake(a,b)
local c=0
local d=0
local e={}
local function f(b)
local c={}
local d=0
local e=0
local f,h,i,j,k=a:rebornRedAwake({b})
d=d+h
e=e+k
c=a:combineMap(i,c)
local l=g.itemFactory:getRecord(j)
l.dbItem=l
l.progress_level=g.databaseManager_TM.currentConfigReader:getConfig()["redJewel_progress_lv_init"]
l.templateId=j
local m,n=a:rebornAwakeGetReward({l})
d=d+m
c=a:combineMap(n,c)
return c,d,e
end
for h,i in pairs(b)do
if i:isUpDarkGold()then
local j,k,l,m,n=a:rebornUpDarkGoldAwake({i})
c=c+k
d=d+n
e=a:combineMap(l,e)
local o=g.itemFactory:getRecord(m)
o.dbItem=o
o.progress_level=i.progress_level
o.gold_rank=i.gold_rank
o.gold_level=i.gold_level
o.templateId=m
o.star_level=i.star_level
o.to_red_tid=o["dbItem"]["orange_arm_id"]
o.to_gold_tid=o["dbItem"]["before_gold"]
local p,q,r=f(o)
d=d+r
c=c+q
e=a:combineMap(p,e)
elseif i:isUpGold()then
local s,t,u,v,w=a:rebornUpGoldAwake({i})
c=c+t
d=d+w
e=a:combineMap(u,e)
local x=g.itemFactory:getRecord(v)
x.dbItem=x
x.progress_level=i.progress_level
x.templateId=v
x.star_level=i.star_level
x.to_red_tid=x["dbItem"]["orange_arm_id"]
local y,z,A=f(x)
d=d+A
c=c+z
e=a:combineMap(y,e)
else
if i.dbItem.quality==g.itemQualityConst.ITEN_QUALITY_RED then
local B,C,D=f(i)
e=B
c=C
d=D
else
local E,F=a:rebornAwakeGetReward({i})
c=c+E
e=a:combineMap(F,e)
end
end
end
return c,e,d
end
_B(_M,"combineMap",4814,"rebornAwakeGetReward",7764,"rebornHeroInterFace",5916)
_BT(_M,"onRebornHeroInterFace",4322,"rebornHeroMethodName",300,"heroDecompose",6873)
function rebornHero(a,b)
local c,d,e=0,{},{}
for f,g in pairs(b)do
if g.upgrade_level>0 or g:isAwaked()or g:getUnUpgradeHtid()then
local h=g.record["id"]
if g.upgrade_level>0 or g:getUnUpgradeHtid()then
local i,j,k,l=a:rebornUpgradeHero({g})
d=a:combineMap(j,d)
if k then
e=a:combineMap(k,e)
end
h=l
end
if g:isAwaked()then
local m,n=a:rebornAwakeHero({g})
d=a:combineMap(m,d)
if n then
e=a:combineMap(n,e)
end
end
local o=HeroInfo:new()
o:init(
{
["hid"]=g["hid"],["htid"]=h,["level"]=g["level"],["exp"]=g["exp"],
["evolve_level"]=g["evolve_level"],["va_fail_reward"]=g["va_fail_reward"],["upgrade_level"]=0,
["hero_star_pos"]=g["hero_star_pos"],["hero_star_level"]=g["hero_star_level"]
}
)
local p,q,r=a:rebornNormalHero({o})
c=c+p
d=a:combineMap(q,d)
if r then
e=a:combineMap(r,e)
end
else
local s,t,u=a:rebornNormalHero({g})
c=c+s
d=a:combineMap(t,d)
if u then
e=a:combineMap(u,e)
end
end
end
return c,d,e
end
_B(_M,"rebornAwakeHero",8106)
_BT(_M,"getRebornUpGoldItem",7985,"getRebornUpDarkGoldItem",8027,"getRebornUpPurpleGoldItem",7951,"getRebornUpColorGoldItem",7949,"getRebornUpTrayGoldItem",7952,"getRebornUpGildGoldItem",7950,"rebornSpecialHero",8411,"getRebornUpPillItem",8413,"rebornUpGoldHero",8356)
_B(_M,"rebornUpDarkGoldHero",6809)
_BT(_M,"rebornUpTrayGoldHero",8390,"rebornUpGildGoldHero",8389,"rebornUpColorGoldHero",8387)
_B(_M,"rebornUpPurpleGoldHero",6810)
function rebornUpgradeHero(a,b)
local c,d={},{}
local e=b[1]
local f=e.record["id"]
if e.upgrade_level>0 then
for h=1,e.upgrade_level do
local i=e.record["hero_upgrade_ids"][h]
local j=g.databaseManager_TM.heroUpgradeReader:getRowById(i)
for k,l in ipairs(j["upgrade_item_cost"])do
if c[l[1]]==nil then c[l[1]]=0 end
c[l[1]]=c[l[1]]+l[2]
end
for m,n in ipairs(j["upgrade_new_item_id"])do
if c[n[1]]==nil then c[n[1]]=0 end
c[n[1]]=c[n[1]]+n[2]
end
for o,p in ipairs(j["upgrade_hero_cost"])do
if d[p[1]]==nil then d[p[1]]=0 end
d[p[1]]=d[p[1]]+p[2]
end
end
end
if e.upgrade_level==0 then
local q=e:getUnUpgradeHtid()
if q then
local r=g.databaseManager_TM.heroReader:getRowById(q)
for s,t in ipairs(r["hero_upgrade_ids"])do
local u=g.databaseManager_TM.heroUpgradeReader:getRowById(t)
for v,w in ipairs(u["upgrade_item_cost"])do
if c[w[1]]==nil then c[w[1]]=0 end
c[w[1]]=c[w[1]]+w[2]
end
for x,y in ipairs(u["upgrade_hero_cost"])do
if d[y[1]]==nil then d[y[1]]=0 end
d[y[1]]=d[y[1]]+y[2]
end
end
f=q
end
end
local z=a:itemComposeTable(c,a:heroDecompose(d),0)
table.insert(z,{g.priceTypeConst.HERO,f,1})
return z,c,d,f
end
_B(_M,"rebornNormalHero",7963)
function heroDestiny(a,b)
local c={}
local d={}
local e={}
for f,h in pairs(b)do
local i=h["record"]["hero_destiny_ids"]
if i then
local j=h["hero_star_pos"]or 0
local k=h["hero_star_level"]or 0
local l=g.databaseManager_TM.heroDestintyReader:getHeroDestinyDataByIds(i)
local m=k-1
for n,o in pairs(l)do
local p=o["position"]
local q=o["id"]
local r=o["level_up_cost_id"]
local s=0
if(tonumber(p)<=j)then
s=m
else
s=m-1
end
local t=g.databaseManager.levelUpCostReader:getAllCostByIdAndLevel(r,s)
table.insert(d,t)
end
local u=h["va_fail_reward"]
if u then
table.insert(d,u)
end
end
end
for v,w in pairs(d)do
for x,y in pairs(w)do
local z=y[1]
local A=y[2]
local B=y[3]
local C=0
if not c[z]then
c[z]={}
end
if c[z][A]then
C=c[z][A]
end
c[z][A]=C+B
end
end
return c[g.priceTypeConst.ITEM]or{}
end
_BT(_M,"heroProgressReborn",8310,"rebornHeroGetReward",7142)
function getHeroExpGoods(a)
local b={}
local c=g.databaseManager_TM:ins().currentConfigReader:getExpItem()
for d,e in ipairs(c)do
local f=g.itemFactory:getRecord(e)
table.insert(b,f)
end
table.sort(b,function(a,b)
return a.hero_provide_exp>b.hero_provide_exp
end)
return b
end
_B(_M,"getHeroExpReward",5766,"refineryArmInterFace",4791)
_BT(_M,"onRefineryArmInterFace",3273,"refineryArmMethodName",322)
_B(_M,"refineryAwakeOneBtn",5080,"onRefineryAwakeOneBtn",2329,"refineryAwakeInterFace",4792)
_BT(_M,"onRefineryAwakeInterFace",3274,"refineryAwakeMethodName",324)
_B(_M,"refineryHeroInterFace",4948)
_BT(_M,"onRefineryHeroInterFace",5721,"refineryHeroMethodName",325)
_B(_M,"getRefineryCheck",7766)
_BT(_M,"refineryCheck",7831)
_B(_M,"refineryGod",8325,"refineryGodAnimal",8005)
_BT(_M,"refineryGodGetReward",6895,"refineryYanWu",8415)
_B(_M,"refinerySoulStone",8307,"refinerySoulJade",8307,"refinerySpirit",8355,"refinerySpiritGetReward",6849,"refineryAwake",7895,"refineryPet",7755)
_BT(_M,"refineryPetGetReward",6896,"refineryGodAnimalFragmentGetReward",6893,"refineryGodAnimalGetReward",6894,"refineryAwakeGetReward",6891)
_B(_M,"refineryArm",7896,"refineryGetReward",7646,"refineryHeroGetReward",6258,"refineryHero",7199)
_BT(_M,"refineryHeroGetRewardByTb",5472)
_B(_M,"refineryArmFragmentInterFace",4790,"onRefineryArmFragmentInterFace",949)
_BT(_M,"refineryArmFragmentMethodName",323)
_B(_M,"refineryHeroFragmentInterFace",4794,"onRefineryHeroFragmentInterFace",949)
_BT(_M,"refineryHeroFragmentMethodName",327)
_B(_M,"getQucikComposeTreasure",7512,"checkComposeTreasure",6727,"composeTreasureInterFace",4789)
_BT(_M,"onComposeTreasureInterFace",3004,"composeTreasureMethodName",295)
_B(_M,"composeQuickTreasureInterFace",3299)
_BT(_M,"onComposeQuickTreasureInterFace",3004)
_B(_M,"getRebornArm",7604)
_BT(_M,"getRebornAwake",7071)
_B(_M,"getRebornSpirit",6786)
_BT(_M,"getRebornPet",7368,"getGod",7195,"getGodAnimal",3710)
_B(_M,"getRefineryGodAnimal",5063)
_BT(_M,"getBrochure",6427,"getRefineryBrochure",6600)
_B(_M,"getRebornBrochure",6394)
_BT(_M,"getRebornCounsellorArm",7405,"getRebornSoulJade",7547,"getRebornSoulStone",7548)
_B(_M,"getRebornGod",5278,"getRebornGodAnimal",4939,"getRebornTreasure",6971,"getComposeTreasure",6580)
_BT(_M,"getRebornAllHeros",6212)
function getRebornHero(a)
local b={}
for c,d in ipairs(a:getRebornAllHeros())do
if d.isProtagonist then
table.insert(b,d)
else
if(d:isHaveStrength()or d:isHaveProgress()or d:isHaveStar()or d:isAwaked())and d.record.init_quality>g.itemQualityConst.ITEN_QUALITY_BLUE then
table.insert(b,d)
end
end
end
a:sortHeroHeighten(b)
return b
end
_B(_M,"checkHasHighQuality",5632,"checkHasChange",6720,"sortAwakeItemLower",6449,"sortAwakeItemHeighten",6451,"sortYanWuItemLower",5756,"sortSpiritItemLower",6883,"sortSpiritItemHeighten",6884,"sortPetItemHeighten",6884,"sortPetItemLower",6883,"sortArmItemLower",7036,"sortArmItemHeighten",6646,"sortGodItemLower",6398,"sortGodAnimalItemLower",7339,"sortBrochureItemLower",6644,"sortBrochureItemHeighten",6646,"sortGodItemHeighten",6115,"sortGodAnimalItemHeighten",7340,"sortHeroLower",6647,"sortHeroHeighten",7331,"sortSoulItemLower",6841,"sortSoulItemHeighten",6842,"rebornGodGetReward",7989)
function godDecompose(a,b)
local c={}
for d,e in pairs(b)do
if g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_GOD then
local f=g.databaseManager_TM.godFragmentInfoReader:getIdsByCompositId(d)[1]
local h=g.databaseManager_TM.godFragmentInfoReader:getRowById(f)
local i=h.frag_count
if c[f]then
c[f]=c[f]+i*e
else
c[f]=i*e
end
else
c[d]=e
end
end
return c
end
_B(_M,"rebornOpGod",7912)
_BT(_M,"rebornColorGoldGod",8054,"rebornTrayGoldGod",8055,"rebornPurpleGoldGod",7984,"rebornDarkGoldGod",7983)
_B(_M,"godGoldRank",8180,"godRedRank",8181,"rebornGod",6227)
_BT(_M,"rebornPurpleGoldGodAnimal",8053,"rebornDarkGoldGodAnimal",8015)
_B(_M,"rebornUpRedGoldGodAnimal",8353,"rebornGodAnimal",8254,"getGodAnimalLevelExpReward",5764,"getGodAnimalProgressExpReward",5765)
function getGodAnimalLevelExpGoods(a)
local b={}
local c=g.databaseManager_TM.currentConfigReader:getConfig()["godAnimal_strenth_item"]
for d,e in ipairs(c)do
local f=g.itemFactory:getRecord(e)
table.insert(b,f)
end
table.sort(b,function(a,b)
return a.enhance_provide_exp>b.enhance_provide_exp
end)
return b
end
function getGodAnimalProgressExpGoods(a)
local b={}
local c=g.databaseManager_TM.currentConfigReader:getConfig()["godAnimal_progress_item"]
for d,e in ipairs(c)do
local f=g.itemFactory:getRecord(e)
table.insert(b,f)
end
table.sort(b,function(a,b)
return a.enhance_provide_exp>b.enhance_provide_exp
end)
return b
end
_B(_M,"rebornDarkGoldSpirit",8069,"rebornGoldSpirit",8070,"rebornNewRedSpirit",8026,"rebornSpirit",7798,"rebornSpiritGetReward",8076)
_BT(_M,"getSpiritExpGoods",885)
_B(_M,"getSpiritExpReward",5768,"refinerySpiritInterFace",4796)
_BT(_M,"onRefinerySpiritInterFace",3279,"refinerySpiritMethodName",328)
_B(_M,"refineryYanWuInterFace",4797)
_BT(_M,"onRefineryYanWuInterFace",4029,"refineryYanWuMethodName",329)
function rebornSpiritInterFace(a,b)
if(g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_SPIRIT))then
return
end
g.network:sendMsg(a:rebornSpiritMethodName(),function(b,c)a:onRebornSpiritInterFace(b,c)end,{b})
end
_BT(_M,"onRebornSpiritInterFace",2187,"rebornSpiritMethodName",302)
_B(_M,"getItemFragmentTbByBagType",4022)
_BT(_M,"getBagMapByBagType",3740)
_B(_M,"refineryPetInterFace",4795)
_BT(_M,"onRefineryPetInterFace",3278,"refineryPetMethodName",326)
_B(_M,"rebornPetInterFace",4122)
_BT(_M,"onRebornPetInterFace",2187,"rebornPetMethodName",301,"rebornSpecialPet",8345)
_B(_M,"rebornRedPet",6257)
function rebornPet(a,b)return a:rebornPetGetReward(b)end
_B(_M,"rebornPetGetReward",8327)
_BT(_M,"getPetExp",6093,"getPetExpGoods",6396)
_B(_M,"getPetExpReward",5767)
function petDecompose(a,b)
local c={}
for d,e in pairs(b)do
if g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_PET then
local f=g.databaseManager_TM.petFragmentInfoReader:getIdsByCompositId(d)[1]
local h=g.databaseManager_TM.petFragmentInfoReader:getRowById(f)
local i=h.frag_count
if c[f]then
c[f]=c[f]+i*e
else
c[f]=i*e
end
else
if c[d]then
c[d]=c[d]+e
else
c[d]=e
end
end
end
return c
end
_B(_M,"rebornUpGoldPet",7861)
_BT(_M,"rebornPurpleGoldArm",8096,"rebornGildGoldArm",8094,"rebornTrayGoldArm",8097,"rebornColorGoldArm",8090,"rebornDarkGoldArm",8093,"rebornUpTrayGoldPet",8161,"rebornUpColorGoldPet",8160,"rebornUpPurpleGoldPet",8125,"rebornUpDarkGoldPet",8017)
function godAnimalDecompose(a,b)
local c={}
for d,e in pairs(b)do
if g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then
local f=g.databaseManager_TM.godAnimalFragmentInfoReader:getIdsByCompositId(d)[1]
local h=g.databaseManager_TM.godAnimalFragmentInfoReader:getRowById(f)
local i=h.frag_count
if c[f]then
c[f]=c[f]+i*e
else
c[f]=i*e
end
else
if c[d]then
c[d]=e+c[d]
else
c[d]=e
end
end
end
return c
end
_BT(_M,"rebornUpTrayGoldBrochure",8039,"rebornUpColorGoldBrochure",8037,"rebornUpTrayGoldGodAnimal",8040,"rebornUpColorGoldGodAnimal",8038)
_B(_M,"rebornPurpleGoldBrochure",7971)
_BT(_M,"rebornDarkGoldBrochure",8224)
function rebornRedGoldBrochure(a,b)
local c=b[1]
local d={}
local e=0
local f=0
local h=c.gold_level_attr_index
local i=c.red_level_attr_index
local j,k
if c:getQualityState()>1 then
if c:getQualityState()==3 then
j=g.itemFactory:getRecord(c["dbItem"]["before_gold"])
elseif c:getQualityState()==2 then
j=c["dbItem"]
end
local l=j["gold_cost"]
local m=j["gold_cost_num"]
local n=j["gold_cost_coin_num"]
local o=g.mainData_TM.userdata.currentConfig["brochure_gold_number"][2]
local p,q=c:getGoldRankAndLevel()
for r=1,h do
local s=l[r]or{}
local t=m[r]or 0
for u,v in pairs(s)do
if t[u]>0 then
d[v]=(d[v]or 0)+t[u]
end
end
end
for w=0,p-1 do
e=e+o*n[w+1]
end
if q>0 then
e=e+q*n[p+1]
end
if j["before_red"]then
local x=g.itemFactory:getRecord(j["before_red"])
local y=x["red_cost"]
local z=x["red_cost_num"]
local A=x["red_cost_coin_num"]
local B=g.mainData_TM.userdata.currentConfig["brochure_red_number"][2]
local C,D=c:getRedRankAndLevel()
for E=1,i do
local F=y[E]
local G=z[E]
for H,I in pairs(F)do
if G[H]>0 then
d[I]=(d[I]or 0)+G[H]
end
end
end
for J=0,C-1 do
e=e+B*A[J+1]
end
if D>0 then
e=e+D*A[C+1]
end
k=x.id
else
k=j.id
end
else
j=c["dbItem"]
local K=j["red_cost"]
local L=j["red_cost_num"]
local M=j["red_cost_coin_num"]
local N=g.mainData_TM.userdata.currentConfig["brochure_red_number"][2]
local O,P=c:getRedRankAndLevel()
for Q=1,i do
local R=K[Q]
local S=L[Q]
for T,U in pairs(R)do
if S[T]>0 then
d[U]=(d[U]or 0)+S[T]
end
end
end
for V=0,O-1 do
e=e+N*M[V+1]
end
if P>0 then
e=e+P*M[O+1]
end
k=j.id
end
local W={}
W[k]=1
local X=a:itemComposeTable(W,a:brochureDecompose(d),e)
return X
end
_B(_M,"rebornBrochure",8178,"getBrochureExpReward",5763)
_BT(_M,"getBrochureExpGoods",6246)
_B(_M,"rebornSoulStone",8349,"rebornSoulJade",8349)
_BT(_M,"rebornReinforcedCounsellorArm",7878)
function counsellorArmDecompose(a,b)
local c={}
for d,e in pairs(b)do
if g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_COUNSELLOR_ARM then
local f=g.databaseManager_TM.counsellorArmInfoReader:getRowById(d).fragment_id
local h=g.databaseManager_TM.counsellorArmFragmentInfoReader:getRowById(f)
local i=h.frag_count
if c[f]then
c[f]=c[f]+i*e
else
c[f]=i*e
end
else
if c[d]then
c[d]=c[d]+e
else
c[d]=e
end
end
end
return c
end
function brochureDecompose(a,b)
local c={}
for d,e in pairs(b)do
local f=g.itemFactory:getRecord(d)["if_exp"]and g.itemFactory:getRecord(d)["if_exp"]>0
if g.itemFactory:getItemTypeByTid(d)==g.itemConsts.ITEM_TYPE_BROCHURE and(not f)then
local h=g.databaseManager_TM.brochureFragmentInfoReader:getIdsByCompositId(d)[1]
local i=g.databaseManager_TM.brochureFragmentInfoReader:getRowById(h)
local j=i.frag_count
if c[h]then
c[h]=c[h]+j*e
else
c[h]=j*e
end
else
if c[d]then
c[d]=c[d]+e
else
c[d]=e
end
end
end
return c
end
function rebornCounsellorArmInterFace(a,b)
g.network:sendMsg("tmRefinery.rebornCounsellorEquip",function(a)
sendNotification(g.noteConst_TM.REBORN_SHOW)
end,{b})
end
function rebornSoulStoneInterFace(a,b)
g.network:sendMsg("tmRefinery.rebornSoulStone",function(a)
sendNotification(g.noteConst_TM.REBORN_SHOW)
end,{b})
end
function rebornSoulJadeInterFace(a,b)
g.network:sendMsg("tmRefinery.rebornSoulJade",function(a)
sendNotification(g.noteConst_TM.REBORN_SHOW)
end,{b})
end
_B(_M,"rebornGodInterFace",4121)
_BT(_M,"onRebornGodInterFace",2187,"rebornGodMethodName",298)
_B(_M,"refineryGodInterFace",4883)
_BT(_M,"onRefineryGodInterFace",3276,"refineryGodMethodName",304)
_B(_M,"refineryGodAnimalInterFace",4793)
_BT(_M,"onRefineryGodAnimalInterFace",3277,"refineryGodAnimalMethodName",305)
_B(_M,"rebornGodAnimalInterFace",4120)
_BT(_M,"onRebornGodAnimalInterFace",2187,"rebornGodAnimalMethodName",299)
function rebornBrochureInterFace(a,b)
g.network:sendMsg("tmRefinery.rebornBrochure",function(b,c)a:onRebornBrochureInterFace(b,c)end,{b})
end
_BT(_M,"onRebornBrochureInterFace",2187)
_B(_M,"refineryBrochure",7928)
_BT(_M,"refineryBrochureGetReward",6892)
function refineryBrochureInterFace(a,b)
if#b<=0 then return end
g.network:sendMsg("tmRefinery.refineryBrochures",function(b,c)a:onRefineryBrochureInterFace(b,c)end,{b})
end
_BT(_M,"onRefineryBrochureInterFace",3275)
function getCollectData(a)
local b={}
local c={
["5"]=g.mainData_TM.userdata.spirit_close,
["13"]=g.mainData_TM.userdata.spirit_close,
["4"]=g.mainData_TM.userdata.pet_close,
["12"]=g.mainData_TM.userdata.pet_close,
["6"]=g.mainData_TM.userdata.godArm_close,
["14"]=g.mainData_TM.userdata.godArm_close,
["7"]=g.mainData_TM.userdata.godAnimal_close,
["15"]=g.mainData_TM.userdata.godAnimal_close,
["19"]=g.mainData_TM.userdata.yanwu_close,
}
local d=g.databaseManager_TM.refineMenukReader:getRebornHeroIds()
for e,f in ipairs(d)do
local h=g.databaseManager_TM.refineMenukReader:getRowById(f)
local i=h.type
if not b[i]then
b[i]={}
end
if g.mainData_TM.openSwitchData:isAlreadyOpen(h.point)then
if not c[tostring(f)]then
b[i][#b[i]+1]=h
end
end
end
return b
end
_BT(_M,"getCollectRed",7048,"getCollectRedById",7451) end)
_R("game/game_TM/modules_TM/decompose/buttonCell/DecomposeButtonsCell",function(...) module(...,_SU"BaseUI",_PS)
TabButtonList=_RU"TabButtonList"
DecomposeConst=_RM"decompose.decomposeConst.DecomposeConst"
_B(_M,"createInstance",199,"ctor",3101)
function init(a,b)
a.panel=g.baseJsonUI:new("UI_Decompose_ListCell")
a.bt_refinery_hero=a.panel:getUIByName("Button_hero")
a.bt_refinery_arm=a.panel:getUIByName("Button_arm")
a.bt_reborn_hero=a.panel:getUIByName("Button_heroReborn")
a.bt_reborn_arm=a.panel:getUIByName("Button_armReborn")
a.bt_reborn_treasure=a.panel:getUIByName("Button_treasureReborn")
a.bt_compose_treasure=a.panel:getUIByName("Button_treasureCompose")
a.bt_refinery_awake=a.panel:getUIByName("Button_jewel")
a.bt_reborn_awake=a.panel:getUIByName("Button_jewelReborn")
a.bt_reborn_spirit=a.panel:getUIByName("Button_spiritReborn")
a.bt_refinery_pet=a.panel:getUIByName("Button_pet")
a.bt_reborn_pet=a.panel:getUIByName("Button_petReborn")
a.bt_refinery_spirit=a.panel:getUIByName("Button_spirit")
a.bt_refinery_god=a.panel:getUIByName("Button_godarm")
a.bt_reborn_god=a.panel:getUIByName("Button_godarmReborn")
a.bt_reborn_godAnimal=a.panel:getUIByName("Button_godAnimalReborn")
a.bt_refinery_godAnimal=a.panel:getUIByName("Button_godAnimal")
a.bt_reborn_brochure=a.panel:getUIByName("Button_brochureReborn")
a.bt_refinery_brochure=a.panel:getUIByName("Button_brochure")
a.bt_refinery_yanwu=a.panel:getUIByName("Button_yanwu")
a.bt_reborn_counsellorArm=a.panel:getUIByName("Button_counsellor_equipReborn")
a.bt_reborn_soulStone=a.panel:getUIByName("Button_hunshi")
a.bt_reborn_soulJade=a.panel:getUIByName("Button_hunyu")
a:addChild(a.panel)
a.bt_refinery_hero:setTag(DecomposeConst.BUTTON_REFINERY_HERO)
a.bt_refinery_arm:setTag(DecomposeConst.BUTTON_REFINERY_ARM)
a.bt_reborn_hero:setTag(DecomposeConst.BUTTON_REBORN_HERO)
a.bt_reborn_arm:setTag(DecomposeConst.BUTTON_REBORN_ARM)
a.bt_reborn_treasure:setTag(DecomposeConst.BUTTON_REBORN_TREASURE)
a.bt_compose_treasure:setTag(DecomposeConst.BUTTON_COMPOSE_TREASURE)
a.bt_refinery_awake:setTag(DecomposeConst.BUTTON_REFINERY_AWAKE)
a.bt_reborn_awake:setTag(DecomposeConst.BUTTON_REBORN_AWAKE)
a.bt_reborn_spirit:setTag(DecomposeConst.BUTTON_REBORN_SPIRIT)
a.bt_refinery_pet:setTag(DecomposeConst.BUTTON_REFINERY_PET)
a.bt_reborn_pet:setTag(DecomposeConst.BUTTON_REBORN_PET)
a.bt_refinery_spirit:setTag(DecomposeConst.BUTTON_REFINERY_SPIRIT)
a.bt_refinery_god:setTag(DecomposeConst.BUTTON_REFINERY_GOD)
a.bt_reborn_god:setTag(DecomposeConst.BUTTON_REBORN_GOD)
a.bt_reborn_godAnimal:setTag(DecomposeConst.BUTTON_REBORN_GOD_ANIMAL)
a.bt_refinery_godAnimal:setTag(DecomposeConst.BUTTON_REFINERY_GOD_ANIMAL)
a.bt_reborn_brochure:setTag(DecomposeConst.BUTTON_REBORN_BROCHURE)
a.bt_refinery_brochure:setTag(DecomposeConst.BUTTON_REFINERY_BROCHURE)
a.bt_refinery_yanwu:setTag(DecomposeConst.BUTTON_REFINERY_YANWU)
a.bt_reborn_counsellorArm:setTag(DecomposeConst.BUTTON_REBORN_COUNSELLOR_ARM)
a.bt_reborn_soulStone:setTag(DecomposeConst.BUTTON_REBORN_SOUL_STONE)
a.bt_reborn_soulJade:setTag(DecomposeConst.BUTTON_REBORN_SOUL_JADE)
a.bt_refinery_hero:setTitleText(string.format("%s %s",lang("decompose_hero"),lang("decompose_refinery_tip")))
a.bt_refinery_arm:setTitleText(string.format("%s %s",lang("decompose_arm"),lang("decompose_refinery_tip")))
a.bt_reborn_hero:setTitleText(string.format("%s %s",lang("decompose_hero"),lang("decompose_reborn_tip")))
a.bt_reborn_arm:setTitleText(string.format("%s %s",lang("decompose_arm"),lang("decompose_reborn_tip")))
a.bt_reborn_treasure:setTitleText(string.format("%s %s",lang("decompose_treasure"),lang("decompose_reborn_tip")))
a.bt_compose_treasure:setTitleText(string.format("%s %s",lang("decompose_treasure"),lang("decompose_compose_tip")))
a.bt_refinery_awake:setTitleText(string.format("%s %s",lang("decompose_awake"),lang("decompose_refinery_tip")))
a.bt_reborn_awake:setTitleText(string.format("%s %s",lang("decompose_awake"),lang("decompose_reborn_tip")))
a.bt_reborn_spirit:setTitleText(string.format("%s %s",lang("decompose_spirit"),lang("decompose_reborn_tip")))
a.bt_refinery_pet:setTitleText(string.format("%s %s",lang("decompose_pet"),lang("decompose_refinery_tip")))
a.bt_reborn_pet:setTitleText(string.format("%s %s",lang("decompose_pet"),lang("decompose_reborn_tip")))
a.bt_refinery_spirit:setTitleText(string.format("%s %s",lang("decompose_spirit"),lang("decompose_refinery_tip")))
a.bt_refinery_god:setTitleText(lang("ui_1818"))
a.bt_reborn_god:setTitleText(lang("ui_1817"))
a.bt_reborn_godAnimal:setTitleText(lang("ui_2082"))
a.bt_refinery_godAnimal:setTitleText(lang("ui_2083"))
a.bt_reborn_brochure:setTitleText(lang("ui_2543"))
a.bt_refinery_brochure:setTitleText(lang("ui_2544"))
a.bt_refinery_yanwu:setTitleText(lang("ui_4025"))
a.bt_reborn_counsellorArm:setTitleText(lang("ui_4161"))
a.bt_reborn_soulStone:setTitleText(lang("ui_4271"))
a.bt_reborn_soulJade:setTitleText(lang("ui_4724"))
for _,_btn in ipairs({a.bt_refinery_hero,a.bt_refinery_arm,a.bt_reborn_hero,a.bt_reborn_arm,a.bt_reborn_treasure,a.bt_compose_treasure,a.bt_refinery_awake,a.bt_reborn_awake,a.bt_reborn_spirit,a.bt_refinery_pet,a.bt_reborn_pet,a.bt_refinery_spirit,a.bt_refinery_god,a.bt_reborn_god,a.bt_reborn_godAnimal,a.bt_refinery_godAnimal,a.bt_reborn_brochure,a.bt_refinery_brochure})do if _btn then _btn:setTitleFontSize(16)end end
for _,_btn in ipairs({a.bt_refinery_yanwu,a.bt_reborn_soulStone,a.bt_reborn_soulJade})do if _btn then _btn:setTitleFontSize(15)end end
if a.bt_reborn_counsellorArm then a.bt_reborn_counsellorArm:setTitleFontSize(13)end
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local c={}
c[a.bt_refinery_hero]=function()a:updateStatus()end
c[a.bt_refinery_arm]=function()a:updateStatus()end
c[a.bt_reborn_hero]=function()a:updateStatus()end
c[a.bt_reborn_arm]=function()a:updateStatus()end
c[a.bt_reborn_treasure]=function()a:updateStatus()end
c[a.bt_compose_treasure]=function()a:updateStatus()end
c[a.bt_refinery_awake]=function()a:updateStatus()end
c[a.bt_reborn_awake]=function()a:updateStatus()end
c[a.bt_reborn_pet]=function()a:updateStatus()end
c[a.bt_refinery_pet]=function()a:updateStatus()end
c[a.bt_reborn_spirit]=function()a:updateStatus()end
c[a.bt_refinery_spirit]=function()a:updateStatus()end
c[a.bt_reborn_god]=function()a:updateStatus()end
c[a.bt_refinery_god]=function()a:updateStatus()end
c[a.bt_reborn_godAnimal]=function()a:updateStatus()end
c[a.bt_refinery_godAnimal]=function()a:updateStatus()end
c[a.bt_reborn_brochure]=function()a:updateStatus()end
c[a.bt_refinery_brochure]=function()a:updateStatus()end
c[a.bt_refinery_yanwu]=function()a:updateStatus()end
c[a.bt_reborn_counsellorArm]=function()a:updateStatus()end
c[a.bt_reborn_soulStone]=function()a:updateStatus()end
c[a.bt_reborn_soulJade]=function()a:updateStatus()end
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(a.bt_reborn_hero)
a:setSize(a.panel:getSize())
if b==DecomposeConst.BUTTON_REFINERY_HERO then
a.tabButtons:setDefaultSelect(a.bt_refinery_hero)
elseif b==DecomposeConst.BUTTON_REFINERY_ARM then
a.tabButtons:setDefaultSelect(a.bt_refinery_arm)
elseif b==DecomposeConst.BUTTON_COMPOSE_TREASURE then
a.tabButtons:setDefaultSelect(a.bt_compose_treasure)
elseif b==DecomposeConst.BUTTON_REFINERY_AWAKE then
a.tabButtons:setDefaultSelect(a.bt_refinery_awake)
elseif b==DecomposeConst.BUTTON_REBORN_SPIRIT then
a.tabButtons:setDefaultSelect(a.bt_reborn_spirit)
elseif b==DecomposeConst.BUTTON_REFINERY_PET then
a.tabButtons:setDefaultSelect(a.bt_refinery_pet)
elseif b==DecomposeConst.BUTTON_REBORN_PET then
a.tabButtons:setDefaultSelect(a.bt_reborn_pet)
elseif b==DecomposeConst.BUTTON_REFINERY_SPIRIT then
a.tabButtons:setDefaultSelect(a.bt_refinery_spirit)
elseif b==DecomposeConst.BUTTON_REFINERY_GOD then
a.tabButtons:setDefaultSelect(a.bt_refinery_god)
elseif b==DecomposeConst.BUTTON_REBORN_GOD then
a.tabButtons:setDefaultSelect(a.bt_reborn_god)
elseif b==DecomposeConst.BUTTON_REBORN_GOD_ANIMAL then
a.tabButtons:setDefaultSelect(a.bt_reborn_godAnimal)
elseif b==DecomposeConst.BUTTON_REFINERY_GOD_ANIMAL then
a.tabButtons:setDefaultSelect(a.bt_refinery_godAnimal)
elseif b==DecomposeConst.BUTTON_REBORN_BROCHURE then
a.tabButtons:setDefaultSelect(a.bt_reborn_brochure)
elseif b==DecomposeConst.BUTTON_REFINERY_BROCHURE then
a.tabButtons:setDefaultSelect(a.bt_refinery_brochure)
elseif b==DecomposeConst.BUTTON_REFINERY_YANWU then
a.tabButtons:setDefaultSelect(a.bt_refinery_yanwu)
elseif b==DecomposeConst.BUTTON_REBORN_COUNSELLOR_ARM then
a.tabButtons:setDefaultSelect(a.bt_reborn_counsellorArm)
elseif b==DecomposeConst.BUTTON_REBORN_SOUL_STONE then
a.tabButtons:setDefaultSelect(a.bt_reborn_soulStone)
elseif b==DecomposeConst.BUTTON_REBORN_SOUL_JADE then
a.tabButtons:setDefaultSelect(a.bt_reborn_soulJade)
elseif b==DecomposeConst.BUTTON_REBORN_ARM then
a.tabButtons:setDefaultSelect(a.bt_reborn_arm)
elseif b==DecomposeConst.BUTTON_REBORN_TREASURE then
a.tabButtons:setDefaultSelect(a.bt_reborn_treasure)
elseif b==DecomposeConst.BUTTON_REBORN_AWAKE then
a.tabButtons:setDefaultSelect(a.bt_reborn_awake)
end
local d={a.bt_refinery_hero,a.bt_refinery_arm,a.bt_refinery_awake,a.bt_reborn_hero,a.bt_reborn_arm,a.bt_reborn_treasure,
a.bt_reborn_awake,a.bt_compose_treasure,a.bt_reborn_pet,a.bt_refinery_pet,a.bt_reborn_spirit,a.bt_refinery_spirit,
a.bt_reborn_god,a.bt_refinery_god,a.bt_reborn_godAnimal,a.bt_refinery_godAnimal,a.bt_reborn_brochure,a.bt_refinery_brochure
,a.bt_refinery_yanwu,a.bt_reborn_counsellorArm,a.bt_reborn_soulStone,a.bt_reborn_soulJade}
a.tabButtons:setBtnList(d)
a:setTabBtnListVisible()
end
_B(_M,"updateStatus",106)
function setTabBtnListVisible(a)
a.tabButtons:resetBtnVisible()
local b={}
for c=1,22 do
b[c]=true
end
b[4]=false
b[5]=false
b[6]=false
b[7]=false
b[13]=false
local d=g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_48)
if not d then b[5]=true end
local e=g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_50)
if not e then b[7]=true end
local f=g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_51)
if not f then b[6]=true end
local h=g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_94)
if(not h)or g.mainData_TM.userdata.godArm_close then b[13]=true end
local visCount=0
for c=1,22 do if not b[c] then visCount=visCount+1 end end
a:setSize(CCSize(math.max(155,visCount*152),a:getSize().height))
if(next(b))then
a.tabButtons:setBtnVisible(b)
end
end
_B(_M,"setDefault",2470) end)
_R("game/game_TM/modules_TM/decompose/compose/ComposeItemPanel",function(...) module(...,_SU"BaseUI",_PS)DecomposeConst=_RM"decompose.decomposeConst.DecomposeConst"DecomposeProxy=_RM"decompose.DecomposeProxy"RefineryItemIcon=_RM"decompose.refinery.RefineryItemIcon"BagConsts=_RM"bag.BagConst.BagConsts"UIEffectUtil=require"ui.UIEffectUtil"iconsTb=nil currentSelectedButton=nil
_B(_M,"createInstance",199)
function ctor(a,b)super.ctor(a,b)a.iconsTb={}a.proxy=DecomposeProxy:ins()a:regNote()a:init()callback=function()a:regGuide()end callback()a._is_send=false end
_B(_M,"regNote",6181,"removeNote",5257)
function init(a)a.panel=g.baseJsonUI:new"UI_Decompose_Compose"a.img_add1=a.panel:getUIByName"Panel_1"a.img_add2=a.panel:getUIByName"Panel_2"a.img_add3=a.panel:getUIByName"Panel_3"a.img_add4=a.panel:getUIByName"Panel_4"a.img_add5=a.panel:getUIByName"Panel_5"a.img_addPlus1=a.panel:getUIByName"Image_add1"a.img_addPlus2=a.panel:getUIByName"Image_add2"a.img_addPlus3=a.panel:getUIByName"Image_add3"a.img_addPlus4=a.panel:getUIByName"Image_add4"a.img_addPlus5=a.panel:getUIByName"Image_add5"a.bt_jiaofei=a.panel:getUIByName"Button_jiaofei"a.bt_autoAdd=a.panel:getUIByName"Button_autoAdd"a.bt_compose=a.panel:getUIByName"Button_compose"a.panel_armMove=a.panel:getUIByName"Panel_armMove"a.bt_autoAdd:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.bt_compose:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a:addChild(a.panel)a:setSize(a.panel:getSize())a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.bt_autoAdd:setTitleText(lang"decompose_auto_add")a.bt_compose:setTitleText(lang"ui_216")a.redImage=a.panel:getUIByName"Image_red"a:plusAction()a:bgEffect()a:updateRedPoint()a.bt_autoAdd:setTitleOffsetY(1)a.bt_compose:setTitleOffsetY(1)end
_B(_M,"init_index",1237,"plusAction",192)
function createEventTable(a)local b={}b.Image_add1=function()a:slotHandler()end b.Image_add2=function()a:slotHandler()end b.Image_add3=function()a:slotHandler()end b.Image_add4=function()a:slotHandler()end b.Image_add5=function()a:slotHandler()end b.Button_autoAdd=function()a:autoHandler()a:nextGuide()end b.Button_compose=function()a:compose_status()a:nextGuide()end b.Button_jiaofei=function()a:nextGuide()sendNotification(g.noteConst.NOTE_DISCOVER_START_MOVE)if g.guideManager:getMainGuideRunningState()==true then local b=g.databaseManager.discoverChooseReader:getFisrtChapterId()g.moduleManager.open(g.sceneNameConst.discoverAttackScene,b,true)else g.moduleManager.open(g.sceneNameConst.discoverScene,nil,true)end g.guideManager:setMainGuideRunningState(false)end b.Button_more=function()a:goMore()end return b end
function createTabSound(a)local b={}b.Image_add1=g.soundConst.SOUND_UI_NORMAL_CLICK b.Image_add2=g.soundConst.SOUND_UI_NORMAL_CLICK b.Image_add3=g.soundConst.SOUND_UI_NORMAL_CLICK b.Image_add4=g.soundConst.SOUND_UI_NORMAL_CLICK b.Image_add5=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_autoAdd=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_compose=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_jiaofei=g.soundConst.SOUND_JIAOFEI b.Button_more=g.soundConst.SOUND_SHOP return b end
_BT(_M,"goMore",1173)
function slotHandler(a)if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_TREASURE)then return end if a.proxy:checkHasData(a.currentSelectedButton)then a.proxy:readMapToTmp()g.moduleManager.open(g.panelNameConst.refinerySelectPanel,a.currentSelectedButton)else g.alertSuspend:showAlert(lang"decompose_not_enough_treasure")end end
_B(_M,"isSelect",4004,"compose_status",2260)
function quickCompose(a)if a._is_send==true then return end if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_TREASURE)then return end local b=a.proxy:getQucikComposeTreasure()if#b==0 then g.alertSuspend:showAlert(lang"translate_1544")return end a.proxy:composeQuickTreasureInterFace()a._is_send=true end
function compose(a)if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_TREASURE)then return end local b={}for c,d in pairs(a.proxy.selectedItemsMap)do table.insert(b,c)end if#b==0 then g.alertSuspend:showAlert(lang"decompose_add_treasure_tip")return end if#b<5 then g.alertSuspend:showAlert(lang"decompose_compose_not_enough_treasure")return end if not a.proxy:checkComposeTreasure()then return end a.proxy:composeTreasureInterFace(b)end
function autoHandler(a)if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_TREASURE)then return end a.proxy.currentSelectedType=DecomposeConst.ITEM local b=a.proxy:getComposeTreasureAutoMode()if#b<=0 then g.alertSuspend:showAlert(lang"decompose_not_enough_treasure")return end a:addIcon(a.proxy:autoSelected(b))end
_B(_M,"onAddIcon",1078)
function addIcon(a,b)a:clearIcon()for c,d in ipairs(b)do local e=RefineryItemIcon:new{data=d,type=a.currentSelectedButton,clearCall=function()a:clearRefineryItemIcon(c)end}local f="img_add"..c a.iconsTb[f]=e a[f]:addChild(e)end a:setComposeBtStatus()end
function setComposeBtStatus(a)if a:isSelect()then a.bt_compose:setTitleText(lang"ui_218")else a.bt_compose:setTitleText(lang"ui_216")end end
_B(_M,"clearRefineryItemIcon",2022,"clearIcon",3471) _BT(_M,"onShowTip",7566)
_BT(_M,"updateRedPoint",7152)
_B(_M,"createRedIcon",5213,"newArmature",3404,"bgEffect",192,"getCopyIcons",6787,"getItemEffect",2452,"getBallEffect",4113,"addItemEffect",6482,"addBallEffect",5400)
function moveEffect(a,b,c,d,e,f,g)local h=#b local i=function()if h>1 then h=h-1 else g()end end if h>0 then for j,k in ipairs(b)do local l=CCMoveTo:create(c,f)local m=CCEaseSineIn:create(l)local n=CCRotateBy:create(c,360*d)local o=CCScaleTo:create(c,e)local p=CCArray:create()p:addObject(m)p:addObject(n)p:addObject(o)local q=CCSpawn:create(p)local r=CCArray:create()r:addObject(q)r:addObject(CCCallFunc:create(i))local s=CCSequence:create(r)k:runAction(s)end end end
_B(_M,"composeEndEffect",7292,"composeEffect",2294,"removeIcons",1075,"dispose",4532)
function getGuideName(a)return"ComposeItemPanel"end
_B(_M,"unregGuide",635,"nextGuide",833,"regGuide",634,"guideProcess",7153,"_guideLogic",7382,"guideClear",108)
if not _patchedDeepAudit3V1_scripts_game_game_TM_modules_TM_decompose_compose_ComposeItemPanel_lua then _patchedDeepAudit3V1_scripts_game_game_TM_modules_TM_decompose_compose_ComposeItemPanel_lua=true pcall(function()for a,b in ipairs{{mod="game.modules.decompose.DecomposeProxy",noteKey="noteConst"},{mod="game.game_TM.modules_TM.decompose.DecomposeProxy",noteKey="noteConst_TM"}}do if package and package.loaded and package.loaded[b.mod]or b.mod=="game.modules.decompose.DecomposeProxy"then local c,d=pcall(require,b.mod)if c and type(d)=="table"and not d._patchedAudit3TreasureCompose then d._patchedAudit3TreasureCompose=true function d:onComposeQuickTreasureInterFace(a,c)local e=g and g[b.noteKey]or g.noteConst local f=d.DecomposeConst or DecomposeConst if a==nil or a=="err"or a=="fail"or a==false then sendNotification(e.REFINERY_SHOW,{type=f.BUTTON_COMPOSE_TREASURE,tid=nil,err=true})return end sendNotification(e.REFINERY_SHOW,{type=f.BUTTON_COMPOSE_TREASURE,tid=a})end if d.onComposeTreasureInterFace then local e=d.onComposeTreasureInterFace function d.onComposeTreasureInterFace(a,c,f)if c==nil or c=="err"or c=="fail"or c==false then local h=g and g[b.noteKey]or g.noteConst local i=d.DecomposeConst or DecomposeConst sendNotification(h.REFINERY_SHOW,{type=i.BUTTON_COMPOSE_TREASURE,tid=nil,err=true})return end return e(a,c,f)end end end end end end)function quickCompose(a)local b=os.time()if a._is_send==true and a._sendLockUntil and b<a._sendLockUntil then return end a._is_send=false if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_TREASURE)then return end local c=a.proxy:getQucikComposeTreasure()if not c or#c==0 then g.alertSuspend:showAlert(lang"translate_1544")return end a._is_send=true a._sendLockUntil=b+3 a.proxy:composeQuickTreasureInterFace()end function onShowTip(a,b)a._is_send=false a._sendLockUntil=nil local c=b and b.data if not c or c.type~=DecomposeConst.BUTTON_COMPOSE_TREASURE then return end local d=c.tid if c.err or d==nil or d=="err"or d=="fail"or d==false then return end local e={}if type(d)=="table"then for f,h in ipairs(d)do if tonumber(h)then table.insert(e,{g.priceTypeConst.ITEM,tonumber(h),1})end end if#e>0 then g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)end elseif tonumber(d)then local i=tonumber(d)a:composeEffect(function()table.insert(e,{g.priceTypeConst.ITEM,i,1})g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,e)end)else return end a.proxy:clearMap()a:setComposeBtStatus()end end if not _patchedRecheck4Comp_scripts_game_game_TM_modules_TM_decompose__V1 then _patchedRecheck4Comp_scripts_game_game_TM_modules_TM_decompose__V1=true function bgEffect(a)if not a.panel_armMove or tolua.isnull(a.panel_armMove)then return end local b=a:newArmature"baowuhecheng_languang_1"local c=a:newArmature"baowuhecheng_fazhen_1"if c then a.panel_armMove:addNode(c)end if b then a.panel_armMove:addNode(b)end end function plusAction(a)for b=1,5 do local c=a["img_addPlus"..b]if c and not tolua.isnull(c)then c:stopAllActions()local d=CCArray:create()d:addObject(CCFadeTo:create(1.5,128))d:addObject(CCFadeTo:create(1.5,255))c:runAction(CCRepeatForever:create(CCSequence:create(d)))end end end end end)
_R("game/game_TM/modules_TM/decompose/decomposeConst/DecomposeConst",function(...) module(...,const)
SELECTMAXNUM=5
BUTTON_REFINERY_HERO=1
BUTTON_REFINERY_ARM=2
BUTTON_REBORN_HERO=3
BUTTON_REBORN_ARM=4
BUTTON_REBORN_TREASURE=5
BUTTON_COMPOSE_TREASURE=6
BUTTON_REFINERY_AWAKE=7
BUTTON_REBORN_AWAKE=8
BUTTON_REBORN_SPIRIT=9
BUTTON_REFINERY_PET=10
BUTTON_REBORN_PET=11
BUTTON_REFINERY_SPIRIT=12
BUTTON_REFINERY_GOD=13
BUTTON_REBORN_GOD=14
BUTTON_REFINERY_GOD_ANIMAL=15
BUTTON_REBORN_GOD_ANIMAL=16
BUTTON_REBORN_BROCHURE=17
BUTTON_REFINERY_BROCHURE=18
BUTTON_REFINERY_YANWU=19
BUTTON_REBORN_COUNSELLOR_ARM=20
BUTTON_REBORN_SOUL_STONE=21
BUTTON_REBORN_SOUL_JADE=22
BUTTON_REFINERY_FASHION=99
BUTTON_REFINERY_SOULSKILL=100
BUTTON_REBORN_SOULSKILL=101
HERO="hero"
ITEM="item" end)
_R("game/game_TM/modules_TM/decompose/getRewardTip/DecomposeGainItemCell",function(...) module(...,_SU"BaseListViewCell",_PS)
SoulSkillItemWithNameIcon=_RS"itemIcon.SoulSkillItemWithNameIcon"
function setData(a,b)
a:initLayout()
local c=0
if b[1]==g.priceTypeConst.ITEM and g.itemFactory:getItemTypeByTid(b[2])==g.itemConsts.ITEM_TYPE_SPIRIT then
c=g.priceTypeConst.TYPE_8
else
c=g.priceTypeConst.TYPE_5
end
local d=nil
if b[1]==g.priceTypeConst.SPIRIT_COIN then
c=g.priceTypeConst.TYPE_5
d=g.priceIconFactory_TM:createIconById(b[1],b[2],b[3],c,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true)
d:setBgVisible(false)
elseif b["isFake"]==true and g.itemFactory:getItemTypeByTid(b[2])==g.itemConsts.ITEM_TYPE_SOUL_SKILL then
d=SoulSkillItemWithNameIcon:new()
d:setTokenNamed(b["quality"],b[3],g.priceTypeConst.getIconWidthByType(c))
else
d=g.priceIconFactory_TM:createIconById(b[1],b[2],b[3],c,true,g.priceTypeConst.TIPS_TYPE_CLICK,true,true)
end
a:addChild(d)
d:setPositionX(10)
if b[1]==g.priceTypeConst.HERO then
if b["is_awake_hero"]then
local e=g.databaseManager_TM.heroReader:getRowById(b[2])
d:setLabelName(e["awake_name"])
d:setIconHeadPic(e["awake_head_pic"])
end
end
a:setSize(d:getSize())
super.setData(a,b)
end
_B(_M,"initLayout",212) end)
_R("game/game_TM/modules_TM/decompose/getRewardTip/GetRewardTip",function(...) module(...,_SU"BasePanel",_PS)
DecomposeGainItemCell=_RT"decompose.getRewardTip.DecomposeGainItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
DecomposeConst=require("game..game_TM.modules_TM.decompose.decomposeConst.DecomposeConst")
_B(_M,"ctor",6513)
_BT(_M,"sortGodGem",7756)
_B(_M,"sortGemData",5757,"init",8175,"setPanelData",8412,"setListViewPos",6295,"createTabEvent",4639,"createTabSound",3342,"dispose",2)
_BT(_M,"getName",406) end)
_R("game/game_TM/modules_TM/decompose/reborn/RebornItemPanel",function(...) module(...,_SU"BaseUI",_PS)BagConsts=_RM"bag.BagConst.BagConsts"BaseItemIcon=require"game.game_TM.struct_TM.itemIcon.BaseItemIcon"BaseHeroIcon=require"game.game_TM.struct_TM.heroIcon.BaseHeroIcon"DecomposeConst=_RT"decompose.decomposeConst.DecomposeConst"DecomposeProxy=_RT"decompose.DecomposeProxy"RefineryItemIcon=_RT"decompose.refinery.RefineryItemIcon"RebornSpiritItemIcon=_RT"decompose.reborn.RebornSpiritItemIcon"currentSelectedButton=nil shakeScreen=nil
_B(_M,"createInstance",199,"ctor",3618)
_BT(_M,"regNote",6185,"removeNote",5262)
_B(_M,"updateRedPoint",1409)
function init(a)a.panel=g.baseJsonUI:new"UI_Decompose_RebornPanel"a.lb_goldNum=a.panel:getUIByName"Label_goldNum"a.img_gold=a.panel:getUIByName"Image_gold"a.img_add=a.panel:getUIByName"Panel_add"a.img_addPlus=a.panel:getUIByName"Image_add"a.img_bg=a.panel:getUIByName"Image_bg"a.lb_des=a.panel:getUIByName"Label_des"a.img_bg2=a.panel:getUIByName"Image_bg2"a.img_light=a.panel:getUIByName"Image_light"a.panel_des=a.panel:getUIByName"Panel_des"a.bt_reborn=a.panel:getUIByName"Button_reBornConfirm"a.img_note=a.panel:getUIByName"Image_shuoming"a.img_note:setTouchEnabled(true)a.panel_effect=a.panel:getUIByName"Panel_effect"a.bt_more=a.panel:getUIByName"Button_more"a.bt_more:setVisible(false)a.bt_reborn:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a:addChild(a.panel)a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.lb_goldNum:setText(0)a.panel_des:setVisible(false)a.lb_des:setText(lang"decompose_spend_tip")a.bt_reborn:setTitleText(lang"decompose_reborn_tip")a:plusAction()a:bgEffect()a.bt_reborn:setTitleOffsetY(1)a.redImage=a.panel:getUIByName"Image_red"end
_B(_M,"newArmature",3404,"bgEffect",192,"init_index",4115,"plusAction",192)
function createEventTable(a)local b={}b.Image_add=function()a:slotHandler()end b.Button_reBornConfirm=function()a:rebornCheck()end b.Image_shuoming=function()g.moduleManager.open(g.panelNameConst.introductionPanel,146)end b.Button_more=function()a:goMore()end return b end
function createTabSound(a)local b={}b.Button_reBornConfirm=g.soundConst.SOUND_UI_NORMAL_CLICK b.Image_add=g.soundConst.SOUND_UI_NORMAL_CLICK b.Image_shuoming=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_more=g.soundConst.SOUND_UI_NORMAL_CLICK return b end
_BT(_M,"goMore",1173)
_BT(_M,"onAddIcon",7376)
function addIcon(a,b)if b.tempItemType==g.itemConsts.ITEM_TYPE_SPIRIT then a.icon=RebornSpiritItemIcon:new{data=b,type=a.currentSelectedButton,clearCall=function()end}else a.icon=RefineryItemIcon:new{data=b,type=a.currentSelectedButton,clearCall=function()end}end a.img_add:addChild(a.icon)end
_B(_M,"itemIcon",6372,"heroIcon",6161)
function checkMoney(a,b)a.currentSelectedItemPriceType=b[1][1]if a.currentSelectedItemPriceType==2 then a.currentSelectedItemPriceType=1 end a.currentSelectedItemPriceMoney=b[1][2]a.lb_goldNum:setText(a.currentSelectedItemPriceMoney)a.img_gold:loadTexture(g.priceIconFactory_TM:getPriceIconPath(a.currentSelectedItemPriceType))end
_B(_M,"clearIcon",1779)
function slotHandler(a)if a.proxy:checkHasData(a.currentSelectedButton)then g.moduleManager.open(g.panelNameConst_TM.rebornSelectPanel,a.currentSelectedButton)else local b if a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_ARM then b=lang"decompose_arm"elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_TREASURE then b=lang"decompose_treasure"elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_HERO then b=lang"decompose_hero"elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_AWAKE then b=lang"decompose_awake"elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_SPIRIT then b=lang"decompose_spirit"elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_PET then b=lang"decompose_pet"elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_GOD then b=lang"ui_1794"elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_GOD_ANIMAL then b=lang"ui_2058"elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_BROCHURE then b=lang"ui_2492"elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_COUNSELLOR_ARM then b=lang"ui_4152"elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_SOUL_STONE then b=lang"ui_4213"elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_SOUL_JADE then b=lang"ui_4713"end g.alertSuspend:showAlert(string.format(lang"decompose_not_enough_reborn",b))end end
_BT(_M,"onTouchHandle",3280)
function rebornCheck(a)if a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_HERO then local b=a.proxy:getSelectedItemsTb()if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_SOUL)then return end if#b<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_add_tip",lang"decompose_hero"))return end local c=function()if b[1]:isUpGold()then a:reborn()elseif b[1].upgrade_level>0 or b[1]:isAwaked()then if b[1]:isHaveStar()then local c=function()a:reborn(true)end local d=function()a:reborn(false)end local e={cancelCb=c,sureCb=d,tip1=lang"translate_1545",tip2=lang"translate_1546",spendNum=0,title=lang"friend_20",cancelBtnText=lang"translate_1547",sureBtnText=lang"translate_1548"}g.moduleManager.open(g.panelNameConst.spendGoldPanel,e)else a:reborn()end else if(b[1]:getUnUpgradeHtid()or b[1].isProtagonist)and b[1]:isHaveStar()then a:reborn(false)else a:reborn()end end end local function d(a)if b[1]:isHaveWash()then local d={cancelCb=nil,sureCb=c,tip1=lang"translate_2038",tip2="",spendNum=0,title=lang"friend_20",cancelBtnText=lang"friend_19",sureBtnText=lang"friend_18"}g.moduleManager.open(g.panelNameConst.spendGoldNewPanel,d)else c()end end local e=function()d()end e()elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_GOD then local f=a.proxy:getSelectedItemsTb()if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_GOD)then return end if#f<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_add_tip",lang"ui_1794"))return end if f[1]:isHaveRealWashed()then local h={cancelCb=nil,sureCb=function()a:reborn()end,tip1=lang"translate_2458",tip2="",spendNum=0,title=lang"friend_20",cancelBtnText=lang"friend_19",sureBtnText=lang"friend_18"}g.moduleManager.open(g.panelNameConst.spendGoldNewPanel,h)else a:reborn()end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_ARM then local i=a.proxy:getSelectedItemsTb()if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_ARM)then return end if#i<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_add_tip",lang"decompose_arm"))return end if i[1]:isWashed()then local j={cancelCb=nil,sureCb=function()a:reborn()end,tip1=lang"translate_2459",tip2="",spendNum=0,title=lang"friend_20",cancelBtnText=lang"friend_19",sureBtnText=lang"friend_18"}g.moduleManager.open(g.panelNameConst.spendGoldNewPanel,j)else a:reborn()end else a:reborn()end end
function reborn(a,b)local c=a.proxy:getSelectedItemsTb()local d,e,f if a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_TREASURE then if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_TREASURE)then return end if#c<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_add_tip",lang"decompose_treasure"))return end if not g.spendManager_TM:checkIsEnoughByInfo(a.currentSelectedItemPriceType,a.currentSelectedItemPriceMoney,true)then return end e=function()a.proxy:rebornTreasureInterFace(c[1].id)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_ARM then if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_ARM)then return end if#c<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_add_tip",lang"decompose_arm"))return end if not g.spendManager_TM:checkIsEnoughByInfo(a.currentSelectedItemPriceType,a.currentSelectedItemPriceMoney,true)then return end e=function()a.proxy:rebornArmInterFace(c[1].id)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_HERO then if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_SOUL)then return end if#c<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_add_tip",lang"decompose_hero"))return end if not g.spendManager_TM:checkIsEnoughByInfo(a.currentSelectedItemPriceType,a.currentSelectedItemPriceMoney,true)then return end e=function()a.proxy:rebornHeroInterFace(c[1].hid,b)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_AWAKE then if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_AWAKE)then return end if#c<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_add_tip",lang"decompose_awake"))return end if not g.spendManager_TM:checkIsEnoughByInfo(a.currentSelectedItemPriceType,a.currentSelectedItemPriceMoney,true)then return end e=function()a.proxy:rebornAwakeInterFace(c[1].id)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_SPIRIT then if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_SPIRIT)then return end if#c<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_add_tip",lang"decompose_spirit"))return end if not g.spendManager_TM:checkIsEnoughByInfo(a.currentSelectedItemPriceType,a.currentSelectedItemPriceMoney,true)then return end e=function()a.proxy:rebornSpiritInterFace(c[1].id)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_PET then if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_PET)then return end if#c<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_add_tip",lang"decompose_pet"))return end if not g.spendManager_TM:checkIsEnoughByInfo(a.currentSelectedItemPriceType,a.currentSelectedItemPriceMoney,true)then return end e=function()a.proxy:rebornPetInterFace(c[1].id)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_GOD then if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_GOD)then return end if#c<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_add_tip",lang"ui_1794"))return end if not g.spendManager_TM:checkIsEnoughByInfo(a.currentSelectedItemPriceType,a.currentSelectedItemPriceMoney,true)then return end e=function()a.proxy:rebornGodInterFace(c[1].id)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_GOD_ANIMAL then if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_GOD_ANIMAL)then return end if#c<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_add_tip",lang"ui_2058"))return end if not g.spendManager_TM:checkIsEnoughByInfo(a.currentSelectedItemPriceType,a.currentSelectedItemPriceMoney,true)then return end e=function()a.proxy:rebornGodAnimalInterFace(c[1].id)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_BROCHURE then if#c<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_add_tip",lang"ui_2492"))return end if not g.spendManager_TM:checkIsEnoughByInfo(a.currentSelectedItemPriceType,a.currentSelectedItemPriceMoney,true)then return end e=function()a.proxy:rebornBrochureInterFace(c[1].id)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_COUNSELLOR_ARM then if#c<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_add_tip",lang"ui_4152"))return end if not g.spendManager_TM:checkIsEnoughByInfo(a.currentSelectedItemPriceType,a.currentSelectedItemPriceMoney,true)then return end e=function()a.proxy:rebornCounsellorArmInterFace(c[1].id)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_SOUL_STONE then if#c<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_add_tip",lang"ui_4213"))return end if not g.spendManager_TM:checkIsEnoughByInfo(a.currentSelectedItemPriceType,a.currentSelectedItemPriceMoney,true)then return end e=function()a.proxy:rebornSoulStoneInterFace(c[1].id)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REBORN_SOUL_JADE then if#c<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_add_tip",lang"ui_4713"))return end if not g.spendManager_TM:checkIsEnoughByInfo(a.currentSelectedItemPriceType,a.currentSelectedItemPriceMoney,true)then return end e=function()a.proxy:rebornSoulJadeInterFace(c[1].id)end end d=a.proxy:getRebornCheck(c,a.currentSelectedButton,b)f={type=a.currentSelectedButton,quality=a.proxy:checkHasHighQuality(),hasMoney={type=a.currentSelectedItemPriceType,price=a.currentSelectedItemPriceMoney}}g.moduleManager.open(g.panelNameConst_TM.getRewardTip,{d,e,f})end
_B(_M,"rebornEffect",2294)
function onShowTip(a,b)local c=b.data and b.data.no_hero_destiny local d=a.proxy:rebornCheck(a.proxy:getSelectedItemsTb(),a.currentSelectedButton,c)AudioEngine.playEffectByID(g.soundConst.SOUND_TX_DECOMPOSE)a:clearIcon()g.moduleManager.open(g.panelNameConst_TM.gainItemListInfoPanel,d)a.panel_des:setVisible(false)g.spendManager_TM:spendByInfo(a.currentSelectedItemPriceType,a.currentSelectedItemPriceMoney)a.lb_goldNum:setText(0)a.proxy:clearMap()end
_B(_M,"removeIcons",1075,"dispose",4432,"initBg",6363)
if not _patchedDeepAudit3V1_scripts_game_game_TM_modules_TM_decompose_reborn_RebornItemPanel_lua then _patchedDeepAudit3V1_scripts_game_game_TM_modules_TM_decompose_reborn_RebornItemPanel_lua=true pcall(function()local a,b=pcall(require,"game.game_TM.modules_TM.decompose.DecomposeProxy")if a and type(b)=="table"and not b._patchedAudit3DecomposeFull then b._patchedAudit3DecomposeFull=true local c=b.DecomposeConst or DecomposeConst local d=b.ONE_BTN_REFINERY_MAX_NUM or 100 function b.autoSelectedForOneBtn(a,b)a:clearTmpItemMap()a.selectedItemsMap={}for e,f in ipairs(b or{})do if e<=d then if a.currentSelectedType==c.ITEM then a.selectedItemsMap[f.id]=f else a.selectedItemsMap[f.hid]=f end else break end end end function b:onRefineryHeroInterFace(a,b,d)if a~="ok"then return end for e,f in ipairs(d or{})do g.mainData_TM.herosData:delHeroInfo{f}end sendNotification(g.noteConst_TM.REFINERY_SHOW,{type=c.BUTTON_REFINERY_HERO})g.mainData_TM.heroFormationData:updateState()end function b:onRebornHeroInterFace(a,c,d,e)if a~="ok"then return end sendNotification(g.noteConst_TM.REBORN_SHOW,{no_hero_destiny=e})g.mainData_TM.heroFormationData:updateState()if b.FormationTipUtil then b.FormationTipUtil:showFcTip()end end function b:onRefineryYanWuInterFace(a,b)if type(a)=="table"and next(a)~=nil then sendNotification(g.noteConst_TM.REFINERY_SHOW,{type=c.BUTTON_REFINERY_YANWU,reward=a})end end if b.rebornCounsellorArmInterFace then function b:rebornCounsellorArmInterFace(a)g.network:sendMsg("tmRefinery.rebornCounsellorEquip",function(a)if a=="ok"then sendNotification(g.noteConst_TM.REBORN_SHOW)end end,{a})end end if b.rebornSoulStoneInterFace then function b:rebornSoulStoneInterFace(a)g.network:sendMsg("tmRefinery.rebornSoulStone",function(a)if a=="ok"then sendNotification(g.noteConst_TM.REBORN_SHOW)end end,{a})end end if b.rebornSoulJadeInterFace then function b:rebornSoulJadeInterFace(a)g.network:sendMsg("tmRefinery.rebornSoulJade",function(a)if a=="ok"then sendNotification(g.noteConst_TM.REBORN_SHOW)end end,{a})end end end end)end if not _patchedRecheck4Reb_scripts_game_game_TM_modules_TM_decompose__V1 then _patchedRecheck4Reb_scripts_game_game_TM_modules_TM_decompose__V1=true function bgEffect(a)if not a.panel_effect or tolua.isnull(a.panel_effect)then return end local b=a:newArmature"baowuhecheng_languang_1"local c=a:newArmature"baowuhecheng_fazhen_1"if c then a.panel_effect:addNode(c)end if b then a.panel_effect:addNode(b)end end function plusAction(a)if a.img_addPlus and not tolua.isnull(a.img_addPlus)then a.img_addPlus:stopAllActions()local b=CCArray:create()b:addObject(CCFadeTo:create(1.5,128))b:addObject(CCFadeTo:create(1.5,255))a.img_addPlus:runAction(CCRepeatForever:create(CCSequence:create(b)))end end end end)
_R("game/game_TM/modules_TM/decompose/reborn/RebornSelectListViewCell",function(...) module(...,_SU"BaseListViewCell",_PS)
DecomposeProxy=_RT"decompose.DecomposeProxy"
DecomposeConst=_RT"decompose.decomposeConst.DecomposeConst"
BaseHeroIcon=require("game.game_TM.struct_TM.heroIcon.BaseHeroIcon")
_data=nil
_type=nil
_B(_M,"ctor",2410,"initLayout",7890,"createTabEvent",2608,"createTabSound",1928)
function selected(a)
a.proxy:clearMap()
if a._type==DecomposeConst.HERO then
if a._data:getIsLock()==true then
g.alertSuspend:showAlert(lang("translate_889"))
return
end
if a._data:isOnFormation()then
if not a._data.isProtagonist then
g.alertSuspend:showAlert(lang("zyl_decompose_1"))
return
end
end
a.proxy.selectedItemsMap[a._data.hid]=a._data
else
if a._data:getIsLock()==true then
g.alertSuspend:showAlert(lang("zyl_decompose_4"))
return
end
if a:checkRebornArm()then g.alertSuspend:showAlert(lang("decompose_reborn_cell_no_reborn"))return end
a.proxy.selectedItemsMap[a._data.id]=a._data
end
a.proxy.currentSelectedType=a._type
sendNotification(g.noteConst_TM.REBORN_CELL_SELECTED)
end
_B(_M,"setData",3133,"addItemIcon",6165,"addHeroIcon",5760) _BT(_M,"checkRebornArm",4550)
function setCellInfo(a,b)
if b.tempItemType then
a._type=DecomposeConst.ITEM
a:addItemIcon(b)
a.lb_name:setText(b.dbItem.name)
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
if b.tempItemType==g.itemConsts.ITEM_TYPE_ARM or b.tempItemType==g.itemConsts.ITEM_TYPE_TREASURE then
a.lb_level:setText(string.format(lang("decompose_lv_tip"),b.reinforce_level))
a.lb_break:setText(lang("decompose_reinforce_tip"))
a.lb_breakNum:setText(b.progress_level)
elseif b.tempItemType==g.itemConsts.ITEM_TYPE_AWAKE then
a.lb_level:setText("")
a.lb_break:setText(lang("decompose_progress_tip"))
a.lb_breakNum:setText(b.progress_level)
elseif b.tempItemType==g.itemConsts.ITEM_TYPE_SPIRIT then
a.lb_level:setText(string.format(lang("decompose_lv_tip"),b.reinforce_level))
elseif b.tempItemType==g.itemConsts.ITEM_TYPE_PET then
a.lb_level:setText(string.format(lang("decompose_lv_tip"),b.reinforce_level))
a.lb_break:setText(lang("decompose_reinforce_star_tip"))
a.lb_breakNum:setText(b.progress_level)
elseif b.tempItemType==g.itemConsts.ITEM_TYPE_BROCHURE then
a.lb_level:setText(string.format(lang("decompose_lv_tip"),b.reinforce_level))
a.lb_break:setText(lang("decompose_reinforce_star_tip"))
a.lb_breakNum:setText(b.progress_level)
elseif b.tempItemType==g.itemConsts.ITEM_TYPE_GOD_ANIMAL then
a.lb_level:setText(string.format(lang("decompose_lv_tip"),b.reinforce_level))
a.lb_break:setText(lang("decompose_reinforce_star_tip"))
a.lb_breakNum:setText(b.star_level)
a.lb_name:setText(string.format("%s%s",b.dbItem.name,(b.progress_level>0)and"+"..b.progress_level or""))
elseif b.tempItemType==g.itemConsts.ITEM_TYPE_GOD then
a.lb_level:setText("")
a.lb_break:setText(lang("ui_579"))
a.lb_breakNum:setText(b.upgrade_level)
elseif b.tempItemType==g.itemConsts.ITEM_TYPE_COUNSELLOR_ARM then
a.lb_level:setText(string.format(lang("decompose_lv_tip"),b.reinforce_level))
a.lb_break:setText(lang("ui_2944"))
a.lb_breakNum:setText(b.advance_level)
elseif b.tempItemType==g.itemConsts.ITEM_TYPE_SOUL_STONE then
a.lb_level:setText(string.format(lang("decompose_lv_tip"),b.reinforce_level))
a.lb_break:setText(lang("translate_3701"))
a.lb_breakNum:setText(b.progress_level)
elseif b.tempItemType==g.itemConsts.ITEM_TYPE_SOUL_JADE then
a.lb_level:setText(string.format(lang("decompose_lv_tip"),b.reinforce_level))
a.lb_break:setText(lang("translate_3701"))
a.lb_breakNum:setText(b.progress_level)
end
else
a._type=DecomposeConst.HERO
a:addHeroIcon(b)
a.lb_name:setText(b:getName())
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.record.init_quality)))
a.lb_level:setText(string.format("LV.%s",b.level))
a.lb_break:setText(lang("decompose_progress_tip"))
a.lb_breakNum:setText(b.evolve_level)
end
end
_B(_M,"dispose",803) end)
_R("game/game_TM/modules_TM/decompose/reborn/RebornSelectPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
DecomposeConst=_RT"decompose.decomposeConst.DecomposeConst"
DecomposeProxy=_RT"decompose.DecomposeProxy"
RebornSelectListViewCell=_RT"decompose.reborn.RebornSelectListViewCell"
RebornSelectListViewSpiritCell=_RT"decompose.reborn.RebornSelectListViewSpiritCell"
_B(_M,"ctor",5191,"initLayout",4426,"initListView",1876)
function updateData(a,b)
a._listViewAdapter:regUI(a.listview,RebornSelectListViewCell,135,2,2,460,8)
local c={}
if b==DecomposeConst.BUTTON_REBORN_ARM then
c=a.proxy:getRebornArm()
elseif b==DecomposeConst.BUTTON_REBORN_HERO then
c=a.proxy:getRebornHero()
elseif b==DecomposeConst.BUTTON_REBORN_TREASURE then
c=a.proxy:getRebornTreasure()
elseif b==DecomposeConst.BUTTON_REBORN_AWAKE then
c=a.proxy:getRebornAwake()
elseif b==DecomposeConst.BUTTON_REBORN_PET then
c=a.proxy:getRebornPet()
elseif b==DecomposeConst.BUTTON_REBORN_GOD then
c=a.proxy:getRebornGod()
elseif b==DecomposeConst.BUTTON_REBORN_GOD_ANIMAL then
c=a.proxy:getRebornGodAnimal()
elseif b==DecomposeConst.BUTTON_REBORN_BROCHURE then
c=a.proxy:getRebornBrochure()
elseif b==DecomposeConst.BUTTON_REBORN_COUNSELLOR_ARM then
c=a.proxy:getRebornCounsellorArm()
elseif b==DecomposeConst.BUTTON_REBORN_SOUL_STONE then
c=a.proxy:getRebornSoulStone()
elseif b==DecomposeConst.BUTTON_REBORN_SOUL_JADE then
c=a.proxy:getRebornSoulJade()
elseif b==DecomposeConst.BUTTON_REBORN_SPIRIT then
c=a.proxy:getRebornSpirit()
a._listViewAdapter:regUI(a.listview,RebornSelectListViewSpiritCell,135,2,2,460,8)
end
a._listViewAdapter:resetData(c)
end
_B(_M,"dispose",2196)
_BT(_M,"getName",466) end)
_R("game/game_TM/modules_TM/decompose/refinery/RefineryItemIcon",function(...) module(...,_SU"BaseUI",_PS)
BaseItemIcon=require("game.game_TM.struct_TM.itemIcon.BaseItemIcon")
BaseHeroIcon=require("game.game_TM.struct_TM.heroIcon.BaseHeroIcon")
DecomposeConst=_RT"decompose.decomposeConst.DecomposeConst"
DecomposeProxy=_RT"decompose.DecomposeProxy"
_B(_M,"createInstance",199,"ctor",5002,"init",6677,"addItemIcon",7217,"getItemIcon",1037,"getIconQuality",660,"createTabEvent",4206,"createTabSound",1932)
_BT(_M,"slotHandler",7243)
_B(_M,"removeItem",5738) end)
_R("game/game_TM/modules_TM/decompose/refinery/RefineryItemPanel",function(...) module(...,_SU"BaseUI",_PS)DecomposeConst=_RM"decompose.decomposeConst.DecomposeConst"DecomposeProxy=_RM"decompose.DecomposeProxy"RefinerySlot=_RM"decompose.refinery.RefinerySlot"RefinerySlot2=_RM"decompose.refinery.RefinerySlot2"BagConsts=_RM"bag.BagConst.BagConsts"BaseItemIcon=_RS"itemIcon.BaseItemIcon"BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"currentSelectedButton=nil shakeScreen=nil
_B(_M,"createInstance",199,"ctor",4645,"regNote",6594,"removeNote",5732)
function init(a)a.panel=g.baseJsonUI:new"UI_Decompose_RefineryPanel"a.panel_slot=a.panel:getUIByName"Panel_slot"a.bt_shop=a.panel:getUIByName"Button_shop"a.bt_sell=a.panel:getUIByName"Button_sell"a.panel_show=a.panel:getUIByName"Panel_show"a.bt_autoAdd=a.panel:getUIByName"Button_autoAdd"a.bt_refineryConfirm=a.panel:getUIByName"Button_refineryConfirm"a.bt_oneBtnRefinery=a.panel:getUIByName"Button_oneBtn_refineryConfirm"a.panel_armMove=a.panel:getUIByName"Panel_armMove"a.panel_showBg=a.panel:getUIByName"Panel_showBg"a.panel_showBgUp=a.panel:getUIByName"Panel_showBgUp"a.bt_autoAdd:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.bt_refineryConfirm:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.bt_oneBtnRefinery:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a:addChild(a.panel)a:setSize(a.panel:getSize())a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a.bt_autoAdd:setTitleText(lang"decompose_auto_add")a.bt_refineryConfirm:setTitleText(lang"decompose_refinery_tip")a:bgEffect()a.bt_autoAdd:setTitleOffsetY(1)a.bt_refineryConfirm:setTitleOffsetY(1)a.redImage=a.panel:getUIByName"Image_red"end
_B(_M,"initSlot",4285,"init_index",3098)
_BT(_M,"updateRedPoint",8152)
_B(_M,"createRedIcon",5213,"initBg",8243)
function createEventTable(a)local b={}b.Button_autoAdd=function()a:autoHandler()end b.Button_refineryConfirm=function()a:refinery()end b.Button_oneBtn_refineryConfirm=function()a:oneBtnRefinery()end b.Button_shop=function()a:goShop()end b.Button_sell=function()a:sell()end b.Button_more=function()a:goMore()end return b end
function createTabSound(a)local b={}b.Button_autoAdd=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_refineryConfirm=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_oneBtn_refineryConfirm=g.soundConst.SOUND_UI_NORMAL_CLICK b.Button_shop=g.soundConst.SOUND_SHOP b.Button_sell=g.soundConst.SOUND_SHOP b.Button_more=g.soundConst.SOUND_SHOP return b end
_B(_M,"goShop",7676) _BT(_M,"goMore",1173)
function sell(a)local b if a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_HERO then b=BagConsts.BUTTONSOULFRAGMENT elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_ARM then b=BagConsts.BUTTONFRAGMENT elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_AWAKE then b=BagConsts.BUTTONAWAKEFRAGMENT elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_PET then b=BagConsts.BUTTONPETFRAGMENT elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_GOD then b=BagConsts.BUTTONGODFRAGMENT elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_GOD_ANIMAL then b=BagConsts.BUTTONGODANIMALFRAGMENT elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_BROCHURE then b=BagConsts.BUTTONBROCHUREFRAGMENT end if#a.proxy:getItemFragmentTbByBagType(BagConsts.BAG[b])>0 then g.moduleManager.open(g.panelNameConst.bagFragmentSellPanel,{index=b})else g.alertSuspend:showAlert(string.format(lang"zyl_decompose_2",BagConsts.BAGNAME[b]))end end
function refinery(a)local b={}for c,d in pairs(a.proxy.selectedItemsMap)do table.insert(b,c)end local e,f,h if a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_HERO then if#b<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_add_tip",lang"decompose_hero"))return end f=function()local c=false for d,e in pairs(a.proxy.selectedItemsMap)do if e.record and g.famousHeroBookManager:hasFamousHeroBookByPrototypeId(e.record.prototype)then c=true g.alertManager:showAlert(lang"translate_2869",function(...)a.proxy:refineryHeroInterFace(b)end,lang"friend_18")break end end if not c then a.proxy:refineryHeroInterFace(b)end end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_ARM then if#b<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_add_tip",lang"decompose_arm"))return end f=function()a.proxy:refineryArmInterFace(b)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_AWAKE then if#b<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_add_tip",lang"decompose_awake"))return end f=function()a.proxy:refineryAwakeInterFace(b)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_PET then if#b<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_add_tip",lang"decompose_pet"))return end f=function()a.proxy:refineryPetInterFace(b)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_SPIRIT then if#b<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_add_tip",lang"decompose_spirit"))return end f=function()a.proxy:refinerySpiritInterFace(b)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_GOD then if#b<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_add_tip",lang"ui_1794"))return end b={}for i,j in pairs(a.proxy.selectedItemsMap)do b[i]=j.num end f=function()a.proxy:refineryGodInterFace(b)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_GOD_ANIMAL then if#b<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_add_tip",lang"ui_2058"))return end f=function()a.proxy:refineryGodAnimalInterFace(b)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_BROCHURE then if#b<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_add_tip",lang"ui_2492"))return end f=function()a.proxy:refineryBrochureInterFace(b)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_YANWU then if#b<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_add_tip",lang"ui_4018"))return end f=function()a.proxy:refineryYanWuInterFace(b)end end e=a.proxy:getRefineryCheck(a.proxy.selectedItemsMap,a.currentSelectedButton)h={type=a.currentSelectedButton,quality=a.proxy:checkHasHighQuality(),change=a.proxy:checkHasChange()}g.moduleManager.open(g.panelNameConst.getRewardTip,{e,f,h})end
function oneBtnRefinery(a)local b a.proxy.currentSelectedType=DecomposeConst.ITEM if a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_HERO then a.proxy.currentSelectedType=DecomposeConst.HERO b=a.proxy:getHeroAutoMode()if#b<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_no_purple_tip",lang"decompose_hero"))return end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_ARM then b=a.proxy:getArmAutoMode()if#b<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_no_purple_tip",lang"decompose_arm"))return end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_AWAKE then b=a.proxy:getAwakeAutoMode()if#b<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_no_purple_tip",lang"decompose_awake"))return end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_PET then b=a.proxy:getPetAutoMode()if#b<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_no_purple_tip",lang"decompose_pet"))return end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_SPIRIT then b=a.proxy:getRefinerySpiritAutoMode()if#b<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_no_spirit_tip",lang"decompose_spirit"))return end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_GOD then b=a.proxy:getRefineryGodAutoMode()if#b<=0 then g.alertSuspend:showAlert(lang"translate_914")return end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_GOD_ANIMAL then b=a.proxy:getRefineryGodAnimalAutoMode()if#b<=0 then g.alertSuspend:showAlert(lang"translate_1164")return end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_BROCHURE then b=a.proxy:getRefineryBrochureAutoMode()if#b<=0 then g.alertSuspend:showAlert(lang"translate_1553")return end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_YANWU then b=a.proxy:getRefineryYanWuAutoMode()if#b<=0 then g.alertSuspend:showAlert(lang"translate_3434")return end end a.proxy:autoSelectedForOneBtn(b)local c={}for d,e in pairs(a.proxy.selectedItemsMap)do table.insert(c,d)end local f,h f=a.proxy:getRefineryCheck(a.proxy.selectedItemsMap,a.currentSelectedButton)local i=function(...)g.rewardManager:addRewardsByFixTb(f,false)g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,f)a.proxy:clearMap()end if a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_HERO then h=function()a.proxy:refineryHeroInterFace(c)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_ARM then h=function()a.proxy:refineryArmInterFace(c)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_AWAKE then h=function()a.proxy:refineryAwakeOneBtn(c,i)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_PET then h=function()a.proxy:refineryPetInterFace(c)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_SPIRIT then if g.mainData_TM.bagData:bagIsFullByBagType(BagConsts.BAG_SPIRIT)then return end h=function()a.proxy:refinerySpiritInterFace(c)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_GOD then c={}for j,k in pairs(a.proxy.selectedItemsMap)do c[j]=k.num end h=function()a.proxy:refineryGodInterFace(c)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_GOD_ANIMAL then h=function()a.proxy:refineryGodAnimalInterFace(c)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_BROCHURE then h=function()a.proxy:refineryBrochureInterFace(c)end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_YANWU then h=function()a.proxy:refineryYanWuInterFace(c)end end h()end
function autoHandler(a)local b a.proxy.currentSelectedType=DecomposeConst.ITEM if a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_HERO then a.proxy.currentSelectedType=DecomposeConst.HERO b=a.proxy:getHeroAutoMode()if#b<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_no_purple_tip",lang"decompose_hero"))return end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_ARM then b=a.proxy:getArmAutoMode()if#b<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_no_purple_tip",lang"decompose_arm"))return end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_AWAKE then b=a.proxy:getAwakeAutoMode()if#b<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_no_purple_tip",lang"decompose_awake"))return end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_PET then b=a.proxy:getPetAutoMode()if#b<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_no_purple_tip",lang"decompose_pet"))return end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_SPIRIT then b=a.proxy:getRefinerySpiritAutoMode()if#b<=0 then g.alertSuspend:showAlert(string.format(lang"decompose_no_spirit_tip",lang"decompose_spirit"))return end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_GOD then b=a.proxy:getRefineryGodAutoMode()if#b<=0 then g.alertSuspend:showAlert(lang"translate_914")return end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_GOD_ANIMAL then b=a.proxy:getRefineryGodAnimalAutoMode()if#b<=0 then g.alertSuspend:showAlert(lang"translate_1164")return end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_BROCHURE then b=a.proxy:getRefineryBrochureAutoMode()if#b<=0 then g.alertSuspend:showAlert(lang"translate_1553")return end elseif a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_YANWU then b=a.proxy:getRefineryYanWuAutoMode()if#b<=0 then g.alertSuspend:showAlert(lang"translate_3434")return end end a.slot:addIcon(a.proxy:autoSelected(b))a:refreshBtnState()end
_B(_M,"onAddIcon",2203)
_BT(_M,"refreshBtnState",6420)
_B(_M,"newArmature",3404,"bgEffect",192)
function onShowTip(a,b)local c=b.data if c.type==DecomposeConst.BUTTON_COMPOSE_TREASURE then return end a.bt_autoAdd:setTouchEnabled(true)a.bt_refineryConfirm:setTouchEnabled(true)local d=a.proxy:refineryCheck(a.proxy:getSelectedItemsTb(),a.currentSelectedButton)a.slot:clearIcon()g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,d)a.bt_autoAdd:setTouchEnabled(true)a.bt_refineryConfirm:setTouchEnabled(true)a.proxy:clearMap()a:refreshBtnState()end
_B(_M,"removeIcons",1404,"dispose",3668)
if not _patchedDeepAudit3V1_scripts_game_game_TM_modules_TM_decompose_refinery_RefineryItemPanel_lua then _patchedDeepAudit3V1_scripts_game_game_TM_modules_TM_decompose_refinery_RefineryItemPanel_lua=true pcall(function()local a,b=pcall(require,"game.game_TM.modules_TM.decompose.DecomposeProxy")if a and type(b)=="table"and not b._patchedAudit3DecomposeFull then b._patchedAudit3DecomposeFull=true local c=b.DecomposeConst or DecomposeConst local d=b.ONE_BTN_REFINERY_MAX_NUM or 100 function b.autoSelectedForOneBtn(a,b)a:clearTmpItemMap()a.selectedItemsMap={}for e,f in ipairs(b or{})do if e<=d then if a.currentSelectedType==c.ITEM then a.selectedItemsMap[f.id]=f else a.selectedItemsMap[f.hid]=f end else break end end end function b:onRefineryHeroInterFace(a,b,d)if a~="ok"then return end for e,f in ipairs(d or{})do g.mainData_TM.herosData:delHeroInfo{f}end sendNotification(g.noteConst_TM.REFINERY_SHOW,{type=c.BUTTON_REFINERY_HERO})g.mainData_TM.heroFormationData:updateState()end function b:onRebornHeroInterFace(a,c,d,e)if a~="ok"then return end sendNotification(g.noteConst_TM.REBORN_SHOW,{no_hero_destiny=e})g.mainData_TM.heroFormationData:updateState()if b.FormationTipUtil then b.FormationTipUtil:showFcTip()end end function b:onRefineryYanWuInterFace(a,b)if type(a)=="table"and next(a)~=nil then sendNotification(g.noteConst_TM.REFINERY_SHOW,{type=c.BUTTON_REFINERY_YANWU,reward=a})end end if b.rebornCounsellorArmInterFace then function b:rebornCounsellorArmInterFace(a)g.network:sendMsg("tmRefinery.rebornCounsellorEquip",function(a)if a=="ok"then sendNotification(g.noteConst_TM.REBORN_SHOW)end end,{a})end end if b.rebornSoulStoneInterFace then function b:rebornSoulStoneInterFace(a)g.network:sendMsg("tmRefinery.rebornSoulStone",function(a)if a=="ok"then sendNotification(g.noteConst_TM.REBORN_SHOW)end end,{a})end end if b.rebornSoulJadeInterFace then function b:rebornSoulJadeInterFace(a)g.network:sendMsg("tmRefinery.rebornSoulJade",function(a)if a=="ok"then sendNotification(g.noteConst_TM.REBORN_SHOW)end end,{a})end end end end)end if not _patchedRecheck4RefI_scripts_game_game_TM_modules_TM_decompose__V1 then _patchedRecheck4RefI_scripts_game_game_TM_modules_TM_decompose__V1=true function bgEffect(a)if not a.panel_armMove or tolua.isnull(a.panel_armMove)then return end local b=a:newArmature"baowuhecheng_languang_1"local c=a:newArmature"baowuhecheng_fazhen_1"if c then a.panel_armMove:addNode(c)end if b then a.panel_armMove:addNode(b)end end end if not _patchedRecheck5RefineryItemV1 then _patchedRecheck5RefineryItemV1=true function refreshBtnState(a)if not a.bt_oneBtnRefinery or tolua.isnull(a.bt_oneBtnRefinery)then return end local b=(g and g.mainData_TM and string.find(_NAME or"","game_TM",1,true))and g.mainData_TM or(g and g.mainData)local c=b and b.userdata local d=tonumber(c and c.currentConfig and c.currentConfig.treasure_allRecycle_lv)or 999 local e=tonumber(c and c.level)or 1 if e>=d and a.currentSelectedButton==DecomposeConst.BUTTON_REFINERY_AWAKE and a.proxy and not next(a.proxy:getSelectedItemsTb()or{})then a.bt_oneBtnRefinery:setVisible(true)a.bt_refineryConfirm:setVisible(false)else a.bt_oneBtnRefinery:setVisible(false)a.bt_refineryConfirm:setVisible(true)end end end end)
