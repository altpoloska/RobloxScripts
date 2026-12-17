--!nocheck
--!optimize 2
--==============================================================================
-- Anime Reborn — Standalone Ultra FPS Boost: CPU + UI + 3D (v3.0 Unified)
-- Category : FPS & Memory Optimization (ZERO AutoSkip, Tourney-Compatible)
-- Target   : PlaceId 87213590469285 (Match) / 17046374415 (Lobby)
-- Cleanup  : getgenv()._AR_ULTRA_FPS_STOP()
-- Hotkeys  : [F8] Toggle 3D Rendering ON/OFF
--==============================================================================

local type, tonumber, tostring, pairs, ipairs, pcall =
    type, tonumber, tostring, pairs, ipairs, pcall
local string_format, string_find = string.format, string.find
local table_insert, table_clear = table.insert, table.clear
local task_spawn, task_defer, task_delay = task.spawn, task.defer, task.delay
local Color3_fromRGB = Color3.fromRGB

local env = (type(getgenv) == "function" and getgenv()) or _G
local OVR = type(env.AR_ULTRA_FPS_CFG) == "table" and env.AR_ULTRA_FPS_CFG or {}
local function opt(k, def)
    if OVR[k] ~= nil then return OVR[k] end
    return def
end

local ALT_NAMES = {
    ["ssova1234"] = true, -- Auto-enables ALT_MODE (3D OFF + extra GUI off + 60 FPS cap)
}
if type(OVR.ALT_NAMES) == "table" then
    for k, v in pairs(OVR.ALT_NAMES) do ALT_NAMES[k] = v end
end

local HIDE_MAP_DECOR   = opt("HIDE_MAP_DECOR", true)
local MUTE_SOUNDS      = opt("MUTE_SOUNDS", true)
local DISABLE_AUTOPLAY = opt("DISABLE_AUTOPLAY", true)
local KEEP_ENEMY_BOX   = opt("KEEP_ENEMY_BOX", true)
local TARGET_FPS_MAIN  = opt("TARGET_FPS_MAIN", 120)
local TARGET_FPS_ALT   = opt("TARGET_FPS_ALT", 60)
local LOBBY_PLACE_ID   = 17046374415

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

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players           = svc("Players")
local Workspace         = svc("Workspace")
local Lighting          = svc("Lighting")
local RunService        = svc("RunService")
local SoundService      = svc("SoundService")
local ReplicatedStorage = svc("ReplicatedStorage")
local UIS               = svc("UserInputService")
local lp                = Players.LocalPlayer

local ALT_MODE = (_G.AR_ULTRA_ALT == true) or (OVR.ALT_MODE == true) or (lp ~= nil and ALT_NAMES[lp.Name] == true)

if type(env._AR_ULTRA_FPS_STOP) == "function" then
    pcall(env._AR_ULTRA_FPS_STOP)
end
if _G._Render3DKeyConn then
    pcall(function() _G._Render3DKeyConn:Disconnect() end)
    _G._Render3DKeyConn = nil
end

local alive = true
local owned3DOff = false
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
    if _G._Render3DKeyConn then
        pcall(function() _G._Render3DKeyConn:Disconnect() end)
        _G._Render3DKeyConn = nil
    end
    if owned3DOff or _G.Render3DOff then
        owned3DOff = false
        _G.Render3DOff = false
        pcall(RunService.Set3dRenderingEnabled, RunService, true)
    end
    env._AR_ULTRA_FPS_STOP = nil
end
env._AR_ULTRA_FPS_STOP = cleanup

-- O(1) ClassName lookup tables
local DESTROY_VISUAL_CLASSES = {
    SurfaceAppearance = true, Highlight = true,
    ParticleEmitter = true, Beam = true, Trail = true,
    Fire = true, Smoke = true, Sparkles = true,
    PointLight = true, SpotLight = true, SurfaceLight = true,
    Decal = true, Texture = true,
}

local DISABLE_PLACED_FX_CLASSES = {
    ParticleEmitter = true, Beam = true, Trail = true,
    Fire = true, Smoke = true, Sparkles = true,
    PointLight = true, SpotLight = true, SurfaceLight = true,
}

local DESTROY_CHAR_CLASSES = {
    Accessory = true, Hat = true, ShirtGraphic = true,
    ParticleEmitter = true, Trail = true, Beam = true,
    Highlight = true, SurfaceAppearance = true,
}

local MAT_FLAT = Enum.Material.SmoothPlastic
local FIDELITY_PERF = Enum.RenderFidelity.Performance

local function isProtectedGui(g)
    if not g then return false end
    if g:GetAttribute("_AR_PROTECTED_GUI") == true then return true end
    local n = g.Name
    return string_find(n, "AR_", 1, true) == 1
        or string_find(n, "JJK_", 1, true) == 1
        or string_find(n, "Poloska", 1, true) == 1
end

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

-- 0. FPS Cap & Engine Graphics -> Level 1
if type(_setfps) == "function" then
    pcall(_setfps, ALT_MODE and TARGET_FPS_ALT or TARGET_FPS_MAIN)
end
pcall(function()
    local rs = settings().Rendering
    rs.QualityLevel = Enum.QualityLevel.Level01
    rs.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01
    rs.EagerBulkExecution = false
end)
pcall(function()
    Lighting.GlobalShadows = false
    Lighting.ShadowSoftness = 0
    Lighting.EnvironmentDiffuseScale = 0
    Lighting.EnvironmentSpecularScale = 0
    Lighting.FogStart = 9e9
    Lighting.FogEnd = 9e9
    Lighting.ClockTime = 12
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
    local ter = Workspace:FindFirstChildOfClass("Terrain")
    if ter then
        pcall(function() ter.Decoration = false end)
        ter.WaterWaveSize = 0
        ter.WaterWaveSpeed = 0
        ter.WaterReflectance = 0
        ter.WaterTransparency = 1
    end
end)

-- 1. Built-in Anime Reborn Zero-VFX settings (Identity-2 + Rollback-lock safe)
local hasBaseBoost = (type(env._AR_FPS_BOOST_STOP) == "function")
if not hasBaseBoost then
    task_spawn(function()
        if type(_setid) == "function" then pcall(_setid, 2) end
        local payload = {
            LowGFX = true, ReduceMapShadows = true, ReduceMapLights = true, ReduceMapEffects = true,
            ShowDepthOfField = false, CameraShake = false, ReducedBloomntensity = true,
            PerformantWindows = true, DisableAnimatedGradients = true, DisableInventoryAnimations = true,
            UnitVFX = false, ShowOthersVFX = false, ShowEnemyDeathVFX = false, StatusEffectVFX = false,
            DamageIndicator = false, ShowMobOverheads = false, ShowUnitOverheads = false,
            ShowUnitAuras = false, ShowUnitCircles = true, ShowBuffIndicators = false,
            ShowOtherPlayers = false, ShowOthersUnits = false, ShowOthersCosmetics = false,
            DisableOwnSummonEffects = true, DisableOtherSummonEffects = true,
        }
        if lp then pcall(lp.SetAttribute, lp, "ShowMobOverheads", false) end
        if not isRollbackLockArmed() then
            local ev = ReplicatedStorage:FindFirstChild("Events")
            local settingsEv = ev and ev:FindFirstChild("SettingsEvent")
            if settingsEv and settingsEv.ClassName == "RemoteEvent" then
                pcall(settingsEv.FireServer, settingsEv, payload)
            end
        end
        local libs = ReplicatedStorage:FindFirstChild("Libs")
        for _, mname in ipairs({ "ClientSettings", "RuntimeState" }) do
            local m = libs and libs:FindFirstChild(mname)
            if m then
                local ok, t = pcall(require, m)
                if ok and type(t) == "table" then
                    local dst = (mname == "RuntimeState" and type(t.ClientSettings) == "table") and t.ClientSettings or t
                    for k, v in pairs(payload) do dst[k] = v end
                end
            end
        end
    end)

    for _, topName in ipairs({ "Effects", "Debris", "IC_WeatherFX", "SecretTrailNPCs" }) do
        local f = Workspace:FindFirstChild(topName)
        if f then
            local children = f:GetChildren()
            for i = 1, #children do pcall(_destroy, children[i]) end
            track(f.ChildAdded:Connect(function(ch)
                task_defer(function()
                    if alive and ch and ch.Parent then pcall(_destroy, ch) end
                end)
            end))
        end
    end
end

-- 2. Unified Single-Pass NPC Processor (eliminates previous duplicate ChildAdded + double GetDescendants!)
--    NEVER destroys NPCOverhead or UIGradient (HealthDisplay:RefreshColors indexes .UIGradient!)
local COL_ALLY  = Color3_fromRGB(70, 180, 255)
local COL_ENEMY = Color3_fromRGB(235, 65, 65)

local function processNpcModel(model, isAlly)
    if not (model and model.Parent) then return end
    local hrp = model:FindFirstChild("HumanoidRootPart")
    local desc = model:GetDescendants()
    for i = 1, #desc do
        local d = desc[i]
        local cls = d.ClassName
        if not hasBaseBoost and cls == "Animator" then
            local ok, tracks = pcall(d.GetPlayingAnimationTracks, d)
            if ok and type(tracks) == "table" then
                for j = 1, #tracks do pcall(tracks[j].Stop, tracks[j], 0) end
            end
            pcall(_destroy, d)
        elseif cls == "BillboardGui" then
            if not hasBaseBoost and d.Name == "NPCOverhead" and hrp and d.Parent ~= hrp then
                d.Adornee = hrp
                d.Parent = hrp
            end
            d.Enabled = false
        elseif cls == "UIGradient" then
            d.Enabled = false
        elseif cls == "Sound" and MUTE_SOUNDS then
            d.Volume = 0
            d.Playing = false
        elseif ALT_MODE and d:IsA("BasePart") then
            d.Transparency = 1
            d.CastShadow = false
        end
    end

    if not hasBaseBoost then
        local children = model:GetChildren()
        for i = 1, #children do
            local ch = children[i]
            if ch.Name == "HumanoidRootPart" and ch:IsA("BasePart") then
                ch.Transparency = (KEEP_ENEMY_BOX and not ALT_MODE) and 0.25 or 1
                ch.Material = MAT_FLAT
                ch.Color = isAlly and COL_ALLY or COL_ENEMY
                ch.CastShadow = false
                ch.CanCollide = false
                ch.CanTouch = false
                ch.CanQuery = false
            elseif ch.Name ~= "AnimationController" then
                pcall(_destroy, ch)
            end
        end
    end
end

for _, pair in ipairs({ { "NPC_Client_Models", false }, { "AllyNPC_Client_Models", true } }) do
    local fname, isAlly = pair[1], pair[2]
    local function attachNpcFolder(folder)
        local list = folder:GetChildren()
        for i = 1, #list do task_defer(processNpcModel, list[i], isAlly) end
        track(folder.ChildAdded:Connect(function(ch)
            task_delay(0.08, function()
                if alive then processNpcModel(ch, isAlly) end
            end)
        end))
    end
    local existing = Workspace:FindFirstChild(fname)
    if existing then
        attachNpcFolder(existing)
    elseif not hasBaseBoost and game.PlaceId ~= LOBBY_PLACE_ID then
        task_spawn(function()
            local w = Workspace:WaitForChild(fname, 15)
            if alive and w then attachNpcFolder(w) end
        end)
    end
end

-- 3. Disable workspace.DamageNumbers (never destroys pooled nodes)
local function muteDamageObj(obj)
    local cls = obj.ClassName
    if cls == "BillboardGui" or cls == "UIStroke" or cls == "UIGradient" then
        obj.Enabled = false
    elseif cls == "TextLabel" then
        obj.Visible = false
    end
end

local function killDamageNode(inst)
    if not (inst and inst.Parent) then return end
    muteDamageObj(inst)
    local desc = inst:GetDescendants()
    for i = 1, #desc do muteDamageObj(desc[i]) end
end

local function hookDamageNumbers(f)
    local list = f:GetChildren()
    for i = 1, #list do killDamageNode(list[i]) end
    track(f.ChildAdded:Connect(function(ch)
        if alive then task_defer(killDamageNode, ch) end
    end))
end
local dn = Workspace:FindFirstChild("DamageNumbers")
if dn then hookDamageNumbers(dn) end

-- 4. Strip PBR SurfaceAppearance, Decals, Textures, Shadows from UnitVisuals (keeps Animator/Motor6D!)
local function stripVisual(d)
    if not (d and d.Parent) then return end
    local cls = d.ClassName
    if DESTROY_VISUAL_CLASSES[cls] then
        pcall(_destroy, d)
    elseif cls == "MeshPart" then
        d.CastShadow = false
        d.Material = MAT_FLAT
        d.Reflectance = 0
        d.TextureID = ""
        if ALT_MODE then d.Transparency = 1 end
        pcall(function() d.RenderFidelity = FIDELITY_PERF end)
    elseif cls == "SpecialMesh" then
        d.TextureId = ""
    elseif cls == "Part" or cls == "WedgePart" or cls == "CornerWedgePart" or cls == "UnionOperation" then
        d.CastShadow = false
        d.Material = MAT_FLAT
        d.Reflectance = 0
        if ALT_MODE then d.Transparency = 1 end
    elseif (cls == "BillboardGui" or cls == "SurfaceGui") and ALT_MODE then
        d.Enabled = false
    end
end

local uv = Workspace:FindFirstChild("UnitVisuals")
if uv then
    local desc = uv:GetDescendants()
    for i = 1, #desc do stripVisual(desc[i]) end
    track(uv.ChildAdded:Connect(function(ch)
        task_delay(0.1, function()
            if alive and ch and ch.Parent then
                local sub = ch:GetDescendants()
                for i = 1, #sub do stripVisual(sub[i]) end
            end
        end)
    end))
end

-- 5. Silence UnitsPlaced (ParticleEmitters + Sounds; NEVER delete models/values!)
local function stripPlaced(d)
    if not (d and d.Parent) then return end
    local cls = d.ClassName
    if DISABLE_PLACED_FX_CLASSES[cls] then
        d.Enabled = false
    elseif cls == "Sound" and MUTE_SOUNDS then
        d.Volume = 0
        d.Playing = false
    elseif cls == "Decal" or cls == "Texture" then
        pcall(_destroy, d)
    elseif d:IsA("BasePart") then
        d.CastShadow = false
    end
end

local up = Workspace:FindFirstChild("UnitsPlaced")
if up then
    local desc = up:GetDescendants()
    for i = 1, #desc do stripPlaced(desc[i]) end
    track(up.ChildAdded:Connect(function(ch)
        task_delay(0.1, function()
            if alive and ch and ch.Parent then
                local sub = ch:GetDescendants()
                for i = 1, #sub do stripPlaced(sub[i]) end
            end
        end)
    end))
end

-- 6. Hide Map decor 0MISC0 (keeps Pathway, AirPlacements, GroundPlacements visible & safe)
if HIDE_MAP_DECOR then
    local gp = Workspace:FindFirstChild("GroundPlacements")
    if gp and not ALT_MODE then
        local colGround = Color3_fromRGB(48, 72, 52)
        local desc = gp:GetDescendants()
        for i = 1, #desc do
            local p = desc[i]
            if p:IsA("BasePart") then
                p.Transparency = 0
                p.Material = MAT_FLAT
                p.Color = colGround
                p.CastShadow = false
            end
        end
    end
    local ap = Workspace:FindFirstChild("AirPlacements")
    if ap and not ALT_MODE then
        local desc = ap:GetDescendants()
        for i = 1, #desc do
            local p = desc[i]
            if p:IsA("BasePart") then
                p.Material = MAT_FLAT
                p.CastShadow = false
            end
        end
    end
    local map = Workspace:FindFirstChild("Map")
    local misc = map and map:FindFirstChild("0MISC0")
    if misc then
        local desc = misc:GetDescendants()
        for i = 1, #desc do
            local d = desc[i]
            local cls = d.ClassName
            if DESTROY_VISUAL_CLASSES[cls] then
                pcall(_destroy, d)
            elseif d:IsA("BasePart") then
                d.Transparency = 1
                d.CastShadow = false
                if cls == "MeshPart" then d.TextureID = "" end
            end
        end
    end
end

-- 7. Strip other players' characters & own heavy accessories (leak-free PlayerAdded/PlayerRemoving)
local function stripChar(char, isSelf)
    if not (char and char.Parent) then return end
    local desc = char:GetDescendants()
    for i = 1, #desc do
        local d = desc[i]
        if DESTROY_CHAR_CLASSES[d.ClassName] then
            pcall(_destroy, d)
        elseif d:IsA("BasePart") then
            d.CastShadow = false
            d.Material = MAT_FLAT
            if not isSelf or ALT_MODE then
                d.Transparency = 1
                d.CanCollide = false
            end
        end
    end
end

local function hookPlayer(pl)
    local isSelf = (pl == lp)
    if pl.Character then
        task_defer(stripChar, pl.Character, isSelf)
    end
    if playerConns[pl] then
        pcall(playerConns[pl].Disconnect, playerConns[pl])
    end
    playerConns[pl] = pl.CharacterAdded:Connect(function(ch)
        task_delay(0.2, function()
            if alive then stripChar(ch, isSelf) end
        end)
    end)
end

local curPlayers = Players:GetPlayers()
for i = 1, #curPlayers do hookPlayer(curPlayers[i]) end
track(Players.PlayerAdded:Connect(hookPlayer))
track(Players.PlayerRemoving:Connect(function(pl)
    local c = playerConns[pl]
    if c then
        pcall(c.Disconnect, c)
        playerConns[pl] = nil
    end
end))

-- 8. Mute sounds per-instance (never modifies global saved MasterVolume)
if MUTE_SOUNDS then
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
    local wsChildren = Workspace:GetChildren()
    for i = 1, #wsChildren do
        local s = wsChildren[i]
        if s.ClassName == "Sound" then
            s.Volume = 0
            s.Playing = false
        end
    end
    track(Workspace.ChildAdded:Connect(function(ch)
        if not alive then return end
        if ch.Name == "DamageNumbers" then
            hookDamageNumbers(ch)
        elseif ch.ClassName == "Sound" then
            ch.Volume = 0
            ch.Playing = false
        end
    end))
else
    track(Workspace.ChildAdded:Connect(function(ch)
        if alive and ch.Name == "DamageNumbers" then hookDamageNumbers(ch) end
    end))
end

-- 9. Disable hidden ScreenGuis (saves ~19.5k+ GUI instances; protects all custom AR_/JJK_ HUDs)
local pg = lp and lp:FindFirstChild("PlayerGui")
if pg then
    local function syncGuiEnabled(g, forceOff)
        if not (g and g:IsA("ScreenGui")) or isProtectedGui(g) then return end
        local function refresh()
            if not alive or not g.Parent then return end
            if forceOff then
                g.Enabled = false
                return
            end
            local anyVis = false
            local children = g:GetChildren()
            for i = 1, #children do
                local c = children[i]
                if c:IsA("GuiObject") and c.Visible then
                    anyVis = true
                    break
                end
            end
            g.Enabled = anyVis
        end
        if not forceOff then
            local function watchChild(c)
                if c:IsA("GuiObject") then
                    track(c:GetPropertyChangedSignal("Visible"):Connect(refresh))
                end
            end
            local children = g:GetChildren()
            for i = 1, #children do watchChild(children[i]) end
            track(g.ChildAdded:Connect(function(c) watchChild(c); refresh() end))
            track(g.ChildRemoved:Connect(refresh))
        end
        refresh()
    end

    local autoList = { "LobbyGUI", "PlayMenu", "SukunaOfferings" }
    if DISABLE_AUTOPLAY then table_insert(autoList, "AutoPlay") end
    for i = 1, #autoList do
        local gn = autoList[i]
        syncGuiEnabled(pg:FindFirstChild(gn), ALT_MODE and gn ~= "LobbyGUI")
    end
    if ALT_MODE then
        for _, extra in ipairs({ "BindingVows", "SideDock", "Misc", "Chat", "HudCorners", "HudCornersBottom", "ItemInventoryShort" }) do
            syncGuiEnabled(pg:FindFirstChild(extra), true)
        end
    end
end

-- 10. 3D Render toggle [F8] (tracked & cleanly restored on _AR_ULTRA_FPS_STOP)
if ALT_MODE then
    owned3DOff = true
    _G.Render3DOff = true
    pcall(RunService.Set3dRenderingEnabled, RunService, false)
end

local keyConn = UIS.InputBegan:Connect(function(input, gp)
    if gp or input.KeyCode ~= Enum.KeyCode.F8 then return end
    _G.Render3DOff = not _G.Render3DOff
    owned3DOff = _G.Render3DOff
    pcall(RunService.Set3dRenderingEnabled, RunService, not _G.Render3DOff)
    print("[AR-UltraFPS 3D]", _G.Render3DOff and "OFF" or "ON")
end)
_G._Render3DKeyConn = keyConn
track(keyConn)

pcall(collectgarbage, "collect")

print(string_format("[AR-UltraFPS v3.0] Active! mode=%s | standalone=%s | F8=3D toggle",
    ALT_MODE and "ALT(3D-OFF)" or "MAIN(3D-ON)", tostring(not hasBaseBoost)))
