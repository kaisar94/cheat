-- ═════════ TURBO TP — быстрый CFrame без fallback проверок (для TP к предмету)
local function tpFast(p)
    local r = getRoot()
    if not r then return false end
    pcall(function()
        r.CFrame = CFrame.new(p)
        r.AssemblyLinearVelocity = Vector3.zero
        r.AssemblyAngularVelocity = Vector3.zero
    end)
    return true
end

-- Обычный tpInstant оставляем для возврата на спавн (если что-то пошло не так)
local function tpInstant(p)
    local r = getRoot(); if not r then return false, "нет root" end
    pcall(function() r.CFrame = CFrame.new(p) end)
    task.wait(0.06)
    local r2 = getRoot(); if not r2 then return false, "root утерян" end
    if (r2.Position - p).Magnitude < 10 then
        pcall(function() r2.AssemblyLinearVelocity = Vector3.zero end)
        pcall(function() r2.AssemblyAngularVelocity = Vector3.zero end)
        return true, "cframe"
    end
    pcall(function()
        local dir = (p - r2.Position)
        local dist = dir.Magnitude
        if dist > 0.1 then r2.AssemblyLinearVelocity = dir.Unit * math.min(dist * 10, 500) end
    end)
    task.wait(0.1)
    local r3 = getRoot()
    if r3 and (r3.Position - p).Magnitude < 30 then
        pcall(function() r3.AssemblyLinearVelocity = Vector3.zero end)
        pcall(function() r3.AssemblyAngularVelocity = Vector3.zero end)
        return true, "velocity"
    end
    return false, "fail"
end
local function tpTo(p, noJitter)
    if not p or not getRoot() then return false end
    detCanTP()
    S.ScanStats.tpAttempt = S.ScanStats.tpAttempt + 1
    local ok2, method = tpInstant(p)
    if ok2 then
        S.ScanStats.tpSuccess = S.ScanStats.tpSuccess + 1
        S.ScanStats.lastMethod = method or "?"
    else
        S.ScanStats.tpFail = S.ScanStats.tpFail + 1
        S.ScanStats.lastMethod = tostring(method or "fail")
    end
    return ok2
end

-- ═════════ STEAL ONE — TURBO ═════════
local function stealOne(item)
    if not item or not item.obj or not item.obj.Parent then return false end
    if not getRoot() then return false end
    S.ScanStats.grabAttempt = S.ScanStats.grabAttempt + 1
    sound(SFX.tp)

    -- ═══ ШАГ 1: МГНОВЕННЫЙ TP к предмету (CFrame, никаких проверок) ═══
    local grabPos = item.pos + Vector3.new(S.TPGrabOffset, 1, 0)
    tpFast(grabPos)
    task.wait(0.04)  -- минимум для применения CFrame (~2 кадра)

    -- ═══ ШАГ 2: Snapshot Tool'ов ═══
    local beforeHand = countHand()
    local beforeBP = countBP()
    local knownTools = {}
    local ch0 = LP.Character
    local hum0 = getHum()
    local bp0 = getBP()
    if ch0 then for _, t in ipairs(ch0:GetChildren()) do if t:IsA("Tool") then knownTools[t] = true end end end
    if bp0 then for _, t in ipairs(bp0:GetChildren()) do if t:IsA("Tool") then knownTools[t] = true end end end

    local gotTool = false
    local tpDone = false

    -- ═══ ШАГ 3: МГНОВЕННЫЙ TP НА СПАВН — в том же кадре когда Tool появился ═══
    local function doInstantTPBack(reason, toolName)
        if tpDone then return end
        tpDone = true
        local r = getRoot()
        if r and S.SpawnPos then
            pcall(function()
                r.CFrame = CFrame.new(S.SpawnPos + Vector3.new(0,3,0))
                r.AssemblyLinearVelocity = Vector3.zero
                r.AssemblyAngularVelocity = Vector3.zero
            end)
        end
        -- повтор через 1 кадр (страховка от серверного отката)
        task.defer(function()
            local r2 = getRoot()
            if r2 and S.SpawnPos then
                pcall(function()
                    local dist = (r2.Position - (S.SpawnPos + Vector3.new(0,3,0))).Magnitude
                    if dist > 5 then
                        r2.CFrame = CFrame.new(S.SpawnPos + Vector3.new(0,3,0))
                        r2.AssemblyLinearVelocity = Vector3.zero
                    end
                end)
            end
        end)
        -- визуал + звук
        pcall(function() visualTPFlash() end)
        sound(SFX.spawn)
        S.ScanStats.tpBackCount = S.ScanStats.tpBackCount + 1
        S.ScanStats.tpWatcherCount = S.ScanStats.tpWatcherCount + 1
        local kindInfo = KIND_INFO[item.kind] or KIND_INFO.egg
        log(("⚡ %s %s → спавн [%s]"):format(kindInfo.icon, tostring(toolName or "?"), tostring(reason)), C.green)
        pcall(function() showTPToast("→ spawn", tostring(reason)) end)
    end

    -- ═══ ШАГ 4: WATCHER'ы — три штуки, все срабатывают одинаково ═══
    local conns = {}
    if ch0 then
        table.insert(conns, ch0.ChildAdded:Connect(function(c)
            if c:IsA("Tool") and not knownTools[c] then
                knownTools[c] = true
                gotTool = true
                doInstantTPBack("char", c.Name)
            end
        end))
    end
    if bp0 then
        table.insert(conns, bp0.ChildAdded:Connect(function(c)
            if c:IsA("Tool") and not knownTools[c] then
                knownTools[c] = true
                gotTool = true
                doInstantTPBack("bp", c.Name)
            end
        end))
    end
    if hum0 then
        table.insert(conns, hum0.EquippedTool:Connect(function(tool)
            if tool and tool:IsA("Tool") and not knownTools[tool] then
                knownTools[tool] = true
                gotTool = true
                doInstantTPBack("equipped", tool.Name)
            end
        end))
    end

    -- ═══ ШАГ 5: ПАРАЛЛЕЛЬНЫЙ ЗАПУСК ВСЕХ GRAB-МЕТОДОВ ═══
    -- Prompt — hold begin СРАЗУ, отпуск в фоне через HoldDuration
    local promptThreads = {}
    pcall(function()
        for _, d in ipairs(item.obj:GetDescendants()) do
            if d:IsA("ProximityPrompt") and d.Enabled then
                -- Начинаем hold НЕМЕДЛЕННО
                pcall(function() d:InputHoldBegin() end)
                -- Отпуск в фоне — не блокирует TP
                local hd = d.HoldDuration or 0
                local t = task.delay(hd, function()
                    pcall(function() d:InputHoldEnd() end)
                end)
                table.insert(promptThreads, d)
            end
        end
    end)

    -- Click — сразу
    pcall(function()
        for _, d in ipairs(item.obj:GetDescendants()) do
            if d:IsA("ClickDetector") and d.Enabled ~= false and API.fireclickdetector then
                fireclickdetector(d)
            end
        end
    end)

    -- Touch — сразу
    local r0 = getRoot()
    if r0 and API.firetouchinterest then
        local part = item.obj:IsA("BasePart") and item.obj or (item.obj.PrimaryPart or item.obj:FindFirstChildWhichIsA("BasePart"))
        if part then
            pcall(function()
                firetouchinterest(r0, part, 0)
                task.wait(0.01)
                firetouchinterest(r0, part, 1)
            end)
        end
    end

    -- Tool:Activate — сразу
    pcall(function()
        local tool = item.obj:IsA("Tool") and item.obj or item.obj:FindFirstChildWhichIsA("Tool")
        if tool then tool:Activate() end
    end)

    -- ═══ ШАГ 6: БЫСТРЫЙ POLLING — проверка каждые 20ms ═══
    local okG, why = false, "timeout"
    local t0 = tick()
    while tick() - t0 < S.GrabTimeout do
        if gotTool then okG = true; why = "watcher"; break end
        if countHand() > beforeHand then
            okG = true; why = "held"
            if not tpDone then doInstantTPBack("held", nil) end
            break
        end
        if countBP() > beforeBP then
            okG = true; why = "backpack"
            if not tpDone then doInstantTPBack("backpack", nil) end
            break
        end
        if not item.obj.Parent then
            okG = true; why = "destroyed"
            if not tpDone then doInstantTPBack("destroyed", nil) end
            break
        end
        task.wait(0.02)  -- 20ms — очень быстро
    end

    -- ═══ ШАГ 7: Финальная страховка — если взялось но TP не сработал ═══
    if okG and not tpDone then
        doInstantTPBack("end", nil)
    end
    if not okG and S.SpawnPos then
        -- Провал — вернуться на спавн всё равно
        if not tpDone then
            tpDone = true
            local r = getRoot()
            if r then
                pcall(function()
                    r.CFrame = CFrame.new(S.SpawnPos + Vector3.new(0,3,0))
                    r.AssemblyLinearVelocity = Vector3.zero
                end)
            end
            S.ScanStats.tpEndCount = S.ScanStats.tpEndCount + 1
        end
    end

    -- ═══ ШАГ 8: Финальная проверка + отпуск prompt'ов если не отпустились ═══
    if not okG then
        for _, p in ipairs(promptThreads) do
            pcall(function() p:InputHoldEnd() end)
        end
        -- Финальная попытка через VirtualUser
        pcall(function()
            local vu=game:GetService("VirtualUser"); vu:CaptureController()
            vu:Button1Down(Vector2.new(0.5,0.5)); task.wait(0.05); vu:Button1Up(Vector2.new(0.5,0.5))
        end)
        -- ещё раз polling 200ms
        local t1 = tick()
        while tick() - t1 < 0.2 do
            if countHand() > beforeHand or countBP() > beforeBP or not item.obj.Parent then
                okG = true; why = "late"
                break
            end
            task.wait(0.02)
        end
    end

    -- ═══ ШАГ 9: Отключаем watcher'ы ═══
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end

    -- ═══ ШАГ 10: Счёт и лог ═══
    local kindInfo = KIND_INFO[item.kind] or KIND_INFO.egg
    if okG then
        S.Total = S.Total + 1
        S.SessionTaken = S.SessionTaken + 1
        sound(SFX.ok)
        if not S.Progress[item.name] then S.Progress[item.name]=true; saveProg() end
        log(("%s ✓ %s (%.0fm) [%s]"):format(kindInfo.icon, item.name, item.dist, tostring(why)), C.green)
    else
        S.Fail = S.Fail + 1
        sound(SFX.fail)
        log(("%s ✗ %s (%.0fm) [timeout]"):format(kindInfo.icon, item.name, item.dist), C.red)
    end

    -- ═══ ШАГ 11: Короткая пауза на спавне ═══
    if S.SpawnPos and S.PostReturnDelay > 0 then task.wait(S.PostReturnDelay) end
    return okG
end
