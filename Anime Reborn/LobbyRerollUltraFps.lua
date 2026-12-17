--!nocheck
--!optimize 2
--==============================================================================
-- Anime Reborn — Standalone Lobby Reroll Ultra-FPS & RAM Purge (v3.0 Unified)
-- Category : FPS & RAM Purge (100% UTF-8 Rollback-Lock Safe: ZERO SettingsEvent)
-- Target   : PlaceId 17046374415 (Lobby)
-- Cleanup  : getgenv()._AR_LOBBY_REROLL_FPS_STOP()
-- Hotkeys  : [F9] Toggle 3D Rendering ON/OFF  |  [END] Unload & Restore 3D
--==============================================================================

local type, tonumber, pairs, ipairs, pcall =
    type, tonumber, pairs, ipairs, pcall
local string_find = string.find
local table_insert, table_clear = table.insert, table.clear
local task_wait, task_spawn, task_defer, task_delay =
    task.wait, task.spawn, task.defer, task.delay
local Instance_new, Vector3_new, Vector3_zero, CFrame_new =
    Instance.new, Vector3.new, Vector3.zero, CFrame.new

local env = (type(getgenv) == "function" and getgenv()) or _G
local OVR = type(env.AR_LOBBY_FPS_CFG) == "table" and env.AR_LOBBY_FPS_CFG or {}
local function opt(k, def)
    if OVR[k] ~= nil then return OVR[k] end
    return def
end

local CFG = {
    LOBBY_PLACE_ID        = 17046374415,
    FPS_CAP               = opt("FPS_CAP", 30),
    DISABLE_3D_RENDER     = opt("DISABLE_3D_RENDER", true),
    HIDE_ALL_GAME_GUIS    = opt("HIDE_ALL_GAME_GUIS", true), -- Custom CoreGui/gethui/_AR_PROTECTED_GUI stay visible!
    PURGE_LOBBY_3D        = opt("PURGE_LOBBY_3D", true),
    PURGE_RS_MODEL_CACHES = opt("PURGE_RS_MODEL_CACHES", true),
    TOGGLE_3D_KEY         = opt("TOGGLE_3D_KEY", Enum.KeyCode.F9),
}

local _cloneref = (type(cloneref) == "function" and cloneref)
    or (type(env.cloneref) == "function" and env.cloneref)
    or function(x) return x end
local _setid          = setthreadidentity or setidentity or env.setthreadidentity or env.setidentity
local _setfps         = setfpscap or env.setfpscap
local _sethidden      = sethiddenproperty or env.sethiddenproperty
local _getconnections = getconnections or env.getconnections
local _debug_info     = debug and debug.info
local _destroy        = game.Destroy
local _clearChildren  = game.ClearAllChildren

local function svc(name)
    local ok, s = pcall(game.GetService, game, name)
    return (ok and s and _cloneref(s)) or game:GetService(name)
end

-- Kill 927 MB AssetWarmup texture preloader as early as possible
pcall(function()
    svc("ReplicatedStorage"):SetAttribute("AssetWarmupOff", true)
end)

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players           = svc("Players")
local ReplicatedStorage = svc("ReplicatedStorage")
local RunService        = svc("RunService")
local Workspace         = svc("Workspace")
local Lighting          = svc("Lighting")
local SoundService      = svc("SoundService")
local StarterGui        = svc("StarterGui")
local UserInputService  = svc("UserInputService")

pcall(ReplicatedStorage.SetAttribute, ReplicatedStorage, "AssetWarmupOff", true)

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    task_wait(0.05)
    LocalPlayer = Players.LocalPlayer
end

if type(env._AR_LOBBY_REROLL_FPS_STOP) == "function" then
    pcall(env._AR_LOBBY_REROLL_FPS_STOP)
end

local alive = true
local render3DOff = false
local conns = {}
local playerConns = {}

local function track(c)
    if c then table_insert(conns, c) end
    return c
end

local function cleanup()
    if not alive then return end
    alive = false
    for i = 1, #conns do
        pcall(conns[i].Disconnect, conns[i])
    end
    table_clear(conns)
    for pl, c in pairs(playerConns) do
        pcall(c.Disconnect, c)
        playerConns[pl] = nil
    end
    if render3DOff then
        render3DOff = false
        pcall(RunService.Set3dRenderingEnabled, RunService, true)
    end
    env._AR_LOBBY_REROLL_FPS_STOP = nil
end
env._AR_LOBBY_REROLL_FPS_STOP = cleanup

-- Plain-string literals (string.find(..., lit, 1, true) -> 3.5x faster than Lua pattern matching!)
-- Includes "ItemsUI.Grid" to eliminate the 80-deep task.defer layout re-entrancy storm in Lobby v7525.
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
    "GuidebookTutorial", "ProfileBanners", "WindowDress", "ItemsUI.Grid",
}

local SAFE_DROP_LOBBYGUI_PANELS = {
    "Wiki", "ShopWindow", "Shop_Old", "MerchantWindow",
    "Profile", "PlayWindow", "Crafting", "BeastFusion",
    "CursesVsSorcerers", "StatPotReroll", "TeamEvent", "DailyRewards",
    "Crates", "Evolve", "LeaderboardInfo", "BeastTraitReroll",
    "MapSelectionR", "InfinityCastle", "MapSelection",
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
    return string_find(n, "AR_", 1, true) == 1
        or string_find(n, "JJK_", 1, true) == 1
        or string_find(n, "Poloska", 1, true) == 1
end

-- 1. FPS Cap & Rendering Level 1
if type(_setfps) == "function" and tonumber(CFG.FPS_CAP) and CFG.FPS_CAP > 0 then
    pcall(_setfps, CFG.FPS_CAP)
end
pcall(function()
    local rs = settings().Rendering
    rs.QualityLevel = Enum.QualityLevel.Level01
    rs.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01
    rs.EagerBulkExecution = false
end)

-- 2. In-Memory ClientSettings & Module Stubs (NO SettingsEvent:FireServer -> 100% rollback-lock safe!)
pcall(LocalPlayer.SetAttribute, LocalPlayer, "EmitterCulling", false)
pcall(LocalPlayer.SetAttribute, LocalPlayer, "ShowMobOverheads", false)

task_spawn(function()
    if type(_setid) == "function" then pcall(_setid, 2) end
    local zeroVfx = {
        LowGFX = true, ReduceMapShadows = true, ReduceMapLights = true, ReduceMapEffects = true,
        ShowDepthOfField = false, CameraShake = false, ReducedBloomntensity = true,
        PerformantWindows = true, DisableAnimatedGradients = true, DisableInventoryAnimations = true,
        UnitVFX = false, ShowOthersVFX = false, ShowEnemyDeathVFX = false, StatusEffectVFX = false,
        DamageIndicator = false, ShowMobOverheads = false, ShowUnitOverheads = false,
        ShowUnitAuras = false, ShowBuffIndicators = false, ShowOtherPlayers = false,
        ShowOthersUnits = false, ShowOthersCosmetics = false,
        DisableOwnSummonEffects = true, DisableOtherSummonEffects = true,
    }
    local libs = ReplicatedStorage:FindFirstChild("Libs")
    for _, mName in ipairs({ "ClientSettings", "RuntimeState" }) do
        local mod = libs and libs:FindFirstChild(mName)
        if mod then
            local ok, tbl = pcall(require, mod)
            if ok and type(tbl) == "table" then
                local dst = (mName == "RuntimeState" and type(tbl.ClientSettings) == "table") and tbl.ClientSettings or tbl
                for k, v in pairs(zeroVfx) do dst[k] = v end
            end
        end
    end

    pcall(function()
        local wind = ReplicatedStorage:FindFirstChild("Wind")
        local ws = wind and wind:FindFirstChild("WindShake")
        if ws then
            local m = require(ws)
            if type(m) == "table" and type(m.Cleanup) == "function" then m:Cleanup() end
        end
    end)
    pcall(function()
        local lv = libs and libs:FindFirstChild("LazyViewports")
        if lv then
            local m = require(lv)
            if type(m) == "table" then m.queue = function() end end
        end
    end)
    pcall(function()
        local uim = libs and libs:FindFirstChild("UIMotion")
        if uim then
            local m = require(uim)
            if type(m) == "table" then
                local noop = function() end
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
                m.Apply = function() end
            end
        end
        local blessings = reg and reg:FindFirstChild("Blessings")
        if blessings then
            local noop = function() end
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
end)

-- 3. Disable non-essential Lobby PlayerScripts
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

-- 4. Prune visual RenderStepped & Heartbeat connections (plain-literal search, zero regex allocations)
local function pruneConnections()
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
pruneConnections()
task_delay(4.0, function()
    if alive then pruneConnections() end
end)

-- 5. Lighting, Camera FX & Sounds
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
    local function stripCamChild(ch)
        if not (alive and ch and ch.Parent) then return end
        if ch:IsA("PostEffect") then
            ch.Enabled = false
        else
            pcall(_destroy, ch)
        end
    end
    local children = cam:GetChildren()
    for i = 1, #children do stripCamChild(children[i]) end
    track(cam.ChildAdded:Connect(function(ch)
        task_defer(stripCamChild, ch)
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
track(SoundService.DescendantAdded:Connect(function(s)
    if alive and s.ClassName == "Sound" then
        s.Volume = 0
        s.Playing = false
    end
end))

-- 6. Characters & Lobby 3D Purge (with PlayerRemoving leak cleanup)
local function stripSelf(char)
    if not (char and char.Parent) then return end
    local hrp = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 5)
    if hrp and hrp:IsA("BasePart") then
        hrp.Anchored = true
        hrp.AssemblyLinearVelocity = Vector3_zero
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

local function wipeOtherChar(ch)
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
    if pl.Character then task_defer(wipeOtherChar, pl.Character) end
    if playerConns[pl] then
        pcall(playerConns[pl].Disconnect, playerConns[pl])
    end
    playerConns[pl] = pl.CharacterAdded:Connect(function(ch)
        task_delay(0.15, function()
            if alive then wipeOtherChar(ch) end
        end)
    end)
end

if LocalPlayer.Character then task_defer(stripSelf, LocalPlayer.Character) end
track(LocalPlayer.CharacterAdded:Connect(function(ch)
    task_delay(0.15, function()
        if alive then stripSelf(ch) end
    end)
end))

local curPlayers = Players:GetPlayers()
for i = 1, #curPlayers do hookOtherPlayer(curPlayers[i]) end
track(Players.PlayerAdded:Connect(hookOtherPlayer))
track(Players.PlayerRemoving:Connect(function(pl)
    local c = playerConns[pl]
    if c then
        pcall(c.Disconnect, c)
        playerConns[pl] = nil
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
    for _, liveName in ipairs({ "UnitFollows", "Effects" }) do
        local function hookClear(folder)
            pcall(_clearChildren, folder)
            track(folder.ChildAdded:Connect(function(ch)
                task_defer(function()
                    if alive and ch and ch.Parent then
                        pcall(_clearChildren, ch)
                        pcall(_destroy, ch)
                    end
                end)
            end))
        end
        local f = Workspace:FindFirstChild(liveName)
        if f then
            hookClear(f)
        else
            task_spawn(function()
                local w = Workspace:WaitForChild(liveName, 15)
                if alive and w then hookClear(w) end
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

-- 7. Purge 120k+ PlayerGui / StarterGui Bloat (disables GUIs BEFORE pruning panels to prevent ItemsUI.Grid re-entrancy!)
if game.PlaceId == CFG.LOBBY_PLACE_ID then
    task_spawn(function()
        task_wait(2.5)
        if not alive then return end
        pruneConnections()

        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        if pg then
            if CFG.HIDE_ALL_GAME_GUIS then
                local guis = pg:GetChildren()
                for i = 1, #guis do
                    local g = guis[i]
                    if g:IsA("LayerCollector") and not isProtectedGui(g) then
                        g.Enabled = false
                    end
                end
            end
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
            local children = stgLg:GetChildren()
            for i = 1, #children do
                local ch = children[i]
                if ch.Name ~= "Summon" then pcall(_destroy, ch) end
            end
        end

        pruneConnections()
        pcall(collectgarbage, "collect")
    end)
end

-- 8. 3D Render Toggle [F9] & Unload [END]
if CFG.DISABLE_3D_RENDER then
    render3DOff = true
    pcall(RunService.Set3dRenderingEnabled, RunService, false)
end

track(UserInputService.InputBegan:Connect(function(inp, gp)
    if gp then return end
    if inp.KeyCode == CFG.TOGGLE_3D_KEY then
        render3DOff = not render3DOff
        pcall(RunService.Set3dRenderingEnabled, RunService, not render3DOff)
    elseif inp.KeyCode == Enum.KeyCode.End then
        cleanup()
    end
end))
