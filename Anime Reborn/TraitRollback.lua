--!nocheck
--!optimize 2
--==============================================================================
-- Anime Reborn — Trait Auto-Roll + UTF-8 Rollback + Server Hop (v3.0 Unified)
-- Category : Reroll & Save-Lock Automation (Instant <20ms Pooled Fast-Boot UI)
-- Target   : PlaceId 17046374415 (Lobby v7525)
-- Config   : workspace/ar_trait_rollback_<Username>.json
-- Cleanup  : getgenv()._AR_TRAIT_ROLLBACK_CLEANUP()
-- Hotkeys  : [INS] Menu | [F6] Start/Stop | [F7] Commit | [F8] Hop | [END] Exit
--==============================================================================

local type, typeof, tonumber, tostring, pairs, ipairs, pcall, select =
    type, typeof, tonumber, tostring, pairs, ipairs, pcall, select
local math_min, math_max, math_floor, math_random =
    math.min, math.max, math.floor, math.random
local string_format, string_find, string_sub, string_lower, string_upper, string_gsub =
    string.format, string.find, string.sub, string.lower, string.upper, string.gsub
local table_insert, table_remove, table_clear, table_concat, table_sort =
    table.insert, table.remove, table.clear, table.concat, table.sort
local task_wait, task_spawn, task_defer, task_delay, os_clock, os_time =
    task.wait, task.spawn, task.defer, task.delay, os.clock, os.time
local Instance_new, Color3_fromRGB, UDim2_new, UDim2_fromOffset, UDim2_fromScale, UDim_new, Vector2_zero =
    Instance.new, Color3.fromRGB, UDim2.new, UDim2.fromOffset, UDim2.fromScale, UDim.new, Vector2.zero
local utf8_len = utf8.len

local BOOT_T0 = os_clock()

local CFG = {
    kLobbyPlaceId     = 17046374415,
    kMenuKey          = Enum.KeyCode.Insert,
    kStartStopKey     = Enum.KeyCode.F6,
    kCommitKey        = Enum.KeyCode.F7,
    kRollbackHopKey   = Enum.KeyCode.F8,
    kUnloadKey        = Enum.KeyCode.End,
    kPoisonKey        = "rb\255\192\128",
    kAltPoisonKey     = "\xF4\x90\x80\x80",
    kValidKeyCode     = "G",
    kFastCooldown     = 0.1,  -- 3x max server reroll speed (RerollSpeed.Constants)
    kVerifyTimeout    = 4.0,
    kDefaultRollsN    = 50,
    kHopResumeDelay   = 0.5,  -- fast resume once Profile.Data arrives
    kSnapshotPollSec  = 0.45, -- replaces game's sluggish 3.0s snapshot retry gap
    kHopLeaseSec      = 180,
    kTeleportWatchSec = 14.0,
    kRunnerFile       = "ar_trait_rollback_run.luau",
    kRunnerFiles      = {
        "ar_trait_rollback_run.luau",
        "ar_trait_rollback.lua",
        "TraitRollback.lua",
    },
    kGithubRawUrl     = "https://raw.githubusercontent.com/altpoloska/RobloxScripts/main/Anime%20Reborn/TraitRollback.lua",
}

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
    or (type(syn) == "table" and syn.set_thread_identity)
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

elevate()
local EARLY_HUI = nil
if type(_gethui) == "function" then
    local ok, h = pcall(_gethui)
    if ok and typeof(h) == "Instance" then
        EARLY_HUI = h
    end
end

local isHopResume = (env._AR_TRAIT_HOP_RESUME == true)
env._AR_TRAIT_HOP_RESUME = nil

if type(env._AR_TRAIT_ROLLBACK_CLEANUP) == "function" then
    pcall(env._AR_TRAIT_ROLLBACK_CLEANUP, true)
end
if type(env._AR_ROLLBACK_CLEANUP) == "function" then
    pcall(env._AR_ROLLBACK_CLEANUP)
end

local Players           = svc("Players")
local ReplicatedStorage = svc("ReplicatedStorage")
local TeleportService   = svc("TeleportService")
local UserInputService  = svc("UserInputService")
local HttpService       = svc("HttpService")
local VirtualUser       = svc("VirtualUser")
local CoreGui           = svc("CoreGui")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    task_wait(0.05)
    LocalPlayer = Players.LocalPlayer
end

-- Zero-poll coroutine identity-2 execution helper (0-frame overhead on non-yielding calls!)
local function isolatedCall(fn, a1, a2, a3)
    local caller = coroutine.running()
    local finished = false
    local okRes, valRes = false, nil

    task_spawn(function()
        if type(_setid) == "function" then
            pcall(_setid, 2)
        end
        local ok, res = pcall(fn, a1, a2, a3)
        if not finished then
            finished = true
            okRes, valRes = ok, res
            if coroutine.status(caller) == "suspended" then
                task_spawn(caller)
            end
        end
    end)

    if not finished then
        task_delay(15, function()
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

--==============================================================================
-- 1. Instant Static Catalog + Lazy Async Services (0ms startup cost)
--==============================================================================
local Services = {
    Ready             = false,
    Events            = nil,
    Libs              = nil,
    SettingsEvent     = nil,
    UnitFunctions     = nil,
    ProfileClass      = nil,
    ClientSettingsRef = nil,
    RegistryAPI       = nil,
    TraitRules        = nil,
    PrefetchedHopJobs = nil,
    PrefetchAt        = 0,
}

local function deepClone(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, val in pairs(v) do
        out[deepClone(k)] = deepClone(val)
    end
    return out
end

local function getProfileData()
    local pc = Services.ProfileClass
    return pc and pc.Profile and pc.Profile.Data or nil
end

-- O(1) Fast Poison Detector for 10Hz Roll Loop & 20Hz UI Refresh (zero string allocations!)
local function hasAnyInvalidUtf8(val)
    local tv = type(val)
    if tv == "string" then
        return utf8_len(val) == nil
    elseif tv == "table" then
        for k, v in pairs(val) do
            if type(k) == "string" and utf8_len(k) == nil then
                return true
            end
            if hasAnyInvalidUtf8(v) then
                return true
            end
        end
    end
    return false
end

local function hasProfilePoisonFast(rootTbl)
    if type(rootTbl) ~= "table" then return false end
    local st = rootTbl.Settings
    local kb = type(st) == "table" and st.Keybinds or nil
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
    return false
end

-- Exhaustive recursive diagnostic scanner (used for disarm/commit safety verification)
local function scanProfilePoison(rootTbl)
    local hits = {}
    local function walk(val, path)
        local tv = typeof(val)
        if tv == "string" then
            if utf8_len(val) == nil then
                table_insert(hits, path .. " (val#" .. #val .. ")")
            end
        elseif tv == "table" then
            for k, v in pairs(val) do
                local badK = (type(k) == "string" and utf8_len(k) == nil)
                local label = badK and "<BAD_UTF8_KEY>" or tostring(k)
                if badK then
                    table_insert(hits, path .. "[" .. label .. "]")
                end
                walk(v, path .. "/" .. label)
            end
        end
    end
    if type(rootTbl) == "table" then
        walk(rootTbl, "Data")
    end
    return hits
end

local RARITY_COLORS = {
    Exclusive = Color3_fromRGB(255, 95, 165),
    Secret    = Color3_fromRGB(244, 63, 94),
    Mythical  = Color3_fromRGB(192, 132, 252),
    Legendary = Color3_fromRGB(250, 204, 21),
    Epic      = Color3_fromRGB(56, 189, 248),
    Rare      = Color3_fromRGB(74, 222, 128),
    Common    = Color3_fromRGB(148, 163, 184),
}

local RARITY_RANK = {
    Exclusive = 1,
    Secret    = 2,
    Mythical  = 3,
    Legendary = 4,
    Epic      = 5,
    Rare      = 6,
    Common    = 7,
}

local function rarityColor(r)
    return RARITY_COLORS[tostring(r or "")] or RARITY_COLORS.Common
end

local TraitCatalog = {}
local TraitById    = {}

local function sortTraitCatalog()
    table_sort(TraitCatalog, function(a, b)
        local ra = RARITY_RANK[a.rarity] or 99
        local rb = RARITY_RANK[b.rarity] or 99
        if ra ~= rb then return ra < rb end
        if a.chance ~= b.chance then return a.chance < b.chance end
        return a.display < b.display
    end)
end

do
    local seed = {
        { id = "Miracle A", group = "Miracle",   display = "Miracle I",   rarity = "Secret",    chance = 0.025 },
        { id = "Miracle B", group = "Miracle",   display = "Miracle II",  rarity = "Secret",    chance = 0.025 },
        { id = "Miracle C", group = "Miracle",   display = "Miracle III", rarity = "Secret",    chance = 0.025 },
        { id = "Miracle D", group = "Miracle",   display = "Miracle IV",  rarity = "Secret",    chance = 0.025 },
        { id = "Paladin",   group = "Paladin",   display = "Paladin",     rarity = "Secret",    chance = 0.2 },
        { id = "Jackpot",   group = "Jackpot",   display = "Jackpot",     rarity = "Mythical",  chance = 0.3 },
        { id = "Demon",     group = "Demon",     display = "Demon",       rarity = "Mythical",  chance = 0.4 },
        { id = "Ethereal",  group = "Ethereal",  display = "Ethereal",    rarity = "Mythical",  chance = 0.5 },
        { id = "Heavenly",  group = "Heavenly",  display = "Heavenly",    rarity = "Mythical",  chance = 0.6 },
        { id = "Slayer",    group = "Slayer",    display = "Slayer",      rarity = "Mythical",  chance = 0.7 },
        { id = "Exploder",  group = "Exploder",  display = "Exploder",    rarity = "Legendary", chance = 1.9 },
        { id = "Wealth",    group = "Wealth",    display = "Wealth",      rarity = "Legendary", chance = 1.9 },
        { id = "Archer",    group = "Archer",    display = "Archer",      rarity = "Legendary", chance = 3.9 },
        { id = "Anubis",    group = "Anubis",    display = "Anubis",      rarity = "Legendary", chance = 4.4 },
        { id = "Potential", group = "Potential", display = "Potential",   rarity = "Legendary", chance = 4.4 },
        { id = "Agile3",    group = "Agile3",    display = "Agile III",   rarity = "Epic",      chance = 5.8 },
        { id = "Sniper3",   group = "Sniper3",   display = "Sniper III",  rarity = "Epic",      chance = 5.8 },
        { id = "Warrior3",  group = "Warrior3",  display = "Warrior III", rarity = "Epic",      chance = 5.8 },
        { id = "Agile2",    group = "Agile2",    display = "Agile II",    rarity = "Rare",      chance = 8.1 },
        { id = "Sniper2",   group = "Sniper2",   display = "Sniper II",   rarity = "Rare",      chance = 8.1 },
        { id = "Warrior2",  group = "Warrior2",  display = "Warrior II",  rarity = "Rare",      chance = 8.1 },
        { id = "Agile1",    group = "Agile1",    display = "Agile I",     rarity = "Rare",      chance = 13.0 },
        { id = "Sniper1",   group = "Sniper1",   display = "Sniper I",    rarity = "Rare",      chance = 13.0 },
        { id = "Warrior1",  group = "Warrior1",  display = "Warrior I",   rarity = "Rare",      chance = 13.0 },
    }
    for i = 1, #seed do
        local item = seed[i]
        item.rollable = true
        TraitById[item.id] = item
        TraitCatalog[i] = item
    end
    sortTraitCatalog()
end

local function traitDisplay(traitId)
    if type(traitId) ~= "string" or traitId == "" then
        return "None", "Common"
    end
    local info = TraitById[traitId]
    if info then
        return info.display, info.rarity
    end
    return traitId, "Common"
end

local UnitMetaCache = {}
local function getUnitMeta(unitName)
    if type(unitName) ~= "string" or unitName == "" then
        return { trueName = "Unknown", display = "Unknown", rarity = "Common" }
    end
    local cached = UnitMetaCache[unitName]
    if cached then return cached end

    local meta = { trueName = unitName, display = unitName, rarity = "Common" }
    local regApi = Services.RegistryAPI
    if regApi and type(regApi.Get) == "function" then
        local ok, reg = isolatedCall(regApi.Get, "Units", unitName)
        local c = ok and type(reg) == "table" and (reg.configuration or reg) or nil
        if type(c) == "table" then
            meta.trueName = tostring(c.TrueName or unitName)
            meta.display  = tostring(c.DisplayName or meta.trueName)
            meta.rarity   = tostring(c.Rarity or "Common")
            UnitMetaCache[unitName] = meta
        end
    end
    return meta
end

local function getTraitCrystalCount()
    local data = getProfileData()
    local tc = data and data.Inventory and data.Inventory.Items and data.Inventory.Items.TraitCrystal
    return (tc and tonumber(tc.Count)) or 0
end

local equippedSetBuf = {}
local function getEquippedSet()
    table_clear(equippedSetBuf)
    local data = getProfileData()
    if data and type(data.Slotbar) == "table" then
        for _, slot in pairs(data.Slotbar) do
            if type(slot) == "table" and type(slot.UUID) == "string" and slot.UUID ~= "" then
                equippedSetBuf[slot.UUID] = true
            end
        end
    end
    return equippedSetBuf
end

local function formatUnitLabel(uuid, u, equippedSet)
    if type(u) ~= "table" then return tostring(uuid), "Common", "" end
    local meta = getUnitMeta(u.UnitName)
    local eqTag = (equippedSet and equippedSet[uuid]) and "[EQ] " or ""
    local shinyTag = (u.Shiny == true) and "[SHINY] " or ""
    local namePart = meta.trueName
    if meta.display ~= "" and meta.display ~= meta.trueName then
        namePart = string_format("%s (%s)", meta.trueName, meta.display)
    end
    local trId = (type(u.Traits) == "table" and u.Traits[1]) or ""
    local trName = (trId ~= "") and select(1, traitDisplay(trId)) or "No Trait"
    local shortId = string_sub(tostring(uuid), -4)
    return string_format("%s%s%s [Lv.%d]  •  %s (#%s)", eqTag, shinyTag, namePart, tonumber(u.Level) or 1, trName, shortId), meta.rarity, trId
end

--==============================================================================
-- 2. Per-Username Workspace Config (ar_trait_rollback_<Username>.json)
--==============================================================================
local SAFE_USERNAME = string_gsub(tostring(LocalPlayer.Name), "[^%w_%-]", "_")
local CONFIG_PATH   = string_format("ar_trait_rollback_%s.json", SAFE_USERNAME)

local Config = {
    username          = LocalPlayer.Name,
    userId            = LocalPlayer.UserId,
    unitUUID          = "",
    unitLabel         = "",
    rollsPerHop       = CFG.kDefaultRollsN,
    targetTraits      = {
        ["Miracle A"] = true,
        ["Miracle B"] = true,
        ["Miracle C"] = true,
        ["Miracle D"] = true,
        ["Paladin"]   = true,
    },
    autoLoop          = false,
    autoLoopLease     = 0,
    commitRejoinOnHit = true,
    hopMode           = "SameServer", -- "SameServer" (~2.2s profile load) | "ServerHop" (~21s cross-server lock)
    webhook           = "",
    totalRolled       = 0,
    totalHops         = 0,
    lastHit           = nil,
    recentJobs        = {},
    winPos            = nil,
}

local function saveConfig()
    elevate()
    if type(_writefile) ~= "function" then return false end
    local ok, encoded = pcall(HttpService.JSONEncode, HttpService, Config)
    if not ok or type(encoded) ~= "string" then return false end
    return pcall(_writefile, CONFIG_PATH, encoded)
end

local function loadConfig()
    elevate()
    if type(_isfile) ~= "function" or type(_readfile) ~= "function" then return false end
    local okExists, exists = pcall(_isfile, CONFIG_PATH)
    if not okExists or not exists then
        saveConfig()
        return false
    end
    local okR, raw = pcall(_readfile, CONFIG_PATH)
    if not okR or type(raw) ~= "string" or raw == "" then return false end
    local okJ, dec = pcall(HttpService.JSONDecode, HttpService, raw)
    if not okJ or type(dec) ~= "table" then return false end

    if type(dec.unitUUID) == "string" then Config.unitUUID = dec.unitUUID end
    if type(dec.unitLabel) == "string" then Config.unitLabel = dec.unitLabel end
    if type(dec.rollsPerHop) == "number" then Config.rollsPerHop = math_max(0, math_floor(dec.rollsPerHop)) end
    if type(dec.targetTraits) == "table" then
        local cleanTargets = {}
        for k, v in pairs(dec.targetTraits) do
            if v == true and type(k) == "string" then
                if k == "Miracle" then
                    cleanTargets["Miracle A"] = true
                    cleanTargets["Miracle B"] = true
                    cleanTargets["Miracle C"] = true
                    cleanTargets["Miracle D"] = true
                else
                    cleanTargets[k] = true
                end
            end
        end
        Config.targetTraits = cleanTargets
    end
    if type(dec.commitRejoinOnHit) == "boolean" then Config.commitRejoinOnHit = dec.commitRejoinOnHit end
    if dec.hopMode == "ServerHop" or dec.hopMode == "SameServer" then Config.hopMode = dec.hopMode end
    if type(dec.webhook) == "string" then Config.webhook = dec.webhook end
    if type(dec.totalRolled) == "number" then Config.totalRolled = math_max(0, math_floor(dec.totalRolled)) end
    if type(dec.totalHops) == "number" then Config.totalHops = math_max(0, math_floor(dec.totalHops)) end
    if type(dec.lastHit) == "table" then Config.lastHit = dec.lastHit end
    if type(dec.recentJobs) == "table" then Config.recentJobs = dec.recentJobs end
    if type(dec.winPos) == "table" and #dec.winPos == 4 then Config.winPos = dec.winPos end

    local leaseValid = type(dec.autoLoopLease) == "number" and os_time() <= dec.autoLoopLease
    if dec.autoLoop == true and (isHopResume or leaseValid) then
        Config.autoLoop = true
        Config.autoLoopLease = dec.autoLoopLease or (os_time() + CFG.kHopLeaseSec)
    else
        Config.autoLoop = false
        Config.autoLoopLease = 0
        saveConfig()
    end
    return true
end

loadConfig()

if game.JobId ~= "" then
    local filtered = {}
    for i = 1, #Config.recentJobs do
        local j = Config.recentJobs[i]
        if type(j) == "string" and j ~= game.JobId then
            table_insert(filtered, j)
        end
    end
    table_insert(filtered, 1, game.JobId)
    while #filtered > 10 do
        table_remove(filtered)
    end
    Config.recentJobs = filtered
    saveConfig()
end

--==============================================================================
-- 3. State, UTF-8 Rollback Engine & Hop Pre-Fetcher
--==============================================================================
local State = {
    Alive           = true,
    Running         = false,
    Busy            = false,
    Teleporting     = false,
    Armed           = false,
    ActiveTab       = "ROLL",
    CleanKeybinds   = nil,
    CleanCooldown   = nil,
    SessionRolled   = 0,
    SessionTargetN  = 0,
    LastRolledTrait = "",
    StatusMsg       = "Connecting to server profile...",
    StatusColor     = Color3_fromRGB(56, 189, 248),
    Connections     = {},
    Instances       = {},
}

local function setArmedFlag(flag)
    State.Armed = (flag == true)
    env._AR_ROLLBACK_LOCK_ACTIVE = State.Armed or nil
end

local function addConn(c)
    if c then table_insert(State.Connections, c) end
    return c
end

local _uiCache = setmetatable({}, { __mode = "k" })
local function setProp(inst, prop, val)
    local c = _uiCache[inst]
    if not c then
        c = {}
        _uiCache[inst] = c
    end
    if c[prop] ~= val then
        c[prop] = val
        inst[prop] = val
    end
end

-- Anti-AFK
addConn(LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2_zero)
    end)
end))

local refreshUI, queueRefreshUI, rebuildUnitsList, rebuildTraitsList

local function setStatus(msg, col)
    State.StatusMsg = msg
    if col then State.StatusColor = col end
    if queueRefreshUI then queueRefreshUI() end
end

local function snapshotCleanSettings()
    local data = getProfileData()
    if type(data) ~= "table" or type(data.Settings) ~= "table" then return end
    if State.CleanKeybinds == nil then
        local kb = data.Settings.Keybinds or {}
        local scrubbed = {}
        for k, v in pairs(kb) do
            if (type(k) ~= "string" or utf8_len(k) ~= nil) and (type(v) ~= "string" or utf8_len(v) ~= nil) then
                scrubbed[k] = v
            end
        end
        State.CleanKeybinds = scrubbed
    end
    if State.CleanCooldown == nil then
        local cd = tonumber(data.Settings.TraitRerollCooldown)
        State.CleanCooldown = (cd and cd > 0) and cd or 0.5
    end
end

local function buildSettingsPayload(poisoned, fastRoll)
    local data = getProfileData()
    local cs = Services.ClientSettingsRef
    local base = {}
    if cs then
        for k, v in pairs(cs) do
            if type(v) ~= "function" then
                base[k] = deepClone(v)
            end
        end
    end
    if type(data) == "table" and type(data.Settings) == "table" then
        for k, v in pairs(data.Settings) do
            base[k] = deepClone(v)
        end
    end

    local kb = deepClone(State.CleanKeybinds or {})
    for k in pairs(kb) do
        if type(k) == "string" and utf8_len(k) == nil then
            kb[k] = nil
        end
    end
    if poisoned then
        kb[CFG.kPoisonKey] = CFG.kValidKeyCode
    end
    base.Keybinds = kb

    if fastRoll then
        base.TraitRerollCooldown = CFG.kFastCooldown
    elseif State.CleanCooldown then
        base.TraitRerollCooldown = State.CleanCooldown
    end

    if cs then
        cs.Keybinds = deepClone(kb)
        if base.TraitRerollCooldown then
            cs.TraitRerollCooldown = base.TraitRerollCooldown
        end
    end
    return base
end

local function waitForPoisonState(expectPoisoned, timeoutSec)
    local deadline = os_clock() + (timeoutSec or CFG.kVerifyTimeout)
    while os_clock() < deadline do
        local data = getProfileData()
        if expectPoisoned then
            if hasProfilePoisonFast(data) then
                return true, { "Data/Settings/Keybinds[<BAD_UTF8_KEY>]" }
            end
        else
            if not hasProfilePoisonFast(data) and not hasAnyInvalidUtf8(data) then
                return true, {}
            end
        end
        task_wait(0.04)
    end
    local hits = scanProfilePoison(getProfileData())
    local ok = expectPoisoned and (#hits > 0) or (#hits == 0)
    return ok, hits
end

local function armRollback(fastRoll)
    if not Services.SettingsEvent then return false end
    snapshotCleanSettings()
    setStatus("Arming UTF-8 lock (DataStore Error 104)...", Color3_fromRGB(251, 191, 36))
    for _ = 1, 2 do
        Services.SettingsEvent:FireServer(buildSettingsPayload(true, fastRoll))
        local ok, hits = waitForPoisonState(true, 2.2)
        if ok then
            setArmedFlag(true)
            setStatus(string_format("ARMED (%d lock)  •  UpdateAsync blocked", #hits), Color3_fromRGB(248, 113, 113))
            return true
        end
    end
    setArmedFlag(hasProfilePoisonFast(getProfileData()))
    if not State.Armed then
        setStatus("ARM FAILED: server did not replicate UTF-8 key!", Color3_fromRGB(248, 113, 113))
    end
    return State.Armed
end

local function disarmRollback()
    if not Services.SettingsEvent then return false end
    setStatus("Scrubbing UTF-8 lock (restoring normal saves)...", Color3_fromRGB(251, 191, 36))
    for _ = 1, 3 do
        Services.SettingsEvent:FireServer(buildSettingsPayload(false, false))
        local ok = waitForPoisonState(false, 2.2)
        if ok then
            setArmedFlag(false)
            setStatus("CLEAN  •  server saving Profile.Data normally", Color3_fromRGB(74, 222, 128))
            return true
        end
    end
    local hits = scanProfilePoison(getProfileData())
    setArmedFlag(#hits > 0)
    if State.Armed then
        setStatus("WARN: poison still present: " .. table_concat(hits, ", "), Color3_fromRGB(248, 113, 113))
        return false
    end
    return true
end

local function sendWebhookHit(unitText, traitText, traitRarity)
    local url = Config.webhook
    if type(url) ~= "string" or string_find(url, "https://", 1, true) ~= 1 then return end
    if type(_request) ~= "function" then return end
    task_spawn(function()
        local okE, body = pcall(HttpService.JSONEncode, HttpService, {
            username = "AR Trait Rollback",
            embeds = {{
                title = string_format("TARGET TRAIT HIT: %s (%s)", traitText, traitRarity),
                color = (traitRarity == "Secret") and 16007990 or 12632316,
                fields = {
                    { name = "Account", value = LocalPlayer.Name, inline = true },
                    { name = "Unit", value = unitText, inline = true },
                    { name = "Stats", value = string_format("Rolls: %d | Hops: %d | Crystals left: %d", Config.totalRolled, Config.totalHops, getTraitCrystalCount()), inline = false },
                },
            }},
        })
        if not okE or type(body) ~= "string" then return end
        for attempt = 1, 3 do
            local okR, resp = pcall(_request, {
                Url     = url,
                Method  = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body    = body,
            })
            local code = okR and type(resp) == "table" and tonumber(resp.StatusCode) or 0
            if code >= 200 and code < 300 then
                return
            elseif code == 429 and attempt < 3 then
                local waitSec = 2.0 * attempt
                if type(resp.Body) == "string" then
                    local okJ, j = pcall(HttpService.JSONDecode, HttpService, resp.Body)
                    if okJ and type(j) == "table" and tonumber(j.retry_after) then
                        waitSec = tonumber(j.retry_after) + 0.25
                    end
                end
                task_wait(waitSec)
            elseif attempt < 3 then
                task_wait(1.2 * attempt)
            end
        end
    end)
end

local function queueSelfOnTeleport(resumeLoop)
    elevate()
    if type(_qot) ~= "function" then return end
    local prefix = resumeLoop and "((getgenv and getgenv()) or _G)._AR_TRAIT_HOP_RESUME = true\n" or ""
    local foundFile = nil
    if type(_isfile) == "function" then
        for i = 1, #CFG.kRunnerFiles do
            local fname = CFG.kRunnerFiles[i]
            local okF, hasRunner = pcall(_isfile, fname)
            if okF and hasRunner then
                foundFile = fname
                break
            end
        end
    end
    if foundFile then
        local snippet = prefix .. string_format(
            'local env=(getgenv and getgenv()) or _G; local f=isfile or env.isfile; local r=readfile or env.readfile; if type(f)=="function" and f(%q) then loadstring(r(%q))() end',
            foundFile, foundFile
        )
        pcall(_qot, snippet)
    else
        local rawUrl = (type(env.AR_TRAIT_ROLLBACK_URL) == "string" and string_find(env.AR_TRAIT_ROLLBACK_URL, "http", 1, true) == 1)
            and env.AR_TRAIT_ROLLBACK_URL
            or CFG.kGithubRawUrl
        pcall(_qot, prefix .. string_format('loadstring(game:HttpGet(%q))()', rawUrl))
    end
end

local function fetchHopCandidates()
    elevate()
    local candidates = {}
    local recentSet = {}
    for i = 1, #Config.recentJobs do
        recentSet[Config.recentJobs[i]] = true
    end
    recentSet[game.JobId] = true

    for _, order in ipairs({ "Asc", "Desc" }) do
        local url = string_format(
            "https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&excludeFullGames=true&limit=100",
            CFG.kLobbyPlaceId, order
        )
        local bodyStr = nil
        if type(_request) == "function" then
            local ok, resp = pcall(_request, { Url = url, Method = "GET" })
            if ok and resp and resp.StatusCode == 200 then
                bodyStr = resp.Body
            end
        else
            local ok, res = pcall(game.HttpGet, game, url)
            if ok and type(res) == "string" then
                bodyStr = res
            end
        end

        if type(bodyStr) == "string" and bodyStr ~= "" then
            local okJ, dec = pcall(HttpService.JSONDecode, HttpService, bodyStr)
            if okJ and type(dec) == "table" and type(dec.data) == "table" then
                local fallbackOld = {}
                local list = dec.data
                for i = 1, #list do
                    local srv = list[i]
                    local id = srv.id
                    local playing = tonumber(srv.playing) or 0
                    local maxP = tonumber(srv.maxPlayers) or 20
                    if type(id) == "string" and id ~= game.JobId and playing >= 1 and playing <= (maxP - 3) then
                        if not recentSet[id] then
                            table_insert(candidates, id)
                        else
                            table_insert(fallbackOld, id)
                        end
                    end
                end
                if #candidates == 0 and #fallbackOld > 0 then
                    for i = 1, #fallbackOld do
                        table_insert(candidates, fallbackOld[i])
                    end
                end
                if #candidates > 0 then
                    break
                end
            end
        end
    end

    for i = #candidates, 2, -1 do
        local j = math_random(1, i)
        candidates[i], candidates[j] = candidates[j], candidates[i]
    end
    return candidates
end

local function prefetchHopCandidatesAsync()
    task_spawn(function()
        local list = fetchHopCandidates()
        if #list > 0 then
            Services.PrefetchedHopJobs = list
            Services.PrefetchAt = os_clock()
        end
    end)
end

local function executeTeleportHop(requirePoisoned, resumeLoop)
    if State.Teleporting then return end
    if not Services.Ready then
        setStatus("Wait for profile snapshot before hopping!", Color3_fromRGB(251, 191, 36))
        return
    end
    if requirePoisoned then
        if not hasProfilePoisonFast(getProfileData()) then
            local armed = armRollback(false)
            if not armed then
                setStatus("HOP ABORTED: UTF-8 lock is NOT armed (would save spent crystals)!", Color3_fromRGB(248, 113, 113))
                return
            end
        end
    else
        if #scanProfilePoison(getProfileData()) > 0 then
            local clean = disarmRollback()
            if not clean then
                setStatus("COMMIT ABORTED: invalid UTF-8 still in Profile.Data!", Color3_fromRGB(248, 113, 113))
                return
            end
        end
    end

    State.Teleporting = true
    if resumeLoop then
        Config.autoLoop = true
        Config.autoLoopLease = os_time() + CFG.kHopLeaseSec
    else
        Config.autoLoop = false
        Config.autoLoopLease = 0
    end
    saveConfig()
    queueSelfOnTeleport(resumeLoop)

    local candidates = Services.PrefetchedHopJobs
    local idx = 0

    local function dispatchNextAttempt()
        if not State.Alive then return end
        queueSelfOnTeleport(resumeLoop)
        if not candidates or #candidates == 0 then
            candidates = fetchHopCandidates()
        end
        idx = idx + 1
        if idx <= #candidates then
            pcall(TeleportService.TeleportToPlaceInstance, TeleportService, CFG.kLobbyPlaceId, candidates[idx], LocalPlayer)
        else
            pcall(TeleportService.Teleport, TeleportService, CFG.kLobbyPlaceId, LocalPlayer)
        end
    end

    addConn(TeleportService.TeleportInitFailed:Connect(function(plr, res, errMsg)
        if plr ~= LocalPlayer then return end
        task_spawn(function()
            setStatus(string_format("Teleport retry (%s)...", tostring(res.Name or errMsg)), Color3_fromRGB(251, 191, 36))
            task_wait(1.1)
            if Config.hopMode == "SameServer" and game.PlaceId == CFG.kLobbyPlaceId and game.JobId ~= "" and idx == 0 then
                idx = 1
                queueSelfOnTeleport(resumeLoop)
                pcall(TeleportService.TeleportToPlaceInstance, TeleportService, game.PlaceId, game.JobId, LocalPlayer)
                return
            end
            dispatchNextAttempt()
        end)
    end))

    -- Watchdog: if Roblox silently drops TeleportToPlaceInstance without firing TeleportInitFailed, retry automatically
    task_delay(CFG.kTeleportWatchSec, function()
        if State.Alive and State.Teleporting then
            setStatus("Teleport stalled -> forcing fallback hop...", Color3_fromRGB(251, 191, 36))
            dispatchNextAttempt()
        end
    end)

    if Config.hopMode == "SameServer" and game.PlaceId == CFG.kLobbyPlaceId and game.JobId ~= "" then
        setStatus(requirePoisoned and "ROLLBACK REJOIN (same JobId, ~2.2s load)..." or "COMMIT REJOIN (flushing clean save)...", Color3_fromRGB(56, 189, 248))
        task_wait(0.08)
        pcall(TeleportService.TeleportToPlaceInstance, TeleportService, game.PlaceId, game.JobId, LocalPlayer)
        return
    end

    if not candidates or #candidates == 0 or (os_clock() - Services.PrefetchAt > 45) then
        setStatus(requirePoisoned and "ROLLBACK SERVER HOP -> scanning public servers..." or "COMMIT HOP -> flushing clean save...", Color3_fromRGB(56, 189, 248))
        candidates = fetchHopCandidates()
    end

    task_wait(0.08)
    if #candidates > 0 then
        idx = 1
        setStatus(string_format("SERVER HOP -> %s (%d ready)", string_sub(candidates[1], 1, 8), #candidates), Color3_fromRGB(56, 189, 248))
        pcall(TeleportService.TeleportToPlaceInstance, TeleportService, CFG.kLobbyPlaceId, candidates[1], LocalPlayer)
    else
        pcall(TeleportService.Teleport, TeleportService, CFG.kLobbyPlaceId, LocalPlayer)
    end
end

--==============================================================================
-- 4. Core Auto-Roll + Rollback Loop
--==============================================================================
local targetNamesBuf = {}
local function countSelectedTargets()
    local n = 0
    table_clear(targetNamesBuf)
    for i = 1, #TraitCatalog do
        local item = TraitCatalog[i]
        if Config.targetTraits[item.id] then
            n = n + 1
            targetNamesBuf[n] = item.display
        end
    end
    return n, targetNamesBuf
end

local function isTargetTrait(traitId)
    if type(traitId) ~= "string" or traitId == "" then return false end
    if Config.targetTraits[traitId] == true then return true end
    local info = TraitById[traitId]
    if info and info.group and Config.targetTraits[info.group] == true then
        return true
    end
    return false
end

local function stopAutoRoll(reason)
    State.Running = false
    Config.autoLoop = false
    Config.autoLoopLease = 0
    saveConfig()
    if reason then
        setStatus(reason, Color3_fromRGB(251, 191, 36))
    elseif queueRefreshUI then
        queueRefreshUI()
    end
end

local function runRollCycle()
    if State.Busy or State.Teleporting then return end
    if not Services.Ready then
        setStatus("Waiting for server profile snapshot to finish loading...", Color3_fromRGB(251, 191, 36))
        return
    end
    if game.PlaceId ~= CFG.kLobbyPlaceId then
        setStatus("Trait rerolling works in Lobby only! Press HOP [F8].", Color3_fromRGB(248, 113, 113))
        State.Running = false
        return
    end

    local data = getProfileData()
    local units = data and data.Inventory and data.Inventory.Units
    if type(units) ~= "table" then
        setStatus("Unit inventory not loaded yet!", Color3_fromRGB(248, 113, 113))
        State.Running = false
        return
    end

    local unit = units[Config.unitUUID]
    if type(unit) ~= "table" then
        stopAutoRoll("No valid unit selected — pick one in the UNITS tab!")
        return
    end

    local targetCount = countSelectedTargets()
    if targetCount == 0 then
        stopAutoRoll("No target traits selected — pick at least 1 in TRAITS!")
        return
    end

    local currentTrait = (type(unit.Traits) == "table" and unit.Traits[1]) or ""
    if isTargetTrait(currentTrait) then
        local disp, rar = traitDisplay(currentTrait)
        State.LastRolledTrait = currentTrait
        State.Running = false
        Config.autoLoop = false
        Config.autoLoopLease = 0
        saveConfig()
        if #scanProfilePoison(data) > 0 then
            disarmRollback()
        end
        setStatus(string_format("STOPPED: unit ALREADY has target trait %s (%s)!", disp, rar), Color3_fromRGB(74, 222, 128))
        return
    end

    local crystalsStart = getTraitCrystalCount()
    if crystalsStart < 1 then
        stopAutoRoll("Out of TraitCrystals (0 left)!")
        return
    end

    local plannedN = (Config.rollsPerHop <= 0) and crystalsStart or math_min(Config.rollsPerHop, crystalsStart)

    if Config.hopMode == "ServerHop" then
        prefetchHopCandidatesAsync()
    end

    State.Busy = true
    State.Running = true
    State.SessionRolled = 0
    State.SessionTargetN = plannedN

    local armed = armRollback(true)
    if not armed then
        State.Busy = false
        stopAutoRoll("EMERGENCY STOP: failed to arm UTF-8 lock, 0 crystals spent!")
        return
    end

    local eqSet = getEquippedSet()
    local unitText = select(1, formatUnitLabel(Config.unitUUID, unit, eqSet))
    Config.unitLabel = unitText
    saveConfig()

    local hitTrait = nil
    local consecErrors = 0
    local unitFns = Services.UnitFunctions
    local targetUUID = Config.unitUUID

    for i = 1, plannedN do
        if not State.Alive or not State.Running then
            break
        end

        -- O(1) lock integrity check on every roll
        if not hasProfilePoisonFast(getProfileData()) then
            local rearmed = armRollback(true)
            if not rearmed then
                stopAutoRoll("STOPPED: UTF-8 lock dropped mid-cycle!")
                State.Busy = false
                return
            end
        end

        if getTraitCrystalCount() < 1 then
            break
        end

        local okCall, res = pcall(unitFns.InvokeServer, unitFns, "TraitReroll", targetUUID)

        local rolledId = nil
        if okCall and type(res) == "table" and type(res[1]) == "string" and res[1] ~= "" then
            rolledId = res[1]
            consecErrors = 0
        else
            consecErrors = consecErrors + 1
            if consecErrors >= 5 then
                setStatus("Server rejected 5 rolls in a row — rolling back...", Color3_fromRGB(251, 191, 36))
                break
            end
            task_wait(0.15)
        end

        if rolledId then
            State.SessionRolled = i
            State.LastRolledTrait = rolledId
            Config.totalRolled = Config.totalRolled + 1
            local disp, rar = traitDisplay(rolledId)
            setStatus(
                string_format("Roll %d/%d  •  Landed: %s [%s]  •  Crystals: %d", i, plannedN, disp, rar, getTraitCrystalCount()),
                rarityColor(rar)
            )

            if isTargetTrait(rolledId) then
                hitTrait = rolledId
                break
            end
        end
    end

    State.Busy = false

    if hitTrait then
        local disp, rar = traitDisplay(hitTrait)
        State.Running = false
        Config.autoLoop = false
        Config.autoLoopLease = 0
        Config.lastHit = {
            trait   = disp,
            traitId = hitTrait,
            rarity  = rar,
            unit    = unitText,
            rolls   = Config.totalRolled,
            hops    = Config.totalHops,
        }
        saveConfig()
        sendWebhookHit(unitText, disp, rar)

        local clean = disarmRollback()
        if clean then
            setStatus(string_format("TARGET HIT: %s (%s)! Lock disarmed, save active!", disp, rar), Color3_fromRGB(74, 222, 128))
            if Config.commitRejoinOnHit then
                task_wait(0.25)
                executeTeleportHop(false, false)
            end
        else
            setStatus(string_format("HIT %s — DO NOT LEAVE YET! Press COMMIT [F7] again!", disp), Color3_fromRGB(251, 191, 36))
        end
        return
    end

    if not State.Running or not State.Alive then
        setStatus(
            string_format("Paused at %d/%d (ARMED! Press F8 to rollback hop or F7 to keep)", State.SessionRolled, plannedN),
            Color3_fromRGB(251, 191, 36)
        )
        return
    end

    State.Running = false
    Config.totalHops = Config.totalHops + 1
    saveConfig()
    setStatus(
        string_format("Missed in %d rolls (Hop #%d) -> rolling back crystals...", State.SessionRolled, Config.totalHops),
        Color3_fromRGB(56, 189, 248)
    )
    executeTeleportHop(true, Config.autoLoop)
end

--==============================================================================
-- 5. Pooled Midnight Slate Tabbed GUI — Mounts IMMEDIATELY (<20ms)!
--==============================================================================
local function getGuiParent()
    elevate()
    if typeof(EARLY_HUI) == "Instance" and pcall(function() return EARLY_HUI.Name end) then
        return EARLY_HUI
    end
    if type(_gethui) == "function" then
        local ok, hui = pcall(_gethui)
        if ok and typeof(hui) == "Instance" and pcall(function() return hui.Name end) then
            return hui
        end
    end
    local okC, cg = pcall(function() return CoreGui.Name and CoreGui end)
    if okC and cg then
        return cg
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local function makeCorner(parent, r)
    local c = Instance_new("UICorner")
    c.CornerRadius = UDim_new(0, r or 8)
    c.Parent = parent
    return c
end

local function makeStroke(parent, col, th)
    local s = Instance_new("UIStroke")
    s.Color = col or Color3_fromRGB(45, 55, 78)
    s.Thickness = th or 1.2
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local guiParent = getGuiParent()
local oldGui = guiParent:FindFirstChild("AR_TraitRollback_DP")
if oldGui then pcall(_destroy, oldGui) end

local sg = Instance_new("ScreenGui")
sg.Name = "AR_TraitRollback_DP"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 980
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg:SetAttribute("_AR_PROTECTED_GUI", true)
sg.Parent = guiParent
table_insert(State.Instances, sg)

local win = Instance_new("Frame")
win.Name = "Main"
win.Size = UDim2_fromOffset(460, 440)
if Config.winPos then
    win.Position = UDim2_new(Config.winPos[1], Config.winPos[2], Config.winPos[3], Config.winPos[4])
else
    win.Position = UDim2_new(0.5, -230, 0.5, -220)
end
win.BackgroundColor3 = Color3_fromRGB(13, 16, 24)
win.BackgroundTransparency = 0.04
win.BorderSizePixel = 0
win.Parent = sg
makeCorner(win, 10)
local winStroke = makeStroke(win, Color3_fromRGB(56, 189, 248), 1.4)

local header = Instance_new("Frame")
header.Size = UDim2_new(1, 0, 0, 36)
header.BackgroundColor3 = Color3_fromRGB(20, 25, 38)
header.BorderSizePixel = 0
header.Parent = win
makeCorner(header, 10)

local headerFix = Instance_new("Frame")
headerFix.Size = UDim2_new(1, 0, 0, 10)
headerFix.Position = UDim2_new(0, 0, 1, -10)
headerFix.BackgroundColor3 = Color3_fromRGB(20, 25, 38)
headerFix.BorderSizePixel = 0
headerFix.Parent = header

local titleLbl = Instance_new("TextLabel")
titleLbl.Size = UDim2_new(1, -110, 1, 0)
titleLbl.Position = UDim2_fromOffset(12, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 13
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.TextColor3 = Color3_fromRGB(241, 245, 249)
titleLbl.Text = string_format("AR TRAIT ROLLBACK  •  @%s  [INS]", LocalPlayer.Name)
titleLbl.Parent = header

local hideBtn = Instance_new("TextButton")
hideBtn.Size = UDim2_fromOffset(26, 24)
hideBtn.Position = UDim2_new(1, -34, 0.5, -12)
hideBtn.BackgroundColor3 = Color3_fromRGB(30, 41, 59)
hideBtn.BorderSizePixel = 0
hideBtn.Font = Enum.Font.GothamBold
hideBtn.TextSize = 12
hideBtn.TextColor3 = Color3_fromRGB(203, 213, 225)
hideBtn.Text = "-"
hideBtn.Parent = header
makeCorner(hideBtn, 6)
addConn(hideBtn.MouseButton1Click:Connect(function()
    sg.Enabled = false
end))

do
    local dragging, dragStart, startPos = false, nil, nil
    addConn(header.InputBegan:Connect(function(inp)
        local ut = inp.UserInputType
        if ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Touch then
            dragging = true
            dragStart = inp.Position
            startPos = win.Position
        end
    end))
    addConn(UserInputService.InputChanged:Connect(function(inp)
        if not dragging then return end
        local ut = inp.UserInputType
        if ut == Enum.UserInputType.MouseMovement or ut == Enum.UserInputType.Touch then
            local d = inp.Position - dragStart
            win.Position = UDim2_new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end))
    addConn(UserInputService.InputEnded:Connect(function(inp)
        local ut = inp.UserInputType
        if dragging and (ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Touch) then
            dragging = false
            Config.winPos = { win.Position.X.Scale, win.Position.X.Offset, win.Position.Y.Scale, win.Position.Y.Offset }
            saveConfig()
        end
    end))
end

local lockBadge = Instance_new("TextLabel")
lockBadge.Size = UDim2_new(1, -24, 0, 24)
lockBadge.Position = UDim2_fromOffset(12, 42)
lockBadge.BackgroundColor3 = Color3_fromRGB(30, 41, 59)
lockBadge.BorderSizePixel = 0
lockBadge.Font = Enum.Font.GothamBold
lockBadge.TextSize = 11
lockBadge.TextColor3 = Color3_fromRGB(240, 253, 244)
lockBadge.Parent = win
makeCorner(lockBadge, 6)

local tabBar = Instance_new("Frame")
tabBar.Size = UDim2_new(1, -24, 0, 30)
tabBar.Position = UDim2_fromOffset(12, 72)
tabBar.BackgroundColor3 = Color3_fromRGB(18, 23, 34)
tabBar.BorderSizePixel = 0
tabBar.Parent = win
makeCorner(tabBar, 7)

local TabButtons = {}
local TabPages   = {}
local TAB_LIST   = {
    { id = "ROLL",   label = "ROLL" },
    { id = "UNITS",  label = "UNITS" },
    { id = "TRAITS", label = "TRAITS" },
    { id = "CONFIG", label = "CONFIG" },
}

local contentArea = Instance_new("Frame")
contentArea.Size = UDim2_new(1, -24, 0, 286)
contentArea.Position = UDim2_fromOffset(12, 108)
contentArea.BackgroundTransparency = 1
contentArea.Parent = win

local statusStrip = Instance_new("TextLabel")
statusStrip.Size = UDim2_new(1, -24, 0, 32)
statusStrip.Position = UDim2_fromOffset(12, 400)
statusStrip.BackgroundColor3 = Color3_fromRGB(17, 22, 33)
statusStrip.BorderSizePixel = 0
statusStrip.Font = Enum.Font.GothamMedium
statusStrip.TextSize = 11
statusStrip.TextWrapped = true
statusStrip.TextColor3 = Color3_fromRGB(148, 163, 184)
statusStrip.Parent = win
makeCorner(statusStrip, 6)

local COL_TAB_ACTIVE   = Color3_fromRGB(14, 116, 144)
local COL_TAB_INACTIVE = Color3_fromRGB(24, 31, 46)
local COL_TXT_WHITE    = Color3_fromRGB(255, 255, 255)
local COL_TXT_MUTED    = Color3_fromRGB(148, 163, 184)

local function switchTab(tabId)
    State.ActiveTab = tabId
    for id, page in pairs(TabPages) do
        page.Visible = (id == tabId)
    end
    for id, btn in pairs(TabButtons) do
        local active = (id == tabId)
        setProp(btn, "BackgroundColor3", active and COL_TAB_ACTIVE or COL_TAB_INACTIVE)
        setProp(btn, "TextColor3", active and COL_TXT_WHITE or COL_TXT_MUTED)
    end
    if tabId == "UNITS" and rebuildUnitsList then rebuildUnitsList() end
    if tabId == "TRAITS" and rebuildTraitsList then rebuildTraitsList() end
    if refreshUI then pcall(refreshUI) end
end

for idx = 1, #TAB_LIST do
    local info = TAB_LIST[idx]
    local w = 1 / #TAB_LIST
    local b = Instance_new("TextButton")
    b.Size = UDim2_new(w, -4, 1, -4)
    b.Position = UDim2_new(w * (idx - 1), 2, 0, 2)
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.Text = info.label
    b.Parent = tabBar
    makeCorner(b, 5)
    TabButtons[info.id] = b

    local page = Instance_new("Frame")
    page.Size = UDim2_fromScale(1, 1)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = contentArea
    TabPages[info.id] = page

    addConn(b.MouseButton1Click:Connect(function()
        switchTab(info.id)
    end))
end

local function makeBtn(parent, text, pos, size, bgCol, cb)
    local b = Instance_new("TextButton")
    b.Position = pos
    b.Size = size
    b.BackgroundColor3 = bgCol
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.TextColor3 = Color3_fromRGB(248, 250, 252)
    b.Text = text
    b.AutoButtonColor = true
    b.Parent = parent
    makeCorner(b, 6)
    addConn(b.MouseButton1Click:Connect(cb))
    return b
end

-- TAB 1: ROLL
local pRoll = TabPages.ROLL

local unitCard = Instance_new("Frame")
unitCard.Size = UDim2_new(1, 0, 0, 52)
unitCard.Position = UDim2_fromOffset(0, 0)
unitCard.BackgroundColor3 = Color3_fromRGB(19, 24, 37)
unitCard.BorderSizePixel = 0
unitCard.Parent = pRoll
makeCorner(unitCard, 7)
makeStroke(unitCard, Color3_fromRGB(45, 55, 78), 1)

local unitCardTitle = Instance_new("TextLabel")
unitCardTitle.Size = UDim2_new(1, -98, 0, 18)
unitCardTitle.Position = UDim2_fromOffset(10, 5)
unitCardTitle.BackgroundTransparency = 1
unitCardTitle.Font = Enum.Font.GothamBold
unitCardTitle.TextSize = 10
unitCardTitle.TextXAlignment = Enum.TextXAlignment.Left
unitCardTitle.TextColor3 = Color3_fromRGB(100, 116, 139)
unitCardTitle.Text = "SELECTED UNIT"
unitCardTitle.Parent = unitCard

local unitCardVal = Instance_new("TextLabel")
unitCardVal.Size = UDim2_new(1, -98, 0, 22)
unitCardVal.Position = UDim2_fromOffset(10, 24)
unitCardVal.BackgroundTransparency = 1
unitCardVal.Font = Enum.Font.GothamBold
unitCardVal.TextSize = 12
unitCardVal.TextTruncate = Enum.TextTruncate.AtEnd
unitCardVal.TextXAlignment = Enum.TextXAlignment.Left
unitCardVal.TextColor3 = Color3_fromRGB(241, 245, 249)
unitCardVal.Parent = unitCard

makeBtn(unitCard, "SELECT", UDim2_new(1, -84, 0.5, -14), UDim2_fromOffset(74, 28), Color3_fromRGB(14, 116, 144), function()
    switchTab("UNITS")
end)

local targetCard = Instance_new("Frame")
targetCard.Size = UDim2_new(1, 0, 0, 44)
targetCard.Position = UDim2_fromOffset(0, 58)
targetCard.BackgroundColor3 = Color3_fromRGB(19, 24, 37)
targetCard.BorderSizePixel = 0
targetCard.Parent = pRoll
makeCorner(targetCard, 7)
makeStroke(targetCard, Color3_fromRGB(45, 55, 78), 1)

local targetSummaryLbl = Instance_new("TextLabel")
targetSummaryLbl.Size = UDim2_new(1, -98, 1, -8)
targetSummaryLbl.Position = UDim2_fromOffset(10, 4)
targetSummaryLbl.BackgroundTransparency = 1
targetSummaryLbl.Font = Enum.Font.GothamMedium
targetSummaryLbl.TextSize = 11
targetSummaryLbl.TextWrapped = true
targetSummaryLbl.TextXAlignment = Enum.TextXAlignment.Left
targetSummaryLbl.TextColor3 = Color3_fromRGB(226, 232, 240)
targetSummaryLbl.Parent = targetCard

makeBtn(targetCard, "TRAITS", UDim2_new(1, -84, 0.5, -14), UDim2_fromOffset(74, 28), Color3_fromRGB(88, 62, 168), function()
    switchTab("TRAITS")
end)

local nRow = Instance_new("Frame")
nRow.Size = UDim2_new(1, 0, 0, 38)
nRow.Position = UDim2_fromOffset(0, 108)
nRow.BackgroundColor3 = Color3_fromRGB(19, 24, 37)
nRow.BorderSizePixel = 0
nRow.Parent = pRoll
makeCorner(nRow, 7)

local nLabel = Instance_new("TextLabel")
nLabel.Size = UDim2_fromOffset(135, 38)
nLabel.Position = UDim2_fromOffset(10, 0)
nLabel.BackgroundTransparency = 1
nLabel.Font = Enum.Font.GothamBold
nLabel.TextSize = 11
nLabel.TextXAlignment = Enum.TextXAlignment.Left
nLabel.TextColor3 = Color3_fromRGB(203, 213, 225)
nLabel.Text = "Rolls per Hop (N):"
nLabel.Parent = nRow

local nInput = Instance_new("TextBox")
nInput.Size = UDim2_fromOffset(64, 26)
nInput.Position = UDim2_fromOffset(146, 6)
nInput.BackgroundColor3 = Color3_fromRGB(11, 15, 25)
nInput.BorderSizePixel = 0
nInput.Font = Enum.Font.GothamBold
nInput.TextSize = 12
nInput.TextColor3 = Color3_fromRGB(56, 189, 248)
nInput.PlaceholderText = "N"
nInput.ClearTextOnFocus = false
nInput.Text = (Config.rollsPerHop == 0) and "ALL" or tostring(Config.rollsPerHop)
nInput.Parent = nRow
makeCorner(nInput, 5)
makeStroke(nInput, Color3_fromRGB(45, 55, 78), 1)

local function setRollsN(val)
    Config.rollsPerHop = math_max(0, math_floor(tonumber(val) or 0))
    nInput.Text = (Config.rollsPerHop == 0) and "ALL" or tostring(Config.rollsPerHop)
    saveConfig()
    if queueRefreshUI then queueRefreshUI() end
end

addConn(nInput.FocusLost:Connect(function()
    local txt = string_gsub(string_upper(nInput.Text), "%s+", "")
    if txt == "ALL" or txt == "MAX" or txt == "0" then
        setRollsN(0)
    else
        local num = tonumber(txt)
        setRollsN((num and num > 0) and num or CFG.kDefaultRollsN)
    end
end))

for idx, preset in ipairs({ { "25", 25 }, { "50", 50 }, { "100", 100 }, { "ALL", 0 } }) do
    makeBtn(
        nRow,
        preset[1],
        UDim2_fromOffset(218 + (idx - 1) * 53, 6),
        UDim2_fromOffset(48, 26),
        Color3_fromRGB(30, 41, 59),
        function() setRollsN(preset[2]) end
    )
end

local btnAutoLoop = makeBtn(pRoll, "", UDim2_fromOffset(0, 152), UDim2_fromOffset(214, 30), Color3_fromRGB(30, 41, 59), function()
    Config.autoLoop = not Config.autoLoop
    Config.autoLoopLease = Config.autoLoop and (os_time() + CFG.kHopLeaseSec) or 0
    saveConfig()
    refreshUI()
end)

local btnHopMode = makeBtn(pRoll, "", UDim2_fromOffset(222, 152), UDim2_fromOffset(214, 30), Color3_fromRGB(30, 41, 59), function()
    Config.hopMode = (Config.hopMode == "ServerHop") and "SameServer" or "ServerHop"
    saveConfig()
    if Config.hopMode == "ServerHop" then
        prefetchHopCandidatesAsync()
    end
    refreshUI()
end)

local btnCommitOnHit = makeBtn(pRoll, "", UDim2_fromOffset(0, 188), UDim2_new(1, 0, 0, 26), Color3_fromRGB(24, 32, 48), function()
    Config.commitRejoinOnHit = not Config.commitRejoinOnHit
    saveConfig()
    refreshUI()
end)

local btnStartStop = makeBtn(pRoll, "ROLL 50 + HOP [F6]", UDim2_fromOffset(0, 220), UDim2_fromOffset(214, 36), Color3_fromRGB(22, 163, 74), function()
    if State.Running or State.Busy then
        stopAutoRoll("Stopping roll cycle...")
    else
        task_spawn(runRollCycle)
    end
end)

makeBtn(pRoll, "ROLLBACK HOP [F8]", UDim2_fromOffset(222, 220), UDim2_fromOffset(112, 36), Color3_fromRGB(154, 52, 18), function()
    State.Running = false
    task_spawn(executeTeleportHop, true, false)
end)

makeBtn(pRoll, "COMMIT [F7]", UDim2_fromOffset(340, 220), UDim2_fromOffset(96, 36), Color3_fromRGB(3, 105, 161), function()
    State.Running = false
    Config.autoLoop = false
    Config.autoLoopLease = 0
    saveConfig()
    task_spawn(disarmRollback)
end)

local statsFooter = Instance_new("TextLabel")
statsFooter.Size = UDim2_new(1, 0, 0, 22)
statsFooter.Position = UDim2_fromOffset(0, 262)
statsFooter.BackgroundTransparency = 1
statsFooter.Font = Enum.Font.Code
statsFooter.TextSize = 11
statsFooter.TextXAlignment = Enum.TextXAlignment.Left
statsFooter.TextColor3 = Color3_fromRGB(148, 163, 184)
statsFooter.Parent = pRoll

-- TAB 2: UNITS (Pooled Rows!)
local pUnits = TabPages.UNITS

local uSearch = Instance_new("TextBox")
uSearch.Size = UDim2_new(1, -92, 0, 28)
uSearch.Position = UDim2_fromOffset(0, 0)
uSearch.BackgroundColor3 = Color3_fromRGB(19, 24, 37)
uSearch.BorderSizePixel = 0
uSearch.Font = Enum.Font.Gotham
uSearch.TextSize = 12
uSearch.TextColor3 = Color3_fromRGB(241, 245, 249)
uSearch.PlaceholderText = "Search unit by name / trait / UUID..."
uSearch.ClearTextOnFocus = false
uSearch.Text = ""
uSearch.Parent = pUnits
makeCorner(uSearch, 6)
makeStroke(uSearch, Color3_fromRGB(45, 55, 78), 1)

local unitsScroll = Instance_new("ScrollingFrame")
unitsScroll.Size = UDim2_new(1, 0, 1, -34)
unitsScroll.Position = UDim2_fromOffset(0, 34)
unitsScroll.BackgroundColor3 = Color3_fromRGB(15, 20, 31)
unitsScroll.BorderSizePixel = 0
unitsScroll.ScrollBarThickness = 5
unitsScroll.ScrollBarImageColor3 = Color3_fromRGB(56, 189, 248)
unitsScroll.CanvasSize = UDim2_fromOffset(0, 0)
unitsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
unitsScroll.Parent = pUnits
makeCorner(unitsScroll, 7)

local uLayout = Instance_new("UIListLayout")
uLayout.Padding = UDim_new(0, 4)
uLayout.SortOrder = Enum.SortOrder.LayoutOrder
uLayout.Parent = unitsScroll

local uPad = Instance_new("UIPadding")
uPad.PaddingTop = UDim_new(0, 6)
uPad.PaddingBottom = UDim_new(0, 6)
uPad.PaddingLeft = UDim_new(0, 6)
uPad.PaddingRight = UDim_new(0, 6)
uPad.Parent = unitsScroll

local unitsWaitLbl = Instance_new("TextLabel")
unitsWaitLbl.Size = UDim2_new(1, -8, 0, 36)
unitsWaitLbl.BackgroundTransparency = 1
unitsWaitLbl.Font = Enum.Font.GothamMedium
unitsWaitLbl.TextSize = 12
unitsWaitLbl.TextColor3 = Color3_fromRGB(148, 163, 184)
unitsWaitLbl.Text = "Waiting for server profile snapshot..."
unitsWaitLbl.Visible = false
unitsWaitLbl.Parent = unitsScroll

local unitRowPool = {}
local unitSortBuf = {}
local COL_ROW_SEL = Color3_fromRGB(23, 52, 118)
local COL_ROW_DEF = Color3_fromRGB(22, 29, 45)
local COL_CYAN    = Color3_fromRGB(56, 189, 248)

local function acquireUnitRow(idx)
    local slot = unitRowPool[idx]
    if slot then return slot end

    local rowBtn = Instance_new("TextButton")
    rowBtn.LayoutOrder = idx
    rowBtn.Size = UDim2_new(1, -4, 0, 32)
    rowBtn.BackgroundColor3 = COL_ROW_DEF
    rowBtn.BorderSizePixel = 0
    rowBtn.Font = Enum.Font.GothamBold
    rowBtn.TextSize = 11
    rowBtn.TextXAlignment = Enum.TextXAlignment.Left
    rowBtn.TextTruncate = Enum.TextTruncate.AtEnd
    rowBtn.Parent = unitsScroll
    makeCorner(rowBtn, 6)

    local rowStroke = makeStroke(rowBtn, COL_CYAN, 1.2)
    rowStroke.Enabled = false

    slot = { btn = rowBtn, stroke = rowStroke, uuid = "", label = "" }
    addConn(rowBtn.MouseButton1Click:Connect(function()
        if slot.uuid == "" then return end
        Config.unitUUID = slot.uuid
        Config.unitLabel = slot.label
        saveConfig()
        setStatus("Selected unit: " .. slot.label, COL_CYAN)
        switchTab("ROLL")
    end))
    unitRowPool[idx] = slot
    return slot
end

rebuildUnitsList = function()
    local data = getProfileData()
    local units = data and data.Inventory and data.Inventory.Units
    if type(units) ~= "table" then
        setProp(unitsWaitLbl, "Visible", true)
        for i = 1, #unitRowPool do
            setProp(unitRowPool[i].btn, "Visible", false)
        end
        return
    end
    setProp(unitsWaitLbl, "Visible", false)

    local eqSet = getEquippedSet()
    local query = string_lower(uSearch.Text)
    table_clear(unitSortBuf)

    for uuid, u in pairs(units) do
        if type(u) == "table" then
            local label, rar, trId = formatUnitLabel(uuid, u, eqSet)
            if query == ""
                or string_find(string_lower(label), query, 1, true)
                or string_find(string_lower(tostring(uuid)), query, 1, true) then
                table_insert(unitSortBuf, {
                    uuid     = uuid,
                    label    = label,
                    rarity   = rar,
                    traitId  = trId,
                    equipped = eqSet[uuid] == true,
                    shiny    = u.Shiny == true,
                    level    = tonumber(u.Level) or 1,
                })
            end
        end
    end

    table_sort(unitSortBuf, function(a, b)
        if a.equipped ~= b.equipped then return a.equipped end
        if a.shiny ~= b.shiny then return a.shiny end
        local ra = RARITY_RANK[a.rarity] or 99
        local rb = RARITY_RANK[b.rarity] or 99
        if ra ~= rb then return ra < rb end
        if a.level ~= b.level then return a.level > b.level end
        return a.label < b.label
    end)

    local n = #unitSortBuf
    for idx = 1, n do
        local r = unitSortBuf[idx]
        local slot = acquireUnitRow(idx)
        local selected = (Config.unitUUID == r.uuid)
        slot.uuid = r.uuid
        slot.label = r.label
        setProp(slot.btn, "Visible", true)
        setProp(slot.btn, "BackgroundColor3", selected and COL_ROW_SEL or COL_ROW_DEF)
        setProp(slot.btn, "TextColor3", rarityColor(r.rarity))
        setProp(slot.btn, "Text", "  " .. (selected and "[SELECTED] " or "") .. r.label)
        setProp(slot.stroke, "Enabled", selected)
    end
    for i = n + 1, #unitRowPool do
        setProp(unitRowPool[i].btn, "Visible", false)
    end
end

addConn(uSearch:GetPropertyChangedSignal("Text"):Connect(function()
    if State.ActiveTab == "UNITS" then
        rebuildUnitsList()
    end
end))

makeBtn(pUnits, "REFRESH", UDim2_new(1, -86, 0, 0), UDim2_fromOffset(86, 28), Color3_fromRGB(30, 41, 59), function()
    rebuildUnitsList()
end)

-- TAB 3: TRAITS (Pooled Grid Cells!)
local pTraits = TabPages.TRAITS

local quickRow = Instance_new("Frame")
quickRow.Size = UDim2_new(1, 0, 0, 28)
quickRow.BackgroundTransparency = 1
quickRow.Parent = pTraits

local function setTraitPreset(mode)
    if mode == "CLEAR" then
        Config.targetTraits = {}
    elseif mode == "MIRACLE" then
        for i = 1, #TraitCatalog do
            local t = TraitCatalog[i]
            if t.group == "Miracle" then Config.targetTraits[t.id] = true end
        end
    elseif mode == "SECRET" then
        for i = 1, #TraitCatalog do
            local t = TraitCatalog[i]
            if t.rarity == "Secret" then Config.targetTraits[t.id] = true end
        end
    elseif mode == "MYTHIC" then
        for i = 1, #TraitCatalog do
            local t = TraitCatalog[i]
            if t.rarity == "Mythical" then Config.targetTraits[t.id] = true end
        end
    end
    saveConfig()
    rebuildTraitsList()
    refreshUI()
end

for idx, q in ipairs({
    { "+ All Miracle", "MIRACLE", Color3_fromRGB(190, 24, 93) },
    { "+ All Secret",  "SECRET",  Color3_fromRGB(153, 27, 27) },
    { "+ All Mythic",  "MYTHIC",  Color3_fromRGB(107, 33, 168) },
    { "Clear All",     "CLEAR",   Color3_fromRGB(51, 65, 85) },
}) do
    makeBtn(
        quickRow,
        q[1],
        UDim2_fromOffset((idx - 1) * 110, 0),
        UDim2_fromOffset(106, 26),
        q[3],
        function() setTraitPreset(q[2]) end
    )
end

local traitsScroll = Instance_new("ScrollingFrame")
traitsScroll.Size = UDim2_new(1, 0, 1, -34)
traitsScroll.Position = UDim2_fromOffset(0, 34)
traitsScroll.BackgroundColor3 = Color3_fromRGB(15, 20, 31)
traitsScroll.BorderSizePixel = 0
traitsScroll.ScrollBarThickness = 5
traitsScroll.ScrollBarImageColor3 = COL_CYAN
traitsScroll.CanvasSize = UDim2_fromOffset(0, 0)
traitsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
traitsScroll.Parent = pTraits
makeCorner(traitsScroll, 7)

local tGrid = Instance_new("UIGridLayout")
tGrid.CellSize = UDim2_new(0.5, -6, 0, 30)
tGrid.CellPadding = UDim2_fromOffset(6, 5)
tGrid.SortOrder = Enum.SortOrder.LayoutOrder
tGrid.Parent = traitsScroll

local tPad = Instance_new("UIPadding")
tPad.PaddingTop = UDim_new(0, 6)
tPad.PaddingBottom = UDim_new(0, 6)
tPad.PaddingLeft = UDim_new(0, 6)
tPad.PaddingRight = UDim_new(0, 6)
tPad.Parent = traitsScroll

local traitCellPool = {}
local COL_TRAIT_ON  = Color3_fromRGB(23, 47, 94)
local COL_TRAIT_OFF = Color3_fromRGB(22, 28, 42)

local function acquireTraitCell(idx)
    local cell = traitCellPool[idx]
    if cell then return cell end

    local b = Instance_new("TextButton")
    b.LayoutOrder = idx
    b.BackgroundColor3 = COL_TRAIT_OFF
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.Parent = traitsScroll
    makeCorner(b, 6)

    local st = makeStroke(b, COL_CYAN, 1.2)
    st.Enabled = false

    cell = { btn = b, stroke = st, traitId = "" }
    addConn(b.MouseButton1Click:Connect(function()
        local id = cell.traitId
        if id == "" then return end
        if Config.targetTraits[id] then
            Config.targetTraits[id] = nil
        else
            Config.targetTraits[id] = true
        end
        saveConfig()
        rebuildTraitsList()
        refreshUI()
    end))
    traitCellPool[idx] = cell
    return cell
end

rebuildTraitsList = function()
    local n = #TraitCatalog
    for idx = 1, n do
        local item = TraitCatalog[idx]
        local cell = acquireTraitCell(idx)
        local on = (Config.targetTraits[item.id] == true)
        local rCol = rarityColor(item.rarity)
        local pct = (item.chance > 0) and string_format(" (%.3g%%)", item.chance) or ""
        cell.traitId = item.id
        setProp(cell.btn, "Visible", true)
        setProp(cell.btn, "BackgroundColor3", on and COL_TRAIT_ON or COL_TRAIT_OFF)
        setProp(cell.btn, "TextColor3", rCol)
        setProp(cell.btn, "Text", string_format("  %s %s%s", on and "[ON]" or "[  ]", item.display, pct))
        setProp(cell.stroke, "Color", rCol)
        setProp(cell.stroke, "Enabled", on)
    end
    for i = n + 1, #traitCellPool do
        setProp(traitCellPool[i].btn, "Visible", false)
    end
end

-- TAB 4: CONFIG
local pCfg = TabPages.CONFIG

local cfgInfo = Instance_new("TextLabel")
cfgInfo.Size = UDim2_new(1, 0, 0, 74)
cfgInfo.Position = UDim2_fromOffset(0, 0)
cfgInfo.BackgroundColor3 = Color3_fromRGB(19, 24, 37)
cfgInfo.BorderSizePixel = 0
cfgInfo.Font = Enum.Font.Code
cfgInfo.TextSize = 11
cfgInfo.TextWrapped = true
cfgInfo.TextXAlignment = Enum.TextXAlignment.Left
cfgInfo.TextColor3 = Color3_fromRGB(203, 213, 225)
cfgInfo.Parent = pCfg
makeCorner(cfgInfo, 7)

local whInput = Instance_new("TextBox")
whInput.Size = UDim2_new(1, 0, 0, 30)
whInput.Position = UDim2_fromOffset(0, 82)
whInput.BackgroundColor3 = Color3_fromRGB(19, 24, 37)
whInput.BorderSizePixel = 0
whInput.Font = Enum.Font.Code
whInput.TextSize = 11
whInput.TextColor3 = Color3_fromRGB(226, 232, 240)
whInput.PlaceholderText = "Discord Webhook URL (optional — alerts on target hit)"
whInput.ClearTextOnFocus = false
whInput.Text = Config.webhook or ""
whInput.Parent = pCfg
makeCorner(whInput, 6)
makeStroke(whInput, Color3_fromRGB(45, 55, 78), 1)

addConn(whInput.FocusLost:Connect(function()
    Config.webhook = string_gsub(whInput.Text, "%s+", "")
    saveConfig()
    setStatus("Webhook saved to " .. CONFIG_PATH, Color3_fromRGB(74, 222, 128))
end))

makeBtn(pCfg, "SAVE JSON", UDim2_fromOffset(0, 122), UDim2_fromOffset(140, 32), Color3_fromRGB(21, 128, 61), function()
    local ok = saveConfig()
    setStatus(ok and ("Saved: workspace/" .. CONFIG_PATH) or "writefile failed!", ok and Color3_fromRGB(74, 222, 128) or Color3_fromRGB(248, 113, 113))
end)

makeBtn(pCfg, "RELOAD JSON", UDim2_fromOffset(148, 122), UDim2_fromOffset(140, 32), Color3_fromRGB(3, 105, 161), function()
    loadConfig()
    nInput.Text = (Config.rollsPerHop == 0) and "ALL" or tostring(Config.rollsPerHop)
    whInput.Text = Config.webhook or ""
    refreshUI()
    setStatus("Reloaded config: workspace/" .. CONFIG_PATH, COL_CYAN)
end)

makeBtn(pCfg, "RESET STATS", UDim2_fromOffset(296, 122), UDim2_fromOffset(140, 32), Color3_fromRGB(51, 65, 85), function()
    Config.totalRolled = 0
    Config.totalHops = 0
    Config.lastHit = nil
    saveConfig()
    refreshUI()
    setStatus("Roll and hop counters reset", Color3_fromRGB(148, 163, 184))
end)

makeBtn(pCfg, "SAFE UNLOAD (DISARM LOCK & EXIT) [END]", UDim2_fromOffset(0, 166), UDim2_new(1, 0, 0, 34), Color3_fromRGB(153, 27, 27), function()
    if type(env._AR_TRAIT_ROLLBACK_CLEANUP) == "function" then
        task_spawn(env._AR_TRAIT_ROLLBACK_CLEANUP)
    end
end)

--==============================================================================
-- 6. Coalesced Diff-Cached UI Refresh & Hotkeys
--==============================================================================
local UI_MOUNTED_AT = os_clock() - BOOT_T0
local COL_BADGE_LOAD  = Color3_fromRGB(30, 58, 138)
local COL_BADGE_ARMED = Color3_fromRGB(153, 27, 27)
local COL_BADGE_CLEAN = Color3_fromRGB(22, 101, 52)
local COL_STROKE_RED  = Color3_fromRGB(239, 68, 68)
local COL_BTN_ON      = Color3_fromRGB(21, 128, 61)
local COL_BTN_OFF     = Color3_fromRGB(30, 41, 59)
local COL_BTN_STOP    = Color3_fromRGB(185, 28, 28)
local COL_BTN_START   = Color3_fromRGB(22, 163, 74)
local COL_BTN_WAIT    = Color3_fromRGB(51, 65, 85)
local COL_TXT_ERR     = Color3_fromRGB(248, 113, 113)
local COL_TXT_WARN    = Color3_fromRGB(251, 191, 36)
local COL_TXT_LIGHT   = Color3_fromRGB(226, 232, 240)

refreshUI = function()
    if not State.Alive then return end
    local data = getProfileData()

    if not Services.Ready or not data then
        setProp(lockBadge, "Text", string_format("LOADING SERVER PROFILE... (%.1fs)", os_clock() - BOOT_T0))
        setProp(lockBadge, "BackgroundColor3", COL_BADGE_LOAD)
        setProp(winStroke, "Color", COL_CYAN)
    else
        local poisoned = hasProfilePoisonFast(data)
        setArmedFlag(poisoned)

        local crystals = getTraitCrystalCount()
        local pityStr = ""
        local tr = Services.TraitRules
        if tr and type(tr.normalizePity) == "function" then
            local norm = tr.normalizePity(data.TraitPity)
            local sec = norm.Secret or 0
            pityStr = string_format("  |  Pity M:%d/200 S:%d/1000 Mir:%d/1500", norm.Mythical or 0, math_min(sec, 1000), sec)
        elseif type(data.TraitPity) == "table" then
            local sec = tonumber(data.TraitPity.Secret) or 0
            local myt = tonumber(data.TraitPity.Mythical) or 0
            pityStr = string_format("  |  Pity M:%d/200 S:%d/1000 Mir:%d/1500", myt, math_min(sec, 1000), sec)
        end

        if poisoned then
            setProp(lockBadge, "Text", string_format("ARMED (SAVE BLOCKED • UTF-8 LOCK)  |  Crystals: %d%s", crystals, pityStr))
            setProp(lockBadge, "BackgroundColor3", COL_BADGE_ARMED)
            setProp(winStroke, "Color", COL_STROKE_RED)
        else
            setProp(lockBadge, "Text", string_format("CLEAN (SAVES ACTIVE)  |  Crystals: %d%s", crystals, pityStr))
            setProp(lockBadge, "BackgroundColor3", COL_BADGE_CLEAN)
            setProp(winStroke, "Color", COL_CYAN)
        end
    end

    local units = data and data.Inventory and data.Inventory.Units
    local uObj = (type(units) == "table" and Config.unitUUID ~= "") and units[Config.unitUUID] or nil
    if uObj then
        local lbl, rar = formatUnitLabel(Config.unitUUID, uObj, getEquippedSet())
        setProp(unitCardVal, "Text", lbl)
        setProp(unitCardVal, "TextColor3", rarityColor(rar))
    elseif not Services.Ready and Config.unitUUID ~= "" then
        setProp(unitCardVal, "Text", (Config.unitLabel ~= "" and Config.unitLabel or Config.unitUUID) .. " (syncing...)")
        setProp(unitCardVal, "TextColor3", COL_TXT_MUTED)
    elseif Config.unitUUID ~= "" then
        setProp(unitCardVal, "Text", "Not found in inventory: " .. tostring(Config.unitLabel ~= "" and Config.unitLabel or Config.unitUUID))
        setProp(unitCardVal, "TextColor3", COL_TXT_ERR)
    else
        setProp(unitCardVal, "Text", "None selected — click SELECT ->")
        setProp(unitCardVal, "TextColor3", COL_TXT_WARN)
    end

    local tCount, tNames = countSelectedTargets()
    if tCount == 0 then
        setProp(targetSummaryLbl, "Text", "Target Traits (0): none selected!")
        setProp(targetSummaryLbl, "TextColor3", COL_TXT_ERR)
    else
        setProp(targetSummaryLbl, "Text", string_format("Targets (%d): %s", tCount, table_concat(tNames, ", ")))
        setProp(targetSummaryLbl, "TextColor3", COL_TXT_LIGHT)
    end

    setProp(btnAutoLoop, "Text", "Auto-Loop Across Hops: " .. (Config.autoLoop and "ON" or "OFF"))
    setProp(btnAutoLoop, "BackgroundColor3", Config.autoLoop and COL_BTN_ON or COL_BTN_OFF)

    setProp(btnHopMode, "Text", "Mode: " .. ((Config.hopMode == "ServerHop") and "Server Hop (~21s)" or "Same Server (~2s)"))
    setProp(btnCommitOnHit, "Text", "Auto-Commit Rejoin on Target Hit: " .. (Config.commitRejoinOnHit and "ON" or "OFF"))

    if State.Running or State.Busy then
        setProp(btnStartStop, "Text", "STOP ROLLING [F6]")
        setProp(btnStartStop, "BackgroundColor3", COL_BTN_STOP)
    else
        local nTxt = (Config.rollsPerHop <= 0) and "ALL" or tostring(Config.rollsPerHop)
        setProp(btnStartStop, "Text", string_format("ROLL %s + HOP [F6]", nTxt))
        setProp(btnStartStop, "BackgroundColor3", Services.Ready and COL_BTN_START or COL_BTN_WAIT)
    end

    local hitTxt = Config.lastHit and string_format("  |  Last Hit: %s", tostring(Config.lastHit.trait)) or ""
    setProp(statsFooter, "Text", string_format("Total Rolls: %d  |  Hops: %d  |  Job: %s%s", Config.totalRolled, Config.totalHops, string_sub(game.JobId, 1, 8), hitTxt))

    setProp(cfgInfo, "Text", string_format(
        "  File: workspace/%s\n  Account: %s (%d)  |  Place: %d (v%d)\n  Auto-Runner: workspace/%s  |  GUI mount: %.1fms",
        CONFIG_PATH,
        LocalPlayer.Name,
        LocalPlayer.UserId,
        game.PlaceId,
        game.PlaceVersion,
        CFG.kRunnerFile,
        UI_MOUNTED_AT * 1000
    ))

    setProp(statusStrip, "Text", State.StatusMsg)
    setProp(statusStrip, "TextColor3", State.StatusColor)
end

local refreshQueued = false
local function flushRefresh()
    refreshQueued = false
    if State.Alive then pcall(refreshUI) end
end
queueRefreshUI = function()
    if not refreshQueued and State.Alive then
        refreshQueued = true
        task_defer(flushRefresh)
    end
end

addConn(UserInputService.InputBegan:Connect(function(inp, gp)
    if gp then return end
    if inp.KeyCode == CFG.kMenuKey then
        sg.Enabled = not sg.Enabled
    elseif inp.KeyCode == CFG.kStartStopKey then
        if State.Running or State.Busy then
            stopAutoRoll("Stopped via F6")
        else
            task_spawn(runRollCycle)
        end
    elseif inp.KeyCode == CFG.kCommitKey then
        State.Running = false
        Config.autoLoop = false
        Config.autoLoopLease = 0
        saveConfig()
        task_spawn(disarmRollback)
    elseif inp.KeyCode == CFG.kRollbackHopKey then
        State.Running = false
        task_spawn(executeTeleportHop, true, false)
    elseif inp.KeyCode == CFG.kUnloadKey then
        if type(env._AR_TRAIT_ROLLBACK_CLEANUP) == "function" then
            task_spawn(env._AR_TRAIT_ROLLBACK_CLEANUP)
        end
    end
end))

env._AR_TRAIT_ROLLBACK_CLEANUP = function(silentReplace)
    if not State.Alive then return end
    State.Alive = false
    State.Running = false
    if not silentReplace then
        Config.autoLoop = false
        Config.autoLoopLease = 0
        saveConfig()
        if Services.Ready and #scanProfilePoison(getProfileData()) > 0 then
            pcall(disarmRollback)
        end
        setArmedFlag(false)
    end
    for i = 1, #State.Connections do
        pcall(State.Connections[i].Disconnect, State.Connections[i])
    end
    table_clear(State.Connections)
    for i = 1, #State.Instances do
        pcall(_destroy, State.Instances[i])
    end
    table_clear(State.Instances)
    env._AR_TRAIT_ROLLBACK_CLEANUP = nil
end

switchTab("ROLL")
refreshUI()

--==============================================================================
-- 7. Async Fast-Boot Pipeline (Early Snapshot Poll + Background Hop Prefetch)
--==============================================================================
if Config.hopMode == "ServerHop" then
    prefetchHopCandidatesAsync()
end

task_spawn(function()
    local events = ReplicatedStorage:FindFirstChild("Events") or ReplicatedStorage:WaitForChild("Events", 45)
    local libs   = ReplicatedStorage:FindFirstChild("Libs") or ReplicatedStorage:WaitForChild("Libs", 45)
    if not (State.Alive and events and libs) then
        setStatus("ERROR: ReplicatedStorage.Events / Libs missing!", COL_TXT_ERR)
        return
    end

    Services.Events        = events
    Services.Libs          = libs
    Services.SettingsEvent = events:FindFirstChild("SettingsEvent") or events:WaitForChild("SettingsEvent", 20)
    Services.UnitFunctions = events:FindFirstChild("UnitFunctions") or events:WaitForChild("UnitFunctions", 15)

    local dataAllEv   = events:FindFirstChild("DataAPIReplicatorAll") or events:WaitForChild("DataAPIReplicatorAll", 15)
    local dataFieldEv = events:FindFirstChild("DataAPIReplicatorField")
    local dataDirEv   = events:FindFirstChild("DataAPIReplicatorDirectory")
    local dataMod     = libs:FindFirstChild("DataAccessAPIClient") or libs:WaitForChild("DataAccessAPIClient", 25)

    -- Wait for Preloader (identity 2) to install profile snapshot before requiring DataAccessAPIClient
    local lastPing = os_clock()
    while State.Alive and LocalPlayer:GetAttribute("Startup_ClientProfileReadySeconds") == nil
        and ReplicatedStorage:FindFirstChild("__PROFILE_SNAPSHOT_V2") == nil do
        local elapsed = os_clock() - BOOT_T0
        if Config.autoLoop then
            setStatus(string_format("Auto-Loop armed • waiting for server profile (%.1fs)... [F6 to cancel]", elapsed), COL_CYAN)
        else
            setStatus(string_format("Waiting for server profile snapshot (%.1fs)...", elapsed), COL_TXT_MUTED)
        end

        local reqCount = tonumber(LocalPlayer:GetAttribute("Startup_ProfileRequests")) or 0
        if dataAllEv and reqCount >= 1 and (os_clock() - lastPing >= CFG.kSnapshotPollSec) then
            lastPing = os_clock()
            pcall(dataAllEv.FireServer, dataAllEv, "__PROFILE_SNAPSHOT_V2", reqCount)
        end
        task_wait(0.08)
    end

    if not State.Alive then return end

    local _, pc = isolatedCall(function()
        local mod = require(dataMod)
        return mod:GetAPI():GetLocalProfileClass()
    end)
    if not pc then
        setStatus("ERROR: failed to acquire LocalProfileClass!", COL_TXT_ERR)
        return
    end
    Services.ProfileClass = pc

    local tWait = os_clock()
    while State.Alive and (os_clock() - tWait < 30) do
        local d = getProfileData()
        if type(d) == "table" and type(d.Settings) == "table" then
            break
        end
        task_wait(0.05)
    end
    if not State.Alive then return end

    task_spawn(function()
        if type(_setid) == "function" then pcall(_setid, 2) end
        local csMod = libs:FindFirstChild("ClientSettings")
        if csMod then
            local ok, m = pcall(require, csMod)
            if ok and type(m) == "table" then Services.ClientSettingsRef = m end
        end
    end)
    task_spawn(function()
        if type(_setid) == "function" then pcall(_setid, 2) end
        local trMod = libs:FindFirstChild("TraitRules")
        if trMod then
            local ok, m = pcall(require, trMod)
            if ok and type(m) == "table" then
                Services.TraitRules = m
                queueRefreshUI()
            end
        end
    end)
    task_spawn(function()
        if type(_setid) == "function" then pcall(_setid, 2) end
        local regMod = libs:FindFirstChild("RegistryAPI")
        if regMod then
            local ok, regApi = pcall(require, regMod)
            if ok and type(regApi) == "table" then
                Services.RegistryAPI = regApi
                queueRefreshUI()
                local regRoot = ReplicatedStorage:FindFirstChild("Registry")
                local traitsFolder = regRoot and regRoot:FindFirstChild("Traits")
                if traitsFolder then
                    local added = false
                    local children = traitsFolder:GetChildren()
                    for i = 1, #children do
                        local ch = children[i]
                        if ch.ClassName == "ModuleScript" and not TraitById[ch.Name] and ch.Name ~= "Miracle" then
                            local okT, t = pcall(regApi.Get, "Traits", ch.Name)
                            local cfg = okT and type(t) == "table" and t.configuration or nil
                            if type(cfg) == "table" then
                                local item = {
                                    id       = ch.Name,
                                    group    = ch.Name,
                                    display  = tostring(cfg.Name or ch.Name),
                                    rarity   = tostring(cfg.Rarity or "Common"),
                                    chance   = tonumber(cfg.Percentage) or 0,
                                    rollable = true,
                                }
                                TraitById[item.id] = item
                                table_insert(TraitCatalog, item)
                                added = true
                            end
                        end
                    end
                    if added then
                        sortTraitCatalog()
                        if State.ActiveTab == "TRAITS" and rebuildTraitsList then pcall(rebuildTraitsList) end
                    end
                end
            end
        end
    end)

    Services.Ready = true
    snapshotCleanSettings()

    if dataFieldEv then
        addConn(dataFieldEv.OnClientEvent:Connect(function(field)
            if field == "Settings" or field == "Inventory" or field == "TraitPity" then
                queueRefreshUI()
            end
        end))
    end
    if dataDirEv then
        addConn(dataDirEv.OnClientEvent:Connect(function(dir)
            if type(dir) == "string" and (string_find(dir, "Settings", 1, true) == 1 or string_find(dir, "Inventory", 1, true) == 1) then
                queueRefreshUI()
            end
        end))
    end

    if State.ActiveTab == "UNITS" and rebuildUnitsList then
        pcall(rebuildUnitsList)
    end

    setStatus(string_format("Ready (%.2fs)  •  config: workspace/%s", os_clock() - BOOT_T0, CONFIG_PATH), Color3_fromRGB(74, 222, 128))
    refreshUI()

    if Config.autoLoop and game.PlaceId == CFG.kLobbyPlaceId then
        State.Running = true
        refreshUI()
        local remain = CFG.kHopResumeDelay
        while remain > 0 and State.Alive and State.Running and Config.autoLoop do
            setStatus(string_format("Auto-resuming in %.1fs... [Press F6 / STOP to cancel]", remain), COL_CYAN)
            task_wait(0.1)
            remain = remain - 0.1
        end
        if State.Alive and State.Running and Config.autoLoop then
            runRollCycle()
        end
    end
end)
