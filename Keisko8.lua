-- Luau, Roblox executor, client-side
-- Kaisar Lite v9 — strict egg<N> filter, per-location batch, post-return pause, minimize, auto-repeat

print("[Kaisar Lite v9] BOOT")
local ok, err = pcall(function()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenSvc = game:GetService("TweenService")
local WS = workspace
local LP = Players.LocalPlayer

local function getPG() return LP:FindFirstChildOfClass("PlayerGui") end
local PlayerGui = getPG()
if not PlayerGui then
    local t0 = tick()
    repeat task.wait(0.1); PlayerGui = getPG() until PlayerGui or tick() - t0 > 10
end
if not PlayerGui then warn("[Kaisar Lite v9] PlayerGui недоступен"); return end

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

local function countToolsTotal()
    local n = 0
    local bp = getBP()
    if bp then
        for _, c in ipairs(bp:GetChildren()) do if c:IsA("Tool") then n = n + 1 end end
    end
    local ch = LP.Character
    if ch then
        for _, c in ipairs(ch:GetChildren()) do if c:IsA("Tool") then n = n + 1 end end
    end
    return n
end
local function hasToolInHand()
    local ch = LP.Character
    if not ch then return false end
    for _, c in ipairs(ch:GetChildren()) do
        if c:IsA("Tool") then return true end
    end
    return false
end
local function objPos(o)
    if o:IsA("BasePart") then return o.Position end
    local p = o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart")
    return p and p.Position
end
local function waitForChar(timeout)
    timeout = timeout or 5
    local t0 = tick()
    while tick() - t0 < timeout do
        if getRoot() then return true end
        task.wait(0.1)
    end
    return false
end
local function getTopContainer(o)
    local last, cur = o, o
    while cur and cur.Parent and cur.Parent ~= WS do
        last = cur; cur = cur.Parent
    end
    if cur and cur ~= o and cur.Parent == WS then return cur end
    return nil
end

-- ═════════ STRICT EGG FILTER ═════════
-- Подходит только имя по шаблону: egg<число>
-- примеры: egg1, egg2, egg3, egg10, egg2024, EGG7
-- НЕ подходит: eggShell, my_egg, egg_pet, easter_egg, egg (без числа)
local function isEgg(o)
    local nm = o.Name
    if type(nm) ~= "string" then return false end
    local ln = string.lower(nm)
    -- ^egg затем одна или более цифр, до конца (без хвостов)
    if string.match(ln, "^egg%d+$") then return true end
    -- на случай пробелов по краям: " egg12 "
    local trimmed = string.match(ln, "^%s*(.-)%s*$") or ln
    if string.match(trimmed, "^egg%d+$") then return true end
    return false
end

local S = {
    Speed = {on=false, val=100, conn=nil},
    Jump = {on=false, val=300, conn=nil},
    Eggs = {}, Locations = {}, CurrentLocation = nil,
    ScanRange = 2000, TPMode = "moveto",
    WalkBoost = 500, TweenSpeed = 500, MoveTimeout = 5,
    Auto = false, AutoThread = nil, Total = 0, Fail = 0,
    SpawnPos = nil, SpawnReturnEach = false, SpawnReturnEnd = true,
    LocationOnly = true, GrabTimeout = 3,
    PostReturnDelay = 1.0, BetweenEggsDelay = 0.15,
    AutoRepeat = false, Minimized = false,
}

local function setSpeed(on, val)
    S.Speed.on = on
    if val then S.Speed.val = val end
    if S.Speed.conn then S.Speed.conn:Disconnect(); S.Speed.conn = nil end
    if not on then
        local h = getHum(); if h then pcall(function() h.WalkSpeed = 16 end) end
        return
    end
    S.Speed.conn = RunService.Heartbeat:Connect(function()
        local h = getHum(); if h then pcall(function() h.WalkSpeed = S.Speed.val end) end
    end)
    local h = getHum(); if h then pcall(function() h.WalkSpeed = S.Speed.val end) end
end

local function setJump(on, val)
    S.Jump.on = on
    if val then S.Jump.val = val end
    if S.Jump.conn then S.Jump.conn:Disconnect(); S.Jump.conn = nil end
    if not on then
        local h = getHum(); if h then pcall(function() h.UseJumpPower = true; h.JumpPower = 50 end) end
        return
    end
    S.Jump.conn = RunService.Heartbeat:Connect(function()
        local h = getHum(); if h then pcall(function() h.UseJumpPower = true; h.JumpPower = S.Jump.val end) end
    end)
end

local function tpMoveTo(targetPos, timeout)
    timeout = timeout or S.MoveTimeout
    local hum = getHum(); if not hum then return false end
    local oldSpeed = hum.WalkSpeed
    pcall(function() hum.WalkSpeed = S.WalkBoost end)
    hum:MoveTo(targetPos)
    local st = tick()
    while tick() - st < timeout do
        local r = getRoot()
        if not r or not r.Parent then break end
        if (r.Position - targetPos).Magnitude < 6 then break end
        task.wait(0.05)
    end
    pcall(function() hum.WalkSpeed = S.Speed.on and S.Speed.val or oldSpeed end)
    return true
end

local function tpTween(targetPos, speed)
    speed = speed or S.TweenSpeed
    local r = getRoot(); if not r then return false end
    local dist = (r.Position - targetPos).Magnitude
    if dist < 1 then return true end
    local duration = math.max(dist / speed, 0.05)
    pcall(function()
        local tw = TweenSvc:Create(r, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(targetPos)})
        tw:Play(); tw.Completed:Wait()
    end)
    return true
end

local function tpInstant(targetPos)
    local r = getRoot(); if not r then return false end
    r.CFrame = CFrame.new(targetPos)
    return true
end

local function tpTo(targetPos)
    if not targetPos or not getRoot() then return false end
    if S.TPMode == "moveto" then return tpMoveTo(targetPos)
    elseif S.TPMode == "tween" then return tpTween(targetPos)
    else return tpInstant(targetPos) end
end

local EggRows = {}
local eggListScroll
local scanLabel
local locLabel
local headerSub

local function scanAll()
    S.Eggs = {}; S.Locations = {}; S.CurrentLocation = nil
    local r = getRoot(); if not r then return {} end
    local myPos = r.Position
    local raw = {}
    for _, o in ipairs(WS:GetDescendants()) do
        if (not LP.Character or not o:IsDescendantOf(LP.Character))
           and (o:IsA("Model") or o:IsA("Tool") or o:IsA("BasePart"))
           and isEgg(o) then
            local p = objPos(o)
            if p then
                local d = (p - myPos).Magnitude
                if d <= S.ScanRange then
                    local loc = getTopContainer(o)
                    table.insert(raw, {obj=o, pos=p, dist=d, name=o.Name, loc=loc})
                end
            end
        end
    end
    local groups = {}
    for _, e in ipairs(raw) do
        local key = e.loc and e.loc.Name or "(workspace)"
        if not groups[key] then groups[key] = {name=key, loc=e.loc, eggs={}} end
        table.insert(groups[key].eggs, e)
    end
    S.Locations = groups
    local bestName, bestDist = nil, math.huge
    for k, g in pairs(groups) do
        for _, e in ipairs(g.eggs) do
            if e.dist < bestDist then bestDist = e.dist; bestName = k end
        end
    end
    S.CurrentLocation = bestName
    if S.LocationOnly and bestName then
        for _, e in ipairs(groups[bestName].eggs) do table.insert(S.Eggs, e) end
    else
        for _, e in ipairs(raw) do table.insert(S.Eggs, e) end
    end
    table.sort(S.Eggs, function(a,b) return a.dist < b.dist end)
    return S.Eggs
end

local function rememberSpawn()
    local r = getRoot(); if r then S.SpawnPos = r.Position; return true end
    return false
end
local function returnToSpawnInstant()
    if not S.SpawnPos then return false end
    local r = getRoot(); if not r then return false end
    r.CFrame = CFrame.new(S.SpawnPos + Vector3.new(0, 3, 0))
    return true
end

local function grabEgg(o)
    if not o or not o.Parent then return false end
    local before = countToolsTotal()
    for _, d in ipairs(o:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Enabled then
            pcall(function()
                d:InputHoldBegin()
                local hd = d.HoldDuration or 0
                if hd > 0 then task.wait(math.min(hd, 3)) end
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
    local t0 = tick()
    while tick() - t0 < S.GrabTimeout do
        if hasToolInHand() then return true end
        if countToolsTotal() > before then return true end
        if not o.Parent then return true end
        task.wait(0.1)
    end
    return false
end

local logLbl
local logLines = {}
local function log(msg)
    table.insert(logLines, 1, tostring(msg))
    if #logLines > 40 then table.remove(logLines) end
    if logLbl then
        pcall(function()
            local arr = {}
            for i = 1, math.min(#logLines, 24) do table.insert(arr, logLines[i]) end
            logLbl.Text = table.concat(arr, "\n")
        end)
    end
    print("[Kaisar] " .. tostring(msg))
end
local function setHeaderSub(t)
    if headerSub then pcall(function() headerSub.Text = t end) end
end

local function stealOne(egg)
    if not egg or not egg.obj or not egg.obj.Parent then return false end
    if not waitForChar(3) then log("нет персонажа — пропуск"); return false end
    log(("→ %s (%.0fm)"):format(egg.name, egg.dist))
    tpTo(egg.pos + Vector3.new(0, 2, 0))
    task.wait(0.1)
    local okG = grabEgg(egg.obj)
    if okG then
        log(("  ✓ %s"):format(egg.name))
        S.Total = S.Total + 1
        if S.SpawnReturnEach and S.SpawnPos then
            returnToSpawnInstant()
            if S.PostReturnDelay > 0 then task.wait(S.PostReturnDelay) end
        end
    else
        log(("  ✗ %s (пропуск)"):format(egg.name))
        S.Fail = S.Fail + 1
    end
    return okG
end

local function stealAll()
    if S.AutoThread then return end
    if #S.Eggs == 0 then
        scanAll()
        if #S.Eggs == 0 then log("Нет яиц egg<N> в радиусе"); return end
    end
    S.Auto = true
    S.Total = 0; S.Fail = 0

    S.AutoThread = task.spawn(function()
        local round = 1
        while S.Auto do
            local total = #S.Eggs
            log(("═══ Раунд %d: %d яиц @ %s ═══"):format(round, total, S.CurrentLocation or "?"))
            setHeaderSub(("R%d · 0/%d"):format(round, total))

            for i, e in ipairs(S.Eggs) do
                if not S.Auto then break end
                if e.obj and e.obj.Parent then
                    stealOne(e)
                    setHeaderSub(("R%d · %d/%d"):format(round, i, total))
                    if S.BetweenEggsDelay > 0 then task.wait(S.BetweenEggsDelay) end
                end
            end

            if S.SpawnReturnEnd and S.SpawnPos then
                log("  ↩ назад на спавн")
                if not waitForChar(3) then log("  нет персонажа — пауза пропущена") else
                    returnToSpawnInstant()
                    if S.PostReturnDelay > 0 then
                        log(("  ⏳ пауза %.1fs"):format(S.PostReturnDelay))
                        task.wait(S.PostReturnDelay)
                    end
                end
            end

            if not S.Auto then break end
            if not S.AutoRepeat then
                log(("═══ END: %d собрано, %d пропущено ═══"):format(S.Total, S.Fail))
                setHeaderSub(("END: %d ✓ / %d ✗"):format(S.Total, S.Fail))
                break
            end

            scanAll()
            if #S.Eggs == 0 then
                log(("═══ END (нет яиц): %d собрано, %d пропущено ═══"):format(S.Total, S.Fail))
                setHeaderSub(("END: %d ✓ / %d ✗"):format(S.Total, S.Fail))
                break
            end
            round = round + 1
            if round > 50 then log("Лимит раундов — стоп"); break end
        end
        S.Auto = false
        S.AutoThread = nil
    end)
end

-- ═════════ GUI ═════════
local gui = Instance.new("ScreenGui")
gui.Name = "KaisarLite"; gui.ResetOnSpawn = false; gui.DisplayOrder = 100
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global; gui.Parent = PlayerGui

local EXPANDED = UDim2.new(0, 460, 0, 700)
local COLLAPSED = UDim2.new(0, 240, 0, 52)

local win = mk("Frame", {
    Size = EXPANDED, Position = UDim2.new(0.5, -230, 0.5, -350),
    BackgroundColor3 = C.bg, BorderSizePixel = 0, Active = true, ClipsDescendants = true, ZIndex = 1,
}, gui)
round(win, 14); stroke(win, C.border, 1)

local header = mk("Frame", { Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = C.card, BorderSizePixel = 0, ZIndex = 2 }, win)
round(header, 14)
mk("Frame", { Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 0, 1, -20),
    BackgroundColor3 = C.card, BorderSizePixel = 0, ZIndex = 2 }, header)

local logoFrame = mk("Frame", { Size = UDim2.new(0, 32, 0, 32), Position = UDim2.new(0, 12, 0, 10),
    BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 3 }, header)
round(logoFrame, 8); gradient(logoFrame, C.accent, C.accent2)
mk("TextLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "K",
    TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 18, ZIndex = 4 }, logoFrame)

local titleLabel = mk("TextLabel", { Size = UDim2.new(0, 300, 0, 22), Position = UDim2.new(0, 54, 0, 10),
    BackgroundTransparency = 1, Text = "Kaisar Lite v9",
    TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3 }, header)

headerSub = mk("TextLabel", { Size = UDim2.new(0, 300, 0, 14), Position = UDim2.new(0, 54, 0, 30),
    BackgroundTransparency = 1, Text = "egg1, egg2, egg3 ... strict",
    TextColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3 }, header)

local statusLabel = mk("TextLabel", { Size = UDim2.new(0, 140, 0, 18), Position = UDim2.new(0, 12, 0.5, -9),
    BackgroundTransparency = 1, Text = "Kaisar v9 · idle",
    TextColor3 = C.text, Font = Enum.Font.Code, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, Visible = false, ZIndex = 3 }, header)

local minBtn = mk("TextButton", { Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(1, -72, 0.5, -14),
    BackgroundColor3 = C.card2, BorderSizePixel = 0, Text = "−",
    TextColor3 = C.text, Font = Enum.Font.GothamBlack, TextSize = 16,
    AutoButtonColor = false, Active = true, ZIndex = 3 }, header)
round(minBtn, 6); stroke(minBtn, C.border, 1)

local closeBtn = mk("TextButton", { Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(1, -36, 0.5, -14),
    BackgroundColor3 = C.red, BorderSizePixel = 0, Text = "X",
    TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 14,
    AutoButtonColor = false, Active = true, ZIndex = 3 }, header)
round(closeBtn, 6)
closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

local function setMinimized(v)
    S.Minimized = v
    if v then
        win.Size = COLLAPSED
        content.Visible = false
        logoFrame.Visible = false
        titleLabel.Visible = false
        headerSub.Visible = false
        statusLabel.Visible = true
        minBtn.Text = "+"
    else
        win.Size = EXPANDED
        content.Visible = true
        logoFrame.Visible = true
        titleLabel.Visible = true
        headerSub.Visible = true
        statusLabel.Visible = false
        minBtn.Text = "−"
    end
end

minBtn.MouseButton1Click:Connect(function() setMinimized(not S.Minimized) end)

do
    local drag, ds, sp = false, nil, nil
    header.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = true; ds = i.Position; sp = win.Position end
    end)
    UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end end)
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

local function slider(parent, label, minv, maxv, def, cb, order, decimals)
    decimals = decimals or 0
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
    local function fmt(v)
        if decimals == 0 then return tostring(math.floor(v)) end
        return string.format("%." .. decimals .. "f", v)
    end
    local function setX(x)
        local pct = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        local val = minv + (maxv - minv) * pct
        st.Value = val
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, -7, 0.5, -7)
        vlbl.Text = fmt(val)
        pcall(cb, val)
    end
    do
        local pct = (def - minv) / (maxv - minv)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, -7, 0.5, -7)
        vlbl.Text = fmt(def)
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

local nHost = mk("Frame", { Size = UDim2.new(0, 260, 0, 100), Position = UDim2.new(1, -280, 0, 60),
    BackgroundTransparency = 1, ZIndex = 20 }, gui)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, nHost)
local function notify(text, color)
    local c = mk("Frame", { Size = UDim2.new(1, 0, 0, 34), Position = UDim2.new(1, 300, 0, 0),
        BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 21 }, nHost)
    round(c, 8); stroke(c, color or C.accent, 1)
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

-- ═════════ UI BUILD ═════════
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

section("Спавн", "🏠", 7)
local spawnLabel = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = C.card2,
    BorderSizePixel = 0, Text = "Спавн: не запомнен", TextColor3 = C.dim,
    Font = Enum.Font.Code, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
    LayoutOrder = 8, ZIndex = 3 }, content)
round(spawnLabel, 6); stroke(spawnLabel, C.border, 1); pad(spawnLabel, 6)

button(content, "📍 Запомнить спавн", C.accent2, function()
    if rememberSpawn() then
        local p = S.SpawnPos
        spawnLabel.Text = ("Спавн: %.0f, %.0f, %.0f"):format(p.X, p.Y, p.Z)
        spawnLabel.TextColor3 = C.green
        log("Спавн запомнен")
        notify("Спавн запомнен", C.green)
    else
        notify("Нет персонажа", C.red)
    end
end, 9)

button(content, "↩ Вернуться на спавн", C.cyan, function()
    if not S.SpawnPos then notify("Сначала запомни спавн", C.gold); return end
    returnToSpawnInstant()
    notify("На спавне (instant)", C.cyan)
end, 10)

toggle(content, "Возврат на спавн между яйцами", false, function(on) S.SpawnReturnEach = on end, 11)
toggle(content, "Возврат на спавн в конце пачки", true, function(on) S.SpawnReturnEnd = on end, 12)
toggle(content, "Авто-повтор (пересканировать после пачки)", false, function(on) S.AutoRepeat = on end, 13)

slider(content, "Пауза после возврата (с)", 0, 10, 1.0, function(v) S.PostReturnDelay = v end, 14, 1)
slider(content, "Пауза между яйцами (с)", 0, 3, 0.15, function(v) S.BetweenEggsDelay = v end, 15, 2)

section("Режим TP (для подхода к яйцу)", "🚀", 16)
local tpmodeStatus = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = C.card2,
    BorderSizePixel = 0, Text = "Режим: MoveTo", TextColor3 = C.green,
    Font = Enum.Font.GothamSemibold, TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 17, ZIndex = 3 }, content)
round(tpmodeStatus, 6); stroke(tpmodeStatus, C.border, 1); pad(tpmodeStatus, 6)

button(content, "🚶 MoveTo (безопасный)", C.green, function()
    S.TPMode = "moveto"; tpmodeStatus.Text = "Режим: MoveTo"; tpmodeStatus.TextColor3 = C.green
end, 18)
button(content, "💨 Tween (плавный)", C.cyan, function()
    S.TPMode = "tween"; tpmodeStatus.Text = "Режим: Tween"; tpmodeStatus.TextColor3 = C.cyan
end, 19)
button(content, "⚡ Instant (быстрый)", C.gold, function()
    S.TPMode = "instant"; tpmodeStatus.Text = "Режим: Instant"; tpmodeStatus.TextColor3 = C.gold
end, 20)

slider(content, "WalkSpeed boost (MoveTo)", 100, 3000, 500, function(v) S.WalkBoost = v end, 21)
slider(content, "Tween speed", 100, 3000, 500, function(v) S.TweenSpeed = v end, 22)

section("Сканер (только egg1, egg2, egg3 ...)", "🔍", 23)
scanLabel = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = C.card2,
    BorderSizePixel = 0, Text = "Яиц: 0", TextColor3 = C.dim,
    Font = Enum.Font.Code, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
    LayoutOrder = 24, ZIndex = 3 }, content)
round(scanLabel, 6); stroke(scanLabel, C.border, 1); pad(scanLabel, 6)

locLabel = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = C.card2,
    BorderSizePixel = 0, Text = "Локация: —", TextColor3 = C.dim,
    Font = Enum.Font.Code, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
    LayoutOrder = 25, ZIndex = 3 }, content)
round(locLabel, 6); stroke(locLabel, C.border, 1); pad(locLabel, 6)

toggle(content, "Только текущая локация", true, function(on) S.LocationOnly = on end, 26)
slider(content, "Радиус скана (м)", 100, 5000, 2000, function(v) S.ScanRange = v end, 27)
slider(content, "Таймаут подтверждения (с)", 1, 8, 3, function(v) S.GrabTimeout = v end, 28)

local function renderEggs()
    for _, c in ipairs(eggListScroll:GetChildren()) do
        if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end
    end
    EggRows = {}
    for i, e in ipairs(S.Eggs) do
        if i > 50 then break end
        local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.card2,
            BorderSizePixel = 0, ZIndex = 4 }, eggListScroll)
        round(row, 4); stroke(row, C.border, 1)
        mk("TextLabel", { Size = UDim2.new(0, 24, 1, 0), Position = UDim2.new(0, 4, 0, 0),
            BackgroundTransparency = 1, Text = tostring(i), TextColor3 = C.dim,
            Font = Enum.Font.Code, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 5 }, row)
        mk("TextLabel", { Size = UDim2.new(0.55, 0, 1, 0), Position = UDim2.new(0, 30, 0, 0),
            BackgroundTransparency = 1, Text = e.name, TextColor3 = C.text,
            Font = Enum.Font.GothamSemibold, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 5 }, row)
        mk("TextLabel", { Size = UDim2.new(0, 60, 1, 0), Position = UDim2.new(1, -120, 0, 0),
            BackgroundTransparency = 1, Text = ("%.0fm"):format(e.dist),
            TextColor3 = e.dist < 100 and C.green or C.gold,
            Font = Enum.Font.Code, TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5 }, row)
        local goBtn = mk("TextButton", { Size = UDim2.new(0, 54, 0, 20), Position = UDim2.new(1, -56, 0.5, -10),
            BackgroundColor3 = C.accent, BorderSizePixel = 0, Text = "Взять",
            TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 9,
            AutoButtonColor = false, Active = true, ZIndex = 5 }, row)
        round(goBtn, 4)
        goBtn.MouseButton1Click:Connect(function()
            if not e.obj or not e.obj.Parent then notify("Уже собрано", C.gold); return end
            task.spawn(function() stealOne(e) end)
        end)
    end
end

button(content, "🔍 Сканировать (egg<N>)", C.accent, function()
    scanAll()
    scanLabel.Text = ("Яиц в пачке: %d"):format(#S.Eggs)
    scanLabel.TextColor3 = #S.Eggs > 0 and C.green or C.gold
    locLabel.Text = ("Локация: %s (%d яиц)"):format(S.CurrentLocation or "—",
        S.CurrentLocation and #S.Locations[S.CurrentLocation].eggs or 0)
    locLabel.TextColor3 = S.CurrentLocation and C.text or C.dim
    renderEggs()
    notify(("Найдено: %d @ %s"):format(#S.Eggs, S.CurrentLocation or "?"), C.green)
end, 29)

eggListScroll = mk("ScrollingFrame", { Size = UDim2.new(1, 0, 0, 180),
    BackgroundColor3 = C.card, BorderSizePixel = 0,
    CanvasSize = UDim2.new(0,0,0,0), ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.accent, LayoutOrder = 30, ZIndex = 3 }, content)
round(eggListScroll, 6); stroke(eggListScroll, C.border, 1); pad(eggListScroll, 4)
pcall(function() eggListScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, eggListScroll)

section("Украсть", "🥚", 31)

button(content, "🥚 СОБРАТЬ ПАЧКУ В ЛОКАЦИИ", C.green, function()
    if S.AutoThread then notify("Уже идёт", C.gold); return end
    if not S.SpawnPos then notify("Спавн не запомнен", C.gold); return end
    if #S.Eggs == 0 then
        scanAll()
        renderEggs()
        scanLabel.Text = ("Яиц в пачке: %d"):format(#S.Eggs)
        locLabel.Text = ("Локация: %s"):format(S.CurrentLocation or "—")
        if #S.Eggs == 0 then notify("Нет яиц. Сканируй", C.gold); return end
    end
    notify(("Собираю %d @ %s"):format(#S.Eggs, S.CurrentLocation or "?"), C.green)
    stealAll()
end, 32, 50)

button(content, "⏹ СТОП", C.red, function()
    S.Auto = false
    if S.AutoThread then pcall(task.cancel, S.AutoThread); S.AutoThread = nil end
    setHeaderSub("остановлено")
    notify("Стоп", C.red)
end, 33)

section("Лог", "📜", 34)
logLbl = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 180), BackgroundColor3 = C.card2,
    BorderSizePixel = 0, Text = "Жду действий...", TextColor3 = C.text,
    Font = Enum.Font.Code, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true,
    LayoutOrder = 35, ZIndex = 3 }, content)
round(logLbl, 6); stroke(logLbl, C.border, 1); pad(logLbl, 6)

notify("Kaisar v9 загружен", C.accent)
task.delay(0.5, function() notify("Скан ловит только egg1, egg2, egg3 ...", C.cyan) end)

end)

if ok then
    print("[Kaisar Lite v9] ✓ OK")
else
    warn("[Kaisar Lite v9] FATAL: "..tostring(err))
    if debug and debug.traceback then warn(debug.traceback()) end
end
