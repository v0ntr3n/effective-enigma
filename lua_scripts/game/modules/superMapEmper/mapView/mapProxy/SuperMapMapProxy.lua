module(..., seeall("core.BaseProxy"), package.seeall)
SuperMapNetwork = require("game.modules.superMapEmper.SuperMapNetwork")
SpecialTextEventDto = require("game.struct.story.storyEvents.SpecialTextEventDto")
_ins = nil
function ins(self)
  _ins = _ins or self:new()
  return _ins
end
function ctor(self)
  super.ctor(self)
  self.network = SuperMapNetwork:ins()
  self.isAutoBattle = false
  self.configReader = g.databaseManager.clanContendEmperReader:getRowById(1)
end
function loginSuperMap(self, cbFun)
  self.loginCbFun = cbFun
  self:getHostInfo()
end
function getHostInfo(self)
  local callBackFun = function(ret, args)
    self:loginConnect(ret)
  end
  g.network:sendMsg("crossCrazyWar.getHostInfo", callBackFun)
end
function loginConnect(self, ret)
  self.network.mToken = "0"
  self.login_result = self.network:connect(ret.ip, ret.port)
  self:login()
end
function login(self)
  if (self.login_result) then
    local callBackFun = function(ret, args)
      self.loginCbFun(ret, args)
    end
    local serverId = g.mainData.userdata.server_id
    local pid = g.mainData.userdata.pid
    self.network:sendMsg("crossCrazyWar.login", callBackFun, { serverId, pid })
  else
    g.alertSuspend:showAlert(lang("login_14"))
  end
end
function toString()
  return "SuperMapMapProxy"
end
function essentialData(self)
  return { g.mainData.superMapEmperMapData }
end
function sendEnterMap(self, cbFun, loginRet)
  self.network:sendMsg(g.netConst.CS_CC_USER_ENTER_EMPER, function(ret, args)
    if ret.err == 0 then
      cbFun(ret)
    else
      self:dealRespErrCode(ret.err)
    end
  end)
end
function setMapIns(self, mapGroupIns)
  self._mapIns = mapGroupIns
  self._curMapData = g.mainData.superMapEmperMapData
end
function getGuildBattleLog(self, cbFun, round)
  local callBackFun = function(ret, args)
    if ret.err == 0 then
      self.RivalUserList = ret.ret["RivalUserList"]
      self.GuildUserList = ret.ret["GuildUserList"]
      cbFun(ret, args)
    else
      self:dealRespErrCode(ret.err)
    end
  end
  g.network:sendMsg("crossCrazyWar.getGuildBattleLog", callBackFun, { round })
end
function getBattleLogUserDataByUid(self, uid)
  if self.RivalUserList[tostring(uid)] then
    return self.RivalUserList[tostring(uid)]
  end
  for k, v in ipairs(self.GuildUserList) do
    if v.Uid == uid then
      return v
    end
  end
end
function mergeTable(self)
  local tab = {}
  for k, v in pairs(self.BattleUserList) do
    table.insert(tab, v)
  end
  for k, v in pairs(self.NoBattleUserList) do
    table.insert(tab, v)
  end
  return tab
end
function justPlay(self, cbFun)
  local callBackFun = function(ret, args)
    self.userData.userSelfInfo.ReviveReduction = ret.ReviveReduction or 0
    if ret.err == 0 then
      if cbFun then
        cbFun()
      end
    else
      self:dealRespErrCode(ret.err)
    end
  end
  self.network:sendMsg(g.netConst.CS_CC_USER_REGISTER_EMPER, callBackFun)
end
function sendLeaveMap(self, cnFun)
  self.network:sendMsg(g.netConst.CS_CC_USER_LEAVE_EMPER, function(ret, args)
    if ret.err == 0 then
      cnFun()
      if self.isAutoBattle then
        self:setAutoCombat(false)
      end
    else
      self:dealRespErrCode(ret.err)
    end
  end)
end
function sendMarch(self, target, cnFun)
  local uid = self.userData.userSelfInfo.BaseUserInfo.Uid
  local params = { target }
  self.network:sendMsg(g.netConst.CS_CC_MARCH_EMPER, function(ret, args)
    if ret.err == 0 then
      if cnFun then
        cnFun()
      end
    else
      self:dealRespErrCode(ret.err)
    end
  end, params)
end
function sendMarchSpeedUp(self, cbFun)
  self.network:sendMsg(g.netConst.CS_CC_MARCH_SPEEDUP_EMPER, function(ret, args)
    if ret.err == 0 then
      if cbFun then
        cbFun(ret)
        sendNotification(g.superMapEmperConst.CC_PUSH_USER_MARCH_SPEED_UP)
      end
    else
      self:dealRespErrCode(ret.err)
    end
  end)
end
function sendReborn(self, cbFun)
  self.network:sendMsg(g.netConst.CS_CC_REBORN_EMPER, function(ret, args)
    if ret.err == 0 and cbFun then
      cbFun()
    else
      self:dealRespErrCode(ret.err)
    end
  end)
end
function sendChallenge(self, targetUid, targetType, cb)
  self.network:sendMsg(g.netConst.CS_CC_CHALLENGE_EMPER, function(ret, args)
    if ret.err == 0 then
      if cb then
        cb()
      end
      if self.isAutoBattle and targetUid == 0 then
        self:setAutoCombat(true)
      else
        self:setAutoCombat(false)
      end
    else
      if self.isAutoBattle then
        self:setAutoCombat(false)
      end
      self:dealRespErrCode(ret.err)
    end
  end, { targetUid, targetType })
end
function sendRevive(self, cbFun)
  self.network:sendMsg(g.netConst.CS_CC_REVIVE_EMPER, function(ret, args)
    if ret.err == 0 and cbFun then
      cbFun(ret)
    else
      self:dealRespErrCode(ret.err)
    end
  end)
end
function sendGetMarchTime(self, targetBuildId, cbFun)
  self.network:sendMsg(g.netConst.CS_CC_GET_MARCH_TIME_EMPER, function(ret, args)
    if ret.err == 0 and cbFun then
      cbFun(ret.ret)
    else
      self:dealRespErrCode(ret.err)
    end
  end, { targetBuildId })
end
function sendGainBox(self, boxId, cbFun)
  self.network:sendMsg(g.netConst.CS_CROSSGUILDWAR_EMPER_RECVBOXREWARD, function(ret, args)
    if ret.err == 0 and cbFun then
      cbFun(ret.ret)
    else
      self:dealRespErrCode(ret.err)
    end
  end, { boxId })
end
function dealRespErrCode(self, code)
  local tipStr = ""
  if code == g.superMapEmperConst.CC_ERR_CODE.ErrGuildWarSelfInBattle then
    tipStr = lang("translate_3635")
  elseif code == g.superMapEmperConst.CC_ERR_CODE.ErrGuildWarTargetInBattle then
    tipStr = lang("translate_3636")
  elseif code == g.superMapEmperConst.CC_ERR_CODE.ErrGuildWarInProtectTime then
    tipStr = lang("translate_3637")
  elseif code == g.superMapEmperConst.CC_ERR_CODE.ErrGuildWarCanNotFindPath then
    tipStr = lang("translate_3638")
  elseif code == g.superMapEmperConst.CC_ERR_CODE.ErrGuildWarSameGuild then
    tipStr = lang("translate_3639")
  elseif code == g.superMapEmperConst.CC_ERR_CODE.ErrGuildWarCanPVP then
    tipStr = lang("translate_3640")
  elseif code == g.superMapEmperConst.CC_ERR_CODE.ErrGuildWarBuildHPLimit then
    tipStr = lang("translate_3641")
  elseif code == g.superMapEmperConst.CC_ERR_CODE.ErrGuildWarMarchSpeedUpCD then
    tipStr = lang("translate_3642")
  elseif code == g.superMapEmperConst.CC_ERR_CODE.ErrGuildWarMarchMinWalkLimit then
    local time = g.databaseManager.clanContendEmperReader:getRowById(1).minTime_walk
    tipStr = string.format(lang("translate_3643"), time)
  elseif code == g.superMapEmperConst.CC_ERR_CODE.ErrGuildWarTargetInMarch then
    tipStr = lang("translate_3644")
  elseif code == g.superMapEmperConst.CC_ERR_CODE.ErrGuildWarTargetGameOver then
    tipStr = lang("translate_3645")
  elseif code == g.superMapEmperConst.CC_ERR_CODE.ErrGuildWarSelfGameOver then
    tipStr = lang("translate_3646")
  elseif code == g.superMapEmperConst.CC_ERR_CODE.ErrGuildWarTargetChgPos then
    tipStr = lang("translate_3647")
  elseif code == g.superMapEmperConst.CC_ERR_CODE.ErrGuildWarInTransitionTime then
    tipStr = lang("translate_3772")
  elseif code == g.superMapEmperConst.CC_ERR_CODE.ErrGuildWarInCrazyTime then
    tipStr = lang("translate_3773")
  else
    tipStr = lang("activity_actCode_3")
  end
  if code ~= 0 then
    g.alertSuspend:showAlert(tipStr)
  end
end
function getSmallMapScaFactor(self)
  return 15.233
end
function getWorldMapScaFactor(self)
  return 10
end
function getMapBoundSize(self)
  return CCSize(242, 153)
end
function getSelfBuildInfo(self)
  local selfBuildId = self.userData.userSelfInfo.BaseUserWarInfo.BaseMarch.CurrentBuildId
  if self.userData.userSelfInfo.BaseUserWarInfo.State == g.superMapEmperConst.EGuildWarUserState.GWUS_MARCH then
    selfBuildId = self.userData.userSelfInfo.BaseUserWarInfo.BaseMarch.TargetBuildId
  end
  local buildInfo = self.builderData:getItemTableByBuildId(selfBuildId)
  return buildInfo
end
function getMapStartPos(self)
  if self.userData.userSelfInfo.BaseUserWarInfo:isGameOver() then
    local configData = g.databaseManager.clanContendEmperReader:getRowById(1)
    local centerPos = configData.center
    return ccp(centerPos[1], centerPos[2])
  end
  local buildInfo = self:getSelfBuildInfo()
  return buildInfo.coor
end
function getSelfIsFight(self)
  local buildInfo = self:getSelfBuildInfo()
  local self_uid = self.userData.userSelfInfo.BaseUserInfo.Uid
  return buildInfo:checkUserIsFight(self_uid)
end
function getItemsMapObjectsDto(self)
  return self._curMapData:getItemsData():getMapObjectsDto()
end
function getItemsData(self)
  return self._curMapData:getItemsData()
end
function getRobotInfo(self)
  local robotInfo = { name = "npc name", desc = lang("translate_4047") }
  return robotInfo
end
function getAttackerAndDefanceQuene(self, buildInfo)
  local buildId, guildId = buildInfo.BuildId, buildInfo.GuildId
  local attQuene, defQuene = self.userData:getAttackerAndDefanceQuene(buildId, guildId)
  local tableAttQuene, tableDefQuene = {}, {}
  for uid, userOtherInfo in pairs(attQuene) do
    local tb = { buildInfo = buildInfo, user = userOtherInfo }
    table.insert(tableAttQuene, tb)
  end
  local robotNum = buildInfo:getRobotNum()
  for i = 1, robotNum do
    local robotInfo = self:getRobotInfo()
    local tb = { buildInfo = buildInfo, user = robotInfo, isNpc = 1 }
    table.insert(tableAttQuene, tb)
  end
  for uid, userOtherInfo in pairs(defQuene) do
    local tb = { buildInfo = buildInfo, user = userOtherInfo }
    table.insert(tableDefQuene, tb)
  end
  return tableAttQuene, tableDefQuene
end
function getBuildFightQuene(self, buildInfo)
  local fightQuene = buildInfo:getBuildFightQuene()
  local tableFightQuene = {}
  for k, doBattleBeginArmyDto in ipairs(fightQuene) do
    local tb = { buildInfo = buildInfo, doBattleBeginArmyDto = doBattleBeginArmyDto }
    table.insert(tableFightQuene, tb)
  end
  return tableFightQuene
end
function getAttackerAndDefanceQueneForThree(self, buildInfo)
  local buildId, guildId = buildInfo.BuildId, buildInfo.GuildId
  local attQuene, defQuene = self.userData:getAttackerAndDefanceQuene(buildId, guildId)
  local attQuene_three, defQuene_three = {}, {}
  for i = 1, 2 do
    if attQuene and attQuene[i] then
      local tb = { buildInfo = buildInfo, user = attQuene[i] }
      table.insert(attQuene_three, tb)
    end
    local npcInfoList = self._curMapData:getNpcData():getNpcListDataByBuildId(buildId)
    local addNpcNum = (2 - #attQuene_three)
    for i = 1, addNpcNum do
      local robotInfoDto = npcInfoList[i]
      if robotInfoDto then
        local tb = { buildInfo = buildInfo, user = robotInfoDto, isNpc = 1 }
        table.insert(attQuene_three, tb)
      end
    end
    if defQuene and defQuene[i] then
      local tb = { buildInfo = buildInfo, user = defQuene[i] }
      table.insert(defQuene_three, tb)
    end
  end
  return attQuene_three, defQuene_three
end
function getBuildFightQueneForTwo(self, buildInfo)
  local fightQuene = buildInfo:getBuildFightQuene()
  local fightQuene_two = {}
  for i = 1, 2 do
    if fightQuene and fightQuene[i] then
      local tb = { buildInfo = buildInfo, doBattleBeginArmyDto = fightQuene[i] }
      table.insert(fightQuene_two, tb)
    end
  end
  return fightQuene_two
end
function getEnemyAttackInfo(self)
  local data = {}
  data["type"] = g.superMapEmperConst.MAP_ACT_INFO.ENEMYATTACK_TYPE
  local self_GuildId = self.userData.userSelfInfo.BaseUserInfo.GuildId
  local itemsData = self:getItemsData()
  local AllGuildCityId = itemsData:getCityBuildIDsByGuildId(self_GuildId)
  local allGuildIDTab = {}
  for k, id in ipairs(AllGuildCityId) do
    allGuildIDTab[id] = true
  end
  local enemyAttackData = {}
  for k, userInfo in ipairs(self.userData:getAllUserListData()) do
    if userInfo.BaseUserInfo.GuildId ~= self_GuildId and userInfo.BaseUserWarInfo.State == g.superMapEmperConst.EGuildWarUserState.GWUS_MARCH then
      if allGuildIDTab[userInfo.BaseUserWarInfo.BaseMarch.TargetBuildId] then
        local guildInfo = self.guildsData:getGuildInfoById(userInfo.BaseUserInfo.GuildId)
        table.insert(enemyAttackData, { userInfo = userInfo, guildInfo = guildInfo })
      end
    end
  end
  data["listData"] = enemyAttackData
  return data
end
function getWarSituationInfo(self)
  local BaseUserWarInfo = self.userData:getSelfBaseUserWarInfo()
  local State = BaseUserWarInfo.State
  if State == g.superMapEmperConst.EGuildWarUserState.GWUS_WATCH then
    return self:_gwusWatch()
  elseif State == g.superMapEmperConst.EGuildWarUserState.GWUS_MARCH then
    return self:_gwusMarch()
  elseif State == g.superMapEmperConst.EGuildWarUserState.GWUS_DEAD then
    return self:_gwusDead()
  elseif State == g.superMapEmperConst.EGuildWarUserState.GWUS_DEF_ATK then
    return self:_gwusDefAtk()
  else
    return self:_gwusGameOver()
  end
end
function _gwusWatch(self)
  local data = {}
  data["type"] = g.superMapEmperConst.MAP_ACT_INFO.NORMAL_TYPE
  return data
end
function _gwusMarch(self)
  local data = {}
  data["type"] = g.superMapEmperConst.MAP_ACT_INFO.MARCH_TYPE
  return data
end
function _gwusDead(self)
  local data = {}
  data["type"] = g.superMapEmperConst.MAP_ACT_INFO.REVIVING_TYPE
  return data
end
function _gwusDefAtk(self)
  local data = {}
  data["type"] = g.superMapEmperConst.MAP_ACT_INFO.STATIONED_TYPE
  return data
end
function _gwusGameOver(self)
  local data = {}
  data["type"] = g.superMapEmperConst.MAP_ACT_INFO.NORMAL_TYPE
  return data
end
function setAutoBattle(self, bool)
  self.isAutoBattle = bool
end
function setAutoCombat(self, bool)
  self.autoCombat = bool
end
function getAutoCombat(self)
  return self.autoCombat
end
function autoAttackHandler(self)
  local isAttack = self:checkIsAttack(self.autoAttackItemData, self.autoAttackAttQuene)
  if self.isAutoBattle and not isAttack then
    self:setAutoCombat(false)
  end
  if not isAttack then
    return
  end
  self:sendChallenge(0)
end
function setPersonFightInfoData(self, data)
  self.AtkFightInfo = {}
  self.DefFightInfo = {}
  for k, v in ipairs(data) do
    if not self.AtkFightInfo[v.AtkUid] then
      self.AtkFightInfo[v.AtkUid] = {}
    end
    if not self.DefFightInfo[v.DefUid] then
      self.DefFightInfo[v.DefUid] = {}
    end
    table.insert(self.AtkFightInfo[v.AtkUid], v)
    table.insert(self.DefFightInfo[v.DefUid], v)
  end
end
function getPersonFightInfoByUid(self, Uid)
  return self.AtkFightInfo[Uid] or {}, self.DefFightInfo[Uid] or {}
end
function setAutoAttackItemData(self, itemData, attQuene)
  self.autoAttackItemData = itemData
  self.autoAttackAttQuene = attQuene
end
function checkIsAttack(self, itemData, attQuene, isTips)
  local curBuildId = self.userData:getSelfBaseUserWarInfo().BaseMarch.CurrentBuildId
  local targetBuildId = self.userData:getSelfBaseUserWarInfo().BaseMarch.TargetBuildId
  local isFight = self:getSelfIsFight()
  local isAttack = true
  if itemData.BuildHP <= 0 then
    if isTips then
      g.alertSuspend:showAlert(lang("translate_3641"))
    end
    isAttack = false
  else
    if curBuildId == itemData.BuildId then
      local selfGuild = self.userData.userSelfInfo.BaseUserInfo.GuildId
      if selfGuild ~= itemData.GuildId then
        if self.userData.userSelfInfo.BaseUserWarInfo.State ~= g.superMapEmperConst.EGuildWarUserState.GWUS_DEF_ATK then
          isAttack = false
        end
        if isFight then
          if isTips then
            g.alertSuspend:showAlert(lang("translate_3648"))
          end
          isAttack = false
        end
        if not itemData:isOccupied() then
          if not self:isSameGuildForAttackQuene(selfGuild, attQuene) then
            if isTips then
              g.alertSuspend:showAlert(lang("translate_3640"))
            end
            isAttack = false
          end
        else
          local buildid = itemData.BuildId
          local guildId = itemData.GuildId
          local isEmpty = self.userData:isEmptyForDefendQuene(buildid, guildId)
          if not isEmpty then
            if isTips then
              g.alertSuspend:showAlert(lang("translate_3649"))
            end
            isAttack = false
          end
        end
      else
        if isTips then
          g.alertSuspend:showAlert(lang("translate_3650"))
        end
        isAttack = false
      end
    end
  end
  return isAttack
end
function getAutoCombat(self)
  return self.isAutoBattle and self.autoCombat
end
function isSameGuildForAttackQuene(self, guildId, attQuene)
  local guildId = self.userData.userSelfInfo.BaseUserInfo.GuildId
  for i, data in ipairs(attQuene) do
    local userOtherInfo = data.user
    if userOtherInfo then
      if guildId ~= userOtherInfo.BaseUserInfo.GuildId and userOtherInfo.BaseUserWarInfo.State == g.superMapEmperConst.EGuildWarUserState.GWUS_DEF_ATK then
        return false
      end
    end
  end
  return true
end
