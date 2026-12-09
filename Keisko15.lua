-- Luau, Roblox executor, client-side (SOLARA-friendly)
-- Kaisar Lite v17 — unified farm tab, smart held upgrade, bugfixes

print("[Kaisar Lite v17] BOOT")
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
if not PlayerGui then warn("[Kaisar v17] нет PlayerGui"); return end
for _, o in ipairs(PlayerGui:GetChildren()) do
    if o:IsA("ScreenGui") and o.Name:match("^Kaisar") then pcall(function() o:Destroy() end) end
end

local CFG = "kaisar_v17.json"
local CFG_SLOT = "kaisar_v17_slot%d.json"
local PROG = "kaisar_v17_progress.json"
local IDX = "kaisar_v17_index.json"

local C = {
    bg=Color3.fromRGB(11,11,17), card=Color3.fromRGB(22,22,32), card2=Color3.fromRGB(31,31,44),
    hover=Color3.fromRGB(48,48,64), accent=Color3.fromRGB(139,92,246), accent2=Color3.fromRGB(59,130,246),
    green=Color3.fromRGB(34,197,94), red=Color3.fromRGB(239,68,68), gold=Color3.fromRGB(251,191,36),
    cyan=Color3.fromRGB(34,211,238), text=Color3.fromRGB(230,230,236), dim=Color3.fromRGB(120,120,134),
    border=Color3.fromRGB(46,46,64), orange=Color3.fromRGB(249,115,22),
}

local function mk(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props) do pcall(function() o[k] = v end) end
    o.Parent = parent; return o
end
local function round(o, r) local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 6); c.Parent = o end
local function stroke(o, col, th)
    local s = Instance.new("UIStroke"); s.Color = col or C.border; s.Thickness = th or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = o; return s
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
    local ch = LP.Character
    if not ch then return nil end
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
local function waitChar(t)
    t = t or 5; local t0=tick()
    while tick()-t0<t do if getRoot() then return true end; task.wait(0.1) end
    return false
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
        s.Volume = 0.3; s.Parent = SoundSvc; s:Play()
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

-- ═════════ DETECTION ═════════
local function isEggNameStr(name)
    if type(name) ~= "string" then return false end
    return string.match(string.lower(name), "^egg%d+$") ~= nil
end
local function isEggName(o)
    return o and o.Name and isEggNameStr(o.Name)
end
local function hasPromptWithAction(o)
    local ok2, res = pcall(function()
        local prompt = o:FindFirstChildWhichIsA("ProximityPrompt", true)
        if not prompt or not prompt.Enabled then return false end
        local at = " "..string.lower(prompt.ActionText or "").." "
        for _, w in ipairs({"take","collect","pick","grab","steal","open","claim","get","use","buy","harvest","mine","fish"}) do
            if at:find(" "..w.." ", 1, true) then return true end
        end
        return false
    end)
    return ok2 and res or false
end
local function hasClick(o)
    local ok2, res = pcall(function()
        local click = o:FindFirstChildWhichIsA("ClickDetector", true)
        if not click then return false end
        return click.Enabled ~= false
    end)
    return ok2 and res or false
end
local function detectItem(o)
    local ok2, res = pcall(function()
        if isEggName(o) then return "egg" end
        if o:IsA("Tool") then return "tool" end
        if o:IsA("Model") or o:IsA("BasePart") then
            if hasPromptWithAction(o) then return "prompt" end
            if hasClick(o) then return "click" end
        end
        return nil
    end)
    return ok2 and res or nil
end

-- ═════════ EGG RANKING ═════════
local function eggNumber(name)
    if not isEggNameStr(name) then return nil end
    local n = string.match(string.lower(name), "^egg(%d+)$")
    return n and tonumber(n) or nil
end
local function findBestEggByNumber()
    local best, bestN = nil, -1
    for name in pairs(S.GlobalIndex) do
        local n = eggNumber(name)
        if n and n > bestN then best, bestN = name, n end
    end
    return best, bestN
end
local function findRarestEgg()
    local best, minC = nil, math.huge
    for name, info in pairs(S.GlobalIndex) do
        if isEggNameStr(name) then
            if info.count < minC then best, minC = name, info.count end
        end
    end
    return best, minC
end
local function findMostCommonEgg()
    local best, maxC = nil, -1
    for name, info in pairs(S.GlobalIndex) do
        if isEggNameStr(name) then
            if info.count > maxC then best, maxC = name, info.count end
        end
    end
    return best, maxC
end

-- ═════════ STATE ═════════
local S = {
    Speed = {on=false, val=100, conn=nil},
    Jump = {on=false, val=300, conn=nil},
    Fly = {on=false, speed=80, bv=nil, bg=nil},
    Noclip = {on=false, conn=nil},
    Phys = { HipHeight=2, Health=100, MaxHealth=100, Scale=1.0, Mass=1,
             Gravity=196.2, InfJump=false, God=false, ApplyHealth=false },
    Items = {}, Locations = {}, CurrentLocation = nil, Clusters = {},
    ScanMode = "all", ClusterRadius = 40,
    ScanRange = 2000, TPMode = "moveto",
    WalkBoost = 500, TweenSpeed = 500,
    Auto=false, AutoThread=nil, Total=0, Fail=0,
    SpawnPos=nil, ReturnEach=false, ReturnEnd=true, ReturnBetweenClusters=true,
    LocationOnly=true, GrabTimeout=3,
    PostReturnDelay=1.0, BetweenItemsDelay=0.1,
    AutoRepeat=false, Minimized=false, TSP=true, CompactUI=false,
    AntiAFK=true, AntiAFKThread=nil,
    Blacklist={}, Whitelist={}, Progress={},
    HighlightOn=false, ESPOn=false, HighlightObjs={}, ESPObjs={},
    ScriptURL="", AutoScanOn=false, AutoScanInterval=30, AutoScanThread=nil,
    ResetStuck=true, StuckThreshold=6, NativeNotify=true, FilterOnlyNew=false,
    SessionStart=tick(), SessionTaken=0, ActiveTab="main",
    GlobalIndex = {}, Analyze = nil, AutoGlobalScan = true,
    -- v17 swap
    SwapMode = "max",       -- "max" / "rare" / "manual"
    AutoSwapOn = false,
    AutoSwapMode = "max",   -- "max" / "rare" / "manual"
    AutoSwapManualTarget = "",
    ManualTarget = "",
    HeldWatcher = nil,
    Det = { MinTPInterval=0.35, TPJitter=2.5, HumanizeTween=true,
            PromptCooldown=0.15, enabled=true, lastTP=0, lastPrompt=0, blocked=0, adjusted=0 },
    ScanStats = { lastObjects=0, lastFound=0, lastTime=0, lastError="" },
}

-- ═════════ ANTI-DETECT ═════════
local function detCanTP()
    local now = tick()
    if now - S.Det.lastTP < S.Det.MinTPInterval then
        S.Det.blocked = S.Det.blocked + 1
        task.wait(S.Det.MinTPInterval - (now - S.Det.lastTP))
        return detCanTP()
    end
    S.Det.lastTP = tick(); return true
end
local function detJitterPos(pos)
    local j = S.Det.TPJitter
    return pos + Vector3.new((math.random()*2-1)*j, math.random()*2, (math.random()*2-1)*j)
end
local function detCanPrompt()
    local now = tick()
    if now - S.Det.lastPrompt < S.Det.PromptCooldown then
        S.Det.blocked = S.Det.blocked + 1
        task.wait(S.Det.PromptCooldown - (now - S.Det.lastPrompt))
    end
    S.Det.lastPrompt = tick(); return true
end

-- ═════════ SAVE/LOAD ═════════
local function sw(p,d) if API.writefile then pcall(function() writefile(p,d) end) end end
local function sr(p) if not API.readfile then return nil end local o,d; pcall(function() d=readfile(p) end); return d end
local function cfgSer()
    return HttpSvc:JSONEncode({
        Speed={on=S.Speed.on,val=S.Speed.val}, Jump={on=S.Jump.on,val=S.Jump.val},
        Fly={on=S.Fly.on,speed=S.Fly.speed}, Noclip=S.Noclip.on, Phys=S.Phys,
        ScanMode=S.ScanMode, ClusterRadius=S.ClusterRadius,
        ScanRange=S.ScanRange, TPMode=S.TPMode, WalkBoost=S.WalkBoost, TweenSpeed=S.TweenSpeed,
        SpawnPos=S.SpawnPos and {X=S.SpawnPos.X,Y=S.SpawnPos.Y,Z=S.SpawnPos.Z} or nil,
        ReturnEach=S.ReturnEach, ReturnEnd=S.ReturnEnd, ReturnBetweenClusters=S.ReturnBetweenClusters,
        LocationOnly=S.LocationOnly, GrabTimeout=S.GrabTimeout,
        PostReturnDelay=S.PostReturnDelay, BetweenItemsDelay=S.BetweenItemsDelay,
        AutoRepeat=S.AutoRepeat, TSP=S.TSP,
        Blacklist=S.Blacklist, Whitelist=S.Whitelist,
        HighlightOn=S.HighlightOn, ESPOn=S.ESPOn, ScriptURL=S.ScriptURL,
        AutoScanOn=S.AutoScanOn, AutoScanInterval=S.AutoScanInterval,
        ResetStuck=S.ResetStuck, NativeNotify=S.NativeNotify, FilterOnlyNew=S.FilterOnlyNew,
        CompactUI=S.CompactUI, AutoGlobalScan=S.AutoGlobalScan,
        SwapMode=S.SwapMode, AutoSwapOn=S.AutoSwapOn, AutoSwapMode=S.AutoSwapMode,
        AutoSwapManualTarget=S.AutoSwapManualTarget, ManualTarget=S.ManualTarget,
    })
end
local function cfgApply(c)
    if type(c)~="table" then return end
    if type(c.Speed)=="table" then S.Speed.on=c.Speed.on==true; S.Speed.val=tonumber(c.Speed.val) or S.Speed.val end
    if type(c.Jump)=="table" then S.Jump.on=c.Jump.on==true; S.Jump.val=tonumber(c.Jump.val) or S.Jump.val end
    if type(c.Fly)=="table" then S.Fly.on=c.Fly.on==true; S.Fly.speed=tonumber(c.Fly.speed) or S.Fly.speed end
    S.Noclip.on=c.Noclip==true
    if type(c.Phys)=="table" then for k,v in pairs(S.Phys) do if c.Phys[k]~=nil then S.Phys[k]=c.Phys[k] end end end
    S.ScanMode=c.ScanMode or S.ScanMode
    S.ClusterRadius=tonumber(c.ClusterRadius) or S.ClusterRadius
    S.ScanRange=tonumber(c.ScanRange) or S.ScanRange
    S.TPMode=c.TPMode or S.TPMode
    S.WalkBoost=tonumber(c.WalkBoost) or S.WalkBoost
    S.TweenSpeed=tonumber(c.TweenSpeed) or S.TweenSpeed
    if c.SpawnPos then pcall(function() S.SpawnPos=Vector3.new(c.SpawnPos.X,c.SpawnPos.Y,c.SpawnPos.Z) end) end
    S.ReturnEach=c.ReturnEach==true; S.ReturnEnd=c.ReturnEnd~=false
    S.ReturnBetweenClusters=c.ReturnBetweenClusters~=false
    S.LocationOnly=c.LocationOnly~=false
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
    S.ResetStuck=c.ResetStuck~=false; S.NativeNotify=c.NativeNotify~=false
    S.FilterOnlyNew=c.FilterOnlyNew==true; S.CompactUI=c.CompactUI==true
    S.AutoGlobalScan=c.AutoGlobalScan~=false
    S.SwapMode=c.SwapMode or S.SwapMode
    S.AutoSwapOn=c.AutoSwapOn==true
    S.AutoSwapMode=c.AutoSwapMode or S.AutoSwapMode
    S.AutoSwapManualTarget=c.AutoSwapManualTarget or ""
    S.ManualTarget=c.ManualTarget or ""
end
local function saveCfg() sw(CFG, cfgSer()) end
local function loadCfg()
    local r = sr(CFG); if not r or r=="" then return end
    local o,c = pcall(function() return HttpSvc:JSONDecode(r) end)
    if o then cfgApply(c) end
end
local function saveSlot(n) sw((CFG_SLOT):format(n), cfgSer()) end
local function loadSlot(n)
    local r = sr((CFG_SLOT):format(n)); if not r or r=="" then return false end
    local o,c = pcall(function() return HttpSvc:JSONDecode(r) end)
    if o then cfgApply(c); saveCfg(); return true end; return false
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
local function progCount() local n=0; for _ in pairs(S.Progress) do n=n+1 end; return n end
local function inList(l,v) for _,x in ipairs(l) do if x==v then return true end end; return false end

loadCfg(); loadProg()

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
local pushConn
local function startPush()
    if pushConn then return end
    pushConn = RunService.Heartbeat:Connect(function()
        if S.Phys.Mass<=1 then return end
        local h=getHum(); if not h then return end
        local r=getRoot(); if not r then return end
        local dir=h.MoveDirection
        local bf=r:FindFirstChild("KaisarPush")
        if dir.Magnitude<0.05 then if bf then bf.Force=Vector3.zero end; return end
        if not bf then bf=Instance.new("BodyForce"); bf.Name="KaisarPush"; bf.Parent=r end
        bf.Force = dir * (S.Phys.Mass * 500)
    end)
end
startPush()

LP.CharacterAdded:Connect(function()
    task.wait(0.6)
    pcall(applyPhys)
    if S.Phys.InfJump then startInfJump() end
    if S.Phys.God then startGod() end
end)
task.delay(0.3, applyPhys)
task.delay(0.3, function() pcall(function() WS.Gravity = S.Phys.Gravity end) end)

-- TP
local function tpMoveTo(p, to)
    to = to or 5
    local h=getHum(); if not h then return false end
    local old = h.WalkSpeed
    pcall(function() h.WalkSpeed = S.WalkBoost end)
    h:MoveTo(p); local st=tick()
    while tick()-st<to do
        local r=getRoot(); if not r or not r.Parent then break end
        if (r.Position-p).Magnitude < 6 then break end
        task.wait(0.05)
    end
    pcall(function() h.WalkSpeed = S.Speed.on and S.Speed.val or old end)
    return true
end
local function tpTween(p, sp)
    sp = sp or S.TweenSpeed
    local r=getRoot(); if not r then return false end
    local d=(r.Position-p).Magnitude
    if d<1 then return true end
    if S.Det.HumanizeTween then sp = sp * (0.8 + math.random()*0.4); S.Det.adjusted = S.Det.adjusted + 1 end
    pcall(function()
        local tw=TweenSvc:Create(r, TweenInfo.new(math.max(d/sp,0.05), Enum.EasingStyle.Linear), {CFrame=CFrame.new(p)})
        tw:Play(); tw.Completed:Wait()
    end)
    return true
end
local function tpInstant(p) local r=getRoot(); if not r then return false end; r.CFrame=CFrame.new(p); return true end
local function tpTo(p)
    if not p or not getRoot() then return false end
    detCanTP()
    local jp = detJitterPos(p)
    if S.TPMode=="moveto" then return tpMoveTo(jp)
    elseif S.TPMode=="tween" then return tpTween(jp)
    else return tpInstant(jp) end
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
    r.CFrame = CFrame.new(S.SpawnPos + Vector3.new(0,3,0)); return true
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

-- SCAN
local function scanAll()
    local t0 = tick()
    S.Items = {}; S.Locations = {}; S.Clusters = {}; S.CurrentLocation = nil
    local r = getRoot()
    if not r then S.ScanStats.lastError = "нет HumanoidRootPart"; return {} end
    local myPos = r.Position
    local raw = {}
    local desc = getDescBatched()
    local total = #desc
    local errCount = 0
    for i = 1, total do
        local o = desc[i]
        local ok2 = pcall(function()
            if o == WS then return end
            if LP.Character and o:IsDescendantOf(LP.Character) then return end
            if not (o:IsA("Model") or o:IsA("Tool") or o:IsA("BasePart")) then return end
            local kind = detectItem(o)
            if not kind then return end
            if S.ScanMode=="eggs" and kind~="egg" then return end
            if S.ScanMode=="items" and kind=="egg" then return end
            if #S.Blacklist>0 and inList(S.Blacklist, o.Name) then return end
            if #S.Whitelist>0 and not inList(S.Whitelist, o.Name) then return end
            if S.FilterOnlyNew and S.Progress[o.Name] then return end
            local p = objPos(o)
            if not p then return end
            local d = (p-myPos).Magnitude
            if d > S.ScanRange then return end
            local loc = topContainer(o)
            table.insert(raw, {obj=o, pos=p, dist=d, name=o.Name, loc=loc, kind=kind})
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
    S.ScanStats.lastFound = #S.Items
    S.ScanStats.lastTime = tick() - t0
    S.ScanStats.lastError = errCount>0 and ("ошибок: "..errCount) or ""
    return S.Items
end

local clusterize
clusterize = function(items, radius)
    local clusters = {}
    local assigned = {}
    for i, e in ipairs(items) do
        if not assigned[i] then
            local cluster = {eggs={}, center=e.pos, count=0}
            table.insert(cluster.eggs, e); assigned[i]=true
            local idx = 1
            while idx <= #cluster.eggs do
                local base = cluster.eggs[idx].pos
                for j = i+1, #items do
                    if not assigned[j] then
                        if (items[j].pos - base).Magnitude <= radius then
                            table.insert(cluster.eggs, items[j]); assigned[j]=true
                        end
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

local function globalScan()
    local t0 = tick()
    local idx = {}
    local total = 0
    local kinds = {egg=0, tool=0, prompt=0, click=0}
    local desc = getDescBatched()
    for i = 1, #desc do
        local o = desc[i]
        pcall(function()
            if o == WS then return end
            if LP.Character and o:IsDescendantOf(LP.Character) then return end
            if not (o:IsA("Model") or o:IsA("Tool") or o:IsA("BasePart")) then return end
            total = total + 1
            local key = o.Name
            if not idx[key] then
                idx[key] = {count=0, kinds={}, hasPrompt=false, hasClick=false,
                    sample=o, pos=objPos(o), class=o.ClassName}
            end
            idx[key].count = idx[key].count + 1
            local k = detectItem(o)
            if k then
                kinds[k] = kinds[k] + 1
                if not idx[key].kinds[k] then idx[key].kinds[k]=true; idx[key].primaryKind=k end
            end
            if not idx[key].hasPrompt and hasPromptWithAction(o) then idx[key].hasPrompt = true end
            if not idx[key].hasClick and hasClick(o) then idx[key].hasClick = true end
        end)
        if i % 300 == 0 then task.wait() end
    end
    S.GlobalIndex = idx
    local save = {}
    for name, info in pairs(idx) do
        save[name] = {count=info.count, class=info.class, kinds=info.kinds, hasPrompt=info.hasPrompt, hasClick=info.hasClick}
    end
    pcall(function() sw(IDX, HttpSvc:JSONEncode(save)) end)
    local a = { totalNames=0, totalObjs=0, byKind={egg=0,tool=0,prompt=0,click=0,other=0}, patterns={}, top={} }
    for name, info in pairs(idx) do
        a.totalNames = a.totalNames + 1
        a.totalObjs = a.totalObjs + info.count
        if info.primaryKind then a.byKind[info.primaryKind] = a.byKind[info.primaryKind] + info.count
        else a.byKind.other = a.byKind.other + info.count end
        local base = string.match(name, "^([%a_]+)%d*$")
        if base and #base > 1 then
            base = string.lower(base)
            if not a.patterns[base] then a.patterns[base] = {count=0, names={}} end
            a.patterns[base].count = a.patterns[base].count + info.count
            if #a.patterns[base].names < 5 then table.insert(a.patterns[base].names, name) end
        end
    end
    local byCount = {}
    for name, info in pairs(idx) do table.insert(byCount, {name=name, count=info.count, kind=info.primaryKind}) end
    table.sort(byCount, function(x,y) return x.count > y.count end)
    for i = 1, math.min(30, #byCount) do table.insert(a.top, byCount[i]) end
    S.Analyze = a
    S.ScanStats.lastObjects = #desc
    S.ScanStats.lastTime = tick() - t0
    return a, total, kinds, #desc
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
                    h.FillColor = col; h.OutlineColor = C.cyan; h.FillTransparency = 0.55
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
                        tl.Font = Enum.Font.Code; tl.TextSize = 11
                        tl.Text = ("[%s] %s · %.0fm"):format(e.kind, e.name, e.dist)
                        tl.Parent = bb
                        table.insert(S.ESPObjs, bb)
                    end
                end)
            end
        end
    end
end

-- GRAB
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
    if not waitChar(3) then log("нет персонажа", C.gold, "fail"); return false end
    log(("→ [%s] %s (%.0fm)"):format(egg.kind or "?", egg.name, egg.dist), C.cyan, "tp")
    sound(SFX.tp)
    tpTo(egg.pos + Vector3.new(0,2,0))
    task.wait(0.1)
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
            log(("═══ Раунд %d: %d кластеров / %d ═══"):format(round, nClusters, #S.Items), C.accent, "info")
            setSub(("R%d · 0/%d"):format(round, nClusters))
            for ci, cluster in ipairs(S.Clusters) do
                if not S.Auto then break end
                setSub(("R%d · %d/%d"):format(round, ci, nClusters))
                stealCluster(cluster)
                if S.ReturnBetweenClusters and S.SpawnPos then
                    if waitChar(3) then
                        returnSpawnInst()
                        if S.PostReturnDelay>0 then task.wait(S.PostReturnDelay) end
                    end
                end
            end
            if S.ReturnEnd and not S.ReturnBetweenClusters and S.SpawnPos then
                if waitChar(3) then returnSpawnInst(); if S.PostReturnDelay>0 then task.wait(S.PostReturnDelay) end end
            end
            if not S.Auto then break end
            if not S.AutoRepeat then
                log(("═══ END: %d ✓ / %d ✗ ═══"):format(S.Total, S.Fail), C.accent, "info")
                setSub(("END: %d ✓ / %d ✗"):format(S.Total, S.Fail))
                break
            end
            scanAll(); applyVis()
            if #S.Items==0 then break end
            round = round + 1
            if round>50 then break end
        end
        S.Auto=false; S.AutoThread=nil
        if S.NativeNotify then pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {Title="Kaisar", Text=("Собрано: %d / %d"):format(S.Total, S.Fail), Duration=3})
        end) end
    end)
end
scanRef = function() scanAll(); applyVis() end

-- REPLACE (world)
local function replaceItems(fromName, toName)
    if not fromName or fromName=="" then return 0, 0 end
    local changed, matched = 0, 0
    local desc = getDescBatched()
    for i = 1, #desc do
        local o = desc[i]
        pcall(function()
            if LP.Character and o:IsDescendantOf(LP.Character) then return end
            if o.Name == fromName then
                matched = matched + 1
                if toName and toName ~= "" then o.Name = toName end
                changed = changed + 1
            end
        end)
        if i % 400 == 0 then task.wait() end
    end
    return matched, changed
end

-- ═════════ HELD SWAP ═════════
local function applyToolProps(held, source)
    if not held or not source or not source.Parent then return false end
    local h1 = held:FindFirstChild("Handle") or held:FindFirstChildWhichIsA("BasePart")
    local h2 = source:IsA("BasePart") and source or (source:FindFirstChild("Handle") or source:FindFirstChildWhichIsA("BasePart"))
    if not h1 or not h2 then return false end
    pcall(function() h1.Color = h2.Color end)
    pcall(function() h1.Material = h2.Material end)
    pcall(function() h1.Transparency = h2.Transparency end)
    pcall(function() h1.Size = h2.Size end)
    pcall(function() h1.MaterialVariant = h2.MaterialVariant end)
    pcall(function() h1.MeshId = h2.MeshId end)
    pcall(function() h1.TextureID = h2.TextureID end)
    return true
end

local function resolveTarget(targetName)
    local info = S.GlobalIndex[targetName]
    if info and info.sample and info.sample.Parent then return info.sample end
    -- fallback: живой объект в Workspace
    local desc = getDescBatched()
    for i = 1, #desc do
        local o = desc[i]
        if o.Name == targetName and o.Parent then return o end
        if i % 400 == 0 then task.wait() end
    end
    return nil
end

local function swapHeldTo(targetName, alsoRename)
    if not targetName or targetName=="" then return false, "пустое имя" end
    local held = getHeldTool()
    if not held then return false, "нет инструмента в руке" end
    local source = resolveTarget(targetName)
    if not source then return false, "цель не найдена" end
    local ok2 = applyToolProps(held, source)
    if alsoRename then pcall(function() held.Name = targetName end) end
    return ok2, ok2 and ("→ "..targetName) or "не применилось"
end

local function swapAllBackpack(targetName, alsoRename)
    if not targetName or targetName=="" then return 0, "пустое имя" end
    local source = resolveTarget(targetName)
    if not source then return 0, "цель не найдена" end
    local bp = getBP()
    if not bp then return 0, "нет Backpack" end
    local n = 0
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") then
            if applyToolProps(t, source) then n = n + 1 end
            if alsoRename then pcall(function() t.Name = targetName end) end
        end
    end
    return n
end

local function resolveAutoTarget()
    if S.AutoSwapMode == "max" then return findBestEggByNumber()
    elseif S.AutoSwapMode == "rare" then return findRarestEgg()
    else return S.AutoSwapManualTarget ~= "" and S.AutoSwapManualTarget or nil
    end
end

local function ensureIndex(cb)
    if next(S.GlobalIndex) then cb() return end
    log("Индекс пуст — глоб. скан", C.cyan, "info")
    task.spawn(function()
        pcall(globalScan)
        task.wait(0.3)
        cb()
    end)
end

local function startHeldWatcher()
    if S.HeldWatcher then pcall(function() S.HeldWatcher:Disconnect() end); S.HeldWatcher = nil end
    local ch = LP.Character
    if not ch then return end
    S.HeldWatcher = ch.ChildAdded:Connect(function(c)
        if not S.AutoSwapOn then return end
        if not c:IsA("Tool") then return end
        task.wait(0.15)
        ensureIndex(function()
            local tgt = resolveAutoTarget()
            if not tgt then return end
            local ok2, msg = swapHeldTo(tgt, true)
            if ok2 then log(("AUTO-SWAP → %s"):format(tgt), C.cyan, "success")
            else log(("AUTO-SWAP fail: %s"):format(tostring(msg)), C.gold, "fail") end
        end)
    end)
end
LP.CharacterAdded:Connect(function()
    task.wait(0.6); startHeldWatcher()
end)
task.delay(0.5, startHeldWatcher)

-- ═════════ UI ═════════
local gui = Instance.new("ScreenGui")
gui.Name = "KaisarLite"; gui.ResetOnSpawn = false; gui.DisplayOrder = 100
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global; gui.Parent = PlayerGui

local WIN_EXP = UDim2.new(0, 460, 0, 660)
local WIN_COMP = UDim2.new(0, 400, 0, 580)
local WIN_COLL = UDim2.new(0, 280, 0, 46)

local win = mk("Frame", { Size = S.CompactUI and WIN_COMP or WIN_EXP,
    Position = UDim2.new(0.5, -230, 0.5, -330),
    BackgroundColor3 = C.bg, BorderSizePixel = 0, Active = true, ClipsDescendants = true, ZIndex = 1 }, gui)
round(win, 12); stroke(win, C.border, 1)

local header = mk("Frame", { Size = UDim2.new(1,0,0,46), BackgroundColor3 = C.card, BorderSizePixel = 0, ZIndex = 2 }, win)
round(header, 12)
mk("Frame", { Size = UDim2.new(1,0,0,16), Position = UDim2.new(0,0,1,-16), BackgroundColor3 = C.card, BorderSizePixel = 0, ZIndex = 2 }, header)

local logoF = mk("Frame", { Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(0, 10, 0, 9),
    BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 3 }, header)
round(logoF, 8); gradient(logoF, C.accent, C.accent2)
mk("TextLabel", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, Text = "K",
    TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 16, ZIndex = 4 }, logoF)

local titleL = mk("TextLabel", { Size = UDim2.new(0, 300, 0, 18), Position = UDim2.new(0, 46, 0, 6),
    BackgroundTransparency = 1, Text = "Kaisar v17",
    TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3 }, header)
headerSub = mk("TextLabel", { Size = UDim2.new(0, 300, 0, 12), Position = UDim2.new(0, 46, 0, 24),
    BackgroundTransparency = 1, Text = "unified farm · smart upgrade",
    TextColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3 }, header)

local statusL = mk("TextLabel", { Size = UDim2.new(0, 180, 0, 16), Position = UDim2.new(0, 10, 0.5, -8),
    BackgroundTransparency = 1, Text = "Kaisar · idle",
    TextColor3 = C.text, Font = Enum.Font.Code, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, Visible = false, ZIndex = 3 }, header)

local sizeBtn = mk("TextButton", { Size = UDim2.new(0, 24, 0, 24), Position = UDim2.new(1, -90, 0.5, -12),
    BackgroundColor3 = C.card2, BorderSizePixel = 0, Text = "◆",
    TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 12,
    AutoButtonColor = false, Active = true, ZIndex = 3 }, header)
round(sizeBtn, 6); stroke(sizeBtn, C.border, 1)
sizeBtn.MouseButton1Click:Connect(function()
    S.CompactUI = not S.CompactUI; saveCfg()
    if not S.Minimized then win.Size = S.CompactUI and WIN_COMP or WIN_EXP end
end)

local minBtn = mk("TextButton", { Size = UDim2.new(0, 24, 0, 24), Position = UDim2.new(1, -62, 0.5, -12),
    BackgroundColor3 = C.card2, BorderSizePixel = 0, Text = "−",
    TextColor3 = C.text, Font = Enum.Font.GothamBlack, TextSize = 14,
    AutoButtonColor = false, Active = true, ZIndex = 3 }, header)
round(minBtn, 6); stroke(minBtn, C.border, 1)

local closeBtn = mk("TextButton", { Size = UDim2.new(0, 24, 0, 24), Position = UDim2.new(1, -34, 0.5, -12),
    BackgroundColor3 = C.red, BorderSizePixel = 0, Text = "X",
    TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 12,
    AutoButtonColor = false, Active = true, ZIndex = 3 }, header)
round(closeBtn, 6)
closeBtn.MouseButton1Click:Connect(function() saveCfg(); gui:Destroy() end)

local progBg = mk("Frame", { Size = UDim2.new(1, -16, 0, 3), Position = UDim2.new(0, 8, 0, 42),
    BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 3 }, header)
round(progBg, 2)
progressBar = mk("Frame", { Size = UDim2.new(0,0,1,0), BackgroundColor3 = C.green, BorderSizePixel = 0, ZIndex = 4 }, progBg)
round(progressBar, 2); gradient(progressBar, C.green, C.cyan)

-- 6 tabs: farm, phys, swap, diag, settings, log
local TAB_COUNT = 6
local tabBar = mk("Frame", { Size = UDim2.new(1, -12, 0, 28), Position = UDim2.new(0, 6, 0, 50),
    BackgroundColor3 = C.card, BorderSizePixel = 0, ZIndex = 2 }, win)
round(tabBar, 8); stroke(tabBar, C.border, 1)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 2), VerticalAlignment = Enum.VerticalAlignment.Center }, tabBar)
mk("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3),
    PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3) }, tabBar)

local tabFrames, tabButtons = {}, {}
local contentHost = mk("Frame", { Size = UDim2.new(1, -12, 1, -84), Position = UDim2.new(0, 6, 0, 80),
    BackgroundTransparency = 1, ZIndex = 2 }, win)

local function makeScroll()
    local sf = mk("ScrollingFrame", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1,
        BorderSizePixel = 0, CanvasSize = UDim2.new(0,0,0,0), ScrollBarThickness = 3,
        ScrollBarImageColor3 = C.accent, ZIndex = 2, Visible = false }, contentHost)
    pcall(function() sf.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, sf)
    return sf
end
local function switchTab(name)
    S.ActiveTab = name
    for k,f in pairs(tabFrames) do f.Visible = (k==name) end
    for k,b in pairs(tabButtons) do
        if k==name then b.BackgroundColor3=C.accent; b.TextColor3=Color3.new(1,1,1)
        else b.BackgroundColor3=C.card2; b.TextColor3=C.text end
    end
end
local function addTab(name, label, icon)
    local btn = mk("TextButton", { Size = UDim2.new(1/TAB_COUNT, -2, 1, 0), BackgroundColor3 = C.card2,
        BorderSizePixel = 0, Text = (icon and icon or "")..label, TextColor3 = C.text,
        Font = Enum.Font.GothamBold, TextSize = 9, AutoButtonColor = false, Active = true, ZIndex = 3 }, tabBar)
    round(btn, 5)
    btn.MouseButton1Click:Connect(function() switchTab(name) end)
    tabButtons[name] = btn
    local sf = makeScroll(); tabFrames[name] = sf
    return sf
end

local tabFarm = addTab("farm", "Фарм", "🏠")
local tabPhys = addTab("phys", "Физ", "🏋")
local tabSwap = addTab("swap", "Свап", "🤚")
local tabDiag = addTab("diag", "Диаг", "🔧")
local tabSettings = addTab("settings", "Настр", "⚙")
local tabLog = addTab("log", "Лог", "📜")

local function setMinimized(v)
    S.Minimized = v
    if v then
        win.Size = WIN_COLL; contentHost.Visible = false; tabBar.Visible = false
        logoF.Visible = false; titleL.Visible = false; headerSub.Visible = false; progBg.Visible = false
        statusL.Visible = true; minBtn.Text = "+"
    else
        win.Size = S.CompactUI and WIN_COMP or WIN_EXP
        contentHost.Visible = true; tabBar.Visible = true
        logoF.Visible = true; titleL.Visible = true; headerSub.Visible = true; progBg.Visible = true
        statusL.Visible = false; minBtn.Text = "−"
    end
end
minBtn.MouseButton1Click:Connect(function() setMinimized(not S.Minimized) end)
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

-- primitives
local SEC_H=26; local TOG_H=34; local SLD_H=46; local BTN_H=34
local function section(parent, txt, icon, order)
    local f = mk("Frame", { Size = UDim2.new(1,0,0,SEC_H), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 3 }, parent)
    round(f, 6); stroke(f, C.border, 1)
    local bar = mk("Frame", { Size = UDim2.new(0, 3, 0, 14), Position = UDim2.new(0, 8, 0.5, -7),
        BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 4 }, f)
    round(bar, 2); gradient(bar, C.accent, C.accent2)
    mk("TextLabel", { Size = UDim2.new(1, -20, 1, 0), Position = UDim2.new(0, 18, 0, 0),
        BackgroundTransparency = 1, Text = (icon and icon.." " or "")..txt,
        TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 }, f)
end
local function toggle(parent, label, init, cb, order)
    local card = mk("Frame", { Size = UDim2.new(1,0,0,TOG_H), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 3 }, parent)
    round(card, 6); stroke(card, C.border, 1)
    mk("TextLabel", { Size = UDim2.new(1,-64,1,0), Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 }, card)
    local track = mk("Frame", { Size = UDim2.new(0, 38, 0, 20), Position = UDim2.new(1,-48,0.5,-10),
        BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 4 }, card)
    round(track, 10); local trSt = stroke(track, C.border, 1)
    local knob = mk("Frame", { Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new(0, 3, 0.5, -7),
        BackgroundColor3 = C.dim, BorderSizePixel = 0, ZIndex = 5 }, track)
    round(knob, 7)
    local click = mk("TextButton", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1,
        Text = "", Active = true, ZIndex = 6 }, card)
    local st = { Value = init or false }
    local function render()
        if st.Value then
            track.BackgroundColor3 = C.green; trSt.Color = C.green
            knob.Position = UDim2.new(1,-17,0.5,-7); knob.BackgroundColor3 = Color3.new(1,1,1)
        else
            track.BackgroundColor3 = C.card2; trSt.Color = C.border
            knob.Position = UDim2.new(0,3,0.5,-7); knob.BackgroundColor3 = C.dim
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
    round(card, 6); stroke(card, C.border, 1)
    mk("TextLabel", { Size = UDim2.new(1,-80,0,14), Position = UDim2.new(0, 12, 0, 4),
        BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 }, card)
    local vlbl = mk("TextLabel", { Size = UDim2.new(0, 70, 0, 14), Position = UDim2.new(1,-76,0,4),
        BackgroundTransparency = 1, Text = "", TextColor3 = C.accent,
        Font = Enum.Font.GothamBold, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 4 }, card)
    local track = mk("Frame", { Size = UDim2.new(1,-24,0,5), Position = UDim2.new(0, 12, 0, 28),
        BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 4 }, card)
    round(track, 2)
    local fill = mk("Frame", { Size = UDim2.new(0,0,1,0), BackgroundColor3 = C.accent,
        BorderSizePixel = 0, ZIndex = 5 }, track)
    round(fill, 2); gradient(fill, C.accent, C.accent2)
    local knob = mk("Frame", { Size = UDim2.new(0, 12, 0, 12), Position = UDim2.new(0,-6,0.5,-6),
        BackgroundColor3 = Color3.new(1,1,1), BorderSizePixel = 0, ZIndex = 6 }, track)
    round(knob, 6)
    local db = mk("TextButton", { Size = UDim2.new(1,20,1,24), Position = UDim2.new(0,-10,0,-9),
        BackgroundTransparency = 1, Text = "", Active = true, ZIndex = 7 }, track)
    local st = { Value = def }
    local function fmt(v) if decimals==0 then return tostring(math.floor(v)) else return string.format("%."..decimals.."f", v) end end
    local function setX(x, fire)
        local pct = math.clamp((x-track.AbsolutePosition.X)/math.max(track.AbsoluteSize.X,1), 0, 1)
        local val = minv + (maxv-minv)*pct
        st.Value = val
        fill.Size = UDim2.new(pct,0,1,0); knob.Position = UDim2.new(pct,-6,0.5,-6)
        vlbl.Text = fmt(val); if fire~=false then pcall(cb, val) end
    end
    local function setV(v, fire)
        v = math.clamp(v or def, minv, maxv)
        local pct = (v-minv)/(maxv-minv)
        st.Value = v; fill.Size = UDim2.new(pct,0,1,0); knob.Position = UDim2.new(pct,-6,0.5,-6)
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
        Font = Enum.Font.GothamBold, TextSize = 11, AutoButtonColor = false,
        Active = true, LayoutOrder = order or 0, ZIndex = 3 }, parent)
    round(b, 6); stroke(b, C.border, 1)
    if color then
        local g = mk("Frame", { Size = UDim2.new(1,0,1,0), BackgroundColor3 = color,
            BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 2 }, b)
        round(g, 6); gradient(g, color, C.accent2); b.TextColor3 = Color3.new(1,1,1)
    end
    b.MouseEnter:Connect(function() TweenSvc:Create(b, TweenInfo.new(0.12), {BackgroundColor3=C.hover}):Play() end)
    b.MouseLeave:Connect(function() TweenSvc:Create(b, TweenInfo.new(0.12), {BackgroundColor3=C.card2}):Play() end)
    b.MouseButton1Click:Connect(function() pcall(cb) end)
    return b
end
local function textbox(parent, ph, init, cb, order, height)
    local card = mk("Frame", { Size = UDim2.new(1,0,0,height or 32), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 3 }, parent)
    round(card, 6); stroke(card, C.border, 1)
    local tb = mk("TextBox", { Size = UDim2.new(1,-16,1,-6), Position = UDim2.new(0,8,0,3),
        BackgroundTransparency = 1, Text = init or "", PlaceholderText = ph or "",
        PlaceholderColor3 = C.dim, TextColor3 = C.text,
        Font = Enum.Font.Code, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false, ZIndex = 4 }, card)
    tb.FocusLost:Connect(function() pcall(cb, tb.Text) end)
    return tb
end
local function label(parent, text, color, order, height)
    local l = mk("TextLabel", { Size = UDim2.new(1,0,0,height or 20), BackgroundColor3 = C.card2,
        BorderSizePixel = 0, Text = text, TextColor3 = color or C.text,
        Font = Enum.Font.Code, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true, LayoutOrder = order or 0, ZIndex = 3 }, parent)
    round(l, 5); stroke(l, C.border, 1); pad(l, 6)
    return l
end

local nHost = mk("Frame", { Size = UDim2.new(0, 240, 0, 80), Position = UDim2.new(1, -258, 0, 54),
    BackgroundTransparency = 1, ZIndex = 20 }, gui)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5) }, nHost)
local function notify(text, color)
    local c = mk("Frame", { Size = UDim2.new(1,0,0,30), Position = UDim2.new(1,280,0,0),
        BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 21 }, nHost)
    round(c, 6); stroke(c, color or C.accent, 1)
    local bar = mk("Frame", { Size = UDim2.new(0,3,0,20), Position = UDim2.new(0,7,0.5,-10),
        BackgroundColor3 = color or C.accent, BorderSizePixel = 0, ZIndex = 22 }, c)
    round(bar, 2)
    mk("TextLabel", { Size = UDim2.new(1,-20,1,0), Position = UDim2.new(0,16,0,0),
        BackgroundTransparency = 1, Text = text, TextColor3 = C.text,
        Font = Enum.Font.GothamMedium, TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, ZIndex = 22 }, c)
    TweenSvc:Create(c, TweenInfo.new(0.25), {Position=UDim2.new(0,0,0,0)}):Play()
    task.delay(3, function()
        if c then
            TweenSvc:Create(c, TweenInfo.new(0.25), {Position=UDim2.new(1,280,0,0), BackgroundTransparency=1}):Play()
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
local renderList, renderAnalysis, renderIndexList

-- ═════════ FARM TAB (unified: spawn+scan+collect+motion) ═════════
local ord = 1

section(tabFarm, "Спавн", "🏠", ord); ord = ord + 1
local spawnL = label(tabFarm, "Спавн: —", C.dim, ord); ord = ord + 1
local function updSpawnL()
    if S.SpawnPos then
        spawnL.Text = ("Спавн: %.0f, %.0f, %.0f"):format(S.SpawnPos.X, S.SpawnPos.Y, S.SpawnPos.Z)
        spawnL.TextColor3 = C.green
    else spawnL.Text = "Спавн: —"; spawnL.TextColor3 = C.dim end
end
updSpawnL()

-- 3 кнопки спавна в ряд
local spawnRow = mk("Frame", { Size = UDim2.new(1,0,0,32), BackgroundColor3 = C.card,
    BorderSizePixel = 0, LayoutOrder = ord, ZIndex = 3 }, tabFarm)
round(spawnRow, 6); stroke(spawnRow, C.border, 1)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 3), VerticalAlignment = Enum.VerticalAlignment.Center }, spawnRow)
mk("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingTop = UDim.new(0, 3),
    PaddingBottom = UDim.new(0, 3), PaddingRight = UDim.new(0, 3) }, spawnRow)
ord = ord + 1
local sBtn1 = mk("TextButton", { Size = UDim2.new(1/3, -2, 1, 0), BackgroundColor3 = C.accent2,
    BorderSizePixel = 0, Text = "📍 Запомнить", TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false, Active = true, ZIndex = 4 }, spawnRow)
round(sBtn1, 5)
sBtn1.MouseButton1Click:Connect(function()
    if rememberSpawn() then updSpawnL(); notify("Спавн ок", C.green) end
end)
local sBtn2 = mk("TextButton", { Size = UDim2.new(1/3, -2, 1, 0), BackgroundColor3 = C.accent,
    BorderSizePixel = 0, Text = "🎯 Авто", TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false, Active = true, ZIndex = 4 }, spawnRow)
round(sBtn2, 5)
sBtn2.MouseButton1Click:Connect(function()
    if autoSpawn() then updSpawnL(); notify("Авто-спавн ок", C.green) end
end)
local sBtn3 = mk("TextButton", { Size = UDim2.new(1/3, -2, 1, 0), BackgroundColor3 = C.cyan,
    BorderSizePixel = 0, Text = "↩ На спавн", TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false, Active = true, ZIndex = 4 }, spawnRow)
round(sBtn3, 5)
sBtn3.MouseButton1Click:Connect(function()
    if returnSpawnInst() then notify("На спавне", C.cyan) else notify("Спавн не задан", C.gold) end
end)

section(tabFarm, "Движение", "⚡", ord); ord = ord + 1
-- speed и jump в один ряд
local movRow = mk("Frame", { Size = UDim2.new(1,0,0,32), BackgroundColor3 = C.card,
    BorderSizePixel = 0, LayoutOrder = ord, ZIndex = 3 }, tabFarm)
round(movRow, 6); stroke(movRow, C.border, 1)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 3), VerticalAlignment = Enum.VerticalAlignment.Center }, movRow)
mk("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingTop = UDim.new(0, 3),
    PaddingBottom = UDim.new(0, 3), PaddingRight = UDim.new(0, 3) }, movRow)
ord = ord + 1
local mvBtns = {}
local function mkMvBtn(label, color, cb)
    local b = mk("TextButton", { Size = UDim2.new(1/4, -2, 1, 0), BackgroundColor3 = color,
        BorderSizePixel = 0, Text = label, TextColor3 = Color3.new(1,1,1),
        Font = Enum.Font.GothamBold, TextSize = 9, AutoButtonColor = false, Active = true, ZIndex = 4 }, movRow)
    round(b, 5)
    b.MouseButton1Click:Connect(function() pcall(cb) end)
    return b
end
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

section(tabFarm, "Сканер", "🔍", ord); ord = ord + 1
-- mode row
local modeRow = mk("Frame", { Size = UDim2.new(1,0,0,26), BackgroundColor3 = C.card,
    BorderSizePixel = 0, LayoutOrder = ord, ZIndex = 3 }, tabFarm)
round(modeRow, 6); stroke(modeRow, C.border, 1)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 3), VerticalAlignment = Enum.VerticalAlignment.Center }, modeRow)
mk("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingTop = UDim.new(0, 3),
    PaddingBottom = UDim.new(0, 3), PaddingRight = UDim.new(0, 3) }, modeRow)
ord = ord + 1
local modeBtns = {}
local function setMode(m)
    S.ScanMode = m; saveCfg()
    for k,b in pairs(modeBtns) do
        b.BackgroundColor3 = (k==m) and C.accent or C.card2
        b.TextColor3 = (k==m) and Color3.new(1,1,1) or C.text
    end
end
for _, mode in ipairs({"eggs", "items", "all"}) do
    local btn = mk("TextButton", { Size = UDim2.new(1/3, -2, 1, 0),
        BackgroundColor3 = (S.ScanMode==mode) and C.accent or C.card2, BorderSizePixel = 0,
        Text = mode, TextColor3 = (S.ScanMode==mode) and Color3.new(1,1,1) or C.text,
        Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false, Active = true, ZIndex = 4 }, modeRow)
    round(btn, 5)
    btn.MouseButton1Click:Connect(function() setMode(mode) end)
    modeBtns[mode] = btn
end

scanLabel = label(tabFarm, "Предметов: 0", C.dim, ord); ord = ord + 1
locLabel = label(tabFarm, "Локация: —", C.dim, ord); ord = ord + 1
clusterLabel = label(tabFarm, "Кластеров: 0", C.dim, ord); ord = ord + 1
statLabel = label(tabFarm, "Стат: —", C.dim, ord); ord = ord + 1
refs.searchQuery = ""
refs.searchBox = textbox(tabFarm, "Поиск по имени (egg1, egg2...)", "", function(t) refs.searchQuery = t or ""; renderList() end, ord); ord = ord + 1
refs.scanRangeSlider = slider(tabFarm, "Радиус скана", 100, 5000, S.ScanRange, function(v) S.ScanRange=v; saveCfg() end, ord); ord = ord + 1
refs.clusterSlider = slider(tabFarm, "Радиус кластера", 5, 200, S.ClusterRadius, function(v) S.ClusterRadius = v; saveCfg() end, ord); ord = ord + 1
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
            local row = mk("Frame", { Size = UDim2.new(1,0,0,24), BackgroundColor3 = C.card2,
                BorderSizePixel = 0, ZIndex = 4 }, listScroll)
            round(row, 4); stroke(row, C.border, 1)
            local kindColor = e.kind=="egg" and C.gold or (e.kind=="tool" and C.cyan or C.dim)
            mk("TextLabel", { Size = UDim2.new(0, 44, 1, 0), Position = UDim2.new(0,4,0,0),
                BackgroundTransparency = 1, Text = "["..e.kind.."]", TextColor3 = kindColor,
                Font = Enum.Font.Code, TextSize = 8, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5 }, row)
            mk("TextLabel", { Size = UDim2.new(0.5, 0, 1, 0), Position = UDim2.new(0,50,0,0),
                BackgroundTransparency = 1, Text = e.name, TextColor3 = S.Progress[e.name] and C.green or C.text,
                Font = Enum.Font.GothamSemibold, TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 5 }, row)
            mk("TextLabel", { Size = UDim2.new(0,50,1,0), Position = UDim2.new(1,-108,0,0),
                BackgroundTransparency = 1, Text = ("%.0fm"):format(e.dist),
                TextColor3 = e.dist<100 and C.green or C.gold,
                Font = Enum.Font.Code, TextSize = 9,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5 }, row)
            local goBtn = mk("TextButton", { Size = UDim2.new(0,52,0,18), Position = UDim2.new(1,-54,0.5,-9),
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
end

button(tabFarm, "🔍 Сканировать", C.accent, function()
    local ok2, e = pcall(scanAll)
    if not ok2 then
        log("SCAN ERROR: "..tostring(e), C.red, "fail")
        notify("Ошибка: "..tostring(e):sub(1,50), C.red)
        return
    end
    applyVis()
    scanLabel.Text = ("Предметов: %d"):format(#S.Items)
    scanLabel.TextColor3 = #S.Items>0 and C.green or C.gold
    locLabel.Text = ("Локация: %s"):format(S.CurrentLocation or "—")
    clusterLabel.Text = ("Кластеров: %d (r=%dм)"):format(#S.Clusters, S.ClusterRadius)
    clusterLabel.TextColor3 = #S.Clusters>0 and C.cyan or C.dim
    statLabel.Text = ("Объектов: %d · Найдено: %d · %.2fs %s"):format(
        S.ScanStats.lastObjects, S.ScanStats.lastFound, S.ScanStats.lastTime,
        S.ScanStats.lastError ~= "" and ("· "..S.ScanStats.lastError) or "")
    statLabel.TextColor3 = S.ScanStats.lastError ~= "" and C.red or C.dim
    renderList(); updProgBar()
    notify(("Найдено: %d · Кластеров: %d"):format(#S.Items, #S.Clusters), C.green)
end, ord); ord = ord + 1

listScroll = mk("ScrollingFrame", { Size = UDim2.new(1,0,0,180), BackgroundColor3 = C.card,
    BorderSizePixel = 0, CanvasSize = UDim2.new(0,0,0,0), ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.accent, LayoutOrder = ord, ZIndex = 3 }, tabFarm)
round(listScroll, 6); stroke(listScroll, C.border, 1); pad(listScroll, 3)
pcall(function() listScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, listScroll)
ord = ord + 1

section(tabFarm, "Возвраты / паузы", "↩", ord); ord = ord + 1
refs.returnBetweenToggle = toggle(tabFarm, "Возврат между кластерами", S.ReturnBetweenClusters, function(on) S.ReturnBetweenClusters=on; saveCfg() end, ord); ord = ord + 1
refs.returnEachToggle = toggle(tabFarm, "Возврат между предметами", S.ReturnEach, function(on) S.ReturnEach=on; saveCfg() end, ord); ord = ord + 1
refs.returnEndToggle = toggle(tabFarm, "Возврат в конце", S.ReturnEnd, function(on) S.ReturnEnd=on; saveCfg() end, ord); ord = ord + 1
refs.repeatToggle = toggle(tabFarm, "Авто-повтор", S.AutoRepeat, function(on) S.AutoRepeat=on; saveCfg() end, ord); ord = ord + 1
refs.tspToggle = toggle(tabFarm, "TSP внутри кластера", S.TSP, function(on) S.TSP=on; saveCfg() end, ord); ord = ord + 1
refs.postReturnSlider = slider(tabFarm, "Пауза после возврата (с)", 0, 10, S.PostReturnDelay, function(v) S.PostReturnDelay=v; saveCfg() end, ord, 1); ord = ord + 1
refs.betweenSlider = slider(tabFarm, "Пауза между предметами (с)", 0, 3, S.BetweenItemsDelay, function(v) S.BetweenItemsDelay=v; saveCfg() end, ord, 2); ord = ord + 1

section(tabFarm, "Авто-скан", "🔄", ord); ord = ord + 1
refs.autoscanToggle = toggle(tabFarm, "Авто-скан", S.AutoScanOn, function(on)
    S.AutoScanOn=on; if on then startAutoScan() else stopAutoScan() end; saveCfg()
end, ord); ord = ord + 1
refs.autoscanSlider = slider(tabFarm, "Интервал (с)", 5, 300, S.AutoScanInterval, function(v) S.AutoScanInterval=v; saveCfg() end, ord); ord = ord + 1
if S.AutoScanOn then task.delay(0.3, startAutoScan) end

section(tabFarm, "Старт", "🚀", ord); ord = ord + 1
button(tabFarm, "🥚 СОБРАТЬ ВСЁ (по кластерам)", C.green, function()
    if S.AutoThread then notify("Уже идёт", C.gold); return end
    if not S.SpawnPos then notify("Спавн не запомнен", C.gold); return end
    if #S.Items==0 then scanAll(); applyVis() end
    if #S.Items==0 then notify("Ничего. Сканируй", C.gold); return end
    notify(("Собираю %d в %d кл."):format(#S.Items, #S.Clusters), C.green)
    stealAll()
end, ord, 44); ord = ord + 1
button(tabFarm, "⏹ СТОП", C.red, function()
    S.Auto=false
    if S.AutoThread then pcall(task.cancel, S.AutoThread); S.AutoThread=nil end
    setSub("остановлено"); notify("Стоп", C.red)
end, ord); ord = ord + 1

-- ═════════ PHYS TAB ═════════
ord = 1
section(tabPhys, "Тело", "🏋", ord); ord = ord + 1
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
refs.massSlider = slider(tabPhys, "Mass (толкание)", 1, 200, S.Phys.Mass, function(v) S.Phys.Mass=v; saveCfg() end, ord); ord = ord + 1
section(tabPhys, "Здоровье", "❤", ord); ord = ord + 1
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
section(tabPhys, "Прыжок / Гравитация", "🦘", ord); ord = ord + 1
refs.infJumpToggle = toggle(tabPhys, "Бесконечный прыжок", S.Phys.InfJump, function(on)
    S.Phys.InfJump=on; if on then startInfJump() else stopInfJump() end; saveCfg()
end, ord); ord = ord + 1
refs.gravitySlider = slider(tabPhys, "Gravity", 0, 500, S.Phys.Gravity, function(v)
    S.Phys.Gravity=v; pcall(function() WS.Gravity=v end); saveCfg()
end, ord, 1); ord = ord + 1

-- ═════════ SWAP TAB ═════════
ord = 1
section(tabSwap, "В руке", "🤚", ord); ord = ord + 1
local heldLbl = label(tabSwap, "В руке: —", C.dim, ord, 22); ord = ord + 1
local function updHeld()
    local t = getHeldTool()
    if t then
        heldLbl.Text = ("В руке: %s  [%s]"):format(t.Name, t.ClassName)
        heldLbl.TextColor3 = C.green
    else
        heldLbl.Text = "В руке: —"
        heldLbl.TextColor3 = C.dim
    end
end
updHeld()
task.spawn(function() while win.Parent do task.wait(0.8); pcall(updHeld) end end)

-- Кнопки быстрого апгрейда
local upRow = mk("Frame", { Size = UDim2.new(1,0,0,36), BackgroundColor3 = C.card,
    BorderSizePixel = 0, LayoutOrder = ord, ZIndex = 3 }, tabSwap)
round(upRow, 6); stroke(upRow, C.border, 1)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 3), VerticalAlignment = Enum.VerticalAlignment.Center }, upRow)
mk("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingTop = UDim.new(0, 3),
    PaddingBottom = UDim.new(0, 3), PaddingRight = UDim.new(0, 3) }, upRow)
ord = ord + 1
local function mkUpBtn(label, color, cb)
    local b = mk("TextButton", { Size = UDim2.new(1/3, -2, 1, 0), BackgroundColor3 = color,
        BorderSizePixel = 0, Text = label, TextColor3 = Color3.new(1,1,1),
        Font = Enum.Font.GothamBold, TextSize = 9, AutoButtonColor = false, Active = true, ZIndex = 4 }, upRow)
    round(b, 5)
    b.MouseButton1Click:Connect(function() pcall(cb) end)
    return b
end

local function doUpgrade(mode)
    ensureIndex(function()
        local tgt, n
        if mode == "max" then tgt, n = findBestEggByNumber()
        elseif mode == "rare" then tgt, n = findRarestEgg() end
        if not tgt then
            notify("Не нашёл подходящего ("..mode..")", C.gold)
            log("UPGRADE fail: индекс не содержит "..mode, C.gold, "fail")
            return
        end
        local ok2, msg = swapHeldTo(tgt, true)
        if ok2 then
            log(("UPGRADE [%s] → %s (%s)"):format(mode, tgt, tostring(n)), C.green, "success")
            notify(("Апгрейд → %s"):format(tgt), C.green)
        else
            log(("UPGRADE fail: %s"):format(tostring(msg)), C.red, "fail")
            notify("Не вышло: "..tostring(msg), C.red)
        end
    end)
end

mkUpBtn("⚡ Макс (eggN)", C.accent, function() doUpgrade("max") end)
mkUpBtn("💎 Редчайшее", C.cyan, function() doUpgrade("rare") end)
mkUpBtn("🔄 Свап (выбор)", C.gold, function()
    if not S.ManualTarget or S.ManualTarget == "" then notify("Впиши имя ниже", C.gold); return end
    local ok2, msg = swapHeldTo(S.ManualTarget, true)
    if ok2 then notify("→ "..S.ManualTarget, C.green)
    else notify("Не вышло: "..tostring(msg), C.red) end
end)

section(tabSwap, "Ручная цель", "✏", ord); ord = ord + 1
refs.manualTargetBox = textbox(tabSwap, "Имя цели (egg99...)", S.ManualTarget, function(t)
    S.ManualTarget = (t or ""):match("^%s*(.-)%s*$") or ""
    saveCfg()
end, ord); ord = ord + 1
button(tabSwap, "🔁 Заменить всё в бэкпаке", C.accent2, function()
    if not S.ManualTarget or S.ManualTarget == "" then notify("Впиши имя", C.gold); return end
    ensureIndex(function()
        local n, msg = swapAllBackpack(S.ManualTarget, true)
        if n > 0 then notify(("Заменено: %d"):format(n), C.green)
        else notify("Нечего: "..tostring(msg), C.gold) end
    end)
end, ord); ord = ord + 1

section(tabSwap, "Авто-апгрейд при экипировке", "⚡", ord); ord = ord + 1
refs.autoSwapToggle = toggle(tabSwap, "Авто-свап", S.AutoSwapOn, function(on)
    S.AutoSwapOn = on; saveCfg()
    if on then
        log("Auto-swap ON", C.cyan, "info")
        if S.AutoSwapMode == "manual" and S.AutoSwapManualTarget == "" then
            notify("Выбери цель: max/rare/manual", C.gold)
        end
    end
end, ord); ord = ord + 1

-- Режим авто-свапа (radio)
local autoModeRow = mk("Frame", { Size = UDim2.new(1,0,0,26), BackgroundColor3 = C.card,
    BorderSizePixel = 0, LayoutOrder = ord, ZIndex = 3 }, tabSwap)
round(autoModeRow, 6); stroke(autoModeRow, C.border, 1)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 3), VerticalAlignment = Enum.VerticalAlignment.Center }, autoModeRow)
mk("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingTop = UDim.new(0, 3),
    PaddingBottom = UDim.new(0, 3), PaddingRight = UDim.new(0, 3) }, autoModeRow)
ord = ord + 1
local autoBtns = {}
local function setAutoMode(m)
    S.AutoSwapMode = m; saveCfg()
    for k,b in pairs(autoBtns) do
        b.BackgroundColor3 = (k==m) and C.accent or C.card2
        b.TextColor3 = (k==m) and Color3.new(1,1,1) or C.text
    end
end
for _, mode in ipairs({"max", "rare", "manual"}) do
    local btn = mk("TextButton", { Size = UDim2.new(1/3, -2, 1, 0),
        BackgroundColor3 = (S.AutoSwapMode==mode) and C.accent or C.card2, BorderSizePixel = 0,
        Text = mode, TextColor3 = (S.AutoSwapMode==mode) and Color3.new(1,1,1) or C.text,
        Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false, Active = true, ZIndex = 4 }, autoModeRow)
    round(btn, 5)
    btn.MouseButton1Click:Connect(function() setAutoMode(mode) end)
    autoBtns[mode] = btn
end
refs.autoManualBox = textbox(tabSwap, "Цель для manual (напр. egg50)", S.AutoSwapManualTarget, function(t)
    S.AutoSwapManualTarget = (t or ""):match("^%s*(.-)%s*$") or ""
    saveCfg()
end, ord); ord = ord + 1

section(tabSwap, "Индекс (глоб. скан)", "📚", ord); ord = ord + 1
local globalStatL = label(tabSwap, "Индекс пуст", C.dim, ord, 40); ord = ord + 1
button(tabSwap, "🌐 Обновить индекс", C.cyan, function()
    local ok2, a, total, kinds = pcall(globalScan)
    if not ok2 then
        globalStatL.Text = "Ошибка: "..tostring(a):sub(1,80)
        globalStatL.TextColor3 = C.red
        log("GLOBAL ERROR: "..tostring(a), C.red, "fail")
        return
    end
    globalStatL.Text = ("Имён: %d · Объектов: %d\n[egg:%d · tool:%d · prompt:%d · click:%d]"):format(
        a.totalNames, total, kinds.egg, kinds.tool, kinds.prompt, kinds.click)
    globalStatL.TextColor3 = C.cyan
    notify(("Индекс: %d имён"):format(a.totalNames), C.cyan)
    log(("GLOBAL: %d имён / %d объ."):format(a.totalNames, total), C.cyan, "info")
    renderIndexList()
end, ord); ord = ord + 1

local idxScroll = mk("ScrollingFrame", { Size = UDim2.new(1,0,0,180), BackgroundColor3 = C.card,
    BorderSizePixel = 0, CanvasSize = UDim2.new(0,0,0,0), ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.accent, LayoutOrder = ord, ZIndex = 3 }, tabSwap)
round(idxScroll, 6); stroke(idxScroll, C.border, 1); pad(idxScroll, 3)
pcall(function() idxScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, idxScroll)
ord = ord + 1

renderIndexList = function()
    for _,c in ipairs(idxScroll:GetChildren()) do
        if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end
    end
    -- сортируем: сначала яйца по номеру убыв., потом остальные по количеству
    local eggs, others = {}, {}
    for name, info in pairs(S.GlobalIndex) do
        if isEggNameStr(name) then
            table.insert(eggs, {name=name, num=eggNumber(name) or 0, count=info.count, kind="egg"})
        else
            table.insert(others, {name=name, count=info.count, kind=info.primaryKind or "?"})
        end
    end
    table.sort(eggs, function(a,b) return a.num > b.num end)
    table.sort(others, function(a,b) return a.count > b.count end)
    local all = {}
    for i, e in ipairs(eggs) do table.insert(all, e) if i > 40 then break end end
    for i, o in ipairs(others) do table.insert(all, o) if i > 20 then break end end
    for i, e in ipairs(all) do
        local row = mk("Frame", { Size = UDim2.new(1,0,0,22), BackgroundColor3 = C.card2,
            BorderSizePixel = 0, ZIndex = 4 }, idxScroll)
        round(row, 4)
        mk("TextLabel", { Size = UDim2.new(1, -80, 1, 0), Position = UDim2.new(0, 6, 0, 0),
            BackgroundTransparency = 1, Text = ("%s  (%d, %s)"):format(e.name, e.count, e.kind),
            TextColor3 = (e.kind=="egg") and C.gold or C.text,
            Font = Enum.Font.Code, TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 5 }, row)
        local goB = mk("TextButton", { Size = UDim2.new(0, 68, 0, 18), Position = UDim2.new(1, -72, 0.5, -9),
            BackgroundColor3 = C.accent, BorderSizePixel = 0, Text = "→ в руку",
            TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 8,
            AutoButtonColor = false, Active = true, ZIndex = 5 }, row)
        round(goB, 4)
        goB.MouseButton1Click:Connect(function()
            S.ManualTarget = e.name
            pcall(function() refs.manualTargetBox.Text = e.name end)
            saveCfg()
            local ok2, msg = swapHeldTo(e.name, true)
            if ok2 then log(("SWAP held → %s"):format(e.name), C.green, "success")
            else notify("Не вышло: "..tostring(msg), C.red) end
        end)
    end
end
renderIndexList()

section(tabSwap, "Подмена в мире", "🌍", ord); ord = ord + 1
label(tabSwap, "Клиентская замена. Сервер видит старое.", C.gold, ord, 22); ord = ord + 1
refs.fromBox = textbox(tabSwap, "Исходное (egg1)", "", nil, ord); ord = ord + 1
refs.toBox = textbox(tabSwap, "Новое (egg99)", "", nil, ord); ord = ord + 1
button(tabSwap, "🔁 Заменить в мире", C.orange, function()
    local from = refs.fromBox.Text or ""
    local to = refs.toBox.Text or ""
    if from == "" then notify("Введи исходное", C.gold); return end
    local ok2, m, c = pcall(replaceItems, from, to)
    if not ok2 then log("REPLACE ERR: "..tostring(m), C.red, "fail"); return end
    log(("REPLACE %s→%s: %d/%d"):format(from, to, c, m), C.orange, "info")
    notify(("Заменено: %d/%d"):format(c, m), c>0 and C.green or C.gold)
    if c>0 then scanAll(); applyVis(); renderList() end
end, ord, 40); ord = ord + 1

section(tabSwap, "Anti-detect", "🛡", ord); ord = ord + 1
local detL = label(tabSwap, "", C.green, ord, 70); ord = ord + 1
local function updDet()
    detL.Text = ("TP: ≥%.2fs · Jitter: ±%.1f · Humanize: %s\n"):format(
        S.Det.MinTPInterval, S.Det.TPJitter, S.Det.HumanizeTween and "ON" or "OFF")..
        ("Prompt cooldown: %.2fs\nBlocked: %d · Adjusted: %d"):format(
        S.Det.PromptCooldown, S.Det.blocked, S.Det.adjusted)
end
updDet()
task.spawn(function() while win.Parent do task.wait(1.5); pcall(updDet) end end)

-- ═════════ DIAG ═════════
ord = 1
section(tabDiag, "Executor / API", "🔧", ord); ord = ord + 1
local diagL = label(tabDiag, "…", C.text, ord, 220); ord = ord + 1
local function updDiag()
    local ch = LP.Character
    local root = getRoot()
    local held = getHeldTool()
    local desc = 0
    local okd, d = pcall(function() return #WS:GetDescendants() end)
    if okd then desc = d end
    local idxN = 0; for _ in pairs(S.GlobalIndex) do idxN = idxN + 1 end
    local lines = {
        "Executor: "..executorName(),
        "fireclickdetector: "..tostring(API.fireclickdetector),
        "firetouchinterest: "..tostring(API.firetouchinterest),
        "writefile/readfile: "..tostring(API.writefile).." / "..tostring(API.readfile),
        "queue_on_teleport: "..tostring(API.queue_on_teleport),
        "",
        "Character: "..(ch and "OK" or "nil"),
        "HRP: "..(root and "OK" or "nil"),
        "Backpack: "..(getBP() and "OK" or "nil"),
        "Held: "..(held and (held.Name.." ["..held.ClassName.."]") or "—"),
        "Workspace desc: "..desc,
        "",
        "Last scan: obj="..S.ScanStats.lastObjects.." found="..S.ScanStats.lastFound..
            " "..string.format("%.2fs", S.ScanStats.lastTime),
        "Error: "..(S.ScanStats.lastError ~= "" and S.ScanStats.lastError or "—"),
        "Index names: "..idxN,
        "Manual target: "..(S.ManualTarget ~= "" and S.ManualTarget or "—"),
        "Auto mode: "..S.AutoSwapMode..(S.AutoSwapMode=="manual" and (" / "..S.AutoSwapManualTarget) or ""),
        "Auto on: "..tostring(S.AutoSwapOn),
    }
    diagL.Text = table.concat(lines, "\n")
    diagL.TextColor3 = root and C.green or C.red
end
updDiag()
task.spawn(function() while win.Parent do task.wait(2); pcall(updDiag) end end)
button(tabDiag, "🔄 Обновить", C.accent, function() updDiag(); notify("Ок", C.cyan) end, ord); ord = ord + 1
button(tabDiag, "🧪 Тест detectItem", C.cyan, function()
    local desc = getDescBatched()
    local tested, found = 0, 0
    for i = 1, #desc do
        if tested >= 10 then break end
        local o = desc[i]
        pcall(function()
            if o == WS then return end
            if LP.Character and o:IsDescendantOf(LP.Character) then return end
            if not (o:IsA("Model") or o:IsA("Tool") or o:IsA("BasePart")) then return end
            tested = tested + 1
            local k = detectItem(o)
            if k then found = found + 1; log(("  [%s] %s"):format(k, o.Name), C.cyan, "info") end
        end)
    end
    log(("TEST: %d/%d"):format(found, tested), C.accent, "info")
    notify(("Test: %d/%d"):format(found, tested), C.cyan)
end, ord); ord = ord + 1
button(tabDiag, "📋 Dump ближних имён", C.gold, function()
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
    if #out>1200 then out = string.sub(out, 1, 1200).."..." end
    log("DUMP: "..out, C.gold, "info")
    notify(("Dump: %d"):format(#list), C.gold)
end, ord); ord = ord + 1

-- ═════════ SETTINGS ═════════
ord = 1
section(tabSettings, "TP режим", "🚀", ord); ord = ord + 1
local tpL = label(tabSettings, "Режим: "..S.TPMode, C.green, ord); ord = ord + 1
button(tabSettings, "🚶 MoveTo", C.green, function() S.TPMode="moveto"; tpL.Text="Режим: moveto"; tpL.TextColor3=C.green; saveCfg() end, ord); ord = ord + 1
button(tabSettings, "💨 Tween", C.cyan, function() S.TPMode="tween"; tpL.Text="Режим: tween"; tpL.TextColor3=C.cyan; saveCfg() end, ord); ord = ord + 1
button(tabSettings, "⚡ Instant", C.gold, function() S.TPMode="instant"; tpL.Text="Режим: instant"; tpL.TextColor3=C.gold; saveCfg() end, ord); ord = ord + 1
refs.walkBoostSlider = slider(tabSettings, "WalkBoost", 100, 3000, S.WalkBoost, function(v) S.WalkBoost=v; saveCfg() end, ord); ord = ord + 1
refs.tweenSlider = slider(tabSettings, "TweenSpeed", 100, 3000, S.TweenSpeed, function(v) S.TweenSpeed=v; saveCfg() end, ord); ord = ord + 1

section(tabSettings, "Профили", "💾", ord); ord = ord + 1
for slot = 1, 3 do
    local row = mk("Frame", { Size = UDim2.new(1,0,0,32), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = ord, ZIndex = 3 }, tabSettings)
    round(row, 6); stroke(row, C.border, 1)
    mk("TextLabel", { Size = UDim2.new(0,60,1,0), Position = UDim2.new(0,10,0,0),
        BackgroundTransparency = 1, Text = "Слот "..slot, TextColor3 = C.text,
        Font = Enum.Font.GothamBold, TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 }, row)
    local svBtn = mk("TextButton", { Size = UDim2.new(0,80,0,24), Position = UDim2.new(1,-170,0.5,-12),
        BackgroundColor3 = C.accent, BorderSizePixel = 0, Text = "Save",
        TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 9,
        AutoButtonColor = false, Active = true, ZIndex = 4 }, row)
    round(svBtn, 5)
    svBtn.MouseButton1Click:Connect(function() saveSlot(slot); notify("Слот "..slot.." save", C.green) end)
    local ldBtn = mk("TextButton", { Size = UDim2.new(0,80,0,24), Position = UDim2.new(1,-86,0.5,-12),
        BackgroundColor3 = C.accent2, BorderSizePixel = 0, Text = "Load",
        TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 9,
        AutoButtonColor = false, Active = true, ZIndex = 4 }, row)
    round(ldBtn, 5)
    ldBtn.MouseButton1Click:Connect(function()
        if loadSlot(slot) then
            pcall(function()
                refs.speedSlider.Set(S.Speed.val, false); refs.speedToggle.Set(S.Speed.on, false); if S.Speed.on then setSpeed(true,S.Speed.val) end
                refs.jumpSlider.Set(S.Jump.val, false); refs.jumpToggle.Set(S.Jump.on, false); if S.Jump.on then setJump(true,S.Jump.val) end
                refs.flyToggle.Set(S.Fly.on, false); if S.Fly.on then setFly(true) end
                refs.noclipToggle.Set(S.Noclip.on, false); setNoclip(S.Noclip.on)
                refs.returnEachToggle.Set(S.ReturnEach, false)
                refs.returnBetweenToggle.Set(S.ReturnBetweenClusters, false)
                refs.returnEndToggle.Set(S.ReturnEnd, false)
                refs.repeatToggle.Set(S.AutoRepeat, false)
                refs.tspToggle.Set(S.TSP, false)
                refs.clusterSlider.Set(S.ClusterRadius, false)
                refs.postReturnSlider.Set(S.PostReturnDelay, false)
                refs.betweenSlider.Set(S.BetweenItemsDelay, false)
                refs.walkBoostSlider.Set(S.WalkBoost, false)
                refs.tweenSlider.Set(S.TweenSpeed, false)
                refs.scanRangeSlider.Set(S.ScanRange, false)
                refs.grabSlider.Set(S.GrabTimeout, false)
                refs.autoSwapToggle.Set(S.AutoSwapOn, false)
                updSpawnL()
            end)
            notify("Слот "..slot.." load", C.cyan)
        else notify("Слот "..slot.." пуст", C.gold) end
    end)
    ord = ord + 1
end

section(tabSettings, "Прочее", "⚙", ord); ord = ord + 1
refs.nativeNotifyToggle = toggle(tabSettings, "Roblox-уведомления", S.NativeNotify, function(on) S.NativeNotify=on; saveCfg() end, ord); ord = ord + 1
refs.urlBox = textbox(tabSettings, "URL для реинжекта", S.ScriptURL, function(t) S.ScriptURL=t; saveCfg() end, ord); ord = ord + 1
button(tabSettings, "🔁 Rejoin", C.orange, function()
    notify("Переподключаюсь...", C.orange); task.wait(0.3); rejoin(S.ScriptURL)
end, ord); ord = ord + 1
local statsL = label(tabSettings, "…", C.cyan, ord, 36); ord = ord + 1
local function updStats()
    local dt = tick()-S.SessionStart
    local mins = dt/60
    local rate = mins>0 and (S.SessionTaken/mins) or 0
    statsL.Text = ("Взято: %d · %.1fм · %.1f/мин · Всего: %d"):format(S.SessionTaken, mins, rate, progCount())
end
updStats()
task.spawn(function() while win.Parent do task.wait(2); pcall(updStats) end end)
button(tabSettings, "🧹 Сброс прогресса", C.red, function()
    S.Progress = {}; saveProg(); updProgBar(); notify("Сброс", C.red)
end, ord); ord = ord + 1

-- ═════════ LOG ═════════
ord = 1
section(tabLog, "Фильтр", "🎚", ord); ord = ord + 1
local fRow = mk("Frame", { Size = UDim2.new(1,0,0,26), BackgroundColor3 = C.card,
    BorderSizePixel = 0, LayoutOrder = ord, ZIndex = 3 }, tabLog)
round(fRow, 6); stroke(fRow, C.border, 1)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 3), VerticalAlignment = Enum.VerticalAlignment.Center,
    HorizontalAlignment = Enum.HorizontalAlignment.Center }, fRow)
mk("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3) }, fRow)
ord = ord + 1
local fBtns = {}
local function setF(f)
    logFilter = f
    for k,b in pairs(fBtns) do
        b.BackgroundColor3 = (k==f) and C.accent or C.card2
        b.TextColor3 = (k==f) and Color3.new(1,1,1) or C.text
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
    local b = mk("TextButton", { Size = UDim2.new(1/5, -3, 0, 20),
        BackgroundColor3 = (f=="all") and C.accent or C.card2, BorderSizePixel = 0,
        Text = f, TextColor3 = (f=="all") and Color3.new(1,1,1) or C.text,
        Font = Enum.Font.GothamBold, TextSize = 9, AutoButtonColor = false, Active = true, ZIndex = 4 }, fRow)
    round(b, 4)
    b.MouseButton1Click:Connect(function() setF(f) end)
    fBtns[f] = b
end
logLbl = mk("TextLabel", { Size = UDim2.new(1,0,0,420), BackgroundColor3 = C.card2,
    BorderSizePixel = 0, Text = "Жду...", TextColor3 = C.text,
    Font = Enum.Font.Code, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, RichText = true,
    LayoutOrder = ord, ZIndex = 3 }, tabLog)
round(logLbl, 6); stroke(logLbl, C.border, 1); pad(logLbl, 6)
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
            scanAll(); applyVis()
            if scanLabel then scanLabel.Text = ("Предметов: %d"):format(#S.Items) end
            if clusterLabel then clusterLabel.Text = ("Кластеров: %d"):format(#S.Clusters) end
            renderList(); updProgBar()
        end)
        notify("F3 скан", C.cyan)
    end
    if i.KeyCode == Enum.KeyCode.F4 then switchTab("farm") end
    if i.KeyCode == Enum.KeyCode.F5 then switchTab("phys") end
    if i.KeyCode == Enum.KeyCode.F6 then switchTab("swap") end
    if i.KeyCode == Enum.KeyCode.F7 then switchTab("diag") end
    if i.KeyCode == Enum.KeyCode.F8 then switchTab("settings") end
    if i.KeyCode == Enum.KeyCode.F9 then switchTab("log") end
    if i.KeyCode == Enum.KeyCode.F10 then
        local ok2 = pcall(function() globalScan(); renderIndexList() end)
        notify(ok2 and "F10 global" or "F10 err", ok2 and C.cyan or C.red)
    end
    if i.KeyCode == Enum.KeyCode.F11 then
        -- быстрый апгрейд по F11
        doUpgrade("max")
    end
end)

task.delay(2, function()
    if S.AutoGlobalScan then
        pcall(function()
            globalScan(); renderIndexList()
            log(("Авто-глоб: %d имён"):format((function() local n=0; for _ in pairs(S.GlobalIndex) do n=n+1 end; return n end)()), C.cyan, "info")
        end)
    end
end)

switchTab("farm")
notify("Kaisar v17 загружен", C.accent)
task.delay(0.5, function() notify("Свап в табе Свап · F11 = апгрейд", C.cyan) end)
task.delay(1, function() notify("Anti-detect активен", C.green) end)

end)

if ok then
    print("[Kaisar Lite v17] ✓ OK")
else
    warn("[Kaisar Lite v17] FATAL: " .. tostring(err))
    if debug and debug.traceback then warn(debug.traceback()) end
end
