--!nocheck
--!optimize 2
--==============================================================================
-- Anime Reborn — All-in-One Tournament FPS Boost + Turbo-Skip (v3.0 Unified)
-- Category : FPS & Wave Optimization (Match + Safe Lobby No-Op for Skip)
-- Target   : PlaceId 87213590469285 (Match) / 17046374415 (Lobby)
-- Cleanup  : getgenv()._AR_FPS_BOOST_STOP()
-- Features : Zero Unit/Trait VFX, Flat Enemy Blocks, Live BossBar, ~8.04s Skip
--==============================================================================

local type, tonumber, tostring, pairs, ipairs, pcall =
    type, tonumber, tostring, pairs, ipairs, pcall
local string_format, string_sub = string.format, string.sub
local table_insert, table_clear = table.insert, table.clear
local task_wait, task_spawn, task_defer, task_delay, os_clock =
    task.wait, task.spawn, task.defer, task.delay, os.clock
local Color3_fromRGB = Color3.fromRGB

local env = (type(getgenv) == "function" and getgenv()) or _G
local OVR = type(env.AR_FPS_BOOST_CFG) == "table" and env.AR_FPS_BOOST_CFG or {}
local function opt(k, def)
    if OVR[k] ~= nil then return OVR[k] end
    return def
end

local KEEP_ENEMY_BOX    = opt("KEEP_ENEMY_BOX", true)    -- Lightweight flat blocks (false = invisible ghost)
local KEEP_HP_BARS      = opt("KEEP_HP_BARS", false)     -- Mob overheads OFF for 90+ FPS (top Boss HP bar stays live!)
local STRIP_UNIT_VFX    = opt("STRIP_UNIT_VFX", true)    -- Strip unit attack VFX & Trait Auras
local ENABLE_TURBO_SKIP = opt("ENABLE_TURBO_SKIP", true) -- Pre-fire SkipVoteRequest around +4.72..5.30s
local TARGET_FPS_CAP    = opt("TARGET_FPS_CAP", 120)
local VERBOSE_SKIP_LOG  = opt("VERBOSE_SKIP_LOG", false)
local LOBBY_PLACE_ID    = 17046374415

local _cloneref = (type(cloneref) == "function" and cloneref)
    or (type(env.cloneref) == "function" and env.cloneref)
    or function(x) return x end
local _setid     = setthreadidentity or setidentity or env.setthreadidentity or env.setidentity
local _setfps    = setfpscap or env.setfpscap
local _sethidden = sethiddenproperty or env.sethiddenproperty
local _destroy   = game.Destroy

local function svc(name)
    local ok, s = pcall(game.GetService, game, name)
    return (ok and s and _cloneref(s)) or game:GetService(name)
end

if type(env._AR_FPS_BOOST_STOP) == "function" then
    pcall(env._AR_FPS_BOOST_STOP)
end
if type(_G._AR_TSKIP_STOP) == "function" then
    pcall(_G._AR_TSKIP_STOP)
end

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local alive = true
local conns = {}
local function track(c)
    if c then table_insert(conns, c) end
    return c
end

local function stopAll()
    if not alive then return end
    alive = false
    for i = 1, #conns do
        pcall(conns[i].Disconnect, conns[i])
    end
    table_clear(conns)
    env._AR_FPS_BOOST_STOP = nil
    _G._AR_TSKIP_STOP = nil
end
env._AR_FPS_BOOST_STOP = stopAll
_G._AR_TSKIP_STOP = stopAll

local Players           = svc("Players")
local Workspace         = svc("Workspace")
local Lighting          = svc("Lighting")
local ReplicatedStorage = svc("ReplicatedStorage")
local CollectionService = svc("CollectionService")

if type(_setfps) == "function" and tonumber(TARGET_FPS_CAP) and TARGET_FPS_CAP > 0 then
    pcall(_setfps, TARGET_FPS_CAP)
end

-- O(1) ClassName lookup tables (eliminates chained :IsA() C-bridge overhead across 30k+ nodes)
local DESTROY_MAP_CLASSES = {
    ParticleEmitter = true, Beam = true, Trail = true,
    Fire = true, Smoke = true, Sparkles = true,
    PointLight = true, SpotLight = true, SurfaceLight = true,
    SurfaceAppearance = true, Decal = true, Texture = true,
}

local DESTROY_UNIT_FX_CLASSES = {
    ParticleEmitter = true, Beam = true, Trail = true,
    Fire = true, Smoke = true, Sparkles = true,
    PointLight = true, SpotLight = true, SurfaceLight = true,
}

-- Rollback-lock detector: never call SettingsEvent:FireServer if a UTF-8 Keybinds lock is armed
local POISON_KEY = "\xF4\x90\x80\x80"
local function isRollbackLockArmed()
    if env._AR_ROLLBACK_LOCK_ACTIVE == true then return true end
    local ok, armed = pcall(function()
        local libs = ReplicatedStorage:FindFirstChild("Libs")
        local apiMod = libs and libs:FindFirstChild("DataAccessAPIClient")
        if not apiMod then return false end
        local prof = require(apiMod):GetAPI():GetLocalProfileClass()
        local data = prof and prof.Profile and prof.Profile.Data
        local kb = data and data.Settings and data.Settings.Keybinds
        return type(kb) == "table" and kb[POISON_KEY] ~= nil
    end)
    return ok and armed == true
end

-- 1. Engine Lighting & Graphics -> Level 1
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
        elseif eff.ClassName == "Atmosphere" or eff.ClassName == "Clouds" then
            pcall(_destroy, eff)
        end
    end
    if type(_sethidden) == "function" then
        pcall(_sethidden, Lighting, "Technology", Enum.Technology.Compatibility)
    end
    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
    end)
    local ter = Workspace:FindFirstChildOfClass("Terrain")
    if ter then
        ter.WaterWaveSize = 0
        ter.WaterWaveSpeed = 0
        ter.WaterReflectance = 0
        ter.WaterTransparency = 0
    end
end)

-- 2. Apply built-in Anime Reborn Zero-VFX settings (Identity-2 safe + Rollback-lock safe)
task_spawn(function()
    if type(_setid) == "function" then pcall(_setid, 2) end
    local payload = {
        LowGFX = true,
        ReduceMapShadows = true,
        ReduceMapLights = true,
        ReduceMapEffects = true,
        ShowDepthOfField = false,
        CameraShake = false,
        ReducedBloomntensity = true,
        PerformantWindows = true,
        DisableAnimatedGradients = true,
        DisableInventoryAnimations = true,
        UnitVFX = false,
        ShowOthersVFX = false,
        ShowEnemyDeathVFX = false,
        StatusEffectVFX = false,
        DamageIndicator = false,
        ShowMobOverheads = KEEP_HP_BARS,
        ShowUnitOverheads = false,
        ShowUnitAuras = false,
        ShowUnitCircles = true,
        ShowBuffIndicators = false,
        ShowOtherPlayers = false,
        ShowOthersUnits = false,
        ShowOthersCosmetics = false,
        DisableOwnSummonEffects = true,
        DisableOtherSummonEffects = true,
    }
    local lp = Players.LocalPlayer
    if lp then
        pcall(lp.SetAttribute, lp, "ShowMobOverheads", KEEP_HP_BARS)
    end
    if not isRollbackLockArmed() then
        local ev = ReplicatedStorage:FindFirstChild("Events")
        local settingsEv = ev and ev:FindFirstChild("SettingsEvent")
        if settingsEv and settingsEv.ClassName == "RemoteEvent" then
            pcall(settingsEv.FireServer, settingsEv, payload)
        end
    end
    local libs = ReplicatedStorage:FindFirstChild("Libs")
    local csMod = libs and libs:FindFirstChild("ClientSettings")
    if csMod then
        local ok, cs = pcall(require, csMod)
        if ok and type(cs) == "table" then
            for k, v in pairs(payload) do cs[k] = v end
        end
    end
    local rsMod = libs and libs:FindFirstChild("RuntimeState")
    if rsMod then
        local ok, rs = pcall(require, rsMod)
        if ok and type(rs) == "table" and type(rs.ClientSettings) == "table" then
            local dst = rs.ClientSettings
            for k, v in pairs(payload) do dst[k] = v end
        end
    end
end)

-- 3. Simplify Map materials/shadows/decals (chunked 500/frame, keeps roads & placement areas visible)
task_spawn(function()
    local mapFolder = Workspace:FindFirstChild("Map")
    if not mapFolder then return end
    local plastic = Enum.Material.SmoothPlastic
    local list = mapFolder:GetDescendants()
    for i = 1, #list do
        if not alive then break end
        local d = list[i]
        if d and d.Parent then
            local cls = d.ClassName
            if DESTROY_MAP_CLASSES[cls] then
                pcall(_destroy, d)
            elseif d:IsA("BasePart") then
                d.CastShadow = false
                d.Material = plastic
                d.Reflectance = 0
            end
        end
        if (i % 500) == 0 then task_wait() end
    end
end)

-- 4. Ghost-Box Enemy Stripper (preserves NPCOverhead hidden on HRP so BossBar updates live!)
local COL_ALLY  = Color3_fromRGB(70, 180, 255)
local COL_ENEMY = Color3_fromRGB(235, 65, 65)
local MAT_FLAT  = Enum.Material.SmoothPlastic

local function stopAndDestroyAnimator(anim)
    local ok, tracks = pcall(anim.GetPlayingAnimationTracks, anim)
    if ok and type(tracks) == "table" then
        for i = 1, #tracks do
            local tr = tracks[i]
            pcall(tr.Stop, tr, 0)
        end
    end
    pcall(_destroy, anim)
end

local function stripEnemy(model, isAlly)
    if not (model and model.Parent) then return end
    local hrp = model:FindFirstChild("HumanoidRootPart")
    local desc = model:GetDescendants()
    for i = 1, #desc do
        local d = desc[i]
        local cls = d.ClassName
        if cls == "Animator" then
            stopAndDestroyAnimator(d)
        elseif cls == "BillboardGui" and d.Name == "NPCOverhead" then
            if hrp and d.Parent ~= hrp then
                d.Adornee = hrp
                d.Parent = hrp
            end
            if not KEEP_HP_BARS then
                d.Enabled = false
            end
        end
    end

    local children = model:GetChildren()
    for i = 1, #children do
        local ch = children[i]
        if ch.Name == "HumanoidRootPart" and ch:IsA("BasePart") then
            ch.Transparency = KEEP_ENEMY_BOX and 0.25 or 1
            ch.Material = MAT_FLAT
            ch.Color = isAlly and COL_ALLY or COL_ENEMY
            ch.CastShadow = false
            ch.CanCollide = false
            ch.CanTouch = false
            ch.CanQuery = false

            local subs = ch:GetChildren()
            for j = 1, #subs do
                local sub = subs[j]
                local sCls = sub.ClassName
                if sCls == "BillboardGui" or sCls == "SurfaceGui" then
                    if not KEEP_HP_BARS then
                        sub.Enabled = false
                    end
                else
                    pcall(_destroy, sub)
                end
            end
        elseif ch.Name ~= "AnimationController" then
            pcall(_destroy, ch)
        end
    end
end

local function hookEnemyFolder(folderName, isAlly)
    local function attach(folder)
        local list = folder:GetChildren()
        for i = 1, #list do
            task_defer(stripEnemy, list[i], isAlly)
        end
        track(folder.ChildAdded:Connect(function(ch)
            task_delay(0.06, function()
                if alive then stripEnemy(ch, isAlly) end
            end)
        end))
    end
    local existing = Workspace:FindFirstChild(folderName)
    if existing then
        attach(existing)
    elseif game.PlaceId ~= LOBBY_PLACE_ID then
        task_spawn(function()
            local f = Workspace:WaitForChild(folderName, 15)
            if alive and f then attach(f) end
        end)
    end
end

hookEnemyFolder("NPC_Client_Models", false)
hookEnemyFolder("AllyNPC_Client_Models", true)

-- 5. Strip Own Unit VFX & Trait Auras (event-driven CollectionService tag signals, zero GetTags churn!)
if STRIP_UNIT_VFX then
    task_spawn(function()
        if type(_setid) == "function" then pcall(_setid, 2) end
        local reg = ReplicatedStorage:FindFirstChild("Registry")
        local tbm = reg and reg:FindFirstChild("TraitBaseMethods")
        if tbm then
            local ok, mod = pcall(require, tbm)
            if ok and type(mod) == "table" then
                mod.ApplyEffectToModel = function() return false end
                mod.Apply = function() end
            end
        end
    end)

    local watchedAuraTags = {}
    local function destroyDeferred(inst)
        task_defer(function()
            if alive and inst and inst.Parent then
                pcall(_destroy, inst)
            end
        end)
    end

    local function registerAuraTag(tag)
        if watchedAuraTags[tag] or string_sub(tag, 1, 9) ~= "TraitAura" then return end
        watchedAuraTags[tag] = true
        local tagged = CollectionService:GetTagged(tag)
        for i = 1, #tagged do
            pcall(_destroy, tagged[i])
        end
        track(CollectionService:GetInstanceAddedSignal(tag):Connect(destroyDeferred))
    end

    pcall(function()
        local allTags = CollectionService:GetAllTags()
        for i = 1, #allTags do
            registerAuraTag(allTags[i])
        end
    end)
    for _, commonTag in ipairs({ "TraitAura", "TraitAuraVFX", "TraitAuraEffect", "TraitAuraParticle" }) do
        pcall(registerAuraTag, commonTag)
    end

    local function killUnitFx(d)
        if not (d and d.Parent) then return end
        if DESTROY_UNIT_FX_CLASSES[d.ClassName] then
            pcall(_destroy, d)
        elseif d:IsA("BasePart") then
            d.CastShadow = false
        end
    end

    local function stripUnitVis(model)
        if not (model and model.Parent) then return end
        local desc = model:GetDescendants()
        for i = 1, #desc do
            killUnitFx(desc[i])
        end
    end

    local function attachUV(folder)
        local children = folder:GetChildren()
        for i = 1, #children do
            task_defer(stripUnitVis, children[i])
        end
        track(folder.ChildAdded:Connect(function(ch)
            task_delay(0.12, function()
                if alive then stripUnitVis(ch) end
            end)
        end))
        track(folder.DescendantAdded:Connect(function(d)
            if alive then task_defer(killUnitFx, d) end
        end))
    end

    local uv = Workspace:FindFirstChild("UnitVisuals")
    if uv then
        attachUV(uv)
    elseif game.PlaceId ~= LOBBY_PLACE_ID then
        task_spawn(function()
            local f = Workspace:WaitForChild("UnitVisuals", 15)
            if alive and f then attachUV(f) end
        end)
    end
end

-- 6. Auto-clear transient VFX / Effects / Weather folders (NEVER touches Workspace.Temp!)
for _, topName in ipairs({ "Effects", "Debris", "IC_WeatherFX", "SecretTrailNPCs" }) do
    local f = Workspace:FindFirstChild(topName)
    if f then
        local children = f:GetChildren()
        for i = 1, #children do
            pcall(_destroy, children[i])
        end
        track(f.ChildAdded:Connect(function(ch)
            task_defer(function()
                if alive and ch and ch.Parent then
                    pcall(_destroy, ch)
                end
            end)
        end))
    end
end

-- 7. Surgical Zero-Spam Turbo Wave Skip (Match-only, bounded retries per wave)
if ENABLE_TURBO_SKIP and game.PlaceId ~= LOBBY_PLACE_ID then
    task_spawn(function()
        if type(_setid) == "function" then pcall(_setid, 2) end
        local pkMod = ReplicatedStorage:WaitForChild("Packets", 8)
        local gsMod = ReplicatedStorage:WaitForChild("GameStore", 8)
        if not (alive and pkMod and gsMod) then return end

        local okP, Packets = pcall(require, pkMod)
        local okG, GameStore = pcall(require, gsMod)
        if not (okP and okG and type(Packets) == "table" and type(GameStore) == "table") then return end
        if not (Packets.SkipVoteRequest and Packets.SkipVoteState) then return end

        local skipReq = Packets.SkipVoteRequest
        local lastWaveT = os_clock()
        local postWindowRetries = 0
        local waveDone = false

        local function fireSkip()
            pcall(skipReq.Fire, skipReq, true)
        end

        track(Packets.SkipVoteState.OnClientEvent:Connect(function(st)
            if not alive then return end
            if st == "CanSkip" then
                fireSkip()
            elseif st == "Skipped" or st == "Disabled" or st == "Hidden" then
                waveDone = true
            end
        end))

        if type(GameStore.changed) == "function" then
            track(GameStore.changed("CurrentWave"):Connect(function()
                local now = os_clock()
                local dt = now - lastWaveT
                lastWaveT = now
                postWindowRetries = 0
                waveDone = false
                if VERBOSE_SKIP_LOG and type(GameStore.get) == "function" then
                    print(string_format("[AR-TurboSkip] W%s dt=%.3fs", tostring(GameStore.get("CurrentWave")), dt))
                end
            end))
        end

        while alive do
            local el = os_clock() - lastWaveT
            if not waveDone then
                if el >= 4.72 and el <= 5.30 then
                    fireSkip()
                    task_wait(0.025)
                elseif el > 5.30 and postWindowRetries < 4 then
                    postWindowRetries = postWindowRetries + 1
                    fireSkip()
                    task_wait(0.25)
                else
                    local sleepFor = (el < 4.65) and (4.68 - el) or 0.10
                    if sleepFor > 0.25 then sleepFor = 0.25 end
                    if sleepFor < 0.02 then sleepFor = 0.02 end
                    task_wait(sleepFor)
                end
            else
                task_wait(0.10)
            end
        end
    end)
end

print("[AR-Tourney v3.0] Active! 90+ FPS, Zero Unit/Trait VFX, Live BossBar, Surgical TurboSkip Ready")
