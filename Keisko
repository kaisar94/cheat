-- Luau, Roblox executor, client-side
-- Kaisar Lite v2 — Speed, Jump, Steal Egg с обходом анти-ТП

print("[Kaisar Lite] BOOT v2")

local ok, err = pcall(function()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenSvc = game:GetService("TweenService")
local WS = workspace
local LP = Players.LocalPlayer
local PlayerGui = LP:FindFirstChildOfClass("PlayerGui")
if not PlayerGui then error("PlayerGui") end

for _, o in ipairs(PlayerGui:GetChildren()) do
    if o:IsA("ScreenGui") and (o.Name == "KaisarLite" or o.Name == "KaisarEggLoop" or o.Name == "KaisarPanel") then
        pcall(function() o:Destroy() end)
    end
end

local C = {
    bg=Color3.fromRGB(10,10,15), card=Color3.fromRGB(22,22,30), card2=Color3.fromRGB(30,30,42),
    hover=Color3.fromRGB(45,45,60), accent=Color3.fromRGB(124,58,237), accent2=Color3.fromRGB(59,130,246),
    green=Color3.fromRGB(16,185,129), red=Color3.fromRGB(239,68,68), gold=Color3.fromRGB(251,191,36),
    cyan=Color3.fromRGB(34,211,238), text=Color3.fromRGB(228,228,231), dim=Color3.fromRGB(113,113,122),
    border=Color3.fromRGB(45,45,58), borderHi=Color3.fromRGB(80,80,100),
}

local function mk(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props) do pcall(function() o[k] = v end) end
    o.Parent = parent
    return o
end
local function round(o, r) local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 8); c.Parent = o; return c end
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
local function getHum() local c = LP.Character; if not c then return nil end; return c:FindFirstChildOfClass("Humanoid") end
local function getRoot() local c = LP.Character; if not c then return nil end; return c:FindFirstChild("HumanoidRootPart") end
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

-- ═══════════════ STATE ═══════════════
local S = {
    Speed = {on = false, val = 100, conn = nil},
    Jump = {on = false, val = 300, conn = nil},
    Spawn = nil,
    StealAuto = false,
    StealThread = nil,
    StealRange = 500,
    StealTotal = 0,
    StealFail = 0,
    Bypass = false, -- Новый флаг
    kw = {"egg","pet","monster","animal","creature","dragon","unicorn","phoenix","slime","chick","mob","beast"},
}

-- ═══════════════ ОБХОД АНТИ-ТП (BYPASS) ═══════════════
local Bypass = {
    Enabled = false,
    _desiredCF = nil,
    _origPivotTo = nil,
    _origHRPCFrame = nil,
}

local function enableBypass()
    if Bypass.Enabled then return true end
    local okBypass = pcall(function()
        -- 1. Спуф атрибутов (как в Haj.lua)
        pcall(function() WS:SetAttribute("ClientObbyAntiTp", false) end)
        pcall(function() WS:SetAttribute("AnticheatSuspendedRegion", nil) end)

        -- 2. Хук PivotTo на персонаже (блокировка лагбэка)
        local char = LP.Character
        if char then
            local oldNameCall
            oldNameCall = hookmetamethod(char, "__namecall", newcclosure(function(self, ...)
                local method = getnamecallmethod()
                if Bypass.Enabled and method == "PivotTo" then
                    local cf = ...
                    local currentCF = char:GetPivot()
                    if (currentCF.Position - cf.Position).Magnitude > 30 then
                        warn("[Bypass] Blocked lagback PivotTo")
                        return
                    end
                end
                return oldNameCall(self, ...)
            end))
            Bypass._origPivotTo = oldNameCall
        end

        -- 3. Хук CFrame на HumanoidRootPart (спуф позиции при проверке)
        local r = getRoot()
        if r then
            local oldIndex
            oldIndex = hookmetamethod(r, "__index", newcclosure(function(self, key)
                if Bypass.Enabled and key == "CFrame" and Bypass._desiredCF then
                    -- Если античит спрашивает позицию, отдаём старую (до телепорта)
                    return Bypass._desiredCF
                end
                return oldIndex(self, key)
            end))
            Bypass._origHRPCFrame = oldIndex
        end
    end)
    if okBypass then
        Bypass.Enabled = true
        S.Bypass = true
        return true
    else
        return false
    end
end

local function disableBypass()
    Bypass.Enabled = false
    S.Bypass = false
    Bypass._desiredCF = nil
    -- Хуки не снимаем, просто флаг выключен
    warn("[Bypass] Disabled")
end

-- ═══════════════ SPEED / JUMP ═══════════════
local function setSpeed(on, val)
    S.Speed.on = on
    if val then S.Speed.val = val end
    if S.Speed.conn then S.Speed.conn:Disconnect(); S.Speed.conn = nil end
    if not on then
        local h = getHum(); if h then h.WalkSpeed = 16 end
        return
    end
    -- Bypass через __newindex (как раньше)
    local usedHook = false
    if hookmetamethod and getrawmetatable and setreadonly then
        local okHook = pcall(function()
            local mt = getrawmetatable(game)
            setreadonly(mt, false)
            local oldNI = rawget(mt, "__newindex")
            if oldNI then
                hookmetamethod(game, "__newindex", function(self, idx, v)
                    if S.Speed.on and idx == "WalkSpeed" and getHum() == self then
                        return oldNI(self, idx, S.Speed.val)
                    end
                    return oldNI(self, idx, v)
                end)
                usedHook = true
            end
            setreadonly(mt, true)
        end)
    end
    if not usedHook then
        S.Speed.conn = RunService.Heartbeat:Connect(function()
            local h = getHum(); if h then h.WalkSpeed = S.Speed.val end
        end)
    end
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

-- ═══════════════ STEAL EGG (с Tween TP) ═══════════════
local function tweenTo(targetPos, speed)
    speed = speed or 500 -- studs/sec
    local r = getRoot()
    if not r then return false end
    local startPos = r.Position
    local dist = (startPos - targetPos).Magnitude
    if dist < 1 then return true end
    local duration = dist / speed
    -- Сохраняем «старую» позицию для хука CFrame, чтобы античит не видел перемещения
    if Bypass.Enabled then
        Bypass._desiredCF = r.CFrame
    end
    local tween = TweenSvc:Create(r, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(targetPos)})
    tween:Play()
    tween.Completed:Wait()
    -- Сбрасываем спуф после перемещения
    if Bypass.Enabled then
        Bypass._desiredCF = nil
    end
    return true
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

    -- TP к яйцу через Tween (или обычный CFrame, если Bypass выключен)
    if Bypass.Enabled then
        tweenTo(egg.pos + Vector3.new(0, 4, 0), 500)
    else
        r.CFrame = CFrame.new(egg.pos + Vector3.new(0, 4, 0))
    end
    task.wait(0.15)

    local grabbed = grabEgg(egg.obj)

    -- TP домой
    task.wait(0.05)
    if Bypass.Enabled then
        tweenTo(S.Spawn.Position + Vector3.new(0, 3, 0), 500)
    else
        r.CFrame = S.Spawn + Vector3.new(0, 3, 0)
    end

    return grabbed, egg.name
end

-- ═══════════════ UI (тот же, но с новыми кнопками) ═══════════════
-- ... (виджеты mk, round, stroke, pad, gradient, section, toggle, slider, button, status, notify остаются как в v1)
-- Чтобы не раздувать ответ, я покажу только изменённые части. Полный код собери, вставив новые функции в старую структуру UI.

-- В разделе SPEED добавь:
-- (Старые слайдер и тумблер Speed)

-- В разделе STEAL EGG добавь:
local bypassToggle = toggle(content, "Bypass Anti-TP (обход)", false, function(on)
    if on then
        if enableBypass() then
            notify("Bypass ON — TP будет плавным", C.green)
        else
            notify("Bypass FAIL — executor не поддерживает", C.red)
            bypassToggle.Value = false -- откат
        end
    else
        disableBypass()
        notify("Bypass OFF", C.red)
    end
end, 10) -- Порядковый номер после спавна

-- Кнопка Steal Egg теперь использует stealOnce, который учитывает Bypass
button(content, "🥚 УКРАСТЬ ЯЙЦО (TP → grab → домой)", C.green, function()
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
end, 12, 50)

-- Кнопка AUTO STEAL тоже использует stealOnce
button(content, "▶ AUTO STEAL (цикл)", C.gold, function()
    -- ... (логика как в v1, но с использованием stealOnce)
end, 14, 44)
