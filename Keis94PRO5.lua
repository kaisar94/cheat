-- Luau, Roblox executor, client-side
-- Kaisar Panel v10 — extended combat, player actions, ESP, aimbot

print("[Kaisar] BOOT START")

local ok, err = pcall(function()

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local TweenSvc   = game:GetService("TweenService")
local RS         = game:GetService("ReplicatedStorage")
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
    Size = UDim2.new(0, 820, 0, 660), Position = UDim2.new(0.5, -410, 0.5, -330),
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
    BackgroundTransparency = 1, Text = "Kaisar Panel v10",
    TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 17,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
}, header)

mk("TextLabel", {
    Size = UDim2.new(0, 500, 0, 14), Position = UDim2.new(0, 56, 0, 32),
    BackgroundTransparency = 1, Text = "combat · esp · aimbot · players · dupe · data",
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

local closeBtn = headerBtn("X", -42, C.red)
local minBtn   = headerBtn("-", -80, C.accent)
local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    TweenSvc:Create(win, TweenInfo.new(0.25), {
        Size = minimized and UDim2.new(0, 820, 0, 52) or UDim2.new(0, 820, 0, 660)
    }):Play()
    minBtn.Text = minimized and "O" or "-"
end)
closeBtn.MouseButton1Click:Connect(function()
    pcall(function() 
        if ESP and ESP.clear then ESP.clear() end
    end)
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

-- ═════════ ESP ═════════
local ESP = { active = false, highlights = {} }
local function clearESP()
    for _, hl in pairs(ESP.highlights) do
        pcall(function() hl:Destroy() end)
    end
    ESP.highlights = {}
end
local function createESP(plr)
    if plr == LP then return end
    if not plr.Character then return end
    if ESP.highlights[plr] then return end
    local hl = Instance.new("Highlight")
    hl.Name = "KaisarESP"
    hl.FillColor = Color3.fromRGB(255, 60, 60)
    hl.FillTransparency = 0.5
    hl.OutlineColor = Color3.fromRGB(255, 0, 0)
    hl.OutlineTransparency = 0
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

-- ═════════ Item ESP ═════════
local ItemESP = { active = false, highlights = {}, keywords = {"egg","pet","tool","monster","item","cash","coin"} }
local function clearItemESP()
    for _, hl in pairs(ItemESP.highlights) do pcall(function() hl:Destroy() end) end
    ItemESP.highlights = {}
end
local function setItemESP(on)
    ItemESP.active = on
    if not on then clearItemESP(); return end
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
                                hl.Name = "KaisarItemESP"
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

-- ═════════ Aimbot ═════════
local Aimbot = { active = false, fov = 200, smooth = 0.2, part = "Head", conn = nil, teamCheck = true }
local function getClosest()
    local closest, dist = nil, Aimbot.fov
    local cam = workspace.CurrentCamera
    local center = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            if not Aimbot.teamCheck or p.Team ~= LP.Team then
                local target = p.Character:FindFirstChild(Aimbot.part) or p.Character:FindFirstChild("HumanoidRootPart")
                if target then
                    local screen, onScreen = cam:WorldToViewportPoint(target.Position)
                    if onScreen then
                        local d = (Vector2.new(screen.X, screen.Y) - center).Magnitude
                        if d < dist then
                            closest = target
                            dist = d
                        end
                    end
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
            local cam = workspace.CurrentCamera
            local targetPos = target.Position
            local camPos = cam.CFrame.Position
            local newCF = CFrame.new(camPos, targetPos)
            cam.CFrame = cam.CFrame:Lerp(newCF, Aimbot.smooth)
        end
    end)
    notify("Aimbot ON (FOV "..Aimbot.fov..")", C.green)
end

-- ═════════ Silent Aim (через mouse hit) ═════════
local SilentAim = { active = false, fov = 200 }
local origIndex
local function setSilentAim(on)
    SilentAim.active = on
    if not on then
        if origIndex and hookmetamethod then
            pcall(function() hookmetamethod(game, "__index", origIndex) end)
        end
        notify("Silent Aim OFF", C.red); return
    end
    if not hookmetamethod then notify("Нет hookmetamethod", C.red); return end
    if origIndex then return end
    origIndex = hookmetamethod(game, "__index", function(self, key)
        if SilentAim.active and self == Mouse and (key == "Hit" or key == "Target") then
            local target = getClosest()
            if target then return target end
        end
        return origIndex(self, key)
    end)
    notify("Silent Aim ON", C.green)
end

-- ═════════ Kill Aura ═════════
local KillAura = { active = false, range = 20, conn = nil, delay = 0.1 }
local function setKillAura(on)
    KillAura.active = on
    if KillAura.conn then KillAura.conn:Disconnect(); KillAura.conn = nil end
    if not on then notify("Kill Aura OFF", C.red); return end
    KillAura.conn = task.spawn(function()
        while KillAura.active do
            local myRoot = getRoot()
            if myRoot then
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LP and p.Character then
                        local tRoot = p.Character:FindFirstChild("HumanoidRootPart")
                        local tHum = p.Character:FindFirstChildOfClass("Humanoid")
                        if tRoot and tHum and tHum.Health > 0 then
                            if (tRoot.Position - myRoot.Position).Magnitude <= KillAura.range then
                                pcall(function()
                                    firetouchinterest(myRoot, tRoot, 0)
                                    task.wait(0.001)
                                    firetouchinterest(myRoot, tRoot, 1)
                                end)
                                local tool = getHeldTool()
                                if tool then
                                    pcall(function() tool:Activate() end)
                                end
                            end
                        end
                    end
                end
            end
            task.wait(KillAura.delay)
        end
    end)
    notify("Kill Aura ON", C.red)
end

-- ═════════ Hitbox Expander ═════════
local Hitbox = { active = false, size = 20, originals = {} }
local function setHitbox(on)
    Hitbox.active = on
    if not on then
        for part, sz in pairs(Hitbox.originals) do
            if part and part.Parent then pcall(function() part.Size = sz end) end
        end
        Hitbox.originals = {}
        notify("Hitbox OFF", C.red); return
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            if hrp and not Hitbox.originals[hrp] then
                Hitbox.originals[hrp] = hrp.Size
                pcall(function() hrp.Size = Vector3.new(Hitbox.size, Hitbox.size, Hitbox.size) end)
                pcall(function() hrp.Transparency = 0.5 end)
                pcall(function() hrp.CanCollide = false end)
            end
        end
    end
    notify("Hitbox ON @ "..Hitbox.size, C.green)
end

-- ═════════ Anti-Stun / Anti-Ragdoll ═════════
local AntiStun = { active = false, conn = nil }
local function setAntiStun(on)
    AntiStun.active = on
    if AntiStun.conn then AntiStun.conn:Disconnect(); AntiStun.conn = nil end
    if not on then notify("Anti-Stun OFF", C.red); return end
    AntiStun.conn = RunService.Heartbeat:Connect(function()
        local hum = getHum()
        if hum then
            pcall(function()
                hum.PlatformStand = false
                hum.Sit = false
            end)
            if hum:GetState() == Enum.HumanoidStateType.Physics 
               or hum:GetState() == Enum.HumanoidStateType.FallingDown then
                pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            end
        end
    end)
    notify("Anti-Stun ON", C.green)
end

-- ═════════ God Mode (local) ═════════
local GodMode = { active = false, conn = nil }
local function setGodMode(on)
    GodMode.active = on
    if GodMode.conn then GodMode.conn:Disconnect(); GodMode.conn = nil end
    if not on then notify("God Mode OFF", C.red); return end
    GodMode.conn = RunService.Heartbeat:Connect(function()
        local hum = getHum()
        if hum and hum.Health < hum.MaxHealth then
            hum.Health = hum.MaxHealth
        end
    end)
    notify("God Mode ON (local)", C.cyan)
end

-- ═════════ Player Actions ═════════
local function findPlayer(name)
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name:lower() == name:lower() then return p end
    end
end
local function tpToPlayer(name)
    local p = findPlayer(name)
    if not p or not p.Character then notify("Не найден: "..name, C.gold); return end
    local tr = p.Character:FindFirstChild("HumanoidRootPart")
    local r = getRoot()
    if tr and r then
        r.CFrame = CFrame.new(tr.Position + Vector3.new(0, 3, 0))
        notify("TP -> "..p.Name, C.green)
    end
end
local function bringPlayer(name)
    -- только если сервер позволяет, обычно нет
    local p = findPlayer(name)
    if not p then notify("Не найден", C.gold); return end
    notify("Bring работает только если сервер шлёт позиции клиентов", C.gold)
    -- пытаемся найти ремоут для телепорта
    local found = false
    for _, rem in ipairs(RS:GetDescendants()) do
        if rem:IsA("RemoteEvent") then
            local ln = string.lower(rem.Name)
            if ln:find("tp") or ln:find("teleport") or ln:find("bring") then
                pcall(function() rem:FireServer(p.Character.HumanoidRootPart.CFrame) end)
                found = true
                break
            end
        end
    end
    if found then notify("Попытка через ремоут", C.green)
    else notify("Ремоут не найден", C.red) end
end
local function freezePlayer(name)
    local p = findPlayer(name)
    if not p or not p.Character then notify("Не найден", C.gold); return end
    -- сервер обычно блокирует, но попытка через свой root + ремоут
    local tr = p.Character:FindFirstChild("HumanoidRootPart")
    if not tr then return end
    -- Пытаемся анкорить только локально (видно тебе, не серверу)
    tr.Anchored = true
    notify("Локально заморожен: "..p.Name.." (сервер может перезаписать)", C.cyan)
    task.delay(2, function() if tr and tr.Parent then tr.Anchored = false end end)
end
local function killPlayer(name)
    local p = findPlayer(name)
    if not p or not p.Character then notify("Не найден", C.gold); return end
    -- Прямой TakeDamage клиентом — локально, не на сервере
    local hum = p.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function() hum:TakeDamage(hum.MaxHealth) end)
        notify("Kill попытка: "..p.Name.." (локально)", C.red)
    end
    -- поиск ремоута kill/damage
    for _, rem in ipairs(RS:GetDescendants()) do
        if rem:IsA("RemoteEvent") then
            local ln = string.lower(rem.Name)
            if ln:find("kill") or ln:find("damage") or ln:find("attack") then
                pcall(function() rem:FireServer(p) end)
            end
        end
    end
end
local function flingPlayer(name)
    local p = findPlayer(name)
    if not p or not p.Character then notify("Не найден", C.gold); return end
    local tr = p.Character:FindFirstChild("HumanoidRootPart")
    if not tr then return end
    -- локальный флинг (увидишь у себя)
    local bv = Instance.new("BodyAngularVelocity")
    bv.AngularVelocity = Vector3.new(1e5, 1e5, 1e5)
    bv.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
    bv.Parent = tr
    notify("Fling (локально): "..p.Name, C.red)
    task.delay(3, function() pcall(function() bv:Destroy() end) end)
end
local function spectate(name)
    local p = findPlayer(name)
    if not p or not p.Character then notify("Не найден", C.gold); return end
    local cam = workspace.CurrentCamera
    local tr = p.Character:FindFirstChild("HumanoidRootPart") or p.Character:FindFirstChild("Head")
    if tr then
        cam.CameraSubject = tr
        notify("Spectate: "..p.Name, C.cyan)
    end
end
local function stopSpectate()
    local cam = workspace.CurrentCamera
    local myChar = LP.Character
    if myChar then
        local hum = myChar:FindFirstChildOfClass("Humanoid")
        if hum then cam.CameraSubject = hum end
    end
    notify("Spectate off", C.dim)
end

-- ═════════ Tabs ═════════
local tabPlayers = addTab("Players", "P", 1)
local tabCombat  = addTab("Combat", "⚔", 2)
local tabVisuals = addTab("ESP", "👁", 3)
local tabMove    = addTab("Movement", "M", 4)
local tabExp     = addTab("Exploits", "E", 5)
local tabDupe    = addTab("Dupe", "D", 6)
local tabEgg     = addTab("Eggs", "🥚", 7)
local tabData    = addTab("Data", "📊", 8)

-- ═════════ Players Tab ═════════
section(tabPlayers, "Список игроков", 1)
local playersLabel = mk("TextLabel", {
    Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1,
    Text = "Нажми Refresh", TextColor3 = C.dim,
    Font = Enum.Font.GothamMedium, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2, ZIndex = 5,
}, tabPlayers)
pad(playersLabel, 4)

local playersCard = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 280),
    BackgroundColor3 = C.card, BorderSizePixel = 0,
    LayoutOrder = 3, ZIndex = 4,
}, tabPlayers)
round(playersCard, 8); stroke(playersCard, C.border, 1)

local playersScroll = mk("ScrollingFrame", {
    Size = UDim2.new(1, -8, 1, -8), Position = UDim2.new(0, 4, 0, 4),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent, ZIndex = 5,
}, playersCard)
pcall(function() playersScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, playersScroll)

local function renderPlayers()
    for _, c in ipairs(playersScroll:GetChildren()) do
        if not c:IsA("UIListLayout") then c:Destroy() end
    end
    local count = 0
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            count += 1
            local row = mk("Frame", {
                Size = UDim2.new(1, 0, 0, 56),
                BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 6,
            }, playersScroll)
            round(row, 4); stroke(row, C.border, 1)

            mk("TextLabel", {
                Size = UDim2.new(1, -8, 0, 20), Position = UDim2.new(0, 6, 0, 2),
                BackgroundTransparency = 1, Text = p.Name,
                TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7,
            }, row)

            local btnW = 60
            local btnH = 18
            local btnY = 24
            local bx = 4
            local function mkActionBtn(label, col, cb)
                local b = mk("TextButton", {
                    Size = UDim2.new(0, btnW, 0, btnH), Position = UDim2.new(0, bx, 0, btnY),
                    BackgroundColor3 = col, BorderSizePixel = 0,
                    Text = label, TextColor3 = Color3.new(1,1,1),
                    Font = Enum.Font.GothamBold, TextSize = 9,
                    AutoButtonColor = false, Active = true, ZIndex = 7,
                }, row)
                round(b, 3)
                b.MouseButton1Click:Connect(function() pcall(cb) end)
                bx = bx + btnW + 3
            end

            mkActionBtn("TP", C.accent, function() tpToPlayer(p.Name) end)
            mkActionBtn("Spectate", C.cyan, function() spectate(p.Name) end)
            mkActionBtn("Fling", C.orange, function() flingPlayer(p.Name) end)
            mkActionBtn("Freeze", C.gold, function() freezePlayer(p.Name) end)
            mkActionBtn("Kill", C.red, function() killPlayer(p.Name) end)
            mkActionBtn("Bring", C.pink, function() bringPlayer(p.Name) end)
        end
    end
    playersLabel.Text = "Игроков: " .. count
end

button(tabPlayers, "Refresh список", C.accent, renderPlayers, 4)
button(tabPlayers, "Stop Spectate (к себе)", nil, function() stopSpectate() end, 5)

section(tabPlayers, "Быстрые действия (по нику)", 6)
local pNameInput = inputField(tabPlayers, "Ник игрока", "", function() end, 7)
button(tabPlayers, "TP к игроку", C.accent, function() tpToPlayer(pNameInput.Value) end, 8)
button(tabPlayers, "Fling", C.orange, function() flingPlayer(pNameInput.Value) end, 9)
button(tabPlayers, "Freeze (локально)", C.gold, function() freezePlayer(pNameInput.Value) end, 10)
button(tabPlayers, "Kill (попытка)", C.red, function() killPlayer(pNameInput.Value) end, 11)
button(tabPlayers, "Spectate", C.cyan, function() spectate(pNameInput.Value) end, 12)

-- ═════════ Combat Tab ═════════
section(tabCombat, "Aimbot", 1)
local aimFovSlider = slider(tabCombat, "FOV", 50, 800, 200, function(v) Aimbot.fov = v end, 2)
local aimSmoothSlider = slider(tabCombat, "Smooth x100", 1, 100, 20, function(v) Aimbot.smooth = v/100 end, 3)
toggle(tabCombat, "Aimbot ON", false, setAimbot, 4)
toggle(tabCombat, "Silent Aim", false, setSilentAim, 5)

section(tabCombat, "Kill Aura", 6)
local auraRangeSlider = slider(tabCombat, "Range", 5, 100, 20, function(v) KillAura.range = v end, 7)
toggle(tabCombat, "Kill Aura", false, setKillAura, 8)

section(tabCombat, "Hitbox", 9)
local hbSizeSlider = slider(tabCombat, "Size", 5, 50, 20, function(v) Hitbox.size = v end, 10)
toggle(tabCombat, "Hitbox Expander", false, setHitbox, 11)

section(tabCombat, "Anti-Stun / God Mode", 12)
toggle(tabCombat, "Anti-Stun", false, setAntiStun, 13)
toggle(tabCombat, "God Mode (local)", false, setGodMode, 14)

-- ═════════ Visuals Tab ═════════
section(tabVisuals, "ESP игроков", 1)
toggle(tabVisuals, "Player ESP (highlight)", false, setESP, 2)
section(tabVisuals, "ESP предметов", 3)
toggle(tabVisuals, "Item ESP (egg/pet/tool)", false, setItemESP, 4)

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
    if not on then local h = getHum(); if h then h.UseJumpPower = true; h.JumpPower = 50 end; notify("Jump OFF", C.red); return end
    Jump.conn = RunService.Heartbeat:Connect(function()
        local h = getHum()
        if h then h.UseJumpPower = true; h.JumpPower = Jump.value end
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
    if not on then
        local h = getHum(); if h then h.PlatformStand = false end
        notify("Fly OFF", C.red); return
    end
    if not r then notify("Нет корня", C.red); return end
    local h = getHum(); if h then h.PlatformStand = true end
    Fly.bv = Instance.new("BodyVelocity")
    Fly.bv.Velocity = Vector3.zero; Fly.bv.MaxForce = Vector3.new(1e6,1e6,1e6)
    Fly.bv.Parent = r
    Fly.bg = Instance.new("BodyGyro")
    Fly.bg.MaxTorque = Vector3.new(1e6,1e6,1e6); Fly.bg.CFrame = r.CFrame; Fly.bg.Parent = r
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
    if not on then notify("InfJump OFF", C.red); return end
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
    local x = tonumber(tpX.Value) or 0
    local y = tonumber(tpY.Value) or 0
    local z = tonumber(tpZ.Value) or 0
    r.CFrame = CFrame.new(x, y, z)
    notify(string.format("TP -> %.1f, %.1f, %.1f", x, y, z), C.green)
end, 14)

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
    else notify("Anti-AFK OFF", C.red) end
end, 2)

section(tabExp, "Freeze self", 3)
toggle(tabExp, "Freeze Player", false, function(on)
    local r = getRoot()
    if r then r.Anchored = on end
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
    if not target then notify("Цель не найдена", C.red); return end
    local ok2, cl = pcall(function() return held:Clone() end)
    if not ok2 or not cl then notify("Clone fail", C.red); return end
    if rename and rename ~= "" then pcall(function() cl.Name = rename end) end
    cl.Parent = target
    notify("Клон: "..cl.Name, C.green)
end
button(tabDupe, "Дюп в Backpack", C.accent, function() cloneHeld("backpack", dupeNameInput.Value) end, 3)
button(tabDupe, "Дюп в Character", C.accent, function() cloneHeld("character", dupeNameInput.Value) end, 4)
button(tabDupe, "Дюп Copy_XXXX", nil, function() cloneHeld("backpack", "Copy_"..math.random(1,9999)) end, 5)

section(tabDupe, "Массовый клон", 6)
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
end, 7)

-- ═════════ Eggs Tab ═════════
local EggState = { Found = {} }
local EGG_KW = {"egg","pet","monster","animal","creature","dragon","unicorn","phoenix",
    "slime","cat","dog","bird","fish","beast","mob"}
local function isEgg(inst)
    local ln = string.lower(inst.Name)
    for _, k in ipairs(EGG_KW) do if string.find(ln, k, 1, true) then return true end end
    return false
end

section(tabEgg, "Сканер яиц/питомцев", 1)
local eggLabel = mk("TextLabel", {
    Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1,
    Text = "Нажми Сканировать", TextColor3 = C.dim,
    Font = Enum.Font.GothamMedium, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2, ZIndex = 5,
}, tabEgg)
pad(eggLabel, 4)

local eggScroll = mk("ScrollingFrame", {
    Size = UDim2.new(1, 0, 0, 180), BackgroundColor3 = C.card,
    BorderSizePixel = 0, CanvasSize = UDim2.new(0,0,0,0),
    ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent,
    LayoutOrder = 3, ZIndex = 4,
}, tabEgg)
round(eggScroll, 6); stroke(eggScroll, C.border, 1); pad(eggScroll, 4)
pcall(function() eggScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, eggScroll)

local function refreshEggs()
    for _, c in ipairs(eggScroll:GetChildren()) do
        if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end
    end
    eggLabel.Text = "Найдено: "..#EggState.Found
    for _, inst in ipairs(EggState.Found) do
        if inst and inst.Parent then
            local row = mk("TextButton", {
                Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = C.card2,
                BorderSizePixel = 0, Text = "", AutoButtonColor = false,
                Active = true, ZIndex = 5,
            }, eggScroll)
            round(row, 4); stroke(row, C.border, 1)
            mk("TextLabel", {
                Size = UDim2.new(0.7, 0, 1, 0), Position = UDim2.new(0, 6, 0, 0),
                BackgroundTransparency = 1, Text = safeTruncate(inst.Name, 28),
                TextColor3 = C.text, Font = Enum.Font.GothamSemibold, TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
            }, row)
            local cb = mk("TextButton", {
                Size = UDim2.new(0, 56, 0, 18), Position = UDim2.new(1, -62, 0.5, -9),
                BackgroundColor3 = C.accent, BorderSizePixel = 0,
                Text = "Дюп", TextColor3 = Color3.new(1,1,1),
                Font = Enum.Font.GothamBold, TextSize = 9,
                AutoButtonColor = false, Active = true, ZIndex = 6,
            }, row)
            round(cb, 3)
            cb.MouseButton1Click:Connect(function()
                local bp = getBackpack(); if not bp then return end
                local ok2, cl = pcall(function() return inst:Clone() end)
                if ok2 and cl then
                    cl.Name = inst.Name.."_"..math.random(1000, 9999)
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

button(tabEgg, "Дюпнуть ВСЁ", C.green, function()
    if #EggState.Found == 0 then notify("Сначала Сканировать", C.gold); return end
    local bp = getBackpack(); if not bp then return end
    local n = 0
    for _, inst in ipairs(EggState.Found) do
        if inst and inst.Parent then
            local ok2, cl = pcall(function() return inst:Clone() end)
            if ok2 and cl then
                cl.Name = inst.Name.."_"..math.random(1000, 9999)
                cl.Parent = bp; n += 1
            end
        end
    end
    notify("Клонировано: "..n, C.green)
end, 5)

-- ═════════ Data Manager ═════════
local DM = { Entries = {} }
local function collectAll()
    local entries = {}
    local function push(inst, prop, getter, setter, cat, t)
        if inst == gui or (inst.IsDescendantOf and inst:IsDescendantOf(gui)) then return end
        local okv = pcall(getter)
        if not okv then return end
        local hash = "?"
        pcall(function() hash = inst:GetFullName().."."..prop end)
        table.insert(entries, { inst=inst, prop=prop, getter=getter, setter=setter, cat=cat, t=t, hash=hash })
    end
    for _, root in ipairs({workspace, RS, LP}) do
        local okd, desc = pcall(function() return root:GetDescendants() end)
        if okd and desc then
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
            push(hum, "MaxHealth", function() return hum.MaxHealth end, function(v) hum.MaxHealth = tonumber(v) or 100 end, "human", "number")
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
    Size = UDim2.new(1, 0, 0, 340), BackgroundColor3 = C.card,
    BorderSizePixel = 0, CanvasSize = UDim2.new(0,0,0,0),
    ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent,
    LayoutOrder = 3, ZIndex = 4,
}, tabData)
round(dmScroll, 6); stroke(dmScroll, C.border, 1); pad(dmScroll, 4)
pcall(function() dmScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, dmScroll)

local dmBulkRow = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = C.card,
    BorderSizePixel = 0, LayoutOrder = 4, ZIndex = 4,
}, tabData)
round(dmBulkRow, 6); stroke(dmBulkRow, C.border, 1)
local dmBulkInput = mk("TextBox", {
    Size = UDim2.new(1, -80, 0, 24), Position = UDim2.new(0, 4, 0.5, -12),
    BackgroundColor3 = C.card2, BorderSizePixel = 0,
    Text = "", PlaceholderText = "set all value...",
    PlaceholderColor3 = C.dim, TextColor3 = C.text,
    Font = Enum.Font.Code, TextSize = 10,
    ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
}, dmBulkRow)
round(dmBulkInput, 4); pad(dmBulkInput, 3)
local dmSetAllBtn = mk("TextButton", {
    Size = UDim2.new(0, 70, 0, 24), Position = UDim2.new(1, -74, 0.5, -12),
    BackgroundColor3 = C.accent, BorderSizePixel = 0,
    Text = "Set ALL", TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold, TextSize = 10,
    AutoButtonColor = false, Active = true, ZIndex = 5,
}, dmBulkRow)
round(dmSetAllBtn, 4)

local dmRows = {}
local function renderDM()
    for _, c in ipairs(dmScroll:GetChildren()) do
        if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end
    end
    dmRows = {}
    local filter = string.lower(dmSearch.Text or "")
    local count = 0
    for _, e in ipairs(DM.Entries) do
        local match = (filter == "" or string.find(string.lower(e.hash), filter, 1, true))
        if match then
            count += 1
            if count > 250 then break end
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
            table.insert(dmRows, { valBox = vb, entry = e })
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
    if v == "" then return end
    for _, d in pairs(dmRows) do
        if d.entry then
            pcall(d.entry.setter, v)
            pcall(function() d.valBox.Text = safeTruncate(tostring(d.entry.getter()), 12) end)
        end
    end
    notify("Установлено всем", C.green)
end)

-- Activate first tab
for n, f in pairs(Tabs) do f.Visible = (n == "Players") end
for n, d in pairs(TabBtns) do
    local act = (n == "Players")
    d.btn.BackgroundColor3 = act and C.card2 or C.card
    d.btn.BackgroundTransparency = act and 0 or 0.3
    d.stroke.Color = act and C.borderHi or C.border
    d.ind.Visible = act
end

renderPlayers()

notify("Kaisar Panel v10 загружен", C.accent)
print("[Kaisar] BOOT OK")

end)

if ok then
    print("[Kaisar] BOOT COMPLETE")
else
    warn("[Kaisar] FATAL: "..tostring(err))
    if debug and debug.traceback then warn(debug.traceback()) end
end
