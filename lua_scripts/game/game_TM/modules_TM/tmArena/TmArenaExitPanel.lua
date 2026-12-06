--! @FileName: 'TmArenaExitPanel.lua'
--! @Author:chengxuefeng
--! @Pwd:''
--! @Date: ''
--! @brief: ''


module(... , seeall("ui.BasePanel") , package.seeall)

function getName(self)
    return g.panelNameConst_TM.tmArenaExitPanel
end

function addNoter(self)
    -- regNotification(g.noteConst_TM.ENTER_VIEW_CLOSE_SMALLGAME , self.close , self)
end

function removeNoter(self)
    -- if hasNotification(g.noteConst_TM.ENTER_VIEW_CLOSE_SMALLGAME, self) then
    --     removeNotification(g.noteConst_TM.ENTER_VIEW_CLOSE_SMALLGAME, self)
    -- end
end

function ctor(self,options,arg)
    super.ctor(self)

    self:dataReady()
end

function dataReady(self)
    self:loadRes()
    self:addNoter()
    self:_initLayout()
    self:panelReady()
end

function loadRes(self)
end

function removeRes( self )
end

function _initLayout(self)
    self.panel = g.baseJsonUI:new("UI_current_tips")
    self:initWidgetVariables(self.panel)
    self:addWidget(self.panel)
    self.panel:addEvent(self:createTabEvent())
    self.panel:addTouchBeginSoundMap(self:createTabSound())
    -- self:setOutSideClose(true)

    self:initPanel()
end

function createTabEvent(self)
    local tab = {}
    tab["Button_confirm"] = function()
        -- sendNotification(g.noteConst_TM.NOTE_TM_ARENA_CLOSE)
        self:close() 
    end
    return tab
end

function createTabSound(self)
    local tab = {}
    -- tab["Button_confirm"] = g.soundConst.SOUND_UI_NORMAL_BACK
    tab["Button_confirm"] = g.soundConst.SOUND_UI_NORMAL_CLICK
    return tab
end

function initPanel(self)
end

function dispose(self)
    self:removeNoter()
    self:removeRes()

    super.dispose(self)
end