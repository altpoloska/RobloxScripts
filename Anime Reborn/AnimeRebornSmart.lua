--!nocheck
--!optimize 2
--==============================================================================
-- Anime Reborn — Culling Games (Hard 35W / Extreme 100W) Turbo Auto-Farm (v3.0)
-- Category : Farming & Event Automation (Hyper-Speedrun + PoloskaHub Webhook)
-- Target   : PlaceId 17046374415 (Lobby) / 87213590469285 (Match)
-- Cleanup  : getgenv()._CG_EXTREME_CLEANUP()
-- Hotkeys  : [INS] Toggle HUD  |  [END] Unload & Restore 3D
--==============================================================================
--[[
    Verified against PlaceId 17046374415 (Lobby) & PlaceId 87213590469285 (Match)

    GitHub loadstring usage:
        getgenv().webhook = "https://discord.com/api/webhooks/..."
        -- Optional clone flags:
        -- getgenv().difficulty = "Hard"       -- Default "Hard" (35W: 7k Coins + 5 Caps, pure hyper-speedrun!) or "Extreme" (100W: 25k Coins + 10 Caps)
        -- getgenv().disable3d = true          -- Solid black screen + silent GC-flush pulse + Low-RAM visual stripper
        -- getgenv().fpsBoost = true           -- Default true: Ghost-Shell enemies (0 tris/0 anims), invisible Map (PlacementCheck-safe), zero VFX/FX scripts even with 3D ON
        -- getgenv().hideEnemies = true        -- Default true: strip enemy 3D meshes & Animators (keeps invisible HumanoidRootPart for Kurourushi targeting!)
        -- getgenv().hideMap = true            -- Default true: hide Map visuals + clear Debris/Terrain (preserves PlacementCheck raycast parity!)
        -- getgenv().hideUnitVisuals = true    -- Default true: strip UnitVisuals meshes & Animators (never touches UnitsPlaced logic!)
        -- getgenv().lowRam = true             -- Enables AssetWarmupOff + ViewportFrame killer + Workspace visual stripper even with 3D ON
        -- getgenv().autoCodes = true          -- Auto-redeems active codes in Lobby (skips already redeemed via RedeemedCodes!)
        -- getgenv().autoClaim = true          -- Auto-claims ready Quests, JJK Event Quest Board, Regular/Event Battlepass & Curses vs Sorcerers
        -- getgenv().codes = { "ExtraCode" }   -- Optional extra codes to auto-redeem in addition to built-in active list
        -- getgenv().autoSummonOnAbuse = true  -- Auto-escapes Match -> Lobby & opens JJK Banner (50x) + Capsules (50x) during ShinyChance Admin Abuse!
        -- getgenv().summonNow = false         -- Set true to immediately summon all Cursed Coins + JJK Capsules on all clones right now
        -- getgenv().adminAbusePing = "@everyone" -- Optional ping string for Admin Abuse & Shiny jackpot alerts ("" to mute ping)
        -- getgenv().discordUserId = "123456789012345678" -- Optional Discord user ID for direct <@ID> ping on jackpots
        -- getgenv().hidePlayer = true         -- Hide player name in Discord spoiler ||Name|| (default true, set false to show plain)
        -- getgenv().logToFile = false
        loadstring(game:HttpGet("https://raw.githubusercontent.com/altpoloska/RobloxScripts/main/Anime%20Reborn/AnimeRebornSmart.lua"))()

    v6.1 Hyper-Speedrun Overhaul (Match + Cursed Tablet + Wave Skip + Lobby + Restart):
      - Zero-Latency Wave & Prep Skipper: hooks `Packets.SkipVoteState.OnClientEvent("CanSkip")` + `GameStore.changed("CanSkip")` + background 5.00s Chaos wave-timer pulse + instant `cgSync` Prep Ready vote & `StartVoteRequest` (never blocked by `cgInvoke` or `placeUnit` yields!).
      - Zero-Wait In-Place Match Restart: fires `VoteEvent("GameFinish", "Restart")` on the very first frame `Votes.GameFinish` opens (~0.03s) while running Discord webhook + `unitDrops` sync concurrently in parallel (still awaits webhook synchronously before `LobbyTeleport` on Admin Abuse!).
      - High-Throughput Tablet, Orbs & Multi-Upgrade Burst: batches W1 `AutoRemove` in 1 pass, rolls up to 4 stored `UseOrb`s per tick with `cgSync` lock-preservation (no 0.55s/sync starvation of SP shop!), allows up to 3 SP shop actions/tick, falls straight from `Place` into `Upgrade`, and bursts up to 4 Yen upgrades/tick (`Lv.0 -> Lv.8` in ~0.2s!).
      - Hard (35W) Front-Loaded Band 0/1 Spawn Killbox + Augment #2 + W32-34 Ult Hold + W35 Farm Liquidation: keeps 2x Itadori + #1-2 Hybrids/Nobara in Band 0/1 so Flyers & W35 Kurourushi die near spawn (never walking idle to Band 2!), fixes Hard upgrade Yen-freeze on cheap Lv.0-3 carries, grabs 220-SP Augment #2 speed spike, holds Gojo/Sukuna/Megumi ults on W32-34 for instant W35 Kurourushi kill at `t>=0.14`, and liquidates Speedwagon on W35 when carries need Yen.
      - Extreme (100W) Faster Opener & Recovery + Lobby Event-Driven Pod Start + 15.4k Unused Match GUI Disabler (`AutoPlay`, `LobbyGUI`, `PlayMenu`, `BindingVows`, `SukunaOfferings`).

    v6.0 Ultra FPS & Clone CPU/RAM Boost (Zero-Crash, PlacementCheck-Safe):
      - Added Ghost-Shell Enemy Stripper on `NPC_Client_Models` & `AllyNPC_Client_Models` (stops & destroys all 100 Chaos `Animator`s + strips all meshes/accessories/billboards, preserving invisible `HumanoidRootPart` so `EnemyClient.Movement` & Kurourushi boss targeting work 100% identically!).
      - Added Match-only Map/Debris/Terrain stripper (clears `Debris`, `ArrowPath`, `IC_WeatherFX`, `Terrain`, `Effects`, `DamageNumbers`, hides `Workspace.Map` BaseParts via `Transparency = 1` so `PlacementCheck.check()` stays 100% server-accurate!), `UnitVisuals` stripper, decorative FX `LocalScript` disabler (keeps `CullingGames` & `CullingEnemyMotion` untouched), and `Lighting.Technology = Compatibility`.
      - Enabled by default via `getgenv().fpsBoost = true` even when `disable3d = false`!

    v5.9 PoloskaHub Discord Webhook Redesign:
      - Unified match EndGame webhook to the clean vertical PoloskaHub embed format:
        * `VICTORY - Anime Reborn` / `DEFEAT - Anime Reborn` (with `SHINY DROP!` gold highlight + ping), `**Culling Games** - Wave W/Max - Event - Difficulty`.
        * Vertical `Balances`, `Rewards` (with `+[amt] Name **[Owned]**` + `+[xp] Player EXP`), `Units / Equipment`, `Match stats` (Time, live `notSavable` Damage & Kills, Macro, Session WR), `Player` (`||Name|| - Lvl [XP/Req XP]`), `Units` (grouped carries + Rules/Augments), and `PoloskaHub` sender/footer.
      - Supports `getgenv().discordUserId` (with proper `allowed_mentions`) and `getgenv().hidePlayer` (default true).

    v5.8 Shiny Drop Detection & Jackpot Ping (EndGame + Auto-Summon):
      - Match EndGame now resolves dropped unit UUIDs (`unitDrops`) against `Inventory.Units` (with short replication retry) AND parses `ShinyUnits`:
        * Cleanly replaces raw UUIDs (`+1 83b2c91b-...`) with unit name + Shiny tag (`**SHINY +1 Itadori**`).
        * Any Shiny unit drop (e.g., Shiny Itadori) turns the EndGame Discord embed GOLD and sends an instant ping (`getgenv().adminAbusePing`, default `@everyone`).
      - Auto-Summon also triggers an instant GOLD ping alert on `SHINY ITADORI` in addition to `SHINY YUTA` / `SHINY GETO`.

    v5.7 Hard (35W) True 100.0% WR Emergency Insurance (Keeps Extreme 100W 100% Untouched!):
      - Conditional 0-Secret Hard Emergency Insurance (zero speed loss on 98%+ of runs with >=1 Paladin/Miracle or >=1 Hybrid!):
        * Rule #3 Conditional BossSlayer (+25% Boss DMG): ONLY on W24+ when 0 placed Paladin/Miracle & 0 Hybrids & rulesOwned < 3 -> buys BossSlayer directly & holds SP until afforded.
        * W26-W35 0-Secret TraitOrb (65 SP) Rescue: When 0 placed Paladin/Miracle on W26+, rolls key carries (>=86, upgraded carries first) BEFORE late Duplicator/Recruit & holds SP; Hard safeToRoll allows rolling Demon(78)/Slayer(75) on W1-W32 or with >=130 SP (2 rolls) on W33-W35 so it never bricks W34-W35 on 1 roll!
      - Hard Starter Itadori Trio First (PHASE D): While maxedItadoriCount < min(3, placedItadoriCount), excludes Ground-only Yuta [Evo] & Sukuna so Band 0/1/2 Itadori trio ALWAYS maxes L8/L8/L8 first (still allowing Itadori/Toji/Gojo/Hybrids); Yuta/Sukuna upgrade normally once 3x Itadori are maxed!
      - Retains Hard anti-Geto Duplicator/Upgrade priority, Hard Trait Orb anti-steal, Speedwagon Lv.4 eco ramp, Auto Claim All, W35 Boss Targeting, Band 2 S-Chicane, Focus-Max, and W31-W35 Trait Brick Guard.
]]

-- ============================================================================
-- 0. UPVALUES, RE-EXECUTE CLEANUP GUARD & CONFIG
-- ============================================================================
local type, typeof, tonumber, tostring, next, pairs, ipairs, pcall =
    type, typeof, tonumber, tostring, next, pairs, ipairs, pcall
local math_min, math_max, math_floor, math_ceil, math_round, math_clamp, math_abs, math_sqrt, math_rad, math_cos, math_random =
    math.min, math.max, math.floor, math.ceil, math.round, math.clamp, math.abs, math.sqrt, math.rad, math.cos, math.random
local string_format, string_find, string_sub, string_lower, string_upper, string_match, string_gsub =
    string.format, string.find, string.sub, string.lower, string.upper, string.match, string.gsub
local table_insert, table_remove, table_clear, table_concat, table_sort, table_find =
    table.insert, table.remove, table.clear, table.concat, table.sort, table.find
local task_wait, task_spawn, task_defer, task_delay, os_clock, os_date =
    task.wait, task.spawn, task.defer, task.delay, os.clock, os.date
local Instance_new, Color3_fromRGB, Color3_new, UDim2_new, UDim2_fromOffset, UDim2_fromScale, UDim_new, Vector2_new, Vector3_new =
    Instance.new, Color3.fromRGB, Color3.new, UDim2.new, UDim2.fromOffset, UDim2.fromScale, UDim.new, Vector2.new, Vector3.new

local env = (type(getgenv) == "function" and getgenv()) or _G
if type(env._CG_EXTREME_CLEANUP) == "function" then
    pcall(env._CG_EXTREME_CLEANUP)
end

local _cloneref = (type(cloneref) == "function" and cloneref)
    or (type(env.cloneref) == "function" and env.cloneref)
    or function(x) return x end
local _setid      = setthreadidentity or setidentity or env.setthreadidentity or env.setidentity
local _getid      = getthreadidentity or getidentity or env.getthreadidentity or env.getidentity
local _gethui     = gethui or env.gethui
local _sethidden  = sethiddenproperty or env.sethiddenproperty
local _appendfile = appendfile or env.appendfile
local _writefile  = writefile or env.writefile
local _readfile   = readfile or env.readfile
local _isfile     = isfile or env.isfile
local _destroy    = game.Destroy

local function svc(name)
    local ok, s = pcall(game.GetService, game, name)
    return (ok and s and _cloneref(s)) or game:GetService(name)
end

local VALID_DIFFICULTIES = {
    easy = "Easy",
    medium = "Medium",
    hard = "Hard",
    extreme = "Extreme",
}
local rawDifficulty = (type(env.difficulty) == "string" and env.difficulty ~= "" and env.difficulty)
    or (type(env.Difficulty) == "string" and env.Difficulty ~= "" and env.Difficulty)
    or "Hard"
local normalizedDifficulty = VALID_DIFFICULTIES[string.lower((string.gsub(rawDifficulty, "^%s*(.-)%s*$", "%1")))] or "Hard"

local CONFIG = {
    Enabled = true,
    Difficulty = normalizedDifficulty,
    Disable3DRender = (env.disable3d == true or env.Disable3DRender == true), -- Set getgenv().disable3d = true for low-RAM clones (uses safe GC-flush pulse!)
    LowRamMode = (env.lowRam == true or env.LowRam == true) or ((env.lowRam ~= false) and (env.disable3d == true or env.Disable3DRender == true)),
    FpsBoost = (env.fpsBoost ~= false and env.FpsBoost ~= false and env.ultraFpsBoost ~= false),
    HideEnemies = (env.hideEnemies ~= false and env.HideEnemies ~= false and env.removeEnemies ~= false),
    HideMap = (env.hideMap ~= false and env.HideMap ~= false and env.stripMap ~= false),
    HideUnitVisuals = (env.hideUnitVisuals ~= false and env.HideUnitVisuals ~= false),
    GcPulseOffSeconds = tonumber(env.gcPulseOffSec) or 8.0, -- 3D OFF window between silent GC-flush pulses
    GcPulseFrames = tonumber(env.gcPulseFrames) or 10, -- Rendered frames per pulse so Roblox runs DynamicGeometry/TextureManager::garbageCollectIncremental!
    LogToFile = (env.logToFile == true or env.LogToFile == true), -- Off by default for 24/7 clones; set getgenv().logToFile = true to enable
    LogFileName = "culling_extreme_log.txt",
    AutoSellFarmWave = 97, -- Extreme keeps Jackpot Speedwagon until W97; Hard (<=35W) never sells Speedwagon (999)!
    GreedyHpThreshold = 75, -- Safer W1-W20 Speedwagon eco threshold at 10 FPS (prevents W11 burst leaks!)
    ChaosStartWave = tonumber(env.chaosStartWave) or 5, -- Extreme W1-W4 safe 100-HP 2x setup, then flips full Chaos(100) at W5-W99 (mobs have 22x HP vs Hard 25x)!
    ChaosStallEnemies = tonumber(env.chaosStallEnemies) or 92, -- Temporary 2x Burst if Chaos stalls at >=92 alive mobs for >=3.5s!
    ChaosResumeEnemies = tonumber(env.chaosResumeEnemies) or 55, -- Shifts RIGHT BACK to Chaos(100) once pileup drops <=55 mobs & 10s leak-free!
    Safe2xWave = 100, -- Final Boss Wave ONLY (W100 Extreme / W35 Hard): Chaos(100) runs ALL THE WAY through W99, then pure 2x Speed on Kurourushi!
    SoftSafety2xHp = tonumber(env.softSafety2xHp) or 70, -- Legacy ref (leak detection now uses real-time lastHpDropAt so old HP damage NEVER traps 2x!)
    Emergency2xHp = tonumber(env.emergency2xHp) or 18, -- Hard lock 2x Speed ONLY on Final Boss Wave OR true last-life HP <= 18!
    AutoCodes = (env.autoCodes ~= false and env.AutoCodes ~= false),
    AutoClaim = (env.autoClaim ~= false and env.AutoClaim ~= false),
    AdminAbuseAlert = (env.adminAbuseAlert ~= false and env.AdminAbuseAlert ~= false),
    AutoSummonOnAbuse = (env.autoSummonOnAbuse ~= false and env.AutoSummonOnAbuse ~= false),
    SummonNow = (env.summonNow == true or env.SummonNow == true),
    SummonMinCoins = tonumber(env.summonMinCoins) or 2000, -- Min Cursed Coins to abort a Match for Admin Abuse (10 pulls)
    SummonMinCapsules = tonumber(env.summonMinCapsules) or 1,
    HidePlayer = (env.hidePlayer ~= false and env.HidePlayer ~= false),
    TickInterval = 0.08, -- Hyper-speedrun tick (0.06s on Hard <=35W, 0.08s on Extreme 100W)
}

-- Immediately disable Anime Reborn's built-in AssetWarmup (GojoKit/TojiKit/BossModels/Effects/Cutscene preloader)
-- BEFORE game:IsLoaded() / 3s warmup timer starts! Huge RAM saver on clones (prevents +1GB spikes on Gojo/Toji spawns).
if CONFIG.LowRamMode or CONFIG.FpsBoost then
    pcall(function()
        svc("ReplicatedStorage"):SetAttribute("AssetWarmupOff", true)
    end)
end

local LOBBY_PLACE_ID = 17046374415
local TESTING_LOBBY_PLACE_ID = 87542414930759
local MATCH_PLACE_ID = 87213590469285
local AFK_PLACE_IDS = { [72761785039317] = true, [110856386419404] = true }

-- Wait for game load cleanly (safe for Potassium / Delta autoexec)
if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players           = svc("Players")
local ReplicatedStorage = svc("ReplicatedStorage")
local RunService        = svc("RunService")
local HttpService       = svc("HttpService")
local VirtualUser       = svc("VirtualUser")
local CollectionService = svc("CollectionService")
local CoreGui           = svc("CoreGui")
local Lighting          = svc("Lighting")
local SoundService      = svc("SoundService")
local UserInputService  = svc("UserInputService")
local Workspace         = svc("Workspace")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    task_wait(0.05)
    LocalPlayer = Players.LocalPlayer
end

-- Weak-keyed UI property diff-cache (eliminates redundant bridge writes on 12-16Hz tick updates)
local _propCache = setmetatable({}, { __mode = "k" })
local function setProp(inst, prop, val)
    if not inst then return end
    local bag = _propCache[inst]
    if not bag then
        bag = {}
        _propCache[inst] = bag
    end
    if bag[prop] ~= val then
        bag[prop] = val
        inst[prop] = val
    end
end

-- Identity-2 execution wrapper: prevents identity-8 taint on DataAccessAPIClient / ClientSettingsLoader
local function callIdentity2(fn, ...)
    local prevId = nil
    if type(_setid) == "function" then
        if type(_getid) == "function" then
            local okG, cur = pcall(_getid)
            if okG and type(cur) == "number" then prevId = cur end
        end
        pcall(_setid, 2)
    end
    local ok, a, b, c = pcall(fn, ...)
    if prevId and prevId ~= 2 and type(_setid) == "function" then
        pcall(_setid, prevId)
    end
    return ok, a, b, c
end

-- Connection & cleanup registry
local alive = true
local connections = {}
local function trackConn(conn)
    if conn then
        table_insert(connections, conn)
    end
    return conn
end

local hudGui = nil
local blackoutGui = nil
local function cleanup()
    if not alive then return end
    alive = false
    for i = 1, #connections do
        local c = connections[i]
        if c then pcall(c.Disconnect, c) end
    end
    table_clear(connections)
    pcall(RunService.Set3dRenderingEnabled, RunService, true)
    if blackoutGui then
        pcall(_destroy, blackoutGui)
        blackoutGui = nil
    end
    if hudGui then
        pcall(_destroy, hudGui)
        hudGui = nil
    end
    if env._CG_EXTREME_CLEANUP == cleanup then
        env._CG_EXTREME_CLEANUP = nil
    end
end
env._CG_EXTREME_CLEANUP = cleanup

-- ============================================================================
-- 1. LOGGER, TRAIT NORMALIZER & SAFE HELPERS
-- ============================================================================
local hudRefs = {}
local lastActionText = "Initializing..."
local _logRing = {}
local _logRingMax = 250
local _logFlushPending = false

local function flushLogRing()
    _logFlushPending = false
    if not (_writefile and CONFIG.LogToFile) then return end
    pcall(_writefile, CONFIG.LogFileName, table_concat(_logRing, "\n") .. "\n")
end

local function logLine(msg)
    local text = tostring(msg)
    local line = string_format("[%s] [CG-Extreme] %s", os_date("%H:%M:%S"), text)
    print(line)
    lastActionText = text
    if hudRefs.action then
        pcall(setProp, hudRefs.action, "Text", lastActionText)
    end
    if CONFIG.LogToFile then
        if type(_appendfile) == "function" then
            local exists = false
            if type(_isfile) == "function" then
                local okEx, resEx = pcall(_isfile, CONFIG.LogFileName)
                exists = (okEx and resEx == true)
            end
            if (not exists) and type(_writefile) == "function" then
                pcall(_writefile, CONFIG.LogFileName, line .. "\n")
            else
                pcall(_appendfile, CONFIG.LogFileName, line .. "\n")
            end
        elseif type(_writefile) == "function" then
            table_insert(_logRing, line)
            if #_logRing > _logRingMax then
                table_remove(_logRing, 1)
            end
            if not _logFlushPending then
                _logFlushPending = true
                task_delay(2.5, flushLogRing)
            end
        end
    end
end

local TRAIT_DISPLAY_NAMES = {
    ["Miracle A"] = "Miracle I",
    ["Miracle B"] = "Miracle II",
    ["Miracle C"] = "Miracle III",
    ["Miracle D"] = "Miracle IV",
    ["Warrior1"]  = "Warrior I",
    ["Warrior2"]  = "Warrior II",
    ["Warrior3"]  = "Warrior III",
    ["Agile1"]    = "Agile I",
    ["Agile2"]    = "Agile II",
    ["Agile3"]    = "Agile III",
    ["Sniper1"]   = "Sniper I",
    ["Sniper2"]   = "Sniper II",
    ["Sniper3"]   = "Sniper III",
}

local function formatTraitDisplay(rawTrait)
    if type(rawTrait) ~= "string" or rawTrait == "" then return nil end
    return TRAIT_DISPLAY_NAMES[rawTrait] or rawTrait
end

local function extractUnitRecordTrait(rec)
    if type(rec) ~= "table" then return nil end
    if type(rec.Traits) == "table" and type(rec.Traits[1]) == "string" and rec.Traits[1] ~= "" then
        return formatTraitDisplay(rec.Traits[1])
    end
    if type(rec.Trait) == "string" and rec.Trait ~= "" then
        return formatTraitDisplay(rec.Trait)
    end
    return nil
end

local function safeRequire(inst)
    if not inst then return nil end
    local ok, mod = callIdentity2(require, inst)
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

local PoloskaWH = {}

function PoloskaWH.fmtInt(n)
    local num = math.floor(tonumber(n) or 0)
    local sign = num < 0 and "-" or ""
    local s = tostring(math.abs(num))
    local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
    return sign .. (out:gsub("^,", ""))
end

function PoloskaWH.truncateField(text, limit)
    local s = tostring(text or "")
    local cap = limit or 1024
    if #s <= cap then return s end
    return string.sub(s, 1, cap - 3) .. "..."
end

function PoloskaWH.formatPlayerName()
    local name = tostring(LocalPlayer.Name)
    return CONFIG.HidePlayer and ("||" .. name .. "||") or name
end

local ITEM_DISPLAY_OVERRIDES = {
    ["JJK Capsule"] = "JJK Capsule",
    ["JJKCapsule"] = "JJK Capsule",
    ["TraitCrystal"] = "Trait Crystal",
    ["Trait Crystal"] = "Trait Crystal",
    ["FrostKey"] = "Frost Key",
    ["StatKey"] = "Stat Key",
    ["DreamKey"] = "Dream Key",
    ["PotentialKey"] = "Potential Key",
    ["LuckyPotion"] = "Lucky Potion",
}

function PoloskaWH.formatItemName(rawKey)
    local s = tostring(rawKey or "")
    if ITEM_DISPLAY_OVERRIDES[s] then
        return ITEM_DISPLAY_OVERRIDES[s]
    end
    local clean = s:gsub("_", " "):gsub("(%l)(%u)", "%1 %2")
    return clean
end

function PoloskaWH.getPingAndMentions(allowDefaultEveryone)
    local g = (getgenv and getgenv()) or _G
    local uidRaw = g and (g.discordUserId or g.DiscordUserId or g.webhookDiscordUserId)
    if type(uidRaw) == "string" or type(uidRaw) == "number" then
        local uid = tostring(uidRaw):match("(%d+)")
        if uid and #uid >= 15 then
            return "<@" .. uid .. ">", { users = { uid } }
        end
    end
    local p = g and (g.adminAbusePing or g.AdminAbusePing or g.ping or g.Ping)
    if p == nil then
        if allowDefaultEveryone == false then
            return "", nil
        end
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

function PoloskaWH.calcRequiredPlayerXp(level)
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

function PoloskaWH.buildPlayerText(prof)
    local lvl, curXp = nil, nil
    if prof and type(prof.GetField) == "function" then
        local okL, lv = pcall(function() return prof:GetField("Level") end)
        local okX, xv = pcall(function() return prof:GetField("XP") end)
        if okL and tonumber(lv) then lvl = math.floor(tonumber(lv)) end
        if okX and tonumber(xv) then curXp = math.floor(tonumber(xv)) end
    end
    local reqXp = lvl and PoloskaWH.calcRequiredPlayerXp(lvl) or nil
    return string.format(
        "%s - %s level [%s/%s XP]",
        PoloskaWH.formatPlayerName(),
        lvl and tostring(lvl) or "?",
        curXp and PoloskaWH.fmtInt(curXp) or "?",
        reqXp and PoloskaWH.fmtInt(reqXp) or "?"
    )
end

function PoloskaWH.readMatchDamageAndKills()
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

function PoloskaWH.getMacroLabel(diffLabel)
    local g = (getgenv and getgenv()) or _G
    local custom = g and (g.macroName or g.MacroName or g.macro)
    if type(custom) == "string" and custom ~= "" then
        return custom
    end
    return "CG " .. tostring(diffLabel or CONFIG.Difficulty) .. " Auto"
end

function PoloskaWH.buildBoardUnitsText(state)
    local lines = {}
    if type(state) == "table" and type(state.placed) == "table" then
        local buckets = {}
        for _, p in ipairs(state.placed) do
            if type(p) == "table" and not p.economy then
                local uName = tostring(p.unit or "Unit")
                local upg = math_floor(tonumber(p.upgrade) or 0)
                local tr = formatTraitDisplay(p.trait) or ""
                local key = uName .. "|" .. tostring(upg) .. "|" .. tr
                local b = buckets[key]
                if not b then
                    b = { unit = uName, upgrade = upg, trait = tr, count = 0 }
                    buckets[key] = b
                end
                b.count = b.count + 1
            end
        end
        local list = {}
        for _, b in pairs(buckets) do
            table.insert(list, b)
        end
        table.sort(list, function(a, b)
            if a.upgrade ~= b.upgrade then return a.upgrade > b.upgrade end
            if a.count ~= b.count then return a.count > b.count end
            if a.unit ~= b.unit then return a.unit < b.unit end
            return a.trait < b.trait
        end)
        for _, b in ipairs(list) do
            local trPart = (b.trait ~= "") and (" [" .. b.trait .. "]") or ""
            local cntPart = (b.count > 1) and (" x" .. tostring(b.count)) or ""
            table.insert(lines, string.format("%s: Lv. %d%s%s", b.unit, b.upgrade, trPart, cntPart))
        end
    end
    if type(state) == "table" and type(state.rules) == "table" and #state.rules > 0 then
        table.insert(lines, "Rules: " .. table.concat(state.rules, ", "))
    end
    if type(state) == "table" and type(state.augments) == "table" and #state.augments > 0 then
        table.insert(lines, "Augments: " .. table.concat(state.augments, ", "))
    end
    if #lines == 0 then
        return "No placed unit data"
    end
    return table.concat(lines, "\n")
end

local function sendDiscordWebhookSync(embed, contentText, allowedMentions)
    local url = getWebhookUrl()
    if not url then return false end
    local reqFn = getHttpRequestFn()
    if not reqFn then
        logLine("Webhook skipped: executor has no HTTP request function")
        return false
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
    if not okEnc or type(body) ~= "string" then return false end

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
            return false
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
                local waitSec = math.clamp(retryAfter or 1.5, 0.5, 15.0) + (0.15 + math.random() * 0.55)
                logLine(string.format("Webhook HTTP 429 rate-limited -> retrying in %.2fs (%d/%d)", waitSec, attempt + 1, maxRetries))
                task.wait(waitSec)
            else
                logLine("Webhook HTTP 429 rate-limited after retries")
                return false
            end
        elseif statusCode and (statusCode < 200 or statusCode >= 300) then
            logLine(string.format("Webhook HTTP %d: %s", statusCode, tostring(res.Body or "")))
            return false
        else
            return true
        end
    end
    return false
end

local function sendDiscordWebhook(embed, contentText, allowedMentions)
    if not getWebhookUrl() then return end
    task.spawn(sendDiscordWebhookSync, embed, contentText, allowedMentions)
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
local autoSummonCooldownUntil = 0
local lastStorageFullAlertAt = 0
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

local _cachedProfile = nil
local function isProfileBootReady()
    if game.PlaceId == MATCH_PLACE_ID then return true end
    local il = ReplicatedStorage:FindFirstChild("IsLobby")
    if il and il:IsA("BoolValue") and il.Value == false then return true end
    if LocalPlayer:GetAttribute("Startup_ClientProfileReadySeconds") ~= nil then return true end
    if ReplicatedStorage:FindFirstChild("__PROFILE_SNAPSHOT_V2") ~= nil then return true end
    return false
end

local function getLocalProfile()
    if _cachedProfile and type(_cachedProfile.GetField) == "function" then
        return _cachedProfile
    end
    if not isProfileBootReady() then
        return nil
    end
    local ok, prof = callIdentity2(function()
        local libs = ReplicatedStorage:FindFirstChild("Libs")
        local mod = libs and libs:FindFirstChild("DataAccessAPIClient")
        if not mod then return nil end
        local dataClient = require(mod)
        if not (dataClient and type(dataClient.GetAPI) == "function") then return nil end
        local api = dataClient:GetAPI()
        if not (api and type(api.GetLocalProfileClass) == "function") then return nil end
        local p = api:GetLocalProfileClass()
        if p and type(p.GetField) == "function" then return p end
        return nil
    end)
    if ok and prof then
        _cachedProfile = prof
        return prof
    end
    return nil
end

local function hasActiveRollbackPoison(prof)
    if env._AR_ROLLBACK_LOCK_ACTIVE == true then return true end
    local p = prof or _cachedProfile
    local data = (type(p) == "table") and p.Data or nil
    if type(data) ~= "table" then return false end
    local st = data.Settings
    local kb = (type(st) == "table") and st.Keybinds or nil
    if type(kb) == "table" then
        for k, v in pairs(kb) do
            if (type(k) == "string" and utf8.len(k) == nil) or (type(v) == "string" and utf8.len(v) == nil) then
                return true
            end
        end
    end
    return false
end

local function preserveRollbackKeybinds(payload, prof)
    if type(payload) ~= "table" then return end
    local p = prof or _cachedProfile
    local data = (type(p) == "table") and p.Data or nil
    local st = (type(data) == "table") and data.Settings or nil
    if type(st) == "table" and type(st.Keybinds) == "table" then
        for k, v in pairs(st.Keybinds) do
            if (type(k) == "string" and utf8.len(k) == nil) or (type(v) == "string" and utf8.len(v) == nil) then
                local copy = {}
                if type(payload.Keybinds) == "table" then
                    for pk, pv in pairs(payload.Keybinds) do copy[pk] = pv end
                end
                copy[k] = v
                payload.Keybinds = copy
            end
        end
    end
end

local function getJjkBalance(prof)
    prof = prof or getLocalProfile()
    if not prof then return 0, 0, nil, 0, 0, 0 end
    local coins = 0
    local okC, cur = pcall(function() return prof:GetField("Currencies") end)
    if okC and type(cur) == "table" then
        coins = tonumber(cur["Cursed Coin"]) or 0
    end
    local capsules = 0
    local capUUID = nil
    local capStackCount = 0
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
                            capStackCount = cnt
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
    return coins, capsules, capUUID, unitCount, maxStorage, capStackCount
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
    if os.clock() < autoSummonCooldownUntil then
        return nil
    end
    local reason = nil
    if CONFIG.AutoSummonOnAbuse and isShinyAbuseActive() then
        reason = "abuse"
    elseif manualSummonActive or (CONFIG.SummonNow and not manualSummonConsumed) then
        reason = "manual"
    end
    if not reason then
        return nil
    end
    local coins, capsules, _, unitCount, maxStorage = getJjkBalance()
    if (maxStorage or 0) <= 0 or (maxStorage - unitCount) < 1 then
        return nil
    end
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
        local abusePing, abuseAllowed = PoloskaWH.getPingAndMentions(isHigh)
        local actionText = "Global server boost active"
        if foundShiny and CONFIG.AutoSummonOnAbuse then
            actionText = "Auto-Summon JJK ENGAGED (50x Coins + Capsules)!"
        elseif isShinyOrSummon then
            actionText = "Open JJK Banner / Capsules NOW!"
        end
        local abuseEmbed = {
            title = isShinyOrSummon and "SHINY / SUMMON LUCK ADMIN ABUSE LIVE!" or "ADMIN ABUSE ACTIVE!",
            color = isShinyOrSummon and 16766720 or 15844367,
            description = table.concat(active, "\n"),
            fields = {
                { name = "Detected By", value = PoloskaWH.formatPlayerName(), inline = false },
                { name = "Action", value = actionText, inline = false },
            },
            footer = { text = "PoloskaHub" },
        }
        local pingOut = (type(abusePing) == "string" and abusePing ~= "") and abusePing or nil
        task.delay(0.1 + math.random() * 2.4, function()
            if alive then
                sendDiscordWebhook(abuseEmbed, pingOut, abuseAllowed)
            end
        end)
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
                local annEmbed = {
                    title = isGift and "ADMIN GIFT RECEIVED!" or "ADMIN ANNOUNCEMENT",
                    color = isGift and 0x57F287 or 16755200,
                    description = msg .. author,
                    fields = {
                        { name = "Player", value = PoloskaWH.formatPlayerName(), inline = false },
                    },
                    footer = { text = "PoloskaHub" },
                }
                task.delay(0.1 + math.random() * 2.4, function()
                    if alive then
                        sendDiscordWebhook(annEmbed)
                    end
                end)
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

    local prof = nil
    local profWaitEnd = os.clock() + 5.0
    while alive and not prof and os.clock() < profWaitEnd do
        prof = getLocalProfile()
        if not prof then
            task.wait(0.25)
        end
    end
    if prof then
        local okR, rList = pcall(function() return prof:GetField("RedeemedCodes") end)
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
        if not LocalPlayer:GetAttribute("CodeRedeemCooldown") then
            local okFire = pcall(function()
                uiComm:FireServer("Codes/RedeemCode", code)
            end)
            if okFire then
                triedSet[string.lower(code)] = true
            end
        end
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

-- ============================================================================
-- 1D. AUTO CLAIM ALL REWARDS (QUESTS + JJK BOARD + BP + EVENT BP + CVS)
-- ============================================================================
local lastAutoClaimAt = 0
local autoClaimRunning = false
local matchBpUnsupported = false
local matchBpUnchangedCount = 0

local function invokeWithTimeout(rf, timeoutSec, ...)
    if not (rf and rf:IsA("RemoteFunction")) then
        return false, nil
    end
    local args = table.pack(...)
    local done = false
    local okCall = false
    local resCall = nil
    task.spawn(function()
        local ok, res = pcall(function()
            return rf:InvokeServer(table.unpack(args, 1, args.n))
        end)
        okCall = ok
        resCall = res
        done = true
    end)
    local deadline = os.clock() + (tonumber(timeoutSec) or 5.0)
    while alive and (not done) and os.clock() < deadline do
        task.wait(0.05)
    end
    if not done then
        return false, nil
    end
    return okCall, resCall
end

local function autoClaimAllRewards(context)
    if not CONFIG.AutoClaim then return end
    if not alive then return end
    local ctx = tostring(context or "lobby")
    local now = os.clock()
    if ctx == "match" and (now - lastAutoClaimAt) < 45.0 then
        return
    end
    if autoClaimRunning then
        return
    end
    autoClaimRunning = true
    lastAutoClaimAt = now

    local okMain, errMain = pcall(function()
        local prof = getLocalProfile()
        if (not prof) and ctx ~= "match" then
            local profWaitEnd = os.clock() + 3.0
            while alive and (not prof) and os.clock() < profWaitEnd do
                task.wait(0.25)
                prof = getLocalProfile()
            end
        end
        if not prof then return end

        local events = ReplicatedStorage:FindFirstChild("Events")
        local libs = ReplicatedStorage:FindFirstChild("Libs")
        local claimedQuests = 0
        local claimedJjk = 0
        local claimedBp = 0
        local claimedEbp = 0
        local claimedCvs = 0

        -- Step A: Claim All Regular Quests (up to 3 passes so chained/milestone quests also claim)
        pcall(function()
            local questsRemote = events and events:FindFirstChild("Quests")
            local regApi = safeRequire(libs and libs:FindFirstChild("RegistryAPI"))
            local regQuests = type(regApi) == "table" and type(regApi.registry) == "table" and regApi.registry.Quests or nil
            if questsRemote and questsRemote:IsA("RemoteFunction") and type(regQuests) == "table" then
                for pass = 1, 3 do
                    if not alive then break end
                    local okQ, qField = pcall(function() return prof:GetField("Quests") end)
                    local active = (okQ and type(qField) == "table" and type(qField.ActiveQuests) == "table") and qField.ActiveQuests or nil
                    if not active then break end

                    local ready = {}
                    for qName, pts in pairs(active) do
                        local qEntry = regQuests[qName]
                        local cfg = type(qEntry) == "table" and qEntry.configuration or nil
                        if type(cfg) == "table" then
                            local needed = math.max(tonumber(cfg.PointsNeeded) or 1, 0)
                            if (tonumber(pts) or 0) >= needed then
                                table.insert(ready, qName)
                            end
                        end
                    end
                    if #ready == 0 then break end

                    local passClaimed = 0
                    for _, qName in ipairs(ready) do
                        if not alive then break end
                        local okInv, res = invokeWithTimeout(questsRemote, 5.0, "ClaimQuest", qName)
                        if okInv and type(res) == "table" and res.Result == true then
                            claimedQuests = claimedQuests + 1
                            passClaimed = passClaimed + 1
                        end
                        task.wait(0.08)
                    end
                    if passClaimed == 0 then break end
                    if pass < 3 then
                        task.wait(0.35)
                    end
                end
            end
        end)

        -- Step B: Claim All JJK Event Quest Board (runs BEFORE Event BP so newly earned EventXP levels Event BP!)
        pcall(function()
            local jjkBoardRemote = events and events:FindFirstChild("JJKQuestBoard")
            local jjkQuestsMod = safeRequire(libs and libs:FindFirstChild("JJKQuests"))
            if jjkBoardRemote and jjkBoardRemote:IsA("RemoteFunction") and type(jjkQuestsMod) == "table" and type(jjkQuestsMod.QUESTS) == "table" then
                local okClk, day, week = pcall(jjkQuestsMod.clock)
                local okQ, qField = pcall(function() return prof:GetField("Quests") end)
                local rawBoard = (okQ and type(qField) == "table") and qField.JJKBoard or nil
                local okNorm, board = false, nil
                if okClk and type(jjkQuestsMod.normalize) == "function" then
                    okNorm, board = pcall(jjkQuestsMod.normalize, rawBoard, day, week)
                end
                if okNorm and type(board) == "table" and type(jjkQuestsMod.progress) == "function" then
                    local qList = {}
                    if #jjkQuestsMod.QUESTS > 0 then
                        for _, q in ipairs(jjkQuestsMod.QUESTS) do
                            table.insert(qList, q)
                        end
                    else
                        for _, q in pairs(jjkQuestsMod.QUESTS) do
                            table.insert(qList, q)
                        end
                    end
                    for _, q in ipairs(qList) do
                        if not alive then break end
                        if type(q) == "table" and q.id ~= nil then
                            local okPr, prog = pcall(jjkQuestsMod.progress, q, board)
                            if okPr and type(prog) == "table" and prog.ready == true then
                                local okInv, res = invokeWithTimeout(jjkBoardRemote, 5.0, "Claim", q.id)
                                if okInv and type(res) == "table" and res.Result == true then
                                    claimedJjk = claimedJjk + 1
                                end
                                task.wait(0.08)
                            end
                        end
                    end
                end
                if claimedJjk > 0 then
                    task.wait(0.45)
                end
            end
        end)

        -- Step C & D: Claim All Regular Battlepass & Event Battlepass
        pcall(function()
            local uiComm = events and events:FindFirstChild("UiCommunication")
            local regFolder = ReplicatedStorage:FindFirstChild("Registry")
            local function countBpReady(fieldName, cfgName, checkSameName)
                local okRaw, raw = pcall(function() return prof:GetField(fieldName) end)
                if not (okRaw and type(raw) == "table") then return 0 end
                local cfg = safeRequire(regFolder and regFolder:FindFirstChild(cfgName))
                if checkSameName and type(cfg) == "table" and cfg.BattlepassName ~= nil and raw.BattlepassName ~= cfg.BattlepassName then
                    return 0
                end
                local maxLv = (type(cfg) == "table" and type(cfg.LevelData) == "table" and #cfg.LevelData > 0) and #cfg.LevelData or 999
                local lv = math.clamp(tonumber(raw.Level) or 0, 0, maxLv)
                local freeR = math.max(0, lv - (tonumber(raw.ClaimedFree) or 0))
                local premR = (raw.HasPremium == true) and math.max(0, lv - (tonumber(raw.ClaimedPremium) or 0)) or 0
                return freeR + premR
            end

            if uiComm and uiComm:IsA("RemoteEvent") and (ctx ~= "match" or not matchBpUnsupported) then
                local bpReady = countBpReady("BattlepassData", "BattlePassData", false)
                if bpReady > 0 then
                    pcall(function() uiComm:FireServer("Battlepass/ClaimRewards") end)
                    claimedBp = bpReady
                    task.wait(0.25)
                end
                local ebpReady = countBpReady("EventBattlepassData", "EventBattlePassData", true)
                if ebpReady > 0 then
                    pcall(function() uiComm:FireServer("Battlepass/ClaimEventRewards") end)
                    claimedEbp = ebpReady
                    task.wait(0.25)
                end
                if ctx == "match" and (bpReady > 0 or ebpReady > 0) then
                    task.wait(0.8)
                    local bpAfter = countBpReady("BattlepassData", "BattlePassData", false)
                    local ebpAfter = countBpReady("EventBattlepassData", "EventBattlePassData", true)
                    local decreased = (bpReady > 0 and bpAfter < bpReady) or (ebpReady > 0 and ebpAfter < ebpReady)
                    if decreased then
                        matchBpUnchangedCount = 0
                        claimedBp = math.max(0, bpReady - bpAfter)
                        claimedEbp = math.max(0, ebpReady - ebpAfter)
                    else
                        matchBpUnchangedCount = matchBpUnchangedCount + 1
                        claimedBp = 0
                        claimedEbp = 0
                        if matchBpUnchangedCount >= 2 then
                            matchBpUnsupported = true
                        end
                    end
                end
            end
        end)

        -- Step E: Bonus — Claim All Curses vs Sorcerers Event Rewards (Lobby only)
        if ctx ~= "match" then
            pcall(function()
                local cvsFolder = ReplicatedStorage:FindFirstChild("CursesVsSorcerers")
                local cvsRemotes = cvsFolder and cvsFolder:FindFirstChild("Remotes")
                local cvsReq = cvsRemotes and cvsRemotes:FindFirstChild("Request")
                local cvsCfg = safeRequire(cvsFolder and cvsFolder:FindFirstChild("Config"))
                local cvsLogic = safeRequire(cvsFolder and cvsFolder:FindFirstChild("Logic"))
                if cvsReq and cvsReq:IsA("RemoteFunction") and type(cvsCfg) == "table" and type(cvsLogic) == "table" then
                    local okSnap, snap = invokeWithTimeout(cvsReq, 5.0, "snapshot")
                    if okSnap and type(snap) == "table" then
                        local snapData = (type(snap.snapshot) == "table" and snap.snapshot)
                            or (type(snap.data) == "table" and snap.data)
                            or snap
                        local team = snapData.team or snapData.myTeam or snap.team or snap.myTeam
                        local totals = (type(snapData.totals) == "table" and snapData.totals)
                            or (type(snap.totals) == "table" and snap.totals)
                            or nil
                        local teamTotal = (type(totals) == "table" and team ~= nil and tonumber(totals[team])) or 0
                        local myPoints = tonumber(snapData.points or snapData.myPoints or snap.points or snap.myPoints) or 0
                        local claimedTbl = (type(snapData.claimed) == "table" and snapData.claimed)
                            or (type(snap.claimed) == "table" and snap.claimed)
                            or {}
                        local phase = snapData.phase or snap.phase or "scoring"

                        local claimableCount = 0
                        if type(cvsLogic.claimableKeys) == "function" then
                            local okKeys, keys = pcall(cvsLogic.claimableKeys, cvsCfg, teamTotal, myPoints, claimedTbl, phase)
                            if okKeys and type(keys) == "table" then
                                for _ in pairs(keys) do
                                    claimableCount = claimableCount + 1
                                end
                            end
                        end

                        if claimableCount > 0 or phase == "claims" then
                            local okClaim, res = invokeWithTimeout(cvsReq, 5.0, "claim", "all")
                            if okClaim and type(res) == "table" and (res.ok == true or res.Result == true) then
                                local resClaimed = (type(res.claimed) == "table" and res.claimed)
                                    or (type(res.snapshot) == "table" and type(res.snapshot.claimed) == "table" and res.snapshot.claimed)
                                    or nil
                                if tonumber(res.claimedCount) then
                                    claimedCvs = tonumber(res.claimedCount)
                                elseif tonumber(res.count) then
                                    claimedCvs = tonumber(res.count)
                                elseif type(res.newlyClaimed) == "table" then
                                    for _ in pairs(res.newlyClaimed) do claimedCvs = claimedCvs + 1 end
                                elseif type(res.claimedKeys) == "table" then
                                    for _ in pairs(res.claimedKeys) do claimedCvs = claimedCvs + 1 end
                                elseif resClaimed then
                                    local oldSet = {}
                                    for k, v in pairs(claimedTbl) do
                                        if type(k) == "number" and type(v) == "string" then
                                            oldSet[v] = true
                                        elseif v then
                                            oldSet[k] = true
                                        end
                                    end
                                    for k, v in pairs(resClaimed) do
                                        if type(k) == "number" and type(v) == "string" then
                                            if not oldSet[v] then claimedCvs = claimedCvs + 1 end
                                        elseif v and not oldSet[k] then
                                            claimedCvs = claimedCvs + 1
                                        end
                                    end
                                elseif type(res.rewards) == "table" then
                                    for _ in pairs(res.rewards) do claimedCvs = claimedCvs + 1 end
                                elseif claimableCount > 0 then
                                    claimedCvs = claimableCount
                                end
                            end
                        end
                    end
                end
            end)
        end

        local parts = {}
        if claimedQuests > 0 then table.insert(parts, "Quests=" .. tostring(claimedQuests)) end
        if claimedJjk > 0 then table.insert(parts, "JJKBoard=" .. tostring(claimedJjk)) end
        if claimedBp > 0 then table.insert(parts, "BP=" .. tostring(claimedBp)) end
        if claimedEbp > 0 then table.insert(parts, "EventBP=" .. tostring(claimedEbp)) end
        if claimedCvs > 0 then table.insert(parts, "CvS=" .. tostring(claimedCvs)) end
        if #parts > 0 then
            logLine(string.format("AutoClaim [%s]: %s", ctx, table.concat(parts, ", ")))
        end
    end)

    autoClaimRunning = false
    if not okMain then
        logLine("AutoClaim [" .. ctx .. "] error: " .. tostring(errMain))
    end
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
                    task.defer(pcall, inst.Destroy, inst)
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
    -- Core gameplay automation (AutoChaos MUST stay false so W1 opens cleanly in 2x; Gearbox owns W12+ Chaos!)
    -- AutoReplay & AutoNext MUST be false so OUR script sends the Discord webhook synchronously BEFORE voting Restart!
    AutoSpeed2x = false,
    ChaosMode = false,
    AutoChaos = false,
    ChaosEnemyCap = 100,
    AutoReplay = false,
    AutoNext = false,
    AutoSkip = true,
    AutoSkipBeforeChaos = true,
    AutoStart = true,
    SkipEndRewards = true,
    AutoAbilityOnPlace = false, -- Managed per-unit so Jogo (+30% enemy speed!) & Geto (Uzumaki spirit-wipe!) NEVER auto-fire!
    AutoUpgradeOnPlace = false, -- Prevents game auto-upgrade from draining Yen away from Gojo/Hybrid priority holds!
    AutoSellFarmsLastWave = false, -- Managed explicitly by our farm sell wave logic!
    ConfirmSell = false,
    SelectOnPlace = false,

    -- All Minimal Graphics / Performance / Clean / Optimization flags
    LowGFX = true,
    DisableAnimatedGradients = true,
    ReduceMapShadows = true,
    ReduceMapLights = true,
    ReduceMapEffects = true,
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
    DisableOwnSummonEffects = true,
    DisableOtherSummonEffects = true,
}

local function applyGameSettings(isMatch)
    local libs = ReplicatedStorage:WaitForChild("Libs", 20)
    local events = ReplicatedStorage:WaitForChild("Events", 20)
    if not (libs and events) then return false end

    local settingsEvent = events:WaitForChild("SettingsEvent", 15)
    if not settingsEvent then return false end

    -- Load existing profile settings ONLY after Preloader readiness on identity 2 (prevents permanent ClientSettingsLoader u3 error latch!)
    local prof = getLocalProfile()
    if isMatch or isProfileBootReady() then
        local loader = safeRequire(libs:FindFirstChild("ClientSettingsLoader"))
        if loader and type(loader.Load) == "function" then
            callIdentity2(loader.Load)
        end
    end

    local clientSettings = safeRequire(libs:FindFirstChild("ClientSettings"))
    local runtimeState = safeRequire(libs:FindFirstChild("RuntimeState"))

    local payload = {}
    if type(clientSettings) == "table" then
        for k, v in pairs(clientSettings) do
            payload[k] = v
        end
    elseif prof then
        local okSt, stTbl = pcall(function() return prof:GetField("Settings") end)
        if okSt and type(stTbl) == "table" then
            for k, v in pairs(stTbl) do
                payload[k] = v
            end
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

    -- Keep AutoChaos = false everywhere (Lobby & Match) and ChaosMode = false in Lobby!
    -- In Match: Hard (<=35W) runs pure Chaos(100) right from W0/W1 (unless env.chaosStartWave overrides); Extreme (100W) opens safe 2x W1-W11!
    local wantInitialChaos = false
    if isMatch then
        local gameStore = safeRequire(ReplicatedStorage:FindFirstChild("GameStore"))
        local okW, curW = pcall(function() return gameStore and gameStore.get("CurrentWave") end)
        local wNow = (okW and tonumber(curW)) or 0
        local attrDiff = ReplicatedStorage:GetAttribute("CullingGames")
        local diffNow = (type(attrDiff) == "string" and attrDiff ~= "") and attrDiff or CONFIG.Difficulty
        local mwNow = (diffNow == "Hard") and 35 or ((diffNow == "Medium") and 25 or ((diffNow == "Easy") and 20 or 100))
        if gameStore and type(gameStore.get) == "function" then
            local okM, gm = pcall(gameStore.get, "MaxWaves")
            if okM and tonumber(gm) and tonumber(gm) >= 10 then
                mwNow = tonumber(gm)
            end
        end
        local effStart = tonumber(env.chaosStartWave) or ((mwNow <= 35) and 1 or CONFIG.ChaosStartWave)
        wantInitialChaos = (effStart <= 1) or (wNow >= effStart)
    end
    payload.ChaosMode = wantInitialChaos
    payload.AutoChaos = false
    payload.AutoNext = false
    if type(clientSettings) == "table" then
        clientSettings.ChaosMode = wantInitialChaos
        clientSettings.AutoChaos = false
        clientSettings.AutoNext = false
    end
    if type(runtimeState) == "table" and type(runtimeState.ClientSettings) == "table" then
        runtimeState.ClientSettings.ChaosMode = wantInitialChaos
        runtimeState.ClientSettings.AutoChaos = false
        runtimeState.ClientSettings.AutoNext = false
    end

    local speedReq = isMatch and events:FindFirstChild("GameSpeedRequest") or nil
    if isMatch and wantInitialChaos and speedReq then
        local gameStore = safeRequire(ReplicatedStorage:FindFirstChild("GameStore"))
        if gameStore and type(gameStore.get) == "function" then
            local okSpd, spd = pcall(gameStore.get, "GameSpeed")
            if okSpd and tonumber(spd) and tonumber(spd) > 1 then
                pcall(function() speedReq:FireServer(1) end)
                task.wait(0.08)
            end
        end
    end

    -- Preserve any active rollback Keybinds poison & fire merged settings table to server FIRST so ChaosMode settles before GameSpeedRequest(2)!
    preserveRollbackKeybinds(payload, prof)
    local okFire = true
    if isMatch or not hasActiveRollbackPoison(prof) then
        okFire = pcall(function()
            settingsEvent:FireServer(payload)
        end)
    end

    if isMatch and (not wantInitialChaos) and speedReq then
        task.delay(0.15, function()
            if alive and speedReq then
                pcall(function() speedReq:FireServer(2) end)
            end
        end)
    end

    -- Trigger live RuntimeState.GraphicsEditor + MapRenderOptimization + UIMotion immediately
    if type(runtimeState) == "table" and runtimeState.GraphicsEditor then
        local ge = runtimeState.GraphicsEditor
        for _, opt in ipairs({ "CastShadow", "Lighting", "PostProcessing", "TextureAppearance" }) do
            pcall(function() ge:SetGraphic(opt, false) end)
        end
    end
    local mapOpt = safeRequire(libs:FindFirstChild("MapRenderOptimization"))
    if type(mapOpt) == "table" and type(mapOpt.apply) == "function" then
        pcall(mapOpt.apply, (type(clientSettings) == "table") and clientSettings or payload)
    end
    local uiMotion = safeRequire(libs:FindFirstChild("UIMotion"))
    if type(uiMotion) == "table" and type(uiMotion.SetAnimatedGradientsDisabled) == "function" then
        pcall(function() uiMotion:SetAnimatedGradientsDisabled(true) end)
    end
    pcall(function() LocalPlayer:SetAttribute("DisableAnimatedGradients", true) end)

    -- Set Roblox engine graphics quality to lowest
    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
    end)

    logLine("Settings applied (AutoChaos=OFF, AutoReplay/AutoNext=OFF, AutoUpgradeOnPlace=OFF, MinGFX)")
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
--   4) Pulse Set3dRenderingEnabled(true) for ~10 frames every ~8s so Roblox flushes deferred GPU/geometry GC!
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

local function stripGuiViewport(inst)
    if inst and inst:IsA("ViewportFrame") then
        inst.Visible = false
    end
end

-- Ghost-Shell Enemy Stripper (0 triangles, 0 bone skinning, 0 billboards, ZERO BridgeNet/VFX errors!):
-- Verified against EnemyClient.Movement, EnemyClient.HealthDisplay (NPCOverhead.HP), BattlepassEXPIndicator (Torso) & Kurourushi targeting:
-- keeping invisible HumanoidRootPart + Torso + disabled NPCOverhead preserves 100% BridgeNet packet execution while killing 100% of Chaos enemy CPU/GPU load!
local function stripEnemyModelToGhostShell(model)
    if not (model and model.Parent) then return end
    local hrp = model:FindFirstChild("HumanoidRootPart")
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("Animator") then
            pcall(function()
                for _, tr in ipairs(d:GetPlayingAnimationTracks()) do
                    pcall(tr.Stop, tr, 0)
                end
            end)
            pcall(_destroy, d)
        elseif d.Name == "NPCOverhead" and d:IsA("BillboardGui") then
            pcall(function()
                if hrp and d.Parent ~= hrp then
                    d.Adornee = hrp
                    d.Parent = hrp
                end
                d.Enabled = false
            end)
        end
    end
    for _, ch in ipairs(model:GetChildren()) do
        if (ch.Name == "HumanoidRootPart" or ch.Name == "Torso" or ch.Name == "UpperTorso") and ch:IsA("BasePart") then
            pcall(function()
                ch.Transparency = 1
                ch.CastShadow = false
                ch.CanCollide = false
                ch.CanTouch = false
                ch.CanQuery = false
                if ch:IsA("MeshPart") then
                    ch.TextureID = ""
                end
            end)
            for _, sub in ipairs(ch:GetChildren()) do
                if sub.Name == "NPCOverhead" and sub:IsA("BillboardGui") then
                    pcall(function() sub.Enabled = false end)
                elseif not sub:IsA("WeldConstraint") and not sub:IsA("Motor6D") then
                    pcall(_destroy, sub)
                end
            end
        elseif ch.Name ~= "AnimationController" then
            pcall(_destroy, ch)
        end
    end
end

local function stripUnitVisualModel(model)
    if not (model and model.Parent) then return end
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("Animator") then
            pcall(function()
                for _, tr in ipairs(d:GetPlayingAnimationTracks()) do
                    pcall(tr.Stop, tr, 0)
                end
            end)
            pcall(_destroy, d)
        elseif d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") or d:IsA("Fire") or d:IsA("Smoke")
            or d:IsA("Sparkles") or d:IsA("Highlight") or d:IsA("PointLight") or d:IsA("SpotLight")
            or d:IsA("SurfaceLight") or d:IsA("Decal") or d:IsA("Texture") or d:IsA("SurfaceAppearance")
            or d:IsA("BillboardGui") or d:IsA("SurfaceGui") or d:IsA("Accessory") or d:IsA("Clothing") then
            pcall(_destroy, d)
        elseif d:IsA("BasePart") then
            pcall(function()
                d.Transparency = 1
                d.CastShadow = false
                d.CanCollide = false
                d.CanTouch = false
                d.CanQuery = false
            end)
        end
    end
end

local ultraFpsStarted = false
local function startUltraFpsBoost()
    if ultraFpsStarted or not (CONFIG.FpsBoost or CONFIG.LowRamMode) then return end
    ultraFpsStarted = true

    pcall(function() ReplicatedStorage:SetAttribute("AssetWarmupOff", true) end)
    pcall(function()
        local rend = settings().Rendering
        rend.QualityLevel = Enum.QualityLevel.Level01
        rend.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01
        rend.EagerBulkExecution = false
    end)
    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.FogStart = 9e9
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
        for _, ch in ipairs(Lighting:GetChildren()) do
            if ch:IsA("PostEffect") then
                ch.Enabled = false
            elseif ch:IsA("Atmosphere") then
                ch.Density = 0
            elseif ch:IsA("Sky") or ch:IsA("Clouds") then
                pcall(_destroy, ch)
            end
        end
        if type(_sethidden) == "function" then
            pcall(_sethidden, Lighting, "Technology", Enum.Technology.Compatibility)
        end
    end)

    -- Match-only aggressive visual/CPU stripping (NEVER touches Lobby JJKEventArea/EventPods!)
    if game.PlaceId ~= MATCH_PLACE_ID then return end

    -- 0) Disable Anime Reborn's built-in 14-minute AFKRejoin (prevents forced AutoPlayPersistence rejoin!)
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
                        return true
                    end
                end
                return false
            end)
            if okOff and done then break end
            task.wait(2.0)
        end
    end)

    -- 1) PlacementCheck-safe Map visual hide + Debris/Terrain clear:
    --    Workspace.Map BaseParts keep CanQuery/CanCollide intact (so PlacementCheck.check() matches server 100%)
    --    while Transparency = 1 removes 100% of GPU draw calls!
    if CONFIG.HideMap then
        task.spawn(function()
            pcall(function()
                local ter = workspace:FindFirstChildOfClass("Terrain")
                if ter then ter:Clear() end
            end)
            for _, topName in ipairs({ "Debris", "ArrowPath", "IC_WeatherFX", "RangeIndicators", "Visualize", "BindingVowsTrainArrows", "SecretTrailNPCs" }) do
                local f = workspace:FindFirstChild(topName)
                if f then
                    for _, ch in ipairs(f:GetChildren()) do
                        pcall(_destroy, ch)
                    end
                end
            end
            local mapFolder = workspace:FindFirstChild("Map")
            if mapFolder then
                local list = mapFolder:GetDescendants()
                for i = 1, #list do
                    if not alive then break end
                    local d = list[i]
                    if d and d.Parent then
                        if d:IsA("BasePart") then
                            pcall(function()
                                d.Transparency = 1
                                d.CastShadow = false
                                d.Material = Enum.Material.SmoothPlastic
                                d.Reflectance = 0
                            end)
                        elseif d:IsA("Decal") or d:IsA("Texture") or d:IsA("SurfaceAppearance")
                            or d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail")
                            or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles")
                            or d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then
                            pcall(_destroy, d)
                        end
                    end
                    if (i % 400) == 0 then task.wait() end
                end
            end
        end)
    end

    -- 2) Ghost-Shell Enemy Stripper on NPC_Client_Models & AllyNPC_Client_Models
    if CONFIG.HideEnemies then
        local function hookEnemyFolder(folderName)
            local function attach(folder)
                for _, ch in ipairs(folder:GetChildren()) do
                    task.defer(stripEnemyModelToGhostShell, ch)
                end
                trackConn(folder.ChildAdded:Connect(function(ch)
                    task.delay(0.06, function()
                        if alive and (CONFIG.HideEnemies or CONFIG.FpsBoost) then
                            stripEnemyModelToGhostShell(ch)
                        end
                    end)
                end))
            end
            local existing = workspace:FindFirstChild(folderName)
            if existing then
                attach(existing)
            else
                task.spawn(function()
                    local f = workspace:WaitForChild(folderName, 15)
                    if alive and f then attach(f) end
                end)
            end
        end
        hookEnemyFolder("NPC_Client_Models")
        hookEnemyFolder("AllyNPC_Client_Models")
    end

    -- 3) UnitVisuals stripper (NEVER touches UnitsPlaced server data/attributes!)
    if CONFIG.HideUnitVisuals then
        local function attachUnitVis(folder)
            for _, ch in ipairs(folder:GetChildren()) do
                task.defer(stripUnitVisualModel, ch)
            end
            trackConn(folder.ChildAdded:Connect(function(ch)
                task.delay(0.12, function()
                    if alive and CONFIG.HideUnitVisuals then
                        stripUnitVisualModel(ch)
                    end
                end)
            end))
        end
        local uv = workspace:FindFirstChild("UnitVisuals")
        if uv then
            attachUnitVis(uv)
        else
            task.spawn(function()
                local f = workspace:WaitForChild("UnitVisuals", 15)
                if alive and f then attachUnitVis(f) end
            end)
        end
    end

    -- 4) Instant VFX / Effects / DamageNumbers / UnitsPlaced sound+particle / Unused Match ScreenGui killer
    --    Never touches Workspace.Temp; hides DamagePart in Effects instead of Destroy so MoneyEffect.Money's 0.2s/0.5s tween timers never error!
    local function cleanVfxChild(ch)
        if not (ch and ch.Parent) then return end
        if ch.Name == "DamagePart" then
            pcall(function()
                if ch:IsA("BasePart") then ch.Transparency = 1 end
                local bg = ch:FindFirstChild("BG")
                if bg and bg:IsA("BillboardGui") then bg.Enabled = false end
            end)
        else
            pcall(_destroy, ch)
        end
    end
    for _, vfxName in ipairs({ "Effects", "Debris", "Visualize", "RangeIndicators" }) do
        local f = workspace:FindFirstChild(vfxName)
        if f then
            for _, ch in ipairs(f:GetChildren()) do cleanVfxChild(ch) end
            trackConn(f.ChildAdded:Connect(function(ch)
                task.defer(cleanVfxChild, ch)
            end))
        end
    end
    local function quietPlacedInst(d)
        if not (d and d.Parent) then return end
        local cls = d.ClassName
        if cls == "ParticleEmitter" or cls == "Beam" or cls == "Trail"
            or cls == "Fire" or cls == "Smoke" or cls == "Sparkles"
            or cls == "PointLight" or cls == "SpotLight" or cls == "SurfaceLight" then
            pcall(function() d.Enabled = false end)
        elseif cls == "Sound" then
            pcall(function() d.Volume = 0; d.Playing = false end)
        elseif d:IsA("BasePart") then
            pcall(function() d.CastShadow = false end)
        end
    end
    local upFolder = workspace:FindFirstChild("UnitsPlaced")
    if upFolder then
        for _, d in ipairs(upFolder:GetDescendants()) do quietPlacedInst(d) end
        trackConn(upFolder.ChildAdded:Connect(function(ch)
            task.delay(0.08, function()
                if alive and ch and ch.Parent then
                    for _, d in ipairs(ch:GetDescendants()) do quietPlacedInst(d) end
                end
            end)
        end))
    end
    local pguiMatch = LocalPlayer:FindFirstChild("PlayerGui")
    if pguiMatch then
        -- Disable 15.4k+ unused background ScreenGuis in Match (prevents ItemsUI.Grid layout re-entrancy & UI CPU spikes; keeps Main/Waves/MatchHud/EndScreen intact!)
        for _, unusedGuiName in ipairs({ "AutoPlay", "LobbyGUI", "PlayMenu", "BindingVows", "SukunaOfferings" }) do
            local g = pguiMatch:FindFirstChild(unusedGuiName)
            if g and g:IsA("ScreenGui") then
                pcall(function() g.Enabled = false end)
            end
        end
    end
    local dmgNums = workspace:FindFirstChild("DamageNumbers")
    if dmgNums then
        for _, ch in ipairs(dmgNums:GetDescendants()) do
            if ch:IsA("BillboardGui") then pcall(function() ch.Enabled = false end) end
        end
        trackConn(dmgNums.DescendantAdded:Connect(function(ch)
            if ch:IsA("BillboardGui") then pcall(function() ch.Enabled = false end) end
        end))
    end

    -- 5) Disable purely-decorative client FX LocalScripts (NEVER touches CullingGames, CullingEnemyMotion, ClientUnitHandler, or MatchHud!)
    task.spawn(function()
        task.wait(1.5)
        local fxScriptNames = {
            SoulMovesFX = true, SoulPassiveFX = true, KaijuPassivesFX = true,
            KaijuCorpsFX = true, BeastFX = true, BaraFX = true,
            Kaiju10FX = true, MinatoPassivesFX = true, TitanSteamBudget = true, CidAtomic = true,
        }
        local ps = LocalPlayer:FindFirstChild("PlayerScripts")
        if ps then
            for _, d in ipairs(ps:GetDescendants()) do
                if d:IsA("LocalScript") and fxScriptNames[d.Name] then
                    pcall(function() d.Disabled = true end)
                end
            end
        end
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        local lgs = pg and pg:FindFirstChild("LocalGUIServices")
        if lgs then
            for _, d in ipairs(lgs:GetDescendants()) do
                if d:IsA("LocalScript") and fxScriptNames[d.Name] then
                    pcall(function() d.Disabled = true end)
                end
            end
        end
    end)
end

local function startLowRamGuard()
    if lowRamStarted or not CONFIG.LowRamMode then return end
    lowRamStarted = true

    if not ultraFpsStarted then
        pcall(function() ReplicatedStorage:SetAttribute("AssetWarmupOff", true) end)
        pcall(function()
            local rend = settings().Rendering
            rend.QualityLevel = Enum.QualityLevel.Level01
            rend.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01
            rend.EagerBulkExecution = false
        end)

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
                    pcall(_destroy, ch)
                end
            end
        end)
    end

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
        for _, d in ipairs(SoundService:GetDescendants()) do
            if d:IsA("Sound") then
                d.Volume = 0
                pcall(d.Stop, d)
            end
        end
    end)

    -- Live lightweight strippers for newly spawned enemies/VFX/summon ViewportFrames (O(1) ClassName fast-filter)
    trackConn(Workspace.DescendantAdded:Connect(function(inst)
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
        task_spawn(function()
            for _, d in ipairs(pgui:GetDescendants()) do
                if not alive then break end
                pcall(stripGuiViewport, d)
            end
        end)
    end

    -- Skip redundant full Workspace sweep when startUltraFpsBoost already stripped Match folders
    if not (ultraFpsStarted and game.PlaceId == MATCH_PLACE_ID) then
        task_spawn(function()
            local list = Workspace:GetDescendants()
            for i = 1, #list do
                if not alive then break end
                pcall(stripWorkspaceVisual, list[i])
                if (i % 400) == 0 then
                    task_wait()
                end
            end
        end)
    end
end

local function setBlackoutVisible(show)
    if show then
        if not (blackoutGui and blackoutGui.Parent) then
            local pgui = LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)
            if pgui then
                local bg = Instance_new("ScreenGui")
                bg.Name = "CGExtremeBlackout"
                bg.ResetOnSpawn = false
                bg.IgnoreGuiInset = true
                bg.DisplayOrder = 9998
                bg:SetAttribute("_AR_PROTECTED_GUI", true)
                bg.Parent = pgui

                local f = Instance_new("Frame")
                f.Name = "Cover"
                f.Size = UDim2_fromScale(1, 1)
                f.Position = UDim2_fromScale(0, 0)
                f.BackgroundColor3 = Color3_fromRGB(10, 12, 18)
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
-- 3. UNIFIED MIDNIGHT SLATE DRAGGABLE HUD (PAUSE / 3D RENDER / HIDE / HOTKEYS)
-- ============================================================================
local function attachDrag(handle, target)
    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startPos = nil

    trackConn(handle.InputBegan:Connect(function(inp)
        local ut = inp.UserInputType
        if ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Touch then
            dragging = true
            dragStart = inp.Position
            startPos = target.Position
            inp.Changed:Connect(function()
                if inp.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end))

    trackConn(handle.InputChanged:Connect(function(inp)
        local ut = inp.UserInputType
        if ut == Enum.UserInputType.MouseMovement or ut == Enum.UserInputType.Touch then
            dragInput = inp
        end
    end))

    trackConn(UserInputService.InputChanged:Connect(function(inp)
        if dragging and inp == dragInput and dragStart and startPos then
            local delta = inp.Position - dragStart
            target.Position = UDim2_new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end))
end

local function buildHud(modeLabel)
    local parentGui = nil
    if type(_gethui) == "function" then
        local okH, h = pcall(_gethui)
        if okH and h then parentGui = h end
    end
    if not parentGui then
        pcall(function() parentGui = CoreGui end)
    end
    if not parentGui then
        parentGui = LocalPlayer:WaitForChild("PlayerGui", 10)
    end
    if not parentGui then return end

    local old = parentGui:FindFirstChild("CGExtremeAutoHUD")
    if old then pcall(_destroy, old) end

    local sg = Instance_new("ScreenGui")
    sg.Name = "CGExtremeAutoHUD"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 10000
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg:SetAttribute("_AR_PROTECTED_GUI", true)
    sg.Parent = parentGui
    hudGui = sg

    local isLobbyHud = (modeLabel == "LOBBY")
    local FULL_W = 248
    local FULL_H = isLobbyHud and 172 or 142

    local main = Instance_new("Frame")
    main.Name = "Panel"
    main.Size = UDim2_fromOffset(FULL_W, FULL_H)
    main.Position = UDim2_new(1, -262, 0, 56)
    main.BackgroundColor3 = Color3_fromRGB(13, 16, 24)
    main.BackgroundTransparency = 0.04
    main.BorderSizePixel = 0
    main.ClipsDescendants = true
    main.Active = true
    main.Parent = sg

    local corner = Instance_new("UICorner")
    corner.CornerRadius = UDim_new(0, 10)
    corner.Parent = main

    local stroke = Instance_new("UIStroke")
    stroke.Color = Color3_fromRGB(168, 85, 247)
    stroke.Thickness = 1.3
    stroke.Parent = main

    local header = Instance_new("Frame")
    header.Name = "Header"
    header.Size = UDim2_new(1, 0, 0, 28)
    header.BackgroundColor3 = Color3_fromRGB(20, 25, 38)
    header.BorderSizePixel = 0
    header.Active = true
    header.Parent = main
    local hCorner = Instance_new("UICorner")
    hCorner.CornerRadius = UDim_new(0, 10)
    hCorner.Parent = header

    local title = Instance_new("TextLabel")
    title.Size = UDim2_new(1, -16, 1, 0)
    title.Position = UDim2_fromOffset(10, 0)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 11
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = Color3_fromRGB(241, 245, 249)
    title.Text = "CG " .. string_upper(CONFIG.Difficulty) .. " v3.0 [" .. modeLabel .. "]"
    title.Parent = header

    attachDrag(header, main)

    local statsLbl = Instance_new("TextLabel")
    statsLbl.Size = UDim2_new(1, -18, 0, 52)
    statsLbl.Position = UDim2_fromOffset(10, 32)
    statsLbl.BackgroundTransparency = 1
    statsLbl.Font = Enum.Font.Code
    statsLbl.TextSize = 11
    statsLbl.TextXAlignment = Enum.TextXAlignment.Left
    statsLbl.TextYAlignment = Enum.TextYAlignment.Top
    statsLbl.TextWrapped = true
    statsLbl.TextColor3 = Color3_fromRGB(226, 232, 240)
    statsLbl.Text = "Starting..."
    statsLbl.Parent = main

    local actLbl = Instance_new("TextLabel")
    actLbl.Size = UDim2_new(1, -18, 0, 20)
    actLbl.Position = UDim2_fromOffset(10, 86)
    actLbl.BackgroundTransparency = 1
    actLbl.Font = Enum.Font.Gotham
    actLbl.TextSize = 10
    actLbl.TextXAlignment = Enum.TextXAlignment.Left
    actLbl.TextTruncate = Enum.TextTruncate.AtEnd
    actLbl.TextColor3 = Color3_fromRGB(52, 211, 153)
    actLbl.Text = lastActionText
    actLbl.Parent = main

    local function makeBtn(text, x, w, color, onClick)
        local b = Instance_new("TextButton")
        b.Size = UDim2_fromOffset(w, 24)
        b.Position = UDim2_fromOffset(x, 110)
        b.BackgroundColor3 = color
        b.Font = Enum.Font.GothamBold
        b.TextSize = 11
        b.TextColor3 = Color3_fromRGB(248, 250, 252)
        b.Text = text
        b.BorderSizePixel = 0
        b.AutoButtonColor = true
        b.Parent = main
        local c = Instance_new("UICorner")
        c.CornerRadius = UDim_new(0, 6)
        c.Parent = b
        trackConn(b.Activated:Connect(onClick))
        return b
    end

    local toggleBtn
    toggleBtn = makeBtn("RUN: ON", 10, 74, Color3_fromRGB(16, 185, 129), function()
        CONFIG.Enabled = not CONFIG.Enabled
        setProp(toggleBtn, "Text", CONFIG.Enabled and "RUN: ON" or "PAUSED")
        setProp(toggleBtn, "BackgroundColor3", CONFIG.Enabled and Color3_fromRGB(16, 185, 129) or Color3_fromRGB(225, 29, 72))
    end)

    local renderBtn
    renderBtn = makeBtn("3D: ON", 90, 74, Color3_fromRGB(37, 99, 235), function()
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
        setProp(renderBtn, "BackgroundColor3", CONFIG.Disable3DRender and Color3_fromRGB(124, 58, 237) or Color3_fromRGB(37, 99, 235))
    end)

    local miniBtn = Instance_new("TextButton")
    miniBtn.Name = "MiniToggle"
    miniBtn.Size = UDim2_fromOffset(54, 26)
    miniBtn.Position = UDim2_new(1, -66, 0, 56)
    miniBtn.BackgroundColor3 = Color3_fromRGB(20, 25, 38)
    miniBtn.Font = Enum.Font.GothamBold
    miniBtn.TextSize = 11
    miniBtn.TextColor3 = Color3_fromRGB(216, 180, 254)
    miniBtn.Text = "CG"
    miniBtn.BorderSizePixel = 0
    miniBtn.Visible = false
    miniBtn.Active = true
    miniBtn.Parent = sg
    local mc = Instance_new("UICorner")
    mc.CornerRadius = UDim_new(0, 7)
    mc.Parent = miniBtn
    local ms = Instance_new("UIStroke")
    ms.Color = Color3_fromRGB(168, 85, 247)
    ms.Thickness = 1.2
    ms.Parent = miniBtn
    attachDrag(miniBtn, miniBtn)

    makeBtn("HIDE", 170, 68, Color3_fromRGB(51, 65, 85), function()
        main.Visible = false
        miniBtn.Visible = true
    end)
    trackConn(miniBtn.Activated:Connect(function()
        main.Visible = true
        miniBtn.Visible = false
    end))

    trackConn(UserInputService.InputBegan:Connect(function(inp, gpe)
        if gpe then return end
        if inp.KeyCode == Enum.KeyCode.Insert then
            if sg.Enabled then
                if main.Visible then
                    main.Visible = false
                    miniBtn.Visible = true
                else
                    main.Visible = true
                    miniBtn.Visible = false
                end
            else
                sg.Enabled = true
            end
        elseif inp.KeyCode == Enum.KeyCode.End then
            cleanup()
        end
    end))

    if isLobbyHud then
        local sumBtn = Instance_new("TextButton")
        sumBtn.Size = UDim2_fromOffset(228, 24)
        sumBtn.Position = UDim2_fromOffset(10, 140)
        sumBtn.BackgroundColor3 = manualSummonActive and Color3_fromRGB(217, 119, 6) or Color3_fromRGB(109, 40, 217)
        sumBtn.Font = Enum.Font.GothamBold
        sumBtn.TextSize = 11
        sumBtn.TextColor3 = Color3_fromRGB(248, 250, 252)
        sumBtn.Text = manualSummonActive and "SUMMON JJK: ON (STOP)" or "SUMMON JJK NOW"
        sumBtn.BorderSizePixel = 0
        sumBtn.Parent = main
        local sc = Instance_new("UICorner")
        sc.CornerRadius = UDim_new(0, 6)
        sc.Parent = sumBtn
        hudRefs.summonBtn = sumBtn
        trackConn(sumBtn.Activated:Connect(function()
            manualSummonActive = not manualSummonActive
            if manualSummonActive then
                manualSummonConsumed = false
                autoSummonCooldownUntil = 0
            end
            setProp(sumBtn, "Text", manualSummonActive and "SUMMON JJK: ON (STOP)" or "SUMMON JJK NOW")
            setProp(sumBtn, "BackgroundColor3", manualSummonActive and Color3_fromRGB(217, 119, 6) or Color3_fromRGB(109, 40, 217))
        end))
    end

    if CONFIG.FpsBoost or CONFIG.LowRamMode then
        startUltraFpsBoost()
    end
    if CONFIG.LowRamMode then
        startLowRamGuard()
    end
    startAdminAbuseWatcher()
    start3dGcPulseLoop()
    if CONFIG.Disable3DRender then
        setBlackoutVisible(true)
        pcall(RunService.Set3dRenderingEnabled, RunService, false)
        setProp(renderBtn, "Text", "3D: OFF")
        setProp(renderBtn, "BackgroundColor3", Color3_fromRGB(124, 58, 237))
    end

    hudRefs.stats = statsLbl
    hudRefs.action = actLbl
end

local function updateHud(statsText)
    if hudRefs.stats then setProp(hudRefs.stats, "Text", statsText) end
    if hudRefs.action then setProp(hudRefs.action, "Text", lastActionText) end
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

    if CONFIG.AutoClaim then
        pcall(autoClaimAllRewards, "before-summon")
        task.wait(0.4)
    end

    local events = ReplicatedStorage:FindFirstChild("Events") or ReplicatedStorage:WaitForChild("Events", 10)
    local sumFolder = events and (events:FindFirstChild("Summoning") or events:WaitForChild("Summoning", 10))
    local summonEvent = sumFolder and sumFolder:FindFirstChild("SummonEvent")
    local summonFunc = sumFolder and sumFolder:FindFirstChild("SummonFunction")
    local useItemRemote = events and events:FindFirstChild("UseItem")
    local unitActionsRemote = events and events:FindFirstChild("UnitActions")
    local settingsEvent = events and events:FindFirstChild("SettingsEvent")
    if not (summonEvent and summonEvent:IsA("RemoteEvent")) then return end

    -- 0. Snapshot ALL pre-existing unit UUIDs FIRST — abort immediately if Inventory.Units isn't replicated yet!
    --    Prevents ever selling user's pre-existing units if profile replication lagged.
    local preSessionUUIDs = {}
    local seenUUIDs = {}
    local okInv0, inv0 = pcall(function() return prof:GetField("Inventory") end)
    if not (okInv0 and type(inv0) == "table" and type(inv0.Units) == "table") then
        logLine("AutoSummon JJK ABORTED: Inventory.Units not replicated yet (preserving pre-existing units)")
        autoSummonCooldownUntil = os.clock() + 30
        return
    end
    for uuid in pairs(inv0.Units) do
        preSessionUUIDs[uuid] = true
        seenUUIDs[uuid] = true
    end

    local libs = ReplicatedStorage:FindFirstChild("Libs")

    local function isKeptUnit(unitName, isShiny)
        if unitName == "Yuta" or unitName == "Geto" then return true end
        local r = JJK_UNIT_RARITIES[unitName]
        if r == "Exclusive" or r == "Secret" then return true end
        if isShiny and r == "Mythical" then return true end
        return false
    end

    -- Strictly restricted to JJK_UNIT_RARITIES (NO global unitsReg fallback -> can NEVER sell non-JJK or [Evo] units!)
    local function isSellableJunk(unitName, isShiny)
        if isKeptUnit(unitName, isShiny) then return false end
        local r = JJK_UNIT_RARITIES[unitName]
        if not r then return false end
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

    -- 1. Enable SummonMax (50x), InstantSummon (skip reveal), SummonAnimation = false,
    --    and temporarily disable AutoLockMythicals so non-shiny JJK Capsule Mythicals don't auto-lock & clog storage!
    local clientSettings = safeRequire(libs and libs:FindFirstChild("ClientSettings"))
    local prevAutoLockMythicals = true
    local changedAutoLock = false
    if settingsEvent and settingsEvent:IsA("RemoteEvent") then
        local payload = {}
        if type(clientSettings) == "table" then
            for k, v in pairs(clientSettings) do
                payload[k] = v
            end
            if clientSettings.AutoLockMythicals ~= nil then
                prevAutoLockMythicals = (clientSettings.AutoLockMythicals == true)
            end
            clientSettings.SummonMax = true
            clientSettings.InstantSummon = true
            clientSettings.SummonAnimation = false
            clientSettings.AutoLockMythicals = false
        else
            local okSt0, st0 = pcall(function() return prof:GetField("Settings") end)
            if okSt0 and type(st0) == "table" and st0.AutoLockMythicals ~= nil then
                prevAutoLockMythicals = (st0.AutoLockMythicals == true)
            end
        end
        payload.SummonMax = true
        payload.InstantSummon = true
        payload.SummonAnimation = false
        payload.AutoLockMythicals = false
        preserveRollbackKeybinds(payload, prof)
        changedAutoLock = true
        pcall(function() settingsEvent:FireServer(payload) end)
        task_wait(0.35)
    end

    local function restoreAutoLockMythicals()
        if not changedAutoLock then return end
        changedAutoLock = false
        if settingsEvent and settingsEvent:IsA("RemoteEvent") then
            local payload = {}
            if type(clientSettings) == "table" then
                for k, v in pairs(clientSettings) do
                    payload[k] = v
                end
                clientSettings.AutoLockMythicals = prevAutoLockMythicals
            end
            payload.AutoLockMythicals = prevAutoLockMythicals
            preserveRollbackKeybinds(payload, prof)
            pcall(function() settingsEvent:FireServer(payload) end)
        end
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

    local totalCoinPulls = 0
    local totalCapPulls = 0
    local keptYutaShiny = 0
    local keptYuta = 0
    local keptGetoShiny = 0
    local keptGeto = 0
    local keptShinyMythics = {}
    local keptShinyMythicCount = 0

    local function getPingText()
        local p, allowed = PoloskaWH.getPingAndMentions(true)
        return (type(p) == "string" and p ~= "") and p or nil, allowed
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
                            local pTxt, pAllow = getPingText()
                            sendDiscordWebhook({
                                title = "JACKPOT! SHINY YUTA - Anime Reborn",
                                color = 16766720,
                                description = string.format("%s just pulled **SHINY YUTA**!", PoloskaWH.formatPlayerName()),
                                fields = {
                                    { name = "Session Pulls", value = string.format("%d Coins + %d Capsules", totalCoinPulls, totalCapPulls), inline = false },
                                    { name = "Mode", value = tostring(reason), inline = false },
                                },
                                footer = { text = "PoloskaHub" },
                            }, pTxt, pAllow)
                        elseif uName == "Yuta" then
                            keptYuta = keptYuta + 1
                            logLine("PULLED YUTA! (Normal)")
                            sendDiscordWebhook({
                                title = "YUTA PULLED - Anime Reborn",
                                color = 10275071,
                                description = string.format("%s pulled **Yuta** (Normal).", PoloskaWH.formatPlayerName()),
                                fields = {
                                    { name = "Session Pulls", value = string.format("%d Coins + %d Capsules", totalCoinPulls, totalCapPulls), inline = false },
                                },
                                footer = { text = "PoloskaHub" },
                            })
                        elseif uName == "Geto" and isShiny then
                            keptGetoShiny = keptGetoShiny + 1
                            logLine("!!! JACKPOT: PULLED SHINY GETO !!!")
                            local pTxt, pAllow = getPingText()
                            sendDiscordWebhook({
                                title = "JACKPOT! SHINY GETO - Anime Reborn",
                                color = 13408767,
                                description = string.format("%s pulled **SHINY GETO**!", PoloskaWH.formatPlayerName()),
                                fields = {
                                    { name = "Session Pulls", value = string.format("%d Coins + %d Capsules", totalCoinPulls, totalCapPulls), inline = false },
                                },
                                footer = { text = "PoloskaHub" },
                            }, pTxt, pAllow)
                        elseif uName == "Geto" then
                            keptGeto = keptGeto + 1
                            logLine("Pulled Geto (Normal)")
                        elseif uName == "Itadori" and isShiny then
                            keptShinyMythicCount = keptShinyMythicCount + 1
                            keptShinyMythics[uName] = (keptShinyMythics[uName] or 0) + 1
                            logLine("!!! JACKPOT: PULLED SHINY ITADORI !!!")
                            local pTxt, pAllow = getPingText()
                            sendDiscordWebhook({
                                title = "JACKPOT! SHINY ITADORI - Anime Reborn",
                                color = 16766720,
                                description = string.format("%s pulled **SHINY ITADORI**!", PoloskaWH.formatPlayerName()),
                                fields = {
                                    { name = "Session Pulls", value = string.format("%d Coins + %d Capsules", totalCoinPulls, totalCapPulls), inline = false },
                                },
                                footer = { text = "PoloskaHub" },
                            }, pTxt, pAllow)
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
    local abortedReason = nil
    local startClock = os.clock()

    local function stillAllowed()
        if not (alive and CONFIG.Enabled) then return false end
        if reason == "abuse" then
            return CONFIG.AutoSummonOnAbuse and isShinyAbuseActive()
        end
        return manualSummonActive or (CONFIG.SummonNow and not manualSummonConsumed)
    end

    local okLoop, errLoop = pcall(function()
        while stillAllowed() do
            local coins, capsules, capUUID, unitCount, maxStorage, capStackCount = getJjkBalance(prof)
            if coins < 200 and capsules < 1 then
                break
            end

            local freeSlots = math.max(0, maxStorage - unitCount)
            if freeSlots < 10 then
                processNewUnitsAndClean(true)
                task.wait(0.45)
                coins, capsules, capUUID, unitCount, maxStorage, capStackCount = getJjkBalance(prof)
                freeSlots = math.max(0, maxStorage - unitCount)
                if freeSlots < 1 then
                    abortedReason = "storage_full"
                    autoSummonCooldownUntil = os.clock() + 300
                    logLine("AutoSummon JJK: unit storage full (" .. tostring(unitCount) .. "/" .. tostring(maxStorage) .. ") — pausing 5m so farming resumes")
                    if (os.clock() - lastStorageFullAlertAt) >= 300 then
                        lastStorageFullAlertAt = os.clock()
                        sendDiscordWebhook({
                            title = "AUTO-SUMMON PAUSED - Anime Reborn",
                            color = 0xED4245,
                            description = string.format("%s unit storage is full (**%d/%d**). Auto-Summon paused for 5m so farming can resume.", PoloskaWH.formatPlayerName(), unitCount, maxStorage),
                            fields = {
                                { name = "Balances", value = string.format("Cursed Coin: %s\nJJK Capsule: %s", PoloskaWH.fmtInt(coins), PoloskaWH.fmtInt(capsules)), inline = false },
                                { name = "Mode", value = tostring(reason), inline = false },
                            },
                            footer = { text = "PoloskaHub" },
                        })
                    end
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
                            pcall(function() settingsEvent:FireServer({ SummonMax = true, InstantSummon = true, SummonAnimation = false, AutoLockMythicals = false }) end)
                            task.wait(0.3)
                        else
                            maxSummonBroken = true
                        end
                    end
                    if consecutiveFails >= 6 then
                        abortedReason = "consecutive_fails"
                        autoSummonCooldownUntil = os.clock() + 300
                        logLine("AutoSummon JJK: Cursed Coin summons not responding, pausing 5m")
                        break
                    end
                end
            elseif capsules >= 1 then
                local beforeCaps = capsules
                if capUUID and (capStackCount or 0) >= 1 and useItemRemote and useItemRemote:IsA("RemoteEvent") and not useItemBroken then
                    local maxCan = math.min(50, capStackCount, freeSlots)
                    pcall(function() useItemRemote:FireServer(capUUID, maxCan) end)
                else
                    local batchNeed = math.min(10, capsules)
                    local canBatch10 = (capsules >= 2 and freeSlots >= batchNeed)
                    pcall(function() summonEvent:FireServer(canBatch10 and "OpenJJKCapsules" or "OpenJJKCapsule") end)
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
                        abortedReason = "consecutive_fails"
                        autoSummonCooldownUntil = os.clock() + 300
                        logLine("AutoSummon JJK: JJK Capsule opening not responding, pausing 5m")
                        break
                    end
                end
            end

            processNewUnitsAndClean(false)
            task.wait(0.12)
        end

        task.wait(0.5)
        processNewUnitsAndClean(true)
    end)

    -- Always restore AutoLockMythicals even if the loop errored or aborted!
    restoreAutoLockMythicals()
    if not okLoop then
        abortedReason = abortedReason or "error"
        autoSummonCooldownUntil = os.clock() + 300
        logLine("AutoSummon JJK loop error: " .. tostring(errLoop))
    end

    local remCoins, remCaps = getJjkBalance(prof)
    local yutaPity, getoPity = getJjkPity(prof)
    local elapsed = math.max(1, math.floor(os.clock() - startClock))
    local totalPulls = totalCoinPulls + totalCapPulls

    if reason == "manual" then
        manualSummonActive = false
        if (remCoins < 200 and remCaps < 1) or abortedReason ~= nil then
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
            title = string.format("AUTO-SUMMON DONE (%d pulls) - Anime Reborn", totalPulls),
            color = (keptYutaShiny > 0 or keptGetoShiny > 0) and 16766720 or ((keptYuta > 0) and 10275071 or 0x57F287),
            description = string.format("**JJK Auto-Summon** - %s", tostring(reason)),
            fields = {
                { name = "Balances", value = string.format("Cursed Coin: %s\nJJK Capsule: %s", PoloskaWH.fmtInt(remCoins), PoloskaWH.fmtInt(remCaps)), inline = false },
                { name = "Units / Equipment", value = PoloskaWH.truncateField(keptStr, 1024), inline = false },
                { name = "Match stats", value = string.format("Time: **%d:%02d**\nPulls: **%d Coins + %d Caps**\nPity: **Yuta %d/50k · Geto %d/20k**", math.floor(elapsed / 60), elapsed % 60, totalCoinPulls, totalCapPulls, yutaPity, getoPity), inline = false },
                { name = "Player", value = PoloskaWH.buildPlayerText(prof), inline = false },
            },
            footer = { text = "PoloskaHub" },
        })
    end
end

local function runLobby()
    buildHud("LOBBY")
    startInGameAfkKiller(false)
    logLine("Lobby detected — configuring settings & entering Culling Games (" .. CONFIG.Difficulty .. ")")

    -- Fast poll for DataAccessAPIClient profile (up to 1.5s, exits immediately once ready instead of blind 2.6s sleep!)
    local profDeadline = os.clock() + 1.5
    while alive and not getLocalProfile() and os.clock() < profDeadline do
        task.wait(0.05)
    end
    applyGameSettings(false)
    if shouldAutoSummonNow(false) then
        pcall(autoRedeemCodes)
        pcall(autoClaimAllRewards, "lobby")
    else
        task.spawn(function()
            if not alive then return end
            pcall(autoRedeemCodes)
            if alive then
                pcall(autoClaimAllRewards, "lobby")
            end
        end)
    end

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
    local teleportingSince = 0
    local lastPodIndex = 0
    local lastVisitedPodName = nil
    local skipPodUntil = {}

    local function drivePodOwnerState(state)
        if not (alive and CONFIG.Enabled and queueRemote and type(state) == "table") then return end
        if state.teleporting or (not state.isOwner) or shouldAutoSummonNow(false) then return end
        local now = os.clock()
        local diff = tostring(state.difficulty or "None")
        if diff ~= CONFIG.Difficulty then
            if now - lastPickTime > 0.25 then
                lastPickTime = now
                logLine("Picking difficulty: " .. CONFIG.Difficulty)
                pcall(function() queueRemote:FireServer("Pick", CONFIG.Difficulty) end)
            end
        else
            if now - lastStartTime > 0.35 then
                lastStartTime = now
                logLine("Starting Culling Games (" .. CONFIG.Difficulty .. ")...")
                pcall(function() queueRemote:FireServer("Start", nil) end)
            end
        end
    end

    if queueRemote then
        trackConn(queueRemote.OnClientEvent:Connect(function(action, state)
            if action == "State" and type(state) == "table" then
                queueState = state
                if podJoinedAt == 0 then
                    podJoinedAt = os.clock()
                end
                if state.teleporting then
                    if teleportingSince == 0 then
                        teleportingSince = os.clock()
                    end
                else
                    teleportingSince = 0
                    task.defer(drivePodOwnerState, state)
                end
            elseif action == "Closed" or action == "Left" or action == "Close" then
                queueState = nil
                podJoinedAt = 0
                teleportingSince = 0
            end
        end))
    end

    local function isPodEmpty(pod)
        local gc = pod:FindFirstChild("GuiContainer")
        local cs = gc and gc:FindFirstChild("CullingSurface")
        local tab = cs and cs:FindFirstChild("Tablet")
        local playersLbl = tab and tab:FindFirstChild("Players")
        if not (playersLbl and playersLbl:IsA("TextLabel")) then
            local found = pod:FindFirstChild("Players", true)
            if found and found:IsA("TextLabel") then
                playersLbl = found
            end
        end
        if playersLbl and playersLbl:IsA("TextLabel") then
            return string.match(playersLbl.Text, "^%s*0/") ~= nil, true
        end
        return true, false
    end

    local function walkToFreePod()
        local char = LocalPlayer.Character
        if not char then return false end
        local map = workspace:FindFirstChild("Map")
        local area = map and map:FindFirstChild("JJKEventArea")
        if not area then
            -- EventArea.lua moves JJKEventArea to ReplicatedStorage.EventAreaHidden until EventArea.enter()!
            local libs = ReplicatedStorage:FindFirstChild("Libs")
            local eventAreaMod = safeRequire(libs and libs:FindFirstChild("EventArea"))
            if type(eventAreaMod) == "table" and type(eventAreaMod.enter) == "function" then
                pcall(eventAreaMod.enter)
                task.wait(0.6)
            end
            map = workspace:FindFirstChild("Map")
            area = map and map:FindFirstChild("JJKEventArea")
            if not area then
                local hidden = ReplicatedStorage:FindFirstChild("EventAreaHidden")
                area = hidden and hidden:FindFirstChild("JJKEventArea")
            end
        end
        local pods = area and area:FindFirstChild("EventPods")
        if not pods then return false end

        local podList = {}
        for _, pod in ipairs(pods:GetChildren()) do
            if pod:IsA("Model") then
                table.insert(podList, pod)
            end
        end
        if #podList == 0 then return false end
        table.sort(podList, function(a, b) return a.Name < b.Name end)

        local now = os.clock()
        for pass = 1, 2 do
            for step = 1, #podList do
                local idx = ((lastPodIndex + step - 1) % #podList) + 1
                local pod = podList[idx]
                local skipped = (skipPodUntil[pod.Name] or 0) > now
                if (pass == 2) or (not skipped) then
                    local empty, hasLabel = isPodEmpty(pod)
                    if empty and (pass == 1 or not hasLabel or empty) then
                        local hitbox = pod:FindFirstChild("Hitbox")
                        if hitbox and hitbox:IsA("BasePart") then
                            local targetPos = hitbox.Position - Vector3.new(0, hitbox.Size.Y / 2 - 3.2, 0)
                            pcall(function() char:PivotTo(CFrame.new(targetPos)) end)
                            lastPodIndex = idx
                            lastVisitedPodName = pod.Name
                            logLine("Pivoted into free EventPod: " .. pod.Name)
                            return true
                        end
                    end
                end
            end
        end
        return false
    end

    local attemptCount = 0
    while alive do
        if CONFIG.Enabled then
            -- Watchdog: clear soft-locked Queue state if teleporting > 25s or pod wait > 60s
            if queueState then
                local nowQ = os.clock()
                local tpTimedOut = (queueState.teleporting == true and teleportingSince > 0 and (nowQ - teleportingSince) > 25.0)
                local podTimedOut = (podJoinedAt > 0 and (nowQ - podJoinedAt) > 60.0)
                if tpTimedOut or podTimedOut then
                    logLine("Lobby Queue watchdog (" .. (tpTimedOut and "teleporting >25s" or "pod >60s") .. ") -> firing Leave & resetting")
                    if queueRemote then
                        pcall(function() queueRemote:FireServer("Leave", nil) end)
                    end
                    queueState = nil
                    podJoinedAt = 0
                    teleportingSince = 0
                    task.wait(1.0)
                end
            end

            local summonReason = shouldAutoSummonNow(false)
            if summonReason then
                if queueState and queueRemote then
                    logLine("Leaving Culling Games pod for JJK Auto-Summon (" .. summonReason .. ")")
                    pcall(function() queueRemote:FireServer("Leave", nil) end)
                    queueState = nil
                    podJoinedAt = 0
                    teleportingSince = 0
                    task.wait(0.8)
                end
                local okSum, errSum = pcall(runJjkAutoSummon, summonReason)
                if not okSum then
                    logLine("AutoSummon JJK error: " .. tostring(errSum))
                end
                task.wait(1.0)
            elseif queueState and queueState.teleporting then
                updateHud("Status: Teleporting to " .. CONFIG.Difficulty .. "...")
                task.wait(0.4)
            elseif queueState and queueState.isOwner then
                local diff = tostring(queueState.difficulty or "None")
                updateHud(string.format("In Pod (Owner)\nDifficulty: %s\nTarget: %s", diff, CONFIG.Difficulty))
                drivePodOwnerState(queueState)
            elseif queueState and not queueState.isOwner then
                -- Joined someone else's pod -> leave & remember pod so round-robin skips it!
                updateHud("In another player's pod -> leaving...")
                logLine("Not pod owner -> leaving pod to grab own pod")
                if lastVisitedPodName then
                    skipPodUntil[lastVisitedPodName] = os.clock() + 30
                end
                pcall(function() queueRemote:FireServer("Leave", nil) end)
                queueState = nil
                podJoinedAt = 0
                teleportingSince = 0
                task.wait(0.35)
            else
                attemptCount = attemptCount + 1
                updateHud(string.format("Joining Culling Games pod...\nAttempt #%d", attemptCount))

                local entered = false
                if cvsRequest and cvsRequest:IsA("RemoteFunction") then
                    local ok, res = pcall(function() return cvsRequest:InvokeServer("play") end)
                    if ok and type(res) == "table" and res.ok == true then
                        logLine("Invoked CursesVsSorcerers.Request('play') -> ok")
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
                local waitDeadline = os.clock() + 0.9
                while alive and (not queueState) and os.clock() < waitDeadline do
                    task.wait(0.08)
                end
            end
        else
            updateHud("PAUSED in Lobby")
            task.wait(0.6)
        end
        task.wait(0.12)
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
    ["Mahito [Evo]"]  = { price = 1200, cap = 3, radius = 1.5,  baseRange = 22,   maxRange = 32, placeType = "Ground", aoeType = "Cone",   aoeSize = 50, upgrades = { 2750, 4200, 5650, 7050, 8500, 9950, 11400, 12800 } },
    ["Megumi [Evo]"]  = { price = 1000, cap = 3, radius = 1.25, baseRange = 22,   maxRange = 34, placeType = "Ground", aoeType = "Line",   aoeSize = 16, upgrades = { 2350, 3600, 4850, 6100, 7400, 8650, 9900, 11150 } },
    ["Jogo [Evo]"]    = { price = 950,  cap = 3, radius = 1.25, baseRange = 22,   maxRange = 34, placeType = "Ground", aoeType = "Circle", aoeSize = 10, upgrades = { 2250, 3450, 4650, 5850, 7050, 8250, 9450, 10600 } },
    ["Nanami [Evo]"]  = { price = 1300, cap = 3, radius = 1.25, baseRange = 16,   maxRange = 29, placeType = "Ground", aoeType = "Circle", aoeSize = 8,  upgrades = { 1800, 2250, 3000, 3600, 5000, 6500, 7750, 8150 } },
    ["Maki"]          = { price = 1000, cap = 3, radius = 1.25, baseRange = 18,   maxRange = 26, placeType = "Ground", aoeType = "Circle", aoeSize = 8,  upgrades = { 1800, 2050, 2250, 2500, 2750, 3000, 3200, 3450 } },
    ["Takuma"]        = { price = 400,  cap = 3, radius = 1.25, baseRange = 18,   maxRange = 26, placeType = "Ground", aoeType = "Circle", aoeSize = 12, upgrades = { 700, 750, 750, 800, 850, 900, 900, 950 } },
    ["Inumaki"]       = { price = 650,  cap = 4, radius = 1.5,  baseRange = 15,   maxRange = 25, placeType = "Ground", aoeType = "Circle", aoeSize = 10, upgrades = { 850, 1000, 1250, 1300, 1850 } },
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

-- Hard (<=35W) Duplicator preference: NEVER waste a Duplicator on 153K-Yen Geto [Evo] (60 < 86 threshold in Hard SP step 8!)
local HARD_DUPLICATOR_PRIORITY = {
    ["Todo [Evo]"]    = 100,
    ["Toji [Evo]"]    = 98,
    ["Itadori [Evo]"] = 95,
    ["Nobara [Evo]"]  = 92,
    ["Yuta [Evo]"]    = 90,
    ["Sukuna"]        = 88,
    ["Megumi [Evo]"]  = 85,
    ["Geto [Evo]"]    = 60,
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

-- Hard (<=35W) Rule order: free 3rd rule takes SharedStrength (+25% DMG/+25% Range) instead of BossSlayer!
local HARD_RULE_PRIORITY = {
    "TraitHunter",
    "CursedWealth",
    "SharedStrength",
    "LuckyUpgrade",
    "CursedEfficiency",
    "BossSlayer",
    "LoneWolf",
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

-- Hard (<=35W) Hyper-Speedrun Augment overrides
local HARD_AUGMENT_SCORES = {
    CursedJackpot   = 112,
    YouAreMe        = 108,
    SoulCollector   = 102,
    BestoFrendo     = 98,
    BlackFlashFever = 94,
    TheStrongest    = 72,
    TenderSouls     = 68,
    DoYouFeelLucky  = 64,
}

-- Trait score table (covers BOTH internal names & DisplayNames; Miracle C/III = 5.0x raw DPS via RegistryOverrides!)
local TRAIT_SCORES = {
    ["Miracle C"]   = 100, ["Miracle III"] = 100,
    ["Miracle D"]   = 99,  ["Miracle IV"]  = 99,
    ["Miracle B"]   = 98,  ["Miracle II"]  = 98,
    ["Miracle A"]   = 96,  ["Miracle I"]   = 96,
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
    if t == "Miracle C" or t == "Miracle III" then return 5.0 end
    if t == "Miracle B" or t == "Miracle II" then return 4.2 end
    if t == "Miracle D" or t == "Miracle IV" or t == "Miracle A" or t == "Miracle I" or t == "Miracle" then return 4.0 end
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
    local ClientSettings = safeRequire(libs and libs:FindFirstChild("ClientSettings"))
    local RuntimeState = safeRequire(libs and libs:FindFirstChild("RuntimeState"))
    local YutaKit = safeRequire(libs and libs:FindFirstChild("YutaKit"))

    local notSavable = LocalPlayer:WaitForChild("notSavable", 20)
    local moneyVal = notSavable and notSavable:WaitForChild("money", 20)
    local gameStartVoteEvent = events and events:FindFirstChild("GameStartVote")

    -- Fast profile-readiness wait (up to 0.8s max instead of blind 1.5s sleep!) + immediate start vote
    local profWaitDeadline = os.clock() + 0.8
    while alive and not getLocalProfile() and os.clock() < profWaitDeadline do
        task.wait(0.05)
    end
    if CONFIG.Enabled then
        if Packets and Packets.StartVoteRequest then
            pcall(function() Packets.StartVoteRequest:Fire() end)
        end
        if gameStartVoteEvent and gameStartVoteEvent:IsA("RemoteEvent") then
            pcall(function() gameStartVoteEvent:FireServer(true) end)
        end
    end
    applyGameSettings(true)

    -- Live synced CullingGames state
    local cgState = nil
    local runNumber = 1
    local winsCount = 0
    local lossesCount = 0
    local lastResultStr = "-"
    local matchFinishedHandled = false
    local webhookSentForRun = false
    local restartVotedForRun = false
    local matchFinishedAt = 0
    local lastWaveSeen = 0
    local waveStartClock = os.clock()
    local lastProactiveSkipWave = -1
    local lastInstantPrepVoteAt = 0
    local badSpots = {} -- ["rx:rz"] = expireClock
    local lastActionCooldowns = {}
    local localUpgradeBoost = {} -- [model] = { lvl = number, untilAt = os.clock() } for multi-upgrade bursts!
    local farmSoldThisRun = false
    local totalOrbsSpent = 0
    local farmOrbsSpent = 0
    local localTraitLock = {} -- [iuuid] = { trait = string, setAt = os.clock() } prevents 0.5s cgSync race from EVER overwriting Paladin/Miracle!
    local getoMinBossDist = {} -- [iuuid] = closest XZ dist Kurourushi Flying has reached
    local getoLastPos = {} -- [iuuid] = last XZ Vector3 to detect Boogie Woogie relocation
    local routeCache = {} -- [jsonStr] = parsed EnemyPathMovement route
    local syncVersion = 0
    local lastOrbSyncVersion = -1
    local speedGear = 2 -- 1 = Full Chaos(100) W5-W99, 2 = Safe 2x Opener (W1-W4) / Temporary Anti-Stall & Anti-Leak 2x Burst, 3 = Locked Final-Boss / Last-Life 2x
    local speedGearAutoSkip = true -- Disabled during W5+ Gear 2 Anti-Stall/Anti-Leak/LowRoster-Boss/NoAir & Gear 3 Emergency so waves stop piling!
    local stallHighSince = 0
    local lastGearSwitchAt = 0
    local gear2Bursts = 0
    local lastSeenBaseHp = 100
    local lastHpDropAt = 0
    local lastMegumiToadAt = 0
    local hardChaosInit = false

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
    local sellFarmWave = (matchMaxWaves <= 35) and matchMaxWaves or ((matchMaxWaves >= 100) and CONFIG.AutoSellFarmWave or math.max(1, matchMaxWaves - 2))
    local finalBossWave = (matchMaxWaves <= 35) and matchMaxWaves or ((matchMaxWaves >= 100) and CONFIG.Safe2xWave or matchMaxWaves)
    local effectiveChaosStartWave = tonumber(env.chaosStartWave) or ((matchMaxWaves <= 35) and 1 or CONFIG.ChaosStartWave)
    speedGear = (effectiveChaosStartWave <= 1) and 1 or 2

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
        cgState = nil
        matchFinishedHandled = false
        webhookSentForRun = false
        restartVotedForRun = false
        matchFinishedAt = 0
        lastWaveSeen = 0
        waveStartClock = os.clock()
        lastProactiveSkipWave = -1
        lastInstantPrepVoteAt = 0
        table.clear(badSpots)
        table.clear(lastActionCooldowns)
        table.clear(localUpgradeBoost)
        table.clear(localTraitLock)
        table.clear(getoMinBossDist)
        table.clear(getoLastPos)
        table.clear(routeCache)
        farmSoldThisRun = false
        totalOrbsSpent = 0
        farmOrbsSpent = 0
        lastOrbSyncVersion = -1
        speedGear = 2
        speedGearAutoSkip = true
        stallHighSince = 0
        lastGearSwitchAt = 0
        gear2Bursts = 0
        lastSeenBaseHp = 100
        lastHpDropAt = 0
        lastMegumiToadAt = 0
        hardChaosInit = false
        matchDiff, matchMaxWaves = getMatchDiffInfo()
        sellFarmWave = (matchMaxWaves <= 35) and matchMaxWaves or ((matchMaxWaves >= 100) and CONFIG.AutoSellFarmWave or math.max(1, matchMaxWaves - 2))
        finalBossWave = (matchMaxWaves <= 35) and matchMaxWaves or ((matchMaxWaves >= 100) and CONFIG.Safe2xWave or matchMaxWaves)
        effectiveChaosStartWave = tonumber(env.chaosStartWave) or ((matchMaxWaves <= 35) and 1 or CONFIG.ChaosStartWave)
        speedGear = (effectiveChaosStartWave <= 1) and 1 or 2
        runNumber = runNumber + 1
        logLine("New run detected (#" .. runNumber .. " · " .. matchDiff .. " " .. matchMaxWaves .. "W) — state reset")
        if CONFIG.Enabled then
            if Packets and Packets.StartVoteRequest then
                pcall(function() Packets.StartVoteRequest:Fire() end)
            end
            if gameStartVoteEvent and gameStartVoteEvent:IsA("RemoteEvent") then
                pcall(function() gameStartVoteEvent:FireServer(true) end)
            end
        end
        task.delay(0.25, function()
            if alive then applyGameSettings(true) end
        end)
    end

    if cgSync and cgSync:IsA("RemoteEvent") then
        trackConn(cgSync.OnClientEvent:Connect(function(payload)
            if type(payload) == "table" then
                -- Preserve freshly rolled traits inside localTraitLock so an in-flight 0.5s Sync packet never overwrites Paladin/Miracle!
                local nowLock = os.clock()
                if type(payload.placed) == "table" then
                    for _, p in ipairs(payload.placed) do
                        local lock = p and p.iuuid and localTraitLock[p.iuuid]
                        if lock then
                            if (nowLock - lock.setAt) < 3.5 then
                                p.trait = lock.trait
                            else
                                localTraitLock[p.iuuid] = nil
                            end
                        end
                    end
                end
                cgState = payload
                syncVersion = syncVersion + 1
                -- Zero-latency Prep skip directly from Sync packet (never waits for main loop!)
                if alive and CONFIG.Enabled and payload.active and payload.phase == "Prep" and not payload.voted and (nowLock - lastInstantPrepVoteAt) >= 0.35 then
                    lastInstantPrepVoteAt = nowLock
                    task.spawn(function()
                        if Packets and Packets.StartVoteRequest then
                            pcall(function() Packets.StartVoteRequest:Fire() end)
                        end
                        if cgRequest then
                            local okV, resV = pcall(function() return cgRequest:InvokeServer({ action = "Vote" }) end)
                            if okV and type(resV) == "table" and resV.ok then
                                logLine("Voted READY (instant Sync prep skip)")
                            end
                        end
                    end)
                end
            end
        end))
    end

    if endGameEvent and endGameEvent:IsA("RemoteEvent") then
        trackConn(endGameEvent.OnClientEvent:Connect(function(won, elapsed, _stars, rewards, starRewards, xp, unitDrops)
            local okW, gw = pcall(function() return GameStore and GameStore.get("CurrentWave") end)
            local w = (okW and tonumber(gw) and tonumber(gw) > 0) and tonumber(gw) or lastWaveSeen
            local sec = tonumber(elapsed) or 0
            local timeStr = string.format("%d:%02d", math.floor(sec / 60), math.floor(sec % 60))
            local xpGain = tonumber(xp) or 0
            local matchDmg, matchKills = PoloskaWH.readMatchDamageAndKills()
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
            if cgState and type(cgState.placed) == "table" then
                for _, p in ipairs(cgState.placed) do
                    if not p.economy then
                        local tr = tostring(p.trait or "")
                        table.insert(uSummary, string.format("%s(L%d:%s)", tostring(p.unit), tonumber(p.upgrade) or 0, tr))
                    end
                end
            end

            logLine(string.format("END GAME: %s | Wave %s | Time %.1fs | DMG %s | Kills %s | Run #%d (W:%d L:%d) | R:[%s] | A:[%s] | Units(%d): %s",
                won and "VICTORY!" or "DEFEAT", tostring(w), sec, PoloskaWH.fmtInt(matchDmg), PoloskaWH.fmtInt(matchKills), runNumber, winsCount, lossesCount,
                rList, aList, #uSummary, table.concat(uSummary, " ")))

            local function readProfileSnapshot()
                local prof = getLocalProfile()
                if not prof and DataAccessClient and type(DataAccessClient.GetAPI) == "function" then
                    local okP, resP = callIdentity2(function()
                        local api = DataAccessClient:GetAPI()
                        return api and api.GetLocalProfileClass and api:GetLocalProfileClass() or nil
                    end)
                    if okP and resP and type(resP.GetField) == "function" then
                        _cachedProfile = resP
                        prof = resP
                    end
                end
                if not (prof and type(prof.GetField) == "function") then
                    return nil, nil, nil
                end
                local okCur, cur = pcall(function() return prof:GetField("Currencies") end)
                local okInv, inv = pcall(function() return prof:GetField("Inventory") end)
                cur = (okCur and type(cur) == "table") and cur or {}
                inv = (okInv and type(inv) == "table") and inv or {}
                return prof, cur, inv
            end

            local function buildPoloskaSections()
                local prof, cur, inv = readProfileSnapshot()
                -- If unitDrops contains newly awarded UUIDs, give DataAPIReplicator up to ~0.75s to sync Inventory.Units so Shiny flag is guaranteed accurate
                if type(unitDrops) == "table" and #unitDrops > 0 then
                    for _ = 1, 3 do
                        local invUnits = (type(inv) == "table" and type(inv.Units) == "table") and inv.Units or nil
                        local allResolved = (invUnits ~= nil)
                        if allResolved then
                            for _, u in ipairs(unitDrops) do
                                if type(u) == "string" and not invUnits[u] then
                                    allResolved = false
                                    break
                                end
                            end
                        end
                        if allResolved then break end
                        task.wait(0.25)
                        prof, cur, inv = readProfileSnapshot()
                    end
                end

                local curMap = {}
                if type(cur) == "table" then
                    for k, v in pairs(cur) do
                        local n = tonumber(v)
                        if n then curMap[tostring(k)] = n end
                    end
                end
                local itemMap = {}
                if type(inv) == "table" and type(inv.Items) == "table" then
                    for _, it in pairs(inv.Items) do
                        if type(it) == "table" and type(it.Name) == "string" then
                            itemMap[it.Name] = (itemMap[it.Name] or 0) + math.max(1, tonumber(it.Count) or 1)
                        end
                    end
                end

                local dropLines = {}
                local shinyDrops = {}
                local resolvedByName = {}
                local invUnits = (type(inv) == "table" and type(inv.Units) == "table") and inv.Units or nil

                if type(unitDrops) == "table" then
                    for _, u in ipairs(unitDrops) do
                        local uName, isShiny, traitStr = nil, false, nil
                        if type(u) == "string" then
                            local rec = invUnits and invUnits[u] or nil
                            if type(rec) == "table" then
                                uName = tostring(rec.UnitName or rec.Name or u)
                                isShiny = (rec.Shiny == true or rec.IsShiny == true)
                                traitStr = extractUnitRecordTrait(rec)
                            else
                                uName = u
                            end
                        elseif type(u) == "table" then
                            uName = tostring(u.UnitName or u.Name or "")
                            isShiny = (u.Shiny == true or u.IsShiny == true)
                            traitStr = extractUnitRecordTrait(u)
                            if type(u.UUID) == "string" and invUnits and type(invUnits[u.UUID]) == "table" then
                                local rec = invUnits[u.UUID]
                                if uName == "" then uName = tostring(rec.UnitName or rec.Name or u.UUID) end
                                if not isShiny then isShiny = (rec.Shiny == true or rec.IsShiny == true) end
                                if not traitStr then
                                    traitStr = extractUnitRecordTrait(rec)
                                end
                            end
                        end
                        if uName and uName ~= "" then
                            resolvedByName[uName] = (resolvedByName[uName] or 0) + 1
                            local suffix = traitStr and (" [" .. traitStr .. "]") or ""
                            if isShiny then
                                table.insert(shinyDrops, "SHINY " .. uName .. suffix)
                                table.insert(dropLines, "**SHINY Unit: " .. uName .. suffix .. "**")
                            else
                                table.insert(dropLines, "Unit: " .. uName .. suffix)
                            end
                        end
                    end
                end

                local currencyTotals = {}
                local itemTotals = {}
                local extraRewardLines = {}

                local function collectRewardPool(pool)
                    if type(pool) ~= "table" then return end
                    for cat, tbl in pairs(pool) do
                        if type(tbl) == "table" and (cat == "Currencies" or cat == "Items" or cat == "Units" or cat == "ShinyUnits") then
                            for k, v in pairs(tbl) do
                                local keyStr = tostring(k)
                                if cat == "Currencies" then
                                    local cnt = tonumber(v)
                                    if cnt and cnt > 0 then
                                        currencyTotals[keyStr] = (currencyTotals[keyStr] or 0) + cnt
                                    end
                                elseif cat == "Items" then
                                    local cnt = (type(v) == "number" and v > 0) and v
                                        or (type(v) == "table" and math.max(1, tonumber(v.Count or v.Amount) or 1))
                                        or 0
                                    if cnt > 0 then
                                        itemTotals[keyStr] = (itemTotals[keyStr] or 0) + cnt
                                    elseif type(v) == "string" and v ~= "" then
                                        table.insert(extraRewardLines, v)
                                    end
                                elseif cat == "ShinyUnits" then
                                    local cnt = (type(v) == "number" and v > 0) and v or 1
                                    local rem = cnt
                                    if resolvedByName[keyStr] and resolvedByName[keyStr] > 0 then
                                        local used = math.min(rem, resolvedByName[keyStr])
                                        resolvedByName[keyStr] = resolvedByName[keyStr] - used
                                        rem = rem - used
                                    end
                                    if rem > 0 then
                                        table.insert(shinyDrops, "SHINY " .. keyStr)
                                        local mult = rem > 1 and (" x" .. PoloskaWH.fmtInt(rem)) or ""
                                        table.insert(dropLines, "**SHINY Unit: " .. keyStr .. mult .. "**")
                                    end
                                elseif cat == "Units" then
                                    local cnt = (type(v) == "number" and v > 0) and v or ((type(v) == "string") and 1 or 0)
                                    local uKey = (type(v) == "string") and v or keyStr
                                    if resolvedByName[uKey] and resolvedByName[uKey] > 0 then
                                        local used = math.min(cnt, resolvedByName[uKey])
                                        resolvedByName[uKey] = resolvedByName[uKey] - used
                                        cnt = cnt - used
                                    end
                                    if cnt > 0 then
                                        local mult = cnt > 1 and (" x" .. PoloskaWH.fmtInt(cnt)) or ""
                                        table.insert(dropLines, "Unit: " .. uKey .. mult)
                                    end
                                end
                            end
                        end
                    end
                end
                collectRewardPool(rewards)
                collectRewardPool(starRewards)

                local rewardLines = {}
                local curOrder = { "Cursed Coin", "Gems", "Gold" }
                local seenCur = {}
                local function pushCurrency(k)
                    local amt = currencyTotals[k]
                    if not amt or amt <= 0 or seenCur[k] then return end
                    seenCur[k] = true
                    local owned = curMap[k]
                    local suffix = owned and (" **[" .. PoloskaWH.fmtInt(owned) .. "]**") or ""
                    table.insert(rewardLines, string.format("+%s %s%s", PoloskaWH.fmtInt(amt), k, suffix))
                end
                for _, k in ipairs(curOrder) do pushCurrency(k) end
                local restCur = {}
                for k in pairs(currencyTotals) do
                    if not seenCur[k] then table.insert(restCur, k) end
                end
                table.sort(restCur)
                for _, k in ipairs(restCur) do pushCurrency(k) end

                local xpNum = math.floor(xpGain)
                if xpNum > 0 then
                    table.insert(rewardLines, string.format("+%s Player EXP", PoloskaWH.fmtInt(xpNum)))
                end

                local itemPriority = {
                    ["JJK Capsule"] = 1,
                    ["TraitCrystal"] = 2,
                    ["Trait Crystal"] = 2,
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
                    local disp = PoloskaWH.formatItemName(k)
                    local owned = itemMap[k] or itemMap[disp]
                    local suffix = owned and (" **[" .. PoloskaWH.fmtInt(owned) .. "]**") or ""
                    table.insert(rewardLines, string.format("+%s %s%s", PoloskaWH.fmtInt(itemTotals[k]), disp, suffix))
                end
                for _, s in ipairs(extraRewardLines) do
                    table.insert(rewardLines, s)
                end

                local balLines = {}
                if cur and inv then
                    table.insert(balLines, "Cursed Coin: " .. PoloskaWH.fmtInt(curMap["Cursed Coin"] or 0))
                    table.insert(balLines, "JJK Capsule: " .. PoloskaWH.fmtInt(itemMap["JJK Capsule"] or 0))
                    if curMap.Gems ~= nil then
                        table.insert(balLines, "Gems: " .. PoloskaWH.fmtInt(curMap.Gems))
                    end
                    if curMap.Gold ~= nil then
                        table.insert(balLines, "Gold: " .. PoloskaWH.fmtInt(curMap.Gold))
                    end
                    local traitCrystals = itemMap["TraitCrystal"] or itemMap["Trait Crystal"]
                    if traitCrystals and traitCrystals > 0 then
                        table.insert(balLines, "Trait Crystal: " .. PoloskaWH.fmtInt(traitCrystals))
                    end
                end

                local rText = (#rewardLines > 0) and table.concat(rewardLines, "\n") or "No rewards reported"
                local dText = (#dropLines > 0) and table.concat(dropLines, "\n") or "None"
                local bText = (#balLines > 0) and table.concat(balLines, "\n") or nil
                return prof, rText, dText, bText, shinyDrops
            end

            -- Snapshot board & stats immediately at t=0 so in-place Restart can fire on frame 1 while Discord webhook delivers in parallel!
            local snapUnitsText = PoloskaWH.buildBoardUnitsText(cgState)
            local snapWins, snapLosses, snapWr = winsCount, lossesCount, wrPct
            local snapDiff, snapMaxW = matchDiff, matchMaxWaves
            local immediateLeaveReason = (alive and CONFIG.Enabled) and shouldAutoSummonNow(true) or nil

            matchFinishedHandled = true
            webhookSentForRun = false
            restartVotedForRun = false
            matchFinishedAt = os.clock()
            local myRun = runNumber

            local function voteRestartWhenReady(tag)
                if not (alive and CONFIG.Enabled and voteEvent) then return end
                local voteWaitEnd = os.clock() + 3.0
                while alive and runNumber == myRun and os.clock() < voteWaitEnd do
                    local vf = ReplicatedStorage:FindFirstChild("Votes")
                    local gf = vf and vf:FindFirstChild("GameFinish")
                    local pv = gf and gf:FindFirstChild("PlayerVote")
                    if pv and pv:FindFirstChild(LocalPlayer.Name) then
                        break
                    end
                    task.wait(0.03)
                end
                if alive and CONFIG.Enabled and runNumber == myRun and not restartVotedForRun then
                    restartVotedForRun = true
                    logLine((tag or "Instant EndGame") .. " -> voting GameFinish Restart")
                    pcall(function() voteEvent:FireServer("GameFinish", "Restart") end)
                    if won == true then
                        task.spawn(function()
                            pcall(autoClaimAllRewards, "match")
                        end)
                    end
                end
            end

            -- Fast path (normal farming, no Lobby escape): fire GameFinish Restart IMMEDIATELY (~0.03s) without waiting on Discord HTTPS!
            if not immediateLeaveReason and alive and CONFIG.Enabled then
                task.spawn(voteRestartWhenReady, "Fast EndGame")
            end

            task.spawn(function()
                -- Brief wait for DataAPIReplicator to sync newly awarded Cursed Coins, JJK Capsules & unitDrops
                task.wait(0.30)
                local prof, rewardText, dropsText, balText, shinyDrops = buildPoloskaSections()
                local hasShiny = (#shinyDrops > 0)
                local pingContent, pingAllowed = nil, nil
                if hasShiny then
                    local ping, allowed = PoloskaWH.getPingAndMentions(true)
                    local prefix = (type(ping) == "string" and ping ~= "") and (ping .. " ") or ""
                    pingContent = string.format("%s**SHINY DROP:** %s", prefix, table.concat(shinyDrops, ", "))
                    pingAllowed = allowed
                    logLine("!!! SHINY DROP DETECTED: " .. table.concat(shinyDrops, ", ") .. " !!!")
                end
                local outcomeWord = won and "VICTORY" or "DEFEAT"
                local fields = {}
                if balText and balText ~= "" then
                    table.insert(fields, { name = "Balances", value = PoloskaWH.truncateField(balText, 1024), inline = false })
                end
                table.insert(fields, { name = "Rewards", value = PoloskaWH.truncateField(rewardText, 1024), inline = false })
                table.insert(fields, { name = "Units / Equipment", value = PoloskaWH.truncateField(dropsText, 1024), inline = false })
                table.insert(fields, {
                    name = "Match stats",
                    value = table.concat({
                        "Time: **" .. timeStr .. "**",
                        "Damage: **" .. PoloskaWH.fmtInt(matchDmg) .. "**",
                        "Kills: **" .. PoloskaWH.fmtInt(matchKills) .. "**",
                        "Macro: `" .. PoloskaWH.getMacroLabel(snapDiff) .. "`",
                        string.format("Session: **%dW / %dL (%d%%)**", snapWins, snapLosses, snapWr),
                    }, "\n"),
                    inline = false,
                })
                table.insert(fields, { name = "Player", value = PoloskaWH.truncateField(PoloskaWH.buildPlayerText(prof), 1024), inline = false })
                table.insert(fields, { name = "Units", value = PoloskaWH.truncateField(snapUnitsText, 1024), inline = false })

                pcall(sendDiscordWebhookSync, {
                    title = hasShiny and ("SHINY DROP! " .. outcomeWord .. " - Anime Reborn") or (outcomeWord .. " - Anime Reborn"),
                    description = string.format("**Culling Games** - Wave %s/%d - Event - %s", tostring(w), snapMaxW, snapDiff),
                    color = hasShiny and 16766720 or (won and 0x57F287 or 0xED4245),
                    fields = fields,
                    footer = { text = "PoloskaHub" },
                }, pingContent, pingAllowed)
                if runNumber == myRun then
                    webhookSentForRun = true
                end

                if alive and CONFIG.Enabled then
                    local leaveReason = immediateLeaveReason or shouldAutoSummonNow(true)
                    if leaveReason then
                        requestLobbyEscape(leaveReason)
                    elseif runNumber == myRun and not restartVotedForRun then
                        voteRestartWhenReady("Webhook delivered")
                    end
                end
            end)
        end))
    end

    -- Bi-Directional Anti-Stall Turbo Gearbox:
    --   Gear 1 (W12-W99 normal): ChaosMode ON (AutoChaos=false!), ChaosEnemyCap = 100 -> 5s wave skips non-stop!
    --   Gear 2 (Safe 2x Opener W1-W11 with AutoSkip=true; OR W12+ Anti-Stall / Anti-Leak / LowRoster / NoAir 2x Burst with AutoSkip=false!)
    --   Gear 3 (Locked 2x Speed): Final Boss Wave (W100 / W35, AutoSkip=true) OR Emergency HP <= 18 (AutoSkip=false, recovers to Gear 2 if HP > 18)!
    local settingsEvent = events and events:FindFirstChild("SettingsEvent")
    local speedReqEvent = events and events:FindFirstChild("GameSpeedRequest")
    local function syncGearSettings(patch)
        if type(patch) ~= "table" then return end
        if type(ClientSettings) == "table" then
            for k, v in pairs(patch) do
                ClientSettings[k] = v
            end
        end
        if type(RuntimeState) == "table" and type(RuntimeState.ClientSettings) == "table" then
            for k, v in pairs(patch) do
                RuntimeState.ClientSettings[k] = v
            end
        end
        if settingsEvent then
            pcall(function() settingsEvent:FireServer(patch) end)
        end
    end

    local function setSpeed2xMode(targetGear, reasonText, allowAutoSkip)
        local wantSkip = (allowAutoSkip ~= false)
        speedGear = targetGear
        speedGearAutoSkip = wantSkip
        lastGearSwitchAt = os.clock()
        if targetGear == 2 then
            gear2Bursts = gear2Bursts + 1
        end
        syncGearSettings({
            ChaosMode = false,
            AutoChaos = false,
            AutoSkip = wantSkip,
            AutoSkipBeforeChaos = wantSkip,
            AutoSpeed2x = false,
        })
        task.delay(0.18, function()
            if alive and speedGear == targetGear and speedReqEvent then
                pcall(function() speedReqEvent:FireServer(2) end)
            end
        end)
        logLine(reasonText)
    end

    local function setChaos100Mode(reasonText)
        speedGear = 1
        speedGearAutoSkip = true
        lastGearSwitchAt = os.clock()
        stallHighSince = 0
        if speedReqEvent then
            pcall(function() speedReqEvent:FireServer(1) end)
        end
        task.delay(0.12, function()
            if alive and speedGear == 1 then
                syncGearSettings({
                    ChaosMode = true,
                    AutoChaos = false,
                    AutoSkip = true,
                    AutoSkipBeforeChaos = true,
                    AutoSpeed2x = false,
                    ChaosEnemyCap = 100,
                })
            end
        end)
        logLine(reasonText)
    end

    -- Guard against ChaosMode getting turned off mid-load (ONLY while speedGear == 1; calls setChaos100Mode directly!)
    local chaosSync = events and events:FindFirstChild("ChaosModeSync")
    if chaosSync and chaosSync:IsA("RemoteEvent") then
        trackConn(chaosSync.OnClientEvent:Connect(function(isChaosOn)
            if alive and CONFIG.Enabled and speedGear == 1 and (os.clock() - lastGearSwitchAt >= 3.0) and isChaosOn == false and canAct("forceChaosOn", 4.0) then
                setChaos100Mode("ChaosModeSync reported OFF -> re-enabling ChaosMode (Cap 100)")
            end
        end))
    end

    local function updateSpeedGear(started, wave, baseHp, combatCount, hybridCount, bossActive)
        if not settingsEvent or not started or wave < 1 then return end
        local now = os.clock()

        -- Hard (<=35W) Pure Hyper-Speedrun Fast Path:
        --   * W1-W34: Pure locked Chaos(100) + AutoSkip = true (ZERO Anti-Stall, Anti-Leak, Emergency 2x, LowRoster/NoAir brakes!)
        --   * W35 ONLY: Gear 3 Final 2x Finisher (no W36 to skip; 2x halves 30-mob + Kurourushi spawn/kill time!)
        if matchMaxWaves <= 35 then
            local chaosAttr = ReplicatedStorage:GetAttribute("ChaosModeOn")
            if wave < matchMaxWaves then
                if (not hardChaosInit) or speedGear ~= 1 then
                    hardChaosInit = true
                    setChaos100Mode(string.format("Hard Hyper-Chaos(100) LOCKED (W%d)", wave))
                elseif (now - lastGearSwitchAt >= 2.0) and canAct("ensureChaos", 2.5) then
                    local okSpd, curSpd = false, nil
                    if GameStore then
                        okSpd, curSpd = pcall(GameStore.get, "GameSpeed")
                    end
                    local localSkipMismatch = (type(ClientSettings) == "table" and ClientSettings.AutoSkip ~= true)
                    if chaosAttr ~= true or localSkipMismatch or (okSpd and tonumber(curSpd) and tonumber(curSpd) > 1) then
                        setChaos100Mode(string.format("Hard Hyper-Chaos(100) Re-sync (W%d)", wave))
                    end
                end
            else
                if (speedGear ~= 3 or (not speedGearAutoSkip)) and canAct("speedGear", 1.0) then
                    setSpeed2xMode(3, string.format("Hard W%d Final 2x Finisher", wave), true)
                elseif (now - lastGearSwitchAt >= 2.0) and canAct("ensure2x", 2.0) then
                    local okSpd, curSpd = false, nil
                    if GameStore then
                        okSpd, curSpd = pcall(GameStore.get, "GameSpeed")
                    end
                    local localSkipMismatch = (type(ClientSettings) == "table" and ClientSettings.AutoSkip ~= true)
                    if chaosAttr == true or localSkipMismatch then
                        syncGearSettings({
                            ChaosMode = false,
                            AutoChaos = false,
                            AutoSkip = true,
                            AutoSkipBeforeChaos = true,
                            AutoSpeed2x = false,
                        })
                        if chaosAttr == true and speedReqEvent then
                            task.delay(0.25, function()
                                if alive and speedGear == 3 and speedReqEvent then
                                    pcall(function() speedReqEvent:FireServer(2) end)
                                end
                            end)
                        elseif speedReqEvent and okSpd and (tonumber(curSpd) or 1) < 2 then
                            pcall(function() speedReqEvent:FireServer(2) end)
                        end
                    elseif speedReqEvent and okSpd and (tonumber(curSpd) or 1) < 2 then
                        pcall(function() speedReqEvent:FireServer(2) end)
                    end
                end
            end
            return
        end

        local aliveMobs = countAliveEnemies()
        local cCount = tonumber(combatCount) or 6
        local hCount = tonumber(hybridCount) or 0

        -- Track ACTUAL real-time BaseHP drops so an early scratch NEVER permanently traps W20-W99 in slow 2x!
        if baseHp < lastSeenBaseHp then
            lastHpDropAt = now
        end
        lastSeenBaseHp = baseHp

        -- Low-roster W42-W78 safety (<=5 Mythics: 42->22 no-skip Gear 2) + No-Air W65-W92 safety (0 Hybrids vs Flyers: clean no-skip Gear 2!)
        local lowRosterMid = (wave >= 42 and wave <= 78 and cCount <= 5)
        local noAirMid = (wave >= 65 and wave <= 92 and hCount == 0)
        local lowRosterBoss = (bossActive == true) and ((wave >= 58 and wave <= 64 and cCount <= 5) or (wave >= 78 and wave <= 84 and cCount <= 6))
        local stallThresh = (lowRosterMid or noAirMid) and 42 or CONFIG.ChaosStallEnemies
        local resumeThresh = (lowRosterMid or noAirMid) and 22 or CONFIG.ChaosResumeEnemies

        if aliveMobs >= stallThresh then
            if stallHighSince == 0 then
                stallHighSince = now
            end
        else
            stallHighSince = 0
        end

        local leakHpAllowed = (matchMaxWaves > 35) or (baseHp <= 55)
        local activeLeak = leakHpAllowed and (lastHpDropAt > 0 and (now - lastHpDropAt) <= 4.0)
        local leakQuiet = (not leakHpAllowed) or (lastHpDropAt == 0) or ((now - lastHpDropAt) >= ((matchMaxWaves <= 35) and 6.0 or 10.0))

        -- W1..(effectiveChaosStartWave-1): Safe 2x Opener (skipped on Hard <=35W where effectiveChaosStartWave=1; W1-W11 on Extreme; AutoSkip ON, Chaos OFF)
        if wave < effectiveChaosStartWave then
            if (speedGear ~= 2 or not speedGearAutoSkip) and canAct("speedGear", 2.0) then
                setSpeed2xMode(2, string.format("Gear 2 Safe 2x Opener (W%d/%d, HP:%d)", wave, effectiveChaosStartWave - 1, baseHp), true)
            end
        -- Gear 3 (Locked 2x): Final Boss Wave (W100 Extreme / W35 Hard Kurourushi) OR Emergency HP <= 18 (AutoSkip OFF!)
        -- Chaos(100) stays ON through W34 on Hard (and W99 on Extreme); hold AutoSkip OFF if pre-final boss wave has >= 25 alive mobs.
        elseif wave >= finalBossWave or baseHp <= CONFIG.Emergency2xHp then
            local wantBossSkip = (wave >= matchMaxWaves) or (wave >= finalBossWave and aliveMobs < 25 and baseHp > CONFIG.Emergency2xHp)
            if (speedGear ~= 3 or speedGearAutoSkip ~= wantBossSkip) and canAct("speedGear", 2.5) then
                setSpeed2xMode(3, string.format("Gear 3 LOCKED 2x (W%d, HP:%d, Mobs:%d, Skip:%s)", wave, baseHp, aliveMobs, tostring(wantBossSkip)), wantBossSkip)
            end
        elseif speedGear == 3 then
            -- Gear 3 -> Gear 2 recovery if HP recovered above Emergency2xHp before Final Boss Wave
            if (now - lastGearSwitchAt >= 5.0) and canAct("speedGear", 2.0) then
                setSpeed2xMode(2, string.format("Gear 3 -> Gear 2 Recovery (W%d, HP:%d, Mobs:%d)", wave, baseHp, aliveMobs), false)
            end
        elseif speedGear == 1 then
            local stalled = (stallHighSince > 0 and (now - stallHighSince) >= ((lowRosterMid or noAirMid) and 2.0 or 3.5))
            local minHold = (activeLeak or lowRosterBoss or noAirMid) and 3.0 or 8.0
            if (stalled or activeLeak or lowRosterBoss or noAirMid) and (now - lastGearSwitchAt >= minHold) and canAct("speedGear", 2.0) then
                local why = activeLeak and "Anti-Leak" or (noAirMid and "NoAir-Flyers" or (lowRosterBoss and "LowRoster-Boss" or (lowRosterMid and "LowRoster-Pileup" or "Anti-Stall")))
                -- Disable AutoSkip during W12+ Gear 2 safety pauses so new waves stop stacking on top of the backlog!
                setSpeed2xMode(2, string.format("Gear 2 %s 2x NoSkip (W%d, U:%d, H:%d, Mobs:%d, HP:%d)", why, wave, cCount, hCount, aliveMobs, baseHp), false)
            end
        elseif speedGear == 2 then
            -- Ensure W12+ Gear 2 drops AutoSkip OFF if still active from opener during lowRoster/noAir/leak/stall
            if speedGearAutoSkip and (lowRosterMid or noAirMid or lowRosterBoss or activeLeak or aliveMobs >= stallThresh) and canAct("speedGear", 2.0) then
                setSpeed2xMode(2, string.format("Gear 2 NoSkip Guard (W%d, U:%d, H:%d, Mobs:%d)", wave, cCount, hCount, aliveMobs), false)
            else
                -- As soon as ChaosStartWave+ is reached (and any pileup/leak/low-roster/no-air condition is cleared), shift RIGHT BACK into Chaos(100)!
                local holdDone = (lastGearSwitchAt == 0) or (now - lastGearSwitchAt >= 6.0)
                if (not lowRosterBoss) and (not noAirMid) and aliveMobs <= resumeThresh and leakQuiet and baseHp > CONFIG.Emergency2xHp and holdDone and canAct("speedGear", 2.0) then
                    setChaos100Mode(string.format("Gear 1 Chaos(100) Active (W%d, Mobs:%d, HP:%d)", wave, aliveMobs, baseHp))
                end
            end
        end

        -- Keep GameSpeed, ChaosModeOn attribute, AND local ClientSettings.AutoSkip synced with active gear
        local chaosAttr = ReplicatedStorage:GetAttribute("ChaosModeOn")
        if (speedGear == 2 or speedGear == 3) and speedReqEvent and GameStore and (now - lastGearSwitchAt >= 2.0) and canAct("ensure2x", 2.5) then
            local okSpd, curSpd = pcall(GameStore.get, "GameSpeed")
            local localSkipMismatch = (type(ClientSettings) == "table" and ClientSettings.AutoSkip ~= speedGearAutoSkip)
            if chaosAttr == true or localSkipMismatch then
                syncGearSettings({
                    ChaosMode = false,
                    AutoChaos = false,
                    AutoSkip = speedGearAutoSkip,
                    AutoSkipBeforeChaos = speedGearAutoSkip,
                    AutoSpeed2x = false,
                })
                if chaosAttr == true then
                    task.delay(0.25, function()
                        if alive and (speedGear == 2 or speedGear == 3) and speedReqEvent then
                            pcall(function() speedReqEvent:FireServer(2) end)
                        end
                    end)
                end
            elseif okSpd and (tonumber(curSpd) or 1) < 2 then
                pcall(function() speedReqEvent:FireServer(2) end)
            end
        elseif speedGear == 1 and GameStore and (now - lastGearSwitchAt >= 5.0) and canAct("ensureChaos", 8.0) then
            local okSpd, curSpd = pcall(GameStore.get, "GameSpeed")
            if (okSpd and tonumber(curSpd) and tonumber(curSpd) > 1) or chaosAttr ~= true then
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
            task.wait(0.015)
        end
        return result
    end

    -- Zero-Latency Event-Driven Wave Skipper + 5.00s Proactive Chaos Timer (never blocked by main-loop cgInvoke/placeUnit yields!)
    local lastFastSkipAt = 0
    local function fireInstantSkip()
        if not (alive and CONFIG.Enabled and speedGearAutoSkip and Packets and Packets.SkipVoteRequest) then return end
        local now = os.clock()
        if (now - lastFastSkipAt) < 0.08 then return end
        if GameStore then
            local okFin, fin = pcall(GameStore.get, "GameFinished")
            if okFin and fin == true then return end
            local okSt, st = pcall(GameStore.get, "GameStarted")
            if okSt and st ~= true then return end
        end
        lastFastSkipAt = now
        pcall(function() Packets.SkipVoteRequest:Fire(true) end)
    end

    if Packets and Packets.SkipVoteState and Packets.SkipVoteState.OnClientEvent then
        trackConn(Packets.SkipVoteState.OnClientEvent:Connect(function(stateStr)
            if stateStr == "CanSkip" then
                fireInstantSkip()
            end
        end))
    end
    if GameStore and type(GameStore.changed) == "function" then
        pcall(function()
            trackConn(GameStore.changed("CanSkip"):Connect(function(v)
                if v == true then
                    fireInstantSkip()
                end
            end))
        end)
        pcall(function()
            trackConn(GameStore.changed("CurrentWave"):Connect(function(w)
                local wn = tonumber(w) or 0
                if wn > 0 then
                    waveStartClock = os.clock()
                end
            end))
        end)
    end
    task.spawn(function()
        while alive do
            task.wait(0.05)
            if alive and CONFIG.Enabled and speedGearAutoSkip and Packets and Packets.SkipVoteRequest and GameStore then
                local okFin, fin = pcall(GameStore.get, "GameFinished")
                local okSt, st = pcall(GameStore.get, "GameStarted")
                if not (okFin and fin == true) then
                    if not (okSt and st == true) then
                        if canAct("bgStartVote", 0.35) then
                            if Packets.StartVoteRequest then
                                pcall(function() Packets.StartVoteRequest:Fire() end)
                            end
                            if gameStartVoteEvent and gameStartVoteEvent:IsA("RemoteEvent") then
                                pcall(function() gameStartVoteEvent:FireServer(true) end)
                            end
                        end
                    else
                        local okSkip, cs = pcall(GameStore.get, "CanSkip")
                        if okSkip and cs == true then
                            fireInstantSkip()
                        elseif speedGear == 1 then
                            local okW, cw = pcall(GameStore.get, "CurrentWave")
                            local wn = (okW and tonumber(cw)) or 0
                            local elapsedWave = os.clock() - waveStartClock
                            if wn >= 1 and wn < matchMaxWaves and elapsedWave >= 4.98 and (lastProactiveSkipWave ~= wn or elapsedWave >= 5.25) and countAliveEnemies() < 100 then
                                lastProactiveSkipWave = wn
                                fireInstantSkip()
                            end
                        end
                    end
                end
            end
        end
    end)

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
        local prof = getLocalProfile()
        if prof then
            local ok, sb = pcall(function() return prof:GetField("Slotbar") end)
            if ok and type(sb) == "table" then return sb end
        end
        if not DataAccessClient then return {} end
        local ok, sb = callIdentity2(function()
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
        local boost = localUpgradeBoost[model]
        if boost then
            if lvl >= boost.lvl or os.clock() >= boost.untilAt then
                localUpgradeBoost[model] = nil
            else
                lvl = boost.lvl
            end
        end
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

    local function getLiveRangeStuds(m)
        if BuffLib and type(BuffLib.GetRangeScaled) == "function" then
            local okR, r = pcall(function() return BuffLib:GetRangeScaled(m) end)
            if okR and type(r) == "number" and r > 0 then
                return r
            end
        end
        local cfg = m:FindFirstChild("configuration")
        local rVal = cfg and cfg:FindFirstChild("Range")
        if rVal and tonumber(rVal.Value) and tonumber(rVal.Value) > 0 then
            return tonumber(rVal.Value) * RANGE_TO_STUDS
        end
        local udata = UNIT_DATA[m.Name]
        return ((udata and udata.maxRange) or 30) * RANGE_TO_STUDS
    end

    local function isSpecialAbilityReady(m)
        local cfg = m:FindFirstChild("configuration")
        local spec = cfg and cfg:FindFirstChild("SpecialAbility")
        if not (spec and type(spec.Value) == "string" and spec.Value ~= "") then
            return false
        end
        local cdApi = RuntimeState and RuntimeState.SpecialAbilitiesCD
        local saReg = RegistryAPI and RegistryAPI.registry and RegistryAPI.registry.SpecialAbilities
        local ab = saReg and saReg[spec.Value]
        if cdApi and type(cdApi.CheckCD) == "function" and ab then
            local okCd, ready = pcall(cdApi.CheckCD, m, ab)
            if okCd then return ready == true end
        end
        return true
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

    local _rayCache = {}
    local _cachedGroundFolder = nil
    local _cachedAirFolder = nil

    local function refreshPlacementFolders()
        if not (_cachedGroundFolder and _cachedGroundFolder.Parent == Workspace) then
            _cachedGroundFolder = Workspace:FindFirstChild("GroundPlacements")
        end
        if not (_cachedAirFolder and _cachedAirFolder.Parent == Workspace) then
            _cachedAirFolder = Workspace:FindFirstChild("AirPlacements")
        end
        return _cachedGroundFolder, _cachedAirFolder
    end

    local function makePlacementRayParams(placementType)
        local g, a = refreshPlacementFolders()
        local key = placementType or "Ground"
        local entry = _rayCache[key]
        if not entry then
            local rp = RaycastParams.new()
            rp.FilterType = Enum.RaycastFilterType.Include
            rp.IgnoreWater = true
            entry = { rp = rp, g = nil, a = nil }
            _rayCache[key] = entry
        end
        local wantG = (key == "Ground" or key == "Hybrid") and g or nil
        local wantA = (key == "Air" or key == "Hybrid") and a or nil
        if entry.g ~= wantG or entry.a ~= wantA then
            local list = {}
            if wantG then table_insert(list, wantG) end
            if wantA then table_insert(list, wantA) end
            entry.rp.FilterDescendantsInstances = list
            entry.g = wantG
            entry.a = wantA
        end
        return entry.rp
    end

    local function isSpotBlacklisted(x, z)
        local key = tostring(math_round(x * 2)) .. ":" .. tostring(math_round(z * 2))
        local exp = badSpots[key]
        if exp and exp > os_clock() then return true end
        if exp then badSpots[key] = nil end
        return false
    end

    local function blacklistSpot(pos)
        local key = tostring(math_round(pos.X * 2)) .. ":" .. tostring(math_round(pos.Z * 2))
        badSpots[key] = os_clock() + 20
    end

    local _DOWN_RAY_VEC = Vector3_new(0, -180, 0)
    local _UP1_VEC = Vector3_new(0, 1, 0)
    local function validateSpotAt(x, z, baseY, radius, height, placementType, rayParams)
        if isSpotBlacklisted(x, z) then return nil end
        local origin = Vector3_new(x, baseY + (placementType == "Air" and 34 or 16), z)
        local hit = Workspace:Raycast(origin, _DOWN_RAY_VEC, rayParams)
        if not hit or not hit.Instance or hit.Instance.Name ~= "PlacementArea" then
            return nil
        end
        local gFolder, aFolder = refreshPlacementFolders()
        local parent = hit.Instance.Parent
        local isG = (gFolder ~= nil and parent == gFolder)
        local isA = (aFolder ~= nil and parent == aFolder)
        if placementType == "Ground" and not isG then return nil end
        if placementType == "Air" and not isA then return nil end
        if placementType == "Hybrid" and not (isG or isA) then return nil end

        local pos = hit.Position
        if PlacementCheck and type(PlacementCheck.check) == "function" then
            local ok, valid = pcall(PlacementCheck.check, pos + _UP1_VEC, radius, height, placementType)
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
                    w = (pt.t <= 0.22) and 2.10 or ((pt.t <= 0.42) and 1.25 or 0.55)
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
            --   Band 0 (0.01..0.25): Spawn speedrun zone (Itadori #1-2, Sukuna #1, Yuta #1, front AoE Mythics)
            --   Band 1 (0.25..0.40): Front-Mid overlap (Gojo [Reborn] 62.5r, Geto #1-2 for 150-spirit KillInRange, Itadori #3, Toji #2)
            --   Band 2 (0.40..0.64): PRIME S-CHICANE (geometric center hits 2 road legs -> Toji #1, Todo, Nobara, Megumi, Geto #3!)
            --   Band 3 (0.64..0.88): Back Corridor (Rares/Legs & late overflow!)
            if pt.t >= 0.01 and pt.t <= 0.88 then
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
                                        t = pt.t,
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
                                            t = pt.t,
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
                for _, r in ipairs({ 4.5, 5.6, 6.8, 8.0, 9.0 }) do
                    for a = 0, 23 do
                        local ang = (a / 24) * math.pi * 2
                        local cx = anchorPos.X + math.cos(ang) * r
                        local cz = anchorPos.Z + math.sin(ang) * r
                        local dPath = distToPathXZ(cx, cz)
                        if dPath >= 6.8 and dPath <= 16.0 then
                            local valid = validateSpotAt(cx, cz, anchorPos.Y, radius, height, "Ground", rayParams)
                            if valid then
                                local dRealPath = distToPathXZ(valid.X, valid.Z)
                                local dAnchor = Vector2.new(valid.X - anchorPos.X, valid.Z - anchorPos.Z).Magnitude
                                if dRealPath >= 6.8 and dAnchor <= 9.2 then
                                    local sc = (10 - dAnchor) * 4 + (16 - math.abs(dRealPath - 10.5)) * 2.5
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
        if matchMaxWaves <= 35 then
            -- Hard (<=35W): Front-Loaded Band 0/1 Spawn Killbox (melts Flyers, Elites & W35 Kurourushi near spawn so mobs NEVER walk idle to Band 2!)
            if unitName == "Itadori [Evo]" then
                -- #1 & #2 -> Band 0 (Spawn Gate double-hammer!), #3+ -> Band 1 (Crosswalk Bend 0.25..0.40)!
                wantBand = (sameNameCount <= 1) and 0 or 1
            elseif unitName == "Gojo [Reborn]" then
                -- 62.5-stud massive radius from Band 1 covers t=0.00 Spawn Gate all the way through Band 2!
                wantBand = 1
            elseif unitName == "Nobara [Evo]" then
                -- #1 covers Spawn-Front (0.12..0.30), #2 covers Mid-Bend (0.36..0.54), #3+ covers S-Chicane (0.58..0.72)!
                wantBand = (sameNameCount == 0) and 0 or ((sameNameCount == 1) and 1 or 2)
            elseif HYBRID_UNITS[unitName] then
                -- Anti-Air Hybrids (Toji, Todo, Megumi, Geto): #1 -> Band 1 (0.25..0.40), #2 -> Band 0 (Spawn Anti-Air!), #3+ -> Band 2 backstop!
                wantBand = (sameNameCount == 0) and 1 or ((sameNameCount == 1) and 0 or 2)
            else
                -- Ground AoE wave-clearers (Sukuna, Yuta, Mahito, Jogo, Nanami): Band 0/1 for hyper-fast W1-W34 spawn-clear!
                wantBand = (sameNameCount % 2 == 0) and 0 or 1
            end
        elseif uTier < 70 then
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
            -- Extreme (100W): #1 & #2 lock Spawn Killbox (Band 0); #3 locks Crosswalk (Band 1); #4 joins Band 2 (BestoFrendo synergy with Todo!)
            wantBand = (sameNameCount <= 1) and 0 or ((sameNameCount == 2) and 1 or 2)
        elseif unitName == "Nobara [Evo]" then
            -- Hairpin nail separation: place Nobaras in disjoint t segments (#1: 0.14..0.30, #2: 0.42..0.56, #3+: 0.62..0.72)
            -- so overlapping Nobaras NEVER trigger 0-damage Hairpin nail lockout!
            wantBand = (sameNameCount == 0) and 0 or 2
        elseif HYBRID_UNITS[unitName] then
            -- Anti-Air Hybrids (Todo, Megumi-Nue): own Band 2 Prime S-Chicane FIRST so 1.5x-speed Flying Kurourushi NEVER slips past!
            local m = sameNameCount % 3
            wantBand = (m == 0) and 2 or ((m == 1) and 1 or 2)
        else
            -- AoE Ground Mythics (Mahito, Jogo, Nanami): Spawn Killbox (Band 0) & Front-Mid (Band 1) to speed-clear W12-W99!
            wantBand = (#combatPlaced % 2 == 0) and 0 or 1
        end

        local existingNobaras = {}
        local nobaraMinT, nobaraMaxT = 0.14, 0.30
        if unitName == "Nobara [Evo]" then
            for _, m in ipairs(combatPlaced) do
                if m.Name == "Nobara [Evo]" then
                    table.insert(existingNobaras, m:GetPivot().Position)
                end
            end
            if matchMaxWaves <= 35 then
                if sameNameCount == 0 then
                    nobaraMinT, nobaraMaxT = 0.12, 0.30
                elseif sameNameCount == 1 then
                    nobaraMinT, nobaraMaxT = 0.36, 0.54
                else
                    nobaraMinT, nobaraMaxT = 0.58, 0.72
                end
            elseif sameNameCount == 0 then
                nobaraMinT, nobaraMaxT = 0.14, 0.30
            elseif sameNameCount == 1 then
                nobaraMinT, nobaraMaxT = 0.42, 0.56
            else
                nobaraMinT, nobaraMaxT = 0.62, 0.72
            end
        end

        -- Special Besto Frendo synergy: keep Todo & Itadori mutually inside each other's range (scans across bands!)
        local bestoPartnerPos = nil
        local bestoMaxDist = baseStuds
        if hasAugment("BestoFrendo") and (unitName == "Todo [Evo]" or unitName == "Itadori [Evo]") then
            local wantName = (unitName == "Todo [Evo]") and "Itadori [Evo]" or "Todo [Evo]"
            for _, m in ipairs(combatPlaced) do
                if m.Name == wantName then
                    bestoPartnerPos = m:GetPivot().Position
                    local partnerRange = getLiveRangeStuds(m)
                    bestoMaxDist = math.min(baseStuds, partnerRange)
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
            --   1) 2-stud splash stun per glob -> heavy penalty if closer than 3.6 studs to ANY existing unit (BOTH Hard & Extreme!)
            --   2) 40-stud 3-target barrage -> penalize stacking >3 high-tier carries within 36 studs (Extreme 100W only!)
            local nearbyHighTier = 0
            local tooCloseSplash = false
            for _, m in ipairs(combatPlaced) do
                local mp = m:GetPivot().Position
                local d2 = Vector2.new(mp.X - valid.X, mp.Z - valid.Z).Magnitude
                if d2 < 3.6 then
                    tooCloseSplash = true
                end
                if matchMaxWaves > 35 and d2 < 36 and getUnitTier(m.Name) >= 80 then
                    nearbyHighTier = nearbyHighTier + 1
                end
            end
            if tooCloseSplash then
                score = score - 45 -- Prevents 1 Acid Barrage glob from double-stunning adjacent carries!
            end
            if matchMaxWaves > 35 and nearbyHighTier >= 3 then
                score = score - (nearbyHighTier - 2) * 16
            end

            -- Nobara [Evo] Hairpin separation & exit-detonation guard:
            -- Enforce d >= maxStuds * 1.4 between Nobaras so each nails enemies AFTER prior Hairpin exit-detonation clears!
            if unitName == "Nobara [Evo]" then
                local minNobDist = math.huge
                for _, np in ipairs(existingNobaras) do
                    local dn = Vector2.new(np.X - valid.X, np.Z - valid.Z).Magnitude
                    if dn < minNobDist then minNobDist = dn end
                end
                if #existingNobaras > 0 then
                    if minNobDist < maxStuds then
                        score = score - 900
                    elseif minNobDist < maxStuds * 1.4 then
                        score = score - 550
                    else
                        score = score + 160
                    end
                end
                -- Avoid covering base exit (t >= 0.92) where Removed=true skips Hairpin exit detonation!
                local r2Max = maxStuds * maxStuds
                for _, pt in ipairs(sampledPath) do
                    if pt.t >= 0.92 then
                        local dx = pt.pos.X - valid.X
                        local dz = pt.pos.Z - valid.Z
                        if (dx * dx + dz * dz) <= r2Max then
                            score = score - 250
                            break
                        end
                    end
                end
            end

            if hasRule("LoneWolf") then
                local crowded = false
                for _, m in ipairs(placedModels) do
                    local mp = m:GetPivot().Position
                    local allyData = UNIT_DATA[m.Name]
                    local allyMaxStuds = math.max(((allyData and allyData.maxRange) or 30) * RANGE_TO_STUDS, getLiveRangeStuds(m))
                    if Vector2.new(mp.X - valid.X, mp.Z - valid.Z).Magnitude <= math.max(maxStuds, allyMaxStuds) then
                        crowded = true
                        break
                    end
                end
                if not crowded then score = score + 40 end
            end

            if bestoPartnerPos then
                local dp = Vector2.new(bestoPartnerPos.X - valid.X, bestoPartnerPos.Z - valid.Z).Magnitude
                if dp <= bestoMaxDist then
                    score = score + 140
                end
            end

            return score
        end

        -- Fast path: evaluate pre-cached curb-hugging Ground OR Air rooftop spots (< 4ms!), preferring wantBand/segment first!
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
                    local p = item.pos
                    local allowItem = (item.dist <= maxAllowedDistFromPath)
                    if allowItem and unitName == "Nobara [Evo]" and (item.t or 1) > 0.72 then
                        allowItem = false
                    end
                    local inPref = (item.band == wantBand)
                    if unitName == "Nobara [Evo]" then
                        local itT = item.t or 0.5
                        inPref = (itT >= nobaraMinT and itT <= nobaraMaxT)
                    elseif bestoPartnerPos then
                        -- BestoFrendo scans across ALL bands for spots mutually within partner range!
                        inPref = (Vector2.new(p.X - bestoPartnerPos.X, p.Z - bestoPartnerPos.Z).Magnitude <= bestoMaxDist)
                    end
                    if allowItem and (not onlyPreferred or inPref) then
                        if not isSpotBlacklisted(p.X, p.Z) then
                            local okChk = true
                            if PlacementCheck and type(PlacementCheck.check) == "function" then
                                local ok, valid = pcall(PlacementCheck.check, p + Vector3.new(0, 1, 0), radius, height, placementType)
                                okChk = (ok and valid == true)
                            end
                            if okChk then
                                local sc = scoreSpot(p, inPref, item.dist)
                                if sc then
                                    checkedValid = checkedValid + 1
                                    if sc > bestScore then
                                        bestScore = sc
                                        bestPos = p
                                    end
                                    if unitName ~= "Nobara [Evo]" and (not bestoPartnerPos) and checkedValid >= 48 then
                                        break
                                    end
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
            local minT = (placementType == "Air" and unitName ~= "Nobara [Evo]" and wantBand == 2) and 0.34 or 0.05
            local maxT = (unitName == "Nobara [Evo]") and 0.72 or 0.96
            for i = 1, #sampledPath, 2 do
                local pt = sampledPath[i]
                if pt.t >= minT and pt.t <= maxT then
                    local ptBand = (pt.t <= 0.25) and 0 or ((pt.t <= 0.40) and 1 or ((pt.t <= 0.64) and 2 or 3))
                    local inPref = (unitName == "Nobara [Evo]") and (pt.t >= nobaraMinT and pt.t <= nobaraMaxT) or (ptBand == wantBand)
                    for _, dist in ipairs(scanDists) do
                        for a = 0, 7 do
                            local ang = (a / 8) * math.pi * 2
                            local cx = pt.pos.X + math.cos(ang) * dist
                            local cz = pt.pos.Z + math.sin(ang) * dist
                            local valid = validateSpotAt(cx, cz, pt.pos.Y, radius, height, placementType, rayParams)
                            if valid then
                                local dPath = distToPathXZ(valid.X, valid.Z)
                                local sc = scoreSpot(valid, inPref, dPath)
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
                                local allowFinal = true
                                if unitName == "Nobara [Evo]" and #sampledPath > 0 then
                                    local nearT, bestD2 = 0.5, math.huge
                                    for _, pt in ipairs(sampledPath) do
                                        local dx = pt.pos.X - valid.X
                                        local dz = pt.pos.Z - valid.Z
                                        local d2 = dx * dx + dz * dz
                                        if d2 < bestD2 then
                                            bestD2 = d2
                                            nearT = pt.t
                                        end
                                    end
                                    if nearT > 0.72 then allowFinal = false end
                                end
                                if allowFinal then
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
        end

        return bestPos
    end

    local function placeUnitFromSlot(slotKey, unitName, uuid, pos)
        if not (unitEvent and pos) then return nil end
        local knownSet = {}
        local before = 0
        for _, m in ipairs(getOwnedPlacedModels()) do
            knownSet[m] = true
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
        while os.clock() - t0 < 0.75 do
            local after = 0
            local newest = nil
            for _, m in ipairs(getOwnedPlacedModels()) do
                if m:GetAttribute("UUID") == uuid or m.Name == unitName then
                    after = after + 1
                    if not knownSet[m] then
                        newest = m
                    end
                end
            end
            if after > before then
                logLine(string.format("Placed %s (%s) at (%.0f, %.0f)", unitName, slotKey, pos.X, pos.Z))
                return newest or true
            end
            task.wait(0.02)
        end

        blacklistSpot(pos)
        return nil
    end

    -- ============================================================================
    -- 8. CURSED TABLET & ROGUELIKE BRAIN (SP + FREE ORBS + SOULS + RULES + AUGS)
    -- ============================================================================
    local function processFreeCullingActions(placedModels)
        if not (cgState and cgState.active) then return false end
        local syncPlaced = getSyncPlacedMap()

        -- 1. Prep Ready Vote (instant start between waves)
        if cgState.phase == "Prep" and not cgState.voted and canAct("prepVote", 0.35) then
            local res = cgInvoke({ action = "Vote" })
            if res.ok then
                cgState.voted = true
                logLine("Voted READY (skipped prep)")
            end
        end

        -- 2. Full AutoRemove for Rare / Epic / Legendary from Wave 1 (batched in 1 pass so W1 never wastes 3 ticks!):
        --    With Zero-RNG 3x Itadori [Evo], Takuma (36.7 DPS), Inumaki (31.2 DPS) & Maki (78.9 DPS)
        --    are never needed -> saves 87,000 Yen, saves 6-9 Trait Orbs & keeps 100% of map spots Mythic/Secret/Exclusive/Reborn!
        if type(cgState.autoRemove) ~= "table" then
            cgState.autoRemove = {}
        end
        local autoRem = cgState.autoRemove
        for _, rarity in ipairs({ "Rare", "Epic", "Legendary" }) do
            if table.find(autoRem, rarity) == nil and canAct("autoRem_" .. rarity, 1.5) then
                local res = cgInvoke({ action = "AutoRemove", rarity = rarity })
                if res.ok then
                    if table.find(autoRem, rarity) == nil then
                        table.insert(autoRem, rarity)
                    end
                    logLine("Enabled AutoRemove: " .. rarity)
                end
            end
        end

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
        --    HIGH-THROUGHPUT SAFE LADDER (rolls up to 4 orbs/tick with 3.5s cgSync lock-preservation so Paladin/Miracle is NEVER overwritten!):
        --      * Guards W31-W35 Hard (<4 orbs) & W95-W99 Extreme (<5 orbs) against breaking Demon/Slayer right before Kurourushi.
        local orbsAvail = tonumber(cgState.orbs) or 0
        local function effectiveTraitOf(p)
            local lock = p and p.iuuid and localTraitLock[p.iuuid]
            if lock and (os.clock() - lock.setAt) < 3.5 then
                return lock.trait
            end
            return p and p.trait or ""
        end
        local rolledAnyOrb = false
        if orbsAvail > 0 and type(cgState.placed) == "table" and #cgState.placed > 0 and canAct("useOrb", 0.08) then
            local wave = getWave()
            for _ = 1, math.min(4, orbsAvail) do
                orbsAvail = tonumber(cgState.orbs) or 0
                if orbsAvail <= 0 then break end
                local target = nil
                local lateGuard = ((matchMaxWaves <= 35) and (wave >= 31 and orbsAvail < 4)) or ((matchMaxWaves > 35) and (wave >= (matchMaxWaves - 5) and orbsAvail < 5))

                -- Stage 0 (Extreme 100W only — ZERO Trait Orbs wasted on Speedwagon on Hard <=35W!):
                -- burn first 4-6 low-cap orbs onto Speedwagon FIRST, but NEVER leave Itadori #1 traitless past W11!
                if matchMaxWaves > 35 then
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
                end

                -- On Hard (<=35W), check whether all placed core carries (tier >= 83) already have Paladin+ (>= 84)
                -- so L0 Ground fillers (Nanami/Mahito/Jogo < 83) NEVER steal early/mid Trait Orbs from Itadori & core Hybrids!
                local allHardCoresPaladin = true
                if matchMaxWaves <= 35 then
                    for _, p in ipairs(cgState.placed) do
                        if not p.economy and getUnitTier(p.unit) >= 83 then
                            if getTraitScore(effectiveTraitOf(p), p.unit) < 84 then
                                allHardCoresPaladin = false
                                break
                            end
                        end
                    end
                end

                -- Stage 1a: every Mythic+ combat unit (>=70) gets strong Mythical+ baseline (Slayer 75 / Demon 78 / Paladin 84 / Miracle* 90+)
                -- Hard (<=35W): skip Ground fillers (<83) until ALL core carries (>=83) already have Paladin+ (>=84), and prioritize higher-level carries!
                if not target then
                    local bestPri = -1
                    local stage1aMinTier = (matchMaxWaves <= 35 and not allHardCoresPaladin) and 83 or 70
                    for _, p in ipairs(cgState.placed) do
                        if not p.economy and getUnitTier(p.unit) >= stage1aMinTier then
                            local tScore = getTraitScore(effectiveTraitOf(p), p.unit)
                            if tScore < 75 then
                                local lvlBonus = (matchMaxWaves <= 35) and ((tonumber(p.upgrade) or 0) * 18) or 0
                                local pri = getUnitTier(p.unit) * 100 + lvlBonus - tScore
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
                                local lvlBonus = (matchMaxWaves <= 35) and ((tonumber(p.upgrade) or 0) * 18) or 0
                                local pri = getUnitTier(p.unit) * 100 + lvlBonus - tScore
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

                -- Stage 1b (Extreme 100W only — ZERO Trait Orbs wasted on Speedwagon on Hard <=35W!):
                -- Roll JACKPOT (1.5x FarmMoneyMult = 18,750 Yen/wave = +468k extra Yen!) on Speedwagon!
                -- Capped at 10 orbs (accepts Wealth 82+ after 6 tries) so W25-W45 carries are NEVER orb-starved!
                if matchMaxWaves > 35 then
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
                    local stage3MinTier = (matchMaxWaves <= 35 and not allHardCoresPaladin) and 83 or 80
                    for _, p in ipairs(cgState.placed) do
                        if not p.economy and getUnitTier(p.unit) >= stage3MinTier then
                            local tScore = getTraitScore(effectiveTraitOf(p), p.unit)
                            if tScore < 84 then
                                local airBonus = HYBRID_UNITS[p.unit] and 250 or 0
                                local lvlBonus = (matchMaxWaves <= 35) and ((tonumber(p.upgrade) or 0) * 18) or 0
                                local pri = getUnitTier(p.unit) * 100 + airBonus + lvlBonus - tScore
                                if pri > bestPri then
                                    bestPri = pri
                                    target = p
                                end
                            end
                        end
                    end
                end

                -- Stage 3-hard (Hard <=35W): Fast Paladin (84) -> Miracle* (90+) upgrade on highest-tier placed Mythics (>=70) once >=6 orbs banked!
                if not target and matchMaxWaves <= 35 and orbsAvail >= 6 then
                    local bestPri = -1
                    for _, p in ipairs(cgState.placed) do
                        if not p.economy and getUnitTier(p.unit) >= 70 then
                            local tScore = getTraitScore(effectiveTraitOf(p), p.unit)
                            if tScore < 90 then
                                local pri = getUnitTier(p.unit) * 100 + (tonumber(p.upgrade) or 0) * 10 - tScore
                                if pri > bestPri then
                                    bestPri = pri
                                    target = p
                                end
                            end
                        end
                    end
                end

                -- Stage 4-rescue: If stuck at 0 Miracles by W35+, safely roll ONE top carry with >= 16 banked orbs (85%+ Paladin recovery!)
                local miracleCount = 0
                for _, p in ipairs(cgState.placed) do
                    if not p.economy and getTraitScore(effectiveTraitOf(p), p.unit) >= 90 then
                        miracleCount = miracleCount + 1
                    end
                end
                if not target and miracleCount == 0 and wave >= 35 and wave <= (matchMaxWaves - 12) and orbsAvail >= 16 then
                    local bestPri = -1
                    for _, p in ipairs(cgState.placed) do
                        if not p.economy and (getUnitTier(p.unit) >= 92 or p.unit == "Itadori [Evo]") then
                            local tScore = getTraitScore(effectiveTraitOf(p), p.unit)
                            if tScore < 90 then
                                local airBonus = (p.unit == "Gojo [Reborn]" or HYBRID_UNITS[p.unit]) and 150 or 0
                                local pri = getUnitTier(p.unit) * 100 + airBonus + (tonumber(p.upgrade) or 0) * 15 - tScore
                                if pri > bestPri then
                                    bestPri = pri
                                    target = p
                                end
                            end
                        end
                    end
                end

                -- Stage 4a: Safely upgrade Paladin (84) -> Miracle* (90+, +71% DPS!) on S-Tier carries ONLY with >= 22 banked orbs
                -- (9.3% miss risk vs 22.9% at 14 orbs; stops at W88 on Extreme so carries are never bricked late!)
                if not target and wave <= (matchMaxWaves - 12) and orbsAvail >= 22 then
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

                -- Stage 4b: Safely upgrade Paladin -> Miracle* on Gojo / Hybrids ONLY with >= 26 banked orbs
                if not target and wave <= (matchMaxWaves - 12) and orbsAvail >= 26 then
                    local bestPri = -1
                    for _, p in ipairs(cgState.placed) do
                        if not p.economy and (p.unit == "Gojo [Reborn]" or HYBRID_UNITS[p.unit]) then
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
                        rolledAnyOrb = true
                        totalOrbsSpent = totalOrbsSpent + 1
                        if target.economy and totalOrbsSpent > 6 then
                            farmOrbsSpent = farmOrbsSpent + 1
                        end
                        local newTrait = (type(res.data) == "table" and (res.data.trait or res.data.name)) or ""
                        cgState.orbs = math.max(0, orbsAvail - 1)
                        local rolled = (type(res.data) == "table" and (res.data.name or res.data.trait)) or "?"
                        logLine(string.format("UseOrb #%d on %s -> %s", totalOrbsSpent, tostring(target.unit), tostring(rolled)))
                        if newTrait ~= "" then
                            target.trait = newTrait
                            localTraitLock[target.iuuid] = { trait = newTrait, setAt = os.clock() }
                        else
                            break -- Wait for next Sync if server omitted trait string
                        end
                    else
                        break
                    end
                else
                    break
                end
            end
        end
        if rolledAnyOrb then
            return true
        end

        -- 6. Forfeit clogged / capped / duplicate / trash HUD units when HUD is nearly full (>= 5/6)
        local hudCount = tonumber(cgState.hudCount) or 0
        local hudCap = tonumber(cgState.hudCap) or 6
        if hudCount >= hudCap - 1 and type(cgState.hud) == "table" and canAct("forfeit", 1.5) then
            local worstSlot, worstScore = nil, 1e9
            local seenInHud = {}
            for _, h in ipairs(cgState.hud) do
                if not h.economy and not h.offer then
                    local priorHud = seenInHud[h.unit] or 0
                    seenInHud[h.unit] = priorHud + 1
                    if not h.start and type(h.slot) == "number" then
                        local placedN = countPlacedByName(placedModels, h.unit)
                        local maxCap = getUnitMaxCap(h.unit)
                        local capped = (placedN + priorHud) >= maxCap
                        local tier = getUnitTier(h.unit)
                        local isTrash = tier < 40 -- Covers Maki(35), Takuma(20), Inumaki(10)
                        if isTrash or capped then
                            -- Never forfeit an S-tier unit unless HUD is completely 6/6 full and it's capped/duplicate
                            if (isTrash or tier < 85 or hudCount >= hudCap) and tier < worstScore then
                                worstScore = tier
                                worstSlot = h.slot
                            end
                        end
                    end
                end
            end
            -- Emergency 6/6 deadlock breaker (e.g. W75+ deferFiller holding Ground fillers): forfeit lowest-tier non-Hybrid Ground filler (< 84)
            if (not worstSlot) and hudCount >= hudCap then
                for _, h in ipairs(cgState.hud) do
                    if not h.economy and not h.offer and not h.start and type(h.slot) == "number" then
                        local tier = getUnitTier(h.unit)
                        if tier < 84 and (not HYBRID_UNITS[h.unit]) and tier < worstScore then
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
        -- Count real Mythic+ units (>=70) for roster milestones!
        local minCombatTier = 70
        local combatCount = 0
        for _, m in ipairs(placedModels) do
            if m.Name ~= "Speedwagon" and getUnitTier(m.Name) >= minCombatTier then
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
            local ruleList = (matchMaxWaves <= 35) and HARD_RULE_PRIORITY or RULE_PRIORITY
            local pick = nil
            for _, want in ipairs(ruleList) do
                if table.find(cgState.eligibleRules, want) then
                    pick = want
                    break
                end
            end
            pick = pick or cgState.eligibleRules[1]
            local ruleCd = (matchMaxWaves <= 35) and 0.15 or 0.35
            if pick and canAct("buyRule", ruleCd) then
                local res = cgInvoke({ action = "Rule", pick = pick })
                if res.ok then
                    local spent = tonumber(item.price) or 0
                    cgState.cp = math.max(0, cp - spent)
                    item.enabled = false
                    if type(cgState.rules) == "table" and not table.find(cgState.rules, pick) then
                        table.insert(cgState.rules, pick)
                    end
                    if type(cgState.eligibleRules) == "table" then
                        local idx = table.find(cgState.eligibleRules, pick)
                        if idx then table.remove(cgState.eligibleRules, idx) end
                    end
                    logLine("BOUGHT RULE: " .. pick .. " (SP left ~" .. tostring(cgState.cp) .. ")")
                    return true
                end
            end
            return false
        end

        -- Helper to pick best offered Augment (2-step: AugmentOffer -> Augment)
        -- Dynamically promotes BestoFrendo -> 97 on Extreme when hybridOwned == 0 (guarantees free Hybrid Todo + 4th Itadori!)
        local function buyBestAugment(curHybridOwned)
            local item = shop.Augment
            if not (item and item.enabled) then return false end
            local augCd = (matchMaxWaves <= 35) and 0.20 or 0.45
            if not canAct("buyAug", augCd) then return false end
            local offerRes = cgInvoke({ action = "AugmentOffer" })
            local offer = offerRes.ok and type(offerRes.data) == "table" and offerRes.data.offer
            if type(offer) ~= "table" or #offer == 0 then return false end

            local bestId, bestSc = offer[1], -1
            for _, id in ipairs(offer) do
                local sc
                if matchMaxWaves <= 35 then
                    sc = HARD_AUGMENT_SCORES[id] or AUGMENT_SCORES[id] or 40
                else
                    sc = AUGMENT_SCORES[id] or 40
                    if id == "BestoFrendo" and (curHybridOwned or 0) == 0 then
                        sc = 97 -- Beats BlackFlashFever (94) & SoulCollector (93) whenever Recruit RNG gave 0 Anti-Air!
                    end
                end
                if sc > bestSc then
                    bestSc = sc
                    bestId = id
                end
            end
            local res = cgInvoke({ action = "Augment", pick = bestId })
            if res.ok then
                local spent = tonumber(item.price) or 0
                cgState.cp = math.max(0, cp - spent)
                item.enabled = false
                if type(item.remaining) == "number" then
                    item.remaining = math.max(0, item.remaining - 1)
                end
                if type(cgState.augments) == "table" and not table.find(cgState.augments, bestId) then
                    table.insert(cgState.augments, bestId)
                end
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
            local dupPriTable = (matchMaxWaves <= 35) and HARD_DUPLICATOR_PRIORITY or DUPLICATOR_PRIORITY
            local bestUuid, bestUnit, bestPri = nil, nil, (minPriority or 75) - 1

            for _, p in ipairs(cgState.placed or {}) do
                if p.copy and not p.economy and sources[p.copy] == true then
                    local pri = dupPriTable[p.unit] or 0
                    if pri > bestPri then
                        bestPri = pri
                        bestUuid = p.copy
                        bestUnit = p.unit
                    end
                end
            end
            for _, h in ipairs(cgState.hud or {}) do
                if h.id and not h.economy and not h.offer and sources[h.id] == true then
                    local pri = dupPriTable[h.unit] or 0
                    if pri > bestPri then
                        bestPri = pri
                        bestUuid = h.id
                        bestUnit = h.unit
                    end
                end
            end

            local dupCd = (matchMaxWaves <= 35) and 0.18 or 0.40
            if bestUuid and canAct("buyDup", dupCd) then
                local res = cgInvoke({ action = "Duplicator", source = bestUuid })
                if res.ok then
                    local spent = tonumber(item.price) or 0
                    cgState.cp = math.max(0, cp - spent)
                    cgState.hudCount = (tonumber(cgState.hudCount) or 0) + 1
                    item.enabled = false
                    if type(item.remaining) == "number" then
                        item.remaining = math.max(0, item.remaining - 1)
                    end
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
            if canAct("buyRecruit", 0.08) then
                local res = cgInvoke({ action = "Recruit" })
                if res.ok then
                    local spent = tonumber(item.price) or 0
                    local u = (res.data and (res.data.unit or res.data.name)) or "JJK unit"
                    cgState.cp = math.max(0, cp - spent)
                    local nextPrice = spent + ((cgConfig and tonumber(cgConfig.RECRUIT_STEP)) or 15)
                    item.price = nextPrice
                    item.enabled = (cgState.cp >= nextPrice)
                    local tier = getUnitTier(tostring(u))
                    if tier >= 40 then
                        cgState.hudCount = (tonumber(cgState.hudCount) or 0) + 1
                    end
                    logLine("RECRUITED: " .. tostring(u) .. " (price " .. tostring(spent) .. " SP)")
                    return true
                end
            end
            return false
        end

        -- Helper to check if any unit qualifies for Duplicator at minPriority (used for SP holds!)
        local function hasEligibleDuplicatorTarget(minPriority)
            local item = shop.Duplicator
            if not (item and (item.remaining == nil or item.remaining > 0)) then return false end
            if (tonumber(cgState.hudCount) or 0) >= (tonumber(cgState.hudCap) or 6) then return false end
            local sources = type(cgState.duplicatorSources) == "table" and cgState.duplicatorSources or {}
            local dupPriTable = (matchMaxWaves <= 35) and HARD_DUPLICATOR_PRIORITY or DUPLICATOR_PRIORITY
            local minP = minPriority or 75
            for _, p in ipairs(cgState.placed or {}) do
                if p.copy and not p.economy and sources[p.copy] == true and (dupPriTable[p.unit] or 0) >= minP then
                    return true
                end
            end
            for _, h in ipairs(cgState.hud or {}) do
                if h.id and not h.economy and not h.offer and sources[h.id] == true and (dupPriTable[h.unit] or 0) >= minP then
                    return true
                end
            end
            return false
        end

        -- Helper to buy 65 SP TraitOrb on key carries stuck below Paladin (<84)
        -- On Extreme W96-W100 (wave >= matchMaxWaves - 4), require cp >= 195 (3 banked rolls) before breaking Demon(78)/Slayer(75)!
        -- On Hard (<=35W), allow rolling Demon(78)/Slayer(75) on W1-W32 or with cp >= 130 (2 banked rolls) on W33-W35!
        local function buyLateTraitOrb(minUnitTier)
            if syncVersion == lastOrbSyncVersion or (tonumber(cgState.orbs) or 0) > 0 then return false end
            if not (shop.TraitOrb and shop.TraitOrb.enabled) then return false end
            local isHard = (matchMaxWaves <= 35)
            local lateRollGuard = (not isHard) and (wave >= matchMaxWaves - 4)
            local bestTarget, bestPri = nil, -1
            for _, p in ipairs(cgState.placed or {}) do
                if not p.economy and (getUnitTier(p.unit) >= minUnitTier or p.unit == "Todo [Evo]" or p.unit == "Geto [Evo]" or p.unit == "Gojo [Reborn]") then
                    local lock = p.iuuid and localTraitLock[p.iuuid]
                    local curT = (lock and (os.clock() - lock.setAt) < 3.0) and lock.trait or p.trait
                    local tScore = getTraitScore(curT, p.unit)
                    if tScore < 84 then
                        local safeToRoll
                        if isHard then
                            safeToRoll = (wave <= 32) or (tScore < 75) or (cp >= 130)
                        else
                            safeToRoll = (not lateRollGuard) or (tScore < 75) or (cp >= 195)
                        end
                        if safeToRoll then
                            local pri
                            if isHard then
                                local bonus = (p.unit == "Gojo [Reborn]") and 500 or ((HYBRID_UNITS[p.unit] and p.unit ~= "Geto [Evo]") and 200 or 0)
                                local lvlBonus = (tonumber(p.upgrade) or 0) * 200
                                pri = getUnitTier(p.unit) * 100 + bonus + lvlBonus - tScore * 4
                            else
                                local bonus = (p.unit == "Gojo [Reborn]" or p.unit == "Geto [Evo]") and 500 or (HYBRID_UNITS[p.unit] and 200 or 0)
                                pri = getUnitTier(p.unit) * 100 + bonus - tScore
                            end
                            if pri > bestPri then
                                bestPri = pri
                                bestTarget = p
                            end
                        end
                    end
                end
            end
            if bestTarget and canAct("buyOrb", 0.25) then
                lastOrbSyncVersion = syncVersion
                local res = cgInvoke({ action = "TraitOrb", target = bestTarget.iuuid })
                if res.ok then
                    totalOrbsSpent = totalOrbsSpent + 1
                    local spent = (shop.TraitOrb and tonumber(shop.TraitOrb.price)) or 65
                    cgState.cp = math.max(0, cp - spent)
                    if shop.TraitOrb then
                        shop.TraitOrb.enabled = (cgState.cp >= spent)
                    end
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

        -- Hard (<=35W) Pure Speedrun SP Shop Branch (Extreme 100W below stays 100% untouched!):
        if matchMaxWaves <= 35 then
            local itadoriOwned = countPlacedByName(placedModels, "Itadori [Evo]")
            for _, h in ipairs(cgState.hud or {}) do
                if h.unit == "Itadori [Evo]" and not h.offer then
                    itadoriOwned = itadoriOwned + 1
                end
            end
            local dupPrice = (shop.Duplicator and tonumber(shop.Duplicator.price)) or 9999

            -- Count placed combat units with Secret traits (Paladin=84 or Miracle*=90-100) for conditional 0-Secret insurance!
            local secretCarryCount = 0
            local nowClock = os.clock()
            for _, p in ipairs(cgState.placed or {}) do
                if not p.economy and p.unit ~= "Speedwagon" then
                    local lock = p.iuuid and localTraitLock[p.iuuid]
                    local tr = (lock and (nowClock - lock.setAt) < 3.0) and lock.trait or p.trait
                    if getTraitScore(tr, p.unit) >= 84 then
                        secretCarryCount = secretCarryCount + 1
                    end
                end
            end

            -- 1. Rule #1 (TraitHunter, 110 SP)
            if rulesOwned < 1 and shop.Rule and (shop.Rule.remaining == nil or shop.Rule.remaining > 0) then
                if shop.Rule.enabled then
                    return buyBestRule()
                end
                return false
            end

            -- 2. Duplicator #1 (130 SP -> 2x Itadori)
            if itadoriOwned < 2 and wave <= 18 and shop.Duplicator and (shop.Duplicator.remaining == nil or shop.Duplicator.remaining > 0) and dupPrice <= 140 then
                if shop.Duplicator.enabled and buyBestDuplicator(86) then
                    return true
                end
                return false
            end

            -- 3. Rule #2 (CursedWealth, 145 SP)
            if rulesOwned < 2 and shop.Rule and (shop.Rule.remaining == nil or shop.Rule.remaining > 0) then
                if shop.Rule.enabled then
                    return buyBestRule()
                end
                return false
            end

            -- 4. Duplicator #2 (170 SP -> 3x Itadori)
            if itadoriOwned < 3 and wave <= 22 and shop.Duplicator and (shop.Duplicator.remaining == nil or shop.Duplicator.remaining > 0) and dupPrice <= 175 then
                if shop.Duplicator.enabled and buyBestDuplicator(86) then
                    return true
                end
                return false
            end

            -- 5. Rule #3 skipped by default on Hard (98%+ of runs); conditional BossSlayer emergency handled in step 7a ONLY on W24+ 0-Secret & 0-Hybrid runs!

            -- 6. Early cheap Recruits (totalRoster < 6 and recruitPrice <= 150 -> buy Recruit before Augment #1!)
            local totalRoster = combatCount + (tonumber(cgState.hudCount) or 0)
            local recruitPrice = (shop.Recruit and tonumber(shop.Recruit.price)) or 9999
            local hudHasRoom = (tonumber(cgState.hudCount) or 0) < (tonumber(cgState.hudCap) or 6)
            if totalRoster < 6 and recruitPrice <= 150 and shop.Recruit and (shop.Recruit.remaining == nil or shop.Recruit.remaining > 0) and hudHasRoom then
                if shop.Recruit.enabled then
                    return buyRecruit()
                end
                return false
            end

            -- 7. Augment #1 ONLY (skip Augment #2/#3!)
            if augsOwned < 1 and shop.Augment and (shop.Augment.remaining == nil or shop.Augment.remaining > 0) then
                if shop.Augment.enabled then
                    return buyBestAugment(hybridOwned)
                end
                return false
            end

            -- 7a. Conditional Emergency Rule #3: BossSlayer (+25% Boss DMG) ONLY on cursed W24+ 0-Secret & 0-Hybrid runs!
            --     On the 98%+ of Hard runs with >=1 Paladin/Miracle or >=1 Hybrid, BossSlayer stays skipped (zero speed penalty!).
            if wave >= 24 and secretCarryCount == 0 and hybridOwned == 0 and rulesOwned < 3
                and shop.Rule and (shop.Rule.remaining == nil or shop.Rule.remaining > 0)
                and type(cgState.eligibleRules) == "table" and table.find(cgState.eligibleRules, "BossSlayer") then
                if shop.Rule.enabled then
                    if canAct("buyRule", 0.5) then
                        local res = cgInvoke({ action = "Rule", pick = "BossSlayer" })
                        if res.ok then
                            logLine("BOUGHT RULE (Hard 0-Secret/0-Hybrid Emergency): BossSlayer (SP left ~" .. tostring(cp - (shop.Rule.price or 0)) .. ")")
                            return true
                        end
                    end
                end
                return false -- Hold SP while waiting to afford BossSlayer!
            end

            -- 7b. W26-W35 0-Secret TraitOrb (65 SP) Rescue: roll key carries (>=86) into Paladin/Miracle BEFORE late Duplicator/Recruit!
            if wave >= 26 and secretCarryCount == 0
                and shop.TraitOrb and (shop.TraitOrb.remaining == nil or shop.TraitOrb.remaining > 0) then
                if buyLateTraitOrb(86) then
                    return true
                end
                -- Hold SP for TraitOrb Rescue instead of blowing 180+ SP on a late L0 Recruit/Duplicator while 0-Secret!
                local hasRescueTarget = false
                for _, p in ipairs(cgState.placed or {}) do
                    if not p.economy and (getUnitTier(p.unit) >= 86 or p.unit == "Todo [Evo]" or p.unit == "Geto [Evo]" or p.unit == "Gojo [Reborn]") then
                        hasRescueTarget = true
                        break
                    end
                end
                if hasRescueTarget then
                    local orbPrice = tonumber(shop.TraitOrb.price) or 65
                    local needSp = (wave <= 32) and orbPrice or math.max(orbPrice, 130)
                    if cp < needSp or syncVersion == lastOrbSyncVersion or (tonumber(cgState.orbs) or 0) > 0 or shop.TraitOrb.enabled then
                        return false
                    end
                end
            end

            -- 7c. Augment #2 Speed Spike (220 SP -> doubles hit rate on CursedJackpot -50% SPA / YouAreMe / SoulCollector -30% SPA / BestoFrendo!):
            --     Fires right after early cheap Recruits (<=150 SP -> recruitPrice >= 165) or >=4 non-farm roster on W1-W32!
            if augsOwned < 2 and wave <= 32 and (totalRoster >= 4 or recruitPrice >= 165)
                and shop.Augment and (shop.Augment.remaining == nil or shop.Augment.remaining > 0) then
                if shop.Augment.enabled then
                    return buyBestAugment(hybridOwned)
                end
                return false
            end

            -- 8. Remaining Duplicators on ANY strong Mythic (>=86 immediately — NO W62/W85 Extreme gate!)
            if hasEligibleDuplicatorTarget(86) then
                if shop.Duplicator and shop.Duplicator.enabled and buyBestDuplicator(86) then
                    return true
                end
                if wave < 34 then
                    return false -- Hold SP for eligible Mythic Duplicator on W1-W33!
                end
            end

            -- 9. Continuous Recruit whenever affordable
            if shop.Recruit and shop.Recruit.enabled then
                if buyRecruit() then return true end
            end

            -- 10. Leftover TraitOrb (65 SP) ONLY on wave >= 34 when Recruit/Dup aren't enabled!
            if wave >= 34 and (not (shop.Recruit and shop.Recruit.enabled)) and (not (shop.Duplicator and shop.Duplicator.enabled and hasEligibleDuplicatorTarget(86))) then
                if buyLateTraitOrb(70) then
                    return true
                end
            end

            return false
        end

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
        local dup1MinRem = (matchMaxWaves <= 35) and 0 or 3
        if itadoriOwned < 2 and wave <= 18 and shop.Duplicator and (shop.Duplicator.remaining == nil or shop.Duplicator.remaining > dup1MinRem) and dupPrice <= 140 then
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

        -- 2c. PRIORITY #2c: Duplicator #2 (170 SP -> W14!) -> 3x Itadori [Evo] (Band 0/1/2 full coverage on Hard, Spawn Killbox on Extreme!)
        local dup2MinRem = (matchMaxWaves <= 35) and 0 or 2
        if itadoriOwned < 3 and wave <= 22 and shop.Duplicator and (shop.Duplicator.remaining == nil or shop.Duplicator.remaining > dup2MinRem) and dupPrice <= 175 then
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

        -- 5. PRIORITY #5: Grab remaining Duplicators for Geto [Evo] (100), gated on (combatCount >= 6 or wave >= 62)
        --    so early SP drains Recruits first instead of starving W40-W56 rosters with 0-spirit Geto dupes!
        if (combatCount >= 6 or wave >= 62) and hasEligibleDuplicatorTarget(99) then
            if shop.Duplicator.enabled and buyBestDuplicator(99) then
                return true
            end
            return false -- Hold SP for Geto Duplicator!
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

        -- 7. PRIORITY #7 (Extreme 100W only): grab remaining paid Augment(s); on Hard (<=35W), skip Augment #2/#3 so 490+ SP funnels into Recruit!
        local augRem = shop.Augment and shop.Augment.remaining
        if matchMaxWaves >= 60 and shop.Augment and ((augRem ~= nil and augRem > 0) or (augRem == nil and augsOwned < 2)) then
            if shop.Augment.enabled then
                return buyBestAugment(hybridOwned)
            end
            return false
        end

        -- 8. PRIORITY #8: Remaining Duplicators -> Geto (100, once roster >=6 or W62+) until W66; W66+ Todo/Megumi/Nobara; W85+ Toji/Yuta/Sukuna
        local dupRem = shop.Duplicator and tonumber(shop.Duplicator.remaining) or 1
        local minDupPri = 99
        if wave >= 85 then
            minDupPri = 88
        elseif wave >= 76 then
            minDupPri = 91 -- Todo (96) / Megumi-Nue (93) / Nobara (91)
        elseif wave >= 66 and dupRem > 1 then
            minDupPri = 93 -- Todo (96) / Megumi-Nue (93) while saving final Dup for Geto [Evo]!
        end
        local allowDupNow = (minDupPri < 99) or (combatCount >= 6 or wave >= 62)
        if allowDupNow and hasEligibleDuplicatorTarget(minDupPri) then
            if shop.Duplicator.enabled and buyBestDuplicator(minDupPri) then
                return true
            end
            return false -- Hold SP for eligible Duplicator!
        end

        -- 9a. On W98-W100 (or last 2 waves), prioritize rolling carries below Paladin BEFORE recruiting brand-new Lv.0 units!
        if wave >= (matchMaxWaves - 2) and buyLateTraitOrb(86) then
            return true
        end

        -- 9b. Keep recruiting all the way through W98 so we ALWAYS pull Gojo [Reborn], Geto, Todo, Megumi & Nobara for W100!
        if shop.Recruit and shop.Recruit.enabled and wave < (matchMaxWaves - 1) then
            if buyRecruit() then return true end
        end

        -- 10. PRIORITY #10: Late-game SP sink -> ONLY fire at W99-W100 OR when Recruit is exhausted/blocked AND no Duplicator is eligible!
        --     (Prevents 65 SP TraitOrb drain-lock from starving 210-250 SP Duplicators & 315-465 SP Recruits on W84-W98!)
        local recruitStillPossible = (shop.Recruit ~= nil)
            and (shop.Recruit.remaining == nil or shop.Recruit.remaining > 0)
            and ((tonumber(cgState.hudCount) or 0) < (tonumber(cgState.hudCap) or 6))
            and (wave < (matchMaxWaves - 1))
        local dupStillPending = allowDupNow and hasEligibleDuplicatorTarget(minDupPri)
        if (wave >= (matchMaxWaves - 1) or ((not recruitStillPossible) and (not dupStillPending) and wave >= math.min(84, matchMaxWaves - 4))) then
            if buyLateTraitOrb(92) then
                return true
            end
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
        local syncPlaced = getSyncPlacedMap()
        local realMythicCount = 0
        local hybridCount = 0
        local megumiModels = {}
        for _, m in ipairs(placedModels) do
            if m.Name ~= "Speedwagon" then
                if getUnitTier(m.Name) >= 70 then
                    realMythicCount = realMythicCount + 1
                end
                if HYBRID_UNITS[m.Name] then
                    hybridCount = hybridCount + 1
                end
                if m.Name == "Megumi [Evo]" or m.Name == "Megumi" then
                    table.insert(megumiModels, m)
                end
            end
        end

        -- Choose ONLY the single weakest (lowest trait multiplier) Megumi for W99-W100 Max Elephant when >=2 placed!
        local elephantMegumi = nil
        if wave >= (matchMaxWaves - 1) and #megumiModels >= 2 then
            local worstScore = math.huge
            for _, mm in ipairs(megumiModels) do
                local iuuid = mm:GetAttribute("IUUID")
                local pInfo = iuuid and syncPlaced[iuuid]
                local tMult = getTraitDpsMultiplier(pInfo and pInfo.trait)
                local tScore = getTraitScore(pInfo and pInfo.trait, mm.Name)
                local lvl = getCurrentAndMaxUpgrade(mm)
                local sc = tMult * 10000 + lvl * 100 + tScore
                if sc < worstScore then
                    worstScore = sc
                    elephantMegumi = mm
                end
            end
        end

        local activeLeakNow = (lastHpDropAt > 0 and (os.clock() - lastHpDropAt) <= 10.0)
        local itadoriBossLocked = 0
        for _, m in ipairs(placedModels) do
            if m.Name ~= "Speedwagon" then
                local cfg = m:FindFirstChild("configuration")
                local spec = cfg and cfg:FindFirstChild("SpecialAbility")
                -- Sync RegisterAutoUse (toggle):
                --   * EXPLICITLY OFF for MANUAL_SPECIAL_UNITS (Todo, Yuta, Toji, Jogo, Geto)
                --   * EXPLICITLY OFF for Gojo/Sukuna/Megumi on W96-W100 (wave >= matchMaxWaves - 4) so 180s Void,
                --     240s Shrine & 60s Toads are NEVER wasted on pre-boss trash or overlapped before Kurourushi!
                if spec and type(spec.Value) == "string" and spec.Value ~= "" then
                    local okTag, hasAuto = pcall(CollectionService.HasTag, CollectionService, m, "AutoUse")
                    local holdWindow = (matchMaxWaves <= 35) and (matchMaxWaves - 3) or (matchMaxWaves - 4)
                    local holdUltLate = (wave >= holdWindow) and (m.Name == "Gojo [Reborn]" or m.Name == "Sukuna" or m.Name == "Megumi [Evo]" or m.Name == "Megumi")
                    local wantAuto = (not MANUAL_SPECIAL_UNITS[m.Name]) and (not holdUltLate)
                    if okTag and (hasAuto ~= wantAuto) and canAct("autouse_" .. tostring(m:GetAttribute("IUUID") or m.Name), 1.5) then
                        pcall(function() unitEvent:FireServer("RegisterAutoUse", { unit = m }) end)
                    end
                end

                -- Manual Toji [Evo] Cursed Inventory:
                --   * Hard (<=35W): Choice 3 (Cursed Tool AoE) on W1-W34, Choice 1 (Heavenly Sword 3.5x Boss) ONLY on W35!
                --   * Extreme (100W): Boss waves -> Choice 1; W45-W97 solo anti-air leak -> Choice 2; normal waves -> Choice 3!
                if m.Name == "Toji [Evo]" then
                    local wantWeapon = 3
                    if matchMaxWaves <= 35 then
                        wantWeapon = (wave >= matchMaxWaves) and 1 or 3
                    else
                        if bossActive or wave >= matchMaxWaves - 2 then
                            wantWeapon = 1
                        elseif wave >= 45 and wave <= matchMaxWaves - 3 and hybridCount <= 1 and activeLeakNow then
                            wantWeapon = 2
                        end
                    end
                    local curWeapon = tonumber(m:GetAttribute("TojiWeaponIndex")) or 1
                    local tojiCd = (wave >= matchMaxWaves) and 1.2 or 4.5
                    if curWeapon ~= wantWeapon and canAct("toji_wpn_" .. tostring(m:GetAttribute("IUUID") or m.Name), tojiCd) then
                        pcall(function()
                            unitEvent:FireServer("SpecialAbility", {
                                unit = m,
                                Choice = wantWeapon,
                            })
                        end)
                        local wName = (wantWeapon == 1) and "Heavenly Sword (3.5x/1.75x Boss +20% Range)"
                            or ((wantWeapon == 2) and "Cursed Pistols (Emergency Anti-Air)" or "Cursed Tool (Cone + Slow)")
                        logLine("Switched Toji [Evo] -> " .. wName)
                    end
                end

                -- Auto-switch Megumi [Evo] -> Ten Shadows:
                --   * Weakest copy on W99-W100 (when >=2 placed): Form 2 = Max Elephant (30% Boss Slow)
                --   * All other Megumis (including Miracle/Paladin carries): Form 3 = Nue (Hybrid 100% vs Flying + 1.5s Stun!)
                if (m.Name == "Megumi [Evo]" or m.Name == "Megumi") and Packets and Packets.PassiveAction then
                    local wantShadow = (elephantMegumi == m) and 2 or 3
                    local curShadow = m:GetAttribute("MegumiShadow")
                    if curShadow ~= wantShadow and canAct("megumi_sh_" .. tostring(m:GetAttribute("IUUID") or m.Name), 9.0) then
                        pcall(function() Packets.PassiveAction:Fire(m, "Ten Shadows", "Pick", wantShadow) end)
                        logLine("Switched " .. m.Name .. " -> " .. (wantShadow == 2 and "Max Elephant (30% Boss Slow!)" or "Nue (Hybrid Anti-Air + Stun!)"))
                    end
                end

                -- Auto-cast Yuta [Evo] Cursed Mimicry (Lv.7+):
                --   Pure array Targets = { bestAlly }, live YutaKit.mimicryTargets/mimicryRange, 120s CD / SpecialAbilitiesCD.CheckCD!
                if m.Name == "Yuta [Evo]" then
                    local yLvl = getCurrentAndMaxUpgrade(m)
                    local yKey = "yuta_mimic_" .. tostring(m:GetAttribute("IUUID") or m)
                    if yLvl >= 7 and isSpecialAbilityReady(m) and os.clock() >= (lastActionCooldowns[yKey] or 0) then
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
                        local bestAlly, bestMSc = nil, -1
                        local usedKit = false
                        if YutaKit and type(YutaKit.mimicryTargets) == "function" and type(YutaKit.mimicryRange) == "function" then
                            local okKit, targets = pcall(function()
                                local r = YutaKit.mimicryRange(m, 0)
                                if not (type(r) == "number" and r > 0) then
                                    r = getLiveRangeStuds(m)
                                end
                                return YutaKit.mimicryTargets(m, r + 1)
                            end)
                            if okKit and type(targets) == "table" then
                                usedKit = true
                                for _, entry in ipairs(targets) do
                                    local ally = type(entry) == "table" and entry.Ally or nil
                                    if ally and ally.Parent then
                                        local sc = mimicPri[ally.Name] or 10
                                        if sc > bestMSc then
                                            bestMSc = sc
                                            bestAlly = ally
                                        end
                                    end
                                end
                            end
                        end
                        if not usedKit then
                            local yp = m:GetPivot().Position
                            local yRng = getLiveRangeStuds(m) + 0.8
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
                            for ci = 1, math.min(5, #candidates) do
                                local c = candidates[ci]
                                if c.pri > bestMSc then
                                    bestMSc = c.pri
                                    bestAlly = c.ally
                                end
                            end
                        end
                        if bestAlly then
                            lastActionCooldowns[yKey] = os.clock() + 120.0
                            pcall(function()
                                unitEvent:FireServer("SpecialAbility", {
                                    unit = m,
                                    Targets = { bestAlly },
                                })
                            end)
                            logLine("Cast Yuta Cursed Mimicry -> " .. tostring(bestAlly.Name))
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
                if matchMaxWaves <= 35 then
                    -- Hard (<=35W): W1-W34 ALL units "First"; W35 ALL carries (>=75) + Hybrids/Air lock "Boss" (auto-falls back to First when boss dies)!
                    if wave >= matchMaxWaves and (getUnitTier(m.Name) >= 75 or HYBRID_UNITS[m.Name]) then
                        wantPrio = "Boss"
                    end
                else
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
                end
                local curPrio = cfg and cfg:FindFirstChild("priority")
                if curPrio and curPrio.Value ~= wantPrio and canAct("prio_" .. tostring(m:GetAttribute("IUUID") or m.Name), 1.5) then
                    pcall(function() unitEvent:FireServer("Priority", { unit = m, priority = wantPrio }) end)
                end
            end
        end

        -- FINAL BOSS LIVE KUROURUSHI MICRO (W100 Extreme / W35 Hard):
        --   Identified explicitly via Form == "Kurourushi Flying" or DisplayName == "Karourashi" (never misfires on W100 wave trash, works on Hard W35!)
        --   1) Manual Gojo Unlimited Void, Sukuna Malevolent Shrine, & staggered Megumi Toad chain-stuns (~4.2s spacing)!
        --   2) Smart Geto [Evo] Maximum: Uzumaki with 1.8s path-projected impact + live BuffLib range + Todo synergy!
        --   3) Smart Todo [Evo] Boogie Woogie with 150-spirit Geto guard, live range/Void check, FootprintRadius & spot blacklist!
        if wave >= matchMaxWaves and #sampledPath > 0 then
            local npcFolder = workspace:FindFirstChild("NPC")
            local bossFolder, bossMaxHp, bossHp = nil, 0, 0
            local bossIsFlyingForm = false
            if npcFolder then
                for _, ch in ipairs(npcFolder:GetChildren()) do
                    local aliveVal = ch:FindFirstChild("Alive")
                    local hpVal = ch:FindFirstChild("Health")
                    if aliveVal and aliveVal.Value == true and hpVal and (tonumber(hpVal.Value) or 0) > 0 then
                        local formAttr = ch:GetAttribute("Form")
                        local dnVal = ch:FindFirstChild("DisplayName")
                        local dnStr = (dnVal and dnVal:IsA("StringValue")) and dnVal.Value or ""
                        local isFlyingAttr = (formAttr == "Kurourushi Flying")
                        local isKuroName = (dnStr == "Karourashi" or string.find(dnStr, "Kurourushi", 1, true) ~= nil or string.find(ch.Name, "Kurourushi", 1, true) ~= nil)
                        if isFlyingAttr or isKuroName then
                            local mh = tonumber(hpVal:GetAttribute("MaxHealth")) or tonumber(hpVal.Value) or 0
                            if (not bossFolder) or (isFlyingAttr and not bossIsFlyingForm) or (isFlyingAttr == bossIsFlyingForm and mh > bossMaxHp) then
                                bossMaxHp = mh
                                bossHp = tonumber(hpVal.Value) or 0
                                bossFolder = ch
                                bossIsFlyingForm = isFlyingAttr
                            end
                        end
                    end
                end
            end

            if bossFolder then
                local hpFrac = bossHp / math.max(1, bossMaxHp)
                local isFlyingPhase = bossIsFlyingForm or (hpFrac <= 0.70)
                local bossPos = nil
                local bossRoute, bossCurDist, bossSpeed, bossDir = nil, nil, nil, nil

                -- Primary exact server-math position & velocity (works even with 3D render OFF!)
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
                        local curD = mv.Distance + elapsed * spd * dir
                        local okSm, pos = pcall(EnemyPathMovement.sample, route, curD, dir)
                        if okSm and typeof(pos) == "Vector3" then
                            bossPos = pos
                            bossRoute = route
                            bossCurDist = curD
                            bossSpeed = spd
                            bossDir = dir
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

                if bossPos then
                    -- Compute Kurourushi's exact path progress t (0..1)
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

                    -- (0) Manual held Ultimates on Kurourushi (Gojo Void, Sukuna Shrine, & staggered Megumi Toad chain-stuns!)
                    --     On Hard (<=35W), front-loaded Band 0/1 carries engage Kurourushi right near spawn -> release Void at t>=0.14 & Toad at t>=0.10!
                    local voidMinT = (matchMaxWaves <= 35) and 0.14 or 0.40
                    local toadMinT = (matchMaxWaves <= 35) and 0.10 or 0.30
                    for _, m in ipairs(placedModels) do
                        local key = tostring(m:GetAttribute("IUUID") or m)
                        if m.Name == "Gojo [Reborn]" and (isFlyingPhase or bossT >= voidMinT) and isSpecialAbilityReady(m) and canAct("gojo_void_" .. key, 10.0) then
                            pcall(function() unitEvent:FireServer("SpecialAbility", { unit = m }) end)
                            logLine(string.format("FINAL BOSS UNLIMITED VOID! (t=%.2f, flying=%s)", bossT, tostring(isFlyingPhase)))
                        elseif m.Name == "Sukuna" and isSpecialAbilityReady(m) then
                            local mp = m:GetPivot().Position
                            local sRng = getLiveRangeStuds(m)
                            if Vector2.new(bossPos.X - mp.X, bossPos.Z - mp.Z).Magnitude <= sRng and canAct("sukuna_shrine_" .. key, 10.0) then
                                pcall(function() unitEvent:FireServer("SpecialAbility", { unit = m }) end)
                                logLine(string.format("FINAL BOSS MALEVOLENT SHRINE! (t=%.2f)", bossT))
                            end
                        end
                    end
                    if (isFlyingPhase or bossT >= toadMinT) and (os.clock() - lastMegumiToadAt) >= 4.2 then
                        for _, m in ipairs(megumiModels) do
                            local key = tostring(m:GetAttribute("IUUID") or m)
                            local mp = m:GetPivot().Position
                            local mRng = getLiveRangeStuds(m)
                            if Vector2.new(bossPos.X - mp.X, bossPos.Z - mp.Z).Magnitude <= mRng and isSpecialAbilityReady(m) and canAct("megumi_toad_" .. key, 10.0) then
                                lastMegumiToadAt = os.clock()
                                pcall(function() unitEvent:FireServer("SpecialAbility", { unit = m }) end)
                                logLine(string.format("FINAL BOSS STAGGERED MEGUMI TOAD! (4s unstoppable stun, t=%.2f)", bossT))
                                break
                            end
                        end
                    end

                    if isFlyingPhase then
                        -- Check whether any Lv.7+ Todo [Evo] still has Boogie Woogie available (Extreme 100W only — NEVER swap spawn-campers on Hard!)
                        local readyTodo = nil
                        if matchMaxWaves > 35 then
                            for _, m in ipairs(placedModels) do
                                if m.Name == "Todo [Evo]" and m:GetAttribute("AbilityUsedUp") ~= true then
                                    local tLvl = getCurrentAndMaxUpgrade(m)
                                    if tLvl >= 7 then
                                        readyTodo = m
                                        break
                                    end
                                end
                            end
                        end
                        local hasReadyTodo = (readyTodo ~= nil)

                        -- (A) Smart Geto [Evo] Maximum: Uzumaki (1.8s impact projection + live BuffLib range + Todo synergy!)
                        --     Hold Uzumaki while any Lv.7+ Todo can still teleport 150-spirit Geto (except final stretch t >= 0.86)!
                        for _, m in ipairs(placedModels) do
                            if m.Name == "Geto [Evo]" then
                                local gLvl = getCurrentAndMaxUpgrade(m)
                                local spirits = tonumber(m:GetAttribute("GetoSpirits")) or 0
                                local mp = m:GetPivot().Position
                                local key = tostring(m:GetAttribute("IUUID") or m)
                                local prevPos = getoLastPos[key]
                                if prevPos and Vector2.new(mp.X - prevPos.X, mp.Z - prevPos.Z).Magnitude > 2.0 then
                                    getoMinBossDist[key] = nil
                                end
                                getoLastPos[key] = mp

                                if gLvl >= 7 and spirits >= 60 and ((not hasReadyTodo) or bossT >= 0.86) then
                                    local getoRange = getLiveRangeStuds(m)
                                    local fireNow = false
                                    local dNow = Vector2.new(bossPos.X - mp.X, bossPos.Z - mp.Z).Magnitude
                                    if bossRoute and bossCurDist and bossSpeed and bossDir and EnemyPathMovement then
                                        local posImpact, posExit = bossPos, bossPos
                                        local okImp, pImp = pcall(EnemyPathMovement.sample, bossRoute, bossCurDist + 1.8 * bossSpeed * bossDir, bossDir)
                                        if okImp and typeof(pImp) == "Vector3" then posImpact = pImp end
                                        local okEx, pEx = pcall(EnemyPathMovement.sample, bossRoute, bossCurDist + 2.6 * bossSpeed * bossDir, bossDir)
                                        if okEx and typeof(pEx) == "Vector3" then posExit = pEx end
                                        local dImpact = Vector2.new(posImpact.X - mp.X, posImpact.Z - mp.Z).Magnitude
                                        local dExit = Vector2.new(posExit.X - mp.X, posExit.Z - mp.Z).Magnitude
                                        if dImpact <= getoRange - 1.0 and (dExit > getoRange - 0.5 or bossT >= 0.86) then
                                            fireNow = true
                                        end
                                    else
                                        if dNow <= getoRange - 6.5 then
                                            local prevMin = getoMinBossDist[key]
                                            if (not prevMin) or dNow < prevMin then
                                                getoMinBossDist[key] = dNow
                                                prevMin = dNow
                                            end
                                            if bossT >= 0.86 or (dNow >= prevMin + 2.5 and dNow >= getoRange * 0.55) then
                                                fireNow = true
                                            end
                                        end
                                    end
                                    if fireNow and canAct("uzumaki_" .. key, 10.0) then
                                        pcall(function() unitEvent:FireServer("SpecialAbility", { unit = m }) end)
                                        logLine(string.format("W100 UZUMAKI NUKE! Geto (%d spirits, d=%.1f/%.1f, t=%.2f)", spirits, dNow, getoRange, bossT))
                                    end
                                end
                            end
                        end

                        -- (B) Smart Todo [Evo] Boogie Woogie (Extreme 100W only — skipped on Hard <=35W so spawn-campers stay on spawn!):
                        if matchMaxWaves > 35 and readyTodo and bossT >= 0.36 and bossT <= 0.90 and #cachedGroundSpotsMid > 0 and canAct("boogie_w100", 2.8) then
                            local serverNow = workspace:GetServerTimeNow()
                            local moveCarry, moveScore = nil, -1
                            for _, m in ipairs(placedModels) do
                                local isMovableCarry = (m.Name == "Gojo [Reborn]" or m.Name == "Geto [Evo]" or m.Name == "Toji [Evo]" or m.Name == "Todo [Evo]" or m.Name == "Megumi [Evo]")
                                if isMovableCarry and (m.Name ~= "Geto [Evo]" or (tonumber(m:GetAttribute("GetoSpirits")) or 0) >= 150) then
                                    local bwUntil = tonumber(m:GetAttribute("BoogieWoogieUntil")) or 0
                                    if bwUntil <= serverNow then
                                        local mp = m:GetPivot().Position
                                        local dBoss = Vector2.new(bossPos.X - mp.X, bossPos.Z - mp.Z).Magnitude
                                        local rngStuds = getLiveRangeStuds(m)
                                        local lvl, maxLvl = getCurrentAndMaxUpgrade(m)
                                        local voidTime = (m.Name == "Gojo [Reborn]") and (tonumber(m:GetAttribute("GojoVoidTime")) or 0) or 0
                                        -- Prioritize carries Kurourushi ALREADY flew past (out of LIVE range, never while Gojo Void active!) OR late-stretch (+50% Crit nuke!)
                                        local passedBy = (dBoss > rngStuds * 0.95) and (voidTime <= 2)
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
                                local fpAttr = tonumber(moveCarry:GetAttribute("FootprintRadius"))
                                local radius = (fpAttr and fpAttr > 0) and fpAttr
                                    or (UNIT_DATA[moveCarry.Name] and UNIT_DATA[moveCarry.Name].radius)
                                    or (PlacementCheck and PlacementCheck.DEFAULT_CIRCLE or 1.3164)
                                local height = (PlacementCheck and PlacementCheck.DEFAULT_HEIGHT) or 2.8112
                                local bestSpot, bestSpotSc = nil, -1e9
                                for _, item in ipairs(cachedGroundSpotsMid) do
                                    local p = item.pos
                                    if not isSpotBlacklisted(p.X, p.Z) then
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
                                end

                                if bestSpot then
                                    local movedTodo = readyTodo
                                    local chosenSpot = bestSpot
                                    if moveCarry.Name == "Geto [Evo]" then
                                        getoMinBossDist[tostring(moveCarry:GetAttribute("IUUID") or moveCarry)] = nil
                                    end
                                    pcall(function()
                                        unitEvent:FireServer("SpecialAbility", {
                                            unit = movedTodo,
                                            Targets = {
                                                Move = moveCarry,
                                                Position = CFrame.new(chosenSpot + Vector3.new(0, 1, 0)),
                                                Rot = 0,
                                            },
                                        })
                                    end)
                                    task.delay(0.7, function()
                                        if alive and movedTodo and movedTodo.Parent and movedTodo:GetAttribute("AbilityUsedUp") ~= true then
                                            blacklistSpot(chosenSpot)
                                            logLine("Boogie Woogie spot rejected -> blacklisted")
                                        end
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

        -- End-of-run farm sell (W97+ Extreme / W35 Hard): liquidate Speedwagon to finish final Gojo/Toji/Geto/Anti-Air upgrades
        -- On Hard (<=35W), only sell on W35 if an unmaxed carry actually lacks Yen!
        if farmModel and wave >= sellFarmWave and not farmSoldThisRun then
            local anyUnmaxedCarry = false
            for _, m in ipairs(combatModels) do
                local lvl, maxLvl = getCurrentAndMaxUpgrade(m)
                if lvl < maxLvl and (getUnitTier(m.Name) >= 80 or HYBRID_UNITS[m.Name]) then
                    if matchMaxWaves > 35 then
                        anyUnmaxedCarry = true
                        break
                    else
                        local needP = getUpgradePrice(m)
                        if needP and needP > yen then
                            anyUnmaxedCarry = true
                            break
                        end
                    end
                end
            end
            if anyUnmaxedCarry and canAct("sellFarm", 3.0) then
                farmSoldThisRun = true
                logLine("Wave " .. wave .. ": selling Speedwagon for final boss upgrades")
                pcall(function() unitEvent:FireServer("Sell", { unit = farmModel }) end)
                return true
            end
        end

        -- W96-W99 Cursed Inheritance Proactive Feed (Extreme 100W only — MUST run BEFORE Liquidation so Lv.3 fillers NEVER burn 1 of 3 transfers!):
        -- When holding CursedInheritance (up to 3 uses), sacrifice maxed weak Ground-only fillers (Nanami/Jogo/Mahito = 50% vs Flying!)
        -- to hand +35% DMG, +15% Range & +10% Crit directly onto our #1 W100 Anti-Air / Gojo carry!
        if matchMaxWaves > 35 and wave >= 96 and wave < matchMaxWaves and unitEvent and hasAugment("CursedInheritance")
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

        -- W96-W100 Emergency Carry-Max Liquidation (Extreme 100W only):
        -- NEVER enter W100 Kurourushi with Gojo [Reborn] stuck at L1-L6 or unmaxed Hybrid carries!
        -- Runs AFTER CursedInheritance feed, skips while inheritPending, and delays Itadori [Evo] liquidation to W99-W100!
        if matchMaxWaves > 35 and wave >= 96 and unitEvent and (not (cgState and cgState.inheritPending)) and (farmSoldThisRun or farmModel == nil or wave >= 98) and #combatModels >= 10 then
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
                    if wave >= (matchMaxWaves - 1) and needUnit.Name == "Gojo [Reborn]" and not isGroundFiller and m.Name == "Itadori [Evo]" then
                        isGroundFiller = true -- Delay Itadori liquidation to W99-W100 only!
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
                    local minPlaceTier = 40
                    if placedN < maxCap and getUnitTier(uName) >= minPlaceTier then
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
        local didAction = false
        if #combatModels == 0 and #combatSlots > 0 then
            local s = combatSlots[1]
            if yen >= s.price and canAct("place_first", 0.20) then
                local spot = findBestSpot(s.unit, placedModels)
                if spot then
                    local placedNew = placeUnitFromSlot(s.slot, s.unit, s.uuid, spot)
                    if placedNew then
                        didAction = true
                        yen = math.max(0, math.min(getYen(), yen - s.price))
                        if typeof(placedNew) == "Instance" then
                            table.insert(placedModels, placedNew)
                            table.insert(combatModels, placedNew)
                        else
                            return true
                        end
                    end
                end
            end
            if #combatModels == 0 then
                return didAction -- Save for 1st defender!
            end
        end

        if not farmModel and farmSlot and wave < sellFarmWave then
            if yen >= farmSlot.price and canAct("place_farm", 0.20) then
                local spot = findBestSpot("Speedwagon", placedModels)
                if spot then
                    local placedFarm = placeUnitFromSlot(farmSlot.slot, "Speedwagon", farmSlot.uuid, spot)
                    if placedFarm then
                        didAction = true
                        yen = math.max(0, math.min(getYen(), yen - farmSlot.price))
                        if typeof(placedFarm) == "Instance" then
                            farmModel = placedFarm
                            table.insert(placedModels, placedFarm)
                        else
                            return true
                        end
                    end
                end
            end
            if not farmModel then
                return didAction -- Save 750 Yen for Speedwagon on Wave 1!
            end
        end

        -- Pre-scan placed Mythic+ / S-Tier / Gojo+Hybrid / Anti-Air / Hard-Core upgrade status
        local hasUnmaxedMythic = false
        local hasUnmaxedSTier = false
        local hasUnmaxedAntiAir = false
        local hasUnmaxedGojoOrHybrid = false
        local hasUnmaxedGeto = false
        local hasUnmaxedHardCore = false
        local placedItadoriCount = 0
        local maxedItadoriCount = 0
        for _, m in ipairs(combatModels) do
            local lvl, maxLvl = getCurrentAndMaxUpgrade(m)
            if m.Name == "Itadori [Evo]" then
                placedItadoriCount = placedItadoriCount + 1
                if lvl >= maxLvl then
                    maxedItadoriCount = maxedItadoriCount + 1
                end
            end
            if lvl < maxLvl then
                local uTier = getUnitTier(m.Name)
                if uTier >= 70 then
                    hasUnmaxedMythic = true
                end
                if uTier >= 92 then
                    hasUnmaxedSTier = true
                end
                if HYBRID_UNITS[m.Name] then
                    hasUnmaxedAntiAir = true
                    hasUnmaxedGojoOrHybrid = true
                elseif m.Name == "Gojo [Reborn]" then
                    hasUnmaxedGojoOrHybrid = true
                end
                if m.Name == "Itadori [Evo]" then
                    hasUnmaxedHardCore = true
                elseif m.Name == "Geto [Evo]" then
                    hasUnmaxedGeto = true
                elseif uTier >= 92 or HYBRID_UNITS[m.Name] then
                    hasUnmaxedHardCore = true
                end
            end
        end
        local hasUnmaxedItadori = (maxedItadoriCount < math.min(3, placedItadoriCount))
        if hasUnmaxedGeto and not hasUnmaxedItadori then
            hasUnmaxedHardCore = true
        end

        -- PHASE B: Place high-priority S/A combat units sitting in HUD (loops ALL combatSlots so an unplaceable top slot never stalls lower slots!)
        local baseHp = getBaseHP()
        local greedyEcoSafe = (wave <= 20) and (baseHp >= 92) or (baseHp >= CONFIG.GreedyHpThreshold)
        if #combatSlots > 0 then
            local farmLvl, farmMax = 7, 7
            if farmModel then farmLvl, farmMax = getCurrentAndMaxUpgrade(farmModel) end

            local farmEcoTarget = (matchMaxWaves <= 35) and 4 or 5
            for _, slotInfo in ipairs(combatSlots) do
                -- When BaseHP is clean, rush Speedwagon to target eco level on Extreme (on Hard <=35W, urgentFarmEco & deferFiller are ALWAYS false!)
                local urgentFarmEco = (matchMaxWaves > 35) and (farmModel ~= nil and farmLvl < farmEcoTarget and wave <= 16 and greedyEcoSafe and #combatModels >= 1 and slotInfo.tier < 88)
                -- Late game (Extreme W75+): do NOT burn Yen placing low-tier Ground fillers while S-Tiers still need upgrades!
                local deferFiller = (matchMaxWaves > 35) and (wave >= 75 and hasUnmaxedSTier and slotInfo.tier < 84 and not HYBRID_UNITS[slotInfo.unit])
                if not urgentFarmEco and not deferFiller then
                    if yen >= slotInfo.price then
                        if canAct("place_" .. slotInfo.slot, 0.20) then
                            local spot = findBestSpot(slotInfo.unit, placedModels)
                            if spot then
                                local placedNew = placeUnitFromSlot(slotInfo.slot, slotInfo.unit, slotInfo.uuid, spot)
                                if placedNew then
                                    didAction = true
                                    yen = math.max(0, math.min(getYen(), yen - slotInfo.price))
                                    if typeof(placedNew) == "Instance" then
                                        table.insert(placedModels, placedNew)
                                        table.insert(combatModels, placedNew)
                                    else
                                        return true
                                    end
                                end
                            end
                        end
                    elseif slotInfo.tier >= 88 and (matchMaxWaves <= 35 or farmLvl >= 3 or wave >= 15) then
                        -- Hold Yen for Gojo/Geto/Yuta/Toji/Sukuna ONLY if a valid placement spot actually exists!
                        local spot = findBestSpot(slotInfo.unit, placedModels)
                        if spot then
                            return didAction
                        end
                    end
                end
            end
        end

        -- Multi-Upgrade Burst Loop (up to 4 upgrades per tick so newly placed carries rocket Lv.0 -> Lv.8 in ~0.2s instead of ~2.2s!)
        for _ = 1, 4 do
            local stepUpgraded = false

            -- Re-evaluate placed carry upgrade flags inside burst so Focus-Max & Trio gates stay 100% live!
            hasUnmaxedMythic = false
            hasUnmaxedSTier = false
            hasUnmaxedAntiAir = false
            hasUnmaxedGojoOrHybrid = false
            hasUnmaxedGeto = false
            hasUnmaxedHardCore = false
            placedItadoriCount = 0
            maxedItadoriCount = 0
            for _, m in ipairs(combatModels) do
                local lvl, maxLvl = getCurrentAndMaxUpgrade(m)
                if m.Name == "Itadori [Evo]" then
                    placedItadoriCount = placedItadoriCount + 1
                    if lvl >= maxLvl then
                        maxedItadoriCount = maxedItadoriCount + 1
                    end
                end
                if lvl < maxLvl then
                    local uTier = getUnitTier(m.Name)
                    if uTier >= 70 then hasUnmaxedMythic = true end
                    if uTier >= 92 then hasUnmaxedSTier = true end
                    if HYBRID_UNITS[m.Name] then
                        hasUnmaxedAntiAir = true
                        hasUnmaxedGojoOrHybrid = true
                    elseif m.Name == "Gojo [Reborn]" then
                        hasUnmaxedGojoOrHybrid = true
                    end
                    if m.Name == "Itadori [Evo]" then
                        hasUnmaxedHardCore = true
                    elseif m.Name == "Geto [Evo]" then
                        hasUnmaxedGeto = true
                    elseif uTier >= 92 or HYBRID_UNITS[m.Name] then
                        hasUnmaxedHardCore = true
                    end
                end
            end
            hasUnmaxedItadori = (maxedItadoriCount < math.min(3, placedItadoriCount))
            if hasUnmaxedGeto and not hasUnmaxedItadori then
                hasUnmaxedHardCore = true
            end

            -- PHASE C: Staggered Safe Speedwagon Farm Rush (Hard <=35W: L0->L2 instant, L2->L3 after Carry>=L2, L3->L4 after Carry>=L3, cap L4 < W16!)
            if farmModel and wave < math.min(75, sellFarmWave) then
                local fLvl, fMax = getCurrentAndMaxUpgrade(farmModel)
                local canUpgradeFarm
                if matchMaxWaves <= 35 then
                    canUpgradeFarm = (fLvl < math.min(fMax, 4) and wave < 16)
                else
                    canUpgradeFarm = (fLvl < fMax)
                end
                if canUpgradeFarm then
                    local needLvl = 0
                    if matchMaxWaves <= 35 then
                        needLvl = (fLvl <= 1) and 0 or ((fLvl == 2) and 2 or 3)
                    else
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
                        if fPrice and yen >= fPrice and canAct("upg_farm", 0.03) then
                            pcall(function() unitEvent:FireServer("Upgrade", { unit = farmModel }) end)
                            localUpgradeBoost[farmModel] = { lvl = fLvl + 1, untilAt = os.clock() + 0.45 }
                            yen = math.max(0, yen - fPrice)
                            didAction = true
                            stepUpgraded = true
                            logLine(string.format("Upgraded Speedwagon -> Lv.%d/%d (%d Yen)", fLvl + 1, fMax, fPrice))
                        elseif (matchMaxWaves > 35 and fPrice and wave <= 22 and greedyEcoSafe and fPrice <= 10500)
                            or (matchMaxWaves <= 35 and fPrice and wave <= 15 and fLvl < 4 and fPrice <= 6500) then
                            return didAction
                        end
                    end
                end
            end

            if not stepUpgraded then
                -- PHASE D: Strict Priority Combat Upgrades
                local restrictHardCore = (matchMaxWaves <= 35) and (wave >= 24) and hasUnmaxedHardCore
                local lateBossUpgradeLock = (matchMaxWaves > 35) and (wave >= (matchMaxWaves - 5)) and hasUnmaxedGojoOrHybrid
                local restrictToSTier = (matchMaxWaves > 35) and (not lateBossUpgradeLock) and hasUnmaxedSTier and (wave >= 26)
                local restrictToAntiAir = (matchMaxWaves > 35) and (not lateBossUpgradeLock) and (not restrictToSTier) and hasUnmaxedAntiAir and (wave >= 75)

                local bestUpgModel, bestUpgPrice, bestUpgScore, bestLvl, bestMax = nil, nil, -1, 0, 0
                local bestOverallModel, bestOverallPrice, bestOverallScore = nil, nil, -1
                local waitingForPriority = false

                for _, m in ipairs(combatModels) do
                    local lvl, maxLvl = getCurrentAndMaxUpgrade(m)
                    if lvl < maxLvl then
                        local tier = getUnitTier(m.Name)
                        local allowed = true
                        if matchMaxWaves <= 35 and hasUnmaxedItadori and (m.Name == "Yuta [Evo]" or m.Name == "Sukuna") then
                            allowed = false
                        elseif restrictHardCore then
                            if m.Name == "Geto [Evo]" then
                                allowed = not hasUnmaxedItadori
                            else
                                allowed = (m.Name == "Itadori [Evo]" or tier >= 92 or HYBRID_UNITS[m.Name] == true)
                            end
                        elseif matchMaxWaves <= 35 and hasUnmaxedMythic and tier < 70 then
                            allowed = false
                        elseif lateBossUpgradeLock then
                            allowed = (m.Name == "Gojo [Reborn]" or HYBRID_UNITS[m.Name] == true)
                        elseif restrictToSTier then
                            if wave >= 70 then
                                allowed = (tier >= 92)
                            else
                                allowed = (tier >= 92) or (tier >= 83 and lvl < 4)
                            end
                        elseif restrictToAntiAir then
                            allowed = (HYBRID_UNITS[m.Name] == true)
                        end

                        if allowed then
                            local price = getUpgradePrice(m)
                            if price and price > 0 then
                                local iuuid = m:GetAttribute("IUUID")
                                local pInfo = iuuid and syncPlaced[iuuid]
                                local tMult = getTraitDpsMultiplier(pInfo and pInfo.trait)

                                local milestoneBonus = 1.0
                                if matchMaxWaves <= 35 then
                                    if m.Name == "Toji [Evo]" then
                                        milestoneBonus = 1.95
                                    elseif m.Name == "Itadori [Evo]" then
                                        milestoneBonus = 1.85
                                    elseif m.Name == "Gojo [Reborn]" then
                                        milestoneBonus = (lvl >= 5) and 2.2 or 1.45
                                    elseif m.Name == "Geto [Evo]" then
                                        milestoneBonus = 0.75
                                    elseif wave >= 24 and HYBRID_UNITS[m.Name] then
                                        milestoneBonus = 1.50
                                    elseif tier >= 92 then
                                        milestoneBonus = 1.30
                                    end
                                    milestoneBonus = milestoneBonus * (1.0 + lvl * 0.14)
                                else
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
                                end

                                local score = (tier * tier * tMult * milestoneBonus) / (price ^ 0.45)

                                if score > bestOverallScore then
                                    bestOverallScore = score
                                    bestOverallModel = m
                                    bestOverallPrice = price
                                end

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

                -- Hold Yen on Extreme W95+ (or whenever Gojo [Reborn] is top target on Extreme) so cheaper upgrades NEVER drain liquidation Yen!
                -- On Hard (<=35W): only hold Yen when already >=55% toward bestOverallModel or within 6.5k (4.5k on W35),
                -- so cheap Lv.0-3 carries grab immediate DPS spikes instead of freezing the whole board while saving 35k!
                if bestOverallModel and bestOverallPrice and yen < bestOverallPrice then
                    if matchMaxWaves > 35 and (wave >= (matchMaxWaves - 5) or bestOverallModel.Name == "Gojo [Reborn]") then
                        return didAction
                    elseif matchMaxWaves <= 35 then
                        local gap = bestOverallPrice - yen
                        if (wave < matchMaxWaves and (gap <= 6500 or yen >= bestOverallPrice * 0.55)) or (wave >= matchMaxWaves and gap <= 4500) then
                            return didAction
                        end
                    end
                end

                if bestUpgModel and bestUpgPrice then
                    if canAct("upg_unit", 0.03) then
                        pcall(function() unitEvent:FireServer("Upgrade", { unit = bestUpgModel }) end)
                        localUpgradeBoost[bestUpgModel] = { lvl = bestLvl + 1, untilAt = os.clock() + 0.45 }
                        yen = math.max(0, yen - bestUpgPrice)
                        didAction = true
                        stepUpgraded = true
                        logLine(string.format("Upgraded %s Lv.%d/%d (%d Yen)", bestUpgModel.Name, bestLvl + 1, bestMax, bestUpgPrice))
                    end
                elseif waitingForPriority then
                    return didAction
                end
            end

            if not stepUpgraded then
                break
            end
        end

        return didAction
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

        -- Detect in-place match restart (GameFinished cleared OR wave dropped significantly even if lag skipped wave 1!)
        if matchFinishedHandled and (not finished) then
            runSafe("reset", resetRunState)
        elseif lastWaveSeen >= 8 and wave > 0 and wave < lastWaveSeen - 5 then
            runSafe("reset", resetRunState)
        end
        if wave > 0 then
            if wave ~= lastWaveSeen then
                waveStartClock = os.clock()
            end
            lastWaveSeen = wave
        end

        if CONFIG.Enabled then
            local leaveReason = shouldAutoSummonNow(true)
            if leaveReason then
                updateHud((leaveReason == "abuse" and "SHINY ADMIN ABUSE!\n" or "MANUAL SUMMON!\n") .. "Returning to Lobby...")
                requestLobbyEscape(leaveReason)
                task.wait(1.0)
            else
                -- Auto-start vote
                if not started and not finished and canAct("startVote", 0.25) then
                    if Packets and Packets.StartVoteRequest then
                        pcall(function() Packets.StartVoteRequest:Fire() end)
                    end
                    if gameStartVoteEvent and gameStartVoteEvent:IsA("RemoteEvent") then
                        pcall(function() gameStartVoteEvent:FireServer(true) end)
                    end
                end

                -- Auto-skip wave backup (STRICTLY gated by speedGearAutoSkip so Gear 2/3 safety bursts never pile waves!)
                if started and not finished and speedGearAutoSkip and (runSafe("canSkip", canSkipWave) == true) and Packets and Packets.SkipVoteRequest and canAct("skipWave", 0.12) then
                    pcall(function() Packets.SkipVoteRequest:Fire(true) end)
                end

                -- Fast Auto-retry backup if GameFinished == true (never waits 4.5s unless EndGame event hasn't arrived within 0.7s!)
                if finished and voteEvent and canAct("endRetry", 0.5) then
                    local vf = ReplicatedStorage:FindFirstChild("Votes")
                    local gf = vf and vf:FindFirstChild("GameFinish")
                    local pv = gf and gf:FindFirstChild("PlayerVote")
                    local myVoteObj = pv and pv:FindFirstChild(LocalPlayer.Name)
                    local alreadyVoted = (myVoteObj and myVoteObj:IsA("StringValue") and myVoteObj.Value == "Restart")
                    if not alreadyVoted then
                        if not matchFinishedHandled then
                            if matchFinishedAt == 0 then
                                matchFinishedAt = os.clock()
                            elseif (os.clock() - matchFinishedAt >= 0.7 and myVoteObj ~= nil) or (os.clock() - matchFinishedAt >= 3.0) then
                                restartVotedForRun = true
                                logLine("Fallback EndGame -> voting GameFinish Restart")
                                pcall(function() voteEvent:FireServer("GameFinish", "Restart") end)
                            end
                        elseif myVoteObj ~= nil or (matchFinishedAt > 0 and os.clock() - matchFinishedAt >= 2.5) then
                            restartVotedForRun = true
                            pcall(function() voteEvent:FireServer("GameFinish", "Restart") end)
                        end
                    end
                end

                if not finished then
                    -- Count real Mythic+ combat units (>=70) and Hybrid/Air units for Gearbox safety
                    local minLiveCombatTier = 70
                    local liveCombatCount = 0
                    local liveHybridCount = 0
                    for _, m in ipairs(placedModels) do
                        if m.Name ~= "Speedwagon" then
                            if getUnitTier(m.Name) >= minLiveCombatTier then
                                liveCombatCount = liveCombatCount + 1
                            end
                            if HYBRID_UNITS[m.Name] then
                                liveHybridCount = liveHybridCount + 1
                            end
                        end
                    end
                    local liveBoss = runSafe("bossAlive", isBossAlive, wave) == true

                    -- Dynamic 3-gear speed controller (W1-W4 safe 2x on Extreme / W1 Chaos on Hard -> Chaos 100 -> Anti-Stall 2x bursts -> Final Boss 2x)
                    runSafe("gear", updateSpeedGear, started, wave, getBaseHP(), liveCombatCount, liveHybridCount, liveBoss)

                    -- Keep active abilities + boss targeting synced
                    runSafe("abilities", manageAbilitiesAndTargeting, placedModels, wave)

                    -- 1. Free Culling actions (Prep Vote, AutoRemove batch, Multi-Orb burst, Soul Collector, Inheritance, HUD Forfeit)
                    runSafe("freeCG", processFreeCullingActions, placedModels)

                    -- 2. Cursed Tablet SP purchases (runs EVERY tick — never starved by UseOrb! Drains up to 3 purchases/tick!)
                    for _ = 1, 3 do
                        local bought = runSafe("shopCG", processCursedTabletShop, placedModels)
                        if not bought or not (cgState and (tonumber(cgState.cp) or 0) >= 65) then
                            break
                        end
                    end

                    -- 3. Yen placement + instant fall-through into up to 4 upgrades/tick!
                    local didYen = runSafe("yen", processYenActions, placedModels)

                    -- Refresh HUD after actions if anything changed
                    if didYen then
                        local postPlaced = runSafe("placed2", getOwnedPlacedModels) or placedModels
                        pcall(refreshMatchHud, getWave(), getYen(), #postPlaced, finished)
                    end
                end
            end
        end

        task.wait((matchMaxWaves <= 35) and 0.06 or CONFIG.TickInterval)
    end
end

-- ============================================================================
-- 11. ENTRYPOINT DISPATCH (AFK CHAMBER ESCAPE / LOBBY / MATCH)
-- ============================================================================
if AFK_PLACE_IDS[game.PlaceId] then
    buildHud("AFK->LOBBY")
    local targetLobbyId = (game.PlaceId == 110856386419404) and TESTING_LOBBY_PLACE_ID or LOBBY_PLACE_ID
    logLine("AFK Chamber detected (" .. tostring(game.PlaceId) .. ") -> escaping to Lobby (" .. tostring(targetLobbyId) .. ")!")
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
        -- Wait 5s for server LobbyTeleport before falling back to client TeleportService (prevents 'Previous teleport in progress' race!)
        local waitEnd = os.clock() + 5.0
        while alive and os.clock() < waitEnd do
            task.wait(0.25)
        end
        if not alive then break end
        pcall(function()
            tpSvc:Teleport(targetLobbyId, LocalPlayer)
        end)
        local retryEnd = os.clock() + 5.0
        while alive and os.clock() < retryEnd do
            task.wait(0.25)
        end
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
