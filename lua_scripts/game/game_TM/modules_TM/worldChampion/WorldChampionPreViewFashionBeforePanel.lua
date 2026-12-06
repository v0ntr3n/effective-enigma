--! @FileName: 'WorldChampionPreViewFashionPanel.lua'
--! @Author:chengxuefeng
--! @Date: ''
--! @file:''
--! @brief: ''


module( ... , seeall("ui.BasePanel") , package.seeall)

WorldChampionProxy = require("game.game_TM.modules_TM.worldChampion.WorldChampionProxy")
TabButtonList = require("ui.TabButtonList")

function ctor(self, options, data)
	super.ctor(self)

	self:_initLayout()

	-- self:setOutSideClose(true)
end

function _initLayout(self)
	self.panel = g.baseJsonUI:new("UI_world_champion_show_tm_before")
	self:addWidget(self.panel)
    self.panel:addEvent(self:_createEventTab())
    self:initWidgetVariables(self.panel)

    self:initPanel()
end

function addNoter(self) 
end

function removeNoter(self)
end

function initPanel(self)
    -- self._isSelect = false
    -- self.Image_select:setVisible(self._isSelect)
    self:initTabBtns()
end

function initTabBtns(self)
    local buttonmaps = {}
    self.buttonList =  {}

    self.tabButtons = TabButtonList:new()
    self.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf, 0xa2, 0x75),ccc3(0x26, 0x17, 0x17),ccc3(0xff, 0xff, 0xff),ccc3(0x5c, 0x33, 0x20),ccc3(0x5c, 0x33, 0x20))
    local buttonmaps =  {}
    buttonmaps[self.Button_nan] = function ()
        -- nan
        self:showSubPanel(1)
    end
    buttonmaps[self.Button_nv] = function () 
        -- nv
        self:showSubPanel(2)
    end
    
    self.buttonList = {self.Button_nan,self.Button_nv}

    self.tabButtons:setAllDefaultSound()
    self.tabButtons:setBtnList(self.buttonList)
    self.tabButtons:setButtons(buttonmaps)

    -- 默认选中的必须是可见的
    self.tabButtons:setDefaultSelect(self.Button_nan)
    self:showSubPanel(1)

    
    g.util.addLabelStrokeHex(self.panel:getUIByName("Label_nan"), "9e5322", 1)
    g.util.addLabelStrokeHex(self.panel:getUIByName("Label_nv"), "9e5322", 1)
end

function showSubPanel(self,type)
    if type == 1 then
        self:showLihui(1857)
        self.Image_nan:setVisible(true)
        self.Image_nan1:setVisible(true)
        self.Image_nv:setVisible(false)
        self.Image_nv1:setVisible(false)
    else
        self:showLihui(1858)
        self.Image_nan:setVisible(false)
        self.Image_nan1:setVisible(false)
        self.Image_nv:setVisible(true)
        self.Image_nv1:setVisible(true)
    end
end

function showLihui(self,lh_id)
    self.Panel_pos:removeAllChildrenWithCleanup(true)
    if lh_id then
        self._lihui_sprite = g.spineSpriteManager:getLihuiSprite(lh_id)
        self._lihui_sprite:setScale(1)
        self.Panel_pos:addChild(self._lihui_sprite)
    end 
end

function _createEventTab(self)
    local tb = {}
    -- tb["Image_bgSelect"] = function() self:selected() end
    tb["Button_close"] = function() 
        self:close()
    end
	return tb
end

function _createTabSound(self)
    local tb = {}
    -- tb["Image_bgSelect"] = g.soundConst.SOUND_SELECTED
    tb["Button_close"] = g.soundConst.SOUND_UI_NORMAL_BACK
    return tb
end

function selected(self)
    -- if self._isSelect == false then
    --     self._isSelect = true
    --     self.img_choose:setVisible(true)
    -- else
    --     self._isSelect = false
    --     self.img_choose:setVisible(false)
    -- end

    self._isSelect = not self._isSelect
    self.Image_select:setVisible(self._isSelect)
    
end

function getName(self)
	return g.panelNameConst_TM.worldChampionPreViewFashionBeforePanel
end

function dispose(self)
    self:removeNoter()
    if self._isSelect then
        EnWorldChampionProxy = require("game.game_TM.modules_TM.worldChampion.EnWorldChampionProxy"):ins()
        EnWorldChampionProxy:savePopDate()
    end
    self._isSelect = nil

	super.dispose(self)
end

