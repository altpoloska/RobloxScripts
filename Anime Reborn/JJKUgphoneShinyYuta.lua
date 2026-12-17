--!nocheck
--!optimize 2
--==============================================================================
-- Anime Reborn — UGPhone Twink Edition: Headless Shiny Yuta Hunter (v3.0)
-- Category : Reroll & Save-Lock Automation + Lobby Reroll Ultra-FPS Purge
-- Target   : PlaceId 17046374415 (Lobby v7525) | 8+ Unattended UGPhone Alts
-- Config   : workspace/ar_jjk_ugphone_<Username>.json
-- Cleanup  : getgenv()._JJK_UG_CLEANUP()
-- Hotkeys  : [F6] Pause | [F7] Commit | [F8] Hop | [F9] 3D | [END] Unload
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
local Instance_new, Color3_fromRGB, UDim2_new, UDim2_fromOffset, Vector2_zero, Vector3_new, Vector3_zero, CFrame_new =
    Instance.new, Color3.fromRGB, UDim2.new, UDim2.fromOffset, Vector2.zero, Vector3.new, Vector3.zero, CFrame.new
local utf8_len = utf8.len

local env = (type(getgenv) == "function" and getgenv()) or _G
local _cloneref = (type(cloneref) == "function" and cloneref)
    or (type(env.cloneref) == "function" and env.cloneref)
    or function(x) return x end

local function svc(name)
    local ok, s = pcall(game.GetService, game, name)
    return (ok and s and _cloneref(s)) or game:GetService(name)
end

-- Safe early "5Polosok" main-account guard (handles autoexec when LocalPlayer is initially nil!)
do
    local plrs = svc("Players")
    local earlyLP = plrs and plrs.LocalPlayer
    if earlyLP and earlyLP.Name == "5Polosok" then
        return
    end
end

local BOOT_T0 = os_clock()

--==============================================================================
-- 0. USER CONFIGURATION (OVERRIDABLE VIA getgenv().JJK_UG_CFG BEFORE LOAD)
--==============================================================================
local USER_OVR = type(env.JJK_UG_CFG) == "table" and env.JJK_UG_CFG or {}
local function cfgVal(k, def)
    if USER_OVR[k] ~= nil then return USER_OVR[k] end
    return def
end

local CFG = {
    -- Discord Webhook (override via getgenv().webhook = "..." or getgenv().JJK_UG_CFG = { WEBHOOK = "..." })
    WEBHOOK                 = cfgVal(
        "WEBHOOK",
        (type(env.webhook) == "string" and env.webhook ~= "" and env.webhook)
            or (type(env.Webhook) == "string" and env.Webhook ~= "" and env.Webhook)
            or ""
    ),
    WEBHOOK_PING_ON_TARGET  = cfgVal("WEBHOOK_PING_ON_TARGET", "@everyone"),

    -- Stop & Commit Targets (ONLY units enabled here will disarm rollback & permanently save spent coins!)
    STOP_TARGETS = {
        shinyYuta           = true,  -- Primary target: Exclusive Shiny Yuta (1/1,000 limited)
        shinyGeto           = false,
        shinyMythic         = false,
        normalYuta          = false,
        normalGeto          = false,
    },

    -- Webhook Drop Filter
    WEBHOOK_DROPS = {
        shinyYuta           = true,
        shinyGeto           = true,
        normalYuta          = true,
        normalGeto          = false,
        shinyMythic         = false,
        bonusItems          = false,
        normalMythic        = false,
        cycleSummary        = false,
    },

    -- Rolling & Boosts
    CURRENCY_MODE           = cfgVal("CURRENCY_MODE", "Coins"), -- "All" | "Coins" | "Capsules"
    AUTO_MEGA_LUCK_POTION   = cfgVal("AUTO_MEGA_LUCK_POTION", true),
    AUTO_SHINY_POTION       = cfgVal("AUTO_SHINY_POTION", true),
    AUTO_SKIP_TUTORIAL      = cfgVal("AUTO_SKIP_TUTORIAL", true),

    -- Same-Server Hop & Fast-Boot
    LOBBY_PLACE_ID          = 17046374415,
    HOP_MODE                = cfgVal("HOP_MODE", "SameServer"),
    SNAPSHOT_POLL_SEC       = 0.45,
    RESUME_DELAY_SEC        = cfgVal("RESUME_DELAY_SEC", 0.8),
    ROLLBACK_DELAY_SEC      = cfgVal("ROLLBACK_DELAY_SEC", 1.2),
    VERIFY_TIMEOUT_SEC      = 3.5,
    POISON_KEY              = "rb\255\192\128",
    ALT_POISON_KEY          = "\xF4\x90\x80\x80",
    VALID_KEYCODE           = "G",
    AUTO_RECONNECT_ON_KICK  = cfgVal("AUTO_RECONNECT_ON_KICK", true),
    RUNNER_FILES            = {
        "jjk_ugphone_shiny_yuta.lua",
        "jjk_ugphone_shiny_yuta.txt",
        "JJKUgphoneShinyYuta.lua",
        "ar_jjk_ugphone_run.luau",
    },
    GITHUB_RAW_URL          = "https://raw.githubusercontent.com/altpoloska/RobloxScripts/main/Anime%20Reborn/JJKUgphoneShinyYuta.lua",

    -- UGPhone Lobby Ultra-FPS Boost & Headless UI
    ULTRA_FPS_BOOST         = cfgVal("ULTRA_FPS_BOOST", true),
    DISABLE_3D_RENDER       = cfgVal("DISABLE_3D_RENDER", true),
    FPS_CAP                 = cfgVal("FPS_CAP", 30),
    PURGE_LOBBY_3D          = cfgVal("PURGE_LOBBY_3D", true),
    PURGE_UNUSED_GUIS       = cfgVal("PURGE_UNUSED_GUIS", true),
    PURGE_RS_MODEL_CACHES   = cfgVal("PURGE_RS_MODEL_CACHES", true),
    HEADLESS_NO_GUI         = cfgVal("HEADLESS_NO_GUI", false),
    MINI_TOUCH_BAR          = cfgVal("MINI_TOUCH_BAR", true),

    -- Optional PC Hotkeys
    KEY_PAUSE_RESUME        = Enum.KeyCode.F6,
    KEY_COMMIT_SAVE         = Enum.KeyCode.F7,
    KEY_ROLLBACK_HOP        = Enum.KeyCode.F8,
    KEY_TOGGLE_3D           = Enum.KeyCode.F9,
    KEY_UNLOAD              = Enum.KeyCode.End,
}

if type(USER_OVR.STOP_TARGETS) == "table" then
    for k, v in pairs(USER_OVR.STOP_TARGETS) do
        if type(v) == "boolean" then CFG.STOP_TARGETS[k] = v end
    end
end
if type(USER_OVR.WEBHOOK_DROPS) == "table" then
    for k, v in pairs(USER_OVR.WEBHOOK_DROPS) do
        if type(v) == "boolean" then CFG.WEBHOOK_DROPS[k] = v end
    end
end

--==============================================================================
-- 1. EXECUTOR PRIMITIVES & SAFE AUTOEXEC BOOT SEQUENCE
--==============================================================================
local _gethui         = gethui or env.gethui
local _isfile         = isfile or env.isfile
local _readfile       = readfile or env.readfile
local _writefile      = writefile or env.writefile
local _request        = request or http_request or env.request or env.http_request
    or (type(syn) == "table" and syn.request)
    or (type(fluxus) == "table" and fluxus.request)
    or (type(delta) == "table" and delta.request)
local _qot            = queue_on_teleport or queueteleport or env.queue_on_teleport or env.queueteleport
    or (type(syn) == "table" and syn.queue_on_teleport)
    or (type(fluxus) == "table" and fluxus.queue_on_teleport)
local _setid          = setthreadidentity or setidentity or env.setthreadidentity or env.setidentity
    or (type(syn) == "table" and syn.set_thread_identity)
local _setfps         = setfpscap or env.setfpscap
local _sethidden      = sethiddenproperty or env.sethiddenproperty
local _getconnections = getconnections or env.getconnections
local _debug_info     = debug and debug.info
local _destroy        = game.Destroy
local _clearChildren  = game.ClearAllChildren

local function elevate()
    if type(_setid) == "function" then
        pcall(_setid, 8)
    end
end
elevate()

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players           = svc("Players")
local ReplicatedStorage = svc("ReplicatedStorage")
local TeleportService   = svc("TeleportService")
local UserInputService  = svc("UserInputService")
local HttpService       = svc("HttpService")
local RunService        = svc("RunService")
local Workspace         = svc("Workspace")
local Lighting          = svc("Lighting")
local SoundService      = svc("SoundService")
local StarterGui        = svc("StarterGui")
local GuiService        = svc("GuiService")
local VirtualUser       = svc("VirtualUser")
local CoreGui           = svc("CoreGui")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    task_wait(0.05)
    LocalPlayer = Players.LocalPlayer
end

-- Post-wait "5Polosok" main-account guard BEFORE modifying any game attributes, 3D state, or globals!
if LocalPlayer.Name == "5Polosok" then
    return
end

-- Immediate kill-switch for Anime Reborn's 900MB+ texture preloader
pcall(ReplicatedStorage.SetAttribute, ReplicatedStorage, "AssetWarmupOff", true)

-- Instance-bound dedup guard across autoexec + queue_on_teleport
if env._JJK_UG_PLAYER_REF == LocalPlayer and env._JJK_UG_ALIVE == true then
    return
end

for _, fnName in ipairs({
    "_JJK_UG_CLEANUP",
    "_JJK_ROLLBACK_CLEANUP",
    "_JJK_OPENER_CLEANUP",
    "_AR_TRAIT_ROLLBACK_CLEANUP",
    "_AR_ULTRA_FPS_STOP",
    "_AR_FPS_BOOST_STOP",
}) do
    if type(env[fnName]) == "function" then
        pcall(env[fnName], true)
    end
end

env._JJK_UG_PLAYER_REF = LocalPlayer
env._JJK_UG_ALIVE      = true

-- Zero-poll coroutine identity-2 execution helper
local function isolatedCall(fn, a1, a2)
    local caller = coroutine.running()
    local finished = false
    local okRes, valRes = false, nil
    task_spawn(function()
        if type(_setid) == "function" then
            pcall(_setid, 2)
        end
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

--==============================================================================
-- 2. STATE, CONSTANTS & PER-ACCOUNT JSON CONFIG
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

local SAFE_USERNAME = string_gsub(tostring(LocalPlayer.Name), "[^%w_%-]", "_")
local CONFIG_FILE   = string_format("ar_jjk_ugphone_%s.json", SAFE_USERNAME)

local Config = {
    username            = LocalPlayer.Name,
    userId              = LocalPlayer.UserId,
    paused              = false,
    completed           = false,
    completedUnit       = "",
    completedAt         = "",
    pendingCommitVerify = nil,
    baselineTargetCount = nil,
    attemptCount        = 0,
    totalPulls          = 0,
    totalNotableDrops   = 0,
    recentJobs          = {},
}

local State = {
    Alive               = true,
    Paused              = false,
    Busy                = false,
    Teleporting         = false,
    Armed               = false,
    Render3DDisabled    = false,
    ServicesReady       = false,

    Events              = nil,
    Libs                = nil,
    SettingsEvent       = nil,
    AutoPlayRemote      = nil,
    SummonEvent         = nil,
    SummonFunction      = nil,
    UseItemRemote       = nil,
    UnitActions         = nil,
    UiComm              = nil,
    ProfileClass        = nil,
    ClientSettingsRef   = nil,

    CleanKeybinds       = nil,
    CleanPreset1Name    = nil,
    BrewSeq             = math_random(10000, 99999),
    ReplySeq            = 0,
    SessionCoinPulls    = 0,
    SessionCapPulls     = 0,
    SessionStartedAt    = 0,
    Status              = "Booting...",

    PrefetchedHopJobs   = nil,
    PrefetchAt          = 0,

    WebhookQueue        = {},
    WebhookWorkerActive = false,
    LastWebhookSentAt   = 0,

    WaitThread          = nil,
    Connections         = {},
    PlayerConns         = {},
    GuiInstances        = {},
}

local function setArmedFlag(flag)
    State.Armed = (flag == true)
    env._AR_ROLLBACK_LOCK_ACTIVE = State.Armed or nil
end

local function trackConn(c)
    if c then table_insert(State.Connections, c) end
    return c
end

local function wakeSummonWaiter()
    local th = State.WaitThread
    if th then
        State.WaitThread = nil
        if coroutine.status(th) == "suspended" then
            task_spawn(th)
        end
    end
end

local function waitSummonTick(maxSec)
    local cur = coroutine.running()
    State.WaitThread = cur
    task_delay(maxSec or 0.04, function()
        if State.WaitThread == cur then
            State.WaitThread = nil
            if coroutine.status(cur) == "suspended" then
                task_spawn(cur)
            end
        end
    end)
    coroutine.yield()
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

local function fmtNum(n)
    n = math_floor(tonumber(n) or 0)
    if n >= 1000000 then
        return string_format("%.2fM", n / 1000000)
    elseif n >= 10000 then
        return string_format("%.1fK", n / 1000)
    end
    local s = tostring(n)
    while true do
        local k
        s, k = string_gsub(s, "^(-?%d+)(%d%d%d)", "%1,%2")
        if k == 0 then break end
    end
    return s
end

local function deepClone(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, val in pairs(v) do
        out[deepClone(k)] = deepClone(val)
    end
    return out
end

local function saveConfig()
    elevate()
    if type(_writefile) ~= "function" then return false end
    local ok, raw = pcall(HttpService.JSONEncode, HttpService, Config)
    if not ok or type(raw) ~= "string" then return false end
    return pcall(_writefile, CONFIG_FILE, raw)
end

local function loadConfig()
    elevate()
    if type(_isfile) ~= "function" or type(_readfile) ~= "function" then return false end
    local okE, exists = pcall(_isfile, CONFIG_FILE)
    if not (okE and exists) then
        saveConfig()
        return false
    end
    local okR, raw = pcall(_readfile, CONFIG_FILE)
    if not (okR and type(raw) == "string" and raw ~= "") then return false end
    local okJ, dec = pcall(HttpService.JSONDecode, HttpService, raw)
    if not (okJ and type(dec) == "table") then return false end

    if type(dec.paused) == "boolean" then Config.paused = dec.paused end
    if type(dec.completed) == "boolean" then Config.completed = dec.completed end
    if type(dec.completedUnit) == "string" then Config.completedUnit = dec.completedUnit end
    if type(dec.completedAt) == "string" then Config.completedAt = dec.completedAt end
    if type(dec.pendingCommitVerify) == "table" then Config.pendingCommitVerify = dec.pendingCommitVerify end
    if type(dec.baselineTargetCount) == "number" then Config.baselineTargetCount = dec.baselineTargetCount end
    if type(dec.attemptCount) == "number" then Config.attemptCount = math_max(0, math_floor(dec.attemptCount)) end
    if type(dec.totalPulls) == "number" then Config.totalPulls = math_max(0, math_floor(dec.totalPulls)) end
    if type(dec.totalNotableDrops) == "number" then Config.totalNotableDrops = math_max(0, math_floor(dec.totalNotableDrops)) end
    if type(dec.recentJobs) == "table" then Config.recentJobs = dec.recentJobs end
    State.Paused = Config.paused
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
    while #filtered > 10 do table_remove(filtered) end
    Config.recentJobs = filtered
    saveConfig()
end

-- Anti-AFK
trackConn(LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2_zero)
    end)
    pcall(function()
        local vim = svc("VirtualInputManager")
        if vim then
            vim:SendKeyEvent(true, Enum.KeyCode.RightControl, false, game)
            task_wait(0.05)
            vim:SendKeyEvent(false, Enum.KeyCode.RightControl, false, game)
        end
    end)
end))

--==============================================================================
-- 3. MINIMAL 5-INSTANCE TOUCH BAR FOR UGPHONE (DIFF-CACHED OR HEADLESS)
--==============================================================================
local pillLabel, btnPause, btn3D = nil, nil, nil
local COL_TXT_DONE  = Color3_fromRGB(74, 222, 128)
local COL_TXT_ARMED = Color3_fromRGB(251, 191, 36)
local COL_TXT_DEF   = Color3_fromRGB(226, 232, 240)
local COL_BTN_RES   = Color3_fromRGB(21, 128, 61)
local COL_BTN_PAUSE = Color3_fromRGB(153, 27, 27)

local function updateMiniBar()
    if not pillLabel then return end
    local coins, caps, yPity = 0, 0, 0
    local pc = State.ProfileClass
    local d = pc and pc.Profile and pc.Profile.Data
    if type(d) == "table" then
        coins = tonumber(d.Currencies and d.Currencies["Cursed Coin"]) or 0
        if d.Inventory and type(d.Inventory.Items) == "table" then
            for _, it in pairs(d.Inventory.Items) do
                if type(it) == "table" and it.Name == "JJK Capsule" then
                    caps = caps + (tonumber(it.Count) or 0)
                end
            end
        end
        if type(d.SummoningData) == "table" then
            yPity = tonumber(d.SummoningData.JJKYutaPity) or 0
        end
    end
    local lockTxt = State.Armed and "LOCKED" or "CLEAN"
    local sesPulls = State.SessionCoinPulls + State.SessionCapPulls
    setProp(pillLabel, "Text", string_format(
        "@%s | #%d [%s] | Pulls: %s (Tot %s) | Coins: %s | Caps: %s | Pity: %s/50K | %s",
        LocalPlayer.Name, Config.attemptCount, lockTxt,
        fmtNum(sesPulls), fmtNum(Config.totalPulls),
        fmtNum(coins), fmtNum(caps), fmtNum(yPity), State.Status
    ))
    setProp(pillLabel, "TextColor3", Config.completed and COL_TXT_DONE
        or (State.Armed and COL_TXT_ARMED or COL_TXT_DEF))
    if btnPause then
        setProp(btnPause, "Text", State.Paused and "RESUME" or "PAUSE")
        setProp(btnPause, "BackgroundColor3", State.Paused and COL_BTN_RES or COL_BTN_PAUSE)
    end
    if btn3D then
        setProp(btn3D, "Text", State.Render3DDisabled and "3D:OFF" or "3D:ON")
    end
end

local function setStatus(msg)
    State.Status = tostring(msg or "")
    pcall(updateMiniBar)
end

if (not CFG.HEADLESS_NO_GUI) and CFG.MINI_TOUCH_BAR then
    local function getSafeGuiParent()
        elevate()
        if type(_gethui) == "function" then
            local ok, h = pcall(_gethui)
            if ok and typeof(h) == "Instance" then return h end
        end
        local ok, cg = pcall(function() return CoreGui.Name and CoreGui end)
        if ok and cg then return cg end
        return LocalPlayer:WaitForChild("PlayerGui")
    end

    local parent = getSafeGuiParent()
    local old = parent:FindFirstChild("AR_JJK_UGPhoneBar")
    if old then pcall(_destroy, old) end

    local sg = Instance_new("ScreenGui")
    sg.Name = "AR_JJK_UGPhoneBar"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 99999
    sg:SetAttribute("_AR_PROTECTED_GUI", true)
    sg.Parent = parent
    table_insert(State.GuiInstances, sg)

    local bar = Instance_new("Frame")
    bar.Size = UDim2_new(1, -16, 0, 26)
    bar.Position = UDim2_fromOffset(8, 6)
    bar.BackgroundColor3 = Color3_fromRGB(13, 16, 24)
    bar.BackgroundTransparency = 0.08
    bar.BorderSizePixel = 0
    bar.Parent = sg

    pillLabel = Instance_new("TextLabel")
    pillLabel.Size = UDim2_new(1, -138, 1, 0)
    pillLabel.Position = UDim2_fromOffset(8, 0)
    pillLabel.BackgroundTransparency = 1
    pillLabel.Font = Enum.Font.Code
    pillLabel.TextSize = 11
    pillLabel.TextXAlignment = Enum.TextXAlignment.Left
    pillLabel.TextTruncate = Enum.TextTruncate.AtEnd
    pillLabel.TextColor3 = COL_TXT_DEF
    pillLabel.Text = "Booting UGPhone Shiny Yuta Hunter..."
    pillLabel.Parent = bar

    btnPause = Instance_new("TextButton")
    btnPause.Size = UDim2_fromOffset(62, 20)
    btnPause.Position = UDim2_new(1, -128, 0, 3)
    btnPause.BackgroundColor3 = COL_BTN_PAUSE
    btnPause.BorderSizePixel = 0
    btnPause.Font = Enum.Font.GothamBold
    btnPause.TextSize = 10
    btnPause.TextColor3 = Color3_fromRGB(255, 255, 255)
    btnPause.Text = "PAUSE"
    btnPause.Parent = bar

    btn3D = Instance_new("TextButton")
    btn3D.Size = UDim2_fromOffset(58, 20)
    btn3D.Position = UDim2_new(1, -62, 0, 3)
    btn3D.BackgroundColor3 = Color3_fromRGB(30, 41, 59)
    btn3D.BorderSizePixel = 0
    btn3D.Font = Enum.Font.GothamBold
    btn3D.TextSize = 10
    btn3D.TextColor3 = Color3_fromRGB(203, 213, 225)
    btn3D.Text = "3D:OFF"
    btn3D.Parent = bar
end

--==============================================================================
-- 4. MCP-VERIFIED LOBBY REROLL ULTRA-FPS & RAM PURGE (-161k INSTANCES, 0 ERRORS)
--==============================================================================
-- Plain-string literals (3.5x faster than regex; includes ItemsUI.Grid re-entrancy killer!)
local KILL_CONN_LITERALS = {
    "Blessings.", "WindShake", "Storm Dependencies", "JJKBannerHologram",
    "PlayerCosmetics", "GojoVoid", "SukunaDomain", "SewerArea", "EventArea",
    "SecretNPCs", "AdventureNPCs", "AdventurePortal", "LobbyInteract",
    "FollowUnitHover", "LobbyEmitterCulling", "MotionBlur", "AstaWingSway",
    "FoliageCameraFade", "TitlesService", "YutaPosePlayer", "ShinyTag",
    "RankFlair", "HeaderStars", "PodBoardStyle", "EBubble", "PinBoard",
    "ScrollRow", "ShopUI.Cards", "WikiUI.Tiles", "LazyViewports",
    "BeastCard", "AdminAbuseBanner", "camera_shake", "ZoneController",
    "SpinScript", "ARlogo_Plane", "roundabout_Cylinder", "SewerManholePrompts",
    "GuidebookTutorial", "ProfileBanners", "WindowDress", "JJKMode",
    "SummonResults", "RatesPanel", "BannerSettings", "ItemsUI.Grid",
}

local SAFE_DROP_LOBBYGUI_PANELS = {
    "Wiki", "ShopWindow", "Shop_Old", "MerchantWindow", "UnitInventory",
    "Profile", "PlayWindow", "Crafting", "BeastFusion", "ItemInventory",
    "CursesVsSorcerers", "StatPotReroll", "TeamEvent", "DailyRewards",
    "Crates", "Evolve", "LeaderboardInfo", "BeastTraitReroll",
    "MapSelectionR", "TraitReroll", "InfinityCastle", "MapSelection",
    "StatTransfer", "Battlepass", "UnitIndex", "Quests", "SpecialQuests",
    "ShinyTransfer", "EventSurfaceBanner", "ItemInventory_Old",
    "CollisionEvent", "SummonIndex", "Merchant_Old", "HellTower",
    "Mounts", "Tournaments", "BattlepassTiers", "MatchStats", "Codes",
}

local DESTROY_CHAR_CLASSES = {
    Accessory = true, Shirt = true, Pants = true, ShirtGraphic = true,
    ParticleEmitter = true, Beam = true, Trail = true,
    PointLight = true, SpotLight = true, SurfaceLight = true,
    Highlight = true, BillboardGui = true, SurfaceAppearance = true,
}

local function isProtectedGui(g)
    if not g then return false end
    if g:GetAttribute("_AR_PROTECTED_GUI") == true then return true end
    local n = g.Name
    return n == "AR_JJK_UGPhoneBar"
        or string_find(n, "AR_", 1, true) == 1
        or string_find(n, "JJK_", 1, true) == 1
end

local function set3DRenderDisabled(disable3D)
    State.Render3DDisabled = (disable3D == true)
    pcall(RunService.Set3dRenderingEnabled, RunService, not State.Render3DDisabled)
    pcall(updateMiniBar)
end

local function pruneRunServiceConnections()
    if type(_getconnections) ~= "function" or type(_debug_info) ~= "function" then return end
    local nLits = #KILL_CONN_LITERALS
    for _, sig in ipairs({ RunService.RenderStepped, RunService.Heartbeat }) do
        local ok, list = pcall(_getconnections, sig)
        if ok and type(list) == "table" then
            for i = 1, #list do
                local c = list[i]
                local fn = c.Function
                if type(fn) == "function" then
                    local okI, src = pcall(_debug_info, fn, "s")
                    if okI and type(src) == "string" then
                        for j = 1, nLits do
                            if string_find(src, KILL_CONN_LITERALS[j], 1, true) then
                                if type(c.Disable) == "function" then pcall(c.Disable, c) end
                                if type(c.Disconnect) == "function" then pcall(c.Disconnect, c) end
                                break
                            end
                        end
                    end
                end
            end
        end
    end
end

local function stripOwnCharacter(char)
    if not (char and char.Parent) then return end
    local hrp = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 5)
    if hrp and hrp:IsA("BasePart") then
        hrp.Anchored = true
        hrp.AssemblyLinearVelocity = Vector3_zero
        hrp.AssemblyAngularVelocity = Vector3_zero
        if not Workspace:FindFirstChild("_UGPhoneSafetyPad") then
            local pad = Instance_new("Part")
            pad.Name = "_UGPhoneSafetyPad"
            pad.Anchored = true
            pad.Size = Vector3_new(48, 2, 48)
            pad.CFrame = CFrame_new(hrp.Position - Vector3_new(0, 4, 0))
            pad.Transparency = 1
            pad.CastShadow = false
            pad.Parent = Workspace
        end
    end
    local desc = char:GetDescendants()
    for i = 1, #desc do
        local d = desc[i]
        local cls = d.ClassName
        if cls == "Animator" then
            local ok, tracks = pcall(d.GetPlayingAnimationTracks, d)
            if ok and type(tracks) == "table" then
                for j = 1, #tracks do pcall(tracks[j].Stop, tracks[j], 0) end
            end
            pcall(_destroy, d)
        elseif DESTROY_CHAR_CLASSES[cls] or d:IsA("Clothing") then
            pcall(_destroy, d)
        elseif cls == "LocalScript" or cls == "Script" then
            d.Disabled = true
        elseif d:IsA("BasePart") then
            d.Transparency = 1
            d.CastShadow = false
            d.CanCollide = false
        end
    end
end

local function wipeOtherCharacter(ch)
    if not (ch and ch.Parent) then return end
    local children = ch:GetChildren()
    for i = 1, #children do
        local child = children[i]
        if child.Name == "HumanoidRootPart" and child:IsA("BasePart") then
            child.Transparency = 1
            child.CanCollide = false
            child.CanTouch = false
            child.CanQuery = false
            child.CastShadow = false
            local subs = child:GetChildren()
            for j = 1, #subs do pcall(_destroy, subs[j]) end
        else
            pcall(_destroy, child)
        end
    end
end

local function hookOtherPlayer(pl)
    if pl == LocalPlayer then return end
    if pl.Character then task_defer(wipeOtherCharacter, pl.Character) end
    if State.PlayerConns[pl] then
        pcall(State.PlayerConns[pl].Disconnect, State.PlayerConns[pl])
    end
    State.PlayerConns[pl] = pl.CharacterAdded:Connect(function(ch)
        task_delay(0.15, function()
            if State.Alive then wipeOtherCharacter(ch) end
        end)
    end)
end

local function applyLobbyUltraFpsBoost()
    if not CFG.ULTRA_FPS_BOOST then return end

    if type(_setfps) == "function" and tonumber(CFG.FPS_CAP) and CFG.FPS_CAP > 0 then
        pcall(_setfps, CFG.FPS_CAP)
    end
    pcall(function()
        local rs = settings().Rendering
        rs.QualityLevel = Enum.QualityLevel.Level01
        rs.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01
        rs.EagerBulkExecution = false
    end)

    pcall(ReplicatedStorage.SetAttribute, ReplicatedStorage, "AssetWarmupOff", true)
    pcall(LocalPlayer.SetAttribute, LocalPlayer, "EmitterCulling", false)
    pcall(LocalPlayer.SetAttribute, LocalPlayer, "ShowMobOverheads", false)

    task_spawn(function()
        if type(_setid) == "function" then pcall(_setid, 2) end
        local noop = function() end
        pcall(function()
            local wind = ReplicatedStorage:FindFirstChild("Wind")
            local ws = wind and wind:FindFirstChild("WindShake")
            if ws then
                local m = require(ws)
                if type(m) == "table" and type(m.Cleanup) == "function" then m:Cleanup() end
            end
        end)
        pcall(function()
            local libs = ReplicatedStorage:FindFirstChild("Libs")
            local lv = libs and libs:FindFirstChild("LazyViewports")
            if lv then
                local m = require(lv)
                if type(m) == "table" then m.queue = noop end
            end
            local uim = libs and libs:FindFirstChild("UIMotion")
            if uim then
                local m = require(uim)
                if type(m) == "table" then
                    m.RegisterEnemyViewportFrame = noop
                    m.RegisterUnitViewportFrame  = noop
                    m.RegisterItemViewportFrame  = noop
                    m.RegisterRewardFrame        = noop
                end
            end
        end)
        pcall(function()
            local reg = ReplicatedStorage:FindFirstChild("Registry")
            local tbm = reg and reg:FindFirstChild("TraitBaseMethods")
            if tbm then
                local m = require(tbm)
                if type(m) == "table" then
                    m.ApplyEffectToModel = function() return false end
                    m.Apply = noop
                end
            end
            local blessings = reg and reg:FindFirstChild("Blessings")
            if blessings then
                local list = blessings:GetChildren()
                for i = 1, #list do
                    local bMod = list[i]
                    if bMod.ClassName == "ModuleScript" then
                        local okB, bm = pcall(require, bMod)
                        if okB and type(bm) == "table" then
                            bm.Equip   = noop
                            bm.Unequip = noop
                        end
                    end
                end
            end
        end)
        pcall(function()
            local cut = ReplicatedStorage:FindFirstChild("Cutscene")
            local sumCut = cut and cut:FindFirstChild("Summoning")
            if sumCut and sumCut.ClassName == "ModuleScript" then
                local m = require(sumCut)
                if type(m) == "table" then
                    m.PlayUnitCinematics = noop
                    m.start = function()
                        pcall(LocalPlayer.SetAttribute, LocalPlayer, "Summoning", false)
                    end
                end
            end
        end)
    end)

    local ps = LocalPlayer:FindFirstChild("PlayerScripts")
    if ps then
        for _, sName in ipairs({
            "BGM", "UIButtonSounds", "JJKBannerHologram", "PlayerCosmetics",
            "AstaWingSway", "FoliageCameraFade", "LobbyEmitterCulling",
            "FollowUnitHover", "HeaderStars", "LeaderboardScroll", "PinBoardClient",
            "MahitoSwayClient", "SewerManholePrompts", "BeastRollsPrompt",
            "BeastFusionPrompt", "PosePlayerKeeper", "BeastUIWarmup",
            "PrismaticBoard", "PrismaticAnnounce", "RebornXCinematicClient",
            "GojoQuestTrackerClient", "SukunaQuestTrackerClient",
        }) do
            local sc = ps:FindFirstChild(sName)
            if sc and sc.ClassName == "LocalScript" then sc.Disabled = true end
        end
        local glob = ps:FindFirstChild("Globals")
        local mb = glob and glob:FindFirstChild("MotionBlur")
        if mb and mb.ClassName == "LocalScript" then mb.Disabled = true end
    end

    pruneRunServiceConnections()
    task_delay(4.0, function()
        if State.Alive then pruneRunServiceConnections() end
    end)

    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.ShadowSoftness = 0
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
        Lighting.FogStart = 9e9
        Lighting.FogEnd = 9e9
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
    end)

    local cam = Workspace.CurrentCamera
    if cam then
        local function stripCamObj(ch)
            if not (State.Alive and ch and ch.Parent) then return end
            if ch:IsA("PostEffect") then
                ch.Enabled = false
            else
                pcall(_destroy, ch)
            end
        end
        local children = cam:GetChildren()
        for i = 1, #children do stripCamObj(children[i]) end
        trackConn(cam.ChildAdded:Connect(function(ch)
            task_defer(stripCamObj, ch)
        end))
    end

    local ssDesc = SoundService:GetDescendants()
    for i = 1, #ssDesc do
        local s = ssDesc[i]
        if s.ClassName == "Sound" then
            s.Volume = 0
            s.Playing = false
        end
    end
    trackConn(SoundService.DescendantAdded:Connect(function(s)
        if State.Alive and s.ClassName == "Sound" then
            s.Volume = 0
            s.Playing = false
        end
    end))

    if LocalPlayer.Character then
        task_defer(stripOwnCharacter, LocalPlayer.Character)
    end
    trackConn(LocalPlayer.CharacterAdded:Connect(function(ch)
        task_delay(0.15, function()
            if State.Alive then stripOwnCharacter(ch) end
        end)
    end))

    local curPlayers = Players:GetPlayers()
    for i = 1, #curPlayers do hookOtherPlayer(curPlayers[i]) end
    trackConn(Players.PlayerAdded:Connect(hookOtherPlayer))
    trackConn(Players.PlayerRemoving:Connect(function(pl)
        local c = State.PlayerConns[pl]
        if c then
            pcall(c.Disconnect, c)
            State.PlayerConns[pl] = nil
        end
    end))

    if CFG.PURGE_LOBBY_3D and game.PlaceId == CFG.LOBBY_PLACE_ID then
        for _, wName in ipairs({
            "Map", "Storm", "Debris", "IC_WeatherFX", "SecretTrailNPCs",
            "Beerus", "Whis", "StatPotentialStuff", "ShinyModel", "Model",
        }) do
            local obj = Workspace:FindFirstChild(wName)
            if obj then pcall(_destroy, obj) end
        end

        for _, liveFolderName in ipairs({ "UnitFollows", "Effects" }) do
            local function hookClear(folder)
                pcall(_clearChildren, folder)
                trackConn(folder.ChildAdded:Connect(function(ch)
                    task_defer(function()
                        if State.Alive and ch and ch.Parent then
                            pcall(_clearChildren, ch)
                            pcall(_destroy, ch)
                        end
                    end)
                end))
            end
            local f = Workspace:FindFirstChild(liveFolderName)
            if f then
                hookClear(f)
            else
                task_spawn(function()
                    local w = Workspace:WaitForChild(liveFolderName, 15)
                    if State.Alive and w then hookClear(w) end
                end)
            end
        end

        local ter = Workspace:FindFirstChildOfClass("Terrain")
        if ter then
            pcall(ter.Clear, ter)
            local cl = ter:FindFirstChildOfClass("Clouds")
            if cl then pcall(_destroy, cl) end
            pcall(function()
                ter.Decoration = false
                ter.WaterWaveSize = 0
                ter.WaterWaveSpeed = 0
                ter.WaterReflectance = 0
            end)
        end
    end

    if CFG.PURGE_RS_MODEL_CACHES and game.PlaceId == CFG.LOBBY_PLACE_ID then
        for _, rsName in ipairs({
            "BossModels", "BattlepassStages", "EventAreaHidden", "RebornXCinematic",
            "AllyModels", "EnemyModels", "GetoModels", "GetoTransfer", "Footsteps",
        }) do
            local f = ReplicatedStorage:FindFirstChild(rsName)
            if f then pcall(_clearChildren, f) end
        end
    end

    -- Disable GUIs BEFORE destroying panels to prevent ItemsUI.Grid 80-deep layout re-entrancy!
    if CFG.PURGE_UNUSED_GUIS and game.PlaceId == CFG.LOBBY_PLACE_ID then
        task_spawn(function()
            task_wait(2.5)
            if not State.Alive then return end
            pruneRunServiceConnections()

            local pg = LocalPlayer:FindFirstChild("PlayerGui")
            if pg then
                local function lockGuiOff(g)
                    if not (g and g:IsA("LayerCollector") and not isProtectedGui(g)) then return end
                    g.Enabled = false
                    trackConn(g:GetPropertyChangedSignal("Enabled"):Connect(function()
                        if State.Alive and not State.Paused and g.Enabled then
                            g.Enabled = false
                        end
                    end))
                end

                local pgChildren = pg:GetChildren()
                for i = 1, #pgChildren do lockGuiOff(pgChildren[i]) end
                trackConn(pg.ChildAdded:Connect(function(g)
                    task_defer(function()
                        if State.Alive then lockGuiOff(g) end
                    end)
                end))

                for _, dropName in ipairs({ "MatchStatsFolder", "JJKBannerCard", "ShopConcept" }) do
                    local x = pg:FindFirstChild(dropName)
                    if x then pcall(_destroy, x) end
                end

                local lg = pg:FindFirstChild("LobbyGUI")
                if lg then
                    for i = 1, #SAFE_DROP_LOBBYGUI_PANELS do
                        local panel = lg:FindFirstChild(SAFE_DROP_LOBBYGUI_PANELS[i])
                        if panel then pcall(_destroy, panel) end
                    end
                end

                local desc = pg:GetDescendants()
                for i = 1, #desc do
                    local d = desc[i]
                    if d.ClassName == "ViewportFrame" then
                        local subs = d:GetChildren()
                        for j = 1, #subs do
                            local sub = subs[j]
                            if sub.ClassName == "WorldModel" or sub:IsA("Model") then
                                pcall(_destroy, sub)
                            end
                        end
                    end
                end
            end

            local stgLg = StarterGui:FindFirstChild("LobbyGUI")
            if stgLg then
                local list = stgLg:GetChildren()
                for i = 1, #list do
                    local ch = list[i]
                    if ch.Name ~= "Summon" then pcall(_destroy, ch) end
                end
            end
            local stgList = StarterGui:GetChildren()
            for i = 1, #stgList do
                local ch = stgList[i]
                if ch.Name ~= "LobbyGUI" and ch.Name ~= "LocalGUIServices" then
                    pcall(_destroy, ch)
                end
            end

            pruneRunServiceConnections()
            pcall(collectgarbage, "collect")
        end)
    end

    if CFG.DISABLE_3D_RENDER then
        set3DRenderDisabled(true)
    end
end

--==============================================================================
-- 5. DISCORD WEBHOOK ENGINE (MULTI-ALT RATE-LIMIT COALESCER + 429 RETRY)
--==============================================================================
local function postDiscordPayload(payloadTbl, maxRetries)
    local url = tostring(CFG.WEBHOOK or "")
    if string_find(url, "https://", 1, true) ~= 1 or type(_request) ~= "function" then
        return false
    end
    local okEnc, bodyStr = pcall(HttpService.JSONEncode, HttpService, payloadTbl)
    if not okEnc or type(bodyStr) ~= "string" then
        return false
    end

    local tries = math_max(1, tonumber(maxRetries) or 3)
    for attempt = 1, tries do
        elevate()
        local okReq, resp = pcall(_request, {
            Url     = url,
            Method  = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body    = bodyStr,
        })
        local code = okReq and type(resp) == "table" and tonumber(resp.StatusCode) or 0
        if code >= 200 and code < 300 then
            State.LastWebhookSentAt = os_clock()
            return true
        elseif code == 429 then
            local retryAfter = 3.0
            if type(resp.Body) == "string" and resp.Body ~= "" then
                local okJ, dec = pcall(HttpService.JSONDecode, HttpService, resp.Body)
                if okJ and type(dec) == "table" and tonumber(dec.retry_after) then
                    retryAfter = math_clamp(tonumber(dec.retry_after) + 0.35, 1.0, 20.0)
                end
            end
            task_wait(retryAfter)
        else
            if attempt < tries then
                task_wait(1.5 * attempt)
            end
        end
    end
    return false
end

local function sendPriorityWebhook(title, description, colorHex, fields, pingContent)
    local embed = {
        title       = title,
        description = description,
        color       = colorHex or 16736165,
        fields      = fields,
        footer      = {
            text = string_format("Anime Reborn UGPhone Hunter • %s (%d) • Job %s",
                LocalPlayer.Name, LocalPlayer.UserId, string_sub(tostring(game.JobId), 1, 8)),
        },
        timestamp   = os_date("!%Y-%m-%dT%H:%M:%SZ"),
    }
    local payload = {
        username = "AR Shiny Yuta Hunter",
        content  = (type(pingContent) == "string" and pingContent ~= "") and pingContent or nil,
        embeds   = { embed },
    }
    return postDiscordPayload(payload, 5)
end

local function flushWebhookQueue()
    if State.WebhookWorkerActive then return end
    State.WebhookWorkerActive = true
    task_spawn(function()
        while State.Alive and #State.WebhookQueue > 0 do
            task_wait(2.0)
            local sinceLast = os_clock() - State.LastWebhookSentAt
            if sinceLast < 2.5 then
                task_wait(2.5 - sinceLast)
            end
            if #State.WebhookQueue == 0 then break end

            local lines = {}
            local highestColor = 10181046
            local takeCount = math_min(#State.WebhookQueue, 15)
            for _ = 1, takeCount do
                local item = table_remove(State.WebhookQueue, 1)
                table_insert(lines, item.line)
                if (item.priority or 0) >= 3 then
                    highestColor = 16736165
                elseif (item.priority or 0) == 2 and highestColor ~= 16736165 then
                    highestColor = 16007990
                end
            end

            local pc = State.ProfileClass
            local d = pc and pc.Profile and pc.Profile.Data
            local coins = tonumber(d and d.Currencies and d.Currencies["Cursed Coin"]) or 0
            local yPity = tonumber(d and d.SummoningData and d.SummoningData.JJKYutaPity) or 0
            local gPity = tonumber(d and d.SummoningData and d.SummoningData.JJKGetoPity) or 0

            local embed = {
                title       = string_format("🎲 Дроп при рероллах • @%s (Попытка #%d)", LocalPlayer.Name, Config.attemptCount),
                description = table_concat(lines, "\n"),
                color       = highestColor,
                fields      = {
                    {
                        name   = "Прогресс аккаунта",
                        value  = string_format("Круток (сессия / всего): **%s** / **%s**\nОстаток монет: **%s**",
                            fmtNum(State.SessionCoinPulls + State.SessionCapPulls), fmtNum(Config.totalPulls), fmtNum(coins)),
                        inline = true,
                    },
                    {
                        name   = "Pity & Статус",
                        value  = string_format("Yuta: **%s/50K** | Geto: **%s/20K**\nLock: **%s** (крутим до Shiny Yuta)",
                            fmtNum(yPity), fmtNum(gPity), State.Armed and "ARMED" or "CLEAN"),
                        inline = true,
                    },
                },
                footer      = {
                    text = string_format("UGPhone Hunter • UserId %d • Job %s", LocalPlayer.UserId, string_sub(tostring(game.JobId), 1, 8)),
                },
                timestamp   = os_date("!%Y-%m-%dT%H:%M:%SZ"),
            }

            postDiscordPayload({
                username = "AR Shiny Yuta Hunter",
                embeds   = { embed },
            }, 3)
        end
        State.WebhookWorkerActive = false
    end)
end

local function queueNotableDropWebhook(lineText, priorityRank)
    Config.totalNotableDrops = Config.totalNotableDrops + 1
    table_insert(State.WebhookQueue, {
        line     = lineText,
        priority = priorityRank or 1,
    })
    flushWebhookQueue()
end

--==============================================================================
-- 6. UTF-8 SAVE-LOCK & SAME-SERVER HOP ENGINE (O(1) HOT-PATH VERIFICATION)
--==============================================================================
local function getProfileData()
    local pc = State.ProfileClass
    return pc and pc.Profile and pc.Profile.Data or nil
end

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
    local kb = type(st) == "table" and st.Keybinds or nil
    if type(kb) == "table" then
        if kb[CFG.POISON_KEY] ~= nil or kb[CFG.ALT_POISON_KEY] ~= nil then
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
                local badK = (type(k) == "string" and utf8_len(k) == nil)
                if badK then
                    table_insert(hits, path .. "[<BAD_UTF8_KEY>]")
                end
                walk(v, path .. "/" .. (badK and "<BAD_KEY>" or tostring(k)))
            end
        end
    end
    if type(rootTbl) == "table" then
        walk(rootTbl, "Data")
    end
    return hits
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

    if State.CleanPreset1Name == nil then
        local ap = data.Settings.AutoPlay
        local p1 = ap and type(ap.presets) == "table" and ap.presets[1]
        if type(p1) == "table" and type(p1.name) == "string" then
            local clean = string_gsub(p1.name, "[\128-\255]+", "")
            State.CleanPreset1Name = (clean ~= "" and clean) or "Preset 1"
        end
    end
end

local ZERO_VFX_SUMMON_OVERRIDES = {
    LowGFX                     = true,
    ReduceMapShadows           = true,
    ReduceMapLights            = true,
    ReduceMapEffects           = true,
    ShowDepthOfField           = false,
    CameraShake                = false,
    ReducedBloomntensity       = true,
    PerformantWindows          = true,
    DisableAnimatedGradients   = true,
    DisableInventoryAnimations = true,
    UnitVFX                    = false,
    ShowOthersVFX              = false,
    ShowEnemyDeathVFX          = false,
    StatusEffectVFX            = false,
    DamageIndicator            = false,
    ShowMobOverheads           = false,
    ShowUnitOverheads          = false,
    ShowUnitAuras              = false,
    ShowBuffIndicators         = false,
    ShowOtherPlayers           = false,
    ShowOthersUnits            = false,
    ShowOthersCosmetics        = false,
    DisableOwnSummonEffects    = true,
    DisableOtherSummonEffects  = true,
    SummonMax                  = true,
    InstantSummon              = true,
    SummonAnimation            = false,
}

local function buildSettingsPayload(poisoned, extraOverrides)
    snapshotCleanSettings()
    local data = getProfileData()
    local cs = State.ClientSettingsRef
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
    for k, v in pairs(ZERO_VFX_SUMMON_OVERRIDES) do
        base[k] = v
        if cs then cs[k] = v end
    end
    if type(extraOverrides) == "table" then
        for k, v in pairs(extraOverrides) do
            base[k] = v
            if cs then cs[k] = v end
        end
    end

    local kb = deepClone(State.CleanKeybinds or {})
    for k in pairs(kb) do
        if type(k) == "string" and utf8_len(k) == nil then
            kb[k] = nil
        end
    end
    if poisoned then
        kb[CFG.POISON_KEY] = CFG.VALID_KEYCODE
    end
    base.Keybinds = kb
    if cs then
        cs.Keybinds = deepClone(kb)
    end
    return base
end

local function waitForPoisonState(expectPoisoned, timeoutSec)
    local deadline = os_clock() + (timeoutSec or CFG.VERIFY_TIMEOUT_SEC)
    while os_clock() < deadline do
        local d = getProfileData()
        if expectPoisoned then
            if hasProfilePoisonFast(d) then
                setArmedFlag(true)
                return true
            end
        else
            if not hasProfilePoisonFast(d) and not hasAnyInvalidUtf8(d) then
                setArmedFlag(false)
                return true
            end
        end
        task_wait(0.04)
    end
    local hits = scanProfilePoison(getProfileData())
    setArmedFlag(#hits > 0)
    local ok = expectPoisoned and State.Armed or (not State.Armed)
    return ok, hits
end

local function armRollback(extraOverrides)
    if not State.SettingsEvent then return false end
    if hasProfilePoisonFast(getProfileData()) and extraOverrides == nil then
        setArmedFlag(true)
        pcall(updateMiniBar)
        return true
    end
    setStatus("Arming UTF-8 save-lock...")
    for attempt = 1, 3 do
        local payload = buildSettingsPayload(true, extraOverrides)
        pcall(State.SettingsEvent.FireServer, State.SettingsEvent, payload)
        local ok = waitForPoisonState(true, 2.4)
        if ok then
            setArmedFlag(true)
            pcall(updateMiniBar)
            return true
        end
        if attempt < 3 then task_wait(0.5) end
    end
    setArmedFlag(hasProfilePoisonFast(getProfileData()))
    pcall(updateMiniBar)
    return State.Armed
end

local function scrubLegacyAutoPlayPoison()
    local data = getProfileData()
    local ap = data and data.Settings and data.Settings.AutoPlay
    if #scanProfilePoison(ap) == 0 then return true end
    local apRem = State.AutoPlayRemote
    if not (apRem and apRem.ClassName == "RemoteFunction") then return false end
    local okG, cur = pcall(apRem.InvokeServer, apRem, "get")
    if okG and type(cur) == "table" and cur.ok and type(cur.account) == "table"
        and type(cur.account.presets) == "table" and type(cur.account.presets[1]) == "table" then
        cur.account.presets[1].name = State.CleanPreset1Name or "Preset 1"
        pcall(apRem.InvokeServer, apRem, "save", {
            version = 2,
            account = cur.account,
            map     = cur.data,
        })
    end
    return true
end

local function disarmRollback()
    if not State.SettingsEvent then return false end
    setStatus("Disarming UTF-8 lock (restoring DataStore saves)...")
    for attempt = 1, 5 do
        local payload = buildSettingsPayload(false, { AutoLockMythicals = true })
        pcall(State.SettingsEvent.FireServer, State.SettingsEvent, payload)
        scrubLegacyAutoPlayPoison()
        local ok = waitForPoisonState(false, 2.5)
        if ok then
            setArmedFlag(false)
            pcall(updateMiniBar)
            return true
        end
        if attempt < 5 then task_wait(0.6) end
    end
    setArmedFlag(#scanProfilePoison(getProfileData()) > 0)
    pcall(updateMiniBar)
    return not State.Armed
end

local function queueSelfOnTeleport()
    elevate()
    if type(_qot) ~= "function" then return end
    local foundFile = nil
    if type(_isfile) == "function" then
        for i = 1, #CFG.RUNNER_FILES do
            local fname = CFG.RUNNER_FILES[i]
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
        local rawUrl = (type(env.JJK_SCRIPT_URL) == "string" and string_find(env.JJK_SCRIPT_URL, "http", 1, true) == 1)
            and env.JJK_SCRIPT_URL
            or CFG.GITHUB_RAW_URL
        local whPrefix = (type(CFG.WEBHOOK) == "string" and CFG.WEBHOOK ~= "")
            and string_format("((getgenv and getgenv()) or _G).webhook = %q\n", CFG.WEBHOOK)
            or ""
        pcall(_qot, whPrefix .. string_format('loadstring(game:HttpGet(%q))()', rawUrl))
    end
end

local function fetchHopCandidates()
    elevate()
    local candidates = {}
    local recentSet = {}
    for i = 1, #Config.recentJobs do recentSet[Config.recentJobs[i]] = true end
    recentSet[game.JobId] = true

    for _, order in ipairs({ "Asc", "Desc" }) do
        local url = string_format(
            "https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&excludeFullGames=true&limit=100",
            CFG.LOBBY_PLACE_ID, order
        )
        local bodyStr = nil
        if type(_request) == "function" then
            local ok, resp = pcall(_request, { Url = url, Method = "GET" })
            if ok and type(resp) == "table" and resp.StatusCode == 200 then
                bodyStr = resp.Body
            end
        else
            local ok, res = pcall(game.HttpGet, game, url)
            if ok and type(res) == "string" then bodyStr = res end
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
                    for i = 1, #fallbackOld do table_insert(candidates, fallbackOld[i]) end
                end
                if #candidates > 0 then break end
            end
        end
    end

    return candidates
end

local function executeTeleportHop(requirePoisoned, preferSameServer)
    if State.Teleporting then return end
    if requirePoisoned then
        if not hasProfilePoisonFast(getProfileData()) then
            if not armRollback() then
                setStatus("ABORT: UTF-8 lock NOT confirmed (currency protected!)")
                return
            end
        end
    else
        if #scanProfilePoison(getProfileData()) > 0 then
            if not disarmRollback() then
                setStatus("COMMIT ABORT: poison still present! Retrying disarm...")
                return
            end
        end
    end

    State.Teleporting = true
    saveConfig()
    queueSelfOnTeleport()

    local useSame = (preferSameServer ~= false)
        and (CFG.HOP_MODE == "SameServer")
        and (game.PlaceId == CFG.LOBBY_PLACE_ID)
        and (game.JobId ~= "")

    local candidates = State.PrefetchedHopJobs
    local failIdx = 0

    local function dispatchNextTeleport(isRetry)
        queueSelfOnTeleport()
        if useSame and failIdx == 0 then
            failIdx = 1
            setStatus(requirePoisoned and "Rollback rejoin (SameServer ~2.2s)..." or "Commit rejoin (SameServer)...")
            pcall(TeleportService.TeleportToPlaceInstance, TeleportService, game.PlaceId, game.JobId, LocalPlayer)
            return
        end
        if not candidates or #candidates == 0 or (os_clock() - State.PrefetchAt > 45) then
            setStatus("Scanning low-pop public servers...")
            candidates = fetchHopCandidates()
            State.PrefetchedHopJobs = candidates
            State.PrefetchAt = os_clock()
        end
        local cIdx = isRetry and failIdx or 1
        failIdx = failIdx + 1
        if candidates and cIdx <= #candidates then
            setStatus("Hopping -> " .. string_sub(tostring(candidates[cIdx]), 1, 8))
            pcall(TeleportService.TeleportToPlaceInstance, TeleportService, CFG.LOBBY_PLACE_ID, candidates[cIdx], LocalPlayer)
        else
            setStatus("Fallback Teleport -> Lobby")
            pcall(TeleportService.Teleport, TeleportService, CFG.LOBBY_PLACE_ID, LocalPlayer)
        end
    end

    trackConn(TeleportService.TeleportInitFailed:Connect(function(plr, res, errMsg)
        if plr ~= LocalPlayer or not State.Alive then return end
        task_spawn(function()
            setStatus("Teleport retry (" .. tostring(res and res.Name or errMsg) .. ")...")
            task_wait(1.2)
            if State.Alive then dispatchNextTeleport(true) end
        end)
    end))

    task_wait(0.08)
    dispatchNextTeleport(false)

    task_spawn(function()
        while State.Alive and State.Teleporting do
            task_wait(10.0)
            if State.Alive and State.Teleporting then
                dispatchNextTeleport(true)
            end
        end
    end)
end

if CFG.AUTO_RECONNECT_ON_KICK then
    trackConn(GuiService.ErrorMessageChanged:Connect(function(errMsg)
        if not State.Alive or Config.completed or State.Paused then return end
        if type(errMsg) == "string" and errMsg ~= "" then
            task_spawn(function()
                task_wait(4.0)
                if State.Alive and not State.Teleporting and not Config.completed then
                    queueSelfOnTeleport()
                    pcall(TeleportService.Teleport, TeleportService, CFG.LOBBY_PLACE_ID, LocalPlayer)
                end
            end)
        end
    end))
end

--==============================================================================
-- 7. JJK HELPERS: BALANCES, POTIONS (MEGALUCK + SHINY), TARGETS, TUTORIAL
--==============================================================================
local function isStopTarget(uName, isShiny)
    local t = CFG.STOP_TARGETS
    if uName == "Yuta" and isShiny and t.shinyYuta then return true, "Shiny Yuta" end
    if uName == "Geto" and isShiny and t.shinyGeto then return true, "Shiny Geto" end
    if isShiny and JJK_UNIT_RARITIES[uName] == "Mythical" and t.shinyMythic then
        return true, "Shiny " .. uName
    end
    if uName == "Yuta" and (not isShiny) and t.normalYuta then return true, "Yuta" end
    if uName == "Geto" and (not isShiny) and t.normalGeto then return true, "Geto" end
    return false, nil
end

local function countTargetsInUnits(unitsTbl)
    if type(unitsTbl) ~= "table" then return 0 end
    local cnt = 0
    for _, u in pairs(unitsTbl) do
        if type(u) == "table" then
            if isStopTarget(tostring(u.UnitName or ""), u.Shiny == true) then
                cnt = cnt + 1
            end
        end
    end
    return cnt
end

local function getJjkState()
    local d = getProfileData()
    if type(d) ~= "table" then return 0, 0, nil, 0, 100, 0, 0, 0 end
    local coins = tonumber(d.Currencies and d.Currencies["Cursed Coin"]) or 0
    local capsules, capKey, capStack = 0, nil, 0
    local unitCount, maxStorage = 0, 100
    local inv = d.Inventory
    if type(inv) == "table" then
        if type(inv.Items) == "table" then
            for k, it in pairs(inv.Items) do
                if type(it) == "table" and (it.Name == "JJK Capsule" or k == "JJK Capsule") then
                    local c = tonumber(it.Count) or 0
                    if c > 0 then
                        capsules = capsules + c
                        if not capKey or c > capStack then
                            capKey = k
                            capStack = c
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
    local sd = d.SummoningData
    local yPity = tonumber(sd and sd.JJKYutaPity) or 0
    local gPity = tonumber(sd and sd.JJKGetoPity) or 0
    return coins, capsules, capKey, unitCount, maxStorage, capStack, yPity, gPity
end

local function getActiveBoostSeconds()
    local d = getProfileData()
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

local MEGA_NAMES = {
    StoredUltraLuckyBundle = true,
    StoredMegaLuckyPotion  = true,
    MythicPotion           = true,
    ["Mythic Potion"]      = true,
}
local SHINY_NAMES = { ShinyPotion = true, ["Shiny Potion"] = true }

local function findInventoryItem(acceptedNames)
    local d = getProfileData()
    local items = d and d.Inventory and d.Inventory.Items
    if type(items) ~= "table" then return 0, nil, {} end
    local total, firstKey = 0, nil
    local countsByName = {}
    for k, it in pairs(items) do
        if type(it) == "table" then
            local nm = tostring(it.Name or k)
            local cnt = tonumber(it.Count) or 0
            if cnt > 0 then
                countsByName[nm] = (countsByName[nm] or 0) + cnt
                if acceptedNames[nm] or acceptedNames[k] then
                    total = total + cnt
                    if not firstKey then firstKey = k end
                end
            end
        end
    end
    return total, firstKey, countsByName
end

local function hasRecipeIngredients(countsByName, recipeTbl)
    for reqName, reqAmt in pairs(recipeTbl) do
        if (countsByName[reqName] or 0) < reqAmt then
            return false
        end
    end
    return true
end

local function ensureSaveLockedBoostPotions()
    if not hasProfilePoisonFast(getProfileData()) then return end
    local useItem = State.UseItemRemote
    local uiComm  = State.UiComm
    if not (useItem and useItem.ClassName == "RemoteEvent") then return end

    local megaLeft, shinyLeft = getActiveBoostSeconds()
    local d = getProfileData()
    local lvl = tonumber(d and d.Level) or 0

    if CFG.AUTO_MEGA_LUCK_POTION and megaLeft <= 25 then
        local mCnt, mKey, bagCounts = findInventoryItem(MEGA_NAMES)
        if mCnt <= 0 and uiComm and uiComm.ClassName == "RemoteEvent" and hasRecipeIngredients(bagCounts, MYTHIC_BREW_RECIPE) then
            local sb = d and d.SecretBrews
            local curMythicBrews = tonumber(type(sb) == "table" and sb.MythicPotion) or 0
            if curMythicBrews < 2 then
                State.BrewSeq = State.BrewSeq + 1
                setStatus("Brewing MythicPotion (MegaLuck 2x, save-locked)...")
                pcall(uiComm.FireServer, uiComm, "Alchemy/Brew", "MythicPotion", MYTHIC_BREW_RECIPE, State.BrewSeq, "Recipe")
                local tEnd = os_clock() + 2.5
                while State.Alive and not State.Paused and os_clock() < tEnd do
                    task_wait(0.1)
                    mCnt, mKey = findInventoryItem(MEGA_NAMES)
                    if mCnt > 0 and mKey then break end
                end
            end
        end
        if mCnt > 0 and mKey then
            setStatus("Drinking MegaLuck Potion (+100% JJK luck)...")
            pcall(useItem.FireServer, useItem, mKey)
            local tEnd = os_clock() + 2.0
            while State.Alive and not State.Paused and os_clock() < tEnd do
                task_wait(0.08)
                local mL2 = getActiveBoostSeconds()
                if mL2 > 25 then break end
            end
        end
    end

    _, shinyLeft = getActiveBoostSeconds()
    if CFG.AUTO_SHINY_POTION and shinyLeft <= 25 then
        local sCnt, sKey, bagCounts = findInventoryItem(SHINY_NAMES)
        if sCnt <= 0 and lvl >= 10 and uiComm and uiComm.ClassName == "RemoteEvent" and hasRecipeIngredients(bagCounts, SHINY_BREW_RECIPE) then
            State.BrewSeq = State.BrewSeq + 1
            setStatus("Brewing ShinyPotion (+10% shiny, save-locked)...")
            pcall(uiComm.FireServer, uiComm, "Alchemy/Brew", "ShinyPotion", SHINY_BREW_RECIPE, State.BrewSeq, "Recipe")
            local tEnd = os_clock() + 2.5
            while State.Alive and not State.Paused and os_clock() < tEnd do
                task_wait(0.1)
                sCnt, sKey = findInventoryItem(SHINY_NAMES)
                if sCnt > 0 and sKey then break end
            end
        end
        if sCnt > 0 and sKey then
            setStatus("Drinking ShinyPotion (+10% shiny)...")
            pcall(useItem.FireServer, useItem, sKey)
            local tEnd = os_clock() + 2.0
            while State.Alive and not State.Paused and os_clock() < tEnd do
                task_wait(0.08)
                local _, sL2 = getActiveBoostSeconds()
                if sL2 > 25 then break end
            end
        end
    end
end

local function skipTutorialAndModalsIfNeeded()
    if not CFG.AUTO_SKIP_TUTORIAL or game.PlaceId ~= CFG.LOBBY_PLACE_ID then return end
    local d = getProfileData()
    local uiComm = State.UiComm
    local claimed = (type(d) == "table" and type(d.NPCData) == "table" and d.NPCData.ClaimedTutorial == true)
    if not claimed and uiComm and uiComm.ClassName == "RemoteEvent" then
        pcall(uiComm.FireServer, uiComm, "Tutorial/Claim", "Rukia")
        task_wait(0.35)
        pcall(uiComm.FireServer, uiComm, "Guidebook/TutorialSkip")
    end
    pcall(LocalPlayer.SetAttribute, LocalPlayer, "WindowsDisabled", false)
    isolatedCall(function()
        local wmMod = State.Libs and State.Libs:FindFirstChild("WindowManagerAPI")
        if wmMod then
            local wm = require(wmMod).Get()
            if wm and (wm.openedWindow == "Dialogue" or wm.openedWindow == "UpdateLogs" or wm.openedWindow == "WelcomeBack") then
                wm:CloseWindow(wm.openedWindow)
            end
        end
    end)
end

local hookedSummonMod = nil
local function setSummonPopupSuppression(enable)
    isolatedCall(function()
        local wmMod = State.Libs and State.Libs:FindFirstChild("WindowManagerAPI")
        if not wmMod then return end
        local okW, api = pcall(require, wmMod)
        local wm = okW and api and type(api.Get) == "function" and api.Get() or nil
        local sMod = wm and wm.windows and wm.windows.Summon and wm.windows.Summon.Module
        if type(sMod) ~= "table" then return end

        if enable then
            if not env._JJK_UG_ORIG_US and type(sMod.UnitSummoned) == "function" then
                env._JJK_UG_ORIG_US = sMod.UnitSummoned
            end
            if env._JJK_UG_ORIG_US then
                hookedSummonMod = sMod
                sMod.UnitSummoned = function(self, sType, results, extra)
                    if State.Alive and not State.Paused then
                        pcall(LocalPlayer.SetAttribute, LocalPlayer, "Summoning", false)
                        return
                    end
                    return env._JJK_UG_ORIG_US(self, sType, results, extra)
                end
            end
        else
            if hookedSummonMod and env._JJK_UG_ORIG_US then
                hookedSummonMod.UnitSummoned = env._JJK_UG_ORIG_US
            end
            hookedSummonMod = nil
        end
    end)
end

local function configureServerJjkAutoSell()
    local sf = State.SummonFunction
    if not (sf and sf.ClassName == "RemoteFunction") then return end
    local d = getProfileData()
    local st = d and d.Settings
    local jjkAs = type(st) == "table" and type(st.BannerAutoSell) == "table" and st.BannerAutoSell.JJK or nil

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
        local curArr = type(jjkAs) == "table" and jjkAs[kind] or nil
        for _, rarity in ipairs({ "Rare", "Epic", "Legendary", "Mythical" }) do
            local wantOn = desired[kind][rarity]
            if hasVal(curArr, rarity) ~= wantOn then
                local okT, res = pcall(sf.InvokeServer, sf, "ToggleBannerAutoSell", "JJK", kind, rarity)
                if okT and type(res) == "boolean" and res ~= wantOn then
                    pcall(sf.InvokeServer, sf, "ToggleBannerAutoSell", "JJK", kind, rarity)
                end
                task_wait(0.06)
            end
        end
    end

    local capAs = type(st) == "table" and st.JJKCapsuleAutoSell or nil
    for _, rarity in ipairs({ "Rare", "Epic", "Legendary" }) do
        if not hasVal(capAs, rarity) then
            local okT, res = pcall(sf.InvokeServer, sf, "ToggleJJKCapsuleAutoSell", rarity)
            if okT and type(res) == "boolean" and res == false then
                pcall(sf.InvokeServer, sf, "ToggleJJKCapsuleAutoSell", rarity)
            end
            task_wait(0.06)
        end
    end
end

--==============================================================================
-- 8. CORE HUNT CYCLE (5M+ CURRENCY ROLLER + 2-TIER OVERFLOW STORAGE CLEANER)
--==============================================================================
local function runHuntCycle()
    if State.Busy or State.Teleporting or not State.ServicesReady then return end
    if game.PlaceId ~= CFG.LOBBY_PLACE_ID then
        setStatus("In Match -> waiting for Lobby")
        return
    end

    local d0 = getProfileData()
    local units0 = d0 and d0.Inventory and d0.Inventory.Units
    if type(units0) ~= "table" then
        setStatus("Inventory not ready")
        return
    end

    -- Post-Commit Rejoin Verification: exhaustive scanProfilePoison confirms 0 UTF-8 poison anywhere!
    local curTargetCount = countTargetsInUnits(units0)
    if Config.pendingCommitVerify ~= nil then
        local pending = Config.pendingCommitVerify
        local baseCnt = tonumber(Config.baselineTargetCount) or 0
        if curTargetCount > baseCnt and #scanProfilePoison(d0) == 0 then
            Config.completed = true
            Config.completedUnit = tostring(pending.unit or "Shiny Yuta")
            Config.completedAt = os_date("%Y-%m-%d %H:%M:%S")
            Config.pendingCommitVerify = nil
            saveConfig()
            setStatus("COMMIT VERIFIED: " .. Config.completedUnit .. " saved!")
            sendPriorityWebhook(
                "✅ СОХРАНЕНИЕ В DATASTORE ПОДТВЕРЖДЕНО: " .. Config.completedUnit,
                string_format(
                    "Аккаунт **@%s** перезашёл в лобби — **%s** подтверждён в `Inventory.Units` при чистом профиле (`UTF-8 lock = 0`).\nАвто-реролл на этом твинке **полностью остановлен**.",
                    LocalPlayer.Name, Config.completedUnit
                ),
                2278750,
                {
                    { name = "Аккаунт", value = string_format("`%s` (`%d`)", LocalPlayer.Name, LocalPlayer.UserId), inline = true },
                    { name = "Юнит", value = "**" .. Config.completedUnit .. "**", inline = true },
                    { name = "Итого попыток / круток", value = string_format("#%d / %s", Config.attemptCount, fmtNum(Config.totalPulls)), inline = true },
                },
                CFG.WEBHOOK_PING_ON_TARGET
            )
            return
        else
            sendPriorityWebhook(
                "⚠️ COMMIT RETRY NEEDED • @" .. LocalPlayer.Name,
                "После реконнекта новый таргет не обнаружен в `Inventory.Units` (сервер не успел сбросить сессию). Возобновляем охоту!",
                16753920,
                nil,
                nil
            )
            Config.pendingCommitVerify = nil
            Config.completed = false
            saveConfig()
        end
    end

    if Config.completed then
        if #scanProfilePoison(d0) > 0 then disarmRollback() end
        setStatus("DONE (" .. (Config.completedUnit ~= "" and Config.completedUnit or "Target in bag") .. ") • idle")
        return
    end

    if Config.baselineTargetCount == nil then
        Config.baselineTargetCount = curTargetCount
        saveConfig()
    elseif curTargetCount > Config.baselineTargetCount then
        if #scanProfilePoison(d0) > 0 then disarmRollback() end
        Config.completed = true
        Config.completedUnit = "Target Unit (Detected in Bag)"
        Config.completedAt = os_date("%Y-%m-%d %H:%M:%S")
        saveConfig()
        setStatus("STOPPED: target already in bag!")
        sendPriorityWebhook(
            "✅ ТАРГЕТ УЖЕ В ИНВЕНТАРЕ • @" .. LocalPlayer.Name,
            string_format("Обнаружено `%d` таргет-юнитов (база: `%d`). Скрипт остановлен для защиты аккаунта.", curTargetCount, Config.baselineTargetCount),
            2278750,
            nil,
            nil
        )
        return
    end

    if State.Paused then
        setStatus("PAUSED (tap RESUME or press F6)")
        return
    end

    local coins0, caps0, _, uCnt0, maxS0 = getJjkState()
    local waitCurDeadline = os_clock() + 5.0
    while State.Alive and not State.Paused and os_clock() < waitCurDeadline do
        local hc = (CFG.CURRENCY_MODE == "All" or CFG.CURRENCY_MODE == "Coins") and (coins0 >= 200)
        local hk = (CFG.CURRENCY_MODE == "All" or CFG.CURRENCY_MODE == "Capsules") and (caps0 >= 1)
        if hc or hk then break end
        task_wait(0.2)
        coins0, caps0, _, uCnt0, maxS0 = getJjkState()
    end

    local hasCoins0 = (CFG.CURRENCY_MODE == "All" or CFG.CURRENCY_MODE == "Coins") and (coins0 >= 200)
    local hasCaps0  = (CFG.CURRENCY_MODE == "All" or CFG.CURRENCY_MODE == "Capsules") and (caps0 >= 1)
    if not hasCoins0 and not hasCaps0 then
        setStatus(string_format("Out of currency (Coins: %d, Caps: %d)", coins0, caps0))
        return
    end
    if (maxS0 - uCnt0) < 1 then
        setStatus(string_format("Storage full before start (%d/%d)!", uCnt0, maxS0))
        return
    end

    skipTutorialAndModalsIfNeeded()

    State.Busy = true
    State.SessionCoinPulls = 0
    State.SessionCapPulls  = 0
    State.SessionStartedAt = os_clock()

    local armed = armRollback({ AutoLockMythicals = false })
    if not armed then
        State.Busy = false
        setStatus("Save-lock failed -> switching server in 3s...")
        task_wait(3.0)
        if State.Alive and not State.Paused then
            executeTeleportHop(false, false)
        end
        return
    end

    Config.attemptCount = Config.attemptCount + 1
    saveConfig()

    if CFG.HOP_MODE == "ServerHop" then
        task_spawn(function()
            local list = fetchHopCandidates()
            if #list > 0 then
                State.PrefetchedHopJobs = list
                State.PrefetchAt = os_clock()
            end
        end)
    end

    ensureSaveLockedBoostPotions()

    local preSessionUUIDs = {}
    local seenUUIDs       = {}
    local dSnap = getProfileData()
    for uuid in pairs((dSnap and dSnap.Inventory and dSnap.Inventory.Units) or {}) do
        preSessionUUIDs[uuid] = true
        seenUUIDs[uuid]       = true
    end

    setSummonPopupSuppression(true)
    configureServerJjkAutoSell()

    local hitTargetLabel = nil
    local hitTargetUUID  = nil

    local function notifyUnitDropIfNotable(uName, isShiny, uObj)
        local rarity = JJK_UNIT_RARITIES[uName] or "Unknown"
        local wd = CFG.WEBHOOK_DROPS
        local serialNote = ""
        if type(uObj) == "table" then
            local ser = uObj.Serial or uObj.ShinySerial or uObj.Edition
            if ser ~= nil then serialNote = string_format(" `[#%s]`", tostring(ser)) end
        end

        if uName == "Yuta" and isShiny then
            if wd.shinyYuta and not CFG.STOP_TARGETS.shinyYuta then
                queueNotableDropWebhook(string_format("🌟 **SHINY YUTA** (`Exclusive Shiny`)%s", serialNote), 3)
            end
        elseif uName == "Geto" and isShiny then
            if wd.shinyGeto and not CFG.STOP_TARGETS.shinyGeto then
                queueNotableDropWebhook(string_format("🔥 **SHINY GETO** (`Secret Shiny`)%s", serialNote), 3)
            end
        elseif uName == "Yuta" and not isShiny then
            if wd.normalYuta and not CFG.STOP_TARGETS.normalYuta then
                queueNotableDropWebhook("💎 **Yuta** (`Exclusive`)", 3)
            end
        elseif uName == "Geto" and not isShiny then
            if wd.normalGeto and not CFG.STOP_TARGETS.normalGeto then
                queueNotableDropWebhook("🩸 **Geto** (`Secret`)", 2)
            end
        elseif isShiny and rarity == "Mythical" then
            if wd.shinyMythic and not CFG.STOP_TARGETS.shinyMythic then
                queueNotableDropWebhook(string_format("✨ **Shiny %s** (`Mythical Shiny`)", uName), 1)
            end
        elseif (not isShiny) and rarity == "Mythical" and wd.normalMythic then
            queueNotableDropWebhook(string_format("🟣 **%s** (`Mythical`)", uName), 0)
        end
    end

    local equippedBuf = {}
    local junkBuf     = {}
    local overflowBuf = {}

    local function scanDropsAndCleanBag(emergencyOverflow)
        local d = getProfileData()
        local units = d and d.Inventory and d.Inventory.Units
        if type(units) ~= "table" then return end

        table_clear(equippedBuf)
        if type(d.Slotbar) == "table" then
            for _, slot in pairs(d.Slotbar) do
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

                if not seenUUIDs[uuid] then
                    seenUUIDs[uuid] = true
                    local isStop, stopLabel = isStopTarget(uName, isShiny)
                    if isStop then
                        if not hitTargetLabel then
                            hitTargetLabel = stopLabel
                            hitTargetUUID  = uuid
                        end
                    else
                        notifyUnitDropIfNotable(uName, isShiny, u)
                    end
                end

                local isStop = isStopTarget(uName, isShiny)
                if (not isStop) and (not u.Locked) and (not equippedBuf[uuid]) and rarity ~= nil then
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
        if nJunk > 0 and State.UnitActions and State.UnitActions.ClassName == "RemoteEvent" then
            local idx = 1
            while idx <= nJunk do
                local chunk = {}
                local stopIdx = math_min(nJunk, idx + 39)
                for j = idx, stopIdx do chunk[#chunk + 1] = junkBuf[j] end
                pcall(State.UnitActions.FireServer, State.UnitActions, "SellUnit", chunk)
                idx = stopIdx + 1
                if idx <= nJunk then task_wait(0.08) end
            end
        end
    end

    local maxSummonBroken = false
    local useItemBroken   = false
    local consecFails     = 0
    local outOfCurrency   = false
    local storageStuck    = false
    local serverTimedOut  = false
    local lastBoostCheck  = os_clock()
    local lastCfgSave     = os_clock()
    local sumEv           = State.SummonEvent
    local useRem          = State.UseItemRemote

    local okLoop, errLoop = pcall(function()
        while State.Alive and (not State.Paused) and (not hitTargetLabel) do
            -- O(1) mid-cycle UTF-8 lock integrity verification BEFORE spending next batch!
            if not hasProfilePoisonFast(getProfileData()) then
                if not armRollback({ AutoLockMythicals = false }) then
                    setStatus("EMERGENCY STOP: UTF-8 lock dropped mid-cycle!")
                    State.Paused = true
                    break
                end
            end

            if (os_clock() - lastBoostCheck) >= 15.0 then
                lastBoostCheck = os_clock()
                ensureSaveLockedBoostPotions()
            end
            if (os_clock() - lastCfgSave) >= 15.0 then
                lastCfgSave = os_clock()
                saveConfig()
            end

            local coins, caps, capKey, uCnt, maxS, capStack = getJjkState()
            local wantCoins = (CFG.CURRENCY_MODE == "All" or CFG.CURRENCY_MODE == "Coins") and (coins >= 200)
            local wantCaps  = (CFG.CURRENCY_MODE == "All" or CFG.CURRENCY_MODE == "Capsules") and (caps >= 1)

            if not wantCoins and not wantCaps then
                outOfCurrency = true
                break
            end

            local free = math_max(0, maxS - uCnt)
            if free < 12 then
                scanDropsAndCleanBag(false)
                if hitTargetLabel then break end
                task_wait(0.2)
                coins, caps, capKey, uCnt, maxS, capStack = getJjkState()
                free = math_max(0, maxS - uCnt)
                if free < 8 then
                    scanDropsAndCleanBag(true)
                    if hitTargetLabel then break end
                    task_wait(0.25)
                    coins, caps, capKey, uCnt, maxS, capStack = getJjkState()
                    free = math_max(0, maxS - uCnt)
                    if free < 1 then
                        storageStuck = true
                        break
                    end
                end
            end

            local prevSeq = State.ReplySeq
            if wantCoins then
                local batch = math_min(50, math_floor(coins / 200), free)
                local beforeCoins = coins
                setStatus(string_format("Coins x%d (%s left)", batch, fmtNum(coins)))

                if batch >= 2 and not maxSummonBroken then
                    pcall(sumEv.FireServer, sumEv, "SummonMaxJJK", batch)
                elseif batch >= 10 then
                    pcall(sumEv.FireServer, sumEv, "Summon10JJK")
                else
                    pcall(sumEv.FireServer, sumEv, "Summon1JJK")
                end

                local deadline = os_clock() + 3.5
                local afterCoins = beforeCoins
                while State.Alive and (not State.Paused) and os_clock() < deadline do
                    waitSummonTick(0.04)
                    local c2 = getJjkState()
                    if c2 < beforeCoins then
                        afterCoins = c2
                        local settleEnd = os_clock() + 0.14
                        while State.ReplySeq <= prevSeq and os_clock() < settleEnd do
                            waitSummonTick(0.03)
                        end
                        break
                    elseif State.ReplySeq > prevSeq then
                        local repEnd = os_clock() + 0.3
                        while os_clock() < repEnd do
                            waitSummonTick(0.04)
                            local c3 = getJjkState()
                            if c3 < beforeCoins then afterCoins = c3; break end
                        end
                        break
                    end
                end

                if afterCoins < beforeCoins then
                    local spent = math_max(1, math_floor((beforeCoins - afterCoins) / 200 + 0.5))
                    State.SessionCoinPulls = State.SessionCoinPulls + spent
                    Config.totalPulls = Config.totalPulls + spent
                    consecFails = 0
                elseif not State.Paused then
                    consecFails = consecFails + 1
                    if batch >= 2 and not maxSummonBroken and consecFails >= 2 then maxSummonBroken = true end
                    if consecFails >= 6 then serverTimedOut = true; break end
                end
            elseif wantCaps then
                local beforeCaps = caps
                local batch = math_min(50, capStack > 0 and capStack or caps, free)
                setStatus(string_format("Capsules x%d (%s left)", useItemBroken and math_min(10, caps, free) or batch, fmtNum(caps)))

                if capKey and capStack >= 1 and useRem and not useItemBroken then
                    pcall(useRem.FireServer, useRem, capKey, batch)
                else
                    local can10 = (caps >= 2 and free >= math_min(10, caps))
                    pcall(sumEv.FireServer, sumEv, can10 and "OpenJJKCapsules" or "OpenJJKCapsule")
                end

                local deadline = os_clock() + 3.5
                local afterCaps = beforeCaps
                while State.Alive and (not State.Paused) and os_clock() < deadline do
                    waitSummonTick(0.04)
                    local _, k2 = getJjkState()
                    if k2 < beforeCaps then
                        afterCaps = k2
                        local settleEnd = os_clock() + 0.14
                        while State.ReplySeq <= prevSeq and os_clock() < settleEnd do
                            waitSummonTick(0.03)
                        end
                        break
                    elseif State.ReplySeq > prevSeq then
                        local repEnd = os_clock() + 0.3
                        while os_clock() < repEnd do
                            waitSummonTick(0.04)
                            local _, k3 = getJjkState()
                            if k3 < beforeCaps then afterCaps = k3; break end
                        end
                        break
                    end
                end

                if afterCaps < beforeCaps then
                    local opened = (beforeCaps - afterCaps)
                    State.SessionCapPulls = State.SessionCapPulls + opened
                    Config.totalPulls = Config.totalPulls + opened
                    consecFails = 0
                elseif not State.Paused then
                    consecFails = consecFails + 1
                    if not useItemBroken and consecFails >= 2 then useItemBroken = true end
                    if consecFails >= 6 then serverTimedOut = true; break end
                end
            end

            scanDropsAndCleanBag(false)
            pcall(updateMiniBar)
            if hitTargetLabel then break end
            task_wait(0.03)
        end

        if not hitTargetLabel then
            task_wait(0.2)
            scanDropsAndCleanBag(false)
        end
    end)

    setSummonPopupSuppression(false)
    pcall(LocalPlayer.SetAttribute, LocalPlayer, "Summoning", false)
    State.Busy = false
    saveConfig()

    --==========================================================================
    -- STEP 4A: JACKPOT / STOP TARGET HIT -> LOCK UNIT, DISARM UTF-8, COMMIT!
    --==========================================================================
    if hitTargetLabel then
        setStatus("JACKPOT: " .. hitTargetLabel .. " -> locking & committing!")
        if hitTargetUUID and State.UnitActions and State.UnitActions.ClassName == "RemoteEvent" then
            pcall(State.UnitActions.FireServer, State.UnitActions, "LockUnit", hitTargetUUID)
        end

        Config.pendingCommitVerify = {
            unit       = hitTargetLabel,
            uuid       = hitTargetUUID or "",
            attempt    = Config.attemptCount,
            totalPulls = Config.totalPulls,
        }
        saveConfig()

        local clean = disarmRollback()
        while (not clean) and State.Alive do
            setStatus("HIT " .. hitTargetLabel .. " -> retrying UTF-8 disarm...")
            task_wait(1.5)
            clean = disarmRollback()
        end

        local coinsLeft, capsLeft, _, _, _, _, yPity, gPity = getJjkState()
        sendPriorityWebhook(
            "🚨 ВЫБИТ ТАРГЕТ: " .. hitTargetLabel .. "!",
            string_format(
                "Твинк **@%s** выбил **%s**!\nUTF-8 блокировка снята (`Server Save = ACTIVE`), юнит залочен, выполняем реконнект для записи в DataStore.",
                LocalPlayer.Name, hitTargetLabel
            ),
            16736165,
            {
                { name = "Аккаунт", value = string_format("`%s` (`%d`)", LocalPlayer.Name, LocalPlayer.UserId), inline = true },
                { name = "Дроп", value = "**✨ " .. hitTargetLabel .. "**", inline = true },
                { name = "Попытка / Крутки", value = string_format("#%d • Сессия: **%s** • Всего: **%s**", Config.attemptCount, fmtNum(State.SessionCoinPulls + State.SessionCapPulls), fmtNum(Config.totalPulls)), inline = false },
                { name = "Остаток валюты", value = string_format("Coins: **%s** | Capsules: **%s**", fmtNum(coinsLeft), fmtNum(capsLeft)), inline = true },
                { name = "Pity", value = string_format("Yuta: **%s/50K** | Geto: **%s/20K**", fmtNum(yPity), fmtNum(gPity)), inline = true },
            },
            CFG.WEBHOOK_PING_ON_TARGET
        )

        task_wait(0.8)
        if State.Alive then
            executeTeleportHop(false, true)
        end
        return
    end

    --==========================================================================
    -- STEP 4B: NO TARGET HIT -> SAME-SERVER ROLLBACK REJOIN (~2.2s RELOAD)
    --==========================================================================
    if not okLoop then
        setStatus("Loop error (lock armed): " .. tostring(errLoop))
    end

    if State.Paused or not State.Alive then
        setStatus("PAUSED (UTF-8 lock ARMED • F8 rollback / F7 commit)")
        return
    end

    local sesTotal = State.SessionCoinPulls + State.SessionCapPulls
    if CFG.WEBHOOK_DROPS.cycleSummary then
        queueNotableDropWebhook(
            string_format("🔄 Откат попытки #%d (%s круток без Shiny Yuta -> SameServer Rejoin)", Config.attemptCount, fmtNum(sesTotal)),
            0
        )
    end

    local reason = serverTimedOut and "Server timeout -> switching server"
        or (storageStuck and "Bag full -> rolling back"
        or (outOfCurrency and "No Shiny Yuta -> SameServer rollback" or "Rolling back"))

    local waitR = CFG.ROLLBACK_DELAY_SEC
    while waitR > 0 and State.Alive and not State.Paused do
        setStatus(string_format("%s (%.1fs)...", reason, waitR))
        task_wait(0.2)
        waitR = waitR - 0.2
    end

    if State.Alive and not State.Paused then
        executeTeleportHop(true, not serverTimedOut)
    end
end

--==============================================================================
-- 9. CONTROLS (TOUCH BAR + HOTKEYS + CLEANUP) & FAST-BOOT PIPELINE
--==============================================================================
local function togglePause()
    State.Paused = not State.Paused
    Config.paused = State.Paused
    saveConfig()
    wakeSummonWaiter()
    if State.Paused then
        setStatus("PAUSED by user")
    else
        setStatus("Resuming...")
        if State.ServicesReady and not State.Busy and not State.Teleporting then
            task_spawn(runHuntCycle)
        end
    end
    pcall(updateMiniBar)
end

if btnPause then
    trackConn(btnPause.Activated:Connect(togglePause))
end
if btn3D then
    trackConn(btn3D.Activated:Connect(function()
        set3DRenderDisabled(not State.Render3DDisabled)
    end))
end

env._JJK_UG_CLEANUP = function(silentReplace)
    if not State.Alive then return end
    State.Alive = false
    env._JJK_UG_ALIVE = false
    wakeSummonWaiter()
    setSummonPopupSuppression(false)
    pcall(LocalPlayer.SetAttribute, LocalPlayer, "Summoning", false)

    if not silentReplace then
        if State.Render3DDisabled then
            set3DRenderDisabled(false)
        end
        if State.ServicesReady and #scanProfilePoison(getProfileData()) > 0 then
            pcall(disarmRollback)
        end
        setArmedFlag(false)
    end

    for i = 1, #State.Connections do
        pcall(State.Connections[i].Disconnect, State.Connections[i])
    end
    table_clear(State.Connections)
    for pl, c in pairs(State.PlayerConns) do
        pcall(c.Disconnect, c)
        State.PlayerConns[pl] = nil
    end
    for i = 1, #State.GuiInstances do
        pcall(_destroy, State.GuiInstances[i])
    end
    table_clear(State.GuiInstances)
    env._JJK_UG_CLEANUP = nil
end

trackConn(UserInputService.InputBegan:Connect(function(inp, gp)
    if gp or UserInputService:GetFocusedTextBox() then return end
    if inp.KeyCode == CFG.KEY_PAUSE_RESUME then
        togglePause()
    elseif inp.KeyCode == CFG.KEY_COMMIT_SAVE then
        State.Paused = true
        Config.paused = true
        saveConfig()
        wakeSummonWaiter()
        task_spawn(function()
            if disarmRollback() then
                executeTeleportHop(false, true)
            end
        end)
    elseif inp.KeyCode == CFG.KEY_ROLLBACK_HOP then
        State.Paused = true
        wakeSummonWaiter()
        task_spawn(function()
            executeTeleportHop(true, true)
        end)
    elseif inp.KeyCode == CFG.KEY_TOGGLE_3D then
        set3DRenderDisabled(not State.Render3DDisabled)
    elseif inp.KeyCode == CFG.KEY_UNLOAD then
        if type(env._JJK_UG_CLEANUP) == "function" then
            task_spawn(env._JJK_UG_CLEANUP, false)
        end
    end
end))

if pillLabel then
    task_spawn(function()
        while State.Alive do
            pcall(updateMiniBar)
            task_wait(0.5)
        end
    end)
end

task_spawn(applyLobbyUltraFpsBoost)

-- Fast-Boot __PROFILE_SNAPSHOT_V2 Pipeline
task_spawn(function()
    local events = ReplicatedStorage:FindFirstChild("Events") or ReplicatedStorage:WaitForChild("Events", 45)
    local libs   = ReplicatedStorage:FindFirstChild("Libs") or ReplicatedStorage:WaitForChild("Libs", 45)
    if not (State.Alive and events and libs) then
        setStatus("ERR: Events/Libs missing!")
        return
    end

    State.Events         = events
    State.Libs           = libs
    State.SettingsEvent  = events:FindFirstChild("SettingsEvent") or events:WaitForChild("SettingsEvent", 20)
    State.AutoPlayRemote = events:FindFirstChild("AutoPlayPersistence")
    State.UseItemRemote  = events:FindFirstChild("UseItem") or events:WaitForChild("UseItem", 15)
    State.UnitActions    = events:FindFirstChild("UnitActions") or events:WaitForChild("UnitActions", 15)
    State.UiComm         = events:FindFirstChild("UiCommunication") or events:WaitForChild("UiCommunication", 15)

    local sumFolder      = events:FindFirstChild("Summoning") or events:WaitForChild("Summoning", 15)
    State.SummonEvent    = sumFolder and (sumFolder:FindFirstChild("SummonEvent") or sumFolder:WaitForChild("SummonEvent", 15))
    State.SummonFunction = sumFolder and sumFolder:FindFirstChild("SummonFunction")

    if State.UiComm and State.UiComm.ClassName == "RemoteEvent" then
        trackConn(State.UiComm.OnClientEvent:Connect(function(method, _sType, _results, extra)
            if method == "Summon/UnitSummoned" then
                State.ReplySeq = State.ReplySeq + 1
                wakeSummonWaiter()
                if CFG.WEBHOOK_DROPS.bonusItems and type(extra) == "table" and type(extra.items) == "table" then
                    for itemName, itemCnt in pairs(extra.items) do
                        queueNotableDropWebhook(
                            string_format("🎁 **Бонус-предмет:** `%s` x%s", tostring(itemName), tostring(itemCnt)),
                            2
                        )
                    end
                end
            end
        end))
    end

    local dataFieldEv = events:FindFirstChild("DataAPIReplicatorField")
    if dataFieldEv and dataFieldEv.ClassName == "RemoteEvent" then
        trackConn(dataFieldEv.OnClientEvent:Connect(function(field)
            if field == "Currencies" or field == "Inventory" then
                wakeSummonWaiter()
            end
        end))
    end

    local dataAllEv = events:FindFirstChild("DataAPIReplicatorAll") or events:WaitForChild("DataAPIReplicatorAll", 15)
    local dataMod   = libs:FindFirstChild("DataAccessAPIClient") or libs:WaitForChild("DataAccessAPIClient", 25)

    local lastPing = os_clock()
    local snapDeadline = os_clock() + 45.0
    while State.Alive and LocalPlayer:GetAttribute("Startup_ClientProfileReadySeconds") == nil
        and ReplicatedStorage:FindFirstChild("__PROFILE_SNAPSHOT_V2") == nil do
        if os_clock() > snapDeadline then
            setStatus("Profile snapshot timeout (45s) -> switching server...")
            queueSelfOnTeleport()
            pcall(TeleportService.Teleport, TeleportService, CFG.LOBBY_PLACE_ID, LocalPlayer)
            return
        end
        setStatus(string_format("Syncing profile (%.1fs)...", os_clock() - BOOT_T0))
        local reqCount = tonumber(LocalPlayer:GetAttribute("Startup_ProfileRequests")) or 0
        if dataAllEv and reqCount >= 1 and (os_clock() - lastPing >= CFG.SNAPSHOT_POLL_SEC) then
            lastPing = os_clock()
            pcall(dataAllEv.FireServer, dataAllEv, "__PROFILE_SNAPSHOT_V2", reqCount)
        end
        task_wait(0.08)
    end
    if not State.Alive then return end

    local _, pc = isolatedCall(function()
        return require(dataMod):GetAPI():GetLocalProfileClass()
    end)
    if not pc then
        setStatus("ERR: LocalProfileClass nil!")
        return
    end
    State.ProfileClass = pc

    local tWait = os_clock()
    while State.Alive and (os_clock() - tWait < 25.0) do
        local d = getProfileData()
        if type(d) == "table" and type(d.Settings) == "table"
            and type(d.Inventory) == "table" and type(d.Inventory.Units) == "table" then
            break
        end
        task_wait(0.05)
    end
    if not State.Alive then return end

    isolatedCall(function()
        local csMod = libs:FindFirstChild("ClientSettings")
        if csMod then
            local ok, m = pcall(require, csMod)
            if ok and type(m) == "table" then State.ClientSettingsRef = m end
        end
    end)

    State.ServicesReady = true
    snapshotCleanSettings()
    setArmedFlag(hasProfilePoisonFast(getProfileData()))
    setStatus(string_format("Ready (%.2fs)", os_clock() - BOOT_T0))

    if game.PlaceId == CFG.LOBBY_PLACE_ID and not State.Paused then
        local rem = CFG.RESUME_DELAY_SEC
        while rem > 0 and State.Alive and not State.Paused do
            setStatus(string_format("Starting in %.1fs...", rem))
            task_wait(0.1)
            rem = rem - 0.1
        end
        if State.Alive and not State.Paused then
            runHuntCycle()
        end
    end
end)
