-- Luau, Roblox executor, client-side
-- Kaisar Panel v11 — Steal Eggs from world, auto-pickup, anti-void, auto-respawn

print("[Kaisar] BOOT START")

local ok, err = pcall(function()

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local TweenSvc   = game:GetService("TweenService")
local RS         = game:GetService("ReplicatedStorage")
local WS         = workspace
local LP         = Players.LocalPlayer
local PlayerGui  = LP:FindFirstChildOfClass("PlayerGui")
local Mouse      = LP:GetMouse()

if not PlayerGui then error("PlayerGui not found") end

for _, old in ipairs(PlayerGui:GetChildren()) do
    if old:IsA("ScreenGui") and old.Name == "KaisarPanel" then
        pcall(function() old:Destroy() end)
    end
end

local C = {
    bg=Color3.fromRGB(10,10,15), card=Color3.fromRGB(22,22,30), card2=Color3.fromRGB(30,30,42),
    hover=Color3.fromRGB(40,40,56), accent=Color3.fromRGB(124,58,237), accent2=Color3.fromRGB(59,130,246),
    green=Color3.fromRGB(16,185,129), red=Color3.fromRGB(239,68,68), gold=Color3.fromRGB(251,191,36),
    cyan=Color3.fromRGB(34,211,238), pink=Color3.fromRGB(236,72,153), orange=Color3.fromRGB(249,115,22),
    text=Color3.fromRGB(228,228,231), dim=Color3.fromRGB(113,113,122),
    border=Color3.fromRGB(45,45,58), borderHi=Color3.fromRGB(80,80,100),
}

local function mk(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props) do pcall(function() o[k] = v end) end
    o.Parent = parent
    return o
end
local function round(o, r)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 8); c.Parent = o
end
local function stroke(o, col, th)
    local s = Instance.new("UIStroke")
    s.Color = col or C.border; s.Thickness = th or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = o
    return s
end
local function pad(o, p)
    local pd = Instance.new("UIPadding")
    pd.PaddingTop = UDim.new(0, p); pd.PaddingBottom = UDim.new(0, p)
    pd.PaddingLeft = UDim.new(0, p); pd.PaddingRight = UDim.new(0, p)
    pd.Parent = o
end
local function gradient(o, c1, c2, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(c1, c2); g.Rotation = rot or 90; g.Parent = o
    return g
end
local function safeTruncate(s, n)
    s = tostring(s or "")
    if #s > n then return s:sub(1, n-3).."..." end
    return s
end
local function getHum(plr)
    plr = plr or LP
    local c = plr.Character; if not c then return nil end
    return c:FindFirstChildOfClass("Humanoid")
end
local function getRoot(plr)
    plr = plr or LP
    local c = plr.Character; if not c then return nil end
    return c:FindFirstChild("HumanoidRootPart")
end
local function getHeldTool()
    local c = LP.Character; if not c then return nil end
    for _, o in ipairs(c:GetChildren()) do
        if o:IsA("Tool") then return o end
    end
end
local function getBackpack() return LP:FindFirstChildOfClass("Backpack") end

-- ═════════ GUI ═════════
local gui = Instance.new("ScreenGui")
gui.Name = "KaisarPanel"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
gui.Parent = PlayerGui

local win = mk("Frame", {
    Size = UDim2.new(0, 840, 0, 680), Position = UDim2.new(0.5, -420, 0.5, -340),
    BackgroundColor3 = C.bg, BorderSizePixel = 0,
    Active = true, ClipsDescendants = true, ZIndex = 1,
}, gui)
round(win, 14); stroke(win, C.border, 1)

local header = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1,
    BorderSizePixel = 0, ZIndex = 2,
}, win)

local logo = mk("Frame", {
    Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(0, 16, 0, 12),
    BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 3,
}, header)
round(logo, 8); gradient(logo, C.accent, C.accent2, 135)
mk("TextLabel", {
    Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
    Text = "K", TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBlack, TextSize = 15, ZIndex = 4,
}, logo)

mk("TextLabel", {
    Size = UDim2.new(0, 400, 0, 28), Position = UDim2.new(0, 56, 0, 12),
    BackgroundTransparency = 1, Text = "Kaisar Panel v11",
    TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 17,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
}, header)

mk("TextLabel", {
    Size = UDim2.new(0, 500, 0, 14), Position = UDim2.new(0, 56, 0, 32),
    BackgroundTransparency = 1, Text = "steal eggs · combat · esp · players · dupe · data",
    TextColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
}, header)

local function headerBtn(txt, xOff, hov)
    local b = mk("TextButton", {
        Size = UDim2.new(0, 30, 0, 30), Position = UDim2.new(1, xOff, 0, 11),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
        Text = txt, TextColor3 = C.dim, Font = Enum.Font.GothamBold, TextSize = 16,
        AutoButtonColor = false, Active = true, ZIndex = 3,
    }, header)
    round(b, 8); stroke(b, C.border, 1)
    b.MouseEnter:Connect(function()
        TweenSvc:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = hov or C.hover, TextColor3 = Color3.new(1,1,1) }):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenSvc:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = C.card, TextColor3 = C.dim }):Play()
    end)
    return b
end

local closeBtn = headerBtn("X", -42, C.red)
local minBtn = headerBtn("-", -80, C.accent)
local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    TweenSvc:Create(win, TweenInfo.new(0.25), {
        Size = minimized and UDim2.new(0, 840, 0, 52) or UDim2.new(0, 840, 0, 680)
    }):Play()
    minBtn.Text = minimized and "O" or "-"
end)
closeBtn.MouseButton1Click:Connect(function()
    pcall(function() if ESP and ESP.clear then ESP.clear() end end)
    pcall(function() if ItemESP then for _, hl in pairs(ItemESP.highlights or {}) do hl:Destroy() end end end)
    gui:Destroy()
end)

do
    local drag, ds, sp = false, nil, nil
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            drag = true; ds = input.Position; sp = win.Position
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end
    end)
    UIS.InputChanged:Connect(function(input)
        if drag and input.UserInputType == Enum.UserInputType.MouseMovement then
            local d = input.Position - ds
            win.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
        end
    end)
end

local sidebar = mk("Frame", {
    Size = UDim2.new(0, 150, 1, -68), Position = UDim2.new(0, 12, 0, 60),
    BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2,
}, win)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, sidebar)

local content = mk("Frame", {
    Size = UDim2.new(1, -180, 1, -68), Position = UDim2.new(0, 168, 0, 60),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    ClipsDescendants = true, ZIndex = 2,
}, win)

local Tabs, TabBtns = {}, {}
local function addTab(name, icon, order)
    local btn = mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.card,
        BackgroundTransparency = 0.3, BorderSizePixel = 0,
        Text = "", AutoButtonColor = false, Active = true,
        LayoutOrder = order, ZIndex = 3,
    }, sidebar)
    round(btn, 6); local st = stroke(btn, C.border, 1)
    mk("TextLabel", {
        Size = UDim2.new(0, 24, 1, 0), Position = UDim2.new(0, 6, 0, 0),
        BackgroundTransparency = 1, Text = icon, TextColor3 = C.text,
        Font = Enum.Font.GothamBold, TextSize = 12, ZIndex = 4,
    }, btn)
    local lbl = mk("TextLabel", {
        Size = UDim2.new(1, -36, 1, 0), Position = UDim2.new(0, 34, 0, 0),
        BackgroundTransparency = 1, Text = name, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4,
    }, btn)
    local ind = mk("Frame", {
        Size = UDim2.new(0, 3, 0.6, 0), Position = UDim2.new(0, 0, 0.2, 0),
        BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 4, Visible = false,
    }, btn)
    round(ind, 2)
    TabBtns[name] = { btn = btn, lbl = lbl, ind = ind, stroke = st }
    btn.MouseButton1Click:Connect(function()
        for n, f in pairs(Tabs) do f.Visible = (n == name) end
        for n, d in pairs(TabBtns) do
            local act = (n == name)
            d.btn.BackgroundColor3 = act and C.card2 or C.card
            d.btn.BackgroundTransparency = act and 0 or 0.3
            d.stroke.Color = act and C.borderHi or C.border
            d.lbl.TextColor3 = act and Color3.new(1,1,1) or C.text
            d.ind.Visible = act
        end
    end)
    local scroll = mk("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1, BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ScrollBarThickness = 4, ScrollBarImageColor3 = C.accent,
        Visible = false, ZIndex = 3,
    }, content)
    pcall(function() scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
    mk("UIPadding", { PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, scroll)
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5) }, scroll)
    Tabs[name] = scroll
    return scroll
end

local function section(parent, text, order)
    local f = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 4,
    }, parent)
    round(f, 6); stroke(f, C.border, 1)
    mk("Frame", {
        Size = UDim2.new(0, 3, 0, 14), Position = UDim2.new(0, 10, 0, 7),
        BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 5,
    }, f)
    mk("TextLabel", {
        Size = UDim2.new(1, -24, 1, 0), Position = UDim2.new(0, 18, 0, 0),
        BackgroundTransparency = 1, Text = text, TextColor3 = C.text,
        Font = Enum.Font.GothamBold, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, f)
end

local function toggle(parent, label, initial, cb, order)
    local card = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 4,
    }, parent)
    round(card, 6); stroke(card, C.border, 1)
    mk("TextLabel", {
        Size = UDim2.new(1, -90, 1, 0), Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, card)
    local track = mk("Frame", {
        Size = UDim2.new(0, 40, 0, 20), Position = UDim2.new(1, -50, 0.5, -10),
        BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 5,
    }, card)
    round(track, 10); local trSt = stroke(track, C.border, 1)
    local knob = mk("Frame", {
        Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new(0, 3, 0.5, -7),
        BackgroundColor3 = C.dim, BorderSizePixel = 0, ZIndex = 6,
    }, track)
    round(knob, 7)
    local click = mk("TextButton", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "",
        Active = true, ZIndex = 7,
    }, card)
    local st = { Value = initial or false }
    local function refresh()
        if st.Value then
            track.BackgroundColor3 = C.green; trSt.Color = C.green
            knob.Position = UDim2.new(1, -17, 0.5, -7); knob.BackgroundColor3 = Color3.new(1,1,1)
        else
            track.BackgroundColor3 = C.card2; trSt.Color = C.border
            knob.Position = UDim2.new(0, 3, 0.5, -7); knob.BackgroundColor3 = C.dim
        end
    end
    refresh()
    click.MouseButton1Click:Connect(function()
        st.Value = not st.Value; refresh(); pcall(cb, st.Value)
    end)
    return st
end

local function slider(parent, label, minv, maxv, def, cb, order)
    local card = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 4,
    }, parent)
    round(card, 6); stroke(card, C.border, 1)
    mk("TextLabel", {
        Size = UDim2.new(1, -80, 0, 14), Position = UDim2.new(0, 12, 0, 4),
        BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, card)
    local vlbl = mk("TextLabel", {
        Size = UDim2.new(0, 60, 0, 14), Position = UDim2.new(1, -72, 0, 4),
        BackgroundTransparency = 1, Text = string.format("%.0f", def),
        TextColor3 = C.accent, Font = Enum.Font.GothamBold, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 5,
    }, card)
    local track = mk("Frame", {
        Size = UDim2.new(1, -24, 0, 5), Position = UDim2.new(0, 12, 0, 30),
        BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 5,
    }, card)
    round(track, 2)
    local fill = mk("Frame", {
        Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.accent,
        BorderSizePixel = 0, ZIndex = 6,
    }, track)
    round(fill, 2); gradient(fill, C.accent, C.accent2, 0)
    local knob = mk("Frame", {
        Size = UDim2.new(0, 12, 0, 12), Position = UDim2.new(0, -6, 0.5, -6),
        BackgroundColor3 = Color3.new(1,1,1), BorderSizePixel = 0, ZIndex = 7,
    }, track)
    round(knob, 6)
    local db = mk("TextButton", {
        Size = UDim2.new(1, 16, 1, 20), Position = UDim2.new(0, -8, 0, -7),
        BackgroundTransparency = 1, Text = "", Active = true, ZIndex = 8,
    }, track)
    local st = { Value = def }
    local function setX(x)
        local pct = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        local val = minv + (maxv - minv) * pct
        st.Value = val
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, -6, 0.5, -6)
        vlbl.Text = string.format("%.0f", val)
        pcall(cb, val)
    end
    do
        local pct = (def - minv) / (maxv - minv)
        fill.Size = UDim2.new(pct, 0, 1, 0); knob.Position = UDim2.new(pct, -6, 0.5, -6)
    end
    local drag = false
    db.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = true; setX(i.Position.X) end
    end)
    UIS.InputChanged:Connect(function(i)
        if drag and i.UserInputType == Enum.UserInputType.MouseMovement then setX(i.Position.X) end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end
    end)
    return st
end

local function button(parent, label, color, cb, order)
    local b = mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.card2,
        BorderSizePixel = 0, Text = label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 11,
        AutoButtonColor = false, Active = true,
        LayoutOrder = order or 0, ZIndex = 5,
    }, parent)
    round(b, 6); stroke(b, C.border, 1)
    if color then
        local g = mk("Frame", {
            Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = color,
            BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 4,
        }, b)
        round(g, 6); gradient(g, color, C.accent2, 0)
        b.TextColor3 = Color3.new(1,1,1)
    end
    b.MouseEnter:Connect(function()
        TweenSvc:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = C.hover }):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenSvc:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = C.card2 }):Play()
    end)
    b.MouseButton1Click:Connect(function() pcall(cb) end)
    return b
end

local function inputField(parent, placeholder, initial, cb, order)
    local f = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 4,
    }, parent)
    round(f, 6); stroke(f, C.border, 1)
    local tb = mk("TextBox", {
        Size = UDim2.new(1, -12, 1, -4), Position = UDim2.new(0, 6, 0, 2),
        BackgroundColor3 = C.card2, BorderSizePixel = 0,
        Text = initial or "", PlaceholderText = placeholder or "",
        PlaceholderColor3 = C.dim, TextColor3 = C.text,
        Font = Enum.Font.Code, TextSize = 10,
        ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, f)
    round(tb, 4); pad(tb, 3)
    local st = { Value = initial or "" }
    tb.FocusLost:Connect(function()
        st.Value = tb.Text; pcall(cb, tb.Text)
    end)
    return st
end

local notifHost = mk("Frame", {
    Size = UDim2.new(0, 280, 0, 100), Position = UDim2.new(1, -300, 0, 60),
    BackgroundTransparency = 1, ZIndex = 20,
}, gui)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, notifHost)

local function notify(text, color)
    local card = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = C.card2,
        BorderSizePixel = 0, ZIndex = 21,
    }, notifHost)
    round(card, 6); stroke(card, color or C.accent, 1, 0.3)
    mk("TextLabel", {
        Size = UDim2.new(1, -16, 1, 0), Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1, Text = text, TextColor3 = C.text,
        Font = Enum.Font.GothamMedium, TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, ZIndex = 22,
    }, card)
    task.delay(3, function() if card then card:Destroy() end end)
end

print("[Kaisar] STEP: UI built")

-- ═════════ STEAL EGGS ═════════
local StealState = {
    Found = {},
    Rows = {},
    Auto = false,
    AutoThread = nil,
    Range = 500,
    Keywords = {"egg","pet","monster","animal","creature","dragon","unicorn",
               "phoenix","slime","cat","dog","bird","fish","beast","mob","chick"},
}

local function isEggObj(inst)
    local ln = string.lower(inst.Name)
    for _, k in ipairs(StealState.Keywords) do
        if string.find(ln, k, 1, true) then return true end
    end
    return false
end

local function getDistance(pos)
    local r = getRoot(); if not r then return math.huge end
    return (r.Position - pos).Magnitude
end

local function scanWorldEggs()
    StealState.Found = {}
    local myRoot = getRoot()
    if not myRoot then return end
    
    for _, obj in ipairs(WS:GetDescendants()) do
        -- Пропускаем своего персонажа и его содержимое
        if LP.Character and not obj:IsDescendantOf(LP.Character) then
            if obj:IsA("Model") or obj:IsA("Tool") or obj:IsA("Part") or obj:IsA("MeshPart") then
                if isEggObj(obj) then
                    local pos
                    if obj:IsA("BasePart") then pos = obj.Position
                    else
                        local prim = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
                        if prim then pos = prim.Position end
                    end
                    if pos then
                        -- Пропускаем то что уже в инвентаре
                        local inBackpack = false
                        local bp = getBackpack()
                        if bp and bp:FindFirstChild(obj.Name) then inBackpack = true end
                        
                        if not inBackpack then
                            table.insert(StealState.Found, {
                                obj = obj, pos = pos,
                                dist = getDistance(pos),
                                name = obj.Name,
                                class = obj.ClassName,
                            })
                        end
                    end
                end
            end
        end
    end
    
    table.sort(StealState.Found, function(a, b) return a.dist < b.dist end)
    return StealState.Found
end

-- Попытка подобрать объект
local function tryPickup(obj)
    if not obj or not obj.Parent then return false end
    
    -- 1. ProximityPrompt
    local picked = false
    for _, desc in ipairs(obj:GetDescendants()) do
        if desc:IsA("ProximityPrompt") then
            pcall(function()
                desc:InputHoldBegin()
                task.wait(desc.HoldDuration or 0.1)
                desc:InputHoldEnd()
            end)
            picked = true
        end
    end
    
    -- 2. Fire touch
    local myRoot = getRoot()
    if myRoot then
        local target
        if obj:IsA("BasePart") then target = obj
        else
            target = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
        end
        if target then
            pcall(function()
                firetouchinterest(myRoot, target, 0)
                task.wait(0.05)
                firetouchinterest(myRoot, target, 1)
            end)
            picked = true
        end
    end
    
    -- 3. ClickDetector
    for _, desc in ipairs(obj:GetDescendants()) do
        if desc:IsA("ClickDetector") then
            pcall(function()
                fireclickdetector(desc)
            end)
            picked = true
        end
    end
    
    return picked
end

-- TP к объекту
local function tpToObject(obj)
    if not obj or not obj.Parent then return end
    local myRoot = getRoot()
    if not myRoot then return end
    local pos
    if obj:IsA("BasePart") then pos = obj.Position
    else
        local prim = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
        if prim then pos = prim.Position end
    end
    if pos then
        myRoot.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
    end
end

-- Auto Steal loop
local function startAutoSteal()
    if StealState.AutoThread then return end
    StealState.Auto = true
    StealState.AutoThread = task.spawn(function()
        while StealState.Auto do
            local eggs = scanWorldEggs()
            local target = nil
            for _, e in ipairs(eggs) do
                if e.dist <= StealState.Range and e.obj and e.obj.Parent then
                    target = e
                    break
                end
            end
            
            if target then
                tpToObject(target.obj)
                task.wait(0.15)
                tryPickup(target.obj)
                task.wait(0.2)
            else
                task.wait(1)
            end
        end
    end)
end

local function stopAutoSteal()
    StealState.Auto = false
    if StealState.AutoThread then
        pcall(task.cancel, StealState.AutoThread)
        StealState.AutoThread = nil
    end
end

-- ═════════ ESP ═════════
local ESP = { active = false, highlights = {} }
local function clearESP()
    for _, hl in pairs(ESP.highlights) do pcall(function() hl:Destroy() end) end
    ESP.highlights = {}
end
local function createESP(plr)
    if plr == LP then return end
    if not plr.Character then return end
    if ESP.highlights[plr] then return end
    local hl = Instance.new("Highlight")
    hl.FillColor = Color3.fromRGB(255, 60, 60)
    hl.FillTransparency = 0.5
    hl.OutlineColor = Color3.fromRGB(255, 0, 0)
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = plr.Character
    ESP.highlights[plr] = hl
end
local function setESP(on)
    ESP.active = on
    if not on then clearESP(); return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            if p.Character then createESP(p) end
            p.CharacterAdded:Connect(function() task.wait(0.5); if ESP.active then createESP(p) end end)
        end
    end
    notify("ESP ON", C.green)
end

local ItemESP = { active = false, highlights = {}, keywords = {"egg","pet","tool","monster","item","cash","coin"} }
local function setItemESP(on)
    ItemESP.active = on
    if not on then
        for _, hl in pairs(ItemESP.highlights) do pcall(function() hl:Destroy() end) end
        ItemESP.highlights = {}
        return
    end
    task.spawn(function()
        while ItemESP.active do
            for _, root in ipairs({workspace, RS}) do
                local ok2, desc = pcall(function() return root:GetDescendants() end)
                if ok2 and desc then
                    for _, obj in ipairs(desc) do
                        if (obj:IsA("Tool") or obj:IsA("Model") or obj:IsA("BasePart")) 
                           and not ItemESP.highlights[obj] then
                            local ln = string.lower(obj.Name)
                            local match = false
                            for _, k in ipairs(ItemESP.keywords) do
                                if string.find(ln, k, 1, true) then match = true; break end
                            end
                            if match then
                                local hl = Instance.new("Highlight")
                                hl.FillColor = C.gold
                                hl.OutlineColor = Color3.fromRGB(200, 150, 0)
                                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                                hl.Parent = obj
                                ItemESP.highlights[obj] = hl
                            end
                        end
                    end
                end
            end
            task.wait(2)
        end
    end)
    notify("Item ESP ON", C.gold)
end

-- ═════════ Aimbot / Combat ═════════
local Aimbot = { active = false, fov = 200, smooth = 0.2, part = "Head", conn = nil }
local function getClosest()
    local closest, dist = nil, Aimbot.fov
    local cam = WS.CurrentCamera
    local center = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local target = p.Character:FindFirstChild(Aimbot.part) or p.Character:FindFirstChild("HumanoidRootPart")
            if target then
                local screen, onScreen = cam:WorldToViewportPoint(target.Position)
                if onScreen then
                    local d = (Vector2.new(screen.X, screen.Y) - center).Magnitude
                    if d < dist then closest = target; dist = d end
                end
            end
        end
    end
    return closest
end
local function setAimbot(on)
    Aimbot.active = on
    if Aimbot.conn then Aimbot.conn:Disconnect(); Aimbot.conn = nil end
    if not on then notify("Aimbot OFF", C.red); return end
    Aimbot.conn = RunService.RenderStepped:Connect(function()
        if not Aimbot.active then return end
        local target = getClosest()
        if target then
            local cam = WS.CurrentCamera
            cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, target.Position), Aimbot.smooth)
        end
    end)
    notify("Aimbot ON", C.green)
end

local KillAura = { active = false, range = 20, delay = 0.1 }
local function setKillAura(on)
    KillAura.active = on
    if not on then notify("Kill Aura OFF", C.red); return end
    task.spawn(function()
        while KillAura.active do
            local myRoot = getRoot()
            if myRoot then
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LP and p.Character then
                        local tRoot = p.Character:FindFirstChild("HumanoidRootPart")
                        if tRoot and (tRoot.Position - myRoot.Position).Magnitude <= KillAura.range then
                            pcall(function()
                                firetouchinterest(myRoot, tRoot, 0)
                                task.wait(0.001)
                                firetouchinterest(myRoot, tRoot, 1)
                            end)
                            local tool = getHeldTool()
                            if tool then pcall(function() tool:Activate() end) end
                        end
                    end
                end
            end
            task.wait(KillAura.delay)
        end
    end)
    notify("Kill Aura ON", C.red)
end

-- ═════════ Extra Exploits ═════════
local Extra = {
    AntiVoid = false, AntiVoidConn = nil,
    AutoRespawn = false, AutoRespawnConn = nil,
    SpiderMan = false, SpiderManConn = nil,
    WalkWater = false, WalkWaterConn = nil,
}

local function setAntiVoid(on)
    Extra.AntiVoid = on
    if Extra.AntiVoidConn then Extra.AntiVoidConn:Disconnect(); Extra.AntiVoidConn = nil end
    if not on then return end
    Extra.AntiVoidConn = RunService.Heartbeat:Connect(function()
        local r = getRoot()
        if r and r.Position.Y < -50 then
            r.CFrame = CFrame.new(0, 50, 0)
            notify("Anti-Void: TP up", C.cyan)
        end
    end)
    notify("Anti-Void ON", C.cyan)
end

local function setAutoRespawn(on)
    Extra.AutoRespawn = on
    if Extra.AutoRespawnConn then Extra.AutoRespawnConn:Disconnect(); Extra.AutoRespawnConn = nil end
    if not on then return end
    Extra.AutoRespawnConn = RunService.Heartbeat:Connect(function()
        local hum = getHum()
        if hum and hum.Health <= 0 then
            pcall(function() hum.Health = hum.MaxHealth end)
        end
    end)
    notify("Auto-Respawn (health hack) ON", C.green)
end

local function setSpiderMan(on)
    Extra.SpiderMan = on
    if Extra.SpiderManConn then Extra.SpiderManConn:Disconnect(); Extra.SpiderManConn = nil end
    if not on then return end
    Extra.SpiderManConn = RunService.Stepped:Connect(function()
        local r = getRoot()
        local hum = getHum()
        if not r or not hum then return end
        -- raycast вперёд
        local ray = Ray.new(r.Position, r.CFrame.LookVector * 10)
        local hitPart = workspace:FindPartOnRay(ray, LP.Character)
        if hitPart then
            hum.PlatformStand = false
            local up = Instance.new("BodyVelocity")
            up.Velocity = Vector3.new(0, 30, 0)
            up.MaxForce = Vector3.new(1e6, 1e6, 1e6)
            up.Parent = r
            task.delay(0.05, function() pcall(function() up:Destroy() end) end)
        end
    end)
    notify("Spider-Man ON (стены)", C.pink)
end

local function setWalkWater(on)
    Extra.WalkWater = on
    if Extra.WalkWaterConn then Extra.WalkWaterConn:Disconnect(); Extra.WalkWaterConn = nil end
    if not on then return end
    Extra.WalkWaterConn = RunService.Heartbeat:Connect(function()
        local c = LP.Character
        if not c then return end
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then
                pcall(function() p.CustomPhysicalProperties = PhysicalProperties.new(0.001, 0.3, 0.5, 1, 1) end)
            end
        end
    end)
    notify("Walk on Water ON", C.cyan)
end

-- ═════════ Player Actions ═════════
local function findPlayer(name)
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name:lower() == name:lower() then return p end
    end
end
local function tpToPlayer(name)
    local p = findPlayer(name)
    if not p or not p.Character then notify("Не найден", C.gold); return end
    local tr = p.Character:FindFirstChild("HumanoidRootPart")
    local r = getRoot()
    if tr and r then r.CFrame = CFrame.new(tr.Position + Vector3.new(0, 3, 0)); notify("TP -> "..p.Name, C.green) end
end
local function freezePlayer(name)
    local p = findPlayer(name)
    if not p or not p.Character then return end
    local tr = p.Character:FindFirstChild("HumanoidRootPart")
    if tr then
        tr.Anchored = true
        notify("Freeze (локально): "..p.Name, C.cyan)
        task.delay(2, function() if tr and tr.Parent then tr.Anchored = false end end)
    end
end
local function flingPlayer(name)
    local p = findPlayer(name)
    if not p or not p.Character then return end
    local tr = p.Character:FindFirstChild("HumanoidRootPart")
    if not tr then return end
    local bv = Instance.new("BodyAngularVelocity")
    bv.AngularVelocity = Vector3.new(1e5, 1e5, 1e5)
    bv.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
    bv.Parent = tr
    notify("Fling: "..p.Name, C.red)
    task.delay(3, function() pcall(function() bv:Destroy() end) end)
end
local function spectate(name)
    local p = findPlayer(name)
    if not p or not p.Character then return end
    local tr = p.Character:FindFirstChild("HumanoidRootPart") or p.Character:FindFirstChild("Head")
    if tr then WS.CurrentCamera.CameraSubject = tr; notify("Spectate: "..p.Name, C.cyan) end
end
local function stopSpectate()
    local hum = getHum()
    if hum then WS.CurrentCamera.CameraSubject = hum end
    notify("Spectate off", C.dim)
end

-- ═════════ Build Tabs ═════════
local tabSteal   = addTab("Steal Eggs", "🥚", 1)
local tabPlayers = addTab("Players", "P", 2)
local tabCombat  = addTab("Combat", "⚔", 3)
local tabVisuals = addTab("ESP", "👁", 4)
local tabMove    = addTab("Movement", "M", 5)
local tabExtra   = addTab("Extra", "+", 6)
local tabExp     = addTab("Exploits", "E", 7)
local tabDupe    = addTab("Dupe", "D", 8)
local tabData    = addTab("Data", "📊", 9)

-- ═════════ Steal Eggs Tab ═════════
section(tabSteal, "Сканер яиц в мире", 1)
local stealLabel = mk("TextLabel", {
    Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1,
    Text = "Нажми Сканировать", TextColor3 = C.dim,
    Font = Enum.Font.GothamMedium, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2, ZIndex = 5,
}, tabSteal)
pad(stealLabel, 4)

local stealScroll = mk("ScrollingFrame", {
    Size = UDim2.new(1, 0, 0, 280), BackgroundColor3 = C.card,
    BorderSizePixel = 0, CanvasSize = UDim2.new(0,0,0,0),
    ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent,
    LayoutOrder = 3, ZIndex = 4,
}, tabSteal)
round(stealScroll, 6); stroke(stealScroll, C.border, 1); pad(stealScroll, 4)
pcall(function() stealScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, stealScroll)

local function refreshStealList()
    for _, c in ipairs(stealScroll:GetChildren()) do
        if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end
    end
    stealLabel.Text = "Найдено: "..#StealState.Found
    
    for i, e in ipairs(StealState.Found) do
        if i > 100 then break end
        if e.obj and e.obj.Parent then
            local row = mk("Frame", {
                Size = UDim2.new(1, 0, 0, 26),
                BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 5,
            }, stealScroll)
            round(row, 4); stroke(row, C.border, 1)
            
            mk("TextLabel", {
                Size = UDim2.new(0, 24, 1, 0), Position = UDim2.new(0, 4, 0, 0),
                BackgroundTransparency = 1, Text = tostring(i),
                TextColor3 = C.dim, Font = Enum.Font.Code, TextSize = 9,
                TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 6,
            }, row)
            
            mk("TextLabel", {
                Size = UDim2.new(0.5, 0, 1, 0), Position = UDim2.new(0, 30, 0, 0),
                BackgroundTransparency = 1, Text = safeTruncate(e.name, 24),
                TextColor3 = C.text, Font = Enum.Font.GothamSemibold, TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
            }, row)
            
            mk("TextLabel", {
                Size = UDim2.new(0, 50, 1, 0), Position = UDim2.new(0.5, 0, 0, 0),
                BackgroundTransparency = 1, Text = string.format("%.0fm", e.dist),
                TextColor3 = e.dist < 100 and C.green or C.dim,
                Font = Enum.Font.Code, TextSize = 9,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
            }, row)
            
            local tpBtn = mk("TextButton", {
                Size = UDim2.new(0, 44, 0, 20), Position = UDim2.new(1, -140, 0.5, -10),
                BackgroundColor3 = C.accent, BorderSizePixel = 0,
                Text = "TP", TextColor3 = Color3.new(1,1,1),
                Font = Enum.Font.GothamBold, TextSize = 9,
                AutoButtonColor = false, Active = true, ZIndex = 6,
            }, row)
            round(tpBtn, 3)
            tpBtn.MouseButton1Click:Connect(function()
                pcall(function() tpToObject(e.obj) end)
            end)
            
            local grabBtn = mk("TextButton", {
                Size = UDim2.new(0, 50, 0, 20), Position = UDim2.new(1, -92, 0.5, -10),
                BackgroundColor3 = C.green, BorderSizePixel = 0,
                Text = "Grab", TextColor3 = Color3.new(1,1,1),
                Font = Enum.Font.GothamBold, TextSize = 9,
                AutoButtonColor = false, Active = true, ZIndex = 6,
            }, row)
            round(grabBtn, 3)
            grabBtn.MouseButton1Click:Connect(function()
                pcall(function() tryPickup(e.obj) end)
                notify("Grab: "..e.name, C.green)
            end)
            
            local tpGrabBtn = mk("TextButton", {
                Size = UDim2.new(0, 40, 0, 20), Position = UDim2.new(1, -40, 0.5, -10),
                BackgroundColor3 = C.orange, BorderSizePixel = 0,
                Text = "T+G", TextColor3 = Color3.new(1,1,1),
                Font = Enum.Font.GothamBold, TextSize = 9,
                AutoButtonColor = false, Active = true, ZIndex = 6,
            }, row)
            round(tpGrabBtn, 3)
            tpGrabBtn.MouseButton1Click:Connect(function()
                pcall(function()
                    tpToObject(e.obj)
                    task.wait(0.15)
                    tryPickup(e.obj)
                end)
            end)
        end
    end
end

button(tabSteal, "Сканировать мир", C.accent, function()
    scanWorldEggs()
    notify("Найдено: "..#StealState.Found, C.green)
    refreshStealList()
end, 4)

section(tabSteal, "Auto-Steal (цикл TP + подбор)", 5)
local stealRangeSlider = slider(tabSteal, "Range (м)", 50, 2000, 500, function(v) StealState.Range = v end, 6)
toggle(tabSteal, "AUTO STEAL (TP → Grab → next)", false, function(on)
    if on then
        scanWorldEggs()
        startAutoSteal()
        notify("Auto-Steal ON (range "..StealState.Range..")", C.green)
    else
        stopAutoSteal()
        notify("Auto-Steal OFF", C.red)
    end
end, 7)

section(tabSteal, "Быстрые действия", 8)
button(tabSteal, "TP к ближайшему яйцу", C.accent, function()
    local eggs = scanWorldEggs()
    if #eggs == 0 then notify("Пусто", C.gold); return end
    tpToObject(eggs[1].obj)
    notify("TP -> "..eggs[1].name, C.green)
end, 9)

button(tabSteal, "Grab все в радиусе 100м", C.green, function()
    local eggs = scanWorldEggs()
    local n = 0
    for _, e in ipairs(eggs) do
        if e.dist <= 100 then
            pcall(function() tryPickup(e.obj) end)
            n += 1
        end
    end
    notify("Попытка Grab: "..n, C.green)
end, 10)

button(tabSteal, "Клонировать всё найденное в Backpack", C.cyan, function()
    local bp = getBackpack()
    if not bp then return end
    local n = 0
    for _, e in ipairs(StealState.Found) do
        if e.obj and e.obj.Parent then
            local ok2, cl = pcall(function() return e.obj:Clone() end)
            if ok2 and cl then
                cl.Name = e.name.."_"..math.random(1000, 9999)
                cl.Parent = bp
                n += 1
            end
        end
    end
    notify("Склонировано: "..n, C.green)
end, 11)

-- ═════════ Players Tab ═════════
section(tabPlayers, "Список игроков", 1)
local playersLabel = mk("TextLabel", {
    Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1,
    Text = "Нажми Refresh", TextColor3 = C.dim,
    Font = Enum.Font.GothamMedium, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2, ZIndex = 5,
}, tabPlayers)
pad(playersLabel, 4)

local playersScroll = mk("ScrollingFrame", {
    Size = UDim2.new(1, 0, 0, 300), BackgroundColor3 = C.card,
    BorderSizePixel = 0, CanvasSize = UDim2.new(0,0,0,0),
    ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent,
    LayoutOrder = 3, ZIndex = 4,
}, tabPlayers)
round(playersScroll, 6); stroke(playersScroll, C.border, 1); pad(playersScroll, 4)
pcall(function() playersScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, playersScroll)

local function renderPlayers()
    for _, c in ipairs(playersScroll:GetChildren()) do
        if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end
    end
    local count = 0
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            count += 1
            local row = mk("Frame", {
                Size = UDim2.new(1, 0, 0, 52),
                BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 5,
            }, playersScroll)
            round(row, 4); stroke(row, C.border, 1)
            
            mk("TextLabel", {
                Size = UDim2.new(1, -8, 0, 18), Position = UDim2.new(0, 6, 0, 2),
                BackgroundTransparency = 1, Text = p.Name,
                TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
            }, row)
            
            local bx = 4
            local function actionBtn(label, col, cb)
                local b = mk("TextButton", {
                    Size = UDim2.new(0, 58, 0, 18), Position = UDim2.new(0, bx, 0, 24),
                    BackgroundColor3 = col, BorderSizePixel = 0,
                    Text = label, TextColor3 = Color3.new(1,1,1),
                    Font = Enum.Font.GothamBold, TextSize = 9,
                    AutoButtonColor = false, Active = true, ZIndex = 6,
                }, row)
                round(b, 3)
                b.MouseButton1Click:Connect(function() pcall(cb) end)
                bx = bx + 61
            end
            
            actionBtn("TP", C.accent, function() tpToPlayer(p.Name) end)
            actionBtn("Spec", C.cyan, function() spectate(p.Name) end)
            actionBtn("Fling", C.orange, function() flingPlayer(p.Name) end)
            actionBtn("Freeze", C.gold, function() freezePlayer(p.Name) end)
        end
    end
    playersLabel.Text = "Игроков: " .. count
end

button(tabPlayers, "Refresh", C.accent, renderPlayers, 4)
button(tabPlayers, "Stop Spectate", nil, function() stopSpectate() end, 5)

section(tabPlayers, "По нику", 6)
local pNameInput = inputField(tabPlayers, "Ник", "", function() end, 7)
button(tabPlayers, "TP", C.accent, function() tpToPlayer(pNameInput.Value) end, 8)
button(tabPlayers, "Fling", C.orange, function() flingPlayer(pNameInput.Value) end, 9)
button(tabPlayers, "Freeze", C.gold, function() freezePlayer(pNameInput.Value) end, 10)
button(tabPlayers, "Spectate", C.cyan, function() spectate(pNameInput.Value) end, 11)

-- ═════════ Combat Tab ═════════
section(tabCombat, "Aimbot", 1)
local aimFov = slider(tabCombat, "FOV", 50, 800, 200, function(v) Aimbot.fov = v end, 2)
local aimSmooth = slider(tabCombat, "Smooth x100", 1, 100, 20, function(v) Aimbot.smooth = v/100 end, 3)
toggle(tabCombat, "Aimbot ON", false, setAimbot, 4)

section(tabCombat, "Kill Aura", 5)
local auraRange = slider(tabCombat, "Range", 5, 100, 20, function(v) KillAura.range = v end, 6)
toggle(tabCombat, "Kill Aura", false, setKillAura, 7)

-- ═════════ ESP Tab ═════════
section(tabVisuals, "Player ESP", 1)
toggle(tabVisuals, "Player ESP", false, setESP, 2)
section(tabVisuals, "Item ESP", 3)
toggle(tabVisuals, "Item ESP", false, setItemESP, 4)

-- ═════════ Movement Tab ═════════
local Speed = { on = false, value = 50, conn = nil }
local Jump = { on = false, value = 200, conn = nil }
section(tabMove, "Speed / Jump", 1)
local speedSlider = slider(tabMove, "WalkSpeed", 16, 500, 50, function(v) Speed.value = v end, 2)
toggle(tabMove, "Speedhack", false, function(on)
    Speed.on = on
    if Speed.conn then Speed.conn:Disconnect(); Speed.conn = nil end
    if not on then local h = getHum(); if h then h.WalkSpeed = 16 end; notify("Speed OFF", C.red); return end
    Speed.conn = RunService.Heartbeat:Connect(function()
        local h = getHum(); if h then h.WalkSpeed = Speed.value end
    end)
    notify("Speed @"..Speed.value, C.green)
end, 3)
local jumpSlider = slider(tabMove, "JumpPower", 50, 1000, 200, function(v) Jump.value = v end, 4)
toggle(tabMove, "Jumphack", false, function(on)
    Jump.on = on
    if Jump.conn then Jump.conn:Disconnect(); Jump.conn = nil end
    if not on then local h = getHum(); if h then h.UseJumpPower = true; h.JumpPower = 50 end; return end
    Jump.conn = RunService.Heartbeat:Connect(function()
        local h = getHum(); if h then h.UseJumpPower = true; h.JumpPower = Jump.value end
    end)
    notify("Jump @"..Jump.value, C.green)
end, 5)

section(tabMove, "Fly / Noclip / InfJump", 6)
local Fly = { on = false, conn = nil, bv = nil, bg = nil }
local function setFly(on)
    Fly.on = on
    local r = getRoot()
    if Fly.conn then Fly.conn:Disconnect(); Fly.conn = nil end
    if Fly.bv then pcall(function() Fly.bv:Destroy() end); Fly.bv = nil end
    if Fly.bg then pcall(function() Fly.bg:Destroy() end); Fly.bg = nil end
    if not on then local h = getHum(); if h then h.PlatformStand = false end; notify("Fly OFF", C.red); return end
    if not r then notify("Нет корня", C.red); return end
    local h = getHum(); if h then h.PlatformStand = true end
    Fly.bv = Instance.new("BodyVelocity"); Fly.bv.Velocity = Vector3.zero; Fly.bv.MaxForce = Vector3.new(1e6,1e6,1e6); Fly.bv.Parent = r
    Fly.bg = Instance.new("BodyGyro"); Fly.bg.MaxTorque = Vector3.new(1e6,1e6,1e6); Fly.bg.CFrame = r.CFrame; Fly.bg.Parent = r
    local cam = WS.CurrentCamera
    Fly.conn = RunService.RenderStepped:Connect(function()
        if not Fly.on then return end
        local rr = getRoot(); if not rr then return end
        local dir = Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
        if dir.Magnitude > 0 then dir = dir.Unit end
        Fly.bv.Velocity = dir * 60; Fly.bg.CFrame = cam.CFrame
    end)
    notify("Fly ON", C.green)
end
toggle(tabMove, "Fly", false, setFly, 7)

local NoclipConn
toggle(tabMove, "Noclip", false, function(on)
    if NoclipConn then NoclipConn:Disconnect(); NoclipConn = nil end
    if not on then notify("Noclip OFF", C.red); return end
    NoclipConn = RunService.Stepped:Connect(function()
        local c = LP.Character; if not c then return end
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
        end
    end)
    notify("Noclip ON", C.green)
end, 8)

local InfJumpConn
toggle(tabMove, "Infinite Jump", false, function(on)
    if InfJumpConn then InfJumpConn:Disconnect(); InfJumpConn = nil end
    if not on then return end
    InfJumpConn = UIS.JumpRequest:Connect(function()
        local h = getHum(); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end)
    notify("InfJump ON", C.green)
end, 9)

section(tabMove, "Teleport", 10)
local tpX = inputField(tabMove, "X", "0", function() end, 11)
local tpY = inputField(tabMove, "Y", "0", function() end, 12)
local tpZ = inputField(tabMove, "Z", "0", function() end, 13)
button(tabMove, "TP на координаты", C.accent, function()
    local r = getRoot(); if not r then return end
    r.CFrame = CFrame.new(tonumber(tpX.Value) or 0, tonumber(tpY.Value) or 0, tonumber(tpZ.Value) or 0)
    notify("TP ok", C.green)
end, 14)

-- ═════════ Extra Tab ═════════
section(tabExtra, "Anti-Void / Respawn", 1)
toggle(tabExtra, "Anti-Void (TP вверх при падении)", false, setAntiVoid, 2)
toggle(tabExtra, "Auto-Respawn (heal loop)", false, setAutoRespawn, 3)

section(tabExtra, "Special Movement", 4)
toggle(tabExtra, "Spider-Man (лазать по стенам)", false, setSpiderMan, 5)
toggle(tabExtra, "Walk on Water", false, setWalkWater, 6)

-- ═════════ Exploits Tab ═════════
section(tabExp, "Anti-AFK", 1)
toggle(tabExp, "Anti-AFK", false, function(on)
    if on then
        task.spawn(function()
            while true do
                task.wait(60)
                pcall(function()
                    if VirtualUser then
                        VirtualUser:CaptureController()
                        VirtualUser:ClickButton2(Vector2.new(0, 0))
                    end
                end)
            end
        end)
        notify("Anti-AFK ON", C.green)
    end
end, 2)

section(tabExp, "Freeze self", 3)
toggle(tabExp, "Freeze Player", false, function(on)
    local r = getRoot(); if r then r.Anchored = on end
    notify(on and "FROZEN" or "UNFROZEN", on and C.cyan or C.red)
end, 4)

section(tabExp, "Invisible", 5)
local InvisSaved = {}
toggle(tabExp, "Invisible", false, function(on)
    local c = LP.Character; if not c then return end
    if on then
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") or p:IsA("Decal") or p:IsA("Texture") then
                InvisSaved[p] = p.Transparency
                pcall(function() p.Transparency = 1 end)
            end
        end
        notify("Invisible ON", C.green)
    else
        for p, t in pairs(InvisSaved) do
            if p and p.Parent then pcall(function() p.Transparency = t end) end
        end
        InvisSaved = {}
        notify("Invisible OFF", C.red)
    end
end, 6)

-- ═════════ Dupe Tab ═════════
section(tabDupe, "Tool в руке", 1)
local dupeNameInput = inputField(tabDupe, "Новое имя (опционально)", "", function() end, 2)
local function cloneHeld(dest, rename)
    local held = getHeldTool()
    if not held then notify("В руке пусто", C.gold); return end
    local target = dest == "backpack" and getBackpack() or LP.Character
    if not target then return end
    local ok2, cl = pcall(function() return held:Clone() end)
    if not ok2 or not cl then return end
    if rename and rename ~= "" then pcall(function() cl.Name = rename end) end
    cl.Parent = target
    notify("Клон: "..cl.Name, C.green)
end
button(tabDupe, "Дюп в Backpack", C.accent, function() cloneHeld("backpack", dupeNameInput.Value) end, 3)
button(tabDupe, "Дюп в Character", C.accent, function() cloneHeld("character", dupeNameInput.Value) end, 4)
button(tabDupe, "Дюп Copy_XXXX", nil, function() cloneHeld("backpack", "Copy_"..math.random(1,9999)) end, 5)
button(tabDupe, "Клонировать ВСЁ из Backpack", nil, function()
    local bp = getBackpack(); if not bp then return end
    local n = 0
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") then
            local ok2, cl = pcall(function() return t:Clone() end)
            if ok2 and cl then cl.Parent = bp; n += 1 end
        end
    end
    notify("Клонировано: "..n, C.green)
end, 6)

-- ═════════ Data Manager ═════════
local DM = { Entries = {} }
local function collectAll()
    local entries = {}
    local function push(inst, prop, getter, setter, cat, t)
        if inst == gui or (inst.IsDescendantOf and inst:IsDescendantOf(gui)) then return end
        if not pcall(getter) then return end
        local hash = "?"
        pcall(function() hash = inst:GetFullName().."."..prop end)
        table.insert(entries, { inst=inst, prop=prop, getter=getter, setter=setter, cat=cat, t=t, hash=hash })
    end
    for _, root in ipairs({workspace, RS, LP}) do
        local ok2, desc = pcall(function() return root:GetDescendants() end)
        if ok2 and desc then
            for _, o in ipairs(desc) do
                if o:IsA("ValueBase") then
                    local t = "string"
                    if o:IsA("IntValue") or o:IsA("NumberValue") then t = "number"
                    elseif o:IsA("BoolValue") then t = "bool" end
                    push(o, "Value", function() return o.Value end,
                        function(v)
                            if t == "number" then o.Value = tonumber(v) or 0
                            elseif t == "bool" then o.Value = (tostring(v):lower()=="true")
                            else o.Value = tostring(v) end
                        end, "value", t)
                end
            end
        end
    end
    local char = LP.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            push(hum, "WalkSpeed", function() return hum.WalkSpeed end, function(v) hum.WalkSpeed = tonumber(v) or 16 end, "human", "number")
            push(hum, "JumpPower", function() return hum.JumpPower end, function(v) hum.JumpPower = tonumber(v) or 50 end, "human", "number")
            push(hum, "Health", function() return hum.Health end, function(v) hum.Health = tonumber(v) or 0 end, "human", "number")
        end
    end
    local L = game:GetService("Lighting")
    push(L, "Brightness", function() return L.Brightness end, function(v) L.Brightness = tonumber(v) or 2 end, "light", "number")
    push(L, "ClockTime", function() return L.ClockTime end, function(v) L.ClockTime = tonumber(v) or 14 end, "light", "number")
    return entries
end

section(tabData, "Data Manager", 1)
local dmSearchRow = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = C.card,
    BorderSizePixel = 0, LayoutOrder = 2, ZIndex = 4,
}, tabData)
round(dmSearchRow, 6); stroke(dmSearchRow, C.border, 1)
local dmSearch = mk("TextBox", {
    Size = UDim2.new(1, -90, 0, 24), Position = UDim2.new(0, 4, 0.5, -12),
    BackgroundColor3 = C.card2, BorderSizePixel = 0,
    Text = "", PlaceholderText = "поиск...",
    PlaceholderColor3 = C.dim, TextColor3 = C.text,
    Font = Enum.Font.Code, TextSize = 10,
    ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
}, dmSearchRow)
round(dmSearch, 4); pad(dmSearch, 3)
local dmScanBtn = mk("TextButton", {
    Size = UDim2.new(0, 80, 0, 24), Position = UDim2.new(1, -84, 0.5, -12),
    BackgroundColor3 = C.accent, BorderSizePixel = 0,
    Text = "Scan All", TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold, TextSize = 10,
    AutoButtonColor = false, Active = true, ZIndex = 5,
}, dmSearchRow)
round(dmScanBtn, 4)

local dmScroll = mk("ScrollingFrame", {
    Size = UDim2.new(1, 0, 0, 360), BackgroundColor3 = C.card,
    BorderSizePixel = 0, CanvasSize = UDim2.new(0,0,0,0),
    ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent,
    LayoutOrder = 3, ZIndex = 4,
}, tabData)
round(dmScroll, 6); stroke(dmScroll, C.border, 1); pad(dmScroll, 4)
pcall(function() dmScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, dmScroll)

local function renderDM()
    for _, c in ipairs(dmScroll:GetChildren()) do
        if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end
    end
    local filter = string.lower(dmSearch.Text or "")
    local count = 0
    for _, e in ipairs(DM.Entries) do
        if filter == "" or string.find(string.lower(e.hash), filter, 1, true) then
            count += 1
            if count > 300 then break end
            local row = mk("Frame", {
                Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = C.card2,
                BorderSizePixel = 0, ZIndex = 5,
            }, dmScroll)
            round(row, 4); stroke(row, C.border, 1)
            local hash = e.hash
            if #hash > 30 then hash = "…"..hash:sub(#hash-27) end
            mk("TextLabel", {
                Size = UDim2.new(0.55, 0, 1, 0), Position = UDim2.new(0, 4, 0, 0),
                BackgroundTransparency = 1, Text = hash,
                TextColor3 = C.dim, Font = Enum.Font.Code, TextSize = 9,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
            }, row)
            local vb = mk("TextBox", {
                Size = UDim2.new(0, 90, 0, 18), Position = UDim2.new(1, -94, 0.5, -9),
                BackgroundColor3 = C.bg, BorderSizePixel = 0,
                Text = safeTruncate(tostring(e.getter()), 12), TextColor3 = C.gold,
                Font = Enum.Font.Code, TextSize = 9,
                ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 6,
            }, row)
            round(vb, 3); pad(vb, 2)
            vb.FocusLost:Connect(function()
                pcall(e.setter, vb.Text)
                pcall(function() vb.Text = safeTruncate(tostring(e.getter()), 12) end)
            end)
        end
    end
end
dmScanBtn.MouseButton1Click:Connect(function()
    DM.Entries = collectAll()
    renderDM()
    notify("Просканировано: "..#DM.Entries, C.green)
end)
dmSearch:GetPropertyChangedSignal("Text"):Connect(renderDM)

-- Activate first tab
for n, f in pairs(Tabs) do f.Visible = (n == "Steal Eggs") end
for n, d in pairs(TabBtns) do
    local act = (n == "Steal Eggs")
    d.btn.BackgroundColor3 = act and C.card2 or C.card
    d.btn.BackgroundTransparency = act and 0 or 0.3
    d.stroke.Color = act and C.borderHi or C.border
    d.ind.Visible = act
end

renderPlayers()

notify("Kaisar Panel v11 загружен", C.accent)
task.delay(0.5, function()
    notify("Steal Eggs -> Сканировать мир -> AUTO STEAL", C.green)
end)

print("[Kaisar] BOOT OK")

end)

if ok then
    print("[Kaisar] BOOT COMPLETE")
else
    warn("[Kaisar] FATAL: "..tostring(err))
    if debug and debug.traceback then warn(debug.traceback()) end
end
