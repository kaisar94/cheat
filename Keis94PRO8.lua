-- Luau, Roblox executor, client-side
-- Kaisar Farm Pro Patch — исправляет авто-фарм и добавляет фичи
-- Требует: v14 запущен (или работает автономно с мини-панелью)

print("[Kaisar FarmPro] BOOT")

local ok, err = pcall(function()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenSvc = game:GetService("TweenService")
local WS = workspace
local LP = Players.LocalPlayer
local PlayerGui = LP:FindFirstChildOfClass("PlayerGui")
if not PlayerGui then error("PlayerGui") end

-- Удаляем только предыдущий FarmPro
for _, o in ipairs(PlayerGui:GetChildren()) do
    if o:IsA("ScreenGui") and o.Name == "KaisarFarmPro" then pcall(function() o:Destroy() end) end
end

local C = {
    bg=Color3.fromRGB(10,10,15), card=Color3.fromRGB(22,22,30), card2=Color3.fromRGB(30,30,42),
    hover=Color3.fromRGB(40,40,56), accent=Color3.fromRGB(124,58,237), accent2=Color3.fromRGB(59,130,246),
    green=Color3.fromRGB(16,185,129), red=Color3.fromRGB(239,68,68), gold=Color3.fromRGB(251,191,36),
    cyan=Color3.fromRGB(34,211,238), orange=Color3.fromRGB(249,115,22),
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
local function getRoot() local c = LP.Character; if not c then return nil end; return c:FindFirstChild("HumanoidRootPart") end
local function getBP() return LP:FindFirstChildOfClass("Backpack") end

-- AntiBan hook (если v14 запущен — использует его Stealth)
local function abWait()
    local env = getfenv and getfenv()
    if env and env.AntiBan and env.AntiBan.wait then return env.AntiBan.wait() end
    return task.wait(0.03)
end

-- ═══════════════════════════════════════════════════════════
-- IMPROVED RIPENESS DETECTION
-- ═══════════════════════════════════════════════════════════
local Ripe = {
    -- Приоритет 1: ProximityPrompt.Enabled — самый надёжный
    -- Приоритет 2: атрибуты
    -- Приоритет 3: дочерние ValueBase
    -- Приоритет 4: Billboard текст
    -- Приоритет 5: имя
    ripeAttrNames = {"Ripe","IsRipe","Ready","Grown","Mature","Harvestable","CanHarvest",
        "Full","Complete","GrownUp","Finished","ReadyToHarvest","HarvestReady"},
    unripeAttrNames = {"Seed","IsSeed","Sprout","IsSprout","Growing","IsGrowing","Wet","Young","Baby"},
    ripeValueNames = {"Ripe","Ready","Grown","Mature","Stage","Growth","GrowthStage","GrowthLevel"},
    promptReadyText = {"harvest","collect","pick","gather","take","reap","pluck","ripe","ready"},
    promptNotReadyText = {"plant","water","grow","seed","sprout","need","unripe","wait"},
    unripeNameKw = {"unripe","seed","sprout","tiny","young","baby","growing","wet","planted",
        "_0","_1","level0","level1","stage0","stage1","empty"},
    ripeNameKw = {"ripe","ready","mature","grown","harvest","full","_5","_6","level5","level6","stage5","stage6"},
}

-- Возвращает: ripe (bool), reason (string)
local function deepCheckRipe(o)
    -- === 1. ProximityPrompt.Enabled (САМЫЙ НАДЁЖНЫЙ) ===
    local hasPrompt = false
    local anyPromptEnabled = false
    local promptText = ""
    for _, d in ipairs(o:GetDescendants()) do
        if d:IsA("ProximityPrompt") then
            hasPrompt = true
            if d.Enabled then anyPromptEnabled = true end
            promptText = (d.ActionText or ""):lower()
        end
    end
    if hasPrompt then
        -- если prompt отключён — 99% незрелое
        if not anyPromptEnabled then return false, "prompt_disabled" end
        -- проверяем текст action
        for _, t in ipairs(Ripe.promptNotReadyText) do
            if string.find(promptText, t, 1, true) then return false, "prompt_notready_text" end
        end
        for _, t in ipairs(Ripe.promptReadyText) do
            if string.find(promptText, t, 1, true) then return true, "prompt_ready_text" end
        end
        -- если prompt есть и enabled, но текст нейтральный — считаем зрелым
        return true, "prompt_enabled"
    end

    -- === 2. Атрибуты негативные ===
    for _, a in ipairs(Ripe.unripeAttrNames) do
        local ok2, v = pcall(function() return o:GetAttribute(a) end)
        if ok2 and v ~= nil then
            if v == true or v == 1 or (type(v)=="string" and (v:lower()=="true" or v=="1")) then
                return false, "attr_unripe_"..a
            end
        end
    end

    -- === 3. Атрибуты позитивные ===
    for _, a in ipairs(Ripe.ripeAttrNames) do
        local ok2, v = pcall(function() return o:GetAttribute(a) end)
        if ok2 and v ~= nil then
            if type(v) == "boolean" then return v, "attr_"..a end
            if type(v) == "number" then return v >= 1, "attr_num_"..a end
            if type(v) == "string" then
                local vl = string.lower(v)
                return vl == "true" or vl == "ripe" or vl == "ready" or vl == "yes" or vl == "1", "attr_str_"..a
            end
        end
    end

    -- === 4. Дочерние ValueBase ===
    for _, d in ipairs(o:GetDescendants()) do
        local dn = d.Name
        local dnl = string.lower(dn)
        -- BoolValue ripe/ready
        if d:IsA("BoolValue") then
            for _, n in ipairs(Ripe.ripeValueNames) do
                if string.find(dnl, string.lower(n), 1, true) then return d.Value, "bool_"..dn end
            end
        end
        -- NumberValue growth/stage
        if d:IsA("NumberValue") or d:IsA("IntValue") then
            if dnl:find("growth",1,true) or dnl:find("stage",1,true) or dnl:find("level",1,true) then
                -- порог: обычно >= 5 или >= 100 для зрелости; берём простую эвристику
                if d.Value >= 5 or (d.Name:lower():find("percent") and d.Value >= 100) then
                    return true, "num_ripe_"..dn
                elseif d.Value <= 1 then
                    return false, "num_unripe_"..dn
                end
            end
        end
        -- StringValue "stage"
        if d:IsA("StringValue") then
            if dnl:find("stage",1,true) or dnl:find("state",1,true) then
                local vl = string.lower(d.Value)
                if vl == "ripe" or vl == "ready" or vl == "mature" or vl == "grown" then return true, "str_stage_ripe" end
                if vl == "seed" or vl == "sprout" or vl == "growing" or vl == "planted" then return false, "str_stage_unripe" end
            end
        end
    end

    -- === 5. BillboardGui текст ===
    for _, d in ipairs(o:GetDescendants()) do
        if d:IsA("BillboardGui") then
            for _, t in ipairs(d:GetDescendants()) do
                if t:IsA("TextLabel") or t:IsA("TextButton") then
                    local tl = string.lower(t.Text or "")
                    if tl:find("ripe") or tl:find("ready") or tl:find("collect") or tl:find("harvest") then
                        return true, "billboard_ready"
                    end
                    if tl:find("seed") or tl:find("sprout") or tl:find("growing") or tl:find("wait") then
                        return false, "billboard_unripe"
                    end
                end
            end
        end
    end

    -- === 6. Имя ===
    local ln = string.lower(o.Name)
    for _, k in ipairs(Ripe.unripeNameKw) do
        if string.find(ln, k, 1, true) then return false, "name_unripe_"..k end
    end
    for _, k in ipairs(Ripe.ripeNameKw) do
        if string.find(ln, k, 1, true) then return true, "name_ripe_"..k end
    end

    -- === 7. Fallback ===
    return nil, "unknown"
end

-- ═══════════════════════════════════════════════════════════
-- BACKPACK MONITOR
-- ═══════════════════════════════════════════════════════════
local BackpackMonitor = {
    enabled = true,
    maxTools = 50,
    checkConn = nil,
    onFull = nil,
}
local function countBackpackTools()
    local bp = getBP()
    if not bp then return 0 end
    local n = 0
    for _, c in ipairs(bp:GetChildren()) do
        if c:IsA("Tool") then n += 1 end
    end
    return n
end
local function isBackpackFull()
    if not BackpackMonitor.enabled then return false end
    local count = countBackpackTools()
    -- Проверяем attribute capacity если есть
    local bp = getBP()
    if bp then
        local cap = bp:GetAttribute("Capacity") or bp:GetAttribute("MaxSlots") or bp:GetAttribute("MaxCapacity")
        if type(cap) == "number" and cap > 0 then return count >= cap end
    end
    return count >= BackpackMonitor.maxTools
end

-- ═══════════════════════════════════════════════════════════
-- FARM STATE
-- ═══════════════════════════════════════════════════════════
local Farm = {
    Found = {},
    Auto = false,
    Thread = nil,
    Range = 200,
    MyOnly = true,
    RipeOnly = true,
    UsePrompt = true,
    UseClick = true,
    UseTouch = true,
    Delay = 0.05,
    FastMode = false,
    BurstSize = 5,
    StopWhenFull = true,
    StopAfterEmptyCycles = 5,
    -- итоги
    TotalCollected = 0,
    EmptyCycles = 0,
    kw = {"apple","orange","banana","carrot","tomato","corn","pumpkin","strawberry","blueberry",
        "watermelon","pineapple","grape","cherry","peach","pear","lemon","lime","mango","coconut",
        "pepper","onion","potato","cabbage","broccoli","wheat","rice","bean","melon","kiwi",
        "cucumber","raspberry","cranberry","fruit","berry","crop","harvest","cane","mushroom",
        "sunflower","tulip","rose","flower","plant"},
}

local function isFruitObj(o)
    local ln = string.lower(o.Name)
    for _, k in ipairs(Farm.kw) do
        if string.find(ln, k, 1, true) then return true end
    end
    -- проверяем ProximityPrompt action на harvest
    for _, d in ipairs(o:GetDescendants()) do
        if d:IsA("ProximityPrompt") then
            local at = string.lower(d.ActionText or "")
            for _, h in ipairs({"harvest","collect","pick","gather","reap"}) do
                if string.find(at, h, 1, true) then return true end
            end
        end
    end
    return false
end

local function getObjPos(o)
    if o:IsA("BasePart") then return o.Position end
    local p = o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart")
    return p and p.Position
end

local function isMyGarden(o, myPos)
    local anc = o
    while anc and anc ~= WS do
        local al = string.lower(anc.Name)
        if string.find(al, string.lower(LP.Name), 1, true)
           or string.find(al, string.lower(LP.DisplayName), 1, true) then return true end
        if al:find("plot",1,true) or al:find("garden",1,true) or al:find("base",1,true) or al:find("farm",1,true) then
            local op = getObjPos(o)
            if op and myPos and (op - myPos).Magnitude <= Farm.Range then return true end
        end
        anc = anc.Parent
    end
    local op = getObjPos(o)
    return op and myPos and (op - myPos).Magnitude <= Farm.Range
end

local function scanFarm()
    Farm.Found = {}
    local r = getRoot()
    if not r then return Farm.Found end
    local myPos = r.Position
    local seen = {}

    for _, o in ipairs(WS:GetDescendants()) do
        if (not LP.Character or not o:IsDescendantOf(LP.Character))
           and (o:IsA("Model") or o:IsA("BasePart") or o:IsA("Tool"))
           and not seen[o] then
            if isFruitObj(o) then
                local pos = getObjPos(o)
                if pos then
                    local dist = (pos - myPos).Magnitude
                    if dist <= Farm.Range then
                        if not Farm.MyOnly or isMyGarden(o, myPos) then
                            local ripe, reason = deepCheckRipe(o)
                            -- Если RipeOnly = false — собираем всё
                            -- Если RipeOnly = true — только явно зрелые (ripe==true)
                            -- Если ripe==nil (unknown) — считаем зрелым только если RipeOnly=false
                            local shouldCollect
                            if Farm.RipeOnly then
                                shouldCollect = (ripe == true)
                            else
                                shouldCollect = true
                            end
                            if shouldCollect then
                                seen[o] = true
                                table.insert(Farm.Found, {
                                    obj = o, pos = pos, dist = dist,
                                    name = o.Name, ripe = ripe, reason = reason or "?",
                                })
                            end
                        end
                    end
                end
            end
        end
    end
    table.sort(Farm.Found, function(a,b) return a.dist < b.dist end)
    return Farm.Found
end

-- ═══════════════════════════════════════════════════════════
-- COLLECT (fast / normal)
-- ═══════════════════════════════════════════════════════════
local function firePrompt(o)
    local ok2 = false
    for _, d in ipairs(o:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Enabled then
            pcall(function()
                if d.HoldDuration > 0 then
                    d:InputHoldBegin()
                    task.wait(d.HoldDuration)
                    d:InputHoldEnd()
                else
                    d:InputHoldBegin()
                    task.wait(0.02)
                    d:InputHoldEnd()
                end
            end)
            ok2 = true
        end
    end
    return ok2
end

local function fireClick(o)
    local ok2 = false
    for _, d in ipairs(o:GetDescendants()) do
        if d:IsA("ClickDetector") and d.Enabled then
            pcall(function() fireclickdetector(d) end)
            ok2 = true
        end
    end
    return ok2
end

local function fireTouch(o)
    local r = getRoot()
    if not r then return false end
    local part = o:IsA("BasePart") and o or (o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart"))
    if not part then return false end
    pcall(function()
        firetouchinterest(r, part, 0)
        task.wait(0.02)
        firetouchinterest(r, part, 1)
    end)
    return true
end

-- Собрать один объект (без TP, если близко)
local function collectNear(o)
    local ok2 = false
    if Farm.UsePrompt then ok2 = firePrompt(o) or ok2 end
    if Farm.UseClick then ok2 = fireClick(o) or ok2 end
    if Farm.UseTouch then ok2 = fireTouch(o) or ok2 end
    return ok2
end

-- TP + сбор
local function tpAndCollect(e)
    if not e or not e.obj or not e.obj.Parent then return false end
    local r = getRoot()
    if not r then return false end
    local pos = getObjPos(e.obj)
    if not pos then return false end
    r.CFrame = CFrame.new(pos + Vector3.new(0, 4, 0))
    task.wait(Farm.FastMode and 0.02 or 0.08)
    return collectNear(e.obj)
end

-- ═══════════════════════════════════════════════════════════
-- AUTO FARM LOOP
-- ═══════════════════════════════════════════════════════════
local function stopAuto(reason)
    Farm.Auto = false
    if Farm.Thread then pcall(task.cancel, Farm.Thread); Farm.Thread = nil end
    pcall(function()
        if FP_Status then
            FP_Status.Text = "Auto OFF: "..(reason or "manual")
            FP_Status.TextColor3 = C.red
        end
    end)
    pcall(function() notify or print("[FarmPro] Auto OFF: "..tostring(reason)) end)
end

local function startAuto()
    if Farm.Thread then return end
    Farm.Auto = true
    Farm.TotalCollected = 0
    Farm.EmptyCycles = 0

    Farm.Thread = task.spawn(function()
        while Farm.Auto do
            -- 1. Проверка рюкзака
            if Farm.StopWhenFull and isBackpackFull() then
                stopAuto(("Backpack FULL (%d tools)"):format(countBackpackTools()))
                break
            end

            -- 2. Скан
            local found = scanFarm()

            if #found == 0 then
                Farm.EmptyCycles += 1
                pcall(function()
                    if FP_Status then
                        FP_Status.Text = ("Пусто %d/%d"):format(Farm.EmptyCycles, Farm.StopAfterEmptyCycles)
                        FP_Status.TextColor3 = C.gold
                    end
                end)
                if Farm.EmptyCycles >= Farm.StopAfterEmptyCycles then
                    stopAuto("Нет фруктов "..Farm.StopAfterEmptyCycles.." циклов")
                    break
                end
                task.wait(1)
            else
                Farm.EmptyCycles = 0
                local collected = 0

                if Farm.FastMode and Farm.BurstSize > 1 then
                    -- BURST: собираем BurstSize штук параллельно
                    for i = 1, #found, Farm.BurstSize do
                        if not Farm.Auto then break end
                        if Farm.StopWhenFull and isBackpackFull() then
                            stopAuto("Backpack FULL")
                            break
                        end

                        local batch = {}
                        for j = i, math.min(i + Farm.BurstSize - 1, #found) do
                            table.insert(batch, found[j])
                        end

                        -- TP к первому, потом собираем всех в радиусе
                        if batch[1] then
                            local r = getRoot()
                            if r and batch[1].pos then
                                r.CFrame = CFrame.new(batch[1].pos + Vector3.new(0, 4, 0))
                                task.wait(0.05)
                            end
                        end

                        -- Параллельный сбор
                        for _, e in ipairs(batch) do
                            if e.obj and e.obj.Parent then
                                collectNear(e.obj)
                                collected += 1
                            end
                        end

                        Farm.TotalCollected += #batch
                        pcall(function()
                            if FP_Status then
                                FP_Status.Text = ("Собрано %d / рюкзак %d"):format(Farm.TotalCollected, countBackpackTools())
                                FP_Status.TextColor3 = C.green
                            end
                        end)
                        task.wait(Farm.Delay)
                    end
                else
                    -- Обычный режим (по одному)
                    for _, e in ipairs(found) do
                        if not Farm.Auto then break end
                        if Farm.StopWhenFull and isBackpackFull() then
                            stopAuto("Backpack FULL")
                            break
                        end
                        if e.obj and e.obj.Parent then
                            abWait()
                            if e.dist <= 15 then
                                -- близко — собираем без TP
                                if collectNear(e.obj) then collected += 1 end
                            else
                                if tpAndCollect(e) then collected += 1 end
                            end
                            Farm.TotalCollected += 1
                            task.wait(Farm.Delay)
                        end
                    end
                end

                pcall(function()
                    if FP_Status then
                        FP_Status.Text = ("Собрано %d / рюкзак %d"):format(Farm.TotalCollected, countBackpackTools())
                        FP_Status.TextColor3 = C.green
                    end
                end)
                task.wait(0.3)
            end
        end
    end)
end

-- ═══════════════════════════════════════════════════════════
-- UI (мини-панель, если v14 не запущен)
-- ═══════════════════════════════════════════════════════════
local gui = Instance.new("ScreenGui")
gui.Name = "KaisarFarmPro"
gui.ResetOnSpawn = false
gui.DisplayOrder = 102
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
gui.Parent = PlayerGui

local win = mk("Frame", {
    Size = UDim2.new(0, 360, 0, 600),
    Position = UDim2.new(0, 20, 0.5, -300),
    BackgroundColor3 = C.bg, BorderSizePixel = 0,
    Active = true, ClipsDescendants = true, ZIndex = 1,
}, gui)
round(win, 12); stroke(win, C.green, 1)

local header = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = C.card, BorderSizePixel = 0, ZIndex = 2,
}, win)
round(header, 12)
mk("TextLabel", {
    Size = UDim2.new(0, 260, 1, 0), Position = UDim2.new(0, 12, 0, 0),
    BackgroundTransparency = 1, Text = "🌾 Farm Pro",
    TextColor3 = C.green, Font = Enum.Font.GothamBold, TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
}, header)
local closeBtn = mk("TextButton", {
    Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(1, -34, 0.5, -14),
    BackgroundColor3 = C.red, BorderSizePixel = 0, Text = "X",
    TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 14,
    AutoButtonColor = false, Active = true, ZIndex = 3,
}, header)
round(closeBtn, 6)
closeBtn.MouseButton1Click:Connect(function() stopAuto("gui closed"); gui:Destroy() end)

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
    Size = UDim2.new(1, -12, 1, -50), Position = UDim2.new(0, 6, 0, 46),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0), ScrollBarThickness = 4,
    ScrollBarImageColor3 = C.green, ZIndex = 2,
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
    b.MouseEnter:Connect(function() TweenSvc:Create(b, TweenInfo.new(0.15), {BackgroundColor3 = C.hover}):Play() end)
    b.MouseLeave:Connect(function() TweenSvc:Create(b, TweenInfo.new(0.15), {BackgroundColor3 = C.card2}):Play() end)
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
        fill.Size = UDim2.new(pct, 0, 1, 0); knob.Position = UDim2.new(pct, -5, 0.5, -5)
        vlbl.Text = string.format("%.0f", val)
        pcall(cb, val)
    end
    do local pct = (def - minv) / (maxv - minv); fill.Size = UDim2.new(pct, 0, 1, 0); knob.Position = UDim2.new(pct, -5, 0.5, -5) end
    local dg = false
    db.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dg = true; setX(i.Position.X) end end)
    UIS.InputChanged:Connect(function(i) if dg and i.UserInputType == Enum.UserInputType.MouseMovement then setX(i.Position.X) end end)
    UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dg = false end end)
    return st
end

-- ═══════════════════════════════════════════════════════════
-- BUILD UI
-- ═══════════════════════════════════════════════════════════
section("Зрелость / рюкзак", 1)
toggle("Только мой сад", true, function(on) Farm.MyOnly = on end, 2)
toggle("Только зрелые (строгая проверка)", true, function(on) Farm.RipeOnly = on end, 3)
toggle("Стоп при полном рюкзаке", true, function(on)
    Farm.StopWhenFull = on
    BackpackMonitor.enabled = on
end, 4)
slider("Макс. Tool в рюкзаке", 10, 200, 50, function(v) BackpackMonitor.maxTools = v end, 5)

section("Сбор — методы", 6)
toggle("ProximityPrompt", true, function(on) Farm.UsePrompt = on end, 7)
toggle("ClickDetector", true, function(on) Farm.UseClick = on end, 8)
toggle("Touch", true, function(on) Farm.UseTouch = on end, 9)

section("Скорость", 10)
toggle("⚡ FAST MODE (Burst)", false, function(on)
    Farm.FastMode = on
    Farm.Delay = on and 0.02 or 0.05
end, 11)
slider("Burst size (шт/пачка)", 1, 20, 5, function(v)
    Farm.BurstSize = math.floor(v)
end, 12)
slider("Delay x100 (сек)", 1, 30, 2, function(v) Farm.Delay = v/100 end, 13)
slider("Стоп после N пустых циклов", 1, 30, 5, function(v)
    Farm.StopAfterEmptyCycles = math.floor(v)
end, 14)
slider("Радиус (м)", 30, 500, 200, function(v) Farm.Range = v end, 15)

section("Управление", 16)
local FP_Status = mk("TextLabel", {
    Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = C.card,
    BorderSizePixel = 0, Text = "Готов", TextColor3 = C.dim,
    Font = Enum.Font.Code, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
    LayoutOrder = 17, ZIndex = 3,
}, content)
round(FP_Status, 5); stroke(FP_Status, C.border, 1); pad(FP_Status, 5)

button("🔍 Сканировать (с причинами)", C.accent, function()
    local found = scanFarm()
    local ripeCount, unripeCount = 0, 0
    for _, e in ipairs(found) do
        if e.ripe == true then ripeCount += 1
        elseif e.ripe == false then unripeCount += 1
        else unripeCount += 1 end
    end
    FP_Status.Text = ("Найдено: %d (зрелых: %d)"):format(#found, ripeCount)
    FP_Status.TextColor3 = #found > 0 and C.green or C.gold
    -- В консоль детально
    for i, e in ipairs(found) do
        if i > 20 then break end
        print(("[FarmPro] %s | ripe=%s | reason=%s | %.0fm"):format(e.name, tostring(e.ripe), e.reason, e.dist))
    end
end, 18)

button("📊 Диагностика (все объекты)", C.gold, function()
    local r = getRoot(); if not r then return end
    local count = 0
    local reasons = {}
    for _, o in ipairs(WS:GetDescendants()) do
        if (o:IsA("Model") or o:IsA("BasePart")) and isFruitObj(o) and not (LP.Character and o:IsDescendantOf(LP.Character)) then
            local pos = getObjPos(o)
            if pos and (pos - r.Position).Magnitude <= Farm.Range then
                local ripe, reason = deepCheckRipe(o)
                count += 1
                reasons[reason] = (reasons[reason] or 0) + 1
                if count <= 30 then
                    print(("[Diag] %s | ripe=%s | %s | %.1fm"):format(o.Name, tostring(ripe), reason, (pos-r.Position).Magnitude))
                end
            end
        end
    end
    local lines = {"Всего: "..count}
    for reason, n in pairs(reasons) do table.insert(lines, reason..": "..n) end
    FP_Status.Text = table.concat(lines, " | ")
    print(table.concat(lines, "\n"))
end, 19)

button("🌾 Собрать сейчас (один прогон)", C.green, function()
    local found = scanFarm()
    if #found == 0 then
        FP_Status.Text = "Пусто"
        FP_Status.TextColor3 = C.gold
        return
    end
    FP_Status.Text = ("Старт: %d"):format(#found)
    FP_Status.TextColor3 = C.cyan
    task.spawn(function()
        local c = 0
        for _, e in ipairs(found) do
            if not e.obj or not e.obj.Parent then continue end
            if Farm.StopWhenFull and isBackpackFull() then
                FP_Status.Text = ("Стоп: рюкзак полон (%d)"):format(countBackpackTools())
                FP_Status.TextColor3 = C.red
                return
            end
            if e.dist <= 15 then
                if collectNear(e.obj) then c += 1 end
            else
                if tpAndCollect(e) then c += 1 end
            end
            task.wait(Farm.Delay)
        end
        FP_Status.Text = ("Собрано: %d"):format(c)
        FP_Status.TextColor3 = C.green
    end)
end, 20)

toggle("🔄 AUTO-COLLECT", false, function(on)
    if on then
        startAuto()
        FP_Status.Text = "AUTO ON"
        FP_Status.TextColor3 = C.green
    else
        stopAuto("manual")
    end
end, 21)

section("Live-статус", 22)
local FP_Live = mk("TextLabel", {
    Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = C.card,
    BorderSizePixel = 0, Text = "", TextColor3 = C.text,
    Font = Enum.Font.Code, TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = true, LayoutOrder = 23, ZIndex = 3,
}, content)
round(FP_Live, 5); stroke(FP_Live, C.border, 1); pad(FP_Live, 5)

task.spawn(function()
    while FP_Live and FP_Live.Parent do
        local bpCount = countBackpackTools()
        local full = isBackpackFull() and " ❌ FULL" or ""
        pcall(function()
            FP_Live.Text = ("Рюкзак: %d/%d%s\nAuto: %s\nСобрано: %d\nПусто-циклов: %d/%d"):format(
                bpCount, BackpackMonitor.maxTools, full,
                Farm.Auto and "ON" or "OFF",
                Farm.TotalCollected,
                Farm.EmptyCycles, Farm.StopAfterEmptyCycles
            )
        end)
        task.wait(1)
    end
end)

-- Backpack monitoring
BackpackMonitor.onFull = function()
    if Farm.Auto then stopAuto("Backpack full") end
end

-- Точка входа — автоскан
task.delay(0.5, function()
    pcall(function()
        local n = #scanFarm()
        FP_Status.Text = ("Автоскан: %d фруктов"):format(n)
        FP_Status.TextColor3 = n > 0 and C.green or C.dim
    end)
end)

print("[Kaisar FarmPro] BOOT OK — мини-панель слева")

end)

if ok then
    print("[Kaisar FarmPro] COMPLETE")
else
    warn("[Kaisar FarmPro] FATAL: "..tostring(err))
    if debug and debug.traceback then warn(debug.traceback()) end
end
