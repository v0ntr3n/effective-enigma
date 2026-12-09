module(..., seeall("ui.BasePanel"), package.seeall)
SuperMapEnterProxy = require("game.game_TM.modules_TM.superMap.enterView.SuperMapEnterProxy")
SuperMapTimeUtil = require("game.game_TM.modules_TM.superMap.enterView.SuperMapTimeUtil")
SuperMapConst = require("game.game_TM.consts_TM.SuperMapConst")
function ctor(self, options, args)
  super.ctor(self, options)
  self.proxy = self:getProxy()
  self.proxy:checkDataAvialable(function()
    self:dataReady(args)
  end)
end
function getProxy(self)
  return SuperMapEnterProxy:ins()
end
function dataReady(self, args)
  self.isPass = g.mainData_TM.superMapData:getIsPass()
  self:initlayout()
  self:setOutSideClose(true, false)
  self:initTimer()
  self.timeId = g.timerManager:addTimer(1, function()
    self:initTimer()
  end)
end
function initlayout(self)
  self.layout = g.baseJsonUI:new("UI_clanContend_ad_tm")
  self:addWidget(self.layout)
  self.countdown = self.layout:getUIByName("Label_daojishi")
  self.CheckBox = self.layout:getUIByName("CheckBox_13")
  local function callCheckBox(sender, eventType)
    if eventType == CHECKBOX_STATE_EVENT_SELECTED then
      self.isPass = true
    elseif eventType == CHECKBOX_STATE_EVENT_UNSELECTED then
      self.isPass = false
    end
    g.mainData_TM.superMapData:setIsPass(self.isPass)
    self.CheckBox:setSelectedState(self.isPass)
  end
  self.CheckBox:setSelectedState(self.isPass)
  self.CheckBox:addEventListenerCheckBox(callCheckBox)
  self.layout:addEvent(self:createEventTable())
  self.layout:addTouchBeginSoundMap(self:createTabSound())
end
function initTimer(self)
  local phase, startTime, countTime = SuperMapTimeUtil:getcountDown(true)
  if countTime - g.timeManager:getServerTime() < 0 then
    if self.timeId then
      g.timerManager:removeTimer(self.timeId)
      self.timeId = nil
    end
  end
  local time = g.timeUtil:getDayTimeStringBySecond(countTime - g.timeManager:getServerTime(), true)
  self.countdown:setText(string.format("%s%s", SuperMapConst.COMPETITION_PHASE_DES[phase].dec, time))
end
function createTabSound(self)
  local tab = {}
  tab["Button_go"] = g.soundConst.SOUND_UI_NORMAL_CLICK
  return tab
end
function createEventTable(self)
  local tab = {}
  tab["Button_go"] = function()
    if not g.mainData_TM.legionCrossServerData:getGuildID() then
      return g.alertSuspend:showAlert(lang("translate_3578"))
    end
    g.moduleManager.open(g.panelNameConst_TM.superMapEnterPanel)
  end
  return tab
end
function close(self)
  super.close(self)
end
function dispose(self)
  if self.timeId then
    g.timerManager:removeTimer(self.timeId)
    self.timeId = nil
  end
  super.dispose(self)
end
function getName(self)
  return g.panelNameConst_TM.superMapPreviewPanel
end
