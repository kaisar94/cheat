-- Luau, Roblox executor, client-side
-- Kaisar FarmPro v2 + Giant Pets — fixed launch

print("[Kaisar] BOOT")

local ok, err = pcall(function()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenSvc = game:GetService("TweenService")
local WS = workspace
local LP = Players.LocalPlayer
local PlayerGui = LP:FindFirstChildOfClass("PlayerGui")
if not PlayerGui then error("PlayerGui not found") end

for _, o in ipairs(PlayerGui:GetChildren()) do
    if o:IsA("ScreenGui") and (o.Name == "KaisarFarmPro" or o.Name == "KaisarGiant") then
        pcall(function() o:Destroy() end)
    end
end

local C = {
    bg=Color3.fromRGB(10,10,15), card=Color3.fromRGB(22,22,30), card2=Color3.fromRGB(30,30,42),
    hover=Color3.fromRGB(40,40,56), accent=Color3.fromRGB(124,58,237), accent2=Color3.fromRGB(59,130,246),
    green=Color3.fromRGB(16,185,129), red=Color3.fromRGB(239,68,68), gold=Color3.fromRGB(251,191,36),
    cyan=Color3.fromRGB(34,211,238), orange=Color3.fromRGB(249,115,22), pink=Color3.fromRGB(236,72,153),
    text=Color3.fromRGB(228,228,231), dim=Color3.fromRGB(113,113,122),
    border=Color3.fromRGB(45,45,58), borderHi=Color3.fromRGB(80,80,100),
}

local function mk(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props) do pcall(function() o[k] = v end) end
    o.Parent = parent
    return o
end
local function round(o, r) local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 8); c.CornerParent = o end
-- fix typo helper
local function round2(o, r)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 8); c.Parent = o
    return c
end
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
local function trunc(s, n) s = tostring(s or ""); if #s > n then return s:sub(1, n-3).."..." end; return s end
local function getRoot() local c = LP.Character; if not c then return nil end; return c:FindFirstChild("HumanoidRootPart") end
local function getBP() return LP:FindFirstChildOfClass("Backpack") end
local function randomName(p) p = p or "P"
    local chars = "abcdefghijklmnopqrstuvwxyz0123456789"
    local r = ""
    for i = 1, math.random(4, 8) do local i2 = math.random(1, #chars); r = r..chars:sub(i2, i2) end
    return p.."_"..r
end

-- Safe AntiBan hook
local function abWait()
    local ok2, env = pcall(function() return getfenv() end)
    if ok2 and env and env.AntiBan and env.AntiBan.wait then
        return env.AntiBan.wait()
    end
    return task.wait(0.03)
end

-- ═══════════════════════════════════════════════════════════
-- RIPENESS DETECTION (upgraded)
-- ═══════════════════════════════════════════════════════════
local Ripe = {
    ripeAttrs = {"Ripe","IsRipe","Ready","Grown","Mature","Harvestable","CanHarvest","Full","Complete","GrownUp","Finished","ReadyToHarvest","HarvestReady"},
    unripeAttrs = {"Seed","IsSeed","Sprout","IsSprout","Growing","IsGrowing","Wet","Young","Baby"},
    ripeValueNames = {"ripe","ready","grown","mature","stage","growth","growthstage","growthlevel"},
    promptReady = {"harvest","collect","pick","gather","take","reap","pluck"},
    promptNotReady = {"plant","water","grow","seed","sprout","need","unripe","wait"},
    unripeNameKw = {"unripe","seed","sprout","tiny","young","baby","growing","wet","planted"},
    ripeNameKw = {"ripe","ready","mature","grown","harvest","full"},
}

local function deepCheckRipe(o)
    -- 1. ProximityPrompt (главное)
    local hasPrompt = false
    local anyEnabled = false
    local promptText = ""
    for _, d in ipairs(o:GetDescendants()) do
        if d:IsA("ProximityPrompt") then
            hasPrompt = true
            if d.Enabled then anyEnabled = true end
            promptText = (d.ActionText or ""):lower()
        end
    end
    if hasPrompt then
        if not anyEnabled then return false, "prompt_disabled" end
        for _, t in ipairs(Ripe.promptNotReady) do
            if string.find(promptText, t, 1, true) then return false, "prompt_notready" end
        end
        for _, t in ipairs(Ripe.promptReady) do
            if string.find(promptText, t, 1, true) then return true, "prompt_ready" end
        end
        return true, "prompt_enabled"
    end
    -- 2. Атрибуты негативные
    for _, a in ipairs(Ripe.unripeAttrs) do
        local ok2, v = pcall(function() return o:GetAttribute(a) end)
        if ok2 and v ~= nil then
            if v == true or v == 1 then return false, "attr_unripe_"..a end
        end
    end
    -- 3. Атрибуты позитивные
    for _, a in ipairs(Ripe.ripeAttrs) do
        local ok2, v = pcall(function() return o:GetAttribute(a) end)
        if ok2 and v ~= nil then
            if type(v) == "boolean" then return v, "attr_"..a end
            if type(v) == "number" then return v >= 1, "attr_num_"..a end
            if type(v) == "string" then
                local vl = string.lower(v)
                return (vl == "true" or vl == "ripe" or vl == "ready" or vl == "1"), "attr_str_"..a
            end
        end
    end
    -- 4. ValueBase children
    for _, d in ipairs(o:GetDescendants()) do
        local dnl = string.lower(d.Name)
        if d:IsA("BoolValue") then
            for _, n in ipairs(Ripe.ripeValueNames) do
                if string.find(dnl, n, 1, true) then return d.Value, "bool_"..d.Name end
            end
        end
        if d:IsA("NumberValue") or d:IsA("IntValue") then
            if dnl:find("growth",1,true) or dnl:find("stage",1,true) or dnl:find("level",1,true) then
                if d.Value >= 5 then return true, "num_ripe_"..d.Name end
                if d.Value <= 1 then return false, "num_unripe_"..d.Name end
            end
        end
        if d:IsA("StringValue") and (dnl:find("stage",1,true) or dnl:find("state",1,true)) then
            local vl = string.lower(d.Value)
            if vl == "ripe" or vl == "ready" or vl == "mature" then return true, "str_ripe" end
            if vl == "seed" or vl == "sprout" or vl == "growing" then return false, "str_unripe" end
        end
    end
    -- 5. Billboard
    for _, d in ipairs(o:GetDescendants()) do
        if d:IsA("BillboardGui") then
            for _, t in ipairs(d:GetDescendants()) do
                if t:IsA("TextLabel") or t:IsA("TextButton") then
                    local tl = string.lower(t.Text or "")
                    if tl:find("ripe") or tl:find("ready") or tl:find("collect") then return true, "billboard_ready" end
                    if tl:find("seed") or tl:find("sprout") or tl:find("growing") then return false, "billboard_unripe" end
                end
            end
        end
    end
    -- 6. Имя
    local ln = string.lower(o.Name)
    for _, k in ipairs(Ripe.unripeNameKw) do
        if string.find(ln, k, 1, true) then return false, "name_unripe" end
    end
    for _, k in ipairs(Ripe.ripeNameKw) do
        if string.find(ln, k, 1, true) then return true, "name_ripe" end
    end
    return nil, "unknown"
end

-- ═══════════════════════════════════════════════════════════
-- FARM STATE
-- ═══════════════════════════════════════════════════════════
local Farm = {
    Found = {}, Auto = false, Thread = nil, Range = 200,
    MyOnly = true, RipeOnly = true,
    UsePrompt = true, UseClick = true, UseTouch = true,
    Delay = 0.05, FastMode = false, BurstSize = 5,
    StopWhenFull = true, MaxTools = 50, StopAfterEmpty = 5,
    TotalCollected = 0, EmptyCycles = 0,
    kw = {"apple","orange","banana","carrot","tomato","corn","pumpkin","strawberry","blueberry",
        "watermelon","pineapple","grape","cherry","peach","pear","lemon","lime","mango","coconut",
        "pepper","onion","potato","cabbage","broccoli","wheat","rice","bean","melon","kiwi",
        "cucumber","raspberry","cranberry","fruit","berry","crop","harvest","cane","mushroom",
        "sunflower","tulip","rose","flower","plant"},
}

local function isFruit(o)
    local ln = string.lower(o.Name)
    for _, k in ipairs(Farm.kw) do
        if string.find(ln, k, 1, true) then return true end
    end
    for _, d in ipairs(o:GetDescendants()) do
        if d:IsA("ProximityPrompt") then
            local at = string.lower(d.ActionText or "")
            for _, h in ipairs({"harvest","collect","pick"}) do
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
    local r = getRoot(); if not r then return Farm.Found end
    local myPos = r.Position
    local seen = {}
    for _, o in ipairs(WS:GetDescendants()) do
        if not LP.Character or not o:IsDescendantOf(LP.Character) then
            if (o:IsA("Model") or o:IsA("BasePart") or o:IsA("Tool")) and not seen[o] then
                if isFruit(o) then
                    local pos = getObjPos(o)
                    if pos then
                        local dist = (pos - myPos).Magnitude
                        if dist <= Farm.Range then
                            if not Farm.MyOnly or isMyGarden(o, myPos) then
                                local ripe, reason = deepCheckRipe(o)
                                local should = Farm.RipeOnly and (ripe == true) or not Farm.RipeOnly
                                if should then
                                    seen[o] = true
                                    table.insert(Farm.Found, {obj=o, pos=pos, dist=dist, name=o.Name, ripe=ripe, reason=reason})
                                end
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

local function countTools()
    local bp = getBP(); if not bp then return 0 end
    local n = 0
    for _, c in ipairs(bp:GetChildren()) do if c:IsA("Tool") then n += 1 end end
    return n
end

local function isBackpackFull()
    if not Farm.StopWhenFull then return false end
    local count = countTools()
    local bp = getBP()
    if bp then
        local cap = bp:GetAttribute("Capacity") or bp:GetAttribute("MaxSlots")
        if type(cap) == "number" and cap > 0 then return count >= cap end
    end
    return count >= Farm.MaxTools
end

-- ═══════════════════════════════════════════════════════════
-- COLLECT
-- ═══════════════════════════════════════════════════════════
local function firePrompt(o)
    local ok2 = false
    for _, d in ipairs(o:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Enabled then
            pcall(function()
                d:InputHoldBegin()
                task.wait(d.HoldDuration > 0 and d.HoldDuration or 0.02)
                d:InputHoldEnd()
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
    local r = getRoot(); if not r then return false end
    local part = o:IsA("BasePart") and o or (o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart"))
    if not part then return false end
    pcall(function()
        firetouchinterest(r, part, 0)
        task.wait(0.02)
        firetouchinterest(r, part, 1)
    end)
    return true
end

local function collectNear(o)
    local ok2 = false
    if Farm.UsePrompt then ok2 = firePrompt(o) or ok2 end
    if Farm.UseClick then ok2 = fireClick(o) or ok2 end
    if Farm.UseTouch then ok2 = fireTouch(o) or ok2 end
    return ok2
end

local function tpAndCollect(e)
    if not e or not e.obj or not e.obj.Parent then return false end
    local r = getRoot(); if not r then return false end
    local pos = getObjPos(e.obj)
    if not pos then return false end
    r.CFrame = CFrame.new(pos + Vector3.new(0, 4, 0))
    task.wait(Farm.FastMode and 0.02 or 0.08)
    return collectNear(e.obj)
end

local function stopAuto(reason)
    Farm.Auto = false
    if Farm.Thread then pcall(task.cancel, Farm.Thread); Farm.Thread = nil end
    if FarmStatus then
        pcall(function()
            FarmStatus.Text = "Auto OFF: "..(reason or "manual")
            FarmStatus.TextColor3 = C.red
        end)
    end
end

local function startAuto()
    if Farm.Thread then return end
    Farm.Auto = true
    Farm.TotalCollected = 0
    Farm.EmptyCycles = 0
    Farm.Thread = task.spawn(function()
        while Farm.Auto do
            if isBackpackFull() then
                stopAuto("Backpack FULL")
                break
            end
            local found = scanFarm()
            if #found == 0 then
                Farm.EmptyCycles += 1
                if FarmStatus then
                    pcall(function()
                        FarmStatus.Text = ("Пусто %d/%d"):format(Farm.EmptyCycles, Farm.StopAfterEmpty)
                        FarmStatus.TextColor3 = C.gold
                    end)
                end
                if Farm.EmptyCycles >= Farm.StopAfterEmpty then
                    stopAuto("Нет фруктов")
                    break
                end
                task.wait(1)
            else
                Farm.EmptyCycles = 0
                if Farm.FastMode and Farm.BurstSize > 1 then
                    local i = 1
                    while i <= #found and Farm.Auto do
                        if isBackpackFull() then stopAuto("Backpack FULL"); break end
                        local batch = {}
                        for j = i, math.min(i + Farm.BurstSize - 1, #found) do
                            table.insert(batch, found[j])
                        end
                        local r = getRoot()
                        if r and batch[1] and batch[1].pos then
                            r.CFrame = CFrame.new(batch[1].pos + Vector3.new(0, 4, 0))
                            task.wait(0.05)
                        end
                        for _, e in ipairs(batch) do
                            if e.obj and e.obj.Parent then
                                collectNear(e.obj)
                                Farm.TotalCollected += 1
                            end
                        end
                        if FarmStatus then
                            pcall(function()
                                FarmStatus.Text = ("Собрано %d / bp %d"):format(Farm.TotalCollected, countTools())
                                FarmStatus.TextColor3 = C.green
                            end)
                        end
                        task.wait(Farm.Delay)
                        i = i + Farm.BurstSize
                    end
                else
                    for _, e in ipairs(found) do
                        if not Farm.Auto then break end
                        if isBackpackFull() then stopAuto("Backpack FULL"); break end
                        if e.obj and e.obj.Parent then
                            abWait()
                            local ok3
                            if e.dist <= 15 then
                                ok3 = collectNear(e.obj)
                            else
                                ok3 = tpAndCollect(e)
                            end
                            if ok3 then Farm.TotalCollected += 1 end
                            task.wait(Farm.Delay)
                        end
                    end
                end
                if FarmStatus then
                    pcall(function()
                        FarmStatus.Text = ("Цикл: %d / bp %d"):format(Farm.TotalCollected, countTools())
                        FarmStatus.TextColor3 = C.green
                    end)
                end
                task.wait(0.3)
            end
        end
    end)
end

-- ═══════════════════════════════════════════════════════════
-- GIANT PETS
-- ═══════════════════════════════════════════════════════════
local Giant = {
    Enabled = false,
    ScaleFactor = 5,
    MakeRare = true,
    RenamePrefix = "XXL",
    KnownTools = {},
    Conn = nil,
    RareAttrs = {"Rarity","Rare","IsRare","Tier","Rank","Level","Power","Damage","Multiplier"},
    RareKeywords = {"common","uncommon","rare","epic","legendary","mythic","secret","godly","divine","ultra","exclusive"},
}

-- Скалирование pet model
local function scaleModel(obj, factor)
    if not obj then return end
    -- 1. Humanoid:ScaleTo (если Model)
    if obj:IsA("Model") then
        local hum = obj:FindFirstChildOfClass("Humanoid")
        if hum and hum.ScaleTo then
            pcall(function() hum:ScaleTo(factor) end)
            return true
        end
        -- 2. Set PrimaryPart CFrame + resize all parts
        for _, part in ipairs(obj:GetDescendants()) do
            if part:IsA("BasePart") then
                local newSize = part.Size * factor
                pcall(function()
                    part.Size = newSize
                    if part:FindFirstChild("Mesh") or part:IsA("MeshPart") then
                        local mesh = part:FindFirstChild("Mesh")
                        if mesh and mesh:IsA("SpecialMesh") then
                            mesh.Scale = mesh.Scale * factor
                        end
                    end
                end)
            end
        end
        return true
    end
    -- Tool: скалируем Handle или все BasePart
    if obj:IsA("Tool") then
        for _, part in ipairs(obj:GetDescendants()) do
            if part:IsA("BasePart") then
                pcall(function() part.Size = part.Size * factor end)
            end
        end
        return true
    end
    return false
end

-- Изменение рарности
local function makeRare(obj)
    if not obj then return end
    local changed = false

    -- 1. Атрибуты
    for _, attr in ipairs(Giant.RareAttrs) do
        local ok2, v = pcall(function() return obj:GetAttribute(attr) end)
        if ok2 and v ~= nil then
            if type(v) == "number" then
                pcall(function() obj:SetAttribute(attr, 9999) end)
                changed = true
            elseif type(v) == "string" then
                pcall(function() obj:SetAttribute(attr, "LEGENDARY") end)
                changed = true
            end
        end
    end

    -- 2. ValueBase children
    for _, d in ipairs(obj:GetDescendants()) do
        if d:IsA("NumberValue") or d:IsA("IntValue") then
            local ln = string.lower(d.Name)
            if ln:find("rarity") or ln:find("tier") or ln:find("power") or ln:find("level") then
                pcall(function() d.Value = 9999 end)
                changed = true
            end
        elseif d:IsA("StringValue") then
            local ln = string.lower(d.Name)
            if ln:find("rarity") or ln:find("tier") then
                pcall(function() d.Value = "LEGENDARY" end)
                changed = true
            end
        elseif d:IsA("BoolValue") then
            local ln = string.lower(d.Name)
            if ln:find("rare") or ln:find("legend") or ln:find("mythic") or ln:find("god") then
                pcall(function() d.Value = true end)
                changed = true
            end
        end
    end

    -- 3. Ремап в имени (заменяем Common → Legendary)
    local nameLower = string.lower(obj.Name)
    for _, kw in ipairs(Giant.RareKeywords) do
        if string.find(nameLower, kw, 1, true) then
            local newName = obj.Name:gsub("(?i)"..kw, "Legendary")
            pcall(function() obj.Name = newName end)
            changed = true
            break
        end
    end

    return changed
end

-- Обработка нового Tool в Backpack
local function processTool(tool)
    if not tool or not tool:IsA("Tool") then return end
    if Giant.KnownTools[tool] then return end
    Giant.KnownTools[tool] = true

    -- Определяем что это pet
    local isPet = false
    local ln = string.lower(tool.Name)
    for _, k in ipairs({"pet","egg","monster","animal","dragon","cat","dog","bird","fish"}) do
        if string.find(ln, k, 1, true) then isPet = true; break end
    end
    if not isPet and tool:FindFirstChildWhichIsA("BasePart") == nil then
        -- нечего скалировать, но проверим Tools с именем "Pet"
    end

    task.wait(0.5)  -- ждём пока прогрузится

    -- Скалирование
    if Giant.ScaleFactor ~= 1 then
        scaleModel(tool, Giant.ScaleFactor)
        pcall(function()
            -- если внутри Tool есть модель питомца, скалируем её тоже
            for _, d in ipairs(tool:GetDescendants()) do
                if d:IsA("Model") then scaleModel(d, Giant.ScaleFactor) end
            end
        end)
    end

    -- Рарность
    if Giant.MakeRare then
        makeRare(tool)
    end

    -- Переименование
    if Giant.RenamePrefix and Giant.RenamePrefix ~= "" then
        pcall(function()
            tool.Name = Giant.RenamePrefix.."_"..randomName(tool.Name:sub(1, 3))
        end)
    end

    print(("[GiantPets] Processed: "..tool.Name.." scale="..Giant.ScaleFactor.." rare="..tostring(Giant.MakeRare)))
end

local function startGiantHook()
    if Giant.Conn then return end
    local bp = getBP()
    if not bp then return end

    -- Собираем существующие
    for _, child in ipairs(bp:GetChildren()) do
        if child:IsA("Tool") then
            Giant.KnownTools[child] = true
        end
    end

    Giant.Conn = bp.ChildAdded:Connect(function(child)
        if Giant.Enabled and child:IsA("Tool") then
            task.spawn(function() processTool(child) end)
        end
    end)

    -- Также ловим в Character (если сразу экипируется)
    if LP.Character then
        LP.Character.ChildAdded:Connect(function(child)
            if Giant.Enabled and child:IsA("Tool") then
                task.spawn(function() processTool(child) end)
            end
        end)
    end
    LP.CharacterAdded:Connect(function(char)
        char.ChildAdded:Connect(function(child)
            if Giant.Enabled and child:IsA("Tool") then
                task.spawn(function() processTool(child) end)
            end
        end)
    end)
end

local function stopGiantHook()
    if Giant.Conn then Giant.Conn:Disconnect(); Giant.Conn = nil end
end

local function setGiant(on)
    Giant.Enabled = on
    if on then
        startGiantHook()
        notify("Giant Pets ON — новые питомцы будут XXL LEGENDARY", C.pink)
    else
        stopGiantHook()
        notify("Giant Pets OFF", C.red)
    end
end

-- ═══════════════════════════════════════════════════════════
-- UI
-- ═══════════════════════════════════════════════════════════
local gui = Instance.new("ScreenGui")
gui.Name = "KaisarFarmPro"
gui.ResetOnSpawn = false
gui.DisplayOrder = 102
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
gui.Parent = PlayerGui

local win = mk("Frame", {
    Size = UDim2.new(0, 380, 0, 640),
    Position = UDim2.new(0, 20, 0.5, -320),
    BackgroundColor3 = C.bg, BorderSizePixel = 0,
    Active = true, ClipsDescendants = true, ZIndex = 1,
}, gui)
round2(win, 12); stroke(win, C.green, 1)

local header = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = C.card, BorderSizePixel = 0, ZIndex = 2,
}, win)
round2(header, 12)
mk("TextLabel", {
    Size = UDim2.new(0, 260, 1, 0), Position = UDim2.new(0, 12, 0, 0),
    BackgroundTransparency = 1, Text = "🌾 Farm + Giant Pets",
    TextColor3 = C.green, Font = Enum.Font.GothamBold, TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
}, header)
local closeBtn = mk("TextButton", {
    Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(1, -34, 0.5, -14),
    BackgroundColor3 = C.red, BorderSizePixel = 0, Text = "X",
    TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 14,
    AutoButtonColor = false, Active = true, ZIndex = 3,
}, header)
round2(closeBtn, 6)
closeBtn.MouseButton1Click:Connect(function()
    stopAuto("gui closed"); stopGiantHook(); gui:Destroy()
end)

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
    round2(f, 5); stroke(f, C.border, 1)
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
    round2(b, 6); stroke(b, C.border, 1)
    if color then
        local g = mk("Frame", {
            Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = color,
            BackgroundTransparency = 0.65, BorderSizePixel = 0, ZIndex = 2,
        }, b)
        round2(g, 6); gradient(g, color, C.accent2)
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
    round2(f, 6); stroke(f, C.border, 1)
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
    round2(track, 8); local trSt = stroke(track, C.border, 1)
    local knob = mk("Frame", {
        Size = UDim2.new(0, 10, 0, 10), Position = UDim2.new(0, 3, 0.5, -5),
        BackgroundColor3 = C.dim, BorderSizePixel = 0, ZIndex = 5,
    }, track)
    round2(knob, 5)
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
    round2(f, 6); stroke(f, C.border, 1)
    mk("TextLabel", {
        Size = UDim2.new(1, -60, 0, 12), Position = UDim2.new(0, 10, 0, 3),
        BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4,
    }, f)
    local vlbl = mk("TextLabel", {
        Size = UDim2.new(0, 50, 0, 12), Position = UDim2.new(1, -58, 0, 3),
        BackgroundTransparency = 1, Text = string.format("%.1f", def), TextColor3 = C.green,
        Font = Enum.Font.GothamBold, TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 4,
    }, f)
    local track = mk("Frame", {
        Size = UDim2.new(1, -20, 0, 4), Position = UDim2.new(0, 10, 0, 24),
        BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 4,
    }, f)
    round2(track, 2)
    local fill = mk("Frame", {
        Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.green,
        BorderSizePixel = 0, ZIndex = 5,
    }, track)
    round2(fill, 2)
    local knob = mk("Frame", {
        Size = UDim2.new(0, 10, 0, 10), Position = UDim2.new(0, -5, 0.5, -5),
        BackgroundColor3 = Color3.new(1,1,1), BorderSizePixel = 0, ZIndex = 6,
    }, track)
    round2(knob, 5)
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
        vlbl.Text = string.format("%.1f", val)
        pcall(cb, val)
    end
    do local pct = (def - minv) / (maxv - minv); fill.Size = UDim2.new(pct, 0, 1, 0); knob.Position = UDim2.new(pct, -5, 0.5, -5) end
    local dg = false
    db.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dg = true; setX(i.Position.X) end end)
    UIS.InputChanged:Connect(function(i) if dg and i.UserInputType == Enum.UserInputType.MouseMovement then setX(i.Position.X) end end)
    UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dg = false end end)
    return st
end

-- Build sections
section("🌾 FARM — Настройки", 1)
toggle("Только мой сад", true, function(on) Farm.MyOnly = on end, 2)
toggle("Только зрелые (строгая)", true, function(on) Farm.RipeOnly = on end, 3)
toggle("Стоп при полном рюкзаке", true, function(on) Farm.StopWhenFull = on end, 4)
slider("Макс. Tool в BP", 10, 200, 50, function(v) Farm.MaxTools = math.floor(v) end, 5)

section("🌾 Сбор — методы", 6)
toggle("ProximityPrompt", true, function(on) Farm.UsePrompt = on end, 7)
toggle("ClickDetector", true, function(on) Farm.UseClick = on end, 8)
toggle("Touch", true, function(on) Farm.UseTouch = on end, 9)

section("🌾 Скорость", 10)
toggle("⚡ FAST MODE (Burst)", false, function(on)
    Farm.FastMode = on
    Farm.Delay = on and 0.02 or 0.05
end, 11)
slider("Burst size", 1, 20, 5, function(v) Farm.BurstSize = math.floor(v) end, 12)
slider("Delay x100 (сек)", 1, 30, 2, function(v) Farm.Delay = v/100 end, 13)
slider("Радиус (м)", 30, 500, 200, function(v) Farm.Range = v end, 14)

section("🌾 Управление", 15)
local FarmStatus = mk("TextLabel", {
    Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = C.card,
    BorderSizePixel = 0, Text = "Готов", TextColor3 = C.dim,
    Font = Enum.Font.Code, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
    LayoutOrder = 16, ZIndex = 3,
}, content)
round2(FarmStatus, 5); stroke(FarmStatus, C.border, 1); pad(FarmStatus, 5)

button("🔍 Сканировать", C.accent, function()
    local found = scanFarm()
    local ripeN = 0
    for _, e in ipairs(found) do if e.ripe == true then ripeN += 1 end end
    FarmStatus.Text = ("Найдено: %d (зрелых: %d)"):format(#found, ripeN)
    FarmStatus.TextColor3 = #found > 0 and C.green or C.gold
    for i, e in ipairs(found) do
        if i > 15 then break end
        print(("[Farm] %s | ripe=%s | %s | %.0fm"):format(e.name, tostring(e.ripe), e.reason, e.dist))
    end
end, 17)

button("📊 Диагностика", C.gold, function()
    local r = getRoot(); if not r then return end
    local reasons = {}
    local cnt = 0
    for _, o in ipairs(WS:GetDescendants()) do
        if (o:IsA("Model") or o:IsA("BasePart")) and isFruit(o) and not (LP.Character and o:IsDescendantOf(LP.Character)) then
            local pos = getObjPos(o)
            if pos and (pos - r.Position).Magnitude <= Farm.Range then
                local ripe, reason = deepCheckRipe(o)
                cnt += 1
                reasons[reason] = (reasons[reason] or 0) + 1
                if cnt <= 30 then
                    print(("[Diag] %s | ripe=%s | %s"):format(o.Name, tostring(ripe), reason))
                end
            end
        end
    end
    FarmStatus.Text = ("Всего: %d (см. консоль)"):format(cnt)
    FarmStatus.TextColor3 = C.cyan
end, 18)

button("🌾 Собрать сейчас", C.green, function()
    local found = scanFarm()
    if #found == 0 then FarmStatus.Text = "Пусто"; FarmStatus.TextColor3 = C.gold; return end
    FarmStatus.Text = ("Старт: %d"):format(#found); FarmStatus.TextColor3 = C.cyan
    task.spawn(function()
        local c = 0
        for _, e in ipairs(found) do
            if not e.obj or not e.obj.Parent then continue end
            if isBackpackFull() then
                FarmStatus.Text = "Рюкзак полон"; FarmStatus.TextColor3 = C.red; return
            end
            local ok3
            if e.dist <= 15 then ok3 = collectNear(e.obj) else ok3 = tpAndCollect(e) end
            if ok3 then c += 1 end
            task.wait(Farm.Delay)
        end
        FarmStatus.Text = ("Собрано: %d"):format(c)
        FarmStatus.TextColor3 = C.green
    end)
end, 19)

toggle("🔄 AUTO-COLLECT", false, function(on)
    if on then
        startAuto(); FarmStatus.Text = "AUTO ON"; FarmStatus.TextColor3 = C.green
    else stopAuto("manual") end
end, 20)

section("🐾 GIANT PETS", 21)
toggle("Giant Pets ON", false, setGiant, 22)
toggle("Сделать RARE", true, function(on) Giant.MakeRare = on end, 23)
slider("Scale factor (x)", 2, 20, 5, function(v) Giant.ScaleFactor = v end, 24)

local GiantStatus = mk("TextLabel", {
    Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = C.card,
    BorderSizePixel = 0, Text = "Жду новых питомцев...", TextColor3 = C.dim,
    Font = Enum.Font.Code, TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
    LayoutOrder = 25, ZIndex = 3,
}, content)
round2(GiantStatus, 5); stroke(GiantStatus, C.border, 1); pad(GiantStatus, 4)

button("🧪 Скалировать ВСЕХ в BP сейчас", C.pink, function()
    local bp = getBP(); if not bp then return end
    local n = 0
    for _, c in ipairs(bp:GetChildren()) do
        if c:IsA("Tool") then
            if scaleModel(c, Giant.ScaleFactor) then n += 1 end
            if Giant.MakeRare then makeRare(c) end
        end
    end
    GiantStatus.Text = ("Скалировано: %d (factor %dx)"):format(n, Giant.ScaleFactor)
    GiantStatus.TextColor3 = C.pink
    notify("Скалировано: "..n, C.pink)
end, 26)

-- Live stats
section("Live", 27)
local LiveLbl = mk("TextLabel", {
    Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = C.card,
    BorderSizePixel = 0, Text = "", TextColor3 = C.text,
    Font = Enum.Font.Code, TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = true, LayoutOrder = 28, ZIndex = 3,
}, content)
round2(LiveLbl, 5); stroke(LiveLbl, C.border, 1); pad(LiveLbl, 5)

task.spawn(function()
    while LiveLbl and LiveLbl.Parent do
        local bpN = countTools()
        local full = isBackpackFull() and "❌" or "✅"
        pcall(function()
            LiveLbl.Text = ("BP: %d/%d %s\nFarm Auto: %s | собрано %d\nGiant: %s | scale %dx | rare %s"):format(
                bpN, Farm.MaxTools, full,
                Farm.Auto and "ON" or "OFF",
                Farm.TotalCollected,
                Giant.Enabled and "ON" or "OFF",
                Giant.ScaleFactor,
                tostring(Giant.MakeRare)
            )
        end)
        task.wait(1)
    end
end)

-- Auto-init
task.delay(0.5, function()
    pcall(function()
        local n = #scanFarm()
        FarmStatus.Text = ("Автоскан: %d"):format(n)
        FarmStatus.TextColor3 = n > 0 and C.green or C.dim
    end)
    pcall(startGiantHook)
end)

print("[Kaisar] BOOT OK — Farm + Giant Pets")

end)

if ok then
    print("[Kaisar] COMPLETE")
else
    warn("[Kaisar] FATAL: "..tostring(err))
    if debug and debug.traceback then warn(debug.traceback()) end
end
