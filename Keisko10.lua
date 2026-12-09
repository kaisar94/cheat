-- Luau, Roblox executor, client-side
-- Kaisar Lite v12 — physics tab: hipheight, health, scale, mass, gravity, infjump, god

print("[Kaisar Lite v12] BOOT")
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
if not PlayerGui then warn("[Kaisar v12] нет PlayerGui"); return end

for _, o in ipairs(PlayerGui:GetChildren()) do
    if o:IsA("ScreenGui") and o.Name:match("^Kaisar") then pcall(function() o:Destroy() end) end
end

local CFG_MAIN = "kaisar_v12.json"
local CFG_SLOT = "kaisar_v12_slot%d.json"
local PROG_PATH = "kaisar_v12_progress.json"

local C = {
    bg=Color3.fromRGB(11,11,17), card=Color3.fromRGB(22,22,32), card2=Color3.fromRGB(31,31,44),
    hover=Color3.fromRGB(48,48,64), accent=Color3.fromRGB(139,92,246), accent2=Color3.fromRGB(59,130,246),
    green=Color3.fromRGB(34,197,94), red=Color3.fromRGB(239,68,68), gold=Color3.fromRGB(251,191,36),
    cyan=Color3.fromRGB(34,211,238), text=Color3.fromRGB(230,230,236), dim=Color3.fromRGB(120,120,134),
    border=Color3.fromRGB(46,46,64), orange=Color3.fromRGB(249,115,22), pink=Color3.fromRGB(236,72,153),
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
    local bp = getBP(); if bp then for _, c in ipairs(bp:GetChildren()) do if c:IsA("Tool") then n = n + 1 end end end
    local ch = LP.Character; if ch then for _, c in ipairs(ch:GetChildren()) do if c:IsA("Tool") then n = n + 1 end end end
    return n
end
local function hasToolInHand()
    local ch = LP.Character; if not ch then return false end
    for _, c in ipairs(ch:GetChildren()) do if c:IsA("Tool") then return true end end
    return false
end
local function objPos(o)
    if o:IsA("BasePart") then return o.Position end
    local p = o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart")
    return p and p.Position
end
local function waitForChar(t)
    t = t or 5
    local t0 = tick()
    while tick() - t0 < t do if getRoot() then return true end; task.wait(0.1) end
    return false
end
local function getTopContainer(o)
    local last, cur = o, o
    while cur and cur.Parent and cur.Parent ~= WS do last = cur; cur = cur.Parent end
    if cur and cur ~= o and cur.Parent == WS then return cur end
    return nil
end
local function sound(id)
    pcall(function()
        local s = Instance.new("Sound")
        s.SoundId = "rbxassetid://" .. tostring(id)
        s.Volume = 0.35; s.Parent = SoundSvc; s:Play()
        task.delay(5, function() if s then s:Destroy() end end)
    end)
end
local SFX = { success = 12221967, fail = 4612375236, tp = 6895079853 }
local function notifyNative(title, text)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = title or "Kaisar", Text = text or "", Duration = 3,
        })
    end)
end

local function isEgg(o)
    if not o or type(o.Name) ~= "string" then return false end
    local ln = string.lower(o.Name)
    if string.match(ln, "^egg%d+$") then return true end
    local trimmed = string.match(ln, "^%s*(.-)%s*$") or ln
    return string.match(trimmed, "^egg%d+$") ~= nil
end

-- ═════════ STATE ═════════
local S = {
    Speed = {on=false, val=100, conn=nil},
    Jump = {on=false, val=300, conn=nil},
    Fly = {on=false, speed=80, bv=nil, bg=nil},
    Noclip = {on=false, conn=nil},
    Phys = {
        HipHeight = 2, Health = 100, MaxHealth = 100, Scale = 1.0,
        Mass = 1, Gravity = 196.2, InfJump = false, God = false,
        ApplyHealthOnSlider = false,
    },
    Eggs = {}, Locations = {}, CurrentLocation = nil,
    ScanRange = 2000, TPMode = "moveto",
    WalkBoost = 500, TweenSpeed = 500, MoveTimeout = 5,
    Auto = false, AutoThread = nil, Total = 0, Fail = 0,
    SpawnPos = nil, SpawnReturnEach = false, SpawnReturnEnd = true,
    LocationOnly = true, GrabTimeout = 3,
    PostReturnDelay = 1.0, BetweenEggsDelay = 0.15,
    AutoRepeat = false, Minimized = false, TSP = true,
    AntiAFK = false, AntiAFKThread = nil,
    Blacklist = {}, Whitelist = {}, Progress = {},
    HighlightOn = false, ESPOn = false,
    HighlightObjs = {}, ESPObjs = {},
    ScriptURL = "",
    AutoScanOn = false, AutoScanInterval = 30, AutoScanThread = nil,
    ResetStuck = true, StuckThreshold = 6,
    NativeNotify = true, FilterOnlyNew = false,
    SessionStart = tick(), SessionTaken = 0,
    ActiveTab = "main",
}

-- ═════════ SAVE/LOAD ═════════
local function safeWrite(path, data) pcall(function() writefile(path, data) end) end
local function safeRead(path) local ok2, d; pcall(function() d = readfile(path) end); return d end
local function cfgSerialize()
    return HttpSvc:JSONEncode({
        Speed={on=S.Speed.on, val=S.Speed.val}, Jump={on=S.Jump.on, val=S.Jump.val},
        Fly={on=S.Fly.on, speed=S.Fly.speed}, Noclip=S.Noclip.on,
        Phys={HipHeight=S.Phys.HipHeight, Health=S.Phys.Health, MaxHealth=S.Phys.MaxHealth,
              Scale=S.Phys.Scale, Mass=S.Phys.Mass, Gravity=S.Phys.Gravity,
              InfJump=S.Phys.InfJump, God=S.Phys.God},
        ScanRange=S.ScanRange, TPMode=S.TPMode, WalkBoost=S.WalkBoost, TweenSpeed=S.TweenSpeed,
        SpawnPos=S.SpawnPos and {X=S.SpawnPos.X, Y=S.SpawnPos.Y, Z=S.SpawnPos.Z} or nil,
        SpawnReturnEach=S.SpawnReturnEach, SpawnReturnEnd=S.SpawnReturnEnd,
        LocationOnly=S.LocationOnly, GrabTimeout=S.GrabTimeout,
        PostReturnDelay=S.PostReturnDelay, BetweenEggsDelay=S.BetweenEggsDelay,
        AutoRepeat=S.AutoRepeat, TSP=S.TSP, AntiAFK=S.AntiAFK,
        Blacklist=S.Blacklist, Whitelist=S.Whitelist,
        HighlightOn=S.HighlightOn, ESPOn=S.ESPOn, ScriptURL=S.ScriptURL,
        AutoScanOn=S.AutoScanOn, AutoScanInterval=S.AutoScanInterval,
        ResetStuck=S.ResetStuck, NativeNotify=S.NativeNotify, FilterOnlyNew=S.FilterOnlyNew,
    })
end
local function cfgApply(c)
    if type(c) ~= "table" then return end
    if type(c.Speed) == "table" then S.Speed.on = c.Speed.on == true; S.Speed.val = tonumber(c.Speed.val) or S.Speed.val end
    if type(c.Jump) == "table" then S.Jump.on = c.Jump.on == true; S.Jump.val = tonumber(c.Jump.val) or S.Jump.val end
    if type(c.Fly) == "table" then S.Fly.on = c.Fly.on == true; S.Fly.speed = tonumber(c.Fly.speed) or S.Fly.speed end
    S.Noclip.on = c.Noclip == true
    if type(c.Phys) == "table" then
        S.Phys.HipHeight = tonumber(c.Phys.HipHeight) or S.Phys.HipHeight
        S.Phys.Health = tonumber(c.Phys.Health) or S.Phys.Health
        S.Phys.MaxHealth = tonumber(c.Phys.MaxHealth) or S.Phys.MaxHealth
        S.Phys.Scale = tonumber(c.Phys.Scale) or S.Phys.Scale
        S.Phys.Mass = tonumber(c.Phys.Mass) or S.Phys.Mass
        S.Phys.Gravity = tonumber(c.Phys.Gravity) or S.Phys.Gravity
        S.Phys.InfJump = c.Phys.InfJump == true
        S.Phys.God = c.Phys.God == true
    end
    S.ScanRange = tonumber(c.ScanRange) or S.ScanRange
    S.TPMode = c.TPMode or S.TPMode
    S.WalkBoost = tonumber(c.WalkBoost) or S.WalkBoost
    S.TweenSpeed = tonumber(c.TweenSpeed) or S.TweenSpeed
    if c.SpawnPos then pcall(function() S.SpawnPos = Vector3.new(c.SpawnPos.X, c.SpawnPos.Y, c.SpawnPos.Z) end) end
    S.SpawnReturnEach = c.SpawnReturnEach == true
    S.SpawnReturnEnd = c.SpawnReturnEnd ~= false
    S.LocationOnly = c.LocationOnly ~= false
    S.GrabTimeout = tonumber(c.GrabTimeout) or S.GrabTimeout
    S.PostReturnDelay = tonumber(c.PostReturnDelay) or S.PostReturnDelay
    S.BetweenEggsDelay = tonumber(c.BetweenEggsDelay) or S.BetweenEggsDelay
    S.AutoRepeat = c.AutoRepeat == true
    S.TSP = c.TSP ~= false
    S.AntiAFK = c.AntiAFK == true
    if type(c.Blacklist) == "table" then S.Blacklist = c.Blacklist end
    if type(c.Whitelist) == "table" then S.Whitelist = c.Whitelist end
    S.HighlightOn = c.HighlightOn == true
    S.ESPOn = c.ESPOn == true
    S.ScriptURL = c.ScriptURL or ""
    S.AutoScanOn = c.AutoScanOn == true
    S.AutoScanInterval = tonumber(c.AutoScanInterval) or S.AutoScanInterval
    S.ResetStuck = c.ResetStuck ~= false
    S.NativeNotify = c.NativeNotify ~= false
    S.FilterOnlyNew = c.FilterOnlyNew == true
end
local function saveConfig() safeWrite(CFG_MAIN, cfgSerialize()) end
local function loadConfig()
    local raw = safeRead(CFG_MAIN); if not raw or raw == "" then return end
    local ok2, c = pcall(function() return HttpSvc:JSONDecode(raw) end)
    if ok2 then cfgApply(c) end
end
local function saveSlot(n) safeWrite((CFG_SLOT):format(n), cfgSerialize()) end
local function loadSlot(n)
    local raw = safeRead((CFG_SLOT):format(n)); if not raw or raw == "" then return false end
    local ok2, c = pcall(function() return HttpSvc:JSONDecode(raw) end)
    if ok2 then cfgApply(c); saveConfig(); return true end
    return false
end
local function saveProgress()
    local l = {}; for k in pairs(S.Progress) do table.insert(l, k) end
    safeWrite(PROG_PATH, HttpSvc:JSONEncode(l))
end
local function loadProgress()
    local raw = safeRead(PROG_PATH); if not raw or raw == "" then return end
    local ok2, l = pcall(function() return HttpSvc:JSONDecode(raw) end)
    if ok2 and type(l) == "table" then for _, n in ipairs(l) do S.Progress[n] = true end end
end
local function progressCount() local n=0; for _ in pairs(S.Progress) do n=n+1 end; return n end
local function inList(l, v) for _, x in ipairs(l) do if x == v then return true end end; return false end

loadConfig(); loadProgress()

-- ═════════ PHYSICS ═════════
local function applyPhysicsAll()
    local h = getHum(); if not h then return end
    pcall(function() h.HipHeight = S.Phys.HipHeight end)
    pcall(function()
        local sc = S.Phys.Scale
        h.BodyDepthScale = sc; h.BodyHeightScale = sc
        h.BodyWidthScale = sc; h.BodyProportionScale = sc
        h.HeadScale = sc
    end)
    if S.Phys.God then
        pcall(function() h.MaxHealth = math.huge; h.Health = h.MaxHealth end)
    else
        if S.Phys.ApplyHealthOnSlider then
            pcall(function() h.MaxHealth = S.Phys.MaxHealth; h.Health = S.Phys.Health end)
        end
    end
end

local function setHipHeight(v)
    S.Phys.HipHeight = v
    local h = getHum(); if h then pcall(function() h.HipHeight = v end) end
end
local function setScale(sc)
    S.Phys.Scale = sc
    local h = getHum(); if h then
        pcall(function()
            h.BodyDepthScale = sc; h.BodyHeightScale = sc
            h.BodyWidthScale = sc; h.BodyProportionScale = sc
            h.HeadScale = sc
        end)
    end
end
local function setGravity(g)
    S.Phys.Gravity = g
    pcall(function() WS.Gravity = g end)
end
local function setMaxHealth(v)
    S.Phys.MaxHealth = v
    local h = getHum(); if h then pcall(function() h.MaxHealth = v end) end
end
local function setHealth(v)
    S.Phys.Health = v
    local h = getHum(); if h then pcall(function() h.Health = v end) end
end

-- Infinite jump
local infJumpConn
local function startInfJump()
    if infJumpConn then return end
    infJumpConn = UIS.JumpRequest:Connect(function()
        if not S.Phys.InfJump then return end
        local h = getHum(); if h then pcall(function() h.Jump = true end) end
    end)
end
local function stopInfJump() if infJumpConn then infJumpConn:Disconnect(); infJumpConn = nil end end

-- God mode loop
local godConn
local function startGod()
    if godConn then return end
    godConn = RunService.Heartbeat:Connect(function()
        if not S.Phys.God then return end
        local h = getHum(); if h then pcall(function() h.MaxHealth = math.huge; h.Health = h.MaxHealth end) end
    end)
end
local function stopGod() if godConn then godConn:Disconnect(); godConn = nil end end

-- Mass push loop
local pushConn
local function startMassPush()
    if pushConn then return end
    pushConn = RunService.Heartbeat:Connect(function()
        if S.Phys.Mass <= 1 then return end
        local h = getHum(); if not h then return end
        local r = getRoot(); if not r then return end
        local dir = h.MoveDirection
        if dir.Magnitude < 0.05 then
            local bf = r:FindFirstChild("KaisarPush")
            if bf then bf.Force = Vector3.zero end
            return
        end
        local bf = r:FindFirstChild("KaisarPush")
        if not bf then
            bf = Instance.new("BodyForce"); bf.Name = "KaisarPush"; bf.Parent = r
        end
        bf.Force = dir * (S.Phys.Mass * 500)
    end)
end
startMassPush()

LP.CharacterAdded:Connect(function(char)
    task.wait(0.6)
    pcall(applyPhysicsAll)
    if S.Phys.InfJump then startInfJump() end
    if S.Phys.God then startGod() end
end)
task.delay(0.3, applyPhysicsAll)

-- ═════════ SPEED/JUMP/FLY/NOCLIP ═════════
local function setSpeed(on, val)
    S.Speed.on = on
    if val then S.Speed.val = val end
    if S.Speed.conn then S.Speed.conn:Disconnect(); S.Speed.conn = nil end
    if not on then local h = getHum(); if h then pcall(function() h.WalkSpeed = 16 end) end; return end
    S.Speed.conn = RunService.Heartbeat:Connect(function()
        local h = getHum(); if h then pcall(function() h.WalkSpeed = S.Speed.val end) end
    end)
    local h = getHum(); if h then pcall(function() h.WalkSpeed = S.Speed.val end) end
end
local function setJump(on, val)
    S.Jump.on = on
    if val then S.Jump.val = val end
    if S.Jump.conn then S.Jump.conn:Disconnect(); S.Jump.conn = nil end
    if not on then local h = getHum(); if h then pcall(function() h.UseJumpPower = true; h.JumpPower = 50 end) end; return end
    S.Jump.conn = RunService.Heartbeat:Connect(function()
        local h = getHum(); if h then pcall(function() h.UseJumpPower = true; h.JumpPower = S.Jump.val end) end
    end)
end
local function setFly(on)
    S.Fly.on = on
    local root = getRoot(); if not root then return end
    if on then
        if S.Fly.bv then S.Fly.bv:Destroy(); S.Fly.bv = nil end
        if S.Fly.bg then S.Fly.bg:Destroy(); S.Fly.bg = nil end
        local bv = Instance.new("BodyVelocity"); bv.MaxForce = Vector3.new(1e5,1e5,1e5); bv.Velocity = Vector3.zero; bv.Parent = root
        local bg = Instance.new("BodyGyro"); bg.MaxTorque = Vector3.new(1e5,1e5,1e5); bg.P = 1e4; bg.Parent = root
        S.Fly.bv = bv; S.Fly.bg = bg
    else
        if S.Fly.bv then S.Fly.bv:Destroy(); S.Fly.bv = nil end
        if S.Fly.bg then S.Fly.bg:Destroy(); S.Fly.bg = nil end
    end
end
local function setNoclip(on)
    S.Noclip.on = on
    if not on and S.Noclip.conn then S.Noclip.conn:Disconnect(); S.Noclip.conn = nil end
    if on and not S.Noclip.conn then
        S.Noclip.conn = RunService.Stepped:Connect(function()
            if not S.Noclip.on then return end
            local ch = LP.Character; if not ch then return end
            for _, p in ipairs(ch:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
            end
        end)
    end
end

RunService.RenderStepped:Connect(function()
    if not S.Fly.on or not S.Fly.bv then return end
    local root = getRoot(); if not root then return end
    local cam = WS.CurrentCamera; if not cam then return end
    local move = Vector3.zero
    if UIS:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0,1,0) end
    if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0,1,0) end
    S.Fly.bv.Velocity = move * S.Fly.speed
    S.Fly.bg.CFrame = cam.CFrame
end)

-- ═════════ TP ═════════
local function tpMoveTo(p, timeout)
    timeout = timeout or S.MoveTimeout
    local hum = getHum(); if not hum then return false end
    local old = hum.WalkSpeed
    pcall(function() hum.WalkSpeed = S.WalkBoost end)
    hum:MoveTo(p)
    local st = tick()
    while tick() - st < timeout do
        local r = getRoot(); if not r or not r.Parent then break end
        if (r.Position - p).Magnitude < 6 then break end
        task.wait(0.05)
    end
    pcall(function() hum.WalkSpeed = S.Speed.on and S.Speed.val or old end)
    return true
end
local function tpTween(p, sp)
    sp = sp or S.TweenSpeed
    local r = getRoot(); if not r then return false end
    local d = (r.Position - p).Magnitude
    if d < 1 then return true end
    pcall(function()
        local tw = TweenSvc:Create(r, TweenInfo.new(math.max(d/sp, 0.05), Enum.EasingStyle.Linear), {CFrame = CFrame.new(p)})
        tw:Play(); tw.Completed:Wait()
    end)
    return true
end
local function tpInstant(p) local r = getRoot(); if not r then return false end; r.CFrame = CFrame.new(p); return true end
local function tpTo(p)
    if not p or not getRoot() then return false end
    if S.TPMode == "moveto" then return tpMoveTo(p)
    elseif S.TPMode == "tween" then return tpTween(p)
    else return tpInstant(p) end
end

local function detectSpawn()
    local sp = WS:FindFirstChildOfClass("SpawnLocation")
    if sp then return sp.Position end
    for _, d in ipairs(WS:GetDescendants()) do if d:IsA("SpawnLocation") then return d.Position end end
    return nil
end
local function rememberSpawn() local r = getRoot(); if r then S.SpawnPos = r.Position; saveConfig(); return true end; return false end
local function autoSpawn() local sp = detectSpawn(); if sp then S.SpawnPos = sp; saveConfig(); return true end; return false end
local function returnToSpawnInstant()
    if not S.SpawnPos then return false end
    local r = getRoot(); if not r then return false end
    r.CFrame = CFrame.new(S.SpawnPos + Vector3.new(0, 3, 0)); return true
end

-- ═════════ ANTI-AFK / REJOIN ═════════
local function startAntiAFK()
    if S.AntiAFKThread then return end
    S.AntiAFKThread = task.spawn(function()
        while S.AntiAFK do
            pcall(function()
                local vu = game:GetService("VirtualUser")
                vu:CaptureController(); vu:ClickButton2(Vector2.new())
            end)
            pcall(function() local h = getHum(); if h then h.Jump = true end end)
            task.wait(240)
        end
        S.AntiAFKThread = nil
    end)
end
local function stopAntiAFK() S.AntiAFK = false; if S.AntiAFKThread then pcall(task.cancel, S.AntiAFKThread); S.AntiAFKThread = nil end end
local function rejoin(url)
    pcall(function()
        if url and url ~= "" then pcall(function() queue_on_teleport(("loadstring(game:HttpGet(%q))()"):format(url)) end) end
        TeleSvc:Teleport(game.PlaceId, LP)
    end)
end

-- ═════════ AUTOSCAN ═════════
local scanFnRef = nil
local function startAutoScan()
    if S.AutoScanThread then return end
    S.AutoScanThread = task.spawn(function()
        while S.AutoScanOn do
            task.wait(S.AutoScanInterval)
            if not S.AutoScanOn then break end
            if scanFnRef then pcall(scanFnRef) end
        end
        S.AutoScanThread = nil
    end)
end
local function stopAutoScan() S.AutoScanOn = false; if S.AutoScanThread then pcall(task.cancel, S.AutoScanThread); S.AutoScanThread = nil end end

-- ═════════ SCAN ═════════
local EggRows = {}
local eggListScroll, scanLabel, locLabel, headerSub, progressBar
local logLbl, logLines = {}, {}
local logFilter = "all"

local function addLog(html, plain, tag)
    table.insert(logLines, 1, {html=html, plain=plain or html, tag=tag or "info"})
    if #logLines > 80 then table.remove(logLines) end
    if logLbl then
        pcall(function()
            local arr, shown = {}, 0
            for i = 1, #logLines do
                if logFilter == "all" or logLines[i].tag == logFilter then
                    table.insert(arr, logLines[i].html); shown = shown + 1
                    if shown >= 40 then break end
                end
            end
            logLbl.Text = table.concat(arr, "\n")
        end)
    end
end
local function log(msg, color, tag)
    local col = color and color:ToHex() or "E6E6EC"
    addLog(('<font color="#%s">%s</font>'):format(col, tostring(msg)), tostring(msg), tag or "info")
    print("[Kaisar] " .. tostring(msg))
end
local function setHeaderSub(t) if headerSub then pcall(function() headerSub.Text = t end) end end
local function updateProgressBar()
    if not progressBar then return end
    local total = #S.Eggs; local taken = 0
    for _, e in ipairs(S.Eggs) do if S.Progress[e.name] then taken = taken + 1 end end
    local pct = total > 0 and (taken / total) or 0
    pcall(function() progressBar.Size = UDim2.new(pct, 0, 1, 0) end)
end

local function scanAll()
    S.Eggs = {}; S.Locations = {}; S.CurrentLocation = nil
    local r = getRoot(); if not r then return {} end
    local myPos = r.Position
    local raw = {}
    for _, o in ipairs(WS:GetDescendants()) do
        if (not LP.Character or not o:IsDescendantOf(LP.Character))
           and (o:IsA("Model") or o:IsA("Tool") or o:IsA("BasePart"))
           and isEgg(o) then
            if #S.Blacklist > 0 and inList(S.Blacklist, o.Name) then
            elseif #S.Whitelist > 0 and not inList(S.Whitelist, o.Name) then
            elseif S.FilterOnlyNew and S.Progress[o.Name] then
            else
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
    end
    local groups = {}
    for _, e in ipairs(raw) do
        local key = e.loc and e.loc.Name or "(workspace)"
        if not groups[key] then groups[key] = {name=key, loc=e.loc, eggs={}} end
        table.insert(groups[key].eggs, e)
    end
    S.Locations = groups
    local bestName, bestDist = nil, math.huge
    for k, g in pairs(groups) do for _, e in ipairs(g.eggs) do if e.dist < bestDist then bestDist = e.dist; bestName = k end end end
    S.CurrentLocation = bestName
    if S.LocationOnly and bestName then
        for _, e in ipairs(groups[bestName].eggs) do table.insert(S.Eggs, e) end
    else
        for _, e in ipairs(raw) do table.insert(S.Eggs, e) end
    end
    table.sort(S.Eggs, function(a,b) return a.dist < b.dist end)
    return S.Eggs
end

local function buildRoute(eggs)
    if not S.TSP then return eggs end
    local route, pool = {}, {}
    for _, e in ipairs(eggs) do table.insert(pool, e) end
    local r = getRoot(); local pos = r and r.Position or Vector3.zero
    while #pool > 0 do
        local bI, bD = 1, math.huge
        for i, e in ipairs(pool) do local d = (e.pos-pos).Magnitude; if d < bD then bD = d; bI = i end end
        local e = table.remove(pool, bI); table.insert(route, e); pos = e.pos
    end
    return route
end

-- ═════════ VISUALS ═════════
local function clearVisuals()
    for _, h in ipairs(S.HighlightObjs) do pcall(function() h:Destroy() end) end
    for _, b in ipairs(S.ESPObjs) do pcall(function() b:Destroy() end) end
    S.HighlightObjs = {}; S.ESPObjs = {}
end
local function applyVisuals()
    clearVisuals()
    for _, e in ipairs(S.Eggs) do
        if e.obj and e.obj.Parent then
            if S.HighlightOn then
                local h = Instance.new("Highlight")
                h.FillColor = S.Progress[e.name] and C.green or C.accent
                h.OutlineColor = C.cyan; h.FillTransparency = 0.55
                h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                h.Adornee = e.obj; h.Parent = e.obj
                table.insert(S.HighlightObjs, h)
            end
            if S.ESPOn then
                local part = e.obj:IsA("BasePart") and e.obj or (e.obj.PrimaryPart or e.obj:FindFirstChildWhichIsA("BasePart"))
                if part then
                    local bb = Instance.new("BillboardGui")
                    bb.Size = UDim2.new(0, 120, 0, 26); bb.AlwaysOnTop = true
                    bb.Adornee = part; bb.Parent = part
                    local tl = Instance.new("TextLabel")
                    tl.Size = UDim2.new(1, 0, 1, 0); tl.BackgroundTransparency = 0.4
                    tl.BackgroundColor3 = Color3.new(0,0,0); tl.TextColor3 = C.text
                    tl.Font = Enum.Font.Code; tl.TextSize = 12
                    tl.Text = ("%s · %.0fm"):format(e.name, e.dist)
                    tl.Parent = bb
                    table.insert(S.ESPObjs, bb)
                end
            end
        end
    end
end

-- ═════════ GRAB ═════════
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
        if d:IsA("ClickDetector") and d.Enabled then pcall(function() fireclickdetector(d) end) end
    end
    local r = getRoot()
    if r then
        local part = o:IsA("BasePart") and o or (o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart"))
        if part then
            pcall(function()
                firetouchinterest(r, part, 0); task.wait(0.02); firetouchinterest(r, part, 1)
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
    local tool = o:IsA("Tool") and o or o:FindFirstChildWhichIsA("Tool")
    if tool then
        pcall(function() tool:Activate() end)
        task.wait(0.3)
        if hasToolInHand() or countToolsTotal() > before then return true end
    end
    pcall(function()
        local vu = game:GetService("VirtualUser")
        vu:CaptureController(); vu:Button1Down(Vector2.new(0.5, 0.5)); task.wait(0.05)
        vu:Button1Up(Vector2.new(0.5, 0.5))
    end)
    task.wait(0.4)
    return hasToolInHand() or countToolsTotal() > before or not o.Parent
end

-- ═════════ STEAL ═════════
local function stealOne(egg)
    if not egg or not egg.obj or not egg.obj.Parent then return false end
    if not waitForChar(3) then log("нет персонажа", C.gold, "fail"); return false end
    log(("→ %s (%.0fm)"):format(egg.name, egg.dist), C.cyan, "tp")
    sound(SFX.tp)
    tpTo(egg.pos + Vector3.new(0, 2, 0))
    task.wait(0.1)
    local okG = grabEgg(egg.obj)
    if okG then
        log(("  ✓ %s"):format(egg.name), C.green, "success")
        sound(SFX.success)
        S.Total = S.Total + 1; S.SessionTaken = S.SessionTaken + 1
        if not S.Progress[egg.name] then S.Progress[egg.name] = true; saveProgress(); updateProgressBar() end
        if S.SpawnReturnEach and S.SpawnPos then
            returnToSpawnInstant()
            if S.PostReturnDelay > 0 then task.wait(S.PostReturnDelay) end
        end
    else
        log(("  ✗ %s"):format(egg.name), C.red, "fail")
        sound(SFX.fail); S.Fail = S.Fail + 1
    end
    return okG
end

local function stealAll()
    if S.AutoThread then return end
    if #S.Eggs == 0 then
        scanAll(); applyVisuals()
        if #S.Eggs == 0 then log("Нет яиц", C.gold, "fail"); return end
    end
    S.Auto = true; S.Total = 0; S.Fail = 0
    local route = buildRoute(S.Eggs)
    S.AutoThread = task.spawn(function()
        local round = 1
        while S.Auto do
            local total = #route
            log(("═══ Раунд %d: %d яиц @ %s ═══"):format(round, total, S.CurrentLocation or "?"), C.accent, "info")
            setHeaderSub(("R%d · 0/%d"):format(round, total))
            local lastPos, stuckT = nil, 0
            for i, e in ipairs(route) do
                if not S.Auto then break end
                if e.obj and e.obj.Parent then
                    stealOne(e)
                    setHeaderSub(("R%d · %d/%d"):format(round, i, total))
                    if S.BetweenEggsDelay > 0 then task.wait(S.BetweenEggsDelay) end
                    -- reset stuck
                    if S.ResetStuck then
                        local r = getRoot()
                        if r then
                            if lastPos and (r.Position - lastPos).Magnitude < 1 then
                                stuckT = stuckT + 1
                                if stuckT >= S.StuckThreshold then
                                    log("Reset (застрял)", C.gold, "fail")
                                    pcall(function()
                                        local h = getHum(); if h then h.Health = 0 end
                                    end)
                                    stuckT = 0
                                end
                            else stuckT = 0 end
                            lastPos = r.Position
                        end
                    end
                end
            end
            if S.SpawnReturnEnd and S.SpawnPos then
                log("  ↩ назад на спавн", C.cyan, "tp")
                if waitForChar(3) then
                    returnToSpawnInstant()
                    if S.PostReturnDelay > 0 then
                        log(("  ⏳ пауза %.1fs"):format(S.PostReturnDelay), C.dim, "info")
                        task.wait(S.PostReturnDelay)
                    end
                end
            end
            if not S.Auto then break end
            if not S.AutoRepeat then
                log(("═══ END: %d / %d ═══"):format(S.Total, S.Fail), C.accent, "info")
                setHeaderSub(("END: %d ✓ / %d ✗"):format(S.Total, S.Fail))
                break
            end
            scanAll(); applyVisuals()
            if #S.Eggs == 0 then
                log("═══ END (нет яиц) ═══", C.accent, "info")
                setHeaderSub(("END: %d ✓ / %d ✗"):format(S.Total, S.Fail))
                break
            end
            route = buildRoute(S.Eggs); round = round + 1
            if round > 50 then log("Лимит раундов", C.gold, "info"); break end
        end
        S.Auto = false; S.AutoThread = nil
        if S.NativeNotify then notifyNative("Kaisar", ("Собрано: %d / %d"):format(S.Total, S.Fail)) end
    end)
end
scanFnRef = function() scanAll(); applyVisuals() end

-- ═════════ UI ═════════
local gui = Instance.new("ScreenGui")
gui.Name = "KaisarLite"; gui.ResetOnSpawn = false; gui.DisplayOrder = 100
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global; gui.Parent = PlayerGui

local EXPANDED = UDim2.new(0, 500, 0, 720)
local COLLAPSED = UDim2.new(0, 300, 0, 52)

local win = mk("Frame", { Size = EXPANDED, Position = UDim2.new(0.5, -250, 0.5, -360),
    BackgroundColor3 = C.bg, BorderSizePixel = 0, Active = true, ClipsDescendants = true, ZIndex = 1 }, gui)
round(win, 14); stroke(win, C.border, 1)

local header = mk("Frame", { Size = UDim2.new(1, 0, 0, 58), BackgroundColor3 = C.card, BorderSizePixel = 0, ZIndex = 2 }, win)
round(header, 14)
mk("Frame", { Size = UDim2.new(1, 0, 0, 22), Position = UDim2.new(0, 0, 1, -22),
    BackgroundColor3 = C.card, BorderSizePixel = 0, ZIndex = 2 }, header)

local logoFrame = mk("Frame", { Size = UDim2.new(0, 34, 0, 34), Position = UDim2.new(0, 14, 0, 12),
    BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 3 }, header)
round(logoFrame, 10); gradient(logoFrame, C.accent, C.accent2)
mk("TextLabel", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, Text = "K",
    TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 20, ZIndex = 4 }, logoFrame)

local titleLabel = mk("TextLabel", { Size = UDim2.new(0, 320, 0, 20), Position = UDim2.new(0, 58, 0, 10),
    BackgroundTransparency = 1, Text = "Kaisar Lite v12",
    TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3 }, header)
headerSub = mk("TextLabel", { Size = UDim2.new(0, 320, 0, 14), Position = UDim2.new(0, 58, 0, 32),
    BackgroundTransparency = 1, Text = "physics · tabs · save/load",
    TextColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3 }, header)

local statusLabel = mk("TextLabel", { Size = UDim2.new(0, 200, 0, 18), Position = UDim2.new(0, 14, 0.5, -9),
    BackgroundTransparency = 1, Text = "Kaisar v12 · idle",
    TextColor3 = C.text, Font = Enum.Font.Code, TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left, Visible = false, ZIndex = 3 }, header)

local minBtn = mk("TextButton", { Size = UDim2.new(0, 30, 0, 30), Position = UDim2.new(1, -74, 0.5, -15),
    BackgroundColor3 = C.card2, BorderSizePixel = 0, Text = "−",
    TextColor3 = C.text, Font = Enum.Font.GothamBlack, TextSize = 16,
    AutoButtonColor = false, Active = true, ZIndex = 3 }, header)
round(minBtn, 8); stroke(minBtn, C.border, 1)

local closeBtn = mk("TextButton", { Size = UDim2.new(0, 30, 0, 30), Position = UDim2.new(1, -38, 0.5, -15),
    BackgroundColor3 = C.red, BorderSizePixel = 0, Text = "X",
    TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 14,
    AutoButtonColor = false, Active = true, ZIndex = 3 }, header)
round(closeBtn, 8)
closeBtn.MouseButton1Click:Connect(function() saveConfig(); gui:Destroy() end)

local progBg = mk("Frame", { Size = UDim2.new(1, -20, 0, 4), Position = UDim2.new(0, 10, 0, 54),
    BackgroundColor3 = C.card2, BorderSizePixel = 0, ZIndex = 3 }, header)
round(progBg, 2)
progressBar = mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.green,
    BorderSizePixel = 0, ZIndex = 4 }, progBg)
round(progressBar, 2); gradient(progressBar, C.green, C.cyan)

-- 5 tabs
local TAB_COUNT = 5
local tabBar = mk("Frame", { Size = UDim2.new(1, -16, 0, 34), Position = UDim2.new(0, 8, 0, 64),
    BackgroundColor3 = C.card, BorderSizePixel = 0, ZIndex = 2 }, win)
round(tabBar, 10); stroke(tabBar, C.border, 1)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 2), VerticalAlignment = Enum.VerticalAlignment.Center }, tabBar)
mk("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4),
    PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }, tabBar)

local tabFrames = {}
local tabButtons = {}
local contentHost = mk("Frame", { Size = UDim2.new(1, -16, 1, -106), Position = UDim2.new(0, 8, 0, 104),
    BackgroundTransparency = 1, ZIndex = 2 }, win)

local function makeScrolling()
    local sf = mk("ScrollingFrame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        BorderSizePixel = 0, CanvasSize = UDim2.new(0,0,0,0), ScrollBarThickness = 4,
        ScrollBarImageColor3 = C.accent, ZIndex = 2, Visible = false }, contentHost)
    pcall(function() sf.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, sf)
    return sf
end

local function switchTab(name)
    S.ActiveTab = name
    for k, f in pairs(tabFrames) do f.Visible = (k == name) end
    for k, b in pairs(tabButtons) do
        if k == name then b.BackgroundColor3 = C.accent; b.TextColor3 = Color3.new(1,1,1)
        else b.BackgroundColor3 = C.card2; b.TextColor3 = C.text end
    end
end

local function addTab(name, label, icon)
    local btn = mk("TextButton", { Size = UDim2.new(1/TAB_COUNT, -2, 1, 0), BackgroundColor3 = C.card2,
        BorderSizePixel = 0, Text = (icon and icon or "").." "..label, TextColor3 = C.text,
        Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false, Active = true, ZIndex = 3 }, tabBar)
    round(btn, 6)
    btn.MouseButton1Click:Connect(function() switchTab(name) end)
    tabButtons[name] = btn
    local sf = makeScrolling()
    tabFrames[name] = sf
    return sf
end

local tabMain = addTab("main", "Главное", "🏠")
local tabPhys = addTab("phys", "Физика", "🏋")
local tabSettings = addTab("settings", "Настр.", "⚙")
local tabTools = addTab("tools", "Инстр.", "🧰")
local tabLog = addTab("log", "Лог", "📜")

local function setMinimized(v)
    S.Minimized = v
    if v then
        win.Size = COLLAPSED; contentHost.Visible = false; tabBar.Visible = false
        logoFrame.Visible = false; titleLabel.Visible = false; headerSub.Visible = false
        progBg.Visible = false
        statusLabel.Visible = true; minBtn.Text = "+"
    else
        win.Size = EXPANDED; contentHost.Visible = true; tabBar.Visible = true
        logoFrame.Visible = true; titleLabel.Visible = true; headerSub.Visible = true
        progBg.Visible = true
        statusLabel.Visible = false; minBtn.Text = "−"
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

-- UI primitives
local function section(parent, txt, icon, order)
    local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 3 }, parent)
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
    local function render()
        if st.Value then
            track.BackgroundColor3 = C.green; trSt.Color = C.green
            knob.Position = UDim2.new(1, -21, 0.5, -9); knob.BackgroundColor3 = Color3.new(1,1,1)
        else
            track.BackgroundColor3 = C.card2; trSt.Color = C.border
            knob.Position = UDim2.new(0, 3, 0.5, -9); knob.BackgroundColor3 = C.dim
        end
    end
    st.Set = function(v, fire) st.Value = v and true or false; render(); if fire ~= false then pcall(cb, st.Value) end end
    render()
    click.MouseButton1Click:Connect(function() st.Set(not st.Value) end)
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
        BackgroundTransparency = 1, Text = "", TextColor3 = C.accent,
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
    local function fmt(v) if decimals == 0 then return tostring(math.floor(v)) else return string.format("%."..decimals.."f", v) end end
    local function setX(x, fire)
        local pct = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        local val = minv + (maxv - minv) * pct
        st.Value = val
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, -7, 0.5, -7)
        vlbl.Text = fmt(val)
        if fire ~= false then pcall(cb, val) end
    end
    local function setV(v, fire)
        v = math.clamp(v or def, minv, maxv)
        local pct = (v - minv) / (maxv - minv)
        st.Value = v; fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, -7, 0.5, -7); vlbl.Text = fmt(v)
        if fire ~= false then pcall(cb, v) end
    end
    st.Set = setV
    setV(def, false)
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
            BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 2 }, b)
        round(g, 8); gradient(g, color, C.accent2)
        b.TextColor3 = Color3.new(1, 1, 1)
    end
    b.MouseEnter:Connect(function() TweenSvc:Create(b, TweenInfo.new(0.15), {BackgroundColor3 = C.hover}):Play() end)
    b.MouseLeave:Connect(function() TweenSvc:Create(b, TweenInfo.new(0.15), {BackgroundColor3 = C.card2}):Play() end)
    b.MouseButton1Click:Connect(function() pcall(cb) end)
    return b
end

local function textbox(parent, placeholder, init, cb, order, height)
    local card = mk("Frame", { Size = UDim2.new(1, 0, 0, height or 38), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = 3 }, parent)
    round(card, 8); stroke(card, C.border, 1)
    local tb = mk("TextBox", { Size = UDim2.new(1, -20, 1, -8), Position = UDim2.new(0, 10, 0, 4),
        BackgroundTransparency = 1, Text = init or "", PlaceholderText = placeholder or "",
        PlaceholderColor3 = C.dim, TextColor3 = C.text,
        Font = Enum.Font.Code, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false, ZIndex = 4 }, card)
    tb.FocusLost:Connect(function() pcall(cb, tb.Text) end)
    return tb
end

local function label(parent, text, color, order, height)
    local l = mk("TextLabel", { Size = UDim2.new(1, 0, 0, height or 22), BackgroundColor3 = C.card2,
        BorderSizePixel = 0, Text = text, TextColor3 = color or C.text,
        Font = Enum.Font.Code, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = order or 0, ZIndex = 3 }, parent)
    round(l, 6); stroke(l, C.border, 1); pad(l, 6)
    return l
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

local refs = {}

-- ═════════ MAIN TAB ═════════
local ord = 1
section(tabMain, "Скорость / Прыжок", "⚡", ord); ord = ord + 1
refs.speedSlider = slider(tabMain, "WalkSpeed", 16, 10000, S.Speed.val, function(v)
    S.Speed.val = v; if S.Speed.on then setSpeed(true, v) end; saveConfig()
end, ord); ord = ord + 1
refs.speedToggle = toggle(tabMain, "Speedhack", S.Speed.on, function(on) setSpeed(on, refs.speedSlider.Value); saveConfig() end, ord); ord = ord + 1
refs.jumpSlider = slider(tabMain, "JumpPower", 50, 10000, S.Jump.val, function(v)
    S.Jump.val = v; if S.Jump.on then setJump(true, v) end; saveConfig()
end, ord); ord = ord + 1
refs.jumpToggle = toggle(tabMain, "Jumphack", S.Jump.on, function(on) setJump(on, refs.jumpSlider.Value); saveConfig() end, ord); ord = ord + 1

section(tabMain, "Полёт / Noclip", "🪂", ord); ord = ord + 1
refs.flySlider = slider(tabMain, "Fly speed", 10, 500, S.Fly.speed, function(v) S.Fly.speed = v; saveConfig() end, ord); ord = ord + 1
refs.flyToggle = toggle(tabMain, "Fly (WASD + Space/Ctrl)", S.Fly.on, function(on) setFly(on); saveConfig() end, ord); ord = ord + 1
refs.noclipToggle = toggle(tabMain, "Noclip", S.Noclip.on, function(on) setNoclip(on); saveConfig() end, ord); ord = ord + 1

section(tabMain, "Сканер (только egg<N>)", "🔍", ord); ord = ord + 1
scanLabel = label(tabMain, "Яиц: 0", C.dim, ord); ord = ord + 1
locLabel = label(tabMain, "Локация: —", C.dim, ord); ord = ord + 1
refs.searchQuery = ""
refs.searchBox = textbox(tabMain, "Поиск по имени (egg1, egg2...)", "", function(t)
    refs.searchQuery = t or ""
end, ord); ord = ord + 1
refs.locToggle = toggle(tabMain, "Только текущая локация", S.LocationOnly, function(on) S.LocationOnly = on; saveConfig() end, ord); ord = ord + 1
refs.filterNewToggle = toggle(tabMain, "Только не взятые", S.FilterOnlyNew, function(on) S.FilterOnlyNew = on; saveConfig() end, ord); ord = ord + 1
refs.hlToggle = toggle(tabMain, "Highlight яиц", S.HighlightOn, function(on) S.HighlightOn = on; saveConfig(); applyVisuals() end, ord); ord = ord + 1
refs.espToggle = toggle(tabMain, "ESP над яйцами", S.ESPOn, function(on) S.ESPOn = on; saveConfig(); applyVisuals() end, ord); ord = ord + 1

local function renderEggs()
    for _, c in ipairs(eggListScroll:GetChildren()) do
        if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end
    end
    EggRows = {}
    local q = string.lower(refs.searchQuery or "")
    local shown = 0
    for i, e in ipairs(S.Eggs) do
        if q == "" or string.find(string.lower(e.name), q, 1, true) then
            shown = shown + 1
            if shown > 80 then break end
            local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.card2,
                BorderSizePixel = 0, ZIndex = 4 }, eggListScroll)
            round(row, 4); stroke(row, C.border, 1)
            mk("TextLabel", { Size = UDim2.new(0, 24, 1, 0), Position = UDim2.new(0, 4, 0, 0),
                BackgroundTransparency = 1, Text = tostring(shown), TextColor3 = C.dim,
                Font = Enum.Font.Code, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 5 }, row)
            mk("TextLabel", { Size = UDim2.new(0.5, 0, 1, 0), Position = UDim2.new(0, 30, 0, 0),
                BackgroundTransparency = 1, Text = e.name, TextColor3 = S.Progress[e.name] and C.green or C.text,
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
end

button(tabMain, "🔍 Сканировать", C.accent, function()
    scanAll(); applyVisuals()
    scanLabel.Text = ("Яиц в пачке: %d"):format(#S.Eggs)
    scanLabel.TextColor3 = #S.Eggs > 0 and C.green or C.gold
    locLabel.Text = ("Локация: %s (%d)"):format(S.CurrentLocation or "—",
        S.CurrentLocation and #S.Locations[S.CurrentLocation].eggs or 0)
    locLabel.TextColor3 = S.CurrentLocation and C.text or C.dim
    renderEggs(); updateProgressBar()
    notify(("Найдено: %d @ %s"):format(#S.Eggs, S.CurrentLocation or "?"), C.green)
end, ord); ord = ord + 1

eggListScroll = mk("ScrollingFrame", { Size = UDim2.new(1, 0, 0, 160),
    BackgroundColor3 = C.card, BorderSizePixel = 0,
    CanvasSize = UDim2.new(0,0,0,0), ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.accent, LayoutOrder = ord, ZIndex = 3 }, tabMain)
round(eggListScroll, 6); stroke(eggListScroll, C.border, 1); pad(eggListScroll, 4)
pcall(function() eggListScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, eggListScroll)
ord = ord + 1

section(tabMain, "Старт", "🥚", ord); ord = ord + 1
button(tabMain, "🥚 СОБРАТЬ ПАЧКУ", C.green, function()
    if S.AutoThread then notify("Уже идёт", C.gold); return end
    if not S.SpawnPos then notify("Спавн не запомнен", C.gold); return end
    if #S.Eggs == 0 then scanAll(); applyVisuals(); renderEggs() end
    if #S.Eggs == 0 then notify("Нет яиц", C.gold); return end
    notify(("Собираю %d @ %s"):format(#S.Eggs, S.CurrentLocation or "?"), C.green)
    stealAll()
end, ord, 50); ord = ord + 1
button(tabMain, "⏹ СТОП", C.red, function()
    S.Auto = false
    if S.AutoThread then pcall(task.cancel, S.AutoThread); S.AutoThread = nil end
    setHeaderSub("остановлено"); notify("Стоп", C.red)
end, ord); ord = ord + 1

-- ═════════ PHYSICS TAB ═════════
ord = 1
section(tabPhys, "Тело", "🏋", ord); ord = ord + 1
refs.hipSlider = slider(tabPhys, "HipHeight (парение)", 0, 50, S.Phys.HipHeight, function(v)
    setHipHeight(v); saveConfig()
end, ord, 1); ord = ord + 1

refs.scaleSlider = slider(tabPhys, "Scale персонажа (x100)", 50, 500, S.Phys.Scale * 100, function(v)
    setScale(v / 100); saveConfig()
end, ord); ord = ord + 1

refs.massSlider = slider(tabPhys, "Mass (толкание)", 1, 200, S.Phys.Mass, function(v)
    S.Phys.Mass = v; saveConfig()
end, ord); ord = ord + 1

section(tabPhys, "Health", "❤", ord); ord = ord + 1
refs.applyHealthToggle = toggle(tabPhys, "Применять Health/MaxHealth", S.Phys.ApplyHealthOnSlider, function(on)
    S.Phys.ApplyHealthOnSlider = on
    if not on then
        local h = getHum(); if h then pcall(function() h.MaxHealth = 100; h.Health = 100 end) end
    end
    saveConfig()
end, ord); ord = ord + 1

refs.maxHealthSlider = slider(tabPhys, "MaxHealth", 1, 10000, S.Phys.MaxHealth, function(v)
    setMaxHealth(v); saveConfig()
end, ord); ord = ord + 1

refs.healthSlider = slider(tabPhys, "Health", 1, 10000, S.Phys.Health, function(v)
    setHealth(v); saveConfig()
end, ord); ord = ord + 1

refs.godToggle = toggle(tabPhys, "Godmode (локальный)", S.Phys.God, function(on)
    S.Phys.God = on
    if on then startGod() else stopGod() end
    saveConfig()
end, ord); ord = ord + 1

section(tabPhys, "Прыжок / Гравитация", "🦘", ord); ord = ord + 1
refs.infJumpToggle = toggle(tabPhys, "Бесконечный прыжок", S.Phys.InfJump, function(on)
    S.Phys.InfJump = on
    if on then startInfJump() else stopInfJump() end
    saveConfig()
end, ord); ord = ord + 1

refs.gravitySlider = slider(tabPhys, "Gravity (workspace)", 0, 500, S.Phys.Gravity, function(v)
    setGravity(v); saveConfig()
end, ord, 1); ord = ord + 1

section(tabPhys, "Сброс", "🔁", ord); ord = ord + 1
button(tabPhys, "↺ Переприменить физику", C.accent, function()
    applyPhysicsAll(); notify("Физика переприменена", C.green)
end, ord); ord = ord + 1
button(tabPhys, "↺ Сбросить всё к дефолту", C.orange, function()
    S.Phys.HipHeight = 2; S.Phys.Scale = 1; S.Phys.Mass = 1
    S.Phys.Gravity = 196.2; S.Phys.Health = 100; S.Phys.MaxHealth = 100
    S.Phys.InfJump = false; S.Phys.God = false
    setHipHeight(2); setScale(1); setGravity(196.2)
    setHealth(100); setMaxHealth(100)
    stopInfJump(); stopGod()
    pcall(function()
        refs.hipSlider.Set(2, false); refs.scaleSlider.Set(100, false)
        refs.massSlider.Set(1, false); refs.gravitySlider.Set(196.2, false)
        refs.healthSlider.Set(100, false); refs.maxHealthSlider.Set(100, false)
        refs.infJumpToggle.Set(false, false); refs.godToggle.Set(false, false)
    end)
    saveConfig(); notify("Сброс к дефолту", C.cyan)
end, ord); ord = ord + 1

-- ═════════ SETTINGS TAB ═════════
ord = 1
section(tabSettings, "Спавн", "🏠", ord); ord = ord + 1
local spawnLabel = label(tabSettings, "Спавн: не запомнен", C.dim, ord); ord = ord + 1
local function updSpawnLabel()
    if S.SpawnPos then
        spawnLabel.Text = ("Спавн: %.0f, %.0f, %.0f"):format(S.SpawnPos.X, S.SpawnPos.Y, S.SpawnPos.Z)
        spawnLabel.TextColor3 = C.green
    else
        spawnLabel.Text = "Спавн: не запомнен"; spawnLabel.TextColor3 = C.dim
    end
end
updSpawnLabel()

button(tabSettings, "📍 Запомнить (текущая поза)", C.accent2, function()
    if rememberSpawn() then updSpawnLabel(); log("Спавн запомнен", C.green); notify("Спавн ок", C.green) end
end, ord); ord = ord + 1
button(tabSettings, "🎯 Авто (SpawnLocation)", C.accent, function()
    if autoSpawn() then updSpawnLabel(); log("Спавн авто", C.green); notify("Авто-спавн ок", C.green) end
end, ord); ord = ord + 1
button(tabSettings, "↩ Вернуться на спавн", C.cyan, function()
    if not S.SpawnPos then notify("Сначала спавн", C.gold); return end
    returnToSpawnInstant(); notify("На спавне", C.cyan)
end, ord); ord = ord + 1

refs.returnEachToggle = toggle(tabSettings, "Возврат между яйцами", S.SpawnReturnEach, function(on) S.SpawnReturnEach = on; saveConfig() end, ord); ord = ord + 1
refs.returnEndToggle = toggle(tabSettings, "Возврат в конце пачки", S.SpawnReturnEnd, function(on) S.SpawnReturnEnd = on; saveConfig() end, ord); ord = ord + 1
refs.repeatToggle = toggle(tabSettings, "Авто-повтор", S.AutoRepeat, function(on) S.AutoRepeat = on; saveConfig() end, ord); ord = ord + 1
refs.tspToggle = toggle(tabSettings, "TSP-маршрут (greedy)", S.TSP, function(on) S.TSP = on; saveConfig() end, ord); ord = ord + 1
refs.postReturnSlider = slider(tabSettings, "Пауза после возврата (с)", 0, 10, S.PostReturnDelay, function(v) S.PostReturnDelay = v; saveConfig() end, ord, 1); ord = ord + 1
refs.betweenEggsSlider = slider(tabSettings, "Пауза между яйцами (с)", 0, 3, S.BetweenEggsDelay, function(v) S.BetweenEggsDelay = v; saveConfig() end, ord, 2); ord = ord + 1

section(tabSettings, "TP режим", "🚀", ord); ord = ord + 1
local tpmodeStatus = label(tabSettings, "Режим: "..S.TPMode, C.green, ord); ord = ord + 1
button(tabSettings, "🚶 MoveTo", C.green, function()
    S.TPMode = "moveto"; tpmodeStatus.Text = "Режим: moveto"; tpmodeStatus.TextColor3 = C.green; saveConfig()
end, ord); ord = ord + 1
button(tabSettings, "💨 Tween", C.cyan, function()
    S.TPMode = "tween"; tpmodeStatus.Text = "Режим: tween"; tpmodeStatus.TextColor3 = C.cyan; saveConfig()
end, ord); ord = ord + 1
button(tabSettings, "⚡ Instant", C.gold, function()
    S.TPMode = "instant"; tpmodeStatus.Text = "Режим: instant"; tpmodeStatus.TextColor3 = C.gold; saveConfig()
end, ord); ord = ord + 1
refs.walkBoostSlider = slider(tabSettings, "WalkSpeed boost", 100, 3000, S.WalkBoost, function(v) S.WalkBoost = v; saveConfig() end, ord); ord = ord + 1
refs.tweenSlider = slider(tabSettings, "Tween speed", 100, 3000, S.TweenSpeed, function(v) S.TweenSpeed = v; saveConfig() end, ord); ord = ord + 1

section(tabSettings, "Фильтры", "🎚", ord); ord = ord + 1
refs.scanRangeSlider = slider(tabSettings, "Радиус скана (м)", 100, 5000, S.ScanRange, function(v) S.ScanRange = v; saveConfig() end, ord); ord = ord + 1
refs.grabSlider = slider(tabSettings, "Таймаут подтверждения (с)", 1, 8, S.GrabTimeout, function(v) S.GrabTimeout = v; saveConfig() end, ord); ord = ord + 1

local blHost = mk("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.card,
    BorderSizePixel = 0, LayoutOrder = ord, ZIndex = 3 }, tabSettings)
round(blHost, 8); stroke(blHost, C.border, 1)
mk("TextLabel", { Size = UDim2.new(1, -20, 1, 0), Position = UDim2.new(0, 12, 0, 0),
    BackgroundTransparency = 1, Text = "Blacklist (игнор):", TextColor3 = C.text,
    Font = Enum.Font.GothamSemibold, TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 }, blHost)
ord = ord + 1

local blList = mk("Frame", { Size = UDim2.new(1, 0, 0, 100), BackgroundColor3 = C.card,
    BorderSizePixel = 0, LayoutOrder = ord, ZIndex = 3 }, tabSettings)
round(blList, 8); stroke(blList, C.border, 1); pad(blList, 4)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, blList)
ord = ord + 1

local function renderBlList()
    for _, c in ipairs(blList:GetChildren()) do
        if c:IsA("TextButton") or c:IsA("Frame") then c:Destroy() end
    end
    for i, name in ipairs(S.Blacklist) do
        local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = C.card2,
            BorderSizePixel = 0, LayoutOrder = i, ZIndex = 4 }, blList)
        round(row, 4)
        mk("TextLabel", { Size = UDim2.new(1, -30, 1, 0), Position = UDim2.new(0, 8, 0, 0),
            BackgroundTransparency = 1, Text = name, TextColor3 = C.text,
            Font = Enum.Font.Code, TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5 }, row)
        local rm = mk("TextButton", { Size = UDim2.new(0, 22, 0, 18), Position = UDim2.new(1, -24, 0.5, -9),
            BackgroundColor3 = C.red, BorderSizePixel = 0, Text = "×",
            TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 12,
            AutoButtonColor = false, Active = true, ZIndex = 5 }, row)
        round(rm, 4)
        rm.MouseButton1Click:Connect(function() table.remove(S.Blacklist, i); saveConfig(); renderBlList() end)
    end
end
renderBlList()

refs.blInput = textbox(tabSettings, "Добавить в blacklist", "", function(t)
    t = string.match(t or "", "^%s*(.-)%s*$") or ""
    if t ~= "" then table.insert(S.Blacklist, t); saveConfig(); renderBlList(); refs.blInput.Text = "" end
end, ord); ord = ord + 1

local wlHost = mk("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.card,
    BorderSizePixel = 0, LayoutOrder = ord, ZIndex = 3 }, tabSettings)
round(wlHost, 8); stroke(wlHost, C.border, 1)
mk("TextLabel", { Size = UDim2.new(1, -20, 1, 0), Position = UDim2.new(0, 12, 0, 0),
    BackgroundTransparency = 1, Text = "Whitelist (только эти, пусто = все):", TextColor3 = C.text,
    Font = Enum.Font.GothamSemibold, TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 }, wlHost)
ord = ord + 1

local wlList = mk("Frame", { Size = UDim2.new(1, 0, 0, 80), BackgroundColor3 = C.card,
    BorderSizePixel = 0, LayoutOrder = ord, ZIndex = 3 }, tabSettings)
round(wlList, 8); stroke(wlList, C.border, 1); pad(wlList, 4)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, wlList)
ord = ord + 1

local function renderWlList()
    for _, c in ipairs(wlList:GetChildren()) do
        if c:IsA("TextButton") or c:IsA("Frame") then c:Destroy() end
    end
    for i, name in ipairs(S.Whitelist) do
        local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = C.card2,
            BorderSizePixel = 0, LayoutOrder = i, ZIndex = 4 }, wlList)
        round(row, 4)
        mk("TextLabel", { Size = UDim2.new(1, -30, 1, 0), Position = UDim2.new(0, 8, 0, 0),
            BackgroundTransparency = 1, Text = name, TextColor3 = C.text,
            Font = Enum.Font.Code, TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5 }, row)
        local rm = mk("TextButton", { Size = UDim2.new(0, 22, 0, 18), Position = UDim2.new(1, -24, 0.5, -9),
            BackgroundColor3 = C.red, BorderSizePixel = 0, Text = "×",
            TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 12,
            AutoButtonColor = false, Active = true, ZIndex = 5 }, row)
        round(rm, 4)
        rm.MouseButton1Click:Connect(function() table.remove(S.Whitelist, i); saveConfig(); renderWlList() end)
    end
end
renderWlList()

refs.wlInput = textbox(tabSettings, "Добавить в whitelist", "", function(t)
    t = string.match(t or "", "^%s*(.-)%s*$") or ""
    if t ~= "" then table.insert(S.Whitelist, t); saveConfig(); renderWlList(); refs.wlInput.Text = "" end
end, ord); ord = ord + 1

section(tabSettings, "Профили (слоты)", "💾", ord); ord = ord + 1
for slot = 1, 3 do
    local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = C.card,
        BorderSizePixel = 0, LayoutOrder = ord, ZIndex = 3 }, tabSettings)
    round(row, 8); stroke(row, C.border, 1)
    mk("TextLabel", { Size = UDim2.new(0, 80, 1, 0), Position = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1, Text = "Слот "..slot, TextColor3 = C.text,
        Font = Enum.Font.GothamBold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 }, row)
    local svBtn = mk("TextButton", { Size = UDim2.new(0, 100, 0, 28), Position = UDim2.new(1, -214, 0.5, -14),
        BackgroundColor3 = C.accent, BorderSizePixel = 0, Text = "Сохранить",
        TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 10,
        AutoButtonColor = false, Active = true, ZIndex = 4 }, row)
    round(svBtn, 6)
    svBtn.MouseButton1Click:Connect(function() saveSlot(slot); notify("Слот "..slot.." сохранён", C.green) end)
    local ldBtn = mk("TextButton", { Size = UDim2.new(0, 100, 0, 28), Position = UDim2.new(1, -110, 0.5, -14),
        BackgroundColor3 = C.accent2, BorderSizePixel = 0, Text = "Загрузить",
        TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 10,
        AutoButtonColor = false, Active = true, ZIndex = 4 }, row)
    round(ldBtn, 6)
    ldBtn.MouseButton1Click:Connect(function()
        if loadSlot(slot) then
            pcall(function()
                refs.speedSlider.Set(S.Speed.val, false); refs.speedToggle.Set(S.Speed.on, false); if S.Speed.on then setSpeed(true, S.Speed.val) end
                refs.jumpSlider.Set(S.Jump.val, false); refs.jumpToggle.Set(S.Jump.on, false); if S.Jump.on then setJump(true, S.Jump.val) end
                refs.flySlider.Set(S.Fly.speed, false); refs.flyToggle.Set(S.Fly.on, false); if S.Fly.on then setFly(true) end
                refs.noclipToggle.Set(S.Noclip.on, false); setNoclip(S.Noclip.on)
                refs.hipSlider.Set(S.Phys.HipHeight, false); setHipHeight(S.Phys.HipHeight)
                refs.scaleSlider.Set(S.Phys.Scale * 100, false); setScale(S.Phys.Scale)
                refs.massSlider.Set(S.Phys.Mass, false)
                refs.gravitySlider.Set(S.Phys.Gravity, false); setGravity(S.Phys.Gravity)
                refs.healthSlider.Set(S.Phys.Health, false); refs.maxHealthSlider.Set(S.Phys.MaxHealth, false)
                refs.infJumpToggle.Set(S.Phys.InfJump, false); if S.Phys.InfJump then startInfJump() else stopInfJump() end
                refs.godToggle.Set(S.Phys.God, false); if S.Phys.God then startGod() else stopGod() end
                refs.locToggle.Set(S.LocationOnly, false)
                refs.filterNewToggle.Set(S.FilterOnlyNew, false)
                refs.hlToggle.Set(S.HighlightOn, false); refs.espToggle.Set(S.ESPOn, false)
                refs.returnEachToggle.Set(S.SpawnReturnEach, false)
                refs.returnEndToggle.Set(S.SpawnReturnEnd, false)
                refs.repeatToggle.Set(S.AutoRepeat, false)
                refs.tspToggle.Set(S.TSP, false)
                refs.postReturnSlider.Set(S.PostReturnDelay, false)
                refs.betweenEggsSlider.Set(S.BetweenEggsDelay, false)
                refs.walkBoostSlider.Set(S.WalkBoost, false)
                refs.tweenSlider.Set(S.TweenSpeed, false)
                refs.scanRangeSlider.Set(S.ScanRange, false)
                refs.grabSlider.Set(S.GrabTimeout, false)
                updSpawnLabel(); renderBlList(); renderWlList()
            end)
            notify("Слот "..slot.." загружен", C.cyan)
        else notify("Слот "..slot.." пуст", C.gold) end
    end)
    ord = ord + 1
end

-- ═════════ TOOLS TAB ═════════
ord = 1
section(tabTools, "Anti-AFK / Rejoin", "🛡️", ord); ord = ord + 1
refs.antiafkToggle = toggle(tabTools, "Anti-AFK (4 мин)", S.AntiAFK, function(on)
    S.AntiAFK = on; if on then startAntiAFK() else stopAntiAFK() end; saveConfig()
end, ord); ord = ord + 1
if S.AntiAFK then task.delay(0.2, startAntiAFK) end

refs.urlBox = textbox(tabTools, "URL скрипта для реинжекта (raw)", S.ScriptURL, function(t)
    S.ScriptURL = t; saveConfig()
end, ord); ord = ord + 1
button(tabTools, "🔁 Rejoin", C.orange, function()
    notify("Переподключаюсь...", C.orange); task.wait(0.3); rejoin(S.ScriptURL)
end, ord); ord = ord + 1

section(tabTools, "Авто-скан", "🔄", ord); ord = ord + 1
refs.autoscanToggle = toggle(tabTools, "Авто-скан включён", S.AutoScanOn, function(on)
    S.AutoScanOn = on; if on then startAutoScan() else stopAutoScan() end; saveConfig()
end, ord); ord = ord + 1
refs.autoscanSlider = slider(tabTools, "Интервал авто-скана (с)", 5, 300, S.AutoScanInterval, function(v) S.AutoScanInterval = v; saveConfig() end, ord); ord = ord + 1
if S.AutoScanOn then task.delay(0.3, startAutoScan) end

section(tabTools, "Прочее", "⚙", ord); ord = ord + 1
refs.resetStuckToggle = toggle(tabTools, "Reset при застревании", S.ResetStuck, function(on) S.ResetStuck = on; saveConfig() end, ord); ord = ord + 1
refs.nativeNotifyToggle = toggle(tabTools, "Roblox-уведомления", S.NativeNotify, function(on) S.NativeNotify = on; saveConfig() end, ord); ord = ord + 1

section(tabTools, "Статистика сессии", "📊", ord); ord = ord + 1
local statsLabel = label(tabTools, "…", C.cyan, ord, 44); ord = ord + 1
local function updStats()
    local dt = tick() - S.SessionStart
    local mins = dt / 60
    local rate = mins > 0 and (S.SessionTaken / mins) or 0
    statsLabel.Text = ("Взято: %d · Время: %.1fм · Скорость: %.1f/мин · Всего: %d"):format(
        S.SessionTaken, mins, rate, progressCount())
end
updStats()
task.spawn(function() while true do task.wait(2); pcall(updStats) end end)

section(tabTools, "Утилиты", "🧰", ord); ord = ord + 1
button(tabTools, "🐞 Debug: dump имён", C.gold, function()
    local seen, list = {}, {}
    local r = getRoot()
    for _, o in ipairs(WS:GetDescendants()) do
        if (o:IsA("Model") or o:IsA("Tool") or o:IsA("BasePart")) and not seen[o.Name] then
            local p = objPos(o)
            if p and r and (p - r.Position).Magnitude <= S.ScanRange then
                seen[o.Name] = true; table.insert(list, o.Name)
            end
        end
    end
    table.sort(list)
    local out = table.concat(list, ", ")
    if #out > 1200 then out = string.sub(out, 1, 1200) .. "..." end
    log("DUMP: " .. out, C.gold, "info")
    notify(("Dump: %d имён"):format(#list), C.gold)
end, ord); ord = ord + 1

button(tabTools, "📋 Копировать лог", C.cyan, function()
    local plain = {}
    for i = 1, #logLines do table.insert(plain, logLines[i].plain) end
    pcall(function() toclipboard(table.concat(plain, "\n")) end)
    notify("Лог скопирован", C.cyan)
end, ord); ord = ord + 1

button(tabTools, "🧹 Очистить прогресс", C.red, function()
    S.Progress = {}; saveProgress(); updateProgressBar(); notify("Прогресс сброшен", C.red)
end, ord); ord = ord + 1

-- ═════════ LOG TAB ═════════
ord = 1
section(tabLog, "Фильтр", "🎚", ord); ord = ord + 1
local filterRow = mk("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = C.card,
    BorderSizePixel = 0, LayoutOrder = ord, ZIndex = 3 }, tabLog)
round(filterRow, 8); stroke(filterRow, C.border, 1)
mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 4), VerticalAlignment = Enum.VerticalAlignment.Center,
    HorizontalAlignment = Enum.HorizontalAlignment.Center }, filterRow)
mk("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }, filterRow)
ord = ord + 1

local filterBtns = {}
local function setFilter(f)
    logFilter = f
    for k, b in pairs(filterBtns) do
        b.BackgroundColor3 = (k == f) and C.accent or C.card2
        b.TextColor3 = (k == f) and Color3.new(1,1,1) or C.text
    end
    if logLbl then
        local arr, shown = {}, 0
        for i = 1, #logLines do
            if logFilter == "all" or logLines[i].tag == logFilter then
                table.insert(arr, logLines[i].html); shown = shown + 1
                if shown >= 40 then break end
            end
        end
        logLbl.Text = table.concat(arr, "\n")
    end
end
for _, f in ipairs({"all","success","fail","tp","info"}) do
    local btn = mk("TextButton", { Size = UDim2.new(1/5, -4, 0, 24),
        BackgroundColor3 = (f == "all") and C.accent or C.card2, BorderSizePixel = 0,
        Text = f, TextColor3 = (f == "all") and Color3.new(1,1,1) or C.text,
        Font = Enum.Font.GothamBold, TextSize = 10, AutoButtonColor = false, Active = true, ZIndex = 4 }, filterRow)
    round(btn, 6)
    btn.MouseButton1Click:Connect(function() setFilter(f) end)
    filterBtns[f] = btn
end

logLbl = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 400), BackgroundColor3 = C.card2,
    BorderSizePixel = 0, Text = "Жду действий...", TextColor3 = C.text,
    Font = Enum.Font.Code, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, RichText = true,
    LayoutOrder = ord, ZIndex = 3 }, tabLog)
round(logLbl, 6); stroke(logLbl, C.border, 1); pad(logLbl, 6)
ord = ord + 1

button(tabLog, "🧹 Очистить лог", C.red, function()
    logLines = {}; if logLbl then logLbl.Text = "" end
end, ord); ord = ord + 1

-- ═════════ HOTKEYS ═════════
UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.F1 then setMinimized(not S.Minimized) end
    if i.KeyCode == Enum.KeyCode.F2 then
        S.Auto = false
        if S.AutoThread then pcall(task.cancel, S.AutoThread); S.AutoThread = nil end
        setHeaderSub("F2 stop"); notify("F2: стоп", C.red)
    end
    if i.KeyCode == Enum.KeyCode.F3 then
        scanAll(); applyVisuals()
        if scanLabel then scanLabel.Text = ("Яиц в пачке: %d"):format(#S.Eggs) end
        renderEggs(); updateProgressBar()
        notify("F3: скан", C.cyan)
    end
    if i.KeyCode == Enum.KeyCode.F4 then switchTab("main") end
    if i.KeyCode == Enum.KeyCode.F5 then switchTab("phys") end
    if i.KeyCode == Enum.KeyCode.F6 then switchTab("settings") end
    if i.KeyCode == Enum.KeyCode.F7 then switchTab("tools") end
    if i.KeyCode == Enum.KeyCode.F8 then switchTab("log") end
end)

switchTab("main")
notify("Kaisar v12 загружен", C.accent)
task.delay(0.6, function() notify("F1-F8 табы · F3 скан · физика в табе", C.cyan) end)

end)

if ok then
    print("[Kaisar Lite v12] ✓ OK")
else
    warn("[Kaisar Lite v12] FATAL: " .. tostring(err))
    if debug and debug.traceback then warn(debug.traceback()) end
end
