-- Shared Auto-Dungeon & Auto-Tower Helper for Mainline & Time Machine
-- Provides in-place FightOperateLogic battle simulation, server-appraisal sync,
-- and named touchable UI toggle buttons compatible with both mouse input and UiDevTools.

local M = {}

function M.isInTM()
    if rawget(_G, "IS_IN_TM") == true then
        return true
    end
    if type(g) == "table" and rawget(g, "isTM") == true then
        return true
    end
    local ok, tmCtx = pcall(require, "core.TMContext")
    if ok and type(tmCtx) == "table" and type(tmCtx.isActive) == "function" then
        local okAct, act = pcall(tmCtx.isActive)
        if okAct and act == true then
            return true
        end
    end
    return false
end

function M.isAnyAutoActive()
    if type(g) ~= "table" then
        return false
    end
    return (g._autoCopyEnabled == true)
        or (g._autoTmCopyEnabled == true)
        or (g._autoDotaEnabled == true)
        or (g._autoTmDotaEnabled == true)
        or (g._autoPillCopyEnabled == true)
        or (g._autoDarkGoldCopyEnabled == true)
        or (g._autoStatueCopyEnabled == true)
end

function M.stopAllAutoModes()
    if type(g) == "table" then
        rawset(g, "_autoCopyEnabled", false)
        rawset(g, "_autoTmCopyEnabled", false)
        rawset(g, "_autoDotaEnabled", false)
        rawset(g, "_autoTmDotaEnabled", false)
        rawset(g, "_autoPillCopyEnabled", false)
        rawset(g, "_autoDarkGoldCopyEnabled", false)
        rawset(g, "_autoStatueCopyEnabled", false)
    end
end

function M.simulateBattleInPlace(fp, serverData, baseData, opType)
    local rep, zipBytes = nil, nil
    local prevServer = rawget(_G, "IS_SERVER")
    local prevClientTest = rawget(_G, "IS_CLIENTTEST")
    local prevSend = rawget(_G, "sendNotification")
    local prevLogic = rawget(_G, "_FIGHTLOGIC")

    local ok = pcall(function()
        _G.__script_args = _G.__script_args or {}
        require("game.battle.fight.FightConfig")
        local FightOperateLogic = require("game.battle.fight.FightOperateLogic")
        local frc = rawget(_G, "FightReportCreater") or require("game.battle.fight.FightReportCreater"):ins()
        _G.FightReportCreater = frc
        local fu = rawget(_G, "FightUtils") or require("game.battle.fight.FightUtils"):ins()
        _G.FightUtils = fu
        _G.FightTargetsSelecter = rawget(_G, "FightTargetsSelecter") or require("game.battle.fight.FightTargetsSelecter"):ins()

        local proxy = fp or (require("game.battle.fight.FightProxy"):ins())
        proxy:clearData()
        proxy:setFightData(serverData)
        proxy:setFightBaseData(baseData or { isJump = true, hideFightEffect = true, isShowBarrageBtn = false })
        if opType ~= nil then
            proxy:setFightOperateType(opType)
        end

        fu:clearData()
        if type(serverData) == "table" and serverData.brid then
            fu:setFightLogKeyById(serverData.brid)
        end
        frc:clearData()
        frc:insertServerData(serverData)
        frc:insertFightBaseData(proxy._fightBaseData)
        frc:insertRageQueue({
            attackRoundNum = 0,
            skillIndex = 0,
            fireRageType = 0,
            isUserJump = true,
        })

        local seedRep = frc:getReport()
        if type(seedRep) == "table" then
            seedRep.isUserJump = true
        end

        _G.IS_SERVER = true
        _G.IS_CLIENTTEST = true
        _G.sendNotification = function() end

        proxy:clearData()
        proxy:decodeFightReport(seedRep, true)
        local savedLog = fu.FightLogInfo
        local logic = FightOperateLogic:new()
        fu.FightLogInfo = savedLog
        _G._FIGHTLOGIC = logic

        collectgarbage("stop")
        logic:start()
        collectgarbage("restart")

        rep = frc:getReport()
        if type(rep) == "table" then
            rep.isUserJump = true
            if type(serverData) == "table" and tonumber(serverData.appraisal) ~= nil then
                rep.appraisal = tonumber(serverData.appraisal)
            end
        end
        logic:stop()
    end)

    collectgarbage("restart")
    _G._FIGHTLOGIC = prevLogic
    _G.IS_SERVER = prevServer or false
    _G.IS_CLIENTTEST = prevClientTest or false
    _G.sendNotification = prevSend

    if type(rep) ~= "table" then
        local srvApp = (type(serverData) == "table" and tonumber(serverData.appraisal)) or 50
        rep = { isUserJump = true, appraisal = srvApp }
        ok = true
    end

    pcall(function()
        zipBytes = GameUtil:zipData(amf3.encode(rep))
    end)

    local isWin = (tonumber(rep.appraisal) == 50)
    if type(serverData) == "table" and tonumber(serverData.appraisal) ~= nil then
        isWin = (tonumber(serverData.appraisal) == 50)
    end
    return ok and zipBytes ~= nil, rep, zipBytes, isWin
end

function M.createToggleButton(parent, opts)
    opts = opts or {}
    local w = tonumber(opts.width) or 148
    local h = tonumber(opts.height) or 34
    local x = tonumber(opts.x) or 368
    local y = tonumber(opts.y) or 598
    local z = tonumber(opts.zOrder) or 120
    local btnName = tostring(opts.name or "Button_autoCopy")
    local labelOn = tostring(opts.labelOn or "Auto PB: BẬT")
    local labelOff = tostring(opts.labelOff or "Auto PB: TẮT")
    local getState = opts.getState or function() return false end
    local onToggle = opts.onToggle or function() end

    local existing = parent and parent.getChildByName and parent:getChildByName(btnName) or nil
    if existing and not (tolua and tolua.isnull and tolua.isnull(existing)) then
        existing:removeFromParentAndCleanup(true)
    end

    local btn = Layout:create()
    if btn.setName then
        btn:setName(btnName)
    end
    btn:setSize(CCSize(w, h))
    btn:setAnchorPoint(ccp(0.5, 0.5))
    btn:setBackGroundColorType(LAYOUT_COLOR_SOLID or 1)
    btn:setBackGroundColorOpacity(225)
    btn:setTouchEnabled(true)
    btn:setPosition(ccp(x, y))
    btn:setZOrder(z)

    local lbl = Label:create()
    if lbl.setName then
        lbl:setName(btnName .. "_Label")
    end
    lbl:setFontName((g and g.fontConst and g.fontConst.DEFAULT_FONT) or "Arial")
    lbl:setFontSize(tonumber(opts.fontSize) or 16)
    lbl:setPosition(ccp(w * 0.5, h * 0.5))
    lbl:setAnchorPoint(ccp(0.5, 0.5))
    if g and g.util and g.util.addLabelStroke then
        pcall(g.util.addLabelStroke, lbl, ccc3(0, 0, 0))
    end
    btn:addChild(lbl)

    local function refresh()
        if not btn or (tolua and tolua.isnull and tolua.isnull(btn)) then
            return
        end
        local active = (getState() == true)
        if active then
            btn:setBackGroundColor(ccc3(28, 145, 58))
            lbl:setText(labelOn)
            lbl:setColor(ccc3(255, 255, 255))
        else
            btn:setBackGroundColor(ccc3(115, 68, 24))
            lbl:setText(labelOff)
            lbl:setColor(ccc3(255, 232, 185))
        end
    end

    btn:addTouchEventListener(function(_, eventType)
        if eventType == TOUCH_EVENT_ENDED then
            if AudioEngine and g and g.soundConst and g.soundConst.SOUND_UI_NORMAL_CLICK then
                pcall(AudioEngine.playEffectByID, g.soundConst.SOUND_UI_NORMAL_CLICK)
            end
            local nextState = not (getState() == true)
            onToggle(nextState)
            refresh()
        end
    end)

    if parent then
        parent:addChild(btn, z)
    end
    refresh()
    return btn, lbl, refresh
end

return M
