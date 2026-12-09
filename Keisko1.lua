-- Luau, Roblox executor, client-side
-- Kaisar Lite v3 — Steal Egg с 3 режимами TP + Anti-Lagback

print("[Kaisar Lite] BOOT v3")
local ok, err = pcall(function()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenSvc = game:GetService("TweenService")
local WS = workspace
local LP = Players.LocalPlayer
local PlayerGui = LP:FindFirstChildOfClass("PlayerGui")
if not PlayerGui then return end

for _, o in ipairs(PlayerGui:GetChildren()) do
    if o:IsA("ScreenGui") and o.Name:match("^Kaisar") then
        pcall(function() o:Destroy() end)
    end
end

local C = {
    bg=Color3.fromRGB(10,10,15), card=Color3.fromRGB(22,22,30), card2=Color3.fromRGB(30,30,42),
    hover=Color3.fromRGB(45,45,60), accent=Color3.fromRGB(124,58,237), accent2=Color3.fromRGB(59,130,246),
    green=Color3.fromRGB(16,185,129), red=Color3.fromRGB(239,68,68), gold=Color3.fromRGB(251,191,36),
    cyan=Color3.fromRGB(34,211,238), text=Color3.fromRGB(228,228,231), dim=Color3.fromRGB(113,113,122),
    border=Color3.fromRGB(45,45,58),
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
end
local function getHum() local c = LP.Character; return c and c:FindFirstChildOfClass("Humanoid") end
local function getRoot() local c = LP.Character; return c and c:FindFirstChild("HumanoidRootPart") end
local function getBP() return LP:FindFirstChildOfClass("Backpack") end
local function countTools()
    local bp = getBP(); if not bp then return 0 end
    local n = 0
    for _, c in ipairs(bp:GetChildren()) do if c:IsA("Tool") then n = n + 1 end end
    return n
end
local function objPos(o)
    if o:IsA("BasePart") then return o.Position end
    local p = o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart")
    return p and p.Position
end

-- ═════════ STATE ═════════
local S = {
    Speed = {on = false, val = 100, conn = nil},
    Jump = {on = false, val = 300, conn = nil},
    Spawn = nil,
    StealRange = 500,
    StealTotal = 0,
    StealFail = 0,
    AutoSteal = false,
    AutoThread = nil,
    TPMode = "moveto",  -- "moveto" | "tween" | "instant"
    TweenSpeed = 500,
    MoveTimeout = 5,
    WalkBoost = 500,
    AntiLagback = false,
    LagbackConn = nil,
    SavedPos = nil,
    kw = {"egg","pet","monster","animal","creature","dragon","unicorn","phoenix","slime","chick","mob","beast"},
}

-- ═════════ SPEED / JUMP ═════════
local function setSpeed(on, val)
    S.Speed.on = on
    if val then S.Speed.val = val end
    if S.Speed.conn then S.Speed.conn:Disconnect(); S.Speed.conn = nil end
    if not on then
        local h = getHum(); if h then h.WalkSpeed = 16 end
        return
    end
    S.Speed.conn = RunService.Heartbeat:Connect(function()
        local h = getHum(); if h then h.WalkSpeed = S.Speed.val end
    end)
    local h = getHum(); if h then h.WalkSpeed = S.Speed.val end
end

local function setJump(on, val)
    S.Jump.on = on
    if val then S.Jump.val = val end
    if S.Jump.conn then S.Jump.conn:Disconnect(); S.Jump.conn = nil end
    if not on then
        local h = getHum(); if h then h.UseJumpPower = true; h.JumpPower = 50 end
        return
    end
    S.Jump.conn = RunService.Heartbeat:Connect(function()
        local h = getHum(); if h then h.UseJumpPower = true; h.JumpPower = S.Jump.val end
    end)
end

-- ═════════ 3 РЕЖИМА TP ═════════
local function tpMoveTo(targetPos, timeout)
    timeout = timeout or S.MoveTimeout
    local hum = getHum()
    if not hum then return false end
    local oldSpeed = hum.WalkSpeed
    -- Boost speed на время движения
    hum.WalkSpeed = S.WalkBoost
    hum:MoveTo(targetPos)
    local startTime = tick()
    local r = getRoot()
    while tick() - startTime < timeout do
        if not r or not r.Parent then break end
        local dist = (r.Position - targetPos).Magnitude
        if dist < 6 then break end
        task.wait(0.05)
    end
    hum.WalkSpeed = S.Speed.on and S.Speed.val or oldSpeed
    return true
end

local function tpTween(targetPos, speed)
    speed = speed or S.TweenSpeed
    local r = getRoot()
    if not r then return false end
    local dist = (r.Position - targetPos).Magnitude
    if dist < 1 then return true end
    local duration = dist / speed
    pcall(function()
        local tw = TweenSvc:Create(r, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(targetPos)})
        tw:Play()
        tw.Completed:Wait()
    end)
    return true
end

local function tpInstant(targetPos)
    local r = getRoot()
    if r then r.CFrame = CFrame.new(targetPos) end
    return true
end

local function tpTo(targetPos)
    if not targetPos then return false end
    if S.TPMode == "moveto" then
        return tpMoveTo(targetPos)
    elseif S.TPMode == "tween" then
        return tpTween(targetPos)
    else
        return tpInstant(targetPos)
    end
end

-- ═════════ ANTI-LAGBACK ═════════
-- Хук: если сервер дёргает позицию назад во время операции — возвращаем
local function setAntiLagback(on)
    S.AntiLagback = on
    if S.LagbackConn then S.LagbackConn:Disconnect(); S.LagbackConn = nil end
    if not on then return end
    -- Следим за позицией root — если резко меняется назад, возвращаем
    local lastPos = nil
    S.LagbackConn = RunService.Heartbeat:Connect(function()
        local r = getRoot()
        if not r then return end
        if S.SavedPos then
            local diff = (r.Position - S.SavedPos).Magnitude
            -- если позиция сильно отличается от той что мы задали — значит откат
            if diff > 100 then
                pcall(function() r.CFrame = CFrame.new(S.SavedPos) end)
            end
        end
        lastPos = r.Position
    end)
end

-- ═════════ STEAL EGG ═════════
local function isEgg(o)
    local ln = string.lower(o.Name)
    for _, k in ipairs(S.kw) do
        if string.find(ln, k, 1, true) then return true end
    end
    for _, d in ipairs(o:GetDescendants()) do
        if d:IsA("ProximityPrompt") then
            local at = string.lower(d.ActionText or "")
            if at:find("collect") or at:find("pick") or at:find("grab") or at:find("take") or at:find("steal") then
                return true
            end
        end
    end
    return false
end

local function scanEggs()
    local found = {}
    local r = getRoot(); if not r then return found end
    local myPos = r.Position
    for _, o in ipairs(WS:GetDescendants()) do
        if (not LP.Character or not o:IsDescendantOf(LP.Character))
           and (o:IsA("Model") or o:IsA("Tool") or o:IsA("BasePart"))
           and isEgg(o) then
            local p = objPos(o)
            if p then
                local d = (p - myPos).Magnitude
                if d <= S.StealRange then
                    table.insert(found, {obj=o, pos=p, dist=d, name=o.Name})
                end
            end
        end
    end
    table.sort(found, function(a,b) return a.dist < b.dist end)
    return found
end

local function grabEgg(o)
    if not o or not o.Parent then return false end
    local before = countTools()
    for _, d in ipairs(o:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Enabled then
            pcall(function()
                d:InputHoldBegin()
                if (d.HoldDuration or 0) > 0 then task.wait(d.HoldDuration) end
                d:InputHoldEnd()
            end)
        end
    end
    for _, d in ipairs(o:GetDescendants()) do
        if d:IsA("ClickDetector") and d.Enabled then
            pcall(function() fireclickdetector(d) end)
        end
    end
    local r = getRoot()
    if r then
        local part = o:IsA("BasePart") and o or (o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart"))
        if part then
            pcall(function()
                firetouchinterest(r, part, 0)
                task.wait(0.02)
                firetouchinterest(r, part, 1)
            end)
        end
    end
    task.wait(0.2)
    return countTools() > before
end

local function stealOnce()
    local eggs = scanEggs()
    if #eggs == 0 then return false, "Нет яиц в радиусе" end
    local egg = eggs[1]
    local r = getRoot()
    if not r then return false, "Нет персонажа" end

    -- TP к яйцу (по режиму)
    if S.AntiLagback then S.SavedPos = egg.pos + Vector3.new(0, 4, 0) end
    tpTo(egg.pos + Vector3.new(0, 4, 0))
    task.wait(0.2)

    local grabbed = grabEgg(egg.obj)

    -- TP на спавн
    task.wait(0.1)
    if S.Spawn then
        if S.AntiLagback then S.SavedPos = S.Spawn.Position + Vector3.new(0, 3, 0) end
        tpTo(S.Spawn.Position + Vector3.new(0, 3, 0))
    end
    task.wait(0.1)
    if S.AntiLagback then S.SavedPos = nil end

    return grabbed, egg.name
end

-- ═════════ GUI ═════════
local gui = Instance.new("ScreenGui")
gui.Name = "KaisarLite"; gui.ResetOnSpawn = false; gui.DisplayOrder = 100
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global; gui.Parent = PlayerGui

local win = mk("Frame", {
    Size = UDim2.new(0, 440, 0, 640), Position = UDim2.new(0.5, -220, 0.5, -320),
    BackgroundColor3 = C.bg, BorderSizePixel = 0, Active = true, ClipsDescendants = true, ZIndex = 1,
}, gui)
round(win, 14); stroke(win, C.border, 1)

local header = mk("Frame", { Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = C.card, BorderSizePixel = 0, ZIndex = 2 }, win)
round(header, 14)
mk("Frame", {
    Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 0, 1, -20),
    BackgroundColor3 = C.card, BorderSizePixel = 0, ZIndex = 2,
}, header)

local logo = mk("Frame", {
    Size = UDim2.new(0, 32, 0, 32), Position = UDim2.new(0, 12, 0, 10),
    BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 3,
}, header)
round(logo, 8); gradient(logo, C.accent, C.accent2)
mk("TextLabel", {
    Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "K",
    TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 18, ZIndex = 4,
}, logo)

mk("TextLabel", {
    Size = UDim2.new(0, 300, 0, 22), Position = UDim2.new(0, 54, 0, 10),
    BackgroundTransparency = 1, Text = "Kaisar Lite v3",
    TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
}, header)
mk("TextLabel", {
    Size = UDim2.new(0, 300, 0, 14), Position = UDim2.new(0, 54, 0, 30),
    BackgroundTransparency = 1, Text = "speed · jump · steal (bypass)",
    TextColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
}, header)

local closeBtn = mk("TextButton", {
    Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(1, -36, 0.5, -14),
    BackgroundColor3 = C.red, BorderSizePixel = 0, Text = "X",
    TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 14,
    AutoButtonColor = false, Active = true, ZIndex = 3,
}, header)
round(closeBtn, 6)
closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

do
    local drag, ds, sp = false, nil, nil
    header.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = true; ds = i.Position; sp = win.Position end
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
    Size = UDim2.new(1, -16, 1, -68), Position = UDim2.new(0, 8, 0, 60),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0), ScrollBarThickness = 4,
    ScrollBarImageColor3 = C.accent, ZIndex = 2,
}, win)
pcall(function() content.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, content)

local function section(txt, icon, order)
    local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 3 }, content)
    round(f, 8); stroke(f, C.border, 1)
    local bar = mk("Frame", { Size = UDim2.new(0, 4, 0, 16), Position = UDim2.new(0, 10, 0.5, -8),
        BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 4 }, f)
    round(bar, 2); gradient(bar, C.accent, C.accent2)
    mk("TextLabel", { Size = UDim2.new(1, -28, 1, 0), Position = UDim2.new(0, 22, 0, 0),
        BackgroundTransparency = 1, Text = (icon and icon.." " or "")..txt,
        TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 }, f)
end

local function toggle(parent, label, init, cb, order)
    local card = mk("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 3 }, parent)
    round(card, 8); stroke(card, C.border, 1)
    mk("TextLabel", { Size = UDim2.new(1, -70, 1, 0), Position = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 }, card)
    local track = mk("Frame", { Size = UDim2.new(0, 44, 0, 24), Position = UDim2.new(1, -54, 0.5, -12),
        BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 4 }, card)
    round(track, 12); local trSt = stroke(track, C.border, 1)
    local knob = mk("Frame", { Size = UDim2.new(0, 18, 0, 18), Position = UDim2.new(0, 3, 0.5, -9),
        BackgroundColor3 = C.dim, BorderSizePixel = 0, ZIndex = 5 }, track)
    round(knob, 9)
    local click = mk("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        Text = "", Active = true, ZIndex = 6 }, card)
    local st = { Value = init or false }
    local function r()
        if st.Value then
            track.BackgroundColor3 = C.green; trSt.Color = C.green
            knob.Position = UDim2.new(1, -21, 0.5, -9); knob.BackgroundColor3 = Color3.new(1,1,1)
        else
            track.BackgroundColor3 = C.card2; trSt.Color = C.border
            knob.Position = UDim2.new(0, 3, 0.5, -9); knob.BackgroundColor3 = C.dim
        end
    end
    r()
    click.MouseButton1Click:Connect(function() st.Value = not st.Value; r(); pcall(cb, st.Value) end)
    return st
end

local function slider(parent, label, minv, maxv, def, cb, order, step)
    step = step or 1
    local card = mk("Frame", { Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 3 }, parent)
    round(card, 8); stroke(card, C.border, 1)
    mk("TextLabel", { Size = UDim2.new(1, -100, 0, 18), Position = UDim2.new(0, 14, 0, 6),
        BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 }, card)
    local vlbl = mk("TextLabel", { Size = UDim2.new(0, 80, 0, 18), Position = UDim2.new(1, -94, 0, 6),
        BackgroundTransparency = 1, Text = tostring(def), TextColor3 = C.accent,
        Font = Enum.Font.GothamBold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 4 }, card)
    local track = mk("Frame", { Size = UDim2.new(1, -28, 0, 6), Position = UDim2.new(0, 14, 0, 34),
        BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 4 }, card)
    round(track, 3)
    local fill = mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.accent,
        BorderSizePixel = 0, ZIndex = 5 }, track)
    round(fill, 3); gradient(fill, C.accent, C.accent2)
    local knob = mk("Frame", { Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new(0, -7, 0.5, -7),
        BackgroundColor3 = Color3.new(1,1,1), BorderSizePixel = 0, ZIndex = 6 }, track)
    round(knob, 7)
    local db = mk("TextButton", { Size = UDim2.new(1, 20, 1, 24), Position = UDim2.new(0, -10, 0, -9),
        BackgroundTransparency = 1, Text = "", Active = true, ZIndex = 7 }, track)
    local st = { Value = def }
    local function setX(x)
        local pct = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        local val = minv + (maxv - minv) * pct
        val = math.floor(val / step) * step
        st.Value = val
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, -7, 0.5, -7)
        vlbl.Text = tostring(math.floor(val))
        pcall(cb, val)
    end
    do
        local pct = (def - minv) / (maxv - minv)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, -7, 0.5, -7)
    end
    local dg = false
    db.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then dg = true; setX(i.Position.X) end
    end)
    UIS.InputChanged:Connect(function(i)
        if dg and i.UserInputType == Enum.UserInputType.MouseMovement then setX(i.Position.X) end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then dg = false end
    end)
    return st
end

local function button(parent, label, color, cb, order, height)
    local b = mk("TextButton", { Size = UDim2.new(1, 0, 0, height or 40), BackgroundColor3 = C.card2,
        BorderSizePixel = 0, Text = label, TextColor3 = C.text,
        Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false,
        Active = true, LayoutOrder = order or 0, ZIndex = 3 }, parent)
    round(b, 8); stroke(b, C.border, 1)
    if color then
        local g = mk("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = color,
            BackgroundTransparency = 0.65, BorderSizePixel = 0, ZIndex = 2 }, b)
        round(g, 8); gradient(g, color, C.accent2)
        b.TextColor3 = Color3.new(1,1,1)
    end
    b.MouseEnter:Connect(function() TweenSvc:Create(b, TweenInfo.new(0.15), {BackgroundColor3 = C.hover}):Play() end)
    b.MouseLeave:Connect(function() TweenSvc:Create(b, TweenInfo.new(0.15), {BackgroundColor3 = C.card2}):Play() end)
    b.MouseButton1Click:Connect(function() pcall(cb) end)
    return b
end

local function status(parent, order)
    local lbl = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = C.card2,
        BorderSizePixel = 0, Text = "Готов", TextColor3 = C.dim,
        Font = Enum.Font.Code, TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = order or 0, ZIndex = 3 }, parent)
    round(lbl, 6); stroke(lbl, C.border, 1); pad(lbl, 6)
    return lbl
end

-- Notifications
local nHost = mk("Frame", { Size = UDim2.new(0, 260, 0, 100), Position = UDim2.new(1, -280, 0, 60),
    BackgroundTransparency = 1, ZIndex = 20 }, gui)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, nHost)
local function notify(text, color)
    local c = mk("Frame", { Size = UDim2.new(1, 0, 0, 34), Position = UDim2.new(1, 300, 0, 0),
        BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 21 }, nHost)
    round(c, 8); stroke(c, color or C.accent, 1, 0.2)
    local bar = mk("Frame", { Size = UDim2.new(0, 3, 0, 22), Position = UDim2.new(0, 8, 0.5, -11),
        BackgroundColor3 = color or C.accent, BorderSizePixel = 0, ZIndex = 22 }, c)
    round(bar, 2)
    mk("TextLabel", { Size = UDim2.new(1, -24, 1, 0), Position = UDim2.new(0, 18, 0, 0),
        BackgroundTransparency = 1, Text = text, TextColor3 = C.text,
        Font = Enum.Font.GothamMedium, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, ZIndex = 22 }, c)
    TweenSvc:Create(c, TweenInfo.new(0.3), {Position = UDim2.new(0, 0, 0, 0)}):Play()
    task.delay(3, function()
        if c then
            TweenSvc:Create(c, TweenInfo.new(0.3), {Position = UDim2.new(1, 300, 0, 0), BackgroundTransparency = 1}):Play()
            task.wait(0.3)
            if c then c:Destroy() end
        end
    end)
end

-- ═════════ BUILD UI ═════════
section("Скорость", "⚡", 1)
local speedSlider = slider(content, "WalkSpeed", 16, 10000, 100, function(v)
    if S.Speed.on then setSpeed(true, v) end
end, 2)
toggle(content, "Speedhack", false, function(on) setSpeed(on, speedSlider.Value) end, 3)

section("Прыжок", "🦘", 4)
local jumpSlider = slider(content, "JumpPower", 50, 10000, 300, function(v)
    if S.Jump.on then setJump(true, v) end
end, 5)
toggle(content, "Jumphack", false, function(on) setJump(on, jumpSlider.Value) end, 6)

section("Режим TP (обход анти-ТП)", "🚀", 7)
local tpmodeStatus = mk("TextLabel", {
    Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.card2, BorderSizePixel = 0,
    Text = "Режим: MoveTo (пешком, безопасный)",
    TextColor3 = C.green, Font = Enum.Font.GothamSemibold, TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 8, ZIndex = 3,
}, content)
round(tpmodeStatus, 6); stroke(tpmodeStatus, C.border, 1); pad(tpmodeStatus, 6)

local function setTPMode(mode, label, color)
    S.TPMode = mode
    tpmodeStatus.Text = "Режим: " .. label
    tpmodeStatus.TextColor3 = color
end
button(content, "🚶 MoveTo (пешком — античит не палит)", C.green, function()
    setTPMode("moveto", "MoveTo (безопасный)", C.green)
end, 9)
button(content, "💨 Tween (плавно — для средних)", C.cyan, function()
    setTPMode("tween", "Tween (плавный)", C.cyan)
end, 10)
button(content, "⚡ Instant (для слабых античитов)", C.gold, function()
    setTPMode("instant", "Instant (быстрый)", C.gold)
end, 11)

slider(content, "WalkSpeed boost (для MoveTo)", 100, 2000, 500, function(v)
    S.WalkBoost = v
end, 12)
slider(content, "Tween speed (studs/sec)", 100, 2000, 500, function(v)
    S.TweenSpeed = v
end, 13)

section("Anti-Lagback", "🛡", 14)
toggle(content, "Anti-Lagback (блокирует откат)", false, function(on)
    setAntiLagback(on)
    notify(on and "Anti-Lagback ON" or "Anti-Lagback OFF", on and C.green or C.red)
end, 15)

section("Украсть яйцо", "🥚", 16)

local spawnStatus = mk("TextLabel", {
    Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = C.card2, BorderSizePixel = 0,
    Text = "Спавн: не задан", TextColor3 = C.dim, Font = Enum.Font.Code, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 17, ZIndex = 3,
}, content)
round(spawnStatus, 6); stroke(spawnStatus, C.border, 1); pad(spawnStatus, 6)

local function updateSpawnLabel()
    if S.Spawn then
        spawnStatus.Text = ("Спавн: X=%.0f Y=%.0f Z=%.0f"):format(S.Spawn.X, S.Spawn.Y, S.Spawn.Z)
        spawnStatus.TextColor3 = C.green
    else
        spawnStatus.Text = "Спавн: не задан"
        spawnStatus.TextColor3 = C.dim
    end
end

button(content, "📍 Запомнить спавн", C.cyan, function()
    local r = getRoot()
    if not r then return end
    S.Spawn = r.CFrame
    updateSpawnLabel()
    notify("Спавн сохранён", C.green)
end, 18)

button(content, "🏠 TP на спавн сейчас", C.accent, function()
    if not S.Spawn then notify("Спавн не задан", C.gold); return end
    tpTo(S.Spawn.Position + Vector3.new(0, 3, 0))
    notify("TP на спавн", C.green)
end, 19)

slider(content, "Радиус поиска (м)", 50, 2000, 500, function(v)
    S.StealRange = v
end, 20)

local stealStatus = status(content, 21)

button(content, "🥚 УКРАСТЬ ЯЙЦО", C.green, function()
    if not S.Spawn then notify("Сначала запомни спавн!", C.gold); return end
    stealStatus.Text = "Ищу яйцо..."
    stealStatus.TextColor3 = C.cyan
    task.spawn(function()
        local ok2, name = stealOnce()
        if ok2 then
            stealStatus.Text = "✓ Украл: " .. tostring(name)
            stealStatus.TextColor3 = C.green
            notify("✓ " .. tostring(name), C.green)
            S.StealTotal = S.StealTotal + 1
        else
            stealStatus.Text = "✗ " .. tostring(name)
            stealStatus.TextColor3 = C.gold
            notify(tostring(name), C.gold)
        end
    end)
end, 22, 50)

button(content, "▶ AUTO STEAL (цикл)", C.gold, function()
    if S.AutoSteal then
        S.AutoSteal = false
        if S.AutoThread then pcall(task.cancel, S.AutoThread); S.AutoThread = nil end
        notify("Auto STOP", C.red)
        return
    end
    if not S.Spawn then notify("Сначала запомни спавн!", C.gold); return end
    S.AutoSteal = true
    S.StealTotal = 0
    S.StealFail = 0
    notify("AUTO STEAL START", C.green)
    S.AutoThread = task.spawn(function()
        while S.AutoSteal do
            local ok2, name = stealOnce()
            if ok2 then
                S.StealTotal = S.StealTotal + 1
                stealStatus.Text = ("✓ %s | total: %d"):format(tostring(name), S.StealTotal)
                stealStatus.TextColor3 = C.green
            else
                S.StealFail = S.StealFail + 1
                stealStatus.Text = ("✗ %s | fail: %d"):format(tostring(name), S.StealFail)
                stealStatus.TextColor3 = C.gold
                if S.StealFail >= 5 then
                    S.AutoSteal = false
                    notify("Auto STOP: 5 фейлов", C.red)
                    break
                end
            end
            task.wait(0.3)
        end
        S.AutoThread = nil
    end)
end, 23, 44)

button(content, "⏹ СТОП", C.red, function()
    S.AutoSteal = false
    if S.AutoThread then pcall(task.cancel, S.AutoThread); S.AutoThread = nil end
    stealStatus.Text = "Остановлено"
    stealStatus.TextColor3 = C.red
end, 24)

updateSpawnLabel()
notify("Kaisar Lite v3 загружен", C.accent)
task.delay(0.5, function() notify("Для Steal an Egg: MoveTo режим", C.cyan) end)

end)

if ok then
    print("[Kaisar Lite] ✓ v3 работает")
else
    warn("[Kaisar Lite] FATAL: "..tostring(err))
    if debug and debug.traceback then warn(debug.traceback()) end
end
