-- Luau, Roblox executor, client-side
-- Цель: Kaisar Panel v5 — defensive с диагностикой каждого шага

print("═══════════════════════════════════════════════")
print("[Kaisar] BOOT START")
print("═══════════════════════════════════════════════")

local ok, err = pcall(function()

-- ═══════ STEP 1: Сервисы ═══════
print("[Kaisar] STEP 1: services")
local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local TweenSvc   = game:GetService("TweenService")
local RS         = game:GetService("ReplicatedStorage")
local LP         = Players.LocalPlayer
print("[Kaisar] STEP 1: OK, LocalPlayer = " .. LP.Name)

-- ═══════ STEP 2: PlayerGui ═══════
print("[Kaisar] STEP 2: PlayerGui")
local PlayerGui = LP:FindFirstChildOfClass("PlayerGui")
if not PlayerGui then
    PlayerGui = LP:WaitForChild("PlayerGui", 5)
end
if not PlayerGui then
    error("PlayerGui not found")
end
print("[Kaisar] STEP 2: OK")

-- ═══════ STEP 3: Cleanup ═══════
print("[Kaisar] STEP 3: cleanup old GUIs")
for _, old in ipairs(PlayerGui:GetChildren()) do
    if old:IsA("ScreenGui") and (old.Name == "KaisarPanel" or old.Name == "KaisarProxy" or old.Name == "KaisarUI") then
        pcall(function() old:Destroy() end)
    end
end
print("[Kaisar] STEP 3: OK")

-- ═══════ STEP 4: Цвета ═══════
print("[Kaisar] STEP 4: colors")
local C = {
    bg = Color3.fromRGB(10, 10, 15),
    bgGrad1 = Color3.fromRGB(20, 18, 32), bgGrad2 = Color3.fromRGB(12, 14, 24),
    card = Color3.fromRGB(22, 22, 30), card2 = Color3.fromRGB(30, 30, 42),
    cardHover = Color3.fromRGB(40, 40, 56),
    accent = Color3.fromRGB(124, 58, 237), accent2 = Color3.fromRGB(59, 130, 246),
    green = Color3.fromRGB(16, 185, 129), red = Color3.fromRGB(239, 68, 68),
    gold = Color3.fromRGB(251, 191, 36), cyan = Color3.fromRGB(34, 211, 238),
    pink = Color3.fromRGB(236, 72, 153),
    text = Color3.fromRGB(228, 228, 231), dim = Color3.fromRGB(113, 113, 122),
    border = Color3.fromRGB(45, 45, 58), borderHi = Color3.fromRGB(80, 80, 100),
}

-- ═══════ STEP 5: Хелперы ═══════
print("[Kaisar] STEP 5: helpers")
local function mk(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do
        pcall(function() o[k] = v end)
    end
    o.Parent = parent
    return o
end
local function round(o, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = o
end
local function stroke(o, col, th, trans)
    local s = Instance.new("UIStroke")
    s.Color = col or C.border
    s.Thickness = th or 1
    s.Transparency = trans or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = o
    return s
end
local function pad(o, p, p2)
    local pd = Instance.new("UIPadding")
    pd.PaddingTop = UDim.new(0, p)
    pd.PaddingBottom = UDim.new(0, p2 or p)
    pd.PaddingLeft = UDim.new(0, p)
    pd.PaddingRight = UDim.new(0, p2 or p)
    pd.Parent = o
end
local function gradient(o, c1, c2, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(c1, c2)
    g.Rotation = rot or 90
    g.Parent = o
    return g
end
local function safeTruncate(s, n)
    s = tostring(s or "")
    if #s > n then return s:sub(1, n - 3).."..." end
    return s
end
print("[Kaisar] STEP 5: OK")

-- ═══════ STEP 6: ScreenGui + Window ═══════
print("[Kaisar] STEP 6: ScreenGui")
local gui = Instance.new("ScreenGui")
gui.Name = "KaisarPanel"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
gui.Parent = PlayerGui
print("[Kaisar] STEP 6: OK")

local WIN_FULL = UDim2.new(0, 720, 0, 600)
local WIN_MIN  = UDim2.new(0, 720, 0, 52)

local shadow = mk("Frame", {
    Size = WIN_FULL, Position = UDim2.new(0.5, -358, 0.5, -296),
    BackgroundColor3 = Color3.new(0,0,0), BackgroundTransparency = 0.5,
    BorderSizePixel = 0, ZIndex = 0,
}, gui)
round(shadow, 16)

local win = mk("Frame", {
    Size = WIN_FULL, Position = UDim2.new(0.5, -360, 0.5, -300),
    BackgroundColor3 = C.bg, BorderSizePixel = 0, Active = true,
    ClipsDescendants = true, ZIndex = 1,
}, gui)
round(win, 14); stroke(win, C.border, 1)

-- ═══════ STEP 7: Header ═══════
print("[Kaisar] STEP 7: header")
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
    BackgroundTransparency = 1, Text = "Kaisar Panel",
    TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 17,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
}, header)

mk("TextLabel", {
    Size = UDim2.new(0, 400, 0, 14), Position = UDim2.new(0, 56, 0, 32),
    BackgroundTransparency = 1, Text = "v5 · speed · jump · anti-afk · dupe · scanner",
    TextColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
}, header)

local function headerBtn(text, xOffset, hoverColor)
    local b = mk("TextButton", {
        Size = UDim2.new(0, 30, 0, 30),
        Position = UDim2.new(1, xOffset, 0, 11),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
        Text = text, TextColor3 = C.dim,
        Font = Enum.Font.GothamBold, TextSize = 18,
        AutoButtonColor = false, Active = true, ZIndex = 3,
    }, header)
    round(b, 8); stroke(b, C.border, 1)
    pcall(function()
        b.MouseEnter:Connect(function()
            TweenSvc:Create(b, TweenInfo.new(0.15), {
                BackgroundColor3 = hoverColor or C.cardHover, TextColor3 = Color3.new(1,1,1),
            }):Play()
        end)
        b.MouseLeave:Connect(function()
            TweenSvc:Create(b, TweenInfo.new(0.15), {
                BackgroundColor3 = C.card, TextColor3 = C.dim,
            }):Play()
        end)
    end)
    return b
end

local closeBtn    = headerBtn("x", -42, C.red)
local minimizeBtn = headerBtn("-", -80, C.accent)

local minimized = false
local function setMinimized(m)
    minimized = m
    local target = m and WIN_MIN or WIN_FULL
    pcall(function()
        TweenSvc:Create(win, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { Size = target }):Play()
        TweenSvc:Create(shadow, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { Size = target }):Play()
    end)
    minimizeBtn.Text = m and "O" or "-"
end
minimizeBtn.MouseButton1Click:Connect(function() setMinimized(not minimized) end)
closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

-- Drag
do
    local dragging, dragStart, startPos = false, nil, nil
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; dragStart = input.Position; startPos = win.Position
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                                     startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            shadow.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X + 2,
                                         startPos.Y.Scale, startPos.Y.Offset + delta.Y + 4)
        end
    end)
end
print("[Kaisar] STEP 7: OK")

-- ═══════ STEP 8: Sidebar + Content ═══════
print("[Kaisar] STEP 8: sidebar")
local sidebar = mk("Frame", {
    Size = UDim2.new(0, 150, 1, -68), Position = UDim2.new(0, 12, 0, 60),
    BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2,
}, win)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, sidebar)

local content = mk("Frame", {
    Size = UDim2.new(1, -180, 1, -68), Position = UDim2.new(0, 168, 0, 60),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    ClipsDescendants = true, ZIndex = 2,
}, win)

local Tabs, TabBtns = {}, {}
print("[Kaisar] STEP 8: OK")

-- ═══════ STEP 9: addTab function ═══════
print("[Kaisar] STEP 9: addTab")
local function addTab(name, icon, order)
    local btn = mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = C.card,
        BackgroundTransparency = 0.3, BorderSizePixel = 0,
        Text = "", AutoButtonColor = false, Active = true,
        LayoutOrder = order, ZIndex = 3,
    }, sidebar)
    round(btn, 8)
    local st = stroke(btn, C.border, 1)

    mk("TextLabel", {
        Size = UDim2.new(0, 30, 1, 0), Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1, Text = icon, TextColor3 = C.text,
        Font = Enum.Font.GothamBold, TextSize = 16, ZIndex = 4,
    }, btn)

    local lbl = mk("TextLabel", {
        Size = UDim2.new(1, -44, 1, 0), Position = UDim2.new(0, 40, 0, 0),
        BackgroundTransparency = 1, Text = name, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4,
    }, btn)

    local indicator = mk("Frame", {
        Size = UDim2.new(0, 3, 0.6, 0), Position = UDim2.new(0, 0, 0.2, 0),
        BackgroundColor3 = C.accent, BorderSizePixel = 0,
        ZIndex = 4, Visible = false,
    }, btn)
    round(indicator, 2)

    TabBtns[name] = { btn = btn, lbl = lbl, indicator = indicator, stroke = st }

    btn.MouseEnter:Connect(function()
        if not Tabs[name].Visible then
            TweenSvc:Create(btn, TweenInfo.new(0.15), {
                BackgroundColor3 = C.card2, BackgroundTransparency = 0
            }):Play()
        end
    end)
    btn.MouseLeave:Connect(function()
        if not Tabs[name].Visible then
            TweenSvc:Create(btn, TweenInfo.new(0.15), {
                BackgroundColor3 = C.card, BackgroundTransparency = 0.3
            }):Play()
        end
    end)
    btn.MouseButton1Click:Connect(function()
        for n, f in pairs(Tabs) do f.Visible = (n == name) end
        for n, data in pairs(TabBtns) do
            local active = (n == name)
            TweenSvc:Create(data.btn, TweenInfo.new(0.2), {
                BackgroundColor3 = active and C.card2 or C.card,
                BackgroundTransparency = active and 0 or 0.3,
            }):Play()
            TweenSvc:Create(data.stroke, TweenInfo.new(0.2), {
                Color = active and C.borderHi or C.border
            }):Play()
            TweenSvc:Create(data.lbl, TweenInfo.new(0.2), {
                TextColor3 = active and Color3.new(1,1,1) or C.text
            }):Play()
            data.indicator.Visible = active
        end
    end)

    local scroll = mk("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0), Position = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1, BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ScrollBarThickness = 4, ScrollBarImageColor3 = C.accent,
        Visible = false, ZIndex = 3,
    }, content)
    pcall(function() scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
    mk("UIPadding", { PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, scroll)
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) }, scroll)

    Tabs[name] = scroll
    return scroll
end
print("[Kaisar] STEP 9: OK")

-- ═══════ STEP 10: UI компоненты ═══════
print("[Kaisar] STEP 10: UI components")

local function section(parent, titleText, subtitle, order)
    local card = mk("Frame", {
        Size = UDim2.new(1, 0, 0, subtitle and 62 or 46),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
        LayoutOrder = order or 0, ZIndex = 4,
    }, parent)
    round(card, 10); stroke(card, C.border, 1)

    local bar = mk("Frame", {
        Size = UDim2.new(0, 3, 0, 18), Position = UDim2.new(0, 14, 0, 14),
        BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 5,
    }, card)
    round(bar, 2); gradient(bar, C.accent, C.accent2, 90)

    mk("TextLabel", {
        Size = UDim2.new(1, -30, 0, 18), Position = UDim2.new(0, 24, 0, 14),
        BackgroundTransparency = 1, Text = titleText, TextColor3 = C.text,
        Font = Enum.Font.GothamBold, TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, card)

    if subtitle then
        mk("TextLabel", {
            Size = UDim2.new(1, -30, 0, 20), Position = UDim2.new(0, 24, 0, 32),
            BackgroundTransparency = 1, Text = subtitle, TextColor3 = C.dim,
            Font = Enum.Font.Gotham, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, ZIndex = 5,
        }, card)
    end
    return card
end

local function toggle(parent, label, subtitle, initial, callback, order)
    local card = mk("Frame", {
        Size = UDim2.new(1, 0, 0, subtitle and 56 or 46),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
        LayoutOrder = order or 0, ZIndex = 4,
    }, parent)
    round(card, 10); stroke(card, C.border, 1)

    mk("TextLabel", {
        Size = UDim2.new(1, -110, 0, subtitle and 20 or 46),
        Position = UDim2.new(0, 16, 0, subtitle and 8 or 0),
        BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, card)

    if subtitle then
        mk("TextLabel", {
            Size = UDim2.new(1, -110, 0, 20), Position = UDim2.new(0, 16, 0, 28),
            BackgroundTransparency = 1, Text = subtitle, TextColor3 = C.dim,
            Font = Enum.Font.Gotham, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
        }, card)
    end

    local track = mk("Frame", {
        Size = UDim2.new(0, 48, 0, 26), Position = UDim2.new(1, -64, 0.5, -13),
        BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 5,
    }, card)
    round(track, 13)
    local trSt = stroke(track, C.border, 1)

    local knob = mk("Frame", {
        Size = UDim2.new(0, 20, 0, 20), Position = UDim2.new(0, 3, 0.5, -10),
        BackgroundColor3 = C.dim, BorderSizePixel = 0, ZIndex = 6,
    }, track)
    round(knob, 10)

    local click = mk("TextButton", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false, Active = true, ZIndex = 7,
    }, card)

    local state = { Value = initial or false }
    local function refresh(animated)
        local info = TweenInfo.new(animated and 0.25 or 0.01, Enum.EasingStyle.Quad)
        if state.Value then
            TweenSvc:Create(track, info, { BackgroundColor3 = C.green }):Play()
            TweenSvc:Create(trSt, info, { Color = C.green }):Play()
            TweenSvc:Create(knob, info, {
                Position = UDim2.new(1, -23, 0.5, -10),
                BackgroundColor3 = Color3.new(1,1,1),
            }):Play()
        else
            TweenSvc:Create(track, info, { BackgroundColor3 = C.card2 }):Play()
            TweenSvc:Create(trSt, info, { Color = C.border }):Play()
            TweenSvc:Create(knob, info, {
                Position = UDim2.new(0, 3, 0.5, -10),
                BackgroundColor3 = C.dim,
            }):Play()
        end
    end
    refresh(false)

    click.MouseButton1Click:Connect(function()
        state.Value = not state.Value
        refresh(true)
        local okC, errC = pcall(callback, state.Value)
        if not okC then warn("[Kaisar] toggle: "..tostring(errC)) end
    end)
    return state
end

local function slider(parent, label, minv, maxv, def, callback, order)
    local card = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 70), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 4,
    }, parent)
    round(card, 10); stroke(card, C.border, 1)

    mk("TextLabel", {
        Size = UDim2.new(1, -100, 0, 20), Position = UDim2.new(0, 16, 0, 8),
        BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, card)

    local valLbl = mk("TextLabel", {
        Size = UDim2.new(0, 70, 0, 20), Position = UDim2.new(1, -86, 0, 8),
        BackgroundTransparency = 1, Text = string.format("%.0f", def),
        TextColor3 = C.accent, Font = Enum.Font.GothamBold, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 5,
    }, card)

    local track = mk("Frame", {
        Size = UDim2.new(1, -32, 0, 6), Position = UDim2.new(0, 16, 0, 46),
        BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 5,
    }, card)
    round(track, 3)

    local fill = mk("Frame", {
        Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.accent,
        BorderSizePixel = 0, ZIndex = 6,
    }, track)
    round(fill, 3); gradient(fill, C.accent, C.accent2, 0)

    local knob = mk("Frame", {
        Size = UDim2.new(0, 16, 0, 16), Position = UDim2.new(0, -8, 0.5, -8),
        BackgroundColor3 = Color3.new(1,1,1), BorderSizePixel = 0, ZIndex = 7,
    }, track)
    round(knob, 8)

    local dragBtn = mk("TextButton", {
        Size = UDim2.new(1, 16, 1, 24), Position = UDim2.new(0, -8, 0, -12),
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
        Active = true, ZIndex = 8,
    }, track)

    local state = { Value = def }
    local function setX(x)
        local pct = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        local val = minv + (maxv - minv) * pct
        state.Value = val
        TweenSvc:Create(fill, TweenInfo.new(0.05), { Size = UDim2.new(pct, 0, 1, 0) }):Play()
        TweenSvc:Create(knob, TweenInfo.new(0.05), { Position = UDim2.new(pct, -8, 0.5, -8) }):Play()
        valLbl.Text = string.format("%.0f", val)
        local okC, errC = pcall(callback, val)
        if not okC then warn("[Kaisar] slider: "..tostring(errC)) end
    end
    do
        local pct = (def - minv) / (maxv - minv)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, -8, 0.5, -8)
    end

    local dragging = false
    dragBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; setX(input.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            setX(input.Position.X)
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    return state
end

local function button(parent, label, color, callback, order)
    local b = mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = C.card2,
        BorderSizePixel = 0, Text = label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 12,
        AutoButtonColor = false, Active = true,
        LayoutOrder = order or 0, ZIndex = 5,
    }, parent)
    round(b, 8)
    local st = stroke(b, C.border, 1)
    if color then
        local g = mk("Frame", {
            Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = color,
            BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 4,
        }, b)
        round(g, 8); gradient(g, color, C.accent2, 0)
        b.TextColor3 = Color3.new(1,1,1)
    end
    b.MouseEnter:Connect(function()
        TweenSvc:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = C.cardHover }):Play()
        TweenSvc:Create(st, TweenInfo.new(0.15), { Color = C.borderHi }):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenSvc:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = C.card2 }):Play()
        TweenSvc:Create(st, TweenInfo.new(0.15), { Color = C.border }):Play()
    end)
    b.MouseButton1Click:Connect(function()
        local okC, errC = pcall(callback)
        if not okC then warn("[Kaisar] button: "..tostring(errC)) end
    end)
    return b
end
print("[Kaisar] STEP 10: OK")

-- ═══════ STEP 11: Notifications ═══════
print("[Kaisar] STEP 11: notifications")
local notifHost = mk("Frame", {
    Size = UDim2.new(0, 320, 0, 100), Position = UDim2.new(1, -340, 0, 60),
    BackgroundTransparency = 1, ZIndex = 20,
}, gui)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, notifHost)

local function notify(text, color)
    local card = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 42), Position = UDim2.new(1, 340, 0, 0),
        BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 21,
    }, notifHost)
    round(card, 8); stroke(card, color or C.accent, 1, 0.3)

    local bar = mk("Frame", {
        Size = UDim2.new(0, 3, 0, 24), Position = UDim2.new(0, 8, 0.5, -12),
        BackgroundColor3 = color or C.accent, BorderSizePixel = 0, ZIndex = 22,
    }, card)
    round(bar, 2)

    mk("TextLabel", {
        Size = UDim2.new(1, -24, 1, 0), Position = UDim2.new(0, 20, 0, 0),
        BackgroundTransparency = 1, Text = text, TextColor3 = C.text,
        Font = Enum.Font.GothamMedium, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 22,
    }, card)

    TweenSvc:Create(card, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, 0, 0, 0),
    }):Play()
    task.delay(3, function()
        TweenSvc:Create(card, TweenInfo.new(0.3), {
            Position = UDim2.new(1, 340, 0, 0), BackgroundTransparency = 1,
        }):Play()
        task.wait(0.3)
        if card then card:Destroy() end
    end)
end
print("[Kaisar] STEP 11: OK")

-- ═══════ STEP 12: Modules ═══════
print("[Kaisar] STEP 12: modules")

local function getHum()
    local c = LP.Character; if not c then return nil end
    return c:FindFirstChildOfClass("Humanoid")
end

local AntiAFK = { on = false, conn = nil }
local function setAntiAFK(on)
    AntiAFK.on = on
    if AntiAFK.conn then AntiAFK.conn:Disconnect(); AntiAFK.conn = nil end
    if not on then notify("Anti-AFK OFF", C.red); return end
    AntiAFK.conn = LP.Idled:Connect(function()
        pcall(function()
            if VirtualUser then
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new(0, 0))
            end
        end)
    end)
    notify("Anti-AFK ON", C.green)
end

local Speed = { on = false, value = 50, conn = nil }
local function setSpeed(on, value)
    Speed.on = on
    if value then Speed.value = value end
    if Speed.conn then Speed.conn:Disconnect(); Speed.conn = nil end
    if not on then
        local h = getHum(); if h then h.WalkSpeed = 16 end
        notify("Speed OFF", C.red); return
    end
    Speed.conn = RunService.Heartbeat:Connect(function()
        local h = getHum(); if h then h.WalkSpeed = Speed.value end
    end)
    local h = getHum(); if h then h.WalkSpeed = Speed.value end
    notify(("Speed @ %d"):format(Speed.value), C.green)
end

local Jump = { on = false, value = 200, conn = nil }
local function setJump(on, value)
    Jump.on = on
    if value then Jump.value = value end
    if Jump.conn then Jump.conn:Disconnect(); Jump.conn = nil end
    if not on then
        local h = getHum(); if h then h.UseJumpPower = true; h.JumpPower = 50 end
        notify("Jump OFF", C.red); return
    end
    Jump.conn = RunService.Heartbeat:Connect(function()
        local h = getHum()
        if h then h.UseJumpPower = true; h.JumpPower = Jump.value end
    end)
    notify(("Jump @ %d"):format(Jump.value), C.green)
end

local function getHeldTool()
    local c = LP.Character; if not c then return nil end
    for _, o in ipairs(c:GetChildren()) do
        if o:IsA("Tool") then return o end
    end
    return nil
end

local function getBackpack() return LP:FindFirstChildOfClass("Backpack") end
print("[Kaisar] STEP 12: OK")

-- ═══════ STEP 13: Anti-AFK Tab ═══════
print("[Kaisar] STEP 13: Anti-AFK tab")
local tabAntiAFK = addTab("Anti-AFK", "🛡", 1)
section(tabAntiAFK, "Anti-AFK", "Обход кика за неактивность (20 мин)", 1)
toggle(tabAntiAFK, "Активировать", "VirtualUser при Idled", false, setAntiAFK, 2)
section(tabAntiAFK, "Инфо", "При сигнале Idled — виртуальный клик.", 3)
print("[Kaisar] STEP 13: OK")

-- ═══════ STEP 14: Speed Tab ═══════
print("[Kaisar] STEP 14: Speed tab")
local tabSpeed = addTab("Speed", "⚡", 2)
section(tabSpeed, "Speedhack", "Ускорение движения", 1)
local speedSlider = slider(tabSpeed, "WalkSpeed", 16, 500, 50, function(v)
    if Speed.on then setSpeed(true, v) end
end, 2)
toggle(tabSpeed, "Активировать", nil, false, function(on)
    setSpeed(on, speedSlider.Value)
end, 3)
print("[Kaisar] STEP 14: OK")

-- ═══════ STEP 15: Jump Tab ═══════
print("[Kaisar] STEP 15: Jump tab")
local tabJump = addTab("Jump", "🦘", 3)
section(tabJump, "Jumphack", "Высота прыжка", 1)
local jumpSlider = slider(tabJump, "JumpPower", 50, 1000, 200, function(v)
    if Jump.on then setJump(true, v) end
end, 2)
toggle(tabJump, "Активировать", nil, false, function(on)
    setJump(on, jumpSlider.Value)
end, 3)
print("[Kaisar] STEP 15: OK")

-- ═══════ STEP 16: Dupe Tab ═══════
print("[Kaisar] STEP 16: Dupe tab")
local tabDupe = addTab("Dupe", "📦", 4)

section(tabDupe, "Tool в руке", "Экипируй предмет перед дюпом", 1)

local dupeNameInput = mk("TextBox", {
    Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = C.card2,
    BorderSizePixel = 0, Text = "", PlaceholderText = "Новое имя клона (опционально)",
    PlaceholderColor3 = C.dim, TextColor3 = C.text,
    Font = Enum.Font.Code, TextSize = 12,
    ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
    LayoutOrder = 2, ZIndex = 5,
}, tabDupe)
round(dupeNameInput, 8); pad(dupeNameInput, 6)
stroke(dupeNameInput, C.border, 1)

local function cloneHeldTool(dest, rename)
    local held = getHeldTool()
    if not held then notify("В руке пусто — экипируй Tool", C.gold); return end
    local target = dest == "backpack" and getBackpack() or LP.Character
    if not target then notify("Цель не найдена", C.red); return end

    local okC, clone = pcall(function() return held:Clone() end)
    if not okC or not clone then notify("Clone fail: "..tostring(clone), C.red); return end

    if rename and rename ~= "" then
        pcall(function() clone.Name = rename end)
    end

    clone.Parent = target
    notify(("Клон '%s' -> %s"):format(clone.Name, dest == "backpack" and "Backpack" or "Character"), C.green)
end

button(tabDupe, "Дюп в Backpack", C.accent, function()
    cloneHeldTool("backpack", dupeNameInput.Text or "")
end, 3)

button(tabDupe, "Дюп в Character (в руку)", C.accent, function()
    cloneHeldTool("character", dupeNameInput.Text or "")
end, 4)

button(tabDupe, "Дюп с именем 'Copy_XXXX'", nil, function()
    cloneHeldTool("backpack", "Copy_"..tostring(math.random(1, 9999)))
end, 5)

section(tabDupe, "Массовый клон", "Клонирует всё из Backpack", 6)

button(tabDupe, "Клонировать ВСЁ из Backpack", nil, function()
    local bp = getBackpack()
    if not bp then notify("Backpack не найден", C.red); return end
    local n = 0
    for _, tool in ipairs(bp:GetChildren()) do
        if tool:IsA("Tool") then
            local okC, clone = pcall(function() return tool:Clone() end)
            if okC and clone then clone.Parent = bp; n = n + 1 end
        end
    end
    notify(("Клонировано: %d"):format(n), C.green)
end, 7)

section(tabDupe, "Инфо", "Работает если сервер не валидирует UID.", 8)
print("[Kaisar] STEP 16: OK")

-- ═══════ STEP 17: Scanner Tab ═══════
print("[Kaisar] STEP 17: Scanner tab")
local tabScan = addTab("Scanner", "🔍", 5)

local Scanner = {
    Found = {},
    Rows = {},
    Selected = nil,
    SearchMode = "name",
    TypeFilter = "all",
}

local function getEditableValue(inst)
    local okA, isNum = pcall(function() return inst:IsA("IntValue") or inst:IsA("NumberValue") end)
    if okA and isNum then return tostring(inst.Value), "number" end
    local okB, isStr = pcall(function() return inst:IsA("StringValue") end)
    if okB and isStr then return inst.Value, "string" end
    local okC, isBool = pcall(function() return inst:IsA("BoolValue") end)
    if okC and isBool then return tostring(inst.Value), "bool" end
    local okD, isTxt = pcall(function()
        return inst:IsA("TextLabel") or inst:IsA("TextBox") or inst:IsA("TextButton")
    end)
    if okD and isTxt then return inst.Text, "text" end
    return inst.Name, "name"
end

local function setEditableValue(inst, editType, valStr)
    if editType == "number" then
        pcall(function() inst.Value = tonumber(valStr) or 0 end)
    elseif editType == "string" or editType == "text" then
        pcall(function()
            if inst:IsA("StringValue") then inst.Value = tostring(valStr)
            else inst.Text = tostring(valStr) end
        end)
    elseif editType == "bool" then
        pcall(function() inst.Value = (tostring(valStr):lower() == "true") end)
    elseif editType == "name" then
        pcall(function() inst.Name = tostring(valStr) end)
    end
end

local function matchesTypeFilter(inst, editType, filter)
    if filter == "all" then return true end
    if filter == "value" then
        local ok, r = pcall(function() return inst:IsA("ValueBase") end)
        return ok and r
    end
    if filter == "text" then
        local ok, r = pcall(function()
            return inst:IsA("TextLabel") or inst:IsA("TextBox")
                or inst:IsA("TextButton") or inst:IsA("StringValue")
        end)
        return ok and r
    end
    if filter == "number" then return editType == "number" end
    if filter == "string" then return editType == "string" or editType == "text" end
    if filter == "bool" then return editType == "bool" end
    return true
end

local function scanAll(keyword, mode, typeFilter)
    local results = {}
    local kw = string.lower(keyword or "")
    local roots = {workspace, RS, game:GetService("ReplicatedFirst"), LP}
    for _, root in ipairs(roots) do
        local okD, desc = pcall(function() return root:GetDescendants() end)
        if okD and desc then
            for _, inst in ipairs(desc) do
                if inst ~= gui and not inst:IsDescendantOf(gui) then
                    local editValue, editType = getEditableValue(inst)
                    local match = false
                    if mode == "name" then
                        match = (kw == "" or string.find(string.lower(inst.Name), kw, 1, true) ~= nil)
                    elseif mode == "value" then
                        local vstr = string.lower(tostring(editValue))
                        match = (kw == "" or string.find(vstr, kw, 1, true) ~= nil)
                    elseif mode == "property" then
                        if kw == "" then match = true
                        elseif kw == "text" then
                            local ok, r = pcall(function()
                                return inst:IsA("TextLabel") or inst:IsA("TextBox") or inst:IsA("StringValue")
                            end)
                            match = ok and r
                        elseif kw == "value" then
                            local ok, r = pcall(function() return inst:IsA("ValueBase") end)
                            match = ok and r
                        elseif kw == "name" then
                            match = true
                        else
                            local okP, val = pcall(function() return inst[kw] end)
                            match = okP and val ~= nil
                        end
                    end
                    if match and matchesTypeFilter(inst, editType, typeFilter) then
                        table.insert(results, { inst = inst, editValue = editValue, editType = editType })
                        if #results >= 400 then break end
                    end
                end
            end
        end
        if #results >= 400 then break end
    end
    return results
end

-- Поисковая карточка
local searchCard = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = C.card,
    BorderSizePixel = 0, LayoutOrder = 1, ZIndex = 4,
}, tabScan)
round(searchCard, 10); stroke(searchCard, C.border, 1)

local modeButtons = {}
local modeLabels = { name = "Имя", value = "Знач", property = "Свой" }
local modeX = 10
for _, key in ipairs({"name", "value", "property"}) do
    local b = mk("TextButton", {
        Size = UDim2.new(0, 52, 0, 22), Position = UDim2.new(0, modeX, 0.5, -11),
        BackgroundColor3 = (Scanner.SearchMode == key) and C.accent or C.card2,
        BorderSizePixel = 0, Text = modeLabels[key], TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 10,
        AutoButtonColor = false, Active = true, ZIndex = 5,
    }, searchCard)
    round(b, 5)
    modeButtons[key] = b
    b.MouseButton1Click:Connect(function()
        Scanner.SearchMode = key
        for k, btn in pairs(modeButtons) do
            TweenSvc:Create(btn, TweenInfo.new(0.15), {
                BackgroundColor3 = (k == key) and C.accent or C.card2
            }):Play()
        end
    end)
    modeX = modeX + 56
end

local scanInput = mk("TextBox", {
    Size = UDim2.new(1, -265, 0, 28), Position = UDim2.new(0, 180, 0.5, -14),
    BackgroundColor3 = C.card2, BorderSizePixel = 0,
    Text = "", PlaceholderText = "Поиск...",
    PlaceholderColor3 = C.dim, TextColor3 = C.text,
    Font = Enum.Font.Code, TextSize = 12,
    ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
}, searchCard)
round(scanInput, 6); pad(scanInput, 6)
stroke(scanInput, C.border, 1)

local scanBtn = mk("TextButton", {
    Size = UDim2.new(0, 60, 0, 28), Position = UDim2.new(1, -68, 0.5, -14),
    BackgroundColor3 = C.accent, BorderSizePixel = 0,
    Text = "SCAN", TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold, TextSize = 11,
    AutoButtonColor = false, Active = true, ZIndex = 5,
}, searchCard)
round(scanBtn, 6)

-- Фильтр-бар
local filterBar = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = C.card,
    BorderSizePixel = 0, LayoutOrder = 2, ZIndex = 4,
}, tabScan)
round(filterBar, 8); stroke(filterBar, C.border, 1)

local filterTypes = {
    {key="all", label="Все"}, {key="value", label="Val"},
    {key="text", label="Txt"}, {key="number", label="Чис"},
    {key="string", label="Стр"}, {key="bool", label="Бул"},
}
local filterBtns = {}
local fx = 8
for _, ft in ipairs(filterTypes) do
    local b = mk("TextButton", {
        Size = UDim2.new(0, 38, 0, 22), Position = UDim2.new(0, fx, 0.5, -11),
        BackgroundColor3 = (ft.key == "all") and C.accent or C.card2,
        BorderSizePixel = 0, Text = ft.label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 10,
        AutoButtonColor = false, Active = true, ZIndex = 5,
    }, filterBar)
    round(b, 5)
    filterBtns[ft.key] = b
    b.MouseButton1Click:Connect(function()
        Scanner.TypeFilter = ft.key
        for k, btn in pairs(filterBtns) do
            TweenSvc:Create(btn, TweenInfo.new(0.15), {
                BackgroundColor3 = (k == ft.key) and C.accent or C.card2
            }):Play()
        end
    end)
    fx = fx + 42
end

local foundLabel = mk("TextLabel", {
    Size = UDim2.new(1, -260, 1, 0), Position = UDim2.new(0, 265, 0, 0),
    BackgroundTransparency = 1, Text = "0",
    TextColor3 = C.dim, Font = Enum.Font.GothamSemibold, TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
}, filterBar)

local refreshBtn = mk("TextButton", {
    Size = UDim2.new(0, 26, 0, 22), Position = UDim2.new(1, -60, 0.5, -11),
    BackgroundColor3 = C.card2, BorderSizePixel = 0,
    Text = "R", TextColor3 = C.text,
    Font = Enum.Font.GothamBold, TextSize = 12,
    AutoButtonColor = false, Active = true, ZIndex = 5,
}, filterBar)
round(refreshBtn, 5)

local clearBtn = mk("TextButton", {
    Size = UDim2.new(0, 26, 0, 22), Position = UDim2.new(1, -30, 0.5, -11),
    BackgroundColor3 = C.card2, BorderSizePixel = 0,
    Text = "X", TextColor3 = C.text,
    Font = Enum.Font.GothamBold, TextSize = 12,
    AutoButtonColor = false, Active = true, ZIndex = 5,
}, filterBar)
round(clearBtn, 5)

local resultsCard = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 296), BackgroundColor3 = C.card,
    BorderSizePixel = 0, LayoutOrder = 3, ZIndex = 4,
}, tabScan)
round(resultsCard, 10); stroke(resultsCard, C.border, 1)

local resultsScroll = mk("ScrollingFrame", {
    Size = UDim2.new(1, -8, 1, -8), Position = UDim2.new(0, 4, 0, 4),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent, ZIndex = 5,
}, resultsCard)
pcall(function() resultsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, resultsScroll)

local bottomCard = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 78), BackgroundColor3 = C.card,
    BorderSizePixel = 0, LayoutOrder = 4, ZIndex = 4,
}, tabScan)
round(bottomCard, 10); stroke(bottomCard, C.border, 1)

local newValInput = mk("TextBox", {
    Size = UDim2.new(1, -110, 0, 30), Position = UDim2.new(0, 10, 0, 8),
    BackgroundColor3 = C.card2, BorderSizePixel = 0,
    Text = "", PlaceholderText = "Новое значение / текст...",
    PlaceholderColor3 = C.dim, TextColor3 = C.text,
    Font = Enum.Font.Code, TextSize = 12,
    ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
}, bottomCard)
round(newValInput, 6); pad(newValInput, 6)
stroke(newValInput, C.border, 1)

local setSelBtn = mk("TextButton", {
    Size = UDim2.new(0, 90, 0, 30), Position = UDim2.new(1, -100, 0, 8),
    BackgroundColor3 = C.accent, BorderSizePixel = 0,
    Text = "Установить", TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamSemibold, TextSize = 12,
    AutoButtonColor = false, Active = true, ZIndex = 5,
}, bottomCard)
round(setSelBtn, 6)

local bulkBtn = mk("TextButton", {
    Size = UDim2.new(1, -20, 0, 26), Position = UDim2.new(0, 10, 0, 44),
    BackgroundColor3 = C.card2, BorderSizePixel = 0,
    Text = "Установить ВСЕМ найденным", TextColor3 = C.text,
    Font = Enum.Font.GothamSemibold, TextSize = 11,
    AutoButtonColor = false, Active = true, ZIndex = 5,
}, bottomCard)
round(bulkBtn, 6)

-- Row
local function makeResultRow(entry)
    local inst = entry.inst
    if Scanner.Rows[inst] then return Scanner.Rows[inst] end

    local row = mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.card2,
        BorderSizePixel = 0, Text = "", AutoButtonColor = false,
        Active = true, ClipsDescendants = true, ZIndex = 6,
    }, resultsScroll)
    round(row, 5)
    local rowStroke = stroke(row, C.border, 1)

    local typeShort = "?"
    local typeColor = C.dim
    if entry.editType == "number" then typeShort = "#"; typeColor = C.accent2
    elseif entry.editType == "string" then typeShort = "s"; typeColor = C.gold
    elseif entry.editType == "text" then typeShort = "t"; typeColor = C.cyan
    elseif entry.editType == "bool" then typeShort = "b"; typeColor = C.pink
    elseif entry.editType == "name" then typeShort = "n"; typeColor = C.dim end

    mk("TextLabel", {
        Size = UDim2.new(0, 20, 1, 0), Position = UDim2.new(0, 4, 0, 0),
        BackgroundTransparency = 1, Text = typeShort,
        TextColor3 = typeColor, Font = Enum.Font.Code, TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 7,
    }, row)

    mk("TextLabel", {
        Size = UDim2.new(1, -180, 1, 0), Position = UDim2.new(0, 26, 0, 0),
        BackgroundTransparency = 1, Text = safeTruncate(inst.Name, 22),
        TextColor3 = C.text, Font = Enum.Font.GothamSemibold, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7,
    }, row)

    mk("TextLabel", {
        Size = UDim2.new(0, 70, 1, 0), Position = UDim2.new(1, -180, 0, 0),
        BackgroundTransparency = 1, Text = safeTruncate(inst.ClassName, 11),
        TextColor3 = C.dim, Font = Enum.Font.Code, TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7,
    }, row)

    local valBox = mk("TextBox", {
        Size = UDim2.new(0, 100, 0, 22), Position = UDim2.new(1, -108, 0.5, -11),
        BackgroundColor3 = C.bg, BorderSizePixel = 0,
        Text = safeTruncate(entry.editValue, 20), TextColor3 = C.gold,
        Font = Enum.Font.Code, TextSize = 10,
        ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 7,
    }, row)
    round(valBox, 3); pad(valBox, 3)

    local data = { row = row, valBox = valBox, inst = inst, entry = entry, stroke = rowStroke }
    Scanner.Rows[inst] = data

    valBox.FocusLost:Connect(function()
        setEditableValue(inst, entry.editType, valBox.Text)
        local newVal = getEditableValue(inst)
        valBox.Text = safeTruncate(newVal, 20)
        notify(("Обновлено: %s"):format(inst.Name), C.green)
    end)

    row.MouseButton1Click:Connect(function()
        Scanner.Selected = inst
        for i, d in pairs(Scanner.Rows) do
            if d.stroke then
                d.stroke.Color = (i == inst) and C.accent or C.border
                d.stroke.Thickness = (i == inst) and 2 or 1
            end
        end
    end)

    row.MouseEnter:Connect(function()
        if Scanner.Selected ~= inst then
            TweenSvc:Create(row, TweenInfo.new(0.15), { BackgroundColor3 = C.cardHover }):Play()
        end
    end)
    row.MouseLeave:Connect(function()
        if Scanner.Selected ~= inst then
            TweenSvc:Create(row, TweenInfo.new(0.15), { BackgroundColor3 = C.card2 }):Play()
        end
    end)

    return data
end

local function clearResults()
    for _, data in pairs(Scanner.Rows) do
        if data.row and data.row.Parent then data.row:Destroy() end
    end
    Scanner.Rows = {}
    Scanner.Selected = nil
    Scanner.Found = {}
    foundLabel.Text = "0"
end

local function doScan()
    clearResults()
    local keyword = scanInput.Text or ""
    local results = scanAll(keyword, Scanner.SearchMode, Scanner.TypeFilter)
    Scanner.Found = results
    foundLabel.Text = tostring(#results)
    if #results == 0 then
        notify("Пусто", C.gold)
        return
    end
    for i = 1, math.min(#results, 300) do
        local okR, errR = pcall(makeResultRow, results[i])
        if not okR then warn("[Kaisar] row: "..tostring(errR)) end
    end
    notify(("Найдено: %d"):format(#results), C.green)
end

local function refreshValues()
    local n = 0
    for inst, data in pairs(Scanner.Rows) do
        if inst.Parent and data.valBox and data.valBox.Parent then
            local newVal = getEditableValue(inst)
            pcall(function() data.valBox.Text = safeTruncate(newVal, 20) end)
            n = n + 1
        end
    end
    notify(("Обновлено: %d"):format(n), C.accent2)
end

scanBtn.MouseButton1Click:Connect(doScan)
scanInput.FocusLost:Connect(function(enter) if enter then doScan() end end)
refreshBtn.MouseButton1Click:Connect(refreshValues)
clearBtn.MouseButton1Click:Connect(function() clearResults(); notify("Очищено", C.red) end)

setSelBtn.MouseButton1Click:Connect(function()
    if not Scanner.Selected then notify("Выбери строку", C.gold); return end
    local d = Scanner.Rows[Scanner.Selected]
    if not d then return end
    setEditableValue(Scanner.Selected, d.entry.editType, newValInput.Text)
    local newVal = getEditableValue(Scanner.Selected)
    if d.valBox then d.valBox.Text = safeTruncate(newVal, 20) end
    notify(("Установлено: %s"):format(Scanner.Selected.Name), C.green)
end)

bulkBtn.MouseButton1Click:Connect(function()
    local val = newValInput.Text
    if val == "" then notify("Впиши значение", C.gold); return end
    local n = 0
    for inst, data in pairs(Scanner.Rows) do
        if inst.Parent then
            setEditableValue(inst, data.entry.editType, val)
            local newVal = getEditableValue(inst)
            if data.valBox then data.valBox.Text = safeTruncate(newVal, 20) end
            n = n + 1
        end
    end
    notify(("Установлено %d инстансам"):format(n), C.green)
end)

print("[Kaisar] STEP 17: OK")

-- ═══════ STEP 18: Activate first tab ═══════
print("[Kaisar] STEP 18: activate default tab")
for n, f in pairs(Tabs) do f.Visible = (n == "Anti-AFK") end
for n, data in pairs(TabBtns) do
    local active = (n == "Anti-AFK")
    data.btn.BackgroundColor3 = active and C.card2 or C.card
    data.btn.BackgroundTransparency = active and 0 or 0.3
    data.stroke.Color = active and C.borderHi or C.border
    data.indicator.Visible = active
end
print("[Kaisar] STEP 18: OK")

-- ═══════ STEP 19: Welcome notification ═══════
print("[Kaisar] STEP 19: welcome notification")
pcall(function()
    notify("Kaisar Panel v5 загружен", C.accent)
end)
print("[Kaisar] STEP 19: OK")

end)  -- end of main pcall

print("═══════════════════════════════════════════════")
if ok then
    print("[Kaisar] BOOT COMPLETE ✓")
else
    warn("═══════════════════════════════════════════════")
    warn("[Kaisar] FATAL ERROR: " .. tostring(err))
    warn("═══════════════════════════════════════════════")
    if debug and debug.traceback then
        warn("[Kaisar] Traceback: " .. debug.traceback())
    end
end
print("═══════════════════════════════════════════════")
