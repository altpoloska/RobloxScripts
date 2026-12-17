--!nocheck
--!optimize 2
--==============================================================================
-- Anime Reborn — Live Trait Pity HUD: Units + Beasts (v3.0 Unified Edition)
-- Category : Tools (Real-Time Pooled Pity Tracker)
-- Target   : PlaceId 17046374415 (Lobby) / 87213590469285 (Match)
-- Cleanup  : getgenv()._AR_PITY_GUI_STOP()
-- Hotkeys  : [INS] Toggle HUD  |  [END] Unload / Close
--==============================================================================

local type, tonumber, tostring, pairs, ipairs, pcall =
    type, tonumber, tostring, pairs, ipairs, pcall
local math_min, math_max, math_clamp = math.min, math.max, math.clamp
local string_format = string.format
local table_insert, table_clear, table_sort = table.insert, table.clear, table.sort
local task_wait, task_spawn, task_defer, task_delay, os_clock =
    task.wait, task.spawn, task.defer, task.delay, os.clock
local Instance_new, Color3_fromRGB, Color3_new, UDim2_new, UDim2_fromOffset, UDim2_fromScale, UDim_new =
    Instance.new, Color3.fromRGB, Color3.new, UDim2.new, UDim2.fromOffset, UDim2.fromScale, UDim.new

local env = (type(getgenv) == "function" and getgenv()) or _G
local _cloneref = (type(cloneref) == "function" and cloneref)
    or (type(env.cloneref) == "function" and env.cloneref)
    or function(x) return x end
local _setid = setthreadidentity or setidentity or env.setthreadidentity or env.setidentity
local _gethui = gethui or env.gethui
local _destroy = game.Destroy

local function svc(name)
    local ok, s = pcall(game.GetService, game, name)
    return (ok and s and _cloneref(s)) or game:GetService(name)
end

if type(env._AR_PITY_GUI_STOP) == "function" then
    pcall(env._AR_PITY_GUI_STOP)
end

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players           = svc("Players")
local ReplicatedStorage = svc("ReplicatedStorage")
local UserInputService  = svc("UserInputService")
local CoreGui           = svc("CoreGui")

local LP = Players.LocalPlayer
while not LP do
    task_wait(0.05)
    LP = Players.LocalPlayer
end

-- Zero-poll coroutine identity-2 execution helper
local function runIdentity2(fn, timeoutSec)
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
        task_delay(timeoutSec or 15, function()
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

-- Fast-Boot readiness guard (prevents identity-8 / premature DataAccessAPIClient require)
do
    local t0 = os_clock()
    while (os_clock() - t0) < 12 do
        if LP:GetAttribute("Startup_ClientProfileReadySeconds") ~= nil
            or ReplicatedStorage:FindFirstChild("__PROFILE_SNAPSHOT_V2") ~= nil then
            break
        end
        task_wait(0.05)
    end
end

local profile, TraitRules, BeastTraits = nil, nil, nil
local okInit = runIdentity2(function()
    local libs = ReplicatedStorage:WaitForChild("Libs", 12)
    if not libs then return false end
    local apiMod = libs:WaitForChild("DataAccessAPIClient", 12)
    if apiMod then
        profile = require(apiMod):GetAPI():GetLocalProfileClass()
    end
    local trMod = libs:FindFirstChild("TraitRules")
    if trMod then
        local ok, mod = pcall(require, trMod)
        if ok then TraitRules = mod end
    end
    local btMod = libs:FindFirstChild("BeastTraits")
    if btMod then
        local ok, mod = pcall(require, btMod)
        if ok then BeastTraits = mod end
    end
    return profile ~= nil
end, 15)

assert(okInit and profile ~= nil, "[AR-PityHUD] Profile is not loaded yet")

local MAX_MYTHIC  = (type(TraitRules) == "table" and TraitRules.Constants and TraitRules.Constants.MAX_MYTHIC_PITY) or 200
local MAX_SECRET  = (type(TraitRules) == "table" and TraitRules.Constants and TraitRules.Constants.MAX_SECRET_PITY) or 1000
local MAX_MIRACLE = (type(TraitRules) == "table" and TraitRules.Constants and TraitRules.Constants.MIRACLE_PITY) or 1500

local BEAST_ORDER = {
    { id = "Leviathan",    label = "Leviathan",     max = 1500, color = Color3_fromRGB(0, 225, 255) },
    { id = "PackLord",     label = "Pack Lord",     max = 750,  color = Color3_fromRGB(255, 165, 50) },
    { id = "ApexPredator", label = "Apex Predator", max = 165,  color = Color3_fromRGB(255, 85, 85) },
    { id = "Behemoth",     label = "Behemoth",      max = 165,  color = Color3_fromRGB(185, 110, 255) },
    { id = "Devourer",     label = "Devourer",      max = 165,  color = Color3_fromRGB(130, 235, 80) },
    { id = "Winged",       label = "Winged",        max = 40,   color = Color3_fromRGB(110, 195, 255) },
    { id = "Alpha",        label = "Alpha",         max = 40,   color = Color3_fromRGB(255, 200, 75) },
    { id = "Sabertooth",   label = "Sabertooth",    max = 40,   color = Color3_fromRGB(255, 145, 50) },
    { id = "Ravenous",     label = "Ravenous",      max = 40,   color = Color3_fromRGB(245, 95, 105) },
}

if type(BeastTraits) == "table" and type(BeastTraits.PITY_TRAITS) == "table" then
    for i = 1, #BEAST_ORDER do
        local row = BEAST_ORDER[i]
        local ovr = BeastTraits.PITY_TRAITS[row.id]
        if type(ovr) == "number" then
            row.max = ovr
        end
    end
end

--==============================================================================
-- Lifecycle & Diff-Cache UI Engine
--==============================================================================
local alive = true
local conns = {}
local function track(c)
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

local THEME = {
    BG_WIN       = Color3_fromRGB(13, 16, 24),
    BG_HEADER    = Color3_fromRGB(20, 25, 38),
    BG_CARD      = Color3_fromRGB(22, 27, 40),
    BG_TRACK     = Color3_fromRGB(10, 12, 18),
    BTN_INACTIVE = Color3_fromRGB(28, 34, 50),
    BTN_UNITS    = Color3_fromRGB(14, 116, 144),
    BTN_BEASTS   = Color3_fromRGB(180, 83, 9),
    BTN_DANGER   = Color3_fromRGB(153, 27, 27),
    STROKE_CYAN  = Color3_fromRGB(56, 189, 248),
    STROKE_SUB   = Color3_fromRGB(45, 55, 78),
    TXT_PRIMARY  = Color3_fromRGB(241, 245, 249),
    TXT_SECOND   = Color3_fromRGB(148, 163, 184),
    TXT_STOCK    = Color3_fromRGB(125, 211, 252),
    WHITE        = Color3_new(1, 1, 1),
    COL_MIRACLE  = Color3_fromRGB(244, 63, 94),
    COL_SECRET   = Color3_fromRGB(168, 85, 247),
    COL_MYTHIC   = Color3_fromRGB(245, 158, 11),
    COL_EXTRA    = Color3_fromRGB(56, 189, 248),
}

local function resolveGuiParent()
    if type(_gethui) == "function" then
        local ok, h = pcall(_gethui)
        if ok and h then return h end
    end
    local okC, cg = pcall(function() return CoreGui.Name and CoreGui end)
    if okC and cg then return cg end
    return LP:WaitForChild("PlayerGui")
end

local guiParent = resolveGuiParent()
local oldGui = guiParent:FindFirstChild("AR_TraitPityHUD")
if oldGui then pcall(_destroy, oldGui) end

local sg = Instance_new("ScreenGui")
sg.Name = "AR_TraitPityHUD"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 999
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg:SetAttribute("_AR_PROTECTED_GUI", true)
sg.Parent = guiParent

local function cleanup()
    if not alive then return end
    alive = false
    for i = 1, #conns do
        pcall(conns[i].Disconnect, conns[i])
    end
    table_clear(conns)
    if sg and sg.Parent then
        pcall(_destroy, sg)
    end
    env._AR_PITY_GUI_STOP = nil
end
env._AR_PITY_GUI_STOP = cleanup

local function corner(p, r)
    local c = Instance_new("UICorner")
    c.CornerRadius = UDim_new(0, r or 8)
    c.Parent = p
    return c
end

local function stroke(p, col, th)
    local s = Instance_new("UIStroke")
    s.Color = col or THEME.STROKE_SUB
    s.Thickness = th or 1.2
    s.Parent = p
    return s
end

-- Main Window
local WIN_WIDTH = 306
local win = Instance_new("Frame")
win.Name = "Window"
win.Size = UDim2_fromOffset(WIN_WIDTH, 250)
win.Position = UDim2_new(1, -(WIN_WIDTH + 18), 0.5, -145)
win.BackgroundColor3 = THEME.BG_WIN
win.BackgroundTransparency = 0.04
win.BorderSizePixel = 0
win.ClipsDescendants = true
win.Parent = sg
corner(win, 10)
stroke(win, THEME.STROKE_CYAN, 1.3)

local header = Instance_new("Frame")
header.Size = UDim2_new(1, 0, 0, 34)
header.BackgroundColor3 = THEME.BG_HEADER
header.BorderSizePixel = 0
header.Parent = win
corner(header, 10)

local titleLbl = Instance_new("TextLabel")
titleLbl.Size = UDim2_new(1, -72, 1, 0)
titleLbl.Position = UDim2_fromOffset(12, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 13
titleLbl.TextColor3 = THEME.TXT_PRIMARY
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Text = "Trait Pity Tracker"
titleLbl.Parent = header

local minBtn = Instance_new("TextButton")
minBtn.Size = UDim2_fromOffset(24, 22)
minBtn.Position = UDim2_new(1, -56, 0.5, -11)
minBtn.BackgroundColor3 = THEME.BTN_INACTIVE
minBtn.BorderSizePixel = 0
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.TextColor3 = THEME.TXT_PRIMARY
minBtn.Text = "-"
minBtn.Parent = header
corner(minBtn, 6)

local closeBtn = Instance_new("TextButton")
closeBtn.Size = UDim2_fromOffset(24, 22)
closeBtn.Position = UDim2_new(1, -28, 0.5, -11)
closeBtn.BackgroundColor3 = THEME.BTN_DANGER
closeBtn.BorderSizePixel = 0
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.TextColor3 = THEME.WHITE
closeBtn.Text = "X"
closeBtn.Parent = header
corner(closeBtn, 6)

-- Smooth Dragging (Mouse + Touch)
do
    local dragging, dragStart, startPos = false, nil, nil
    track(header.InputBegan:Connect(function(inp)
        local ut = inp.UserInputType
        if ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Touch then
            dragging = true
            dragStart = inp.Position
            startPos = win.Position
        end
    end))
    track(UserInputService.InputChanged:Connect(function(inp)
        if not dragging then return end
        local ut = inp.UserInputType
        if ut == Enum.UserInputType.MouseMovement or ut == Enum.UserInputType.Touch then
            local d = inp.Position - dragStart
            win.Position = UDim2_new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end))
    track(UserInputService.InputEnded:Connect(function(inp)
        local ut = inp.UserInputType
        if ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

-- Tabs & Body
local body = Instance_new("Frame")
body.Size = UDim2_new(1, 0, 1, -34)
body.Position = UDim2_fromOffset(0, 34)
body.BackgroundTransparency = 1
body.Parent = win

local tabBar = Instance_new("Frame")
tabBar.Size = UDim2_new(1, -16, 0, 26)
tabBar.Position = UDim2_fromOffset(8, 6)
tabBar.BackgroundTransparency = 1
tabBar.Parent = body

local function makeTab(text, xScale)
    local b = Instance_new("TextButton")
    b.Size = UDim2_new(0.485, 0, 1, 0)
    b.Position = UDim2_fromScale(xScale, 0)
    b.BackgroundColor3 = THEME.BTN_INACTIVE
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.TextColor3 = THEME.TXT_SECOND
    b.Text = text
    b.AutoButtonColor = false
    b.Parent = tabBar
    corner(b, 6)
    return b
end

local tabUnits  = makeTab("Units Pity", 0)
local tabBeasts = makeTab("Beasts Pity", 0.515)

local stockLbl = Instance_new("TextLabel")
stockLbl.Size = UDim2_new(1, -16, 0, 20)
stockLbl.Position = UDim2_fromOffset(10, 36)
stockLbl.BackgroundTransparency = 1
stockLbl.Font = Enum.Font.GothamSemibold
stockLbl.TextSize = 12
stockLbl.TextColor3 = THEME.TXT_STOCK
stockLbl.TextXAlignment = Enum.TextXAlignment.Left
stockLbl.Text = "Crystals: ..."
stockLbl.Parent = body

local listScroll = Instance_new("ScrollingFrame")
listScroll.Size = UDim2_new(1, -16, 1, -64)
listScroll.Position = UDim2_fromOffset(8, 58)
listScroll.BackgroundTransparency = 1
listScroll.BorderSizePixel = 0
listScroll.ScrollBarThickness = 4
listScroll.ScrollBarImageColor3 = THEME.STROKE_CYAN
listScroll.CanvasSize = UDim2_fromOffset(0, 0)
listScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
listScroll.Parent = body

local listLayout = Instance_new("UIListLayout")
listLayout.Padding = UDim_new(0, 6)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = listScroll

--==============================================================================
-- Pooled Row Widgets (Zero Instance Churn on Rerolls)
--==============================================================================
local rowPool = {}

local function acquireRow(idx)
    local slot = rowPool[idx]
    if slot then return slot end

    local row = Instance_new("Frame")
    row.LayoutOrder = idx
    row.Size = UDim2_new(1, -4, 0, 38)
    row.BackgroundColor3 = THEME.BG_CARD
    row.BorderSizePixel = 0
    row.Parent = listScroll
    corner(row, 6)
    stroke(row, THEME.STROKE_SUB, 1)

    local topTxt = Instance_new("TextLabel")
    topTxt.Size = UDim2_new(1, -12, 0, 18)
    topTxt.Position = UDim2_fromOffset(6, 2)
    topTxt.BackgroundTransparency = 1
    topTxt.Font = Enum.Font.GothamSemibold
    topTxt.TextSize = 12
    topTxt.TextColor3 = THEME.TXT_PRIMARY
    topTxt.TextXAlignment = Enum.TextXAlignment.Left
    topTxt.Parent = row

    local numTxt = Instance_new("TextLabel")
    numTxt.Size = UDim2_new(1, -12, 0, 18)
    numTxt.Position = UDim2_fromOffset(6, 2)
    numTxt.BackgroundTransparency = 1
    numTxt.Font = Enum.Font.GothamBold
    numTxt.TextSize = 11
    numTxt.TextColor3 = THEME.TXT_SECOND
    numTxt.TextXAlignment = Enum.TextXAlignment.Right
    numTxt.Parent = row

    local bg = Instance_new("Frame")
    bg.Size = UDim2_new(1, -12, 0, 8)
    bg.Position = UDim2_fromOffset(6, 24)
    bg.BackgroundColor3 = THEME.BG_TRACK
    bg.BorderSizePixel = 0
    bg.Parent = row
    corner(bg, 4)

    local fill = Instance_new("Frame")
    fill.Size = UDim2_fromScale(0, 1)
    fill.BackgroundColor3 = THEME.COL_EXTRA
    fill.BorderSizePixel = 0
    fill.Parent = bg
    corner(fill, 4)

    slot = { frame = row, topTxt = topTxt, numTxt = numTxt, fill = fill, lastFrac = -1 }
    rowPool[idx] = slot
    return slot
end

local function updatePooledBar(idx, label, cur, maxVal, barColor, extraTag)
    local slot = acquireRow(idx)
    setProp(slot.frame, "Visible", true)
    setProp(slot.topTxt, "Text", extraTag and (label .. " " .. extraTag) or label)
    local left = math_max(0, maxVal - cur)
    setProp(slot.numTxt, "Text", string_format("%d/%d (-%d)", cur, maxVal, left))
    setProp(slot.fill, "BackgroundColor3", barColor)
    local frac = maxVal > 0 and math_clamp(cur / maxVal, 0, 1) or 0
    if slot.lastFrac ~= frac then
        slot.lastFrac = frac
        slot.fill.Size = UDim2_new(frac, 0, 1, 0)
    end
end

local function hideUnusedRows(afterIdx)
    for i = afterIdx + 1, #rowPool do
        setProp(rowPool[i].frame, "Visible", false)
    end
end

-- Direct Profile.Data reader (faster & avoids per-field GetField closure allocations)
local function getRawData()
    local p = profile and profile.Profile
    return (type(p) == "table" and type(p.Data) == "table") and p.Data or nil
end

local function getItemCount(data, itemName)
    local inv = data and data.Inventory
    local items = type(inv) == "table" and inv.Items
    if type(items) ~= "table" then return 0 end
    local entry = items[itemName]
    if type(entry) == "number" then return entry end
    if type(entry) == "table" then
        return tonumber(entry.Count or entry.Amount) or 0
    end
    return 0
end

local activeTab = "Units"
local minimized = false
local fullHeight = 250
local extraBuf = {}

local function render()
    if not alive then return end
    local data = getRawData()
    if not data then return end

    local isUnits = (activeTab == "Units")
    setProp(tabUnits, "BackgroundColor3", isUnits and THEME.BTN_UNITS or THEME.BTN_INACTIVE)
    setProp(tabUnits, "TextColor3", isUnits and THEME.WHITE or THEME.TXT_SECOND)
    setProp(tabBeasts, "BackgroundColor3", (not isUnits) and THEME.BTN_BEASTS or THEME.BTN_INACTIVE)
    setProp(tabBeasts, "TextColor3", (not isUnits) and THEME.WHITE or THEME.TXT_SECOND)

    local used = 0
    if isUnits then
        local rr = getItemCount(data, "TraitCrystal")
        setProp(stockLbl, "Text", string_format("Trait Crystals: %d", rr))

        local raw = data.TraitPity
        local norm = (type(TraitRules) == "table" and type(TraitRules.normalizePity) == "function")
            and TraitRules.normalizePity(raw)
            or {
                Mythical    = type(raw) == "table" and (tonumber(raw.Mythical) or 0) or 0,
                Secret      = type(raw) == "table" and (tonumber(raw.Secret) or 0) or 0,
                SecretGiven = type(raw) == "table" and raw.SecretGiven == true,
                Traits      = type(raw) == "table" and type(raw.Traits) == "table" and raw.Traits or nil,
            }

        local secCur = tonumber(norm.Secret) or 0
        local mytCur = tonumber(norm.Mythical) or 0

        used = 3
        updatePooledBar(1, "Miracle Pity", secCur, MAX_MIRACLE, THEME.COL_MIRACLE, nil)
        updatePooledBar(2, "Secret Pity", math_min(secCur, MAX_SECRET), MAX_SECRET, THEME.COL_SECRET, norm.SecretGiven and "[DONE]" or nil)
        updatePooledBar(3, "Mythic Pity", mytCur, MAX_MYTHIC, THEME.COL_MYTHIC, nil)

        if type(norm.Traits) == "table" then
            table_clear(extraBuf)
            for k, v in pairs(norm.Traits) do
                if type(v) == "number" and v > 0 then
                    table_insert(extraBuf, { name = tostring(k), cur = v })
                end
            end
            if #extraBuf > 0 then
                table_sort(extraBuf, function(a, b)
                    if a.cur ~= b.cur then return a.cur > b.cur end
                    return a.name < b.name
                end)
                for i = 1, #extraBuf do
                    local item = extraBuf[i]
                    used = used + 1
                    updatePooledBar(used, item.name, item.cur, MAX_MIRACLE, THEME.COL_EXTRA, nil)
                end
            end
        end
    else
        local bc = getItemCount(data, "BeastCrystal")
        setProp(stockLbl, "Text", string_format("Beast Crystals: %d", bc))

        local bestiary = data.Bestiary
        local rawBP = type(bestiary) == "table" and bestiary.TraitPity or nil
        local normBP = (type(BeastTraits) == "table" and type(BeastTraits.normalizePity) == "function")
            and BeastTraits.normalizePity(rawBP)
            or { Traits = type(rawBP) == "table" and (rawBP.Traits or rawBP) or {} }
        local traits = normBP.Traits or {}

        for i = 1, #BEAST_ORDER do
            local info = BEAST_ORDER[i]
            used = used + 1
            updatePooledBar(used, info.label, tonumber(traits[info.id]) or 0, info.max, info.color, nil)
        end
    end

    hideUnusedRows(used)
end

-- Frame-coalesced deferred render (collapses simultaneous TraitPity + Inventory updates into 1 draw)
local renderQueued = false
local function flushRender()
    renderQueued = false
    if alive then pcall(render) end
end
local function queueRender()
    if not renderQueued and alive then
        renderQueued = true
        task_defer(flushRender)
    end
end

track(tabUnits.MouseButton1Click:Connect(function()
    activeTab = "Units"
    fullHeight = 250
    if not minimized then win.Size = UDim2_fromOffset(WIN_WIDTH, fullHeight) end
    render()
end))

track(tabBeasts.MouseButton1Click:Connect(function()
    activeTab = "Beasts"
    fullHeight = 340
    if not minimized then win.Size = UDim2_fromOffset(WIN_WIDTH, fullHeight) end
    render()
end))

track(minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    body.Visible = not minimized
    minBtn.Text = minimized and "+" or "-"
    win.Size = UDim2_fromOffset(WIN_WIDTH, minimized and 34 or fullHeight)
end))

track(closeBtn.MouseButton1Click:Connect(cleanup))

track(UserInputService.InputBegan:Connect(function(inp, gp)
    if gp then return end
    if inp.KeyCode == Enum.KeyCode.Insert then
        sg.Enabled = not sg.Enabled
    elseif inp.KeyCode == Enum.KeyCode.End then
        cleanup()
    end
end))

-- Connect profile field signals inside identity 2 so game Signal capabilities stay clean
runIdentity2(function()
    local fields = { "TraitPity", "Bestiary", "Inventory" }
    for i = 1, #fields do
        local sig = profile:GetFieldChangedSignal(fields[i])
        if sig then
            track(sig:Connect(queueRender))
        end
    end
    return true
end, 5)

-- Gentle 2.0s fallback heartbeat
task_spawn(function()
    while alive do
        task_wait(2.0)
        if alive then queueRender() end
    end
end)

render()
print("[AR-PityHUD v3.0] Loaded (Pooled Units + Beasts Trait Pity)")
