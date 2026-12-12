-- ============================================================================
-- ANIME REBORN — RUINED ANT CAVE T6 PORTAL LOOPER + POLOSKAHUB WEBHOOK (v1.3)
-- Designed to run alongside your own in-game macro (ZERO unit/macro interference!)
--
-- What it does:
--   1. LOBBY: Finds your best T6_RuinedAntCavePortal (never touches T7!),
--      opens it (Only Friends by default) and starts the portal automatically.
--   2. MATCH: Leaves combat/placement/upgrades 100% to your in-game macro.
--      Optionally fires StartVoteRequest so the portal starts right away.
--   3. 3D RENDER OFF + LOW-RAM GUARD (ON BY DEFAULT, like culling_games_extreme.lua):
--      Solid black screen + Set3dRenderingEnabled(false) with silent 10-frame
--      GC-flush pulse every 8s (prevents GPU/geometry RAM leak) + AssetWarmupOff +
--      Workspace VFX/Lighting/Terrain/ViewportFrame stripper. Toggleable live in HUD!
--   4. POLOSKAHUB-STYLE DISCORD WEBHOOK: Sends a clean vertical embed on every
--      Victory (default ON) with Balances, Rewards (+total owned in [brackets] &
--      Player EXP), Units / Equipment (Beru / Shiny / T7 Portal rolls), Match stats
--      (Time, Damage, Kills, Macro, Session), spoiler-protected Player level/XP,
--      and equipped Units. Detects T7_RuinedAntCavePortal via EndGame & Inventory
--      UUID diffing with ping.
--   5. NEXT PORTAL LOOP: Votes GameFinish -> "Next", intercepts ChooseItem,
--      selects your next best T6_RuinedAntCavePortal (STRICTLY NEVER T7!),
--      and loops seamlessly. Falls back to LobbyTeleport on defeat or timeout.
--
-- Usage:
--   getgenv().webhook = "https://discord.com/api/webhooks/..."
--   getgenv().discordUserId = ""          -- optional Discord User ID for <@ID> ping (empty = getgenv().ping / @everyone)
--   getgenv().ping = "@everyone"          -- "" to disable ping (T7 / Shiny)
--   getgenv().hidePlayer = true           -- true = ||Username|| spoiler in webhook (default: true)
--   getgenv().macroName = "manual"        -- label shown in Match stats -> Macro (default: "manual")
--   getgenv().webhookOnVictory = true     -- send Discord summary on every Victory (default: true)
--   getgenv().webhookOnDefeat = false     -- also send Discord summary on Defeat
--   getgenv().webhookEveryRun = false     -- true = send on both Victory & Defeat
--   getgenv().webhookOnBeru = true        -- highlight Beru / Shiny drops
--   getgenv().tier7Webhook = "..."        -- optional separate webhook URL for Tier 7 alerts
--   getgenv().disable3d = true            -- true = blackout + 3D render off + GC-flush pulse (default: true)
--   getgenv().lowRam = true               -- true = AssetWarmupOff + ViewportFrame/VFX stripper (default: follows disable3d)
--   getgenv().onlyFriends = true          -- private portal in Lobby
--   getgenv().autoStart = true            -- auto-vote start inside Match
--   getgenv().stopOnTier7 = false         -- true = pause/stop after T7 drop
--   getgenv().allowLowerTiers = false     -- true = fallback T5->T1 if 0 T6 left
--   getgenv().skipLocked = false          -- true = skip locked T6 portals
--   getgenv().avoidChallenges = {}        -- e.g. { "DoubleHealth", "Mini Range" }
--   loadstring(game:HttpGet("https://raw.githubusercontent.com/altpoloska/RobloxScripts/main/Anime%20Reborn/AntPortalT6.lua"))()
-- ============================================================================

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local env = (getgenv and getgenv()) or _G
if type(env._ANT_PORTAL_T6_CLEANUP) == "function" then
    pcall(env._ANT_PORTAL_T6_CLEANUP)
end

-- Services
local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService       = game:GetService("HttpService")
local RunService        = game:GetService("RunService")
local CoreGui           = game:GetService("CoreGui")
local Lighting          = game:GetService("Lighting")
local SoundService      = game:GetService("SoundService")
local UserInputService  = game:GetService("UserInputService")
local VirtualUser       = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    task.wait(0.1)
    LocalPlayer = Players.LocalPlayer
end

-- ============================================================================
-- 1. CONFIGURATION & CONSTANTS (VERIFIED FROM DECOMPILED RBXL)
-- ============================================================================
local PLACE_IDS = {
    LOBBY         = 17046374415,
    LOBBY_TEST    = 87542414930759,
    MATCH         = 87213590469285,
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

local function readBoolOpt(names, defaultVal)
    for _, k in ipairs(names) do
        local v = env[k]
        if type(v) == "boolean" then
            return v
        end
    end
    return defaultVal
end

local function readNumOpt(names, defaultVal)
    for _, k in ipairs(names) do
        local v = tonumber(env[k])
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

-- Early kill-switch before AssetWarmup starts preloading heavy kits/models
if CONFIG.LowRamMode then
    pcall(function()
        ReplicatedStorage:SetAttribute("AssetWarmupOff", true)
    end)
end

-- ============================================================================
-- 2. LIFECYCLE, CLEANUP & HELPERS
-- ============================================================================
local alive = true
local connections = {}
local hudGui = nil
local blackoutGui = nil
local hudRefs = {}

local function trackConn(conn)
    if conn then
        table.insert(connections, conn)
    end
    return conn
end

local function cleanup()
    alive = false
    for _, c in ipairs(connections) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(connections)
    if hudGui then
        pcall(function() hudGui:Destroy() end)
        hudGui = nil
    end
    if blackoutGui then
        pcall(function() blackoutGui:Destroy() end)
        blackoutGui = nil
    end
    pcall(function() RunService:Set3dRenderingEnabled(true) end)
end
env._ANT_PORTAL_T6_CLEANUP = cleanup

local function logLine(msg)
    local out = string.format("[%s] [AntT6] %s", os.date("%H:%M:%S"), tostring(msg))
    print(out)
    if CONFIG.LogToFile then
        local line = out .. "\n"
        local exists = false
        if isfile then
            local okEx, res = pcall(isfile, CONFIG.LogFileName)
            exists = (okEx and res == true)
        end
        if (not exists) and writefile then
            pcall(writefile, CONFIG.LogFileName, line)
        elseif appendfile then
            local okApp = pcall(appendfile, CONFIG.LogFileName, line)
            if (not okApp) and readfile and writefile then
                local okRd, prev = pcall(readfile, CONFIG.LogFileName)
                pcall(writefile, CONFIG.LogFileName, (okRd and type(prev) == "string" and prev or "") .. line)
            end
        elseif readfile and writefile then
            local okRd, prev = pcall(readfile, CONFIG.LogFileName)
            pcall(writefile, CONFIG.LogFileName, (okRd and type(prev) == "string" and prev or "") .. line)
        end
    end
end

local function safeRequire(inst)
    if not inst then return nil end
    local ok, mod = pcall(require, inst)
    if ok then return mod end
    return nil
end

local function fmtInt(n)
    local num = math.floor(tonumber(n) or 0)
    local sign = num < 0 and "-" or ""
    local s = tostring(math.abs(num))
    local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
    if out:sub(1, 1) == "," then
        out = out:sub(2)
    end
    return sign .. out
end

local function truncateField(value, limit)
    local s = tostring(value or "")
    local maxLen = tonumber(limit) or 1024
    if #s <= maxLen then return s end
    return s:sub(1, math.max(1, maxLen - 3)) .. "..."
end

local function fmtDuration(sec)
    local s = math.max(0, math.floor(tonumber(sec) or 0))
    local m = math.floor(s / 60)
    return string.format("%d:%02d", m, s % 60)
end

local function getLocalProfile()
    local libs = ReplicatedStorage:FindFirstChild("Libs")
    local dataClient = safeRequire(libs and libs:FindFirstChild("DataAccessAPIClient"))
    if not (dataClient and type(dataClient.GetAPI) == "function") then return nil end
    local okApi, api = pcall(function() return dataClient:GetAPI() end)
    if not (okApi and api and type(api.GetLocalProfileClass) == "function") then return nil end
    local okProf, prof = pcall(function() return api:GetLocalProfileClass() end)
    if okProf and prof and type(prof.GetField) == "function" then
        return prof
    end
    return nil
end

local function waitForProfileAndItems(timeoutSec)
    local deadline = os.clock() + (timeoutSec or 25)
    while alive and os.clock() < deadline do
        local prof = getLocalProfile()
        if prof then
            local okI, inv = pcall(function() return prof:GetField("Inventory") end)
            if okI and type(inv) == "table" and type(inv.Items) == "table" then
                return prof, inv
            end
        end
        task.wait(0.25)
    end
    local prof = getLocalProfile()
    if prof then
        local okI, inv = pcall(function() return prof:GetField("Inventory") end)
        if okI and type(inv) == "table" then
            return prof, inv
        end
    end
    return prof, nil
end

-- Anti-AFK (prevents 20-min Roblox idle kick)
trackConn(LocalPlayer.Idled:Connect(function()
    if not alive then return end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end))

-- ============================================================================
-- 3. DISCORD WEBHOOK SENDER (CROSS-EXECUTOR + 429 RETRY)
-- ============================================================================
local function getWebhookUrl(preferTier7)
    local g = (getgenv and getgenv()) or _G
    if type(g) ~= "table" then return nil end
    local keys = preferTier7
        and { "tier7Webhook", "Tier7Webhook", "t7Webhook", "webhook", "Webhook", "WEBHOOK" }
        or { "webhook", "Webhook", "WEBHOOK", "tier7Webhook", "Tier7Webhook", "t7Webhook" }
    for _, k in ipairs(keys) do
        local url = g[k]
        if type(url) == "string" and string.match(url, "^https?://") then
            return url
        end
    end
    return nil
end

local function getPingText()
    local g = (getgenv and getgenv()) or _G
    local uidRaw = g and (g.discordUserId or g.DiscordUserId or g.webhookDiscordUserId)
    if type(uidRaw) == "string" or type(uidRaw) == "number" then
        local uid = tostring(uidRaw):match("(%d+)")
        if uid and #uid >= 15 then
            return "<@" .. uid .. ">", { users = { uid } }
        end
    end
    local p = g and (g.ping or g.Ping or g.tier7Ping or g.Tier7Ping)
    if p == nil then
        return "@everyone", { parse = { "everyone" } }
    end
    if type(p) == "string" then
        local trimmed = p:match("^%s*(.-)%s*$") or ""
        if trimmed == "" then return "", nil end
        local uid = trimmed:match("^<@!?([0-9]+)>$")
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
        embeds = { embed },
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

    local maxRetries = 2
    for attempt = 0, maxRetries do
        local okReq, res = pcall(reqFn, {
            Url = url,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = body,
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
                        if type(hk) == "string" and string.lower(hk) == "retry-after" then
                            retryAfter = tonumber(hv)
                            break
                        end
                    end
                end
                local waitSec = math.clamp(retryAfter or 1.5, 0.5, 15.0) + (0.15 + math.random() * 0.45)
                logLine(string.format("Webhook HTTP 429 -> retrying in %.2fs (%d/%d)", waitSec, attempt + 1, maxRetries))
                task.wait(waitSec)
            else
                logLine("Webhook HTTP 429 after retries")
                return false, "429"
            end
        elseif statusCode and (statusCode < 200 or statusCode >= 300) then
            logLine(string.format("Webhook HTTP %d: %s", statusCode, tostring(res.Body or "")))
            return false, "http_" .. tostring(statusCode)
        else
            return true, "ok"
        end
    end
    return false, "failed"
end

-- ============================================================================
-- 4. LOW-RAM GUARD & 3D RENDER OFF + GC-FLUSH PULSE (MATCHING culling_games_extreme.lua)
-- ============================================================================
-- Permanent Set3dRenderingEnabled(false) starves Roblox's incremental GPU/geometry GC
-- and leaks RAM over waves. Solution: blackout cover + Set3dRenderingEnabled(false)
-- with a silent ~10-frame GC flush pulse every ~8s behind the black cover, plus
-- AssetWarmupOff, ViewportFrame hiding, and non-destructive Workspace visual stripping.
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
    if not inst or not inst.Parent then return end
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
        task.defer(pcall, inst.Destroy, inst)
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

local function stripGuiViewport(inst)
    if inst and inst:IsA("ViewportFrame") then
        inst.Visible = false
    end
end

local function startLowRamGuard()
    if lowRamStarted or not CONFIG.LowRamMode then return end
    lowRamStarted = true
    pcall(function() ReplicatedStorage:SetAttribute("AssetWarmupOff", true) end)
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
        for _, ch in ipairs(Lighting:GetChildren()) do
            if ch:IsA("PostEffect") then
                ch.Enabled = false
            elseif ch:IsA("Atmosphere") then
                ch.Density = 0
            elseif ch:IsA("Sky") then
                pcall(ch.Destroy, ch)
            end
        end
    end)
    pcall(function()
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            terrain.WaterWaveSize = 0
            terrain.WaterWaveSpeed = 0
            terrain.WaterReflectance = 0
            terrain.WaterTransparency = 1
            pcall(function() terrain.Decoration = false end)
        end
    end)
    pcall(function()
        for _, d in ipairs(SoundService:GetDescendants()) do
            if d:IsA("Sound") then
                d.Volume = 0
                pcall(d.Stop, d)
            end
        end
    end)
    trackConn(workspace.DescendantAdded:Connect(function(inst)
        if CONFIG.LowRamMode and STRIP_CLASS_SET[inst.ClassName] then
            pcall(stripWorkspaceVisual, inst)
        end
    end))
    local pgui = LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)
    if pgui then
        trackConn(pgui.DescendantAdded:Connect(function(inst)
            if CONFIG.LowRamMode and inst:IsA("ViewportFrame") then
                inst.Visible = false
            end
        end))
        task.spawn(function()
            for _, d in ipairs(pgui:GetDescendants()) do
                if not alive then break end
                pcall(stripGuiViewport, d)
            end
        end)
    end
    task.spawn(function()
        local list = workspace:GetDescendants()
        for i = 1, #list do
            if not alive then break end
            if STRIP_CLASS_SET[list[i].ClassName] then
                pcall(stripWorkspaceVisual, list[i])
            end
            if (i % 400) == 0 then
                task.wait()
            end
        end
    end)
end

local function setBlackoutVisible(show)
    if show then
        if not (blackoutGui and blackoutGui.Parent) then
            local pgui = LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)
            if pgui then
                local bg = Instance.new("ScreenGui")
                bg.Name = "AntPortalT6Blackout"
                bg.ResetOnSpawn = false
                bg.IgnoreGuiInset = true
                bg.DisplayOrder = 9998
                bg.Parent = pgui

                local f = Instance.new("Frame")
                f.Name = "Cover"
                f.Size = UDim2.fromScale(1, 1)
                f.Position = UDim2.fromScale(0, 0)
                f.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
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
    task.spawn(function()
        while alive do
            if CONFIG.Disable3DRender then
                setBlackoutVisible(true)
                pcall(function() RunService:Set3dRenderingEnabled(false) end)
                local offEnd = os.clock() + math.max(2.0, CONFIG.GcPulseOffSeconds)
                while alive and CONFIG.Disable3DRender and os.clock() < offEnd do
                    task.wait(0.25)
                end
                if alive and CONFIG.Disable3DRender then
                    -- Silent 3D GC flush pulse behind blackout screen: lets Roblox execute incremental
                    -- texture/geometry/material GC and flush OpenGL deferred-release buffers with ZERO flicker!
                    pcall(function() RunService:Set3dRenderingEnabled(true) end)
                    local maxFrames = math.max(4, math.floor(CONFIG.GcPulseFrames))
                    local deadline = os.clock() + 1.5
                    for _ = 1, maxFrames do
                        if not (alive and CONFIG.Disable3DRender) or os.clock() >= deadline then
                            break
                        end
                        RunService.RenderStepped:Wait()
                    end
                end
            else
                setBlackoutVisible(false)
                pcall(function() RunService:Set3dRenderingEnabled(true) end)
                task.wait(0.35)
            end
        end
    end)
end

-- ============================================================================
-- 5. PORTAL INVENTORY INSPECTOR, SCORER & TIER 7 DIFF TRACKER
-- ============================================================================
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
            buffRange = string.format(" (+%s..+%s%%)", tostring(br.Min), tostring(br.Max))
        end
        local dr = extra.ForcedElements[debuff]
        if type(dr) == "table" and dr.Min and dr.Max then
            debuffRange = string.format(" (%s..%s%%)", tostring(dr.Min), tostring(dr.Max))
        end
    end
    return string.format("Challenge: **%s** | Buff: **%s**%s | Debuff: **%s**%s", ch, buff, buffRange, debuff, debuffRange)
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
                set[string.lower(k)] = true
            elseif type(v) == "string" then
                set[string.lower(v)] = true
            end
        end
    end
    return set
end

local function getEquippedElements(prof)
    local elemWeights = {}
    if not prof then return elemWeights end
    local libs = ReplicatedStorage:FindFirstChild("Libs")
    local regApi = safeRequire(libs and libs:FindFirstChild("RegistryAPI"))
    local unitsReg = type(regApi) == "table" and type(regApi.registry) == "table" and regApi.registry.Units or nil
    local okSb, sb = pcall(function() return prof:GetField("Slotbar") end)
    if not (okSb and type(sb) == "table" and type(unitsReg) == "table") then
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
    prof = prof or getLocalProfile()
    if not prof then return 0, 0, nil end
    local okI, inv = pcall(function() return prof:GetField("Inventory") end)
    if not (okI and type(inv) == "table" and type(inv.Items) == "table") then
        return 0, 0, nil
    end
    local t6Count, t7Count = 0, 0
    for _, it in pairs(inv.Items) do
        if type(it) == "table" and type(it.Name) == "string" then
            local cnt = math.max(1, tonumber(it.Count) or 1)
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
    prof = prof or getLocalProfile()
    if not prof then return false end
    local okI, inv = pcall(function() return prof:GetField("Inventory") end)
    if not (okI and type(inv) == "table" and type(inv.Items) == "table") then
        return false
    end
    table.clear(knownT7Uuids)
    local cnt = 0
    for uuid, it in pairs(inv.Items) do
        if type(it) == "table" and it.Name == TARGET_T7_NAME then
            knownT7Uuids[uuid] = true
            cnt = cnt + 1
        end
    end
    t7SnapshotReady = true
    logLine(string.format("T7 snapshot ready: %d existing T7_RuinedAntCavePortal(s) recorded", cnt))
    return true
end

local function scanNewT7Portals(prof)
    prof = prof or getLocalProfile()
    if not prof then return {}, 0, 0 end
    local okI, inv = pcall(function() return prof:GetField("Inventory") end)
    if not (okI and type(inv) == "table" and type(inv.Items) == "table") then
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
                t6Count = t6Count + math.max(1, tonumber(it.Count) or 1)
            elseif it.Name == TARGET_T7_NAME then
                t7Count = t7Count + math.max(1, tonumber(it.Count) or 1)
                if not knownT7Uuids[uuid] then
                    knownT7Uuids[uuid] = true
                    table.insert(newList, {
                        uuid = uuid,
                        item = it,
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
    prof = prof or getLocalProfile()
    if not prof then return nil, nil, 0 end
    local okI, inv = pcall(function() return prof:GetField("Inventory") end)
    if not (okI and type(inv) == "table" and type(inv.Items) == "table") then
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
                    local isAvoided = avoidSet[string.lower(ch)] == true
                    if (not respectAvoid) or (not isAvoided) then
                        local score = 100
                        score = score - (CHALLENGE_PENALTY[ch] or 15)
                        if isAvoided then
                            score = score - 500
                        end
                        if type(extra.Buff) == "string" and (eqElems[extra.Buff] or 0) > 0 then
                            score = score + 20 * eqElems[extra.Buff]
                        end
                        if type(extra.Debuff) == "string" and (eqElems[extra.Debuff] or 0) > 0 then
                            score = score - 25 * eqElems[extra.Debuff]
                        end
                        if it.Locked == true then
                            score = score - 12 -- prefer unlocked T6 first
                        end
                        table.insert(candidates, {
                            uuid = uuid,
                            item = it,
                            extra = extra,
                            score = score,
                            name = targetItemName,
                        })
                    end
                end
            end
        end
        if #candidates == 0 then return nil, 0 end
        table.sort(candidates, function(a, b)
            if a.score ~= b.score then return a.score > b.score end
            return tostring(a.uuid) < tostring(b.uuid)
        end)
        return candidates[1], #candidates
    end

    -- 1. Primary target: T6_RuinedAntCavePortal (prefer non-avoided challenges first)
    local best, count = findInTier(TARGET_T6_NAME, true)
    if best then
        return best.uuid, best, count
    end
    best, count = findInTier(TARGET_T6_NAME, false)
    if best then
        return best.uuid, best, count
    end

    -- 2. Optional fallback: T5 -> T1 ONLY if user explicitly enabled allowLowerTiers
    if CONFIG.AllowLowerTiers then
        for _, tierName in ipairs(LOWER_TIER_ORDER) do
            best, count = findInTier(tierName, true)
            if not best then
                best, count = findInTier(tierName, false)
            end
            if best then
                return best.uuid, best, count
            end
        end
    end

    return nil, nil, 0
end

local function getOwnedCounts(prof)
    prof = prof or getLocalProfile()
    local curMap, itemMap = {}, {}
    if not prof then return curMap, itemMap end
    local okC, cur = pcall(function() return prof:GetField("Currencies") end)
    if okC and type(cur) == "table" then
        for k, v in pairs(cur) do
            local n = tonumber(v)
            if n then curMap[tostring(k)] = n end
        end
    end
    local okI, inv = pcall(function() return prof:GetField("Inventory") end)
    if okI and type(inv) == "table" and type(inv.Items) == "table" then
        for _, it in pairs(inv.Items) do
            if type(it) == "table" and type(it.Name) == "string" then
                itemMap[it.Name] = (itemMap[it.Name] or 0) + math.max(1, tonumber(it.Count) or 1)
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
    table.insert(lines, "T7 Portal: " .. fmtInt(t7Count))
    table.insert(lines, "T6 Portal: " .. fmtInt(t6Count))
    if curMap.Gems ~= nil then
        table.insert(lines, "Gems: " .. fmtInt(curMap.Gems))
    end
    if curMap.Gold ~= nil then
        table.insert(lines, "Gold: " .. fmtInt(curMap.Gold))
    end
    local traitCrystals = itemMap.TraitCrystal or itemMap["Trait Crystal"]
    if traitCrystals and traitCrystals > 0 then
        table.insert(lines, "Trait Crystal: " .. fmtInt(traitCrystals))
    end
    local crystals = itemMap.Crystals
    if crystals and crystals > 0 then
        table.insert(lines, "Crystals: " .. fmtInt(crystals))
    end
    return table.concat(lines, "\n")
end

local function calcRequiredPlayerXp(level)
    local lvl = math.max(0, math.floor(tonumber(level) or 0))
    local libs = ReplicatedStorage:FindFirstChild("Libs")
    local gf = safeRequire(libs and libs:FindFirstChild("GameFunctions"))
    if type(gf) == "table" and type(gf.CalculateEXPFromLevel) == "function" then
        local ok, req = pcall(gf.CalculateEXPFromLevel, gf, lvl)
        if ok and type(req) == "number" and req > 0 then
            return math.floor(req + 0.5)
        end
    end
    return math.floor(((lvl + 1) ^ 2) / 10 + 70 + 0.5)
end

local function buildPlayerText(prof)
    prof = prof or getLocalProfile()
    local lvl, curXp = nil, nil
    if prof then
        local okL, lv = pcall(function() return prof:GetField("Level") end)
        local okX, xv = pcall(function() return prof:GetField("XP") end)
        if okL and tonumber(lv) then lvl = math.floor(tonumber(lv)) end
        if okX and tonumber(xv) then curXp = math.floor(tonumber(xv)) end
    end
    local namePart = CONFIG.HidePlayer
        and ("||" .. tostring(LocalPlayer.Name) .. "||")
        or tostring(LocalPlayer.Name)
    local reqXp = lvl and calcRequiredPlayerXp(lvl) or nil
    return string.format(
        "%s - %s level [%s/%s XP]",
        namePart,
        lvl and tostring(lvl) or "?",
        curXp and fmtInt(curXp) or "?",
        reqXp and fmtInt(reqXp) or "?"
    )
end

local function buildEquippedUnitsText(prof)
    prof = prof or getLocalProfile()
    if not prof then return "No equipped unit data" end
    local okSb, sb = pcall(function() return prof:GetField("Slotbar") end)
    if not (okSb and type(sb) == "table") then return "No equipped unit data" end
    local invUnits = nil
    local okI, inv = pcall(function() return prof:GetField("Inventory") end)
    if okI and type(inv) == "table" and type(inv.Units) == "table" then
        invUnits = inv.Units
    end
    local lines = {}
    for slotIdx = 1, 6 do
        local entry = sb["Slot" .. tostring(slotIdx)] or sb[slotIdx]
        if type(entry) == "table" and type(entry.UnitName) == "string" and entry.UnitName ~= "" then
            local liveRec = (type(entry.UUID) == "string" and invUnits and type(invUnits[entry.UUID]) == "table")
                and invUnits[entry.UUID] or entry
            local lvl = tonumber(liveRec.Level) or tonumber(entry.Level) or 1
            local trait = (type(liveRec.Trait) == "string" and liveRec.Trait ~= "") and liveRec.Trait
                or ((type(entry.Trait) == "string" and entry.Trait ~= "") and entry.Trait or nil)
            local isShiny = (liveRec.Shiny == true or liveRec.IsShiny == true or entry.Shiny == true)
            local label = (isShiny and "★ " or "") .. entry.UnitName
            if trait then
                table.insert(lines, string.format("%s: Lv. %d [%s]", label, math.floor(lvl), trait))
            else
                table.insert(lines, string.format("%s: Lv. %d", label, math.floor(lvl)))
            end
        end
    end
    if #lines == 0 then return "No equipped unit data" end
    return table.concat(lines, "\n")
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
        local placedFolder = workspace:FindFirstChild("UnitsPlaced")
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
                        sumD = sumD + math.max(0, math.floor(tonumber(td.Value)))
                    end
                    local tk = tonumber(u:GetAttribute("Eliminations")) or tonumber(u:GetAttribute("Takedowns")) or 0
                    sumK = sumK + math.max(0, math.floor(tk))
                end
            end
        end
        if dmg == nil then dmg = sumD end
        if kills == nil then kills = sumK end
    end
    return dmg or 0, kills or 0
end

local function getMacroLabel()
    local g = (getgenv and getgenv()) or _G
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
        table.insert(fields, { name = "Balances", value = truncateField(balText, 1024), inline = false })
    end

    local rewText = (type(opts.rewardsText) == "string" and opts.rewardsText ~= "")
        and opts.rewardsText or "No rewards reported"
    table.insert(fields, { name = "Rewards", value = truncateField(rewText, 1024), inline = false })

    local dropsText = (type(opts.dropsText) == "string" and opts.dropsText ~= "")
        and opts.dropsText or "None"
    table.insert(fields, { name = "Units / Equipment", value = truncateField(dropsText, 1024), inline = false })

    if type(opts.statsText) == "string" and opts.statsText ~= "" then
        table.insert(fields, { name = "Match stats", value = truncateField(opts.statsText, 1024), inline = false })
    end

    table.insert(fields, { name = "Player", value = truncateField(buildPlayerText(prof), 1024), inline = false })

    local unitsText = buildEquippedUnitsText(prof)
    if unitsText ~= "" then
        table.insert(fields, { name = "Units", value = truncateField(unitsText, 1024), inline = false })
    end

    return {
        title = opts.title or "VICTORY - Anime Reborn",
        description = opts.description or "**Ruined Ant Cave** - T6 Portal - Challenge: None",
        color = opts.color or 0x57F287,
        fields = fields,
        footer = { text = "PoloskaHub" },
    }
end

local function sendTier7DropWebhookSync(newT7List, dropCount, meta)
    if not CONFIG.WebhookOnTier7 then return false end
    meta = meta or {}
    local prof = meta.prof or getLocalProfile()
    local _, t7Count = getInventoryPortalCounts(prof)

    local dropLines = {}
    if type(newT7List) == "table" and #newT7List > 0 then
        for _, rec in ipairs(newT7List) do
            table.insert(dropLines, "**Portal: T7 Ruined Ant Cave Portal**\n" .. formatPortalExtra(rec.extra))
        end
    else
        local actualDrops = math.max(tonumber(dropCount) or 1, 1)
        table.insert(dropLines, string.format("**Portal: T7 Ruined Ant Cave Portal x%d**", actualDrops))
    end
    if type(meta.dropsText) == "string" and meta.dropsText ~= "" and meta.dropsText ~= "None" then
        table.insert(dropLines, meta.dropsText)
    end

    local ping, allowedMentions = getPingText()
    local actualDrops = math.max(tonumber(dropCount) or 0, type(newT7List) == "table" and #newT7List or 0, 1)
    local contentText = (ping ~= "")
        and string.format("%s **TIER 7 PORTAL DROPPED (+%d)** (Total T7: **%d**)", ping, actualDrops, t7Count)
        or nil

    local embed = buildPoloskaMatchEmbed({
        prof = prof,
        title = meta.title or "TIER 7 DROP! - Anime Reborn",
        description = meta.description or "**Ruined Ant Cave** - T6 Portal",
        color = 16766720, -- Gold
        rewardsText = (type(meta.rewardsText) == "string" and meta.rewardsText ~= "")
            and meta.rewardsText
            or string.format("**+%d T7 Ruined Ant Cave Portal [%s]**", actualDrops, fmtInt(t7Count)),
        dropsText = table.concat(dropLines, "\n"),
        statsText = meta.statsText,
    })

    local ok, reason = sendDiscordWebhookSync(embed, contentText, true, allowedMentions)
    logLine("Tier 7 Discord webhook -> " .. (ok and "SENT!" or ("FAILED: " .. tostring(reason))))
    return ok
end

-- ============================================================================
-- 6. COMPACT DRAGGABLE HUD
-- ============================================================================
local function updateHud(statusText, detailText)
    if hudRefs.status and statusText then
        pcall(function() hudRefs.status.Text = tostring(statusText) end)
    end
    if hudRefs.detail and detailText then
        pcall(function() hudRefs.detail.Text = tostring(detailText) end)
    end
end

local function buildHud(modeLabel)
    local parentGui = nil
    pcall(function() parentGui = (gethui and gethui()) or CoreGui end)
    if not parentGui then
        parentGui = LocalPlayer:WaitForChild("PlayerGui", 10)
    end
    if not parentGui then return end

    local sg = Instance.new("ScreenGui")
    sg.Name = "AntPortalT6HUD"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 10000
    sg.Parent = parentGui
    hudGui = sg

    local main = Instance.new("Frame")
    main.Name = "Main"
    main.Size = UDim2.fromOffset(308, 128)
    main.Position = UDim2.new(0, 14, 0, 68)
    main.BackgroundColor3 = Color3.fromRGB(16, 17, 23)
    main.BackgroundTransparency = 0.08
    main.BorderSizePixel = 0
    main.Active = true
    main.Parent = sg

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = main

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(214, 165, 45)
    stroke.Thickness = 1.2
    stroke.Transparency = 0.25
    stroke.Parent = main

    -- Top bar (draggable)
    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 24)
    header.BackgroundColor3 = Color3.fromRGB(26, 28, 38)
    header.BorderSizePixel = 0
    header.Parent = main
    local hCorner = Instance.new("UICorner")
    hCorner.CornerRadius = UDim.new(0, 8)
    hCorner.Parent = header

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -34, 1, 0)
    title.Position = UDim2.fromOffset(8, 0)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 12
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = Color3.fromRGB(255, 214, 92)
    title.Text = "ANT T6 LOOPER [" .. tostring(modeLabel) .. "]"
    title.Parent = header

    local minBtn = Instance.new("TextButton")
    minBtn.Size = UDim2.fromOffset(22, 18)
    minBtn.Position = UDim2.new(1, -26, 0, 3)
    minBtn.BackgroundColor3 = Color3.fromRGB(44, 47, 62)
    minBtn.Font = Enum.Font.GothamBold
    minBtn.TextSize = 12
    minBtn.TextColor3 = Color3.fromRGB(220, 224, 235)
    minBtn.Text = "-"
    minBtn.Parent = header
    local minCorner = Instance.new("UICorner")
    minCorner.CornerRadius = UDim.new(0, 4)
    minCorner.Parent = minBtn

    local body = Instance.new("Frame")
    body.Size = UDim2.new(1, -14, 1, -28)
    body.Position = UDim2.fromOffset(7, 26)
    body.BackgroundTransparency = 1
    body.Parent = main

    local statusLbl = Instance.new("TextLabel")
    statusLbl.Size = UDim2.new(1, 0, 0, 18)
    statusLbl.BackgroundTransparency = 1
    statusLbl.Font = Enum.Font.GothamSemibold
    statusLbl.TextSize = 11
    statusLbl.TextXAlignment = Enum.TextXAlignment.Left
    statusLbl.TextColor3 = Color3.fromRGB(130, 235, 165)
    statusLbl.Text = "Initializing..."
    statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
    statusLbl.Parent = body

    local detailLbl = Instance.new("TextLabel")
    detailLbl.Size = UDim2.new(1, 0, 0, 48)
    detailLbl.Position = UDim2.fromOffset(0, 19)
    detailLbl.BackgroundTransparency = 1
    detailLbl.Font = Enum.Font.Gotham
    detailLbl.TextSize = 11
    detailLbl.TextXAlignment = Enum.TextXAlignment.Left
    detailLbl.TextYAlignment = Enum.TextYAlignment.Top
    detailLbl.TextWrapped = true
    detailLbl.TextColor3 = Color3.fromRGB(215, 220, 232)
    detailLbl.Text = "Waiting for profile..."
    detailLbl.Parent = body

    local btnRow = Instance.new("Frame")
    btnRow.Size = UDim2.new(1, 0, 0, 24)
    btnRow.Position = UDim2.new(0, 0, 1, -26)
    btnRow.BackgroundTransparency = 1
    btnRow.Parent = body

    local function makeBtn(text, posScale, sizeScale, bgCol)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(sizeScale, -4, 1, 0)
        b.Position = UDim2.new(posScale, 2, 0, 0)
        b.BackgroundColor3 = bgCol
        b.Font = Enum.Font.GothamBold
        b.TextSize = 10
        b.TextColor3 = Color3.fromRGB(245, 247, 252)
        b.Text = text
        b.Parent = btnRow
        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 5)
        btnCorner.Parent = b
        return b
    end

    local toggleBtn = makeBtn("RUNNING", 0.00, 0.27, Color3.fromRGB(36, 132, 74))
    local renderBtn = makeBtn(
        CONFIG.Disable3DRender and "3D: OFF" or "3D: ON",
        0.27,
        0.25,
        CONFIG.Disable3DRender and Color3.fromRGB(120, 60, 190) or Color3.fromRGB(65, 95, 175)
    )
    local testWhBtn = makeBtn("TEST WH", 0.52, 0.26, Color3.fromRGB(170, 122, 24))
    local stopBtn   = makeBtn("STOP", 0.78, 0.22, Color3.fromRGB(152, 46, 52))

    hudRefs.status = statusLbl
    hudRefs.detail = detailLbl
    hudRefs.toggle = toggleBtn
    hudRefs.render = renderBtn

    -- Dragging
    local dragging, dragStart, startPos = false, nil, nil
    trackConn(header.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = inp.Position
            startPos = main.Position
        end
    end))
    trackConn(UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local delta = inp.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
    trackConn(UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))

    local collapsed = false
    trackConn(minBtn.Activated:Connect(function()
        collapsed = not collapsed
        body.Visible = not collapsed
        main.Size = collapsed and UDim2.fromOffset(308, 24) or UDim2.fromOffset(308, 128)
        minBtn.Text = collapsed and "+" or "-"
    end))

    trackConn(toggleBtn.Activated:Connect(function()
        CONFIG.Enabled = not CONFIG.Enabled
        toggleBtn.Text = CONFIG.Enabled and "RUNNING" or "PAUSED"
        toggleBtn.BackgroundColor3 = CONFIG.Enabled and Color3.fromRGB(36, 132, 74) or Color3.fromRGB(120, 92, 34)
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
        pcall(function() RunService:Set3dRenderingEnabled(not CONFIG.Disable3DRender) end)
        renderBtn.Text = CONFIG.Disable3DRender and "3D: OFF" or "3D: ON"
        renderBtn.BackgroundColor3 = CONFIG.Disable3DRender and Color3.fromRGB(120, 60, 190) or Color3.fromRGB(65, 95, 175)
        logLine(CONFIG.Disable3DRender and "3D render OFF (blackout + GC pulse)" or "3D render ON")
    end))

    trackConn(testWhBtn.Activated:Connect(function()
        if not getWebhookUrl(false) then
            updateHud("No getgenv().webhook set!", nil)
            logLine("Test webhook failed: getgenv().webhook is not set")
            return
        end
        testWhBtn.Text = "SENDING..."
        task.spawn(function()
            local prof = getLocalProfile()
            local testFields = {
                { name = "Balances", value = truncateField(buildBalancesText(prof), 1024), inline = false },
                { name = "Player", value = truncateField(buildPlayerText(prof), 1024), inline = false },
                { name = "Units", value = truncateField(buildEquippedUnitsText(prof), 1024), inline = false },
            }
            local ok, reason = sendDiscordWebhookSync({
                title = "Webhook test - Anime Reborn",
                description = "Connection successful. Victory results and Tier 7 / Shiny drop alerts are enabled.",
                color = 0x57F287,
                fields = testFields,
                footer = { text = "PoloskaHub" },
            }, nil, false)
            if alive and testWhBtn and testWhBtn.Parent then
                testWhBtn.Text = ok and "SENT OK!" or "FAILED!"
                task.delay(2.0, function()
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
end

-- ============================================================================
-- 7. LOBBY MODE — AUTO OPEN & START T6 RUINED ANT CAVE PORTAL
-- ============================================================================
local function findMyOpenPortal()
    local portalsFolder = workspace:FindFirstChild("Portals")
    if not portalsFolder then return nil end
    for _, p in ipairs(portalsFolder:GetChildren()) do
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
    if not (uiComm and uiComm:IsA("RemoteEvent")) then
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
            task.wait(0.5)
            continue
        end

        prof = prof or getLocalProfile()
        if not prof then
            task.wait(0.5)
            continue
        end
        if not t7SnapshotReady then
            initT7Snapshot(prof)
        end

        local t6Count, t7Count = getInventoryPortalCounts(prof)

        -- 1. Check if we already have an open host portal in workspace.Portals
        local openPortal = findMyOpenPortal()
        if openPortal then
            local pName = openPortal.Name
            startAttempts = startAttempts + 1
            updateHud(
                "Starting open portal...",
                string.format("Portal: %s (try #%d)\nT6 Left: %d | T7 Owned: %d", pName, startAttempts, t6Count, t7Count)
            )
            logLine(string.format("Firing Portal/StartGame for %s (attempt %d)", pName, startAttempts))
            pcall(function()
                uiComm:FireServer("Portal/StartGame", pName)
            end)

            -- Wait for teleport or portal close (up to 6s)
            local waitEnd = os.clock() + 6.0
            while alive and CONFIG.Enabled and os.clock() < waitEnd do
                if not findMyOpenPortal() then
                    break
                end
                task.wait(0.35)
            end

            -- If stuck in same portal for 4+ tries, leave and reopen cleanly
            if alive and startAttempts >= 4 and findMyOpenPortal() == openPortal then
                logLine("Portal start stuck after 4 tries -> leaving & reopening")
                pcall(function() uiComm:FireServer("Portal/Leave", pName) end)
                startAttempts = 0
                task.wait(1.5)
            end
            continue
        end

        startAttempts = 0

        -- 2. Find best T6_RuinedAntCavePortal in Inventory.Items (NEVER T7!)
        local bestUuid, bestInfo = pickBestPortalUUID(prof, nil)
        if not bestUuid then
            updateHud(
                "NO T6 PORTALS LEFT",
                string.format("T6: %d | T7 Owned: %d\nWaiting for T6 portal in inventory...", t6Count, t7Count)
            )
            if not notifiedEmpty then
                notifiedEmpty = true
                logLine(string.format("No %s available in Inventory.Items (T7 owned: %d)", TARGET_T6_NAME, t7Count))
            end
            task.wait(3.0)
            continue
        end

        notifiedEmpty = false

        -- 3. Wait for character HumanoidRootPart
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then
            updateHud("Waiting for Character...", "Spawning in Lobby")
            task.wait(0.5)
            continue
        end

        -- 4. Open Portal (verified via ReplicatedStorage.Libs.ItemsUI.Live L1304-1315)
        if os.clock() - lastOpenAttempt < 2.0 then
            task.wait(0.3)
            continue
        end
        lastOpenAttempt = os.clock()

        local spawnOffset = CFrame.new(0, 5, -5)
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
            string.format("Challenge: %s | +%s / -%s\nT6 Left: %d | T7 Owned: %d", chStr, buffStr, debuffStr, t6Count, t7Count)
        )
        logLine(string.format(
            "Opening %s (uuid=%s, challenge=%s, buff=%s, debuff=%s, onlyFriends=%s)",
            bestInfo.name, tostring(bestUuid), chStr, buffStr, debuffStr, tostring(CONFIG.OnlyFriends)
        ))

        pcall(function()
            uiComm:FireServer("Portal/OpenPortal", bestUuid, spawnCF, CONFIG.OnlyFriends == true)
        end)

        -- 5. Wait up to 8s for portal to spawn in workspace.Portals
        local appeared = nil
        local waitEnd = os.clock() + 8.0
        while alive and os.clock() < waitEnd do
            appeared = findMyOpenPortal()
            if appeared then break end
            task.wait(0.2)
        end

        if appeared then
            task.wait(0.35)
            logLine("Portal spawned: " .. appeared.Name .. " -> firing Portal/StartGame")
            pcall(function()
                uiComm:FireServer("Portal/StartGame", appeared.Name)
            end)
            task.wait(2.5)
        else
            logLine("Portal did not appear within 8s -> retrying")
            task.wait(1.5)
        end
    end
end

-- ============================================================================
-- 8. MATCH MODE — AUTO-START + VICTORY & TIER 7 WEBHOOK + NEXT T6 PORTAL LOOPER
-- ============================================================================
local ITEM_DISPLAY_FALLBACK = {
    ["T1_RuinedAntCavePortal"] = "T1 Ruined Ant Cave Portal",
    ["T2_RuinedAntCavePortal"] = "T2 Ruined Ant Cave Portal",
    ["T3_RuinedAntCavePortal"] = "T3 Ruined Ant Cave Portal",
    ["T4_RuinedAntCavePortal"] = "T4 Ruined Ant Cave Portal",
    ["T5_RuinedAntCavePortal"] = "T5 Ruined Ant Cave Portal",
    ["T6_RuinedAntCavePortal"] = "T6 Ruined Ant Cave Portal",
    ["T7_RuinedAntCavePortal"] = "T7 Ruined Ant Cave Portal",
    ["OrangeStar"] = "Orange Star",
    ["BlueStar"] = "Blue Star",
    ["GreenStar"] = "Green Star",
    ["PurpleStar"] = "Purple Star",
    ["RedStar"] = "Red Star",
    ["DreamKey"] = "Dream Key",
    ["TraitCrystal"] = "Trait Crystal",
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
    if keyStr == "" then
        return "Ruined Ant Cave Portal"
    end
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
                return string.format("T%d %s", tier, disp)
            end
            return disp
        end
    end
    return formatItemDisplayName(keyStr)
end

local function parseEndGameRewards(rewards, starRewards, unitDrops, xpGain, prof)
    local dropLines = {}
    local t7RewardCount = 0
    local beruDrops = {}
    local shinyDrops = {}

    local curMap, itemMap = getOwnedCounts(prof)
    local invUnits = nil
    if prof then
        local okI, inv = pcall(function() return prof:GetField("Inventory") end)
        if okI and type(inv) == "table" and type(inv.Units) == "table" then
            invUnits = inv.Units
        end
    end

    local resolvedUnitCount = {}
    if type(unitDrops) == "table" then
        for _, u in ipairs(unitDrops) do
            local uName, isShiny, traitStr = nil, false, nil
            if type(u) == "string" then
                local rec = invUnits and invUnits[u]
                if type(rec) == "table" then
                    uName = tostring(rec.UnitName or rec.Name or u)
                    isShiny = (rec.Shiny == true or rec.IsShiny == true)
                    if type(rec.Trait) == "string" and rec.Trait ~= "" then
                        traitStr = rec.Trait
                    end
                else
                    uName = u
                end
            elseif type(u) == "table" then
                uName = tostring(u.UnitName or u.Name or "")
                isShiny = (u.Shiny == true or u.IsShiny == true)
                if type(u.Trait) == "string" and u.Trait ~= "" then
                    traitStr = u.Trait
                end
                if type(u.UUID) == "string" and invUnits and type(invUnits[u.UUID]) == "table" then
                    local rec = invUnits[u.UUID]
                    if uName == "" then uName = tostring(rec.UnitName or rec.Name or u.UUID) end
                    if not isShiny then isShiny = (rec.Shiny == true or rec.IsShiny == true) end
                    if (not traitStr) and type(rec.Trait) == "string" and rec.Trait ~= "" then
                        traitStr = rec.Trait
                    end
                end
            end
            if uName and uName ~= "" then
                resolvedUnitCount[uName] = (resolvedUnitCount[uName] or 0) + 1
                local suffix = traitStr and (" [" .. traitStr .. "]") or ""
                if isShiny then
                    table.insert(shinyDrops, "SHINY " .. uName .. suffix)
                    table.insert(dropLines, "**SHINY Unit: " .. uName .. suffix .. "**")
                else
                    table.insert(dropLines, "Unit: " .. uName .. suffix)
                end
                if string.find(string.lower(uName), "beru", 1, true) then
                    table.insert(beruDrops, isShiny and ("SHINY " .. uName .. suffix) or (uName .. suffix))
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
                            or (type(v) == "table" and math.max(1, tonumber(v.Count or v.Amount) or 1))
                            or 0
                        if cnt > 0 then
                            if keyStr == TARGET_T7_NAME then
                                t7RewardCount = t7RewardCount + cnt
                            end
                            itemTotals[keyStr] = (itemTotals[keyStr] or 0) + cnt
                        elseif type(v) == "string" and v ~= "" then
                            table.insert(extraRewardLines, v)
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
                            local used = math.min(rem, resolvedUnitCount[keyStr])
                            resolvedUnitCount[keyStr] = resolvedUnitCount[keyStr] - used
                            rem = rem - used
                        end
                        if rem > 0 then
                            table.insert(shinyDrops, "SHINY " .. keyStr)
                            local mult = rem > 1 and (" x" .. fmtInt(rem)) or ""
                            table.insert(dropLines, "**SHINY Unit: " .. keyStr .. mult .. "**")
                            if string.find(string.lower(keyStr), "beru", 1, true) then
                                table.insert(beruDrops, "SHINY " .. keyStr)
                            end
                        end
                    elseif cat == "Units" then
                        local cnt = (type(v) == "number" and v > 0) and v or ((type(v) == "string") and 1 or 0)
                        local uKey = (type(v) == "string") and v or keyStr
                        if resolvedUnitCount[uKey] and resolvedUnitCount[uKey] > 0 then
                            local used = math.min(cnt, resolvedUnitCount[uKey])
                            resolvedUnitCount[uKey] = resolvedUnitCount[uKey] - used
                            cnt = cnt - used
                        end
                        if cnt > 0 then
                            local mult = cnt > 1 and (" x" .. fmtInt(cnt)) or ""
                            table.insert(dropLines, "Unit: " .. uKey .. mult)
                            if string.find(string.lower(uKey), "beru", 1, true) then
                                table.insert(beruDrops, uKey)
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

    -- Priority currencies first (Gems, Gold, then any others sorted)
    local curOrder = { "Gems", "Gold" }
    local seenCur = {}
    local function pushCurrency(k)
        local amt = currencyTotals[k]
        if not amt or amt <= 0 or seenCur[k] then return end
        seenCur[k] = true
        local owned = curMap[k]
        local suffix = owned and (" **[" .. fmtInt(owned) .. "]**") or ""
        table.insert(rewardLines, string.format("+%s %s%s", fmtInt(amt), k, suffix))
    end
    for _, k in ipairs(curOrder) do pushCurrency(k) end
    local restCur = {}
    for k in pairs(currencyTotals) do
        if not seenCur[k] then table.insert(restCur, k) end
    end
    table.sort(restCur)
    for _, k in ipairs(restCur) do pushCurrency(k) end

    -- Player EXP line right after currencies (matches PoloskaHub layout)
    local xpNum = math.floor(tonumber(xpGain) or 0)
    if xpNum > 0 then
        table.insert(rewardLines, string.format("+%s Player EXP", fmtInt(xpNum)))
    end

    -- Item rewards (T7 Portal first, then T6 Portal, Dream Key, Trait Crystal, then rest sorted)
    local itemPriority = {
        [TARGET_T7_NAME] = 1,
        [TARGET_T6_NAME] = 2,
        ["DreamKey"] = 3,
        ["TraitCrystal"] = 4,
    }
    local itKeys = {}
    for k in pairs(itemTotals) do table.insert(itKeys, k) end
    table.sort(itKeys, function(a, b)
        local pa = itemPriority[a] or 50
        local pb = itemPriority[b] or 50
        if pa ~= pb then return pa < pb end
        return a < b
    end)
    for _, k in ipairs(itKeys) do
        local disp = formatItemDisplayName(k)
        local owned = itemMap[k] or itemMap[disp]
        local suffix = owned and (" **[" .. fmtInt(owned) .. "]**") or ""
        if k == TARGET_T7_NAME or k == "DreamKey" then
            table.insert(rewardLines, string.format("**+%s %s**%s", fmtInt(itemTotals[k]), disp, suffix))
        else
            table.insert(rewardLines, string.format("+%s %s%s", fmtInt(itemTotals[k]), disp, suffix))
        end
    end
    for _, s in ipairs(extraRewardLines) do
        table.insert(rewardLines, s)
    end

    local rewardsText = (#rewardLines > 0) and table.concat(rewardLines, "\n") or "No rewards reported"
    local dropsText = (#dropLines > 0) and table.concat(dropLines, "\n") or "None"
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

    local voteEvent     = events and events:WaitForChild("VoteEvent", 15)
    local endGameEvent  = events and events:WaitForChild("EndGame", 15)
    local chooseEvent   = events and events:WaitForChild("ChooseItem", 15)
    local lobbyTpEvent  = events and events:WaitForChild("LobbyTeleport", 15)

    local function gsGet(key, fallback)
        if gameStore and type(gameStore.get) == "function" then
            local ok, val = pcall(gameStore.get, key)
            if ok and val ~= nil then return val end
        end
        return fallback
    end

    -- Wait for profile & record initial T7 UUID snapshot BEFORE EndGame can happen
    local prof = waitForProfileAndItems(20)
    if prof then
        initT7Snapshot(prof)
    end

    -- Per-run state
    local runHandled = false
    local runFinishedAt = 0
    local runStartAt = os.clock()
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
        runStartAt = os.clock()
        nextVotedForRun = false
        chooseHandledForRun = false
        choosePickedAt = 0
        chooseInProgress = false
        sawGameFinishedTrue = false
        highestWaveSeen = 0
        logLine("New portal run detected (" .. tostring(reason) .. ") -> state reset")
    end

    local function requestLobbyReturn(reason)
        if not (lobbyTpEvent and lobbyTpEvent:IsA("RemoteEvent")) then return false end
        if os.clock() - lastLobbyTpAt < 6.0 then return false end
        lastLobbyTpAt = os.clock()
        logLine("Teleporting to Lobby (" .. tostring(reason) .. ")")
        updateHud("Returning to Lobby...", tostring(reason))
        pcall(function() lobbyTpEvent:FireServer("request") end)
        return true
    end

    -- 1. ChooseItem.OnClientEvent handler — intercepts the "Next Portal" picker!
    --    Verified via StarterGui.LocalGUIServices.QuickItemInventory L56-175.
    if chooseEvent and chooseEvent:IsA("RemoteEvent") then
        trackConn(chooseEvent.OnClientEvent:Connect(function(filterTable, opts)
            if not alive then return end
            -- Server sent Close signal -> nothing to pick
            if type(opts) == "table" and opts.Close == true then
                return
            end
            if not CONFIG.Enabled then
                logLine("ChooseItem received while PAUSED -> letting user pick manually")
                return
            end
            if chooseInProgress then
                return
            end
            chooseInProgress = true

            task.spawn(function()
                local okCh, errCh = pcall(function()
                    -- Wait up to 8s if EndGame T7 webhook is still transmitting synchronously
                    local wEnd = os.clock() + 8.0
                    while alive and endGameWebhookBusy and os.clock() < wEnd do
                        task.wait(0.1)
                    end
                    if not alive then return end

                    -- Brief settle so QuickItemInventory finishes opening before we reply
                    task.wait(0.35)
                    if not (alive and CONFIG.Enabled) then return end

                    if stopTriggeredByT7 then
                        logLine("ChooseItem cancelled: StopOnTier7 is active")
                        pcall(function() chooseEvent:FireServer(nil, "Cancel") end)
                        hideQuickItemInventoryUI()
                        if CONFIG.LobbyOnStop then
                            task.wait(0.4)
                            requestLobbyReturn("Tier 7 dropped (LobbyOnStop)")
                        end
                        return
                    end

                    local p = getLocalProfile()
                    local bestUuid, bestInfo, t6Avail = pickBestPortalUUID(p, filterTable)
                    if bestUuid then
                        chooseHandledForRun = true
                        choosePickedAt = os.clock()
                        local ch = tostring(bestInfo.extra and bestInfo.extra.Challenge or "None")
                        local bf = tostring(bestInfo.extra and bestInfo.extra.Buff or "-")
                        local db = tostring(bestInfo.extra and bestInfo.extra.Debuff or "-")
                        logLine(string.format(
                            "ChooseItem -> picked %s (uuid=%s, challenge=%s, +%s/-%s, pool=%d)",
                            bestInfo.name, tostring(bestUuid), ch, bf, db, t6Avail
                        ))
                        updateHud(
                            "Selected Next T6 Portal!",
                            string.format("Challenge: %s (+%s / -%s)\nWaiting for next portal to start...", ch, bf, db)
                        )
                        pcall(function()
                            chooseEvent:FireServer(bestUuid)
                        end)
                        task.delay(0.25, hideQuickItemInventoryUI)
                    else
                        logLine("ChooseItem -> NO T6_RuinedAntCavePortal left! Cancelling picker & returning to Lobby")
                        updateHud("NO T6 PORTALS LEFT", "Cancelled Next Portal -> Lobby")
                        pcall(function()
                            chooseEvent:FireServer(nil, "Cancel")
                        end)
                        task.delay(0.25, hideQuickItemInventoryUI)
                        task.delay(1.0, function()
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

    -- 2. EndGame.OnClientEvent handler — Tier 7 detection + Webhook + Vote "Next"
    --    Verified via StarterGui.LocalGUIServices.MatchHud.EndScreen L5049 & GameEndUI L366-376.
    if endGameEvent and endGameEvent:IsA("RemoteEvent") then
        trackConn(endGameEvent.OnClientEvent:Connect(function(won, elapsed, stars, rewards, starRewards, xp, unitDrops, starsMet)
            if not alive or runHandled then return end
            runHandled = true
            runFinishedAt = os.clock()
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
            local durSec = tonumber(elapsed) or (os.clock() - runStartAt)
            local portalName = tostring(gsGet("PortalName", TARGET_T6_NAME))
            local portalLabel = formatPortalDisplayName(portalName)
            local mapName = tostring(gsGet("MapName", "Ant Cave (Ruined)"))
            local challengeStr = tostring(gsGet("CurrentChallenges", ""))
            if challengeStr == "" then challengeStr = "None" end
            local starCount = tonumber(stars) or 0
            local xpGain = tonumber(xp) or 0
            local isWin = (won == true)
            local matchDmg, matchKills = readMatchDamageAndKills()

            logLine(string.format(
                "EndGame: %s | %s | W%d/%d | %s | DMG %s | Kills %s | HP %d/%d | Stars=%d | Challenge: %s",
                isWin and "VICTORY" or "DEFEAT", portalLabel, waveNow, maxWaves, fmtDuration(durSec), fmtInt(matchDmg), fmtInt(matchKills), baseHp, baseMaxHp, starCount, challengeStr
            ))

            task.spawn(function()
                local okMain, errMain = pcall(function()
                    -- Wait briefly for DataAPIReplicator to sync new Inventory.Items & Inventory.Units
                    task.wait(0.5)
                    local p = getLocalProfile()

                    -- If unitDrops contains newly awarded unit UUIDs, wait up to ~1.0s for Inventory.Units replication
                    if type(unitDrops) == "table" and #unitDrops > 0 then
                        for _ = 1, 4 do
                            local okI, inv = pcall(function() return p and p:GetField("Inventory") end)
                            local invUnits = (okI and type(inv) == "table" and type(inv.Units) == "table") and inv.Units or nil
                            local allFound = (invUnits ~= nil)
                            if allFound then
                                for _, u in ipairs(unitDrops) do
                                    if type(u) == "string" and not invUnits[u] then
                                        allFound = false
                                        break
                                    end
                                end
                            end
                            if allFound then break end
                            task.wait(0.25)
                            p = getLocalProfile() or p
                        end
                    end

                    local rewardsText, dropsText, t7RewardCount, beruDrops, shinyDrops = parseEndGameRewards(rewards, starRewards, unitDrops, xpGain, p)
                    local newT7List, t6Count, t7Count = scanNewT7Portals(p)

                    -- If rewards reported a T7 drop but Inventory.Items hasn't replicated the UUID yet, poll up to 2.2s
                    if t7RewardCount > 0 and #newT7List == 0 then
                        local pollEnd = os.clock() + 2.2
                        while alive and os.clock() < pollEnd do
                            task.wait(0.25)
                            newT7List, t6Count, t7Count = scanNewT7Portals(p)
                            if #newT7List > 0 then break end
                        end
                    end

                    local totalNewT7 = math.max(t7RewardCount, #newT7List)
                    local wrPct = math.floor((sessionWins / math.max(1, sessionWins + sessionLosses)) * 100 + 0.5)
                    local outcomeWord = isWin and "VICTORY" or "DEFEAT"
                    local matchDesc = string.format(
                        "**%s** - %s - Wave %d/%d - %s",
                        mapName,
                        portalLabel,
                        waveNow,
                        maxWaves,
                        challengeStr ~= "None" and ("Challenge: " .. challengeStr) or "Normal"
                    )
                    local statsText = table.concat({
                        "Time: **" .. fmtDuration(durSec) .. "**",
                        "Damage: **" .. fmtInt(matchDmg) .. "**",
                        "Kills: **" .. fmtInt(matchKills) .. "**",
                        "Macro: `" .. getMacroLabel() .. "`",
                        string.format("Session: **%dW / %dL (%d%%)**", sessionWins, sessionLosses, wrPct),
                    }, "\n")

                    local mainUrl = getWebhookUrl(false)
                    local t7Url = getWebhookUrl(true)
                    local distinctT7Hook = (mainUrl ~= nil and t7Url ~= nil and mainUrl ~= t7Url)
                    local sentToMainChannel = false

                    if totalNewT7 > 0 then
                        sessionT7Drops = sessionT7Drops + totalNewT7
                        logLine(string.format("!!! TIER 7 PORTAL DROP (+%d) — TOTAL T7: %d !!!", totalNewT7, t7Count))
                        updateHud(
                            string.format("TIER 7 DROPPED (+%d)!!", totalNewT7),
                            string.format("Total T7: %d | T6 Left: %d\nSending Discord webhook...", t7Count, t6Count)
                        )
                        sendTier7DropWebhookSync(newT7List, totalNewT7, {
                            prof = p,
                            title = string.format("TIER 7 DROP! %s - Anime Reborn", outcomeWord),
                            description = matchDesc,
                            rewardsText = rewardsText,
                            dropsText = dropsText,
                            statsText = statsText,
                        })
                        if not distinctT7Hook then
                            sentToMainChannel = true
                        end
                        if CONFIG.StopOnTier7 then
                            stopTriggeredByT7 = true
                            CONFIG.Enabled = false
                            if hudRefs.toggle then
                                pcall(function()
                                    hudRefs.toggle.Text = "T7 STOP"
                                    hudRefs.toggle.BackgroundColor3 = Color3.fromRGB(170, 122, 24)
                                end)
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
                            title = string.format("SHINY DROP! %s - Anime Reborn", outcomeWord)
                            color = 16766720 -- Gold
                            if ping ~= "" then
                                contentText = ping .. " **SHINY DROP:** " .. table.concat(shinyDrops, ", ")
                                allowedMentions = pingAllowed
                            end
                        elseif CONFIG.WebhookOnBeru and hasBeru then
                            title = string.format("BERU DROP! %s - Anime Reborn", outcomeWord)
                            color = 10181046 -- Purple
                        elseif isWin then
                            title = "VICTORY - Anime Reborn"
                            color = 0x57F287 -- PoloskaHub Emerald Green
                        else
                            title = "DEFEAT - Anime Reborn"
                            color = 0xED4245 -- PoloskaHub Red
                        end

                        local embed = buildPoloskaMatchEmbed({
                            prof = p,
                            title = title,
                            description = matchDesc,
                            color = color,
                            rewardsText = rewardsText,
                            dropsText = dropsText,
                            statsText = statsText,
                        })
                        local okWh, reasonWh = sendDiscordWebhookSync(embed, contentText, false, allowedMentions)
                        logLine(string.format("EndGame Discord webhook (%s) -> %s", outcomeWord, okWh and "SENT!" or ("FAILED: " .. tostring(reasonWh))))
                    end
                end)
                if not okMain then
                    logLine("EndGame handler error: " .. tostring(errMain))
                end
                endGameWebhookBusy = false

                if not alive then return end
                if stopTriggeredByT7 then
                    if CONFIG.LobbyOnStop then
                        task.wait(0.6)
                        requestLobbyReturn("Tier 7 dropped (LobbyOnStop)")
                    end
                    return
                end
                if not CONFIG.Enabled then return end

                -- Transition logic:
                --   Victory + Portal match + have T6 portal -> Vote "Next" (triggers ChooseItem!)
                --   Defeat or out of T6 portals -> LobbyTeleport
                local p2 = getLocalProfile()
                local nextUuid = pickBestPortalUUID(p2, nil)
                local gameType = tostring(gsGet("GameType", "Portal"))

                if won and gameType == "Portal" and nextUuid then
                    -- Wait briefly for Votes.GameFinish to exist
                    local votesFolder = ReplicatedStorage:FindFirstChild("Votes")
                    local gfEnd = os.clock() + 4.0
                    while alive and os.clock() < gfEnd do
                        if votesFolder and votesFolder:FindFirstChild("GameFinish") then
                            break
                        end
                        votesFolder = ReplicatedStorage:FindFirstChild("Votes")
                        task.wait(0.15)
                    end
                    if alive and CONFIG.Enabled and voteEvent and voteEvent:IsA("RemoteEvent") then
                        nextVotedForRun = true
                        updateHud("Voting Next Portal...", "Waiting for ChooseItem picker")
                        logLine("Firing VoteEvent('GameFinish', 'Next')")
                        pcall(function()
                            voteEvent:FireServer("GameFinish", "Next")
                        end)
                    end
                elseif not won then
                    updateHud("Defeat -> Returning to Lobby", "Will reopen T6 portal from Lobby")
                    task.wait(1.0)
                    if alive and CONFIG.Enabled then
                        requestLobbyReturn("Defeat in Portal (Replay unavailable)")
                    end
                elseif not nextUuid then
                    updateHud("No T6 Portals Left", "Returning to Lobby")
                    task.wait(1.0)
                    if alive and CONFIG.Enabled then
                        requestLobbyReturn("No T6 portals left after Victory")
                    end
                end
            end)
        end))
    end

    -- 3. Background safety-net loop:
    --    - Auto-vote StartVoteRequest before wave 1 (if CONFIG.AutoStart == true)
    --    - Detect in-place match reset after ChooseItem succeeds
    --    - Background T7 Inventory.Items diff watcher (catches T7 even if EndGame ever missed)
    --    - Timeout fallback to LobbyTeleport if "Next" hangs
    --    - Live HUD refresh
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

        -- Detect in-place reset to a new portal match (when Next + ChooseItem keeps same Match server)
        if runHandled and (not endGameWebhookBusy) then
            local flippedOff = sawGameFinishedTrue and (not gameFinished)
            local pickedAndLive = chooseHandledForRun and (os.clock() - choosePickedAt >= 2.0) and (not gameFinished)
            local waveDropped = (highestWaveSeen >= 2) and (curWave <= 1) and (not gameFinished) and ((os.clock() - runFinishedAt) >= 3.0)
            if flippedOff or pickedAndLive or waveDropped then
                resetRunState("GameFinished=false / Wave reset")
            end
        end

        -- Auto-start match before Wave 1 (safe with in-game macro!)
        if CONFIG.Enabled and CONFIG.AutoStart and (not gameStarted) and (not gameFinished) and (not runHandled) then
            if packets and packets.StartVoteRequest and type(packets.StartVoteRequest.Fire) == "function" then
                if os.clock() - lastStartVoteAt >= 2.0 then
                    lastStartVoteAt = os.clock()
                    pcall(function() packets.StartVoteRequest:Fire() end)
                end
            end
        end

        -- Background T7 inventory safety-net check (every 3s while not mid-EndGame webhook)
        if p and t7SnapshotReady and (not endGameWebhookBusy) and (os.clock() - lastBgT7Scan >= 3.0) then
            lastBgT7Scan = os.clock()
            local newT7s, _, t7Now = scanNewT7Portals(p)
            if #newT7s > 0 then
                sessionT7Drops = sessionT7Drops + #newT7s
                logLine(string.format("!!! [BG WATCHER] TIER 7 PORTAL DETECTED (+%d) — TOTAL T7: %d !!!", #newT7s, t7Now))
                task.spawn(function()
                    local dmgNow, killsNow = readMatchDamageAndKills()
                    sendTier7DropWebhookSync(newT7s, #newT7s, {
                        prof = p,
                        title = "TIER 7 DROP! - Anime Reborn",
                        description = string.format("**Ruined Ant Cave** - Wave %d/%d - Inventory Watcher", curWave, maxWaves),
                        statsText = table.concat({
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

        -- Safety timeout: if run finished and Next/ChooseItem didn't start a new portal within NextTimeoutSec
        if CONFIG.Enabled and runHandled and (not endGameWebhookBusy) and (not stopTriggeredByT7) then
            local sinceEnd = os.clock() - runFinishedAt
            if sinceEnd >= CONFIG.NextTimeoutSec then
                logLine(string.format("Next portal timeout (%.0fs since EndGame) -> fallback LobbyTeleport", sinceEnd))
                requestLobbyReturn("Next portal transition timeout")
            elseif nextVotedForRun and (not chooseHandledForRun) and sinceEnd >= 6.0 and sinceEnd < 8.0 then
                -- Re-fire GameFinish Next once if server missed first vote
                if voteEvent and voteEvent:IsA("RemoteEvent") then
                    pcall(function() voteEvent:FireServer("GameFinish", "Next") end)
                end
            end
        end

        -- Live HUD status update
        local t6c, t7c = getInventoryPortalCounts(p)
        local stateStr
        if not CONFIG.Enabled then
            stateStr = stopTriggeredByT7 and "STOPPED: TIER 7 DROPPED!" or "PAUSED (macro untouched)"
        elseif runHandled then
            stateStr = chooseHandledForRun and "Loading next T6 portal..." or "Run finished -> Next T6..."
        elseif not gameStarted then
            stateStr = CONFIG.AutoStart and "Voting Start... (macro ready)" or "Waiting for match start..."
        else
            stateStr = string.format("Wave %d/%d · Macro Active", curWave, maxWaves)
        end

        local shortPortal = (portalName ~= "") and portalName:gsub("_RuinedAntCavePortal", " Ant") or "Ant Portal"
        local detailStr = string.format(
            "%s | Ch: %s\nT6 Left: %d | T7 Owned: %d (+%d)\nSession W:%d / L:%d · WH: %s",
            shortPortal, chStr, t6c, t7c, sessionT7Drops, sessionWins, sessionLosses,
            getWebhookUrl() and "ON" or "OFF"
        )
        updateHud(stateStr, detailStr)

        task.wait(0.75)
    end
end

-- ============================================================================
-- 9. ENTRYPOINT
-- ============================================================================
if CONFIG.LowRamMode then
    startLowRamGuard()
end
start3dGcPulseLoop()
if CONFIG.Disable3DRender then
    setBlackoutVisible(true)
    pcall(function() RunService:Set3dRenderingEnabled(false) end)
end

local pid = game.PlaceId
logLine(string.format(
    "Loaded v1.3 | PlaceId=%d | 3D=%s | LowRAM=%s | Webhook=%s | OnVictory=%s | OnDefeat=%s | OnlyFriends=%s | AutoStart=%s | StopOnT7=%s",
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
    -- Fallback detection by workspace/ReplicatedStorage structure
    if ReplicatedStorage:FindFirstChild("GameStore") and ReplicatedStorage:FindFirstChild("Packets") then
        runMatchLoop()
    else
        runLobbyLoop()
    end
end
