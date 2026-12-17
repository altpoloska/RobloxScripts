--!nocheck
--!optimize 2
--==============================================================================
-- Anime Reborn — Account Reroll & Trait Audit (v3.0 Unified Edition)
-- Category : Tools (Read-Only Diagnostic HUD)
-- Target   : PlaceId 17046374415 (Lobby) / 87213590469285 (Match)
-- Cleanup  : getgenv()._AR_STATS_CLOSE()
-- Hotkeys  : [INS] Toggle HUD  |  [END] Unload / Close
--==============================================================================

local type, typeof, tonumber, tostring, pairs, ipairs, pcall =
    type, typeof, tonumber, tostring, pairs, ipairs, pcall
local math_min, math_max = math.min, math.max
local string_format, string_find = string.format, string.find
local table_insert, table_clear, table_concat, table_sort =
    table.insert, table.clear, table.concat, table.sort
local task_wait, task_spawn, task_delay, os_clock =
    task.wait, task.spawn, task.delay, os.clock
local Instance_new, Color3_fromRGB, UDim2_new, UDim2_fromOffset, UDim_new =
    Instance.new, Color3.fromRGB, UDim2.new, UDim2.fromOffset, UDim.new

local env = (type(getgenv) == "function" and getgenv()) or _G
local _cloneref = (type(cloneref) == "function" and cloneref)
    or (type(env.cloneref) == "function" and env.cloneref)
    or function(x) return x end
local _setid = setthreadidentity or setidentity or env.setthreadidentity or env.setidentity
local _gethui = gethui or env.gethui
local _setclip = setclipboard or toclipboard or env.setclipboard or env.toclipboard
local _destroy = game.Destroy

local function svc(name)
    local ok, s = pcall(game.GetService, game, name)
    return (ok and s and _cloneref(s)) or game:GetService(name)
end

if type(env._AR_STATS_CLOSE) == "function" then
    pcall(env._AR_STATS_CLOSE)
end

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players           = svc("Players")
local ReplicatedStorage = svc("ReplicatedStorage")
local UserInputService  = svc("UserInputService")
local CoreGui           = svc("CoreGui")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    task_wait(0.05)
    LocalPlayer = Players.LocalPlayer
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
        if LocalPlayer:GetAttribute("Startup_ClientProfileReadySeconds") ~= nil
            or ReplicatedStorage:FindFirstChild("__PROFILE_SNAPSHOT_V2") ~= nil then
            break
        end
        task_wait(0.05)
    end
end

local profileRef = nil
local function fetchProfileData()
    if profileRef and type(profileRef.Profile) == "table" and type(profileRef.Profile.Data) == "table" then
        return profileRef.Profile.Data
    end
    local ok, data = runIdentity2(function()
        local libs = ReplicatedStorage:WaitForChild("Libs", 12)
        local apiMod = libs and libs:WaitForChild("DataAccessAPIClient", 12)
        if not apiMod then return nil end
        local mod = require(apiMod)
        local prof = mod:GetAPI():GetLocalProfileClass()
        profileRef = prof
        return prof and prof.Profile and prof.Profile.Data
    end, 15)
    return (ok and type(data) == "table") and data or nil
end

local initialData = fetchProfileData()
assert(type(initialData) == "table", "[AR-Stats] Profile.Data is not loaded yet")

local DISPLAY_NAMES = {
    ["Miracle A"] = "Miracle I",
    ["Miracle B"] = "Miracle II",
    ["Miracle C"] = "Miracle III",
    ["Miracle D"] = "Miracle IV",
}

local POISON_KEY = "\xF4\x90\x80\x80"

local function countItem(itemsTbl, key)
    if type(itemsTbl) ~= "table" then return 0 end
    local entry = itemsTbl[key]
    if type(entry) == "number" then return entry end
    if type(entry) == "table" then
        return tonumber(entry.Count or entry.Amount) or 0
    end
    return 0
end

local function buildAuditReport(data)
    local inv           = type(data.Inventory) == "table" and data.Inventory or {}
    local items         = type(inv.Items) == "table" and inv.Items or {}
    local currencies    = type(data.Currencies) == "table" and data.Currencies or {}

    local crystals      = countItem(items, "TraitCrystal")
    local beastCrystals = countItem(items, "BeastCrystal")
    local frostKeys     = countItem(items, "FrostKey")
    local gems          = tonumber(data.Gems or currencies.Gems) or 0
    local gold          = tonumber(data.Gold or currencies.Gold) or 0

    local gbCounts      = (type(data.Guidebook) == "table" and type(data.Guidebook.Counts) == "table") and data.Guidebook.Counts or {}
    local gbTraitRolls  = tonumber(gbCounts.TraitRerolls) or 0
    local gbStatRolls   = tonumber(gbCounts.StatRerolls) or 0

    local pity          = type(data.TraitPity) == "table" and data.TraitPity or {}
    local mythicPity    = tonumber(pity.Mythical) or 0
    local secretPity    = tonumber(pity.Secret) or 0
    local secretDoneTag = (pity.SecretGiven == true) and " [DONE]" or ""

    local bestiary      = type(data.Bestiary) == "table" and data.Bestiary or {}
    local rawBP         = type(bestiary.TraitPity) == "table" and (bestiary.TraitPity.Traits or bestiary.TraitPity) or {}
    local leviPity      = tonumber(rawBP.Leviathan) or 0
    local packPity      = tonumber(rawBP.PackLord) or 0

    local pStats        = type(data.PlayerStatistics) == "table" and data.PlayerStatistics or {}
    local totalSummons  = tonumber(pStats.TotalSummons) or 0
    local gamesPlayed   = tonumber(pStats.GamesPlayed) or 0
    local playHours     = (tonumber(pStats.PlayTime) or 0) / 3600

    local shopBought = 0
    local function sumMatchingNumbers(tbl)
        if type(tbl) ~= "table" then return end
        for k, v in pairs(tbl) do
            if type(v) == "number" and string_find(tostring(k), "TraitCrystal", 1, true) then
                shopBought = shopBought + v
            elseif type(v) == "table" then
                sumMatchingNumbers(v)
            end
        end
    end
    sumMatchingNumbers(data.RaidShopData)
    sumMatchingNumbers(data.EventShopData)
    sumMatchingNumbers(data.DungeonShopData)
    sumMatchingNumbers(data.MerchantItemsBought)

    local totalUnits = 0
    local shinyTotal = 0
    local miracleTotal = 0
    local traitBreakdown = {}
    if type(inv.Units) == "table" then
        for _, u in pairs(inv.Units) do
            if type(u) == "table" then
                totalUnits = totalUnits + 1
                if u.Shiny == true or u.IsShiny == true then
                    shinyTotal = shinyTotal + 1
                end
                local tr = (type(u.Traits) == "table" and u.Traits[1]) or (type(u.Trait) == "string" and u.Trait) or ""
                if tr ~= "" then
                    local name = DISPLAY_NAMES[tr] or tr
                    traitBreakdown[name] = (traitBreakdown[name] or 0) + 1
                    if string_find(tr, "Miracle", 1, true) == 1 then
                        miracleTotal = miracleTotal + 1
                    end
                end
            end
        end
    end

    local sortedTraits = {}
    for k, cnt in pairs(traitBreakdown) do
        table_insert(sortedTraits, { name = k, count = cnt })
    end
    table_sort(sortedTraits, function(a, b)
        if a.count ~= b.count then return a.count > b.count end
        return a.name < b.name
    end)

    local traitLines = {}
    for i = 1, #sortedTraits do
        local row = sortedTraits[i]
        traitLines[i] = string_format("%s: %d", row.name, row.count)
    end

    local settingsTbl = type(data.Settings) == "table" and data.Settings or nil
    local kbTbl = settingsTbl and type(settingsTbl.Keybinds) == "table" and settingsTbl.Keybinds or nil
    local lockArmed = (kbTbl ~= nil and kbTbl[POISON_KEY] ~= nil)

    return table_concat({
        string_format("=== AR REROLL AUDIT • @%s (%d) ===", LocalPlayer.Name, LocalPlayer.UserId),
        string_format("Save State      : %s", lockArmed and "ROLLBACK LOCKED (UTF-8 Keybind Active)" or "CLEAN (AutoSave Normal)"),
        string_format("Wallet          : %d TraitCrystal  |  %d BeastCrystal  |  %d FrostKey", crystals, beastCrystals, frostKeys),
        string_format("Currencies      : %d Gems  |  %d Gold", gems, gold),
        string_format("Guidebook Rolls : %d TraitRerolls  |  %d StatRerolls", gbTraitRolls, gbStatRolls),
        string_format("Unit Pity       : Mythic %d/200  |  Secret %d/1000%s  |  Miracle %d/1500", mythicPity, math_min(secretPity, 1000), secretDoneTag, secretPity),
        string_format("Beast Pity      : Leviathan %d/1500  |  Pack Lord %d/750", leviPity, packPity),
        string_format("Shops Bought    : %d TraitCrystals across Raid/Event/Dungeon/Merchant", shopBought),
        string_format("Account Age     : %.1fh PlayTime  |  %d Games  |  %d TotalSummons", playHours, gamesPlayed, totalSummons),
        string_format("Units Owned     : %d total  |  %d Shiny  |  %d Miracle", totalUnits, shinyTotal, miracleTotal),
        string_format("Traits on Units : %s", (#traitLines > 0) and table_concat(traitLines, ", ") or "none"),
    }, "\n")
end

local currentReport = buildAuditReport(initialData)
print("\n" .. currentReport .. "\n")

--==============================================================================
-- Unified Midnight Slate UI
--==============================================================================
local THEME = {
    BG_WIN       = Color3_fromRGB(13, 16, 24),
    BG_HEADER    = Color3_fromRGB(20, 25, 38),
    BG_CARD      = Color3_fromRGB(18, 22, 34),
    BTN_NEUTRAL  = Color3_fromRGB(36, 44, 64),
    BTN_ACCENT   = Color3_fromRGB(14, 116, 144),
    BTN_SUCCESS  = Color3_fromRGB(21, 128, 61),
    BTN_DANGER   = Color3_fromRGB(153, 27, 27),
    STROKE_CYAN  = Color3_fromRGB(56, 189, 248),
    STROKE_SUB   = Color3_fromRGB(45, 55, 78),
    TXT_PRIMARY  = Color3_fromRGB(241, 245, 249),
    TXT_SECOND   = Color3_fromRGB(148, 163, 184),
}

local function resolveGuiParent()
    if type(_gethui) == "function" then
        local ok, h = pcall(_gethui)
        if ok and h then return h end
    end
    local okC, cg = pcall(function() return CoreGui.Name and CoreGui end)
    if okC and cg then return cg end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local guiParent = resolveGuiParent()
local oldGui = guiParent:FindFirstChild("AR_RerollAudit_DP")
if oldGui then pcall(_destroy, oldGui) end

local alive = true
local conns = {}
local function track(c)
    if c then table_insert(conns, c) end
    return c
end

local sg = Instance_new("ScreenGui")
sg.Name = "AR_RerollAudit_DP"
sg.DisplayOrder = 995
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg:SetAttribute("_AR_PROTECTED_GUI", true)
sg.Parent = guiParent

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

local FULL_WIDTH  = 520
local FULL_HEIGHT = 270

local win = Instance_new("Frame")
win.Name = "Window"
win.Size = UDim2_fromOffset(FULL_WIDTH, FULL_HEIGHT)
win.Position = UDim2_new(0.5, -260, 0.5, -135)
win.BackgroundColor3 = THEME.BG_WIN
win.BackgroundTransparency = 0.04
win.BorderSizePixel = 0
win.ClipsDescendants = true
win.Parent = sg
addCorner(win, 10)
addStroke(win, THEME.STROKE_CYAN, 1.3)

local header = Instance_new("Frame")
header.Name = "Header"
header.Size = UDim2_new(1, 0, 0, 34)
header.BackgroundColor3 = THEME.BG_HEADER
header.BorderSizePixel = 0
header.Parent = win
addCorner(header, 10)

local titleLbl = Instance_new("TextLabel")
titleLbl.Size = UDim2_new(1, -210, 1, 0)
titleLbl.Position = UDim2_fromOffset(12, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 13
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.TextColor3 = THEME.TXT_PRIMARY
titleLbl.Text = "AR Reroll & Account Audit"
titleLbl.Parent = header

local function makeHeaderBtn(text, width, rightOffset, bgCol)
    local b = Instance_new("TextButton")
    b.Size = UDim2_fromOffset(width, 22)
    b.Position = UDim2_new(1, -rightOffset, 0.5, -11)
    b.BackgroundColor3 = bgCol
    b.BorderSizePixel = 0
    b.AutoButtonColor = true
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.TextColor3 = THEME.TXT_PRIMARY
    b.Text = text
    b.Parent = header
    addCorner(b, 6)
    return b
end

local refreshBtn = makeHeaderBtn("REFRESH", 66, 198, THEME.BTN_NEUTRAL)
local copyBtn    = makeHeaderBtn("COPY", 56, 136, THEME.BTN_ACCENT)
local minBtn     = makeHeaderBtn("-", 24, 106, THEME.BTN_NEUTRAL)
local closeBtn   = makeHeaderBtn("CLOSE", 68, 32 + 42, THEME.BTN_DANGER)
closeBtn.Position = UDim2_new(1, -76, 0.5, -11)
minBtn.Position = UDim2_new(1, -104, 0.5, -11)
copyBtn.Position = UDim2_new(1, -164, 0.5, -11)
refreshBtn.Position = UDim2_new(1, -234, 0.5, -11)

local scroll = Instance_new("ScrollingFrame")
scroll.Name = "BodyScroll"
scroll.Size = UDim2_new(1, -20, 1, -46)
scroll.Position = UDim2_fromOffset(10, 38)
scroll.BackgroundColor3 = THEME.BG_CARD
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 4
scroll.ScrollBarImageColor3 = THEME.STROKE_CYAN
scroll.CanvasSize = UDim2_fromOffset(0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = win
addCorner(scroll, 8)
addStroke(scroll, THEME.STROKE_SUB, 1)

local pad = Instance_new("UIPadding")
pad.PaddingTop = UDim_new(0, 8)
pad.PaddingBottom = UDim_new(0, 8)
pad.PaddingLeft = UDim_new(0, 10)
pad.PaddingRight = UDim_new(0, 10)
pad.Parent = scroll

local body = Instance_new("TextLabel")
body.Size = UDim2_new(1, 0, 0, 0)
body.AutomaticSize = Enum.AutomaticSize.Y
body.BackgroundTransparency = 1
body.Font = Enum.Font.Code
body.TextSize = 12
body.LineHeight = 1.15
body.TextWrapped = true
body.TextXAlignment = Enum.TextXAlignment.Left
body.TextYAlignment = Enum.TextYAlignment.Top
body.TextColor3 = THEME.TXT_PRIMARY
body.Text = currentReport
body.Parent = scroll

-- Smooth Drag Controller (Mouse + Touch)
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

local minimized = false
track(minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    scroll.Visible = not minimized
    minBtn.Text = minimized and "+" or "-"
    win.Size = UDim2_fromOffset(FULL_WIDTH, minimized and 34 or FULL_HEIGHT)
end))

track(refreshBtn.MouseButton1Click:Connect(function()
    local d = fetchProfileData()
    if type(d) == "table" then
        currentReport = buildAuditReport(d)
        body.Text = currentReport
    end
end))

track(copyBtn.MouseButton1Click:Connect(function()
    if type(_setclip) == "function" then
        local ok = pcall(_setclip, currentReport)
        copyBtn.Text = ok and "COPIED" or "ERR"
        copyBtn.BackgroundColor3 = ok and THEME.BTN_SUCCESS or THEME.BTN_DANGER
    else
        copyBtn.Text = "NO API"
    end
    task_delay(1.2, function()
        if alive and copyBtn and copyBtn.Parent then
            copyBtn.Text = "COPY"
            copyBtn.BackgroundColor3 = THEME.BTN_ACCENT
        end
    end)
end))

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
    env._AR_STATS_CLOSE = nil
end
env._AR_STATS_CLOSE = cleanup

track(closeBtn.MouseButton1Click:Connect(cleanup))

track(UserInputService.InputBegan:Connect(function(inp, gp)
    if gp then return end
    if inp.KeyCode == Enum.KeyCode.Insert then
        sg.Enabled = not sg.Enabled
    elseif inp.KeyCode == Enum.KeyCode.End then
        cleanup()
    end
end))
