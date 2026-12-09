-- Luau, Roblox executor, client-side (SOLARA-friendly)
-- Kaisar Lite v22 — AI advisor (rule-based), predictive hints, auto-recover

print("[Kaisar Lite v22] BOOT")
local ok, err = pcall(function()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenSvc = game:GetService("TweenService")
local HttpSvc = game:GetService("HttpService")
local SoundSvc = game:GetService("SoundService")
local TeleSvc = game:GetService("TeleportService")
local WS = workspace
local LP = Players.LocalPlayer

local function getPG() return LP:FindFirstChildOfClass("PlayerGui") end
local PlayerGui = getPG()
if not PlayerGui then
    local t0 = tick()
    repeat task.wait(0.1); PlayerGui = getPG() until PlayerGui or tick() - t0 > 10
end
if not PlayerGui then warn("[Kaisar v22] нет PlayerGui"); return end
for _, o in ipairs(PlayerGui:GetChildren()) do
    if o:IsA("ScreenGui") and o.Name:match("^Kaisar") then pcall(function() o:Destroy() end) end
end

local CFG = "kaisar_v22.json"
local PROG = "kaisar_v22_progress.json"
local IDX = "kaisar_v22_index.json"

local C = {
    bg       = Color3.fromRGB(10, 10, 14),
    bgDeep   = Color3.fromRGB(6, 6, 10),
    card     = Color3.fromRGB(20, 20, 28),
    card2    = Color3.fromRGB(28, 28, 40),
    card3    = Color3.fromRGB(36, 36, 52),
    hover    = Color3.fromRGB(46, 46, 66),
    accent   = Color3.fromRGB(168, 85, 247),
    accent2  = Color3.fromRGB(99, 102, 241),
    neon     = Color3.fromRGB(217, 70, 239),
    cyan     = Color3.fromRGB(34, 211, 238),
    green    = Color3.fromRGB(34, 197, 94),
    red      = Color3.fromRGB(239, 68, 68),
    gold     = Color3.fromRGB(250, 204, 21),
    orange   = Color3.fromRGB(249, 115, 22),
    pink     = Color3.fromRGB(236, 72, 153),
    text     = Color3.fromRGB(240, 240, 248),
    text2    = Color3.fromRGB(180, 180, 200),
    dim      = Color3.fromRGB(120, 120, 140),
    border   = Color3.fromRGB(48, 48, 68),
    border2  = Color3.fromRGB(64, 64, 92),
}

local function mk(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props) do pcall(function() o[k] = v end) end
    o.Parent = parent; return o
end
local function round(o, r) local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 8); c.Parent = o; return c end
local function stroke(o, col, th, tr)
    local s = Instance.new("UIStroke"); s.Color = col or C.border; s.Thickness = th or 1
    s.Transparency = tr or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = o; return s
end
local function pad(o, p, l, r, t, b)
    local pd = Instance.new("UIPadding")
    pd.PaddingLeft = UDim.new(0, l or p or 0); pd.PaddingRight = UDim.new(0, r or p or 0)
    pd.PaddingTop = UDim.new(0, t or p or 0); pd.PaddingBottom = UDim.new(0, b or p or 0)
    pd.Parent = o; return pd
end
local function grad(o, c1, c2, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(c1, c2); g.Rotation = rot or 90; g.Parent = o; return g
end
local function gradTri(o, c1, c2, c3, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, c1),
        ColorSequenceKeypoint.new(0.5, c2),
        ColorSequenceKeypoint.new(1, c3),
    })
    g.Rotation = rot or 90; g.Parent = o; return g
end
local function tween(o, ti, props)
    local t = TweenSvc:Create(o, ti, props); t:Play(); return t
end

local function getHum() local c = LP.Character; return c and c:FindFirstChildOfClass("Humanoid") end
local function getRoot() local c = LP.Character; return c and c:FindFirstChild("HumanoidRootPart") end
local function getBP() return LP:FindFirstChildOfClass("Backpack") end
local function countTools()
    local n=0
    local bp=getBP(); if bp then for _,c in ipairs(bp:GetChildren()) do if c:IsA("Tool") then n=n+1 end end end
    local ch=LP.Character; if ch then for _,c in ipairs(ch:GetChildren()) do if c:IsA("Tool") then n=n+1 end end end
    return n
end
local function hasTool()
    local ch=LP.Character; if not ch then return false end
    for _,c in ipairs(ch:GetChildren()) do if c:IsA("Tool") then return true end end
    return false
end
local function getHeldTool()
    local ch = LP.Character; if not ch then return nil end
    local ok2, tool = pcall(function() return ch:FindFirstChildWhichIsA("Tool") end)
    return ok2 and tool or nil
end
local function objPos(o)
    local ok2, p = pcall(function()
        if o:IsA("BasePart") then return o.Position end
        local pp = o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart")
        return pp and pp.Position
    end)
    return ok2 and p or nil
end
local function topContainer(o)
    local ok2, res = pcall(function()
        local last, cur = o, o
        while cur and cur.Parent and cur.Parent ~= WS do last=cur; cur=cur.Parent end
        if cur and cur ~= o and cur.Parent == WS then return cur end
    end)
    return ok2 and res or nil
end
local function sound(id)
    pcall(function()
        local s = Instance.new("Sound"); s.SoundId = "rbxassetid://"..id
        s.Volume = 0.25; s.Parent = SoundSvc; s:Play()
        task.delay(4, function() if s then s:Destroy() end end)
    end)
end
local SFX = { ok=12221967, fail=4612375236, tp=6895079853 }

local API = {
    fireclickdetector = type(fireclickdetector) == "function",
    firetouchinterest = type(firetouchinterest) == "function",
    writefile = type(writefile) == "function",
    readfile = type(readfile) == "function",
    queue_on_teleport = type(queue_on_teleport) == "function",
    identifyexecutor = type(identifyexecutor) == "function",
    toclipboard = type(toclipboard) == "function",
}
local function executorName()
    if API.identifyexecutor then local ok2, n = pcall(identifyexecutor); return ok2 and tostring(n) or "unknown" end
    return "unknown"
end

local function matchStrict(name)
    if type(name) ~= "string" then return false end
    return string.match(string.lower(name), "^egg%d+$") ~= nil
end
local function matchContains(name, kws)
    if type(name) ~= "string" then return false end
    local ln = string.lower(name)
    for _, kw in ipairs(kws or {"egg"}) do
        if kw ~= "" and ln:find(kw, 1, true) then return true end
    end
    return false
end

local S = {
    Speed = {on=false, val=100, conn=nil},
    Jump = {on=false, val=300, conn=nil},
    Fly = {on=false, speed=80, bv=nil, bg=nil},
    Noclip = {on=false, conn=nil},
    Phys = { HipHeight=2, Health=100, MaxHealth=100, Scale=1.0, Mass=1,
             Gravity=196.2, InfJump=false, God=false, ApplyHealth=false },
    EggMode = "auto", EggKeywords = {"egg","яйц"},
    Items = {}, Locations = {}, CurrentLocation = nil, Clusters = {},
    ScanMode = "eggs", ClusterRadius = 40, ScanRange = 2000,
    TPMode = "instant", TPFallback = true,
    WalkBoost = 500, TweenSpeed = 500,
    Auto=false, AutoThread=nil, Total=0, Fail=0,
    SpawnPos=nil, ReturnEach=false, ReturnEnd=true, ReturnBetweenClusters=true,
    LocationOnly=false, GrabTimeout=3,
    PostReturnDelay=0.3, BetweenItemsDelay=0.1,
    AutoRepeat=false, Minimized=false, TSP=true, CompactUI=false,
    AntiAFK=true, AntiAFKThread=nil,
    Blacklist={}, Whitelist={}, Progress={},
    HighlightOn=false, ESPOn=false, HighlightObjs={}, ESPObjs={},
    ScriptURL="", AutoScanOn=false, AutoScanInterval=30, AutoScanThread=nil,
    NativeNotify=true, FilterOnlyNew=false,
    SessionStart=tick(), SessionTaken=0, ActiveTab="farm",
    GlobalIndex = {}, Analyze = nil, AutoGlobalScan = true,
    SwapEnabled = false, SwapRename = true, SwapVisual = true, ManualTarget = "",
    AllEggsInWorld = {},
    Det = { MinTPInterval=0.05, TPJitter=0.3, HumanizeTween=true,
            PromptCooldown=0.05, lastTP=0, lastPrompt=0, blocked=0, adjusted=0,
            lastTpInfo = "" },
    ScanStats = { lastObjects=0, lastEggs=0, lastTools=0, lastPrompts=0, lastClicks=0,
                  lastFound=0, lastTime=0, lastError="", lastMode="",
                  lastTpAttempt=0, lastTpSuccess=0, lastTpFail=0, lastTpFallback=0 },
    -- AI advisor
    AI = {
        lastAdvice = nil,
        lastAdviceTime = 0,
        history = {},
        showWidget = true,
        autoSuggest = true,
        lastProblemCheck = 0,
        detectedProblems = {},
    },
}

-- ANTI-DETECT
local function detCanTP()
    local now = tick()
    if now - S.Det.lastTP < S.Det.MinTPInterval then
        task.wait(S.Det.MinTPInterval - (now - S.Det.lastTP))
    end
    S.Det.lastTP = tick(); return true
end
local function detJitterPos(pos)
    local j = S.Det.TPJitter
    if j <= 0 then return pos end
    return pos + Vector3.new((math.random()*2-1)*j, math.random()*j, (math.random()*2-1)*j)
end
local function detCanPrompt()
    local now = tick()
    if now - S.Det.lastPrompt < S.Det.PromptCooldown then
        task.wait(S.Det.PromptCooldown - (now - S.Det.lastPrompt))
    end
    S.Det.lastPrompt = tick(); return true
end

-- SAVE/LOAD
local function sw(p,d) if API.writefile then pcall(function() writefile(p,d) end) end end
local function sr(p) if not API.readfile then return nil end local o,d; pcall(function() d=readfile(p) end); return d end
local function cfgSer()
    return HttpSvc:JSONEncode({
        Speed={on=S.Speed.on,val=S.Speed.val}, Jump={on=S.Jump.on,val=S.Jump.val},
        Fly={on=S.Fly.on,speed=S.Fly.speed}, Noclip=S.Noclip.on, Phys=S.Phys,
        EggMode=S.EggMode, EggKeywords=S.EggKeywords,
        ScanMode=S.ScanMode, ClusterRadius=S.ClusterRadius, ScanRange=S.ScanRange,
        TPMode=S.TPMode, TPFallback=S.TPFallback,
        WalkBoost=S.WalkBoost, TweenSpeed=S.TweenSpeed,
        SpawnPos=S.SpawnPos and {X=S.SpawnPos.X,Y=S.SpawnPos.Y,Z=S.SpawnPos.Z} or nil,
        ReturnEach=S.ReturnEach, ReturnEnd=S.ReturnEnd, ReturnBetweenClusters=S.ReturnBetweenClusters,
        LocationOnly=S.LocationOnly, GrabTimeout=S.GrabTimeout,
        PostReturnDelay=S.PostReturnDelay, BetweenItemsDelay=S.BetweenItemsDelay,
        AutoRepeat=S.AutoRepeat, TSP=S.TSP,
        Blacklist=S.Blacklist, Whitelist=S.Whitelist,
        HighlightOn=S.HighlightOn, ESPOn=S.ESPOn, ScriptURL=S.ScriptURL,
        AutoScanOn=S.AutoScanOn, AutoScanInterval=S.AutoScanInterval,
        NativeNotify=S.NativeNotify, FilterOnlyNew=S.FilterOnlyNew,
        CompactUI=S.CompactUI, AutoGlobalScan=S.AutoGlobalScan,
        SwapEnabled=S.SwapEnabled, SwapRename=S.SwapRename, SwapVisual=S.SwapVisual,
        ManualTarget=S.ManualTarget,
        Det = {MinTPInterval=S.Det.MinTPInterval, TPJitter=S.Det.TPJitter},
        AIShow = S.AI.showWidget,
    })
end
local function cfgApply(c)
    if type(c)~="table" then return end
    if type(c.Speed)=="table" then S.Speed.on=c.Speed.on==true; S.Speed.val=tonumber(c.Speed.val) or S.Speed.val end
    if type(c.Jump)=="table" then S.Jump.on=c.Jump.on==true; S.Jump.val=tonumber(c.Jump.val) or S.Jump.val end
    if type(c.Fly)=="table" then S.Fly.on=c.Fly.on==true; S.Fly.speed=tonumber(c.Fly.speed) or S.Fly.speed end
    S.Noclip.on=c.Noclip==true
    if type(c.Phys)=="table" then for k,v in pairs(S.Phys) do if c.Phys[k]~=nil then S.Phys[k]=c.Phys[k] end end end
    S.EggMode=c.EggMode or S.EggMode
    if type(c.EggKeywords)=="table" then S.EggKeywords=c.EggKeywords end
    S.ScanMode=c.ScanMode or S.ScanMode
    S.ClusterRadius=tonumber(c.ClusterRadius) or S.ClusterRadius
    S.ScanRange=tonumber(c.ScanRange) or S.ScanRange
    S.TPMode=c.TPMode or S.TPMode
    S.TPFallback=c.TPFallback~=false
    S.WalkBoost=tonumber(c.WalkBoost) or S.WalkBoost
    S.TweenSpeed=tonumber(c.TweenSpeed) or S.TweenSpeed
    if c.SpawnPos then pcall(function() S.SpawnPos=Vector3.new(c.SpawnPos.X,c.SpawnPos.Y,c.SpawnPos.Z) end) end
    S.ReturnEach=c.ReturnEach==true; S.ReturnEnd=c.ReturnEnd~=false
    S.ReturnBetweenClusters=c.ReturnBetweenClusters~=false
    S.LocationOnly=c.LocationOnly==true
    S.GrabTimeout=tonumber(c.GrabTimeout) or S.GrabTimeout
    S.PostReturnDelay=tonumber(c.PostReturnDelay) or S.PostReturnDelay
    S.BetweenItemsDelay=tonumber(c.BetweenItemsDelay) or S.BetweenItemsDelay
    S.AutoRepeat=c.AutoRepeat==true; S.TSP=c.TSP~=false
    if type(c.Blacklist)=="table" then S.Blacklist=c.Blacklist end
    if type(c.Whitelist)=="table" then S.Whitelist=c.Whitelist end
    S.HighlightOn=c.HighlightOn==true; S.ESPOn=c.ESPOn==true
    S.ScriptURL=c.ScriptURL or ""
    S.AutoScanOn=c.AutoScanOn==true
    S.AutoScanInterval=tonumber(c.AutoScanInterval) or S.AutoScanInterval
    S.NativeNotify=c.NativeNotify~=false; S.FilterOnlyNew=c.FilterOnlyNew==true
    S.CompactUI=c.CompactUI==true; S.AutoGlobalScan=c.AutoGlobalScan~=false
    S.SwapEnabled=c.SwapEnabled==true; S.SwapRename=c.SwapRename~=false
    S.SwapVisual=c.SwapVisual~=false; S.ManualTarget=c.ManualTarget or ""
    if type(c.Det)=="table" then
        S.Det.MinTPInterval = tonumber(c.Det.MinTPInterval) or S.Det.MinTPInterval
        S.Det.TPJitter = tonumber(c.Det.TPJitter) or S.Det.TPJitter
    end
    S.AI.showWidget = c.AIShow ~= false
end
local function saveCfg() sw(CFG, cfgSer()) end
local function loadCfg()
    local r = sr(CFG); if not r or r=="" then return end
    local o,c = pcall(function() return HttpSvc:JSONDecode(r) end)
    if o then cfgApply(c) end
end
local function saveProg()
    local l={}; for k in pairs(S.Progress) do table.insert(l,k) end
    sw(PROG, HttpSvc:JSONEncode(l))
end
local function loadProg()
    local r = sr(PROG); if not r or r=="" then return end
    local o,l = pcall(function() return HttpSvc:JSONDecode(r) end)
    if o and type(l)=="table" then for _,n in ipairs(l) do S.Progress[n]=true end end
end
local function inList(l,v) for _,x in ipairs(l) do if x==v then return true end end; return false end
local function progCount() local n=0; for _ in pairs(S.Progress) do n=n+1 end; return n end
loadCfg(); loadProg()

local function eggMatch(name)
    if type(name) ~= "string" then return false end
    if S.EggMode == "strict" then return matchStrict(name) end
    if S.EggMode == "contains" or S.EggMode == "custom" then return matchContains(name, S.EggKeywords) end
    return matchStrict(name) or matchContains(name, S.EggKeywords)
end
local function eggMatchMode(name)
    if matchStrict(name) then return "strict" end
    if matchContains(name, S.EggKeywords) then return "contains" end
    return nil
end

-- ═══════════════════════════════════════════════════════════
-- ═══════════════════ AI ADVISOR ═════════════════════════════
-- ═══════════════════════════════════════════════════════════
-- Rule-based система анализирует состояние и даёт совет

local AI = {}
AI.advicePriority = { critical=4, warning=3, success=2, suggestion=1, info=0 }

-- Основная функция — что делать прямо сейчас
local function aiGetAdvice()
    local now = tick()

    -- 1. нет персонажа
    if not getRoot() then
        return {
            priority = "critical",
            icon = "⚠",
            text = "Нет персонажа — жди респавна",
            action = "Если долго — Rejoin (Настр → 🔁)",
            color = C.red,
        }
    end

    -- 2. индекс пуст
    local idxN = 0; for _ in pairs(S.GlobalIndex) do idxN = idxN + 1 end
    if idxN == 0 then
        return {
            priority = "critical",
            icon = "🧬",
            text = "Индекс пуст. Жми «🌐 Сканировать ВСЁ»",
            action = "Таб Яйца → первая кнопка",
            color = C.cyan,
        }
    end

    -- 3. TP полностью сломан
    if S.ScanStats.lastTpFail >= 5 and S.ScanStats.lastTpSuccess == 0 then
        return {
            priority = "critical",
            icon = "🚀",
            text = "TP не работает. Попробуй режим MoveTo",
            action = "Фарм → TP настройки → moveto",
            color = C.red,
        }
    end

    -- 4. яйца в мире есть, но список пуст
    if S.Analyze and S.Analyze.nEggs > 0 and #S.Items == 0 then
        return {
            priority = "warning",
            icon = "🔍",
            text = ("В мире %d яиц, но список пуст"):format(S.Analyze.nEggs),
            action = "Проверь режим скана или увеличь радиус",
            color = C.gold,
        }
    end

    -- 5. нет яиц в индексе
    if S.Analyze and S.Analyze.nEggs == 0 and idxN > 0 then
        return {
            priority = "warning",
            icon = "🥚",
            text = "Яиц в индексе нет. Смени EggMode",
            action = "Попробуй strict → contains или свой ключ",
            color = C.gold,
        }
    end

    -- 6. много fail при сборе
    if S.Fail >= 5 and S.Total == 0 and not S.Auto then
        return {
            priority = "warning",
            icon = "✗",
            text = ("%d провалов подряд. Яйца не берутся"):format(S.Fail),
            action = "Попробуй увеличить GrabTimeout или включить ESP",
            color = C.orange,
        }
    end

    -- 7. спавн не задан
    if not S.SpawnPos then
        return {
            priority = "warning",
            icon = "🏠",
            text = "Спавн не задан",
            action = "Фарм → «📍 Запомнить»",
            color = C.gold,
        }
    end

    -- 8. идёт сбор
    if S.Auto then
        return {
            priority = "info",
            icon = "⚙",
            text = ("Сбор идёт · %d ✓ / %d ✗"):format(S.Total, S.Fail),
            action = "Жди или F2 стоп",
            color = C.cyan,
        }
    end

    -- 9. всё собрано
    if S.Total > 0 and not S.Auto and #S.Items > 0 then
        local taken = 0
        for _, e in ipairs(S.Items) do if S.Progress[e.name] then taken = taken + 1 end end
        if taken >= #S.Items then
            return {
                priority = "success",
                icon = "✓",
                text = ("Все %d в локации собраны!"):format(#S.Items),
                action = "F3 скан или перейди в другую локацию",
                color = C.green,
            }
        end
    end

    -- 10. успех, что дальше
    if progCount() > 0 and #S.Items == 0 then
        return {
            priority = "success",
            icon = "🎯",
            text = ("Взято %d уникальных"):format(progCount()),
            action = "F3 скан → СОБРАТЬ ВСЁ",
            color = C.green,
        }
    end

    -- 11. яйца найдены, готов к сбору
    if #S.Items > 0 then
        return {
            priority = "info",
            icon = "🥚",
            text = ("Найдено %d в %d кластерах"):format(#S.Items, #S.Clusters),
            action = "Жми «🥚 СОБРАТЬ ВСЁ»",
            color = C.accent,
        }
    end

    -- 12. всё ок — дефолт
    return {
        priority = "info",
        icon = "🤖",
        text = "Всё ок. Жми F3 для скана",
        action = "Потом СОБРАТЬ ВСЁ",
        color = C.dim,
    }
end
AI.getAdvice = aiGetAdvice

-- Полный анализ — все проблемы и рекомендации
function AI.fullAnalysis()
    local list = {}
    local function add(priority, icon, text, action)
        table.insert(list, {priority=priority, icon=icon, text=text, action=action or ""})
    end

    -- окружение
    if not getRoot() then
        add("critical", "⚠", "Нет HumanoidRootPart", "Жди респавна")
    end
    local idxN = 0; for _ in pairs(S.GlobalIndex) do idxN = idxN + 1 end
    if idxN == 0 then
        add("critical", "🧬", "Индекс пуст — глоб. скан не запускался", "Яйца → Сканировать ВСЁ")
    else
        add("info", "📚", ("Индекс: %d имён"):format(idxN))
    end
    if S.Analyze then
        add("info", "🔍", ("Анализ: egg=%d · tool=%d · prompt=%d · click=%d"):format(
            S.Analyze.nEggs, S.Analyze.nTools, S.Analyze.nPrompts, S.Analyze.nClicks))
        if S.Analyze.nEggs == 0 then
            add("warning", "🥚", "Яиц не найдено. EggMode может быть неверным",
                "Попробуй contains или добавь ключ вроде 'яйц'")
        end
    end

    -- TP
    local tpTotal = S.ScanStats.lastTpAttempt
    if tpTotal > 0 then
        local rate = S.ScanStats.lastTpSuccess / tpTotal * 100
        local p = "info"
        if rate < 30 then p = "warning" end
        if rate == 0 and tpTotal >= 3 then p = "critical" end
        add(p, "🚀", ("TP: %d/%d (%.0f%%) · fallback %d"):format(
            S.ScanStats.lastTpSuccess, tpTotal, rate, S.ScanStats.lastTpFallback),
            p ~= "info" and "Попробуй режим moveto или TPFallback" or "")
    end

    -- персонаж
    if not getBP() then
        add("warning", "🎒", "Нет Backpack", "Жди загрузки")
    end
    if S.SpawnPos == nil then
        add("warning", "🏠", "Спавн не задан", "Фарм → Запомнить")
    end

    -- яйца / прогресс
    add("info", "📦", ("Предметов в скане: %d · кластеров: %d"):format(#S.Items, #S.Clusters))
    add("info", "✓", ("Уникальных взято: %d"):format(progCount()))

    if S.Fail > 0 then
        add("info", "✗", ("Провалов: %d"):format(S.Fail))
    end

    -- своп
    if S.SwapEnabled then
        add("warning", "🔁", "Свап включён — рискованно", "Выключи если не нужен")
    end

    -- executor
    if not API.fireclickdetector then
        add("warning", "🔫", "fireclickdetector недоступен — ClickDetector не сработает")
    end
    if not API.firetouchinterest then
        add("warning", "👆", "firetouchinterest недоступен — Touch не сработает")
    end

    table.sort(list, function(a,b)
        return (AI.advicePriority[a.priority] or 0) > (AI.advicePriority[b.priority] or 0)
    end)
    return list
end

-- Запись в историю
function AI.logAdvice(a)
    table.insert(S.AI.history, 1, {
        time = os.time(),
        text = a.text,
        action = a.action,
        priority = a.priority,
        icon = a.icon,
    })
    while #S.AI.history > 50 do table.remove(S.AI.history) end
end

-- Автоподсказки — если обнаружено критичное, в уведомление
local lastCriticalShown = nil
local lastCriticalTime = 0
local function aiAutoCheck()
    local now = tick()
    if now - lastCriticalTime < 30 then return end
    local a = aiGetAdvice()
    if a.priority == "critical" and a.text ~= lastCriticalShown then
        lastCriticalShown = a.text
        lastCriticalTime = now
        if _G._kaisarNotify then _G._kaisarNotify("🤖 "..a.text, a.color) end
        AI.logAdvice(a)
    end
end
task.spawn(function()
    while true do
        task.wait(5)
        pcall(aiAutoCheck)
    end
end)

-- MOVEMENT
local function setSpeed(on, val)
    S.Speed.on = on; if val then S.Speed.val = val end
    if S.Speed.conn then S.Speed.conn:Disconnect(); S.Speed.conn=nil end
    if not on then local h=getHum(); if h then pcall(function() h.WalkSpeed=16 end) end; return end
    S.Speed.conn = RunService.Heartbeat:Connect(function() local h=getHum(); if h then pcall(function() h.WalkSpeed=S.Speed.val end) end end)
    local h=getHum(); if h then pcall(function() h.WalkSpeed=S.Speed.val end) end
end
local function setJump(on, val)
    S.Jump.on = on; if val then S.Jump.val = val end
    if S.Jump.conn then S.Jump.conn:Disconnect(); S.Jump.conn=nil end
    if not on then local h=getHum(); if h then pcall(function() h.UseJumpPower=true; h.JumpPower=50 end) end; return end
    S.Jump.conn = RunService.Heartbeat:Connect(function() local h=getHum(); if h then pcall(function() h.UseJumpPower=true; h.JumpPower=S.Jump.val end) end end)
end
local function setFly(on)
    S.Fly.on = on
    local r = getRoot(); if not r then return end
    if on then
        if S.Fly.bv then S.Fly.bv:Destroy() end; if S.Fly.bg then S.Fly.bg:Destroy() end
        local bv = Instance.new("BodyVelocity"); bv.MaxForce=Vector3.new(1e5,1e5,1e5); bv.Velocity=Vector3.zero; bv.Parent=r
        local bg = Instance.new("BodyGyro"); bg.MaxTorque=Vector3.new(1e5,1e5,1e5); bg.P=1e4; bg.Parent=r
        S.Fly.bv=bv; S.Fly.bg=bg
    else
        if S.Fly.bv then S.Fly.bv:Destroy(); S.Fly.bv=nil end
        if S.Fly.bg then S.Fly.bg:Destroy(); S.Fly.bg=nil end
    end
end
local function setNoclip(on)
    S.Noclip.on = on
    if not on and S.Noclip.conn then S.Noclip.conn:Disconnect(); S.Noclip.conn=nil end
    if on and not S.Noclip.conn then
        S.Noclip.conn = RunService.Stepped:Connect(function()
            if not S.Noclip.on then return end
            local ch = LP.Character; if not ch then return end
            for _,p in ipairs(ch:GetDescendants()) do if p:IsA("BasePart") and p.CanCollide then p.CanCollide=false end end
        end)
    end
end
RunService.RenderStepped:Connect(function()
    if not S.Fly.on or not S.Fly.bv then return end
    local r=getRoot(); if not r then return end
    local cam=WS.CurrentCamera; if not cam then return end
    local mv=Vector3.zero
    if UIS:IsKeyDown(Enum.KeyCode.W) then mv+=cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then mv-=cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then mv-=cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then mv+=cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then mv+=Vector3.new(0,1,0) end
    if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then mv-=Vector3.new(0,1,0) end
    S.Fly.bv.Velocity = mv * S.Fly.speed
    S.Fly.bg.CFrame = cam.CFrame
end)

-- PHYSICS
local function applyPhys()
    local h = getHum(); if not h then return end
    pcall(function() h.HipHeight = S.Phys.HipHeight end)
    pcall(function()
        local s = S.Phys.Scale
        h.BodyDepthScale=s; h.BodyHeightScale=s; h.BodyWidthScale=s; h.BodyProportionScale=s; h.HeadScale=s
    end)
    if S.Phys.God then pcall(function() h.MaxHealth=math.huge; h.Health=h.MaxHealth end)
    elseif S.Phys.ApplyHealth then pcall(function() h.MaxHealth=S.Phys.MaxHealth; h.Health=S.Phys.Health end) end
end
local infConn
local function startInfJump()
    if infConn then return end
    infConn = UIS.JumpRequest:Connect(function()
        if not S.Phys.InfJump then return end
        local h=getHum(); if h then pcall(function() h.Jump=true end) end
    end)
end
local function stopInfJump() if infConn then infConn:Disconnect(); infConn=nil end end
local godConn
local function startGod()
    if godConn then return end
    godConn = RunService.Heartbeat:Connect(function()
        if not S.Phys.God then return end
        local h=getHum(); if h then pcall(function() h.MaxHealth=math.huge; h.Health=h.MaxHealth end) end
    end)
end
local function stopGod() if godConn then godConn:Disconnect(); godConn=nil end end

LP.CharacterAdded:Connect(function()
    task.wait(0.6); pcall(applyPhys)
    if S.Phys.InfJump then startInfJump() end
    if S.Phys.God then startGod() end
end)
task.delay(0.3, applyPhys)

-- TP (verified)
local function tpMoveTo(p, timeout)
    timeout = timeout or 5
    local hum = getHum(); if not hum then return false, "нет hum" end
    local old = hum.WalkSpeed
    pcall(function() hum.WalkSpeed = S.WalkBoost end)
    pcall(function() hum:MoveTo(p) end)
    local st = tick()
    while tick() - st < timeout do
        local r = getRoot(); if not r or not r.Parent then break end
        if (r.Position - p).Magnitude < 6 then break end
        task.wait(0.05)
    end
    pcall(function() hum.WalkSpeed = S.Speed.on and S.Speed.val or old end)
    local r = getRoot()
    return r and (r.Position - p).Magnitude < 15, "moveto"
end
local function tpTween(p, sp)
    sp = sp or S.TweenSpeed
    local r = getRoot(); if not r then return false, "нет root" end
    local d = (r.Position - p).Magnitude
    if d < 1 then return true, "already" end
    if S.Det.HumanizeTween then sp = sp * (0.85 + math.random()*0.3); S.Det.adjusted = S.Det.adjusted + 1 end
    pcall(function()
        local tw=TweenSvc:Create(r, TweenInfo.new(math.max(d/sp, 0.05), Enum.EasingStyle.Linear), {CFrame=CFrame.new(p)})
        tw:Play(); tw.Completed:Wait()
    end)
    local r2 = getRoot()
    return r2 and (r2.Position - p).Magnitude < 15, "tween"
end
local function tpInstant(p)
    local r = getRoot()
    if not r then return false, "нет root" end
    pcall(function() r.CFrame = CFrame.new(p) end)
    task.wait(0.08)
    local r2 = getRoot()
    if not r2 then return false, "root утерян" end
    if (r2.Position - p).Magnitude < 8 then return true, "cframe" end
    if S.TPFallback then
        pcall(function()
            local dir = (p - r2.Position)
            local dist = dir.Magnitude
            if dist > 0.1 then
                r2.AssemblyLinearVelocity = dir.Unit * math.min(dist * 10, 500)
            end
        end)
        task.wait(0.15)
        local r3 = getRoot()
        if r3 and (r3.Position - p).Magnitude < 30 then
            S.ScanStats.lastTpFallback = S.ScanStats.lastTpFallback + 1
            return true, "velocity"
        end
        local h = getHum()
        if h then
            pcall(function() h:MoveTo(p) end)
            task.wait(0.4)
            local r4 = getRoot()
            if r4 and (r4.Position - p).Magnitude < 40 then
                S.ScanStats.lastTpFallback = S.ScanStats.lastTpFallback + 1
                return true, "moveto"
            end
        end
    end
    local r5 = getRoot()
    local finalDist = r5 and (r5.Position - p).Magnitude or 999
    return false, ("не долетел (%.0fm)"):format(finalDist)
end
local function tpTo(p, noJitter)
    if not p then return false, "нет цели" end
    if not getRoot() then return false, "нет root" end
    detCanTP()
    S.ScanStats.lastTpAttempt = S.ScanStats.lastTpAttempt + 1
    local target = noJitter and p or detJitterPos(p)
    local ok2, method
    if S.TPMode == "moveto" then
        ok2, method = tpMoveTo(target)
    elseif S.TPMode == "tween" then
        ok2, method = tpTween(target)
    else
        ok2, method = tpInstant(target)
    end
    if ok2 then
        S.ScanStats.lastTpSuccess = S.ScanStats.lastTpSuccess + 1
        S.Det.lastTpInfo = method or "?"
    else
        S.ScanStats.lastTpFail = S.ScanStats.lastTpFail + 1
        S.Det.lastTpInfo = tostring(method or "fail")
    end
    return ok2, method
end

local function detectSpawn()
    local sp = WS:FindFirstChildOfClass("SpawnLocation"); if sp then return sp.Position end
    for _,d in ipairs(WS:GetDescendants()) do if d:IsA("SpawnLocation") then return d.Position end end
end
local function rememberSpawn() local r=getRoot(); if r then S.SpawnPos=r.Position; saveCfg(); return true end; return false end
local function autoSpawn() local p=detectSpawn(); if p then S.SpawnPos=p; saveCfg(); return true end; return false end
local function returnSpawnInst()
    if not S.SpawnPos then return false end
    local r=getRoot(); if not r then return false end
    pcall(function() r.CFrame = CFrame.new(S.SpawnPos + Vector3.new(0,3,0)) end)
    return true
end

-- ANTI-AFK
local function startAFK()
    if S.AntiAFKThread then return end
    S.AntiAFKThread = task.spawn(function()
        while true do
            pcall(function() local vu=game:GetService("VirtualUser"); vu:CaptureController(); vu:ClickButton2(Vector2.new()) end)
            pcall(function() local h=getHum(); if h then h.Jump=true end end)
            task.wait(200)
        end
    end)
end
task.delay(1, startAFK)
local function rejoin(url)
    pcall(function()
        if url and url~="" and API.queue_on_teleport then
            pcall(function() queue_on_teleport(("loadstring(game:HttpGet(%q))()"):format(url)) end)
        end
        TeleSvc:Teleport(game.PlaceId, LP)
    end)
end

-- AUTOSCAN
local scanRef=nil
local function startAutoScan()
    if S.AutoScanThread then return end
    S.AutoScanThread = task.spawn(function()
        while S.AutoScanOn do
            task.wait(S.AutoScanInterval)
            if not S.AutoScanOn then break end
            if scanRef then pcall(scanRef) end
        end
        S.AutoScanThread=nil
    end)
end
local function stopAutoScan() S.AutoScanOn=false; if S.AutoScanThread then pcall(task.cancel, S.AutoScanThread); S.AutoScanThread=nil end end

local function getDescBatched()
    local ok2, desc = pcall(function() return WS:GetDescendants() end)
    if not ok2 or not desc then return {} end
    return desc
end

local function detectItem(o)
    local ok2, res = pcall(function()
        if o == WS then return nil end
        if LP.Character and o:IsDescendantOf(LP.Character) then return nil end
        local bp = getBP(); if bp and o:IsDescendantOf(bp) then return nil end
        if eggMatch(o.Name) then return "egg" end
        if not (o:IsA("Model") or o:IsA("BasePart") or o:IsA("Tool")) then return nil end
        if o:IsA("Tool") then return "tool" end
        local prompt = o:FindFirstChildWhichIsA("ProximityPrompt", true)
        if prompt and prompt.Enabled then return "prompt" end
        local click = o:FindFirstChildWhichIsA("ClickDetector", true)
        if click and click.Enabled ~= false then return "click" end
        return nil
    end)
    return ok2 and res or nil
end

local clusterize
clusterize = function(items, radius)
    local clusters, assigned = {}, {}
    for i, e in ipairs(items) do
        if not assigned[i] then
            local cluster = {eggs={}, center=e.pos, count=0}
            table.insert(cluster.eggs, e); assigned[i]=true
            local idx = 1
            while idx <= #cluster.eggs do
                local base = cluster.eggs[idx].pos
                for j = i+1, #items do
                    if not assigned[j] and (items[j].pos - base).Magnitude <= radius then
                        table.insert(cluster.eggs, items[j]); assigned[j]=true
                    end
                end
                idx = idx + 1
            end
            cluster.count = #cluster.eggs
            local sum = Vector3.zero
            for _,e in ipairs(cluster.eggs) do sum = sum + e.pos end
            cluster.center = sum / math.max(1, cluster.count)
            table.insert(clusters, cluster)
        end
    end
    table.sort(clusters, function(a,b)
        local minA, minB = math.huge, math.huge
        for _,e in ipairs(a.eggs) do if e.dist<minA then minA=e.dist end end
        for _,e in ipairs(b.eggs) do if e.dist<minB then minB=e.dist end end
        return minA < minB
    end)
    return clusters
end

local function scanAll()
    local t0 = tick()
    S.Items = {}; S.Locations = {}; S.Clusters = {}; S.CurrentLocation = nil
    local r = getRoot()
    if not r then S.ScanStats.lastError = "нет HRP"; return {} end
    local myPos = r.Position
    local raw = {}
    local desc = getDescBatched()
    local total = #desc
    local nEggs, nTools, nPrompts, nClicks = 0, 0, 0, 0
    local errCount = 0
    for i = 1, total do
        local o = desc[i]
        local ok2 = pcall(function()
            local kind = detectItem(o)
            if not kind then return end
            if kind == "egg" then nEggs = nEggs + 1
            elseif kind == "tool" then nTools = nTools + 1
            elseif kind == "prompt" then nPrompts = nPrompts + 1
            elseif kind == "click" then nClicks = nClicks + 1 end
            if S.ScanMode == "eggs" and kind ~= "egg" then return end
            if S.ScanMode == "items" and kind == "egg" then return end
            if #S.Blacklist > 0 and inList(S.Blacklist, o.Name) then return end
            if #S.Whitelist > 0 and not inList(S.Whitelist, o.Name) then return end
            if S.FilterOnlyNew and S.Progress[o.Name] then return end
            local p = objPos(o); if not p then return end
            local d = (p - myPos).Magnitude
            if d > S.ScanRange then return end
            local loc = topContainer(o)
            table.insert(raw, {obj=o, pos=p, dist=d, name=o.Name, loc=loc, kind=kind, matchMode=eggMatchMode(o.Name)})
        end)
        if not ok2 then errCount = errCount + 1 end
        if i % 400 == 0 then task.wait() end
    end
    local groups = {}
    for _,e in ipairs(raw) do
        local key = e.loc and e.loc.Name or "(workspace)"
        if not groups[key] then groups[key] = {name=key, loc=e.loc, eggs={}} end
        table.insert(groups[key].eggs, e)
    end
    S.Locations = groups
    local bestName, bestDist = nil, math.huge
    for k,g in pairs(groups) do for _,e in ipairs(g.eggs) do if e.dist<bestDist then bestDist=e.dist; bestName=k end end end
    S.CurrentLocation = bestName
    if S.LocationOnly and bestName then
        for _,e in ipairs(groups[bestName].eggs) do table.insert(S.Items, e) end
    else
        for _,e in ipairs(raw) do table.insert(S.Items, e) end
    end
    table.sort(S.Items, function(a,b) return a.dist<b.dist end)
    S.Clusters = clusterize(S.Items, S.ClusterRadius)
    S.ScanStats.lastObjects = total
    S.ScanStats.lastEggs = nEggs; S.ScanStats.lastTools = nTools
    S.ScanStats.lastPrompts = nPrompts; S.ScanStats.lastClicks = nClicks
    S.ScanStats.lastFound = #S.Items
    S.ScanStats.lastTime = tick() - t0
    S.ScanStats.lastError = errCount > 0 and ("err:"..errCount) or ""
    S.ScanStats.lastMode = S.EggMode
    return S.Items
end

local function globalScan()
    local t0 = tick()
    local idx = {}
    local total, nEggs, nTools, nPrompts, nClicks = 0, 0, 0, 0, 0
    local desc = getDescBatched()
    for i = 1, #desc do
        local o = desc[i]
        pcall(function()
            if o == WS then return end
            if LP.Character and o:IsDescendantOf(LP.Character) then return end
            if not (o:IsA("Model") or o:IsA("BasePart") or o:IsA("Tool")) then return end
            total = total + 1
            local kind = detectItem(o)
            if kind == "egg" then nEggs = nEggs + 1
            elseif kind == "tool" then nTools = nTools + 1
            elseif kind == "prompt" then nPrompts = nPrompts + 1
            elseif kind == "click" then nClicks = nClicks + 1 end
            local key = o.Name
            if not idx[key] then
                idx[key] = {count=0, kind=kind or "?", sample=o, class=o.ClassName,
                    isEgg = eggMatch(o.Name), matchMode = eggMatchMode(o.Name)}
            end
            idx[key].count = idx[key].count + 1
        end)
        if i % 300 == 0 then task.wait() end
    end
    S.GlobalIndex = idx
    local save = {}
    for name, info in pairs(idx) do
        save[name] = {count=info.count, kind=info.kind, isEgg=info.isEgg, class=info.class}
    end
    pcall(function() sw(IDX, HttpSvc:JSONEncode(save)) end)
    local eggsList = {}
    for name, info in pairs(idx) do
        if info.isEgg then table.insert(eggsList, {name=name, count=info.count, mode=info.matchMode}) end
    end
    table.sort(eggsList, function(a,b) return a.count > b.count end)
    S.Analyze = {
        totalNames = (function() local n=0; for _ in pairs(idx) do n=n+1 end; return n end)(),
        totalObjs = total, nEggs=nEggs, nTools=nTools, nPrompts=nPrompts, nClicks=nClicks,
        eggsList = eggsList, allNames = idx,
    }
    S.ScanStats.lastObjects = #desc
    S.ScanStats.lastTime = tick() - t0
    return S.Analyze
end

local function buildRoute(eggs)
    if not S.TSP then return eggs end
    local route, pool = {}, {}
    for _,e in ipairs(eggs) do table.insert(pool, e) end
    local r=getRoot(); local pos = r and r.Position or Vector3.zero
    while #pool>0 do
        local bI, bD = 1, math.huge
        for i,e in ipairs(pool) do local d=(e.pos-pos).Magnitude; if d<bD then bD=d; bI=i end end
        local e = table.remove(pool, bI); table.insert(route, e); pos = e.pos
    end
    return route
end

local function clearVis()
    for _,h in ipairs(S.HighlightObjs) do pcall(function() h:Destroy() end) end
    for _,b in ipairs(S.ESPObjs) do pcall(function() b:Destroy() end) end
    S.HighlightObjs={}; S.ESPObjs={}
end
local function applyVis()
    clearVis()
    for _,e in ipairs(S.Items) do
        if e.obj and e.obj.Parent then
            if S.HighlightOn then
                pcall(function()
                    local col = C.accent
                    if e.kind=="egg" then col = S.Progress[e.name] and C.green or C.gold
                    elseif e.kind=="tool" then col = C.cyan end
                    local h = Instance.new("Highlight")
                    h.FillColor = col; h.OutlineColor = C.neon; h.FillTransparency = 0.6
                    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    h.Adornee = e.obj; h.Parent = e.obj
                    table.insert(S.HighlightObjs, h)
                end)
            end
            if S.ESPOn then
                pcall(function()
                    local part = e.obj:IsA("BasePart") and e.obj or (e.obj.PrimaryPart or e.obj:FindFirstChildWhichIsA("BasePart"))
                    if part then
                        local bb = Instance.new("BillboardGui")
                        bb.Size = UDim2.new(0, 130, 0, 26); bb.AlwaysOnTop = true
                        bb.Adornee = part; bb.Parent = part
                        local tl = Instance.new("TextLabel")
                        tl.Size = UDim2.new(1,0,1,0); tl.BackgroundTransparency = 0.4
                        tl.BackgroundColor3 = Color3.new(0,0,0)
                        tl.TextColor3 = e.kind=="egg" and C.gold or (e.kind=="tool" and C.cyan or C.text)
                        tl.Font = Enum.Font.GothamBold; tl.TextSize = 11
                        tl.Text = ("[%s] %s · %.0fm"):format(e.kind, e.name, e.dist)
                        tl.Parent = bb
                        table.insert(S.ESPObjs, bb)
                    end
                end)
            end
        end
    end
end

local function grabItem(o)
    if not o or not o.Parent then return false end
    detCanPrompt()
    local before = countTools()
    pcall(function()
        for _,d in ipairs(o:GetDescendants()) do
            if d:IsA("ProximityPrompt") and d.Enabled then
                d:InputHoldBegin()
                local hd = d.HoldDuration or 0
                if hd>0 then task.wait(math.min(hd,3)) end
                d:InputHoldEnd()
            end
        end
    end)
    pcall(function()
        for _,d in ipairs(o:GetDescendants()) do
            if d:IsA("ClickDetector") and d.Enabled ~= false and API.fireclickdetector then fireclickdetector(d) end
        end
    end)
    local r = getRoot()
    if r and API.firetouchinterest then
        local part = o:IsA("BasePart") and o or (o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart"))
        if part then
            pcall(function() firetouchinterest(r, part, 0); task.wait(0.02); firetouchinterest(r, part, 1) end)
        end
    end
    local t0 = tick()
    while tick()-t0 < S.GrabTimeout do
        if hasTool() then return true end
        if countTools() > before then return true end
        if not o.Parent then return true end
        task.wait(0.1)
    end
    pcall(function()
        local tool = o:IsA("Tool") and o or o:FindFirstChildWhichIsA("Tool")
        if tool then tool:Activate() end
    end)
    task.wait(0.3)
    if hasTool() or countTools()>before then return true end
    pcall(function()
        local vu=game:GetService("VirtualUser"); vu:CaptureController()
        vu:Button1Down(Vector2.new(0.5,0.5)); task.wait(0.05); vu:Button1Up(Vector2.new(0.5,0.5))
    end)
    task.wait(0.4)
    return hasTool() or countTools()>before or not o.Parent
end

local function stealOne(egg, noReturn)
    if not egg or not egg.obj or not egg.obj.Parent then return false end
    local r = getRoot(); if not r then return false end
    log(("→ %s (%.0fm)"):format(egg.name, egg.dist), C.cyan, "tp")
    sound(SFX.tp)
    local okTp, method = tpTo(egg.pos + Vector3.new(0,2,0))
    log(("   TP: %s (%s)"):format(okTp and "ok" or "fail", tostring(method or "?")),
        okTp and C.green or C.gold, okTp and "tp" or "fail")
    task.wait(0.08)
    local okG = grabItem(egg.obj)
    if okG then
        log(("  ✓ %s"):format(egg.name), C.green, "success")
        sound(SFX.ok)
        S.Total = S.Total + 1; S.SessionTaken = S.SessionTaken + 1
        if not S.Progress[egg.name] then S.Progress[egg.name]=true; saveProg(); updProgBar() end
        if S.ReturnEach and S.SpawnPos and not noReturn then
            returnSpawnInst()
            if S.PostReturnDelay>0 then task.wait(S.PostReturnDelay) end
        end
    else
        log(("  ✗ %s"):format(egg.name), C.red, "fail")
        sound(SFX.fail); S.Fail = S.Fail + 1
    end
    return okG
end

local function stealCluster(cluster)
    local route = buildRoute(cluster.eggs)
    for _, e in ipairs(route) do
        if not S.Auto then break end
        if e.obj and e.obj.Parent then
            stealOne(e, true)
            if S.BetweenItemsDelay>0 then task.wait(S.BetweenItemsDelay) end
        end
    end
end

local function stealAll()
    if S.AutoThread then return end
    if #S.Items==0 then
        scanAll(); applyVis()
        if #S.Items==0 then log("Ничего не найдено", C.gold, "fail"); return end
    end
    S.Auto=true; S.Total=0; S.Fail=0
    S.AutoThread = task.spawn(function()
        local round = 1
        while S.Auto do
            S.Clusters = clusterize(S.Items, S.ClusterRadius)
            local nClusters = #S.Clusters
            log(("Раунд %d · %d кластеров"):format(round, nClusters), C.accent, "info")
            for ci, cluster in ipairs(S.Clusters) do
                if not S.Auto then break end
                stealCluster(cluster)
                if S.ReturnBetweenClusters and S.SpawnPos then
                    if getRoot() then
                        returnSpawnInst()
                        if S.PostReturnDelay>0 then task.wait(S.PostReturnDelay) end
                    end
                end
            end
            if S.ReturnEnd and not S.ReturnBetweenClusters and S.SpawnPos then
                if getRoot() then returnSpawnInst(); if S.PostReturnDelay>0 then task.wait(S.PostReturnDelay) end end
            end
            if not S.Auto then break end
            if not S.AutoRepeat then
                log(("Готово: %d ✓ / %d ✗"):format(S.Total, S.Fail), C.accent, "info")
                break
            end
            scanAll(); applyVis()
            if #S.Items==0 then break end
            round = round + 1
            if round>50 then break end
        end
        S.Auto=false; S.AutoThread=nil
    end)
end
scanRef = function() scanAll(); applyVis() end

local function resolveTarget(targetName)
    if not targetName or targetName=="" then return nil, "пусто" end
    local info = S.GlobalIndex[targetName]
    if info and info.sample and info.sample.Parent then return info.sample end
    local desc = getDescBatched()
    for i = 1, #desc do
        local o = desc[i]
        if o.Name == targetName and o.Parent and
           (o:IsA("Tool") or o:IsA("Model") or o:IsA("BasePart")) and
           not (LP.Character and o:IsDescendantOf(LP.Character)) and
           not (getBP() and o:IsDescendantOf(getBP())) then
            return o
        end
        if i % 400 == 0 then task.wait() end
    end
    return nil, "не найдено в мире"
end
local function resolvePos(name)
    local obj, why = resolveTarget(name)
    if not obj then return nil, why end
    local p = objPos(obj)
    if not p then return nil, "нет позиции" end
    return p, obj
end

local function applyVisualOnly(held, source)
    if not held or not source then return false end
    local h1 = held:FindFirstChild("Handle") or held:FindFirstChildWhichIsA("BasePart")
    local h2 = source:IsA("BasePart") and source or
        (source:FindFirstChild("Handle") or source:FindFirstChildWhichIsA("BasePart"))
    if not h1 or not h2 then return false end
    pcall(function() h1.Color = h2.Color end)
    pcall(function() h1.Material = h2.Material end)
    pcall(function() h1.Transparency = h2.Transparency end)
    pcall(function() h1.MeshId = h2.MeshId end)
    pcall(function() h1.TextureID = h2.TextureID end)
    return true
end
local function swapHeldTo(targetName, doRename, doVisual)
    if not S.SwapEnabled then return false, "свап отключён" end
    if not targetName or targetName=="" then return false, "пусто" end
    local held = getHeldTool()
    if not held then return false, "нет Tool в руке" end
    local source, why = resolveTarget(targetName)
    if not source then return false, "цель: "..tostring(why) end
    local okAny = false
    if doVisual ~= false then okAny = applyVisualOnly(held, source) or okAny end
    if doRename ~= false then pcall(function() held.Name = targetName end); okAny = true end
    return okAny, okAny and ("→ "..targetName) or "fail"
end
local function rebuildEggTracker()
    local counts = {}
    for name, info in pairs(S.GlobalIndex) do
        if eggMatch(name) then counts[name] = {count=info.count, taken=S.Progress[name] == true} end
    end
    S.AllEggsInWorld = counts
    return counts
end

-- ═══════════════════════════════════════════════════════════
-- UI
-- ═══════════════════════════════════════════════════════════
local gui = Instance.new("ScreenGui")
gui.Name = "KaisarLite"; gui.ResetOnSpawn = false; gui.DisplayOrder = 100
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global; gui.Parent = PlayerGui
gui.IgnoreGuiInset = true

local WIN_W, WIN_H = 520, 780
local COMP_W, COMP_H = 440, 660
local COLL_W, COLL_H = 300, 54

local win = mk("Frame", {
    Size = UDim2.new(0, WIN_W, 0, WIN_H),
    Position = UDim2.new(0.5, -WIN_W/2, 0.5, -WIN_H/2),
    BackgroundColor3 = C.bg, BorderSizePixel = 0,
    Active = true, ClipsDescendants = true, ZIndex = 1,
}, gui)
round(win, 16); stroke(win, C.border, 1, 0.2)

local glow1 = mk("Frame", { Size = UDim2.new(1, 24, 1, 24), Position = UDim2.new(0, -12, 0, -12),
    BackgroundColor3 = C.accent, BackgroundTransparency = 0.92, BorderSizePixel = 0, ZIndex = 0 }, gui)
round(glow1, 20)

local header = mk("Frame", { Size = UDim2.new(1, 0, 0, 64), BackgroundColor3 = C.card,
    BorderSizePixel = 0, ZIndex = 2 }, win)
round(header, 16)
mk("Frame", { Size = UDim2.new(1, 0, 0, 26), Position = UDim2.new(0, 0, 1, -26),
    BackgroundColor3 = C.card, BorderSizePixel = 0, ZIndex = 2 }, header)

local accentBar = mk("Frame", { Size = UDim2.new(1, -4, 0, 3), Position = UDim2.new(0, 2, 0, 0),
    BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 5 }, header)
round(accentBar, 2)
gradTri(accentBar, C.accent, C.neon, C.cyan, 0)

local logoF = mk("Frame", { Size = UDim2.new(0, 40, 0, 40), Position = UDim2.new(0, 14, 0, 14),
    BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 3 }, header)
round(logoF, 12)
gradTri(logoF, C.accent, C.neon, C.accent2, 135)

task.spawn(function()
    while win.Parent do
        pcall(function()
            tween(logoF, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                {BackgroundColor3 = C.neon})
            task.wait(1.5)
            tween(logoF, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                {BackgroundColor3 = C.accent2})
            task.wait(1.5)
        end)
    end
end)

mk("TextLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "K",
    TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 22, ZIndex = 4 }, logoF)

local titleL = mk("TextLabel", { Size = UDim2.new(0, 320, 0, 22), Position = UDim2.new(0, 64, 0, 10),
    BackgroundTransparency = 1, Text = "KAISAR",
    TextColor3 = C.text, Font = Enum.Font.GothamBlack, TextSize = 18,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3 }, header)
local tg = Instance.new("UIGradient")
tg.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, C.text),
    ColorSequenceKeypoint.new(0.5, C.neon),
    ColorSequenceKeypoint.new(1, C.cyan),
})
tg.Parent = titleL

local verBadge = mk("TextLabel", { Size = UDim2.new(0, 34, 0, 16), Position = UDim2.new(0, 130, 0, 14),
    BackgroundColor3 = C.accent, BorderSizePixel = 0, Text = "v22+AI",
    TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 4 }, header)
round(verBadge, 4)

headerSub = mk("TextLabel", { Size = UDim2.new(0, 320, 0, 14), Position = UDim2.new(0, 64, 0, 34),
    BackgroundTransparency = 1, Text = "AI advisor · verified TP · neon",
    TextColor3 = C.dim, Font = Enum.Font.GothamMedium, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3 }, header)

local statusL = mk("TextLabel", { Size = UDim2.new(0, 220, 0, 18), Position = UDim2.new(0, 14, 0.5, -9),
    BackgroundTransparency = 1, Text = "idle",
    TextColor3 = C.cyan, Font = Enum.Font.GothamBold, TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left, Visible = false, ZIndex = 3 }, header)

local function mkHeaderBtn(text, x, col, cb)
    local b = mk("TextButton", { Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(1, x, 0.5, -14),
        BackgroundColor3 = C.card2, BorderSizePixel = 0, Text = text,
        TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 12,
        AutoButtonColor = false, Active = true, ZIndex = 4 }, header)
    round(b, 8); stroke(b, C.border, 1)
    b.MouseEnter:Connect(function() pcall(function()
        tween(b, TweenInfo.new(0.15), {BackgroundColor3 = C.hover})
        stroke(b, col, 1)
    end) end)
    b.MouseLeave:Connect(function() pcall(function()
        tween(b, TweenInfo.new(0.15), {BackgroundColor3 = C.card2})
    end) end)
    b.MouseButton1Click:Connect(function() pcall(cb) end)
    return b
end

local sizeBtn = mkHeaderBtn("◇", -100, C.accent, function()
    S.CompactUI = not S.CompactUI; saveCfg()
    if not S.Minimized then
        win.Size = S.CompactUI and UDim2.new(0, COMP_W, 0, COMP_H) or UDim2.new(0, WIN_W, 0, WIN_H)
    end
end)

local minBtn = mkHeaderBtn("−", -68, C.cyan, function() setMinimized(not S.Minimized) end)
local closeBtn = mkHeaderBtn("✕", -36, C.red, function() saveCfg(); gui:Destroy() end)
closeBtn.BackgroundColor3 = C.red
tween(closeBtn, TweenInfo.new(0.01), {BackgroundColor3 = C.red})

local progBg = mk("Frame", { Size = UDim2.new(1, -20, 0, 4), Position = UDim2.new(0, 10, 0, 60),
    BackgroundColor3 = C.bgDeep, BorderSizePixel = 0, ZIndex = 3 }, header)
round(progBg, 2)
progressBar = mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.green,
    BorderSizePixel = 0, ZIndex = 4 }, progBg)
round(progressBar, 2)
gradTri(progressBar, C.green, C.cyan, C.accent, 0)

local TAB_COUNT = 6
local tabBar = mk("Frame", { Size = UDim2.new(1, -20, 0, 40), Position = UDim2.new(0, 10, 0, 72),
    BackgroundColor3 = C.bgDeep, BorderSizePixel = 0, ZIndex = 2 }, win)
round(tabBar, 12); stroke(tabBar, C.border, 1, 0.4)
pad(tabBar, 4)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 3), VerticalAlignment = Enum.VerticalAlignment.Center }, tabBar)

local tabFrames, tabButtons = {}, {}
-- contentHost ниже: под табами и над AI-виджетом (высота 44)
local contentHost = mk("Frame", { Size = UDim2.new(1, -20, 1, -172), Position = UDim2.new(0, 10, 0, 120),
    BackgroundTransparency = 1, ZIndex = 2 }, win)

local function makeScroll()
    local sf = mk("ScrollingFrame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        BorderSizePixel = 0, CanvasSize = UDim2.new(0,0,0,0), ScrollBarThickness = 3,
        ScrollBarImageColor3 = C.accent, ScrollBarImageTransparency = 0.3,
        ZIndex = 2, Visible = false }, contentHost)
    pcall(function() sf.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, sf)
    return sf
end

local function switchTab(name)
    S.ActiveTab = name
    for k,f in pairs(tabFrames) do
        if k == name then f.Visible = true else f.Visible = false end
    end
    for k,b in pairs(tabButtons) do
        pcall(function()
            if k==name then
                tween(b, TweenInfo.new(0.2), {BackgroundColor3 = C.accent})
                tween(b, TweenInfo.new(0.2), {TextColor3 = Color3.new(1,1,1)})
            else
                tween(b, TweenInfo.new(0.2), {BackgroundColor3 = C.card2})
                tween(b, TweenInfo.new(0.2), {TextColor3 = C.text2})
            end
        end)
    end
end

local function addTab(name, label, icon)
    local btn = mk("TextButton", { Size = UDim2.new(1/TAB_COUNT, -3, 1, 0),
        BackgroundColor3 = C.card2, BorderSizePixel = 0,
        Text = (icon or "").." "..label, TextColor3 = C.text2,
        Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false,
        Active = true, ZIndex = 3 }, tabBar)
    round(btn, 8)
    btn.MouseEnter:Connect(function() pcall(function()
        if S.ActiveTab ~= name then tween(btn, TweenInfo.new(0.15), {BackgroundColor3 = C.hover}) end
    end) end)
    btn.MouseLeave:Connect(function() pcall(function()
        if S.ActiveTab ~= name then tween(btn, TweenInfo.new(0.15), {BackgroundColor3 = C.card2}) end
    end) end)
    btn.MouseButton1Click:Connect(function() switchTab(name) end)
    tabButtons[name] = btn
    local sf = makeScroll(); tabFrames[name] = sf
    return sf
end

local tabFarm = addTab("farm", "Фарм", "🏠")
local tabPhys = addTab("phys", "Физ", "🏋")
local tabEggs = addTab("eggs", "Яйца", "🥚")
local tabAI = addTab("ai", "AI", "🤖")
local tabDiag = addTab("diag", "Диаг", "🔧")
local tabLog = addTab("log", "Лог", "📜")

local function setMinimized(v)
    S.Minimized = v
    if v then
        tween(win, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
            {Size = UDim2.new(0, COLL_W, 0, COLL_H)})
        contentHost.Visible = false; tabBar.Visible = false
        logoF.Visible = false; titleL.Visible = false; verBadge.Visible = false
        headerSub.Visible = false; progBg.Visible = false
        statusL.Visible = true; minBtn.Text = "+"
    else
        tween(win, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
            {Size = S.CompactUI and UDim2.new(0, COMP_W, 0, COMP_H) or UDim2.new(0, WIN_W, 0, WIN_H)})
        contentHost.Visible = true; tabBar.Visible = true
        logoF.Visible = true; titleL.Visible = true; verBadge.Visible = true
        headerSub.Visible = true; progBg.Visible = true
        statusL.Visible = false; minBtn.Text = "−"
    end
end

do
    local drag, ds, sp = false, nil, nil
    header.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=true; ds=i.Position; sp=win.Position end
    end)
    UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end end)
    UIS.InputChanged:Connect(function(i)
        if drag and i.UserInputType==Enum.UserInputType.MouseMovement then
            local d = i.Position - ds
            win.Position = UDim2.new(sp.X.Scale, sp.X.Offset+d.X, sp.Y.Scale, sp.Y.Offset+d.Y)
        end
    end)
end

-- ═══════════════════════════════════════════════════════════
-- AI WIDGET (живой совет внизу окна)
-- ═══════════════════════════════════════════════════════════
local aiWidget = mk("Frame", { Size = UDim2.new(1, -20, 0, 52), Position = UDim2.new(0, 10, 1, -60),
    BackgroundColor3 = C.bgDeep, BorderSizePixel = 0, ZIndex = 5 }, win)
round(aiWidget, 10); stroke(aiWidget, C.cyan, 1, 0.5)

local aiGlow = mk("Frame", { Size = UDim2.new(0, 3, 0, 36), Position = UDim2.new(0, 8, 0.5, -18),
    BackgroundColor3 = C.cyan, BorderSizePixel = 0, ZIndex = 6 }, aiWidget)
round(aiGlow, 2); grad(aiGlow, C.cyan, C.accent, 90)

local aiIcon = mk("TextLabel", { Size = UDim2.new(0, 30, 0, 30), Position = UDim2.new(0, 16, 0.5, -15),
    BackgroundColor3 = C.card2, BorderSizePixel = 0, Text = "🤖",
    TextColor3 = C.cyan, Font = Enum.Font.GothamBlack, TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 6 }, aiWidget)
round(aiIcon, 8); stroke(aiIcon, C.cyan, 1, 0.5)

local aiText = mk("TextLabel", { Size = UDim2.new(1, -130, 0, 20), Position = UDim2.new(0, 52, 0, 6),
    BackgroundTransparency = 1, Text = "Анализирую...",
    TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6 }, aiWidget)
local aiSub = mk("TextLabel", { Size = UDim2.new(1, -130, 0, 14), Position = UDim2.new(0, 52, 0, 28),
    BackgroundTransparency = 1, Text = "",
    TextColor3 = C.dim, Font = Enum.Font.GothamMedium, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6 }, aiWidget)

local aiBtn = mk("TextButton", { Size = UDim2.new(0, 60, 0, 28), Position = UDim2.new(1, -68, 0.5, -14),
    BackgroundColor3 = C.accent, BorderSizePixel = 0, Text = "Совет",
    TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 10,
    AutoButtonColor = false, Active = true, ZIndex = 6 }, aiWidget)
round(aiBtn, 8)
aiBtn.MouseButton1Click:Connect(function() pcall(function() switchTab("ai") end) end)

local function aiUpdateWidget()
    local a = AI.getAdvice()
    if not a then return end
    S.AI.lastAdvice = a
    S.AI.lastAdviceTime = tick()
    pcall(function()
        aiText.Text = (a.icon or "🤖").."  "..(a.text or "")
        aiText.TextColor3 = a.color or C.text
        aiSub.Text = a.action or ""
        aiSub.TextColor3 = C.dim
        tween(aiGlow, TweenInfo.new(0.15), {BackgroundColor3 = a.color or C.cyan})
        stroke(aiIcon, a.color or C.cyan, 1, 0.5)
        aiIcon.Text = a.icon or "🤖"
    end)
end

-- периодическое обновление виджета
task.spawn(function()
    while win.Parent do
        task.wait(2)
        pcall(aiUpdateWidget)
    end
end)

-- глобальная ссылка для уведомлений
_G._kaisarNotify = function(text, color) pcall(function() notify(text, color) end) end

-- ═══════════════════════════════════════════════════════════
-- UI primitives
-- ═══════════════════════════════════════════════════════════
local SEC_H, TOG_H, SLD_H, BTN_H = 28, 42, 54, 38

local function section(parent, txt, icon, order, accentColor)
    local f = mk("Frame", { Size = UDim2.new(1,0,0,SEC_H), BackgroundColor3 = C.card2,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 3 }, parent)
    round(f, 10); stroke(f, C.border2, 1, 0.5)
    local bar = mk("Frame", { Size = UDim2.new(0, 4, 0, 16), Position = UDim2.new(0, 10, 0.5, -8),
        BackgroundColor3 = accentColor or C.accent, BorderSizePixel = 0, ZIndex = 4 }, f)
    round(bar, 2)
    grad(bar, accentColor or C.accent, C.cyan, 90)
    mk("TextLabel", { Size = UDim2.new(1, -28, 1, 0), Position = UDim2.new(0, 24, 0, 0),
        BackgroundTransparency = 1, Text = (icon and icon.."  " or "")..txt,
        TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 }, f)
end

local function toggle(parent, label, init, cb, order)
    local card = mk("Frame", { Size = UDim2.new(1,0,0,TOG_H), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 3 }, parent)
    round(card, 10); stroke(card, C.border, 1, 0.3)
    local lbl = mk("TextLabel", { Size = UDim2.new(1,-80,1,0), Position = UDim2.new(0, 16, 0, 0),
        BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 }, card)
    local track = mk("Frame", { Size = UDim2.new(0, 44, 0, 24), Position = UDim2.new(1,-56,0.5,-12),
        BackgroundColor3 = C.bgDeep, BorderSizePixel = 0, ZIndex = 4 }, card)
    round(track, 12); local trSt = stroke(track, C.border2, 1, 0.4)
    local knob = mk("Frame", { Size = UDim2.new(0, 18, 0, 18), Position = UDim2.new(0, 3, 0.5, -9),
        BackgroundColor3 = C.dim, BorderSizePixel = 0, ZIndex = 5 }, track)
    round(knob, 9)
    local click = mk("TextButton", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1,
        Text = "", Active = true, ZIndex = 6 }, card)
    local st = { Value = init or false }
    local function render()
        if st.Value then
            tween(track, TweenInfo.new(0.18, Enum.EasingStyle.Quart), {BackgroundColor3 = C.green})
            tween(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quart), {Position = UDim2.new(1,-21,0.5,-9), BackgroundColor3 = Color3.new(1,1,1)})
            pcall(function() tween(trSt, TweenInfo.new(0.18), {Color = C.green}) end)
            if lbl then pcall(function() tween(lbl, TweenInfo.new(0.18), {TextColor3 = Color3.new(1,1,1)}) end) end
        else
            tween(track, TweenInfo.new(0.18, Enum.EasingStyle.Quart), {BackgroundColor3 = C.bgDeep})
            tween(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quart), {Position = UDim2.new(0,3,0.5,-9), BackgroundColor3 = C.dim})
            pcall(function() tween(trSt, TweenInfo.new(0.18), {Color = C.border2}) end)
            if lbl then pcall(function() tween(lbl, TweenInfo.new(0.18), {TextColor3 = C.text}) end) end
        end
    end
    st.Set = function(v, fire) st.Value = v and true or false; render(); if fire~=false then pcall(cb, st.Value) end end
    render()
    click.MouseButton1Click:Connect(function() st.Set(not st.Value) end)
    return st
end

local function slider(parent, label, minv, maxv, def, cb, order, decimals)
    decimals = decimals or 0
    local card = mk("Frame", { Size = UDim2.new(1,0,0,SLD_H), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 3 }, parent)
    round(card, 10); stroke(card, C.border, 1, 0.3)
    mk("TextLabel", { Size = UDim2.new(1,-100,0,16), Position = UDim2.new(0, 16, 0, 6),
        BackgroundTransparency = 1, Text = label, TextColor3 = C.text2,
        Font = Enum.Font.GothamSemibold, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 }, card)
    local vlbl = mk("TextLabel", { Size = UDim2.new(0, 80, 0, 16), Position = UDim2.new(1,-96,0,6),
        BackgroundTransparency = 1, Text = "", TextColor3 = C.cyan,
        Font = Enum.Font.GothamBlack, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 4 }, card)
    local track = mk("Frame", { Size = UDim2.new(1,-32,0,6), Position = UDim2.new(0, 16, 0, 34),
        BackgroundColor3 = C.bgDeep, BorderSizePixel = 0, ZIndex = 4 }, card)
    round(track, 3)
    local fill = mk("Frame", { Size = UDim2.new(0,0,1,0), BackgroundColor3 = C.accent,
        BorderSizePixel = 0, ZIndex = 5 }, track)
    round(fill, 3); grad(fill, C.accent, C.cyan, 0)
    local knob = mk("Frame", { Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new(0,-7,0.5,-7),
        BackgroundColor3 = Color3.new(1,1,1), BorderSizePixel = 0, ZIndex = 6 }, track)
    round(knob, 7)
    local kSt = Instance.new("UIStroke", knob); kSt.Color = C.accent; kSt.Thickness = 2
    local db = mk("TextButton", { Size = UDim2.new(1,20,1,24), Position = UDim2.new(0,-10,0,-9),
        BackgroundTransparency = 1, Text = "", Active = true, ZIndex = 7 }, track)
    local st = { Value = def }
    local function fmt(v) if decimals==0 then return tostring(math.floor(v)) else return string.format("%."..decimals.."f", v) end end
    local function setX(x, fire)
        local pct = math.clamp((x-track.AbsolutePosition.X)/math.max(track.AbsoluteSize.X,1), 0, 1)
        local val = minv + (maxv-minv)*pct
        st.Value = val
        fill.Size = UDim2.new(pct,0,1,0); knob.Position = UDim2.new(pct,-7,0.5,-7)
        vlbl.Text = fmt(val); if fire~=false then pcall(cb, val) end
    end
    local function setV(v, fire)
        v = math.clamp(v or def, minv, maxv)
        local pct = (v-minv)/(maxv-minv)
        st.Value = v; fill.Size = UDim2.new(pct,0,1,0); knob.Position = UDim2.new(pct,-7,0.5,-7)
        vlbl.Text = fmt(v); if fire~=false then pcall(cb, v) end
    end
    st.Set = setV; setV(def, false)
    local dg = false
    db.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then dg=true; setX(i.Position.X) end end)
    UIS.InputChanged:Connect(function(i) if dg and i.UserInputType==Enum.UserInputType.MouseMovement then setX(i.Position.X) end end)
    UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then dg=false end end)
    return st
end

local function button(parent, label, color, cb, order, height)
    local b = mk("TextButton", { Size = UDim2.new(1,0,0,height or BTN_H), BackgroundColor3 = C.card2,
        BorderSizePixel = 0, Text = label, TextColor3 = C.text,
        Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false,
        Active = true, LayoutOrder = order or 0, ZIndex = 3 }, parent)
    round(b, 10); stroke(b, C.border, 1, 0.3)
    if color then
        b.BackgroundColor3 = color
        b.BackgroundTransparency = 0.85
        b.TextColor3 = Color3.new(1,1,1)
        local g = mk("Frame", { Size = UDim2.new(1,0,1,0), BackgroundColor3 = color,
            BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 2 }, b)
        round(g, 10); grad(g, color, C.accent2, 0)
    end
    b.MouseEnter:Connect(function() pcall(function()
        tween(b, TweenInfo.new(0.15), {BackgroundTransparency = color and 0.7 or 0, BackgroundColor3 = color or C.hover})
    end) end)
    b.MouseLeave:Connect(function() pcall(function()
        tween(b, TweenInfo.new(0.15), {BackgroundTransparency = color and 0.85 or 0, BackgroundColor3 = color or C.card2})
    end) end)
    b.MouseButton1Click:Connect(function() pcall(cb) end)
    return b
end

local function textbox(parent, ph, init, cb, order, height)
    local card = mk("Frame", { Size = UDim2.new(1,0,0,height or 36), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 3 }, parent)
    round(card, 10); stroke(card, C.border, 1, 0.3)
    local tb = mk("TextBox", { Size = UDim2.new(1,-20,1,-8), Position = UDim2.new(0,12,0,4),
        BackgroundTransparency = 1, Text = init or "", PlaceholderText = ph or "",
        PlaceholderColor3 = C.dim, TextColor3 = C.text,
        Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false, ZIndex = 4 }, card)
    tb.FocusLost:Connect(function() pcall(cb, tb.Text) end)
    return tb
end

local function label(parent, text, color, order, height)
    local l = mk("TextLabel", { Size = UDim2.new(1,0,0,height or 22), BackgroundColor3 = C.card2,
        BorderSizePixel = 0, Text = text, TextColor3 = color or C.text2,
        Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true, LayoutOrder = order or 0, ZIndex = 3 }, parent)
    round(l, 8); stroke(l, C.border, 1, 0.5); pad(l, 10)
    return l
end

local function badge(parent, text, color, order)
    local l = mk("TextLabel", { Size = UDim2.new(1,0,0,26), BackgroundColor3 = C.bgDeep,
        BorderSizePixel = 0, Text = text, TextColor3 = color or C.cyan,
        Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center,
        LayoutOrder = order or 0, ZIndex = 3 }, parent)
    round(l, 8); stroke(l, color or C.cyan, 1, 0.5); pad(l, 6)
    return l
end

local nHost = mk("Frame", { Size = UDim2.new(0, 280, 0, 100), Position = UDim2.new(1, -300, 0, 80),
    BackgroundTransparency = 1, ZIndex = 20 }, gui)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, nHost)

function notify(text, color)
    local c = mk("Frame", { Size = UDim2.new(1,0,0,36), Position = UDim2.new(1,320,0,0),
        BackgroundColor3 = C.card, BorderSizePixel = 0, ZIndex = 21 }, nHost)
    round(c, 10); stroke(c, color or C.accent, 1, 0.2)
    local bar = mk("Frame", { Size = UDim2.new(0, 3, 0, 24), Position = UDim2.new(0, 8, 0.5, -12),
        BackgroundColor3 = color or C.accent, BorderSizePixel = 0, ZIndex = 22 }, c)
    round(bar, 2); grad(bar, color or C.accent, C.cyan, 90)
    mk("TextLabel", { Size = UDim2.new(1,-26,1,0), Position = UDim2.new(0, 20, 0, 0),
        BackgroundTransparency = 1, Text = text, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, ZIndex = 22 }, c)
    tween(c, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        {Position = UDim2.new(0,0,0,0)})
    task.delay(3, function()
        if c and c.Parent then
            tween(c, TweenInfo.new(0.25), {Position = UDim2.new(1,320,0,0), BackgroundTransparency = 1})
            task.wait(0.25); if c then c:Destroy() end
        end
    end)
end

local logLbl, logLines = {}, {}
local logFilter = "all"
local function addLog(html, plain, tag)
    table.insert(logLines, 1, {html=html, plain=plain or html, tag=tag or "info"})
    if #logLines > 80 then table.remove(logLines) end
    if logLbl then
        pcall(function()
            local arr, shown = {}, 0
            for i=1,#logLines do
                if logFilter=="all" or logLines[i].tag==logFilter then
                    table.insert(arr, logLines[i].html); shown=shown+1
                    if shown>=40 then break end
                end
            end
            logLbl.Text = table.concat(arr, "\n")
        end)
    end
end
function log(msg, color, tag)
    local col = color and color:ToHex() or "E6E6EC"
    addLog(('<font color="#%s">%s</font>'):format(col, tostring(msg)), tostring(msg), tag or "info")
    print("[Kaisar] "..tostring(msg))
end
local function setSub(t) if headerSub then pcall(function() headerSub.Text=t end) end end
function updProgBar()
    if not progressBar then return end
    local total=#S.Items; local taken=0
    for _,e in ipairs(S.Items) do if S.Progress[e.name] then taken=taken+1 end end
    local pct = total>0 and (taken/total) or 0
    pcall(function() progressBar.Size=UDim2.new(pct,0,1,0) end)
end

local refs = {}
local renderList, renderEggTracker, renderAIAnalysis

-- ═════════════ FARM TAB ═════════════
local ord = 1
section(tabFarm, "Спавн", "🏠", ord); ord = ord + 1
local spawnL = badge(tabFarm, "📍 Спавн: не задан", C.dim, ord); ord = ord + 1
local function updSpawnL()
    if S.SpawnPos then
        spawnL.Text = ("📍 %.0f, %.0f, %.0f"):format(S.SpawnPos.X, S.SpawnPos.Y, S.SpawnPos.Z)
        spawnL.TextColor3 = C.green; stroke(spawnL, C.green, 1, 0.5)
    else
        spawnL.Text = "📍 Спавн: не задан"; spawnL.TextColor3 = C.dim; stroke(spawnL, C.dim, 1, 0.5)
    end
end
updSpawnL()

local spawnRow = mk("Frame", { Size = UDim2.new(1,0,0,38), BackgroundTransparency = 1,
    LayoutOrder = ord, ZIndex = 3 }, tabFarm)
ord = ord + 1
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Center }, spawnRow)

local function mkInlineBtn(parent, text, col, cb)
    local b = mk("TextButton", { Size = UDim2.new(1/3, -4, 1, 0), BackgroundColor3 = col,
        BackgroundTransparency = 0.85, BorderSizePixel = 0, Text = text,
        TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 11,
        AutoButtonColor = false, Active = true, ZIndex = 4 }, parent)
    round(b, 8); stroke(b, col, 1, 0.3)
    b.MouseButton1Click:Connect(function() pcall(cb) end)
    return b
end

mkInlineBtn(spawnRow, "📍 Запомнить", C.accent2, function()
    if rememberSpawn() then updSpawnL(); notify("Спавн запомнен", C.green) end
end)
mkInlineBtn(spawnRow, "🎯 Авто", C.accent, function()
    if autoSpawn() then updSpawnL(); notify("Авто-спавн", C.green) end
end)
mkInlineBtn(spawnRow, "↩ На спавн", C.cyan, function()
    if returnSpawnInst() then notify("На спавне", C.cyan) else notify("Спавн не задан", C.gold) end
end)

section(tabFarm, "Движение", "⚡", ord, C.gold); ord = ord + 1
refs.speedToggle = toggle(tabFarm, "Speedhack", S.Speed.on, function(on) setSpeed(on, refs.speedSlider.Value); saveCfg() end, ord); ord = ord + 1
refs.speedSlider = slider(tabFarm, "WalkSpeed", 16, 10000, S.Speed.val, function(v)
    S.Speed.val=v; if S.Speed.on then setSpeed(true,v) end; saveCfg()
end, ord); ord = ord + 1
refs.jumpToggle = toggle(tabFarm, "Jumphack", S.Jump.on, function(on) setJump(on, refs.jumpSlider.Value); saveCfg() end, ord); ord = ord + 1
refs.jumpSlider = slider(tabFarm, "JumpPower", 50, 10000, S.Jump.val, function(v)
    S.Jump.val=v; if S.Jump.on then setJump(true,v) end; saveCfg()
end, ord); ord = ord + 1
refs.flyToggle = toggle(tabFarm, "Fly", S.Fly.on, function(on) setFly(on); saveCfg() end, ord); ord = ord + 1
refs.noclipToggle = toggle(tabFarm, "Noclip", S.Noclip.on, function(on) setNoclip(on); saveCfg() end, ord); ord = ord + 1

section(tabFarm, "TP", "🚀", ord, C.cyan); ord = ord + 1
local tpBtnRow = mk("Frame", { Size = UDim2.new(1,0,0,34), BackgroundTransparency = 1,
    LayoutOrder = ord, ZIndex = 3 }, tabFarm)
ord = ord + 1
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 4), VerticalAlignment = Enum.VerticalAlignment.Center }, tpBtnRow)
local tpModeBtns = {}
local function setTpMode(m)
    S.TPMode = m; saveCfg()
    for k,b in pairs(tpModeBtns) do
        pcall(function()
            if k==m then tween(b, TweenInfo.new(0.15), {BackgroundColor3 = C.accent, TextColor3 = Color3.new(1,1,1)})
            else tween(b, TweenInfo.new(0.15), {BackgroundColor3 = C.card2, TextColor3 = C.text2}) end
        end)
    end
end
for _, m in ipairs({"instant","moveto","tween"}) do
    local btn = mk("TextButton", { Size = UDim2.new(1/3, -3, 1, 0), BackgroundColor3 = C.card2,
        BorderSizePixel = 0, Text = m, TextColor3 = C.text2,
        Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false, Active = true, ZIndex = 4 }, tpBtnRow)
    round(btn, 7)
    btn.MouseButton1Click:Connect(function() setTpMode(m) end)
    tpModeBtns[m] = btn
end
setTpMode(S.TPMode)

refs.tpFallbackToggle = toggle(tabFarm, "TP Fallback", S.TPFallback, function(on)
    S.TPFallback = on; saveCfg()
end, ord); ord = ord + 1

section(tabFarm, "Сканер", "🔍", ord, C.neon); ord = ord + 1
local eggModeRow = mk("Frame", { Size = UDim2.new(1,0,0,34), BackgroundColor3 = C.bgDeep,
    BorderSizePixel = 0, LayoutOrder = ord, ZIndex = 3 }, tabFarm)
round(eggModeRow, 10); pad(eggModeRow, 4)
ord = ord + 1
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 3), VerticalAlignment = Enum.VerticalAlignment.Center }, eggModeRow)
local eggModeBtns = {}
local function setEggMode(m)
    S.EggMode = m; saveCfg()
    for k,b in pairs(eggModeBtns) do
        pcall(function()
            if k==m then tween(b, TweenInfo.new(0.2), {BackgroundColor3 = C.accent, TextColor3 = Color3.new(1,1,1)})
            else tween(b, TweenInfo.new(0.2), {BackgroundColor3 = C.card2, TextColor3 = C.text2}) end
        end)
    end
end
for _, mode in ipairs({"auto", "strict", "contains", "custom"}) do
    local btn = mk("TextButton", { Size = UDim2.new(1/4, -3, 1, 0), BackgroundColor3 = C.card2,
        BorderSizePixel = 0, Text = mode, TextColor3 = C.text2,
        Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false, Active = true, ZIndex = 4 }, eggModeRow)
    round(btn, 7)
    btn.MouseButton1Click:Connect(function() setEggMode(mode) end)
    eggModeBtns[mode] = btn
end
setEggMode(S.EggMode)

refs.keywordsBox = textbox(tabFarm, "Ключи: egg,яйц", table.concat(S.EggKeywords, ","), function(t)
    local list = {}
    for kw in string.gmatch(t or "", "([^,%s]+)") do table.insert(list, string.lower(kw)) end
    if #list > 0 then S.EggKeywords = list; saveCfg(); notify(("Ключей: %d"):format(#list), C.green) end
end, ord); ord = ord + 1

local modeRow = mk("Frame", { Size = UDim2.new(1,0,0,34), BackgroundColor3 = C.bgDeep,
    BorderSizePixel = 0, LayoutOrder = ord, ZIndex = 3 }, tabFarm)
round(modeRow, 10); pad(modeRow, 4)
ord = ord + 1
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 3), VerticalAlignment = Enum.VerticalAlignment.Center }, modeRow)
local modeBtns = {}
local function setMode(m)
    S.ScanMode = m; saveCfg()
    for k,b in pairs(modeBtns) do
        pcall(function()
            if k==m then tween(b, TweenInfo.new(0.2), {BackgroundColor3 = C.accent, TextColor3 = Color3.new(1,1,1)})
            else tween(b, TweenInfo.new(0.2), {BackgroundColor3 = C.card2, TextColor3 = C.text2}) end
        end)
    end
end
for _, mode in ipairs({"eggs", "items", "all"}) do
    local btn = mk("TextButton", { Size = UDim2.new(1/3, -3, 1, 0), BackgroundColor3 = C.card2,
        BorderSizePixel = 0, Text = mode, TextColor3 = C.text2,
        Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false, Active = true, ZIndex = 4 }, modeRow)
    round(btn, 7)
    btn.MouseButton1Click:Connect(function() setMode(mode) end)
    modeBtns[mode] = btn
end
setMode(S.ScanMode)

scanLabel = badge(tabFarm, "Предметов: 0", C.dim, ord); ord = ord + 1
locLabel = badge(tabFarm, "Локация: —", C.dim, ord); ord = ord + 1
clusterLabel = badge(tabFarm, "Кластеров: 0", C.dim, ord); ord = ord + 1
statLabel = label(tabFarm, "Стат: —", C.dim, ord, 48); ord = ord + 1
refs.searchQuery = ""
refs.searchBox = textbox(tabFarm, "🔎 Поиск", "", function(t) refs.searchQuery = t or ""; renderList() end, ord); ord = ord + 1
refs.scanRangeSlider = slider(tabFarm, "Радиус скана (м)", 100, 5000, S.ScanRange, function(v) S.ScanRange=v; saveCfg() end, ord); ord = ord + 1
refs.clusterSlider = slider(tabFarm, "Радиус кластера (м)", 5, 200, S.ClusterRadius, function(v) S.ClusterRadius = v; saveCfg() end, ord); ord = ord + 1
refs.grabSlider = slider(tabFarm, "Таймаут захвата (с)", 1, 8, S.GrabTimeout, function(v) S.GrabTimeout=v; saveCfg() end, ord); ord = ord + 1
refs.locToggle = toggle(tabFarm, "Только текущая локация", S.LocationOnly, function(on) S.LocationOnly=on; saveCfg() end, ord); ord = ord + 1
refs.filterNewToggle = toggle(tabFarm, "Только не взятые", S.FilterOnlyNew, function(on) S.FilterOnlyNew=on; saveCfg() end, ord); ord = ord + 1
refs.hlToggle = toggle(tabFarm, "Highlight", S.HighlightOn, function(on) S.HighlightOn=on; saveCfg(); applyVis() end, ord); ord = ord + 1
refs.espToggle = toggle(tabFarm, "ESP", S.ESPOn, function(on) S.ESPOn=on; saveCfg(); applyVis() end, ord); ord = ord + 1

renderList = function()
    for _,c in ipairs(listScroll:GetChildren()) do
        if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end
    end
    local q = string.lower(refs.searchQuery or "")
    local shown = 0
    for i,e in ipairs(S.Items) do
        if q=="" or string.find(string.lower(e.name), q, 1, true) then
            shown = shown + 1
            if shown > 60 then break end
            local row = mk("Frame", { Size = UDim2.new(1,0,0,28), BackgroundColor3 = C.card2,
                BorderSizePixel = 0, ZIndex = 4 }, listScroll)
            round(row, 8); stroke(row, C.border, 1, 0.5)
            local kc = e.kind=="egg" and C.gold or (e.kind=="tool" and C.cyan or C.dim)
            mk("TextLabel", { Size = UDim2.new(0, 52, 1, 0), Position = UDim2.new(0,6,0,0),
                BackgroundTransparency = 1, Text = "["..e.kind.."]", TextColor3 = kc,
                Font = Enum.Font.GothamBold, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5 }, row)
            mk("TextLabel", { Size = UDim2.new(0.42, 0, 1, 0), Position = UDim2.new(0,58,0,0),
                BackgroundTransparency = 1, Text = e.name, TextColor3 = S.Progress[e.name] and C.green or C.text,
                Font = Enum.Font.GothamSemibold, TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 5 }, row)
            mk("TextLabel", { Size = UDim2.new(0,50,1,0), Position = UDim2.new(1,-164,0,0),
                BackgroundTransparency = 1, Text = ("%.0fm"):format(e.dist),
                TextColor3 = e.dist<100 and C.green or C.gold,
                Font = Enum.Font.GothamBold, TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5 }, row)
            local tpBtn = mk("TextButton", { Size = UDim2.new(0, 48, 0, 22), Position = UDim2.new(1,-110,0.5,-11),
                BackgroundColor3 = C.cyan, BorderSizePixel = 0, Text = "TP",
                TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 10,
                AutoButtonColor = false, Active = true, ZIndex = 5 }, row)
            round(tpBtn, 6)
            tpBtn.MouseButton1Click:Connect(function()
                if not e.obj or not e.obj.Parent then notify("Уже собрано", C.gold); return end
                task.spawn(function()
                    local okTp, method = tpTo(e.pos + Vector3.new(0,2,0))
                    log(("TP %s → %s"):format(okTp and "ok" or "fail", tostring(method)),
                        okTp and C.green or C.red, okTp and "tp" or "fail")
                end)
            end)
            local goBtn = mk("TextButton", { Size = UDim2.new(0, 56, 0, 22), Position = UDim2.new(1,-58,0.5,-11),
                BackgroundColor3 = C.accent, BorderSizePixel = 0, Text = "Взять",
                TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 10,
                AutoButtonColor = false, Active = true, ZIndex = 5 }, row)
            round(goBtn, 6)
            goBtn.MouseButton1Click:Connect(function()
                if not e.obj or not e.obj.Parent then notify("Уже собрано", C.gold); return end
                task.spawn(function() stealOne(e) end)
            end)
        end
    end
end

button(tabFarm, "🔍  Сканировать", C.accent, function()
    local ok2, e = pcall(scanAll)
    if not ok2 then
        log("SCAN ERROR: "..tostring(e), C.red, "fail")
        notify("Ошибка скана", C.red)
        return
    end
    applyVis()
    scanLabel.Text = ("📦 Предметов: %d"):format(#S.Items)
    scanLabel.TextColor3 = #S.Items>0 and C.green or C.gold
    locLabel.Text = ("📍 "..(S.CurrentLocation or "—"))
    clusterLabel.Text = ("🎯 Кластеров: %d"):format(#S.Clusters)
    statLabel.Text = ("Всего: %d · egg:%d · tool:%d · prompt:%d · click:%d\nНайдено: %d · %.2fs %s"):format(
        S.ScanStats.lastObjects, S.ScanStats.lastEggs, S.ScanStats.lastTools,
        S.ScanStats.lastPrompts, S.ScanStats.lastClicks,
        S.ScanStats.lastFound, S.ScanStats.lastTime,
        S.ScanStats.lastError ~= "" and ("· "..S.ScanStats.lastError) or "")
    statLabel.TextColor3 = S.ScanStats.lastFound > 0 and C.green or C.red
    renderList(); updProgBar()
    notify(("Найдено: %d · Кластеров: %d"):format(#S.Items, #S.Clusters),
        #S.Items > 0 and C.green or C.gold)
end, ord); ord = ord + 1

listScroll = mk("ScrollingFrame", { Size = UDim2.new(1,0,0,200), BackgroundColor3 = C.bgDeep,
    BorderSizePixel = 0, CanvasSize = UDim2.new(0,0,0,0), ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.accent, LayoutOrder = ord, ZIndex = 3 }, tabFarm)
round(listScroll, 10); stroke(listScroll, C.border, 1, 0.5); pad(listScroll, 6)
pcall(function() listScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, listScroll)
ord = ord + 1

section(tabFarm, "Возвраты", "↩", ord, C.cyan); ord = ord + 1
refs.returnBetweenToggle = toggle(tabFarm, "Между кластерами", S.ReturnBetweenClusters, function(on) S.ReturnBetweenClusters=on; saveCfg() end, ord); ord = ord + 1
refs.returnEachToggle = toggle(tabFarm, "Между предметами", S.ReturnEach, function(on) S.ReturnEach=on; saveCfg() end, ord); ord = ord + 1
refs.returnEndToggle = toggle(tabFarm, "В конце пачки", S.ReturnEnd, function(on) S.ReturnEnd=on; saveCfg() end, ord); ord = ord + 1
refs.repeatToggle = toggle(tabFarm, "Авто-повтор", S.AutoRepeat, function(on) S.AutoRepeat=on; saveCfg() end, ord); ord = ord + 1
refs.tspToggle = toggle(tabFarm, "TSP-маршрут", S.TSP, function(on) S.TSP=on; saveCfg() end, ord); ord = ord + 1
refs.postReturnSlider = slider(tabFarm, "Пауза после возврата (с)", 0, 10, S.PostReturnDelay, function(v) S.PostReturnDelay=v; saveCfg() end, ord, 1); ord = ord + 1
refs.betweenSlider = slider(tabFarm, "Пауза между предметами (с)", 0, 3, S.BetweenItemsDelay, function(v) S.BetweenItemsDelay=v; saveCfg() end, ord, 2); ord = ord + 1

section(tabFarm, "Авто-скан", "🔄", ord, C.orange); ord = ord + 1
refs.autoscanToggle = toggle(tabFarm, "Авто-скан", S.AutoScanOn, function(on)
    S.AutoScanOn=on; if on then startAutoScan() else stopAutoScan() end; saveCfg()
end, ord); ord = ord + 1
refs.autoscanSlider = slider(tabFarm, "Интервал (с)", 5, 300, S.AutoScanInterval, function(v) S.AutoScanInterval=v; saveCfg() end, ord); ord = ord + 1
if S.AutoScanOn then task.delay(0.3, startAutoScan) end

section(tabFarm, "Запуск", "🚀", ord, C.green); ord = ord + 1
button(tabFarm, "🥚  СОБРАТЬ ВСЁ", C.green, function()
    if S.AutoThread then notify("Уже идёт", C.gold); return end
    if not S.SpawnPos then notify("Спавн не запомнен", C.gold); return end
    if #S.Items==0 then scanAll(); applyVis() end
    if #S.Items==0 then notify("Ничего. Жми Скан", C.gold); return end
    notify(("Собираю %d · %d кл."):format(#S.Items, #S.Clusters), C.green)
    stealAll()
end, ord, 50); ord = ord + 1
button(tabFarm, "⏹  СТОП", C.red, function()
    S.Auto=false
    if S.AutoThread then pcall(task.cancel, S.AutoThread); S.AutoThread=nil end
    setSub("остановлено"); notify("Стоп", C.red)
end, ord); ord = ord + 1

-- ═════════════ PHYS ═════════════
ord = 1
section(tabPhys, "Тело", "🏋", ord, C.orange); ord = ord + 1
refs.hipSlider = slider(tabPhys, "HipHeight", 0, 50, S.Phys.HipHeight, function(v)
    S.Phys.HipHeight=v; local h=getHum(); if h then pcall(function() h.HipHeight=v end) end; saveCfg()
end, ord, 1); ord = ord + 1
refs.scaleSlider = slider(tabPhys, "Scale (x100)", 50, 500, S.Phys.Scale*100, function(v)
    S.Phys.Scale=v/100
    local h=getHum(); if h then pcall(function()
        local s=S.Phys.Scale
        h.BodyDepthScale=s; h.BodyHeightScale=s; h.BodyWidthScale=s; h.BodyProportionScale=s; h.HeadScale=s
    end) end
    saveCfg()
end, ord); ord = ord + 1
refs.massSlider = slider(tabPhys, "Mass", 1, 200, S.Phys.Mass, function(v) S.Phys.Mass=v; saveCfg() end, ord); ord = ord + 1
section(tabPhys, "Здоровье", "❤", ord, C.red); ord = ord + 1
refs.applyHealthToggle = toggle(tabPhys, "Применять HP", S.Phys.ApplyHealth, function(on)
    S.Phys.ApplyHealth=on
    if not on then local h=getHum(); if h then pcall(function() h.MaxHealth=100; h.Health=100 end) end end
    saveCfg()
end, ord); ord = ord + 1
refs.maxHpSlider = slider(tabPhys, "MaxHealth", 1, 10000, S.Phys.MaxHealth, function(v)
    S.Phys.MaxHealth=v; local h=getHum(); if h then pcall(function() h.MaxHealth=v end) end; saveCfg()
end, ord); ord = ord + 1
refs.hpSlider = slider(tabPhys, "Health", 1, 10000, S.Phys.Health, function(v)
    S.Phys.Health=v; local h=getHum(); if h then pcall(function() h.Health=v end) end; saveCfg()
end, ord); ord = ord + 1
refs.godToggle = toggle(tabPhys, "Godmode", S.Phys.God, function(on)
    S.Phys.God=on; if on then startGod() else stopGod() end; saveCfg()
end, ord); ord = ord + 1
section(tabPhys, "Прыжок / Гравитация", "🦘", ord, C.cyan); ord = ord + 1
refs.infJumpToggle = toggle(tabPhys, "Бесконечный прыжок", S.Phys.InfJump, function(on)
    S.Phys.InfJump=on; if on then startInfJump() else stopInfJump() end; saveCfg()
end, ord); ord = ord + 1
refs.gravitySlider = slider(tabPhys, "Gravity", 0, 500, S.Phys.Gravity, function(v)
    S.Phys.Gravity=v; pcall(function() WS.Gravity=v end); saveCfg()
end, ord, 1); ord = ord + 1

-- ═════════════ EGGS ═════════════
ord = 1
section(tabEggs, "Анализ мира", "🧬", ord, C.neon); ord = ord + 1
local analysisLbl = label(tabEggs, "Не выполнен", C.dim, ord, 72); ord = ord + 1
button(tabEggs, "🌐  Сканировать ВСЁ", C.cyan, function()
    local ok2, a = pcall(globalScan)
    if not ok2 then
        analysisLbl.Text = "Ошибка: "..tostring(a):sub(1,80)
        analysisLbl.TextColor3 = C.red
        return
    end
    analysisLbl.Text = ("Имён: %d · Объектов: %d\n"):format(a.totalNames, a.totalObjs)..
        ("🥚 Яиц: %d\n🛠 Tool: %d · Prompt: %d · Click: %d"):format(
            a.nEggs, a.nTools, a.nPrompts, a.nClicks)
    analysisLbl.TextColor3 = a.nEggs > 0 and C.green or C.gold
    notify(("Анализ: %d яиц"):format(#a.eggsList), a.nEggs > 0 and C.green or C.gold)
    rebuildEggTracker(); renderEggTracker()
end, ord); ord = ord + 1

section(tabEggs, "Все яйца", "🥚", ord, C.gold); ord = ord + 1
label(tabEggs, "✓ взятые · • не взятые", C.dim, ord, 20); ord = ord + 1
local trackerScroll = mk("ScrollingFrame", { Size = UDim2.new(1,0,0,260), BackgroundColor3 = C.bgDeep,
    BorderSizePixel = 0, CanvasSize = UDim2.new(0,0,0,0), ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.accent, LayoutOrder = ord, ZIndex = 3 }, tabEggs)
round(trackerScroll, 10); stroke(trackerScroll, C.border, 1, 0.5); pad(trackerScroll, 6)
pcall(function() trackerScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, trackerScroll)
ord = ord + 1

renderEggTracker = function()
    for _,c in ipairs(trackerScroll:GetChildren()) do
        if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end
    end
    local entries = {}
    for name, info in pairs(S.AllEggsInWorld) do
        table.insert(entries, {name=name, count=info.count, taken=info.taken})
    end
    if #entries == 0 then
        local emptyRow = mk("Frame", { Size = UDim2.new(1,0,0,32), BackgroundColor3 = C.card2,
            BorderSizePixel = 0, ZIndex = 4 }, trackerScroll)
        round(emptyRow, 8)
        mk("TextLabel", { Size = UDim2.new(1,-20,1,0), Position = UDim2.new(0,12,0,0),
            BackgroundTransparency = 1, Text = "Пусто. Жми «Сканировать ВСЁ»",
            TextColor3 = C.dim, Font = Enum.Font.GothamMedium, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5 }, emptyRow)
        return
    end
    table.sort(entries, function(a,b)
        if a.taken ~= b.taken then return not a.taken end
        return a.name < b.name
    end)
    for i, e in ipairs(entries) do
        local row = mk("Frame", { Size = UDim2.new(1,0,0,26), BackgroundColor3 = C.card2,
            BorderSizePixel = 0, ZIndex = 4 }, trackerScroll)
        round(row, 8); stroke(row, e.taken and C.green or C.gold, 1, 0.6)
        mk("TextLabel", { Size = UDim2.new(0, 22, 1, 0), Position = UDim2.new(0, 6, 0, 0),
            BackgroundTransparency = 1, Text = e.taken and "✓" or "•",
            TextColor3 = e.taken and C.green or C.gold,
            Font = Enum.Font.GothamBlack, TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 5 }, row)
        mk("TextLabel", { Size = UDim2.new(0.45, 0, 1, 0), Position = UDim2.new(0, 30, 0, 0),
            BackgroundTransparency = 1, Text = e.name,
            TextColor3 = e.taken and C.green or C.gold,
            Font = Enum.Font.GothamSemibold, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 5 }, row)
        mk("TextLabel", { Size = UDim2.new(0, 44, 1, 0), Position = UDim2.new(1, -104, 0, 0),
            BackgroundTransparency = 1, Text = ("×%d"):format(e.count),
            TextColor3 = C.dim, Font = Enum.Font.GothamBold, TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 5 }, row)
        local tpBtn = mk("TextButton", { Size = UDim2.new(0, 50, 0, 20), Position = UDim2.new(1, -54, 0.5, -10),
            BackgroundColor3 = e.taken and C.dim or C.accent, BorderSizePixel = 0,
            Text = "TP", TextColor3 = Color3.new(1,1,1),
            Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false, Active = true, ZIndex = 5 }, row)
        round(tpBtn, 6)
        tpBtn.MouseButton1Click:Connect(function()
            local p, obj = resolvePos(e.name)
            if p then
                task.spawn(function()
                    local okTp, method = tpTo(p + Vector3.new(0,2,0))
                    notify(okTp and ("TP → "..e.name) or ("TP fail: "..tostring(method)),
                        okTp and C.green or C.red)
                end)
            else notify("Объект не найден", C.gold) end
        end)
    end
end
renderEggTracker()

section(tabEggs, "Свап в руке", "🤚", ord, C.pink); ord = ord + 1
label(tabEggs, "OFF по умолчанию", C.gold, ord, 20); ord = ord + 1
local heldLbl = badge(tabEggs, "В руке: —", C.dim, ord); ord = ord + 1
local function updHeld()
    local t = getHeldTool()
    if t then
        heldLbl.Text = ("🤚 "..t.Name)
        heldLbl.TextColor3 = C.green; stroke(heldLbl, C.green, 1, 0.5)
    else
        heldLbl.Text = "🤚 В руке: —"
        heldLbl.TextColor3 = C.dim; stroke(heldLbl, C.dim, 1, 0.5)
    end
end
updHeld()
task.spawn(function() while win.Parent do task.wait(0.8); pcall(updHeld) end end)

refs.swapToggle = toggle(tabEggs, "Свап ВКЛ", S.SwapEnabled, function(on)
    S.SwapEnabled = on; saveCfg()
    if on then notify("Свап ON — осторожно", C.gold) end
end, ord); ord = ord + 1
refs.swapRenameToggle = toggle(tabEggs, "Переименовывать", S.SwapRename, function(on) S.SwapRename=on; saveCfg() end, ord); ord = ord + 1
refs.swapVisualToggle = toggle(tabEggs, "Визуал Handle", S.SwapVisual, function(on) S.SwapVisual=on; saveCfg() end, ord); ord = ord + 1
refs.manualTargetBox = textbox(tabEggs, "Имя цели (egg99)", S.ManualTarget, function(t)
    S.ManualTarget = (t or ""):match("^%s*(.-)%s*$") or ""; saveCfg()
end, ord); ord = ord + 1
button(tabEggs, "🔁  Свап в руке", C.accent, function()
    if not S.SwapEnabled then notify("Свап выключен", C.gold); return end
    if S.ManualTarget=="" then notify("Впиши имя", C.gold); return end
    local ok2, msg = swapHeldTo(S.ManualTarget, S.SwapRename, S.SwapVisual)
    if ok2 then notify("✓ "..tostring(msg), C.green)
    else notify("✗ "..tostring(msg), C.red) end
end, ord); ord = ord + 1

-- ═════════════ AI TAB ═════════════
ord = 1
section(tabAI, "Что делать сейчас", "🤖", ord, C.cyan); ord = ord + 1
local adviceLbl = mk("TextLabel", { Size = UDim2.new(1,0,0,72), BackgroundColor3 = C.bgDeep,
    BorderSizePixel = 0, Text = "…", TextColor3 = C.cyan,
    Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true,
    LayoutOrder = ord, ZIndex = 3 }, tabAI)
round(adviceLbl, 10); stroke(adviceLbl, C.cyan, 1, 0.5); pad(adviceLbl, 12)
ord = ord + 1

local function refreshAdviceUI()
    local a = AI.getAdvice()
    if not a then return end
    adviceLbl.Text = (a.icon or "").."  "..(a.text or "").."\n\n"..
        (a.action and ("→ "..a.action) or "")
    adviceLbl.TextColor3 = a.color or C.cyan
    stroke(adviceLbl, a.color or C.cyan, 1, 0.5)
end
refreshAdviceUI()

button(tabAI, "🔄 Обновить совет", C.accent, function()
    refreshAdviceUI(); notify("Совет обновлён", C.cyan)
end, ord); ord = ord + 1

section(tabAI, "Полный анализ", "📋", ord, C.gold); ord = ord + 1
local analysisAI = mk("TextLabel", { Size = UDim2.new(1,0,0,340), BackgroundColor3 = C.bgDeep,
    BorderSizePixel = 0, Text = "Нажми «Спросить совет» для полного анализа",
    TextColor3 = C.text, Font = Enum.Font.Code, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = true, LayoutOrder = ord, ZIndex = 3 }, tabAI)
round(analysisAI, 10); stroke(analysisAI, C.gold, 1, 0.5); pad(analysisAI, 10)
ord = ord + 1

button(tabAI, "🔍 Спросить совет (полный анализ)", C.gold, function()
    local list = AI.fullAnalysis()
    local lines = {}
    local icons = {critical="🚨", warning="⚠", success="✓", suggestion="💡", info="ℹ"}
    for i, a in ipairs(list) do
        local ic = icons[a.priority] or "•"
        table.insert(lines, ("%s %s"):format(ic, a.text))
        if a.action ~= "" then table.insert(lines, ("    → "..a.action)) end
    end
    if #lines == 0 then lines = {"Всё ок"} end
    analysisAI.Text = table.concat(lines, "\n")
    notify(("Анализ: %d пунктов"):format(#list), C.cyan)
    log(("AI: %d советов"):format(#list), C.cyan, "info")
end, ord); ord = ord + 1

section(tabAI, "История советов", "🕐", ord, C.neon); ord = ord + 1
local historyLbl = mk("TextLabel", { Size = UDim2.new(1,0,0,140), BackgroundColor3 = C.bgDeep,
    BorderSizePixel = 0, Text = "Пусто",
    TextColor3 = C.text2, Font = Enum.Font.Code, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = true, LayoutOrder = ord, ZIndex = 3 }, tabAI)
round(historyLbl, 10); stroke(historyLbl, C.border, 1, 0.5); pad(historyLbl, 10)
ord = ord + 1

local function refreshHistory()
    if #S.AI.history == 0 then
        historyLbl.Text = "Пусто"
        return
    end
    local lines = {}
    for i = 1, math.min(15, #S.AI.history) do
        local h = S.AI.history[i]
        table.insert(lines, ("%s %s"):format(h.icon or "•", h.text))
    end
    historyLbl.Text = table.concat(lines, "\n")
end
refreshHistory()

section(tabAI, "Настройки AI", "⚙", ord, C.accent); ord = ord + 1
toggle(tabAI, "Показывать виджет AI", S.AI.showWidget, function(on)
    S.AI.showWidget = on; saveCfg()
    if aiWidget then aiWidget.Visible = on end
end, ord); ord = ord + 1
if not S.AI.showWidget then aiWidget.Visible = false end

button(tabAI, "🧹 Очистить историю", C.red, function()
    S.AI.history = {}; refreshHistory(); notify("История очищена", C.red)
end, ord); ord = ord + 1

-- AI hotkey + обновление
task.spawn(function()
    while win.Parent do
        task.wait(3)
        pcall(function()
            if S.ActiveTab == "ai" then refreshAdviceUI() end
            if S.ActiveTab == "ai" then refreshHistory() end
        end)
    end
end)

-- ═════════════ DIAG ═════════════
ord = 1
section(tabDiag, "Инфо", "🔧", ord, C.gold); ord = ord + 1
local diagL = label(tabDiag, "…", C.text, ord, 300); ord = ord + 1
local function updDiag()
    local ch = LP.Character
    local root = getRoot()
    local held = getHeldTool()
    local desc = 0
    local okd, d = pcall(function() return #WS:GetDescendants() end)
    if okd then desc = d end
    local idxN = 0; for _ in pairs(S.GlobalIndex) do idxN = idxN + 1 end
    local lines = {
        "⚙ Executor: "..executorName(),
        "🔫 fireclickdetector: "..(API.fireclickdetector and "✓" or "✗"),
        "👆 firetouchinterest: "..(API.firetouchinterest and "✓" or "✗"),
        "💾 writefile/readfile: "..(API.writefile and "✓" or "✗").." / "..(API.readfile and "✓" or "✗"),
        "",
        "👤 Character: "..(ch and "✓" or "✗"),
        "🎯 HRP: "..(root and "✓" or "✗"),
        "🎒 Backpack: "..(getBP() and "✓" or "✗"),
        "🤚 Held: "..(held and (held.Name) or "—"),
        "📦 Workspace desc: "..desc,
        "",
        "🚀 TP mode: "..S.TPMode.." · fallback: "..(S.TPFallback and "ON" or "OFF"),
        "   attempts: "..S.ScanStats.lastTpAttempt..
            " · success: "..S.ScanStats.lastTpSuccess..
            " · fail: "..S.ScanStats.lastTpFail..
            " · fallback: "..S.ScanStats.lastTpFallback,
        "   last method: "..(S.Det.lastTpInfo ~= "" and S.Det.lastTpInfo or "—"),
        "",
        "🥚 EggMode: "..S.EggMode,
        "🔍 ScanMode: "..S.ScanMode,
        "📊 Last scan: egg="..S.ScanStats.lastEggs..
            " tool="..S.ScanStats.lastTools..
            " prompt="..S.ScanStats.lastPrompts..
            " click="..S.ScanStats.lastClicks,
        "📚 Index names: "..idxN,
        "🔁 Swap: "..(S.SwapEnabled and "ON" or "OFF"),
        "",
        "🤖 AI: "..(#S.AI.history).." советов в истории",
        "   последний: "..(S.AI.lastAdvice and S.AI.lastAdvice.text or "—"),
    }
    diagL.Text = table.concat(lines, "\n")
    diagL.TextColor3 = root and C.green or C.red
end
updDiag()
task.spawn(function() while win.Parent do task.wait(1.5); pcall(updDiag) end end)

button(tabDiag, "🔄 Обновить", C.accent, function() updDiag(); notify("Ок", C.cyan) end, ord); ord = ord + 1
button(tabDiag, "🧪 ТЕСТ TP (5 studs)", C.cyan, function()
    local r = getRoot(); if not r then notify("Нет персонажа", C.red); return end
    local cam = WS.CurrentCamera
    local look = cam and cam.CFrame.LookVector or Vector3.new(0,0,-1)
    local target = r.Position + look * 5 + Vector3.new(0,2,0)
    task.spawn(function()
        local okTp, method = tpTo(target, true)
        task.wait(0.2)
        local r2 = getRoot()
        local now = r2 and r2.Position or Vector3.zero
        local dist = (now - target).Magnitude
        log(("TP test → %s · dist=%.1f"):format(okTp and ("✓ "..tostring(method)) or "✗ FAIL", dist),
            okTp and C.green or C.red, okTp and "tp" or "fail")
        notify(okTp and ("TP ok · "..("%.1fm"):format(dist)) or "TP FAIL",
            okTp and C.green or C.red)
    end)
end, ord); ord = ord + 1
button(tabDiag, "🧪 Тест: 15 объектов", C.accent2, function()
    local desc = getDescBatched()
    local shown = 0
    for i = 1, #desc do
        if shown >= 15 then break end
        local o = desc[i]
        pcall(function()
            if o == WS then return end
            if LP.Character and o:IsDescendantOf(LP.Character) then return end
            if not (o:IsA("Model") or o:IsA("BasePart") or o:IsA("Tool")) then return end
            shown = shown + 1
            local kind = detectItem(o)
            log(("  [%d] %s (%s) → %s"):format(shown, o.Name, o.ClassName, kind or "skip"), C.cyan, "info")
        end)
    end
end, ord); ord = ord + 1
button(tabDiag, "📋 Dump имён", C.gold, function()
    local seen, list = {}, {}
    local r = getRoot()
    local desc = getDescBatched()
    for i = 1, #desc do
        local o = desc[i]
        pcall(function()
            if (o:IsA("Model") or o:IsA("Tool") or o:IsA("BasePart")) and not seen[o.Name] then
                local p = objPos(o)
                if p and r and (p-r.Position).Magnitude <= S.ScanRange then
                    seen[o.Name]=true; table.insert(list, o.Name)
                end
            end
        end)
        if i % 400 == 0 then task.wait() end
    end
    table.sort(list)
    local out = table.concat(list, ", ")
    if #out>1500 then out = string.sub(out, 1, 1500).."..." end
    log("DUMP: "..out, C.gold, "info")
    notify(("Dump: %d имён"):format(#list), C.gold)
end, ord); ord = ord + 1

-- ═════════════ LOG ═════════════
ord = 1
section(tabLog, "Фильтр", "🎚", ord, C.accent); ord = ord + 1
local fRow = mk("Frame", { Size = UDim2.new(1,0,0,32), BackgroundColor3 = C.bgDeep,
    BorderSizePixel = 0, LayoutOrder = ord, ZIndex = 3 }, tabLog)
round(fRow, 10); pad(fRow, 4)
ord = ord + 1
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 3), VerticalAlignment = Enum.VerticalAlignment.Center,
    HorizontalAlignment = Enum.HorizontalAlignment.Center }, fRow)
local fBtns = {}
local function setF(f)
    logFilter = f
    for k,b in pairs(fBtns) do
        pcall(function()
            if k==f then tween(b, TweenInfo.new(0.15), {BackgroundColor3 = C.accent, TextColor3 = Color3.new(1,1,1)})
            else tween(b, TweenInfo.new(0.15), {BackgroundColor3 = C.card2, TextColor3 = C.text2}) end
        end)
    end
    if logLbl then
        local arr, shown = {}, 0
        for i=1,#logLines do
            if logFilter=="all" or logLines[i].tag==logFilter then
                table.insert(arr, logLines[i].html); shown=shown+1
                if shown>=40 then break end
            end
        end
        logLbl.Text = table.concat(arr, "\n")
    end
end
for _, f in ipairs({"all","success","fail","tp","info"}) do
    local b = mk("TextButton", { Size = UDim2.new(1/5, -3, 1, 0),
        BackgroundColor3 = (f=="all") and C.accent or C.card2, BorderSizePixel = 0,
        Text = f, TextColor3 = (f=="all") and Color3.new(1,1,1) or C.text2,
        Font = Enum.Font.GothamBold, TextSize = 9, AutoButtonColor = false, Active = true, ZIndex = 4 }, fRow)
    round(b, 6)
    b.MouseButton1Click:Connect(function() setF(f) end)
    fBtns[f] = b
end
logLbl = mk("TextLabel", { Size = UDim2.new(1,0,0,420), BackgroundColor3 = C.bgDeep,
    BorderSizePixel = 0, Text = "Жду...", TextColor3 = C.text,
    Font = Enum.Font.Code, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, RichText = true,
    LayoutOrder = ord, ZIndex = 3 }, tabLog)
round(logLbl, 10); stroke(logLbl, C.border, 1, 0.5); pad(logLbl, 10)
ord = ord + 1
button(tabLog, "🧹 Очистить лог", C.red, function() logLines={}; if logLbl then logLbl.Text="" end end, ord); ord = ord + 1

-- HOTKEYS
UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.F1 then setMinimized(not S.Minimized) end
    if i.KeyCode == Enum.KeyCode.F2 then
        S.Auto=false
        if S.AutoThread then pcall(task.cancel, S.AutoThread); S.AutoThread=nil end
        setSub("stop"); notify("F2 стоп", C.red)
    end
    if i.KeyCode == Enum.KeyCode.F3 then
        pcall(function()
            scanAll(); applyVis()
            if scanLabel then scanLabel.Text = ("📦 Предметов: %d"):format(#S.Items) end
            if clusterLabel then clusterLabel.Text = ("🎯 Кластеров: %d"):format(#S.Clusters) end
            renderList(); updProgBar()
        end)
        notify("F3 скан", C.cyan)
    end
    if i.KeyCode == Enum.KeyCode.F4 then switchTab("farm") end
    if i.KeyCode == Enum.KeyCode.F5 then switchTab("phys") end
    if i.KeyCode == Enum.KeyCode.F6 then switchTab("eggs") end
    if i.KeyCode == Enum.KeyCode.F7 then switchTab("ai") end
    if i.KeyCode == Enum.KeyCode.F8 then switchTab("diag") end
    if i.KeyCode == Enum.KeyCode.F9 then switchTab("log") end
    if i.KeyCode == Enum.KeyCode.F10 then
        local ok2 = pcall(function() globalScan(); rebuildEggTracker(); renderEggTracker() end)
        notify(ok2 and "F10 анализ" or "F10 err", ok2 and C.cyan or C.red)
    end
    if i.KeyCode == Enum.KeyCode.F11 then
        refreshAdviceUI(); switchTab("ai"); notify("AI совет", C.cyan)
    end
end)

win.Size = UDim2.new(0, 0, 0, 0)
tween(win, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
    {Size = S.CompactUI and UDim2.new(0, COMP_W, 0, COMP_H) or UDim2.new(0, WIN_W, 0, WIN_H)})

switchTab("farm")
notify("Kaisar v22 · AI готов", C.accent)
task.delay(0.5, function() notify("F11 = совет AI · виджет внизу", C.cyan) end)
task.delay(1.2, function() notify("AI подскажет если что не так", C.gold) end)

task.delay(2, function()
    if S.AutoGlobalScan then
        pcall(function()
            globalScan(); rebuildEggTracker(); renderEggTracker()
            log(("Авто-анализ: %d имён"):format(
                (function() local n=0; for _ in pairs(S.GlobalIndex) do n=n+1 end; return n end)()
            ), C.cyan, "info")
        end)
    end
end)

end)

if ok then
    print("[Kaisar Lite v22] ✓ OK")
else
    warn("[Kaisar Lite v22] FATAL: " .. tostring(err))
    if debug and debug.traceback then warn(debug.traceback()) end
end
