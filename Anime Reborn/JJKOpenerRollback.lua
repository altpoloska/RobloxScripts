--!nocheck
--!optimize 2
--==============================================================================
-- Anime Reborn — JJK Shiny Yuta Auto-Hunter + Auto-Rollback (v3.0 Unified)
-- Category : Reroll & Save-Lock Automation (Fast-Boot Autoexec Loop Edition)
-- Target   : PlaceId 17046374415 (Lobby v7525)
-- Config   : workspace/ar_jjk_hunter_<UserId>.json
-- Cleanup  : getgenv()._JJK_ROLLBACK_CLEANUP()
-- Hotkeys  : [INS] HUD | [F6] Lock | [F7] Commit | [F8] Rollback | [END] Exit
--==============================================================================

local type, typeof, tonumber, tostring, pairs, ipairs, pcall =
    type, typeof, tonumber, tostring, pairs, ipairs, pcall
local math_min, math_max, math_floor, math_clamp, math_random =
    math.min, math.max, math.floor, math.clamp, math.random
local string_format, string_find, string_sub, string_gsub =
    string.format, string.find, string.sub, string.gsub
local table_insert, table_remove, table_clear, table_concat, table_sort =
    table.insert, table.remove, table.clear, table.concat, table.sort
local task_wait, task_spawn, task_defer, task_delay, os_clock, os_date =
    task.wait, task.spawn, task.defer, task.delay, os.clock, os.date
local Instance_new, Color3_fromRGB, UDim2_new, UDim2_fromOffset, UDim2_fromScale, UDim_new, Vector2_new, Vector2_zero =
    Instance.new, Color3.fromRGB, UDim2.new, UDim2.fromOffset, UDim2.fromScale, UDim.new, Vector2.new, Vector2.zero
local utf8_len = utf8.len

local env = (type(getgenv) == "function" and getgenv()) or _G
local _cloneref = (type(cloneref) == "function" and cloneref)
    or (type(env.cloneref) == "function" and env.cloneref)
    or function(x) return x end
local _gethui    = gethui or env.gethui
local _isfile    = isfile or env.isfile
local _readfile  = readfile or env.readfile
local _writefile = writefile or env.writefile
local _request   = request or http_request or env.request or env.http_request
    or (type(syn) == "table" and syn.request)
local _qot       = queue_on_teleport or queueteleport or env.queue_on_teleport or env.queueteleport
    or (type(syn) == "table" and syn.queue_on_teleport)
local _setid     = setthreadidentity or setidentity or env.setthreadidentity or env.setidentity
local _destroy   = game.Destroy

local function svc(name)
    local ok, s = pcall(game.GetService, game, name)
    return (ok and s and _cloneref(s)) or game:GetService(name)
end

local function elevate()
    if type(_setid) == "function" then
        pcall(_setid, 8)
    end
end

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players           = svc("Players")
local ReplicatedStorage = svc("ReplicatedStorage")
local Workspace         = svc("Workspace")
local TeleportService   = svc("TeleportService")
local UserInputService  = svc("UserInputService")
local HttpService       = svc("HttpService")
local TweenService      = svc("TweenService")
local CoreGui           = svc("CoreGui")
local VirtualUser       = svc("VirtualUser")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    task_wait(0.05)
    LocalPlayer = Players.LocalPlayer
end

if env._JJK_HUNTER_PLAYER_REF == LocalPlayer
    and env._JJK_HUNTER_BOOT_TS
    and (os_clock() - env._JJK_HUNTER_BOOT_TS) < 1.5 then
    return
end
env._JJK_HUNTER_PLAYER_REF = LocalPlayer
env._JJK_HUNTER_BOOT_TS    = os_clock()

local CFG = {
    kMenuKey            = Enum.KeyCode.Insert,
    kArmToggleKey       = Enum.KeyCode.F6,
    kCommitRejoinKey    = Enum.KeyCode.F7,
    kRollbackExitKey    = Enum.KeyCode.F8,
    kUnloadKey          = Enum.KeyCode.End,
    kLobbyPlaceId       = 17046374415,
    kPoisonByte         = "\255\192\128",
    kPoisonKey          = "rb\255\192\128",
    kAltPoisonKey       = "\xF4\x90\x80\x80",
    kValidKeyCode       = "G",
    kUseAutoPlayLock    = false, -- Keybinds UTF-8 lock alone triggers DataStore Error 104 in <0.15s
    kVerifyTimeout      = 3.0,
    kSnapshotPollSec    = 0.45,
    kRollbackCountdownS = 3,
    kAutoResumeDelayS   = 2,
    kTickMs             = 250,
    kLegacyConfigFile   = "ar_jjk_rollback_cfg.json",
    kUserConfigFile     = "ar_jjk_hunter_" .. tostring(LocalPlayer.UserId) .. ".json",
    kRunnerFiles        = {
        "jjk_opener_rollback.lua",
        "JJKOpenerRollback.lua",
        "ar_jjk_hunter_run.luau",
    },
    kGithubRawUrl       = "https://raw.githubusercontent.com/altpoloska/RobloxScripts/main/Anime%20Reborn/JJKOpenerRollback.lua",
}

--==============================================================================
-- 1. FAST-BOOT IDENTITY-2 PROFILE ACCESS & ZERO-POLL ISOLATION
--==============================================================================
local function isolatedCall(fn, a1, a2)
    local caller = coroutine.running()
    local finished = false
    local okRes, valRes = false, nil
    task_spawn(function()
        if type(_setid) == "function" then pcall(_setid, 2) end
        local ok, res = pcall(fn, a1, a2)
        if not finished then
            finished = true
            okRes, valRes = ok, res
            if coroutine.status(caller) == "suspended" then
                task_spawn(caller)
            end
        end
    end)
    if not finished then
        task_delay(12, function()
            if not finished then
                finished = true
                if coroutine.status(caller) == "suspended" then
                    task_spawn(caller)
                end
            end
        end)
        coroutine.yield()
    end
    return okRes, valRes
end

local function safeRequireId2(mod)
    if not mod then return nil end
    local ok, res = isolatedCall(require, mod)
    return ok and res or nil
end

local function isPreloaderProfileReady()
    return LocalPlayer:GetAttribute("Startup_ClientProfileReadySeconds") ~= nil
        or ReplicatedStorage:FindFirstChild("__PROFILE_SNAPSHOT_V2") ~= nil
end

local cachedProfileClass = nil
local cachedClientSettings = nil

local function getLocalProfile()
    if cachedProfileClass and type(cachedProfileClass.Profile) == "table" and type(cachedProfileClass.Profile.Data) == "table" then
        return cachedProfileClass
    end
    -- CRITICAL: Never require DataAccessAPIClient before Preloader finishes installSnapshot (prevents 72% hang!)
    if not isPreloaderProfileReady() then
        return nil
    end
    local libs = ReplicatedStorage:FindFirstChild("Libs")
    local apiMod = libs and libs:FindFirstChild("DataAccessAPIClient")
    if not apiMod then return nil end
    local ok, prof = isolatedCall(function()
        local dc = require(apiMod)
        local api = dc and dc:GetAPI()
        return api and api:GetLocalProfileClass() or nil
    end)
    if ok and prof and type(prof.GetField) == "function" then
        cachedProfileClass = prof
        return prof
    end
    return nil
end

local function getProfileData()
    local prof = getLocalProfile()
    if not prof then return nil end
    if type(prof.Profile) == "table" and type(prof.Profile.Data) == "table" then
        return prof.Profile.Data
    end
    return nil
end

local function getClientSettingsRef()
    if cachedClientSettings then return cachedClientSettings end
    if not isPreloaderProfileReady() then return nil end
    local libs = ReplicatedStorage:FindFirstChild("Libs")
    local cs = safeRequireId2(libs and libs:FindFirstChild("ClientSettings"))
    if type(cs) == "table" then
        cachedClientSettings = cs
    end
    return cachedClientSettings
end

local function deepClone(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, val in pairs(v) do
        out[deepClone(k)] = deepClone(val)
    end
    return out
end

-- O(1) Fast Poison Detector for 4Hz HUD & Mid-Batch Checks
local function hasAnyInvalidUtf8(val)
    local tv = type(val)
    if tv == "string" then
        return utf8_len(val) == nil
    elseif tv == "table" then
        for k, v in pairs(val) do
            if type(k) == "string" and utf8_len(k) == nil then return true end
            if hasAnyInvalidUtf8(v) then return true end
        end
    end
    return false
end

local function hasProfilePoisonFast(rootTbl)
    if type(rootTbl) ~= "table" then return false end
    local st = rootTbl.Settings
    if type(st) ~= "table" then return false end
    local kb = st.Keybinds
    if type(kb) == "table" then
        if kb[CFG.kPoisonKey] ~= nil or kb[CFG.kAltPoisonKey] ~= nil then
            return true
        end
        for k, v in pairs(kb) do
            if (type(k) == "string" and utf8_len(k) == nil)
                or (type(v) == "string" and utf8_len(v) == nil) then
                return true
            end
        end
    end
    local ap = st.AutoPlay
    local p1 = type(ap) == "table" and type(ap.presets) == "table" and ap.presets[1]
    if type(p1) == "table" and type(p1.name) == "string" and utf8_len(p1.name) == nil then
        return true
    end
    return false
end

-- Exhaustive diagnostic poison scanner (used strictly on disarm/commit)
local function scanProfilePoison(rootTbl)
    local hits = {}
    local function walk(val, path)
        local tv = typeof(val)
        if tv == "string" then
            if utf8_len(val) == nil then
                table_insert(hits, path)
            end
        elseif tv == "table" then
            for k, v in pairs(val) do
                if type(k) == "string" and utf8_len(k) == nil then
                    table_insert(hits, path .. "[key]")
                end
                walk(v, path .. "/" .. tostring(k))
            end
        end
    end
    if type(rootTbl) == "table" then
        walk(rootTbl, "Data")
    end
    return hits
end

local wasPoisonedBeforeReload = isPreloaderProfileReady() and hasProfilePoisonFast(getProfileData())

if type(env._JJK_ROLLBACK_CLEANUP) == "function" then
    pcall(env._JJK_ROLLBACK_CLEANUP, true)
end
if type(env._JJK_OPENER_CLEANUP) == "function" then
    pcall(env._JJK_OPENER_CLEANUP)
end
if type(env._AR_ROLLBACK_CLEANUP) == "function" then
    pcall(env._AR_ROLLBACK_CLEANUP)
end

--==============================================================================
-- 2. UNIT DATA, RUNTIME STATE & PER-USER JSON CONFIG
--==============================================================================
local JJK_UNIT_RARITIES = {
    ["Takuma"]      = "Rare",
    ["Inumaki"]     = "Epic",
    ["Maki"]        = "Legendary",
    ["Megumi"]      = "Mythical",
    ["Nobara"]      = "Mythical",
    ["Itadori"]     = "Mythical",
    ["Todo"]        = "Mythical",
    ["Gojo [Base]"] = "Mythical",
    ["Geto"]        = "Secret",
    ["Yuta"]        = "Exclusive",
}

local STATUS_TONE = {
    neutral = Color3_fromRGB(148, 163, 184),
    active  = Color3_fromRGB(56, 189, 248),
    warn    = Color3_fromRGB(251, 191, 36),
    ok      = Color3_fromRGB(74, 222, 128),
    err     = Color3_fromRGB(248, 113, 113),
}

local state = {
    alive               = true,
    running             = false,
    openerBusy          = false,
    rbBusy              = false,
    abortForRollback    = false,

    -- Persistent settings (saved to ar_jjk_hunter_<UserId>.json)
    targets = {
        shinyYuta   = true,
        shinyGeto   = false,
        shinyMythic = false,
        normalYuta  = false,
        normalGeto  = false,
    },
    mode                = "All", -- "All" | "Coins" | "Capsules"
    autoShinyPotion     = true,
    autoMegaLuck        = true,
    loopActive          = false,
    attemptCount        = 0,
    totalHuntPulls      = 0,
    baselineTargetCount = nil,
    lastWinText         = "",
    webhook             = tostring(env.webhook or env.Webhook or ""),
    ping                = tostring(env.ping or ""),
    winPos              = nil,

    -- Current session counters
    coinPulls           = 0,
    capPulls            = 0,
    lockedPulls         = 0,
    startedAt           = 0,
    replySeq            = 0,
    brewSeq             = math_random(10000, 99999),
    dropLog             = {},

    cleanKeybinds       = nil,
    cleanPreset1Name    = nil,
    lastAutoPlayTime    = 0,

    statusText          = "Ready",
    statusColor         = STATUS_TONE.neutral,
    waitThread          = nil,
}

local conns = {}
local function trackConn(c)
    if c then table_insert(conns, c) end
    return c
end

local function wakeSummonWaiter()
    local th = state.waitThread
    if th then
        state.waitThread = nil
        if coroutine.status(th) == "suspended" then
            task_spawn(th)
        end
    end
end

local function waitSummonTick(maxSec)
    local cur = coroutine.running()
    state.waitThread = cur
    task_delay(maxSec or 0.05, function()
        if state.waitThread == cur then
            state.waitThread = nil
            if coroutine.status(cur) == "suspended" then
                task_spawn(cur)
            end
        end
    end)
    coroutine.yield()
end

-- Anti-AFK
trackConn(LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2_zero)
    end)
end))

local refreshGui

local function setStatus(msg, col)
    state.statusText = msg
    state.statusColor = col or STATUS_TONE.neutral
    if refreshGui then pcall(refreshGui) end
end

local function pushDropLog(msg)
    table_insert(state.dropLog, 1, os_date("%H:%M:%S  ") .. msg)
    while #state.dropLog > 3 do
        table_remove(state.dropLog)
    end
end

local function fmtNum(n)
    n = math_floor(tonumber(n) or 0)
    if n >= 1000000 then
        return string_format("%.2fM", n / 1000000)
    elseif n >= 10000 then
        return string_format("%.1fK", n / 1000)
    end
    local s = tostring(n)
    local k
    while true do
        s, k = string_gsub(s, "^(-?%d+)(%d%d%d)", "%1,%2")
        if k == 0 then break end
    end
    return s
end

local function fmtTimer(sec)
    sec = math_max(0, math_floor(sec))
    return string_format("%d:%02d", math_floor(sec / 60), sec % 60)
end

local function hasAnyTargetSelected()
    local t = state.targets
    return t.shinyYuta or t.shinyGeto or t.shinyMythic or t.normalYuta or t.normalGeto
end

local function isTargetUnit(uName, isShiny)
    local t = state.targets
    if uName == "Yuta" and isShiny and t.shinyYuta then return true, "Shiny Yuta" end
    if uName == "Geto" and isShiny and t.shinyGeto then return true, "Shiny Geto" end
    if isShiny and JJK_UNIT_RARITIES[uName] == "Mythical" and t.shinyMythic then
        return true, "Shiny " .. uName
    end
    if uName == "Yuta" and (not isShiny) and t.normalYuta then return true, "Yuta" end
    if uName == "Geto" and (not isShiny) and t.normalGeto then return true, "Geto" end
    return false, nil
end

local function countMatchingTargetsInUnits(unitsTbl)
    if type(unitsTbl) ~= "table" then return 0 end
    local cnt = 0
    for _, u in pairs(unitsTbl) do
        if type(u) == "table" then
            if isTargetUnit(tostring(u.UnitName or "?"), u.Shiny == true) then
                cnt = cnt + 1
            end
        end
    end
    return cnt
end

local function saveConfig()
    elevate()
    if type(_writefile) ~= "function" then return end
    local payload = {
        targets             = state.targets,
        mode                = state.mode,
        autoShinyPotion     = state.autoShinyPotion,
        autoMegaLuck        = state.autoMegaLuck,
        loopActive          = state.loopActive,
        attemptCount        = state.attemptCount,
        totalHuntPulls      = state.totalHuntPulls,
        baselineTargetCount = state.baselineTargetCount,
        lastWinText         = state.lastWinText,
        webhook             = state.webhook,
        ping                = state.ping,
        winPos              = state.winPos,
    }
    pcall(function()
        _writefile(CFG.kUserConfigFile, HttpService:JSONEncode(payload))
    end)
end

local function loadConfig()
    elevate()
    if type(_isfile) ~= "function" or type(_readfile) ~= "function" then return end
    local path = nil
    local okU, exU = pcall(_isfile, CFG.kUserConfigFile)
    if okU and exU then
        path = CFG.kUserConfigFile
    else
        local okL, exL = pcall(_isfile, CFG.kLegacyConfigFile)
        if okL and exL then path = CFG.kLegacyConfigFile end
    end
    if not path then
        if state.webhook ~= "" or state.ping ~= "" then saveConfig() end
        return
    end
    local okR, raw = pcall(_readfile, path)
    if not (okR and type(raw) == "string" and raw ~= "") then return end
    local okD, tbl = pcall(HttpService.JSONDecode, HttpService, raw)
    if not (okD and type(tbl) == "table") then return end

    if type(tbl.targets) == "table" then
        for k in pairs(state.targets) do
            if type(tbl.targets[k]) == "boolean" then
                state.targets[k] = tbl.targets[k]
            end
        end
    end
    if tbl.mode == "All" or tbl.mode == "Coins" or tbl.mode == "Capsules" then
        state.mode = tbl.mode
    end
    if type(tbl.autoShinyPotion) == "boolean" then
        state.autoShinyPotion = tbl.autoShinyPotion
    end
    if type(tbl.autoMegaLuck) == "boolean" then
        state.autoMegaLuck = tbl.autoMegaLuck
    end
    if type(tbl.loopActive) == "boolean" then
        state.loopActive = tbl.loopActive
    end
    if type(tbl.attemptCount) == "number" then
        state.attemptCount = math_max(0, math_floor(tbl.attemptCount))
    end
    if type(tbl.totalHuntPulls) == "number" then
        state.totalHuntPulls = math_max(0, math_floor(tbl.totalHuntPulls))
    end
    if type(tbl.baselineTargetCount) == "number" then
        state.baselineTargetCount = tbl.baselineTargetCount
    end
    if type(tbl.lastWinText) == "string" then
        state.lastWinText = tbl.lastWinText
    end
    if type(tbl.winPos) == "table" and #tbl.winPos == 4 then
        state.winPos = tbl.winPos
    end
    if state.webhook == "" and type(tbl.webhook) == "string" then
        state.webhook = tbl.webhook
    end
    if state.ping == "" and type(tbl.ping) == "string" then
        state.ping = tbl.ping
    end

    saveConfig()
end

loadConfig()

if state.lastWinText ~= "" and not state.loopActive then
    state.statusText = state.lastWinText
    state.statusColor = STATUS_TONE.ok
end

--==============================================================================
-- 3. ROLLBACK ENGINE (SERVER SAVE LOCK, QUEUE_ON_TELEPORT & COMMIT)
--==============================================================================
local function snapshotBaselineIfClean()
    local data = getProfileData()
    if type(data) ~= "table" or type(data.Settings) ~= "table" then return end

    if state.cleanKeybinds == nil then
        local kb = data.Settings.Keybinds or {}
        local scrubbed = {}
        for k, v in pairs(kb) do
            if (type(k) ~= "string" or utf8_len(k) ~= nil) and (type(v) ~= "string" or utf8_len(v) ~= nil) then
                scrubbed[k] = v
            end
        end
        state.cleanKeybinds = scrubbed
    end

    if state.cleanPreset1Name == nil then
        local ap = data.Settings.AutoPlay
        local p1 = ap and type(ap.presets) == "table" and ap.presets[1]
        if type(p1) == "table" and type(p1.name) == "string" then
            if utf8_len(p1.name) ~= nil then
                state.cleanPreset1Name = p1.name
            else
                local clean = string_gsub(p1.name, "[\128-\255]+", "")
                state.cleanPreset1Name = (clean ~= "" and clean) or "Preset 1"
            end
        end
    end
end

local function fireSettingsUpdate(poisonOverride, extraOverrides)
    snapshotBaselineIfClean()
    local events = ReplicatedStorage:FindFirstChild("Events")
    local settingsEv = events and events:FindFirstChild("SettingsEvent")
    if not (settingsEv and settingsEv.ClassName == "RemoteEvent") then return false end

    local data = getProfileData()
    local csRef = getClientSettingsRef()
    local currentlyPoisoned = hasProfilePoisonFast(data)
    local wantPoison = (poisonOverride ~= nil) and poisonOverride or currentlyPoisoned

    local base = {}
    if type(data) == "table" and type(data.Settings) == "table" then
        for k, v in pairs(data.Settings) do base[k] = deepClone(v) end
    end
    if csRef then
        for k, v in pairs(csRef) do
            if type(v) ~= "function" and base[k] == nil then
                base[k] = deepClone(v)
            end
        end
    end

    if type(extraOverrides) == "table" then
        for k, v in pairs(extraOverrides) do
            base[k] = v
            if csRef then csRef[k] = v end
        end
    end

    local kb = deepClone(state.cleanKeybinds or {})
    for k in pairs(kb) do
        if type(k) == "string" and utf8_len(k) == nil then kb[k] = nil end
    end
    if wantPoison then
        kb[CFG.kPoisonKey] = CFG.kValidKeyCode
    end
    base.Keybinds = kb
    if csRef then
        csRef.Keybinds = deepClone(kb)
    end

    env._AR_ROLLBACK_LOCK_ACTIVE = wantPoison or nil
    return pcall(settingsEv.FireServer, settingsEv, base)
end

local function scrubLegacyAutoPlayPoison()
    local data = getProfileData()
    local ap = data and data.Settings and data.Settings.AutoPlay
    if #scanProfilePoison(ap) == 0 then return true end
    local events = ReplicatedStorage:FindFirstChild("Events")
    local apRemote = events and events:FindFirstChild("AutoPlayPersistence")
    if not (apRemote and apRemote.ClassName == "RemoteFunction") then return true end

    local okGet, cur = pcall(apRemote.InvokeServer, apRemote, "get")
    if okGet and type(cur) == "table" and cur.ok
        and type(cur.account) == "table"
        and type(cur.account.presets) == "table"
        and type(cur.account.presets[1]) == "table" then
        cur.account.presets[1].name = state.cleanPreset1Name or "Preset 1"
        pcall(apRemote.InvokeServer, apRemote, "save", {
            version = 2,
            account = cur.account,
            map     = cur.data,
        })
    end
    return true
end

local function waitForPoisonState(expectPoisoned, timeoutSec)
    local deadline = os_clock() + (timeoutSec or CFG.kVerifyTimeout)
    while os_clock() < deadline do
        local d = getProfileData()
        if expectPoisoned then
            if hasProfilePoisonFast(d) then
                env._AR_ROLLBACK_LOCK_ACTIVE = true
                return true
            end
        else
            if not hasProfilePoisonFast(d) and not hasAnyInvalidUtf8(d) then
                env._AR_ROLLBACK_LOCK_ACTIVE = nil
                return true
            end
        end
        task_wait(0.04)
    end
    local hits = scanProfilePoison(getProfileData())
    local ok = expectPoisoned and (#hits > 0) or (#hits == 0)
    env._AR_ROLLBACK_LOCK_ACTIVE = (#hits > 0) or nil
    return ok, hits
end

local function armRollback()
    while state.rbBusy and state.alive do task_wait(0.05) end
    if hasProfilePoisonFast(getProfileData()) then
        env._AR_ROLLBACK_LOCK_ACTIVE = true
        return true
    end
    state.rbBusy = true
    snapshotBaselineIfClean()

    local ok = false
    for attempt = 1, 3 do
        fireSettingsUpdate(true, nil)
        ok = waitForPoisonState(true, 2.2)
        if ok then break end
        if attempt < 3 then task_wait(0.5) end
    end

    state.rbBusy = false
    if refreshGui then pcall(refreshGui) end
    return ok
end

local function disarmAndCommit()
    while state.rbBusy and state.alive do task_wait(0.05) end
    state.rbBusy = true

    for attempt = 1, 4 do
        fireSettingsUpdate(false, nil)
        scrubLegacyAutoPlayPoison()
        local ok = waitForPoisonState(false, CFG.kVerifyTimeout)
        if ok then
            state.lockedPulls = 0
            state.rbBusy = false
            if refreshGui then pcall(refreshGui) end
            return true
        end
        if attempt < 4 then task_wait(0.6) end
    end

    state.rbBusy = false
    if refreshGui then pcall(refreshGui) end
    return (#scanProfilePoison(getProfileData()) == 0)
end

if wasPoisonedBeforeReload then
    task_spawn(armRollback)
end

local function queueSelfOnTeleport()
    elevate()
    if type(_qot) ~= "function" then return end
    local foundFile = nil
    if type(_isfile) == "function" then
        for i = 1, #CFG.kRunnerFiles do
            local fname = CFG.kRunnerFiles[i]
            local okF, ex = pcall(_isfile, fname)
            if okF and ex then
                foundFile = fname
                break
            end
        end
    end
    if foundFile then
        local snippet = string_format(
            'local env=(getgenv and getgenv()) or _G; local f=isfile or env.isfile; local r=readfile or env.readfile; if type(f)=="function" and f(%q) then loadstring(r(%q))() end',
            foundFile, foundFile
        )
        pcall(_qot, snippet)
    else
        local rawUrl = (type(env.JJK_HUNTER_URL) == "string" and string_find(env.JJK_HUNTER_URL, "http", 1, true) == 1)
            and env.JJK_HUNTER_URL
            or CFG.kGithubRawUrl
        pcall(_qot, string_format('loadstring(game:HttpGet(%q))()', rawUrl))
    end
end

local teleportingOut = false
local function reliableTeleportToLobby(preferSameInstance)
    if teleportingOut then return end
    teleportingOut = true
    queueSelfOnTeleport()

    trackConn(TeleportService.TeleportInitFailed:Connect(function(plr)
        if plr ~= LocalPlayer or not state.alive then return end
        task_delay(1.2, function()
            if state.alive then
                queueSelfOnTeleport()
                pcall(TeleportService.Teleport, TeleportService, CFG.kLobbyPlaceId, LocalPlayer)
            end
        end)
    end))

    task_spawn(function()
        local firstTry = true
        while state.alive do
            queueSelfOnTeleport()
            pcall(function()
                if firstTry and preferSameInstance and game.PlaceId == CFG.kLobbyPlaceId and game.JobId ~= "" then
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
                else
                    TeleportService:Teleport(CFG.kLobbyPlaceId, LocalPlayer)
                end
            end)
            firstTry = false
            task_wait(8)
        end
    end)
end

local function executeRollbackLeave()
    if state.running then
        state.abortForRollback = true
        state.running = false
        wakeSummonWaiter()
    end
    setStatus("Arming save-lock & rolling back to lobby...", STATUS_TONE.warn)
    if not hasProfilePoisonFast(getProfileData()) then
        local ok = armRollback()
        if not ok then
            setStatus("Error: server did not confirm save-lock, leave aborted", STATUS_TONE.err)
            return
        end
    end
    saveConfig()
    task_wait(0.12)
    reliableTeleportToLobby(true)
end

local function executeSaveAndRejoin()
    state.loopActive = false
    saveConfig()
    if state.running then
        state.running = false
        wakeSummonWaiter()
        setStatus("Stopping active rolls before commit...", STATUS_TONE.active)
        local tEnd = os_clock() + 4.0
        while state.openerBusy and os_clock() < tEnd do
            task_wait(0.05)
        end
    end
    setStatus("Clearing save-lock on server...", STATUS_TONE.active)
    local ok = disarmAndCommit()
    if not ok then
        setStatus("Error: save-lock still active, press F7 again", STATUS_TONE.err)
        return
    end
    task_wait(0.6)
    if #scanProfilePoison(getProfileData()) > 0 then
        setStatus("Save-lock persisted, retrying cleanup...", STATUS_TONE.warn)
        if not disarmAndCommit() then return end
    end
    setStatus("Committed · rejoining lobby...", STATUS_TONE.ok)
    task_wait(0.2)
    reliableTeleportToLobby(true)
end

--==============================================================================
-- 4. CURRENCY, POTIONS (SHINY + MEGALUCK), WEBHOOK, POPUP SUPPRESSOR, TUTORIAL
--==============================================================================
local function getJjkBalance(prof)
    local d = (prof and prof.Profile and prof.Profile.Data) or getProfileData()
    if not d then return 0, 0, nil, 0, 100, 0 end

    local cur = d.Currencies
    local coins = (type(cur) == "table" and tonumber(cur["Cursed Coin"])) or 0

    local capsules, capUUID, capStack = 0, nil, 0
    local unitCount, maxStorage = 0, 100
    local inv = d.Inventory
    if type(inv) == "table" then
        if type(inv.Items) == "table" then
            for uuid, it in pairs(inv.Items) do
                if type(it) == "table" and (it.Name == "JJK Capsule" or uuid == "JJK Capsule") then
                    local cnt = tonumber(it.Count) or 0
                    if cnt > 0 then
                        capsules = capsules + cnt
                        if not capUUID or cnt > capStack then
                            capUUID = uuid
                            capStack = cnt
                        end
                    end
                end
            end
        end
        if type(inv.Units) == "table" then
            for _ in pairs(inv.Units) do unitCount = unitCount + 1 end
        end
        maxStorage = tonumber(inv.MaxUnitStorage) or 100
    end
    return coins, capsules, capUUID, unitCount, maxStorage, capStack
end

local function getJjkPity(prof)
    local d = (prof and prof.Profile and prof.Profile.Data) or getProfileData()
    local sd = d and d.SummoningData
    if type(sd) == "table" then
        return tonumber(sd.JJKYutaPity) or 0, tonumber(sd.JJKGetoPity) or 0
    end
    return 0, 0
end

local function getActiveBoosts(prof)
    local d = (prof and prof.Profile and prof.Profile.Data) or getProfileData()
    local effs = d and d.Effects
    if type(effs) ~= "table" then return 0, 0 end
    local okNow, now = pcall(Workspace.GetServerTimeNow, Workspace)
    if not (okNow and type(now) == "number") then return 0, 0 end
    local megaLeft, shinyLeft = 0, 0
    for k, v in pairs(effs) do
        if type(k) == "string" and type(v) == "table" then
            local rem = (v.Paused == true)
                and (tonumber(v.Remaining or v.Duration) or 0)
                or ((tonumber(v.StartTime) or 0) + (tonumber(v.Duration) or 0) - now)
            if rem > 0 then
                if string_sub(k, 1, 8) == "MegaLuck" and rem > megaLeft then
                    megaLeft = rem
                elseif string_sub(k, 1, 10) == "ShinyBoost" and rem > shinyLeft then
                    shinyLeft = rem
                end
            end
        end
    end
    return megaLeft, shinyLeft
end

local SHINY_BREW_RECIPE = {
    Redstone     = 9,
    ShenronScale = 21,
    IslandCloud  = 21,
    SkyShell     = 12,
}

local MYTHIC_BREW_RECIPE = {
    Redstone     = 50,
    HollowShard  = 50,
    EmberAsh     = 35,
    SmallCapsule = 20,
}

local function findBagPotion(acceptedNames, recipeTbl)
    local d = getProfileData()
    local items = d and d.Inventory and d.Inventory.Items
    if type(items) ~= "table" then return 0, nil, false end
    local count, itemKey = 0, nil
    local ingCounts = {}
    for k, it in pairs(items) do
        if type(it) == "table" then
            local nm = tostring(it.Name or k)
            local cnt = tonumber(it.Count) or 0
            if cnt > 0 then
                if acceptedNames[nm] or acceptedNames[k] then
                    count = count + cnt
                    if not itemKey then itemKey = k end
                end
                if recipeTbl and recipeTbl[nm] then
                    ingCounts[nm] = (ingCounts[nm] or 0) + cnt
                end
            end
        end
    end
    local canBrew = (recipeTbl ~= nil)
    if canBrew then
        for reqName, reqAmt in pairs(recipeTbl) do
            if (ingCounts[reqName] or 0) < reqAmt then
                canBrew = false
                break
            end
        end
    end
    return count, itemKey, canBrew
end

local SHINY_POT_NAMES = { ShinyPotion = true, ["Shiny Potion"] = true }
local MEGA_POT_NAMES  = {
    StoredUltraLuckyBundle = true,
    StoredMegaLuckyPotion  = true,
    MythicPotion           = true,
    ["Mythic Potion"]      = true,
}

local function getShinyPotionInfo()
    local d = getProfileData()
    local count, key, hasIng = findBagPotion(SHINY_POT_NAMES, SHINY_BREW_RECIPE)
    local lvl = tonumber(d and d.Level) or 0
    return count, key, (hasIng and lvl >= 10)
end

local function ensureSaveLockedPotions(prof, events)
    if not hasProfilePoisonFast(getProfileData()) then return false end
    local useItemRemote = events and events:FindFirstChild("UseItem")
    local uiComm = events and events:FindFirstChild("UiCommunication")
    if not (useItemRemote and useItemRemote.ClassName == "RemoteEvent") then return false end

    local megaLeft, shinyLeft = getActiveBoosts(prof)
    local d = getProfileData()

    -- 1) Auto MegaLuck Potion (2x Yuta & Geto banner rate under save-lock!)
    if state.autoMegaLuck and state.autoShinyPotion and megaLeft <= 20 then
        local mCount, mKey, canBrewM = findBagPotion(MEGA_POT_NAMES, MYTHIC_BREW_RECIPE)
        if mCount <= 0 and canBrewM and uiComm and uiComm.ClassName == "RemoteEvent" then
            local sb = d and d.SecretBrews
            local curBrews = tonumber(type(sb) == "table" and sb.MythicPotion) or 0
            if curBrews < 2 then
                state.brewSeq = state.brewSeq + 1
                setStatus("Alchemy: brewing MythicPotion (2x Luck, save-locked)...", STATUS_TONE.active)
                pcall(uiComm.FireServer, uiComm, "Alchemy/Brew", "MythicPotion", MYTHIC_BREW_RECIPE, state.brewSeq, "Recipe")
                local brewEnd = os_clock() + 2.4
                while state.alive and state.running and os_clock() < brewEnd do
                    task_wait(0.1)
                    mCount, mKey = findBagPotion(MEGA_POT_NAMES, nil)
                    if mCount > 0 and mKey then break end
                end
            end
        end
        if mCount > 0 and mKey then
            setStatus("Using MegaLuck Potion (2x JJK Luck)...", STATUS_TONE.active)
            pcall(useItemRemote.FireServer, useItemRemote, mKey)
            local drinkEnd = os_clock() + 2.0
            while state.alive and state.running and os_clock() < drinkEnd do
                task_wait(0.08)
                local mL2 = getActiveBoosts(prof)
                if mL2 > 20 then
                    pushDropLog("MegaLuck active (2x Luck)")
                    break
                end
            end
        end
    end

    -- 2) Auto Shiny Potion (+10% Shiny Luck under save-lock!)
    if not state.autoShinyPotion then return false end
    _, shinyLeft = getActiveBoosts(prof)
    if shinyLeft > 15 then return true end

    local spCount, spKey, canBrew = getShinyPotionInfo()
    if spCount <= 0 and canBrew and uiComm and uiComm.ClassName == "RemoteEvent" then
        state.brewSeq = state.brewSeq + 1
        setStatus("Alchemy: brewing Shiny Potion (save-locked)...", STATUS_TONE.active)
        pcall(uiComm.FireServer, uiComm, "Alchemy/Brew", "ShinyPotion", SHINY_BREW_RECIPE, state.brewSeq, "Recipe")
        local brewEnd = os_clock() + 2.4
        while state.alive and state.running and os_clock() < brewEnd do
            task_wait(0.1)
            spCount, spKey = getShinyPotionInfo()
            if spCount > 0 and spKey then break end
        end
    end

    if spCount > 0 and spKey then
        setStatus("Using Shiny Potion (+10%)...", STATUS_TONE.active)
        pcall(useItemRemote.FireServer, useItemRemote, spKey)
        local drinkEnd = os_clock() + 2.0
        while state.alive and state.running and os_clock() < drinkEnd do
            task_wait(0.08)
            local _, sLeft2 = getActiveBoosts(prof)
            if sLeft2 > 15 then
                pushDropLog("Shiny Potion active (+10%, 30m)")
                return true
            end
        end
    end
    return false
end

local function sendWebhook(title, desc)
    local url = (type(env.webhook) == "string" and env.webhook ~= "" and env.webhook)
        or (type(env.Webhook) == "string" and env.Webhook ~= "" and env.Webhook)
        or state.webhook
    if type(url) ~= "string" or string_find(url, "https://", 1, true) ~= 1 then return end
    if type(_request) ~= "function" then return end

    local pingStr = (type(env.ping) == "string" and env.ping ~= "" and env.ping)
        or (type(state.ping) == "string" and state.ping ~= "" and state.ping)
        or nil

    task_spawn(function()
        local okE, body = pcall(HttpService.JSONEncode, HttpService, {
            username = "JJK Shiny Hunter",
            content  = pingStr,
            embeds   = { { title = title, description = desc, color = 16766720 } },
        })
        if not okE or type(body) ~= "string" then return end
        for attempt = 1, 4 do
            elevate()
            local okR, resp = pcall(_request, {
                Url     = url,
                Method  = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body    = body,
            })
            local code = okR and type(resp) == "table" and tonumber(resp.StatusCode) or 0
            if code >= 200 and code < 300 then
                return
            elseif code == 429 and attempt < 4 then
                local waitSec = 2.5 * attempt
                if type(resp.Body) == "string" then
                    local okJ, j = pcall(HttpService.JSONDecode, HttpService, resp.Body)
                    if okJ and type(j) == "table" and tonumber(j.retry_after) then
                        waitSec = tonumber(j.retry_after) + 0.3
                    end
                end
                task_wait(waitSec)
            elseif attempt < 4 then
                task_wait(1.3 * attempt)
            end
        end
    end)
end

local hookedSummonMod = nil
local function setPopupSuppression(enable)
    isolatedCall(function()
        local libs = ReplicatedStorage:FindFirstChild("Libs")
        local wmMod = libs and libs:FindFirstChild("WindowManagerAPI")
        if not wmMod then return end
        local okW, wmApi = pcall(require, wmMod)
        if not (okW and wmApi and type(wmApi.Get) == "function") then return end
        local wm = wmApi.Get()
        local sumEntry = wm and wm.windows and wm.windows.Summon
        local sumMod = sumEntry and sumEntry.Module
        if type(sumMod) ~= "table" then return end

        if enable then
            if not env._JJK_OPENER_ORIG_US and type(sumMod.UnitSummoned) == "function" then
                env._JJK_OPENER_ORIG_US = sumMod.UnitSummoned
            end
            if env._JJK_OPENER_ORIG_US then
                hookedSummonMod = sumMod
                sumMod.UnitSummoned = function(self, summonType, results, extra)
                    state.replySeq = state.replySeq + 1
                    wakeSummonWaiter()
                    if state.running then
                        pcall(LocalPlayer.SetAttribute, LocalPlayer, "Summoning", false)
                        return
                    end
                    return env._JJK_OPENER_ORIG_US(self, summonType, results, extra)
                end
            end
        else
            if hookedSummonMod and env._JJK_OPENER_ORIG_US then
                hookedSummonMod.UnitSummoned = env._JJK_OPENER_ORIG_US
            end
            hookedSummonMod = nil
        end
    end)
end

local function closeBlockingLobbyModals()
    isolatedCall(function()
        local libs = ReplicatedStorage:FindFirstChild("Libs")
        local wmMod = libs and libs:FindFirstChild("WindowManagerAPI")
        if not wmMod then return end
        local okW, wmApi = pcall(require, wmMod)
        local wm = okW and wmApi and type(wmApi.Get) == "function" and wmApi.Get() or nil
        if wm and (wm.openedWindow == "Dialogue" or wm.openedWindow == "UpdateLogs" or wm.openedWindow == "WelcomeBack") then
            wm:CloseWindow(wm.openedWindow)
        end
    end)
end

local function skipAllTutorials()
    local isLobbyVal = ReplicatedStorage:FindFirstChild("IsLobby")
    if isLobbyVal and isLobbyVal.Value == false then return end
    local events = ReplicatedStorage:FindFirstChild("Events")
    local uiComm = events and events:FindFirstChild("UiCommunication")
    local data = getProfileData()

    local claimedStarter = (type(data) == "table" and type(data.NPCData) == "table" and data.NPCData.ClaimedTutorial == true)
    if not claimedStarter and uiComm and uiComm.ClassName == "RemoteEvent" then
        pcall(uiComm.FireServer, uiComm, "Tutorial/Claim", "Rukia")
        task_wait(0.5)
    end
    local cutFolder = ReplicatedStorage:FindFirstChild("Cutscene")
    local tutMod = cutFolder and cutFolder:FindFirstChild("Tutorial")
    if tutMod then
        pcall(tutMod.SetAttribute, tutMod, "StarterUnitSelected", "Rukia")
        isolatedCall(function()
            local mod = require(tutMod)
            if mod and type(mod.Dispose) == "function" then mod:Dispose() end
        end)
    end
    if uiComm and uiComm.ClassName == "RemoteEvent" then
        pcall(uiComm.FireServer, uiComm, "Guidebook/TutorialSkip")
    end
    local pgui = LocalPlayer:FindFirstChild("PlayerGui")
    if pgui then
        local gbGui = pgui:FindFirstChild("GuidebookTutorial")
        if gbGui and gbGui:IsA("LayerCollector") then gbGui.Enabled = false end
        for _, gName in ipairs({ "LobbyGUI", "Main" }) do
            local g = pgui:FindFirstChild(gName)
            if g and g:IsA("LayerCollector") then g.Enabled = true end
        end
        local darken = pgui:FindFirstChild("Darken")
        local canvas = darken and darken:FindFirstChild("Canvas")
        if canvas and canvas.ClassName == "CanvasGroup" then canvas.GroupTransparency = 1 end
    end
    closeBlockingLobbyModals()
    pcall(LocalPlayer.SetAttribute, LocalPlayer, "WindowsDisabled", false)
    local cam = Workspace.CurrentCamera
    if cam then
        if cam.CameraType == Enum.CameraType.Scriptable then cam.CameraType = Enum.CameraType.Custom end
        cam.FieldOfView = 70
        local children = cam:GetChildren()
        for i = 1, #children do
            if children[i]:IsA("DepthOfFieldEffect") then children[i].Enabled = false end
        end
    end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        if hum.WalkSpeed == 0 then hum.WalkSpeed = 16 end
        if hum.JumpPower == 0 then hum.JumpPower = 50 end
    end
end

--==============================================================================
-- 5. MAIN HUNT LOOP (2-TIER OVERFLOW CLEANER + AUTO-ROLLBACK ACROSS REJOINS)
--==============================================================================
local restoreSettingsFn = nil

local function stopAutoLoopByUser(reasonMsg)
    state.loopActive = false
    state.running = false
    wakeSummonWaiter()
    saveConfig()
    if reasonMsg then
        setStatus(reasonMsg, STATUS_TONE.warn)
    end
end

local function runHunterCycle(isAutoResume)
    if state.openerBusy then return end
    state.openerBusy = true
    state.abortForRollback = false

    local function finishCycle()
        state.running = false
        state.openerBusy = false
        if refreshGui then pcall(refreshGui) end
    end

    local isLobbyVal = ReplicatedStorage:FindFirstChild("IsLobby")
    if isLobbyVal and isLobbyVal.Value == false then
        setStatus("Must be in Lobby (banner unavailable in match)", STATUS_TONE.err)
        finishCycle()
        return
    end

    if not hasAnyTargetSelected() then
        stopAutoLoopByUser("Select at least one stop target")
        finishCycle()
        return
    end

    local prof = getLocalProfile()
    local data0 = getProfileData()
    local inv0 = data0 and data0.Inventory
    if not (prof and type(inv0) == "table" and type(inv0.Units) == "table") then
        setStatus("Waiting for profile & inventory load...", STATUS_TONE.warn)
        finishCycle()
        return
    end

    -- Autoexec safeguard: stop immediately if a new target unit is already committed in clean inventory
    local curTargetCount = countMatchingTargetsInUnits(inv0.Units)
    if isAutoResume and state.baselineTargetCount ~= nil and curTargetCount > state.baselineTargetCount then
        if #scanProfilePoison(data0) > 0 then
            disarmAndCommit()
        end
        state.loopActive = false
        state.lastWinText = string_format("Target Verified in Bag · attempts: %d, pulls: %s",
            state.attemptCount, fmtNum(state.totalHuntPulls))
        saveConfig()
        setStatus(state.lastWinText, STATUS_TONE.ok)
        finishCycle()
        return
    end

    if not isAutoResume then
        if state.lastWinText ~= "" then
            state.attemptCount = 0
            state.totalHuntPulls = 0
            state.lastWinText = ""
        end
        state.baselineTargetCount = curTargetCount
        state.loopActive = true
        saveConfig()
    elseif state.baselineTargetCount == nil then
        state.baselineTargetCount = curTargetCount
        saveConfig()
    end

    local coins0, caps0, _, uCnt0, maxS0 = getJjkBalance(prof)
    if isAutoResume then
        local waitCurEnd = os_clock() + 5.0
        while state.alive and state.running and os_clock() < waitCurEnd do
            local hc = (state.mode == "All" or state.mode == "Coins") and (coins0 >= 200)
            local hk = (state.mode == "All" or state.mode == "Capsules") and (caps0 >= 1)
            if hc or hk then break end
            task_wait(0.2)
            coins0, caps0, _, uCnt0, maxS0 = getJjkBalance(prof)
        end

        pcall(closeBlockingLobbyModals)

        for sec = CFG.kAutoResumeDelayS, 1, -1 do
            if not (state.alive and state.running and state.loopActive) then
                finishCycle()
                return
            end
            setStatus(string_format("Attempt #%d (%s pulls) · starting in %ds",
                state.attemptCount + 1, fmtNum(state.totalHuntPulls), sec), STATUS_TONE.active)
            task_wait(1)
        end
        if not (state.alive and state.running and state.loopActive) then
            finishCycle()
            return
        end
    end

    coins0, caps0, _, uCnt0, maxS0 = getJjkBalance(prof)
    local hasCoins0 = (state.mode == "All" or state.mode == "Coins") and (coins0 >= 200)
    local hasCaps0  = (state.mode == "All" or state.mode == "Capsules") and (caps0 >= 1)
    if not hasCoins0 and not hasCaps0 then
        stopAutoLoopByUser("Out of currency (need >=200 Coins or >=1 Capsule)")
        finishCycle()
        return
    end
    if (maxS0 - uCnt0) < 1 then
        stopAutoLoopByUser(string_format("Unit storage full (%d/%d)", uCnt0, maxS0))
        finishCycle()
        return
    end

    local events = ReplicatedStorage:FindFirstChild("Events") or ReplicatedStorage:WaitForChild("Events", 5)
    local sumFolder = events and events:FindFirstChild("Summoning")
    local summonEvent = sumFolder and sumFolder:FindFirstChild("SummonEvent")
    local summonFunc = sumFolder and sumFolder:FindFirstChild("SummonFunction")
    local useItemRemote = events and events:FindFirstChild("UseItem")
    local unitActions = events and events:FindFirstChild("UnitActions")
    if not (summonEvent and summonEvent.ClassName == "RemoteEvent") then
        setStatus("Error: SummonEvent not found", STATUS_TONE.err)
        finishCycle()
        return
    end

    -- Step 1: Arm UTF-8 rollback save-lock BEFORE spending any currency or potions
    setStatus(string_format("Attempt #%d · arming save-lock...", state.attemptCount + 1), STATUS_TONE.warn)
    local okArm = armRollback()
    if not okArm then
        if isAutoResume and state.loopActive then
            setStatus("Server rejected save-lock · switching lobby in 3s...", STATUS_TONE.warn)
            task_wait(3)
            if state.alive and state.loopActive then
                reliableTeleportToLobby(false)
            end
        else
            setStatus("Stopped: save-lock unconfirmed, currency untouched", STATUS_TONE.err)
        end
        finishCycle()
        return
    end

    state.attemptCount = state.attemptCount + 1
    saveConfig()

    -- Step 2: Drink / Brew MegaLuck (2x Yuta rate) + Shiny Potion (+10%) under save-lock
    ensureSaveLockedPotions(prof, events)

    -- Snapshot pre-session unit UUIDs (100% protected from selling)
    local preSessionUUIDs = {}
    local seenUUIDs = {}
    local dSnap = getProfileData()
    local snapUnits = dSnap and dSnap.Inventory and dSnap.Inventory.Units
    if type(snapUnits) ~= "table" then
        setStatus("Inventory not ready, retry start", STATUS_TONE.err)
        finishCycle()
        return
    end
    for uuid in pairs(snapUnits) do
        preSessionUUIDs[uuid] = true
        seenUUIDs[uuid] = true
    end

    state.startedAt = os_clock()
    setPopupSuppression(true)
    setStatus(string_format("Attempt #%d · configuring x50 & auto-sell...", state.attemptCount), STATUS_TONE.active)

    local csRef = getClientSettingsRef()
    local prevAutoLockMythics = true
    local stTbl = dSnap.Settings
    if type(stTbl) == "table" and stTbl.AutoLockMythicals ~= nil then
        prevAutoLockMythics = (stTbl.AutoLockMythicals == true)
    elseif csRef and csRef.AutoLockMythicals ~= nil then
        prevAutoLockMythics = (csRef.AutoLockMythicals == true)
    end

    local changedAutoLock = true
    fireSettingsUpdate(true, {
        SummonMax         = true,
        InstantSummon     = true,
        SummonAnimation   = false,
        AutoLockMythicals = false,
    })
    task_wait(0.2)

    restoreSettingsFn = function()
        if not changedAutoLock then return end
        changedAutoLock = false
        if state.abortForRollback then return end
        fireSettingsUpdate(nil, { AutoLockMythicals = prevAutoLockMythics })
    end

    if summonFunc and summonFunc.ClassName == "RemoteFunction" then
        local st = (getProfileData() or dSnap).Settings
        local jjkAs = (type(st) == "table" and type(st.BannerAutoSell) == "table" and type(st.BannerAutoSell.JJK) == "table") and st.BannerAutoSell.JJK or nil
        local function hasVal(arr, val)
            if type(arr) ~= "table" then return false end
            for i = 1, #arr do if arr[i] == val then return true end end
            return false
        end
        local desired = {
            Units = { Rare = true, Epic = true, Legendary = true, Mythical = true },
            Shiny = { Rare = true, Epic = true, Legendary = true, Mythical = false },
        }
        for _, kind in ipairs({ "Units", "Shiny" }) do
            local curArr = jjkAs and jjkAs[kind] or nil
            for _, rarity in ipairs({ "Rare", "Epic", "Legendary", "Mythical" }) do
                local wantOn = desired[kind][rarity]
                if hasVal(curArr, rarity) ~= wantOn then
                    local okT, res = pcall(summonFunc.InvokeServer, summonFunc, "ToggleBannerAutoSell", "JJK", kind, rarity)
                    if okT and type(res) == "boolean" and res ~= wantOn then
                        pcall(summonFunc.InvokeServer, summonFunc, "ToggleBannerAutoSell", "JJK", kind, rarity)
                    end
                    task_wait(0.06)
                end
            end
        end

        local capAs = (type(st) == "table" and type(st.JJKCapsuleAutoSell) == "table") and st.JJKCapsuleAutoSell or nil
        for _, rarity in ipairs({ "Rare", "Epic", "Legendary" }) do
            if not hasVal(capAs, rarity) then
                local okT, res = pcall(summonFunc.InvokeServer, summonFunc, "ToggleJJKCapsuleAutoSell", rarity)
                if okT and type(res) == "boolean" and res == false then
                    pcall(summonFunc.InvokeServer, summonFunc, "ToggleJJKCapsuleAutoSell", rarity)
                end
                task_wait(0.06)
            end
        end
    end

    local hitTargetLabel = nil
    local hitTargetUUID  = nil
    local equippedBuf    = {}
    local junkBuf        = {}
    local overflowBuf    = {}

    -- 2-Tier Smart Bag Cleaner (prevents 100/100 bag clog on 5M+ coin sessions!)
    local function checkDropsAndClean(emergencyOverflow)
        local curData = getProfileData()
        local inv = curData and curData.Inventory
        local units = inv and inv.Units
        if type(units) ~= "table" then return end

        table_clear(equippedBuf)
        local sb = curData.Slotbar
        if type(sb) == "table" then
            for _, slot in pairs(sb) do
                if type(slot) == "table" and type(slot.UUID) == "string" and slot.UUID ~= "" then
                    equippedBuf[slot.UUID] = true
                end
            end
        end

        table_clear(junkBuf)
        table_clear(overflowBuf)

        for uuid, u in pairs(units) do
            if type(u) == "table" and not preSessionUUIDs[uuid] then
                local uName = tostring(u.UnitName or "?")
                local isShiny = (u.Shiny == true)
                local rarity = JJK_UNIT_RARITIES[uName]
                local isNew = (not seenUUIDs[uuid])
                if isNew then
                    seenUUIDs[uuid] = true
                    local matched, label = isTargetUnit(uName, isShiny)
                    if matched then
                        pushDropLog("TARGET HIT: " .. label)
                        if not hitTargetLabel then
                            hitTargetLabel = label
                            hitTargetUUID  = uuid
                            state.running  = false
                            wakeSummonWaiter()
                        end
                    elseif uName == "Yuta" or uName == "Geto" or (isShiny and rarity == "Mythical") then
                        pushDropLog("Drop: " .. (isShiny and "Shiny " or "") .. uName)
                    end
                end

                local matched = isTargetUnit(uName, isShiny)
                if (not matched) and (not u.Locked) and (not equippedBuf[uuid]) and rarity ~= nil then
                    local isNormalJunk = (not isShiny) and (rarity == "Rare" or rarity == "Epic" or rarity == "Legendary" or rarity == "Mythical")
                    local isShinyLowJunk = isShiny and (rarity == "Rare" or rarity == "Epic" or rarity == "Legendary")
                    if isNormalJunk or isShinyLowJunk then
                        table_insert(junkBuf, uuid)
                    elseif emergencyOverflow then
                        local keepPrio = (isShiny and rarity == "Mythical") and 1
                            or ((not isShiny) and uName == "Geto" and 2)
                            or ((not isShiny) and uName == "Yuta" and 3)
                            or 4
                        table_insert(overflowBuf, { uuid = uuid, prio = keepPrio })
                    end
                end
            end
        end

        if hitTargetLabel then return end

        if emergencyOverflow and #junkBuf == 0 and #overflowBuf > 0 then
            table_sort(overflowBuf, function(a, b) return a.prio < b.prio end)
            local toFree = math_min(#overflowBuf, 25)
            for i = 1, toFree do
                table_insert(junkBuf, overflowBuf[i].uuid)
            end
        end

        local nJunk = #junkBuf
        if nJunk > 0 and unitActions and unitActions.ClassName == "RemoteEvent" then
            local i = 1
            while i <= nJunk do
                local chunk = {}
                local stop = math_min(nJunk, i + 39)
                for j = i, stop do chunk[#chunk + 1] = junkBuf[j] end
                pcall(unitActions.FireServer, unitActions, "SellUnit", chunk)
                i = stop + 1
                if i <= nJunk then task_wait(0.08) end
            end
        end
    end

    local maxSummonBroken = false
    local useItemBroken   = false
    local fails           = 0
    local outOfCurrency   = false
    local inventoryFull   = false
    local serverTimedOut  = false
    local lastPotionCheck = os_clock()
    local lastCfgFlush    = os_clock()

    local okLoop, errLoop = pcall(function()
        while state.alive and state.running do
            -- O(1) mid-cycle lock integrity guard
            if not hasProfilePoisonFast(getProfileData()) then
                if not armRollback() then
                    setStatus("EMERGENCY STOP: UTF-8 save-lock dropped!", STATUS_TONE.err)
                    state.running = false
                    break
                end
            end

            if state.autoShinyPotion and (os_clock() - lastPotionCheck) >= 15 then
                lastPotionCheck = os_clock()
                ensureSaveLockedPotions(prof, events)
            end
            if (os_clock() - lastCfgFlush) >= 15 then
                lastCfgFlush = os_clock()
                saveConfig()
            end

            local coins, caps, capUUID, uCnt, maxS, capStack = getJjkBalance(prof)
            local wantCoins = (state.mode == "All" or state.mode == "Coins") and (coins >= 200)
            local wantCaps  = (state.mode == "All" or state.mode == "Capsules") and (caps >= 1)

            if not wantCoins and not wantCaps then
                outOfCurrency = true
                break
            end

            local free = math_max(0, maxS - uCnt)
            if free < 12 then
                checkDropsAndClean(false)
                if hitTargetLabel then break end
                task_wait(0.2)
                coins, caps, capUUID, uCnt, maxS, capStack = getJjkBalance(prof)
                free = math_max(0, maxS - uCnt)
                if free < 8 then
                    checkDropsAndClean(true)
                    if hitTargetLabel then break end
                    task_wait(0.25)
                    coins, caps, capUUID, uCnt, maxS, capStack = getJjkBalance(prof)
                    free = math_max(0, maxS - uCnt)
                    if free < 1 then
                        inventoryFull = true
                        break
                    end
                end
            end

            local prevSeq = state.replySeq
            if wantCoins then
                local batch = math_min(50, math_floor(coins / 200), free)
                local beforeCoins = coins
                setStatus(string_format("Attempt #%d · coins x%d (%s left)", state.attemptCount, batch, fmtNum(coins)), STATUS_TONE.active)

                if batch >= 2 and not maxSummonBroken then
                    pcall(summonEvent.FireServer, summonEvent, "SummonMaxJJK", batch)
                elseif batch >= 10 then
                    pcall(summonEvent.FireServer, summonEvent, "Summon10JJK")
                else
                    pcall(summonEvent.FireServer, summonEvent, "Summon1JJK")
                end

                local deadline = os_clock() + 3.5
                local afterCoins = beforeCoins
                while state.alive and state.running and os_clock() < deadline do
                    waitSummonTick(0.05)
                    local c2 = getJjkBalance(prof)
                    if c2 < beforeCoins then
                        afterCoins = c2
                        local settleEnd = os_clock() + 0.12
                        while state.replySeq <= prevSeq and os_clock() < settleEnd do
                            waitSummonTick(0.03)
                        end
                        break
                    end
                    if state.replySeq > prevSeq then
                        local repEnd = os_clock() + 0.30
                        while os_clock() < repEnd do
                            waitSummonTick(0.04)
                            local c3 = getJjkBalance(prof)
                            if c3 < beforeCoins then afterCoins = c3; break end
                        end
                        break
                    end
                end

                if afterCoins < beforeCoins then
                    local spent = math_max(1, math_floor((beforeCoins - afterCoins) / 200 + 0.5))
                    state.coinPulls = state.coinPulls + spent
                    state.lockedPulls = state.lockedPulls + spent
                    state.totalHuntPulls = state.totalHuntPulls + spent
                    fails = 0
                elseif state.running then
                    fails = fails + 1
                    if batch >= 2 and not maxSummonBroken and fails >= 2 then maxSummonBroken = true end
                    if fails >= 6 then serverTimedOut = true; break end
                end
            elseif wantCaps then
                local beforeCaps = caps
                local batch = math_min(50, capStack > 0 and capStack or caps, free)
                setStatus(string_format("Attempt #%d · capsules x%d (%s left)", state.attemptCount, useItemBroken and math_min(10, caps, free) or batch, fmtNum(caps)), STATUS_TONE.active)

                if capUUID and capStack >= 1 and useItemRemote and useItemRemote.ClassName == "RemoteEvent" and not useItemBroken then
                    pcall(useItemRemote.FireServer, useItemRemote, capUUID, batch)
                else
                    local can10 = (caps >= 2 and free >= math_min(10, caps))
                    pcall(summonEvent.FireServer, summonEvent, can10 and "OpenJJKCapsules" or "OpenJJKCapsule")
                end

                local deadline = os_clock() + 3.5
                local afterCaps = beforeCaps
                while state.alive and state.running and os_clock() < deadline do
                    waitSummonTick(0.05)
                    local _, k2 = getJjkBalance(prof)
                    if k2 < beforeCaps then
                        afterCaps = k2
                        local settleEnd = os_clock() + 0.12
                        while state.replySeq <= prevSeq and os_clock() < settleEnd do
                            waitSummonTick(0.03)
                        end
                        break
                    end
                    if state.replySeq > prevSeq then
                        local repEnd = os_clock() + 0.30
                        while os_clock() < repEnd do
                            waitSummonTick(0.04)
                            local _, k3 = getJjkBalance(prof)
                            if k3 < beforeCaps then afterCaps = k3; break end
                        end
                        break
                    end
                end

                if afterCaps < beforeCaps then
                    local opened = (beforeCaps - afterCaps)
                    state.capPulls = state.capPulls + opened
                    state.lockedPulls = state.lockedPulls + opened
                    state.totalHuntPulls = state.totalHuntPulls + opened
                    fails = 0
                elseif state.running then
                    fails = fails + 1
                    if not useItemBroken and fails >= 2 then useItemBroken = true end
                    if fails >= 6 then serverTimedOut = true; break end
                end
            end

            checkDropsAndClean(false)
            if hitTargetLabel then break end
            task_wait(0.04)
        end

        if not state.abortForRollback and not hitTargetLabel then
            task_wait(0.25)
            checkDropsAndClean(false)
        end
    end)

    setPopupSuppression(false)
    pcall(LocalPlayer.SetAttribute, LocalPlayer, "Summoning", false)
    saveConfig()

    --==========================================================================
    -- STEP 3A: TARGET HIT -> STOP LOOP IN JSON, DISARM LOCK, COMMIT TO DATASTORE
    --==========================================================================
    if hitTargetLabel then
        state.loopActive = false
        state.lastWinText = string_format("Hit %s · attempt #%d (%s pulls)",
            hitTargetLabel, state.attemptCount, fmtNum(state.totalHuntPulls))
        saveConfig()

        pcall(function() if restoreSettingsFn then restoreSettingsFn() end end)
        if hitTargetUUID and unitActions and unitActions.ClassName == "RemoteEvent" then
            pcall(unitActions.FireServer, unitActions, "LockUnit", hitTargetUUID)
        end

        setStatus("Hit " .. hitTargetLabel .. " · clearing lock & committing...", STATUS_TONE.warn)
        local okClean = disarmAndCommit()
        while not okClean and state.alive do
            setStatus("Hit " .. hitTargetLabel .. " · retrying lock cleanup...", STATUS_TONE.warn)
            task_wait(1.5)
            okClean = disarmAndCommit()
        end

        sendWebhook(
            "TARGET HIT: " .. hitTargetLabel,
            string_format("**%s** pulled **%s**!\nAttempt: **#%d** | Total pulls: **%s**\nServer save: **ACTIVE**",
                LocalPlayer.Name, hitTargetLabel, state.attemptCount, fmtNum(state.totalHuntPulls))
        )

        task_wait(0.8)
        if #scanProfilePoison(getProfileData()) == 0 then
            setStatus(state.lastWinText .. " · rejoining to commit", STATUS_TONE.ok)
            finishCycle()
            task_wait(0.25)
            reliableTeleportToLobby(true)
            return
        else
            setStatus(state.lastWinText .. " · press F7 to commit", STATUS_TONE.warn)
            finishCycle()
            return
        end
    end

    --==========================================================================
    -- STEP 3B: NO TARGET -> AUTO-ROLLBACK & RESUME VIA AUTOEXEC / QUEUE_TELEPORT
    --==========================================================================
    local needAutoRollback = (outOfCurrency or inventoryFull or (serverTimedOut and state.loopActive))
    if needAutoRollback and (state.lockedPulls > 0 or serverTimedOut) and state.loopActive and not state.abortForRollback then
        local reason = serverTimedOut and "Server timeout"
            or (inventoryFull and "Storage full" or "No target hit")
        state.running = true
        if refreshGui then pcall(refreshGui) end

        for sec = CFG.kRollbackCountdownS, 1, -1 do
            if not (state.alive and state.running and state.loopActive) then break end
            setStatus(string_format("%s · rollback & retry in %ds", reason, sec), STATUS_TONE.warn)
            task_wait(1)
        end

        if state.alive and state.running and state.loopActive then
            state.abortForRollback = true
            saveConfig()
            finishCycle()
            setStatus("Rolling back currency · rejoining lobby...", STATUS_TONE.warn)
            if not hasProfilePoisonFast(getProfileData()) then
                if not armRollback() then
                    setStatus("Error: save-lock unconfirmed, leave aborted", STATUS_TONE.err)
                    return
                end
            end
            task_wait(0.12)
            reliableTeleportToLobby(not serverTimedOut)
            return
        else
            state.loopActive = false
            saveConfig()
            pcall(function() if restoreSettingsFn then restoreSettingsFn() end end)
            setStatus("Stopped · lock armed (F8 rollback / F7 commit)", STATUS_TONE.warn)
            finishCycle()
            return
        end
    end

    pcall(function() if restoreSettingsFn then restoreSettingsFn() end end)

    if not okLoop then
        setStatus("Error: " .. tostring(errLoop) .. " (lock armed)", STATUS_TONE.err)
    elseif not state.abortForRollback then
        setStatus("Stopped · lock armed (F8 rollback / F7 commit)", STATUS_TONE.warn)
    end

    finishCycle()
end

--==============================================================================
-- 6. UNIFIED MIDNIGHT SLATE OPERATE HUD (DIFF-CACHED, ZERO CHURN)
--==============================================================================
local THEME = {
    bgWindow         = Color3_fromRGB(13, 16, 24),
    bgHeader         = Color3_fromRGB(20, 25, 38),
    bgRecessed       = Color3_fromRGB(10, 12, 18),
    bgSurface        = Color3_fromRGB(19, 24, 37),
    bgSurfaceHover   = Color3_fromRGB(26, 32, 48),
    bgElevated       = Color3_fromRGB(30, 38, 56),

    borderSubtle     = Color3_fromRGB(36, 45, 66),
    borderDefault    = Color3_fromRGB(48, 60, 86),
    borderHover      = Color3_fromRGB(56, 189, 248),

    textPrimary      = Color3_fromRGB(241, 245, 249),
    textSecondary    = Color3_fromRGB(162, 174, 194),
    textMuted        = Color3_fromRGB(100, 116, 139),

    accent           = Color3_fromRGB(14, 116, 144),
    accentHover      = Color3_fromRGB(6, 148, 182),
    accentBorder     = Color3_fromRGB(56, 189, 248),
    accentSoftBg     = Color3_fromRGB(16, 36, 56),
    accentSoftHover  = Color3_fromRGB(22, 48, 74),
    accentSoftBorder = Color3_fromRGB(56, 189, 248),
    accentText       = Color3_fromRGB(224, 242, 254),
    pitySecondary    = Color3_fromRGB(125, 211, 252),

    safeDot          = Color3_fromRGB(74, 222, 128),
    safeBg           = Color3_fromRGB(15, 28, 22),
    safeBorder       = Color3_fromRGB(34, 84, 56),
    safeText         = Color3_fromRGB(187, 247, 208),

    armedDot         = Color3_fromRGB(251, 191, 36),
    armedBg          = Color3_fromRGB(34, 24, 14),
    armedBorder      = Color3_fromRGB(146, 92, 28),
    armedWinBorder   = Color3_fromRGB(245, 158, 11),
    armedText        = Color3_fromRGB(253, 230, 138),

    danger           = Color3_fromRGB(185, 28, 28),
    dangerHover      = Color3_fromRGB(210, 38, 38),
    dangerBorder     = Color3_fromRGB(248, 113, 113),
    dangerSoftBg     = Color3_fromRGB(40, 18, 22),
    dangerSoftBorder = Color3_fromRGB(140, 42, 54),
    dangerText       = Color3_fromRGB(252, 165, 165),
}

local WIN_W    = 366
local HEADER_H = 34
local WIN_H    = 492
local PAD_X    = 12
local INNER_W  = WIN_W - PAD_X * 2

local function getGuiParent()
    elevate()
    if type(_gethui) == "function" then
        local ok, hui = pcall(_gethui)
        if ok and typeof(hui) == "Instance" then return hui end
    end
    local ok, cg = pcall(function() return CoreGui.Name and CoreGui end)
    return (ok and cg) or LocalPlayer:WaitForChild("PlayerGui")
end

local function addCorner(parent, radius)
    local c = Instance_new("UICorner")
    c.CornerRadius = UDim_new(0, radius)
    c.Parent = parent
    return c
end

local function addStroke(parent, color, thickness)
    local s = Instance_new("UIStroke")
    s.Color = color
    s.Thickness = thickness or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local uiBooted = false
local styleCache = setmetatable({}, { __mode = "k" })
local TWEEN_UI = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function setProp(inst, prop, val)
    local cache = styleCache[inst]
    if not cache then
        cache = {}
        styleCache[inst] = cache
    end
    if cache[prop] ~= val then
        cache[prop] = val
        inst[prop] = val
    end
end

local function applyStyle(inst, props, instant)
    if not uiBooted then instant = true end
    local cache = styleCache[inst]
    if not cache then
        cache = {}
        styleCache[inst] = cache
    end
    local diff = nil
    for k, v in pairs(props) do
        if cache[k] ~= v then
            cache[k] = v
            if instant then
                inst[k] = v
            else
                if not diff then diff = {} end
                diff[k] = v
            end
        end
    end
    if diff then
        TweenService:Create(inst, TWEEN_UI, diff):Play()
    end
end

local hovered = {}
local function bindHover(inst, key)
    trackConn(inst.MouseEnter:Connect(function()
        hovered[key] = true
        if refreshGui then pcall(refreshGui) end
    end))
    trackConn(inst.MouseLeave:Connect(function()
        hovered[key] = false
        if refreshGui then pcall(refreshGui) end
    end))
end

local guiParent = getGuiParent()
local staleGui = guiParent:FindFirstChild("AR_JJK_ShinyHunter")
if staleGui then pcall(_destroy, staleGui) end

local sg = Instance_new("ScreenGui")
sg.Name = "AR_JJK_ShinyHunter"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg.DisplayOrder = 9999
sg:SetAttribute("_AR_PROTECTED_GUI", true)
local okParent = pcall(function() sg.Parent = guiParent end)
if not okParent then
    sg.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local collapsed = false

local main = Instance_new("Frame")
main.Name = "Main"
main.Size = UDim2_fromOffset(WIN_W, WIN_H)
if type(state.winPos) == "table" and #state.winPos == 4 then
    main.Position = UDim2_new(state.winPos[1], state.winPos[2], state.winPos[3], state.winPos[4])
else
    main.Position = UDim2_new(0.5, -math_floor(WIN_W / 2), 0.5, -math_floor(WIN_H / 2))
end
main.BackgroundColor3 = THEME.bgWindow
main.BackgroundTransparency = 0.04
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Active = true
main.Parent = sg
addCorner(main, 10)
local mainStroke = addStroke(main, THEME.accentBorder, 1.3)

local topBar = Instance_new("Frame")
topBar.Name = "Header"
topBar.Size = UDim2_new(1, 0, 0, HEADER_H)
topBar.BackgroundColor3 = THEME.bgHeader
topBar.BorderSizePixel = 0
topBar.Parent = main
addCorner(topBar, 10)

local topMask = Instance_new("Frame")
topMask.Size = UDim2_new(1, 0, 0, 8)
topMask.Position = UDim2_new(0, 0, 1, -8)
topMask.BackgroundColor3 = THEME.bgHeader
topMask.BorderSizePixel = 0
topMask.Parent = topBar

local topDivider = Instance_new("Frame")
topDivider.Size = UDim2_new(1, 0, 0, 1)
topDivider.Position = UDim2_new(0, 0, 1, -1)
topDivider.BackgroundColor3 = THEME.borderSubtle
topDivider.BorderSizePixel = 0
topDivider.Parent = topBar

local dragZone = Instance_new("Frame")
dragZone.Name = "DragZone"
dragZone.Size = UDim2_new(1, -130, 1, 0)
dragZone.BackgroundTransparency = 1
dragZone.Active = true
dragZone.Parent = topBar

local headerDot = Instance_new("Frame")
headerDot.Size = UDim2_fromOffset(6, 6)
headerDot.AnchorPoint = Vector2_new(0, 0.5)
headerDot.Position = UDim2_new(0, PAD_X, 0.5, 0)
headerDot.BackgroundColor3 = THEME.safeDot
headerDot.BorderSizePixel = 0
headerDot.Parent = topBar
addCorner(headerDot, 3)

local titleLbl = Instance_new("TextLabel")
titleLbl.Size = UDim2_fromOffset(82, HEADER_H)
titleLbl.Position = UDim2_fromOffset(PAD_X + 13, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 13
titleLbl.TextColor3 = THEME.textPrimary
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Text = "JJK Hunter"
titleLbl.Parent = topBar

local insBadge = Instance_new("TextLabel")
insBadge.Size = UDim2_fromOffset(26, 16)
insBadge.AnchorPoint = Vector2_new(0, 0.5)
insBadge.Position = UDim2_new(0, PAD_X + 96, 0.5, 0)
insBadge.BackgroundColor3 = THEME.bgRecessed
insBadge.BorderSizePixel = 0
insBadge.Font = Enum.Font.GothamSemibold
insBadge.TextSize = 9
insBadge.TextColor3 = THEME.textMuted
insBadge.Text = "INS"
insBadge.Parent = topBar
addCorner(insBadge, 4)
addStroke(insBadge, THEME.borderSubtle, 1)

local headerSummaryLbl = Instance_new("TextLabel")
headerSummaryLbl.Size = UDim2_fromOffset(96, HEADER_H)
headerSummaryLbl.Position = UDim2_fromOffset(PAD_X + 128, 0)
headerSummaryLbl.BackgroundTransparency = 1
headerSummaryLbl.Font = Enum.Font.GothamMedium
headerSummaryLbl.TextSize = 10
headerSummaryLbl.TextColor3 = THEME.textMuted
headerSummaryLbl.TextXAlignment = Enum.TextXAlignment.Right
headerSummaryLbl.TextTruncate = Enum.TextTruncate.AtEnd
headerSummaryLbl.Text = ""
headerSummaryLbl.Parent = topBar

local tutBtn = Instance_new("TextButton")
tutBtn.Size = UDim2_fromOffset(56, 22)
tutBtn.AnchorPoint = Vector2_new(1, 0.5)
tutBtn.Position = UDim2_new(1, -68, 0.5, 0)
tutBtn.BackgroundColor3 = THEME.bgSurface
tutBtn.AutoButtonColor = false
tutBtn.BorderSizePixel = 0
tutBtn.Font = Enum.Font.GothamMedium
tutBtn.TextSize = 10
tutBtn.TextColor3 = THEME.textSecondary
tutBtn.Text = "Skip Tut"
tutBtn.Parent = topBar
addCorner(tutBtn, 5)
local tutStroke = addStroke(tutBtn, THEME.borderSubtle, 1)
bindHover(tutBtn, "tut")

local miniBtn = Instance_new("TextButton")
miniBtn.Size = UDim2_fromOffset(22, 22)
miniBtn.AnchorPoint = Vector2_new(1, 0.5)
miniBtn.Position = UDim2_new(1, -40, 0.5, 0)
miniBtn.BackgroundColor3 = THEME.bgSurface
miniBtn.AutoButtonColor = false
miniBtn.BorderSizePixel = 0
miniBtn.Text = ""
miniBtn.Parent = topBar
addCorner(miniBtn, 5)
local miniStroke = addStroke(miniBtn, THEME.borderSubtle, 1)
bindHover(miniBtn, "mini")

local miniBarH = Instance_new("Frame")
miniBarH.Size = UDim2_fromOffset(10, 2)
miniBarH.AnchorPoint = Vector2_new(0.5, 0.5)
miniBarH.Position = UDim2_fromScale(0.5, 0.5)
miniBarH.BackgroundColor3 = THEME.textSecondary
miniBarH.BorderSizePixel = 0
miniBarH.Parent = miniBtn

local miniBarV = Instance_new("Frame")
miniBarV.Size = UDim2_fromOffset(2, 10)
miniBarV.AnchorPoint = Vector2_new(0.5, 0.5)
miniBarV.Position = UDim2_fromScale(0.5, 0.5)
miniBarV.BackgroundColor3 = THEME.textSecondary
miniBarV.BorderSizePixel = 0
miniBarV.Visible = false
miniBarV.Parent = miniBtn

local closeBtn = Instance_new("TextButton")
closeBtn.Size = UDim2_fromOffset(22, 22)
closeBtn.AnchorPoint = Vector2_new(1, 0.5)
closeBtn.Position = UDim2_new(1, -12, 0.5, 0)
closeBtn.BackgroundColor3 = THEME.bgSurface
closeBtn.AutoButtonColor = false
closeBtn.BorderSizePixel = 0
closeBtn.Text = ""
closeBtn.Parent = topBar
addCorner(closeBtn, 5)
local closeStroke = addStroke(closeBtn, THEME.borderSubtle, 1)
bindHover(closeBtn, "close")

local closeBarA = Instance_new("Frame")
closeBarA.Size = UDim2_fromOffset(10, 2)
closeBarA.AnchorPoint = Vector2_new(0.5, 0.5)
closeBarA.Position = UDim2_fromScale(0.5, 0.5)
closeBarA.Rotation = 45
closeBarA.BackgroundColor3 = THEME.textSecondary
closeBarA.BorderSizePixel = 0
closeBarA.Parent = closeBtn

local closeBarB = Instance_new("Frame")
closeBarB.Size = UDim2_fromOffset(10, 2)
closeBarB.AnchorPoint = Vector2_new(0.5, 0.5)
closeBarB.Position = UDim2_fromScale(0.5, 0.5)
closeBarB.Rotation = -45
closeBarB.BackgroundColor3 = THEME.textSecondary
closeBarB.BorderSizePixel = 0
closeBarB.Parent = closeBtn

do
    local dragging, dragStart, startPos = false, nil, nil
    trackConn(dragZone.InputBegan:Connect(function(inp)
        local ut = inp.UserInputType
        if ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Touch then
            dragging = true
            dragStart = inp.Position
            startPos = main.Position
        end
    end))
    trackConn(UserInputService.InputChanged:Connect(function(inp)
        if not dragging then return end
        local ut = inp.UserInputType
        if ut == Enum.UserInputType.MouseMovement or ut == Enum.UserInputType.Touch then
            local delta = inp.Position - dragStart
            main.Position = UDim2_new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
    trackConn(UserInputService.InputEnded:Connect(function(inp)
        local ut = inp.UserInputType
        if dragging and (ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Touch) then
            dragging = false
            local p = main.Position
            state.winPos = { p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset }
            saveConfig()
        end
    end))
end

local body = Instance_new("Frame")
body.Name = "Body"
body.Size = UDim2_new(1, 0, 0, WIN_H - HEADER_H)
body.Position = UDim2_fromOffset(0, HEADER_H)
body.BackgroundTransparency = 1
body.Parent = main

trackConn(miniBtn.Activated:Connect(function()
    collapsed = not collapsed
    miniBarV.Visible = collapsed
    topMask.Visible = not collapsed
    topDivider.Visible = not collapsed
    if not collapsed then
        body.Visible = true
    else
        task_delay(0.14, function()
            if collapsed and body and body.Parent then
                body.Visible = false
            end
        end)
    end
    applyStyle(main, { Size = UDim2_fromOffset(WIN_W, collapsed and HEADER_H or WIN_H) })
    if refreshGui then pcall(refreshGui) end
end))

trackConn(tutBtn.Activated:Connect(function()
    task_spawn(function()
        pcall(skipAllTutorials)
        setStatus("Tutorial skipped", STATUS_TONE.ok)
    end)
end))

-- 1) Server save-lock bar
local lockBanner = Instance_new("Frame")
lockBanner.Size = UDim2_fromOffset(INNER_W, 28)
lockBanner.Position = UDim2_fromOffset(PAD_X, 10)
lockBanner.BackgroundColor3 = THEME.safeBg
lockBanner.BorderSizePixel = 0
lockBanner.Parent = body
addCorner(lockBanner, 6)
local lockBannerStroke = addStroke(lockBanner, THEME.safeBorder, 1)

local lockDot = Instance_new("Frame")
lockDot.Size = UDim2_fromOffset(6, 6)
lockDot.AnchorPoint = Vector2_new(0, 0.5)
lockDot.Position = UDim2_new(0, 10, 0.5, 0)
lockDot.BackgroundColor3 = THEME.safeDot
lockDot.BorderSizePixel = 0
lockDot.Parent = lockBanner
addCorner(lockDot, 3)

local lockLbl = Instance_new("TextLabel")
lockLbl.Size = UDim2_new(1, -100, 1, 0)
lockLbl.Position = UDim2_fromOffset(22, 0)
lockLbl.BackgroundTransparency = 1
lockLbl.Font = Enum.Font.GothamSemibold
lockLbl.TextSize = 11
lockLbl.TextColor3 = THEME.safeText
lockLbl.TextXAlignment = Enum.TextXAlignment.Left
lockLbl.TextTruncate = Enum.TextTruncate.AtEnd
lockLbl.Text = "Server save active"
lockLbl.Parent = lockBanner

local lockToggleBtn = Instance_new("TextButton")
lockToggleBtn.Size = UDim2_fromOffset(68, 20)
lockToggleBtn.AnchorPoint = Vector2_new(1, 0.5)
lockToggleBtn.Position = UDim2_new(1, -4, 0.5, 0)
lockToggleBtn.BackgroundColor3 = THEME.bgSurface
lockToggleBtn.AutoButtonColor = false
lockToggleBtn.BorderSizePixel = 0
lockToggleBtn.Font = Enum.Font.GothamSemibold
lockToggleBtn.TextSize = 10
lockToggleBtn.TextColor3 = THEME.textPrimary
lockToggleBtn.Text = "Lock · F6"
lockToggleBtn.Parent = lockBanner
addCorner(lockToggleBtn, 4)
local lockToggleStroke = addStroke(lockToggleBtn, THEME.borderDefault, 1)
bindHover(lockToggleBtn, "lockToggle")

trackConn(lockToggleBtn.Activated:Connect(function()
    task_spawn(function()
        if hasProfilePoisonFast(getProfileData()) then
            disarmAndCommit()
            setStatus("Save-lock cleared · server saving active", STATUS_TONE.ok)
        else
            if armRollback() then
                setStatus("Save-lock armed · spending will not save", STATUS_TONE.warn)
            end
        end
    end)
end))

-- 2) Profile telemetry
local function makeMetricCell(x, titleText)
    local cell = Instance_new("Frame")
    cell.Size = UDim2_fromOffset(81, 38)
    cell.Position = UDim2_fromOffset(x, 44)
    cell.BackgroundColor3 = THEME.bgSurface
    cell.BorderSizePixel = 0
    cell.Parent = body
    addCorner(cell, 6)
    addStroke(cell, THEME.borderSubtle, 1)

    local cap = Instance_new("TextLabel")
    cap.Size = UDim2_new(1, -14, 0, 12)
    cap.Position = UDim2_fromOffset(7, 4)
    cap.BackgroundTransparency = 1
    cap.Font = Enum.Font.GothamMedium
    cap.TextSize = 9
    cap.TextColor3 = THEME.textMuted
    cap.TextXAlignment = Enum.TextXAlignment.Left
    cap.Text = titleText
    cap.Parent = cell

    local sub = Instance_new("TextLabel")
    sub.Size = UDim2_new(1, -14, 0, 12)
    sub.Position = UDim2_fromOffset(7, 4)
    sub.BackgroundTransparency = 1
    sub.Font = Enum.Font.GothamMedium
    sub.TextSize = 9
    sub.TextColor3 = THEME.textMuted
    sub.TextXAlignment = Enum.TextXAlignment.Right
    sub.Text = ""
    sub.Parent = cell

    local val = Instance_new("TextLabel")
    val.Size = UDim2_new(1, -14, 0, 16)
    val.Position = UDim2_fromOffset(7, 18)
    val.BackgroundTransparency = 1
    val.Font = Enum.Font.GothamBold
    val.TextSize = 12
    val.TextColor3 = THEME.textPrimary
    val.TextXAlignment = Enum.TextXAlignment.Left
    val.TextTruncate = Enum.TextTruncate.AtEnd
    val.Text = "—"
    val.Parent = cell

    return { cell = cell, sub = sub, val = val }
end

local cellCoins = makeMetricCell(PAD_X,          "COINS")
local cellCaps  = makeMetricCell(PAD_X + 87,     "CAPSULES")
local cellSlots = makeMetricCell(PAD_X + 87 * 2, "UNITS")
local cellBoost = makeMetricCell(PAD_X + 87 * 3, "BOOST")

local function makePityCell(x, labelText, fillColor)
    local card = Instance_new("Frame")
    card.Size = UDim2_fromOffset(168, 34)
    card.Position = UDim2_fromOffset(x, 88)
    card.BackgroundColor3 = THEME.bgSurface
    card.BorderSizePixel = 0
    card.Parent = body
    addCorner(card, 6)
    addStroke(card, THEME.borderSubtle, 1)

    local lbl = Instance_new("TextLabel")
    lbl.Size = UDim2_fromOffset(62, 14)
    lbl.Position = UDim2_fromOffset(8, 5)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 10
    lbl.TextColor3 = THEME.textSecondary
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = labelText
    lbl.Parent = card

    local num = Instance_new("TextLabel")
    num.Size = UDim2_fromOffset(92, 14)
    num.Position = UDim2_fromOffset(68, 5)
    num.BackgroundTransparency = 1
    num.Font = Enum.Font.GothamSemibold
    num.TextSize = 10
    num.TextColor3 = THEME.textPrimary
    num.TextXAlignment = Enum.TextXAlignment.Right
    num.Text = "0"
    num.Parent = card

    local trackBg = Instance_new("Frame")
    trackBg.Size = UDim2_fromOffset(152, 3)
    trackBg.Position = UDim2_fromOffset(8, 24)
    trackBg.BackgroundColor3 = THEME.bgRecessed
    trackBg.BorderSizePixel = 0
    trackBg.Parent = card
    addCorner(trackBg, 2)

    local fill = Instance_new("Frame")
    fill.Size = UDim2_new(0, 0, 1, 0)
    fill.BackgroundColor3 = fillColor
    fill.BorderSizePixel = 0
    fill.Parent = trackBg
    addCorner(fill, 2)

    return { num = num, fill = fill }
end

local pityYuta = makePityCell(PAD_X,       "Yuta Pity", THEME.accentBorder)
local pityGeto = makePityCell(PAD_X + 174, "Geto Pity", THEME.pitySecondary)

-- 3) Stop targets
local targetTitle = Instance_new("TextLabel")
targetTitle.Size = UDim2_fromOffset(180, 14)
targetTitle.Position = UDim2_fromOffset(PAD_X, 134)
targetTitle.BackgroundTransparency = 1
targetTitle.Font = Enum.Font.GothamSemibold
targetTitle.TextSize = 11
targetTitle.TextColor3 = THEME.textSecondary
targetTitle.TextXAlignment = Enum.TextXAlignment.Left
targetTitle.Text = "Stop Targets"
targetTitle.Parent = body

local targetCountLbl = Instance_new("TextLabel")
targetCountLbl.Size = UDim2_fromOffset(150, 14)
targetCountLbl.Position = UDim2_fromOffset(WIN_W - PAD_X - 150, 134)
targetCountLbl.BackgroundTransparency = 1
targetCountLbl.Font = Enum.Font.GothamMedium
targetCountLbl.TextSize = 10
targetCountLbl.TextColor3 = THEME.textMuted
targetCountLbl.TextXAlignment = Enum.TextXAlignment.Right
targetCountLbl.Text = "1 selected"
targetCountLbl.Parent = body

local targetBtns = {}
local function makeTargetChip(key, label, tag, x, y, w, h)
    local b = Instance_new("TextButton")
    b.Size = UDim2_fromOffset(w, h)
    b.Position = UDim2_fromOffset(x, y)
    b.BackgroundColor3 = THEME.bgSurface
    b.AutoButtonColor = false
    b.BorderSizePixel = 0
    b.Text = ""
    b.Parent = body
    addCorner(b, 6)
    local st = addStroke(b, THEME.borderSubtle, 1)

    local dot = Instance_new("Frame")
    dot.Size = UDim2_fromOffset(7, 7)
    dot.AnchorPoint = Vector2_new(0, 0.5)
    dot.Position = UDim2_new(0, 9, 0.5, 0)
    dot.BackgroundColor3 = THEME.bgRecessed
    dot.BorderSizePixel = 0
    dot.Parent = b
    addCorner(dot, 2)
    local dotStroke = addStroke(dot, THEME.borderDefault, 1)

    local rightReserve = tag and 36 or 6
    local lbl = Instance_new("TextLabel")
    lbl.Size = UDim2_new(1, -(22 + rightReserve), 1, 0)
    lbl.Position = UDim2_fromOffset(22, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 11
    lbl.TextColor3 = THEME.textSecondary
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.Text = label
    lbl.Parent = b

    local tagLbl = nil
    if tag then
        tagLbl = Instance_new("TextLabel")
        tagLbl.Size = UDim2_fromOffset(30, h)
        tagLbl.AnchorPoint = Vector2_new(1, 0)
        tagLbl.Position = UDim2_new(1, -7, 0, 0)
        tagLbl.BackgroundTransparency = 1
        tagLbl.Font = Enum.Font.GothamMedium
        tagLbl.TextSize = 9
        tagLbl.TextColor3 = THEME.textMuted
        tagLbl.TextXAlignment = Enum.TextXAlignment.Right
        tagLbl.Text = tag
        tagLbl.Parent = b
    end

    local hKey = "target_" .. key
    bindHover(b, hKey)
    targetBtns[key] = {
        btn       = b,
        stroke    = st,
        dot       = dot,
        dotStroke = dotStroke,
        lbl       = lbl,
        tagLbl    = tagLbl,
        hKey      = hKey,
    }

    trackConn(b.Activated:Connect(function()
        state.targets[key] = not state.targets[key]
        if not state.openerBusy then
            local d = getProfileData()
            local inv = d and d.Inventory
            if type(inv) == "table" and type(inv.Units) == "table" then
                state.baselineTargetCount = countMatchingTargetsInUnits(inv.Units)
            end
        end
        saveConfig()
        if refreshGui then pcall(refreshGui) end
    end))
end

makeTargetChip("shinyYuta",   "Shiny Yuta",    "EXCL", PAD_X,       153, 168, 26)
makeTargetChip("shinyGeto",   "Shiny Geto",    "SEC",  PAD_X + 174, 153, 168, 26)
makeTargetChip("shinyMythic", "Shiny Mythics", nil,    PAD_X,       185, 110, 26)
makeTargetChip("normalYuta",  "Yuta",          nil,    PAD_X + 116, 185, 110, 26)
makeTargetChip("normalGeto",  "Geto",          nil,    PAD_X + 232, 185, 110, 26)

-- 4) Segmented currency selector + Boost Potions switch
local modeTrack = Instance_new("Frame")
modeTrack.Size = UDim2_fromOffset(INNER_W, 26)
modeTrack.Position = UDim2_fromOffset(PAD_X, 223)
modeTrack.BackgroundColor3 = THEME.bgRecessed
modeTrack.BorderSizePixel = 0
modeTrack.Parent = body
addCorner(modeTrack, 6)
addStroke(modeTrack, THEME.borderSubtle, 1)

local modeBtns = {}
local modes = {
    { key = "All",      label = "Coins + Caps",  x = 2,   w = 112 },
    { key = "Coins",    label = "Coins Only",    x = 116, w = 110 },
    { key = "Capsules", label = "Capsules Only", x = 228, w = 112 },
}
for i = 1, #modes do
    local m = modes[i]
    local b = Instance_new("TextButton")
    b.Size = UDim2_fromOffset(m.w, 22)
    b.Position = UDim2_fromOffset(m.x, 2)
    b.BackgroundColor3 = THEME.bgElevated
    b.BackgroundTransparency = 1
    b.AutoButtonColor = false
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 11
    b.TextColor3 = THEME.textMuted
    b.Text = m.label
    b.Parent = modeTrack
    addCorner(b, 4)
    local st = addStroke(b, THEME.borderDefault, 1)
    st.Transparency = 1

    local hKey = "mode_" .. m.key
    bindHover(b, hKey)
    modeBtns[m.key] = { btn = b, stroke = st, hKey = hKey }

    trackConn(b.Activated:Connect(function()
        if not state.running then
            state.mode = m.key
            saveConfig()
            if refreshGui then pcall(refreshGui) end
        end
    end))
end

local shinyPotBtn = Instance_new("TextButton")
shinyPotBtn.Size = UDim2_fromOffset(INNER_W, 28)
shinyPotBtn.Position = UDim2_fromOffset(PAD_X, 255)
shinyPotBtn.BackgroundColor3 = THEME.bgSurface
shinyPotBtn.AutoButtonColor = false
shinyPotBtn.BorderSizePixel = 0
shinyPotBtn.Text = ""
shinyPotBtn.Parent = body
addCorner(shinyPotBtn, 6)
local shinyPotStroke = addStroke(shinyPotBtn, THEME.borderSubtle, 1)
bindHover(shinyPotBtn, "shinyPot")

local shinyPotTitle = Instance_new("TextLabel")
shinyPotTitle.Size = UDim2_fromOffset(142, 28)
shinyPotTitle.Position = UDim2_fromOffset(10, 0)
shinyPotTitle.BackgroundTransparency = 1
shinyPotTitle.Font = Enum.Font.GothamMedium
shinyPotTitle.TextSize = 11
shinyPotTitle.TextColor3 = THEME.textPrimary
shinyPotTitle.TextXAlignment = Enum.TextXAlignment.Left
shinyPotTitle.Text = "Auto Luck+Shiny Pots"
shinyPotTitle.Parent = shinyPotBtn

local shinyPotMeta = Instance_new("TextLabel")
shinyPotMeta.Size = UDim2_fromOffset(142, 28)
shinyPotMeta.Position = UDim2_fromOffset(154, 0)
shinyPotMeta.BackgroundTransparency = 1
shinyPotMeta.Font = Enum.Font.GothamMedium
shinyPotMeta.TextSize = 10
shinyPotMeta.TextColor3 = THEME.textMuted
shinyPotMeta.TextXAlignment = Enum.TextXAlignment.Right
shinyPotMeta.TextTruncate = Enum.TextTruncate.AtEnd
shinyPotMeta.Text = "—"
shinyPotMeta.Parent = shinyPotBtn

local switchTrack = Instance_new("Frame")
switchTrack.Size = UDim2_fromOffset(28, 16)
switchTrack.AnchorPoint = Vector2_new(1, 0.5)
switchTrack.Position = UDim2_new(1, -10, 0.5, 0)
switchTrack.BackgroundColor3 = THEME.accent
switchTrack.BorderSizePixel = 0
switchTrack.Parent = shinyPotBtn
addCorner(switchTrack, 8)
local switchStroke = addStroke(switchTrack, THEME.borderDefault, 1)

local switchKnob = Instance_new("Frame")
switchKnob.Size = UDim2_fromOffset(12, 12)
switchKnob.AnchorPoint = Vector2_new(0, 0.5)
switchKnob.Position = UDim2_new(0, 14, 0.5, 0)
switchKnob.BackgroundColor3 = THEME.textPrimary
switchKnob.BorderSizePixel = 0
switchKnob.Parent = switchTrack
addCorner(switchKnob, 6)

trackConn(shinyPotBtn.Activated:Connect(function()
    state.autoShinyPotion = not state.autoShinyPotion
    saveConfig()
    if refreshGui then pcall(refreshGui) end
end))

-- 5) Session stats & event feed
local dropCard = Instance_new("Frame")
dropCard.Size = UDim2_fromOffset(INNER_W, 64)
dropCard.Position = UDim2_fromOffset(PAD_X, 293)
dropCard.BackgroundColor3 = THEME.bgRecessed
dropCard.BorderSizePixel = 0
dropCard.Parent = body
addCorner(dropCard, 6)
addStroke(dropCard, THEME.borderSubtle, 1)

local attemptLbl = Instance_new("TextLabel")
attemptLbl.Size = UDim2_fromOffset(104, 20)
attemptLbl.Position = UDim2_fromOffset(8, 0)
attemptLbl.BackgroundTransparency = 1
attemptLbl.Font = Enum.Font.GothamSemibold
attemptLbl.TextSize = 10
attemptLbl.TextColor3 = THEME.textPrimary
attemptLbl.TextXAlignment = Enum.TextXAlignment.Left
attemptLbl.Text = "Attempt #0"
attemptLbl.Parent = dropCard

local statLbl = Instance_new("TextLabel")
statLbl.Size = UDim2_fromOffset(222, 20)
statLbl.Position = UDim2_fromOffset(112, 0)
statLbl.BackgroundTransparency = 1
statLbl.Font = Enum.Font.GothamMedium
statLbl.TextSize = 10
statLbl.TextColor3 = THEME.textSecondary
statLbl.TextXAlignment = Enum.TextXAlignment.Right
statLbl.Text = "Session: 0 (0.0/s) · Total: 0"
statLbl.Parent = dropCard

local logDivider = Instance_new("Frame")
logDivider.Size = UDim2_new(1, 0, 0, 1)
logDivider.Position = UDim2_fromOffset(0, 20)
logDivider.BackgroundColor3 = THEME.borderSubtle
logDivider.BorderSizePixel = 0
logDivider.Parent = dropCard

local logLbl = Instance_new("TextLabel")
logLbl.Size = UDim2_new(1, -16, 0, 38)
logLbl.Position = UDim2_fromOffset(8, 23)
logLbl.BackgroundTransparency = 1
logLbl.Font = Enum.Font.Code
logLbl.TextSize = 10
logLbl.LineHeight = 1.15
logLbl.TextColor3 = THEME.textMuted
logLbl.TextXAlignment = Enum.TextXAlignment.Left
logLbl.TextYAlignment = Enum.TextYAlignment.Top
logLbl.TextWrapped = true
logLbl.Text = "Idle · autoexec resume ready"
logLbl.Parent = dropCard

-- 6) Live status line & action controls
local statusLbl = Instance_new("TextLabel")
statusLbl.Size = UDim2_fromOffset(INNER_W, 15)
statusLbl.Position = UDim2_fromOffset(PAD_X, 363)
statusLbl.BackgroundTransparency = 1
statusLbl.Font = Enum.Font.GothamMedium
statusLbl.TextSize = 11
statusLbl.TextColor3 = state.statusColor
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
statusLbl.Text = state.statusText
statusLbl.Parent = body

local startBtn = Instance_new("TextButton")
startBtn.Size = UDim2_fromOffset(INNER_W, 32)
startBtn.Position = UDim2_fromOffset(PAD_X, 382)
startBtn.BackgroundColor3 = THEME.accent
startBtn.AutoButtonColor = false
startBtn.BorderSizePixel = 0
startBtn.Font = Enum.Font.GothamBold
startBtn.TextSize = 12
startBtn.TextColor3 = THEME.textPrimary
startBtn.Text = "Start Auto-Roll"
startBtn.Parent = body
addCorner(startBtn, 6)
local startStroke = addStroke(startBtn, THEME.accentBorder, 1)
bindHover(startBtn, "start")

trackConn(startBtn.Activated:Connect(function()
    if state.running or state.loopActive then
        stopAutoLoopByUser("Auto-roll stopped")
    elseif not state.openerBusy then
        state.running = true
        task_spawn(runHunterCycle, false)
    end
    if refreshGui then pcall(refreshGui) end
end))

local function makeSecondaryActionBtn(x, labelText, keyText, hKey)
    local b = Instance_new("TextButton")
    b.Size = UDim2_fromOffset(168, 26)
    b.Position = UDim2_fromOffset(x, 420)
    b.BackgroundColor3 = THEME.bgSurface
    b.AutoButtonColor = false
    b.BorderSizePixel = 0
    b.Text = ""
    b.Parent = body
    addCorner(b, 6)
    local st = addStroke(b, THEME.borderDefault, 1)
    bindHover(b, hKey)

    local lbl = Instance_new("TextLabel")
    lbl.Size = UDim2_new(1, -38, 1, 0)
    lbl.Position = UDim2_fromOffset(9, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 11
    lbl.TextColor3 = THEME.textPrimary
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = labelText
    lbl.Parent = b

    local cap = Instance_new("TextLabel")
    cap.Size = UDim2_fromOffset(22, 16)
    cap.AnchorPoint = Vector2_new(1, 0.5)
    cap.Position = UDim2_new(1, -6, 0.5, 0)
    cap.BackgroundColor3 = THEME.bgRecessed
    cap.BorderSizePixel = 0
    cap.Font = Enum.Font.GothamSemibold
    cap.TextSize = 9
    cap.TextColor3 = THEME.textMuted
    cap.Text = keyText
    cap.Parent = b
    addCorner(cap, 4)
    addStroke(cap, THEME.borderSubtle, 1)

    return { btn = b, stroke = st, lbl = lbl }
end

local actSaveRejoin  = makeSecondaryActionBtn(PAD_X,       "Commit & Rejoin", "F7", "saveRejoin")
local actRollbackNow = makeSecondaryActionBtn(PAD_X + 174, "Rollback Now",    "F8", "rollbackNow")

trackConn(actSaveRejoin.btn.Activated:Connect(function()
    task_spawn(executeSaveAndRejoin)
end))
trackConn(actRollbackNow.btn.Activated:Connect(function()
    task_spawn(executeRollbackLeave)
end))

--==============================================================================
-- 7. LIVE HUD REFRESH, FAST-BOOT SNAPSHOT POLLER, HOTKEYS & CLEANUP
--==============================================================================
refreshGui = function()
    if not state.alive then return end
    snapshotBaselineIfClean()
    local prof = getLocalProfile()
    local poisoned = hasProfilePoisonFast(getProfileData())
    local isActive = (state.running or state.loopActive)

    local dotCol = poisoned and THEME.armedDot or THEME.safeDot
    applyStyle(headerDot, { BackgroundColor3 = dotCol })
    applyStyle(mainStroke, { Color = poisoned and THEME.armedWinBorder or THEME.accentBorder })

    if collapsed then
        setProp(headerSummaryLbl, "Text", string_format("#%d · %s", state.attemptCount, poisoned and "LOCKED" or "SAVING"))
        setProp(headerSummaryLbl, "TextColor3", poisoned and THEME.armedText or THEME.textMuted)
    else
        setProp(headerSummaryLbl, "Text", isActive and "ACTIVE" or "")
        setProp(headerSummaryLbl, "TextColor3", THEME.accentText)
    end

    applyStyle(tutBtn, {
        BackgroundColor3 = hovered.tut and THEME.bgSurfaceHover or THEME.bgSurface,
        TextColor3       = hovered.tut and THEME.textPrimary or THEME.textSecondary,
    })
    applyStyle(tutStroke, { Color = hovered.tut and THEME.borderHover or THEME.borderSubtle })

    applyStyle(miniBtn, { BackgroundColor3 = hovered.mini and THEME.bgSurfaceHover or THEME.bgSurface })
    applyStyle(miniStroke, { Color = hovered.mini and THEME.borderHover or THEME.borderSubtle })
    local miniFg = hovered.mini and THEME.textPrimary or THEME.textSecondary
    setProp(miniBarH, "BackgroundColor3", miniFg)
    setProp(miniBarV, "BackgroundColor3", miniFg)

    applyStyle(closeBtn, { BackgroundColor3 = hovered.close and THEME.dangerSoftBg or THEME.bgSurface })
    applyStyle(closeStroke, { Color = hovered.close and THEME.dangerSoftBorder or THEME.borderSubtle })
    local closeFg = hovered.close and THEME.dangerText or THEME.textSecondary
    setProp(closeBarA, "BackgroundColor3", closeFg)
    setProp(closeBarB, "BackgroundColor3", closeFg)

    if poisoned then
        applyStyle(lockBanner, { BackgroundColor3 = THEME.armedBg })
        applyStyle(lockBannerStroke, { Color = THEME.armedBorder })
        applyStyle(lockDot, { BackgroundColor3 = THEME.armedDot })
        setProp(lockLbl, "Text", "Save blocked · rollback armed")
        setProp(lockLbl, "TextColor3", THEME.armedText)
        setProp(lockToggleBtn, "Text", "Save · F6")
    else
        applyStyle(lockBanner, { BackgroundColor3 = THEME.safeBg })
        applyStyle(lockBannerStroke, { Color = THEME.safeBorder })
        applyStyle(lockDot, { BackgroundColor3 = THEME.safeDot })
        setProp(lockLbl, "Text", "Server save active")
        setProp(lockLbl, "TextColor3", THEME.safeText)
        setProp(lockToggleBtn, "Text", "Lock · F6")
    end
    applyStyle(lockToggleBtn, {
        BackgroundColor3 = hovered.lockToggle and THEME.bgSurfaceHover or THEME.bgSurface,
    })
    applyStyle(lockToggleStroke, {
        Color = hovered.lockToggle and THEME.borderHover or THEME.borderDefault,
    })

    local coins, caps, _, uCnt, maxS = getJjkBalance(prof)
    local yPity, gPity = getJjkPity(prof)
    local megaL, shinyL = getActiveBoosts(prof)
    local spCount, _, canBrewSp = getShinyPotionInfo()

    local coinPullEquiv = math_floor(coins / 200)
    setProp(cellCoins.val, "Text", fmtNum(coins))
    setProp(cellCoins.sub, "Text", coinPullEquiv > 0 and (fmtNum(coinPullEquiv) .. "x") or "")

    setProp(cellCaps.val, "Text", fmtNum(caps))

    local freeSlots = math_max(0, maxS - uCnt)
    setProp(cellSlots.val, "Text", string_format("%d/%d", uCnt, maxS))
    setProp(cellSlots.val, "TextColor3", (freeSlots < 10) and THEME.armedText or THEME.textPrimary)

    if megaL > 0 and shinyL > 0 then
        setProp(cellBoost.val, "Text", "2x + Shiny")
        setProp(cellBoost.val, "TextColor3", THEME.safeText)
        setProp(cellBoost.sub, "Text", fmtTimer(math_min(megaL, shinyL)))
    elseif shinyL > 0 then
        setProp(cellBoost.val, "Text", "Shiny")
        setProp(cellBoost.val, "TextColor3", THEME.safeText)
        setProp(cellBoost.sub, "Text", fmtTimer(shinyL))
    elseif megaL > 0 then
        setProp(cellBoost.val, "Text", "2x Luck")
        setProp(cellBoost.val, "TextColor3", THEME.safeText)
        setProp(cellBoost.sub, "Text", fmtTimer(megaL))
    else
        setProp(cellBoost.val, "Text", "None")
        setProp(cellBoost.val, "TextColor3", THEME.textMuted)
        setProp(cellBoost.sub, "Text", "")
    end

    setProp(pityYuta.num, "Text", string_format("%s / 50k", fmtNum(yPity)))
    applyStyle(pityYuta.fill, { Size = UDim2_new(math_clamp(yPity / 50000, 0, 1), 0, 1, 0) })

    setProp(pityGeto.num, "Text", string_format("%s / 20k", fmtNum(gPity)))
    applyStyle(pityGeto.fill, { Size = UDim2_new(math_clamp(gPity / 20000, 0, 1), 0, 1, 0) })

    local activeTargets = 0
    for key, info in pairs(targetBtns) do
        local on = (state.targets[key] == true)
        local isHov = hovered[info.hKey]
        if on then
            activeTargets = activeTargets + 1
            applyStyle(info.btn, { BackgroundColor3 = isHov and THEME.accentSoftHover or THEME.accentSoftBg })
            applyStyle(info.stroke, { Color = THEME.accentSoftBorder })
            applyStyle(info.dot, { BackgroundColor3 = THEME.accentBorder })
            applyStyle(info.dotStroke, { Color = THEME.accentBorder, Transparency = 1 })
            setProp(info.lbl, "TextColor3", THEME.accentText)
            if info.tagLbl then setProp(info.tagLbl, "TextColor3", THEME.pitySecondary) end
        else
            applyStyle(info.btn, { BackgroundColor3 = isHov and THEME.bgSurfaceHover or THEME.bgSurface })
            applyStyle(info.stroke, { Color = isHov and THEME.borderHover or THEME.borderSubtle })
            applyStyle(info.dot, { BackgroundColor3 = THEME.bgRecessed })
            applyStyle(info.dotStroke, { Color = THEME.borderDefault, Transparency = 0 })
            setProp(info.lbl, "TextColor3", isHov and THEME.textPrimary or THEME.textSecondary)
            if info.tagLbl then setProp(info.tagLbl, "TextColor3", THEME.textMuted) end
        end
    end
    if activeTargets == 0 then
        setProp(targetCountLbl, "Text", "none selected")
        setProp(targetCountLbl, "TextColor3", STATUS_TONE.err)
    else
        setProp(targetCountLbl, "Text", string_format("%d selected", activeTargets))
        setProp(targetCountLbl, "TextColor3", THEME.textMuted)
    end

    for i = 1, #modes do
        local m = modes[i]
        local item = modeBtns[m.key]
        local act = (state.mode == m.key)
        local isHov = hovered[item.hKey] and (not state.running)
        if act then
            applyStyle(item.btn, {
                BackgroundColor3       = THEME.bgElevated,
                BackgroundTransparency = 0,
                TextColor3             = THEME.textPrimary,
            })
            setProp(item.btn, "Font", Enum.Font.GothamSemibold)
            setProp(item.stroke, "Transparency", 0)
        else
            applyStyle(item.btn, {
                BackgroundTransparency = 1,
                TextColor3             = isHov and THEME.textSecondary or THEME.textMuted,
            })
            setProp(item.btn, "Font", Enum.Font.GothamMedium)
            setProp(item.stroke, "Transparency", 1)
        end
    end

    local potStockNote = (shinyL > 15) and ("Active · " .. fmtTimer(shinyL))
        or (spCount > 0 and string_format("%d in bag", spCount)
        or (canBrewSp and "Brew ready" or "0 in bag"))

    setProp(shinyPotMeta, "Text", state.autoShinyPotion and potStockNote or ("Off · " .. potStockNote))
    setProp(shinyPotMeta, "TextColor3", (state.autoShinyPotion and shinyL > 15) and THEME.safeText
        or (state.autoShinyPotion and THEME.textSecondary or THEME.textMuted))
    setProp(shinyPotTitle, "TextColor3", state.autoShinyPotion and THEME.textPrimary or THEME.textSecondary)

    applyStyle(shinyPotBtn, {
        BackgroundColor3 = hovered.shinyPot and THEME.bgSurfaceHover or THEME.bgSurface,
    })
    applyStyle(shinyPotStroke, {
        Color = hovered.shinyPot and THEME.borderHover or THEME.borderSubtle,
    })
    if state.autoShinyPotion then
        applyStyle(switchTrack, { BackgroundColor3 = THEME.accent })
        applyStyle(switchStroke, { Color = THEME.accentBorder, Transparency = 1 })
        applyStyle(switchKnob, {
            Position         = UDim2_new(0, 14, 0.5, 0),
            BackgroundColor3 = THEME.textPrimary,
        })
    else
        applyStyle(switchTrack, { BackgroundColor3 = THEME.bgRecessed })
        applyStyle(switchStroke, { Color = THEME.borderDefault, Transparency = 0 })
        applyStyle(switchKnob, {
            Position         = UDim2_new(0, 2, 0.5, 0),
            BackgroundColor3 = THEME.textMuted,
        })
    end

    local total = state.coinPulls + state.capPulls
    local rate = 0
    if state.startedAt > 0 and total > 0 then
        rate = total / math_max(1, os_clock() - state.startedAt)
    end
    setProp(attemptLbl, "Text", string_format("Attempt #%d", state.attemptCount))
    setProp(statLbl, "Text", string_format("Session: %s (%.1f/s) · Total: %s", fmtNum(total), rate, fmtNum(state.totalHuntPulls)))

    if #state.dropLog > 0 then
        setProp(logLbl, "Text", table_concat(state.dropLog, "\n"))
        setProp(logLbl, "TextColor3", THEME.textSecondary)
    elseif state.lastWinText ~= "" and not state.loopActive then
        setProp(logLbl, "Text", state.lastWinText)
        setProp(logLbl, "TextColor3", THEME.safeText)
    elseif isActive then
        setProp(logLbl, "Text", "Loop active · " .. CFG.kUserConfigFile)
        setProp(logLbl, "TextColor3", THEME.textSecondary)
    else
        setProp(logLbl, "Text", "Idle · autoexec resume ready")
        setProp(logLbl, "TextColor3", THEME.textMuted)
    end

    setProp(statusLbl, "Text", state.statusText)
    setProp(statusLbl, "TextColor3", state.statusColor)

    if isActive then
        setProp(startBtn, "Text", "Stop Auto-Roll")
        applyStyle(startBtn, { BackgroundColor3 = hovered.start and THEME.dangerHover or THEME.danger })
        applyStyle(startStroke, { Color = THEME.dangerBorder })
    else
        setProp(startBtn, "Text", "Start Auto-Roll")
        applyStyle(startBtn, { BackgroundColor3 = hovered.start and THEME.accentHover or THEME.accent })
        applyStyle(startStroke, { Color = THEME.accentBorder })
    end

    applyStyle(actSaveRejoin.btn, {
        BackgroundColor3 = hovered.saveRejoin and THEME.bgSurfaceHover or THEME.bgSurface,
    })
    applyStyle(actSaveRejoin.stroke, {
        Color = hovered.saveRejoin and THEME.borderHover or THEME.borderDefault,
    })

    applyStyle(actRollbackNow.btn, {
        BackgroundColor3 = hovered.rollbackNow and THEME.dangerSoftBg or THEME.bgSurface,
    })
    applyStyle(actRollbackNow.stroke, {
        Color = hovered.rollbackNow and THEME.dangerSoftBorder or THEME.borderDefault,
    })
    setProp(actRollbackNow.lbl, "TextColor3", hovered.rollbackNow and THEME.dangerText or THEME.textPrimary)
end

-- Fast-Boot Profile Snapshot Poller + Server Replication Listeners + Autoexec Resume
task_spawn(function()
    local events = ReplicatedStorage:FindFirstChild("Events") or ReplicatedStorage:WaitForChild("Events", 30)
    if not (state.alive and events) then return end

    local uiComm = events:FindFirstChild("UiCommunication")
    if uiComm and uiComm.ClassName == "RemoteEvent" then
        trackConn(uiComm.OnClientEvent:Connect(function(method)
            if method == "Summon/UnitSummoned" then
                state.replySeq = state.replySeq + 1
                wakeSummonWaiter()
            end
        end))
    end

    local dataFieldEv = events:FindFirstChild("DataAPIReplicatorField")
    if dataFieldEv and dataFieldEv.ClassName == "RemoteEvent" then
        trackConn(dataFieldEv.OnClientEvent:Connect(function(field)
            if field == "Currencies" or field == "Inventory" then
                wakeSummonWaiter()
            elseif field == "Settings" then
                task_defer(refreshGui)
            end
        end))
    end

    local dataDirEv = events:FindFirstChild("DataAPIReplicatorDirectory")
    if dataDirEv and dataDirEv.ClassName == "RemoteEvent" then
        trackConn(dataDirEv.OnClientEvent:Connect(function(dir)
            if type(dir) == "string" and string_find(dir, "Settings", 1, true) == 1 then
                task_defer(refreshGui)
            end
        end))
    end

    -- Fast-Boot __PROFILE_SNAPSHOT_V2 poller (safe identity-2 handoff, zero 72% hang!)
    local dataAllEv = events:FindFirstChild("DataAPIReplicatorAll")
    local lastPing = os_clock()
    local bootDeadline = os_clock() + 45
    while state.alive and not isPreloaderProfileReady() and os_clock() < bootDeadline do
        local reqCount = tonumber(LocalPlayer:GetAttribute("Startup_ProfileRequests")) or 0
        if dataAllEv and reqCount >= 1 and (os_clock() - lastPing >= CFG.kSnapshotPollSec) then
            lastPing = os_clock()
            pcall(dataAllEv.FireServer, dataAllEv, "__PROFILE_SNAPSHOT_V2", reqCount)
        end
        task_wait(0.08)
    end
    if not state.alive then return end

    if state.loopActive then
        state.running = true
        setStatus("Auto-resume · waiting for profile load...", STATUS_TONE.active)
        while state.alive and state.loopActive and state.running and os_clock() < bootDeadline do
            local isLobbyVal = ReplicatedStorage:FindFirstChild("IsLobby")
            if isLobbyVal and isLobbyVal.Value == false then
                state.running = false
                setStatus("Paused in match (will resume in Lobby)", STATUS_TONE.warn)
                if refreshGui then pcall(refreshGui) end
                return
            end
            local d = getProfileData()
            if type(d) == "table" and type(d.Inventory) == "table" and type(d.Inventory.Units) == "table"
                and type(d.Currencies) == "table" and type(d.Settings) == "table" then
                task_wait(0.8)
                if state.alive and state.loopActive and state.running and not state.openerBusy then
                    runHunterCycle(true)
                end
                return
            end
            task_wait(0.15)
        end
        if state.alive and state.loopActive and state.running then
            setStatus("Profile load timed out (45s) · switching lobby...", STATUS_TONE.warn)
            task_wait(2)
            if state.alive and state.loopActive then
                reliableTeleportToLobby(false)
            end
        end
    end
end)

local cleanup
trackConn(UserInputService.InputBegan:Connect(function(inp, gp)
    if UserInputService:GetFocusedTextBox() then return end
    if gp and inp.KeyCode ~= CFG.kMenuKey then return end

    if inp.KeyCode == CFG.kMenuKey then
        sg.Enabled = not sg.Enabled
    elseif inp.KeyCode == CFG.kArmToggleKey then
        task_spawn(function()
            if hasProfilePoisonFast(getProfileData()) then
                disarmAndCommit()
                setStatus("Save-lock cleared · server saving active", STATUS_TONE.ok)
            else
                if armRollback() then
                    setStatus("Save-lock armed · spending will not save", STATUS_TONE.warn)
                end
            end
        end)
    elseif inp.KeyCode == CFG.kCommitRejoinKey then
        task_spawn(executeSaveAndRejoin)
    elseif inp.KeyCode == CFG.kRollbackExitKey then
        task_spawn(executeRollbackLeave)
    elseif inp.KeyCode == CFG.kUnloadKey then
        if cleanup then task_spawn(cleanup, false) end
    end
end))

cleanup = function(preservePoisonOnReload)
    if not state.alive then return end
    state.alive = false
    state.running = false
    wakeSummonWaiter()
    if not preservePoisonOnReload then
        state.loopActive = false
        saveConfig()
    end

    pcall(function() if restoreSettingsFn then restoreSettingsFn() end end)
    setPopupSuppression(false)
    pcall(LocalPlayer.SetAttribute, LocalPlayer, "Summoning", false)

    if not preservePoisonOnReload and isPreloaderProfileReady() and #scanProfilePoison(getProfileData()) > 0 then
        pcall(disarmAndCommit)
    end

    for i = 1, #conns do
        pcall(conns[i].Disconnect, conns[i])
    end
    table_clear(conns)

    if sg and sg.Parent then pcall(_destroy, sg) end
    env._JJK_ROLLBACK_CLEANUP = nil
end

env._JJK_ROLLBACK_CLEANUP = cleanup
trackConn(closeBtn.Activated:Connect(function()
    cleanup(false)
end))

refreshGui()
uiBooted = true

task_spawn(function()
    local dt = math_max(0.05, CFG.kTickMs / 1000)
    while state.alive do
        pcall(refreshGui)
        task_wait(dt)
    end
end)
