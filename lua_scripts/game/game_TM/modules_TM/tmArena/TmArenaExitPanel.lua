module(..., seeall("ui.BasePanel"), package.seeall)
function getName(self)
  return g.panelNameConst_TM.tmArenaExitPanel
end
function addNoter(self)
end
function removeNoter(self)
end
function ctor(self, options, arg)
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
function removeRes(self)
end
function _initLayout(self)
  self.panel = g.baseJsonUI:new("UI_current_tips")
  self:initWidgetVariables(self.panel)
  self:addWidget(self.panel)
  self.panel:addEvent(self:createTabEvent())
  self.panel:addTouchBeginSoundMap(self:createTabSound())
  self:initPanel()
end
function createTabEvent(self)
  local tab = {}
  tab["Button_confirm"] = function()
    self:close()
  end
  return tab
end
function createTabSound(self)
  local tab = {}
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
