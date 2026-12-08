-- Luau, Roblox executor, client-side
-- Kaisar Panel v9 — compact working build
print("[Kaisar] BOOT START")

local ok, err = pcall(function()

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local TweenSvc   = game:GetService("TweenService")
local RS         = game:GetService("ReplicatedStorage")
local LP         = Players.LocalPlayer
local PlayerGui  = LP:FindFirstChildOfClass("PlayerGui")
if not PlayerGui then error("PlayerGui not found") end

for _, old in ipairs(PlayerGui:GetChildren()) do
    if old:IsA("ScreenGui") and (old.Name == "KaisarPanel" or old.Name == "KaisarProxy") then
        pcall(function() old:Destroy() end)
    end
end

local C = {
    bg      = Color3.fromRGB(10, 10, 15),
    bg2     = Color3.fromRGB(20, 18, 32),
    card    = Color3.fromRGB(22, 22, 30),
    card2   = Color3.fromRGB(30, 30, 42),
    hover   = Color3.fromRGB(40, 40, 56),
    accent  = Color3.fromRGB(124, 58, 237),
    accent2 = Color3.fromRGB(59, 130, 246),
    green   = Color3.fromRGB(16, 185, 129),
    red     = Color3.fromRGB(239, 68, 68),
    gold    = Color3.fromRGB(251, 191, 36),
    cyan    = Color3.fromRGB(34, 211, 238),
    pink    = Color3.fromRGB(236, 72, 153),
    text    = Color3.fromRGB(228, 228, 231),
    dim     = Color3.fromRGB(113, 113, 122),
    border  = Color3.fromRGB(45, 45, 58),
    borderHi= Color3.fromRGB(80, 80, 100),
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

local gui = Instance.new("ScreenGui")
gui.Name = "KaisarPanel"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
gui.Parent = PlayerGui

local WIN_FULL = UDim2.new(0, 760, 0, 620)
local WIN_MIN  = UDim2.new(0, 760, 0, 52)

local win = mk("Frame", {
    Size = WIN_FULL, Position = UDim2.new(0.5, -380, 0.5, -310),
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
    BackgroundTransparency = 1, Text = "Kaisar Panel",
    TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 17,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
}, header)

mk("TextLabel", {
    Size = UDim2.new(0, 500, 0, 14), Position = UDim2.new(0, 56, 0, 32),
    BackgroundTransparency = 1, Text = "v9 · dupe · exploits · data · eggs",
    TextColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
}, header)

local function headerBtn(txt, xOff, hov)
    local b = mk("TextButton", {
        Size = UDim2.new(0, 30, 0, 30), Position = UDim2.new(1, xOff, 0, 11),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
        Text = txt, TextColor3 = C.dim,
        Font = Enum.Font.GothamBold, TextSize = 16,
        AutoButtonColor = false, Active = true, ZIndex = 3,
    }, header)
    round(b, 8); stroke(b, C.border, 1)
    b.MouseEnter:Connect(function()
        TweenSvc:Create(b, TweenInfo.new(0.15), {
            BackgroundColor3 = hov or C.hover, TextColor3 = Color3.new(1,1,1)
        }):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenSvc:Create(b, TweenInfo.new(0.15), {
            BackgroundColor3 = C.card, TextColor3 = C.dim
        }):Play()
    end)
    return b
end

local closeBtn    = headerBtn("X", -42, C.red)
local minBtn      = headerBtn("-", -80, C.accent)

local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    TweenSvc:Create(win, TweenInfo.new(0.25), {
        Size = minimized and WIN_MIN or WIN_FULL
    }):Play()
    minBtn.Text = minimized and "O" or "-"
end)
closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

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
    round(btn, 8); local st = stroke(btn, C.border, 1)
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
    local ind = mk("Frame", {
        Size = UDim2.new(0, 3, 0.6, 0), Position = UDim2.new(0, 0, 0.2, 0),
        BackgroundColor3 = C.accent, BorderSizePixel = 0,
        ZIndex = 4, Visible = false,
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
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, scroll)

    Tabs[name] = scroll
    return scroll
end

local function section(parent, titleText, order)
    local card = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
        LayoutOrder = order or 0, ZIndex = 4,
    }, parent)
    round(card, 8); stroke(card, C.border, 1)
    local bar = mk("Frame", {
        Size = UDim2.new(0, 3, 0, 16), Position = UDim2.new(0, 12, 0, 9),
        BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 5,
    }, card)
    round(bar, 2); gradient(bar, C.accent, C.accent2, 90)
    mk("TextLabel", {
        Size = UDim2.new(1, -28, 1, 0), Position = UDim2.new(0, 22, 0, 0),
        BackgroundTransparency = 1, Text = titleText, TextColor3 = C.text,
        Font = Enum.Font.GothamBold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, card)
end

local function toggle(parent, label, initial, callback, order)
    local card = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
        LayoutOrder = order or 0, ZIndex = 4,
    }, parent)
    round(card, 8); stroke(card, C.border, 1)
    mk("TextLabel", {
        Size = UDim2.new(1, -110, 1, 0), Position = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, card)
    local track = mk("Frame", {
        Size = UDim2.new(0, 44, 0, 22), Position = UDim2.new(1, -56, 0.5, -11),
        BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 5,
    }, card)
    round(track, 11); local trSt = stroke(track, C.border, 1)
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
    local function refresh()
        if state.Value then
            track.BackgroundColor3 = C.green; trSt.Color = C.green
            knob.Position = UDim2.new(1, -19, 0.5, -8)
            knob.BackgroundColor3 = Color3.new(1,1,1)
        else
            track.BackgroundColor3 = C.card2; trSt.Color = C.border
            knob.Position = UDim2.new(0, 3, 0.5, -8)
            knob.BackgroundColor3 = C.dim
        end
    end
    refresh()
    click.MouseButton1Click:Connect(function()
        state.Value = not state.Value
        refresh()
        pcall(callback, state.Value)
    end)
    return state
end

local function slider(parent, label, minv, maxv, def, callback, order)
    local card = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 58),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
        LayoutOrder = order or 0, ZIndex = 4,
    }, parent)
    round(card, 8); stroke(card, C.border, 1)
    mk("TextLabel", {
        Size = UDim2.new(1, -100, 0, 18), Position = UDim2.new(0, 14, 0, 6),
        BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, card)
    local valLbl = mk("TextLabel", {
        Size = UDim2.new(0, 70, 0, 18), Position = UDim2.new(1, -84, 0, 6),
        BackgroundTransparency = 1, Text = string.format("%.0f", def),
        TextColor3 = C.accent, Font = Enum.Font.GothamBold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 5,
    }, card)
    local track = mk("Frame", {
        Size = UDim2.new(1, -28, 0, 6), Position = UDim2.new(0, 14, 0, 38),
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
        Size = UDim2.new(1, 16, 1, 20), Position = UDim2.new(0, -8, 0, -7),
        BackgroundTransparency = 1, Text = "", Active = true, ZIndex = 8,
    }, track)
    local state = { Value = def }
    local function setX(x)
        local pct = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        local val = minv + (maxv - minv) * pct
        state.Value = val
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, -7, 0.5, -7)
        valLbl.Text = string.format("%.0f", val)
        pcall(callback, val)
    end
    do
        local pct = (def - minv) / (maxv - minv)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, -7, 0.5, -7)
    end
    local drag = false
    dragBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            drag = true; setX(input.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if drag and input.UserInputType == Enum.UserInputType.MouseMovement then
            setX(input.Position.X)
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end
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
    round(b, 8); local st = stroke(b, C.border, 1)
    if color then
        local g = mk("Frame", {
            Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = color,
            BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 4,
        }, b)
        round(g, 8); gradient(g, color, C.accent2, 0)
        b.TextColor3 = Color3.new(1,1,1)
    end
    b.MouseEnter:Connect(function()
        TweenSvc:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = C.hover }):Play()
        st.Color = C.borderHi
    end)
    b.MouseLeave:Connect(function()
        TweenSvc:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = C.card2 }):Play()
        st.Color = C.border
    end)
    b.MouseButton1Click:Connect(function() pcall(callback) end)
    return b
end

local function inputField(parent, placeholder, initial, callback, order)
    local f = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 4,
    }, parent)
    round(f, 8); stroke(f, C.border, 1)
    local tb = mk("TextBox", {
        Size = UDim2.new(1, -12, 1, -6), Position = UDim2.new(0, 6, 0, 3),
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
        pcall(callback, tb.Text)
    end)
    return state
end

local notifHost = mk("Frame", {
    Size = UDim2.new(0, 300, 0, 100), Position = UDim2.new(1, -320, 0, 60),
    BackgroundTransparency = 1, ZIndex = 20,
}, gui)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, notifHost)

local function notify(text, color)
    local card = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 21,
    }, notifHost)
    round(card, 8); stroke(card, color or C.accent, 1, 0.3)
    mk("TextLabel", {
        Size = UDim2.new(1, -16, 1, 0), Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1, Text = text, TextColor3 = C.text,
        Font = Enum.Font.GothamMedium, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, ZIndex = 22,
    }, card)
    task.delay(3, function()
        if card then card:Destroy() end
    end)
end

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

print("[Kaisar] STEP: helpers ready")

-- ═══════════ Anti-AFK ═══════════
local tabAntiAFK = addTab("Anti-AFK", "A", 1)
section(tabAntiAFK, "Anti-AFK", 1)
toggle(tabAntiAFK, "Активировать", false, function(on)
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
    else
        notify("Anti-AFK OFF", C.red)
    end
end, 2)

-- ═══════════ Speed ═══════════
local Speed = { on = false, value = 50, conn = nil }
local tabSpeed = addTab("Speed", "S", 2)
section(tabSpeed, "Speedhack", 1)
local speedSlider = slider(tabSpeed, "WalkSpeed", 16, 500, 50, function(v)
    Speed.value = v
end, 2)
toggle(tabSpeed, "Активировать", false, function(on)
    Speed.on = on
    if Speed.conn then Speed.conn:Disconnect(); Speed.conn = nil end
    if not on then
        local h = getHum(); if h then h.WalkSpeed = 16 end
        notify("Speed OFF", C.red); return
    end
    Speed.conn = RunService.Heartbeat:Connect(function()
        local h = getHum(); if h then h.WalkSpeed = Speed.value end
    end)
    notify("Speed @"..Speed.value, C.green)
end, 3)

-- ═══════════ Jump ═══════════
local Jump = { on = false, value = 200, conn = nil }
local tabJump = addTab("Jump", "J", 3)
section(tabJump, "Jumphack", 1)
local jumpSlider = slider(tabJump, "JumpPower", 50, 1000, 200, function(v)
    Jump.value = v
end, 2)
toggle(tabJump, "Активировать", false, function(on)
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
    notify("Jump @"..Jump.value, C.green)
end, 3)

-- ═══════════ Dupe ═══════════
local tabDupe = addTab("Dupe", "D", 4)
section(tabDupe, "Tool в руке", 1)
local dupeNameState = inputField(tabDupe, "Новое имя клона (опционально)", "", function() end, 2)

local function cloneHeldTool(dest, rename)
    local held = getHeldTool()
    if not held then notify("В руке пусто", C.gold); return end
    local target = dest == "backpack" and getBackpack() or LP.Character
    if not target then notify("Цель не найдена", C.red); return end
    local ok2, clone = pcall(function() return held:Clone() end)
    if not ok2 or not clone then notify("Clone fail", C.red); return end
    if rename and rename ~= "" then pcall(function() clone.Name = rename end) end
    clone.Parent = target
    notify("Клон: "..clone.Name, C.green)
end

button(tabDupe, "Дюп в Backpack", C.accent, function()
    cloneHeldTool("backpack", dupeNameState.Value)
end, 3)
button(tabDupe, "Дюп в Character", C.accent, function()
    cloneHeldTool("character", dupeNameState.Value)
end, 4)
button(tabDupe, "Дюп Copy_XXXX", nil, function()
    cloneHeldTool("backpack", "Copy_"..math.random(1, 9999))
end, 5)

section(tabDupe, "Массовый клон", 6)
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
    notify("Клонировано: "..n, C.green)
end, 7)

-- ═══════════ Exploits ═══════════
local tabExp = addTab("Exploits", "E", 5)

local Fly = { on = false, conn = nil, bv = nil, bg = nil }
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
    Fly.bg.MaxTorque = Vector3.new(1e6,1e6,1e6)
    Fly.bg.CFrame = r.CFrame
    Fly.bg.Parent = r
    local cam = workspace.CurrentCamera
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
        Fly.bv.Velocity = dir * 60
        Fly.bg.CFrame = cam.CFrame
    end)
    notify("Fly ON (WASD + Space/Ctrl)", C.green)
end

local Noclip = { conn = nil }
local function setNoclip(on)
    if Noclip.conn then Noclip.conn:Disconnect(); Noclip.conn = nil end
    if not on then notify("Noclip OFF", C.red); return end
    Noclip.conn = RunService.Stepped:Connect(function()
        local c = LP.Character; if not c then return end
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
        end
    end)
    notify("Noclip ON", C.green)
end

local InfJump = { conn = nil }
local function setInfJump(on)
    if InfJump.conn then InfJump.conn:Disconnect(); InfJump.conn = nil end
    if not on then notify("InfJump OFF", C.red); return end
    InfJump.conn = UIS.JumpRequest:Connect(function()
        local h = getHum(); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end)
    notify("Infinite Jump ON", C.green)
end

local Invisible = { saved = {} }
local function setInvisible(on)
    local c = LP.Character; if not c then return end
    if on then
        Invisible.saved = {}
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") or p:IsA("Decal") or p:IsA("Texture") then
                Invisible.saved[p] = p.Transparency
                pcall(function() p.Transparency = 1 end)
            end
        end
        notify("Invisible ON", C.green)
    else
        for p, t in pairs(Invisible.saved) do
            if p and p.Parent then pcall(function() p.Transparency = t end) end
        end
        Invisible.saved = {}
        notify("Invisible OFF", C.red)
    end
end

section(tabExp, "Движение", 1)
toggle(tabExp, "Fly (WASD + Space/Ctrl)", false, setFly, 2)
toggle(tabExp, "Noclip", false, setNoclip, 3)
toggle(tabExp, "Infinite Jump", false, setInfJump, 4)
toggle(tabExp, "Invisible", false, setInvisible, 5)

section(tabExp, "Freeze", 6)
local freezeOn = false
toggle(tabExp, "Freeze Player", false, function(on)
    freezeOn = on
    local r = getRoot()
    if r then r.Anchored = on end
    notify(on and "FROZEN" or "UNFROZEN", on and C.cyan or C.red)
end, 7)

section(tabExp, "Teleport", 8)
local tpX = inputField(tabExp, "X", "0", function() end, 9)
local tpY = inputField(tabExp, "Y", "0", function() end, 10)
local tpZ = inputField(tabExp, "Z", "0", function() end, 11)
button(tabExp, "TP на координаты", C.accent, function()
    local r = getRoot(); if not r then return end
    local x = tonumber(tpX.Value) or 0
    local y = tonumber(tpY.Value) or 0
    local z = tonumber(tpZ.Value) or 0
    r.CFrame = CFrame.new(x, y, z)
    notify(string.format("TP -> %.1f, %.1f, %.1f", x, y, z), C.green)
end, 12)

local tpNameInput = inputField(tabExp, "Ник игрока", "", function() end, 13)
button(tabExp, "TP к игроку", C.accent, function()
    local name = tpNameInput.Value
    if name == "" then notify("Впиши ник", C.gold); return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Name:lower() == name:lower() and p.Character then
            local tr = p.Character:FindFirstChild("HumanoidRootPart")
            local r = getRoot()
            if tr and r then
                r.CFrame = CFrame.new(tr.Position + Vector3.new(0, 3, 0))
                notify("TP -> "..p.Name, C.green)
            end
            return
        end
    end
    notify("Не найден: "..name, C.gold)
end, 14)

-- ═══════════ Data Manager ═══════════
local tabDM = addTab("Data", "📊", 6)
local DM = { Entries = {}, Selected = nil }

local function collectAll()
    local entries = {}
    local function push(inst, prop, getter, setter, cat, t)
        if inst == gui or (inst.IsDescendantOf and inst:IsDescendantOf(gui)) then return end
        local okv, val = pcall(getter)
        if not okv then return end
        local hash = "?"
        pcall(function() hash = inst:GetFullName().."."..prop end)
        table.insert(entries, {
            inst = inst, prop = prop, getter = getter, setter = setter,
            cat = cat, t = t, hash = hash,
        })
    end

    for _, root in ipairs({ workspace, RS, LP }) do
        local okd, desc = pcall(function() return root:GetDescendants() end)
        if okd and desc then
            for _, o in ipairs(desc) do
                if o:IsA("ValueBase") then
                    local t = "string"
                    if o:IsA("IntValue") or o:IsA("NumberValue") then t = "number"
                    elseif o:IsA("BoolValue") then t = "bool" end
                    push(o, "Value",
                        function() return o.Value end,
                        function(v)
                            if t == "number" then o.Value = tonumber(v) or 0
                            elseif t == "bool" then o.Value = (tostring(v):lower()=="true")
                            else o.Value = tostring(v) end
                        end,
                        "value", t)
                end
            end
        end
    end

    local char = LP.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            push(hum, "WalkSpeed", function() return hum.WalkSpeed end,
                function(v) hum.WalkSpeed = tonumber(v) or 16 end, "human", "number")
            push(hum, "JumpPower", function() return hum.JumpPower end,
                function(v) hum.JumpPower = tonumber(v) or 50 end, "human", "number")
            push(hum, "Health", function() return hum.Health end,
                function(v) hum.Health = tonumber(v) or 0 end, "human", "number")
            push(hum, "MaxHealth", function() return hum.MaxHealth end,
                function(v) hum.MaxHealth = tonumber(v) or 100 end, "human", "number")
        end
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                push(part, "Transparency", function() return part.Transparency end,
                    function(v) part.Transparency = tonumber(v) or 0 end, "parts", "number")
                push(part, "Reflectance", function() return part.Reflectance end,
                    function(v) part.Reflectance = tonumber(v) or 0 end, "parts", "number")
                push(part, "CanCollide", function() return part.CanCollide end,
                    function(v) part.CanCollide = (tostring(v):lower()=="true") end, "parts", "bool")
            end
        end
    end

    local cam = workspace.CurrentCamera
    if cam then
        push(cam, "FieldOfView", function() return cam.FieldOfView end,
            function(v) cam.FieldOfView = tonumber(v) or 70 end, "cam", "number")
    end

    local L = game:GetService("Lighting")
    push(L, "Brightness", function() return L.Brightness end,
        function(v) L.Brightness = tonumber(v) or 2 end, "light", "number")
    push(L, "ClockTime", function() return L.ClockTime end,
        function(v) L.ClockTime = tonumber(v) or 14 end, "light", "number")
    push(L, "FogEnd", function() return L.FogEnd end,
        function(v) L.FogEnd = tonumber(v) or 100000 end, "light", "number")

    return entries
end

local dmSearchRow = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundColor3 = C.card, BorderSizePixel = 0,
    LayoutOrder = 1, ZIndex = 4,
}, tabDM)
round(dmSearchRow, 8); stroke(dmSearchRow, C.border, 1)

local dmSearch = mk("TextBox", {
    Size = UDim2.new(1, -100, 0, 26), Position = UDim2.new(0, 6, 0.5, -13),
    BackgroundColor3 = C.card2, BorderSizePixel = 0,
    Text = "", PlaceholderText = "поиск по hash (имени)...",
    PlaceholderColor3 = C.dim, TextColor3 = C.text,
    Font = Enum.Font.Code, TextSize = 11,
    ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
}, dmSearchRow)
round(dmSearch, 5); pad(dmSearch, 4)

local dmScanBtn = mk("TextButton", {
    Size = UDim2.new(0, 88, 0, 26), Position = UDim2.new(1, -94, 0.5, -13),
    BackgroundColor3 = C.accent, BorderSizePixel = 0,
    Text = "Scan All", TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold, TextSize = 11,
    AutoButtonColor = false, Active = true, ZIndex = 5,
}, dmSearchRow)
round(dmScanBtn, 5)

local dmCats = {
    {key="all", label="Все"}, {key="value", label="Val"},
    {key="human", label="Hum"}, {key="parts", label="Part"},
    {key="cam", label="Cam"}, {key="light", label="Light"},
}
local dmCat = "all"
local dmCatRow = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 28),
    BackgroundColor3 = C.card, BorderSizePixel = 0,
    LayoutOrder = 2, ZIndex = 4,
}, tabDM)
round(dmCatRow, 6); stroke(dmCatRow, C.border, 1)
local dmCatBtns = {}
local cx = 6
for _, ct in ipairs(dmCats) do
    local b = mk("TextButton", {
        Size = UDim2.new(0, 46, 0, 20), Position = UDim2.new(0, cx, 0.5, -10),
        BackgroundColor3 = (ct.key == "all") and C.accent or C.card2,
        BorderSizePixel = 0, Text = ct.label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 9,
        AutoButtonColor = false, Active = true, ZIndex = 5,
    }, dmCatRow)
    round(b, 4)
    dmCatBtns[ct.key] = b
    b.MouseButton1Click:Connect(function()
        dmCat = ct.key
        for k, btn in pairs(dmCatBtns) do
            btn.BackgroundColor3 = (k == ct.key) and C.accent or C.card2
        end
        renderDM()
    end)
    cx = cx + 50
end

local dmListCard = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 320),
    BackgroundColor3 = C.card, BorderSizePixel = 0,
    LayoutOrder = 3, ZIndex = 4,
}, tabDM)
round(dmListCard, 8); stroke(dmListCard, C.border, 1)

local dmScroll = mk("ScrollingFrame", {
    Size = UDim2.new(1, -8, 1, -8), Position = UDim2.new(0, 4, 0, 4),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent, ZIndex = 5,
}, dmListCard)
pcall(function() dmScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, dmScroll)

local dmBulkRow = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 62),
    BackgroundColor3 = C.card, BorderSizePixel = 0,
    LayoutOrder = 4, ZIndex = 4,
}, tabDM)
round(dmBulkRow, 8); stroke(dmBulkRow, C.border, 1)

local dmBulkInput = mk("TextBox", {
    Size = UDim2.new(1, -100, 0, 26), Position = UDim2.new(0, 6, 0, 6),
    BackgroundColor3 = C.card2, BorderSizePixel = 0,
    Text = "", PlaceholderText = "Новое значение для всех...",
    PlaceholderColor3 = C.dim, TextColor3 = C.text,
    Font = Enum.Font.Code, TextSize = 11,
    ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
}, dmBulkRow)
round(dmBulkInput, 5); pad(dmBulkInput, 4)

local dmSetAllBtn = mk("TextButton", {
    Size = UDim2.new(0, 88, 0, 26), Position = UDim2.new(1, -94, 0, 6),
    BackgroundColor3 = C.accent, BorderSizePixel = 0,
    Text = "Set ALL", TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold, TextSize = 11,
    AutoButtonColor = false, Active = true, ZIndex = 5,
}, dmBulkRow)
round(dmSetAllBtn, 5)

local dmRefreshBtn = mk("TextButton", {
    Size = UDim2.new(1, -12, 0, 22), Position = UDim2.new(0, 6, 0, 36),
    BackgroundColor3 = C.card2, BorderSizePixel = 0,
    Text = "Refresh значений", TextColor3 = C.text,
    Font = Enum.Font.GothamSemibold, TextSize = 10,
    AutoButtonColor = false, Active = true, ZIndex = 5,
}, dmBulkRow)
round(dmRefreshBtn, 5)

local dmRows = {}

local function renderDM()
    for _, c in ipairs(dmScroll:GetChildren()) do
        if not c:IsA("UIListLayout") then c:Destroy() end
    end
    dmRows = {}
    local filter = string.lower(dmSearch.Text or "")
    local count = 0

    for _, e in ipairs(DM.Entries) do
        local match = true
        if dmCat ~= "all" and e.cat ~= dmCat then match = false end
        if filter ~= "" then
            if not string.find(string.lower(e.hash), filter, 1, true) then match = false end
        end
        if match then
            count += 1
            if count > 300 then break end

            local row = mk("TextButton", {
                Size = UDim2.new(1, 0, 0, 26),
                BackgroundColor3 = C.card2, BorderSizePixel = 0,
                Text = "", AutoButtonColor = false, Active = true, ZIndex = 6,
            }, dmScroll)
            round(row, 4); stroke(row, C.border, 1)

            local tShort = "?"
            local tCol = C.dim
            if e.t == "number" then tShort, tCol = "#", C.accent2
            elseif e.t == "string" then tShort, tCol = "s", C.gold
            elseif e.t == "bool" then tShort, tCol = "b", C.pink end

            mk("TextLabel", {
                Size = UDim2.new(0, 16, 1, 0), Position = UDim2.new(0, 4, 0, 0),
                BackgroundTransparency = 1, Text = tShort,
                TextColor3 = tCol, Font = Enum.Font.Code, TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 7,
            }, row)

            local hash = e.hash
            if #hash > 34 then hash = "…"..hash:sub(#hash-31) end

            mk("TextLabel", {
                Size = UDim2.new(0.5, 0, 1, 0), Position = UDim2.new(0, 22, 0, 0),
                BackgroundTransparency = 1, Text = hash,
                TextColor3 = C.dim, Font = Enum.Font.Code, TextSize = 9,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7,
            }, row)

            mk("TextLabel", {
                Size = UDim2.new(0.2, 0, 1, 0), Position = UDim2.new(0.5, 0, 0, 0),
                BackgroundTransparency = 1, Text = e.prop,
                TextColor3 = C.accent2, Font = Enum.Font.Code, TextSize = 9,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7,
            }, row)

            local valBox = mk("TextBox", {
                Size = UDim2.new(0, 100, 0, 20), Position = UDim2.new(1, -106, 0.5, -10),
                BackgroundColor3 = C.bg, BorderSizePixel = 0,
                Text = safeTruncate(tostring(e.getter()), 14), TextColor3 = C.gold,
                Font = Enum.Font.Code, TextSize = 10,
                ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 7,
            }, row)
            round(valBox, 3); pad(valBox, 3)

            valBox.FocusLost:Connect(function()
                pcall(e.setter, valBox.Text)
                pcall(function()
                    valBox.Text = safeTruncate(tostring(e.getter()), 14)
                end)
                notify("Set "..e.prop, C.green)
            end)

            table.insert(dmRows, { row = row, valBox = valBox, entry = e })
        end
    end
end

dmScanBtn.MouseButton1Click:Connect(function()
    DM.Entries = collectAll()
    renderDM()
    notify("Просканировано: "..#DM.Entries, C.green)
end)

dmSearch:GetPropertyChangedSignal("Text"):Connect(renderDM)

dmSetAllBtn.MouseButton1Click:Connect(function()
    local v = dmBulkInput.Text
    if v == "" then notify("Впиши значение", C.gold); return end
    local n = 0
    for _, d in pairs(dmRows) do
        if d.entry and d.entry.setter then
            pcall(d.entry.setter, v)
            pcall(function() d.valBox.Text = safeTruncate(tostring(d.entry.getter()), 14) end)
            n += 1
        end
    end
    notify("Установлено "..n, C.green)
end)

dmRefreshBtn.MouseButton1Click:Connect(function()
    local n = 0
    for _, d in pairs(dmRows) do
        if d.entry and d.valBox then
            pcall(function() d.valBox.Text = safeTruncate(tostring(d.entry.getter()), 14) end)
            n += 1
        end
    end
    notify("Обновлено: "..n, C.accent2)
end)

-- ═══════════ Egg Dupe ═══════════
local tabEgg = addTab("Eggs", "🥚", 7)
local EggState = { Found = {}, RenameMode = "random", Prefix = "Clone_" }

local EGG_KW = {"egg","pet","monster","animal","creature","chick","chicken",
    "dragon","unicorn","phoenix","slime","cat","dog","bird","fish","beast","mob"}

local function isEgg(inst)
    local ln = string.lower(inst.Name)
    for _, k in ipairs(EGG_KW) do
        if string.find(ln, k, 1, true) then return true end
    end
    return false
end

section(tabEgg, "Сканер яиц и питомцев", 1)

local eggLabel = mk("TextLabel", {
    Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1,
    Text = "Нажми Сканировать", TextColor3 = C.dim,
    Font = Enum.Font.GothamMedium, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2, ZIndex = 5,
}, tabEgg)
pad(eggLabel, 4)

local eggCard = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 200),
    BackgroundColor3 = C.card, BorderSizePixel = 0,
    LayoutOrder = 3, ZIndex = 4,
}, tabEgg)
round(eggCard, 8); stroke(eggCard, C.border, 1)

local eggScroll = mk("ScrollingFrame", {
    Size = UDim2.new(1, -8, 1, -8), Position = UDim2.new(0, 4, 0, 4),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent, ZIndex = 5,
}, eggCard)
pcall(function() eggScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, eggScroll)

local function refreshEggs()
    for _, c in ipairs(eggScroll:GetChildren()) do
        if not c:IsA("UIListLayout") then c:Destroy() end
    end
    eggLabel.Text = "Найдено: "..#EggState.Found

    for _, inst in ipairs(EggState.Found) do
        if inst and inst.Parent then
            local row = mk("Frame", {
                Size = UDim2.new(1, 0, 0, 26),
                BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 6,
            }, eggScroll)
            round(row, 4); stroke(row, C.border, 1)

            mk("TextLabel", {
                Size = UDim2.new(0.7, 0, 1, 0), Position = UDim2.new(0, 8, 0, 0),
                BackgroundTransparency = 1, Text = safeTruncate(inst.Name, 30),
                TextColor3 = C.text, Font = Enum.Font.GothamSemibold, TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7,
            }, row)

            local cb = mk("TextButton", {
                Size = UDim2.new(0, 60, 0, 20), Position = UDim2.new(1, -66, 0.5, -10),
                BackgroundColor3 = C.accent, BorderSizePixel = 0,
                Text = "Дюп", TextColor3 = Color3.new(1,1,1),
                Font = Enum.Font.GothamBold, TextSize = 10,
                AutoButtonColor = false, Active = true, ZIndex = 7,
            }, row)
            round(cb, 3)

            cb.MouseButton1Click:Connect(function()
                local bp = getBackpack()
                if not bp then return end
                local okc, cl = pcall(function() return inst:Clone() end)
                if okc and cl then
                    if EggState.RenameMode == "random" then
                        cl.Name = inst.Name.."_"..math.random(1000, 9999)
                    elseif EggState.RenameMode == "custom" then
                        cl.Name = EggState.Prefix..math.random(1000, 9999)
                    end
                    cl.Parent = bp
                    notify("Дюп: "..cl.Name, C.green)
                end
            end)
        end
    end
end

button(tabEgg, "Сканировать", C.accent, function()
    EggState.Found = {}
    for _, root in ipairs({ getBackpack(), LP.Character }) do
        if root then
            for _, child in ipairs(root:GetChildren()) do
                if (child:IsA("Tool") or child:IsA("Model") or child:IsA("Accessory")) and isEgg(child) then
                    table.insert(EggState.Found, child)
                end
            end
        end
    end
    notify("Найдено: "..#EggState.Found, C.green)
    refreshEggs()
end, 4)

section(tabEgg, "Массовый дюп", 5)
button(tabEgg, "Дюпнуть ВСЁ найденное", C.green, function()
    if #EggState.Found == 0 then notify("Сначала Сканировать", C.gold); return end
    local bp = getBackpack()
    if not bp then return end
    local n = 0
    for _, inst in ipairs(EggState.Found) do
        if inst and inst.Parent then
            local okc, cl = pcall(function() return inst:Clone() end)
            if okc and cl then
                if EggState.RenameMode == "random" then
                    cl.Name = inst.Name.."_"..math.random(1000, 9999)
                elseif EggState.RenameMode == "custom" then
                    cl.Name = EggState.Prefix..math.random(1000, 9999)
                end
                cl.Parent = bp
                n += 1
            end
        end
    end
    notify("Клонировано: "..n, C.green)
end, 6)

-- Activate first tab
for n, f in pairs(Tabs) do f.Visible = (n == "Anti-AFK") end
for n, d in pairs(TabBtns) do
    local act = (n == "Anti-AFK")
    d.btn.BackgroundColor3 = act and C.card2 or C.card
    d.btn.BackgroundTransparency = act and 0 or 0.3
    d.stroke.Color = act and C.borderHi or C.border
    d.ind.Visible = act
end

notify("Kaisar Panel v9 загружен", C.accent)
print("[Kaisar] BOOT OK")

end)

if ok then
    print("[Kaisar] BOOT COMPLETE")
else
    warn("[Kaisar] FATAL: "..tostring(err))
    if debug and debug.traceback then warn(debug.traceback()) end
end
