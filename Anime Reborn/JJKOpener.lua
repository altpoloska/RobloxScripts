--!nocheck
--!optimize 2
--==============================================================================
-- Anime Reborn — JJK Turbo Opener: Cursed Coins x50 + Capsules x50 (v3.0)
-- Category : Reroll & Banner Automation (Zero-Lag Popup Suppressor + Tracker)
-- Target   : PlaceId 17046374415 (Lobby)
-- Cleanup  : getgenv()._JJK_OPENER_CLEANUP()
-- Hotkeys  : [INS] Toggle HUD  |  [END] Safe Unload & Restore Settings
--==============================================================================

local type, typeof, tonumber, tostring, pairs, ipairs, pcall =
    type, typeof, tonumber, tostring, pairs, ipairs, pcall
local math_min, math_max, math_floor = math.min, math.max, math.floor
local string_format, string_find, string_sub, string_gsub =
    string.format, string.find, string.sub, string.gsub
local table_insert, table_remove, table_clear, table_concat, table_sort =
    table.insert, table.remove, table.clear, table.concat, table.sort
local task_wait, task_spawn, task_defer, task_delay, os_clock, os_date =
    task.wait, task.spawn, task.defer, task.delay, os.clock, os.date
local Instance_new, Color3_fromRGB, Color3_new, UDim2_new, UDim2_fromOffset, UDim_new =
    Instance.new, Color3.fromRGB, Color3.new, UDim2.new, UDim2.fromOffset, UDim.new
local utf8_len = utf8.len

local env = (type(getgenv) == "function" and getgenv()) or _G
if type(env._JJK_OPENER_CLEANUP) == "function" then
    pcall(env._JJK_OPENER_CLEANUP)
end

local _cloneref = (type(cloneref) == "function" and cloneref)
    or (type(env.cloneref) == "function" and env.cloneref)
    or function(x) return x end
local _setid   = setthreadidentity or setidentity or env.setthreadidentity or env.setidentity
local _gethui  = gethui or env.gethui
local _request = request or http_request or env.request or env.http_request
    or (type(syn) == "table" and syn.request)
local _destroy = game.Destroy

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
local UserInputService  = svc("UserInputService")
local HttpService       = svc("HttpService")
local VirtualUser       = svc("VirtualUser")
local CoreGui           = svc("CoreGui")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    task_wait(0.05)
    LocalPlayer = Players.LocalPlayer
end

--==============================================================================
-- 1. DATA, STATE & IDENTITY-2 PROFILE ACCESS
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

local THEME = {
    BG_WIN       = Color3_fromRGB(13, 16, 24),
    BG_HEADER    = Color3_fromRGB(20, 25, 38),
    BG_CARD      = Color3_fromRGB(19, 24, 37),
    BG_DROP      = Color3_fromRGB(16, 20, 31),
    BTN_INACTIVE = Color3_fromRGB(28, 34, 50),
    BTN_ACTIVE   = Color3_fromRGB(14, 116, 144),
    BTN_GREEN    = Color3_fromRGB(22, 163, 74),
    BTN_DANGER   = Color3_fromRGB(185, 28, 28),
    BTN_VIOLET   = Color3_fromRGB(88, 62, 168),
    STROKE_CYAN  = Color3_fromRGB(56, 189, 248),
    STROKE_SUB   = Color3_fromRGB(45, 55, 78),
    TXT_PRIMARY  = Color3_fromRGB(241, 245, 249),
    TXT_SECOND   = Color3_fromRGB(148, 163, 184),
    TXT_GOLD     = Color3_fromRGB(253, 224, 71),
    TXT_GREEN    = Color3_fromRGB(74, 222, 128),
    TXT_AMBER    = Color3_fromRGB(251, 191, 36),
    TXT_ROSE     = Color3_fromRGB(248, 113, 113),
    WHITE        = Color3_new(1, 1, 1),
}

local state = {
    alive             = true,
    running           = false,
    busy              = false,
    mode              = "All", -- "All" (Coins -> Caps), "Coins", "Capsules"
    sellNormalMythics = true,  -- Sell newly pulled non-shiny JJK Mythics (keeps Yuta/Geto & ALL Shiny Mythics!)
    sellShinyREL      = true,  -- Sell newly pulled Shiny Rare/Epic/Legendary (prevents storage clog)
    silentMode        = true,  -- Suppress laggy 50-card SummonResults popups while opening
    coinPulls         = 0,
    capPulls          = 0,
    yutaShiny         = 0,
    yuta              = 0,
    getoShiny         = 0,
    geto              = 0,
    shinyMythicTotal  = 0,
    shinyMythics      = {},
    normalMythicsKept = 0,
    statusText        = "Готов к открытию",
    statusColor       = THEME.TXT_SECOND,
    startedAt         = 0,
    replySeq          = 0,
    dropLog           = {},
    waitThread        = nil,
}

local conns = {}
local function trackConn(c)
    if c then table_insert(conns, c) end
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

local function wakeSummonWaiter()
    local th = state.waitThread
    if th then
        state.waitThread = nil
        if coroutine.status(th) == "suspended" then
            task_spawn(th)
        end
    end
end

local function waitSummonTick(maxSec)
    local cur = coroutine.running()
    state.waitThread = cur
    task_delay(maxSec or 0.06, function()
        if state.waitThread == cur then
            state.waitThread = nil
            if coroutine.status(cur) == "suspended" then
                task_spawn(cur)
            end
        end
    end)
    coroutine.yield()
end

-- Zero-poll coroutine identity-2 execution helper
local function runIdentity2(fn)
    local caller = coroutine.running()
    local finished = false
    local okRes, valRes = false, nil
    task_spawn(function()
        if type(_setid) == "function" then pcall(_setid, 2) end
        local ok, res = pcall(fn)
        if not finished then
            finished = true
            okRes, valRes = ok, res
            if coroutine.status(caller) == "suspended" then
                task_spawn(caller)
            end
        end
    end)
    if not finished then
        task_delay(10, function()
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

local function safeRequireId2(mod)
    if not mod then return nil end
    local ok, res = runIdentity2(function()
        return require(mod)
    end)
    return ok and res or nil
end

local function fmtNum(n)
    n = math_floor(tonumber(n) or 0)
    if n >= 1000000 then
        return string_format("%.2fM", n / 1000000)
    elseif n >= 10000 then
        return string_format("%.1fK", n / 1000)
    end
    local s = tostring(n)
    local k
    while true do
        s, k = string_gsub(s, "^(-?%d+)(%d%d%d)", "%1,%2")
        if k == 0 then break end
    end
    return s
end

local function fmtTimer(sec)
    sec = math_max(0, math_floor(sec))
    local m = math_floor(sec / 60)
    local s = sec % 60
    return string_format("%d:%02d", m, s)
end

-- Fast-Boot safe cached ProfileClass getter (never invokes DataAccessAPIClient before Preloader!)
local cachedProfile = nil
local function getLocalProfile()
    if cachedProfile and type(cachedProfile.Profile) == "table" and type(cachedProfile.Profile.Data) == "table" then
        return cachedProfile
    end
    if LocalPlayer:GetAttribute("Startup_ClientProfileReadySeconds") == nil
        and ReplicatedStorage:FindFirstChild("__PROFILE_SNAPSHOT_V2") == nil then
        return nil
    end
    local libs = ReplicatedStorage:FindFirstChild("Libs")
    local apiMod = libs and libs:FindFirstChild("DataAccessAPIClient")
    if not apiMod then return nil end
    local ok, prof = runIdentity2(function()
        local dc = require(apiMod)
        local api = dc and dc:GetAPI()
        return api and api:GetLocalProfileClass() or nil
    end)
    if ok and prof and type(prof.Profile) == "table" then
        cachedProfile = prof
        return prof
    end
    return nil
end

local function getRawData(prof)
    prof = prof or getLocalProfile()
    local p = prof and prof.Profile
    return (type(p) == "table" and type(p.Data) == "table") and p.Data or nil
end

local function getJjkBalance(prof)
    local data = getRawData(prof)
    if not data then return 0, 0, nil, 0, 100, 0 end

    local cur = data.Currencies
    local coins = (type(cur) == "table" and tonumber(cur["Cursed Coin"])) or 0

    local capsules, capUUID, capStackCount = 0, nil, 0
    local unitCount, maxStorage = 0, 100
    local inv = data.Inventory
    if type(inv) == "table" then
        local items = inv.Items
        if type(items) == "table" then
            for uuid, it in pairs(items) do
                if type(it) == "table" and it.Name == "JJK Capsule" then
                    local cnt = tonumber(it.Count) or 0
                    if cnt > 0 then
                        capsules = capsules + cnt
                        if not capUUID or cnt > capStackCount then
                            capUUID = uuid
                            capStackCount = cnt
                        end
                    end
                end
            end
        end
        local units = inv.Units
        if type(units) == "table" then
            for _ in pairs(units) do
                unitCount = unitCount + 1
            end
        end
        maxStorage = tonumber(inv.MaxUnitStorage) or 100
    end
    return coins, capsules, capUUID, unitCount, maxStorage, capStackCount
end

local function getJjkPity(prof)
    local data = getRawData(prof)
    local sd = data and data.SummoningData
    if type(sd) == "table" then
        return tonumber(sd.JJKYutaPity) or 0, tonumber(sd.JJKGetoPity) or 0
    end
    return 0, 0
end

local function getActiveBoosts(prof)
    local data = getRawData(prof)
    local effs = data and data.Effects
    if type(effs) ~= "table" then return 0, 0 end
    local okNow, now = pcall(Workspace.GetServerTimeNow, Workspace)
    if not (okNow and type(now) == "number") then return 0, 0 end

    local megaLeft, shinyLeft = 0, 0
    for k, v in pairs(effs) do
        if type(k) == "string" and type(v) == "table" then
            local rem
            if v.Paused == true then
                rem = tonumber(v.Remaining or v.TimeLeft or v.Duration) or 0
            else
                rem = (tonumber(v.StartTime) or 0) + (tonumber(v.Duration) or 0) - now
            end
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

--==============================================================================
-- 2. DISCORD WEBHOOK WITH HTTP 429 RATE-LIMIT RETRY
--==============================================================================
local function sendWebhook(embed, content)
    local url = env.webhook or env.Webhook
    if type(url) ~= "string" or string_find(url, "https://", 1, true) ~= 1 then return end
    if type(_request) ~= "function" then return end

    task_spawn(function()
        local okE, body = pcall(HttpService.JSONEncode, HttpService, {
            username = "JJK Turbo Opener",
            content  = content,
            embeds   = { embed },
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

--==============================================================================
-- 3. ZERO-LAG POPUP / CUTSCENE SUPPRESSOR & REALTIME SIGNAL WAKEUP
--==============================================================================
local hookedSummonMod = nil
local function setPopupSuppression(enable)
    local libs = ReplicatedStorage:FindFirstChild("Libs")
    local wmApi = safeRequireId2(libs and libs:FindFirstChild("WindowManagerAPI"))
    if not (wmApi and type(wmApi.Get) == "function") then return end
    local okWm, wm = runIdentity2(function() return wmApi.Get() end)
    local sumEntry = okWm and wm and wm.windows and wm.windows.Summon
    local sumMod = sumEntry and sumEntry.Module
    if type(sumMod) ~= "table" then return end

    if enable then
        if not env._JJK_OPENER_ORIG_US and type(sumMod.UnitSummoned) == "function" then
            env._JJK_OPENER_ORIG_US = sumMod.UnitSummoned
        end
        if env._JJK_OPENER_ORIG_US then
            hookedSummonMod = sumMod
            sumMod.UnitSummoned = function(self, summonType, results, extra)
                state.replySeq = state.replySeq + 1
                wakeSummonWaiter()
                if state.running and state.silentMode then
                    pcall(LocalPlayer.SetAttribute, LocalPlayer, "Summoning", false)
                    return
                end
                return env._JJK_OPENER_ORIG_US(self, summonType, results, extra)
            end
        end
    else
        if hookedSummonMod and env._JJK_OPENER_ORIG_US then
            hookedSummonMod.UnitSummoned = env._JJK_OPENER_ORIG_US
        end
        hookedSummonMod = nil
    end
end

do
    local events = ReplicatedStorage:FindFirstChild("Events")
    local uiComm = events and events:FindFirstChild("UiCommunication")
    if uiComm and uiComm.ClassName == "RemoteEvent" then
        trackConn(uiComm.OnClientEvent:Connect(function(method)
            if method == "Summon/UnitSummoned" then
                state.replySeq = state.replySeq + 1
                wakeSummonWaiter()
            end
        end))
    end
    local dataFieldEv = events and events:FindFirstChild("DataAPIReplicatorField")
    if dataFieldEv and dataFieldEv.ClassName == "RemoteEvent" then
        trackConn(dataFieldEv.OnClientEvent:Connect(function(field)
            if field == "Currencies" or field == "Inventory" then
                wakeSummonWaiter()
            end
        end))
    end
end

-- Anti-AFK protection
trackConn(LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.zero)
    end)
end))

--==============================================================================
-- 3B. AUTO SKIP TUTORIAL (Starter Cutscene + Guidebook Overlay + UpdateLogs)
--==============================================================================
local function skipAllTutorials(forceManual)
    local isLobbyVal = ReplicatedStorage:FindFirstChild("IsLobby")
    if isLobbyVal and isLobbyVal.Value == false then return false end

    local events = ReplicatedStorage:FindFirstChild("Events")
    local uiComm = events and events:FindFirstChild("UiCommunication")
    local data = getRawData()
    local didSkip = false

    local claimedStarter = true
    if data and type(data.NPCData) == "table" then
        claimedStarter = (data.NPCData.ClaimedTutorial == true)
    end
    if (not claimedStarter) or forceManual then
        if not claimedStarter and uiComm and uiComm.ClassName == "RemoteEvent" then
            pcall(uiComm.FireServer, uiComm, "Tutorial/Claim", "Rukia")
            didSkip = true
            task_wait(0.6)
        end
        local cutFolder = ReplicatedStorage:FindFirstChild("Cutscene")
        local tutMod = cutFolder and cutFolder:FindFirstChild("Tutorial")
        if tutMod then
            pcall(tutMod.SetAttribute, tutMod, "StarterUnitSelected", "Rukia")
            local mod = safeRequireId2(tutMod)
            if mod and type(mod.Dispose) == "function" then
                runIdentity2(function() mod:Dispose() end)
            end
        end
    end

    local guideTutOn = (data and type(data.Guidebook) == "table" and data.Guidebook.Tutorial == "on")
    local pgui = LocalPlayer:FindFirstChild("PlayerGui")
    local gbGui = pgui and pgui:FindFirstChild("GuidebookTutorial")
    if didSkip or guideTutOn or (gbGui and gbGui.Enabled) or forceManual then
        if uiComm and uiComm.ClassName == "RemoteEvent" then
            pcall(uiComm.FireServer, uiComm, "Guidebook/TutorialSkip")
        end
        if gbGui and gbGui:IsA("LayerCollector") then
            gbGui.Enabled = false
        end
        didSkip = true
    end

    if didSkip or forceManual then
        local libs = ReplicatedStorage:FindFirstChild("Libs")
        local wmApi = safeRequireId2(libs and libs:FindFirstChild("WindowManagerAPI"))
        if wmApi and type(wmApi.Get) == "function" then
            runIdentity2(function()
                local wm = wmApi.Get()
                if wm and (wm.openedWindow == "Dialogue" or wm.openedWindow == "UpdateLogs") then
                    wm:CloseWindow(wm.openedWindow)
                end
            end)
        end
        pcall(LocalPlayer.SetAttribute, LocalPlayer, "WindowsDisabled", false)
        if pgui then
            for _, gName in ipairs({ "LobbyGUI", "Main" }) do
                local g = pgui:FindFirstChild(gName)
                if g and g:IsA("LayerCollector") then g.Enabled = true end
            end
            local darken = pgui:FindFirstChild("Darken")
            local canvas = darken and darken:FindFirstChild("Canvas")
            if canvas and canvas.ClassName == "CanvasGroup" then
                canvas.GroupTransparency = 1
            end
        end
        local cam = Workspace.CurrentCamera
        if cam then
            if cam.CameraType == Enum.CameraType.Scriptable then
                cam.CameraType = Enum.CameraType.Custom
            end
            cam.FieldOfView = 70
            local children = cam:GetChildren()
            for i = 1, #children do
                local child = children[i]
                if child:IsA("DepthOfFieldEffect") then child.Enabled = false end
            end
        end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            if hum.WalkSpeed == 0 then hum.WalkSpeed = 16 end
            if hum.JumpPower == 0 then hum.JumpPower = 50 end
        end
    end

    return didSkip
end

--==============================================================================
-- 4. UNIFIED MIDNIGHT SLATE GUI
--==============================================================================
local function addCorner(parent, radius)
    local c = Instance_new("UICorner")
    c.CornerRadius = UDim_new(0, radius or 8)
    c.Parent = parent
    return c
end

local function addStroke(parent, color, thickness)
    local s = Instance_new("UIStroke")
    s.Color = color or THEME.STROKE_SUB
    s.Thickness = thickness or 1.2
    s.Parent = parent
    return s
end

local function resolveGuiParent()
    if type(_gethui) == "function" then
        local ok, hui = pcall(_gethui)
        if ok and typeof(hui) == "Instance" then return hui end
    end
    local okC, cg = pcall(function() return CoreGui.Name and CoreGui end)
    if okC and cg then return cg end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local guiParent = resolveGuiParent()
local oldGui = guiParent:FindFirstChild("JJKTurboOpener")
if oldGui then pcall(_destroy, oldGui) end

local sg = Instance_new("ScreenGui")
sg.Name = "JJKTurboOpener"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 9999
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg:SetAttribute("_AR_PROTECTED_GUI", true)
sg.Parent = guiParent

local main = Instance_new("Frame")
main.Name = "Main"
main.Size = UDim2_fromOffset(336, 398)
main.Position = UDim2_new(0.5, -168, 0.5, -199)
main.BackgroundColor3 = THEME.BG_WIN
main.BackgroundTransparency = 0.04
main.BorderSizePixel = 0
main.Active = true
main.Parent = sg
addCorner(main, 10)
addStroke(main, THEME.STROKE_CYAN, 1.3)

local topBar = Instance_new("Frame")
topBar.Size = UDim2_new(1, 0, 0, 34)
topBar.BackgroundColor3 = THEME.BG_HEADER
topBar.BorderSizePixel = 0
topBar.Parent = main
addCorner(topBar, 10)

local topFix = Instance_new("Frame")
topFix.Size = UDim2_new(1, 0, 0, 10)
topFix.Position = UDim2_new(0, 0, 1, -10)
topFix.BackgroundColor3 = THEME.BG_HEADER
topFix.BorderSizePixel = 0
topFix.Parent = topBar

local titleLbl = Instance_new("TextLabel")
titleLbl.Size = UDim2_new(1, -74, 1, 0)
titleLbl.Position = UDim2_fromOffset(12, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 13
titleLbl.TextColor3 = THEME.TXT_PRIMARY
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Text = "JJK TURBO OPENER x50"
titleLbl.Parent = topBar

local miniBtn = Instance_new("TextButton")
miniBtn.Size = UDim2_fromOffset(24, 22)
miniBtn.Position = UDim2_new(1, -56, 0.5, -11)
miniBtn.BackgroundColor3 = THEME.BTN_INACTIVE
miniBtn.Font = Enum.Font.GothamBold
miniBtn.TextSize = 13
miniBtn.TextColor3 = THEME.WHITE
miniBtn.Text = "-"
miniBtn.BorderSizePixel = 0
miniBtn.Parent = topBar
addCorner(miniBtn, 6)

local closeBtn = Instance_new("TextButton")
closeBtn.Size = UDim2_fromOffset(24, 22)
closeBtn.Position = UDim2_new(1, -28, 0.5, -11)
closeBtn.BackgroundColor3 = THEME.BTN_DANGER
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.TextColor3 = THEME.WHITE
closeBtn.Text = "X"
closeBtn.BorderSizePixel = 0
closeBtn.Parent = topBar
addCorner(closeBtn, 6)

local pillBtn = Instance_new("TextButton")
pillBtn.Size = UDim2_fromOffset(154, 28)
pillBtn.Position = UDim2_fromOffset(18, 80)
pillBtn.BackgroundColor3 = THEME.BG_HEADER
pillBtn.Font = Enum.Font.GothamBold
pillBtn.TextSize = 11
pillBtn.TextColor3 = THEME.TXT_PRIMARY
pillBtn.Text = "JJK OPENER [OPEN]"
pillBtn.Visible = false
pillBtn.BorderSizePixel = 0
pillBtn.Parent = sg
addCorner(pillBtn, 8)
addStroke(pillBtn, THEME.STROKE_CYAN, 1.2)

-- Smooth Dragging (Mouse + Touch) for both main window and minimized pill
local function attachDrag(handle, target)
    local dragging, dragStart, startPos = false, nil, nil
    trackConn(handle.InputBegan:Connect(function(inp)
        local ut = inp.UserInputType
        if ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Touch then
            dragging = true
            dragStart = inp.Position
            startPos = target.Position
        end
    end))
    trackConn(UserInputService.InputChanged:Connect(function(inp)
        if not dragging then return end
        local ut = inp.UserInputType
        if ut == Enum.UserInputType.MouseMovement or ut == Enum.UserInputType.Touch then
            local delta = inp.Position - dragStart
            target.Position = UDim2_new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
    trackConn(UserInputService.InputEnded:Connect(function(inp)
        local ut = inp.UserInputType
        if ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end
attachDrag(topBar, main)
attachDrag(pillBtn, pillBtn)

trackConn(miniBtn.Activated:Connect(function()
    main.Visible = false
    pillBtn.Visible = true
end))
trackConn(pillBtn.Activated:Connect(function()
    main.Visible = true
    pillBtn.Visible = false
end))

-- Balance & Pity Card
local infoCard = Instance_new("Frame")
infoCard.Size = UDim2_new(1, -16, 0, 74)
infoCard.Position = UDim2_fromOffset(8, 40)
infoCard.BackgroundColor3 = THEME.BG_CARD
infoCard.BorderSizePixel = 0
infoCard.Parent = main
addCorner(infoCard, 8)
addStroke(infoCard, THEME.STROKE_SUB, 1)

local balLbl = Instance_new("TextLabel")
balLbl.Size = UDim2_new(1, -12, 0, 48)
balLbl.Position = UDim2_fromOffset(6, 4)
balLbl.BackgroundTransparency = 1
balLbl.Font = Enum.Font.GothamMedium
balLbl.TextSize = 11
balLbl.TextColor3 = THEME.TXT_PRIMARY
balLbl.TextXAlignment = Enum.TextXAlignment.Left
balLbl.TextYAlignment = Enum.TextYAlignment.Top
balLbl.TextWrapped = true
balLbl.Text = "Загрузка профиля..."
balLbl.Parent = infoCard

local boostLbl = Instance_new("TextLabel")
boostLbl.Size = UDim2_new(1, -12, 0, 18)
boostLbl.Position = UDim2_fromOffset(6, 52)
boostLbl.BackgroundTransparency = 1
boostLbl.Font = Enum.Font.GothamBold
boostLbl.TextSize = 10
boostLbl.TextColor3 = THEME.TXT_AMBER
boostLbl.TextXAlignment = Enum.TextXAlignment.Left
boostLbl.Text = "Бусты: проверка..."
boostLbl.Parent = infoCard

-- Mode selector
local modeBtns = {}
local modes = {
    { key = "All",      label = "Всё (М->К)" },
    { key = "Coins",    label = "Монеты x50" },
    { key = "Capsules", label = "Капсулы x50" },
}
local function refreshModeBtns()
    for i = 1, #modes do
        local m = modes[i]
        local b = modeBtns[m.key]
        if b then
            local active = (state.mode == m.key)
            setProp(b, "BackgroundColor3", active and THEME.BTN_ACTIVE or THEME.BTN_INACTIVE)
            setProp(b, "TextColor3", active and THEME.WHITE or THEME.TXT_SECOND)
        end
    end
end
for idx = 1, #modes do
    local m = modes[idx]
    local b = Instance_new("TextButton")
    b.Size = UDim2_fromOffset(103, 24)
    b.Position = UDim2_fromOffset(8 + (idx - 1) * 108, 120)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.Text = m.label
    b.BorderSizePixel = 0
    b.Parent = main
    addCorner(b, 6)
    modeBtns[m.key] = b
    trackConn(b.Activated:Connect(function()
        if not state.running then
            state.mode = m.key
            refreshModeBtns()
        end
    end))
end
refreshModeBtns()

-- Toggle checkboxes
local function makeToggle(y, text, getFn, setFn)
    local btn = Instance_new("TextButton")
    btn.Size = UDim2_new(1, -16, 0, 22)
    btn.Position = UDim2_fromOffset(8, y)
    btn.BackgroundColor3 = THEME.BG_CARD
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 11
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.BorderSizePixel = 0
    btn.Parent = main
    addCorner(btn, 6)
    local pad = Instance_new("UIPadding")
    pad.PaddingLeft = UDim_new(0, 8)
    pad.Parent = btn
    local function redraw()
        local on = getFn()
        setProp(btn, "Text", (on and "[ВКЛ]  " or "[ВЫКЛ] ") .. text)
        setProp(btn, "TextColor3", on and THEME.TXT_GREEN or THEME.TXT_SECOND)
    end
    redraw()
    trackConn(btn.Activated:Connect(function()
        setFn(not getFn())
        redraw()
    end))
    return btn, redraw
end

makeToggle(150, "Авто-селл обыч. Мификов (оставит Yuta/Geto/Shiny)",
    function() return state.sellNormalMythics end,
    function(v) state.sellNormalMythics = v end)
makeToggle(176, "Авто-селл Shiny R/E/L (не забьёт инвентарь)",
    function() return state.sellShinyREL end,
    function(v) state.sellShinyREL = v end)
makeToggle(202, "Тихий режим (убрать попапы и лаги)",
    function() return state.silentMode end,
    function(v)
        state.silentMode = v
        if state.running then setPopupSuppression(v) end
    end)

-- Live Session & Drop Highlights Card
local dropCard = Instance_new("Frame")
dropCard.Size = UDim2_new(1, -16, 0, 96)
dropCard.Position = UDim2_fromOffset(8, 230)
dropCard.BackgroundColor3 = THEME.BG_DROP
dropCard.BorderSizePixel = 0
dropCard.Parent = main
addCorner(dropCard, 8)
addStroke(dropCard, THEME.STROKE_SUB, 1)

local statLbl = Instance_new("TextLabel")
statLbl.Size = UDim2_new(1, -12, 0, 34)
statLbl.Position = UDim2_fromOffset(6, 4)
statLbl.BackgroundTransparency = 1
statLbl.Font = Enum.Font.GothamBold
statLbl.TextSize = 11
statLbl.TextColor3 = THEME.TXT_GOLD
statLbl.TextXAlignment = Enum.TextXAlignment.Left
statLbl.TextYAlignment = Enum.TextYAlignment.Top
statLbl.TextWrapped = true
statLbl.Text = "Открыто: 0 · 0/с\n★ShYuta: 0 | Yuta: 0 | ★ShGeto: 0 | Geto: 0 | ★ShM: 0"
statLbl.Parent = dropCard

local logLbl = Instance_new("TextLabel")
logLbl.Size = UDim2_new(1, -12, 0, 52)
logLbl.Position = UDim2_fromOffset(6, 40)
logLbl.BackgroundTransparency = 1
logLbl.Font = Enum.Font.Code
logLbl.TextSize = 10
logLbl.TextColor3 = THEME.TXT_PRIMARY
logLbl.TextXAlignment = Enum.TextXAlignment.Left
logLbl.TextYAlignment = Enum.TextYAlignment.Top
logLbl.TextWrapped = true
logLbl.Text = "Дропы: ожидание старта..."
logLbl.Parent = dropCard

local statusLbl = Instance_new("TextLabel")
statusLbl.Size = UDim2_new(1, -16, 0, 18)
statusLbl.Position = UDim2_fromOffset(8, 330)
statusLbl.BackgroundTransparency = 1
statusLbl.Font = Enum.Font.GothamMedium
statusLbl.TextSize = 11
statusLbl.TextColor3 = state.statusColor
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.Text = "Статус: " .. state.statusText
statusLbl.Parent = main

local startBtn = Instance_new("TextButton")
startBtn.Size = UDim2_new(1, -114, 0, 34)
startBtn.Position = UDim2_fromOffset(8, 354)
startBtn.BackgroundColor3 = THEME.BTN_GREEN
startBtn.Font = Enum.Font.GothamBold
startBtn.TextSize = 13
startBtn.TextColor3 = THEME.WHITE
startBtn.Text = "▶ СТАРТ ОТКРЫТИЯ"
startBtn.BorderSizePixel = 0
startBtn.Parent = main
addCorner(startBtn, 8)

local skipTutBtn = Instance_new("TextButton")
skipTutBtn.Size = UDim2_fromOffset(92, 34)
skipTutBtn.Position = UDim2_new(1, -100, 0, 354)
skipTutBtn.BackgroundColor3 = THEME.BTN_VIOLET
skipTutBtn.Font = Enum.Font.GothamBold
skipTutBtn.TextSize = 11
skipTutBtn.TextColor3 = THEME.TXT_PRIMARY
skipTutBtn.Text = "СКИП ТУТОР"
skipTutBtn.BorderSizePixel = 0
skipTutBtn.Parent = main
addCorner(skipTutBtn, 8)

local function pushDropLog(msg)
    table_insert(state.dropLog, 1, os_date("%H:%M:%S ") .. msg)
    while #state.dropLog > 4 do
        table_remove(state.dropLog)
    end
end

local function setStatus(msg, col)
    state.statusText = msg
    state.statusColor = col or THEME.TXT_SECOND
end

local function refreshGui()
    if not state.alive then return end
    local prof = getLocalProfile()
    local coins, caps, _, uCnt, maxS = getJjkBalance(prof)
    local yPity, gPity = getJjkPity(prof)
    local megaL, shinyL = getActiveBoosts(prof)

    setProp(balLbl, "Text", string_format(
        "Cursed Coins: %s (%s крут.)  |  Capsules: %s\nСлоты: %d / %d  |  Pity Geto: %s/20k · Yuta: %s/50k",
        fmtNum(coins), fmtNum(math_floor(coins / 200)), fmtNum(caps),
        uCnt, maxS, fmtNum(gPity), fmtNum(yPity)
    ))

    if megaL > 0 or shinyL > 0 then
        local bTxt
        if megaL > 0 and shinyL > 0 then
            bTxt = "Бусты АКТИВНЫ: MegaLuck x2 (" .. fmtTimer(megaL) .. ") + Shiny +10% (" .. fmtTimer(shinyL) .. ")"
        elseif megaL > 0 then
            bTxt = "Бусты АКТИВНЫ: MegaLuck x2 (" .. fmtTimer(megaL) .. ")"
        else
            bTxt = "Бусты АКТИВНЫ: Shiny +10% (" .. fmtTimer(shinyL) .. ")"
        end
        setProp(boostLbl, "Text", bTxt)
        setProp(boostLbl, "TextColor3", THEME.TXT_GREEN)
    else
        setProp(boostLbl, "Text", "Бусты: НЕТ (MegaLuck даёт x2 на баннере, на капсулах не нужен)")
        setProp(boostLbl, "TextColor3", THEME.TXT_AMBER)
    end

    local total = state.coinPulls + state.capPulls
    local rate = 0
    if state.startedAt > 0 and total > 0 then
        rate = total / math_max(1, os_clock() - state.startedAt)
    end
    setProp(statLbl, "Text", string_format(
        "Открыто: %s (М:%s К:%s) · %.1f/с\n★ShYuta:%d | Yuta:%d | ★ShGeto:%d | Geto:%d | ★ShM:%d",
        fmtNum(total), fmtNum(state.coinPulls), fmtNum(state.capPulls), rate,
        state.yutaShiny, state.yuta, state.getoShiny, state.geto, state.shinyMythicTotal
    ))

    if #state.dropLog > 0 then
        setProp(logLbl, "Text", table_concat(state.dropLog, "\n"))
    else
        setProp(logLbl, "Text", state.running and "Открываю... жду редкий дроп (Yuta / Geto / Shiny)" or "Дропы: ожидание старта...")
    end

    setProp(statusLbl, "Text", "Статус: " .. state.statusText)
    setProp(statusLbl, "TextColor3", state.statusColor)

    if state.running then
        setProp(startBtn, "Text", "■ СТОП")
        setProp(startBtn, "BackgroundColor3", THEME.BTN_DANGER)
    else
        setProp(startBtn, "Text", "▶ СТАРТ ОТКРЫТИЯ")
        setProp(startBtn, "BackgroundColor3", THEME.BTN_GREEN)
    end
end

--==============================================================================
-- 5. CORE OPENING ENGINE (Rollback-Collision Safe + Pre-Session UUID Guard)
--==============================================================================
local restoreSettingsFn = nil

local function cloneSettingsPreservingRollback(dataSettings, clientSettings)
    local payload = {}
    if type(clientSettings) == "table" then
        for k, v in pairs(clientSettings) do
            if type(v) ~= "function" then payload[k] = v end
        end
    end
    if type(dataSettings) == "table" then
        for k, v in pairs(dataSettings) do
            if type(v) ~= "function" then payload[k] = v end
        end
        -- Explicitly preserve exact Keybinds table (including any active UTF-8 rollback lock!)
        if type(dataSettings.Keybinds) == "table" then
            local kbCopy = {}
            for k, v in pairs(dataSettings.Keybinds) do
                kbCopy[k] = v
            end
            payload.Keybinds = kbCopy
        end
    end
    return payload
end

local function runOpeningSession()
    if state.busy then return end
    state.busy = true
    local function finishSession()
        state.running = false
        state.busy = false
    end

    local isLobbyVal = ReplicatedStorage:FindFirstChild("IsLobby")
    if isLobbyVal and isLobbyVal.Value == false then
        setStatus("Зайди в Лобби! (ты сейчас в матче)", THEME.TXT_ROSE)
        finishSession()
        return
    end

    local prof = getLocalProfile()
    local data0 = getRawData(prof)
    if not (prof and data0) then
        setStatus("Профиль ещё не загрузился, подожди 2 сек", THEME.TXT_ROSE)
        finishSession()
        return
    end

    local events = ReplicatedStorage:FindFirstChild("Events") or ReplicatedStorage:WaitForChild("Events", 5)
    local sumFolder = events and events:FindFirstChild("Summoning")
    local summonEvent = sumFolder and sumFolder:FindFirstChild("SummonEvent")
    local summonFunc = sumFolder and sumFolder:FindFirstChild("SummonFunction")
    local useItemRemote = events and events:FindFirstChild("UseItem")
    local unitActions = events and events:FindFirstChild("UnitActions")
    local settingsEvent = events and events:FindFirstChild("SettingsEvent")
    if not (summonEvent and summonEvent.ClassName == "RemoteEvent") then
        setStatus("Не найден SummonEvent!", THEME.TXT_ROSE)
        finishSession()
        return
    end

    -- 1. Snapshot ALL pre-existing unit UUIDs so we NEVER sell anything owned before session start!
    local preSessionUUIDs = {}
    local seenUUIDs = {}
    local inv0 = data0.Inventory
    if not (type(inv0) == "table" and type(inv0.Units) == "table") then
        setStatus("Инвентарь не реплицирован, попробуй снова", THEME.TXT_ROSE)
        finishSession()
        return
    end
    for uuid in pairs(inv0.Units) do
        preSessionUUIDs[uuid] = true
        seenUUIDs[uuid] = true
    end

    state.startedAt = os_clock()
    if state.silentMode then
        setPopupSuppression(true)
    end
    setStatus("Настраиваю x50 InstantSummon и AutoSell...", THEME.STROKE_CYAN)

    -- 2. Enable SummonMax (x50), InstantSummon, SummonAnimation=false (preserving any rollback Keybinds!)
    local libs = ReplicatedStorage:FindFirstChild("Libs")
    local clientSettings = safeRequireId2(libs and libs:FindFirstChild("ClientSettings"))
    local prevAutoLockMythics = true
    local changedAutoLock = false

    if settingsEvent and settingsEvent.ClassName == "RemoteEvent" then
        local stTbl = data0.Settings
        if type(stTbl) == "table" and stTbl.AutoLockMythicals ~= nil then
            prevAutoLockMythics = (stTbl.AutoLockMythicals == true)
        elseif type(clientSettings) == "table" and clientSettings.AutoLockMythicals ~= nil then
            prevAutoLockMythics = (clientSettings.AutoLockMythicals == true)
        end

        local payload = cloneSettingsPreservingRollback(stTbl, clientSettings)
        payload.SummonMax = true
        payload.InstantSummon = true
        payload.SummonAnimation = false
        if state.sellNormalMythics then
            payload.AutoLockMythicals = false
            changedAutoLock = true
        end
        if type(clientSettings) == "table" then
            clientSettings.SummonMax = true
            clientSettings.InstantSummon = true
            clientSettings.SummonAnimation = false
            if state.sellNormalMythics then
                clientSettings.AutoLockMythicals = false
            end
        end
        pcall(settingsEvent.FireServer, settingsEvent, payload)
        task_wait(0.25)
    end

    restoreSettingsFn = function()
        if not changedAutoLock then return end
        changedAutoLock = false
        if settingsEvent and settingsEvent.ClassName == "RemoteEvent" then
            local curData = getRawData(prof)
            local stTbl = curData and curData.Settings
            local payload = cloneSettingsPreservingRollback(stTbl, clientSettings)
            payload.AutoLockMythicals = prevAutoLockMythics
            if type(clientSettings) == "table" then
                clientSettings.AutoLockMythicals = prevAutoLockMythics
            end
            pcall(settingsEvent.FireServer, settingsEvent, payload)
        end
    end

    -- 3. Configure server-side JJK Banner & Capsule Auto-Sell
    if summonFunc and summonFunc.ClassName == "RemoteFunction" then
        local st = (getRawData(prof) or data0).Settings
        local jjkAs = (type(st) == "table" and type(st.BannerAutoSell) == "table" and type(st.BannerAutoSell.JJK) == "table") and st.BannerAutoSell.JJK or nil
        local function hasVal(arr, val)
            if type(arr) ~= "table" then return false end
            for i = 1, #arr do
                if arr[i] == val then return true end
            end
            return false
        end
        local desired = {
            Units = { Rare = true, Epic = true, Legendary = true, Mythical = state.sellNormalMythics },
            Shiny = { Rare = state.sellShinyREL, Epic = state.sellShinyREL, Legendary = state.sellShinyREL, Mythical = false },
        }
        for _, kind in ipairs({ "Units", "Shiny" }) do
            local curArr = jjkAs and jjkAs[kind] or nil
            for _, rarity in ipairs({ "Rare", "Epic", "Legendary", "Mythical" }) do
                local curOn = hasVal(curArr, rarity)
                local wantOn = desired[kind][rarity]
                if curOn ~= wantOn then
                    local okT, res = pcall(summonFunc.InvokeServer, summonFunc, "ToggleBannerAutoSell", "JJK", kind, rarity)
                    if okT and type(res) == "boolean" and res ~= wantOn then
                        pcall(summonFunc.InvokeServer, summonFunc, "ToggleBannerAutoSell", "JJK", kind, rarity)
                    end
                    task_wait(0.08)
                end
            end
        end

        local capAs = (type(st) == "table" and type(st.JJKCapsuleAutoSell) == "table") and st.JJKCapsuleAutoSell or nil
        for _, rarity in ipairs({ "Rare", "Epic", "Legendary" }) do
            if not hasVal(capAs, rarity) then
                local okT, res = pcall(summonFunc.InvokeServer, summonFunc, "ToggleJJKCapsuleAutoSell", rarity)
                if okT and type(res) == "boolean" and res == false then
                    pcall(summonFunc.InvokeServer, summonFunc, "ToggleJJKCapsuleAutoSell", rarity)
                end
                task_wait(0.08)
            end
        end
    end

    local function isKept(uName, isShiny)
        if uName == "Yuta" or uName == "Geto" then return true end
        local r = JJK_UNIT_RARITIES[uName]
        if r == "Exclusive" or r == "Secret" then return true end
        if isShiny and r == "Mythical" then return true end
        if (not isShiny) and r == "Mythical" and (not state.sellNormalMythics) then return true end
        if isShiny and (r == "Rare" or r == "Epic" or r == "Legendary") and (not state.sellShinyREL) then return true end
        return false
    end

    local function isSellableNewJunk(uName, isShiny)
        if isKept(uName, isShiny) then return false end
        local r = JJK_UNIT_RARITIES[uName]
        if not r then return false end
        if r == "Rare" or r == "Epic" or r == "Legendary" then
            return (not isShiny) or state.sellShinyREL
        end
        if r == "Mythical" and (not isShiny) and state.sellNormalMythics then
            return true
        end
        return false
    end

    local pingStr = (type(env.ping) == "string" and env.ping ~= "") and env.ping or nil
    local junkBuf = {}
    local equippedBuf = {}

    local function processDropsAndClean(forceClean)
        local curData = getRawData(prof)
        local inv = curData and curData.Inventory
        local units = inv and inv.Units
        if type(units) ~= "table" then return end

        table_clear(equippedBuf)
        local sb = curData.Slotbar
        if type(sb) == "table" then
            for _, slot in pairs(sb) do
                if type(slot) == "table" and type(slot.UUID) == "string" and slot.UUID ~= "" then
                    equippedBuf[slot.UUID] = true
                end
            end
        end

        table_clear(junkBuf)
        for uuid, u in pairs(units) do
            if type(u) == "table" and not preSessionUUIDs[uuid] then
                local uName = tostring(u.UnitName or "?")
                local isShiny = (u.Shiny == true)
                local isNew = (not seenUUIDs[uuid])
                if isNew then
                    seenUUIDs[uuid] = true
                    if uName == "Yuta" and isShiny then
                        state.yutaShiny = state.yutaShiny + 1
                        pushDropLog("!!! JACKPOT: ★ SHINY YUTA !!!")
                        sendWebhook({
                            title = "JACKPOT!! SHINY YUTA!!",
                            color = 16766720,
                            description = string_format("**%s** выбил **SHINY YUTA**!", LocalPlayer.Name),
                            fields = { { name = "Открыто", value = string_format("%d Монеты + %d Капсулы", state.coinPulls, state.capPulls), inline = true } },
                        }, pingStr)
                    elseif uName == "Yuta" then
                        state.yuta = state.yuta + 1
                        pushDropLog("★ YUTA (Normal)!")
                        sendWebhook({
                            title = "YUTA ВЫБИТ!",
                            color = 10275071,
                            description = string_format("**%s** выбил **Yuta**!", LocalPlayer.Name),
                            fields = { { name = "Открыто", value = string_format("%d Монеты + %d Капсулы", state.coinPulls, state.capPulls), inline = true } },
                        })
                    elseif uName == "Geto" and isShiny then
                        state.getoShiny = state.getoShiny + 1
                        pushDropLog("!!! JACKPOT: ★ SHINY GETO !!!")
                        sendWebhook({
                            title = "JACKPOT!! SHINY GETO!!",
                            color = 13408767,
                            description = string_format("**%s** выбил **SHINY GETO**!", LocalPlayer.Name),
                            fields = { { name = "Открыто", value = string_format("%d Монеты + %d Капсулы", state.coinPulls, state.capPulls), inline = true } },
                        }, pingStr)
                    elseif uName == "Geto" then
                        state.geto = state.geto + 1
                        pushDropLog("+ Geto (Secret)")
                    elseif isShiny and JJK_UNIT_RARITIES[uName] == "Mythical" then
                        state.shinyMythicTotal = state.shinyMythicTotal + 1
                        state.shinyMythics[uName] = (state.shinyMythics[uName] or 0) + 1
                        pushDropLog("★ SHINY " .. uName .. "!")
                        if uName == "Itadori" then
                            sendWebhook({
                                title = "JACKPOT!! SHINY ITADORI!!",
                                color = 16766720,
                                description = string_format("**%s** выбил **SHINY ITADORI**!", LocalPlayer.Name),
                            }, pingStr)
                        end
                    elseif (not isShiny) and JJK_UNIT_RARITIES[uName] == "Mythical" and (not state.sellNormalMythics) then
                        state.normalMythicsKept = state.normalMythicsKept + 1
                        pushDropLog("+ " .. uName .. " (Mythic)")
                    end
                end
                if (isNew or forceClean) and (not u.Locked) and (not equippedBuf[uuid]) and isSellableNewJunk(uName, isShiny) then
                    table_insert(junkBuf, uuid)
                end
            end
        end

        local nJunk = #junkBuf
        if nJunk > 0 and unitActions and unitActions.ClassName == "RemoteEvent" then
            local i = 1
            while i <= nJunk do
                local chunk = {}
                local stop = math_min(nJunk, i + 39)
                for j = i, stop do chunk[#chunk + 1] = junkBuf[j] end
                pcall(unitActions.FireServer, unitActions, "SellUnit", chunk)
                i = stop + 1
                if i <= nJunk then task_wait(0.10) end
            end
        end
    end

    local maxSummonBroken = false
    local useItemBroken = false
    local fails = 0

    local okLoop, errLoop = pcall(function()
        while state.alive and state.running do
            local coins, caps, capUUID, uCnt, maxS, capStack = getJjkBalance(prof)
            local wantCoins = (state.mode == "All" or state.mode == "Coins") and (coins >= 200)
            local wantCaps = (state.mode == "All" or state.mode == "Capsules") and (caps >= 1)

            if not wantCoins and not wantCaps then
                setStatus("Готово! Всё открыто.", THEME.TXT_GREEN)
                break
            end

            local free = math_max(0, maxS - uCnt)
            if free < 10 then
                processDropsAndClean(true)
                task_wait(0.30)
                coins, caps, capUUID, uCnt, maxS, capStack = getJjkBalance(prof)
                free = math_max(0, maxS - uCnt)
                if free < 1 then
                    setStatus(string_format("Инвентарь полон (%d/%d)! Освободи место.", uCnt, maxS), THEME.TXT_ROSE)
                    break
                end
            end

            local prevSeq = state.replySeq
            if wantCoins then
                local batch = math_min(50, math_floor(coins / 200), free)
                local beforeCoins = coins
                setStatus(string_format("Кручу баннер x%d (осталось %s)...", batch, fmtNum(coins)), THEME.STROKE_CYAN)

                if batch >= 2 and not maxSummonBroken then
                    pcall(summonEvent.FireServer, summonEvent, "SummonMaxJJK", batch)
                elseif batch >= 10 then
                    pcall(summonEvent.FireServer, summonEvent, "Summon10JJK")
                else
                    pcall(summonEvent.FireServer, summonEvent, "Summon1JJK")
                end

                local deadline = os_clock() + 3.5
                local afterCoins = beforeCoins
                while state.alive and state.running and os_clock() < deadline do
                    waitSummonTick(0.05)
                    local c2 = getJjkBalance(prof)
                    if c2 < beforeCoins then
                        afterCoins = c2
                        break
                    end
                    if state.replySeq > prevSeq then
                        local repEnd = os_clock() + 0.30
                        while os_clock() < repEnd do
                            waitSummonTick(0.04)
                            local c3 = getJjkBalance(prof)
                            if c3 < beforeCoins then
                                afterCoins = c3
                                break
                            end
                        end
                        break
                    end
                end

                if afterCoins < beforeCoins then
                    local spent = math_max(1, math_floor((beforeCoins - afterCoins) / 200 + 0.5))
                    state.coinPulls = state.coinPulls + spent
                    fails = 0
                else
                    fails = fails + 1
                    if batch >= 2 and not maxSummonBroken and fails >= 2 then
                        maxSummonBroken = true
                    end
                    if fails >= 6 then
                        setStatus("Баннер не отвечает (таймаут), остановлено", THEME.TXT_ROSE)
                        break
                    end
                end
            elseif wantCaps then
                local beforeCaps = caps
                local batch = math_min(50, capStack > 0 and capStack or caps, free)
                setStatus(string_format("Открываю капсулы x%d (осталось %s)...", useItemBroken and math_min(10, caps, free) or batch, fmtNum(caps)), THEME.STROKE_CYAN)

                if capUUID and capStack >= 1 and useItemRemote and useItemRemote.ClassName == "RemoteEvent" and not useItemBroken then
                    pcall(useItemRemote.FireServer, useItemRemote, capUUID, batch)
                else
                    local can10 = (caps >= 2 and free >= math_min(10, caps))
                    pcall(summonEvent.FireServer, summonEvent, can10 and "OpenJJKCapsules" or "OpenJJKCapsule")
                end

                local deadline = os_clock() + 3.5
                local afterCaps = beforeCaps
                while state.alive and state.running and os_clock() < deadline do
                    waitSummonTick(0.05)
                    local _, k2 = getJjkBalance(prof)
                    if k2 < beforeCaps then
                        afterCaps = k2
                        break
                    end
                    if state.replySeq > prevSeq then
                        local repEnd = os_clock() + 0.30
                        while os_clock() < repEnd do
                            waitSummonTick(0.04)
                            local _, k3 = getJjkBalance(prof)
                            if k3 < beforeCaps then
                                afterCaps = k3
                                break
                            end
                        end
                        break
                    end
                end

                if afterCaps < beforeCaps then
                    state.capPulls = state.capPulls + (beforeCaps - afterCaps)
                    fails = 0
                else
                    fails = fails + 1
                    if not useItemBroken and fails >= 2 then
                        useItemBroken = true
                    end
                    if fails >= 6 then
                        setStatus("Капсулы не отвечают (таймаут), остановлено", THEME.TXT_ROSE)
                        break
                    end
                end
            end

            processDropsAndClean(false)
            refreshGui()
            task_wait(0.05)
        end

        task_wait(0.35)
        processDropsAndClean(true)
    end)

    pcall(function() if restoreSettingsFn then restoreSettingsFn() end end)
    setPopupSuppression(false)
    pcall(LocalPlayer.SetAttribute, LocalPlayer, "Summoning", false)

    if not okLoop then
        setStatus("Ошибка: " .. tostring(errLoop), THEME.TXT_ROSE)
    elseif state.running == false then
        setStatus("Остановлено пользователем", THEME.TXT_AMBER)
    end

    finishSession()
    refreshGui()

    local total = state.coinPulls + state.capPulls
    if total > 0 then
        local shList = {}
        for uName, cnt in pairs(state.shinyMythics) do
            table_insert(shList, uName .. " x" .. tostring(cnt))
        end
        table_sort(shList)
        local remCoins, remCaps = getJjkBalance(prof)
        local yPity, gPity = getJjkPity(prof)
        sendWebhook({
            title = string_format("JJK Opening Done (%s pulls)", fmtNum(total)),
            color = (state.yutaShiny > 0 or state.getoShiny > 0) and 16766720 or 8947967,
            fields = {
                { name = "Account", value = LocalPlayer.Name, inline = true },
                { name = "Pulls", value = string_format("%s Coins + %s Caps", fmtNum(state.coinPulls), fmtNum(state.capPulls)), inline = true },
                { name = "Highlights", value = string_format("ShYuta:%d | Yuta:%d | ShGeto:%d | Geto:%d\nShMythic: %s",
                    state.yutaShiny, state.yuta, state.getoShiny, state.geto, (#shList > 0 and table_concat(shList, ", ") or "—")), inline = false },
                { name = "Remaining / Pity", value = string_format("Coins: %s | Caps: %s | Geto: %s/20k | Yuta: %s/50k",
                    fmtNum(remCoins), fmtNum(remCaps), fmtNum(gPity), fmtNum(yPity)), inline = false },
            },
        })
    end
end

--==============================================================================
-- 6. BUTTON HOOKS, HOTKEYS & LIVE REFRESH LOOP
--==============================================================================
trackConn(startBtn.Activated:Connect(function()
    if state.running then
        state.running = false
        wakeSummonWaiter()
        setStatus("Останавливаю после текущего батча...", THEME.TXT_AMBER)
    elseif not state.busy then
        state.running = true
        task_spawn(runOpeningSession)
    end
    refreshGui()
end))

trackConn(skipTutBtn.Activated:Connect(function()
    pcall(skipAllTutorials, true)
    setStatus("Туториал скипнут!", THEME.TXT_GREEN)
    refreshGui()
end))

-- Auto-skip tutorial right after profile becomes ready
task_spawn(function()
    local deadline = os_clock() + 12
    while state.alive and not getLocalProfile() and os_clock() < deadline do
        task_wait(0.2)
    end
    if not state.alive or not getLocalProfile() then return end
    local ok, skipped = pcall(skipAllTutorials, false)
    if ok and skipped then
        setStatus("Туториал автоматически скипнут!", THEME.TXT_GREEN)
        local tEnd = os_clock() + 1.5
        while state.alive and os_clock() < tEnd do
            local pgui = LocalPlayer:FindFirstChild("PlayerGui")
            local gbGui = pgui and pgui:FindFirstChild("GuidebookTutorial")
            if gbGui and gbGui:IsA("LayerCollector") and gbGui.Enabled then
                gbGui.Enabled = false
            end
            task_wait(0.1)
        end
    end
end)

local function cleanup()
    if not state.alive then return end
    state.alive = false
    state.running = false
    wakeSummonWaiter()
    pcall(function() if restoreSettingsFn then restoreSettingsFn() end end)
    setPopupSuppression(false)
    pcall(LocalPlayer.SetAttribute, LocalPlayer, "Summoning", false)
    for i = 1, #conns do
        pcall(conns[i].Disconnect, conns[i])
    end
    table_clear(conns)
    if sg and sg.Parent then
        pcall(_destroy, sg)
    end
    env._JJK_OPENER_CLEANUP = nil
end

env._JJK_OPENER_CLEANUP = cleanup
trackConn(closeBtn.Activated:Connect(cleanup))

trackConn(UserInputService.InputBegan:Connect(function(inp, gp)
    if gp then return end
    if inp.KeyCode == Enum.KeyCode.Insert then
        sg.Enabled = not sg.Enabled
    elseif inp.KeyCode == Enum.KeyCode.End then
        cleanup()
    end
end))

task_spawn(function()
    while state.alive do
        pcall(refreshGui)
        task_wait(0.25)
    end
end)
