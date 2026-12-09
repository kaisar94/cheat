-- Luau, Roblox executor, client-side (SOLARA-friendly)
-- Kaisar Lite v24 — grab verification, biomes, auto game analysis, no swap

print("[Kaisar Lite v24] BOOT")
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
if not PlayerGui then warn("[Kaisar v24] нет PlayerGui"); return end
for _, o in ipairs(PlayerGui:GetChildren()) do
    if o:IsA("ScreenGui") and o.Name:match("^Kaisar") then pcall(function() o:Destroy() end) end
end

local CFG = "kaisar_v24.json"
local PROG = "kaisar_v24_progress.json"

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

local function countBackpackTools()
    local n=0; local bp=getBP()
    if bp then for _,c in ipairs(bp:GetChildren()) do if c:IsA("Tool") then n=n+1 end end end
    return n
end
local function countHandTools()
    local n=0; local ch=LP.Character
    if ch then for _,c in ipairs(ch:GetChildren()) do if c:IsA("Tool") then n=n+1 end end end
    return n
end
local function countTools() return countBackpackTools() + countHandTools() end
local function hasTool()
    return countHandTools() > 0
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
local function topContainerName(o)
    local ok2, res = pcall(function()
        local last, cur = o, o
        while cur and cur.Parent and cur.Parent ~= WS do last=cur; cur=cur.Parent end
        if cur and cur ~= o and cur.Parent == WS then return cur end
    end)
    if ok2 and res then return res.Name end
    return "(workspace)"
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
    identifyexecutor = type(identifyexecutor) == "function",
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

-- STATE (без swap)
local S = {
    Speed = {on=false, val=100, conn=nil},
    Jump = {on=false, val=300, conn=nil},
    Noclip = {on=false, conn=nil},
    Phys = { InfJump=false, God=false },
    EggMode = "auto", EggKeywords = {"egg","яйц"},
    Items = {}, Biomes = {}, StartBiome = "all", CurrentLocation = nil,
    ScanMode = "eggs", ScanRange = 2000,
    TPMode = "instant", TPFallback = true,
    WalkBoost = 500,
    Auto=false, AutoThread=nil, Total=0, Fail=0,
    SpawnPos=nil, GrabTimeout=4,
    PostReturnDelay=0.35,
    AutoRepeat=false, Minimized=false, CompactUI=false,
    AntiAFK=true, AntiAFKThread=nil,
    Blacklist={}, Progress={},
    HighlightOn=false, ESPOn=false, HighlightObjs={}, ESPObjs={},
    SessionStart=tick(), SessionTaken=0, ActiveTab="farm",
    GlobalIndex = {}, Analyze = nil, AutoGlobalScan = true,
    AutoAnalyzeDone = false,
    DetectedGame = nil, DetectedStats = nil,
    Det = { MinTPInterval=0.05, TPJitter=0.3,
            lastTP=0, lastPrompt=0, PromptCooldown=0.05, lastTpInfo="" },
    ScanStats = { lastObjects=0, lastEggs=0, lastTools=0, lastPrompts=0, lastClicks=0,
                  lastFound=0, lastTime=0, lastError="", lastTpAttempt=0,
                  lastTpSuccess=0, lastTpFail=0, lastTpFallback=0,
                  lastGrabAttempt=0, lastGrabHeld=0, lastGrabBP=0, lastGrabDestroyed=0, lastGrabFail=0 },
    AI = { showWidget=true, lastAdvice=nil },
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
        Noclip=S.Noclip.on, Phys=S.Phys,
        EggMode=S.EggMode, EggKeywords=S.EggKeywords,
        ScanMode=S.ScanMode, ScanRange=S.ScanRange, StartBiome=S.StartBiome,
        TPMode=S.TPMode, TPFallback=S.TPFallback,
        WalkBoost=S.WalkBoost,
        SpawnPos=S.SpawnPos and {X=S.SpawnPos.X,Y=S.SpawnPos.Y,Z=S.SpawnPos.Z} or nil,
        GrabTimeout=S.GrabTimeout, PostReturnDelay=S.PostReturnDelay,
        AutoRepeat=S.AutoRepeat,
        Blacklist=S.Blacklist,
        HighlightOn=S.HighlightOn, ESPOn=S.ESPOn,
        CompactUI=S.CompactUI, AutoGlobalScan=S.AutoGlobalScan,
        Det = {MinTPInterval=S.Det.MinTPInterval, TPJitter=S.Det.TPJitter},
        AIShow = S.AI.showWidget,
    })
end
local function cfgApply(c)
    if type(c)~="table" then return end
    if type(c.Speed)=="table" then S.Speed.on=c.Speed.on==true; S.Speed.val=tonumber(c.Speed.val) or S.Speed.val end
    if type(c.Jump)=="table" then S.Jump.on=c.Jump.on==true; S.Jump.val=tonumber(c.Jump.val) or S.Jump.val end
    S.Noclip.on=c.Noclip==true
    if type(c.Phys)=="table" then for k,v in pairs(S.Phys) do if c.Phys[k]~=nil then S.Phys[k]=c.Phys[k] end end end
    S.EggMode=c.EggMode or S.EggMode
    if type(c.EggKeywords)=="table" then S.EggKeywords=c.EggKeywords end
    S.ScanMode=c.ScanMode or S.ScanMode
    S.ScanRange=tonumber(c.ScanRange) or S.ScanRange
    S.StartBiome=c.StartBiome or S.StartBiome
    S.TPMode=c.TPMode or S.TPMode
    S.TPFallback=c.TPFallback~=false
    S.WalkBoost=tonumber(c.WalkBoost) or S.WalkBoost
    if c.SpawnPos then pcall(function() S.SpawnPos=Vector3.new(c.SpawnPos.X,c.SpawnPos.Y,c.SpawnPos.Z) end) end
    S.GrabTimeout=tonumber(c.GrabTimeout) or S.GrabTimeout
    S.PostReturnDelay=tonumber(c.PostReturnDelay) or S.PostReturnDelay
    S.AutoRepeat=c.AutoRepeat==true
    if type(c.Blacklist)=="table" then S.Blacklist=c.Blacklist end
    S.HighlightOn=c.HighlightOn==true; S.ESPOn=c.ESPOn==true
    S.CompactUI=c.CompactUI==true; S.AutoGlobalScan=c.AutoGlobalScan~=false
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
    task.wait(0.6)
    if S.Phys.InfJump then startInfJump() end
    if S.Phys.God then startGod() end
end)

-- TP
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

local function scanAll()
    local t0 = tick()
    S.Items = {}; S.Biomes = {}; S.CurrentLocation = nil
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
            local p = objPos(o); if not p then return end
            local d = (p - myPos).Magnitude
            if d > S.ScanRange then return end
            local biome = topContainerName(o)
            table.insert(raw, {obj=o, pos=p, dist=d, name=o.Name, kind=kind, biome=biome})
        end)
        if not ok2 then errCount = errCount + 1 end
        if i % 400 == 0 then task.wait() end
    end
    -- группировка по биомам
    local biomes = {}
    for _, e in ipairs(raw) do
        if not biomes[e.biome] then
            biomes[e.biome] = {name=e.biome, count=0, items={}, sum=Vector3.zero, minDist=math.huge}
        end
        local b = biomes[e.biome]
        b.count = b.count + 1
        b.sum = b.sum + e.pos
        if e.dist < b.minDist then b.minDist = e.dist end
        table.insert(b.items, e)
    end
    for _, b in pairs(biomes) do b.center = b.sum / math.max(1, b.count) end
    S.Biomes = biomes
    -- сортировка всех items
    table.sort(raw, function(a,b) return a.dist < b.dist end)
    -- если выбран биом — фильтр
    if S.StartBiome and S.StartBiome ~= "all" and biomes[S.StartBiome] then
        for _, e in ipairs(biomes[S.StartBiome].items) do table.insert(S.Items, e) end
        table.sort(S.Items, function(a,b) return a.dist < b.dist end)
        S.CurrentLocation = S.StartBiome
    else
        for _, e in ipairs(raw) do table.insert(S.Items, e) end
        -- ближайший биом
        local bn, bd = nil, math.huge
        for k, b in pairs(biomes) do if b.minDist < bd then bd = b.minDist; bn = k end end
        S.CurrentLocation = bn
    end
    S.ScanStats.lastObjects = total
    S.ScanStats.lastEggs = nEggs; S.ScanStats.lastTools = nTools
    S.ScanStats.lastPrompts = nPrompts; S.ScanStats.lastClicks = nClicks
    S.ScanStats.lastFound = #S.Items
    S.ScanStats.lastTime = tick() - t0
    S.ScanStats.lastError = errCount > 0 and ("err:"..errCount) or ""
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
                idx[key] = {count=0, kind=kind or "?", sample=o, class=o.ClassName, isEgg = eggMatch(o.Name),
                            biome = topContainerName(o)}
            end
            idx[key].count = idx[key].count + 1
        end)
        if i % 300 == 0 then task.wait() end
    end
    S.GlobalIndex = idx
    local eggsList = {}
    for name, info in pairs(idx) do
        if info.isEgg then table.insert(eggsList, {name=name, count=info.count, biome=info.biome}) end
    end
    table.sort(eggsList, function(a,b) return a.count > b.count end)
    S.Analyze = {
        totalNames = (function() local n=0; for _ in pairs(idx) do n=n+1 end; return n end)(),
        totalObjs = total, nEggs=nEggs, nTools=nTools, nPrompts=nPrompts, nClicks=nClicks,
        eggsList = eggsList,
    }
    S.ScanStats.lastObjects = #desc
    S.ScanStats.lastTime = tick() - t0
    return S.Analyze
end

-- ═════════ VERIFIED GRAB ═════════
local function grabAndVerify(o)
    if not o or not o.Parent then return false, "gone_before" end
    detCanPrompt()

    local beforeBP = countBackpackTools()
    local beforeHand = countHandTools()

    -- 1) ProximityPrompt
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
    -- 2) ClickDetector
    pcall(function()
        for _,d in ipairs(o:GetDescendants()) do
            if d:IsA("ClickDetector") and d.Enabled ~= false and API.fireclickdetector then fireclickdetector(d) end
        end
    end)
    -- 3) Touch
    local r = getRoot()
    if r and API.firetouchinterest then
        local part = o:IsA("BasePart") and o or (o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart"))
        if part then
            pcall(function() firetouchinterest(r, part, 0); task.wait(0.02); firetouchinterest(r, part, 1) end)
        end
    end
    -- 4) Tool:Activate если это Tool
    pcall(function()
        local tool = o:IsA("Tool") and o or o:FindFirstChildWhichIsA("Tool")
        if tool then tool:Activate() end
    end)

    -- Верификация: цикл до GrabTimeout
    local t0 = tick()
    while tick() - t0 < S.GrabTimeout do
        -- A) Tool в руке
        if countHandTools() > beforeHand then
            S.ScanStats.lastGrabHeld = S.ScanStats.lastGrabHeld + 1
            return true, "held"
        end
        -- B) Backpack вырос
        if countBackpackTools() > beforeBP then
            S.ScanStats.lastGrabBP = S.ScanStats.lastGrabBP + 1
            return true, "backpack"
        end
        -- C) Tool появился в Character (не только в руке)
        local ch = LP.Character
        if ch then
            for _, c in ipairs(ch:GetChildren()) do
                if c:IsA("Tool") and c ~= o then
                    S.ScanStats.lastGrabHeld = S.ScanStats.lastGrabHeld + 1
                    return true, "char_tool"
                end
            end
        end
        -- D) Яйцо исчезло из мира
        if not o.Parent then
            S.ScanStats.lastGrabDestroyed = S.ScanStats.lastGrabDestroyed + 1
            return true, "destroyed"
        end
        -- E) Родитель сменился на Backpack/Character
        local par = o.Parent
        if par and (par == getBP() or (ch and par == ch)) then
            S.ScanStats.lastGrabBP = S.ScanStats.lastGrabBP + 1
            return true, "reparented"
        end
        task.wait(0.1)
    end

    -- Финальная попытка: VirtualUser click
    pcall(function()
        local vu = game:GetService("VirtualUser"); vu:CaptureController()
        vu:Button1Down(Vector2.new(0.5,0.5)); task.wait(0.05); vu:Button1Up(Vector2.new(0.5,0.5))
    end)
    task.wait(0.3)

    -- финальная верификация
    if countHandTools() > beforeHand then return true, "held_late" end
    if countBackpackTools() > beforeBP then return true, "backpack_late" end
    if not o.Parent then return true, "destroyed_late" end

    S.ScanStats.lastGrabFail = S.ScanStats.lastGrabFail + 1
    return false, "timeout"
end

local function stealOne(egg)
    if not egg or not egg.obj or not egg.obj.Parent then return false end
    if not getRoot() then return false end
    S.ScanStats.lastGrabAttempt = S.ScanStats.lastGrabAttempt + 1

    log(("→ %s [%s] (%.0fm)"):format(egg.name, egg.biome or "?", egg.dist), C.cyan, "tp")
    sound(SFX.tp)
    local okTp, method = tpTo(egg.pos + Vector3.new(0, 2, 0))
    log(("   TP: %s (%s)"):format(okTp and "ok" or "fail", tostring(method or "?")),
        okTp and C.green or C.gold, okTp and "tp" or "fail")
    task.wait(0.12)

    local okG, why = grabAndVerify(egg.obj)
    if okG then
        log(("  ✓ %s [verified: %s]"):format(egg.name, tostring(why)), C.green, "success")
        sound(SFX.ok)
        S.Total = S.Total + 1; S.SessionTaken = S.SessionTaken + 1
        if not S.Progress[egg.name] then S.Progress[egg.name]=true; saveProg(); updProgBar() end
    else
        log(("  ✗ %s [%s]"):format(egg.name, tostring(why)), C.red, "fail")
        sound(SFX.fail); S.Fail = S.Fail + 1
    end
    -- всегда на спавн после попытки
    if S.SpawnPos then
        returnSpawnInst()
        if S.PostReturnDelay > 0 then task.wait(S.PostReturnDelay) end
    end
    return okG
end

local function stealAll()
    if S.AutoThread then return end
    if #S.Items == 0 then
        scanAll(); applyVis()
        if #S.Items == 0 then log("Ничего не найдено", C.gold, "fail"); return end
    end
    if not S.SpawnPos then
        log("Спавн не задан — нажми «📍 Запомнить»", C.gold, "fail")
        return
    end
    S.Auto = true; S.Total = 0; S.Fail = 0
    local nItems = #S.Items
    local biomeLabel = S.StartBiome ~= "all" and S.StartBiome or "все биомы"
    S.AutoThread = task.spawn(function()
        local round = 1
        while S.Auto do
            log(("Раунд %d · %d яиц (%s)"):format(round, nItems, biomeLabel), C.accent, "info")
            for i, e in ipairs(S.Items) do
                if not S.Auto then break end
                if e.obj and e.obj.Parent then
                    setSub(("R%d · %d/%d"):format(round, i, nItems))
                    stealOne(e)
                end
            end
            if not S.Auto then break end
            if not S.AutoRepeat then
                log(("Готово: %d ✓ / %d ✗"):format(S.Total, S.Fail), C.accent, "info")
                break
            end
            scanAll(); applyVis()
            nItems = #S.Items
            if nItems == 0 then break end
            round = round + 1
            if round > 50 then break end
        end
        S.Auto = false; S.AutoThread = nil
    end)
end

-- ═════════ AUTO GAME ANALYSIS ═════════
local function autoAnalyzeGame()
    log("🔍 Автоанализ игры...", C.cyan, "info")
    local a = globalScan()
    if not a then return end

    -- подсчёт типов яиц
    local strictCount = 0
    local containsCount = 0
    for name, info in pairs(S.GlobalIndex) do
        if info.isEgg then
            if matchStrict(name) then strictCount = strictCount + 1
            else containsCount = containsCount + 1 end
        end
    end

    -- определение типа игры
    local gameType = "generic"
    if strictCount >= 20 then gameType = "egg-hunt"
    elseif (strictCount + containsCount) >= 5 and a.nPrompts >= 10 then gameType = "pet-sim"
    elseif a.nPrompts >= 30 then gameType = "collectibles"
    elseif a.nTools >= 30 then gameType = "tool-game"
    elseif (strictCount + containsCount) > 0 then gameType = "egg-simple"
    end

    -- авто-настройка EggMode
    if strictCount > containsCount then
        S.EggMode = "strict"
    elseif containsCount > 0 then
        S.EggMode = "contains"
    else
        S.EggMode = "auto"
    end

    -- авто-спавн
    if not S.SpawnPos then
        local sp = detectSpawn()
        if sp then S.SpawnPos = sp; saveCfg() end
    end

    -- авто-выбор режима скана
    if (strictCount + containsCount) > 0 then
        S.ScanMode = "eggs"
    elseif a.nPrompts > 0 then
        S.ScanMode = "all"
    else
        S.ScanMode = "all"
    end

    S.DetectedGame = gameType
    S.DetectedStats = {
        strictEggs = strictCount,
        containsEggs = containsCount,
        tools = a.nTools,
        prompts = a.nPrompts,
        clicks = a.nClicks,
        totalNames = a.totalNames,
    }
    S.AutoAnalyzeDone = true
    saveCfg()

    log(("✓ Игра: %s · strict:%d · contains:%d · prompts:%d · tools:%d"):format(
        gameType, strictCount, containsCount, a.nPrompts, a.nTools), C.green, "info")
    log(("  Автонастройка: EggMode=%s · ScanMode=%s · Spawn=%s"):format(
        S.EggMode, S.ScanMode, S.SpawnPos and "OK" or "—"), C.cyan, "info")

    return gameType, strictCount, containsCount
end

-- VISUALS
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
                        bb.Size = UDim2.new(0, 140, 0, 28); bb.AlwaysOnTop = true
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

-- ═════════ AI ADVISOR ═════════
local AI = {}
local aiPrio = { critical=4, warning=3, success=2, info=1 }

local function aiGetAdvice()
    if not getRoot() then
        return {priority="critical", icon="⚠", text="Нет персонажа — жди респавна",
                action="Если долго — Rejoin", color=C.red}
    end
    if not S.AutoAnalyzeDone then
        return {priority="info", icon="🧬", text="Идёт анализ игры...",
                action="Через 2 сек готово", color=C.cyan}
    end
    if S.ScanStats.lastTpFail >= 5 and S.ScanStats.lastTpSuccess == 0 then
        return {priority="critical", icon="🚀", text="TP не работает. Попробуй MoveTo",
                action="Фарм → TP → moveto", color=C.red}
    end
    if S.ScanStats.lastGrabFail >= 5 and S.Total == 0 then
        return {priority="critical", icon="✗", text=("Не берётся: %d фейлов"):format(S.ScanStats.lastGrabFail),
                action="Увеличь GrabTimeout или включи ESP", color=C.red}
    end
    if not S.SpawnPos then
        return {priority="warning", icon="🏠", text="Спавн не задан — сбор не стартует",
                action="Фарм → «📍 Запомнить»", color=C.gold}
    end
    if S.Auto then
        return {priority="info", icon="⚙", text=("Сбор: %d ✓ / %d ✗"):format(S.Total, S.Fail),
                action="F2 стоп", color=C.cyan}
    end
    if #S.Items > 0 then
        local biomeTxt = S.StartBiome ~= "all" and (" ("..S.StartBiome..")") or ""
        return {priority="info", icon="🥚", text=("Найдено %d%s"):format(#S.Items, biomeTxt),
                action="«🥚 СОБРАТЬ ВСЁ»", color=C.accent}
    end
    if progCount() > 0 then
        return {priority="success", icon="🎯", text=("Взято %d уникальных"):format(progCount()),
                action="F3 скан → СОБРАТЬ", color=C.green}
    end
    return {priority="info", icon="🤖", text="Всё ок. F3 — скан", action="", color=C.dim}
end
AI.getAdvice = aiGetAdvice

function AI.fullAnalysis()
    local list = {}
    local function add(priority, icon, text, action)
        table.insert(list, {priority=priority, icon=icon, text=text, action=action or ""})
    end
    if not getRoot() then add("critical", "⚠", "Нет HumanoidRootPart", "Жди респавна") end
    if S.DetectedGame then
        add("info", "🎮", ("Игра: %s"):format(S.DetectedGame))
    end
    if S.DetectedStats then
        add("info", "📊", ("strict:%d contains:%d tools:%d prompts:%d"):format(
            S.DetectedStats.strictEggs, S.DetectedStats.containsEggs,
            S.DetectedStats.tools, S.DetectedStats.prompts))
    end
    if S.ScanStats.lastTpAttempt > 0 then
        local rate = S.ScanStats.lastTpSuccess / S.ScanStats.lastTpAttempt * 100
        local p = rate < 30 and "warning" or "info"
        if rate == 0 and S.ScanStats.lastTpAttempt >= 3 then p = "critical" end
        add(p, "🚀", ("TP: %d/%d (%.0f%%)"):format(
            S.ScanStats.lastTpSuccess, S.ScanStats.lastTpAttempt, rate))
    end
    if S.ScanStats.lastGrabAttempt > 0 then
        local held = S.ScanStats.lastGrabHeld
        local bp = S.ScanStats.lastGrabBP
        local destroyed = S.ScanStats.lastGrabDestroyed
        local fail = S.ScanStats.lastGrabFail
        add(fail > 0 and "warning" or "info", "🤚",
            ("Grab: held:%d bp:%d destroyed:%d fail:%d"):format(held, bp, destroyed, fail))
    end
    if not S.SpawnPos then add("critical", "🏠", "Спавн не задан", "Фарм → 📍") end
    add("info", "📦", ("Предметов: %d · биомов: %d"):format(#S.Items,
        (function() local n=0; for _ in pairs(S.Biomes) do n=n+1 end; return n end)()))
    add("info", "✓", ("Уникальных: %d"):format(progCount()))
    table.sort(list, function(a,b) return (aiPrio[a.priority] or 0) > (aiPrio[b.priority] or 0) end)
    return list
end

-- ═════════ UI ═════════
local gui = Instance.new("ScreenGui")
gui.Name = "KaisarLite"; gui.ResetOnSpawn = false; gui.DisplayOrder = 100
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global; gui.Parent = PlayerGui
gui.IgnoreGuiInset = true

local WIN_W, WIN_H = 500, 760
local COMP_W, COMP_H = 420, 650
local COLL_W, COLL_H = 300, 54

local win = mk("Frame", { Size = UDim2.new(0, WIN_W, 0, WIN_H),
    Position = UDim2.new(0.5, -WIN_W/2, 0.5, -WIN_H/2),
    BackgroundColor3 = C.bg, BorderSizePixel = 0, Active = true, ClipsDescendants = true, ZIndex = 1 }, gui)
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
round(accentBar, 2); gradTri(accentBar, C.accent, C.neon, C.cyan, 0)

local logoF = mk("Frame", { Size = UDim2.new(0, 40, 0, 40), Position = UDim2.new(0, 14, 0, 14),
    BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 3 }, header)
round(logoF, 12); gradTri(logoF, C.accent, C.neon, C.accent2, 135)
task.spawn(function()
    while win.Parent do
        pcall(function()
            tween(logoF, TweenInfo.new(1.5, Enum.EasingStyle.Sine), {BackgroundColor3 = C.neon})
            task.wait(1.5)
            tween(logoF, TweenInfo.new(1.5, Enum.EasingStyle.Sine), {BackgroundColor3 = C.accent2})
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

local verBadge = mk("TextLabel", { Size = UDim2.new(0, 40, 0, 16), Position = UDim2.new(0, 130, 0, 14),
    BackgroundColor3 = C.accent, BorderSizePixel = 0, Text = "v24",
    TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 4 }, header)
round(verBadge, 4)

local headerSub = mk("TextLabel", { Size = UDim2.new(0, 340, 0, 14), Position = UDim2.new(0, 64, 0, 34),
    BackgroundTransparency = 1, Text = "verify grab · biomes · auto-analyze",
    TextColor3 = C.dim, Font = Enum.Font.GothamMedium, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3 }, header)

local statusL = mk("TextLabel", { Size = UDim2.new(0, 220, 0, 18), Position = UDim2.new(0, 14, 0.5, -9),
    BackgroundTransparency = 1, Text = "idle",
    TextColor3 = C.cyan, Font = Enum.Font.GothamBold, TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left, Visible = false, ZIndex = 3 }, header)

local setMinimized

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

local progBg = mk("Frame", { Size = UDim2.new(1, -20, 0, 4), Position = UDim2.new(0, 10, 0, 60),
    BackgroundColor3 = C.bgDeep, BorderSizePixel = 0, ZIndex = 3 }, header)
round(progBg, 2)
local progressBar = mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.green,
    BorderSizePixel = 0, ZIndex = 4 }, progBg)
round(progressBar, 2); gradTri(progressBar, C.green, C.cyan, C.accent, 0)

local TAB_COUNT = 5
local tabBar = mk("Frame", { Size = UDim2.new(1, -20, 0, 40), Position = UDim2.new(0, 10, 0, 72),
    BackgroundColor3 = C.bgDeep, BorderSizePixel = 0, ZIndex = 2 }, win)
round(tabBar, 12); stroke(tabBar, C.border, 1, 0.4)
pad(tabBar, 4)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 3), VerticalAlignment = Enum.VerticalAlignment.Center }, tabBar)

local tabFrames, tabButtons = {}, {}
local contentHost = mk("Frame", { Size = UDim2.new(1, -20, 1, -172), Position = UDim2.new(0, 10, 0, 120),
    BackgroundTransparency = 1, ZIndex = 2 }, win)

local function makeScroll()
    local sf = mk("ScrollingFrame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        BorderSizePixel = 0, CanvasSize = UDim2.new(0,0,0,0), ScrollBarThickness = 3,
        ScrollBarImageColor3 = C.accent, ZIndex = 2, Visible = false }, contentHost)
    pcall(function() sf.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, sf)
    return sf
end

local function switchTab(name)
    S.ActiveTab = name
    for k,f in pairs(tabFrames) do f.Visible = (k == name) end
    for k,b in pairs(tabButtons) do
        pcall(function()
            if k==name then
                tween(b, TweenInfo.new(0.2), {BackgroundColor3 = C.accent, TextColor3 = Color3.new(1,1,1)})
            else
                tween(b, TweenInfo.new(0.2), {BackgroundColor3 = C.card2, TextColor3 = C.text2})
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
local tabEggs = addTab("eggs", "Биомы", "🗺")
local tabAI = addTab("ai", "AI", "🤖")
local tabDiag = addTab("diag", "Диаг", "🔧")
local tabLog = addTab("log", "Лог", "📜")

setMinimized = function(v)
    S.Minimized = v
    if v then
        tween(win, TweenInfo.new(0.25, Enum.EasingStyle.Quart), {Size = UDim2.new(0, COLL_W, 0, COLL_H)})
        contentHost.Visible = false; tabBar.Visible = false
        logoF.Visible = false; titleL.Visible = false; verBadge.Visible = false
        headerSub.Visible = false; progBg.Visible = false
        statusL.Visible = true; minBtn.Text = "+"
    else
        tween(win, TweenInfo.new(0.25, Enum.EasingStyle.Quart),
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

-- AI WIDGET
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
    BackgroundTransparency = 1, Text = "Анализ игры...",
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
    local a = aiGetAdvice()
    if not a then return end
    S.AI.lastAdvice = a
    pcall(function()
        aiText.Text = (a.icon or "🤖").."  "..(a.text or "")
        aiText.TextColor3 = a.color or C.text
        aiSub.Text = a.action or ""
        aiIcon.Text = a.icon or "🤖"
        stroke(aiIcon, a.color or C.cyan, 1, 0.5)
    end)
end
task.spawn(function() while win.Parent do task.wait(2); pcall(aiUpdateWidget) end end)

-- UI primitives
local SEC_H, TOG_H, SLD_H, BTN_H = 28, 42, 54, 38

local function section(parent, txt, icon, order, accentColor)
    local f = mk("Frame", { Size = UDim2.new(1,0,0,SEC_H), BackgroundColor3 = C.card2,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 3 }, parent)
    round(f, 10); stroke(f, C.border2, 1, 0.5)
    local bar = mk("Frame", { Size = UDim2.new(0, 4, 0, 16), Position = UDim2.new(0, 10, 0.5, -8),
        BackgroundColor3 = accentColor or C.accent, BorderSizePixel = 0, ZIndex = 4 }, f)
    round(bar, 2); grad(bar, accentColor or C.accent, C.cyan, 90)
    mk("TextLabel", { Size = UDim2.new(1, -28, 1, 0), Position = UDim2.new(0, 24, 0, 0),
        BackgroundTransparency = 1, Text = (icon and icon.."  " or "")..txt,
        TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 }, f)
end

local function toggle(parent, label, init, cb, order)
    local card = mk("Frame", { Size = UDim2.new(1,0,0,TOG_H), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 3 }, parent)
    round(card, 10); stroke(card, C.border, 1, 0.3)
    mk("TextLabel", { Size = UDim2.new(1,-80,1,0), Position = UDim2.new(0, 16, 0, 0),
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
            tween(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quart),
                {Position = UDim2.new(1,-21,0.5,-9), BackgroundColor3 = Color3.new(1,1,1)})
            pcall(function() tween(trSt, TweenInfo.new(0.18), {Color = C.green}) end)
        else
            tween(track, TweenInfo.new(0.18, Enum.EasingStyle.Quart), {BackgroundColor3 = C.bgDeep})
            tween(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quart),
                {Position = UDim2.new(0,3,0.5,-9), BackgroundColor3 = C.dim})
            pcall(function() tween(trSt, TweenInfo.new(0.18), {Color = C.border2}) end)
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
        tween(b, TweenInfo.new(0.15), {BackgroundTransparency = color and 0.7 or 0})
    end) end)
    b.MouseLeave:Connect(function() pcall(function()
        tween(b, TweenInfo.new(0.15), {BackgroundTransparency = color and 0.85 or 0})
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

-- notify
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
    tween(c, TweenInfo.new(0.25, Enum.EasingStyle.Quart), {Position = UDim2.new(0,0,0,0)})
    task.delay(3, function()
        if c and c.Parent then
            tween(c, TweenInfo.new(0.25), {Position = UDim2.new(1,320,0,0), BackgroundTransparency = 1})
            task.wait(0.25); if c then c:Destroy() end
        end
    end)
end
_G._kaisarNotify = function(text, color) pcall(function() notify(text, color) end) end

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
local renderList, renderBiomes, refreshAdviceUI, refreshAnalysisUI

-- ═════════ FARM TAB ═════════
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
refs.noclipToggle = toggle(tabFarm, "Noclip", S.Noclip.on, function(on) setNoclip(on); saveCfg() end, ord); ord = ord + 1
refs.infJumpToggle = toggle(tabFarm, "Бесконечный прыжок", S.Phys.InfJump, function(on)
    S.Phys.InfJump=on; if on then startInfJump() else stopInfJump() end; saveCfg()
end, ord); ord = ord + 1
refs.godToggle = toggle(tabFarm, "Godmode", S.Phys.God, function(on)
    S.Phys.God=on; if on then startGod() else stopGod() end; saveCfg()
end, ord); ord = ord + 1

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
for _, m in ipairs({"instant","moveto"}) do
    local btn = mk("TextButton", { Size = UDim2.new(1/2, -2, 1, 0), BackgroundColor3 = C.card2,
        BorderSizePixel = 0, Text = m, TextColor3 = C.text2,
        Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false, Active = true, ZIndex = 4 }, tpBtnRow)
    round(btn, 7)
    btn.MouseButton1Click:Connect(function() setTpMode(m) end)
    tpModeBtns[m] = btn
end
setTpMode(S.TPMode)
refs.tpFallbackToggle = toggle(tabFarm, "TP Fallback", S.TPFallback, function(on) S.TPFallback = on; saveCfg() end, ord); ord = ord + 1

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
for _, mode in ipairs({"auto", "strict", "contains"}) do
    local btn = mk("TextButton", { Size = UDim2.new(1/3, -3, 1, 0), BackgroundColor3 = C.card2,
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
    if #list > 0 then S.EggKeywords = list; saveCfg() end
end, ord); ord = ord + 1
refs.scanRangeSlider = slider(tabFarm, "Радиус скана (м)", 100, 5000, S.ScanRange, function(v) S.ScanRange=v; saveCfg() end, ord); ord = ord + 1
refs.grabSlider = slider(tabFarm, "Таймаут grab (с)", 1, 8, S.GrabTimeout, function(v) S.GrabTimeout=v; saveCfg() end, ord); ord = ord + 1
refs.hlToggle = toggle(tabFarm, "Highlight", S.HighlightOn, function(on) S.HighlightOn=on; saveCfg(); applyVis() end, ord); ord = ord + 1
refs.espToggle = toggle(tabFarm, "ESP", S.ESPOn, function(on) S.ESPOn=on; saveCfg(); applyVis() end, ord); ord = ord + 1

local scanLabel = badge(tabFarm, "Предметов: 0", C.dim, ord); ord = ord + 1
local statLabel = label(tabFarm, "Стат: —", C.dim, ord, 42); ord = ord + 1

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
    statLabel.Text = ("Всего: %d · egg:%d · tool:%d · prompt:%d\nНайдено: %d · биомов: %d · %.2fs"):format(
        S.ScanStats.lastObjects, S.ScanStats.lastEggs, S.ScanStats.lastTools,
        S.ScanStats.lastPrompts, S.ScanStats.lastFound,
        (function() local n=0; for _ in pairs(S.Biomes) do n=n+1 end; return n end)(),
        S.ScanStats.lastTime)
    statLabel.TextColor3 = #S.Items > 0 and C.green or C.red
    renderList(); renderBiomes(); updProgBar()
    notify(("Найдено: %d"):format(#S.Items), #S.Items > 0 and C.green or C.gold)
end, ord); ord = ord + 1

local listScroll = mk("ScrollingFrame", { Size = UDim2.new(1,0,0,160), BackgroundColor3 = C.bgDeep,
    BorderSizePixel = 0, CanvasSize = UDim2.new(0,0,0,0), ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.accent, LayoutOrder = ord, ZIndex = 3 }, tabFarm)
round(listScroll, 10); stroke(listScroll, C.border, 1, 0.5); pad(listScroll, 6)
pcall(function() listScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, listScroll)
ord = ord + 1

renderList = function()
    for _,c in ipairs(listScroll:GetChildren()) do
        if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end
    end
    for i,e in ipairs(S.Items) do
        if i > 50 then break end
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
        mk("TextLabel", { Size = UDim2.new(0, 90, 1, 0), Position = UDim2.new(1,-160,0,0),
            BackgroundTransparency = 1, Text = ("%.0fm · %s"):format(e.dist, e.biome or "?"),
            TextColor3 = e.dist<100 and C.green or C.gold,
            Font = Enum.Font.GothamBold, TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 5 }, row)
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

section(tabFarm, "Запуск", "🚀", ord, C.green); ord = ord + 1
label(tabFarm, "После каждого яйца → спавн → следующее", C.cyan, ord, 22); ord = ord + 1
refs.postReturnSlider = slider(tabFarm, "Пауза на спавне (с)", 0, 5, S.PostReturnDelay, function(v) S.PostReturnDelay=v; saveCfg() end, ord, 1); ord = ord + 1
refs.repeatToggle = toggle(tabFarm, "Авто-повтор", S.AutoRepeat, function(on) S.AutoRepeat=on; saveCfg() end, ord); ord = ord + 1

button(tabFarm, "🥚  СОБРАТЬ ВСЁ", C.green, function()
    if S.AutoThread then notify("Уже идёт", C.gold); return end
    if not S.SpawnPos then notify("Спавн не запомнен", C.gold); return end
    if #S.Items==0 then scanAll(); applyVis() end
    if #S.Items==0 then notify("Ничего. Жми Скан", C.gold); return end
    notify(("Собираю %d"):format(#S.Items), C.green)
    stealAll()
end, ord, 50); ord = ord + 1
button(tabFarm, "⏹  СТОП", C.red, function()
    S.Auto=false
    if S.AutoThread then pcall(task.cancel, S.AutoThread); S.AutoThread=nil end
    setSub("стоп"); notify("Стоп", C.red)
end, ord); ord = ord + 1

-- ═════════ BIOMES TAB ═════════
ord = 1
section(tabEggs, "Анализ игры", "🧬", ord, C.neon); ord = ord + 1
local analysisLbl = label(tabEggs, "Жди автоанализа...", C.dim, ord, 90); ord = ord + 1
refreshAnalysisUI = function()
    if S.DetectedGame then
        analysisLbl.Text = ("🎮 Тип: %s\n"):format(S.DetectedGame)..
            ("🥚 strict: %d · contains: %d\n"):format(
                (S.DetectedStats and S.DetectedStats.strictEggs) or 0,
                (S.DetectedStats and S.DetectedStats.containsEggs) or 0)..
            ("🛠 prompts: %d · tools: %d\n"):format(
                (S.DetectedStats and S.DetectedStats.prompts) or 0,
                (S.DetectedStats and S.DetectedStats.tools) or 0)..
            ("⚙ EggMode: %s · Scan: %s"):format(S.EggMode, S.ScanMode)
        analysisLbl.TextColor3 = C.green
    else
        analysisLbl.Text = "Автоанализ не завершён"
        analysisLbl.TextColor3 = C.dim
    end
end

button(tabEggs, "🌐  Сканировать + биомы", C.cyan, function()
    local ok2, e = pcall(scanAll)
    if not ok2 then
        analysisLbl.Text = "Ошибка: "..tostring(e):sub(1,80)
        analysisLbl.TextColor3 = C.red
        return
    end
    applyVis()
    renderBiomes()
    refreshAnalysisUI()
end, ord); ord = ord + 1

section(tabEggs, "Биомы", "🗺", ord, C.gold); ord = ord + 1
local biomeInfoLbl = badge(tabEggs, "Биомов: 0 · нажми Сканировать", C.dim, ord); ord = ord + 1

-- horizontal scroll для кнопок биомов
local biomeRow = mk("Frame", { Size = UDim2.new(1,0,0,34), BackgroundColor3 = C.bgDeep,
    BorderSizePixel = 0, LayoutOrder = ord, ZIndex = 3 }, tabEggs)
round(biomeRow, 10); pad(biomeRow, 4)
ord = ord + 1
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 3), VerticalAlignment = Enum.VerticalAlignment.Center }, biomeRow)

local biomeBtns = {}
renderBiomes = function()
    -- clear
    for _, c in ipairs(biomeRow:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    biomeBtns = {}
    local biomeNames = {}
    for name in pairs(S.Biomes) do table.insert(biomeNames, name) end
    table.sort(biomeNames, function(a,b)
        return S.Biomes[a].count > S.Biomes[b].count
    end)
    local totalCount = 0
    for _, b in pairs(S.Biomes) do totalCount = totalCount + b.count end
    -- All button
    local allBtn = mk("TextButton", { Size = UDim2.new(0, 70, 1, 0), BackgroundColor3 = C.accent,
        BorderSizePixel = 0, Text = ("Все (%d)"):format(totalCount), TextColor3 = Color3.new(1,1,1),
        Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false, Active = true, ZIndex = 4 }, biomeRow)
    round(allBtn, 7)
    allBtn.MouseButton1Click:Connect(function()
        S.StartBiome = "all"; saveCfg()
        for _, b in pairs(biomeBtns) do
            pcall(function()
                tween(b, TweenInfo.new(0.15), {BackgroundColor3 = C.card2, TextColor3 = C.text2})
            end)
        end
        tween(allBtn, TweenInfo.new(0.15), {BackgroundColor3 = C.accent, TextColor3 = Color3.new(1,1,1)})
        scanAll(); applyVis(); renderList()
        notify("Все биомы", C.accent)
    end)
    biomeBtns["all"] = allBtn
    if S.StartBiome == "all" then
        allBtn.BackgroundColor3 = C.accent
    else
        allBtn.BackgroundColor3 = C.card2
        allBtn.TextColor3 = C.text2
    end
    -- biome buttons
    for _, name in ipairs(biomeNames) do
        local b = S.Biomes[name]
        local lbl = ("%s (%d)"):format(name, b.count)
        local w = math.min(#lbl * 8 + 20, 140)
        local btn = mk("TextButton", { Size = UDim2.new(0, w, 1, 0), BackgroundColor3 = C.card2,
            BorderSizePixel = 0, Text = lbl, TextColor3 = C.text2,
            Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false, Active = true, ZIndex = 4 }, biomeRow)
        round(btn, 7)
        if S.StartBiome == name then
            btn.BackgroundColor3 = C.accent; btn.TextColor3 = Color3.new(1,1,1)
        end
        btn.MouseButton1Click:Connect(function()
            S.StartBiome = name; saveCfg()
            for _, bb in pairs(biomeBtns) do
                pcall(function()
                    tween(bb, TweenInfo.new(0.15), {BackgroundColor3 = C.card2, TextColor3 = C.text2})
                end)
            end
            tween(btn, TweenInfo.new(0.15), {BackgroundColor3 = C.accent, TextColor3 = Color3.new(1,1,1)})
            scanAll(); applyVis(); renderList()
            notify(("Биом: %s (%d)"):format(name, b.count), C.cyan)
        end)
        biomeBtns[name] = btn
    end
    biomeInfoLbl.Text = ("Биомов: %d · предметов: %d · старт: %s"):format(
        #biomeNames, totalCount, S.StartBiome ~= "all" and S.StartBiome or "все")
    biomeInfoLbl.TextColor3 = totalCount > 0 and C.green or C.dim
end
renderBiomes()

section(tabEggs, "Все яйца в игре", "🥚", ord, C.gold); ord = ord + 1
local trackerScroll = mk("ScrollingFrame", { Size = UDim2.new(1,0,0,260), BackgroundColor3 = C.bgDeep,
    BorderSizePixel = 0, CanvasSize = UDim2.new(0,0,0,0), ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.accent, LayoutOrder = ord, ZIndex = 3 }, tabEggs)
round(trackerScroll, 10); stroke(trackerScroll, C.border, 1, 0.5); pad(trackerScroll, 6)
pcall(function() trackerScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, trackerScroll)
ord = ord + 1

local function renderTracker()
    for _,c in ipairs(trackerScroll:GetChildren()) do
        if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end
    end
    local entries = {}
    for name, info in pairs(S.GlobalIndex) do
        if info.isEgg then
            table.insert(entries, {name=name, count=info.count, taken=S.Progress[name] == true, biome=info.biome})
        end
    end
    if #entries == 0 then
        local r = mk("Frame", { Size = UDim2.new(1,0,0,32), BackgroundColor3 = C.card2,
            BorderSizePixel = 0, ZIndex = 4 }, trackerScroll)
        round(r, 8)
        mk("TextLabel", { Size = UDim2.new(1,-20,1,0), Position = UDim2.new(0,12,0,0),
            BackgroundTransparency = 1, Text = "Пусто. Жми «Сканировать + биомы»",
            TextColor3 = C.dim, Font = Enum.Font.GothamMedium, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5 }, r)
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
        mk("TextLabel", { Size = UDim2.new(0, 90, 1, 0), Position = UDim2.new(1, -150, 0, 0),
            BackgroundTransparency = 1, Text = ("×%d · %s"):format(e.count, e.biome or "?"),
            TextColor3 = C.dim, Font = Enum.Font.GothamBold, TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 5 }, row)
        local tpBtn = mk("TextButton", { Size = UDim2.new(0, 50, 0, 20), Position = UDim2.new(1, -54, 0.5, -10),
            BackgroundColor3 = e.taken and C.dim or C.accent, BorderSizePixel = 0,
            Text = "TP", TextColor3 = Color3.new(1,1,1),
            Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false, Active = true, ZIndex = 5 }, row)
        round(tpBtn, 6)
        tpBtn.MouseButton1Click:Connect(function()
            local info = S.GlobalIndex[e.name]
            if info and info.sample and info.sample.Parent then
                local p = objPos(info.sample)
                if p then
                    task.spawn(function()
                        local okTp = tpTo(p + Vector3.new(0,2,0))
                        notify(okTp and ("TP → "..e.name) or "TP fail", okTp and C.green or C.red)
                    end)
                end
            else notify("Объект не найден", C.gold) end
        end)
    end
end
renderTracker()

button(tabEggs, "🔄 Обновить трекер", C.cyan, function()
    globalScan(); renderTracker(); refreshAnalysisUI()
end, ord); ord = ord + 1

-- ═════════ AI TAB ═════════
ord = 1
section(tabAI, "Что делать сейчас", "🤖", ord, C.cyan); ord = ord + 1
local adviceLbl = mk("TextLabel", { Size = UDim2.new(1,0,0,72), BackgroundColor3 = C.bgDeep,
    BorderSizePixel = 0, Text = "…", TextColor3 = C.cyan,
    Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true,
    LayoutOrder = ord, ZIndex = 3 }, tabAI)
round(adviceLbl, 10); stroke(adviceLbl, C.cyan, 1, 0.5); pad(adviceLbl, 12)
ord = ord + 1

refreshAdviceUI = function()
    local a = aiGetAdvice()
    if not a then return end
    adviceLbl.Text = (a.icon or "").."  "..(a.text or "").."\n\n"..(a.action and ("→ "..a.action) or "")
    adviceLbl.TextColor3 = a.color or C.cyan
    stroke(adviceLbl, a.color or C.cyan, 1, 0.5)
end
refreshAdviceUI()

button(tabAI, "🔄 Обновить", C.accent, function() refreshAdviceUI(); notify("Обновлено", C.cyan) end, ord); ord = ord + 1

section(tabAI, "Полный анализ", "📋", ord, C.gold); ord = ord + 1
local analysisAI = mk("TextLabel", { Size = UDim2.new(1,0,0,360), BackgroundColor3 = C.bgDeep,
    BorderSizePixel = 0, Text = "Нажми «Спросить»",
    TextColor3 = C.text, Font = Enum.Font.Code, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = true, LayoutOrder = ord, ZIndex = 3 }, tabAI)
round(analysisAI, 10); stroke(analysisAI, C.gold, 1, 0.5); pad(analysisAI, 10)
ord = ord + 1

button(tabAI, "🔍 Спросить совет", C.gold, function()
    local list = AI.fullAnalysis()
    local lines = {}
    local icons = {critical="🚨", warning="⚠", success="✓", info="ℹ"}
    for i, a in ipairs(list) do
        local ic = icons[a.priority] or "•"
        table.insert(lines, ("%s %s"):format(ic, a.text))
        if a.action ~= "" then table.insert(lines, ("    → "..a.action)) end
    end
    if #lines == 0 then lines = {"Всё ок"} end
    analysisAI.Text = table.concat(lines, "\n")
    notify(("Пунктов: %d"):format(#list), C.cyan)
end, ord); ord = ord + 1

button(tabAI, "🔁 Переанализ игры", C.cyan, function()
    autoAnalyzeGame()
    renderBiomes(); renderTracker(); refreshAnalysisUI()
    notify(("Игра: %s"):format(S.DetectedGame or "?"), C.green)
end, ord); ord = ord + 1

toggle(tabAI, "Показывать виджет внизу", S.AI.showWidget, function(on)
    S.AI.showWidget = on; saveCfg()
    aiWidget.Visible = on
end, ord); ord = ord + 1
if not S.AI.showWidget then aiWidget.Visible = false end

-- ═════════ DIAG ═════════
ord = 1
section(tabDiag, "Инфо", "🔧", ord, C.gold); ord = ord + 1
local diagL = label(tabDiag, "…", C.text, ord, 340); ord = ord + 1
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
        "🎮 DetectedGame: "..(S.DetectedGame or "—"),
        "🥚 EggMode: "..S.EggMode,
        "🔍 ScanMode: "..S.ScanMode,
        "🏠 Spawn: "..(S.SpawnPos and "OK" or "—"),
        "🗺 StartBiome: "..S.StartBiome,
        "",
        "🚀 TP: "..S.TPMode.." · fallback: "..(S.TPFallback and "ON" or "OFF"),
        "   attempts: "..S.ScanStats.lastTpAttempt..
            " · success: "..S.ScanStats.lastTpSuccess..
            " · fail: "..S.ScanStats.lastTpFail,
        "   last: "..(S.Det.lastTpInfo ~= "" and S.Det.lastTpInfo or "—"),
        "",
        "🤚 Grab verification:",
        "   attempts: "..S.ScanStats.lastGrabAttempt,
        "   held: "..S.ScanStats.lastGrabHeld,
        "   backpack: "..S.ScanStats.lastGrabBP,
        "   destroyed: "..S.ScanStats.lastGrabDestroyed,
        "   fail: "..S.ScanStats.lastGrabFail,
        "",
        "📚 Index: "..idxN.." имён",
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
            okTp and C.green or C.red, "tp")
        notify(okTp and ("TP ok · "..("%.1fm"):format(dist)) or "TP FAIL",
            okTp and C.green or C.red)
    end)
end, ord); ord = ord + 1
button(tabDiag, "🧪 Тест grab (ближайший)", C.gold, function()
    if #S.Items == 0 then scanAll() end
    if #S.Items == 0 then notify("Нет предметов", C.gold); return end
    local e = S.Items[1]
    log(("GRAB test → %s"):format(e.name), C.cyan, "info")
    task.spawn(function()
        local okTp = tpTo(e.pos + Vector3.new(0,2,0))
        task.wait(0.15)
        local okG, why = grabAndVerify(e.obj)
        log(("  result: %s (%s)"):format(okG and "✓" or "✗", tostring(why)),
            okG and C.green or C.red, okG and "success" or "fail")
        notify(okG and ("Grab ✓ ("..tostring(why)..")") or ("Grab ✗ ("..tostring(why)..")"),
            okG and C.green or C.red)
    end)
end, ord); ord = ord + 1

-- ═════════ LOG ═════════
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
button(tabLog, "🧹 Очистить", C.red, function() logLines={}; if logLbl then logLbl.Text="" end end, ord); ord = ord + 1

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
            scanAll(); applyVis(); renderList(); renderBiomes(); updProgBar()
            if scanLabel then scanLabel.Text = ("📦 Предметов: %d"):format(#S.Items) end
        end)
        notify("F3 скан", C.cyan)
    end
    if i.KeyCode == Enum.KeyCode.F4 then switchTab("farm") end
    if i.KeyCode == Enum.KeyCode.F5 then switchTab("eggs") end
    if i.KeyCode == Enum.KeyCode.F6 then switchTab("ai") end
    if i.KeyCode == Enum.KeyCode.F7 then switchTab("diag") end
    if i.KeyCode == Enum.KeyCode.F8 then switchTab("log") end
end)

-- Animated open
win.Size = UDim2.new(0, 0, 0, 0)
tween(win, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
    {Size = S.CompactUI and UDim2.new(0, COMP_W, 0, COMP_H) or UDim2.new(0, WIN_W, 0, WIN_H)})

switchTab("farm")
notify("Kaisar v24 · verify grab + биомы", C.accent)

-- АВТОАНАЛИЗ ИГРЫ через 2 сек
task.delay(2, function()
    pcall(function()
        autoAnalyzeGame()
        renderBiomes()
        renderTracker()
        refreshAnalysisUI()
        local gameName = S.DetectedGame or "generic"
        notify(("Игра: %s · EggMode: %s"):format(gameName, S.EggMode), C.green)
        if S.SpawnPos then notify("Спавн авто-определён", C.cyan) end
    end)
end)

end)

if ok then
    print("[Kaisar Lite v24] ✓ OK")
else
    warn("[Kaisar Lite v24] FATAL: " .. tostring(err))
    if debug and debug.traceback then warn(debug.traceback()) end
end
