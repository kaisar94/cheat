-- Luau, Roblox executor, client-side
-- Цель: Kaisar Panel v8 — исправленный запуск + Data Manager (TextButton rows)

print("[Kaisar] BOOT START")
local ok, err = pcall(function()

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local TweenSvc   = game:GetService("TweenService")
local RS         = game:GetService("ReplicatedStorage")
local LP         = Players.LocalPlayer
local PlayerGui  = LP:FindFirstChildOfClass("PlayerGui")

print("[Kaisar] STEP 1: PlayerGui =", PlayerGui)
if not PlayerGui then error("PlayerGui not found") end

for _, old in ipairs(PlayerGui:GetChildren()) do
    if old:IsA("ScreenGui") and (old.Name == "KaisarPanel" or old.Name == "KaisarProxy") then
        pcall(function() old:Destroy() end)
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
    for k, v in pairs(props) do pcall(function() o[k] = v end) end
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

print("[Kaisar] STEP 2: helpers done")

local gui = Instance.new("ScreenGui")
gui.Name = "KaisarPanel"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
gui.Parent = PlayerGui

local WIN_FULL = UDim2.new(0, 780, 0, 640)
local WIN_MIN  = UDim2.new(0, 780, 0, 52)

local shadow = mk("Frame", {
    Size = WIN_FULL, Position = UDim2.new(0.5, -388, 0.5, -316),
    BackgroundColor3 = Color3.new(0,0,0), BackgroundTransparency = 0.5,
    BorderSizePixel = 0, ZIndex = 0,
}, gui)
round(shadow, 16)

local win = mk("Frame", {
    Size = WIN_FULL, Position = UDim2.new(0.5, -390, 0.5, -320),
    BackgroundColor3 = C.bg, BorderSizePixel = 0, Active = true,
    ClipsDescendants = true, ZIndex = 1,
}, gui)
round(win, 14); stroke(win, C.border, 1)

print("[Kaisar] STEP 3: window created")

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
    BackgroundTransparency = 1, Text = "Kaisar Panel v8",
    TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 17,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
}, header)

mk("TextLabel", {
    Size = UDim2.new(0, 500, 0, 14), Position = UDim2.new(0, 56, 0, 32),
    BackgroundTransparency = 1, Text = "anti-afk · speed · jump · dupe · exploits · data manager · eggs",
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
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }, sidebar)

local content = mk("Frame", {
    Size = UDim2.new(1, -180, 1, -68), Position = UDim2.new(0, 168, 0, 60),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    ClipsDescendants = true, ZIndex = 2,
}, win)

local Tabs, TabBtns = {}, {}

local function addTab(name, icon, order)
    local btn = mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.card,
        BackgroundTransparency = 0.3, BorderSizePixel = 0,
        Text = "", AutoButtonColor = false, Active = true,
        LayoutOrder = order, ZIndex = 3,
    }, sidebar)
    round(btn, 8)
    local st = stroke(btn, C.border, 1)

    mk("TextLabel", {
        Size = UDim2.new(0, 26, 1, 0), Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1, Text = icon, TextColor3 = C.text,
        Font = Enum.Font.GothamBold, TextSize = 13, ZIndex = 4,
    }, btn)

    local lbl = mk("TextLabel", {
        Size = UDim2.new(1, -40, 1, 0), Position = UDim2.new(0, 38, 0, 0),
        BackgroundTransparency = 1, Text = name, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 11,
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

print("[Kaisar] STEP 4: addTab ready")

local function section(parent, titleText, subtitle, order)
    local card = mk("Frame", {
        Size = UDim2.new(1, 0, 0, subtitle and 56 or 40),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
        LayoutOrder = order or 0, ZIndex = 4,
    }, parent)
    round(card, 10); stroke(card, C.border, 1)
    local bar = mk("Frame", {
        Size = UDim2.new(0, 3, 0, 16), Position = UDim2.new(0, 14, 0, 12),
        BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 5,
    }, card)
    round(bar, 2); gradient(bar, C.accent, C.accent2, 90)
    mk("TextLabel", {
        Size = UDim2.new(1, -30, 0, 16), Position = UDim2.new(0, 24, 0, 12),
        BackgroundTransparency = 1, Text = titleText, TextColor3 = C.text,
        Font = Enum.Font.GothamBold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, card)
    if subtitle then
        mk("TextLabel", {
            Size = UDim2.new(1, -30, 0, 18), Position = UDim2.new(0, 24, 0, 28),
            BackgroundTransparency = 1, Text = subtitle, TextColor3 = C.dim,
            Font = Enum.Font.Gotham, TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, ZIndex = 5,
        }, card)
    end
    return card
end

local function toggle(parent, label, subtitle, initial, callback, order)
    local card = mk("Frame", {
        Size = UDim2.new(1, 0, 0, subtitle and 52 or 42),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
        LayoutOrder = order or 0, ZIndex = 4,
    }, parent)
    round(card, 10); stroke(card, C.border, 1)
    mk("TextLabel", {
        Size = UDim2.new(1, -110, 0, subtitle and 20 or 42),
        Position = UDim2.new(0, 16, 0, subtitle and 6 or 0),
        BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, card)
    if subtitle then
        mk("TextLabel", {
            Size = UDim2.new(1, -110, 0, 18), Position = UDim2.new(0, 16, 0, 24),
            BackgroundTransparency = 1, Text = subtitle, TextColor3 = C.dim,
            Font = Enum.Font.Gotham, TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
        }, card)
    end
    local track = mk("Frame", {
        Size = UDim2.new(0, 44, 0, 22), Position = UDim2.new(1, -58, 0.5, -11),
        BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 5,
    }, card)
    round(track, 11)
    local trSt = stroke(track, C.border, 1)
    local knob = mk("Frame", {
        Size = UDim2.new(0, 16, 0, 16), Position = UDim2.new(0, 3, 0.5, -8),
        BackgroundColor3 = C.dim, BorderSizePixel = 0, ZIndex = 6,
    }, track)
    round(knob, 8)
    local click = mk("TextButton", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false, Active = true, ZIndex = 7,
    }, card)
    local state = { Value = initial or false }
    local function refresh(animated)
        local info = TweenInfo.new(animated and 0.2 or 0.01, Enum.EasingStyle.Quad)
        if state.Value then
            TweenSvc:Create(track, info, { BackgroundColor3 = C.green }):Play()
            TweenSvc:Create(trSt, info, { Color = C.green }):Play()
            TweenSvc:Create(knob, info, {
                Position = UDim2.new(1, -19, 0.5, -8),
                BackgroundColor3 = Color3.new(1,1,1),
            }):Play()
        else
            TweenSvc:Create(track, info, { BackgroundColor3 = C.card2 }):Play()
            TweenSvc:Create(trSt, info, { Color = C.border }):Play()
            TweenSvc:Create(knob, info, {
                Position = UDim2.new(0, 3, 0.5, -8),
                BackgroundColor3 = C.dim,
            }):Play()
        end
    end
    refresh(false)
    click.MouseButton1Click:Connect(function()
        state.Value = not state.Value
        refresh(true)
        local ok2, err2 = pcall(callback, state.Value)
        if not ok2 then warn("[Kaisar] toggle: "..tostring(err2)) end
    end)
    return state
end

local function slider(parent, label, minv, maxv, def, callback, order)
    local card = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 62), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 4,
    }, parent)
    round(card, 10); stroke(card, C.border, 1)
    mk("TextLabel", {
        Size = UDim2.new(1, -100, 0, 18), Position = UDim2.new(0, 16, 0, 6),
        BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, card)
    local valLbl = mk("TextLabel", {
        Size = UDim2.new(0, 70, 0, 18), Position = UDim2.new(1, -86, 0, 6),
        BackgroundTransparency = 1, Text = string.format("%.0f", def),
        TextColor3 = C.accent, Font = Enum.Font.GothamBold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 5,
    }, card)
    local track = mk("Frame", {
        Size = UDim2.new(1, -32, 0, 6), Position = UDim2.new(0, 16, 0, 40),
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
        local ok2, err2 = pcall(callback, val)
        if not ok2 then warn("[Kaisar] slider: "..tostring(err2)) end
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
        Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = C.card2,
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
        local ok2, err2 = pcall(callback)
        if not ok2 then warn("[Kaisar] button: "..tostring(err2)) end
    end)
    return b
end

local function inputField(parent, placeholder, initial, callback, order)
    local f = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 4,
    }, parent)
    round(f, 8); stroke(f, C.border, 1)
    local tb = mk("TextBox", {
        Size = UDim2.new(1, -16, 1, -6), Position = UDim2.new(0, 8, 0, 3),
        BackgroundColor3 = C.card2, BorderSizePixel = 0,
        Text = initial or "", PlaceholderText = placeholder or "",
        PlaceholderColor3 = C.dim, TextColor3 = C.text,
        Font = Enum.Font.Code, TextSize = 11,
        ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, f)
    round(tb, 5); pad(tb, 4)
    local state = { Value = initial or "" }
    tb.FocusLost:Connect(function()
        state.Value = tb.Text
        local ok2, err2 = pcall(callback, tb.Text)
        if not ok2 then warn("[Kaisar] inputField: "..tostring(err2)) end
    end)
    return state
end

print("[Kaisar] STEP 5: widgets ready")

local notifHost = mk("Frame", {
    Size = UDim2.new(0, 300, 0, 100), Position = UDim2.new(1, -320, 0, 60),
    BackgroundTransparency = 1, ZIndex = 20,
}, gui)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, notifHost)

local function notify(text, color)
    local card = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 36), Position = UDim2.new(1, 320, 0, 0),
        BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 21,
    }, notifHost)
    round(card, 8); stroke(card, color or C.accent, 1, 0.3)
    local bar = mk("Frame", {
        Size = UDim2.new(0, 3, 0, 20), Position = UDim2.new(0, 8, 0.5, -10),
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
        pcall(function()
            TweenSvc:Create(card, TweenInfo.new(0.3), {
                Position = UDim2.new(1, 320, 0, 0),
            }):Play()
        end)
        task.wait(0.3)
        if card then card:Destroy() end
    end)
end

-- Helpers
local function getHum()
    local c = LP.Character; if not c then return nil end
    return c:FindFirstChildOfClass("Humanoid")
end
local function getRoot()
    local c = LP.Character; if not c then return nil end
    return c:FindFirstChild("HumanoidRootPart")
end
local function getHeldTool()
    local c = LP.Character; if not c then return nil end
    for _, o in ipairs(c:GetChildren()) do
        if o:IsA("Tool") then return o end
    end
    return nil
end
local function getBackpack() return LP:FindFirstChildOfClass("Backpack") end

-- ═══════════════ Anti-AFK ═══════════════
local tabAntiAFK = addTab("Anti-AFK", "A", 1)
section(tabAntiAFK, "Anti-AFK", "Обход кика за неактивность", 1)
toggle(tabAntiAFK, "Активировать", nil, false, function(on)
    if LP.Idled then end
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

-- ═══════════════ Speed ═══════════════
local Speed = { on = false, value = 50, conn = nil }
local tabSpeed = addTab("Speed", "S", 2)
section(tabSpeed, "Speedhack", nil, 1)
local speedSlider = slider(tabSpeed, "WalkSpeed", 16, 500, 50, function(v)
    if Speed.on then Speed.value = v end
end, 2)
toggle(tabSpeed, "Активировать", nil, false, function(on)
    Speed.on = on
    if Speed.conn then Speed.conn:Disconnect(); Speed.conn = nil end
    if not on then
        local h = getHum(); if h then h.WalkSpeed = 16 end
        notify("Speed OFF", C.red); return
    end
    Speed.conn = RunService.Heartbeat:Connect(function()
        local h = getHum(); if h then h.WalkSpeed = Speed.value end
    end)
    notify(("Speed @ %d"):format(Speed.value), C.green)
end, 3)

-- ═══════════════ Jump ═══════════════
local Jump = { on = false, value = 200, conn = nil }
local tabJump = addTab("Jump", "J", 3)
section(tabJump, "Jumphack", nil, 1)
local jumpSlider = slider(tabJump, "JumpPower", 50, 1000, 200, function(v)
    if Jump.on then Jump.value = v end
end, 2)
toggle(tabJump, "Активировать", nil, false, function(on)
    Jump.on = on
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
end, 3)

-- ═══════════════ Dupe ═══════════════
local tabDupe = addTab("Dupe", "D", 4)
section(tabDupe, "Tool в руке", "Экипируй предмет перед дюпом", 1)
local dupeNameState = inputField(tabDupe, "Новое имя клона (опционально)", "", function() end, 2)

local function cloneHeldTool(dest, rename)
    local held = getHeldTool()
    if not held then notify("В руке пусто", C.gold); return end
    local target = dest == "backpack" and getBackpack() or LP.Character
    if not target then notify("Цель не найдена", C.red); return end
    local ok2, clone = pcall(function() return held:Clone() end)
    if not ok2 or not clone then notify("Clone fail", C.red); return end
    if rename and rename ~= "" then
        pcall(function() clone.Name = rename end)
    end
    clone.Parent = target
    notify(("Клон '%s' -> %s"):format(clone.Name, dest == "backpack" and "Backpack" or "Character"), C.green)
end

button(tabDupe, "Дюп в Backpack", C.accent, function()
    cloneHeldTool("backpack", dupeNameState.Value)
end, 3)
button(tabDupe, "Дюп в Character (в руку)", C.accent, function()
    cloneHeldTool("character", dupeNameState.Value)
end, 4)
button(tabDupe, "Дюп с именем Copy_XXXX", nil, function()
    cloneHeldTool("backpack", "Copy_"..tostring(math.random(1, 9999)))
end, 5)

section(tabDupe, "Массовый клон", nil, 6)
button(tabDupe, "Клонировать ВСЁ из Backpack", nil, function()
    local bp = getBackpack()
    if not bp then notify("Backpack нет", C.red); return end
    local n = 0
    for _, tool in ipairs(bp:GetChildren()) do
        if tool:IsA("Tool") then
            local ok2, clone = pcall(function() return tool:Clone() end)
            if ok2 and clone then clone.Parent = bp; n += 1 end
        end
    end
    notify(("Клонировано: %d"):format(n), C.green)
end, 7)

-- ═══════════════ Exploits ═══════════════
local tabExp = addTab("Exploits", "E", 5)

local Fly = { on = false, conn = nil, bv = nil, bg = nil, speed = 60 }
local function setFly(on)
    Fly.on = on
    local r = getRoot()
    if Fly.conn then Fly.conn:Disconnect(); Fly.conn = nil end
    if Fly.bv then pcall(function() Fly.bv:Destroy() end); Fly.bv = nil end
    if Fly.bg then pcall(function() Fly.bg:Destroy() end); Fly.bg = nil end
    if not on then
        local h = getHum(); if h then h.PlatformStand = false end
        notify("Fly OFF", C.red); return
    end
    if not r then notify("Нет корня", C.red); return end
    local h = getHum(); if h then h.PlatformStand = true end
    Fly.bv = Instance.new("BodyVelocity")
    Fly.bv.Velocity = Vector3.zero
    Fly.bv.MaxForce = Vector3.new(1e6,1e6,1e6)
    Fly.bv.Parent = r
    Fly.bg = Instance.new("BodyGyro")
    Fly.bg
