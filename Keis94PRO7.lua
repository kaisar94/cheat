-- Luau, Roblox executor, client-side
-- Kaisar Farming Addon — собирает зрелые фрукты в своём саду

print("[Kaisar Farming] BOOT")

local ok, err = pcall(function()

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local TweenSvc   = game:GetService("TweenService")
local WS         = workspace
local LP         = Players.LocalPlayer
local PlayerGui  = LP:FindFirstChildOfClass("PlayerGui")
if not PlayerGui then error("PlayerGui") end

for _, o in ipairs(PlayerGui:GetChildren()) do
    if o:IsA("ScreenGui") and o.Name == "KaisarFarming" then pcall(function() o:Destroy() end) end
end

local C = {
    bg=Color3.fromRGB(10,10,15), card=Color3.fromRGB(22,22,30), card2=Color3.fromRGB(30,30,42),
    hover=Color3.fromRGB(40,40,56), accent=Color3.fromRGB(124,58,237), accent2=Color3.fromRGB(59,130,246),
    green=Color3.fromRGB(16,185,129), red=Color3.fromRGB(239,68,68), gold=Color3.fromRGB(251,191,36),
    cyan=Color3.fromRGB(34,211,238),
    text=Color3.fromRGB(228,228,231), dim=Color3.fromRGB(113,113,122),
    border=Color3.fromRGB(45,45,58), borderHi=Color3.fromRGB(80,80,100),
}

local function mk(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props) do pcall(function() o[k] = v end) end
    o.Parent = parent
    return o
end
local function round(o, r) local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 8); c.Parent = o end
local function stroke(o, col, th)
    local s = Instance.new("UIStroke"); s.Color = col or C.border; s.Thickness = th or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = o
    return s
end
local function pad(o, p)
    local pd = Instance.new("UIPadding")
    pd.PaddingTop = UDim.new(0, p); pd.PaddingBottom = UDim.new(0, p)
    pd.PaddingLeft = UDim.new(0, p); pd.PaddingRight = UDim.new(0, p); pd.Parent = o
end
local function gradient(o, c1, c2)
    local g = Instance.new("UIGradient"); g.Color = ColorSequence.new(c1, c2); g.Rotation = 90; g.Parent = o
    return g
end
local function trunc(s, n) s = tostring(s or ""); if #s > n then return s:sub(1, n-3).."..." end; return s end
local function getRoot() local c = LP.Character; if not c then return nil end; return c:FindFirstChild("HumanoidRootPart") end
local function getHum() local c = LP.Character; if not c then return nil end; return c:FindFirstChildOfClass("Humanoid") end

-- ═══════════════════════════════════════════════════════════
-- ANTI-BAN integration (если v13 запущен — использует его)
-- ═══════════════════════════════════════════════════════════
local function abWait()
    -- если v13 AntiBan доступен глобально — используем
    local env = getfenv and getfenv()
    if env and env.AntiBan and env.AntiBan.wait then
        return env.AntiBan.wait()
    end
    -- fallback
    task.wait(0.05)
end

-- ═══════════════════════════════════════════════════════════
-- FRUIT DETECTION
-- ═══════════════════════════════════════════════════════════
local Farming = {
    Found = {},
    Auto = false,
    Thread = nil,
    ScanRadius = 150,
    MyGardenOnly = true,
    RipeOnly = true,
    UsePrompt = true,
    UseClick = true,
    UseTouch = true,
    DelayBetween = 0.08,
    Keywords = {
        "apple","orange","banana","carrot","tomato","corn","pumpkin",
        "strawberry","blueberry","watermelon","pineapple","grape","cherry",
        "peach","pear","lemon","lime","mango","coconut","pepper","onion",
        "potato","cabbage","broccoli","wheat","rice","bean","melon","kiwi",
        "cucumber","raspberry","cranberry","fruit","berry","crop","harvest",
        "plant","cane","spike","magma","star","moon","sun","seed",
    },
    RipeAttrs = {"Ripe","IsRipe","Ready","Grown","Mature","Harvestable","CanHarvest","Full","Complete"},
    RipeKeywords = {"ripe","ready","mature","grown","harvest","full","grownup"},
    UnripeKeywords = {"unripe","seed","sprout","tiny","young","baby","growing","wet"},
}

local function isFruit(o)
    local ln = string.lower(o.Name)
    for _, k in ipairs(Farming.Keywords) do
        if string.find(ln, k, 1, true) then return true end
    end
    return false
end

local function getObjPos(o)
    if o:IsA("BasePart") then return o.Position end
    local p = o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart")
    return p and p.Position
end

local function checkRipe(o)
    local ln = string.lower(o.Name)
    -- явные негативы
    for _, k in ipairs(Farming.UnripeKeywords) do
        if string.find(ln, k, 1, true) then return false end
    end
    -- явные позитивы в имени
    for _, k in ipairs(Farming.RipeKeywords) do
        if string.find(ln, k, 1, true) then return true end
    end
    -- attributes
    for _, a in ipairs(Farming.RipeAttrs) do
        local ok2, v = pcall(function() return o:GetAttribute(a) end)
        if ok2 and v ~= nil then
            if type(v) == "boolean" then return v end
            if type(v) == "number" then return v >= 1 end
            if type(v) == "string" then
                local vl = string.lower(v)
                return vl == "true" or vl == "ripe" or vl == "ready" or vl == "yes" or vl == "1"
            end
        end
    end
    -- billboard с текстом
    for _, d in ipairs(o:GetDescendants()) do
        if d:IsA("BillboardGui") then
            for _, t in ipairs(d:GetDescendants()) do
                if t:IsA("TextLabel") or t:IsA("TextButton") then
                    local tl = string.lower(t.Text or "")
                    if tl:find("ripe") or tl:find("ready") or tl:find("collect") or tl:find("harvest") then return true end
                    if tl:find("seed") or tl:find("sprout") or tl:find("growing") then return false end
                end
            end
        end
    end
    -- дочерние ValueBase
    for _, d in ipairs(o:GetDescendants()) do
        if d:IsA("BoolValue") and (d.Name:lower():find("ripe") or d.Name:lower():find("ready") or d.Name:lower():find("grown")) then
            return d.Value
        end
        if (d:IsA("NumberValue") or d:IsA("IntValue")) and (d.Name:lower():find("growth") or d.Name:lower():find("stage")) then
            return d.Value >= 1
        end
    end
    -- по умолчанию — да (лучше собрать больше)
    return true
end

local function isMyGarden(o, myPos, radius)
    -- 1. есть ли в предках имя игрока
    local anc = o
    while anc and anc ~= WS do
        local al = string.lower(anc.Name)
        if string.find(al, string.lower(LP.Name), 1, true) then return true end
        if string.find(al, string.lower(LP.DisplayName), 1, true) then return true end
        anc = anc.Parent
    end
    -- 2. есть ли в предках "plot"/"base"/"garden" — потенциально моё
    anc = o
    while anc and anc ~= WS do
        local al = string.lower(anc.Name)
        if string.find(al, "plot", 1, true) or string.find(al, "base", 1, true) or string.find(al, "garden", 1, true) then
            local op = getObjPos(o)
            if op and myPos and (op - myPos).Magnitude <= radius then return true end
        end
        anc = anc.Parent
    end
    -- 3. просто дистанция
    local op = getObjPos(o)
    if op and myPos then return (op - myPos).Magnitude <= radius end
    return false
end

local function scanFruits()
    Farming.Found = {}
    local myRoot = getRoot()
    if not myRoot then return end
    local myPos = myRoot.Position
    local seen = {}

    for _, o in ipairs(WS:GetDescendants()) do
        if LP.Character and o:IsDescendantOf(LP.Character) then
            -- пропускаем
        elseif o:IsA("Model") or o:IsA("BasePart") or o:IsA("Tool") then
            if isFruit(o) and not seen[o] then
                local pos = getObjPos(o)
                if pos then
                    local dist = (pos - myPos).Magnitude
                    if dist <= Farming.ScanRadius then
                        local inGarden = not Farming.MyGardenOnly or isMyGarden(o, myPos, Farming.ScanRadius)
                        if inGarden then
                            local ripe = checkRipe(o)
                            if not Farming.RipeOnly or ripe then
                                seen[o] = true
                                table.insert(Farming.Found, {
                                    obj = o, pos = pos, dist = dist,
                                    name = o.Name, ripe = ripe,
                                })
                            end
                        end
                    end
                end
            end
        end
    end
    table.sort(Farming.Found, function(a,b) return a.dist < b.dist end)
    return Farming.Found
end

-- ═══════════════════════════════════════════════════════════
-- COLLECTION
-- ═══════════════════════════════════════════════════════════
local function collectOne(o)
    if not o or not o.Parent then return false end
    local picked = false

    -- 1. ProximityPrompt
    if Farming.UsePrompt then
        for _, d in ipairs(o:GetDescendants()) do
            if d:IsA("ProximityPrompt") then
                pcall(function()
                    d:InputHoldBegin()
                    if (d.HoldDuration or 0) > 0 then task.wait(d.HoldDuration) end
                    d:InputHoldEnd()
                end)
                picked = true
            end
        end
    end

    -- 2. ClickDetector
    if Farming.UseClick then
        for _, d in ipairs(o:GetDescendants()) do
            if d:IsA("ClickDetector") then
                pcall(function() fireclickdetector(d) end)
                picked = true
            end
        end
    end

    -- 3. Touch через firetouchinterest
    if Farming.UseTouch then
        local r = getRoot()
        if r then
            local part = o:IsA("BasePart") and o or (o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart"))
            if part then
                pcall(function()
                    firetouchinterest(r, part, 0)
                    task.wait(0.03)
                    firetouchinterest(r, part, 1)
                end)
                picked = true
            end
        end
    end

    return picked
end

local function tpAndCollect(entry)
    if not entry or not entry.obj or not entry.obj.Parent then return false end
    local r = getRoot(); if not r then return false end
    local pos = getObjPos(entry.obj)
    if not pos then return false end
    r.CFrame = CFrame.new(pos + Vector3.new(0, 4, 0))
    task.wait(0.05)
    return collectOne(entry.obj)
end

local function collectAllOnce()
    local eggs = scanFruits()
    if #eggs == 0 then return 0 end
    local n = 0
    task.spawn(function()
        for i, e in ipairs(eggs) do
            if e.obj and e.obj.Parent then
                abWait()
                if tpAndCollect(e) then n += 1 end
                task.wait(Farming.DelayBetween)
            end
            if i % 10 == 0 then
                pcall(function() F_StatusLabel.Text = ("Собрано %d/%d..."):format(i, #eggs) end)
            end
        end
        pcall(function() F_StatusLabel.Text = ("Собрано: %d"):format(n) end)
    end)
    return #eggs
end

local function startAuto()
    if Farming.Thread then return end
    Farming.Auto = true
    Farming.Thread = task.spawn(function()
        while Farming.Auto do
            local eggs = scanFruits()
            local picked = 0
            for _, e in ipairs(eggs) do
                if not Farming.Auto then break end
                if e.obj and e.obj.Parent then
                    abWait()
                    if tpAndCollect(e) then picked += 1 end
                    task.wait(Farming.DelayBetween)
                end
            end
            if picked > 0 then
                pcall(function() F_StatusLabel.Text = ("Цикл: собрано %d"):format(picked) end)
            else
                pcall(function() F_StatusLabel.Text = "Цикл: пусто — ждём..." end)
            end
            task.wait(1)
        end
    end)
end

local function stopAuto()
    Farming.Auto = false
    if Farming.Thread then pcall(task.cancel, Farming.Thread); Farming.Thread = nil end
    pcall(function() F_StatusLabel.Text = "Auto STOPPED" end)
end

-- ═══════════════════════════════════════════════════════════
-- UI
-- ═══════════════════════════════════════════════════════════
local gui = Instance.new("ScreenGui")
gui.Name = "KaisarFarming"
gui.ResetOnSpawn = false
gui.DisplayOrder = 101
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
gui.Parent = PlayerGui

local win = mk("Frame", {
    Size = UDim2.new(0, 340, 0, 540),
    Position = UDim2.new(0, 20, 0.5, -270),
    BackgroundColor3 = C.bg, BorderSizePixel = 0,
    Active = true, ClipsDescendants = true, ZIndex = 1,
}, gui)
round(win, 12); stroke(win, C.green, 1)

local header = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = C.card, BorderSizePixel = 0, ZIndex = 2,
}, win)
round(header, 12)
local headerInner = mk("Frame", {
    Size = UDim2.new(1, 0, 1, -12), BackgroundTransparency = 1, ZIndex = 2,
}, header)

mk("TextLabel", {
    Size = UDim2.new(0, 200, 1, 0), Position = UDim2.new(0, 12, 0, 0),
    BackgroundTransparency = 1, Text = "🌾 Kaisar Farming",
    TextColor3 = C.green, Font = Enum.Font.GothamBold, TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
}, headerInner)

local closeBtn = mk("TextButton", {
    Size = UDim2.new(0, 26, 0, 26), Position = UDim2.new(1, -32, 0.5, -13),
    BackgroundColor3 = C.red, BorderSizePixel = 0, Text = "X",
    TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 14,
    AutoButtonColor = false, Active = true, ZIndex = 3,
}, headerInner)
round(closeBtn, 6)
closeBtn.MouseButton1Click:Connect(function()
    stopAuto()
    gui:Destroy()
end)

do
    local drag, ds, sp = false, nil, nil
    header.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            drag = true; ds = i.Position; sp = win.Position
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end
    end)
    UIS.InputChanged:Connect(function(i)
        if drag and i.UserInputType == Enum.UserInputType.MouseMovement then
            local d = i.Position - ds
            win.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
        end
    end)
end

local content = mk("ScrollingFrame", {
    Size = UDim2.new(1, -12, 1, -50), Position = UDim2.new(0, 6, 0, 44),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ScrollBarThickness = 4, ScrollBarImageColor3 = C.green, ZIndex = 2,
}, win)
pcall(function() content.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }, content)

local function section(text, order)
    local f = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 3,
    }, content)
    round(f, 5); stroke(f, C.border, 1)
    mk("TextLabel", {
        Size = UDim2.new(1, -12, 1, 0), Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1, Text = text, TextColor3 = C.green,
        Font = Enum.Font.GothamBold, TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4,
    }, f)
end

local function button(label, color, cb, order)
    local b = mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.card2,
        BorderSizePixel = 0, Text = label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 11,
        AutoButtonColor = false, Active = true, LayoutOrder = order or 0, ZIndex = 3,
    }, content)
    round(b, 6); stroke(b, C.border, 1)
    if color then
        local g = mk("Frame", {
            Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = color,
            BackgroundTransparency = 0.65, BorderSizePixel = 0, ZIndex = 2,
        }, b)
        round(g, 6); gradient(g, color, C.accent2)
        b.TextColor3 = Color3.new(1,1,1)
    end
    b.MouseEnter:Connect(function()
        TweenSvc:Create(b, TweenInfo.new(0.15), {BackgroundColor3 = C.hover}):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenSvc:Create(b, TweenInfo.new(0.15), {BackgroundColor3 = C.card2}):Play()
    end)
    b.MouseButton1Click:Connect(function() pcall(cb) end)
    return b
end

local function toggle(label, init, cb, order)
    local f = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 3,
    }, content)
    round(f, 6); stroke(f, C.border, 1)
    mk("TextLabel", {
        Size = UDim2.new(1, -50, 1, 0), Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4,
    }, f)
    local track = mk("Frame", {
        Size = UDim2.new(0, 34, 0, 16), Position = UDim2.new(1, -42, 0.5, -8),
        BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 4,
    }, f)
    round(track, 8); local trSt = stroke(track, C.border, 1)
    local knob = mk("Frame", {
        Size = UDim2.new(0, 10, 0, 10), Position = UDim2.new(0, 3, 0.5, -5),
        BackgroundColor3 = C.dim, BorderSizePixel = 0, ZIndex = 5,
    }, track)
    round(knob, 5)
    local click = mk("TextButton", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "",
        Active = true, ZIndex = 6,
    }, f)
    local st = { Value = init or false }
    local function refresh()
        if st.Value then
            track.BackgroundColor3 = C.green; trSt.Color = C.green
            knob.Position = UDim2.new(1, -13, 0.5, -5); knob.BackgroundColor3 = Color3.new(1,1,1)
        else
            track.BackgroundColor3 = C.card2; trSt.Color = C.border
            knob.Position = UDim2.new(0, 3, 0.5, -5); knob.BackgroundColor3 = C.dim
        end
    end
    refresh()
    click.MouseButton1Click:Connect(function()
        st.Value = not st.Value; refresh(); pcall(cb, st.Value)
    end)
    return st
end

local function slider(label, minv, maxv, def, cb, order)
    local f = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 3,
    }, content)
    round(f, 6); stroke(f, C.border, 1)
    mk("TextLabel", {
        Size = UDim2.new(1, -60, 0, 12), Position = UDim2.new(0, 10, 0, 3),
        BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4,
    }, f)
    local vlbl = mk("TextLabel", {
        Size = UDim2.new(0, 50, 0, 12), Position = UDim2.new(1, -58, 0, 3),
        BackgroundTransparency = 1, Text = string.format("%.0f", def), TextColor3 = C.green,
        Font = Enum.Font.GothamBold, TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 4,
    }, f)
    local track = mk("Frame", {
        Size = UDim2.new(1, -20, 0, 4), Position = UDim2.new(0, 10, 0, 24),
        BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 4,
    }, f)
    round(track, 2)
    local fill = mk("Frame", {
        Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.green,
        BorderSizePixel = 0, ZIndex = 5,
    }, track)
    round(fill, 2)
    local knob = mk("Frame", {
        Size = UDim2.new(0, 10, 0, 10), Position = UDim2.new(0, -5, 0.5, -5),
        BackgroundColor3 = Color3.new(1,1,1), BorderSizePixel = 0, ZIndex = 6,
    }, track)
    round(knob, 5)
    local db = mk("TextButton", {
        Size = UDim2.new(1, 14, 1, 16), Position = UDim2.new(0, -7, 0, -6),
        BackgroundTransparency = 1, Text = "", Active = true, ZIndex = 7,
    }, track)
    local st = { Value = def }
    local function setX(x)
        local pct = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        local val = minv + (maxv - minv) * pct
        st.Value = val
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, -5, 0.5, -5)
        vlbl.Text = string.format("%.0f", val)
        pcall(cb, val)
    end
    do
        local pct = (def - minv) / (maxv - minv)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, -5, 0.5, -5)
    end
    local dragging = false
    db.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true; setX(i.Position.X) end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then setX(i.Position.X) end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    return st
end

-- ═══ BUILD UI ═══
section("Настройки сканера", 1)
toggle("Только мой сад", true, function(on) Farming.MyGardenOnly = on end, 2)
toggle("Только зрелые", true, function(on) Farming.RipeOnly = on end, 3)
slider("Радиус (м)", 30, 500, 150, function(v) Farming.ScanRadius = v end, 4)

section("Методы сбора", 5)
toggle("ProximityPrompt (E)", true, function(on) Farming.UsePrompt = on end, 6)
toggle("ClickDetector", true, function(on) Farming.UseClick = on end, 7)
toggle("Touch (касание)", true, function(on) Farming.UseTouch = on end, 8)

section("Производительность", 9)
slider("Задержка x100 (сек)", 2, 50, 8, function(v) Farming.DelayBetween = v/100 end, 10)

section("Действия", 11)
local F_StatusLabel
F_StatusLabel = mk("TextLabel", {
    Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = C.card,
    BorderSizePixel = 0, Text = "Готов", TextColor3 = C.dim,
    Font = Enum.Font.Code, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
    LayoutOrder = 12, ZIndex = 3,
}, content)
round(F_StatusLabel, 5); stroke(F_StatusLabel, C.border, 1); pad(F_StatusLabel, 5)

button("🔍 Сканировать", C.accent, function()
    local eggs = scanFruits()
    F_StatusLabel.Text = ("Найдено фруктов: %d"):format(#eggs)
    F_StatusLabel.TextColor3 = #eggs > 0 and C.green or C.gold
end, 13)

button("🌾 Собрать всё сейчас (TP-цикл)", C.green, function()
    local n = collectAllOnce()
    if n == 0 then
        F_StatusLabel.Text = "Пусто"
        F_StatusLabel.TextColor3 = C.gold
    else
        F_StatusLabel.Text = ("Старт сбора: %d"):format(n)
        F_StatusLabel.TextColor3 = C.cyan
    end
end, 14)

local autoToggle
autoToggle = toggle("🔄 AUTO-COLLECT (цикл)", false, function(on)
    if on then
        startAuto()
        F_StatusLabel.Text = "Auto ON — собираю..."
        F_StatusLabel.TextColor3 = C.green
    else
        stopAuto()
        F_StatusLabel.Text = "Auto OFF"
        F_StatusLabel.TextColor3 = C.red
    end
end, 15)

section("Статистика", 16)
local F_StatsLabel = mk("TextLabel", {
    Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.card,
    BorderSizePixel = 0, Text = "", TextColor3 = C.text,
    Font = Enum.Font.Code, TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = true, LayoutOrder = 17, ZIndex = 3,
}, content)
round(F_StatsLabel, 5); stroke(F_StatsLabel, C.border, 1); pad(F_StatsLabel, 5)

task.spawn(function()
    while F_StatsLabel and F_StatsLabel.Parent do
        local ripe = 0
        local unripe = 0
        for _, e in ipairs(Farming.Found) do
            if e.ripe then ripe += 1 else unripe += 1 end
        end
        pcall(function()
            F_StatsLabel.Text = ("Всего в кэше: %d\nЗрелых: %d\nНезрелых: %d"):format(#Farming.Found, ripe, unripe)
        end)
        task.wait(1.5)
    end
end)

-- ═══ Init ═══
task.delay(0.3, function()
    pcall(function()
        local n = #scanFruits()
        F_StatusLabel.Text = ("Автоскан: %d фруктов"):format(n)
        F_StatusLabel.TextColor3 = n > 0 and C.green or C.dim
    end)
end)

print("[Kaisar Farming] BOOT OK")

end)

if ok then
    print("[Kaisar Farming] COMPLETE — панель 'Farming' слева")
else
    warn("[Kaisar Farming] FATAL: "..tostring(err))
    if debug and debug.traceback then warn(debug.traceback()) end
end
