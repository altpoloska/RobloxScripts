--!nocheck
--!optimize 2
--==============================================================================
-- Anime Reborn — Kaiju City (Beast Trials) Merged-Trunk Killbox + Ultra FPS (v3.0)
-- Category : Farming & Raid Automation (175/175 Daily Beast Rerolls + Boss-Slayer)
-- Target   : PlaceId 17046374415 (Lobby) / 87213590469285 (Match)
-- Cleanup  : getgenv()._KAIJU_CITY_FARM_CLEANUP()
-- Hotkeys  : [INS] Toggle HUD  |  [END] Unload & Restore 3D
--==============================================================================
--[[
    Tailored for your team (and auto-adapts to any hotbar order or unit swaps):
      Gohu [Instinct] (Miracle) · Gojo [Reborn] (Miracle)   · Taja [Evo] (Miracle)
      Yoti [Evo] (Miracle)      · Solo Woo [MONARCH] (Miracle) · Speedcart (Fortune)
      + full support for Kafko [Kaji 8], DioOH [Evo], Julius [Evo], Kaido [Hybrid], Gohun [Beast]

    Daily Trait Reroll Maximizer (100% Verified from ReplicatedStorage.Libs.Fractures):
      - Nightmare (Act 2): 50% BeastCrystal drop, cap 125 / day (resets 00:00 UTC)
      - Normal    (Act 1): 25% BeastCrystal drop, SEPARATE cap 50 / day (resets 00:00 UTC)
      - Total: 175/175 Daily Beast Trait Rerolls!
      - Automatically farms Nightmare to 125/125 first -> seamlessly switches to Normal
        (via PlayQueue/Create + LobbyTeleport fallback) to farm all 50/50 -> then follows
        afterDailyCap ("Nightmare" to keep farming Cores/Packs/Kafka 24/7 until 00:00 UTC
        resets the next day, "WaitReset" to idle in Lobby until 00:00 UTC, or "Stop").
      - Also auto-claims Daily Login + completed Daily Quests (free unit TraitCrystal) and
        auto-buys 5x Gold BeastPacks every 4h in Lobby.

    Usage (all flags optional):
      getgenv().farmDailyRerolls    = true         -- Auto-farm ALL 175/175 daily Beast Trait Rerolls (125 NM + 50 NR)
      getgenv().afterDailyCap       = "Nightmare"  -- After 175/175: "Nightmare" | "WaitReset" | "Stop"
      getgenv().difficulty          = "Nightmare"  -- Used when farmDailyRerolls = false
      getgenv().kaijuClass          = "Commander"  -- "Commander" (fastest, free max Gojo) or "Destroyer"
      getgenv().commanderTarget     = "Gojo"       -- Unit keyword to receive Commander free-max
      getgenv().autoChaos           = true         -- Chaos Mode on Waves 1-29 in Killbox (auto-fixed AutoSkip!)
      getgenv().autoMushrooms       = true         -- Auto-destroy mushrooms when not Destroyer
      getgenv().autoSuit            = true         -- Auto-buy optimal 30 SP Suit tree
      getgenv().autoReplay          = true         -- Auto-vote Restart / switch difficulty on EndGame
      getgenv().autoClaimQuests     = true         -- Auto-claim Daily Login + completed Daily Quests (TraitCrystal)
      getgenv().autoCodes           = true         -- Auto-redeem active codes in Lobby
      getgenv().autoBuyGoldPacks    = true         -- Auto-buy 5x BeastPack + Traveling Merchant Gold items (TraitCrystal & PotentialKey) every 4h
      getgenv().autoBuyShopCrystals = false        -- Opt-in: spend KaijuCores on FracturesShop BeastCrystal (150 ea)
      getgenv().disable3d           = false        -- Set true for AFK / UgPhone blackout + Low-RAM
      getgenv().lowRam              = false        -- Set true to strip VFX/ViewportFrames
      getgenv().webhook             = ""           -- Optional Discord webhook URL
      getgenv().discordUserId       = ""           -- Optional Discord User ID for Kafka/Core/Cap ping
      getgenv().hidePlayer          = true         -- Hide username in spoiler ||Name||
      loadstring(game:HttpGet("https://raw.githubusercontent.com/altpoloska/RobloxScripts/main/Anime%20Reborn/KaijuCityFarm.lua"))()
]]

local type, typeof, tonumber, tostring, next, pairs, ipairs, pcall, xpcall =
    type, typeof, tonumber, tostring, next, pairs, ipairs, pcall, xpcall
local math_min, math_max, math_floor, math_clamp, math_abs, math_sqrt, math_rad, math_cos, math_sin, math_random =
    math.min, math.max, math.floor, math.clamp, math.abs, math.sqrt, math.rad, math.cos, math.sin, math.random
local string_format, string_find, string_sub, string_lower, string_match, string_gsub, string_reverse =
    string.format, string.find, string.sub, string.lower, string.match, string.gsub, string.reverse
local table_insert, table_remove, table_clear, table_concat, table_sort =
    table.insert, table.remove, table.clear, table.concat, table.sort
local task_wait, task_spawn, task_defer, task_delay, os_clock, os_time, os_date =
    task.wait, task.spawn, task.defer, task.delay, os.clock, os.time, os.date
local Instance_new, Color3_fromRGB, UDim2_new, UDim2_fromOffset, UDim2_fromScale, UDim_new, Vector2_zero, Vector3_new, CFrame_new =
    Instance.new, Color3.fromRGB, UDim2.new, UDim2.fromOffset, UDim2.fromScale, UDim.new, Vector2.zero, Vector3.new, CFrame.new

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local env = (type(getgenv) == "function" and getgenv()) or _G
if type(env._KAIJU_CITY_FARM_CLEANUP) == "function" then
    pcall(env._KAIJU_CITY_FARM_CLEANUP)
end

local _cloneref = (type(cloneref) == "function" and cloneref)
    or (type(env.cloneref) == "function" and env.cloneref)
    or function(x) return x end
local _setid      = setthreadidentity or setidentity or env.setthreadidentity or env.setidentity
local _gethui     = gethui or env.gethui
local _sethidden  = sethiddenproperty or env.sethiddenproperty
local _appendfile = appendfile or env.appendfile
local _destroy    = game.Destroy

local function svc(name)
    local ok, s = pcall(game.GetService, game, name)
    return (ok and s and _cloneref(s)) or game:GetService(name)
end

-- ============================================================================
-- SERVICES
-- ============================================================================
local Players           = svc("Players")
local ReplicatedStorage = svc("ReplicatedStorage")
local HttpService       = svc("HttpService")
local RunService        = svc("RunService")
local Workspace         = svc("Workspace")
local CoreGui           = svc("CoreGui")
local Lighting          = svc("Lighting")
local SoundService      = svc("SoundService")
local UserInputService  = svc("UserInputService")
local VirtualUser       = svc("VirtualUser")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    task_wait(0.05)
    LocalPlayer = Players.LocalPlayer
end

-- ============================================================================
-- 1. CONFIGURATION
-- ============================================================================
local PLACE_IDS = {
    LOBBY      = 17046374415,
    LOBBY_TEST = 87542414930759,
    MATCH      = 87213590469285,
}

local CONFIG
do
    local function readBoolOpt(names, defaultVal)
        for _, k in ipairs(names) do
            local v = env[k]
            if type(v) == "boolean" then return v end
        end
        return defaultVal
    end

    local function readStrOpt(names, defaultVal)
        for _, k in ipairs(names) do
            local v = env[k]
            if type(v) == "string" and v ~= "" then return v end
        end
        return defaultVal
    end

    local function readNumOpt(names, defaultVal)
        for _, k in ipairs(names) do
            local v = tonumber(env[k])
            if v then return v end
        end
        return defaultVal
    end

    local disable3dInit = readBoolOpt({ "disable3d", "Disable3D", "disable3D", "Disable3DRender" }, false)
    local lowRamExplicit = nil
    for _, k in ipairs({ "lowRam", "LowRam", "lowRAM", "LowRamMode" }) do
        if type(env[k]) == "boolean" then
            lowRamExplicit = env[k]
            break
        end
    end

    local strategyRaw = string_lower(readStrOpt({ "strategy", "Strategy" }, "Killbox"))
    local strategyMode = "Killbox"
    if strategyRaw == "safe" then
        strategyMode = "Safe"
    elseif strategyRaw == "splitspawn" or strategyRaw == "split" then
        strategyMode = "SplitSpawn"
    end

    CONFIG = {
        Enabled             = true,
        Strategy            = strategyMode,
        FarmDailyRerolls    = readBoolOpt({ "farmDailyRerolls", "FarmDailyRerolls", "autoDailyRerolls", "AutoDailyRerolls" }, true),
        AfterDailyCap       = readStrOpt({ "afterDailyCap", "AfterDailyCap" }, "Nightmare"),
        Difficulty          = readStrOpt({ "difficulty", "Difficulty", "kaijuDifficulty" }, "Nightmare"),
        KaijuClass          = readStrOpt({ "kaijuClass", "KaijuClass", "class", "Class" }, "Commander"),
        CommanderTarget     = readStrOpt({ "commanderTarget", "CommanderTarget" }, "Gojo"),
        AutoChaos           = readBoolOpt({ "autoChaos", "AutoChaos", "chaosMode", "ChaosMode" }, true),
        ChaosStartWave      = readNumOpt({ "chaosStartWave", "ChaosStartWave" }, (strategyMode == "Safe") and 3 or ((strategyMode == "Killbox") and 1 or 2)),
        ChaosStopWave       = readNumOpt({ "chaosStopWave", "ChaosStopWave" }, 30),
        SkipSlowers         = readBoolOpt({ "skipSlowers", "SkipSlowers" }, false),
        SkipGoldenMushroom  = readBoolOpt({ "skipGoldenMushroom", "SkipGoldenMushroom" }, false),
        AutoSkip            = readBoolOpt({ "autoSkip", "AutoSkip" }, true),
        AutoStart           = readBoolOpt({ "autoStart", "AutoStart" }, true),
        AutoReplay          = readBoolOpt({ "autoReplay", "AutoReplay" }, true),
        AutoMushrooms       = readBoolOpt({ "autoMushrooms", "AutoMushrooms" }, true),
        AutoSuit            = readBoolOpt({ "autoSuit", "AutoSuit" }, true),
        AutoAbilities       = readBoolOpt({ "autoAbilities", "AutoAbilities" }, true),
        AutoClaimQuests     = readBoolOpt({ "autoClaimQuests", "AutoClaimQuests" }, true),
        AutoCodes           = readBoolOpt({ "autoCodes", "AutoCodes" }, true),
        AutoBuyGoldPacks    = readBoolOpt({ "autoBuyGoldPacks", "AutoBuyGoldPacks" }, true),
        AutoBuyGoldMerchant = readBoolOpt({ "autoBuyGoldMerchant", "AutoBuyGoldMerchant" }, true),
        AutoBuyGoldDetour   = readBoolOpt({ "autoBuyGoldLobbyDetour", "AutoBuyGoldLobbyDetour", "autoBuyGoldDetour", "AutoBuyGoldDetour" }, true),
        AutoBuyShopCrystals = readBoolOpt({ "autoBuyShopCrystals", "AutoBuyShopCrystals" }, false),
        WebhookUrl          = readStrOpt({ "webhook", "Webhook", "webhookUrl", "WebhookUrl" }, ""),
        DiscordUserId       = readStrOpt({ "discordUserId", "DiscordUserId" }, ""),
        PingText            = readStrOpt({ "ping", "Ping" }, "@everyone"),
        HidePlayer          = readBoolOpt({ "hidePlayer", "HidePlayer" }, true),
        WebhookOnVictory    = readBoolOpt({ "webhookOnVictory", "WebhookOnVictory" }, true),
        WebhookOnDefeat     = readBoolOpt({ "webhookOnDefeat", "WebhookOnDefeat" }, true),
        Disable3DRender     = disable3dInit,
        LowRamMode          = (lowRamExplicit == true) or ((lowRamExplicit ~= false) and disable3dInit),
        FpsBoost            = readBoolOpt({ "fpsBoost", "FpsBoost", "ultraFpsBoost", "UltraFpsBoost" }, true),
        HideEnemies         = readBoolOpt({ "hideEnemies", "HideEnemies", "removeEnemies", "RemoveEnemies" }, true),
        HideMap             = readBoolOpt({ "hideMap", "HideMap", "stripMap", "StripMap" }, true),
        HideUnitVisuals     = readBoolOpt({ "hideUnitVisuals", "HideUnitVisuals" }, true),
        GcPulseOffSeconds   = readNumOpt({ "gcPulseOffSec", "gcPulseOffSeconds" }, 8.0),
        GcPulseFrames       = readNumOpt({ "gcPulseFrames" }, 10),
        LogToFile           = readBoolOpt({ "logToFile", "LogToFile" }, false),
        LogFileName         = "kaiju_city_farm_log.txt",
    }
end

if CONFIG.LowRamMode or CONFIG.FpsBoost then
    pcall(function()
        ReplicatedStorage:SetAttribute("AssetWarmupOff", true)
    end)
end

-- Active codes (verified with WindowManager.Windows.Codes)
local DEFAULT_CODES = {
    "BeastTrials!",
    "Update 13.5!",
    "CullingGames",
    "BalanceFix",
    "Redemption",
    "Rebirth!",
    "Release",
    "Release1",
    "EarlyBird",
    "EarlyBird1",
    "domainexpansion",
    "Mozking",
    "Sebby",
    "Phoenix",
    "NagBlox",
    "JonasLyz",
    "Zillas",
    "RlxSage",
}

-- Verified optimal 28-30 SP Nightmare Wave-30 Boss-Slayer Suit tree (KaijuRaid.Balance):
--   Tier 1 (cost 2, pick 3 -> unlocks T2): Muscles (+10% DMG), Neural (-5%/-7.5%/-10% SPA), Efficiency (+10% kill Yen)
--   Tier 2 (cost 3, pick 2 -> unlocks T3): Core (+20%/+30%/+40% vs Bosses!), Reinforced (1/2/3 stun blocks + +15% DMG at R3!)
--   NOTE: Skips Adaptive (needs 10 kills of same type -> 0% on Kaiju No. 9!) so 100% of SP goes into Wave 30 boss DPS & anti-stun!
--   At 28 SP (entering Wave 30): Muscles R1 + Efficiency R1 + Core R3 (+40% Boss) + Reinforced R3 (3 stun blocks + +15% DMG) + Neural R3 (-10% SPA)!
local SUIT_BUILD_ORDER = {
    { id = "Muscles",       targetRank = 1, cost = 2 },
    { id = "Neural",        targetRank = 1, cost = 2 },
    { id = "Efficiency",    targetRank = 1, cost = 2 },
    { id = "Core",          targetRank = 1, cost = 3 },
    { id = "Reinforced",    targetRank = 1, cost = 3 },
    { id = "Core",          targetRank = 2, cost = 3 },
    { id = "Core",          targetRank = 3, cost = 3 },
    { id = "Reinforced",    targetRank = 2, cost = 3 },
    { id = "Reinforced",    targetRank = 3, cost = 3 },
    { id = "Neural",        targetRank = 2, cost = 2 },
    { id = "Neural",        targetRank = 3, cost = 2 },
    { id = "Muscles",       targetRank = 2, cost = 2 },
    { id = "Muscles",       targetRank = 3, cost = 2 },
    { id = "Overdrive",     targetRank = 1, cost = 4 },
    { id = "Amplification", targetRank = 1, cost = 4 },
}

-- Verified Flat Y=12.30 Merged-Trunk Killbox (100% server PlacementCheck 0/18 ring fails, r=1.40 safety margin, 0 Map obstructions!):
--   ALL 3 lanes merge at (-98, -314) and run straight down (-99.7,-304.1) -> (-87.0,-289.9) right between all 5 combat units!
--   ALL 5 combat units sit <= 10.0 studs from Speedcart (-15% upgrade discount!) AND hit ALL 3 stacked bosses together (3x AOE DPS)!
--   Gohu (-79, -297) sits 6.32 studs from Commander Gojo (-81, -291) -> guaranteed +35% DMG/Range/Crit share!
local KILLBOX_CENTER = Vector3.new(-87.0, 12.30, -298.0)
local KILLBOX_SPOTS = {
    Farm    = Vector3.new(-87.0, 12.30, -299.0), -- 0/18 clean, exactPath=6.46, -15% on ALL 5 combat units (all <= 10.0 studs!)
    Gojo    = Vector3.new(-81.0, 12.30, -291.0), -- 0/18 clean, exactPath=5.68, dFarm=10.00, covers merge & full trunk!
    Gohu    = Vector3.new(-79.0, 12.30, -297.0), -- 0/18 clean, exactPath=10.70, dFarm=8.25, dGojo=6.32 (+35% Commander share!)
    SoloWoo = Vector3.new(-81.0, 12.30, -305.0), -- 0/18 clean (replaced old -93,-287 RoadBlock2 clip!), exactPath=10.64, dFarm=8.49!
    Slot4   = Vector3.new(-87.0, 12.30, -306.0), -- 0/18 clean (replaced old -99,-293 strip edge!), exactPath=8.15, dFarm=7.00, dToji=6.08!
    Slot5   = Vector3.new(-93.0, 12.30, -307.0), -- 0/18 clean, exactPath=6.69, dFarm=10.00, dMerge=8.60 (Taja [Evo] W1 opener!)
    Extra1  = Vector3.new(-73.0, 12.30, -302.0), -- 0/18 clean, exactPath=17.94, dFarm=14.32
    Extra2  = Vector3.new(-73.0, 12.30, -288.5), -- 0/18 clean, exactPath=12.96, dFarm=17.50
}

-- Experimental SplitSpawn spots (only used when strategy = "SplitSpawn"):
local SPAWN_SPOTS = {
    Spawn1A = Vector3.new(-120.0, 12.30, -472.0), -- 6.0 studs from Spawn 1 (Gohun W1 opener)
    Spawn1B = Vector3.new(-132.0, 12.30, -470.0), -- 6.3 studs from Spawn 1 (Commander Gojo)
    Spawn1C = Vector3.new(-130.0, 12.30, -463.0), -- 8.3 studs from Spawn 1 (Speedcart -15% on Gohu+Gojo)
    Spawn1D = Vector3.new(-138.0, 12.30, -464.0), -- 8.1 studs from Speedcart, 8.5 from Gojo (+35% share!) -> Gohu
    Spawn2A = Vector3.new(  35.0, 12.30, -332.0), -- 5.9 studs from Spawn 2 (Dragon Emperor [Hybrid] / SoloWoo)
    Spawn2B = Vector3.new(  25.0, 12.30, -336.0), -- 6.1 studs from Spawn 2 (Kafka / Delta / Extra)
    Spawn3A = Vector3.new(-189.0, 12.30, -313.0), -- 5.8 studs from Spawn 3 (Solo Woo [MONARCH] / DioOH)
    Spawn3B = Vector3.new(-189.0, 12.30, -305.0), -- 6.0 studs from Spawn 3 (Gohun [Beast] relocated Hybrid!)
}

-- Safe-mode convergence spots around the 3-path shared trunk:
--   All 6: onPad = true, PathClearance >= 10.1 studs, non-overlapping,
--   and ALL 5 combat units sit <= 13.5 studs from Speedcart (15-stud -15% upgrade discount!)
--   and Gohu sits 6.0 studs from Commander Gojo (+35% DMG/Range/Crit share!).
local ROLE_SPOTS = {
    Gojo      = Vector3.new(-73.0, 12.30, -302.0), -- 17.9 studs from road, 13.5 from Speedcart
    Gohu      = Vector3.new(-73.0, 12.30, -296.0), -- 15.1 studs from road, 6.0 from Gojo, 7.5 from Speedcart
    Farm      = Vector3.new(-73.0, 12.30, -288.5), -- Speedcart center of discount cluster
    SoloWoo   = Vector3.new(-73.0, 12.30, -281.0), -- 10.1 studs from road, 7.5 from Speedcart
    Dio       = Vector3.new(-63.0, 13.00, -285.0), -- 18.0 studs from road, 10.6 from Speedcart
    Julius    = Vector3.new(-63.0, 15.68, -292.0), -- 20.7 studs from road, 10.6 from Speedcart
    Extra1    = Vector3.new(-58.0, 12.30, -299.0),
    Extra2    = Vector3.new(-58.0, 12.30, -306.0),
    Extra3    = Vector3.new(-87.0, 12.30, -301.0),
}

-- ============================================================================
-- 2. LIFECYCLE, LOGGING & STATE
-- ============================================================================
local alive = true
local connections = {}
local hudGui = nil
local blackoutGui = nil
local hudRefs = {}

local STATE = {
    Phase          = "Init",
    Wave           = 0,
    Money          = 0,
    Class          = nil,
    SP             = 0,
    SuitNodes      = {},
    CommanderDone  = false,
    CommanderPend  = false,
    ExtermUsed     = false,
    MushroomsTotal = 0,
    MushroomsCleared = 0,
    MatchStarted         = false,
    MatchEnded           = false,
    MatchEndedAt         = 0,
    RunStartClock        = os.clock(),
    SessionRuns    = 0,
    SessionWins    = 0,
    TotalRunSec    = 0,
    TotalCores        = 0,
    TotalPacks        = 0,
    TotalCrystals     = 0,
    TotalTraitCrystals = 0,
    TotalKafkas       = 0,
    TotalNo9Cores     = 0,
    DailyLocalDay  = -1,
    DailyLocalGot  = { Nightmare = 0, Normal = 0 },
    NotifiedNmCap  = false,
    NotifiedFullCap = false,
    LastStatus     = "Booting...",
    ActiveCooldown       = {},
    FailedSpots          = {},
    BossWave30T0         = nil,
    UVFirstFiredGTime    = nil,
    UVActiveUntilGTime   = 0,
    SjwFiredW30          = false,
    DeltaFiredW30        = false,
    DioTSFiredW30        = false,
    DioTSUntilGTime      = 0,
    JuliusFiredW30       = false,
    YutaMimicryFiredW30  = false,
    KafkaFiredW30        = false,
    TojiAutoUseTriedAt   = 0,
    TojiW30ForcedAt      = 0,
    ExtermFiredW30       = false,
    GohunRelocated       = false,
    RunStartBeastInv     = nil,
    RestartSettleUntil   = 0,
    TickErrCount         = 0,
    LastTickError        = "",
}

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

local function resolveGuiParent()
    if type(_gethui) == "function" then
        local ok, h = pcall(_gethui)
        if ok and typeof(h) == "Instance" then return h end
    end
    local okC, cg = pcall(function() return CoreGui.Name and CoreGui end)
    if okC and cg then return cg end
    return LocalPlayer:WaitForChild("PlayerGui", 5)
end

local TRAIT_DISPLAY_MAP = {
    ["Miracle A"] = "Miracle I",
    ["Miracle B"] = "Miracle II",
    ["Miracle C"] = "Miracle III",
    ["Miracle D"] = "Miracle IV",
    ["Agile1"]    = "Agile I",
    ["Agile2"]    = "Agile II",
    ["Agile3"]    = "Agile III",
    ["Sniper1"]   = "Sniper I",
    ["Sniper2"]   = "Sniper II",
    ["Sniper3"]   = "Sniper III",
    ["Warrior1"]  = "Warrior I",
    ["Warrior2"]  = "Warrior II",
    ["Warrior3"]  = "Warrior III",
}

local function formatTraitsList(traitsTbl)
    if type(traitsTbl) ~= "table" or #traitsTbl == 0 then return "" end
    if #traitsTbl == 1 then
        local t0 = tostring(traitsTbl[1] or "")
        return TRAIT_DISPLAY_MAP[t0] or t0
    end
    local out = {}
    for i = 1, #traitsTbl do
        local t = tostring(traitsTbl[i] or "")
        out[i] = TRAIT_DISPLAY_MAP[t] or t
    end
    return table_concat(out, ", ")
end

local function trackConn(c)
    if c then table_insert(connections, c) end
    return c
end

local function logLine(msg)
    local line = string_format("[%s][KaijuFarm] %s", os_date("%H:%M:%S"), tostring(msg))
    STATE.LastStatus = tostring(msg)
    pcall(print, line)
    if CONFIG.LogToFile and type(_appendfile) == "function" then
        pcall(_appendfile, CONFIG.LogFileName, line .. "\n")
    end
end

local function cleanup()
    if not alive then return end
    alive = false
    for i = 1, #connections do
        pcall(connections[i].Disconnect, connections[i])
    end
    table_clear(connections)
    pcall(RunService.Set3dRenderingEnabled, RunService, true)
    if hudGui then pcall(_destroy, hudGui) end
    if blackoutGui then pcall(_destroy, blackoutGui) end
    hudGui = nil
    blackoutGui = nil
    env._KAIJU_CITY_FARM_CLEANUP = nil
end
env._KAIJU_CITY_FARM_CLEANUP = cleanup

-- Anti-AFK
pcall(function()
    trackConn(LocalPlayer.Idled:Connect(function()
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2_zero)
        end)
    end))
end)

-- ============================================================================
-- 3. LOW-RAM / 3D RENDER CONTROLLER (WITH SILENT GC-FLUSH PULSE)
-- ============================================================================
local function ensureBlackoutGui()
    if blackoutGui and blackoutGui.Parent then return blackoutGui end
    local sg = Instance_new("ScreenGui")
    sg.Name = "KaijuFarmBlackout"
    sg.IgnoreGuiInset = true
    sg.ResetOnSpawn = false
    sg.DisplayOrder = 9990
    sg:SetAttribute("_AR_PROTECTED_GUI", true)
    local bg = Instance_new("Frame")
    bg.Name = "Frame"
    bg.Size = UDim2_fromScale(1, 1)
    bg.BackgroundColor3 = Color3_fromRGB(8, 10, 15)
    bg.BorderSizePixel = 0
    bg.Parent = sg
    local lbl = Instance_new("TextLabel")
    lbl.Name = "Status"
    lbl.Size = UDim2_new(0.8, 0, 0, 80)
    lbl.Position = UDim2_new(0.1, 0, 0.45, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 18
    lbl.TextColor3 = Color3_fromRGB(148, 163, 184)
    lbl.Text = "Kaiju City Farm — 3D Render OFF (Click 3D button in HUD to restore)"
    lbl.Parent = bg
    local parent = resolveGuiParent()
    if parent then sg.Parent = parent end
    blackoutGui = sg
    return sg
end

local function apply3dRenderState(disabled)
    CONFIG.Disable3DRender = disabled and true or false
    if CONFIG.Disable3DRender then
        ensureBlackoutGui().Enabled = true
        pcall(RunService.Set3dRenderingEnabled, RunService, false)
    else
        if blackoutGui then blackoutGui.Enabled = false end
        pcall(RunService.Set3dRenderingEnabled, RunService, true)
    end
end

local DESTROY_UNIT_VIS_CLASSES = {
    ParticleEmitter = true, Beam = true, Trail = true, Fire = true, Smoke = true,
    Sparkles = true, Highlight = true, PointLight = true, SpotLight = true,
    SurfaceLight = true, Decal = true, Texture = true, SurfaceAppearance = true,
    BillboardGui = true, SurfaceGui = true, Accessory = true, Shirt = true, Pants = true, ShirtGraphic = true,
}

local DESTROY_MAP_VIS_CLASSES = {
    Decal = true, Texture = true, SurfaceAppearance = true,
    ParticleEmitter = true, Beam = true, Trail = true,
    Fire = true, Smoke = true, Sparkles = true,
    PointLight = true, SpotLight = true, SurfaceLight = true,
}

-- Ghost-Shell Enemy Stripper (zero-closure O(1) class checks, 0 triangles, 0 bone skinning!)
local function stripEnemyModelToGhostShell(model)
    if not (model and model.Parent) then return end
    local desc = model:GetDescendants()
    for i = 1, #desc do
        local d = desc[i]
        if d.ClassName == "Animator" then
            local okT, tracks = pcall(d.GetPlayingAnimationTracks, d)
            if okT and type(tracks) == "table" then
                for j = 1, #tracks do pcall(tracks[j].Stop, tracks[j], 0) end
            end
            pcall(_destroy, d)
        end
    end
    local children = model:GetChildren()
    for i = 1, #children do
        local ch = children[i]
        if ch.Name == "HumanoidRootPart" and ch:IsA("BasePart") then
            ch.Transparency = 1
            ch.CastShadow = false
            ch.CanCollide = false
            ch.CanTouch = false
            ch.CanQuery = false
            local subs = ch:GetChildren()
            for j = 1, #subs do
                local sub = subs[j]
                local sCls = sub.ClassName
                if sCls == "BillboardGui" or sCls == "SurfaceGui" then
                    sub.Enabled = false
                else
                    pcall(_destroy, sub)
                end
            end
        elseif ch.Name ~= "AnimationController" then
            pcall(_destroy, ch)
        end
    end
end

local function stripVisualModel(model)
    if not (model and model.Parent) then return end
    local desc = model:GetDescendants()
    for i = 1, #desc do
        local d = desc[i]
        local cls = d.ClassName
        if cls == "Animator" then
            local okT, tracks = pcall(d.GetPlayingAnimationTracks, d)
            if okT and type(tracks) == "table" then
                for j = 1, #tracks do pcall(tracks[j].Stop, tracks[j], 0) end
            end
            pcall(_destroy, d)
        elseif DESTROY_UNIT_VIS_CLASSES[cls] or d:IsA("Clothing") then
            pcall(_destroy, d)
        elseif d:IsA("BasePart") then
            d.Transparency = 1
            d.CastShadow = false
            d.CanCollide = false
            d.CanTouch = false
            d.CanQuery = false
        end
    end
end

local function applyUltraFpsBoost()
    local boostOn = CONFIG.FpsBoost or CONFIG.LowRamMode
    if not boostOn then return end

    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.FogStart = 9e9
        Lighting.Brightness = 1
        local children = Lighting:GetChildren()
        for i = 1, #children do
            local eff = children[i]
            if eff:IsA("PostEffect") then
                eff.Enabled = false
            elseif eff.ClassName == "Atmosphere" or eff.ClassName == "Clouds" or eff.ClassName == "Sky" then
                pcall(_destroy, eff)
            end
        end
        if type(_sethidden) == "function" then
            pcall(_sethidden, Lighting, "Technology", Enum.Technology.Compatibility)
        end
        pcall(function()
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        end)
    end)

    local inMatch = (game.PlaceId == PLACE_IDS.MATCH) or (ReplicatedStorage:FindFirstChild("KaijuRaid") ~= nil)
    if not inMatch then return end

    if CONFIG.HideMap then
        task_spawn(function()
            pcall(function()
                local ter = Workspace:FindFirstChildOfClass("Terrain")
                if ter then ter:Clear() end
            end)
            for _, topName in ipairs({ "Debris", "ArrowPath", "IC_WeatherFX", "RangeIndicators", "Visualize", "Temp", "BindingVowsTrainArrows", "SecretTrailNPCs" }) do
                local f = Workspace:FindFirstChild(topName)
                if f then
                    local children = f:GetChildren()
                    for i = 1, #children do pcall(_destroy, children[i]) end
                end
            end
            local mapFolder = Workspace:FindFirstChild("Map")
            if mapFolder then
                local flatMat = Enum.Material.SmoothPlastic
                local list = mapFolder:GetDescendants()
                for i = 1, #list do
                    if not alive then break end
                    local d = list[i]
                    if d and d.Parent then
                        if DESTROY_MAP_VIS_CLASSES[d.ClassName] then
                            pcall(_destroy, d)
                        elseif d:IsA("BasePart") then
                            d.Transparency = 1
                            d.CastShadow = false
                            d.Material = flatMat
                            d.Reflectance = 0
                        end
                    end
                    if (i % 500) == 0 then task_wait() end
                end
            end
        end)
    end

    if CONFIG.HideEnemies then
        local function hookEnemyFolder(folderName)
            local function attach(folder)
                local children = folder:GetChildren()
                for i = 1, #children do
                    task_defer(stripEnemyModelToGhostShell, children[i])
                end
                trackConn(folder.ChildAdded:Connect(function(ch)
                    task_delay(0.06, function()
                        if alive and (CONFIG.HideEnemies or CONFIG.FpsBoost) then
                            stripEnemyModelToGhostShell(ch)
                        end
                    end)
                end))
            end
            local existing = Workspace:FindFirstChild(folderName)
            if existing then
                attach(existing)
            else
                task_spawn(function()
                    local f = Workspace:WaitForChild(folderName, 15)
                    if alive and f then attach(f) end
                end)
            end
        end
        hookEnemyFolder("NPC_Client_Models")
        hookEnemyFolder("AllyNPC_Client_Models")
    end

    if CONFIG.HideUnitVisuals then
        local function attachUnitVis(folder)
            local children = folder:GetChildren()
            for i = 1, #children do
                task_defer(stripVisualModel, children[i])
            end
            trackConn(folder.ChildAdded:Connect(function(ch)
                task_delay(0.12, function()
                    if alive and CONFIG.HideUnitVisuals then
                        stripVisualModel(ch)
                    end
                end)
            end))
        end
        local uv = Workspace:FindFirstChild("UnitVisuals")
        if uv then
            attachUnitVis(uv)
        else
            task_spawn(function()
                local f = Workspace:WaitForChild("UnitVisuals", 15)
                if alive and f then attachUnitVis(f) end
            end)
        end
    end

    for _, vfxName in ipairs({ "Effects", "Debris", "Temp", "Visualize", "RangeIndicators" }) do
        local f = Workspace:FindFirstChild(vfxName)
        if f then
            local children = f:GetChildren()
            for i = 1, #children do pcall(_destroy, children[i]) end
            trackConn(f.ChildAdded:Connect(function(ch)
                task_defer(function()
                    if alive and ch and ch.Parent then pcall(_destroy, ch) end
                end)
            end))
        end
    end
    local dmgNums = Workspace:FindFirstChild("DamageNumbers")
    if dmgNums then
        local desc = dmgNums:GetDescendants()
        for i = 1, #desc do
            if desc[i].ClassName == "BillboardGui" then desc[i].Enabled = false end
        end
        trackConn(dmgNums.DescendantAdded:Connect(function(ch)
            if alive and ch.ClassName == "BillboardGui" then ch.Enabled = false end
        end))
    end

    task_spawn(function()
        task_wait(1.5)
        local fxScriptNames = {
            SoulMovesFX = true, SoulPassiveFX = true, KaijuPassivesFX = true,
            KaijuCorpsFX = true, BeastFX = true, BaraFX = true,
            Kaiju10FX = true, MinatoPassivesFX = true, TitanSteamBudget = true, CidAtomic = true,
        }
        local ps = LocalPlayer:FindFirstChild("PlayerScripts")
        if ps then
            local desc = ps:GetDescendants()
            for i = 1, #desc do
                local d = desc[i]
                if d.ClassName == "LocalScript" and fxScriptNames[d.Name] then
                    d.Disabled = true
                end
            end
        end
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        local lgs = pg and pg:FindFirstChild("LocalGUIServices")
        if lgs then
            local desc = lgs:GetDescendants()
            for i = 1, #desc do
                local d = desc[i]
                if d.ClassName == "LocalScript" and fxScriptNames[d.Name] then
                    d.Disabled = true
                end
            end
        end
    end)
end

local function startGcPulseAndLowRam()
    applyUltraFpsBoost()
    task_spawn(function()
        while alive do
            if CONFIG.Disable3DRender then
                task_wait(CONFIG.GcPulseOffSeconds)
                if alive and CONFIG.Disable3DRender then
                    pcall(RunService.Set3dRenderingEnabled, RunService, true)
                    for _ = 1, CONFIG.GcPulseFrames do
                        RunService.RenderStepped:Wait()
                    end
                    if alive and CONFIG.Disable3DRender then
                        pcall(RunService.Set3dRenderingEnabled, RunService, false)
                    end
                end
            else
                task_wait(1.0)
            end
        end
    end)
    if CONFIG.Disable3DRender then
        apply3dRenderState(true)
    end
end

-- ============================================================================
-- 4. DATA ACCESS & GAME STATE HELPERS
-- ============================================================================
local function isLobbyPlace()
    local pid = game.PlaceId
    if pid == PLACE_IDS.LOBBY or pid == PLACE_IDS.LOBBY_TEST then
        return true
    end
    if pid == PLACE_IDS.MATCH then
        return false
    end
    return ReplicatedStorage:FindFirstChild("KaijuRaid") == nil
end

local getLocalProfile, getGameStore
do
    local _cachedProfile = nil
    local _profileLoading = false
    local _profileLastTry = 0
    function getLocalProfile()
        if _cachedProfile then return _cachedProfile end
        -- Guard Lobby Preloader readiness to prevent identity-8 72% hang in autoexec!
        if isLobbyPlace()
            and LocalPlayer:GetAttribute("Startup_ClientProfileReadySeconds") == nil
            and ReplicatedStorage:FindFirstChild("__PROFILE_SNAPSHOT_V2") == nil then
            return nil
        end
        if _profileLoading or (os_clock() - _profileLastTry) < 1.0 then return nil end
        _profileLoading = true
        _profileLastTry = os_clock()
        task_spawn(function()
            if type(_setid) == "function" then pcall(_setid, 2) end
            local ok, res = pcall(function()
                local libs = ReplicatedStorage:FindFirstChild("Libs") or ReplicatedStorage:WaitForChild("Libs", 5)
                local mod = libs and (libs:FindFirstChild("DataAccessAPIClient") or libs:WaitForChild("DataAccessAPIClient", 5))
                if not mod then return nil end
                local api = require(mod)
                return api:GetAPI():GetLocalProfileClass()
            end)
            if ok and res then
                _cachedProfile = res
            end
            _profileLoading = false
        end)
        return nil
    end

    local _cachedGameStore = nil
    local _gsLoading = false
    local _gsLastTry = 0
    function getGameStore()
        if isLobbyPlace() then return nil end
        if _cachedGameStore then return _cachedGameStore end
        if _gsLoading or (os_clock() - _gsLastTry) < 1.5 then return nil end
        _gsLoading = true
        _gsLastTry = os_clock()
        task_spawn(function()
            if type(_setid) == "function" then pcall(_setid, 2) end
            local ok, res = pcall(function()
                local gsMod = ReplicatedStorage:FindFirstChild("GameStore") or ReplicatedStorage:WaitForChild("GameStore", 5)
                if not gsMod then return nil end
                return require(gsMod)
            end)
            if ok and type(res) == "table" then
                _cachedGameStore = res
            end
            _gsLoading = false
        end)
        return nil
    end
end

local function gsGet(key, fallback)
    local gs = getGameStore()
    if not gs or type(gs.get) ~= "function" then return fallback end
    local ok, val = pcall(gs.get, key)
    if ok and val ~= nil then return val end
    return fallback
end

local function getMoney()
    local ok, val = pcall(function()
        return LocalPlayer.notSavable.money.Value
    end)
    if ok and tonumber(val) then return tonumber(val) end
    return 0
end

local function getWave()
    local w = tonumber(gsGet("CurrentWave", nil)) or tonumber(gsGet("Wave", nil))
    if w then return w end
    local ok, w2 = pcall(function()
        local v = ReplicatedStorage:FindFirstChild("Wave") or Workspace:FindFirstChild("Wave")
        return v and v.Value
    end)
    return (ok and tonumber(w2)) or 0
end

local function isMatchStarted()
    if gsGet("GameStarted", false) == true then return true end
    if getWave() >= 1 then return true end
    return false
end

local function isMatchEnded()
    if gsGet("GameFinished", false) == true then return true end
    if gsGet("GameEnded", false) == true then return true end
    return STATE.MatchEnded
end

local function getActiveDifficulty()
    if isLobbyPlace() then
        return STATE.TargetDiff or CONFIG.Difficulty
    end
    -- O(1) instant check (ZERO require / ZERO deepCopy):
    -- GameStore.get("Difficulty") returns "Raid" for Kaiju City; Act 2 = Nightmare, Act 1 = Normal!
    local scenId = gsGet("GameScenarioId", nil)
    if scenId ~= nil then
        local n = tonumber(scenId)
        if n == 2 then return "Nightmare" end
        if n == 1 then return "Normal" end
    end
    local d = gsGet("Difficulty", "")
    if d == "Normal" or d == "Nightmare" then
        return d
    end
    return CONFIG.Difficulty
end

local function getPackets()
    local ok, pk = pcall(function()
        local m = ReplicatedStorage:FindFirstChild("Packets") or ReplicatedStorage:WaitForChild("Packets", 4)
        return m and require(m) or nil
    end)
    return (ok and type(pk) == "table") and pk or nil
end

local getRegistry, getFracturesLib
do
    local _cachedRegistry = nil
    local _regLoading = false
    local _regLastTry = 0
    function getRegistry()
        if _cachedRegistry then return _cachedRegistry end
        if _regLoading or (os_clock() - _regLastTry) < 2.5 then return nil end
        _regLoading = true
        _regLastTry = os_clock()
        task_spawn(function()
            if type(_setid) == "function" then pcall(_setid, 2) end
            local ok, reg = pcall(function()
                local libs = ReplicatedStorage:FindFirstChild("Libs") or ReplicatedStorage:WaitForChild("Libs", 5)
                local mod = libs and (libs:FindFirstChild("RegistryAPI") or libs:WaitForChild("RegistryAPI", 5))
                if not mod then return nil end
                return require(mod).registry
            end)
            if ok and type(reg) == "table" then
                _cachedRegistry = reg
            end
            _regLoading = false
        end)
        return nil
    end

    -- Authoritative Daily Beast Trait Reroll (BeastCrystal) tracker
    -- Verified from ReplicatedStorage.Libs.Fractures & PlayUI.Live L2588-2607:
    --   Quests.KaijuRaid.Crystals = { Day = floor(os.time()/86400), Nightmare = 0..125, Normal = 0..50 }
    local _cachedFractures = nil
    local _fracLoading = false
    local _fracLastTry = 0
    function getFracturesLib()
        if _cachedFractures then return _cachedFractures end
        if _fracLoading or (os_clock() - _fracLastTry) < 2.5 then return nil end
        _fracLoading = true
        _fracLastTry = os_clock()
        task_spawn(function()
            if type(_setid) == "function" then pcall(_setid, 2) end
            local ok, lib = pcall(function()
                local libs = ReplicatedStorage:FindFirstChild("Libs") or ReplicatedStorage:WaitForChild("Libs", 5)
                local mod = libs and (libs:FindFirstChild("Fractures") or libs:WaitForChild("Fractures", 5))
                if not mod then return nil end
                return require(mod)
            end)
            if ok and type(lib) == "table" then
                _cachedFractures = lib
            end
            _fracLoading = false
        end)
        return nil
    end
end

local function formatResetCountdown(nowSec)
    local t = nowSec or os.time()
    local day = math.floor(t / 86400)
    local rem = math.max(0, (day + 1) * 86400 - t)
    local h = math.floor(rem / 3600)
    local m = math.floor((rem % 3600) / 60)
    if h > 0 then
        return string.format("%dh %dm", h, m)
    end
    return string.format("%dm", math.max(m, 1))
end

local function getDailyCrystalStatus()
    local frac = getFracturesLib()
    local day = (frac and type(frac.crystalDay) == "function") and frac.crystalDay() or math.floor(os.time() / 86400)
    local resetText = (frac and type(frac.crystalResetText) == "function") and frac.crystalResetText() or formatResetCountdown()

    if STATE.DailyLocalDay ~= day then
        STATE.DailyLocalDay = day
        STATE.DailyLocalGot.Nightmare = 0
        STATE.DailyLocalGot.Normal = 0
        STATE.NotifiedNmCap = false
        STATE.NotifiedFullCap = false
    end

    local nmSrv, nmCap = 0, 125
    local nrSrv, nrCap = 0, 50
    local prof = getLocalProfile()
    local kaijuRaidData = nil
    if prof then
        local okQ, qTbl = pcall(function() return prof:GetField("Quests") end)
        if okQ and type(qTbl) == "table" and type(qTbl.KaijuRaid) == "table" then
            kaijuRaidData = qTbl.KaijuRaid
        end
    end

    if frac and type(frac.crystalsToday) == "function" then
        local ok1, g1, c1 = pcall(frac.crystalsToday, kaijuRaidData, "Nightmare")
        if ok1 and tonumber(g1) then nmSrv = tonumber(g1); nmCap = tonumber(c1) or 125 end
        local ok2, g2, c2 = pcall(frac.crystalsToday, kaijuRaidData, "Normal")
        if ok2 and tonumber(g2) then nrSrv = tonumber(g2); nrCap = tonumber(c2) or 50 end
    elseif type(kaijuRaidData) == "table" and type(kaijuRaidData.Crystals) == "table" then
        local cr = kaijuRaidData.Crystals
        if tonumber(cr.Day) == day then
            nmSrv = math.clamp(math.floor(tonumber(cr.Nightmare) or 0), 0, nmCap)
            nrSrv = math.clamp(math.floor(tonumber(cr.Normal) or 0), 0, nrCap)
        end
    end

    local nmGot = math.min(nmCap, math.max(nmSrv, STATE.DailyLocalGot.Nightmare or 0))
    local nrGot = math.min(nrCap, math.max(nrSrv, STATE.DailyLocalGot.Normal or 0))
    STATE.DailyLocalGot.Nightmare = nmGot
    STATE.DailyLocalGot.Normal = nrGot

    local snap = {
        day = day,
        nmGot = nmGot,
        nmCap = nmCap,
        nrGot = nrGot,
        nrCap = nrCap,
        totalGot = nmGot + nrGot,
        totalCap = nmCap + nrCap,
        resetText = resetText,
        nmDone = (nmGot >= nmCap),
        nrDone = (nrGot >= nrCap),
        allDone = (nmGot >= nmCap and nrGot >= nrCap),
    }
    STATE.DailyCache = snap
    return snap
end

local function recordLocalDailyCrystalDrop(diffName, amount)
    local amt = tonumber(amount) or 0
    if amt <= 0 then return end
    local st = getDailyCrystalStatus()
    local key = (tostring(diffName) == "Nightmare") and "Nightmare" or "Normal"
    local cap = (key == "Nightmare") and st.nmCap or st.nrCap
    STATE.DailyLocalGot[key] = math.min(cap, (STATE.DailyLocalGot[key] or 0) + amt)
end

local function isNightmareUnlocked(podLocks)
    if type(podLocks) == "table" then
        return podLocks.Nightmare == nil
    end
    if getActiveDifficulty() == "Nightmare" then
        return true
    end
    local okQL, ql = pcall(function()
        return require(ReplicatedStorage:WaitForChild("Libs"):WaitForChild("QueueLibrary", 4))
    end)
    if okQL and type(ql) == "table" and type(ql.CheckRequirements) == "function" then
        local okReq, res = pcall(function()
            return ql:CheckRequirements(LocalPlayer, {
                GameScenarioID = 2,
                GameType = "Raid",
                MapName = "Kaiju City",
                Owner = LocalPlayer,
            })
        end)
        if okReq then
            return res == true
        end
    end
    return true
end

-- Smart daily difficulty router:
--   1) Nightmare (Act 2) until 125/125 BeastCrystals (50% chance + 2x Cores/Packs/Kafka)
--   2) Normal    (Act 1) until  50/50  BeastCrystals (25% chance, grabs remaining daily cap!)
--   3) Once 175/175 done -> follow CONFIG.AfterDailyCap ("Nightmare" | "WaitReset" | "Stop")
local function chooseTargetDifficulty(podLocks)
    local daily = getDailyCrystalStatus()
    local nmUnlocked = isNightmareUnlocked(podLocks)

    if not CONFIG.FarmDailyRerolls then
        if CONFIG.Difficulty == "Nightmare" and not nmUnlocked then
            return "Normal", "Unlocking Nightmare", daily
        end
        return CONFIG.Difficulty, "Fixed (" .. CONFIG.Difficulty .. ")", daily
    end

    if nmUnlocked and not daily.nmDone then
        return "Nightmare", string.format("Daily NM %d/%d", daily.nmGot, daily.nmCap), daily
    elseif not daily.nrDone then
        if not nmUnlocked then
            return "Normal", "Unlocking NM + Daily NR", daily
        end
        return "Normal", string.format("NM %d/%d DONE -> Daily NR %d/%d", daily.nmGot, daily.nmCap, daily.nrGot, daily.nrCap), daily
    end

    local after = string.lower(tostring(CONFIG.AfterDailyCap or "nightmare"))
    if after == "stop" then
        return "Stop", "All 175/175 Daily Rerolls DONE", daily
    elseif after == "waitreset" or after == "wait" or after == "idle" then
        return "WaitReset", "175/175 DONE — Wait 00:00 UTC (" .. daily.resetText .. ")", daily
    end
    return (nmUnlocked and "Nightmare" or "Normal"), "175/175 DONE -> Farming Cores/Packs/Kafka", daily
end

-- Auto-claim completed Daily/Unit Quests (free TraitCrystal), Daily Login, and Beast Index
local function autoClaimDailyAndQuests(inLobby)
    if not CONFIG.AutoClaimQuests then return end
    local events = ReplicatedStorage:FindFirstChild("Events")
    if not events then return end

    if inLobby then
        local uiComm = events:FindFirstChild("UiCommunication")
        if uiComm and uiComm:IsA("RemoteEvent") then
            pcall(function() uiComm:FireServer("DailyRewards/ClaimCurrentDay") end)
            pcall(function() uiComm:FireServer("BeastIndex/ClaimAllPrizes") end)
        end
    end

    local questsRemote = events:FindFirstChild("Quests")
    if not (questsRemote and questsRemote:IsA("RemoteFunction")) then return end
    local prof = getLocalProfile()
    local reg = getRegistry()
    local questsReg = reg and reg.Quests
    if not (prof and type(questsReg) == "table") then return end

    local okQ, qField = pcall(function() return prof:GetField("Quests") end)
    if not (okQ and type(qField) == "table" and type(qField.ActiveQuests) == "table") then return end

    local claimed = 0
    for qId, pts in pairs(qField.ActiveQuests) do
        if not alive then break end
        local qDef = questsReg[qId]
        local cfg = type(qDef) == "table" and qDef.configuration
        if type(cfg) == "table" then
            local need = math.max(tonumber(cfg.PointsNeeded) or 1, 0)
            local cur = tonumber(pts) or 0
            if cur >= need then
                local okC, res = pcall(function() return questsRemote:InvokeServer("ClaimQuest", qId) end)
                if okC and type(res) == "table" and res.Result == true then
                    claimed += 1
                    logLine("Claimed completed quest: " .. tostring(cfg.DisplayName or qId))
                end
                task.wait(0.20)
            end
        end
    end
    if claimed > 0 then
        logLine("AutoClaimQuests: claimed " .. claimed .. " completed quest(s)!")
    end
end

-- Seamless stage switch (Nightmare <-> Normal) directly via PlayQueue/Create + Start,
-- with automatic fallback to LobbyTeleport -> SewerPods
local function switchKaijuStage(targetDiff)
    local events = ReplicatedStorage:FindFirstChild("Events")
    local uiComm = events and events:FindFirstChild("UiCommunication")
    local playQueueEv = events and events:FindFirstChild("PlayQueue")
    local lobbyTp = events and events:FindFirstChild("LobbyTeleport")

    if targetDiff == "WaitReset" then
        logLine("Daily 175/175 DONE — returning to Lobby to wait for 00:00 UTC reset...")
        if lobbyTp and lobbyTp:IsA("RemoteEvent") then
            pcall(function() lobbyTp:FireServer("request") end)
        end
        return
    end

    local actId = (targetDiff == "Nightmare") and 2 or 1
    logLine(string.format("Switching Kaiju City stage -> %s (Act %d)...", targetDiff, actId))

    if uiComm and uiComm:IsA("RemoteEvent") and playQueueEv and playQueueEv:IsA("RemoteEvent") then
        local queueOpened = false
        local conn = playQueueEv.OnClientEvent:Connect(function(kind, data)
            if kind == "State" and type(data) == "table" then
                queueOpened = true
            end
        end)

        pcall(function()
            uiComm:FireServer("PlayQueue/Create", {
                GameScenarioID = actId,
                GameType = "Raid",
                MapName = "Kaiju City",
                MapDisplayName = "Kaiju City",
                Difficulty = targetDiff,
                FriendsOnly = true,
            })
        end)

        local t0 = os.clock()
        while alive and not queueOpened and (os.clock() - t0) < 3.5 do
            task.wait(0.15)
        end
        pcall(function() conn:Disconnect() end)

        if queueOpened then
            logLine("PlayQueue opened for Kaiju City (" .. targetDiff .. ") — firing PlayQueue/Start!")
            pcall(function() uiComm:FireServer("PlayQueue/Start") end)
            task.wait(5.0)
            if not alive then return end
        end
    end

    -- Fallback: teleport to Lobby where SewerPods auto-joins targetDiff
    logLine("PlayQueue handoff fallback -> LobbyTeleport (Lobby will auto-join " .. targetDiff .. ")...")
    if lobbyTp and lobbyTp:IsA("RemoteEvent") then
        for _ = 1, 3 do
            if not alive then break end
            pcall(function() lobbyTp:FireServer("request") end)
            task.wait(3.0)
        end
    end
end

-- ============================================================================
-- 5. UNIFIED MIDNIGHT SLATE DRAGGABLE HUD
-- ============================================================================
local function buildHud()
    if hudGui then pcall(_destroy, hudGui) end
    local parent = resolveGuiParent()
    if not parent then return end
    local old = parent:FindFirstChild("KaijuCityFarmHUD")
    if old then pcall(_destroy, old) end

    local sg = Instance_new("ScreenGui")
    sg.Name = "KaijuCityFarmHUD"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 10000
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg:SetAttribute("_AR_PROTECTED_GUI", true)

    local FULL_W, FULL_H = 324, 240
    local main = Instance_new("Frame")
    main.Name = "Main"
    main.Size = UDim2_fromOffset(FULL_W, FULL_H)
    main.Position = UDim2_new(0, 14, 0.5, -120)
    main.BackgroundColor3 = Color3_fromRGB(13, 16, 24)
    main.BackgroundTransparency = 0.04
    main.BorderSizePixel = 0
    main.ClipsDescendants = true
    main.Active = true
    local mainCorner = Instance_new("UICorner")
    mainCorner.CornerRadius = UDim_new(0, 10)
    mainCorner.Parent = main
    local st = Instance_new("UIStroke")
    st.Color = Color3_fromRGB(56, 189, 248)
    st.Thickness = 1.3
    st.Parent = main
    main.Parent = sg

    local header = Instance_new("Frame")
    header.Name = "Header"
    header.Size = UDim2_new(1, 0, 0, 30)
    header.BackgroundColor3 = Color3_fromRGB(20, 25, 38)
    header.BorderSizePixel = 0
    header.Parent = main
    local hCorner = Instance_new("UICorner")
    hCorner.CornerRadius = UDim_new(0, 10)
    hCorner.Parent = header

    local title = Instance_new("TextLabel")
    title.Size = UDim2_new(1, -44, 1, 0)
    title.Position = UDim2_fromOffset(10, 0)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 12
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = Color3_fromRGB(241, 245, 249)
    title.Text = "KAIJU CITY FARM v3.0 [" .. CONFIG.Strategy .. "]"
    title.Parent = header

    local minBtn = Instance_new("TextButton")
    minBtn.Size = UDim2_fromOffset(22, 20)
    minBtn.Position = UDim2_new(1, -28, 0.5, -10)
    minBtn.BackgroundColor3 = Color3_fromRGB(30, 41, 59)
    minBtn.BorderSizePixel = 0
    minBtn.Font = Enum.Font.GothamBold
    minBtn.TextSize = 12
    minBtn.TextColor3 = Color3_fromRGB(226, 232, 240)
    minBtn.Text = "-"
    minBtn.Parent = header
    local minCorner = Instance_new("UICorner")
    minCorner.CornerRadius = UDim_new(0, 5)
    minCorner.Parent = minBtn

    local body = Instance_new("Frame")
    body.Name = "Body"
    body.Size = UDim2_new(1, 0, 1, -30)
    body.Position = UDim2_fromOffset(0, 30)
    body.BackgroundTransparency = 1
    body.Parent = main

    local stats = Instance_new("TextLabel")
    stats.Name = "Stats"
    stats.Size = UDim2_new(1, -20, 0, 162)
    stats.Position = UDim2_fromOffset(10, 6)
    stats.BackgroundTransparency = 1
    stats.Font = Enum.Font.Code
    stats.TextSize = 12
    stats.TextWrapped = true
    stats.TextXAlignment = Enum.TextXAlignment.Left
    stats.TextYAlignment = Enum.TextYAlignment.Top
    stats.TextColor3 = Color3_fromRGB(226, 232, 240)
    stats.Text = "Initializing..."
    stats.Parent = body
    hudRefs.stats = stats

    local function makeBtn(text, x, w, col, cb)
        local b = Instance_new("TextButton")
        b.Size = UDim2_fromOffset(w, 26)
        b.Position = UDim2_fromOffset(x, 174)
        b.BackgroundColor3 = col
        b.BorderSizePixel = 0
        b.Font = Enum.Font.GothamBold
        b.TextSize = 11
        b.TextColor3 = Color3_fromRGB(241, 245, 249)
        b.Text = text
        local btnCorner = Instance_new("UICorner")
        btnCorner.CornerRadius = UDim_new(0, 6)
        btnCorner.Parent = b
        b.Parent = body
        trackConn(b.Activated:Connect(cb))
        return b
    end

    hudRefs.pauseBtn = makeBtn("Pause", 10, 68, Color3_fromRGB(22, 163, 74), function()
        CONFIG.Enabled = not CONFIG.Enabled
        setProp(hudRefs.pauseBtn, "Text", CONFIG.Enabled and "Pause" or "Resume")
        setProp(hudRefs.pauseBtn, "BackgroundColor3", CONFIG.Enabled and Color3_fromRGB(22, 163, 74) or Color3_fromRGB(180, 83, 9))
    end)

    hudRefs.renderBtn = makeBtn(CONFIG.Disable3DRender and "3D: OFF" or "3D: ON", 84, 70, Color3_fromRGB(14, 116, 144), function()
        apply3dRenderState(not CONFIG.Disable3DRender)
        setProp(hudRefs.renderBtn, "Text", CONFIG.Disable3DRender and "3D: OFF" or "3D: ON")
    end)

    hudRefs.chaosBtn = makeBtn(CONFIG.AutoChaos and "Chaos:ON" or "Chaos:OFF", 160, 80, Color3_fromRGB(88, 62, 168), function()
        CONFIG.AutoChaos = not CONFIG.AutoChaos
        setProp(hudRefs.chaosBtn, "Text", CONFIG.AutoChaos and "Chaos:ON" or "Chaos:OFF")
    end)

    makeBtn("Stop", 246, 68, Color3_fromRGB(185, 28, 28), function()
        cleanup()
    end)

    -- Smooth Drag Controller (replaces broken deprecated Frame.Draggable = true)
    local dragging, dragStart, startPos = false, nil, nil
    trackConn(header.InputBegan:Connect(function(inp)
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
            local d = inp.Position - dragStart
            main.Position = UDim2_new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end))
    trackConn(UserInputService.InputEnded:Connect(function(inp)
        local ut = inp.UserInputType
        if ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Touch then
            dragging = false
        end
    end))

    local collapsed = false
    trackConn(minBtn.Activated:Connect(function()
        collapsed = not collapsed
        body.Visible = not collapsed
        minBtn.Text = collapsed and "+" or "-"
        main.Size = UDim2_fromOffset(FULL_W, collapsed and 30 or FULL_H)
    end))

    trackConn(UserInputService.InputBegan:Connect(function(inp, gp)
        if gp then return end
        if inp.KeyCode == Enum.KeyCode.Insert then
            sg.Enabled = not sg.Enabled
        elseif inp.KeyCode == Enum.KeyCode.End then
            cleanup()
        end
    end))

    sg.Parent = parent
    hudGui = sg
end

local function refreshHud()
    if not hudRefs.stats then return end
    local elapsed = math_max(0, math_floor(os_clock() - STATE.RunStartClock))
    local avgStr = STATE.SessionWins > 0 and string_format("%dm%02ds", math_floor((STATE.TotalRunSec / STATE.SessionWins) / 60), math_floor((STATE.TotalRunSec / STATE.SessionWins) % 60)) or "--"
    local daily = STATE.DailyCache or {
        nmGot = STATE.DailyLocalGot.Nightmare or 0,
        nmCap = 125,
        nrGot = STATE.DailyLocalGot.Normal or 0,
        nrCap = 50,
        resetText = formatResetCountdown(),
    }
    local diffLabel = tostring(STATE.ActiveDiff or (isLobbyPlace() and (STATE.TargetDiff or CONFIG.Difficulty) or CONFIG.Difficulty))
    local txt = string_format(
        "Phase: %s (%s) | W%d/30 | %d¥\nDaily: NM %d/%d | NR %d/%d (%s)\nClass: %s | SP: %d | Shrooms: %d\nCmdr: %s | Chaos: %s | %02d:%02d\nRuns: %d (W:%d) | Avg: %s\nDrops: %d Cores | %d Packs | %d Cry\nRare: %d Kafka | %d No.9 Core\n> %s",
        STATE.Phase,
        diffLabel,
        STATE.Wave,
        math_floor(STATE.Money),
        daily.nmGot, daily.nmCap, daily.nrGot, daily.nrCap, daily.resetText,
        tostring(STATE.Class or CONFIG.KaijuClass),
        STATE.SP,
        STATE.MushroomsCleared,
        STATE.CommanderDone and "ACTIVE" or (STATE.CommanderPend and "WAIT" or "-"),
        CONFIG.AutoChaos and "ON" or "OFF",
        math_floor(elapsed / 60), elapsed % 60,
        STATE.SessionRuns, STATE.SessionWins, avgStr,
        STATE.TotalCores, STATE.TotalPacks, STATE.TotalCrystals,
        STATE.TotalKafkas, STATE.TotalNo9Cores,
        string_sub(STATE.LastStatus, 1, 44)
    )
    setProp(hudRefs.stats, "Text", txt)
    if blackoutGui and blackoutGui.Enabled then
        local fr = blackoutGui:FindFirstChild("Frame")
        local lbl = fr and fr:FindFirstChild("Status")
        if lbl then
            setProp(lbl, "Text", string_format("Kaiju City %s · W%d/30 · Daily NM %d/%d | NR %d/%d (%s) · Runs:%d (W:%d) · Packs:%d · Kafka:%d",
                diffLabel, STATE.Wave, daily.nmGot, daily.nmCap, daily.nrGot, daily.nrCap, daily.resetText, STATE.SessionRuns, STATE.SessionWins, STATE.TotalPacks, STATE.TotalKafkas))
        end
    end
end

-- ============================================================================
-- 6. DISCORD WEBHOOK (POLOSKAHUB FORMAT + HTTP 429 RETRY)
-- ============================================================================
local function countInventoryItem(itemName)
    local prof = getLocalProfile()
    if not prof then return nil end
    local okI, inv = pcall(function() return prof:GetField("Inventory") end)
    if not (okI and type(inv) == "table" and type(inv.Items) == "table") then return nil end

    local direct = inv.Items[itemName]
    if type(direct) == "number" then
        return math_floor(direct)
    end

    -- Handle both name-keyed ({ [itemName] = { Count = N } }) and UUID-keyed entries in one pass (avoids 2x double-counting!)
    local total = 0
    local targetLower = string_lower(itemName)
    for k, entry in pairs(inv.Items) do
        if type(entry) == "table" then
            local eName = tostring(entry.Name or entry.ItemName or entry.Id or "")
            if k == itemName or string_lower(tostring(k)) == targetLower or eName == itemName or string_lower(eName) == targetLower then
                total += tonumber(entry.Count) or tonumber(entry.Amount) or tonumber(entry.Quantity) or 1
            end
        elseif k == itemName and tonumber(entry) then
            total += tonumber(entry)
        end
    end
    return math_floor(total)
end

local sendRunWebhook
do
local function httpPostJson(url, bodyTable)
    if not url or url == "" then return false end
    local req = (type(syn) == "table" and syn.request)
        or (type(http) == "table" and http.request)
        or http_request
        or request
    if type(req) ~= "function" then return false end
    local okEnc, payload = pcall(HttpService.JSONEncode, HttpService, bodyTable)
    if not okEnc or type(payload) ~= "string" then return false end

    for attempt = 0, 2 do
        local okReq, res = pcall(req, {
            Url     = url,
            Method  = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body    = payload,
        })
        if not okReq then return false end
        local code = (type(res) == "table") and tonumber(res.StatusCode) or 200
        if code >= 200 and code < 300 then
            return true
        elseif code == 429 and attempt < 2 then
            local retryAfter = 2.0
            if type(res.Body) == "string" and res.Body ~= "" then
                local okJ, j = pcall(HttpService.JSONDecode, HttpService, res.Body)
                if okJ and type(j) == "table" and tonumber(j.retry_after) then
                    retryAfter = math_clamp(tonumber(j.retry_after) + 0.3, 0.5, 15.0)
                end
            end
            task_wait(retryAfter)
        elseif attempt < 2 then
            task_wait(1.2 * (attempt + 1))
        end
    end
    return false
end

local function fmtInt(n)
    local num = math.floor(tonumber(n) or 0)
    local sign = num < 0 and "-" or ""
    local s = tostring(math.abs(num))
    local out = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1,")))
    if string.sub(out, 1, 1) == "," then
        out = string.sub(out, 2)
    end
    return sign .. out
end

local function fmtClockMS(sec)
    local t = math.max(0, math.floor(tonumber(sec) or 0))
    return string.format("%d:%02d", math.floor(t / 60), t % 60)
end

local function calcRequiredPlayerXp(level)
    local lvl = math.max(0, math.floor(tonumber(level) or 0))
    local okGF, gf = pcall(function()
        local libs = ReplicatedStorage:FindFirstChild("Libs")
        local mod = libs and libs:FindFirstChild("GameFunctions")
        return mod and require(mod) or nil
    end)
    if okGF and type(gf) == "table" and type(gf.CalculateEXPFromLevel) == "function" then
        local ok, req = pcall(gf.CalculateEXPFromLevel, gf, lvl)
        if ok and type(req) == "number" and req > 0 then
            return math.floor(req + 0.5)
        end
    end
    return math.floor(((lvl + 1) ^ 2) / 10 + 70 + 0.5)
end

local function buildPlayerText()
    local playerLabel = CONFIG.HidePlayer and ("||" .. LocalPlayer.Name .. "||") or LocalPlayer.Name
    local lvl, curXp = nil, nil
    local prof = getLocalProfile()
    if prof then
        local okL, lv = pcall(function() return prof:GetField("Level") end)
        local okX, xv = pcall(function() return prof:GetField("XP") end)
        if okL and tonumber(lv) then lvl = math.floor(tonumber(lv)) end
        if okX and tonumber(xv) then curXp = math.floor(tonumber(xv)) end
    end
    if not lvl then
        local ls = LocalPlayer:FindFirstChild("leaderstats")
        local v = ls and ls:FindFirstChild("Level")
        if v and tonumber(v.Value) then lvl = math.floor(tonumber(v.Value)) end
    end
    local reqXp = lvl and calcRequiredPlayerXp(lvl) or nil
    return string.format(
        "%s - %s level [%s/%s XP]",
        playerLabel,
        lvl and tostring(lvl) or "?",
        curXp and fmtInt(curXp) or "?",
        reqXp and fmtInt(reqXp) or "?"
    )
end

local function readMatchDamageAndKills()
    local dmg, kills = nil, nil
    local ns = LocalPlayer:FindFirstChild("notSavable")
    if ns then
        local dObj = ns:FindFirstChild("damage")
        if dObj and dObj:IsA("ValueBase") and tonumber(dObj.Value) then
            dmg = math.max(0, math.floor(tonumber(dObj.Value)))
        end
        local kObj = ns:FindFirstChild("kills")
        if kObj and kObj:IsA("ValueBase") and tonumber(kObj.Value) then
            kills = math.max(0, math.floor(tonumber(kObj.Value)))
        end
    end
    if dmg == nil or kills == nil then
        local sumD, sumK = 0, 0
        local placedFolder = Workspace:FindFirstChild("UnitsPlaced")
        if placedFolder then
            for _, u in ipairs(placedFolder:GetChildren()) do
                local cfg = u:FindFirstChild("configuration")
                local owner = cfg and cfg:FindFirstChild("Owner")
                local isMine = false
                if owner then
                    if owner:IsA("StringValue") then
                        isMine = (owner.Value == LocalPlayer.Name)
                    elseif owner:IsA("ObjectValue") then
                        isMine = (owner.Value == LocalPlayer)
                    end
                end
                if isMine then
                    local td = cfg and cfg:FindFirstChild("TotalDamage")
                    if td and td:IsA("ValueBase") and tonumber(td.Value) then
                        sumD += math.max(0, math.floor(tonumber(td.Value)))
                    end
                    local tk = tonumber(u:GetAttribute("Eliminations")) or tonumber(u:GetAttribute("Takedowns")) or 0
                    sumK += math.max(0, math.floor(tk))
                end
            end
        end
        if dmg == nil then dmg = sumD end
        if kills == nil then kills = sumK end
    end
    return dmg or 0, kills or 0
end

local function readCurrencies()
    local gems, gold = nil, nil
    local prof = getLocalProfile()
    if prof then
        local okC, cur = pcall(function() return prof:GetField("Currencies") end)
        if okC and type(cur) == "table" then
            if tonumber(cur.Gems) then gems = math.floor(tonumber(cur.Gems)) end
            if tonumber(cur.Gold) then gold = math.floor(tonumber(cur.Gold)) end
        end
    end
    return gems, gold
end

local function buildBoardUnitsAndSuitText()
    local lines = {}
    local metaByUuid = {}
    local metaByName = {}
    local prof = getLocalProfile()
    local reg = getRegistry()
    local unitsReg = reg and reg.Units
    if prof then
        local okS, sb = pcall(function() return prof:GetField("Slotbar") end)
        if okS and type(sb) == "table" then
            for _, entry in pairs(sb) do
                if type(entry) == "table" and type(entry.UnitName) == "string" then
                    local uDef = unitsReg and unitsReg[entry.UnitName]
                    local cfg = uDef and uDef.configuration or {}
                    local disp = cfg.DisplayName or entry.UnitName
                    local tr = formatTraitsList(entry.Traits)
                    local isFarm = (cfg.Archetype == "Farm" or cfg.UnitType == "Farm"
                        or string.find(string.lower(entry.UnitName .. " " .. disp), "speedwagon", 1, true) ~= nil
                        or string.find(string.lower(entry.UnitName .. " " .. disp), "speedcart", 1, true) ~= nil
                        or string.find(string.lower(entry.UnitName .. " " .. disp), "bulma", 1, true) ~= nil)
                    local info = { display = disp, trait = tr, isFarm = isFarm }
                    if entry.UUID then metaByUuid[entry.UUID] = info end
                    metaByName[entry.UnitName] = info
                end
            end
        end
    end

    local placedFolder = Workspace:FindFirstChild("UnitsPlaced")
    if placedFolder then
        local buckets = {}
        for _, m in ipairs(placedFolder:GetChildren()) do
            if m:IsA("Model") then
                local cfg = m:FindFirstChild("configuration")
                local owner = cfg and cfg:FindFirstChild("Owner")
                local isMine = false
                if owner then
                    if owner:IsA("StringValue") then isMine = (owner.Value == LocalPlayer.Name)
                    elseif owner:IsA("ObjectValue") then isMine = (owner.Value == LocalPlayer) end
                end
                if isMine then
                    local uuid = m:GetAttribute("UUID")
                    local info = (uuid and metaByUuid[uuid]) or metaByName[m.Name]
                    if not (info and info.isFarm) then
                        local uDisp = (info and info.display) or m.Name
                        local cu = cfg and cfg:FindFirstChild("CurrentUpgrade")
                        local upg = (cu and math.floor(tonumber(cu.Value) or 0)) or 0
                        local tr = (info and info.trait) or ""
                        local key = uDisp .. "|" .. tostring(upg) .. "|" .. tr
                        local b = buckets[key]
                        if not b then
                            b = { unit = uDisp, upgrade = upg, trait = tr, count = 0 }
                            buckets[key] = b
                        end
                        b.count += 1
                    end
                end
            end
        end
        local list = {}
        for _, b in pairs(buckets) do table.insert(list, b) end
        table.sort(list, function(a, b)
            if a.upgrade ~= b.upgrade then return a.upgrade > b.upgrade end
            if a.count ~= b.count then return a.count > b.count end
            return a.unit < b.unit
        end)
        for _, b in ipairs(list) do
            local trPart = (b.trait ~= "") and (" [" .. b.trait .. "]") or ""
            local cntPart = (b.count > 1) and (" x" .. tostring(b.count)) or ""
            table.insert(lines, string.format("%s: Lv. %d%s%s", b.unit, b.upgrade, trPart, cntPart))
        end
    end

    table.insert(lines, string.format("Class: %s (Shrooms: %d)", tostring(STATE.Class or CONFIG.KaijuClass), STATE.MushroomsCleared))
    local suitParts = {}
    for _, nodeId in ipairs({ "Muscles", "Neural", "Efficiency", "Sensors", "Core", "Reinforced", "Precision", "Recovery", "Sync", "Overdrive", "Adaptive", "Amplification", "Tactical" }) do
        local rk = tonumber(STATE.SuitNodes[nodeId]) or 0
        if rk > 0 then
            table.insert(suitParts, string.format("%s R%d", nodeId, rk))
        end
    end
    if #suitParts > 0 then
        table.insert(lines, "Suit: " .. table.concat(suitParts, ", "))
    end
    return (#lines > 0) and table.concat(lines, "\n") or "No placed unit data"
end

function sendRunWebhook(won, durationSec, earned, unitEquipLines, rareDrops, xpEarned)
    if CONFIG.WebhookUrl == "" then return end
    if won and not CONFIG.WebhookOnVictory then return end
    if (not won) and not CONFIG.WebhookOnDefeat then return end

    local isJackpot = (#rareDrops > 0)
    local activeDiff = getActiveDifficulty()
    local color = isJackpot and 0xFFD23F or (won and 0x57F287 or 0xED4245)
    local title = isJackpot
        and string.format("JACKPOT! %s - Anime Reborn", won and "VICTORY" or "DEFEAT")
        or string.format("%s - Anime Reborn", won and "VICTORY" or "DEFEAT")

    local ownedCores  = countInventoryItem("KaijuCores")
    local ownedPacks  = countInventoryItem("BeastPack")
    local ownedBeast  = countInventoryItem("BeastCrystal")
    local ownedTrait  = countInventoryItem("TraitCrystal")
    local gems, gold  = readCurrencies()
    local daily       = getDailyCrystalStatus()
    local dmg, kills  = readMatchDamageAndKills()

    local balLines = {}
    if ownedCores ~= nil then table.insert(balLines, "Kaiju Cores: " .. fmtInt(ownedCores)) end
    if ownedPacks ~= nil then table.insert(balLines, "Beast Pack: " .. fmtInt(ownedPacks)) end
    if ownedBeast ~= nil then
        table.insert(balLines, string.format(
            "Beast Crystal: %s (Daily NM %d/%d | NR %d/%d · %d/%d)",
            fmtInt(ownedBeast), daily.nmGot, daily.nmCap, daily.nrGot, daily.nrCap, daily.totalGot, daily.totalCap
        ))
    else
        table.insert(balLines, string.format(
            "Daily Rerolls: NM %d/%d | NR %d/%d (%d/%d)",
            daily.nmGot, daily.nmCap, daily.nrGot, daily.nrCap, daily.totalGot, daily.totalCap
        ))
    end
    if gems ~= nil then table.insert(balLines, "Gems: " .. fmtInt(gems)) end
    if gold ~= nil then table.insert(balLines, "Gold: " .. fmtInt(gold)) end
    if ownedTrait ~= nil then table.insert(balLines, "Trait Crystal: " .. fmtInt(ownedTrait)) end

    local rewLines = {}
    if (earned.cores or 0) > 0 then
        local ownPart = ownedCores and (" **[" .. fmtInt(ownedCores) .. "]**") or ""
        table.insert(rewLines, string.format("+%s Kaiju Cores%s", fmtInt(earned.cores), ownPart))
    end
    if (earned.packs or 0) > 0 then
        local ownPart = ownedPacks and (" **[" .. fmtInt(ownedPacks) .. "]**") or ""
        table.insert(rewLines, string.format("+%s Beast Pack%s", fmtInt(earned.packs), ownPart))
    end
    if (earned.crystals or 0) > 0 then
        local ownPart = ownedBeast and (" **[" .. fmtInt(ownedBeast) .. "]**") or ""
        table.insert(rewLines, string.format("+%s Beast Crystal%s (Session: +%s)", fmtInt(earned.crystals), ownPart, fmtInt(STATE.TotalCrystals)))
    end
    if (earned.traitCrystals or 0) > 0 then
        local ownPart = ownedTrait and (" **[" .. fmtInt(ownedTrait) .. "]**") or ""
        table.insert(rewLines, string.format("+%s Trait Crystal%s", fmtInt(earned.traitCrystals), ownPart))
    end
    if tonumber(xpEarned) and tonumber(xpEarned) > 0 then
        table.insert(rewLines, string.format("+%s Player EXP", fmtInt(xpEarned)))
    end

    local losses = math.max(0, STATE.SessionRuns - STATE.SessionWins)
    local wr = STATE.SessionRuns > 0 and math.floor((STATE.SessionWins / STATE.SessionRuns) * 100 + 0.5) or 0
    local macroLabel = string.format("Kaiju %s Auto", activeDiff)
    local diagLine = ""
    if (not won) and (dmg == 0 or (STATE.TickErrCount or 0) > 0) and (STATE.LastTickError or "") ~= "" then
        diagLine = string.format("\nErr(%d): `%s`", STATE.TickErrCount or 0, string.sub(tostring(STATE.LastTickError), 1, 90))
    elseif (not won) and dmg == 0 then
        diagLine = string.format("\nDebug: `%s`", string.sub(tostring(STATE.LastStatus or "-"), 1, 90))
    end

    local fields = {
        {
            name = "Player",
            value = buildPlayerText(),
            inline = false,
        },
        {
            name = "Balances",
            value = (#balLines > 0) and table.concat(balLines, "\n") or "Unavailable",
            inline = false,
        },
        {
            name = "Rewards",
            value = (#rewLines > 0) and table.concat(rewLines, "\n") or "None",
            inline = false,
        },
        {
            name = "Units / Equipment",
            value = (#unitEquipLines > 0) and table.concat(unitEquipLines, "\n") or "None",
            inline = false,
        },
        {
            name = "Match stats",
            value = string.format(
                "Time: **%s**\nDamage: **%s**\nKills: **%s**\nMacro: `%s`\nSession: **%dW / %dL (%d%%)**%s",
                fmtClockMS(durationSec),
                fmtInt(dmg),
                fmtInt(kills),
                macroLabel,
                STATE.SessionWins, losses, wr, diagLine
            ),
            inline = false,
        },
        {
            name = "Units",
            value = buildBoardUnitsAndSuitText(),
            inline = false,
        },
    }

    local content = ""
    local allowedMentions = nil
    if isJackpot then
        if CONFIG.DiscordUserId ~= "" then
            content = "<@" .. CONFIG.DiscordUserId .. "> " .. table.concat(rareDrops, ", ")
            allowedMentions = { users = { CONFIG.DiscordUserId } }
        elseif CONFIG.PingText ~= "" then
            content = CONFIG.PingText .. " " .. table.concat(rareDrops, ", ")
        end
    end

    local body = {
        username = "PoloskaHub",
        content = content ~= "" and content or nil,
        allowed_mentions = allowedMentions,
        embeds = {
            {
                title = title,
                description = string.format("**Kaiju City** - Wave %d/30 - Raid - %s", STATE.Wave, activeDiff),
                color = color,
                fields = fields,
                footer = { text = "PoloskaHub" },
            }
        }
    }
    task_spawn(httpPostJson, CONFIG.WebhookUrl, body)
end
end

-- ============================================================================
-- 7. LOBBY AUTOMATION (CODES + GOLD BEAST PACKS + SEWER POD AUTO-JOIN)
-- ============================================================================
local function autoRedeemCodes()
    if not CONFIG.AutoCodes then return end
    local events = ReplicatedStorage:FindFirstChild("Events") or ReplicatedStorage:WaitForChild("Events", 10)
    local uiComm = events and events:FindFirstChild("UiCommunication")
    if not (uiComm and uiComm:IsA("RemoteEvent")) then return end

    local tried = {}
    local cacheFile = "cg_codes_" .. tostring(LocalPlayer.UserId) .. ".json"
    if isfile and readfile then
        local okE, ex = pcall(isfile, cacheFile)
        if okE and ex then
            local okR, raw = pcall(readfile, cacheFile)
            if okR and type(raw) == "string" and raw ~= "" then
                local okD, tbl = pcall(HttpService.JSONDecode, HttpService, raw)
                if okD and type(tbl) == "table" then
                    for _, c in pairs(tbl) do
                        if type(c) == "string" then tried[string.lower(c)] = true end
                    end
                end
            end
        end
    end

    local prof = getLocalProfile()
    if prof then
        local okR, rList = pcall(function() return prof:GetField("RedeemedCodes") end)
        if okR and type(rList) == "table" then
            for _, c in pairs(rList) do
                if type(c) == "string" then tried[string.lower(c)] = true end
            end
        end
    end

    local queue = {}
    for _, c in ipairs(DEFAULT_CODES) do
        local trim = string.match(c, "^%s*(.-)%s*$")
        if trim and trim ~= "" and not tried[string.lower(trim)] then
            table.insert(queue, trim)
        end
    end
    if #queue == 0 then return end

    logLine("AutoCodes: redeeming " .. #queue .. " new codes...")
    for _, code in ipairs(queue) do
        if not alive then break end
        local waitEnd = os.clock() + 3.5
        while alive and LocalPlayer:GetAttribute("CodeRedeemCooldown") and os.clock() < waitEnd do
            task.wait(0.15)
        end
        pcall(function() uiComm:FireServer("Codes/RedeemCode", code) end)
        tried[string.lower(code)] = true
        task.wait(0.65)
    end

    if writefile then
        local arr = {}
        for k in pairs(tried) do table.insert(arr, k) end
        table.sort(arr)
        local okEnc, js = pcall(HttpService.JSONEncode, HttpService, arr)
        if okEnc then pcall(writefile, cacheFile, js) end
    end
end

local runAllLobbyGoldShops, needsGoldShopLobbyDetour
do
local function getCurrentGoldShopRotation()
    local okM, mLib = pcall(function()
        return require(ReplicatedStorage.Libs.MerchantLib)
    end)
    if okM and type(mLib) == "table" and type(mLib.GetTime) == "function" then
        local okT, res = pcall(mLib.GetTime, mLib)
        if okT and type(res) == "table" and tonumber(res.Time) then
            return math.floor(tonumber(res.Time))
        end
    end
    return math.floor(os.time() / 14400)
end

local function getGoldShopCachePath()
    return "kaiju_gold_shop_" .. tostring(LocalPlayer.UserId) .. ".json"
end

local function readGoldShopCheckedRotation()
    if not (isfile and readfile) then return nil end
    local p = getGoldShopCachePath()
    if not isfile(p) then return nil end
    local okR, raw = pcall(readfile, p)
    if not (okR and type(raw) == "string" and #raw > 0) then return nil end
    local okD, dec = pcall(HttpService.JSONDecode, HttpService, raw)
    if okD and type(dec) == "table" and tonumber(dec.rotation) then
        return math.floor(tonumber(dec.rotation))
    end
    return nil
end

local function writeGoldShopCheckedRotation(rot)
    if not writefile then return end
    local okEnc, js = pcall(HttpService.JSONEncode, HttpService, { rotation = tonumber(rot) or 0, ts = os.time() })
    if okEnc then
        pcall(writefile, getGoldShopCachePath(), js)
    end
end

local function getProfileGold()
    local prof = getLocalProfile()
    if not prof then return 0, prof end
    local okG, cur = pcall(function() return prof:GetField("Currencies") end)
    if okG and type(cur) == "table" then
        return tonumber(cur.Gold) or 0, prof
    end
    return 0, prof
end

local function autoBuyGoldBeastPacks()
    if not CONFIG.AutoBuyGoldPacks then return end
    local gold, prof = getProfileGold()
    if gold < 10000 then return end

    local events = ReplicatedStorage:FindFirstChild("Events")
    local shopRemote = (events and events:FindFirstChild("BeastPackShop"))
        or ReplicatedStorage:FindFirstChild("BeastPackShop")
    if not (shopRemote and shopRemote:IsA("RemoteFunction")) then return end

    local okShop, shopLib = pcall(function()
        return require(ReplicatedStorage.Libs.BeastPackShop)
    end)
    local bought = 0
    local stock = 5
    if okShop and type(shopLib) == "table" and prof then
        local okRot, rot = pcall(shopLib.rotation)
        local okF, field = pcall(function() return prof:GetField(shopLib.FIELD or "BeastPackShop") end)
        if okRot and okF then
            bought = shopLib.boughtIn(field, rot)
            stock = tonumber(shopLib.STOCK) or 5
        end
    end
    local canBuy = math.min(stock - bought, math.floor(gold / 10000))
    if canBuy > 0 then
        logLine(string.format("Buying %d Gold BeastPacks from Sewer Merchant...", canBuy))
        local okB, res = pcall(function() return shopRemote:InvokeServer("Buy", canBuy) end)
        if okB then
            logLine("Gold BeastPack buy result: " .. tostring(type(res) == "table" and (res.ok or res.message) or res))
        end
    end
end

-- Traveling Merchant (Jay's Shop): buy ONLY Gold offers for TraitCrystal (rerolls) & PotentialKey (non-Frost!)
local GOLD_MERCHANT_PRIORITY = { "TraitCrystal", "PotentialKey" }

local function autoBuyGoldMerchantItems()
    if not (CONFIG.AutoBuyGoldPacks and CONFIG.AutoBuyGoldMerchant) then return end
    local gold, prof = getProfileGold()
    if gold < 5000 then return end

    local events = ReplicatedStorage:FindFirstChild("Events")
    local merchantRemote = events and events:FindFirstChild("Merchant")
    if not (merchantRemote and merchantRemote:IsA("RemoteFunction")) then return end

    local okGet, items = pcall(function() return merchantRemote:InvokeServer("GetItems") end)
    if not (okGet and type(items) == "table") then return end

    local itemsBought = {}
    if prof then
        local okB, mb = pcall(function() return prof:GetField("MerchantItemsBought") end)
        if okB and type(mb) == "table" and type(mb.ItemsBought) == "table" then
            itemsBought = mb.ItemsBought
        end
    end

    for _, itemName in ipairs(GOLD_MERCHANT_PRIORITY) do
        local offer = items[itemName]
        if type(offer) == "table" then
            local costType = tostring(offer.CostType or "Gold")
            local cost = tonumber(offer.Cost) or 0
            local stock = math.floor(tonumber(offer.Amount) or 0)
            local alreadyBought = math.floor(tonumber(itemsBought[itemName]) or 0)
            local stockLeft = math.max(0, stock - alreadyBought)
            gold = getProfileGold()
            if costType == "Gold" and cost > 0 and stockLeft > 0 and gold >= cost then
                local qty = math.min(stockLeft, math.floor(gold / cost))
                if qty > 0 then
                    logLine(string.format("Buying %dx %s from Merchant (%d Gold)...", qty, itemName, qty * cost))
                    local okBuy, res = pcall(function() return merchantRemote:InvokeServer("BuyItem", itemName, qty) end)
                    if okBuy and type(res) == "table" then
                        logLine(string.format("Merchant %s result: ok=%s msg=%s", itemName, tostring(res.Result), tostring(res.Message or "")))
                    end
                    task.wait(0.25)
                end
            end
        end
    end
end

function runAllLobbyGoldShops()
    pcall(autoBuyGoldBeastPacks)
    pcall(autoBuyGoldMerchantItems)
    writeGoldShopCheckedRotation(getCurrentGoldShopRotation())
end

function needsGoldShopLobbyDetour()
    if not (CONFIG.AutoBuyGoldPacks and CONFIG.AutoBuyGoldDetour) then return false end
    local gold, prof = getProfileGold()
    if gold < 5000 then return false end
    local rot = getCurrentGoldShopRotation()
    if readGoldShopCheckedRotation() ~= rot then
        return true
    end
    if prof and gold >= 10000 then
        local okShop, shopLib = pcall(function() return require(ReplicatedStorage.Libs.BeastPackShop) end)
        local okF, field = pcall(function() return prof:GetField("BeastPackShop") end)
        if okShop and type(shopLib) == "table" and okF then
            local bought = shopLib.boughtIn(field, rot)
            local stock = tonumber(shopLib.STOCK) or 5
            if bought < stock then return true end
        end
    end
    return false
end
end

-- Opt-in: spend KaijuCores on BeastCrystal in Beast Trials Shop (FracturesShop, 150 Cores ea, stock 500)
local function autoBuyShopBeastCrystals()
    if not CONFIG.AutoBuyShopCrystals then return end
    local events = ReplicatedStorage:FindFirstChild("Events")
    local uiComm = events and events:FindFirstChild("UiCommunication")
    local prof = getLocalProfile()
    if not (uiComm and uiComm:IsA("RemoteEvent") and prof) then return end

    local cores = countInventoryItem("KaijuCores") or 0
    if cores < 150 then return end

    local bought = 0
    local okShop, shopData = pcall(function() return prof:GetField("RaidShopData") end)
    if okShop and type(shopData) == "table" then
        local mapTbl = shopData["Kaiju City"]
        if type(mapTbl) == "table" then
            bought = tonumber(mapTbl.BeastCrystal) or 0
        end
    end
    local stockLeft = math.max(0, 500 - bought)
    local qty = math.min(stockLeft, math.floor(cores / 150))
    if qty > 0 then
        logLine(string.format("Buying %d BeastCrystal(s) from FracturesShop (%d KaijuCores)...", qty, qty * 150))
        pcall(function() uiComm:FireServer("FracturesShop/BuyItem", "Kaiju City", "BeastCrystal", qty) end)
        task.wait(0.8)
    end
end

local function tryLobbyPlayQueueStart(targetDiff)
    local events = ReplicatedStorage:FindFirstChild("Events")
    local uiComm = events and events:FindFirstChild("UiCommunication")
    local playQueueEv = events and events:FindFirstChild("PlayQueue")
    if not (uiComm and uiComm:IsA("RemoteEvent") and playQueueEv and playQueueEv:IsA("RemoteEvent")) then
        return false
    end

    local actId = (targetDiff == "Nightmare") and 2 or 1
    local queueOpened = false
    local conn = playQueueEv.OnClientEvent:Connect(function(kind, data)
        if kind == "State" and type(data) == "table" then
            queueOpened = true
        end
    end)

    logLine(string.format("PlayQueue: creating Kaiju City %s (Act %d)...", targetDiff, actId))
    pcall(function()
        uiComm:FireServer("PlayQueue/Create", {
            GameScenarioID = actId,
            GameType = "Raid",
            MapName = "Kaiju City",
            MapDisplayName = "Kaiju City",
            Difficulty = targetDiff,
            FriendsOnly = true,
        })
    end)

    local t0 = os.clock()
    while alive and not queueOpened and (os.clock() - t0) < 3.0 do
        task.wait(0.15)
    end
    pcall(function() conn:Disconnect() end)

    if queueOpened then
        logLine("PlayQueue ready -> firing PlayQueue/Start (" .. targetDiff .. ")!")
        pcall(function() uiComm:FireServer("PlayQueue/Start") end)
        task.wait(4.5)
        return true
    end
    return false
end

local function runLobbyLoop()
    STATE.Phase = "Lobby"
    logLine("Lobby ready — loading daily caps & background claims...")
    pcall(getDailyCrystalStatus)

    -- Run Lobby claims/codes/shops asynchronously, and track initial Gold-shop completion so Lobby doesn't teleport out mid-buy!
    local goldShopsDone = false
    task.spawn(function()
        task.wait(0.4)
        pcall(autoClaimDailyAndQuests, true)
        pcall(runAllLobbyGoldShops)
        goldShopsDone = true
        pcall(autoBuyShopBeastCrystals)
        pcall(autoRedeemCodes)
    end)

    -- Non-blocking SewerPods hook (works even if SewerPods replicates after SewerArea.enter)
    local podState = nil
    local sewerPodsHooked = nil
    local function getSewerPodsRemote()
        local rem = ReplicatedStorage:FindFirstChild("SewerPods")
        if rem and rem:IsA("RemoteEvent") and rem ~= sewerPodsHooked then
            sewerPodsHooked = rem
            trackConn(rem.OnClientEvent:Connect(function(kind, data)
                if kind == "State" and type(data) == "table" then
                    podState = data
                elseif kind == "Closed" or kind == "Leave" or kind == "Left" then
                    podState = nil
                elseif kind == "Notice" and type(data) == "string" then
                    logLine("SewerPod: " .. data)
                end
            end))
        end
        return (rem and rem:IsA("RemoteEvent")) and rem or nil
    end

    local function getSewerArea()
        local okSA, sa = pcall(function()
            local libs = ReplicatedStorage:FindFirstChild("Libs")
            local mod = libs and libs:FindFirstChild("SewerArea")
            return mod and require(mod) or nil
        end)
        return (okSA and type(sa) == "table") and sa or nil
    end

    local function findPodPosition()
        local map = Workspace:FindFirstChild("Map")
        local sewer = map and map:FindFirstChild("SewerArea")
        local pods = sewer and sewer:FindFirstChild("FracturePods")
        if pods then
            for _, pod in ipairs(pods:GetChildren()) do
                local guiPart = pod:FindFirstChild("GuiContainer")
                if guiPart and guiPart:IsA("BasePart") then
                    return guiPart.CFrame.Position + Vector3.new(0, -3.5, 0)
                end
                local anyPart = pod:FindFirstChildWhichIsA("BasePart", true)
                if anyPart then
                    return anyPart.CFrame.Position + Vector3.new(0, 2, 0)
                end
            end
        end
        return Vector3.new(1307.2, 5.0, -110918.4)
    end

    -- Give quick Lobby claims + Gold shop purchases up to 3.5s before teleporting back into Nightmare/Normal
    local shopWaitEnd = os.clock() + 3.5
    while alive and not goldShopsDone and os.clock() < shopWaitEnd do
        task.wait(0.15)
    end
    local lastShopCheck = os.clock()
    local playQueueFailedCount = 0

    while alive do
        if not CONFIG.Enabled then
            task.wait(0.5)
        else
            local wantDiff, reason, daily = chooseTargetDifficulty(podState and podState.Locks)
            STATE.TargetDiff = wantDiff

            if wantDiff == "Stop" then
                STATE.Phase = "DailyDone"
                logLine(reason .. " — idle in Lobby.")
                CONFIG.Enabled = false
                task.wait(2.0)
            elseif wantDiff == "WaitReset" then
                STATE.Phase = "WaitReset"
                STATE.LastStatus = string.format("175/175 DONE · Reset in %s", daily.resetText)
                local spRem = getSewerPodsRemote()
                if podState and spRem then
                    pcall(function() spRem:FireServer("Leave", nil) end)
                end
                if (os.clock() - lastShopCheck) >= 300 then
                    lastShopCheck = os.clock()
                    pcall(runAllLobbyGoldShops)
                    pcall(autoClaimDailyAndQuests, true)
                end
                task.wait(8.0)
            else
                STATE.Phase = "Lobby"

                -- Method A: Instant PlayQueue/Create + Start from anywhere in Lobby!
                if playQueueFailedCount < 2 and not podState then
                    local okPQ = tryLobbyPlayQueueStart(wantDiff)
                    if okPQ then
                        playQueueFailedCount = 0
                    else
                        playQueueFailedCount += 1
                        logLine("PlayQueue unavailable -> switching to Sewer FracturePod...")
                    end
                end

                -- Method B: Fallback — Enter SewerArea & step into Sewer FracturePod!
                if playQueueFailedCount >= 2 or podState then
                    local sa = getSewerArea()
                    if sa and type(sa.enter) == "function" and not (type(sa.inSewer) == "function" and sa.inSewer()) then
                        if type(sa.ready) ~= "function" or sa.ready() then
                            logLine("Entering SewerArea...")
                            pcall(sa.enter)
                            task.wait(2.5)
                        end
                    end

                    local spRem = getSewerPodsRemote()
                    if spRem then
                        pcall(function() spRem:FireServer("Sync", nil) end)
                    end

                    local char = LocalPlayer.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    if hrp and not podState then
                        local podPos = findPodPosition()
                        logLine("Stepping into Sewer FracturePod (" .. reason .. ")...")
                        pcall(function() hrp.CFrame = CFrame.new(podPos) end)
                        task.wait(1.0)
                        pcall(function()
                            local hum = char:FindFirstChildOfClass("Humanoid")
                            if hum then hum:MoveTo(podPos + Vector3.new(2, 0, 0)) end
                        end)
                        task.wait(1.4)
                    end

                    if podState and spRem then
                        if podState.Starting == true then
                            logLine("FracturePod starting — waiting for teleport...")
                            task.wait(2.0)
                        else
                            local finalDiff, finalReason = chooseTargetDifficulty(podState.Locks)
                            STATE.TargetDiff = finalDiff
                            if finalDiff ~= "Nightmare" and finalDiff ~= "Normal" then
                                pcall(function() spRem:FireServer("Leave", nil) end)
                                task.wait(1.0)
                            else
                                if podState.Difficulty ~= finalDiff then
                                    logLine("Setting FracturePod -> " .. finalDiff .. " (" .. finalReason .. ")")
                                    pcall(function() spRem:FireServer("Difficulty", finalDiff) end)
                                    task.wait(0.6)
                                end
                                logLine("Starting FracturePod (" .. finalDiff .. ")...")
                                pcall(function() spRem:FireServer("Start", nil) end)
                                task.wait(3.5)
                            end
                        end
                    else
                        -- Retry PlayQueue periodically too if SewerPods still nil
                        if not spRem then
                            playQueueFailedCount = 0
                        end
                        task.wait(1.8)
                    end
                end
            end
        end
    end
end

-- ============================================================================
-- 8. MATCH HELPERS (SLOTBAR, PLACEMENT SOLVER, UPGRADES, ABILITIES, MUSHROOMS)
-- ============================================================================
local function getUnitRemote()
    local ev = ReplicatedStorage:FindFirstChild("Events")
    return ev and ev:FindFirstChild("Unit")
end

local function classifyUnit(unitName, displayName, cfg)
    local s = string.lower(tostring(unitName or "") .. " " .. tostring(displayName or ""))
    if (cfg and (cfg.Archetype == "Farm" or cfg.UnitType == "Farm")) or string.find(s, "speedwagon") or string.find(s, "speedcart") or string.find(s, "bulma") or string.find(s, "jinho") then
        return "Farm"
    elseif string.find(s, "gojo") or string.find(s, "gaju") then
        return "Gojo"
    elseif string.find(s, "gohan") or string.find(s, "gohun") then
        return "Gohun"
    elseif string.find(s, "goku") or string.find(s, "gohu") then
        return "Gohu"
    elseif string.find(s, "kaido") or string.find(s, "dragon emperor") then
        return "Kaido"
    elseif string.find(s, "gamma") or string.find(s, "delta brothers") then
        return "Delta"
    elseif string.find(s, "jinwoo") or string.find(s, "jin woo") or string.find(s, "solo woo") then
        return "SoloWoo"
    elseif string.find(s, "dio") or string.find(s, "io from heaven") then
        return "Dio"
    elseif string.find(s, "julius") or string.find(s, "time king") then
        return "Julius"
    elseif string.find(s, "toji") or string.find(s, "taja") then
        return "Toji"
    elseif string.find(s, "yuta") or string.find(s, "yoti") then
        return "Yuta"
    elseif string.find(s, "igris") or string.find(s, "igros") then
        return "Igros"
    elseif string.find(s, "kafka") or string.find(s, "kafko") then
        return "Kafka"
    end
    return "Other"
end

local function loadSlotbarInfo()
    local slots = {}
    local prof = getLocalProfile()
    local rawSlots = nil
    if prof then
        local ok, sb = pcall(function() return prof:GetField("Slotbar") end)
        if ok and type(sb) == "table" then rawSlots = sb end
    end
    if not rawSlots then return slots end

    local reg = getRegistry()
    local unitsReg = reg and reg.Units
    local traitsReg = reg and reg.Traits
    if not unitsReg then return slots end

    for slotKey, entry in pairs(rawSlots) do
        if type(entry) == "table" and type(entry.UnitName) == "string" and entry.UnitName ~= "" then
            local idx = tonumber(string.match(tostring(slotKey), "(%d+)")) or tonumber(slotKey)
            if idx then
                local uDef = unitsReg and unitsReg[entry.UnitName]
                local cfg = uDef and uDef.configuration or {}
                local maxPlace = tonumber(cfg.MaxPlacementAmount) or 1
                local price = tonumber(cfg.PlacementPrice) or 1000
                local hasFortune = false
                if type(entry.Traits) == "table" then
                    for _, tName in ipairs(entry.Traits) do
                        local tDef = traitsReg and traitsReg[tName]
                        local tCfg = tDef and tDef.configuration
                        if tCfg and tonumber(tCfg.MaxPlacementAmount) and tCfg.MaxPlacementAmount < maxPlace then
                            maxPlace = tCfg.MaxPlacementAmount
                        end
                        if string.lower(tostring(tName)) == "fortune" then
                            hasFortune = true
                            price = math.floor(price * 0.75 + 0.5)
                        end
                    end
                end
                local upgs = cfg.UpgradesInfo or {}
                local role = classifyUnit(entry.UnitName, cfg.DisplayName, cfg)
                slots[idx] = {
                    idx          = idx,
                    slotName     = "Slot" .. tostring(idx),
                    unitName     = entry.UnitName,
                    displayName  = cfg.DisplayName or entry.UnitName,
                    uuid         = entry.UUID,
                    role         = role,
                    placementType = cfg.PlacementType or "Ground",
                    unitType     = cfg.UnitType or cfg.PlacementType or "Ground",
                    radius       = tonumber(uDef and uDef.Radius) or (role == "Farm" and 4.0 or 2.5),
                    maxPlace     = maxPlace,
                    placePrice   = price,
                    maxUpgrades  = #upgs,
                    upgradesInfo = upgs,
                    hasFortune   = hasFortune,
                    specialAbility = cfg.SpecialAbility or "",
                }
            end
        end
    end
    return slots
end

local function getMyPlacedUnits()
    local list = {}
    local folder = Workspace:FindFirstChild("UnitsPlaced")
    if not folder then return list end
    for _, m in ipairs(folder:GetChildren()) do
        if m:IsA("Model") then
            local cfg = m:FindFirstChild("configuration")
            local owner = cfg and cfg:FindFirstChild("Owner")
            local isMine = false
            if owner then
                if owner:IsA("StringValue") then
                    isMine = (owner.Value == LocalPlayer.Name)
                elseif owner:IsA("ObjectValue") then
                    isMine = (owner.Value == LocalPlayer)
                end
            end
            if isMine then
                table.insert(list, m)
            end
        end
    end
    return list
end

local function getPlacedBySlot(slotInfo)
    local res = {}
    if not slotInfo then return res end
    for _, m in ipairs(getMyPlacedUnits()) do
        if (slotInfo.uuid and m:GetAttribute("UUID") == slotInfo.uuid) or m.Name == slotInfo.unitName then
            table.insert(res, m)
        end
    end
    return res
end

local _cachedBuffLib = nil
local function getBuffLib()
    if _cachedBuffLib ~= nil then return _cachedBuffLib or nil end
    local ok, bl = pcall(function()
        return require(ReplicatedStorage:WaitForChild("Libs"):WaitForChild("BuffLib", 5))
    end)
    _cachedBuffLib = (ok and type(bl) == "table") and bl or false
    return _cachedBuffLib or nil
end

local function getUnitUpgradeLevel(model)
    local cfg = model and model:FindFirstChild("configuration")
    local cu = cfg and cfg:FindFirstChild("CurrentUpgrade")
    return (cu and tonumber(cu.Value)) or 0
end

local function getUnitNextUpgradeCost(model, slotInfo)
    if not (model and model.Parent and slotInfo) then return nil end
    if model:GetAttribute("UpgradeLocked") == true then return nil end
    local lvl = getUnitUpgradeLevel(model)
    local upgs = slotInfo.upgradesInfo
    if type(upgs) ~= "table" or lvl >= #upgs then return nil end
    local nextInfo = upgs[lvl + 1]
    if not nextInfo then return nil end

    -- Prefer authoritative BuffLib:GetUpgradePrice (includes Speedcart -15%, Efficiency -15%, Fortune -25%, Vows)
    local bl = getBuffLib()
    if bl and type(bl.GetUpgradePrice) == "function" then
        local okP, livePrice = pcall(bl.GetUpgradePrice, bl, model)
        if okP and tonumber(livePrice) and tonumber(livePrice) > 0 then
            return math.floor(tonumber(livePrice) + 0.5), lvl
        end
    end

    local rawCost = tonumber(nextInfo.UpgradePrice)
    if not rawCost or rawCost <= 0 then return nil end
    if slotInfo.hasFortune then
        rawCost = math.floor(rawCost * 0.75 + 0.5)
    end
    return rawCost, lvl
end

local _pathClearance = nil
local function getPathClearance()
    if _pathClearance ~= nil then return _pathClearance or nil end
    local ok, pc = pcall(function()
        return require(ReplicatedStorage:WaitForChild("Libs"):WaitForChild("PathClearance", 5))
    end)
    _pathClearance = (ok and type(pc) == "table") and pc or false
    return _pathClearance or nil
end

local _placementCheck = nil
local function getPlacementCheck()
    if _placementCheck ~= nil then return _placementCheck or nil end
    local ok, pc = pcall(function()
        return require(ReplicatedStorage:WaitForChild("Libs"):WaitForChild("PlacementCheck", 5))
    end)
    _placementCheck = (ok and type(pc) == "table" and type(pc.check) == "function") and pc or false
    return _placementCheck or nil
end

local function isSpotBlacklisted(pos)
    local now = os.clock()
    local list = STATE.FailedSpots
    if type(list) ~= "table" or #list == 0 then return false end
    for i = #list, 1, -1 do
        local entry = list[i]
        if (not entry) or now >= (entry.untilT or 0) then
            table.remove(list, i)
        else
            local dx = pos.X - entry.pos.X
            local dz = pos.Z - entry.pos.Z
            if (dx * dx + dz * dz) < (2.6 * 2.6) then
                return true
            end
        end
    end
    return false
end

local function markSpotFailed(pos)
    if typeof(pos) ~= "Vector3" then return end
    table.insert(STATE.FailedSpots, { pos = pos, untilT = os.clock() + 30.0 })
end

local function isSpotFreeOfUnits(pos, radius)
    local folder = Workspace:FindFirstChild("UnitsPlaced")
    if not folder then return true end
    local minGap = radius + 2.8
    for _, m in ipairs(folder:GetChildren()) do
        if m:IsA("Model") then
            local ok, pv = pcall(function() return m:GetPivot().Position end)
            if ok and pv then
                local dx = pos.X - pv.X
                local dz = pos.Z - pv.Z
                if (dx * dx + dz * dz) < (minGap * minGap) then
                    return false
                end
            end
        end
    end
    return true
end

local _cachedRayParams = RaycastParams.new()
_cachedRayParams.FilterType = Enum.RaycastFilterType.Include
_cachedRayParams.IgnoreWater = true
local _cachedRayFolder = nil
local _cachedRayDown = Vector3_new(0, -140, 0)

local function raycastPlacementSurface(x, z, wantAir)
    local folder = Workspace:FindFirstChild(wantAir and "AirPlacements" or "GroundPlacements")
    if not folder then return nil end
    if _cachedRayFolder ~= folder then
        _cachedRayFolder = folder
        _cachedRayParams.FilterDescendantsInstances = { folder }
    end
    local res = Workspace:Raycast(Vector3_new(x, 80, z), _cachedRayDown, _cachedRayParams)
    if res and res.Instance and res.Instance.Name == "PlacementArea" then
        return res.Position
    end
    return nil
end

local function findValidSpot(preferredPos, radius, wantAir, placementType)
    local pc = getPathClearance()
    local pcheck = getPlacementCheck()
    local checkRadius = (tonumber(radius) or 2.5) * 0.5
    local pType = placementType or (wantAir and "Air" or "Ground")

    local function testXZ(x, z)
        local hit = raycastPlacementSurface(x, z, wantAir)
        if not hit then return nil end
        if isSpotBlacklisted(hit) then return nil end
        if pcheck then
            local okP, okPlace = pcall(pcheck.check, hit, checkRadius, nil, pType)
            if okP and okPlace == false then
                return nil
            end
        end
        if (not wantAir) and pc and type(pc.blocks) == "function" then
            local okB, blocked = pcall(pc.blocks, hit, checkRadius)
            if okB and blocked then return nil end
        end
        if not isSpotFreeOfUnits(hit, radius) then return nil end
        return hit
    end

    -- 1. Try exact curated spot first
    local direct = testXZ(preferredPos.X, preferredPos.Z)
    if direct then return direct end

    -- 2. Spiral around preferredPos (fine 1.5-stud rings to fit tight urban sidewalks)
    for r = 1.5, 28, 1.5 do
        for ang = 0, 330, 30 do
            local rad = math.rad(ang)
            local hit = testXZ(preferredPos.X + math.cos(rad) * r, preferredPos.Z + math.sin(rad) * r)
            if hit then return hit end
        end
    end

    -- 3. Fallback: scan GroundPlacements/AirPlacements nearest to Killbox center
    local folder = Workspace:FindFirstChild(wantAir and "AirPlacements" or "GroundPlacements")
    if folder then
        local anchor = KILLBOX_CENTER
        local parts = {}
        for _, p in ipairs(folder:GetDescendants()) do
            if p:IsA("BasePart") and p.Name == "PlacementArea" then
                table.insert(parts, { part = p, dist = (p.Position - anchor).Magnitude })
            end
        end
        table.sort(parts, function(a, b) return a.dist < b.dist end)
        for _, item in ipairs(parts) do
            local hit = testXZ(item.part.Position.X, item.part.Position.Z)
            if hit then return hit end
        end
    end

    return nil
end

local function placeUnitAt(slotInfo, preferredPos)
    local unitRemote = getUnitRemote()
    if not (unitRemote and slotInfo) then return nil end
    local wantAir = (slotInfo.placementType == "Air")
    local spot = findValidSpot(preferredPos, slotInfo.radius, wantAir, slotInfo.placementType)
    if not spot then return nil end

    local before = #getPlacedBySlot(slotInfo)
    local payload = {
        rot = 0,
        slot = slotInfo.slotName,
        position = CFrame.new(spot + Vector3.new(0, 1, 0)),
    }
    pcall(function() unitRemote:FireServer("Place", payload) end)

    local t0 = os.clock()
    while alive and (os.clock() - t0) < 2.0 do
        local nowList = getPlacedBySlot(slotInfo)
        if #nowList > before then
            local newest = nowList[#nowList]
            logLine(string.format("Placed %s (%s) at (%.1f, %.1f, %.1f)", slotInfo.displayName, slotInfo.slotName, spot.X, spot.Y, spot.Z))
            return newest
        end
        task.wait(0.1)
    end
    if (STATE.Wave or 0) >= 2 then
        markSpotFailed(spot)
        logLine(string.format("Place rejected/timeout: %s (%s) at (%.1f, %.1f, %.1f) — blacklisting 30s & spiraling",
            slotInfo.displayName, slotInfo.slotName, spot.X, spot.Y, spot.Z))
    else
        logLine(string.format("Place rejected/timeout on W%d: %s (%s) at (%.1f, %.1f, %.1f) — keeping curated spot!",
            STATE.Wave or 0, slotInfo.displayName, slotInfo.slotName, spot.X, spot.Y, spot.Z))
    end
    return nil
end

local function upgradeUnitOnce(model)
    local unitRemote = getUnitRemote()
    if not (unitRemote and model and model.Parent) then return false end
    local before = getUnitUpgradeLevel(model)
    pcall(function() unitRemote:FireServer("Upgrade", { unit = model }) end)
    local t0 = os.clock()
    while alive and (os.clock() - t0) < 1.2 do
        if getUnitUpgradeLevel(model) > before then
            return true
        end
        task.wait(0.08)
    end
    return false
end

local function setUnitPriority(model, priority)
    local unitRemote = getUnitRemote()
    if not (unitRemote and model and model.Parent) then return end
    pcall(function() unitRemote:FireServer("Priority", { unit = model, priority = priority }) end)
end

local _cachedGameSched = nil
local _schedLoading = false
local function getGameTime()
    if type(_cachedGameSched) == "table" and type(_cachedGameSched.getTime) == "function" then
        local ok, t = pcall(_cachedGameSched.getTime)
        if ok and tonumber(t) then return tonumber(t) end
    elseif not _schedLoading and _cachedGameSched == nil then
        _schedLoading = true
        task.spawn(function()
            local ok, mod = pcall(function()
                local libs = ReplicatedStorage:FindFirstChild("Libs")
                local gs = libs and libs:FindFirstChild("GameScheduler")
                return gs and require(gs) or nil
            end)
            if ok and type(mod) == "table" then
                _cachedGameSched = mod
            else
                _cachedGameSched = false
            end
            _schedLoading = false
        end)
    end
    -- Fast zero-yield fallback: parse GameSchedulerClock attribute ("elapsed|serverTime|speed")
    local raw = ReplicatedStorage:GetAttribute("GameSchedulerClock")
    if type(raw) == "string" then
        local el = tonumber(string.match(raw, "^([^|]+)"))
        if el then return el end
    end
    return os.clock() * (tonumber(gsGet("GameSpeed", 1)) or 1)
end

local function hasSpecialAbilityUnlocked(model)
    if not (model and model.Parent) then return false end
    local cfg = model:FindFirstChild("configuration")
    local sa = cfg and cfg:FindFirstChild("SpecialAbility")
    if sa and sa:IsA("StringValue") then
        return sa.Value ~= ""
    end
    return true
end

local function fireSpecialAbility(model, tagName, extraPayload)
    local unitRemote = getUnitRemote()
    if not (unitRemote and model and model.Parent) then return false end
    if not hasSpecialAbilityUnlocked(model) then return false end
    local now = os.clock()
    if STATE.ActiveCooldown[model] and now < STATE.ActiveCooldown[model] then
        return false
    end
    local payload = { unit = model }
    if type(extraPayload) == "table" then
        for k, v in pairs(extraPayload) do
            payload[k] = v
        end
    end
    pcall(function() unitRemote:FireServer("SpecialAbility", payload) end)
    STATE.ActiveCooldown[model] = now + 2.5
    logLine("Activated SpecialAbility: " .. tostring(tagName or model.Name))
    return true
end

-- Toggle server AutoUse tag on a unit (verified: StarterGui.LocalGUIServices.SideDock.UnitManager.Live)
local function setUnitAutoUse(model, wantAutoUse)
    local unitRemote = getUnitRemote()
    if not (unitRemote and model and model.Parent) then return false end
    local hasTag = false
    pcall(function() hasTag = model:HasTag("AutoUse") end)
    if hasTag == (wantAutoUse == true) then
        return false
    end
    pcall(function() unitRemote:FireServer("RegisterAutoUse", { unit = model }) end)
    return true
end

-- Speed, AutoSkip & Chaos controller (verified via ChaosToggle, SpeedToggle & ExclusiveSettings)
-- Note: ChaosMode forces 1x speed, so on Wave 30 we explicitly turn Chaos OFF and guarantee 2x Speed!
local _lastChaosSent = nil
local _lastChaosRetry = 0
local _lastAutoSkipSent = nil
local _lastSpeedRetry = 0
local _tutorialSkipped = false

local function applySpeedAndChaos(wantSpeed, wantChaos)
    local ev = ReplicatedStorage:FindFirstChild("Events")
    if not ev then return end
    local settingsEv = ev:FindFirstChild("SettingsEvent")
    local speedReq = ev:FindFirstChild("GameSpeedRequest")

    -- Game ChaosToggle forces AutoSkip = true (SkipWaves requires ClientSettings.AutoSkip == true for 5s skips!)
    local wantAutoSkip = wantChaos or CONFIG.AutoSkip
    local liveChaos = (ReplicatedStorage:GetAttribute("ChaosModeOn") == true)
    local now = os.clock()

    if settingsEv and settingsEv:IsA("RemoteEvent") then
        local payload = {}
        local dirty = false

        if not _tutorialSkipped then
            payload.SeenKaijuCityTutorial = true
            payload.ChaosEnemyCap = 250
            payload.AutoReplay = false
            payload.AutoNext = false
            payload.SkipEndRewards = true
            if CONFIG.FpsBoost or CONFIG.LowRamMode then
                -- Verified Anime Reborn built-in Performance + Zero-VFX settings (ReplicatedStorage.Libs.SettingsUI)
                payload.LowGFX = true
                payload.ReduceMapShadows = true
                payload.ReduceMapLights = true
                payload.ReduceMapEffects = true
                payload.ShowDepthOfField = false
                payload.CameraShake = false
                payload.ReducedBloomntensity = true
                payload.PerformantWindows = true
                payload.DisableAnimatedGradients = true
                payload.DisableInventoryAnimations = true
                payload.UnitVFX = false
                payload.ShowOthersVFX = false
                payload.ShowEnemyDeathVFX = false
                payload.StatusEffectVFX = false
                payload.DamageIndicator = false
                payload.ShowMobOverheads = false
                payload.ShowUnitOverheads = false
                payload.ShowUnitAuras = false
                payload.ShowUnitCircles = false
                payload.ShowBuffIndicators = false
                payload.ShowPathArrows = false
                payload.ShowOtherPlayers = false
                payload.ShowOthersUnits = false
                payload.ShowOthersCosmetics = false
                payload.DisableOwnSummonEffects = true
                payload.DisableOtherSummonEffects = true
            end
            _tutorialSkipped = true
            dirty = true
        end

        if _lastAutoSkipSent ~= wantAutoSkip then
            payload.AutoSkip = wantAutoSkip
            _lastAutoSkipSent = wantAutoSkip
            dirty = true
        end

        local chaosMismatch = (wantChaos ~= liveChaos) and ((now - _lastChaosRetry) >= 2.0)
        if _lastChaosSent ~= wantChaos or chaosMismatch then
            payload.ChaosMode = wantChaos
            if wantChaos then
                payload.AutoSpeed2x = false
                payload.AutoSkip = true
                _lastAutoSkipSent = true
            end
            _lastChaosSent = wantChaos
            _lastChaosRetry = now
            dirty = true
        end

        if dirty then
            pcall(function() settingsEv:FireServer(payload) end)
            pcall(function()
                local cs = require(ReplicatedStorage.Libs.ClientSettings)
                if type(cs) == "table" then
                    for k, v in pairs(payload) do
                        cs[k] = v
                    end
                    cs.AutoSkip = wantAutoSkip
                    cs.ChaosMode = wantChaos
                end
            end)
        end
    end

    -- When Chaos is OFF (Wave 1 & Wave 30!), actively ensure GameSpeed == wantSpeed (2x)
    if (not wantChaos) and (not liveChaos) and speedReq and speedReq:IsA("RemoteEvent") then
        local curSpeed = tonumber(gsGet("GameSpeed", 1)) or 1
        if curSpeed ~= wantSpeed and (now - _lastSpeedRetry) >= 1.2 then
            pcall(function() speedReq:FireServer(wantSpeed) end)
            _lastSpeedRetry = now
        end
    elseif wantChaos then
        _lastSpeedRetry = 0
    end
end

-- ============================================================================
-- 9. MUSHROOM AUTO-CLEANER (WHEN CLASS ~= "Destroyer")
-- ============================================================================
local function sellUnitModel(model)
    local unitRemote = getUnitRemote()
    if not (unitRemote and model and model.Parent) then return false end
    pcall(function() unitRemote:FireServer("Sell", { unit = model }) end)
    local t0 = os.clock()
    while alive and model.Parent and (os.clock() - t0) < 1.0 do
        task.wait(0.05)
    end
    return model.Parent == nil
end

local _shroomBusy = false
local function clearMushroomsStep()
    if _shroomBusy then return end
    if not CONFIG.AutoMushrooms then return end
    if STATE.Class == "Destroyer" then return end
    local folder = Workspace:FindFirstChild("KaijuInfestation")
    if not folder then return end
    local children = folder:GetChildren()
    if #children == 0 then return end

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    _shroomBusy = true
    local savedCF = hrp.CFrame
    local clearedAny = false

    -- On Wave 30, prioritize Green (+10% boss heal) & Blue (+3 boss shields) & Red (-25% DMG) first!
    if STATE.Wave >= 30 and #children > 1 then
        local prio = { green = 1, blue = 2, red = 3, purple = 4, orange = 5, golden = 6 }
        table.sort(children, function(a, b)
            local ma = string.lower(tostring(a:GetAttribute("Type") or a:GetAttribute("MushroomType") or a.Name))
            local mb = string.lower(tostring(b:GetAttribute("Type") or b:GetAttribute("MushroomType") or b.Name))
            local pa, pb = 9, 9
            for k, v in pairs(prio) do
                if string.find(ma, k, 1, true) then pa = v end
                if string.find(mb, k, 1, true) then pb = v end
            end
            return pa < pb
        end)
    end

    for _, shroom in ipairs(children) do
        if not alive or not CONFIG.Enabled or STATE.Class == "Destroyer" or STATE.MatchEnded then break end
        if shroom and shroom.Parent == folder then
            local mType = string.lower(tostring(shroom:GetAttribute("Type") or shroom:GetAttribute("MushroomType") or shroom.Name))
            if CONFIG.SkipGoldenMushroom and STATE.Wave < 30 and string.find(mType, "golden", 1, true) then
                -- Leave Golden mushroom alive before W30 when explicitly opted-in
            else
                local prompt = shroom:FindFirstChildWhichIsA("ProximityPrompt", true)
                local part = (shroom:IsA("BasePart") and shroom) or shroom:FindFirstChildWhichIsA("BasePart", true)
                if prompt and part then
                    pcall(function()
                        hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, 2.5, 3.0))
                    end)
                    task.wait(0.03)
                    if type(fireproximityprompt) == "function" then
                        pcall(function()
                            prompt.HoldDuration = 0
                            fireproximityprompt(prompt)
                        end)
                    else
                        pcall(function() prompt:InputHoldBegin() end)
                        task.wait((tonumber(prompt.HoldDuration) or 1.0) + 0.08)
                        pcall(function() prompt:InputHoldEnd() end)
                    end
                    local wt = os.clock()
                    while shroom.Parent == folder and (os.clock() - wt) < 0.45 do
                        if type(fireproximityprompt) == "function" then
                            pcall(fireproximityprompt, prompt)
                        end
                        task.wait(0.06)
                    end
                    if shroom.Parent ~= folder then
                        STATE.MushroomsCleared += 1
                        clearedAny = true
                    end
                end
            end
        end
    end

    if clearedAny and hrp and hrp.Parent then
        pcall(function() hrp.CFrame = savedCF end)
    end
    _shroomBusy = false
end

-- ============================================================================
-- 10. MAIN MATCH CONTROLLER (KAIJU CITY NORMAL / NIGHTMARE)
-- ============================================================================
local function getEnemyPosXZ(enemy)
    local hrp = enemy:FindFirstChild("HumanoidRootPart")
    if hrp and hrp:IsA("BasePart") then return hrp.Position end
    local ok, pv = pcall(function() return enemy:GetPivot().Position end)
    if ok and pv then return pv end
    local anyPart = enemy:FindFirstChildWhichIsA("BasePart", true)
    if anyPart then return anyPart.Position end
    return nil
end

local function distXZ(a, b)
    local dx = a.X - b.X
    local dz = a.Z - b.Z
    return math.sqrt(dx * dx + dz * dz)
end

-- Verified against StarterGui.LocalGUIServices.SideDock.AutoPlay.Engine L2589-2664:
--   Workspace.NPC children are named by numeric EnemyID ("147"), with StringValue "DisplayName" & BoolValue "Alive";
--   live 3D position is on Workspace.NPC_Client_Models[EnemyID].HumanoidRootPart (preserved by Ghost-Shell FPS Boost!).
local function getBossProximity(centerPos)
    local npcs = Workspace:FindFirstChild("NPC")
    if not npcs then return 0, 0, math.huge, math.huge end
    local clientModels = Workspace:FindFirstChild("NPC_Client_Models")
    local reg = getRegistry()
    local enemiesReg = reg and reg.Enemies

    local bossCnt = 0
    local no9Cnt = 0
    local nearestNo9 = math.huge
    local nearestBoss = math.huge

    for _, child in ipairs(npcs:GetChildren()) do
        local aliveVal = child:FindFirstChild("Alive")
        if not aliveVal or aliveVal.Value ~= false then
            local dispVal = child:FindFirstChild("DisplayName")
            local rawName = (dispVal and dispVal:IsA("StringValue") and dispVal.Value ~= "")
                and dispVal.Value
                or child.Name
            local n = string.lower(tostring(rawName))

            local isNo9 = (string.find(n, "kaiju no", 1, true) ~= nil)
                or (string.find(n, "no. 9", 1, true) ~= nil)
                or (string.find(n, "no 9", 1, true) ~= nil)
            local isHonju = (string.find(n, "honju", 1, true) ~= nil)
            local isRegBoss = false
            if (not isNo9) and (not isHonju) and enemiesReg then
                local eDef = enemiesReg[rawName]
                local st = eDef and eDef.stats
                if type(st) == "table" and (st.IsBoss == true or st.Class == "Boss") then
                    isRegBoss = true
                end
            end

            if isNo9 or isHonju or isRegBoss then
                bossCnt += 1
                local countsAsNo9 = isNo9 or (STATE.Wave >= 30 and isRegBoss)
                if countsAsNo9 then
                    no9Cnt += 1
                end
                local cModel = clientModels and clientModels:FindFirstChild(child.Name)
                local pos = (cModel and getEnemyPosXZ(cModel)) or getEnemyPosXZ(child)
                local d = pos and distXZ(pos, centerPos) or math.huge
                if d < nearestBoss then nearestBoss = d end
                if countsAsNo9 and d < nearestNo9 then
                    nearestNo9 = d
                end
            end
        end
    end
    return bossCnt, no9Cnt, nearestNo9, nearestBoss
end

local function getNearestBossToUnit(unitModel)
    if not (unitModel and unitModel.Parent) then return math.huge end
    local ok, upos = pcall(function() return unitModel:GetPivot().Position end)
    if not (ok and upos) then return math.huge end
    local _, _, nearestNo9, nearestBoss = getBossProximity(upos)
    return math.min(nearestNo9, nearestBoss)
end

local function runMatchLoop()
    STATE.Phase = "Match"
    STATE.RunStartClock = os.clock()
    STATE.MatchEnded = false
    STATE.RunStartBeastInv = countInventoryItem("BeastCrystal")
    logLine("Match detected — initializing Kaiju City Ultra-FPS Boss-Slayer v2.12...")

    -- Disable Anime Reborn's built-in 14-minute AFKRejoin (AutoPlay.Idle calls AutoPlayPersistence:InvokeServer("rejoin")
    -- whenever no keyboard InputBegan occurs — VirtualUser does NOT reset it! Verified: SettingsUI L1050-1085).
    task.spawn(function()
        for _ = 1, 10 do
            if not alive then break end
            local okOff, done = pcall(function()
                local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
                local lgs = pg and pg:FindFirstChild("LocalGUIServices")
                local sd = lgs and lgs:FindFirstChild("SideDock")
                local ap = sd and sd:FindFirstChild("AutoPlay")
                local cfgMod = ap and ap:FindFirstChild("Config")
                if cfgMod and cfgMod:IsA("ModuleScript") then
                    local cfg = require(cfgMod)
                    if type(cfg) == "table" and type(cfg.updateGeneral) == "function" then
                        cfg.updateGeneral(function(g)
                            g.afkRejoin = false
                        end)
                        logLine("Disabled in-game 14m AFKRejoin (prevents forced server reconnects!)")
                        return true
                    end
                end
                return false
            end)
            if okOff and done then break end
            task.wait(2.0)
        end
    end)

    local events = ReplicatedStorage:WaitForChild("Events", 20)
    local kaijuFolder = ReplicatedStorage:WaitForChild("KaijuRaid", 20)
    local kaijuReq = kaijuFolder and kaijuFolder:WaitForChild("Request", 15)
    local kaijuEv = kaijuFolder and kaijuFolder:WaitForChild("Event", 15)
    local packets = getPackets()

    -- Hook authoritative server confirmation of SpecialAbility casts (verified: ClientUnitHandler L958 & AutoPlay.Engine L3105)
    -- Uses GameScheduler.getTime() so 2x speed durations (18.3s UV, 22.0s Dio TS) have ZERO gap!
    local specialUseEv = events and events:FindFirstChild("SpecialAbilityUse")
    if specialUseEv and specialUseEv:IsA("RemoteEvent") then
        trackConn(specialUseEv.OnClientEvent:Connect(function(unitModel)
            if typeof(unitModel) ~= "Instance" or not unitModel.Parent then return end
            local cfg = unitModel:FindFirstChild("configuration")
            local owner = cfg and cfg:FindFirstChild("Owner")
            if owner and owner.Value ~= LocalPlayer.Name then return end
            local saVal = cfg and cfg:FindFirstChild("SpecialAbility")
            local saName = string.lower(tostring((saVal and saVal.Value) or ""))
            local uName = string.lower(tostring(unitModel.Name or ""))
            local gNow = getGameTime()

            if string.find(saName, "unlimited void", 1, true) or string.find(uName, "gojo", 1, true) then
                if STATE.Wave >= 30 then
                    STATE.UVFirstFiredGTime = STATE.UVFirstFiredGTime or gNow
                end
                STATE.UVActiveUntilGTime = gNow + 18.3
                logLine(string.format("Confirmed Unlimited Void (gTime=%.1f -> ends %.1f)", gNow, gNow + 18.3))
            elseif string.find(saName, "time stop", 1, true) or string.find(uName, "dio", 1, true) then
                if STATE.Wave >= 30 then
                    STATE.DioTSFiredW30 = true
                end
                STATE.DioTSUntilGTime = gNow + 22.0
                logLine(string.format("Confirmed Dio Heavens: Time Stop (20s! gTime=%.1f -> ends %.1f)", gNow, gNow + 22.0))
            elseif string.find(saName, "monarch", 1, true) or string.find(uName, "jinwoo", 1, true) then
                if STATE.Wave >= 30 then
                    STATE.SjwFiredW30 = true
                end
                logLine("Confirmed Solo Woo Monarch Destruction (-10 shields on all 3 bosses!)")
            elseif string.find(saName, "core breaker", 1, true) or string.find(uName, "gamma", 1, true) then
                if STATE.Wave >= 30 then
                    STATE.DeltaFiredW30 = true
                end
            elseif string.find(uName, "julius", 1, true) then
                if STATE.Wave >= 30 then
                    STATE.JuliusFiredW30 = true
                end
            elseif string.find(saName, "mimicry", 1, true) or string.find(uName, "yuta", 1, true) then
                if STATE.Wave >= 30 then
                    STATE.YutaMimicryFiredW30 = true
                end
                logLine("Confirmed Yuta Cursed Mimicry (15s copied move + element buff!)")
            elseif string.find(saName, "kaiju no. 8", 1, true) or string.find(uName, "kafka", 1, true) then
                if STATE.Wave >= 30 then
                    STATE.KafkaFiredW30 = true
                end
                logLine("Confirmed Kafka Kaiju No. 8 transformation (+250% DMG & Fear!)")
            end
        end))
    end

    -- Hook KaijuRaid state sync (verified against StarterGui.LocalGUIServices.KaijuRaid L5661-5687)
    -- data.nodes is an array of owned node IDs (rank >= 1), data.ranks is a map { [nodeId] = rank }
    if kaijuEv and kaijuEv:IsA("RemoteEvent") then
        trackConn(kaijuEv.OnClientEvent:Connect(function(kind, data)
            if kind == "State" and type(data) == "table" then
                if data.spec ~= nil then STATE.Class = data.spec end
                if tonumber(data.sp) then STATE.SP = tonumber(data.sp) end

                local mergedRanks = {}
                if type(data.nodes) == "table" then
                    for _, nodeId in ipairs(data.nodes) do
                        if type(nodeId) == "string" then
                            mergedRanks[nodeId] = math.max(mergedRanks[nodeId] or 0, 1)
                        end
                    end
                end
                if type(data.ranks) == "table" then
                    for nodeId, r in pairs(data.ranks) do
                        if type(nodeId) == "string" then
                            mergedRanks[nodeId] = math.max(mergedRanks[nodeId] or 0, tonumber(r) or 1)
                        end
                    end
                end
                STATE.SuitNodes = mergedRanks

                if data.commanderPending ~= nil then STATE.CommanderPend = (data.commanderPending == true) end
                if data.commander ~= nil or data.commanderUnit ~= nil then
                    STATE.CommanderDone = true
                    STATE.CommanderPend = false
                end
                if data.exterminatorUsed ~= nil then STATE.ExtermUsed = (data.exterminatorUsed == true) end
            elseif kind == "Fx" and data == "AutoDestroyed" then
                STATE.MushroomsCleared += 1
            end
        end))
        pcall(function() kaijuEv:FireServer("Hello") end)
    end

    -- Hook instant Auto-Skip Wave packet
    if packets and packets.SkipVoteState and packets.SkipVoteRequest then
        trackConn(packets.SkipVoteState.OnClientEvent:Connect(function(st)
            if alive and CONFIG.Enabled and CONFIG.AutoSkip and st == "CanSkip" then
                pcall(function() packets.SkipVoteRequest:Fire(true) end)
            end
        end))
    end

    -- Hook EndGame for accurate drop logging, Discord webhook, and instant Restart loop!
    -- Verified against MatchHud.EndScreen L6364:
    --   EndGame.OnClientEvent(won, matchTime, stars, rewards, starRewards, xp, units, starsMet)
    local endGameEv = events and events:FindFirstChild("EndGame")
    local replayScheduled = false
    local function handleRunEnd(wonArg, matchTime, rewardsTbl, starRewardsTbl, unitsTbl, xpArg)
        if STATE.MatchEnded then return end
        STATE.MatchEnded = true
        STATE.MatchEndedAt = os.clock()
        STATE.Phase = "EndGame"
        STATE.SessionRuns += 1
        local dur = tonumber(matchTime) or math.max(1, os.clock() - STATE.RunStartClock)

        local won = (wonArg == true)
        local earned = { cores = 0, packs = 0, crystals = 0, traitCrystals = 0 }
        local unitEquipLines = {}
        local rareDrops = {}

        local parsedCrystals = 0
        local function scanTable(tbl)
            if type(tbl) ~= "table" then return end
            for k, v in pairs(tbl) do
                if type(v) == "table" then
                    scanTable(v)
                elseif type(k) == "string" and tonumber(v) and tonumber(v) > 0 then
                    local amt = math.floor(tonumber(v))
                    if k == "KaijuCores" then
                        earned.cores += amt
                        STATE.TotalCores += amt
                    elseif k == "BeastPack" then
                        earned.packs += amt
                        STATE.TotalPacks += amt
                    elseif k == "BeastCrystal" then
                        parsedCrystals += amt
                    elseif k == "TraitCrystal" then
                        earned.traitCrystals += amt
                        STATE.TotalTraitCrystals += amt
                    elseif k == "KaijuNo9Core" then
                        STATE.TotalNo9Cores += amt
                        table.insert(unitEquipLines, string.format("**+%d Kaiju No. 9 Core**", amt))
                        table.insert(rareDrops, "Kaiju No. 9 Core!")
                    elseif string.find(string.lower(k), "kafka") then
                        STATE.TotalKafkas += amt
                        table.insert(unitEquipLines, string.format("**+%d KAFKA (SECRET)!**", amt))
                        table.insert(rareDrops, "KAFKA (SECRET)!")
                    end
                elseif type(v) == "string" then
                    if string.find(string.lower(v), "kafka") then
                        STATE.TotalKafkas += 1
                        table.insert(unitEquipLines, "**+1 KAFKA (SECRET)!**")
                        table.insert(rareDrops, "KAFKA (SECRET)!")
                    end
                end
            end
        end
        scanTable(rewardsTbl)
        scanTable(starRewardsTbl)
        scanTable(unitsTbl)

        if wonArg == nil and STATE.Wave >= 30 then
            local bh = tonumber(gsGet("BaseHP", 1)) or 1
            if bh > 0 then won = true end
        end

        if won then
            STATE.SessionWins += 1
            STATE.TotalRunSec += dur
        end

        -- Reconcile true BeastCrystal drop against authoritative inventory delta (captures 2x Nightmare bonus!)
        local invNow = countInventoryItem("BeastCrystal")
        local invDelta = (STATE.RunStartBeastInv ~= nil and invNow ~= nil and invNow > STATE.RunStartBeastInv)
            and (invNow - STATE.RunStartBeastInv) or 0
        local trueCrystals = math.max(parsedCrystals, invDelta)
        if trueCrystals > 0 then
            earned.crystals = trueCrystals
            STATE.TotalCrystals += trueCrystals
            recordLocalDailyCrystalDrop(getActiveDifficulty(), trueCrystals)
        end
        if invNow ~= nil then
            STATE.RunStartBeastInv = invNow
        end

        local xpEarned = 0
        if tonumber(xpArg) then
            xpEarned = math.floor(tonumber(xpArg))
        elseif type(xpArg) == "table" then
            xpEarned = math.floor(tonumber(xpArg.Player or xpArg.XP or xpArg.xp or xpArg.Amount or 0) or 0)
        end

        -- Check daily reroll milestones for Discord highlight
        local dailyNow = getDailyCrystalStatus()
        if dailyNow.nmDone and not STATE.NotifiedNmCap and not dailyNow.allDone then
            STATE.NotifiedNmCap = true
            table.insert(rareDrops, string.format("Nightmare Daily Cap %d/%d DONE -> Switching to Normal!", dailyNow.nmGot, dailyNow.nmCap))
        elseif dailyNow.allDone and not STATE.NotifiedFullCap then
            STATE.NotifiedFullCap = true
            table.insert(rareDrops, string.format("ALL %d/%d Daily Beast Trait Rerolls DONE!", dailyNow.totalGot, dailyNow.totalCap))
        end

        logLine(string.format("Match finished (%s) in %dm%02ds at W%d | Daily NM %d/%d NR %d/%d",
            won and "VICTORY" or "DEFEAT", math.floor(dur/60), math.floor(dur%60), STATE.Wave,
            dailyNow.nmGot, dailyNow.nmCap, dailyNow.nrGot, dailyNow.nrCap))
        pcall(sendRunWebhook, won, dur, earned, unitEquipLines, rareDrops, xpEarned)

        if CONFIG.AutoReplay and not replayScheduled then
            replayScheduled = true
            task.spawn(function()
                -- Fast 0.7s wait for DataAPIReplicatorField + background quest claims
                task.wait(0.7)
                task.spawn(autoClaimDailyAndQuests, false)

                local curDiff = getActiveDifficulty()
                local targetDiff, reason = chooseTargetDifficulty(nil)
                logLine(string.format("Post-match decision: cur=%s -> target=%s (%s)", curDiff, targetDiff, reason))

                if targetDiff == "Stop" then
                    STATE.Phase = "DailyDone"
                    logLine("All 175/175 daily rerolls complete — pausing per afterDailyCap=Stop.")
                    CONFIG.Enabled = false
                    replayScheduled = false
                    return
                elseif targetDiff == "WaitReset" or targetDiff ~= curDiff then
                    switchKaijuStage(targetDiff)
                    replayScheduled = false
                    return
                elseif needsGoldShopLobbyDetour() then
                    logLine("4h Gold Shop rotation pending -> LobbyTeleport to buy Gold packs / TraitCrystal / PotentialKey...")
                    local lobbyTp = events and events:FindFirstChild("LobbyTeleport")
                    if lobbyTp and lobbyTp:IsA("RemoteEvent") then
                        for _ = 1, 3 do
                            if not alive then break end
                            pcall(function() lobbyTp:FireServer("request") end)
                            task.wait(3.0)
                        end
                    end
                    replayScheduled = false
                    return
                end

                -- Wait up to 4s for ReplicatedStorage.Votes.GameFinish before voting Restart (prevents dropped votes!)
                local voteEv = events and events:FindFirstChild("VoteEvent")
                local waitV = os.clock() + 4.0
                while alive and os.clock() < waitV do
                    local vf = ReplicatedStorage:FindFirstChild("Votes")
                    if vf and vf:FindFirstChild("GameFinish") then break end
                    task.wait(0.15)
                end

                for attempt = 1, 8 do
                    if not alive or not CONFIG.Enabled then break end
                    if getWave() <= 1 and gsGet("GameFinished", false) ~= true then
                        break
                    end
                    local alreadyVoted = false
                    pcall(function()
                        local vf = ReplicatedStorage:FindFirstChild("Votes")
                        local gf = vf and vf:FindFirstChild("GameFinish")
                        local pv = gf and gf:FindFirstChild("PlayerVote")
                        local myV = pv and pv:FindFirstChild(LocalPlayer.Name)
                        if myV and myV.Value == "Restart" then alreadyVoted = true end
                    end)
                    if not alreadyVoted and voteEv then
                        logLine("Voting GameFinish -> Restart (in-server retry, attempt " .. attempt .. ")...")
                        pcall(function() voteEv:FireServer("GameFinish", "Restart") end)
                    end
                    task.wait(1.2)
                end
                replayScheduled = false
            end)
        end
    end

    if endGameEv and endGameEv:IsA("RemoteEvent") then
        trackConn(endGameEv.OnClientEvent:Connect(function(wonArg, matchTime, _stars, rewardsTbl, starRewardsTbl, xpArg, unitsTbl)
            handleRunEnd(wonArg, matchTime, rewardsTbl, starRewardsTbl, unitsTbl, xpArg)
        end))
    end

    -- Non-blocking slotbar mapper (never stalls StartVote / Class selection at 6 FPS!)
    local slots = {}
    local byRole = {}
    local extras = {}
    local commanderSlot = nil
    local slotsMapped = false
    local lastSlotTry = 0

    local function pickCommanderSlot()
        local kw = string.lower(CONFIG.CommanderTarget or "gojo")
        for idx = 1, 6 do
            local s = slots[idx]
            if s and s.role ~= "Farm" then
                if string.find(string.lower(s.unitName .. " " .. s.displayName .. " " .. s.role), kw, 1, true) then
                    return s
                end
            end
        end
        return byRole.Gojo or byRole.Gohu or byRole.SoloWoo or extras[1]
    end

    local function tryMapSlotbar()
        if slotsMapped then return true end
        if (os.clock() - lastSlotTry) < 0.4 then return false end
        lastSlotTry = os.clock()
        local loaded = loadSlotbarInfo()
        if next(loaded) == nil then
            STATE.LastStatus = "Waiting for Slotbar/Profile..."
            return false
        end
        slots = loaded
        table.clear(byRole)
        table.clear(extras)
        for idx = 1, 6 do
            local s = slots[idx]
            if s then
                if s.role ~= "Other" and not byRole[s.role] then
                    byRole[s.role] = s
                else
                    table.insert(extras, s)
                end
            end
        end
        commanderSlot = pickCommanderSlot()
        slotsMapped = true
        local roleNames = {}
        for r, s in pairs(byRole) do table.insert(roleNames, r .. "=" .. s.slotName .. "(" .. s.displayName .. ")") end
        logLine("Hotbar mapped: " .. table.concat(roleNames, ", "))
        return true
    end
    tryMapSlotbar()

    -- Helper: reset per-run flags when a Replay begins inside the same server
    local function resetPerRunState()
        STATE.Class = nil
        STATE.SP = 0
        STATE.SuitNodes = {}
        STATE.CommanderDone = false
        STATE.CommanderPend = false
        STATE.ExtermUsed = false
        STATE.MushroomsCleared = 0
        STATE.MatchEnded = false
        STATE.RunStartClock = os.clock()
        STATE.BossWave30T0 = nil
        STATE.UVFirstFiredGTime = nil
        STATE.UVActiveUntilGTime = 0
        STATE.SjwFiredW30 = false
        STATE.DeltaFiredW30 = false
        STATE.DioTSFiredW30 = false
        STATE.DioTSUntilGTime = 0
        STATE.JuliusFiredW30 = false
        STATE.YutaMimicryFiredW30 = false
        STATE.KafkaFiredW30 = false
        STATE.TojiAutoUseTriedAt = 0
        STATE.TojiW30ForcedAt = 0
        STATE.ExtermFiredW30 = false
        STATE.GohunRelocated = false
        STATE.RestartSettleUntil = os.clock() + 1.5
        STATE.TickErrCount = 0
        STATE.LastTickError = ""
        slotsMapped = false
        lastSlotTry = 0
        local invSnap = countInventoryItem("BeastCrystal")
        if invSnap ~= nil then STATE.RunStartBeastInv = invSnap end
        table.clear(STATE.ActiveCooldown)
        table.clear(STATE.FailedSpots)
        _lastChaosSent = nil
        _lastChaosRetry = 0
        _lastAutoSkipSent = nil
        _lastSpeedRetry = 0
        if kaijuEv then pcall(function() kaijuEv:FireServer("Hello") end) end
    end

    local lastWaveSeen = -1
    local lastClassTry = 0
    local lastSuitTry = 0
    local lastStartVote = 0
    local lastSkipPoll = 0

    local lastTickErrLog = 0

    -- Dedicated non-blocking Mushroom cleaner thread (NEVER stalls upgrades, Chaos, or W30 burst at 6 FPS!)
    task.spawn(function()
        while alive do
            if CONFIG.Enabled and CONFIG.AutoMushrooms and not STATE.MatchEnded and STATE.Class ~= "Destroyer" and os.clock() >= (STATE.RestartSettleUntil or 0) then
                pcall(clearMushroomsStep)
            end
            task.wait(0.35)
        end
    end)

    -- Single-pass per-tick placed unit bucket cache (replaces 15x/tick UnitsPlaced scans & fixes nil gohus/yutas crash!)
    local EMPTY_LIST = {}
    local placedBuckets = { [1] = {}, [2] = {}, [3] = {}, [4] = {}, [5] = {}, [6] = {} }
    local function refreshPlacedBuckets()
        for i = 1, 6 do
            table_clear(placedBuckets[i])
        end
        if not slotsMapped then return end
        local folder = Workspace:FindFirstChild("UnitsPlaced")
        if not folder then return end
        local list = folder:GetChildren()
        for i = 1, #list do
            local m = list[i]
            if m:IsA("Model") then
                local cfg = m:FindFirstChild("configuration")
                local owner = cfg and cfg:FindFirstChild("Owner")
                local isMine = false
                if owner then
                    if owner.ClassName == "StringValue" then
                        isMine = (owner.Value == LocalPlayer.Name)
                    elseif owner.ClassName == "ObjectValue" then
                        isMine = (owner.Value == LocalPlayer)
                    end
                end
                if isMine then
                    local mUuid = m:GetAttribute("UUID")
                    local mName = m.Name
                    for idx = 1, 6 do
                        local s = slots[idx]
                        if s and ((s.uuid and mUuid == s.uuid) or mName == s.unitName) then
                            table_insert(placedBuckets[idx], m)
                            break
                        end
                    end
                end
            end
        end
    end
    local function bucketFor(slotInfo)
        return (slotInfo and placedBuckets[slotInfo.idx]) or EMPTY_LIST
    end

    -- ========================================================================
    -- MAIN TICK LOOP (0.10s, xpcall-guarded against transient Replay/Reset nils!)
    -- ========================================================================
    local function runMatchTick()
        local w = getWave()
        local yen = getMoney()
        STATE.Wave = w
        STATE.Money = yen
        STATE.ActiveDiff = getActiveDifficulty()
        if not slotsMapped then
            tryMapSlotbar()
        end

        -- Detect seamless in-server Replay reset (immune to CurrentWave/GameFinished replication order!)
        local finishedNow = (gsGet("GameFinished", false) == true)
        if (not finishedNow) and w <= 1 and (
            lastWaveSeen >= 5
            or (STATE.MatchEnded and (os_clock() - (STATE.MatchEndedAt or 0)) >= 1.5)
        ) then
            logLine("New replayed run detected — resetting run state!")
            resetPerRunState()
        end
        lastWaveSeen = w

        if finishedNow and not STATE.MatchEnded then
            handleRunEnd(nil, nil, nil, nil, nil)
        end

        if not CONFIG.Enabled or STATE.MatchEnded then
            task_wait(0.35)
        else
            -- Single O(N) pass over UnitsPlaced for the entire tick!
            refreshPlacedBuckets()

            local farmSlot   = byRole.Farm
            local gojoSlot   = byRole.Gojo
            local gohuSlot   = byRole.Gohu
            local tojiSlot   = byRole.Toji
            local yutaSlot   = byRole.Yuta
            local gohunSlot  = byRole.Gohun
            local kaidoSlot  = byRole.Kaido
            local deltaSlot  = byRole.Delta
            local dioSlot    = byRole.Dio
            local juliusSlot = byRole.Julius
            local igrosSlot  = byRole.Igros
            local sjwSlot    = byRole.SoloWoo
            local kafkaSlot  = byRole.Kafka

            local farms      = bucketFor(farmSlot)
            local gojos      = bucketFor(gojoSlot)
            local gohus      = bucketFor(gohuSlot)
            local tojis      = bucketFor(tojiSlot)
            local yutas      = bucketFor(yutaSlot)
            local gohuns     = bucketFor(gohunSlot)
            local kaidos     = bucketFor(kaidoSlot)
            local deltas     = bucketFor(deltaSlot)
            local dios       = bucketFor(dioSlot)
            local juliuss    = bucketFor(juliusSlot)
            local igross     = bucketFor(igrosSlot)
            local sjws       = bucketFor(sjwSlot)
            local kafkas     = bucketFor(kafkaSlot)
            local cmdrModels = bucketFor(commanderSlot)

            -- 1. Auto-Start Vote before Wave 1
            if CONFIG.AutoStart and not isMatchStarted() and (os_clock() - lastStartVote) > 1.5 then
                lastStartVote = os_clock()
                STATE.Phase = "StartVote"
                if packets and packets.StartVoteRequest then
                    pcall(packets.StartVoteRequest.Fire, packets.StartVoteRequest)
                end
                local gsv = events and events:FindFirstChild("GameStartVote")
                if gsv and gsv.ClassName == "RemoteEvent" then
                    pcall(gsv.FireServer, gsv, true)
                end
            end

            -- 2. Select Kaiju Class immediately (Wave 0/1)
            if kaijuReq and not STATE.Class and (os_clock() - lastClassTry) > 1.5 then
                lastClassTry = os_clock()
                local wantClass = CONFIG.KaijuClass
                local okC, resC = pcall(kaijuReq.InvokeServer, kaijuReq, "Class", wantClass)
                if okC and type(resC) == "table" and resC.ok then
                    STATE.Class = wantClass
                    if wantClass == "Commander" then STATE.CommanderPend = true end
                    logLine("Selected Kaiju Class: " .. wantClass)
                elseif okC and type(resC) == "table" and wantClass == "Destroyer" and string_find(string_lower(tostring(resC.message or "")), "already", 1, true) then
                    local ok2, res2 = pcall(kaijuReq.InvokeServer, kaijuReq, "Class", "Commander")
                    if ok2 and type(res2) == "table" and res2.ok then
                        STATE.Class = "Commander"
                        STATE.CommanderPend = true
                        logLine("Destroyer taken — switched to Commander!")
                    end
                end
            end

            -- 3. Speed & Chaos Controller (gohus/yutas/farms/cmdrModels all pre-populated from single snapshot!)
            local earlyDefenseUp
            if CONFIG.Strategy == "Killbox" then
                earlyDefenseUp = (not farmSlot) or (#farms >= 1) or (w >= 2)
            elseif STATE.Class == "Commander" then
                earlyDefenseUp = (#cmdrModels > 0) and (STATE.CommanderDone or getUnitUpgradeLevel(cmdrModels[1]) >= 4)
            else
                earlyDefenseUp = (#gohus >= 1) or (#yutas >= 1) or (#cmdrModels > 0 and getUnitUpgradeLevel(cmdrModels[1]) >= 4)
            end
            local wantChaos = CONFIG.AutoChaos and earlyDefenseUp and (w >= CONFIG.ChaosStartWave) and (w < CONFIG.ChaosStopWave)
            applySpeedAndChaos(2, wantChaos)

            -- Fallback CanSkip poll
            if (CONFIG.AutoSkip or wantChaos) and packets and packets.SkipVoteRequest and gsGet("CanSkip", false) == true and (os_clock() - lastSkipPoll) >= 0.75 then
                lastSkipPoll = os_clock()
                pcall(packets.SkipVoteRequest.Fire, packets.SkipVoteRequest, true)
            end

            -- 4. Mushrooms handled asynchronously by background worker thread

            -- 5. Auto-Buy Optimal Suit Tree (whenever SP available)
            if CONFIG.AutoSuit and kaijuReq and STATE.SP >= 2 and (os_clock() - lastSuitTry) >= 1.2 then
                for i = 1, #SUIT_BUILD_ORDER do
                    local step = SUIT_BUILD_ORDER[i]
                    local curRank = tonumber(STATE.SuitNodes[step.id]) or 0
                    if curRank < step.targetRank then
                        if STATE.SP >= step.cost then
                            lastSuitTry = os_clock()
                            local okB, resB = pcall(kaijuReq.InvokeServer, kaijuReq, "Buy", step.id)
                            if okB and type(resB) == "table" and resB.ok then
                                STATE.SuitNodes[step.id] = curRank + 1
                                STATE.SP = math_max(0, STATE.SP - step.cost)
                                logLine(string_format("Suit Bought: %s Rank %d", step.id, curRank + 1))
                            end
                        end
                        break
                    end
                end
            end

            -- 6. PLACEMENT & UPGRADE STATE MACHINE (SPAWNCAMP TURBO vs SAFE CONVERGENCE)
            STATE.Phase = string_format("Wave %d", w)

            local useSplit = (CONFIG.Strategy == "SplitSpawn")
            local useKillbox = (CONFIG.Strategy == "Killbox")
            local airUnitCount = 0
            for idx = 1, 6 do
                local s = slots[idx]
                if s and s.role ~= "Farm" then
                    local ut = string.lower(tostring(s.unitType or ""))
                    local pt = string.lower(tostring(s.placementType or ""))
                    if ut == "hybrid" or ut == "air" or pt == "air" or s.role == "Gohu" or s.role == "Gohun" or s.role == "Kaido" or s.role == "Kafka" or s.role == "Toji" then
                        airUnitCount += 1
                    end
                end
            end
            local full3LaneAir = useSplit and (airUnitCount >= 3)

            -- Killbox synergy geometry (ALL 6 spots 0/18 server PlacementCheck clean, ALL <= 10.0 studs from Speedcart -15%!):
            --   Toji    at Slot5   (-93,-307): dMerge=8.6, dFarm=10.0, dGohu=17.2, dYuta(Slot4)=6.1 -> Gohu & Yuta BOTH inside Toji's Assassin's Instinct!
            --   Yuta    at Slot4   (-87,-306): dFarm=7.0,  dToji=6.1,  dGohu=12.0, dGojo=16.2, dSoloWoo=6.1 -> ALL allies inside Yuta's Cursed Mimicry!
            --   SoloWoo at SoloWoo (-81,-305): dFarm=8.5,  dYuta=6.1,  dGohu=8.2,  dPath=10.6 -> full trunk AOE & Monarch Destruction!
            local spotFarm   = full3LaneAir and SPAWN_SPOTS.Spawn1C or (useKillbox and KILLBOX_SPOTS.Farm   or ROLE_SPOTS.Farm)
            local spotGojo   = useSplit and SPAWN_SPOTS.Spawn1B     or (useKillbox and KILLBOX_SPOTS.Gojo   or ROLE_SPOTS.Gojo)
            local spotGohu   = full3LaneAir and SPAWN_SPOTS.Spawn1D or (useKillbox and KILLBOX_SPOTS.Gohu   or ROLE_SPOTS.Gohu)
            local spotToji   = useSplit and SPAWN_SPOTS.Spawn2A     or (useKillbox and KILLBOX_SPOTS.Slot5  or ROLE_SPOTS.Extra2)
            local spotYuta   = useSplit and SPAWN_SPOTS.Spawn3B     or (useKillbox and KILLBOX_SPOTS.Slot4  or ROLE_SPOTS.Extra1)
            local spotKaido  = useSplit and SPAWN_SPOTS.Spawn2A     or (useKillbox and (yutaSlot and KILLBOX_SPOTS.Extra1 or KILLBOX_SPOTS.Slot4) or ROLE_SPOTS.Extra1)
            local spotSjw    = useSplit and (kaidoSlot and SPAWN_SPOTS.Spawn3A or SPAWN_SPOTS.Spawn2A) or (useKillbox and KILLBOX_SPOTS.SoloWoo or ROLE_SPOTS.SoloWoo)
            local spotDio    = useSplit and (kaidoSlot and SPAWN_SPOTS.Spawn3B or SPAWN_SPOTS.Spawn3A) or (useKillbox and ((kaidoSlot or yutaSlot) and (tojiSlot and KILLBOX_SPOTS.Extra1 or KILLBOX_SPOTS.Slot5) or KILLBOX_SPOTS.Slot4) or ROLE_SPOTS.Dio)
            local spotJulius = useSplit and SPAWN_SPOTS.Spawn2B     or (useKillbox and (tojiSlot and KILLBOX_SPOTS.Extra2 or KILLBOX_SPOTS.Slot5) or ROLE_SPOTS.Julius)
            local spotGohunFinal = useSplit and SPAWN_SPOTS.Spawn3B or (useKillbox and (tojiSlot and KILLBOX_SPOTS.Extra2 or KILLBOX_SPOTS.Slot5) or ROLE_SPOTS.Extra2)

            -- Killbox farm-first: place & max Speedcart 7/7 from W1 under Chaos before spending on combat units
            local killboxFarmFirst = useKillbox and (farmSlot ~= nil)
            local farmMaxedEarly = (not farmSlot) or (#farms > 0 and getUnitNextUpgradeCost(farms[1], farmSlot) == nil)
            local killboxCombatReady = (not killboxFarmFirst) or farmMaxedEarly or (w >= 12)

            -- Step A: Place Speedcart FIRST; in Safe/SplitSpawn also place cheap Wave-1 opener
            local hasCheapW1 = (tojiSlot ~= nil) or (gohunSlot ~= nil) or (yutaSlot ~= nil)
            local needKaidoW1First = (not killboxFarmFirst) and (not hasCheapW1) and (kaidoSlot ~= nil) and (#kaidos == 0) and (farmSlot ~= nil) and (#farms == 0)
                and (yen >= kaidoSlot.placePrice) and (yen < (farmSlot.placePrice + kaidoSlot.placePrice))
            if needKaidoW1First then
                local m = placeUnitAt(kaidoSlot, spotKaido)
                if m then
                    setUnitPriority(m, "First")
                    kaidos = getPlacedBySlot(kaidoSlot)
                    yen = getMoney()
                end
            end
            if farmSlot and #farms < farmSlot.maxPlace and yen >= farmSlot.placePrice then
                placeUnitAt(farmSlot, spotFarm)
                yen = getMoney()
                farms = getPlacedBySlot(farmSlot)
                farmMaxedEarly = (#farms > 0 and getUnitNextUpgradeCost(farms[1], farmSlot) == nil)
                killboxCombatReady = (not killboxFarmFirst) or farmMaxedEarly or (w >= 12)
            end
            if killboxCombatReady then
                -- In Killbox farm-first mode, place Gohu + Gojo BEFORE Taja so Air & Commander Free-Max go down immediately after Speedcart 7/7!
                if (not killboxFarmFirst) and tojiSlot and #tojis == 0 and yen >= tojiSlot.placePrice then
                    local m = placeUnitAt(tojiSlot, spotToji)
                    if m then
                        setUnitPriority(m, "First")
                        tojis = getPlacedBySlot(tojiSlot)
                        yen = getMoney()
                    end
                elseif (not killboxFarmFirst) and (useKillbox or useSplit) and gohunSlot and #gohuns == 0 and not STATE.GohunRelocated and yen >= gohunSlot.placePrice then
                    local m = placeUnitAt(gohunSlot, SPAWN_SPOTS.Spawn1A)
                    if m then
                        setUnitPriority(m, "First")
                        gohuns = getPlacedBySlot(gohunSlot)
                        yen = getMoney()
                    end
                elseif (not tojiSlot) and (not gohunSlot) and yutaSlot and #yutas == 0 and (#gojos == 0) and yen >= yutaSlot.placePrice then
                    local m = placeUnitAt(yutaSlot, spotYuta)
                    if m then
                        setUnitPriority(m, "First")
                        yutas = getPlacedBySlot(yutaSlot)
                        yen = getMoney()
                    end
                elseif (not hasCheapW1) and kaidoSlot and #kaidos == 0 and (#gojos == 0) and yen >= kaidoSlot.placePrice then
                    local m = placeUnitAt(kaidoSlot, spotKaido)
                    if m then
                        setUnitPriority(m, "First")
                        kaidos = getPlacedBySlot(kaidoSlot)
                        yen = getMoney()
                    end
                end
            end

            -- Step B: Place Gojo [Limitless/Reborn] (4,000¥) & IMMEDIATELY Commander FREE-MAX!
            -- In Killbox farm-first mode, wait until Speedcart 7/7 (and Gohu if equipped) or W12 failsafe.
            local canPlaceGojo = (not killboxFarmFirst) or (farmMaxedEarly and (#gohus >= 1 or not gohuSlot)) or (w >= 12)
            if canPlaceGojo and gojoSlot and #gojos < gojoSlot.maxPlace and yen >= gojoSlot.placePrice then
                local m = placeUnitAt(gojoSlot, spotGojo)
                if m then
                    setUnitPriority(m, "First")
                    gojos = getPlacedBySlot(gojoSlot)
                    yen = getMoney()
                end
            end

            -- Fire Commander FREE-MAX on target unit the instant it exists!
            if kaijuReq and STATE.Class == "Commander" and not STATE.CommanderDone and commanderSlot then
                local tModels = (#cmdrModels > 0 and cmdrModels) or getPlacedBySlot(commanderSlot)
                if #tModels > 0 then
                    local targetModel = tModels[1]
                    if targetModel:GetAttribute("KaijuCommander") == true then
                        STATE.CommanderDone = true
                        STATE.CommanderPend = false
                    else
                        local okCmd, resCmd = pcall(kaijuReq.InvokeServer, kaijuReq, "Commander", targetModel)
                        if okCmd and type(resCmd) == "table" and resCmd.ok then
                            STATE.CommanderDone = true
                            STATE.CommanderPend = false
                            logLine("COMMANDER FREE-MAX APPLIED -> " .. commanderSlot.displayName .. "!")
                        end
                    end
                end
            end

            -- Killbox farm-first: max Speedcart straight to 7/7 before Gohu/Gojo; Safe/Split: after primary Gojo
            local primaryPlaced = killboxFarmFirst or (not gojoSlot) or (#gojos >= 1)
            if primaryPlaced then
                -- Step C: Upgrade Speedcart directly to max (Killbox) or to Upg 3 early (Safe/Split)
                local needSaveForGohu = (not killboxFarmFirst) and (gohuSlot ~= nil) and (#gohus == 0) and (w >= 4)
                local needSaveForKaido = useSplit and (kaidoSlot ~= nil) and (#kaidos == 0) and (w >= 7)
                if farmSlot and #farms > 0 and not needSaveForGohu and not needSaveForKaido then
                    local cost, lvl = getUnitNextUpgradeCost(farms[1], farmSlot)
                    local farmTarget = (killboxFarmFirst or #gohus >= 1) and farmSlot.maxUpgrades or 3
                    if cost and lvl < farmTarget and yen >= cost then
                        if upgradeUnitOnce(farms[1]) then
                            yen = getMoney()
                        end
                    end
                end

                local farmMaxed = (not farmSlot) or (#farms == 0) or (getUnitNextUpgradeCost(farms[1], farmSlot) == nil)
                local allowCombatPlacements = (not killboxFarmFirst) or farmMaxed or (w >= 12)

                -- Step D1 (SplitSpawn only): Place Dragon Emperor [Hybrid] at Spawn 2 BEFORE Wave 10
                if useSplit and kaidoSlot and #kaidos < kaidoSlot.maxPlace and yen >= kaidoSlot.placePrice then
                    local m = placeUnitAt(kaidoSlot, spotKaido)
                    if m then
                        setUnitPriority(m, "First")
                        kaidos = getPlacedBySlot(kaidoSlot)
                        yen = getMoney()
                    end
                end

                -- Step D2: Place Gohu [Instinct] (6,900¥, Hybrid Air+Ground!) inside Speedcart -15% AND Commander Gojo +35% share!
                if allowCombatPlacements and gohuSlot and #gohus < gohuSlot.maxPlace and yen >= gohuSlot.placePrice then
                    local m = placeUnitAt(gohuSlot, spotGohu)
                    if m then
                        setUnitPriority(m, "First")
                        gohus = getPlacedBySlot(gohuSlot)
                        yen = getMoney()
                    end
                end

                -- Step D3: Place cheap Yoti [Evo] (1,350¥) right after Gohu so Pure Love Rika stacks & Toji Assassin's Instinct ramp early!
                if allowCombatPlacements and (#gohus >= 1 or not gohuSlot) and yutaSlot and #yutas < yutaSlot.maxPlace and yen >= yutaSlot.placePrice then
                    local m = placeUnitAt(yutaSlot, spotYuta)
                    if m then
                        setUnitPriority(m, "First")
                        yutas = getPlacedBySlot(yutaSlot)
                        yen = getMoney()
                    end
                end

                -- Step E: Finish maxing Speedcart (for non-Killbox paths or leftover levels)
                if farmSlot and #farms > 0 and not farmMaxed then
                    local cost = getUnitNextUpgradeCost(farms[1], farmSlot)
                    if cost and yen >= cost then
                        if upgradeUnitOnce(farms[1]) then yen = getMoney() end
                    end
                end

                -- Step E2: Relocate Gohun [Beast] from Spawn 1 -> unified 3-lane Killbox (at W10) or Spawn 3 (SplitSpawn at W12)
                local relocWave = useSplit and 12 or 10
                if (useKillbox or useSplit) and gohunSlot and not STATE.GohunRelocated and #gohus >= 1 and w >= relocWave and yen >= gohunSlot.placePrice then
                    if #gohuns > 0 then
                        logLine("Relocating Gohun [Beast] into unified 3-lane Killbox...")
                        sellUnitModel(gohuns[1])
                        gohuns = getPlacedBySlot(gohunSlot)
                        yen = getMoney()
                    end
                    if #gohuns == 0 and yen >= gohunSlot.placePrice then
                        local m = placeUnitAt(gohunSlot, spotGohunFinal)
                        if m then
                            setUnitPriority(m, "First")
                            STATE.GohunRelocated = true
                            gohuns = getPlacedBySlot(gohunSlot)
                            yen = getMoney()
                        end
                    end
                end

                -- Step F: Place all remaining combat units into the Killbox (don't stall past Wave 10/12!)
                if allowCombatPlacements and (#gohus >= 1 or not gohuSlot) and (farmMaxed or w >= 12) then
                    if tojiSlot and #tojis < tojiSlot.maxPlace and yen >= tojiSlot.placePrice then
                        local m = placeUnitAt(tojiSlot, spotToji)
                        if m then setUnitPriority(m, "First"); tojis = getPlacedBySlot(tojiSlot); yen = getMoney() end
                    end
                    if yutaSlot and #yutas < yutaSlot.maxPlace and yen >= yutaSlot.placePrice then
                        local m = placeUnitAt(yutaSlot, spotYuta)
                        if m then setUnitPriority(m, "First"); yutas = getPlacedBySlot(yutaSlot); yen = getMoney() end
                    end
                    if not useSplit and kaidoSlot and #kaidos < kaidoSlot.maxPlace and yen >= kaidoSlot.placePrice then
                        local m = placeUnitAt(kaidoSlot, spotKaido)
                        if m then setUnitPriority(m, "First"); kaidos = getPlacedBySlot(kaidoSlot); yen = getMoney() end
                    end
                    if (killboxFarmFirst or (not useKillbox and not useSplit)) and gohunSlot and #gohuns < gohunSlot.maxPlace and yen >= gohunSlot.placePrice then
                        local m = placeUnitAt(gohunSlot, spotGohunFinal)
                        if m then setUnitPriority(m, "First"); STATE.GohunRelocated = true; gohuns = getPlacedBySlot(gohunSlot); yen = getMoney() end
                    end
                    if dioSlot and #dios < dioSlot.maxPlace and yen >= dioSlot.placePrice then
                        local m = placeUnitAt(dioSlot, spotDio)
                        if m then dios = getPlacedBySlot(dioSlot); yen = getMoney() end
                    end
                    if sjwSlot and #sjws < sjwSlot.maxPlace and (useSplit or #dios >= 1 or not dioSlot) and yen >= sjwSlot.placePrice then
                        local m = placeUnitAt(sjwSlot, spotSjw)
                        if m then setUnitPriority(m, "First"); sjws = getPlacedBySlot(sjwSlot); yen = getMoney() end
                    end
                    if deltaSlot and #deltas < deltaSlot.maxPlace and yen >= deltaSlot.placePrice then
                        local m = placeUnitAt(deltaSlot, useSplit and SPAWN_SPOTS.Spawn2B or (useKillbox and (tojiSlot and KILLBOX_SPOTS.Extra2 or KILLBOX_SPOTS.Slot5) or ROLE_SPOTS.Extra2))
                        if m then deltas = getPlacedBySlot(deltaSlot); yen = getMoney() end
                    end
                    if kafkaSlot and #kafkas < kafkaSlot.maxPlace and yen >= kafkaSlot.placePrice then
                        local kSpot = useSplit and SPAWN_SPOTS.Spawn2B or (useKillbox and (tojiSlot and KILLBOX_SPOTS.Extra1 or KILLBOX_SPOTS.Slot5) or ROLE_SPOTS.Extra1)
                        local m = placeUnitAt(kafkaSlot, kSpot)
                        if m then setUnitPriority(m, "First"); kafkas = getPlacedBySlot(kafkaSlot); yen = getMoney() end
                    end
                    if juliusSlot and #juliuss < juliusSlot.maxPlace and (not CONFIG.SkipSlowers or w >= 29) and yen >= juliusSlot.placePrice then
                        local m = placeUnitAt(juliusSlot, spotJulius)
                        if m then juliuss = getPlacedBySlot(juliusSlot); yen = getMoney() end
                    end
                    if igrosSlot and #igross < igrosSlot.maxPlace and yen >= igrosSlot.placePrice then
                        local iSpot = useKillbox and (tojiSlot and KILLBOX_SPOTS.Extra2 or KILLBOX_SPOTS.Slot5) or ROLE_SPOTS.Extra2
                        local m = placeUnitAt(igrosSlot, iSpot)
                        if m then setUnitPriority(m, "First"); igross = getPlacedBySlot(igrosSlot); yen = getMoney() end
                    end
                    local extraSpots = useSplit
                        and { SPAWN_SPOTS.Spawn2B, SPAWN_SPOTS.Spawn3B, SPAWN_SPOTS.Spawn1A }
                        or  (useKillbox and { KILLBOX_SPOTS.Extra1, KILLBOX_SPOTS.Extra2, KILLBOX_SPOTS.Slot5 } or { ROLE_SPOTS.Extra1, ROLE_SPOTS.Extra2, ROLE_SPOTS.Extra3 })
                    for i, ex in ipairs(extras) do
                        local exPlaced = bucketFor(ex)
                        if #exPlaced < ex.maxPlace and yen >= ex.placePrice then
                            placeUnitAt(ex, extraSpots[((i - 1) % #extraSpots) + 1])
                            refreshPlacedBuckets()
                            yen = getMoney()
                        end
                    end
                end

                -- Step G: Milestone-First Combat Upgrade Priority (maxes Gohu + Taja [Evo] + Yoti [Evo] + SJW Upg 6 BEFORE Wave 30!)
                --   1) Gohu [Instinct] -> MAX (~95k w/ Speedcart, #1 Hybrid AOE + Commander +35% share + feeds Toji aura!)
                --   2) Taja [Evo]      -> MAX (~84k w/ Speedcart, x3.5 Boss Killer + +10% Crit / -5% SPA Phys aura!)
                --   3) Solo Woo        -> Upg 6 (~28.4k w/ Speedcart -> unlocks Monarch Destruction -10 shields!)
                --   4) Yoti [Evo]      -> MAX (~60.5k w/ Speedcart -> unlocks Cursed Mimicry + Rika +10% vuln!)
                --   5) DioOH / Kaido / Kafka (if equipped) -> MAX
                --   6) Solo Woo        -> Upg 7..11 (finishes remaining DMG with leftover W24-W30 Yen!)
                local kaidoPrep = useSplit and (#kaidos > 0) and (w >= 8) and (getUnitUpgradeLevel(kaidos[1]) < 4)
                local gohuLow = (#gohus > 0 and getUnitUpgradeLevel(gohus[1]) < 3)
                if farmMaxed or kaidoPrep or gohuLow then
                    local upgradeOrder = {}
                    if kaidoPrep then table.insert(upgradeOrder, { slot = kaidoSlot, models = kaidos, cap = 4, reserve = true }) end
                    if gohuSlot   then table.insert(upgradeOrder, { slot = gohuSlot,   models = gohus,  reserve = true }) end
                    if tojiSlot   then table.insert(upgradeOrder, { slot = tojiSlot,   models = tojis,  reserve = true }) end
                    if sjwSlot    then table.insert(upgradeOrder, { slot = sjwSlot,    models = sjws,   cap = 6, reserve = true }) end
                    if STATE.Class ~= "Commander" and gojoSlot then
                        -- Non-Commander (Destroyer/Exterminator): upgrade Gojo to Upg 6 (~93k) to unlock Unlimited Void before Wave 25/30!
                        table.insert(upgradeOrder, { slot = gojoSlot, models = gojos, cap = 6, reserve = true })
                    end
                    if yutaSlot   then table.insert(upgradeOrder, { slot = yutaSlot,   models = yutas,  reserve = true }) end
                    if dioSlot    then table.insert(upgradeOrder, { slot = dioSlot,    models = dios,   reserve = true }) end
                    if kaidoSlot and not kaidoPrep then table.insert(upgradeOrder, { slot = kaidoSlot, models = kaidos, reserve = true }) end
                    if kafkaSlot  then table.insert(upgradeOrder, { slot = kafkaSlot,  models = kafkas, reserve = true }) end
                    if sjwSlot    then table.insert(upgradeOrder, { slot = sjwSlot,    models = sjws }) end
                    if gojoSlot   then table.insert(upgradeOrder, { slot = gojoSlot,   models = gojos }) end
                    if gohunSlot and ((not useKillbox and not useSplit) or STATE.GohunRelocated) then
                        table.insert(upgradeOrder, { slot = gohunSlot, models = gohuns })
                    end
                    if igrosSlot  then table.insert(upgradeOrder, { slot = igrosSlot,  models = igross }) end
                    if deltaSlot  then table.insert(upgradeOrder, { slot = deltaSlot,  models = deltas }) end
                    if juliusSlot then table.insert(upgradeOrder, { slot = juliusSlot, models = juliuss }) end
                    for _, ex in ipairs(extras) do
                        table.insert(upgradeOrder, { slot = ex, models = bucketFor(ex) })
                    end

                    for _, item in ipairs(upgradeOrder) do
                        local needsMore = false
                        for _, m in ipairs(item.models) do
                            local lvl = getUnitUpgradeLevel(m)
                            if (not item.cap) or lvl < item.cap then
                                local cost = getUnitNextUpgradeCost(m, item.slot)
                                if cost then
                                    needsMore = true
                                    if yen >= cost then
                                        if upgradeUnitOnce(m) then
                                            yen = getMoney()
                                            local newLvl = getUnitUpgradeLevel(m)
                                            if (item.cap and newLvl >= item.cap) or getUnitNextUpgradeCost(m, item.slot) == nil then
                                                needsMore = false
                                            end
                                        end
                                    end
                                    break
                                end
                            end
                        end
                        if item.reserve and needsMore then
                            break
                        end
                    end
                end
            end

            -- 7. ZERO-GAP GAME-SCHEDULER WAVE-30 BOSS-SLAYER ABILITY ENGINE (EXACT AT 2x SPEED!)
            --    - Uses ReplicatedStorage.Libs.GameScheduler.getTime() + server Events.SpecialAbilityUse confirmation!
            --    - Monarch Destruction (300s global CD, 10 hits): SAVED 100% for Wave 30 -> -10 shields off ALL 3 bosses!
            --    - Flaming Wrath (100s local CD, 7 hits + Burn): only fires when boss is <= 34 studs from Kaido!
            --    - Unlimited Void (18.3 game-sec = 9.15s real @ 2x) -> ZERO-GAP chain -> Dio Heavens: Time Stop
            --      (22.0 game-sec = 11.0s real @ 2x) -> ZERO-GAP chain -> Unlimited Void RE-CAST!
            if CONFIG.AutoAbilities then
                local bossCnt, no9Cnt, nearestNo9Dist, nearestBossDist = getBossProximity(KILLBOX_CENTER)
                local nowAb = os.clock()

                -- Taja [Evo] Cursed Inventory: AutoUse on Waves 1..29 (Pistols vs Air, Tool vs Mobs, Heavenly Sword vs W20/W25 Bosses),
                -- then LOCK Heavenly Sword (Choice=1, x3.5 Boss DMG + +20% Range!) on Wave 30!
                if #tojis > 0 and hasSpecialAbilityUnlocked(tojis[1]) then
                    local tojiM = tojis[1]
                    if w < 30 then
                        if (nowAb - (STATE.TojiAutoUseTriedAt or 0)) >= 1.8 then
                            if setUnitAutoUse(tojiM, true) then
                                STATE.TojiAutoUseTriedAt = nowAb
                                logLine("Enabled Taja [Evo] Cursed Inventory AutoUse (W1-W29)")
                            end
                        end
                    else
                        local hasAuto = false
                        pcall(function() hasAuto = tojiM:HasTag("AutoUse") end)
                        if hasAuto and (nowAb - (STATE.TojiAutoUseTriedAt or 0)) >= 1.8 then
                            if setUnitAutoUse(tojiM, false) then
                                STATE.TojiAutoUseTriedAt = nowAb
                                logLine("Disabled Taja [Evo] AutoUse for Wave 30 Heavenly Sword lock")
                            end
                        elseif (not hasAuto) and (tojiM:GetAttribute("TojiWeaponIndex") ~= 1) and (nowAb - (STATE.TojiW30ForcedAt or 0)) >= 2.0 then
                            STATE.TojiW30ForcedAt = nowAb
                            fireSpecialAbility(tojiM, "Taja [Evo] -> Heavenly Sword (W30 x3.5 Boss!)", { Choice = 1 })
                        end
                    end
                end

                -- Wave 20: ONLY Flaming Wrath if a Honju is right in Kaido's range (CD back up well before W30!)
                if w == 20 and bossCnt > 0 and #kaidos > 0 then
                    if getNearestBossToUnit(kaidos[1]) <= 34 then
                        fireSpecialAbility(kaidos[1], "Flaming Wrath (W20)")
                    end
                end

                -- Wave 25: ONLY Unlimited Void if 2+ Honjus reach the Killbox (NEVER waste Monarch Destruction or Flaming Wrath!)
                if w == 25 and bossCnt >= 2 and nearestBossDist <= 42 and #gojos > 0 then
                    if gojos[1]:GetAttribute("GojoVoidTime") == nil then
                        fireSpecialAbility(gojos[1], "Unlimited Void (W25)")
                    end
                end

                -- Wave 30: Wait until Kaiju No. 9 enters the Merged-Trunk Killbox -> zero-gap UV <-> Dio 20s TS lock!
                if w >= 30 and (no9Cnt > 0 or bossCnt > 0) then
                    local now = os.clock()
                    local gNow = getGameTime()
                    if not STATE.BossWave30T0 then
                        STATE.BossWave30T0 = now
                        logLine("Wave 30 Kaiju No. 9 spawned — holding burst until boss enters Merged-Trunk Killbox...")
                    end
                    local dt30 = now - STATE.BossWave30T0
                    local bossDist = math.min(nearestNo9Dist, nearestBossDist)
                    local hasValidBossPos = (bossDist < 1e9)
                    local enteredKillbox = (bossDist <= 32) or ((not hasValidBossPos) and dt30 >= 25.0)
                    local bossInTeamRange = (bossDist <= 38) or ((not hasValidBossPos) and dt30 >= 30.0)

                    -- 1) Monarch Destruction (10 global hits -> -10 shields off ALL 3 bosses! Retries cleanly until SpecialAbilityUse confirms!)
                    if enteredKillbox and not STATE.SjwFiredW30 and #sjws > 0 then
                        if fireSpecialAbility(sjws[1], "Monarch Destruction (W30 - 10 shields off all 3!)") then
                            STATE.ActiveCooldown[sjws[1]] = now + 3.0
                        end
                    end

                    -- 1B) Yoti [Evo] Cursed Mimicry (copies Gohu [Light +15% DMG + giant AOE] -> Toji [Fierce +25% Crit DMG] -> SJW [Dark Flames] for 15s!)
                    if enteredKillbox and not STATE.YutaMimicryFiredW30 and #yutas > 0 and hasSpecialAbilityUnlocked(yutas[1]) then
                        local mimicTarget = gohus[1] or tojis[1] or sjws[1] or dios[1] or gojos[1]
                        if mimicTarget and mimicTarget.Parent then
                            if fireSpecialAbility(yutas[1], "Yoti [Evo] Cursed Mimicry -> " .. tostring(mimicTarget.Name) .. " (W30)", { Targets = { mimicTarget } }) then
                                STATE.ActiveCooldown[yutas[1]] = now + 3.0
                                if not specialUseEv then STATE.YutaMimicryFiredW30 = true end
                            end
                        end
                    end

                    -- 1C) Kafko [Kaji 8] Kaiju No. 8 Transform (if equipped & 100% Combat Power ready; never early-roars!)
                    if enteredKillbox and not STATE.KafkaFiredW30 and #kafkas > 0 and hasSpecialAbilityUnlocked(kafkas[1]) then
                        local kM = kafkas[1]
                        if kM:GetAttribute("AbilityReady") == true and kM:GetAttribute("KajiForm") ~= true then
                            if fireSpecialAbility(kM, "Kafko [Kaji 8] Transform (W30 +250% DMG & Fear!)") then
                                STATE.ActiveCooldown[kM] = now + 3.0
                                if not specialUseEv then STATE.KafkaFiredW30 = true end
                            end
                        end
                    end

                    -- 2) Delta Force Core Breaker (15% Max HP global nuke, if equipped)
                    if enteredKillbox and not STATE.DeltaFiredW30 and #deltas > 0 then
                        if fireSpecialAbility(deltas[1], "Delta Force Core Breaker (W30)") then
                            STATE.ActiveCooldown[deltas[1]] = now + 3.0
                        end
                    end

                    -- 3) Flaming Wrath (7 local hits + Burning — ONLY when a boss is physically inside Kaido's range!)
                    if #kaidos > 0 and getNearestBossToUnit(kaidos[1]) <= 34 then
                        if fireSpecialAbility(kaidos[1], "Flaming Wrath (W30 - 7 shields + Burn)") then
                            STATE.ActiveCooldown[kaidos[1]] = now + 4.0
                        end
                    end

                    local gojoUVActive = (#gojos > 0) and ((gojos[1]:GetAttribute("GojoVoidTime") ~= nil) or (gNow < (STATE.UVActiveUntilGTime or 0)))
                    local dioTSActive = (gNow < (STATE.DioTSUntilGTime or 0))

                    -- 4) Unlimited Void: fires when boss enters <= 32 studs and neither UV nor Dio 20s TS is active!
                    --    (Short 2.2s retry window so UV re-casts the instant Dio TS ends!)
                    if #gojos > 0 and (not gojoUVActive) and (not dioTSActive) and enteredKillbox then
                        local tag = STATE.UVFirstFiredGTime and "Unlimited Void RE-CAST (W30)" or "Unlimited Void (W30 Killbox)"
                        if fireSpecialAbility(gojos[1], tag) then
                            STATE.ActiveCooldown[gojos[1]] = now + 2.2
                            -- Fallback timestamp in case SpecialAbilityUse event didn't exist on server
                            if not specialUseEv then
                                STATE.UVFirstFiredGTime = STATE.UVFirstFiredGTime or gNow
                                STATE.UVActiveUntilGTime = gNow + 18.3
                            end
                        end
                    end

                    -- 5) ZERO-GAP Dio Heavens: Time Stop (20s MAP-WIDE freeze!):
                    --    Fires the EXACT game-second UV #1 ends (gNow >= UVActiveUntilGTime and GojoVoidTime == nil)
                    --    while a boss is in team range (<= 38 studs) — NO 18.7-second 2x-speed timer bug!
                    local uvFinishedAtLeastOnce = (STATE.UVFirstFiredGTime ~= nil) and (not gojoUVActive)

                    if STATE.Class == "Exterminator" and not STATE.ExtermUsed and not STATE.ExtermFiredW30 and uvFinishedAtLeastOnce and bossInTeamRange then
                        STATE.ExtermFiredW30 = true
                        pcall(function() kaijuReq:InvokeServer("Exterminate") end)
                        logLine("Triggered EXTERMINATOR cooldown reset + -25% SPA!")
                    end

                    if not STATE.DioTSFiredW30 and uvFinishedAtLeastOnce and (not dioTSActive) and bossInTeamRange then
                        if #dios > 0 and fireSpecialAbility(dios[1], "Heaven's Time Stop (W30 ZERO-GAP 20s!)") then
                            STATE.ActiveCooldown[dios[1]] = now + 2.5
                            if not specialUseEv then
                                STATE.DioTSFiredW30 = true
                                STATE.DioTSUntilGTime = gNow + 22.0
                            end
                        end
                    end

                    local juliusReady = uvFinishedAtLeastOnce and (not dioTSActive) and ((#dios == 0) or STATE.DioTSFiredW30)
                    if not STATE.JuliusFiredW30 and juliusReady and bossInTeamRange then
                        if #juliuss > 0 and fireSpecialAbility(juliuss[1], "Julius Time Control (W30 chain)") then
                            STATE.ActiveCooldown[juliuss[1]] = now + 3.0
                            if not specialUseEv then STATE.JuliusFiredW30 = true end
                        end
                    end
                end
            end
        end
    end

    while alive do
        local okTick, errTick = xpcall(runMatchTick, function(e)
            return tostring(e)
        end)
        if not okTick then
            STATE.TickErrCount = (STATE.TickErrCount or 0) + 1
            STATE.LastTickError = tostring(errTick)
            local nowErr = os.clock()
            if (nowErr - lastTickErrLog) >= 5.0 then
                lastTickErrLog = nowErr
                logLine("Recovered tick error: " .. tostring(errTick))
            end
        end
        task.wait(0.10)
    end
end

-- ============================================================================
-- 11. ENTRY POINT
-- ============================================================================
buildHud()
startGcPulseAndLowRam()

-- Warm up Profile / GameStore / Registry in background immediately (zero blocking!)
pcall(getLocalProfile)
pcall(getRegistry)
pcall(getFracturesLib)
if not isLobbyPlace() then
    pcall(getGameStore)
end

-- Paint HUD synchronously ONCE right now so "Initializing..." disappears in <1ms!
do
    local okH, errH = pcall(refreshHud)
    if not okH and hudRefs.stats then
        pcall(function() hudRefs.stats.Text = "HUD ERR: " .. tostring(errH) end)
    end
end

-- Dedicated non-blocking HUD & Daily-Cap refresher
task.spawn(function()
    while alive do
        local okH, errH = pcall(refreshHud)
        if not okH and hudRefs.stats then
            pcall(function() hudRefs.stats.Text = "HUD ERR: " .. tostring(errH) end)
        end
        task.wait(0.35)
    end
end)
task.spawn(function()
    while alive do
        pcall(getDailyCrystalStatus)
        task.wait(2.0)
    end
end)

local function runSafe(label, fn)
    task.spawn(function()
        local ok, err = xpcall(fn, function(e)
            return tostring(e) .. "\n" .. (debug and debug.traceback and debug.traceback("", 2) or "")
        end)
        if not ok then
            STATE.Phase = "Error"
            logLine("ERR(" .. label .. "): " .. (string.match(tostring(err), "^([^\n]+)") or tostring(err)))
            pcall(warn, "[KaijuFarm FATAL " .. label .. "]\n" .. tostring(err))
        end
    end)
end

if isLobbyPlace() then
    runSafe("Lobby", runLobbyLoop)
else
    runSafe("Match", runMatchLoop)
end
