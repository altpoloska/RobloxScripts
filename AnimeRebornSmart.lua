--[[
    Anime Reborn — Culling Games (Extreme 100W / Hard 35W) Turbo Auto-Farm v4.9
    Verified against PlaceId 17046374415 (Lobby) & PlaceId 87213590469285 (Match)

    GitHub loadstring usage:
        getgenv().webhook = "https://discord.com/api/webhooks/..."
        -- Optional clone flags:
        -- getgenv().difficulty = "Extreme"    -- "Extreme" (100W: 25k Coins + 10 Caps) or "Hard" (35W: 7k Coins + 5 Caps, ~5m, 100% WR!)
        -- getgenv().disable3d = true          -- Solid black screen + silent GC-flush pulse + Low-RAM visual stripper
        -- getgenv().lowRam = true             -- Enables AssetWarmupOff + ViewportFrame killer + Workspace visual stripper even with 3D ON
        -- getgenv().autoCodes = true          -- Auto-redeems active codes in Lobby (skips already redeemed via RedeemedCodes!)
        -- getgenv().codes = { "ExtraCode" }   -- Optional extra codes to auto-redeem in addition to built-in active list
        -- getgenv().autoSummonOnAbuse = true  -- Auto-escapes Match -> Lobby & opens JJK Banner (50x) + Capsules (50x) during ShinyChance Admin Abuse!
        -- getgenv().summonNow = false         -- Set true to immediately summon all Cursed Coins + JJK Capsules on all clones right now
        -- getgenv().adminAbusePing = "@everyone" -- Optional ping string for Admin Abuse & Shiny Yuta jackpot alerts ("" to mute ping)
        -- getgenv().logToFile = false
        loadstring(game:HttpGet("RAW_GITHUB_URL"))()

    v4.9 Full End-to-End Decompiled-Source Audit Release:
      - Toji [Evo] Cursed Inventory manual control: stops AutoUse from nerfing Toji into 1.0x Cursed Pistols on Flying Kurourushi; locks Heavenly Sword (3.5x Ground Boss / 1.75x Flying Boss +20% Range!) on boss waves & Cursed Tool (45-deg Cone + 25% Slow) on normal waves!
      - Geto [Evo] #1-2 placed in Band 1 (overlap spawn kills -> guaranteed 150/150 GetoSpirits + permanent Rainbow Dragon + Leech/Centipede/OneEyed!) + Lv.7 Uzumaki check.
      - True Band 2 Prime S-Chicane spot scoring (dual-sorted spotsByFront/spotsByMid + dedicated cachedAirSpots for Nobara [Evo] rooftops — fixes front-bias & early break!).
      - Todo [Evo] Boogie Woogie Lv.7+ guard + Toji/Gojo chase weights; Yuta [Evo] Cursed Mimicry exact top-5 nearest ally filter + dual payload; Megumi #2 W100 Max Elephant 30% boss slow; CursedInheritance proactive W96+ Ground-filler feed; Low-roster W42-W75 anti-pileup Gearbox guard!
]]

-- ============================================================================
-- 0. RE-EXECUTE CLEANUP GUARD & CONFIG
-- ============================================================================
local env = (getgenv and getgenv()) or _G
if type(env._CG_EXTREME_CLEANUP) == "function" then
    pcall(env._CG_EXTREME_CLEANUP)
end

local CONFIG = {
    Enabled = true,
    Difficulty = (type(env.difficulty) == "string" and env.difficulty ~= "" and env.difficulty)
        or (type(env.Difficulty) == "string" and env.Difficulty ~= "" and env.Difficulty)
        or "Extreme",
    Disable3DRender = (env.disable3d == true or env.Disable3DRender == true), -- Set getgenv().disable3d = true for low-RAM clones (uses safe GC-flush pulse!)
    LowRamMode = (env.lowRam == true or env.LowRam == true) or ((env.lowRam ~= false) and (env.disable3d == true or env.Disable3DRender == true)),
    GcPulseOffSeconds = tonumber(env.gcPulseOffSec) or 8.0, -- 3D OFF window between silent GC-flush pulses
    GcPulseFrames = tonumber(env.gcPulseFrames) or 10, -- Rendered frames per pulse so Roblox runs DynamicGeometry/TextureManager::garbageCollectIncremental!
    LogToFile = (env.logToFile == true or env.LogToFile == true), -- Off by default for 24/7 clones; set getgenv().logToFile = true to enable
    LogFileName = "culling_extreme_log.txt",
    AutoSellFarmWave = 97, -- Overridden dynamically for Hard (W33); Extreme keeps Jackpot Speedwagon until W97!
    GreedyHpThreshold = 75, -- Safer W1-W20 Speedwagon eco threshold at 10 FPS (prevents W11 burst leaks!)
    ChaosStartWave = tonumber(env.chaosStartWave) or 12, -- W1-W11 runs clean 2x Speed (100 HP opener!), then flips full Chaos(100) at W12-W99!
    ChaosStallEnemies = tonumber(env.chaosStallEnemies) or 92, -- Temporary 2x Burst if Chaos stalls at >=92 alive mobs for >=3.5s!
    ChaosResumeEnemies = tonumber(env.chaosResumeEnemies) or 45, -- Shifts RIGHT BACK to Chaos(100) once pileup drops <=45 mobs & 18s leak-free!
    Safe2xWave = 100, -- Final Boss Wave ONLY (W100 Extreme / W35 Hard): Chaos(100) runs ALL THE WAY through W99, then pure 2x Speed on Kurourushi!
    SoftSafety2xHp = tonumber(env.softSafety2xHp) or 70, -- Legacy ref (leak detection now uses real-time lastHpDropAt so old HP damage NEVER traps 2x!)
    Emergency2xHp = tonumber(env.emergency2xHp) or 18, -- Hard lock 2x Speed ONLY on Final Boss Wave OR true last-life HP <= 18!
    AutoCodes = (env.autoCodes ~= false and env.AutoCodes ~= false),
    AdminAbuseAlert = (env.adminAbuseAlert ~= false and env.AdminAbuseAlert ~= false),
    AutoSummonOnAbuse = (env.autoSummonOnAbuse ~= false and env.AutoSummonOnAbuse ~= false),
    SummonNow = (env.summonNow == true or env.SummonNow == true),
    SummonMinCoins = tonumber(env.summonMinCoins) or 2000, -- Min Cursed Coins to abort a Match for Admin Abuse (10 pulls)
    SummonMinCapsules = tonumber(env.summonMinCapsules) or 1,
    TickInterval = 0.16, -- Turbo speedrun tick
}

-- Immediately disable Anime Reborn's built-in AssetWarmup (GojoKit/TojiKit/BossModels/Effects/Cutscene preloader)
-- BEFORE game:IsLoaded() / 3s warmup timer starts! Huge RAM saver on clones (prevents +1GB spikes on Gojo/Toji spawns).
if CONFIG.LowRamMode then
    pcall(function()
        game:GetService("ReplicatedStorage"):SetAttribute("AssetWarmupOff", true)
    end)
end

local LOBBY_PLACE_ID = 17046374415
local MATCH_PLACE_ID = 87213590469285
local AFK_PLACE_IDS = { [72761785039317] = true, [110856386419404] = true }

-- Wait for game load cleanly (safe for Delta autoexec)
if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
local CollectionService = game:GetService("CollectionService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    Players.PlayerAdded:Wait()
    LocalPlayer = Players.LocalPlayer
end

-- Connection & cleanup registry
local alive = true
local connections = {}
local function trackConn(conn)
    if conn then
        table.insert(connections, conn)
    end
    return conn
end

local hudGui = nil
local blackoutGui = nil
local function cleanup()
    alive = false
    for _, c in ipairs(connections) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(connections)
    pcall(function() RunService:Set3dRenderingEnabled(true) end)
    if blackoutGui then
        pcall(function() blackoutGui:Destroy() end)
        blackoutGui = nil
    end
    if hudGui then
        pcall(function() hudGui:Destroy() end)
        hudGui = nil
    end
end
env._CG_EXTREME_CLEANUP = cleanup

-- ============================================================================
-- 1. LOGGER & SAFE HELPERS
-- ============================================================================
local hudRefs = {}
local lastActionText = "Initializing..."
local function logLine(msg)
    local line = string.format("[%s] [CG-Extreme] %s", os.date("%H:%M:%S"), tostring(msg))
    print(line)
    lastActionText = tostring(msg)
    if hudRefs.action then
        pcall(function() hudRefs.action.Text = lastActionText end)
    end
    if CONFIG.LogToFile then
        local out = line .. "\n"
        local exists = false
        if isfile then
            local okEx, resEx = pcall(isfile, CONFIG.LogFileName)
            exists = (okEx and resEx == true)
        end
        if (not exists) and writefile then
            pcall(writefile, CONFIG.LogFileName, out)
        elseif appendfile then
            local okApp = pcall(appendfile, CONFIG.LogFileName, out)
            if (not okApp) and readfile and writefile then
                local okRd, prev = pcall(readfile, CONFIG.LogFileName)
                pcall(writefile, CONFIG.LogFileName, (okRd and type(prev) == "string" and prev or "") .. out)
            end
        elseif readfile and writefile then
            local okRd, prev = pcall(readfile, CONFIG.LogFileName)
            pcall(writefile, CONFIG.LogFileName, (okRd and type(prev) == "string" and prev or "") .. out)
        end
    end
end

local function safeRequire(inst)
    if not inst then return nil end
    local ok, mod = pcall(require, inst)
    if ok then return mod end
    return nil
end

local function waitChildPath(root, names, timeoutPerStep)
    local cur = root
    for _, name in ipairs(names) do
        if not cur then return nil end
        cur = cur:WaitForChild(name, timeoutPerStep or 15)
    end
    return cur
end

-- Cross-executor Discord Webhook sender (reads getgenv().webhook dynamically, non-blocking)
local function getWebhookUrl()
    local g = (getgenv and getgenv()) or _G
    local url = g and (g.webhook or g.Webhook or g.WEBHOOK)
    if type(url) == "string" and string.match(url, "^https?://") then
        return url
    end
    return nil
end

local function getHttpRequestFn()
    if type(request) == "function" then return request end
    if type(http_request) == "function" then return http_request end
    if type(http) == "table" and type(http.request) == "function" then return http.request end
    if type(syn) == "table" and type(syn.request) == "function" then return syn.request end
    if type(fluxus) == "table" and type(fluxus.request) == "function" then return fluxus.request end
    return nil
end

local function sendDiscordWebhookSync(embed, contentText)
    local url = getWebhookUrl()
    if not url then return false end
    local reqFn = getHttpRequestFn()
    if not reqFn then
        logLine("Webhook skipped: executor has no HTTP request function")
        return false
    end
    local payload = {
        username = "CG Extreme Auto v4.9",
        embeds = { embed },
    }
    if type(contentText) == "string" and contentText ~= "" then
        payload.content = contentText
    end
    local okEnc, body = pcall(HttpService.JSONEncode, HttpService, payload)
    if not okEnc or type(body) ~= "string" then return false end
    local okReq, res = pcall(reqFn, {
        Url = url,
        Method = "POST",
        Headers = { ["Content-Type"] = "application/json" },
        Body = body,
    })
    if not okReq then
        logLine("Webhook error: " .. tostring(res))
        return false
    end
    return true
end

local function sendDiscordWebhook(embed, contentText)
    if not getWebhookUrl() then return end
    task.spawn(sendDiscordWebhookSync, embed, contentText)
end

-- ============================================================================
-- 1B. ADMIN ABUSE LIVE WATCHER (SHINY / SUMMON LUCK INSTANT DISCORD ALERT!)
-- ============================================================================
local ADMIN_ABUSE_LABELS = {
    ShinyChance = "SHINY CHANCE",
    SummonLuck = "SUMMON LUCK",
    TraitLuck = "TRAIT LUCK",
    StatLuck = "STAT LUCK",
    FreeTraitRolls = "FREE TRAIT REROLLS",
    FreeStatRolls = "FREE STAT REROLLS",
    Gems = "GEMS",
    Gold = "GOLD",
    PlayerXP = "PLAYER XP",
    UnitXP = "UNIT XP",
    Drops = "DROP CHANCE",
}
local ADMIN_ABUSE_HIGH_PRIORITY = {
    ShinyChance = true,
    SummonLuck = true,
    FreeTraitRolls = true,
    FreeStatRolls = true,
    TraitLuck = true,
}
local adminAbuseWatcherStarted = false
local lastAdminAbuseSig = ""
local lastAdminAnnounceSig = ""
local adminAbuseShinyActive = false
local adminAbuseShinyMult = 1
local adminAbuseShinyEndsAt = 0
local manualSummonActive = false
local manualSummonConsumed = false
local isLobbyPlace = false
local lastLobbyEscapeAt = 0

local function fmtShortNum(n)
    local num = tonumber(n) or 0
    if num >= 1000000 then
        return string.format("%.2fM", num / 1000000)
    elseif num >= 1000 then
        return string.format("%.1fK", num / 1000)
    end
    return tostring(math.floor(num))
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

local function getJjkBalance(prof)
    prof = prof or getLocalProfile()
    if not prof then return 0, 0, nil, 0, 0 end
    local coins = 0
    local okC, cur = pcall(function() return prof:GetField("Currencies") end)
    if okC and type(cur) == "table" then
        coins = tonumber(cur["Cursed Coin"]) or 0
    end
    local capsules = 0
    local capUUID = nil
    local unitCount = 0
    local maxStorage = 100
    local okI, inv = pcall(function() return prof:GetField("Inventory") end)
    if okI and type(inv) == "table" then
        if type(inv.Items) == "table" then
            for uuid, it in pairs(inv.Items) do
                if type(it) == "table" and it.Name == "JJK Capsule" then
                    local cnt = tonumber(it.Count) or 0
                    if cnt > 0 then
                        capsules = capsules + cnt
                        if not capUUID then
                            capUUID = uuid
                        end
                    end
                end
            end
        end
        if type(inv.Units) == "table" then
            for _ in pairs(inv.Units) do
                unitCount = unitCount + 1
            end
        end
        maxStorage = tonumber(inv.MaxUnitStorage) or 100
    end
    return coins, capsules, capUUID, unitCount, maxStorage
end

local function getJjkPity(prof)
    prof = prof or getLocalProfile()
    if not prof then return 0, 0 end
    local okS, sd = pcall(function() return prof:GetField("SummoningData") end)
    if okS and type(sd) == "table" then
        return tonumber(sd.JJKYutaPity) or 0, tonumber(sd.JJKGetoPity) or 0
    end
    return 0, 0
end

local function isShinyAbuseActive()
    if not adminAbuseShinyActive then return false end
    local okNow, now = pcall(function() return workspace:GetServerTimeNow() end)
    if not okNow or type(now) ~= "number" then return false end
    if now >= (adminAbuseShinyEndsAt - 3) then
        adminAbuseShinyActive = false
        adminAbuseShinyMult = 1
        return false
    end
    return true
end

local function shouldAutoSummonNow(inMatch)
    local reason = nil
    if CONFIG.AutoSummonOnAbuse and isShinyAbuseActive() then
        reason = "abuse"
    elseif manualSummonActive or (CONFIG.SummonNow and not manualSummonConsumed) then
        reason = "manual"
    end
    if not reason then
        return nil
    end
    local coins, capsules = getJjkBalance()
    local minCoins = inMatch and math.max(200, CONFIG.SummonMinCoins) or 200
    local minCaps = inMatch and math.max(1, CONFIG.SummonMinCapsules) or 1
    if (coins >= minCoins) or (capsules >= minCaps) then
        return reason
    end
    return nil
end

local function requestLobbyEscape(reason)
    if isLobbyPlace then return false end
    local now = os.clock()
    if now - lastLobbyEscapeAt < 6.0 then return false end
    lastLobbyEscapeAt = now
    local events = ReplicatedStorage:FindFirstChild("Events")
    local lobbyTp = events and events:FindFirstChild("LobbyTeleport")
    if lobbyTp and lobbyTp:IsA("RemoteEvent") then
        logLine("AutoSummon (" .. tostring(reason) .. "): firing LobbyTeleport -> returning to Lobby NOW!")
        pcall(function() lobbyTp:FireServer("request") end)
        return true
    end
    return false
end

local function startAdminAbuseWatcher()
    if adminAbuseWatcherStarted then return end
    adminAbuseWatcherStarted = true

    local function fmtRem(sec)
        local s = math.max(0, math.floor(tonumber(sec) or 0))
        local h = math.floor(s / 3600)
        local m = math.floor((s % 3600) / 60)
        if h > 0 then
            return string.format("%dh %02dm", h, m)
        end
        return string.format("%d:%02d", m, s % 60)
    end

    local function checkEvents(stateObj)
        if not (alive and stateObj and stateObj.Parent) then return end
        local raw = stateObj:GetAttribute("Events")
        if type(raw) ~= "string" or raw == "" then
            adminAbuseShinyActive = false
            adminAbuseShinyMult = 1
            adminAbuseShinyEndsAt = 0
            return
        end
        local okDec, list = pcall(HttpService.JSONDecode, HttpService, raw)
        if not (okDec and type(list) == "table") then return end

        local now = workspace:GetServerTimeNow()
        local active = {}
        local sigParts = {}
        local isHigh = false
        local isShinyOrSummon = false
        local foundShiny = false
        local bestShinyMult = 1
        local bestShinyEnd = 0

        for _, ev in ipairs(list) do
            if type(ev) == "table" and type(ev.kind) == "string" and type(ev.endsAt) == "number" then
                local startsAt = tonumber(ev.startsAt) or 0
                if now < ev.endsAt and startsAt <= now + 5 then
                    local label = ADMIN_ABUSE_LABELS[ev.kind] or ev.kind
                    local rem = fmtRem(ev.endsAt - now)
                    local mult = tonumber(ev.mult)
                    local line
                    if ev.kind == "FreeTraitRolls" or ev.kind == "FreeStatRolls" or not mult then
                        line = string.format("**%s** (%s left)", label, rem)
                    else
                        line = string.format("**x%s %s** (%s left)", tostring(mult), label, rem)
                    end
                    table.insert(active, line)
                    table.insert(sigParts, string.format("%s:%s:%d", ev.kind, tostring(mult or 1), math.floor(ev.endsAt / 60)))
                    if ADMIN_ABUSE_HIGH_PRIORITY[ev.kind] then
                        isHigh = true
                    end
                    if ev.kind == "ShinyChance" or ev.kind == "SummonLuck" then
                        isShinyOrSummon = true
                    end
                    if ev.kind == "ShinyChance" then
                        foundShiny = true
                        if mult and mult > bestShinyMult then
                            bestShinyMult = mult
                        end
                        if ev.endsAt > bestShinyEnd then
                            bestShinyEnd = ev.endsAt
                        end
                    end
                end
            end
        end

        adminAbuseShinyActive = foundShiny
        adminAbuseShinyMult = foundShiny and bestShinyMult or 1
        adminAbuseShinyEndsAt = foundShiny and bestShinyEnd or 0

        if foundShiny and (not isLobbyPlace) and CONFIG.Enabled and shouldAutoSummonNow(true) then
            requestLobbyEscape("abuse")
        end

        if #active == 0 then return end
        table.sort(sigParts)
        local sig = table.concat(sigParts, "|")
        if sig == lastAdminAbuseSig then return end
        lastAdminAbuseSig = sig

        logLine("ADMIN ABUSE DETECTED: " .. table.concat(active, " | "))
        if not CONFIG.AdminAbuseAlert then return end
        local g = (getgenv and getgenv()) or _G
        local ping = g and (g.adminAbusePing or g.AdminAbusePing)
        if ping == nil and isHigh then
            ping = "@everyone"
        end
        local actionText = "Global server boost active"
        if foundShiny and CONFIG.AutoSummonOnAbuse then
            actionText = "Auto-Summon JJK ENGAGED (50x Coins + Capsules)!"
        elseif isShinyOrSummon then
            actionText = "Open JJK Banner / Capsules NOW!"
        end
        sendDiscordWebhook({
            title = isShinyOrSummon and "SHINY / SUMMON LUCK ADMIN ABUSE LIVE!" or "ADMIN ABUSE ACTIVE!",
            color = isShinyOrSummon and 16766720 or 15844367,
            description = table.concat(active, "\n"),
            fields = {
                { name = "Detected By", value = tostring(LocalPlayer.Name), inline = true },
                { name = "Action", value = actionText, inline = true },
            },
            footer = { text = "CG Extreme Auto v4.9 · AdminAbuseState Watcher" },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        }, (type(ping) == "string" and ping ~= "") and ping or nil)
    end

    local function checkAnnouncement(stateObj)
        if not (alive and stateObj and stateObj.Parent) then return end
        local raw = stateObj:GetAttribute("Announcement")
        if type(raw) ~= "string" or raw == "" or raw == lastAdminAnnounceSig then return end
        lastAdminAnnounceSig = raw
        local okDec, tbl = pcall(HttpService.JSONDecode, HttpService, raw)
        if not (okDec and type(tbl) == "table") then return end
        if type(tbl.at) == "number" and (workspace:GetServerTimeNow() - tbl.at) > 60 then
            return
        end
        local msg = tbl.text or tbl.message or tbl.title or tbl.name
        if type(msg) == "string" and msg ~= "" then
            local isGift = (tbl.kind == "gift")
            local author = (not isGift and type(tbl.by) == "string" and tbl.by ~= "") and (" (by " .. tbl.by .. ")") or ""
            logLine((isGift and "Admin Gift: " or "Admin Announcement: ") .. msg .. author)
            if CONFIG.AdminAbuseAlert then
                sendDiscordWebhook({
                    title = isGift and "ADMIN GIFT RECEIVED!" or "ADMIN ANNOUNCEMENT",
                    color = isGift and 5763719 or 16755200,
                    description = msg .. author,
                    fields = {
                        { name = "Account", value = tostring(LocalPlayer.Name), inline = true },
                    },
                    footer = { text = "CG Extreme Auto v4.9 · AdminAbuseState Watcher" },
                    timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
                })
            end
        end
    end

    local hookedState = nil
    local function hookState(stateObj)
        if not (alive and stateObj) or hookedState == stateObj then return end
        hookedState = stateObj
        pcall(checkEvents, stateObj)
        trackConn(stateObj:GetAttributeChangedSignal("Events"):Connect(function()
            pcall(checkEvents, stateObj)
        end))
        trackConn(stateObj:GetAttributeChangedSignal("Announcement"):Connect(function()
            pcall(checkAnnouncement, stateObj)
        end))
    end

    local existing = ReplicatedStorage:FindFirstChild("AdminAbuseState")
    if existing then
        hookState(existing)
    end
    trackConn(ReplicatedStorage.ChildAdded:Connect(function(child)
        if alive and child and child.Name == "AdminAbuseState" then
            hookState(child)
        end
    end))
end

-- ============================================================================
-- 1C. AUTO-REDEEM CODES (LOBBY — VERIFIED VIA WindowManager.Windows.Codes.lua)
-- ============================================================================
local DEFAULT_CODES = {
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

local function autoRedeemCodes()
    if not CONFIG.AutoCodes then return end
    local events = ReplicatedStorage:FindFirstChild("Events") or ReplicatedStorage:WaitForChild("Events", 10)
    local uiComm = events and (events:FindFirstChild("UiCommunication") or events:WaitForChild("UiCommunication", 10))
    if not (uiComm and uiComm:IsA("RemoteEvent")) then return end

    -- Read already-redeemed codes from DataAccessAPIClient profile AND local per-UserId cache (so expired codes are never re-tried!)
    local redeemedSet = {}
    local triedSet = {}
    local cacheFile = "cg_codes_" .. tostring(LocalPlayer.UserId) .. ".json"
    if isfile and readfile then
        local okEx, exists = pcall(isfile, cacheFile)
        if okEx and exists then
            local okRd, raw = pcall(readfile, cacheFile)
            if okRd and type(raw) == "string" and raw ~= "" then
                local okDec, tbl = pcall(HttpService.JSONDecode, HttpService, raw)
                if okDec and type(tbl) == "table" then
                    for _, c in pairs(tbl) do
                        if type(c) == "string" then
                            triedSet[string.lower(c)] = true
                        end
                    end
                end
            end
        end
    end

    local libs = ReplicatedStorage:FindFirstChild("Libs")
    local dataClient = safeRequire(libs and libs:FindFirstChild("DataAccessAPIClient"))
    local prof = nil
    if dataClient and type(dataClient.GetAPI) == "function" then
        local okApi, api = pcall(function() return dataClient:GetAPI() end)
        if okApi and api and type(api.GetLocalProfileClass) == "function" then
            local okProf, p = pcall(function() return api:GetLocalProfileClass() end)
            if okProf and p and type(p.GetField) == "function" then
                prof = p
                local okR, rList = pcall(function() return p:GetField("RedeemedCodes") end)
                if okR and type(rList) == "table" then
                    for _, c in pairs(rList) do
                        if type(c) == "string" then
                            local low = string.lower(c)
                            redeemedSet[low] = true
                            triedSet[low] = true
                        end
                    end
                end
            end
        end
    end

    -- Build merged deduplicated list: DEFAULT_CODES + optional getgenv().codes
    local queue = {}
    local seen = {}
    local function addCode(c)
        if type(c) ~= "string" then return end
        local trimmed = string.match(c, "^%s*(.-)%s*$")
        if not trimmed or trimmed == "" then return end
        local low = string.lower(trimmed)
        if seen[low] then return end
        seen[low] = true
        if (not redeemedSet[low]) and (not triedSet[low]) then
            table.insert(queue, trimmed)
        end
    end
    for _, c in ipairs(DEFAULT_CODES) do
        addCode(c)
    end
    local g = (getgenv and getgenv()) or _G
    local userCodes = g and (g.codes or g.Codes)
    if type(userCodes) == "table" then
        for _, c in ipairs(userCodes) do
            addCode(c)
        end
    end

    if #queue == 0 then
        logLine("AutoCodes: all codes already redeemed/cached (0s skip)")
        return
    end

    local beforeCnt = 0
    for _ in pairs(redeemedSet) do beforeCnt = beforeCnt + 1 end

    logLine(string.format("AutoCodes: trying %d new codes...", #queue))
    for i, code in ipairs(queue) do
        if not alive then break end
        if hudRefs.stats then
            pcall(function()
                hudRefs.stats.Text = string.format("Lobby setup...\nRedeeming codes (%d/%d): %s", i, #queue, code)
            end)
        end
        -- Respect exact game cooldown attribute checked in WindowManager.Windows.Codes.lua
        local cdEnd = os.clock() + 3.5
        while alive and LocalPlayer:GetAttribute("CodeRedeemCooldown") and os.clock() < cdEnd do
            task.wait(0.15)
        end
        pcall(function()
            uiComm:FireServer("Codes/RedeemCode", code)
        end)
        triedSet[string.lower(code)] = true
        task.wait(0.65)
        if i % 4 == 0 then
            task.wait(0.35)
        end
    end

    -- Persist all tried & redeemed codes to local per-UserId cache so future Lobby visits take 0.0s!
    if writefile then
        local outArr = {}
        for low in pairs(triedSet) do
            table.insert(outArr, low)
        end
        table.sort(outArr)
        local okEnc, jsonStr = pcall(HttpService.JSONEncode, HttpService, outArr)
        if okEnc and type(jsonStr) == "string" then
            pcall(writefile, cacheFile, jsonStr)
        end
    end

    -- Check how many actually succeeded
    local afterCnt = beforeCnt
    if prof then
        task.wait(0.6)
        local okR, rList = pcall(function() return prof:GetField("RedeemedCodes") end)
        if okR and type(rList) == "table" then
            afterCnt = 0
            for _ in pairs(rList) do afterCnt = afterCnt + 1 end
        end
    end
    local claimed = math.max(0, afterCnt - beforeCnt)
    logLine(string.format("AutoCodes: done — claimed %d new codes (total redeemed: %d)", claimed, afterCnt))
end

-- Anti-AFK + In-Game AFK Teleport Killer (kills BOTH Match 14-min AutoPlay.Idle rejoin AND Lobby 18-min IdleProcessor AFK Chamber teleport!)
local function pulseAntiAfk()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new(0, 0))
    end)
    pcall(function()
        local vim = game:GetService("VirtualInputManager")
        if vim then
            vim:SendKeyEvent(true, Enum.KeyCode.F15, false, game)
            task.wait(0.05)
            vim:SendKeyEvent(false, Enum.KeyCode.F15, false, game)
        end
    end)
end

trackConn(LocalPlayer.Idled:Connect(pulseAntiAfk))

local inGameAfkKillerStarted = false
local function startInGameAfkKiller(isMatch)
    if inGameAfkKillerStarted then return end
    inGameAfkKillerStarted = true

    -- Periodic harmless input pulse every 3 minutes (resets Roblox 20m idle AND any InputBegan listener)
    task.spawn(function()
        while alive do
            task.wait(180)
            if alive then
                pulseAntiAfk()
            end
        end
    end)

    if not isMatch then
        -- Lobby: disable StarterPlayerScripts.IdleProcessor (otherwise teleports to AFK Chamber after 18 min!)
        task.spawn(function()
            local ps = LocalPlayer:FindFirstChild("PlayerScripts") or LocalPlayer:WaitForChild("PlayerScripts", 15)
            if not ps then return end
            local function killIdle(inst)
                if inst and inst.Name == "IdleProcessor" then
                    pcall(function() inst.Disabled = true end)
                    pcall(function() inst:Destroy() end)
                    logLine("Anti-AFK: disabled Lobby IdleProcessor (no 18m AFK Chamber teleport!)")
                end
            end
            killIdle(ps:FindFirstChild("IdleProcessor"))
            trackConn(ps.ChildAdded:Connect(killIdle))
        end)
    else
        -- Match: disable SideDock.AutoPlay.Config afkRejoin (DEFAULT IS TRUE AT 14 MINUTES — was teleporting clones mid-match!)
        local function forceDisableAfkRejoin(persistServer)
            local ok, changed = pcall(function()
                local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
                local lgs = pg and pg:FindFirstChild("LocalGUIServices")
                local sd = lgs and lgs:FindFirstChild("SideDock")
                local ap = sd and sd:FindFirstChild("AutoPlay")
                local cfgMod = ap and ap:FindFirstChild("Config")
                if cfgMod and cfgMod:IsA("ModuleScript") then
                    local apCfg = require(cfgMod)
                    if type(apCfg) == "table" and type(apCfg.updateGeneral) == "function" then
                        local cur = (type(apCfg.general) == "function") and apCfg.general() or nil
                        if (type(cur) ~= "table") or cur.afkRejoin ~= false then
                            apCfg.updateGeneral(function(g)
                                g.afkRejoin = false
                                g.arOn = 1
                            end)
                            return true
                        end
                    end
                end
                return false
            end)
            if ok and changed then
                logLine("Anti-AFK: disabled Match AutoPlay afkRejoin (no 14m mid-match teleport!)")
            end
            if persistServer then
                pcall(function()
                    local evs = ReplicatedStorage:FindFirstChild("Events")
                    local apPersist = evs and evs:FindFirstChild("AutoPlayPersistence")
                    if apPersist and apPersist:IsA("RemoteFunction") then
                        apPersist:InvokeServer("general", {
                            afkRejoin = false,
                            arOn = 1,
                            amOn = 1,
                            hideRings = true,
                            hrOn = 1,
                            placeFirst = false,
                            afkMinutes = 19,
                        })
                    end
                end)
            end
        end

        task.spawn(function()
            forceDisableAfkRejoin(true)
            task.wait(5)
            if alive then forceDisableAfkRejoin(true) end
            task.wait(10)
            if alive then forceDisableAfkRejoin(false) end
            while alive do
                task.wait(30)
                if alive then forceDisableAfkRejoin(false) end
            end
        end)
    end
end

-- ============================================================================
-- 2. SETTINGS AUTO-CONFIG (VERIFIED FOR LOBBY + MATCH)
-- ============================================================================
local TARGET_SETTINGS = {
    -- Core gameplay automation (AutoSpeed2x MUST be false for AutoChaos/ChaosMode!)
    -- AutoReplay MUST be false so OUR script sends the Discord webhook synchronously BEFORE voting Restart!
    AutoSpeed2x = false,
    ChaosMode = true,
    AutoChaos = true,
    ChaosEnemyCap = 100,
    AutoReplay = false,
    AutoSkip = true,
    AutoStart = true,
    SkipEndRewards = true,
    AutoAbilityOnPlace = false, -- Managed per-unit so Jogo (+30% enemy speed!) & Geto (Uzumaki spirit-wipe!) NEVER auto-fire!
    ConfirmSell = false,
    SelectOnPlace = false,

    -- All 23 Minimal Graphics / Performance / Clean / Optimization flags
    LowGFX = true,
    ShowDepthOfField = false,
    CameraShake = false,
    ReducedBloomntensity = true, -- exact key spelling in game SettingsUI
    PerformantWindows = true,
    DisableInventoryAnimations = true,
    UnitVFX = false,
    DamageIndicator = false,
    ShowOthersUnits = false,
    ShowOthersVFX = false,
    ShowUnitCircles = false,
    ShowBuffIndicators = false,
    ShowUnitAuras = false,
    ShowUnitOverheads = false,
    ShowMobOverheads = false,
    ShowEnemyDeathVFX = false,
    StatusEffectVFX = false,
    ShowOtherPlayers = false,
    ShowOthersCosmetics = false,
    ShowChatBubbles = false,
    ShowPathArrows = false,
    ShowMaxRangeOnPlace = false,
    ShowPlacementAreas = false,
}

local function applyGameSettings(isMatch)
    local libs = ReplicatedStorage:WaitForChild("Libs", 20)
    local events = ReplicatedStorage:WaitForChild("Events", 20)
    if not (libs and events) then return false end

    local settingsEvent = events:WaitForChild("SettingsEvent", 15)
    if not settingsEvent then return false end

    -- Load existing profile settings so we send a complete merged table without wiping unrelated user prefs
    local loader = safeRequire(libs:FindFirstChild("ClientSettingsLoader"))
    if loader and type(loader.Load) == "function" then
        pcall(loader.Load)
    end

    local clientSettings = safeRequire(libs:FindFirstChild("ClientSettings"))
    local runtimeState = safeRequire(libs:FindFirstChild("RuntimeState"))

    local payload = {}
    if type(clientSettings) == "table" then
        for k, v in pairs(clientSettings) do
            payload[k] = v
        end
    end

    for k, v in pairs(TARGET_SETTINGS) do
        payload[k] = v
        if type(clientSettings) == "table" then
            clientSettings[k] = v
        end
        if type(runtimeState) == "table" and type(runtimeState.ClientSettings) == "table" then
            runtimeState.ClientSettings[k] = v
        end
    end

    -- In match, let Gearbox control Chaos vs 2x cleanly: W1-(ChaosStartWave-1) opens in safe 2x Speed, W12+ enables Chaos(100)!
    local wantInitialChaos = not isMatch
    if isMatch then
        local gameStore = safeRequire(ReplicatedStorage:FindFirstChild("GameStore"))
        local okW, curW = pcall(function() return gameStore and gameStore.get("CurrentWave") end)
        local wNow = (okW and tonumber(curW)) or 0
        wantInitialChaos = (wNow >= CONFIG.ChaosStartWave)
    end
    payload.ChaosMode = wantInitialChaos
    payload.AutoChaos = wantInitialChaos
    if type(clientSettings) == "table" then
        clientSettings.ChaosMode = wantInitialChaos
        clientSettings.AutoChaos = wantInitialChaos
    end
    if type(runtimeState) == "table" and type(runtimeState.ClientSettings) == "table" then
        runtimeState.ClientSettings.ChaosMode = wantInitialChaos
        runtimeState.ClientSettings.AutoChaos = wantInitialChaos
    end

    if isMatch then
        local speedReq = events:FindFirstChild("GameSpeedRequest")
        if speedReq then
            if wantInitialChaos then
                local gameStore = safeRequire(ReplicatedStorage:FindFirstChild("GameStore"))
                if gameStore and type(gameStore.get) == "function" then
                    local okSpd, spd = pcall(gameStore.get, "GameSpeed")
                    if okSpd and tonumber(spd) and tonumber(spd) > 1 then
                        pcall(function() speedReq:FireServer(1) end)
                        task.wait(0.2)
                    end
                end
            else
                pcall(function() speedReq:FireServer(2) end)
            end
        end
    end

    -- Fire merged settings table to server
    local okFire = pcall(function()
        settingsEvent:FireServer(payload)
    end)

    -- Also send explicit match speed/chaos patch (safe 2x opener for W1-W11, Chaos 100 for W12+)
    if isMatch then
        task.delay(0.6, function()
            if not alive then return end
            pcall(function()
                settingsEvent:FireServer({
                    AutoSpeed2x = false,
                    ChaosMode = wantInitialChaos,
                    AutoChaos = wantInitialChaos,
                    AutoSkip = true,
                    AutoSkipBeforeChaos = true,
                    AutoReplay = false,
                    AutoStart = true,
                    ChaosEnemyCap = 100,
                })
            end)
            if not wantInitialChaos then
                local speedReq = events:FindFirstChild("GameSpeedRequest")
                if speedReq then
                    pcall(function() speedReq:FireServer(2) end)
                end
            end
        end)
    end

    -- Trigger client graphics editor immediately if loaded
    local gfx = safeRequire(libs:FindFirstChild("GraphicsEditor"))
    if type(gfx) == "table" then
        for _, fnName in ipairs({ "Apply", "Update", "Refresh", "SetLowGFX" }) do
            if type(gfx[fnName]) == "function" then
                pcall(gfx[fnName], gfx, true)
                break
            end
        end
    end

    -- Set Roblox engine graphics quality to lowest
    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
    end)

    logLine("Settings applied (AutoChaos, AutoReplay, AutoSkip, AutoStart, MinGFX)")
    return okFire
end

-- ============================================================================
-- 2B. LOW-RAM GUARD & 3D GC-FLUSH PULSE (PREVENTS 4GB RAM LEAK ON CLONES!)
-- ============================================================================
-- Proven in libroblox.so: DynamicTextureManager/DynamicGeometryManager/MaterialGenerator
-- run garbageCollectIncremental() ONLY inside the 3D RenderView::render() pass.
-- Permanent Set3dRenderingEnabled(false) starves GPU/geometry GC and leaks +50-150 MB/wave
-- on Chaos(100) until Android OOM-kills the clone (~4 GB)!
-- Fix:
--   1) AssetWarmupOff = true (built-in Anime Reborn kill switch for GojoKit/TojiKit/BossModels preload).
--   2) Strip heavy Workspace visuals (particles, beams, trails, lights, decals, textures,
--      SurfaceAppearance, MeshPart TextureID, sounds) WITHOUT removing BaseParts/Map/AirPlacements.
--   3) Hide 3D ViewportFrames in PlayerGui (kills offscreen FBO GPU allocations in Lobby & Summon popups).
--   4) Pulse Set3dRenderingEnabled(true) for ~12 frames every ~4s so Roblox flushes deferred GPU/geometry GC!
local lowRamStarted = false
local gcPulseStarted = false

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
        pcall(inst.Destroy, inst)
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

    -- Live lightweight strippers for newly spawned enemies/VFX/summon ViewportFrames
    trackConn(workspace.DescendantAdded:Connect(function(inst)
        if CONFIG.LowRamMode then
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

    -- Chunked initial sweep of Workspace so we never stall main thread on mobile
    task.spawn(function()
        local list = workspace:GetDescendants()
        for i = 1, #list do
            if not alive then break end
            pcall(stripWorkspaceVisual, list[i])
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
                bg.Name = "CGExtremeBlackout"
                bg.ResetOnSpawn = false
                bg.IgnoreGuiInset = true
                bg.DisplayOrder = 9999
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
        if blackoutGui then
            blackoutGui.Enabled = true
        end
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
                    local pulseDeadline = os.clock() + 1.5
                    for _ = 1, maxFrames do
                        if not (alive and CONFIG.Disable3DRender) or os.clock() >= pulseDeadline then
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
-- 3. LIGHTWEIGHT HUD (PAUSE / 3D RENDER / HIDE / LIVE STATUS)
-- ============================================================================
local function buildHud(modeLabel)
    local parentGui = nil
    pcall(function() parentGui = (gethui and gethui()) or CoreGui end)
    if not parentGui then
        parentGui = LocalPlayer:WaitForChild("PlayerGui", 10)
    end
    if not parentGui then return end

    local sg = Instance.new("ScreenGui")
    sg.Name = "CGExtremeAutoHUD"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 999
    sg.Parent = parentGui
    hudGui = sg

    local isLobbyHud = (modeLabel == "LOBBY")
    local main = Instance.new("Frame")
    main.Name = "Panel"
    main.Size = UDim2.fromOffset(235, isLobbyHud and 164 or 134)
    main.Position = UDim2.new(1, -248, 0, 56)
    main.BackgroundColor3 = Color3.fromRGB(16, 16, 24)
    main.BackgroundTransparency = 0.14
    main.BorderSizePixel = 0
    main.Active = true
    main.Draggable = true
    main.Parent = sg

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = main

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(170, 90, 255)
    stroke.Thickness = 1.5
    stroke.Parent = main

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -12, 0, 20)
    title.Position = UDim2.fromOffset(8, 4)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 12
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = Color3.fromRGB(215, 160, 255)
    title.Text = "CG " .. string.upper(CONFIG.Difficulty) .. " v4.9 [" .. modeLabel .. "]"
    title.Parent = main

    local statsLbl = Instance.new("TextLabel")
    statsLbl.Size = UDim2.new(1, -16, 0, 52)
    statsLbl.Position = UDim2.fromOffset(8, 24)
    statsLbl.BackgroundTransparency = 1
    statsLbl.Font = Enum.Font.Code
    statsLbl.TextSize = 11
    statsLbl.TextXAlignment = Enum.TextXAlignment.Left
    statsLbl.TextYAlignment = Enum.TextYAlignment.Top
    statsLbl.TextWrapped = true
    statsLbl.TextColor3 = Color3.fromRGB(235, 235, 242)
    statsLbl.Text = "Starting..."
    statsLbl.Parent = main

    local actLbl = Instance.new("TextLabel")
    actLbl.Size = UDim2.new(1, -16, 0, 22)
    actLbl.Position = UDim2.fromOffset(8, 78)
    actLbl.BackgroundTransparency = 1
    actLbl.Font = Enum.Font.Gotham
    actLbl.TextSize = 10
    actLbl.TextXAlignment = Enum.TextXAlignment.Left
    actLbl.TextTruncate = Enum.TextTruncate.AtEnd
    actLbl.TextColor3 = Color3.fromRGB(155, 220, 175)
    actLbl.Text = lastActionText
    actLbl.Parent = main

    local function makeBtn(text, x, w, color, onClick)
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromOffset(w, 24)
        b.Position = UDim2.fromOffset(x, 104)
        b.BackgroundColor3 = color
        b.Font = Enum.Font.GothamBold
        b.TextSize = 11
        b.TextColor3 = Color3.new(1, 1, 1)
        b.Text = text
        b.BorderSizePixel = 0
        b.Parent = main
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 6)
        c.Parent = b
        trackConn(b.Activated:Connect(onClick))
        return b
    end

    local toggleBtn
    toggleBtn = makeBtn("RUN: ON", 8, 72, Color3.fromRGB(45, 150, 75), function()
        CONFIG.Enabled = not CONFIG.Enabled
        toggleBtn.Text = CONFIG.Enabled and "RUN: ON" or "PAUSED"
        toggleBtn.BackgroundColor3 = CONFIG.Enabled and Color3.fromRGB(45, 150, 75) or Color3.fromRGB(170, 65, 65)
    end)

    local renderBtn
    renderBtn = makeBtn("3D: ON", 86, 72, Color3.fromRGB(65, 95, 175), function()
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
    end)

    local miniBtn = Instance.new("TextButton")
    miniBtn.Name = "MiniToggle"
    miniBtn.Size = UDim2.fromOffset(48, 24)
    miniBtn.Position = UDim2.new(1, -56, 0, 56)
    miniBtn.BackgroundColor3 = Color3.fromRGB(120, 60, 200)
    miniBtn.Font = Enum.Font.GothamBold
    miniBtn.TextSize = 11
    miniBtn.TextColor3 = Color3.new(1, 1, 1)
    miniBtn.Text = "CG"
    miniBtn.Visible = false
    miniBtn.Active = true
    miniBtn.Draggable = true
    miniBtn.Parent = sg
    local mc = Instance.new("UICorner")
    mc.CornerRadius = UDim.new(0, 6)
    mc.Parent = miniBtn

    makeBtn("HIDE", 164, 63, Color3.fromRGB(60, 60, 75), function()
        main.Visible = false
        miniBtn.Visible = true
    end)
    trackConn(miniBtn.Activated:Connect(function()
        main.Visible = true
        miniBtn.Visible = false
    end))

    if isLobbyHud then
        local sumBtn = Instance.new("TextButton")
        sumBtn.Size = UDim2.fromOffset(219, 24)
        sumBtn.Position = UDim2.fromOffset(8, 133)
        sumBtn.BackgroundColor3 = manualSummonActive and Color3.fromRGB(190, 130, 35) or Color3.fromRGB(78, 52, 135)
        sumBtn.Font = Enum.Font.GothamBold
        sumBtn.TextSize = 11
        sumBtn.TextColor3 = Color3.new(1, 1, 1)
        sumBtn.Text = manualSummonActive and "SUMMON JJK: ON (STOP)" or "SUMMON JJK NOW"
        sumBtn.BorderSizePixel = 0
        sumBtn.Parent = main
        local sc = Instance.new("UICorner")
        sc.CornerRadius = UDim.new(0, 6)
        sc.Parent = sumBtn
        hudRefs.summonBtn = sumBtn
        trackConn(sumBtn.Activated:Connect(function()
            manualSummonActive = not manualSummonActive
            if manualSummonActive then
                manualSummonConsumed = false
            end
            sumBtn.Text = manualSummonActive and "SUMMON JJK: ON (STOP)" or "SUMMON JJK NOW"
            sumBtn.BackgroundColor3 = manualSummonActive and Color3.fromRGB(190, 130, 35) or Color3.fromRGB(78, 52, 135)
        end))
    end

    if CONFIG.LowRamMode then
        startLowRamGuard()
    end
    startAdminAbuseWatcher()
    start3dGcPulseLoop()
    if CONFIG.Disable3DRender then
        setBlackoutVisible(true)
        pcall(function() RunService:Set3dRenderingEnabled(false) end)
        renderBtn.Text = "3D: OFF"
        renderBtn.BackgroundColor3 = Color3.fromRGB(120, 60, 190)
    end

    hudRefs.stats = statsLbl
    hudRefs.action = actLbl
end

local function updateHud(statsText)
    if hudRefs.stats then hudRefs.stats.Text = statsText end
    if hudRefs.action then hudRefs.action.Text = lastActionText end
end

-- ============================================================================
-- 4. LOBBY MODULE (PlaceId 17046374415 / ReplicatedStorage.IsLobby == true)
-- ============================================================================
local JJK_UNIT_RARITIES = {
    ["Takuma"] = "Rare",
    ["Inumaki"] = "Epic",
    ["Maki"] = "Legendary",
    ["Megumi"] = "Mythical",
    ["Nobara"] = "Mythical",
    ["Itadori"] = "Mythical",
    ["Todo"] = "Mythical",
    ["Gojo [Base]"] = "Mythical",
    ["Geto"] = "Secret",
    ["Yuta"] = "Exclusive",
}

local function runJjkAutoSummon(reason)
    local prof = getLocalProfile()
    if not prof then return end

    local events = ReplicatedStorage:FindFirstChild("Events") or ReplicatedStorage:WaitForChild("Events", 10)
    local sumFolder = events and (events:FindFirstChild("Summoning") or events:WaitForChild("Summoning", 10))
    local summonEvent = sumFolder and sumFolder:FindFirstChild("SummonEvent")
    local summonFunc = sumFolder and sumFolder:FindFirstChild("SummonFunction")
    local useItemRemote = events and events:FindFirstChild("UseItem")
    local unitActionsRemote = events and events:FindFirstChild("UnitActions")
    local settingsEvent = events and events:FindFirstChild("SettingsEvent")
    if not (summonEvent and summonEvent:IsA("RemoteEvent")) then return end

    local libs = ReplicatedStorage:FindFirstChild("Libs")
    local regApi = safeRequire(libs and libs:FindFirstChild("RegistryAPI"))
    local unitsReg = (type(regApi) == "table" and type(regApi.registry) == "table") and regApi.registry.Units or nil

    local function getUnitRarity(unitName)
        if type(unitName) ~= "string" then return nil end
        if JJK_UNIT_RARITIES[unitName] then
            return JJK_UNIT_RARITIES[unitName]
        end
        if type(unitsReg) == "table" then
            local rec = unitsReg[unitName]
            if type(rec) == "table" and type(rec.configuration) == "table" and type(rec.configuration.Rarity) == "string" then
                return rec.configuration.Rarity
            end
        end
        return nil
    end

    local function isKeptUnit(unitName, isShiny)
        if unitName == "Yuta" or unitName == "Geto" then return true end
        local r = getUnitRarity(unitName)
        if r == "Exclusive" or r == "Secret" then return true end
        if isShiny and r == "Mythical" then return true end
        return false
    end

    local function isSellableJunk(unitName, isShiny)
        if isKeptUnit(unitName, isShiny) then return false end
        local r = getUnitRarity(unitName)
        if r == "Rare" or r == "Epic" or r == "Legendary" then
            return true
        end
        if r == "Mythical" and (not isShiny) then
            return true
        end
        return false
    end

    logLine("AutoSummon JJK starting (" .. tostring(reason) .. ") — configuring x50 InstantSummon + AutoSell...")
    updateHud("AUTO-SUMMON JJK [" .. string.upper(tostring(reason)) .. "]\nConfiguring x50 + AutoSell...")

    -- 1. Enable SummonMax (50x), InstantSummon (skip reveal), SummonAnimation = false
    if settingsEvent and settingsEvent:IsA("RemoteEvent") then
        local clientSettings = safeRequire(libs and libs:FindFirstChild("ClientSettings"))
        local payload = {}
        if type(clientSettings) == "table" then
            for k, v in pairs(clientSettings) do
                payload[k] = v
            end
            clientSettings.SummonMax = true
            clientSettings.InstantSummon = true
            clientSettings.SummonAnimation = false
        end
        payload.SummonMax = true
        payload.InstantSummon = true
        payload.SummonAnimation = false
        pcall(function() settingsEvent:FireServer(payload) end)
        task.wait(0.35)
    end

    -- 2. Configure exact JJK Banner Auto-Sell:
    --    Normal: Rare/Epic/Legendary/Mythical = ON
    --    Shiny:  Rare/Epic/Legendary = ON, Mythical = OFF (keep Shiny Mythical+ / Geto / Yuta!)
    if summonFunc and summonFunc:IsA("RemoteFunction") then
        local okS, st = pcall(function() return prof:GetField("Settings") end)
        local jjkAs = (okS and type(st) == "table" and type(st.BannerAutoSell) == "table" and type(st.BannerAutoSell.JJK) == "table") and st.BannerAutoSell.JJK or nil
        local function hasInArr(arr, val)
            if type(arr) ~= "table" then return false end
            for _, v in ipairs(arr) do
                if v == val then return true end
            end
            return false
        end
        local desired = {
            Units = { Rare = true, Epic = true, Legendary = true, Mythical = true },
            Shiny = { Rare = true, Epic = true, Legendary = true, Mythical = false },
        }
        for _, kind in ipairs({ "Units", "Shiny" }) do
            local curArr = jjkAs and jjkAs[kind] or nil
            for _, rarity in ipairs({ "Rare", "Epic", "Legendary", "Mythical" }) do
                local curOn = hasInArr(curArr, rarity)
                local wantOn = desired[kind][rarity]
                if curOn ~= wantOn then
                    local okT, res = pcall(function()
                        return summonFunc:InvokeServer("ToggleBannerAutoSell", "JJK", kind, rarity)
                    end)
                    if okT and type(res) == "boolean" and res ~= wantOn then
                        pcall(function()
                            summonFunc:InvokeServer("ToggleBannerAutoSell", "JJK", kind, rarity)
                        end)
                    end
                    task.wait(0.12)
                end
            end
        end

        -- Also enable JJKCapsuleAutoSell for Rare/Epic/Legendary
        local capAs = (okS and type(st) == "table" and type(st.JJKCapsuleAutoSell) == "table") and st.JJKCapsuleAutoSell or nil
        for _, rarity in ipairs({ "Rare", "Epic", "Legendary" }) do
            if not hasInArr(capAs, rarity) then
                local okT, res = pcall(function()
                    return summonFunc:InvokeServer("ToggleJJKCapsuleAutoSell", rarity)
                end)
                if okT and type(res) == "boolean" and res == false then
                    pcall(function()
                        summonFunc:InvokeServer("ToggleJJKCapsuleAutoSell", rarity)
                    end)
                end
                task.wait(0.12)
            end
        end
    end

    -- 3. Snapshot ALL pre-existing unit UUIDs so we NEVER sell anything the user already owned!
    local preSessionUUIDs = {}
    local seenUUIDs = {}
    local okInv0, inv0 = pcall(function() return prof:GetField("Inventory") end)
    if okInv0 and type(inv0) == "table" and type(inv0.Units) == "table" then
        for uuid in pairs(inv0.Units) do
            preSessionUUIDs[uuid] = true
            seenUUIDs[uuid] = true
        end
    end

    local totalCoinPulls = 0
    local totalCapPulls = 0
    local keptYutaShiny = 0
    local keptYuta = 0
    local keptGetoShiny = 0
    local keptGeto = 0
    local keptShinyMythics = {}
    local keptShinyMythicCount = 0

    local function getPingText()
        local g = (getgenv and getgenv()) or _G
        local ping = g and (g.adminAbusePing or g.AdminAbusePing)
        if ping == nil then ping = "@everyone" end
        return (type(ping) == "string" and ping ~= "") and ping or nil
    end

    local function processNewUnitsAndClean(forceClean)
        local okI, inv = pcall(function() return prof:GetField("Inventory") end)
        if not (okI and type(inv) == "table" and type(inv.Units) == "table") then return end

        local equipped = {}
        local okSb, sb = pcall(function() return prof:GetField("Slotbar") end)
        if okSb and type(sb) == "table" then
            for _, slot in pairs(sb) do
                if type(slot) == "table" and type(slot.UUID) == "string" and slot.UUID ~= "" then
                    equipped[slot.UUID] = true
                end
            end
        end

        local junkBatch = {}
        for uuid, u in pairs(inv.Units) do
            if type(u) == "table" and not preSessionUUIDs[uuid] then
                local uName = tostring(u.UnitName or "?")
                local isShiny = (u.Shiny == true)
                local isNew = (not seenUUIDs[uuid])
                if isNew then
                    seenUUIDs[uuid] = true
                    if isKeptUnit(uName, isShiny) then
                        if uName == "Yuta" and isShiny then
                            keptYutaShiny = keptYutaShiny + 1
                            logLine("!!! JACKPOT: PULLED SHINY YUTA !!!")
                            sendDiscordWebhook({
                                title = "JACKPOT!! SHINY YUTA PULLED!!",
                                color = 16766720,
                                description = string.format("**%s** just pulled **SHINY YUTA**!", tostring(LocalPlayer.Name)),
                                fields = {
                                    { name = "Session Pulls", value = string.format("%d Coins + %d Capsules", totalCoinPulls, totalCapPulls), inline = true },
                                    { name = "Mode", value = tostring(reason), inline = true },
                                },
                                footer = { text = "CG Extreme Auto v4.9 · Auto-Summon JJK" },
                                timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
                            }, getPingText())
                        elseif uName == "Yuta" then
                            keptYuta = keptYuta + 1
                            logLine("PULLED YUTA! (Normal)")
                            sendDiscordWebhook({
                                title = "YUTA PULLED!",
                                color = 10275071,
                                description = string.format("**%s** pulled **Yuta** (Normal).", tostring(LocalPlayer.Name)),
                                fields = {
                                    { name = "Session Pulls", value = string.format("%d Coins + %d Capsules", totalCoinPulls, totalCapPulls), inline = true },
                                },
                                footer = { text = "CG Extreme Auto v4.9 · Auto-Summon JJK" },
                                timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
                            })
                        elseif uName == "Geto" and isShiny then
                            keptGetoShiny = keptGetoShiny + 1
                            logLine("!!! JACKPOT: PULLED SHINY GETO !!!")
                            sendDiscordWebhook({
                                title = "JACKPOT!! SHINY GETO PULLED!!",
                                color = 13408767,
                                description = string.format("**%s** pulled **SHINY GETO**!", tostring(LocalPlayer.Name)),
                                fields = {
                                    { name = "Session Pulls", value = string.format("%d Coins + %d Capsules", totalCoinPulls, totalCapPulls), inline = true },
                                },
                                footer = { text = "CG Extreme Auto v4.9 · Auto-Summon JJK" },
                                timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
                            }, getPingText())
                        elseif uName == "Geto" then
                            keptGeto = keptGeto + 1
                            logLine("Pulled Geto (Normal)")
                        else
                            keptShinyMythicCount = keptShinyMythicCount + 1
                            keptShinyMythics[uName] = (keptShinyMythics[uName] or 0) + 1
                            logLine("Kept Shiny Mythical: " .. uName)
                        end
                    end
                end
                if (isNew or forceClean) and (not u.Locked) and (not equipped[uuid]) and isSellableJunk(uName, isShiny) then
                    table.insert(junkBatch, uuid)
                end
            end
        end

        if #junkBatch > 0 and unitActionsRemote and unitActionsRemote:IsA("RemoteEvent") then
            local idx = 1
            while idx <= #junkBatch do
                local chunk = {}
                local stop = math.min(#junkBatch, idx + 39)
                for j = idx, stop do
                    table.insert(chunk, junkBatch[j])
                end
                pcall(function() unitActionsRemote:FireServer("SellUnit", chunk) end)
                idx = stop + 1
                if idx <= #junkBatch then
                    task.wait(0.15)
                end
            end
        end
    end

    local maxSummonBroken = false
    local useItemBroken = false
    local consecutiveFails = 0
    local startClock = os.clock()

    local function stillAllowed()
        if not (alive and CONFIG.Enabled) then return false end
        if reason == "abuse" then
            return CONFIG.AutoSummonOnAbuse and isShinyAbuseActive()
        end
        return manualSummonActive or (CONFIG.SummonNow and not manualSummonConsumed)
    end

    while stillAllowed() do
        local coins, capsules, capUUID, unitCount, maxStorage = getJjkBalance(prof)
        if coins < 200 and capsules < 1 then
            break
        end

        local freeSlots = math.max(0, maxStorage - unitCount)
        if freeSlots < 10 then
            processNewUnitsAndClean(true)
            task.wait(0.45)
            coins, capsules, capUUID, unitCount, maxStorage = getJjkBalance(prof)
            freeSlots = math.max(0, maxStorage - unitCount)
            if freeSlots < 1 then
                logLine("AutoSummon JJK: unit storage full (" .. tostring(unitCount) .. "/" .. tostring(maxStorage) .. ") — stopping safely")
                break
            end
        end

        local hudTag = (reason == "abuse") and string.format("ABUSE x%s SHINY", tostring(adminAbuseShinyMult)) or "MANUAL"
        updateHud(string.format(
            "AUTO-SUMMON [%s]\nCoins: %s | Caps: %d\nPulls: %d | Yuta: %d (Sh:%d) | ShM: %d",
            hudTag, fmtShortNum(coins), capsules, totalCoinPulls + totalCapPulls, keptYuta, keptYutaShiny, keptShinyMythicCount
        ))

        if coins >= 200 then
            local maxCan = math.min(50, math.floor(coins / 200), freeSlots)
            local beforeCoins = coins
            if maxCan >= 2 and not maxSummonBroken then
                pcall(function() summonEvent:FireServer("SummonMaxJJK", maxCan) end)
            elseif maxCan >= 10 then
                pcall(function() summonEvent:FireServer("Summon10JJK") end)
            else
                pcall(function() summonEvent:FireServer("Summon1JJK") end)
            end

            local deadline = os.clock() + 3.5
            local nowCoins = beforeCoins
            while alive and os.clock() < deadline do
                task.wait(0.1)
                local c2 = getJjkBalance(prof)
                if c2 < beforeCoins then
                    nowCoins = c2
                    break
                end
            end

            if nowCoins < beforeCoins then
                local spent = math.max(1, math.floor((beforeCoins - nowCoins) / 200 + 0.5))
                totalCoinPulls = totalCoinPulls + spent
                consecutiveFails = 0
            else
                consecutiveFails = consecutiveFails + 1
                if maxCan >= 2 and not maxSummonBroken then
                    if consecutiveFails == 1 and settingsEvent then
                        pcall(function() settingsEvent:FireServer({ SummonMax = true, InstantSummon = true, SummonAnimation = false }) end)
                        task.wait(0.3)
                    else
                        maxSummonBroken = true
                    end
                end
                if consecutiveFails >= 6 then
                    logLine("AutoSummon JJK: Cursed Coin summons not responding, pausing loop")
                    break
                end
            end
        elseif capsules >= 1 then
            local maxCan = math.min(50, capsules, freeSlots)
            local beforeCaps = capsules
            if capUUID and useItemRemote and useItemRemote:IsA("RemoteEvent") and not useItemBroken then
                pcall(function() useItemRemote:FireServer(capUUID, maxCan) end)
            else
                pcall(function() summonEvent:FireServer(maxCan >= 2 and "OpenJJKCapsules" or "OpenJJKCapsule") end)
            end

            local deadline = os.clock() + 3.5
            local nowCaps = beforeCaps
            while alive and os.clock() < deadline do
                task.wait(0.1)
                local _, k2 = getJjkBalance(prof)
                if k2 < beforeCaps then
                    nowCaps = k2
                    break
                end
            end

            if nowCaps < beforeCaps then
                totalCapPulls = totalCapPulls + (beforeCaps - nowCaps)
                consecutiveFails = 0
            else
                consecutiveFails = consecutiveFails + 1
                if not useItemBroken and consecutiveFails >= 2 then
                    useItemBroken = true
                end
                if consecutiveFails >= 6 then
                    logLine("AutoSummon JJK: JJK Capsule opening not responding, pausing loop")
                    break
                end
            end
        end

        processNewUnitsAndClean(false)
        task.wait(0.12)
    end

    task.wait(0.5)
    processNewUnitsAndClean(true)

    local remCoins, remCaps = getJjkBalance(prof)
    local yutaPity, getoPity = getJjkPity(prof)
    local elapsed = math.max(1, math.floor(os.clock() - startClock))
    local totalPulls = totalCoinPulls + totalCapPulls

    if reason == "manual" then
        manualSummonActive = false
        if remCoins < 200 and remCaps < 1 then
            manualSummonConsumed = true
        end
        if hudRefs.summonBtn then
            hudRefs.summonBtn.Text = "SUMMON JJK NOW"
            hudRefs.summonBtn.BackgroundColor3 = Color3.fromRGB(78, 52, 135)
        end
    end

    if totalPulls > 0 then
        local shList = {}
        for uName, cnt in pairs(keptShinyMythics) do
            table.insert(shList, string.format("%s x%d", uName, cnt))
        end
        table.sort(shList)
        local keptLines = {}
        if keptYutaShiny > 0 then table.insert(keptLines, string.format("**SHINY YUTA x%d**", keptYutaShiny)) end
        if keptYuta > 0 then table.insert(keptLines, string.format("Yuta x%d", keptYuta)) end
        if keptGetoShiny > 0 then table.insert(keptLines, string.format("**SHINY GETO x%d**", keptGetoShiny)) end
        if keptGeto > 0 then table.insert(keptLines, string.format("Geto x%d", keptGeto)) end
        if #shList > 0 then table.insert(keptLines, "Shiny Mythic: " .. table.concat(shList, ", ")) end
        local keptStr = (#keptLines > 0) and table.concat(keptLines, "\n") or "None (all junk auto-sold)"

        logLine(string.format("AutoSummon JJK finished: %d pulls (%d coins + %d caps) in %ds", totalPulls, totalCoinPulls, totalCapPulls, elapsed))
        sendDiscordWebhook({
            title = string.format("JJK Auto-Summon Done (%d pulls)", totalPulls),
            color = (keptYutaShiny > 0 or keptGetoShiny > 0) and 16766720 or ((keptYuta > 0) and 10275071 or 8947967),
            fields = {
                { name = "Account", value = tostring(LocalPlayer.Name), inline = true },
                { name = "Pulls / Time", value = string.format("%d Coins + %d Caps · %d:%02d", totalCoinPulls, totalCapPulls, math.floor(elapsed / 60), elapsed % 60), inline = true },
                { name = "Yuta / Geto Pity", value = string.format("Yuta: %d/50k · Geto: %d/20k", yutaPity, getoPity), inline = true },
                { name = "Kept Highlights", value = keptStr, inline = false },
                { name = "Remaining", value = string.format("%s Cursed Coins · %d JJK Capsules", fmtShortNum(remCoins), remCaps), inline = false },
            },
            footer = { text = "CG Extreme Auto v4.9 · Auto-Summon JJK (" .. tostring(reason) .. ")" },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        })
    end
end

local function runLobby()
    buildHud("LOBBY")
    startInGameAfkKiller(false)
    logLine("Lobby detected — configuring settings & entering Culling Games (" .. CONFIG.Difficulty .. ")")

    -- Wait for DataAccessAPIClient profile to be ready before applying settings
    task.wait(2.0)
    applyGameSettings(false)
    pcall(autoRedeemCodes)
    task.wait(0.6)

    local cgFolder = ReplicatedStorage:WaitForChild("CullingGames", 20)
    local cgRemotes = cgFolder and cgFolder:WaitForChild("Remotes", 15)
    local queueRemote = cgRemotes and cgRemotes:WaitForChild("Queue", 15)

    local cvsFolder = ReplicatedStorage:FindFirstChild("CursesVsSorcerers")
    local cvsRemotes = cvsFolder and cvsFolder:FindFirstChild("Remotes")
    local cvsRequest = cvsRemotes and cvsRemotes:FindFirstChild("Request")

    local queueState = nil
    local lastPickTime = 0
    local lastStartTime = 0
    local podJoinedAt = 0

    if queueRemote then
        trackConn(queueRemote.OnClientEvent:Connect(function(action, state)
            if action == "State" and type(state) == "table" then
                queueState = state
                if podJoinedAt == 0 then
                    podJoinedAt = os.clock()
                end
            elseif action == "Left" or action == "Close" then
                queueState = nil
                podJoinedAt = 0
            end
        end))
    end

    local function walkToFreePod()
        local char = LocalPlayer.Character
        if not char then return false end
        local map = workspace:FindFirstChild("Map")
        local area = map and map:FindFirstChild("JJKEventArea")
        local pods = area and area:FindFirstChild("EventPods")
        if not pods then return false end

        for _, pod in ipairs(pods:GetChildren()) do
            if pod:IsA("Model") then
                local hitbox = pod:FindFirstChild("Hitbox")
                local occupied = pod:GetAttribute("Occupied") == true
                local count = tonumber(pod:GetAttribute("PlayerCount") or pod:GetAttribute("Count")) or 0
                if hitbox and hitbox:IsA("BasePart") and not occupied and count == 0 then
                    local targetPos = hitbox.Position - Vector3.new(0, hitbox.Size.Y / 2 - 3.2, 0)
                    pcall(function() char:PivotTo(CFrame.new(targetPos)) end)
                    logLine("Pivoted into free EventPod: " .. pod.Name)
                    return true
                end
            end
        end
        return false
    end

    local attemptCount = 0
    while alive do
        if CONFIG.Enabled then
            local summonReason = shouldAutoSummonNow(false)
            if summonReason then
                if queueState and queueRemote then
                    logLine("Leaving Culling Games pod for JJK Auto-Summon (" .. summonReason .. ")")
                    pcall(function() queueRemote:FireServer("Leave", nil) end)
                    queueState = nil
                    podJoinedAt = 0
                    task.wait(0.8)
                end
                local okSum, errSum = pcall(runJjkAutoSummon, summonReason)
                if not okSum then
                    logLine("AutoSummon JJK error: " .. tostring(errSum))
                end
                task.wait(1.0)
            elseif queueState and queueState.teleporting then
                updateHud("Status: Teleporting to " .. CONFIG.Difficulty .. "...")
                task.wait(1)
            elseif queueState and queueState.isOwner then
                local diff = tostring(queueState.difficulty or "None")
                updateHud(string.format("In Pod (Owner)\nDifficulty: %s\nTarget: %s", diff, CONFIG.Difficulty))
                local now = os.clock()
                if diff ~= CONFIG.Difficulty then
                    if now - lastPickTime > 1.2 then
                        lastPickTime = now
                        logLine("Picking difficulty: " .. CONFIG.Difficulty)
                        pcall(function() queueRemote:FireServer("Pick", CONFIG.Difficulty) end)
                    end
                else
                    if now - lastStartTime > 1.8 then
                        lastStartTime = now
                        logLine("Starting Culling Games (" .. CONFIG.Difficulty .. ")...")
                        pcall(function() queueRemote:FireServer("Start", nil) end)
                    end
                end
            elseif queueState and not queueState.isOwner then
                -- Joined someone else's pod -> leave & get our own pod so we control Extreme difficulty
                updateHud("In another player's pod -> leaving...")
                logLine("Not pod owner -> leaving pod to grab own pod")
                pcall(function() queueRemote:FireServer("Leave", nil) end)
                queueState = nil
                podJoinedAt = 0
                task.wait(1.5)
            else
                attemptCount = attemptCount + 1
                updateHud(string.format("Joining Culling Games pod...\nAttempt #%d", attemptCount))

                local entered = false
                if cvsRequest and cvsRequest:IsA("RemoteFunction") then
                    local ok, res = pcall(function() return cvsRequest:InvokeServer("play") end)
                    if ok and res ~= false then
                        logLine("Invoked CursesVsSorcerers.Request('play')")
                        entered = true
                    end
                end

                if not entered or attemptCount % 3 == 0 then
                    walkToFreePod()
                end

                -- Re-apply settings once in case profile loaded slightly late
                if attemptCount == 3 then
                    applyGameSettings(false)
                end
                task.wait(2.5)
            end
        else
            updateHud("PAUSED in Lobby")
            task.wait(0.8)
        end
        task.wait(0.35)
    end
end

-- ============================================================================
-- 5. MATCH SOLVER DATA TABLES (VERIFIED FROM Registry & CullingGames.Config)
-- ============================================================================

-- Exact verified unit specs from Registry.Units (zero runtime RegistryAPI/BuffLib dependency!)
-- Note: actual world radius in studs = Range * 0.625 (verified from BuffLib.lua:609 & AutoPlay.Engine.lua:1073)
-- Embedded verified PostU4Rebalance + RegistryOverrides unit data (100% matches live server stats, prices, caps & Air/Ground!)
local RANGE_TO_STUDS = 0.625
local UNIT_DATA = {
    ["Speedwagon"]    = { price = 750,  cap = 1, radius = 2.0,  baseRange = 10,   maxRange = 15, placeType = "Ground", aoeType = "Circle", aoeSize = 0,  upgrades = { 1000, 2500, 4250, 6000, 7500, 8000, 10000 } },
    ["Gojo [Reborn]"] = { price = 4000, cap = 1, radius = 1.25, baseRange = 28,   maxRange = 42, placeType = "Ground", aoeType = "Cone",   aoeSize = 65, upgrades = { 5000, 8000, 11500, 15500, 20500, 27000, 35000 } },
    ["Toji [Evo]"]    = { price = 1250, cap = 2, radius = 1.25, baseRange = 18.5, maxRange = 29, placeType = "Ground", aoeType = "Circle", aoeSize = 8,  upgrades = { 4850, 8000, 11000, 14100, 17150, 20350, 23300 } },
    ["Yuta [Evo]"]    = { price = 1350, cap = 1, radius = 1.25, baseRange = 20,   maxRange = 34, placeType = "Ground", aoeType = "Circle", aoeSize = 5,  upgrades = { 3100, 4750, 6400, 8050, 9700, 11400, 13050, 14700 } },
    ["Geto [Evo]"]    = { price = 5000, cap = 1, radius = 1.25, baseRange = 22,   maxRange = 35, placeType = "Ground", aoeType = "Circle", aoeSize = 10, upgrades = { 6550, 10050, 13550, 17050, 20550, 23950, 27450, 30850 } },
    ["Sukuna"]        = { price = 1500, cap = 2, radius = 1.25, baseRange = 22,   maxRange = 36, placeType = "Ground", aoeType = "Line",   aoeSize = 10, upgrades = { 3800, 5800, 7850, 9850, 11900, 13900, 15950, 17950 } },
    ["Itadori [Evo]"] = { price = 1150, cap = 2, radius = 1.25, baseRange = 18,   maxRange = 30, placeType = "Ground", aoeType = "Circle", aoeSize = 15, upgrades = { 3250, 5000, 6700, 8450, 10150, 11900, 13600, 15300 } },
    ["Todo [Evo]"]    = { price = 1250, cap = 3, radius = 1.25, baseRange = 20,   maxRange = 31, placeType = "Ground", aoeType = "Circle", aoeSize = 15, upgrades = { 3050, 4700, 6250, 7900, 9500, 11050, 12700, 14250 } },
    ["Nobara [Evo]"]  = { price = 1000, cap = 3, radius = 1.25, baseRange = 22,   maxRange = 34, placeType = "Air",    aoeType = "Line",   aoeSize = 10, upgrades = { 2400, 3650, 4900, 6200, 7450, 8700, 9950, 11250 } },
    ["Mahito [Evo]"]  = { price = 1200, cap = 3, radius = 1.25, baseRange = 22,   maxRange = 32, placeType = "Ground", aoeType = "Cone",   aoeSize = 50, upgrades = { 2750, 4200, 5650, 7050, 8500, 9950, 11400, 12800 } },
    ["Megumi [Evo]"]  = { price = 1000, cap = 3, radius = 1.25, baseRange = 22,   maxRange = 34, placeType = "Ground", aoeType = "Cone",   aoeSize = 30, upgrades = { 2350, 3600, 4850, 6100, 7400, 8650, 9900, 11150 } },
    ["Jogo [Evo]"]    = { price = 950,  cap = 3, radius = 1.25, baseRange = 22,   maxRange = 34, placeType = "Ground", aoeType = "Circle", aoeSize = 10, upgrades = { 2250, 3450, 4650, 5850, 7050, 8250, 9450, 10600 } },
    ["Nanami [Evo]"]  = { price = 1300, cap = 3, radius = 1.25, baseRange = 16,   maxRange = 29, placeType = "Ground", aoeType = "Circle", aoeSize = 8,  upgrades = { 1800, 2250, 3000, 3600, 5000, 6500, 7750, 8150 } },
    ["Maki"]          = { price = 1000, cap = 3, radius = 1.25, baseRange = 18,   maxRange = 26, placeType = "Ground", aoeType = "Circle", aoeSize = 8,  upgrades = { 1800, 2050, 2250, 2500, 2750, 3000, 3200, 3450 } },
    ["Takuma"]        = { price = 400,  cap = 3, radius = 1.25, baseRange = 18,   maxRange = 26, placeType = "Ground", aoeType = "Circle", aoeSize = 12, upgrades = { 700, 750, 750, 800, 850, 900, 900, 950 } },
    ["Inumaki"]       = { price = 650,  cap = 4, radius = 1.25, baseRange = 15,   maxRange = 25, placeType = "Ground", aoeType = "Circle", aoeSize = 10, upgrades = { 850, 1000, 1250, 1300, 1850 } },
}

-- Power tier (0..100) calibrated from TRUE PostU4Rebalance DPS, Passives & Air/Boss utility!
-- Note: Rare (Takuma 36.7 DPS), Epic (Inumaki 31.2 DPS) & Legendary (Maki 78.9 DPS) are 10x-46x weaker than Mythics -> ALL AutoRemoved from W1!
local UNIT_TIERS = {
    ["Gojo [Reborn]"] = 100, -- 1537.5 raw DPS, Range 42, Unlimited Void global stop, Bleed/Burn/Slow/Stun
    ["Toji [Evo]"]    = 98,  -- +250% Boss dmg (=1540 Boss raw DPS) + Cursed Pistols Hybrid (100% vs W100 Flying!)
    ["Yuta [Evo]"]    = 97,  -- 1217.8 raw DPS, Range 34, 10% crit +50% cdmg, cap 1->3 #1 Duplicator!
    ["Geto [Evo]"]    = 95,  -- 987.3 raw DPS, Native Hybrid (100% vs W100 Flying!), Range 35, Uzumaki, cap 1->3!
    ["Sukuna"]        = 94,  -- 534 raw -> 144K+ eDPS w/ 3 passives, Hybrid (100% vs Flying!), Range 36, Shrine
    ["Itadori [Evo]"] = 88,  -- 824.4 raw DPS (#4 raw DPS in pool!) + Divergent Fist + Black Flash -> W1-W35 solo carry!
    ["Todo [Evo]"]    = 86,  -- 786.0 raw DPS, Native Hybrid (100% vs W100 Flying!), Besto Frendo synergy
    ["Nobara [Evo]"]  = 84,  -- 616.0 raw DPS, Air placement (100% vs W100 Flying!), Range 34
    ["Mahito [Evo]"]  = 81,  -- 444.4 raw DPS, wide 50-deg Cone, 3 scaling passives, Range 32 (Ground-only)
    ["Megumi [Evo]"]  = 83,  -- 430.0 raw DPS, AUTO-SWITCHED TO NUE (Hybrid 100% vs Flying + 1.5s Stun + 4s BypassStunImmunity Flying Toad!)
    ["Jogo [Evo]"]    = 74,  -- 360.0 raw DPS, Burn AoE (Blazing Trail DISABLED so it NEVER speeds up bosses +30%!)
    ["Nanami [Evo]"]  = 70,  -- 242.9 raw DPS, Weak Point debuff + Overtime (Ground-only)
    ["Maki"]          = 35,  -- PostU4: 78.9 DPS -> AutoRemoved from W1 (3x Itadori opener handles W1-W40 solo!)
    ["Takuma"]        = 20,  -- PostU4: 36.7 DPS -> AutoRemoved from W1
    ["Inumaki"]       = 10,  -- 31.2 DPS -> AutoRemoved from W1
}

-- Units whose SpecialAbility must NOT be registered for AutoUse:
--   * Todo / Yuta: require manual ally selection
--   * Jogo [Evo]: Blazing Trail gives SpeedMultiplier = 1.3 (+30% ENEMY SPEED to Kurourushi Flying across the whole map!!)
--   * Geto [Evo]: Uzumaki WIPES all 150 Spirits (-30% DMG) and DESTROYS Rainbow Dragon (Geto's ONLY Anti-Air attack!)
local MANUAL_SPECIAL_UNITS = {
    ["Todo [Evo]"] = true, -- Boogie Woogie swaps/teleports 1 unit manually on W100
    ["Yuta [Evo]"] = true, -- Cursed Mimicry requires selecting 1 of 5 nearest allies
    ["Toji [Evo]"] = true, -- Manually switch Heavenly Sword (1) on bosses vs Cursed Tool (3) on waves!
    ["Jogo [Evo]"] = true, -- NEVER auto-cast Blazing Trail (+30% enemy speed!)
    ["Geto [Evo]"] = true, -- Keep permanent 150 Spirits (+30% DMG) + permanent Hybrid Rainbow Dragon until W100 exit nuke!
}

-- Hybrid, Air & Anti-Flying Boss units (deal 100%-175% full+ damage to W100 Kurourushi Flying; normal Ground deals 50%)
local HYBRID_UNITS = {
    ["Toji [Evo]"]   = true, -- Manual Heavenly Sword (3.5x * 50% = 175% vs Flying Boss +20% Range!)
    ["Geto [Evo]"]   = true, -- Native Hybrid + permanent 150-Spirit Rainbow Dragon + W100 exit Uzumaki!
    ["Todo [Evo]"]   = true, -- Native Hybrid (786 raw DPS + 25% Air Slow!)
    ["Nobara [Evo]"] = true, -- Air unit (616 raw DPS, Hairpin 390% mid-map exit burst + Straw Resonance +15%!)
    ["Megumi [Evo]"] = true, -- Auto-switched via Ten Shadows -> Nue (Hybrid + 1.5s Stun) / Elephant (30% Boss Slow) + 4s Unstoppable Toad!
}

-- Dedicated single-target / boss-shredder units on W40-W99 boss waves
-- (AoE wave-clearers Gojo/Sukuna/Todo/Nobara/Mahito/Jogo/Megumi stay on "First" so W60/W70 mob packs NEVER leak past bosses!)
local BOSS_FOCUS_UNITS = {
    ["Toji [Evo]"]    = true,
    ["Yuta [Evo]"]    = true,
    ["Geto [Evo]"]    = true,
    ["Itadori [Evo]"] = true, -- Only first 2 copies lock Boss on W40-W99; copy #3 clears leaks on "First"!
}

-- Duplicator preference (Gojo [Reborn] cannot be duplicated; Toji Cursed Pistols is ONLY 440 stunnable Air DPS vs Geto 1,176.5 UNSTUNNABLE Dragon & Todo 920-1,050 DPS + 25% Slow!)
local DUPLICATOR_PRIORITY = {
    ["Geto [Evo]"]    = 100, -- #1 (cap 1->3): 1,176.5 STUN-IMMUNE Rainbow Dragon Air DPS + 550% W100 Uzumaki nuke!
    ["Todo [Evo]"]    = 96,  -- #2 (cap 3->5): 786-1,050 Air DPS + 25% Air Slow + Boogie Woogie (+50% Crit / +100% CritDMG)!
    ["Megumi [Evo]"]  = 93,  -- #3 (cap 3->5): Nue Hybrid + 4s BypassStunImmunity Flying Toad chain-stun (up to 20s freeze!)
    ["Nobara [Evo]"]  = 91,  -- Air + 390% Hairpin exit burst + Straw Resonance +15% team amp
    ["Toji [Evo]"]    = 89,  -- Base cap 2 already melts Ground bosses; NEVER steal late Dups from Geto/Todo/Megumi!
    ["Yuta [Evo]"]    = 88,  -- Ground-only!
    ["Sukuna"]        = 87,  -- Ground-only!
    ["Itadori [Evo]"] = 86,  -- Early W1-W22 opener (2 Dups -> 3x Itadori prevents W43-W55 Exploder chain-stun leaks!)
    ["Mahito [Evo]"]  = 78,
}

-- Guaranteed 3 Rules order (Rule selection is direct, no RNG!)
local RULE_PRIORITY = {
    "TraitHunter",      -- #1 (110 SP): 5%/kill free Trait Orb (~145 free orbs -> ~11 Miracle + ~11 Paladin!)
    "CursedWealth",     -- #2 (145 SP): 2x kill Yen -> max Speedwagon + max entire 20-unit team early!
    "BossSlayer",       -- #3 (180 SP): +25% dmg to all 11 Extreme bosses including 14M HP W100 Kurourushi!
    "SharedStrength",   -- Fallback
    "CursedEfficiency", -- Fallback
    "LuckyUpgrade",     -- Fallback
    "LoneWolf",         -- Fallback
}

-- Augment priority calibrated from 132-run Extreme speed & WR telemetry:
--   * YouAreMe = 48W/0L (100.0% WR!) + 2x allies spawn-camp portal -> top 4 fastest runs (19:47-22:15)!
--   * CursedJackpot = -50% SPA + 2x SP -> drains full 20-trash pool by W38 (22-26 units & -6 to -10 min faster!)
--   * BestoFrendo dynamically promoted to 97 when hybridOwned == 0 (guarantees Anti-Air Todo + 4th Itadori!)
local AUGMENT_SCORES = {
    YouAreMe            = 105, -- 48W/0L (100% WR live!): 25% kills rise as 2x allies spawn-camping & shredding W100!
    CursedJackpot       = 102, -- -50% SPA + 2x SP -> 19-22m clears & drains full pool by W38!
    BlackFlashFever     = 94,  -- 84% W100 WR: huge crit DPS scaling (250%->400%)
    SoulCollector       = 93,  -- Pure Speed (-30% SPA = +43% DPS!) across top carries
    BestoFrendo         = 91,  -- Dynamically boosted to 97 if hybridOwned == 0 (instant free Todo Anti-Air + 4th Itadori!)
    TenderSouls         = 78,  -- 73% W100 WR: 4x 0.5s crit stun + triggers Nobara Straw Resonance (+15% dmg!)
    DoYouFeelLucky      = 64,  -- Zero downside, 25% extra 3rd augment + 25% free shop item
    CursedInheritance   = 56,  -- Synergizes with W96+ Ground-filler liquidation into Gojo/Anti-Air!
    CursedAura          = 48,  -- Weak 0.2%/s passive chip
    HeavenlyRestriction = 40,  -- Zero downside (+0% on traited units; strictly better than Greed -20% or TheStrongest -30%!)
    Greed               = 15,  -- -20% ALL unit damage penalty (kills W62/W100 DPS & slows clears! avoid)
    TheStrongest        = 12,  -- TRAP on 20-unit boards: +100% on 1 unit, -30% on other 19 = -23.5% total DPS!
    GodlyPact           = 1,   -- Sacrifices whole board -> vulnerable to W100 Kurourushi stun
}

-- Trait score table (covers BOTH internal names & DisplayNames)
local TRAIT_SCORES = {
    ["Miracle D"]   = 100, ["Miracle IV"]  = 100,
    ["Miracle B"]   = 98,  ["Miracle II"]  = 98,
    ["Miracle A"]   = 96,  ["Miracle I"]   = 96,
    ["Miracle C"]   = 95,  ["Miracle III"] = 95,
    ["Miracle"]     = 90,
    ["Paladin"]     = 84,
    ["Demon"]       = 78,
    ["Slayer"]      = 75,
    ["Ethereal"]    = 66,
    ["Heavenly"]    = 62,
    ["Exploder"]    = 46,
    ["Anubis"]      = 42,
    ["Archer"]      = 38,
    ["Jackpot"]     = 34,
    ["Warrior3"]    = 28,  ["Warrior III"] = 28,
    ["Agile3"]      = 26,  ["Agile III"]   = 26,
    ["Sniper3"]     = 24,  ["Sniper III"]  = 24,
    ["Wealth"]      = 20,
    ["Warrior2"]    = 18,  ["Warrior II"]  = 18,
    ["Agile2"]      = 16,  ["Agile II"]    = 16,
    ["Sniper2"]     = 14,  ["Sniper II"]   = 14,
    ["Warrior1"]    = 10,  ["Warrior I"]   = 10,
    ["Agile1"]      = 9,   ["Agile I"]     = 9,
    ["Sniper1"]     = 8,   ["Sniper I"]    = 8,
    ["Potential"]   = 5,
    [""]            = 0,
}

local FARM_TRAIT_SCORES = {
    ["Jackpot"]   = 100, -- 1.5x FarmMoneyMult -> 18,750 Yen/wave!
    ["Wealth"]    = 82,  -- 1.25x MoneyMult
    ["Miracle C"] = 78,  ["Miracle III"] = 78,
}

local DOT_UNITS = {
    ["Gojo [Reborn]"] = true,
    ["Jogo [Evo]"]    = true,
    ["Sukuna"]        = true,
    ["Mahito [Evo]"]  = true,
}

local BOSS_WAVES = {
    [20] = true, [40] = true, [50] = true, [60] = true,
    [70] = true, [80] = true, [90] = true, [100] = true,
}

local function getTraitScore(traitName, unitName)
    local t = tostring(traitName or "")
    if unitName == "Speedwagon" then
        return FARM_TRAIT_SCORES[t] or 0
    end
    local score = TRAIT_SCORES[t]
    if not score then
        if string.find(t, "Miracle", 1, true) then
            score = 95
        elseif string.find(t, "Paladin", 1, true) then
            score = 84
        else
            score = 0
        end
    end
    if t == "Ethereal" and DOT_UNITS[unitName] then
        score = 76
    end
    return score
end

local function getTraitDpsMultiplier(traitName)
    local t = tostring(traitName or "")
    if t == "Miracle D" or t == "Miracle IV" or t == "Miracle B" or t == "Miracle II" then return 4.8 end
    if t == "Miracle A" or t == "Miracle I" or t == "Miracle C" or t == "Miracle III" then return 4.5 end
    if t == "Miracle" then return 3.5 end
    if t == "Paladin" then return 2.8 end
    if t == "Demon" then return 2.3 end
    if t == "Slayer" then return 1.8 end
    if t == "Ethereal" or t == "Heavenly" then return 1.45 end
    return 1.0
end

local function getUnitTier(unitName)
    return UNIT_TIERS[unitName] or 60
end

-- ============================================================================
-- 6. MATCH MODULE (PlaceId 87213590469285 / IsLobby == false)
-- ============================================================================
local function runMatch()
    buildHud("MATCH")
    startInGameAfkKiller(true)
    logLine("Match detected — initializing Culling Games Extreme solver...")

    -- Load core game modules safely
    local libs = ReplicatedStorage:WaitForChild("Libs", 20)
    local events = ReplicatedStorage:WaitForChild("Events", 20)
    local unitEvent = events and events:WaitForChild("Unit", 15)
    local voteEvent = events and events:WaitForChild("VoteEvent", 15)
    local endGameEvent = events and events:WaitForChild("EndGame", 15)

    local cgFolder = ReplicatedStorage:WaitForChild("CullingGames", 20)
    local cgRemotes = cgFolder and cgFolder:WaitForChild("Remotes", 15)
    local cgRequest = cgRemotes and cgRemotes:WaitForChild("Request", 15)
    local cgSync = cgRemotes and cgRemotes:WaitForChild("Sync", 15)
    local cgConfig = safeRequire(cgFolder and cgFolder:FindFirstChild("Config"))

    local GameStore = safeRequire(ReplicatedStorage:WaitForChild("GameStore", 15))
    local Packets = safeRequire(ReplicatedStorage:FindFirstChild("Packets"))
    local EnemyPathMovement = safeRequire(ReplicatedStorage:FindFirstChild("EnemyPathMovement"))
    local GameScheduler = safeRequire(libs and libs:FindFirstChild("GameScheduler"))
    local PlacementCheck = safeRequire(libs and libs:FindFirstChild("PlacementCheck"))
    local RegistryAPI = safeRequire(libs and libs:FindFirstChild("RegistryAPI"))
    local BuffLib = safeRequire(libs and libs:FindFirstChild("BuffLib"))
    local DataAccessClient = safeRequire(libs and libs:FindFirstChild("DataAccessAPIClient"))

    local notSavable = LocalPlayer:WaitForChild("notSavable", 20)
    local moneyVal = notSavable and notSavable:WaitForChild("money", 20)

    -- Apply all required settings + ChaosMode + LowGFX
    task.wait(1.5)
    applyGameSettings(true)

    -- Live synced CullingGames state
    local cgState = nil
    local runNumber = 1
    local winsCount = 0
    local lossesCount = 0
    local lastResultStr = "-"
    local matchFinishedHandled = false
    local webhookSentForRun = false
    local matchFinishedAt = 0
    local lastWaveSeen = 0
    local badSpots = {} -- ["rx:rz"] = expireClock
    local lastActionCooldowns = {}
    local farmSoldThisRun = false
    local totalOrbsSpent = 0
    local farmOrbsSpent = 0
    local localTraitLock = {} -- [iuuid] = { trait = string, setAt = os.clock() } prevents 0.5s cgSync race from EVER overwriting Paladin/Miracle!
    local getoMinBossDist = {} -- [iuuid] = closest XZ dist Kurourushi Flying has reached (triggers W100 Uzumaki right before exit!)
    local routeCache = {} -- [jsonStr] = parsed EnemyPathMovement route
    local syncVersion = 0
    local lastOrbSyncVersion = -1
    local speedGear = 2 -- 1 = Full Chaos(100) W12-W99, 2 = Safe 2x Opener (W1-W11) / Temporary Anti-Stall & Anti-Leak 2x Burst, 3 = Locked Final-Boss / Last-Life 2x
    local stallHighSince = 0
    local lastGearSwitchAt = 0
    local gear2Bursts = 0
    local lastSeenBaseHp = 100
    local lastHpDropAt = 0

    local function getMatchDiffInfo()
        local attr = ReplicatedStorage:GetAttribute("CullingGames")
        local diff = (type(attr) == "string" and attr ~= "") and attr or CONFIG.Difficulty
        local mw = (diff == "Hard") and 35 or ((diff == "Medium") and 25 or ((diff == "Easy") and 20 or 100))
        if GameStore then
            local okM, gm = pcall(GameStore.get, "MaxWaves")
            if okM and tonumber(gm) and tonumber(gm) >= 10 then
                mw = tonumber(gm)
            end
        end
        return diff, mw
    end
    local matchDiff, matchMaxWaves = getMatchDiffInfo()
    local sellFarmWave = (matchMaxWaves >= 100) and CONFIG.AutoSellFarmWave or math.max(1, matchMaxWaves - 2)
    local finalBossWave = (matchMaxWaves >= 100) and CONFIG.Safe2xWave or matchMaxWaves

    local function countAliveEnemies()
        local npc = workspace:FindFirstChild("NPC")
        if not npc then return 0 end
        local n = 0
        for _, ch in ipairs(npc:GetChildren()) do
            local a = ch:FindFirstChild("Alive")
            if (not a) or (not a:IsA("BoolValue")) or a.Value == true then
                n = n + 1
            end
        end
        return n
    end

    local function canAct(key, cd)
        local now = os.clock()
        if (lastActionCooldowns[key] or 0) > now then
            return false
        end
        lastActionCooldowns[key] = now + cd
        return true
    end

    local function resetRunState()
        matchFinishedHandled = false
        webhookSentForRun = false
        matchFinishedAt = 0
        lastWaveSeen = 0
        table.clear(badSpots)
        table.clear(lastActionCooldowns)
        table.clear(localTraitLock)
        table.clear(getoMinBossDist)
        table.clear(routeCache)
        farmSoldThisRun = false
        totalOrbsSpent = 0
        farmOrbsSpent = 0
        lastOrbSyncVersion = -1
        speedGear = 2
        stallHighSince = 0
        lastGearSwitchAt = 0
        gear2Bursts = 0
        lastSeenBaseHp = 100
        lastHpDropAt = 0
        matchDiff, matchMaxWaves = getMatchDiffInfo()
        sellFarmWave = (matchMaxWaves >= 100) and CONFIG.AutoSellFarmWave or math.max(1, matchMaxWaves - 2)
        finalBossWave = (matchMaxWaves >= 100) and CONFIG.Safe2xWave or matchMaxWaves
        runNumber = runNumber + 1
        logLine("New run detected (#" .. runNumber .. " · " .. matchDiff .. " " .. matchMaxWaves .. "W) — state reset")
        task.delay(1.0, function()
            if alive then applyGameSettings(true) end
        end)
    end

    if cgSync and cgSync:IsA("RemoteEvent") then
        trackConn(cgSync.OnClientEvent:Connect(function(payload)
            if type(payload) == "table" then
                cgState = payload
                syncVersion = syncVersion + 1
            end
        end))
    end

    if endGameEvent and endGameEvent:IsA("RemoteEvent") then
        trackConn(endGameEvent.OnClientEvent:Connect(function(won, elapsed, _stars, rewards, starRewards, _xp, unitDrops)
            local okW, gw = pcall(function() return GameStore and GameStore.get("CurrentWave") end)
            local w = (okW and tonumber(gw) and tonumber(gw) > 0) and tonumber(gw) or lastWaveSeen
            local okHp, ghp = pcall(function() return GameStore and GameStore.get("BaseHP") end)
            local endHp = (okHp and tonumber(ghp)) or 0
            local sec = tonumber(elapsed) or 0
            local timeStr = string.format("%d:%02d", math.floor(sec / 60), math.floor(sec % 60))
            if won then
                winsCount = winsCount + 1
                lastResultStr = "WIN " .. timeStr
            else
                lossesCount = lossesCount + 1
                lastResultStr = "L W" .. tostring(w)
            end
            local totalRuns = math.max(1, winsCount + lossesCount)
            local wrPct = math.floor((winsCount / totalRuns) * 100 + 0.5)

            local rList = (cgState and type(cgState.rules) == "table" and #cgState.rules > 0) and table.concat(cgState.rules, ", ") or "-"
            local aList = (cgState and type(cgState.augments) == "table" and #cgState.augments > 0) and table.concat(cgState.augments, ", ") or "-"
            local uSummary = {}
            local miracleCnt, paladinCnt = 0, 0
            if cgState and type(cgState.placed) == "table" then
                for _, p in ipairs(cgState.placed) do
                    if not p.economy then
                        local tr = tostring(p.trait or "")
                        if string.find(tr, "Miracle", 1, true) then
                            miracleCnt = miracleCnt + 1
                        elseif string.find(tr, "Paladin", 1, true) then
                            paladinCnt = paladinCnt + 1
                        end
                        table.insert(uSummary, string.format("%s(L%d:%s)", tostring(p.unit), tonumber(p.upgrade) or 0, tr))
                    end
                end
            end

            -- Parse EndGame rewards (Currencies, Items, Units)
            local rewardParts = {}
            local function collectRewardPool(pool)
                if type(pool) ~= "table" then return end
                for cat, tbl in pairs(pool) do
                    if type(tbl) == "table" and (cat == "Currencies" or cat == "Items" or cat == "Units") then
                        for k, v in pairs(tbl) do
                            if type(v) == "number" and v > 0 then
                                table.insert(rewardParts, string.format("+%d %s", v, tostring(k)))
                            elseif type(v) == "string" then
                                table.insert(rewardParts, tostring(v))
                            end
                        end
                    end
                end
            end
            collectRewardPool(rewards)
            collectRewardPool(starRewards)
            if type(unitDrops) == "table" then
                for _, u in ipairs(unitDrops) do
                    if type(u) == "string" then
                        table.insert(rewardParts, "+1 " .. u)
                    elseif type(u) == "table" and u.Name then
                        table.insert(rewardParts, "+1 " .. tostring(u.Name))
                    end
                end
            end
            local rewardText = (#rewardParts > 0) and table.concat(rewardParts, ", ") or (won and "25,000 Cursed Coin, 10 JJK Capsule" or "Checkpoint rewards")

            logLine(string.format("END GAME: %s | Wave %s | Time %.1fs | Run #%d (W:%d L:%d) | R:[%s] | A:[%s] | Units(%d): %s",
                won and "VICTORY!" or "DEFEAT", tostring(w), sec, runNumber, winsCount, lossesCount,
                rList, aList, #uSummary, table.concat(uSummary, " ")))

            local function fmtInt(n)
                local s = tostring(math.floor(tonumber(n) or 0))
                local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
                return (out:gsub("^,", ""))
            end

            local function readCurrentBalanceText()
                if not (DataAccessClient and type(DataAccessClient.GetAPI) == "function") then
                    return nil
                end
                local okApi, api = pcall(function() return DataAccessClient:GetAPI() end)
                if not (okApi and api and type(api.GetLocalProfileClass) == "function") then
                    return nil
                end
                local okProf, prof = pcall(function() return api:GetLocalProfileClass() end)
                if not (okProf and prof and type(prof.GetField) == "function") then
                    return nil
                end
                local okCur, cur = pcall(function() return prof:GetField("Currencies") end)
                local okInv, inv = pcall(function() return prof:GetField("Inventory") end)
                cur = (okCur and type(cur) == "table") and cur or {}
                inv = (okInv and type(inv) == "table") and inv or {}
                local items = {}
                if type(inv.Items) == "table" then
                    for _, it in pairs(inv.Items) do
                        if type(it) == "table" and type(it.Name) == "string" then
                            items[it.Name] = (items[it.Name] or 0) + (tonumber(it.Count) or 1)
                        end
                    end
                end
                local cursedCoins = tonumber(cur["Cursed Coin"]) or 0
                local jjkCapsules = tonumber(items["JJK Capsule"]) or 0
                local gems = tonumber(cur["Gems"]) or 0
                local traitCrystals = tonumber(items["TraitCrystal"]) or tonumber(items["Trait Crystal"]) or 0
                local gold = tonumber(cur["Gold"]) or 0
                return string.format(
                    "Cursed Coins: **%s** · JJK Capsules: **%s**\nGems: **%s** · Trait Crystals: **%s** · Gold: **%s**",
                    fmtInt(cursedCoins), fmtInt(jjkCapsules), fmtInt(gems), fmtInt(traitCrystals), fmtInt(gold)
                )
            end

            -- Send Discord webhook report SYNCHRONOUSLY before voting Restart so 100% of webhooks deliver before any reset/teleport!
            local boardText = table.concat(uSummary, " · ")
            if #boardText > 950 then
                boardText = string.sub(boardText, 1, 947) .. "..."
            end
            local snapGear, snapOrbs, snapBursts = speedGear, totalOrbsSpent, gear2Bursts
            local snapWins, snapLosses, snapWr, snapRun = winsCount, lossesCount, wrPct, runNumber
            local snapDiff, snapMaxW = matchDiff, matchMaxWaves

            matchFinishedHandled = true
            webhookSentForRun = false
            matchFinishedAt = os.clock()

            task.spawn(function()
                -- Brief wait for DataAPIReplicator to sync newly awarded Cursed Coins & JJK Capsules
                task.wait(0.35)
                local balText = readCurrentBalanceText() or "Unavailable"
                pcall(sendDiscordWebhookSync, {
                    title = won and ("Culling Games " .. snapDiff .. " — VICTORY") or ("Culling Games " .. snapDiff .. " — DEFEAT (W" .. tostring(w) .. ")"),
                    color = won and 3066993 or 15158332,
                    fields = {
                        { name = "Account", value = tostring(LocalPlayer.Name), inline = true },
                        { name = "Wave / Time", value = string.format("W%s/%d · %s · HP %d", tostring(w), snapMaxW, timeStr, endHp), inline = true },
                        { name = "Session WR", value = string.format("W:%d / L:%d (%d%%) · #%d", snapWins, snapLosses, snapWr, snapRun), inline = true },
                        { name = "Rewards", value = rewardText, inline = false },
                        { name = "Balance (Now)", value = balText, inline = false },
                        { name = "Rules & Augments", value = string.format("Rules: %s\nAugments: %s", rList, aList), inline = false },
                        { name = string.format("Board (%d units · %d Miracle, %d Paladin)", #uSummary, miracleCnt, paladinCnt), value = (#boardText > 0) and boardText or "-", inline = false },
                    },
                    footer = { text = string.format("CG Extreme Auto v4.9 · G%d (2x:%d) · Orbs %d", snapGear, snapBursts, snapOrbs) },
                    timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
                })
                webhookSentForRun = true

                if alive and CONFIG.Enabled then
                    local leaveReason = shouldAutoSummonNow(true)
                    if leaveReason then
                        requestLobbyEscape(leaveReason)
                    elseif voteEvent then
                        logLine("Webhook delivered -> voting GameFinish Restart")
                        pcall(function() voteEvent:FireServer("GameFinish", "Restart") end)
                    end
                end
            end)
        end))
    end

    -- Guard against ChaosMode getting turned off mid-load (ONLY while speedGear == 1; Gear 2/3 intentionally use 2x Speed!)
    local chaosSync = events and events:FindFirstChild("ChaosModeSync")
    if chaosSync and chaosSync:IsA("RemoteEvent") then
        trackConn(chaosSync.OnClientEvent:Connect(function(isChaosOn)
            if alive and CONFIG.Enabled and speedGear == 1 and (os.clock() - lastGearSwitchAt >= 3.0) and isChaosOn == false and canAct("forceChaosOn", 4.0) then
                logLine("ChaosModeSync reported OFF -> re-enabling ChaosMode (Cap 100)")
                task.spawn(applyGameSettings, true)
            end
        end))
    end

    -- Bi-Directional Anti-Stall Turbo Gearbox:
    --   Gear 1 (W1-W99 normal): ChaosMode ON, ChaosEnemyCap = 100 -> 5s wave skips non-stop!
    --   Gear 2 (Anti-Stall / Soft-Safety 2x Burst): if enemies >= 92 for >=3.5s (Chaos stalled at 1x!) OR W20+ & HP <= 70:
    --           temporarily flips Chaos OFF -> 2x Speed to clear pileup 2x faster, then shifts RIGHT BACK to Gear 1 (Chaos 100) once <=45 mobs & HP > 65!
    --   Gear 3 (Locked 2x Speed): ONLY on Final Boss Wave (W100 Extreme / W35 Hard, no next wave to skip!) OR critical HP <= 55 on W20+!
    local settingsEvent = events and events:FindFirstChild("SettingsEvent")
    local speedReqEvent = events and events:FindFirstChild("GameSpeedRequest")
    local function setSpeed2xMode(targetGear, reasonText)
        speedGear = targetGear
        lastGearSwitchAt = os.clock()
        if targetGear == 2 then
            gear2Bursts = gear2Bursts + 1
        end
        pcall(function()
            settingsEvent:FireServer({
                ChaosMode = false,
                AutoSkip = true,
                AutoSkipBeforeChaos = true,
                AutoSpeed2x = false,
            })
        end)
        task.delay(0.35, function()
            if alive and speedGear == targetGear and speedReqEvent then
                pcall(function() speedReqEvent:FireServer(2) end)
            end
        end)
        logLine(reasonText)
    end

    local function setChaos100Mode(reasonText)
        speedGear = 1
        lastGearSwitchAt = os.clock()
        stallHighSince = 0
        if speedReqEvent then
            pcall(function() speedReqEvent:FireServer(1) end)
        end
        task.delay(0.25, function()
            if alive and speedGear == 1 and settingsEvent then
                pcall(function()
                    settingsEvent:FireServer({
                        ChaosMode = true,
                        AutoChaos = true,
                        AutoSkip = true,
                        AutoSpeed2x = false,
                        ChaosEnemyCap = 100,
                    })
                end)
            end
        end)
        logLine(reasonText)
    end

    local function updateSpeedGear(wave, baseHp, combatCount, bossActive)
        if not settingsEvent then return end
        local now = os.clock()
        local aliveMobs = countAliveEnemies()
        local cCount = tonumber(combatCount) or 6

        -- Track ACTUAL real-time BaseHP drops so an early scratch NEVER permanently traps W20-W99 in slow 2x!
        if baseHp < lastSeenBaseHp then
            lastHpDropAt = now
        end
        lastSeenBaseHp = baseHp

        -- Low-roster W42-W75 safety: unlucky Recruit RNG (<=5 real Mythic+ units) lowers pileup trigger (58 mobs instead of 92)
        -- and pauses Chaos during W60/W80 Bosses so 4-5 units NEVER get swarmed; normal runs (>=6 units) stay 100% full Chaos(100)!
        local lowRosterMid = (wave >= 42 and wave <= 75 and cCount <= 5)
        local lowRosterBoss = (bossActive == true) and ((wave >= 58 and wave <= 64 and cCount <= 5) or (wave >= 78 and wave <= 84 and cCount <= 6))
        local stallThresh = lowRosterMid and 58 or CONFIG.ChaosStallEnemies
        local resumeThresh = lowRosterMid and 32 or CONFIG.ChaosResumeEnemies

        if aliveMobs >= stallThresh then
            if stallHighSince == 0 then
                stallHighSince = now
            end
        else
            stallHighSince = 0
        end

        local activeLeak = (lastHpDropAt > 0 and (now - lastHpDropAt) <= 4.0)
        local leakQuiet = (lastHpDropAt == 0 or (now - lastHpDropAt) >= 18.0)

        -- W1..(ChaosStartWave-1): Safe 2x Opener (100 HP + 2x Itadori + Speedwagon + Trait before Chaos 100!)
        if wave < CONFIG.ChaosStartWave then
            if speedGear ~= 2 and canAct("speedGear", 2.0) then
                setSpeed2xMode(2, string.format("Gear 2 Safe 2x Opener (W%d/%d, HP:%d)", wave, CONFIG.ChaosStartWave - 1, baseHp))
            end
        -- Gear 3 (Locked 2x): Final Boss Wave (W100 / W35) OR true last-life emergency (HP <= 18)
        elseif wave >= finalBossWave or baseHp <= CONFIG.Emergency2xHp then
            if speedGear ~= 3 and canAct("speedGear", 2.5) then
                setSpeed2xMode(3, string.format("Gear 3 LOCKED 2x (W%d, HP:%d, Mobs:%d)", wave, baseHp, aliveMobs))
            end
        elseif speedGear == 1 then
            local stalled = (stallHighSince > 0 and (now - stallHighSince) >= (lowRosterMid and 2.2 or 3.5))
            local minHold = (activeLeak or lowRosterBoss) and 3.0 or 8.0
            if (stalled or activeLeak or lowRosterBoss) and (now - lastGearSwitchAt >= minHold) and canAct("speedGear", 2.0) then
                local why = activeLeak and "Anti-Leak" or (lowRosterBoss and "LowRoster-Boss" or (lowRosterMid and "LowRoster-Pileup" or "Anti-Stall"))
                setSpeed2xMode(2, string.format("Gear 2 %s 2x Burst (W%d, U:%d, Mobs:%d, HP:%d)", why, wave, cCount, aliveMobs, baseHp))
            end
        elseif speedGear == 2 then
            -- As soon as W12+ is reached (and any pileup/leak/low-roster boss is cleared), shift RIGHT BACK into Chaos(100)!
            local holdDone = (lastGearSwitchAt == 0) or (now - lastGearSwitchAt >= 10.0)
            if (not lowRosterBoss) and aliveMobs <= resumeThresh and leakQuiet and baseHp > CONFIG.Emergency2xHp and holdDone and canAct("speedGear", 2.5) then
                setChaos100Mode(string.format("Gear 1 Chaos(100) Active (W%d, Mobs:%d, HP:%d)", wave, aliveMobs, baseHp))
            end
        end

        -- Keep GameSpeed synced with active gear
        if (speedGear == 2 or speedGear == 3) and speedReqEvent and GameStore and canAct("ensure2x", 2.5) then
            local okSpd, curSpd = pcall(GameStore.get, "GameSpeed")
            if okSpd and tonumber(curSpd) == 1 then
                pcall(function() speedReqEvent:FireServer(2) end)
            end
        elseif speedGear == 1 and GameStore and (now - lastGearSwitchAt >= 5.0) and canAct("ensureChaos", 8.0) then
            local okSpd, curSpd = pcall(GameStore.get, "GameSpeed")
            if okSpd and tonumber(curSpd) and tonumber(curSpd) > 1 then
                setChaos100Mode("Gear 1 Re-sync Chaos(100)")
            end
        end
    end

    -- Non-blocking timeout-protected wrapper for CullingGames.Remotes.Request (never hangs main loop!)
    local function cgInvoke(payload)
        if not cgRequest then return { ok = false, message = "No Request remote" } end
        local done = false
        local result = { ok = false, message = "Timeout" }
        task.spawn(function()
            local ok, res = pcall(function()
                return cgRequest:InvokeServer(payload)
            end)
            if ok and type(res) == "table" then
                result = res
            else
                result = { ok = false, message = ok and "Bad response" or tostring(res) }
            end
            done = true
        end)
        local t0 = os.clock()
        while not done and (os.clock() - t0) < 3.5 do
            task.wait(0.05)
        end
        return result
    end

    -- ---- Live Game Data Readers ----
    local function getWave()
        if not GameStore then return 0 end
        local ok, w = pcall(GameStore.get, "CurrentWave")
        return (ok and tonumber(w)) or 0
    end

    local function isGameStarted()
        if not GameStore then return false end
        local ok, v = pcall(GameStore.get, "GameStarted")
        return ok and v == true
    end

    local function isGameFinished()
        if not GameStore then return false end
        local ok, v = pcall(GameStore.get, "GameFinished")
        return ok and v == true
    end

    local function canSkipWave()
        if not GameStore then return false end
        local ok, v = pcall(GameStore.get, "CanSkip")
        return ok and v == true
    end

    local function getBaseHP()
        if not GameStore then return 100 end
        local ok, v = pcall(GameStore.get, "BaseHP")
        return (ok and tonumber(v)) or 100
    end

    local function getYen()
        return (moneyVal and tonumber(moneyVal.Value)) or 0
    end

    local function getSlotbar()
        if not DataAccessClient then return {} end
        local ok, sb = pcall(function()
            return DataAccessClient:GetAPI():GetLocalProfileClass():GetField("Slotbar")
        end)
        return (ok and type(sb) == "table") and sb or {}
    end

    local function getUnitReg(unitName)
        if RegistryAPI and RegistryAPI.registry and RegistryAPI.registry.Units then
            local ok, u = pcall(function()
                return RegistryAPI.registry.Units[unitName]
            end)
            if ok and type(u) == "table" then
                return u
            end
        end
        return nil
    end

    local function getOwnedPlacedModels()
        local out = {}
        local folder = workspace:FindFirstChild("UnitsPlaced")
        if not folder then return out end
        for _, m in ipairs(folder:GetChildren()) do
            if m:IsA("Model") then
                local cfg = m:FindFirstChild("configuration")
                local owner = cfg and cfg:FindFirstChild("Owner")
                if owner and owner.Value == LocalPlayer.Name then
                    table.insert(out, m)
                end
            end
        end
        return out
    end

    local function getCullingPlaceBonus(unitName)
        local raw = LocalPlayer:GetAttribute("CullingPlaceBonus")
        if type(raw) ~= "string" or raw == "" then return 0 end
        local ok, tbl = pcall(HttpService.JSONDecode, HttpService, raw)
        if ok and type(tbl) == "table" and type(tbl[unitName]) == "number" then
            return tbl[unitName]
        end
        return 0
    end

    local function getUnitMaxCap(unitName)
        local udata = UNIT_DATA[unitName]
        local baseCap
        if cgConfig and unitName == cgConfig.YUJI then
            baseCap = cgConfig.YUJI_CAP or 2
        elseif udata then
            baseCap = udata.cap
        else
            local reg = getUnitReg(unitName)
            if reg and reg.configuration and type(reg.configuration.MaxPlacementAmount) == "number" then
                baseCap = reg.configuration.MaxPlacementAmount
            else
                baseCap = 1
            end
        end
        return baseCap + getCullingPlaceBonus(unitName)
    end

    local function countPlacedByName(placedModels, unitName)
        local n = 0
        for _, m in ipairs(placedModels) do
            if m.Name == unitName and m:GetAttribute("CullingGodly") ~= true then
                n = n + 1
            end
        end
        return n
    end

    local function getPriceMultiplier()
        local mult = 1
        if GameStore then
            local ok, m = pcall(GameStore.get, "PriceMultiplier")
            if ok and tonumber(m) and tonumber(m) > 0 then mult = tonumber(m) end
        end
        return mult
    end

    local function getPlacementPrice(slotKey, unitName)
        -- First try live Slotbar UI Yen label (reflects discounts/multipliers)
        local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local main = pg and pg:FindFirstChild("Main")
        local sb = main and main:FindFirstChild("Slotbar")
        local slotFrame = sb and sb:FindFirstChild(slotKey)
        local yenLbl = slotFrame and slotFrame:FindFirstChild("Yen")
        if yenLbl and yenLbl:IsA("TextLabel") then
            local num = tonumber((string.gsub(yenLbl.Text, "[^%d%.]", "")))
            if num and num > 0 then return num end
        end
        -- Embedded verified UNIT_DATA (no RegistryAPI call required)
        local udata = UNIT_DATA[unitName]
        local base = udata and udata.price
        if not base then
            local reg = getUnitReg(unitName)
            base = (reg and reg.configuration and tonumber(reg.configuration.PlacementPrice)) or 1000
        end
        return math.ceil(base * getPriceMultiplier())
    end

    local function getCurrentAndMaxUpgrade(model)
        local cfg = model:FindFirstChild("configuration")
        local curUpg = cfg and cfg:FindFirstChild("CurrentUpgrade")
        local lvl = (curUpg and tonumber(curUpg.Value)) or 0
        local udata = UNIT_DATA[model.Name]
        if udata and type(udata.upgrades) == "table" then
            return lvl, #udata.upgrades
        end
        local reg = getUnitReg(model.Name)
        local upgs = reg and reg.configuration and reg.configuration.UpgradesInfo
        local maxUpg = (type(upgs) == "table" and #upgs) or 0
        return lvl, maxUpg
    end

    local function getUpgradePrice(model)
        local lvl, maxLvl = getCurrentAndMaxUpgrade(model)
        if lvl >= maxLvl then return nil end
        -- Fast, non-yielding lookup using embedded verified UNIT_DATA (avoids BuffLib WaitForChild hangs!)
        local udata = UNIT_DATA[model.Name]
        if udata and type(udata.upgrades) == "table" and udata.upgrades[lvl + 1] then
            local basePrice = udata.upgrades[lvl + 1]
            local mult = getPriceMultiplier()
            -- Account for Philanthropist (-15% Speedwagon aura) & Vow/Majin multipliers if present
            local philDelta = (model:GetAttribute("PhilanthropistBuff") == true) and -0.15 or 0
            local vowMult = tonumber(model:GetAttribute("VowUpgradePriceMultiplier")) or 1
            local majinMult = tonumber(model:GetAttribute("MajinUpgradePriceMultiplier")) or 1
            return math.round(basePrice * math.max(0.1, mult + philDelta + (vowMult - 1) + (majinMult - 1)))
        end
        if BuffLib and type(BuffLib.GetUpgradePrice) == "function" then
            local ok, price = pcall(function() return BuffLib:GetUpgradePrice(model) end)
            if ok and type(price) == "number" and price > 0 then return price end
        end
        local reg = getUnitReg(model.Name)
        local upgs = reg and reg.configuration and reg.configuration.UpgradesInfo
        if type(upgs) == "table" and upgs[lvl + 1] then
            return tonumber(upgs[lvl + 1].UpgradePrice)
        end
        return nil
    end

    -- Build lookup iuuid -> sync placed info (trait, economy, copy uuid)
    local function getSyncPlacedMap()
        local map = {}
        if cgState and type(cgState.placed) == "table" then
            for _, p in ipairs(cgState.placed) do
                if type(p.iuuid) == "string" then
                    map[p.iuuid] = p
                end
            end
        end
        return map
    end

    local function hasRule(ruleId)
        return cgState and type(cgState.rules) == "table" and table.find(cgState.rules, ruleId) ~= nil
    end

    local function hasAugment(augId)
        return cgState and type(cgState.augments) == "table" and table.find(cgState.augments, augId) ~= nil
    end

    -- ============================================================================
    -- 7. DYNAMIC PATH PROJECTION & SMART PLACEMENT ENGINE (TOKYO COLONY)
    -- ============================================================================
    local sampledPath = {} -- array of { pos = Vector3, t = 0..1 }
    local pathBuilt = false

    local function buildPathSamples()
        table.clear(sampledPath)
        local laneFolder = nil
        local mp = workspace:FindFirstChild("MultiPath")
        if mp then
            laneFolder = mp:FindFirstChild("1")
            if not laneFolder then
                for _, ch in ipairs(mp:GetChildren()) do
                    if tonumber(ch.Name) and ch:GetAttribute("Locked") ~= true then
                        laneFolder = ch
                        break
                    end
                end
            end
        end
        if not laneFolder then
            laneFolder = workspace:FindFirstChild("Path")
        end
        if not laneFolder then return false end

        local nodes = {}
        for _, ch in ipairs(laneFolder:GetChildren()) do
            if tonumber(ch.Name) then table.insert(nodes, ch) end
        end
        table.sort(nodes, function(a, b) return tonumber(a.Name) < tonumber(b.Name) end)
        if #nodes == 0 then return false end

        local rawPts = {}
        local function pushPt(v)
            if typeof(v) == "Vector3" and (#rawPts == 0 or (rawPts[#rawPts] - v).Magnitude > 0.2) then
                table.insert(rawPts, v)
            end
        end

        local starter = nodes[1]:FindFirstChild("Starter")
        if starter and starter:IsA("BasePart") then pushPt(starter.Position) end

        for _, n in ipairs(nodes) do
            local cs = n:FindFirstChild("CornerStart")
            local c  = n:FindFirstChild("Corner")
            local ce = n:FindFirstChild("CornerEnd")
            if cs and c and ce and cs:IsA("BasePart") and c:IsA("BasePart") and ce:IsA("BasePart") then
                pushPt(cs.Position)
                for step = 1, 4 do
                    local u = step / 4
                    local p = cs.Position * ((1 - u) ^ 2) + c.Position * (2 * (1 - u) * u) + ce.Position * (u ^ 2)
                    pushPt(p)
                end
            elseif c and c:IsA("BasePart") then
                pushPt(c.Position)
            end
        end

        local endPt = nodes[#nodes]:FindFirstChild("End")
        if endPt and endPt:IsA("BasePart") then pushPt(endPt.Position) end
        if #rawPts < 2 then return false end

        -- Resample evenly along polyline (~65 points)
        local cumLen = { 0 }
        local totalLen = 0
        for i = 2, #rawPts do
            totalLen = totalLen + (rawPts[i] - rawPts[i - 1]).Magnitude
            cumLen[i] = totalLen
        end
        if totalLen < 1 then return false end

        local N = 64
        for s = 0, N do
            local dist = (s / N) * totalLen
            for i = 2, #rawPts do
                if dist <= cumLen[i] or i == #rawPts then
                    local seg = math.max(0.001, cumLen[i] - cumLen[i - 1])
                    local alpha = math.clamp((dist - cumLen[i - 1]) / seg, 0, 1)
                    table.insert(sampledPath, {
                        pos = rawPts[i - 1]:Lerp(rawPts[i], alpha),
                        t = s / N,
                    })
                    break
                end
            end
        end
        pathBuilt = true
        logLine(string.format("Path projected: %d samples (total %.0f studs)", #sampledPath, totalLen))
        return true
    end

    local function makePlacementRayParams(placementType)
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Include
        rp.IgnoreWater = true
        local list = {}
        -- Raycast directly onto PlacementArea folders so overhead trees/props in Map don't mask ground spots;
        -- official PlacementCheck.check() subsequently validates against Map + GroundPlacements + AirPlacements!
        if placementType == "Ground" or placementType == "Hybrid" then
            local g = workspace:FindFirstChild("GroundPlacements")
            if g then table.insert(list, g) end
        end
        if placementType == "Air" or placementType == "Hybrid" then
            local a = workspace:FindFirstChild("AirPlacements")
            if a then table.insert(list, a) end
        end
        rp.FilterDescendantsInstances = list
        return rp
    end

    local function isSpotBlacklisted(x, z)
        local key = tostring(math.round(x * 2)) .. ":" .. tostring(math.round(z * 2))
        local exp = badSpots[key]
        if exp and exp > os.clock() then return true end
        if exp then badSpots[key] = nil end
        return false
    end

    local function blacklistSpot(pos)
        local key = tostring(math.round(pos.X * 2)) .. ":" .. tostring(math.round(pos.Z * 2))
        badSpots[key] = os.clock() + 20
    end

    local function validateSpotAt(x, z, baseY, radius, height, placementType, rayParams)
        if isSpotBlacklisted(x, z) then return nil end
        local origin = Vector3.new(x, baseY + (placementType == "Air" and 34 or 16), z)
        local hit = workspace:Raycast(origin, Vector3.new(0, -180, 0), rayParams)
        if not hit or not hit.Instance or hit.Instance.Name ~= "PlacementArea" then
            return nil
        end
        local parent = hit.Instance.Parent
        local isG = parent == workspace:FindFirstChild("GroundPlacements")
        local isA = parent == workspace:FindFirstChild("AirPlacements")
        if placementType == "Ground" and not isG then return nil end
        if placementType == "Air" and not isA then return nil end
        if placementType == "Hybrid" and not (isG or isA) then return nil end

        local pos = hit.Position
        if PlacementCheck and type(PlacementCheck.check) == "function" then
            local ok, valid = pcall(PlacementCheck.check, pos + Vector3.new(0, 1, 0), radius, height, placementType)
            if ok and valid == true then
                return pos
            end
            return nil
        end
        return pos
    end

    local function distToPathXZ(x, z)
        local best = math.huge
        for i = 1, #sampledPath do
            local p = sampledPath[i].pos
            local d = Vector2.new(x - p.X, z - p.Z).Magnitude
            if d < best then best = d end
        end
        return best
    end

    local function pathCoverageScore(pos, rangeStuds, preferFront)
        local count = 0
        local r2 = rangeStuds * rangeStuds
        local isFront = (preferFront ~= false)
        for _, pt in ipairs(sampledPath) do
            local dx = pt.pos.X - pos.X
            local dz = pt.pos.Z - pos.Z
            if (dx * dx + dz * dz) <= r2 then
                local w
                if isFront then
                    -- Spawn-Killbox weighting for Band 0/1 wave-clearers (mobs die in 3-5s so Chaos NEVER stalls!)
                    w = (pt.t <= 0.28) and 1.70 or ((pt.t <= 0.50) and 1.15 or 0.65)
                else
                    -- Prime S-Chicane weighting for Band 2 Anti-Air/Boss carries & Gojo (maximizes multi-leg Flying Kurourushi coverage!)
                    w = (pt.t >= 0.34 and pt.t <= 0.72) and 1.35 or 1.00
                end
                count = count + w
            end
        end
        return count
    end

    -- AoE Geometry Alignment Score (Line shoots straight down long road segments; Cone sweeps widest road bend!)
    local function aoeGeometryScore(pos, rangeStuds, aoeType, aoeSize)
        if aoeType ~= "Line" and aoeType ~= "Cone" then return 0 end
        local inRange = {}
        local r2 = rangeStuds * rangeStuds
        for _, pt in ipairs(sampledPath) do
            local dx = pt.pos.X - pos.X
            local dz = pt.pos.Z - pos.Z
            local d2 = dx * dx + dz * dz
            if d2 <= r2 and d2 > 0.25 then
                local len = math.sqrt(d2)
                table.insert(inRange, { dx = dx, dz = dz, ux = dx / len, uz = dz / len })
            end
        end
        if #inRange < 2 then return 0 end

        local bestHits = 0
        if aoeType == "Line" then
            -- Half-width in world studs (Line size 10 -> ~4.0-stud half-corridor)
            local halfW = math.max(2.5, (aoeSize or 10) * RANGE_TO_STUDS * 0.55)
            for i = 1, #inRange, 2 do
                local d = inRange[i]
                local hits = 0
                for _, q in ipairs(inRange) do
                    local proj = q.dx * d.ux + q.dz * d.uz
                    if proj > 0 then
                        local perp = math.abs(q.dx * (-d.uz) + q.dz * d.ux)
                        if perp <= halfW then
                            hits = hits + 1
                        end
                    end
                end
                if hits > bestHits then bestHits = hits end
            end
            return bestHits * 16 -- Huge reward for corners looking straight down a long road segment!
        else
            -- Cone (Gojo 65 deg, Mahito 50 deg, Megumi 30 deg): reward spots sweeping max road inside cone angle!
            local cosHalf = math.cos(math.rad((aoeSize or 45) * 0.5))
            for i = 1, #inRange, 2 do
                local d = inRange[i]
                local hits = 0
                for _, q in ipairs(inRange) do
                    if (q.ux * d.ux + q.uz * d.uz) >= cosHalf then
                        hits = hits + 1
                    end
                end
                if hits > bestHits then bestHits = hits end
            end
            return bestHits * 11
        end
    end

    -- Pre-cached valid curb-hugging Ground & Air rooftop spot pools (built once per match -> <3ms placement lookups!)
    -- Covers 4 bands across 88% of lane: 0=Spawn(0.07..0.25), 1=FrontMid(0.25..0.40), 2=PrimeSChicane(0.40..0.64), 3=BackCorridor(0.64..0.88)
    local spotCacheBuilt = false
    local cachedGroundSpots = {} -- sorted by frontScore (Band 0/1 wave-clearers)
    local cachedGroundSpotsMid = {} -- sorted by midScore (Band 2 Prime S-Chicane & Gojo multi-leg coverage!)
    local cachedAirSpots = {} -- Air rooftop spots for Nobara [Evo], sorted by midScore!

    local function buildSpotCache()
        if spotCacheBuilt then return end
        if not pathBuilt then buildPathSamples() end
        if #sampledPath == 0 then return end
        table.clear(cachedGroundSpots)
        table.clear(cachedGroundSpotsMid)
        table.clear(cachedAirSpots)
        local rayParams = makePlacementRayParams("Ground")
        local airRayParams = makePlacementRayParams("Air")
        local groundFolder = workspace:FindFirstChild("GroundPlacements")
        local airFolder = workspace:FindFirstChild("AirPlacements")
        local seen = {}
        local seenAir = {}
        -- Hug the curb tightly (3..10.2 studs from lane centerline) so even Lv.0 short-range units (10-13 studs!) get HUGE path coverage!
        local offsets = { 3.0, 4.5, 6.2, 8.2, 10.2 }
        local airOffsets = { 4.5, 7.0, 9.5, 11.8 }
        local angles = 12
        for i = 1, #sampledPath, 2 do
            local pt = sampledPath[i]
            -- 4 Tier-Reserved Zones along Tokyo Colony:
            --   Band 0 (0.07..0.25): Spawn speedrun zone (Itadori #1-2, Sukuna #1, Yuta #1, front AoE Mythics)
            --   Band 1 (0.25..0.40): Front-Mid overlap (Gojo [Reborn] 62.5r, Geto #1-2 for 150-spirit KillInRange, Itadori #3, Toji #2)
            --   Band 2 (0.40..0.64): PRIME S-CHICANE (geometric center hits 2 road legs -> Toji #1, Todo, Nobara, Megumi, Geto #3!)
            --   Band 3 (0.64..0.88): Back Corridor (Rares/Legs & late overflow!)
            if pt.t >= 0.07 and pt.t <= 0.88 then
                local band = (pt.t <= 0.25) and 0 or ((pt.t <= 0.40) and 1 or ((pt.t <= 0.64) and 2 or 3))
                for _, dist in ipairs(offsets) do
                    for a = 0, angles - 1 do
                        local ang = (a / angles) * math.pi * 2
                        local cx = pt.pos.X + math.cos(ang) * dist
                        local cz = pt.pos.Z + math.sin(ang) * dist
                        local gKey = tostring(math.floor(cx / 2.2)) .. ":" .. tostring(math.floor(cz / 2.2))
                        if not seen[gKey] then
                            seen[gKey] = true
                            local hit = workspace:Raycast(Vector3.new(cx, pt.pos.Y + 16, cz), Vector3.new(0, -180, 0), rayParams)
                            if hit and hit.Instance and hit.Instance.Name == "PlacementArea" and hit.Instance.Parent == groundFolder then
                                local dPath = distToPathXZ(hit.Position.X, hit.Position.Z)
                                if dPath <= 12.5 then
                                    local item = {
                                        pos = hit.Position,
                                        band = band,
                                        dist = dPath,
                                        frontScore = pathCoverageScore(hit.Position, 19.0, true) - dPath * 0.4,
                                        midScore = pathCoverageScore(hit.Position, 20.5, false) - dPath * 0.35,
                                    }
                                    table.insert(cachedGroundSpots, item)
                                    table.insert(cachedGroundSpotsMid, item)
                                end
                            end
                        end
                    end
                end
                if airFolder then
                    for _, dist in ipairs(airOffsets) do
                        for a = 0, 7 do
                            local ang = (a / 8) * math.pi * 2
                            local cx = pt.pos.X + math.cos(ang) * dist
                            local cz = pt.pos.Z + math.sin(ang) * dist
                            local aKey = tostring(math.floor(cx / 2.4)) .. ":" .. tostring(math.floor(cz / 2.4))
                            if not seenAir[aKey] then
                                seenAir[aKey] = true
                                local hit = workspace:Raycast(Vector3.new(cx, pt.pos.Y + 34, cz), Vector3.new(0, -180, 0), airRayParams)
                                if hit and hit.Instance and hit.Instance.Name == "PlacementArea" and hit.Instance.Parent == airFolder then
                                    local dPath = distToPathXZ(hit.Position.X, hit.Position.Z)
                                    if dPath <= 13.5 then
                                        table.insert(cachedAirSpots, {
                                            pos = hit.Position,
                                            band = band,
                                            dist = dPath,
                                            midScore = pathCoverageScore(hit.Position, 21.0, false) - dPath * 0.3,
                                        })
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        table.sort(cachedGroundSpots, function(a, b) return a.frontScore > b.frontScore end)
        table.sort(cachedGroundSpotsMid, function(a, b) return a.midScore > b.midScore end)
        table.sort(cachedAirSpots, function(a, b) return a.midScore > b.midScore end)
        spotCacheBuilt = true
        logLine(string.format("Spot cache ready: %d Ground + %d Air rooftop spots (4 echelons)", #cachedGroundSpots, #cachedAirSpots))
    end

    local function findBestSpot(unitName, placedModels)
        if not pathBuilt then buildPathSamples() end
        if not spotCacheBuilt then buildSpotCache() end
        local udata = UNIT_DATA[unitName]
        local reg = (not udata) and getUnitReg(unitName) or nil
        local cfg = reg and reg.configuration or {}
        local isFarm = (unitName == "Speedwagon" or cfg.UnitType == "Farm")
        local placementType = (udata and udata.placeType) or cfg.PlacementType or "Ground"
        local radius = (udata and udata.radius) or (reg and type(reg.Radius) == "number" and (reg.Radius / 2)) or (PlacementCheck and PlacementCheck.DEFAULT_CIRCLE or 1.3164)
        local height = (PlacementCheck and PlacementCheck.DEFAULT_HEIGHT) or 2.8112
        local upgs = cfg.UpgradesInfo
        local baseRangeStat = (udata and udata.baseRange) or tonumber(cfg.Range) or 18
        local maxRangeStat = (udata and udata.maxRange) or (type(upgs) == "table" and #upgs > 0 and tonumber(upgs[#upgs].Range)) or baseRangeStat
        -- REAL world range in studs = stat * 0.625!
        local baseStuds = baseRangeStat * RANGE_TO_STUDS
        local maxStuds = maxRangeStat * RANGE_TO_STUDS
        local maxAllowedDistFromPath = math.max(5.5, baseStuds - 2.2) -- Guaranteed Lv.0 hits the lane!
        local rayParams = makePlacementRayParams(placementType)

        -- 1. Farm placement: prefer 2nd-row behind front carries (10.5..15.5 studs from lane, <=8.8 studs from 1st carry)
        --    so Speedwagon's Philanthropist passive (9.375-stud radius at Lv.4+) gives -15% upgrade discount to 5 carries
        --    WITHOUT taking prime curb-hugging (3..10 stud) combat spots! Fallback to far spot (22..95 studs) if blocked.
        if isFarm then
            local anchorPos = nil
            for _, m in ipairs(placedModels) do
                if m.Name ~= "Speedwagon" then
                    anchorPos = m:GetPivot().Position
                    break
                end
            end
            if anchorPos and #sampledPath > 0 then
                local bestPos, bestScore = nil, -1e9
                for _, r in ipairs({ 6.0, 7.2, 8.4 }) do
                    for a = 0, 15 do
                        local ang = (a / 16) * math.pi * 2
                        local cx = anchorPos.X + math.cos(ang) * r
                        local cz = anchorPos.Z + math.sin(ang) * r
                        local dPath = distToPathXZ(cx, cz)
                        if dPath >= 10.5 and dPath <= 16.0 then
                            local valid = validateSpotAt(cx, cz, anchorPos.Y, radius, height, "Ground", rayParams)
                            if valid then
                                local dRealPath = distToPathXZ(valid.X, valid.Z)
                                local dAnchor = Vector2.new(valid.X - anchorPos.X, valid.Z - anchorPos.Z).Magnitude
                                if dRealPath >= 10.2 and dAnchor <= 8.9 then
                                    local sc = (10 - dAnchor) * 4 + (16 - math.abs(dRealPath - 12.2)) * 2
                                    if sc > bestScore then
                                        bestScore = sc
                                        bestPos = valid
                                    end
                                end
                            end
                        end
                    end
                end
                if bestPos then return bestPos end
            end

            local gFolder = workspace:FindFirstChild("GroundPlacements")
            local bestPos, bestDist = nil, -1
            if gFolder then
                for _, part in ipairs(gFolder:GetChildren()) do
                    if part:IsA("BasePart") and part.Name == "PlacementArea" then
                        local p = part.Position
                        local d = (#sampledPath > 0) and distToPathXZ(p.X, p.Z) or 50
                        if d >= 22 and d <= 95 and d > bestDist then
                            local valid = validateSpotAt(p.X, p.Z, p.Y, radius, height, "Ground", rayParams)
                            if valid then
                                bestDist = d
                                bestPos = valid
                                if d >= 45 then return bestPos end
                            end
                        end
                    end
                end
            end
            if bestPos then return bestPos end
        end

        -- 2. Front-Loaded Spawn Killbox + Staggered Anti-Kurourushi Flying Echelons (cuts 8-12 min off W50-W99!):
        --    * Band 0 (t=0.06..0.25 Spawn Killbox): Gojo [Reborn] (62.5 studs = t=0.00..0.42!), Sukuna, Yuta, Geto #1, Itadori #1-2, Mahito #1, Jogo #1, Nanami #1!
        --      Melts every normal wave within 3-5s of spawning -> keeps alive enemies ~25-45 << 100 so Chaos(100) NEVER stalls!
        --    * Band 1 (t=0.25..0.40 Crosswalk Bend): Itadori #3, Todo #1, Megumi #1 (Nue), Nobara #1, Toji #1, Geto #2, overflow AoE Mythics!
        --    * Band 2 (t=0.40..0.64 Prime S-Chicane Fortress): Geto #3, Todo #2-3, Megumi #2-3, Nobara #2, Toji #2 (Anti-Kurourushi Flying!)
        --    * Band 3 (t=0.64..0.88 Back Corridor): ONLY overflow 3rd+ Hybrid copies (Todo #4, Megumi #4, Toji #3) & Rares/Legs — NEVER main carries!
        local combatPlaced = {}
        local sameNameCount = 0
        for _, m in ipairs(placedModels) do
            if m.Name ~= "Speedwagon" then
                table.insert(combatPlaced, m)
                if m.Name == unitName then
                    sameNameCount = sameNameCount + 1
                end
            end
        end

        local uTier = getUnitTier(unitName)
        local wantBand = 0
        if uTier < 70 then
            wantBand = 3
        elseif unitName == "Gojo [Reborn]" then
            -- 62.5-stud massive radius from Band 1 covers BOTH Band 0 spawn killbox AND Band 2 Prime S-Chicane!
            wantBand = 1
        elseif unitName == "Sukuna" or unitName == "Yuta [Evo]" then
            -- Ground-only high-DPS carries own Band 0/1 Spawn Killbox (melts W12-W99 in 3-5s!)
            wantBand = (sameNameCount == 0) and 0 or 1
        elseif unitName == "Geto [Evo]" then
            -- Geto ONLY gains GetoSpirits on KillInRange (GetoCombat.lua:288)!
            -- #1 & #2 in Band 1 (front-mid overlap -> instant 150/150 Spirits + permanent Rainbow Dragon + Leech/Centipede/OneEyed + Boogie Woogie target!), #3 in Band 2!
            wantBand = (sameNameCount <= 1) and 1 or 2
        elseif unitName == "Toji [Evo]" then
            -- Anti-Air Boss-shredder: #1 Prime S-Chicane (Band 2), #2 Front-Mid (Band 1), #3 S-Chicane (Band 2)!
            wantBand = (sameNameCount == 0) and 2 or ((sameNameCount == 1) and 1 or 2)
        elseif unitName == "Itadori [Evo]" then
            -- #1 & #2 lock Spawn Killbox (Band 0); #3 locks Crosswalk (Band 1); #4 joins Band 2 (BestoFrendo synergy with Todo!)
            wantBand = (sameNameCount <= 1) and 0 or ((sameNameCount == 2) and 1 or 2)
        elseif unitName == "Nobara [Evo]" then
            -- Air unit + Hairpin 390% exit burst: #1 Prime S-Chicane (Band 2), #2 Band 1, #3 Band 2!
            wantBand = (sameNameCount == 0) and 2 or ((sameNameCount == 1) and 1 or 2)
        elseif HYBRID_UNITS[unitName] then
            -- Anti-Air Hybrids (Todo, Megumi-Nue): own Band 2 Prime S-Chicane FIRST so 1.5x-speed Flying Kurourushi NEVER slips past!
            local m = sameNameCount % 3
            wantBand = (m == 0) and 2 or ((m == 1) and 1 or 2)
        else
            -- AoE Ground Mythics (Mahito, Jogo, Nanami): Spawn Killbox (Band 0) & Front-Mid (Band 1) to speed-clear W12-W99!
            wantBand = (#combatPlaced % 2 == 0) and 0 or 1
        end

        -- Special Besto Frendo synergy: keep Todo & Itadori within range of each other
        local bestoPartnerPos = nil
        if hasAugment("BestoFrendo") and (unitName == "Todo [Evo]" or unitName == "Itadori [Evo]") then
            local wantName = (unitName == "Todo [Evo]") and "Itadori [Evo]" or "Todo [Evo]"
            for _, m in ipairs(combatPlaced) do
                if m.Name == wantName then
                    bestoPartnerPos = m:GetPivot().Position
                    break
                end
            end
        end

        local aoeType = (udata and udata.aoeType) or "Circle"
        local aoeSize = (udata and udata.aoeSize) or 10

        local preferFrontCov = (wantBand <= 1 and unitName ~= "Gojo [Reborn]")

        local function scoreSpot(valid, inPreferredBand, dPath)
            local baseCov = pathCoverageScore(valid, baseStuds, preferFrontCov)
            local maxCov = pathCoverageScore(valid, maxStuds, preferFrontCov)
            -- HARD REJECT any spot that cannot hit the path right at Lv.0!
            if dPath > maxAllowedDistFromPath or baseCov < 2.0 then
                return nil
            end

            -- Strongly favor real Lv.0 + Max stud coverage + AttackType geometry (Line down straightaways, Cone into bends!)
            local curbBonus = (uTier < 70) and ((dPath >= 5.5) and 16 or -12) or (math.max(0, 10 - dPath) * 3.5)
            local aoeBonus = aoeGeometryScore(valid, maxStuds, aoeType, aoeSize)
            local score = (baseCov * 6 + maxCov * 10) + curbBonus + aoeBonus
            if inPreferredBand then score = score + 55 end

            -- Anti-Kurourushi Acid Barrage:
            --   1) 2-stud splash stun per glob -> heavy penalty if closer than 3.6 studs to ANY existing unit!
            --   2) 40-stud 3-target barrage -> penalize stacking >3 high-tier carries within 36 studs!
            local nearbyHighTier = 0
            local tooCloseSplash = false
            for _, m in ipairs(combatPlaced) do
                local mp = m:GetPivot().Position
                local d2 = Vector2.new(mp.X - valid.X, mp.Z - valid.Z).Magnitude
                if d2 < 3.6 then
                    tooCloseSplash = true
                end
                if d2 < 36 and getUnitTier(m.Name) >= 80 then
                    nearbyHighTier = nearbyHighTier + 1
                end
            end
            if tooCloseSplash then
                score = score - 45 -- Prevents 1 Acid Barrage glob from double-stunning adjacent carries!
            end
            if nearbyHighTier >= 3 then
                score = score - (nearbyHighTier - 2) * 16
            end

            if hasRule("LoneWolf") then
                local crowded = false
                for _, m in ipairs(combatPlaced) do
                    local mp = m:GetPivot().Position
                    if Vector2.new(mp.X - valid.X, mp.Z - valid.Z).Magnitude <= maxStuds then
                        crowded = true
                        break
                    end
                end
                if not crowded then score = score + 40 end
            end

            if bestoPartnerPos then
                local dp = Vector2.new(bestoPartnerPos.X - valid.X, bestoPartnerPos.Z - valid.Z).Magnitude
                if dp <= baseStuds * 1.1 then score = score + 55 end
            end

            return score
        end

        -- Fast path: evaluate pre-cached curb-hugging Ground OR Air rooftop spots (< 4ms!), preferring wantBand first!
        local bestPos, bestScore = nil, -1e9
        local pool = nil
        if placementType == "Ground" and #cachedGroundSpots > 0 then
            pool = preferFrontCov and cachedGroundSpots or cachedGroundSpotsMid
        elseif placementType == "Air" and #cachedAirSpots > 0 then
            pool = cachedAirSpots
        end
        if pool then
            local function scanBand(onlyPreferred)
                local checkedValid = 0
                for _, item in ipairs(pool) do
                    if (not onlyPreferred or item.band == wantBand) and item.dist <= maxAllowedDistFromPath then
                        local p = item.pos
                        if not isSpotBlacklisted(p.X, p.Z) then
                            local okChk = true
                            if PlacementCheck and type(PlacementCheck.check) == "function" then
                                local ok, valid = pcall(PlacementCheck.check, p + Vector3.new(0, 1, 0), radius, height, placementType)
                                okChk = (ok and valid == true)
                            end
                            if okChk then
                                local sc = scoreSpot(p, item.band == wantBand, item.dist)
                                if sc then
                                    checkedValid = checkedValid + 1
                                    if sc > bestScore then
                                        bestScore = sc
                                        bestPos = p
                                    end
                                    if checkedValid >= 48 then break end
                                end
                            end
                        end
                    end
                end
            end
            scanBand(true)
            if not bestPos then
                scanBand(false)
            end
            if bestPos then return bestPos end
        end

        -- Fallback scan along full path curb (if front/mid is completely packed, or uncached Air rooftop!)
        if #sampledPath > 0 then
            local scanDists = (placementType == "Air") and { 5.0, 7.5, 9.5, 11.5 } or { 3.5, 5.5, 7.5 }
            local minT = (placementType == "Air" and wantBand == 2) and 0.34 or 0.05
            local maxT = (unitName == "Nobara [Evo]") and 0.74 or 0.96
            for i = 1, #sampledPath, 2 do
                local pt = sampledPath[i]
                if pt.t >= minT and pt.t <= maxT then
                    local ptBand = (pt.t <= 0.25) and 0 or ((pt.t <= 0.40) and 1 or ((pt.t <= 0.64) and 2 or 3))
                    for _, dist in ipairs(scanDists) do
                        for a = 0, 7 do
                            local ang = (a / 8) * math.pi * 2
                            local cx = pt.pos.X + math.cos(ang) * dist
                            local cz = pt.pos.Z + math.sin(ang) * dist
                            local valid = validateSpotAt(cx, cz, pt.pos.Y, radius, height, placementType, rayParams)
                            if valid then
                                local dPath = distToPathXZ(valid.X, valid.Z)
                                local sc = scoreSpot(valid, ptBand == wantBand, dPath)
                                if sc and sc > bestScore then
                                    bestScore = sc
                                    bestPos = valid
                                end
                            end
                        end
                    end
                end
            end
            if bestPos then return bestPos end
        end

        -- Final fallback: GroundPlacements or AirPlacements parts that STILL strictly reach the path at maxStuds!
        if not bestPos then
            local folderName = (placementType == "Air") and "AirPlacements" or "GroundPlacements"
            local pFolder = workspace:FindFirstChild(folderName)
            if pFolder then
                for _, part in ipairs(pFolder:GetChildren()) do
                    if part:IsA("BasePart") and part.Name == "PlacementArea" then
                        local dPath = (#sampledPath > 0) and distToPathXZ(part.Position.X, part.Position.Z) or 0
                        if dPath <= maxStuds - 2.0 then
                            local valid = validateSpotAt(part.Position.X, part.Position.Z, part.Position.Y, radius, height, placementType, rayParams)
                            if valid then
                                local sc = pathCoverageScore(valid, maxStuds, preferFrontCov) - dPath
                                if sc > bestScore then
                                    bestScore = sc
                                    bestPos = valid
                                end
                            end
                        end
                    end
                end
            end
        end

        return bestPos
    end

    local function placeUnitFromSlot(slotKey, unitName, uuid, pos)
        if not (unitEvent and pos) then return false end
        local before = 0
        for _, m in ipairs(getOwnedPlacedModels()) do
            if m:GetAttribute("UUID") == uuid or m.Name == unitName then
                before = before + 1
            end
        end

        local payload = {
            slot = slotKey,
            position = CFrame.new(pos + Vector3.new(0, 1, 0)),
            rot = 0,
        }
        pcall(function() unitEvent:FireServer("Place", payload) end)

        local t0 = os.clock()
        while os.clock() - t0 < 1.5 do
            local after = 0
            for _, m in ipairs(getOwnedPlacedModels()) do
                if m:GetAttribute("UUID") == uuid or m.Name == unitName then
                    after = after + 1
                end
            end
            if after > before then
                logLine(string.format("Placed %s (%s) at (%.0f, %.0f)", unitName, slotKey, pos.X, pos.Z))
                return true
            end
            task.wait(0.05)
        end

        blacklistSpot(pos)
        return false
    end

    -- ============================================================================
    -- 8. CURSED TABLET & ROGUELIKE BRAIN (SP + FREE ORBS + SOULS + RULES + AUGS)
    -- ============================================================================
    local function processFreeCullingActions(placedModels)
        if not (cgState and cgState.active) then return false end
        local syncPlaced = getSyncPlacedMap()

        -- 1. Prep Ready Vote (instant start between waves)
        if cgState.phase == "Prep" and not cgState.voted and canAct("prepVote", 0.4) then
            local res = cgInvoke({ action = "Vote" })
            if res.ok then logLine("Voted READY (skipped prep)") end
            return true
        end

        -- 2. Full AutoRemove for Rare / Epic / Legendary from Wave 1:
        --    With Zero-RNG 3x Itadori [Evo] (Band 0->1->2 by W13), Takuma (36.7 DPS), Inumaki (31.2 DPS) & Maki (78.9 DPS)
        --    are never needed -> saves 87,000 Yen, saves 6-9 Trait Orbs & keeps 100% of map spots Mythic/Secret/Exclusive/Reborn!
        local autoRem = type(cgState.autoRemove) == "table" and cgState.autoRemove or {}
        local function syncAutoRemove(rarity, wantOn)
            local isOn = table.find(autoRem, rarity) ~= nil
            if isOn ~= wantOn and canAct("autoRem_" .. rarity, 2.5) then
                local res = cgInvoke({ action = "AutoRemove", rarity = rarity })
                if res.ok then
                    logLine((wantOn and "Enabled" or "Disabled") .. " AutoRemove: " .. rarity)
                    return true
                end
            end
            return false
        end
        if syncAutoRemove("Rare", true) then return true end
        if syncAutoRemove("Epic", true) then return true end
        if syncAutoRemove("Legendary", true) then return true end

        -- 3. Cursed Inheritance pending prompt (free! Hand +35% DMG, +15% Range, +10% Crit to top W100 Anti-Air / Gojo carry!)
        if type(cgState.inheritPending) == "table" and type(cgState.inheritPending.targets) == "table" and #cgState.inheritPending.targets > 0 then
            if canAct("inherit", 1.2) then
                local bestTarget, bestSc = cgState.inheritPending.targets[1], -1
                for _, iuuid in ipairs(cgState.inheritPending.targets) do
                    local info = syncPlaced[iuuid]
                    if info and not info.economy then
                        local airBonus = (info.unit == "Gojo [Reborn]" or HYBRID_UNITS[info.unit]) and 400 or 0
                        local sc = getUnitTier(info.unit) * 10 + airBonus + getTraitScore(info.trait, info.unit)
                        if sc > bestSc then
                            bestSc = sc
                            bestTarget = iuuid
                        end
                    end
                end
                local res = cgInvoke({ action = "Inherit", target = bestTarget })
                if res.ok then
                    local info = syncPlaced[bestTarget]
                    logLine("Applied Cursed Inheritance to " .. tostring(info and info.unit or "top carry"))
                end
                return true
            end
        end

        -- 4. Soul Collector pending enhancement (free! Every 100 kills)
        if (tonumber(cgState.soulPending) or 0) > 0 and type(cgState.soulTargets) == "table" and #cgState.soulTargets > 0 then
            if canAct("soul", 1.0) then
                local bestTarget, bestScore = cgState.soulTargets[1], -1
                for _, iuuid in ipairs(cgState.soulTargets) do
                    local info = syncPlaced[iuuid]
                    if info and not info.economy then
                        local sc = getUnitTier(info.unit) * 10 + getTraitScore(info.trait, info.unit)
                        if sc > bestScore then
                            bestScore = sc
                            bestTarget = iuuid
                        end
                    end
                end
                -- Pure Speed (-10% SPA -> 3x = -30% SPA = +42.9% multiplicative DPS & faster Shielder/wave clears!)
                -- Only mix 1/3 Precision on BlackFlashFever; NEVER waste stacks on weak additive Strength (+3% on Miracle)!
                local enh = "Speed"
                if hasAugment("BlackFlashFever") and (math.floor(os.clock()) % 3 == 0) then
                    enh = "Precision"
                end
                local res = cgInvoke({ action = "Soul", target = bestTarget, enhancement = enh })
                if res.ok then
                    local info = syncPlaced[bestTarget]
                    logLine("Soul Enhanced " .. (info and info.unit or "unit") .. " (" .. enh .. ")")
                end
                return true
            end
        end

        -- 5. FREE Stored Trait Orbs from TraitHunter (cgState.orbs > 0)!
        --    ZERO-RACE-CONDITION SAFE LADDER (fixes 0.5s REFRESH_SECONDS overwrite bug that wiped Paladin/Miracle!):
        --      * Waits for fresh cgSync (>0.5s) AND tracks localTraitLock[iuuid] so a freshly rolled Secret can NEVER be overwritten!
        --      * Guards W95-W99 (<5 orbs) against breaking Demon/Slayer right before W100 Kurourushi.
        local orbsAvail = tonumber(cgState.orbs) or 0
        local function effectiveTraitOf(p)
            local lock = p and p.iuuid and localTraitLock[p.iuuid]
            if lock and (os.clock() - lock.setAt) < 3.0 then
                return lock.trait
            end
            return p and p.trait or ""
        end
        if orbsAvail > 0 and syncVersion ~= lastOrbSyncVersion and type(cgState.placed) == "table" and #cgState.placed > 0 then
            if canAct("useOrb", 0.55) then
                local wave = getWave()
                local target = nil
                local lateGuard = (wave >= (matchMaxWaves - 5) and orbsAvail < 5)

                -- Stage 0: burn first 4-6 low-cap orbs onto Speedwagon FIRST, but NEVER leave Itadori #1 traitless past W11!
                if totalOrbsSpent < 6 and (wave <= 11 or totalOrbsSpent < 4) then
                    for _, p in ipairs(cgState.placed) do
                        if p.economy then
                            local tScore = getTraitScore(effectiveTraitOf(p), p.unit)
                            if tScore < 100 then
                                target = p
                                break
                            end
                        end
                    end
                    if not target then
                        local bestDumpScore = 1e9
                        for _, p in ipairs(cgState.placed) do
                            if not p.economy then
                                local tScore = getTraitScore(effectiveTraitOf(p), p.unit)
                                if tScore < 62 then
                                    local pri = tScore * 100 + getUnitTier(p.unit)
                                    if pri < bestDumpScore then
                                        bestDumpScore = pri
                                        target = p
                                    end
                                end
                            end
                        end
                    end
                end

                -- Stage 1a: every Mythic+ combat unit (>=70) gets strong Mythical+ baseline (Slayer 75 / Demon 78 / Paladin 84 / Miracle* 90+)
                if not target then
                    local bestPri = -1
                    for _, p in ipairs(cgState.placed) do
                        if not p.economy and getUnitTier(p.unit) >= 70 then
                            local tScore = getTraitScore(effectiveTraitOf(p), p.unit)
                            if tScore < 75 then
                                local pri = getUnitTier(p.unit) * 100 - tScore
                                if pri > bestPri then
                                    bestPri = pri
                                    target = p
                                end
                            end
                        end
                    end
                end

                -- Stage 1a-secret: Guarantee at least ONE main carry (>=85, e.g. Itadori #1) hits Paladin/Miracle (>=84) FIRST
                -- so unlucky Speedwagon Jackpot rolls NEVER leave our W20-W45 opener stuck on Demon/Ethereal!
                if not target and not lateGuard then
                    local anyFrontSecret = false
                    local bestCarry, bestCarryPri = nil, -1
                    for _, p in ipairs(cgState.placed) do
                        if not p.economy and getUnitTier(p.unit) >= 85 then
                            local tScore = getTraitScore(effectiveTraitOf(p), p.unit)
                            if tScore >= 84 then
                                anyFrontSecret = true
                                break
                            else
                                local pri = getUnitTier(p.unit) * 100 - tScore
                                if pri > bestCarryPri then
                                    bestCarryPri = pri
                                    bestCarry = p
                                end
                            end
                        end
                    end
                    if not anyFrontSecret and bestCarry then
                        target = bestCarry
                    end
                end

                -- Stage 1b: Roll JACKPOT (1.5x FarmMoneyMult = 18,750 Yen/wave = +468k extra Yen!) on Speedwagon!
                -- Capped at 10 orbs (accepts Wealth 82+ after 6 tries) so W25-W45 carries are NEVER orb-starved!
                if not target and wave <= 48 and farmOrbsSpent < 10 then
                    local wantFarmScore = (farmOrbsSpent >= 6) and 82 or 100
                    for _, p in ipairs(cgState.placed) do
                        if p.economy then
                            local tScore = getTraitScore(effectiveTraitOf(p), p.unit)
                            if tScore < wantFarmScore then
                                target = p
                                break
                            end
                        end
                    end
                end

                -- Stage 2: Secret (Paladin 84 / Miracle* 90+) FIRST on S-Tier carries (Gojo / Geto / Toji / Yuta / Sukuna)!
                -- Even at W95+, NEVER leave Gojo [Reborn] or Geto [Evo] stuck on Slayer/Demon if we have >=2 orbs!
                if not target and ((not lateGuard) or orbsAvail >= 2) then
                    local bestPri = -1
                    for _, p in ipairs(cgState.placed) do
                        if not p.economy and getUnitTier(p.unit) >= 92 then
                            local allowLate = (not lateGuard) or (p.unit == "Gojo [Reborn]" or p.unit == "Geto [Evo]")
                            if allowLate then
                                local tScore = getTraitScore(effectiveTraitOf(p), p.unit)
                                if tScore < 84 then
                                    local bonus = (p.unit == "Geto [Evo]" or p.unit == "Gojo [Reborn]") and 400 or 0
                                    local pri = getUnitTier(p.unit) * 100 + bonus - tScore
                                    if pri > bestPri then
                                        bestPri = pri
                                        target = p
                                    end
                                end
                            end
                        end
                    end
                end

                -- Stage 3: ALWAYS lock Paladin+ (>=84) on ALL strong Mythics (Itadori / Todo / Nobara / Megumi / Mahito >=80) FIRST!
                -- Fixes v4.6/v4.7 bug where >6 vs >=6 skipped Stage 3 and let Stage 4 cannibalize Paladin!
                if not target and not lateGuard then
                    local bestPri = -1
                    for _, p in ipairs(cgState.placed) do
                        if not p.economy and getUnitTier(p.unit) >= 80 then
                            local tScore = getTraitScore(effectiveTraitOf(p), p.unit)
                            if tScore < 84 then
                                local airBonus = HYBRID_UNITS[p.unit] and 250 or 0
                                local pri = getUnitTier(p.unit) * 100 + airBonus - tScore
                                if pri > bestPri then
                                    bestPri = pri
                                    target = p
                                end
                            end
                        end
                    end
                end

                -- Stage 4a: Safely upgrade Paladin (84) -> Miracle* (90+, +71% DPS!) on S-Tier carries ONLY with >= 14 banked orbs
                -- (NEVER destroy Paladin with only 6 orbs — avoids bricking carries onto Slayer/Heavenly mid-run!)
                if not target and wave <= (matchMaxWaves - 8) and orbsAvail >= 14 then
                    local bestPri = -1
                    for _, p in ipairs(cgState.placed) do
                        if not p.economy and getUnitTier(p.unit) >= 92 then
                            local tScore = getTraitScore(effectiveTraitOf(p), p.unit)
                            if tScore < 90 then
                                local airBonus = HYBRID_UNITS[p.unit] and 150 or 0
                                local pri = getUnitTier(p.unit) * 100 + airBonus - tScore
                                if pri > bestPri then
                                    bestPri = pri
                                    target = p
                                end
                            end
                        end
                    end
                end

                -- Stage 4b: Safely upgrade Paladin -> Miracle* (+71% DPS!) on core Mythics (Todo/Nobara/Megumi/Itadori >= 83)
                -- ONLY with >= 16 banked orbs (so an unlucky roll ALWAYS has enough orbs to recover back to Paladin!)
                if not target and wave <= (matchMaxWaves - 8) and orbsAvail >= 16 then
                    local bestPri = -1
                    for _, p in ipairs(cgState.placed) do
                        if not p.economy and getUnitTier(p.unit) >= 83 then
                            local tScore = getTraitScore(effectiveTraitOf(p), p.unit)
                            if tScore < 90 then
                                local airBonus = HYBRID_UNITS[p.unit] and 150 or 0
                                local pri = getUnitTier(p.unit) * 100 + airBonus - tScore
                                if pri > bestPri then
                                    bestPri = pri
                                    target = p
                                end
                            end
                        end
                    end
                end

                -- Stage 5: Overflow spend ONLY (orbs > 18 OR W88+ with >= 8 reserve) -> Paladin+ on secondary Ground fillers (Jogo/Nanami)
                if not target and not lateGuard and (orbsAvail > 18 or (wave >= 88 and orbsAvail >= 8)) then
                    local bestPri = -1
                    for _, p in ipairs(cgState.placed) do
                        if not p.economy and getUnitTier(p.unit) >= 70 then
                            local tScore = getTraitScore(effectiveTraitOf(p), p.unit)
                            if tScore < 84 then
                                local pri = getUnitTier(p.unit) * 100 - tScore
                                if pri > bestPri then
                                    bestPri = pri
                                    target = p
                                end
                            end
                        end
                    end
                end

                if target and target.iuuid then
                    lastOrbSyncVersion = syncVersion
                    local res = cgInvoke({ action = "UseOrb", target = target.iuuid })
                    if res.ok then
                        totalOrbsSpent = totalOrbsSpent + 1
                        if target.economy and totalOrbsSpent > 6 then
                            farmOrbsSpent = farmOrbsSpent + 1
                        end
                        local newTrait = (type(res.data) == "table" and (res.data.trait or res.data.name)) or ""
                        if newTrait ~= "" then
                            target.trait = newTrait
                            localTraitLock[target.iuuid] = { trait = newTrait, setAt = os.clock() }
                        end
                        cgState.orbs = math.max(0, orbsAvail - 1)
                        local rolled = (type(res.data) == "table" and (res.data.name or res.data.trait)) or "?"
                        logLine(string.format("UseOrb #%d on %s -> %s", totalOrbsSpent, tostring(target.unit), tostring(rolled)))
                    end
                    return true
                end
            end
        end

        -- 6. Forfeit clogged / capped / trash HUD units when HUD is nearly full (>= 5/6)
        local hudCount = tonumber(cgState.hudCount) or 0
        local hudCap = tonumber(cgState.hudCap) or 6
        if hudCount >= hudCap - 1 and type(cgState.hud) == "table" and canAct("forfeit", 1.5) then
            local worstSlot, worstScore = nil, 1e9
            for _, h in ipairs(cgState.hud) do
                if not h.economy and not h.offer and type(h.slot) == "number" then
                    local capped = countPlacedByName(placedModels, h.unit) >= getUnitMaxCap(h.unit)
                    local isTrash = getUnitTier(h.unit) <= 30
                    if isTrash or capped then
                        -- Never forfeit an S-tier unit unless HUD is completely 6/6 full and it's capped
                        local tier = getUnitTier(h.unit)
                        if (isTrash or tier < 85 or hudCount >= hudCap) and tier < worstScore then
                            worstScore = tier
                            worstSlot = h.slot
                        end
                    end
                end
            end
            if worstSlot then
                local res = cgInvoke({ action = "Forfeit", slot = worstSlot })
                if res.ok then
                    logLine("Forfeited clogged HUD slot " .. tostring(worstSlot))
                    return true
                end
            end
        end

        return false
    end

    local function processCursedTabletShop(placedModels)
        if not (cgState and cgState.active and type(cgState.shop) == "table") then return false end
        local shop = cgState.shop
        local cp = tonumber(cgState.cp) or 0
        local wave = getWave()
        -- Count ONLY real Mythic+ units (>=70) for roster milestones so Takuma/Maki never stop recruiting early!
        local combatCount = 0
        for _, m in ipairs(placedModels) do
            if m.Name ~= "Speedwagon" and getUnitTier(m.Name) >= 70 then
                combatCount = combatCount + 1
            end
        end

        local rulesOwned = type(cgState.rules) == "table" and #cgState.rules or 0
        local augsOwned = type(cgState.augments) == "table" and #cgState.augments or 0

        -- Helper to pick best eligible Rule
        local function buyBestRule()
            local item = shop.Rule
            if not (item and item.enabled) then return false end
            if type(cgState.eligibleRules) ~= "table" or #cgState.eligibleRules == 0 then return false end
            local pick = nil
            for _, want in ipairs(RULE_PRIORITY) do
                if table.find(cgState.eligibleRules, want) then
                    pick = want
                    break
                end
            end
            pick = pick or cgState.eligibleRules[1]
            if pick and canAct("buyRule", 1.5) then
                local res = cgInvoke({ action = "Rule", pick = pick })
                if res.ok then
                    logLine("BOUGHT RULE: " .. pick .. " (SP left ~" .. tostring(cp - (item.price or 0)) .. ")")
                    return true
                end
            end
            return false
        end

        -- Helper to pick best offered Augment (2-step: AugmentOffer -> Augment)
        -- Dynamically promotes BestoFrendo -> 97 when hybridOwned == 0 (guarantees free Hybrid Todo + 4th Itadori!)
        local function buyBestAugment(curHybridOwned)
            local item = shop.Augment
            if not (item and item.enabled) then return false end
            if not canAct("buyAug", 1.8) then return false end
            local offerRes = cgInvoke({ action = "AugmentOffer" })
            local offer = offerRes.ok and type(offerRes.data) == "table" and offerRes.data.offer
            if type(offer) ~= "table" or #offer == 0 then return false end

            local bestId, bestSc = offer[1], -1
            for _, id in ipairs(offer) do
                local sc = AUGMENT_SCORES[id] or 40
                if id == "BestoFrendo" and (curHybridOwned or 0) == 0 then
                    sc = 97 -- Beats BlackFlashFever (94) & SoulCollector (93) whenever Recruit RNG gave 0 Anti-Air!
                end
                if sc > bestSc then
                    bestSc = sc
                    bestId = id
                end
            end
            local res = cgInvoke({ action = "Augment", pick = bestId })
            if res.ok then
                logLine("BOUGHT AUGMENT: " .. bestId .. " (from " .. table.concat(offer, "/") .. ")")
                return true
            end
            return false
        end

        -- Helper to buy Duplicator on best S/A-tier unit
        local function buyBestDuplicator(minPriority)
            local item = shop.Duplicator
            if not (item and item.enabled) then return false end
            local sources = type(cgState.duplicatorSources) == "table" and cgState.duplicatorSources or {}
            local bestUuid, bestUnit, bestPri = nil, nil, (minPriority or 75) - 1

            for _, p in ipairs(cgState.placed or {}) do
                if p.copy and not p.economy and sources[p.copy] == true then
                    local pri = DUPLICATOR_PRIORITY[p.unit] or 0
                    if pri > bestPri then
                        bestPri = pri
                        bestUuid = p.copy
                        bestUnit = p.unit
                    end
                end
            end
            for _, h in ipairs(cgState.hud or {}) do
                if h.id and not h.economy and not h.offer and sources[h.id] == true then
                    local pri = DUPLICATOR_PRIORITY[h.unit] or 0
                    if pri > bestPri then
                        bestPri = pri
                        bestUuid = h.id
                        bestUnit = h.unit
                    end
                end
            end

            if bestUuid and canAct("buyDup", 1.8) then
                local res = cgInvoke({ action = "Duplicator", source = bestUuid })
                if res.ok then
                    logLine("BOUGHT DUPLICATOR on " .. tostring(bestUnit))
                    return true
                end
            end
            return false
        end

        -- Helper to buy Recruit
        local function buyRecruit()
            local item = shop.Recruit
            if not (item and item.enabled) then return false end
            if (tonumber(cgState.hudCount) or 0) >= (tonumber(cgState.hudCap) or 6) then return false end
            if canAct("buyRecruit", 0.25) then
                local res = cgInvoke({ action = "Recruit" })
                if res.ok then
                    local u = (res.data and (res.data.unit or res.data.name)) or "JJK unit"
                    logLine("RECRUITED: " .. tostring(u) .. " (price " .. tostring(item.price or 0) .. " SP)")
                    return true
                end
            end
            return false
        end

        -- Count true Anti-Air / Hybrid units (Toji / Geto / Todo / Nobara / Megumi-Nue) both placed & in HUD
        local hybridOwned = 0
        for _, m in ipairs(placedModels) do
            if HYBRID_UNITS[m.Name] then
                hybridOwned = hybridOwned + 1
            end
        end
        for _, h in ipairs(cgState.hud or {}) do
            if not h.offer and HYBRID_UNITS[h.unit] then
                hybridOwned = hybridOwned + 1
            end
        end

        -- 0. Take any FREE shop item immediately (from DoYouFeelLucky)
        if shop.Rule and shop.Rule.free and shop.Rule.enabled then return buyBestRule() end
        if shop.Augment and shop.Augment.free and shop.Augment.enabled then return buyBestAugment(hybridOwned) end
        if shop.Duplicator and shop.Duplicator.free and shop.Duplicator.enabled then
            if buyBestDuplicator(60) then return true end
        end
        if shop.Recruit and shop.Recruit.free and shop.Recruit.enabled then return buyRecruit() end

        -- 1. PRIORITY #1: Rule #1 (TraitHunter, 110 SP -> W4!)
        if rulesOwned < 1 and shop.Rule and (shop.Rule.remaining == nil or shop.Rule.remaining > 0) then
            if shop.Rule.enabled then
                return buyBestRule()
            end
            return false
        end

        -- 2a. PRIORITY #2a: Duplicator #1 (130 SP -> W8!) on starter Itadori [Evo] -> 2x Itadori!
        local itadoriOwned = countPlacedByName(placedModels, "Itadori [Evo]")
        for _, h in ipairs(cgState.hud or {}) do
            if h.unit == "Itadori [Evo]" and not h.offer then
                itadoriOwned = itadoriOwned + 1
            end
        end
        local dupPrice = (shop.Duplicator and tonumber(shop.Duplicator.price)) or 9999
        if itadoriOwned < 2 and wave <= 18 and shop.Duplicator and (shop.Duplicator.remaining == nil or shop.Duplicator.remaining > 3) and dupPrice <= 140 then
            if shop.Duplicator.enabled and buyBestDuplicator(86) then
                return true
            end
            return false
        end

        -- 2b. PRIORITY #2b: Rule #2 (CursedWealth, 145 SP -> W11!)
        if rulesOwned < 2 and shop.Rule and (shop.Rule.remaining == nil or shop.Rule.remaining > 0) then
            if shop.Rule.enabled then
                return buyBestRule()
            end
            return false
        end

        -- 2c. PRIORITY #2c (Extreme 100W only): Duplicator #2 (170 SP -> W14!) -> 3x Itadori [Evo] (Spawn Killbox!)
        if matchMaxWaves >= 60 and itadoriOwned < 3 and wave <= 22 and shop.Duplicator and (shop.Duplicator.remaining == nil or shop.Duplicator.remaining > 2) and dupPrice <= 175 then
            if shop.Duplicator.enabled and buyBestDuplicator(86) then
                return true
            end
            return false
        end

        -- 3. PRIORITY #3: Rule #3 (BossSlayer, 180 SP -> +25% dmg to W20 TAJA & all bosses!)
        if rulesOwned < 3 and shop.Rule and (shop.Rule.remaining == nil or shop.Rule.remaining > 0) then
            if shop.Rule.enabled then
                return buyBestRule()
            end
            return false
        end

        -- 4. PRIORITY #4: Augment #1 (255 SP -> YouAreMe / CursedJackpot / BestoFrendo right around W20!)
        if augsOwned < 1 and shop.Augment and (shop.Augment.remaining == nil or shop.Augment.remaining > 0) then
            if shop.Augment.enabled then
                return buyBestAugment(hybridOwned)
            end
            return false
        end

        -- 5. PRIORITY #5: Grab remaining 2 Duplicators IMMEDIATELY ONLY for Geto [Evo] (100 -> 3x UNSTUNNABLE Rainbow Dragon + 3x Uzumaki!)
        if shop.Duplicator and shop.Duplicator.enabled and (shop.Duplicator.remaining == nil or shop.Duplicator.remaining > 0) then
            if buyBestDuplicator(99) then
                return true
            end
        end

        -- 6. PRIORITY #6: Cheap early recruits (first ~7 pulls up to 180 SP) to start draining Rare/Epic/Leg pool without delaying Augment #2!
        local totalRoster = combatCount + (tonumber(cgState.hudCount) or 0)
        local recruitPrice = (shop.Recruit and tonumber(shop.Recruit.price)) or 9999
        if totalRoster < 6 and wave < 32 and recruitPrice <= 180 then
            if shop.Recruit and shop.Recruit.enabled then
                return buyRecruit()
            end
            return false
        end

        -- 7. PRIORITY #7: ALWAYS grab Augment #2 (330 SP) right away (W32-W36!) — never block Augment #2 behind Rare/Leg pool RNG!
        if augsOwned < 2 and shop.Augment and (shop.Augment.remaining == nil or shop.Augment.remaining > 0) then
            if shop.Augment.enabled then
                return buyBestAugment(hybridOwned)
            end
            return false
        end

        -- 8. PRIORITY #8: Remaining Duplicators -> STRICTLY Geto (100) until W66; from W66+ allow Todo (96) / Megumi-Nue (93) / Nobara (91) — NEVER waste on Toji (89) before W85!
        if shop.Duplicator and shop.Duplicator.enabled and (shop.Duplicator.remaining == nil or shop.Duplicator.remaining > 0) then
            local remDup = tonumber(shop.Duplicator.remaining) or 1
            local minDupPri = 99
            if wave >= 85 then
                minDupPri = 88
            elseif wave >= 76 then
                minDupPri = 91 -- Todo (96) / Megumi-Nue (93) / Nobara (91)
            elseif wave >= 66 and remDup > 1 then
                minDupPri = 93 -- Todo (96) / Megumi-Nue (93) while saving final Dup for Geto [Evo]!
            end
            if buyBestDuplicator(minDupPri) then
                return true
            end
        end

        -- Helper to buy 65 SP TraitOrb on key carries stuck below Paladin (<84) on W84-W100 (prevents W100 Geto/Gojo/Todo stuck on Slayer!)
        local function buyLateTraitOrb(minUnitTier)
            if syncVersion == lastOrbSyncVersion or (tonumber(cgState.orbs) or 0) > 0 then return false end
            if not (shop.TraitOrb and shop.TraitOrb.enabled) then return false end
            local bestTarget, bestPri = nil, -1
            for _, p in ipairs(cgState.placed or {}) do
                if not p.economy and (getUnitTier(p.unit) >= minUnitTier or p.unit == "Todo [Evo]" or p.unit == "Geto [Evo]" or p.unit == "Gojo [Reborn]") then
                    local lock = p.iuuid and localTraitLock[p.iuuid]
                    local curT = (lock and (os.clock() - lock.setAt) < 3.0) and lock.trait or p.trait
                    local tScore = getTraitScore(curT, p.unit)
                    if tScore < 84 then
                        local bonus = (p.unit == "Gojo [Reborn]" or p.unit == "Geto [Evo]") and 500 or (HYBRID_UNITS[p.unit] and 200 or 0)
                        local pri = getUnitTier(p.unit) * 100 + bonus - tScore
                        if pri > bestPri then
                            bestPri = pri
                            bestTarget = p
                        end
                    end
                end
            end
            if bestTarget and canAct("buyOrb", 0.9) then
                lastOrbSyncVersion = syncVersion
                local res = cgInvoke({ action = "TraitOrb", target = bestTarget.iuuid })
                if res.ok then
                    totalOrbsSpent = totalOrbsSpent + 1
                    local newTrait = (type(res.data) == "table" and (res.data.trait or res.data.name)) or ""
                    if newTrait ~= "" then
                        bestTarget.trait = newTrait
                        localTraitLock[bestTarget.iuuid] = { trait = newTrait, setAt = os.clock() }
                    end
                    local rolled = (type(res.data) == "table" and (res.data.name or res.data.trait)) or "?"
                    logLine("Bought TraitOrb on " .. tostring(bestTarget.unit) .. " -> " .. tostring(rolled))
                    return true
                end
            end
            return false
        end

        -- 9a. On W98-W100, prioritize rolling Slayer/Demon -> Paladin/Miracle on Gojo/Geto/Todo BEFORE recruiting brand-new Lv.0 units!
        if wave >= 98 and buyLateTraitOrb(86) then
            return true
        end

        -- 9b. Keep recruiting all the way through W98 so we ALWAYS pull Gojo [Reborn], Geto, Todo, Megumi & Nobara for W100!
        if shop.Recruit and shop.Recruit.enabled and wave < 99 then
            if buyRecruit() then return true end
        end

        -- 10. PRIORITY #10: Late-game SP sink (W84-W100) -> buy TraitOrb (65 SP) when Recruit isn't affordable
        if wave >= 84 and buyLateTraitOrb(92) then
            return true
        end

        -- Fallback: recruit if affordable
        if shop.Recruit and shop.Recruit.enabled then
            return buyRecruit()
        end

        return false
    end

    -- ============================================================================
    -- 9. UNIT PLACEMENT, ECO, UPGRADE, ABILITY & TARGETING ENGINE
    -- ============================================================================
    -- Live Boss detector via PlayerGui.Main.BossesHPBars & BossesMini (handles Chaos Mode skipping W40->W46 while Boss still walks!)
    local function isBossAlive(wave)
        if BOSS_WAVES[wave] == true then return true end
        local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local main = pg and pg:FindFirstChild("Main")
        if not main then return false end
        local bars = main:FindFirstChild("BossesHPBars")
        if bars then
            for _, ch in ipairs(bars:GetChildren()) do
                if ch:IsA("GuiObject") and ch.Name ~= "BossesMini" and ch:FindFirstChild("Holder") then
                    return true
                end
            end
            local subMini = bars:FindFirstChild("BossesMini")
            if subMini then
                for _, ch in ipairs(subMini:GetChildren()) do
                    if ch:IsA("GuiObject") and ch:FindFirstChild("Holder") then
                        return true
                    end
                end
            end
        end
        local topMini = main:FindFirstChild("BossesMini")
        if topMini then
            for _, ch in ipairs(topMini:GetChildren()) do
                if ch:IsA("GuiObject") and ch:FindFirstChild("Holder") then
                    return true
                end
            end
        end
        return false
    end

    local function manageAbilitiesAndTargeting(placedModels, wave)
        if not unitEvent then return end
        local bossActive = isBossAlive(wave)
        local realMythicCount = 0
        for _, m in ipairs(placedModels) do
            if m.Name ~= "Speedwagon" and getUnitTier(m.Name) >= 70 then
                realMythicCount = realMythicCount + 1
            end
        end

        local itadoriBossLocked = 0
        local megumiSeen = 0
        for _, m in ipairs(placedModels) do
            if m.Name ~= "Speedwagon" then
                local cfg = m:FindFirstChild("configuration")
                local spec = cfg and cfg:FindFirstChild("SpecialAbility")
                -- Sync RegisterAutoUse (toggle): ON for safe active abilities (Gojo, Sukuna, Megumi-Toad),
                -- EXPLICITLY OFF for MANUAL_SPECIAL_UNITS (Toji Heavenly Sword!, Jogo +30% speed!, Geto Uzumaki!, Todo, Yuta)!
                if spec and type(spec.Value) == "string" and spec.Value ~= "" then
                    local okTag, hasAuto = pcall(CollectionService.HasTag, CollectionService, m, "AutoUse")
                    local wantAuto = (not MANUAL_SPECIAL_UNITS[m.Name])
                    if okTag and (hasAuto ~= wantAuto) and canAct("autouse_" .. tostring(m:GetAttribute("IUUID") or m.Name), 2.5) then
                        pcall(function() unitEvent:FireServer("RegisterAutoUse", { unit = m }) end)
                    end
                end

                -- Manual Toji [Evo] Cursed Inventory (verified from Cursed_Inventory.lua:298 & TojiAttackPicker.lua:446):
                --   * Boss waves (W20/40/60/80/98-100): Choice 1 = Heavenly Sword (3.5x Ground Boss, 1.75x Flying Boss +20% Range!)
                --     (AutoUse erroneously picked 1.0x Cursed Pistols on Flying Kurourushi — -43% DPS & -20% Range loss!)
                --   * Normal non-boss waves: Choice 3 = Cursed Tool (45-deg Cone AoE + +20% <50% HP + 25% Slow!)
                if m.Name == "Toji [Evo]" then
                    local wantWeapon = (bossActive or wave >= matchMaxWaves - 2) and 1 or 3
                    local curWeapon = tonumber(m:GetAttribute("TojiWeaponIndex")) or 1
                    if curWeapon ~= wantWeapon and canAct("toji_wpn_" .. tostring(m:GetAttribute("IUUID") or m.Name), 6.0) then
                        pcall(function()
                            unitEvent:FireServer("SpecialAbility", {
                                unit = m,
                                Choice = wantWeapon,
                            })
                        end)
                        logLine("Switched Toji [Evo] -> " .. (wantWeapon == 1 and "Heavenly Sword (3.5x/1.75x Boss +20% Range)" or "Cursed Tool (Cone + Slow)"))
                    end
                end

                -- Auto-switch Megumi [Evo] -> Ten Shadows:
                --   * Megumi #1 (and odd copies): Form 3 = Nue (Hybrid 100% vs Flying + 1.5s Stun + 4s Unstoppable Toad!)
                --   * Megumi #2 on W99-W100: Form 2 = Max Elephant (permanent 30% Boss Slow stacking with TodoAirSlow & GetoLeech!)
                if (m.Name == "Megumi [Evo]" or m.Name == "Megumi") and Packets and Packets.PassiveAction then
                    megumiSeen = megumiSeen + 1
                    local wantShadow = (wave >= matchMaxWaves - 1 and megumiSeen == 2) and 2 or 3
                    local curShadow = m:GetAttribute("MegumiShadow")
                    if curShadow ~= wantShadow and canAct("megumi_sh_" .. tostring(m:GetAttribute("IUUID") or m.Name), 9.0) then
                        pcall(function() Packets.PassiveAction:Fire(m, "Ten Shadows", "Pick", wantShadow) end)
                        logLine("Switched " .. m.Name .. " -> " .. (wantShadow == 2 and "Max Elephant (30% Boss Slow!)" or "Nue (Hybrid Anti-Air + Stun!)"))
                    end
                end

                -- Auto-cast Yuta [Evo] Cursed Mimicry (Lv.7+):
                --   Verified in YutaKit.lua:535-619: server ONLY accepts one of the 5 NEAREST valid non-Yuta non-Farm allies in range!
                if m.Name == "Yuta [Evo]" then
                    local yLvl = getCurrentAndMaxUpgrade(m)
                    local yKey = "yuta_mimic_" .. tostring(m:GetAttribute("IUUID") or m)
                    if yLvl >= 7 and canAct(yKey, 20.0) then
                        local yp = m:GetPivot().Position
                        local yRng = ((UNIT_DATA["Yuta [Evo]"] and UNIT_DATA["Yuta [Evo]"].maxRange) or 34) * RANGE_TO_STUDS + 0.5
                        local mimicPri = {
                            ["Gojo [Reborn]"] = 100, -- 65-deg Cone + Wind (+15% Range) + Bleed/Burn/Slow/Stun
                            ["Todo [Evo]"]    = 94,  -- 15-stud Circle + Light (+15% DMG!)
                            ["Itadori [Evo]"] = 88,  -- 15-stud Circle + Fierce (+25% CritDMG)
                            ["Toji [Evo]"]    = 86,  -- Circle/Cone + Fierce (+25% CritDMG)
                            ["Geto [Evo]"]    = 84,  -- Circle + Ice (Freeze!)
                            ["Sukuna"]        = 80,  -- Line + Fire (Burning)
                            ["Mahito [Evo]"]  = 76,  -- 50-deg Cone + Dark Flames
                            ["Nobara [Evo]"]  = 72,  -- Line + Water (Slow)
                            ["Megumi [Evo]"]  = 70,  -- Cone/Line + Dark Flames
                        }
                        local candidates = {}
                        for _, ally in ipairs(placedModels) do
                            if ally ~= m and ally.Name ~= "Speedwagon" and ally.Name ~= m.Name then
                                local ap = ally:GetPivot().Position
                                local d = Vector2.new(ap.X - yp.X, ap.Z - yp.Z).Magnitude
                                if d <= yRng then
                                    table.insert(candidates, { ally = ally, dist = d, pri = mimicPri[ally.Name] or 10 })
                                end
                            end
                        end
                        table.sort(candidates, function(a, b) return a.dist < b.dist end)
                        local bestAlly, bestMSc = nil, -1
                        for ci = 1, math.min(5, #candidates) do
                            local c = candidates[ci]
                            if c.pri > bestMSc then
                                bestMSc = c.pri
                                bestAlly = c.ally
                            end
                        end
                        if bestAlly then
                            pcall(function()
                                unitEvent:FireServer("SpecialAbility", {
                                    unit = m,
                                    Targets = { [1] = bestAlly, CopyTarget = bestAlly },
                                })
                            end)
                        end
                    end
                end

                -- Smart Live-Boss Split Targeting (uses live BossesHPBars so Chaos Wave Skip NEVER drops boss lock!):
                --   * Rare/Leg helpers (Takuma/Maki) ALWAYS stay "First" to break Shielders & catch leaks!
                --   * Toji [Evo] from W18+: ALWAYS "Boss" (+250% Boss sword, auto falls back to First!)
                --   * Final Boss Wave (W100 Extreme / W35 Hard Kurourushi): ALL carries >= 75 + all Hybrids/Air lock "Boss"!
                --   * W20-W30 (early TAJA): ALL Itadori [Evo] lock "Boss" -> 2-second kill!
                --   * W40-W99 Bosses: Toji + Yuta + Geto + first 2 Itadori lock "Boss", while AoE wave-clearers
                --     (Gojo, Sukuna, Todo, Nobara, Mahito, Jogo, Megumi, Itadori #3) STAY "First" so W60/W70 packs NEVER leak!
                local wantPrio = "First"
                if getUnitTier(m.Name) < 70 then
                    wantPrio = "First"
                elseif m.Name == "Toji [Evo]" and wave >= 18 then
                    wantPrio = "Boss"
                elseif wave >= matchMaxWaves and (getUnitTier(m.Name) >= 75 or HYBRID_UNITS[m.Name]) then
                    wantPrio = "Boss"
                elseif bossActive then
                    if m.Name == "Itadori [Evo]" then
                        if wave <= 30 or itadoriBossLocked < 2 then
                            wantPrio = "Boss"
                            itadoriBossLocked = itadoriBossLocked + 1
                        end
                    elseif BOSS_FOCUS_UNITS[m.Name] or (realMythicCount <= 3 and getUnitTier(m.Name) >= 70) then
                        wantPrio = "Boss"
                    end
                end
                local curPrio = cfg and cfg:FindFirstChild("priority")
                if curPrio and curPrio.Value ~= wantPrio and canAct("prio_" .. tostring(m:GetAttribute("IUUID") or m.Name), 1.5) then
                    pcall(function() unitEvent:FireServer("Priority", { unit = m, priority = wantPrio }) end)
                end
            end
        end

        -- FINAL BOSS LIVE KUROURUSHI FLYING MICRO (W100 Extreme / W35 Hard):
        --   1) Smart Geto [Evo] Maximum: Uzumaki (550% instant nuke + 1 final Rainbow Dragon orbit!) right before Kurourushi Flying exits Geto's range!
        --   2) Smart Todo [Evo] Boogie Woogie: teleports passed front Miracle Hybrid carries (Geto/Todo/Megumi/Toji) RIGHT AHEAD of Kurourushi Flying
        --      with +50% Crit Chance & +100% Crit Damage for 15 seconds!
        if wave >= matchMaxWaves and #sampledPath > 0 then
            local npcFolder = workspace:FindFirstChild("NPC")
            local bossFolder, bossMaxHp, bossHp = nil, 0, 0
            if npcFolder then
                for _, ch in ipairs(npcFolder:GetChildren()) do
                    local aliveVal = ch:FindFirstChild("Alive")
                    local hpVal = ch:FindFirstChild("Health")
                    if aliveVal and aliveVal.Value == true and hpVal and (tonumber(hpVal.Value) or 0) > 0 then
                        local mh = tonumber(hpVal:GetAttribute("MaxHealth")) or tonumber(hpVal.Value) or 0
                        if mh > bossMaxHp then
                            bossMaxHp = mh
                            bossHp = tonumber(hpVal.Value) or 0
                            bossFolder = ch
                        end
                    end
                end
            end

            if bossFolder and bossMaxHp >= 500000 then
                local hpFrac = bossHp / math.max(1, bossMaxHp)
                local bossPos = nil

                -- Primary exact server-math position (works even with 3D render OFF!)
                local routeJson = bossFolder:GetAttribute("PathRoute")
                local moveJson = bossFolder:GetAttribute("PathMovement")
                if type(routeJson) == "string" and type(moveJson) == "string" and EnemyPathMovement and GameScheduler then
                    local route = routeCache[routeJson]
                    if not route then
                        local okDec, pts = pcall(HttpService.JSONDecode, HttpService, routeJson)
                        if okDec and type(pts) == "table" and #pts > 1 then
                            local okRt, rt = pcall(EnemyPathMovement.fromPoints, pts)
                            if okRt and rt then
                                route = rt
                                routeCache[routeJson] = rt
                            end
                        end
                    end
                    local okMv, mv = pcall(HttpService.JSONDecode, HttpService, moveJson)
                    if route and okMv and type(mv) == "table" and type(mv.Distance) == "number" then
                        local okTm, nowT = pcall(GameScheduler.getTime)
                        local elapsed = (okTm and type(nowT) == "number") and math.max(0, nowT - (tonumber(mv.StartedAt) or nowT)) or 0
                        local spd = math.max(0, tonumber(mv.Speed) or 0)
                        local dir = tonumber(mv.Direction) or 1
                        local okSm, pos = pcall(EnemyPathMovement.sample, route, mv.Distance + elapsed * spd * dir, dir)
                        if okSm and typeof(pos) == "Vector3" then
                            bossPos = pos
                        end
                    end
                end

                -- Fallback: live client model HRP or TargetPoint
                if not bossPos then
                    local clientModels = workspace:FindFirstChild("NPC_Client_Models")
                    local bm = clientModels and clientModels:FindFirstChild(bossFolder.Name)
                    local hrp = bm and bm:FindFirstChild("HumanoidRootPart")
                    if hrp and hrp:IsA("BasePart") then
                        bossPos = hrp.Position
                    else
                        local tp = bossFolder:FindFirstChild("TargetPoint")
                        if tp and typeof(tp.Value) == "Vector3" then
                            bossPos = tp.Value
                        end
                    end
                end

                if bossPos and hpFrac <= 0.72 then
                    -- Compute Kurourushi Flying's exact path progress t (0..1)
                    local bossT, bestD2 = 0.5, math.huge
                    for _, pt in ipairs(sampledPath) do
                        local dx = pt.pos.X - bossPos.X
                        local dz = pt.pos.Z - bossPos.Z
                        local d2 = dx * dx + dz * dz
                        if d2 < bestD2 then
                            bestD2 = d2
                            bossT = pt.t
                        end
                    end

                    local syncPlaced = getSyncPlacedMap()

                    -- (A) Smart Geto [Evo] Maximum: Uzumaki (Lv.7+, 370%-550% Hybrid nuke + 1 final Rainbow Dragon orbit!) right before Kurourushi Flying leaves range!
                    for _, m in ipairs(placedModels) do
                        if m.Name == "Geto [Evo]" then
                            local gLvl = getCurrentAndMaxUpgrade(m)
                            local spirits = tonumber(m:GetAttribute("GetoSpirits")) or 0
                            if gLvl >= 7 and spirits >= 60 then
                                local mp = m:GetPivot().Position
                                local d = Vector2.new(bossPos.X - mp.X, bossPos.Z - mp.Z).Magnitude
                                local key = tostring(m:GetAttribute("IUUID") or m)
                                if d <= 21.0 then
                                    local prevMin = getoMinBossDist[key]
                                    if (not prevMin) or d < prevMin then
                                        getoMinBossDist[key] = d
                                        prevMin = d
                                    end
                                    local exitingRange = (d >= prevMin + 3.0 and d >= 13.5)
                                    local endStretch = (bossT >= 0.78)
                                    if (exitingRange or endStretch) and canAct("uzumaki_" .. key, 10.0) then
                                        pcall(function() unitEvent:FireServer("SpecialAbility", { unit = m }) end)
                                        logLine(string.format("W100 UZUMAKI NUKE! Geto (%d spirits, boss dist %.1f, t=%.2f)", spirits, d, bossT))
                                    end
                                end
                            end
                        end
                    end

                    -- (B) Smart Todo [Evo] Boogie Woogie (Lv.7+): chase Kurourushi Flying with front Miracle Hybrid/Boss carries + +50% Crit / +100% CritDMG (15s)!
                    if bossT >= 0.36 and bossT <= 0.90 and #cachedGroundSpotsMid > 0 and canAct("boogie_w100", 2.8) then
                        local readyTodo = nil
                        for _, m in ipairs(placedModels) do
                            if m.Name == "Todo [Evo]" and m:GetAttribute("AbilityUsedUp") ~= true then
                                local tLvl = getCurrentAndMaxUpgrade(m)
                                if tLvl >= 7 then
                                    readyTodo = m
                                    break
                                end
                            end
                        end

                        if readyTodo then
                            local serverNow = workspace:GetServerTimeNow()
                            local moveCarry, moveScore = nil, -1
                            for _, m in ipairs(placedModels) do
                                local isMovableCarry = (m.Name == "Gojo [Reborn]" or m.Name == "Geto [Evo]" or m.Name == "Toji [Evo]" or m.Name == "Todo [Evo]" or m.Name == "Megumi [Evo]")
                                if isMovableCarry then
                                    local bwUntil = tonumber(m:GetAttribute("BoogieWoogieUntil")) or 0
                                    if bwUntil <= serverNow then
                                        local mp = m:GetPivot().Position
                                        local dBoss = Vector2.new(bossPos.X - mp.X, bossPos.Z - mp.Z).Magnitude
                                        local udata = UNIT_DATA[m.Name]
                                        local rngStuds = ((udata and udata.maxRange) or 31) * RANGE_TO_STUDS
                                        local lvl, maxLvl = getCurrentAndMaxUpgrade(m)
                                        -- Prioritize carries Kurourushi ALREADY flew past (out of range!) OR late-stretch (+50% Crit nuke!)
                                        local passedBy = (dBoss > rngStuds * 0.95)
                                        if lvl >= maxLvl - 1 and (passedBy or bossT >= 0.68) then
                                            local iuuid = m:GetAttribute("IUUID")
                                            local pInfo = iuuid and syncPlaced[iuuid]
                                            local tMult = getTraitDpsMultiplier(pInfo and pInfo.trait)
                                            local airWeight = (m.Name == "Gojo [Reborn]") and 135
                                                or ((m.Name == "Geto [Evo]") and 118
                                                or ((m.Name == "Toji [Evo]") and 112
                                                or ((m.Name == "Todo [Evo]") and 100 or 75)))
                                            local sc = airWeight * tMult + (passedBy and 500 or 0)
                                            if sc > moveScore then
                                                moveScore = sc
                                                moveCarry = m
                                            end
                                        end
                                    end
                                end
                            end

                            if moveCarry then
                                local targetT = math.clamp(bossT + 0.14, 0.24, 0.88)
                                local targetPt = sampledPath[math.clamp(math.floor(targetT * (#sampledPath - 1)) + 1, 1, #sampledPath)].pos
                                local radius = (UNIT_DATA[moveCarry.Name] and UNIT_DATA[moveCarry.Name].radius) or 1.25
                                local height = (PlacementCheck and PlacementCheck.DEFAULT_HEIGHT) or 2.8112
                                local bestSpot, bestSpotSc = nil, -1e9
                                for _, item in ipairs(cachedGroundSpotsMid) do
                                    local p = item.pos
                                    local dTarget = Vector2.new(p.X - targetPt.X, p.Z - targetPt.Z).Magnitude
                                    if dTarget <= 16.0 and item.dist <= 9.0 then
                                        local okChk = true
                                        if PlacementCheck and type(PlacementCheck.check) == "function" then
                                            local okV, valid = pcall(PlacementCheck.check, p + Vector3.new(0, 1, 0), radius, height, "Ground")
                                            okChk = (okV and valid == true)
                                        end
                                        if okChk then
                                            local splashPenalty = 0
                                            for _, other in ipairs(placedModels) do
                                                if other ~= moveCarry and other.Name ~= "Speedwagon" then
                                                    local op = other:GetPivot().Position
                                                    if Vector2.new(op.X - p.X, op.Z - p.Z).Magnitude < 3.8 then
                                                        splashPenalty = 60
                                                        break
                                                    end
                                                end
                                            end
                                            local sc = (20 - dTarget) * 5 + (10 - item.dist) * 2 - splashPenalty
                                            if sc > bestSpotSc then
                                                bestSpotSc = sc
                                                bestSpot = p
                                            end
                                        end
                                    end
                                end

                                if bestSpot then
                                    pcall(function()
                                        unitEvent:FireServer("SpecialAbility", {
                                            unit = readyTodo,
                                            Targets = {
                                                Move = moveCarry,
                                                Position = CFrame.new(bestSpot + Vector3.new(0, 1, 0)),
                                                Rot = 0,
                                            },
                                        })
                                    end)
                                    logLine(string.format("W100 BOOGIE WOOGIE! Moved %s ahead of Kurourushi (t=%.2f -> +50%% Crit/+100%% CDMG!)", moveCarry.Name, bossT))
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    local function processYenActions(placedModels)
        local yen = getYen()
        local wave = getWave()
        local slotbar = getSlotbar()
        local syncPlaced = getSyncPlacedMap()

        -- Find placed Speedwagon & combat count
        local farmModel = nil
        local combatModels = {}
        for _, m in ipairs(placedModels) do
            if m.Name == "Speedwagon" then
                farmModel = m
            else
                table.insert(combatModels, m)
            end
        end

        -- End-of-run farm sell (W97+ Extreme / W33+ Hard): liquidate Speedwagon to finish final Gojo/Toji/Geto/Anti-Air upgrades
        if farmModel and wave >= sellFarmWave and not farmSoldThisRun then
            local anyUnmaxedCarry = false
            for _, m in ipairs(combatModels) do
                local lvl, maxLvl = getCurrentAndMaxUpgrade(m)
                if lvl < maxLvl and (getUnitTier(m.Name) >= 80 or HYBRID_UNITS[m.Name]) then
                    anyUnmaxedCarry = true
                    break
                end
            end
            if anyUnmaxedCarry and canAct("sellFarm", 3.0) then
                farmSoldThisRun = true
                logLine("Wave " .. wave .. ": selling Speedwagon for final boss upgrades")
                pcall(function() unitEvent:FireServer("Sell", { unit = farmModel }) end)
                return true
            end
        end

        -- W96-W100 Emergency Carry-Max Liquidation:
        -- NEVER enter W100 Kurourushi with Gojo [Reborn] stuck at L1-L6 (L7 Unlimited Void = 22W/0L 100% WR!) or unmaxed Hybrid carries!
        -- Liquidate low-tier Ground-only fillers (Nanami -> Jogo -> Mahito) when short on Yen for Gojo/Toji/Geto/Todo/Nobara/Megumi!
        if wave >= 96 and unitEvent and (farmSoldThisRun or farmModel == nil or wave >= 98) and #combatModels >= 10 then
            local needUnit, needPrice = nil, nil
            for _, m in ipairs(combatModels) do
                local lvl, maxLvl = getCurrentAndMaxUpgrade(m)
                if lvl < maxLvl and (m.Name == "Gojo [Reborn]" or HYBRID_UNITS[m.Name]) then
                    local p = getUpgradePrice(m)
                    if p and p > yen then
                        if (not needUnit) or m.Name == "Gojo [Reborn]" or (needUnit.Name ~= "Gojo [Reborn]" and getUnitTier(m.Name) > getUnitTier(needUnit.Name)) then
                            needUnit = m
                            needPrice = p
                        end
                    end
                end
            end
            if needUnit and needPrice and canAct("liquidate_filler", 1.5) then
                local worstFiller, worstScore = nil, 1e9
                for _, m in ipairs(combatModels) do
                    local isGroundFiller = (m.Name == "Nanami [Evo]" or m.Name == "Jogo [Evo]" or m.Name == "Mahito [Evo]")
                    if needUnit.Name == "Gojo [Reborn]" and not isGroundFiller and m.Name == "Itadori [Evo]" then
                        isGroundFiller = true -- Gojo Unlimited Void (100% WR!) beats a 4th Ground Itadori on W100!
                    end
                    if isGroundFiller then
                        local lvl = getCurrentAndMaxUpgrade(m)
                        if lvl >= 3 then
                            local iuuid = m:GetAttribute("IUUID")
                            local pInfo = iuuid and syncPlaced[iuuid]
                            local sc = getUnitTier(m.Name) * 100 + getTraitScore(pInfo and pInfo.trait, m.Name)
                            if sc < worstScore then
                                worstScore = sc
                                worstFiller = m
                            end
                        end
                    end
                end
                if worstFiller then
                    logLine(string.format("W%d Liquidation: selling %s to fund %s (%d/%d Yen)", wave, worstFiller.Name, needUnit.Name, math.floor(yen), needPrice))
                    pcall(function() unitEvent:FireServer("Sell", { unit = worstFiller }) end)
                    return true
                end
            end
        end

        -- W96-W99 Cursed Inheritance Proactive Feed:
        -- When holding CursedInheritance (up to 3 uses), sacrifice maxed weak Ground-only fillers (Nanami/Jogo/Mahito = 50% vs Flying!)
        -- to hand +35% DMG, +15% Range & +10% Crit directly onto our #1 W100 Anti-Air / Gojo carry!
        if wave >= 96 and wave < matchMaxWaves and unitEvent and hasAugment("CursedInheritance")
            and cgState and (tonumber(cgState.inheritUses) or 0) < 3 and (not cgState.inheritPending)
            and #combatModels >= 11 and canAct("inherit_feed", 2.5) then
            local bestFeed, bestFeedSc = nil, 1e9
            for _, m in ipairs(combatModels) do
                if m.Name == "Nanami [Evo]" or m.Name == "Jogo [Evo]" or m.Name == "Mahito [Evo]" then
                    local lvl, maxLvl = getCurrentAndMaxUpgrade(m)
                    if lvl >= math.max(6, maxLvl - 1) then
                        local iuuid = m:GetAttribute("IUUID")
                        local pInfo = iuuid and syncPlaced[iuuid]
                        local sc = getUnitTier(m.Name) * 100 + getTraitScore(pInfo and pInfo.trait, m.Name)
                        if sc < bestFeedSc then
                            bestFeedSc = sc
                            bestFeed = m
                        end
                    end
                end
            end
            if bestFeed then
                logLine(string.format("W%d CursedInheritance (%d/3): feeding %s -> top Anti-Air carry!", wave, (tonumber(cgState.inheritUses) or 0) + 1, bestFeed.Name))
                pcall(function() unitEvent:FireServer("Sell", { unit = bestFeed }) end)
                return true
            end
        end

        -- Collect all placeable slots from Slotbar (Slot1..Slot9)
        local farmSlot = nil
        local combatSlots = {}
        for i = 1, 9 do
            local key = "Slot" .. i
            local entry = slotbar[key]
            if type(entry) == "table" and type(entry.UnitName) == "string" and entry.UnitName ~= "" then
                local uName = entry.UnitName
                if uName == "Speedwagon" then
                    if not farmModel then
                        farmSlot = {
                            slot = key,
                            unit = uName,
                            uuid = entry.UUID,
                            price = getPlacementPrice(key, uName),
                        }
                    end
                else
                    local placedN = countPlacedByName(placedModels, uName)
                    local maxCap = getUnitMaxCap(uName)
                    if placedN < maxCap and getUnitTier(uName) >= 40 then
                        table.insert(combatSlots, {
                            slot = key,
                            unit = uName,
                            uuid = entry.UUID,
                            tier = getUnitTier(uName),
                            price = getPlacementPrice(key, uName),
                        })
                    end
                end
            end
        end
        table.sort(combatSlots, function(a, b) return a.tier > b.tier end)

        -- PHASE A: Wave 1 opening — place 1st combat unit FIRST (prevents AutoChaos leak), THEN Speedwagon immediately!
        if #combatModels == 0 and #combatSlots > 0 then
            local s = combatSlots[1]
            if yen >= s.price and canAct("place_first", 0.9) then
                local spot = findBestSpot(s.unit, placedModels)
                if spot then return placeUnitFromSlot(s.slot, s.unit, s.uuid, spot) end
            end
            return false -- Save for 1st defender!
        end

        if not farmModel and farmSlot and wave < sellFarmWave then
            if yen >= farmSlot.price and canAct("place_farm", 0.9) then
                local spot = findBestSpot("Speedwagon", placedModels)
                if spot then return placeUnitFromSlot(farmSlot.slot, "Speedwagon", farmSlot.uuid, spot) end
            end
            return false -- Save 750 Yen for Speedwagon on Wave 1!
        end

        -- Pre-scan placed S-Tier / Anti-Air upgrade status so we NEVER starve Gojo(L4)/Toji(L6)/Geto(L6) by upgrading junk Ground fillers!
        local hasUnmaxedSTier = false
        local hasUnmaxedAntiAir = false
        for _, m in ipairs(combatModels) do
            local lvl, maxLvl = getCurrentAndMaxUpgrade(m)
            if lvl < maxLvl then
                if getUnitTier(m.Name) >= 92 then
                    hasUnmaxedSTier = true
                end
                if HYBRID_UNITS[m.Name] then
                    hasUnmaxedAntiAir = true
                end
            end
        end

        -- PHASE B: Place high-priority S/A combat units sitting in HUD (save Yen if an S-tier carry like Gojo/Geto is waiting!)
        local baseHp = getBaseHP()
        local greedyEcoSafe = (wave <= 20) and (baseHp >= 92) or (baseHp >= CONFIG.GreedyHpThreshold)
        if #combatSlots > 0 then
            local topSlot = combatSlots[1]
            local farmLvl, farmMax = 7, 7
            if farmModel then farmLvl, farmMax = getCurrentAndMaxUpgrade(farmModel) end

            -- When BaseHP is clean, rush Speedwagon to Lv.5 before spending on non-core extras (NEVER block Itadori #2/#3 or S-Tiers >=88!)
            local urgentFarmEco = (farmModel ~= nil and farmLvl < 5 and wave <= 16 and greedyEcoSafe and #combatModels >= 1 and topSlot.tier < 88)
            -- Late game (W75+): do NOT burn Yen placing low-tier Ground fillers (Nanami/Jogo/Megumi/Mahito) while Gojo/Toji/Geto still need upgrades!
            local deferFiller = (wave >= 75 and hasUnmaxedSTier and topSlot.tier < 84 and not HYBRID_UNITS[topSlot.unit])
            if not urgentFarmEco and not deferFiller then
                if yen >= topSlot.price and canAct("place_" .. topSlot.slot, 0.35) then
                    local spot = findBestSpot(topSlot.unit, placedModels)
                    if spot then return placeUnitFromSlot(topSlot.slot, topSlot.unit, topSlot.uuid, spot) end
                elseif topSlot.tier >= 88 and yen < topSlot.price and (farmLvl >= 3 or wave >= 15) then
                    -- Hold Yen to place Gojo [Reborn] (4000) / Geto [Evo] (5000) / Yuta / Toji / Sukuna!
                    return false
                end
            end
        end

        -- PHASE C: Staggered Safe Speedwagon Farm Rush (NEVER leaves Itadori #1 at L1-L3 during W5-W16 Chaos 100!)
        --   Farm L0->L2: instant (1000+2500 Yen); L2->L3 requires Carry>=L2; L3->L4 requires Carry>=L3; L4->L5 requires Carry>=L4; L5+ requires Carry>=L5!
        if farmModel and wave < 75 then
            local fLvl, fMax = getCurrentAndMaxUpgrade(farmModel)
            if fLvl < fMax then
                local needLvl = 0
                if not greedyEcoSafe then
                    needLvl = (wave <= 20) and 6 or 5
                elseif fLvl >= 5 then
                    needLvl = 5
                elseif fLvl >= 4 then
                    needLvl = 4
                elseif fLvl >= 3 then
                    needLvl = 3
                elseif fLvl >= 2 then
                    needLvl = 2
                elseif wave >= 17 and wave <= 22 then
                    needLvl = 3
                end

                local earlyDefenseReady = true
                if needLvl > 0 then
                    local maxCarryLvl = 0
                    for _, m in ipairs(combatModels) do
                        local lvl = getCurrentAndMaxUpgrade(m)
                        if lvl > maxCarryLvl then maxCarryLvl = lvl end
                    end
                    if maxCarryLvl < needLvl then earlyDefenseReady = false end
                end

                if earlyDefenseReady then
                    local fPrice = getUpgradePrice(farmModel)
                    if fPrice and yen >= fPrice and canAct("upg_farm", 0.16) then
                        pcall(function() unitEvent:FireServer("Upgrade", { unit = farmModel }) end)
                        logLine(string.format("Upgraded Speedwagon -> Lv.%d/%d (%d Yen)", fLvl + 1, fMax, fPrice))
                        return true
                    elseif fPrice and wave <= 22 and greedyEcoSafe and fPrice <= 10500 then
                        -- Hold Yen for Speedwagon upgrade while BaseHP is healthy and Itadori meets staggered level floor!
                        return false
                    end
                end
            end
        end

        -- PHASE D: Strict Priority Combat Upgrades (ALWAYS max Gojo/Toji/Geto/Sukuna/Yuta FIRST, then W75+ Anti-Air Todo/Nobara, then Ground fillers!)
        local restrictToSTier = hasUnmaxedSTier and (wave >= 26)
        local restrictToAntiAir = (not restrictToSTier) and hasUnmaxedAntiAir and (wave >= 75)

        local bestUpgModel, bestUpgPrice, bestUpgScore, bestLvl, bestMax = nil, nil, -1, 0, 0
        local waitingForPriority = false

        for _, m in ipairs(combatModels) do
            local lvl, maxLvl = getCurrentAndMaxUpgrade(m)
            if lvl < maxLvl then
                local tier = getUnitTier(m.Name)
                local allowed = true
                if restrictToSTier then
                    allowed = (tier >= 92)
                elseif restrictToAntiAir then
                    allowed = (HYBRID_UNITS[m.Name] == true)
                end

                if allowed then
                    local price = getUpgradePrice(m)
                    if price and price > 0 then
                        local iuuid = m:GetAttribute("IUUID")
                        local pInfo = iuuid and syncPlaced[iuuid]
                        local tMult = getTraitDpsMultiplier(pInfo and pInfo.trait)

                        -- Strong bonuses for Gojo Unlimited Void (L5->7), Toji/Geto Hybrid S-Tiers, and W75+ Anti-Air!
                        local milestoneBonus = 1.0
                        if m.Name == "Gojo [Reborn]" then
                            milestoneBonus = (lvl >= 5) and 2.4 or 1.6
                        elseif m.Name == "Toji [Evo]" then
                            milestoneBonus = 1.85
                        elseif m.Name == "Geto [Evo]" then
                            milestoneBonus = 1.65
                        elseif wave >= 75 and HYBRID_UNITS[m.Name] then
                            milestoneBonus = 1.45
                        elseif wave <= 30 and m.Name == "Itadori [Evo]" then
                            milestoneBonus = 1.35
                        end

                        local score = (tier * tier * tMult * milestoneBonus) / (price ^ 0.45)

                        if yen >= price then
                            if score > bestUpgScore then
                                bestUpgScore = score
                                bestUpgModel = m
                                bestUpgPrice = price
                                bestLvl = lvl
                                bestMax = maxLvl
                            end
                        else
                            waitingForPriority = true
                        end
                    end
                end
            end
        end

        if bestUpgModel and bestUpgPrice then
            if canAct("upg_unit", 0.16) then
                pcall(function() unitEvent:FireServer("Upgrade", { unit = bestUpgModel }) end)
                logLine(string.format("Upgraded %s Lv.%d/%d (%d Yen)", bestUpgModel.Name, bestLvl + 1, bestMax, bestUpgPrice))
                return true
            end
        elseif waitingForPriority then
            -- Hold Yen until Gojo/Toji/Geto/Anti-Air upgrade is affordable (NEVER dump Yen into Nanami/Jogo/Megumi/Mahito first!)
            return false
        end

        return false
    end

    -- ============================================================================
    -- 10. MAIN MATCH LOOP (FULL PCALL ARMOR + LIVE HUD REFRESH)
    -- ============================================================================
    pcall(buildPathSamples)
    pcall(buildSpotCache)

    local function runSafe(label, fn, ...)
        local ok, res = pcall(fn, ...)
        if not ok then
            logLine("[ERR:" .. label .. "] " .. tostring(res))
            return nil
        end
        return res
    end

    local function refreshMatchHud(wave, yen, placedCount, finished)
        if not CONFIG.Enabled then
            updateHud(string.format("PAUSED | W%d | Yen: %d", wave, yen))
            return
        end
        if finished then
            updateHud(string.format("Run #%d Finished (W%d)\nRestarting...", runNumber, wave))
            return
        end
        local cp = cgState and (cgState.cp or 0) or 0
        local orbs = cgState and (cgState.orbs or 0) or 0
        local hp = getBaseHP()
        local rCnt = cgState and type(cgState.rules) == "table" and #cgState.rules or 0
        local aCnt = cgState and type(cgState.augments) == "table" and #cgState.augments or 0
        updateHud(string.format(
            "#%d W:%d L:%d | W%d/%d HP:%d\nYen:%d | SP:%d | Orbs:%d\nU:%d R:%d/3 A:%d/2 G%d | %s",
            runNumber, winsCount, lossesCount, wave, matchMaxWaves, hp, yen, cp, orbs, placedCount, rCnt, aCnt, speedGear, lastResultStr
        ))
    end

    while alive do
        local wave = runSafe("getWave", getWave) or 0
        local yen = runSafe("getYen", getYen) or 0
        local started = runSafe("started", isGameStarted) == true
        local finished = runSafe("finished", isGameFinished) == true
        local placedModels = runSafe("placed", getOwnedPlacedModels) or {}

        -- Always refresh HUD immediately at top of tick so values NEVER go stale during actions!
        pcall(refreshMatchHud, wave, yen, #placedModels, finished)

        -- Detect in-place match restart (wave dropped back to <=1 or GameFinished cleared)
        if matchFinishedHandled and (not finished) and wave <= 1 then
            runSafe("reset", resetRunState)
        elseif lastWaveSeen >= 8 and wave <= 1 and wave > 0 then
            runSafe("reset", resetRunState)
        end
        if wave > 0 then lastWaveSeen = wave end

        if CONFIG.Enabled then
            local leaveReason = shouldAutoSummonNow(true)
            if leaveReason then
                updateHud((leaveReason == "abuse" and "SHINY ADMIN ABUSE!\n" or "MANUAL SUMMON!\n") .. "Returning to Lobby...")
                requestLobbyEscape(leaveReason)
                task.wait(1.0)
            else
                -- Auto-start vote
                if not started and not finished and Packets and Packets.StartVoteRequest and canAct("startVote", 2.0) then
                    pcall(function() Packets.StartVoteRequest:Fire() end)
                end

                -- Auto-skip wave backup
                if started and not finished and (runSafe("canSkip", canSkipWave) == true) and Packets and Packets.SkipVoteRequest and canAct("skipWave", 0.5) then
                    pcall(function() Packets.SkipVoteRequest:Fire(true) end)
                end

                -- Auto-retry backup if GameFinished == true (ONLY after EndGame webhook has delivered, or 4.5s timeout!)
                if finished and voteEvent and (webhookSentForRun or (matchFinishedAt > 0 and os.clock() - matchFinishedAt >= 4.5) or (not matchFinishedHandled)) and canAct("endRetry", 4.0) then
                    if not matchFinishedHandled then
                        -- Give EndGame.OnClientEvent up to 1.5s to fire before fallback Restart
                        if matchFinishedAt == 0 then
                            matchFinishedAt = os.clock()
                        elseif os.clock() - matchFinishedAt >= 1.5 then
                            pcall(function() voteEvent:FireServer("GameFinish", "Restart") end)
                        end
                    else
                        pcall(function() voteEvent:FireServer("GameFinish", "Restart") end)
                    end
                end

                if not finished then
                    -- Count real Mythic+ combat units (>=70) for Low-Roster W42-W75 Gearbox safety
                    local liveCombatCount = 0
                    for _, m in ipairs(placedModels) do
                        if m.Name ~= "Speedwagon" and getUnitTier(m.Name) >= 70 then
                            liveCombatCount = liveCombatCount + 1
                        end
                    end
                    local liveBoss = runSafe("bossAlive", isBossAlive, wave) == true

                    -- Dynamic 3-gear speed controller (W1-W11 safe 2x -> W12-W99 Chaos 100 -> LowRoster/Anti-Stall 2x bursts -> W100 Locked 2x)
                    runSafe("gear", updateSpeedGear, wave, getBaseHP(), liveCombatCount, liveBoss)

                    -- Keep active abilities + boss targeting synced
                    runSafe("abilities", manageAbilitiesAndTargeting, placedModels, wave)

                    -- 1. Free Culling actions (Prep Vote, AutoRemove, Free TraitHunter Orbs, Soul Collector, Inheritance, HUD Forfeit)
                    local didFree = runSafe("freeCG", processFreeCullingActions, placedModels)

                    -- 2. Cursed Tablet SP purchases (Rules -> Early Recruits -> Augments -> Duplicators -> Recruits -> Orbs)
                    if not didFree then
                        runSafe("shopCG", processCursedTabletShop, placedModels)
                    end

                    -- 3. Yen placement & upgrades (Wave 1 Itadori -> Speedwagon -> S/A carries -> Max Speedwagon -> Smart Upgrades)
                    runSafe("yen", processYenActions, placedModels)

                    -- Refresh HUD again after actions complete
                    local postPlaced = runSafe("placed2", getOwnedPlacedModels) or placedModels
                    pcall(refreshMatchHud, getWave(), getYen(), #postPlaced, finished)
                end
            end
        end

        task.wait(CONFIG.TickInterval)
    end
end

-- ============================================================================
-- 11. ENTRYPOINT DISPATCH (AFK CHAMBER ESCAPE / LOBBY / MATCH)
-- ============================================================================
if AFK_PLACE_IDS[game.PlaceId] then
    buildHud("AFK->LOBBY")
    logLine("AFK Chamber detected (" .. tostring(game.PlaceId) .. ") -> teleporting back to Lobby!")
    updateHud("Detected AFK Chamber!\nTeleporting back to Lobby...")
    local tpSvc = game:GetService("TeleportService")
    while alive do
        pcall(function()
            local evs = ReplicatedStorage:FindFirstChild("Events")
            local lobbyTp = evs and evs:FindFirstChild("LobbyTeleport")
            if lobbyTp and lobbyTp:IsA("RemoteEvent") then
                lobbyTp:FireServer("request")
            end
        end)
        pcall(function()
            tpSvc:Teleport(LOBBY_PLACE_ID, LocalPlayer)
        end)
        task.wait(8.0)
    end
    return
end

local isLobbyVal = ReplicatedStorage:WaitForChild("IsLobby", 15)
local isLobby = false
if isLobbyVal and isLobbyVal:IsA("BoolValue") then
    isLobby = isLobbyVal.Value
else
    isLobby = (game.PlaceId == LOBBY_PLACE_ID)
end

if isLobby then
    isLobbyPlace = true
    runLobby()
else
    isLobbyPlace = false
    runMatch()
end
