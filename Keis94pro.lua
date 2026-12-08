-- Luau, Roblox executor, client-side
-- Цель: Kaisar Panel v6 — Anti-AFK + Speed + Jump + Egg/Pet Dupe + Advanced CE

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local TweenSvc   = game:GetService("TweenService")
local LP         = Players.LocalPlayer
local PlayerGui  = LP:WaitForChild("PlayerGui", 10) or LP:FindFirstChildOfClass("PlayerGui")

if PlayerGui then
    for _, old in ipairs(PlayerGui:GetChildren()) do
        if old:IsA("ScreenGui") and (old.Name == "KaisarPanel" or old.Name == "KaisarProxy") then
            pcall(function() old:Destroy() end)
        end
    end
end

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

local function mk(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do
        pcall(function() o[k] = v end)
    end
    o.Parent = parent
    return o
end
local function round(o, r)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 8); c.Parent = o
end
local function stroke(o, col, th, trans)
    local s = Instance.new("UIStroke")
    s.Color = col or C.border; s.Thickness = th or 1; s.Transparency = trans or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = o
    return s
end
local function pad(o, p, p2)
    local pd = Instance.new("UIPadding")
    pd.PaddingTop = UDim.new(0, p); pd.PaddingBottom = UDim.new(0, p2 or p)
    pd.PaddingLeft = UDim.new(0, p); pd.PaddingRight = UDim.new(0, p2 or p)
    pd.Parent = o
end
local function gradient(o, c1, c2, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(c1, c2); g.Rotation = rot or 90; g.Parent = o
    return g
end
local function safeTruncate(s, n)
    s = tostring(s or "")
    if #s > n then return s:sub(1, n - 3).."..." end
    return s
end

if not PlayerGui then return warn("[Kaisar] PlayerGui нет") end

local gui = Instance.new("ScreenGui")
gui.Name = "KaisarPanel"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
gui.Parent = PlayerGui

local WIN_FULL = UDim2.new(0, 760, 0, 620)
local WIN_MIN  = UDim2.new(0, 760, 0, 52)

local shadow = mk("Frame", {
    Size = WIN_FULL, Position = UDim2.new(0.5, -378, 0.5, -306),
    BackgroundColor3 = Color3.new(0,0,0), BackgroundTransparency = 0.5,
    BorderSizePixel = 0, ZIndex = 0,
}, gui)
round(shadow, 16)

local win = mk("Frame", {
    Size = WIN_FULL, Position = UDim2.new(0.5, -380, 0.5, -310),
    BackgroundColor3 = C.bg, BorderSizePixel = 0, Active = true,
    ClipsDescendants = true, ZIndex = 1,
}, gui)
round(win, 14); stroke(win, C.border, 1)

local bgGrad = mk("Frame", {
    Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = C.bgGrad1,
    BorderSizePixel = 0, ZIndex = 1,
}, win)
round(bgGrad, 14); gradient(bgGrad, C.bgGrad1, C.bgGrad2, 135)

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
    Size = UDim2.new(0, 500, 0, 14), Position = UDim2.new(0, 56, 0, 32),
    BackgroundTransparency = 1, Text = "v6 · anti-afk · speed · jump · egg dupe · advanced CE",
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
    return b
end

local closeBtn    = headerBtn("X", -42, C.red)
local minimizeBtn = headerBtn("-", -80, C.accent)

local minimized = false
local function setMinimized(m)
    minimized = m
    local target = m and WIN_MIN or WIN_FULL
    TweenSvc:Create(win, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { Size = target }):Play()
    TweenSvc:Create(shadow, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { Size = target }):Play()
    minimizeBtn.Text = m and "O" or "-"
end
minimizeBtn.MouseButton1Click:Connect(function() setMinimized(not minimized) end)
closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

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

local function addTab(name, icon, order)
    local btn = mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = C.card,
        BackgroundTransparency = 0.3, BorderSizePixel = 0,
        Text = "", AutoButtonColor = false, Active = true,
        LayoutOrder = order, ZIndex = 3,
    }, sidebar)
    round(btn, 8)
    local st = stroke(btn, C.border, 1)

    mk("TextLabel", {
        Size = UDim2.new(0, 30, 1, 0), Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1, Text = icon, TextColor3 = C.text,
        Font = Enum.Font.GothamBold, TextSize = 14, ZIndex = 4,
    }, btn)

    local lbl = mk("TextLabel", {
        Size = UDim2.new(1, -44, 1, 0), Position = UDim2.new(0, 40, 0, 0),
        BackgroundTransparency = 1, Text = name, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 12,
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
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, scroll)

    Tabs[name] = scroll
    return scroll
end

local function section(parent, titleText, subtitle, order)
    local card = mk("Frame", {
        Size = UDim2.new(1, 0, 0, subtitle and 58 or 42),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
        LayoutOrder = order or 0, ZIndex = 4,
    }, parent)
    round(card, 10); stroke(card, C.border, 1)

    local bar = mk("Frame", {
        Size = UDim2.new(0, 3, 0, 18), Position = UDim2.new(0, 14, 0, 12),
        BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 5,
    }, card)
    round(bar, 2); gradient(bar, C.accent, C.accent2, 90)

    mk("TextLabel", {
        Size = UDim2.new(1, -30, 0, 18), Position = UDim2.new(0, 24, 0, 12),
        BackgroundTransparency = 1, Text = titleText, TextColor3 = C.text,
        Font = Enum.Font.GothamBold, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, card)

    if subtitle then
        mk("TextLabel", {
            Size = UDim2.new(1, -30, 0, 20), Position = UDim2.new(0, 24, 0, 30),
            BackgroundTransparency = 1, Text = subtitle, TextColor3 = C.dim,
            Font = Enum.Font.Gotham, TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, ZIndex = 5,
        }, card)
    end
    return card
end

local function toggle(parent, label, subtitle, initial, callback, order)
    local card = mk("Frame", {
        Size = UDim2.new(1, 0, 0, subtitle and 54 or 44),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
        LayoutOrder = order or 0, ZIndex = 4,
    }, parent)
    round(card, 10); stroke(card, C.border, 1)

    mk("TextLabel", {
        Size = UDim2.new(1, -110, 0, subtitle and 20 or 44),
        Position = UDim2.new(0, 16, 0, subtitle and 8 or 0),
        BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, card)

    if subtitle then
        mk("TextLabel", {
            Size = UDim2.new(1, -110, 0, 20), Position = UDim2.new(0, 16, 0, 26),
            BackgroundTransparency = 1, Text = subtitle, TextColor3 = C.dim,
            Font = Enum.Font.Gotham, TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
        }, card)
    end

    local track = mk("Frame", {
        Size = UDim2.new(0, 44, 0, 24), Position = UDim2.new(1, -60, 0.5, -12),
        BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 5,
    }, card)
    round(track, 12)
    local trSt = stroke(track, C.border, 1)

    local knob = mk("Frame", {
        Size = UDim2.new(0, 18, 0, 18), Position = UDim2.new(0, 3, 0.5, -9),
        BackgroundColor3 = C.dim, BorderSizePixel = 0, ZIndex = 6,
    }, track)
    round(knob, 9)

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
                Position = UDim2.new(1, -21, 0.5, -9),
                BackgroundColor3 = Color3.new(1,1,1),
            }):Play()
        else
            TweenSvc:Create(track, info, { BackgroundColor3 = C.card2 }):Play()
            TweenSvc:Create(trSt, info, { Color = C.border }):Play()
            TweenSvc:Create(knob, info, {
                Position = UDim2.new(0, 3, 0.5, -9),
                BackgroundColor3 = C.dim,
            }):Play()
        end
    end
    refresh(false)

    click.MouseButton1Click:Connect(function()
        state.Value = not state.Value
        refresh(true)
        local ok, err = pcall(callback, state.Value)
        if not ok then warn("[Kaisar] toggle: "..tostring(err)) end
    end)
    return state
end

local function slider(parent, label, minv, maxv, def, callback, order)
    local card = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 66), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 4,
    }, parent)
    round(card, 10); stroke(card, C.border, 1)

    mk("TextLabel", {
        Size = UDim2.new(1, -100, 0, 18), Position = UDim2.new(0, 16, 0, 8),
        BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, card)

    local valLbl = mk("TextLabel", {
        Size = UDim2.new(0, 70, 0, 18), Position = UDim2.new(1, -86, 0, 8),
        BackgroundTransparency = 1, Text = string.format("%.0f", def),
        TextColor3 = C.accent, Font = Enum.Font.GothamBold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 5,
    }, card)

    local track = mk("Frame", {
        Size = UDim2.new(1, -32, 0, 6), Position = UDim2.new(0, 16, 0, 44),
        BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 5,
    }, card)
    round(track, 3)

    local fill = mk("Frame", {
        Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.accent,
        BorderSizePixel = 0, ZIndex = 6,
    }, track)
    round(fill, 3); gradient(fill, C.accent, C.accent2, 0)

    local knob = mk("Frame", {
        Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new(0, -7, 0.5, -7),
        BackgroundColor3 = Color3.new(1,1,1), BorderSizePixel = 0, ZIndex = 7,
    }, track)
    round(knob, 7)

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
        TweenSvc:Create(knob, TweenInfo.new(0.05), { Position = UDim2.new(pct, -7, 0.5, -7) }):Play()
        valLbl.Text = string.format("%.0f", val)
        local ok, err = pcall(callback, val)
        if not ok then warn("[Kaisar] slider: "..tostring(err)) end
    end
    do
        local pct = (def - minv) / (maxv - minv)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, -7, 0.5, -7)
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
        Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.card2,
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
        local ok, err = pcall(callback)
        if not ok then warn("[Kaisar] button: "..tostring(err)) end
    end)
    return b
end

local notifHost = mk("Frame", {
    Size = UDim2.new(0, 300, 0, 100), Position = UDim2.new(1, -320, 0, 60),
    BackgroundTransparency = 1, ZIndex = 20,
}, gui)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, notifHost)

local function notify(text, color)
    local card = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 38), Position = UDim2.new(1, 320, 0, 0),
        BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 21,
    }, notifHost)
    round(card, 8); stroke(card, color or C.accent, 1, 0.3)

    local bar = mk("Frame", {
        Size = UDim2.new(0, 3, 0, 22), Position = UDim2.new(0, 8, 0.5, -11),
        BackgroundColor3 = color or C.accent, BorderSizePixel = 0, ZIndex = 22,
    }, card)
    round(bar, 2)

    mk("TextLabel", {
        Size = UDim2.new(1, -24, 1, 0), Position = UDim2.new(0, 20, 0, 0),
        BackgroundTransparency = 1, Text = text, TextColor3 = C.text,
        Font = Enum.Font.GothamMedium, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, ZIndex = 22,
    }, card)

    TweenSvc:Create(card, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, 0, 0, 0),
    }):Play()
    task.delay(3, function()
        TweenSvc:Create(card, TweenInfo.new(0.3), {
            Position = UDim2.new(1, 320, 0, 0), BackgroundTransparency = 1,
        }):Play()
        task.wait(0.3)
        if card then card:Destroy() end
    end)
end

-- ═══════════════════════════════════════════════════════════
-- МОДУЛИ
-- ═══════════════════════════════════════════════════════════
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

-- ═══════════════════════════════════════════════════════════
-- TAB: Anti-AFK / Speed / Jump
-- ═══════════════════════════════════════════════════════════
local tabAntiAFK = addTab("Anti-AFK", "🛡", 1)
section(tabAntiAFK, "Anti-AFK", "Обход кика за неактивность", 1)
toggle(tabAntiAFK, "Активировать", "VirtualUser при Idled", false, setAntiAFK, 2)

local tabSpeed = addTab("Speed", "S", 2)
section(tabSpeed, "Speedhack", "WalkSpeed через Heartbeat", 1)
local speedSlider = slider(tabSpeed, "WalkSpeed", 16, 500, 50, function(v)
    if Speed.on then setSpeed(true, v) end
end, 2)
toggle(tabSpeed, "Активировать", nil, false, function(on)
    setSpeed(on, speedSlider.Value)
end, 3)

local tabJump = addTab("Jump", "J", 3)
section(tabJump, "Jumphack", "Высота прыжка", 1)
local jumpSlider = slider(tabJump, "JumpPower", 50, 1000, 200, function(v)
    if Jump.on then setJump(true, v) end
end, 2)
toggle(tabJump, "Активировать", nil, false, function(on)
    setJump(on, jumpSlider.Value)
end, 3)

-- ═══════════════════════════════════════════════════════════
-- TAB: EGG DUPE (Steal an Egg)
-- ═══════════════════════════════════════════════════════════
local tabEgg = addTab("Egg Dupe", "E", 4)

local EggState = {
    Found = {},
    Rows = {},
    Filter = "",
    RenameMode = "keep",  -- keep | random | custom
    CustomName = "Clone_",
}

local EGG_KEYWORDS = {
    "egg", "pet", "monster", "animal", "creature", "chick",
    "chicken", "dragon", "unicorn", "phoenix", "slime",
    "cat", "dog", "bird", "fish", "beast", "mob",
}

local function isEggOrPet(inst)
    local lname = string.lower(inst.Name)
    for _, kw in ipairs(EGG_KEYWORDS) do
        if string.find(lname, kw, 1, true) then
            return true
        end
    end
    return false
end

local function getBackpack() return LP:FindFirstChildOfClass("Backpack") end
local function getChar() return LP.Character end

local function scanEggs()
    EggState.Found = {}
    local roots = { getBackpack(), getChar() }
    for _, root in ipairs(roots) do
        if root then
            for _, child in ipairs(root:GetChildren()) do
                if (child:IsA("Tool") or child:IsA("Model") or child:IsA("Accessory")) and isEggOrPet(child) then
                    table.insert(EggState.Found, child)
                end
            end
        end
    end
    return EggState.Found
end

-- Поиск RemoteEvent'ов для спама
local function findEggRemotes()
    local remotes = {}
    local RS = game:GetService("ReplicatedStorage")
    local roots = { RS, LP }
    for _, root in ipairs(roots) do
        local ok, desc = pcall(function() return root:GetDescendants() end)
        if ok and desc then
            for _, obj in ipairs(desc) do
                if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
                    local ln = string.lower(obj.Name)
                    if ln:find("egg") or ln:find("hatch") or ln:find("claim")
                       or ln:find("pet") or ln:find("steal") or ln:find("collect")
                       or ln:find("obtain") or ln:find("reward") then
                        table.insert(remotes, obj)
                    end
                end
            end
        end
    end
    return remotes
end

-- Клон яйца с новым именем
local function cloneEgg(inst, newName)
    local bp = getBackpack()
    if not bp then return false, "Backpack нет" end
    local ok, clone = pcall(function() return inst:Clone() end)
    if not ok or not clone then return false, "clone fail" end
    if newName and newName ~= "" then
        pcall(function() clone.Name = newName end)
    end
    clone.Parent = bp
    return true, clone.Name
end

-- Массовый клон всех найденных яиц
local function cloneAllEggs()
    local bp = getBackpack()
    if not bp then return 0 end
    local n = 0
    for _, inst in ipairs(EggState.Found) do
        if inst and inst.Parent then
            local newName
            if EggState.RenameMode == "random" then
                newName = inst.Name.."_"..tostring(math.random(1000, 9999))
            elseif EggState.RenameMode == "custom" then
                newName = EggState.CustomName..tostring(math.random(1000, 9999))
            end
            local ok = cloneEgg(inst, newName)
            if ok then n += 1 end
        end
    end
    return n
end

-- Спам ремоутов
local function spamEggRemotes(iterations, delay)
    local remotes = findEggRemotes()
    if #remotes == 0 then return 0, "нет ремоутов" end
    iterations = iterations or 20
    delay = delay or 0.05
    task.spawn(function()
        for _, remote in ipairs(remotes) do
            for i = 1, iterations do
                pcall(function()
                    if remote:IsA("RemoteEvent") then
                        remote:FireServer()
                    elseif remote:IsA("RemoteFunction") then
                        remote:InvokeServer()
                    end
                end)
                task.wait(delay)
            end
        end
    end)
    return #remotes, ("спам x%d на %d ремоутах"):format(iterations, #remotes)
end

-- UI
section(tabEgg, "Сканер яиц и монстров", "Ищет в Backpack/Character всё с egg/pet/monster/animal", 1)

local scanEggsBtn = button(tabEgg, "Сканировать яйца и монстров", C.accent, function()
    local found = scanEggs()
    notify(("Найдено: %d"):format(#found), C.green)
    refreshEggList()
end, 2)

local eggFoundLabel = mk("TextLabel", {
    Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1,
    Text = "Нажми Сканировать", TextColor3 = C.dim,
    Font = Enum.Font.GothamMedium, TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    LayoutOrder = 3, ZIndex = 5,
}, tabEgg)
pad(eggFoundLabel, 4)

local eggListCard = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 220), BackgroundColor3 = C.card,
    BorderSizePixel = 0, LayoutOrder = 4, ZIndex = 4,
}, tabEgg)
round(eggListCard, 10); stroke(eggListCard, C.border, 1)

local eggScroll = mk("ScrollingFrame", {
    Size = UDim2.new(1, -8, 1, -8), Position = UDim2.new(0, 4, 0, 4),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent, ZIndex = 5,
}, eggListCard)
pcall(function() eggScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, eggScroll)

local function refreshEggList()
    for _, c in ipairs(eggScroll:GetChildren()) do
        if c:IsA("TextButton") or c:IsA("Frame") then c:Destroy() end
    end
    eggState_Rows = {}
    if #EggState.Found == 0 then
        eggFoundLabel.Text = "Ничего не найдено"
        return
    end
    eggFoundLabel.Text = ("Найдено: %d"):format(#EggState.Found)
    for _, inst in ipairs(EggState.Found) do
        if inst and inst.Parent then
            local row = mk("TextButton", {
                Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = C.card2,
                BorderSizePixel = 0, Text = "", AutoButtonColor = false,
                Active = true, ZIndex = 6,
            }, eggScroll)
            round(row, 4); stroke(row, C.border, 1)

            mk("TextLabel", {
                Size = UDim2.new(0.6, 0, 1, 0), Position = UDim2.new(0, 8, 0, 0),
                BackgroundTransparency = 1, Text = safeTruncate(inst.Name, 30),
                TextColor3 = C.text, Font = Enum.Font.GothamSemibold, TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7,
            }, row)

            mk("TextLabel", {
                Size = UDim2.new(0.25, 0, 1, 0), Position = UDim2.new(0.6, 0, 0, 0),
                BackgroundTransparency = 1, Text = inst.ClassName,
                TextColor3 = C.dim, Font = Enum.Font.Code, TextSize = 9,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7,
            }, row)

            local cloneBtn = mk("TextButton", {
                Size = UDim2.new(0, 80, 0, 22), Position = UDim2.new(1, -88, 0.5, -11),
                BackgroundColor3 = C.accent, BorderSizePixel = 0,
                Text = "Дюп", TextColor3 = Color3.new(1,1,1),
                Font = Enum.Font.GothamBold, TextSize = 10,
                AutoButtonColor = false, Active = true, ZIndex = 7,
            }, row)
            round(cloneBtn, 4)

            cloneBtn.MouseButton1Click:Connect(function()
                local newName
                if EggState.RenameMode == "random" then
                    newName = inst.Name.."_"..tostring(math.random(1000, 9999))
                elseif EggState.RenameMode == "custom" then
                    newName = EggState.CustomName..tostring(math.random(1000, 9999))
                end
                local ok, name = cloneEgg(inst, newName)
                if ok then notify(("Дюп: %s"):format(name), C.green)
                else notify("Ошибка: "..tostring(name), C.red) end
            end)
        end
    end
end

local eggState_Rows = {}

section(tabEgg, "Настройки имени клона", nil, 5)

local renameModeRow = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = C.card,
    BorderSizePixel = 0, LayoutOrder = 6, ZIndex = 4,
}, tabEgg)
round(renameModeRow, 8); stroke(renameModeRow, C.border, 1)

local renameModeBtns = {}
local renameModes = {
    {key="keep", label="Оригинал"},
    {key="random", label="Random"},
    {key="custom", label="Custom"},
}
local rx = 8
for _, rm in ipairs(renameModes) do
    local b = mk("TextButton", {
        Size = UDim2.new(0, 80, 0, 22), Position = UDim2.new(0, rx, 0.5, -11),
        BackgroundColor3 = (rm.key == "keep") and C.accent or C.card2,
        BorderSizePixel = 0, Text = rm.label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 10,
        AutoButtonColor = false, Active = true, ZIndex = 5,
    }, renameModeRow)
    round(b, 4)
    renameModeBtns[rm.key] = b
    b.MouseButton1Click:Connect(function()
        EggState.RenameMode = rm.key
        for k, btn in pairs(renameModeBtns) do
            TweenSvc:Create(btn, TweenInfo.new(0.15), {
                BackgroundColor3 = (k == rm.key) and C.accent or C.card2
            }):Play()
        end
    end)
    rx = rx + 86
end

local customNameInput = mk("TextBox", {
    Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.card2,
    BorderSizePixel = 0, Text = "Clone_", PlaceholderText = "Префикс custom",
    PlaceholderColor3 = C.dim, TextColor3 = C.text,
    Font = Enum.Font.Code, TextSize = 11,
    ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
    LayoutOrder = 7, ZIndex = 5,
}, tabEgg)
round(customNameInput, 6); pad(customNameInput, 6); stroke(customNameInput, C.border, 1)
customNameInput.FocusLost:Connect(function()
    EggState.CustomName = customNameInput.Text
end)

section(tabEgg, "Массовый дюп", "Клонирует ВСЕ найденные яйца в Backpack", 8)

button(tabEgg, "Дюпнуть ВСЁ найденное", C.green, function()
    if #EggState.Found == 0 then notify("Сначала Сканировать", C.gold); return end
    local n = cloneAllEggs()
    notify(("Клонировано: %d"):format(n), C.green)
end, 9)

section(tabEgg, "Серверный дюп (race condition)", "Спам RemoteEvent с egg/hatch/claim/pet", 10)

local spamCountSlider = slider(tabEgg, "Спам вызовов", 5, 100, 20, function() end, 11)

button(tabEgg, "Спам RemoteEvent x N", C.red, function()
    local n, msg = spamEggRemotes(math.floor(spamCountSlider.Value), 0.05)
    if n == 0 then notify(msg, C.gold)
    else notify(msg, C.green) end
end, 12)

button(tabEgg, "Показать найденные ремоуты", nil, function()
    local remotes = findEggRemotes()
    if #remotes == 0 then notify("Ремоутов нет", C.gold); return end
    notify(("Найдено: %d (смотри консоль)"):format(#remotes), C.cyan)
    for _, r in ipairs(remotes) do
        print("[EggRemote]", r:GetFullName(), r.ClassName)
    end
end, 13)

-- ═══════════════════════════════════════════════════════════
-- TAB: SCANNER (Advanced Cheat Engine)
-- ═══════════════════════════════════════════════════════════
local tabScan = addTab("Scanner", "🔍", 5)

local Scanner = {
    Found = {},
    Rows = {},
    Selected = nil,
    SearchMode = "name",
    TypeFilter = "all",
}

local function getEditableValue(inst)
    if inst:IsA("IntValue") or inst:IsA("NumberValue") then
        return tostring(inst.Value), "number"
    elseif inst:IsA("StringValue") then
        return inst.Value, "string"
    elseif inst:IsA("BoolValue") then
        return tostring(inst.Value), "bool"
    elseif inst:IsA("TextLabel") or inst:IsA("TextBox") or inst:IsA("TextButton") then
        return inst.Text, "text"
    else
        return inst.Name, "name"
    end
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
    if filter == "value" then return inst:IsA("ValueBase") end
    if filter == "text" then
        return inst:IsA("TextLabel") or inst:IsA("TextBox")
            or inst:IsA("TextButton") or inst:IsA("StringValue")
    end
    if filter == "number" then return editType == "number" end
    if filter == "string" then return editType == "string" or editType == "text" end
    if filter == "bool" then return editType == "bool" end
    return true
end

local function scanAll(keyword, mode, typeFilter)
    local results = {}
    local kw = string.lower(keyword or "")
    local RS = game:GetService("ReplicatedStorage")
    local RF = game:GetService("ReplicatedFirst")
    local roots = {workspace, RS, RF, LP}
    for _, root in ipairs(roots) do
        local ok, desc = pcall(function() return root:GetDescendants() end)
        if ok and desc then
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
                            match = inst:IsA("TextLabel") or inst:IsA("TextBox") or inst:IsA("StringValue")
                        elseif kw == "value" then
                            match = inst:IsA("ValueBase")
                        elseif kw == "name" then match = true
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

-- Поиск
local searchCard = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = C.card,
    BorderSizePixel = 0, LayoutOrder = 1, ZIndex = 4,
}, tabScan)
round(searchCard, 10); stroke(searchCard, C.border, 1)

local modeButtons = {}
local modeLabels = { name = "Имя", value = "Знач", property = "Свой" }
local modeX = 8
for _, key in ipairs({"name", "value", "property"}) do
    local b = mk("TextButton", {
        Size = UDim2.new(0, 50, 0, 22), Position = UDim2.new(0, modeX, 0.5, -11),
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
    modeX = modeX + 54
end

local scanInput = mk("TextBox", {
    Size = UDim2.new(1, -260, 0, 28), Position = UDim2.new(0, 178, 0.5, -14),
    BackgroundColor3 = C.card2, BorderSizePixel = 0,
    Text = "", PlaceholderText = "Поиск...",
    PlaceholderColor3 = C.dim, TextColor3 = C.text,
    Font = Enum.Font.Code, TextSize = 11,
    ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
}, searchCard)
round(scanInput, 6); pad(scanInput, 6); stroke(scanInput, C.border, 1)

local scanBtn = mk("TextButton", {
    Size = UDim2.new(0, 60, 0, 28), Position = UDim2.new(1, -68, 0.5, -14),
    BackgroundColor3 = C.accent, BorderSizePixel = 0,
    Text = "SCAN", TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold, TextSize = 11,
    AutoButtonColor = false, Active = true, ZIndex = 5,
}, searchCard)
round(scanBtn, 6)

-- Filter
local filterBar = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.card,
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
        Size = UDim2.new(0, 36, 0, 20), Position = UDim2.new(0, fx, 0.5, -10),
        BackgroundColor3 = (ft.key == "all") and C.accent or C.card2,
        BorderSizePixel = 0, Text = ft.label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 9,
        AutoButtonColor = false, Active = true, ZIndex = 5,
    }, filterBar)
    round(b, 4)
    filterBtns[ft.key] = b
    b.MouseButton1Click:Connect(function()
        Scanner.TypeFilter = ft.key
        for k, btn in pairs(filterBtns) do
            TweenSvc:Create(btn, TweenInfo.new(0.15), {
                BackgroundColor3 = (k == ft.key) and C.accent or C.card2
            }):Play()
        end
    end)
    fx = fx + 40
end

local foundLabel = mk("TextLabel", {
    Size = UDim2.new(1, -260, 1, 0), Position = UDim2.new(0, 260, 0, 0),
    BackgroundTransparency = 1, Text = "0",
    TextColor3 = C.dim, Font = Enum.Font.GothamSemibold, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
}, filterBar)

local refreshBtn = mk("TextButton", {
    Size = UDim2.new(0, 24, 0, 20), Position = UDim2.new(1, -54, 0.5, -10),
    BackgroundColor3 = C.card2, BorderSizePixel = 0,
    Text = "R", TextColor3 = C.text,
    Font = Enum.Font.GothamBold, TextSize = 10,
    AutoButtonColor = false, Active = true, ZIndex = 5,
}, filterBar)
round(refreshBtn, 4)

local clearBtn = mk("TextButton", {
    Size = UDim2.new(0, 24, 0, 20), Position = UDim2.new(1, -28, 0.5, -10),
    BackgroundColor3 = C.card2, BorderSizePixel = 0,
    Text = "X", TextColor3 = C.text,
    Font = Enum.Font.GothamBold, TextSize = 10,
    AutoButtonColor = false, Active = true, ZIndex = 5,
}, filterBar)
round(clearBtn, 4)

-- Results
local resultsCard = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 300), BackgroundColor3 = C.card,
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

-- Bottom
local bottomCard = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 76), BackgroundColor3 = C.card,
    BorderSizePixel = 0, LayoutOrder = 4, ZIndex = 4,
}, tabScan)
round(bottomCard, 10); stroke(bottomCard, C.border, 1)

local newValInput = mk("TextBox", {
    Size = UDim2.new(1, -110, 0, 28), Position = UDim2.new(0, 10, 0, 8),
    BackgroundColor3 = C.card2, BorderSizePixel = 0,
    Text = "", PlaceholderText = "Новое значение...",
    PlaceholderColor3 = C.dim, TextColor3 = C.text,
    Font = Enum.Font.Code, TextSize = 11,
    ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
}, bottomCard)
round(newValInput, 6); pad(newValInput, 6); stroke(newValInput, C.border, 1)

local setSelBtn = mk("TextButton", {
    Size = UDim2.new(0, 90, 0, 28), Position = UDim2.new(1, -100, 0, 8),
    BackgroundColor3 = C.accent, BorderSizePixel = 0,
    Text = "Установить", TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamSemibold, TextSize = 11,
    AutoButtonColor = false, Active = true, ZIndex = 5,
}, bottomCard)
round(setSelBtn, 6)

local bulkBtn = mk("TextButton", {
    Size = UDim2.new(1, -20, 0, 26), Position = UDim2.new(0, 10, 0, 42),
    BackgroundColor3 = C.card2, BorderSizePixel = 0,
    Text = "Установить ВСЕМ найденным", TextColor3 = C.text,
    Font = Enum.Font.GothamSemibold, TextSize = 11,
    AutoButtonColor = false, Active = true, ZIndex = 5,
}, bottomCard)
round(bulkBtn, 6)

-- ───── Панель деталей (всплывающая) ─────
local detailPanel = mk("Frame", {
    Size = UDim2.new(0, 360, 0, 400),
    Position = UDim2.new(0.5, -180, 0.5, -200),
    BackgroundColor3 = C.card, BorderSizePixel = 0,
    ZIndex = 50, Visible = false, Active = true,
}, gui)
round(detailPanel, 12); stroke(detailPanel, C.accent, 2)

local detailHeader = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = C.accent,
    BorderSizePixel = 0, ZIndex = 51,
}, detailPanel)
round(detailHeader, 12)
mk("UIPadding", { PaddingBottom = UDim.new(0, 12) }, detailHeader)

local detailTitle = mk("TextLabel", {
    Size = UDim2.new(1, -50, 1, 0), Position = UDim2.new(0, 12, 0, 0),
    BackgroundTransparency = 1, Text = "Details",
    TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 52,
}, detailHeader)

local detailClose = mk("TextButton", {
    Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(1, -32, 0.5, -14),
    BackgroundColor3 = C.red, BorderSizePixel = 0,
    Text = "X", TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold, TextSize = 14,
    AutoButtonColor = false, Active = true, ZIndex = 52,
}, detailHeader)
round(detailClose, 6)
detailClose.MouseButton1Click:Connect(function() detailPanel.Visible = false end)

local detailScroll = mk("ScrollingFrame", {
    Size = UDim2.new(1, -12, 1, -44), Position = UDim2.new(0, 6, 0, 40),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ScrollBarThickness = 4, ScrollBarImageColor3 = C.accent, ZIndex = 52,
}, detailPanel)
pcall(function() detailScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }, detailScroll)

local function clearDetail()
    for _, c in ipairs(detailScroll:GetChildren()) do
        if not c:IsA("UIListLayout") then c:Destroy() end
    end
end

local function detailRow(label, value, editable, onChange)
    local f = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = C.bg2 or C.card2,
        BorderSizePixel = 0, ZIndex = 53,
    }, detailScroll)
    round(f, 4); stroke(f, C.border, 1)

    mk("TextLabel", {
        Size = UDim2.new(0, 110, 1, 0), Position = UDim2.new(0, 6, 0, 0),
        BackgroundTransparency = 1, Text = label, TextColor3 = C.dim,
        Font = Enum.Font.GothamMedium, TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 54,
    }, f)

    if editable then
        local tb = mk("TextBox", {
            Size = UDim2.new(1, -120, 0, 24), Position = UDim2.new(0, 116, 0.5, -12),
            BackgroundColor3 = C.bg, BorderSizePixel = 0,
            Text = safeTruncate(value, 40), TextColor3 = C.gold,
            Font = Enum.Font.Code, TextSize = 10,
            ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 54,
        }, f)
        round(tb, 3); pad(tb, 4)
        tb.FocusLost:Connect(function()
            onChange(tb.Text)
        end)
    else
        mk("TextLabel", {
            Size = UDim2.new(1, -120, 1, 0), Position = UDim2.new(0, 116, 0, 0),
            BackgroundTransparency = 1, Text = safeTruncate(value, 50),
            TextColor3 = C.text, Font = Enum.Font.Code, TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, ZIndex = 54,
        }, f)
    end
end

local function openDetails(inst)
    detailPanel.Visible = true
    clearDetail()

    detailTitle.Text = "Details: "..safeTruncate(inst.Name, 20)

    -- Full hash (путь)
    detailRow("Hash (path)", inst:GetFullName(), false)
    detailRow("ClassName", inst.ClassName, false)
    detailRow("Name", inst.Name, true, function(v)
        pcall(function() inst.Name = v end)
        notify("Name -> "..v, C.green)
    end)

    -- Значение / текст
    local editValue, editType = getEditableValue(inst)
    if editType == "number" or editType == "string" or editType == "bool" or editType == "text" then
        detailRow("Value/Text", tostring(editValue), true, function(v)
            setEditableValue(inst, editType, v)
            local nv = getEditableValue(inst)
            notify("Обновлено: "..safeTruncate(nv, 30), C.green)
        end)
    end

    -- Все свойства (первые 30)
    local counted = 0
    for k, v in pairs(inst) do
        if counted >= 30 then break end
        if type(k) == "string" and k ~= "Parent" then
            local ok, strVal = pcall(function() return tostring(v) end)
            if ok and strVal then
                local editable = false
                local setter = nil
                if type(v) == "string" or type(v) == "number" or type(v) == "boolean" then
                    editable = true
                    setter = function(nv)
                        pcall(function()
                            if type(v) == "number" then inst[k] = tonumber(nv) or v
                            elseif type(v) == "boolean" then inst[k] = (nv:lower() == "true")
                            else inst[k] = nv end
                        end)
                        notify(k.." обновлено", C.green)
                    end
                end
                detailRow(k, strVal, editable, setter)
                counted += 1
            end
        end
    end
end

-- Row
local function makeResultRow(entry)
    local inst = entry.inst
    if Scanner.Rows[inst] then return Scanner.Rows[inst] end

    local row = mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.card2,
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

    -- Hash (path) — короткий
    local fullPath = inst:GetFullName()
    local shortHash = fullPath
    if #shortHash > 30 then
        shortHash = "…"..shortHash:sub(#shortHash - 27)
    end

    mk("TextLabel", {
        Size = UDim2.new(0.35, 0, 1, 0), Position = UDim2.new(0, 26, 0, 0),
        BackgroundTransparency = 1, Text = shortHash,
        TextColor3 = C.dim, Font = Enum.Font.Code, TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7,
    }, row)

    mk("TextLabel", {
        Size = UDim2.new(0.25, 0, 1, 0), Position = UDim2.new(0.35, 0, 0, 0),
        BackgroundTransparency = 1, Text = safeTruncate(inst.ClassName, 12),
        TextColor3 = C.accent2, Font = Enum.Font.Code, TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7,
    }, row)

    local detailBtn = mk("TextButton", {
        Size = UDim2.new(0, 22, 0, 22), Position = UDim2.new(1, -110, 0.5, -11),
        BackgroundColor3 = C.accent, BorderSizePixel = 0,
        Text = "i", TextColor3 = Color3.new(1,1,1),
        Font = Enum.Font.GothamBold, TextSize = 12,
        AutoButtonColor = false, Active = true, ZIndex = 7,
    }, row)
    round(detailBtn, 4)
    detailBtn.MouseButton1Click:Connect(function()
        openDetails(inst)
    end)

    local valBox = mk("TextBox", {
        Size = UDim2.new(0, 80, 0, 22), Position = UDim2.new(1, -84, 0.5, -11),
        BackgroundColor3 = C.bg, BorderSizePixel = 0,
        Text = safeTruncate(entry.editValue, 14), TextColor3 = C.gold,
        Font = Enum.Font.Code, TextSize = 10,
        ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 7,
    }, row)
    round(valBox, 3); pad(valBox, 3)

    local data = { row = row, valBox = valBox, inst = inst, entry = entry, stroke = rowStroke }
    Scanner.Rows[inst] = data

    valBox.FocusLost:Connect(function()
        setEditableValue(inst, entry.editType, valBox.Text)
        local newVal = getEditableValue(inst)
        valBox.Text = safeTruncate(newVal, 14)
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
            pcall(function() data.valBox.Text = safeTruncate(newVal, 14) end)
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
    if d.valBox then d.valBox.Text = safeTruncate(newVal, 14) end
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
            if data.valBox then data.valBox.Text = safeTruncate(newVal, 14) end
            n = n + 1
        end
    end
    notify(("Установлено %d инстансам"):format(n), C.green)
end)

-- ═══════════════════════════════════════════════════════════
-- START
-- ═══════════════════════════════════════════════════════════
for n, f in pairs(Tabs) do f.Visible = (n == "Anti-AFK") end
for n, data in pairs(TabBtns) do
    local active = (n == "Anti-AFK")
    data.btn.BackgroundColor3 = active and C.card2 or C.card
    data.btn.BackgroundTransparency = active and 0 or 0.3
    data.stroke.Color = active and C.borderHi or C.border
    data.indicator.Visible = active
end

notify("Kaisar Panel v6 загружен", C.accent)
task.delay(0.4, function()
    notify("Egg Dupe -> Сканировать яйца и монстров", C.green)
end)
task.delay(0.8, function()
    notify("Scanner -> кнопка 'i' у строки = все свойства", C.cyan)
end)
