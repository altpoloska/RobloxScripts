--!nocheck
--!optimize 2
--==============================================================================
-- Anime Reborn — Ruined Ant Cave T6 Portal Looper + PoloskaHub Webhook (v3.0)
-- Category : Farming & Portal Automation (100% In-Game Macro Compatible)
-- Target   : PlaceId 17046374415 (Lobby) / 87213590469285 (Match)
-- Cleanup  : getgenv()._ANT_PORTAL_T6_CLEANUP()
-- Hotkeys  : [INS] Toggle HUD  |  [END] Unload & Restore 3D
--==============================================================================
-- Usage:
--   getgenv().webhook = "https://discord.com/api/webhooks/..."
--   getgenv().discordUserId = ""          -- optional Discord User ID for <@ID> ping
--   getgenv().ping = "@everyone"          -- "" to disable ping (T7 / Shiny)
--   getgenv().hidePlayer = true           -- true = ||Username|| spoiler in webhook
--   getgenv().macroName = "manual"        -- label shown in Match stats -> Macro
--   getgenv().webhookOnVictory = true
--   getgenv().webhookOnDefeat = false
--   getgenv().webhookEveryRun = false
--   getgenv().webhookOnBeru = true
--   getgenv().tier7Webhook = "..."        -- optional separate webhook URL for Tier 7 alerts
--   getgenv().disable3d = true            -- blackout + 3D render off + GC-flush pulse
--   getgenv().lowRam = true               -- AssetWarmupOff + ViewportFrame/VFX stripper
--   getgenv().onlyFriends = true
--   getgenv().autoStart = true
--   getgenv().stopOnTier7 = false
--   getgenv().allowLowerTiers = false     -- fallback T5->T1 if 0 T6 left
--   getgenv().skipLocked = false
--   getgenv().avoidChallenges = {}        -- e.g. { "DoubleHealth", "Mini Range" }
--   loadstring(game:HttpGet("https://raw.githubusercontent.com/altpoloska/RobloxScripts/main/Anime%20Reborn/AntPortalT6.lua"))()
--==============================================================================

local type, typeof, tonumber, tostring, pairs, ipairs, pcall =
    type, typeof, tonumber, tostring, pairs, ipairs, pcall
local math_min, math_max, math_floor, math_clamp, math_abs, math_random =
    math.min, math.max, math.floor, math.clamp, math.abs, math.random
local string_format, string_find, string_sub, string_lower, string_match, string_gsub, string_reverse =
    string.format, string.find, string.sub, string.lower, string.match, string.gsub, string.reverse
local table_insert, table_remove, table_clear, table_concat, table_sort =
    table.insert, table.remove, table.clear, table.concat, table.sort
local task_wait, task_spawn, task_defer, task_delay, os_clock, os_date =
    task.wait, task.spawn, task.defer, task.delay, os.clock, os.date
local Instance_new, Color3_fromRGB, UDim2_new, UDim2_fromOffset, UDim2_fromScale, UDim_new, Vector2_zero, CFrame_new =
    Instance.new, Color3.fromRGB, UDim2.new, UDim2.fromOffset, UDim2.fromScale, UDim.new, Vector2.zero, CFrame.new

local env = (type(getgenv) == "function" and getgenv()) or _G
if type(env._ANT_PORTAL_T6_CLEANUP) == "function" then
    pcall(env._ANT_PORTAL_T6_CLEANUP)
end

local _cloneref = (type(cloneref) == "function" and cloneref)
    or (type(env.cloneref) == "function" and env.cloneref)
    or function(x) return x end
local _setid      = setthreadidentity or setidentity or env.setthreadidentity or env.setidentity
local _gethui     = gethui or env.gethui
local _isfile     = isfile or env.isfile
local _readfile   = readfile or env.readfile
local _writefile  = writefile or env.writefile
local _appendfile = appendfile or env.appendfile
local _destroy    = game.Destroy

local function svc(name)
    local ok, s = pcall(game.GetService, game, name)
    return (ok and s and _cloneref(s)) or game:GetService(name)
end

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players           = svc("Players")
local ReplicatedStorage = svc("ReplicatedStorage")
local Workspace         = svc("Workspace")
local HttpService       = svc("HttpService")
local RunService        = svc("RunService")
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

--==============================================================================
-- 1. CONFIGURATION & CONSTANTS (VERIFIED FROM DECOMPILED RBXL & MCP v7525)
--==============================================================================
local PLACE_IDS = {
    LOBBY      = 17046374415,
    LOBBY_TEST = 87542414930759,
    MATCH      = 87213590469285,
}

local TARGET_T6_NAME = "T6_RuinedAntCavePortal"
local TARGET_T7_NAME = "T7_RuinedAntCavePortal"
local LOWER_TIER_ORDER = {
    "T5_RuinedAntCavePortal",
    "T4_RuinedAntCavePortal",
    "T3_RuinedAntCavePortal",
    "T2_RuinedAntCavePortal",
    "T1_RuinedAntCavePortal",
}

local CHALLENGE_PENALTY = {
    ["None"]                = 0,
    ["Shields"]             = 5,
    ["Regeneration"]        = 10,
    ["DoubleSpeed"]         = 18,
    ["Mini Range"]          = 28,
    ["50PercentMorePrices"] = 32,
    ["DoubleHealth"]        = 38,
    ["Traits Disabled"]     = 60,
}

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

local function extractTraitDisplay(rec)
    if type(rec) ~= "table" then return nil end
    local raw = (type(rec.Traits) == "table" and rec.Traits[1])
        or (type(rec.Trait) == "string" and rec.Trait)
        or nil
    if type(raw) ~= "string" or raw == "" then return nil end
    return TRAIT_DISPLAY_MAP[raw] or raw
end

local function readBoolOpt(names, defaultVal)
    for i = 1, #names do
        local v = env[names[i]]
        if type(v) == "boolean" then
            return v
        end
    end
    return defaultVal
end

local function readNumOpt(names, defaultVal)
    for i = 1, #names do
        local v = tonumber(env[names[i]])
        if v then
            return v
        end
    end
    return defaultVal
end

local disable3dInit = readBoolOpt({ "disable3d", "Disable3D", "disable3D", "Disable3DRender" }, true)
local lowRamExplicit = nil
for _, k in ipairs({ "lowRam", "LowRam", "lowRAM", "LowRamMode" }) do
    if type(env[k]) == "boolean" then
        lowRamExplicit = env[k]
        break
    end
end

local CONFIG = {
    Enabled           = true,
    OnlyFriends       = readBoolOpt({ "onlyFriends", "OnlyFriends" }, true),
    AutoStart         = readBoolOpt({ "autoStart", "AutoStart" }, true),
    StopOnTier7       = readBoolOpt({ "stopOnTier7", "StopOnTier7" }, false),
    LobbyOnStop       = readBoolOpt({ "lobbyOnStop", "LobbyOnStop" }, false),
    WebhookOnTier7    = readBoolOpt({ "webhookOnTier7", "WebhookOnTier7" }, true),
    WebhookOnVictory  = readBoolOpt({ "webhookOnVictory", "WebhookOnVictory", "webhookVictory", "WebhookVictory" }, true),
    WebhookOnDefeat   = readBoolOpt({ "webhookOnDefeat", "WebhookOnDefeat", "webhookDefeat", "WebhookDefeat" }, false),
    WebhookOnBeru     = readBoolOpt({ "webhookOnBeru", "WebhookOnBeru" }, true),
    WebhookEveryRun   = readBoolOpt({ "webhookEveryRun", "WebhookEveryRun" }, false),
    HidePlayer        = readBoolOpt({ "hidePlayer", "HidePlayer", "spoilerPlayer", "SpoilerPlayer" }, true),
    AllowLowerTiers   = readBoolOpt({ "allowLowerTiers", "AllowLowerTiers" }, false),
    SkipLocked        = readBoolOpt({ "skipLocked", "SkipLocked" }, false),
    Disable3DRender   = disable3dInit,
    LowRamMode        = (lowRamExplicit == true) or ((lowRamExplicit ~= false) and disable3dInit),
    GcPulseOffSeconds = readNumOpt({ "gcPulseOffSec", "gcPulseOffSeconds" }, 8.0),
    GcPulseFrames     = readNumOpt({ "gcPulseFrames" }, 10),
    NextTimeoutSec    = readNumOpt({ "nextTimeout", "NextTimeoutSec" }, 22.0),
    LogToFile         = readBoolOpt({ "logToFile", "LogToFile" }, true),
    LogFileName       = "ant_portal_t6_log.txt",
}

if CONFIG.LowRamMode then
    pcall(ReplicatedStorage.SetAttribute, ReplicatedStorage, "AssetWarmupOff", true)
end

--==============================================================================
-- 2. LIFECYCLE, CLEANUP, O(1) LOGGING & IDENTITY-2 PROFILE HELPERS
--==============================================================================
local alive = true
local connections = {}
local hudGui = nil
local blackoutGui = nil
local hudRefs = {}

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

local function trackConn(conn)
    if conn then
        table_insert(connections, conn)
    end
    return conn
end

local function cleanup()
    if not alive then return end
    alive = false
    for i = 1, #connections do
        pcall(connections[i].Disconnect, connections[i])
    end
    table_clear(connections)
    if hudGui then
        pcall(_destroy, hudGui)
        hudGui = nil
    end
    if blackoutGui then
        pcall(_destroy, blackoutGui)
        blackoutGui = nil
    end
    pcall(RunService.Set3dRenderingEnabled, RunService, true)
    env._ANT_PORTAL_T6_CLEANUP = nil
end
env._ANT_PORTAL_T6_CLEANUP = cleanup

-- Bounded O(1) append-first logger (eliminates O(N^2) full-file read+rewrite!)
local logRing = {}
local logFileInitialized = false
local logFlushPending = false

local function logLine(msg)
    local out = string_format("[%s] [AntT6] %s", os_date("%H:%M:%S"), tostring(msg))
    print(out)
    if not CONFIG.LogToFile then return end

    local line = out .. "\n"
    if type(_appendfile) == "function" then
        if not logFileInitialized and type(_isfile) == "function" and type(_writefile) == "function" then
            local okEx, ex = pcall(_isfile, CONFIG.LogFileName)
            if not (okEx and ex) then
                pcall(_writefile, CONFIG.LogFileName, line)
                logFileInitialized = true
                return
            end
            logFileInitialized = true
        end
        if pcall(_appendfile, CONFIG.LogFileName, line) then
            return
        end
    end

    if type(_writefile) == "function" then
        table_insert(logRing, out)
        if #logRing > 250 then
            table_remove(logRing, 1)
        end
        if not logFlushPending then
            logFlushPending = true
            task_delay(2.0, function()
                logFlushPending = false
                if #logRing > 0 then
                    pcall(_writefile, CONFIG.LogFileName, table_concat(logRing, "\n") .. "\n")
                end
            end)
        end
    end
end

-- Zero-poll coroutine identity-2 execution helper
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

local modCache = {}
local function safeRequire(inst)
    if not inst then return nil end
    local cached = modCache[inst]
    if cached ~= nil then return cached end
    local ok, mod = isolatedCall(require, inst)
    if ok and mod ~= nil then
        modCache[inst] = mod
        return mod
    end
    return nil
end

local function fmtInt(n)
    local num = math_floor(tonumber(n) or 0)
    local sign = num < 0 and "-" or ""
    local s = tostring(math_abs(num))
    local out = string_reverse(string_gsub(string_reverse(s), "(%d%d%d)", "%1,"))
    if string_sub(out, 1, 1) == "," then
        out = string_sub(out, 2)
    end
    return sign .. out
end

local function truncateField(value, limit)
    local s = tostring(value or "")
    local maxLen = tonumber(limit) or 1024
    if #s <= maxLen then return s end
    return string_sub(s, 1, math_max(1, maxLen - 3)) .. "..."
end

local function fmtDuration(sec)
    local s = math_max(0, math_floor(tonumber(sec) or 0))
    return string_format("%d:%02d", math_floor(s / 60), s % 60)
end

local cachedProfile = nil
local function getLocalProfile()
    if cachedProfile and type(cachedProfile.Profile) == "table" and type(cachedProfile.Profile.Data) == "table" then
        return cachedProfile
    end
    -- Guard Lobby Preloader readiness to avoid identity-8 72% hang in autoexec
    if game.PlaceId == PLACE_IDS.LOBBY
        and LocalPlayer:GetAttribute("Startup_ClientProfileReadySeconds") == nil
        and ReplicatedStorage:FindFirstChild("__PROFILE_SNAPSHOT_V2") == nil then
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
        cachedProfile = prof
        return prof
    end
    return nil
end

local function getRawData(prof)
    prof = prof or getLocalProfile()
    local p = prof and prof.Profile
    if type(p) == "table" and type(p.Data) == "table" then
        return p.Data
    end
    return nil
end

local function waitForProfileAndItems(timeoutSec)
    local deadline = os_clock() + (timeoutSec or 25)
    while alive and os_clock() < deadline do
        local prof = getLocalProfile()
        local d = getRawData(prof)
        local inv = d and d.Inventory
        if type(inv) == "table" and type(inv.Items) == "table" then
            return prof, inv
        end
        task_wait(0.2)
    end
    local prof = getLocalProfile()
    local d = getRawData(prof)
    return prof, d and d.Inventory or nil
end

-- Anti-AFK
trackConn(LocalPlayer.Idled:Connect(function()
    if not alive then return end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2_zero)
    end)
end))

--==============================================================================
-- 3. DISCORD WEBHOOK SENDER (CROSS-EXECUTOR + 429 RETRY)
--==============================================================================
local function getWebhookUrl(preferTier7)
    local g = (type(getgenv) == "function" and getgenv()) or _G
    if type(g) ~= "table" then return nil end
    local keys = preferTier7
        and { "tier7Webhook", "Tier7Webhook", "t7Webhook", "webhook", "Webhook", "WEBHOOK" }
        or { "webhook", "Webhook", "WEBHOOK", "tier7Webhook", "Tier7Webhook", "t7Webhook" }
    for i = 1, #keys do
        local url = g[keys[i]]
        if type(url) == "string" and string_match(url, "^https?://") then
            return url
        end
    end
    return nil
end

local function getPingText()
    local g = (type(getgenv) == "function" and getgenv()) or _G
    local uidRaw = g and (g.discordUserId or g.DiscordUserId or g.webhookDiscordUserId)
    if type(uidRaw) == "string" or type(uidRaw) == "number" then
        local uid = string_match(tostring(uidRaw), "(%d+)")
        if uid and #uid >= 15 then
            return "<@" .. uid .. ">", { users = { uid } }
        end
    end
    local p = g and (g.ping or g.Ping or g.tier7Ping or g.Tier7Ping)
    if p == nil then
        return "@everyone", { parse = { "everyone" } }
    end
    if type(p) == "string" then
        local trimmed = string_match(p, "^%s*(.-)%s*$") or ""
        if trimmed == "" then return "", nil end
        local uid = string_match(trimmed, "^<@!?([0-9]+)>$")
        if uid then
            return "<@" .. uid .. ">", { users = { uid } }
        end
        if trimmed == "@everyone" or trimmed == "@here" then
            return trimmed, { parse = { "everyone" } }
        end
        return trimmed, nil
    end
    return "", nil
end

local function getHttpRequestFn()
    if type(request) == "function" then return request end
    if type(http_request) == "function" then return http_request end
    if type(http) == "table" and type(http.request) == "function" then return http.request end
    if type(syn) == "table" and type(syn.request) == "function" then return syn.request end
    if type(fluxus) == "table" and type(fluxus.request) == "function" then return fluxus.request end
    return nil
end

local function sendDiscordWebhookSync(embed, contentText, preferTier7, allowedMentions)
    local url = getWebhookUrl(preferTier7)
    if not url then return false, "no_url" end
    local reqFn = getHttpRequestFn()
    if not reqFn then
        logLine("Webhook skipped: executor has no HTTP request function")
        return false, "no_http"
    end

    local payload = {
        username = "PoloskaHub",
        embeds   = { embed },
    }
    if type(contentText) == "string" and contentText ~= "" then
        payload.content = contentText
        if type(allowedMentions) == "table" then
            payload.allowed_mentions = allowedMentions
        end
    end

    local okEnc, body = pcall(HttpService.JSONEncode, HttpService, payload)
    if not okEnc or type(body) ~= "string" then
        return false, "encode_err"
    end

    local maxRetries = 3
    for attempt = 0, maxRetries do
        local okReq, res = pcall(reqFn, {
            Url     = url,
            Method  = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body    = body,
        })
        if not okReq then
            logLine("Webhook error: " .. tostring(res))
            return false, tostring(res)
        end
        local statusCode = (type(res) == "table") and tonumber(res.StatusCode) or nil
        if statusCode == 429 then
            if attempt < maxRetries then
                local retryAfter = nil
                if type(res.Body) == "string" and res.Body ~= "" then
                    local okDec, tbl = pcall(HttpService.JSONDecode, HttpService, res.Body)
                    if okDec and type(tbl) == "table" and tonumber(tbl.retry_after) then
                        retryAfter = tonumber(tbl.retry_after)
                    end
                end
                if not retryAfter and type(res.Headers) == "table" then
                    for hk, hv in pairs(res.Headers) do
                        if type(hk) == "string" and string_lower(hk) == "retry-after" then
                            retryAfter = tonumber(hv)
                            break
                        end
                    end
                end
                local waitSec = math_clamp(retryAfter or 1.5, 0.5, 15.0) + (0.15 + math_random() * 0.45)
                logLine(string_format("Webhook HTTP 429 -> retrying in %.2fs (%d/%d)", waitSec, attempt + 1, maxRetries))
                task_wait(waitSec)
            else
                logLine("Webhook HTTP 429 after retries")
                return false, "429"
            end
        elseif statusCode and (statusCode < 200 or statusCode >= 300) then
            logLine(string_format("Webhook HTTP %d: %s", statusCode, tostring(res.Body or "")))
            return false, "http_" .. tostring(statusCode)
        else
            return true, "ok"
        end
    end
    return false, "failed"
end

--==============================================================================
-- 4. LOW-RAM GUARD & 3D RENDER OFF + GC-FLUSH PULSE
--==============================================================================
local lowRamStarted = false
local gcPulseStarted = false

local STRIP_CLASS_SET = {
    ParticleEmitter = true,
    Beam = true, Trail = true, Fire = true, Smoke = true, Sparkles = true,
    PointLight = true, SpotLight = true, SurfaceLight = true, Highlight = true,
    Decal = true, Texture = true, SurfaceAppearance = true,
    MeshPart = true, SpecialMesh = true,
    Shirt = true, Pants = true, ShirtGraphic = true,
    Sound = true,
    Part = true, WedgePart = true, CornerWedgePart = true, TrussPart = true,
    UnionOperation = true, SpawnLocation = true, Seat = true, VehicleSeat = true,
}

local function stripWorkspaceVisual(inst)
    if not (inst and inst.Parent) then return end
    local cls = inst.ClassName
    if cls == "ParticleEmitter" then
        inst.Enabled = false
        inst.Rate = 0
        pcall(inst.Clear, inst)
    elseif cls == "Beam" or cls == "Trail" or cls == "Fire" or cls == "Smoke" or cls == "Sparkles"
        or cls == "PointLight" or cls == "SpotLight" or cls == "SurfaceLight" or cls == "Highlight" then
        inst.Enabled = false
    elseif cls == "Decal" or cls == "Texture" then
        inst.Texture = ""
        inst.Transparency = 1
    elseif cls == "SurfaceAppearance" then
        task_defer(pcall, _destroy, inst)
    elseif cls == "MeshPart" then
        inst.TextureID = ""
        inst.CastShadow = false
    elseif cls == "SpecialMesh" then
        inst.TextureId = ""
    elseif cls == "Shirt" then
        inst.ShirtTemplate = ""
    elseif cls == "Pants" then
        inst.PantsTemplate = ""
    elseif cls == "ShirtGraphic" then
        inst.Graphic = ""
    elseif cls == "Sound" then
        inst.Volume = 0
        pcall(inst.Stop, inst)
    elseif inst:IsA("BasePart") then
        inst.CastShadow = false
    end
end

local function startLowRamGuard()
    if lowRamStarted or not CONFIG.LowRamMode then return end
    lowRamStarted = true
    pcall(ReplicatedStorage.SetAttribute, ReplicatedStorage, "AssetWarmupOff", true)
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
        local children = Lighting:GetChildren()
        for i = 1, #children do
            local ch = children[i]
            if ch:IsA("PostEffect") then
                ch.Enabled = false
            elseif ch.ClassName == "Atmosphere" then
                ch.Density = 0
            elseif ch.ClassName == "Sky" then
                pcall(_destroy, ch)
            end
        end
    end)
    pcall(function()
        local terrain = Workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            terrain.WaterWaveSize = 0
            terrain.WaterWaveSpeed = 0
            terrain.WaterReflectance = 0
            terrain.WaterTransparency = 1
            pcall(function() terrain.Decoration = false end)
        end
    end)
    pcall(function()
        local sounds = SoundService:GetDescendants()
        for i = 1, #sounds do
            local d = sounds[i]
            if d.ClassName == "Sound" then
                d.Volume = 0
                pcall(d.Stop, d)
            end
        end
    end)
    trackConn(Workspace.DescendantAdded:Connect(function(inst)
        if CONFIG.LowRamMode and STRIP_CLASS_SET[inst.ClassName] then
            pcall(stripWorkspaceVisual, inst)
        end
    end))
    local pgui = LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)
    if pgui then
        trackConn(pgui.DescendantAdded:Connect(function(inst)
            if CONFIG.LowRamMode and inst.ClassName == "ViewportFrame" then
                inst.Visible = false
            end
        end))
        task_spawn(function()
            local desc = pgui:GetDescendants()
            for i = 1, #desc do
                if not alive then break end
                local d = desc[i]
                if d.ClassName == "ViewportFrame" then
                    d.Visible = false
                end
            end
        end)
    end
    task_spawn(function()
        local list = Workspace:GetDescendants()
        for i = 1, #list do
            if not alive then break end
            local inst = list[i]
            if STRIP_CLASS_SET[inst.ClassName] then
                pcall(stripWorkspaceVisual, inst)
            end
            if (i % 500) == 0 then
                task_wait()
            end
        end
    end)
end

local function resolveGuiParent()
    if type(_gethui) == "function" then
        local ok, h = pcall(_gethui)
        if ok and typeof(h) == "Instance" then return h end
    end
    local okC, cg = pcall(function() return CoreGui.Name and CoreGui end)
    if okC and cg then return cg end
    return LocalPlayer:WaitForChild("PlayerGui", 10)
end

local function setBlackoutVisible(show)
    if show then
        if not (blackoutGui and blackoutGui.Parent) then
            local pgui = LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)
            if pgui then
                local bg = Instance_new("ScreenGui")
                bg.Name = "AntPortalT6Blackout"
                bg.ResetOnSpawn = false
                bg.IgnoreGuiInset = true
                bg.DisplayOrder = 9998
                bg:SetAttribute("_AR_PROTECTED_GUI", true)
                bg.Parent = pgui

                local f = Instance_new("Frame")
                f.Name = "Cover"
                f.Size = UDim2_fromScale(1, 1)
                f.Position = UDim2_fromScale(0, 0)
                f.BackgroundColor3 = Color3_fromRGB(8, 10, 15)
                f.BackgroundTransparency = 0
                f.BorderSizePixel = 0
                f.Active = false
                f.Parent = bg
                blackoutGui = bg
            end
        end
        if blackoutGui then blackoutGui.Enabled = true end
    elseif blackoutGui then
        blackoutGui.Enabled = false
    end
end

local function start3dGcPulseLoop()
    if gcPulseStarted then return end
    gcPulseStarted = true
    task_spawn(function()
        while alive do
            if CONFIG.Disable3DRender then
                setBlackoutVisible(true)
                pcall(RunService.Set3dRenderingEnabled, RunService, false)
                local offEnd = os_clock() + math_max(2.0, CONFIG.GcPulseOffSeconds)
                while alive and CONFIG.Disable3DRender and os_clock() < offEnd do
                    task_wait(0.25)
                end
                if alive and CONFIG.Disable3DRender then
                    pcall(RunService.Set3dRenderingEnabled, RunService, true)
                    local maxFrames = math_max(4, math_floor(CONFIG.GcPulseFrames))
                    local deadline = os_clock() + 1.5
                    for _ = 1, maxFrames do
                        if not (alive and CONFIG.Disable3DRender) or os_clock() >= deadline then
                            break
                        end
                        RunService.RenderStepped:Wait()
                    end
                end
            else
                setBlackoutVisible(false)
                pcall(RunService.Set3dRenderingEnabled, RunService, true)
                task_wait(0.35)
            end
        end
    end)
end

--==============================================================================
-- 5. PORTAL INVENTORY INSPECTOR, SCORER & TIER 7 DIFF TRACKER
--==============================================================================
local knownT7Uuids = {}
local t7SnapshotReady = false
local sessionT7Drops = 0
local sessionWins = 0
local sessionLosses = 0
local sessionRuns = 0

local function formatPortalExtra(extra)
    if type(extra) ~= "table" then
        return "Challenge: None | Buff: ? | Debuff: ?"
    end
    local ch = tostring(extra.Challenge or "None")
    local buff = tostring(extra.Buff or "None")
    local debuff = tostring(extra.Debuff or "None")
    local buffRange = ""
    local debuffRange = ""
    if type(extra.ForcedElements) == "table" then
        local br = extra.ForcedElements[buff]
        if type(br) == "table" and br.Min and br.Max then
            buffRange = string_format(" (+%s..+%s%%)", tostring(br.Min), tostring(br.Max))
        end
        local dr = extra.ForcedElements[debuff]
        if type(dr) == "table" and dr.Min and dr.Max then
            debuffRange = string_format(" (%s..%s%%)", tostring(dr.Min), tostring(dr.Max))
        end
    end
    return string_format("Challenge: **%s** | Buff: **%s**%s | Debuff: **%s**%s", ch, buff, buffRange, debuff, debuffRange)
end

local function validateFilterTable(itemTbl, filterTbl)
    if type(filterTbl) ~= "table" then return true end
    for k, v in pairs(filterTbl) do
        if k ~= "Name" then
            if type(v) == "table" then
                if type(itemTbl[k]) ~= "table" or not validateFilterTable(itemTbl[k], v) then
                    return false
                end
            else
                if itemTbl[k] == nil or itemTbl[k] ~= v then
                    return false
                end
            end
        end
    end
    return true
end

local function getAvoidChallengeSet()
    local set = {}
    local list = env.avoidChallenges or env.AvoidChallenges
    if type(list) == "table" then
        for k, v in pairs(list) do
            if type(k) == "string" and v == true then
                set[string_lower(k)] = true
            elseif type(v) == "string" then
                set[string_lower(v)] = true
            end
        end
    end
    return set
end

local function getEquippedElements(prof)
    local elemWeights = {}
    local d = getRawData(prof)
    if not d then return elemWeights end
    local libs = ReplicatedStorage:FindFirstChild("Libs")
    local regApi = safeRequire(libs and libs:FindFirstChild("RegistryAPI"))
    local unitsReg = type(regApi) == "table" and type(regApi.registry) == "table" and regApi.registry.Units or nil
    local sb = d.Slotbar
    if not (type(sb) == "table" and type(unitsReg) == "table") then
        return elemWeights
    end
    for slotIdx = 1, 6 do
        local entry = sb["Slot" .. tostring(slotIdx)]
        if type(entry) == "table" and type(entry.UnitName) == "string" then
            local uReg = unitsReg[entry.UnitName]
            local cfg = type(uReg) == "table" and uReg.configuration or nil
            if type(cfg) == "table" and cfg.UnitType ~= "Farm" and type(cfg.Element) == "string" then
                elemWeights[cfg.Element] = (elemWeights[cfg.Element] or 0) + 1
            end
        end
    end
    return elemWeights
end

local function getInventoryPortalCounts(prof)
    local d = getRawData(prof)
    local inv = d and d.Inventory
    if not (type(inv) == "table" and type(inv.Items) == "table") then
        return 0, 0, nil
    end
    local t6Count, t7Count = 0, 0
    for _, it in pairs(inv.Items) do
        if type(it) == "table" and type(it.Name) == "string" then
            local cnt = math_max(1, tonumber(it.Count) or 1)
            if it.Name == TARGET_T6_NAME then
                t6Count = t6Count + cnt
            elseif it.Name == TARGET_T7_NAME then
                t7Count = t7Count + cnt
            end
        end
    end
    return t6Count, t7Count, inv
end

local function initT7Snapshot(prof)
    local d = getRawData(prof)
    local inv = d and d.Inventory
    if not (type(inv) == "table" and type(inv.Items) == "table") then
        return false
    end
    table_clear(knownT7Uuids)
    local cnt = 0
    for uuid, it in pairs(inv.Items) do
        if type(it) == "table" and it.Name == TARGET_T7_NAME then
            knownT7Uuids[uuid] = true
            cnt = cnt + 1
        end
    end
    t7SnapshotReady = true
    logLine(string_format("T7 snapshot ready: %d existing T7_RuinedAntCavePortal(s) recorded", cnt))
    return true
end

local function scanNewT7Portals(prof)
    local d = getRawData(prof)
    local inv = d and d.Inventory
    if not (type(inv) == "table" and type(inv.Items) == "table") then
        return {}, 0, 0
    end
    if not t7SnapshotReady then
        initT7Snapshot(prof)
        local t6c, t7c = getInventoryPortalCounts(prof)
        return {}, t6c, t7c
    end
    local newList = {}
    local t6Count, t7Count = 0, 0
    for uuid, it in pairs(inv.Items) do
        if type(it) == "table" and type(it.Name) == "string" then
            if it.Name == TARGET_T6_NAME then
                t6Count = t6Count + math_max(1, tonumber(it.Count) or 1)
            elseif it.Name == TARGET_T7_NAME then
                t7Count = t7Count + math_max(1, tonumber(it.Count) or 1)
                if not knownT7Uuids[uuid] then
                    knownT7Uuids[uuid] = true
                    table_insert(newList, {
                        uuid  = uuid,
                        item  = it,
                        extra = type(it.ExtraData) == "table" and it.ExtraData or {},
                    })
                end
            end
        end
    end
    return newList, t6Count, t7Count
end

-- Picks the best T6 portal UUID (STRICTLY NEVER picks T7_RuinedAntCavePortal!)
local function pickBestPortalUUID(prof, filterTbl)
    local d = getRawData(prof)
    local inv = d and d.Inventory
    if not (type(inv) == "table" and type(inv.Items) == "table") then
        return nil, nil, 0
    end

    local avoidSet = getAvoidChallengeSet()
    local eqElems = getEquippedElements(prof)

    local function findInTier(targetItemName, respectAvoid)
        local candidates = {}
        for uuid, it in pairs(inv.Items) do
            if type(it) == "table" and it.Name == targetItemName and it.Name ~= TARGET_T7_NAME then
                local okCount = (tonumber(it.Count) or 1) > 0
                local okLock = (not CONFIG.SkipLocked) or (it.Locked ~= true)
                local okFilter = true
                if type(filterTbl) == "table" then
                    if filterTbl.Name and filterTbl.Name ~= it.Name and filterTbl.Name ~= uuid then
                        okFilter = false
                    elseif not validateFilterTable(it, filterTbl) then
                        okFilter = false
                    end
                end
                if okCount and okLock and okFilter then
                    local extra = type(it.ExtraData) == "table" and it.ExtraData or {}
                    local ch = tostring(extra.Challenge or "None")
                    local isAvoided = avoidSet[string_lower(ch)] == true
                    if (not respectAvoid) or (not isAvoided) then
                        local score = 100 - (CHALLENGE_PENALTY[ch] or 15)
                        if isAvoided then score = score - 500 end
                        if type(extra.Buff) == "string" and (eqElems[extra.Buff] or 0) > 0 then
                            score = score + 20 * eqElems[extra.Buff]
                        end
                        if type(extra.Debuff) == "string" and (eqElems[extra.Debuff] or 0) > 0 then
                            score = score - 25 * eqElems[extra.Debuff]
                        end
                        if it.Locked == true then
                            score = score - 12
                        end
                        table_insert(candidates, {
                            uuid  = uuid,
                            item  = it,
                            extra = extra,
                            score = score,
                            name  = targetItemName,
                        })
                    end
                end
            end
        end
        if #candidates == 0 then return nil, 0 end
        table_sort(candidates, function(a, b)
            if a.score ~= b.score then return a.score > b.score end
            return tostring(a.uuid) < tostring(b.uuid)
        end)
        return candidates[1], #candidates
    end

    local best, count = findInTier(TARGET_T6_NAME, true)
    if best then return best.uuid, best, count end
    best, count = findInTier(TARGET_T6_NAME, false)
    if best then return best.uuid, best, count end

    if CONFIG.AllowLowerTiers then
        for i = 1, #LOWER_TIER_ORDER do
            local tierName = LOWER_TIER_ORDER[i]
            best, count = findInTier(tierName, true)
            if not best then best, count = findInTier(tierName, false) end
            if best then return best.uuid, best, count end
        end
    end

    return nil, nil, 0
end

local function getOwnedCounts(prof)
    local d = getRawData(prof)
    local curMap, itemMap = {}, {}
    if not d then return curMap, itemMap end
    if type(d.Currencies) == "table" then
        for k, v in pairs(d.Currencies) do
            local n = tonumber(v)
            if n then curMap[tostring(k)] = n end
        end
    end
    local inv = d.Inventory
    if type(inv) == "table" and type(inv.Items) == "table" then
        for _, it in pairs(inv.Items) do
            if type(it) == "table" and type(it.Name) == "string" then
                itemMap[it.Name] = (itemMap[it.Name] or 0) + math_max(1, tonumber(it.Count) or 1)
            end
        end
    end
    return curMap, itemMap
end

local function buildBalancesText(prof)
    local curMap, itemMap = getOwnedCounts(prof)
    local lines = {}
    local t7Count = itemMap[TARGET_T7_NAME] or 0
    local t6Count = itemMap[TARGET_T6_NAME] or 0
    table_insert(lines, "T7 Portal: " .. fmtInt(t7Count))
    table_insert(lines, "T6 Portal: " .. fmtInt(t6Count))
    if curMap.Gems ~= nil then
        table_insert(lines, "Gems: " .. fmtInt(curMap.Gems))
    end
    if curMap.Gold ~= nil then
        table_insert(lines, "Gold: " .. fmtInt(curMap.Gold))
    end
    local traitCrystals = itemMap.TraitCrystal or itemMap["Trait Crystal"]
    if traitCrystals and traitCrystals > 0 then
        table_insert(lines, "Trait Crystal: " .. fmtInt(traitCrystals))
    end
    local crystals = itemMap.Crystals
    if crystals and crystals > 0 then
        table_insert(lines, "Crystals: " .. fmtInt(crystals))
    end
    return table_concat(lines, "\n")
end

local function calcRequiredPlayerXp(level)
    local lvl = math_max(0, math_floor(tonumber(level) or 0))
    local libs = ReplicatedStorage:FindFirstChild("Libs")
    local gf = safeRequire(libs and libs:FindFirstChild("GameFunctions"))
    if type(gf) == "table" and type(gf.CalculateEXPFromLevel) == "function" then
        local ok, req = pcall(gf.CalculateEXPFromLevel, gf, lvl)
        if ok and type(req) == "number" and req > 0 then
            return math_floor(req + 0.5)
        end
    end
    return math_floor(((lvl + 1) ^ 2) / 10 + 70 + 0.5)
end

local function buildPlayerText(prof)
    local d = getRawData(prof)
    local lvl = d and tonumber(d.Level) and math_floor(tonumber(d.Level)) or nil
    local curXp = d and tonumber(d.XP) and math_floor(tonumber(d.XP)) or nil
    local namePart = CONFIG.HidePlayer
        and ("||" .. tostring(LocalPlayer.Name) .. "||")
        or tostring(LocalPlayer.Name)
    local reqXp = lvl and calcRequiredPlayerXp(lvl) or nil
    return string_format(
        "%s - %s level [%s/%s XP]",
        namePart,
        lvl and tostring(lvl) or "?",
        curXp and fmtInt(curXp) or "?",
        reqXp and fmtInt(reqXp) or "?"
    )
end

-- Fixed v7525 Traits[1] + Miracle I..IV display mapping!
local function buildEquippedUnitsText(prof)
    local d = getRawData(prof)
    if not d or type(d.Slotbar) ~= "table" then return "No equipped unit data" end
    local sb = d.Slotbar
    local invUnits = (type(d.Inventory) == "table" and type(d.Inventory.Units) == "table") and d.Inventory.Units or nil
    local lines = {}
    for slotIdx = 1, 6 do
        local entry = sb["Slot" .. tostring(slotIdx)] or sb[slotIdx]
        if type(entry) == "table" and type(entry.UnitName) == "string" and entry.UnitName ~= "" then
            local liveRec = (type(entry.UUID) == "string" and invUnits and type(invUnits[entry.UUID]) == "table")
                and invUnits[entry.UUID] or entry
            local lvl = tonumber(liveRec.Level) or tonumber(entry.Level) or 1
            local trait = extractTraitDisplay(liveRec) or extractTraitDisplay(entry)
            local isShiny = (liveRec.Shiny == true or liveRec.IsShiny == true or entry.Shiny == true)
            local label = (isShiny and "★ " or "") .. entry.UnitName
            if trait then
                table_insert(lines, string_format("%s: Lv. %d [%s]", label, math_floor(lvl), trait))
            else
                table_insert(lines, string_format("%s: Lv. %d", label, math_floor(lvl)))
            end
        end
    end
    if #lines == 0 then return "No equipped unit data" end
    return table_concat(lines, "\n")
end

local function readMatchDamageAndKills()
    local dmg, kills = nil, nil
    local ns = LocalPlayer:FindFirstChild("notSavable")
    if ns then
        local dObj = ns:FindFirstChild("damage")
        if dObj and dObj:IsA("ValueBase") and tonumber(dObj.Value) then
            dmg = math_max(0, math_floor(tonumber(dObj.Value)))
        end
        local kObj = ns:FindFirstChild("kills")
        if kObj and kObj:IsA("ValueBase") and tonumber(kObj.Value) then
            kills = math_max(0, math_floor(tonumber(kObj.Value)))
        end
    end
    if dmg == nil or kills == nil then
        local sumD, sumK = 0, 0
        local placedFolder = Workspace:FindFirstChild("UnitsPlaced")
        if placedFolder then
            local list = placedFolder:GetChildren()
            for i = 1, #list do
                local u = list[i]
                local cfg = u:FindFirstChild("configuration")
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
                    local td = cfg and cfg:FindFirstChild("TotalDamage")
                    if td and td:IsA("ValueBase") and tonumber(td.Value) then
                        sumD = sumD + math_max(0, math_floor(tonumber(td.Value)))
                    end
                    local tk = tonumber(u:GetAttribute("Eliminations")) or tonumber(u:GetAttribute("Takedowns")) or 0
                    sumK = sumK + math_max(0, math_floor(tk))
                end
            end
        end
        if dmg == nil then dmg = sumD end
        if kills == nil then kills = sumK end
    end
    return dmg or 0, kills or 0
end

local function getMacroLabel()
    local g = (type(getgenv) == "function" and getgenv()) or _G
    local custom = g and (g.macroName or g.MacroName or g.macro)
    if type(custom) == "string" and custom ~= "" then
        return custom
    end
    return "manual"
end

local function buildPoloskaMatchEmbed(opts)
    opts = opts or {}
    local prof = opts.prof or getLocalProfile()
    local fields = {}

    local balText = buildBalancesText(prof)
    if balText ~= "" then
        table_insert(fields, { name = "Balances", value = truncateField(balText, 1024), inline = false })
    end

    local rewText = (type(opts.rewardsText) == "string" and opts.rewardsText ~= "")
        and opts.rewardsText or "No rewards reported"
    table_insert(fields, { name = "Rewards", value = truncateField(rewText, 1024), inline = false })

    local dropsText = (type(opts.dropsText) == "string" and opts.dropsText ~= "")
        and opts.dropsText or "None"
    table_insert(fields, { name = "Units / Equipment", value = truncateField(dropsText, 1024), inline = false })

    if type(opts.statsText) == "string" and opts.statsText ~= "" then
        table_insert(fields, { name = "Match stats", value = truncateField(opts.statsText, 1024), inline = false })
    end

    table_insert(fields, { name = "Player", value = truncateField(buildPlayerText(prof), 1024), inline = false })

    local unitsText = buildEquippedUnitsText(prof)
    if unitsText ~= "" then
        table_insert(fields, { name = "Units", value = truncateField(unitsText, 1024), inline = false })
    end

    return {
        title       = opts.title or "VICTORY - Anime Reborn",
        description = opts.description or "**Ruined Ant Cave** - T6 Portal - Challenge: None",
        color       = opts.color or 0x57F287,
        fields      = fields,
        footer      = { text = "PoloskaHub" },
    }
end

local function sendTier7DropWebhookSync(newT7List, dropCount, meta)
    if not CONFIG.WebhookOnTier7 then return false end
    meta = meta or {}
    local prof = meta.prof or getLocalProfile()
    local _, t7Count = getInventoryPortalCounts(prof)

    local dropLines = {}
    if type(newT7List) == "table" and #newT7List > 0 then
        for i = 1, #newT7List do
            table_insert(dropLines, "**Portal: T7 Ruined Ant Cave Portal**\n" .. formatPortalExtra(newT7List[i].extra))
        end
    else
        local actualDrops = math_max(tonumber(dropCount) or 1, 1)
        table_insert(dropLines, string_format("**Portal: T7 Ruined Ant Cave Portal x%d**", actualDrops))
    end
    if type(meta.dropsText) == "string" and meta.dropsText ~= "" and meta.dropsText ~= "None" then
        table_insert(dropLines, meta.dropsText)
    end

    local ping, allowedMentions = getPingText()
    local actualDrops = math_max(tonumber(dropCount) or 0, type(newT7List) == "table" and #newT7List or 0, 1)
    local contentText = (ping ~= "")
        and string_format("%s **TIER 7 PORTAL DROPPED (+%d)** (Total T7: **%d**)", ping, actualDrops, t7Count)
        or nil

    local embed = buildPoloskaMatchEmbed({
        prof        = prof,
        title       = meta.title or "TIER 7 DROP! - Anime Reborn",
        description = meta.description or "**Ruined Ant Cave** - T6 Portal",
        color       = 16766720,
        rewardsText = (type(meta.rewardsText) == "string" and meta.rewardsText ~= "")
            and meta.rewardsText
            or string_format("**+%d T7 Ruined Ant Cave Portal [%s]**", actualDrops, fmtInt(t7Count)),
        dropsText   = table_concat(dropLines, "\n"),
        statsText   = meta.statsText,
    })

    local ok, reason = sendDiscordWebhookSync(embed, contentText, true, allowedMentions)
    logLine("Tier 7 Discord webhook -> " .. (ok and "SENT!" or ("FAILED: " .. tostring(reason))))
    return ok
end

--==============================================================================
-- 6. UNIFIED MIDNIGHT SLATE DRAGGABLE HUD
--==============================================================================
local function updateHud(statusText, detailText)
    if hudRefs.status and statusText then
        setProp(hudRefs.status, "Text", tostring(statusText))
    end
    if hudRefs.detail and detailText then
        setProp(hudRefs.detail, "Text", tostring(detailText))
    end
end

local function buildHud(modeLabel)
    local parentGui = resolveGuiParent()
    if not parentGui then return end

    local old = parentGui:FindFirstChild("AntPortalT6HUD")
    if old then pcall(_destroy, old) end

    local sg = Instance_new("ScreenGui")
    sg.Name = "AntPortalT6HUD"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 10000
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg:SetAttribute("_AR_PROTECTED_GUI", true)
    sg.Parent = parentGui
    hudGui = sg

    local main = Instance_new("Frame")
    main.Name = "Main"
    main.Size = UDim2_fromOffset(316, 134)
    main.Position = UDim2_new(0, 14, 0, 68)
    main.BackgroundColor3 = Color3_fromRGB(13, 16, 24)
    main.BackgroundTransparency = 0.04
    main.BorderSizePixel = 0
    main.Active = true
    main.Parent = sg

    local corner = Instance_new("UICorner")
    corner.CornerRadius = UDim_new(0, 10)
    corner.Parent = main

    local stroke = Instance_new("UIStroke")
    stroke.Color = Color3_fromRGB(56, 189, 248)
    stroke.Thickness = 1.3
    stroke.Parent = main

    local header = Instance_new("Frame")
    header.Size = UDim2_new(1, 0, 0, 28)
    header.BackgroundColor3 = Color3_fromRGB(20, 25, 38)
    header.BorderSizePixel = 0
    header.Parent = main
    local hCorner = Instance_new("UICorner")
    hCorner.CornerRadius = UDim_new(0, 10)
    hCorner.Parent = header

    local title = Instance_new("TextLabel")
    title.Size = UDim2_new(1, -38, 1, 0)
    title.Position = UDim2_fromOffset(10, 0)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 12
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = Color3_fromRGB(241, 245, 249)
    title.Text = "ANT T6 LOOPER [" .. tostring(modeLabel) .. "]"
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
    body.Size = UDim2_new(1, -16, 1, -32)
    body.Position = UDim2_fromOffset(8, 30)
    body.BackgroundTransparency = 1
    body.Parent = main

    local statusLbl = Instance_new("TextLabel")
    statusLbl.Size = UDim2_new(1, 0, 0, 18)
    statusLbl.BackgroundTransparency = 1
    statusLbl.Font = Enum.Font.GothamSemibold
    statusLbl.TextSize = 11
    statusLbl.TextXAlignment = Enum.TextXAlignment.Left
    statusLbl.TextColor3 = Color3_fromRGB(74, 222, 128)
    statusLbl.Text = "Initializing..."
    statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
    statusLbl.Parent = body

    local detailLbl = Instance_new("TextLabel")
    detailLbl.Size = UDim2_new(1, 0, 0, 48)
    detailLbl.Position = UDim2_fromOffset(0, 19)
    detailLbl.BackgroundTransparency = 1
    detailLbl.Font = Enum.Font.Code
    detailLbl.TextSize = 11
    detailLbl.TextXAlignment = Enum.TextXAlignment.Left
    detailLbl.TextYAlignment = Enum.TextYAlignment.Top
    detailLbl.TextWrapped = true
    detailLbl.TextColor3 = Color3_fromRGB(203, 213, 225)
    detailLbl.Text = "Waiting for profile..."
    detailLbl.Parent = body

    local btnRow = Instance_new("Frame")
    btnRow.Size = UDim2_new(1, 0, 0, 24)
    btnRow.Position = UDim2_new(0, 0, 1, -26)
    btnRow.BackgroundTransparency = 1
    btnRow.Parent = body

    local function makeBtn(text, posScale, sizeScale, bgCol)
        local b = Instance_new("TextButton")
        b.Size = UDim2_new(sizeScale, -4, 1, 0)
        b.Position = UDim2_new(posScale, 2, 0, 0)
        b.BackgroundColor3 = bgCol
        b.BorderSizePixel = 0
        b.Font = Enum.Font.GothamBold
        b.TextSize = 10
        b.TextColor3 = Color3_fromRGB(241, 245, 249)
        b.Text = text
        b.Parent = btnRow
        local btnCorner = Instance_new("UICorner")
        btnCorner.CornerRadius = UDim_new(0, 6)
        btnCorner.Parent = b
        return b
    end

    local toggleBtn = makeBtn("RUNNING", 0.00, 0.27, Color3_fromRGB(22, 163, 74))
    local renderBtn = makeBtn(
        CONFIG.Disable3DRender and "3D: OFF" or "3D: ON",
        0.27,
        0.25,
        CONFIG.Disable3DRender and Color3_fromRGB(88, 62, 168) or Color3_fromRGB(14, 116, 144)
    )
    local testWhBtn = makeBtn("TEST WH", 0.52, 0.26, Color3_fromRGB(180, 83, 9))
    local stopBtn   = makeBtn("STOP", 0.78, 0.22, Color3_fromRGB(185, 28, 28))

    hudRefs.status = statusLbl
    hudRefs.detail = detailLbl
    hudRefs.toggle = toggleBtn
    hudRefs.render = renderBtn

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
            local delta = inp.Position - dragStart
            main.Position = UDim2_new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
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
        main.Size = collapsed and UDim2_fromOffset(316, 28) or UDim2_fromOffset(316, 134)
        minBtn.Text = collapsed and "+" or "-"
    end))

    trackConn(toggleBtn.Activated:Connect(function()
        CONFIG.Enabled = not CONFIG.Enabled
        setProp(toggleBtn, "Text", CONFIG.Enabled and "RUNNING" or "PAUSED")
        setProp(toggleBtn, "BackgroundColor3", CONFIG.Enabled and Color3_fromRGB(22, 163, 74) or Color3_fromRGB(180, 83, 9))
        logLine(CONFIG.Enabled and "Resumed by user" or "Paused by user")
    end))

    trackConn(renderBtn.Activated:Connect(function()
        CONFIG.Disable3DRender = not CONFIG.Disable3DRender
        if CONFIG.Disable3DRender then
            CONFIG.LowRamMode = true
            startLowRamGuard()
            setBlackoutVisible(true)
        else
            setBlackoutVisible(false)
        end
        pcall(RunService.Set3dRenderingEnabled, RunService, not CONFIG.Disable3DRender)
        setProp(renderBtn, "Text", CONFIG.Disable3DRender and "3D: OFF" or "3D: ON")
        setProp(renderBtn, "BackgroundColor3", CONFIG.Disable3DRender and Color3_fromRGB(88, 62, 168) or Color3_fromRGB(14, 116, 144))
        logLine(CONFIG.Disable3DRender and "3D render OFF (blackout + GC pulse)" or "3D render ON")
    end))

    trackConn(testWhBtn.Activated:Connect(function()
        if not getWebhookUrl(false) then
            updateHud("No getgenv().webhook set!", nil)
            logLine("Test webhook failed: getgenv().webhook is not set")
            return
        end
        testWhBtn.Text = "SENDING..."
        task_spawn(function()
            local prof = getLocalProfile()
            local testFields = {
                { name = "Balances", value = truncateField(buildBalancesText(prof), 1024), inline = false },
                { name = "Player",   value = truncateField(buildPlayerText(prof), 1024),   inline = false },
                { name = "Units",    value = truncateField(buildEquippedUnitsText(prof), 1024), inline = false },
            }
            local ok, reason = sendDiscordWebhookSync({
                title       = "Webhook test - Anime Reborn",
                description = "Connection successful. Victory results and Tier 7 / Shiny drop alerts are enabled.",
                color       = 0x57F287,
                fields      = testFields,
                footer      = { text = "PoloskaHub" },
            }, nil, false)
            if alive and testWhBtn and testWhBtn.Parent then
                testWhBtn.Text = ok and "SENT OK!" or "FAILED!"
                task_delay(2.0, function()
                    if alive and testWhBtn and testWhBtn.Parent then
                        testWhBtn.Text = "TEST WH"
                    end
                end)
            end
            logLine("Test webhook result: " .. (ok and "OK" or tostring(reason)))
        end)
    end))

    trackConn(stopBtn.Activated:Connect(function()
        logLine("Stopped & unloaded by user")
        cleanup()
    end))

    trackConn(UserInputService.InputBegan:Connect(function(inp, gp)
        if gp then return end
        if inp.KeyCode == Enum.KeyCode.Insert then
            sg.Enabled = not sg.Enabled
        elseif inp.KeyCode == Enum.KeyCode.End then
            cleanup()
        end
    end))
end

--==============================================================================
-- 7. LOBBY MODE — AUTO OPEN & START T6 RUINED ANT CAVE PORTAL
--==============================================================================
local function findMyOpenPortal()
    local portalsFolder = Workspace:FindFirstChild("Portals")
    if not portalsFolder then return nil end
    local children = portalsFolder:GetChildren()
    for i = 1, #children do
        local p = children[i]
        if p:GetAttribute("Host") == LocalPlayer.UserId then
            return p
        end
    end
    local attrName = LocalPlayer:GetAttribute("Portal")
    if type(attrName) == "string" and attrName ~= "" then
        local found = portalsFolder:FindFirstChild(attrName)
        if found then return found end
    end
    return nil
end

local function runLobbyLoop()
    buildHud("LOBBY")
    updateHud("Loading profile...", "Waiting for DataAccessAPIClient")
    logLine("Lobby mode active (PlaceId=" .. tostring(game.PlaceId) .. ")")

    local events = ReplicatedStorage:WaitForChild("Events", 25)
    local uiComm = events and events:WaitForChild("UiCommunication", 20)
    if not (uiComm and uiComm.ClassName == "RemoteEvent") then
        updateHud("ERROR: UiCommunication missing", "Cannot open portal in Lobby")
        logLine("ABORT: ReplicatedStorage.Events.UiCommunication not found")
        return
    end

    local prof = waitForProfileAndItems(25)
    if not prof then
        updateHud("ERROR: Profile failed to load", "Retrying in loop...")
        logLine("WARN: Profile not ready within 25s")
    else
        initT7Snapshot(prof)
    end

    local libs = ReplicatedStorage:FindFirstChild("Libs")
    local regApi = safeRequire(libs and libs:FindFirstChild("RegistryAPI"))
    local itemsReg = type(regApi) == "table" and type(regApi.registry) == "table" and regApi.registry.Items or nil

    local notifiedEmpty = false
    local lastOpenAttempt = 0
    local startAttempts = 0

    while alive do
        if not CONFIG.Enabled then
            updateHud("PAUSED", "Press RUNNING to open next T6 portal")
            task_wait(0.5)
            continue
        end

        prof = prof or getLocalProfile()
        if not prof then
            task_wait(0.5)
            continue
        end
        if not t7SnapshotReady then
            initT7Snapshot(prof)
        end

        local t6Count, t7Count = getInventoryPortalCounts(prof)

        local openPortal = findMyOpenPortal()
        if openPortal then
            local pName = openPortal.Name
            startAttempts = startAttempts + 1
            updateHud(
                "Starting open portal...",
                string_format("Portal: %s (try #%d)\nT6 Left: %d | T7 Owned: %d", pName, startAttempts, t6Count, t7Count)
            )
            logLine(string_format("Firing Portal/StartGame for %s (attempt %d)", pName, startAttempts))
            pcall(uiComm.FireServer, uiComm, "Portal/StartGame", pName)

            local waitEnd = os_clock() + 6.0
            while alive and CONFIG.Enabled and os_clock() < waitEnd do
                if not findMyOpenPortal() then
                    break
                end
                task_wait(0.35)
            end

            if alive and startAttempts >= 4 and findMyOpenPortal() == openPortal then
                logLine("Portal start stuck after 4 tries -> leaving & reopening")
                pcall(uiComm.FireServer, uiComm, "Portal/Leave", pName)
                startAttempts = 0
                task_wait(1.5)
            end
            continue
        end

        startAttempts = 0

        local bestUuid, bestInfo = pickBestPortalUUID(prof, nil)
        if not bestUuid then
            updateHud(
                "NO T6 PORTALS LEFT",
                string_format("T6: %d | T7 Owned: %d\nWaiting for T6 portal in inventory...", t6Count, t7Count)
            )
            if not notifiedEmpty then
                notifiedEmpty = true
                logLine(string_format("No %s available in Inventory.Items (T7 owned: %d)", TARGET_T6_NAME, t7Count))
            end
            task_wait(3.0)
            continue
        end

        notifiedEmpty = false

        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then
            updateHud("Waiting for Character...", "Spawning in Lobby")
            task_wait(0.5)
            continue
        end

        if os_clock() - lastOpenAttempt < 2.0 then
            task_wait(0.3)
            continue
        end
        lastOpenAttempt = os_clock()

        local spawnOffset = CFrame_new(0, 5, -5)
        local itemEntry = itemsReg and itemsReg[bestInfo.name]
        if type(itemEntry) == "table" and type(itemEntry.configuration) == "table" and typeof(itemEntry.configuration.SpawnOffset) == "CFrame" then
            spawnOffset = itemEntry.configuration.SpawnOffset
        end
        local spawnCF = hrp.CFrame * spawnOffset

        local chStr = tostring(bestInfo.extra and bestInfo.extra.Challenge or "None")
        local buffStr = tostring(bestInfo.extra and bestInfo.extra.Buff or "-")
        local debuffStr = tostring(bestInfo.extra and bestInfo.extra.Debuff or "-")

        updateHud(
            "Opening " .. bestInfo.name,
            string_format("Challenge: %s | +%s / -%s\nT6 Left: %d | T7 Owned: %d", chStr, buffStr, debuffStr, t6Count, t7Count)
        )
        logLine(string_format(
            "Opening %s (uuid=%s, challenge=%s, buff=%s, debuff=%s, onlyFriends=%s)",
            bestInfo.name, tostring(bestUuid), chStr, buffStr, debuffStr, tostring(CONFIG.OnlyFriends)
        ))

        pcall(uiComm.FireServer, uiComm, "Portal/OpenPortal", bestUuid, spawnCF, CONFIG.OnlyFriends == true)

        local appeared = nil
        local waitEnd = os_clock() + 8.0
        while alive and os_clock() < waitEnd do
            appeared = findMyOpenPortal()
            if appeared then break end
            task_wait(0.2)
        end

        if appeared then
            task_wait(0.35)
            logLine("Portal spawned: " .. appeared.Name .. " -> firing Portal/StartGame")
            pcall(uiComm.FireServer, uiComm, "Portal/StartGame", appeared.Name)
            task_wait(2.5)
        else
            logLine("Portal did not appear within 8s -> retrying")
            task_wait(1.5)
        end
    end
end

--==============================================================================
-- 8. MATCH MODE — AUTO-START + VICTORY & TIER 7 WEBHOOK + NEXT T6 PORTAL LOOPER
--==============================================================================
local ITEM_DISPLAY_FALLBACK = {
    ["T1_RuinedAntCavePortal"] = "T1 Ruined Ant Cave Portal",
    ["T2_RuinedAntCavePortal"] = "T2 Ruined Ant Cave Portal",
    ["T3_RuinedAntCavePortal"] = "T3 Ruined Ant Cave Portal",
    ["T4_RuinedAntCavePortal"] = "T4 Ruined Ant Cave Portal",
    ["T5_RuinedAntCavePortal"] = "T5 Ruined Ant Cave Portal",
    ["T6_RuinedAntCavePortal"] = "T6 Ruined Ant Cave Portal",
    ["T7_RuinedAntCavePortal"] = "T7 Ruined Ant Cave Portal",
    ["OrangeStar"]             = "Orange Star",
    ["BlueStar"]               = "Blue Star",
    ["GreenStar"]              = "Green Star",
    ["PurpleStar"]             = "Purple Star",
    ["RedStar"]                = "Red Star",
    ["DreamKey"]               = "Dream Key",
    ["TraitCrystal"]           = "Trait Crystal",
}

local function formatItemDisplayName(itemKey)
    local keyStr = tostring(itemKey or "")
    local libs = ReplicatedStorage:FindFirstChild("Libs")
    local regApi = safeRequire(libs and libs:FindFirstChild("RegistryAPI"))
    local itemsReg = type(regApi) == "table" and type(regApi.registry) == "table" and regApi.registry.Items or nil
    if type(itemsReg) == "table" then
        local entry = itemsReg[keyStr]
        local disp = type(entry) == "table" and type(entry.configuration) == "table" and entry.configuration.DisplayName
        if type(disp) == "string" and disp ~= "" then
            return disp
        end
    end
    return ITEM_DISPLAY_FALLBACK[keyStr] or keyStr
end

local function formatPortalDisplayName(portalKey)
    local keyStr = tostring(portalKey or "")
    if keyStr == "" then return "Ruined Ant Cave Portal" end
    local libs = ReplicatedStorage:FindFirstChild("Libs")
    local regApi = safeRequire(libs and libs:FindFirstChild("RegistryAPI"))
    local portalsReg = type(regApi) == "table" and type(regApi.registry) == "table" and regApi.registry.Portals or nil
    if type(portalsReg) == "table" then
        local entry = portalsReg[keyStr]
        local cfg = type(entry) == "table" and entry.configuration or nil
        if type(cfg) == "table" then
            local tier = tonumber(cfg.Tier)
            local disp = tostring(cfg.DisplayName or keyStr)
            if tier then
                return string_format("T%d %s", tier, disp)
            end
            return disp
        end
    end
    return formatItemDisplayName(keyStr)
end

-- Fixed v7525 Traits[1] + Miracle I..IV display mapping on dropped units!
local function parseEndGameRewards(rewards, starRewards, unitDrops, xpGain, prof)
    local dropLines = {}
    local t7RewardCount = 0
    local beruDrops = {}
    local shinyDrops = {}

    local curMap, itemMap = getOwnedCounts(prof)
    local d = getRawData(prof)
    local invUnits = (d and type(d.Inventory) == "table" and type(d.Inventory.Units) == "table") and d.Inventory.Units or nil

    local resolvedUnitCount = {}
    if type(unitDrops) == "table" then
        for i = 1, #unitDrops do
            local u = unitDrops[i]
            local uName, isShiny, traitStr = nil, false, nil
            if type(u) == "string" then
                local rec = invUnits and invUnits[u]
                if type(rec) == "table" then
                    uName = tostring(rec.UnitName or rec.Name or u)
                    isShiny = (rec.Shiny == true or rec.IsShiny == true)
                    traitStr = extractTraitDisplay(rec)
                else
                    uName = u
                end
            elseif type(u) == "table" then
                uName = tostring(u.UnitName or u.Name or "")
                isShiny = (u.Shiny == true or u.IsShiny == true)
                traitStr = extractTraitDisplay(u)
                if type(u.UUID) == "string" and invUnits and type(invUnits[u.UUID]) == "table" then
                    local rec = invUnits[u.UUID]
                    if uName == "" then uName = tostring(rec.UnitName or rec.Name or u.UUID) end
                    if not isShiny then isShiny = (rec.Shiny == true or rec.IsShiny == true) end
                    if not traitStr then traitStr = extractTraitDisplay(rec) end
                end
            end
            if uName and uName ~= "" then
                resolvedUnitCount[uName] = (resolvedUnitCount[uName] or 0) + 1
                local suffix = traitStr and (" [" .. traitStr .. "]") or ""
                if isShiny then
                    table_insert(shinyDrops, "SHINY " .. uName .. suffix)
                    table_insert(dropLines, "**SHINY Unit: " .. uName .. suffix .. "**")
                else
                    table_insert(dropLines, "Unit: " .. uName .. suffix)
                end
                if string_find(string_lower(uName), "beru", 1, true) then
                    table_insert(beruDrops, isShiny and ("SHINY " .. uName .. suffix) or (uName .. suffix))
                end
            end
        end
    end

    local currencyTotals = {}
    local itemTotals = {}
    local extraRewardLines = {}

    local function collectPool(pool)
        if type(pool) ~= "table" then return end
        for cat, tbl in pairs(pool) do
            if type(tbl) == "table" and (cat == "Currencies" or cat == "Items" or cat == "Units" or cat == "ShinyUnits") then
                for k, v in pairs(tbl) do
                    local keyStr = tostring(k)
                    if cat == "Items" then
                        local cnt = (type(v) == "number" and v > 0) and v
                            or (type(v) == "table" and math_max(1, tonumber(v.Count or v.Amount) or 1))
                            or 0
                        if cnt > 0 then
                            if keyStr == TARGET_T7_NAME then
                                t7RewardCount = t7RewardCount + cnt
                            end
                            itemTotals[keyStr] = (itemTotals[keyStr] or 0) + cnt
                        elseif type(v) == "string" and v ~= "" then
                            table_insert(extraRewardLines, v)
                        end
                    elseif cat == "Currencies" then
                        local cnt = tonumber(v)
                        if cnt and cnt > 0 then
                            currencyTotals[keyStr] = (currencyTotals[keyStr] or 0) + cnt
                        end
                    elseif cat == "ShinyUnits" then
                        local cnt = (type(v) == "number" and v > 0) and v or 1
                        local rem = cnt
                        if resolvedUnitCount[keyStr] and resolvedUnitCount[keyStr] > 0 then
                            local used = math_min(rem, resolvedUnitCount[keyStr])
                            resolvedUnitCount[keyStr] = resolvedUnitCount[keyStr] - used
                            rem = rem - used
                        end
                        if rem > 0 then
                            table_insert(shinyDrops, "SHINY " .. keyStr)
                            local mult = rem > 1 and (" x" .. fmtInt(rem)) or ""
                            table_insert(dropLines, "**SHINY Unit: " .. keyStr .. mult .. "**")
                            if string_find(string_lower(keyStr), "beru", 1, true) then
                                table_insert(beruDrops, "SHINY " .. keyStr)
                            end
                        end
                    elseif cat == "Units" then
                        local cnt = (type(v) == "number" and v > 0) and v or ((type(v) == "string") and 1 or 0)
                        local uKey = (type(v) == "string") and v or keyStr
                        if resolvedUnitCount[uKey] and resolvedUnitCount[uKey] > 0 then
                            local used = math_min(cnt, resolvedUnitCount[uKey])
                            resolvedUnitCount[uKey] = resolvedUnitCount[uKey] - used
                            cnt = cnt - used
                        end
                        if cnt > 0 then
                            local mult = cnt > 1 and (" x" .. fmtInt(cnt)) or ""
                            table_insert(dropLines, "Unit: " .. uKey .. mult)
                            if string_find(string_lower(uKey), "beru", 1, true) then
                                table_insert(beruDrops, uKey)
                            end
                        end
                    end
                end
            end
        end
    end

    collectPool(rewards)
    collectPool(starRewards)

    local rewardLines = {}
    local curOrder = { "Gems", "Gold" }
    local seenCur = {}
    local function pushCurrency(k)
        local amt = currencyTotals[k]
        if not amt or amt <= 0 or seenCur[k] then return end
        seenCur[k] = true
        local owned = curMap[k]
        local suffix = owned and (" **[" .. fmtInt(owned) .. "]**") or ""
        table_insert(rewardLines, string_format("+%s %s%s", fmtInt(amt), k, suffix))
    end
    for i = 1, #curOrder do pushCurrency(curOrder[i]) end
    local restCur = {}
    for k in pairs(currencyTotals) do
        if not seenCur[k] then table_insert(restCur, k) end
    end
    table_sort(restCur)
    for i = 1, #restCur do pushCurrency(restCur[i]) end

    local xpNum = math_floor(tonumber(xpGain) or 0)
    if xpNum > 0 then
        table_insert(rewardLines, string_format("+%s Player EXP", fmtInt(xpNum)))
    end

    local itemPriority = {
        [TARGET_T7_NAME] = 1,
        [TARGET_T6_NAME] = 2,
        ["DreamKey"]     = 3,
        ["TraitCrystal"] = 4,
    }
    local itKeys = {}
    for k in pairs(itemTotals) do table_insert(itKeys, k) end
    table_sort(itKeys, function(a, b)
        local pa = itemPriority[a] or 50
        local pb = itemPriority[b] or 50
        if pa ~= pb then return pa < pb end
        return a < b
    end)
    for i = 1, #itKeys do
        local k = itKeys[i]
        local disp = formatItemDisplayName(k)
        local owned = itemMap[k] or itemMap[disp]
        local suffix = owned and (" **[" .. fmtInt(owned) .. "]**") or ""
        if k == TARGET_T7_NAME or k == "DreamKey" then
            table_insert(rewardLines, string_format("**+%s %s**%s", fmtInt(itemTotals[k]), disp, suffix))
        else
            table_insert(rewardLines, string_format("+%s %s%s", fmtInt(itemTotals[k]), disp, suffix))
        end
    end
    for i = 1, #extraRewardLines do
        table_insert(rewardLines, extraRewardLines[i])
    end

    local rewardsText = (#rewardLines > 0) and table_concat(rewardLines, "\n") or "No rewards reported"
    local dropsText = (#dropLines > 0) and table_concat(dropLines, "\n") or "None"
    return rewardsText, dropsText, t7RewardCount, beruDrops, shinyDrops
end

local function hideQuickItemInventoryUI()
    pcall(function()
        local pgui = LocalPlayer:FindFirstChild("PlayerGui")
        local shortGui = pgui and pgui:FindFirstChild("ItemInventoryShort")
        local frame = shortGui and shortGui:FindFirstChild("ItemInventory")
        if frame and frame:IsA("GuiObject") then
            frame.Visible = false
        end
    end)
end

local function runMatchLoop()
    buildHud("MATCH")
    updateHud("Match loading...", "Macro-safe mode (no unit interference)")
    logLine("Match mode active (PlaceId=" .. tostring(game.PlaceId) .. ")")

    local events = ReplicatedStorage:WaitForChild("Events", 25)
    local packets = safeRequire(ReplicatedStorage:WaitForChild("Packets", 15))
    local gameStore = safeRequire(ReplicatedStorage:WaitForChild("GameStore", 15))

    local voteEvent    = events and events:WaitForChild("VoteEvent", 15)
    local endGameEvent = events and events:WaitForChild("EndGame", 15)
    local chooseEvent  = events and events:WaitForChild("ChooseItem", 15)
    local lobbyTpEvent = events and events:WaitForChild("LobbyTeleport", 15)

    local function gsGet(key, fallback)
        if gameStore and type(gameStore.get) == "function" then
            local ok, val = pcall(gameStore.get, key)
            if ok and val ~= nil then return val end
        end
        return fallback
    end

    local prof = waitForProfileAndItems(20)
    if prof then
        initT7Snapshot(prof)
    end

    local runHandled = false
    local runFinishedAt = 0
    local runStartAt = os_clock()
    local endGameWebhookBusy = false
    local stopTriggeredByT7 = false
    local nextVotedForRun = false
    local chooseHandledForRun = false
    local choosePickedAt = 0
    local chooseInProgress = false
    local sawGameFinishedTrue = false
    local lastStartVoteAt = 0
    local lastLobbyTpAt = 0
    local highestWaveSeen = 0

    local function resetRunState(reason)
        runHandled = false
        runFinishedAt = 0
        runStartAt = os_clock()
        nextVotedForRun = false
        chooseHandledForRun = false
        choosePickedAt = 0
        chooseInProgress = false
        sawGameFinishedTrue = false
        highestWaveSeen = 0
        logLine("New portal run detected (" .. tostring(reason) .. ") -> state reset")
    end

    local function requestLobbyReturn(reason)
        if not (lobbyTpEvent and lobbyTpEvent.ClassName == "RemoteEvent") then return false end
        if os_clock() - lastLobbyTpAt < 6.0 then return false end
        lastLobbyTpAt = os_clock()
        logLine("Teleporting to Lobby (" .. tostring(reason) .. ")")
        updateHud("Returning to Lobby...", tostring(reason))
        pcall(lobbyTpEvent.FireServer, lobbyTpEvent, "request")
        return true
    end

    if chooseEvent and chooseEvent.ClassName == "RemoteEvent" then
        trackConn(chooseEvent.OnClientEvent:Connect(function(filterTable, opts)
            if not alive then return end
            if type(opts) == "table" and opts.Close == true then return end
            if not CONFIG.Enabled then
                logLine("ChooseItem received while PAUSED -> letting user pick manually")
                return
            end
            if chooseInProgress then return end
            chooseInProgress = true

            task_spawn(function()
                local okCh, errCh = pcall(function()
                    local wEnd = os_clock() + 8.0
                    while alive and endGameWebhookBusy and os_clock() < wEnd do
                        task_wait(0.1)
                    end
                    if not alive then return end

                    task_wait(0.35)
                    if not (alive and CONFIG.Enabled) then return end

                    if stopTriggeredByT7 then
                        logLine("ChooseItem cancelled: StopOnTier7 is active")
                        pcall(chooseEvent.FireServer, chooseEvent, nil, "Cancel")
                        hideQuickItemInventoryUI()
                        if CONFIG.LobbyOnStop then
                            task_wait(0.4)
                            requestLobbyReturn("Tier 7 dropped (LobbyOnStop)")
                        end
                        return
                    end

                    local p = getLocalProfile()
                    local bestUuid, bestInfo, t6Avail = pickBestPortalUUID(p, filterTable)
                    if bestUuid then
                        chooseHandledForRun = true
                        choosePickedAt = os_clock()
                        local ch = tostring(bestInfo.extra and bestInfo.extra.Challenge or "None")
                        local bf = tostring(bestInfo.extra and bestInfo.extra.Buff or "-")
                        local db = tostring(bestInfo.extra and bestInfo.extra.Debuff or "-")
                        logLine(string_format(
                            "ChooseItem -> picked %s (uuid=%s, challenge=%s, +%s/-%s, pool=%d)",
                            bestInfo.name, tostring(bestUuid), ch, bf, db, t6Avail
                        ))
                        updateHud(
                            "Selected Next T6 Portal!",
                            string_format("Challenge: %s (+%s / -%s)\nWaiting for next portal to start...", ch, bf, db)
                        )
                        pcall(chooseEvent.FireServer, chooseEvent, bestUuid)
                        task_delay(0.25, hideQuickItemInventoryUI)
                    else
                        logLine("ChooseItem -> NO T6_RuinedAntCavePortal left! Cancelling picker & returning to Lobby")
                        updateHud("NO T6 PORTALS LEFT", "Cancelled Next Portal -> Lobby")
                        pcall(chooseEvent.FireServer, chooseEvent, nil, "Cancel")
                        task_delay(0.25, hideQuickItemInventoryUI)
                        task_delay(1.0, function()
                            if alive and CONFIG.Enabled then
                                requestLobbyReturn("Out of T6 portals")
                            end
                        end)
                    end
                end)
                chooseInProgress = false
                if not okCh then
                    logLine("ChooseItem handler error: " .. tostring(errCh))
                end
            end)
        end))
    end

    if endGameEvent and endGameEvent.ClassName == "RemoteEvent" then
        trackConn(endGameEvent.OnClientEvent:Connect(function(won, elapsed, stars, rewards, starRewards, xp, unitDrops)
            if not alive or runHandled then return end
            runHandled = true
            runFinishedAt = os_clock()
            endGameWebhookBusy = true
            sessionRuns = sessionRuns + 1
            if won then
                sessionWins = sessionWins + 1
            else
                sessionLosses = sessionLosses + 1
            end

            local waveNow = tonumber(gsGet("CurrentWave", highestWaveSeen)) or highestWaveSeen
            local maxWaves = tonumber(gsGet("MaxWaves", 15)) or 15
            local baseHp = tonumber(gsGet("BaseHP", 0)) or 0
            local baseMaxHp = tonumber(gsGet("BaseMaxHP", 3)) or 3
            local durSec = tonumber(elapsed) or (os_clock() - runStartAt)
            local portalName = tostring(gsGet("PortalName", TARGET_T6_NAME))
            local portalLabel = formatPortalDisplayName(portalName)
            local mapName = tostring(gsGet("MapName", "Ant Cave (Ruined)"))
            local challengeStr = tostring(gsGet("CurrentChallenges", ""))
            if challengeStr == "" then challengeStr = "None" end
            local starCount = tonumber(stars) or 0
            local xpGain = tonumber(xp) or 0
            local isWin = (won == true)
            local matchDmg, matchKills = readMatchDamageAndKills()

            logLine(string_format(
                "EndGame: %s | %s | W%d/%d | %s | DMG %s | Kills %s | HP %d/%d | Stars=%d | Challenge: %s",
                isWin and "VICTORY" or "DEFEAT", portalLabel, waveNow, maxWaves, fmtDuration(durSec), fmtInt(matchDmg), fmtInt(matchKills), baseHp, baseMaxHp, starCount, challengeStr
            ))

            task_spawn(function()
                local okMain, errMain = pcall(function()
                    task_wait(0.5)
                    local p = getLocalProfile()

                    if type(unitDrops) == "table" and #unitDrops > 0 then
                        for _ = 1, 4 do
                            local d = getRawData(p)
                            local invUnits = (d and type(d.Inventory) == "table" and type(d.Inventory.Units) == "table") and d.Inventory.Units or nil
                            local allFound = (invUnits ~= nil)
                            if allFound then
                                for i = 1, #unitDrops do
                                    local u = unitDrops[i]
                                    if type(u) == "string" and not invUnits[u] then
                                        allFound = false
                                        break
                                    end
                                end
                            end
                            if allFound then break end
                            task_wait(0.25)
                            p = getLocalProfile() or p
                        end
                    end

                    local rewardsText, dropsText, t7RewardCount, beruDrops, shinyDrops = parseEndGameRewards(rewards, starRewards, unitDrops, xpGain, p)
                    local newT7List, t6Count, t7Count = scanNewT7Portals(p)

                    if t7RewardCount > 0 and #newT7List == 0 then
                        local pollEnd = os_clock() + 2.2
                        while alive and os_clock() < pollEnd do
                            task_wait(0.25)
                            newT7List, t6Count, t7Count = scanNewT7Portals(p)
                            if #newT7List > 0 then break end
                        end
                    end

                    local totalNewT7 = math_max(t7RewardCount, #newT7List)
                    local wrPct = math_floor((sessionWins / math_max(1, sessionWins + sessionLosses)) * 100 + 0.5)
                    local outcomeWord = isWin and "VICTORY" or "DEFEAT"
                    local matchDesc = string_format(
                        "**%s** - %s - Wave %d/%d - %s",
                        mapName,
                        portalLabel,
                        waveNow,
                        maxWaves,
                        challengeStr ~= "None" and ("Challenge: " .. challengeStr) or "Normal"
                    )
                    local statsText = table_concat({
                        "Time: **" .. fmtDuration(durSec) .. "**",
                        "Damage: **" .. fmtInt(matchDmg) .. "**",
                        "Kills: **" .. fmtInt(matchKills) .. "**",
                        "Macro: `" .. getMacroLabel() .. "`",
                        string_format("Session: **%dW / %dL (%d%%)**", sessionWins, sessionLosses, wrPct),
                    }, "\n")

                    local mainUrl = getWebhookUrl(false)
                    local t7Url = getWebhookUrl(true)
                    local distinctT7Hook = (mainUrl ~= nil and t7Url ~= nil and mainUrl ~= t7Url)
                    local sentToMainChannel = false

                    if totalNewT7 > 0 then
                        sessionT7Drops = sessionT7Drops + totalNewT7
                        logLine(string_format("!!! TIER 7 PORTAL DROP (+%d) — TOTAL T7: %d !!!", totalNewT7, t7Count))
                        updateHud(
                            string_format("TIER 7 DROPPED (+%d)!!", totalNewT7),
                            string_format("Total T7: %d | T6 Left: %d\nSending Discord webhook...", t7Count, t6Count)
                        )
                        sendTier7DropWebhookSync(newT7List, totalNewT7, {
                            prof        = p,
                            title       = string_format("TIER 7 DROP! %s - Anime Reborn", outcomeWord),
                            description = matchDesc,
                            rewardsText = rewardsText,
                            dropsText   = dropsText,
                            statsText   = statsText,
                        })
                        if not distinctT7Hook then
                            sentToMainChannel = true
                        end
                        if CONFIG.StopOnTier7 then
                            stopTriggeredByT7 = true
                            CONFIG.Enabled = false
                            if hudRefs.toggle then
                                setProp(hudRefs.toggle, "Text", "T7 STOP")
                                setProp(hudRefs.toggle, "BackgroundColor3", Color3_fromRGB(180, 83, 9))
                            end
                            logLine("StopOnTier7 triggered -> pausing loop")
                        end
                    end

                    local hasShiny = (#shinyDrops > 0)
                    local hasBeru = (#beruDrops > 0)
                    local wantVictoryWH = isWin and (CONFIG.WebhookOnVictory or CONFIG.WebhookEveryRun)
                    local wantDefeatWH = (not isWin) and (CONFIG.WebhookOnDefeat or CONFIG.WebhookEveryRun)
                    local wantSpecialWH = hasShiny or (CONFIG.WebhookOnBeru and hasBeru)

                    if (not sentToMainChannel) and (wantVictoryWH or wantDefeatWH or wantSpecialWH) then
                        local title, color, contentText, allowedMentions
                        local ping, pingAllowed = getPingText()

                        if hasShiny then
                            title = string_format("SHINY DROP! %s - Anime Reborn", outcomeWord)
                            color = 16766720
                            if ping ~= "" then
                                contentText = ping .. " **SHINY DROP:** " .. table_concat(shinyDrops, ", ")
                                allowedMentions = pingAllowed
                            end
                        elseif CONFIG.WebhookOnBeru and hasBeru then
                            title = string_format("BERU DROP! %s - Anime Reborn", outcomeWord)
                            color = 10181046
                        elseif isWin then
                            title = "VICTORY - Anime Reborn"
                            color = 0x57F287
                        else
                            title = "DEFEAT - Anime Reborn"
                            color = 0xED4245
                        end

                        local embed = buildPoloskaMatchEmbed({
                            prof        = p,
                            title       = title,
                            description = matchDesc,
                            color       = color,
                            rewardsText = rewardsText,
                            dropsText   = dropsText,
                            statsText   = statsText,
                        })
                        local okWh, reasonWh = sendDiscordWebhookSync(embed, contentText, false, allowedMentions)
                        logLine(string_format("EndGame Discord webhook (%s) -> %s", outcomeWord, okWh and "SENT!" or ("FAILED: " .. tostring(reasonWh))))
                    end
                end)
                if not okMain then
                    logLine("EndGame handler error: " .. tostring(errMain))
                end
                endGameWebhookBusy = false

                if not alive then return end
                if stopTriggeredByT7 then
                    if CONFIG.LobbyOnStop then
                        task_wait(0.6)
                        requestLobbyReturn("Tier 7 dropped (LobbyOnStop)")
                    end
                    return
                end
                if not CONFIG.Enabled then return end

                local p2 = getLocalProfile()
                local nextUuid = pickBestPortalUUID(p2, nil)
                local gameType = tostring(gsGet("GameType", "Portal"))

                if won and gameType == "Portal" and nextUuid then
                    local votesFolder = ReplicatedStorage:FindFirstChild("Votes")
                    local gfEnd = os_clock() + 4.0
                    while alive and os_clock() < gfEnd do
                        if votesFolder and votesFolder:FindFirstChild("GameFinish") then
                            break
                        end
                        votesFolder = ReplicatedStorage:FindFirstChild("Votes")
                        task_wait(0.15)
                    end
                    if alive and CONFIG.Enabled and voteEvent and voteEvent.ClassName == "RemoteEvent" then
                        nextVotedForRun = true
                        updateHud("Voting Next Portal...", "Waiting for ChooseItem picker")
                        logLine("Firing VoteEvent('GameFinish', 'Next')")
                        pcall(voteEvent.FireServer, voteEvent, "GameFinish", "Next")
                    end
                elseif not won then
                    updateHud("Defeat -> Returning to Lobby", "Will reopen T6 portal from Lobby")
                    task_wait(1.0)
                    if alive and CONFIG.Enabled then
                        requestLobbyReturn("Defeat in Portal (Replay unavailable)")
                    end
                elseif not nextUuid then
                    updateHud("No T6 Portals Left", "Returning to Lobby")
                    task_wait(1.0)
                    if alive and CONFIG.Enabled then
                        requestLobbyReturn("No T6 portals left after Victory")
                    end
                end
            end)
        end))
    end

    local lastBgT7Scan = 0
    while alive do
        local p = getLocalProfile()
        if p and not t7SnapshotReady then
            initT7Snapshot(p)
        end

        local gameStarted  = gsGet("GameStarted", false) == true
        local gameFinished = gsGet("GameFinished", false) == true
        local curWave      = tonumber(gsGet("CurrentWave", 0)) or 0
        local maxWaves     = tonumber(gsGet("MaxWaves", 15)) or 15
        local portalName   = tostring(gsGet("PortalName", ""))
        local chStr        = tostring(gsGet("CurrentChallenges", ""))
        if chStr == "" then chStr = "None" end

        if curWave > highestWaveSeen then
            highestWaveSeen = curWave
        end
        if runHandled and gameFinished then
            sawGameFinishedTrue = true
        end

        if runHandled and (not endGameWebhookBusy) then
            local flippedOff = sawGameFinishedTrue and (not gameFinished)
            local pickedAndLive = chooseHandledForRun and (os_clock() - choosePickedAt >= 2.0) and (not gameFinished)
            local waveDropped = (highestWaveSeen >= 2) and (curWave <= 1) and (not gameFinished) and ((os_clock() - runFinishedAt) >= 3.0)
            if flippedOff or pickedAndLive or waveDropped then
                resetRunState("GameFinished=false / Wave reset")
            end
        end

        if CONFIG.Enabled and CONFIG.AutoStart and (not gameStarted) and (not gameFinished) and (not runHandled) then
            if packets and packets.StartVoteRequest and type(packets.StartVoteRequest.Fire) == "function" then
                if os_clock() - lastStartVoteAt >= 2.0 then
                    lastStartVoteAt = os_clock()
                    pcall(packets.StartVoteRequest.Fire, packets.StartVoteRequest)
                end
            end
        end

        if p and t7SnapshotReady and (not endGameWebhookBusy) and (os_clock() - lastBgT7Scan >= 3.0) then
            lastBgT7Scan = os_clock()
            local newT7s, _, t7Now = scanNewT7Portals(p)
            if #newT7s > 0 then
                sessionT7Drops = sessionT7Drops + #newT7s
                logLine(string_format("!!! [BG WATCHER] TIER 7 PORTAL DETECTED (+%d) — TOTAL T7: %d !!!", #newT7s, t7Now))
                task_spawn(function()
                    local dmgNow, killsNow = readMatchDamageAndKills()
                    sendTier7DropWebhookSync(newT7s, #newT7s, {
                        prof        = p,
                        title       = "TIER 7 DROP! - Anime Reborn",
                        description = string_format("**Ruined Ant Cave** - Wave %d/%d - Inventory Watcher", curWave, maxWaves),
                        statsText   = table_concat({
                            "Damage: **" .. fmtInt(dmgNow) .. "**",
                            "Kills: **" .. fmtInt(killsNow) .. "**",
                            "Macro: `" .. getMacroLabel() .. "`",
                        }, "\n"),
                    })
                end)
                if CONFIG.StopOnTier7 then
                    stopTriggeredByT7 = true
                    CONFIG.Enabled = false
                end
            end
        end

        if CONFIG.Enabled and runHandled and (not endGameWebhookBusy) and (not stopTriggeredByT7) then
            local sinceEnd = os_clock() - runFinishedAt
            if sinceEnd >= CONFIG.NextTimeoutSec then
                logLine(string_format("Next portal timeout (%.0fs since EndGame) -> fallback LobbyTeleport", sinceEnd))
                requestLobbyReturn("Next portal transition timeout")
            elseif nextVotedForRun and (not chooseHandledForRun) and sinceEnd >= 6.0 and sinceEnd < 8.0 then
                if voteEvent and voteEvent.ClassName == "RemoteEvent" then
                    pcall(voteEvent.FireServer, voteEvent, "GameFinish", "Next")
                end
            end
        end

        local t6c, t7c = getInventoryPortalCounts(p)
        local stateStr
        if not CONFIG.Enabled then
            stateStr = stopTriggeredByT7 and "STOPPED: TIER 7 DROPPED!" or "PAUSED (macro untouched)"
        elseif runHandled then
            stateStr = chooseHandledForRun and "Loading next T6 portal..." or "Run finished -> Next T6..."
        elseif not gameStarted then
            stateStr = CONFIG.AutoStart and "Voting Start... (macro ready)" or "Waiting for match start..."
        else
            stateStr = string_format("Wave %d/%d · Macro Active", curWave, maxWaves)
        end

        local shortPortal = (portalName ~= "") and string_gsub(portalName, "_RuinedAntCavePortal", " Ant") or "Ant Portal"
        local detailStr = string_format(
            "%s | Ch: %s\nT6 Left: %d | T7 Owned: %d (+%d)\nSession W:%d / L:%d · WH: %s",
            shortPortal, chStr, t6c, t7c, sessionT7Drops, sessionWins, sessionLosses,
            getWebhookUrl(false) and "ON" or "OFF"
        )
        updateHud(stateStr, detailStr)

        task_wait(0.75)
    end
end

--==============================================================================
-- 9. ENTRYPOINT
--==============================================================================
if CONFIG.LowRamMode then
    startLowRamGuard()
end
start3dGcPulseLoop()
if CONFIG.Disable3DRender then
    setBlackoutVisible(true)
    pcall(RunService.Set3dRenderingEnabled, RunService, false)
end

local pid = game.PlaceId
logLine(string_format(
    "Loaded v3.0 Unified | PlaceId=%d | 3D=%s | LowRAM=%s | Webhook=%s | OnVictory=%s | OnDefeat=%s | OnlyFriends=%s | AutoStart=%s | StopOnT7=%s",
    pid,
    CONFIG.Disable3DRender and "OFF" or "ON",
    tostring(CONFIG.LowRamMode),
    getWebhookUrl(false) and "SET" or "NONE",
    tostring(CONFIG.WebhookOnVictory),
    tostring(CONFIG.WebhookOnDefeat),
    tostring(CONFIG.OnlyFriends),
    tostring(CONFIG.AutoStart),
    tostring(CONFIG.StopOnTier7)
))

if pid == PLACE_IDS.MATCH then
    runMatchLoop()
elseif pid == PLACE_IDS.LOBBY or pid == PLACE_IDS.LOBBY_TEST then
    runLobbyLoop()
else
    if ReplicatedStorage:FindFirstChild("GameStore") and ReplicatedStorage:FindFirstChild("Packets") then
        runMatchLoop()
    else
        runLobbyLoop()
    end
end
